;;;; audsp.lisp - shared pure-Lisp audio DSP core (PCM output, MSB bit reader, 2-level VLC, IMDCT, ATRAC QMF/GC).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Shared zero-allocation, zero-libm static Lisp DSP building blocks used by the pure-Lisp
;;;; AAC-LC, ATRAC3, ATRAC3+, and ATRAC9 decoders (all transcendental tables are precomputed
;;;; at compile time via eval-when; runtime uses only integer and IEEE-754 single-float ops).

(in-package :lib)

(defconstant +aud-max-streams+ 16)
(defconstant +aud-max-ch+       8)
(defconstant +aud-max-samples+ 2048)
(defconstant +aud-ch-stride+   2048)
(defconstant +aud-strm-stride+ 16384)  ; 8 * 2048 samples per stream
(defconstant +aud-bs-cap+      65536)

;; Unified planar s16 PCM output buffer for AAC-LC, ATRAC3, ATRAC3+, ATRAC9
(declaim (type (simple-array (signed-byte 16) (#.(* 16 8 2048))) *ml-aud-pcm*)
         (type (simple-array (unsigned-byte 32) (16)) *ml-aud-ch* *ml-aud-rate* *ml-aud-samples*)
         (type (simple-array (unsigned-byte 8) (#.+aud-bs-cap+)) *aud-bs-buf*)
         (type u32 *aud-bs-pos* *aud-bs-end*))

(defparameter *ml-aud-pcm*
  (make-array (* 16 8 2048) :element-type '(signed-byte 16) :initial-element 0))
(defparameter *ml-aud-ch*
  (make-array 16 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *ml-aud-rate*
  (make-array 16 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *ml-aud-samples*
  (make-array 16 :element-type '(unsigned-byte 32) :initial-element 0))

(defparameter *aud-bs-buf*
  (make-array +aud-bs-cap+ :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *aud-bs-pos* 0)
(defparameter *aud-bs-end* 0)

;;; ---- PCM conversion --------------------------------------------------------------------------

(defun aud-sqrtf (x)
  "IEEE-754 single-float square root with zero runtime libm (bit estimate + 4 Newton-Raphson steps)."
  (declare (type single-float x))
  (when (<= x 0.0) (return-from aud-sqrtf 0.0))
  (let* ((b (f32-bits x))
         (g (bits-f32 (+ #x1FC00000 (ash b -1)))))
    (declare (type u32 b) (type single-float g))
    (setq g (* 0.5 (+ g (/ x g))))
    (setq g (* 0.5 (+ g (/ x g))))
    (setq g (* 0.5 (+ g (/ x g))))
    (setq g (* 0.5 (+ g (/ x g))))
    g))

(defun aud-f32-to-s16 (v)
  "Convert normalized single-float sample V (-1..1) to clipped signed 16-bit PCM (matching lrintf(v * 32768))."
  (declare (type single-float v))
  (let ((s (* v 32768.0)))
    (declare (type single-float s))
    (cond ((>= s 32767.0) 32767)
          ((<= s -32768.0) -32768)
          ((>= s 0.0) (the s32 (floor (+ s 0.5))))
          (t (- (the s32 (floor (+ (- s) 0.5))))))))

(defun aud-f32-raw-to-s16 (s)
  "Convert already-scaled single-float sample S (-32768..32767) to clipped signed 16-bit PCM."
  (declare (type single-float s))
  (cond ((>= s 32767.0) 32767)
        ((<= s -32768.0) -32768)
        ((>= s 0.0) (the s32 (floor (+ s 0.5))))
        (t (- (the s32 (floor (+ (- s) 0.5)))))))

(defmacro define-aud-vlc-decoder (fn-name tab-var root-bits)
  "Generate a fast 2/3-level O(1) VLC decoder FN-NAME (root-off) reading from *AUD-BS-BUF* via TAB-VAR."
  `(defun ,fn-name (root-off)
     (declare (type u32 root-off))
     (let* ((bits (aud-bs-peek ,root-bits))
            (e (aref ,tab-var (+ root-off bits))))
       (declare (type u32 bits) (type s32 e))
       (if (= (logand e #x20) 0)
           (let ((l (logand e #x1F)))
             (declare (type u32 l))
             (when (> l 0) (aud-bs-skip l))
             (the s32 (ash e -6)))
           (progn
             (aud-bs-skip ,root-bits)
             (let* ((sb (logand e #x1F))
                    (so (the u32 (ash e -6)))
                    (e2 (aref ,tab-var (+ so (aud-bs-peek sb)))))
               (declare (type u32 sb so) (type s32 e2))
               (if (= (logand e2 #x20) 0)
                   (let ((l2 (logand e2 #x1F)))
                     (declare (type u32 l2))
                     (when (> l2 0) (aud-bs-skip l2))
                     (the s32 (ash e2 -6)))
                   (progn
                     (aud-bs-skip sb)
                     (let* ((sb3 (logand e2 #x1F))
                            (so3 (the u32 (ash e2 -6)))
                            (e3 (aref ,tab-var (+ so3 (aud-bs-peek sb3)))))
                       (declare (type u32 sb3 so3) (type s32 e3))
                       (let ((l3 (logand e3 #x1F)))
                         (declare (type u32 l3))
                         (when (> l3 0) (aud-bs-skip l3)))
                       (the s32 (ash e3 -6)))))))))))

;;; ---- Shared MSB-first bit reader on *AUD-BS-BUF* ---------------------------------------------

(defun aud-bs-load (src off len)
  "Copy LEN bytes from staging buffer SRC[OFF..] into *AUD-BS-BUF* with 16 zero pad bytes."
  (declare (type (simple-array (unsigned-byte 8) (#.+media-stage-cap+)) src)
           (type u32 off len))
  (let ((n (if (> len (- +aud-bs-cap+ 16)) (- +aud-bs-cap+ 16) len)))
    (declare (type u32 n))
    (dotimes (i n)
      (setf (aref *aud-bs-buf* i) (aref src (+ off i))))
    (dotimes (i 16)
      (setf (aref *aud-bs-buf* (+ n i)) 0))
    (setq *aud-bs-pos* 0
          *aud-bs-end* (* n 8)))
  nil)

(defun aud-bs-load-rev (src off len)
  "Copy LEN bytes from SRC[OFF..] in reverse byte order into *AUD-BS-BUF* (ATRAC3 JS SU2)."
  (declare (type (simple-array (unsigned-byte 8) (#.+media-stage-cap+)) src)
           (type u32 off len))
  (let ((n (if (> len (- +aud-bs-cap+ 16)) (- +aud-bs-cap+ 16) len)))
    (declare (type u32 n))
    (dotimes (i n)
      (setf (aref *aud-bs-buf* i) (aref src (+ off (- n 1 i)))))
    (dotimes (i 16)
      (setf (aref *aud-bs-buf* (+ n i)) 0))
    (setq *aud-bs-pos* 0
          *aud-bs-end* (* n 8)))
  nil)

(defun aud-bs-left ()
  "Remaining unread bits in *AUD-BS-BUF* (signed; <= 0 when exhausted)."
  (- (the s32 *aud-bs-end*) (the s32 *aud-bs-pos*)))

(defun aud-bs-peek (n)
  "Peek N bits (1 <= N <= 24) MSB-first from *AUD-BS-BUF* without advancing."
  (declare (type u32 n))
  (when (= n 0) (return-from aud-bs-peek 0))
  (let* ((pos *aud-bs-pos*)
         (bi (ash pos -3))
         (bo (logand pos 7)))
    (declare (type u32 pos bi bo))
    (if (>= bi (- +aud-bs-cap+ 4))
        0
        (let* ((w (logior (ash (aref *aud-bs-buf* bi) 24)
                          (ash (aref *aud-bs-buf* (+ bi 1)) 16)
                          (ash (aref *aud-bs-buf* (+ bi 2)) 8)
                          (aref *aud-bs-buf* (+ bi 3))))
               (sh (wrap 32 (ash w bo))))
          (declare (type u32 w sh))
          (ash sh (- n 32))))))

(defun aud-bs-skip (n)
  (declare (type u32 n))
  (setq *aud-bs-pos* (+ *aud-bs-pos* n))
  nil)

(defun aud-bs-get1 ()
  "Read 1 bit MSB-first from *AUD-BS-BUF*."
  (let* ((pos *aud-bs-pos*)
         (bi (ash pos -3))
         (bo (logand pos 7)))
    (declare (type u32 pos bi bo))
    (setq *aud-bs-pos* (+ pos 1))
    (if (>= bi +aud-bs-cap+)
        0
        (logand (ash (aref *aud-bs-buf* bi) (- bo 7)) 1))))

(defun aud-bs-get (n)
  "Read N bits (0 <= N <= 32) MSB-first from *AUD-BS-BUF*."
  (declare (type u32 n))
  (cond ((= n 0) 0)
        ((<= n 24)
         (let ((v (aud-bs-peek n)))
           (declare (type u32 v))
           (setq *aud-bs-pos* (+ *aud-bs-pos* n))
           v))
        (t
         (let* ((hi-n (- n 16))
                (hi (aud-bs-peek hi-n)))
           (declare (type u32 hi-n hi))
           (setq *aud-bs-pos* (+ *aud-bs-pos* hi-n))
           (let ((lo (aud-bs-peek 16)))
             (declare (type u32 lo))
             (setq *aud-bs-pos* (+ *aud-bs-pos* 16))
             (logior (ash hi 16) lo))))))

(defun aud-bs-get-s (n)
  "Read N-bit signed two's-complement integer (1 <= N <= 24) MSB-first from *AUD-BS-BUF*."
  (declare (type u32 n))
  (let ((v (aud-bs-get n)))
    (declare (type u32 v))
    (sext 32 (wrap 32 (if (/= (logand v (ash 1 (- n 1))) 0)
                          (logior v (wrap 32 (lognot (- (ash 1 n) 1))))
                          v)))))

(defun aud-bs-align ()
  "Advance *AUD-BS-POS* to the next byte boundary."
  (let ((r (logand *aud-bs-pos* 7)))
    (declare (type u32 r))
    (when (/= r 0)
      (setq *aud-bs-pos* (+ *aud-bs-pos* (- 8 r)))))
  nil)

(defun aud-sign-extend (v bits)
  "Sign-extend the low BITS (1..31) of unsigned V to a signed 32-bit integer."
  (declare (type u32 v bits))
  (let ((mask (- (ash 1 bits) 1))
        (sign (ash 1 (- bits 1))))
    (declare (type u32 mask sign))
    (let ((m (logand v mask)))
      (declare (type u32 m))
      (if (/= (logand m sign) 0)
          (sext 32 (wrap 32 (logior m (wrap 32 (lognot mask)))))
          (the s32 m)))))

;;; ---- Compile-time 2-level VLC table compiler & runtime O(1) decoder --------------------------
;;;
;;; Entry encoding (signed-byte 32):
;;;   Leaf (bit 5 = 0):    (ash sym 6) | len          (len in 1..16; 0 = invalid)
;;;   Subtable (bit 5 = 1): (ash sub-off 6) | #x20 | sub-bits   (sub-bits in 1..15)
;;; Root table is 2^root-bits entries (typically root-bits = 9 -> 512 entries).

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun aud-lengths-to-codes (pairs offset)
    "Convert FFmpeg-style flat (sym len sym len ...) list into ((code len sym) ...) using
     ff_vlc_init_from_lengths's exact left-aligned canonical code assignment."
    (let ((code 0)
          (out nil)
          (p pairs))
      (loop while p do
        (let ((sym (car p))
              (len (cadr p)))
          (setq p (cddr p))
          (cond ((> len 0)
                 (push (list (ash code (- len 32)) len (+ sym offset)) out)
                 (setq code (+ code (ash 1 (- 32 len)))))
                ((< len 0)
                 (let ((al (- len)))
                   (setq code (+ code (ash 1 (- 32 al)))))))))
      (nreverse out)))

  (defun aud-compile-vlc-tables (tables root-bits)
    "Compile a list of VLC code lists (each a list of (code len sym)) into:
       (values flat-entries-list root-offsets-list)
     using a 2-level (or 3-level if needed) flat s32 LUT."
    (let ((buf (make-array 65536 :initial-element 0))
          (buf-len 0)
          (roots nil)
          (root-sz (ash 1 root-bits)))
      (labels ((alloc-block (sz)
                 (let ((off buf-len))
                   (setq buf-len (+ buf-len sz))
                   off))
               (fill-level (entries base bits shift)
                 ;; entries: list of (code len sym) with remaining len = (- len shift)
                 (let* ((sz (ash 1 bits))
                        (groups (make-array sz :initial-element nil)))
                   (dolist (e entries)
                     (let* ((code (first e))
                            (len (second e))
                            (sym (third e))
                            (rem (- len shift)))
                       (if (<= rem bits)
                           (let* ((sub-code (logand code (- (ash 1 rem) 1)))
                                  (p0 (ash sub-code (- bits rem)))
                                  (cnt (ash 1 (- bits rem)))
                                  (packed (logior (ash sym 6) rem)))
                             (dotimes (k cnt)
                               (setf (aref buf (+ base p0 k)) packed)))
                           (let* ((pfx (logand (ash code (- bits rem)) (- sz 1))))
                             (push e (aref groups pfx))))))
                   (dotimes (pfx sz)
                     (let ((grp (aref groups pfx)))
                       (when grp
                         (let ((max-rem 0))
                           (dolist (e grp)
                             (let ((r (- (second e) (+ shift bits))))
                               (when (> r max-rem) (setq max-rem r))))
                           (let* ((sub-bits (if (> max-rem 11) 11 max-rem))
                                  (sub-off (alloc-block (ash 1 sub-bits))))
                             (setf (aref buf (+ base pfx))
                                   (logior (ash sub-off 6) #x20 sub-bits))
                             (fill-level grp sub-off sub-bits (+ shift bits))))))))))
        (dolist (tab tables)
          (let ((root-off (alloc-block root-sz)))
            (push root-off roots)
            (fill-level tab root-off root-bits 0)))
        (let ((out nil))
          (loop for i from (- buf-len 1) downto 0 do
            (push (aref buf i) out))
          (values out (nreverse roots)))))))

;;; ---- Shared power-of-2 IMDCT (exact match to FFmpeg av_tx AV_TX_FLOAT_MDCT inv) --------------
;;;
;;; Supports M in {16, 64, 128, 256, 1024} (M input coeffs -> M half-IMDCT or 2*M full-IMDCT
;;; output samples, using radix-2 Cooley-Tukey IFFT of size M/2 in {8, 32, 64, 128, 512}).

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun aud-gen-fft-twiddles (sin-p)
    "256 single-float entries for size-512 inverse FFT: cos/sin(+2*pi*k/512)."
    (let ((pi2 (* 2d0 3.141592653589793d0)))
      (loop for k from 0 below 256
            for a = (/ (* pi2 k) 512d0)
            collect (float (if sin-p (sin a) (cos a)) 1.0))))

  (defun aud-gen-mdct-exp (sin-p)
    "Concatenated MDCT pre/post twiddles for len2 in (8 32 64 128 512) -> 744 entries."
    (let ((pi-half (* 0.5d0 3.141592653589793d0))
          (out nil))
      (dolist (len2 '(8 32 64 128 512))
        (dotimes (i len2)
          (let ((a (/ (* pi-half (+ i 0.125d0)) (float len2 1d0))))
            (push (float (if sin-p (sin a) (cos a)) 1.0) out))))
      (nreverse out))))

(declaim (type (simple-array single-float (256)) *aud-fft-cos* *aud-fft-sin*)
         (type (simple-array single-float (744)) *aud-mdct-cos* *aud-mdct-sin*)
         (type (simple-array single-float (512)) *aud-fft-re* *aud-fft-im*)
         (type (simple-array single-float (2048)) *aud-imdct-in* *aud-imdct-out*))

(defparameter *aud-fft-cos*
  (make-array 256 :element-type 'single-float :initial-contents '#.(aud-gen-fft-twiddles nil)))
(defparameter *aud-fft-sin*
  (make-array 256 :element-type 'single-float :initial-contents '#.(aud-gen-fft-twiddles t)))
(defparameter *aud-mdct-cos*
  (make-array 744 :element-type 'single-float :initial-contents '#.(aud-gen-mdct-exp nil)))
(defparameter *aud-mdct-sin*
  (make-array 744 :element-type 'single-float :initial-contents '#.(aud-gen-mdct-exp t)))

(defparameter *aud-fft-re*
  (make-array 512 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-fft-im*
  (make-array 512 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-imdct-in*
  (make-array 2048 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-imdct-out*
  (make-array 2048 :element-type 'single-float :initial-element 0.0))

(defun aud-ifft-inplace (n)
  "In-place radix-2 Cooley-Tukey inverse complex FFT of size N (power of 2, <= 512) on *AUD-FFT-RE/IM*."
  (declare (type u32 n))
  ;; Bit-reversal permutation
  (let ((j 0))
    (declare (type u32 j))
    (dotimes (i n)
      (when (< i j)
        (let ((tr (aref *aud-fft-re* i))
              (ti (aref *aud-fft-im* i)))
          (declare (type single-float tr ti))
          (setf (aref *aud-fft-re* i) (aref *aud-fft-re* j)
                (aref *aud-fft-im* i) (aref *aud-fft-im* j)
                (aref *aud-fft-re* j) tr
                (aref *aud-fft-im* j) ti)))
      (let ((bit (ash n -1)))
        (declare (type u32 bit))
        (loop while (and (> bit 0) (/= (logand j bit) 0)) do
          (setq j (logxor j bit)
                bit (ash bit -1)))
        (setq j (logxor j bit)))))
  ;; Butterfly stages
  (let ((half 1))
    (declare (type u32 half))
    (loop while (< half n) do
      (let ((step (ash half 1))
            (tw-step (truncate 256 half)))
        (declare (type u32 step tw-step))
        (let ((base 0))
          (declare (type u32 base))
          (loop while (< base n) do
            (dotimes (k half)
              (let* ((tw (* k tw-step))
                     (wr (aref *aud-fft-cos* tw))
                     (wi (aref *aud-fft-sin* tw))
                     (i0 (+ base k))
                     (i1 (+ i0 half))
                     (r0 (aref *aud-fft-re* i0))
                     (m0 (aref *aud-fft-im* i0))
                     (r1 (aref *aud-fft-re* i1))
                     (m1 (aref *aud-fft-im* i1))
                     (tr (- (* r1 wr) (* m1 wi)))
                     (ti (+ (* r1 wi) (* m1 wr))))
                (declare (type u32 tw i0 i1)
                         (type single-float wr wi r0 m0 r1 m1 tr ti))
                (setf (aref *aud-fft-re* i0) (+ r0 tr)
                      (aref *aud-fft-im* i0) (+ m0 ti)
                      (aref *aud-fft-re* i1) (- r0 tr)
                      (aref *aud-fft-im* i1) (- m0 ti))))
            (setq base (+ base step)))))
      (setq half (ash half 1))))
  nil)

(defun aud-mdct-exp-off (m)
  "Offset into *AUD-MDCT-COS/SIN* for IMDCT of M coeffs (M in 16, 64, 128, 256, 1024)."
  (declare (type u32 m))
  (case m (16 0) (64 8) (128 40) (256 104) (t 232)))

(defun aud-imdct-half (m scale)
  "Half-length IMDCT matching FFmpeg av_tx(AV_TX_FLOAT_MDCT, inv=1, len=M, scale=SCALE, 0).
   Reads M floats from *AUD-IMDCT-IN*[0..M-1], writes M floats into *AUD-IMDCT-OUT*[0..M-1]."
  (declare (type u32 m) (type single-float scale))
  (let* ((len2 (ash m -1))
         (len4 (ash m -2))
         (eoff (aud-mdct-exp-off m)))
    (declare (type u32 len2 len4 eoff))
    ;; Pre-rotation into *AUD-FFT-RE/IM*
    (dotimes (i len2)
      (let* ((k (ash i 1))
             (tre (aref *aud-imdct-in* (- m 1 k)))
             (tim (aref *aud-imdct-in* k))
             (c (aref *aud-mdct-cos* (+ eoff i)))
             (s (aref *aud-mdct-sin* (+ eoff i))))
        (declare (type u32 k) (type single-float tre tim c s))
        (setf (aref *aud-fft-re* i) (- (* tre c) (* tim s))
              (aref *aud-fft-im* i) (+ (* tre s) (* tim c)))))
    ;; Size-(M/2) inverse complex FFT
    (aud-ifft-inplace len2)
    ;; Post-rotation + scale into *AUD-IMDCT-OUT*[0..M-1]
    (dotimes (i len4)
      (let* ((i0 (+ len4 i))
             (i1 (- len4 i 1))
             (z1r (aref *aud-fft-im* i1))
             (z1i (aref *aud-fft-re* i1))
             (z0r (aref *aud-fft-im* i0))
             (z0i (aref *aud-fft-re* i0))
             (e1r (aref *aud-mdct-sin* (+ eoff i1)))
             (e1i (aref *aud-mdct-cos* (+ eoff i1)))
             (e0r (aref *aud-mdct-sin* (+ eoff i0)))
             (e0i (aref *aud-mdct-cos* (+ eoff i0)))
             (r1re (* (- (* z1r e1r) (* z1i e1i)) scale))
             (r1im (* (+ (* z1r e1i) (* z1i e1r)) scale))
             (r0re (* (- (* z0r e0r) (* z0i e0i)) scale))
             (r0im (* (+ (* z0r e0i) (* z0i e0r)) scale)))
        (declare (type u32 i0 i1)
                 (type single-float z1r z1i z0r z0i e1r e1i e0r e0i r1re r1im r0re r0im))
        (setf (aref *aud-imdct-out* (ash i1 1)) r1re
              (aref *aud-imdct-out* (+ (ash i0 1) 1)) r1im
              (aref *aud-imdct-out* (ash i0 1)) r0re
              (aref *aud-imdct-out* (+ (ash i1 1) 1)) r0im))))
  nil)

(defun aud-imdct-full (m scale)
  "Full-length IMDCT matching FFmpeg av_tx(AV_TX_FLOAT_MDCT, inv=1, len=M, scale=SCALE, AV_TX_FULL_IMDCT).
   Reads M floats from *AUD-IMDCT-IN*[0..M-1], writes 2*M floats into *AUD-IMDCT-OUT*[0..2*M-1]."
  (declare (type u32 m) (type single-float scale))
  (aud-imdct-half m scale)
  ;; Move half-output from [0..M-1] to [M/2 .. M/2+M-1] (copy backwards to handle overlap)
  (let* ((half (ash m -1))
         (full (ash m 1)))
    (declare (type u32 half full))
    (loop for i from (- m 1) downto 0 do
      (setf (aref *aud-imdct-out* (+ half i)) (aref *aud-imdct-out* i)))
    ;; Mirror tails matching ff_tx_mdct_inv_full
    (dotimes (i half)
      (setf (aref *aud-imdct-out* i) (- (aref *aud-imdct-out* (- m 1 i)))
            (aref *aud-imdct-out* (- full 1 i)) (aref *aud-imdct-out* (+ m i)))))
  nil)

;;; ---- Shared ATRAC tables, gain compensation, and 48-tap IQMF (ATRAC3 & ATRAC3+) --------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun aud-gen-atrac-sf ()
    (loop for i from 0 below 64 collect (float (expt 2d0 (/ (- i 15d0) 3d0)) 1.0)))

  (defun aud-gen-atrac-qmf-win ()
    (let* ((half '(-0.00001461907d0 -0.00009205479d0 -0.000056157569d0 0.00030117269d0
                    0.0002422519d0  -0.00085293897d0 -0.0005205574d0   0.0020340169d0
                    0.00078333891d0 -0.0042153862d0  -0.00075614988d0  0.0078402944d0
                   -0.000061169922d0 -0.01344162d0    0.0024626821d0   0.021736089d0
                   -0.007801671d0   -0.034090221d0    0.01880949d0     0.054326009d0
                   -0.043596379d0   -0.099384367d0    0.13207909d0     0.46424159d0))
           (v (make-array 48 :initial-element 0.0)))
      (loop for i from 0 below 24 for x in half do
        (let ((s (float (* x 2d0) 1.0)))
          (setf (aref v i) s
                (aref v (- 47 i)) s)))
      (coerce v 'list)))

  (defun aud-gen-gc-tab1 (offset)
    (loop for i from 0 below 16 collect (float (expt 2d0 (- offset i)) 1.0)))

  (defun aud-gen-gc-tab2 (loc-size)
    (loop for i from -15 to 15 collect (float (expt 2d0 (/ (- (float i 1d0)) (float loc-size 1d0))) 1.0))))

(declaim (type (simple-array single-float (64)) *aud-atrac-sf*)
         (type (simple-array single-float (48)) *aud-atrac-qmf-win*)
         (type (simple-array single-float (16)) *aud-gc3-tab1* *aud-gc3p-tab1*)
         (type (simple-array single-float (31)) *aud-gc3-tab2* *aud-gc3p-tab2*)
         (type (simple-array single-float (1070)) *aud-qmf-tmp*))

(defparameter *aud-atrac-sf*
  (make-array 64 :element-type 'single-float :initial-contents '#.(aud-gen-atrac-sf)))
(defparameter *aud-atrac-qmf-win*
  (make-array 48 :element-type 'single-float :initial-contents '#.(aud-gen-atrac-qmf-win)))
;; ATRAC3: id2exp_offset=4, loc_scale=3 (loc_size=8); ATRAC3+: id2exp_offset=6, loc_scale=2 (loc_size=4)
(defparameter *aud-gc3-tab1*
  (make-array 16 :element-type 'single-float :initial-contents '#.(aud-gen-gc-tab1 4)))
(defparameter *aud-gc3-tab2*
  (make-array 31 :element-type 'single-float :initial-contents '#.(aud-gen-gc-tab2 8)))
(defparameter *aud-gc3p-tab1*
  (make-array 16 :element-type 'single-float :initial-contents '#.(aud-gen-gc-tab1 6)))
(defparameter *aud-gc3p-tab2*
  (make-array 31 :element-type 'single-float :initial-contents '#.(aud-gen-gc-tab2 4)))
(defparameter *aud-qmf-tmp*
  (make-array 1070 :element-type 'single-float :initial-element 0.0))

(defun aud-atrac-iqmf-step (n-in out-off)
  "48-tap ATRAC QMF core on *AUD-QMF-TMP*[0..46+2*N-IN-1], writing 2*N-IN samples to *AUD-IMDCT-OUT*[OUT-OFF..]."
  (declare (type u32 n-in out-off))
  (dotimes (j n-in)
    (let ((p1 (* j 2))
          (s1 0.0)
          (s2 0.0)
          (k 0))
      (declare (type u32 p1 k) (type single-float s1 s2))
      (loop while (< k 48) do
        (setq s1 (+ s1 (* (aref *aud-qmf-tmp* (+ p1 k)) (aref *aud-atrac-qmf-win* k)))
              s2 (+ s2 (* (aref *aud-qmf-tmp* (+ p1 k 1)) (aref *aud-atrac-qmf-win* (+ k 1))))
              k (+ k 2)))
      (setf (aref *aud-imdct-out* (+ out-off (* j 2)))     s2
            (aref *aud-imdct-out* (+ out-off (* j 2) 1))   s1)))
  nil)
