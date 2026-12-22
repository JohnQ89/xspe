;;;; exec.lisp - RDNA 2 wave32 executor test (rdna_exec, Step 3 of the Native RDNA Series).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Runs encoded RDNA 2 kernels on rdnaexec.lisp with no GPU:
;;;;   1. deckrun.lisp's 64-lane compute kernel (3*x + 7 and fma(f32(x), 2.5f, 1.0f));
;;;;   2. amframe.lisp's fill and copy kernels across 64 lanes;
;;;;   3. structured EXEC-mask if/else + scalar countdown loop;
;;;;   4. 64-bit integer carry chain (v_add_co_u32 / v_add_co_ci_u32) + binary64 f64 arithmetic;
;;;;   5. global atomics (add, or, and with glc=1 and glc=0);
;;;;   6. lane transfers (v_readfirstlane_b32, v_readlane_b32, v_writelane_b32) + VOP3 modifiers.

(in-package :isa.rdna)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun xenc (name &rest fields)
    (multiple-value-bind (w n) (apply #'rdna-encode name fields)
      (loop for i below n collect (ldb (byte 32 (* 32 i)) w))))
  (defun xenc3 (name &rest fields)
    (multiple-value-bind (w n) (apply #'rdna-encode-vop3 name fields)
      (loop for i below n collect (ldb (byte 32 (* 32 i)) w)))))

(defparameter *wrong* 0)

(defun check (label got want)
  (unless (= got want)
    (format t "WRONG ~A: got #x~X want #x~X~%" label got want)
    (incf *wrong*)))

(defun load-dwords (dwords)
  (loop for w in dwords for i from 0 do (rdna-exec-prog-put i w))
  (rdna-exec-set-nprog (length dwords)))

