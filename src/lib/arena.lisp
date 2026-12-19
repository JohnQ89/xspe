;;;; arena.lisp - guest address arenas: a range cut into granules, allocated first fit at an alignment.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; An arena is a range of guest addresses cut into granules of 2^SHIFT
;;;; bytes (4 KiB, 64 KiB, ...), at most ARENA-MAX-GRANULES of them. LEN
;;;; holds an allocation's length in granules at its first granule; USED
;;;; marks every granule in use. It says which addresses are handed out:
;;;; the machine maps all of guest memory, so nothing is mapped here.
;;;;
;;;;   (arena-alloc a size align)  SIZE bytes, rounded up to granules, at an
;;;;                               address ALIGN-aligned (at least a granule)
;;;;                               from the arena's base, first fit -> the
;;;;                               address, 0 when there is no room
;;;;   (arena-take a addr size)    the granules of [ADDR, ADDR+SIZE) as one
;;;;                               allocation, when ADDR is on a granule and
;;;;                               all of them are free -> ADDR, else 0
;;;;   (arena-free a addr)         the allocation that starts at ADDR given
;;;;                               back -> its size in bytes, 0 for none
;;;;   (arena-owns a addr)         ADDR starts an allocation
;;;;   (arena-holds a addr)        ADDR lies inside an allocation
;;;;   (arena-start a addr)        the start of the allocation ADDR lies in,
;;;;                               0 for none
;;;;
;;;; Its users: the PS3's LV2 and HLE (src/sys/ps3/lv2/alloc.lisp) and the
;;;; Xbox Series X|S's XMem (src/os/xbox/hle/xmem.lisp).

(in-package :lib)

(defconstant arena-max-granules 32768)

