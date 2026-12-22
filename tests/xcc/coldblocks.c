/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Where blocks are written (coldblocks.cmake): those that lead only to a call that never returns come after a function's
 * others. Each way through is run, the cold ones by a longjmp out of them. */
#include <setjmp.h>
#include <stdio.h>

#define NI __attribute__((noinline))

static jmp_buf env;
static volatile long said;

__attribute__((noreturn, noinline)) static void
stop(long why)
{
	said = why;
	longjmp(env, 1);
}

NI static long note(long x) { return x * 3 + said; }

/* checks between the steps of a loop, their ways out cold */
NI static long
hot_loop(const int *t, int n)
{
	long s = 0;
	int i;

	for (i = 0; i < n; i++) {
		if (t[i] < 0)
			stop(100 + i);
		s += t[i];
		if (s > 1000000)
			stop(200 + i);
		if (t[i] == 7)
			s ^= 5;
	}
	return s;
}

/* a cold way with a loop, a branch and calls of its own */
NI static long
cold_loop(int n)
{
	if (n > 50) {
		long k, s = 0;

		for (k = 0; k < n; k++)
			s += k & 1 ? note(k) : k;
		if (s & 1)
			stop(s);
		stop(-s);
	}
	return n + 1;
}

/* a block that a cold-looking way and a hot one both reach goes on: it is not cold */
NI static long
both(int n, int m)
{
	long r = 1;

	if (n > 5) {
		r = note(n);
		if (m == 3)
			stop(r);
		goto on;
	}
	r = n * 2;
on:
	return r + note(m);
}

/* a function that is cold as a whole */
__attribute__((noreturn)) NI static void
all_cold(int n)
{
	long s = note(n);

	if (n & 1)
		s += note(n + 1);
	while (n-- > 0)
		s += n;
	stop(s);
}

/* a switch among cold and other ways, the last word of the function a cold one's */
NI static int
last_cold(int n)
{
	switch (n) {
	case 0: return 4;
	case 1: stop(11);
	case 2: return 6;
	case 3: stop(13);
	case 4: return 9;
	}
	stop(99);
}

#define COLD(call, what) \
	do { \
		said = 0; \
		if (setjmp(env) == 0) { \
			(void)(call); \
			printf("%s came back\n", #call); \
			return 1; \
		} \
		if (said != (what)) { \
			printf("%s: %ld, not %ld\n", #call, said, (long)(what)); \
			return 1; \
		} \
	} while (0)
#define SAME(call, what) \
	do { \
		long got_ = (said = 0, (call)); \
		if (got_ != (what)) { \
			printf("%s: %ld, not %ld\n", #call, got_, (long)(what)); \
			return 1; \
		} \
	} while (0)

int
main(void)
{
	static int a[6] = {1, 7, 3, 7, 5, 9}, b[4] = {4, 5, -6, 7}, c[3] = {900000, 200000, 1};

	SAME(hot_loop(a, 6), 32);
	COLD(hot_loop(b, 4), 102);
	COLD(hot_loop(c, 3), 201);
	SAME(cold_loop(50), 51);
	COLD(cold_loop(51), 650 + 3 * 625);
	COLD(cold_loop(53), -(702 + 3 * 676));
	SAME(both(2, 3), 13);
	SAME(both(6, 2), 18 + 6);
	COLD(both(6, 3), 18);
	COLD((all_cold(4), 0), 12 + 6);
	COLD((all_cold(5), 0), 15 + 18 + 10);
	SAME(last_cold(0) + last_cold(2) + last_cold(4), 19);
	COLD(last_cold(1), 11);
	COLD(last_cold(3), 13);
	COLD(last_cold(5), 99);
	puts("coldblocks ok");
	return 0;
}
