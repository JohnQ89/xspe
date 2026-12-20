/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Exhaustive correctness test for cbcaot scalar FP register residency, extra GPR aliases,
 * high-temp suspend/reload (div/rem/ftoi/ftou), FP<->INT bitcast coherency, calls inside
 * hot loops, setjmp/longjmp, volatile ops, and compare-branch / immediate-ALU fusion. */
#include <math.h>
#include <setjmp.h>
#include <stdint.h>
#include <stdio.h>

static uint64_t d2u(double d) {
    union { double d; uint64_t u; } x;
    x.d = d;
    return x.u;
}
static double u2d(uint64_t u) {
    union { double d; uint64_t u; } x;
    x.u = u;
    return x.d;
}
static uint32_t f2u(float f) {
    union { float f; uint32_t u; } x;
    x.f = f;
    return x.u;
}
static float u2f(uint32_t u) {
    union { float f; uint32_t u; } x;
    x.u = u;
    return x.f;
}

static int g_fails = 0;
static void chk(const char *name, int ok) {
    if (!ok) {
        printf("FAIL: %s\n", name);
        g_fails++;
    }
}

/* Non-inlined callee that clobbers caller-saved XMM/GPR registers */
static volatile double g_sink = 0.0;
static double clobber_call(double a, double b, long c) {
    double x = a * 1.25 + b * 0.75 + (double)c;
    double y = x * x - a * b + 1.0;
    g_sink = y;
    return sqrt(y > 0.0 ? y : 1.0);
}

/* 1. Multi-variable double/float chains + calls + high-temp ftoi/ftou/div/rem inside loops */
static void test_fp_and_calls(void) {
    double a = 1.5, b = 2.25, c = 3.125, d = 0.5, e = -1.75, f = 4.0, g = 0.125, h = 2.0;
    double acc = 0.0;
    long div_acc = 0;
    for (int i = 1; i <= 40; i++) {
        double dx = a - b, dy = c - d, dz = e - f;
        double d2 = dx * dx + dy * dy + dz * dz + g * g;
        double r = sqrt(d2);
        double inv = 0.01 / (d2 * r);
        a += dx * inv;
        b -= dy * inv;
        c += dz * inv;
        d += (h * inv) * 0.5;
        e -= g * inv;
        f += 0.001 * r;
        if ((i & 7) == 0) {
            /* Call inside hot FP loop + ftoi64 + divs64/rems64 (high-temp extra-alias guard!) */
            double cr = clobber_call(a, b, i);
            acc += cr;
            long q = (long)(cr * 1000.0);
            div_acc += (q / (i + 3)) + (q % (i + 5));
        }
        acc += (a + b + c + d + e + f) * 1e-3;
    }
    chk("fp_loop_finite", acc > 10.0 && acc < 500.0);
    chk("fp_loop_div", div_acc > 0);

    /* Single-precision f32 chain + fcvt32/fcvt64 */
    float fa = 1.5f, fb = 2.5f, fc = 0.25f, fd = 9.0f;
    for (int i = 0; i < 20; i++) {
        float s = sqrtf(fd + fa * fa);
        fa = (fa + fb * fc) / (s * 0.5f + 1.0f);
        fb = fb + 0.125f;
        fd = fd + 0.5f;
    }
    double widened = (double)fa;
    float narrowed = (float)(widened + 0.5);
    chk("f32_chain", narrowed > 0.5f && narrowed < 10.0f);
}

/* 2. Exact cbc-nan semantics and FP bitcast coherency */
static void test_nan_and_bitcast(void) {
    volatile double z = 0.0, neg1 = -1.0;
    double qnan_div = z / z;
    double qnan_sqrt = sqrt(neg1);
    chk("nan_div_bits", d2u(qnan_div) == 0xFFF8000000000000ULL);
    chk("nan_sqrt_bits", d2u(qnan_sqrt) == 0xFFF8000000000000ULL);

    /* Payload propagation: first NaN operand quieted */
    double n1 = u2d(0x7FF8000000001234ULL);
    double n2 = u2d(0x7FF8000000005678ULL);
    chk("nan_prop_first", d2u(n1 + n2) == 0x7FF8000000001234ULL);
    chk("nan_prop_second", d2u(1.0 + n2) == 0x7FF8000000005678ULL);

    /* Straight-line FP -> INT bitcast coherency (must flush block-local FP cache before int read!) */
    union { double d; uint64_t u; } u64;
    u64.d = 1.5 + 2.25; /* 3.75 = 0x400E000000000000 */
    uint64_t bits = u64.u ^ 0x8000000000000000ULL;
    u64.u = bits;
    chk("fp_int_bitcast_f64", u64.d == -3.75);

    union { float f; uint32_t u; } u32;
    u32.f = 1.5f + 0.5f; /* 2.0f = 0x40000000 */
    uint32_t fbits = u32.u | 0x80000000U;
    u32.u = fbits;
    chk("fp_int_bitcast_f32", u32.f == -2.0f);

    /* Unsigned 64-bit -> double / float with MSB set */
    volatile uint64_t big1 = 0x8000000000000000ULL;
    volatile uint64_t big2 = 0xFFFFFFFFFFFFFFFFULL;
    volatile uint64_t small_u = 42ULL;
    double db1 = (double)big1;
    double db2 = (double)big2;
    double ds = (double)small_u;
    chk("utof64_msb", db1 == 9223372036854775808.0);
    chk("utof64_max", db2 == 18446744073709551616.0);
    chk("utof64_small", ds == 42.0);
    float fb1 = (float)big1;
    chk("utof32_msb", fb1 == 9223372036854775808.0f);
}

