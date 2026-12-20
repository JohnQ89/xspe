/* A sync_file is polled, a private event counter is also drained.
 * SPDX-License-Identifier: GPL-3.0-or-later */
#define _GNU_SOURCE
#define CTIL_DRM_WAIT 1
#include <stdio.h>
#include <sys/eventfd.h>
#include "uring.h"

#define CHECK(expr) do { if (!(expr)) { fprintf(stderr, "failed: %s\n", #expr); return 1; } } while (0)

static uint64_t deadline(void)
{
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (uint64_t)ts.tv_sec * 1000000000 + ts.tv_nsec + 500000000;
}

static int roundtrip(struct uring_completion *c)
{
	int fds[2], e = eventfd(0, EFD_NONBLOCK | EFD_CLOEXEC);
	uint64_t value = 7, out;
	CHECK(e >= 0 && pipe(fds) == 0);
	CHECK(write(fds[1], &value, 8) == 8);
	CHECK(uring_wait_fd(c, fds[0], 0, deadline()) == 0);
	CHECK(read(fds[0], &out, 8) == 8 && out == value);
	CHECK(uring_wait_fd(c, fds[0], 0, 1) == -ETIME);
	for (value = 1; value <= 2; value++) {
		CHECK(write(e, &value, 8) == 8);
		CHECK(uring_wait_fd(c, e, 1, deadline()) == 0 && c->counter == value);
		CHECK(read(e, &out, 8) < 0 && errno == EAGAIN);
	}
	close(fds[0]);
	close(fds[1]);
	close(e);
	return 0;
}

int main(void)
{
	struct uring_completion c = {0};
	unsigned expected = 0;
#if CTIL_LINUX_VERSION_CODE >= 332544 && defined(IORING_SETUP_COOP_TASKRUN)
	expected |= IORING_SETUP_COOP_TASKRUN;
#endif
#if CTIL_LINUX_VERSION_CODE >= 393216 && defined(IORING_SETUP_SINGLE_ISSUER)
	expected |= IORING_SETUP_SINGLE_ISSUER;
#if CTIL_LINUX_VERSION_CODE >= 393472 && defined(IORING_SETUP_DEFER_TASKRUN)
	expected |= IORING_SETUP_DEFER_TASKRUN;
#endif
#endif
	CHECK(uring_wait_flags() == expected);
#ifdef CTIL_URING_COMPLETIONS
	struct uring probe;
	if (uring_open(&probe, 4) == 0) {
		uring_close(&probe);
		/* A reserved setup bit must cause a retry without optional flags. */
		CHECK(uring_open_flags(&probe, 4, 1u << 31) == 0);
		uring_close(&probe);
		CHECK(roundtrip(&c) == 0 && c.state == 1);
		uring_completion_close(&c);
		puts("ring: poll, timeout, two counter reads");
	} else {
		puts("ring unavailable: testing poll fallback");
	}
#endif
	c.state = -1;
	CHECK(roundtrip(&c) == 0);
	puts("poll: readiness, timeout, two counter reads");
	return 0;
}
