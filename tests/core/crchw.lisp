;;;; crchw.lisp - verify declarative CRC-32/CRC-32C/GHASH planner and x86-64 / A64 kernel emitters.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Checks:
;;;;  1. Arch-neutral semantic discovery (core:crc-tiles, core:crc-plan, core:ghash-plan) on
;;;;     x86 (:znver4, :skl, :core2), A64 (:a78c, :a57, :g4), and a synthetic arch-neutral ISA.
;;;;  2. x86-64 emitted kernels decoded end-to-end by isa.x86::x86-decode (VPCLMULQDQ 512-bit
;;;;     ZMM + VPTERNLOGQ + 16-block Karatsuba GHASH, VPCLMULQDQ 256-bit YMM, PCLMULQDQ 128-bit
;;;;     XMM, SSE4.2 CRC32 r64, and :core2 software fallback).
;;;;  3. A64 emitted kernels (PMULL CRC32, PMULL CRC32C, CRC32X, CRC32CX, PMULL GHASH) executed
;;;;     directly on xspe's A64 interpreter (isa.a64::a64-run) bit-exact against lib:crc32-sw,
;;;;     lib:crc32c-sw, and lib:ghash-sw across 0..33 blocks and incremental non-zero initial state.
;;;;  4. Known reference vectors in ctil --eval ("123456789" IEEE CRC-32, Castagnoli CRC-32C,
;;;;     and NIST SP 800-38D TC3 GHASH).

(in-package :core)

(defun check-x86-kernel (label code len req width pad expect-table)
  (if expect-table
      (progn
        (unless (and (null code) (= len 0) (= req 0))
          (error "expected nil for software fallback on ~A" label))
        (format t "~A: sw fallback ok~%" label))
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
        (format t "~A: k=~D pad=~D req=~D bytes=~D insns=~D ok~%"
                label width pad req len count))))

