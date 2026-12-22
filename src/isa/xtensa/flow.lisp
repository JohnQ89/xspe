;;;; flow.lisp - Xtensa control flow: branches, jumps and calls, the Loop Option, the Windowed Register Option's calls, ENTRY and RETW.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; [XTISA] 3.6.5, 4.3.2 (loops), 4.7.1 (windows), and each instruction's
;;;; page in chapter 6. A branch's target is the instruction's address + 4
;;;; + the offset (BR-TARGET, defxt.lisp); a call's is the instruction's
;;;; address rounded down to 4, + 4, + the offset times 4. A taken branch
;;;; is JUMP (state.lisp), which the loop-back test reads (exec.lisp).
;;;;
;;;; The bit of BBC, BBS, BBCI and BBSI: "b ← AR[t]4..0 xor msbFirst^5"
;;;; [XTISA] 6, BBC: bit 0 is the least significant bit in a little-endian
;;;; configuration and the most significant in a big-endian one.
;;;;
;;;; The windowed calls and returns [XTISA] 4.7.1.4. CALLn and CALLXn (n 1
;;;; to 3) write PS.CALLINC <- n and the caller's a(4n) <- n || the return
;;;; address' bits 29..0; ENTRY moves the window by PS.CALLINC; RETW moves
;;;; it back by a0's bits 31..30. Each is undefined where the manual says
;;;; so, and some implementations raise an illegal instruction exception
;;;; there "as a debugging aid" [XTISA] 6, ENTRY and RETW: this description
;;;; raises it, as QEMU does ([QEMUXT] translate.c test_exceptions_entry,
;;;; win_helper.c test_ill_retw): ENTRY with as above a3 or with CWOE 0;
;;;; RETW with CWOE 0, with a0's bits 31..30 0, or when the nearest set bit
;;;; of WindowStart[WindowBase-1 .. WindowBase-3] is not the one a0 names.

(in-package :isa.xtensa)

