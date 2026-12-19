;;;; celtsyn.lisp - the synthesis of a CELT frame: vectors to samples ([RFC6716] 4.3.5 to 4.3.7).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; After the shapes of the bands (celtpvq.lisp), the decoder:
;;;;
;;;; - fills the blocks of a transient frame that got no pulse with noise
;;;;   (anti-collapse, 4.3.5);
;;;; - gives each band its energy (denormalization, 4.3.6): the shape times
;;;;   2^(E/2), with E the band's log energy and its mean (eMeans), the
;;;;   signal in Q12 (SIG_SHIFT);
;;;; - transforms each channel with the inverse MDCT (4.3.7): one of N
;;;;   bins, or 2^LM of 120 bins in a transient frame, each an FFT of N/4
;;;;   points between a rotation before and after, then the window of 120
;;;;   samples and the overlap-add with the frame before;
;;;; - applies the post-filter (4.3.7.1), a comb filter of the pitch period
;;;;   with three taps, cross-faded over the first 120 samples from the
;;;;   filter of the frame before (the square of the window);
;;;; - applies the de-emphasis (4.3.7.2), y(n) = x(n) + alpha_p*y(n-1) with
;;;;   alpha_p = 27853/32768, keeps every Nth sample for an output rate of
;;;;   48 kHz / N, and rounds and saturates each to 16 bits.
;;;;
;;;; The fixed-point forms are those of the reference: each product is a
;;;; primitive of fixq.lisp. The decoder keeps 2048 samples of each channel
;;;; (decode_mem) for the post-filter's history, with the overlap of the
;;;; next frame after them, and the de-emphasis memory.
;;;;
;;;; The reference is anti_collapse and denormalise_bands of celt/bands.c,
;;;; log2Amp of celt/quant_bands.c (with the cap of [RFC8251] 8),
;;;; clt_mdct_backward of celt/mdct.c, opus_ifft and ki_bfly2, ki_bfly3,
;;;; ki_bfly4 and ki_bfly5 of celt/kiss_fft.c, and compute_inv_mdcts,
;;;; comb_filter and deemphasis of celt/celt.c, in Appendix A. The FFT
;;;; factors are those of fft_state48000_960_0 to _3 in
;;;; celt/static_modes_fixed.h.

(in-package :lib.opus)

(defconstant celt-overlap 120)
(defconstant decode-buffer-size 2048)        ; DECODE_BUFFER_SIZE
(defconstant celt-max-period 1024)           ; MAX_PERIOD
(defconstant combfilter-minperiod 15)        ; COMBFILTER_MINPERIOD
(defconstant decode-mem-ch (+ 2048 120))     ; the samples kept for each channel

