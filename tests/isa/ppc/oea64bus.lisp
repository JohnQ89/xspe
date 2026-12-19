;;;; oea64bus.lisp - the 64-bit operating environment through a machine's bus (cellhv, XSPE_PPC_BUS).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The machine's accesses (bus.lisp) are defined here as a machine defines them: each access translates
;;;; its address with ppc64-translate for the access's kind and reads or writes the flat memory at the real
;;;; address, or does nothing when the translation faults (the exception is then in ppu-exc, and the
;;;; instruction does not write its register: ppu-commit in ldst.lisp). Expected values are [PPCISA] Book III
;;;; (sections named before each check, as in oea64.lisp).

(defpackage :test.ppc64bus (:use :cl :core :isa.ppc))
(in-package :test.ppc64bus)

(defvar *tcpu* nil "the cpu whose translation the accesses use")

(defun pa-or-fault (a access)
  (ppc64-translate *tcpu* a access))

(defun ppc-bus-read8 (a) (let ((pa (pa-or-fault a +acc-load+))) (if (= pa +ppc64-fault+) 0 (with-isa (ppu) (mem-read 8 pa (mem-order))))))
(defun ppc-bus-read16 (a) (let ((pa (pa-or-fault a +acc-load+))) (if (= pa +ppc64-fault+) 0 (with-isa (ppu) (mem-read 16 pa (mem-order))))))
(defun ppc-bus-read32 (a) (let ((pa (pa-or-fault a +acc-load+))) (if (= pa +ppc64-fault+) 0 (with-isa (ppu) (mem-read 32 pa (mem-order))))))
(defun ppc-bus-read64 (a) (let ((pa (pa-or-fault a +acc-load+))) (if (= pa +ppc64-fault+) 0 (with-isa (ppu) (mem-read 64 pa (mem-order))))))
(defun ppc-bus-write8 (a v) (let ((pa (pa-or-fault a +acc-store+))) (unless (= pa +ppc64-fault+) (with-isa (ppu) (mem-write 8 pa v (mem-order))))) nil)
(defun ppc-bus-write16 (a v) (let ((pa (pa-or-fault a +acc-store+))) (unless (= pa +ppc64-fault+) (with-isa (ppu) (mem-write 16 pa v (mem-order))))) nil)
(defun ppc-bus-write32 (a v) (let ((pa (pa-or-fault a +acc-store+))) (unless (= pa +ppc64-fault+) (with-isa (ppu) (mem-write 32 pa v (mem-order))))) nil)
(defun ppc-bus-write64 (a v) (let ((pa (pa-or-fault a +acc-store+))) (unless (= pa +ppc64-fault+) (with-isa (ppu) (mem-write 64 pa v (mem-order))))) nil)
(defun ppc-bus-read128 (a) (let ((pa (pa-or-fault a +acc-load+))) (if (= pa +ppc64-fault+) 0 (with-isa (ppu) (mem-read 128 pa (mem-order))))))
(defun ppc-bus-write128 (a v) (let ((pa (pa-or-fault a +acc-store+))) (unless (= pa +ppc64-fault+) (with-isa (ppu) (mem-write 128 pa v (mem-order))))) nil)
(defun ppc-bus-fetch32 (a)
  (let ((pa (pa-or-fault a +acc-fetch+)))
    (if (= pa +ppc64-fault+) 0 (with-isa (ppu) (mem-read 32 pa (mem-order))))))

(defvar *fails* 0)
(defun expect (name got want)
  (if (= got want)
      (format t "ok ~A~%" name)
      (progn (setq *fails* (+ *fails* 1))
             (format t "FAIL ~A: got ~X want ~X~%" name got want))))

(defun gr (cpu n) (aref (ppu-gpr cpu) n))
(defun sp (cpu n) (aref (ppu-spr cpu) n))

