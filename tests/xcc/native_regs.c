/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Which values cbcaot (tools/cbcaot, src/rec/aot.lisp) puts in host registers and in the context: a small machine's loop,
 * whose inlined parts each have temporaries of their own, many in all and few held at once. native_regs.cmake counts
 * those of run in the disassembly; main checks what the machine did. */
#include <stdint.h>
#include <stdio.h>

#define NOINLINE __attribute__((noinline))

struct cpu {
	int64_t now, due[6], pending;
	uint32_t pc, next, cause, mask;
	uint8_t delay, trap;
	int64_t slot[32];
};

/* the function at the start of the code has no symbol of its own in the object */
NOINLINE int first(void) { return 1; }

NOINLINE uint32_t fetch(struct cpu *c, uint32_t pc) { return pc * 2654435761u + (uint32_t)c->now; }

static inline int due(struct cpu *c, int k) { return c->due[k] <= c->now; }

static inline void
put(struct cpu *c, int k, int64_t v)
{
	int64_t *s = c->slot;
	s[k & 31] = v;
}

static inline void
later(struct cpu *c, int k, int64_t n)
{
	int64_t t = c->now + n;
	if (t < c->now)
		c->trap = 1;
	c->due[k] = t;
}

static inline int
asks(struct cpu *c)
{
	uint32_t m = c->cause & c->mask;
	return (m & 0xff00) != 0;
}

static inline void
step(struct cpu *c)
{
	uint32_t pc = c->pc, w = fetch(c, pc);
	uint8_t d = c->delay;
	int64_t v = c->pending;

	c->delay = 0;
	c->next = pc + 4;
	if (d && (w & 31) != d)
		put(c, d, v);
	c->pc = c->next;
	c->pending = w >> 5;
	if ((w & 7) == 3)
		c->delay = w >> 8 & 31;
}

NOINLINE int64_t
run(struct cpu *c, int64_t end)
{
	int64_t n = 0;
	while (c->now < end) {
		for (int k = 0; k < 6; k++)
			if (due(c, k))
				later(c, k, 7 + k);
		if (asks(c)) {
			c->cause = 0;
			put(c, 1, c->pc);
		} else {
			step(c);
		}
		n++;
		c->now++;
		if (!(n & 15))
			c->cause |= 0x100;
	}
	return n;
}

int
main(void)
{
	static struct cpu c;
	int64_t h;

	c.mask = 0xff00;
	c.pc = 64;
	h = run(&c, 1000) + first();
	for (int i = 0; i < 32; i++)
		h = h * 31 + c.slot[i];
	if (h != 8304644847686811916 || c.pc != 3816) {
		printf("%lld %u\n", (long long)h, c.pc);
		return 1;
	}
	printf("native_regs ok\n");
	return 0;
}
