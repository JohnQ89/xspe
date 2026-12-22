/* cputoport.h - runtime host CPU cluster topology probe (src/lib/hosts.lisp, src/core/cputopo.lisp):
 * Groups online logical CPUs into clusters matching cmake/cputopo.cmake:
 *   key = (kind/midr, max_clock_mhz, l3_id, capacity).
 *   - Linux / Android: /sys/devices/system/cpu (or a caller-supplied sysfs directory for testing).
 *   - Windows: GetLogicalProcessorInformationEx(RelationProcessorCore / RelationCache), grouping by
 *     EfficiencyClass and shared L3 cache across processor groups 0..1 (up to 128 CPUs).
 *   - macOS / iOS: sysctlbyname("hw.nperflevels") and hw.perflevel{k}.{logicalcpu,physicalcpu,l2cachesize,cpufrequency}.
 * Portable builders (ctil_topo_build_win32, ctil_topo_build_apple, ctil_apple_qos_tier_for_mask) are
 * always available for cross-platform unit testing. Included by each platform resolute once.
 * SPDX-License-Identifier: GPL-3.0-or-later */
#ifndef CTIL_CPUTOPORT_H
#define CTIL_CPUTOPORT_H

#include <stddef.h>
#include <stdint.h>
#include <string.h>

#define CTIL_TOPO_MAX_CLUSTERS 16
#define CTIL_TOPO_MAX_CPUS 128
#define CTIL_TOPO_DEFAULT_MHZ 1000U

typedef struct {
	uint64_t mask_lo;
	uint64_t mask_hi;
	uint64_t core_lo;
	uint64_t core_hi;
	uint32_t cores;
	uint32_t smt;
	uint32_t clock_mhz;
	uint32_t l3_kib;
	uint32_t capacity;
	uint32_t midr_key;  /* (impl << 12) | part on ARM MIDR, 1 for atom/E-core, 0 for generic/P-core */
	int32_t l3_id;      /* -1 when no L3/shared cache id */
} ctil_cpu_cluster_t;

typedef struct {
	uint64_t mask_lo;
	uint64_t mask_hi;
	uint32_t eff_class; /* PROCESSOR_RELATIONSHIP.EfficiencyClass (higher = faster on hybrid CPUs) */
	uint32_t smt;       /* logical CPUs in this core (0 = derive from mask popcount) */
} ctil_win32_core_desc_t;

typedef struct {
	uint64_t mask_lo;
	uint64_t mask_hi;
	uint32_t cache_kib; /* L3 cache size in KiB */
} ctil_win32_l3_desc_t;

typedef struct {
	uint32_t logical_cpus;
	uint32_t physical_cpus;
	uint32_t l2_kib;
	uint32_t clock_mhz;
} ctil_apple_perflevel_t;

static ctil_cpu_cluster_t ctil_topo_clusters[CTIL_TOPO_MAX_CLUSTERS];
static uint32_t ctil_topo_nclusters;
static uint8_t ctil_topo_probed;

static inline int ctil_topo_bit(uint64_t lo, uint64_t hi, uint32_t n)
{
	if (n < 64) return (int)((lo >> n) & 1ULL);
	if (n < 128) return (int)((hi >> (n - 64)) & 1ULL);
	return 0;
}

static inline void ctil_topo_set_bit(uint64_t *lo, uint64_t *hi, uint32_t n)
{
	if (n < 64) *lo |= 1ULL << n;
	else if (n < 128) *hi |= 1ULL << (n - 64);
}