(defmacro window (i) `(aref *celt-s16* (+ celt-window120 ,i)))

;;; ---- anti-collapse and denormalization (4.3.5, 4.3.6) -------------------------------------

(defun celt-anti-collapse (cl c lm n start end seed)
  "anti_collapse: noise in each block of the bands START to END that got no pulse in a transient frame (its
   collapse mask), at a level from the energy of the two frames before, then the band renormalized; N the bins
   of a channel, SEED the generator's state"
  (declare (type celt cl) (type (integer 1 2) c) (type (integer 0 3) lm) (type (signed-byte 32) n)
           (type (integer 0 21) start end) (type (unsigned-byte 32) seed))
  (let ((log-e (cl-old-band-e cl)) (prev1 (cl-old-log-e cl)) (prev2 (cl-old-log-e2 cl)))
    (loop for i from start below end do
      (let* ((n0 (- (ebands (+ i 1)) (ebands i)))
             (depth (truncate (+ 1 (aref (cl-pulses cl) i)) (ash n0 lm)))      ; in eighths of a bit
             (thresh (fit s16 (mult16-32-q15 16384 (min 32767 (ash (celt-exp2 (- (shl16 depth (- 10 bitres)))) -1)))))
             (t0 (ash n0 lm)) (shift (ash (celt-ilog2 t0) -1))
             (sqrt-1 (celt-rsqrt-norm (shl32 t0 (* 2 (- 7 shift))))))
        (declare (type (signed-byte 32) n0 depth t0 shift) (type s16 thresh sqrt-1))
        (dotimes (ch c)
          (let* ((p1 (aref prev1 (+ (* ch celt-nb-ebands) i))) (p2 (aref prev2 (+ (* ch celt-nb-ebands) i)))
                 (ediff 0) (r 0) (renormalize 0)
                 (x (+ nrm-x (* ch n) (ash (ebands i) lm))))
            (declare (type s16 p1 p2) (type (signed-byte 32) ediff r x) (type bit renormalize))
            (when (= c 1)
              (setq p1 (max p1 (aref prev1 (+ celt-nb-ebands i))) p2 (max p2 (aref prev2 (+ celt-nb-ebands i)))))
            (setq ediff (max 0 (- (aref log-e (+ (* ch celt-nb-ebands) i)) (min p1 p2))))
            (setq r (if (< ediff 16384) (* 2 (min 16383 (ash (celt-exp2 (- ediff)) -1))) 0))
            (when (= lm 3) (setq r (mult16-16-q14 23170 (min 23169 r))))
            (setq r (ash (min thresh r) -1))
            (setq r (ash (mult16-16-q15 sqrt-1 r) (- shift)))
            (dotimes (k (ash 1 lm))
              (when (= (logand (aref (cl-collapse cl) (+ (* i c) ch)) (ash 1 k)) 0)
                (dotimes (j n0)
                  (setq seed (celt-lcg-rand seed))
                  (setf (nrm cl (+ x (ash j lm) k)) (fit s16 (if (/= (logand seed #x8000) 0) r (- r)))))
                (setq renormalize 1)))
            (when (= renormalize 1) (celt-renormalise cl x (ash n0 lm) 32767))))))))

(defun celt-log2-amp (cl start end c bg)
  "log2Amp: the amplitude of each band (Q14 in a 32-bit word) from its log energy (of the background when BG is 1)
   and its mean, into BAND-E"
  (declare (type celt cl) (type (integer 0 21) start end) (type (integer 1 2) c) (type (unsigned-byte 1) bg))
  (let ((old (if (= bg 1) (cl-background-log-e cl) (cl-old-band-e cl))) (band-e (cl-band-e cl)))
    (dotimes (ch c)
      (dotimes (i celt-nb-ebands)
        (let ((k (+ (* ch celt-nb-ebands) i)))
          (setf (aref band-e k)
                (if (and (>= i start) (< i end))
                    ;; [RFC8251] 8 caps lg at 32 in Q16, above any 16-bit value
                    (let ((lg (add16 (aref old k) (shl16 (aref *celt-s8* (+ celt-emeans i)) 6))))
                      (pshr32 (celt-exp2 lg) 4))
                    0)))))))

(defun celt-denormalise (cl end c m n)
  "denormalise_bands: each bin of the bands below END times the amplitude of its band, into FREQ, Q12; the bins
   above END are 0"
  (declare (type celt cl) (type (integer 0 21) end) (type (integer 1 2) c)
           (type (integer 1 8) m) (type (integer 0 1920) n))
  (let ((freq (cl-freq cl)) (band-e (cl-band-e cl)) (nrm-a (cl-nrm cl)))
    (dotimes (ch c)
      (let ((ch-off (* ch n)) (ch-eb (* ch celt-nb-ebands)))
        (declare (type (integer 0 1920) ch-off) (type (integer 0 42) ch-eb))
        (dotimes (i end)
          (let ((g (ash (aref band-e (+ ch-eb i)) -1))
                (j0 (* m (ebands i)))
                (j1 (* m (ebands (+ i 1)))))
            (declare (type s32 g) (type (integer 0 1920) j0 j1))
            (do ((j j0 (+ j 1))) ((>= j j1))
              (declare (type (integer 0 1920) j))
              (let ((idx (+ ch-off j)))
                (declare (type (integer 0 1920) idx))
                (setf (aref freq idx) (shl32 (mult16-32-q15 (aref nrm-a (+ nrm-x idx)) g) 2))))))
        (do ((j (* m (ebands end)) (+ j 1))) ((>= j n))
          (declare (type (integer 0 1920) j))
          (setf (aref freq (+ ch-off j)) 0))))))

;;; ---- the FFT (4.3.7, kiss_fft.c) ---------------------------------------------------------
;;;
;;; The FFT works in place on FFT-F, a complex value as two words (re, im), from FFT-F2 in the order of
;;; the bit reversal. The twiddles are fft_twiddles48000_960 (re, im in Q15); an FFT of 480 >> SHIFT
;;; points takes every 2^SHIFT-th one.

(declaim (type (simple-array (signed-byte 16) (40)) *celt-fft-factors*))
(defparameter *celt-fft-factors*   ; the radix and the remaining size of each stage, for SHIFT 0 to 3
  (make-array 40 :element-type '(signed-byte 16)
                 :initial-contents '(4 120 4 30 2 15 3 5 5 1
                                     4 60 4 15 3 5 5 1 0 0
                                     4 30 2 15 3 5 5 1 0 0
                                     4 15 3 5 5 1 0 0 0 0)))

(defmacro tw-r (k) `(aref *celt-s16* (+ celt-fft-twiddles48000-960 (* 2 ,k))))
(defmacro tw-i (k) `(aref *celt-s16* (+ celt-fft-twiddles48000-960 (* 2 ,k) 1)))
(defmacro fr (cl k) `(aref (cl-fft-f ,cl) (* 2 ,k)))
(defmacro fi (cl k) `(aref (cl-fft-f ,cl) (+ (* 2 ,k) 1)))

(defun s-mul (a b)
  "S_MUL: a 32-bit value A times a Q15 twiddle B"
  (declare (type s32 a) (type s16 b))
  (mult16-32-q15 b a))

(defun cmulc-r (ar ai br bi)
  "C_MULC, the real part: a times the conjugate of b"
  (declare (type s32 ar ai) (type s16 br bi))
  (add32 (s-mul ar br) (s-mul ai bi)))

(defun cmulc-i (ar ai br bi)
  "C_MULC, the imaginary part"
  (declare (type s32 ar ai) (type s16 br bi))
  (sub32 (s-mul ai br) (s-mul ar bi)))

(defun ki-bfly2 (cl fstride m nn mm)
  "ki_bfly2: the butterflies of radix 2 of a stage, NN groups MM apart, each of 2 x M values"
  (declare (type celt cl) (type (integer 0 512) fstride m nn mm))
  (let ((f (cl-fft-f cl)) (tws *celt-s16*))
    (dotimes (i nn)
      (let ((base (* i mm)))
        (declare (type (integer 0 1024) base))
        (dotimes (j m)
          (let* ((a (+ base j)) (b (+ a m))
                 (a2 (ash a 1)) (b2 (ash b 1))
                 (tw (+ celt-fft-twiddles48000-960 (ash (* j fstride) 1)))
                 (ar (aref f a2)) (ai (aref f (+ a2 1)))
                 (br (aref f b2)) (bi (aref f (+ b2 1)))
                 (wr (aref tws tw)) (wi (aref tws (+ tw 1)))
                 (tr (add32 (mult16-32-q15 wr br) (mult16-32-q15 wi bi)))
                 (ti (sub32 (mult16-32-q15 wr bi) (mult16-32-q15 wi br))))
            (declare (type (integer 0 1024) a b a2 b2) (type (integer 0 4096) tw)
                     (type s32 ar ai br bi tr ti) (type s16 wr wi))
            (setf (aref f b2) (sub32 ar tr) (aref f (+ b2 1)) (sub32 ai ti)
                  (aref f a2) (add32 ar tr) (aref f (+ a2 1)) (add32 ai ti))))))))

(defun ki-bfly4 (cl fstride m nn mm)
  "ki_bfly4: the butterflies of radix 4 of a stage"
  (declare (type celt cl) (type (integer 0 512) fstride m nn mm))
  (let ((f (cl-fft-f cl)) (tws *celt-s16*) (m2 (ash m 1)) (m3 (* 3 m)))
    (declare (type (integer 0 1024) m2 m3))
    (dotimes (i nn)
      (let ((base (* i mm)))
        (declare (type (integer 0 1024) base))
        (dotimes (j m)
          (let* ((f0 (+ base j)) (f1 (+ f0 m)) (f2 (+ f0 m2)) (f3 (+ f0 m3))
                 (i0 (ash f0 1)) (i1 (ash f1 1)) (i2 (ash f2 1)) (i3 (ash f3 1))
                 (t1 (+ celt-fft-twiddles48000-960 (ash (* j fstride) 1)))
                 (t2 (+ celt-fft-twiddles48000-960 (ash (* j fstride) 2)))
                 (t3 (+ celt-fft-twiddles48000-960 (ash (* 3 j fstride) 1)))
                 (r0 (aref f i0)) (im0 (aref f (+ i0 1)))
                 (r1 (aref f i1)) (im1 (aref f (+ i1 1)))
                 (r2 (aref f i2)) (im2 (aref f (+ i2 1)))
                 (r3 (aref f i3)) (im3 (aref f (+ i3 1)))
                 (w1r (aref tws t1)) (w1i (aref tws (+ t1 1)))
                 (w2r (aref tws t2)) (w2i (aref tws (+ t2 1)))
                 (w3r (aref tws t3)) (w3i (aref tws (+ t3 1)))
                 (s0r (add32 (mult16-32-q15 w1r r1) (mult16-32-q15 w1i im1)))
                 (s0i (sub32 (mult16-32-q15 w1r im1) (mult16-32-q15 w1i r1)))
                 (s1r (add32 (mult16-32-q15 w2r r2) (mult16-32-q15 w2i im2)))
                 (s1i (sub32 (mult16-32-q15 w2r im2) (mult16-32-q15 w2i r2)))
                 (s2r (add32 (mult16-32-q15 w3r r3) (mult16-32-q15 w3i im3)))
                 (s2i (sub32 (mult16-32-q15 w3r im3) (mult16-32-q15 w3i r3)))
                 (s5r (sub32 r0 s1r)) (s5i (sub32 im0 s1i))
                 (r0p (add32 r0 s1r)) (im0p (add32 im0 s1i))
                 (s3r (add32 s0r s2r)) (s3i (add32 s0i s2i))
                 (s4r (sub32 s0r s2r)) (s4i (sub32 s0i s2i)))
            (declare (type (integer 0 1024) f0 f1 f2 f3 i0 i1 i2 i3)
                     (type (integer 0 4096) t1 t2 t3)
                     (type s16 w1r w1i w2r w2i w3r w3i)
                     (type s32 r0 im0 r1 im1 r2 im2 r3 im3 s0r s0i s1r s1i s2r s2i s5r s5i r0p im0p s3r s3i s4r s4i))
            (setf (aref f i2) (sub32 r0p s3r) (aref f (+ i2 1)) (sub32 im0p s3i)
                  (aref f i0) (add32 r0p s3r) (aref f (+ i0 1)) (add32 im0p s3i)
                  (aref f i1) (sub32 s5r s4i) (aref f (+ i1 1)) (add32 s5i s4r)
                  (aref f i3) (add32 s5r s4i) (aref f (+ i3 1)) (sub32 s5i s4r))))))))

(defun ki-bfly3 (cl fstride m nn mm)
  "ki_bfly3: the butterflies of radix 3 of a stage"
  (declare (type celt cl) (type (integer 0 512) fstride m nn mm))
  (let ((f (cl-fft-f cl)) (tws *celt-s16*) (m2 (ash m 1)) (epi3i (- (tw-i (* fstride m)))))
    (declare (type (integer 0 1024) m2) (type s16 epi3i))
    (dotimes (i nn)
      (let ((base (* i mm)))
        (declare (type (integer 0 1024) base))
        (dotimes (j m)
          (let* ((f0 (+ base j)) (f1 (+ f0 m)) (f2 (+ f0 m2))
                 (i0 (ash f0 1)) (i1 (ash f1 1)) (i2 (ash f2 1))
                 (t1 (+ celt-fft-twiddles48000-960 (ash (* j fstride) 1)))
                 (t2 (+ celt-fft-twiddles48000-960 (ash (* j fstride) 2)))
                 (r0 (aref f i0)) (im0 (aref f (+ i0 1)))
                 (r1 (aref f i1)) (im1 (aref f (+ i1 1)))
                 (r2 (aref f i2)) (im2 (aref f (+ i2 1)))
                 (w1r (aref tws t1)) (w1i (aref tws (+ t1 1)))
                 (w2r (aref tws t2)) (w2i (aref tws (+ t2 1)))
                 (s1r (add32 (mult16-32-q15 w1r r1) (mult16-32-q15 w1i im1)))
                 (s1i (sub32 (mult16-32-q15 w1r im1) (mult16-32-q15 w1i r1)))
                 (s2r (add32 (mult16-32-q15 w2r r2) (mult16-32-q15 w2i im2)))
                 (s2i (sub32 (mult16-32-q15 w2r im2) (mult16-32-q15 w2i r2)))
                 (s3r (add32 s1r s2r)) (s3i (add32 s1i s2i))
                 (s0r (mult16-32-q15 epi3i (sub32 s1r s2r)))
                 (s0i (mult16-32-q15 epi3i (sub32 s1i s2i)))
                 (m1r (sub32 r0 (ash s3r -1))) (m1i (sub32 im0 (ash s3i -1))))
            (declare (type (integer 0 1024) f0 f1 f2 i0 i1 i2) (type (integer 0 4096) t1 t2)
                     (type s16 w1r w1i w2r w2i)
                     (type s32 r0 im0 r1 im1 r2 im2 s1r s1i s2r s2i s3r s3i s0r s0i m1r m1i))
            (setf (aref f i0) (add32 r0 s3r) (aref f (+ i0 1)) (add32 im0 s3i)
                  (aref f i2) (add32 m1r s0i) (aref f (+ i2 1)) (sub32 m1i s0r)
                  (aref f i1) (sub32 m1r s0i) (aref f (+ i1 1)) (add32 m1i s0r))))))))

(defun ki-bfly5 (cl fstride m nn mm)
  "ki_bfly5: the butterflies of radix 5 of a stage"
  (declare (type celt cl) (type (integer 0 512) fstride m nn mm))
  (let ((f (cl-fft-f cl)) (tws *celt-s16*) (m2 (ash m 1)) (m3 (* 3 m)) (m4 (ash m 2))
        (yar (tw-r (* fstride m))) (yai (tw-i (* fstride m)))
        (ybr (tw-r (* fstride 2 m))) (ybi (tw-i (* fstride 2 m))))
    (declare (type (integer 0 1024) m2 m3 m4) (type s16 yar yai ybr ybi))
    (dotimes (i nn)
      (let ((base (* i mm)))
        (declare (type (integer 0 1024) base))
        (dotimes (u m)
          (let* ((f0 (+ base u)) (f1 (+ f0 m)) (f2 (+ f0 m2)) (f3 (+ f0 m3)) (f4 (+ f0 m4))
                 (i0 (ash f0 1)) (i1 (ash f1 1)) (i2 (ash f2 1)) (i3 (ash f3 1)) (i4 (ash f4 1))
                 (uf (* u fstride))
                 (t1 (+ celt-fft-twiddles48000-960 (ash uf 1)))
                 (t2 (+ celt-fft-twiddles48000-960 (ash uf 2)))
                 (t3 (+ celt-fft-twiddles48000-960 (ash (* 3 uf) 1)))
                 (t4 (+ celt-fft-twiddles48000-960 (ash uf 3)))
                 (s0r (aref f i0)) (s0i (aref f (+ i0 1)))
                 (r1 (aref f i1)) (im1 (aref f (+ i1 1)))
                 (r2 (aref f i2)) (im2 (aref f (+ i2 1)))
                 (r3 (aref f i3)) (im3 (aref f (+ i3 1)))
                 (r4 (aref f i4)) (im4 (aref f (+ i4 1)))
                 (w1r (aref tws t1)) (w1i (aref tws (+ t1 1)))
                 (w2r (aref tws t2)) (w2i (aref tws (+ t2 1)))
                 (w3r (aref tws t3)) (w3i (aref tws (+ t3 1)))
                 (w4r (aref tws t4)) (w4i (aref tws (+ t4 1)))
                 (s1r (add32 (mult16-32-q15 w1r r1) (mult16-32-q15 w1i im1)))
                 (s1i (sub32 (mult16-32-q15 w1r im1) (mult16-32-q15 w1i r1)))
                 (s2r (add32 (mult16-32-q15 w2r r2) (mult16-32-q15 w2i im2)))
                 (s2i (sub32 (mult16-32-q15 w2r im2) (mult16-32-q15 w2i r2)))
                 (s3r (add32 (mult16-32-q15 w3r r3) (mult16-32-q15 w3i im3)))
                 (s3i (sub32 (mult16-32-q15 w3r im3) (mult16-32-q15 w3i r3)))
                 (s4r (add32 (mult16-32-q15 w4r r4) (mult16-32-q15 w4i im4)))
                 (s4i (sub32 (mult16-32-q15 w4r im4) (mult16-32-q15 w4i r4)))
                 (s7r (add32 s1r s4r)) (s7i (add32 s1i s4i))
                 (s10r (sub32 s1r s4r)) (s10i (sub32 s1i s4i))
                 (s8r (add32 s2r s3r)) (s8i (add32 s2i s3i))
                 (s9r (sub32 s2r s3r)) (s9i (sub32 s2i s3i))
                 (s5r (fit s32 (+ s0r (mult16-32-q15 yar s7r) (mult16-32-q15 ybr s8r))))
                 (s5i (fit s32 (+ s0i (mult16-32-q15 yar s7i) (mult16-32-q15 ybr s8i))))
                 (s6r (fit s32 (- (- (mult16-32-q15 yai s10i)) (mult16-32-q15 ybi s9i))))
                 (s6i (fit s32 (+ (mult16-32-q15 yai s10r) (mult16-32-q15 ybi s9r))))
                 (s11r (fit s32 (+ s0r (mult16-32-q15 ybr s7r) (mult16-32-q15 yar s8r))))
                 (s11i (fit s32 (+ s0i (mult16-32-q15 ybr s7i) (mult16-32-q15 yar s8i))))
                 (s12r (fit s32 (- (mult16-32-q15 ybi s10i) (mult16-32-q15 yai s9i))))
                 (s12i (fit s32 (+ (- (mult16-32-q15 ybi s10r)) (mult16-32-q15 yai s9r)))))
            (declare (type (integer 0 1024) f0 f1 f2 f3 f4 i0 i1 i2 i3 i4 uf)
                     (type (integer 0 4096) t1 t2 t3 t4)
                     (type s16 w1r w1i w2r w2i w3r w3i w4r w4i)
                     (type s32 s0r s0i r1 im1 r2 im2 r3 im3 r4 im4 s1r s1i s2r s2i s3r s3i s4r s4i
                            s5r s5i s6r s6i s7r s7i s8r s8i s9r s9i s10r s10i s11r s11i s12r s12i))
            (setf (aref f i0) (fit s32 (+ s0r s7r s8r)) (aref f (+ i0 1)) (fit s32 (+ s0i s7i s8i))
                  (aref f i1) (sub32 s5r s6r) (aref f (+ i1 1)) (sub32 s5i s6i)
                  (aref f i4) (add32 s5r s6r) (aref f (+ i4 1)) (add32 s5i s6i)
                  (aref f i2) (add32 s11r s12r) (aref f (+ i2 1)) (add32 s11i s12i)
                  (aref f i3) (sub32 s11r s12r) (aref f (+ i3 1)) (sub32 s11i s12i))))))))

(defun celt-ifft (cl shift)
  "opus_ifft: the inverse FFT of 480 >> SHIFT points from FFT-F2 into FFT-F, with no scaling"
  (declare (type celt cl) (type (integer 0 3) shift))
  (let* ((nfft (ldb (byte 9 0) (ldb (byte 16 shift) 480)))
         (rev (case shift (0 celt-fft-bitrev480) (1 celt-fft-bitrev240) (2 celt-fft-bitrev120) (t celt-fft-bitrev60)))
         (fac (* 10 shift)) (f (cl-fft-f cl)) (f2 (cl-fft-f2 cl)) (stages 0))
    (declare (type (integer 0 512) nfft) (type (integer 0 4096) rev) (type (integer 0 40) fac stages))
    (dotimes (i nfft)
      (let ((k (aref *celt-s16* (+ rev i))))
        (setf (aref f (ash k 1)) (aref f2 (ash i 1))
              (aref f (+ (ash k 1) 1)) (aref f2 (+ (ash i 1) 1)))))
    ;; the stages run from the last factor to the first; stage I has the stride of the radixes before it
    (loop (setq stages (+ stages 1))
          (when (= (aref *celt-fft-factors* (+ fac (* 2 stages) -1)) 1) (return)))
    (do ((i (- stages 1) (- i 1))) ((< i 0))
      (declare (type (integer -1 16) i))
      (let ((m (aref *celt-fft-factors* (+ fac (ash i 1) 1)))
            (m2 (if (/= i 0) (aref *celt-fft-factors* (+ fac (ash i 1) -1)) 1))
            (fstride 1))
        (declare (type (integer 0 512) m m2 fstride))
        (dotimes (j i) (setq fstride (* fstride (aref *celt-fft-factors* (+ fac (ash j 1))))))
        (let ((fs (ldb (byte 9 0) (ash fstride shift))))
          (declare (type (integer 0 512) fs))
          (case (aref *celt-fft-factors* (+ fac (ash i 1)))
            (2 (ki-bfly2 cl fs m fstride m2))
            (4 (ki-bfly4 cl fs m fstride m2))
            (3 (ki-bfly3 cl fs m fstride m2))
            (t (ki-bfly5 cl fs m fstride m2))))))))

;;; ---- the inverse MDCT (4.3.7, mdct.c) -----------------------------------------------------

(defmacro trig (k) `(aref *celt-s16* (+ celt-mdct-twiddles960 ,k)))

