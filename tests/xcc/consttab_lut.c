/* End-to-end verification of xcc constant-table-to-bit-hack lowering:
 * static const integer lookup tables lowered to zero-load bit-hacks, while preserving
 * side-effecting indices, mutable arrays, volatile qualifiers, and address-taken tables. */
#include <stdint.h>
#include <stdio.h>

static const uint8_t etc2_dist[8] = { 3, 6, 11, 16, 23, 32, 41, 64 };
static const uint8_t popcnt4[16]  = { 0,1,1,2,1,2,2,3,1,2,2,3,2,3,3,4 };
static const uint8_t is_prime32[32] = {
    0,0,1,1,0,1,0,1, 0,0,0,1,0,1,0,0,
    0,1,0,1,0,0,0,1, 0,0,0,0,0,1,0,1
};
static const uint8_t bits64[64] = {
    1,0,0,1,0,1,0,0, 1,0,1,0,0,0,1,0,
    0,1,0,0,0,1,0,1, 0,0,0,0,1,0,0,1,
    0,1,0,0,1,0,0,0, 1,0,1,0,0,1,0,0,
    0,0,1,0,0,1,0,1, 0,0,0,1,0,0,1,0
};
static const uint16_t two_vals[16] = {
    1000, 1000, 7777, 1000, 7777, 7777, 1000, 7777,
    1000, 7777, 1000, 1000, 7777, 1000, 7777, 1000
};
static const uint8_t affine_tbl[8] = { 10, 14, 18, 22, 26, 30, 34, 38 };
static const uint8_t rev_tbl[8]    = { 15, 14, 13, 12, 11, 10, 9, 8 };
static const int8_t  signed_tbl[8] = { -15, -9, -6, -3, 2, 5, 8, 14 };
static const uint32_t scaled_tbl[8] = { 1000, 1004, 1012, 1020, 1028, 1044, 1008, 1036 };
static const uint8_t const_all[8]  = { 77, 77, 77, 77, 77, 77, 77, 77 };
static const uint8_t odd_stride[10] = { 5, 19, 3, 27, 11, 31, 0, 14, 22, 9 };

static uint8_t mutable_tbl[8] = { 1, 2, 3, 4, 5, 6, 7, 8 };
static const volatile uint8_t vol_tbl[4] = { 9, 8, 7, 6 };

__attribute__((noinline)) uint32_t fn_etc2(uint32_t x)      { return etc2_dist[x & 7u]; }
__attribute__((noinline)) uint32_t fn_popcnt(uint32_t x)    { return popcnt4[x & 15u]; }
__attribute__((noinline)) uint32_t fn_prime(uint32_t x)     { return is_prime32[x & 31u]; }
__attribute__((noinline)) uint32_t fn_bits64(uint32_t x)    { return bits64[x & 63u]; }
__attribute__((noinline)) uint32_t fn_twoval(uint32_t x)    { return two_vals[x & 15u]; }
__attribute__((noinline)) uint32_t fn_affine(uint32_t x)    { return affine_tbl[x & 7u]; }
__attribute__((noinline)) uint32_t fn_rev(uint32_t x)       { return rev_tbl[x & 7u]; }
__attribute__((noinline)) int32_t  fn_signed(uint32_t x)    { return signed_tbl[x & 7u]; }
__attribute__((noinline)) uint32_t fn_scaled(uint32_t x)    { return scaled_tbl[x & 7u]; }
__attribute__((noinline)) uint32_t fn_oddstride(uint32_t x) { return odd_stride[x]; }
__attribute__((noinline)) uint32_t fn_constidx(void)        { return etc2_dist[5]; }

/* Function-local static const table */
__attribute__((noinline)) uint32_t fn_local_static(uint32_t x) {
    static const uint8_t loc[6] = { 1, 2, 3, 4, 5, 7 };
    return loc[x];
}

