/* xraw.c - the X11 wire protocol spoken on the socket by us: no Xlib, no XCB [XPROTO].
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * Included (not compiled alone) by winxraw.c, the x11_raw and x11_raw_iouring window back ends, and by
 * tools/x11probe/x11probe.c, the configure-time probe; each defines the three completion handlers declared below.
 * Everything is static, one connection a program (X).
 *
 * With CTIL_WINDOW_X11_RAW_IOURING (XSPE_WINDOW_HOST=x11_raw_iouring, Linux): every socket operation and wait runs
 * through an io_uring owned by the connection (../unix/uring.h, raw io_uring_setup / io_uring_enter system calls,
 * no external library): IORING_OP_CONNECT / SEND / RECV for the setup, IORING_OP_SENDMSG (with SCM_RIGHTS) for
 * flushes, an armed asynchronous IORING_OP_RECV into X.in (zero-syscall idle pumps), IORING_OP_TIMEOUT for waits,
 * and a linked IORING_OP_POLL_ADD + IORING_OP_LINK_TIMEOUT for DRI3 acquire fences. The native fd is the ring's
 * fd, which becomes POLLIN-readable whenever a completion arrives. A kernel that refuses io_uring_setup is said
 * once and refused; a run never falls back to another back end.
 *
 * The command ISA (docs/hostisa.md, docs/window.md "Blocking points"): every request is an ISSUE, encoded into
 * our own preallocated ring (xr_req), giving the 32-bit sequence number it will be answered by; every reply, event
 * and error is a COMPLETION, parsed in place from our own receive buffer (xr_read) and handed over with its
 * sequence number widened to 32 bits (the server sends the low 16 [XPROTO "Sequence numbers"]). A request that
 * has a reply has a row in the pending table (xr_expect: its kind and argument), so a reply finds its handler
 * with no search: replies and errors come in request order. Nothing is allocated per event.
 *
 * What may wait (each its own entry point, so that a scheduler can order them):
 *   xr_connect   the connection's setup: the socket's connect, the setup request, the setup reply (one round
 *                trip, blocking, at the first window's open)
 *   xr_flush     never: one non-blocking sendmsg of the ring's unsent bytes (the rest stays for the next)
 *   xr_read      never: one non-blocking recv, the completions in it dispatched
 *   xr_wait      blocks (poll) until a sequence number is answered: the round trips at the open, and nowhere
 *                per frame
 *   xr_req       only when the ring is full and the server takes nothing: then it polls for POLLOUT (the
 *                server's pace, :on :queue)
 *
 * The extension facts (struct xraw_facts): with the window build model native (XSPE_WINDOW_MODEL=native,
 * KIT_MODEL_WINDOW_DYNAMIC 0) they are the configure probe's constants (x11facts.h, made by
 * tools/x11probe against the target server): no QueryExtension and no version round trip at start, and the code of
 * an absent extension is not compiled (XRAW_CAN). The one check is folded into the setup reply read anyway: the
 * vendor, the release, the root visual and depth must be the probed server's, else the connection is refused,
 * said; and the version requests an extension needs on every connection (XI2's, XFIXES' [XI2PROTO] [XFIXES])
 * are issued with the baked opcodes and never waited for: their replies are compared when they come, and an
 * error against a baked opcode refuses the connection too. With the model dynamic (KIT_MODEL_WINDOW_DYNAMIC 1)
 * the same struct is filled at run time (xr_query_facts: two round trips, the QueryExtensions then the
 * versions), every extension's code compiled and checked by its presence.
 */
/* POSIX and the socket's ancillary data (CMSG_*): glibc's default set; the BSDs show both unless a strict
   _POSIX_C_SOURCE hides them, so none is defined here */
#ifndef _DEFAULT_SOURCE
#define _DEFAULT_SOURCE 1
#endif
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <netdb.h>
#include <sys/socket.h>
#include <sys/uio.h>
#include <sys/un.h>
#include <netinet/in.h>
#include <netinet/tcp.h>

#include "xfacts.h"
#ifdef CTIL_WINDOW_X11_RAW_IOURING
#include "../unix/uring.h"
#endif

/* ---- the connection ---- */

enum { XR_OUT = 1 << 18, XR_IN = 1 << 18, XR_PEND = 512, XR_FDS = 16 };

#ifdef CTIL_WINDOW_X11_RAW_IOURING
enum { XR_URING_SQ = 32 };
enum {
	XR_UD_MASK    = 0xFu,
	XR_UD_SEND    = 1u,
	XR_UD_RECV    = 2u,
	XR_UD_TIMEOUT = 3u,
	XR_UD_FENCE   = 4u,
	XR_UD_LINKTMO = 5u,
	XR_UD_SETUP   = 6u,
	XR_UD_CANCEL  = 7u
};
enum { XR_REAP_RECV = 1, XR_REAP_SEND = 2 };
#endif

/* the reply kinds xraw's own requests expect (the includer's start at XK_USER) */
enum { XK_NONE, XK_QEXT, XK_VERSION, XK_BIGREQ, XK_RR_RES, XK_PICTFMT, XK_USER };

struct xraw {
	int fd, lost;
	uint8_t *out;                    /* the request ring: bytes [out_sent, out_n) not yet sent */
	uint32_t out_n, out_sent;
	uint8_t *in;                     /* the receive buffer: bytes [in_at, in_n) not yet parsed */
	uint32_t in_n, in_at, in_cap;
	uint32_t seq;                    /* the last request issued (widened, 32 bits) */
	uint32_t done;                   /* the last sequence number the server answered */
	struct { uint32_t seq; uint16_t kind, arg; } pend[XR_PEND];
	uint32_t pend_head, pend_tail;
	int fds[XR_FDS];                 /* fds to send with the next sendmsg (DRI3's buffers) */
	uint32_t nfds;
#ifdef CTIL_WINDOW_X11_RAW_IOURING
	struct uring ring;
	int ring_open, ring_refused;
	uint8_t send_inflight, recv_inflight;
	int tx_fds[XR_FDS];              /* fds held alive while an IORING_OP_SENDMSG is in flight */
	uint32_t tx_nfds;
	struct iovec tx_iov;
	struct msghdr tx_msg;
	union { uint64_t align; char b[CMSG_SPACE(sizeof(int) * XR_FDS)]; } tx_cmsg;
	struct __kernel_timespec wait_ts, fence_ts;
	uint64_t tmo_seq, fence_seq, wait_tmo_active, fence_active;
	int wait_timed_out, fence_done;
#endif
	uint32_t id_base, id_inc, id_mask, id_next;
	uint32_t root, root_visual, black, white, root_mask;
	uint16_t width, height, width_mm, height_mm, max_req;
	uint8_t root_depth, min_keycode, max_keycode, pix_bpp, pix_pad;
	char vendor[64];
	uint32_t release;
	uint64_t issued, completed;      /* counters: requests, completions (replies, events, errors) */
};
static struct xraw X = { .fd = -1 };

