/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Loops with their test at the top and a goto back to it, as ctil's C has them (goto_loop.cmake): opt-pass-loop-tests writes
 * the test again at the bottom. main() prints what every loop gives, for no turn, one, and many. */
#include <stdio.h>

#define NI __attribute__((noinline))

static unsigned t[64];
static int calls;
NI static int odd(unsigned x) { calls++; return x & 1; }

/* a body with a branch and a call */
NI unsigned walk(unsigned n)
{
	unsigned i = 0, s = 0;
top:
	if (!(i < n)) goto out;
	if (odd(i)) s += t[i & 63]; else s ^= i * 3;
	i++;
	goto top;
out:
	return s + i;
}

/* the test reads memory that the body writes */
NI unsigned until_zero(unsigned *p)
{
	unsigned s = 0;
top:
	if (!(*p != 0)) goto out;
	*p -= 1;
	s = s * 5 + *p;
	if (s & 4) s ^= 0x55;
	goto top;
out:
	return s;
}

/* two ways back to the test, and a way out from the middle */
NI unsigned two_ways(unsigned n, unsigned stop)
{
	unsigned i = 0, s = 1;
top:
	if (!(i < n)) goto out;
	i++;
	if (i % 3 == 0) goto top;
	s = s * 7 + i;
	if (s == stop) goto found;
	goto top;
out:
	return s;
found:
	return ~s;
}

/* one loop in the other */
NI unsigned nested(unsigned n, unsigned m)
{
	unsigned i = 0, j, s = 0;
outer:
	if (!(i < n)) goto out;
	j = i;
inner:
	if (!(j < m)) goto done;
	s += t[(i ^ j) & 63] + (odd(j) ? 1 : 2);
	j++;
	goto inner;
done:
	i++;
	goto outer;
out:
	return s;
}

/* two conditions: the second is no part of the test at the top */
NI unsigned both(unsigned n, unsigned lim)
{
	unsigned i = 0, s = 0;
top:
	if (!(i < n)) goto out;
	if (!(s < lim)) goto out;
	s += t[i & 63] & 15;
	i++;
	goto top;
out:
	return s * 100 + i;
}

/* the way that goes on is the branch's own, and a loop with no test at all at its top */
NI unsigned turned(unsigned n)
{
	unsigned i = 0, s = 0;
top:
	if (i < n) goto body;
	return s;
body:
	s += i * i;
	i++;
	if (odd(s)) s++;
	goto top;
}

NI unsigned no_test(unsigned x)
{
	unsigned s = 0;
top:
	s += x & 7;
	calls++;
	x >>= 1;
	if (x == 0) goto out;
	odd(x);
	goto top;
out:
	return s;
}

int main(void)
{
	unsigned i, v;

	for (i = 0; i < 64; i++)
		t[i] = i * 2654435761u >> 20;
	for (i = 0; i < 5; i++)
		printf("walk %u\n", walk(i * i * i));
	for (i = 0; i < 4; i++) {
		v = i * 9;
		printf("until_zero %u", until_zero(&v));
		printf(" %u\n", v);
	}
	printf("two_ways %u %u %u %u\n", two_ways(0, 5), two_ways(1, 8), two_ways(50, 9), two_ways(50, two_ways(20, 0)));
	printf("nested %u %u %u\n", nested(0, 3), nested(3, 0), nested(17, 23));
	printf("both %u %u %u\n", both(0, 5), both(40, 30), both(9, 100000));
	printf("turned %u %u\n", turned(0), turned(33));
	printf("no_test %u %u\n", no_test(0), no_test(0x12345678));
	printf("calls %d\n", calls);
	return 0;
}
