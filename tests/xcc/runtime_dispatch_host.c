/* runtime_dispatch_host.c - host side of xcc_runtime_dispatch (cbcaot_lib + runtime.c).
 * SPDX-License-Identifier: GPL-3.0-or-later */
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "dispatch.h"

extern int hot_kernel(int x);
extern int tier_kernel(int x);
extern int self_kernel(int x);
extern int cbc_get_resolver_calls(void);
extern uint64_t cbc_get_resolved_features(void);
extern int cbc_verify_dispatch(int want_tier);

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
	int i, want = 0, rc, tid, hot_tag, tier_base;
	uint64_t feat, host_feat;

	cbc_dispatch_set_args(&argc, argv);
	for (i = 1; i < argc; i++) {
		if (strncmp(argv[i], "--cbcaot-cpu-", 13) == 0) {
			fprintf(stderr, "FAIL: cbc_dispatch_set_args did not strip argv[%d]: %s\n", i, argv[i]);
			return 1;
		}
		want = parse_tier_arg(argv[i]);
	}

	rc = cbc_verify_dispatch(want);
	if (rc != 0) {
		fprintf(stderr, "FAIL: cbc_verify_dispatch returned %d\n", rc);
		return rc;
	}

	feat = cbc_get_resolved_features();
	host_feat = cbc_dispatch_host_features();
	if (feat != host_feat) {
		fprintf(stderr, "FAIL: host_feat=0x%" PRIx64 " != guest feat=0x%" PRIx64 "\n", host_feat, feat);
		return 14;
	}

	/* Direct host-to-CBC thunk calls must also enter the patched winning tier directly */
	tid = tier_id_of(feat);
	hot_tag = tid * 1000;
	tier_base = tid * 10;
	if (hot_kernel(17) != (hot_tag << 12) + 52) {
		fprintf(stderr, "FAIL: host thunk hot_kernel(17)=%d\n", hot_kernel(17));
		return 15;
	}
	if (tier_kernel(17) != tier_base + 17) {
		fprintf(stderr, "FAIL: host thunk tier_kernel(17)=%d\n", tier_kernel(17));
		return 16;
	}
	if (self_kernel(7) != 49) {
		fprintf(stderr, "FAIL: host thunk self_kernel(7)=%d\n", self_kernel(7));
		return 17;
	}
	if (cbc_get_resolver_calls() != 1) {
		fprintf(stderr, "FAIL: resolver_calls=%d after host thunks\n", cbc_get_resolver_calls());
		return 18;
	}

	printf("ok mode=lib tier=%s resolver_calls=%d iters=100000 feat=0x%" PRIx64 "\n",
	       tier_name_of(tid), cbc_get_resolver_calls(), feat);
	return 0;
}
