;;;; guest-sh.lisp - SuperH SH-4 address map declaration for declarative isel.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isel)

(eval-when (:compile-toplevel :load-toplevel :execute)
  ;; When privileged (SR.MD = 1) and MMU off (MMUCR.AT = 0), Dreamcast/SH-4 P0/P1/P2
  ;; main RAM ranges map directly to 29-bit physical addresses (va & #x1FFFFFFF).
  (define-guest-address-map isa.sh::sh4 isa.sh::sh4-data-xlate :address 1 :size 3
    :ranges ((#x0C000000 #x0CFFFFFF (logand va #x1FFFFFFF))
             (#x8C000000 #x8CFFFFFF (logand va #x1FFFFFFF))
             (#xAC000000 #xACFFFFFF (logand va #x1FFFFFFF)))
    :when (and (= (bit-at (isa.sh:sh-sr cpu) 30) 1)
               (= (logand (isa.sh:sh-mmucr cpu) 1) 0))))