/* 3. FP comparisons (both fused branches and materialized 0/1) including NaN and -0.0 */
static void test_fp_cmp(void) {
    volatile double nanv = u2d(0x7FF8000000000001ULL);
    volatile double pz = 0.0, nz = -0.0, a = 1.0, b = 2.0;
    double x = nanv, y = a, z = b, p = pz, n = nz;

    /* Fused branches */
    int ok = 1;
    if (x == x) ok = 0;
    if (!(x != x)) ok = 0;
    if (x < y) ok = 0;
    if (x <= y) ok = 0;
    if (x > y) ok = 0;
    if (x >= y) ok = 0;
    if (y < x) ok = 0;
    if (y <= x) ok = 0;
    if (!(p == n)) ok = 0;
    if (p != n) ok = 0;
    if (!(y < z)) ok = 0;
    if (z < y) ok = 0;
    if (!(y <= y)) ok = 0;
    chk("fp_cmp_fused_branch", ok);

    /* Materialized boolean values */
    int m = 0;
    m += (x == x) ? 1 : 0;
    m += (x != x) ? 2 : 0;
    m += (x < y) ? 4 : 0;
    m += (x <= y) ? 8 : 0;
    m += (y < z) ? 16 : 0;
    m += (y <= y) ? 32 : 0;
    m += (p == n) ? 64 : 0;
    chk("fp_cmp_materialized", m == (2 + 16 + 32 + 64));
}

/* 4. Fused integer cmp+br, li+cmp+br, li+st8/st32, li+alu/shift edge cases */
static void test_int_fusion_and_edges(void) {
    volatile int32_t smin = -2147483647 - 1, smax = 2147483647;
    volatile uint32_t umax = 0xFFFFFFFFU;
    volatile int64_t lmin = (-9223372036854775807LL - 1LL), lmax = 9223372036854775807LL;
    int32_t a = smin, b = smax;
    uint32_t u = umax;
    int64_t la = lmin, lb = lmax;
    int ok = 1;
    if (!(a < b)) ok = 0;
    if (b < a) ok = 0;
    if (!(a < 0)) ok = 0;
    if (!(b > 0)) ok = 0;
    if (!(u > 100U)) ok = 0;
    if (u < 100U) ok = 0;
    if (!(la < lb)) ok = 0;
    if (!(la < 0)) ok = 0;
    if (!(lb > 0)) ok = 0;
    chk("int_cmp_edges", ok);

    /* Shift-by-0, shift-by-2, shift-by-31, shift-by-63, immediate stores */
    uint8_t buf[64];
    int32_t wbuf[16];
    for (int i = 0; i < 64; i++) buf[i] = 0xAA;
    for (int i = 0; i < 64; i += 2) buf[i] = 0;
    for (int i = 0; i < 16; i++) wbuf[i] = 0x12345678;
    int sum = 0;
    for (int i = 0; i < 64; i++) sum += buf[i];
    chk("li_st8_sum", sum == 32 * 0xAA);
    chk("li_st32_val", wbuf[0] == 0x12345678 && wbuf[15] == 0x12345678);

    volatile uint32_t v32 = 0x80000001U;
    uint32_t r0 = v32 << 0;
    uint32_t r2 = v32 << 2;
    uint32_t r31 = v32 >> 31;
    int32_t sr31 = ((int32_t)v32) >> 31;
    chk("shift_imm_32", r0 == 0x80000001U && r2 == 4U && r31 == 1U && sr31 == -1);

    volatile uint64_t v64 = 0x8000000000000001ULL;
    uint64_t q63 = v64 >> 63;
    int64_t sq63 = ((int64_t)v64) >> 63;
    chk("shift_imm_64", q63 == 1ULL && sq63 == -1LL);
}

/* 5. setjmp/longjmp safety with hot GPR and FP locals */
static jmp_buf g_jb;
static void do_longjmp(int v) {
    longjmp(g_jb, v);
}
static void test_setjmp(void) {
    volatile int state = 0;
    volatile double fstate = 1.25;
    int r = setjmp(g_jb);
    if (r == 0) {
        state = 77;
        fstate = fstate * 4.0 + 0.5;
        do_longjmp(9);
    }
    chk("setjmp_val", r == 9 && state == 77 && fstate == 5.5);
}

int main(void) {
    test_fp_and_calls();
    test_nan_and_bitcast();
    test_fp_cmp();
    test_int_fusion_and_edges();
    test_setjmp();
    if (g_fails != 0) {
        printf("fp_loop_res FAILED (%d)\n", g_fails);
        return 1;
    }
    printf("fp_loop_res ok\n");
    return 0;
}
