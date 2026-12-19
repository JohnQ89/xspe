/* SPDX-License-Identifier: GPL-3.0-or-later */
/*
 * sysnum.h: extended portable cbc sys numbers 33..83 (src/isa/cbc/sys.lisp),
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
#ifndef XCC_SYS_THREAD_CREATE
#define XCC_SYS_THREAD_CREATE 57
#endif
#ifndef XCC_SYS_THREAD_JOIN
#define XCC_SYS_THREAD_JOIN 58
#endif
#ifndef XCC_SYS_THREAD_DETACH
#define XCC_SYS_THREAD_DETACH 59
#endif
#ifndef XCC_SYS_THREAD_SELF
#define XCC_SYS_THREAD_SELF 60
#endif
#ifndef XCC_SYS_FUTEX_WAIT
#define XCC_SYS_FUTEX_WAIT 61
#endif
#ifndef XCC_SYS_FUTEX_WAKE
#define XCC_SYS_FUTEX_WAKE 62
#endif
#ifndef XCC_SYS_GETAUXVAL
#define XCC_SYS_GETAUXVAL 63
#endif
#ifndef XCC_SYS_SOCKET
#define XCC_SYS_SOCKET 64
#endif
#ifndef XCC_SYS_BIND
#define XCC_SYS_BIND 65
#endif
#ifndef XCC_SYS_LISTEN
#define XCC_SYS_LISTEN 66
#endif
#ifndef XCC_SYS_ACCEPT
#define XCC_SYS_ACCEPT 67
#endif
#ifndef XCC_SYS_CONNECT
#define XCC_SYS_CONNECT 68
#endif
#ifndef XCC_SYS_SENDTO
#define XCC_SYS_SENDTO 69
#endif
#ifndef XCC_SYS_RECVFROM
#define XCC_SYS_RECVFROM 70
#endif
#ifndef XCC_SYS_SENDMSG
#define XCC_SYS_SENDMSG 71
#endif
#ifndef XCC_SYS_RECVMSG
#define XCC_SYS_RECVMSG 72
#endif
#ifndef XCC_SYS_SETSOCKOPT
#define XCC_SYS_SETSOCKOPT 73
#endif
#ifndef XCC_SYS_GETSOCKOPT
#define XCC_SYS_GETSOCKOPT 74
#endif
#ifndef XCC_SYS_SHUTDOWN
#define XCC_SYS_SHUTDOWN 75
#endif
#ifndef XCC_SYS_GETSOCKNAME
#define XCC_SYS_GETSOCKNAME 76
#endif
#ifndef XCC_SYS_GETPEERNAME
#define XCC_SYS_GETPEERNAME 77
#endif
#ifndef XCC_SYS_SOCKETPAIR
#define XCC_SYS_SOCKETPAIR 78
#endif
#ifndef XCC_SYS_GETADDRINFO
#define XCC_SYS_GETADDRINFO 79
#endif
#ifndef XCC_SYS_CAS128
#define XCC_SYS_CAS128 80
#endif
#ifndef XCC_SYS_WAIT_LINE
#define XCC_SYS_WAIT_LINE 81
#endif
#ifndef XCC_SYS_RDTSC
#define XCC_SYS_RDTSC 82
#endif
#ifndef XCC_SYS_SETITIMER
#define XCC_SYS_SETITIMER 83
#endif

#endif
