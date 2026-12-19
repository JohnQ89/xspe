/* start_dispatch.c - verify _start load-time CPU feature dispatch patching (CBCDISP1).
 * SPDX-License-Identifier: GPL-3.0-or-later */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "dispatch.h"

static volatile int resolver_calls = 0;
static volatile uint64_t resolver_seen_features = 0;

/* ---- Test 1: weak-link custom resolver (CBC_DISPATCH_RESOLVER) ---- */
int hot_kernel_sw(int x)     { return (1000 << 12) + x * 3 + 1; }
int hot_kernel_sse42(int x)  { return (2000 << 12) + x * 3 + 1; }
int hot_kernel_avx2(int x)   { return (3000 << 12) + x * 3 + 1; }
int hot_kernel_avx512(int x) { return (4000 << 12) + x * 3 + 1; }
__attribute__((weak)) int hot_kernel(int x) { return -999 - x; }

cbc_dispatch_fn_t hot_kernel_resolve(uint64_t feat)
{
	resolver_calls++;
	resolver_seen_features = feat;
	if (feat & CBC_CPU_X86_AVX512F)
		return (cbc_dispatch_fn_t)hot_kernel_avx512;
	if (feat & CBC_CPU_X86_AVX2)
		return (cbc_dispatch_fn_t)hot_kernel_avx2;
	if (feat & CBC_CPU_X86_SSE4_2)
		return (cbc_dispatch_fn_t)hot_kernel_sse42;
	return (cbc_dispatch_fn_t)hot_kernel_sw;
}

int (*hot_kernel_slot)(int) = 0;
CBC_DISPATCH_RESOLVER(hot_kernel_disp, hot_kernel, hot_kernel_resolve, &hot_kernel_slot);

/* ---- Test 2: declarative multi-tier table (CBC_DISPATCH_TIERS) ---- */
int tier_kernel_sw(int x)     { return 10 + x; }
int tier_kernel_sse42(int x)  { return 20 + x; }
int tier_kernel_avx2(int x)   { return 30 + x; }
int tier_kernel_avx512(int x) { return 40 + x; }
int tier_kernel(int x)        { return -777 - x; }

static const struct cbc_dispatch_tier tier_table[4] = {
	{ CBC_CPU_X86_AVX512F, (cbc_dispatch_fn_t)tier_kernel_avx512 },
	{ CBC_CPU_X86_AVX2,    (cbc_dispatch_fn_t)tier_kernel_avx2 },
	{ CBC_CPU_X86_SSE4_2,  (cbc_dispatch_fn_t)tier_kernel_sse42 },
	{ 0ull,                (cbc_dispatch_fn_t)tier_kernel_sw },
};

int (*tier_kernel_slot)(int) = 0;
CBC_DISPATCH_TIERS(tier_kernel_disp, tier_kernel, tier_table, 4, &tier_kernel_slot);

/* ---- Test 3: self-fallback (winner == target must not self-jump) ---- */
int self_kernel(int x) { return x + 42; }
static const struct cbc_dispatch_tier self_table[1] = {
	{ 0ull, (cbc_dispatch_fn_t)self_kernel },
};
CBC_DISPATCH_TIERS(self_kernel_disp, self_kernel, self_table, 1, 0);

static const char *tier_name(uint64_t feat)
{
	if (feat & CBC_CPU_X86_AVX512F)
		return "avx512";
	if (feat & CBC_CPU_X86_AVX2)
		return "avx2";
	if (feat & CBC_CPU_X86_SSE4_2)
		return "sse42";
	return "sw";
}

static int expected_hot_tag(uint64_t feat)
{
	if (feat & CBC_CPU_X86_AVX512F)
		return 4000;
	if (feat & CBC_CPU_X86_AVX2)
		return 3000;
	if (feat & CBC_CPU_X86_SSE4_2)
		return 2000;
	return 1000;
}

static int expected_tier_base(uint64_t feat)
{
	if (feat & CBC_CPU_X86_AVX512F)
		return 40;
	if (feat & CBC_CPU_X86_AVX2)
		return 30;
	if (feat & CBC_CPU_X86_SSE4_2)
		return 20;
	return 10;
}

