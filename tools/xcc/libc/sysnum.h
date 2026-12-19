/* SPDX-License-Identifier: GPL-3.0-or-later */
/*
 * sysnum.h: extended portable cbc sys numbers 33..56 (src/isa/cbc/sys.lisp),
 * private to tools/xcc/libc so libc does not depend on ppdata.lisp updates.
 */
#ifndef XCC_LIBC_SYSNUM_H
#define XCC_LIBC_SYSNUM_H

#ifndef XCC_SYS_PREAD
#define XCC_SYS_PREAD 33
#endif
#ifndef XCC_SYS_PWRITE
#define XCC_SYS_PWRITE 34
#endif
#ifndef XCC_SYS_FSTAT
#define XCC_SYS_FSTAT 35
#endif
#ifndef XCC_SYS_LSTAT
#define XCC_SYS_LSTAT 36
#endif
#ifndef XCC_SYS_FTRUNCATE
#define XCC_SYS_FTRUNCATE 37
#endif
#ifndef XCC_SYS_FCNTL
#define XCC_SYS_FCNTL 38
#endif
#ifndef XCC_SYS_MKDIR
#define XCC_SYS_MKDIR 39
#endif
#ifndef XCC_SYS_RMDIR
#define XCC_SYS_RMDIR 40
#endif
#ifndef XCC_SYS_READLINK
#define XCC_SYS_READLINK 41
#endif
#ifndef XCC_SYS_ACCESS
#define XCC_SYS_ACCESS 42
#endif
#ifndef XCC_SYS_PATHCONF
#define XCC_SYS_PATHCONF 43
#endif
#ifndef XCC_SYS_UTIMENSAT
#define XCC_SYS_UTIMENSAT 44
#endif
#ifndef XCC_SYS_FSYNC
#define XCC_SYS_FSYNC 45
#endif
#ifndef XCC_SYS_MMAP_EX
#define XCC_SYS_MMAP_EX 46
#endif
#ifndef XCC_SYS_MUNMAP_EX
#define XCC_SYS_MUNMAP_EX 47
#endif
#ifndef XCC_SYS_MPROTECT
#define XCC_SYS_MPROTECT 48
#endif
#ifndef XCC_SYS_MINCORE
#define XCC_SYS_MINCORE 49
#endif
#ifndef XCC_SYS_MEMFD_CREATE
#define XCC_SYS_MEMFD_CREATE 50
#endif
#ifndef XCC_SYS_NANOSLEEP
#define XCC_SYS_NANOSLEEP 51
#endif
#ifndef XCC_SYS_SIGPROCMASK
#define XCC_SYS_SIGPROCMASK 52
#endif
#ifndef XCC_SYS_SIGACTION_EX
#define XCC_SYS_SIGACTION_EX 53
#endif
#ifndef XCC_SYS_IOCTL
#define XCC_SYS_IOCTL 54
#endif
#ifndef XCC_SYS_SYSCALL
#define XCC_SYS_SYSCALL 55
#endif
#ifndef XCC_SYS_PAGESIZE
#define XCC_SYS_PAGESIZE 56
#endif

#endif
