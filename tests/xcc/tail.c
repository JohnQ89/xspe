/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Calls with nothing after them but the function's end (tail.cmake; tools/xcc/src/opttail.lisp). round_trip calls back
 * and back ends in a call of round_trip: where that is a jump, no frame of back is left, but one of round_trip's each
 * time round, so DEPTH of them must still end well. The others hold what a jump has to get right, or must not be:
 * arguments that change places, a narrow and a wide result, two last calls, a function without a result, kept
 * registers, more arguments than registers, a frame whose address the callee has, a struct by value, a call through a
 * pointer, a setjmp. */
#include <setjmp.h>
#include <stdint.h>
#include <stdio.h>

#define NOINLINE __attribute__((noinline))

static uint64_t back(uint64_t n, uint64_t sum);

NOINLINE uint64_t
round_trip(uint64_t n, uint64_t sum)
{
	uint64_t r;

	if (n == 0)
		return sum;
	r = back(n - 1, sum + n);
	return r ^ (n & 1);
}

NOINLINE static uint64_t
back(uint64_t n, uint64_t sum)
{
	return round_trip(n, sum * 3);
}

/* what round_trip gives, without a call */
static uint64_t
by_loop(uint64_t n, uint64_t sum)
{
	uint64_t odd = 0;

	for (; n != 0; n--) {
		sum = (sum + n) * 3;
		odd ^= n & 1;
	}
	return sum ^ odd;
}

NOINLINE uint64_t mix(uint64_t a, uint64_t b, uint64_t c, uint64_t d) { return a * 1000 + b * 100 + c * 10 + d; }

/* each argument goes where another came from */
NOINLINE uint64_t turned(uint64_t a, uint64_t b, uint64_t c, uint64_t d) { return mix(d, a, b, c); }

/* two last calls and a load, as a bus with two sides reads */
static uint64_t cells[4] = { 11, 22, 33, 44 };
NOINLINE uint64_t
either(uint64_t a, uint64_t b)
{
	if (a & 1)
		return mix(b, a, 0, 1);
	if (a & 0x80)
		return turned(b, 3, a, 2);
	return cells[a & 3];
}

NOINLINE uint8_t low(uint64_t x) { return (uint8_t)x; }
NOINLINE int8_t signed_low(uint64_t x) { return (int8_t)x; }
NOINLINE int64_t widened(uint64_t x) { return signed_low(x); }
NOINLINE uint8_t narrowed(uint64_t x) { return low(x + 1); }
NOINLINE uint8_t cut(uint64_t x) { return (uint8_t)mix(x, 1, 2, 3); }

/* objects that calls keep, given back before the last call */
NOINLINE uint64_t
kept(uint64_t n)
{
	uint64_t a = n, b = n + 1, c = n + 2;

	for (uint64_t i = 0; i < n; i++) {
		a += low(b);
		b += low(c);
		c += low(a);
	}
	return mix(a, b, c, n);
}

NOINLINE uint64_t
ten(uint64_t a, uint64_t b, uint64_t c, uint64_t d, uint64_t e, uint64_t f, uint64_t g, uint64_t h, uint64_t i,
    uint64_t j)
{
	return a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8 + i * 9 + j * 10;
}

NOINLINE uint64_t to_ten(uint64_t a) { return ten(a, 1, 2, 3, 4, 5, 6, 7, 8, a + 9); }

NOINLINE uint64_t
sum_of(const uint64_t *p, int n)
{
	uint64_t r = 0;

	while (n-- > 0)
		r = r * 7 + p[n];
	return r;
}

/* the callee reads this frame */
NOINLINE uint64_t
of_mine(uint64_t x)
{
	uint64_t v[6] = { x, x + 1, x * 2, x ^ 5, 9, x >> 1 };

	return sum_of(v, 6);
}

/* a result of 32 bits that two paths make: the callee's comes extended, the other call's is cut */
NOINLINE uint32_t word_of(uint64_t x) { return (uint32_t)(x * 0x100000005u); }
NOINLINE uint32_t joined(uint64_t x) { return (uint32_t)(x & 1 ? word_of(x) : mix(x << 30, 1, 2, 3)); }

