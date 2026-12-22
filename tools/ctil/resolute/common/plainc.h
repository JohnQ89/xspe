/* plainc.h - the C library functions a freestanding resolute needs, those that are plain C (C99 7.21 and
 * 7.12): the same on every host. Included once, by the host's own file, which has what a host does better or
 * in its own way (../dos/dosrt.c: MS-DOS's).
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * From the includer: memcpy, which copies upward (memmove calls it for a move down over an overlap), memset,
 * sqrt, scalbn, log2 and exp2.
 */
#ifndef CTIL_PLAINC_H
#define CTIL_PLAINC_H

#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>

void *memmove(void *d, const void *s, size_t n)
{
	unsigned char *a = d;
	const unsigned char *b = s;
	if (a == b || n == 0)
		return d;
	if (a < b || a >= b + n)
		return memcpy(d, s, n);
	while (n--)
		a[n] = b[n];
	return d;
}

int memcmp(const void *x, const void *y, size_t n)
{
	const unsigned char *a = x, *b = y;
	for (; n; n--, a++, b++)
		if (*a != *b)
			return *a - *b;
	return 0;
}

size_t strlen(const char *s)
{
	const char *p = s;
	while (*p)
		p++;
	return (size_t)(p - s);
}

int strcmp(const char *a, const char *b)
{
	while (*a && *a == *b)
		a++, b++;
	return (unsigned char)*a - (unsigned char)*b;
}

int strncmp(const char *a, const char *b, size_t n)
{
	for (; n; n--, a++, b++) {
		if (*a != *b)
			return (unsigned char)*a - (unsigned char)*b;
		if (!*a)
			return 0;
	}
	return 0;
}

char *strcpy(char *restrict d, const char *restrict s)
{
	char *r = d;
	while ((*d++ = *s++) != 0)
		;
	return r;
}

char *strchr(const char *s, int c)
{
	for (;; s++) {
		if (*s == (char)c)
			return (char *)s;
		if (!*s)
			return NULL;
	}
}

char *strrchr(const char *s, int c)
{
	const char *r = NULL;
	for (;; s++) {
		if (*s == (char)c)
			r = s;
		if (!*s)
			return (char *)r;
	}
}

void *memchr(const void *s, int c, size_t n)
{
	const unsigned char *p = s;
	for (; n; n--, p++)
		if (*p == (unsigned char)c)
			return (void *)p;
	return NULL;
}

/* ---- math.h, by bit operations ---- */

static uint64_t dbits(double x)
{
	uint64_t b;
	memcpy(&b, &x, 8);
	return b;
}
static double bitsd(uint64_t b)
{
	double x;
	memcpy(&x, &b, 8);
	return x;
}
static uint32_t fbits(float x)
{
	uint32_t b;
	memcpy(&b, &x, 4);
	return b;
}
static float bitsf(uint32_t b)
{
	float x;
	memcpy(&x, &b, 4);
	return x;
}

/* 7.12.7.2: |x|, the sign bit cleared */
double fabs(double x) { return bitsd(dbits(x) & ~(1ull << 63)); }
float fabsf(float x) { return bitsf(fbits(x) & 0x7FFFFFFFu); }

/* 7.12.11.1: x's magnitude, y's sign */
double copysign(double x, double y) { return bitsd((dbits(x) & ~(1ull << 63)) | (dbits(y) & 1ull << 63)); }
float copysignf(float x, float y) { return bitsf((fbits(x) & 0x7FFFFFFFu) | (fbits(y) & 0x80000000u)); }

/* 7.12.9.8: x rounded toward zero: the fraction bits below the binary point cleared */
double trunc(double x)
{
	uint64_t b = dbits(x);
	int e = (int)(b >> 52 & 0x7FF) - 1023;
	if (e >= 52)
		return x; /* (integral, or an infinity or a NaN) */
	if (e < 0)
		return bitsd(b & 1ull << 63);
	return bitsd(b & ~((1ull << (52 - e)) - 1));
}
float truncf(float x)
{
	uint32_t b = fbits(x);
	int e = (int)(b >> 23 & 0xFF) - 127;
	if (e >= 23)
		return x;
	if (e < 0)
		return bitsf(b & 0x80000000u);
	return bitsf(b & ~((1u << (23 - e)) - 1));
}

double ldexp(double x, int n) { return scalbn(x, n); }

/* 7.12.6.12: the integral part to *ip (truncated, with x's sign), the fraction returned */
double modf(double x, double *ip)
{
	double t = trunc(x);
	*ip = t;
	return x - t == x - t ? x - t : copysign(0.0, x); /* (inf - inf: NaN for an infinite x) */
}

/* 7.12.9.2: the largest integral value not above x: truncated, less one for a negative x that had
 * a fraction */
float floorf(float x)
{
	float t = truncf(x);
	return t > x ? t - 1.0f : t;
}
double floor(double x)
{
	double t = trunc(x);
	return t > x ? t - 1.0 : t;
}

/* 7.12.7.4: x^y as 2^(y log2 |x|), the special cases of F.9.4.4 first: y 0 or x 1 -> 1; x 0 -> 0
 * or an infinity by y's sign (the sign of x kept for an odd integer y); x below 0 -> NaN unless y
 * is an integer, then the sign by y's parity */
float powf(float x, float y)
{
	double ax, r;
	int odd = 0;
	if (y == 0.0f || x == 1.0f)
		return 1.0f;
	if (x != x || y != y)
		return bitsf(0x7FC00000u);
	if (x < 0.0f) {
		if (truncf(y) != y)
			return bitsf(0x7FC00000u);
		odd = fabsf(y) < 16777216.0f && ((int32_t)y & 1);
	}
	if (x == 0.0f) {
		odd = odd || (fabsf(y) < 16777216.0f && truncf(y) == y && ((int32_t)y & 1));
		r = y < 0.0f ? bitsd(0x7FF0000000000000ull) : 0.0;
		return (float)(odd ? copysign(r, (double)x) : r);
	}
	ax = fabs((double)x);
	r = exp2((double)y * log2(ax));
	return (float)(odd ? -r : r);
}

/* bcmp: memcmp's equality, which compiler-generated comparisons may call; DJGPP's libc provides it */
#ifndef __DJGPP__
int bcmp(const void *x, const void *y, size_t n) { return memcmp(x, y, n); }
#endif

#endif
