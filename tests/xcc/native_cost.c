/* SPDX-License-Identifier: GPL-3.0-or-later */
/* What cbcaot (tools/cbcaot, src/rec/aot.lisp) spends on a function's native code, one kind of cost a function:
 * native_cost.cmake counts it in the disassembly, and main checks every answer, the edge values too (a constant
 * that sign-extends, an address stored at itself, an element before the array's first). */
#include <stdint.h>
#include <stdio.h>
#include <sys/mman.h>

#define NOINLINE __attribute__((noinline))

struct pair { int32_t lo, hi; int64_t wide; };

uint8_t g8 = 200;
uint16_t g16 = 60000;
uint32_t g32 = 4000000000u;
int64_t g64 = -5;
int64_t other64 = 7;
double gd = 1.5, ge = 0.25;
float gf = 3.0f;
void *self;
struct pair gp = { 3, -4, 1ll << 40 };
int64_t table[8] = { 1, 2, 4, 8, 16, 32, 64, 128 };
uint8_t bytes[16] = { 9, 8, 7, 6, 5, 4, 3, 2, 1 };

/* the function at the start of the code has no symbol of its own in the object */
NOINLINE int first(void) { return 1; }

/* a global's address is known: each access is one operand, with no register for the address */
NOINLINE uint64_t addr_load(void) { return g8 + (uint64_t)g16 + g32 + (uint64_t)g64; }
NOINLINE void addr_store(uint64_t v) { g8 = (uint8_t)v; g16 = (uint16_t)v; g32 = (uint32_t)v; g64 = (int64_t)v; }
NOINLINE void addr_const(void) { g8 = 0xAB; g16 = 0xCDEF; g32 = 0x89ABCDEFu; g64 = -2; other64 = 0x7FFFFFFF; }
NOINLINE void addr_bump(void) { g32 += 3; g64 ^= other64; gp.hi -= 9; gp.wide += gp.lo; }
NOINLINE int addr_test(void) { return g8 == 200 ? 1 : g32 > 5 ? 2 : g64 < other64 ? 3 : 4; }
NOINLINE int64_t addr_index(int64_t i) { return table[i] + bytes[i]; }
NOINLINE void addr_index_store(int64_t i, int64_t v) { table[i] = v; bytes[i] = 0x81; }
NOINLINE double addr_float(double x) { gd = gd * x + ge; return gd - gf; }
NOINLINE void addr_self(void) { self = &self; }
/* a displacement is 32 bits that the host extends by its sign, so an address of 2^31 or more stays in a register */
NOINLINE int32_t addr_far(void) { return *(volatile int32_t *)0x7FFFFFF8 - *(volatile int32_t *)0x80000008ull; }
NOINLINE void addr_far_store(int32_t v) { *(volatile int32_t *)0x7FFFFFF8 = v; *(volatile int32_t *)0x80000008ull = v ^ 5; }
NOINLINE int32_t addr_farthest(void) { return *(volatile int32_t *)0x8000000000000000ull; }

/* a constant several blocks read is known in each: every reader takes it as an immediate, and no register holds it */
NOINLINE uint64_t
const_far(const uint64_t *p, int64_t n)
{
	uint64_t s = 0, k = 0x12345;
	for (int64_t i = 0; i < n; i++) {
		if (p[i] & 2)
			s += p[i] & k;
		else if (p[i] == k)
			s ^= k;
		else
			s -= p[i] ^ k;
	}
	return s;
}
/* or the same one from every way there */
NOINLINE int
const_meet(uint64_t a, uint64_t b)
{
	uint64_t k = a & 1 ? 0x34567 : 0x34567;
	if (a > k)
		return 2;
	if (b > k)
		return 3;
	return (int)((a + b) ^ k);
}
/* so is one stored */
NOINLINE void
const_store(uint64_t *p, uint32_t *q, int64_t n)
{
	for (int64_t i = 0; i < n; i++) {
		if (q[i] > 9)
			p[i] = 0x23456;
		else
			q[i] = 0x23456;
	}
}
/* the constant first (k < x, k - x), a negative one, one of 32 bits with its top bit set, a shift's count */
NOINLINE int64_t
const_edge(int64_t x, uint32_t y, int n)
{
	int64_t r = 0;
	while (n-- > 0) {
		if (x > -77777)
			r += -77777 - x;
		if (y > 0x89ABCDEFu)
			r ^= y & 0x89ABCDEFu;
		if (77777 > (uint64_t)x)
			r += (int64_t)((uint64_t)x << 13) >> 7;
		x -= 0x7FFFFFFF;
		y += 0x89ABCDEFu;
	}
	return r;
}
/* a division and a remainder write the register that held a constant: it is not known past them */
static uint64_t seen;
NOINLINE uint64_t note(uint64_t x) { seen = seen * 31 + x; return x; }
NOINLINE uint32_t
const_past_div(uint32_t a, uint32_t b, int way)
{
	uint32_t l = 104;
	note(l);
	if (way == 1) {
		l = a / b;
		note(1);
		if (l < 64)
			note(2);
	} else if (way == 2) {
		l = a % b;
		note(3);
		if (l < 64)
			note(4);
	} else if (way == 3) {
		l = (uint32_t)((int32_t)a / (int32_t)b);
		note(5);
		if (l < 64)
			note(6);
	}
	note(l);
	return l;
}

static int bad;