/* the includer's completion handlers: an event (P, LEN bytes: 32, or a GenericEvent's 32 + 4 x length); a
   reply to a request of KIND / ARG (xr_expect), P NULL with ERR the error when the server refused it; an error
   no reply waited for */
static inline void xr_on_event(const uint8_t *p, uint32_t len);
static inline void xr_on_reply(uint16_t kind, uint16_t arg, uint32_t seq, const uint8_t *p, uint32_t len, const uint8_t *err);
static inline void xr_on_error(uint32_t seq, const uint8_t *err);

static inline void put16(uint8_t *p, uint32_t v) { uint16_t x = (uint16_t)v; memcpy(p, &x, 2); }
static inline void put32(uint8_t *p, uint32_t v) { memcpy(p, &v, 4); }
static inline void put64(uint8_t *p, uint64_t v) { memcpy(p, &v, 8); }
static inline uint16_t get16(const uint8_t *p) { uint16_t x; memcpy(&x, p, 2); return x; }
static inline uint32_t get32(const uint8_t *p) { uint32_t x; memcpy(&x, p, 4); return x; }
static inline uint64_t get64(const uint8_t *p) { uint64_t x; memcpy(&x, p, 8); return x; }
static inline uint32_t pad4(uint32_t n) { return (n + 3) & ~3u; }

/* a sequence number of 16 bits widened against the last issued: the server answers in order, and fewer than
   65536 requests are ever in flight (the ring holds at most XR_OUT / 4) */
static inline uint32_t xr_widen(uint16_t s)
{
	return X.seq - (uint16_t)((uint16_t)X.seq - s);
}

static inline int xr_after(uint32_t a, uint32_t b) { return (int32_t)(a - b) > 0; }

/* a new resource id from the setup's base and mask */
static inline uint32_t xr_id(void)
{
	return X.id_base | ((X.id_next++ * X.id_inc) & X.id_mask);
}

/* ---- sending, receiving and waiting ---- */

static inline void xr_read(void);
static inline void xr_wait(uint32_t seq);
static inline void xr_packet(const uint8_t *p, uint32_t len);

/* the fd exposed to the frame loop's multiplexed wait (CTIL_WIN_NATIVE_FD) */
static inline int xr_native_fd(void)
{
#ifdef CTIL_WINDOW_X11_RAW_IOURING
	return X.ring_open ? X.ring.fd : -1;
#else
	return X.fd;
#endif
}

/* dispatch every complete packet currently buffered in X.in */
static inline void xr_dispatch(void)
{
	while (X.in_n - X.in_at >= 32) {
		const uint8_t *p = X.in + X.in_at;
		uint32_t len = 32;
		if (p[0] == 1 || (p[0] & 0x7F) == 35)   /* a reply, a GenericEvent: 32 + 4 x length */
			len += 4 * get32(p + 4);
		if (X.in_n - X.in_at < len)
			break;
		X.in_at += len;
		xr_packet(p, len);
	}
#ifdef CTIL_WINDOW_X11_RAW_IOURING
	if (!X.recv_inflight && X.in_at == X.in_n)
		X.in_at = X.in_n = 0;
#else
	if (X.in_at == X.in_n)
		X.in_at = X.in_n = 0;
#endif
}

#ifdef CTIL_WINDOW_X11_RAW_IOURING

/* reap all currently available CQEs without a syscall -> bitmask of XR_REAP_RECV / XR_REAP_SEND */
static inline int xr_uring_reap(void)
{
	int got = 0;
	if (!X.ring_open)
		return 0;
	URING_EACH_CQE(&X.ring, data, res, {
		uint64_t kind = data & XR_UD_MASK;
		uint64_t gen = data >> 4;
		switch (kind) {
		case XR_UD_SEND:
			X.send_inflight = 0;
			got |= XR_REAP_SEND;
			if (res > 0) {
				if (X.tx_nfds) {
					uint32_t i;
					for (i = 0; i < X.tx_nfds; i++)
						close(X.tx_fds[i]);
					X.tx_nfds = 0;
				}
				X.out_sent += (uint32_t)res;
				if (X.out_sent == X.out_n)
					X.out_sent = X.out_n = 0;
			} else if (res == 0) {
				X.lost = 1;
			} else if (res != -EINTR && res != -EAGAIN && res != -EWOULDBLOCK) {
				X.lost = 1;
			}
			break;
		case XR_UD_RECV:
			X.recv_inflight = 0;
			got |= XR_REAP_RECV;
			if (res > 0) {
				X.in_n += (uint32_t)res;
			} else if (res == 0) {
				X.lost = 1;
			} else if (res != -EINTR && res != -EAGAIN && res != -EWOULDBLOCK && res != -ECANCELED) {
				X.lost = 1;
			}
			break;
		case XR_UD_TIMEOUT:
			if (X.wait_tmo_active && gen == X.wait_tmo_active && res == -ETIME)
				X.wait_timed_out = 1;
			break;
		case XR_UD_FENCE:
			if (X.fence_active && gen == X.fence_active)
				X.fence_done = 1;
			break;
		case XR_UD_LINKTMO:
		case XR_UD_CANCEL:
		default:
			break;
		}
	});
	return got;
}

static inline struct io_uring_sqe *xr_uring_get_sqe(void)
{
	struct io_uring_sqe *e = uring_sqe(&X.ring);
	if (!e) {
		if (uring_submit(&X.ring, 0) < 0) {
			X.lost = 1;
			return NULL;
		}
		e = uring_sqe(&X.ring);
	}
	return e;
}

/* queue an asynchronous IORING_OP_RECV into X.in (only when none is in flight, so X.in can safely compact/grow) */
static inline void xr_uring_arm_recv(void)
{
	struct io_uring_sqe *e;
	if (!X.ring_open || X.lost || X.recv_inflight)
		return;
	if (X.in_at == X.in_n)
		X.in_at = X.in_n = 0;
	if (X.in_n == X.in_cap) {
		if (X.in_at) {
			memmove(X.in, X.in + X.in_at, X.in_n - X.in_at);
			X.in_n -= X.in_at;
			X.in_at = 0;
		} else {
			uint8_t *b = realloc(X.in, X.in_cap * 2);
			if (!b) {
				X.lost = 1;
				return;
			}
			X.in = b;
			X.in_cap *= 2;
		}
	}
	e = xr_uring_get_sqe();
	if (!e)
		return;
	e->opcode = IORING_OP_RECV;
	e->fd = X.fd;
	e->addr = (uint64_t)(uintptr_t)(X.in + X.in_n);
	e->len = X.in_cap - X.in_n;
	e->msg_flags = 0;
	e->user_data = XR_UD_RECV;
	X.recv_inflight = 1;
}

