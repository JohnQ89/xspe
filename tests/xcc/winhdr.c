/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Windows/MinGW-w64 header language, ABI layout, and builtin checks for xcc (#4410, #4543):
 * compiled by both the build's host C compiler and xcc (x86_64-sysv, x86_64-win64, aarch64-aapcs). */
#include <stddef.h>
#include <stdint.h>
#include <string.h>

#ifdef _WIN64
_Static_assert(sizeof(wchar_t) == 2, "win64 wchar_t size");
_Static_assert(sizeof(L'a') == 2, "win64 L char");
_Static_assert(sizeof(L"hi") == 6, "win64 L string");
_Static_assert(__SIZEOF_WCHAR_T__ == 2, "win64 __SIZEOF_WCHAR_T__");
_Static_assert((wchar_t)-1 > 0, "win64 wchar_t unsigned");
#ifndef __WCHAR_UNSIGNED__
#error "win64 wchar_t must be unsigned"
#endif
#elif defined(__aarch64__) || defined(__arm__)
_Static_assert(sizeof(wchar_t) == 4, "arm wchar_t size");
_Static_assert(sizeof(L'a') == 4, "arm L char");
_Static_assert(sizeof(L"hi") == 12, "arm L string");
_Static_assert(__SIZEOF_WCHAR_T__ == 4, "arm __SIZEOF_WCHAR_T__");
_Static_assert((wchar_t)-1 > 0, "arm linux wchar_t unsigned");
#ifndef __WCHAR_UNSIGNED__
#error "arm linux wchar_t must be unsigned"
#endif
#else
_Static_assert(sizeof(wchar_t) == 4, "sysv wchar_t size");
_Static_assert(sizeof(L'a') == 4, "sysv L char");
_Static_assert(sizeof(L"hi") == 12, "sysv L string");
_Static_assert(__SIZEOF_WCHAR_T__ == 4, "sysv __SIZEOF_WCHAR_T__");
#endif

/* Wide string escape length, UTF-8 / UCN wide character constants, and static wide string data */
_Static_assert(sizeof(L"a\n") == 3 * sizeof(wchar_t), "sizeof L escape");
_Static_assert(L'é' == 233, "UTF-8 L char");
_Static_assert(L'\u00e9' == 233, "UCN L char");

/* #pragma pack(push/pop/id/N) and _Pragma("pack(...)") inside macros */
#pragma pack(push, 1)
struct Pack1 {
    char a;
    int b;
    short c;
};
_Static_assert(sizeof(struct Pack1) == 7, "Pack1 size");
_Static_assert(__builtin_offsetof(struct Pack1, b) == 1, "Pack1.b off");
_Static_assert(__builtin_offsetof(struct Pack1, c) == 5, "Pack1.c off");

/* Under #pragma pack(N), GCC/clang/MinGW cap _Alignas(M) and aligned(M) at N */
struct Pack1AlignCapped {
    char a;
    _Alignas(8) int b;
};
_Static_assert(__builtin_offsetof(struct Pack1AlignCapped, b) == 1, "Pack1AlignCapped.b");
_Static_assert(sizeof(struct Pack1AlignCapped) == 5, "Pack1AlignCapped size");
_Static_assert(_Alignof(struct Pack1AlignCapped) == 1, "Pack1AlignCapped align");

#pragma pack(push, tag2, 2)
struct Pack2 {
    char a;
    int b;
};
_Static_assert(sizeof(struct Pack2) == 6, "Pack2 size");
_Static_assert(__builtin_offsetof(struct Pack2, b) == 2, "Pack2.b off");

struct Pack2AlignCapped {
    char a;
    _Alignas(8) int b;
};
_Static_assert(__builtin_offsetof(struct Pack2AlignCapped, b) == 2, "Pack2AlignCapped.b");
_Static_assert(sizeof(struct Pack2AlignCapped) == 6, "Pack2AlignCapped size");

struct Pack2Bitfield {
    char a;
    short b : 5;
    int c : 10;
    char d;
};
#ifdef _WIN64
_Static_assert(sizeof(struct Pack2Bitfield) == 10, "win64 Pack2Bitfield size");
_Static_assert(__builtin_offsetof(struct Pack2Bitfield, d) == 8, "win64 Pack2Bitfield.d");
#else
_Static_assert(sizeof(struct Pack2Bitfield) == 4, "sysv Pack2Bitfield size");
_Static_assert(__builtin_offsetof(struct Pack2Bitfield, d) == 3, "sysv Pack2Bitfield.d");
#endif

#pragma pack(push, 4)
struct Pack4 {
    char a;
    long long b;
};
_Static_assert(sizeof(struct Pack4) == 12, "Pack4 size");
_Static_assert(__builtin_offsetof(struct Pack4, b) == 4, "Pack4.b off");

#pragma pack(pop, tag2)
struct PackBack1 {
    char a;
    int b;
};
_Static_assert(sizeof(struct PackBack1) == 5, "PackBack1 size");
#pragma pack(pop)

struct PackNatural {
    char a;
    int b;
};
_Static_assert(sizeof(struct PackNatural) == 8, "PackNatural size");

/* Windows Microsoft bit-field layout vs System V bit-field layout (without #pragma pack) */
struct BfCrossType {
    char a : 4;
    int b : 4;
};
struct BfZeroAfterPlain {
    char a;
    int : 0;
    char b;
};
struct BfZeroAfterBf {
    char a : 4;
    int : 0;
    char b;
};
#ifdef _WIN64
_Static_assert(sizeof(struct BfCrossType) == 8, "win64 BfCrossType");
_Static_assert(sizeof(struct BfZeroAfterPlain) == 2, "win64 BfZeroAfterPlain");
_Static_assert(sizeof(struct BfZeroAfterBf) == 8, "win64 BfZeroAfterBf");
#else
_Static_assert(sizeof(struct BfCrossType) == 4, "sysv BfCrossType");
_Static_assert(sizeof(struct BfZeroAfterPlain) == 5, "sysv BfZeroAfterPlain");
_Static_assert(sizeof(struct BfZeroAfterBf) == 5, "sysv BfZeroAfterBf");
#endif

/* Tagged struct without declarator inside another struct is NOT an anonymous member (C11 6.7.2.1p13) */
struct OuterTaggedInner {
    int a;
    struct InnerTagOnly { int x; int y; };
    int b;
};
_Static_assert(sizeof(struct OuterTaggedInner) == 8, "tagged inner not member");
struct OuterAnonInner {
    int a;
    struct { int x; int y; };
    int b;
};
_Static_assert(sizeof(struct OuterAnonInner) == 16, "untagged inner is member");

#define DO_PACK_PUSH(n) _Pragma("pack(push, 1)")
#define DO_PACK_POP()   _Pragma("pack(pop)")
DO_PACK_PUSH(1)
struct PackOp {
    char a;
    long long b;
};
DO_PACK_POP()
_Static_assert(sizeof(struct PackOp) == 9, "PackOp size");
_Static_assert(__builtin_offsetof(struct PackOp, b) == 1, "PackOp.b off");

/* #pragma push_macro / pop_macro (both defined and previously undefined) */
#define PM_VAL 10
#pragma push_macro("PM_VAL")
#undef PM_VAL
#define PM_VAL 99
#if PM_VAL != 99
#error "PM_VAL redefined"
#endif
#pragma pop_macro("PM_VAL")
#if PM_VAL != 10
#error "PM_VAL restored"
#endif

#pragma push_macro("PM_UNDEF")
#define PM_UNDEF 42
#if PM_UNDEF != 42
#error "PM_UNDEF defined"
#endif
#pragma pop_macro("PM_UNDEF")
#ifdef PM_UNDEF
#error "PM_UNDEF must be undefined again"
#endif

/* defined() produced by macro expansion where the tested macro is defined empty */
#define __TEST_ONLYSPECIAL
#define TEST_PROLOG(n) (!defined(__TEST_DEF_##n)) && ((!defined(__TEST_ONLYSPECIAL)) || (defined(__TEST_ONLYSPECIAL) && defined(__TEST_SPEC_##n)))
#if TEST_PROLOG(nope)
#error "TEST_PROLOG(nope) must be 0"
#endif
#define __TEST_SPEC_yes
#if !TEST_PROLOG(yes)
#error "TEST_PROLOG(yes) must be 1"
#endif

/* __has_builtin accuracy */
#ifndef __has_builtin
#error "__has_builtin must be defined"
#endif
#if !__has_builtin(__builtin_bswap32) || !__has_builtin(__sync_fetch_and_add) || !__has_builtin(__builtin_fabsf)
#error "expected builtins missing"
#endif
#if !__has_builtin(__builtin_parityl) || !__has_builtin(__builtin_ffsl)
#error "parityl/ffsl missing"
#endif
#if __has_builtin(__no_such_builtin_ever) || __has_builtin(__sync_nonexistent_foo)
#error "unknown builtin must be 0"
#endif
#if defined(__aarch64__) || defined(__arm__)
#if __has_builtin(__builtin_ia32_sfence)
#error "ia32 builtin must be 0 off x86"
#endif
#endif

/* MSVC fixed-width keywords on Windows only; normal typedef identifiers on Linux */
#ifdef _WIN64
_Static_assert(sizeof(__int8) == 1, "__int8");
_Static_assert(sizeof(__int16) == 2, "__int16");
_Static_assert(sizeof(__int32) == 4, "__int32");
_Static_assert(sizeof(__int64) == 8, "__int64");
__declspec(align(16)) struct DeclAlign16 {
    int x;
};
_Static_assert(_Alignof(struct DeclAlign16) == 16, "DeclAlign16 align");
_Static_assert(sizeof(struct DeclAlign16) == 16, "DeclAlign16 size");
typedef int (__stdcall *win_cb_t)(void *__unaligned p, int x);
__declspec(dllimport) int __cdecl fake_win_import(int x);
#else
typedef int __int32;
typedef int64_t __int64;
typedef int8_t __int8;
_Static_assert(sizeof(__int32) == 4 && sizeof(__int64) == 8 && sizeof(__int8) == 1, "linux typedef __intN");
#endif

struct AttrAlignOf {
    long long ll __attribute__((__aligned__(__alignof__(long long))));
    double d __attribute__((__aligned__(__alignof__(double))));
};
_Static_assert(_Alignof(struct AttrAlignOf) >= 8, "AttrAlignOf align");

static inline __attribute__((__always_inline__)) __signed int add_signed(__signed int a, __signed int b) {
    __extension__ int r = a + b;
    __extension__ r = r + 1;
    return r;
}

/* Static global initialiser with &arr[idx], wide strings, and float builtin constants */
static int g_arr[6] = { 10, 20, 30, 40, 50, 60 };
static int *g_ptr3 = &g_arr[3];
static const wchar_t g_wstr[] = L"a\n";
static const wchar_t *g_wptr = L"hi";
static float g_finf = __builtin_inff();
static double g_dinf = __builtin_huge_val();
static float g_fnan = __builtin_nanf("0x123");

/* __asm__("label") symbol renaming on objects, extern objects, functions, and static functions */
int hid_obj __asm__("vis9_obj") = 4;
extern int ext_hid_obj __asm__("ext_vis_obj");
int ext_vis_obj = 6;
int real_target_fn(int x) { return x * 3 + 1; }
int aliased_fn(int x) __asm__("real_target_fn");
static int s_aliased_fn(int x) __asm__("s_real_fn");
static int s_aliased_fn(int x) { return x + 5; }

/* Uncalled gnu_inline function containing extended inline asm must parse and be dead-stripped */
extern __inline__ __attribute__((__always_inline__, __gnu_inline__)) void unused_intrin_asm(int v) {
    __asm__ __volatile__("int $0x29" :: "c"(v));
}

int check_winhdr(void) {
    int acc = 0;
    /* &arr[idx] global init */
    if (*g_ptr3 != 40) return 1;

    /* __asm__("label") on functions and objects */
    if (aliased_fn(7) != 22) return 2;
    if (hid_obj != 4) return 25;
    if (ext_hid_obj != 6) return 26;
    if (s_aliased_fn(4) != 9) return 27;

    /* wide string static data */
    if (g_wstr[0] != L'a' || g_wstr[1] != L'\n' || g_wstr[2] != 0) return 28;
    if (g_wptr[0] != L'h' || g_wptr[1] != L'i' || g_wptr[2] != 0) return 29;

    /* static float builtin initialisers & __builtin_nanf payload bits */
    if (!(g_finf > 1e30f)) return 30;
    if (!(g_dinf > 1e300)) return 31;
    uint32_t sbits = 0, rbits = 0;
    memcpy(&sbits, &g_fnan, 4);
    float rnan = __builtin_nanf("0x123");
    memcpy(&rbits, &rnan, 4);
    if (sbits != 0x7FC00123U) return 32;
    if (rbits != 0x7FC00123U) return 33;

    /* __builtin_parityl / __builtin_ffsl */
    if (__builtin_parityl(7UL) != 1 || __builtin_parityl(3UL) != 0) return 34;
    if (__builtin_ffsl(8L) != 4 || __builtin_ffsl(0L) != 0) return 35;

    /* inline + __extension__ */
    if (add_signed(4, 5) != 10) return 3;

    /* __sync_* builtins */
    int v = 10;
    if (__sync_fetch_and_add(&v, 5) != 10 || v != 15) return 4;
    if (__sync_sub_and_fetch(&v, 3) != 12 || v != 12) return 5;
    if (__sync_val_compare_and_swap(&v, 12, 20) != 12 || v != 20) return 6;
    if (__sync_bool_compare_and_swap(&v, 99, 1) != 0 || v != 20) return 7;
    if (__sync_bool_compare_and_swap(&v, 20, 30) != 1 || v != 30) return 8;
    if (__sync_fetch_and_or(&v, 1) != 30 || v != 31) return 9;
    if (__sync_fetch_and_and(&v, 15) != 31 || v != 15) return 10;
    if (__sync_fetch_and_xor(&v, 5) != 15 || v != 10) return 11;
    if (__sync_lock_test_and_set(&v, 77) != 10 || v != 77) return 12;
    __sync_lock_release(&v);
    if (v != 0) return 13;
    __sync_synchronize();

    /* __builtin_abs / labs / llabs */
    if (__builtin_abs(-42) != 42 || __builtin_abs(42) != 42) return 14;
    if (__builtin_labs(-1000L) != 1000L) return 15;
    if (__builtin_llabs(-10000000000LL) != 10000000000LL) return 16;

    /* math builtins */
    if (__builtin_fabsf(-3.5f) != 3.5f) return 17;
    if (__builtin_fabs(-7.25) != 7.25) return 18;
    if (__builtin_copysignf(2.0f, -1.0f) != -2.0f) return 19;
    if (__builtin_copysign(4.5, -1.0) != -4.5) return 20;
    float inf = __builtin_inff();
    if (!(inf > 1e30f)) return 21;
    double hv = __builtin_huge_val();
    if (!(hv > 1e300)) return 22;
    float nf = __builtin_nanf("");
    if (nf == nf) return 23;

    /* fence builtins (x86 only) */
#if defined(__x86_64__) || defined(__i386__)
    __builtin_ia32_sfence();
    __builtin_ia32_lfence();
    __builtin_ia32_mfence();
#endif

    /* packed struct runtime check */
    struct Pack1 p1;
    p1.a = 1;
    p1.b = 0x12345678;
    p1.c = 0x1234;
    acc = p1.a + (p1.b & 0xFF) + (p1.c & 0xFF);
    if (acc != 1 + 0x78 + 0x34) return 24;

    return 0;
}

#ifdef WINHDR_MAIN
int main(void) { return check_winhdr(); }
#endif