;; SDR1 at #x100000 (256 KB of PTEGs), segment 0 with VSID #x42 (4 KB pages), PTE for page #x12 (RPN #x3000,
;; PP 0) and page #x13 (PP 3, read only): the PTEGs #x102800 and #x102880 (Book III 4.5.3)
(defun htab-setup (cpu)
  (setf (aref (ppu-spr cpu) 25) #x100000
        (aref (ppu-slb-e cpu) 0) #x08000000
        (aref (ppu-slb-v cpu) 0) (ash #x42 12))
  (ppc64-phys-write64 #x102800 #x42001)
  (ppc64-phys-write64 #x102808 #x3000)
  (ppc64-phys-write64 #x102880 #x42001)
  (ppc64-phys-write64 #x102888 #x4003)
  nil)

(defparameter *hv-dr-msr* (logior (ash 1 63) (ash 1 60) (ash 1 4)))    ; SF, HV, DR
(defparameter *skip64* '((mfspr 20 26) (mfspr 21 27) (addi 22 22 1) (addi 23 20 4) (mtspr 26 23) (rfid)))

;; assemble PROGRAM at the harness's *org* (flat), the vectors HANDLERS, INIT, step to the end delivering exceptions
;; (the program goes in through the bus, so in hypervisor real mode: its real addresses are its own)
(defun run-bus (program handlers init &optional (max 400))
  (let ((cpu (make-ppu)) (end 0) (n 0))
    (setq *tcpu* cpu)
    (setf (ppu-msr cpu) (logior (ash 1 63) (ash 1 60)))
    (setq end (isa.ppc::ppu-load-program program isa.ppc::*org*))
    (dolist (h handlers) (isa.ppc::ppu-load-program (second h) (first h)))
    (setf (ppu-pc cpu) isa.ppc::*org*)
    (htab-setup cpu)
    (when init (funcall init cpu))
    (loop
      (when (or (= (ppu-pc cpu) end) (>= n max)) (return))
      (ppu-step cpu)
      (unless (= (ppu-exc cpu) 0) (ppc-take-exception cpu))
      (setq n (+ n 1)))
    cpu))

;; a load from page #x5 (no PTE): the data storage interrupt at #x300 with DAR #x5000 and DSISR bit 1
;; (5.5.3); the load's register is not written (the access faulted), and the handler returns past it
(let ((cpu (run-bus '((lwz 4 0 3) (li 6 1))
                    (list (list #x300 *skip64*))
                    (lambda (c) (setf (ppu-msr c) *hv-dr-msr* (aref (ppu-gpr c) 3) #x5000)))))
  (expect "bus DSI: taken once" (gr cpu 22) 1)
  (expect "bus DSI: DAR" (sp cpu 19) #x5000)
  (expect "bus DSI: DSISR bit 1" (sp cpu 18) #x40000000)
  (expect "bus DSI: the load's register unchanged" (gr cpu 4) 0)
  (expect "bus DSI: the next instruction ran" (gr cpu 6) 1))

;; the faulted loads leave their registers as they were (5.5.3): a register that held 1234 before still holds
;; it; ld r3,8(r3) (a load into its own base, LV1's process start) keeps its base, so its retry reads the same
;; address; lfd, lvx and lmw the same
(let ((cpu (run-bus '((lwz 4 0 3) (ld 3 8 3) (lfd 1 0 5) (lvx 2 0 5) (lmw 29 0 5) (li 6 1))
                    (list (list #x300 *skip64*))
                    (lambda (c) (setf (ppu-msr c) (logior *hv-dr-msr* #x2002000)   ; FP (bit 13), VEC (bit 25)
                                      (aref (ppu-gpr c) 3) #x5000 (aref (ppu-gpr c) 5) #x5000
                                      (aref (ppu-gpr c) 4) 1234 (aref (ppu-fpr c) 1) 1234 (aref (ppu-vr c) 2) 1234
                                      (aref (ppu-gpr c) 29) 1234 (aref (ppu-gpr c) 30) 1234 (aref (ppu-gpr c) 31) 1234)))))
  (expect "bus DSI: five loads, five interrupts" (gr cpu 22) 5)
  (expect "bus DSI: lwz's register as it was" (gr cpu 4) 1234)
  (expect "bus DSI: ld r3,8(r3) keeps its base" (gr cpu 3) #x5000)
  (expect "bus DSI: lfd's register as it was" (aref (ppu-fpr cpu) 1) 1234)
  (expect "bus DSI: lvx's register as it was" (aref (ppu-vr cpu) 2) 1234)
  (expect "bus DSI: lmw's r29 as it was" (gr cpu 29) 1234)
  (expect "bus DSI: lmw's r31 as it was" (gr cpu 31) 1234)
  (expect "bus DSI: the next instruction ran" (gr cpu 6) 1))

;; a store to the read-only page #x13 (PP 3, Figure 30): DSISR bits 4 and 6 (5.5.3), memory unchanged
(let ((cpu (run-bus '((stw 5 0 3) (li 6 1))
                    (list (list #x300 *skip64*))
                    (lambda (c) (setf (ppu-msr c) *hv-dr-msr* (aref (ppu-gpr c) 3) #x13000
                                      (aref (ppu-gpr c) 5) 77)))))
  (expect "bus protection: DSISR bits 4 and 6" (sp cpu 18) (logior #x08000000 #x02000000))
  (expect "bus protection: the page is unchanged" (with-isa (ppu) (mem-read 32 #x3000 (mem-order))) 0))

;; a load from page #x12 (PP 0, read/write): the translated real address is read (RPN #x3000)
(let ((cpu (run-bus '((lwz 4 0 3)) nil
                    (lambda (c) (setf (ppu-msr c) *hv-dr-msr* (aref (ppu-gpr c) 3) #x12000)))))
  (expect "bus load: through the translation, no interrupt" (ppu-exc cpu) 0)
  (expect "bus load: r4 from the real page (zero there)" (gr cpu 4) 0))

;; an instruction fetch under IR from page #x5 (no PTE): the instruction storage interrupt (5.5.5),
;; SRR0 the fetch's address, SRR1 bit 33 set, and no instruction executed (the word is 0 with the fault)
(let* ((cpu (make-ppu)))
  (setq *tcpu* cpu)
  (setf (ppu-msr cpu) (logior (ash 1 63) (ash 1 60)))
  (htab-setup cpu)
  (setf (ppu-msr cpu) (logior (ash 1 63) (ash 1 60) (ash 1 5)) (ppu-pc cpu) #x5000)
  (ppu-step cpu)
  (expect "bus ISI: code" (ppu-exc cpu) isa.ppc::+exc-isi+)
  (ppc-take-exception cpu)
  (expect "bus ISI: pc at #x400" (ppu-pc cpu) #x400)
  (expect "bus ISI: SRR0 the fetch" (sp cpu 26) #x5000)
  (expect "bus ISI: SRR1 bit 33" (logand (sp cpu 27) #x40000000) #x40000000))

(format t "failures: ~D~%" *fails*)