/* queue an IORING_OP_SENDMSG of unsent bytes [X.out_sent, X.out_n) and any queued SCM_RIGHTS fds */
static inline void xr_uring_arm_send(void)
{
	struct io_uring_sqe *e;
	if (!X.ring_open || X.lost || X.send_inflight || X.out_sent >= X.out_n)
		return;
	if (X.tx_nfds == 0 && X.nfds > 0) {
		memcpy(X.tx_fds, X.fds, sizeof(int) * X.nfds);
		X.tx_nfds = X.nfds;
		X.nfds = 0;
	}
	X.tx_iov.iov_base = X.out + X.out_sent;
	X.tx_iov.iov_len = X.out_n - X.out_sent;
	memset(&X.tx_msg, 0, sizeof X.tx_msg);
	X.tx_msg.msg_iov = &X.tx_iov;
	X.tx_msg.msg_iovlen = 1;
	if (X.tx_nfds) {
		/* the fds ride with the first byte still unsent: the server takes them before the request they
		   belong to, which is at or after it [DRI3PROTO]; closed only once the CQE confirms bytes went out */
		struct cmsghdr *cm = (struct cmsghdr *)X.tx_cmsg.b;
		memset(&X.tx_cmsg, 0, sizeof X.tx_cmsg);
		X.tx_msg.msg_control = X.tx_cmsg.b;
		X.tx_msg.msg_controllen = CMSG_SPACE(sizeof(int) * X.tx_nfds);
		cm->cmsg_level = SOL_SOCKET;
		cm->cmsg_type = SCM_RIGHTS;
		cm->cmsg_len = CMSG_LEN(sizeof(int) * X.tx_nfds);
		memcpy(CMSG_DATA(cm), X.tx_fds, sizeof(int) * X.tx_nfds);
	}
	e = xr_uring_get_sqe();
	if (!e)
		return;
	e->opcode = IORING_OP_SENDMSG;
	e->fd = X.fd;
	e->addr = (uint64_t)(uintptr_t)&X.tx_msg;
	e->msg_flags = MSG_NOSIGNAL;
	e->user_data = XR_UD_SEND;
	X.send_inflight = 1;
}

/* wait up to TIMEOUT_MS for a socket send/recv completion via IORING_OP_TIMEOUT -> 1 activity/lost, 0 timeout */
static inline int xr_poll_wait(int timeout_ms)
{
	struct io_uring_sqe *e;
	uint64_t tmo;
	int got;
	if (!X.ring_open || X.lost)
		return 1;
	got = xr_uring_reap();
	if (got || X.lost)
		return 1;
	xr_uring_arm_send();
	xr_uring_arm_recv();
	if (X.lost)
		return 1;
	X.wait_ts.tv_sec = timeout_ms / 1000;
	X.wait_ts.tv_nsec = (long long)(timeout_ms % 1000) * 1000000LL;
	tmo = ++X.tmo_seq;
	X.wait_tmo_active = tmo;
	X.wait_timed_out = 0;
	e = xr_uring_get_sqe();
	if (e) {
		e->opcode = IORING_OP_TIMEOUT;
		e->fd = -1;
		e->addr = (uint64_t)(uintptr_t)&X.wait_ts;
		e->len = 1;
		e->off = 0; /* pure timer: never prematurely ended by stale CQEs */
		e->timeout_flags = 0;
		e->user_data = (tmo << 4) | XR_UD_TIMEOUT;
	}
	while (!got && !X.wait_timed_out && !X.lost) {
		int r = uring_submit(&X.ring, 1);
		if (r < 0) {
			X.lost = 1;
			break;
		}
		got |= xr_uring_reap();
	}
	X.wait_tmo_active = 0;
	if (!X.wait_timed_out && !X.lost) {
		e = xr_uring_get_sqe();
		if (e) {
			e->opcode = IORING_OP_TIMEOUT_REMOVE;
			e->fd = -1;
			e->addr = (tmo << 4) | XR_UD_TIMEOUT;
			e->timeout_flags = 0;
			e->user_data = XR_UD_CANCEL;
		}
		if (!(got & XR_REAP_RECV))
			uring_submit(&X.ring, 0);
	}
	return got || X.lost ? 1 : 0;
}

/* wait up to TIMEOUT_MS for an external fd (a DRI3 acquire sync file) via linked POLL_ADD + LINK_TIMEOUT */
static inline void xr_wait_fd(int fd, int timeout_ms)
{
	struct io_uring_sqe *e1, *e2;
	unsigned tail, head, free_sq;
	uint64_t fseq;
	if (!X.ring_open)
		return;
	tail = *X.ring.sq_tail + X.ring.queued;
	head = __atomic_load_n(X.ring.sq_head, __ATOMIC_ACQUIRE);
	free_sq = X.ring.entries - (tail - head);
	if (free_sq < 2 && uring_submit(&X.ring, 0) < 0)
		return;
	X.fence_ts.tv_sec = timeout_ms / 1000;
	X.fence_ts.tv_nsec = (long long)(timeout_ms % 1000) * 1000000LL;
	fseq = ++X.fence_seq;
	X.fence_active = fseq;
	X.fence_done = 0;
	e1 = uring_sqe(&X.ring);
	if (!e1) {
		X.fence_active = 0;
		return;
	}
	e1->opcode = IORING_OP_POLL_ADD;
	e1->fd = fd;
	e1->poll32_events = POLLIN;
	e1->flags = IOSQE_IO_LINK;
	e1->user_data = (fseq << 4) | XR_UD_FENCE;
	e2 = uring_sqe(&X.ring);
	if (!e2) {
		e1->flags = 0;
		X.fence_active = 0;
		return;
	}
	e2->opcode = IORING_OP_LINK_TIMEOUT;
	e2->fd = -1;
	e2->addr = (uint64_t)(uintptr_t)&X.fence_ts;
	e2->len = 1;
	e2->timeout_flags = 0;
	e2->user_data = XR_UD_LINKTMO;
	while (!X.fence_done) {
		int r = uring_submit(&X.ring, 1);
		if (r < 0)
			break;
		xr_uring_reap();
	}
	X.fence_active = 0;
}

/* synchronous setup helpers used only during xr_connect before steady-state async ops are armed */
static inline int xr_uring_setup_op(struct io_uring_sqe *e)
{
	int32_t out = -EIO;
	int done = 0;
	e->user_data = XR_UD_SETUP;
	while (!done) {
		int r = uring_submit(&X.ring, 1);
		if (r < 0)
			return r;
		URING_EACH_CQE(&X.ring, data, res, {
			if (data == XR_UD_SETUP) {
				out = res;
				done = 1;
			}
		});
	}
	return out;
}