/* frames of two sizes, each with a call, so that each takes its return address at another place */
NOINLINE uint64_t little(uint64_t x) { return low(x) + 1u; }
NOINLINE uint64_t
large(uint64_t x)
{
	uint64_t v[9] = { x, 1, x + 2, 3, x ^ 4, 5, x * 6, 7, x };

	return sum_of(v, 9) + low(x);
}
/* no frame, and callees that disagree on the place; a callee such a function is; a frame before each of them */
NOINLINE uint64_t two_ways(uint64_t x, uint64_t y) { return x & 1 ? little(y) : large(y); }
NOINLINE uint64_t to_two_ways(uint64_t x) { return two_ways(x, x + 5); }
NOINLINE uint64_t frame_to_large(uint64_t x) { return large(low(x) + x); }
NOINLINE uint64_t frame_to_two_ways(uint64_t x) { return two_ways(low(x + 1), x); }
/* a cycle of tails alone */
static uint64_t odd(uint64_t n);
NOINLINE uint64_t even(uint64_t n) { return n == 0 ? 1 : odd(n - 1); }
NOINLINE static uint64_t odd(uint64_t n) { return n == 0 ? 0 : even(n - 1); }

static uint64_t told;
NOINLINE void tell(uint64_t x) { told = told * 3 + x; }
NOINLINE void
tell_twice(uint64_t x)
{
	tell(x);
	tell(x + 1);
}

struct wide {
	uint64_t w[4];
};

NOINLINE struct wide
make(uint64_t x)
{
	struct wide r = { { x, x + 1, x + 2, x + 3 } };

	return r;
}

NOINLINE struct wide pass_on(uint64_t x) { return make(x * 2); }
NOINLINE uint64_t take(struct wide v, uint64_t k) { return v.w[k & 3]; }
NOINLINE uint64_t give(uint64_t x) { return take(make(x), x); }

uint64_t (*volatile through)(uint64_t, uint64_t, uint64_t, uint64_t) = mix;
NOINLINE uint64_t by_pointer(uint64_t a, uint64_t b) { return through(b, a, b, a); }

static jmp_buf jb;
NOINLINE int out(int v) { longjmp(jb, v); }
NOINLINE int over(int v) { return v > 0 ? out(v) : low(v); }

int
main(void)
{
	static const uint64_t x[5] = { 0, 7, 0x80, 0xffffffff, 0x123456789abcdef0 };
	struct wide w;

	printf("%llx %s\n", (unsigned long long)round_trip(5, 1),
	    round_trip(DEPTH, 1) == by_loop(DEPTH, 1) ? "deep" : "wrong");
	for (int i = 0; i < 5; i++) {
		w = pass_on(x[i]);
		printf("%llu %lld %u %u %llu %llu %llu %llu %llu %llu %llu\n", (unsigned long long)turned(x[i], 1, 2, 3),
		    (long long)widened(x[i]), narrowed(x[i]), cut(x[i]), (unsigned long long)kept(x[i] & 63),
		    (unsigned long long)to_ten(x[i]), (unsigned long long)of_mine(x[i]), (unsigned long long)w.w[3],
		    (unsigned long long)give(x[i]), (unsigned long long)by_pointer(x[i], 4), (unsigned long long)low(x[i]));
	}
	for (uint64_t i = 0; i < 300; i += 43) {
		tell_twice(either(i, i * 7));
		printf("%u %u %llu %llu %llu %llu %llu %llu\n", joined(i), joined(i * 0x10001),
		    (unsigned long long)either(i, 5), (unsigned long long)told,
		    (unsigned long long)to_two_ways(i), (unsigned long long)frame_to_large(i),
		    (unsigned long long)frame_to_two_ways(i), (unsigned long long)even(i * 1000));
	}
	switch (setjmp(jb)) {
	case 0:
		printf("over %d\n", over(-3));
		over(6);
		return 1;
	case 6:
		printf("jumped\n");
	}
	return 0;
}