static inline void ctil_topo_add_cpu(uint32_t cpu, uint32_t core_first, uint32_t smt,
                                     uint32_t midr_key, uint32_t clock_mhz,
                                     int32_t l3_id, uint32_t l3_kib, uint32_t capacity)
{
	uint32_t ci;

	if (cpu >= CTIL_TOPO_MAX_CPUS) return;
	if (smt == 0) smt = 1;
	for (ci = 0; ci < ctil_topo_nclusters; ci++) {
		ctil_cpu_cluster_t *c = &ctil_topo_clusters[ci];
		if (c->midr_key == midr_key && c->clock_mhz == clock_mhz &&
		    c->l3_id == l3_id && c->capacity == capacity)
			break;
	}
	if (ci == ctil_topo_nclusters) {
		if (ci >= CTIL_TOPO_MAX_CLUSTERS) return;
		memset(&ctil_topo_clusters[ci], 0, sizeof ctil_topo_clusters[ci]);
		ctil_topo_clusters[ci].midr_key = midr_key;
		ctil_topo_clusters[ci].clock_mhz = clock_mhz;
		ctil_topo_clusters[ci].l3_id = l3_id;
		ctil_topo_clusters[ci].l3_kib = l3_kib;
		ctil_topo_clusters[ci].capacity = capacity;
		ctil_topo_clusters[ci].smt = 1;
		ctil_topo_nclusters++;
	}
	{
		ctil_cpu_cluster_t *c = &ctil_topo_clusters[ci];
		ctil_topo_set_bit(&c->mask_lo, &c->mask_hi, cpu);
		if (!ctil_topo_bit(c->core_lo, c->core_hi, core_first)) {
			ctil_topo_set_bit(&c->core_lo, &c->core_hi, core_first);
			c->cores++;
		}
		if (smt > c->smt) c->smt = smt;
	}
}

/* Portable Windows topology cluster builder: groups physical cores by EfficiencyClass and shared L3.
 * Higher EfficiencyClass values denote higher performance (Intel hybrid / Windows ARM64 big.LITTLE),
 * scaled onto capacity in (0, 1024] with the fastest tier at 1024. Homogeneous CPUs (min == max) keep
 * capacity = 1024 and still split by distinct L3 domains (e.g. asymmetric 3D V-Cache CCDs). */
static inline uint32_t ctil_topo_build_win32(const ctil_win32_core_desc_t *cores, uint32_t ncores,
                                             const ctil_win32_l3_desc_t *l3s, uint32_t nl3s,
                                             uint32_t base_mhz)
{
	uint32_t i, min_eff = 0, max_eff = 0, mhz = base_mhz > 0 ? base_mhz : CTIL_TOPO_DEFAULT_MHZ;

	ctil_topo_nclusters = 0;
	if (!cores || ncores == 0) return 0;
	min_eff = cores[0].eff_class;
	max_eff = cores[0].eff_class;
	for (i = 1; i < ncores; i++) {
		if (cores[i].eff_class < min_eff) min_eff = cores[i].eff_class;
		if (cores[i].eff_class > max_eff) max_eff = cores[i].eff_class;
	}

	for (i = 0; i < ncores; i++) {
		uint64_t mlo = cores[i].mask_lo, mhi = cores[i].mask_hi;
		uint32_t n, first = CTIL_TOPO_MAX_CPUS, pop = 0, smt, cap, midr_key, li, l3k = 0;
		int32_t l3_id = -1;

		if ((mlo | mhi) == 0) continue;
		for (n = 0; n < CTIL_TOPO_MAX_CPUS; n++) {
			if (ctil_topo_bit(mlo, mhi, n)) {
				if (first == CTIL_TOPO_MAX_CPUS) first = n;
				pop++;
			}
		}
		if (pop == 0) continue;
		smt = cores[i].smt > 0 ? cores[i].smt : pop;
		if (max_eff > min_eff) {
			uint64_t span = (uint64_t)(max_eff - min_eff) + 1ULL;
			uint64_t step = (uint64_t)(cores[i].eff_class - min_eff) + 1ULL;
			cap = (uint32_t)((1024ULL * step) / span);
			if (cap == 0) cap = 1;
			midr_key = max_eff - cores[i].eff_class;
		} else {
			cap = 1024U;
			midr_key = 0U;
		}
		if (l3s) {
			for (li = 0; li < nl3s; li++) {
				if (ctil_topo_bit(l3s[li].mask_lo, l3s[li].mask_hi, first)) {
					l3_id = (int32_t)li;
					l3k = l3s[li].cache_kib;
					break;
				}
			}
		}
		for (n = 0; n < CTIL_TOPO_MAX_CPUS; n++) {
			if (ctil_topo_bit(mlo, mhi, n))
				ctil_topo_add_cpu(n, first, smt, midr_key, mhz, l3_id, l3k, cap);
		}
	}
	return ctil_topo_nclusters;
}