static inline int xr_uring_connect(int fd, const struct sockaddr *sa, socklen_t salen)
{
	for (;;) {
		struct io_uring_sqe *e = uring_sqe(&X.ring);
		int r;
		if (!e)
			return -ENOMEM;
		e->opcode = IORING_OP_CONNECT;
		e->fd = fd;
		e->addr = (uint64_t)(uintptr_t)sa;
		e->off = (uint64_t)salen;
		r = xr_uring_setup_op(e);
		if (r == -EINTR)
			continue;
		return r;
	}
}

static inline int xr_uring_send_all(int fd, const uint8_t *buf, size_t len)
{
	size_t off = 0;
	while (off < len) {
		struct io_uring_sqe *e = uring_sqe(&X.ring);
		int r;
		if (!e)
			return -1;
		e->opcode = IORING_OP_SEND;
		e->fd = fd;
		e->addr = (uint64_t)(uintptr_t)(buf + off);
		e->len = (uint32_t)(len - off);
		e->msg_flags = MSG_NOSIGNAL;
		r = xr_uring_setup_op(e);
		if (r == -EINTR)
			continue;
		if (r <= 0)
			return -1;
		off += (size_t)r;
	}
	return 0;
}

static inline int xr_uring_recv_all(int fd, uint8_t *buf, size_t len)
{
	size_t off = 0;
	while (off < len) {
		struct io_uring_sqe *e = uring_sqe(&X.ring);
		int r;
		if (!e)
			return -1;
		e->opcode = IORING_OP_RECV;
		e->fd = fd;
		e->addr = (uint64_t)(uintptr_t)(buf + off);
		e->len = (uint32_t)(len - off);
		e->msg_flags = 0;
		r = xr_uring_setup_op(e);
		if (r == -EINTR)
			continue;
		if (r <= 0)
			return -1;
		off += (size_t)r;
	}
	return 0;
}

/* the ring's unsent bytes, and the fds queued, in one non-blocking io_uring SENDMSG -> 0, or -1 when lost */
static inline int xr_flush(void)
{
	if (!X.ring_open)
		return X.lost ? -1 : 0;
	for (;;) {
		uint32_t prev_sent;
		int r;
		xr_uring_reap();
		if (X.lost)
			return -1;
		if (!X.send_inflight && X.out_sent == X.out_n) {
			X.out_sent = X.out_n = 0;
			break;
		}
		if (X.send_inflight)
			break;
		prev_sent = X.out_sent;
		xr_uring_arm_send();
		if (X.lost)
			return -1;
		r = uring_submit(&X.ring, 0);
		if (r < 0) {
			X.lost = 1;
			return -1;
		}
		xr_uring_reap();
		if (X.lost)
			return -1;
		if (X.send_inflight || X.out_sent == X.out_n) {
			if (!X.send_inflight)
				X.out_sent = X.out_n = 0;
			break;
		}
		if (X.out_sent == prev_sent)
			break;
	}
	/* if an armed recv completed while flushing, dispatch it and keep recv armed for X.ring.fd */
	if (!X.lost && !X.recv_inflight)
		xr_read();
	return X.lost ? -1 : 0;
}

/* room for BYTES more in the ring: flushed first; with the server taking nothing, waited on io_uring */
static inline void xr_room(uint32_t bytes)
{
	while (X.out_n + bytes > XR_OUT && !X.lost) {
		xr_flush();
		if (!X.send_inflight && X.out_sent) {
			memmove(X.out, X.out + X.out_sent, X.out_n - X.out_sent);
			X.out_n -= X.out_sent;
			X.out_sent = 0;
		}
		if (X.out_n + bytes <= XR_OUT)
			return;
		xr_poll_wait(1000);
		xr_read();   /* a server that writes before it reads more: its replies taken */
	}
}

#else /* POSIX sendmsg / recv / poll (x11_raw, tools/x11probe) */

static inline int xr_poll_wait(int timeout_ms)
{
	struct pollfd p = { X.fd, POLLIN | (X.out_n != X.out_sent ? POLLOUT : 0), 0 };
	int r;
	do
		r = poll(&p, 1, timeout_ms);
	while (r < 0 && errno == EINTR);
	return r > 0;
}

static inline void xr_wait_fd(int fd, int timeout_ms)
{
	struct pollfd q = { fd, POLLIN, 0 };
	poll(&q, 1, timeout_ms);
}

/* the ring's unsent bytes, and the fds queued, in one sendmsg without waiting -> 0, or -1 when the connection
   is lost; what the socket does not take stays */
static inline int xr_flush(void)
{
	while (X.out_sent < X.out_n && !X.lost) {
		struct msghdr m;
		struct iovec v = { X.out + X.out_sent, X.out_n - X.out_sent };
		union { struct cmsghdr h; char b[CMSG_SPACE(sizeof(int) * XR_FDS)]; } c;
		ssize_t k;
		memset(&m, 0, sizeof m);
		m.msg_iov = &v;
		m.msg_iovlen = 1;
		if (X.nfds) {
			/* the fds ride with the first byte still unsent: the server takes them before the request they
			   belong to, which is at or after it [DRI3PROTO] */
			memset(&c, 0, sizeof c);
			m.msg_control = c.b;
			m.msg_controllen = CMSG_SPACE(sizeof(int) * X.nfds);
			c.h.cmsg_level = SOL_SOCKET;
			c.h.cmsg_type = SCM_RIGHTS;
			c.h.cmsg_len = CMSG_LEN(sizeof(int) * X.nfds);
			memcpy(CMSG_DATA(&c.h), X.fds, sizeof(int) * X.nfds);
		}
		k = sendmsg(X.fd, &m, MSG_NOSIGNAL);
		if (k < 0) {
			if (errno == EINTR)
				continue;
			if (errno == EAGAIN || errno == EWOULDBLOCK)
				return 0;
			X.lost = 1;
			return -1;
		}
		if (X.nfds) {
			uint32_t i;
			for (i = 0; i < X.nfds; i++)
				close(X.fds[i]);
			X.nfds = 0;
		}
		X.out_sent += (uint32_t)k;
	}
	if (X.out_sent == X.out_n)
		X.out_sent = X.out_n = 0;
	return X.lost ? -1 : 0;
}

/* room for BYTES more in the ring: flushed first; with the server taking nothing, its POLLOUT waited for (the
   one wait on the issue side: :on :queue) */
static inline void xr_room(uint32_t bytes)
{
	while (X.out_n + bytes > XR_OUT && !X.lost) {
		struct pollfd p = { X.fd, POLLOUT | POLLIN, 0 };
		if (X.out_sent) {
			memmove(X.out, X.out + X.out_sent, X.out_n - X.out_sent);
			X.out_n -= X.out_sent;
			X.out_sent = 0;
			if (X.out_n + bytes <= XR_OUT)
				return;
		}
		xr_flush();
		if (X.out_n + bytes <= XR_OUT)
			return;
		poll(&p, 1, 1000);
		if (p.revents & POLLIN)
			xr_read();   /* a server that writes before it reads more: its replies taken */
	}
}
#endif

