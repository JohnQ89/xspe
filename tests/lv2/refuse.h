/* refuse.h - LV2 as rename.c wants it, included before each file of its second build: a rename onto what is there is
 * refused, as [RPCS3] has it (lv2/sys_fs.cpp, facts only), and the power goes after a number of changes to the disk.
 * SPDX-License-Identifier: GPL-3.0-or-later */
#if !defined(XSPE_TESTS_LV2_REFUSE_H) && !defined(__ASSEMBLER__) /* (the program has an assembly file too) */
#define XSPE_TESTS_LV2_REFUSE_H

#include "lv2sc.h"

extern int32_t cut_after; /* the renames and removals that still happen, -1: all */
extern uint32_t refused;  /* the renames refused */

static inline int64_t refusing_sc(uint64_t nr, uint64_t a, uint64_t b, uint64_t c, uint64_t d, uint64_t e, uint64_t f,
				  uint64_t g, uint64_t h)
{
	_Alignas(8) uint8_t st[64];
	if (nr == LV2_NR_sys_fs_rename || nr == LV2_NR_sys_fs_unlink) {
		if (!cut_after)
			return (int32_t)0x8001002B; /* EIO */
		if (nr == LV2_NR_sys_fs_rename && !lv2_sc(LV2_NR_sys_fs_stat, b, lv2_ptr(st), 0, 0, 0, 0, 0, 0)) {
			refused++;
			return (int32_t)0x80010014; /* EEXIST */
		}
		if (cut_after > 0)
			cut_after--;
	}
	return lv2_sc(nr, a, b, c, d, e, f, g, h);
}
#define lv2_sc refusing_sc

#endif
