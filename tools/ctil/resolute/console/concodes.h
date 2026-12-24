/* concodes.h - host_fs_*'s answers and flags, which a system's primitives under conhost.h speak.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#ifndef CTIL_CONCODES_H
#define CTIL_CONCODES_H

/* what host_fs_* answer (src/lib/hosts.lisp) */
enum { CON_FS_ENOENT = -1, CON_FS_EEXIST = -2, CON_FS_EISDIR = -3, CON_FS_EBADF = -4, CON_FS_EIO = -5,
       CON_FS_EMFILE = -6, CON_FS_EINVAL = -7, CON_FS_ENOTDIR = -8, CON_FS_ENOTEMPTY = -9 };

/* the flags of host_fs_open (and, on LV2, of sys_fs_open) */
#define CON_O_ACC 3u
#define CON_O_WRONLY 1u
#define CON_O_CREATE 0100u
#define CON_O_EXCLUDE 0200u
#define CON_O_EMPTY 01000u

#endif