/* issue a request of BYTES (a multiple of 4), the major opcode MAJOR and the byte DATA (a minor opcode, or a
   core request's data byte) -> its bytes in the ring, to be filled; its length field written. X.seq is its
   sequence number */
static inline uint8_t *xr_req(uint8_t major, uint8_t data, uint32_t bytes)
{
	static uint8_t sink[XR_OUT];
	uint8_t *p;
	xr_room(bytes);
	if (X.lost)
		return memset(sink, 0, bytes);
	p = X.out + X.out_n;
	X.out_n += bytes;
	memset(p, 0, bytes);
	p[0] = major;
	p[1] = data;
	put16(p + 2, bytes / 4);
	X.seq++;
	X.issued++;
	return p;
}

/* the request just issued has a reply: KIND and ARG find its handler */
static inline uint32_t xr_expect(uint16_t kind, uint16_t arg)
{
	uint32_t t = X.pend_tail % XR_PEND;
	if (X.pend_tail - X.pend_head == XR_PEND) {
		/* more replies in flight than the table holds: wait for the oldest (never in a frame's path) */
		xr_wait(X.pend[X.pend_head % XR_PEND].seq);
	}
	X.pend[t].seq = X.seq;
	X.pend[t].kind = kind;
	X.pend[t].arg = arg;
	X.pend_tail++;
	return X.seq;
}

/* ---- receiving ---- */

/* one complete packet at P (LEN bytes) */
static inline void xr_packet(const uint8_t *p, uint32_t len)
{
	uint32_t seq = xr_widen(get16(p + 2));
	X.completed++;
	if (!xr_after(X.done, seq))
		X.done = seq;
	if (p[0] == 0) {
		/* an error: the pending reply of its request, if it had one, ends with it */
		if (X.pend_head != X.pend_tail && X.pend[X.pend_head % XR_PEND].seq == seq) {
			uint32_t h = X.pend_head++ % XR_PEND;
			xr_on_reply(X.pend[h].kind, X.pend[h].arg, seq, NULL, 0, p);
		} else {
			xr_on_error(seq, p);
		}
	} else if (p[0] == 1) {
		/* a reply: requests before it whose replies did not come (none should) are dropped */
		while (X.pend_head != X.pend_tail && xr_after(seq, X.pend[X.pend_head % XR_PEND].seq))
			X.pend_head++;
		if (X.pend_head != X.pend_tail && X.pend[X.pend_head % XR_PEND].seq == seq) {
			uint32_t h = X.pend_head++ % XR_PEND;
			xr_on_reply(X.pend[h].kind, X.pend[h].arg, seq, p, len, NULL);
		}
	} else {
		xr_on_event(p, len);
	}
}

/* what the socket has now, without waiting; every complete packet dispatched in place */
static inline void xr_read(void)
{
#ifdef CTIL_WINDOW_X11_RAW_IOURING
	if (!X.ring_open || X.lost)
		return;
	for (;;) {
		uint32_t prev_n = X.in_n;
		int r;
		xr_uring_reap();
		xr_dispatch();
		if (X.lost || X.recv_inflight)
			break;
		xr_uring_arm_recv();
		if (X.lost || !X.recv_inflight)
			break;
		r = uring_submit(&X.ring, 0);
		if (r < 0) {
			X.lost = 1;
			break;
		}
		xr_uring_reap();
		xr_dispatch();
		if (X.lost || X.recv_inflight)
			break;
		if (X.in_n == prev_n)
			break;
	}
#else
	for (;;) {
		ssize_t k;
		if (X.in_n == X.in_cap) {
			/* the buffer full: the parsed bytes dropped, or (a packet larger than it, once) a larger buffer */
			if (X.in_at) {
				memmove(X.in, X.in + X.in_at, X.in_n - X.in_at);
				X.in_n -= X.in_at;
				X.in_at = 0;
			} else {
				uint8_t *b = realloc(X.in, X.in_cap * 2);
				if (!b) {
					X.lost = 1;
					return;
				}
				X.in = b;
				X.in_cap *= 2;
			}
		}
		k = recv(X.fd, X.in + X.in_n, X.in_cap - X.in_n, 0);
		if (k == 0) {
			X.lost = 1;
			return;
		}
		if (k < 0) {
			if (errno == EINTR)
				continue;
			if (errno != EAGAIN && errno != EWOULDBLOCK)
				X.lost = 1;
			break;
		}
		X.in_n += (uint32_t)k;
		xr_dispatch();
		if ((uint32_t)k < 4096)
			break;
	}
#endif
}

/* block until the server has answered SEQ (a round trip: never in a frame's path) */
static inline void xr_wait(uint32_t seq)
{
	while (xr_after(seq, X.done) && !X.lost) {
		xr_flush();
		xr_read();
		if (!xr_after(seq, X.done) || X.lost)
			break;
		if (!xr_poll_wait(5000)) {
			fprintf(stderr, "window: the X server has not answered request %u in 5 s\n", seq);
			X.lost = 1;
			return;
		}
		xr_read();
	}
}

/* ---- the connection's setup ---- */

/* the authority file's MIT-MAGIC-COOKIE-1 for FAMILY / ADDR (LEN bytes) and display NUM -> its 16 bytes in COOKIE,
   1; 0 for none [XPROTO "Connection Setup"] (the file's records: family, address, number, name, data, each
   counted string a 2-byte big-endian length) */
static inline int xr_cookie(uint16_t family, const void *addr, uint32_t alen, const char *num, uint8_t cookie[16])
{
	char path[512];
	const char *env = getenv("XAUTHORITY");
	FILE *f;
	int found = 0;
	if (env && *env) {
		snprintf(path, sizeof path, "%s", env);
	} else {
		const char *home = getenv("HOME");
		if (!home)
			return 0;
		snprintf(path, sizeof path, "%s/.Xauthority", home);
	}
	f = fopen(path, "rb");
	if (!f)
		return 0;
	for (;;) {
		uint8_t h[2];
		char field[4][256];
		uint32_t n[4], i;
		int bad = 0;
		uint16_t fam;
		if (fread(h, 1, 2, f) != 2)
			break;
		fam = (uint16_t)(h[0] << 8 | h[1]);
		for (i = 0; i < 4; i++) {
			if (fread(h, 1, 2, f) != 2) {
				bad = 1;
				break;
			}
			n[i] = (uint32_t)(h[0] << 8 | h[1]);
			if (n[i] > 255 || fread(field[i], 1, n[i], f) != n[i]) {
				bad = 1;
				break;
			}
			field[i][n[i]] = 0;
		}
		if (bad)
			break;
		/* 256 FamilyLocal, 65535 FamilyWild: any address */
		if ((fam == 65535 || (fam == family && n[0] == alen && !memcmp(field[0], addr, alen))) &&
		    (n[1] == 0 || !strcmp(field[1], num)) && n[2] == 18 && !memcmp(field[2], "MIT-MAGIC-COOKIE-1", 18) &&
		    n[3] == 16) {
			memcpy(cookie, field[3], 16);
			found = 1;
			break;
		}
	}
	fclose(f);
	return found;
}

