/* SPDX-License-Identifier: GPL-3.0-or-later */
/*
 * pthread.c: <pthread.h> ([POSIX]) over the portable bitcode sys calls
 * 57..62 (thread-create, thread-join, thread-detach, thread-self, futex-wait,
 * futex-wake; src/isa/cbc/sys.lisp, B3 in tools/xcc/README.md).
 */
#include <errno.h>
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <xcc/sys.h>

int __xcc_atfork(void (*prepare)(void), void (*parent)(void), void (*child)(void));
extern uint32_t __xcc_threaded;

#define PTHREAD_KEYS_MAX 128
#define PTHREAD_DTOR_ITERS 4

/* Mutex layout overlaid onto pthread_mutex_t (40 bytes, long aligned).
 * All-zero matches PTHREAD_MUTEX_INITIALIZER (unlocked normal mutex). */
struct xcc_mutex {
	uint32_t state; /* 0 unlocked, 1 locked uncontended, 2 locked contended */
	uint32_t type;  /* 0 normal, 1 recursive, 2 errorcheck */
	uint32_t count;
	uint32_t pad;
	uint64_t owner;
};

/* Condition variable layout overlaid onto pthread_cond_t (48 bytes, long long aligned).
 * All-zero matches PTHREAD_COND_INITIALIZER (CLOCK_REALTIME). */
struct xcc_cond {
	uint32_t seq;
	uint32_t waiters;
	uint32_t clk; /* 0 CLOCK_REALTIME, 1 CLOCK_MONOTONIC */
};

static struct {
	pthread_mutex_t mu;
	unsigned char used[PTHREAD_KEYS_MAX];
	uint32_t gen[PTHREAD_KEYS_MAX];
	void (*dtor[PTHREAD_KEYS_MAX])(void *);
} g_keys;

static __thread void *g_tls_val[PTHREAD_KEYS_MAX];
static __thread uint32_t g_tls_gen[PTHREAD_KEYS_MAX];

struct xcc_tstart {
	void *(*fn)(void *);
	void *arg;
};

static void
run_key_dtors(void)
{
	int iter;
	unsigned i;

	for (iter = 0; iter < PTHREAD_DTOR_ITERS; iter++) {
		int ran = 0;

		for (i = 0; i < PTHREAD_KEYS_MAX; i++) {
			void *v = g_tls_val[i];
			void (*dtor)(void *) = NULL;

			if (v == NULL)
				continue;
			pthread_mutex_lock(&g_keys.mu);
			if (g_keys.used[i] && g_tls_gen[i] == g_keys.gen[i])
				dtor = g_keys.dtor[i];
			pthread_mutex_unlock(&g_keys.mu);
			g_tls_val[i] = NULL;
			if (dtor != NULL) {
				dtor(v);
				ran = 1;
			}
		}
		if (!ran)
			break;
	}
}

static void *
xcc_thread_tramp(void *vp)
{
	struct xcc_tstart *st = vp;
	void *(*fn)(void *) = st->fn;
	void *arg = st->arg;
	void *ret;

	free(st);
	ret = fn(arg);
	run_key_dtors();
	return ret;
}

int
pthread_create(pthread_t *restrict t, const pthread_attr_t *restrict a, void *(*f)(void *), void *restrict arg)
{
	struct xcc_tstart *st;
	int detached = a != NULL && a->__size[0] == PTHREAD_CREATE_DETACHED ? 1 : 0;
	long long r;

	if (f == NULL)
		return EINVAL;
	st = malloc(sizeof *st);
	if (st == NULL)
		return ENOMEM;
	st->fn = f;
	st->arg = arg;
	/* Enable malloc's futex mutex before spawning the first child thread. */
	__atomic_store_n(&__xcc_threaded, 1u, __ATOMIC_RELEASE);
	r = __xcc_sys(XCC_SYS_THREAD_CREATE, (long long)(uintptr_t)xcc_thread_tramp, (long long)(uintptr_t)st,
	    detached, 0, 0, 0);
	if (r < 0) {
		free(st);
		return (int)-r;
	}
	if (t != NULL)
		*t = (pthread_t)r;
	return 0;
}

int
pthread_join(pthread_t t, void **r)
{
	uint64_t rv = 0;
	long long rc = __xcc_sys(XCC_SYS_THREAD_JOIN, (long long)t, (long long)(uintptr_t)&rv, 0, 0, 0, 0);

	if (rc < 0)
		return (int)-rc;
	if (r != NULL)
		*r = (void *)(uintptr_t)rv;
	return 0;
}