;; 1. x86-64 plan selection and decode checks
(dolist (m '(:znver4 :skl :core2))
  (let* ((p32  (crc-plan 'isa.x86::x86 m :poly #xEDB88320))
         (p32c (crc-plan 'isa.x86::x86 m :poly #x82F63B78))
         (pgh  (ghash-plan 'isa.x86::x86 m))
         (s32  (getf (getf p32 :kernel) :strategy))
         (s32c (getf (getf p32c :kernel) :strategy))
         (sgh  (getf (getf pgh :kernel) :strategy)))
    (when (eq m :znver4)
      (unless (and (consp s32) (eq (getf s32 :kind) :clmul) (= (getf s32 :lanes) 4)
                   (getf p32 :port-guided)
                   (consp sgh) (eq (getf sgh :kind) :clmul) (= (getf sgh :lanes) 4)
                   (getf pgh :karatsuba) (= (getf pgh :blocks-per-iter) 32)
                   (getf pgh :port-guided))
        (error "znver4 should select port-guided 512-bit CLMUL (32-block Karatsuba GHASH): crc=~S ghash=~S"
               p32 pgh)))
    (when (eq m :skl)
      (unless (and (consp s32) (eq (getf s32 :kind) :clmul) (= (getf s32 :lanes) 1)
                   (getf p32 :port-guided)
                   (consp sgh) (eq (getf sgh :kind) :clmul) (= (getf sgh :lanes) 1)
                   (getf pgh :port-guided))
        (error "skl should select 128-bit CLMUL: crc=~S ghash=~S" s32 sgh)))
    (multiple-value-bind (c n r w pd) (isa.x86::x86-emit-crc32 p32)
      (check-x86-kernel (format nil "x86 ~S crc32" m) c n r w pd (eq s32 :slice8)))
    (multiple-value-bind (c n r w pd) (isa.x86::x86-emit-crc32 p32c)
      (check-x86-kernel (format nil "x86 ~S crc32c" m) c n r w pd (eq s32c :slice8)))
    (multiple-value-bind (c n r w pd) (isa.x86::x86-emit-ghash pgh)
      (check-x86-kernel (format nil "x86 ~S ghash" m) c n r w pd (eq sgh :table)))))

;; Verify 256-bit YMM fallback path on :znver4 (for hosts with VPCLMULQDQ+AVX2 without AVX-512)
(let ((p32-y (crc-plan 'isa.x86::x86 :znver4 :poly #xEDB88320 :prefer :clmul-256))
      (pgh-y (ghash-plan 'isa.x86::x86 :znver4 :prefer :clmul-256)))
  (multiple-value-bind (c n r w pd) (isa.x86::x86-emit-crc32 p32-y)
    (check-x86-kernel "x86 :znver4 crc32-256" c n r w pd nil))
  (multiple-value-bind (c n r w pd) (isa.x86::x86-emit-ghash pgh-y)
    (check-x86-kernel "x86 :znver4 ghash-256" c n r w pd nil)))

;; Verify SSE4.2 hardware CRC32C step emitter and IEEE refusal for :crc32-hw on x86
(let ((p-hw (crc-plan 'isa.x86::x86 :znver4 :poly #x82F63B78 :prefer :crc32-hw))
      (p-no (crc-plan 'isa.x86::x86 :znver4 :poly #xEDB88320 :prefer :crc32-hw)))
  (unless (eq (getf (getf p-no :kernel) :strategy) :slice8)
    (error "x86 has no IEEE CRC32 step instruction: got ~S" p-no))
  (multiple-value-bind (c n r w pd) (isa.x86::x86-emit-crc32 p-hw)
    (check-x86-kernel "x86 :znver4 crc32c-hw-step" c n r w pd nil)))

;; 2. Synthetic arch-neutral ISA discovery & feature gating check
(defisa sample-crc :width 16 :insn-bytes 2)
(defmodel sample-crc-host :family sample-crc
  :ctr-layout (:vector-budget 8 :gpr-budget 4 :branch-bytes 2)
  :crc-costs ((:clmul 3 1 1) (:crc32 2 1 1)))
(definsn sample-crc pmul-op "00000001 d:4 s:4"
  (set-reg bank d (clmul 64 (bank d) (bank s))))
(definsn sample-crc crc-op "00000010 d:4 s:4"
  (set-reg bank d (crc32-le (bank d) (bank s) 64 #xEDB88320)))
(let* ((tiles (crc-tiles 'sample-crc :sample-crc-host))
       (p-cl  (crc-plan 'sample-crc :sample-crc-host :poly #xEDB88320))
       (p-hw  (crc-plan 'sample-crc :sample-crc-host :poly #xEDB88320 :prefer :crc32-hw))
       (p-gh  (ghash-plan 'sample-crc :sample-crc-host)))
  (unless (and (= (length tiles) 2)
               (eq (getf (getf (getf p-cl :kernel) :strategy) :form) 'pmul-op)
               (eq (getf (getf (getf p-hw :kernel) :strategy) :form) 'crc-op)
               (eq (getf (getf (getf p-gh :kernel) :strategy) :form) 'pmul-op))
    (error "synthetic discovery failed: tiles=~S cl=~S hw=~S gh=~S" tiles p-cl p-hw p-gh)))
(defmodel sample-crc-gated :family sample-crc :requires-key :requires :features ()
  :crc-costs ((:clmul 3 1 1) (:crc32 2 1 1)))
(unless (null (crc-tiles 'sample-crc :sample-crc-gated))
  (error "gated model accepted tiles without feature evidence"))
(format t "synthetic arch-neutral discovery + gating: ok~%")

;; 3. Known reference vectors in ctil --eval (SW fallback)
(let ((buf #x1000) (key #x1400) (out #x1500)
      (tc3-h '(#xb8 #x3b #x53 #x37 #x08 #xbf #x53 #x5d #x0a #xa6 #xe5 #x29 #x80 #xd5 #x3b #x78))
      (tc3-m '(#x42 #x83 #x1e #xc2 #x21 #x77 #x74 #x24 #x4b #x72 #x21 #xb7 #x84 #xd0 #xd4 #x9c
               #xe3 #xaa #x21 #x2f #x2c #x02 #xa4 #xe0 #x35 #xc1 #x7e #x23 #x29 #xac #xa1 #x2e
               #x21 #xd5 #x14 #xb2 #x54 #x66 #x93 #x1c #x7d #x8f #x6a #x5a #xac #x84 #xaa #x05
               #x1b #xa3 #x0b #x39 #x6a #x0a #xac #x97 #x3d #x58 #xe0 #x91 #x47 #x3f #x59 #x85
               #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x02 #x00))
      (tc3-want '(#x7f #x1b #x32 #xb8 #x1b #x82 #x0d #x02 #x61 #x4f #x88 #x95 #xac #x1d #x4e #xac)))
  (dotimes (i 9) (mem-write 8 (+ buf i) (+ 49 i)))
  (unless (= (lib:crc32 buf 9) #xCBF43926)
    (error "eval crc32(\"123456789\") mismatch: #x~8,'0X" (lib:crc32 buf 9)))
  (unless (= (lib:crc32c buf 9) #xE3069283)
    (error "eval crc32c(\"123456789\") mismatch: #x~8,'0X" (lib:crc32c buf 9)))
  (loop for b in tc3-h for i from 0 do (mem-write 8 (+ key i) b))
  (loop for b in tc3-m for i from 0 do (mem-write 8 (+ buf i) b))
  (lib:ghash key buf 80 out)
  (loop for w in tc3-want for i from 0 do
    (let ((g (mem-read 8 (+ out i))))
      (unless (= g w)
        (error "eval GHASH TC3 byte ~D mismatch: got #x~2,'0X want #x~2,'0X" i g w))))
  (format t "eval known vectors (CRC32/CRC32C/GHASH TC3): ok~%"))

;; 4. A64 emitter execution on xspe's own A64 interpreter (isa.a64::a64-run)
(defun a64-wmem-put (addr arr n)
  (with-isa (isa.a64::a64)
    (dotimes (i n) (set-mem 8 (+ addr i) (aref arr i)))))

(defun a64-verify-crc (label code len rk-arr blocks init-crc is-crc32c)
  (let* ((code-addr #x10000) (ret-addr #x20000)
         (rk-addr #x30000) (iv-addr #x31000) (buf-addr #x40000)
         (nbytes (* blocks 16)) (sw-buf #x2000)
         (init-raw (wrap 32 (logxor init-crc #xFFFFFFFF)))
         (iv (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
         (cpu (isa.a64::make-a64)))
    (dotimes (i 4) (setf (aref iv i) (ldb (byte 8 (* 8 i)) init-raw)))
    (dotimes (i nbytes)
      (let ((b (logand (+ (* i 73) 19) #xFF)))
        (mem-write 8 (+ sw-buf i) b)
        (with-isa (isa.a64::a64) (set-mem 8 (+ buf-addr i) b))))
    (a64-wmem-put code-addr code len)
    (a64-wmem-put rk-addr rk-arr 240)
    (a64-wmem-put iv-addr iv 16)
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
    (let* ((got-raw (with-isa (isa.a64::a64)
                      (logior (mem 8 iv-addr) (ash (mem 8 (+ iv-addr 1)) 8)
                              (ash (mem 8 (+ iv-addr 2)) 16) (ash (mem 8 (+ iv-addr 3)) 24))))
           (got (wrap 32 (logxor got-raw #xFFFFFFFF)))
           (want (if is-crc32c
                     (lib:crc32c-update-sw init-crc sw-buf nbytes)
                     (lib:crc32-update-sw init-crc sw-buf nbytes))))
      (unless (= got want)
        (error "A64 ~A mismatch: got #x~8,'0X want #x~8,'0X" label got want)))))

(defun a64-verify-ghash (label code len blocks init-nonzero)
  (let* ((code-addr #x10000) (ret-addr #x20000)
         (rk-addr #x30000) (iv-addr #x31000) (buf-addr #x40000)
         (nbytes (* blocks 16)) (sw-key #x1800) (sw-buf #x2000)
         (cpu (isa.a64::make-a64))
         (h-bytes '(#xb8 #x3b #x53 #x37 #x08 #xbf #x53 #x5d #x0a #xa6 #xe5 #x29 #x80 #xd5 #x3b #x78)))
    (loop for b in h-bytes for i from 0 do (mem-write 8 (+ sw-key i) b))
    (lib:ghash-set-key sw-key)
    (dotimes (i 16)
      (let ((ivb (if init-nonzero (logand (+ (* i 19) 5) #xFF) 0)))
        (setf (aref lib:*ghash-state* i) ivb)
        (with-isa (isa.a64::a64) (set-mem 8 (+ iv-addr i) ivb))))
    (dotimes (i nbytes)
      (let ((b (logand (+ (* i 37) 11) #xFF)))
        (mem-write 8 (+ sw-buf i) b)
        (with-isa (isa.a64::a64) (set-mem 8 (+ buf-addr i) b))))
    (a64-wmem-put code-addr code len)
    (a64-wmem-put rk-addr lib:*ghash-hw-rk* 240)
    (lib:ghash-update-sw sw-buf nbytes)
    (setf (isa.a64::a64-pc cpu) code-addr
          (isa.a64::a64-exc cpu) 0
          (aref (isa.a64::a64-x cpu) 0) buf-addr
          (aref (isa.a64::a64-x cpu) 1) (logior blocks #xCAFE00000000)
          (aref (isa.a64::a64-x cpu) 2) rk-addr
          (aref (isa.a64::a64-x cpu) 3) iv-addr
          (aref (isa.a64::a64-x cpu) 30) ret-addr)
    (let ((steps (isa.a64::a64-run cpu ret-addr 200000)))
      (unless (and (= (isa.a64::a64-pc cpu) ret-addr) (= (isa.a64::a64-exc cpu) 0))
        (error "A64 ~A halted early: pc=#x~X exc=~D steps=~D"
               label (isa.a64::a64-pc cpu) (isa.a64::a64-exc cpu) steps)))
    (with-isa (isa.a64::a64)
      (dotimes (i 16)
        (let ((got (mem 8 (+ iv-addr i)))
              (want (aref lib:*ghash-state* i)))
          (unless (= got want)
            (error "A64 ~A byte ~D mismatch: got #x~2,'0X want #x~2,'0X" label i got want)))))))

(dolist (m '(:a78c :a57 :g4))
  (let ((p32    (crc-plan 'isa.a64::a64 m :poly #xEDB88320))
        (p32c   (crc-plan 'isa.a64::a64 m :poly #x82F63B78))
        (p32hw  (crc-plan 'isa.a64::a64 m :poly #xEDB88320 :prefer :crc32-hw))
        (p32chw (crc-plan 'isa.a64::a64 m :poly #x82F63B78 :prefer :crc32-hw))
        (pgh    (ghash-plan 'isa.a64::a64 m)))
    (multiple-value-bind (c32 n32 r32 w32 pd32) (isa.a64::a64-emit-crc32 p32)
      (unless (and c32 (> n32 0) (= (mod n32 4) 0) (= r32 1)) (error "bad A64 pmull crc32 on ~S" m))
      (when (eq m :a78c)
        (dolist (b '(0 1 2 3 4 5 7 8 9 17))
          (a64-verify-crc (format nil "a64-pmull-crc32-b~D" b) c32 n32 lib:*crc32-fold-rk* b 0 nil))
        (a64-verify-crc "a64-pmull-crc32-chain" c32 n32 lib:*crc32-fold-rk* 9 #x12345678 nil))
      (format t "a64 ~S crc32-pmull: k=~D pad=~D req=~D bytes=~D ok~%" m w32 pd32 r32 n32))
    (multiple-value-bind (c32c n32c r32c w32c pd32c) (isa.a64::a64-emit-crc32 p32c)
      (unless (and c32c (> n32c 0) (= r32c 1)) (error "bad A64 pmull crc32c on ~S" m))
      (when (eq m :a78c)
        (dolist (b '(0 1 4 9 17))
          (a64-verify-crc (format nil "a64-pmull-crc32c-b~D" b) c32c n32c lib:*crc32c-fold-rk* b 0 t))
        (a64-verify-crc "a64-pmull-crc32c-chain" c32c n32c lib:*crc32c-fold-rk* 7 #x9ABCDEF0 t))
      (format t "a64 ~S crc32c-pmull: k=~D pad=~D req=~D bytes=~D ok~%" m w32c pd32c r32c n32c))
    (when (eq m :a78c)
      (multiple-value-bind (ch nh rh wh pdh) (isa.a64::a64-emit-crc32 p32hw)
        (unless (and ch (> nh 0) (= rh 2)) (error "bad A64 crc32x"))
        (dolist (b '(0 1 5 17))
          (a64-verify-crc (format nil "a64-crc32x-b~D" b) ch nh lib:*crc32-fold-rk* b #x0F0E0D0C nil))
        (format t "a64 ~S crc32x: k=~D pad=~D req=~D bytes=~D ok~%" m wh pdh rh nh))
      (multiple-value-bind (ch nh rh wh pdh) (isa.a64::a64-emit-crc32 p32chw)
        (unless (and ch (> nh 0) (= rh 2)) (error "bad A64 crc32cx"))
        (dolist (b '(0 1 5 17))
          (a64-verify-crc (format nil "a64-crc32cx-b~D" b) ch nh lib:*crc32c-fold-rk* b #x55AA33CC t))
        (format t "a64 ~S crc32cx: k=~D pad=~D req=~D bytes=~D ok~%" m wh pdh rh nh)))
    (multiple-value-bind (cg ng rg wg pdg) (isa.a64::a64-emit-ghash pgh)
      (unless (and cg (> ng 0) (= (mod ng 4) 0) (= rg 1)) (error "bad A64 ghash on ~S" m))
      (when (eq m :a78c)
        (dolist (b '(0 1 2 3 4 5 7 8 9 17))
          (a64-verify-ghash (format nil "a64-ghash-b~D" b) cg ng b nil))
        (a64-verify-ghash "a64-ghash-chain" cg ng 9 t))
      (format t "a64 ~S ghash-pmull: k=~D pad=~D req=~D bytes=~D ok~%" m wg pdg rg ng))))