/* Portable macOS / iOS perflevel cluster builder: perflevel 0 is highest performance (capacity 1024),
 * subsequent levels receive descending capacities and contiguous non-overlapping synthetic CPU masks. */
static inline uint32_t ctil_topo_build_apple(const ctil_apple_perflevel_t *levels, uint32_t nlevels)
{
	uint32_t k, cursor = 0;

	ctil_topo_nclusters = 0;
	if (!levels || nlevels == 0) return 0;
	for (k = 0; k < nlevels && ctil_topo_nclusters < CTIL_TOPO_MAX_CLUSTERS; k++) {
		uint32_t lcpu = levels[k].logical_cpus;
		uint32_t pcpu = levels[k].physical_cpus > 0 ? levels[k].physical_cpus : lcpu;
		uint32_t smt, cap, mhz, j;
		ctil_cpu_cluster_t *c;

		if (lcpu == 0) continue;
		if (cursor >= CTIL_TOPO_MAX_CPUS) break;
		if (lcpu > CTIL_TOPO_MAX_CPUS - cursor) lcpu = CTIL_TOPO_MAX_CPUS - cursor;
		if (pcpu > lcpu) pcpu = lcpu;
		smt = (pcpu > 0 && lcpu >= pcpu) ? (lcpu / pcpu) : 1U;
		if (smt == 0) smt = 1U;
		cap = (uint32_t)((1024ULL * (uint64_t)(nlevels - k)) / (uint64_t)nlevels);
		if (cap == 0) cap = 1U;
		mhz = levels[k].clock_mhz > 0 ? levels[k].clock_mhz : CTIL_TOPO_DEFAULT_MHZ;

		c = &ctil_topo_clusters[ctil_topo_nclusters++];
		memset(c, 0, sizeof *c);
		c->cores = pcpu;
		c->smt = smt;
		c->clock_mhz = mhz;
		c->l3_kib = levels[k].l2_kib;
		c->capacity = cap;
		c->midr_key = k;
		c->l3_id = (int32_t)k;
		for (j = 0; j < lcpu; j++) {
			uint32_t cpu = cursor + j;
			ctil_topo_set_bit(&c->mask_lo, &c->mask_hi, cpu);
			if (j < pcpu) ctil_topo_set_bit(&c->core_lo, &c->core_hi, cpu);
		}
		cursor += lcpu;
	}
	return ctil_topo_nclusters;
}

/* Classify an affinity mask (lo, hi) against probed clusters for Darwin QoS hints:
 *   0 = invalid, single-cluster, or full-machine mask (leave default QoS)
 *   1 = lower efficiency tier(s) only (QOS_CLASS_UTILITY)
 *   2 = top performance tier only (QOS_CLASS_USER_INTERACTIVE)
 *   3 = partial mixed subset spanning top and lower tiers (QOS_CLASS_USER_INITIATED) */
static inline int ctil_apple_qos_tier_for_mask(uint64_t lo, uint64_t hi)
{
	uint64_t all_lo = 0, all_hi = 0, top_lo = 0, top_hi = 0, low_lo = 0, low_hi = 0;
	uint32_t i, max_cap = 0;
	int hit_top, hit_low;

	if ((lo | hi) == 0 || ctil_topo_nclusters <= 1) return 0;
	for (i = 0; i < ctil_topo_nclusters; i++) {
		if (ctil_topo_clusters[i].capacity > max_cap)
			max_cap = ctil_topo_clusters[i].capacity;
	}
	for (i = 0; i < ctil_topo_nclusters; i++) {
		all_lo |= ctil_topo_clusters[i].mask_lo;
		all_hi |= ctil_topo_clusters[i].mask_hi;
		if (ctil_topo_clusters[i].capacity == max_cap) {
			top_lo |= ctil_topo_clusters[i].mask_lo;
			top_hi |= ctil_topo_clusters[i].mask_hi;
		} else {
			low_lo |= ctil_topo_clusters[i].mask_lo;
			low_hi |= ctil_topo_clusters[i].mask_hi;
		}
	}
	if ((low_lo | low_hi) == 0) return 0;
	if ((lo & all_lo) == all_lo && (hi & all_hi) == all_hi) return 0;
	hit_top = ((lo & top_lo) | (hi & top_hi)) != 0;
	hit_low = ((lo & low_lo) | (hi & low_hi)) != 0;
	if (hit_top && !hit_low) return 2;
	if (hit_low && !hit_top) return 1;
	if (hit_top && hit_low) return 3;
	return 0;
}

