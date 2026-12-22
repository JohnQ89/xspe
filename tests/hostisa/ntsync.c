/* ntsync.c - functional test and optional microbenchmark for /dev/ntsync (tools/ctil/resolute/unix/ntsync.h).
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * Functional checks (always run when /dev/ntsync is available; skips cleanly with exit 0 if absent):
 *   1. Auto-reset and manual-reset events (poll timeout, set, consume / persist, reset).
 *   2. Semaphore count, release, acquire, timeout on empty, overflow rejection.
 *   3. Cross-thread mutex handoff (owner 1 unlocks after delay, owner 2 acquires and unlocks).
 *   4. 4-object WAIT_ANY ready-index verification across all 4 slots (0..3).
 *   5. 4-object WAIT_ALL atomic consumption (partial set leaves events intact; full set consumes all 4).
 *   6. 1 ms deadline timeout never returns early (monotonic elapsed >= 1,000,000 ns).
 *
 * Pass --bench to also print unedited no-sleep + cross-core wake latency distributions (median, p99).
 */
#if defined(__FreeBSD__)
#define __BSD_VISIBLE 1
#endif
#define _POSIX_C_SOURCE 200809L
#define _DEFAULT_SOURCE

#include <errno.h>
#include <fcntl.h>
#include <inttypes.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#if defined(__linux__)
#include <sys/syscall.h>
#elif defined(__FreeBSD__)
#include <sys/param.h>
#include <sys/cpuset.h>
#endif

#include "ntsync.h"

static int failed;

static void check(const char *what, int ok)
{
	if (!ok) {
		fprintf(stderr, "FAIL: %s\n", what);
		failed = 1;
	}
}

static void sleep_ms(uint32_t ms)
{
	struct timespec ts;
	ts.tv_sec = (time_t)(ms / 1000u);
	ts.tv_nsec = (long)(ms % 1000u) * 1000000L;
	while (nanosleep(&ts, &ts) != 0 && errno == EINTR)
		;
}

static uint64_t now_ns(void)
{
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (uint64_t)ts.tv_sec * 1000000000ull + (uint64_t)ts.tv_nsec;
}

static void pin_cpu(int cpu)
{
#if defined(__linux__)
	unsigned long mask[16];
	memset(mask, 0, sizeof mask);
	if (cpu >= 0 && (size_t)cpu < sizeof mask * 8) {
		mask[(size_t)cpu / (8 * sizeof(unsigned long))] =
			1ul << ((size_t)cpu % (8 * sizeof(unsigned long)));
		(void)syscall(SYS_sched_setaffinity, 0, sizeof mask, mask);
	}
#elif defined(__FreeBSD__)
	cpuset_t set;
	if (cpu >= 0 && cpu < CPU_SETSIZE) {
		CPU_ZERO(&set);
		CPU_SET(cpu, &set);
		(void)cpuset_setaffinity(CPU_LEVEL_WHICH, CPU_WHICH_TID, -1, sizeof set, &set);
	}
#else
	(void)cpu;
#endif
}

/* ---- 1. Auto-reset & manual-reset events ---- */

static void test_events(int dev)
{
	int ev_auto, ev_man;
	uint32_t idx = 99;

	ev_auto = ctil_ntsync_create_event(dev, 0, 0);
	check("create auto event", ev_auto >= 0);
	if (ev_auto >= 0) {
		check("auto unsignaled poll timeout",
		      ctil_ntsync_wait(dev, &ev_auto, 1, 0, 0, 1u, &idx) == -1);
		check("auto set", ctil_ntsync_event_set(ev_auto) == 0);
		check("auto wait succeeds",
		      ctil_ntsync_wait(dev, &ev_auto, 1, 0, 0, 1u, &idx) == 0 && idx == 0);
		check("auto reset after wait",
		      ctil_ntsync_wait(dev, &ev_auto, 1, 0, 0, 1u, &idx) == -1);
		close(ev_auto);
	}

	ev_man = ctil_ntsync_create_event(dev, 1, 0);
	check("create manual event", ev_man >= 0);
	if (ev_man >= 0) {
		check("manual unsignaled poll timeout",
		      ctil_ntsync_wait(dev, &ev_man, 1, 0, 0, 1u, &idx) == -1);
		check("manual set", ctil_ntsync_event_set(ev_man) == 0);
		check("manual first wait succeeds",
		      ctil_ntsync_wait(dev, &ev_man, 1, 0, 0, 1u, &idx) == 0 && idx == 0);
		check("manual stays signaled",
		      ctil_ntsync_wait(dev, &ev_man, 1, 0, 0, 1u, &idx) == 0 && idx == 0);
		check("manual reset", ctil_ntsync_event_reset(ev_man) == 0);
		check("manual cleared after reset",
		      ctil_ntsync_wait(dev, &ev_man, 1, 0, 0, 1u, &idx) == -1);
		close(ev_man);
	}
}

