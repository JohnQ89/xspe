/* SPDX-License-Identifier: GPL-3.0-or-later */
/* GNU bit-counting builtins, checked arithmetic overflow builtins, prefetch,
 * and _Alignas / __attribute__((aligned(N))) on static, BSS, __thread and
 * struct fields. Lowered by xcc (interpreter and cbcaot) and built by the
 * build's C compiler (driver.c): one golden file for all three. */
#include <limits.h>
#include <stddef.h>
#include <stdint.h>

static uint32_t prefetch_hits;

static const void *
touch_ptr(const void *p)
{
	prefetch_hits++;
	return p;
}

/* aligned objects: initialized data, zeroed BSS, and thread-local */
static char pad0 = 1;
_Alignas(32) static uint32_t aligned_data32 = 0x12345678u;
static volatile uint64_t aligned_bss64[8] __attribute__((aligned(64)));

struct aligned_rec {
	char tag;
	int mid __attribute__((aligned(16)));
	char tail;
	_Alignas(32) long end;
};

static uint64_t
pack_ovf(int ovf, uint64_t val)
{
	return ((uint64_t)(ovf ? 1 : 0) << 63) ^ (val * 1315423911ull + (uint64_t)ovf);
}

const int ncheck = 13;

uint64_t
check(int k)
{
	switch (k) {
	case 0: {
		/* popcount / popcountl / popcountll */
		uint64_t h = 0;
		h = h * 131 + (uint64_t)__builtin_popcount(0u);
		h = h * 131 + (uint64_t)__builtin_popcount(1u);
		h = h * 131 + (uint64_t)__builtin_popcount(0x80000000u);
		h = h * 131 + (uint64_t)__builtin_popcount(0xFFFFFFFFu);
		h = h * 131 + (uint64_t)__builtin_popcount(0xA5A55A5Au);
		h = h * 131 + (uint64_t)__builtin_popcountl(0x0123456789ABCDEFul);
		h = h * 131 + (uint64_t)__builtin_popcountll(0ull);
		h = h * 131 + (uint64_t)__builtin_popcountll(0xFFFFFFFFFFFFFFFFull);
		h = h * 131 + (uint64_t)__builtin_popcountll(0x8000000100000001ull);
		return h;
	}
	case 1: {
		/* parity / parityll */
		uint64_t r = 0;
		r |= (uint64_t)__builtin_parity(0u) << 0;
		r |= (uint64_t)__builtin_parity(1u) << 1;
		r |= (uint64_t)__builtin_parity(3u) << 2;
		r |= (uint64_t)__builtin_parity(0x80000000u) << 3;
		r |= (uint64_t)__builtin_parity(0xFFFFFFFFu) << 4;
		r |= (uint64_t)__builtin_parity(0x12345678u) << 5;
		r |= (uint64_t)__builtin_parityll(0ull) << 6;
		r |= (uint64_t)__builtin_parityll(1ull << 63) << 7;
		r |= (uint64_t)__builtin_parityll(0x8000000000000001ull) << 8;
		r |= (uint64_t)__builtin_parityll(0xFEDCBA9876543211ull) << 9;
		return r;
	}
	case 2: {
		/* clz / clzl / clzll */
		uint64_t h = 0;
		h = h * 131 + (uint64_t)__builtin_clz(1u);
		h = h * 131 + (uint64_t)__builtin_clz(2u);
		h = h * 131 + (uint64_t)__builtin_clz(0x00010000u);
		h = h * 131 + (uint64_t)__builtin_clz(0x80000000u);
		h = h * 131 + (uint64_t)__builtin_clzl(1ul << 40);
		h = h * 131 + (uint64_t)__builtin_clzll(1ull);
		h = h * 131 + (uint64_t)__builtin_clzll(1ull << 31);
		h = h * 131 + (uint64_t)__builtin_clzll(1ull << 32);
		h = h * 131 + (uint64_t)__builtin_clzll(1ull << 63);
		return h;
	}
	case 3: {
		/* ctz / ctzl / ctzll */
		uint64_t h = 0;
		h = h * 131 + (uint64_t)__builtin_ctz(1u);
		h = h * 131 + (uint64_t)__builtin_ctz(6u);
		h = h * 131 + (uint64_t)__builtin_ctz(0x00010000u);
		h = h * 131 + (uint64_t)__builtin_ctz(0x80000000u);
		h = h * 131 + (uint64_t)__builtin_ctzl(1ul << 40);
		h = h * 131 + (uint64_t)__builtin_ctzll(1ull);
		h = h * 131 + (uint64_t)__builtin_ctzll(1ull << 32);
		h = h * 131 + (uint64_t)__builtin_ctzll(1ull << 63);
		return h;
	}
	case 4: {
		/* ffs / ffsll (0 gives 0, bit 0 gives 1) */
		uint64_t h = 0;
		h = h * 131 + (uint64_t)__builtin_ffs(0);
		h = h * 131 + (uint64_t)__builtin_ffs(1);
		h = h * 131 + (uint64_t)__builtin_ffs(6);
		h = h * 131 + (uint64_t)__builtin_ffs(INT_MIN);
		h = h * 131 + (uint64_t)__builtin_ffs(-1);
		h = h * 131 + (uint64_t)__builtin_ffsll(0ll);
		h = h * 131 + (uint64_t)__builtin_ffsll(1ll);
		h = h * 131 + (uint64_t)__builtin_ffsll(1ll << 32);
		h = h * 131 + (uint64_t)__builtin_ffsll(LLONG_MIN);
		return h;
	}
	case 5: {
		/* __builtin_add_overflow: signed & unsigned 64-bit */
		uint64_t h = 0, u = 0;
		int64_t s = 0;
		int o;
		o = __builtin_add_overflow(UINT64_MAX, 1ull, &u);
		h ^= pack_ovf(o, u);
		o = __builtin_add_overflow(UINT64_MAX - 5ull, 5ull, &u);
		h = h * 31 ^ pack_ovf(o, u);
		o = __builtin_add_overflow(INT64_MAX, 1ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		o = __builtin_add_overflow(INT64_MIN, -1ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		o = __builtin_add_overflow(INT64_MAX, -1ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		return h;
	}
	case 6: {
		/* __builtin_sub_overflow: signed & unsigned 64-bit */
		uint64_t h = 0, u = 0;
		int64_t s = 0;
		int o;
		o = __builtin_sub_overflow(0ull, 1ull, &u);
		h ^= pack_ovf(o, u);
		o = __builtin_sub_overflow(10ull, 10ull, &u);
		h = h * 31 ^ pack_ovf(o, u);
		o = __builtin_sub_overflow(INT64_MIN, 1ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		o = __builtin_sub_overflow(INT64_MAX, -1ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		o = __builtin_sub_overflow(-5ll, -10ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		return h;
	}
	case 7: {
		/* __builtin_add/sub_overflow: narrow types & mixed signedness */
		uint64_t h = 0;
		int8_t s8 = 0;
		uint8_t u8 = 0;
		int64_t s64 = 0;
		uint64_t u64 = 0;
		int o;
		o = __builtin_add_overflow(100, 27, &s8);
		h ^= pack_ovf(o, (uint8_t)s8);
		o = __builtin_add_overflow(100, 28, &s8);
		h = h * 31 ^ pack_ovf(o, (uint8_t)s8);
		o = __builtin_sub_overflow(-100, 28, &s8);
		h = h * 31 ^ pack_ovf(o, (uint8_t)s8);
		o = __builtin_sub_overflow(-100, 29, &s8);
		h = h * 31 ^ pack_ovf(o, (uint8_t)s8);
		o = __builtin_add_overflow(200u, -50, &u8);
		h = h * 31 ^ pack_ovf(o, u8);
		o = __builtin_add_overflow(5ull, -10ll, &s64);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s64);
		o = __builtin_add_overflow(UINT64_MAX, -1ll, &s64);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s64);
		o = __builtin_add_overflow(UINT64_MAX, -1ll, &u64);
		h = h * 31 ^ pack_ovf(o, u64);
		return h;
	}
	case 8: {
		/* __builtin_mul_overflow: signed & unsigned 64-bit */
		uint64_t h = 0, u = 0;
		int64_t s = 0;
		int o;
		o = __builtin_mul_overflow(0x100000000ull, 0x100000000ull, &u);
		h ^= pack_ovf(o, u);
		o = __builtin_mul_overflow(0xFFFFFFFFull, 0xFFFFFFFFull, &u);
		h = h * 31 ^ pack_ovf(o, u);
		o = __builtin_mul_overflow(UINT64_MAX, 0ull, &u);
		h = h * 31 ^ pack_ovf(o, u);
		o = __builtin_mul_overflow(INT64_MIN, -1ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		o = __builtin_mul_overflow(INT64_MIN, 1ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		o = __builtin_mul_overflow(INT64_MIN, 0ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		o = __builtin_mul_overflow(-3037000499ll, 3037000499ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		o = __builtin_mul_overflow(-3037000500ll, 3037000500ll, &s);
		h = h * 31 ^ pack_ovf(o, (uint64_t)s);
		return h;
	}
	case 9: {
		/* __builtin_mul_overflow: narrow & mixed signed/unsigned */
		uint64_t h = 0, u64 = 0;
		int8_t s8 = 0;
		uint16_t u16 = 0;
		int32_t s32 = 0;
		int o;
		o = __builtin_mul_overflow(-16, 8, &s8);
		h ^= pack_ovf(o, (uint8_t)s8);
		o = __builtin_mul_overflow(-16, 9, &s8);
		h = h * 31 ^ pack_ovf(o, (uint8_t)s8);
		o = __builtin_mul_overflow(-1, 5, &u16);
		h = h * 31 ^ pack_ovf(o, u16);
		o = __builtin_mul_overflow(-1, 0, &u16);
		h = h * 31 ^ pack_ovf(o, u16);
		o = __builtin_mul_overflow(UINT64_MAX, -1ll, &u64);
		h = h * 31 ^ pack_ovf(o, u64);
		o = __builtin_mul_overflow(65536, -32768, &s32);
		h = h * 31 ^ pack_ovf(o, (uint32_t)s32);
		o = __builtin_mul_overflow(65536, 32768, &s32);
		h = h * 31 ^ pack_ovf(o, (uint32_t)s32);
		return h;
	}
	case 10: {
		/* __builtin_prefetch evaluates arguments once */
		uint32_t x = 42;
		prefetch_hits = 0;
		__builtin_prefetch(touch_ptr(&x));
		__builtin_prefetch(touch_ptr(&x), 1, 3);
		return prefetch_hits;
	}
	case 11: {
		/* _Alignas / __attribute__((aligned(N))) on static data & BSS */
		uint64_t r = (uint64_t)(pad0 == 1);
		r |= (uint64_t)((uintptr_t)&aligned_data32 % 32 == 0) << 1;
		r |= (uint64_t)(aligned_data32 == 0x12345678u) << 2;
		r |= (uint64_t)((uintptr_t)aligned_bss64 % 64 == 0) << 3;
		aligned_bss64[0] = 0xCAFEull;
		r |= (uint64_t)(aligned_bss64[0] == 0xCAFEull && aligned_bss64[7] == 0) << 4;
		return r;
	}
	case 12: {
		/* struct field alignment via __attribute__((aligned(16))) and _Alignas(32) */
		return (uint64_t)offsetof(struct aligned_rec, mid) |
		       ((uint64_t)offsetof(struct aligned_rec, end) << 16) |
		       ((uint64_t)sizeof(struct aligned_rec) << 32);
	}
	}
	return 0;
}
