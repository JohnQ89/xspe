/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Conditions kept as 0 or 1: a branch that would only build the value and test it again goes to where the test
   goes (opt.lisp's opt-pass-thread). thread.cmake compares -O0, -O2 and the host's compiler, and reads the
   listing of joined() and both(), which keep no 0 or 1. */
#include <stdio.h>

static int hits;
static void hit(void) { hits++; }

static void joined(int a, int b, int c)
{
	int r;
	if (a) { r = (b < c); } else { r = 0; }
	if (r) hit();
}

static void both(int a, int b, int c, int d)
{
	_Bool r = a && b;
	if (!r) { r = c == d; }
	if (r) hit();
}

/* the value is read after its test: it must still be built */
static int kept(int a, int b, int c)
{
	int r;
	if (a) { r = (b < c); } else { r = 0; }
	if (r) hit();
	return r * 10 + 3;
}

/* a test whose other path writes a second register that is read later */
static int other(int a, int b)
{
	int r, s = 7;
	if (a) { r = 1; s = b; } else { r = 0; }
	if (r) s += 100;
	return s;
}

static inline int ranked(unsigned x, unsigned y)
{
	if (x > 5) return 0;
	if (y == 2) return 1;
	return x < y;
}

/* loops entered with a known counter, and a flag cleared inside one */
static int looped(int n)
{
	int i, more = 1, sum = 0;
	for (i = 0; more; i++) {
		if (i >= n) more = 0;
		else sum += i;
		if (!more) sum += 1000;
	}
	return sum;
}

int main(void)
{
	int a, b, c, d, k;
	for (a = 0; a < 3; a++)
		for (b = 0; b < 3; b++)
			for (c = 0; c < 3; c++)
				for (d = 0; d < 3; d++) {
					joined(a, b, c);
					both(a, b, c, d);
					k = kept(a, b, c); /* it counts a hit: apart, for a call's arguments have no order */
					printf("%d %d %d %d: %d %d %d", a, b, c, d, hits, k, other(a, b));
					if (ranked((unsigned)a * 3u, (unsigned)b)) hit();
					printf(" %d\n", hits);
				}
	for (a = 0; a < 5; a++)
		printf("loop %d\n", looped(a));
	return 0;
}