/* ---- 2. Semaphore count, release, timeout, overflow ---- */

static void test_sem(int dev)
{
	int sem;
	uint32_t idx = 99;

	sem = ctil_ntsync_create_sem(dev, 0, 3);
	check("create sem", sem >= 0);
	if (sem < 0)
		return;
	check("sem empty poll timeout",
	      ctil_ntsync_wait(dev, &sem, 1, 0, 0, 1u, &idx) == -1);
	check("sem release 2", ctil_ntsync_sem_release(sem, 2) == 0);
	check("sem acquire 1",
	      ctil_ntsync_wait(dev, &sem, 1, 0, 0, 1u, &idx) == 0 && idx == 0);
	check("sem acquire 2",
	      ctil_ntsync_wait(dev, &sem, 1, 0, 0, 1u, &idx) == 0 && idx == 0);
	check("sem exhausted timeout",
	      ctil_ntsync_wait(dev, &sem, 1, 0, 0, 1u, &idx) == -1);
	check("sem overflow rejected", ctil_ntsync_sem_release(sem, 4) == -1);
	close(sem);
}

/* ---- 3. Cross-thread mutex lock/unlock ---- */

struct mutex_ctx {
	int mtx;
};

static void *mutex_unlocker(void *arg)
{
	struct mutex_ctx *c = (struct mutex_ctx *)arg;
	sleep_ms(2);
	(void)ctil_ntsync_mutex_unlock(c->mtx, 1u);
	return NULL;
}

static void test_mutex(int dev)
{
	struct mutex_ctx ctx;
	pthread_t th;
	uint32_t idx = 99;

	ctx.mtx = ctil_ntsync_create_mutex(dev, 1u, 1u);
	check("create mutex", ctx.mtx >= 0);
	if (ctx.mtx < 0)
		return;
	check("mutex busy poll timeout for owner 2",
	      ctil_ntsync_wait(dev, &ctx.mtx, 1, 0, 0, 2u, &idx) == -1);
	if (pthread_create(&th, NULL, mutex_unlocker, &ctx) == 0) {
		check("mutex owner 2 acquires after unlock",
		      ctil_ntsync_wait(dev, &ctx.mtx, 1, 0, 200000000ull, 2u, &idx) == 0 && idx == 0);
		check("mutex owner 2 unlocks", ctil_ntsync_mutex_unlock(ctx.mtx, 2u) == 0);
		pthread_join(th, NULL);
	} else {
		check("spawn mutex unlocker", 0);
	}
	close(ctx.mtx);
}

/* ---- 3b. Abandoned mutex (EOWNERDEAD): wait returns CTIL_NTSYNC_OWNERDEAD and takes ownership ---- */

static void test_mutex_ownerdead(int dev)
{
	int mtx;
	uint32_t idx = 99;

	mtx = ctil_ntsync_create_mutex(dev, 1u, 1u);
	check("create ownerdead mutex", mtx >= 0);
	if (mtx < 0)
		return;
	check("kill mutex owner 1", ctil_ntsync_mutex_kill(mtx, 1u) == 0);
	check("wait on abandoned mutex returns OWNERDEAD and index 0",
	      ctil_ntsync_wait(dev, &mtx, 1, 0, 0, 2u, &idx) == CTIL_NTSYNC_OWNERDEAD && idx == 0);
	check("abandoned mutex is now owned by owner 2 (owner 3 times out)",
	      ctil_ntsync_wait(dev, &mtx, 1, 0, 0, 3u, &idx) == -1);
	check("new owner 2 unlocks recovered mutex",
	      ctil_ntsync_mutex_unlock(mtx, 2u) == 0);
	close(mtx);
}

/* ---- 4. 4-object WAIT_ANY index verification ---- */

