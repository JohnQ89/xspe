/* ntsync.h - portable C99 /dev/ntsync ioctl helpers (Linux 6.14+ and FreeBSD 16+).
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * Included by unix.c (host_ntsync_*) and standalone by tests/hostisa/ntsync.c.
 * Provides in-kernel multi-object synchronization primitives (events, semaphores,
 * mutexes) with atomic WAIT_ANY and WAIT_ALL over /dev/ntsync. On platforms without
 * /dev/ntsync, every helper compiles cleanly under -std=c99 -Wall -Wextra -Werror
 * and reports unavailable (-1 / -2).
 */
#ifndef CTIL_UNIX_NTSYNC_H
#define CTIL_UNIX_NTSYNC_H

#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <string.h>
#include <sys/ioctl.h>
#include <time.h>
#include <unistd.h>

#if defined(__linux__) || defined(__FreeBSD__)
#define CTIL_HAVE_NTSYNC_PLATFORM 1
#else
#define CTIL_HAVE_NTSYNC_PLATFORM 0
#endif

#if CTIL_HAVE_NTSYNC_PLATFORM
#  if defined(__linux__)
#    if defined(__has_include)
#      if __has_include(<linux/ntsync.h>)
#        include <linux/ntsync.h>
#        define CTIL_NTSYNC_SYS_HDR 1
#      endif
#    endif
#  elif defined(__FreeBSD__)
#    if defined(__has_include)
#      if __has_include(<sys/ntsync.h>)
#        include <sys/ntsync.h>
#        define CTIL_NTSYNC_SYS_HDR 1
#      endif
#    endif
#  endif
#  ifndef CTIL_NTSYNC_SYS_HDR
struct ntsync_sem_args {
	uint32_t count;
	uint32_t max;
};

struct ntsync_mutex_args {
	uint32_t owner;
	uint32_t count;
};

struct ntsync_event_args {
	uint32_t manual;
	uint32_t signaled;
};

struct ntsync_wait_args {
	uint64_t timeout;
	uint64_t objs;
	uint32_t count;
	uint32_t index;
	uint32_t flags;
	uint32_t owner;
	uint32_t alert;
	uint32_t pad;
};

#    define NTSYNC_WAIT_REALTIME    0x1
#    define NTSYNC_MAX_WAIT_COUNT   64
#    define NTSYNC_IOC_CREATE_SEM   _IOW('N', 0x80, struct ntsync_sem_args)
#    define NTSYNC_IOC_SEM_RELEASE  _IOWR('N', 0x81, uint32_t)
#    define NTSYNC_IOC_WAIT_ANY     _IOWR('N', 0x82, struct ntsync_wait_args)
#    define NTSYNC_IOC_WAIT_ALL     _IOWR('N', 0x83, struct ntsync_wait_args)
#    define NTSYNC_IOC_CREATE_MUTEX _IOW('N', 0x84, struct ntsync_mutex_args)
#    define NTSYNC_IOC_MUTEX_UNLOCK _IOWR('N', 0x85, struct ntsync_mutex_args)
#    define NTSYNC_IOC_MUTEX_KILL   _IOW('N', 0x86, uint32_t)
#    define NTSYNC_IOC_CREATE_EVENT _IOW('N', 0x87, struct ntsync_event_args)
#    define NTSYNC_IOC_EVENT_SET    _IOR('N', 0x88, uint32_t)
#    define NTSYNC_IOC_EVENT_RESET  _IOR('N', 0x89, uint32_t)
#    define NTSYNC_IOC_EVENT_PULSE  _IOR('N', 0x8a, uint32_t)
#    define NTSYNC_IOC_SEM_READ     _IOR('N', 0x8b, struct ntsync_sem_args)
#    define NTSYNC_IOC_MUTEX_READ   _IOR('N', 0x8c, struct ntsync_mutex_args)
#    define NTSYNC_IOC_EVENT_READ   _IOR('N', 0x8d, struct ntsync_event_args)
#  endif

static inline uint64_t ctil_ntsync_mono_ns(void)
{
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (uint64_t)ts.tv_sec * 1000000000ull + (uint64_t)ts.tv_nsec;
}

static inline int ctil_ntsync_open(void)
{
#ifdef O_CLOEXEC
	return open("/dev/ntsync", O_RDWR | O_CLOEXEC);
#else
	return open("/dev/ntsync", O_RDWR);
#endif
}

static inline int ctil_ntsync_create_event(int dev, uint32_t manual, uint32_t signaled)
{
	struct ntsync_event_args args;
	if (dev < 0)
		return -1;
	args.manual = manual ? 1u : 0u;
	args.signaled = signaled ? 1u : 0u;
	return ioctl(dev, NTSYNC_IOC_CREATE_EVENT, &args);
}

static inline int ctil_ntsync_create_sem(int dev, uint32_t count, uint32_t max)
{
	struct ntsync_sem_args args;
	if (dev < 0)
		return -1;
	args.count = count;
	args.max = max;
	return ioctl(dev, NTSYNC_IOC_CREATE_SEM, &args);
}

