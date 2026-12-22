;;;; oea64.lisp - the Cell's 64-bit operating environment: MSR, SPRs, LPAR, interrupts, SLB instructions.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded for a model with the feature :oea64 (cellhv, files.cmake), after util.lisp and
;;;; before the instructions. It is the 64-bit server operating environment of [PPCISA] Book III
;;;; (PowerISA 2.02; sections cited below), for a machine whose lle build runs the console's own
;;;; hypervisor and kernel: no HLE answers sc, every exception is delivered to its vector. The
;;;; translation (storage, SLB, page table) is slb.lisp.
;;;;
;;;; Bit numbers. The manual numbers the MSR, LPCR, SRR1 and the PTE MSB-0; core is LSB-0, so a
;;;; manual bit n of a 64-bit register is LSB-0 bit 63-n (the constants below are LSB-0). The
;;;; DSISR is 32 bits: manual bit n is LSB-0 bit 31-n.
;;;;
;;;; State (state.lisp, OEA64-SLOTS): msr, the 64-bit MSR (2.2.3, Figure 8); spr, the SPRs by
;;;; number (64 bits each; a 32-bit SPR is kept zero-extended); slb-e and slb-v, the 64 SLB
;;;; entries' ESID words and VSID words (slb.lisp); tbo, dec-tb and hdec-tb, the time base's
;;;; offset and the start points of DEC and HDEC (6.2 to 6.4); fault-srr1, the SRR1 cause bits
;;;; of the last fetch fault (set by the translation, read by the interrupt).
;;;;
;;;; Privilege. PR = 1 is problem state. HV = 1 with PR = 0 is hypervisor state. An instruction
;;;; privileged in problem state raises :privileged (a program interrupt, 5.5.9). An SPR whose
;;;; number has bit 4 set (the manual's spr0 = 1, 3.3.13) is privileged in problem state. The
;;;; hypervisor resources (1.7.5) are read and written only in hypervisor state; in privileged,
;;;; non-hypervisor state they raise :privileged, which the manual allows ("either ... or
;;;; boundedly undefined"): a choice made here, the same for tlbie and hrfid.
;;;;
;;;; SPRs. The Cell's PPE SPR set is [CBEREG] Table 12-1 (cited by row number below, the notes by
;;;; number): 61 numbers (spr64-known-p). A number the table lacks is unimplemented: a move to it is a
;;;; no-op and a move from it reads 0 (note 6). Each listed SPR has a width (a 32-bit SPR keeps its low
;;;; half), a read-only or write-only class (note 6: a write to a read-only SPR is a no-op, a read of a
;;;; write-only one is 0) and a privilege: the number's bit 4 (3.3.13) makes it privileged in problem
;;;; state, and the table's Hypervisor column makes it a hypervisor resource (spr64-hyp-p). Table 12-1 note 9
;;;; allows reading PPE_TLB_Index (947) in privileged, non-hypervisor state.
;;;;
;;;; Threads. The table's "Duplicated for Multithreading" column: a register marked No is one register for
;;;; both threads (spr64-shared-p). The description stores its new value in the running thread's SPR array,
;;;; then calls (ppu-shared-spr-written cpu n v), which the machine defines again to make the other thread's
;;;; copy alike (a shared LPCR copies only its shared bits, and a TB write copies the time base's offset).
;;;; (ppu-other-spr cpu n) gives the other thread's SPR n (TSRR reads the other thread's TSRL); the machine
;;;; defines it too. CTRL (152) is shared the same way through ppu-ctrl-written. A thread is told apart by
;;;; PIR's low bit (1023, 12.1.20). Both hooks do nothing here, so a model without the machine is unchanged.
;;;;
;;;; Exceptions. An instruction leaves its kind's code in ppu-exc (defexceptions below), with pc
;;;; on itself. The machine calls (ppc-take-exception cpu), which delivers it, or
;;;; (ppc-interrupt cpu offset) for an asynchronous one: #x500 external, #x900 decrementer, #x980
;;;; hypervisor decrementer. A delivery saves SRR0 (HSRR0 for the hypervisor decrementer) and
;;;; SRR1, sets the MSR by Figure 35 (5.5), and fetches the vector in real addressing mode
;;;; (4.2.6). With MSR[HV] = 0 that is offset real mode, whose real mode limits (RMLS) the model
;;;; gives (:rmls-shifts, [CBEHB] Table 11-1). The code :undescribed (13) stays for a case the
;;;; local manual does not give: it is kept, so the machine stops.

(in-package :isa.ppc)

;;; the exception codes this operating environment raises (util.lisp has 1 to 3)
(defconstant +exc-privileged+ 3)         ; :privileged, a program interrupt (5.5.9)
(defconstant +exc-syscall+ 4)            ; :syscall, sc with LEV = 0 (5.5.13)
(defconstant +exc-fp-unavailable+ 5)     ; :cop-unusable, an FP instruction with MSR[FP] clear (5.5.10)
(defconstant +exc-float+ 6)              ; :float, an enabled FP exception (not raised yet)
(defconstant +exc-alignment+ 7)          ; :alignment (5.5.8)
(defconstant +exc-dsi+ 8)                ; :page-fault of a load or a store (Data Storage, 5.5.3)
(defconstant +exc-isi+ 9)                ; :page-fault of a fetch (Instruction Storage, 5.5.5)
(defconstant +exc-hcall+ 10)             ; :hcall, sc with LEV = 1 (5.5.13)
(defconstant +exc-dseg+ 11)              ; :segment of a load or a store (Data Segment, 5.5.4)
(defconstant +exc-iseg+ 12)              ; :segment of a fetch (Instruction Segment, 5.5.6)
(defconstant +exc-undescribed+ 13)       ; :undescribed, a case the local manual does not give
(defconstant +exc-vmx-unavailable+ 14)   ; :vmx-unusable, a VMX instruction with MSR[VEC] clear (#xF20)
(defexceptions ppu :place (ppu-exc cpu)
  :kinds ((:trap 1) (:illegal 2) (:privileged 3) (:syscall 4) (:cop-unusable 5) (:float 6) (:alignment 7)
          (:page-fault (:load 8) (:store 8) (:fetch 9)) (:hcall 10)
          (:segment (:load 11) (:store 11) (:fetch 12)) (:undescribed 13) (:vmx-unusable 14)))

;;; MSR bits, LSB-0 (Figure 8: manual bit 0 SF, 3 HV, 38 VEC, 48 EE, 49 PR, 50 FP, 51 ME, 52 FE0, 53 SE,
;;; 54 BE, 55 FE1, 58 IR, 59 DR, 61 PMM, 62 RI, 63 LE)
(defconstant +msr-sf+ 63)
(defconstant +msr-hv+ 60)
(defconstant +msr-vec+ 25)
(defconstant +msr-ee+ 15)
(defconstant +msr-pr+ 14)
(defconstant +msr-fp+ 13)
(defconstant +msr-me+ 12)
(defconstant +msr-fe0+ 11)
(defconstant +msr-se+ 10)
(defconstant +msr-be+ 9)
(defconstant +msr-fe1+ 8)
(defconstant +msr-ir+ 5)
(defconstant +msr-dr+ 4)
(defconstant +msr-pmm+ 2)
(defconstant +msr-ri+ 1)
(defconstant +msr-le+ 0)

;;; LPCR, LSB-0 (1.7.1, Figure 2; the Cell's view, [CBEREG] 12.1.4): HDICE manual 63, RMI 62, LPES1 61,
;;; LPES0 60, TL 53, MER 52, RMLS 34:37. The Cell does not implement ILE (manual 38): it reads 0, as
;;; +lpcr-impl+ masks it (ppc64-deliver's LE is therefore 0)
(defconstant +lpcr-hdice+ 0)
(defconstant +lpcr-rmi+ 1)
(defconstant +lpcr-lpes1+ 2)
(defconstant +lpcr-lpes0+ 3)
(defconstant +lpcr-ile+ 25)
(defconstant +lpcr-rmls+ 26)                   ; RMLS 34:37, its low bit
;; HID0[extr_hsrr], manual bit 25 ([CBEREG] 12.1.15): external interrupts to the hypervisor use HSRR0 and HSRR1
(defconstant +hid0-extr-hsrr+ 38)
;; HSRR1[33] of such an interrupt ([CBEHB] Table 9-27: a deviation from the architecture)
(defconstant +hsrr1-external+ #x40000000)

;;; the MSR bits instructions copy (LSB-0), from the manual's bit lists. mtmsrd with L = 0 copies
;;; manual bits 1:2 4:47 49:50 52:57 60:63 (SF, EE, IR and DR are then set from RS as its text
;;; says; HV and ME are not copied); with L = 1 it copies 48 and 62. rfid copies SRR1's manual
;;; bits 1:2 4:32 37:41 49:50 52:57 60:63, hrfid SRR1's 1:32 37:41 49:57 60:63.
(defconstant +mtmsrd-l0-mask+ #x6FFFFFFFFFFF6FCF)
(defconstant +mtmsrd-l1-mask+ #x8002)
(defconstant +rfid-mask+ #x6FFFFFFF87C06FCF)
(defconstant +hrfid-mask+ #x7FFFFFFF87C07FCF)
;; an interrupt clears (Figure 35) VEC IR DR FE0 FE1 EE RI BE FP PMM PR SE and sets SF; the hypervisor
;; decrementer clears IR DR FE0 FE1 EE only
(defconstant +msr-intr-clear+ #x0200EF36)
(defconstant +msr-hdec-clear+ #x8930)
;; SRR1 on an interrupt: manual bits 33:36 and 42:47 are set to 0, the others come from the MSR
(defconstant +srr1-intr-clear+ #x783F0000)
;; the SRR1 cause bits: ISI manual 33 (not found), 35 (no-execute or guarded), 36 (not permitted by
;; the protection); program 43 (FP enabled), 44 (illegal), 45 (privileged), 46 (trap) (5.5.5, 5.5.9)
(defconstant +srr1-isi-notfound+ #x40000000)
(defconstant +srr1-isi-guarded+ #x10000000)
(defconstant +srr1-isi-protect+ #x08000000)
(defconstant +srr1-prog-fp+ #x00100000)
(defconstant +srr1-prog-illegal+ #x00080000)
(defconstant +srr1-prog-privileged+ #x00040000)
(defconstant +srr1-prog-trap+ #x00020000)
;; DSISR (32 bits): manual 1 (not found), 4 (protection), 6 (store) (5.5.3)
(defconstant +dsisr-notfound+ #x40000000)
(defconstant +dsisr-protect+ #x08000000)
(defconstant +dsisr-store+ #x02000000)

;;; the SPR numbers of [CBEREG] Table 12-1 (the decimal column; the numbers mfspr takes)
(defconstant +spr-dsisr+ 18)             ; row 18, 32 bits, priv
(defconstant +spr-dar+ 19)               ; row 19, priv
(defconstant +spr-dec+ 22)               ; row 22, 32 bits, priv (per thread)
(defconstant +spr-sdr1+ 25)              ; row 25, HV, shared
(defconstant +spr-srr0+ 26)              ; row 26, priv
(defconstant +spr-srr1+ 27)              ; row 27, priv
(defconstant +spr-accr+ 29)              ; row 29, priv
(defconstant +spr-ctrl-r+ 136)           ; row 136, CTRL read (CTRLF, [LINUXPPC]); not privileged
(defconstant +spr-ctrl-w+ 152)           ; row 152, CTRL write (CTRLT, [LINUXPPC]); priv, TE in HV only (note 7)
(defconstant +spr-sprg3r+ 259)           ; row 259, SPRG3 read-only alias, not privileged (Book III, SPR 259)
(defconstant +spr-tb-r+ 268)             ; row 268, TB read
(defconstant +spr-tbu-r+ 269)            ; row 269, TBU read, 32 bits
(defconstant +spr-sprg0+ 272)            ; rows 272 to 275, SPRG0 to SPRG3, priv
(defconstant +spr-sprg3+ 275)
(defconstant +spr-tbl-w+ 284)            ; row 284, TBL write, 32 bits, HV
(defconstant +spr-tbu-w+ 285)            ; row 285, TBU write, 32 bits, HV
(defconstant +spr-pvr+ 287)              ; row 287, PVR read, priv, 32 bits
(defconstant +spr-hsprg0+ 304)           ; row 304, HV, per thread
(defconstant +spr-hsprg1+ 305)           ; row 305, HV, per thread
(defconstant +spr-hdec+ 310)             ; row 310, 32 bits, HV, shared
(defconstant +spr-rmor+ 312)             ; row 312, HV, shared
(defconstant +spr-hrmor+ 313)            ; row 313, HV, shared
(defconstant +spr-hsrr0+ 314)            ; row 314, HV, per thread
(defconstant +spr-hsrr1+ 315)            ; row 315, HV, per thread
(defconstant +spr-lpcr+ 318)             ; row 318, HV, partly per thread (12.1.4)
(defconstant +spr-lpidr+ 319)            ; row 319, 32 bits, HV, shared (12.1.5)
(defconstant +spr-tsrl+ 896)             ; row 896, TSRL, not privileged, per thread (12.1.6)
(defconstant +spr-tsrr+ 897)             ; row 897, TSRR, read-only, not privileged (12.1.7)
(defconstant +spr-tscr+ 921)             ; row 921, HV, shared, 32 bits (12.1.8)
(defconstant +spr-ttr+ 922)              ; row 922, HV, shared (12.1.9)
(defconstant +spr-tlb-index+ 947)        ; row 947, PPE_TLB_Index, HV, shared; read allowed by note 9
(defconstant +spr-dabr+ 1013)            ; row 1013, HV, per thread
(defconstant +spr-dabrx+ 1015)           ; row 1015, HV, per thread
;; the Cell's implementation registers (rows 1008 to 1022; section 12.1.15 to 12.1.19)
(defconstant +spr-hid0+ 1008)            ; HID0, HV, shared (12.1.15)
(defconstant +spr-hid1+ 1009)            ; HID1, HV, shared (12.1.16)
(defconstant +spr-hid4+ 1012)            ; HID4, HV, shared (12.1.17)
(defconstant +spr-hid6+ 1017)            ; HID6, HV, shared (12.1.18)
(defconstant +spr-bp-vr+ 1022)           ; BP_VR, read-only, priv (12.1.19)
(defconstant +spr-pir+ 1023)             ; PIR, read-only, priv, per thread (12.1.20)

;;; CTRL's bits ([LINUXPPC] reg.h; [CBEREG] 12.1.1): CT, the thread that reads it (CT0 thread 0, CT1 thread 1);
;;; TE, the two threads' enables (TE0 #x800000, TE1 #x400000); RUN (manual 31). TH (16:17) is not modelled.
;;; A thread is told apart by PIR's low bit *(unverified: LV1 reads both)*
(defconstant +ctrl-ct0+ #x80000000)
(defconstant +ctrl-ct1+ #x40000000)
(defconstant +ctrl-te0+ #x00800000)
(defconstant +ctrl-te1+ #x00400000)
(defconstant +ctrl-run+ #x00000001)
(defconstant +ctrl-kept+ #x00C00001)     ; TE and RUN: what a write sets

;; CTRL was written: the thread enables TE (the machine starts or stops the other thread, and keeps
;; both threads' copies of TE alike). The machine defines it again: no direct calls
(declaim (notinline ppu-ctrl-written))
(defun ppu-ctrl-written (cpu v)
  "CTRL was written with V (its TE and RUNLATCH bits)"
  (declare (type ppu cpu) (type (unsigned-byte 32) v) (ignore cpu v))
  nil)
;;; the bits of each SPR the table implements (LSB-0; a bit it does not implement reads 0, and a write to it
;;; is dropped). A 32-bit SPR keeps its low half. The sources are the sections of [CBEREG] 12.1 named here
(defconstant +lpcr-impl+ #x3C000C0F)           ; RMLS 34:37, MER 52, TL 53, LPES 60:61, RMI 62, HDICE 63 (12.1.4)
(defconstant +lpcr-shared+ #x3C00040C)         ; the bits both threads share: RMLS, TL, LPES (12.1.4)
(defconstant +lpcr-thread+ #x00000803)         ; the bits each thread has its own: MER, RMI, HDICE (12.1.4)
(defconstant +rmor-impl+ #x3FFFFF00000)        ; RMO 22:43 of RMOR (12.1.2) and of HRMOR (12.1.3)
(defconstant +tscr-impl+ #xFFFFF000)           ; TSCR 0:19 of its 32 bits (12.1.8)
(defconstant +ttr-impl+ #xFFFFF)               ; TTIM 44:63 (12.1.9)
(defconstant +tsrl-tp+ #x18000000000000)       ; TSRL's TP 11:12 (12.1.6); FWDP (44:63) is the timer, not modelled
(defconstant +lpidr-impl+ #x1F)                ; LPID 27:31 (12.1.5)
(defconstant +hid0-impl+ #xFFFFFFFF00000000)   ; HID0 0:31 (12.1.15); the reserved 32:63 read 0
(defconstant +hid4-impl+ #xFFFFFFFF00000000)   ; HID4 0:31 (12.1.17)
;; HID6 0:19 (tb_enable at 15, the large page bits LB at 16:19 (LSB 44:47), which slb.lisp does not read yet)
;; and RMSC 26:29 (12.1.18)
(defconstant +hid6-impl+ #xFFFFF03C00000000)

;; the other thread's SPR N (TSRR reads the other thread's TSRL, row 897). The machine defines it again
(declaim (notinline ppu-other-spr))
(defun ppu-other-spr (cpu n)
  "the other thread's SPR N (the machine's second ppu struct); 0 when there is none"
  (declare (type ppu cpu) (type (unsigned-byte 10) n) (ignore cpu n))
  0)

;; a shared SPR N (Table 12-1, "Duplicated for Multithreading" No) was written with V (the value the
;; description stored in CPU, the masked value; for a TB write the offset ppu-tbo is the new state). The
;; machine defines it again to make the other thread's copy alike. No direct calls
(declaim (notinline ppu-shared-spr-written))
(defun ppu-shared-spr-written (cpu n v)
  "a shared SPR N was written with V in CPU; the other thread's copy is made alike by the machine"
  (declare (type ppu cpu) (type (unsigned-byte 10) n) (type (unsigned-byte 64) v) (ignore cpu n v))
  nil)

;; a tlbie or a tlbiel was executed: the TLB is both threads', so the machine defines it again to clear the other
;; thread's copy too. No direct calls
(declaim (notinline ppu-tlb-invalidated))
(defun ppu-tlb-invalidated (cpu)
  "the TLB's entries are invalid; the machine clears each thread's copy"
  (declare (type ppu cpu))
  (ppc64-tlb-flush cpu)
  nil)

(defmacro spr-ref (n) `(aref (ppu-spr cpu) ,n))
(defmacro msr64-bit (i) `(ldb (byte 1 ,i) (ppu-msr cpu)))

;;; the time base and the decrementers (6.2 to 6.4): DEC and HDEC are 32-bit signed counters that
;;; count down from the value written at the time base's rate; the exception exists while the
;;; value is negative (bit 31). Their start points are in the host's count (ppu-timebase), as a
;;; write of TBL or TBU moves the time base and not the decrementers (6.2.1, 6.3)
(defmacro oea64-timebase () `(wrap 64 (+ (ppu-timebase) (ppu-tbo cpu))))
(defmacro oea64-dec () `(wrap 32 (- (spr-ref +spr-dec+) (- (ppu-timebase) (ppu-dec-tb cpu)))))
(defmacro oea64-hdec () `(wrap 32 (- (spr-ref +spr-hdec+) (- (ppu-timebase) (ppu-hdec-tb cpu)))))

(defun ppc64-dec-deadline (val tb)
  "timebase value at which a 32-bit decrementer loaded with VAL at timebase TB becomes negative"
  (declare (type (unsigned-byte 32) val) (type (unsigned-byte 64) tb))
  (if (logbitp 31 val) tb (wrap 64 (+ tb val 1))))

(defun ppc64-dec-pending (cpu)
  "1 while the decrementer exists (its value is negative), else 0; the machine calls (ppc-interrupt cpu #x900)"
  (declare (type ppu cpu))
  (let ((tb (ppu-timebase)))
    (declare (type (unsigned-byte 64) tb))
    (if (< tb (ppu-dec-due cpu)) 0 (ldb (byte 1 31) (wrap 32 (- (aref (ppu-spr cpu) +spr-dec+) (- tb (ppu-dec-tb cpu))))))))

(defun ppc64-hdec-pending (cpu)
  "1 while the hypervisor decrementer exists, else 0; the machine calls (ppc-interrupt cpu #x980)"
  (declare (type ppu cpu))
  (let ((tb (ppu-timebase)))
    (declare (type (unsigned-byte 64) tb))
    (if (< tb (ppu-hdec-due cpu)) 0 (ldb (byte 1 31) (wrap 32 (- (aref (ppu-spr cpu) +spr-hdec+) (- tb (ppu-hdec-tb cpu))))))))

;;; the SPR classes

;; the SPR numbers of [CBEREG] Table 12-1: the 61 rows (the others are unimplemented, note 6)
(defun spr64-known-p (n)
  (declare (type (unsigned-byte 10) n))
  (or (= n 1) (= n 8) (= n 9) (= n 18) (= n 19) (= n 22) (= n 25) (= n 26) (= n 27) (= n 29)
      (= n 136) (= n 152) (= n 256) (= n 259) (= n 268) (= n 269)
      (and (>= n 272) (<= n 275)) (= n 284) (= n 285) (= n 287)
      (= n 304) (= n 305) (= n 310) (= n 312) (= n 313) (= n 314) (= n 315) (= n 318) (= n 319)
      (= n 896) (= n 897) (= n 921) (= n 922) (= n 946) (= n 947) (= n 948) (= n 949) (= n 951)
      (and (>= n 952) (<= n 957)) (and (>= n 976) (<= n 981))
      (= n 1008) (= n 1009) (= n 1012) (= n 1013) (= n 1015) (= n 1017) (= n 1022) (= n 1023)))

;; the hypervisor resources: the table's HV column, read and written in hypervisor state only (note 6).
;; A write-only SPR (152, 284, 285) is in the column for its write
(defun spr64-hyp-p (n)
  (declare (type (unsigned-byte 10) n))
  (or (= n 25) (= n 284) (= n 285) (= n 304) (= n 305) (= n 310) (= n 312) (= n 313) (= n 314) (= n 315)
      (= n 318) (= n 319) (= n 921) (= n 922) (= n 947) (= n 948) (= n 949) (= n 951)
      (and (>= n 952) (<= n 957)) (and (>= n 976) (<= n 981))
      (= n 1008) (= n 1009) (= n 1012) (= n 1013) (= n 1015) (= n 1017)))

;; the read-only SPRs: a write is treated as an unimplemented SPR's (note 6)
(defun spr64-read-only-p (n)
  (declare (type (unsigned-byte 10) n))
  (or (= n 136) (= n 259) (= n 268) (= n 269) (= n 287) (= n 897) (= n 946) (= n 1022) (= n 1023)))

;; the write-only SPRs: a read is treated as an unimplemented SPR's, zero (note 6)
(defun spr64-write-only-p (n)
  (declare (type (unsigned-byte 10) n))
  (or (= n 152) (= n 284) (= n 285)))

;; the SPRs one register for both threads ("Duplicated for Multithreading" No). CTRL (152) is shared too,
;; through ppu-ctrl-written
(defun spr64-shared-p (n)
  (declare (type (unsigned-byte 10) n))
  (or (= n 25) (= n 284) (= n 285) (= n 310) (= n 312) (= n 313) (= n 318) (= n 319) (= n 921) (= n 922)
      (= n 947) (= n 948) (= n 949) (= n 951) (= n 1008) (= n 1009) (= n 1012) (= n 1017)))

;; the bits a write of SPR N keeps (the implemented bits above; all 64 for the rest). The 32-bit SPRs
;; (Table 12-1 Size column) keep their low 32 bits
(defun spr64-mask (n)
  (declare (type (unsigned-byte 10) n))
  (cond ((or (= n 312) (= n 313)) +rmor-impl+)
        ((= n 318) +lpcr-impl+)
        ((= n 319) +lpidr-impl+)
        ((= n 896) +tsrl-tp+)
        ((= n 921) +tscr-impl+)
        ((= n 922) +ttr-impl+)
        ((= n 1008) +hid0-impl+)
        ((= n 1012) +hid4-impl+)
        ((= n 1017) +hid6-impl+)
        ((or (= n 18) (= n 22) (= n 256) (= n 284) (= n 285) (= n 310)
             (= n 954) (= n 957) (= n 978) (= n 981))
         #xFFFFFFFF)
        (t #xFFFFFFFFFFFFFFFF)))

;; the value an mfspr reads, for a readable SPR of the table: the time base and the decrementers computed,
;; CTRL's CT bits for the reading thread (12.1.1), TSRR from the other thread (12.1.7), SPRG3 at 259 (the
;; alias of 275), the rest as stored under the mask. TSRL's FWDP and the TLB hint (946) are stored as 0
(defmacro oea64-spr-value (n)
  `(cond ((= ,n +spr-dec+) (oea64-dec))
         ((= ,n +spr-hdec+) (oea64-hdec))
         ((= ,n +spr-tb-r+) (oea64-timebase))
         ((= ,n +spr-tbu-r+) (wrap 32 (ash (oea64-timebase) -32)))
         ((= ,n +spr-sprg3r+) (spr-ref +spr-sprg3+))
         ((= ,n +spr-pvr+) (model-value :pvr))
         ((= ,n +spr-bp-vr+) (model-value :bp-vr))
         ((= ,n +spr-ctrl-r+)
          (logior (if (= (logand (spr-ref +spr-pir+) 1) 0) +ctrl-ct0+ +ctrl-ct1+)
                  (logand (spr-ref +spr-ctrl-w+) +ctrl-kept+)))
         ((= ,n +spr-tsrr+) (logand (ppu-other-spr cpu +spr-tsrl+) +tsrl-tp+))
         ((= ,n 1) (reg xer))
         ((= ,n 8) (reg lr))
         ((= ,n 9) (reg ctr))
         ((= ,n 256) (reg vrsave))
         (t (spr-ref ,n))))

;; CTRL's write (152, 12.1.1, note 7): in hypervisor state the writing thread sets its own TE bit to the bit
;; written, and the opposite thread's TE bit becomes 1 when either the old or the written bit is 1 (the table's
;; rows for thread 0 and thread 1). In privileged, non-hypervisor state the TE bits are ignored and the rest is
;; written. RUN is written. The machine is then told the value (ppu-ctrl-written)
(defmacro oea64-ctrl-write (v)
  `(let* ((old (spr-ref +spr-ctrl-w+))
          (own (if (= (logand (spr-ref +spr-pir+) 1) 0) +ctrl-te0+ +ctrl-te1+))
          (opp (logxor (logior +ctrl-te0+ +ctrl-te1+) own))
          (te (if (= (msr64-bit +msr-hv+) 1)
                  (logior (logand ,v own) (logand (logior old ,v) opp))
                  (logand old (logior +ctrl-te0+ +ctrl-te1+))))
          (new (logior te (logand ,v +ctrl-run+))))
     (setf (spr-ref +spr-ctrl-w+) new)
     (ppu-ctrl-written cpu (wrap 32 new))))

;; the write of an SPR: the time base's halves move its offset, DEC and HDEC take their start points, CTRL is
;; oea64-ctrl-write; the rest is stored under its mask (the 32-bit ones keep their low half). A shared SPR is
;; then passed to the machine with the value kept
(defmacro oea64-spr-write (n v)
  `(progn
     (cond ((= ,n 1) (set-reg xer (logand ,v #xE000007F)))
           ((= ,n 8) (set-reg lr ,v))
           ((= ,n 9) (set-reg ctr ,v))
           ((= ,n 256) (set-reg vrsave (wrap 32 ,v)))
           ((= ,n +spr-dec+)
            (let ((w (wrap 32 ,v)) (tb (ppu-timebase)))
              (setf (spr-ref +spr-dec+) w (ppu-dec-tb cpu) tb
                    (ppu-dec-due cpu) (ppc64-dec-deadline w tb))))
           ((= ,n +spr-hdec+)
            (let ((w (wrap 32 ,v)) (tb (ppu-timebase)))
              (setf (spr-ref +spr-hdec+) w (ppu-hdec-tb cpu) tb
                    (ppu-hdec-due cpu) (ppc64-dec-deadline w tb))))
           ((= ,n +spr-tbl-w+)
            (setf (ppu-tbo cpu) (wrap 64 (- (logior (logand (oea64-timebase) #xFFFFFFFF00000000) (wrap 32 ,v))
                                            (ppu-timebase)))))
           ((= ,n +spr-tbu-w+)
            (setf (ppu-tbo cpu) (wrap 64 (- (logior (ash (wrap 32 ,v) 32) (logand (oea64-timebase) #xFFFFFFFF))
                                            (ppu-timebase)))))
           ((= ,n +spr-ctrl-w+) (oea64-ctrl-write ,v))
           ((= ,n +spr-sdr1+) (setf (spr-ref +spr-sdr1+) ,v) (ppc64-tlb-flush cpu))
           ((or (= ,n +spr-rmor+) (= ,n +spr-hrmor+) (= ,n +spr-lpcr+))
            (setf (spr-ref ,n) (logand ,v (spr64-mask ,n))
                  (ppu-mmu-gen cpu) (wrap 64 (+ (ppu-mmu-gen cpu) 1))
                  (ppu-kern-gen cpu) (wrap 64 (+ (ppu-kern-gen cpu) 1))))
           (t (setf (spr-ref ,n) (logand ,v (spr64-mask ,n)))))
     (when (spr64-shared-p ,n)
       (ppu-shared-spr-written cpu ,n (logand ,v (spr64-mask ,n))))))

;;; the SPR moves (branch.lisp's mfspr and mtspr bodies under :oea64)

;; the privilege comes first: an SPR whose number has bit 4 set is privileged in problem state, whether or not
;; it is listed (3.3.13). Then, for an SPR the table does not list, a move to it is a no-op and a move from it
;; reads 0 (note 6: "Writes using move-to instructions to unimplemented SPRs are treated as nop instructions",
;; "Reads ... from unimplemented SPRs cause zeros to be written back"). A read of a write-only SPR is zero too,
;; and a hypervisor SPR raises :privileged in privileged, non-hypervisor state (note 6), except 947 (note 9:
;; reading is allowed for diagnostic purposes). A write to a read-only SPR is a no-op (note 6)
(defmacro oea64-mfspr ()
  `(cond ((and (= (msr64-bit +msr-pr+) 1) (= (logand n #x10) #x10)) (raise :privileged))
         ((not (spr64-known-p n)) (set-reg gpr rt 0))
         ((spr64-write-only-p n) (set-reg gpr rt 0))
         ((and (= (msr64-bit +msr-hv+) 0) (spr64-hyp-p n) (/= n +spr-tlb-index+)) (raise :privileged))
         (t (set-reg gpr rt (oea64-spr-value n)))))

(defmacro oea64-mtspr ()
  `(cond ((and (= (msr64-bit +msr-pr+) 1) (= (logand n #x10) #x10)) (raise :privileged))
         ((not (spr64-known-p n)) nil)
         ((and (= (msr64-bit +msr-hv+) 0) (spr64-hyp-p n)) (raise :privileged))
         ((spr64-read-only-p n) nil)
         (t (oea64-spr-write n v))))

;;; the machine state instructions (3.2 and 3.3 of Book III: mfmsr, mtmsrd, rfid, hrfid)

(defppu mfmsr ((31 6) "rt:5 ..... ....." (83 10) ".") (:asm "mfmsr" rt) (:feature :oea64)
  (:doc "Move From Machine State Register")
  (if (= (msr64-bit +msr-pr+) 1) (raise :privileged) (set-reg gpr rt (ppu-msr cpu))))

;; mtmsrd, L = 0: SF is RS0 or RS1, EE is RS48 or RS49, IR is RS58 or RS49, DR is RS59 or RS49;
;; the masked bits are copied; HV and ME keep their values. L = 1: only EE and RI are copied.
(defmacro mtmsrd-value (rs l)
  `(if (= ,l 0)
       (let* ((r ,rs)
              (new (logior (logandc2 (ppu-msr cpu) +mtmsrd-l0-mask+) (logand r +mtmsrd-l0-mask+))))
         (setq new (dpb (logior (ldb (byte 1 63) r) (ldb (byte 1 62) r)) (byte 1 63) new))
         (setq new (dpb (logior (ldb (byte 1 15) r) (ldb (byte 1 14) r)) (byte 1 15) new))
         (setq new (dpb (logior (ldb (byte 1 5) r) (ldb (byte 1 14) r)) (byte 1 5) new))
         (setq new (dpb (logior (ldb (byte 1 4) r) (ldb (byte 1 14) r)) (byte 1 4) new))
         new)
       (logior (logandc2 (ppu-msr cpu) +mtmsrd-l1-mask+) (logand ,rs +mtmsrd-l1-mask+))))

(defppu mtmsrd ((31 6) "rs:5 .... l:1 ....." (178 10) ".") (:asm "mtmsrd" rs l) (:feature :oea64)
  (:doc "Move To Machine State Register Doubleword")
  (if (= (msr64-bit +msr-pr+) 1)
      (raise :privileged)
      (setf (ppu-msr cpu) (mtmsrd-value (reg gpr rs) l))))

;; mtmsr (Book III 8.3, optional; the Cell has it: LV1 uses it): with L = 0, mtmsrd's rules on the low
;; word only (EE is RS48 or RS49, IR RS58 or RS49, DR RS59 or RS49, ME kept); bits 0:31 (SF, HV) are
;; not altered. With L = 1, as mtmsrd: EE and RI only.
(defppu mtmsr ((31 6) "rs:5 .... l:1 ....." (146 10) ".") (:asm "mtmsr" rs l) (:feature :oea64)
  (:doc "Move To Machine State Register")
  (if (= (msr64-bit +msr-pr+) 1)
      (raise :privileged)
      (let ((v (mtmsrd-value (reg gpr rs) l)))
        (setf (ppu-msr cpu) (if (= l 0)
                                (logior (logand (ppu-msr cpu) #xFFFFFFFF00000000) (logand v #xFFFFFFFF))
                                v)))))

;; rfid: SF is SRR1's bit 0 or 1; HV is cleared only if SRR1's HV is clear (MSR3 & SRR1_3); ME is
;; SRR1's in hypervisor state and kept otherwise; EE, IR, DR as mtmsrd's; NIA is SRR0 with its low
;; two bits clear, 32 bits when the new SF is 0
(defppu rfid ((19 6) "..... ..... ....." (18 10) ".") (:asm "rfid") (:feature :oea64)
  (:doc "Return From Interrupt Doubleword")
  (if (= (msr64-bit +msr-pr+) 1)
      (raise :privileged)
      (let* ((s (spr-ref +spr-srr1+))
             (m (ppu-msr cpu))
             (new (logior (logandc2 m +rfid-mask+) (logand s +rfid-mask+))))
        (setq new (dpb (logior (ldb (byte 1 63) s) (ldb (byte 1 62) s)) (byte 1 63) new))
        (setq new (dpb (logand (ldb (byte 1 60) m) (ldb (byte 1 60) s)) (byte 1 60) new))
        (setq new (dpb (if (= (ldb (byte 1 60) m) 1) (ldb (byte 1 12) s) (ldb (byte 1 12) m)) (byte 1 12) new))
        (setq new (dpb (logior (ldb (byte 1 15) s) (ldb (byte 1 14) s)) (byte 1 15) new))
        (setq new (dpb (logior (ldb (byte 1 5) s) (ldb (byte 1 14) s)) (byte 1 5) new))
        (setq new (dpb (logior (ldb (byte 1 4) s) (ldb (byte 1 14) s)) (byte 1 4) new))
        (setf (ppu-msr cpu) new)
        (branch-to (if (= (ldb (byte 1 63) new) 1)
                       (logandc2 (spr-ref +spr-srr0+) 3)
                       (logandc2 (ldb (byte 32 0) (spr-ref +spr-srr0+)) 3))))))

;; hrfid: the return from a hypervisor interrupt (HSRR0, HSRR1); SF is set, EE, IR, DR as rfid's
(defppu hrfid ((19 6) "..... ..... ....." (274 10) ".") (:asm "hrfid") (:feature :oea64)
  (:doc "Hypervisor Return From Interrupt Doubleword")
  (if (or (= (msr64-bit +msr-pr+) 1) (= (msr64-bit +msr-hv+) 0))
      (raise :privileged)
      (let* ((s (spr-ref +spr-hsrr1+))
             (m (ppu-msr cpu))
             (new (logior (logandc2 m +hrfid-mask+) (logand s +hrfid-mask+))))
        (setq new (dpb 1 (byte 1 63) new))
        (setq new (dpb (logior (ldb (byte 1 15) s) (ldb (byte 1 14) s)) (byte 1 15) new))
        (setq new (dpb (logior (ldb (byte 1 5) s) (ldb (byte 1 14) s)) (byte 1 5) new))
        (setq new (dpb (logior (ldb (byte 1 4) s) (ldb (byte 1 14) s)) (byte 1 4) new))
        (setf (ppu-msr cpu) new)
        (branch-to (logandc2 (spr-ref +spr-hsrr0+) 3)))))

;;; sc with LEV (branch.lisp's sc-action under :oea64): LEV 0 is a system call and LEV 1 the
;;; hypervisor call, both to #xC00 (5.5.13); other LEV values are reserved (illegal, a choice)
(defmacro sc64-action ()
  `(cond ((= lev 0) (raise :syscall))
         ((= lev 1) (raise :hcall))
         (t (raise :illegal))))

;;; the SLB instructions (4.11.3.1): privileged, so problem state raises :privileged

(defppu slbmte ((31 6) "rs:5 ..... rb:5" (402 10) ".") (:asm "slbmte" rs rb) (:feature :oea64)
  (:doc "SLB Move To Entry")
  (if (= (msr64-bit +msr-pr+) 1) (raise :privileged) (slb64-write cpu (reg gpr rs) (reg gpr rb))))

(defppu slbie ((31 6) "..... ..... rb:5" (434 10) ".") (:asm "slbie" rb) (:feature :oea64)
  (:doc "SLB Invalidate Entry")
  (if (= (msr64-bit +msr-pr+) 1) (raise :privileged) (slb64-invalidate cpu (reg gpr rb))))

(defppu slbia ((31 6) "..... ..... ....." (498 10) ".") (:asm "slbia") (:feature :oea64)
  (:doc "SLB Invalidate All")
  (if (= (msr64-bit +msr-pr+) 1) (raise :privileged) (slb64-invalidate-all cpu)))

(defppu slbmfee ((31 6) "rt:5 ..... rb:5" (915 10) ".") (:asm "slbmfee" rt rb) (:feature :oea64)
  (:doc "SLB Move From Entry ESID")
  (if (= (msr64-bit +msr-pr+) 1)
      (raise :privileged)
      (set-reg gpr rt (slb64-esid-word cpu (reg gpr rb)))))

(defppu slbmfev ((31 6) "rt:5 ..... rb:5" (851 10) ".") (:asm "slbmfev" rt rb) (:feature :oea64)
  (:doc "SLB Move From Entry VSID")
  (if (= (msr64-bit +msr-pr+) 1)
      (raise :privileged)
      (set-reg gpr rt (slb64-vsid-word cpu (reg gpr rb)))))

;;; the TLB instructions (4.11.3.2, optional). The translation walks the page table on every
;;; access and keeps no TLB (slb.lisp), so an invalidation has nothing to act on: the no-op is
;;; correct. Hypervisor state only (privileged otherwise, as hrfid above).

(defppu tlbie ((31 6) "...." "l:1" "....." "rb:5" (306 10) ".") (:asm "tlbie" rb l) (:feature :oea64)
  (:doc "TLB Invalidate Entry")
  (if (or (= (msr64-bit +msr-pr+) 1) (= (msr64-bit +msr-hv+) 0)) (raise :privileged) (ppu-tlb-invalidated cpu)))

(defppu tlbiel ((31 6) "...." "l:1" "....." "rb:5" (274 10) ".") (:asm "tlbiel" rb l) (:feature :oea64)
  (:doc "TLB Invalidate Entry Local")
  (if (or (= (msr64-bit +msr-pr+) 1) (= (msr64-bit +msr-hv+) 0)) (raise :privileged) (ppu-tlb-invalidated cpu)))

(defppu tlbsync ((31 6) "..... ..... ....." (566 10) ".") (:asm "tlbsync") (:feature :oea64)
  (:doc "TLB Synchronize")
  (if (or (= (msr64-bit +msr-pr+) 1) (= (msr64-bit +msr-hv+) 0)) (raise :privileged) nil))

;;; the delivery (5.4, 5.5): WHERE and CAUSE are saved in SRR0 and SRR1 (HSRR0 and HSRR1 when HSRR
;;; is 1), the MSR is set by Figure 35: CLEAR is the bits cleared, HVSET is 1 to set HV (0 keeps
;;; it: the rule of the kind, see ppc64-m-set), SF is set, and LE is LPCR[ILE] unless HV is set.
;;; The vector is an effective address fetched in real addressing mode with the new MSR: with HV
;;; set its real address is the vector OR HRMOR (4.2.6.1). With HV clear the vector is fetched in
;;; offset real mode (4.2.6.2, ppc64-real): the PC is the vector, below the RMLS limit, OR RMOR.
(defun ppc64-deliver (cpu vector where cause clear hvset hsrr)
  (declare (type ppu cpu) (type (unsigned-byte 64) vector where cause clear)
           (type (unsigned-byte 1) hvset hsrr))
  (let* ((old (ppu-msr cpu))
         (lpcr (aref (ppu-spr cpu) +spr-lpcr+))
         (m1 (logior (logandc2 old clear) (ash 1 +msr-sf+)))
         (m2 (if (= hvset 1) (logior m1 (ash 1 +msr-hv+)) m1))
         (m3 (if (= (ldb (byte 1 +msr-hv+) m2) 1)
                 (logandc2 m2 1)
                 (dpb (ldb (byte 1 +lpcr-ile+) lpcr) (byte 1 0) m2)))
         (srr1 (logior (logandc2 old +srr1-intr-clear+) cause)))
    (if (= hsrr 1)
        (setf (aref (ppu-spr cpu) +spr-hsrr0+) where (aref (ppu-spr cpu) +spr-hsrr1+) srr1)
        (setf (aref (ppu-spr cpu) +spr-srr0+) where (aref (ppu-spr cpu) +spr-srr1+) srr1))
    (setf (ppu-msr cpu) m3)
    (if (= (ldb (byte 1 +msr-hv+) m3) 1)
        (let ((pa (logior (logand vector (1- (ash 1 62)))
                          (logand (aref (ppu-spr cpu) +spr-hrmor+) (1- (ash 1 62))))))
          (setf (ppu-pc cpu) pa (ppu-npc cpu) pa))
        (setf (ppu-pc cpu) vector (ppu-npc cpu) vector)))
  nil)

;; the HV rule of each kind (Figure 35): m (storage, program, FP, alignment, decrementer) sets HV
;; when LPES1 = 0; e (external) when LPES0 = 0; s (system call) when LEV = 1 or LPES1 = 0
(defmacro ppc64-lpcr-bit (i) `(ldb (byte 1 ,i) (aref (ppu-spr cpu) +spr-lpcr+)))

(defun ppc64-m-set (cpu)
  "the HV rule of an m interrupt: 1 when LPES1 = 0, else 0 (HV kept)"
  (declare (type ppu cpu))
  (- 1 (ldb (byte 1 +lpcr-lpes1+) (aref (ppu-spr cpu) +spr-lpcr+))))

;;; ppc-take-exception: the instruction-caused exceptions in ppu-exc, delivered and cleared; an
;;; :undescribed code is kept, so the machine sees it and stops

(defun ppc-take-exception (cpu)
  "the exception the instruction at pc raised (its code in ppu-exc) delivered; ppu-exc cleared"
  (declare (type ppu cpu))
  (let ((code (ppu-exc cpu)) (pc (ppu-pc cpu)) (hvm (ppc64-m-set cpu)))
    (declare (type (unsigned-byte 8) code) (type (unsigned-byte 64) pc) (type (unsigned-byte 1) hvm))
    (unless (= code +exc-undescribed+)
      (setf (ppu-exc cpu) 0)
      (cond ((= code +exc-trap+) (ppc64-deliver cpu #x700 pc +srr1-prog-trap+ +msr-intr-clear+ hvm 0))
            ((= code +exc-illegal+) (ppc64-deliver cpu #x700 pc +srr1-prog-illegal+ +msr-intr-clear+ hvm 0))
            ((= code +exc-privileged+) (ppc64-deliver cpu #x700 pc +srr1-prog-privileged+ +msr-intr-clear+ hvm 0))
            ((= code +exc-float+) (ppc64-deliver cpu #x700 pc +srr1-prog-fp+ +msr-intr-clear+ hvm 0))
            ((= code +exc-syscall+) (ppc64-deliver cpu #xC00 (+ pc 4) 0 +msr-intr-clear+ hvm 0))
            ((= code +exc-hcall+) (ppc64-deliver cpu #xC00 (+ pc 4) 0 +msr-intr-clear+ 1 0))
            ((= code +exc-fp-unavailable+) (ppc64-deliver cpu #x800 pc 0 +msr-intr-clear+ hvm 0))
            ((= code +exc-vmx-unavailable+) (ppc64-deliver cpu #xF20 pc 0 +msr-intr-clear+ hvm 0))
            ((= code +exc-alignment+) (ppc64-deliver cpu #x600 pc 0 +msr-intr-clear+ hvm 0))
            ((= code +exc-dsi+) (ppc64-deliver cpu #x300 pc 0 +msr-intr-clear+ hvm 0))
            ((= code +exc-isi+) (ppc64-deliver cpu #x400 pc (ppu-fault-srr1 cpu) +msr-intr-clear+ hvm 0))
            ((= code +exc-dseg+) (ppc64-deliver cpu #x380 pc 0 +msr-intr-clear+ hvm 0))
            ((= code +exc-iseg+) (ppc64-deliver cpu #x480 pc 0 +msr-intr-clear+ hvm 0))
            (t nil))))
  nil)

;;; ppc-interrupt: the asynchronous interrupts, delivered before the instruction at pc when their
;;; enable allows and the interrupt is pending (5.5.1 to 5.5.12)

(defun ppc-interrupt (cpu offset)
  "an external (#x500), decrementer (#x900) or hypervisor decrementer (#x980) interrupt delivered
   when it is enabled and (for the decrementers) pending -> 1, else 0 (it stays pending with whoever raised it)"
  (declare (type ppu cpu) (type (unsigned-byte 32) offset))
  (let ((ee (ldb (byte 1 +msr-ee+) (ppu-msr cpu)))
        (hv (ldb (byte 1 +msr-hv+) (ppu-msr cpu)))
        (pr (ldb (byte 1 +msr-pr+) (ppu-msr cpu)))
        (pc (ppu-pc cpu)))
    (declare (type (unsigned-byte 64) pc))
    (cond ((= offset #x500)
           ;; a direct external interrupt ([CBEHB] 9.5.7): taken when EE | (not LPES0 & (not HV | PR) &
           ;; HID0[extr_hsrr]); with LPES0 = 0 and extr_hsrr set it saves into HSRR0 and HSRR1, sets
           ;; HSRR1[33] and leaves RI (Table 9-27, 9.10 note 4). The mediated one (LPCR[MER]) is not
           ;; described yet: nothing raises it
           (let* ((lpes0 (ldb (byte 1 +lpcr-lpes0+) (aref (ppu-spr cpu) +spr-lpcr+)))
                  (ext (ldb (byte 1 +hid0-extr-hsrr+) (aref (ppu-spr cpu) +spr-hid0+)))
                  (h (if (and (= lpes0 0) (= ext 1)) 1 0)))
             (declare (type (unsigned-byte 1) lpes0 ext h))
             (if (or (= ee 1) (and (= lpes0 0) (or (= hv 0) (= pr 1)) (= ext 1)))
                 (progn (ppc64-deliver cpu #x500 pc (if (= h 1) +hsrr1-external+ 0)
                                       (if (= h 1) (logandc2 +msr-intr-clear+ (ash 1 +msr-ri+)) +msr-intr-clear+)
                                       (- 1 lpes0) h)
                        1)
                 0)))
          ((= offset #x900)
           (if (or (= ee 0) (= (ppc64-dec-pending cpu) 0))
               0
               (progn (ppc64-deliver cpu #x900 pc 0 +msr-intr-clear+ (ppc64-m-set cpu) 0) 1)))
          ((= offset #x980)
           ;; the hypervisor decrementer: enabled by HDICE and (EE or not hypervisor or problem state)
           (if (or (= (ppc64-hdec-pending cpu) 0)
                   (= (ppc64-lpcr-bit +lpcr-hdice+) 0)
                   (and (= ee 0) (= hv 1) (= pr 0)))
               0
               (progn (ppc64-deliver cpu #x980 pc 0 +msr-hdec-clear+ 1 1) 1)))
          (t 0))))
