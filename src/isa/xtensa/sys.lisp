;;;; sys.lisp - Xtensa system instructions: the special registers (RSR, WSR, XSR), synchronization, the exception and interrupt returns, debug, external registers, the TLBs and the caches.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; [XTISA] 5.3 (the special registers, their numbers and options), 4.4
;;;; (the Exception, Interrupt and High-Priority Interrupt Options), 6 (the
;;;; instruction pages). The numbers agree with [QEMUXT] cpu.h.
;;;;
;;;; A special register is three instructions, RSR.x, WSR.x and XSR.x, where
;;;; the configuration's table has them. The registers 64 and above are
;;;; privileged [XTISA] 5.3.
;;;;
;;;; What a write keeps [XTISA] 5.3 and [QEMUXT] translate.c: SAR 6 bits,
;;;; BR 16, ACCHI 8 (read back sign-extended), WINDOWBASE moves the window,
;;;; WINDOWSTART NAREG/4 bits, PS the fields INTLEVEL EXCM UM OWB CALLINC
;;;; WOE and, with the rings, RING (translate_wsr_ps). INTSET sets only the
;;;; software interrupts' bits; INTCLEAR clears the software and the edge-
;;;; triggered interrupts' bits [XTISA] 4.4.4.2. RSR.INTERRUPT reads the
;;;; pending bits; it has no XSR. ATOMCTL keeps 6 bits [XTISA] table 5-186,
;;;; ERACCESS 16 ([QEMUXT] translate.c); no access to memory or to the
;;;; external registers reads them, nor PREFCTL (README.md).

(in-package :isa.xtensa)

;;; ---- special registers -----------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun xt-level-p (l)
    "does the configuration have the interrupt level L (2 to 7) and its EPC, EPS and EXCSAVE?"
    (and (xt-model-has :high-priority-interrupt)
         (or (<= l (xt-prop :nlevels)) (= l (xt-prop :nmi-level)))))

  (defun xt-sr-name (prefix name)
    (intern (format nil "~A.~A" prefix name) :isa.xtensa))

  (defun xt-indexed (prefix i)
    "the symbol PREFIX followed by I: EPC2"
    (intern (format nil "~A~D" prefix i) :isa.xtensa)))

;; the bits of the levels 2 to 7 the configuration has
(defmacro levels-mask () (loop for l from 2 to 7 when (xt-level-p l) sum (ash 1 l)))
;; the INTERRUPT bits WSR.INTSET writes, and those WSR.INTCLEAR clears
(defmacro software-mask () (xt-type-mask :software))
(defmacro clearable-mask () (xt-type-mask :software :edge))

;; RSR.NAME, WSR.NAME and XSR.NAME of a special register, each where the
;; build's configuration has it. READ is its value, WRITE a form of v that
;; writes it. OPTION: the option it needs where the table has its encodings
;; without it (defxt.lisp). RSR WSR XSR nil: no such instruction here
(defmacro defsr (name &key option (read `(reg ,name)) (write `(set-reg ,name v)) (rsr t) (wsr t) (xsr t))
  (flet ((insn (prefix body)
           (let* ((n (xt-sr-name prefix name)) (e (xt-encoding n)))
             (when e
               (let ((sr (ldb (byte 8 8) (nth-value 1 (parse-encoding e 24))))) ; bits 15..8 in both byte orders
                 `((defxt ,n (:asm ,(string-downcase (symbol-name n)) tt)
                     (:doc ,(format nil "~A at (special register ~D)" n sr))
                     ,@(when option `((:option ,option))) ,@(when (>= sr 64) '((:privileged)))
                     ,body)))))))
    `(progn
       ,@(when rsr (insn "RSR" `(set-reg ar tt ,read)))
       ,@(when wsr (insn "WSR" `(let ((v (reg ar tt))) ,write)))
       ,@(when xsr (insn "XSR" `(let ((v (reg ar tt))) (set-reg ar tt ,read) ,write))))))

