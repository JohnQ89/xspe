/* SPDX-License-Identifier: GPL-3.0-or-later */
/*
 * stdlib.c: <stdlib.h>'s conversions, sort and search, and integer
 * arithmetic ([C23] 7.24.1, 7.24.5, 7.24.6), xcc's C library.
 */
#include <ctype.h>
#include <errno.h>
#include <limits.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#ifdef __xspe_cc__
#include <xcc/sys.h>
#endif

/* with --native, errno is the host's (<errno.h>, __xcc_errno) */
#ifndef __xspe_cc_native__
int errno;
#endif

/* strtoull's digits of s in base b with the sign: the magnitude, saturated
 * at max (+1 for a negative's least value), ERANGE past it; *end after the
 * last digit, or s where there is none ([C23] 7.24.1.7) */
static unsigned long long
scan(const char *s, char **end, int base, unsigned long long max_pos,
    unsigned long long max_neg, int *neg)
{
	const char *p = s;
	unsigned long long v = 0, lim;
	int any = 0, over = 0, d;

	while (isspace((unsigned char)*p))
		p++;
	*neg = 0;
	if (*p == '+' || *p == '-')
		*neg = *p++ == '-';
	if ((base == 0 || base == 16) && p[0] == '0' && (p[1] == 'x' || p[1] == 'X') &&
	    isxdigit((unsigned char)p[2])) {
		p += 2;
		base = 16;
	} else if ((base == 0 || base == 2) && p[0] == '0' && (p[1] == 'b' || p[1] == 'B') &&
	    (p[2] == '0' || p[2] == '1')) {
		p += 2;		/* C23's 0b */
		base = 2;
	} else if (base == 0) {
		base = p[0] == '0' ? 8 : 10;
	}
	if (base < 2 || base > 36) {
		errno = EINVAL;
		if (end)
			*end = (char *)s;
		return 0;
	}
	lim = *neg ? max_neg : max_pos;
	{
		unsigned long long cutoff = lim / (unsigned long long)base;
		unsigned long long cutlim = lim % (unsigned long long)base;

		for (;; p++) {
			unsigned char ch = (unsigned char)*p;

			if ((unsigned)(ch - '0') < 10u)
				d = ch - '0';
			else if ((unsigned)((ch | 32u) - 'a') < 26u)
				d = (ch | 32u) - 'a' + 10;
			else
				break;
			if (d >= base)
				break;
			any = 1;
			if (v > cutoff || (v == cutoff && (unsigned long long)d > cutlim))
				over = 1;
			else
				v = v * (unsigned long long)base + (unsigned long long)d;
		}
	}
	if (end)
		*end = (char *)(any ? p : s);
	if (over) {
		errno = ERANGE;
		return lim;
	}
	return v;
}

long long
strtoll(const char *restrict s, char **restrict e, int b)
{
	int neg;
	unsigned long long v = scan(s, e, b, LLONG_MAX, (unsigned long long)LLONG_MAX + 1, &neg);

	return neg ? (long long)(0 - v) : (long long)v;
}

long
strtol(const char *restrict s, char **restrict e, int b)
{
	int neg;
	unsigned long long v = scan(s, e, b, LONG_MAX, (unsigned long long)LONG_MAX + 1, &neg);

	return neg ? (long)(0 - v) : (long)v;
}

/* a negative number is the magnitude negated as unsigned (7.24.1.7) */
unsigned long long
strtoull(const char *restrict s, char **restrict e, int b)
{
	int neg, was = errno;
	unsigned long long v;

	errno = 0;
	v = scan(s, e, b, ULLONG_MAX, ULLONG_MAX, &neg);
	if (errno == ERANGE)
		return ULLONG_MAX;
	if (errno == 0)
		errno = was;
	return neg ? 0 - v : v;
}

unsigned long
strtoul(const char *restrict s, char **restrict e, int b)
{
	int neg, was = errno;
	unsigned long long v;

	errno = 0;
	v = scan(s, e, b, ULONG_MAX, ULONG_MAX, &neg);
	if (errno == ERANGE)
		return ULONG_MAX;
	if (errno == 0)
		errno = was;
	return neg ? (unsigned long)(0 - v) : (unsigned long)v;
}

int atoi(const char *s) { return (int)strtol(s, NULL, 10); }
long atol(const char *s) { return strtol(s, NULL, 10); }
long long atoll(const char *s) { return strtoll(s, NULL, 10); }

