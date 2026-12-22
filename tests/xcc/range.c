/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Branches that a value's range decides (opt.lisp's opt-pass-ranges). The check below is ctil's index check,
   with a count in place of the trap, so that a check removed wrongly changes what is printed. range.cmake
   compares -O0, -O2 and the host's compiler, and reads the listing of proved() and masked(), whose checks all
   go. */
#include <stdio.h>
#include <setjmp.h>

static unsigned bad;
#ifdef LISTING
__attribute__((noinline)) void miss(void);
#else
static void miss(void) { bad++; }
#endif

static inline long idx(long i, unsigned long n)
{
	if (!(i >= 0 && (unsigned long)i < n)) { miss(); return 0; }
	return i;
}

static inline unsigned fit(unsigned long v, unsigned bits)
{
	if (!(v >> bits == 0)) { miss(); return 0; }
	return (unsigned)v;
}

/* a sum and a difference, checked for what they lose: ctil's u64 arithmetic */
static inline unsigned long sum(unsigned long x, unsigned long y)
{
	unsigned long r = x + y;
	if (r < x) { miss(); return 0; }
	return r;
}

static inline unsigned long less(unsigned long x, unsigned long y)
{
	unsigned long r = x - y;
	if (r > x) { miss(); return 0; }
	return r;
}

static unsigned char a[512], b[512];
static unsigned t[32], u[256];

void proved(void)
{
	unsigned short n = 512, p = 0;
	for (; p < n; p = (unsigned short)fit((unsigned long)p + 1, 10)) {
		a[idx(p, 512)] = 0;
		b[idx(p, 512)] = 1;
	}
}

unsigned masked(unsigned x)
{
	return t[idx(x & 31, 32)] + u[idx((unsigned char)x, 256)] + t[idx(x >> 27, 32)] + u[idx(x % 256, 256)];
}

/* i + 1 is not below i where i has a bound, nor i - 1 above it where i is not 0 */
unsigned long carried(void)
{
	unsigned long i, s = 0;
	for (i = 0; i < 128; i = sum(i, 1))
		s += t[i & 31];
	for (i = 128; i > 0 && i < 200; i = less(i, 1))
		s += u[i & 255];
	return s;
}

/* here it may be: no bound, or one that the sum passes */
static unsigned long carries(unsigned long from, unsigned long step)
{
	unsigned long i = from, n = 0;
	while (n < 6) {
		i = sum(i, step);
		i = less(i, 2 * (n & 1));
		n = sum(n, 1);
	}
	return i;
}

static unsigned narrow_sum(unsigned x)
{
	unsigned r = x + 1;
	if (r < x) { miss(); return 0; }
	return r;
}

/* each of these has indices outside the bound */
static void past_the_end(void)
{
	int i;
	for (i = 0; i <= 512; i++)
		a[idx(i, 512)] = 2;
}

static void from_below(int from)
{
	int i;
	for (i = from; i < 40; i++)
		t[idx(i, 32)] += 1;
}

static unsigned wide_mask(unsigned x)
{
	return t[idx(x & 63, 32)] + u[idx(x & 511, 256)] + t[idx((unsigned short)x, 32)];
}

static void unbounded(unsigned step)
{
	unsigned i, k = 0;
	for (i = 0; i < 40; i++) {
		a[idx(k, 512)] = 3;
		k += step;
	}
}

static void wraps(void)
{
	unsigned short p = 65530;
	int i;
	for (i = 0; i < 12; i++, p++)
		a[idx(p, 8)] += 1;
}

static void nested(int n)
{
	int i, j, k = 0;
	for (i = 0; i < 16; i++)
		for (j = 0; j < n; j++, k++) {
			a[idx(i * 32 + j, 512)] = 4;
			b[idx(k, 512)] = 5;
		}
}

static void either(unsigned x)
{
	unsigned i = x < 10 ? x : 100;
	t[idx(i, 32)] += 1;
	if (x > 3 && x < 9)
		t[idx(x, 8)] += 1;
	if (x >= 30 || x == 7)
		t[idx(x, 8)] += 1;
	if (x != 0)
		t[idx(x - 1, 8)] += 1;
}

static void stepped(void (*f)(unsigned *))
{
	unsigned i = 0;
	while (i < 8) {
		t[idx(i, 8)] += 1;
		f(&i);
	}
}
static void by_three(unsigned *i) { *i += 3; }

static jmp_buf again;
static int jumped(void)
{
	volatile int i = 0;
	int k = 4;
	if (setjmp(again))
		k = 40;
	a[idx(k, 8)] = 6;
	if (i++ == 0)
		longjmp(again, 1);
	return k;
}

int main(void)
{
	unsigned x, sum = 0;
	int i;
	proved();
	printf("proved %u %u %u\n", bad, a[511], b[511]);
	printf("carried %lu %u\n", carried(), bad);
	printf("carries %lu", carries(~0ul - 2, 1));
	printf(" %u\n", bad);
	printf("carries %lu", carries(1, 0));
	printf(" %u\n", bad);
	printf("carries %lu", carries(~0ul - 9, ~0ul >> 1));
	printf(" %u\n", bad);
	printf("narrow %u", narrow_sum(7));
	printf(" %u", narrow_sum(~0u));
	printf(" %u\n", bad);
	past_the_end();
	printf("past %u\n", bad);
	from_below(-3);
	printf("below %u\n", bad);
	for (x = 0; x < 70000; x += 997)
		sum += wide_mask(x) + masked(x * 70001u);
	printf("mask %u %u\n", bad, sum);
	unbounded(100);
	printf("step %u\n", bad);
	wraps();
	printf("wraps %u %u %u\n", bad, a[0], a[7]);
	nested(40);
	printf("nested %u\n", bad);
	for (x = 0; x < 34; x++)
		either(x);
	printf("either %u\n", bad);
	stepped(by_three);
	printf("stepped %u\n", bad);
	i = jumped();
	printf("jumped %d %u\n", i, bad);
	for (i = 0, x = 0; i < 32; i++)
		x = x * 31 + t[i];
	printf("t %u\n", x);
	return 0;
}