#if !__STDC_HOSTED__
/* a freestanding kit (MS-DOS, by a compiler of whatever system built it): no C library, and no system to ask */
static uint32_t ctil_topo_probe_platform(void) { return 0; }

#elif defined(__linux__) || defined(__ANDROID__)
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>

static int ctil_topo_read_file(const char *path, char *buf, size_t cap)
{
	FILE *f = fopen(path, "r");
	size_t n;

	if (!f) return 0;
	n = fread(buf, 1, cap - 1, f);
	fclose(f);
	buf[n] = '\0';
	while (n > 0 && (buf[n - 1] == '\n' || buf[n - 1] == '\r' || buf[n - 1] == ' ' || buf[n - 1] == '\t'))
		buf[--n] = '\0';
	return n > 0;
}

static void ctil_topo_parse_cpulist(const char *text, uint64_t *lo, uint64_t *hi, uint32_t *first_out,
                                    uint32_t *count_out)
{
	const char *p = text;
	uint32_t first = CTIL_TOPO_MAX_CPUS, count = 0;

	*lo = 0;
	*hi = 0;
	while (*p) {
		unsigned long a, b, n;
		char *end = NULL;

		while (*p == ' ' || *p == ',' || *p == '\t') p++;
		if (!isdigit((unsigned char)*p)) break;
		a = strtoul(p, &end, 10);
		b = a;
		if (end && *end == '-') {
			p = end + 1;
			if (!isdigit((unsigned char)*p)) break;
			b = strtoul(p, &end, 10);
		}
		p = end ? end : p;
		for (n = a; n <= b && n < CTIL_TOPO_MAX_CPUS; n++) {
			if (n < 64) {
				if (!((*lo >> n) & 1ULL)) { *lo |= 1ULL << n; count++; }
			} else {
				if (!((*hi >> (n - 64)) & 1ULL)) { *hi |= 1ULL << (n - 64); count++; }
			}
			if (n < first) first = (uint32_t)n;
		}
		while (*p && *p != ',') p++;
	}
	if (first_out) *first_out = first;
	if (count_out) *count_out = count;
}

