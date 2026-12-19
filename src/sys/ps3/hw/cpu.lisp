;;;; cpu.lisp - the PPU's two threads: their accesses through translation to the real map, interrupts, the run loop.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The PowerPC guest with its 64-bit operating environment (src/isa/ppc,
;;;; the model cellhv), interpreted. The hooks the description leaves to a
;;;; machine, defined again here: the bus (bus.lisp: every load, store and
;;;; fetch at an effective address), which translates through the running
;;;; thread's state (ppc64-translate: [PPCISA] Book III 4.4 real mode, 4.5
;;;; the SLB and the page table) to a real address of mem.lisp; and the
;;;; page table's own reads and writes, at real addresses.
;;;;
;;;; The two threads share the PPU ([PPCISA] Book III 1.7: each thread has
;;;; its own registers, PIR 0 and 1). They run in turn, +SLICE+ ticks each,
;;;; one instruction a tick; the time base counts at +TB-HZ+ from the ticks.
;;;; A thread starts at the system reset vector (boot.lisp) only when the
;;;; run enables it: thread 0 at the start; thread 1 when LV1 starts it
;;;; *(how LV1 starts the second thread is not described yet: CTRL[TE]
;;;; ([CBEPH], unverified); until then it waits, and the run says so)*.
;;;; The decrementer and the hypervisor decrementer are the description's
;;;; (it counts them from the time base); their interrupts are taken here
;;;; before an instruction, when the description delivers them.

(in-package :sys.ps3.hw)

(defconstant +cpu-go+ 0)
(defconstant +cpu-stop+ 1)

(declaim (type (simple-array ppu (2)) *threads*)
         (type (simple-array u8 (2)) *running*) (type u32 *now* *faults* *intrs*))
