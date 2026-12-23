;;;; scu.lisp - Saturn SCU (DMA, interrupts, timers) and SMPC (SSHON/SSHOFF, INTBACK controller/RTC).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): a device's registers decoded by a case. Wanted: DEFDEVREG (src/core/devreg.lisp).

(in-package :sys.saturn)

;; SCU interrupt bits (IST / IMS: note IMS=0 enables an interrupt, 1 masks it!)
(defconstant +scu-irq-vbl-in+  #x0001)  ; bit 0  -> vec 40h, level 15
(defconstant +scu-irq-vbl-out+ #x0002)  ; bit 1  -> vec 41h, level 14
(defconstant +scu-irq-hbl-in+  #x0004)  ; bit 2  -> vec 42h, level 13
(defconstant +scu-irq-timer0+  #x0008)  ; bit 3  -> vec 43h, level 12
(defconstant +scu-irq-timer1+  #x0010)  ; bit 4  -> vec 44h, level 11
(defconstant +scu-irq-smpc+    #x0100)  ; bit 8  -> vec 47h, level 8
(defconstant +scu-irq-dma0+    #x0800)  ; bit 11 -> vec 4Bh, level 5
(defconstant +scu-irq-vdp1+    #x2000)  ; bit 13 -> vec 4Dh, level 2

(declaim (type u32 *scu-ist* *scu-ims* *scu-t0c* *scu-t1s* *scu-t1md* *scu-dma-count*
               *smpc-pad1*)
         (type u8 *smpc-sf* *smpc-sr* *smpc-comreg*)
         (type (simple-array (unsigned-byte 32) (3))
               *dma-src* *dma-dst* *dma-cnt* *dma-add* *dma-en* *dma-md*)
         (type (simple-array (unsigned-byte 8) (7)) *smpc-ireg*)
         (type (simple-array (unsigned-byte 8) (32)) *smpc-oreg*))

(defparameter *scu-ist* 0)
(defparameter *scu-ims* #x0000BFFF)     ; all masked at reset (bit=1 means masked)
(defparameter *scu-t0c* 0)
(defparameter *scu-t1s* 0)
(defparameter *scu-t1md* 0)
(defparameter *scu-dma-count* 0)
(defparameter *dma-src* (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dma-dst* (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dma-cnt* (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dma-add* (make-array 3 :element-type '(unsigned-byte 32) :initial-element #x101))
(defparameter *dma-en*  (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dma-md*  (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))

;; SMPC state (active-low 16-bit Saturn pad: all 1s = no buttons pressed)
(defparameter *smpc-pad1* #xFFFF)
(defparameter *smpc-sf* 0)
(defparameter *smpc-sr* #x80)
(defparameter *smpc-comreg* 0)
(defparameter *smpc-ireg* (make-array 7 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *smpc-oreg* (make-array 32 :element-type '(unsigned-byte 8) :initial-element 0))

;; Forward-declared bus accessors (defined in bus.lisp)
(declaim (notinline sat-read8 sat-write8 sat-read32 sat-write32))

(defun scu-reset ()
  (setq *scu-ist* 0 *scu-ims* #x0000BFFF *scu-t0c* 0 *scu-t1s* 0 *scu-t1md* 0
        *scu-dma-count* 0 *smpc-pad1* #xFFFF *smpc-sf* 0 *smpc-sr* #x80 *smpc-comreg* 0)
  (dotimes (i 3)
    (setf (aref *dma-src* i) 0 (aref *dma-dst* i) 0 (aref *dma-cnt* i) 0
          (aref *dma-add* i) #x101 (aref *dma-en* i) 0 (aref *dma-md* i) 0))
  (dotimes (i 7) (setf (aref *smpc-ireg* i) 0))
  (dotimes (i 32) (setf (aref *smpc-oreg* i) 0))
  nil)

(defun scu-update-irq ()
  "Reflect highest-priority unmasked SCU interrupt onto Master SH-2 sh-irq / sh-ivec."
  (let ((pend (logandc2 *scu-ist* *scu-ims*))
        (lvl 0)
        (vec 0))
    (declare (type u32 pend) (type u8 lvl vec))
    (cond ((/= (logand pend +scu-irq-vbl-in+) 0)  (setq lvl 15 vec #x40))
          ((/= (logand pend +scu-irq-vbl-out+) 0) (setq lvl 14 vec #x41))
          ((/= (logand pend +scu-irq-hbl-in+) 0)  (setq lvl 13 vec #x42))
          ((/= (logand pend +scu-irq-timer0+) 0)  (setq lvl 12 vec #x43))
          ((/= (logand pend +scu-irq-timer1+) 0)  (setq lvl 11 vec #x44))
          ((/= (logand pend +scu-irq-smpc+) 0)    (setq lvl 8  vec #x47))
          ((/= (logand pend +scu-irq-dma0+) 0)    (setq lvl 5  vec #x4B))
          ((/= (logand pend +scu-irq-vdp1+) 0)    (setq lvl 2  vec #x4D)))
    (setf (sh-irq *msh2*) lvl
          (sh-ivec *msh2*) vec))
  nil)

(defun scu-raise-irq (mask)
  (declare (type u32 mask))
  (setq *scu-ist* (logior *scu-ist* mask))
  (scu-update-irq)
  nil)

(defun scu-run-dma (ch)
  "Execute synchronous direct-mode SCU DMA transfer on channel CH (0..2)."
  (declare (type u8 ch))
  (let* ((src (aref *dma-src* ch))
         (dst (aref *dma-dst* ch))
         (cnt (aref *dma-cnt* ch))
         (add (aref *dma-add* ch))
         (sstep (if (/= (logand (ash add -8) 1) 0) 4 0))
         (dcode (logand add 7))
         (dstep (case dcode (0 0) (1 2) (2 4) (3 8) (4 16) (5 32) (6 64) (t 128)))
         (n (if (= cnt 0) (if (= ch 0) #x100000 #x1000) cnt)))
    (declare (type u32 src dst cnt add sstep dcode dstep n))
    (let ((left n))
      (declare (type u32 left))
      (loop while (>= left 4) do
        (sat-write32 dst (sat-read32 src))
        (setq src (wrap 32 (+ src sstep))
              dst (wrap 32 (+ dst (if (= dstep 2) 4 dstep)))
              left (- left 4)))
      (loop while (> left 0) do
        (sat-write8 dst (sat-read8 src))
        (setq src (wrap 32 (+ src 1))
              dst (wrap 32 (+ dst 1))
              left (- left 1))))
    (setf (aref *dma-src* ch) src
          (aref *dma-dst* ch) dst
          (aref *dma-cnt* ch) 0)
    (setq *scu-dma-count* (+ *scu-dma-count* 1))
    (scu-raise-irq (ash +scu-irq-dma0+ (- 0 ch))))
  nil)

(defun scu-read32 (off)
  (declare (type u32 off))
  (let ((a (logand off #xFF)))
    (declare (type u32 a))
    (cond ((< a #x60)
           (let ((ch (floor a #x20))
                 (r (mod a #x20)))
             (declare (type u8 ch) (type u32 r))
             (case r
               (#x00 (aref *dma-src* ch))
               (#x04 (aref *dma-dst* ch))
               (#x08 (aref *dma-cnt* ch))
               (#x0C (aref *dma-add* ch))
               (#x10 (aref *dma-en* ch))
               (#x14 (aref *dma-md* ch))
               (t 0))))
          ((= a #x7C) 0)                ; DSTA: all DMA channels idle
          ((= a #x90) *scu-t0c*)
          ((= a #x94) *scu-t1s*)
          ((= a #x98) *scu-t1md*)
          ((= a #xA0) *scu-ims*)
          ((= a #xA4) *scu-ist*)
          ((= a #xC8) #x00000004)       ; SCU hardware revision 4
          (t 0))))

(defun scu-write32 (off v)
  (declare (type u32 off v))
  (let ((a (logand off #xFF)))
    (declare (type u32 a))
    (cond ((< a #x60)
           (let ((ch (floor a #x20))
                 (r (mod a #x20)))
             (declare (type u8 ch) (type u32 r))
             (case r
               (#x00 (setf (aref *dma-src* ch) (logand v #x07FFFFFF)))
               (#x04 (setf (aref *dma-dst* ch) (logand v #x07FFFFFF)))
               (#x08 (setf (aref *dma-cnt* ch) (logand v (if (= ch 0) #xFFFFF #xFFF))))
               (#x0C (setf (aref *dma-add* ch) v))
               (#x10 (setf (aref *dma-en* ch) v)
                     (when (and (/= (logand v #x100) 0) (/= (logand v 1) 0))
                       (scu-run-dma ch)))
               (#x14 (setf (aref *dma-md* ch) v)))))
          ((= a #x90) (setq *scu-t0c* (logand v #x3FF)))
          ((= a #x94) (setq *scu-t1s* (logand v #x1FF)))
          ((= a #x98) (setq *scu-t1md* v))
          ((= a #xA0) (setq *scu-ims* (logand v #x0000BFFF)) (scu-update-irq))
          ;; IST: writing 0 clears bits (standard Saturn SCU IST behaviour)
          ((= a #xA4) (setq *scu-ist* (logand *scu-ist* v)) (scu-update-irq))))
  nil)

;;; ---- SMPC (00100000h..0010007Fh, odd byte addresses) ----------------------------------------

(defun smpc-exec (cmd)
  (declare (type u8 cmd))
  (setq *smpc-comreg* cmd)
  (case cmd
    (#x00 nil)                          ; MSHON (already running)
    (#x02                               ; SSHON: start Slave SH-2 from vector 0/1
     (let ((pc (sat-read32 0))
           (sp (sat-read32 4)))
       (declare (type u32 pc sp))
       (isa.sh::sh2-start *ssh2* (if (/= pc 0) pc #x06004000) (if (/= sp 0) sp #x060FC000))
       (setq *ssh2-on* 1)))
    (#x03                               ; SSHOFF: halt Slave SH-2
     (setq *ssh2-on* 0))
    (#x10                               ; INTBACK: system status & peripheral data
     ;; OREG0: status, OREG1..7: RTC, OREG9: region (4=NA), OREG10..11: pad1
     (setf (aref *smpc-oreg* 0) #x80
           (aref *smpc-oreg* 1) #x20 (aref *smpc-oreg* 2) #x26
           (aref *smpc-oreg* 3) #x01 (aref *smpc-oreg* 4) #x01
           (aref *smpc-oreg* 9) #x04
           (aref *smpc-oreg* 10) (ldb (byte 8 8) *smpc-pad1*)
           (aref *smpc-oreg* 11) (ldb (byte 8 0) *smpc-pad1*))
     (setq *smpc-sr* #x80)
     (scu-raise-irq +scu-irq-smpc+)))
  (setf (aref *smpc-oreg* 31) cmd)
  (setq *smpc-sf* 0)
  nil)

(defun smpc-read8 (off)
  (declare (type u32 off))
  (let ((a (logand off #x7F)))
    (declare (type u32 a))
    (cond ((= a #x61) *smpc-sr*)
          ((= a #x63) *smpc-sf*)
          ((and (>= a #x21) (<= a #x5F) (= (logand a 1) 1))
           (aref *smpc-oreg* (ash (- a #x21) -1)))
          (t 0))))

(defun smpc-write8 (off v)
  (declare (type u32 off) (type u8 v))
  (let ((a (logand off #x7F)))
    (declare (type u32 a))
    (cond ((= a #x1F) (smpc-exec v))
          ((= a #x63) (setq *smpc-sf* (logand v 1)))
          ((and (>= a #x01) (<= a #x0D) (= (logand a 1) 1))
           (setf (aref *smpc-ireg* (ash (- a #x01) -1)) v))))
  nil)
