/* cputopo_probe.c - C99 unit tests for runtime A64 HWCAP feature decoding (cpuidrt.h) and
 * Linux/Android sysfs CPU cluster topology probing (cputoport.h).
 * SPDX-License-Identifier: GPL-3.0-or-later */
#if !defined(_WIN32) && !defined(_POSIX_C_SOURCE)
#define _POSIX_C_SOURCE 200809L
#endif

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CTIL_N(x) x
#include "cpuidrt.h"
#include "cputoport.h"

static int fails = 0;

static void check_u64(const char *name, uint64_t got, uint64_t want)
{
	if (got == want) return;
	fprintf(stderr, "FAIL %s: got 0x%llx, want 0x%llx\n",
	        name, (unsigned long long)got, (unsigned long long)want);
	fails++;
}

static void test_a64_hwcap_decode(void)
{
	/* Tensor G4 / ARMv9.2 full 17-bit mask (matches src/isa/a64/model/g4.lisp and cmake/hostcpu.c) */
	check_u64("g4_full", host_a64_features_from_hwcap(0xefffffffULL, 0x805ef3ffULL), 0x1ffffULL);
	/* Baseline ARMv8.0 */
	check_u64("v80_base", host_a64_features_from_hwcap(0x000000ffULL, 0ULL), 0ULL);
	/* ARMv8.2 + FP16 (bits 9&10) + LSE (bit 8) + DotProd (bit 20) */
	check_u64("v82_fp16_lse_dp", host_a64_features_from_hwcap(0x00100700ULL, 0ULL), 0x23ULL);
	/* Partial FP16 (only FPHP or only ASIMDHP) must NOT set bit 0 */
	check_u64("partial_fp16_a", host_a64_features_from_hwcap(1ULL << 9, 0ULL), 0ULL);
	check_u64("partial_fp16_b", host_a64_features_from_hwcap(1ULL << 10, 0ULL), 0ULL);
	/* Partial PAuth (only PACA or only PACG) must NOT set bit 8 */
	check_u64("partial_pauth_a", host_a64_features_from_hwcap(1ULL << 30, 0ULL), 0ULL);
	check_u64("partial_pauth_b", host_a64_features_from_hwcap(1ULL << 31, 0ULL), 0ULL);
	/* Individual HWCAP2 bits -> bits 10..16 */
	check_u64("hwcap2_sve2",    host_a64_features_from_hwcap(0ULL, 1ULL << 1),  1ULL << 10);
	check_u64("hwcap2_i8mm",    host_a64_features_from_hwcap(0ULL, 1ULL << 13), 1ULL << 11);
	check_u64("hwcap2_bf16",    host_a64_features_from_hwcap(0ULL, 1ULL << 14), 1ULL << 12);
	check_u64("hwcap2_bti",     host_a64_features_from_hwcap(0ULL, 1ULL << 17), 1ULL << 13);
	check_u64("hwcap2_mte",     host_a64_features_from_hwcap(0ULL, 1ULL << 18), 1ULL << 14);
	check_u64("hwcap2_frintts", host_a64_features_from_hwcap(0ULL, 1ULL << 8),  1ULL << 15);
	check_u64("hwcap2_dgh",     host_a64_features_from_hwcap(0ULL, 1ULL << 15), 1ULL << 16);
}

#if defined(__linux__) || defined(__ANDROID__)
#include <sys/stat.h>
#include <unistd.h>

static void mk_dir(const char *p)
{
	(void)mkdir(p, 0755);
}

static void write_file(const char *p, const char *s)
{
	FILE *f = fopen(p, "w");
	if (!f) {
		fprintf(stderr, "FAIL write_file: cannot open %s\n", p);
		fails++;
		return;
	}
	fputs(s, f);
	fclose(f);
}

