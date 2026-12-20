/* netpoll.h - the unix resolute's poll of the host sockets on the machine's tick (net.c), one form a build
 * (XSPE_NET_HOST, cmake/switch.cmake; docs/vnet.md, "Back ends").
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 *   CTIL_NET_IO_URING_RAW  io_uring by its system calls (io_uring_setup, io_uring_enter; Linux 5.1), the rings
 *                          mapped here
 *   neither                poll(2) (XSPE_NET_HOST=sockets)
 *
 * netpoll_run(p, h, count) sets p[i].revents of each p[i] (its fd and events set, h[i] its handle; an fd < 0 is
 * left to the caller) without a wait: 0, or a negative errno. netpoll_forget(h) is called when handle h's socket
 * closes.
 *
 * On io_uring each tick queues a one-shot IORING_OP_POLL_ADD for each socket that has none in flight, then one
 * io_uring_enter submits them with no wait: a poll of a socket that is ready completes in that call (the kernel
 * tries it when it issues it). The completions read from the CQ ring set a handle's ready bits, which the report
 * gives and clears; a poll still in flight is not queued again. A handle's generation, in each poll's user data,
 * drops the completions of a socket that closed; its poll is removed (IORING_OP_POLL_REMOVE). One system call a
 * tick, as poll(2), and no array of descriptors to copy into the kernel each tick. A kernel that refuses io_uring
 * (kernel.io_uring_disabled, an old kernel) is said once, and each poll then fails with ENETDOWN: the build chose
 * io_uring, and a run never changes the back end. */
#ifndef CTIL_NETPOLL_H
#define CTIL_NETPOLL_H

#if defined(CTIL_NET_IO_URING_RAW)

#include <stdio.h>
#include "uring.h"

#define NETPOLL_SQ 512u /* two a handle: a poll and a removal */

static struct uring np_ring;
static uint8_t np_flight[NET_MAX];  /* 1: a poll of this handle is in flight */
static uint16_t np_mask[NET_MAX];   /* the events of the poll in flight */
static uint16_t np_ready[NET_MAX];  /* the events its completion gave, not yet reported */
static uint16_t np_gen[NET_MAX];    /* the handle's generation: a poll of an older one is dropped */
static int np_state;                /* 0: no ring yet, 1: the ring, -1: the kernel refused it */

static uint64_t np_data(uint32_t h) { return ((uint64_t)np_gen[h] << 16) | h; }

static int np_add(int fd, uint32_t h, uint16_t events)
{
	struct io_uring_sqe *e = uring_sqe(&np_ring);
	if (!e)
		return 0;
	e->opcode = IORING_OP_POLL_ADD;
	e->fd = fd;
	e->poll32_events = events;
	e->user_data = np_data(h);
	return 1;
}

static void np_remove(uint64_t data)
{
	struct io_uring_sqe *e = uring_sqe(&np_ring);
	if (!e)
		return;
	e->opcode = IORING_OP_POLL_REMOVE;
	e->fd = -1;
	e->addr = data;
	e->user_data = ~(uint64_t)0; /* its own completion: dropped */
}

static int np_ready_ring(void)
{
	if (np_state == 0) {
		int r = uring_open(&np_ring, NETPOLL_SQ);
		np_state = r == 0 ? 1 : -1;
		if (r != 0)
			fprintf(stderr, "net: XSPE_NET_HOST is io_uring, and this kernel refuses io_uring (%d): the host's "
			                "network is down\n", r);
	}
	return np_state == 1;
}

/* the completions read: each handle's ready bits */
static void np_reap(void)
{
	URING_EACH_CQE(&np_ring, data, res, {
		uint32_t h = (uint32_t)(data & 0xFFFFu);
		if (data != ~(uint64_t)0 && h < NET_MAX && (uint16_t)(data >> 16) == np_gen[h] && np_flight[h]) {
			np_flight[h] = 0;
			if (res > 0)
				np_ready[h] |= (uint16_t)res;
			else if (res < 0 && res != -ECANCELED)
				np_ready[h] |= POLLERR;
		}
	});
}

static void netpoll_forget(uint32_t h)
{
	if (h >= NET_MAX)
		return;
	if (np_flight[h] && np_state == 1)
		np_remove(np_data(h));
	np_flight[h] = 0;
	np_ready[h] = 0;
	np_gen[h]++;
}

static int netpoll_run(struct pollfd *p, const uint32_t *hs, uint32_t count)
{
	int r;
	if (!np_ready_ring())
		return -ENETDOWN;
	np_reap();
	for (uint32_t i = 0; i < count; i++) {
		uint32_t h = hs[i];
		if (p[i].fd < 0 || h >= NET_MAX)
			continue;
		/* a poll in flight for fewer events than asked now: removed, and one for all of them queued */
		if (np_flight[h] && (np_mask[h] | p[i].events) != np_mask[h]) {
			np_remove(np_data(h));
			np_flight[h] = 0;
			np_gen[h]++;
		}
		if (!np_flight[h] && !(np_ready[h] & p[i].events) && np_add(p[i].fd, h, (uint16_t)p[i].events)) {
			np_flight[h] = 1;
			np_mask[h] = (uint16_t)p[i].events;
		}
	}
	if ((r = uring_submit(&np_ring, 0)) < 0)
		return r;
	np_reap();
	for (uint32_t i = 0; i < count; i++) {
		uint32_t h = hs[i];
		if (p[i].fd < 0 || h >= NET_MAX)
			continue;
		p[i].revents = (short)(np_ready[h] & (p[i].events | POLLERR | POLLHUP | POLLNVAL));
		np_ready[h] &= (uint16_t)~p[i].revents;
	}
	return 0;
}

#else /* poll(2) */

static void netpoll_forget(uint32_t h) { (void)h; }

static int netpoll_run(struct pollfd *p, const uint32_t *hs, uint32_t count)
{
	(void)hs;
	return count > 0 && poll(p, (nfds_t)count, 0) < 0 ? -errno : 0;
}
#endif

#endif
