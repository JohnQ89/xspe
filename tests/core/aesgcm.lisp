;;;; aesgcm.lisp - verify declarative stitched AES-GCM planner and x86-64 / A64 kernel emitters.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Checks:
;;;;  1. Arch-neutral semantic discovery (core:aes-gcm-plan) on x86 (:znver4, :skl, :core2),
;;;;     A64 (:a78c, :a57, :g4), and a synthetic arch-neutral ISA with feature gating.
;;;;  2. x86-64 emitted kernels decoded end-to-end by isa.x86::x86-decode (512-bit ZMM VAES +
;;;;     VPCLMULQDQ Karatsuba AES-128/256 enc/dec, 128-bit XMM AES-NI + PCLMULQDQ enc/dec,
;;;;     and :core2 software fallback).
;;;;  3. A64 emitted kernels (AESE + AESMC + PMULL/PMULL2 AES-128/256 enc/dec) executed directly
;;;;     on xspe's own A64 interpreter (isa.a64::a64-run) bit-exact against software AES-GCM
;;;;     across 0, 1, 3, 4, 5, 8, 9, 17 blocks and inc_32 wraparound across 0xFFFFFFFF -> 0.
;;;;  4. NIST SP 800-38D official AES-128-GCM and AES-256-GCM test vectors (TC1..TC5, TC14..TC16)
;;;;     in ctil --eval (SW fallback).

(in-package :core)

