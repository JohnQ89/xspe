/* SPDX-License-Identifier: GPL-3.0-or-later */
/* What a call of the bitcode is on the host (src/rec/aot.lisp, "the calls' native frames"): the host's call and
 * return where a function returns to the address it was called with, and the way back by the table of blocks where
 * the native frames were dropped: recursion past the native stack's limit, a longjmp to an earlier run of the same
 * function or to a caller far below. Each answer is what C says; the program ends 0. */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NI __attribute__((noinline))

static int bad;

static void
want(const char *what, long got, long expected)
{
	if (got != expected) {
		printf("%s: %ld, not %ld\n", what, got, expected);
		bad = 1;
	}
}

/* where the stack is: the same before and after whatever comes back to one function */
static NI unsigned long
place(void)
{
	volatile char here = 0;

	return (unsigned long)&here;
}

/* a leaf without a frame, a leaf with one, a function that calls */
static NI int leaf(int a, int b) { return a * 3 + b; }

static NI int
leaf_frame(int a, int b)
{
	volatile int t[4];

	t[0] = a;
	t[a & 3] = b;
	return t[0] + t[a & 3];
}

static NI int calls(int a, int b) { return leaf(a, b) + leaf_frame(b, a) * 2; }

/* the native stack's limit is some thousands of calls */
static NI long
deep(long n)
{
	volatile long keep = n;
	long r;

	if (n == 0)
		return 0;
	r = deep(n - 1);
	return r + (keep == n);
}

static NI int odd(int n);
static NI int even(int n) { return n == 0 ? 1 : odd(n - 1); }
static NI int odd(int n) { return n == 0 ? 0 : even(n - 1); }

static NI int
ackermann(int m, int n)
{
	return m == 0 ? n + 1 : n == 0 ? ackermann(m - 1, 1) : ackermann(m - 1, ackermann(m, n - 1));
}

/* a longjmp from N calls below, to a function that then returns and is called again */
static jmp_buf env;

static NI void
throw_from(int n)
{
	if (n == 0)
		longjmp(env, 7);
	throw_from(n - 1);
	bad = 1;
}

static NI int
catch_at(int n)
{
	volatile unsigned long at = place();
	int r = setjmp(env);

	if (r != 0) {
		want("the stack after a longjmp", place() == at, 1);
		return r + leaf(n, 1);
	}
	throw_from(n);
	return -1;
}

/* a longjmp to an earlier run of the function it leaves: the run's own return address, not the last one's */
static jmp_buf runs[8];

static NI int
nest(int d)
{
	int r;

	if (setjmp(runs[d]) != 0)
		return 100 + d;
	if (d == 7)
		longjmp(runs[3], 1);
	r = nest(d + 1);
	return r * 2 + d;
}

/* one to the run it is in, in a function that calls nothing */
static NI int
again(int n)
{
	jmp_buf here;
	volatile int turns = 0;

	if (setjmp(here) < 3) {
		turns++;
		longjmp(here, turns);
	}
	return turns + n;
}

/* a frame whose size no 16-bit offset holds */
static NI int
big_frame(int n)
{
	volatile char room[70000];

	room[n * 5000] = (char)n;
	room[69999] = 1;
	if (n == 0)
		return room[69999];
	return big_frame(n - 1) + room[n * 5000];
}

static NI int
big_catch(int n)
{
	volatile char room[70000];
	int r;

	room[n] = 3;
	r = setjmp(env);
	if (r != 0)
		return r * 10 + room[n];
	throw_from(n);
	return -1;
}

/* through a pointer: a leaf, one that calls, one past the limit, one that jumps out */
typedef int (*fn)(int, int);
static NI int deep_fn(int a, int b) { return (int)deep(a) + b; }
static NI int catch_fn(int a, int b) { return catch_at(a) + b; }

/* a frame's own words after F has come back to it, whatever way */
static NI int
held(fn f, int a)
{
	volatile int t[24];
	unsigned long at = place();
	int k, r;

	for (k = 0; k < 24; k++)
		t[k] = a * 100 + k;
	r = f(a, 3);
	for (k = 0; k < 24; k++)
		want("a word of the frame", t[k], a * 100 + k);
	want("the stack after a pointer's call", place() == at, 1);
	return r;
}

static NI int
through(const fn *f, int n)
{
	int k, s = 0;

	for (k = 0; k < n; k++)
		s = s * 3 + f[k % 5](k, s & 15);
	return s;
}

static int
plain(int k, int s)
{
	int x = s & 15;

	switch (k % 5) {
	case 0: return k * 3 + x;
	case 1: return (k & 3) == 0 ? 2 * x : k + x;
	case 2: return k * 3 + x + ((x & 3) == 0 ? 2 * k : x + k) * 2;
	case 3: return k + x;
	default: return 7 + k * 3 + 1 + x;
	}
}

static int
by_value(const void *a, const void *b)
{
	return leaf(*(const int *)a, 0) - leaf(*(const int *)b, 0);
}

int
main(void)
{
	static const fn table[5] = {leaf, leaf_frame, calls, deep_fn, catch_fn};
	unsigned long at = place();
	int k, s, v[200];

	want("calls", calls(5, 9), 24 + 28);
	want("deep", deep(100000), 100000);
	want("deep again", deep(5000), 5000);
	want("even", even(50001), 0);
	want("ackermann", ackermann(2, 400), 803);
	for (k = 0; k < 9; k++)
		want("catch_at", catch_at(k * 900), 7 + k * 2700 + 1);
	want("nest", nest(0), ((103 * 2 + 2) * 2 + 1) * 2);
	want("again", again(5), 8);
	want("big_frame", big_frame(13), 1 + 13 * 14 / 2);
	want("big_catch", big_catch(2000), 73);
	for (k = 0, s = 0; k < 300; k++)
		s = s * 3 + plain(k, s);
	want("through", through(table, 300), s);
	want("held leaf", held(leaf, 20), 63);
	want("held calls", held(calls, 5), 18 + 16);
	want("held past the limit", held(deep_fn, 20000), 20003);
	want("held over a longjmp", held(catch_fn, 6000), 7 + 18000 + 1 + 3);
	for (k = 0; k < 200; k++)
		v[k] = k * 7919 % 211;
	qsort(v, 200, sizeof v[0], by_value);
	for (k = 1; k < 200; k++)
		want("qsort", v[k - 1] <= v[k], 1);
	/* jumps out of a loop leave nothing behind on the native stack */
	for (k = 0, s = 0; k < 200000; k++)
		s += catch_at(k & 3);
	want("many", s, 200000L * 8 + 50000L * 18);
	want("the stack at the end", place() == at, 1);
	puts(bad ? "callframe: wrong" : "callframe ok");
	return bad;
}
