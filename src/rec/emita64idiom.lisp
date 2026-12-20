;;;; emita64idiom.lisp - thin AArch64 NEON DEFINSN hook layer for src/rec/emitidiom.lisp.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Supplies only AArch64 NEON instruction encodings and caller-saved register roles.
;;;; All guarded fast-path control flow, bounds/alias checking, loop skeletons, state
;;;; commit, and fallback patching live in host-neutral src/rec/emitidiom.lisp.

(in-package :rec)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun jid-host-enabled-p ()
    (and (fboundp 'rec-host-key) (eq (rec-host-key) :a64) (find-package :isa.a64) t))

  (defun jid-host-regs ()
    '(:budget 0 :cnt 1 :lim 5 :save 7 :dst 3 :src 4 :val 6 :rem 5))

  (defun jid-host-tier-specs ()
    '((0 32 32 () (16)))))

(defmacro define-rec-jit-a64-idiom-hooks ()
  (if (jid-host-enabled-p)
      `(progn
         (defun jid-host-tier () 0)

         (defun jid-host-add-imm (reg imm)
           (declare (type u8 reg) (type u32 imm))
           (rec-a64 (a64w add-addsub-imm-64 :rd reg :rn reg :imm12 imm :sh 0))
           nil)

         (defun jid-host-sub-imm (reg imm)
           (declare (type u8 reg) (type u32 imm))
           (rec-a64 (a64w sub-addsub-imm-64 :rd reg :rn reg :imm12 imm :sh 0))
           nil)

         (defun jid-host-add-reg (dst src)
           (declare (type u8 dst src))
           (rec-a64 (a64w add-addsub-shift-64 :rd dst :rn dst :rm src :shift 0 :imm6 0))
           nil)

         (defun jid-host-sub-reg (dst src)
           (declare (type u8 dst src))
           (rec-a64 (a64w sub-addsub-shift-64 :rd dst :rn dst :rm src :shift 0 :imm6 0))
           nil)

         (defun jid-host-branch-lt-imm (reg imm)
           (declare (type u8 reg) (type u32 imm))
           (rec-a64 (a64w subs-addsub-imm-64 :rd +a64-zr+ :rn reg :imm12 imm :sh 0))
           (rec-a64-bcond 3))

         (defun jid-host-branch-gt-reg (a b)
           (declare (type u8 a b))
           (rec-a64 (a64w subs-addsub-shift-64 :rd +a64-zr+ :rn b :rm a :shift 0 :imm6 0))
           (rec-a64-bcond 3))

         (defun jid-host-branch-le-reg (a b)
           (declare (type u8 a b))
           (rec-a64 (a64w subs-addsub-shift-64 :rd +a64-zr+ :rn a :rm b :shift 0 :imm6 0))
           (rec-a64-bcond 9))

         (defun jid-host-branch-z (reg)
           (declare (type u8 reg))
           (rec-a64 (a64w cbz-64 :rt reg :imm19 0))
           *rec-pos*)

         (defun jid-host-branch-nz (reg)
           (declare (type u8 reg))
           (rec-a64 (a64w cbnz-64 :rt reg :imm19 0))
           *rec-pos*)

         (defun jid-host-jmp ()
           (rec-a64 (a64w b-uncond :imm26 0))
           *rec-pos*)

         (defun jid-host-loop-ge-imm (reg imm target)
           (declare (type u8 reg) (type u32 imm target))
           (rec-a64 (a64w subs-addsub-imm-64 :rd +a64-zr+ :rn reg :imm12 imm :sh 0))
           (rec-a64 (a64w b-cond :cond 2 :imm19 (ldb (byte 19 2) (wrap 64 (- target *rec-pos*)))))
           nil)

         (defun jid-host-dec-and-loop-nz (reg target)
           (declare (type u8 reg) (type u32 target))
           (rec-a64 (a64w subs-addsub-imm-64 :rd reg :rn reg :imm12 1 :sh 0))
           (rec-a64 (a64w b-cond :cond 1 :imm19 (ldb (byte 19 2) (wrap 64 (- target *rec-pos*)))))
           nil)

         (defun jid-host-load-u8-disp (dst base disp)
           (declare (type u8 dst base) (type (signed-byte 32) disp))
           (rec-a64 (a64w ldrb-unscaled :rt dst :rn base :imm9 (ldb (byte 9 0) disp)))
           nil)

         (defun jid-host-budget-iters (insns)
           "Compute floor(chain->left / insns) in X0 (clobbers X0, X2, X3)."
           (declare (type u32 insns))
           (rec-a64 (a64w ldr-64-uimm :rt 2 :rn +a64-zr+ :imm12 12))
           (rec-a64 (a64w ldr-32-uimm :rt 0 :rn 2 :imm12 1))
           (unless (= insns 1)
             (rec-mov-imm 3 (jid-recip64 insns))
             (rec-a64 (a64w umulh :rd 0 :rn 0 :rm 3)))
           nil)

         (defun jid-host-copy-chunk (tier width)
           "Copy WIDTH bytes from [X4] to [X3] using NEON post-increment loads/stores."
           (declare (type u8 tier) (type u32 width) (ignore tier))
           (cond
             ((= width 32)
              (rec-a64 (a64w ldp-fpsimd :opc 2 :rt 0 :rt2 1 :rn 4 :imm7 2))
              (rec-a64 (a64w stp-fpsimd :opc 2 :rt 0 :rt2 1 :rn 3 :imm7 2)))
             ((= width 16)
              (rec-a64 (a64w ldr-v-q-post :size 0 :rt 0 :rn 4 :imm9 16))
              (rec-a64 (a64w str-v-q-post :size 0 :rt 0 :rn 3 :imm9 16)))
             (t
              (rec-a64 (a64w ldrb-post :rt 6 :rn 4 :imm9 1))
              (rec-a64 (a64w strb-post :rt 6 :rn 3 :imm9 1))))
           nil)

         (defun jid-host-fill-splat (tier)
           (declare (type u8 tier) (ignore tier))
           (rec-a64 (a64w dup-advsimd-gen :q 1 :imm5 1 :rn 6 :rd 0))
           nil)

         (defun jid-host-fill-chunk (tier width)
           "Store WIDTH fill bytes at [X3] using NEON post-increment stores."
           (declare (type u8 tier) (type u32 width) (ignore tier))
           (cond
             ((= width 32) (rec-a64 (a64w stp-fpsimd :opc 2 :rt 0 :rt2 0 :rn 3 :imm7 2)))
             ((= width 16) (rec-a64 (a64w str-v-q-post :size 0 :rt 0 :rn 3 :imm9 16)))
             (t            (rec-a64 (a64w strb-post :rt 6 :rn 3 :imm9 1))))
           nil)

         (defun jid-host-vec-epilogue (tier)
           (declare (type u8 tier) (ignore tier))
           nil)

         (defun jid-host-finish-chain (save-reg insns)
           "Compute ran = save-reg * insns, debit chain record, return ran in X0, jump to *rec-exit*."
           (declare (type u8 save-reg) (type u32 insns))
           (rec-mov-imm 6 insns)
           (rec-a64 (a64w madd-64 :rd 0 :rn save-reg :rm 6 :ra +a64-zr+))
           (rec-a64 (a64w ldr-64-uimm :rt 2 :rn +a64-zr+ :imm12 12))
           (rec-a64 (a64w ldr-32-uimm :rt 3 :rn 2 :imm12 1))
           (rec-a64 (a64w sub-addsub-shift-32 :rd 3 :rn 3 :rm 0 :shift 0 :imm6 0))
           (rec-a64 (a64w str-32-uimm :rt 3 :rn 2 :imm12 1))
           (rec-a64 (a64w ldr-32-uimm :rt 3 :rn 2 :imm12 4))
           (rec-a64 (a64w add-addsub-shift-32 :rd 3 :rn 3 :rm 0 :shift 0 :imm6 0))
           (rec-a64 (a64w str-32-uimm :rt 3 :rn 2 :imm12 4))
           (rec-a64 (a64w str-64-uimm :rt +a64-zr+ :rn 2 :imm12 1))
           (rec-a64 (a64w b-uncond :imm26 (ldb (byte 26 2) (wrap 64 (- *rec-exit* *rec-pos*)))))
           nil))
      '(progn)))

(define-rec-jit-a64-idiom-hooks)
