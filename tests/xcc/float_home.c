/* SPDX-License-Identifier: GPL-3.0-or-later */
/* A register that is a float in a hot loop, where cbcaot (tools/cbcaot/fpreg.lisp) gives it a host float register for
 * the whole function, and an integer word's result after the loop: the compiler makes a negative constant by flipping
 * its sign bit in the register, and the compare or the product reads it as a float. */
#include <stdio.h>

#define NOINLINE __attribute__((noinline))

/* a value that is 0 for every finite S, after a loop that keeps each temporary a float */
#define LOOP(s, p, n, y) \
	for (int j = 0; j < n; j++) \
		for (int i = 0; i < n; i++) \
			s = (p[i] * y + p[i + 1] * s) * (p[i + 2] - y * p[i]) + (p[i] - p[i + 1]) * (p[i + 1] + y)

NOINLINE int
is_minus_two(const float *p, int n, float y)
{
	float s = 0;
	LOOP(s, p, n, y);
	return s * 0.0f + y == -2.0f;
}

NOINLINE float
times_minus_three(const float *p, int n, float y)
{
	float s = 0;
	LOOP(s, p, n, y);
	return s * 0.0f + y * -3.0f;
}

NOINLINE float
negated(const float *p, int n, float y)
{
	float s = 0;
	LOOP(s, p, n, y);
	return -(s * 0.0f + y);
}

static float twice(float x) { return x * 2; }
static float half(float x) { return x / 2; }
static float (*const op[2])(float) = { twice, half };

/* the called function's address, loaded after the loop into one of its temporaries */
NOINLINE float
called(const float *p, int n, float y, int k)
{
	float s = 0;
	LOOP(s, p, n, y);
	return op[k & 1](s * 0.0f + y);
}

static const float data[8] = { 0.5f, 0.25f, 0.125f, 0.0625f, 0.5f, 0.25f, 0.125f, 0.0625f };
static int bad;

static void
check(const char *what, int ok)
{
	if (!ok) {
		printf("FAIL: %s\n", what);
		bad = 1;
	}
}

int
main(void)
{
	check("-2.0f == -2.0f", is_minus_two(data, 4, -2.0f) == 1);
	check("1.5f == -2.0f", is_minus_two(data, 4, 1.5f) == 0);
	check("-2.0f * -3.0f", times_minus_three(data, 4, -2.0f) == 6.0f);
	check("1.5f * -3.0f", times_minus_three(data, 4, 1.5f) == -4.5f);
	check("-(-2.0f)", negated(data, 4, -2.0f) == 2.0f);
	check("-(1.5f)", negated(data, 4, 1.5f) == -1.5f);
	check("twice by its address", called(data, 4, 1.5f, 0) == 3.0f);
	check("half by its address", called(data, 4, 1.5f, 1) == 0.75f);
	if (!bad)
		printf("float_home ok\n");
	return bad;
}
