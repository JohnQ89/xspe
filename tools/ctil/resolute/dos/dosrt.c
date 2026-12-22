/* dosrt.c - the C library functions a freestanding DOS program needs: the generated C and the
 * resolutes call memcpy, memset, memmove, memcmp and strlen (C99 7.21), and abort. The
 * compiler also emits calls to memcpy and memset for struct copies and clears. Those in plain C
 * are ../common/plainc.h's, which every freestanding resolute shares. Floating-point
 * functions (math.h) the generated C and ctilrt.h call are below, for the i486; the 64-bit
 * integer helpers (__udivdi3 ...) come from the host's 32-bit libcompiler_rt.a
 * (tools/dosload/dosprog.cmake, cmake/dosplat.cmake).
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>

#include "dos.h"
#include "plainc.h" /* the functions in plain C: memmove, strlen, trunc, powf ... */

void *memcpy(void *restrict d, const void *restrict s, size_t n)
{
	unsigned char *a = d;
	const unsigned char *b = s;
	size_t w = n >> 2;
	/* rep movsl, then the bytes left (an i486 has no faster copy) */
	__asm__ __volatile__("rep movsl" : "+D"(a), "+S"(b), "+c"(w) : : "memory");
	n &= 3;
	while (n--)
		*a++ = *b++;
	return d;
}

void *memset(void *d, int c, size_t n)
{
	unsigned char *a = d;
	uint32_t v = (unsigned char)c * 0x01010101u;
	size_t w = n >> 2;
	__asm__ __volatile__("rep stosl" : "+D"(a), "+c"(w) : "a"(v) : "memory");
	n &= 3;
	while (n--)
		*a++ = (unsigned char)c;
	return d;
}

void abort(void) { dos_fatal("abort", "a resolute"); }

/* libm's error reporting (FreeBSD's msun sets errno on a domain error) */
int errno;
int *__error(void) { return &errno; }

/* ---- math.h, for the i486: the host's 32-bit libm.a is not linked (FreeBSD's uses SSE: fabsf,
 * fmaf). Each function is C99's (7.12), done with bit operations or one x87 operation; the x87
 * runs at 53 bits (ctilrt.h, CTIL_N(fpu_init)), round to nearest. ---- */

/* 7.12.7.5: the square root, FSQRT: correctly rounded at 53 bits; a float's root at 53 bits,
 * rounded again to 24, is still the correctly rounded one (53 >= 2 * 24 + 2) */
double sqrt(double x)
{
	volatile double r;
	__asm__("fsqrt" : "=t"(r) : "0"(x));
	return r;
}
float sqrtf(float x)
{
	volatile float r = (float)sqrt((double)x);
	return r;
}

/* 7.12.6.13: x * 2^n. 2^n is made as an x87 extended (64-bit significand 1 << 63, the exponent
 * 16383 + n), so the product is exact on the x87 (its exponent range covers every double times
 * 2^+-2200, past which the result is 0 or an infinity anyway) and the one rounding is the store */
double scalbn(double x, int n)
{
	volatile double r;
	long double p;
	unsigned char b[sizeof(long double)] = {0};
	unsigned e;
	if (n > 2200)
		n = 2200;
	if (n < -2200)
		n = -2200;
	e = (unsigned)(16383 + n);
	b[7] = 0x80;
	b[8] = (unsigned char)e;
	b[9] = (unsigned char)(e >> 8);
	memcpy(&p, b, sizeof p);
	r = (double)((long double)x * p);
	return r;
}
/* the x87 rounding control (control word bits 11:10): 0 nearest, 3 toward zero */
static void x87_rc(unsigned rc)
{
	unsigned short cw;
	__asm__ __volatile__("fnstcw %0" : "=m"(cw));
	cw = (unsigned short)((cw & ~0x0C00u) | rc << 10);
	__asm__ __volatile__("fldcw %0" : : "m"(cw));
}

/* 7.12.13.1: x * y + z, one rounding. The product is exact in a double (24 + 24 bits); the sum,
 * rounded to 53 bits, then to 24, is right unless the double lands half-way between two floats
 * and was inexact: then the sum toward zero says which way the error went, and the last bit
 * moves that way. The method of FreeBSD's msun s_fmaf.c (David Schultz), FreeBSD 15.1 (/usr/src/lib/msun/src/s_fmaf.c). */
float fmaf(float x, float y, float z)
{
	volatile double xy = (double)x * (double)y;
	volatile double r = xy + (double)z, a;
	uint64_t b = dbits(r);
	if ((b & 0x1FFFFFFFu) != 0x10000000u || (b >> 52 & 0x7FF) == 0x7FF || r - xy == (double)z)
		return (float)r;
	x87_rc(3);
	a = xy + (double)z;
	x87_rc(0);
	if (r == a)
		a = bitsd(dbits(a) + 1);
	return (float)a;
}

/* 7.12.4.6, 7.12.4.5: FSIN and FCOS [SDM] at 53 bits, for |x| < 2^63 (beyond, the x87 leaves the
 * operand and sets C2: NaN then, as for an infinity) */
static double x87_trig(double x, int cos)
{
	volatile double r;
	unsigned short sw;
	if (cos)
		__asm__("fcos\n\tfnstsw %1" : "=t"(r), "=a"(sw) : "0"(x));
	else
		__asm__("fsin\n\tfnstsw %1" : "=t"(r), "=a"(sw) : "0"(x));
	return sw & 0x400 ? bitsd(0x7FF8000000000000ull) : r;
}
float sinf(float x) { return (float)x87_trig((double)x, 0); }
float cosf(float x) { return (float)x87_trig((double)x, 1); }

/* 7.12.6.10: log2 x by FYL2X (y * log2 x, y = 1) [SDM]: -inf for 0, NaN below 0 */
double log2(double x)
{
	volatile double r;
	if (x == 0.0)
		return bitsd(0xFFF0000000000000ull);
	if (x < 0.0 || x != x)
		return bitsd(0x7FF8000000000000ull);
	__asm__("fld1\n\tfxch\n\tfyl2x" : "=t"(r) : "0"(x) : "st(1)");
	return r;
}
float log2f(float x) { return (float)log2((double)x); }

/* 2^t: the integer part n (rounded to nearest) by FSCALE, 2^f - 1 of the rest (|f| <= 0.5) by F2XM1 [SDM] */
static double x87_exp2(double t)
{
	volatile double r;
	double n, f;
	if (t != t)
		return t;
	if (t > 2000.0)
		return bitsd(0x7FF0000000000000ull);
	if (t < -2000.0)
		return 0.0;
	n = floor(t + 0.5);
	f = t - n;
	__asm__("f2xm1\n\tfld1\n\tfaddp\n\tfscale\n\tfstp %%st(1)" : "=t"(r) : "0"(f), "u"(n) : "st(1)");
	return r;
}
double exp2(double x) { return x87_exp2(x); }
float exp2f(float x) { return (float)x87_exp2((double)x); }
