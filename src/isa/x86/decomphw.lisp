;;;; decomphw.lisp - emit native x86-64 SIMD decompression kernels from core:decomp-plan.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Emits System V x86-64 ABI kernels (also callable via sysv_abi on Win64 through
;;;; host-code-run-spans):
;;;;
;;;;   void kernel(const uint8_t *src, uint8_t *dst, const uint8_t *aux,
;;;;               const uint8_t *tbl, uint64_t *state)
;;;;     rdi (7): src    (contiguous compressed input span)
;;;;     rsi (6): dst    (contiguous output span)
;;;;     rdx (2): aux    (optional 3rd span, unused by LZ4 / Inflate)
;;;;     rcx (1): tbl    (8192-byte read-only lookup & shuffle-mask table)
;;;;     r8  (8): state  (16 x u64 in/out cursor & status block)
;;;;
;;;; Every instruction is emitted exclusively through x86-emit / x86-emit-mem using
;;;; DEFINSN forms discovered by core:decomp-plan (VEX AVX/BMI2 or baseline SSSE3).

(in-package :isa.x86)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(x86-decomp-plan-req x86-emit-decomp-lz4 x86-emit-decomp-inflate))

  ;; Runtime capability bitmask checked by lib:decomp-hw-probe-caps (kind=1):
  ;;   bit 0 (1): SSSE3 (CPUID.1:ECX[9])
  ;;   bit 1 (2): AVX + OSXSAVE + XCR0[2:1]=11b
  ;;   bit 2 (4): BMI2  (CPUID.7.0:EBX[8])
  (defun x86-decomp-plan-req (plan)
    "Compute required runtime CPUID feature bitmask for PLAN."
    (let* ((strat (getf plan :strategy))
           (use-vex (and (consp strat) (getf strat :use-vex)))
           (use-bmi2 (and (consp strat) (getf strat :use-bmi2))))
      (logior 1
              (if use-vex 2 0)
              (if use-bmi2 4 0))))

  (defun x86-decomp-put-rel32 (buf fixup-pos target-pos)
    (let ((rel (wrap 32 (- target-pos (+ fixup-pos 4)))))
      (setf (aref buf fixup-pos)       (ldb (byte 8 0) rel)
            (aref buf (+ fixup-pos 1)) (ldb (byte 8 8) rel)
            (aref buf (+ fixup-pos 2)) (ldb (byte 8 16) rel)
            (aref buf (+ fixup-pos 3)) (ldb (byte 8 24) rel))))

  ;;; ---- LZ4 fast interior kernel (wild 16B/32B + branchless PSHUFB small-offset) -------------
  ;;;
  ;;; state[0]=src_len (in), state[1]=dst_len (in),
  ;;; state[2]=in_done (out), state[3]=out_done (out), state[4]=err (out: 0=ok, 1=corrupt).
  ;;; tbl[0..255]: 16x16 PSHUFB masks for off=0..15; tbl[256..271]: step[off] (9..16).
  ;;;
  ;;; Canary-safety invariant:
  ;;;   Interior loop runs only while cur_src <= src_end - 40 and cur_dst <= dst_end - 48.
  ;;;   Every wild 16B/32B literal or match write happens only when >= 20 compressed bytes
  ;;;   remain after the op (guaranteeing >= 19 future output bytes overwrite any excess)
  ;;;   and >= 32 bytes remain before dst_end. Near-end long matches copy exact length and exit.
  (defun x86-emit-decomp-lz4 (plan)
    "Emit a System V x86-64 LZ4 fast-interior kernel from PLAN -> (values bytes len req pad)."
    (let* ((strat (getf plan :strategy))
           (use-vex (and (consp strat) (getf strat :use-vex)))
           (shuf-name (and (consp strat) (getf strat :shuf-form)))
           (ld16-name (and (consp strat) (getf strat :ld16-form)))
           (st16-name (and (consp strat) (getf strat :st16-form)))
           (ld32-name (and (consp strat) (getf strat :ld32-form)))
           (st32-name (and (consp strat) (getf strat :st32-form)))
           (use-ymm (and use-vex ld32-name st32-name t))
           (lalign (or (getf plan :loop-align) 16))
           (pad (or (getf plan :pad) 0))
           (req (logand (x86-decomp-plan-req plan) 3)) ; LZ4 uses SSSE3 (+AVX if VEX), no BMI2 needed
           (f-shuf (and shuf-name (x86f-index (x86-form-named shuf-name))))
           ;; Always select guaranteed-unaligned MOVDQU / VMOVDQU forms for the chosen vector tier
           (f-ld16 (and ld16-name
                        (x86f-index (x86-form-named
                                      (if use-vex 'vmovdqu.xmm.xmm/m128 'movdqu.xmm.xmm/m128)))))
           (f-st16 (and st16-name
                        (x86f-index (x86-form-named
                                      (if use-vex 'vmovdqu.xmm/m128.xmm 'movdqu.xmm/m128.xmm)))))
           (f-ld32 (and use-ymm (x86f-index (x86-form-named 'vmovdqu.ymm.ymm/m256))))
           (f-st32 (and use-ymm (x86f-index (x86-form-named 'vmovdqu.ymm/m256.ymm))))
           (f-vzeroupper (and use-vex (x86f-index (x86-form-named 'vzeroupper))))
           (f-push64 (x86f-index (x86-form-named 'push.r64)))
           (f-pop64 (x86f-index (x86-form-named 'pop.r64)))
           (f-mov64-rr (x86f-index (x86-form-named 'mov.r64.r/m64)))
           (f-mov64-st (x86f-index (x86-form-named 'mov.r/m64.r64)))
           (f-mov64-i32 (x86f-index (x86-form-named 'mov.r/m64.imm32)))
           (f-mov32-rr (x86f-index (x86-form-named 'mov.r32.r/m32)))
           (f-mov8-st (x86f-index (x86-form-named 'mov.r/m8.r8)))
           (f-movzx8 (x86f-index (x86-form-named 'movzx.r32.r/m8)))
           (f-movzx16 (x86f-index (x86-form-named 'movzx.r32.r/m16)))
           (f-lea64 (x86f-index (x86-form-named 'lea.r64.m)))
           (f-add64-rr (x86f-index (x86-form-named 'add.r64.r/m64)))
           (f-add64-i8 (x86f-index (x86-form-named 'add.r/m64.imm8)))
           (f-sub64-rr (x86f-index (x86-form-named 'sub.r64.r/m64)))
           (f-sub64-i8 (x86f-index (x86-form-named 'sub.r/m64.imm8)))
           (f-add32-rr (x86f-index (x86-form-named 'add.r32.r/m32)))
           (f-sub32-rr (x86f-index (x86-form-named 'sub.r32.r/m32)))
           (f-add32-i8 (x86f-index (x86-form-named 'add.r/m32.imm8)))
           (f-sub32-i8 (x86f-index (x86-form-named 'sub.r/m32.imm8)))
           (f-and32-i8 (x86f-index (x86-form-named 'and.r/m32.imm8)))
           (f-shr32-i8 (x86f-index (x86-form-named 'shr.r/m32.imm8)))
           (f-shl32-i8 (x86f-index (x86-form-named 'shl.r/m32.imm8)))
           (f-cmp64-rr (x86f-index (x86-form-named 'cmp.r64.r/m64)))
           (f-cmp64-i8 (x86f-index (x86-form-named 'cmp.r/m64.imm8)))
           (f-cmp32-i8 (x86f-index (x86-form-named 'cmp.r/m32.imm8)))
           (f-cmp32-i32 (x86f-index (x86-form-named 'cmp.r/m32.imm32)))
           (f-test32 (x86f-index (x86-form-named 'test.r/m32.r32)))
           (f-jz32 (x86f-index (x86-form-named 'jz.rel32)))
           (f-jnz32 (x86f-index (x86-form-named 'jnz.rel32)))
           (f-jb32 (x86f-index (x86-form-named 'jb.rel32)))
           (f-jae32 (x86f-index (x86-form-named 'jae.rel32)))
           (f-jbe32 (x86f-index (x86-form-named 'jbe.rel32)))
           (f-ja32 (x86f-index (x86-form-named 'ja.rel32)))
           (f-jg32 (x86f-index (x86-form-named 'jg.rel32)))
           (f-jmp32 (x86f-index (x86-form-named 'jmp.rel32)))
           (f-ret (x86f-index (x86-form-named 'ret)))
           (buf (make-array 2048 :element-type '(unsigned-byte 8) :initial-element 0))
           (pos 0))
      (unless (and f-shuf f-ld16 f-st16)
        (return-from x86-emit-decomp-lz4 (values nil 0 0 0)))
      (labels ((em (f reg rm &optional (vvvv 0) (imm 0))
                 (setq pos (x86-emit buf pos f reg rm vvvv imm)))
               (em-m (f reg base disp &optional (idx 16) (scale 1) (vvvv 0) (imm 0))
                 (setq pos (x86-emit-mem buf pos f reg base idx scale disp vvvv imm)))
               (j-fwd (f)
                 (em f 0 0 0 0)
                 (- pos 4))
               (patch (fixup &optional (tgt pos))
                 (x86-decomp-put-rel32 buf fixup tgt))
               (j-back (f tgt)
                 (let ((rel (wrap 32 (- tgt (+ pos 6)))))
                   ;; jmp.rel32 is 5 bytes, jcc.rel32 is 6 bytes
                   (when (= f f-jmp32)
                     (setq rel (wrap 32 (- tgt (+ pos 5)))))
                   (em f 0 0 0 rel)))
               (em-pshufb-m (vreg base idx disp)
                 (if use-vex
                     (em-m f-shuf vreg base disp idx 1 vreg 0)
                     (em-m f-shuf vreg base disp idx 1 0 0))))
        ;; Prologue: save rbx(3), rbp(5), r12(12), r13(13), r14(14), r15(15)
        (dolist (r '(3 5 12 13 14 15)) (em f-push64 0 r))
        ;; Save args into stable working registers:
        ;;   r15 = state(r8), rbx = tbl(rcx), rbp = src_start(rdi), r14 = dst_start(rsi)
        ;;   rsi = cur_src(rdi), rdi = cur_dst(rsi)
        (em f-mov64-rr 15 8)   ; r15 = state
        (em f-mov64-rr 3 1)    ; rbx = tbl
        (em f-mov64-rr 5 7)    ; rbp = src_start
        (em f-mov64-rr 14 6)   ; r14 = dst_start
        (em f-mov64-rr 6 7)    ; rsi = cur_src
        (em f-mov64-rr 7 14)   ; rdi = cur_dst
        ;; Load src_len -> rax, dst_len -> rdx; early-out if src_len < 48 or dst_len < 64
        (em-m f-mov64-rr 0 15 0)   ; rax = src_len
        (em-m f-mov64-rr 2 15 8)   ; rdx = dst_len
        (em f-cmp64-i8 0 0 0 48)
        (let ((j-short1 (j-fwd f-jb32)))
          (em f-cmp64-i8 0 2 0 64)
          (let ((j-short2 (j-fwd f-jb32)))
            ;; r11 = src_end = src_start + src_len; r12 = src_safe = src_end - 40
            ;; r9  = dst_end = dst_start + dst_len; r13 = dst_safe = dst_end - 48
            (em-m f-lea64 11 5 0 0 1)      ; r11 = [rbp + rax]
            (em-m f-lea64 12 11 -40)       ; r12 = r11 - 40
            (em-m f-lea64 9 14 0 2 1)      ; r9  = [r14 + rdx]
            (em-m f-lea64 13 9 -48)        ; r13 = r9 - 48

            ;; Align hot sequence loop header
            (setq pos (x86-align-loop-header buf pos (min lalign 32)))
            (let ((loop-top pos)
                  (done-fixups nil)
                  (bad-fixups nil))
              ;; Interior bounds check: cur_src <= src_safe && cur_dst <= dst_safe
              (em f-cmp64-rr 6 12)
              (push (j-fwd f-ja32) done-fixups)
              (em f-cmp64-rr 7 13)
              (push (j-fwd f-ja32) done-fixups)

              ;; Read token: eax = ml_nib (0..15), ecx = lits (0..15), rsi++
              (em-m f-movzx8 0 6 0)
              (em f-add64-i8 0 6 0 1)
              (em f-mov32-rr 1 0)
              (em f-shr32-i8 0 1 0 4)
              (em f-and32-i8 0 0 0 15)
              (em f-cmp32-i8 0 1 0 15)
              (let ((j-slow-lit (j-fwd f-jz32)))
                ;; Fast literal copy (lits = 0..14): wild 16B load/store
                (em-m f-ld16 0 6 0)
                (em-m f-st16 0 7 0)
                (em f-add64-rr 6 1)
                (em f-add64-rr 7 1)

                (let ((after-lit pos))
                  ;; Match offset (u16 LE) -> edx; rsi += 2; validate off != 0 && cur_dst - off >= dst_start
                  (em-m f-movzx16 2 6 0)
                  (em f-add64-i8 0 6 0 2)
                  (em f-test32 2 2)
                  (push (j-fwd f-jz32) bad-fixups)
                  (em f-mov64-rr 10 7)
                  (em f-sub64-rr 10 2)     ; r10 = match_src = cur_dst - off
                  (em f-cmp64-rr 10 14)
                  (push (j-fwd f-jb32) bad-fixups)

                  ;; Match length: if ml_nib == 15 -> slow_ml, else ml = ml_nib + 4 (4..18)
                  (em f-cmp32-i8 0 0 0 15)
                  (let ((j-slow-ml (j-fwd f-jz32)))
                    (em f-add32-i8 0 0 0 4)
                    ;; Fast match copy (4 <= ml <= 18): off >= 16 vs off < 16
                    (em f-cmp32-i8 0 2 0 16)
                    (let ((j-small-off (j-fwd f-jb32)))
                      ;; off >= 16: wild 16B copy (+ optional 2nd 16B copy for ml = 17..18)
                      (em-m f-ld16 0 10 0)
                      (em-m f-st16 0 7 0)
                      (em f-cmp32-i8 0 0 0 16)
                      (let ((j-adv1 (j-fwd f-jbe32)))
                        (em-m f-ld16 0 10 16)
                        (em-m f-st16 0 7 16)
                        (patch j-adv1))
                      (em f-add64-rr 7 0)
                      (j-back f-jmp32 loop-top)

                      ;; small_off (1 <= off < 16, 4 <= ml <= 18): branchless PSHUFB 16B expand
                      (patch j-small-off)
                      (em-m f-ld16 0 10 0)
                      (em f-mov32-rr 8 2)
                      (em f-shl32-i8 0 8 0 4)
                      (em-pshufb-m 0 3 8 0)
                      (em-m f-st16 0 7 0)
                      (em f-cmp32-i8 0 0 0 16)
                      (let ((j-adv2 (j-fwd f-jbe32)))
                        ;; ml = 17 or 18: 2nd 16B copy shifted by step[off] (9..16)
                        (em-m f-movzx8 1 3 256 2 1)  ; ecx = tbl[256 + off]
                        (em-m f-ld16 0 7 0)          ; xmm0 = 16 valid repeated bytes at [rdi]
                        (em-m f-st16 0 7 0 1 1)      ; [rdi + step] = xmm0
                        (patch j-adv2))
                      (em f-add64-rr 7 0)
                      (j-back f-jmp32 loop-top))

                    ;; ---- slow_lit (lits == 15) ----
                    (patch j-slow-lit)
                    (em-m f-lea64 8 6 -1) ; r8 = seq_src_start (for clean rollback if near tail)
                    (let ((lit-ext-top pos))
                      (em f-cmp64-rr 6 11)
                      (push (j-fwd f-jae32) bad-fixups)
                      (em-m f-movzx8 2 6 0)
                      (em f-add64-i8 0 6 0 1)
                      (em f-add32-rr 1 2)
                      (em f-cmp32-i32 0 2 0 255)
                      (j-back f-jz32 lit-ext-top))
                    ;; Check enough slack for wild copy + remaining block:
                    ;;   cur_src + lits + 24 <= src_end && cur_dst + lits + 48 <= dst_end
                    (em-m f-lea64 10 6 24 1 1)
                    (em f-cmp64-rr 10 11)
                    (let ((j-rb1 (j-fwd f-ja32)))
                      (em-m f-lea64 10 7 48 1 1)
                      (em f-cmp64-rr 10 9)
                      (let ((j-rb2 (j-fwd f-ja32)))
                        ;; Bulk wild literal copy: 32B YMM loop (if VEX) or 16B XMM loop
                        (em f-mov64-rr 10 6) ; src ptr
                        (em f-mov64-rr 8 7)  ; dst ptr
                        (em f-mov32-rr 2 1)  ; rem = lits
                        (when use-ymm
                          (let ((ylit-top pos))
                            (em f-cmp32-i8 0 2 0 32)
                            (let ((j-ylit-done (j-fwd f-jb32)))
                              (em-m f-ld32 0 10 0)
                              (em-m f-st32 0 8 0)
                              (em f-add64-i8 0 10 0 32)
                              (em f-add64-i8 0 8 0 32)
                              (em f-sub32-i8 0 2 0 32)
                              (j-back f-jmp32 ylit-top)
                              (patch j-ylit-done))))
                        (let ((xlit-top pos))
                          (em f-test32 2 2)
                          (let ((j-xlit-done (j-fwd f-jz32)))
                            (em-m f-ld16 0 10 0)
                            (em-m f-st16 0 8 0)
                            (em f-add64-i8 0 10 0 16)
                            (em f-add64-i8 0 8 0 16)
                            (em f-sub32-i8 0 2 0 16)
                            (j-back f-jg32 xlit-top)
                            (patch j-xlit-done)))
                        (em f-add64-rr 6 1)
                        (em f-add64-rr 7 1)
                        (j-back f-jmp32 after-lit)
                        ;; Roll back cur_src to seq_src_start and let exact Lisp finish tail
                        (patch j-rb1)
                        (patch j-rb2)
                        (em f-mov64-rr 6 8)
                        (push (j-fwd f-jmp32) done-fixups)))

                    ;; ---- slow_ml (ml_nib == 15, ml >= 19) ----
                    (patch j-slow-ml)
                    (em f-add32-i8 0 0 0 4) ; eax = 19
                    (let ((ml-ext-top pos))
                      (em f-cmp64-rr 6 11)
                      (push (j-fwd f-jae32) bad-fixups)
                      (em-m f-movzx8 1 6 0)
                      (em f-add64-i8 0 6 0 1)
                      (em f-add32-rr 0 1)
                      (em f-cmp32-i32 0 1 0 255)
                      (j-back f-jz32 ml-ext-top))
                    ;; Bounds check: cur_dst + ml <= dst_end
                    (em-m f-lea64 8 7 0 0 1)
                    (em f-cmp64-rr 8 9)
                    (push (j-fwd f-ja32) bad-fixups)
                    ;; If near end of dst (within 32B) or src (within 24B), copy exact length and exit
                    (em-m f-lea64 8 7 32 0 1)
                    (em f-cmp64-rr 8 9)
                    (let ((j-exact1 (j-fwd f-ja32)))
                      (em-m f-lea64 8 6 24)
                      (em f-cmp64-rr 8 11)
                      (let ((j-exact2 (j-fwd f-ja32)))
                        ;; Interior long match copy (safe for wild 16B/32B)
                        (em f-cmp32-i8 0 2 0 16)
                        (let ((j-long-small (j-fwd f-jb32)))
                          ;; off >= 16: YMM 32B loop (if off >= 32 & use-ymm) then XMM 16B wild loop
                          (em f-mov64-rr 8 7) ; dst cursor
                          (em f-mov32-rr 1 0) ; rem = ml
                          (when use-ymm
                            (em f-cmp32-i8 0 2 0 32)
                            (let ((j-no-ymm (j-fwd f-jb32)))
                              (let ((ym-top pos))
                                (em f-cmp32-i8 0 1 0 32)
                                (let ((j-ym-done (j-fwd f-jb32)))
                                  (em-m f-ld32 0 10 0)
                                  (em-m f-st32 0 8 0)
                                  (em f-add64-i8 0 10 0 32)
                                  (em f-add64-i8 0 8 0 32)
                                  (em f-sub32-i8 0 1 0 32)
                                  (j-back f-jmp32 ym-top)
                                  (patch j-ym-done)))
                              (patch j-no-ymm)))
                          (let ((xm-top pos))
                            (em f-test32 1 1)
                            (let ((j-xm-done (j-fwd f-jz32)))
                              (em-m f-ld16 0 10 0)
                              (em-m f-st16 0 8 0)
                              (em f-add64-i8 0 10 0 16)
                              (em f-add64-i8 0 8 0 16)
                              (em f-sub32-i8 0 1 0 16)
                              (j-back f-jg32 xm-top)
                              (patch j-xm-done)))
                          (em f-add64-rr 7 0)
                          (j-back f-jmp32 loop-top)

                          ;; Long match with 1 <= off < 16: PSHUFB 16B expand + step loop
                          (patch j-long-small)
                          (em-m f-ld16 0 10 0)
                          (em f-mov32-rr 8 2)
                          (em f-shl32-i8 0 8 0 4)
                          (em-pshufb-m 0 3 8 0)
                          (em-m f-st16 0 7 0)
                          (em-m f-movzx8 2 3 256 2 1) ; edx = step (9..16)
                          (em f-mov64-rr 10 7)        ; src = old cur_dst (16 valid bytes)
                          (em-m f-lea64 8 7 0 2 1)    ; dst = cur_dst + step
                          (em f-mov32-rr 1 0)         ; rem = ml
                          (em f-sub32-rr 1 2)         ; rem = ml - step (> 0 since ml >= 19)
                          (let ((sm-top pos))
                            (em-m f-ld16 0 10 0)
                            (em-m f-st16 0 8 0)
                            (em f-add64-rr 10 2)
                            (em f-add64-rr 8 2)
                            (em f-sub32-rr 1 2)
                            (j-back f-jg32 sm-top))
                          (em f-add64-rr 7 0)
                          (j-back f-jmp32 loop-top))

                        ;; Exact byte-copy match on exit (runs <= 1 time per block, zero overrun)
                        (patch j-exact1)
                        (patch j-exact2)
                        (let ((ex-top pos))
                          (em-m f-movzx8 1 10 0)
                          (em-m f-mov8-st 1 7 0)
                          (em f-add64-i8 0 10 0 1)
                          (em f-add64-i8 0 7 0 1)
                          (em f-sub32-i8 0 0 0 1)
                          (j-back f-jnz32 ex-top))
                        (push (j-fwd f-jmp32) done-fixups))))

                  ;; ---- done (exit cleanly to exact Lisp tail) ----
                  (patch j-short1)
                  (patch j-short2)
                  (dolist (fx done-fixups) (patch fx))
                  (em f-sub64-rr 6 5)      ; in_done  = cur_src - src_start
                  (em f-sub64-rr 7 14)     ; out_done = cur_dst - dst_start
                  (em-m f-mov64-st 6 15 16)
                  (em-m f-mov64-st 7 15 24)
                  (em-m f-mov64-i32 0 15 32 16 1 0 0) ; err = 0
                  (let ((j-epi (j-fwd f-jmp32)))
                    ;; ---- bad (corrupt block -> err = 1) ----
                    (dolist (fx bad-fixups) (patch fx))
                    (em-m f-mov64-i32 0 15 32 16 1 0 1)
                    (patch j-epi)
                    (when f-vzeroupper (em f-vzeroupper 0 0))
                    (dolist (r '(15 14 13 12 5 3)) (em f-pop64 0 r))
                    (em f-ret 0 0))))))))
      (let ((out (make-array pos :element-type '(unsigned-byte 8) :initial-element 0)))
        (dotimes (i pos (values out pos req pad))
          (setf (aref out i) (aref buf i))))))

  ;;; ---- Inflate fast interior kernel (pre-packed 10b/9b LUT + branchless refill + BZHI + PSHUFB) ---
  ;;;
  ;;; tbl (8192 B):
  ;;;   [   0..4095]: lfast[1024] x u32 LE (pre-packed 10-bit root litlen LUT):
  ;;;                 lit:   bit31=1 | (sym<<8) | clen
  ;;;                 match: bit30=1 | (lex<<25) | (lbase<<16) | ((clen+lex)<<8) | clen
  ;;;                 eob:   bit29=1 | clen;  invalid: bit28=1;  slow(>10b): 0
  ;;;   [4096..6143]: dfast[512]  x u32 LE (pre-packed 9-bit root dist LUT):
  ;;;                 valid: (dbase<<16) | ((dclen+dex)<<10) | (dex<<6) | dclen
  ;;;                 invalid: bit31=1;  slow(>9b): 0
  ;;;   [6144..6399]: shuf[16][16] PSHUFB masks for off=1..15
  ;;;   [6400..6415]: step[16] x u8 (9..16)
  ;;;   [6416..6543]: bitmask[16] x u64 LE ((1 << k) - 1, non-BMI2 fallback)
  ;;;
  ;;; state[0]=in_off(in/out), state[1]=in_end_off(in), state[2]=out_off(in/out),
  ;;; state[3]=out_end_off(in), state[4]=bits(in/out), state[5]=nbits(in/out),
  ;;; state[6]=status(out: 0=slow/tail, 1=EOB, 2=invalid stream).
  ;;;
  ;;; 100% zero-overrun exact-length match copies: never writes a single byte past dst + out + len!
  (defun x86-emit-decomp-inflate (plan)
    "Emit a System V x86-64 Inflate fast-interior kernel from PLAN -> (values bytes len req pad)."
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
           (bzhi64-name (and (consp strat) (getf strat :bzhi64-form)))
           (lalign (or (getf plan :loop-align) 16))
           (pad (or (getf plan :pad) 0))
           (req (x86-decomp-plan-req plan))
           (f-shuf (and shuf-name (x86f-index (x86-form-named shuf-name))))
           ;; Always select guaranteed-unaligned MOVDQU / VMOVDQU forms for the chosen vector tier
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
           (f-bzhi64 (and use-bmi2 bzhi64-name (x86f-index (x86-form-named bzhi64-name))))
           (f-vzeroupper (and use-vex (x86f-index (x86-form-named 'vzeroupper))))
           (f-push64 (x86f-index (x86-form-named 'push.r64)))
           (f-pop64 (x86f-index (x86-form-named 'pop.r64)))
           (f-mov64-rr (x86f-index (x86-form-named 'mov.r64.r/m64)))
           (f-mov64-st (x86f-index (x86-form-named 'mov.r/m64.r64)))
           (f-mov64-i32 (x86f-index (x86-form-named 'mov.r/m64.imm32)))
           (f-mov32-rr (x86f-index (x86-form-named 'mov.r32.r/m32)))
           (f-mov32-st (x86f-index (x86-form-named 'mov.r/m32.r32)))
           (f-mov32-i32 (x86f-index (x86-form-named 'mov.r32.imm32)))
           (f-mov16-st (x86f-index (x86-form-named 'mov.r/m16.r16)))
           (f-mov8-st (x86f-index (x86-form-named 'mov.r/m8.r8)))
           (f-movzx8 (x86f-index (x86-form-named 'movzx.r32.r/m8)))
           (f-movzx16 (x86f-index (x86-form-named 'movzx.r32.r/m16)))
           (f-lea64 (x86f-index (x86-form-named 'lea.r64.m)))
           (f-add64-rr (x86f-index (x86-form-named 'add.r64.r/m64)))
           (f-add64-i8 (x86f-index (x86-form-named 'add.r/m64.imm8)))
           (f-sub64-rr (x86f-index (x86-form-named 'sub.r64.r/m64)))
           (f-sub64-i8 (x86f-index (x86-form-named 'sub.r/m64.imm8)))
           (f-sub64-i32 (x86f-index (x86-form-named 'sub.r/m64.imm32)))
           (f-add32-rr (x86f-index (x86-form-named 'add.r32.r/m32)))
           (f-sub32-rr (x86f-index (x86-form-named 'sub.r32.r/m32)))
           (f-sub32-i8 (x86f-index (x86-form-named 'sub.r/m32.imm8)))
           (f-and32-i8 (x86f-index (x86-form-named 'and.r/m32.imm8)))
           (f-and32-i32 (x86f-index (x86-form-named 'and.r/m32.imm32)))
           (f-and64-rr (x86f-index (x86-form-named 'and.r64.r/m64)))
           (f-or64-rr (x86f-index (x86-form-named 'or.r64.r/m64)))
           (f-or32-i8 (x86f-index (x86-form-named 'or.r/m32.imm8)))
           (f-shl32-i8 (x86f-index (x86-form-named 'shl.r/m32.imm8)))
           (f-shr32-i8 (x86f-index (x86-form-named 'shr.r/m32.imm8)))
           (f-shl64-cl (x86f-index (x86-form-named 'shl.r/m64.cl)))
           (f-shr64-cl (x86f-index (x86-form-named 'shr.r/m64.cl)))
           (f-cmp64-rr (x86f-index (x86-form-named 'cmp.r64.r/m64)))
           (f-cmp32-i8 (x86f-index (x86-form-named 'cmp.r/m32.imm8)))
           (f-test32 (x86f-index (x86-form-named 'test.r/m32.r32)))
           (f-test32-i32 (x86f-index (x86-form-named 'test.r/m32.imm32)))
           (f-jmp32 (x86f-index (x86-form-named 'jmp.rel32)))
           (f-je32 (x86f-index (x86-form-named 'jz.rel32)))
           (f-jb32 (x86f-index (x86-form-named 'jb.rel32)))
           (f-jbe32 (x86f-index (x86-form-named 'jbe.rel32)))
           (f-jae32 (x86f-index (x86-form-named 'jnb.rel32)))
           (f-ja32 (x86f-index (x86-form-named 'jnbe.rel32)))
           (f-jns32 (x86f-index (x86-form-named 'jns.rel32)))
           (f-jle32 (x86f-index (x86-form-named 'jle.rel32)))
           (f-jl32 (x86f-index (x86-form-named 'jl.rel32)))
           (f-nop (x86f-index (x86-form-named 'nop)))
           (f-ret (x86f-index (x86-form-named 'ret)))
           (buf (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0))
           (pos 0))
      (unless (and f-shuf f-ld16 f-st16)
        (return-from x86-emit-decomp-inflate (values nil 0 0 0)))
      (labels ((em (form reg rm &optional (vvvv 0) (imm 0))
                 (setq pos (x86-emit buf pos form reg rm vvvv imm)))
               (em-m (form reg base disp &optional (idx 16) (scale 1) (vvvv 0) (imm 0))
                 (setq pos (x86-emit-mem buf pos form reg base idx scale disp vvvv imm)))
               (j-fwd (form)
                 (em form 0 0 0 0)
                 (- pos 4))
               (j-back (form tgt)
                 (let ((fx (j-fwd form)))
                   (x86-decomp-put-rel32 buf fx tgt)))
               (patch (fx &optional (tgt pos))
                 (x86-decomp-put-rel32 buf fx tgt))
               (align-to (a)
                 (loop while (/= (mod pos a) 0) do (em f-nop 0 0)))
               ;; dst = src << cnt-reg (may clobber rcx if non-BMI2 and cnt-reg != 1)
               (em-shl64-3 (dst src cnt-reg)
                 (if f-shlx64
                     (em f-shlx64 dst src cnt-reg 0)
                     (progn
                       (unless (= cnt-reg 1) (em f-mov32-rr 1 cnt-reg))
                       (unless (= dst src) (em f-mov64-rr dst src))
                       (em f-shl64-cl 0 dst))))
               ;; dst = src >> cnt-reg (may clobber rcx if non-BMI2 and cnt-reg != 1)
               (em-shr64-3 (dst src cnt-reg)
                 (if f-shrx64
                     (em f-shrx64 dst src cnt-reg 0)
                     (progn
                       (unless (= cnt-reg 1) (em f-mov32-rr 1 cnt-reg))
                       (unless (= dst src) (em f-mov64-rr dst src))
                       (em f-shr64-cl 0 dst))))
               ;; dst = src & ((1 << cnt-reg) - 1) (cnt-reg in 0..15)
               (em-bzhi64 (dst src cnt-reg)
                 (if f-bzhi64
                     (em f-bzhi64 dst src cnt-reg 0)
                     (progn
                       (unless (= dst src) (em f-mov64-rr dst src))
                       (em-m f-and64-rr dst 13 6416 cnt-reg 8))))
               ;; Exact zero-overrun short copy for 1 <= len <= 15 from src-reg to r7 (cur_dst),
               ;; len in rax (0). Clobbers rax, rcx, rdx, r10. Advances r7 += len!
               (emit-short-exact-copy (src-reg)
                 (em f-cmp32-i8 0 0 0 8)
                 (let ((j-lt8 (j-fwd f-jb32)))
                   ;; 8..15 bytes: two overlapping 8B copies (0 overrun!)
                   (em-m f-mov64-rr 2 src-reg 0)
                   (em-m f-mov64-rr 10 src-reg -8 0 1)
                   (em-m f-mov64-st 2 7 0)
                   (em-m f-mov64-st 10 7 -8 0 1)
                   (em f-add64-rr 7 0)
                   (let ((j-s1 (j-fwd f-jmp32)))
                     (patch j-lt8)
                     (em f-cmp32-i8 0 0 0 4)
                     (let ((j-lt4 (j-fwd f-jb32)))
                       ;; 4..7 bytes: two overlapping 4B copies
                       (em-m f-mov32-rr 2 src-reg 0)
                       (em-m f-mov32-rr 10 src-reg -4 0 1)
                       (em-m f-mov32-st 2 7 0)
                       (em-m f-mov32-st 10 7 -4 0 1)
                       (em f-add64-rr 7 0)
                       (let ((j-s2 (j-fwd f-jmp32)))
                         (patch j-lt4)
                         (em f-cmp32-i8 0 0 0 2)
                         (let ((j-lt2 (j-fwd f-jb32)))
                           ;; 2..3 bytes: word + last byte
                           (em-m f-movzx16 2 src-reg 0)
                           (em-m f-mov16-st 2 7 0)
                           (em-m f-movzx8 10 src-reg -1 0 1)
                           (em-m f-mov8-st 10 7 -1 0 1)
                           (em f-add64-rr 7 0)
                           (let ((j-s3 (j-fwd f-jmp32)))
                             (patch j-lt2)
                             ;; 1 byte (or 0 for small-off tail)
                             (em f-test32 0 0)
                             (let ((j-z (j-fwd f-je32)))
                               (em-m f-movzx8 2 src-reg 0)
                               (em-m f-mov8-st 2 7 0)
                               (em f-add64-i8 0 7 0 1)
                               (patch j-z))
                             (patch j-s3)))
                         (patch j-s2)))
                     (patch j-s1)))))
        ;; ---- Prologue ----
        ;; Saved callee-saved regs (6 pushes + 8 ret + 24 sub = 80 = 16B aligned):
        ;;   r3(rbx)=bits, r5(rbp)=src_start, r12=nbits, r13=tbl, r14=dst_start, r15=state
        ;;   r6(rsi)=cur_src, r7(rdi)=cur_dst, r8=src_safe, r9=dst_safe
        (dolist (r '(3 5 12 13 14 15)) (em f-push64 0 r))
        (em f-sub64-i8 0 4 0 24) ; [rsp+0..15] = 16B scratch for PSHUFB tail
        (em f-mov64-rr 5 7)      ; rbp = src_start (arg0 rdi)
        (em f-mov64-rr 14 6)     ; r14 = dst_start (arg1 rsi)
        (em f-mov64-rr 13 1)     ; r13 = tbl (arg3 rcx)
        (em f-mov64-rr 15 8)     ; r15 = state (arg4 r8)

        ;; Load cursors & bounds from state[0..5]
        (em-m f-mov64-rr 6 15 0)    ; r6 = in_off
        (em f-add64-rr 6 5)         ; r6 = cur_src = src_start + in_off
        (em-m f-mov64-rr 8 15 8)    ; r8 = in_end_off
        (em f-add64-rr 8 5)         ; r8 = src_end
        (em-m f-mov64-rr 7 15 16)   ; r7 = out_off
        (em f-add64-rr 7 14)        ; r7 = cur_dst = dst_start + out_off
        (em-m f-mov64-rr 9 15 24)   ; r9 = out_end_off
        (em f-add64-rr 9 14)        ; r9 = dst_end
        (em-m f-mov64-rr 3 15 32)   ; rbx = bits
        (em-m f-mov64-rr 12 15 40)  ; r12 = nbits

        ;; Compute safe limits: src_safe = src_end - 24 (covers 2 refills/iter), dst_safe = dst_end - 264
        ;; Guard underflow AND nbits >= 64 at entry (once!)
        (let ((done-slow-fixups nil)
              (done-eob-fixups nil)
              (done-err-fixups nil)
              (non-lit-fixups nil)
              (non-lit-refill-fixups nil)
              (loop-next-fixups nil))
          (em f-cmp32-i8 0 12 0 64)
          (push (j-fwd f-jae32) done-slow-fixups)
          (em f-mov64-rr 0 8)
          (em f-sub64-rr 0 6) ; src_end - cur_src
          (em f-cmp32-i8 0 0 0 24)
          (push (j-fwd f-jb32) done-slow-fixups)
          (em f-mov64-rr 0 9)
          (em f-sub64-rr 0 7) ; dst_end - cur_dst
          (em f-sub64-i32 0 9 0 264) ; r9 = dst_safe = dst_end - 264
          (em f-sub64-i32 0 0 0 264) ; rax -= 264; CF=1 (jb) if < 264!
          (push (j-fwd f-jb32) done-slow-fixups)
          (em f-sub64-i8 0 8 0 24)   ; r8 = src_safe = src_end - 24

          ;; Initial one-time refill so nbits >= 56 >= 10 before entering overlapped loop_top!
          (em-m f-mov64-rr 2 6 0)
          (em-shl64-3 2 2 12)
          (em f-or64-rr 3 2)
          (em f-mov32-i32 0 2 0 63)
          (em f-sub32-rr 2 12)
          (em f-shr32-i8 0 2 0 3)
          (em f-add64-rr 6 2)
          (em f-or32-i8 0 12 0 56)

          ;; ---- Main hot loop (aligned) ----
          (align-to lalign)
          (dotimes (p pad) (declare (ignore p)) (em f-nop 0 0))
          (let ((loop-top pos))
            ;; 1. OVERLAPPED Symbol #1 lfast load + unconditional branchless 64-bit refill!
            ;;    Invariant: nbits >= 16 >= 10 at loop_top, so (bits & 1023) is 100% valid BEFORE refill!
            ;;    Issuing lfast[bits & 1023] in parallel with [cur_src] refill hides 5 cycles every iter!
            (em f-mov32-rr 0 3)
            (em f-and32-i32 0 0 0 1023)
            (em-m f-mov32-rr 0 13 0 0 4)  ; eax = lfast[bits & 1023] (overlaps with refill!)
            (em-m f-mov64-rr 2 6 0)       ; rdx = *(u64*)cur_src
            (em-shl64-3 2 2 12)           ; rdx <<= nbits
            (em f-or64-rr 3 2)            ; bits |= rdx
            (em f-mov32-i32 0 2 0 63)     ; edx = 63
            (em f-sub32-rr 2 12)          ; edx = 63 - nbits
            (em f-shr32-i8 0 2 0 3)       ; edx = (63 - nbits) >> 3
            (em f-add64-rr 6 2)           ; cur_src += bytes
            (em f-or32-i8 0 12 0 56)      ; nbits |= 56 (now 56..63!)

            ;; 2. Dispatch Symbol #1 (nbits >= 56 >= 37: match transitions directly to non_lit!)
            (em f-test32 0 0)
            (push (j-fwd f-jns32) non-lit-fixups)
            ;; Literal #1: write sym, consume clen
            (em f-mov32-rr 2 0)
            (em f-shr32-i8 0 2 0 8)
            (em-m f-mov8-st 2 7 0)
            (em f-add64-i8 0 7 0 1)
            (em-shr64-3 3 3 0)            ; bits >>= (clen = low 6b of eax)
            (em f-and32-i8 0 0 0 15)      ; eax = clen
            (em f-sub32-rr 12 0)          ; nbits -= clen (now >= 46 >= 37!)

            ;; 3. Symbol #2 (nbits >= 46 >= 37: match STILL transitions directly to non_lit!)
            (em f-mov32-rr 0 3)
            (em f-and32-i32 0 0 0 1023)
            (em-m f-mov32-rr 0 13 0 0 4)
            (em f-test32 0 0)
            (push (j-fwd f-jns32) non-lit-fixups)
            ;; Literal #2
            (em f-mov32-rr 2 0)
            (em f-shr32-i8 0 2 0 8)
            (em-m f-mov8-st 2 7 0)
            (em f-add64-i8 0 7 0 1)
            (em-shr64-3 3 3 0)
            (em f-and32-i8 0 0 0 15)
            (em f-sub32-rr 12 0)          ; nbits >= 36

            ;; 4. Speculative Literals #3..#4: guarantees nbits >= 16 >= 10 on loop_next!
            ;;    On non-lit, refill preserving eax and fall straight into non_lit (0 re-lookup!)
            (dotimes (_k 2)
              (declare (ignore _k))
              (em f-mov32-rr 0 3)
              (em f-and32-i32 0 0 0 1023)
              (em-m f-mov32-rr 0 13 0 0 4)
              (em f-test32 0 0)
              (push (j-fwd f-jns32) non-lit-refill-fixups)
              (em f-mov32-rr 2 0)
              (em f-shr32-i8 0 2 0 8)
              (em-m f-mov8-st 2 7 0)
              (em f-add64-i8 0 7 0 1)
              (em-shr64-3 3 3 0)
              (em f-and32-i8 0 0 0 15)
              (em f-sub32-rr 12 0))
            (push (j-fwd f-jmp32) loop-next-fixups)

            ;; ---- non_lit_refill: refill bits using rdx/rcx (preserving eax!) then fall into non_lit ----
            (dolist (fx non-lit-refill-fixups) (patch fx))
            (em-m f-mov64-rr 2 6 0)
            (em-shl64-3 2 2 12)
            (em f-or64-rr 3 2)
            (em f-mov32-i32 0 2 0 63)
            (em f-sub32-rr 2 12)
            (em f-shr32-i8 0 2 0 3)
            (em f-add64-rr 6 2)
            (em f-or32-i8 0 12 0 56)

            ;; ---- non_lit: eax = lfast entry (bit 31 = 0), rbx & r12 unmodified for this sym ----
            (dolist (fx non-lit-fixups) (patch fx))
            (em f-test32-i32 0 0 0 #x40000000) ; match?
            (let ((j-not-match (j-fwd f-je32)))
              ;; ---- Match decode: tot1 is in low 6b of eax, tot2 in low 6b of r11d! ----
              ;; Start dfast load IMMEDIATELY in 2 cycles (rbx & r12 untouched until dfast check!)
              (em-shr64-3 10 3 0)               ; r10 = bits >> tot1 (low 6b of eax = tot1!)
              (em f-mov32-rr 11 10)
              (em f-and32-i32 0 11 0 511)
              (em-m f-mov32-rr 11 13 4096 11 4) ; r11d = dfast[r10 & 511]
              (em f-test32 11 11)
              (let ((j-dist-bad (j-fwd f-jle32)))
                ;; Commit bits & nbits immediately on critical path: rbx = r10 >> tot2!
                (em f-mov32-rr 1 0)
                (em f-and32-i8 0 1 0 15)        ; rcx = tot1 (1..15)
                (em f-sub32-rr 12 1)            ; nbits -= tot1
                ;; Compute len -> rax (3..258) using old rbx BEFORE overwriting rbx!
                (em f-mov32-rr 1 0)
                (em f-shr32-i8 0 1 0 8)
                (em f-and32-i8 0 1 0 15)        ; rcx = clen (1..10)
                (em-shr64-3 2 3 1)              ; rdx = old_bits >> clen
                (em f-mov32-rr 1 0)
                (em f-shr32-i8 0 1 0 25)
                (em f-and32-i8 0 1 0 15)        ; rcx = lex (0..5)
                (em-bzhi64 2 2 1)               ; rdx = len_extra
                (em f-shr32-i8 0 0 0 16)
                (em f-and32-i32 0 0 0 511)      ; eax = len_base (3..258)
                (em f-add32-rr 0 2)             ; rax = len (3..258)

                ;; Commit dist: rbx = r10 >> tot2 (low 6b of r11!), nbits -= tot2, r11 = dist
                (em-shr64-3 3 10 11)            ; rbx = r10 >> tot2 (committed in 1 cycle!)
                (em f-mov32-rr 1 11)
                (em f-and32-i8 0 1 0 31)        ; rcx = tot2 (1..22)
                (em f-sub32-rr 12 1)            ; nbits -= tot2 (committed!)
                (em f-mov32-rr 1 11)
                (em f-shr32-i8 0 1 0 10)
                (em f-and32-i8 0 1 0 15)        ; rcx = dclen (1..9)
                (em-shr64-3 2 10 1)             ; rdx = r10 >> dclen
                (em f-mov32-rr 1 11)
                (em f-shr32-i8 0 1 0 6)
                (em f-and32-i8 0 1 0 15)        ; rcx = dex (0..13)
                (em-bzhi64 2 2 1)               ; rdx = dist_extra
                (em f-shr32-i8 0 11 0 16)       ; r11 = dist_base (1..24577)
                (em f-add32-rr 11 2)            ; r11 = dist (1..32768)

                ;; Bounds check: dist <= cur_dst - dst_start
                (em f-mov64-rr 10 7)
                (em f-sub64-rr 10 14)           ; r10 = out
                (em f-cmp64-rr 11 10)
                (push (j-fwd f-ja32) done-err-fixups)

                ;; r1 = msrc = cur_dst - dist
                (em f-mov64-rr 1 7)
                (em f-sub64-rr 1 11)

                ;; ---- Exact zero-overrun match copy: r1=msrc, r7=cur_dst, rax=len, r11=dist ----
                (em f-cmp32-i8 0 11 0 16)
                (let ((j-small-dist (j-fwd f-jb32)))
                  ;; dist >= 16
                  (em f-cmp32-i8 0 0 0 16)
                  (let ((j-long16 (j-fwd f-ja32)))
                    ;; 3 <= len <= 16 (common case!)
                    (em f-cmp32-i8 0 0 0 8)
                    (let ((j-lt8 (j-fwd f-jb32)))
                      ;; 8..16 bytes: two overlapping 8B copies (ZERO overrun!)
                      (em-m f-mov64-rr 2 1 0)
                      (em-m f-mov64-rr 10 1 -8 0 1)
                      (em-m f-mov64-st 2 7 0)
                      (em-m f-mov64-st 10 7 -8 0 1)
                      (em f-add64-rr 7 0)
                      (push (j-fwd f-jmp32) loop-next-fixups)
                      (patch j-lt8))
                    (em f-cmp32-i8 0 0 0 4)
                    (let ((j-lt4 (j-fwd f-jb32)))
                      ;; 4..7 bytes: two overlapping 4B copies
                      (em-m f-mov32-rr 2 1 0)
                      (em-m f-mov32-rr 10 1 -4 0 1)
                      (em-m f-mov32-st 2 7 0)
                      (em-m f-mov32-st 10 7 -4 0 1)
                      (em f-add64-rr 7 0)
                      (push (j-fwd f-jmp32) loop-next-fixups)
                      (patch j-lt4))
                    ;; len == 3 (DEFLATE minimum match length is 3!)
                    (em-m f-movzx16 2 1 0)
                    (em-m f-mov16-st 2 7 0)
                    (em-m f-movzx8 10 1 2)
                    (em-m f-mov8-st 10 7 2)
                    (em f-add64-i8 0 7 0 3)
                    (push (j-fwd f-jmp32) loop-next-fixups)

                    ;; dist >= 16, len > 16: optional 32B YMM loop (when dist >= 32) + 16B loop + exact 16B tail
                    (patch j-long16)
                    (em f-mov64-rr 2 1)           ; rdx = msrc_base
                    (em f-mov64-rr 10 7)          ; r10 = dst_base
                    (when (and f-ld32 f-st32)
                      (em f-cmp32-i8 0 11 0 32)
                      (let ((j-no-ymm (j-fwd f-jb32)))
                        (em f-mov64-rr 11 0)      ; r11 = rem = len
                        (em f-cmp32-i8 0 11 0 32)
                        (let ((j-ymm-done (j-fwd f-jbe32)))
                          (let ((cp32-top pos))
                            (em-m f-ld32 0 1 0)
                            (em-m f-st32 0 7 0)
                            (em f-add64-i8 0 1 0 32)
                            (em f-add64-i8 0 7 0 32)
                            (em f-sub32-i8 0 11 0 32)
                            (em f-cmp32-i8 0 11 0 32)
                            (j-back f-ja32 cp32-top))
                          (patch j-ymm-done))
                        ;; Exact overlapping-end 32B tail (len > 32? Wait: if len <= 32 fell through to j-ymm-done with r11=len in 17..32!)
                        (em f-cmp32-i8 0 11 0 16)
                        (let ((j-tail-only (j-fwd f-jbe32)))
                          (em-m f-ld16 0 1 0)
                          (em-m f-st16 0 7 0)
                          (patch j-tail-only))
                        (em-m f-ld16 0 2 -16 0 1)
                        (em-m f-st16 0 10 -16 0 1)
                        (em-m f-lea64 7 10 0 0 1)
                        (push (j-fwd f-jmp32) loop-next-fixups)
                        (patch j-no-ymm)))
                    (em f-mov64-rr 11 0)          ; r11 = rem = len
                    (let ((cp16-top pos))
                      (em-m f-ld16 0 1 0)
                      (em-m f-st16 0 7 0)
                      (em f-add64-i8 0 1 0 16)
                      (em f-add64-i8 0 7 0 16)
                      (em f-sub32-i8 0 11 0 16)
                      (em f-cmp32-i8 0 11 0 16)
                      (j-back f-ja32 cp16-top))
                    ;; Exact overlapping-end 16B tail at [base + len - 16]
                    (em-m f-ld16 0 2 -16 0 1)
                    (em-m f-st16 0 10 -16 0 1)
                    (em-m f-lea64 7 10 0 0 1)     ; cur_dst = dst_base + len
                    (push (j-fwd f-jmp32) loop-next-fixups))

                  ;; ---- small_dist (1 <= dist < 16): PSHUFB 16B broadcast + exact zero-overrun copy ----
                  (patch j-small-dist)
                  (em-m f-ld16 0 1 0)           ; xmm0 = 16B starting at cur_dst - dist
                  (em f-mov32-rr 2 11)
                  (em f-shl32-i8 0 2 0 4)       ; rdx = dist * 16
                  (if use-vex
                      (em-m f-shuf 0 13 6144 2 1 0)
                      (em-m f-shuf 0 13 6144 2 1))
                  (em-m f-st16 0 4 0)           ; [rsp+0..15] = 16B repeated pattern!
                  (em f-cmp32-i8 0 0 0 16)
                  (let ((j-sm-short (j-fwd f-jb32)))
                    ;; len >= 16: write 16B chunks advancing by step[dist] while rem >= 16
                    (em-m f-movzx8 1 13 6400 11 1) ; rcx = step (9..16)
                    (let ((sm-top pos))
                      (em-m f-st16 0 7 0)
                      (em f-add64-rr 7 1)
                      (em f-sub32-rr 0 1)
                      (em f-cmp32-i8 0 0 0 16)
                      (j-back f-jae32 sm-top))
                    (patch j-sm-short))
                  ;; Remaining 0..15 bytes copied exactly from [rsp] scratch (ZERO overrun!)
                  (emit-short-exact-copy 4)
                  (push (j-fwd f-jmp32) loop-next-fixups))

                ;; ---- dist_bad: r11d <= 0 (0 = >9b slow with rbx/r12 UNMODIFIED!, <0 = invalid) ----
                (patch j-dist-bad)
                (em f-test32 11 11)
                (push (j-fwd f-je32) done-slow-fixups)
                (push (j-fwd f-jmp32) done-err-fixups))

              ;; ---- not_match: EOB (bit 29), invalid (bit 28), or slow (>10b, eax == 0) ----
              (patch j-not-match)
              (em f-test32 0 0)
              (push (j-fwd f-je32) done-slow-fixups)
              (em f-test32-i32 0 0 0 #x20000000) ; EOB?
              (push (j-fwd f-je32) done-err-fixups)
              ;; EOB: consume clen bits and exit with status = 1
              (em-shr64-3 3 3 0)
              (em f-and32-i8 0 0 0 15)
              (em f-sub32-rr 12 0)
              (push (j-fwd f-jmp32) done-eob-fixups))

            ;; ---- loop_next: check interior safe bounds and loop ----
            (dolist (fx loop-next-fixups) (patch fx))
            (em f-cmp64-rr 6 8)
            (push (j-fwd f-jae32) done-slow-fixups)
            (em f-cmp64-rr 7 9)
            (j-back f-jb32 loop-top))

          ;; ---- Exit paths ----
          (dolist (fx done-slow-fixups) (patch fx))
          (em-m f-mov64-i32 0 15 48 16 1 0 0) ; status = 0 (slow/tail)
          (let ((j-ex1 (j-fwd f-jmp32)))
            (dolist (fx done-eob-fixups) (patch fx))
            (em-m f-mov64-i32 0 15 48 16 1 0 1) ; status = 1 (EOB)
            (let ((j-ex2 (j-fwd f-jmp32)))
              (dolist (fx done-err-fixups) (patch fx))
              (em-m f-mov64-i32 0 15 48 16 1 0 2) ; status = 2 (invalid)
              (patch j-ex1)
              (patch j-ex2)
              ;; Mask upper bits of rbx above r12d so returned BITS has strict zero upper bits!
              (em f-cmp32-i8 0 12 0 64)
              (let ((j-full64 (j-fwd f-jae32)))
                (em f-test32 12 12)
                (let ((j-zero-bits (j-fwd f-je32)))
                  (em f-mov32-i32 0 1 0 64) ; ecx = 64
                  (em f-sub32-rr 1 12)      ; ecx = 64 - nbits (1..63)
                  (em f-shl64-cl 0 3)
                  (em f-shr64-cl 0 3)
                  (let ((j-bits-ok (j-fwd f-jmp32)))
                    (patch j-zero-bits)
                    (em f-mov64-i32 0 3 0 0)
                    (patch j-bits-ok)))
                (patch j-full64))
              ;; Store updated in_off, out_off, bits, nbits back into state
              (em f-sub64-rr 6 5)      ; cur_src - src_start
              (em f-sub64-rr 7 14)     ; cur_dst - dst_start
              (em-m f-mov64-st 6 15 0)
              (em-m f-mov64-st 7 15 16)
              (em-m f-mov64-st 3 15 32)
              (em-m f-mov64-st 12 15 40)
              (when f-vzeroupper (em f-vzeroupper 0 0))
              (em f-add64-i8 0 4 0 24)
              (dolist (r '(15 14 13 12 5 3)) (em f-pop64 0 r))
              (em f-ret 0 0)))))
      (let ((out (make-array pos :element-type '(unsigned-byte 8) :initial-element 0)))
        (dotimes (i pos (values out pos req pad))
          (setf (aref out i) (aref buf i)))))))
