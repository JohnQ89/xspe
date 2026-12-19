;;;; adlerhw.lisp - emit native x86-64 SIMD Adler-32 kernels from core:adler-plan.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Emits System V x86-64 ABI kernels (callable via sysv_abi on Win64 through host-code-run-mem):
;;;;
;;;;   void kernel(uint8_t *buf, uint32_t blocks, const uint8_t *rk, uint8_t *iv)
;;;;     rdi (7): buf      (contiguous 16 * blocks bytes)
;;;;     rsi (6): blocks   (zero-extended from u32 esi)
;;;;     rdx (2): rk       (240-byte constant table: [0..63]=wt64, [64..95]=wt32,
;;;;                        [80..95]=wt16, [96..159]=ones16)
;;;;     rcx (1): iv       (16-byte state: u32 LE s1 at [0..3], u32 LE s2 at [4..7])
;;;;
;;;; Every emitted instruction goes exclusively through isa.x86::x86-emit / x86-emit-mem
;;;; using the exact DEFINSN forms discovered by core:adler-plan (512-bit ZMM AVX-512 VNNI
;;;; VPDPBUSD+VPSADBW, 512-bit ZMM AVX-512 BW VPSADBW+VPMADDUBSW+VPMADDWD, 256-bit YMM AVX2,
;;;; or 128-bit XMM SSSE3). All used registers (rax, rcx, rdx, rsi, rdi, r8-r11,
;;;; xmm0-xmm13 / ymm0-ymm13 / zmm0-zmm13) are caller-saved.

