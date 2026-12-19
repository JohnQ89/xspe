;;;; deflate.lisp - DEFLATE (RFC 1951) and zlib (RFC 1950) compression, guest to guest: LZ77 over a hash chain, the fixed Huffman codes.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; inflate.lisp's other half, for what a machine writes that its program
;;;; inflates (the Mii's parts: miifile.lisp). One block of the fixed codes
;;;; (BTYPE 01): each place takes the longest match among the last
;;;; +DEFLATE-CHAIN+ places of the same three bytes in the 32 KiB window, a
;;;; literal when none is 3 bytes or more. On data of long runs and repeats
;;;; (a GPU's blocks of one colour, a mesh's grid) it comes within an eighth
;;;; of zlib's level 6, which builds its own codes; there is no lazy match.
;;;;
;;;; (zlib-deflate src n dst room): the N bytes at SRC as a zlib stream at DST
;;;; (the header 78 9C, the block, the Adler-32) -> its bytes, or 0 when it
;;;; takes more than ROOM (the caller stores the bytes instead).

(in-package :lib)

(defconstant +deflate-window+ 32768)
(defconstant +deflate-chain+ 128)                  ; the places of a hash a match is sought in
(defconstant +deflate-hash-bits+ 15)

(defmacro make-dfl-fix-table ()
  "Compile-time fixed Huffman table: entry = (rev-code << 4) | nbits for symbols 0..287 [RFC 1951 3.2.6]."
  (flet ((rev (v n)
           (let ((r 0))
             (dotimes (i n r)
               (when (logbitp i v) (setq r (logior r (ash 1 (- n 1 i)))))))))
    `(make-array 288 :element-type '(unsigned-byte 16)
                 :initial-contents
                 ',(loop for s below 288 collect
                     (multiple-value-bind (c n)
                         (cond ((< s 144) (values (+ #x30 s) 8))
                               ((< s 256) (values (+ #x190 (- s 144)) 9))
                               ((< s 280) (values (- s 256) 7))
                               (t (values (+ #xC0 (- s 280)) 8)))
                       (logior (ash (rev c n) 4) n))))))

(defmacro make-dfl-rev5-table ()
  "Compile-time 5-bit reversal table for fixed distance codes 0..31."
  `(make-array 32 :element-type '(unsigned-byte 8)
               :initial-contents
               ',(loop for d below 32 collect
                   (let ((r 0))
                     (dotimes (i 5 r)
                       (when (logbitp i d) (setq r (logior r (ash 1 (- 4 i))))))))))

(declaim (type (simple-array (unsigned-byte 32) (32768)) *dfl-head* *dfl-prev*)
         (type (simple-array (unsigned-byte 16) (288)) *dfl-fix-code*)
         (type (simple-array (unsigned-byte 8) (32)) *dfl-rev5*)
         (type (unsigned-byte 64) *dfl-bits*)
         (type (unsigned-byte 32) *dfl-out* *dfl-end* *dfl-count* *dfl-full*))
;; the last place + 1 of each hash, and each place's previous of its hash (by place mod the window)
(defparameter *dfl-head* (make-array 32768 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dfl-prev* (make-array 32768 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dfl-fix-code* (make-dfl-fix-table))
(defparameter *dfl-rev5* (make-dfl-rev5-table))
(defparameter *dfl-out* 0)                         ; the next byte written
(defparameter *dfl-end* 0)                         ; past the room
(defparameter *dfl-bits* 0)                        ; bits not yet written, from bit 0
(defparameter *dfl-count* 0)
(defparameter *dfl-full* 0)                        ; 1: the room ran out

(defun dfl-put (v n)
  "N bits of V, least significant first"
  (declare (type (unsigned-byte 32) v n))
  (setq *dfl-bits* (logior *dfl-bits* (ash (the u64 (logand v (- (ash 1 n) 1))) *dfl-count*))
        *dfl-count* (+ *dfl-count* n))
  (when (>= *dfl-count* 32)
    (if (<= 4 (- *dfl-end* *dfl-out*))
        (progn (mem-write 32 *dfl-out* (wrap 32 *dfl-bits*) :le)
               (setq *dfl-out* (+ *dfl-out* 4)
                     *dfl-bits* (ash *dfl-bits* -32)
                     *dfl-count* (- *dfl-count* 32)))
        (loop while (>= *dfl-count* 8) do
          (if (< *dfl-out* *dfl-end*)
              (progn (mem-write 8 *dfl-out* (logand (wrap 32 *dfl-bits*) #xFF)) (setq *dfl-out* (+ *dfl-out* 1)))
              (setq *dfl-full* 1))
          (setq *dfl-bits* (ash *dfl-bits* -8) *dfl-count* (- *dfl-count* 8)))))
  nil)

(defun dfl-flush ()
  "Flush remaining complete bytes and pad any partial final byte to a byte boundary."
  (when (> (logand *dfl-count* 7) 0)
    (setq *dfl-count* (+ *dfl-count* (- 8 (logand *dfl-count* 7)))))
  (loop while (>= *dfl-count* 8) do
    (if (< *dfl-out* *dfl-end*)
        (progn (mem-write 8 *dfl-out* (logand (wrap 32 *dfl-bits*) #xFF)) (setq *dfl-out* (+ *dfl-out* 1)))
        (setq *dfl-full* 1))
    (setq *dfl-bits* (ash *dfl-bits* -8) *dfl-count* (- *dfl-count* 8)))
  nil)

(defun dfl-symbol (s)
  "literal/length symbol S in the fixed code [RFC 1951 3.2.6]"
  (declare (type (unsigned-byte 32) s))
  (let ((e (aref *dfl-fix-code* s)))
    (declare (type (unsigned-byte 32) e))
    (dfl-put (ash e -4) (logand e 15))))

;; the lengths' and the distances' base values and extra bits [RFC 1951 3.2.5]
(declaim (type (simple-array (unsigned-byte 16) (29)) *dfl-len-base*)
         (type (simple-array (unsigned-byte 8) (29)) *dfl-len-extra*)
         (type (simple-array (unsigned-byte 16) (30)) *dfl-dist-base*)
         (type (simple-array (unsigned-byte 8) (30)) *dfl-dist-extra*))
(defparameter *dfl-len-base*
  (make-array 29 :element-type '(unsigned-byte 16)
   :initial-contents '(3 4 5 6 7 8 9 10 11 13 15 17 19 23 27 31 35 43 51 59 67 83 99 115 131 163 195 227 258)))
(defparameter *dfl-len-extra*
  (make-array 29 :element-type '(unsigned-byte 8)
   :initial-contents '(0 0 0 0 0 0 0 0 1 1 1 1 2 2 2 2 3 3 3 3 4 4 4 4 5 5 5 5 0)))
(defparameter *dfl-dist-base*
  (make-array 30 :element-type '(unsigned-byte 16)
   :initial-contents '(1 2 3 4 5 7 9 13 17 25 33 49 65 97 129 193 257 385 513 769 1025 1537 2049 3073 4097 6145
                       8193 12289 16385 24577)))
(defparameter *dfl-dist-extra*
  (make-array 30 :element-type '(unsigned-byte 8)
   :initial-contents '(0 0 0 0 1 1 2 2 3 3 4 4 5 5 6 6 7 7 8 8 9 9 10 10 11 11 12 12 13 13)))

(defun dfl-match (len dist)
  "a match of LEN bytes (3 to 258) DIST back (1 to 32768)"
  (declare (type (unsigned-byte 32) len dist))
  (let ((l 28) (d 29))
    (declare (type (unsigned-byte 32) l d))
    (loop while (> (aref *dfl-len-base* l) len) do (setq l (- l 1)))
    (dfl-symbol (+ 257 l))
    (dfl-put (- len (aref *dfl-len-base* l)) (aref *dfl-len-extra* l))
    (loop while (> (aref *dfl-dist-base* d) dist) do (setq d (- d 1)))
    ;; distance codes are 5 bits, sent as a Huffman code is
    (dfl-put (aref *dfl-rev5* d) 5)
    (dfl-put (- dist (aref *dfl-dist-base* d)) (aref *dfl-dist-extra* d)))
  nil)

(defmacro dfl-hash (ea)
  `(logand (ash (wrap 32 (* (logior (ash (mem-read 8 ,ea) 16) (ash (mem-read 8 (+ ,ea 1)) 8) (mem-read 8 (+ ,ea 2)))
                            #x9E3779B1))
                (- (- 32 +deflate-hash-bits+)))
           (- (ash 1 +deflate-hash-bits+) 1)))

(defun deflate-fixed (src n dst room)
  "the N bytes at SRC as one final DEFLATE block of the fixed codes at DST -> its bytes, or 0 when they take more
   than ROOM"
  (declare (type (unsigned-byte 32) src n dst room))
  (setq *dfl-out* dst *dfl-end* (+ dst room) *dfl-bits* 0 *dfl-count* 0 *dfl-full* 0)
  (dotimes (i (ash 1 +deflate-hash-bits+)) (setf (aref *dfl-head* i) 0))
  (dfl-put 1 1)                                    ; BFINAL
  (dfl-put 1 2)                                    ; BTYPE 01: the fixed codes
  (let ((at 0))
    (declare (type (unsigned-byte 32) at))
    (loop while (and (< at n) (= *dfl-full* 0)) do
      (let ((best 0) (dist 0))
        (declare (type (unsigned-byte 32) best dist))
        (when (<= (+ at 3) n)
          (let* ((h (dfl-hash (+ src at))) (cand (aref *dfl-head* h)) (tries 0) (most (min 258 (- n at))))
            (declare (type (unsigned-byte 32) h cand tries most))
            ;; candidates are places + 1, nearest first, within the window
            (loop while (and (/= cand 0) (< tries +deflate-chain+) (<= (- at (- cand 1)) +deflate-window+)
                             (< best most))
                  do (let ((c (- cand 1)))
                       (declare (type (unsigned-byte 32) c))
                       (when (or (= best 0) (= (mem-read 8 (+ src c best)) (mem-read 8 (+ src at best))))
                         (let ((len 0))
                           (declare (type (unsigned-byte 32) len))
                           (loop while (and (<= (+ len 8) most)
                                            (= (mem-read 64 (+ src c len) :le) (mem-read 64 (+ src at len) :le)))
                                 do (setq len (+ len 8)))
                           (loop while (and (< len most) (= (mem-read 8 (+ src c len)) (mem-read 8 (+ src at len))))
                                 do (setq len (+ len 1)))
                           (when (> len best) (setq best len dist (- at c)))))
                       (let ((p (aref *dfl-prev* (logand c (- +deflate-window+ 1)))))
                         (declare (type (unsigned-byte 32) p))
                         ;; a chain that goes forward again has wrapped past the window
                         (setq cand (if (< p cand) p 0)))
                       (setq tries (+ tries 1))))))
        (let ((take (if (>= best 3) best 1)))
          (declare (type (unsigned-byte 32) take))
          (if (>= best 3) (dfl-match best dist) (dfl-symbol (mem-read 8 (+ src at))))
          ;; every place taken goes into its hash's chain
          (dotimes (k take)
            (let ((p (+ at k)))
              (declare (type (unsigned-byte 32) p))
              (when (<= (+ p 3) n)
                (let ((h (dfl-hash (+ src p))))
                  (declare (type (unsigned-byte 32) h))
                  (setf (aref *dfl-prev* (logand p (- +deflate-window+ 1))) (aref *dfl-head* h)
                        (aref *dfl-head* h) (+ p 1))))))
          (setq at (+ at take))))))
  (dfl-symbol 256)                                 ; the block's end
  (dfl-flush)
  (if (= *dfl-full* 0) (- *dfl-out* dst) 0))

(defun zlib-deflate (src n dst room)
  "the N bytes at SRC as a zlib stream at DST: 78 9C, a DEFLATE block of the fixed codes, the Adler-32 big-endian
   -> its bytes, or 0 when it takes more than ROOM"
  (declare (type (unsigned-byte 32) src n dst room))
  (if (< room 6)
      0
      (let ((body (deflate-fixed src n (+ dst 2) (- room 6))))
        (declare (type (unsigned-byte 32) body))
        (if (= body 0)
            0
            (let ((a (adler32 src n)) (end (+ dst 2 body)))
              (declare (type (unsigned-byte 32) a end))
              (mem-write 8 dst #x78) (mem-write 8 (+ dst 1) #x9C)
              (dotimes (i 4) (mem-write 8 (+ end i) (ldb (byte 8 (- 24 (* 8 i))) a)))
              (+ body 6))))))