/* connect to DISPLAY ([host]:n[.s]; no host or "unix": the Unix socket /tmp/.X11-unix/Xn, else TCP 6000 + n),
   authenticated with the authority file's cookie, the setup reply read (the one blocking round trip of a
   connection) -> 0, or -1 said */
static inline int xr_connect(const char *display)
{
	char host[256], num[16];
	const char *colon;
	int n, screen = 0, family = 256;
	uint8_t cookie[16], addr[16];
	uint32_t alen = 0;
	int have_cookie;
	uint8_t setup[48];
	uint32_t setup_n;
	if (!display || !(colon = strrchr(display, ':')) || (size_t)(colon - display) >= sizeof host)
		return -1;
#ifdef CTIL_WINDOW_X11_RAW_IOURING
	{
		int r = uring_open(&X.ring, XR_URING_SQ);
		if (r < 0) {
			if (!X.ring_refused) {
				const char *why = r == -ENOSYS ? "no io_uring in this kernel" :
				                  r == -EPERM  ? "kernel.io_uring_disabled, a seccomp filter or SELinux" :
				                                 strerror(-r);
				fprintf(stderr, "window: XSPE_WINDOW_HOST is x11_raw_iouring, and this host refuses "
				                "io_uring_setup (%d, %s)\n", r, why);
				X.ring_refused = 1;
			}
			return -1;
		}
		X.ring_open = 1;
		X.send_inflight = X.recv_inflight = 0;
		X.tx_nfds = 0;
		X.wait_tmo_active = X.fence_active = 0;
		X.wait_timed_out = X.fence_done = 0;
	}
#endif
	memcpy(host, display, (size_t)(colon - display));
	host[colon - display] = 0;
	n = atoi(colon + 1);
	if (strchr(colon, '.'))
		screen = atoi(strchr(colon, '.') + 1);
	snprintf(num, sizeof num, "%d", n);
	if (!host[0] || !strcmp(host, "unix")) {
		struct sockaddr_un su;
		memset(&su, 0, sizeof su);
		su.sun_family = AF_UNIX;
		snprintf(su.sun_path, sizeof su.sun_path, "/tmp/.X11-unix/X%d", n);
		X.fd = socket(AF_UNIX, SOCK_STREAM, 0);
#ifdef CTIL_WINDOW_X11_RAW_IOURING
		if (X.fd < 0 || xr_uring_connect(X.fd, (struct sockaddr *)&su, sizeof su) < 0)
			goto fail;
#else
		if (X.fd < 0 || connect(X.fd, (struct sockaddr *)&su, sizeof su) < 0)
			goto fail;
#endif
	} else {
		struct addrinfo hints, *ai, *a;
		char port[16];
		int one = 1;
		memset(&hints, 0, sizeof hints);
		hints.ai_family = AF_UNSPEC;
		hints.ai_socktype = SOCK_STREAM;
		snprintf(port, sizeof port, "%d", 6000 + n);
		if (getaddrinfo(host, port, &hints, &ai))
			goto fail;
		for (a = ai; a; a = a->ai_next) {
			X.fd = socket(a->ai_family, a->ai_socktype, a->ai_protocol);
#ifdef CTIL_WINDOW_X11_RAW_IOURING
			if (X.fd >= 0 && xr_uring_connect(X.fd, a->ai_addr, a->ai_addrlen) == 0)
				break;
#else
			if (X.fd >= 0 && connect(X.fd, a->ai_addr, a->ai_addrlen) == 0)
				break;
#endif
			if (X.fd >= 0)
				close(X.fd);
			X.fd = -1;
		}
		if (a && a->ai_family == AF_INET) {
			struct sockaddr_in *si = (struct sockaddr_in *)a->ai_addr;
			uint32_t ip = ntohl(si->sin_addr.s_addr);
			if ((ip >> 24) != 127) {
				family = 0;   /* FamilyInternet */
				memcpy(addr, &si->sin_addr, 4);
				alen = 4;
			}
		}
		freeaddrinfo(ai);
		if (X.fd < 0)
			goto fail;
		setsockopt(X.fd, IPPROTO_TCP, TCP_NODELAY, &one, sizeof one);
	}
	if (family == 256) {
		/* a local connection's authority is the host's name */
		char hn[256];
		if (gethostname(hn, sizeof hn))
			hn[0] = 0;
		hn[sizeof hn - 1] = 0;
		alen = (uint32_t)strlen(hn);
		have_cookie = xr_cookie(256, hn, alen, num, cookie);
	} else {
		have_cookie = xr_cookie((uint16_t)family, addr, alen, num, cookie);
	}
	/* the setup request: our byte order (the host's: every field after is native), 11.0, the cookie */
	memset(setup, 0, sizeof setup);
	{
		uint16_t one = 1;
		uint8_t little;
		memcpy(&little, &one, 1);
		setup[0] = little ? 0x6C : 0x42;   /* 'l' least significant first, 'B' most */
	}
	put16(setup + 2, 11);
	put16(setup + 4, 0);
	if (have_cookie) {
		put16(setup + 6, 18);
		put16(setup + 8, 16);
		memcpy(setup + 12, "MIT-MAGIC-COOKIE-1", 18);
		memcpy(setup + 32, cookie, 16);
		setup_n = 48;
	} else {
		setup_n = 12;
	}
#ifdef CTIL_WINDOW_X11_RAW_IOURING
	if (xr_uring_send_all(X.fd, setup, setup_n) < 0)
		goto fail;
#else
	if (write(X.fd, setup, setup_n) != (ssize_t)setup_n)
		goto fail;
#endif
	{
		uint8_t h[8], *b;
		uint32_t extra, k, nvend, nfmt, nscr, i, at;
#ifdef CTIL_WINDOW_X11_RAW_IOURING
		if (xr_uring_recv_all(X.fd, h, 8) < 0)
			goto fail;
		extra = 4u * get16(h + 6);
		b = malloc(extra ? extra : 1);
		if (!b || xr_uring_recv_all(X.fd, b, extra) < 0) {
			free(b);
			goto fail;
		}
#else
		if (recv(X.fd, h, 8, MSG_WAITALL) != 8)
			goto fail;
		extra = 4u * get16(h + 6);
		b = malloc(extra ? extra : 1);
		if (!b || recv(X.fd, b, extra, MSG_WAITALL) != (ssize_t)extra) {
			free(b);
			goto fail;
		}
#endif
		if (h[0] != 1) {
			fprintf(stderr, "window: the X server %s refused the connection: %.*s\n", display,
				(int)(h[0] == 0 ? h[1] : extra), (const char *)b);
			free(b);
			goto fail;
		}
		X.release = get32(b);
		X.id_base = get32(b + 4);
		X.id_mask = get32(b + 8);
		X.id_inc = X.id_mask & (~X.id_mask + 1);
		nvend = get16(b + 16);
		X.max_req = get16(b + 18);
		nscr = b[20];
		nfmt = b[21];
		X.min_keycode = b[26];
		X.max_keycode = b[27];
		k = nvend < sizeof X.vendor - 1 ? nvend : (uint32_t)sizeof X.vendor - 1;
		memcpy(X.vendor, b + 32, k);
		X.vendor[k] = 0;
		at = 32 + pad4(nvend);
		for (i = 0; i < nfmt; i++, at += 8)
			if (b[at] == 24) {
				X.pix_bpp = b[at + 1];
				X.pix_pad = b[at + 2];
			}
		for (i = 0; i < nscr && at + 40 <= extra; i++) {
			uint32_t d, nd = b[at + 39];
			if ((int)i == screen) {
				X.root = get32(b + at);
				X.white = get32(b + at + 8);
				X.black = get32(b + at + 12);
				X.root_mask = get32(b + at + 16);
				X.width = get16(b + at + 20);
				X.height = get16(b + at + 22);
				X.width_mm = get16(b + at + 24);
				X.height_mm = get16(b + at + 26);
				X.root_visual = get32(b + at + 32);
				X.root_depth = b[at + 38];
			}
			at += 40;
			for (d = 0; d < nd; d++)
				at += 8 + 24u * get16(b + at + 2);
		}
		free(b);
		if (!X.root) {
			fprintf(stderr, "window: the X server %s has no screen %d\n", display, screen);
			goto fail;
		}
	}
#ifndef CTIL_WINDOW_X11_RAW_IOURING
	fcntl(X.fd, F_SETFL, fcntl(X.fd, F_GETFL) | O_NONBLOCK);
#endif
	fcntl(X.fd, F_SETFD, FD_CLOEXEC);
	if (!X.out)
		X.out = malloc(XR_OUT);
	if (!X.in) {
		X.in = malloc(XR_IN);
		X.in_cap = XR_IN;
	}
	if (!X.out || !X.in)
		goto fail;
	X.out_n = X.out_sent = X.in_n = X.in_at = 0;
	X.seq = X.done = 0;
	X.pend_head = X.pend_tail = 0;
	X.id_next = 1;
	X.lost = 0;
#ifdef CTIL_WINDOW_X11_RAW_IOURING
	xr_uring_arm_recv();
	if (uring_submit(&X.ring, 0) < 0)
		goto fail;
#endif
	return 0;
fail:
#ifdef CTIL_WINDOW_X11_RAW_IOURING
	if (X.ring_open) {
		uring_close(&X.ring);
		X.ring_open = 0;
	}
	X.send_inflight = X.recv_inflight = 0;
#endif
	if (X.fd >= 0)
		close(X.fd);
	X.fd = -1;
	return -1;
}