(defun gcm-hex-bytes (hex)
  (let* ((n (floor (length hex) 2))
         (v (make-array n :element-type '(unsigned-byte 8) :initial-element 0)))
    (dotimes (i n v)
      (setf (aref v i) (parse-integer hex :start (* 2 i) :end (+ (* 2 i) 2) :radix 16)))))

(defun check-x86-gcm-kernel (label code len req width pad expect-table)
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

;; 1. x86-64 plan selection & decode checks
(dolist (m '(:znver4 :skl :core2))
  (dolist (nr '(10 14))
    (let* ((plan (aes-gcm-plan 'isa.x86::x86 m :rounds nr))
           (strat (getf (getf plan :kernel) :strategy)))
      (when (eq m :znver4)
        (unless (and (consp strat) (eq (getf strat :kind) :stitched)
                     (= (getf strat :blocks-per-vec) 4)
                     (= (getf plan :blocks-per-iter) 32)
                     (getf plan :port-guided))
          (error "znver4 should select port-guided 512-bit 32-block stitched AES-GCM: ~S" plan)))
      (when (eq m :skl)
        (unless (and (consp strat) (eq (getf strat :kind) :stitched)
                     (= (getf strat :blocks-per-vec) 1)
                     (getf plan :port-guided))
          (error "skl should select 128-bit stitched AES-GCM: ~S" plan)))
      (dolist (enc '(t nil))
        (multiple-value-bind (c n r w pd) (isa.x86::x86-emit-aes-gcm plan :encrypt enc)
          (check-x86-gcm-kernel
           (format nil "x86 ~S aes-~D ~A" m (if (= nr 10) 128 256) (if enc "enc" "dec"))
           c n r w pd (eq strat :table)))))))

;; 2. Synthetic arch-neutral ISA discovery & feature gating check
(defisa sample-gcm :width 16 :insn-bytes 2)
(defmodel sample-gcm-host :family sample-gcm
  :ctr-layout (:vector-budget 8 :gpr-budget 4 :branch-bytes 2)
  :aes-costs ((:round 4 1 1) (:last 4 1 1))
  :crc-costs ((:clmul 3 1 1)))
(definsn sample-gcm aes-rnd "00000001 d:4 s:4"
  (set-reg bank d (logxor (aes-mix-columns (aes-sub-bytes (aes-shift-rows (bank d)))) (bank s))))
(definsn sample-gcm aes-fin "00000010 d:4 s:4"
  (set-reg bank d (logxor (aes-sub-bytes (aes-shift-rows (bank d))) (bank s))))
(definsn sample-gcm pmul-op "00000011 d:4 s:4"
  (set-reg bank d (clmul 64 (bank d) (bank s))))
(let* ((plan (aes-gcm-plan 'sample-gcm :sample-gcm-host :rounds 10))
       (strat (getf (getf plan :kernel) :strategy)))
  (unless (and (consp strat) (eq (getf strat :kind) :stitched)
               (equal (getf strat :round) '(aes-rnd))
               (equal (getf strat :last) '(aes-fin))
               (eq (getf strat :clmul) 'pmul-op))
    (error "synthetic stitched discovery failed: ~S" plan)))
(defmodel sample-gcm-gated :family sample-gcm :requires-key :requires :features ()
  :aes-costs ((:round 4 1 1) (:last 4 1 1))
  :crc-costs ((:clmul 3 1 1)))
(unless (eq (getf (getf (aes-gcm-plan 'sample-gcm :sample-gcm-gated :rounds 10) :kernel) :strategy) :table)
  (error "gated model accepted stitched kernel without feature evidence"))
(format t "synthetic arch-neutral stitched discovery + gating: ok~%")

;; 3. Official NIST SP 800-38D AES-128-GCM and AES-256-GCM test vectors in ctil --eval
(defun check-eval-vector (label key-hex iv-hex aad-hex pt-hex ct-hex tag-hex)
  (let* ((key (gcm-hex-bytes key-hex))
         (iv  (gcm-hex-bytes iv-hex))
         (aad (gcm-hex-bytes aad-hex))
         (pt  (gcm-hex-bytes pt-hex))
         (wct (gcm-hex-bytes ct-hex))
         (wtg (gcm-hex-bytes tag-hex))
         (k-ea #x1000) (iv-ea #x1100) (aad-ea #x1200) (buf-ea #x1400) (tag-ea #x1800))
    (dotimes (i (length key)) (mem-write 8 (+ k-ea i) (aref key i)))
    (dotimes (i (length iv))  (mem-write 8 (+ iv-ea i) (aref iv i)))
    (dotimes (i (length aad)) (mem-write 8 (+ aad-ea i) (aref aad i)))
    (dotimes (i (length pt))  (mem-write 8 (+ buf-ea i) (aref pt i)))
    (lib:aes-set-key k-ea (* 8 (length key)))
    (lib:aes-gcm-encrypt iv-ea (length iv) aad-ea (length aad) buf-ea (length pt) tag-ea)
    (dotimes (i (length wct))
      (unless (= (mem-read 8 (+ buf-ea i)) (aref wct i))
        (error "~A encrypt CT byte ~D mismatch" label i)))
    (dotimes (i 16)
      (unless (= (mem-read 8 (+ tag-ea i)) (aref wtg i))
        (error "~A encrypt TAG byte ~D mismatch" label i)))
    (unless (= (lib:aes-gcm-decrypt iv-ea (length iv) aad-ea (length aad) buf-ea (length pt) tag-ea) 1)
      (error "~A decrypt tag check failed" label))
    (dotimes (i (length pt))
      (unless (= (mem-read 8 (+ buf-ea i)) (aref pt i))
        (error "~A decrypt PT byte ~D mismatch" label i)))))

(check-eval-vector "TC1"  "00000000000000000000000000000000" "000000000000000000000000" "" "" ""
                   "58e2fccefa7e3061367f1d57a4e7455a")
(check-eval-vector "TC2"  "00000000000000000000000000000000" "000000000000000000000000" ""
                   "00000000000000000000000000000000" "0388dace60b6a392f328c2b971b2fe78"
                   "ab6e47d42cec13bdf53a67b21257bddf")
(check-eval-vector "TC3"  "feffe9928665731c6d6a8f9467308308" "cafebabefacedbaddecaf888" ""
                   "d9313225f88406e5a55909c5aff5269a86a7a9531534f7da2e4c303d8a318a721c3c0c95956809532fcf0e2449a6b525b16aedf5aa0de657ba637b391aafd255"
                   "42831ec2217774244b7221b784d0d49ce3aa212f2c02a4e035c17e2329aca12e21d514b25466931c7d8f6a5aac84aa051ba30b396a0aac973d58e091473f5985"
                   "4d5c2af327cd64a62cf35abd2ba6fab4")
(check-eval-vector "TC4"  "feffe9928665731c6d6a8f9467308308" "cafebabefacedbaddecaf888"
                   "feedfacedeadbeeffeedfacedeadbeefabaddad2"
                   "d9313225f88406e5a55909c5aff5269a86a7a9531534f7da2e4c303d8a318a721c3c0c95956809532fcf0e2449a6b525b16aedf5aa0de657ba637b39"
                   "42831ec2217774244b7221b784d0d49ce3aa212f2c02a4e035c17e2329aca12e21d514b25466931c7d8f6a5aac84aa051ba30b396a0aac973d58e091"
                   "5bc94fbc3221a5db94fae95ae7121a47")
(check-eval-vector "TC5"  "feffe9928665731c6d6a8f9467308308" "cafebabefacedbad"
                   "feedfacedeadbeeffeedfacedeadbeefabaddad2"
                   "d9313225f88406e5a55909c5aff5269a86a7a9531534f7da2e4c303d8a318a721c3c0c95956809532fcf0e2449a6b525b16aedf5aa0de657ba637b39"
                   "61353b4c2806934a777ff51fa22a4755699b2a714fcdc6f83766e5f97b6c742373806900e49f24b22b097544d4896b424989b5e1ebac0f07c23f4598"
                   "3612d2e79e3b0785561be14aaca2fccb")
(check-eval-vector "TC14" "0000000000000000000000000000000000000000000000000000000000000000" "000000000000000000000000" ""
                   "00000000000000000000000000000000" "cea7403d4d606b6e074ec5d3baf39d18"
                   "d0d1c8a799996bf0265b98b5d48ab919")
(check-eval-vector "TC15" "feffe9928665731c6d6a8f9467308308feffe9928665731c6d6a8f9467308308" "cafebabefacedbaddecaf888" ""
                   "d9313225f88406e5a55909c5aff5269a86a7a9531534f7da2e4c303d8a318a721c3c0c95956809532fcf0e2449a6b525b16aedf5aa0de657ba637b391aafd255"
                   "522dc1f099567d07f47f37a32a84427d643a8cdcbfe5c0c97598a2bd2555d1aa8cb08e48590dbb3da7b08b1056828838c5f61e6393ba7a0abcc9f662898015ad"
                   "b094dac5d93471bdec1a502270e3cc6c")
(check-eval-vector "TC16" "feffe9928665731c6d6a8f9467308308feffe9928665731c6d6a8f9467308308" "cafebabefacedbaddecaf888"
                   "feedfacedeadbeeffeedfacedeadbeefabaddad2"
                   "d9313225f88406e5a55909c5aff5269a86a7a9531534f7da2e4c303d8a318a721c3c0c95956809532fcf0e2449a6b525b16aedf5aa0de657ba637b39"
                   "522dc1f099567d07f47f37a32a84427d643a8cdcbfe5c0c97598a2bd2555d1aa8cb08e48590dbb3da7b08b1056828838c5f61e6393ba7a0abcc9f662"
                   "76fc6ece0f4e1768cddf8853bb2d551b")
(format t "eval NIST SP 800-38D vectors (TC1..TC5, TC14..TC16): ok~%")

;; 4. A64 emitter execution on xspe's own A64 interpreter (isa.a64::a64-run)
(defun a64-gcm-wmem-put (addr arr n)
  (with-isa (isa.a64::a64)
    (dotimes (i n) (set-mem 8 (+ addr i) (aref arr i)))))

(defun a64-verify-gcm-kernel (label code len nr blocks iv-ctr encrypt-p)
  (let* ((code-addr #x10000) (ret-addr #x20000)
         (rk-addr #x30000) (iv-addr #x31000) (buf-addr #x40000)
         (nbytes (* blocks 16))
         (key-ea #x2000) (sw-buf #x2100) (sw-h #x2040) (sw-y #x2080)
         (key-bytes (if (= nr 10) 16 32))
         (pt (make-array nbytes :element-type '(unsigned-byte 8) :initial-element 0))
         (ct (make-array nbytes :element-type '(unsigned-byte 8) :initial-element 0))
         (want-y (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
         (cpu (isa.a64::make-a64)))
    ;; Setup key & compute reference ciphertext and GHASH(H, CT) via SW
    (dotimes (i key-bytes) (mem-write 8 (+ key-ea i) (logand (+ (* i 19) 5) #xFF)))
    (lib:aes-set-key key-ea (* 8 key-bytes))
    (lib::gcm-ensure-subkey)
    (dotimes (i 16) (mem-write 8 (+ sw-h i) (aref lib::*ghash-h* i)))
    (dotimes (i nbytes) (setf (aref pt i) (logand (+ (* i 73) 19) #xFF)))
    ;; Encrypt pt -> ct using exact inc_32 from iv-ctr
    (let ((ctr (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
          (ks  (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0)))
      (dotimes (i 16) (setf (aref ctr i) (aref iv-ctr i)))
      (dotimes (b blocks)
        (lib::gcm-aes-encrypt-buf ks ctr)
        (lib::gcm-inc32-add ctr ctr 1)
        (dotimes (i 16)
          (let ((c (logxor (aref pt (+ (* 16 b) i)) (aref ks i))))
            (setf (aref ct (+ (* 16 b) i)) c)
            (mem-write 8 (+ sw-buf (+ (* 16 b) i)) c)))))
    (lib:ghash-sw sw-h sw-buf nbytes sw-y)
    (dotimes (i 16) (setf (aref want-y i) (mem-read 8 (+ sw-y i))))
    ;; Load A64 memory: buf starts as PT (for encrypt) or CT (for decrypt)
    (a64-gcm-wmem-put code-addr code len)
    (a64-gcm-wmem-put rk-addr lib::*aes-rk* 240)
    (a64-gcm-wmem-put iv-addr iv-ctr 16)
    (a64-gcm-wmem-put buf-addr (if encrypt-p pt ct) nbytes)
    ;; Seed callee-saved v8..v15 with sentinels to confirm AAPCS64 preservation
    (loop for r from 8 to 15 do
      (setf (aref (isa.a64::a64-v cpu) r) (+ #xCAFE000000000000 r)))
    (setf (isa.a64::a64-pc cpu) code-addr
          (isa.a64::a64-exc cpu) 0
          (aref (isa.a64::a64-x cpu) 0) buf-addr
          (aref (isa.a64::a64-x cpu) 1) (logior blocks #xBEEF00000000)
          (aref (isa.a64::a64-x cpu) 2) rk-addr
          (aref (isa.a64::a64-x cpu) 3) iv-addr
          (aref (isa.a64::a64-x cpu) 30) ret-addr)
    (let ((steps (isa.a64::a64-run cpu ret-addr 200000)))
      (unless (and (= (isa.a64::a64-pc cpu) ret-addr) (= (isa.a64::a64-exc cpu) 0))
        (error "~A halted early: pc=#x~X exc=~D steps=~D"
               label (isa.a64::a64-pc cpu) (isa.a64::a64-exc cpu) steps)))
    (with-isa (isa.a64::a64)
      ;; Verify callee-saved v8..v15 untouched
      (loop for r from 8 to 15 do
        (unless (= (aref (isa.a64::a64-v cpu) r) (+ #xCAFE000000000000 r))
          (error "~A clobbered callee-saved v~D" label r)))
      ;; Verify output buffer (CT on encrypt, PT on decrypt)
      (let ((want-buf (if encrypt-p ct pt)))
        (dotimes (i nbytes)
          (let ((g (mem 8 (+ buf-addr i)))
                (w (aref want-buf i)))
            (unless (= g w)
              (error "~A (blocks=~D) buf byte ~D mismatch: got #x~2,'0X want #x~2,'0X"
                     label blocks i g w)))))
      ;; Verify output Y in [iv-addr]
      (dotimes (i 16)
        (let ((g (mem 8 (+ iv-addr i)))
              (w (aref want-y i)))
          (unless (= g w)
            (error "~A (blocks=~D) Y byte ~D mismatch: got #x~2,'0X want #x~2,'0X"
                   label blocks i g w)))))))

(dolist (m '(:a78c :a57 :g4))
  (let* ((p128 (aes-gcm-plan 'isa.a64::a64 m :rounds 10))
         (s128 (getf (getf p128 :kernel) :strategy)))
    (unless (and (consp s128) (eq (getf s128 :kind) :stitched))
      (error "~S should plan stitched A64 AES-GCM: ~S" m p128))))

(let ((iv-normal (gcm-hex-bytes "cafebabefacedbaddecaf88800000002"))
      (iv-wrap   (gcm-hex-bytes "cafebabefacedbaddecaf888fffffffe")))
  (dolist (nr '(10 14))
    (let ((plan (aes-gcm-plan 'isa.a64::a64 :a78c :rounds nr)))
      (dolist (enc '(t nil))
        (multiple-value-bind (code len req w pd) (isa.a64::a64-emit-aes-gcm plan :encrypt enc)
          (unless (and code (> len 0) (= req 3) (= w 4))
            (error "a64 emit failed nr=~D enc=~S: len=~D req=~D w=~D pd=~D" nr enc len req w pd))
          (dolist (blks '(0 1 3 4 5 8 9 17))
            (a64-verify-gcm-kernel
             (format nil "a64 aes-~D ~A" (if (= nr 10) 128 256) (if enc "enc" "dec"))
             code len nr blks iv-normal enc))
          ;; inc_32 counter wraparound across 0xFFFFFFFE -> 0xFFFFFFFF -> 0x00000000 -> 0x00000001
          (a64-verify-gcm-kernel
           (format nil "a64 aes-~D ~A wrap" (if (= nr 10) 128 256) (if enc "enc" "dec"))
           code len nr 9 iv-wrap enc)
          (format t "a64 :a78c aes-~D ~A: req=~D bytes=~D interp-verified ok~%"
                  (if (= nr 10) 128 256) (if enc "enc" "dec") req len))))))
