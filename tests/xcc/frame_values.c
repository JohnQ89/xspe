/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Objects of the frame whose address stays in the function (frame_values.cmake): their words are values, as a scalar's.
 * sum, bounded, pick, swap and copied keep nothing in the frame at -O2; others hold what forbids it for one
 * object or for one field, and must answer as at -O0. */
#include <setjmp.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef struct {
	uint64_t lo;
	int64_t hi;
} pair;

#define NOINLINE __attribute__((noinline))

static inline pair
widen(uint64_t x)
{
	pair r = { x, 0 };
	return r;
}

static inline pair
add(pair a, pair b)
{
	pair r;

	r.lo = a.lo + b.lo;
	r.hi = (int64_t)((uint64_t)a.hi + (uint64_t)b.hi + (r.lo < a.lo));
	return r;
}

static inline int
less(pair a, pair b)
{
	return a.hi != b.hi ? a.hi < b.hi : a.lo < b.lo;
}

NOINLINE uint64_t
sum(uint64_t a, uint64_t b)
{
	pair s = add(widen(a), widen(b));

	return s.lo ^ (uint64_t)s.hi << 63;
}

/* a struct copied whole, from either of two */
NOINLINE uint64_t
bounded(uint64_t now, uint64_t next, uint64_t end)
{
	pair t = add(widen(now), widen(1));
	pair u = less(widen(next), t) ? t : widen(next);
	pair v = less(u, widen(end)) ? u : widen(end);

	return v.lo + (uint64_t)v.hi;
}

/* the only & is the overflow builtin's, in a loop */
NOINLINE uint64_t
count(const uint32_t *p, uint64_t n)
{
	uint64_t i = 0, best = 0;

	while (i < n) {
		uint64_t next;

		if (p[i] > best)
			best = p[i];
		if (__builtin_add_overflow(i, (uint64_t)1, &next))
			return 0;
		i = next;
	}
	return best;
}

/* one field set in one arm only */
NOINLINE int64_t
pick(int64_t x, int k)
{
	pair p = { 7, x };

	if (k > 3)
		p.hi = x * k;
	else if (k > 1)
		p.lo = (uint64_t)k;
	return p.hi + (int64_t)p.lo;
}

NOINLINE void
bump(uint64_t *p)
{
	*p += 5;
}

NOINLINE uint64_t
outside(uint64_t x)
{
	return x * 3 + 1;
}

/* the address of a field, in one arm */
NOINLINE uint64_t
one_arm(uint64_t x, int k)
{
	pair p = { x, 2 };

	if (k)
		bump(&p.lo);
	return p.lo * 2 + (uint64_t)p.hi;
}

/* the address of the object's end, and the way back from it */
NOINLINE uint64_t
from_end(uint64_t x)
{
	uint64_t a = x, b = x + 1;
	uint64_t *e = &a + 1;

	bump(e - 1);
	return a * 10 + b;
}

/* a field written in one width and read in another */
union bits {
	uint64_t u64;
	uint32_t u32[2];
	uint8_t u8;
	double d;
};

NOINLINE uint64_t
other_width(uint64_t x)
{
	union bits b;

	b.u64 = x;
	b.u8 = 0x5a;
	return b.u64 ^ b.u8;
}

NOINLINE uint64_t
of_double(double x)
{
	union bits b;

	b.d = x;
	return b.u64 >> 52;
}

/* narrow fields: what a store cuts off does not come back */
struct small {
	uint8_t a;
	int8_t b;
	uint16_t c;
	int32_t d;
	float f;
};

NOINLINE int64_t
narrow(uint64_t x)
{
	struct small s, t;

	s.a = (uint8_t)x;
	s.b = (int8_t)(x >> 3);
	s.c = (uint16_t)(x >> 5);
	s.d = (int32_t)(x >> 7);
	s.f = (float)(int32_t)x;
	t = s;
	return t.a + t.b * 3 + t.c * 5 + (int64_t)t.d * 7 + (int64_t)t.f;
}

NOINLINE uint64_t
vol(uint64_t x)
{
	volatile pair p;

	p.lo = x;
	p.hi = 3;
	p.lo += 1;
	return p.lo + (uint64_t)p.hi;
}

/* alive over calls, and by value to and from one */
NOINLINE pair
swap(pair p)
{
	pair r = { (uint64_t)p.hi, (int64_t)p.lo };

	return r;
}

NOINLINE uint64_t
over_calls(uint64_t x, int n)
{
	pair acc = { x, 1 };

	for (int i = 0; i < n; i++) {
		uint64_t y = outside(acc.lo + (uint64_t)i);

		acc = add(acc, widen(y));
		if (i == 2)
			acc = swap(acc);
	}
	return acc.lo ^ (uint64_t)acc.hi * 31;
}

/* a call on a path that seldom runs, the object alive over it */
NOINLINE uint64_t
seldom(uint64_t x, uint64_t lim)
{
	pair p = { x, 0 };

	for (uint64_t i = 0; i < 40; i++) {
		p = add(p, widen(i));
		if (p.lo == lim)
			p.hi += (int64_t)outside(i);
	}
	return p.lo + (uint64_t)p.hi;
}

