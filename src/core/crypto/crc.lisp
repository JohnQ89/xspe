;;;; crc.lisp - carryless multiplication and reflected CRC-32 primitives in the core vocabulary.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

;; Carryless product of the low W bits of A and B, producing an unsigned 2W-bit value.
(defmacro clmul (w a b)
  (let ((va (gensym "A")) (vb (gensym "B")) (p (gensym "P")) (k (gensym "K")))
    `(let ((,va (wrap ,w ,a)) (,vb (wrap ,w ,b)) (,p 0))
       (declare (type (unsigned-byte ,(* 2 w)) ,va ,p)
                (type (unsigned-byte ,w) ,vb))
       (dotimes (,k ,w ,p)
         (when (/= (logand (ash ,vb (- ,k)) 1) 0)
           (setq ,p (logxor ,p (ash ,va ,k))))))))

;; Reflected 32-bit CRC over the low BITS bits of VAL starting from 32-bit CRC,
;; using reflected 32-bit generator polynomial POLY (#x82F63B78 for CRC-32C, #xEDB88320 for CRC-32).
(defmacro crc32-le (crc val bits poly)
  (let ((c (gensym "C")) (v (gensym "V")) (p (gensym "P")) (k (gensym "K")) (b (gensym "B")))
    `(let ((,c (wrap 32 ,crc)) (,v ,val) (,p (wrap 32 ,poly)))
       (declare (type u64 ,c ,v ,p))
       (dotimes (,k ,bits (wrap 32 ,c))
         (let ((,b (logand (logxor ,c ,v) 1)))
           (declare (type u64 ,b))
           (setq ,c (logxor (ash ,c -1) (if (= ,b 1) ,p 0))
                 ,v (ash ,v -1)))))))

