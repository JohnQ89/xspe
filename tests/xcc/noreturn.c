/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Calls that never return (noreturn.cmake): what a function holds is right after a check that ends in one, a value that
 * lives on the check's way alone reaches it, and one that comes back by longjmp finds its caller as it was. */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>

#define NI __attribute__((noinline))
#define NORET __attribute__((noreturn, noinline))

static jmp_buf env, inner;
static long seen;
static int table[8] = {3, 1, 4, 1, 5, 9, 2, 6};
static int bad;

static void
want(const char *what, long got, long right)
{
	if (got != right) {
		printf("%s: %ld, not %ld\n", what, got, right);
		bad++;
	}
}

/* never returns: back to whoever set ENV, with what it was told */
NORET static void
fail(long a, long b)
{
	seen = a * 1000 + b;
	longjmp(env, 1);
}

/* the same with a frame of its own, through a pointer, and with more arguments than registers */
NORET static void
fail_far(int a, int b, int c, int d, int e, int f, int g, int h, int i, int j)
{
	volatile int t[40];

	t[a & 31] = i;
	fail(a + b + c + d + e + f + g + h + t[a & 31], j);
}

static NORET void (*volatile const failp)(long, long) = fail;

/* SAID lives on the way to the call alone */
NI static int
checked(int i, int said)
{
	if ((unsigned)i > 7)
		fail(i, said * 3);
	return table[i] + 1;
}

/* seven values held over checks that end in a call each */
NI static long
many(int a, int b, int c, int d, int e, int f)
{
	long s = 0;
	int k;

	for (k = 0; k < 8; k++) {
		if (a > 100)
			fail(a, k);
		s += (long)a * b + table[k];
		if (b < -5)
			fail_far(1, 2, 3, 4, 5, 6, 7, 8, 9, k);
		s ^= (long)c * d;
		if (e == 77)
			failp(e, f);
		s += checked(k, e) - f;
		a++, b -= 2, c ^= k, d += e;
	}
	return s + a + b + c + d + e + f;
}

/* a value of a noreturn call's own expression, and code after one that nobody reaches */
NI static int
picks(int n)
{
	int r = n > 3 ? n : (fail(n, 7), 9);

	if (n == 5) {
		fail(5, 5);
		r = 1 / (n - 5);
	}
	return r + n;
}

/* sets its own jump beside the check: what it held before is there when the check comes back */
NI static long
guarded(int a, int b)
{
	long x = a * 5L, y = b * 7L;
	int r = setjmp(env);

	if (r != 0)
		return x + y + seen;
	if (a > b)
		fail(a, b);
	return x - y;
}

/* a loop that only a call that never returns leaves */
NORET static void
spin(int n)
{
	for (;;) {
		seen += n;
		if (--n < 0)
			longjmp(inner, 2);
	}
}

int
main(void)
{
	want("in range", checked(5, 1), 10);
	want("many", many(1, 40, 3, 4, 5, 6), 1125);
	if (setjmp(env) == 0) {
		checked(8, 4);
		want("past the check", 1, 0);
	}
	want("the check's own value", seen, 8012);
	if (setjmp(env) == 0)
		many(96, 40, 3, 4, 5, 6);
	want("the first check of many", seen, 101005);
	if (setjmp(env) == 0)
		many(1, 0, 3, 4, 5, 6);
	want("ten arguments", seen, 45003);
	if (setjmp(env) == 0)
		many(1, 40, 3, 4, 77, 6);
	want("through a pointer", seen, 77006);
	want("picks", picks(6), 12);
	if (setjmp(env) == 0)
		picks(2);
	want("in an expression", seen, 2007);
	if (setjmp(env) == 0)
		picks(5);
	want("before a division by zero", seen, 5005);
	want("guarded, not taken", guarded(2, 3), 10 - 21);
	want("guarded, taken", guarded(9, 3), 45 + 21 + 9003);
	seen = 0;
	if (setjmp(inner) == 0)
		spin(10);
	want("a loop without an end", seen, 55);
	puts(bad ? "noreturn bad" : "noreturn ok");
	/* exit never returns either */
	if (seen == 55)
		exit(bad != 0);
	return 3;
}
