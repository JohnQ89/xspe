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
         (type (simple-array (unsigned-byte 32) (16384)) *aud-bs-words*)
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
(defparameter *aud-bs-words*
  (make-array 16384 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *aud-bs-pos* 0)
(defparameter *aud-bs-end* 0)

;;; ---- PCM conversion --------------------------------------------------------------------------

(declaim (inline aud-rsqrtf aud-sqrtf))

(defun aud-rsqrtf (x)
  "IEEE-754 single-float 1/sqrt(x) with zero runtime libm and zero divisions (bit seed + 3 NR steps)."
  (declare (type single-float x))
  (when (<= x 0.0) (return-from aud-rsqrtf 0.0))
  (let* ((hx (* 0.5 x))
         (y (bits-f32 (- #x5F375A86 (ash (f32-bits x) -1)))))
    (declare (type single-float hx y))
    (setq y (* y (- 1.5 (* hx y y))))
    (setq y (* y (- 1.5 (* hx y y))))
    (setq y (* y (- 1.5 (* hx y y))))
    y))

(defun aud-sqrtf (x)
  "IEEE-754 single-float square root with zero runtime libm and zero divisions."
  (declare (type single-float x))
  (when (<= x 0.0) (return-from aud-sqrtf 0.0))
  (* x (aud-rsqrtf x)))

(declaim (inline aud-f32-raw-to-s16 aud-f32-to-s16))

(defun aud-f32-raw-to-s16 (s)
  "Convert already-scaled single-float sample S (-32768..32767) to clipped signed 16-bit PCM.
   Uses IEEE-754 magic bias 12582912.0 (3 * 2^22, bits 0x4B400000) for branchless,
   zero-libm, auto-vectorizable round-to-nearest-even matching lrintf bit-for-bit."
  (declare (type single-float s))
  (let ((c (cond ((>= s 32767.0) 32767.0)
                 ((<= s -32768.0) -32768.0)
                 (t s))))
    (declare (type single-float c))
    (the s32 (sext 16 (wrap 16 (- (the s32 (f32-bits (+ c 12582912.0))) #x4B400000))))))

(defun aud-f32-to-s16 (v)
  "Convert normalized single-float sample V (-1..1) to clipped signed 16-bit PCM (matching lrintf(v * 32768))."
  (declare (type single-float v))
  (aud-f32-raw-to-s16 (* v 32768.0)))

;;; ---- Shared MSB-first bit reader on *AUD-BS-WORDS* -------------------------------------------

(defun aud-bs-pack-words (n)
  "Pack N bytes (+ 16 zero pad bytes) already in *AUD-BS-BUF* into big-endian u32 *AUD-BS-WORDS*."
  (declare (type u32 n))
  (let* ((cn (if (> n (- +aud-bs-cap+ 16)) (- +aud-bs-cap+ 16) n))
         (nw (ash (+ cn 3) -2)))
    (declare (type u32 cn nw))
    (dotimes (w nw)
      (let ((bi (ash w 2)))
        (declare (type u32 bi))
        (setf (aref *aud-bs-words* (logand w #x3FFF))
              (logior (ash (aref *aud-bs-buf* (logand bi #xFFFF)) 24)
                      (ash (aref *aud-bs-buf* (logand (+ bi 1) #xFFFF)) 16)
                      (ash (aref *aud-bs-buf* (logand (+ bi 2) #xFFFF)) 8)
                      (aref *aud-bs-buf* (logand (+ bi 3) #xFFFF))))))
    (dotimes (k 4)
      (setf (aref *aud-bs-words* (logand (+ nw k) #x3FFF)) 0)))
  nil)

(defun aud-bs-load (src off len)
  "Copy LEN bytes from staging buffer SRC[OFF..] directly into big-endian *AUD-BS-WORDS* with zero padding."
  (declare (type (simple-array (unsigned-byte 8) (#.+media-stage-cap+)) src)
           (type u32 off len))
  (let* ((n (if (> len (- +aud-bs-cap+ 16)) (- +aud-bs-cap+ 16) len))
         (full (ash n -2))
         (rem (logand n 3)))
    (declare (type u32 n full rem))
    (dotimes (w full)
      (let ((bi (+ off (ash w 2))))
        (declare (type u32 bi))
        (setf (aref *aud-bs-words* (logand w #x3FFF))
              (logior (ash (aref src bi) 24)
                      (ash (aref src (+ bi 1)) 16)
                      (ash (aref src (+ bi 2)) 8)
                      (aref src (+ bi 3))))))
    (let ((nw full))
      (declare (type u32 nw))
      (when (> rem 0)
        (let* ((bi (+ off (ash full 2)))
               (b0 (aref src bi))
               (b1 (if (> rem 1) (aref src (+ bi 1)) 0))
               (b2 (if (> rem 2) (aref src (+ bi 2)) 0)))
          (declare (type u32 bi b0 b1 b2))
          (setf (aref *aud-bs-words* (logand nw #x3FFF))
                (logior (ash b0 24) (ash b1 16) (ash b2 8)))
          (setq nw (+ nw 1))))
      (dotimes (k 4)
        (setf (aref *aud-bs-words* (logand (+ nw k) #x3FFF)) 0)))
    (setq *aud-bs-pos* 0
          *aud-bs-end* (* n 8)))
  nil)

(defun aud-bs-load-rev (src off len)
  "Copy LEN bytes from SRC[OFF..] in reverse byte order directly into big-endian *AUD-BS-WORDS* with zero padding."
  (declare (type (simple-array (unsigned-byte 8) (#.+media-stage-cap+)) src)
           (type u32 off len))
  (let* ((n (if (> len (- +aud-bs-cap+ 16)) (- +aud-bs-cap+ 16) len))
         (full (ash n -2))
         (rem (logand n 3))
         (end (+ off n)))
    (declare (type u32 n full rem end))
    (dotimes (w full)
      (let ((bi (- end (ash w 2))))
        (declare (type u32 bi))
        (setf (aref *aud-bs-words* (logand w #x3FFF))
              (logior (ash (aref src (- bi 1)) 24)
                      (ash (aref src (- bi 2)) 16)
                      (ash (aref src (- bi 3)) 8)
                      (aref src (- bi 4))))))
    (let ((nw full))
      (declare (type u32 nw))
      (when (> rem 0)
        (let* ((bi (- end (ash full 2)))
               (b0 (aref src (- bi 1)))
               (b1 (if (> rem 1) (aref src (- bi 2)) 0))
               (b2 (if (> rem 2) (aref src (- bi 3)) 0)))
          (declare (type u32 bi b0 b1 b2))
          (setf (aref *aud-bs-words* (logand nw #x3FFF))
                (logior (ash b0 24) (ash b1 16) (ash b2 8)))
          (setq nw (+ nw 1))))
      (dotimes (k 4)
        (setf (aref *aud-bs-words* (logand (+ nw k) #x3FFF)) 0)))
    (setq *aud-bs-pos* 0
          *aud-bs-end* (* n 8)))
  nil)

(declaim (inline aud-bs-left aud-bs-peek32 aud-bs-peek aud-bs-skip aud-bs-get1 aud-bs-get aud-bs-get-s aud-bs-align aud-sign-extend))

(defun aud-bs-left ()
  "Remaining unread bits in *AUD-BS-WORDS* (signed; <= 0 when exhausted)."
  (- (the s32 *aud-bs-end*) (the s32 *aud-bs-pos*)))

(defun aud-bs-peek32 ()
  "Peek 32 MSB-first bits from *AUD-BS-WORDS* at *AUD-BS-POS* without advancing."
  (let* ((pos *aud-bs-pos*)
         (wi (logand (ash pos -5) #x3FFF))
         (bo (logand pos 31))
         (w0 (aref *aud-bs-words* wi))
         (w1 (aref *aud-bs-words* (logand (+ wi 1) #x3FFF)))
         (q (logior (ash (the u64 w0) 32) (the u64 w1))))
    (declare (type u32 pos wi bo w0 w1) (type u64 q))
    (the u32 (ash (wrap 64 (ash q bo)) -32))))

(defun aud-bs-peek (n)
  "Peek N bits (1 <= N <= 32) MSB-first from *AUD-BS-WORDS* without advancing."
  (declare (type u32 n))
  (if (= n 0)
      0
      (the u32 (ash (aud-bs-peek32) (- (the s32 n) 32)))))

(defun aud-bs-skip (n)
  (declare (type u32 n))
  (setq *aud-bs-pos* (+ *aud-bs-pos* n))
  nil)

(defun aud-bs-get1 ()
  "Read 1 bit MSB-first from *AUD-BS-WORDS*."
  (let* ((pos *aud-bs-pos*)
         (wi (logand (ash pos -5) #x3FFF))
         (bo (logand pos 31)))
    (declare (type u32 pos wi bo))
    (setq *aud-bs-pos* (+ pos 1))
    (logand (ash (aref *aud-bs-words* wi) (- (the s32 bo) 31)) 1)))

(defun aud-bs-get (n)
  "Read N bits (0 <= N <= 32) MSB-first from *AUD-BS-WORDS*."
  (declare (type u32 n))
  (if (= n 0)
      0
      (let ((v (the u32 (ash (aud-bs-peek32) (- (the s32 n) 32)))))
        (declare (type u32 v))
        (setq *aud-bs-pos* (+ *aud-bs-pos* n))
        v)))

(defun aud-bs-get-s (n)
  "Read N-bit signed two's-complement integer (1 <= N <= 32) MSB-first from *AUD-BS-WORDS*."
  (declare (type u32 n))
  (let ((w (aud-bs-peek32)))
    (declare (type u32 w))
    (setq *aud-bs-pos* (+ *aud-bs-pos* n))
    (the s32 (ash (sext 32 w) (- (the s32 n) 32)))))

(defun aud-bs-align ()
  "Advance *AUD-BS-POS* to the next byte boundary."
  (setq *aud-bs-pos* (logand (+ *aud-bs-pos* 7) #xFFFFFFF8))
  nil)

(defun aud-sign-extend (v bits)
  "Sign-extend the low BITS (1..31) of unsigned V to a signed 32-bit integer."
  (declare (type u32 v bits))
  (let ((sh (- 32 bits)))
    (declare (type u32 sh))
    (the s32 (ash (sext 32 (wrap 32 (ash v sh))) (- (the s32 sh))))))

(defmacro define-aud-vlc-decoder (fn-name tab-var root-bits)
  "Generate a fast inlined 2/3-level O(1) VLC decoder FN-NAME (root-off) with a cold multi-level helper."
  (let ((slow-name (intern (format nil "~A-SLOW" (symbol-name fn-name)) (symbol-package fn-name))))
    `(progn
       (defun ,slow-name (w e)
         (declare (type u32 w) (type s32 e))
         (let* ((sb (logand e #x1F))
                (so (the u32 (ash e -6)))
                (w2 (wrap 32 (ash w ,root-bits)))
                (e2 (aref ,tab-var (+ so (ash w2 (- (the s32 sb) 32))))))
           (declare (type u32 sb so w2) (type s32 e2))
           (if (= (logand e2 #x20) 0)
               (let ((l2 (logand e2 #x1F)))
                 (declare (type u32 l2))
                 (setq *aud-bs-pos* (+ *aud-bs-pos* ,root-bits l2))
                 (the s32 (ash e2 -6)))
               (progn
                 (setq *aud-bs-pos* (+ *aud-bs-pos* ,root-bits sb))
                 (let* ((sb3 (logand e2 #x1F))
                        (so3 (the u32 (ash e2 -6)))
                        (e3 (aref ,tab-var (+ so3 (aud-bs-peek sb3)))))
                   (declare (type u32 sb3 so3) (type s32 e3))
                   (setq *aud-bs-pos* (+ *aud-bs-pos* (logand e3 #x1F)))
                   (the s32 (ash e3 -6)))))))
       (declaim (inline ,fn-name))
       (defun ,fn-name (root-off)
         (declare (type u32 root-off))
         (let* ((w (aud-bs-peek32))
                (bits (ash w ,(- root-bits 32)))
                (e (aref ,tab-var (+ root-off bits))))
           (declare (type u32 w bits) (type s32 e))
           (if (= (logand e #x20) 0)
               (let ((l (logand e #x1F)))
                 (declare (type u32 l))
                 (setq *aud-bs-pos* (+ *aud-bs-pos* l))
                 (the s32 (ash e -6)))
               (,slow-name w e)))))))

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

;;; ---- Shared power-of-2 IMDCT (Stockham Auto-Sort Radix-8/4 IFFT, exact match to FFmpeg av_tx)
;;;
;;; Supports M in {16, 64, 128, 256, 1024} (M input coeffs -> M half-IMDCT or 2*M full-IMDCT
;;; output samples). Uses Stockham auto-sort ping-pong buffers (zero bit-reversal, zero
;;; gather/scatter), fused pre-rotation into the Radix-8/4 base pass, contiguous per-stage
;;; twiddle tables, and contiguous forward post-rotation so the C compiler auto-vectorizes
;;; every stage to AVX2/AVX-512 (x86-64) or NEON (A64).

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun aud-gen-r4-tw (q mult sin-p)
    "Contiguous Radix-4 twiddle table for stage quarter Q: cos/sin(+2*pi*mult*k/(4*Q)), k=0..Q-1."
    (let ((pi2 (* 2d0 3.141592653589793d0))
          (denom (float (* 4 q) 1d0)))
      (loop for k from 0 below q
            for a = (/ (* pi2 mult k) denom)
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

(declaim (type (simple-array single-float (4))   *aud-tw4-1r* *aud-tw4-1i* *aud-tw4-2r* *aud-tw4-2i* *aud-tw4-3r* *aud-tw4-3i*)
         (type (simple-array single-float (8))   *aud-tw8-1r* *aud-tw8-1i* *aud-tw8-2r* *aud-tw8-2i* *aud-tw8-3r* *aud-tw8-3i*)
         (type (simple-array single-float (16))  *aud-tw16-1r* *aud-tw16-1i* *aud-tw16-2r* *aud-tw16-2i* *aud-tw16-3r* *aud-tw16-3i*)
         (type (simple-array single-float (32))  *aud-tw32-1r* *aud-tw32-1i* *aud-tw32-2r* *aud-tw32-2i* *aud-tw32-3r* *aud-tw32-3i*)
         (type (simple-array single-float (128)) *aud-tw128-1r* *aud-tw128-1i* *aud-tw128-2r* *aud-tw128-2i* *aud-tw128-3r* *aud-tw128-3i*)
         (type (simple-array single-float (744)) *aud-mdct-cos* *aud-mdct-sin*)
         (type (simple-array single-float (512)) *aud-fft-re* *aud-fft-im* *aud-fft2-re* *aud-fft2-im*)
         (type (simple-array single-float (516)) *aud-post-re* *aud-post-im*)
         (type (simple-array single-float (2048)) *aud-imdct-in* *aud-imdct-out*))

(defparameter *aud-tw4-1r*   (make-array 4   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 4 1 nil)))
(defparameter *aud-tw4-1i*   (make-array 4   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 4 1 t)))
(defparameter *aud-tw4-2r*   (make-array 4   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 4 2 nil)))
(defparameter *aud-tw4-2i*   (make-array 4   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 4 2 t)))
(defparameter *aud-tw4-3r*   (make-array 4   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 4 3 nil)))
(defparameter *aud-tw4-3i*   (make-array 4   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 4 3 t)))

(defparameter *aud-tw8-1r*   (make-array 8   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 8 1 nil)))
(defparameter *aud-tw8-1i*   (make-array 8   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 8 1 t)))
(defparameter *aud-tw8-2r*   (make-array 8   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 8 2 nil)))
(defparameter *aud-tw8-2i*   (make-array 8   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 8 2 t)))
(defparameter *aud-tw8-3r*   (make-array 8   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 8 3 nil)))
(defparameter *aud-tw8-3i*   (make-array 8   :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 8 3 t)))

(defparameter *aud-tw16-1r*  (make-array 16  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 16 1 nil)))
(defparameter *aud-tw16-1i*  (make-array 16  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 16 1 t)))
(defparameter *aud-tw16-2r*  (make-array 16  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 16 2 nil)))
(defparameter *aud-tw16-2i*  (make-array 16  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 16 2 t)))
(defparameter *aud-tw16-3r*  (make-array 16  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 16 3 nil)))
(defparameter *aud-tw16-3i*  (make-array 16  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 16 3 t)))

(defparameter *aud-tw32-1r*  (make-array 32  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 32 1 nil)))
(defparameter *aud-tw32-1i*  (make-array 32  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 32 1 t)))
(defparameter *aud-tw32-2r*  (make-array 32  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 32 2 nil)))
(defparameter *aud-tw32-2i*  (make-array 32  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 32 2 t)))
(defparameter *aud-tw32-3r*  (make-array 32  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 32 3 nil)))
(defparameter *aud-tw32-3i*  (make-array 32  :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 32 3 t)))

(defparameter *aud-tw128-1r* (make-array 128 :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 128 1 nil)))
(defparameter *aud-tw128-1i* (make-array 128 :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 128 1 t)))
(defparameter *aud-tw128-2r* (make-array 128 :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 128 2 nil)))
(defparameter *aud-tw128-2i* (make-array 128 :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 128 2 t)))
(defparameter *aud-tw128-3r* (make-array 128 :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 128 3 nil)))
(defparameter *aud-tw128-3i* (make-array 128 :element-type 'single-float :initial-contents '#.(aud-gen-r4-tw 128 3 t)))

(defparameter *aud-mdct-cos*
  (make-array 744 :element-type 'single-float :initial-contents '#.(aud-gen-mdct-exp nil)))
(defparameter *aud-mdct-sin*
  (make-array 744 :element-type 'single-float :initial-contents '#.(aud-gen-mdct-exp t)))

(defparameter *aud-fft-re*
  (make-array 512 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-fft-im*
  (make-array 512 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-fft2-re*
  (make-array 512 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-fft2-im*
  (make-array 512 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-post-re*
  (make-array 516 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-post-im*
  (make-array 516 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-imdct-in*
  (make-array 2048 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-imdct-out*
  (make-array 2048 :element-type 'single-float :initial-element 0.0))

(defmacro aud-stockham-prerot (m-len eoff dst-re dst-im)
  "Contiguous MDCT pre-rotation: *AUD-IMDCT-IN*[0..M-1] -> DST-RE/IM[0..M/2-1] (zero gather/xor)."
  (let ((n (/ m-len 2)))
    `(progn
       ;; Pass 1: 100% forward deinterleave; odd elements stored at +1 so (- n i) is affine stride -1
       (dotimes (i ,n)
         (let ((k (ash i 1)))
           (declare (type u32 k))
           (setf (aref *aud-post-re* i)       (aref *aud-imdct-in* k)
                 (aref *aud-post-im* (+ i 1)) (aref *aud-imdct-in* (+ k 1)))))
       ;; Pass 2: 100% contiguous AVX-512/AVX2/NEON complex pre-rotation
       (dotimes (i ,n)
         (let* ((u (aref *aud-post-im* (- ,n i)))
                (v (aref *aud-post-re* i))
                (c (aref *aud-mdct-cos* (+ ,eoff i)))
                (s (aref *aud-mdct-sin* (+ ,eoff i))))
           (declare (type single-float u v c s))
           (setf (aref ,dst-re i) (- (* u c) (* v s))
                 (aref ,dst-im i) (+ (* u s) (* v c))))))))

(defmacro aud-stockham-r4-s1 (mg src-re src-im dst-re dst-im)
  "Stockham s=1 Radix-4 DIT IFFT stage (N = 4*MG, contiguous loads, zero twiddles)."
  `(dotimes (g ,mg)
     (let* ((x0r (aref ,src-re g))               (x0i (aref ,src-im g))
            (x1r (aref ,src-re (+ g ,mg)))       (x1i (aref ,src-im (+ g ,mg)))
            (x2r (aref ,src-re (+ g ,(* 2 mg)))) (x2i (aref ,src-im (+ g ,(* 2 mg))))
            (x3r (aref ,src-re (+ g ,(* 3 mg)))) (x3i (aref ,src-im (+ g ,(* 3 mg))))
            (t0r (+ x0r x2r)) (t0i (+ x0i x2i))
            (t1r (- x0r x2r)) (t1i (- x0i x2i))
            (t2r (+ x1r x3r)) (t2i (+ x1i x3i))
            (t3r (- x1r x3r)) (t3i (- x1i x3i))
            (b (ash g 2)))
       (declare (type u32 b)
                (type single-float x0r x0i x1r x1i x2r x2i x3r x3i
                      t0r t0i t1r t1i t2r t2i t3r t3i))
       (setf (aref ,dst-re b)       (+ t0r t2r)
             (aref ,dst-im b)       (+ t0i t2i)
             (aref ,dst-re (+ b 1)) (- t1r t3i)
             (aref ,dst-im (+ b 1)) (+ t1i t3r)
             (aref ,dst-re (+ b 2)) (- t0r t2r)
             (aref ,dst-im (+ b 2)) (- t0i t2i)
             (aref ,dst-re (+ b 3)) (+ t1r t3i)
             (aref ,dst-im (+ b 3)) (- t1i t3r)))))

(defmacro aud-stockham-r8-s1 (mg src-re src-im dst-re dst-im)
  "Stockham s=1 Radix-8 DIT IFFT stage (N = 8*MG, contiguous loads, 4 muls by sqrt(2)/2)."
  `(let ((sq2 #.(float (/ (sqrt 2d0) 2d0) 1.0)))
     (declare (type single-float sq2))
     (dotimes (g ,mg)
       (let* ((x0r (aref ,src-re g))               (x0i (aref ,src-im g))
              (x4r (aref ,src-re (+ g ,(* 4 mg)))) (x4i (aref ,src-im (+ g ,(* 4 mg))))
              (x2r (aref ,src-re (+ g ,(* 2 mg)))) (x2i (aref ,src-im (+ g ,(* 2 mg))))
              (x6r (aref ,src-re (+ g ,(* 6 mg)))) (x6i (aref ,src-im (+ g ,(* 6 mg))))
              (a0r (+ x0r x4r)) (a0i (+ x0i x4i)) (a1r (- x0r x4r)) (a1i (- x0i x4i))
              (a2r (+ x2r x6r)) (a2i (+ x2i x6i)) (a3r (- x2r x6r)) (a3i (- x2i x6i))
              (p0r (+ a0r a2r)) (p0i (+ a0i a2i)) (p2r (- a0r a2r)) (p2i (- a0i a2i))
              (p1r (- a1r a3i)) (p1i (+ a1i a3r)) (p3r (+ a1r a3i)) (p3i (- a1i a3r))
              (x1r (aref ,src-re (+ g ,mg)))       (x1i (aref ,src-im (+ g ,mg)))
              (x5r (aref ,src-re (+ g ,(* 5 mg)))) (x5i (aref ,src-im (+ g ,(* 5 mg))))
              (x3r (aref ,src-re (+ g ,(* 3 mg)))) (x3i (aref ,src-im (+ g ,(* 3 mg))))
              (x7r (aref ,src-re (+ g ,(* 7 mg)))) (x7i (aref ,src-im (+ g ,(* 7 mg))))
              (b0r (+ x1r x5r)) (b0i (+ x1i x5i)) (b1r (- x1r x5r)) (b1i (- x1i x5i))
              (b2r (+ x3r x7r)) (b2i (+ x3i x7i)) (b3r (- x3r x7r)) (b3i (- x3i x7i))
              (q0r (+ b0r b2r)) (q0i (+ b0i b2i)) (q2r (- b0r b2r)) (q2i (- b0i b2i))
              (q1r (- b1r b3i)) (q1i (+ b1i b3r)) (q3r (+ b1r b3i)) (q3i (- b1i b3r))
              (t1r (* (- q1r q1i) sq2)) (t1i (* (+ q1r q1i) sq2))
              (t2r (- q2i))             (t2i q2r)
              (t3r (* (- (- q3r) q3i) sq2)) (t3i (* (- q3r q3i) sq2))
              (b (ash g 3)))
         (declare (type u32 b)
                  (type single-float
                        x0r x0i x1r x1i x2r x2i x3r x3i x4r x4i x5r x5i x6r x6i x7r x7i
                        a0r a0i a1r a1i a2r a2i a3r a3i p0r p0i p1r p1i p2r p2i p3r p3i
                        b0r b0i b1r b1i b2r b2i b3r b3i q0r q0i q1r q1i q2r q2i q3r q3i
                        t1r t1i t2r t2i t3r t3i))
         (setf (aref ,dst-re b)       (+ p0r q0r)
               (aref ,dst-im b)       (+ p0i q0i)
               (aref ,dst-re (+ b 4)) (- p0r q0r)
               (aref ,dst-im (+ b 4)) (- p0i q0i)
               (aref ,dst-re (+ b 1)) (+ p1r t1r)
               (aref ,dst-im (+ b 1)) (+ p1i t1i)
               (aref ,dst-re (+ b 5)) (- p1r t1r)
               (aref ,dst-im (+ b 5)) (- p1i t1i)
               (aref ,dst-re (+ b 2)) (+ p2r t2r)
               (aref ,dst-im (+ b 2)) (+ p2i t2i)
               (aref ,dst-re (+ b 6)) (- p2r t2r)
               (aref ,dst-im (+ b 6)) (- p2i t2i)
               (aref ,dst-re (+ b 3)) (+ p3r t3r)
               (aref ,dst-im (+ b 3)) (+ p3i t3i)
               (aref ,dst-re (+ b 7)) (- p3r t3r)
               (aref ,dst-im (+ b 7)) (- p3i t3i))))))

(defmacro aud-stockham-r4-stage (s m-groups src-re src-im dst-re dst-im tw1r tw1i tw2r tw2i tw3r tw3i)
  "Contiguous SIMD Stockham Radix-4 DIT IFFT stage: N = 4*S*M-GROUPS, ping-pong SRC -> DST."
  (let* ((q (* m-groups s))
         (q2 (* 2 q))
         (q3 (* 3 q))
         (s2 (* 2 s))
         (s3 (* 3 s))
         (s4 (* 4 s)))
    (if (= m-groups 1)
        `(dotimes (j ,s)
           (let* ((ar (aref ,src-re j))         (ai (aref ,src-im j))
                  (br (aref ,src-re (+ j ,s)))  (bi (aref ,src-im (+ j ,s)))
                  (cr (aref ,src-re (+ j ,s2))) (ci (aref ,src-im (+ j ,s2)))
                  (dr (aref ,src-re (+ j ,s3))) (di (aref ,src-im (+ j ,s3)))
                  (w1r (aref ,tw1r j)) (w1i (aref ,tw1i j))
                  (w2r (aref ,tw2r j)) (w2i (aref ,tw2i j))
                  (w3r (aref ,tw3r j)) (w3i (aref ,tw3i j))
                  (b1r (- (* br w1r) (* bi w1i))) (b1i (+ (* br w1i) (* bi w1r)))
                  (c1r (- (* cr w2r) (* ci w2i))) (c1i (+ (* cr w2i) (* ci w2r)))
                  (d1r (- (* dr w3r) (* di w3i))) (d1i (+ (* dr w3i) (* di w3r)))
                  (t0r (+ ar c1r)) (t0i (+ ai c1i))
                  (t1r (- ar c1r)) (t1i (- ai c1i))
                  (t2r (+ b1r d1r)) (t2i (+ b1i d1i))
                  (t3r (- b1r d1r)) (t3i (- b1i d1i)))
             (declare (type single-float ar ai br bi cr ci dr di
                            w1r w1i w2r w2i w3r w3i b1r b1i c1r c1i d1r d1i
                            t0r t0i t1r t1i t2r t2i t3r t3i))
             (setf (aref ,dst-re j)         (+ t0r t2r)
                   (aref ,dst-im j)         (+ t0i t2i)
                   (aref ,dst-re (+ j ,s))  (- t1r t3i)
                   (aref ,dst-im (+ j ,s))  (+ t1i t3r)
                   (aref ,dst-re (+ j ,s2)) (- t0r t2r)
                   (aref ,dst-im (+ j ,s2)) (- t0i t2i)
                   (aref ,dst-re (+ j ,s3)) (+ t1r t3i)
                   (aref ,dst-im (+ j ,s3)) (- t1i t3r))))
        `(dotimes (g ,m-groups)
           (let ((sbase (* g ,s))
                 (dbase (* g ,s4)))
             (declare (type u32 sbase dbase))
             (dotimes (j ,s)
               (let* ((si0 (+ sbase j))
                      (si1 (+ sbase ,q j))
                      (si2 (+ sbase ,q2 j))
                      (si3 (+ sbase ,q3 j))
                      (di0 (+ dbase j))
                      (di1 (+ dbase ,s j))
                      (di2 (+ dbase ,s2 j))
                      (di3 (+ dbase ,s3 j))
                      (ar (aref ,src-re si0)) (ai (aref ,src-im si0))
                      (br (aref ,src-re si1)) (bi (aref ,src-im si1))
                      (cr (aref ,src-re si2)) (ci (aref ,src-im si2))
                      (dr (aref ,src-re si3)) (di (aref ,src-im si3))
                      (w1r (aref ,tw1r j)) (w1i (aref ,tw1i j))
                      (w2r (aref ,tw2r j)) (w2i (aref ,tw2i j))
                      (w3r (aref ,tw3r j)) (w3i (aref ,tw3i j))
                      (b1r (- (* br w1r) (* bi w1i))) (b1i (+ (* br w1i) (* bi w1r)))
                      (c1r (- (* cr w2r) (* ci w2i))) (c1i (+ (* cr w2i) (* ci w2r)))
                      (d1r (- (* dr w3r) (* di w3i))) (d1i (+ (* dr w3i) (* di w3r)))
                      (t0r (+ ar c1r)) (t0i (+ ai c1i))
                      (t1r (- ar c1r)) (t1i (- ai c1i))
                      (t2r (+ b1r d1r)) (t2i (+ b1i d1i))
                      (t3r (- b1r d1r)) (t3i (- b1i d1i)))
                 (declare (type u32 si0 si1 si2 si3 di0 di1 di2 di3)
                          (type single-float ar ai br bi cr ci dr di
                                w1r w1i w2r w2i w3r w3i b1r b1i c1r c1i d1r d1i
                                t0r t0i t1r t1i t2r t2i t3r t3i))
                 (setf (aref ,dst-re di0) (+ t0r t2r)
                       (aref ,dst-im di0) (+ t0i t2i)
                       (aref ,dst-re di1) (- t1r t3i)
                       (aref ,dst-im di1) (+ t1i t3r)
                       (aref ,dst-re di2) (- t0r t2r)
                       (aref ,dst-im di2) (- t0i t2i)
                       (aref ,dst-re di3) (+ t1r t3i)
                       (aref ,dst-im di3) (- t1i t3r)))))))))

(defmacro define-aud-imdct-half (fn-name m eoff fin-re fin-im &body fft-stages)
  "Define a specialized, zero-bounds-check, Stockham auto-vectorizable M-point half-IMDCT."
  (let ((len2 (/ m 2)))
    `(defun ,fn-name (scale)
       (declare (type single-float scale))
       ,@fft-stages
       ;; Pass 1: 100% forward contiguous post-rotation (stores im shifted by +1 so len2-k never folds to xor)
       (dotimes (k ,len2)
         (let* ((zr (aref ,fin-im k))
                (zi (aref ,fin-re k))
                (er (aref *aud-mdct-sin* (+ ,eoff k)))
                (ei (aref *aud-mdct-cos* (+ ,eoff k))))
           (declare (type single-float zr zi er ei))
           (setf (aref *aud-post-re* k)       (* (- (* zr er) (* zi ei)) scale)
                 (aref *aud-post-im* (+ k 1)) (* (+ (* zr ei) (* zi er)) scale))))
       ;; Pass 2: 100% contiguous interleave (len2 - k is affine stride -1, zero vgatherqps!)
       (dotimes (k ,len2)
         (setf (aref *aud-imdct-out* (ash k 1))       (aref *aud-post-re* k)
               (aref *aud-imdct-out* (+ (ash k 1) 1)) (aref *aud-post-im* (- ,len2 k))))
       nil)))

(defun aud-imdct-half-16 (scale)
  "Straight-line 16-point half-IMDCT (8-pt Radix-8 IFFT, zero loops, 4 trig muls in FFT)."
  (declare (type single-float scale))
  (let* ((c0 (aref *aud-mdct-cos* 0)) (s0 (aref *aud-mdct-sin* 0))
         (c1 (aref *aud-mdct-cos* 1)) (s1 (aref *aud-mdct-sin* 1))
         (c2 (aref *aud-mdct-cos* 2)) (s2 (aref *aud-mdct-sin* 2))
         (c3 (aref *aud-mdct-cos* 3)) (s3 (aref *aud-mdct-sin* 3))
         (c4 (aref *aud-mdct-cos* 4)) (s4 (aref *aud-mdct-sin* 4))
         (c5 (aref *aud-mdct-cos* 5)) (s5 (aref *aud-mdct-sin* 5))
         (c6 (aref *aud-mdct-cos* 6)) (s6 (aref *aud-mdct-sin* 6))
         (c7 (aref *aud-mdct-cos* 7)) (s7 (aref *aud-mdct-sin* 7))
         ;; Pre-rotation directly into binary bit-reversed order: 0, 4, 2, 6, 1, 5, 3, 7
         (u0 (aref *aud-imdct-in* 15)) (v0 (aref *aud-imdct-in* 0))
         (x0r (- (* u0 c0) (* v0 s0))) (x0i (+ (* u0 s0) (* v0 c0)))
         (u4 (aref *aud-imdct-in* 7))  (v4 (aref *aud-imdct-in* 8))
         (x1r (- (* u4 c4) (* v4 s4))) (x1i (+ (* u4 s4) (* v4 c4)))
         (u2 (aref *aud-imdct-in* 11)) (v2 (aref *aud-imdct-in* 4))
         (x2r (- (* u2 c2) (* v2 s2))) (x2i (+ (* u2 s2) (* v2 c2)))
         (u6 (aref *aud-imdct-in* 3))  (v6 (aref *aud-imdct-in* 12))
         (x3r (- (* u6 c6) (* v6 s6))) (x3i (+ (* u6 s6) (* v6 c6)))
         (u1 (aref *aud-imdct-in* 13)) (v1 (aref *aud-imdct-in* 2))
         (x4r (- (* u1 c1) (* v1 s1))) (x4i (+ (* u1 s1) (* v1 c1)))
         (u5 (aref *aud-imdct-in* 5))  (v5 (aref *aud-imdct-in* 10))
         (x5r (- (* u5 c5) (* v5 s5))) (x5i (+ (* u5 s5) (* v5 c5)))
         (u3 (aref *aud-imdct-in* 9))  (v3 (aref *aud-imdct-in* 6))
         (x6r (- (* u3 c3) (* v3 s3))) (x6i (+ (* u3 s3) (* v3 c3)))
         (u7 (aref *aud-imdct-in* 1))  (v7 (aref *aud-imdct-in* 14))
         (x7r (- (* u7 c7) (* v7 s7))) (x7i (+ (* u7 s7) (* v7 c7)))
         ;; Radix-8 IFFT completely in registers
         (a0r (+ x0r x1r)) (a0i (+ x0i x1i)) (a1r (- x0r x1r)) (a1i (- x0i x1i))
         (a2r (+ x2r x3r)) (a2i (+ x2i x3i)) (a3r (- x2r x3r)) (a3i (- x2i x3i))
         (p0r (+ a0r a2r)) (p0i (+ a0i a2i)) (p1r (- a1r a3i)) (p1i (+ a1i a3r))
         (p2r (- a0r a2r)) (p2i (- a0i a2i)) (p3r (+ a1r a3i)) (p3i (- a1i a3r))
         (b0r (+ x4r x5r)) (b0i (+ x4i x5i)) (b1r (- x4r x5r)) (b1i (- x4i x5i))
         (b2r (+ x6r x7r)) (b2i (+ x6i x7i)) (b3r (- x6r x7r)) (b3i (- x6i x7i))
         (q0r (+ b0r b2r)) (q0i (+ b0i b2i)) (q1r (- b1r b3i)) (q1i (+ b1i b3r))
         (q2r (- b0r b2r)) (q2i (- b0i b2i)) (q3r (+ b1r b3i)) (q3i (- b1i b3r))
         (sq2 #.(float (/ (sqrt 2d0) 2d0) 1.0))
         (t1r (* (- q1r q1i) sq2)) (t1i (* (+ q1r q1i) sq2))
         (t2r (- q2i))             (t2i q2r)
         (t3r (* (- (- q3r) q3i) sq2)) (t3i (* (- q3r q3i) sq2))
         (y0r (+ p0r q0r)) (y0i (+ p0i q0i)) (y4r (- p0r q0r)) (y4i (- p0i q0i))
         (y1r (+ p1r t1r)) (y1i (+ p1i t1i)) (y5r (- p1r t1r)) (y5i (- p1i t1i))
         (y2r (+ p2r t2r)) (y2i (+ p2i t2i)) (y6r (- p2r t2r)) (y6i (- p2i t2i))
         (y3r (+ p3r t3r)) (y3i (+ p3i t3i)) (y7r (- p3r t3r)) (y7i (- p3i t3i)))
    (declare (type single-float
                   c0 s0 c1 s1 c2 s2 c3 s3 c4 s4 c5 s5 c6 s6 c7 s7
                   u0 v0 u1 v1 u2 v2 u3 v3 u4 v4 u5 v5 u6 v6 u7 v7
                   x0r x0i x1r x1i x2r x2i x3r x3i x4r x4i x5r x5i x6r x6i x7r x7i
                   a0r a0i a1r a1i a2r a2i a3r a3i p0r p0i p1r p1i p2r p2i p3r p3i
                   b0r b0i b1r b1i b2r b2i b3r b3i q0r q0i q1r q1i q2r q2i q3r q3i
                   sq2 t1r t1i t2r t2i t3r t3i
                   y0r y0i y1r y1i y2r y2i y3r y3i y4r y4i y5r y5i y6r y6i y7r y7i))
    ;; Post-rotation + scale directly from registers (i = 0..3: i0 = 4+i, i1 = 3-i)
    (setf (aref *aud-imdct-out* 6)  (* (- (* y3i s3) (* y3r c3)) scale)
          (aref *aud-imdct-out* 9)  (* (+ (* y3i c3) (* y3r s3)) scale)
          (aref *aud-imdct-out* 8)  (* (- (* y4i s4) (* y4r c4)) scale)
          (aref *aud-imdct-out* 7)  (* (+ (* y4i c4) (* y4r s4)) scale)
          (aref *aud-imdct-out* 4)  (* (- (* y2i s2) (* y2r c2)) scale)
          (aref *aud-imdct-out* 11) (* (+ (* y2i c2) (* y2r s2)) scale)
          (aref *aud-imdct-out* 10) (* (- (* y5i s5) (* y5r c5)) scale)
          (aref *aud-imdct-out* 5)  (* (+ (* y5i c5) (* y5r s5)) scale)
          (aref *aud-imdct-out* 2)  (* (- (* y1i s1) (* y1r c1)) scale)
          (aref *aud-imdct-out* 13) (* (+ (* y1i c1) (* y1r s1)) scale)
          (aref *aud-imdct-out* 12) (* (- (* y6i s6) (* y6r c6)) scale)
          (aref *aud-imdct-out* 3)  (* (+ (* y6i c6) (* y6r s6)) scale)
          (aref *aud-imdct-out* 0)  (* (- (* y0i s0) (* y0r c0)) scale)
          (aref *aud-imdct-out* 15) (* (+ (* y0i c0) (* y0r s0)) scale)
          (aref *aud-imdct-out* 14) (* (- (* y7i s7) (* y7r c7)) scale)
          (aref *aud-imdct-out* 1)  (* (+ (* y7i c7) (* y7r s7)) scale)))
  nil)

(define-aud-imdct-half aud-imdct-half-64 64 8 *aud-fft-re* *aud-fft-im*
  (aud-stockham-prerot 64 8 *aud-fft-re* *aud-fft-im*)
  (aud-stockham-r8-s1 4 *aud-fft-re* *aud-fft-im* *aud-fft2-re* *aud-fft2-im*)
  (aud-stockham-r4-stage 8 1 *aud-fft2-re* *aud-fft2-im* *aud-fft-re* *aud-fft-im*
                         *aud-tw8-1r* *aud-tw8-1i* *aud-tw8-2r* *aud-tw8-2i* *aud-tw8-3r* *aud-tw8-3i*))

(define-aud-imdct-half aud-imdct-half-128 128 40 *aud-fft2-re* *aud-fft2-im*
  (aud-stockham-prerot 128 40 *aud-fft-re* *aud-fft-im*)
  (aud-stockham-r4-s1 16 *aud-fft-re* *aud-fft-im* *aud-fft2-re* *aud-fft2-im*)
  (aud-stockham-r4-stage 4 4 *aud-fft2-re* *aud-fft2-im* *aud-fft-re* *aud-fft-im*
                         *aud-tw4-1r* *aud-tw4-1i* *aud-tw4-2r* *aud-tw4-2i* *aud-tw4-3r* *aud-tw4-3i*)
  (aud-stockham-r4-stage 16 1 *aud-fft-re* *aud-fft-im* *aud-fft2-re* *aud-fft2-im*
                         *aud-tw16-1r* *aud-tw16-1i* *aud-tw16-2r* *aud-tw16-2i* *aud-tw16-3r* *aud-tw16-3i*))

(define-aud-imdct-half aud-imdct-half-256 256 104 *aud-fft2-re* *aud-fft2-im*
  (aud-stockham-prerot 256 104 *aud-fft-re* *aud-fft-im*)
  (aud-stockham-r8-s1 16 *aud-fft-re* *aud-fft-im* *aud-fft2-re* *aud-fft2-im*)
  (aud-stockham-r4-stage 8 4 *aud-fft2-re* *aud-fft2-im* *aud-fft-re* *aud-fft-im*
                         *aud-tw8-1r* *aud-tw8-1i* *aud-tw8-2r* *aud-tw8-2i* *aud-tw8-3r* *aud-tw8-3i*)
  (aud-stockham-r4-stage 32 1 *aud-fft-re* *aud-fft-im* *aud-fft2-re* *aud-fft2-im*
                         *aud-tw32-1r* *aud-tw32-1i* *aud-tw32-2r* *aud-tw32-2i* *aud-tw32-3r* *aud-tw32-3i*))

(define-aud-imdct-half aud-imdct-half-1024 1024 232 *aud-fft-re* *aud-fft-im*
  (aud-stockham-prerot 1024 232 *aud-fft-re* *aud-fft-im*)
  (aud-stockham-r8-s1 64 *aud-fft-re* *aud-fft-im* *aud-fft2-re* *aud-fft2-im*)
  (aud-stockham-r4-stage 8 16 *aud-fft2-re* *aud-fft2-im* *aud-fft-re* *aud-fft-im*
                         *aud-tw8-1r* *aud-tw8-1i* *aud-tw8-2r* *aud-tw8-2i* *aud-tw8-3r* *aud-tw8-3i*)
  (aud-stockham-r4-stage 32 4 *aud-fft-re* *aud-fft-im* *aud-fft2-re* *aud-fft2-im*
                         *aud-tw32-1r* *aud-tw32-1i* *aud-tw32-2r* *aud-tw32-2i* *aud-tw32-3r* *aud-tw32-3i*)
  (aud-stockham-r4-stage 128 1 *aud-fft2-re* *aud-fft2-im* *aud-fft-re* *aud-fft-im*
                         *aud-tw128-1r* *aud-tw128-1i* *aud-tw128-2r* *aud-tw128-2i* *aud-tw128-3r* *aud-tw128-3i*))

(declaim (inline aud-imdct-half))
(defun aud-imdct-half (m scale)
  "Half-length IMDCT matching FFmpeg av_tx(AV_TX_FLOAT_MDCT, inv=1, len=M, scale=SCALE, 0).
   Reads M floats from *AUD-IMDCT-IN*[0..M-1], writes M floats into *AUD-IMDCT-OUT*[0..M-1]."
  (declare (type u32 m) (type single-float scale))
  (case m
    (16   (aud-imdct-half-16 scale))
    (64   (aud-imdct-half-64 scale))
    (128  (aud-imdct-half-128 scale))
    (256  (aud-imdct-half-256 scale))
    (t    (aud-imdct-half-1024 scale)))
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

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun aud-gen-atrac-qmf-win-half (parity)
    (let ((w (aud-gen-atrac-qmf-win)))
      (loop for m from 0 below 24 collect (nth (+ (* m 2) parity) w)))))

(declaim (type (simple-array single-float (64)) *aud-atrac-sf*)
         (type (simple-array single-float (48)) *aud-atrac-qmf-win*)
         (type (simple-array single-float (24)) *aud-atrac-qmf-win-e* *aud-atrac-qmf-win-o*)
         (type (simple-array single-float (16)) *aud-gc3-tab1* *aud-gc3p-tab1*)
         (type (simple-array single-float (31)) *aud-gc3-tab2* *aud-gc3p-tab2*)
         (type (simple-array single-float (1070)) *aud-qmf-tmp*)
         (type (simple-array single-float (544)) *aud-qmf-e* *aud-qmf-o*)
         (type (simple-array single-float (512)) *aud-qmf-s1* *aud-qmf-s2*))

(defparameter *aud-atrac-sf*
  (make-array 64 :element-type 'single-float :initial-contents '#.(aud-gen-atrac-sf)))
(defparameter *aud-atrac-qmf-win*
  (make-array 48 :element-type 'single-float :initial-contents '#.(aud-gen-atrac-qmf-win)))
(defparameter *aud-atrac-qmf-win-e*
  (make-array 24 :element-type 'single-float :initial-contents '#.(aud-gen-atrac-qmf-win-half 0)))
(defparameter *aud-atrac-qmf-win-o*
  (make-array 24 :element-type 'single-float :initial-contents '#.(aud-gen-atrac-qmf-win-half 1)))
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
(defparameter *aud-qmf-e*
  (make-array 544 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-qmf-o*
  (make-array 544 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-qmf-s1*
  (make-array 512 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-qmf-s2*
  (make-array 512 :element-type 'single-float :initial-element 0.0))

(defmacro aud-qmf-sum-range (src ws start count)
  "Balanced-tree sum of COUNT taps starting at START with compile-time literal weights WS."
  (let ((terms (loop for m from start below (+ start count)
                     collect `(* (aref ,src ,(if (= m 0) 'j `(+ j ,m))) ,(nth m ws)))))
    (labels ((reduce-tree (xs)
               (if (null (cdr xs))
                   (car xs)
                   (let ((next nil))
                     (loop while xs do
                       (if (cdr xs)
                           (progn (push `(+ ,(car xs) ,(cadr xs)) next)
                                  (setq xs (cddr xs)))
                           (progn (push (car xs) next)
                                  (setq xs nil))))
                     (reduce-tree (nreverse next))))))
      (reduce-tree terms))))

(defmacro aud-qmf-convolve-24 (src parity dst n-in)
  "Single-pass balanced-tree 24-tap unit-stride FIR convolution with compile-time literal weights:
   DST[j] = sum_{m=0}^{23} SRC[j+m] * win[2*m + parity] (depth 5, zero intermediate array traffic)."
  (let ((ws (aud-gen-atrac-qmf-win-half parity)))
    `(dotimes (j ,n-in)
       (setf (aref ,dst j) (aud-qmf-sum-range ,src ,ws 0 24)))))

(declaim (type (simple-array single-float (256)) *aud-qmf-lo1* *aud-qmf-lo2*))
(defparameter *aud-qmf-lo1* (make-array 256 :element-type 'single-float :initial-element 0.0))
(defparameter *aud-qmf-lo2* (make-array 256 :element-type 'single-float :initial-element 0.0))

(defun aud-atrac-iqmf-split-256-lo ()
  "Stage 1a 48-tap ATRAC QMF core writing directly into *AUD-QMF-LO1*/*AUD-QMF-LO2*."
  (aud-qmf-convolve-24 *aud-qmf-e* 0 *aud-qmf-lo1* 256)
  (aud-qmf-convolve-24 *aud-qmf-o* 1 *aud-qmf-lo2* 256)
  nil)

(defun aud-atrac-iqmf-split-256 ()
  "48-tap ATRAC QMF core for 256 input pairs on *AUD-QMF-E*/*AUD-QMF-O* -> *AUD-QMF-S1*/*AUD-QMF-S2*."
  (aud-qmf-convolve-24 *aud-qmf-e* 0 *aud-qmf-s1* 256)
  (aud-qmf-convolve-24 *aud-qmf-o* 1 *aud-qmf-s2* 256)
  nil)

(defun aud-atrac-iqmf-split-512 ()
  "48-tap ATRAC QMF core for 512 input pairs on *AUD-QMF-E*/*AUD-QMF-O* -> *AUD-QMF-S1*/*AUD-QMF-S2*."
  (aud-qmf-convolve-24 *aud-qmf-e* 0 *aud-qmf-s1* 512)
  (aud-qmf-convolve-24 *aud-qmf-o* 1 *aud-qmf-s2* 512)
  nil)

(defun aud-atrac-iqmf-split (n-in)
  "48-tap ATRAC QMF core on unit-stride *AUD-QMF-E*[0..23+N-IN-1] and *AUD-QMF-O*[0..23+N-IN-1],
   writing odd outputs to *AUD-QMF-S1*[0..N-IN-1] and even outputs to *AUD-QMF-S2*[0..N-IN-1]."
  (declare (type u32 n-in))
  (cond ((= n-in 256) (aud-atrac-iqmf-split-256))
        ((= n-in 512) (aud-atrac-iqmf-split-512))
        (t
         (aud-qmf-convolve-24 *aud-qmf-e* 0 *aud-qmf-s1* n-in)
         (aud-qmf-convolve-24 *aud-qmf-o* 1 *aud-qmf-s2* n-in)))
  nil)

(defun aud-atrac-iqmf-step (n-in out-off)
  "48-tap ATRAC QMF core on *AUD-QMF-TMP*[0..46+2*N-IN-1], writing 2*N-IN samples to *AUD-IMDCT-OUT*[OUT-OFF..]."
  (declare (type u32 n-in out-off))
  (let ((ntot (+ 23 n-in)))
    (declare (type u32 ntot))
    (dotimes (i ntot)
      (setf (aref *aud-qmf-e* i) (aref *aud-qmf-tmp* (* i 2))
            (aref *aud-qmf-o* i) (aref *aud-qmf-tmp* (+ (* i 2) 1)))))
  (aud-atrac-iqmf-split n-in)
  (dotimes (j n-in)
    (setf (aref *aud-imdct-out* (+ out-off (* j 2)))     (aref *aud-qmf-s2* j)
          (aref *aud-imdct-out* (+ out-off (* j 2) 1))   (aref *aud-qmf-s1* j)))
  nil)