static jmp_buf jb;

NOINLINE void
leap(int k)
{
	if (k)
		longjmp(jb, k);
}

NOINLINE int
jumps(int k)
{
	volatile int n = 0;
	pair p = { 11, 22 };
	int r = setjmp(jb);

	n++;
	if (r == 0)
		leap(k);
	return (int)p.lo + (int)p.hi * r + n;
}

/* two objects that share one place, one of them known outside */
NOINLINE uint64_t
shared(uint64_t x, int k)
{
	uint64_t r = 0;

	{
		uint64_t a[2] = { x, x + 1 };

		bump(&a[k & 1]);
		r += a[0] * 3 + a[1];
	}
	{
		pair p = { x, 9 };

		r += p.lo + (uint64_t)p.hi;
		p.lo = r;
		r ^= p.lo >> 1;
	}
	return r;
}

/* a struct with an array, by an index known and one not */
NOINLINE uint32_t
indexed(uint32_t x, uint32_t k)
{
	struct {
		uint32_t n, v[4];
	} s = { 4, { x, x + 1, x + 2, x + 3 } };

	s.v[k & 3] += 100;
	return s.v[0] + s.v[1] * 2 + s.v[2] * 3 + s.v[3] * 4 + s.n;
}

/* copied by memcpy, and to memory another holds */
NOINLINE uint64_t
copied(const pair *in, pair *out)
{
	pair p, q;

	memcpy(&p, in, sizeof p);
	q = p;
	q.lo += 1;
	*out = q;
	return p.lo + q.lo;
}

/* read before it is set: whatever it holds, two reads give the same (C says less) */
NOINLINE int
unset(uint64_t x, int k)
{
	pair p;
	uint64_t a, b;

	if (k > 5)
		p.lo = x;
	a = p.lo;
	outside(x);
	for (int i = 0; i < 3; i++)
		x += outside(x) & 1;
	b = p.lo;
	return a == b && (k <= 5 || a == b);
}

/* each width of the overflow builtins */
NOINLINE uint64_t
overflows(int64_t a, int64_t b)
{
	uint64_t r = 0;
	int8_t s8;
	uint8_t u8;
	int16_t s16;
	uint32_t u32;
	int64_t s64;
	uint64_t u64;

	r = r * 3 + (uint64_t)__builtin_add_overflow(a, b, &s8), r = r * 31 + (uint64_t)s8;
	r = r * 3 + (uint64_t)__builtin_sub_overflow(a, b, &u8), r = r * 31 + u8;
	r = r * 3 + (uint64_t)__builtin_mul_overflow(a, b, &s16), r = r * 31 + (uint64_t)s16;
	r = r * 3 + (uint64_t)__builtin_add_overflow(a, b, &u32), r = r * 31 + u32;
	r = r * 3 + (uint64_t)__builtin_sub_overflow(a, b, &s64), r = r * 31 + (uint64_t)s64;
	r = r * 3 + (uint64_t)__builtin_mul_overflow(a, b, &u64), r = r * 31 + u64;
	return r;
}

/* the result is one of the operands */
NOINLINE int64_t
in_place(int64_t x)
{
	int64_t n = 0;

	while (!__builtin_mul_overflow(x, (int64_t)3, &x))
		n++;
	return n * 1000 + (x & 255);
}

int
main(void)
{
	static const uint32_t v[7] = { 3, 9, 2, 40, 17, 40, 1 };
	static const uint64_t x[6] = { 0, 1, 0x7f, 0xfffffffful, 0x8000000000000000ul, 0xfffffffffffffffful };
	pair in = { 5, 6 }, out;

	for (int i = 0; i < 6; i++)
		for (int j = 0; j < 6; j++)
			printf("%llx %llx %llx\n", (unsigned long long)sum(x[i], x[j]),
			    (unsigned long long)bounded(x[i], x[j], x[(i + j) % 6]),
			    (unsigned long long)overflows((int64_t)x[i], (int64_t)x[j]));
	printf("count %llu %llu\n", (unsigned long long)count(v, 7), (unsigned long long)count(v, 0));
	for (int k = 0; k < 6; k++)
		printf("pick %lld arm %llu shared %llu indexed %u jumps %d\n", (long long)pick(-5, k),
		    (unsigned long long)one_arm(10, k & 1), (unsigned long long)shared(100, k), indexed(1, (uint32_t)k), jumps(k & 3));
	for (int i = 0; i < 6; i++)
		printf("%llu %llx %lld %llu %llx %llx\n", (unsigned long long)from_end(x[i]), (unsigned long long)other_width(x[i]),
		    (long long)narrow(x[i] & 0xffffff), (unsigned long long)vol(x[i]), (unsigned long long)over_calls(x[i], 6),
		    (unsigned long long)seldom(x[i], 10));
	printf("unset %d %d\n", unset(1, 2), unset(3, 9));
	printf("of_double %llu copied %llu", (unsigned long long)of_double(2.5), (unsigned long long)copied(&in, &out));
	printf(" %llu %lld in_place %lld\n", (unsigned long long)out.lo, (long long)out.hi, (long long)in_place(7));
	return 0;
}