;; the bit of a BBx instruction's bit number B (header)
(defmacro bb-bit (b) (if (xt-big-p) `(- 31 ,b) b))

;;; ---- branches [XTISA] 6 -------------------------------------------------------------

(defmacro defbranch (name asm doc test)
  `(defxt ,name (:asm ,@asm) (:doc ,doc)
     (when ,test (jump (br-target (sext 8 imm8))))))

(defbranch bnone ("bnone" ss tt (:pcrel imm8)) "BNONE as, at, label: as and at = 0"
  (= (logand (reg ar ss) (reg ar tt)) 0))
(defbranch beq ("beq" ss tt (:pcrel imm8)) "BEQ as, at, label"
  (= (reg ar ss) (reg ar tt)))
(defbranch blt ("blt" ss tt (:pcrel imm8)) "BLT as, at, label (signed)"
  (< (sreg ss) (sreg tt)))
(defbranch bltu ("bltu" ss tt (:pcrel imm8)) "BLTU as, at, label"
  (< (reg ar ss) (reg ar tt)))
(defbranch ball ("ball" ss tt (:pcrel imm8)) "BALL as, at, label: not as and at = 0"
  (= (logandc1 (reg ar ss) (reg ar tt)) 0))
(defbranch bbc ("bbc" ss tt (:pcrel imm8)) "BBC as, at, label: bit at[4:0] of as is 0"
  (= (bit-at (reg ar ss) (bb-bit (wrap 5 (reg ar tt)))) 0))
(defbranch bbci ("bbci" ss (:split bbihi bbilo) (:pcrel imm8))
  "BBCI as, 0..31, label" (= (bit-at (reg ar ss) (bb-bit (logior (ash bbihi 4) bbilo))) 0))
(defbranch bany ("bany" ss tt (:pcrel imm8)) "BANY as, at, label: as and at /= 0"
  (/= (logand (reg ar ss) (reg ar tt)) 0))
(defbranch bne ("bne" ss tt (:pcrel imm8)) "BNE as, at, label"
  (/= (reg ar ss) (reg ar tt)))
(defbranch bge ("bge" ss tt (:pcrel imm8)) "BGE as, at, label (signed)"
  (>= (sreg ss) (sreg tt)))
(defbranch bgeu ("bgeu" ss tt (:pcrel imm8)) "BGEU as, at, label"
  (>= (reg ar ss) (reg ar tt)))
(defbranch bnall ("bnall" ss tt (:pcrel imm8)) "BNALL as, at, label: not as and at /= 0"
  (/= (logandc1 (reg ar ss) (reg ar tt)) 0))
(defbranch bbs ("bbs" ss tt (:pcrel imm8)) "BBS as, at, label: bit at[4:0] of as is 1"
  (= (bit-at (reg ar ss) (bb-bit (wrap 5 (reg ar tt)))) 1))
(defbranch bbsi ("bbsi" ss (:split bbihi bbilo) (:pcrel imm8))
  "BBSI as, 0..31, label" (= (bit-at (reg ar ss) (bb-bit (logior (ash bbihi 4) bbilo))) 1))

;; BEQI BNEI BLTI BGEI as, b4const, label; BLTUI BGEUI as, b4constu, label
(defbranch beqi ("beqi" ss (:b4const rr) (:pcrel imm8)) "BEQI as, imm, label"
  (= (reg ar ss) (b4const rr)))
(defbranch bnei ("bnei" ss (:b4const rr) (:pcrel imm8)) "BNEI as, imm, label"
  (/= (reg ar ss) (b4const rr)))
(defbranch blti ("blti" ss (:b4const rr) (:pcrel imm8)) "BLTI as, imm, label (signed)"
  (< (sreg ss) (sext 32 (b4const rr))))
(defbranch bgei ("bgei" ss (:b4const rr) (:pcrel imm8)) "BGEI as, imm, label (signed)"
  (>= (sreg ss) (sext 32 (b4const rr))))
(defbranch bltui ("bltui" ss (:b4constu rr) (:pcrel imm8)) "BLTUI as, imm, label"
  (< (reg ar ss) (b4constu rr)))
(defbranch bgeui ("bgeui" ss (:b4constu rr) (:pcrel imm8)) "BGEUI as, imm, label"
  (>= (reg ar ss) (b4constu rr)))

;; BEQZ BNEZ BLTZ BGEZ as, label: a 12-bit offset
(defmacro defbranchz (name doc test)
  `(defxt ,name (:asm ,(string-downcase (symbol-name name)) ss (:pcrel imm12))
     (:doc ,doc)
     (when ,test (jump (br-target (sext 12 imm12))))))
(defbranchz beqz "BEQZ as, label" (= (reg ar ss) 0))
(defbranchz bnez "BNEZ as, label" (/= (reg ar ss) 0))
(defbranchz bltz "BLTZ as, label" (< (sreg ss) 0))
(defbranchz bgez "BGEZ as, label" (>= (sreg ss) 0))

;; the Code Density Option's BEQZ.N and BNEZ.N as, label: a 6-bit
;; offset, zero-extended (forward only) [XTISA] 6, BEQZ.N
(defxt beqz.n (:asm "beqz.n" ss (:pcrel6 imm6hi imm6lo))
  (:doc "BEQZ.N as, label")
  (when (= (reg ar ss) 0) (jump (br-target (logior (ash imm6hi 4) imm6lo)))))
(defxt bnez.n (:asm "bnez.n" ss (:pcrel6 imm6hi imm6lo))
  (:doc "BNEZ.N as, label")
  (when (/= (reg ar ss) 0) (jump (br-target (logior (ash imm6hi 4) imm6lo)))))

;; the Boolean Option's BF and BT bs, label
(defbranch bf ("bf" ss (:pcrel imm8)) "BF bs, label: bs is false"
  (= (bbit ss) 0))
(defbranch bt ("bt" ss (:pcrel imm8)) "BT bs, label: bs is true"
  (= (bbit ss) 1))

;;; ---- jumps and the CALL0 ABI's calls [XTISA] 6 ------------------------------------

;; a call's target: (PC & ~3) + 4 + OFFSET * 4 [XTISA] 6, CALL0
(defmacro call-target (offset) `(+ (logandc2 (insn-pc) 3) 4 (ash (sext 18 ,offset) 2)))

(defxt j (:asm "j" (:pcrel offset)) (:doc "J label")
  (jump (br-target (sext 18 offset))))
(defxt jx (:asm "jx" ss) (:doc "JX as")
  (jump (reg ar ss)))
(defxt call0 (:asm "call0" (:call offset)) (:doc "CALL0 label")
  (set-reg ar 0 (link-address))
  (jump (call-target offset)))
(defxt callx0 (:asm "callx0" ss) (:doc "CALLX0 as")
  (let ((to (reg ar ss)))
    (set-reg ar 0 (link-address))
    (jump to)))
(defxt ret (:asm "ret") (:doc "RET: to a0")
  (jump (reg ar 0)))
(defxt ret.n (:asm "ret.n") (:doc "RET.N: to a0")
  (jump (reg ar 0)))

;;; ---- the Loop Option [XTISA] 4.3.2 ------------------------------------------------
;;;
;;; LCOUNT <- as - 1, LBEG <- the next instruction, LEND <- PC + 4 +
;;; imm8; LOOPNEZ skips the loop (to LEND) when as is 0, LOOPGTZ when as is
;;; not positive [XTISA] 6, LOOP. The loop-back itself is the step's
;;; (exec.lisp).

(defmacro defloop (name doc skip)
  `(defxt ,name (:asm ,(string-downcase (symbol-name name)) ss (:pcrelu imm8))
     (:doc ,doc)
     (let ((n (reg ar ss)) (end (wrap 32 (br-target imm8))))
       (set-reg lcount (wrap 32 (- n 1)))
       (set-reg lbeg (link-address))
       (set-reg lend end)
       ,@(when skip `((when ,skip (jump end)))))))
