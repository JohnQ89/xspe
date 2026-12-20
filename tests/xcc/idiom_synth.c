/* idiom_synth.c - verify declarative pure-Lisp loop-idiom synthesis on plain C byte loops.
 * SPDX-License-Identifier: GPL-3.0-or-later */
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

/* ---- Plain byte-at-a-time C loops (target of cbcaot idiom synthesizer) ---- */
__attribute__((noinline))
static void
plain_copy_idx(unsigned char *d, const unsigned char *s, size_t n)
{
	for (size_t i = 0; i < n; i++)
		d[i] = s[i];
}

__attribute__((noinline))
static size_t
plain_copy_ptr(unsigned char *d, const unsigned char *s, size_t n)
{
	while (n--)
		*d++ = *s++;
	return n; /* must be (size_t)-1 even when entry n == 0 */
}

__attribute__((noinline))
static void
plain_fill_idx(unsigned char *d, unsigned char v, size_t n)
{
	for (size_t i = 0; i < n; i++)
		d[i] = v;
}

__attribute__((noinline))
static size_t
plain_fill_ptr(unsigned char *d, unsigned char v, size_t n)
{
	while (n--)
		*d++ = v;
	return n;
}

__attribute__((noinline))
static size_t
plain_strlen_idx(const char *s)
{
	size_t i = 0;

	while (s[i] != 0)
		i++;
	return i;
}

__attribute__((noinline))
static size_t
plain_strlen_ptr(const char *s)
{
	const char *p = s;

	while (*p)
		p++;
	return (size_t)(p - s);
}

__attribute__((noinline))
static const unsigned char *
plain_memchr_idx(const unsigned char *s, unsigned char c, size_t n)
{
	for (size_t i = 0; i < n; i++)
		if (s[i] == c)
			return s + i;
	return 0;
}

/* ---- Scalar reference loops (blocked from idiom synthesis by extra accumulator) ---- */
static unsigned
scalar_copy_ref(unsigned char *d, const unsigned char *s, size_t n)
{
	unsigned acc = 0;

	for (size_t i = 0; i < n; i++) {
		unsigned char b = s[i];
		d[i] = b;
		acc += b;
	}
	return acc;
}

static unsigned
scalar_fill_ref(unsigned char *d, unsigned char v, size_t n)
{
	unsigned acc = 0;

	for (size_t i = 0; i < n; i++) {
		d[i] = v;
		acc += i;
	}
	return acc;
}

static double
now_ms(void)
{
	struct timespec ts;

	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (double)ts.tv_sec * 1000.0 + (double)ts.tv_nsec / 1e6;
}

