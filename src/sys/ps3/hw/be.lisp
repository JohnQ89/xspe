;;;; be.lisp - the Cell's own MMIO registers that LV0 uses: pervasive, MIC and IOC, from [CBEREG].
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
;;;; The other registers here read 0 at POR. A write keeps the bits of the
;;;; register's mask: its fields, where [CBEREG] marks the rest "not
;;;; implemented; all bits read back zero", or all 64 bits where its fields
;;;; are not yet read in. A read-only register refuses a write, and an
;;;; access of another width is refused: mem.lisp names both.
;;;;
;;;; The IOC's cache-invalidate registers ([CBEREG] 5.3, 5.4) start an
;;;; invalidate with B set, and B reads 1 until it completes. No IOC cache
;;;; is described yet, so each invalidate completes at once: B is outside
;;;; their masks and reads 0.

(in-package :sys.ps3.hw)

(defconstant +be-base+ #x20000000000)       ; BE_MMIO_Base, as LV0 uses it
(defconstant +be-size+ #x800000)            ; the offsets of [CBEREG] Table 1-3 fit in 8 MiB
(defconstant +be-none+ #xFFFFFFFF)

(defmacro def-be-regs (&rest regs)
  "the registers of REGS, each (offset name width reset access mask) with access :rw or :ro and MASK the
   bits a write keeps: their table, the index of an offset (BE-INDEX, +BE-NONE+ for no register), the width,
   access and mask of an index, and their reset"
  (let ((n (length regs)))
    `(progn
       (defconstant +be-n+ ,n)
       (declaim (type (simple-array u64 (,n)) *be*))
       (defparameter *be* (make-array ,n :element-type 'u64 :initial-element 0))
       (defun be-index (off)
         "the index of the register at offset OFF from BE_MMIO_Base, +BE-NONE+ when none is there"
         (declare (type u64 off))
         (cond ,@(loop for r in regs for i from 0 collect `((= off ,(first r)) ,i))
               (t +be-none+)))
       (defun be-width (i)
         "the width in bytes of register I"
         (declare (type u32 i))
         (cond ,@(loop for r in regs for i from 0 collect `((= i ,i) ,(third r)))
               (t 0)))
       (defun be-ro (i)
         "1 when register I is read-only"
         (declare (type u32 i))
         (cond ,@(loop for r in regs for i from 0 when (eq (fifth r) :ro) collect `((= i ,i) 1))
               (t 0)))
       (defun be-mask (i)
         "the bits of register I that a write keeps"
         (declare (type u32 i))
         (cond ,@(loop for r in regs for i from 0 collect `((= i ,i) ,(sixth r)))
               (t 0)))
       (defun be-reset ()
         "the registers' values at POR"
         ,@(loop for r in regs for i from 0 collect `(setf (aref *be* ,i) ,(fourth r)))
         nil))))

;; [CBEREG] sections: 11.6.17 TBR, 11.2.3 spe_available, 7.5 MIC_Mem_Cfg, 7.5.9 MIC_Mnt_Cfg, 5.3 and 5.4 the IOC
;; caches' invalidate, 5.6 IOC_IOST_Origin, 4.1 IOC_IOCmd_Cfg
(defconstant +all+ #xFFFFFFFFFFFFFFFF)

(def-be-regs
  (#x509890 tbr 8 0 :rw #x1FF)                                       ; Timebase_mode, Timebase_setting
  (#x509C38 spe-available 4 #xFE :ro 0)
  (#x50A0C8 mic-mem-cfg-0 8 #x00C0000000000000 :rw +all+)
  (#x50A188 mic-mem-cfg-1 8 #x00C0000000000000 :rw +all+)
  (#x50A210 mic-mnt-cfg 8 #x0006000000000000 :rw #xFFFE000000000000) ; 10TLValue, MemChsPop
  (#x510900 ioc-iost-cacheinvd 8 0 :rw #x7F0000000)                  ; IO_Segment_ID
  (#x510908 ioc-iopt-cacheinvd 8 0 :rw #xFFE003FFFFFFFFF8)           ; NE, IOPTE_DRA
  (#x510918 ioc-iost-origin 8 0 :rw +all+)
  (#x511C00 ioc-iocmd-cfg 8 0 :rw +all+))

(defun be-p (pa size)
  "1 when real address PA is a register of this file, accessed at its width"
  (declare (type u64 pa size))
  (if (and (>= pa +be-base+) (< pa (+ +be-base+ +be-size+)))
      (let ((i (be-index (- pa +be-base+))))
        (if (and (/= i +be-none+) (= (be-width i) size)) 1 0))
      0))

(defun be-read (pa)
  (declare (type u64 pa))
  (aref *be* (be-index (- pa +be-base+))))

(defun be-write (pa v)
  "V into the register at PA -> 1, or 0 when the register is read-only (the caller names it)"
  (declare (type u64 pa v))
  (let ((i (be-index (- pa +be-base+))))
    (if (= (be-ro i) 1)
        0
        (progn (setf (aref *be* i) (logand v (be-mask i))) 1))))