static void test_wait_any_4(int dev)
{
	int evs[4];
	uint32_t k, idx = 99;
	int i, ok = 1;

	for (i = 0; i < 4; i++) {
		evs[i] = ctil_ntsync_create_event(dev, 0, 0);
		if (evs[i] < 0)
			ok = 0;
	}
	check("create 4 wait_any events", ok);
	if (ok) {
		for (k = 0; k < 4; k++) {
			check("wait_any set slot", ctil_ntsync_event_set(evs[k]) == 0);
			check("wait_any returns exact slot index",
			      ctil_ntsync_wait(dev, evs, 4, 0, 100000000ull, 1u, &idx) == 0 && idx == k);
			check("wait_any consumed slot",
			      ctil_ntsync_wait(dev, evs, 4, 0, 0, 1u, &idx) == -1);
		}
	}
	for (i = 0; i < 4; i++)
		if (evs[i] >= 0)
			close(evs[i]);
}

/* ---- 5. 4-object WAIT_ALL atomic consumption ---- */

static void test_wait_all_4(int dev)
{
	int evs[4];
	uint32_t idx = 99;
	int i, ok = 1;

	for (i = 0; i < 4; i++) {
		evs[i] = ctil_ntsync_create_event(dev, 0, 0);
		if (evs[i] < 0)
			ok = 0;
	}
	check("create 4 wait_all events", ok);
	if (ok) {
		check("wait_all set 0..2",
		      ctil_ntsync_event_set(evs[0]) == 0 &&
		      ctil_ntsync_event_set(evs[1]) == 0 &&
		      ctil_ntsync_event_set(evs[2]) == 0);
		check("wait_all partial times out without consuming",
		      ctil_ntsync_wait(dev, evs, 4, 1, 0, 1u, &idx) == -1);
		check("wait_all set 3", ctil_ntsync_event_set(evs[3]) == 0);
		check("wait_all completes atomically",
		      ctil_ntsync_wait(dev, evs, 4, 1, 0, 1u, &idx) == 0 && idx == 0);
		check("wait_all consumed all 4 events",
		      ctil_ntsync_wait(dev, evs, 4, 0, 0, 1u, &idx) == -1);
	}
	for (i = 0; i < 4; i++)
		if (evs[i] >= 0)
			close(evs[i]);
}

/* ---- 6. 1 ms deadline timeout never early ---- */

static void test_timeout_1ms(int dev)
{
	int ev;
	uint32_t idx = 99;
	uint64_t t0, t1;

	ev = ctil_ntsync_create_event(dev, 0, 0);
	check("create timeout event", ev >= 0);
	if (ev < 0)
		return;
	t0 = now_ns();
	check("1 ms wait times out",
	      ctil_ntsync_wait(dev, &ev, 1, 0, 1000000ull, 1u, &idx) == -1);
	t1 = now_ns();
	check("1 ms timeout never early", (t1 - t0) >= 1000000ull);
	close(ev);
}

/* ---- Optional --bench microbenchmark ---- */

static int cmp_u64(const void *a, const void *b)
{
	uint64_t x = *(const uint64_t *)a;
	uint64_t y = *(const uint64_t *)b;
	return x < y ? -1 : (x > y ? 1 : 0);
}

static void report_stats(const char *name, uint64_t *samples, size_t n)
{
	uint64_t med, p99;
	qsort(samples, n, sizeof(uint64_t), cmp_u64);
	med = samples[n / 2];
	p99 = samples[(n * 99) / 100];
	printf("bench %-26s med=%7" PRIu64 " ns  p99=%7" PRIu64 " ns\n", name, med, p99);
}

struct cond_bench {
	pthread_mutex_t mu;
	pthread_cond_t cv_go;
	pthread_cond_t cv_done;
	int go;
	int done;
	int stop;
	uint64_t t_send;
};

static void *cond_bench_worker(void *arg)
{
	struct cond_bench *b = (struct cond_bench *)arg;
	pin_cpu(2);
	pthread_mutex_lock(&b->mu);
	for (;;) {
		while (!b->go && !b->stop)
			pthread_cond_wait(&b->cv_go, &b->mu);
		if (b->stop)
			break;
		b->go = 0;
		b->t_send = now_ns();
		b->done = 1;
		pthread_cond_signal(&b->cv_done);
	}
	pthread_mutex_unlock(&b->mu);
	return NULL;
}

struct nt_bench {
	int dev;
	int go_ev;
	int reply_ev;
	int stop;
	uint64_t t_send;
};

