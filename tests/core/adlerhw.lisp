;;;; adlerhw.lisp - verify declarative SIMD Adler-32 planner and x86-64 / A64 kernel emitters.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Checks:
;;;;  1. Arch-neutral semantic discovery (core:adler-tiles, core:adler-plan) on
;;;;     x86 (:znver4 512b ZMM, :skl 256b YMM, :core2 128b XMM) and A64 (:a78c UDOT, :a57 widening).
;;;;  2. x86-64 emitted kernels decoded end-to-end by isa.x86::x86-decode (512-bit ZMM,
;;;;     256-bit YMM, 128-bit XMM, and 512-bit VNNI dot-u8).
;;;;  3. A64 emitted kernels (ARMv8.2 UDOT on :a78c and baseline ARMv8.0 UADALP+UMLAL on :a57)
;;;;     executed directly on xspe's A64 interpreter (isa.a64::a64-run) bit-exact against
;;;;     lib:adler32-update-sw across 0..400 blocks (crossing NMAX chunk boundaries),
;;;;     all-0xFF overflow stress with max (65520, 65520) state, and incremental updates.
;;;;  4. Known RFC 1950 vectors in ctil --eval ("", "Wikipedia", "123456789").

(in-package :core)

(defun check-x86-adler-kernel (label code len req width pad)
  (let ((insn (isa.x86::make-x86-insn)) (pos 0) (count 0) (last-form -1)
        (padded (make-array (+ len 16) :element-type '(unsigned-byte 8) :initial-element 0)))
    (unless (and code (> len 0) (<= len 4096) (> req 0) (> width 0))
      (error "bad x86 emit on ~A: len=~D req=~D width=~D" label len req width))
    (dotimes (i len) (setf (aref padded i) (aref code i)))
    (loop while (< pos len) do
      (let ((f (isa.x86::x86-decode padded pos insn)))
        (when (< f 0)
          (error "x86-decode failed at ~D/~D on ~A (byte #x~2,'0X)"
                 pos len label (aref code pos)))
        (setq last-form f
              pos (+ pos (isa.x86::x86i-len insn))
              count (+ count 1))))
    (unless (= pos len)
      (error "x86-decode overran kernel ~D != ~D on ~A" pos len label))
    (unless (= last-form (isa.x86::x86-form-index 'isa.x86::ret))
      (error "x86 kernel ~A does not end with ret: form ~D" label last-form))
    (format t "~A: w=~D pad=~D req=~D bytes=~D insns=~D ok~%"
            label width pad req len count)))

;; 1. x86-64 plan selection and full x86-decode checks across :znver4 (512b VNNI), :skl (256b), :core2 (128b)
(dolist (spec '((:znver4 :dot-u8 4) (:skl :madd-u8 2) (:core2 :madd-u8 1)))
  (let* ((m (first spec))
         (want-kind (second spec))
         (want-lanes (third spec))
         (plan (adler-plan 'isa.x86::x86 m))
         (strat (getf (getf plan :kernel) :strategy)))
    (unless (and (consp strat)
                 (eq (getf strat :kind) want-kind)
                 (= (getf strat :lanes) want-lanes))
      (error "x86 ~S plan mismatch: got ~S want (~S ~D)" m strat want-kind want-lanes))
    (multiple-value-bind (c n r w pd) (isa.x86::x86-emit-adler32 plan)
      (check-x86-adler-kernel (format nil "x86 ~S ~A-~Db" m want-kind (* 128 want-lanes))
                              c n r w pd))))

;; Also verify explicit :prefer step-downs on :znver4 (512-bit BW, 256-bit YMM, and 128-bit XMM)
(dolist (pref '(:madd-512 :madd-256 :madd-128))
  (let ((plan (adler-plan 'isa.x86::x86 :znver4 :prefer pref)))
    (multiple-value-bind (c n r w pd) (isa.x86::x86-emit-adler32 plan)
      (check-x86-adler-kernel (format nil "x86 :znver4 prefer ~S" pref) c n r w pd))))

;; 2. Known RFC 1950 reference vectors in ctil --eval (SW fallback)
(let ((buf #x1000)
      (wiki "Wikipedia")
      (digits "123456789"))
  (unless (= (lib:adler32 buf 0) 1)
    (error "eval adler32(\"\") mismatch: #x~8,'0X" (lib:adler32 buf 0)))
  (dotimes (i (length wiki)) (mem-write 8 (+ buf i) (char-code (char wiki i))))
  (unless (= (lib:adler32 buf (length wiki)) #x11E60398)
    (error "eval adler32(\"Wikipedia\") mismatch: #x~8,'0X" (lib:adler32 buf (length wiki))))
  (dotimes (i (length digits)) (mem-write 8 (+ buf i) (char-code (char digits i))))
  (unless (= (lib:adler32 buf (length digits)) #x091E01DE)
    (error "eval adler32(\"123456789\") mismatch: #x~8,'0X" (lib:adler32 buf (length digits))))
  (format t "eval known RFC 1950 vectors: ok~%"))

;; 3. A64 emitter execution on xspe's own A64 interpreter (isa.a64::a64-run)
(defun a64-adler-wmem-put (addr arr n)
  (with-isa (isa.a64::a64)
    (dotimes (i n) (set-mem 8 (+ addr i) (aref arr i)))))

(defun a64-verify-adler (label code len blocks init-adler fill-ff)
  (let* ((code-addr #x10000) (ret-addr #x20000)
         (rk-addr #x30000) (iv-addr #x31000) (buf-addr #x40000)
         (nbytes (* blocks 16)) (sw-buf #x2000)
         (s1 (logand init-adler #xFFFF))
         (s2 (ash init-adler -16))
         (iv (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
         (cpu (isa.a64::make-a64)))
    (dotimes (i 4)
      (setf (aref iv i) (ldb (byte 8 (* 8 i)) s1)
            (aref iv (+ 4 i)) (ldb (byte 8 (* 8 i)) s2)))
    (dotimes (i nbytes)
      (let ((b (if fill-ff #xFF (logand (+ (* i 73) 19) #xFF))))
        (mem-write 8 (+ sw-buf i) b)
        (with-isa (isa.a64::a64) (set-mem 8 (+ buf-addr i) b))))
    (a64-adler-wmem-put code-addr code len)
    (a64-adler-wmem-put rk-addr lib:*adler32-hw-rk* 240)
    (a64-adler-wmem-put iv-addr iv 16)
    (setf (isa.a64::a64-pc cpu) code-addr
          (isa.a64::a64-exc cpu) 0
          (aref (isa.a64::a64-x cpu) 0) buf-addr
          (aref (isa.a64::a64-x cpu) 1) (logior blocks #xBEEF00000000)
          (aref (isa.a64::a64-x cpu) 2) rk-addr
          (aref (isa.a64::a64-x cpu) 3) iv-addr
          (aref (isa.a64::a64-x cpu) 30) ret-addr)
    (let ((steps (isa.a64::a64-run cpu ret-addr 200000)))
      (unless (and (= (isa.a64::a64-pc cpu) ret-addr) (= (isa.a64::a64-exc cpu) 0))
        (error "A64 ~A halted early: pc=#x~X exc=~D steps=~D"
               label (isa.a64::a64-pc cpu) (isa.a64::a64-exc cpu) steps)))
    (let* ((got-s1 (with-isa (isa.a64::a64)
                     (logior (mem 8 iv-addr) (ash (mem 8 (+ iv-addr 1)) 8)
                             (ash (mem 8 (+ iv-addr 2)) 16) (ash (mem 8 (+ iv-addr 3)) 24))))
           (got-s2 (with-isa (isa.a64::a64)
                     (logior (mem 8 (+ iv-addr 4)) (ash (mem 8 (+ iv-addr 5)) 8)
                             (ash (mem 8 (+ iv-addr 6)) 16) (ash (mem 8 (+ iv-addr 7)) 24))))
           (got (logior (ash got-s2 16) got-s1))
           (want (lib:adler32-update-sw init-adler sw-buf nbytes)))
      (unless (= got want)
        (error "A64 ~A (blocks=~D ff=~S init=#x~8,'0X) mismatch: got #x~8,'0X want #x~8,'0X"
               label blocks fill-ff init-adler got want)))))

;; A64 :a78c selects :dot-u8 (UDOT); :a57 selects :widening-u8 (baseline ARMv8.0 UADALP+UMLAL)
(dolist (spec '((:a78c :dot-u8 1) (:a57 :widening-u8 0)))
  (let* ((m (first spec))
         (want-kind (second spec))
         (want-req (third spec))
         (plan (adler-plan 'isa.a64::a64 m))
         (strat (getf (getf plan :kernel) :strategy)))
    (unless (and (consp strat) (eq (getf strat :kind) want-kind))
      (error "A64 ~S plan mismatch: got ~S want ~S" m strat want-kind))
    (multiple-value-bind (code len req w pd) (isa.a64::a64-emit-adler32 plan)
      (unless (and code (> len 0) (= req want-req))
        (error "A64 ~S emit failed: len=~D req=~D want-req=~D" m len req want-req))
      (let ((lbl (format nil "a64 ~S ~A" m want-kind)))
        (dolist (blk '(0 1 2 3 4 7 16 255 256 346 347 400))
          (a64-verify-adler lbl code len blk 1 nil))
        ;; Worst-case all-0xFF overflow stress with max initial (s1=65520, s2=65520) across chunk boundaries
        (dolist (blk '(1 2 255 256 346 347 400))
          (a64-verify-adler lbl code len blk (logior (ash 65520 16) 65520) t))
        ;; Incremental non-default state
        (a64-verify-adler lbl code len 19 #x12345678 nil)
        (format t "~A: w=~D pad=~D req=~D bytes=~D exec ok~%" lbl w pd req len)))))

(format t "ALL ADLERHW PLANNER & EMITTER CHECKS PASSED~%")
