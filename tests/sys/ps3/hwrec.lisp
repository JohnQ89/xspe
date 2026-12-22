;;;; hwrec.lisp - the PS3's lle PPU in blocks (src/rec/ppc.lisp, HW-CPU-BLOCK) against its interpreter.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Each case runs one program twice from the same state through THREAD-RUN, the recompiler off and then on, and
;;;; prints what the interpreter left; the blocks must leave the same, to the instruction (a difference prints
;;;; both). The run loop, the lookup, the invalidation and the translator are the machine's own. The blocks' machine
;;;; code is not run: HOST-CODE-RUN is this file's, which does what that code does with the words it was made of
;;;; (BLOCK-WORDS), an instruction isel plans (NATIVE-P) with no hook and no way out of the block, the others through
;;;; their entries (REC-STEP/name).

(in-package :sys.ps3.hw)

(defun out (what &rest vs)
  (format t "~A:" what)
  (dolist (v vs) (if (listp v) (dolist (x v) (format t " ~X" x)) (format t " ~X" v)))
  (terpri))

(defun native-p (name)
  "is an instruction of NAME taken as native code here? Those of the programs below that have a plan on x86-64, and
   the MSR's, which have none yet and could: a block must end after them all the same"
  (member name '("ADDI" "ORI" "B" "BC" "MTMSRD" "MTMSR" "MFMSR") :test #'string=))

(defvar *blocks-run* 0)
(defvar *longest* 0 "the instructions of the longest block run")

