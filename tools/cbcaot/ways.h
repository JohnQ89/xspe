/* ways.h - the way in to a function of the image, for a host that calls its address.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * A function's address is the bitcode's, so the host's call lands on the function's own first word, 8 bytes
 * that no block and no interpreter reads. way_in writes there how to reach the function's slot, which holds
 * cbc_aot_enter and the function's descriptor; cbc_aot_enter finds the descriptor from what the jump left. The
 * slots lie after the image's memory, its .bss too, so the jump must reach over all of it: ctil's is about
 * 950 MiB. For both runtimes, runtime.c and linux_rt.c. */
#ifndef CBCAOT_WAYS_H
#define CBCAOT_WAYS_H
#include <stdint.h>

#if defined(__x86_64__)
#define WAY_BYTES 16u /* a slot: cbc_aot_enter, the descriptor */
#define WAY_REACH "2 GiB"
#elif defined(__aarch64__)
/* a stub: ldr x16, [x17, #16]; br x16; nop; nop; cbc_aot_enter; the descriptor. A page each: adrp gives a page's
 * address and leaves the other of the word's two instructions for the branch (a b alone reaches 128 MiB) */
#define WAY_BYTES 4096u
#define WAY_REACH "4 GiB"
#elif defined(__riscv) && __riscv_xlen == 64
#define WAY_BYTES 32u /* a stub: auipc t1, 0; ld t0, 16(t1); jr t0; nop; cbc_aot_enter; the descriptor */
#define WAY_REACH "2 GiB"
#else
#error "cbcaot's runtime has a way in for x86-64, AArch64, and RISC-V 64 only (tools/xcc/README.md, N2)"
#endif

/* the way in at SLOT for the function at PC: ENTER is cbc_aot_enter, DESC the function's descriptor -> 0, or
 * -1 with nothing written when SLOT is not within WAY_REACH of PC */
static int way_in(uint64_t *slot, uint64_t pc, uint64_t enter, uint64_t desc)
{
	uint64_t to = (uint64_t)(uintptr_t)slot;
	uint8_t *at = (uint8_t *)(uintptr_t)pc;
#if defined(__x86_64__)
	/* call [rip+disp32]: 6 bytes */
	static const uint8_t call[2] = {0xFF, 0x15};
	int64_t disp = (int64_t)(to - (pc + 6));
	int32_t d32 = (int32_t)disp;

	if (disp != d32)
		return -1;
	slot[0] = enter;
	slot[1] = desc;
	memcpy(at, call, 2);
	memcpy(at + 2, &d32, 4);
#elif defined(__aarch64__)
	/* adrp x17, slot; br x17 */
	static const uint32_t stub[4] = {0xF9400A30u, 0xD61F0200u, 0xD503201Fu, 0xD503201Fu};
	int64_t pages = (int64_t)(to >> 12) - (int64_t)(pc >> 12);
	uint32_t jump[2] = {0x90000011u | ((uint32_t)pages & 3u) << 29 | ((uint32_t)(pages >> 2) & 0x7FFFFu) << 5,
			    0xD61F0220u};

	if (pages < -((int64_t)1 << 20) || pages >= (int64_t)1 << 20 || (to & 4095) != 0)
		return -1;
	memcpy(slot, stub, 16);
	slot[2] = enter;
	slot[3] = desc;
	memcpy(at, jump, 8);
#else
	/* auipc t1, hi20; jr lo12(t1) */
	static const uint32_t stub[4] = {0x00000317u, 0x01033283u, 0x00028067u, 0x00000013u};
	int64_t disp = (int64_t)(to - pc);
	uint32_t hi20 = ((uint32_t)(disp + 0x800) >> 12) & 0xFFFFFu, lo12 = (uint32_t)disp & 0xFFFu;
	uint32_t jump[2] = {0x00000317u | (hi20 << 12), 0x00030067u | (lo12 << 20)};

	if (disp < -((int64_t)1 << 31) || disp >= ((int64_t)1 << 31) - 0x800)
		return -1;
	memcpy(slot, stub, 16);
	slot[2] = enter;
	slot[3] = desc;
	memcpy(at, jump, 8);
#endif
	return 0;
}
#endif
