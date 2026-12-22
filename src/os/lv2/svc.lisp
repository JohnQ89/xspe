;;;; svc.lisp - LV2's calls, declared once for both sides of them.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;;   (defsvc-decl NUMBER lisp-name "name" :ret type :args ((lisp-name type) ...))
;;;;
;;;; A type is u8 .. u64 or s8 .. s64, and VOID too for :ret; an address is a u32, as every address of an LV2 process is
;;;; below 4 GiB. An argument's register is its place, r3 to r10; the result's is r3, an s32 sign-extended.
;;;;
;;;; Who reads a declaration:
;;;;   the guest's kernel   (deflv2 "name" body...), src/sys/ps3/lv2/abi.lisp: the number, the arguments, the result
;;;;   a kit on LV2         LV2_NR_name and LV2_ARGS_name of <build>/gen/lv2nums.h (tools/lv2/lv2nums.lisp): LV2_SC
;;;;                        (tools/ctil/resolute/lv2/lv2sc.h) refuses a call with another number of arguments
;;;; The names and types are those the guest's kernel had (src/sys/ps3/lv2/README.md has the sources).

(in-package :os.lv2)

(os:define-svc-table)

(defsvc-decl 802 sys-fs-read "sys_fs_read" :ret s32 :args ((fd u32) (buf u32) (nbytes u64) (nread u32)))
