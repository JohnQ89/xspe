/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Tests for opt.lisp local register coloring, sequential-cut constant-init sinking,
 * LVN non-volatile load pinning + temp repacking, and 64-bit li+lih coalescing:
 * 1. Sequential non-overlapping loops with top-of-function constant initializers share low r80+ slots.
 * 2. Outer-loop accumulators and overlapping live ranges are never clobbered or sunk into outer loops.
 * 3. setjmp / longjmp functions remain intact and preserve state cleanly.
 * 4. Locals live across function calls save/restore cleanly across coloring.
 * 5. Repeated heap loads pin cleanly while intervening stores and volatile reads force reloads.
 * 6. 64-bit constant li+lih coalescing preserves positive, bit-31-set, and full 64-bit constants.
 * 7. Big stack frames (> 32 KiB) pass Pass 1 == Pass 2 verification cleanly. */
#include <setjmp.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static __attribute__((noinline)) uint64_t
seq_loops(unsigned char *buf, size_t n)
{
	/* All accumulators initialized at function top before 4 sequential loops.
	 * Constant-init sinking + local coloring pack non-overlapping locals onto dense r80..r83 slots. */
	uint32_t a = 0x9E3779B9u;
	uint32_t b = 0xFFFFFFFFu;
	uint32_t c = 0xEDB88320u;
	uint64_t h = 1469598103934665603ull;
	uint32_t t[32];
	size_t i;
	int k;

	for (i = 0; i < 32; i++) {
		uint32_t v = (uint32_t)i * 7u + 3u;
		for (k = 0; k < 4; k++)
			v = (v & 1u) ? (0xEDB88320u ^ (v >> 1)) : (v >> 1);
		t[i] = v;
	}
	for (i = 0; i < n; i++) {
		a ^= a << 13;
		a ^= a >> 17;
		a ^= a << 5;
		buf[i] = (unsigned char)a;
	}
	for (i = 0; i < n; i++) {
		uint32_t x = buf[i];
		b = t[(b ^ x) & 31u] ^ (b >> 5);
		c = (c * 33u) ^ (x + 1u);
	}
	for (i = 0; i < n; i++) {
		/* Repeated load of buf[i] with no intervening store (tests LVN load pinning + repacking) */
		h = (h ^ buf[i]) * 1099511628211ull;
		h ^= (uint64_t)t[(h ^ buf[i]) & 31u];
	}
	return h ^ ((uint64_t)b << 32) ^ (uint64_t)c;
}

static __attribute__((noinline)) uint64_t
outer_loop_accum(const unsigned char *buf, size_t n)
{
	/* sum is initialized before an outer loop and only read in loop 2 INSIDE the outer loop.
	 * Sinking MUST NOT move sum = 0x12345678 inside the outer loop! */
	uint64_t sum = 0x12345678ull;
	uint32_t keep_across = 0xA5A55A5Au;
	int rep;
	size_t i;

	for (rep = 0; rep < 3; rep++) {
		uint32_t tmp = (uint32_t)rep + 1u;
		for (i = 0; i < n; i++)
			tmp = (tmp * 131u) ^ buf[i];
		for (i = 0; i < n; i++)
			sum += (uint64_t)buf[i] + (uint64_t)(tmp & 15u);
	}
	return sum ^ (uint64_t)keep_across;
}

static __attribute__((noinline)) uint64_t
helper_mix(uint64_t x)
{
	return (x * 6364136223846793005ull) + 1442695040888963407ull;
}

static __attribute__((noinline)) uint64_t
call_spanning_locals(uint64_t seed)
{
	uint64_t live1 = seed ^ 0x1111222233334444ull;
	uint64_t live2 = seed + 0x5555666677778888ull;
	uint64_t r1, r2;
	int i;

	for (i = 0; i < 4; i++)
		live1 = helper_mix(live1 + (uint64_t)i);
	r1 = live1 ^ live2;

	/* Disjoint second phase with new call-spanning locals */
	{
		uint64_t live3 = r1 ^ 0xABCDEF0123456789ull;
		uint64_t live4 = r1 + 99ull;
		for (i = 0; i < 4; i++)
			live3 = helper_mix(live3 ^ (uint64_t)i);
		r2 = live3 + live4;
	}
	return r2;
}

static __attribute__((noinline)) uint32_t
load_alias_and_volatile(uint32_t *p, uint32_t *q, volatile uint32_t *vp)
{
	/* Intervening store to *q (which may alias *p) MUST invalidate LVN load of *p! */
	uint32_t a = p[0];
	*q = a + 7u;
	uint32_t b = p[0];
	/* Two volatile reads MUST NOT be merged into one */
	uint32_t v1 = *vp;
	uint32_t v2 = *vp;
	return a + b + v1 + v2;
}

static __attribute__((noinline)) int
setjmp_check(int trigger)
{
	jmp_buf jb;
	volatile int count = 0;
	int kept = 1234;
	int res = setjmp(jb);

	if (res == 0) {
		count = 1;
		if (trigger)
			longjmp(jb, 77);
		return kept + count;
	}
	return res + kept + count;
}

static __attribute__((noinline)) uint64_t
big_frame_and_consts(uint32_t idx)
{
	/* Stack frame > 32 KiB to verify Pass 1 == Pass 2 consistency with coloring/sinking + 64-bit consts */
	uint32_t big[9000];
	uint64_t c_pos = 0x12345678ull;
	uint64_t c_u32 = 0xFFFFFFFFull;
	uint64_t c_hi = 0xFFFFFFFF12345678ull;
	uint64_t c_64 = 0xCAFEBABE12345678ull;
	uint32_t i;

	for (i = 0; i < 9000; i++)
		big[i] = i ^ 0x5A5Au;
	return (uint64_t)big[idx % 9000u] + c_pos + c_u32 + (c_hi ^ c_64);
}

int
main(void)
{
	unsigned char buf[256];
	uint32_t cell = 10u;
	volatile uint32_t vcell = 5u;
	uint64_t r1 = seq_loops(buf, sizeof buf);
	uint64_t r2 = outer_loop_accum(buf, sizeof buf);
	uint64_t r3 = call_spanning_locals(r1 ^ r2);
	uint32_t r4 = load_alias_and_volatile(&cell, &cell, &vcell);
	int r5 = setjmp_check(1);
	int r6 = setjmp_check(0);
	uint64_t r7 = big_frame_and_consts(1234u);

	/* cell was 10 -> *q = 17 -> p[0] must reload 17 (NOT 10!): 10 + 17 + 5 + 5 = 37 */
	if (r4 != 37u) {
		fprintf(stderr, "load_alias_and_volatile failed: %u != 37\n", r4);
		return 1;
	}
	if (r5 != 1312 || r6 != 1235) {
		fprintf(stderr, "setjmp_check failed: %d %d\n", r5, r6);
		return 2;
	}
	printf("%llx %llx %llx %u %d %d %llx\n",
	    (unsigned long long)r1, (unsigned long long)r2, (unsigned long long)r3,
	    r4, r5, r6, (unsigned long long)r7);
	return 0;
}