/* Side-effecting index on all-equal constant table MUST still evaluate side effect */
static int g_side = 0;
__attribute__((noinline)) uint32_t fn_side_effect(void) {
    return const_all[g_side++];
}

/* Address-taken table must still support pointer access */
__attribute__((noinline)) uint32_t fn_addr_taken(uint32_t x) {
    const uint8_t *p = &etc2_dist[0];
    return p[x & 7u];
}

/* Mutable & volatile tables must NOT be folded away */
__attribute__((noinline)) uint32_t fn_mutable(uint32_t x) { return mutable_tbl[x & 7u]; }
__attribute__((noinline)) uint32_t fn_vol(uint32_t x)     { return vol_tbl[x & 3u]; }

int main(void) {
    const uint8_t ref_etc2[8] = { 3, 6, 11, 16, 23, 32, 41, 64 };
    const int8_t ref_sgn[8]   = { -15, -9, -6, -3, 2, 5, 8, 14 };
    const uint32_t ref_scl[8] = { 1000, 1004, 1012, 1020, 1028, 1044, 1008, 1036 };
    const uint8_t ref_odd[10] = { 5, 19, 3, 27, 11, 31, 0, 14, 22, 9 };
    const uint8_t ref_loc[6]  = { 1, 2, 3, 4, 5, 7 };

    for (uint32_t i = 0; i < 8; i++) {
        if (fn_etc2(i) != ref_etc2[i]) { printf("FAIL etc2 %u\n", i); return 1; }
        if (fn_affine(i) != 10u + 4u * i) { printf("FAIL affine %u\n", i); return 2; }
        if (fn_rev(i) != 15u - i) { printf("FAIL rev %u\n", i); return 3; }
        if (fn_signed(i) != (int32_t)ref_sgn[i]) { printf("FAIL signed %u\n", i); return 4; }
        if (fn_scaled(i) != ref_scl[i]) { printf("FAIL scaled %u\n", i); return 5; }
        if (fn_addr_taken(i) != ref_etc2[i]) { printf("FAIL addr %u\n", i); return 6; }
    }
    for (uint32_t i = 0; i < 16; i++) {
        uint32_t pc = (i & 1u) + ((i >> 1) & 1u) + ((i >> 2) & 1u) + ((i >> 3) & 1u);
        if (fn_popcnt(i) != pc) { printf("FAIL popcnt %u\n", i); return 7; }
        uint32_t tv = (i==2||i==4||i==5||i==7||i==9||i==12||i==14) ? 7777u : 1000u;
        if (fn_twoval(i) != tv) { printf("FAIL twoval %u\n", i); return 8; }
    }
    uint32_t prime_sum = 0;
    for (uint32_t i = 0; i < 32; i++) prime_sum += fn_prime(i);
    if (prime_sum != 11u) { printf("FAIL prime_sum %u\n", prime_sum); return 9; }

    uint32_t b64_sum = 0;
    for (uint32_t i = 0; i < 64; i++) b64_sum += fn_bits64(i);
    if (b64_sum != 21u) { printf("FAIL b64_sum %u\n", b64_sum); return 10; }

    for (uint32_t i = 0; i < 10; i++) {
        if (fn_oddstride(i) != ref_odd[i]) { printf("FAIL odd %u\n", i); return 11; }
    }
    for (uint32_t i = 0; i < 6; i++) {
        if (fn_local_static(i) != ref_loc[i]) { printf("FAIL loc %u\n", i); return 12; }
    }
    if (fn_constidx() != 32u) { printf("FAIL constidx\n"); return 13; }

    if (fn_side_effect() != 77u || g_side != 1) { printf("FAIL side_effect %d\n", g_side); return 14; }

    mutable_tbl[3] = 199;
    if (fn_mutable(3) != 199u) { printf("FAIL mutable\n"); return 15; }
    if (fn_vol(2) != 7u) { printf("FAIL vol\n"); return 16; }

    printf("consttab_lut ok\n");
    return 0;
}
