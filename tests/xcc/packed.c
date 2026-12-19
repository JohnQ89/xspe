/* SPDX-License-Identifier: GPL-3.0-or-later */
/* __attribute__((packed)) / __packed__ / [[gnu::packed]] + aligned(N) + C11 anonymous struct/union members:
 * verified at compile time (_Static_assert on sizeof/_Alignof/offsetof against GCC/Clang ABI) and at run time
 * (unaligned reads/writes across 16/32/64-bit ints, doubles, nested structs, and anonymous members). */
#include <stddef.h>
#include <stdint.h>

struct P1 {
	char a;
	int b;
	short c;
} __attribute__((packed));

struct __attribute__((__packed__)) P1Pre {
	char a;
	int b;
	short c;
};

struct [[gnu::packed]] P1C23 {
	char a;
	int b;
	short c;
};

struct P2 {
	char a;
	int b __attribute__((packed));
	short c;
};

struct P3 {
	char a;
	int b __attribute__((packed, aligned(2)));
	char c;
};

struct P4 {
	char a;
	int b;
} __attribute__((packed, aligned(4)));

struct Inner {
	char x;
	int y;
};

struct P5 {
	char a;
	struct Inner in;
	int z;
} __attribute__((packed));

struct P6 {
	char a;
	struct P1 p;
	char z;
};

struct P64 {
	uint8_t tag;
	uint64_t val;
	double fp;
	uint16_t tail;
} __attribute__((packed));

union U1 {
	char a;
	int b;
	char c[5];
} __attribute__((packed));

struct BF1 {
	uint8_t a;
	uint32_t b : 12;
	uint32_t c : 12;
} __attribute__((packed));

struct BF2 {
	uint8_t a;
	uint8_t b : 4;
	uint8_t c : 4;
	uint16_t d;
} __attribute__((packed));

struct AL1 {
	char a;
	_Alignas(4) int b;
} __attribute__((packed));

struct AnonOuter {
	uint8_t tag;
	union {
		uint32_t word;
		struct {
			uint16_t lo;
			uint16_t hi;
		};
	};
} __attribute__((packed));

_Static_assert(sizeof(struct P1) == 7, "P1 size");
_Static_assert(_Alignof(struct P1) == 1, "P1 align");
_Static_assert(offsetof(struct P1, a) == 0, "P1.a");
_Static_assert(offsetof(struct P1, b) == 1, "P1.b");
_Static_assert(offsetof(struct P1, c) == 5, "P1.c");

_Static_assert(sizeof(struct P1Pre) == 7, "P1Pre size");
_Static_assert(_Alignof(struct P1Pre) == 1, "P1Pre align");
_Static_assert(offsetof(struct P1Pre, b) == 1, "P1Pre.b");

_Static_assert(sizeof(struct P1C23) == 7, "P1C23 size");
_Static_assert(_Alignof(struct P1C23) == 1, "P1C23 align");
_Static_assert(offsetof(struct P1C23, b) == 1, "P1C23.b");

_Static_assert(sizeof(struct P2) == 8, "P2 size");
_Static_assert(_Alignof(struct P2) == 2, "P2 align");
_Static_assert(offsetof(struct P2, b) == 1, "P2.b");
_Static_assert(offsetof(struct P2, c) == 6, "P2.c");

_Static_assert(sizeof(struct P3) == 8, "P3 size");
_Static_assert(_Alignof(struct P3) == 2, "P3 align");
_Static_assert(offsetof(struct P3, b) == 2, "P3.b");
_Static_assert(offsetof(struct P3, c) == 6, "P3.c");

_Static_assert(sizeof(struct P4) == 8, "P4 size");
_Static_assert(_Alignof(struct P4) == 4, "P4 align");
_Static_assert(offsetof(struct P4, b) == 1, "P4.b");

_Static_assert(sizeof(struct Inner) == 8, "Inner size");
_Static_assert(_Alignof(struct Inner) == 4, "Inner align");

