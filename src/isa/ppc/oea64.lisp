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
;;;; Exceptions. An instruction leaves its kind's code in ppu-exc (defexceptions below), with pc
;;;; on itself. The machine calls (ppc-take-exception cpu), which delivers it, or
;;;; (ppc-interrupt cpu offset) for an asynchronous one: #x500 external, #x900 decrementer, #x980
;;;; hypervisor decrementer. A delivery saves SRR0 (HSRR0 for the hypervisor decrementer) and
;;;; SRR1, sets the MSR by Figure 35 (5.5), and fetches the vector in real addressing mode
;;;; (4.2.6). With MSR[HV] = 0 the vector needs the real mode limit (RMLS), whose table is not in
;;;; the local manual: the code :undescribed (13) is raised and kept, so the machine stops.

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
(defexceptions ppu :place (ppu-exc cpu)
  :kinds ((:trap 1) (:illegal 2) (:privileged 3) (:syscall 4) (:cop-unusable 5) (:float 6) (:alignment 7)
          (:page-fault (:load 8) (:store 8) (:fetch 9)) (:hcall 10)
          (:segment (:load 11) (:store 11) (:fetch 12)) (:undescribed 13)))

;;; MSR bits, LSB-0 (Figure 8: manual bit 0 SF, 3 HV, 48 EE, 49 PR, 50 FP, 51 ME, 52 FE0, 53 SE,
;;; 54 BE, 55 FE1, 58 IR, 59 DR, 61 PMM, 62 RI, 63 LE)
(defconstant +msr-sf+ 63)
(defconstant +msr-hv+ 60)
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

;;; LPCR, LSB-0 (1.7.1, Figure 2): HDICE manual 63, RMI 62, LPES1 61, LPES0 60, ILE 38, RMLS 35:37
(defconstant +lpcr-hdice+ 0)
(defconstant +lpcr-rmi+ 1)
(defconstant +lpcr-lpes1+ 2)
(defconstant +lpcr-lpes0+ 3)
(defconstant +lpcr-ile+ 25)

