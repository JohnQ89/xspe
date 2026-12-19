/* SPDX-License-Identifier: GPL-3.0-or-later */
/* threads_sockets.c: end-to-end test of B3 (pthreads, futex mutex/cond, MT malloc,
 * per-thread __thread + pthread_key destructors, pthread_once, getauxval) and B8
 * (BSD TCP/UDP/UNIX sockets, sendmsg/recvmsg, setsockopt/getsockopt, select,
 * inet_pton/inet_ntop, getaddrinfo/getnameinfo) under xcc -o (cbcaot --exec). */
#include <arpa/inet.h>
#include <errno.h>
#include <netdb.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/auxv.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <time.h>
#include <unistd.h>

#define NWORKERS 4
#define ITERS 250

static pthread_mutex_t g_mu = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t g_cv_ready = PTHREAD_COND_INITIALIZER;
static pthread_cond_t g_cv_go = PTHREAD_COND_INITIALIZER;
static pthread_once_t g_once = PTHREAD_ONCE_INIT;
static pthread_key_t g_key;
static int g_once_calls;
static int g_ready;
static int g_go;
static long g_sum;
static int g_dtors;
static __thread int t_local = 7;

static void
once_fn(void)
{
	__atomic_fetch_add(&g_once_calls, 1, __ATOMIC_SEQ_CST);
}

static void
key_dtor(void *p)
{
	free(p);
	__atomic_fetch_add(&g_dtors, 1, __ATOMIC_SEQ_CST);
}

static void *
worker_fn(void *arg)
{
	long id = (long)(uintptr_t)arg;
	int i;
	int *box;

	/* Verify fresh __thread initial value per spawned thread */
	if (t_local != 7)
		return (void *)(uintptr_t)901;
	t_local = (int)(100 + id);

	/* Verify pthread_once runs exactly once across all threads */
	pthread_once(&g_once, once_fn);

	/* Verify per-thread pthread_key_t + exit destructor */
	box = malloc(sizeof *box);
	if (!box)
		return (void *)(uintptr_t)902;
	*box = (int)(id * 10);
	if (pthread_setspecific(g_key, box) != 0)
		return (void *)(uintptr_t)903;

	/* Barrier wait via mutex + cond_wait / cond_broadcast */
	pthread_mutex_lock(&g_mu);
	g_ready++;
	if (g_ready == NWORKERS)
		pthread_cond_signal(&g_cv_ready);
	while (!g_go)
		pthread_cond_wait(&g_cv_go, &g_mu);
	pthread_mutex_unlock(&g_mu);

	/* Concurrent malloc/realloc/free churn + contended mutex accumulation */
	for (i = 0; i < ITERS; i++) {
		size_t sz = (size_t)(16 + ((i * 37 + (int)id * 13) & 511));
		char *p = malloc(sz);

		if (!p)
			return (void *)(uintptr_t)904;
		memset(p, (int)(id + 1), sz);
		if ((i & 7) == 0) {
			p = realloc(p, sz * 2);
			if (!p)
				return (void *)(uintptr_t)905;
		}
		if (p[0] != (char)(id + 1))
			return (void *)(uintptr_t)906;
		free(p);

		pthread_mutex_lock(&g_mu);
		g_sum += id;
		pthread_mutex_unlock(&g_mu);
	}

	/* Verify TLS and pthread_getspecific remained isolated */
	if (t_local != (int)(100 + id))
		return (void *)(uintptr_t)907;
	box = pthread_getspecific(g_key);
	if (!box || *box != (int)(id * 10))
		return (void *)(uintptr_t)908;
	if (pthread_equal(pthread_self(), (pthread_t)1))
		return (void *)(uintptr_t)909;
	return (void *)(uintptr_t)(id * 1000 + 7);
}