(defun celt-mdct-backward (cl in out shift stride)
  "clt_mdct_backward: the inverse MDCT of 1920 >> SHIFT points of the bins at IN of FREQ (STRIDE apart), windowed
   and added at OUT of IMDCT-X: N/2 + 120 samples, the first 120 added to what is there"
  (declare (type celt cl) (type (integer 0 2048) in out) (type (integer 1 8) stride) (type (integer 0 3) shift))
  (let* ((n (ldb (byte 11 0) (ldb (byte 16 shift) 1920))) (n2 (ash n -1)) (n4 (ash n -2))
         (sine (truncate (+ 25736 n2) n))                ; QCONST16(0.7853981f, 15): sin(x) ~= x
         (freq (cl-freq cl)) (f (cl-fft-f cl)) (f2 (cl-fft-f2 cl)) (x (cl-imdct-x cl))
         (in-end (+ in (* stride (- n2 1)))) (s2 (ash stride 1)))
    (declare (type (integer 0 2048) n n2 n4 in-end s2) (type s16 sine))
    ;; the rotation before the FFT
    (dotimes (i n4)
      (let* ((off (* i s2))
             (x1 (aref freq (+ in off)))
             (x2 (aref freq (- in-end off)))
             (ta (trig (ash i shift))) (tb (trig (ash (- n4 i) shift)))
             (yr (add32 (- (mult16-32-q15 ta x2)) (mult16-32-q15 tb x1)))
             (yi (sub32 (- (mult16-32-q15 tb x2)) (mult16-32-q15 ta x1)))
             (i2 (ash i 1)))
        (declare (type (integer 0 4096) off i2) (type s16 ta tb) (type s32 x1 x2 yr yi))
        (setf (aref f2 i2) (sub32 yr (mult16-32-q15 sine yi))
              (aref f2 (+ i2 1)) (add32 yi (mult16-32-q15 sine yr)))))
    (celt-ifft cl shift)
    ;; the rotation after it
    (dotimes (i n4)
      (let* ((i2 (ash i 1))
             (re (aref f i2)) (im (aref f (+ i2 1)))
             (ta (trig (ash i shift))) (tb (trig (ash (- n4 i) shift)))
             (yr (sub32 (mult16-32-q15 ta re) (mult16-32-q15 tb im)))
             (yi (add32 (mult16-32-q15 ta im) (mult16-32-q15 tb re))))
        (declare (type (integer 0 1024) i2) (type s16 ta tb) (type s32 re im yr yi))
        (setf (aref f i2) (sub32 yr (mult16-32-q15 sine yi))
              (aref f (+ i2 1)) (add32 yi (mult16-32-q15 sine yr)))))
    ;; the middle of the window in order
    (dotimes (i n4)
      (let ((i2 (ash i 1)))
        (declare (type (integer 0 1024) i2))
        (setf (aref f2 i2) (fit s32 (- (aref f i2)))
              (aref f2 (+ i2 1)) (aref f (- n2 1 i2)))))
    ;; mirrored on both sides for the TDAC, windowed over the overlap (split into branch-free copy + overlap)
    (let* ((o (- out (ash (- n2 celt-overlap) -1))) (h (ash celt-overlap -1)) (mid (- n4 h)))
      (declare (type (signed-byte 32) o) (type (integer 0 512) h mid))
      (dotimes (i mid)
        (setf (aref x (+ o n2 -1 (- i))) (aref f2 (- n4 1 i))))
      (dotimes (w h)
        (let* ((x1 (aref f2 (- h 1 w)))
               (p0 (+ o mid w))
               (p1 (+ o n2 -1 (- mid) (- w))))
          (declare (type s32 x1) (type (signed-byte 32) p0 p1))
          (setf (aref x p0) (sub32 (aref x p0) (mult16-32-q15 (window w) x1))
                (aref x p1) (add32 (aref x p1) (mult16-32-q15 (window (- celt-overlap 1 w)) x1)))))
      (dotimes (i mid)
        (setf (aref x (+ o n2 i)) (aref f2 (+ n4 i))))
      (dotimes (w h)
        (let ((x2 (aref f2 (+ n4 mid w))))
          (declare (type s32 x2))
          (setf (aref x (+ o n -1 (- mid) (- w))) (mult16-32-q15 (window w) x2)
                (aref x (+ o n2 mid w)) (mult16-32-q15 (window (- celt-overlap 1 w)) x2)))))))

