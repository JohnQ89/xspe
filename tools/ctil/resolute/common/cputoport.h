/* cputoport.h - runtime host CPU cluster topology probe (src/lib/hosts.lisp, src/core/cputopo.lisp):
 * Reads Linux/Android /sys/devices/system/cpu (or a caller-supplied sysfs directory for testing) and
 * groups online logical CPUs into clusters matching cmake/cputopo.cmake:
 *   key = (kind/midr, max_clock_mhz, l3_id, capacity).
 * Included by each platform resolute once; non-Linux platforms return 0 clusters cleanly.
 * SPDX-License-Identifier: GPL-3.0-or-later */
#ifndef CTIL_CPUTOPORT_H
#define CTIL_CPUTOPORT_H

#include <stdint.h>

#if defined(__linux__) || defined(__ANDROID__)
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CTIL_TOPO_MAX_CLUSTERS 16
#define CTIL_TOPO_MAX_CPUS 128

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
	uint32_t midr_key;  /* (impl << 12) | part on ARM MIDR, 1 for atom, 0 for generic core */
	int32_t l3_id;      /* -1 when no cache/index3/id */
} ctil_cpu_cluster_t;

static ctil_cpu_cluster_t ctil_topo_clusters[CTIL_TOPO_MAX_CLUSTERS];
static uint32_t ctil_topo_nclusters;
static uint8_t ctil_topo_probed;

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

static int ctil_topo_bit(uint64_t lo, uint64_t hi, uint32_t n)
{
	if (n < 64) return (int)((lo >> n) & 1ULL);
	if (n < 128) return (int)((hi >> (n - 64)) & 1ULL);
	return 0;
}

static void ctil_topo_set_bit(uint64_t *lo, uint64_t *hi, uint32_t n)
{
	if (n < 64) *lo |= 1ULL << n;
	else if (n < 128) *hi |= 1ULL << (n - 64);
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
		uint32_t first = n, smt = 1, mhz = 0, l3k = 0, cap = 1024, midr_key = 0, ci;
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

		for (ci = 0; ci < ctil_topo_nclusters; ci++) {
			ctil_cpu_cluster_t *c = &ctil_topo_clusters[ci];
			if (c->midr_key == midr_key && c->clock_mhz == mhz &&
			    c->l3_id == l3_id && c->capacity == cap)
				break;
		}
		if (ci == ctil_topo_nclusters) {
			if (ci >= CTIL_TOPO_MAX_CLUSTERS) continue;
			memset(&ctil_topo_clusters[ci], 0, sizeof ctil_topo_clusters[ci]);
			ctil_topo_clusters[ci].midr_key = midr_key;
			ctil_topo_clusters[ci].clock_mhz = mhz;
			ctil_topo_clusters[ci].l3_id = l3_id;
			ctil_topo_clusters[ci].l3_kib = l3k;
			ctil_topo_clusters[ci].capacity = cap;
			ctil_topo_clusters[ci].smt = 1;
			ctil_topo_nclusters++;
		}
		{
			ctil_cpu_cluster_t *c = &ctil_topo_clusters[ci];
			ctil_topo_set_bit(&c->mask_lo, &c->mask_hi, n);
			if (!ctil_topo_bit(c->core_lo, c->core_hi, first)) {
				ctil_topo_set_bit(&c->core_lo, &c->core_hi, first);
				c->cores++;
			}
			if (smt > c->smt) c->smt = smt;
		}
	}
	return ctil_topo_nclusters;
}

uint32_t CTIL_N(host_cputopo_probe)(void)
{
	if (!ctil_topo_probed) {
		ctil_topo_probed = 1;
		ctil_topo_probe_dir("/sys/devices/system/cpu");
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
#else
uint32_t CTIL_N(host_cputopo_probe)(void) { return 0; }
uint32_t CTIL_N(host_cputopo_count)(void) { return 0; }
uint64_t CTIL_N(host_cputopo_field)(uint32_t idx, uint32_t field) { (void)idx; (void)field; return 0; }
#endif

#endif /* CTIL_CPUTOPORT_H */