static void *nt_bench_worker(void *arg)
{
	struct nt_bench *b = (struct nt_bench *)arg;
	uint32_t idx = 0;
	pin_cpu(2);
	for (;;) {
		if (ctil_ntsync_wait(b->dev, &b->go_ev, 1, 0, UINT64_MAX, 1u, &idx) != 0)
			break;
		if (b->stop)
			break;
		b->t_send = now_ns();
		(void)ctil_ntsync_event_set(b->reply_ev);
	}
	return NULL;
}

static void run_bench(int dev)
{
	enum { N_FAST = 2000, N_XCORE = 1000, N_TIMEOUT = 200 };
	uint64_t samples[N_FAST];
	uint32_t idx = 0;
	size_t i;

	pin_cpu(0);

	/* 1. Uncontended userspace mutex fastpath (no sleep) */
	{
		pthread_mutex_t mu = PTHREAD_MUTEX_INITIALIZER;
		for (i = 0; i < N_FAST; i++) {
			uint64_t t0 = now_ns();
			pthread_mutex_lock(&mu);
			pthread_mutex_unlock(&mu);
			samples[i] = now_ns() - t0;
		}
		report_stats("futex_userspace_nosleep", samples, N_FAST);
		pthread_mutex_destroy(&mu);
	}

	/* 2. ntsync wait_any(1) no-sleep */
	{
		int ev = ctil_ntsync_create_event(dev, 1, 1);
		for (i = 0; i < N_FAST; i++) {
			uint64_t t0 = now_ns();
			(void)ctil_ntsync_wait(dev, &ev, 1, 0, 0, 1u, &idx);
			samples[i] = now_ns() - t0;
		}
		report_stats("ntsync_wait_any_1_nosleep", samples, N_FAST);
		close(ev);
	}

	/* 3. ntsync wait_all(4) no-sleep */
	{
		int evs[4];
		int k;
		for (k = 0; k < 4; k++)
			evs[k] = ctil_ntsync_create_event(dev, 1, 1);
		for (i = 0; i < N_FAST; i++) {
			uint64_t t0 = now_ns();
			(void)ctil_ntsync_wait(dev, evs, 4, 1, 0, 1u, &idx);
			samples[i] = now_ns() - t0;
		}
		report_stats("ntsync_wait_all_4_nosleep", samples, N_FAST);
		for (k = 0; k < 4; k++)
			close(evs[k]);
	}

	/* 4. pthread_cond cross-core wake (CPU 0 -> CPU 2) */
	{
		struct cond_bench cb;
		pthread_t th;
		memset(&cb, 0, sizeof cb);
		pthread_mutex_init(&cb.mu, NULL);
		pthread_cond_init(&cb.cv_go, NULL);
		pthread_cond_init(&cb.cv_done, NULL);
		pthread_create(&th, NULL, cond_bench_worker, &cb);
		pthread_mutex_lock(&cb.mu);
		for (i = 0; i < N_XCORE; i++) {
			cb.done = 0;
			cb.go = 1;
			pthread_cond_signal(&cb.cv_go);
			while (!cb.done)
				pthread_cond_wait(&cb.cv_done, &cb.mu);
			samples[i] = now_ns() - cb.t_send;
		}
		cb.stop = 1;
		pthread_cond_signal(&cb.cv_go);
		pthread_mutex_unlock(&cb.mu);
		pthread_join(th, NULL);
		pthread_cond_destroy(&cb.cv_go);
		pthread_cond_destroy(&cb.cv_done);
		pthread_mutex_destroy(&cb.mu);
		report_stats("pthread_cond_xcore_0to2", samples, N_XCORE);
	}

	/* 5. ntsync wait_any(1), wait_any(4), wait_all(4) cross-core wake */
	{
		struct nt_bench nb;
		pthread_t th;
		int evs[4];
		int k, ok = 1;
		for (k = 0; k < 4; k++) {
			evs[k] = ctil_ntsync_create_event(dev, 0, 0);
			if (evs[k] < 0)
				ok = 0;
		}
		nb.dev = dev;
		nb.go_ev = ctil_ntsync_create_event(dev, 0, 0);
		if (nb.go_ev < 0)
			ok = 0;
		if (!ok) {
			fprintf(stderr, "FAIL: bench create_event failed\n");
			failed = 1;
			if (nb.go_ev >= 0)
				close(nb.go_ev);
			for (k = 0; k < 4; k++)
				if (evs[k] >= 0)
					close(evs[k]);
			return;
		}
		nb.reply_ev = evs[3];
		nb.stop = 0;
		nb.t_send = 0;
		pthread_create(&th, NULL, nt_bench_worker, &nb);

		for (i = 0; i < N_XCORE; i++) {
			if (ctil_ntsync_event_set(nb.go_ev) != 0 ||
			    ctil_ntsync_wait(dev, &evs[3], 1, 0, UINT64_MAX, 1u, &idx) != 0) {
				fprintf(stderr, "FAIL: bench wait_any_1_xcore failed\n");
				failed = 1;
				break;
			}
			samples[i] = now_ns() - nb.t_send;
		}
		if (!failed)
			report_stats("ntsync_wait_any_1_xcore", samples, N_XCORE);

		for (i = 0; !failed && i < N_XCORE; i++) {
			if (ctil_ntsync_event_set(nb.go_ev) != 0 ||
			    ctil_ntsync_wait(dev, evs, 4, 0, UINT64_MAX, 1u, &idx) != 0) {
				fprintf(stderr, "FAIL: bench wait_any_4_xcore failed\n");
				failed = 1;
				break;
			}
			samples[i] = now_ns() - nb.t_send;
		}
		if (!failed)
			report_stats("ntsync_wait_any_4_xcore", samples, N_XCORE);

		for (i = 0; !failed && i < N_XCORE; i++) {
			if (ctil_ntsync_event_set(evs[0]) != 0 ||
			    ctil_ntsync_event_set(evs[1]) != 0 ||
			    ctil_ntsync_event_set(evs[2]) != 0 ||
			    ctil_ntsync_event_set(nb.go_ev) != 0 ||
			    ctil_ntsync_wait(dev, evs, 4, 1, UINT64_MAX, 1u, &idx) != 0) {
				fprintf(stderr, "FAIL: bench wait_all_4_xcore failed\n");
				failed = 1;
				break;
			}
			samples[i] = now_ns() - nb.t_send;
		}
		if (!failed)
			report_stats("ntsync_wait_all_4_xcore", samples, N_XCORE);

		nb.stop = 1;
		(void)ctil_ntsync_event_set(nb.go_ev);
		pthread_join(th, NULL);
		close(nb.go_ev);
		for (k = 0; k < 4; k++)
			close(evs[k]);
	}

	/* 6. ntsync 1 ms deadline timeout lateness */
	if (!failed) {
		int ev = ctil_ntsync_create_event(dev, 0, 0);
		if (ev < 0) {
			fprintf(stderr, "FAIL: bench create timeout event failed\n");
			failed = 1;
			return;
		}
		for (i = 0; i < N_TIMEOUT; i++) {
			uint64_t t0 = now_ns();
			uint64_t elapsed;
			if (ctil_ntsync_wait(dev, &ev, 1, 0, 1000000ull, 1u, &idx) != -1) {
				fprintf(stderr, "FAIL: bench timeout wait returned non-timeout\n");
				failed = 1;
				break;
			}
			elapsed = now_ns() - t0;
			samples[i] = elapsed > 1000000ull ? (elapsed - 1000000ull) : 0;
		}
		if (!failed)
			report_stats("ntsync_timeout_1ms", samples, N_TIMEOUT);
		close(ev);
	}
}

int main(int argc, char **argv)
{
	int dev;
	int bench = 0;
	int i;

	for (i = 1; i < argc; i++) {
		if (strcmp(argv[i], "--bench") == 0)
			bench = 1;
	}

#if !CTIL_HAVE_NTSYNC
	printf("skipped: ntsync unavailable (no kernel header)\n");
	return 0;
#endif

	dev = ctil_ntsync_open();
	if (dev < 0) {
		printf("skipped: no /dev/ntsync\n");
		return 0;
	}

	test_events(dev);
	test_sem(dev);
	test_mutex(dev);
	test_mutex_ownerdead(dev);
	test_wait_any_4(dev);
	test_wait_all_4(dev);
	test_timeout_1ms(dev);

	if (failed) {
		close(dev);
		return 1;
	}

	if (bench)
		run_bench(dev);

	close(dev);
	if (failed)
		return 1;
	printf("hostisa_ntsync: PASS\n");
	return 0;
}
