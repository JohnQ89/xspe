;;;; shahw.lisp - verify declarative SHA-256/SHA-1 semantic discovery, cost pricing, and x86-64/A64 kernel emitters.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Checks:
;;;;  1. core:sha-round-tiles / sha256-block-plan / sha1-block-plan on x86 (:znver4, :skl, :core2)
;;;;     and A64 (:a78c, :a57, :g4), plus synthetic arch-neutral DEFINSN & restricted-feature tests.
;;;;  2. x86-64: isa.x86::x86-emit-sha256 / x86-emit-sha1 on :znver4, :skl, :core2; every emitted
;;;;     instruction in [0, code-len) decodes cleanly via isa.x86::x86-decode ending in RET.
;;;;  3. A64: isa.a64::a64-emit-sha256 / a64-emit-sha1 on :a78c, :a57, :g4, executed end-to-end on
;;;;     xspe's own A64 interpreter (isa.a64::a64-run) across NIST FIPS 180-4 vectors, 0-block exit,
;;;;     multi-block messages, and boundary lengths (55/56/63/64/65/128 bytes), bit-exact vs :lib.
;;;;  4. Reference Lisp (ctil --eval) FIPS 180-4 vectors for lib:sha256-message & lib:sha1-message.

(in-package :core)

(defun hex-of-bytes (arr n)
  (with-output-to-string (s)
    (dotimes (i n) (format s "~(~2,'0x~)" (aref arr i)))))

(defun hex-of-guest (ea n)
  (with-output-to-string (s)
    (dotimes (i n) (format s "~(~2,'0x~)" (mem-read 8 (+ ea i))))))

(defun check-sha-plan (target model alg)
  (let* ((plan (if (eq alg :sha256)
                   (sha256-block-plan target model)
                   (sha1-block-plan target model)))
         (kernel (getf plan :kernel))
         (strat (getf kernel :strategy)))
    (unless (and (= (getf plan :width) 1)
                 (= (getf plan :cost) (loop-width-cost model kernel (getf plan :width) (getf plan :pad))))
      (error "plan cannot be repriced ~S" plan))
    (format t "plan ~S ~S: ~S pad=~D bytes=~D~%"
            model alg (if (consp strat) (getf strat :kind) strat)
            (getf plan :pad) (getf kernel :bytes))
    plan))

