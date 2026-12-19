/* SPDX-License-Identifier: GPL-3.0-or-later */
/*
 * End-to-end verification for P1 (declarative native Linux syscall lowering)
 * and R3 (zero-runtime pure-Lisp static ELF with _start reading argc/argv/envp/auxv).
 */
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/auxv.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <time.h>
#include <unistd.h>
#include <x86intrin.h>

static __thread int tls_init_var = 12345;
static __thread int tls_zero_var;

int
main(int argc, char **argv)
{
	const char *e1, *e2, *path;
	char *p;
	FILE *f;
	struct stat st;
	char buf[32];
	size_t nr;
	struct timespec ts;
	int sv[2];
	char sb[8];
	volatile long long a = LLONG_MIN, b = -1;
	volatile long long q, rem;
	unsigned long long t0, t1;

	if (argc != 3 || !argv[0] || !argv[0][0])
		return 10;
	printf("argc=%d arg1=%s\n", argc, argv[1]);

	e1 = getenv("P1_R3_TEST_ENV");
	e2 = getenv("P1_R3_UNSET_VAR_XYZ");
	printf("env=%s unset=%d\n", e1 ? e1 : "NULL", e2 == NULL ? 1 : 0);

	printf("tls=%d,%d\n", tls_init_var, tls_zero_var);
	tls_init_var += 5;
	tls_zero_var = 99;
	printf("tls2=%d,%d\n", tls_init_var, tls_zero_var);

	p = malloc(100000);
	if (!p)
		return 11;
	memset(p, 0x5A, 100000);
	printf("malloc=%d\n", (p[0] == 0x5A && p[99999] == 0x5A) ? 1 : 0);
	free(p);

	path = argv[2];
	f = fopen(path, "wb");
	if (!f)
		return 12;
	fputs("p1-r3-payload", f);
	fclose(f);
	if (stat(path, &st) != 0)
		return 13;
	memset(buf, 0, sizeof buf);
	f = fopen(path, "rb");
	if (!f)
		return 14;
	nr = fread(buf, 1, sizeof buf - 1, f);
	fclose(f);
	if (unlink(path) != 0)
		return 15;
	printf("file=%zu:%s stat_sz=%ld\n", nr, buf, (long)st.st_size);

	if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0)
		return 16;
	t0 = __rdtsc();
	t1 = __rdtsc();
	printf("clk=1 pid_ok=%d aux_pg=%lu tsc_ok=%d\n",
	    getpid() > 0 ? 1 : 0, (unsigned long)getauxval(AT_PAGESZ), t1 >= t0 ? 1 : 0);

	q = a / b;
	rem = a % b;
	printf("divwrap=%d,%lld fp=%.2f\n", q == LLONG_MIN ? 1 : 0, rem, 7.5 / 2.0);

	if (socketpair(AF_UNIX, SOCK_STREAM, 0, sv) != 0)
		return 17;
	if (write(sv[0], "PING", 4) != 4)
		return 18;
	memset(sb, 0, sizeof sb);
	if (read(sv[1], sb, 4) != 4)
		return 19;
	close(sv[0]);
	close(sv[1]);
	printf("sock=%s\n", sb);
	return 7;
}