(defloop loop "LOOP as, label" nil)
(defloop loopnez "LOOPNEZ as, label: skipped when as = 0" (= n 0))
(defloop loopgtz "LOOPGTZ as, label: skipped when as <= 0" (<= (sext 32 n) 0))

;;; ---- the Windowed Register Option [XTISA] 4.7.1 ---------------------------------

;; move the window to W (XTENSA-ROTATE, exec.lisp)
(defmacro rotate-window (w) `(xtensa-rotate cpu (wb-wrap ,w)))

;; the return address with the window increment N: N || bits 29..0 of the link
(defmacro window-link (n) `(logior (ash ,n 30) (wrap 30 (link-address))))

(defmacro defcalln (name n)
  `(defxt ,name (:asm ,(string-downcase (symbol-name name)) (:call offset))
     (:doc ,(format nil "~:@(~A~) label: the callee's window is ~D registers on" name (* 4 n)))
     (set-reg-field ps callinc ,n)
     (set-reg ar ,(* 4 n) (window-link ,n))
     (jump (call-target offset))))
(defcalln call4 1)
(defcalln call8 2)
(defcalln call12 3)

(defmacro defcallxn (name n)
  `(defxt ,name (:asm ,(string-downcase (symbol-name name)) ss)
     (:doc ,(format nil "~:@(~A~) as" name))
     (let ((to (reg ar ss)))
       (set-reg-field ps callinc ,n)
       (set-reg ar ,(* 4 n) (window-link ,n))
       (jump to))))
(defcallxn callx4 1)
(defcallxn callx8 2)
(defcallxn callx12 3)

;; ENTRY as, 0..32760: as - imm12 * 8 into the callee's as, then the window
;; moves by PS.CALLINC and its WindowStart bit is set
(defxt entry (:asm "entry" ss (:scale imm12 8)) (:doc "ENTRY as, framesize")
  (:quad (ps-field callinc))
  (if (or (> ss 3) (= (cwoe) 0))
      (raise :illegal)
      (let* ((inc (ps-field callinc)) (to (wb-wrap (+ (reg windowbase) inc))))
        (set-reg ar (logior (ash inc 2) ss) (wrap 32 (- (reg ar ss) (ash imm12 3))))
        (set-reg windowstart (logior (reg windowstart) (ash 1 to)))
        (rotate-window to))))

;; WindowStart's bit K windows below WindowBase (K a constant or a form)
(defmacro ws-below (k) `(ws-bit (+ (reg windowbase) (- ,(xt-nquad) ,k))))

;; the illegal cases of RETW (header): the first of WindowStart[WB-1],
;; [WB-2], [WB-3] that is set, 0 for none
(defmacro retw-nearest ()
  `(cond ((= (ws-below 1) 1) 1) ((= (ws-below 2) 1) 2) ((= (ws-below 3) 1) 3) (t 0)))

;; RETW: back to the caller's window, n = a0[31:30] windows below; a
;; window underflow when the caller's WindowStart bit is clear
(defmacro retw-body ()
  `(let* ((n (bit-field (reg ar 0) 30 2)) (m (retw-nearest)))
     (cond ((or (= (cwoe) 0) (= n 0) (and (/= m 0) (/= m n))) (raise :illegal))
           ((= (ws-below n) 0) (raise :window-underflow))
           (t (let ((to (logior (logand (insn-pc) #xC0000000) (wrap 30 (reg ar 0)))))
                (set-reg windowstart (logandc2 (reg windowstart) (ash 1 (reg windowbase))))
                (rotate-window (+ (reg windowbase) (- (nquad) n)))
                (jump to))))))
(defxt retw (:asm "retw") (:doc "RETW")
  (retw-body))
(defxt retw.n (:asm "retw.n") (:doc "RETW.N")
  (retw-body))

;; MOVSP at, as: an Alloca exception when none of WindowStart[WB-3 .. WB-1]
;; is set [XTISA] 6, MOVSP
(defxt movsp (:asm "movsp" tt ss) (:doc "MOVSP at, as")
  (if (= 0 (logior (ws-below 1) (ws-below 2) (ws-below 3)))
      (raise :alloca)
      (set-reg ar tt (reg ar ss))))

;; ROTW -8..7: WindowBase moves by the signed imm4 [XTISA] 6, ROTW
(defxt rotw (:asm "rotw" (:simm tt)) (:doc "ROTW imm4")
  (:privileged)
  (rotate-window (+ (reg windowbase) (sext 4 tt) (nquad))))
