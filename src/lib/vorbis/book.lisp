;;;; book.lisp - the codebooks: their setup, their Huffman trees and their VQ vectors ([VORBIS1] 3, 9.2).
;;;; SPDX-License-Identifier: GPL-3.0-or-later AND BSD-3-Clause
;;;;
;;;; The codeword assignment and the refusal of an over- or underpopulated
;;;; tree are ports of _make_words in lib/sharedbook.c of [LIBVORBIS]
;;;; (Copyright (c) 2002-2020 Xiph.org Foundation, BSD).
;;;;
;;;; libvorbis's notice: Redistribution and use in source and binary forms,
;;;; with or without modification, are permitted provided that the following
;;;; conditions are met: - Redistributions of source code must retain the
;;;; above copyright notice, this list of conditions and the following
;;;; disclaimer. - Redistributions in binary form must reproduce the above
;;;; copyright notice, this list of conditions and the following disclaimer
;;;; in the documentation and/or other materials provided with the
;;;; distribution. - Neither the name of the Xiph.org Foundation nor the
;;;; names of its contributors may be used to endorse or promote products
;;;; derived from this software without specific prior written permission.
;;;; THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
;;;; ``AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
;;;; LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A
;;;; PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE FOUNDATION OR
;;;; CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
;;;; EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO,
;;;; PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR
;;;; PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF
;;;; LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING
;;;; NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
;;;; SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

(in-package :lib.vorbis)

