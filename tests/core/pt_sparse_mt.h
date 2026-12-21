/* pt_sparse_mt.h - test-only host helper for tests/core/pt_sparse_mt.lisp (pt_sparse_mt.c).
 * Force-included before unix.c/win32.c feature macros, so no system headers here.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#define PT_SPARSE_MT_PASTE(p, n) p##_##n
#define PT_SPARSE_MT_N(p, n) PT_SPARSE_MT_PASTE(p, n)

void PT_SPARSE_MT_N(CTIL_PREFIX, host_pt_mt_run)(__UINT32_TYPE__ n);
