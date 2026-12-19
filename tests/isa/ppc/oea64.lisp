;;;; oea64.lisp - the Cell's 64-bit operating environment (cellhv): MSR, SPRs, interrupts, SLB, translation.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Programs run in hypervisor real mode through ppu-step, with the flat memory (no bus), and each
;;;; exception is delivered by ppc-take-exception, as the machine does. The expected values are those of
;;;; [PPCISA] Book III; the section is named before each check. Each check prints "ok" or "FAIL" with
;;;; the values. The translation is called directly here; the accesses through a bus are in oea64bus.lisp.

(in-package :isa.ppc)

(defvar *fails* 0)

(defun expect (name got want)
  (if (= got want)
      (format t "ok ~A~%" name)
      (progn (setq *fails* (+ *fails* 1))
             (format t "FAIL ~A: got ~X want ~X~%" name got want))))

;; SF and HV: hypervisor state, translation off (4.2.6.1 with HRMOR = 0)
(defparameter *hv-msr* (logior (ash 1 63) (ash 1 60)))

;; the handler that returns to SRR0 (sc, the hypervisor call), and the one that skips the
;; faulting instruction (a program or a privileged one): both count their entries in r22
(defparameter *ret64* '((mfspr 20 26) (mfspr 21 27) (addi 22 22 1) (rfid)))
(defparameter *skip64* '((mfspr 20 26) (mfspr 21 27) (addi 22 22 1) (addi 23 20 4) (mtspr 26 23) (rfid)))

;; assemble PROGRAM at *org*, the vectors HANDLERS ((offset program) ...), INIT preparing the cpu,
;; step to the program's end, delivering each exception as the machine does; returns the cpu
(defun run-hv (program handlers &optional init (max 400))
  (let ((cpu (make-ppu)) (end (ppu-load-program program *org*)) (n 0))
    (dolist (h handlers) (ppu-load-program (second h) (first h)))
    (setf (ppu-pc cpu) *org* (ppu-msr cpu) *hv-msr*)
    (when init (funcall init cpu))
    (loop
      (when (or (= (ppu-pc cpu) end) (>= n max)) (return))
      (ppu-step cpu)
      (unless (= (ppu-exc cpu) 0) (ppc-take-exception cpu))
      (setq n (+ n 1)))
    cpu))

(defun gr (cpu n) (aref (ppu-gpr cpu) n))
(defun sp (cpu n) (aref (ppu-spr cpu) n))

;; mfspr of PIR (1023) in hypervisor state: the value the machine set (3.3.13, Figure 18)
(let ((cpu (run-hv '((mfspr 4 1023)) nil (lambda (c) (setf (aref (ppu-spr c) 1023) 5)))))
  (expect "PIR read in hypervisor state" (gr cpu 4) 5))

;; sc with LEV = 0 (5.5.13): SRR0 is the next instruction, SRR1 the MSR, the handler at #xC00 real
;; (HRMOR 0), rfid back; LPES1 = 0 so the interrupt sets HV: MSR is unchanged by the round trip
(let ((cpu (run-hv '((li 3 7) (sc 0) (li 4 8)) (list (list #xC00 *ret64*)))))
  (expect "sc: SRR0 the next instruction" (sp cpu 26) (+ *org* 8))
  (expect "sc: SRR1 the MSR at the call" (gr cpu 21) *hv-msr*)
  (expect "sc: r4 after the return" (gr cpu 4) 8)
  (expect "sc: MSR after rfid" (ppu-msr cpu) *hv-msr*))

;; sc with LEV = 1: the hypervisor call, also at #xC00 (5.5.13)
(let ((cpu (run-hv '((sc 1) (li 4 9)) (list (list #xC00 *ret64*)))))
  (expect "hcall: taken once" (gr cpu 22) 1)
  (expect "hcall: r4 after the return" (gr cpu 4) 9))

;; a privileged SPR read in problem state (3.3.13: SPRG0 is 272, bit 4 set): program interrupt,
;; cause bit 45 (#x40000), SRR0 the instruction (5.5.9)
(let ((cpu (run-hv '((mfspr 5 272) (li 6 9)) (list (list #x700 *skip64*))
                   (lambda (c) (setf (ppu-msr c) (logior (ash 1 63) (ash 1 14)))))))
  (expect "privileged mfspr: taken once" (gr cpu 22) 1)
  (expect "privileged mfspr: cause bit" (logand (gr cpu 21) #x40000) #x40000)
  (expect "privileged mfspr: r6 after the skip" (gr cpu 6) 9))

;; mtmsrd L = 0 with RS = 0: SF cleared (RS0 | RS1), HV kept (not in the copied bits, 3.3.2)
(let ((cpu (run-hv '((mtmsrd 3 0) (mfmsr 4)) nil (lambda (c) (setf (aref (ppu-gpr c) 3) 0)))))
  (expect "mtmsrd L=0: SF from RS, HV kept" (gr cpu 4) (ash 1 60)))

;; mtmsrd L = 1 copies only EE and RI (3.3.2): RS = EE | RI
(let ((cpu (run-hv '((mtmsrd 3 1) (mfmsr 4)) nil
                   (lambda (c) (setf (aref (ppu-gpr c) 3) (logior #x8000 2))))))
  (expect "mtmsrd L=1: EE and RI" (gr cpu 4) (logior *hv-msr* #x8002)))

;; the decrementer (6.3): DEC written 0 is negative after a tick, the interrupt #x900 when MSR[EE]
;; is set (5.5.11); a return of 0 when EE is clear
(let* ((cpu (run-hv '((li 3 0) (mtspr 22 3)) nil (lambda (c) (setf (ppu-msr c) (logior *hv-msr* #x8000))))))
  (expect "DEC pending after a write of 0" (ppc64-dec-pending cpu) 1)
  (expect "DEC interrupt delivered with EE" (ppc-interrupt cpu #x900) 1)
  (expect "DEC interrupt: pc at the vector" (ppu-pc cpu) #x900)
  (expect "DEC interrupt: SRR0 the next instruction" (sp cpu 26) (+ *org* 8)))
(let* ((cpu (run-hv '((li 3 0) (mtspr 22 3)) nil (lambda (c) (setf (ppu-msr c) *hv-msr*)))))
  (expect "DEC interrupt masked with EE clear" (ppc-interrupt cpu #x900) 0))

;; the hypervisor decrementer (6.4, 5.5.12): HDICE (LPCR bit 0), and EE or not hypervisor
;; or problem state; the interrupt saves HSRR0 and HSRR1 (not SRR0)
(let* ((cpu (run-hv '((li 3 1) (mtspr 318 3) (li 4 0) (mtspr 310 4)) nil
                    (lambda (c) (setf (ppu-msr c) (logior *hv-msr* #x8000))))))
  (expect "HDEC pending" (ppc64-hdec-pending cpu) 1)
  (expect "HDEC interrupt" (ppc-interrupt cpu #x980) 1)
  (expect "HDEC: pc at #x980" (ppu-pc cpu) #x980)
  (expect "HDEC: HSRR0 the next instruction" (sp cpu 314) (+ *org* 16))
  (expect "HDEC: SRR0 untouched" (sp cpu 26) 0))

;; SLB (4.11.3.1, Figures 32 to 34): slbmte writes the entry, slbmfee and slbmfev read it back
(let ((cpu (run-hv '((lis 3 5) (ori 3 3 #x5100) (lis 4 #x1800) (ori 4 4 3)
                     (slbmte 3 4) (slbmfee 5 4) (slbmfev 6 4))
                   nil)))
  (expect "slbmfee: ESID word with V" (gr cpu 5) #x18000000)
  (expect "slbmfev: VSID word" (gr cpu 6) #x55100)
  (expect "slbmte: entry 3's ESID" (aref (ppu-slb-e cpu) 3) #x18000000)
  (expect "slbmte: entry 3's VSID" (aref (ppu-slb-v cpu) 3) #x55100))

;; slbia ([PEM64] slbia): every entry but entry 0 loses V (bit 27 of the ESID word, LSB-0); entry 0 is kept.
;; Entry 0 is ESID #x2 with V (RB #x28000000), entry 3 ESID #x1 with V (RB #x18000003)
(let ((cpu (run-hv '((lis 3 5) (ori 3 3 #x5100) (lis 4 #x2800) (slbmte 3 4)
                     (lis 4 #x1800) (ori 4 4 3) (slbmte 3 4) (slbia))
                   nil)))
  (expect "slbia: entry 0 kept" (aref (ppu-slb-e cpu) 0) #x28000000)
  (expect "slbia: entry 3's V cleared" (aref (ppu-slb-e cpu) 3) #x10000000))

;;; translation (4.4, 4.5, 4.10), called directly: a page table at #x100000 (SDR1 HTABORG, HTABSIZE 0:
;;; 256 KB of 2048 PTEGs), segment 0 (VSID #x42, 4 KB pages), segment 1 (VSID #x55, large pages)

(defun htab-setup (cpu)
  (setf (aref (ppu-spr cpu) 25) #x100000
        (aref (ppu-slb-e cpu) 0) #x08000000
        (aref (ppu-slb-v cpu) 0) (ash #x42 12)
        (aref (ppu-slb-e cpu) 1) #x18000000
        (aref (ppu-slb-v cpu) 1) (logior (ash #x55 12) #x100))
  ;; page #x12 of segment 0: the PTEG #x102800 (hash #x42 ^ #x12 = #x50), AVPN #x840, RPN #x3000, PP 0
  (ppc64-phys-write64 #x102800 #x42001)
  (ppc64-phys-write64 #x102808 #x3000)
  ;; page #x13: PTEG #x102880 (hash #x51), PP 3 (read only)
  (ppc64-phys-write64 #x102880 #x42001)
  (ppc64-phys-write64 #x102888 #x4003)
  ;; large page of segment 1 at #x01000000: PTEG #x102A00 (hash #x55 ^ 1 = #x54), L = 1, AVPN #xAA2
  (ppc64-phys-write64 #x102A00 #x55105)
  (ppc64-phys-write64 #x102A08 #x01000000)
  nil)

(defun virt-cpu ()
  (let ((cpu (make-ppu)))
    (htab-setup cpu)
    (setf (ppu-msr cpu) (logior (ash 1 63) (ash 1 4)))
    cpu))

;; 4 KB page: EA #x12345 -> RPN #x3000 | #x345
(let* ((cpu (virt-cpu)) (ra (ppc64-translate cpu #x12345 +acc-load+)))
  (expect "4K page load" ra #x3345)
  (expect "4K page: R bit set by the load" (logand (ppc64-phys-read64 #x102808) #x100) #x100)
  (expect "4K page: C bit clear after a load" (logand (ppc64-phys-read64 #x102808) #x80) 0))

;; a store sets C (4.9)
(let* ((cpu (virt-cpu)) (ra (ppc64-translate cpu #x12345 +acc-store+)))
  (expect "4K page store" ra #x3345)
  (expect "4K page: C bit set by the store" (logand (ppc64-phys-read64 #x102808) #x80) #x80))

;; large page (L = 1, 16 MB, HID6 not modelled): EA #x11234567 -> #x01000000 | #x234567
(let* ((cpu (virt-cpu)) (ra (ppc64-translate cpu #x11234567 +acc-load+)))
  (expect "large page load" ra #x01234567))

;; no PTE for page #x5 (not found): a data storage fault, DAR and DSISR 1 (4.5.3, 5.5.3)
(let* ((cpu (virt-cpu)) (ra (ppc64-translate cpu #x5000 +acc-load+)))
  (expect "DSI not found: no real address" ra +ppc64-fault+)
  (expect "DSI not found: code" (ppu-exc cpu) +exc-dsi+)
  (expect "DSI not found: DAR" (sp cpu 19) #x5000)
  (expect "DSI not found: DSISR bit 1" (sp cpu 18) #x40000000))

;; a store to a read-only page (PP 3, Figure 30): DSISR bits 4 and 6
(let* ((cpu (virt-cpu)) (ra (ppc64-translate cpu #x13000 +acc-store+)))
  (expect "DSI protection: no real address" ra +ppc64-fault+)
  (expect "DSI protection: DSISR bits 4 and 6" (sp cpu 18) (logior #x08000000 #x02000000)))

;; an instruction fetch with no PTE: an instruction storage fault, SRR1 bit 33 (5.5.5)
(let* ((cpu (virt-cpu)) (ra (ppc64-translate cpu #x5000 +acc-fetch+)))
  (setf (ppu-msr cpu) (logior (ash 1 63) (ash 1 5)))
  (setq ra (ppc64-translate cpu #x5000 +acc-fetch+))
  (expect "ISI not found: no real address" ra +ppc64-fault+)
  (expect "ISI not found: code" (ppu-exc cpu) +exc-isi+)
  (expect "ISI not found: SRR1 bit 33" (ppu-fault-srr1 cpu) #x40000000))

;; an address in segment 2, with no SLB entry: a data segment interrupt, DAR the address (5.5.4)
(let* ((cpu (virt-cpu)) (ra (ppc64-translate cpu #x20000000 +acc-load+)))
  (expect "segment fault: code" (ppu-exc cpu) +exc-dseg+)
  (expect "segment fault: DAR" (sp cpu 19) #x20000000))

;; the data storage interrupt delivered: pc #x300 (real, HRMOR 0), SRR0 the access's instruction
(let* ((cpu (virt-cpu)))
  (setf (ppu-pc cpu) #x10040)
  (ppc64-translate cpu #x5000 +acc-load+)
  (ppc-take-exception cpu)
  (expect "DSI delivered: pc" (ppu-pc cpu) #x300)
  (expect "DSI delivered: SRR0" (sp cpu 26) #x10040)
  (expect "DSI delivered: HV set" (ldb (byte 1 60) (ppu-msr cpu)) 1)
  (expect "DSI delivered: DR cleared" (ldb (byte 1 4) (ppu-msr cpu)) 0))

;; real mode with HV and EA0 = 0: EA OR HRMOR (4.2.6.1)
(let ((cpu (make-ppu)))
  (setf (ppu-msr cpu) *hv-msr* (aref (ppu-spr cpu) 313) #x40000000)
  (expect "HRMOR real mode" (ppc64-translate cpu #x1000 +acc-load+) #x40001000))

;; real mode with HV clear and LPES1 set needs RMLS (not described): undescribed, kept (13)
(let ((cpu (make-ppu)))
  (setf (ppu-msr cpu) (ash 1 63) (aref (ppu-spr cpu) 318) (ash 1 2))
  (expect "LPAR real mode: undescribed" (progn (ppc64-translate cpu #x1000 +acc-load+) (ppu-exc cpu)) 13))

(format t "failures: ~D~%" *fails*)