(defstruct (arena (:conc-name arena-))
  (base 0 :type (unsigned-byte 32))
  (shift 12 :type (unsigned-byte 8))          ; granule = 2^shift bytes
  (count 0 :type (unsigned-byte 32))          ; granules in the arena
  (used-bytes 0 :type (unsigned-byte 32))
  (len (make-array 32768 :element-type '(unsigned-byte 16) :initial-element 0)
   :type (simple-array (unsigned-byte 16) (32768)))
  (used (make-array 32768 :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (32768))))

(defun arena-size (a)
  (declare (type arena a))
  (let ((shift (logand (arena-shift a) 31)))
    (declare (type (unsigned-byte 5) shift))
    (ash (the u64 (arena-count a)) shift)))

(defun arena-reset (a)
  (declare (type arena a))
  (setf (arena-used-bytes a) 0)
  (let ((limit (min (arena-count a) arena-max-granules))
        (i 0))
    (declare (type (unsigned-byte 32) limit i))
    (loop while (< i limit) do
      (setf (aref (arena-len a) i) 0
            (aref (arena-used a) i) 0)
      (setq i (wrap 32 (+ i 1)))))
  nil)

(defun arena-mark (a i n)
  "granules I to I+N-1 of A one allocation"
  (declare (type arena a) (type (unsigned-byte 32) i n))
  (let ((k 0)
        (shift (logand (arena-shift a) 31)))
    (declare (type (unsigned-byte 32) k) (type (unsigned-byte 5) shift))
    (loop while (< k n) do
      (setf (aref (arena-used a) (wrap 32 (+ i k))) 1)
      (setq k (wrap 32 (+ k 1))))
    (setf (aref (arena-len a) i) (wrap 16 n))
    (setf (arena-used-bytes a) (wrap 32 (+ (arena-used-bytes a) (wrap 32 (ash n shift))))))
  nil)

(defun arena-first-used (a i n)
  "offset of first occupied granule in [I, I+N), or N when all N granules are free"
  (declare (type arena a) (type (unsigned-byte 32) i n))
  (let ((j 0))
    (declare (type (unsigned-byte 32) j))
    (loop while (< j n) do
      (when (/= (aref (arena-used a) (wrap 32 (+ i j))) 0)
        (return-from arena-first-used j))
      (setq j (wrap 32 (+ j 1))))
    n))

(defun arena-run-free (a i n)
  "T when granules I to I+N-1 of A are all free"
  (declare (type arena a) (type (unsigned-byte 32) i n))
  (= (arena-first-used a i n) n))

(defun arena-alloc (a size align)
  "-> the guest address of SIZE bytes (rounded up to granules) aligned to
   ALIGN (at least a granule), or 0 when there is no room"
  (declare (type arena a) (type (unsigned-byte 32) size align))
  (let* ((shift (logand (arena-shift a) 31))
         (cnt (arena-count a))
         (gmask (wrap 32 (- (wrap 32 (ash 1 shift)) 1)))
         (n-raw (wrap 64 (ash (+ size gmask) (- shift))))
         (step (max 1 (wrap 32 (ash align (- shift))))))
    (declare (type (unsigned-byte 5) shift)
             (type (unsigned-byte 32) cnt gmask step)
             (type u64 n-raw))
    (when (or (= n-raw 0) (> n-raw cnt) (> n-raw #xFFFF))
      (return-from arena-alloc 0))
    (let ((n (wrap 32 n-raw))
          (i 0)
          (step-mask (wrap 32 (- step 1))))
      (declare (type (unsigned-byte 32) n i step-mask))
      (loop while (<= (+ i n) cnt) do
        (let ((j (arena-first-used a i n)))
          (declare (type (unsigned-byte 32) j))
          (when (= j n)
            (arena-mark a i n)
            (return-from arena-alloc (wrap 32 (+ (arena-base a) (wrap 32 (ash i shift))))))
          ;; Jump past the occupied run at i + j while staying aligned to STEP (exact first-fit).
          (let* ((k (wrap 32 (+ i j)))
                 (run (aref (arena-len a) k))
                 (skip (wrap 32 (+ k (if (> run 1) run 1)))))
            (declare (type (unsigned-byte 32) k run skip))
            (cond ((= step 1) (setq i skip))
                  ((= (logand step step-mask) 0)
                   (setq i (logand (wrap 32 (+ skip step-mask)) (logxor step-mask #xFFFFFFFF))))
                  (t (loop while (< i skip) do (setq i (wrap 32 (+ i step)))))))))
      0)))

(defun arena-take (a addr size)
  "the granules of [ADDR, ADDR+SIZE) one allocation of A when ADDR is on a granule and they are free -> ADDR, else 0"
  (declare (type arena a) (type (unsigned-byte 32) addr size))
  (let* ((shift (logand (arena-shift a) 31))
         (gmask (wrap 32 (- (wrap 32 (ash 1 shift)) 1)))
         (n-raw (wrap 64 (ash (+ size gmask) (- shift)))))
    (declare (type (unsigned-byte 5) shift) (type (unsigned-byte 32) gmask) (type u64 n-raw))
    (if (or (= n-raw 0) (> n-raw #xFFFF) (< addr (arena-base a))
            (/= (logand (wrap 32 (- addr (arena-base a))) gmask) 0)
            (> (+ (wrap 32 (ash (wrap 32 (- addr (arena-base a))) (- shift))) n-raw) (arena-count a)))
        0
        (let ((i (wrap 32 (ash (wrap 32 (- addr (arena-base a))) (- shift))))
              (n (wrap 32 n-raw)))
          (declare (type (unsigned-byte 32) i n))
          (if (arena-run-free a i n)
              (progn (arena-mark a i n) addr)
              0)))))

(defun arena-owns (a addr)
  "T when ADDR is the start of an allocation of A"
  (declare (type arena a) (type (unsigned-byte 32) addr))
  (let* ((shift (logand (arena-shift a) 31))
         (gmask (wrap 32 (- (wrap 32 (ash 1 shift)) 1))))
    (declare (type (unsigned-byte 5) shift) (type (unsigned-byte 32) gmask))
    (and (>= addr (arena-base a))
         (< (wrap 32 (- addr (arena-base a))) (arena-size a))
         (= (logand (wrap 32 (- addr (arena-base a))) gmask) 0)
         (/= (aref (arena-len a) (wrap 32 (ash (wrap 32 (- addr (arena-base a))) (- shift)))) 0))))

(defun arena-free (a addr)
  "free the allocation starting at ADDR; -> its size in bytes, 0 if none"
  (declare (type arena a) (type (unsigned-byte 32) addr))
  (if (not (arena-owns a addr))
      0
      (let* ((shift (logand (arena-shift a) 31))
             (i (wrap 32 (ash (wrap 32 (- addr (arena-base a))) (- shift))))
             (n (aref (arena-len a) i))
             (bytes (wrap 32 (ash n shift)))
             (k 0))
        (declare (type (unsigned-byte 5) shift) (type (unsigned-byte 32) i n bytes k))
        (loop while (< k n) do
          (setf (aref (arena-used a) (wrap 32 (+ i k))) 0)
          (setq k (wrap 32 (+ k 1))))
        (setf (aref (arena-len a) i) 0)
        (setf (arena-used-bytes a) (wrap 32 (- (arena-used-bytes a) bytes)))
        bytes)))

(defun arena-holds (a addr)
  "T when ADDR lies inside an allocation of A"
  (declare (type arena a) (type (unsigned-byte 32) addr))
  (let ((shift (logand (arena-shift a) 31)))
    (declare (type (unsigned-byte 5) shift))
    (and (>= addr (arena-base a))
         (< (wrap 32 (- addr (arena-base a))) (arena-size a))
         (/= (aref (arena-used a) (wrap 32 (ash (wrap 32 (- addr (arena-base a))) (- shift)))) 0))))

(defun arena-start (a addr)
  "the start of the allocation of A that ADDR lies in, 0 for none"
  (declare (type arena a) (type (unsigned-byte 32) addr))
  (if (not (arena-holds a addr))
      0
      (let* ((shift (logand (arena-shift a) 31))
             (i (wrap 32 (ash (wrap 32 (- addr (arena-base a))) (- shift)))))
        (declare (type (unsigned-byte 5) shift) (type (unsigned-byte 32) i))
        ;; back to the nearest start: the granules between it and I are its own
        (loop while (and (> i 0) (= (aref (arena-len a) i) 0)) do
          (setq i (wrap 32 (- i 1))))
        (wrap 32 (+ (arena-base a) (wrap 32 (ash i shift)))))))
