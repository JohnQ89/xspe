/* runtime_dispatch.c - cross-platform CBCDISP1 verification for runtime.c (cbcaot_rt & cbcaot_lib).
 * SPDX-License-Identifier: GPL-3.0-or-later */
#include <stdint.h>
#include <string.h>
#include "dispatch.h"

#ifdef RUNTIME_DISPATCH_STANDALONE
#include <stdio.h>
#endif

static volatile int resolver_calls = 0;
static volatile uint64_t resolver_seen_features = 0;

/* ---- Weak-link custom resolver (CBC_DISPATCH_RESOLVER) ---- */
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

/* ---- Declarative multi-tier table (CBC_DISPATCH_TIERS) ---- */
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

/* ---- Self-fallback (winner == target must not self-jump) ---- */
int self_kernel(int x) { return x + 42; }
static const struct cbc_dispatch_tier self_table[1] = {
	{ 0ull, (cbc_dispatch_fn_t)self_kernel },
};
CBC_DISPATCH_TIERS(self_kernel_disp, self_kernel, self_table, 1, 0);

static int tier_id_of(uint64_t feat)
{
	if (feat & CBC_CPU_X86_AVX512F)
		return 4;
	if (feat & CBC_CPU_X86_AVX2)
		return 3;
	if (feat & CBC_CPU_X86_SSE4_2)
		return 2;
	return 1;
}

int cbc_get_resolver_calls(void) { return resolver_calls; }
uint64_t cbc_get_resolved_features(void) { return hot_kernel_disp.resolved_features; }

int cbc_verify_dispatch(int want_tier)
{
	uint64_t feat;
	int i, tid, hot_tag, tier_base;
	int64_t hot_sum = 0, hot_expect = 0;
	int64_t tier_sum = 0, tier_expect = 0;
	int (*volatile hot_fp)(int) = hot_kernel;
	int (*volatile tier_fp)(int) = tier_kernel;

	if (resolver_calls != 1)
		return 2;
	if ((hot_kernel_disp.flags & CBC_DISPATCH_FLAG_RESOLVED) == 0 ||
	    (tier_kernel_disp.flags & CBC_DISPATCH_FLAG_RESOLVED) == 0 ||
	    (self_kernel_disp.flags & CBC_DISPATCH_FLAG_RESOLVED) == 0)
		return 3;
	feat = hot_kernel_disp.resolved_features;
	if (feat != resolver_seen_features || feat != tier_kernel_disp.resolved_features)
		return 4;
	if (!hot_kernel_slot || (cbc_dispatch_fn_t)hot_kernel_slot != hot_kernel_disp.resolved_fn)
		return 5;
	if (!tier_kernel_slot || (cbc_dispatch_fn_t)tier_kernel_slot != tier_kernel_disp.resolved_fn)
		return 6;

	tid = tier_id_of(feat);
	if (want_tier > 0 && tid != want_tier)
		return 7;

	hot_tag = tid * 1000;
	tier_base = tid * 10;

	for (i = 0; i < 100000; i++) {
		int x = i & 255;
		hot_sum += hot_kernel(x);
		hot_expect += (hot_tag << 12) + x * 3 + 1;
		tier_sum += tier_kernel(x);
		tier_expect += tier_base + x;
	}
	if (hot_sum != hot_expect)
		return 8;
	if (tier_sum != tier_expect)
		return 9;
	if (hot_fp(17) != (hot_tag << 12) + 52 || hot_kernel_slot(17) != (hot_tag << 12) + 52)
		return 10;
	if (tier_fp(17) != tier_base + 17 || tier_kernel_slot(17) != tier_base + 17)
		return 11;
	if (self_kernel(7) != 49)
		return 12;
	if (resolver_calls != 1)
		return 13;
	return 0;
}

#ifdef RUNTIME_DISPATCH_STANDALONE
static const char *tier_name_of(int tid)
{
	if (tid == 4) return "avx512";
	if (tid == 3) return "avx2";
	if (tid == 2) return "sse42";
	return "sw";
}

static int parse_tier_arg(const char *s)
{
	if (strcmp(s, "sw") == 0) return 1;
	if (strcmp(s, "sse42") == 0) return 2;
	if (strcmp(s, "avx2") == 0) return 3;
	if (strcmp(s, "avx512") == 0) return 4;
	return 0;
}

int main(int argc, char **argv)
{
	int i, want = 0, rc;
	uint64_t feat;

	for (i = 1; i < argc; i++) {
		if (strncmp(argv[i], "--cbcaot-cpu-", 13) == 0)
			continue;
		want = parse_tier_arg(argv[i]);
	}
	rc = cbc_verify_dispatch(want);
	if (rc != 0) {
		fprintf(stderr, "FAIL: cbc_verify_dispatch returned %d\n", rc);
		return rc;
	}
	feat = cbc_get_resolved_features();
	printf("ok mode=rt tier=%s resolver_calls=%d iters=100000 feat=0x%llx\n",
	       tier_name_of(tier_id_of(feat)), cbc_get_resolver_calls(), (unsigned long long)feat);
	return 0;
}
#endif
