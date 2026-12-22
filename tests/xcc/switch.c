/* SPDX-License-Identifier: GPL-3.0-or-later */
/* A switch's tree of compares: every range end, both signednesses, 64 bits, and case labels below nested
   statements. switch.cmake compares -O0, -O2 and the host's compiler, and counts the compares of runs(). */
#include <stdio.h>

/* neighbouring cases with one label are one range: runs.lst holds no compare for each value */
static int runs(int x)
{
	switch (x) {
	case 0: case 1: case 2: case 3: case 4: case 5: case 6: case 7:
	case 8: case 9: case 10: case 11: case 12: case 13: case 14: case 15:
		return 1;
	case 16: case 17: case 18: case 19: case 20: case 21: case 22: case 23:
	case 24: case 25: case 26: case 27: case 28: case 29: case 30: case 31:
		return 2;
	default:
		return 3;
	}
}

static int sparse(int x)
{
	int r = 0;
	switch (x) {
	case -2147483647 - 1: return 1;
	case -100000: return 2;
	case -7: case -6: case -5: return 3;
	case -1: r = 4; /* falls through */
	case 0: return r + 5;
	default: return 99;
	case 1: return 6;
	case 3: return 7;
	case 9: return 8;
	case 27: return 9;
	case 81: case 82: return 10;
	case 243: return 11;
	case 100000: return 12;
	case 2147483646: case 2147483647: return 13;
	}
}

static int unsigned32(unsigned x)
{
	switch (x) {
	case 0: return 1;
	case 1: case 2: return 2;
	case 0x7FFFFFFF: case 0x80000000u: return 3;
	case -16: return 4;            /* converted to 0xFFFFFFF0 */
	case -2: case -1: return 5;    /* the top of the type */
	case 1000: return 6;
	case 2000: return 7;
	default: return 8;
	}
}

static int wide_signed(long long x)
{
	switch (x) {
	case -9223372036854775807LL - 1: return 1;
	case -4294967296LL: return 2;
	case -1: case 0: return 3;
	case 4294967295LL: case 4294967296LL: return 4;
	case 9223372036854775807LL: return 5;
	case 5: return 6;
	default: return 7;
	}
}

static int wide_unsigned(unsigned long long x)
{
	switch (x) {
	case 0: return 1;
	case 0x100000000ULL: return 2;
	case 0x7FFFFFFFFFFFFFFFULL: case 0x8000000000000000ULL: return 3;
	case 0xFFFFFFFFFFFFFFFEULL: case 0xFFFFFFFFFFFFFFFFULL: return 4;
	case 3: case 5: case 7: return 5;
	default: return 6;
	}
}

static int narrow(signed char c)
{
	switch (c) {
	case -128: return 1;
	case -1: return 2;
	case 'a': case 'b': case 'c': return 3;
	case 127: return 4;
	case 256: return 5;   /* never: the switch is on an int */
	}
	return 6;
}

static int duff(int n)
{
	int sum = 0, i = (n + 3) / 4;
	switch (n % 4) {
	case 0: do { sum += 1000;
	case 3:      sum += 100;
	case 2:      sum += 10;
	case 1:      sum += 1;
		} while (--i > 0);
	}
	return sum;
}

static int nested(int a, int b)
{
	int r = 0;
	switch (a) {
	case 1:
		switch (b) {
		case 1: r = 11; break;
		case 2: r = 12; break;
		default: r = 19;
		}
		r += 100;
		break;
	case 2:
		if (b) {
	case 3:
			r = 23;
		} else {
	case 4:
			r = 24;
		}
		break;
	case 5:
		for (r = 0; r < 3; r++) {
	case 6:
			if (b > 2) break;
		}
		break;
	}
	switch (b)
		case 7: r += 7;
	switch (a) { }
	return r;
}

int main(void)
{
	static const long long at[] = {
		-9223372036854775807LL - 1, -4294967296LL, -2147483647 - 1, -100000, -128, -16, -7, -5, -2, -1, 0, 1, 2,
		3, 5, 7, 9, 15, 16, 27, 31, 32, 81, 82, 97, 99, 127, 243, 256, 1000, 2000, 100000, 2147483646,
		2147483647, 2147483648LL, 4294967280LL, 4294967295LL, 4294967296LL, 9223372036854775807LL
	};
	unsigned h = 0;
	unsigned i;
	int d, a, b;
	for (i = 0; i < sizeof(at) / sizeof(at[0]); i++)
		for (d = -1; d <= 1; d++) {
			unsigned long long u = (unsigned long long)at[i] + (unsigned long long)(long long)d;
			long long s = (long long)u;
			h = h * 31 + (unsigned)runs((int)s);
			h = h * 31 + (unsigned)sparse((int)s);
			h = h * 31 + (unsigned)unsigned32((unsigned)u);
			h = h * 31 + (unsigned)wide_signed(s);
			h = h * 31 + (unsigned)wide_unsigned(u);
			h = h * 31 + (unsigned)narrow((signed char)s);
			printf("%lld %d %d %d %d %d %d\n", s, runs((int)s), sparse((int)s), unsigned32((unsigned)u),
			       wide_signed(s), wide_unsigned(u), narrow((signed char)s));
		}
	for (a = 0; a <= 7; a++)
		for (b = 0; b <= 7; b++)
			printf("n %d %d %d\n", a, b, nested(a, b));
	for (a = 1; a <= 12; a++)
		printf("d %d %d\n", a, duff(a));
	printf("switch %u\n", h);
	return 0;
}
