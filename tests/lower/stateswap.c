/* stateswap.c - tests/lower/stateswap.lisp: guest pages in swap are in a save state. The pages are asked out of memory
 * (MADV_PAGEOUT), which moves private ones where the machine has swap, and mincore is answered here as the kernel
 * answers for a page that left the swap cache (mm/mincore.c, mincore_swap: 0), so the test asks the same of a machine
 * with no swap. Linux only */
#define _GNU_SOURCE
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <unistd.h>

#include "unix.h"
#include "setting.h" /* the run's settings: LOAD_STATE set here as the run sets one */

#ifndef MADV_PAGEOUT
#define MADV_PAGEOUT 21
#endif

#define SWAP_PATH "stateswap.st"
#define SWAP_WIDE_BITS 31 /* two of the GiB the save asks for at a time */

/* the ranges written: COUNT pages from EA, STEP bytes apart */
static const struct swap_range {
	const char *what;
	int wide;
	uint64_t ea, step;
	unsigned count;
} swap_ranges[] = {
	{"the flat memory", 0, 0x00100000u, 0x11000u, 64},
	{"a shared range of it", 0, 0x01000000u, 0x1000u, 16},
	{"the wide space", 1, UINT64_C(0x3FFF0000), 0x1000u, 32}, /* across the first GiB's end */
};
#define SWAP_RANGES (sizeof swap_ranges / sizeof swap_ranges[0])

static uint8_t *swap_at(const struct swap_range *r, unsigned i)
{
	return (r->wide ? CTIL_N(wmem) : CTIL_N(mem)) + r->ea + r->step * i;
}

static int swap_out; /* 1: the ranges' pages are in swap */

int mincore(void *at, size_t size, unsigned char *vec)
{
	size_t page = (size_t)sysconf(_SC_PAGESIZE), k;
	unsigned i;
	if (syscall(SYS_mincore, at, size, vec) != 0)
		return -1;
	for (k = 0; swap_out && k < SWAP_RANGES; k++)
		for (i = 0; i < swap_ranges[k].count; i++) {
			uintptr_t p = (uintptr_t)swap_at(&swap_ranges[k], i);
			if (p >= (uintptr_t)at && p - (uintptr_t)at < size)
				vec[(p - (uintptr_t)at) / page] = 0;
		}
	return 0;
}

static uint64_t swap_word(const struct swap_range *r, unsigned i, unsigned k)
{
	return (r->ea + r->step * i + k + 1) * UINT64_C(0x9E3779B97F4A7C15);
}

static int32_t swap_save(void)
{
	CTIL_N(setting_put)("LOAD_STATE", NULL, SWAP_PATH);
	return CTIL_N(host_state_save)();
}

static long long swap_size(void)
{
	struct stat st;
	return stat(SWAP_PATH, &st) == 0 ? (long long)st.st_size : -1;
}

void CTIL_N(host_test_stateswap)(void)
{
	size_t k, page = (size_t)sysconf(_SC_PAGESIZE);
	unsigned i, j;
	long long size;
	struct rlimit files, none;
	CTIL_N(host_wmem_reserve)(SWAP_WIDE_BITS);
	CTIL_N(host_fmem_alias)(0x01800000u, 0x01000000u, 0x10000u);
	for (k = 0; k < SWAP_RANGES; k++)
		for (i = 0; i < swap_ranges[k].count; i++) {
			uint64_t *w = (uint64_t *)(void *)swap_at(&swap_ranges[k], i);
			for (j = 0; j < 512; j++)
				w[j] = swap_word(&swap_ranges[k], i, j);
		}
	/* each range at once, after all are written: a page just written is not on the kernel's lists yet, and stays */
	for (k = 0; k < SWAP_RANGES; k++)
		(void)madvise((void *)((uintptr_t)swap_at(&swap_ranges[k], 0) & ~(uintptr_t)(page - 1)),
			      (size_t)(swap_ranges[k].step * swap_ranges[k].count), MADV_PAGEOUT);
	swap_out = 1;
	printf("saved: %d\n", swap_save());
	swap_out = 0;
	printf("loaded: %d\n", CTIL_N(host_state_load)());
	for (k = 0; k < SWAP_RANGES; k++) {
		unsigned right = 0;
		for (i = 0; i < swap_ranges[k].count; i++) {
			const uint64_t *w = (const uint64_t *)(const void *)swap_at(&swap_ranges[k], i);
			for (j = 0; j < 512 && w[j] == swap_word(&swap_ranges[k], i, j); j++)
				;
			right += j == 512;
		}
		printf("%s: %u of %u pages as written\n", swap_ranges[k].what, right, swap_ranges[k].count);
	}
	/* no page map: no file can be opened */
	size = swap_size();
	fflush(stdout);
	getrlimit(RLIMIT_NOFILE, &files);
	none = files;
	none.rlim_cur = 0;
	setrlimit(RLIMIT_NOFILE, &none);
	i = (unsigned)-swap_save();
	setrlimit(RLIMIT_NOFILE, &files);
	printf("with no page map: -%u, the file %s\n", i, size > 0 && swap_size() == size ? "as it was" : "changed");
}