static uint32_t ctil_topo_probe_dir(const char *base)
{
	char path[512], buf[256];
	uint64_t online_lo = 0, online_hi = 0, atom_lo = 0, atom_hi = 0;
	uint32_t n;

	ctil_topo_nclusters = 0;
	if (!base || !*base) return 0;
	snprintf(path, sizeof path, "%s/online", base);
	if (!ctil_topo_read_file(path, buf, sizeof buf)) return 0;
	ctil_topo_parse_cpulist(buf, &online_lo, &online_hi, NULL, NULL);

	if (strcmp(base, "/sys/devices/system/cpu") == 0) {
		if (ctil_topo_read_file("/sys/devices/cpu_atom/cpus", buf, sizeof buf))
			ctil_topo_parse_cpulist(buf, &atom_lo, &atom_hi, NULL, NULL);
	}

	for (n = 0; n < CTIL_TOPO_MAX_CPUS; n++) {
		uint64_t sib_lo = 0, sib_hi = 0;
		uint32_t first = n, smt = 1, mhz = 0, l3k = 0, cap = 1024, midr_key = 0;
		int32_t l3_id = -1;

		if (!ctil_topo_bit(online_lo, online_hi, n)) continue;

		snprintf(path, sizeof path, "%s/cpu%u/topology/core_cpus_list", base, n);
		if (!ctil_topo_read_file(path, buf, sizeof buf)) {
			snprintf(path, sizeof path, "%s/cpu%u/topology/thread_siblings_list", base, n);
			if (!ctil_topo_read_file(path, buf, sizeof buf)) continue;
		}
		ctil_topo_parse_cpulist(buf, &sib_lo, &sib_hi, &first, &smt);
		if (smt == 0) smt = 1;

		if (ctil_topo_bit(atom_lo, atom_hi, n)) {
			midr_key = 1;
		} else {
			snprintf(path, sizeof path, "%s/cpu%u/regs/identification/midr_el1", base, n);
			if (ctil_topo_read_file(path, buf, sizeof buf)) {
				unsigned long long midr = strtoull(buf, NULL, 0);
				uint32_t impl = (uint32_t)((midr >> 24) & 0xFFU);
				uint32_t part = (uint32_t)((midr >> 4) & 0xFFFU);
				midr_key = (impl << 12) | part;
			}
		}

		snprintf(path, sizeof path, "%s/cpu%u/cpufreq/cpuinfo_max_freq", base, n);
		if (ctil_topo_read_file(path, buf, sizeof buf))
			mhz = (uint32_t)(strtoull(buf, NULL, 10) / 1000ULL);

		snprintf(path, sizeof path, "%s/cpu%u/cache/index3/id", base, n);
		if (ctil_topo_read_file(path, buf, sizeof buf)) {
			l3_id = (int32_t)strtol(buf, NULL, 10);
			snprintf(path, sizeof path, "%s/cpu%u/cache/index3/size", base, n);
			if (ctil_topo_read_file(path, buf, sizeof buf)) {
				char *end = NULL;
				unsigned long sz = strtoul(buf, &end, 10);
				if (end && (*end == 'K' || *end == 'k')) l3k = (uint32_t)sz;
				else if (end && (*end == 'M' || *end == 'm')) l3k = (uint32_t)(sz * 1024UL);
			}
		}

		snprintf(path, sizeof path, "%s/cpu%u/cpu_capacity", base, n);
		if (ctil_topo_read_file(path, buf, sizeof buf))
			cap = (uint32_t)strtoul(buf, NULL, 10);

		ctil_topo_add_cpu(n, first, smt, midr_key, mhz, l3_id, l3k, cap);
	}
	return ctil_topo_nclusters;
}

static uint32_t ctil_topo_probe_platform(void)
{
	return ctil_topo_probe_dir("/sys/devices/system/cpu");
}

#elif defined(_WIN32) && !defined(CTIL_WIN32_9X)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#include <stdlib.h>

typedef BOOL (WINAPI *ctil_glpie_fn)(LOGICAL_PROCESSOR_RELATIONSHIP, PSYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX, PDWORD);

static void ctil_win32_group_mask_to_128(WORD group, KAFFINITY mask, uint64_t *lo, uint64_t *hi)
{
	if (group == 0) *lo |= (uint64_t)mask;
	else if (group == 1) *hi |= (uint64_t)mask;
}