(defun celt-inv-mdcts (cl short-blocks cc lm)
  "compute_inv_mdcts: the inverse MDCT of each channel's bins in FREQ, one long or SHORT-BLOCKS short ones, with
   the overlap of the frame before added, into the last N samples of each channel's DECODE-MEM"
  (declare (type celt cl) (type (integer 0 8) short-blocks) (type (integer 1 2) cc) (type (integer 0 3) lm))
  (let* ((n (ash celt-short-mdct-size lm)) (mem (cl-decode-mem cl)) (x (cl-imdct-x cl))
         (n2 (if (> short-blocks 0) celt-short-mdct-size n)) (bb (if (> short-blocks 0) short-blocks 1)))
    (declare (type (signed-byte 32) n n2 bb))
    (dotimes (c cc)
      (let ((out (- (+ (* c decode-mem-ch) decode-buffer-size) n))
            (ovl (+ (* c decode-mem-ch) decode-buffer-size)))
        (declare (type (signed-byte 32) out ovl))
        (dotimes (j celt-overlap) (setf (aref x j) 0))
        (dotimes (b bb)
          (celt-mdct-backward cl (+ b (* c n2 bb)) (* n2 b) (if (> short-blocks 0) celt-max-lm (- celt-max-lm lm)) bb))
        (dotimes (j n)
          (setf (aref mem (+ out j)) (if (< j celt-overlap) (add32 (aref x j) (aref mem (+ ovl j))) (aref x j))))
        (dotimes (j celt-overlap) (setf (aref mem (+ ovl j)) (aref x (+ n j))))))))