int main(int argc, char **argv)
{
	uint64_t feat;
	int i, hot_tag, tier_base;
	int64_t hot_sum = 0, hot_expect = 0;
	int64_t tier_sum = 0, tier_expect = 0;
	int (*volatile hot_fp)(int) = hot_kernel;
	int (*volatile tier_fp)(int) = tier_kernel;

	/* Verify _start stripped --cbcaot-cpu-* flags and preserved user args */
	for (i = 1; i < argc; i++) {
		if (strncmp(argv[i], "--cbcaot-cpu-", 13) == 0) {
			fprintf(stderr, "FAIL: runtime flag leaked to argv[%d]: %s\n", i, argv[i]);
			return 1;
		}
	}

	/* Verify resolver executed ONCE inside _start BEFORE first call in main() */
	if (resolver_calls != 1) {
		fprintf(stderr, "FAIL: resolver_calls=%d before main calls (expected 1)\n", resolver_calls);
		return 2;
	}
	if ((hot_kernel_disp.flags & CBC_DISPATCH_FLAG_RESOLVED) == 0 ||
	    (tier_kernel_disp.flags & CBC_DISPATCH_FLAG_RESOLVED) == 0 ||
	    (self_kernel_disp.flags & CBC_DISPATCH_FLAG_RESOLVED) == 0) {
		fprintf(stderr, "FAIL: descriptor RESOLVED flag missing\n");
		return 3;
	}
	feat = hot_kernel_disp.resolved_features;
	if (feat != resolver_seen_features || feat != tier_kernel_disp.resolved_features) {
		fprintf(stderr, "FAIL: inconsistent resolved features\n");
		return 4;
	}
	if (!hot_kernel_slot || (cbc_dispatch_fn_t)hot_kernel_slot != hot_kernel_disp.resolved_fn) {
		fprintf(stderr, "FAIL: hot_kernel_slot mismatch\n");
		return 5;
	}
	if (!tier_kernel_slot || (cbc_dispatch_fn_t)tier_kernel_slot != tier_kernel_disp.resolved_fn) {
		fprintf(stderr, "FAIL: tier_kernel_slot mismatch\n");
		return 6;
	}

	/* Optional user argument: expected tier name */
	if (argc >= 2 && strcmp(argv[1], "native") != 0) {
		const char *got = tier_name(feat);
		if (strcmp(got, argv[1]) != 0) {
			fprintf(stderr, "FAIL: expected tier '%s', got '%s' (feat=0x%llx)\n",
				argv[1], got, (unsigned long long)feat);
			return 7;
		}
	}

	hot_tag = expected_hot_tag(feat);
	tier_base = expected_tier_base(feat);

	/* 100,000 direct calls to patched targets: zero runtime resolver re-entry */
	for (i = 0; i < 100000; i++) {
		int x = i & 255;
		hot_sum += hot_kernel(x);
		hot_expect += (hot_tag << 12) + x * 3 + 1;
		tier_sum += tier_kernel(x);
		tier_expect += tier_base + x;
	}
	if (hot_sum != hot_expect) {
		fprintf(stderr, "FAIL: hot_sum=%lld != %lld\n",
			(long long)hot_sum, (long long)hot_expect);
		return 8;
	}
	if (tier_sum != tier_expect) {
		fprintf(stderr, "FAIL: tier_sum=%lld != %lld\n",
			(long long)tier_sum, (long long)tier_expect);
		return 9;
	}

	/* Indirect function pointer calls (via patched cbc_aot_table) & slot_ptr calls */
	if (hot_fp(17) != (hot_tag << 12) + 52 || hot_kernel_slot(17) != (hot_tag << 12) + 52) {
		fprintf(stderr, "FAIL: indirect hot_kernel call mismatch\n");
		return 10;
	}
	if (tier_fp(17) != tier_base + 17 || tier_kernel_slot(17) != tier_base + 17) {
		fprintf(stderr, "FAIL: indirect tier_kernel call mismatch\n");
		return 11;
	}

	/* Self-fallback check */
	if (self_kernel(7) != 49) {
		fprintf(stderr, "FAIL: self_kernel(7)=%d (expected 49)\n", self_kernel(7));
		return 12;
	}

	/* Resolver must still have been called exactly ONCE */
	if (resolver_calls != 1) {
		fprintf(stderr, "FAIL: resolver_calls=%d after 100000 calls (expected 1)\n", resolver_calls);
		return 13;
	}

	printf("ok tier=%s resolver_calls=%d iters=100000 feat=0x%llx\n",
	       tier_name(feat), resolver_calls, (unsigned long long)feat);
	return 0;
}
