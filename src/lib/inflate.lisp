;;;; inflate.lisp - zlib (RFC 1950) and DEFLATE (RFC 1951) decompression, guest to guest.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; SELF segments are often zlib streams. (zlib-inflate src n dst max)
;;;; unpacks the stream of N bytes at guest SRC into at most MAX bytes at
;;;; guest DST and checks its Adler-32; (inflate ...) does a raw DEFLATE
;;;; stream, as a zip's member is. Both return the bytes written, or
;;;; LDR-E-INFLATE / LDR-E-SPACE. (crc32 ea n) is the check a zip keeps of
;;;; each member.
;;;; The output is its own window: back references read the bytes already
;;;; written to DST.
;;;;
;;;; Huffman codes are canonical (RFC 1951 3.2.2): primary multi-bit lookup
;;;; tables (10-bit literal/length, 9-bit distance) decode common codes in
;;;; one table read from a 64-bit bit buffer, falling back to canonical
;;;; bit-by-bit decoding for longer codes or incomplete trees.

(in-package :lib)

;;; ---- shared bulk match copy and RLE fill (reused by gdeflate.lisp and zstd.lisp) --------

(defmacro lib-flat-r8 (a) `(mem-read 8 (wrap 32 ,a)))
(defmacro lib-flat-r16 (a) `(mem-read 16 (wrap 32 ,a) :le))
(defmacro lib-flat-r32 (a) `(mem-read 32 (wrap 32 ,a) :le))
(defmacro lib-flat-r64 (a) `(mem-read 64 (wrap 32 ,a) :le))
(defmacro lib-flat-w8 (a v) `(mem-write 8 (wrap 32 ,a) ,v))
(defmacro lib-flat-w16 (a v) `(mem-write 16 (wrap 32 ,a) ,v :le))
(defmacro lib-flat-w32 (a v) `(mem-write 32 (wrap 32 ,a) ,v :le))
(defmacro lib-flat-w64 (a v) `(mem-write 64 (wrap 32 ,a) ,v :le))

;; Native guest-order flat accesses for raw byte-copy loops (avoids redundant double byte-swap).
(defmacro lib-flat-raw-r16 (a) `(mem-read 16 (wrap 32 ,a)))
(defmacro lib-flat-raw-r32 (a) `(mem-read 32 (wrap 32 ,a)))
(defmacro lib-flat-raw-r64 (a) `(mem-read 64 (wrap 32 ,a)))
(defmacro lib-flat-raw-w16 (a v) `(mem-write 16 (wrap 32 ,a) ,v))
(defmacro lib-flat-raw-w32 (a v) `(mem-write 32 (wrap 32 ,a) ,v))
(defmacro lib-flat-raw-w64 (a v) `(mem-write 64 (wrap 32 ,a) ,v))