static uint32_t ctil_topo_probe_platform(void)
{
	HMODULE k32 = GetModuleHandleA("kernel32.dll");
	ctil_glpie_fn p_glpie = k32 ? (ctil_glpie_fn)(void *)GetProcAddress(k32, "GetLogicalProcessorInformationEx") : NULL;
	ctil_win32_core_desc_t cores[CTIL_TOPO_MAX_CPUS];
	ctil_win32_l3_desc_t l3s[CTIL_TOPO_MAX_CLUSTERS * 2];
	uint32_t ncores = 0, nl3s = 0;
	DWORD len = 0;
	uint8_t *buf = NULL;

	if (!p_glpie) return 0;

	/* 1. Physical cores + EfficiencyClass */
	if (!p_glpie(RelationProcessorCore, NULL, &len) && GetLastError() == ERROR_INSUFFICIENT_BUFFER && len > 0) {
		buf = (uint8_t *)malloc(len);
		if (buf && p_glpie(RelationProcessorCore, (PSYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX)buf, &len)) {
			DWORD off = 0;
			while (off + sizeof(DWORD) * 2 <= len && ncores < CTIL_TOPO_MAX_CPUS) {
				const SYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX *info =
					(const SYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX *)(buf + off);
				if (info->Size == 0 || off + info->Size > len) break;
				if (info->Relationship == RelationProcessorCore) {
					uint64_t mlo = 0, mhi = 0;
					WORD g;
					for (g = 0; g < info->Processor.GroupCount; g++) {
						ctil_win32_group_mask_to_128(info->Processor.GroupMask[g].Group,
						                             info->Processor.GroupMask[g].Mask, &mlo, &mhi);
					}
					if ((mlo | mhi) != 0) {
						cores[ncores].mask_lo = mlo;
						cores[ncores].mask_hi = mhi;
						cores[ncores].eff_class = (uint32_t)info->Processor.EfficiencyClass;
						cores[ncores].smt = 0;
						ncores++;
					}
				}
				off += info->Size;
			}
		}
		free(buf);
		buf = NULL;
	}

	/* 2. Shared L3 cache domains */
	len = 0;
	if (!p_glpie(RelationCache, NULL, &len) && GetLastError() == ERROR_INSUFFICIENT_BUFFER && len > 0) {
		buf = (uint8_t *)malloc(len);
		if (buf && p_glpie(RelationCache, (PSYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX)buf, &len)) {
			DWORD off = 0;
			while (off + sizeof(DWORD) * 2 <= len && nl3s < (uint32_t)(sizeof l3s / sizeof l3s[0])) {
				const SYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX *info =
					(const SYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX *)(buf + off);
				if (info->Size == 0 || off + info->Size > len) break;
				if (info->Relationship == RelationCache && info->Cache.Level == 3 &&
				    (info->Cache.Type == CacheUnified || info->Cache.Type == CacheData)) {
					uint64_t mlo = 0, mhi = 0;
					ctil_win32_group_mask_to_128(info->Cache.GroupMask.Group,
					                             info->Cache.GroupMask.Mask, &mlo, &mhi);
					if ((mlo | mhi) != 0) {
						l3s[nl3s].mask_lo = mlo;
						l3s[nl3s].mask_hi = mhi;
						l3s[nl3s].cache_kib = (uint32_t)(info->Cache.CacheSize / 1024U);
						nl3s++;
					}
				}
				off += info->Size;
			}
		}
		free(buf);
	}

	return ctil_topo_build_win32(cores, ncores, l3s, nl3s, 0U);
}

#elif defined(__APPLE__)
#include <stdio.h>
#include <sys/sysctl.h>

static int ctil_apple_sysctl_u64(const char *name, uint64_t *out)
{
	uint64_t v64 = 0;
	size_t sz = sizeof v64;

	if (sysctlbyname(name, &v64, &sz, NULL, 0) == 0) {
		if (sz == sizeof(uint32_t)) {
			uint32_t v32 = 0;
			memcpy(&v32, &v64, sizeof v32);
			*out = (uint64_t)v32;
		} else {
			*out = v64;
		}
		return 1;
	}
	return 0;
}