int
main(int argc, char **argv)
{
	static const size_t sizes[] = {
		0, 1, 2, 3, 7, 8, 15, 16, 17, 31, 32, 33, 63, 64, 65, 95, 127, 128, 129, 255, 513, 1024, 4096
	};
	static const size_t overlaps[] = { 0, 1, 2, 3, 7, 15, 16, 17, 31, 32, 33, 63, 64, 65 };
	unsigned char *src = malloc(4352);
	unsigned char *dst = malloc(4352);
	unsigned char *ref = malloc(4352);
	size_t i, si, off, oi;

	if (!src || !dst || !ref)
		return 99;

	for (i = 0; i < 4352; i++)
		src[i] = (unsigned char)((i * 41 + 17) & 0xFF);

	/* 1. Copy (indexed & pointer) across lengths 0..4096 and alignments 0..31 */
	for (si = 0; si < sizeof sizes / sizeof sizes[0]; si++) {
		size_t n = sizes[si];
		size_t doff = (si * 5) & 31;
		size_t soff = (si * 7) & 31;

		for (i = 0; i < 4352; i++)
			dst[i] = 0xAA;
		plain_copy_idx(dst + 64 + doff, src + 64 + soff, n);
		for (i = 0; i < 64 + doff; i++)
			if (dst[i] != 0xAA) return 1;
		for (i = 0; i < n; i++)
			if (dst[64 + doff + i] != src[64 + soff + i]) return 2;
		for (i = 64 + doff + n; i < 4352; i++)
			if (dst[i] != 0xAA) return 3;

		for (i = 0; i < 4352; i++)
			dst[i] = 0x55;
		if (plain_copy_ptr(dst + 64 + doff, src + 64 + soff, n) != (size_t)-1)
			return 4;
		for (i = 0; i < n; i++)
			if (dst[64 + doff + i] != src[64 + soff + i]) return 5;
		for (i = 64 + doff + n; i < 4352; i++)
			if (dst[i] != 0x55) return 6;
	}

	/* 2. Overlap / alias soundness torture test: d = s + k (repeating!) and d = s - k */
	for (oi = 0; oi < sizeof overlaps / sizeof overlaps[0]; oi++) {
		size_t k = overlaps[oi];
		size_t n = 257;

		/* Forward overlap: dst = buf + k, src = buf (MUST match byte-by-byte scalar!) */
		for (i = 0; i < 512; i++)
			dst[i] = ref[i] = (unsigned char)((i * 29 + 3) & 0xFF);
		scalar_copy_ref(ref + 64 + k, ref + 64, n);
		plain_copy_idx(dst + 64 + k, dst + 64, n);
		for (i = 0; i < 512; i++)
			if (dst[i] != ref[i]) return 10;

		for (i = 0; i < 512; i++)
			dst[i] = (unsigned char)((i * 29 + 3) & 0xFF);
		plain_copy_ptr(dst + 64 + k, dst + 64, n);
		for (i = 0; i < 512; i++)
			if (dst[i] != ref[i]) return 11;

		/* Backward overlap: dst = buf, src = buf + k */
		for (i = 0; i < 512; i++)
			dst[i] = ref[i] = (unsigned char)((i * 31 + 9) & 0xFF);
		scalar_copy_ref(ref + 64, ref + 64 + k, n);
		plain_copy_idx(dst + 64, dst + 64 + k, n);
		for (i = 0; i < 512; i++)
			if (dst[i] != ref[i]) return 12;
	}

	/* 3. Fill (indexed & pointer) across lengths 0..4096 and alignments 0..31 */
	for (si = 0; si < sizeof sizes / sizeof sizes[0]; si++) {
		size_t n = sizes[si];
		size_t doff = (si * 11) & 31;
		unsigned char fill = (unsigned char)(0x10 + si * 9);
		unsigned char guard = (unsigned char)(fill ^ 0xFF);

		for (i = 0; i < 4352; i++)
			dst[i] = guard;
		plain_fill_idx(dst + 64 + doff, fill, n);
		for (i = 0; i < 64 + doff; i++)
			if (dst[i] != guard) return 20;
		for (i = 0; i < n; i++)
			if (dst[64 + doff + i] != fill) return 21;
		for (i = 64 + doff + n; i < 4352; i++)
			if (dst[i] != guard) return 22;

		for (i = 0; i < 4352; i++)
			dst[i] = guard;
		if (plain_fill_ptr(dst + 64 + doff, fill, n) != (size_t)-1)
			return 23;
		for (i = 0; i < n; i++)
			if (dst[64 + doff + i] != fill) return 24;
	}

	/* 4. Sentinel zero-scan (strlen idx & ptr) across all alignments 0..31 & lengths 0..4096 */
	for (off = 0; off < 32; off++) {
		for (si = 0; si < sizeof sizes / sizeof sizes[0]; si++) {
			size_t len = sizes[si];

			for (i = 0; i < len; i++)
				src[64 + off + i] = (unsigned char)(1 + ((i * 13) % 254));
			src[64 + off + len] = 0;
			if (plain_strlen_idx((const char *)(src + 64 + off)) != len)
				return 30;
			if (plain_strlen_ptr((const char *)(src + 64 + off)) != len)
				return 31;
		}
	}

	/* 5. Bounded byte-search (memchr idx) across alignments, hit positions, and not-found */
	for (si = 0; si < sizeof sizes / sizeof sizes[0]; si++) {
		size_t n = sizes[si];
		size_t off2 = (si * 3) & 31;

		for (i = 0; i < n; i++)
			src[64 + off2 + i] = 0x41;
		if (plain_memchr_idx(src + 64 + off2, 0x99, n) != 0)
			return 40;
		if (n > 0) {
			src[64 + off2 + n - 1] = 0x99;
			if (plain_memchr_idx(src + 64 + off2, 0x99, n) != src + 64 + off2 + n - 1)
				return 41;
			src[64 + off2 + (n / 2)] = 0x99;
			if (plain_memchr_idx(src + 64 + off2, 0x99, n) != src + 64 + off2 + (n / 2))
				return 42;
			src[64 + off2] = 0x99;
			if (plain_memchr_idx(src + 64 + off2, 0x99, n) != src + 64 + off2)
				return 43;
		}
	}

	free(src);
	free(dst);
	free(ref);

	/* 6. Speedup benchmark: synthesized plain byte loops vs scalar byte-at-a-time */
	if (argc >= 2 && argv[1][0] == 'b') {
		const size_t N = 1024 * 1024;
		unsigned char *a = malloc(N + 64);
		unsigned char *b = malloc(N + 64);
		volatile uint64_t sink = 0;
		double t0, t_sc_copy, t_id_copy, t_sc_fill, t_id_fill, t_id_strlen, t_id_memchr;

		plain_fill_idx(a, 0x5A, N);
		t0 = now_ms();
		for (int r = 0; r < 16; r++)
			sink += scalar_copy_ref(b, a, N);
		t_sc_copy = now_ms() - t0;

		t0 = now_ms();
		for (int r = 0; r < 16; r++) {
			plain_copy_idx(b, a, N);
			sink += b[r * 1024];
		}
		t_id_copy = now_ms() - t0;

		t0 = now_ms();
		for (int r = 0; r < 16; r++)
			sink += scalar_fill_ref(b, (unsigned char)(r + 1), N);
		t_sc_fill = now_ms() - t0;

		t0 = now_ms();
		for (int r = 0; r < 16; r++) {
			plain_fill_idx(b, (unsigned char)(r + 1), N);
			sink += b[r * 1024];
		}
		t_id_fill = now_ms() - t0;

		plain_fill_idx(a, 'x', N - 1);
		a[N - 1] = 0;
		t0 = now_ms();
		for (int r = 0; r < 16; r++)
			sink += plain_strlen_idx((const char *)a);
		t_id_strlen = now_ms() - t0;

		t0 = now_ms();
		for (int r = 0; r < 16; r++)
			sink += (uintptr_t)plain_memchr_idx(a, 0, N);
		t_id_memchr = now_ms() - t0;

		double sp_copy = t_sc_copy / (t_id_copy > 0.001 ? t_id_copy : 0.001);
		double sp_fill = t_sc_fill / (t_id_fill > 0.001 ? t_id_fill : 0.001);

		printf("bench copy=%.2f->%.2fms (%.1fx) fill=%.2f->%.2fms (%.1fx) strlen=%.2fms memchr=%.2fms sink=%llu\n",
		       t_sc_copy, t_id_copy, sp_copy,
		       t_sc_fill, t_id_fill, sp_fill,
		       t_id_strlen, t_id_memchr, (unsigned long long)sink);
		free(a);
		free(b);
		if (sp_copy < 5.0 || sp_fill < 5.0) {
			fprintf(stderr, "FAIL: idiom synthesis speedup too low (copy=%.1fx fill=%.1fx)\n",
				sp_copy, sp_fill);
			return 50;
		}
	}

	puts("idiom_synth ok");
	return 0;
}