;;; the MSR bits instructions copy (LSB-0), from the manual's bit lists. mtmsrd with L = 0 copies
;;; manual bits 1:2 4:47 49:50 52:57 60:63 (SF, EE, IR and DR are then set from RS as its text
;;; says; HV and ME are not copied); with L = 1 it copies 48 and 62. rfid copies SRR1's manual
;;; bits 1:2 4:32 37:41 49:50 52:57 60:63, hrfid SRR1's 1:32 37:41 49:57 60:63.
(defconstant +mtmsrd-l0-mask+ #x6FFFFFFFFFFF6FCF)
(defconstant +mtmsrd-l1-mask+ #x8002)
(defconstant +rfid-mask+ #x6FFFFFFF87C06FCF)
(defconstant +hrfid-mask+ #x7FFFFFFF87C07FCF)
;; an interrupt clears (Figure 35) IR DR FE0 FE1 EE RI BE FP PMM PR SE and sets SF; the hypervisor
;; decrementer clears IR DR FE0 FE1 EE only
(defconstant +msr-intr-clear+ #xEF36)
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

;;; the SPR numbers (the SPR table of Book III, Figures 17 and 18; the numbers mfspr takes)
(defconstant +spr-dsisr+ 18)
(defconstant +spr-dar+ 19)
(defconstant +spr-dec+ 22)
(defconstant +spr-sdr1+ 25)
(defconstant +spr-srr0+ 26)
(defconstant +spr-srr1+ 27)
(defconstant +spr-accr+ 29)
(defconstant +spr-ctrl-r+ 136)           ; CTRL's read number (CTRLF, [LINUXPPC])
(defconstant +spr-ctrl-w+ 152)           ; CTRL's write number (CTRLT, [LINUXPPC])
;; CTRL's bits ([LINUXPPC] reg.h): CT, the thread that reads it (CT0 thread 0, CT1 thread 1); TE, the
;; two threads' enables (TE0 #x800000, TE1 #x400000), the PPU's own; RUNLATCH. A thread is told
;; apart by PIR's low bit *(unverified: LV1 reads both)*
(defconstant +ctrl-ct0+ #x80000000)
(defconstant +ctrl-ct1+ #x40000000)
(defconstant +ctrl-kept+ #x00C00001)     ; TE and RUNLATCH: what a write sets

;; CTRL was written: the thread enables TE (the machine starts or stops the other thread, and keeps
;; both threads' copies of TE alike). The machine defines it again: no direct calls
(declaim (notinline ppu-ctrl-written))
(defun ppu-ctrl-written (cpu v)
  "CTRL was written with V (its TE and RUNLATCH bits)"
  (declare (type ppu cpu) (type (unsigned-byte 32) v) (ignore cpu v))
  nil)
(defconstant +spr-ear+ 282)
(defconstant +spr-tbl-w+ 284)
(defconstant +spr-tbu-w+ 285)
(defconstant +spr-pvr+ 287)
(defconstant +spr-hsprg0+ 304)
(defconstant +spr-hsprg1+ 305)
(defconstant +spr-hdec+ 310)
(defconstant +spr-rmor+ 312)
(defconstant +spr-hrmor+ 313)
(defconstant +spr-hsrr0+ 314)
(defconstant +spr-hsrr1+ 315)
(defconstant +spr-lpcr+ 318)
(defconstant +spr-lpidr+ 319)
(defconstant +spr-dabr+ 1013)
(defconstant +spr-pir+ 1023)
;; the Cell's own registers: HID0 0x3F0, HID1 0x3F1, HID4 0x3F4, HID5 0x3F6, HID6 0x3F9 ('BE HID 6'), TSCR
;; 0x399 ('Thread switch control on Cell'), CTRL 0x088 (CTRLF, read) and 0x098 (CTRLT, write), as
;; [LINUXPPC] reg.h numbers them
(defconstant +spr-hid0+ 1008)
(defconstant +spr-hid1+ 1009)
(defconstant +spr-hid4+ 1012)
(defconstant +spr-hid5+ 1014)
(defconstant +spr-hid6+ 1017)
(defconstant +spr-ttr+ 922)            ; *(unverified: LV1 writes 922 beside TSCR; [LINUXPPC] names 921 only)*
(defconstant +spr-tscr+ 921)

(defmacro spr-ref (n) `(aref (ppu-spr cpu) ,n))
(defmacro msr64-bit (i) `(ldb (byte 1 ,i) (ppu-msr cpu)))

;;; the time base and the decrementers (6.2 to 6.4): DEC and HDEC are 32-bit signed counters that
;;; count down from the value written at the time base's rate; the exception exists while the
;;; value is negative (bit 31)
(defmacro oea64-timebase () `(wrap 64 (+ (ppu-timebase) (ppu-tbo cpu))))
(defmacro oea64-dec () `(wrap 32 (- (spr-ref +spr-dec+) (- (ppu-timebase) (ppu-dec-tb cpu)))))
(defmacro oea64-hdec () `(wrap 32 (- (spr-ref +spr-hdec+) (- (ppu-timebase) (ppu-hdec-tb cpu)))))

(defun ppc64-dec-pending (cpu)
  "1 while the decrementer exists (its value is negative), else 0; the machine calls (ppc-interrupt cpu #x900)"
  (declare (type ppu cpu))
  (ldb (byte 1 31) (oea64-dec)))

(defun ppc64-hdec-pending (cpu)
  "1 while the hypervisor decrementer exists, else 0; the machine calls (ppc-interrupt cpu #x980)"
  (declare (type ppu cpu))
  (ldb (byte 1 31) (oea64-hdec)))

;;; the SPR classes

;; the SPR numbers this operating environment has (others are illegal)
(defun spr64-known-p (n)
  (declare (type (unsigned-byte 10) n))
  (or (= n 1) (= n 8) (= n 9) (= n 18) (= n 19) (= n 22) (= n 25) (= n 26) (= n 27) (= n 29)
      (= n 136) (= n 152) (= n 256) (= n 268) (= n 269)
      (and (>= n 272) (<= n 275)) (= n 282) (= n 284) (= n 285) (= n 287)
      (= n 304) (= n 305) (= n 310) (= n 312) (= n 313) (= n 314) (= n 315) (= n 318) (= n 319)
      (= n 921) (= n 922) (= n 1008) (= n 1009) (= n 1012) (= n 1013) (= n 1014) (= n 1017) (= n 1023)))

;; the hypervisor resources (1.7.5): SDR1, the time base's registers, the HSPRGs, HDEC, RMOR,
;; HRMOR, HSRR0/1, LPCR, LPIDR, DABR, PIR (1.7.5) and the implementation registers
(defun spr64-hyp-p (n)
  (declare (type (unsigned-byte 10) n))
  (or (= n 25) (= n 284) (= n 285) (= n 304) (= n 305) (= n 310) (= n 312) (= n 313) (= n 314) (= n 1023)
      (= n 315) (= n 318) (= n 319) (= n 921) (= n 922) (= n 1008) (= n 1009) (= n 1012)
      (= n 1013) (= n 1014) (= n 1017)))

;; the SPRs a problem state program may write: XER, LR, CTR and VRSAVE (writing any other SPR
;; with bit 4 clear is illegal, as oea.lisp has it)
(defun spr64-user-write-p (n)
  (declare (type (unsigned-byte 10) n))
  (or (= n 1) (= n 8) (= n 9) (= n 256)))

;; the value an mfspr reads: the time base and the decrementers computed, the rest as stored
(defmacro oea64-spr-value (n)
  `(cond ((= ,n +spr-dec+) (oea64-dec))
         ((= ,n +spr-hdec+) (oea64-hdec))
         ((= ,n +spr-tbl-w+) (wrap 32 (oea64-timebase)))
         ((= ,n +spr-tbu-w+) (wrap 32 (ash (oea64-timebase) -32)))
         ((= ,n +spr-pvr+) (model-value :pvr))
         ((= ,n +spr-ctrl-r+)
          (logior (if (= (logand (spr-ref +spr-pir+) 1) 0) +ctrl-ct0+ +ctrl-ct1+)
                  (logand (spr-ref +spr-ctrl-w+) +ctrl-kept+)))
         ((= ,n 1) (reg xer))
         ((= ,n 8) (reg lr))
         ((= ,n 9) (reg ctr))
         ((= ,n 256) (reg vrsave))
         ((= ,n 268) (oea64-timebase))
         ((= ,n 269) (wrap 32 (ash (oea64-timebase) -32)))
         (t (spr-ref ,n))))

;; the write of an SPR: the time base's halves move its offset, DEC and HDEC take their start
;; points, PVR and PIR ignore a write (as the 750's PVR does, oea.lisp)
(defmacro oea64-spr-write (n v)
  `(cond ((= ,n 1) (set-reg xer (logand ,v #xE000007F)))
         ((= ,n 8) (set-reg lr ,v))
         ((= ,n 9) (set-reg ctr ,v))
         ((= ,n 256) (set-reg vrsave (wrap 32 ,v)))
         ((= ,n +spr-dec+)
          (setf (spr-ref +spr-dec+) (wrap 32 ,v) (ppu-dec-tb cpu) (oea64-timebase)))
         ((= ,n +spr-hdec+)
          (setf (spr-ref +spr-hdec+) (wrap 32 ,v) (ppu-hdec-tb cpu) (oea64-timebase)))
         ((= ,n +spr-tbl-w+)
          (setf (ppu-tbo cpu) (wrap 64 (- (logior (logand (oea64-timebase) #xFFFFFFFF00000000) (wrap 32 ,v))
                                          (ppu-timebase)))))
         ((= ,n +spr-tbu-w+)
          (setf (ppu-tbo cpu) (wrap 64 (- (logior (ash (wrap 32 ,v) 32) (logand (oea64-timebase) #xFFFFFFFF))
                                          (ppu-timebase)))))
         ((= ,n +spr-pvr+) nil)
         ((= ,n +spr-pir+) nil)
         ((= ,n +spr-ctrl-r+) nil)
         ((= ,n +spr-ctrl-w+)
          (setf (spr-ref ,n) (logand ,v +ctrl-kept+))
          (ppu-ctrl-written cpu (wrap 32 (logand ,v +ctrl-kept+))))
         ((or (= ,n +spr-dsisr+) (= ,n +spr-lpidr+)) (setf (spr-ref ,n) (wrap 32 ,v)))
         (t (setf (spr-ref ,n) ,v))))

;;; the SPR moves (branch.lisp's mfspr and mtspr bodies under :oea64)

;; an SPR the PPE does not implement: a move to it is a no-op and a move from it reads 0 ([CBEREG] Table 12-1,
;; note 6: "Writes using move-to instructions to unimplemented SPRs are treated as nop instructions", "Reads
;; ... from unimplemented SPRs cause zeros to be written back"), privilege checked first by its number's bit 4
(defmacro oea64-mfspr ()
  `(cond ((and (not (spr64-known-p n)) (= (msr64-bit +msr-pr+) 1) (= (logand n #x10) #x10)) (raise :privileged))
         ((not (spr64-known-p n)) (set-reg gpr rt 0))
         ((and (= (msr64-bit +msr-pr+) 1) (= (logand n #x10) #x10)) (raise :privileged))
         ((and (= (msr64-bit +msr-hv+) 0) (spr64-hyp-p n)) (raise :privileged))
         (t (set-reg gpr rt (oea64-spr-value n)))))

(defmacro oea64-mtspr ()
  `(cond ((and (not (spr64-known-p n)) (= (msr64-bit +msr-pr+) 1) (= (logand n #x10) #x10)) (raise :privileged))
         ((not (spr64-known-p n)) nil)
         ((and (= (msr64-bit +msr-pr+) 1) (= (logand n #x10) #x10)) (raise :privileged))
         ((and (= (msr64-bit +msr-hv+) 0) (spr64-hyp-p n)) (raise :privileged))
         ((not (or (spr64-user-write-p n) (= (logand n #x10) #x10))) (raise :illegal))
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
  (if (or (= (msr64-bit +msr-pr+) 1) (= (msr64-bit +msr-hv+) 0)) (raise :privileged) nil))

(defppu tlbiel ((31 6) "...." "l:1" "....." "rb:5" (274 10) ".") (:asm "tlbiel" rb l) (:feature :oea64)
  (:doc "TLB Invalidate Entry Local")
  (if (or (= (msr64-bit +msr-pr+) 1) (= (msr64-bit +msr-hv+) 0)) (raise :privileged) nil))

(defppu tlbsync ((31 6) "..... ..... ....." (566 10) ".") (:asm "tlbsync") (:feature :oea64)
  (:doc "TLB Synchronize")
  (if (or (= (msr64-bit +msr-pr+) 1) (= (msr64-bit +msr-hv+) 0)) (raise :privileged) nil))

;;; the delivery (5.4, 5.5): WHERE and CAUSE are saved in SRR0 and SRR1 (HSRR0 and HSRR1 when HSRR
;;; is 1), the MSR is set by Figure 35: CLEAR is the bits cleared, HVSET is 1 to set HV (0 keeps
;;; it: the rule of the kind, see ppc64-m-set), SF is set, and LE is LPCR[ILE] unless HV is set.
;;; The vector is an effective address fetched in real addressing mode with the new MSR: with HV
;;; set its real address is the vector OR HRMOR (4.2.6.1). With HV clear the vector needs RMLS
;;; (4.2.6.2): undescribed, as the local manual gives no RMLS table.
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
        (setf (ppu-exc cpu) +exc-undescribed+)))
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
           (if (= ee 0)
               0
               (progn (ppc64-deliver cpu #x500 pc 0 +msr-intr-clear+
                                     (- 1 (ldb (byte 1 +lpcr-lpes0+) (aref (ppu-spr cpu) +spr-lpcr+))) 0)
                      1)))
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
