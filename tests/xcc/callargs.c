/* SPDX-License-Identifier: GPL-3.0-or-later */
/* How a call hands over its first three arguments (callargs.cmake): in host registers where the caller knows the function,
 * in the state on every other way in. One function is entered both ways, and with frames of every kind around it. */
#include <setjmp.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>

#define NI __attribute__((noinline))

NI static long three(long a, long b, long c) { return a * 100 + b * 10 + c; }
NI static long middle_unread(long a, long b, long c) { (void)b; return a * 7 - c; }
NI static long last_only(long a, long b, long c) { (void)a; (void)b; return c + 1; }
NI static long none_read(long a, long b, long c) { (void)a; (void)b; (void)c; return 5; }
NI static long six(long a, long b, long c, long d, long e, long f) { return a + 2 * b + 3 * c + 4 * d + 5 * e + 6 * f; }

/* handed on as they are, turned round, one of them changed */
NI static long on(long a, long b, long c) { return three(a, b, c) + 1; }
NI static long round_(long a, long b, long c) { return three(c, a, b) - three(b, c, a); }
NI static long change(long a, long b, long c) { return three(a, b + 1, c) + a; }
/* the callee's three are known to read less than the convention lets a call read */
NI static long reads_one(long a) { return last_only(a, a + 1, a + 2) + none_read(1, 2, 3); }

/* a call that does not return a value before the arguments are used again */
NI static long
again(long a, long b, long c)
{
	long s = three(b, c, a);

	s += three(a, b, c);
	return s * 2 + a - b + c;
}

/* so many values in the loop that the arguments have no register of their own */
NI static long
crowded(const long *t, long n, long k)
{
	long a = 1, b = 2, c = 3, d = 4, e = 5, f = 6, g = 7, h = 8, m = 9, o = 10, p = 11, q = 12, i, j;

	for (j = 0; j < 3; j++)
		for (i = 0; i < 8; i++) {
			a += b ^ i; b += c + a; c ^= d + b; d += e ^ c; e += f + d; f ^= g + e;
			g += h ^ f; h += m + g; m ^= o + h; o += p ^ m; p += q + o; q ^= a + p;
		}
	return (a ^ b ^ c ^ d ^ e ^ f ^ g ^ h ^ m ^ o ^ p ^ q) + t[k] * n;
}

/* cycles: what the other reads is not known yet when the first of them is looked at */
static long odd(long n, long s, long t);
NI static long even(long n, long s, long t) { return n == 0 ? s - t : odd(n - 1, s + n, t); }
NI static long odd(long n, long s, long t) { return n == 0 ? t - s : even(n - 1, s, t + n); }
NI static long self(long n, long a, long b) { return n == 0 ? a : self(n - 1, b, a + b); }
/* a cycle whose functions read one and two of the three: that is all they are handed */
static long pong(long n, long x);
NI static long ping(long n) { long r = 7; if (n > 0) r += pong(n - 1, n); return r; }
NI static long pong(long n, long x) { long r = x; if (n > 0) r += ping(n - 1); return r; }
/* deeper than the native stack: the frames above are dropped under it and made again on the way back */
NI static long deep(long n, long a, long b) { return n == 0 ? a : deep(n - 1, b, a) + (n & 1) + b - a; }

/* the same function by name and by a pointer, and from the library's sort */
static long (*volatile by_pointer)(long, long, long) = three;
static long (*volatile one_by_pointer)(long) = reads_one;
/* what is behind a pointer may read all the convention has: but not more than this function's type gives it */
NI static long through(long a) { return one_by_pointer(a) + 1; }
NI static long calls_through(long a, long b) { return through(a) + b; }
static long calls;
NI static int
compare(const void *x, const void *y)
{
	int a = *(const int *)x, b = *(const int *)y;

	calls += last_only(a, b, 0);
	return a < b ? -1 : a > b;
}