static int
test_threads(void)
{
	pthread_t th[NWORKERS];
	pthread_condattr_t ca;
	pthread_cond_t tcv;
	pthread_mutex_t tmu = PTHREAD_MUTEX_INITIALIZER;
	struct timespec ts;
	clockid_t clk = CLOCK_REALTIME;
	int i;

	if (pthread_key_create(&g_key, key_dtor) != 0)
		return 1;
	for (i = 0; i < NWORKERS; i++) {
		if (pthread_create(&th[i], NULL, worker_fn, (void *)(uintptr_t)(i + 1)) != 0)
			return 2;
	}
	/* Wait until all workers arrive, then release them together */
	pthread_mutex_lock(&g_mu);
	while (g_ready < NWORKERS)
		pthread_cond_wait(&g_cv_ready, &g_mu);
	g_go = 1;
	pthread_cond_broadcast(&g_cv_go);
	pthread_mutex_unlock(&g_mu);

	for (i = 0; i < NWORKERS; i++) {
		void *rv = NULL;

		if (pthread_join(th[i], &rv) != 0)
			return 3;
		if ((uintptr_t)rv != (uintptr_t)((i + 1) * 1000 + 7))
			return 4;
	}
	if (g_once_calls != 1)
		return 5;
	if (g_sum != (long)(1 + 2 + 3 + 4) * ITERS)
		return 6;
	if (g_dtors != NWORKERS)
		return 7;
	if (t_local != 7)
		return 8;
	if (pthread_key_delete(g_key) != 0)
		return 9;

	/* pthread_cond_timedwait with CLOCK_MONOTONIC must time out cleanly */
	if (pthread_condattr_init(&ca) != 0)
		return 10;
	if (pthread_condattr_setclock(&ca, CLOCK_MONOTONIC) != 0)
		return 11;
	if (pthread_condattr_getclock(&ca, &clk) != 0 || clk != CLOCK_MONOTONIC)
		return 12;
	if (pthread_cond_init(&tcv, &ca) != 0)
		return 13;
	pthread_condattr_destroy(&ca);
	clock_gettime(CLOCK_MONOTONIC, &ts);
	ts.tv_nsec += 5000000L; /* +5 ms */
	if (ts.tv_nsec >= 1000000000L) {
		ts.tv_sec++;
		ts.tv_nsec -= 1000000000L;
	}
	pthread_mutex_lock(&tmu);
	if (pthread_cond_timedwait(&tcv, &tmu, &ts) != ETIMEDOUT)
		return 14;
	pthread_mutex_unlock(&tmu);
	pthread_cond_destroy(&tcv);

	/* getauxval(AT_PAGESZ) must report >= 4096 */
	if (getauxval(AT_PAGESZ) < 4096)
		return 15;
	return 0;
}

