/* cpuidrt.h - runtime host CPU feature probes (src/lib/hosts.lisp):
 *   x86 / x86-64: CPUID and XGETBV0 ([SDM] Vol. 2A), for xcc -march=native / --host-cpu.
 *   AArch64 (Linux / Android): getauxval(AT_HWCAP / AT_HWCAP2) and prctl(PR_SVE_GET_VL / PR_GET_TAGGED_ADDR_CTRL),
 *     plus the portable HWCAP -> normalized feature-bit decoder matching cmake/hostcpu.c and src/isa/a64/model/g4.lisp.
 * Included by each platform resolute once.
 * SPDX-License-Identifier: GPL-3.0-or-later */
#if (defined(__x86_64__) || defined(__i386__)) && defined(__GNUC__)
#include <cpuid.h>

uint32_t CTIL_N(host_cpuid_ok)(void) { return 1; }

uint32_t CTIL_N(host_cpuid)(uint32_t leaf, uint32_t sub, uint32_t reg)
{
	unsigned r[4] = {0, 0, 0, 0};

	__cpuid_count(leaf, sub, r[0], r[1], r[2], r[3]);
	return reg < 4 ? r[reg] : 0;
}

uint64_t CTIL_N(host_xgetbv0)(void)
{
	uint32_t lo, hi;

	__asm__ volatile(".byte 0x0f, 0x01, 0xd0" : "=a"(lo), "=d"(hi) : "c"(0));
	return ((uint64_t)hi << 32) | lo;
}
#else
uint32_t CTIL_N(host_cpuid_ok)(void) { return 0; }
uint32_t CTIL_N(host_cpuid)(uint32_t leaf, uint32_t sub, uint32_t reg) { (void)leaf; (void)sub; (void)reg; return 0; }
uint64_t CTIL_N(host_xgetbv0)(void) { return 0; }
#endif

/* Portable AArch64 AT_HWCAP / AT_HWCAP2 -> normalized 17-bit feature mask (matches cmake/hostcpu.c
 * and src/isa/a64/model/g4.lisp):
 *   bit  0: fp16     (HWCAP FPHP[9] & ASIMDHP[10])
 *   bit  1: lse      (HWCAP ATOMICS[8])
 *   bit  2: rdm      (HWCAP ASIMDRDM[12])
 *   bit  3: jscvt    (HWCAP JSCVT[13])
 *   bit  4: rcpc     (HWCAP LRCPC[15])
 *   bit  5: dotprod  (HWCAP ASIMDDP[20])
 *   bit  6: flagm    (HWCAP FLAGM[24])
 *   bit  7: rcpc2    (HWCAP ILRCPC[26])
 *   bit  8: pauth    (HWCAP PACA[30] & PACG[31])
 *   bit  9: sve      (HWCAP SVE[22])
 *   bit 10: sve2     (HWCAP2 SVE2[1])
 *   bit 11: i8mm     (HWCAP2 SVEI8MM[9] | I8MM[13])
 *   bit 12: bf16     (HWCAP2 SVEBF16[12] | BF16[14])
 *   bit 13: bti      (HWCAP2 BTI[17])
 *   bit 14: mte      (HWCAP2 MTE[18])
 *   bit 15: frintts  (HWCAP2 FRINT[8])
 *   bit 16: dgh      (HWCAP2 DGH[15]) */
uint64_t CTIL_N(host_a64_features_from_hwcap)(uint64_t h1, uint64_t h2)
{
	uint64_t f = 0;

	if (((h1 >> 9) & 1ULL) && ((h1 >> 10) & 1ULL)) f |= 1ULL << 0;  /* fp16 */
	if ((h1 >> 8) & 1ULL) f |= 1ULL << 1;                            /* lse */
	if ((h1 >> 12) & 1ULL) f |= 1ULL << 2;                           /* rdm */
	if ((h1 >> 13) & 1ULL) f |= 1ULL << 3;                           /* jscvt */
	if ((h1 >> 15) & 1ULL) f |= 1ULL << 4;                           /* rcpc */
	if ((h1 >> 20) & 1ULL) f |= 1ULL << 5;                           /* dotprod */
	if ((h1 >> 24) & 1ULL) f |= 1ULL << 6;                           /* flagm */
	if ((h1 >> 26) & 1ULL) f |= 1ULL << 7;                           /* rcpc2 */
	if (((h1 >> 30) & 1ULL) && ((h1 >> 31) & 1ULL)) f |= 1ULL << 8;  /* pauth */
	if ((h1 >> 22) & 1ULL) f |= 1ULL << 9;                           /* sve */
	if ((h2 >> 1) & 1ULL) f |= 1ULL << 10;                           /* sve2 */
	if (((h2 >> 9) & 1ULL) || ((h2 >> 13) & 1ULL)) f |= 1ULL << 11;  /* i8mm */
	if (((h2 >> 12) & 1ULL) || ((h2 >> 14) & 1ULL)) f |= 1ULL << 12; /* bf16 */
	if ((h2 >> 17) & 1ULL) f |= 1ULL << 13;                          /* bti */
	if ((h2 >> 18) & 1ULL) f |= 1ULL << 14;                          /* mte */
	if ((h2 >> 8) & 1ULL) f |= 1ULL << 15;                           /* frintts */
	if ((h2 >> 15) & 1ULL) f |= 1ULL << 16;                          /* dgh */
	return f;
}

#if defined(__aarch64__) && (defined(__linux__) || defined(__ANDROID__))
#include <sys/auxv.h>
#include <sys/prctl.h>
#ifndef AT_HWCAP
#define AT_HWCAP 16
#endif
#ifndef AT_HWCAP2
#define AT_HWCAP2 26
#endif
#ifndef PR_SVE_GET_VL
#define PR_SVE_GET_VL 51
#endif
#ifndef PR_SVE_VL_LEN_MASK
#define PR_SVE_VL_LEN_MASK 0xffff
#endif
#ifndef PR_GET_TAGGED_ADDR_CTRL
#define PR_GET_TAGGED_ADDR_CTRL 56
#endif

uint32_t CTIL_N(host_auxv_ok)(void) { return 1; }

uint64_t CTIL_N(host_auxv_hwcap)(uint32_t which)
{
	if (which == 0) return (uint64_t)getauxval(AT_HWCAP);
	if (which == 1) return (uint64_t)getauxval(AT_HWCAP2);
	if (which == 2) {
		unsigned long h1 = getauxval(AT_HWCAP);
		if ((h1 >> 22) & 1UL) {
			long vl = prctl(PR_SVE_GET_VL, 0, 0, 0, 0);
			return vl >= 0 ? (uint64_t)(vl & PR_SVE_VL_LEN_MASK) : 0;
		}
		return 0;
	}
	if (which == 3) {
		long tag = prctl(PR_GET_TAGGED_ADDR_CTRL, 0, 0, 0, 0);
		return tag >= 0 ? (uint64_t)tag : 0;
	}
	return 0;
}

uint64_t CTIL_N(host_a64_features)(void)
{
	return CTIL_N(host_a64_features_from_hwcap)(
		(uint64_t)getauxval(AT_HWCAP),
		(uint64_t)getauxval(AT_HWCAP2));
}
#else
uint32_t CTIL_N(host_auxv_ok)(void) { return 0; }
uint64_t CTIL_N(host_auxv_hwcap)(uint32_t which) { (void)which; return 0; }
uint64_t CTIL_N(host_a64_features)(void) { return 0; }
#endif