(defvar *words* (make-hash-table :test 'equal) "(the drops of every block so far . a block's entry) -> its words")

(defun block-words (entry cpu len)
  "the words the block at ENTRY was made of: memory's at its first run, which its translation comes right before"
  (let ((key (cons rec::*rec-gen* entry)) (pa (hw-code-block-p cpu (ppu-pc cpu))))
    (or (gethash key *words*)
        (setf (gethash key *words*) (loop for i below len collect (phys-read (+ pa (* 4 i)) 4))))))

(defun native-run (cpu w)
  "the instruction W at CPU's pc run as native code runs it, whatever memory holds there by now"
  (let* ((pa (hw-code-block-p cpu (ppu-pc cpu))) (now (host-wmem-read32 pa)))
    (host-wmem-write32 pa (bswap 32 w))
    (isa.ppc::ppu-step cpu)
    (host-wmem-write32 pa now)))

(defun block-run (entry cpu)
  (let* ((slot (rec::rec-slot (ppu-pc cpu))) (len (aref rec::*rec-len* slot)) (n 0))
    (unless (= (aref rec::*rec-entry* slot) entry) (error "no block at ~X has the entry ~D" (ppu-pc cpu) entry))
    (setq *blocks-run* (+ *blocks-run* 1) *longest* (max *longest* len))
    (dolist (w (block-words entry cpu len) n)
      (let* ((insn (find (isa.ppc:ppu-decode w) (isa-insn-list 'isa.ppc::ppu) :key #'insn-index))
             (name (and insn (symbol-name (insn-name insn))))
             (leave (cond ((null insn) (rec::rec-step cpu w))
                          ((native-p name) (native-run cpu w) nil)
                          (t (funcall (symbol-function (find-symbol (concatenate 'string "REC-STEP/" name) :rec))
                                      cpu w)))))
        (setq n (+ n 1))
        (when leave (return n))))))
(setf (symbol-function 'rec::host-code-run) #'block-run)

;;; ---- a program run both ways

(defconstant +at+ #x4000)
(defconstant +hv+ #x9000000000000000)           ; SF HV, real mode, EE clear
(defconstant +b-self+ #x48000000)

(defun place (words &optional (at +at+))
  (loop for w in words for a from at by 4 do (phys-write a 4 w)))

(defun left (c)
  "what a run leaves, for the comparison"
  (list :pc (ppu-pc c) :msr (ppu-msr c) :srr0 (aref (ppu-spr c) 26) :srr1 (aref (ppu-spr c) 27)
        :hsrr0 (aref (ppu-spr c) isa.ppc::+spr-hsrr0+) :dar (aref (ppu-spr c) 19)
        :r3 (aref (ppu-gpr c) 3) :r4 (aref (ppu-gpr c) 4) :r5 (aref (ppu-gpr c) 5)
        :insns *insns* :interrupts *intrs* :faults *faults* :named *unassigned-last-pc*))

(defun run-one (rec words n setup)
  (let ((c (aref *threads* 0)))
    (cpu-reset)
    (setq rec::*rec-enabled* rec *ticks* 0 *slice-i* 0 *insns* 0)
    (place (list +b-self+) #x380)
    (place (list +b-self+) #x700)
    (place (list +b-self+) #x900)
    (place (list +b-self+) #x980)
    (place words)
    (dotimes (r 32) (setf (aref (ppu-gpr c) r) 0))
    (setf (ppu-pc c) +at+ (ppu-msr c) +hv+
          (ppu-dec-tb c) 0 (ppu-hdec-tb c) 0
          (aref (ppu-spr c) isa.ppc::+spr-dec+) #x7FFFFFFF (aref (ppu-spr c) isa.ppc::+spr-hdec+) #x7FFFFFFF)
    (funcall setup c)
    (thread-run 0 n)
    (left c)))

(defun both (what words n setup &rest shown)
  "WORDS at 4000h for N ticks after SETUP, both ways; prints of what the interpreter left the values SHOWN"
  (let ((i (run-one 0 words n setup)) (ran *blocks-run*) (b (run-one 1 words n setup)))
    (when (= ran *blocks-run*) (out "no block ran" what))
    (if (equal i b)
        (progn (format t "~A:" what)
               (dolist (k shown) (format t " ~(~A~) ~X" k (getf i k)))
               (terpri))
        (progn (format t "~A: DIFFER~%  interpreter ~X~%  blocks      ~X~%" what i b)))))

(defun gpr (c r v) (setf (aref (ppu-gpr c) r) v))
(defun nops (n) (loop repeat n collect #x38630001))             ; addi r3,r3,1

;;; ---- the interrupts at the interpreter's instruction

(defun timer-cases ()
  ;; 30 additions and a branch back, the decrementer negative from tick 40 * (V + 1) on
  (let ((words (append (nops 30) (list #x4BFFFF88))))
    (dolist (v '(0 1 2 3 9))
      (both (format nil "the decrementer at ~D, EE set" v) words 600
            (lambda (c) (setf (ppu-msr c) (logior +hv+ #x8000) (aref (ppu-spr c) isa.ppc::+spr-dec+) v)) :srr0 :r3))
    (both "the decrementer at 2, EE clear" words 600
          (lambda (c) (setf (aref (ppu-spr c) isa.ppc::+spr-dec+) 2)) :pc :r3 :interrupts)
    (dolist (hdice '(1 0))
      (both (format nil "the hypervisor's at 3, HDICE ~D, problem state, EE clear" hdice) words 600
            (lambda (c) (setf (ppu-msr c) (logior +hv+ #x4000) (aref (ppu-spr c) isa.ppc::+spr-hdec+) 3
                              (aref (ppu-spr c) isa.ppc::+spr-lpcr+) hdice)) :pc :hsrr0 :r3 :interrupts)))
  ;; an interrupt that waits, EE set and cleared again by mtmsrd with L = 1 in one straight run
  (both "a waiting decrementer, mtmsrd sets EE and clears it 3 on"
        (append (nops 4) (list #x7C810164) (nops 2) (list #x7CA10164) (nops 4) (list +b-self+)) 60
        (lambda (c) (gpr c 4 #x8002) (setf (aref (ppu-spr c) isa.ppc::+spr-dec+) #xFFFFFFFF)) :srr0 :r3 :interrupts)
  ;; the same bit by mtmsr
  (both "the same by mtmsr"
        (append (nops 4) (list #x7C810124) (nops 2) (list #x7CA10124) (nops 4) (list +b-self+)) 60
        (lambda (c) (gpr c 4 #x8002) (setf (aref (ppu-spr c) isa.ppc::+spr-dec+) #xFFFFFFFF)) :srr0 :r3 :interrupts)
  ;; 45 loads and then mftb: 46 ticks on is 1 of the time base
  (both "mftb 46 instructions into a run"
        (append (list #x7C8C42E6) (loop repeat 45 collect #x80C70000) (list #x7CAC42E6 +b-self+)) 100
        (lambda (c) (gpr c 7 #x5000)) :r4 :r5))

;;; ---- faults, pages, the count

(defun edge-cases ()
  ;; ld r8,0(r9) with DR set and no SLB entry: a data segment interrupt at 380h
  (both "a load that faults 5 into a run"
        (append (nops 5) (list #xE9090000) (nops 5) (list +b-self+)) 8
        (lambda (c) (gpr c 9 #x123456789000) (setf (ppu-msr c) (logior +hv+ #x10))) :srr0 :dar :r3 :insns)
  (both "a word that is no instruction 5 into a run" (append (nops 5) (list 0) (nops 5)) 20 (lambda (c) c)
        :srr0 :r3 :insns :faults)
  ;; lwz r6,0(r7) where no unit answers
  (both "a device's read 4 into a run: the pc its message names"
        (append (nops 4) (list #x80C70000) (nops 4) (list +b-self+)) 20 (lambda (c) (gpr c 7 #x2F000000000)) :named)
  (setq *hw-mmio-written* 0)
  (phys-read #x2F000000000 4)
  (out "a device was reached, a read, and the block is left after it" *hw-mmio-written*)
  (setq *longest* 0)
  (both "a run over a page's end" (list #x48000FF4) 100
        (lambda (c) (declare (ignore c)) (place (append (nops 12) (list +b-self+)) #x4FF4)) :pc :r3)
  (out "its longest block, of the 13 instructions from 4FF4h" *longest*)
  ;; the sample every 2^24 instructions, which a block may pass
  (let ((*fmt-verbose* 3))
    (setq *insns* 0)
    (run-one 1 (append (nops 30) (list #x4BFFFF88)) 40 (lambda (c) (declare (ignore c)) (setq *insns* #xFFFFF5)))))

;;; ---- code that is written over

(defun code-cases ()
  ;; r5 (addi r3,r3,100) stored over the instruction 2 after the store, in the block that runs
  (both "a store over its own block" (list #x90A70000 #x38630001 #x38630001 +b-self+) 20
        (lambda (c) (gpr c 5 #x38630100) (gpr c 7 (+ +at+ 8))) :r3)
  (let ((c (aref *threads* 0)) (t1 (aref *threads* 1)))
    (flet ((again () (setf (ppu-pc c) +at+ (ppu-msr c) +hv+ (aref (ppu-gpr c) 3) 0)
             (thread-run 0 10) (aref (ppu-gpr c) 3)))
      (run-one 1 (list #x38630001 +b-self+) 10 (lambda (c) c))
      (out "a block run again: r3" (again))
      (let ((w *hw-code-writes*))
        (phys-write (+ +at+ #x200) 4 1)
        (out "a store elsewhere in its page: r3, lines dropped" (again) (- *hw-code-writes* w)))
      (phys-write +at+ 4 #x38630002)
      (out "written over by a store: r3" (again))
      (place (list #x90A70000 +b-self+) #x6000)
      (setf (ppu-pc t1) #x6000 (ppu-msr t1) +hv+ (aref (ppu-gpr t1) 5) #x38630003 (aref (ppu-gpr t1) 7) +at+)
      (thread-run 1 4)
      (out "by the other thread: r3" (again))
      (lv1-ohci-reset)
      (dev.usb.core:usb-hc-wr32 *lv1-ohci* (+ #x80000000 +at+) (bswap 32 #x38630004))
      (out "by the USB controller's DMA, 32 bits: r3" (again))
      (dev.usb.core:usb-hc-wr8 *lv1-ohci* (+ #x80000000 +at+ 3) 5)
      (out "8 bits: r3" (again)))))

(mem-reset)
(timer-cases)
(edge-cases)
(code-cases)