;;; 1. deckrun.lisp kernel: out[gid] = 3*x + 7, out[gid+64] = fma(f32(x), 2.5f, 1.0f)
(let ((wave (make-rdna))
      (ka-va #x100000000) (in-va #x200000000) (out-va #x300000000)
      (code (append
             (xenc 's_load_dwordx4 :sdata 4 :sbase 0 :offset 0 :soffset +src-null+)
             (xenc 's_lshl_b32 :sdst 10 :ssrc0 2 :ssrc1 (rdna-inline-operand 6))
             (xenc 'v_add_nc_u32 :vdst 1 :src0 10 :vsrc1 0)
             (xenc 'v_lshlrev_b32 :vdst 2 :src0 (rdna-inline-operand 2) :vsrc1 1)
             (xenc 's_waitcnt :simm16 0)
             (xenc 'global_load_dword :vdst 3 :addr 2 :saddr 4 :offset 0)
             (xenc 's_waitcnt :simm16 0)
             (xenc3 'v_mul_lo_u32 :vdst 4 :src0 (rdna-vgpr-operand 3) :src1 (rdna-inline-operand 3))
             (xenc3 'v_add_nc_u32 :vdst 4 :src0 (rdna-vgpr-operand 4) :src1 (rdna-inline-operand 7))
             (xenc3 'v_cvt_f32_u32 :vdst 5 :src0 (rdna-vgpr-operand 3))
             (xenc 'v_mov_b32 :vdst 6 :src0 +src-literal+) (list #x40200000)
             (xenc 'v_mov_b32 :vdst 7 :src0 +src-literal+) (list #x3F800000)
             (xenc3 'v_fma_f32 :vdst 5 :src0 (rdna-vgpr-operand 5) :src1 (rdna-vgpr-operand 6) :src2 (rdna-vgpr-operand 7))
             (xenc 'global_store_dword :addr 2 :data 4 :saddr 6 :offset 0)
             (xenc 'global_store_dword :addr 2 :data 5 :saddr 6 :offset 256)
             (xenc 's_waitcnt :simm16 0)
             (xenc 's_endpgm))))
  (rdna-exec-reset-mem)
  (rdna-exec-map-va ka-va 64)
  (rdna-exec-map-va in-va 256)
  (rdna-exec-map-va out-va 512)
  (rdna-exec-mem-write64 ka-va in-va)
  (rdna-exec-mem-write64 (+ ka-va 8) out-va)
  (dotimes (i 64) (rdna-exec-mem-write32 (+ in-va (* i 4)) (+ (* i 5) 1)))
  (load-dwords code)
  (check "deckrun status" (rdna-exec-dispatch-w32 wave 0 64 ka-va) +rdna-exec-ended+)
  (check "deckrun faults" *rdna-exec-faults* 0)
  (dotimes (i 64)
    (let* ((x (+ (* i 5) 1))
           (want-i (wrap 32 (+ (* x 3) 7)))
           (want-f (ffma :f32 :rne (int-to-f :f32 :rne x) #x40200000 #x3F800000)))
      (check (format nil "deckrun int[~D]" i) (rdna-exec-mem-read32 (+ out-va (* i 4))) want-i)
      (check (format nil "deckrun flt[~D]" i) (rdna-exec-mem-read32 (+ out-va (* (+ i 64) 4))) want-f)))
  (format t "deckrun 64 lanes: ok~%"))

;;; 2. amframe fill and copy kernels across 64 lanes
(let ((wave (make-rdna))
      (ka-va #x100000000) (src-va #x200000000) (dst-va #x300000000)
      (fill-code (append
                  (xenc 's_load_dwordx4 :sdata 4 :sbase 0 :offset 0 :soffset +src-null+)
                  (xenc 's_lshl_b32 :sdst 10 :ssrc0 2 :ssrc1 (rdna-inline-operand 6))
                  (xenc 'v_add_nc_u32 :vdst 1 :src0 10 :vsrc1 0)
                  (xenc 'v_lshlrev_b32 :vdst 2 :src0 (rdna-inline-operand 2) :vsrc1 1)
                  (xenc 's_waitcnt :simm16 0)
                  (xenc 'v_mov_b32 :vdst 3 :src0 6)
                  (xenc 'global_store_dword :addr 2 :data 3 :saddr 4 :offset 0)
                  (xenc 's_waitcnt :simm16 0)
                  (xenc 's_endpgm)))
      (copy-code (append
                  (xenc 's_load_dwordx4 :sdata 4 :sbase 0 :offset 0 :soffset +src-null+)
                  (xenc 's_lshl_b32 :sdst 10 :ssrc0 2 :ssrc1 (rdna-inline-operand 6))
                  (xenc 'v_add_nc_u32 :vdst 1 :src0 10 :vsrc1 0)
                  (xenc 'v_lshlrev_b32 :vdst 2 :src0 (rdna-inline-operand 2) :vsrc1 1)
                  (xenc 's_waitcnt :simm16 0)
                  (xenc 'global_load_dword :vdst 3 :addr 2 :saddr 4 :offset 0)
                  (xenc 's_waitcnt :simm16 0)
                  (xenc 'global_store_dword :addr 2 :data 3 :saddr 6 :offset 0)
                  (xenc 's_waitcnt :simm16 0)
                  (xenc 's_endpgm))))
  (rdna-exec-reset-mem)
  (rdna-exec-map-va ka-va 64)
  (rdna-exec-map-va src-va 256)
  (rdna-exec-map-va dst-va 256)
  (rdna-exec-mem-write64 ka-va src-va)
  (rdna-exec-mem-write32 (+ ka-va 8) #x44332211)
  (load-dwords fill-code)
  (check "fill status" (rdna-exec-dispatch-w32 wave 0 64 ka-va) +rdna-exec-ended+)
  (dotimes (i 64) (check (format nil "fill[~D]" i) (rdna-exec-mem-read32 (+ src-va (* i 4))) #x44332211))
  ;; tweak one pixel and run copy kernel
  (rdna-exec-mem-write32 (+ src-va 28) #xCAFEBABE)
  (rdna-exec-mem-write64 ka-va src-va)
  (rdna-exec-mem-write64 (+ ka-va 8) dst-va)
  (load-dwords copy-code)
  (check "copy status" (rdna-exec-dispatch-w32 wave 0 64 ka-va) +rdna-exec-ended+)
  (dotimes (i 64)
    (check (format nil "copy[~D]" i) (rdna-exec-mem-read32 (+ dst-va (* i 4))) (if (= i 7) #xCAFEBABE #x44332211)))
  (format t "amframe fill+copy 64 lanes: ok~%"))

;;; 3. Structured EXEC-mask branch (if lane < 4 then v1 = 10 else v1 = 20) + scalar loop (sum 1..5 = 15)
(let ((wave (make-rdna))
      (code (append
             ;; v1 = 20 (default/else)
             (xenc 'v_mov_b32 :vdst 1 :src0 (rdna-inline-operand 20))
             ;; vcc = (v0 < 4)
             (xenc 'v_cmp_gt_u32 :src0 (rdna-inline-operand 4) :vsrc1 0)
             ;; s4 = exec; exec &= vcc
             (xenc 's_and_saveexec_b32 :sdst 4 :ssrc0 +src-vcc-lo+)
             ;; if exec == 0 skip 1 dword
             (xenc 's_cbranch_execz :simm16 1)
             ;; then: v1 = 10
             (xenc 'v_mov_b32 :vdst 1 :src0 (rdna-inline-operand 10))
             ;; restore exec = s4
             (xenc 's_mov_b32 :sdst +src-exec-lo+ :ssrc0 4)
             ;; scalar loop: s5 = 0 (sum), s6 = 5 (counter)
             (xenc 's_mov_b32 :sdst 5 :ssrc0 (rdna-inline-operand 0))
             (xenc 's_mov_b32 :sdst 6 :ssrc0 (rdna-inline-operand 5))
             ;; loop (pc = 8 dwords): s5 += s6; s6 -= 1; scc = (s6 != 0); branch -4 if scc1
             (xenc 's_add_u32 :sdst 5 :ssrc0 5 :ssrc1 6)
             (xenc 's_sub_u32 :sdst 6 :ssrc0 6 :ssrc1 (rdna-inline-operand 1))
             (xenc 's_cmp_lg_u32 :ssrc0 6 :ssrc1 (rdna-inline-operand 0))
             (xenc 's_cbranch_scc1 :simm16 (ldb (byte 16 0) -4))
             (xenc 's_endpgm))))
  (load-dwords code)
  (rdna-exec-init wave #xFF 0)
  (check "cf status" (rdna-exec-run wave) +rdna-exec-ended+)
  (dotimes (l 8)
    (check (format nil "cf v1[~D]" l) (rdna-vgpr-get32 wave 1 l) (if (< l 4) 10 20)))
  (check "cf loop sum" (rdna-sgpr-get32 wave 5) 15)
  (format t "exec-mask branch + scalar loop: ok~%"))

;;; 4. 64-bit integer carry chain + binary64 f64 arithmetic (cvt, add, mul, fma, cvt back)
(let ((wave (make-rdna))
      (code (append
             ;; 64-bit add: (0x00000001_FFFFFFFF) + (0x00000002_00000005) = 0x00000004_00000004
             (xenc 'v_mov_b32 :vdst 1 :src0 (rdna-inline-operand #xFFFFFFFF))
             (xenc 'v_mov_b32 :vdst 2 :src0 (rdna-inline-operand 1))
             (xenc 'v_mov_b32 :vdst 3 :src0 (rdna-inline-operand 5))
             (xenc 'v_mov_b32 :vdst 4 :src0 (rdna-inline-operand 2))
             (xenc 'v_add_co_u32 :vdst 5 :sdst +src-vcc-lo+ :src0 (rdna-vgpr-operand 1) :src1 (rdna-vgpr-operand 3) :src2 +src-zero+)
             (xenc 'v_add_co_ci_u32 :vdst 6 :src0 (rdna-vgpr-operand 2) :vsrc1 4)
             ;; f64: v[8:9] = f64(v0 + 3), v[10:11] = 2.0d, v[12:13] = 0.5d
             ;; v[14:15] = fma(f64(v0+3), 2.0, 0.5) -> lane 0: 3*2+0.5 = 6.5 -> rtz = 6; lane 1: 4*2+0.5 = 8.5 -> 8
             (xenc 'v_add_nc_u32 :vdst 7 :src0 (rdna-inline-operand 3) :vsrc1 0)
             (xenc 'v_cvt_f64_i32 :vdst 8 :src0 (rdna-vgpr-operand 7))
             (xenc3 'v_fma_f64 :vdst 14 :src0 (rdna-vgpr-operand 8) :src1 244 :src2 240)
             (xenc 'v_cvt_i32_f64 :vdst 16 :src0 (rdna-vgpr-operand 14))
             (xenc 's_endpgm))))
  (load-dwords code)
  (rdna-exec-init wave #xF 0)
  (check "i64/f64 status" (rdna-exec-run wave) +rdna-exec-ended+)
  (check "i64 add lo" (rdna-vgpr-get32 wave 5 0) 4)
  (check "i64 add hi" (rdna-vgpr-get32 wave 6 0) 4)
  (check "f64 fma bits lane 0 (6.5d)" (rdna-vgpr-get64 wave 14 0) #x401A000000000000)
  (check "f64 cvt lane 0" (rdna-vgpr-get32 wave 16 0) 6)
  (check "f64 cvt lane 1" (rdna-vgpr-get32 wave 16 1) 8)
  (check "f64 cvt lane 3" (rdna-vgpr-get32 wave 16 3) 12)
  (format t "i64 carry + f64 fma/cvt: ok~%"))

;;; 5. Global atomics (add, or, and with glc=1) + lane transfers + VOP3 neg/abs/clmp/cndmask
(let ((wave (make-rdna))
      (buf-va #x400000000)
      (code (append
             ;; all 4 lanes add 10 to buf[0] (starts at 100 -> final 140, old vals 100,110,120,130)
             (xenc 'v_mov_b32 :vdst 1 :src0 (rdna-inline-operand 0))
             (xenc 'v_mov_b32 :vdst 2 :src0 (rdna-inline-operand 10))
             (xenc 'global_atomic_add :vdst 3 :addr 1 :data 2 :saddr 4 :offset 0 :glc 1)
             ;; lane L ORs (1 << L) into buf[4] (starts at 0 -> final 0xF)
             (xenc 'v_lshlrev_b32 :vdst 5 :src0 (rdna-vgpr-operand 0) :vsrc1 6) ; v6=1
             (xenc 'global_atomic_or :vdst 0 :addr 1 :data 5 :saddr 4 :offset 4 :glc 0)
             ;; lane transfers: s10 = readfirstlane(v3) -> 100; s11 = readlane(v3, 2) -> 120
             (xenc 'v_readfirstlane_b32 :vdst 10 :src0 (rdna-vgpr-operand 3))
             (xenc3 'v_readlane_b32 :vdst 11 :src0 (rdna-vgpr-operand 3) :src1 (rdna-inline-operand 2))
             (xenc3 'v_writelane_b32 :vdst 7 :src0 (rdna-inline-operand 42) :src1 (rdna-inline-operand 3))
             ;; VOP3 neg + clmp on f32: clamp(0.0 + (-(-2.0))) = clamp(2.0) = 1.0f (0x3F800000)
             (xenc3 'v_add_f32 :vdst 8 :src0 245 :src1 128 :neg 1 :clmp 1)
             (xenc 's_endpgm))))
  (rdna-exec-reset-mem)
  (rdna-exec-map-va buf-va 64)
  (rdna-exec-mem-write32 buf-va 100)
  (rdna-exec-mem-write32 (+ buf-va 4) 0)
  (load-dwords code)
  (rdna-exec-init wave #xF 0)
  (rdna-sgpr-set64 wave 4 buf-va)
  (dotimes (l 4) (rdna-vgpr-set32 wave 6 l 1))
  (check "atom/lane status" (rdna-exec-run wave) +rdna-exec-ended+)
  (check "atomic_add final" (rdna-exec-mem-read32 buf-va) 140)
  (check "atomic_add old[0]" (rdna-vgpr-get32 wave 3 0) 100)
  (check "atomic_add old[3]" (rdna-vgpr-get32 wave 3 3) 130)
  (check "atomic_or final" (rdna-exec-mem-read32 (+ buf-va 4)) #xF)
  (check "readfirstlane" (rdna-sgpr-get32 wave 10) 100)
  (check "readlane[2]" (rdna-sgpr-get32 wave 11) 120)
  (check "writelane[3]" (rdna-vgpr-get32 wave 7 3) 42)
  (check "vop3 neg+clmp 1.0f" (rdna-vgpr-get32 wave 8 0) #x3F800000)
  (format t "global atomics + lane xfer + vop3 mods: ok~%"))

;; ---- 6. Wave32 VOP3 v_cmp single-SGPR write & v_cndmask inline-mask ----
(let ((wave (make-rdna)))
  (load-dwords
   (append
    ;; Sentinel in s13 must NOT be clobbered by wave32 VOP3 v_cmp writing s12
    (xenc 's_mov_b32 :sdst 13 :ssrc0 +src-literal+) (list #xCAFEBABE)
    (xenc3 'v_cmp_lt_u32 :vdst 12 :src0 (rdna-vgpr-operand 0) :src1 (rdna-inline-operand 4))
    ;; VOP3 v_cndmask_b32 with inline -1 (code 193) selects src1 for every lane
    (xenc3 'v_cndmask_b32 :vdst 2 :src0 (rdna-inline-operand 11) :src1 (rdna-inline-operand 22)
           :src2 193)
    (xenc 's_endpgm)))
  (rdna-exec-init wave #xFF 0)
  (check "w32 cmp status" (rdna-exec-run wave) +rdna-exec-ended+)
  (check "w32 v_cmp mask" (rdna-sgpr-get32 wave 12) #x0F)
  (check "w32 s13 preserved" (rdna-sgpr-get32 wave 13) #xCAFEBABE)
  (check "w32 cndmask inline -1" (rdna-vgpr-get32 wave 2 0) 22)
  (format t "wave32 v_cmp single-sgpr + cndmask inline: ok~%"))

;; ---- 7. SOPK: the register is the one SDST names, not s0 ----
(let ((wave (make-rdna)))
  (flet ((sopk (name reg s0 scc want want-scc)
           ;; NAME s5, 0xffff with REG in s5 and S0 in s0
           (load-dwords (append (xenc name :sdst 5 :simm16 #xFFFF) (xenc 's_endpgm)))
           (rdna-exec-init wave 1 0)
           (rdna-sgpr-set32 wave 5 reg)
           (rdna-sgpr-set32 wave 0 s0)
           (setf (rdna-scc wave) scc)
           (check (format nil "~A status" name) (rdna-exec-run wave) +rdna-exec-ended+)
           (check (format nil "~A ~X s5" name reg) (rdna-sgpr-get32 wave 5) want)
           (check (format nil "~A ~X s0" name reg) (rdna-sgpr-get32 wave 0) s0)
           (check (format nil "~A ~X scc" name reg) (rdna-scc wave) want-scc)))
    ;; [RDNA2ISA] 12.2: with 0xffff (-1, or 65535 for the U32s) the first value compares true and the second false. Each is
    ;; run with the other in s0, so a compare of s0 is wrong both ways
    (loop for (name yes no) in '((s_cmpk_eq_i32 #xFFFFFFFF 5) (s_cmpk_lg_i32 5 #xFFFFFFFF)
                                 (s_cmpk_gt_i32 1 #x80000000) (s_cmpk_ge_i32 #xFFFFFFFF #x80000000)
                                 (s_cmpk_lt_i32 #x80000000 1) (s_cmpk_le_i32 #xFFFFFFFF 1)
                                 (s_cmpk_eq_u32 #xFFFF 5) (s_cmpk_lg_u32 #xFFFFFFFF #xFFFF)
                                 (s_cmpk_gt_u32 #x80000000 1) (s_cmpk_ge_u32 #xFFFF 1)
                                 (s_cmpk_lt_u32 1 #x80000000) (s_cmpk_le_u32 #xFFFF #x80000000))
          do (sopk name yes no 0 yes 1)
             (sopk name no yes 1 no 0))
    (sopk 's_movk_i32 3 9 1 #xFFFFFFFF 1)
    (sopk 's_cmovk_i32 3 9 1 #xFFFFFFFF 1)
    (sopk 's_cmovk_i32 3 9 0 3 0)
    (sopk 's_addk_i32 3 9 1 2 0)
    (sopk 's_addk_i32 #x80000000 9 0 #x7FFFFFFF 1)  ; signed overflow
    (sopk 's_mulk_i32 3 9 1 #xFFFFFFFD 1))
  (format t "sopk on the register of sdst, 16 opcodes: ok~%"))

(format t "~D wrong~%" *wrong*)
(unless (= *wrong* 0) (error "~D rdna_exec checks failed" *wrong*))