_Static_assert(sizeof(struct P5) == 13, "P5 size");
_Static_assert(_Alignof(struct P5) == 1, "P5 align");
_Static_assert(offsetof(struct P5, in) == 1, "P5.in");
_Static_assert(offsetof(struct P5, z) == 9, "P5.z");

_Static_assert(sizeof(struct P6) == 9, "P6 size");
_Static_assert(_Alignof(struct P6) == 1, "P6 align");
_Static_assert(offsetof(struct P6, p) == 1, "P6.p");
_Static_assert(offsetof(struct P6, z) == 8, "P6.z");

_Static_assert(sizeof(struct P64) == 19, "P64 size");
_Static_assert(_Alignof(struct P64) == 1, "P64 align");
_Static_assert(offsetof(struct P64, val) == 1, "P64.val");
_Static_assert(offsetof(struct P64, fp) == 9, "P64.fp");
_Static_assert(offsetof(struct P64, tail) == 17, "P64.tail");

_Static_assert(sizeof(union U1) == 5, "U1 size");
_Static_assert(_Alignof(union U1) == 1, "U1 align");

_Static_assert(sizeof(struct BF1) == 4, "BF1 size");
_Static_assert(_Alignof(struct BF1) == 1, "BF1 align");
_Static_assert(sizeof(struct BF2) == 4, "BF2 size");
_Static_assert(offsetof(struct BF2, d) == 2, "BF2.d");

_Static_assert(sizeof(struct AL1) == 8, "AL1 size");
_Static_assert(_Alignof(struct AL1) == 4, "AL1 align");
_Static_assert(offsetof(struct AL1, b) == 4, "AL1.b");

_Static_assert(sizeof(struct AnonOuter) == 5, "AnonOuter size");
_Static_assert(_Alignof(struct AnonOuter) == 1, "AnonOuter align");
_Static_assert(offsetof(struct AnonOuter, word) == 1, "AnonOuter.word");
_Static_assert(offsetof(struct AnonOuter, lo) == 1, "AnonOuter.lo");
_Static_assert(offsetof(struct AnonOuter, hi) == 3, "AnonOuter.hi");

int check(int k)
{
	struct P1 arr[2];
	struct P5 p5;
	struct P64 p64;
	struct AnonOuter ao;
	const unsigned char *raw;

	if (k == 0) {
		arr[0].a = 0x11;
		arr[0].b = 0x22334455;
		arr[0].c = 0x6677;
		arr[1].a = (char)0x88;
		arr[1].b = 0x12345678;
		arr[1].c = 0x3456;
		raw = (const unsigned char *)&arr[0];
		if (raw[0] != 0x11 || raw[1] != 0x55 || raw[4] != 0x22 || raw[5] != 0x77 || raw[7] != 0x88)
			return 1;
		return (arr[0].b == 0x22334455 && arr[1].b == 0x12345678 && arr[1].c == 0x3456) ? 0 : 2;
	}
	if (k == 1) {
		p5.a = 7;
		p5.in.x = 3;
		p5.in.y = 0x11223344;
		p5.z = 0x55667788;
		return (p5.a == 7 && p5.in.x == 3 && p5.in.y == 0x11223344 && p5.z == 0x55667788) ? 0 : 3;
	}
	if (k == 2) {
		p64.tag = 0x5a;
		p64.val = 0x0123456789abcdefULL;
		p64.fp = 3.25;
		p64.tail = 0xbeef;
		return (p64.tag == 0x5a && p64.val == 0x0123456789abcdefULL &&
			p64.fp == 3.25 && p64.tail == 0xbeef) ? 0 : 4;
	}
	if (k == 3) {
		ao.tag = 0xaa;
		ao.word = 0x12345678U;
		if (ao.lo != 0x5678 || ao.hi != 0x1234)
			return 5;
		ao.hi = 0xabcd;
		return (ao.tag == 0xaa && ao.word == 0xabcd5678U) ? 0 : 6;
	}
	return 99;
}

#ifdef PACKED_MAIN
int main(void)
{
	int k;
	for (k = 0; k < 4; k++) {
		int r = check(k);
		if (r != 0)
			return r;
	}
	return 0;
}
#endif