static inline int ctil_ntsync_create_mutex(int dev, uint32_t owner, uint32_t count)
{
	struct ntsync_mutex_args args;
	if (dev < 0)
		return -1;
	args.owner = owner;
	args.count = count;
	return ioctl(dev, NTSYNC_IOC_CREATE_MUTEX, &args);
}

static inline int ctil_ntsync_event_set(int fd)
{
	uint32_t prev = 0;
	if (fd < 0)
		return -1;
	return ioctl(fd, NTSYNC_IOC_EVENT_SET, &prev) == 0 ? 0 : -1;
}

static inline int ctil_ntsync_event_reset(int fd)
{
	uint32_t prev = 0;
	if (fd < 0)
		return -1;
	return ioctl(fd, NTSYNC_IOC_EVENT_RESET, &prev) == 0 ? 0 : -1;
}

static inline int ctil_ntsync_sem_release(int fd, uint32_t count)
{
	uint32_t c = count;
	if (fd < 0)
		return -1;
	return ioctl(fd, NTSYNC_IOC_SEM_RELEASE, &c) == 0 ? 0 : -1;
}

static inline int ctil_ntsync_mutex_unlock(int fd, uint32_t owner)
{
	struct ntsync_mutex_args args;
	if (fd < 0)
		return -1;
	args.owner = owner;
	args.count = 0;
	return ioctl(fd, NTSYNC_IOC_MUTEX_UNLOCK, &args) == 0 ? 0 : -1;
}

/* Wait on COUNT objects in OBJS (wait_all != 0 for WAIT_ALL, else WAIT_ANY).
 * timeout_ns: 0 = non-blocking poll, UINT64_MAX = infinite wait, else relative ns
 * converted to an absolute CLOCK_MONOTONIC deadline (preserved across EINTR).
 * Returns 0 on wake (*out_index set to ready index or 0 for wait_all),
 * -1 on ETIMEDOUT, -2 on error. */
static inline int ctil_ntsync_wait(int dev, const int *objs, uint32_t count,
				   uint32_t wait_all, uint64_t timeout_ns,
				   uint32_t owner, uint32_t *out_index)
{
	struct ntsync_wait_args args;
	int32_t fds[NTSYNC_MAX_WAIT_COUNT];
	uint32_t i;
	int r;

	if (dev < 0 || !objs || count == 0 || count > NTSYNC_MAX_WAIT_COUNT)
		return -2;
	for (i = 0; i < count; i++) {
		if (objs[i] < 0)
			return -2;
		fds[i] = (int32_t)objs[i];
	}
	memset(&args, 0, sizeof args);
	args.objs = (uint64_t)(uintptr_t)fds;
	args.count = count;
	args.owner = owner;
	if (timeout_ns == 0) {
		args.timeout = 0;
	} else if (timeout_ns == UINT64_MAX) {
		args.timeout = UINT64_MAX;
	} else {
		uint64_t now = ctil_ntsync_mono_ns();
		args.timeout = (timeout_ns > UINT64_MAX - now) ? UINT64_MAX : (now + timeout_ns);
	}
	do {
		r = wait_all ? ioctl(dev, NTSYNC_IOC_WAIT_ALL, &args)
			     : ioctl(dev, NTSYNC_IOC_WAIT_ANY, &args);
	} while (r < 0 && errno == EINTR);
	if (r == 0) {
		if (out_index)
			*out_index = wait_all ? 0u : (uint32_t)args.index;
		return 0;
	}
	if (errno == ETIMEDOUT)
		return -1;
	return -2;
}

#else /* !CTIL_HAVE_NTSYNC_PLATFORM */

static inline int ctil_ntsync_open(void) { return -1; }

static inline int ctil_ntsync_create_event(int dev, uint32_t manual, uint32_t signaled)
{
	(void)dev; (void)manual; (void)signaled;
	return -1;
}

static inline int ctil_ntsync_create_sem(int dev, uint32_t count, uint32_t max)
{
	(void)dev; (void)count; (void)max;
	return -1;
}

static inline int ctil_ntsync_create_mutex(int dev, uint32_t owner, uint32_t count)
{
	(void)dev; (void)owner; (void)count;
	return -1;
}

static inline int ctil_ntsync_event_set(int fd) { (void)fd; return -1; }
static inline int ctil_ntsync_event_reset(int fd) { (void)fd; return -1; }

static inline int ctil_ntsync_sem_release(int fd, uint32_t count)
{
	(void)fd; (void)count;
	return -1;
}

static inline int ctil_ntsync_mutex_unlock(int fd, uint32_t owner)
{
	(void)fd; (void)owner;
	return -1;
}

static inline int ctil_ntsync_wait(int dev, const int *objs, uint32_t count,
				   uint32_t wait_all, uint64_t timeout_ns,
				   uint32_t owner, uint32_t *out_index)
{
	(void)dev; (void)objs; (void)count; (void)wait_all;
	(void)timeout_ns; (void)owner; (void)out_index;
	return -2;
}

#endif /* CTIL_HAVE_NTSYNC_PLATFORM */

#endif /* CTIL_UNIX_NTSYNC_H */