/* out of a callee by longjmp, its arguments gone, and into it again */
static jmp_buf env;
NI static void out(long a, long b, long c) { if (three(a, b, c) > 300) longjmp(env, (int)(a + b + c)); }
NI static long
jumps(long a, long b, long c)
{
	volatile long tries = 0;
	int r = setjmp(env);

	if (r == 0)
		out(a, b, c);
	else if (tries++ < 3)
		out(a + tries, b, c + r);
	return r * 10 + tries;
}

/* floats, small types and a structure among them */
struct pair { long x, y; };
NI static double mix(double a, long b, float c) { return a * (double)b + (double)c; }
NI static long small(signed char a, unsigned short b, int c) { return (long)a * 3 + b - c; }
NI static long by_value(struct pair p, long c) { return p.x * p.y - c; }
NI static long sum(int n, ...)
{
	va_list ap;
	long s = 0;

	va_start(ap, n);
	while (n-- > 0)
		s = s * 3 + va_arg(ap, long);
	va_end(ap);
	return s;
}

/* the code callargs.cmake reads: three arguments, a call in a loop */
NI static long
hands_over(long n)
{
	long s = 0, i;

	for (i = 0; i < n; i++)
		s += three(i, s, n);
	return s;
}

static int bad;
static void
is(const char *what, long got, long want)
{
	if (got != want) {
		printf("%s: %ld, not %ld\n", what, got, want);
		bad = 1;
	}
}
#define IS(call, want) is(#call, (long)(call), (want))

int
main(void)
{
	static const long t[4] = {11, 22, 33, 44};
	int v[9] = {5, 3, 9, 1, 7, 2, 8, 4, 6}, i;
	struct pair p = {6, 7};

	IS(three(1, 2, 3), 123);
	IS(by_pointer(1, 2, 3), 123);
	IS(middle_unread(4, 99, 5), 23);
	IS(six(1, 2, 3, 4, 5, 6), 91);
	IS(on(4, 5, 6), 457);
	IS(round_(1, 2, 3), 312 - 231);
	IS(change(1, 2, 3), 134);
	IS(reads_one(40), 43 + 5);
	IS(again(1, 2, 3), (231 + 123) * 2 + 2);
	IS(calls_through(40, 9), 43 + 5 + 1 + 9);
	IS(crowded(t, 5, 2) - crowded(t, 3, 2), 66);
	IS(crowded(t, 5, 3) - crowded(t, 5, 1), 110);
	IS(even(9, 0, 0), (8 + 6 + 4 + 2) - (9 + 7 + 5 + 3 + 1));
	IS(even(10, 1, 2), 1 + 30 - 2 - 25);
	IS(self(30, 0, 1), 832040);
	IS(ping(5), 7 + 5 + 7 + 3 + 7 + 1);
	IS(pong(4, 100), 100 + 7 + 3 + 7 + 1);
	IS(deep(20000, 1, 1), 1 + 10000);
	IS(three(three(1, 0, 0), three(0, 1, 0), three(0, 0, 1)), 10101);
	IS(three(by_pointer(0, 0, 1), last_only(9, 9, 1), middle_unread(1, 8, 4)), 123);
	qsort(v, 9, sizeof v[0], compare);
	for (i = 0; i < 9; i++)
		IS(v[i], i + 1);
	IS(calls > 0, 1);
	IS(jumps(1, 2, 3), 0);
	/* 3 1 2, 4 1 8, 5 1 15, 6 1 23: four ways out, the last with 30 */
	IS(jumps(3, 1, 2), 30 * 10 + 4);
	IS(mix(1.5, 4, 0.25f) * 100, 625);
	IS(small(-3, 65535, 7), 65519);
	IS(by_value(p, 2), 40);
	IS(sum(4, 1L, 2L, 3L, 4L), ((1 * 3 + 2) * 3 + 3) * 3 + 4);
	IS(hands_over(3), 3 + (100 + 30 + 3) + (200 + 1360 + 3));
	if (!bad)
		puts("callargs ok");
	return bad;
}