int abs(int x) { return x < 0 ? -x : x; }
long labs(long x) { return x < 0 ? -x : x; }
long long llabs(long long x) { return x < 0 ? -x : x; }

/* linear congruential PRNG ([C23] 7.24.2): seed starts at 1, period 2^64, 31-bit non-negative result */
static unsigned long long g_rand_seed = 1;

void
srand(unsigned s)
{
	g_rand_seed = s;
}

int
rand(void)
{
	g_rand_seed = g_rand_seed * 6364136223846793005ULL + 1ULL;
	return (int)((g_rand_seed >> 33) & (unsigned long long)RAND_MAX);
}

/* ---- qsort: stable, O(n log n) worst case ----
 *
 * Ping-pong bottom-up merge sort with specialized 4-byte and 8-byte aligned
 * loops and run-length 8 insertion sort. Small arrays (<= 8 KiB) use a
 * stack scratch buffer; larger arrays under __xspe_cc__ map a temporary
 * anonymous buffer via XCC_SYS_MMAP_EX and unmap it before return (zero
 * malloc dependency, zero retained RSS). When no scratch buffer is
 * available, falls back to in-place SymMerge with word-wide swaps.
 * Always stable, matching glibc's merge sort order on equal keys. */

static void
swap_bytes(char *a, char *b, size_t sz)
{
	if (sz == 4 && (((uintptr_t)a | (uintptr_t)b) & 3u) == 0) {
		uint32_t t = *(uint32_t *)a;

		*(uint32_t *)a = *(uint32_t *)b;
		*(uint32_t *)b = t;
		return;
	}
	if (sz == 8 && (((uintptr_t)a | (uintptr_t)b) & 7u) == 0) {
		uint64_t t = *(uint64_t *)a;

		*(uint64_t *)a = *(uint64_t *)b;
		*(uint64_t *)b = t;
		return;
	}
	while (sz >= 8) {
		uint64_t ta, tb;

		memcpy(&ta, a, 8);
		memcpy(&tb, b, 8);
		memcpy(a, &tb, 8);
		memcpy(b, &ta, 8);
		a += 8;
		b += 8;
		sz -= 8;
	}
	while (sz--) {
		char t = *a;

		*a++ = *b;
		*b++ = t;
	}
}

static void
reverse(char *b, size_t lo, size_t hi, size_t sz)
{
	char *p = b + lo * sz, *q = b + (hi - 1) * sz;

	while (p < q) {
		swap_bytes(p, q, sz);
		p += sz;
		q -= sz;
	}
}

/* [lo, m) and [m, hi) exchanged, each kept in order */
static void
rotate(char *b, size_t lo, size_t m, size_t hi, size_t sz)
{
	reverse(b, lo, m, sz);
	reverse(b, m, hi, sz);
	reverse(b, lo, hi, sz);
}

typedef int (*cmp_fn)(const void *, const void *);

/* the sorted runs [lo, m) and [m, hi) merged, stably (in-place fallback) */
static void
symmerge(char *b, size_t lo, size_t m, size_t hi, size_t sz, cmp_fn cmp)
{
	size_t mid, n, start, r, end, p, half;

	if (lo >= m || m >= hi)
		return;
	if (cmp(b + (m - 1) * sz, b + m * sz) <= 0)
		return;
	if (m - lo == 1) {
		size_t i = m, j = hi;

		while (i < j) {
			size_t h = i + ((j - i) >> 1);

			if (cmp(b + h * sz, b + lo * sz) < 0)
				i = h + 1;
			else
				j = h;
		}
		rotate(b, lo, m, i, sz);
		return;
	}
	if (hi - m == 1) {
		size_t i = lo, j = m;

		while (i < j) {
			size_t h = i + ((j - i) >> 1);

			if (cmp(b + m * sz, b + h * sz) < 0)
				j = h;
			else
				i = h + 1;
		}
		rotate(b, i, m, hi, sz);
		return;
	}
	mid = lo + ((hi - lo) >> 1);
	n = mid + m;
	if (m > mid) {
		start = n - hi;
		r = mid;
	} else {
		start = lo;
		r = m;
	}
	p = n - 1;
	while (start < r) {
		half = start + ((r - start) >> 1);
		if (cmp(b + (p - half) * sz, b + half * sz) >= 0)
			start = half + 1;
		else
			r = half;
	}
	end = n - start;
	if (start < m && m < end)
		rotate(b, start, m, end, sz);
	if (lo < start && start < mid)
		symmerge(b, lo, start, mid, sz, cmp);
	if (mid < end && end < hi)
		symmerge(b, mid, end, hi, sz, cmp);
}

