;;;; emitx86idiom.lisp - thin x86-64 DEFINSN hook layer for src/rec/emitidiom.lisp (AVX-512 / AVX2 / SSE2).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Supplies only x86-64 instruction encodings, feature-tier selection, and caller-saved
;;;; register roles. All guarded fast-path control flow, bounds/alias checking, loop skeletons,
;;;; state commit, and fallback patching live in host-neutral src/rec/emitidiom.lisp.

(in-package :rec)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun jid-x86-avx2-mask ()
    (if (boundp '*rec-x86-feature-bits*)
        (logior (ash 1 (rec-x86-feature-bit :avx))
                (ash 1 (rec-x86-feature-bit :avx2)))
        0))

  (defun jid-x86-avx512-mask ()
    (let* ((pkg (find-package :isa.x86))
           (fn (and pkg (find-symbol "X86-FORM-NAMED" pkg))))
      (if (and fn (boundp '*rec-x86-feature-bits*)
               (funcall fn (intern "VMOVDQU64.ZMM.ZMM/M512" pkg))
               (funcall fn (intern "VPBROADCASTB.ZMM.R32" pkg))
               (funcall fn (intern "VPCMPEQB.K.ZMM.ZMM/M512" pkg))
               (funcall fn (intern "KMOVQ.R64.K" pkg)))
          (logior (ash 1 (rec-x86-feature-bit :avx))
                  (ash 1 (rec-x86-feature-bit :avx2))
                  (ash 1 (rec-x86-feature-bit :avx512f))
                  (ash 1 (rec-x86-feature-bit :avx512bw)))
          0)))

  (defun jid-host-enabled-p ()
    (and (fboundp 'rec-host-key) (eq (rec-host-key) :x86-64) (find-package :isa.x86) t))

  (defun jid-host-regs ()
    '(:budget 0 :cnt 2 :lim 11 :save 11 :dst 8 :src 1 :val 0 :rem 2))

  (defun jid-host-tier-specs ()
    (if (/= (jid-x86-avx512-mask) 0)
        '((2 128 128 (64 32) (16))
          (1 64 64 (32) (16))
          (0 32 32 () (16)))
        '((1 64 64 (32) (16))
          (0 32 32 () (16))))))

(defmacro define-rec-jit-x86-idiom-hooks ()
  (if (jid-host-enabled-p)
      (let* ((avx2-mask (jid-x86-avx2-mask))
             (avx512-mask (jid-x86-avx512-mask))
             (has-zmm (/= avx512-mask 0)))
        `(progn
           (defun jid-host-tier ()
             "0 = SSE2 (16B), 1 = AVX2 (32B), 2 = AVX-512 (64B) gated on *rec-host-features*."
             (cond
               ,@(when has-zmm
                   `(((and (/= ,avx512-mask 0) (= (logand *rec-host-features* ,avx512-mask) ,avx512-mask)) 2)))
               ((and (/= ,avx2-mask 0) (= (logand *rec-host-features* ,avx2-mask) ,avx2-mask)) 1)
               (t 0)))

           (defun jid-x86-m (form reg base disp &optional (vvvv 0))
             (declare (type u32 form) (type u8 reg base vvvv) (type (signed-byte 32) disp))
             (rec-emit-m form reg base (rec-no-index) 1 disp vvvv 0)
             nil)

           (defun jid-x86-jcc (form)
             (declare (type u32 form))
             (rec-x86 form 0 0 0 0)
             *rec-pos*)

           (defun jid-x86-jback (form target)
             (declare (type u32 form target))
             (let ((rel (wrap 32 (- target (+ *rec-pos* 6)))))
               (declare (type u32 rel))
               (rec-x86 form 0 0 0 rel))
             nil)

           (defun jid-x86-cmp-imm (reg imm)
             (declare (type u8 reg) (type u32 imm))
             (if (< imm 128)
                 (rec-x86 (rec-form cmp.r/m64.imm8) 0 reg 0 imm)
                 (rec-x86 (rec-form cmp.r/m64.imm32) 0 reg 0 imm))
             nil)

           (defun jid-host-add-imm (reg imm)
             (declare (type u8 reg) (type u32 imm))
             (if (< imm 128)
                 (rec-x86 (rec-form add.r/m64.imm8) 0 reg 0 imm)
                 (rec-x86 (rec-form add.r/m64.imm32) 0 reg 0 imm))
             nil)

           (defun jid-host-sub-imm (reg imm)
             (declare (type u8 reg) (type u32 imm))
             (if (< imm 128)
                 (rec-x86 (rec-form sub.r/m64.imm8) 0 reg 0 imm)
                 (rec-x86 (rec-form sub.r/m64.imm32) 0 reg 0 imm))
             nil)

           (defun jid-host-add-reg (dst src)
             (declare (type u8 dst src))
             (rec-x86 (rec-form add.r/m64.r64) src dst 0 0)
             nil)

           (defun jid-host-sub-reg (dst src)
             (declare (type u8 dst src))
             (rec-x86 (rec-form sub.r/m64.r64) src dst 0 0)
             nil)

           (defun jid-host-branch-lt-imm (reg imm)
             (declare (type u8 reg) (type u32 imm))
             (jid-x86-cmp-imm reg imm)
             (jid-x86-jcc (rec-form jb.rel32)))

           (defun jid-host-branch-gt-reg (a b)
             (declare (type u8 a b))
             (rec-x86 (rec-form cmp.r/m64.r64) b a 0 0)
             (jid-x86-jcc (rec-form ja.rel32)))

           (defun jid-host-branch-le-reg (a b)
             (declare (type u8 a b))
             (rec-x86 (rec-form cmp.r/m64.r64) b a 0 0)
             (jid-x86-jcc (rec-form jbe.rel32)))

           (defun jid-host-branch-z (reg)
             (declare (type u8 reg))
             (rec-x86 (rec-form test.r/m64.r64) reg reg 0 0)
             (jid-x86-jcc (rec-form je.rel32)))

           (defun jid-host-branch-nz (reg)
             (declare (type u8 reg))
             (rec-x86 (rec-form test.r/m64.r64) reg reg 0 0)
             (jid-x86-jcc (rec-form jne.rel32)))

           (defun jid-host-jmp ()
             (rec-x86 (rec-form jmp.rel32) 0 0 0 0)
             *rec-pos*)

           (defun jid-host-loop-ge-imm (reg imm target)
             (declare (type u8 reg) (type u32 imm target))
             (jid-x86-cmp-imm reg imm)
             (jid-x86-jback (rec-form jae.rel32) target)
             nil)

           (defun jid-host-dec-and-loop-nz (reg target)
             (declare (type u8 reg) (type u32 target))
             (rec-x86 (rec-form sub.r/m64.imm8) 0 reg 0 1)
             (jid-x86-jback (rec-form jne.rel32) target)
             nil)

           (defun jid-host-load-u8-disp (dst base disp)
             (declare (type u8 dst base) (type (signed-byte 32) disp))
             (jid-x86-m (rec-form movzx.r32.r/m8) dst base disp)
             nil)

           (defun jid-host-budget-iters (insns)
             "Compute floor(chain->left / insns) in RAX (clobbers RAX=0, RCX=1, RDX=2)."
             (declare (type u32 insns))
             (rec-x86-at (rec-glue :load 64) 1 4 (rec-chain-arg) 0)
             (rec-x86-at (rec-glue :load 32) 0 1 4 0)
             (cond
               ((= insns 1) nil)
               ((= insns 2) (rec-x86 (rec-form shr.r/m64.imm8) 0 0 0 1))
               ((= insns 4) (rec-x86 (rec-form shr.r/m64.imm8) 0 0 0 2))
               ((= insns 8) (rec-x86 (rec-form shr.r/m64.imm8) 0 0 0 3))
               (t
                (rec-x86 (rec-form mov.r64.imm64) 0 2 0 (jid-recip64 insns))
                (rec-x86 (rec-form mul.r/m64) 0 2 0 0)
                (rec-mov 0 2)))
             nil)

           (defun jid-host-copy-chunk (tier width)
             "Copy WIDTH bytes from [RCX] to [R8] under TIER and advance RCX, R8 by WIDTH."
             (declare (type u8 tier) (type u32 width))
             (cond
               ,@(when has-zmm
                   `(((and (= tier 2) (= width 128))
                      (jid-x86-m (rec-form vmovdqu64.zmm.zmm/m512) 0 1 0)
                      (jid-x86-m (rec-form vmovdqu64.zmm.zmm/m512) 1 1 64)
                      (jid-x86-m (rec-form vmovdqu64.zmm/m512.zmm) 0 8 0)
                      (jid-x86-m (rec-form vmovdqu64.zmm/m512.zmm) 1 8 64))
                     ((and (= tier 2) (= width 64))
                      (jid-x86-m (rec-form vmovdqu64.zmm.zmm/m512) 0 1 0)
                      (jid-x86-m (rec-form vmovdqu64.zmm/m512.zmm) 0 8 0))))
               ((and (= tier 1) (= width 64))
                (jid-x86-m (rec-form vmovdqu.ymm.ymm/m256) 0 1 0)
                (jid-x86-m (rec-form vmovdqu.ymm.ymm/m256) 1 1 32)
                (jid-x86-m (rec-form vmovdqu.ymm/m256.ymm) 0 8 0)
                (jid-x86-m (rec-form vmovdqu.ymm/m256.ymm) 1 8 32))
               ((and (>= tier 1) (= width 32))
                (jid-x86-m (rec-form vmovdqu.ymm.ymm/m256) 0 1 0)
                (jid-x86-m (rec-form vmovdqu.ymm/m256.ymm) 0 8 0))
               ((= width 32)
                (jid-x86-m (rec-form movdqu.xmm.xmm/m128) 0 1 0)
                (jid-x86-m (rec-form movdqu.xmm.xmm/m128) 1 1 16)
                (jid-x86-m (rec-form movdqu.xmm/m128.xmm) 0 8 0)
                (jid-x86-m (rec-form movdqu.xmm/m128.xmm) 1 8 16))
               ((= width 16)
                (jid-x86-m (rec-form movdqu.xmm.xmm/m128) 0 1 0)
                (jid-x86-m (rec-form movdqu.xmm/m128.xmm) 0 8 0))
               (t
                (jid-x86-m (rec-form movzx.r32.r/m8) 0 1 0)
                (jid-x86-m (rec-form mov.r/m8.r8) 0 8 0)))
             (jid-host-add-imm 1 width)
             (jid-host-add-imm 8 width)
             nil)

           (defun jid-host-fill-splat (tier)
             "Broadcast low byte of EAX into ZMM0 / YMM0 / XMM0 for TIER."
             (declare (type u8 tier))
             (cond
               ,@(when has-zmm
                   `(((= tier 2)
                      (rec-x86 (rec-form vpbroadcastb.zmm.r32) 0 0 0 0))))
               ((= tier 1)
                (rec-x86 (rec-form movd.xmm.r/m32) 0 0 0 0)
                (rec-x86 (rec-form vpbroadcastb.ymm.xmm/m8) 0 0 0 0))
               (t
                (rec-x86 (rec-form movd.xmm.r/m32) 0 0 0 0)
                (rec-x86 (rec-form punpcklbw.xmm.xmm/m128) 0 0 0 0)
                (rec-x86 (rec-form punpcklwd.xmm.xmm/m128) 0 0 0 0)
                (rec-x86 (rec-form pshufd.xmm.xmm/m128.imm8) 0 0 0 0)))
             nil)

           (defun jid-host-fill-chunk (tier width)
             "Store WIDTH fill bytes at [R8] under TIER and advance R8 by WIDTH."
             (declare (type u8 tier) (type u32 width))
             (cond
               ,@(when has-zmm
                   `(((and (= tier 2) (= width 128))
                      (jid-x86-m (rec-form vmovdqu64.zmm/m512.zmm) 0 8 0)
                      (jid-x86-m (rec-form vmovdqu64.zmm/m512.zmm) 0 8 64))
                     ((and (= tier 2) (= width 64))
                      (jid-x86-m (rec-form vmovdqu64.zmm/m512.zmm) 0 8 0))))
               ((and (= tier 1) (= width 64))
                (jid-x86-m (rec-form vmovdqu.ymm/m256.ymm) 0 8 0)
                (jid-x86-m (rec-form vmovdqu.ymm/m256.ymm) 0 8 32))
               ((and (>= tier 1) (= width 32))
                (jid-x86-m (rec-form vmovdqu.ymm/m256.ymm) 0 8 0))
               ((= width 32)
                (jid-x86-m (rec-form movdqu.xmm/m128.xmm) 0 8 0)
                (jid-x86-m (rec-form movdqu.xmm/m128.xmm) 0 8 16))
               ((= width 16)
                (jid-x86-m (rec-form movdqu.xmm/m128.xmm) 0 8 0))
               (t
                (jid-x86-m (rec-form mov.r/m8.r8) 0 8 0)))
             (jid-host-add-imm 8 width)
             nil)

           (defun jid-host-vec-epilogue (tier)
             (declare (type u8 tier))
             (when (>= tier 1)
               (rec-x86 (rec-form vzeroupper) 0 0 0 0))
             nil)

           (defun jid-host-finish-chain (save-reg insns)
             "Compute ran = save-reg * insns, debit chain record, return ran in RAX, jump to *rec-exit*."
             (declare (type u8 save-reg) (type u32 insns))
             (rec-x86 (rec-form imul.r64.r/m64.imm32) 8 save-reg 0 insns)
             (rec-x86-at (rec-glue :load 64) 1 4 (rec-chain-arg) 0)
             (rec-x86-at (rec-form sub.r/m32.r32) 8 1 4 0)
             (rec-x86-at (rec-form add.r/m32.r32) 8 1 16 0)
             (rec-x86-at (rec-form mov.r/m64.imm32) 0 1 8 0)
             (rec-mov 0 8)
             (let ((rel (wrap 32 (- *rec-exit* (+ *rec-pos* 5)))))
               (declare (type u32 rel))
               (rec-x86 (rec-form jmp.rel32) 0 0 0 rel))
             nil)))
      '(progn)))

(define-rec-jit-x86-idiom-hooks)