(defparameter *threads* (make-array 2 :element-type 'ppu :initial-contents (list (make-ppu) (make-ppu))))
(defparameter *now* 0)                    ; the thread that runs now: the bus translates through its state
(defparameter *running* (make-array 2 :element-type 'u8 :initial-element 0))
(defparameter *faults* 0)
(defparameter *intrs* 0)

;;; ---- the time base -------------------------------------------------------------------------------

;; the PPU's time base from the run's ticks (src/isa/ppc reads it through ppu-timebase)
(defun ppu-timebase ()
  (floor (* *ticks* (floor +tb-hz+ 100000)) (floor +ppu-hz+ 100000)))

;;; ---- the bus ----------------------------------------------------------------------------------------

(defconstant +no-pa+ #xFFFFFFFFFFFFFFFF)

(defun data-pa (ea store)
  "the real address of a load's (STORE 0) or a store's (1) effective address EA, or +NO-PA+ with the
   interrupt the translation raised left in the thread's state"
  (declare (type u64 ea) (type u32 store))
  (let ((pa (ppc64-translate (aref *threads* *now*) ea (if (= store 1) +acc-store+ +acc-load+))))
    (declare (type u64 pa))
    (if (= pa +ppc64-fault+) +no-pa+ pa)))

(defun ppc-bus-read8 (a) (declare (type u64 a)) (let ((pa (data-pa a 0))) (if (= pa +no-pa+) 0 (phys-read pa 1))))
(defun ppc-bus-read16 (a) (declare (type u64 a)) (let ((pa (data-pa a 0))) (if (= pa +no-pa+) 0 (phys-read pa 2))))
(defun ppc-bus-read32 (a) (declare (type u64 a)) (let ((pa (data-pa a 0))) (if (= pa +no-pa+) 0 (phys-read pa 4))))
(defun ppc-bus-read64 (a) (declare (type u64 a)) (let ((pa (data-pa a 0))) (if (= pa +no-pa+) 0 (phys-read pa 8))))
(defun ppc-bus-write8 (a v)
  (declare (type u64 a) (type u8 v))
  (let ((pa (data-pa a 1))) (unless (= pa +no-pa+) (phys-write pa 1 v))))
(defun ppc-bus-write16 (a v)
  (declare (type u64 a) (type u16 v))
  (let ((pa (data-pa a 1))) (unless (= pa +no-pa+) (phys-write pa 2 v))))
(defun ppc-bus-write32 (a v)
  (declare (type u64 a) (type u32 v))
  (let ((pa (data-pa a 1))) (unless (= pa +no-pa+) (phys-write pa 4 v))))
(defun ppc-bus-write64 (a v)
  (declare (type u64 a) (type u64 v))
  (let ((pa (data-pa a 1))) (unless (= pa +no-pa+) (phys-write pa 8 v))))
(defun ppc-bus-read128 (a)
  (declare (type u64 a))
  (let ((pa (data-pa a 0)))
    (if (= pa +no-pa+) 0 (logior (ash (phys-read pa 8) 64) (phys-read (+ pa 8) 8)))))
(defun ppc-bus-write128 (a v)
  (declare (type u64 a) (type (unsigned-byte 128) v))
  (let ((pa (data-pa a 1)))
    (unless (= pa +no-pa+)
      (phys-write pa 8 (ldb (byte 64 64) v))
      (phys-write (+ pa 8) 8 (ldb (byte 64 0) v)))))
(defun ppc-bus-fetch32 (a)
  (declare (type u64 a))
  (let ((pa (ppc64-translate (aref *threads* *now*) a +acc-fetch+)))
    (declare (type u64 pa))
    (if (= pa +ppc64-fault+) 0 (phys-read pa 4))))

;; the page table's accesses, at real addresses (src/isa/ppc's hooks)
(defun ppc64-phys-read64 (pa) (declare (type u64 pa)) (phys-read pa 8))
(defun ppc64-phys-write64 (pa v) (declare (type u64 pa v)) (phys-write pa 8 v) nil)

;; CTRL's thread enables ([LINUXPPC] reg.h CTRL_TE; isa.ppc's ppu-ctrl-written): both threads' copies made
;; alike; a thread whose enable is set runs, from the system reset vector when it was off *(unverified: where
;; a thread that TE starts begins)*; one whose enable is cleared waits
(defun ppu-ctrl-written (cpu v)
  (declare (type ppu cpu) (type u32 v) (ignore cpu))
  (dotimes (k +threads+)
    (let ((c (aref *threads* k)) (on (ldb (byte 1 (- 23 k)) v)))
      (setf (aref (ppu-spr c) 152) v)
      (when (and (= on 1) (= (aref *running* k) 0))
        (say 1 "ps3: thread " (udec k) " enabled by CTRL; it starts at the system reset vector")
        (setf (ppu-pc c) #x100 (ppu-npc c) #x104))
      (setf (aref *running* k) on)))
  nil)

;; the SPRs one register for both threads ([CBEREG] Table 12-1, "Duplicated for Multithreading" No; isa.ppc's
;; ppu-shared-spr-written): the other thread's copy made alike. LPCR is partly per thread (MER, RMI and HDICE
;; are kept by each thread: 12.1.4), so only its shared bits are copied. HDEC's start point and the time base's
;; offset (TBL, TBU writes) are kept in the ppu struct, so they are copied too
(defun ppu-shared-spr-written (cpu n v)
  (declare (type ppu cpu) (type (unsigned-byte 10) n) (type u64 v))
  (dotimes (k +threads+)
    (let ((c (aref *threads* k)))
      (unless (eq c cpu)
        (cond ((= n isa.ppc::+spr-lpcr+)
               (setf (aref (ppu-spr c) n)
                     (logior (logand (aref (ppu-spr c) n) isa.ppc::+lpcr-thread+) (logand v isa.ppc::+lpcr-shared+))))
              ((= n isa.ppc::+spr-hdec+)
               (setf (aref (ppu-spr c) n) v (ppu-hdec-tb c) (ppu-hdec-tb cpu)))
              ((or (= n isa.ppc::+spr-tbl-w+) (= n isa.ppc::+spr-tbu-w+))
               (setf (ppu-tbo c) (ppu-tbo cpu)))
              (t (setf (aref (ppu-spr c) n) v))))))
  nil)

;; TSRR: the other thread's SPR N (isa.ppc's ppu-other-spr)
(defun ppu-other-spr (cpu n)
  (declare (type ppu cpu) (type (unsigned-byte 10) n))
  (dotimes (k +threads+ 0)
    (let ((c (aref *threads* k)))
      (unless (eq c cpu) (return (aref (ppu-spr c) n))))))

;;; ---- the threads ----------------------------------------------------------------------------------

(defun thread-reset (cpu pir)
  "a thread as the system reset interrupt leaves it ([PPCISA] Book III 5.5.1): at 0x100 in hypervisor real
   mode, PIR PIR"
  (declare (type ppu cpu) (type u32 pir))
  (setf (ppu-msr cpu) #x9000000000000000       ; SF and HV: 64-bit hypervisor state, real mode, EE clear
        (aref (ppu-spr cpu) isa.ppc::+spr-hrmor+) 0
        (aref (ppu-spr cpu) +spr-pir+) pir
        (ppu-pc cpu) #x100 (ppu-npc cpu) #x104)
  nil)

(defun cpu-reset ()
  (dotimes (k +threads+)
    (thread-reset (aref *threads* k) k)
    (setf (aref *running* k) 0))
  (setf (aref *running* 0) 1)
  (setq *now* 0 *faults* 0 *intrs* 0)
  nil)

(defun say-cpu ()
  (dotimes (k +threads+)
    (let ((c (aref *threads* k)))
      (say 0 "ps3: thread " (udec k) " running " (udec (aref *running* k)) " pc " (hex (ppu-pc c) 16)
           " msr " (hex (ppu-msr c) 16) " lr " (hex (ppu-lr c) 16) " ctr " (hex (ppu-ctr c) 16))
      ;; the partition registers and the interrupt save registers
      (say 0 "ps3:   lpcr " (hex (aref (ppu-spr c) isa.ppc::+spr-lpcr+) 16) " lpidr " (hex (aref (ppu-spr c) isa.ppc::+spr-lpidr+) 8)
           " rmor " (hex (aref (ppu-spr c) isa.ppc::+spr-rmor+) 16) " hrmor " (hex (aref (ppu-spr c) isa.ppc::+spr-hrmor+) 16))
      (say 0 "ps3:   srr0 " (hex (aref (ppu-spr c) isa.ppc::+spr-srr0+) 16) " srr1 " (hex (aref (ppu-spr c) isa.ppc::+spr-srr1+) 16)
           " hsrr0 " (hex (aref (ppu-spr c) isa.ppc::+spr-hsrr0+) 16) " hsrr1 " (hex (aref (ppu-spr c) isa.ppc::+spr-hsrr1+) 16))
      (dotimes (r 8)
        (say 0 "ps3:   r" (udec (* r 4)) " " (hex (aref (ppu-gpr c) (* r 4)) 16) " " (hex (aref (ppu-gpr c) (+ (* r 4) 1)) 16)
             " " (hex (aref (ppu-gpr c) (+ (* r 4) 2)) 16) " " (hex (aref (ppu-gpr c) (+ (* r 4) 3)) 16)))))
  nil)

(defun thread-run (k n)
  "N instructions of thread K, or fewer when it stops on an exception it cannot take -> +CPU-GO+ or +CPU-STOP+"
  (declare (type u32 k) (type u64 n))
  (let ((c (aref *threads* k)) (i 0))
    (declare (type u64 i))
    (setq *now* k)
    (loop
      (when (>= i n) (return +cpu-go+))
      ;; the decrementers' interrupts before the instruction, when the description delivers them: the
      ;; hypervisor decrementer's first ([PPCISA] Book III 5.8: its priority is above the decrementer's)
      (when (= (+ (ppc-interrupt c #x980) (ppc-interrupt c #x900)) 1) (setq *intrs* (+ *intrs* 1)))
      ;; the IIC's external interrupt signal (iic.lisp), taken when MSR[EE] allows. [PPCISA-B3] 5.7 gives
      ;; the external and both decrementer interrupts equal ordering; here the decrementers are checked first
      (when (and (= (iic-signal k) 1) (= (ppc-interrupt c #x500) 1)) (setq *intrs* (+ *intrs* 1)))
      (setq *pc-now* (ppu-pc c))
      (isa.ppc::ppu-step c)
      (setq i (+ i 1) *insns* (+ *insns* 1))
      (unless (= (ppu-exc c) 0)
        (setq *faults* (+ *faults* 1))
        (when (<= *faults* 32)
          (say 2 "ps3: thread " (udec k) " exception " (udec (ppu-exc c)) " at " (hex (ppu-pc c) 16) " msr "
               (hex (ppu-msr c) 16) " insn " (hex (phys-read (ppu-pc c) 4) 8)))
        (ppc-take-exception c)
        (unless (= (ppu-exc c) 0)
          (say 0 "ps3: thread " (udec k) " stops at " (hex (ppu-pc c) 16)
               ": an exception the description cannot take (code " (udec (ppu-exc c)) ")")
          (return +cpu-stop+))))))

(defun cpu-run (until)
  "the threads to *TICKS* UNTIL, a slice each in turn (the ticks move by a slice after both) -> +CPU-GO+ or
   +CPU-STOP+"
  (declare (type u64 until))
  (loop
    (when (>= *ticks* until) (return +cpu-go+))
    (let ((n (min +slice+ (- until *ticks*))))
      (declare (type u64 n))
      (dotimes (k +threads+)
        (when (= (aref *running* k) 1)
          (when (= (thread-run k n) +cpu-stop+)
            (say-cpu)
            (return-from cpu-run +cpu-stop+))))
      (setq *ticks* (+ *ticks* n)))))