;;; ---- the post-filter and the de-emphasis (4.3.7.1, 4.3.7.2) ---------------------------------

(declaim (type (simple-array (signed-byte 16) (9)) *comb-gains*))
(defparameter *comb-gains*          ; the taps of each tapset, Q15: 0.3066406250, 0.2170410156, 0.1296386719 ...
  (make-array 9 :element-type '(signed-byte 16) :initial-contents '(10048 7112 4248 15200 8784 0 26208 3280 0)))

(defun celt-comb-filter (cl y t0 t1 n g0 g1 tapset0 tapset1)
  "comb_filter: the post-filter in place on the N samples at Y of DECODE-MEM, the filter of the period T1, the gain
   G1 and TAPSET1, cross-faded over the first 120 samples from that of T0, G0 and TAPSET0"
  (declare (type celt cl) (type (signed-byte 32) y t0 t1 n) (type s16 g0 g1) (type (integer 0 2) tapset0 tapset1))
  (when (and (= g0 0) (= g1 0)) (return-from celt-comb-filter nil))
  (let* ((x (cl-decode-mem cl))
         (g00 (fit s16 (mult16-16-q15 g0 (aref *comb-gains* (* 3 tapset0)))))
         (g01 (fit s16 (mult16-16-q15 g0 (aref *comb-gains* (+ (* 3 tapset0) 1)))))
         (g02 (fit s16 (mult16-16-q15 g0 (aref *comb-gains* (+ (* 3 tapset0) 2)))))
         (g10 (fit s16 (mult16-16-q15 g1 (aref *comb-gains* (* 3 tapset1)))))
         (g11 (fit s16 (mult16-16-q15 g1 (aref *comb-gains* (+ (* 3 tapset1) 1)))))
         (g12 (fit s16 (mult16-16-q15 g1 (aref *comb-gains* (+ (* 3 tapset1) 2))))))
    (declare (type s16 g00 g01 g02 g10 g11 g12))
    (dotimes (i (min n celt-overlap))
      (let* ((w (window i)) (f (fit s16 (mult16-16-q15 w w))) (nf (- 32767 f)) (k (+ y i))
             (ng00 (fit s16 (mult16-16-q15 nf g00)))
             (ng01 (fit s16 (mult16-16-q15 nf g01)))
             (ng02 (fit s16 (mult16-16-q15 nf g02)))
             (fg10 (fit s16 (mult16-16-q15 f g10)))
             (fg11 (fit s16 (mult16-16-q15 f g11)))
             (fg12 (fit s16 (mult16-16-q15 f g12)))
             (k0 (- k t0)) (k1 (- k t1)))
        (declare (type s16 w f nf ng00 ng01 ng02 fg10 fg11 fg12) (type (signed-byte 32) k k0 k1))
        (setf (aref x k)
              (fit s32 (+ (aref x k)
                          (mult16-32-q15 ng00 (aref x k0))
                          (mult16-32-q15 ng01 (aref x (- k0 1)))
                          (mult16-32-q15 ng01 (aref x (+ k0 1)))
                          (mult16-32-q15 ng02 (aref x (- k0 2)))
                          (mult16-32-q15 ng02 (aref x (+ k0 2)))
                          (mult16-32-q15 fg10 (aref x k1))
                          (mult16-32-q15 fg11 (aref x (- k1 1)))
                          (mult16-32-q15 fg11 (aref x (+ k1 1)))
                          (mult16-32-q15 fg12 (aref x (- k1 2)))
                          (mult16-32-q15 fg12 (aref x (+ k1 2))))))))
    (unless (= g1 0)
      (do ((i celt-overlap (+ i 1))) ((>= i n))
        (declare (type (integer 0 2048) i))
        (let* ((k (+ y i)) (k1 (- k t1)))
          (declare (type (signed-byte 32) k k1))
          (setf (aref x k)
                (fit s32 (+ (aref x k)
                            (mult16-32-q15 g10 (aref x k1))
                            (mult16-32-q15 g11 (aref x (- k1 1)))
                            (mult16-32-q15 g11 (aref x (+ k1 1)))
                            (mult16-32-q15 g12 (aref x (- k1 2)))
                            (mult16-32-q15 g12 (aref x (+ k1 2)))))))))))

