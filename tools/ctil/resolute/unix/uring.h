/* uring.h - one io_uring of the unix resolute, by raw Linux system calls (io_uring_setup and io_uring_enter,
 * Linux 5.1, the three rings mapped here): the network's poll (netpoll.h), the image reads (filerd.h), the
 * frame deadline wait (framewait.h), and the raw io_uring window back ends (window/xraw.c, window/wlraw.c) each
 * keep one.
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

static int uring_open(struct uring *r, unsigned entries)
{
	struct io_uring_params p;
	void *sq, *cq;
	memset(&p, 0, sizeof p);
	memset(r, 0, sizeof *r);
	r->fd = (int)syscall(__NR_io_uring_setup, entries, &p);
	if (r->fd < 0)
		return -errno;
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

static struct io_uring_sqe *uring_sqe(struct uring *r)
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

static int uring_submit(struct uring *r, unsigned wait)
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

#endif