;;; ---- Pure GF(2) CRC-32 folding & slicing-by-8 constant derivation (compile-time) ----------
;;; All folding and Barrett reduction constants are derived mathematically from the 33-bit
;;; normal generator polynomial POLY33 (#x104C11DB7 for IEEE CRC-32, #x11EDC6F41 for CRC-32C)
;;; so no precomputed magic constants are duplicated across emitters or runtime tables.

(eval-when (:compile-toplevel :load-toplevel :execute)

  (defun crc32-bitrev (x w)
    "Reverse the low W bits of non-negative integer X."
    (let ((r 0))
      (dotimes (i w r)
        (when (logbitp i x)
          (setq r (logior r (ash 1 (- w 1 i))))))))

  (defun crc32-poly-mod (n poly33)
    "Compute x^N mod POLY33 in GF(2)[x], returning a 32-bit normal remainder."
    (let ((r 1))
      (dotimes (i n r)
        (declare (ignore i))
        (setq r (ash r 1))
        (when (logbitp 32 r)
          (setq r (logxor r poly33))))))

  (defun crc32-fold-const (n poly33)
    "33-bit reflected folding constant for advancing a reflected CRC-32 state by N bits."
    (crc32-bitrev (crc32-poly-mod n poly33) 33))

  (defun crc32-barrett-mu (poly33)
    "33-bit reflected Barrett constant bitrev(floor(x^64 / POLY33), 33)."
    (let ((num (ash 1 64)) (q 0))
      (loop for shift from 32 downto 0 do
        (when (logbitp (+ shift 32) num)
          (setq num (logxor num (ash poly33 shift))
                q (logior q (ash 1 shift)))))
      (crc32-bitrev q 33)))

  (defun crc32-reflected-poly33 (poly33)
    "33-bit reflected generator polynomial bitrev(POLY33, 33)."
    (crc32-bitrev poly33 33))

  (defun crc32-put-u64-le (arr off val)
    (dotimes (i 8)
      (setf (aref arr (+ off i)) (ldb (byte 8 (* 8 i)) val))))

  (defun crc32-fold-table (poly33)
    "Build the 240-byte reflected folding & Barrett constants table for 33-bit normal POLY33:
       [  0.. 31] k_1024 pair duplicated across two 128-bit lanes (4x256-bit / 8x128-bit fold)
       [ 32.. 63] k_512  pair duplicated across two 128-bit lanes (2x256-bit / 4x128-bit fold)
       [ 64.. 95] k_256  pair duplicated across two 128-bit lanes (1x256-bit / 2x128-bit fold)
       [ 96..111] k_128  pair [k_128_lo, k_128_hi]                (1x128-bit fold)
       [112..127] [k_64, k_96]                                    (128->64 reduction)
       [128..143] [mu,   p_ref]                                   (64->32 Barrett reduction)
       [144..159] [#xFFFFFFFF, 0]                                 (low-32 mask)
       [160..191] k_2048 pair duplicated across two 128-bit lanes (8x256-bit fold)."
    (let ((tbl (make-array 240 :element-type '(unsigned-byte 8) :initial-element 0))
          (k2048-lo (crc32-fold-const (+ 2048 32) poly33))
          (k2048-hi (crc32-fold-const (- 2048 32) poly33))
          (k1024-lo (crc32-fold-const (+ 1024 32) poly33))
          (k1024-hi (crc32-fold-const (- 1024 32) poly33))
          (k512-lo  (crc32-fold-const (+ 512 32)  poly33))
          (k512-hi  (crc32-fold-const (- 512 32)  poly33))
          (k256-lo  (crc32-fold-const (+ 256 32)  poly33))
          (k256-hi  (crc32-fold-const (- 256 32)  poly33))
          (k128-lo  (crc32-fold-const (+ 128 32)  poly33))
          (k128-hi  (crc32-fold-const (- 128 32)  poly33))
          (k64      (crc32-fold-const 64 poly33))
          (k96      (crc32-fold-const 96 poly33))
          (mu       (crc32-barrett-mu poly33))
          (p-ref    (crc32-reflected-poly33 poly33)))
      (dolist (off '(0 16))
        (crc32-put-u64-le tbl off k1024-lo)
        (crc32-put-u64-le tbl (+ off 8) k1024-hi))
      (dolist (off '(32 48))
        (crc32-put-u64-le tbl off k512-lo)
        (crc32-put-u64-le tbl (+ off 8) k512-hi))
      (dolist (off '(64 80))
        (crc32-put-u64-le tbl off k256-lo)
        (crc32-put-u64-le tbl (+ off 8) k256-hi))
      (crc32-put-u64-le tbl 96  k128-lo)
      (crc32-put-u64-le tbl 104 k128-hi)
      (crc32-put-u64-le tbl 112 k64)
      (crc32-put-u64-le tbl 120 k96)
      (crc32-put-u64-le tbl 128 mu)
      (crc32-put-u64-le tbl 136 p-ref)
      (crc32-put-u64-le tbl 144 #xFFFFFFFF)
      (crc32-put-u64-le tbl 152 0)
      (dolist (off '(160 176))
        (crc32-put-u64-le tbl off k2048-lo)
        (crc32-put-u64-le tbl (+ off 8) k2048-hi))
      tbl))

  (defun crc32-slice8-table (poly-ref)
    "Build the 8x256 (2048-entry) slicing-by-8 reflected CRC-32 table for 32-bit reflected POLY-REF."
    (let ((tbl (make-array 2048 :element-type 'u32 :initial-element 0)))
      (dotimes (i 256)
        (let ((c i))
          (dotimes (b 8)
            (declare (ignore b))
            (setq c (if (logbitp 0 c) (logxor (ash c -1) poly-ref) (ash c -1))))
          (setf (aref tbl i) c)))
      (loop for s from 1 below 8 do
        (let ((base (* s 256)) (prev (* (- s 1) 256)))
          (dotimes (i 256)
            (let ((c (aref tbl (+ prev i))))
              (setf (aref tbl (+ base i))
                    (logxor (aref tbl (logand c #xFF)) (ash c -8)))))))
      tbl)))