int
pthread_detach(pthread_t t)
{
	long long rc = __xcc_sys(XCC_SYS_THREAD_DETACH, (long long)t, 0, 0, 0, 0, 0);

	return rc < 0 ? (int)-rc : 0;
}

pthread_t
pthread_self(void)
{
	long long r = __xcc_sys(XCC_SYS_THREAD_SELF, 0, 0, 0, 0, 0, 0);

	return r > 0 ? (pthread_t)r : (pthread_t)1;
}

int pthread_equal(pthread_t a, pthread_t b) { return a == b; }

int pthread_attr_init(pthread_attr_t *a) { memset(a, 0, sizeof *a); return 0; }
int pthread_attr_destroy(pthread_attr_t *a) { (void)a; return 0; }

int
pthread_attr_setdetachstate(pthread_attr_t *a, int s)
{
	if (s != PTHREAD_CREATE_JOINABLE && s != PTHREAD_CREATE_DETACHED)
		return EINVAL;
	a->__size[0] = (char)s;
	return 0;
}

int pthread_attr_setstacksize(pthread_attr_t *a, size_t n) { (void)a, (void)n; return 0; }

int pthread_mutexattr_init(pthread_mutexattr_t *a) { memset(a, 0, sizeof *a); return 0; }
int pthread_mutexattr_destroy(pthread_mutexattr_t *a) { (void)a; return 0; }

int
pthread_mutexattr_settype(pthread_mutexattr_t *a, int t)
{
	if (t < 0 || t > 2)
		return EINVAL;
	a->__size[0] = (char)t;
	return 0;
}

int
pthread_mutex_init(pthread_mutex_t *restrict m, const pthread_mutexattr_t *restrict a)
{
	struct xcc_mutex *xm = (struct xcc_mutex *)(void *)m;

	memset(m, 0, sizeof *m);
	if (a != NULL)
		xm->type = (uint32_t)(unsigned char)a->__size[0];
	return 0;
}

int
pthread_mutex_destroy(pthread_mutex_t *m)
{
	struct xcc_mutex *xm = (struct xcc_mutex *)(void *)m;

	return __atomic_load_n(&xm->state, __ATOMIC_RELAXED) != 0 ? EBUSY : 0;
}

int
pthread_mutex_lock(pthread_mutex_t *m)
{
	struct xcc_mutex *xm = (struct xcc_mutex *)(void *)m;
	uint32_t c = 0;

	if (xm->type == 1u && __atomic_load_n(&xm->state, __ATOMIC_RELAXED) != 0 &&
	    __atomic_load_n(&xm->owner, __ATOMIC_RELAXED) == (uint64_t)pthread_self()) {
		xm->count++;
		return 0;
	}
	if (__atomic_compare_exchange_n(&xm->state, &c, 1u, 0, __ATOMIC_ACQUIRE, __ATOMIC_RELAXED)) {
		if (xm->type != 0u) {
			xm->owner = (uint64_t)pthread_self();
			xm->count = 1;
		}
		return 0;
	}
	if (c != 2u)
		c = __atomic_exchange_n(&xm->state, 2u, __ATOMIC_ACQUIRE);
	while (c != 0u) {
		(void)__xcc_sys(XCC_SYS_FUTEX_WAIT, (long long)(uintptr_t)&xm->state, 2, 0, 0, 0, 0);
		c = __atomic_exchange_n(&xm->state, 2u, __ATOMIC_ACQUIRE);
	}
	if (xm->type != 0u) {
		xm->owner = (uint64_t)pthread_self();
		xm->count = 1;
	}
	return 0;
}

int
pthread_mutex_trylock(pthread_mutex_t *m)
{
	struct xcc_mutex *xm = (struct xcc_mutex *)(void *)m;
	uint32_t c = 0;

	if (xm->type == 1u && __atomic_load_n(&xm->state, __ATOMIC_RELAXED) != 0 &&
	    __atomic_load_n(&xm->owner, __ATOMIC_RELAXED) == (uint64_t)pthread_self()) {
		xm->count++;
		return 0;
	}
	if (!__atomic_compare_exchange_n(&xm->state, &c, 1u, 0, __ATOMIC_ACQUIRE, __ATOMIC_RELAXED))
		return EBUSY;
	if (xm->type != 0u) {
		xm->owner = (uint64_t)pthread_self();
		xm->count = 1;
	}
	return 0;
}