(defstruct (vbooks (:conc-name bk-))
  (count 0 :type (unsigned-byte 32))
  (used-total 0 :type (unsigned-byte 32))   ; codewords of all books
  (mults-total 0 :type (unsigned-byte 32))  ; multiplicands of all books
  ;; by book
  (dim (make-array #.+vb-books+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-books+)))
  (entries (make-array #.+vb-books+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-books+)))
  (first (make-array #.+vb-books+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-books+)))
  (used (make-array #.+vb-books+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-books+)))
  (lookup (make-array #.+vb-books+ :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.+vb-books+)))
  (minimum (make-array #.+vb-books+ :element-type 'single-float :initial-element 0.0)
   :type (simple-array single-float (#.+vb-books+)))
  (delta (make-array #.+vb-books+ :element-type 'single-float :initial-element 0.0)
   :type (simple-array single-float (#.+vb-books+)))
  (seqp (make-array #.+vb-books+ :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.+vb-books+)))
  (mult-at (make-array #.+vb-books+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-books+)))
  (lookup-values (make-array #.+vb-books+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-books+)))
  ;; the codewords, by book from FIRST, sorted: left-justified, its entry, its length
  (code (make-array #.+vb-entries+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-entries+)))
  (entry (make-array #.+vb-entries+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-entries+)))
  (len (make-array #.+vb-entries+ :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.+vb-entries+)))
  ;; by book and the next 10 bits: entry * 64 + length, or 0
  (fast (make-array #.(* +vb-books+ (ash 1 +vb-fast+)) :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.(* +vb-books+ (ash 1 +vb-fast+)))))
  (mults (make-array #.+vb-mults+ :element-type '(unsigned-byte 16) :initial-element 0)
   :type (simple-array (unsigned-byte 16) (#.+vb-mults+)))
  ;; the lengths of the book being read, and the last vector read
  (lengths (make-array #.+vb-book-entries+ :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.+vb-book-entries+)))
  (vec (make-array 65536 :element-type 'single-float :initial-element 0.0)
   :type (simple-array single-float (65536)))
  (marker (make-array 33 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (33))))

(defun vb-book-lengths (br bk entries)
  "the codeword lengths of 3.2.1 into BK-LENGTHS (0: unused) -> 0, or a code"
  (declare (type vbr br) (type vbooks bk) (type u32 entries))
  (dotimes (i entries) (setf (aref (bk-lengths bk) i) 0))
  (if (= (br-flag br) 1)
      (let ((at 0) (length (+ (br-read br 5) 1)))
        (declare (type u32 at length))
        (loop while (< at entries) do
          (when (> length 32) (return-from vb-book-lengths +vorbis-e-codebook+))
          (let ((n (br-read br (vb-ilog (- entries at)))))
            (declare (type u32 n))
            (when (or (= (br-eop br) 1) (> n (- entries at))) (return-from vb-book-lengths +vorbis-e-codebook+))
            (dotimes (i n) (setf (aref (bk-lengths bk) (+ at i)) length))
            (incf at n)
            (incf length))))
      (let ((sparse (br-flag br)))
        (declare (type u32 sparse))
        (dotimes (i entries)
          (when (or (= sparse 0) (= (br-flag br) 1))
            (setf (aref (bk-lengths bk) i) (+ (br-read br 5) 1))))))
  (if (= (br-eop br) 1) +vorbis-e-codebook+ 0))

(defun vb-codewords (bk entries first)
  "assign the codewords: each used entry the lowest free one of its length, into the pool from FIRST -> the used
entries, or -1 for a tree that is over- or underpopulated, or -2 for a pool that is full"
  (declare (type vbooks bk) (type u32 entries first))
  (dotimes (i 33) (setf (aref (bk-marker bk) i) 0))
  (let ((count 0))
    (declare (type u32 count))
    (dotimes (i entries)
      (let ((length (aref (bk-lengths bk) i)))
        (declare (type u32 length))
        (when (> length 0)
          (let ((entry (aref (bk-marker bk) length)))
            (declare (type u64 entry))
            (when (and (< length 32) (/= (ash entry (- length)) 0)) (return-from vb-codewords -1))
            (when (>= (+ first count) #.+vb-entries+) (return-from vb-codewords -2))
            (setf (aref (bk-code bk) (+ first count)) (wrap 32 (ash entry (- 32 length)))
                  (aref (bk-entry bk) (+ first count)) i
                  (aref (bk-len bk) (+ first count)) length)
            (incf count)
            ;; the next free codeword of each shorter length
            (let ((j length))
              (declare (type s32 j))
              (loop while (> j 0) do
                (when (logbitp 0 (aref (bk-marker bk) j))
                  (if (= j 1)
                      (setf (aref (bk-marker bk) 1) (wrap 64 (+ (aref (bk-marker bk) 1) 1)))
                      (setf (aref (bk-marker bk) j) (wrap 64 (ash (aref (bk-marker bk) (- j 1)) 1))))
                  (return))
                (setf (aref (bk-marker bk) j) (wrap 64 (+ (aref (bk-marker bk) j) 1)))
                (decf j)))
            ;; and of each longer one that hung below the codeword taken
            (let ((j (+ length 1)))
              (declare (type u32 j))
              (loop while (< j 33) do
                (unless (= (ash (aref (bk-marker bk) j) -1) entry) (return))
                (setq entry (aref (bk-marker bk) j))
                (setf (aref (bk-marker bk) j) (wrap 64 (ash (aref (bk-marker bk) (- j 1)) 1)))
                (incf j)))))))
    ;; a single codeword of one bit is allowed (3.2.1, errata 20150226); of another length it is not
    (cond ((= count 1)
           (unless (= (aref (bk-len bk) first) 1) (return-from vb-codewords -1)))
          ((> count 1)
           (do ((i 1 (+ i 1))) ((>= i 33))
             (unless (= (logand (aref (bk-marker bk) i) (ash #xFFFFFFFF (- (- 32 i)))) 0)
               (return-from vb-codewords -1)))))
    count))

(defun vb-sift (bk first root n)
  "heap order by codeword, of the N pool entries at FIRST, from ROOT down"
  (declare (type vbooks bk) (type u32 first root n))
  (let ((r root))
    (declare (type u32 r))
    (loop
      (let ((c (+ (* 2 r) 1)))
        (declare (type u32 c))
        (when (>= c n) (return))
        (when (and (< (+ c 1) n) (< (aref (bk-code bk) (+ first c)) (aref (bk-code bk) (+ first c 1))))
          (incf c))
        (unless (< (aref (bk-code bk) (+ first r)) (aref (bk-code bk) (+ first c))) (return))
        (vb-swap bk (+ first r) (+ first c))
        (setq r c)))))

(defun vb-swap (bk i j)
  (declare (type vbooks bk) (type u32 i j))
  (rotatef (aref (bk-code bk) i) (aref (bk-code bk) j))
  (rotatef (aref (bk-entry bk) i) (aref (bk-entry bk) j))
  (rotatef (aref (bk-len bk) i) (aref (bk-len bk) j))
  nil)

(defun vb-sort (bk first n)
  (declare (type vbooks bk) (type u32 first n))
  (do ((i (- (floor n 2) 1) (- i 1))) ((< i 0))
    (declare (type s32 i))
    (vb-sift bk first i n))
  (do ((m (- n 1) (- m 1))) ((< m 1))
    (declare (type s32 m))
    (vb-swap bk first (+ first m))
    (vb-sift bk first 0 m))
  nil)

(defun vb-fast-table (bk b)
  (declare (type vbooks bk) (type u32 b))
  (let ((base (* b #.(ash 1 +vb-fast+))))
    (declare (type u32 base))
    (dotimes (i #.(ash 1 +vb-fast+)) (setf (aref (bk-fast bk) (+ base i)) 0))
    (dotimes (i (aref (bk-used bk) b))
      (let* ((k (+ (aref (bk-first bk) b) i))
             (len (aref (bk-len bk) k)))
        (declare (type u32 k len))
        (when (<= len #.+vb-fast+)
          (let ((at (vb-rev32 (aref (bk-code bk) k)))
                (value (logior (ash (aref (bk-entry bk) k) 6) len)))
            (declare (type u32 at value))
            (loop while (< at #.(ash 1 +vb-fast+)) do
              (setf (aref (bk-fast bk) (+ base at)) value)
              (incf at (ash 1 len))))))))
  nil)

(defun vb-book-setup (br bk b)
  "read codebook B -> 0, or a code"
  (declare (type vbr br) (type vbooks bk) (type u32 b))
  (unless (= (br-read br 24) #x564342) (return-from vb-book-setup +vorbis-e-codebook+))
  (let ((dim (br-read br 16))
        (entries (br-read br 24)))
    (declare (type u32 dim entries))
    ;; as [LIBVORBIS] vorbis_staticbook_unpack bounds them
    (when (or (= (br-eop br) 1) (= dim 0) (= entries 0) (> (+ (vb-ilog dim) (vb-ilog entries)) 24))
      (return-from vb-book-setup +vorbis-e-codebook+))
    (when (> entries #.+vb-book-entries+) (return-from vb-book-setup +vorbis-e-capacity+))
    (setf (aref (bk-dim bk) b) dim
          (aref (bk-entries bk) b) entries)
    (let ((r (vb-book-lengths br bk entries)))
      (declare (type s32 r))
      (unless (= r 0) (return-from vb-book-setup r)))
    (let* ((first (bk-used-total bk))
           (used (vb-codewords bk entries first)))
      (declare (type u32 first) (type s32 used))
      (when (= used -1) (return-from vb-book-setup +vorbis-e-codebook+))
      (when (= used -2) (return-from vb-book-setup +vorbis-e-capacity+))
      (setf (aref (bk-first bk) b) first
            (aref (bk-used bk) b) used
            (bk-used-total bk) (+ first used))
      (vb-sort bk first used)
      (vb-fast-table bk b))
    (let ((lookup (br-read br 4)))
      (declare (type u32 lookup))
      (when (or (= (br-eop br) 1) (> lookup 2)) (return-from vb-book-setup +vorbis-e-codebook+))
      (setf (aref (bk-lookup bk) b) lookup)
      (unless (= lookup 0)
        (setf (aref (bk-minimum bk) b) (vb-float32 (br-read br 32)))
        (setf (aref (bk-delta bk) b) (vb-float32 (br-read br 32)))
        (let ((bits (+ (br-read br 4) 1)))
          (declare (type u32 bits))
          (setf (aref (bk-seqp bk) b) (br-flag br))
          (let ((n (if (= lookup 1) (vb-lookup1-values entries dim) (* entries dim)))
                (at (bk-mults-total bk)))
            (declare (type u32 n at))
            (when (> (+ at n) #.+vb-mults+) (return-from vb-book-setup +vorbis-e-capacity+))
            (setf (aref (bk-mult-at bk) b) at
                  (aref (bk-lookup-values bk) b) n
                  (bk-mults-total bk) (+ at n))
            (dotimes (i n) (setf (aref (bk-mults bk) (+ at i)) (br-read br bits)))))))
    (if (= (br-eop br) 1) +vorbis-e-codebook+ 0)))

(defun vb-scalar (br bk b)
  "read a codeword of book B -> its entry, or -1 at the end of the packet (3.3)"
  (declare (type vbr br) (type vbooks bk) (type u32 b))
  (let ((used (aref (bk-used bk) b))
        (first (aref (bk-first bk) b)))
    (declare (type u32 used first))
    (cond ((= used 1)                          ; one bit, either value (errata 20150226)
           (if (= (br-skip br 1) 1) (aref (bk-entry bk) first) -1))
          ((= used 0) (setf (br-eop br) 1) -1)
          (t
           (let ((f (aref (bk-fast bk) (+ (* b #.(ash 1 +vb-fast+)) (br-peek br #.+vb-fast+)))))
             (declare (type u32 f))
             (if (/= f 0)
                 (if (= (br-skip br (logand f 63)) 1) (ash f -6) -1)
                 (let ((x (vb-rev32 (br-peek br 32)))
                       (lo first)
                       (hi (+ first used)))
                   (declare (type u32 x lo hi))
                   ;; the greatest codeword not above X: the tree is full, so it is X's prefix
                   (loop while (> (- hi lo) 1) do
                     (let ((mid (ash (+ lo hi) -1)))
                       (declare (type u32 mid))
                       (if (<= (aref (bk-code bk) mid) x) (setq lo mid) (setq hi mid))))
                   (if (= (br-skip br (aref (bk-len bk) lo)) 1) (aref (bk-entry bk) lo) -1))))))))

(defun vb-vector (br bk b)
  "read a codeword of book B and put its vector in BK-VEC (3.2.1) -> 1, or 0 at the end of the packet"
  (declare (type vbr br) (type vbooks bk) (type u32 b))
  (let ((entry (vb-scalar br bk b)))
    (declare (type s32 entry))
    (if (< entry 0)
        0
        (progn (vb-unpack bk b entry) 1))))

(defun vb-unpack (bk b entry)
  "the VQ vector of ENTRY of book B (lookup type 1 or 2) into BK-VEC"
  (declare (type vbooks bk) (type u32 b entry))
  (let ((dim (aref (bk-dim bk) b))
        (n (aref (bk-lookup-values bk) b))
        (at (aref (bk-mult-at bk) b))
        (minimum (aref (bk-minimum bk) b))
        (delta (aref (bk-delta bk) b))
        (seqp (aref (bk-seqp bk) b))
        (lattice (if (= (aref (bk-lookup bk) b) 1) 1 0))
        (last 0.0)
        (div 1))
    (declare (type u32 dim n at seqp lattice) (type single-float minimum delta last) (type u64 div))
    (dotimes (i dim)
      (let* ((off (if (= lattice 1) (mod (floor entry div) n) (+ (* entry dim) i)))
             (v (+ (* (float (aref (bk-mults bk) (+ at off)) 1.0) delta) minimum last)))
        (declare (type u32 off) (type single-float v))
        (setf (aref (bk-vec bk) i) v)
        (when (= seqp 1) (setq last v))
        (when (= lattice 1)
          ;; past the entries the quotient is 0 whatever DIV is, so DIV stops there
          (setq div (min (* div n) #x1000000))))))
  nil)
