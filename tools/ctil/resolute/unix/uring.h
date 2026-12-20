/* uring.h - one io_uring of the unix resolute, by raw Linux system calls (io_uring_setup and io_uring_enter,
 * Linux 5.1, the three rings mapped here): the network's poll (netpoll.h), the image reads (filerd.h), the
 * frame deadline wait (framewait.h), DRM completions (amdgpu.c) and the raw io_uring window back ends
 * (window/xraw.c, window/wlraw.c) each keep one.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * uring_open(r, entries) -> 0 or a negative errno; uring_close(r) unmaps the rings and closes the fd;
 * uring_sqe(r) -> a zeroed entry, NULL when the queue is full; uring_submit(r, wait) submits the entries queued,
 * and waits for WAIT completions -> 0 or a negative errno; URING_EACH_CQE(r, DATA, RES, BODY) reads each
 * completion that is there, without a wait. The kernel's interface (linux/io_uring.h) is stable, so no external
 * library is needed. */
#ifndef CTIL_URING_H
#define CTIL_URING_H

#include <errno.h>
#include <linux/io_uring.h>
#include <stdint.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/syscall.h>
#include <unistd.h>

struct uring {
	int fd;
	unsigned entries, queued;
	void *sq_ring, *cq_ring;
	size_t sq_ring_sz, cq_ring_sz, sqes_sz;
	unsigned *sq_head, *sq_tail, *sq_mask, *sq_array, *cq_head, *cq_tail, *cq_mask;
	struct io_uring_sqe *sqes;
	struct io_uring_cqe *cqes;
};

/* Same packing as Linux KERNEL_VERSION(major, minor, 0). Standalone
 * resolute builds without a declared target keep the original setup. */
#ifndef CTIL_LINUX_VERSION_CODE
#define CTIL_LINUX_VERSION_CODE 0
#endif
#define CTIL_LINUX_AT_LEAST(major, minor) (CTIL_LINUX_VERSION_CODE >= (((major) << 16) | ((minor) << 8)))

/* Only a ring whose creator also submits and waits can promise SINGLE_ISSUER.
 * DEFER_TASKRUN needs that promise and an enter with GETEVENTS to progress. */
static inline unsigned uring_wait_flags(void)
{
	unsigned flags = 0;
#if CTIL_LINUX_AT_LEAST(5, 19) && defined(IORING_SETUP_COOP_TASKRUN)
	flags |= IORING_SETUP_COOP_TASKRUN;
#endif
#if CTIL_LINUX_AT_LEAST(6, 0) && defined(IORING_SETUP_SINGLE_ISSUER)
	flags |= IORING_SETUP_SINGLE_ISSUER;
#if CTIL_LINUX_AT_LEAST(6, 1) && defined(IORING_SETUP_DEFER_TASKRUN)
	flags |= IORING_SETUP_DEFER_TASKRUN;
#endif
#endif
	return flags;
}

static int uring_open_flags(struct uring *r, unsigned entries, unsigned flags)
{
	struct io_uring_params p;
	void *sq, *cq;
	memset(r, 0, sizeof *r);
	for (;;) {
		memset(&p, 0, sizeof p);
		p.flags = flags;
		r->fd = (int)syscall(__NR_io_uring_setup, entries, &p);
		if (r->fd >= 0)
			break;
		if (!flags || errno != EINVAL)
			return -errno;
		flags = 0;
	}
	r->sq_ring_sz = p.sq_off.array + p.sq_entries * sizeof(unsigned);
	r->cq_ring_sz = p.cq_off.cqes + p.cq_entries * sizeof(struct io_uring_cqe);
	r->sqes_sz = p.sq_entries * sizeof(struct io_uring_sqe);
	sq = mmap(NULL, r->sq_ring_sz, PROT_READ | PROT_WRITE,
	          MAP_SHARED | MAP_POPULATE, r->fd, IORING_OFF_SQ_RING);
	cq = mmap(NULL, r->cq_ring_sz, PROT_READ | PROT_WRITE,
	          MAP_SHARED | MAP_POPULATE, r->fd, IORING_OFF_CQ_RING);
	r->sqes = mmap(NULL, r->sqes_sz, PROT_READ | PROT_WRITE,
	               MAP_SHARED | MAP_POPULATE, r->fd, IORING_OFF_SQES);
	if (sq == MAP_FAILED || cq == MAP_FAILED || r->sqes == MAP_FAILED) {
		if (sq != MAP_FAILED && sq)
			munmap(sq, r->sq_ring_sz);
		if (cq != MAP_FAILED && cq)
			munmap(cq, r->cq_ring_sz);
		if (r->sqes != MAP_FAILED && r->sqes)
			munmap(r->sqes, r->sqes_sz);
		close(r->fd);
		r->fd = -1;
		return -ENOMEM;
	}
	r->sq_ring = sq;
	r->cq_ring = cq;
	r->entries = p.sq_entries;
	r->sq_head = (unsigned *)((char *)sq + p.sq_off.head);
	r->sq_tail = (unsigned *)((char *)sq + p.sq_off.tail);
	r->sq_mask = (unsigned *)((char *)sq + p.sq_off.ring_mask);
	r->sq_array = (unsigned *)((char *)sq + p.sq_off.array);
	r->cq_head = (unsigned *)((char *)cq + p.cq_off.head);
	r->cq_tail = (unsigned *)((char *)cq + p.cq_off.tail);
	r->cq_mask = (unsigned *)((char *)cq + p.cq_off.ring_mask);
	r->cqes = (struct io_uring_cqe *)((char *)cq + p.cq_off.cqes);
	return 0;
}

