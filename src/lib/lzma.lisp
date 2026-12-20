;;;; lzma.lisp - LZMA1 decompression, guest to guest (raw stream for CHD and standalone streams).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; (lzma-decode src src-len dst dst-len lc lp pb) unpacks a raw headerless
;;;; LZMA1 stream (starting directly at the 5-byte range-coder initialisation,
;;;; as MAME CHD's lzma and cdlz codecs store it, with lc=3, lp=0, pb=2) from
;;;; SRC (SRC-LEN bytes) into DST (at most DST-LEN bytes) -> bytes written, or
;;;; a negative FMT-E-* code. (lzma-decode-alone src src-len dst max) unpacks
;;;; a standard .lzma stream (5-byte properties + 8-byte little-endian size +
;;;; raw stream).
;;;;
;;;; Implements the LZMA1 specification ([LZMA-SPEC], Igor Pavlov / 7-Zip):
;;;; 11-bit adaptive range coder, 12-state context machine, literal/match/rep
;;;; trees, distance slot/direct/align decoders, and 4-entry repeat history.

(in-package :lib)

(defconstant +lzma-top+ #x01000000)
(defconstant +lzma-prob-init+ 1024)
(defconstant +lzma-max-lc-lp+ 4)

(declaim (type u32 *lz-in* *lz-in-end* *lz-range* *lz-code* *lz-out* *lz-out-start* *lz-out-end*)
         (type u8 *lz-err*)
         (type (simple-array (unsigned-byte 16) (192)) *lz-is-match* *lz-is-rep0-long*)
         (type (simple-array (unsigned-byte 16) (12)) *lz-is-rep* *lz-is-rep-g0* *lz-is-rep-g1* *lz-is-rep-g2*)
         (type (simple-array (unsigned-byte 16) (256)) *lz-pos-slot*)
         (type (simple-array (unsigned-byte 16) (128)) *lz-spec-pos*)
         (type (simple-array (unsigned-byte 16) (16)) *lz-align*)
         (type (simple-array (unsigned-byte 16) (514)) *lz-len-match* *lz-len-rep*)
         (type (simple-array (unsigned-byte 16) (12288)) *lz-lit*))

(defparameter *lz-in* 0)
(defparameter *lz-in-end* 0)
(defparameter *lz-range* 0)
(defparameter *lz-code* 0)
(defparameter *lz-out* 0)
(defparameter *lz-out-start* 0)
(defparameter *lz-out-end* 0)
(defparameter *lz-err* 0)

(defparameter *lz-is-match* (make-array 192 :element-type '(unsigned-byte 16) :initial-element 1024))
(defparameter *lz-is-rep* (make-array 12 :element-type '(unsigned-byte 16) :initial-element 1024))
(defparameter *lz-is-rep-g0* (make-array 12 :element-type '(unsigned-byte 16) :initial-element 1024))
(defparameter *lz-is-rep-g1* (make-array 12 :element-type '(unsigned-byte 16) :initial-element 1024))
(defparameter *lz-is-rep-g2* (make-array 12 :element-type '(unsigned-byte 16) :initial-element 1024))
(defparameter *lz-is-rep0-long* (make-array 192 :element-type '(unsigned-byte 16) :initial-element 1024))
(defparameter *lz-pos-slot* (make-array 256 :element-type '(unsigned-byte 16) :initial-element 1024))
(defparameter *lz-spec-pos* (make-array 128 :element-type '(unsigned-byte 16) :initial-element 1024))
(defparameter *lz-align* (make-array 16 :element-type '(unsigned-byte 16) :initial-element 1024))
;; Length decoder layout (514 entries):
;;   0       choice
;;   1       choice2
;;   2..129  low  (16 pos-states x 8)
;;   130..257 mid (16 pos-states x 8)
;;   258..513 high (256)
(defparameter *lz-len-match* (make-array 514 :element-type '(unsigned-byte 16) :initial-element 1024))
(defparameter *lz-len-rep* (make-array 514 :element-type '(unsigned-byte 16) :initial-element 1024))
;; Up to 2^(lc+lp) <= 16 literal tables x 768 probs each (covers CHD lc=3,lp=0 and standard lzma).
(defparameter *lz-lit* (make-array 12288 :element-type '(unsigned-byte 16) :initial-element 1024))

(defun lz-read-byte ()
  (if (< *lz-in* *lz-in-end*)
      (let ((b (mem-read 8 *lz-in*)))
        (setq *lz-in* (wrap 32 (+ *lz-in* 1)))
        b)
      0))

(defun lz-norm ()
  (when (< *lz-range* +lzma-top+)
    (setq *lz-range* (wrap 32 (ash *lz-range* 8))
          *lz-code* (wrap 32 (logior (ash *lz-code* 8) (lz-read-byte)))))
  nil)

(defmacro lz-bit (arr idx)
  "Decode one range-coded bit using probability (aref ARR IDX) and update it -> 0 or 1."
  (let ((i (gensym "I")) (p (gensym "P")) (bound (gensym "BND")))
    `(let* ((,i ,idx)
            (,p (aref ,arr ,i))
            (,bound (wrap 32 (* (ash *lz-range* -11) ,p))))
       (declare (type u32 ,i ,p ,bound))
       (if (< *lz-code* ,bound)
           (progn
             (setq *lz-range* ,bound)
             (setf (aref ,arr ,i) (wrap 16 (+ ,p (ash (- 2048 ,p) -5))))
             (lz-norm)
             0)
           (progn
             (setq *lz-range* (wrap 32 (- *lz-range* ,bound))
                   *lz-code* (wrap 32 (- *lz-code* ,bound)))
             (setf (aref ,arr ,i) (wrap 16 (- ,p (ash ,p -5))))
             (lz-norm)
             1)))))

(defun lz-direct-bits (n)
  (declare (type u32 n))
  (let ((v 0))
    (declare (type u32 v))
    (dotimes (i n v)
      (setq *lz-range* (ash *lz-range* -1))
      (setq v (wrap 32 (ash v 1)))
      (when (>= *lz-code* *lz-range*)
        (setq *lz-code* (wrap 32 (- *lz-code* *lz-range*))
              v (logior v 1)))
      (lz-norm))))

(defmacro lz-bit-tree (arr base nbits)
  (let ((b (gensym "BASE")) (m (gensym "M")) (k (gensym "K")))
    `(let ((,b ,base) (,m 1))
       (declare (type u32 ,b ,m))
       (dotimes (,k ,nbits)
         (setq ,m (logior (ash ,m 1) (lz-bit ,arr (+ ,b ,m)))))
       (- ,m (ash 1 ,nbits)))))

(defmacro lz-rev-bit-tree (arr base nbits)
  (let ((b (gensym "BASE")) (m (gensym "M")) (sym (gensym "SYM")) (k (gensym "K")) (bit (gensym "BIT")))
    `(let ((,b ,base) (,m 1) (,sym 0))
       (declare (type u32 ,b ,m ,sym))
       (dotimes (,k ,nbits ,sym)
         (let ((,bit (lz-bit ,arr (+ ,b ,m))))
           (declare (type u32 ,bit))
           (setq ,m (logior (ash ,m 1) ,bit))
           (when (= ,bit 1)
             (setq ,sym (logior ,sym (ash 1 ,k)))))))))

(defun lz-decode-len (arr pos-state)
  (declare (type (simple-array (unsigned-byte 16) (514)) arr) (type u32 pos-state))
  (if (= (lz-bit arr 0) 0)
      (lz-bit-tree arr (+ 2 (ash pos-state 3)) 3)
      (if (= (lz-bit arr 1) 0)
          (+ 8 (lz-bit-tree arr (+ 130 (ash pos-state 3)) 3))
          (+ 16 (lz-bit-tree arr 258 8)))))

(defun lz-decode-lit (lit-base state match-byte)
  (declare (type u32 lit-base state match-byte))
  (let ((sym 1))
    (declare (type u32 sym))
    (if (>= state 7)
        (let ((offs #x100) (mb match-byte))
          (declare (type u32 offs mb))
          (loop while (< sym #x100) do
            (let* ((mbit (logand (ash mb -7) 1))
                   (bit (lz-bit *lz-lit* (+ lit-base offs (ash mbit 8) sym))))
              (declare (type u32 mbit bit))
              (setq mb (logand (ash mb 1) #xFF)
                    sym (logior (ash sym 1) bit))
              (when (/= mbit bit)
                (setq offs 0)
                (return)))))
        nil)
    (loop while (< sym #x100) do
      (setq sym (logior (ash sym 1) (lz-bit *lz-lit* (+ lit-base sym)))))
    (logand sym #xFF)))

(defun lz-init-probs (nlit)
  (declare (type u32 nlit))
  (dotimes (i 192)
    (setf (aref *lz-is-match* i) +lzma-prob-init+
          (aref *lz-is-rep0-long* i) +lzma-prob-init+))
  (dotimes (i 12)
    (setf (aref *lz-is-rep* i) +lzma-prob-init+
          (aref *lz-is-rep-g0* i) +lzma-prob-init+
          (aref *lz-is-rep-g1* i) +lzma-prob-init+
          (aref *lz-is-rep-g2* i) +lzma-prob-init+))
  (dotimes (i 256) (setf (aref *lz-pos-slot* i) +lzma-prob-init+))
  (dotimes (i 128) (setf (aref *lz-spec-pos* i) +lzma-prob-init+))
  (dotimes (i 16) (setf (aref *lz-align* i) +lzma-prob-init+))
  (dotimes (i 514)
    (setf (aref *lz-len-match* i) +lzma-prob-init+
          (aref *lz-len-rep* i) +lzma-prob-init+))
  (dotimes (i (* nlit 768))
    (setf (aref *lz-lit* i) +lzma-prob-init+))
  nil)

(defun lzma-decode (src src-len dst dst-len lc lp pb)
  "Decode a raw LZMA1 stream (no 5-byte props header) at SRC (SRC-LEN bytes) into DST
   (up to DST-LEN bytes) with literal/position parameters LC, LP, PB -> bytes written, or < 0."
  (declare (type u32 src src-len dst dst-len lc lp pb))
  (when (or (< src-len 5) (> (+ lc lp) +lzma-max-lc-lp+) (> pb 4))
    (return-from lzma-decode fmt-e-format))
  (when (/= (mem-read 8 src) 0)
    (return-from lzma-decode fmt-e-format))
  (let* ((pb-mask (- (ash 1 pb) 1))
         (lp-mask (- (ash 1 lp) 1))
         (nlit (ash 1 (+ lc lp)))
         (state 0)
         (rep0 0) (rep1 0) (rep2 0) (rep3 0)
         (pos 0))
    (declare (type u32 pb-mask lp-mask nlit state rep0 rep1 rep2 rep3 pos))
    (lz-init-probs nlit)
    (setq *lz-in* (wrap 32 (+ src 1))
          *lz-in-end* (wrap 32 (+ src src-len))
          *lz-out* dst
          *lz-out-start* dst
          *lz-out-end* (wrap 32 (+ dst dst-len))
          *lz-range* #xFFFFFFFF
          *lz-code* 0
          *lz-err* 0)
    (dotimes (i 4)
      (setq *lz-code* (wrap 32 (logior (ash *lz-code* 8) (lz-read-byte)))))
    (loop while (< pos dst-len) do
      (let* ((pstate (logand pos pb-mask))
             (ms-idx (+ (ash state 4) pstate)))
        (declare (type u32 pstate ms-idx))
        (if (= (lz-bit *lz-is-match* ms-idx) 0)
            ;; Literal byte
            (progn
              (when (and (>= state 7) (>= rep0 pos))
                (return-from lzma-decode fmt-e-format))
              (let* ((prev (if (= pos 0) 0 (mem-read 8 (wrap 32 (+ dst (- pos 1))))))
                     (lit-idx (logior (ash (logand pos lp-mask) lc) (ash prev (- lc 8))))
                     (mbyte (if (>= state 7)
                                (mem-read 8 (wrap 32 (+ dst (- pos (+ rep0 1)))))
                                0))
                     (b (lz-decode-lit (* lit-idx 768) state mbyte)))
                (declare (type u32 prev lit-idx mbyte b))
                (mem-write 8 (wrap 32 (+ dst pos)) b)
                (setq pos (wrap 32 (+ pos 1))
                      state (cond ((< state 4) 0)
                                  ((< state 10) (- state 3))
                                  (t (- state 6))))))
            ;; Match or repeated match
            (let ((mlen 0))
              (declare (type u32 mlen))
              (if (= (lz-bit *lz-is-rep* state) 1)
                  (if (= (lz-bit *lz-is-rep-g0* state) 0)
                      (if (= (lz-bit *lz-is-rep0-long* ms-idx) 0)
                          ;; Short rep: copy 1 byte at distance rep0 + 1
                          (progn
                            (when (>= rep0 pos) (return-from lzma-decode fmt-e-format))
                            (mem-write 8 (wrap 32 (+ dst pos))
                                       (mem-read 8 (wrap 32 (+ dst (- pos (+ rep0 1))))))
                            (setq pos (wrap 32 (+ pos 1))
                                  state (if (< state 7) 9 11)
                                  mlen 0))
                          (setq mlen (+ 2 (lz-decode-len *lz-len-rep* pstate))
                                state (if (< state 7) 8 11)))
                      (let ((dist 0))
                        (declare (type u32 dist))
                        (if (= (lz-bit *lz-is-rep-g1* state) 0)
                            (setq dist rep1)
                            (progn
                              (if (= (lz-bit *lz-is-rep-g2* state) 0)
                                  (setq dist rep2)
                                  (setq dist rep3 rep3 rep2))
                              (setq rep2 rep1)))
                        (setq rep1 rep0 rep0 dist
                              mlen (+ 2 (lz-decode-len *lz-len-rep* pstate))
                              state (if (< state 7) 8 11))))
                  ;; Normal match
                  (progn
                    (setq rep3 rep2 rep2 rep1 rep1 rep0
                          mlen (+ 2 (lz-decode-len *lz-len-match* pstate))
                          state (if (< state 7) 7 10))
                    (let* ((lstate (min (- mlen 2) 3))
                           (pslot (lz-bit-tree *lz-pos-slot* (ash lstate 6) 6)))
                      (declare (type u32 lstate pslot))
                      (cond ((< pslot 4)
                             (setq rep0 pslot))
                            (t
                             (let* ((ndir (- (ash pslot -1) 1))
                                    (base (ash (logior 2 (logand pslot 1)) ndir)))
                               (declare (type u32 ndir base))
                               (if (< pslot 14)
                                   (setq rep0 (+ base (lz-rev-bit-tree *lz-spec-pos* (- base pslot) ndir)))
                                   (setq rep0 (wrap 32 (+ base
                                                          (ash (lz-direct-bits (- ndir 4)) 4)
                                                          (lz-rev-bit-tree *lz-align* 0 4)))))))))
                    (when (= rep0 #xFFFFFFFF)
                      ;; End-of-stream marker
                      (return))))
              (when (> mlen 0)
                (when (or (>= rep0 pos) (> (+ pos mlen) dst-len))
                  (return-from lzma-decode fmt-e-format))
                (let ((dist (+ rep0 1)))
                  (declare (type u32 dist))
                  (dotimes (k mlen)
                    (mem-write 8 (wrap 32 (+ dst pos k))
                               (mem-read 8 (wrap 32 (+ dst (- (+ pos k) dist))))))
                  (setq pos (wrap 32 (+ pos mlen)))))))))
    (the s32 pos)))

(defun lzma-decode-alone (src src-len dst max)
  "Decode a standard .lzma stream (5-byte props + 8-byte LE uncompressed size + raw stream)
   at SRC (SRC-LEN bytes) into DST (at most MAX bytes) -> bytes written, or < 0."
  (declare (type u32 src src-len dst max))
  (when (< src-len 18) (return-from lzma-decode-alone fmt-e-format))
  (let ((prop (mem-read 8 src)))
    (declare (type u32 prop))
    (when (>= prop 225) (return-from lzma-decode-alone fmt-e-format))
    (let* ((lc (mod prop 9))
           (rem1 (floor prop 9))
           (lp (mod rem1 5))
           (pb (floor rem1 5))
           (usize-lo (mem-read 32 (+ src 5) :le))
           (usize-hi (mem-read 32 (+ src 9) :le)))
      (declare (type u32 lc lp pb usize-lo usize-hi))
      (when (and (not (and (= usize-lo #xFFFFFFFF) (= usize-hi #xFFFFFFFF)))
                 (or (/= usize-hi 0) (> usize-lo max)))
        (return-from lzma-decode-alone fmt-e-space))
      (let ((want (if (and (= usize-lo #xFFFFFFFF) (= usize-hi #xFFFFFFFF)) max usize-lo)))
        (declare (type u32 want))
        (lzma-decode (+ src 13) (- src-len 13) dst want lc lp pb)))))