(defmacro decomp-fill-byte (dst-ea byte len addr-type wr8 wr16 wr32 wr64)
  "Write LEN copies of BYTE at DST-EA using 64-bit broadcast writes (exact length, zero overrun)."
  (let ((d (gensym "D")) (b (gensym "B")) (n (gensym "N")) (w (gensym "W")) (i (gensym "I"))
        (abits (if (eq addr-type 'u64) 64 32)))
    `(let* ((,d ,dst-ea) (,b ,byte) (,n ,len)
            (,w (wrap 64 (* (the u64 ,b) #x0101010101010101))))
       (declare (type ,addr-type ,d) (type u8 ,b) (type u32 ,n) (type u64 ,w))
       (cond
         ((>= ,n 8)
          (let ((,i 0))
            (declare (type u32 ,i))
            (loop while (<= (wrap 32 (+ ,i 32)) ,n) do
              (,wr64 (wrap ,abits (+ ,d ,i)) ,w)
              (,wr64 (wrap ,abits (+ ,d (wrap 32 (+ ,i 8)))) ,w)
              (,wr64 (wrap ,abits (+ ,d (wrap 32 (+ ,i 16)))) ,w)
              (,wr64 (wrap ,abits (+ ,d (wrap 32 (+ ,i 24)))) ,w)
              (setq ,i (wrap 32 (+ ,i 32))))
            (loop while (<= (wrap 32 (+ ,i 8)) ,n) do
              (,wr64 (wrap ,abits (+ ,d ,i)) ,w)
              (setq ,i (wrap 32 (+ ,i 8))))
            (when (< ,i ,n)
              (,wr64 (wrap ,abits (+ ,d (wrap 32 (- ,n 8)))) ,w))))
         ((>= ,n 4)
          (let ((w32 (ldb (byte 32 0) ,w)))
            (declare (type u32 w32))
            (,wr32 ,d w32)
            (,wr32 (wrap ,abits (+ ,d (wrap 32 (- ,n 4)))) w32)))
         ((>= ,n 2)
          (,wr16 ,d (ldb (byte 16 0) ,w))
          (,wr8 (wrap ,abits (+ ,d (wrap 32 (- ,n 1)))) ,b))
         ((> ,n 0)
          (,wr8 ,d ,b))))))

(defmacro decomp-copy-match (dst-ea off len addr-type rd8 rd16 rd32 rd64 wr8 wr16 wr32 wr64)
  "Copy LEN bytes from DST-EA - OFF to DST-EA with exact overlap semantics (zero overrun past LEN)."
  (let ((d (gensym "D")) (o (gensym "O")) (n (gensym "N")) (i (gensym "I"))
        (s (gensym "S")) (step (gensym "STEP")) (chunk (gensym "CHUNK")) (k (gensym "K"))
        (abits (if (eq addr-type 'u64) 64 32))
        (flat-p (eq addr-type 'u32)))
    `(let ((,d ,dst-ea) (,o ,off) (,n ,len))
       (declare (type ,addr-type ,d) (type u32 ,o ,n))
       (cond
         ,@(when flat-p
             `(((and (>= ,o ,n) (>= ,n 32))
                (host-mem-move ,d (wrap 32 (- ,d ,o)) ,n))))
         ((>= ,o 8)
          (let ((,s (wrap ,abits (- ,d ,o))))
            (declare (type ,addr-type ,s))
            (cond
              ((<= ,n 15)
               (cond
                 ((>= ,n 8)
                  (let ((tail (wrap 32 (- ,n 8))))
                    (declare (type u32 tail))
                    (,wr64 ,d (,rd64 ,s))
                    (,wr64 (wrap ,abits (+ ,d tail)) (,rd64 (wrap ,abits (+ ,s tail))))))
                 ((>= ,n 4)
                  (let ((tail (wrap 32 (- ,n 4))))
                    (declare (type u32 tail))
                    (,wr32 ,d (,rd32 ,s))
                    (,wr32 (wrap ,abits (+ ,d tail)) (,rd32 (wrap ,abits (+ ,s tail))))))
                 ((>= ,n 2)
                  (,wr16 ,d (,rd16 ,s))
                  (let ((tail (wrap 32 (- ,n 1))))
                    (declare (type u32 tail))
                    (,wr8 (wrap ,abits (+ ,d tail)) (,rd8 (wrap ,abits (+ ,s tail))))))
                 ((> ,n 0)
                  (,wr8 ,d (,rd8 ,s)))))
              ((and (>= ,o ,n) (<= ,n 31))
               (let ((t16 (wrap 32 (- ,n 16))) (t8 (wrap 32 (- ,n 8))))
                 (declare (type u32 t16 t8))
                 (,wr64 ,d (,rd64 ,s))
                 (,wr64 (wrap ,abits (+ ,d 8)) (,rd64 (wrap ,abits (+ ,s 8))))
                 (,wr64 (wrap ,abits (+ ,d t16)) (,rd64 (wrap ,abits (+ ,s t16))))
                 (,wr64 (wrap ,abits (+ ,d t8)) (,rd64 (wrap ,abits (+ ,s t8))))))
              (t
               (let ((,i 0))
                 (declare (type u32 ,i))
                 (when (>= ,o 32)
                   (loop while (<= (wrap 32 (+ ,i 32)) ,n) do
                     (,wr64 (wrap ,abits (+ ,d ,i)) (,rd64 (wrap ,abits (+ ,s ,i))))
                     (,wr64 (wrap ,abits (+ ,d (wrap 32 (+ ,i 8)))) (,rd64 (wrap ,abits (+ ,s (wrap 32 (+ ,i 8))))))
                     (,wr64 (wrap ,abits (+ ,d (wrap 32 (+ ,i 16)))) (,rd64 (wrap ,abits (+ ,s (wrap 32 (+ ,i 16))))))
                     (,wr64 (wrap ,abits (+ ,d (wrap 32 (+ ,i 24)))) (,rd64 (wrap ,abits (+ ,s (wrap 32 (+ ,i 24))))))
                     (setq ,i (wrap 32 (+ ,i 32)))))
                 (loop while (<= (wrap 32 (+ ,i 8)) ,n) do
                   (,wr64 (wrap ,abits (+ ,d ,i)) (,rd64 (wrap ,abits (+ ,s ,i))))
                   (setq ,i (wrap 32 (+ ,i 8))))
                 ;; Safe overlapping-end 8-byte tail: n >= 16 and i > n - 8 >= n - o, so s + n - 8 < d + i.
                 (when (< ,i ,n)
                   (let ((tail (wrap 32 (- ,n 8))))
                     (declare (type u32 tail))
                     (,wr64 (wrap ,abits (+ ,d tail)) (,rd64 (wrap ,abits (+ ,s tail)))))))))))
         ((= ,o 1)
          (decomp-fill-byte ,d (,rd8 (wrap ,abits (- ,d 1))) ,n ,addr-type ,wr8 ,wr16 ,wr32 ,wr64))
         ((= ,o 2)
          (let* ((h (,rd16 (wrap ,abits (- ,d 2))))
                 (w (wrap 64 (* (the u64 h) #x0001000100010001)))
                 (,i 0))
            (declare (type u16 h) (type u64 w) (type u32 ,i))
            (loop while (<= (wrap 32 (+ ,i 8)) ,n) do
              (,wr64 (wrap ,abits (+ ,d ,i)) w)
              (setq ,i (wrap 32 (+ ,i 8))))
            (when (<= (wrap 32 (+ ,i 4)) ,n)
              (,wr32 (wrap ,abits (+ ,d ,i)) (ldb (byte 32 0) w))
              (setq ,i (wrap 32 (+ ,i 4))))
            (when (<= (wrap 32 (+ ,i 2)) ,n)
              (,wr16 (wrap ,abits (+ ,d ,i)) h)
              (setq ,i (wrap 32 (+ ,i 2))))
            (when (< ,i ,n)
              (,wr8 (wrap ,abits (+ ,d ,i)) (,rd8 (wrap ,abits (- ,d 2)))))))
         ((= ,o 4)
          (let* ((v (,rd32 (wrap ,abits (- ,d 4))))
                 (w (wrap 64 (* (the u64 v) #x0000000100000001)))
                 (,i 0))
            (declare (type u32 v ,i) (type u64 w))
            (loop while (<= (wrap 32 (+ ,i 8)) ,n) do
              (,wr64 (wrap ,abits (+ ,d ,i)) w)
              (setq ,i (wrap 32 (+ ,i 8))))
            (when (<= (wrap 32 (+ ,i 4)) ,n)
              (,wr32 (wrap ,abits (+ ,d ,i)) v)
              (setq ,i (wrap 32 (+ ,i 4))))
            (when (<= (wrap 32 (+ ,i 2)) ,n)
              (let ((p (wrap ,abits (+ ,d ,i))))
                (declare (type ,addr-type p))
                (,wr16 p (,rd16 (wrap ,abits (- p 4)))))
              (setq ,i (wrap 32 (+ ,i 2))))
            (when (< ,i ,n)
              (let ((p (wrap ,abits (+ ,d ,i))))
                (declare (type ,addr-type p))
                (,wr8 p (,rd8 (wrap ,abits (- p 4))))))))
         (t
          (let ((,step ,o) (,i 0))
            (declare (type u32 ,step ,i))
            (loop while (and (< ,i ,n) (< ,step 8)) do
              (let ((,chunk (min ,step (wrap 32 (- ,n ,i)))) (,k 0))
                (declare (type u32 ,chunk ,k))
                (loop while (< ,k ,chunk) do
                  (let ((p (wrap ,abits (+ ,d (wrap 32 (+ ,i ,k))))))
                    (declare (type ,addr-type p))
                    (,wr8 p (,rd8 (wrap ,abits (- p ,step)))))
                  (setq ,k (wrap 32 (+ ,k 1))))
                (setq ,i (wrap 32 (+ ,i ,chunk)) ,step (wrap 32 (ash ,step 1)))))
            (loop while (<= (wrap 32 (+ ,i 8)) ,n) do
              (let ((p (wrap ,abits (+ ,d ,i))))
                (declare (type ,addr-type p))
                (,wr64 p (,rd64 (wrap ,abits (- p ,step)))))
              (setq ,i (wrap 32 (+ ,i 8))))
            (when (<= (wrap 32 (+ ,i 4)) ,n)
              (let ((p (wrap ,abits (+ ,d ,i))))
                (declare (type ,addr-type p))
                (,wr32 p (,rd32 (wrap ,abits (- p ,step)))))
              (setq ,i (wrap 32 (+ ,i 4))))
            (when (<= (wrap 32 (+ ,i 2)) ,n)
              (let ((p (wrap ,abits (+ ,d ,i))))
                (declare (type ,addr-type p))
                (,wr16 p (,rd16 (wrap ,abits (- p ,step)))))
              (setq ,i (wrap 32 (+ ,i 2))))
            (when (< ,i ,n)
              (let ((p (wrap ,abits (+ ,d ,i))))
                (declare (type ,addr-type p))
                (,wr8 p (,rd8 (wrap ,abits (- p ,step))))))))))))

(defmacro decomp-copy-match-flat (dst-ea off len)
  `(decomp-copy-match ,dst-ea ,off ,len u32
                      lib-flat-r8 lib-flat-raw-r16 lib-flat-raw-r32 lib-flat-raw-r64
                      lib-flat-w8 lib-flat-raw-w16 lib-flat-raw-w32 lib-flat-raw-w64))

;;; ---- the bit reader ---------------------------------------------------------------------

(declaim (type u32 *inf-in* *inf-in-end* *inf-out* *inf-out-start* *inf-out-end*)
         (type u64 *inf-bits*) (type (unsigned-byte 7) *inf-nbits*)
         (type (unsigned-byte 1) *inf-error*))
(defparameter *inf-in* 0)          ; next input byte
(defparameter *inf-in-end* 0)
(defparameter *inf-out* 0)         ; next output byte
(defparameter *inf-out-start* 0)
(defparameter *inf-out-end* 0)
(defparameter *inf-bits* 0)        ; bits not consumed yet, the next one lowest (upper bits always 0)
(defparameter *inf-nbits* 0)       ; exact count of real bits in *INF-BITS* (0..64)
(defparameter *inf-error* 0)       ; set by a read past the end

(defmacro inf-refill-vars (bits nbits in in-end)
  "Refill 64-bit LSB-first bit buffer to >32 bits when input remains (32-bit batch load on fast path)."
  `(when (<= ,nbits 32)
     (if (<= 4 (wrap 32 (- ,in-end ,in)))
         (setq ,bits (logior ,bits (wrap 64 (ash (the u64 (mem-read 32 ,in :le)) ,nbits)))
               ,in (wrap 32 (+ ,in 4))
               ,nbits (wrap 7 (+ ,nbits 32)))
         (loop while (and (<= ,nbits 56) (< ,in ,in-end)) do
           (setq ,bits (logior ,bits (wrap 64 (ash (the u64 (mem-read 8 ,in)) ,nbits)))
                 ,in (wrap 32 (+ ,in 1))
                 ,nbits (wrap 7 (+ ,nbits 8)))))))

(defun inf-align-byte ()
  "Rewind whole unread bytes buffered in *INF-BITS* and discard partial-byte padding."
  (setq *inf-in* (- *inf-in* (ash *inf-nbits* -3))
        *inf-bits* 0
        *inf-nbits* 0)
  nil)

(defun inf-bits (n)
  "the next N bits of the stream (N <= 16), the first one lowest"
  (declare (type (unsigned-byte 5) n))
  (when (< *inf-nbits* n)
    (inf-refill-vars *inf-bits* *inf-nbits* *inf-in* *inf-in-end*))
  (if (< *inf-nbits* n)
      (progn (setq *inf-error* 1) 0)
      (let ((v (wrap 32 (ldb (byte n 0) *inf-bits*))))
        (declare (type u32 v))
        (setq *inf-bits* (ash *inf-bits* (- n))
              *inf-nbits* (- *inf-nbits* n))
        v)))

;;; ---- Huffman tables -------------------------------------------------------------------------

(defconstant inf-max-bits 15)
(defconstant inf-lfast-bits 10)
(defconstant inf-dfast-bits 9)

(defmacro make-inf-rev10 ()
  `(make-array 1024 :element-type '(unsigned-byte 16)
               :initial-contents
               ',(loop for x below 1024 collect
                   (let ((r 0))
                     (dotimes (b 10 r)
                       (when (logbitp b x) (setq r (logior r (ash 1 (- 9 b))))))))))

;; counts of codes per length (index 0..15), symbols in code order, and primary fast lookup tables
;; (entry: low 4 bits = code length 1..10, upper 12 bits = symbol; 0 = longer/unassigned code)
(declaim (type (simple-array (unsigned-byte 16) (16)) *inf-lcount* *inf-dcount*)
         (type (simple-array (unsigned-byte 16) (288)) *inf-lsym*)
         (type (simple-array (unsigned-byte 16) (32)) *inf-dsym*)
         (type (simple-array (unsigned-byte 16) (16)) *inf-offs*)
         (type (simple-array (unsigned-byte 8) (335)) *inf-lengths*)
         (type (simple-array (unsigned-byte 16) (1024)) *inf-rev10* *inf-lfast*)
         (type (simple-array (unsigned-byte 16) (512)) *inf-dfast*))
(defparameter *inf-lcount* (make-array 16 :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *inf-dcount* (make-array 16 :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *inf-lsym* (make-array 288 :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *inf-dsym* (make-array 32 :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *inf-offs* (make-array 16 :element-type '(unsigned-byte 16) :initial-element 0))
;; a dynamic block reads its code lengths after the code length code's 19: up to 286
;; literal/length and 30 distance lengths, 19 + 286 + 30 in all
(defparameter *inf-lengths* (make-array 335 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *inf-rev10* (make-inf-rev10))
(defparameter *inf-lfast* (make-array 1024 :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *inf-dfast* (make-array 512 :element-type '(unsigned-byte 16) :initial-element 0))

;; (inf-build count sym fast fbits from n): the canonical code of the N code lengths
;; at *inf-lengths* + FROM into COUNT, SYM and FAST (2^FBITS entries) -> T, or NIL
;; when the lengths over-subscribe the code (an incomplete code is allowed, as zlib
;; allows a single distance code)
(defmacro inf-build (count sym fast fbits from n)
  `(let ((left 1))
     (declare (type (signed-byte 32) left))
     (dotimes (len 16) (setf (aref ,count len) 0))
     (dotimes (s ,n) (let ((l (aref *inf-lengths* (+ ,from s))))
                       (setf (aref ,count l) (+ (aref ,count l) 1))))
     (setf (aref *inf-offs* 1) 0)
     (loop for len from 1 below inf-max-bits do
       (setf (aref *inf-offs* (+ len 1)) (+ (aref *inf-offs* len) (aref ,count len))))
     (dotimes (s ,n)
       (let ((l (aref *inf-lengths* (+ ,from s))))
         (when (/= l 0)
           (setf (aref ,sym (aref *inf-offs* l)) s)
           (setf (aref *inf-offs* l) (+ (aref *inf-offs* l) 1)))))
     (loop for len from 1 to inf-max-bits do
       (setq left (- (* 2 left) (aref ,count len))))
     (if (< left 0)
         nil
         (let ((fsize (ash 1 ,fbits)) (code 0) (idx 0))
           (declare (type u32 fsize code idx))
           (dotimes (j fsize) (setf (aref ,fast j) 0))
           (loop for len from 1 to ,fbits do
             (let ((cnt (aref ,count len)) (step (ash 1 len)) (rshift (- 10 len)))
               (declare (type u32 cnt step rshift))
               (dotimes (k cnt)
                 (let* ((s (aref ,sym idx))
                        (entry (logior (ash s 4) len))
                        (j (ash (aref *inf-rev10* code) (- rshift))))
                   (declare (type u32 s entry j))
                   (loop while (< j fsize) do
                     (setf (aref ,fast j) entry)
                     (setq j (+ j step))))
                 (setq code (+ code 1) idx (+ idx 1)))
               (setq code (ash code 1))))
           t))))

(defun inf-build-lit (n)
  (declare (type (unsigned-byte 16) n))
  (inf-build *inf-lcount* *inf-lsym* *inf-lfast* inf-lfast-bits 0 n))

(defun inf-build-dist (from n)
  (declare (type (unsigned-byte 16) from n))
  (inf-build *inf-dcount* *inf-dsym* *inf-dfast* inf-dfast-bits from n))

;; Canonical bit-by-bit decode directly from local/global bit buffer (slow path for codes > fast-bits
;; or unassigned codes in incomplete tables)
(defmacro inf-decode-slow (count sym bits nbits in in-end)
  `(let ((code 0) (start 0) (index 0) (result -1))
     (declare (type (signed-byte 32) code start index result))
     (loop for blen from 1 to inf-max-bits do
       (when (= ,nbits 0)
         (if (< ,in ,in-end)
             (setq ,bits (mem-read 8 ,in) ,in (+ ,in 1) ,nbits 8)
             (progn (setq *inf-error* 1) (return))))
       (setq code (logior code (logand (wrap 32 ,bits) 1))
             ,bits (ash ,bits -1)
             ,nbits (- ,nbits 1))
       (let ((cn (aref ,count blen)))
         (when (< (- code start) cn)
           (setq result (aref ,sym (+ index (- code start))))
           (return))
         (setq index (+ index cn)
               start (* 2 (+ start cn))
               code (* 2 code))))
     result))

(defmacro inf-decode-fast (count sym fast fmask bits nbits in in-end)
  "Decode one Huffman symbol from BITS/NBITS via primary FAST table, falling back to canonical decode."
  (let ((e (gensym "E")) (clen (gensym "CLEN")))
    `(let ((,e (aref ,fast (logand (wrap 32 ,bits) ,fmask))))
       (declare (type u32 ,e))
       (if (/= ,e 0)
           (let ((,clen (logand ,e 15)))
             (declare (type (unsigned-byte 7) ,clen))
             (if (< ,nbits ,clen)
                 (progn (setq *inf-error* 1) -1)
                 (progn
                   (setq ,bits (ldb (byte 64 ,clen) ,bits)
                         ,nbits (wrap 7 (- ,nbits ,clen)))
                   (the (signed-byte 32) (ash ,e -4)))))
           (inf-decode-slow ,count ,sym ,bits ,nbits ,in ,in-end)))))

(defun inf-decode-lit ()
  (inf-refill-vars *inf-bits* *inf-nbits* *inf-in* *inf-in-end*)
  (inf-decode-fast *inf-lcount* *inf-lsym* *inf-lfast* 1023 *inf-bits* *inf-nbits* *inf-in* *inf-in-end*))

(defun inf-decode-dist ()
  (inf-refill-vars *inf-bits* *inf-nbits* *inf-in* *inf-in-end*)
  (inf-decode-fast *inf-dcount* *inf-dsym* *inf-dfast* 511 *inf-bits* *inf-nbits* *inf-in* *inf-in-end*))

;;; ---- the tables of RFC 1951 3.2.5 -------------------------------------------------------------

(declaim (type (simple-array (unsigned-byte 16) (29)) *inf-len-base* *inf-len-extra*)
         (type (simple-array (unsigned-byte 16) (30)) *inf-dist-base* *inf-dist-extra*)
         (type (simple-array (unsigned-byte 8) (19)) *inf-clen-order*))
(defparameter *inf-len-base*
  (make-array 29 :element-type '(unsigned-byte 16)
                 :initial-contents '(3 4 5 6 7 8 9 10 11 13 15 17 19 23 27 31
                                     35 43 51 59 67 83 99 115 131 163 195 227 258)))
(defparameter *inf-len-extra*
  (make-array 29 :element-type '(unsigned-byte 16)
                 :initial-contents '(0 0 0 0 0 0 0 0 1 1 1 1 2 2 2 2 3 3 3 3 4 4 4 4 5 5 5 5 0)))
(defparameter *inf-dist-base*
  (make-array 30 :element-type '(unsigned-byte 16)
                 :initial-contents '(1 2 3 4 5 7 9 13 17 25 33 49 65 97 129 193 257 385 513 769
                                     1025 1537 2049 3073 4097 6145 8193 12289 16385 24577)))
(defparameter *inf-dist-extra*
  (make-array 30 :element-type '(unsigned-byte 16)
                 :initial-contents '(0 0 0 0 1 1 2 2 3 3 4 4 5 5 6 6 7 7 8 8 9 9 10 10 11 11 12 12 13 13)))
;; the order in which code length code lengths are sent
(defparameter *inf-clen-order*
  (make-array 19 :element-type '(unsigned-byte 8)
                 :initial-contents '(16 17 18 0 8 7 9 6 10 5 11 4 12 3 13 2 14 1 15)))

;;; ---- blocks ------------------------------------------------------------------------------------

(defun inf-put (b)
  (declare (type u8 b))
  (if (< *inf-out* *inf-out-end*)
      (progn (mem-write 8 *inf-out* b) (setq *inf-out* (+ *inf-out* 1)) t)
      nil))

(defun inf-stored ()
  "a stored block -> 0, or an error"
  (inf-align-byte)
  (if (> 4 (- *inf-in-end* *inf-in*))
      fmt-e-inflate
      (let ((len (le16 *inf-in*)) (nlen (le16 (+ *inf-in* 2))))
        (declare (type u32 len nlen))
        (setq *inf-in* (+ *inf-in* 4))
        (cond ((/= (logxor len nlen) #xFFFF) fmt-e-inflate)
              ((> len (- *inf-in-end* *inf-in*)) fmt-e-inflate)
              ((> len (- *inf-out-end* *inf-out*)) fmt-e-space)
              (t (guest-move *inf-out* *inf-in* len)
                 (setq *inf-out* (+ *inf-out* len) *inf-in* (+ *inf-in* len))
                 0)))))

(defun inf-codes ()
  "the symbols of a Huffman block, with the codes built -> 0, or an error"
  (let ((in *inf-in*) (in-end *inf-in-end*)
        (out *inf-out*) (out-start *inf-out-start*) (out-end *inf-out-end*)
        (bits *inf-bits*) (nbits *inf-nbits*) (ret 0) (done 0))
    (declare (type u32 in in-end out out-start out-end)
             (type u64 bits) (type (unsigned-byte 7) nbits)
             (type (signed-byte 32) ret) (type u8 done))
    ;; Fast register-buffered interior loop: keeps BITS/NBITS in registers (32-bit batch refill
    ;; only when NBITS <= 32, zero per-symbol memory loads or address-dependency stalls),
    ;; falling back to the exact RFC 1951 step for rare >10b/9b codes or stream/output tails.
    (loop while (= done 0) do
      (when (and (<= 16 (wrap 32 (- in-end in))) (<= 258 (wrap 32 (- out-end out))))
        (let ((in-safe (wrap 32 (- in-end 8)))
              (out-safe (wrap 32 (- out-end 258))))
          (declare (type u32 in-safe out-safe))
          (loop while (and (<= in in-safe) (<= out out-safe)) do
            ;; Guarantee nbits >= 33 (one 32-bit LE load whenever nbits <= 32)
            (when (<= nbits 32)
              (setq bits (logior bits (wrap 64 (ash (the u64 (mem-read 32 in :le)) nbits)))
                    in (wrap 32 (+ in 4))
                    nbits (wrap 7 (+ nbits 32))))
            (let ((e (aref *inf-lfast* (logand (wrap 32 bits) 1023))))
              (declare (type u32 e))
              (when (= e 0) (return))
              (let ((clen (logand e 15)) (sym (ash e -4)))
                (declare (type u32 clen sym))
                (setq bits (ldb (byte 64 clen) bits)
                      nbits (wrap 7 (- nbits clen)))
                (cond
                  ((< sym 256)
                   (mem-write 8 out (wrap 8 sym))
                   (setq out (wrap 32 (+ out 1)))
                   ;; 2nd & 3rd fast literal peeks directly from register BITS (nbits >= 23, then >= 13)
                   (let ((e2 (aref *inf-lfast* (logand (wrap 32 bits) 1023))))
                     (declare (type u32 e2))
                     (when (and (/= e2 0) (< (ash e2 -4) 256))
                       (let ((c2 (logand e2 15)))
                         (declare (type u32 c2))
                         (mem-write 8 out (wrap 8 (ash e2 -4)))
                         (setq out (wrap 32 (+ out 1))
                               bits (ldb (byte 64 c2) bits)
                               nbits (wrap 7 (- nbits c2)))
                         (let ((e3 (aref *inf-lfast* (logand (wrap 32 bits) 1023))))
                           (declare (type u32 e3))
                           (when (and (/= e3 0) (< (ash e3 -4) 256))
                             (let ((c3 (logand e3 15)))
                               (declare (type u32 c3))
                               (mem-write 8 out (wrap 8 (ash e3 -4)))
                               (setq out (wrap 32 (+ out 1))
                                     bits (ldb (byte 64 c3) bits)
                                     nbits (wrap 7 (- nbits c3))))))))))
                  ((= sym 256)
                   (setq ret 0 done 1)
                   (return))
                  ((> sym 285)
                   (setq ret fmt-e-inflate done 1)
                   (return))
                  (t
                   (let* ((li (wrap 32 (- sym 257)))
                          (lex (aref *inf-len-extra* li))
                          (len (wrap 32 (+ (aref *inf-len-base* li)
                                           (wrap 32 (ldb (byte lex 0) bits))))))
                     (declare (type u32 li lex len))
                     (setq bits (ldb (byte 64 lex) bits)
                           nbits (wrap 7 (- nbits lex)))
                     ;; Refill if < 22 bits remain so dist code (<=9b) + extra (<=13b) always fit
                     (when (< nbits 22)
                       (setq bits (logior bits (wrap 64 (ash (the u64 (mem-read 32 in :le)) nbits)))
                             in (wrap 32 (+ in 4))
                             nbits (wrap 7 (+ nbits 32))))
                     (let ((de (aref *inf-dfast* (logand (wrap 32 bits) 511))))
                       (declare (type u32 de))
                       (let ((dsym (if (/= de 0)
                                       (let ((dclen (logand de 15)))
                                         (declare (type u32 dclen))
                                         (setq bits (ldb (byte 64 dclen) bits)
                                               nbits (wrap 7 (- nbits dclen)))
                                         (the (signed-byte 32) (ash de -4)))
                                       (inf-decode-slow *inf-dcount* *inf-dsym* bits nbits in in-end))))
                         (declare (type (signed-byte 32) dsym))
                         (when (or (< dsym 0) (> dsym 29) (= *inf-error* 1))
                           (setq ret fmt-e-inflate done 1)
                           (return))
                         (let ((dex (aref *inf-dist-extra* dsym)))
                           (declare (type (unsigned-byte 7) dex))
                           (when (< nbits dex)
                             (inf-refill-vars bits nbits in in-end)
                             (when (< nbits dex)
                               (setq *inf-error* 1 ret fmt-e-inflate done 1)
                               (return)))
                           (let ((dist (wrap 32 (+ (aref *inf-dist-base* dsym)
                                                   (wrap 32 (ldb (byte dex 0) bits))))))
                             (declare (type u32 dist))
                             (setq bits (ldb (byte 64 dex) bits)
                                   nbits (wrap 7 (- nbits dex)))
                             (when (> dist (wrap 32 (- out out-start)))
                               (setq ret fmt-e-inflate done 1)
                               (return))
                             (decomp-copy-match-flat out dist len)
                             (setq out (wrap 32 (+ out len)))))))))))))))
      ;; Exact RFC 1951 single step (tail near end of stream/output, or rare >10b lit/len code)
      (when (= done 0)
        (inf-refill-vars bits nbits in in-end)
        (let ((sym (inf-decode-fast *inf-lcount* *inf-lsym* *inf-lfast* 1023 bits nbits in in-end)))
          (declare (type (signed-byte 32) sym))
          (cond ((or (< sym 0) (= *inf-error* 1)) (setq ret fmt-e-inflate done 1))
                ((< sym 256)
                 (if (< out out-end)
                     (progn (mem-write 8 out (wrap 8 sym)) (setq out (wrap 32 (+ out 1))))
                     (setq ret fmt-e-space done 1)))
                ((= sym 256) (setq ret 0 done 1))
                ((> sym 285) (setq ret fmt-e-inflate done 1))
                (t
                 (let* ((li (wrap 32 (- sym 257)))
                        (lex (aref *inf-len-extra* li)))
                   (declare (type u32 li) (type (unsigned-byte 7) lex))
                   (if (< nbits lex)
                       (setq *inf-error* 1 ret fmt-e-inflate done 1)
                       (let ((len (wrap 32 (+ (aref *inf-len-base* li) (wrap 32 (ldb (byte lex 0) bits))))))
                         (declare (type u32 len))
                         (setq bits (ldb (byte 64 lex) bits) nbits (wrap 7 (- nbits lex)))
                         (inf-refill-vars bits nbits in in-end)
                         (let ((dsym (inf-decode-fast *inf-dcount* *inf-dsym* *inf-dfast* 511 bits nbits in in-end)))
                           (declare (type (signed-byte 32) dsym))
                           (if (or (< dsym 0) (> dsym 29) (= *inf-error* 1))
                               (setq ret fmt-e-inflate done 1)
                               (let ((dex (aref *inf-dist-extra* dsym)))
                                 (declare (type (unsigned-byte 7) dex))
                                 (if (< nbits dex)
                                     (setq *inf-error* 1 ret fmt-e-inflate done 1)
                                     (let ((dist (wrap 32 (+ (aref *inf-dist-base* dsym) (wrap 32 (ldb (byte dex 0) bits))))))
                                       (declare (type u32 dist))
                                       (setq bits (ldb (byte 64 dex) bits) nbits (wrap 7 (- nbits dex)))
                                       (cond
                                         ((> dist (wrap 32 (- out out-start))) (setq ret fmt-e-inflate done 1))
                                         ((> len (wrap 32 (- out-end out))) (setq ret fmt-e-space done 1))
                                         (t (decomp-copy-match-flat out dist len)
                                            (setq out (wrap 32 (+ out len))))))))))))))))))
    (setq *inf-in* in *inf-out* out *inf-bits* bits *inf-nbits* nbits)
    ret))

(defun inf-fixed ()
  "a block with the fixed codes"
  (dotimes (s 288)
    (setf (aref *inf-lengths* s) (cond ((< s 144) 8) ((< s 256) 9) ((< s 280) 7) (t 8))))
  (inf-build-lit 288)
  (dotimes (s 30) (setf (aref *inf-lengths* (+ 288 s)) 5))
  (inf-build-dist 288 30)
  (inf-codes))

(defun inf-dynamic ()
  "a block with codes sent in its header"
  (let ((nlen (+ (inf-bits 5) 257)) (ndist (+ (inf-bits 5) 1)) (ncode (+ (inf-bits 4) 4)))
    (when (or (= *inf-error* 1) (> nlen 286) (> ndist 30)) (return-from inf-dynamic fmt-e-inflate))
    ;; the code length code, built in the literal tables for the moment
    (dotimes (i 19) (setf (aref *inf-lengths* i) 0))
    (dotimes (i ncode) (setf (aref *inf-lengths* (aref *inf-clen-order* i)) (inf-bits 3)))
    (when (= *inf-error* 1) (return-from inf-dynamic fmt-e-inflate))
    (unless (inf-build-lit 19) (return-from inf-dynamic fmt-e-inflate))
    ;; the code lengths of both codes, read into *inf-lengths* after the 19
    (let ((i 0) (total (+ nlen ndist)) (base 19))
      (declare (type (unsigned-byte 16) i))
      (loop while (< i total) do
        (let ((sym (inf-decode-lit)) (rep 0) (val 0))
          (declare (type (unsigned-byte 8) rep val))
          (cond ((or (< sym 0) (= *inf-error* 1)) (return-from inf-dynamic fmt-e-inflate))
                ((< sym 16) (setq rep 1 val sym))
                ((= sym 16)
                 (when (= i 0) (return-from inf-dynamic fmt-e-inflate))
                 (setq val (aref *inf-lengths* (+ base i -1)) rep (+ 3 (inf-bits 2))))
                ((= sym 17) (setq rep (+ 3 (inf-bits 3))))
                (t (setq rep (+ 11 (inf-bits 7)))))
          (when (or (= *inf-error* 1) (> (+ i rep) total)) (return-from inf-dynamic fmt-e-inflate))
          (dotimes (k rep) (setf (aref *inf-lengths* (+ base i k)) val))
          (setq i (+ i rep))))
      ;; move them to the front, then build both codes
      (dotimes (k total) (setf (aref *inf-lengths* k) (aref *inf-lengths* (+ base k))))
      (when (= (aref *inf-lengths* 256) 0) (return-from inf-dynamic fmt-e-inflate))
      (unless (and (inf-build-lit nlen) (inf-build-dist nlen ndist))
        (return-from inf-dynamic fmt-e-inflate))
      (inf-codes))))

(defun inflate (src n dst max)
  "the raw DEFLATE stream of N bytes at SRC into at most MAX bytes at DST
   -> the bytes written, or a negative error"
  (declare (type u32 src n dst max))
  (setq *inf-in* src *inf-in-end* (+ src n)
        *inf-out* dst *inf-out-start* dst *inf-out-end* (+ dst max)
        *inf-bits* 0 *inf-nbits* 0 *inf-error* 0)
  (loop
    (let* ((final (inf-bits 1)) (btype (inf-bits 2)))
      (when (= *inf-error* 1) (return fmt-e-inflate))
      (let ((r (case btype
                 (0 (inf-stored))
                 (1 (inf-fixed))
                 (2 (inf-dynamic))
                 (t fmt-e-inflate))))
        (cond ((= *inf-error* 1) (return fmt-e-inflate))
              ((/= r 0) (return r))
              ((= final 1)
               (inf-align-byte)
               (return (- *inf-out* dst))))))))

;; ADLER32 is defined in src/lib/adlerhw.lisp (native DEFINSN SIMD with 8-byte parallel SW fallback).
;; CRC32 is defined in src/core/crypto/crc-modes.lisp (hardware CLMUL/CRC32 with slicing-by-8 fallback).

(defun zlib-inflate (src n dst max)
  "the zlib stream of N bytes at SRC into at most MAX bytes at DST -> the
   bytes written, or a negative error (also for a wrong Adler-32)"
  (declare (type u32 src n dst max))
  (let ((cmf (mem-read 8 src)) (flg (mem-read 8 (+ src 1))))
    (if (or (< n 6) (/= (logand cmf 15) 8) (> (ash cmf -4) 7)
            (/= (mod (+ (* 256 cmf) flg) 31) 0) (logbitp 5 flg))
        fmt-e-inflate
        (let ((r (inflate (+ src 2) (- n 2) dst max)))
          (cond ((< r 0) r)
                ;; the checksum follows the last block, from the next byte boundary
                ((> 4 (- *inf-in-end* *inf-in*)) fmt-e-inflate)
                ((/= (mem-read 32 *inf-in*) (adler32 dst r)) fmt-e-inflate)
                (t r))))))