static inline void uring_close(struct uring *r)
{
	if (r->sqes && r->sqes != MAP_FAILED)
		munmap(r->sqes, r->sqes_sz);
	if (r->cq_ring && r->cq_ring != MAP_FAILED)
		munmap(r->cq_ring, r->cq_ring_sz);
	if (r->sq_ring && r->sq_ring != MAP_FAILED)
		munmap(r->sq_ring, r->sq_ring_sz);
	if (r->fd >= 0)
		close(r->fd);
	memset(r, 0, sizeof *r);
	r->fd = -1;
}

static inline int uring_open(struct uring *r, unsigned entries)
{
	return uring_open_flags(r, entries, 0);
}

static inline struct io_uring_sqe *uring_sqe(struct uring *r)
{
	unsigned tail = *r->sq_tail + r->queued, head = __atomic_load_n(r->sq_head, __ATOMIC_ACQUIRE), i;
	if (tail - head >= r->entries)
		return NULL;
	i = tail & *r->sq_mask;
	memset(&r->sqes[i], 0, sizeof r->sqes[i]);
	r->sq_array[i] = i;
	r->queued++;
	return &r->sqes[i];
}

static inline int uring_submit(struct uring *r, unsigned wait)
{
	unsigned n = r->queued;
	long k;
	if (n == 0 && wait == 0)
		return 0;
	__atomic_store_n(r->sq_tail, *r->sq_tail + n, __ATOMIC_RELEASE);
	r->queued = 0;
	/* EINTR: nothing was submitted, and the same N go again. A signal can also end the wait after a submit: the
	   caller counts its completions, and waits again for the rest (uring_submit(r, rest) with none queued) */
	do
		k = syscall(__NR_io_uring_enter, r->fd, n, wait, wait ? IORING_ENTER_GETEVENTS : 0u, NULL, (size_t)0);
	while (k < 0 && errno == EINTR);
	return k < 0 ? -errno : 0;
}

#define URING_EACH_CQE(R, DATA, RES, BODY)                                                                         \
	do {                                                                                                           \
		unsigned head_ = *(R)->cq_head, tail_ = __atomic_load_n((R)->cq_tail, __ATOMIC_ACQUIRE);                \
		for (; head_ != tail_; head_++) {                                                                      \
			struct io_uring_cqe *c_ = &(R)->cqes[head_ & *(R)->cq_mask];                                       \
			uint64_t DATA = c_->user_data;                                                                     \
			int32_t RES = c_->res;                                                                             \
			BODY                                                                                               \
		}                                                                                                      \
		__atomic_store_n((R)->cq_head, head_, __ATOMIC_RELEASE);                                              \
	} while (0)


#if defined(CTIL_WAIT_IO_URING) && defined(CTIL_DRM_WAIT)
#include <poll.h>
#include <time.h>

/* A completion ring has one owner and one outstanding wait. sync_file
 * reports readiness only. A private nonblocking eventfd also needs its
 * eight-byte counter consumed. Keep request storage alive through the CQE. */
struct uring_completion {
	struct uring ring;
	int state; /* 0 fresh, 1 ready, -1 use poll */
	uint64_t counter;
};

