/* count.c - a call that src/os/lv2/svc.lisp declares, with its arguments and, under WRONG, with one less.
 * SPDX-License-Identifier: GPL-3.0-or-later */
#include "lv2sc.h"

int64_t call(uint32_t fd, void *p, uint64_t n, uint64_t *done);
int64_t call(uint32_t fd, void *p, uint64_t n, uint64_t *done)
{
#ifdef WRONG
	(void)done;
	return LV2_SC(sys_fs_read, fd, lv2_ptr(p), n);
#else
	return LV2_SC(sys_fs_read, fd, lv2_ptr(p), n, lv2_ptr(done));
#endif
}