int
pthread_mutex_unlock(pthread_mutex_t *m)
{
	struct xcc_mutex *xm = (struct xcc_mutex *)(void *)m;
	uint32_t prev;

	if (xm->type != 0u) {
		if (xm->count > 1u) {
			xm->count--;
			return 0;
		}
		xm->owner = 0;
		xm->count = 0;
	}
	prev = __atomic_exchange_n(&xm->state, 0u, __ATOMIC_RELEASE);
	if (prev == 0u)
		return EPERM;
	if (prev == 2u)
		(void)__xcc_sys(XCC_SYS_FUTEX_WAKE, (long long)(uintptr_t)&xm->state, 1, 0, 0, 0, 0);
	return 0;
}

int
pthread_cond_init(pthread_cond_t *restrict c, const pthread_condattr_t *restrict a)
{
	struct xcc_cond *xc = (struct xcc_cond *)(void *)c;

	memset(c, 0, sizeof *c);
	if (a != NULL && a->__size[0] == CLOCK_MONOTONIC)
		xc->clk = 1;
	return 0;
}

int pthread_cond_destroy(pthread_cond_t *c) { (void)c; return 0; }

int
pthread_cond_wait(pthread_cond_t *restrict c, pthread_mutex_t *restrict m)
{
	struct xcc_cond *xc = (struct xcc_cond *)(void *)c;
	uint32_t seq = __atomic_load_n(&xc->seq, __ATOMIC_ACQUIRE);

	__atomic_fetch_add(&xc->waiters, 1u, __ATOMIC_SEQ_CST);
	pthread_mutex_unlock(m);
	while (__atomic_load_n(&xc->seq, __ATOMIC_ACQUIRE) == seq) {
		long long r = __xcc_sys(XCC_SYS_FUTEX_WAIT, (long long)(uintptr_t)&xc->seq, (long long)seq, 0, 0, 0, 0);

		if (r != 0 && r != -EINTR)
			break;
	}
	__atomic_fetch_sub(&xc->waiters, 1u, __ATOMIC_SEQ_CST);
	pthread_mutex_lock(m);
	return 0;
}

int
pthread_cond_timedwait(pthread_cond_t *restrict c, pthread_mutex_t *restrict m, const struct timespec *restrict t)
{
	struct xcc_cond *xc = (struct xcc_cond *)(void *)c;
	uint64_t ts[2];
	uint32_t seq;
	int fflags, ret = 0;

	if (t == NULL || t->tv_nsec < 0 || t->tv_nsec >= 1000000000L)
		return EINVAL;
	ts[0] = (uint64_t)t->tv_sec;
	ts[1] = (uint64_t)t->tv_nsec;
	fflags = xc->clk == 1 ? 2 : 1;
	seq = __atomic_load_n(&xc->seq, __ATOMIC_ACQUIRE);
	__atomic_fetch_add(&xc->waiters, 1u, __ATOMIC_SEQ_CST);
	pthread_mutex_unlock(m);
	while (__atomic_load_n(&xc->seq, __ATOMIC_ACQUIRE) == seq) {
		long long r = __xcc_sys(XCC_SYS_FUTEX_WAIT, (long long)(uintptr_t)&xc->seq, (long long)seq,
		    (long long)(uintptr_t)ts, fflags, 0, 0);

		if (r == -ETIMEDOUT) {
			ret = ETIMEDOUT;
			break;
		}
		if (r != 0 && r != -EINTR)
			break;
	}
	__atomic_fetch_sub(&xc->waiters, 1u, __ATOMIC_SEQ_CST);
	pthread_mutex_lock(m);
	return ret;
}

int
pthread_cond_signal(pthread_cond_t *c)
{
	struct xcc_cond *xc = (struct xcc_cond *)(void *)c;

	__atomic_fetch_add(&xc->seq, 1u, __ATOMIC_SEQ_CST);
	if (__atomic_load_n(&xc->waiters, __ATOMIC_SEQ_CST) > 0u)
		(void)__xcc_sys(XCC_SYS_FUTEX_WAKE, (long long)(uintptr_t)&xc->seq, 1, 0, 0, 0, 0);
	return 0;
}

int
pthread_cond_broadcast(pthread_cond_t *c)
{
	struct xcc_cond *xc = (struct xcc_cond *)(void *)c;

	__atomic_fetch_add(&xc->seq, 1u, __ATOMIC_SEQ_CST);
	if (__atomic_load_n(&xc->waiters, __ATOMIC_SEQ_CST) > 0u)
		(void)__xcc_sys(XCC_SYS_FUTEX_WAKE, (long long)(uintptr_t)&xc->seq, 0x7fffffff, 0, 0, 0, 0);
	return 0;
}