(defun celt-deemphasis (cl n cc pcm at)
  "deemphasis: the N samples of each channel at the end of DECODE-MEM through 1/(1 - alpha_p z^-1) (preemph
   {27853, 0, 4096, 8192}), every DOWNSAMPLE-th one rounded and saturated to 16 bits into PCM from AT, interleaved"
  (declare (type celt cl) (type (signed-byte 32) n at) (type (integer 1 2) cc)
           (type (simple-array (signed-byte 16) (2880)) pcm))
  (let ((x (cl-decode-mem cl)) (ds (cl-downsample cl)))
    (if (= ds 1)
        (dotimes (c cc)
          (let ((m (aref (cl-preemph-mem cl) c)) (src (- (+ (* c decode-mem-ch) decode-buffer-size) n))
                (dst (+ at c)))
            (declare (type s32 m) (type (signed-byte 32) src dst))
            (dotimes (j n)
              (let ((tmp (add32 (aref x (+ src j)) m)))
                (declare (type s32 tmp))
                (setq m (mult16-32-q15 27853 tmp))
                (setq tmp (shl32 (mult16-32-q15 8192 tmp) 2))
                (setf (aref pcm dst) (max -32768 (min 32767 (ash (+ tmp 2048) -12))))
                (setq dst (+ dst cc))))
            (setf (aref (cl-preemph-mem cl) c) m)))
        (let ((count 0))
          (declare (type (signed-byte 32) count))
          (dotimes (c cc)
            (let ((m (aref (cl-preemph-mem cl) c)) (src (- (+ (* c decode-mem-ch) decode-buffer-size) n)) (k 0))
              (declare (type s32 m) (type (signed-byte 32) src k))
              (dotimes (j n)
                (let ((tmp (add32 (aref x (+ src j)) m)))
                  (declare (type s32 tmp))
                  (setq m (mult16-32-q15 27853 tmp))           ; coef[1] is 0
                  (setq tmp (shl32 (mult16-32-q15 8192 tmp) 2))
                  (when (= count 0)
                    (setf (aref pcm (+ at (* k cc) c)) (max -32768 (min 32767 (ash (+ tmp 2048) -12)))))
                  (setq count (+ count 1))
                  (when (= count ds) (setq k (+ k 1) count 0))))
              (setf (aref (cl-preemph-mem cl) c) m)))))))

