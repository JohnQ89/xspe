/* SPDX-License-Identifier: GPL-3.0-or-later */
/* What cbcaot (tools/cbcaot, src/rec/aot.lisp) spends on a function's native code, one kind of cost a function:
 * native_cost.cmake counts it in the disassembly, and main checks every answer, the edge values too (a constant
 * that sign-extends). */
#include <stdint.h>
#include <stdio.h>

#define NOINLINE __attribute__((noinline))

/* the function at the start of the code has no symbol of its own in the object */
NOINLINE int first(void) { return 1; }

/* a constant several blocks read is known in each: every reader takes it as an immediate, and no register holds it */
NOINLINE uint64_t
const_far(const uint64_t *p, int64_t n)
{
	uint64_t s = 0, k = 0x12345;
	for (int64_t i = 0; i < n; i++) {
		if (p[i] & 2)
			s += p[i] & k;
		else if (p[i] == k)
			s ^= k;
		else
			s -= p[i] ^ k;
	}
	return s;
}
/* or the same one from every way there */
NOINLINE int
const_meet(uint64_t a, uint64_t b)
{
	uint64_t k = a & 1 ? 0x34567 : 0x34567;
	if (a > k)
		return 2;
	if (b > k)
		return 3;
	return (int)((a + b) ^ k);
}
/* so is one stored */
NOINLINE void
const_store(uint64_t *p, uint32_t *q, int64_t n)
{
	for (int64_t i = 0; i < n; i++) {
		if (q[i] > 9)
			p[i] = 0x23456;
		else
			q[i] = 0x23456;
	}
}
/* the constant first (k < x, k - x), a negative one, one of 32 bits with its top bit set, a shift's count */
NOINLINE int64_t
const_edge(int64_t x, uint32_t y, int n)
{
	int64_t r = 0;
	while (n-- > 0) {
		if (x > -77777)
			r += -77777 - x;
		if (y > 0x89ABCDEFu)
			r ^= y & 0x89ABCDEFu;
		if (77777 > (uint64_t)x)
			r += (int64_t)((uint64_t)x << 13) >> 7;
		x -= 0x7FFFFFFF;
		y += 0x89ABCDEFu;
	}
	return r;
}
/* a division and a remainder write the register that held a constant: it is not known past them */
static uint64_t seen;
NOINLINE uint64_t note(uint64_t x) { seen = seen * 31 + x; return x; }
NOINLINE uint32_t
const_past_div(uint32_t a, uint32_t b, int way)
{
	uint32_t l = 104;
	note(l);
	if (way == 1) {
		l = a / b;
		note(1);
		if (l < 64)
			note(2);
	} else if (way == 2) {
		l = a % b;
		note(3);
		if (l < 64)
			note(4);
	} else if (way == 3) {
		l = (uint32_t)((int32_t)a / (int32_t)b);
		note(5);
		if (l < 64)
			note(6);
	}
	note(l);
	return l;
}

static int bad;

static void
eq(const char *what, int64_t got, int64_t want)
{
	if (got != want) {
		printf("%s: %lld, not %lld\n", what, (long long)got, (long long)want);
		bad = 1;
	}
}

int
main(void)
{
	eq("first", first(), 1);
	{
		static const uint64_t in[5] = { 0x12345, 0x12344, 0x12346, 7, 0xFFFFFFFFFFFFFFFEull };
		uint64_t out[4] = { 1, 2, 3, 4 };
		uint32_t q[4] = { 9, 10, 0, 0xFFFFFFFFu };
		uint64_t want = 0;
		for (int i = 0; i < 5; i++)   /* one block a value: the constant comes from memory */
			want = in[i] & 2 ? want + (in[i] & in[0]) : in[i] == in[0] ? want ^ in[0] : want - (in[i] ^ in[0]);
		eq("far", (int64_t)const_far(in, 5), (int64_t)want);
		const_store(out, q, 4);
		eq("stored 0", (int64_t)out[0], 1);
		eq("stored 1", (int64_t)out[1], 0x23456);
		eq("stored 2", q[2], 0x23456);
		eq("stored 3", (int64_t)out[3], 0x23456);
		eq("kept", q[3], 0xFFFFFFFFll);
		eq("meet 15", const_meet(0x34566, 2), 15);
		eq("meet 2", const_meet(0x34568, 0), 2);
		eq("meet 3", const_meet(1, 0x34568), 3);
		eq("meet 0", const_meet(1, 0x34566), 0);
		eq("no division", const_past_div(1000, 77, 0), 104);
		eq("quotient", const_past_div(1000, 77, 1), 12);
		eq("quotient past 64", const_past_div(9999, 13, 1), 769);
		eq("signed quotient", const_past_div(1000, 77, 3), 12);
		eq("signed quotient past 64", const_past_div(9999, 13, 3), 769);
		eq("remainder", const_past_div(9999, 13, 2), 2);
		eq("remainder past 64", const_past_div(1000, 77, 2), 76);
		eq("branches taken", (int64_t)seen, 2075261953900141628ll);
		eq("edge", const_edge(5, 0x89ABCDF0u, 3), -11118908);
	}
	if (!bad)
		printf("native_cost ok\n");
	return bad;
}
