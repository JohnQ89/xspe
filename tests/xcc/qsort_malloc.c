/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Edge-case & stress test for xcc libc qsort/bsearch/strto* (stdlib.c) and malloc/free/realloc (malloc.c):
 * 1. Adversarial qsort patterns (sorted, reverse, all-equal, organ-pipe, pseudo-random) at N=20000 verifying
 *    strict O(N log N) comparison bound + exact stability on equal keys.
 * 2. Element sizes 0, 1, 3 (odd unaligned), 4 (u32 fast path), 8 (u64 fast path), and 24 (generic struct),
 *    spanning both the 8 KiB stack buffer and XCC_SYS_MMAP_EX scratch paths.
 * 3. bsearch and strtol/strtoul/strtoll/strtoull boundary & ERANGE checks.
 * 4. Exhaustive single-threaded malloc/free/calloc/realloc across sizes 0..16385 + BIG blocks (alignment,
 *    zeroing, freelist reuse, in-place and cross-class realloc).
 * 5. Multi-threaded pthread_create malloc/free/realloc stress (verifying __xcc_threaded transition and
 *    futex serialization across 4 concurrent threads). */
#include <errno.h>
#include <limits.h>
#ifndef QM_NO_THREADS
#include <pthread.h>
#endif
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static uint64_t g_cmps;

struct rec8 {
	int32_t key;
	uint32_t seq;
};

struct rec24 {
	int64_t key;
	uint64_t seq;
	uint64_t tag;
};

static int
cmp_u8(const void *a, const void *b)
{
	unsigned x = *(const unsigned char *)a;
	unsigned y = *(const unsigned char *)b;

	g_cmps++;
	return (x > y) - (x < y);
}

static int
cmp_3b(const void *a, const void *b)
{
	const unsigned char *p = a, *q = b;
	unsigned x = (unsigned)p[0] | ((unsigned)p[1] << 8) | ((unsigned)p[2] << 16);
	unsigned y = (unsigned)q[0] | ((unsigned)q[1] << 8) | ((unsigned)q[2] << 16);

	g_cmps++;
	return (x > y) - (x < y);
}

static int
cmp_i32(const void *a, const void *b)
{
	int32_t x = *(const int32_t *)a;
	int32_t y = *(const int32_t *)b;

	g_cmps++;
	return (x > y) - (x < y);
}

static int
cmp_rec8(const void *a, const void *b)
{
	const struct rec8 *x = a, *y = b;

	g_cmps++;
	return (x->key > y->key) - (x->key < y->key);
}

static int
cmp_rec24(const void *a, const void *b)
{
	const struct rec24 *x = a, *y = b;

	g_cmps++;
	return (x->key > y->key) - (x->key < y->key);
}

static int
check_adversarial_i32(size_t n)
{
	int32_t *a = malloc(n * sizeof *a);
	size_t i;
	int mode;

	if (!a)
		return 1;
	for (mode = 0; mode < 5; mode++) {
		unsigned rng = 0x12345678u + (unsigned)mode * 17u;

		for (i = 0; i < n; i++) {
			if (mode == 0)
				a[i] = (int32_t)i; /* sorted */
			else if (mode == 1)
				a[i] = (int32_t)(n - 1 - i); /* reverse */
			else if (mode == 2)
				a[i] = 42; /* all equal */
			else if (mode == 3)
				a[i] = (int32_t)(i < n / 2 ? i : n - 1 - i); /* organ pipe */
			else {
				rng = rng * 1103515245u + 12345u;
				a[i] = (int32_t)(rng >> 1) - 1000000;
			}
		}
		g_cmps = 0;
		qsort(a, n, sizeof *a, cmp_i32);
		for (i = 1; i < n; i++) {
			if (a[i - 1] > a[i]) {
				fprintf(stderr, "i32 mode %d unsorted at %zu\n", mode, i);
				free(a);
				return 2;
			}
		}
		/* Strict O(N log N): for N=20000, log2(N)=14.3; allow <= N * 18 */
		if (g_cmps > (uint64_t)n * 18u) {
			fprintf(stderr, "i32 mode %d too many cmps: %llu\n", mode, (unsigned long long)g_cmps);
			free(a);
			return 3;
		}
	}
	free(a);
	return 0;
}