static inline void xr_disconnect(void)
{
	if (X.fd >= 0) {
		xr_flush();
#ifdef CTIL_WINDOW_X11_RAW_IOURING
		while (X.send_inflight && !X.lost)
			if (!xr_poll_wait(1000))
				break;
#endif
	}
#ifdef CTIL_WINDOW_X11_RAW_IOURING
	if (X.ring_open) {
		uring_close(&X.ring);
		X.ring_open = 0;
	}
	X.send_inflight = X.recv_inflight = 0;
	X.wait_tmo_active = X.fence_active = 0;
	while (X.tx_nfds)
		close(X.tx_fds[--X.tx_nfds]);
#endif
	if (X.fd >= 0)
		close(X.fd);
	X.fd = -1;
	while (X.nfds)
		close(X.fds[--X.nfds]);
}

/* ---- the facts: asked (dynamic), or checked (native) ---- */

/* issue extension E's version request (each connection's own: XI2 and XFIXES refuse their requests without it),
   its reply XK_VERSION */
static inline void xr_ask_version(uint32_t e)
{
	uint8_t *p;
	if (!XF.ext[e].present)
		return;
	switch (e) {
	case XE_BIGREQ:
		xr_req(XF.ext[e].major, 0, 4);                     /* BigReqEnable [BIGREQ] */
		xr_expect(XK_BIGREQ, 0);
		return;
	case XE_SHM:
		xr_req(XF.ext[e].major, 0, 4);                     /* ShmQueryVersion [MIT-SHM] */
		break;
	case XE_XI:
		p = xr_req(XF.ext[e].major, 47, 8);                /* XIQueryVersion [XI2PROTO] */
		put16(p + 4, xr_ext_want[e][0]);
		put16(p + 6, xr_ext_want[e][1]);
		break;
	default:
		p = xr_req(XF.ext[e].major, 0, 12);                /* <ext>QueryVersion: two CARD32 */
		put32(p + 4, xr_ext_want[e][0]);
		put32(p + 8, xr_ext_want[e][1]);
		break;
	}
	xr_expect(XK_VERSION, (uint16_t)e);
}

/* the version in a reply to E's version request */
static inline void xr_version_of(uint32_t e, const uint8_t *p, uint16_t *maj, uint16_t *min)
{
	if (e == XE_SHM || e == XE_XI) {
		*maj = get16(p + 8);
		*min = get16(p + 10);
	} else {
		*maj = (uint16_t)get32(p + 8);
		*min = (uint16_t)get32(p + 12);
	}
}

static int xr_refused;   /* the native build's check failed: the server is not the probed one */

static inline void xr_refuse(const char *what)
{
	if (!xr_refused)
		fprintf(stderr, "window: this X server is not the one the build probed ("
			"XSPE_WINDOW_MODEL=native): %s. Rebuild against it, or with XSPE_WINDOW_MODEL=dynamic (queried at run "
			"time)\n", what);
	xr_refused = 1;
}

