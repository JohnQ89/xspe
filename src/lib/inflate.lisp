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

(defmacro decomp-fill-byte (dst-ea byte len addr-type wr8 wr16 wr32 wr64)
  "Write LEN copies of BYTE at DST-EA using 64-bit broadcast writes (exact length, zero overrun)."
  (let ((d (gensym "D")) (b (gensym "B")) (n (gensym "N")) (w (gensym "W")) (i (gensym "I")))
    `(let* ((,d ,dst-ea) (,b ,byte) (,n ,len)
            (,w (wrap 64 (* (the u64 ,b) #x0101010101010101)))
            (,i 0))
       (declare (type ,addr-type ,d) (type u8 ,b) (type u32 ,n ,i) (type u64 ,w))
       (loop while (<= (+ ,i 32) ,n) do
         (,wr64 (+ ,d ,i) ,w)
         (,wr64 (+ ,d ,i 8) ,w)
         (,wr64 (+ ,d ,i 16) ,w)
         (,wr64 (+ ,d ,i 24) ,w)
         (setq ,i (+ ,i 32)))
       (loop while (<= (+ ,i 8) ,n) do
         (,wr64 (+ ,d ,i) ,w)
         (setq ,i (+ ,i 8)))
       (when (<= (+ ,i 4) ,n)
         (,wr32 (+ ,d ,i) (ldb (byte 32 0) ,w))
         (setq ,i (+ ,i 4)))
       (when (<= (+ ,i 2) ,n)
         (,wr16 (+ ,d ,i) (ldb (byte 16 0) ,w))
         (setq ,i (+ ,i 2)))
       (when (< ,i ,n)
         (,wr8 (+ ,d ,i) ,b)))))

(defmacro decomp-copy-match (dst-ea off len addr-type rd8 rd16 rd32 rd64 wr8 wr16 wr32 wr64)
  "Copy LEN bytes from DST-EA - OFF to DST-EA with exact overlap semantics (no overrun past LEN)."
  (let ((d (gensym "D")) (o (gensym "O")) (n (gensym "N")) (i (gensym "I"))
        (s (gensym "S")) (step (gensym "STEP")) (chunk (gensym "CHUNK")) (k (gensym "K")))
    `(let ((,d ,dst-ea) (,o ,off) (,n ,len) (,i 0))
       (declare (type ,addr-type ,d) (type u32 ,o ,n ,i))
       (cond
         ((>= ,o 8)
          (let ((,s (- ,d ,o)))
            (declare (type ,addr-type ,s))
            (when (>= ,o 32)
              (loop while (<= (+ ,i 32) ,n) do
                (,wr64 (+ ,d ,i) (,rd64 (+ ,s ,i)))
                (,wr64 (+ ,d ,i 8) (,rd64 (+ ,s ,i 8)))
                (,wr64 (+ ,d ,i 16) (,rd64 (+ ,s ,i 16)))
                (,wr64 (+ ,d ,i 24) (,rd64 (+ ,s ,i 24)))
                (setq ,i (+ ,i 32))))
            (loop while (<= (+ ,i 8) ,n) do
              (,wr64 (+ ,d ,i) (,rd64 (+ ,s ,i)))
              (setq ,i (+ ,i 8)))
            (when (<= (+ ,i 4) ,n)
              (,wr32 (+ ,d ,i) (,rd32 (+ ,s ,i)))
              (setq ,i (+ ,i 4)))
            (when (<= (+ ,i 2) ,n)
              (,wr16 (+ ,d ,i) (,rd16 (+ ,s ,i)))
              (setq ,i (+ ,i 2)))
            (when (< ,i ,n)
              (,wr8 (+ ,d ,i) (,rd8 (+ ,s ,i))))))
         ((= ,o 1)
          (decomp-fill-byte ,d (,rd8 (- ,d 1)) ,n ,addr-type ,wr8 ,wr16 ,wr32 ,wr64))
         (t
          (let ((,step ,o))
            (declare (type u32 ,step))
            (loop while (and (< ,i ,n) (< ,step 8)) do
              (let ((,chunk (min ,step (- ,n ,i))))
                (declare (type u32 ,chunk))
                (dotimes (,k ,chunk)
                  (,wr8 (+ ,d ,i ,k) (,rd8 (- (+ ,d ,i ,k) ,step))))
                (setq ,i (+ ,i ,chunk) ,step (* ,step 2))))
            (loop while (<= (+ ,i 8) ,n) do
              (,wr64 (+ ,d ,i) (,rd64 (- (+ ,d ,i) ,step)))
              (setq ,i (+ ,i 8)))
            (when (<= (+ ,i 4) ,n)
              (,wr32 (+ ,d ,i) (,rd32 (- (+ ,d ,i) ,step)))
              (setq ,i (+ ,i 4)))
            (when (<= (+ ,i 2) ,n)
              (,wr16 (+ ,d ,i) (,rd16 (- (+ ,d ,i) ,step)))
              (setq ,i (+ ,i 2)))
            (when (< ,i ,n)
              (,wr8 (+ ,d ,i) (,rd8 (- (+ ,d ,i) ,step))))))))))

