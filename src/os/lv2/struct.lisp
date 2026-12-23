;;;; struct.lisp - the structs of LV2's calls that both sides of them use.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :os.lv2)

;; sys_fs_stat's and sys_fs_fstat's: 52 bytes, its 64-bit words on 4
(define-guest-struct cell-fs-stat (:pack 4)
  (mode s32) (uid s32) (gid s32) (atime s64) (mtime s64) (ctime s64) (size u64) (blksize u64))

;; sys_fs_readdir's: a name of a folder, a NUL after it
(define-guest-struct cell-fs-dirent
  (d-type u8) (d-namlen u8) (d-name u8 256))

;; what LV2 reads of an SPU's thread: its program (sys_spu_thread_initialize's image), the program's pieces, its group's and its own
;; attributes, its arguments. A kit's side of it (sputhread.lisp); the guest's kernel, src/sys/ps3/lv2/sputhr.lisp, reads the same offsets
(define-guest-struct sys-spu-image (type u32) (entry u32) (segs u32) (nsegs u32))
(define-guest-struct sys-spu-segment (type u32) (ls u32) (size u32) (pad u32) (addr u32) (addr-rest u32))
(define-guest-struct sys-spu-group-attribute (nsize u32) (name u32) (type u32) (container u32))
(define-guest-struct sys-spu-thread-attribute (name u32) (nsize u32) (option u32))
(define-guest-struct sys-spu-thread-argument (arg u64 4))
