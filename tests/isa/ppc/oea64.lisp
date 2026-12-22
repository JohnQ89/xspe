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

;; mtmsr (Book III 8.3): L = 0 with RS = 0x4000 (PR only): bits 0:31 kept (SF, HV), PR set, and EE, IR, DR
;; set with it (RS49 ORed in); L = 1 copies EE and RI only, the high word kept
(let ((cpu (run-hv '((mtmsr 3 0)) nil (lambda (c) (setf (aref (ppu-gpr c) 3) #x4000)))))
  (expect "mtmsr L=0: SF and HV kept, PR with EE, IR, DR" (ppu-msr cpu) (logior *hv-msr* #xC030)))
(let ((cpu (run-hv '((mtmsr 3 1) (mfmsr 4)) nil
                   (lambda (c) (setf (aref (ppu-gpr c) 3) (logior (ash 1 63) #x8002))))))
  (expect "mtmsr L=1: EE and RI" (gr cpu 4) (logior *hv-msr* #x8002)))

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

;; a time base write (TBL, TBU: 6.2.1) moves neither decrementer: DEC and HDEC written 0x10000000
;; after the time base is set to 0x80000000 read back that value less the ticks since (under 2^20)
(let* ((cpu (run-hv '((li 3 0) (mtspr 285 3) (lis 3 #x8000) (mtspr 284 3) (lis 4 #x1000) (mtspr 22 4) (mtspr 310 4)
                      (mfspr 5 22) (mfspr 6 310))
                    nil)))
  (expect "DEC after a time base write: within 2^20 below the value written"
          (if (<= (- #x10000000 #x100000) (logand (gr cpu 5) #xFFFFFFFF) #x10000000) 1 0) 1)
  (expect "HDEC after a time base write: within 2^20 below the value written"
          (if (<= (- #x10000000 #x100000) (logand (gr cpu 6) #xFFFFFFFF) #x10000000) 1 0) 1))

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

;; offset real mode (4.2.6.2): HV clear, LPES1 set. LPCR[RMLS] 1011 is a 1 MB limit ([CBEHB] Table 11-1),
;; RMOR 0x4000_0000: below the limit EA OR RMOR, at the limit a storage exception (SRR1 or DSISR bit 36)
(defun rmo-cpu (rmls)
  (let ((cpu (make-ppu)))
    (setf (ppu-msr cpu) (ash 1 63)
          (aref (ppu-spr cpu) 318) (logior (ash rmls 26) (ash 1 2))
          (aref (ppu-spr cpu) 312) #x40000000)
    cpu))
(expect "RMO: a load below the limit" (ppc64-translate (rmo-cpu 11) #x1000 +acc-load+) #x40001000)
(expect "RMO: a fetch at the limit's last word" (ppc64-translate (rmo-cpu 11) #xFFFFC +acc-fetch+) #x400FFFFC)
(let ((cpu (rmo-cpu 11)))
  (expect "RMO: a load at the 1 MB limit faults" (ppc64-translate cpu #x100000 +acc-load+) +ppc64-fault+)
  (expect "RMO: a load at the limit: DSI" (ppu-exc cpu) +exc-dsi+)
  (expect "RMO: a load at the limit: DSISR bit 36" (sp cpu 18) #x08000000))
(let ((cpu (rmo-cpu 11)))
  (ppc64-translate cpu #x100000 +acc-fetch+)
  (expect "RMO: a fetch at the limit: ISI" (ppu-exc cpu) +exc-isi+)
  (expect "RMO: a fetch at the limit: SRR1 bit 36" (ppu-fault-srr1 cpu) #x08000000))
(expect "RMO: RMLS 0000 is 256 GB" (ppc64-translate (rmo-cpu 0) #x100000000 +acc-load+) #x140000000)
(let ((cpu (rmo-cpu 12)))
  (expect "RMO: a reserved RMLS (1100) is 1 MB" (ppc64-translate cpu #x100000 +acc-load+) +ppc64-fault+))

;; HID0[extr_hsrr] set, LPES0 clear ([CBEHB] 9.5.7, Table 9-27): an external interrupt goes to the hypervisor
;; with HSRR0, HSRR1 (bit 33 set), RI kept; and it is taken from a partition even with EE clear
(let ((cpu (make-ppu)))
  (setf (aref (ppu-spr cpu) 1008) (ash 1 38)
        (ppu-msr cpu) (logior *hv-msr* (ash 1 15) 2) (ppu-pc cpu) #x3000)
  (expect "extr_hsrr external interrupt: taken" (ppc-interrupt cpu #x500) 1)
  (expect "extr_hsrr: HSRR0" (sp cpu 314) #x3000)
  (expect "extr_hsrr: HSRR1 bit 33, the old EE and RI" (logand (sp cpu 315) #x4000A002) #x40008002)
  (expect "extr_hsrr: SRR0 untouched" (sp cpu 26) 0)
  (expect "extr_hsrr: RI kept, EE cleared" (logand (ppu-msr cpu) #x8002) 2))
(let ((cpu (make-ppu)))
  (setf (aref (ppu-spr cpu) 1008) (ash 1 38) (ppu-msr cpu) (ash 1 63))
  (expect "extr_hsrr: taken from a partition with EE clear" (ppc-interrupt cpu #x500) 1)
  (expect "extr_hsrr: HV set" (ldb (byte 1 60) (ppu-msr cpu)) 1))
(let ((cpu (make-ppu)))
  (setf (ppu-msr cpu) (ash 1 63))
  (expect "no extr_hsrr: not taken with EE clear" (ppc-interrupt cpu #x500) 0))

;; an external interrupt in a partition (LPES0 set: HV not altered, Figure 35) goes to 0x500 in offset
;; real mode: the PC is the vector, and its fetch is the vector OR RMOR
(let ((cpu (rmo-cpu 11)))
  (setf (aref (ppu-spr cpu) 318) (logior (aref (ppu-spr cpu) 318) (ash 1 3))
        (ppu-msr cpu) (logior (ash 1 63) (ash 1 15)) (ppu-pc cpu) #x2000)
  (expect "partition external interrupt: taken" (ppc-interrupt cpu #x500) 1)
  (expect "partition external interrupt: pc at the vector" (ppu-pc cpu) #x500)
  (expect "partition external interrupt: HV not altered" (ldb (byte 1 60) (ppu-msr cpu)) 0)
  (expect "partition external interrupt: SRR0" (sp cpu 26) #x2000)
  (expect "partition external interrupt: its fetch" (ppc64-translate cpu (ppu-pc cpu) +acc-fetch+) #x40000500))

;;; the SPR set of [CBEREG] Table 12-1 (rows by decimal number; the notes by number). Expected values are the
;;; table's and its sections' (12.1.x), not the code's.

;; an SPR the table does not list (1000, and HID5 at 1014 which the table lacks): a write is a no-op, a read 0
(let ((cpu (run-hv '((li 3 77) (mtspr 1000 3) (mfspr 4 1000) (mtspr 1014 3) (mfspr 5 1014)) nil)))
  (expect "unimplemented SPR 1000: read 0 after a write (note 6)" (gr cpu 4) 0)
  (expect "unimplemented SPR 1014 (no HID5 row): read 0 (note 6)" (gr cpu 5) 0))

;; a read-only SPR: a write to PIR (1023) is treated like an unimplemented one (note 6); PIR keeps its value
(let ((cpu (run-hv '((li 3 77) (mtspr 1023 3) (mfspr 4 1023)) nil
                   (lambda (c) (setf (aref (ppu-spr c) 1023) 5)))))
  (expect "read-only SPR: PIR write ignored (row 1023, note 6)" (gr cpu 4) 5))

;; a write-only SPR: TBL (284) reads 0 (note 6), the write does not show in a read
(let ((cpu (run-hv '((li 3 77) (mtspr 284 3) (mfspr 4 284)) nil)))
  (expect "write-only SPR: TBL reads 0 (row 284, note 6)" (gr cpu 4) 0))

;; a 32-bit SPR keeps its low 32 bits: DSISR (row 18, 32 bits)
(let ((cpu (run-hv '((mtspr 18 3) (mfspr 4 18)) nil
                   (lambda (c) (setf (aref (ppu-gpr c) 3) #x123456789)))))
  (expect "DSISR is 32 bits: the low half kept (row 18)" (gr cpu 4) #x23456789))

;; LPIDR (row 319, 12.1.5): 32 bits, of which only LPID (bits 27:31, LSB 0:4) is implemented
(let ((cpu (run-hv '((mtspr 319 3) (mfspr 4 319)) nil
                   (lambda (c) (setf (aref (ppu-gpr c) 3) #xFFFFFFFF)))))
  (expect "LPIDR: only LPID kept (12.1.5)" (gr cpu 4) #x1F))

;; LPCR (row 318, 12.1.4): the implemented bits only; the Cell has no ILE (manual 38), so it reads 0
(let ((cpu (run-hv '((mtspr 318 3) (mfspr 4 318)) nil
                   (lambda (c) (setf (aref (ppu-gpr c) 3) #xFFFFFFFFFFFFFFFF)))))
  (expect "LPCR: implemented bits only, no ILE (12.1.4)" (gr cpu 4) #x3C000C0F))

;; HRMOR (row 313, 12.1.3): the RMO field, bits 22:43 (LSB 20:41) only
(let ((cpu (run-hv '((mtspr 313 3) (mfspr 4 313)) nil
                   (lambda (c) (setf (aref (ppu-gpr c) 3) #xFFFFFFFFFFFFFFFF)))))
  (expect "HRMOR: bits 22:43 only (12.1.3)" (gr cpu 4) #x3FFFFF00000))

;; HID0 (row 1008, 12.1.15): bits 0:31 are implemented (LSB 32:63); the reserved bits 32:63 read 0
(let ((cpu (run-hv '((mtspr 1008 3) (mfspr 4 1008)) nil
                   (lambda (c) (setf (aref (ppu-gpr c) 3) #xFFFFFFFFFFFFFFFF)))))
  (expect "HID0: the high 32 bits only (12.1.15)" (gr cpu 4) #xFFFFFFFF00000000))

;; TSCR (row 921, 12.1.8): 32 bits; bits 20:31 (LSB 0:11) are not implemented
(let ((cpu (run-hv '((mtspr 921 3) (mfspr 4 921)) nil
                   (lambda (c) (setf (aref (ppu-gpr c) 3) #xFFFFFFFFFFFFFFFF)))))
  (expect "TSCR: 32 bits, bits 20:31 read 0 (12.1.8)" (gr cpu 4) #xFFFFF000))

;; CTRL (136 read, 152 write, 12.1.1): thread 0 writes TE0 = 0 and TE1 = 1 in hypervisor state: its own TE0 is
;; cleared, the opposite TE1 is enabled; CT0 is set for thread 0's read (note 7's rule)
(let ((cpu (run-hv '((mtspr 152 3) (mfspr 4 136)) nil
                   (lambda (c) (setf (aref (ppu-gpr c) 3) #x400000 (aref (ppu-spr c) 152) #xC00000)))))
  (expect "CTRL: own TE0 cleared, TE1 enabled, CT0 read (12.1.1)" (gr cpu 4) #x80400000))

;; CTRL's TE bits in privileged, non-hypervisor state are ignored (note 7); the rest is written
(let ((cpu (run-hv '((mtspr 152 3) (mfspr 4 136)) nil
                   (lambda (c) (setf (ppu-msr c) 0 (aref (ppu-gpr c) 3) #x400000 (aref (ppu-spr c) 152) #xC00000)))))
  (expect "CTRL: TE ignored outside hypervisor state (note 7)" (gr cpu 4) #x80C00000))

;; CT1: thread 1 reads CTRL (PIR 1), CT1 set (12.1.1)
(let ((cpu (run-hv '((mfspr 4 136)) nil (lambda (c) (setf (aref (ppu-spr c) 1023) 1)))))
  (expect "CTRL: CT1 for thread 1's read (12.1.1)" (gr cpu 4) #x40000000))

;; BP_VR (row 1022, 12.1.19): read in hypervisor state; the DD 3.1 value (model :bp-vr, unverified for the PS3)
(let ((cpu (run-hv '((mfspr 4 1022)) nil)))
  (expect "BP_VR: the model's value (12.1.19)" (gr cpu 4) #x201))

;; the privilege of the table's HV column: a write to SDR1 (row 25) from privileged, non-hypervisor state
;; raises :privileged (note 6), and so does a read of it (the column is read and write); a read of 947 is allowed
;; there (note 9)
(defun step-exc (program msr)
  "the exception code the first instruction of PROGRAM raises at MSR"
  (let ((cpu (make-ppu)))
    (ppu-load-program program *org*)
    (setf (ppu-pc cpu) *org* (ppu-msr cpu) msr)
    (ppu-step cpu)
    (ppu-exc cpu)))
(expect "SDR1 write from privileged non-hypervisor state: privileged (row 25, note 6)"
        (step-exc '((mtspr 25 3)) 0) +exc-privileged+)
(expect "SDR1 read from privileged non-hypervisor state: privileged (row 25, note 6)"
        (step-exc '((mfspr 4 25)) 0) +exc-privileged+)
(expect "PPE_TLB_Index read from privileged non-hypervisor state: allowed (row 947, note 9)"
        (step-exc '((mfspr 4 947)) 0) 0)

;; the two threads (the machine's copies, simulated here by the hooks below): a shared SPR written by one
;; thread is seen by the other (row 1008, "Duplicated for Multithreading" No); a per-thread SPR is not (row 272)
(defvar *other-thread* nil)
(defun ppu-shared-spr-written (cpu n v)
  (let ((o *other-thread*))
    (cond ((= n 318)
           (setf (aref (ppu-spr o) n)
                 (logior (logand (aref (ppu-spr o) n) +lpcr-thread+) (logand v +lpcr-shared+))))
          ((= n 310) (setf (aref (ppu-spr o) n) v (ppu-hdec-tb o) (ppu-hdec-tb cpu)))
          ((or (= n 284) (= n 285)) (setf (ppu-tbo o) (ppu-tbo cpu)))
          (t (setf (aref (ppu-spr o) n) v)))))
(defun ppu-other-spr (cpu n) (declare (ignore cpu)) (aref (ppu-spr *other-thread*) n))

(let* ((b (make-ppu))
       (cpu (progn (setq *other-thread* b)
                   (run-hv '((mtspr 1008 3) (mtspr 272 3)) nil
                           (lambda (c) (setf (aref (ppu-gpr c) 3) #x4700000000))))))
  (expect "shared HID0: the other thread sees the write (row 1008)" (aref (ppu-spr b) 1008) #x4700000000)
  (expect "per-thread SPRG0: the other thread keeps its own (row 272)" (aref (ppu-spr b) 272) 0)
  (expect "the writing thread keeps its SPRG0 (row 272)" (sp cpu 272) #x4700000000))

;; TSRR (row 897, 12.1.7): the other thread's TSRL, its TP bits (row 896, 12.1.6)
(let* ((b (make-ppu)))
  (setq *other-thread* b)
  (setf (aref (ppu-spr b) 896) (ash 3 51))
  (let ((cpu (run-hv '((mfspr 4 897)) nil)))
    (expect "TSRR: the other thread's TP bits (row 897)" (gr cpu 4) (ash 3 51))))

;; 64 KiB large page translation (SLB_VSID_LP: L=1, LP=1 -> p=16, [PPCISA] Book III 4.11.3.1, [LINUX37] mmu-hash64.h)
(let ((cpu (make-ppu)))
  (setf (ppu-msr cpu) (logior *hv-msr* #x30)
        (aref (ppu-spr cpu) +spr-sdr1+) #x40000)
  (dotimes (i 16) (mem-write 64 (+ #x40000 (* i 8)) 0))
  ;; SLB 0: ESID=0, V=1; VSID=1, L=1 (bit 8), LP=1 (bit 4) -> #x1110
  (setf (aref (ppu-slb-e cpu) 0) (ash 1 27)
        (aref (ppu-slb-v cpu) 0) #x1110)
  ;; EA=#x00012345 -> page_idx=1, hash=(1 xor 1)=0 -> PTEG 0; AVPN=(1<<5)=#x20; RPN=#x50000 | LP(bit 12)=#x1000 | PP=2
  (mem-write 64 #x40000 (logior (ash #x20 7) 5))
  (mem-write 64 #x40008 (logior #x51000 2))
  (expect "64 KiB large page (L=1, LP=1): translated PA"
          (ppc64-translate cpu #x00012345 +acc-load+) #x00052345))

;; 32-bit mode (MSR[SF]=0, [PPCISA] Book I 1.6.1): CR0 tests low 32 bits, XER[CA] tests 32-bit carry,
;; bdnz tests low 32 bits of CTR, and real-mode EA is truncated to 32 bits
(let ((cpu (run-hv '((add. 4 3 5) (addc 6 7 8) (bdnz -4)) nil
                   (lambda (c)
                     (setf (ppu-msr c) (ash 1 60) ; HV=1, SF=0
                           (aref (ppu-gpr c) 3) #x100000000
                           (aref (ppu-gpr c) 5) 0
                           (aref (ppu-gpr c) 7) #xFFFFFFFF
                           (aref (ppu-gpr c) 8) 1
                           (ppu-ctr c) #x100000001)))))
  (expect "MSR[SF]=0: add. sets CR0[EQ] from low 32 bits" (ldb (byte 4 28) (ppu-cr cpu)) 2)
  (expect "MSR[SF]=0: addc sets XER[CA] on 32-bit carry" (ldb (byte 1 29) (ppu-xer cpu)) 1)
  (expect "MSR[SF]=0: bdnz does not branch when low 32 bits of CTR become 0" (ppu-ctr cpu) #x100000000)
  (expect "MSR[SF]=0: real-mode EA truncated to 32 bits"
          (ppc64-translate cpu #xDEADBEEF00001234 +acc-load+) #x00001234))

;; VMX unavailable ([PPCISA] Book III 5.5.14): vxor (0x100004C4) traps to #xF20 with MSR[VEC]=0, runs with MSR[VEC]=1
(let ((cpu (make-ppu)))
  (mem-write 32 *org* #x100004C4)
  (setf (ppu-pc cpu) *org* (ppu-msr cpu) *hv-msr*)
  (ppu-step cpu)
  (expect "VMX with MSR[VEC]=0: raises +exc-vmx-unavailable+" (ppu-exc cpu) +exc-vmx-unavailable+)
  (ppc-take-exception cpu)
  (expect "VMX unavailable vector is #xF20" (ppu-pc cpu) #xF20)
  (setf (ppu-pc cpu) *org* (ppu-msr cpu) (logior *hv-msr* (ash 1 +msr-vec+)) (ppu-exc cpu) 0)
  (ppu-step cpu)
  (expect "VMX with MSR[VEC]=1: executes without fault" (ppu-exc cpu) 0))

;; Targeted SLB/TLB invalidation: slbia preserves SLB entry 0 and its TLB entries ([PPCISA] Book III)
(let ((cpu (make-ppu)))
  (setf (aref (ppu-slb-e cpu) 0) (logior #xC000000000000000 (ash 1 27))
        (aref (ppu-slb-e cpu) 1) (logior #x10000000 (ash 1 27))
        (aref (ppu-tlb-ea cpu) 1) (logior #xC000000000001000 1)
        (aref (ppu-tlb-ea cpu) 2) (logior #x0000000010002000 1))
  (slb64-invalidate-all cpu)
  (expect "slbia preserves TLB entry matching SLB entry 0 ESID" (aref (ppu-tlb-ea cpu) 1) (logior #xC000000000001000 1))
  (expect "slbia flushes TLB entry outside SLB entry 0 ESID" (aref (ppu-tlb-ea cpu) 2) 0)
  ;; slbie flushes only entries matching its ESID
  (setf (aref (ppu-tlb-ea cpu) 2) (logior #x0000000020002000 1))
  (slb64-invalidate cpu #x0000000020000000)
  (expect "slbie preserves unrelated TLB entry" (aref (ppu-tlb-ea cpu) 1) (logior #xC000000000001000 1))
  (expect "slbie flushes matching ESID TLB entry" (aref (ppu-tlb-ea cpu) 2) 0))

(format t "failures: ~D~%" *fails*)