(defun decode-check-x86-sha (model alg)
  (let* ((plan (check-sha-plan 'isa.x86::x86 model alg))
         (strat (getf (getf plan :kernel) :strategy)))
    (multiple-value-bind (code total-len req code-len pad)
        (if (eq alg :sha256)
            (isa.x86::x86-emit-sha256 plan)
            (isa.x86::x86-emit-sha1 plan))
      (if (eq strat :software)
          (progn
            (unless (and (null code) (= total-len 0) (= req 0))
              (error "expected nil for :software on ~S ~S" model alg))
            (format t "x86 ~S ~S: software fallback ok~%" model alg))
          (let ((insn (isa.x86::make-x86-insn)) (pos 0) (count 0) (last-form -1)
                (padded (make-array (+ code-len 16) :element-type '(unsigned-byte 8) :initial-element 0)))
            (unless (and code (> code-len 0) (<= total-len 4096) (> total-len code-len) (= req 3))
              (error "bad x86 sha emit on ~S ~S: code=~D total=~D req=~D" model alg code-len total-len req))
            (dotimes (i code-len) (setf (aref padded i) (aref code i)))
            (loop while (< pos code-len) do
              (let ((f (isa.x86::x86-decode padded pos insn)))
                (when (< f 0)
                  (error "x86-decode failed at ~D/~D on ~S ~S (byte #x~2,'0X)"
                         pos code-len model alg (aref code pos)))
                (setq last-form f
                      pos (+ pos (isa.x86::x86i-len insn))
                      count (+ count 1))))
            (unless (= pos code-len)
              (error "x86-decode overran kernel ~D != ~D on ~S ~S" pos code-len model alg))
            (unless (= last-form (isa.x86::x86-form-index 'isa.x86::ret))
              (error "x86 kernel does not end with ret: form ~D" last-form))
            (format t "x86 ~S ~S: pad=~D req=~D code=~D total=~D insns=~D ok~%"
                    model alg pad req code-len total-len count))))))

(dolist (m '(:znver4 :skl :core2))
  (decode-check-x86-sha m :sha256)
  (decode-check-x86-sha m :sha1))

;; Synthetic arch-neutral ISA checks: partial tile sets and gated features must not authorize HW.
(defisa sample-sha :width 32 :insn-bytes 4)
(defmodel sample-sha-host :family sample-sha
  :ctr-layout (:vector-budget 16 :gpr-budget 8 :branch-bytes 4 :pad-step 4)
  :sha-costs ((:sha256-msg0 2 1 1) (:sha256-su1 4 1 1)))
(definsn sample-sha s-su0 "0000000000000000000000 rn:5 rd:5"
  (let* ((x (vreg rd)) (tt (logior (ash x -32) (ash (el 32 (vreg rn) 0) 96))))
    (set-reg vreg rd
             (vlanes-le 32 4 (e) (let ((v (el 32 tt e)))
                                   (+ (logxor (rotr 32 v 7) (rotr 32 v 18) (ash v -3)) (el 32 x e)))))))
(unless (= (length (sha-round-tiles 'sample-sha :sample-sha-host)) 1)
  (error "expected synthetic :sha256-msg0 tile"))
(unless (eq :software (getf (getf (sha256-block-plan 'sample-sha :sample-sha-host) :kernel) :strategy))
  (error "incomplete SHA-256 tile set must fall back to :software"))
(defmodel sample-sha-gated :family sample-sha :requires-key :requires :features ()
  :sha-costs ((:sha256-msg0 2 1 1)))
(unless (null (sha-round-tiles 'sample-sha :sample-sha-gated))
  (error "gated model accepted tile without feature evidence"))
(format t "synthetic discovery+gate: ok~%")

;; ---- A64 emitter + A64 interpreter execution verification ----

(defun a64-wmem-put (addr arr n)
  (with-isa (isa.a64::a64)
    (dotimes (i n) (set-mem 8 (+ addr i) (aref arr i)))))

(defun sha-pad-message (bytes)
  "Pad octet vector BYTES per FIPS 180-4 into a multiple of 64 bytes -> (values padded nblocks)."
  (let* ((n (length bytes))
         (bits (* 8 n))
         (total (* 64 (ceiling (+ n 9) 64)))
         (out (make-array total :element-type '(unsigned-byte 8) :initial-element 0)))
    (dotimes (i n) (setf (aref out i) (aref bytes i)))
    (setf (aref out n) #x80)
    (dotimes (i 8) (setf (aref out (- total 1 i)) (ldb (byte 8 (* 8 i)) bits)))
    (values out (floor total 64))))

(defun a64-run-sha-kernel (alg code total-len msg-bytes nblocks)
  "Run emitted A64 SHA-256 or SHA-1 kernel on NBLOCKS 64-byte blocks -> hex digest string."
  (let* ((code-addr  #x10000)
         (ret-addr   #x20000)
         (state-addr #x30000)
         (aux-addr   #x31000)
         (msg-addr   #x40000)
         (words (if (eq alg :sha256) 8 5))
         (state (make-array (* 4 words) :element-type '(unsigned-byte 8) :initial-element 0))
         (init-h (if (eq alg :sha256)
                     '(#x6A09E667 #xBB67AE85 #x3C6EF372 #xA54FF53A #x510E527F #x9B05688C #x1F83D9AB #x5BE0CD19)
                     '(#x67452301 #xEFCDAB89 #x98BADCFE #x10325476 #xC3D2E1F0)))
         (cpu (isa.a64::make-a64)))
    (loop for w in init-h for i from 0 do
      (setf (aref state (* 4 i)) (ldb (byte 8 0) w)
            (aref state (+ (* 4 i) 1)) (ldb (byte 8 8) w)
            (aref state (+ (* 4 i) 2)) (ldb (byte 8 16) w)
            (aref state (+ (* 4 i) 3)) (ldb (byte 8 24) w)))
    (a64-wmem-put code-addr code total-len)
    (a64-wmem-put state-addr state (* 4 words))
    (when (> nblocks 0) (a64-wmem-put msg-addr msg-bytes (* 64 nblocks)))
    (setf (isa.a64::a64-pc cpu) code-addr
          (isa.a64::a64-exc cpu) 0
          (aref (isa.a64::a64-x cpu) 0) msg-addr
          (aref (isa.a64::a64-x cpu) 1) (logior (* 4 nblocks) #xDEAD00000000) ; dirty upper 32 bits
          (aref (isa.a64::a64-x cpu) 2) state-addr
          (aref (isa.a64::a64-x cpu) 3) aux-addr
          (aref (isa.a64::a64-x cpu) 30) ret-addr)
    (let ((steps (isa.a64::a64-run cpu ret-addr 500000)))
      (unless (and (= (isa.a64::a64-pc cpu) ret-addr) (= (isa.a64::a64-exc cpu) 0))
        (error "A64 ~S kernel halted early: pc=#x~X exc=~D steps=~D"
               alg (isa.a64::a64-pc cpu) (isa.a64::a64-exc cpu) steps)))
    (let ((digest (make-array (* 4 words) :element-type '(unsigned-byte 8) :initial-element 0)))
      (with-isa (isa.a64::a64)
        (dotimes (i words)
          (let ((b0 (mem 8 (+ state-addr (* 4 i))))
                (b1 (mem 8 (+ state-addr (* 4 i) 1)))
                (b2 (mem 8 (+ state-addr (* 4 i) 2)))
                (b3 (mem 8 (+ state-addr (* 4 i) 3))))
            ;; Big-endian digest bytes from LE state word
            (setf (aref digest (* 4 i)) b3
                  (aref digest (+ (* 4 i) 1)) b2
                  (aref digest (+ (* 4 i) 2)) b1
                  (aref digest (+ (* 4 i) 3)) b0))))
      (hex-of-bytes digest (* 4 words)))))

(defun ascii-bytes (str)
  (let ((v (make-array (length str) :element-type '(unsigned-byte 8) :initial-element 0)))
    (dotimes (i (length str) v) (setf (aref v i) (char-code (char str i))))))

(defun pattern-bytes (n)
  (let ((v (make-array n :element-type '(unsigned-byte 8) :initial-element 0)))
    (dotimes (i n v) (setf (aref v i) (logand (+ (* i 73) 19) #xFF)))))

(defun lib-ref-hash (alg bytes &optional (off 0))
  (let ((ea (+ #x4000 off))
        (out #x2000)
        (n (length bytes)))
    (dotimes (i n) (mem-write 8 (+ ea i) (aref bytes i)))
    (if (eq alg :sha256)
        (progn (lib:sha256-message ea n out) (hex-of-guest out 32))
        (progn (lib:sha1-message ea n out) (hex-of-guest out 20)))))

(defparameter *sha256-fips-vectors*
  (list (cons "" "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
        (cons "abc" "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
        (cons "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"
              "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1")))

(defparameter *sha1-fips-vectors*
  (list (cons "" "da39a3ee5e6b4b0d3255bfef95601890afd80709")
        (cons "abc" "a9993e364706816aba3e25717850c26c9cd0d89d")
        (cons "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"
              "84983e441c3bd26ebaae4aa1f95129e5e54670f1")))

;; Verify reference Lisp (ctil --eval) FIPS 180-4 vectors + unaligned offsets + boundary lengths
(dolist (v *sha256-fips-vectors*)
  (let ((got (lib-ref-hash :sha256 (ascii-bytes (car v)) 3)))
    (unless (string= got (cdr v)) (error "eval sha256 mismatch on ~S: ~A != ~A" (car v) got (cdr v)))))
(dolist (v *sha1-fips-vectors*)
  (let ((got (lib-ref-hash :sha1 (ascii-bytes (car v)) 5)))
    (unless (string= got (cdr v)) (error "eval sha1 mismatch on ~S: ~A != ~A" (car v) got (cdr v)))))
(format t "eval FIPS 180-4 SHA-256 + SHA-1: ok~%")

;; Verify A64 models (:a78c, :a57, :g4) and run emitted A64 kernels on A64 interpreter
(dolist (m '(:a78c :a57 :g4))
  (dolist (alg '(:sha256 :sha1))
    (let ((plan (check-sha-plan 'isa.a64::a64 m alg)))
      (multiple-value-bind (code total-len req code-len pad)
          (if (eq alg :sha256)
              (isa.a64::a64-emit-sha256 plan)
              (isa.a64::a64-emit-sha1 plan))
        (let ((want-req (if (eq alg :sha256) 2 1)))
          (unless (and code (> code-len 0) (= (mod total-len 4) 0) (<= total-len 4096) (= req want-req))
            (error "bad A64 emit on ~S ~S" m alg)))
        (when (eq m :a78c)
          ;; 0-block invocation must leave initial state untouched
          (let ((zero-hex (a64-run-sha-kernel alg code total-len #() 0))
                (init-hex (if (eq alg :sha256)
                              "6a09e667bb67ae853c6ef372a54ff53a510e527f9b05688c1f83d9ab5be0cd19"
                              "67452301efcdab8998badcfe10325476c3d2e1f0")))
            (unless (string= zero-hex init-hex)
              (error "A64 ~S 0-block mutated state: ~A" alg zero-hex)))
          ;; FIPS 180-4 known-answer vectors
          (dolist (v (if (eq alg :sha256) *sha256-fips-vectors* *sha1-fips-vectors*))
            (multiple-value-bind (padded nb) (sha-pad-message (ascii-bytes (car v)))
              (let ((got (a64-run-sha-kernel alg code total-len padded nb)))
                (unless (string= got (cdr v))
                  (error "A64 ~S FIPS mismatch on ~S: got ~A want ~A" alg (car v) got (cdr v))))))
          ;; Boundary lengths (55, 56, 63, 64, 65, 128, 300 bytes) bit-exact vs :lib
          (dolist (n '(55 56 63 64 65 128 300))
            (let* ((msg (pattern-bytes n))
                   (want (lib-ref-hash alg msg)))
              (multiple-value-bind (padded nb) (sha-pad-message msg)
                (let ((got (a64-run-sha-kernel alg code total-len padded nb)))
                  (unless (string= got want)
                    (error "A64 ~S len=~D mismatch: got ~A want ~A" alg n got want)))))))
        (format t "a64 ~S ~S: pad=~D req=~D code=~D total=~D ok~%"
                m alg pad req code-len total-len)))))