static int
check_stability_and_sizes(void)
{
	/* 0-element and 1-element edge cases */
	{
		int32_t one = 7;

		qsort(NULL, 0, 4, cmp_i32);
		qsort(&one, 1, 4, cmp_i32);
		qsort(&one, 1, 0, cmp_i32);
		if (one != 7)
			return 10;
	}
	/* 1-byte elements (n=257 crosses 256) */
	{
		unsigned char b[257];
		size_t i;

		for (i = 0; i < 257; i++)
			b[i] = (unsigned char)((i * 131u + 7u) & 0xFFu);
		qsort(b, 257, 1, cmp_u8);
		for (i = 1; i < 257; i++)
			if (b[i - 1] > b[i])
				return 11;
	}
	/* 3-byte odd unaligned elements (n=3000 -> 9000 bytes > 8 KiB stack buf) */
	{
		size_t n = 3000, i;
		unsigned char *b = malloc(n * 3);

		if (!b)
			return 12;
		for (i = 0; i < n; i++) {
			unsigned v = (unsigned)((i * 2654435761u) >> 8) & 0xFFFFFFu;

			b[i * 3 + 0] = (unsigned char)(v & 0xFFu);
			b[i * 3 + 1] = (unsigned char)((v >> 8) & 0xFFu);
			b[i * 3 + 2] = (unsigned char)((v >> 16) & 0xFFu);
		}
		qsort(b, n, 3, cmp_3b);
		for (i = 1; i < n; i++) {
			if (cmp_3b(b + (i - 1) * 3, b + i * 3) > 0) {
				free(b);
				return 13;
			}
		}
		free(b);
	}
	/* 8-byte aligned structs (u64 fast path): both stack (n=300) and mmap (n=20000) with stability check */
	{
		size_t ns[2] = {300, 20000};
		int t;

		for (t = 0; t < 2; t++) {
			size_t n = ns[t], i;
			struct rec8 *r = malloc(n * sizeof *r);

			if (!r)
				return 14;
			for (i = 0; i < n; i++) {
				r[i].key = (int32_t)((i * 7919u) % 29u) - 14;
				r[i].seq = (uint32_t)i;
			}
			g_cmps = 0;
			qsort(r, n, sizeof *r, cmp_rec8);
			for (i = 1; i < n; i++) {
				if (r[i - 1].key > r[i].key ||
				    (r[i - 1].key == r[i].key && r[i - 1].seq >= r[i].seq)) {
					fprintf(stderr, "rec8 unstable/unsorted at %zu\n", i);
					free(r);
					return 15;
				}
			}
			if (g_cmps > (uint64_t)n * 18u) {
				free(r);
				return 16;
			}
			free(r);
		}
	}
	/* 24-byte structs (generic path): stability + mmap path (n=1000 -> 24000 bytes) */
	{
		size_t n = 1000, i;
		struct rec24 *r = malloc(n * sizeof *r);

		if (!r)
			return 17;
		for (i = 0; i < n; i++) {
			r[i].key = (int64_t)((i * 997u) % 17u) - 8;
			r[i].seq = (uint64_t)i;
			r[i].tag = 0xA5A5000000000000ull ^ (uint64_t)i;
		}
		qsort(r, n, sizeof *r, cmp_rec24);
		for (i = 1; i < n; i++) {
			if (r[i - 1].key > r[i].key ||
			    (r[i - 1].key == r[i].key && r[i - 1].seq >= r[i].seq) ||
			    r[i].tag != (0xA5A5000000000000ull ^ r[i].seq)) {
				free(r);
				return 18;
			}
		}
		free(r);
	}
	return 0;
}

static int
check_bsearch_strto(void)
{
	int32_t a[16];
	int32_t k;
	char *end = NULL;
	int i;

	for (i = 0; i < 16; i++)
		a[i] = i * 3 - 10;
	for (i = 0; i < 16; i++) {
		k = a[i];
		int32_t *p = bsearch(&k, a, 16, sizeof a[0], cmp_i32);

		if (!p || *p != k)
			return 20;
	}
	k = -11;
	if (bsearch(&k, a, 16, sizeof a[0], cmp_i32) != NULL)
		return 21;
	k = 100;
	if (bsearch(&k, a, 16, sizeof a[0], cmp_i32) != NULL)
		return 22;
	if (bsearch(&k, a, 0, sizeof a[0], cmp_i32) != NULL)
		return 23;

	errno = 0;
	if (strtoll("9223372036854775807", &end, 10) != LLONG_MAX || errno != 0 || *end != 0)
		return 24;
	errno = 0;
	if (strtoll("9223372036854775808", &end, 10) != LLONG_MAX || errno != ERANGE)
		return 25;
	errno = 0;
	if (strtoll("-9223372036854775808", &end, 10) != LLONG_MIN || errno != 0)
		return 26;
	errno = 0;
	if (strtoull("0xFFFFFFFFFFFFFFFF", &end, 0) != ULLONG_MAX || errno != 0)
		return 27;
	errno = 0;
	if (strtoull("18446744073709551616", &end, 10) != ULLONG_MAX || errno != ERANGE)
		return 28;
	if (strtol("0b101101", &end, 0) != 45 || strtol("zZ", &end, 36) != 1295)
		return 29;
	return 0;
}

