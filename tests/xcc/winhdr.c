/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Windows/MinGW-w64 header language & builtin checks for xcc (#4410 PR 1):
 * wchar_t width, #pragma pack + _Pragma, #pragma push_macro/pop_macro, defined() out of macros with empty
 * definitions, __has_builtin, __int64..__int8, __declspec, aligned(__alignof__(...)), __asm__ label rename,
 * gnu_inline + deferred inline asm, __sync_* and math/abs/fence builtins, and constant &arr[i]. */
#include <stddef.h>
#include <stdint.h>

#ifdef _WIN64
_Static_assert(sizeof(wchar_t) == 2, "win64 wchar_t size");
_Static_assert(sizeof(L'a') == 2, "win64 L char");
_Static_assert(sizeof(L"hi") == 6, "win64 L string");
_Static_assert(__SIZEOF_WCHAR_T__ == 2, "win64 __SIZEOF_WCHAR_T__");
#ifndef __WCHAR_UNSIGNED__
#error "win64 wchar_t must be unsigned"
#endif
#else
_Static_assert(sizeof(wchar_t) == 4, "sysv wchar_t size");
_Static_assert(sizeof(L'a') == 4, "sysv L char");
_Static_assert(sizeof(L"hi") == 12, "sysv L string");
_Static_assert(__SIZEOF_WCHAR_T__ == 4, "sysv __SIZEOF_WCHAR_T__");
#endif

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

struct Pack1AlignOverride {
    char a;
    _Alignas(8) int b;
};
_Static_assert(__builtin_offsetof(struct Pack1AlignOverride, b) == 8, "Pack1AlignOverride.b");
_Static_assert(sizeof(struct Pack1AlignOverride) == 16, "Pack1AlignOverride size");

#pragma pack(push, tag2, 2)
struct Pack2 {
    char a;
    int b;
};
_Static_assert(sizeof(struct Pack2) == 6, "Pack2 size");
_Static_assert(__builtin_offsetof(struct Pack2, b) == 2, "Pack2.b off");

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

/* __has_builtin */
#ifndef __has_builtin
#error "__has_builtin must be defined"
#endif
#if !__has_builtin(__builtin_bswap32) || !__has_builtin(__sync_fetch_and_add) || !__has_builtin(__builtin_fabsf)
#error "expected builtins missing"
#endif
#if __has_builtin(__no_such_builtin_ever)
#error "unknown builtin must be 0"
#endif

/* MSVC fixed-width keywords, __signed, __forceinline, __declspec, aligned(__alignof__) */
_Static_assert(sizeof(__int8) == 1, "__int8");
_Static_assert(sizeof(__int16) == 2, "__int16");
_Static_assert(sizeof(__int32) == 4, "__int32");
_Static_assert(sizeof(__int64) == 8, "__int64");

__declspec(align(16)) struct DeclAlign16 {
    int x;
};
_Static_assert(_Alignof(struct DeclAlign16) == 16, "DeclAlign16 align");
_Static_assert(sizeof(struct DeclAlign16) == 16, "DeclAlign16 size");

struct AttrAlignOf {
    long long ll __attribute__((__aligned__(__alignof__(long long))));
    double d __attribute__((__aligned__(__alignof__(double))));
};
_Static_assert(_Alignof(struct AttrAlignOf) >= 8, "AttrAlignOf align");

static __forceinline __signed int add_signed(__signed int a, __signed int b) {
    __extension__ int r = a + b;
    __extension__ r = r + 1;
    return r;
}

#ifdef _WIN64
typedef int (__stdcall *win_cb_t)(void *__unaligned p, int x);
__declspec(dllimport) int __cdecl fake_win_import(int x);
#endif

/* Static global initialiser with &arr[idx] */
static int g_arr[6] = { 10, 20, 30, 40, 50, 60 };
static int *g_ptr3 = &g_arr[3];

/* __asm__("label") symbol renaming */
int real_target_fn(int x) { return x * 3 + 1; }
int aliased_fn(int x) __asm__("real_target_fn");

/* Uncalled gnu_inline function containing extended inline asm must parse and be dead-stripped */
extern __inline__ __attribute__((__always_inline__, __gnu_inline__)) void unused_intrin_asm(int v) {
    __asm__ __volatile__("int $0x29" :: "c"(v));
}

int check_winhdr(void) {
    int acc = 0;
    /* &arr[idx] global init */
    if (*g_ptr3 != 40) return 1;

    /* __asm__("label") call */
    if (aliased_fn(7) != 22) return 2;

    /* __forceinline + __extension__ */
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

    /* fence builtins */
    __builtin_ia32_sfence();
    __builtin_ia32_lfence();
    __builtin_ia32_mfence();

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