(in-package :isa.x86)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(x86-adler-plan-req x86-emit-adler32))

  ;; Runtime CPUID requirement mask bits (checked by lib:adler-hw-probe-caps for kind=1):
  ;;   bit 0 (1): SSSE3 (CPUID.1:ECX[9])
  ;;   bit 1 (2): AVX2 + AVX + OSXSAVE + XCR0[2:1]=3 (CPUID.7.0:EBX[5])
  ;;   bit 2 (4): AVX-512F + AVX-512BW + OSXSAVE + XCR0[7:5,2:1]=0xE6 (CPUID.7.0:EBX[16,30])
  ;;   bit 3 (8): AVX-512 VNNI (CPUID.7.0:ECX[11])
  (defun x86-adler-form-req (form-name)
    (let* ((f (and form-name (x86-form-named form-name)))
           (cpuid (and f (x86f-cpuid f)))
           (mask 0))
      (when (member :ssse3 cpuid :test #'string-equal) (setq mask (logior mask 1)))
      (when (member :avx cpuid :test #'string-equal) (setq mask (logior mask 2)))
      (when (member :avx2 cpuid :test #'string-equal) (setq mask (logior mask 2)))
      (when (member :avx512f cpuid :test #'string-equal) (setq mask (logior mask 4 2)))
      (when (member :avx512bw cpuid :test #'string-equal) (setq mask (logior mask 4 2)))
      (when (member :avx512vnni cpuid :test #'string-equal) (setq mask (logior mask 8 4 2)))
      mask))

  (defun x86-adler-plan-req (plan)
    "Required runtime CPUID feature mask for PLAN's discovered Adler-32 forms, or 0 for software."
    (let* ((kernel (getf plan :kernel))
           (strat (and kernel (getf kernel :strategy))))
      (if (and (consp strat) (getf strat :form))
          (let* ((lanes (getf strat :lanes 1))
                 (kind (getf strat :kind))
                 (req (logior (x86-adler-form-req (getf strat :form))
                              (x86-adler-form-req (getf strat :sad-form))
                              (x86-adler-form-req (getf strat :maddwd-form)))))
            (cond ((and (eq kind :dot-u8) (= lanes 4)) (logior req 8 4 2))
                  ((= lanes 4) (logior req 4 2))
                  ((= lanes 2) (logior req 2))
                  (t (logior req 1))))
          0)))

  (defun x86-adler-copy-code (buf pos)
    (let ((out (make-array pos :element-type '(unsigned-byte 8) :initial-element 0)))
      (dotimes (i pos out) (setf (aref out i) (aref buf i)))))

  (defun x86-emit-adler32-kernel (lanes kind unroll pad req sad-form main-form maddwd-form)
    "Emit a System V x86-64 Adler-32 SIMD kernel for LANES in {1, 2, 4} (16/32/64B vectors),
     KIND in {:dot-u8, :madd-u8}, UNROLL in {1, 2, 4} (4 for 512-bit :dot-u8), with internal
     NMAX chunking, division-free mod 65521, and 16-byte tail handling."
    (let* ((unroll (cond ((and (eq kind :dot-u8) (= lanes 4) (>= unroll 4)) 4)
                         ((>= unroll 2) 2)
                         (t 1)))
           (use-vex (>= lanes 2))
           (use-zmm (= lanes 4))
           (step-bytes (* 16 lanes))
           ;; Max 16-byte blocks per NMAX chunk (<= 5552 bytes, multiple of lanes*unroll):
           ;;   lanes=4, unroll=4 (256B): 84 ZMMs = 5376B = 336 blocks (exact 21x 256B)
           ;;   lanes=4, unroll<=2 (128B): 86 ZMMs = 5504B = 344 blocks
           ;;   lanes=2 (32B): 172 YMMs = 5504B = 344 blocks
           ;;   lanes=1 (16B): 346 XMMs = 5536B = 346 blocks
           (chunk-max-blocks (cond ((and (= lanes 4) (= unroll 4)) 336)
                                   ((>= lanes 2) 344)
                                   (t 346)))
           (vec-shift (ecase lanes (4 6) (2 5) (1 4)))
           (lanes-shift (ecase lanes (4 2) (2 1) (1 0)))
           (lanes-mask (ecase lanes (4 #xFC) (2 #xFE) (1 #xFF)))
           (wt-disp (ecase lanes (4 0) (2 64) (1 80)))
           (buf (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0))
           (pos 0)
           ;; Discovered DEFINSN forms
           (f-sad (x86f-index (x86-form-named sad-form)))
           (f-main (x86f-index (x86-form-named main-form)))
           (f-maddwd (and maddwd-form (x86f-index (x86-form-named maddwd-form))))
           ;; Main vector support forms matching LANES
           (f-vld (x86f-index (x86-form-named (ecase lanes
                                               (4 'vmovdqu64.zmm.zmm/m512)
                                               (2 'vmovdqu.ymm.ymm/m256)
                                               (1 'movdqu.xmm.xmm/m128)))))
           (f-vzero (x86f-index (x86-form-named (ecase lanes
                                                 (4 'vpxord.zmm.zmm.zmm/m512)
                                                 (2 'vpxor.ymm.ymm.ymm/m256)
                                                 (1 'pxor.xmm.xmm/m128)))))
           (f-vpadd (x86f-index (x86-form-named (ecase lanes
                                                 (4 'vpaddd.zmm.zmm.zmm/m512)
                                                 (2 'vpaddd.ymm.ymm.ymm/m256)
                                                 (1 'paddd.xmm.xmm/m128)))))
           (f-vpsll (x86f-index (x86-form-named (ecase lanes
                                                 (4 'vpslld.zmm.zmm/m512.imm8)
                                                 (2 'vpslld.ymm.ymm.imm8)
                                                 (1 'pslld.xmm.imm8)))))
           ;; Reduction & tail XMM/YMM forms
           (f-vext256 (and use-zmm (x86f-index (x86-form-named 'vextracti64x4.ymm/m256.zmm.imm8))))
           (f-vext128 (and use-vex (x86f-index (x86-form-named 'vextracti128.xmm/m128.ymm.imm8))))
           (f-vpadd-y (and use-vex (x86f-index (x86-form-named 'vpaddd.ymm.ymm.ymm/m256))))
           (f-vpadd-x (x86f-index (x86-form-named (if use-vex 'vpaddd.xmm.xmm.xmm/m128 'paddd.xmm.xmm/m128))))
           (f-vpshufd-x (x86f-index (x86-form-named (if use-vex 'vpshufd.xmm.xmm/m128.imm8 'pshufd.xmm.xmm/m128.imm8))))
           (f-vmovd-ld (x86f-index (x86-form-named (if use-vex 'vmovd.xmm.r32/m32 'movd.xmm.r/m32))))
           (f-vmovd-st (x86f-index (x86-form-named (if use-vex 'vmovd.r32/m32.xmm 'movd.r/m32.xmm))))
           ;; Tail VEX XMM forms (used only when LANES >= 2 for remaining 1..3 16-byte blocks)
           (f-vld-x (and use-vex (x86f-index (x86-form-named 'vmovdqu.xmm.xmm/m128))))
           (f-vpxor-x (and use-vex (x86f-index (x86-form-named 'vpxor.xmm.xmm.xmm/m128))))
           (f-vpsad-x (and use-vex (x86f-index (x86-form-named 'vpsadbw.xmm.xmm.xmm/m128))))
           (f-vmadd-x (and use-vex (x86f-index (x86-form-named 'vpmaddubsw.xmm.xmm.xmm/m128))))
           (f-vmaddwd-x (and use-vex (x86f-index (x86-form-named 'vpmaddwd.xmm.xmm.xmm/m128))))
           (f-vpsll-x (and use-vex (x86f-index (x86-form-named 'vpslld.xmm.xmm.imm8))))
           (f-vzeroupper (and use-vex (x86f-index (x86-form-named 'vzeroupper))))
           ;; Scalar GP forms
           (f-mov32-rr (x86f-index (x86-form-named 'mov.r32.r/m32)))
           (f-mov32-st (x86f-index (x86-form-named 'mov.r/m32.r32)))
           (f-mov64-rr (x86f-index (x86-form-named 'mov.r64.r/m64)))
           (f-mov64-i32 (x86f-index (x86-form-named 'mov.r/m64.imm32)))
           (f-add32-rr (x86f-index (x86-form-named 'add.r32.r/m32)))
           (f-sub32-rr (x86f-index (x86-form-named 'sub.r32.r/m32)))
           (f-sub32-i32 (x86f-index (x86-form-named 'sub.r/m32.imm32)))
           (f-and32-i32 (x86f-index (x86-form-named 'and.r/m32.imm32)))
           (f-shl32-i8 (x86f-index (x86-form-named 'shl.r/m32.imm8)))
           (f-shr32-i8 (x86f-index (x86-form-named 'shr.r/m32.imm8)))
           (f-cmovae32 (x86f-index (x86-form-named 'cmovae.r32.r/m32)))
           (f-add64-i8 (x86f-index (x86-form-named 'add.r/m64.imm8)))
           (f-add64-i32 (x86f-index (x86-form-named 'add.r/m64.imm32)))
           (f-sub64-i8 (x86f-index (x86-form-named 'sub.r/m64.imm8)))
           (f-sub64-rr (x86f-index (x86-form-named 'sub.r64.r/m64)))
           (f-and64-i8 (x86f-index (x86-form-named 'and.r/m64.imm8)))
           (f-shr64-i8 (x86f-index (x86-form-named 'shr.r/m64.imm8)))
           (f-cmp64-i8 (x86f-index (x86-form-named 'cmp.r/m64.imm8)))
           (f-cmp64-i32 (x86f-index (x86-form-named 'cmp.r/m64.imm32)))
           (f-test64 (x86f-index (x86-form-named 'test.r/m64.r64)))
           (f-jz32 (x86f-index (x86-form-named 'jz.rel32)))
           (f-jnz32 (x86f-index (x86-form-named 'jnz.rel32)))
           (f-jb32 (x86f-index (x86-form-named 'jb.rel32)))
           (f-jae32 (x86f-index (x86-form-named 'jae.rel32)))
           (f-jbe32 (x86f-index (x86-form-named 'jbe.rel32)))
           (f-nop (x86f-index (x86-form-named 'nop)))
           (f-ret (x86f-index (x86-form-named 'ret))))
      (labels ((em (form reg rm &optional (vvvv 0) (imm 0))
                 (setq pos (x86-emit buf pos form reg rm vvvv imm)))
               (em-mem (form reg base disp &optional (vvvv 0) (imm 0))
                 (setq pos (x86-emit-mem buf pos form reg base 16 1 disp vvvv imm)))
               (patch-jcc (jpos target)
                 (x86-put buf (+ jpos 2) 4 (wrap 32 (- target (+ jpos 6)))))
               ;; Division-free exact mod 65521 on 32-bit GPR G (clobbers r10, r11).
               (emit-mod65521 (g)
                 (dotimes (pass 2)
                   (declare (ignore pass))
                   (em f-mov32-rr 10 g)             ; r10d = x
                   (em f-shr32-i8 0 10 0 16)        ; r10d = hi = x >> 16
                   (em f-and32-i32 0 g 0 #xFFFF)    ; g = lo = x & 0xFFFF
                   (em f-mov32-rr 11 10)            ; r11d = hi
                   (em f-shl32-i8 0 11 0 4)         ; r11d = 16 * hi
                   (em f-sub32-rr 11 10)            ; r11d = 15 * hi
                   (em f-add32-rr g 11))            ; g = lo + 15 * hi
                 (em f-mov32-rr 10 g)
                 (em f-sub32-i32 0 10 0 65521)
                 (em f-cmovae32 g 10))
               ;; Horizontal sum of 4x u32 in XMM XREG -> 32-bit GPR DST (clobbers xmm13).
               (emit-hsum-xmm (xreg dst)
                 (em f-vpshufd-x 13 xreg 0 #xEE)
                 (if use-vex
                     (em f-vpadd-x xreg 13 xreg)
                     (em f-vpadd-x xreg 13))
                 (em f-vpshufd-x 13 xreg 0 #x55)
                 (if use-vex
                     (em f-vpadd-x xreg 13 xreg)
                     (em f-vpadd-x xreg 13))
                 (em f-vmovd-st xreg dst))
               ;; Reduce full-width vector VREG -> 32-bit GPR DST, then mod 65521 (clobbers xmm/ymm6, xmm13).
               (emit-reduce-vec (vreg dst)
                 (when use-zmm
                   (em f-vext256 vreg 6 0 1)        ; ymm6 = zmm[256..511]
                   (em f-vpadd-y vreg 6 vreg))      ; ymm[vreg] += ymm6
                 (when use-vex
                   (em f-vext128 vreg 6 0 1)        ; xmm6 = ymm[128..255]
                   (em f-vpadd-x vreg 6 vreg))      ; xmm[vreg] += xmm6
                 (emit-hsum-xmm vreg dst)
                 (emit-mod65521 dst))
               ;; Advance Adler-32 state by one vector in VDATA, accumulating weighted sum into VS2.
               ;; Uses scratch VTMP1 (for SAD) and VTMP2 (for MADDUBSW/MADDWD).
               (emit-vec-step (vdata vs2 vtmp1 vtmp2)
                 (if use-vex
                     (progn
                       ;; vs1_acc (2) += vs1 (0)
                       (em f-vpadd 2 0 2)
                       ;; vtmp1 = sad(vdata, zero=5); vs1 (0) += vtmp1
                       (em f-sad vtmp1 5 vdata)
                       (em f-vpadd 0 vtmp1 0)
                       (if (eq kind :dot-u8)
                           ;; vpdpbusd vs2, vdata (vvvv), wt64=4 (rm)
                           (em f-main vs2 4 vdata)
                           (progn
                             ;; vpmaddubsw vtmp2, vdata (vvvv), wt=4 (rm)
                             (em f-main vtmp2 4 vdata)
                             ;; vpmaddwd vtmp2, vtmp2 (vvvv), ones16=3 (rm)
                             (em f-maddwd vtmp2 3 vtmp2)
                             ;; vs2 += vtmp2
                             (em f-vpadd vs2 vtmp2 vs2))))
                     ;; Legacy SSE2/SSSE3 (2-operand destructive):
                     ;; vs1_acc (2) += vs1 (0)
                     (progn
                       (em f-vpadd 2 0)
                       ;; vtmp1 = vdata; psadbw vtmp1, zero=5; vs1 (0) += vtmp1
                       (em f-vld vtmp1 vdata)
                       (em f-sad vtmp1 5)
                       (em f-vpadd 0 vtmp1)
                       ;; pmaddubsw vdata, wt16=4 (vdata is u8 dest, xmm4 is s8 src)
                       (em f-main vdata 4)
                       ;; pmaddwd vdata, ones16=3
                       (em f-maddwd vdata 3)
                       ;; vs2 += vdata
                       (em f-vpadd vs2 vdata)))))
        ;; Prologue: zero-extend u32 blocks (esi -> rsi), early-out if 0
        (em f-mov32-rr 6 6)
        (em f-test64 6 6)
        (let ((jz-done pos))
          (em f-jz32 0 0 0 0)
          ;; Load initial s1 = [rcx + 0] -> eax, s2 = [rcx + 4] -> r8d
          (em-mem f-mov32-rr 0 1 0)
          (em-mem f-mov32-rr 8 1 4)
          ;; Load constants from rk (rdx): wt -> vec4, ones16 -> vec3 (if madd), zero -> vec5
          (em-mem f-vld 4 2 wt-disp)
          (when (eq kind :madd-u8)
            (em-mem f-vld 3 2 96))
          (if use-vex
              (em f-vzero 5 5 5)
              (em f-vzero 5 5))
          ;; Main outer NMAX chunk loop while blocks (rsi) >= lanes
          (em f-cmp64-i8 0 6 0 lanes)
          (let ((jb-tail pos))
            (em f-jb32 0 0 0 0)
            (let ((chunk-top pos))
              ;; r9 = min(rsi, chunk-max-blocks) rounded down to multiple of lanes
              (em f-mov64-rr 9 6)
              (em f-cmp64-i32 0 9 0 chunk-max-blocks)
              (let ((jbe-fit pos))
                (em f-jbe32 0 0 0 0)
                (em f-mov64-i32 0 9 0 chunk-max-blocks)
                (patch-jcc jbe-fit pos))
              (when (> lanes 1)
                ;; Clear low bits so r9 is a multiple of lanes (and still >= lanes)
                (em f-and64-i8 0 9 0 lanes-mask))
              ;; rsi -= r9; r9 >>= lanes-shift (now r9 = vector count in this chunk, >= 1)
              (em f-sub64-rr 6 9)
              (when (> lanes-shift 0)
                (em f-shr64-i8 0 9 0 lanes-shift))
              ;; Seed vs1 (0) = [s1, 0..], vs2_0 (1) = [s2, 0..], vs1_acc (2) = 0, extra vs2 accumulators = 0
              (em f-vmovd-ld 0 0)
              (em f-vmovd-ld 1 8)
              (if use-vex
                  (progn
                    (em f-vzero 2 2 2)
                    (when (>= unroll 2) (em f-vzero 12 12 12))
                    (when (= unroll 4)
                      (em f-vzero 3 3 3)
                      (em f-vzero 14 14 14)))
                  (progn
                    (em f-vzero 2 2)
                    (when (= unroll 2) (em f-vzero 12 12))))
              ;; Inner vector loop
              (cond
                ((= unroll 4)
                 ;; 4x unrolled 512-bit :dot-u8 (256B/iter, 4 independent accumulators: zmm1, zmm3, zmm12, zmm14)
                 (em f-cmp64-i8 0 9 0 4)
                 (let ((jb-rem pos))
                   (em f-jb32 0 0 0 0)
                   (let ((inner-4x pos))
                     (em-mem f-vld 6 7 0)
                     (em-mem f-vld 7 7 64)
                     (em-mem f-vld 8 7 128)
                     (em-mem f-vld 9 7 192)
                     (emit-vec-step 6 1 10 11)
                     (emit-vec-step 7 3 11 10)
                     (emit-vec-step 8 12 10 11)
                     (emit-vec-step 9 14 11 10)
                     (em f-add64-i32 0 7 0 256)
                     (em f-sub64-i8 0 9 0 4)
                     (dotimes (p pad) (declare (ignore p)) (em f-nop 0 0))
                     (em f-cmp64-i8 0 9 0 4)
                     (let ((jback pos))
                       (em f-jae32 0 0 0 0)
                       (patch-jcc jback inner-4x)))
                   (patch-jcc jb-rem pos))
                 ;; Trailing 0..3 ZMM vectors in this chunk
                 (em f-test64 9 9)
                 (let ((jz-rem pos))
                   (em f-jz32 0 0 0 0)
                   (let ((rem-top pos))
                     (em-mem f-vld 6 7 0)
                     (emit-vec-step 6 1 10 11)
                     (em f-add64-i8 0 7 0 64)
                     (em f-sub64-i8 0 9 0 1)
                     (let ((jrem pos))
                       (em f-jnz32 0 0 0 0)
                       (patch-jcc jrem rem-top)))
                   (patch-jcc jz-rem pos))
                 ;; Tree-combine 4 accumulators: zmm1 += zmm3, zmm12 += zmm14, zmm1 += zmm12
                 (em f-vpadd 1 3 1)
                 (em f-vpadd 12 14 12)
                 (em f-vpadd 1 12 1))
                ((= unroll 2)
                 (progn
                   (em f-cmp64-i8 0 9 0 2)
                   (let ((jb-odd pos))
                     (em f-jb32 0 0 0 0)
                     (let ((inner-2x pos))
                       (em-mem f-vld 6 7 0)
                       (em-mem f-vld 7 7 step-bytes)
                       (emit-vec-step 6 1 8 9)
                       (emit-vec-step 7 12 10 11)
                       (if (< (* 2 step-bytes) 128)
                           (em f-add64-i8 0 7 0 (* 2 step-bytes))
                           (em f-add64-i32 0 7 0 (* 2 step-bytes)))
                       (em f-sub64-i8 0 9 0 2)
                       (dotimes (p pad) (declare (ignore p)) (em f-nop 0 0))
                       (em f-cmp64-i8 0 9 0 2)
                       (let ((jback pos))
                         (em f-jae32 0 0 0 0)
                         (patch-jcc jback inner-2x)))
                     (patch-jcc jb-odd pos))
                   ;; Trailing single vector if r9 is odd (r9 == 1)
                   (em f-test64 9 9)
                   (let ((jz-even pos))
                     (em f-jz32 0 0 0 0)
                     (em-mem f-vld 6 7 0)
                     (emit-vec-step 6 1 8 9)
                     (em f-add64-i8 0 7 0 step-bytes)
                     (patch-jcc jz-even pos))
                   ;; Combine vs2a (1) += vs2b (12)
                   (if use-vex
                       (em f-vpadd 1 12 1)
                       (em f-vpadd 1 12))))
                ;; Unroll 1x inner loop
                (t
                 (let ((inner-1x pos))
                   (em-mem f-vld 6 7 0)
                   (emit-vec-step 6 1 8 9)
                   (em f-add64-i8 0 7 0 step-bytes)
                   (em f-sub64-i8 0 9 0 1)
                   (dotimes (p pad) (declare (ignore p)) (em f-nop 0 0))
                   (let ((jback pos))
                     (em f-jnz32 0 0 0 0)
                     (patch-jcc jback inner-1x)))))
              ;; Chunk reduction: vs2 += (vs1_acc << vec-shift), horizontal sum, mod 65521
              (if use-vex
                  (progn
                    (em f-vpsll 0 2 2 vec-shift)
                    (em f-vpadd 1 2 1))
                  (progn
                    (em f-vpsll 0 2 0 vec-shift)
                    (em f-vpadd 1 2)))
              (emit-reduce-vec 0 0)
              (emit-reduce-vec 1 8)
              ;; Continue outer chunk loop while blocks >= lanes
              (em f-cmp64-i8 0 6 0 lanes)
              (let ((jnext pos))
                (em f-jae32 0 0 0 0)
                (patch-jcc jnext chunk-top)))
            (patch-jcc jb-tail pos))
          ;; Remaining 1..(lanes-1) 16-byte blocks via VEX XMM tail (only possible when lanes >= 2)
          (when use-vex
            (em f-test64 6 6)
            (let ((jz-notail pos))
              (em f-jz32 0 0 0 0)
              (em-mem f-vld-x 4 2 80)          ; xmm4 = wt16
              (em-mem f-vld-x 3 2 96)          ; xmm3 = ones16
              (em f-vpxor-x 5 5 5)             ; xmm5 = 0
              (em f-vmovd-ld 0 0)              ; xmm0 = [s1, 0, 0, 0]
              (em f-vmovd-ld 1 8)              ; xmm1 = [s2, 0, 0, 0]
              (em f-vpxor-x 2 2 2)             ; xmm2 = vs1_acc = 0
              (let ((tail-top pos))
                (em-mem f-vld-x 6 7 0)
                (em f-vpadd-x 2 0 2)
                (em f-vpsad-x 8 5 6)
                (em f-vpadd-x 0 8 0)
                (em f-vmadd-x 9 4 6)
                (em f-vmaddwd-x 9 3 9)
                (em f-vpadd-x 1 9 1)
                (em f-add64-i8 0 7 0 16)
                (em f-sub64-i8 0 6 0 1)
                (let ((jtail pos))
                  (em f-jnz32 0 0 0 0)
                  (patch-jcc jtail tail-top)))
              (em f-vpsll-x 0 2 2 4)
              (em f-vpadd-x 1 2 1)
              (emit-hsum-xmm 0 0)
              (emit-mod65521 0)
              (emit-hsum-xmm 1 8)
              (emit-mod65521 8)
              (patch-jcc jz-notail pos)))
          ;; Store updated s1 -> [rcx + 0], s2 -> [rcx + 4]
          (em-mem f-mov32-st 0 1 0)
          (em-mem f-mov32-st 8 1 4)
          (when use-vex (em f-vzeroupper 0 0))
          (patch-jcc jz-done pos))
        (em f-ret 0 0))
      (values (x86-adler-copy-code buf pos) pos req (* lanes unroll) pad)))

  (defun x86-emit-adler32 (plan)
    "Emit a native x86-64 Adler-32 kernel for PLAN from core:adler-plan.
     Returns (values bytes len req-mask width pad) or NIL if PLAN chose software."
    (let* ((kernel (getf plan :kernel))
           (strat (and kernel (getf kernel :strategy)))
           (width (getf plan :width 1))
           (pad (getf plan :pad 0)))
      (when (consp strat)
        (let ((kind (getf strat :kind))
              (lanes (getf strat :lanes 1))
              (form (getf strat :form))
              (sad-form (getf strat :sad-form))
              (maddwd-form (getf strat :maddwd-form))
              (req (x86-adler-plan-req plan)))
          (when (and sad-form form (member kind '(:dot-u8 :madd-u8)) (member lanes '(1 2 4)))
            (x86-emit-adler32-kernel lanes kind width pad req sad-form form maddwd-form)))))))