static int
test_sockets(void)
{
	int srv, cli, acc, u1, u2, sv[2], on = 1, got_opt = 0;
	socklen_t optlen = sizeof got_opt, alen;
	struct sockaddr_in sa, bound, peer;
	struct iovec iov[2];
	struct msghdr mh;
	fd_set rfds;
	struct timeval tv;
	char buf[64], ipstr[INET6_ADDRSTRLEN], host[64], serv[16];
	struct in6_addr a6;
	struct addrinfo hints, *ai = NULL;
	ssize_t n;

	/* 1. IPv4/IPv6 formatting & parsing */
	if (htons(0x1234) != 0x3412 || htonl(0x12345678u) != 0x78563412u)
		return 20;
	if (inet_pton(AF_INET6, "::1", &a6) != 1 || a6.s6_addr[15] != 1)
		return 21;
	if (!inet_ntop(AF_INET6, &a6, ipstr, sizeof ipstr) || strcmp(ipstr, "::1") != 0)
		return 22;

	/* 2. getaddrinfo + getnameinfo on numeric loopback */
	memset(&hints, 0, sizeof hints);
	hints.ai_family = AF_INET;
	hints.ai_socktype = SOCK_STREAM;
	if (getaddrinfo("127.0.0.1", "8080", &hints, &ai) != 0 || !ai)
		return 23;
	if (getnameinfo(ai->ai_addr, ai->ai_addrlen, host, sizeof host, serv, sizeof serv,
			NI_NUMERICHOST | NI_NUMERICSERV) != 0)
		return 24;
	if (strcmp(host, "127.0.0.1") != 0 || strcmp(serv, "8080") != 0)
		return 25;
	freeaddrinfo(ai);

	/* 3. Loopback TCP: socket, setsockopt, bind(:0), getsockname, listen, connect, accept, select, send/recv */
	srv = socket(AF_INET, SOCK_STREAM | SOCK_CLOEXEC, 0);
	if (srv < 0)
		return 26;
	if (setsockopt(srv, SOL_SOCKET, SO_REUSEADDR, &on, sizeof on) != 0)
		return 27;
	if (getsockopt(srv, SOL_SOCKET, SO_REUSEADDR, &got_opt, &optlen) != 0 || !got_opt)
		return 28;
	memset(&sa, 0, sizeof sa);
	sa.sin_family = AF_INET;
	sa.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
	sa.sin_port = 0;
	if (bind(srv, (struct sockaddr *)&sa, sizeof sa) != 0)
		return 29;
	alen = sizeof bound;
	if (getsockname(srv, (struct sockaddr *)&bound, &alen) != 0 || bound.sin_port == 0)
		return 30;
	if (listen(srv, 4) != 0)
		return 31;

	cli = socket(AF_INET, SOCK_STREAM, 0);
	if (cli < 0)
		return 32;
	if (setsockopt(cli, IPPROTO_TCP, TCP_NODELAY, &on, sizeof on) != 0)
		return 33;
	if (connect(cli, (struct sockaddr *)&bound, sizeof bound) != 0)
		return 34;

	FD_ZERO(&rfds);
	FD_SET(srv, &rfds);
	tv.tv_sec = 2;
	tv.tv_usec = 0;
	if (select(srv + 1, &rfds, NULL, NULL, &tv) != 1 || !FD_ISSET(srv, &rfds))
		return 35;

	alen = sizeof peer;
	acc = accept(srv, (struct sockaddr *)&peer, &alen);
	if (acc < 0)
		return 36;
	if (send(cli, "hello-tcp", 9, MSG_NOSIGNAL) != 9)
		return 37;
	memset(buf, 0, sizeof buf);
	n = recv(acc, buf, sizeof buf, 0);
	if (n != 9 || memcmp(buf, "hello-tcp", 9) != 0)
		return 38;
	if (shutdown(cli, SHUT_WR) != 0)
		return 39;
	if (recv(acc, buf, sizeof buf, 0) != 0)
		return 40;
	close(acc);
	close(cli);
	close(srv);

	/* 4. Loopback UDP: sendto / recvfrom */
	u1 = socket(AF_INET, SOCK_DGRAM, 0);
	u2 = socket(AF_INET, SOCK_DGRAM, 0);
	if (u1 < 0 || u2 < 0)
		return 41;
	memset(&sa, 0, sizeof sa);
	sa.sin_family = AF_INET;
	sa.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
	sa.sin_port = 0;
	if (bind(u1, (struct sockaddr *)&sa, sizeof sa) != 0)
		return 42;
	alen = sizeof bound;
	if (getsockname(u1, (struct sockaddr *)&bound, &alen) != 0)
		return 43;
	if (sendto(u2, "udp-ping", 8, 0, (struct sockaddr *)&bound, sizeof bound) != 8)
		return 44;
	alen = sizeof peer;
	memset(buf, 0, sizeof buf);
	if (recvfrom(u1, buf, sizeof buf, 0, (struct sockaddr *)&peer, &alen) != 8 || memcmp(buf, "udp-ping", 8) != 0)
		return 45;
	close(u1);
	close(u2);

	/* 5. AF_UNIX socketpair + scatter/gather sendmsg/recvmsg */
	if (socketpair(AF_UNIX, SOCK_STREAM, 0, sv) != 0)
		return 46;
	iov[0].iov_base = (void *)"foo-";
	iov[0].iov_len = 4;
	iov[1].iov_base = (void *)"bar";
	iov[1].iov_len = 3;
	memset(&mh, 0, sizeof mh);
	mh.msg_iov = iov;
	mh.msg_iovlen = 2;
	if (sendmsg(sv[0], &mh, 0) != 7)
		return 47;
	memset(buf, 0, sizeof buf);
	iov[0].iov_base = buf;
	iov[0].iov_len = sizeof buf;
	memset(&mh, 0, sizeof mh);
	mh.msg_iov = iov;
	mh.msg_iovlen = 1;
	if (recvmsg(sv[1], &mh, 0) != 7 || memcmp(buf, "foo-bar", 7) != 0)
		return 48;
	close(sv[0]);
	close(sv[1]);
	return 0;
}

int
main(void)
{
	int rc = test_threads();

	if (rc != 0) {
		fprintf(stderr, "threads failed: %d (errno=%d)\n", rc, errno);
		return rc;
	}
	rc = test_sockets();
	if (rc != 0) {
		fprintf(stderr, "sockets failed: %d (errno=%d)\n", rc, errno);
		return rc;
	}
	puts("threads_sockets ok");
	return 0;
}
