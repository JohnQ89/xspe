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

#if defined(__linux__)
#  define CTIL_HAVE_NTSYNC 1
/* Own struct names and frozen Linux 6.14+ ABI ioctl numbers (never include <linux/ntsync.h>,
 * because Linux 6.10..6.13 shipped a partial header with only CREATE_SEM/SEM_POST that breaks
 * compilation on older sysroots and Android NDK). */
struct ctil_ntsync_sem_args {
	uint32_t count;
	uint32_t max;
};

struct ctil_ntsync_mutex_args {
	uint32_t owner;
	uint32_t count;
};

struct ctil_ntsync_event_args {
	uint32_t manual;
	uint32_t signaled;
};

struct ctil_ntsync_wait_args {
	uint64_t timeout;
	uint64_t objs;
	uint32_t count;
	uint32_t index;
	uint32_t flags;
	uint32_t owner;
	uint32_t alert;
	uint32_t pad;
};

#  define CTIL_NTSYNC_MAX_WAIT_COUNT   64
#  define CTIL_NTSYNC_IOC_CREATE_SEM   _IOW('N', 0x80, struct ctil_ntsync_sem_args)
#  define CTIL_NTSYNC_IOC_SEM_RELEASE  _IOWR('N', 0x81, uint32_t)
#  define CTIL_NTSYNC_IOC_WAIT_ANY     _IOWR('N', 0x82, struct ctil_ntsync_wait_args)
#  define CTIL_NTSYNC_IOC_WAIT_ALL     _IOWR('N', 0x83, struct ctil_ntsync_wait_args)
#  define CTIL_NTSYNC_IOC_CREATE_MUTEX _IOW('N', 0x84, struct ctil_ntsync_mutex_args)
#  define CTIL_NTSYNC_IOC_MUTEX_UNLOCK _IOWR('N', 0x85, struct ctil_ntsync_mutex_args)
#  define CTIL_NTSYNC_IOC_MUTEX_KILL   _IOW('N', 0x86, uint32_t)
#  define CTIL_NTSYNC_IOC_CREATE_EVENT _IOW('N', 0x87, struct ctil_ntsync_event_args)
#  define CTIL_NTSYNC_IOC_EVENT_SET    _IOR('N', 0x88, uint32_t)
#  define CTIL_NTSYNC_IOC_EVENT_RESET  _IOR('N', 0x89, uint32_t)
#elif defined(__FreeBSD__) && defined(__has_include)
#  if __has_include(<dev/ntsync/ntsync.h>)
#    include <dev/ntsync/ntsync.h>
#    if defined(NTSYNC_IOC_CREATE_EVENT) && defined(NTSYNC_IOC_CREATE_SEM) && \
        defined(NTSYNC_IOC_CREATE_MUTEX) && defined(NTSYNC_IOC_WAIT_ANY) && \
        defined(NTSYNC_IOC_WAIT_ALL) && defined(NTSYNC_IOC_MUTEX_KILL)
#      define CTIL_HAVE_NTSYNC 1
#      define ctil_ntsync_sem_args         ntsync_sem_args
#      define ctil_ntsync_mutex_args       ntsync_mutex_args
#      define ctil_ntsync_event_args       ntsync_event_args
#      define ctil_ntsync_wait_args        ntsync_wait_args
#      define CTIL_NTSYNC_MAX_WAIT_COUNT   NTSYNC_MAX_WAIT_COUNT
#      define CTIL_NTSYNC_IOC_CREATE_SEM   NTSYNC_IOC_CREATE_SEM
#      define CTIL_NTSYNC_IOC_SEM_RELEASE  NTSYNC_IOC_SEM_RELEASE
#      define CTIL_NTSYNC_IOC_WAIT_ANY     NTSYNC_IOC_WAIT_ANY
#      define CTIL_NTSYNC_IOC_WAIT_ALL     NTSYNC_IOC_WAIT_ALL
#      define CTIL_NTSYNC_IOC_CREATE_MUTEX NTSYNC_IOC_CREATE_MUTEX
#      define CTIL_NTSYNC_IOC_MUTEX_UNLOCK NTSYNC_IOC_MUTEX_UNLOCK
#      define CTIL_NTSYNC_IOC_MUTEX_KILL   NTSYNC_IOC_MUTEX_KILL
#      define CTIL_NTSYNC_IOC_CREATE_EVENT NTSYNC_IOC_CREATE_EVENT
#      define CTIL_NTSYNC_IOC_EVENT_SET    NTSYNC_IOC_EVENT_SET
#      define CTIL_NTSYNC_IOC_EVENT_RESET  NTSYNC_IOC_EVENT_RESET
#    else
#      define CTIL_HAVE_NTSYNC 0
#    endif
#  else
#    define CTIL_HAVE_NTSYNC 0
#  endif
#else
#  define CTIL_HAVE_NTSYNC 0
#endif

#define CTIL_NTSYNC_OWNERDEAD 1
#define CTIL_NTSYNC_DEADLINE_MAX 0x7FFFFFFFFFFFFFFFull