static uint32_t ctil_topo_probe_platform(void)
{
	ctil_apple_perflevel_t levels[CTIL_TOPO_MAX_CLUSTERS];
	uint64_t nperf = 0, gfreq = 0;
	uint32_t nlevels = 0, k;

	if (!ctil_apple_sysctl_u64("hw.cpufrequency_max", &gfreq))
		(void)ctil_apple_sysctl_u64("hw.cpufrequency", &gfreq);

	if (ctil_apple_sysctl_u64("hw.nperflevels", &nperf) && nperf >= 1) {
		if (nperf > CTIL_TOPO_MAX_CLUSTERS) nperf = CTIL_TOPO_MAX_CLUSTERS;
		for (k = 0; k < (uint32_t)nperf; k++) {
			char key[64];
			uint64_t lcpu = 0, pcpu = 0, l2 = 0, freq = 0;

			snprintf(key, sizeof key, "hw.perflevel%u.logicalcpu", k);
			if (!ctil_apple_sysctl_u64(key, &lcpu) || lcpu == 0) continue;
			snprintf(key, sizeof key, "hw.perflevel%u.physicalcpu", k);
			(void)ctil_apple_sysctl_u64(key, &pcpu);
			snprintf(key, sizeof key, "hw.perflevel%u.l2cachesize", k);
			(void)ctil_apple_sysctl_u64(key, &l2);
			snprintf(key, sizeof key, "hw.perflevel%u.cpufrequency", k);
			if (!ctil_apple_sysctl_u64(key, &freq)) freq = gfreq;

			levels[nlevels].logical_cpus = (uint32_t)lcpu;
			levels[nlevels].physical_cpus = (uint32_t)(pcpu > 0 ? pcpu : lcpu);
			levels[nlevels].l2_kib = (uint32_t)(l2 / 1024ULL);
			levels[nlevels].clock_mhz = (uint32_t)(freq / 1000000ULL);
			nlevels++;
		}
	}

	if (nlevels == 0) {
		uint64_t lcpu = 0, pcpu = 0, cache = 0;
		if (ctil_apple_sysctl_u64("hw.logicalcpu", &lcpu) && lcpu > 0) {
			(void)ctil_apple_sysctl_u64("hw.physicalcpu", &pcpu);
			if (!ctil_apple_sysctl_u64("hw.l3cachesize", &cache))
				(void)ctil_apple_sysctl_u64("hw.l2cachesize", &cache);
			levels[0].logical_cpus = (uint32_t)lcpu;
			levels[0].physical_cpus = (uint32_t)(pcpu > 0 ? pcpu : lcpu);
			levels[0].l2_kib = (uint32_t)(cache / 1024ULL);
			levels[0].clock_mhz = (uint32_t)(gfreq / 1000000ULL);
			nlevels = 1;
		}
	}

	return ctil_topo_build_apple(levels, nlevels);
}

#elif defined(__FreeBSD__)
#include <sys/types.h>
#include <sys/sysctl.h>

static uint32_t ctil_topo_probe_platform(void)
{
	ctil_apple_perflevel_t lvl;
	int ncpu = 0, freq = 0;
	size_t sz = sizeof ncpu;

	if (sysctlbyname("hw.ncpu", &ncpu, &sz, NULL, 0) != 0 || ncpu <= 0)
		return 0;
	sz = sizeof freq;
	if (sysctlbyname("dev.cpu.0.freq", &freq, &sz, NULL, 0) != 0 || freq < 0)
		freq = 0;
	lvl.logical_cpus = (uint32_t)ncpu;
	lvl.physical_cpus = (uint32_t)ncpu;
	lvl.l2_kib = 0;
	lvl.clock_mhz = (uint32_t)freq;
	return ctil_topo_build_apple(&lvl, 1U);
}

#else
static uint32_t ctil_topo_probe_platform(void) { return 0; }
#endif

uint32_t CTIL_N(host_cputopo_probe)(void)
{
	if (!ctil_topo_probed) {
		ctil_topo_probed = 1;
		(void)ctil_topo_probe_platform();
	}
	return ctil_topo_nclusters;
}

uint32_t CTIL_N(host_cputopo_count)(void) { return ctil_topo_nclusters; }

uint64_t CTIL_N(host_cputopo_field)(uint32_t idx, uint32_t field)
{
	const ctil_cpu_cluster_t *c;

	if (idx >= ctil_topo_nclusters) return 0;
	c = &ctil_topo_clusters[idx];
	switch (field) {
	case 0: return c->mask_lo;
	case 1: return c->mask_hi;
	case 2: return c->cores;
	case 3: return c->smt;
	case 4: return c->clock_mhz;
	case 5: return c->l3_kib;
	case 6: return c->capacity;
	case 7: return c->midr_key;
	default: return 0;
	}
}

#endif /* CTIL_CPUTOPORT_H */
