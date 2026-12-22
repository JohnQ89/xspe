/* SPDX-License-Identifier: GPL-3.0-or-later */
/* A register that is a float in a hot loop, where cbcaot (tools/cbcaot/fpreg.lisp) gives it a host float register for
 * the whole function, and an integer word's result after the loop: the compiler makes a negative constant by flipping
 * its sign bit in the register, and the compare or the product reads it as a float. And the loops cbcaot writes as one
 * idiom (idiom.lisp), beside such a loop. */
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

/* a division's result in one of the loop's temporaries: the division has a way through the interpreter (by zero) */
NOINLINE float
divided(const float *p, int n, float y, unsigned a, unsigned b)
{
	float s = 0;
	LOOP(s, p, n, y);
	return s * 0.0f + (float)(a / b);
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

/* a constant past 32 bits in a temporary that is a float elsewhere in the loop: the compare reads it as an integer */
struct box { unsigned long a; double c; };
static unsigned long one = 1;
static int side;

NOINLINE void
choose(int a, int b, int c, int d, int e, int f, int g, int h, int v, float x)
{
	side = v;
}

NOINLINE void
boxes(int a, int b, int c, int d, int e, int f, int g, int h, int i, struct box p, struct box q)
{
}

NOINLINE int
below(unsigned long i)
{
	for (int k = 0; k < 2; k++) {
		choose(0, 0, 0, 0, 0, 0, 0, 0, i < 1099511627783ul ? 1 : 99, (float)99 * 0.5f);
		boxes(0, 0, 0, 0, 0, 0, 0, 0, 0, (struct box){255, (double)255 * 0.25},
			(struct box){one, (double)(int)one * 0.25});
		boxes(0, 0, 0, 0, 0, 0, 0, 0, 0, (struct box){99, (double)99 * 0.25},
			(struct box){one, (double)(int)one * 0.25});
	}
	return side;
}

/* a loop that is one idiom, then a loop of floats: the idiom's registers are floats after it, and what the floats'
 * registers hold before it (Y, the sum's first value) they hold after it */
NOINLINE float
copy_first(const float *p, int n, float y, unsigned char *d, const unsigned char *s, unsigned long len)
{
	float a = y;
	for (unsigned long i = 0; i < len; i++)
		d[i] = s[i];
	LOOP(a, p, n, y);
	return a;
}

NOINLINE float
fill_first(const float *p, int n, float y, unsigned char *d, int v, unsigned long len)
{
	float a = y;
	for (unsigned long i = 0; i < len; i++)
		d[i] = v;
	LOOP(a, p, n, y);
	return a;
}

NOINLINE float
copy_down_first(const float *p, int n, float y, unsigned char *d, const unsigned char *s, unsigned long len)
{
	float a = y;
	while (len--)
		*d++ = *s++;
	LOOP(a, p, n, y);
	return a;
}

NOINLINE float
fill_down_first(const float *p, int n, float y, unsigned char *d, int v, unsigned long len)
{
	float a = y;
	while (len--)
		*d++ = v;
	LOOP(a, p, n, y);
	return a;
}

NOINLINE float
length_first(const float *p, int n, float y, const char *s, unsigned long *r)
{
	float a = y;
	unsigned long i = 0;
	while (s[i])
		i++;
	*r = i;
	LOOP(a, p, n, y);
	return a;
}

NOINLINE float
end_first(const float *p, int n, float y, const char *s, const char **r)
{
	float a = y;
	while (*s)
		s++;
	*r = s;
	LOOP(a, p, n, y);
	return a;
}

NOINLINE float
find_first(const float *p, int n, float y, const unsigned char *s, int c, unsigned long len, unsigned long *r)
{
	float a = y;
	unsigned long i;
	for (i = 0; i < len; i++)
		if (s[i] == c)
			break;
	*r = i;
	LOOP(a, p, n, y);
	return a;
}

NOINLINE float
sum_first(const float *p, int n, float y, const unsigned char *s, unsigned long len, unsigned long *r)
{
	float a = y;
	unsigned long t = 7;
	for (unsigned long i = 0; i < len; i++)
		t += s[i];
	*r = t;
	LOOP(a, p, n, y);
	return a;
}

NOINLINE float
words_first(const float *p, int n, float y, int *d, const int *s)
{
	float a = y;
	for (int i = 0; i < 10; i++)
		d[i] = s[i];
	LOOP(a, p, n, y);
	return a;
}

/* the same loop alone */
NOINLINE float
loop_alone(const float *p, int n, float y)
{
	float a = y;
	LOOP(a, p, n, y);
	return a;
}

/* the loop of floats first, then the idiom: its registers were floats before it */
NOINLINE unsigned long
copy_after(const float *p, int n, float y, unsigned char *d, const unsigned char *s, unsigned long len, float *r)
{
	{
		float a = y;
		LOOP(a, p, n, y);
		*r = a;
	}
	unsigned long i;
	for (i = 0; i < len; i++)
		d[i] = s[i];
	return i;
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

static unsigned char from[40], to[40];

/* the bytes 0 to 39 of TO are FROM's, or V where V is not negative; TO is cleared again */
static int
moved(int v)
{
	int ok = 1;
	for (int i = 0; i < 40; i++) {
		ok &= to[i] == (v < 0 ? from[i] : v);
		to[i] = 0;
	}
	return ok;
}

static void
idioms(void)
{
	static int wfrom[10], wto[10];
	const char *text = "hello, world, once more", *end;
	unsigned long r;
	float want = loop_alone(data, 4, 2.0f), got;

	for (int i = 0; i < 40; i++)
		from[i] = i * 7 + 1;
	for (int i = 0; i < 10; i++)
		wfrom[i] = i * 77 + 1;
	check("floats after a copy", copy_first(data, 4, 2.0f, to, from, 40) == want);
	check("a copy", moved(-1));
	check("floats after a fill", fill_first(data, 4, 2.0f, to, 5, 40) == want);
	check("a fill", moved(5));
	check("floats after a copy that counts down", copy_down_first(data, 4, 2.0f, to, from, 40) == want);
	check("a copy that counts down", moved(-1));
	check("floats after a fill that counts down", fill_down_first(data, 4, 2.0f, to, 5, 40) == want);
	check("a fill that counts down", moved(5));
	check("floats after a length", length_first(data, 4, 2.0f, text, &r) == want);
	check("a length", r == 23);
	check("floats after an end", end_first(data, 4, 2.0f, text, &end) == want);
	check("an end", end == text + 23);
	check("floats after a search", find_first(data, 4, 2.0f, from, 5 * 7 + 1, 40, &r) == want);
	check("a search", r == 5);
	check("floats after a sum", sum_first(data, 4, 2.0f, from, 40, &r) == want);
	check("a sum", r == 4739);
	check("floats after a copy of words", words_first(data, 4, 2.0f, wto, wfrom) == want);
	check("a copy of words", wto[0] == 1 && wto[9] == 694);
	check("the count of a copy after floats", copy_after(data, 4, 2.0f, to, from, 40, &got) == 40);
	check("a copy after floats", moved(-1));
	check("floats before a copy", got == want);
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
	check("100 / 7", divided(data, 4, 1.5f, 100, 7) == 14.0f);
	check("twice by its address", called(data, 4, 1.5f, 0) == 3.0f);
	check("half by its address", called(data, 4, 1.5f, 1) == 0.75f);
	check("0 below 2^40 + 7", below(0) == 1);
	check("2^40 + 6 below 2^40 + 7", below(1099511627782ul) == 1);
	check("2^40 + 7 below 2^40 + 7", below(1099511627783ul) == 99);
	idioms();
	if (!bad)
		printf("float_home ok\n");
	return bad;
}