static void
eq(const char *what, int64_t got, int64_t want)
{
	if (got != want) {
		printf("%s: %lld, not %lld\n", what, (long long)got, (long long)want);
		bad = 1;
	}
}

/* memory whose base another word holds, as an emulator's RAM: each access is that base plus the index. The sum of a
 * loaded value and another is a value, and there the load may be the addition's own operand */
struct machine {
	uint8_t *ram;
	uint64_t count;
};
static uint8_t ram[64];
static struct machine box = { ram, 5 };
NOINLINE uint32_t base_read(struct machine *m, uint32_t i) { return m->ram[i]; }
NOINLINE uint32_t base_read_wide(struct machine *m, uint32_t i) { return *(uint32_t *)(m->ram + i); }
NOINLINE void base_write(struct machine *m, uint32_t i, uint32_t v) { m->ram[i] = (uint8_t)v; }
NOINLINE uint64_t loaded_sum(struct machine *m, uint64_t i) { return m->count + i; }

int
main(void)
{
	eq("first", first(), 1);
	eq("load", (int64_t)addr_load(), 200 + 60000 + 4000000000ll - 5);
	eq("test 1", addr_test(), 1);
	addr_store(0x123456789ABCDEF0ull);
	eq("store 8", g8, 0xF0);
	eq("store 16", g16, 0xDEF0);
	eq("store 32", g32, 0x9ABCDEF0ll);
	eq("store 64", g64, 0x123456789ABCDEF0ll);
	eq("test 2", addr_test(), 2);
	addr_const();
	eq("const 8", g8, 0xAB);
	eq("const 16", g16, 0xCDEF);
	eq("const 32", g32, 0x89ABCDEFll);
	eq("const 64", g64, -2);
	eq("const 64 positive", other64, 0x7FFFFFFF);
	addr_bump();
	eq("bump 32", g32, 0x89ABCDF2ll);
	eq("bump 64", g64, -2ll ^ 0x7FFFFFFF);
	eq("bump field", gp.hi, -13);
	eq("bump wide", gp.wide, (1ll << 40) + 3);
	g32 = 5;
	eq("test 3", addr_test(), 3);
	g64 = other64;
	eq("test 4", addr_test(), 4);
	eq("index", addr_index(3), 8 + 6);
	addr_index_store(7, -9);
	eq("index store", addr_index(7), -9 + 0x81);
	eq("float", (int64_t)(addr_float(2.0) * 100), 25);
	addr_self();
	eq("self", self == (void *)&self, 1);
	{
		static const uint64_t in[5] = { 0x12345, 0x12344, 0x12346, 7, 0xFFFFFFFFFFFFFFFEull };
		uint64_t out[4] = { 1, 2, 3, 4 };
		uint32_t q[4] = { 9, 10, 0, 0xFFFFFFFFu };
		uint64_t want = 0;
		for (int i = 0; i < 5; i++)   /* one block a value: the constant comes from memory */
			want = in[i] & 2 ? want + (in[i] & in[0]) : in[i] == in[0] ? want ^ in[0] : want - (in[i] ^ in[0]);
		eq("far", (int64_t)const_far(in, 5), (int64_t)want);
		const_store(out, q, 4);
		eq("stored 0", (int64_t)out[0], 1);
		eq("stored 1", (int64_t)out[1], 0x23456);
		eq("stored 2", q[2], 0x23456);
		eq("stored 3", (int64_t)out[3], 0x23456);
		eq("kept", q[3], 0xFFFFFFFFll);
		eq("meet 15", const_meet(0x34566, 2), 15);
		eq("meet 2", const_meet(0x34568, 0), 2);
		eq("meet 3", const_meet(1, 0x34568), 3);
		eq("meet 0", const_meet(1, 0x34566), 0);
		eq("no division", const_past_div(1000, 77, 0), 104);
		eq("quotient", const_past_div(1000, 77, 1), 12);
		eq("quotient past 64", const_past_div(9999, 13, 1), 769);
		eq("signed quotient", const_past_div(1000, 77, 3), 12);
		eq("signed quotient past 64", const_past_div(9999, 13, 3), 769);
		eq("remainder", const_past_div(9999, 13, 2), 2);
		eq("remainder past 64", const_past_div(1000, 77, 2), 76);
		eq("branches taken", (int64_t)seen, 2075261953900141628ll);
		eq("edge", const_edge(5, 0x89ABCDF0u, 3), -11118908);
	}
	/* a page on each side of 2^31. Nothing can lie at 2^63: its reader is not run, its code is read */
	if (mmap((void *)0x7FFFF000, 0x2000, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0) ==
	    (void *)0x7FFFF000) {
		volatile uintptr_t page = 0x1000;

		addr_far_store(1000);
		eq("below 2^31", *(int32_t *)(0x80000000ull - page + 0xFF8), 1000);
		eq("past 2^31", *(int32_t *)(0x7FFFF000ull + page + 8), 1000 ^ 5);
		eq("both", addr_far(), 1000 - (1000 ^ 5));
	} else {
		printf("no memory at 2^31\n");
		bad = 1;
	}
	if (g8 == 1)
		addr_farthest();
	base_write(&box, 7, 0x1A5);
	base_write(&box, 8, 0x3C);
	eq("a byte through the base", base_read(&box, 7), 0xA5);
	eq("a word through the base", base_read_wide(&box, 7), 0x3CA5);
	eq("a loaded value and another", (int64_t)loaded_sum(&box, 37), 42);
	if (!bad)
		printf("native_cost ok\n");
	return bad;
}