(defmacro decomp-copy-match-flat (dst-ea off len)
  `(decomp-copy-match ,dst-ea ,off ,len u32
                      lib-flat-r8 lib-flat-r16 lib-flat-r32 lib-flat-r64
                      lib-flat-w8 lib-flat-w16 lib-flat-w32 lib-flat-w64))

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
     (if (<= 4 (- ,in-end ,in))
         (setq ,bits (logior ,bits (ash (the u64 (mem-read 32 ,in :le)) ,nbits))
               ,in (+ ,in 4)
               ,nbits (+ ,nbits 32))
         (loop while (and (<= ,nbits 56) (< ,in ,in-end)) do
           (setq ,bits (logior ,bits (ash (the u64 (mem-read 8 ,in)) ,nbits))
                 ,in (+ ,in 1)
                 ,nbits (+ ,nbits 8))))))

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
                   (setq ,bits (ash ,bits (- ,clen))
                         ,nbits (- ,nbits ,clen))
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
        (bits *inf-bits*) (nbits *inf-nbits*) (ret 0))
    (declare (type u32 in in-end out out-start out-end)
             (type u64 bits) (type (unsigned-byte 7) nbits)
             (type (signed-byte 32) ret))
    (loop
      (inf-refill-vars bits nbits in in-end)
      (let ((sym (inf-decode-fast *inf-lcount* *inf-lsym* *inf-lfast* 1023 bits nbits in in-end)))
        (declare (type (signed-byte 32) sym))
        (cond ((or (< sym 0) (= *inf-error* 1)) (setq ret fmt-e-inflate) (return))
              ((< sym 256)
               (if (< out out-end)
                   (progn (mem-write 8 out (wrap 8 sym)) (setq out (+ out 1)))
                   (progn (setq ret fmt-e-space) (return))))
              ((= sym 256) (setq ret 0) (return))
              ((> sym 285) (setq ret fmt-e-inflate) (return))
              (t
               (let* ((li (- sym 257))
                      (lex (aref *inf-len-extra* li)))
                 (declare (type u32 li) (type (unsigned-byte 7) lex))
                 (when (< nbits lex) (setq *inf-error* 1 ret fmt-e-inflate) (return))
                 (let ((len (+ (aref *inf-len-base* li) (wrap 32 (ldb (byte lex 0) bits)))))
                   (declare (type u32 len))
                   (setq bits (ash bits (- lex)) nbits (- nbits lex))
                   (inf-refill-vars bits nbits in in-end)
                   (let ((dsym (inf-decode-fast *inf-dcount* *inf-dsym* *inf-dfast* 511 bits nbits in in-end)))
                     (declare (type (signed-byte 32) dsym))
                     (when (or (< dsym 0) (> dsym 29) (= *inf-error* 1))
                       (setq ret fmt-e-inflate) (return))
                     (let ((dex (aref *inf-dist-extra* dsym)))
                       (declare (type (unsigned-byte 7) dex))
                       (when (< nbits dex) (setq *inf-error* 1 ret fmt-e-inflate) (return))
                       (let ((dist (+ (aref *inf-dist-base* dsym) (wrap 32 (ldb (byte dex 0) bits)))))
                         (declare (type u32 dist))
                         (setq bits (ash bits (- dex)) nbits (- nbits dex))
                         (when (> dist (- out out-start)) (setq ret fmt-e-inflate) (return))
                         (when (> len (- out-end out)) (setq ret fmt-e-space) (return))
                         (decomp-copy-match-flat out dist len)
                         (setq out (+ out len)))))))))))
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

(defun adler32 (ea n)
  (declare (type u32 ea n))
  (let ((a 1) (b 0) (pos 0))
    (declare (type u32 a b pos))
    ;; NMAX = 5552: largest block without 32-bit unsigned overflow of B
    (loop while (< pos n) do
      (let ((chunk (min 5552 (- n pos))) (k 0))
        (declare (type u32 chunk k))
        (loop while (<= (+ k 8) chunk) do
          (let* ((w (mem-read 64 (+ ea pos) :le))
                 (lo (wrap 32 w)) (hi (wrap 32 (ash w -32)))
                 (d0 (logand lo #xFF)) (d1 (logand (ash lo -8) #xFF))
                 (d2 (logand (ash lo -16) #xFF)) (d3 (ash lo -24))
                 (d4 (logand hi #xFF)) (d5 (logand (ash hi -8) #xFF))
                 (d6 (logand (ash hi -16) #xFF)) (d7 (ash hi -24))
                 (sum8 (+ (+ d0 d1) (+ d2 d3) (+ d4 d5) (+ d6 d7)))
                 (wsum (+ (ash d0 3) (* d1 7) (* d2 6) (* d3 5) (ash d4 2) (* d5 3) (ash d6 1) d7)))
            (declare (type u64 w) (type u32 lo hi d0 d1 d2 d3 d4 d5 d6 d7 sum8 wsum))
            (setq b (+ b (ash a 3) wsum)
                  a (+ a sum8)))
          (setq k (+ k 8) pos (+ pos 8)))
        (loop while (< k chunk) do
          (setq a (+ a (mem-read 8 (+ ea pos))) b (+ b a) k (+ k 1) pos (+ pos 1)))
        (setq a (mod a 65521) b (mod b 65521))))
    (logior (ash b 16) a)))

(defun crc32 (ea n)
  "the CRC-32 of the N bytes at EA, as zip and gzip check their members: the reflected polynomial EDB88320h,
   kept and given back inverted [APPNOTE 4.4.7]"
  (declare (type u32 ea n))
  (let ((c #xFFFFFFFF))
    (declare (type u32 c))
    (dotimes (i n)
      (setq c (logxor c (mem-read 8 (+ ea i))))
      (dotimes (b 8) (setq c (if (logbitp 0 c) (logxor (ash c -1) #xEDB88320) (ash c -1)))))
    (logxor c #xFFFFFFFF)))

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