static void
msort_u32(uint32_t *base, uint32_t *tmp, size_t n, cmp_fn cmp)
{
	uint32_t *src = base, *dst = tmp;
	size_t i, j, width;

	/* runs of 8 via shift-based insertion sort */
	for (i = 0; i < n; i += 8) {
		size_t end = i + 8 < n ? i + 8 : n;

		for (j = i + 1; j < end; j++) {
			uint32_t v = base[j];
			size_t k = j;

			if (cmp(&base[k - 1], &v) > 0) {
				do {
					base[k] = base[k - 1];
					k--;
				} while (k > i && cmp(&base[k - 1], &v) > 0);
				base[k] = v;
			}
		}
	}
	for (width = 8; width < n; width <<= 1) {
		uint32_t *t;

		for (i = 0; i < n; i += width << 1) {
			size_t mid = i + width;
			size_t hi = i + (width << 1);

			if (mid >= n) {
				memcpy(dst + i, src + i, (n - i) * 4);
				break;
			}
			if (hi > n)
				hi = n;
			if (cmp(src + mid - 1, src + mid) <= 0) {
				memcpy(dst + i, src + i, (hi - i) * 4);
				continue;
			}
			{
				const uint32_t *l = src + i, *le = src + mid;
				const uint32_t *r = src + mid, *re = src + hi;
				uint32_t *o = dst + i;

				for (;;) {
					if (cmp(l, r) <= 0) {
						*o++ = *l++;
						if (l == le) {
							while (r < re)
								*o++ = *r++;
							break;
						}
					} else {
						*o++ = *r++;
						if (r == re) {
							while (l < le)
								*o++ = *l++;
							break;
						}
					}
				}
			}
		}
		t = src;
		src = dst;
		dst = t;
	}
	if (src != base)
		memcpy(base, src, n * 4);
}

static void
msort_u64(uint64_t *base, uint64_t *tmp, size_t n, cmp_fn cmp)
{
	uint64_t *src = base, *dst = tmp;
	size_t i, j, width;

	for (i = 0; i < n; i += 8) {
		size_t end = i + 8 < n ? i + 8 : n;

		for (j = i + 1; j < end; j++) {
			uint64_t v = base[j];
			size_t k = j;

			if (cmp(&base[k - 1], &v) > 0) {
				do {
					base[k] = base[k - 1];
					k--;
				} while (k > i && cmp(&base[k - 1], &v) > 0);
				base[k] = v;
			}
		}
	}
	for (width = 8; width < n; width <<= 1) {
		uint64_t *t;

		for (i = 0; i < n; i += width << 1) {
			size_t mid = i + width;
			size_t hi = i + (width << 1);

			if (mid >= n) {
				memcpy(dst + i, src + i, (n - i) * 8);
				break;
			}
			if (hi > n)
				hi = n;
			if (cmp(src + mid - 1, src + mid) <= 0) {
				memcpy(dst + i, src + i, (hi - i) * 8);
				continue;
			}
			{
				const uint64_t *l = src + i, *le = src + mid;
				const uint64_t *r = src + mid, *re = src + hi;
				uint64_t *o = dst + i;

				for (;;) {
					if (cmp(l, r) <= 0) {
						*o++ = *l++;
						if (l == le) {
							while (r < re)
								*o++ = *r++;
							break;
						}
					} else {
						*o++ = *r++;
						if (r == re) {
							while (l < le)
								*o++ = *l++;
							break;
						}
					}
				}
			}
		}
		t = src;
		src = dst;
		dst = t;
	}
	if (src != base)
		memcpy(base, src, n * 8);
}