static void mk_cpu(const char *root, unsigned n, const char *sib, int use_legacy_sib,
                   const char *midr, const char *freq, const char *cap,
                   const char *l3id, const char *l3sz)
{
	char p[512];

	snprintf(p, sizeof p, "%s/cpu%u", root, n); mk_dir(p);
	snprintf(p, sizeof p, "%s/cpu%u/topology", root, n); mk_dir(p);
	if (use_legacy_sib) {
		snprintf(p, sizeof p, "%s/cpu%u/topology/thread_siblings_list", root, n);
	} else {
		snprintf(p, sizeof p, "%s/cpu%u/topology/core_cpus_list", root, n);
	}
	write_file(p, sib);

	if (midr) {
		snprintf(p, sizeof p, "%s/cpu%u/regs", root, n); mk_dir(p);
		snprintf(p, sizeof p, "%s/cpu%u/regs/identification", root, n); mk_dir(p);
		snprintf(p, sizeof p, "%s/cpu%u/regs/identification/midr_el1", root, n);
		write_file(p, midr);
	}
	if (freq) {
		snprintf(p, sizeof p, "%s/cpu%u/cpufreq", root, n); mk_dir(p);
		snprintf(p, sizeof p, "%s/cpu%u/cpufreq/cpuinfo_max_freq", root, n);
		write_file(p, freq);
	}
	if (cap) {
		snprintf(p, sizeof p, "%s/cpu%u/cpu_capacity", root, n);
		write_file(p, cap);
	}
	if (l3id && l3sz) {
		snprintf(p, sizeof p, "%s/cpu%u/cache", root, n); mk_dir(p);
		snprintf(p, sizeof p, "%s/cpu%u/cache/index3", root, n); mk_dir(p);
		snprintf(p, sizeof p, "%s/cpu%u/cache/index3/id", root, n);
		write_file(p, l3id);
		snprintf(p, sizeof p, "%s/cpu%u/cache/index3/size", root, n);
		write_file(p, l3sz);
	}
}