/* the replies of xraw's own requests; 1 when KIND was one */
static inline int xr_facts_reply(uint16_t kind, uint16_t arg, const uint8_t *p, uint32_t len, const uint8_t *err)
{
	switch (kind) {
	case XK_QEXT:
#if KIT_MODEL_WINDOW_DYNAMIC
		if (p) {
			XF.ext[arg].present = p[8];
			XF.ext[arg].major = p[9];
			XF.ext[arg].event = p[10];
			XF.ext[arg].error = p[11];
		}
#endif
		return 1;
	case XK_VERSION:
		if (p) {
			uint16_t maj, min;
			xr_version_of(arg, p, &maj, &min);
#if KIT_MODEL_WINDOW_DYNAMIC
			XF.ext[arg].vmaj = maj;
			XF.ext[arg].vmin = min;
#else
			if (maj != XF.ext[arg].vmaj || min != XF.ext[arg].vmin) {
				char m[160];
				snprintf(m, sizeof m, "%s is version %u.%u, the build's %u.%u", xr_ext_name[arg], maj, min,
					 XF.ext[arg].vmaj, XF.ext[arg].vmin);
				xr_refuse(m);
			}
#endif
		} else if (err) {
#if !KIT_MODEL_WINDOW_DYNAMIC
			char m[160];
			snprintf(m, sizeof m, "%s's version request at the baked opcode %u failed (error %u)",
				 xr_ext_name[arg], XF.ext[arg].major, err[1]);
			xr_refuse(m);
#endif
		}
		return 1;
	case XK_BIGREQ:
		(void)len;
#if KIT_MODEL_WINDOW_DYNAMIC
		if (p)
			XF.max_request = get32(p + 8);
#endif
		return 1;
	case XK_RR_RES:
#if KIT_MODEL_WINDOW_DYNAMIC
		if (p) {
			/* GetScreenResourcesCurrent: crtcs, outputs, then the modes (32 bytes each): the first mode
			   with a rate, dot clock / (htotal x vtotal) [RANDR] */
			uint32_t nc = get16(p + 16), no = get16(p + 18), nm = get16(p + 20), k;
			const uint8_t *m = p + 32 + 4 * (nc + no);
			XF.refresh_mhz = 0;
			for (k = 0; k < nm && !XF.refresh_mhz && m + 32 * (k + 1) <= p + len; k++) {
				const uint8_t *e = m + 32 * k;
				uint64_t clock = get32(e + 8), ht = get16(e + 16), vt = get16(e + 24);
				if (ht && vt)
					XF.refresh_mhz = (uint32_t)(clock * 1000u / (ht * vt));
			}
		}
#endif
		return 1;
	case XK_PICTFMT:
#if KIT_MODEL_WINDOW_DYNAMIC
		if (p) {
			/* QueryPictFormats: formats (28 bytes), then per screen its depths, each its (visual, format)
			   pairs: the root visual's format [RENDER] */
			uint32_t nf = get32(p + 8), ns = get32(p + 12), s, d;
			const uint8_t *q = p + 32 + 28 * nf, *end = p + len;
			for (s = 0; s < ns && q + 8 <= end; s++) {
				uint32_t nd = get32(q);
				q += 8;
				for (d = 0; d < nd && q + 8 <= end; d++) {
					uint32_t nv = get16(q + 2), v;
					q += 8;
					for (v = 0; v < nv && q + 8 <= end; v++, q += 8)
						if (get32(q) == X.root_visual)
							XF.render_format = get32(q + 4);
				}
			}
		}
#endif
		return 1;
	default:
		return 0;
	}
}

#if KIT_MODEL_WINDOW_DYNAMIC
/* the facts at run time: every extension asked for (one round trip), then the present ones' versions, BIG-REQUESTS
   enabled, RandR's modes and RENDER's formats (a second) */
static inline void xr_query_facts(void)
{
	uint32_t e, last = 0;
	memset(&XF, 0, sizeof XF);
	snprintf(XF.vendor, sizeof XF.vendor, "%s", X.vendor);
	XF.release = X.release;
	XF.root_visual = X.root_visual;
	XF.root_depth = X.root_depth;
	XF.pix_bpp = X.pix_bpp;
	XF.pix_pad = X.pix_pad;
	XF.max_request = X.max_req;
	for (e = 0; e < XE_N; e++) {
		uint32_t n = (uint32_t)strlen(xr_ext_name[e]);
		uint8_t *p = xr_req(98, 0, 8 + pad4(n));      /* QueryExtension [XPROTO] */
		put16(p + 4, n);
		memcpy(p + 8, xr_ext_name[e], n);
		last = xr_expect(XK_QEXT, (uint16_t)e);
	}
	xr_wait(last);
	for (e = 0; e < XE_N; e++)
		xr_ask_version(e);
	if (XF.ext[XE_RANDR].present) {
		uint8_t *p = xr_req(XF.ext[XE_RANDR].major, 25, 8);   /* RRGetScreenResourcesCurrent */
		put32(p + 4, X.root);
		xr_expect(XK_RR_RES, 0);
	}
	if (XF.ext[XE_RENDER].present) {
		xr_req(XF.ext[XE_RENDER].major, 1, 4);               /* RenderQueryPictFormats */
		xr_expect(XK_PICTFMT, 0);
	}
	xr_wait(X.seq);
}
#endif

/* the connection's facts: asked (dynamic: two round trips), or the probed ones checked against the setup reply
   and the per-connection version requests issued without a wait (native) -> 0, or -1 refused */
static inline int xr_start_facts(void)
{
#if KIT_MODEL_WINDOW_DYNAMIC
	xr_query_facts();
	return X.lost ? -1 : 0;
#else
	uint32_t e;
	char m[200];
	if (strcmp(X.vendor, XF.vendor) || X.release != XF.release) {
		snprintf(m, sizeof m, "vendor \"%s\" release %u, the build's \"%s\" %u", X.vendor, X.release, XF.vendor,
			 XF.release);
		xr_refuse(m);
	} else if (X.root_visual != XF.root_visual || X.root_depth != XF.root_depth) {
		snprintf(m, sizeof m, "root visual 0x%x depth %u, the build's 0x%x depth %u", X.root_visual,
			 X.root_depth, XF.root_visual, XF.root_depth);
		xr_refuse(m);
	}
	if (xr_refused)
		return -1;
	for (e = 0; e < XE_N; e++)
		if (e == XE_BIGREQ || e == XE_XI || e == XE_XFIXES)
			xr_ask_version(e);
	return 0;
#endif
}

/* an error against a native build's baked opcode: a request the server does not know there (BadRequest 1,
   BadImplementation 17) means the opcodes are not the probed server's */
static inline void xr_check_error(const uint8_t *err)
{
#if !KIT_MODEL_WINDOW_DYNAMIC
	uint32_t e;
	for (e = 0; e < XE_N; e++)
		if (XF.ext[e].present && err[10] == XF.ext[e].major && (err[1] == 1 || err[1] == 17)) {
			char m[120];
			snprintf(m, sizeof m, "%s's baked opcode %u is not that extension here", xr_ext_name[e],
				 XF.ext[e].major);
			xr_refuse(m);
		}
#else
	(void)err;
#endif
}