static void
msort_generic(char *base, char *tmp, size_t n, size_t sz, cmp_fn cmp)
{
	char *src = base, *dst = tmp;
	size_t i, j, width;

	for (i = 0; i < n; i += 8) {
		size_t end = i + 8 < n ? i + 8 : n;

		for (j = i + 1; j < end; j++) {
			size_t k = j;

			if (cmp(base + (k - 1) * sz, base + k * sz) > 0) {
				memcpy(tmp, base + k * sz, sz);
				do {
					memcpy(base + k * sz, base + (k - 1) * sz, sz);
					k--;
				} while (k > i && cmp(base + (k - 1) * sz, tmp) > 0);
				memcpy(base + k * sz, tmp, sz);
			}
		}
	}
	for (width = 8; width < n; width <<= 1) {
		char *t;

		for (i = 0; i < n; i += width << 1) {
			size_t mid = i + width;
			size_t hi = i + (width << 1);

			if (mid >= n) {
				memcpy(dst + i * sz, src + i * sz, (n - i) * sz);
				break;
			}
			if (hi > n)
				hi = n;
			if (cmp(src + (mid - 1) * sz, src + mid * sz) <= 0) {
				memcpy(dst + i * sz, src + i * sz, (hi - i) * sz);
				continue;
			}
			{
				const char *l = src + i * sz, *le = src + mid * sz;
				const char *r = src + mid * sz, *re = src + hi * sz;
				char *o = dst + i * sz;

				for (;;) {
					if (cmp(l, r) <= 0) {
						memcpy(o, l, sz);
						o += sz;
						l += sz;
						if (l == le) {
							memcpy(o, r, (size_t)(re - r));
							break;
						}
					} else {
						memcpy(o, r, sz);
						o += sz;
						r += sz;
						if (r == re) {
							memcpy(o, l, (size_t)(le - l));
							break;
						}
					}
				}
			}
		}
		t = src;
		src = dst;
		dst = t;
	}
	if (src != base)
		memcpy(base, src, n * sz);
}

void
qsort(void *base, size_t n, size_t sz, int (*cmp)(const void *, const void *))
{
	uint64_t sbuf[1024];
	char *tmp = NULL;
	size_t total, mapped = 0;

	if (n < 2 || sz == 0)
		return;
	if (n <= SIZE_MAX / sz) {
		total = n * sz;
		if (total <= sizeof sbuf) {
			tmp = (char *)sbuf;
		}
#ifdef __xspe_cc__
		else if (total <= ((size_t)1 << 30)) {
			size_t msz = (total + 4095u) & ~(size_t)4095u;
			long long addr = __xcc_sys(XCC_SYS_MMAP_EX, 0, (long long)msz, 3, 0x22, -1, 0);

			if (addr > 0) {
				tmp = (char *)(uintptr_t)addr;
				mapped = msz;
			}
		}
#endif
	}
	if (tmp != NULL) {
		if (sz == 4 && (((uintptr_t)base | (uintptr_t)tmp) & 3u) == 0)
			msort_u32((uint32_t *)base, (uint32_t *)tmp, n, cmp);
		else if (sz == 8 && (((uintptr_t)base | (uintptr_t)tmp) & 7u) == 0)
			msort_u64((uint64_t *)base, (uint64_t *)tmp, n, cmp);
		else
			msort_generic((char *)base, tmp, n, sz, cmp);
#ifdef __xspe_cc__
		if (mapped != 0)
			(void)__xcc_sys(XCC_SYS_MUNMAP_EX, (long long)(uintptr_t)tmp, (long long)mapped, 0, 0, 0, 0);
#endif
		return;
	}
	/* in-place SymMerge fallback when no scratch buffer is available */
	{
		char *b = base;
		size_t width, i, j;

		for (i = 0; i < n; i += 16) {
			size_t end = i + 16 < n ? i + 16 : n;

			for (j = i + 1; j < end; j++) {
				size_t k = j;

				while (k > i && cmp(b + (k - 1) * sz, b + k * sz) > 0) {
					swap_bytes(b + (k - 1) * sz, b + k * sz, sz);
					k--;
				}
			}
		}
		for (width = 16; width < n; width <<= 1)
			for (i = 0; i + width < n; i += width << 1)
				symmerge(b, i, i + width, i + (width << 1) < n ? i + (width << 1) : n, sz, cmp);
	}
}

void *
bsearch(const void *k, const void *base, size_t n, size_t sz,
    int (*cmp)(const void *, const void *))
{
	const char *b = base;

	while (n > 0) {
		size_t half = n >> 1;
		const char *m = b + half * sz;
		int c = cmp(k, m);

		if (c == 0)
			return (void *)m;
		if (c > 0) {
			b = m + sz;
			n -= half + 1;
		} else {
			n = half;
		}
	}
	return NULL;
}