static void test_sysfs_big_little(const char *scratch)
{
	char root[384], p[512];
	uint32_t n;

	/* 1. Missing directory -> 0 clusters */
	snprintf(root, sizeof root, "%s/nonexistent", scratch);
	check_u64("missing_dir", ctil_topo_probe_dir(root), 0);
	check_u64("missing_count", host_cputopo_count(), 0);

	/* 2. Synthetic 3-cluster big.LITTLE (A520 x4, A720 x3, X4 x1) */
	snprintf(root, sizeof root, "%s/biglittle", scratch);
	mk_dir(root);
	snprintf(p, sizeof p, "%s/online", root);
	write_file(p, "0-7\n");

	mk_cpu(root, 0, "0\n", 0, "0x00000000410fd801\n", "1950000\n", "191\n",  NULL, NULL);
	mk_cpu(root, 1, "1\n", 0, "0x00000000410fd801\n", "1950000\n", "191\n",  NULL, NULL);
	mk_cpu(root, 2, "2\n", 0, "0x00000000410fd801\n", "1950000\n", "191\n",  NULL, NULL);
	mk_cpu(root, 3, "3\n", 0, "0x00000000410fd801\n", "1950000\n", "191\n",  NULL, NULL);
	mk_cpu(root, 4, "4\n", 0, "0x00000000410fd811\n", "2600000\n", "741\n",  NULL, NULL);
	mk_cpu(root, 5, "5\n", 0, "0x00000000410fd811\n", "2600000\n", "741\n",  NULL, NULL);
	mk_cpu(root, 6, "6\n", 0, "0x00000000410fd811\n", "2600000\n", "741\n",  NULL, NULL);
	mk_cpu(root, 7, "7\n", 0, "0x00000000410fd821\n", "3105000\n", "1024\n", NULL, NULL);

	n = ctil_topo_probe_dir(root);
	check_u64("bl_nclusters", n, 3);
	check_u64("bl_count", host_cputopo_count(), 3);
	/* Cluster 0: A520 cpus 0..3 */
	check_u64("bl_c0_mask",  host_cputopo_field(0, 0), 0x0fULL);
	check_u64("bl_c0_cores", host_cputopo_field(0, 2), 4);
	check_u64("bl_c0_smt",   host_cputopo_field(0, 3), 1);
	check_u64("bl_c0_mhz",   host_cputopo_field(0, 4), 1950);
	check_u64("bl_c0_cap",   host_cputopo_field(0, 6), 191);
	check_u64("bl_c0_midr",  host_cputopo_field(0, 7), 0x41d80ULL);
	/* Cluster 1: A720 cpus 4..6 */
	check_u64("bl_c1_mask",  host_cputopo_field(1, 0), 0x70ULL);
	check_u64("bl_c1_cores", host_cputopo_field(1, 2), 3);
	check_u64("bl_c1_mhz",   host_cputopo_field(1, 4), 2600);
	check_u64("bl_c1_cap",   host_cputopo_field(1, 6), 741);
	check_u64("bl_c1_midr",  host_cputopo_field(1, 7), 0x41d81ULL);
	/* Cluster 2: X4 cpu 7 */
	check_u64("bl_c2_mask",  host_cputopo_field(2, 0), 0x80ULL);
	check_u64("bl_c2_cores", host_cputopo_field(2, 2), 1);
	check_u64("bl_c2_mhz",   host_cputopo_field(2, 4), 3105);
	check_u64("bl_c2_cap",   host_cputopo_field(2, 6), 1024);
	check_u64("bl_c2_midr",  host_cputopo_field(2, 7), 0x41d82ULL);
	/* Out-of-bounds index/field */
	check_u64("bl_oob_idx",   host_cputopo_field(3, 0), 0);
	check_u64("bl_oob_field", host_cputopo_field(0, 99), 0);

	/* 3. Legacy thread_siblings_list fallback + 2-way SMT + asymmetric L3 (96M vs 32M) */
	snprintf(root, sizeof root, "%s/asym_l3", scratch);
	mk_dir(root);
	snprintf(p, sizeof p, "%s/online", root);
	write_file(p, "0-3\n");
	mk_cpu(root, 0, "0,1\n", 1, NULL, "5700000\n", NULL, "0\n", "96M\n");
	mk_cpu(root, 1, "0,1\n", 1, NULL, "5700000\n", NULL, "0\n", "96M\n");
	mk_cpu(root, 2, "2,3\n", 1, NULL, "5700000\n", NULL, "1\n", "32768K\n");
	mk_cpu(root, 3, "2,3\n", 1, NULL, "5700000\n", NULL, "1\n", "32768K\n");

	n = ctil_topo_probe_dir(root);
	check_u64("l3_nclusters", n, 2);
	check_u64("l3_c0_mask",   host_cputopo_field(0, 0), 0x3ULL);
	check_u64("l3_c0_cores",  host_cputopo_field(0, 2), 1);
	check_u64("l3_c0_smt",    host_cputopo_field(0, 3), 2);
	check_u64("l3_c0_l3",     host_cputopo_field(0, 5), 98304ULL);
	check_u64("l3_c1_mask",   host_cputopo_field(1, 0), 0xcULL);
	check_u64("l3_c1_cores",  host_cputopo_field(1, 2), 1);
	check_u64("l3_c1_smt",    host_cputopo_field(1, 3), 2);
	check_u64("l3_c1_l3",     host_cputopo_field(1, 5), 32768ULL);

	/* 4. Live host /sys/devices/system/cpu probe */
	ctil_topo_probed = 0;
	n = host_cputopo_probe();
	if (n < 1 || (host_cputopo_field(0, 0) | host_cputopo_field(0, 1)) == 0 ||
	    host_cputopo_field(0, 2) < 1) {
		fprintf(stderr, "FAIL live_sysfs: n=%u mask=0x%llx cores=%llu\n", n,
		        (unsigned long long)host_cputopo_field(0, 0),
		        (unsigned long long)host_cputopo_field(0, 2));
		fails++;
	}
}
#endif

int main(int argc, char **argv)
{
	test_a64_hwcap_decode();
#if defined(__linux__) || defined(__ANDROID__)
	if (argc > 1 && argv[1][0]) {
		mk_dir(argv[1]);
		test_sysfs_big_little(argv[1]);
	} else {
		char tmpl[] = "/tmp/xspe-cputopo-XXXXXX";
		char *dir = mkdtemp(tmpl);
		if (!dir) {
			fprintf(stderr, "FAIL mkdtemp\n");
			return 1;
		}
		test_sysfs_big_little(dir);
	}
#else
	(void)argc;
	(void)argv;
#endif
	if (fails > 0) {
		fprintf(stderr, "cputopo_probe: %d failed\n", fails);
		return 1;
	}
	printf("cputopo_probe: OK\n");
	return 0;
}
