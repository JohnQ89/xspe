/* dispatch.h - load-time CPU feature dispatch descriptors resolved in _start (CBCDISP1).
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * Declares CBCDISP1 dispatch descriptors scanned once inside cbcaot_exe's _start
 * (linux_rt.c) after the CBC image maps and strictly before main() runs:
 *   - Declarative multi-tier dispatch (CBC_DISPATCH_TIERS): ordered (req_features, impl_fn)
 *     entries matched against startup CPUID+XGETBV (x86-64) or AT_HWCAP/AT_HWCAP2
 *     (AArch64, RISC-V 64).
 *   - Weak-link custom resolver (CBC_DISPATCH_RESOLVER): a resolver function invoked once
 *     in _start with the host CPU feature mask, returning the winning implementation.
 *
 * For each descriptor, _start patches both:
 *   1. The target function's native block entry in cbc_aot_text (W^X mprotect RW -> direct
 *      branch -> icache flush -> RX) so direct calls pay zero runtime CPUID/branch cost.
 *   2. cbc_aot_table[(target_pc - base)/8] so indirect calls and host thunks enter the
 *      winning implementation directly with zero trampoline hop.
 */
#ifndef CBCAOT_DISPATCH_H
#define CBCAOT_DISPATCH_H

#include <stdint.h>

#define CBC_DISPATCH_MAGIC0 0x3150534944434243ull /* "CBCDISP1" little-endian */
#define CBC_DISPATCH_MAGIC1 0x5245564C4F534552ull /* "RESOLVER" little-endian */
#define CBC_DISPATCH_VERSION 1u

#define CBC_DISPATCH_FLAG_RESOLVED 1u

/* x86-64 host feature bits (probed once via CPUID + XGETBV in _start) */
#define CBC_CPU_X86_SSE2     (1ull << 0)
#define CBC_CPU_X86_SSE3     (1ull << 1)
#define CBC_CPU_X86_SSSE3    (1ull << 2)
#define CBC_CPU_X86_SSE4_1   (1ull << 3)
#define CBC_CPU_X86_SSE4_2   (1ull << 4)
#define CBC_CPU_X86_POPCNT   (1ull << 5)
#define CBC_CPU_X86_AES      (1ull << 6)
#define CBC_CPU_X86_PCLMUL   (1ull << 7)
#define CBC_CPU_X86_AVX      (1ull << 8)
#define CBC_CPU_X86_AVX2     (1ull << 9)
#define CBC_CPU_X86_FMA      (1ull << 10)
#define CBC_CPU_X86_BMI1     (1ull << 11)
#define CBC_CPU_X86_BMI2     (1ull << 12)
#define CBC_CPU_X86_SHA      (1ull << 13)
#define CBC_CPU_X86_AVX512F  (1ull << 14)
#define CBC_CPU_X86_AVX512DQ (1ull << 15)
#define CBC_CPU_X86_AVX512BW (1ull << 16)
#define CBC_CPU_X86_AVX512VL (1ull << 17)
#define CBC_CPU_X86_VAES     (1ull << 18)
#define CBC_CPU_X86_VPCLMUL  (1ull << 19)

/* AArch64 host feature bits (probed once via AT_HWCAP / AT_HWCAP2 in _start) */
#define CBC_CPU_A64_ASIMD    (1ull << 32)
#define CBC_CPU_A64_AES      (1ull << 33)
#define CBC_CPU_A64_PMULL    (1ull << 34)
#define CBC_CPU_A64_SHA1     (1ull << 35)
#define CBC_CPU_A64_SHA2     (1ull << 36)
#define CBC_CPU_A64_CRC32    (1ull << 37)
#define CBC_CPU_A64_ATOMICS  (1ull << 38)
#define CBC_CPU_A64_SHA3     (1ull << 39)
#define CBC_CPU_A64_DOTPROD  (1ull << 40)
#define CBC_CPU_A64_SVE      (1ull << 41)
#define CBC_CPU_A64_SVE2     (1ull << 42)
#define CBC_CPU_A64_I8MM     (1ull << 43)

/* RISC-V 64 host feature bits (probed once via AT_HWCAP in _start) */
#define CBC_CPU_RV64_C       (1ull << 48)
#define CBC_CPU_RV64_V       (1ull << 49)

typedef void (*cbc_dispatch_fn_t)(void);
typedef cbc_dispatch_fn_t (*cbc_dispatch_resolver_t)(uint64_t cpu_features);

struct cbc_dispatch_tier {
	uint64_t req_features;
	cbc_dispatch_fn_t impl_fn;
};

struct cbc_dispatch_desc {
	uint64_t magic0;
	uint64_t magic1;
	uint32_t version;
	uint32_t flags;
	cbc_dispatch_fn_t target_fn;
	cbc_dispatch_resolver_t resolver_fn;
	const struct cbc_dispatch_tier *tiers;
	uint64_t ntiers;
	void *slot_ptr;
	cbc_dispatch_fn_t resolved_fn;
	uint64_t resolved_features;
	uint64_t reserved;
};

#define CBC_DISPATCH_TIERS(desc_name, target, tiers_arr, n_tiers, slot) \
	struct cbc_dispatch_desc desc_name = {                          \
		CBC_DISPATCH_MAGIC0,                                    \
		CBC_DISPATCH_MAGIC1,                                    \
		CBC_DISPATCH_VERSION,                                   \
		0u,                                                     \
		(cbc_dispatch_fn_t)(target),                            \
		(cbc_dispatch_resolver_t)0,                             \
		(tiers_arr),                                            \
		(uint64_t)(n_tiers),                                    \
		(void *)(slot),                                         \
		(cbc_dispatch_fn_t)0,                                   \
		0ull,                                                   \
		0ull                                                    \
	}

#define CBC_DISPATCH_RESOLVER(desc_name, target, resolver, slot)        \
	struct cbc_dispatch_desc desc_name = {                          \
		CBC_DISPATCH_MAGIC0,                                    \
		CBC_DISPATCH_MAGIC1,                                    \
		CBC_DISPATCH_VERSION,                                   \
		0u,                                                     \
		(cbc_dispatch_fn_t)(target),                            \
		(cbc_dispatch_resolver_t)(resolver),                    \
		(const struct cbc_dispatch_tier *)0,                    \
		0ull,                                                   \
		(void *)(slot),                                         \
		(cbc_dispatch_fn_t)0,                                   \
		0ull,                                                   \
		0ull                                                    \
	}

/* Optional host-runtime API (provided by tools/cbcaot/runtime.c for cbcaot_rt/cbcaot_lib/cbcaot_shared):
 * - cbc_dispatch_set_args(&argc, argv): parses and strips --cbcaot-cpu-mask=<hex> and
 *   --cbcaot-cpu-force=<hex> before the first CBCDISP1 resolution pass runs.
 * - cbc_dispatch_host_features(): returns the effective (probed + overridden) host CPU feature mask. */
#ifndef CBCAOT_DISPATCH_API
#define CBCAOT_DISPATCH_API
#endif
CBCAOT_DISPATCH_API void cbc_dispatch_set_args(int *argc, char **argv);
CBCAOT_DISPATCH_API uint64_t cbc_dispatch_host_features(void);

#endif /* CBCAOT_DISPATCH_H */
