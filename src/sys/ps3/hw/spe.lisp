;;;; spe.lisp - the Cell's SPEs as the PPU sees them: local storage, problem state, privilege areas 1 and 2.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Each SPE n has four MMIO areas from BE_MMIO_Base ([CBEREG] Table 1-3,
;;;; be.lisp): its local storage (LS) at x'80000' * n, 256 KiB; its problem
;;;; state at x'40000' above that; its privilege-2 area at x'60000' above
;;;; that; and its privilege-1 area at x'400000' + x'2000' * n.
;;;;
;;;; The problem state ([CBEREG] 3.4, [CBEARCH] Appendix A):
;;;;   x'3004' .. x'3014'  the MFC proxy command: MFC_LSA, MFC_EAH and
;;;;     MFC_EAL, MFC_Size and MFC_Tag, then MFC_ClassID_CMD, whose write
;;;;     enqueues the command. A read there is MFC_CMDStatus.
;;;;   x'3104'  MFC_QStatus. x'3204', x'321C', x'322C'  the proxy tag-group
;;;;     query type, mask and status.
;;;;   x'4004' SPU_Out_Mbox, x'400C' SPU_In_Mbox, x'4014' SPU_Mbox_Stat,
;;;;     x'401C' SPU_RunCntl, x'4024' SPU_Status, x'4034' SPU_NPC.
;;;;   x'1400C', x'1C00C'  SPU signal notification 1 and 2.
;;;; The privilege-2 area's x'4000' is SPU_Out_Intr_Mbox, and its x'3000'
;;;; is MFC_CNTL ([CBEARCH] 15.10). No command is ever outstanding here, so
;;;; each request of MFC_CNTL is done at once: Sc (unless Sm) gives the
;;;; suspended status Ss 11, and Sc 0 gives 00; Pc gives the purge status
;;;; Ps 11, and a write without Pc gives 00 *(our reading: [CBEARCH] gives
;;;; no event that resets Ps)*; R needs no reissue; Q reads 1; Ds reads 0;
;;;; Dh keeps what is written. Its other
;;;; registers, and those of the privilege-1 area, keep what is written and
;;;; read it back, except the interrupt status registers (privilege 1
;;;; x'140', x'148', x'150'), where a 1 written resets the bit ([CBEARCH]).
;;;; Their effects (MFC_SR1's translation, the interrupt routes) are not
;;;; described yet: the first write of each register is named.
;;;;
;;;; A proxy command (put and get, with or without a fence or barrier) is
;;;; done at once, between the LS and real addresses through the physical
;;;; map: the queue is always empty, and each tag group is complete.
;;;;
;;;; No SPU runs here. A run request (SPU_RunCntl 01) is refused and named.
;;;; An isolation load request (11, [CBEARCH] 11: the image's address in
;;;; the two signal notification registers) is the isolation boundary: the
;;;; image's own work is not run (isolate.lisp).

(in-package :sys.ps3.hw)

(defconstant +spe-n+ 8)
(defconstant +ls-size+ #x40000)
(defconstant +p1-base+ #x20000400000)      ; BE_MMIO_Base + x'400000'
(defconstant +p1-words+ 1024)              ; x'2000' bytes
(defconstant +p2-words+ 2568)              ; x'0000' .. x'503F' of the privilege-2 area

;; SPU_Status's bits ([CBEARCH] Appendix A, [CBEREG] 3.4.3.4): LSB-0
(defconstant +st-r+ #x1)                   ; running
(defconstant +st-p+ #x2)                   ; stopped by a stop-and-signal
(defconstant +st-is+ #x80)                 ; isolated
(defconstant +st-l+ #x200)                 ; an isolation load in progress
(defconstant +st-e+ #x400)                 ; an isolation exit in progress
(defconstant +privcntl-le+ #x4)            ; SPU_PrivCntl[Le], LSB-0: an isolation load allowed

(declaim (type (simple-array u64 (8)) *ls*)
         (type (simple-array u32 (8)) *lsa* *eah* *eal* *size-tag* *class-cmd* *cmd-status* *qtype* *qmask*
               *in-n* *out-mbox* *out-full* *oi-mbox* *oi-full* *runcntl* *status* *npc* *sig1* *sig2*)
         (type (simple-array u32 (32)) *in-mbox*)
         (type (simple-array u64 (8192)) *p1*)
         (type (simple-array u64 (20544)) *p2*)
         (type (simple-array u8 (8192)) *p1-named*)
         (type (simple-array u8 (20544)) *p2-named*))
(defparameter *ls* (make-array 8 :element-type 'u64 :initial-element 0))
(defparameter *lsa* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *eah* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *eal* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *size-tag* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *class-cmd* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *cmd-status* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *qtype* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *qmask* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *in-mbox* (make-array 32 :element-type 'u32 :initial-element 0))   ; 4 entries a SPE
(defparameter *in-n* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *out-mbox* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *out-full* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *oi-mbox* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *oi-full* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *runcntl* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *status* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *npc* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *sig1* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *sig2* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *p1* (make-array 8192 :element-type 'u64 :initial-element 0))
(defparameter *p2* (make-array 20544 :element-type 'u64 :initial-element 0))
(defparameter *p1-named* (make-array 8192 :element-type 'u8 :initial-element 0))
(defparameter *p2-named* (make-array 20544 :element-type 'u8 :initial-element 0))

(declaim (type (simple-array u64 (8)) *mfc-cntl*))
(defparameter *mfc-cntl* (make-array 8 :element-type 'u64 :initial-element 0))   ; Ss, Ps and Dh as read

(defun spe-reset ()
  (dotimes (n +spe-n+)
    (when (= (aref *ls* n) 0) (setf (aref *ls* n) (stage-alloc +ls-size+)))
    (dotimes (i +ls-size+) (mem-write 8 (+ (aref *ls* n) i) 0))
    (setf (aref *lsa* n) 0 (aref *eah* n) 0 (aref *eal* n) 0 (aref *size-tag* n) 0 (aref *class-cmd* n) 0
          (aref *cmd-status* n) 0 (aref *qtype* n) 0 (aref *qmask* n) 0 (aref *in-n* n) 0
          (aref *out-mbox* n) 0 (aref *out-full* n) 0 (aref *oi-mbox* n) 0 (aref *oi-full* n) 0
          (aref *runcntl* n) 0 (aref *status* n) 0 (aref *npc* n) 0 (aref *sig1* n) 0 (aref *sig2* n) 0
          (aref *mfc-cntl* n) 0))
  (dotimes (i 8192) (setf (aref *p1* i) 0 (aref *p1-named* i) 0))
  (dotimes (i 20544) (setf (aref *p2* i) 0 (aref *p2-named* i) 0))
  nil)

(defun spe-p (pa)
  "1 when real address PA is in an SPE's LS, problem state or privilege-2 area, 2 in a privilege-1 area"
  (declare (type u64 pa))
  (cond ((and (>= pa +be-base+) (< pa (+ +be-base+ (* +spe-n+ #x80000)))) 1)
        ((and (>= pa +p1-base+) (< pa (+ +p1-base+ (* +spe-n+ #x2000)))) 2)
        (t 0)))

;;; the local storage, big-endian

(defun ls-read (n a size)
  (declare (type u32 n a size))
  (let ((v 0))
    (declare (type u64 v))
    (dotimes (i size) (setq v (logior (ash v 8) (mem-read 8 (+ (aref *ls* n) (logand (+ a i) (- +ls-size+ 1)))))))
    v))

(defun ls-write (n a size v)
  (declare (type u32 n a size) (type u64 v))
  (dotimes (i size)
    (mem-write 8 (+ (aref *ls* n) (logand (+ a i) (- +ls-size+ 1)))
               (ldb (byte 8 (* 8 (- size 1 i))) v)))
  nil)

;;; the MFC proxy command

(defun spe-dma (n)
  "the proxy command just written to SPE N: done at once, and its return code set"
  (declare (type u32 n))
  (let* ((cmd (ldb (byte 8 0) (aref *class-cmd* n)))
         (size (ldb (byte 16 16) (aref *size-tag* n)))
         (lsa (logand (aref *lsa* n) (- +ls-size+ 1)))
         (ea (logior (ash (aref *eah* n) 32) (aref *eal* n)))
         (get (if (or (= cmd #x40) (= cmd #x41) (= cmd #x42)) 1 0))
         (put (if (or (= cmd #x20) (= cmd #x21) (= cmd #x22)) 1 0)))
    (declare (type u32 cmd size lsa get put) (type u64 ea))
    (setf (aref *cmd-status* n) (logand (aref *class-cmd* n) #x03030000))
    (cond ((and (= get 0) (= put 0))
           (say 1 "ps3: spe " (udec n) ": the proxy command " (hex cmd 2) " is not described (pc " (hex *pc-now* 8) ")"))
          ((> size #x4000)
           (say 1 "ps3: spe " (udec n) ": a proxy command of " (hex size 4) " bytes, over 16 KiB, is refused"))
          ((= get 1) (dotimes (i size) (ls-write n (+ lsa i) 1 (phys-read (+ ea i) 1))))
          (t (dotimes (i size) (phys-write (+ ea i) 1 (ls-read n (+ lsa i) 1))))))
  nil)

;;; the mailboxes and the run state

(defun mbox-stat (n)
  "SPU_Mbox_Stat: I (bit 15), the inbound free count S (21:23) and P (bit 31), MSB-0"
  (declare (type u32 n))
  (logior (ash (aref *oi-full* n) 16) (ash (- 4 (aref *in-n* n)) 8) (aref *out-full* n)))

(defun in-mbox-put (n v)
  "V to SPE N's inbound mailbox; a write to a full mailbox overwrites its last entry ([CBEARCH])"
  (declare (type u32 n v))
  (if (< (aref *in-n* n) 4)
      (progn (setf (aref *in-mbox* (+ (* n 4) (aref *in-n* n))) v)
             (setf (aref *in-n* n) (+ (aref *in-n* n) 1)))
      (setf (aref *in-mbox* (+ (* n 4) 3)) v))
  nil)

(defun in-mbox-take (n)
  "the oldest entry of SPE N's inbound mailbox, taken (0 when empty)"
  (declare (type u32 n))
  (if (= (aref *in-n* n) 0)
      0
      (let ((v (aref *in-mbox* (* n 4))))
        (dotimes (i 3) (setf (aref *in-mbox* (+ (* n 4) i)) (aref *in-mbox* (+ (* n 4) i 1))))
        (setf (aref *in-n* n) (- (aref *in-n* n) 1))
        v)))

(defun spe-run (n v)
  "SPU_RunCntl written with V"
  (declare (type u32 n v))
  (let ((rc (ldb (byte 2 0) v)))
    (setf (aref *runcntl* n) rc)
    (cond ((= rc 0) (setf (aref *status* n) (logand (aref *status* n) (lognot +st-r+))))
          ;; [CBEARCH] Appendix A, 11.2: a load request is ignored unless the SPU is stopped and SPU_PrivCntl[Le]
          ;; (privilege 2 x'4040', bit 61) allows it; an exit request is ignored unless the SPU is stopped
          ((= rc 3) (when (and (= (logand (aref *status* n) +st-r+) 0)
                               (/= (logand (aref *p2* (+ (* n +p2-words+) (ash #x4040 -3))) +privcntl-le+) 0))
                      (isolate-load n)))
          ((= rc 2) (when (= (logand (aref *status* n) +st-r+) 0) (isolate-exit n)))
          (t (say 1 "ps3: spe " (udec n) ": a run of the LS's code is not described (pc " (hex *pc-now* 8) ")"))))
  nil)

;;; the areas

(defun ps-read (n o size)
  "the problem-state register at offset O of SPE N, SIZE bytes"
  (declare (type u32 n o size))
  (cond ((and (= o #x3014) (= size 4)) (aref *cmd-status* n))
        ((and (= o #x3104) (= size 4)) #x80000008)                       ; empty, eight free entries
        ((and (= o #x3204) (= size 4)) (aref *qtype* n))
        ((and (= o #x321C) (= size 4)) (aref *qmask* n))
        ((and (= o #x322C) (= size 4)) (aref *qmask* n))                  ; each group of the mask complete
        ((and (= o #x4004) (= size 4))
         (setf (aref *out-full* n) 0)
         (aref *out-mbox* n))
        ((and (= o #x400C) (= size 4)) 0)
        ((and (= o #x4014) (= size 4)) (mbox-stat n))
        ((and (= o #x401C) (= size 4)) (aref *runcntl* n))
        ((and (= o #x4024) (= size 4)) (aref *status* n))
        ((and (= o #x4034) (= size 4)) (aref *npc* n))
        ((and (= o #x1400C) (= size 4)) (aref *sig1* n))
        ((and (= o #x1C00C) (= size 4)) (aref *sig2* n))
        (t (unassigned (+ +be-base+ (* n #x80000) #x40000 o) size 0 0) 0)))

(defun ps-write (n o size v)
  (declare (type u32 n o size) (type u64 v))
  (let ((w (ldb (byte 32 0) v)))
    (declare (type u32 w))
    (cond ((and (= o #x3004) (= size 4)) (setf (aref *lsa* n) w))
          ((and (= o #x3008) (= size 8)) (setf (aref *eah* n) (ldb (byte 32 32) v) (aref *eal* n) w))
          ((and (= o #x3008) (= size 4)) (setf (aref *eah* n) w))
          ((and (= o #x300C) (= size 4)) (setf (aref *eal* n) w))
          ((and (= o #x3010) (= size 4)) (setf (aref *size-tag* n) w))
          ((and (= o #x3014) (= size 4)) (setf (aref *class-cmd* n) w) (spe-dma n))
          ((and (= o #x3204) (= size 4)) (setf (aref *qtype* n) w))
          ((and (= o #x321C) (= size 4)) (setf (aref *qmask* n) w))
          ((and (= o #x400C) (= size 4)) (in-mbox-put n w))
          ((and (= o #x401C) (= size 4)) (spe-run n w))
          ((and (= o #x4034) (= size 4)) (setf (aref *npc* n) w))
          ((and (= o #x1400C) (= size 4)) (setf (aref *sig1* n) w))
          ((and (= o #x1C00C) (= size 4)) (setf (aref *sig2* n) w))
          (t (unassigned (+ +be-base+ (* n #x80000) #x40000 o) size 1 v))))
  nil)

(defconstant +cntl-sc+ #x1)                ; MFC_CNTL, LSB-0
(defconstant +cntl-sm+ #x10)
(defconstant +cntl-ss+ #x300)
(defconstant +cntl-q+ #x4000)
(defconstant +cntl-pc+ #x8000)
(defconstant +cntl-ps+ #x3000000)
(defconstant +cntl-dh+ #x800000000)

(defun mfc-cntl-write (n v)
  (declare (type u32 n) (type u64 v))
  (let ((c (logand (aref *mfc-cntl* n) +cntl-ss+)))
    (declare (type u64 c))
    (when (= (logand v +cntl-sm+) 0)
      (setq c (if (= (logand v +cntl-sc+) 0) 0 +cntl-ss+)))
    (when (/= (logand v +cntl-pc+) 0) (setq c (logior c +cntl-ps+)))
    (setf (aref *mfc-cntl* n) (logior c (logand v +cntl-dh+))))
  nil)

(defun p2-read (n o size)
  (declare (type u32 n o size))
  (cond ((and (= o #x3000) (= size 8)) (logior (aref *mfc-cntl* n) +cntl-q+))
        ((and (= o #x4000) (= size 8)) (setf (aref *oi-full* n) 0) (aref *oi-mbox* n))
        ((and (= o #x4004) (= size 4)) (setf (aref *oi-full* n) 0) (aref *oi-mbox* n))
        ((and (= size 8) (< o (* 8 +p2-words+))) (aref *p2* (+ (* n +p2-words+) (ash o -3))))
        (t (unassigned (+ +be-base+ (* n #x80000) #x60000 o) size 0 0) 0)))

(defun p2-write (n o size v)
  (declare (type u32 n o size) (type u64 v))
  (cond ((and (= o #x3000) (= size 8)) (mfc-cntl-write n v))
        ((and (= size 8) (< o (* 8 +p2-words+)) (/= o #x4000))
         (let ((i (+ (* n +p2-words+) (ash o -3))))
           (when (= (aref *p2-named* i) 0)
             (setf (aref *p2-named* i) 1)
             (say 2 "ps3: spe " (udec n) ": privilege 2 " (hex o 4) " := " (hex v 16) ", kept (its effect is not described)"))
           (setf (aref *p2* i) v)))
        (t (unassigned (+ +be-base+ (* n #x80000) #x60000 o) size 1 v)))
  nil)

;; An MFC's interrupts ([CBEHB] 9.8): a condition sets its bit in INT_Stat_classN (P1 x'140' + 8N) whether
;; or not INT_Mask_classN (x'100' + 8N) enables it. When it sets an enabled bit, the MFC sends an interrupt
;; packet to the destination of INT_Route (x'180'; [CBEREG] 3.2.2.5: class N's priority in MSB-0 bits 16N:16N+3,
;; its destination, node and unit, in 16N+8:16N+15), with the class and the SPE's ISRC ([CBEHB] Table 9-24).
;; A bit already set sends nothing more; a mask written over a bit already set sends nothing *(unverified:
;; [CBEHB] 9.8 does not say)*.
(defun spe-isrc (n)
  "the ISRC of SPE N: its BIF node and unit IDs, the same nibble ([CBEHB] Table 9-24)"
  (declare (type u32 n))
  (let ((id (case n (0 4) (1 7) (2 3) (3 8) (4 2) (5 9) (6 1) (t 10))))
    (declare (type u32 id))
    (logior (ash id 4) id)))

(defun mfc-int-raise (n class bits)
  "conditions BITS of class CLASS on SPE N: recorded, and the packet sent for a newly set enabled bit"
  (declare (type u32 n class) (type u64 bits))
  (let* ((base (* n +p1-words+))
         (si (+ base (ash (+ #x140 (* 8 class)) -3)))
         (new (logand bits (lognot (aref *p1* si)) (aref *p1* (+ base (ash (+ #x100 (* 8 class)) -3)))))
         (route (aref *p1* (+ base (ash #x180 -3))))
         (sh (- 60 (* 16 class))))
    (declare (type u32 base si sh) (type u64 new route))
    (setf (aref *p1* si) (logior (aref *p1* si) bits))
    (unless (= new 0)
      (iic-send (ldb (byte 8 (- sh 12)) route) (ldb (byte 4 sh) route) class (spe-isrc n))))
  nil)

(defun p1-read (n o size)
  (declare (type u32 n o size))
  (if (= size 8)
      (aref *p1* (+ (* n +p1-words+) (ash o -3)))
      (progn (unassigned (+ +p1-base+ (* n #x2000) o) size 0 0) 0)))

(defun p1-write (n o size v)
  (declare (type u32 n o size) (type u64 v))
  (if (= size 8)
      (let ((i (+ (* n +p1-words+) (ash o -3))))
        (if (or (= o #x140) (= o #x148) (= o #x150))
            (setf (aref *p1* i) (logand (aref *p1* i) (lognot v)))   ; INT_Stat: a 1 resets the bit
            (progn
              (when (= (aref *p1-named* i) 0)
                (setf (aref *p1-named* i) 1)
                (say 2 "ps3: spe " (udec n) ": privilege 1 " (hex o 4) " := " (hex v 16) ", kept (its effect is not described)"))
              (setf (aref *p1* i) v))))
      (unassigned (+ +p1-base+ (* n #x2000) o) size 1 v))
  nil)

(defun spe-read (pa size)
  (declare (type u64 pa) (type u32 size))
  (if (= (spe-p pa) 2)
      (let ((off (- pa +p1-base+)))
        (p1-read (ldb (byte 3 13) off) (ldb (byte 13 0) off) size))
      (let* ((off (- pa +be-base+)) (n (ldb (byte 3 19) off)) (o (ldb (byte 19 0) off)))
        (cond ((< o #x40000) (ls-read n o size))
              ((< o #x60000) (ps-read n (- o #x40000) size))
              (t (p2-read n (- o #x60000) size))))))

(defun spe-write (pa size v)
  (declare (type u64 pa v) (type u32 size))
  (if (= (spe-p pa) 2)
      (let ((off (- pa +p1-base+)))
        (p1-write (ldb (byte 3 13) off) (ldb (byte 13 0) off) size v))
      (let* ((off (- pa +be-base+)) (n (ldb (byte 3 19) off)) (o (ldb (byte 19 0) off)))
        (cond ((< o #x40000)
               (ls-write n o size v)
               (when (and (= o +go-lsa+) (/= (logand (aref *status* n) +st-is+) 0)) (isolate-go n)))
              ((< o #x60000) (ps-write n (- o #x40000) size v))
              (t (p2-write n (- o #x60000) size v)))))
  nil)