int
pthread_once(pthread_once_t *o, void (*f)(void))
{
	int cur = __atomic_load_n(o, __ATOMIC_ACQUIRE);

	if (cur == 2)
		return 0;
	for (;;) {
		int zero = 0;

		if (__atomic_compare_exchange_n(o, &zero, 1, 0, __ATOMIC_ACQUIRE, __ATOMIC_RELAXED)) {
			f();
			__atomic_store_n(o, 2, __ATOMIC_RELEASE);
			(void)__xcc_sys(XCC_SYS_FUTEX_WAKE, (long long)(uintptr_t)o, 0x7fffffff, 0, 0, 0, 0);
			return 0;
		}
		if (zero == 2)
			return 0;
		(void)__xcc_sys(XCC_SYS_FUTEX_WAIT, (long long)(uintptr_t)o, 1, 0, 0, 0, 0);
		if (__atomic_load_n(o, __ATOMIC_ACQUIRE) == 2)
			return 0;
	}
}

/* fork (proc.c) runs them */
int
pthread_atfork(void (*prepare)(void), void (*parent)(void), void (*child)(void))
{
	return __xcc_atfork(prepare, parent, child);
}

/* thread-specific data keys ([POSIX] pthread_key_create) */
int
pthread_key_create(pthread_key_t *key, void (*dtor)(void *))
{
	unsigned i;

	pthread_mutex_lock(&g_keys.mu);
	for (i = 0; i < PTHREAD_KEYS_MAX; i++) {
		if (!g_keys.used[i]) {
			g_keys.used[i] = 1;
			g_keys.gen[i]++;
			if (g_keys.gen[i] == 0)
				g_keys.gen[i] = 1;
			g_keys.dtor[i] = dtor;
			*key = (pthread_key_t)i;
			pthread_mutex_unlock(&g_keys.mu);
			return 0;
		}
	}
	pthread_mutex_unlock(&g_keys.mu);
	return EAGAIN;
}

int
pthread_key_delete(pthread_key_t key)
{
	if (key >= PTHREAD_KEYS_MAX)
		return EINVAL;
	pthread_mutex_lock(&g_keys.mu);
	if (!g_keys.used[key]) {
		pthread_mutex_unlock(&g_keys.mu);
		return EINVAL;
	}
	g_keys.used[key] = 0;
	g_keys.gen[key]++;
	g_keys.dtor[key] = NULL;
	pthread_mutex_unlock(&g_keys.mu);
	return 0;
}

void *
pthread_getspecific(pthread_key_t key)
{
	uint32_t g;

	if (key >= PTHREAD_KEYS_MAX)
		return NULL;
	if (!__atomic_load_n(&g_keys.used[key], __ATOMIC_ACQUIRE))
		return NULL;
	g = __atomic_load_n(&g_keys.gen[key], __ATOMIC_ACQUIRE);
	if (g_tls_gen[key] != g)
		return NULL;
	return g_tls_val[key];
}

int
pthread_setspecific(pthread_key_t key, const void *val)
{
	uint32_t g;

	if (key >= PTHREAD_KEYS_MAX)
		return EINVAL;
	if (!__atomic_load_n(&g_keys.used[key], __ATOMIC_ACQUIRE))
		return EINVAL;
	g = __atomic_load_n(&g_keys.gen[key], __ATOMIC_ACQUIRE);
	g_tls_gen[key] = g;
	g_tls_val[key] = (void *)val;
	return 0;
}

/* condition variable attributes ([POSIX] pthread_condattr_init) */
int pthread_condattr_init(pthread_condattr_t *a) { memset(a, 0, sizeof *a); return 0; }
int pthread_condattr_destroy(pthread_condattr_t *a) { (void)a; return 0; }

int
pthread_condattr_setclock(pthread_condattr_t *a, clockid_t c)
{
	if (c != CLOCK_REALTIME && c != CLOCK_MONOTONIC)
		return EINVAL;
	a->__size[0] = (char)c;
	return 0;
}

int
pthread_condattr_getclock(const pthread_condattr_t *restrict a, clockid_t *restrict c)
{
	*c = a->__size[0] == CLOCK_MONOTONIC ? CLOCK_MONOTONIC : CLOCK_REALTIME;
	return 0;
}

int sched_yield(void);
int sched_yield(void) { return 0; }
