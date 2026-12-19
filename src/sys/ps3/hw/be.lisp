;;;; be.lisp - the Cell's own MMIO registers outside the SPEs and the IIC: their storage, lookup and access.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The Cell's MMIO registers sit at BE_MMIO_Base plus the offsets of
;;;; [CBEREG] Table 1-3. LV0 addresses them at real 0x200_0000_0000 plus
;;;; the offset *(our reading of Rebug 4.84.2's LV0, unverified)*. Each
;;;; register here has the width, the access and the value at POR that
;;;; [CBEREG] gives it. Where the value is "set by scan initialization during
;;;; POR", the configuration ring sets it for the PS3's chip, and here it is
;;;; the PS3's own:
;;;;
;;;;   MIC_Mem_Cfg_0 and _1 (x'50A0C8', x'50A188', [CBEREG] 7.5): MemSize
;;;;     x'003', 128 MB a channel, for 256 MB of XDR on two channels
;;;;     (params.lisp).
;;;;   MIC_Mnt_Cfg (x'50A210', [CBEREG] 7.5.9): MemChsPop 11, both channels
;;;;     populated. Its 10-us timer load is 0 here: [CBEREG] gives only its
;;;;     formula, and the PS3's MIC clock is not local *(a gap)*.
;;;;   spe_available (x'509C38', [CBEREG] 11.2.3): seven SPEs. A PS3's Cell
;;;;     has one SPE disabled. Which one differs from chip to chip, and here
;;;;     it is SPE7 *(unverified)*.
;;;;
;;;; A write keeps the bits of the register's mask: its fields, where
;;;; [CBEREG] marks the rest "not implemented; all bits read back zero". A
;;;; read-only register refuses a write, and an access of another width is
;;;; refused: mem.lisp names both. A write-only register reads 0. A place
;;;; with no register inside a unit's area is reserved ([CBEREG] 1.3): a
;;;; write has no effect and a read gives 0, and the run names it once.
;;;;
;;;; The IOC's cache-invalidate registers ([CBEREG] 5.3, 5.4) start an
;;;; invalidate with B set, and B reads 1 until it completes. No IOC cache
;;;; is described yet, so each invalidate completes at once: B is outside
;;;; their masks and reads 0.

(in-package :sys.ps3.hw)

(defconstant +be-base+ #x20000000000)       ; BE_MMIO_Base, as LV0 uses it
(defconstant +be-size+ #x800000)            ; the offsets of [CBEREG] Table 1-3 fit in 8 MiB
(defconstant +be-none+ #xFFFFFFFF)

;; [CBEREG] 1.3: "Reserved areas of the MMIO memory map within assigned units, reserved registers, and
;; reserved bits operate in the same way: writes have no effect and reads return zeros." The assigned units'
;; areas outside the SPEs (Table 1-3; x'509000' holds the registers that 11.1 puts there):
(defmacro be-in-unit-p (off)
  `(or (and (>= ,off #x500000) (< ,off #x501000))
       (and (>= ,off #x508000) (< ,off #x50B000))
       (and (>= ,off #x510000) (< ,off #x514000))))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun be-sorted (regs) (sort (copy-list regs) #'< :key #'first)))

(defconstant +be-reserved-max+ 64)
(declaim (type u32 *be-reserved-n*) (type (simple-array u64 (64)) *be-reserved-at*))
(defparameter *be-reserved-n* 0)
(defparameter *be-reserved-at* (make-array 64 :element-type 'u64 :initial-element 0))

(defmacro def-be-regs (&rest regs)
  "the registers of REGS, each (offset name width reset access mask) with access :rw, :ro or :wo and MASK the
   bits a write keeps: their tables sorted by offset, the index of an offset (BE-INDEX, a binary search,
   +BE-NONE+ for no register), and their reset"
  (let* ((rs (be-sorted regs)) (n (length rs)))
    (loop for (a b) on rs while b when (= (first a) (first b))
          do (error "def-be-regs: two registers at offset ~X" (first a)))
    `(progn
       (defconstant +be-n+ ,n)
       (declaim (type (simple-array u64 (,n)) *be* *be-mask* *be-reset*)
                (type (simple-array u32 (,n)) *be-off*)
                (type (simple-array u8 (,n)) *be-width* *be-access*))
       (defparameter *be* (make-array ,n :element-type 'u64 :initial-element 0))
       (defparameter *be-off* (make-array ,n :element-type 'u32 :initial-contents ',(mapcar #'first rs)))
       (defparameter *be-width* (make-array ,n :element-type 'u8 :initial-contents ',(mapcar #'third rs)))
       (defparameter *be-reset* (make-array ,n :element-type 'u64 :initial-contents ',(mapcar #'fourth rs)))
       ;; the access: 0 :rw, 1 :ro, 2 :wo
       (defparameter *be-access* (make-array ,n :element-type 'u8 :initial-contents
                                             ',(mapcar (lambda (r) (ecase (fifth r) (:rw 0) (:ro 1) (:wo 2))) rs)))
       (defparameter *be-mask* (make-array ,n :element-type 'u64 :initial-contents
                                           ',(mapcar (lambda (r) (if (eq (fifth r) :ro) 0 (sixth r))) rs)))
       (defun be-index (off)
         "the index of the register at offset OFF from BE_MMIO_Base, +BE-NONE+ when none is there"
         (declare (type u64 off))
         (let ((lo 0) (hi ,n))
           (declare (type u32 lo hi))
           (loop while (< lo hi)
                 do (let ((mid (ash (+ lo hi) -1)))
                      (declare (type u32 mid))
                      (if (< (aref *be-off* mid) off) (setq lo (+ mid 1)) (setq hi mid))))
           (if (and (< lo ,n) (= (aref *be-off* lo) off)) lo +be-none+)))
       (defun be-reset ()
         "the registers' values at POR"
         (dotimes (i ,n) (setf (aref *be* i) (aref *be-reset* i)))
         (setq *be-reserved-n* 0)
         nil))))

(defconstant +all+ #xFFFFFFFFFFFFFFFF)

(defun be-reserved (off size write)
  "an access at offset OFF inside an assigned unit where no register is: as [CBEREG] 1.3 says, named once"
  (declare (type u64 off) (type u32 size write))
  (let ((seen 0))
    (declare (type u32 seen))
    (dotimes (k *be-reserved-n*) (when (= (aref *be-reserved-at* k) off) (setq seen 1)))
    (when (and (= seen 0) (< *be-reserved-n* +be-reserved-max+))
      (setf (aref *be-reserved-at* *be-reserved-n*) off)
      (setq *be-reserved-n* (+ *be-reserved-n* 1))
      (if (= write 1)
          (say 2 "ps3: cell: a write" (udec (* size 8)) " at x'" (hex off 6) "', reserved: no effect ([CBEREG] 1.3) pc "
               (hex *pc-now* 8))
          (say 2 "ps3: cell: a read" (udec (* size 8)) " at x'" (hex off 6) "', reserved: reads 0 ([CBEREG] 1.3) pc "
               (hex *pc-now* 8)))))
  nil)

(defun be-p (pa size)
  "1 when real address PA is in a unit of this file: a register accessed at its width, or a reserved place"
  (declare (type u64 pa size))
  (if (and (>= pa +be-base+) (< pa (+ +be-base+ +be-size+)))
      (let* ((off (- pa +be-base+)) (i (be-index off)))
        (declare (type u64 off) (type u32 i))
        (cond ((/= i +be-none+) (if (= (aref *be-width* i) size) 1 0))
              ((be-in-unit-p off) 1)
              (t 0)))
      0))

(defun be-read (pa size)
  (declare (type u64 pa) (type u32 size))
  (let* ((off (- pa +be-base+)) (i (be-index off)))
    (declare (type u64 off) (type u32 i))
    (cond ((= i +be-none+) (be-reserved off size 0) 0)
          ((= (aref *be-access* i) 2) 0)    ; write only: a read gives 0 *(our choice: [CBEREG] does not say)*
          (t (aref *be* i)))))

(defun be-write (pa size v)
  "V into the register at PA -> 1, or 0 when the register is read-only (the caller names it)"
  (declare (type u64 pa v) (type u32 size))
  (let* ((off (- pa +be-base+)) (i (be-index off)))
    (declare (type u64 off) (type u32 i))
    (cond ((= i +be-none+) (be-reserved off size 1) 1)
          ((= (aref *be-access* i) 1) 0)
          (t (setf (aref *be* i) (logand v (aref *be-mask* i))) 1))))