;;; ---- a frame's synthesis (celt_decode_with_ec) ----------------------------------------------

(defun celt-clear-x (cl c n start end m)
  "the bins of X (and Y) below band START and above band END are 0"
  (declare (type celt cl) (type (integer 1 2) c) (type (signed-byte 32) n m) (type (integer 0 21) start end))
  (dotimes (ch c)
    (dotimes (i (* m (ebands start))) (setf (nrm cl (+ nrm-x (* ch n) i)) 0))
    (loop for i from (* m (ebands end)) below n do (setf (nrm cl (+ nrm-x (* ch n) i)) 0))))

(defun celt-synthesis (cl c lm n)
  "from the vectors of the frame to the samples of each channel at the end of DECODE-MEM, the post-filter of the
   frame before and of this frame applied: anti-collapse, the amplitudes (0 in a silent frame), the bins, the
   inverse MDCT and the post-filter"
  (declare (type celt cl) (type (integer 1 2) c) (type (integer 0 3) lm) (type (integer 0 1920) n))
  (let* ((cc (cl-channels cl)) (start (cl-start cl)) (end (cl-end cl)) (m (ash 1 lm))
         (freq (cl-freq cl)) (mem (cl-decode-mem cl)))
    (declare (type (integer 1 8) m))
    (when (= (cl-anti-collapse-on cl) 1) (celt-anti-collapse cl c lm n start end (cl-rng cl)))
    (celt-log2-amp cl start end c 0)
    (when (= (cl-silence cl) 1)
      (dotimes (i (* c celt-nb-ebands))
        (setf (aref (cl-band-e cl) i) 0 (aref (cl-old-band-e cl) i) (* -28 1024))))
    (celt-denormalise cl end c m n)
    ;; the samples of the frame before move back by N
    (dotimes (ch cc)
      (let ((base (* ch decode-mem-ch)))
        (dotimes (i (- decode-buffer-size n)) (setf (aref mem (+ base i)) (aref mem (+ base n i))))))
    ;; no bins below START, nor above END or the output's Nyquist rate
    (let ((bound (* m (ebands end))))
      (declare (type (signed-byte 32) bound))
      (when (/= (cl-downsample cl) 1) (setq bound (min bound (truncate n (cl-downsample cl)))))
      (dotimes (ch c)
        (let ((ch-off (* ch n)))
          (declare (type (integer 0 1920) ch-off))
          (dotimes (i (* m (ebands start))) (setf (aref freq (+ ch-off i)) 0))
          (do ((i bound (+ i 1))) ((>= i n))
            (declare (type (integer 0 1920) i))
            (setf (aref freq (+ ch-off i)) 0)))))
    ;; a mono frame to a stereo output, or a stereo frame to a mono output
    (cond ((and (= cc 2) (= c 1))
           (dotimes (i n) (setf (aref freq (+ n i)) (aref freq i))))
          ((and (= cc 1) (= c 2))
           (dotimes (i n) (setf (aref freq i) (ash (add32 (aref freq i) (aref freq (+ n i))) -1)))))
    (celt-inv-mdcts cl (if (= (cl-transient cl) 1) m 0) cc lm)
    ;; 4.3.7.1: the post-filter of the frame before over the first 120 samples, cross-faded from that of the
    ;; frame before it, then that of this frame from sample 120, cross-faded from that of the frame before
    (setf (cl-pf-period cl) (max (cl-pf-period cl) combfilter-minperiod)
          (cl-pf-period-old cl) (max (cl-pf-period-old cl) combfilter-minperiod))
    (dotimes (ch cc)
      (let ((y (- (+ (* ch decode-mem-ch) decode-buffer-size) n)))
        (celt-comb-filter cl y (cl-pf-period-old cl) (cl-pf-period cl) celt-short-mdct-size
                          (cl-pf-gain-old cl) (cl-pf-gain cl) (cl-pf-tapset-old cl) (cl-pf-tapset cl))
        (when (/= lm 0)
          (celt-comb-filter cl (+ y celt-short-mdct-size) (cl-pf-period cl) (cl-pf-pitch cl)
                            (- n celt-short-mdct-size) (cl-pf-gain cl) (cl-pf-gain-new cl)
                            (cl-pf-tapset cl) (cl-pf-tapset-new cl)))))))