#if CTIL_HAVE_NTSYNC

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
	struct ctil_ntsync_event_args args;
	if (dev < 0)
		return -1;
	args.manual = manual ? 1u : 0u;
	args.signaled = signaled ? 1u : 0u;
	return ioctl(dev, CTIL_NTSYNC_IOC_CREATE_EVENT, &args);
}

static inline int ctil_ntsync_create_sem(int dev, uint32_t count, uint32_t max)
{
	struct ctil_ntsync_sem_args args;
	if (dev < 0)
		return -1;
	args.count = count;
	args.max = max;
	return ioctl(dev, CTIL_NTSYNC_IOC_CREATE_SEM, &args);
}

static inline int ctil_ntsync_create_mutex(int dev, uint32_t owner, uint32_t count)
{
	struct ctil_ntsync_mutex_args args;
	if (dev < 0)
		return -1;
	args.owner = owner;
	args.count = count;
	return ioctl(dev, CTIL_NTSYNC_IOC_CREATE_MUTEX, &args);
}

static inline int ctil_ntsync_event_set(int fd)
{
	uint32_t prev = 0;
	if (fd < 0)
		return -1;
	return ioctl(fd, CTIL_NTSYNC_IOC_EVENT_SET, &prev) == 0 ? 0 : -1;
}

static inline int ctil_ntsync_event_reset(int fd)
{
	uint32_t prev = 0;
	if (fd < 0)
		return -1;
	return ioctl(fd, CTIL_NTSYNC_IOC_EVENT_RESET, &prev) == 0 ? 0 : -1;
}

static inline int ctil_ntsync_sem_release(int fd, uint32_t count)
{
	uint32_t c = count;
	if (fd < 0)
		return -1;
	return ioctl(fd, CTIL_NTSYNC_IOC_SEM_RELEASE, &c) == 0 ? 0 : -1;
}

static inline int ctil_ntsync_mutex_unlock(int fd, uint32_t owner)
{
	struct ctil_ntsync_mutex_args args;
	if (fd < 0)
		return -1;
	args.owner = owner;
	args.count = 0;
	return ioctl(fd, CTIL_NTSYNC_IOC_MUTEX_UNLOCK, &args) == 0 ? 0 : -1;
}

static inline int ctil_ntsync_mutex_kill(int fd, uint32_t owner)
{
	uint32_t o = owner;
	if (fd < 0)
		return -1;
	return ioctl(fd, CTIL_NTSYNC_IOC_MUTEX_KILL, &o) == 0 ? 0 : -1;
}

/* Wait on COUNT objects in OBJS (wait_all != 0 for WAIT_ALL, else WAIT_ANY).
 * timeout_ns: 0 = non-blocking poll, UINT64_MAX = infinite wait, else relative ns
 * converted to an absolute CLOCK_MONOTONIC deadline clamped to INT64_MAX (ktime_t max)
 * so huge timeouts never wrap negative and expire immediately.
 * Returns:
 *   0                      normal wake (*out_index set to ready index or 0 for wait_all)
 *   CTIL_NTSYNC_OWNERDEAD  abandoned mutex acquired (EOWNERDEAD; caller now owns it, *out_index set)
 *  -1                      ETIMEDOUT
 *  -2                      error / unavailable */
static inline int ctil_ntsync_wait(int dev, const int *objs, uint32_t count,
				   uint32_t wait_all, uint64_t timeout_ns,
				   uint32_t owner, uint32_t *out_index)
{
	struct ctil_ntsync_wait_args args;
	int32_t fds[CTIL_NTSYNC_MAX_WAIT_COUNT];
	uint32_t i;
	int r;

	if (dev < 0 || !objs || count == 0 || count > CTIL_NTSYNC_MAX_WAIT_COUNT)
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
		if (now >= CTIL_NTSYNC_DEADLINE_MAX ||
		    timeout_ns >= CTIL_NTSYNC_DEADLINE_MAX - now)
			args.timeout = CTIL_NTSYNC_DEADLINE_MAX;
		else
			args.timeout = now + timeout_ns;
	}
	do {
		r = wait_all ? ioctl(dev, CTIL_NTSYNC_IOC_WAIT_ALL, &args)
			     : ioctl(dev, CTIL_NTSYNC_IOC_WAIT_ANY, &args);
	} while (r < 0 && errno == EINTR);
	if (r == 0) {
		if (out_index)
			*out_index = wait_all ? 0u : (uint32_t)args.index;
		return 0;
	}
	if (errno == EOWNERDEAD) {
		/* Kernel acquired the abandoned mutex for OWNER and populated args.index. */
		if (out_index)
			*out_index = wait_all ? 0u : (uint32_t)args.index;
		return CTIL_NTSYNC_OWNERDEAD;
	}
	if (errno == ETIMEDOUT)
		return -1;
	return -2;
}

#else /* !CTIL_HAVE_NTSYNC */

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

static inline int ctil_ntsync_mutex_kill(int fd, uint32_t owner)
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

#endif /* CTIL_HAVE_NTSYNC */

#endif /* CTIL_UNIX_NTSYNC_H */