(defsr lbeg)
(defsr lend)
(defsr lcount)
(defsr sar :write (set-reg sar (wrap 6 v)))
(defsr br :write (set-reg br (wrap 16 v)))
(defsr litbase :option :extended-l32r :write (set-reg litbase (logand v #xFFFFF001)))
(defsr scompare1)
(defsr acclo)
(defsr acchi :write (set-reg acchi (wrap 32 (sext 8 v))))
(defsr prefctl)
(defsr m0 :read (reg m 0) :write (set-reg m 0 v))
(defsr m1 :read (reg m 1) :write (set-reg m 1 v))
(defsr m2 :read (reg m 2) :write (set-reg m 2 v))
(defsr m3 :read (reg m 3) :write (set-reg m 3 v))
;; XSR.WINDOWBASE: at gets the old WindowBase in the old window, then the
;; window moves (the view's write-back keeps at's new value)
(defsr windowbase :write (xtensa-rotate cpu (wb-wrap v)))
(defsr windowstart :write (set-reg windowstart (wrap (nquad) v)))
(defsr ptevaddr :write (set-reg ptevaddr (logand v #xFFC00000)))
(defsr rasid :write (set-reg rasid (logior (logand v #xFFFFFF00) 1)))
(defsr itlbcfg)
(defsr dtlbcfg)
(defsr eraccess :write (set-reg eraccess (wrap 16 v)))
(defsr ibreakenable :write (set-reg ibreakenable (wrap 2 v)))
(defsr memctl)
(defsr atomctl :write (set-reg atomctl (wrap 6 v)))
(defsr ddr)
(defsr ibreaka0 :read (reg ibreaka 0) :write (set-reg ibreaka 0 v))
(defsr ibreaka1 :read (reg ibreaka 1) :write (set-reg ibreaka 1 v))
(defsr dbreaka0 :read (reg dbreaka 0) :write (set-reg dbreaka 0 v))
(defsr dbreaka1 :read (reg dbreaka 1) :write (set-reg dbreaka 1 v))
(defsr dbreakc0 :read (reg dbreakc 0) :write (set-reg dbreakc 0 v))
(defsr dbreakc1 :read (reg dbreakc 1) :write (set-reg dbreakc 1 v))
(defsr configid0 :wsr nil :xsr nil)
(defsr epc1 :read (reg epc 1) :write (set-reg epc 1 v))
(defsr depc)
(defsr configid1 :wsr nil :xsr nil)
;; lx106's table names the two by their numbers
(defsr 176 :read (reg configid0) :wsr nil :xsr nil)
(defsr 208 :read (reg configid1) :wsr nil :xsr nil)
(defsr excsave1 :read (reg excsave 1) :write (set-reg excsave 1 v))
(defsr cpenable :write (set-reg cpenable (wrap 8 v)))
(defsr interrupt :xsr nil :wsr nil)
(defsr intset :rsr nil :xsr nil
  :write (set-reg interrupt (logior (reg interrupt) (logand v (software-mask)))))
(defsr intclear :rsr nil :xsr nil
  :write (set-reg interrupt (logandc2 (reg interrupt) (logand v (clearable-mask)))))
(defsr intenable)
(defsr ps :write (set-reg ps (logand v (ps-mask))))
(defsr vecbase)
(defsr exccause)
(defsr debugcause :wsr nil :xsr nil)
(defsr ccount)
(defsr prid :wsr nil :xsr nil)
(defsr icount)
(defsr icountlevel)
(defsr excvaddr)

;; the levels' EPC, EPS and EXCSAVE, the timers' CCOMPARE, MISC0-MISC3
(defmacro defsr-levels ()
  `(progn
     ,@(loop for l from 2 to 7
             append `((defsr ,(xt-indexed "EPC" l) :read (reg epc ,l) :write (set-reg epc ,l v))
                      (defsr ,(xt-indexed "EPS" l) :read (reg eps ,l) :write (set-reg eps ,l v))
                      (defsr ,(xt-indexed "EXCSAVE" l) :read (reg excsave ,l) :write (set-reg excsave ,l v))))
     ,@(loop for i below 3
             collect `(defsr ,(xt-indexed "CCOMPARE" i) :read (reg ccompare ,i) :write (set-reg ccompare ,i v)))
     ,@(loop for i below (xt-prop :nmisc)
             collect `(defsr ,(xt-indexed "MISC" i) :read (reg misc ,i) :write (set-reg misc ,i v)))))
(defsr-levels)

;;; ---- synchronization and no-operations [XTISA] 6 ----------------------------------
;;;
;;; One processor and no cache are described: each barrier waits for
;;; nothing (exec.lisp completes an instruction before the next).

(defxt* (isync rsync esync dsync) () (:doc "ISYNC RSYNC ESYNC DSYNC: fetch, register, execute, data synchronize") nil)
(defxt* (excw memw extw) () (:doc "EXCW MEMW EXTW: exception, memory, external wait") nil)
(defxt nop (:asm "nop") (:doc "NOP") nil)
(defxt nop.n (:asm "nop.n") (:doc "NOP.N") nil)

;;; ---- exceptions and their returns [XTISA] 4.4.1, 6 --------------------------------

(defxt ill (:asm "ill") (:doc "ILL: an illegal instruction exception")
  (raise :illegal))
(defxt ill.n (:asm "ill.n") (:doc "ILL.N")
  (raise :illegal))
(defxt syscall (:asm "syscall") (:doc "SYSCALL: a system call exception")
  (raise :syscall))

;; RFE: PS.EXCM <- 0, to EPC1 [XTISA] 6, RFE
(defxt rfe (:asm "rfe") (:doc "RFE: return from exception") (:privileged)
  (set-reg-field ps excm 0)
  (jump (reg epc 1)))
;; RFDE: to DEPC [XTISA] 6, RFDE
(defxt rfde (:asm "rfde") (:doc "RFDE: return from a double exception")
  (:privileged)
  (jump (reg depc)))
;; RFWO, RFWU: the window handlers' returns [XTISA] 6, RFWO: PS.EXCM <- 0,
;; WindowStart[WindowBase] <- 0 (RFWO) or 1 (RFWU), WindowBase <- PS.OWB,
;; to EPC1
(defmacro defrfw (name bit)
  `(defxt ,name (:asm ,(string-downcase (symbol-name name)))
     (:doc ,(format nil "~:@(~A~): return from a window ~:[overflow~;underflow~]" name (= bit 1)))
     (:privileged)
     (let ((to (reg epc 1)))
       (set-reg windowstart (dpb ,bit (byte 1 (reg windowbase)) (reg windowstart)))
       (set-reg-field ps excm 0)
       (xtensa-rotate cpu (ps-field owb))
       (jump to))))
(defrfw rfwo 0)
(defrfw rfwu 1)

;; RFI level: PS <- EPS[level], to EPC[level], for a level 2 to 7 that the
;; configuration has [XTISA] 6, RFI; another level is an illegal instruction
(defxt rfi (:asm "rfi" ss) (:doc "RFI level: return from a high-priority interrupt")
  (:privileged)
  (if (= 0 (logand (ash 1 ss) (levels-mask)))
      (raise :illegal)
      (let ((to (reg epc ss)))
        (set-reg ps (logand (reg eps ss) (ps-mask)))
        (jump to))))

;; RSIL at, level: at <- PS, PS.INTLEVEL <- level [XTISA] 6, RSIL
(defxt rsil (:asm "rsil" tt ss) (:doc "RSIL at, level")
  (:privileged)
  (let ((old (reg ps)))
    (set-reg-field ps intlevel ss)
    (set-reg ar tt old)))
;; WAITI level: PS.INTLEVEL <- level, then the processor waits for an
;; interrupt (exec.lisp: stop 1)
(defxt waiti (:asm "waiti" ss) (:doc "WAITI level") (:privileged)
  (set-reg-field ps intlevel ss)
  (setf (xtensa-stop cpu) 1)
  nil)

;;; ---- debug, external registers, user registers [XTISA] ----------------------------------

;; Debug Option: BREAK s, t and BREAK.N s [XTISA] 4.7.6
(defxt break (:asm "break" ss tt) (:doc "BREAK s, t: debug breakpoint")
  (set-reg debugcause #x04)
  (raise :debug))
(defxt break.n (:asm "break.n" ss) (:doc "BREAK.N s: narrow debug breakpoint")
  (set-reg debugcause #x08)
  (raise :debug))

;; External Registers: RER at, as and WER at, as [XTISA] 6
(defxt rer (:asm "rer" tt ss) (:doc "RER at, as: read external register")
  (:privileged)
  (set-reg ar tt (reg er (wrap 8 (ash (reg ar ss) -2)))))
(defxt wer (:asm "wer" tt ss) (:doc "WER at, as: write external register")
  (:privileged)
  (set-reg er (wrap 8 (ash (reg ar ss) -2)) (reg ar tt)))

;; Thread Pointer Option: user register 231 [XTISA] 4.7.7
(defxt rur.threadptr (:asm "rur.threadptr" rr) (:doc "RUR.THREADPTR ar")
  (set-reg ar rr (reg threadptr)))
(defxt wur.threadptr (:asm "wur.threadptr" tt) (:doc "WUR.THREADPTR at")
  (set-reg threadptr (reg ar tt)))

;; the GPIO32 option: the 32 outputs EXPSTATE, user register 230, and the 32
;; inputs of READ_IMPWIRE, which nothing drives here ([QEMUXT] translate.c,
;; translate_setb_expstate to translate_read_impwire)
(defxt rur.expstate (:asm "rur.expstate" rr) (:doc "RUR.EXPSTATE ar")
  (set-reg ar rr (reg expstate)))
(defxt wur.expstate (:asm "wur.expstate" tt) (:doc "WUR.EXPSTATE at")
  (set-reg expstate (reg ar tt)))
(defxt setb_expstate (:asm "setb_expstate" (:split bitindexhi bitindexlo)) (:doc "SETB_EXPSTATE 0..31: the bit <- 1")
  (set-reg expstate (logior (reg expstate) (ash 1 (logior (ash bitindexhi 4) bitindexlo)))))
(defxt clrb_expstate (:asm "clrb_expstate" (:split bitindexhi bitindexlo)) (:doc "CLRB_EXPSTATE 0..31: the bit <- 0")
  (set-reg expstate (logandc2 (reg expstate) (ash 1 (logior (ash bitindexhi 4) bitindexlo)))))
(defxt wrmsk_expstate (:asm "wrmsk_expstate" tt ss) (:doc "WRMSK_EXPSTATE at, as: EXPSTATE <- at and as")
  (set-reg expstate (logand (reg ar tt) (reg ar ss))))
(defxt read_impwire (:asm "read_impwire" tt) (:doc "READ_IMPWIRE at: the inputs, 0")
  (set-reg ar tt 0))

;;; ---- the TLBs [XTISA] 4.6 -----------------------------------------------------------
;;;
;;; The entries are kept, written, read and probed; no access is translated
;;; or refused by them (README.md). With the MMU Option [XTISA] 4.6.5 as
;;; holds the page number, an index in bits 13..12 and a way in bits 3..0,
;;; and an entry its page and ASID (v) and its translation (p). With the
;;; Region Protection Option [XTISA] 4.6.3.2 there are eight entries, one per
;;; 512 MB, that hold an attribute alone: the page is as[31:29], RxTLB0
;;; gives 0, RxTLB1 the page and the attribute, PxTLB the page and 1 (it
;;; always hits), and IxTLB does nothing.

(defmacro tlb-index (as) `(logior (ash (bit-field ,as 12 2) 4) (bit-field ,as 0 4)))
(defmacro tlb-region (as) `(bit-field ,as 29 3))
(defmacro tlb-page (as) `(logand ,as #xE0000000))

;; the five instructions of the TLB SIDE (I or D), whose entries are in V and
;; P. PxTLB gives the page, the hit bit and, below it, the WAY-BITS of the
;; way ([XTISA] figures 4-39 and 4-40), or 0 on a miss ([QEMUXT] ptlb)
(defmacro deftlb (side v p way-bits)
  (flet ((name (fmt) (intern (format nil fmt side) :isa.xtensa)))
    `(progn
       (defxt* (,(name "R~ATLB0")) (tt ss) (:doc "RITLB0, RDTLB0 at, as: an entry's page and ASID") (:privileged)
         (feature-case
           (:mmu (set-reg ar tt (reg ,v (tlb-index (reg ar ss)))))
           (:region-protection (set-reg ar tt 0))))
       (defxt* (,(name "R~ATLB1")) (tt ss) (:doc "RITLB1, RDTLB1 at, as: an entry's translation and attribute")
         (:privileged)
         (feature-case
           (:mmu (set-reg ar tt (reg ,p (tlb-index (reg ar ss)))))
           (:region-protection
            (set-reg ar tt (logior (tlb-page (reg ar ss)) (reg ,p (tlb-region (reg ar ss))))))))
       (defxt* (,(name "P~ATLB")) (tt ss) (:doc "PITLB, PDTLB at, as: the entry that holds the address") (:privileged)
         (feature-case
           (:mmu (let ((vpn (logand (reg ar ss) #xFFFFF000)) (hit 0))
                   (dotimes (k 64)
                     (let ((e (reg ,v k)))
                       (when (and (/= (logand e #xFF) 0) (= (logand e #xFFFFF000) vpn))
                         (setq hit (logior vpn ,(ash 1 way-bits) (bit-field k 0 ,way-bits))))))
                   (set-reg ar tt hit)))
           (:region-protection (set-reg ar tt (logior (tlb-page (reg ar ss)) 1)))))
       (defxt* (,(name "I~ATLB")) (ss) (:doc "IITLB, IDTLB as: invalidate an entry") (:privileged)
         (feature-case
           (:mmu (set-reg ,v (tlb-index (reg ar ss)) 0))
           (:region-protection nil)))
       (defxt* (,(name "W~ATLB")) (tt ss) (:doc "WITLB, WDTLB at, as: write an entry") (:privileged)
         (feature-case
           (:mmu (let ((idx (tlb-index (reg ar ss))))
                   (set-reg ,v idx (logior (logand (reg ar ss) #xFFFFF000) (logand (reg rasid) #xFF)))
                   (set-reg ,p idx (reg ar tt))))
           (:region-protection (set-reg ,p (tlb-region (reg ar ss)) (wrap 4 (reg ar tt)))))))))
(deftlb "I" itlb-v itlb-p 3)
(deftlb "D" dtlb-v dtlb-p 4)

;;; ---- the caches [XTISA] 4.5 ------------------------------------------------------------
;;;
;;; No cache is described, so memory holds what a write-back would write and
;;; an instruction that prefetches, locks, writes back or invalidates a line
;;; changes nothing. [XTISA] 6 gives the privileged ones.

(defxt* (dpfr dpfw dpfro dpfwo dhwb dhwbi ihi ipf) (ss (:scale imm8 4))
  (:doc "DPFR DPFW DPFRO DPFWO DHWB DHWBI IHI IPF as, 0..1020: prefetch, write back, invalidate a line") nil)
(defxt* (dhi dii iii) (ss (:scale imm8 4))
  (:doc "DHI DII III as, 0..1020: invalidate a line") (:privileged) nil)
(defxt* (dpfl dhu diu diwb diwbi ipfl ihu iiu) (ss (:scale op2 16))
  (:doc "DPFL DHU DIU DIWB DIWBI IPFL IHU IIU as, 0..240: lock, unlock, write back a line") (:privileged) nil)
;; not in [XTISA]: as moves to the next line ([QEMUXT] translate_diwbuip)
(defxt diwbui.p (:asm "diwbui.p" ss) (:doc "DIWBUI.P as: write back and invalidate a line, as <- the next line's")
  (:privileged)
  (set-reg ar ss (wrap 32 (+ (reg ar ss) (model-value :dcache-line-bytes)))))
;; the cache's RAMs: a tag and an instruction word read 0, a write is
;; lost ([QEMUXT] translate_lct); LDCW leaves at ([QEMUXT]: a no-operation)
(defxt* (lict licw ldct) (tt ss) (:doc "LICT LICW LDCT at, as: read a tag or a word of a cache") (:privileged)
  (set-reg ar tt 0))
(defxt* (sict sicw sdct sdcw ldcw) (tt ss) (:doc "SICT SICW SDCT SDCW at, as: write a tag or a word of a cache; LDCW")
  (:privileged) nil)

;;; ---- encodings that are illegal instructions ---------------------------------------------

;; "illegal ... when the processor is not in On-Chip Debug Mode" [XTISA] 6,
;; RFDO and RFDD, a mode that is not described
(defxt rfdo (:asm "rfdo") (:doc "RFDO: return from debug operation") (raise :illegal))
(defxt rfdd (:asm "rfdd") (:doc "RFDD: return from debug and dispatch") (raise :illegal))
;; [QEMUXT] translate.c, XTENSA_OP_ILL: the hardware's own table walk
(defxt* (hwwitlba hwwdtlba ldpte) () (:doc "HWWITLBA HWWDTLBA LDPTE: illegal in a program") (raise :illegal))
;; "XSR legal? No", the WSR reserved [XTISA] table 5-159; [QEMUXT] XTENSA_OP_ILL
(defxt* (wsr.debugcause xsr.debugcause) (tt) (:doc "DEBUGCAUSE is read alone") (raise :illegal))
(defxt* (wsr.configid0 wsr.176) (tt) (:doc "CONFIGID0 is read alone ([QEMUXT] XTENSA_OP_ILL)") (raise :illegal))
;; the Trace Port Option's [XTISA] table 5-182, which no configuration has ([QEMUXT] test_exceptions_sr)
(defxt* (wsr.mmid) (tt) (:doc "WSR.MMID at: the trace port's memory map") (raise :illegal))
;; "SIMCALL is not implemented by any Xtensa processor. Processors raise an
;; illegal instruction exception" [XTISA] 6; from the hardware RE.3 on it does
;; nothing ([QEMUXT] translate.c, test_exceptions_simcall)
(defxt simcall (:asm "simcall") (:doc "SIMCALL: the instruction set simulator's call")
  (if (<= (model-value :hw-version) 250002) (raise :illegal) (privileged nil)))