#if CTIL_LINUX_AT_LEAST(5, 19) && defined(IORING_TIMEOUT_ABS) && defined(IORING_FEAT_FAST_POLL)
#define CTIL_URING_COMPLETIONS 1
static inline int uring_completion_open(struct uring_completion *c)
{
	if (!c->state)
		c->state = uring_open_flags(&c->ring, 4, uring_wait_flags()) ? -1 : 1;
	return c->state;
}

/* Submit without waiting first. A partial link must never leave us waiting
 * on a poll whose timeout was not submitted. Drain both CQEs in either order. */
static int uring_completion_run(struct uring *r)
{
	unsigned left = r->queued;
	int result = -EIO, expired = 0;
	if (uring_submit(r, 0) < 0 || __atomic_load_n(r->sq_head, __ATOMIC_ACQUIRE) != *r->sq_tail)
		return -EIO;
	while (left) {
		if (uring_submit(r, 1) < 0)
			return -EIO;
		URING_EACH_CQE(r, tag, res, {
			if (tag == 1)
				result = res;
			else if (res == -ETIME)
				expired = 1;
			left--;
		});
	}
	return expired && result < 0 ? -ETIME : result;
}

static int uring_completion_io(struct uring_completion *c, int fd, int consume, uint64_t until)
{
	struct __kernel_timespec ts = { (int64_t)(until / 1000000000), (long long)(until % 1000000000) };
	struct io_uring_sqe *poll_op = uring_sqe(&c->ring), *timeout = uring_sqe(&c->ring);
	int rc;
	if (!poll_op || !timeout)
		return -EIO;
	poll_op->opcode = IORING_OP_POLL_ADD;
	poll_op->flags = IOSQE_IO_LINK;
	poll_op->fd = fd;
	poll_op->poll_events = POLLIN;
	poll_op->user_data = 1;
	timeout->opcode = IORING_OP_LINK_TIMEOUT;
	timeout->fd = -1;
	timeout->addr = (uintptr_t)&ts;
	timeout->len = 1;
	timeout->timeout_flags = IORING_TIMEOUT_ABS;
	rc = uring_completion_run(&c->ring);
	if (rc < 0 || !(rc & POLLIN))
		return rc < 0 ? rc : -EIO;
	if (consume) {
		struct io_uring_sqe *read_op = uring_sqe(&c->ring);
		if (!read_op)
			return -EIO;
		read_op->opcode = IORING_OP_READ;
		read_op->fd = fd;
		read_op->addr = (uintptr_t)&c->counter;
		read_op->len = sizeof c->counter;
		read_op->user_data = 1;
		rc = uring_completion_run(&c->ring);
		if (rc != (int)sizeof c->counter)
			return -EIO;
	}
	return 0;
}
#endif

static inline void uring_completion_close(struct uring_completion *c)
{
	if (c->state == 1)
		uring_close(&c->ring);
	c->state = 0;
}

/* Absolute CLOCK_MONOTONIC deadline, including setup, fallback and EINTR.
 * A failed consume may already have taken the counter. In that case the
 * caller must check the original fence rather than poll an empty fd. */
static inline int uring_wait_fd(struct uring_completion *c, int fd, int consume, uint64_t until)
{
	struct pollfd p = { fd, POLLIN, 0 };
#ifdef CTIL_URING_COMPLETIONS
	if (uring_completion_open(c) == 1) {
		int rc = uring_completion_io(c, fd, consume, until);
		if (!rc || rc == -ETIME)
			return rc;
		uring_completion_close(c);
		c->state = -1;
		if (consume)
			return rc;
	}
#endif
	for (;;) {
		struct timespec now, timeout;
		uint64_t ns;
		int rc;
		if (clock_gettime(CLOCK_MONOTONIC, &now))
			return -errno;
		ns = (uint64_t)now.tv_sec * 1000000000 + now.tv_nsec;
		ns = until > ns ? until - ns : 0;
		timeout.tv_sec = ns / 1000000000;
		timeout.tv_nsec = ns % 1000000000;
		rc = ppoll(&p, 1, &timeout, NULL);
		if (rc < 0 && errno == EINTR)
			continue;
		if (rc <= 0)
			return rc ? -errno : -ETIME;
		if (!(p.revents & POLLIN))
			return -EIO;
		if (!consume || read(fd, &c->counter, sizeof c->counter) == (ssize_t)sizeof c->counter)
			return 0;
		if (errno != EINTR)
			return -errno;
	}
}
#endif

#endif