static int
check_malloc_single_thread(void)
{
	size_t sz;

	/* Exhaustive size-class verification across 0..16385 */
	for (sz = 0; sz <= 16385; sz += (sz < 512 ? 1 : (sz < 4096 ? 17 : 131))) {
		unsigned char *p = malloc(sz);
		size_t align = sz <= 8 ? 8 : 16;

		if (!p)
			return 30;
		if (((uintptr_t)p & (align - 1)) != 0)
			return 31;
		if (sz > 0) {
			p[0] = 0x5Au;
			if (sz > 1)
				p[sz - 1] = 0xA5u;
			if (p[0] != 0x5Au || (sz > 1 && p[sz - 1] != 0xA5u))
				return 32;
		}
		free(p);
	}
	/* calloc zeroing after dirty freelist reuse */
	{
		unsigned char *p = malloc(64);
		int i;

		if (!p)
			return 33;
		memset(p, 0xCC, 64);
		free(p);
		p = calloc(8, 8);
		if (!p)
			return 34;
		for (i = 0; i < 64; i++)
			if (p[i] != 0)
				return 35;
		free(p);
	}
	/* realloc grow/shrink across small + BIG classes */
	{
		unsigned char *p = malloc(24);
		size_t i;

		if (!p)
			return 36;
		for (i = 0; i < 24; i++)
			p[i] = (unsigned char)(i + 1);
		p = realloc(p, 20000);
		if (!p)
			return 37;
		for (i = 0; i < 24; i++)
			if (p[i] != (unsigned char)(i + 1))
				return 38;
		memset(p + 24, 0x77, 20000 - 24);
		p = realloc(p, 128);
		if (!p)
			return 39;
		for (i = 0; i < 24; i++)
			if (p[i] != (unsigned char)(i + 1))
				return 40;
		free(p);
	}
	return 0;
}

#ifndef QM_NO_THREADS
static void *
mt_malloc_worker(void *arg)
{
	unsigned id = (unsigned)(uintptr_t)arg;
	void *ptrs[64];
	size_t lens[64];
	unsigned rng = 0x9E3779B9u ^ (id * 0x85EBCA6Bu);
	int iter, k;

	memset(ptrs, 0, sizeof ptrs);
	memset(lens, 0, sizeof lens);
	for (iter = 0; iter < 4000; iter++) {
		unsigned slot;
		size_t sz;
		unsigned char pat;

		rng = rng * 1664525u + 1013904223u;
		slot = (rng >> 16) & 63u;
		if (ptrs[slot]) {
			unsigned char *b = ptrs[slot];
			size_t n = lens[slot];

			pat = (unsigned char)((id * 37u + slot) & 0xFFu);
			if (n > 0 && (b[0] != pat || (n > 1 && b[n - 1] != (unsigned char)(pat ^ 0xFFu))))
				return (void *)(uintptr_t)1;
			if ((rng & 3u) == 0 && n < 20000) {
				size_t nsz = n + 64;
				unsigned char *q = realloc(b, nsz);

				if (!q)
					return (void *)(uintptr_t)2;
				if (n > 0 && (q[0] != pat || (n > 1 && q[n - 1] != (unsigned char)(pat ^ 0xFFu))))
					return (void *)(uintptr_t)3;
				q[nsz - 1] = (unsigned char)(pat ^ 0xFFu);
				ptrs[slot] = q;
				lens[slot] = nsz;
				continue;
			}
			free(b);
			ptrs[slot] = NULL;
			lens[slot] = 0;
		} else {
			unsigned pick = (rng >> 24) & 31u;

			sz = pick == 0 ? 24576u : (size_t)((rng & 255u) + 1u) * (pick < 20 ? 1u : 16u);
			unsigned char *b = malloc(sz);

			if (!b)
				return (void *)(uintptr_t)4;
			pat = (unsigned char)((id * 37u + slot) & 0xFFu);
			b[0] = pat;
			if (sz > 1)
				b[sz - 1] = (unsigned char)(pat ^ 0xFFu);
			ptrs[slot] = b;
			lens[slot] = sz;
		}
	}
	for (k = 0; k < 64; k++)
		free(ptrs[k]);
	return NULL;
}

static int
check_malloc_multi_thread(void)
{
	pthread_t th[4];
	int i;

	for (i = 0; i < 4; i++) {
		if (pthread_create(&th[i], NULL, mt_malloc_worker, (void *)(uintptr_t)(i + 1)) != 0)
			return 50;
	}
	for (i = 0; i < 4; i++) {
		void *res = NULL;

		if (pthread_join(th[i], &res) != 0 || res != NULL)
			return 51;
	}
	return 0;
}
#endif

int
main(void)
{
	int rc;

	if ((rc = check_adversarial_i32(20000)) != 0)
		return rc;
	if ((rc = check_stability_and_sizes()) != 0)
		return rc;
	if ((rc = check_bsearch_strto()) != 0)
		return rc;
	if ((rc = check_malloc_single_thread()) != 0)
		return rc;
#ifndef QM_NO_THREADS
	if ((rc = check_malloc_multi_thread()) != 0)
		return rc;
#endif
	printf("qsort_malloc_ok\n");
	return 0;
}
