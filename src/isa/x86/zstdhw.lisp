;;;; zstdhw.lisp - emit native x86-64 Zstd (XXH64, 4-stream Huffman, FSE sequence) kernels.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4380): Zstandard on one host. Wanted: one body for every host, its blocks independent.
;;;;
;;;; Emits System V x86-64 ABI kernels (callable via host-code-run-spans):
;;;;   void kernel(const uint8_t *src, uint8_t *dst, const uint8_t *aux,
;;;;               const uint8_t *tbl, uint64_t *state)
;;;;     rdi (7): src, rsi (6): dst, rdx (2): aux, rcx (1): tbl, r8 (8): state
;;;;
;;;; Every instruction is emitted exclusively through x86-emit / x86-emit-mem using
;;;; DEFINSN forms discovered by core:decomp-plan (VEX+BMI2 or baseline SSSE3).

(in-package :isa.x86)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(x86-emit-decomp-xxh64 x86-emit-decomp-zst-huf4x x86-emit-decomp-zst-seq))

  ;;; ---- 1. XXH64 (seed 0) native kernel (AVX-512DQ+VL 4-lane XMM or scalar 4-lane) ----------
  ;;;
  ;;; tbl[  0.. 39]: p1, p2, p3, p4, p5 (5 x u64 LE)
  ;;; tbl[ 48.. 63]: [p1, p1], tbl[64..79]: [p2, p2], tbl[80..95]: [p1+p2, p2], tbl[96..111]: [0, -p1]
  ;;; state[0] = n (in, byte length >= 32), state[1] = hash (out)
  (defun x86-emit-decomp-xxh64 (plan)
    "Emit a System V x86-64 XXH64 seed-0 kernel from PLAN -> (values bytes len req pad)."
    (let* ((lalign (or (getf plan :loop-align) 16))
           (pad (or (getf plan :pad) 0))
           (model (getf plan :model))
           (host-sym (find-symbol "HOST" :isa.x86))
           (host-ok (and host-sym (core:find-model host-sym nil)))
           (host-feats (and host-ok (core:model-features host-sym)))
           (f-vpmullq-form (x86-form-named 'vpmullq.xmm.xmm.xmm/m128))
           (f-vprolq-form (x86-form-named 'vprolq.xmm.xmm/m128.imm8))
           (f-vpaddq-form (x86-form-named 'vpaddq.xmm.xmm.xmm/m128))
           (f-vld16-form (x86-form-named 'vmovdqu.xmm.xmm/m128))
           (f-vst16-form (x86-form-named 'vmovdqu.xmm/m128.xmm))
           (strat (getf plan :strategy))
           (use-vex (and (consp strat) (getf strat :use-vex)))
           (use-avx512 (and use-vex model f-vpmullq-form f-vprolq-form f-vpaddq-form f-vld16-form f-vst16-form
                            (or (core:model-has-all model '(:avx512f :avx512dq :avx512vl))
                                (and (fboundp 'x86-form-runs-p)
                                     (x86-form-runs-p f-vpmullq-form model)
                                     (x86-form-runs-p f-vprolq-form model)))
                            (or (null host-ok) (eq host-feats :all)
                                (core:model-has-all host-sym '(:avx512f :avx512dq :avx512vl)))))
           (req (if use-avx512 8 0))
           (f-vpmullq (and use-avx512 (x86f-index f-vpmullq-form)))
           (f-vprolq (and use-avx512 (x86f-index f-vprolq-form)))
           (f-vpaddq (and use-avx512 (x86f-index f-vpaddq-form)))
           (f-vld16 (and use-avx512 (x86f-index f-vld16-form)))
           (f-vst16 (and use-avx512 (x86f-index f-vst16-form)))
           (f-push64 (x86f-index (x86-form-named 'push.r64)))
           (f-pop64 (x86f-index (x86-form-named 'pop.r64)))
           (f-mov64-rr (x86f-index (x86-form-named 'mov.r64.r/m64)))
           (f-mov64-st (x86f-index (x86-form-named 'mov.r/m64.r64)))
           (f-mov64-i32 (x86f-index (x86-form-named 'mov.r/m64.imm32)))
           (f-mov32-rr (x86f-index (x86-form-named 'mov.r32.r/m32)))
           (f-movzx8 (x86f-index (x86-form-named 'movzx.r32.r/m8)))
           (f-add64-rr (x86f-index (x86-form-named 'add.r64.r/m64)))
           (f-add64-i8 (x86f-index (x86-form-named 'add.r/m64.imm8)))
           (f-sub64-rr (x86f-index (x86-form-named 'sub.r64.r/m64)))
           (f-sub64-i8 (x86f-index (x86-form-named 'sub.r/m64.imm8)))
           (f-imul64 (x86f-index (x86-form-named 'imul.r64.r/m64)))
           (f-xor64 (x86f-index (x86-form-named 'xor.r64.r/m64)))
           (f-rol64-i8 (x86f-index (x86-form-named 'rol.r/m64.imm8)))
           (f-shr64-i8 (x86f-index (x86-form-named 'shr.r/m64.imm8)))
           (f-cmp64-i8 (x86f-index (x86-form-named 'cmp.r/m64.imm8)))
           (f-test64 (x86f-index (x86-form-named 'test.r/m64.r64)))
           (f-jb32 (x86f-index (x86-form-named 'jb.rel32)))
           (f-jae32 (x86f-index (x86-form-named 'jae.rel32)))
           (f-jz32 (x86f-index (x86-form-named 'jz.rel32)))
           (f-jnz32 (x86f-index (x86-form-named 'jnz.rel32)))
           (f-jmp32 (x86f-index (x86-form-named 'jmp.rel32)))
           (f-nop (x86f-index (x86-form-named 'nop)))
           (f-ret (x86f-index (x86-form-named 'ret)))
           (buf (make-array 2048 :element-type '(unsigned-byte 8) :initial-element 0))
           (pos 0))
      (labels ((em (form reg rm &optional (vvvv 0) (imm 0))
                 (setq pos (x86-emit buf pos form reg rm vvvv imm)))
               (em-m (form reg base disp &optional (idx 16) (scale 1) (vvvv 0) (imm 0))
                 (setq pos (x86-emit-mem buf pos form reg base idx scale disp vvvv imm)))
               (j-fwd (form) (em form 0 0 0 0) (- pos 4))
               (j-back (form tgt)
                 (let ((fx (j-fwd form)))
                   (x86-decomp-put-rel32 buf fx tgt)))
               (patch (fx &optional (tgt pos))
                 (x86-decomp-put-rel32 buf fx tgt))
               (align-to (a)
                 (loop while (/= (mod pos a) 0) do (em f-nop 0 0)))
               ;; 4-lane stripe at [rdi + off .. + off+24]:
               ;;   AVX-512DQ+VL: 8 EVEX insns (xmm0=[v1,v2], xmm1=[v3,v4], xmm4=[p1,p1], xmm5=[p2,p2])
               ;;   Scalar:       20 GP insns (v1..v4 in r12..r15, p1=r9, p2=r10)
               (emit-stripe (off)
                 (if use-avx512
                     (progn
                       (em-m f-vpmullq 2 7 off 16 1 5 0)
                       (em-m f-vpmullq 3 7 (+ off 16) 16 1 5 0)
                       (em f-vpaddq 0 2 0)
                       (em f-vpaddq 1 3 1)
                       (em f-vprolq 0 0 0 31)
                       (em f-vprolq 0 1 1 31)
                       (em f-vpmullq 0 0 4)
                       (em f-vpmullq 1 1 4))
                     (progn
                       (em-m f-mov64-rr 0 7 off)
                       (em-m f-mov64-rr 2 7 (+ off 8))
                       (em-m f-mov64-rr 3 7 (+ off 16))
                       (em-m f-mov64-rr 5 7 (+ off 24))
                       (em f-imul64 0 10)
                       (em f-imul64 2 10)
                       (em f-imul64 3 10)
                       (em f-imul64 5 10)
                       (em f-add64-rr 12 0)
                       (em f-add64-rr 13 2)
                       (em f-add64-rr 14 3)
                       (em f-add64-rr 15 5)
                       (em f-rol64-i8 0 12 0 31)
                       (em f-rol64-i8 0 13 0 31)
                       (em f-rol64-i8 0 14 0 31)
                       (em f-rol64-i8 0 15 0 31)
                       (em f-imul64 12 9)
                       (em f-imul64 13 9)
                       (em f-imul64 14 9)
                       (em f-imul64 15 9))))
               ;; h = ((h ^ (rotl(v*p2, 31) * p1)) * p1) + p4  (h in rax, p1=r9, p2=r10, p4 in [r11+24])
               (emit-merge (vreg)
                 (em f-mov64-rr 2 vreg)
                 (em f-imul64 2 10)
                 (em f-rol64-i8 0 2 0 31)
                 (em f-imul64 2 9)
                 (em f-xor64 0 2)
                 (em f-imul64 0 9)
                 (em-m f-add64-rr 0 11 24)))
        ;; Prologue
        (dolist (r '(3 5 12 13 14 15)) (em f-push64 0 r))
        (when use-avx512 (em f-sub64-i8 0 4 0 40)) ; 32B scratch + 8B alignment
        ;; rdi(7)=p, r11=tbl(rcx), r8=state, rsi(6)=n, rcx(1)=rem, r9=p1, r10=p2
        (em f-mov64-rr 11 1)       ; r11 = tbl
        (em-m f-mov64-rr 6 8 0)    ; rsi = n
        (em f-mov64-rr 1 6)        ; rcx = rem = n
        (em-m f-mov64-rr 9 11 0)   ; r9  = p1
        (em-m f-mov64-rr 10 11 8)  ; r10 = p2

        (em f-cmp64-i8 0 1 0 32)
        (let ((j-lt32 (j-fwd f-jb32)))
          ;; Initialize v1=p1+p2, v2=p2, v3=0, v4=-p1
          (if use-avx512
              (progn
                (em-m f-vld16 4 11 48)  ; xmm4 = [p1, p1]
                (em-m f-vld16 5 11 64)  ; xmm5 = [p2, p2]
                (em-m f-vld16 0 11 80)  ; xmm0 = [v1, v2]
                (em-m f-vld16 1 11 96)) ; xmm1 = [v3, v4]
              (progn
                (em f-mov64-rr 12 9)
                (em f-add64-rr 12 10)
                (em f-mov64-rr 13 10)
                (em f-mov64-i32 0 14 0 0)
                (em f-mov64-i32 0 15 0 0)
                (em f-sub64-rr 15 9)))

          ;; 2x unrolled 64-byte main loop
          (em f-cmp64-i8 0 1 0 64)
          (let ((j-lt64 (j-fwd f-jb32)))
            (align-to lalign)
            (dotimes (p pad) (declare (ignore p)) (em f-nop 0 0))
            (let ((l64-top pos))
              (emit-stripe 0)
              (emit-stripe 32)
              (em f-add64-i8 0 7 0 64)
              (em f-sub64-i8 0 1 0 64)
              (em f-cmp64-i8 0 1 0 64)
              (j-back f-jae32 l64-top))
            (patch j-lt64))

          ;; Remaining single 32-byte stripe
          (em f-cmp64-i8 0 1 0 32)
          (let ((j-no32 (j-fwd f-jb32)))
            (emit-stripe 0)
            (em f-add64-i8 0 7 0 32)
            (em f-sub64-i8 0 1 0 32)
            (patch j-no32))

          ;; Extract v1..v4 to r12..r15 when AVX-512DQ+VL was used
          (when use-avx512
            (em-m f-vst16 0 4 0)
            (em-m f-vst16 1 4 16)
            (em-m f-mov64-rr 12 4 0)
            (em-m f-mov64-rr 13 4 8)
            (em-m f-mov64-rr 14 4 16)
            (em-m f-mov64-rr 15 4 24))

          ;; Combine 4 lanes -> h in rax
          (em f-mov64-rr 0 12) (em f-rol64-i8 0 0 0 1)
          (em f-mov64-rr 2 13) (em f-rol64-i8 0 2 0 7)  (em f-add64-rr 0 2)
          (em f-mov64-rr 2 14) (em f-rol64-i8 0 2 0 12) (em f-add64-rr 0 2)
          (em f-mov64-rr 2 15) (em f-rol64-i8 0 2 0 18) (em f-add64-rr 0 2)
          (emit-merge 12)
          (emit-merge 13)
          (emit-merge 14)
          (emit-merge 15)
          (let ((j-have-h (j-fwd f-jmp32)))
            (patch j-lt32)
            (em-m f-mov64-rr 0 11 32) ; h = p5
            (patch j-have-h)))

        ;; h += n
        (em f-add64-rr 0 6)

        ;; 8-byte tail loop
        (em f-cmp64-i8 0 1 0 8)
        (let ((j-no8 (j-fwd f-jb32)))
          (let ((t8-top pos))
            (em-m f-mov64-rr 2 7 0)
            (em f-imul64 2 10)
            (em f-rol64-i8 0 2 0 31)
            (em f-imul64 2 9)
            (em f-xor64 0 2)
            (em f-rol64-i8 0 0 0 27)
            (em f-imul64 0 9)
            (em-m f-add64-rr 0 11 24) ; + p4
            (em f-add64-i8 0 7 0 8)
            (em f-sub64-i8 0 1 0 8)
            (em f-cmp64-i8 0 1 0 8)
            (j-back f-jae32 t8-top))
          (patch j-no8))

        ;; 4-byte tail
        (em f-cmp64-i8 0 1 0 4)
        (let ((j-no4 (j-fwd f-jb32)))
          (em-m f-mov32-rr 2 7 0)
          (em f-imul64 2 9)
          (em f-xor64 0 2)
          (em f-rol64-i8 0 0 0 23)
          (em f-imul64 0 10)
          (em-m f-add64-rr 0 11 16) ; + p3
          (em f-add64-i8 0 7 0 4)
          (em f-sub64-i8 0 1 0 4)
          (patch j-no4))

        ;; 1-byte tail loop
        (em f-test64 1 1)
        (let ((j-no1 (j-fwd f-jz32)))
          (let ((t1-top pos))
            (em-m f-movzx8 2 7 0)
            (em-m f-imul64 2 11 32) ; * p5
            (em f-xor64 0 2)
            (em f-rol64-i8 0 0 0 11)
            (em f-imul64 0 9)       ; * p1
            (em f-add64-i8 0 7 0 1)
            (em f-sub64-i8 0 1 0 1)
            (j-back f-jnz32 t1-top))
          (patch j-no1))

        ;; Final avalanche
        (em f-mov64-rr 2 0) (em f-shr64-i8 0 2 0 33) (em f-xor64 0 2) (em f-imul64 0 10) ; * p2
        (em f-mov64-rr 2 0) (em f-shr64-i8 0 2 0 29) (em f-xor64 0 2) (em-m f-imul64 0 11 16) ; * p3
        (em f-mov64-rr 2 0) (em f-shr64-i8 0 2 0 32) (em f-xor64 0 2)

        ;; Store h -> state[1]
        (em-m f-mov64-st 0 8 8)
        (when use-avx512 (em f-add64-i8 0 4 0 40))
        (dolist (r '(15 14 13 12 5 3)) (em f-pop64 0 r))
        (em f-ret 0 0))
      (let ((out (make-array pos :element-type '(unsigned-byte 8) :initial-element 0)))
        (dotimes (i pos (values out pos req pad))
          (setf (aref out i) (aref buf i))))))

  ;;; ---- 2. Zstd 4-stream interleaved Huffman decoder (16 bytes/iter, 4x L1d ILP) --------------
  ;;;
  ;;; tbl[0..4095]: *hf-tab*[2048] x u16 LE (low 8b = sym, high 8b = nb)
  ;;; state[0..3]:  bptr0..3 (in/out offsets relative to src_all)
  ;;; state[4..7]:  cons0..3 (in/out consumed bits 0..7)
  ;;; state[8..11]: start0..3 (in stream start offsets relative to src_all)
  ;;; state[12]:    q (in, stride between output streams)
  ;;; state[13]:    limit (in, min(q, regen - 3*q))
  ;;; state[14]:    rshift (in, 64 - *hf-max*, 53..63)
  ;;; state[15]:    done_i (out, symbols decoded per stream, multiple of 4)
  (defun x86-emit-decomp-zst-huf4x (plan)
    "Emit a System V x86-64 4-stream interleaved Zstd Huffman kernel -> (values bytes len req pad)."
    (let* ((strat (getf plan :strategy))
           (use-bmi2 (and (consp strat) (getf strat :use-bmi2)))
           (shl64-name (and (consp strat) (getf strat :shl64-form)))
           (shr64-name (and (consp strat) (getf strat :shr64-form)))
           (lalign (or (getf plan :loop-align) 16))
           (pad (or (getf plan :pad) 0))
           (req (if use-bmi2 4 0)) ; only BMI2 (bit 2) if SHLX/SHRX used, else req=0!
           (f-shlx64 (and use-bmi2 shl64-name (x86f-index (x86-form-named shl64-name))))
           (f-shrx64 (and use-bmi2 shr64-name (x86f-index (x86-form-named shr64-name))))
           (f-push64 (x86f-index (x86-form-named 'push.r64)))
           (f-pop64 (x86f-index (x86-form-named 'pop.r64)))
           (f-mov64-rr (x86f-index (x86-form-named 'mov.r64.r/m64)))
           (f-mov64-st (x86f-index (x86-form-named 'mov.r/m64.r64)))
           (f-mov32-rr (x86f-index (x86-form-named 'mov.r32.r/m32)))
           (f-mov8-st (x86f-index (x86-form-named 'mov.r/m8.r8)))
           (f-movzx16 (x86f-index (x86-form-named 'movzx.r32.r/m16)))
           (f-add64-rr (x86f-index (x86-form-named 'add.r64.r/m64)))
           (f-add64-i8 (x86f-index (x86-form-named 'add.r/m64.imm8)))
           (f-sub64-rr (x86f-index (x86-form-named 'sub.r64.r/m64)))
           (f-sub64-i8 (x86f-index (x86-form-named 'sub.r/m64.imm8)))
           (f-sub64-i32 (x86f-index (x86-form-named 'sub.r/m64.imm32)))
           (f-add64-i32 (x86f-index (x86-form-named 'add.r/m64.imm32)))
           (f-add64-m (x86f-index (x86-form-named 'add.r/m64.r64)))
           (f-sub64-m (x86f-index (x86-form-named 'sub.r/m64.r64)))
           (f-and32-i8 (x86f-index (x86-form-named 'and.r/m32.imm8)))
           (f-shr32-i8 (x86f-index (x86-form-named 'shr.r/m32.imm8)))
           (f-shl64-cl (x86f-index (x86-form-named 'shl.r/m64.cl)))
           (f-shr64-cl (x86f-index (x86-form-named 'shr.r/m64.cl)))
           (f-cmp64-rr (x86f-index (x86-form-named 'cmp.r64.r/m64)))
           (f-cmp64-i8 (x86f-index (x86-form-named 'cmp.r/m64.imm8)))
           (f-jb32 (x86f-index (x86-form-named 'jb.rel32)))
           (f-jae32 (x86f-index (x86-form-named 'jae.rel32)))
           (f-jmp32 (x86f-index (x86-form-named 'jmp.rel32)))
           (f-nop (x86f-index (x86-form-named 'nop)))
           (f-ret (x86f-index (x86-form-named 'ret)))
           (buf (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0))
           (pos 0))
      (labels ((em (form reg rm &optional (vvvv 0) (imm 0))
                 (setq pos (x86-emit buf pos form reg rm vvvv imm)))
               (em-m (form reg base disp &optional (idx 16) (scale 1) (vvvv 0) (imm 0))
                 (setq pos (x86-emit-mem buf pos form reg base idx scale disp vvvv imm)))
               (j-fwd (form) (em form 0 0 0 0) (- pos 4))
               (j-back (form tgt)
                 (let ((fx (j-fwd form)))
                   (x86-decomp-put-rel32 buf fx tgt)))
               (patch (fx &optional (tgt pos))
                 (x86-decomp-put-rel32 buf fx tgt))
               (align-to (a)
                 (loop while (/= (mod pos a) 0) do (em f-nop 0 0)))
               (em-shl64-3 (dst src cnt-reg)
                 (if f-shlx64
                     (em f-shlx64 dst src cnt-reg 0)
                     (progn
                       (unless (= cnt-reg 1) (em f-mov32-rr 1 cnt-reg))
                       (unless (= dst src) (em f-mov64-rr dst src))
                       (em f-shl64-cl 0 dst))))
               (em-shr64-3 (dst src cnt-reg)
                 (if f-shrx64
                     (em f-shrx64 dst src cnt-reg 0)
                     (progn
                       (unless (= cnt-reg 1) (em f-mov32-rr 1 cnt-reg))
                       (unless (= dst src) (em f-mov64-rr dst src))
                       (em f-shr64-cl 0 dst)))))
        ;; Callee-saved regs + 128-byte stack frame:
        ;;   [rsp+0..31]:   p0..p3 (actual pointers = src_all + bptr_k)
        ;;   [rsp+32..63]:  cons0..3 (u64 bit offsets)
        ;;   [rsp+64..95]:  stop0..3 (actual pointers = src_all + start_k + 16)
        ;;   [rsp+96]:      src_all
        ;;   [rsp+104]:     dst_lit
        ;;   [rsp+112]:     dst0_limit (= dst_lit + limit - 3, loop while dst0 < dst0_limit)
        ;; Registers in hot loop:
        ;;   r3(rbx)=dst0, r5(rbp)=dst1, r6(rsi)=dst2, r7(rdi)=dst3
        ;;   r8=w0, r9=w1, r10=w2, r11=w3
        ;;   r12=tbl, r13=rshift, r15=state; scratch=rax(0), rcx(1), rdx(2), r14(14)
        (dolist (r '(3 5 12 13 14 15)) (em f-push64 0 r))
        (em f-sub64-i32 0 4 0 120) ; 6*8 + 8 + 120 = 176 (16B aligned)
        (em-m f-mov64-st 7 4 96)   ; [rsp+96]  = src_all (rdi)
        (em-m f-mov64-st 6 4 104)  ; [rsp+104] = dst_lit (rsi)
        (em f-mov64-rr 12 1)       ; r12 = tbl (rcx)
        (em f-mov64-rr 15 8)       ; r15 = state (r8)
        (em-m f-mov64-rr 13 15 112) ; r13 = rshift (state[14])

        ;; Check limit >= 4; dst0_limit = dst_lit + limit - 3
        (em-m f-mov64-rr 0 15 104) ; rax = limit (state[13])
        (let ((done-fixups nil)
              (early-fixups nil))
          (em f-cmp64-i8 0 0 0 4)
          (push (j-fwd f-jb32) early-fixups)
          (em f-sub64-i8 0 0 0 3)
          (em f-add64-rr 0 6)      ; dst_lit + limit - 3
          (em-m f-mov64-st 0 4 112)

          ;; Set up dst0..dst3 (rbx=dst_lit, rbp=+q, rsi=+2q, rdi=+3q)
          (em-m f-mov64-rr 2 15 96) ; rdx = q (state[12])
          (em f-mov64-rr 3 6)       ; rbx = dst0
          (em f-mov64-rr 5 3) (em f-add64-rr 5 2) ; rbp = dst1
          (em f-mov64-rr 6 5) (em f-add64-rr 6 2) ; rsi = dst2
          (em f-mov64-rr 7 6) (em f-add64-rr 7 2) ; rdi = dst3

          ;; Initialize p0..3, cons0..3, stop0..3 on stack
          (em-m f-mov64-rr 2 4 96) ; rdx = src_all
          (dotimes (k 4)
            (em-m f-mov64-rr 0 15 (* 8 k))         ; bptr_k
            (em f-add64-rr 0 2)
            (em-m f-mov64-st 0 4 (* 8 k))          ; [rsp+8k] = p_k
            (em-m f-mov64-rr 0 15 (+ 32 (* 8 k)))  ; cons_k
            (em-m f-mov64-st 0 4 (+ 32 (* 8 k)))   ; [rsp+32+8k] = cons_k
            (em-m f-mov64-rr 0 15 (+ 64 (* 8 k)))  ; start_k
            (em f-add64-rr 0 2)
            (em f-add64-i8 0 0 0 16)               ; stop_k = src_all + start_k + 16
            (em-m f-mov64-st 0 4 (+ 64 (* 8 k))))

          ;; ---- Main 4-stream interleaved hot loop (16 bytes/iter!) ----
          (align-to lalign)
          (dotimes (p pad) (declare (ignore p)) (em f-nop 0 0))
          (let ((loop-top pos)
                (wregs '(8 9 10 11))
                (dregs '(3 5 6 7)))
            ;; Guard: dst0 < dst0_limit and all 4 p_k >= stop_k
            (em-m f-cmp64-rr 3 4 112)
            (push (j-fwd f-jae32) done-fixups)
            (dotimes (k 4)
              (em-m f-mov64-rr 0 4 (* 8 k))
              (em-m f-cmp64-rr 0 4 (+ 64 (* 8 k)))
              (push (j-fwd f-jb32) done-fixups))

            ;; Reload all 4 64-bit backward bit windows in parallel!
            (dotimes (k 4)
              (let ((wr (nth k wregs)))
                (em-m f-mov64-rr 0 4 (* 8 k))          ; p_k
                (em-m f-mov64-rr wr 0 -8)              ; *(u64*)(p_k - 8)
                (em-m f-mov64-rr 2 4 (+ 32 (* 8 k)))   ; cons_k
                (em-shl64-3 wr wr 2)))                 ; w_k <<= cons_k

            ;; 4 interleaved rounds x 4 streams = 16 decoded bytes!
            (dotimes (j 4)
              (dotimes (k 4)
                (let ((wr (nth k wregs))
                      (dr (nth k dregs)))
                  (em-shr64-3 0 wr 13)                 ; rax = w_k >> rshift
                  (em-m f-movzx16 0 12 0 0 2)          ; eax = *hf-tab*[idx]
                  (em-m f-mov8-st 0 dr j)              ; dst_k[j] = sym
                  (em f-shr32-i8 0 0 0 8)              ; eax = nb
                  (when (< j 3) (em-shl64-3 wr wr 0))  ; w_k <<= nb (not needed on j=3!)
                  (em-m f-add64-m 0 4 (+ 32 (* 8 k)))))) ; cons_k += nb

            ;; Advance all 4 bptr_k, cons_k, and dst_k += 4
            (dotimes (k 4)
              (em-m f-mov64-rr 0 4 (+ 32 (* 8 k)))     ; cons_k
              (em f-mov32-rr 2 0)
              (em f-shr32-i8 0 2 0 3)                  ; bytes = cons_k >> 3
              (em-m f-sub64-m 2 4 (* 8 k))             ; p_k -= bytes
              (em f-and32-i8 0 0 0 7)                  ; cons_k &= 7
              (em-m f-mov64-st 0 4 (+ 32 (* 8 k))))
            (dolist (dr dregs) (em f-add64-i8 0 dr 0 4))
            (j-back f-jmp32 loop-top))

          ;; ---- Exit: write back bptr0..3, cons0..3, done_i ----
          (dolist (fx done-fixups) (patch fx))
          (em-m f-mov64-rr 2 4 96) ; src_all
          (dotimes (k 4)
            (em-m f-mov64-rr 0 4 (* 8 k))
            (em f-sub64-rr 0 2)
            (em-m f-mov64-st 0 15 (* 8 k))
            (em-m f-mov64-rr 0 4 (+ 32 (* 8 k)))
            (em-m f-mov64-st 0 15 (+ 32 (* 8 k))))
          (em-m f-mov64-rr 0 4 104) ; dst_lit
          (em f-sub64-rr 3 0)       ; done_i = dst0 - dst_lit
          (em-m f-mov64-st 3 15 120) ; state[15] = done_i
          (let ((j-epi (j-fwd f-jmp32)))
            (dolist (fx early-fixups) (patch fx))
            (em f-sub64-rr 0 0)
            (em-m f-mov64-st 0 15 120) ; state[15] = 0
            (patch j-epi)
            (em f-add64-i32 0 4 0 120)
            (dolist (r '(15 14 13 12 5 3)) (em f-pop64 0 r))
            (em f-ret 0 0))))
      (let ((out (make-array pos :element-type '(unsigned-byte 8) :initial-element 0)))
        (dotimes (i pos (values out pos req pad))
          (setf (aref out i) (aref buf i))))))

  ;;; ---- 3. Zstd fast FSE sequence runner (3-span host-code-run-spans, wild 16B/32B + PSHUFB) -
  ;;;
  ;;; args: rdi(7)=seq_src, rsi(6)=dst_start, rdx(2)=lit_base, rcx(1)=tbl, r8(8)=state
  ;;; tbl (8192 B):
  ;;;   [   0..2047]: LL_fse[512] x u32 LE: base(9b) | (nb(4b)<<9) | (llx(5b)<<13) | (sym(6b)<<18)
  ;;;   [2048..4095]: ML_fse[512] x u32 LE: base(9b) | (nb(4b)<<9) | (mlx(5b)<<13) | (sym(6b)<<18)
  ;;;   [4096..5119]: OF_fse[256] x u32 LE: base(8b) | (nb(4b)<<8) | (sym(6b)<<12)
  ;;;   [5120..5375]: shuf[16][16] PSHUFB masks for off=1..15
  ;;;   [5376..5391]: step[16] x u8 (9..16)
  ;;;   [5392..5535]: ll_baseline[36] x u32 LE
  ;;;   [5536..5747]: ml_baseline[53] x u32 LE
  ;;;
  ;;; state[0..14]:
  ;;;   0:bptr(io), 1:cons(io), 2:out_off(io), 3:dst_len(in), 4:lit_at(io), 5:nlit(in),
  ;;;   6:k(io), 7:last_k(in), 8:ll_state(io), 9:of_state(io), 10:ml_state(io),
  ;;;   11:rep1(io), 12:rep2(io), 13:rep3(io), 14:err(out: 0=ok/tail, 1=corrupt).
  ;;;
  ;;; Canary-safety theorem:
  ;;;   Loop runs ONLY while k < last_k - 6 (so >= 6 future sequences remain, writing >= 18 bytes
  ;;;   past every completed sequence -> overwrites any <= 16B wild write!). When cur_dst+ll+ml >
  ;;;   dst_end-48 or cur_lit+ll > lit_end-16, sequence k is copied byte-exact and kernel exits
  ;;;   cleanly (err=0) to pure Lisp exact tail.
  (defun x86-emit-decomp-zst-seq (plan)
    "Emit a System V x86-64 Zstd FSE sequence kernel from PLAN -> (values bytes len req pad)."
    (let* ((strat (getf plan :strategy))
           (use-vex (and (consp strat) (getf strat :use-vex)))
           (use-bmi2 (and (consp strat) (getf strat :use-bmi2)))
           (shuf-name (and (consp strat) (getf strat :shuf-form)))
           (ld16-name (and (consp strat) (getf strat :ld16-form)))
           (st16-name (and (consp strat) (getf strat :st16-form)))
           (ld32-name (and (consp strat) (getf strat :ld32-form)))
           (st32-name (and (consp strat) (getf strat :st32-form)))
           (use-ymm (and use-vex ld32-name st32-name t))
           (shl64-name (and (consp strat) (getf strat :shl64-form)))
           (shr64-name (and (consp strat) (getf strat :shr64-form)))
           (lalign (or (getf plan :loop-align) 16))
           (pad (or (getf plan :pad) 0))
           (req (x86-decomp-plan-req plan))
           (f-shuf (and shuf-name (x86f-index (x86-form-named shuf-name))))
           (f-ld16 (and ld16-name
                        (x86f-index (x86-form-named
                                      (if use-vex 'vmovdqu.xmm.xmm/m128 'movdqu.xmm.xmm/m128)))))
           (f-st16 (and st16-name
                        (x86f-index (x86-form-named
                                      (if use-vex 'vmovdqu.xmm/m128.xmm 'movdqu.xmm/m128.xmm)))))
           (f-ld32 (and use-ymm (x86f-index (x86-form-named 'vmovdqu.ymm.ymm/m256))))
           (f-st32 (and use-ymm (x86f-index (x86-form-named 'vmovdqu.ymm/m256.ymm))))
           (f-shlx64 (and use-bmi2 shl64-name (x86f-index (x86-form-named shl64-name))))
           (f-shrx64 (and use-bmi2 shr64-name (x86f-index (x86-form-named shr64-name))))
           (f-shlx32 (and use-bmi2 (x86f-index (x86-form-named 'shlx.r32a.r/m32.r32b))))
           (f-vzeroupper (and use-vex (x86f-index (x86-form-named 'vzeroupper))))
           (f-push64 (x86f-index (x86-form-named 'push.r64)))
           (f-pop64 (x86f-index (x86-form-named 'pop.r64)))
           (f-mov64-rr (x86f-index (x86-form-named 'mov.r64.r/m64)))
           (f-mov64-st (x86f-index (x86-form-named 'mov.r/m64.r64)))
           (f-mov64-i32 (x86f-index (x86-form-named 'mov.r/m64.imm32)))
           (f-mov32-rr (x86f-index (x86-form-named 'mov.r32.r/m32)))
           (f-mov32-st (x86f-index (x86-form-named 'mov.r/m32.r32)))
           (f-mov8-st (x86f-index (x86-form-named 'mov.r/m8.r8)))
           (f-movzx8 (x86f-index (x86-form-named 'movzx.r32.r/m8)))
           (f-lea64 (x86f-index (x86-form-named 'lea.r64.m)))
           (f-add64-rr (x86f-index (x86-form-named 'add.r64.r/m64)))
           (f-add64-i8 (x86f-index (x86-form-named 'add.r/m64.imm8)))
           (f-sub64-rr (x86f-index (x86-form-named 'sub.r64.r/m64)))
           (f-sub64-i8 (x86f-index (x86-form-named 'sub.r/m64.imm8)))
           (f-sub64-i32 (x86f-index (x86-form-named 'sub.r/m64.imm32)))
           (f-add64-i32 (x86f-index (x86-form-named 'add.r/m64.imm32)))
           (f-add32-rr (x86f-index (x86-form-named 'add.r32.r/m32)))
           (f-add32-i8 (x86f-index (x86-form-named 'add.r/m32.imm8)))
           (f-sub32-rr (x86f-index (x86-form-named 'sub.r32.r/m32)))
           (f-sub32-i8 (x86f-index (x86-form-named 'sub.r/m32.imm8)))
           (f-and32-i8 (x86f-index (x86-form-named 'and.r/m32.imm8)))
           (f-and32-i32 (x86f-index (x86-form-named 'and.r/m32.imm32)))
           (f-or64-rr (x86f-index (x86-form-named 'or.r64.r/m64)))
           (f-shl32-i8 (x86f-index (x86-form-named 'shl.r/m32.imm8)))
           (f-shl64-i8 (x86f-index (x86-form-named 'shl.r/m64.imm8)))
           (f-shr32-i8 (x86f-index (x86-form-named 'shr.r/m32.imm8)))
           (f-shr64-i8 (x86f-index (x86-form-named 'shr.r/m64.imm8)))
           (f-shl64-cl (x86f-index (x86-form-named 'shl.r/m64.cl)))
           (f-shr64-cl (x86f-index (x86-form-named 'shr.r/m64.cl)))
           (f-shl32-cl (x86f-index (x86-form-named 'shl.r/m32.cl)))
           (f-cmp64-rr (x86f-index (x86-form-named 'cmp.r64.r/m64)))
           (f-cmp32-i8 (x86f-index (x86-form-named 'cmp.r/m32.imm8)))
           (f-test32 (x86f-index (x86-form-named 'test.r/m32.r32)))
           (f-test64 (x86f-index (x86-form-named 'test.r/m64.r64)))
           (f-jmp32 (x86f-index (x86-form-named 'jmp.rel32)))
           (f-je32 (x86f-index (x86-form-named 'jz.rel32)))
           (f-jne32 (x86f-index (x86-form-named 'jnz.rel32)))
           (f-jb32 (x86f-index (x86-form-named 'jb.rel32)))
           (f-jbe32 (x86f-index (x86-form-named 'jbe.rel32)))
           (f-jae32 (x86f-index (x86-form-named 'jae.rel32)))
           (f-ja32 (x86f-index (x86-form-named 'ja.rel32)))
           (f-jg32 (x86f-index (x86-form-named 'jg.rel32)))
           (f-js32 (x86f-index (x86-form-named 'js.rel32)))
           (f-nop (x86f-index (x86-form-named 'nop)))
           (f-ret (x86f-index (x86-form-named 'ret)))
           (buf (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0))
           (pos 0))
      (unless (and f-shuf f-ld16 f-st16)
        (return-from x86-emit-decomp-zst-seq (values nil 0 0 0)))
      (labels ((em (form reg rm &optional (vvvv 0) (imm 0))
                 (setq pos (x86-emit buf pos form reg rm vvvv imm)))
               (em-m (form reg base disp &optional (idx 16) (scale 1) (vvvv 0) (imm 0))
                 (setq pos (x86-emit-mem buf pos form reg base idx scale disp vvvv imm)))
               (j-fwd (form) (em form 0 0 0 0) (- pos 4))
               (j-back (form tgt)
                 (let ((fx (j-fwd form)))
                   (x86-decomp-put-rel32 buf fx tgt)))
               (patch (fx &optional (tgt pos))
                 (x86-decomp-put-rel32 buf fx tgt))
               (align-to (a)
                 (loop while (/= (mod pos a) 0) do (em f-nop 0 0)))
               (em-shl64-3 (dst src cnt-reg)
                 (if f-shlx64
                     (em f-shlx64 dst src cnt-reg 0)
                     (progn
                       (unless (= cnt-reg 1) (em f-mov32-rr 1 cnt-reg))
                       (unless (= dst src) (em f-mov64-rr dst src))
                       (em f-shl64-cl 0 dst))))
               (em-shr64-3 (dst src cnt-reg)
                 (if f-shrx64
                     (em f-shrx64 dst src cnt-reg 0)
                     (progn
                       (unless (= cnt-reg 1) (em f-mov32-rr 1 cnt-reg))
                       (unless (= dst src) (em f-mov64-rr dst src))
                       (em f-shr64-cl 0 dst))))
               ;; Branchless read of nb (0..31) MSB bits from w-reg -> res-reg;
               ;; advances w-reg <<= nb and cons-reg += nb.
               ;; Uses rcx(1) as temp; cnt-reg MUST NOT be rcx or res-reg or w-reg!
               (em-read-msb (res-reg w-reg nb-reg cons-reg &optional (advance-w t))
                 (em f-mov64-rr res-reg w-reg)
                 (em f-shr64-i8 0 res-reg 0 1)       ; res = w >> 1
                 (em f-mov64-i32 0 1 0 63)           ; rcx = 63
                 (em f-sub32-rr 1 nb-reg)            ; ecx = 63 - nb (32..63)
                 (em-shr64-3 res-reg res-reg 1)      ; res = (w >> 1) >> (63 - nb) (0 when nb=0!)
                 (when advance-w
                   (em-shl64-3 w-reg w-reg nb-reg))
                 (em f-add32-rr cons-reg nb-reg))
               ;; Load 64-bit MSB bit window r11 = *(u64*)(seq_src + bptr - 8) << cons safely for ANY bptr >= 0.
               ;; Clobbers ONLY rax(0), rcx(1), r11(11). Fast path (bptr >= 8) is 2 insns + 1 predicted-not-taken branch!
               (em-load-win-safe ()
                 (em f-cmp32-i8 0 3 0 8)
                 (let ((j-small (j-fwd f-jb32)))
                   (em-m f-mov64-rr 11 12 -8 3 1)
                   (em-shl64-3 11 11 5)
                   (let ((j-ok (j-fwd f-jmp32)))
                     (patch j-small)
                     (em f-sub64-rr 11 11)
                     (em f-test32 3 3)
                     (let ((j-zero (j-fwd f-je32)))
                       (em f-mov32-rr 0 3)           ; rax = idx = bptr (1..7)
                       (let ((ld-top pos))
                         (em f-sub32-i8 0 0 0 1)
                         (em f-shl64-i8 0 11 0 8)
                         (em-m f-movzx8 1 12 0 0 1)  ; ecx = seq_src[idx]
                         (em f-or64-rr 11 1)
                         (em f-test32 0 0)
                         (j-back f-jne32 ld-top))
                       ;; shift = (8 - bptr) * 8 + cons (8..63)
                       (em f-mov64-i32 0 1 0 8)
                       (em f-sub32-rr 1 3)
                       (em f-shl32-i8 0 1 0 3)
                       (em f-add32-rr 1 5)
                       (em-shl64-3 11 11 1)
                       (patch j-zero))
                     (patch j-ok)))))
        ;; ---- Prologue ----
        ;; Stack frame (sub rsp, 152; 6*8 + 8 + 152 = 208 = 16B aligned):
        ;;   [rsp+  0]: seq_src
        ;;   [rsp+  8]: dst_start
        ;;   [rsp+ 16]: dst_end
        ;;   [rsp+ 24]: dst_safe (dst_len >= 48 ? dst_end - 48 : dst_start)
        ;;   [rsp+ 32]: lit_base
        ;;   [rsp+ 40]: lit_end
        ;;   [rsp+ 48]: lit_safe (nlit >= 16 ? lit_end - 16 : lit_base)
        ;;   [rsp+ 56]: last_k
        ;;   [rsp+ 64]: safe_last_k (last_k > 6 ? last_k - 6 : 0)
        ;;   [rsp+ 72]: ll_state
        ;;   [rsp+ 80]: of_state
        ;;   [rsp+ 88]: ml_state
        ;;   [rsp+ 96]: state (pointer)
        ;;   [rsp+104]: rep2
        ;;   [rsp+112]: rep3
        ;;   [rsp+120]: ll_e (u32) / ml_e (u32 at +124)
        ;;   [rsp+128]: of_e (u32)
        ;; Live hot registers across loop:
        ;;   r3(rbx)=bptr (byte offset in seq_src), r5(rbp)=cons (0..7),
        ;;   r6(rsi)=cur_lit (pointer), r7(rdi)=cur_dst (pointer),
        ;;   r12=seq_src (pointer), r13=tbl, r14=rep1, r15=k
        ;;   scratch: rax(0), rcx(1), rdx(2), r8(8), r9(9), r10(10), r11(11)
        (dolist (r '(3 5 12 13 14 15)) (em f-push64 0 r))
        (em f-sub64-i32 0 4 0 152)
        (em f-mov64-rr 12 7)        ; r12 = seq_src (arg0 rdi)
        (em-m f-mov64-st 7 4 0)     ; [rsp+0]  = seq_src
        (em-m f-mov64-st 6 4 8)     ; [rsp+8]  = dst_start (arg1 rsi)
        (em-m f-mov64-st 2 4 32)    ; [rsp+32] = lit_base (arg2 rdx)
        (em f-mov64-rr 13 1)        ; r13 = tbl (arg3 rcx)
        (em-m f-mov64-st 8 4 96)    ; [rsp+96] = state (arg4 r8)

        ;; Load cursors & state from state[0..13] (using r8 as state ptr during prologue)
        (em-m f-mov64-rr 3 8 0)     ; rbx = bptr
        (em-m f-mov64-rr 5 8 8)     ; rbp = cons
        (em-m f-mov64-rr 7 8 16)    ; out_off
        (em f-add64-rr 7 6)         ; rdi = cur_dst = dst_start + out_off
        (em-m f-mov64-rr 0 8 24)    ; rax = dst_len
        (em f-add64-rr 0 6)         ; dst_end = dst_start + dst_len
        (em-m f-mov64-st 0 4 16)    ; [rsp+16] = dst_end
        (em-m f-mov64-rr 6 8 32)    ; lit_at
        (em-m f-add64-rr 6 4 32)    ; rsi = cur_lit = lit_base + lit_at
        (em-m f-mov64-rr 2 8 40)    ; nlit
        (em-m f-add64-rr 2 4 32)    ; lit_end
        (em-m f-mov64-st 2 4 40)    ; [rsp+40] = lit_end
        ;; Load hot register state & stack state
        (em-m f-mov64-rr 15 8 48)   ; r15 = k
        (em-m f-mov64-rr 14 8 88)   ; r14 = rep1
        (em-m f-mov64-rr 9 8 56)    (em-m f-mov64-st 9 4 56)  ; last_k
        (em-m f-mov64-rr 9 8 64)    (em-m f-mov64-st 9 4 72)  ; ll_state
        (em-m f-mov64-rr 9 8 72)    (em-m f-mov64-st 9 4 80)  ; of_state
        (em-m f-mov64-rr 9 8 80)    (em-m f-mov64-st 9 4 88)  ; ml_state
        (em-m f-mov64-rr 9 8 96)    (em-m f-mov64-st 9 4 104) ; rep2
        (em-m f-mov64-rr 9 8 104)   (em-m f-mov64-st 9 4 112) ; rep3

        (let ((done-fixups nil)
              (err-fixups nil))
          ;; safe_last_k = (last_k > 6 ? last_k - 6 : 0)
          (em-m f-mov64-rr 9 8 56) ; last_k
          (em f-cmp32-i8 0 9 0 6)
          (let ((j-slk-gt6 (j-fwd f-ja32)))
            (em f-sub64-rr 9 9)
            (let ((j-slk-set (j-fwd f-jmp32)))
              (patch j-slk-gt6)
              (em f-sub64-i8 0 9 0 6)
              (patch j-slk-set)))
          (em-m f-mov64-st 9 4 64) ; safe_last_k
          ;; dst_safe = (dst_len >= 48 ? dst_end - 48 : dst_start)
          (em-m f-mov64-rr 9 8 24) ; dst_len
          (em f-cmp32-i8 0 9 0 48)
          (let ((j-dl-ge48 (j-fwd f-jae32)))
            (em-m f-mov64-rr 0 4 8) ; dst_safe = dst_start
            (let ((j-ds-set (j-fwd f-jmp32)))
              (patch j-dl-ge48)
              (em f-sub64-i8 0 0 0 48) ; dst_safe = dst_end - 48
              (patch j-ds-set)))
          (em-m f-mov64-st 0 4 24)
          ;; lit_safe = (nlit >= 16 ? lit_end - 16 : lit_base)
          (em-m f-mov64-rr 9 8 40) ; nlit
          (em f-cmp32-i8 0 9 0 16)
          (let ((j-nlit-ge16 (j-fwd f-jae32)))
            (em-m f-mov64-rr 2 4 32) ; lit_safe = lit_base
            (let ((j-ls-set (j-fwd f-jmp32)))
              (patch j-nlit-ge16)
              (em f-sub64-i8 0 2 0 16) ; lit_safe = lit_end - 16
              (patch j-ls-set)))
          (em-m f-mov64-st 2 4 48)

          ;; ---- Main sequence loop (aligned; handles ALL k = 0 .. last_k!) ----
          (align-to lalign)
          (dotimes (p pad) (declare (ignore p)) (em f-nop 0 0))
          (let ((loop-top pos)
                (tail-k-fx nil)
                (tail-b-fx nil)
                (step4-pos 0))
            ;; Fast interior guard: k < last_k && bptr >= 14 (0 tail/overread branches inside!)
            (em-m f-cmp64-rr 15 4 56)
            (setq tail-k-fx (j-fwd f-jae32))
            (em f-cmp32-i8 0 3 0 14)
            (setq tail-b-fx (j-fwd f-jb32))

            ;; 1. Load all 3 FSE entries in parallel!
            (em-m f-mov64-rr 8 4 72)                 ; ll_state
            (em-m f-mov32-rr 8 13 0 8 4)             ; r8d = LL_fse[ll_state]
            (em-m f-mov64-rr 9 4 88)                 ; ml_state
            (em-m f-mov32-rr 9 13 2048 9 4)          ; r9d = ML_fse[ml_state]
            (em-m f-mov64-rr 10 4 80)                ; of_state
            (em-m f-mov32-rr 10 13 4096 10 4)        ; r10d = OF_fse[of_state]
            (em-m f-mov32-st 8 4 120)                ; save ll_e
            (em-m f-mov32-st 9 4 124)                ; save ml_e
            (em-m f-mov32-st 10 4 128)               ; save of_e

            ;; Extract symbols (guaranteed valid: of_sym <= 31, ml_sym <= 52, ll_sym <= 35 by seq-table!)
            (em f-shr32-i8 0 10 0 12)                ; r10d = of_sym
            (em f-mov32-rr 2 9)
            (em f-shr32-i8 0 2 0 18)                 ; edx = ml_sym

            ;; 2. Reload 1 (direct 2-insn load, ZERO branches since bptr >= 14!)
            (em-m f-mov64-rr 11 12 -8 3 1)
            (em-shl64-3 11 11 5)

            ;; Decode ofv -> r8 (branchless for of_sym in 0..31!)
            (em-read-msb 8 11 10 5 t)                ; r8 = read_msb(r11, of_sym), advance r11 & cons
            (em f-mov64-i32 0 0 0 1)                 ; rax = 1
            (if f-shlx32
                (em f-shlx32 0 0 10 0)               ; eax = 1 << of_sym
                (progn
                  (em f-mov32-rr 1 10)
                  (em f-shl32-cl 0 0)))
            (em f-add32-rr 8 0)                      ; r8 = ofv!

            ;; Decode ml -> r10 (branchless for mlx in 0..16!)
            (em f-shr32-i8 0 9 0 13)
            (em f-and32-i8 0 9 0 31)                 ; r9d = mlx (0..16)
            (em-read-msb 10 11 9 5 nil)              ; r10 = ml_extra_bits, cons += mlx
            (em-m f-add32-rr 10 13 5536 2 4)         ; r10 = ml = ml_baseline[ml_sym] + extra!

            ;; Update bptr -= cons >> 3; cons &= 7 (guaranteed >= 8 since bptr >= 14!)
            (em f-mov32-rr 0 5)
            (em f-shr32-i8 0 0 0 3)
            (em f-sub64-rr 3 0)
            (em f-and32-i8 0 5 0 7)

            ;; 3. Reload 2 (direct 2-insn load, ZERO branches since bptr' >= 8!)
            (em-m f-mov64-rr 11 12 -8 3 1)
            (em-shl64-3 11 11 5)

            ;; Decode ll -> r9 (branchless for llx in 0..16!)
            (em-m f-mov32-rr 0 4 120)                ; eax = ll_e
            (em f-mov32-rr 2 0)
            (em f-shr32-i8 0 2 0 18)                 ; edx = ll_sym
            (em f-mov32-rr 1 0)
            (em f-shr32-i8 0 1 0 13)
            (em f-and32-i8 0 1 0 31)
            (em f-mov32-rr 9 1)                      ; r9 = llx
            (em-read-msb 0 11 9 5 t)                 ; rax = ll_extra_bits
            (em-m f-add32-rr 0 13 5392 2 4)          ; rax = ll = ll_baseline[ll_sym] + extra!
            (em f-mov32-rr 9 0)                      ; r9 = ll!

            ;; Update 3 FSE states (ll_state, ml_state, of_state) with ZERO store-to-load stalls!
            (em-m f-mov32-rr 2 4 120)
            (em f-shr32-i8 0 2 0 9)
            (em f-and32-i8 0 2 0 15)
            (em-read-msb 0 11 2 5 t)
            (em-m f-mov32-rr 2 4 120)
            (em f-and32-i32 0 2 0 511)
            (em f-add32-rr 0 2)
            (em-m f-mov64-st 0 4 72)

            (em-m f-mov32-rr 2 4 124)
            (em f-shr32-i8 0 2 0 9)
            (em f-and32-i8 0 2 0 15)
            (em-read-msb 0 11 2 5 t)
            (em-m f-mov32-rr 2 4 124)
            (em f-and32-i32 0 2 0 511)
            (em f-add32-rr 0 2)
            (em-m f-mov64-st 0 4 88)

            (em-m f-mov32-rr 2 4 128)
            (em f-shr32-i8 0 2 0 8)
            (em f-and32-i8 0 2 0 15)
            (em-read-msb 0 11 2 5 nil)
            (em-m f-mov32-rr 2 4 128)
            (em f-and32-i32 0 2 0 255)
            (em f-add32-rr 0 2)
            (em-m f-mov64-st 0 4 80)

            ;; Update bptr -= cons >> 3; cons &= 7 (guaranteed >= 2 since bptr >= 14!)
            (em f-mov32-rr 0 5)
            (em f-shr32-i8 0 0 0 3)
            (em f-sub64-rr 3 0)
            (em f-and32-i8 0 5 0 7)

            ;; 4. Repeated offsets [RFC8878] 3.1.1.5: r8=ofv -> r8=offset (r14=rep1, [rsp+104]=rep2, [rsp+112]=rep3)
            (setq step4-pos pos)
            (em f-cmp32-i8 0 8 0 3)
            (let ((j-rep (j-fwd f-jbe32)))
              ;; Common case (ofv > 3): offset = ofv - 3; shift rep3<-rep2<-r14<-offset
              (em f-sub32-i8 0 8 0 3)
              (em-m f-mov64-rr 0 4 104) (em-m f-mov64-st 0 4 112)
              (em-m f-mov64-st 14 4 104)
              (em f-mov64-rr 14 8)
              (let ((j-have-off (j-fwd f-jmp32)))
                (patch j-rep)
                (em f-test32 9 9)
                (let ((j-ri-ok (j-fwd f-jne32)))
                  (em f-add32-i8 0 8 0 1)
                  (patch j-ri-ok))
                (em f-cmp32-i8 0 8 0 1)
                (let ((j-ri1 (j-fwd f-je32)))
                  (em f-cmp32-i8 0 8 0 2)
                  (let ((j-ri2 (j-fwd f-je32)))
                    (em f-cmp32-i8 0 8 0 3)
                    (let ((j-ri3 (j-fwd f-je32)))
                      ;; ri == 4: offset = rep1 - 1; shift rep3<-rep2<-r14<-offset
                      (em f-mov64-rr 8 14)
                      (em f-sub64-i8 0 8 0 1)
                      (em-m f-mov64-rr 0 4 104) (em-m f-mov64-st 0 4 112)
                      (em-m f-mov64-st 14 4 104)
                      (em f-mov64-rr 14 8)
                      (let ((j-r4 (j-fwd f-jmp32)))
                        (patch j-ri1)
                        (em f-mov64-rr 8 14)
                        (let ((j-r1 (j-fwd f-jmp32)))
                          (patch j-ri2)
                          (em-m f-mov64-rr 8 4 104)
                          (em-m f-mov64-st 14 4 104)
                          (em f-mov64-rr 14 8)
                          (let ((j-r2 (j-fwd f-jmp32)))
                            (patch j-ri3)
                            (em-m f-mov64-rr 8 4 112)
                            (em-m f-mov64-rr 0 4 104) (em-m f-mov64-st 0 4 112)
                            (em-m f-mov64-st 14 4 104)
                            (em f-mov64-rr 14 8)
                            (patch j-r2))
                          (patch j-r1))
                        (patch j-r4))))
                  (patch j-have-off))))

            ;; Refuse offset == 0
            (em f-test32 8 8)
            (push (j-fwd f-je32) err-fixups)

            ;; 5. Bounds & canary-safe wild-copy checks:
            ;;    rax = cur_lit + ll <= lit_end; rdx = cur_dst + ll + ml <= dst_end
            (em-m f-lea64 0 6 0 9 1)
            (em-m f-cmp64-rr 0 4 40)
            (push (j-fwd f-ja32) err-fixups)
            (em-m f-lea64 2 7 0 9 1)
            (em f-add64-rr 2 10)
            (em-m f-cmp64-rr 2 4 16)
            (push (j-fwd f-ja32) err-fixups)

            ;; If cur_dst+ll+ml > dst_safe OR k >= safe_last_k -> byte-exact copy (ZERO overrun!) and continue loop!
            (em-m f-cmp64-rr 2 4 24)
            (let ((j-ex1 (j-fwd f-ja32)))
              (em-m f-cmp64-rr 15 4 64)
              (let ((j-ex2 (j-fwd f-jae32)))
                ;; 6. Fast interior literal copy (branchless for ll=0..16 when cur_lit+ll <= lit_safe!)
                (em-m f-cmp64-rr 0 4 48)
                (let ((j-lit-exact (j-fwd f-ja32)))
                  (em f-cmp32-i8 0 9 0 16)
                  (let ((j-lit-long (j-fwd f-ja32)))
                    (em-m f-ld16 0 6 0)
                    (em-m f-st16 0 7 0)
                    (em f-add64-rr 6 9)
                    (em f-add64-rr 7 9)
                    (let ((j-lit-done (j-fwd f-jmp32)))
                      (patch j-lit-long)
                      (em f-mov64-rr 1 6)
                      (em f-mov64-rr 2 7)
                      (em f-mov32-rr 0 9)
                      (when (and f-ld32 f-st32)
                        (let ((ll32-top pos))
                          (em f-cmp32-i8 0 0 0 32)
                          (let ((j-ll32-end (j-fwd f-jb32)))
                            (em-m f-ld32 0 1 0)
                            (em-m f-st32 0 2 0)
                            (em f-add64-i8 0 1 0 32)
                            (em f-add64-i8 0 2 0 32)
                            (em f-sub32-i8 0 0 0 32)
                            (j-back f-jmp32 ll32-top)
                            (patch j-ll32-end))))
                      (let ((ll16-top pos))
                        (em f-test32 0 0)
                        (let ((j-ll16-end (j-fwd f-je32)))
                          (em-m f-ld16 0 1 0)
                          (em-m f-st16 0 2 0)
                          (em f-add64-i8 0 1 0 16)
                          (em f-add64-i8 0 2 0 16)
                          (em f-sub32-i8 0 0 0 16)
                          (j-back f-jg32 ll16-top)
                          (patch j-ll16-end)))
                      (em f-add64-rr 6 9)
                      (em f-add64-rr 7 9)
                      (let ((j-lit-done2 (j-fwd f-jmp32)))
                        ;; Exact byte-by-byte literal copy near end of lit buffer (check ll==0 here!)
                        (patch j-lit-exact)
                        (em f-test32 9 9)
                        (let ((j-el-zero (j-fwd f-je32)))
                          (let ((el-top pos))
                            (em-m f-movzx8 0 6 0)
                            (em-m f-mov8-st 0 7 0)
                            (em f-add64-i8 0 6 0 1)
                            (em f-add64-i8 0 7 0 1)
                            (em f-sub32-i8 0 9 0 1)
                            (j-back f-jne32 el-top))
                          (patch j-el-zero))
                        (patch j-lit-done2))
                      (patch j-lit-done))))

                ;; 7. Check offset <= cur_dst - dst_start (RFC 8878 §3.1.1.5: AFTER literal copy!)
                (em f-mov64-rr 0 7)
                (em-m f-sub64-rr 0 4 8)
                (em f-cmp64-rr 8 0)
                (push (j-fwd f-ja32) err-fixups)

                ;; 8. Fast interior wild 16B/32B + PSHUFB match copy (r8=offset, r10=ml)
                (em f-mov64-rr 1 7)
                (em f-sub64-rr 1 8)                  ; rcx = msrc = cur_dst - offset
                (let ((seq-next-fixups nil))
                  (em f-cmp32-i8 0 8 0 16)
                  (let ((j-sm-off (j-fwd f-jb32)))
                    ;; offset >= 16
                    (em f-cmp32-i8 0 10 0 16)
                    (let ((j-ml-gt16 (j-fwd f-ja32)))
                      (em-m f-ld16 0 1 0)
                      (em-m f-st16 0 7 0)
                      (em f-add64-rr 7 10)
                      (push (j-fwd f-jmp32) seq-next-fixups)
                      (patch j-ml-gt16))
                    (em f-cmp32-i8 0 10 0 32)
                    (let ((j-ml-gt32 (j-fwd f-ja32)))
                      (em-m f-ld16 0 1 0)
                      (em-m f-st16 0 7 0)
                      (em-m f-ld16 0 1 16)
                      (em-m f-st16 0 7 16)
                      (em f-add64-rr 7 10)
                      (push (j-fwd f-jmp32) seq-next-fixups)
                      (patch j-ml-gt32))
                    ;; ml > 32
                    (em f-mov64-rr 2 7)              ; rdx = dst_p
                    (em f-mov32-rr 0 10)             ; eax = rem = ml
                    (when (and f-ld32 f-st32)
                      (em f-cmp32-i8 0 8 0 32)
                      (let ((j-no-ymm (j-fwd f-jb32)))
                        (let ((ml32-top pos))
                          (em f-cmp32-i8 0 0 0 32)
                          (let ((j-ml32-end (j-fwd f-jb32)))
                            (em-m f-ld32 0 1 0)
                            (em-m f-st32 0 2 0)
                            (em f-add64-i8 0 1 0 32)
                            (em f-add64-i8 0 2 0 32)
                            (em f-sub32-i8 0 0 0 32)
                            (j-back f-jmp32 ml32-top)
                            (patch j-ml32-end)))
                        (patch j-no-ymm)))
                    (let ((ml16-top pos))
                      (em f-test32 0 0)
                      (let ((j-ml16-end (j-fwd f-je32)))
                        (em-m f-ld16 0 1 0)
                        (em-m f-st16 0 2 0)
                        (em f-add64-i8 0 1 0 16)
                        (em f-add64-i8 0 2 0 16)
                        (em f-sub32-i8 0 0 0 16)
                        (j-back f-jg32 ml16-top)
                        (patch j-ml16-end)))
                    (em f-add64-rr 7 10)
                    (push (j-fwd f-jmp32) seq-next-fixups)

                    ;; small_off (1 <= offset < 16): branchless PSHUFB 16B wild broadcast!
                    (patch j-sm-off)
                    (em-m f-ld16 0 1 0)
                    (em f-mov32-rr 2 8)
                    (em f-shl32-i8 0 2 0 4)
                    (if use-vex
                        (em-m f-shuf 0 13 5120 2 1 0)
                        (em-m f-shuf 0 13 5120 2 1))
                    (em-m f-st16 0 7 0)
                    (em f-cmp32-i8 0 10 0 16)
                    (let ((j-sm-done (j-fwd f-jbe32)))
                      (em-m f-movzx8 0 13 5376 8 1)  ; eax = step (9..16)
                      (em-m f-lea64 2 7 0 0 1)       ; rdx = cur_dst + step
                      (em f-mov32-rr 1 10)
                      (em f-sub32-rr 1 0)            ; ecx = ml - step (> 0)
                      (let ((sm-top pos))
                        (em-m f-st16 0 2 0)
                        (em f-add64-rr 2 0)
                        (em f-sub32-rr 1 0)
                        (j-back f-jg32 sm-top))
                      (patch j-sm-done))
                    (em f-add64-rr 7 10))

                  ;; seq_next: k += 1; loop!
                  (dolist (fx seq-next-fixups) (patch fx))
                  (em f-add64-i8 0 15 0 1)
                  (j-back f-jmp32 loop-top))

                ;; ---- exact_copy: exact 16B SIMD + <16B byte tail (ZERO overrun!), k += 1, continue loop! ----
                (patch j-ex1)
                (patch j-ex2)
                (let ((ex-l16-top pos))
                  (em f-cmp32-i8 0 9 0 16)
                  (let ((j-ex-l16-end (j-fwd f-jb32)))
                    (em-m f-ld16 0 6 0)
                    (em-m f-st16 0 7 0)
                    (em f-add64-i8 0 6 0 16)
                    (em f-add64-i8 0 7 0 16)
                    (em f-sub32-i8 0 9 0 16)
                    (j-back f-jmp32 ex-l16-top)
                    (patch j-ex-l16-end)))
                (em f-test32 9 9)
                (let ((j-ex-lit-done (j-fwd f-je32)))
                  (let ((ex-l-top pos))
                    (em-m f-movzx8 0 6 0)
                    (em-m f-mov8-st 0 7 0)
                    (em f-add64-i8 0 6 0 1)
                    (em f-add64-i8 0 7 0 1)
                    (em f-sub32-i8 0 9 0 1)
                    (j-back f-jne32 ex-l-top))
                  (patch j-ex-lit-done))
                (em f-mov64-rr 0 7)
                (em-m f-sub64-rr 0 4 8)
                (em f-cmp64-rr 8 0)
                (push (j-fwd f-ja32) err-fixups)
                (em f-mov64-rr 1 7)
                (em f-sub64-rr 1 8)
                (em f-cmp32-i8 0 8 0 16)
                (let ((j-ex-m-sm (j-fwd f-jb32)))
                  (let ((ex-m16-top pos))
                    (em f-cmp32-i8 0 10 0 16)
                    (let ((j-ex-m16-end (j-fwd f-jb32)))
                      (em-m f-ld16 0 1 0)
                      (em-m f-st16 0 7 0)
                      (em f-add64-i8 0 1 0 16)
                      (em f-add64-i8 0 7 0 16)
                      (em f-sub32-i8 0 10 0 16)
                      (j-back f-jmp32 ex-m16-top)
                      (patch j-ex-m16-end)))
                  (let ((j-ex-tail (j-fwd f-jmp32)))
                    ;; Exact small-offset (1 <= off < 16) PSHUFB 16B loop while ml >= 16 (ZERO overrun!)
                    (patch j-ex-m-sm)
                    (em f-cmp32-i8 0 10 0 16)
                    (let ((j-ex-sm-lt16 (j-fwd f-jb32)))
                      (em-m f-ld16 0 1 0)
                      (em f-mov32-rr 2 8)
                      (em f-shl32-i8 0 2 0 4)
                      (if use-vex
                          (em-m f-shuf 0 13 5120 2 1 0)
                          (em-m f-shuf 0 13 5120 2 1))
                      (em-m f-movzx8 0 13 5376 8 1)  ; eax = step (9..16)
                      (let ((ex-sm-top pos))
                        (em-m f-st16 0 7 0)
                        (em f-add64-rr 7 0)
                        (em f-sub32-rr 10 0)
                        (em f-cmp32-i8 0 10 0 16)
                        (j-back f-jae32 ex-sm-top))
                      ;; Recompute rcx = cur_dst - offset for <16B byte tail
                      (em f-mov64-rr 1 7)
                      (em f-sub64-rr 1 8)
                      (patch j-ex-sm-lt16))
                    (patch j-ex-tail)))
                (em f-test32 10 10)
                (let ((j-ex-m-done (j-fwd f-je32)))
                  (let ((ex-m-top pos))
                    (em-m f-movzx8 0 1 0)
                    (em-m f-mov8-st 0 7 0)
                    (em f-add64-i8 0 1 0 1)
                    (em f-add64-i8 0 7 0 1)
                    (em f-sub32-i8 0 10 0 1)
                    (j-back f-jne32 ex-m-top))
                  (patch j-ex-m-done))
                (em f-add64-i8 0 15 0 1)
                (j-back f-jmp32 loop-top)))

            ;; ---- Out-of-line native tail decode (bptr < 14 OR k >= last_k) -> jumps to step4! ----
            (patch tail-k-fx)
            (push (j-fwd f-ja32) done-fixups)        ; k > last_k -> done!
            (patch tail-b-fx)
            (em-m f-mov64-rr 8 4 72)
            (em-m f-mov32-rr 8 13 0 8 4)
            (em-m f-mov64-rr 9 4 88)
            (em-m f-mov32-rr 9 13 2048 9 4)
            (em-m f-mov64-rr 10 4 80)
            (em-m f-mov32-rr 10 13 4096 10 4)
            (em-m f-mov32-st 8 4 120)
            (em-m f-mov32-st 9 4 124)
            (em-m f-mov32-st 10 4 128)
            (em f-shr32-i8 0 10 0 12)
            (em f-mov32-rr 2 9)
            (em f-shr32-i8 0 2 0 18)
            (em-load-win-safe)
            (em-read-msb 8 11 10 5 t)
            (em f-mov64-i32 0 0 0 1)
            (if f-shlx32
                (em f-shlx32 0 0 10 0)
                (progn (em f-mov32-rr 1 10) (em f-shl32-cl 0 0)))
            (em f-add32-rr 8 0)
            (em f-shr32-i8 0 9 0 13)
            (em f-and32-i8 0 9 0 31)
            (em-read-msb 10 11 9 5 nil)
            (em-m f-add32-rr 10 13 5536 2 4)
            (em f-mov32-rr 0 5)
            (em f-shr32-i8 0 0 0 3)
            (em f-sub64-rr 3 0)
            (push (j-fwd f-js32) err-fixups)
            (em f-and32-i8 0 5 0 7)
            (em-load-win-safe)
            (em-m f-mov32-rr 0 4 120)
            (em f-mov32-rr 2 0)
            (em f-shr32-i8 0 2 0 18)
            (em f-mov32-rr 1 0)
            (em f-shr32-i8 0 1 0 13)
            (em f-and32-i8 0 1 0 31)
            (em f-mov32-rr 9 1)
            (em-read-msb 0 11 9 5 t)
            (em-m f-add32-rr 0 13 5392 2 4)
            (em f-mov32-rr 9 0)
            (em-m f-cmp64-rr 15 4 56)
            (let ((j-t-last (j-fwd f-je32)))
              (em-m f-mov32-rr 2 4 120) (em f-shr32-i8 0 2 0 9) (em f-and32-i8 0 2 0 15)
              (em-read-msb 0 11 2 5 t)
              (em-m f-mov32-rr 2 4 120) (em f-and32-i32 0 2 0 511) (em f-add32-rr 0 2) (em-m f-mov64-st 0 4 72)
              (em-m f-mov32-rr 2 4 124) (em f-shr32-i8 0 2 0 9) (em f-and32-i8 0 2 0 15)
              (em-read-msb 0 11 2 5 t)
              (em-m f-mov32-rr 2 4 124) (em f-and32-i32 0 2 0 511) (em f-add32-rr 0 2) (em-m f-mov64-st 0 4 88)
              (em-m f-mov32-rr 2 4 128) (em f-shr32-i8 0 2 0 8) (em f-and32-i8 0 2 0 15)
              (em-read-msb 0 11 2 5 nil)
              (em-m f-mov32-rr 2 4 128) (em f-and32-i32 0 2 0 255) (em f-add32-rr 0 2) (em-m f-mov64-st 0 4 80)
              (patch j-t-last))
            (em f-mov32-rr 0 5)
            (em f-shr32-i8 0 0 0 3)
            (em f-sub64-rr 3 0)
            (push (j-fwd f-js32) err-fixups)
            (em f-and32-i8 0 5 0 7)
            (em f-test64 3 3)
            (let ((j-t-nz (j-fwd f-jne32)))
              (em f-test32 5 5)
              (push (j-fwd f-jne32) err-fixups)
              (patch j-t-nz))
            (j-back f-jmp32 step4-pos))

          ;; ---- Exit paths ----
          (dolist (fx done-fixups) (patch fx))
          (em-m f-mov64-rr 8 4 96)             ; r8 = state
          (em-m f-mov64-i32 0 8 112 16 1 0 0)  ; err = 0
          (let ((j-ex (j-fwd f-jmp32)))
            (dolist (fx err-fixups) (patch fx))
            (em-m f-mov64-rr 8 4 96)           ; r8 = state
            (em-m f-mov64-i32 0 8 112 16 1 0 1) ; err = 1
            (patch j-ex)
            ;; Write back state[0..13]
            (em-m f-mov64-st 3 8 0)     ; bptr
            (em-m f-mov64-st 5 8 8)     ; cons
            (em-m f-sub64-rr 7 4 8)     ; out_off = cur_dst - dst_start
            (em-m f-mov64-st 7 8 16)
            (em-m f-sub64-rr 6 4 32)    ; lit_at = cur_lit - lit_base
            (em-m f-mov64-st 6 8 32)
            (em-m f-mov64-st 15 8 48)   ; k
            (em-m f-mov64-rr 0 4 72)    (em-m f-mov64-st 0 8 64)  ; ll_state
            (em-m f-mov64-rr 0 4 80)    (em-m f-mov64-st 0 8 72)  ; of_state
            (em-m f-mov64-rr 0 4 88)    (em-m f-mov64-st 0 8 80)  ; ml_state
            (em-m f-mov64-st 14 8 88)   ; rep1
            (em-m f-mov64-rr 0 4 104)   (em-m f-mov64-st 0 8 96)  ; rep2
            (em-m f-mov64-rr 0 4 112)   (em-m f-mov64-st 0 8 104) ; rep3
            (when f-vzeroupper (em f-vzeroupper 0 0))
            (em f-add64-i32 0 4 0 152)
            (dolist (r '(15 14 13 12 5 3)) (em f-pop64 0 r))
            (em f-ret 0 0))))
      (let ((out (make-array pos :element-type '(unsigned-byte 8) :initial-element 0)))
        (dotimes (i pos (values out pos req pad))
          (setf (aref out i) (aref buf i)))))))
