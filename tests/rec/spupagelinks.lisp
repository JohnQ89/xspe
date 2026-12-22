;; SPU block links (src/rec/spux86.lisp, src/rec/emitx86.lisp): links survive a write to another code
;; page and break when either page (p0 or p1) of their target block is written.
(in-package :rec)

(defun lv2-syscall (cpu) (declare (type ppu cpu) (ignore cpu)) nil)
(defun hle-trap (cpu index) (declare (type ppu cpu) (ignore cpu index)) nil)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun sublis-spu (x)
    (cond ((and x (symbolp x) (not (keywordp x))) (intern (symbol-name x) :isa.spu))
          ((consp x) (cons (sublis-spu (car x)) (sublis-spu (cdr x))))
          (t x))))

(defmacro defprogram (name origin &rest program)
  (let ((w (isa.spu:spu-assemble (sublis-spu program) :origin origin)))
    `(progn (eval-when (:compile-toplevel :load-toplevel :execute) (setf (get ',name 'words) ,(length w)))
            (declaim (type (simple-array u32 (,(length w))) ,name))
            (defparameter ,name (make-array ,(length w) :element-type '(unsigned-byte 32) :initial-contents ',w)))))

;; code on page 2, so writing page 2 bumps the epoch without touching pages 0 or 1
(defprogram *other* #x2000 (il 1 1) (stop #x10))

;; two linked blocks on page 0: top <-> body (4 laps -> r4 = 4)
(defprogram *loop* 0
  (il 3 4) (il 4 0)
  top (ai 3 3 -1) (br body)
  (:align 16)
  body (ai 4 4 1) (brnz 3 top)
  (stop #x11))
(defprogram *body-new* #x10 (ai 4 4 10) (brnz 3 8))

;; cross-page target block at 0x0FFC (p0 = 0, p1 = 1): xtop -> xbody (3 laps -> r4 = 9)
(defprogram *xloop* #x40
  (il 3 3) (il 4 0)
  xtop (ai 3 3 -1) (br #xFFC))
(defprogram *xbody* #xFFC
  (ai 4 4 1) (ai 4 4 2) (brnz 3 #x48) (stop #x12))
(defprogram *xbody-p1-new* #x1000 (ai 4 4 10))

;; polymorphic indirect return (bi $lr) with 3 callers: c1 and c2 occupy the 2 inline ways of
;; *callee*'s bi 0, while the 3rd caller's return target probes the local-code fast table
(defprogram *callee* #x200
  (ai 4 4 1)
  (bi 0))

;; driver calling *callee* from c1, c2, then jumping to swappable 3rd caller at #x300
(defprogram *poly* #x100
  (il 3 3) (il 4 0)
  ploop
  (brsl 0 #x200)
  (ai 4 4 2)
  (brsl 0 #x200)
  (ai 4 4 4)
  (br #x300))

;; two programs that swap at #x300 while their return target #x304 waits in the fast table
(defprogram *swap-a* #x300
  (brsl 0 #x200)
  (ai 4 4 10)
  (ai 3 3 -1)
  (brnz 3 #x108)
  (stop #x13))

(defprogram *swap-b* #x300
  (brsl 0 #x200)
  (ai 4 4 100)
  (ai 3 3 -1)
  (brnz 3 #x108)
  (stop #x14))

;; cross-page probe target at #xFFC (p0 = 0, p1 = 1): writing p1 (#x1000) must invalidate the probe
(defprogram *xpoly* #x140
  (il 3 3) (il 4 0)
  xploop
  (brsl 0 #x200)
  (ai 4 4 2)
  (brsl 0 #x200)
  (ai 4 4 4)
  (br #xFF8))

(defprogram *xswap* #xFF8
  (brsl 0 #x200)
  (ai 4 4 10)
  (ai 4 4 20)
  (ai 3 3 -1)
  (brnz 3 #x148)
  (stop #x15))

(defprogram *xswap-p1-new* #x1000 (ai 4 4 200))

;; timebase-reading return target at #x404 (ends in rdch SPU_RdDec): neither link nor probe may enter it.
;; uses its own callee at #x210 so c1 and c2 fill both inline ways and only #x404 reaches the probe.
(defprogram *callee2* #x210
  (ai 4 4 1)
  (bi 0))

(defprogram *tbpoly* #x180
  (il 2 200) (br tbset)
  tbset (wrch 7 2) (il 3 3) (il 4 0)
  tbloop
  (brsl 0 #x210)
  (ai 4 4 2)
  (brsl 0 #x210)
  (ai 4 4 4)
  (br #x400))

(defprogram *tb-ret* #x400
  (brsl 0 #x210)
  (rdch 5 8)
  (a 4 4 5)
  (ai 3 3 -1)
  (brnz 3 #x194)
  (stop #x16))

;; E=1, D=0 indirect branches (bihze untaken + bie taken) with a non-TM event mask (#x2, not pending):
;; stays in one chain because neither TM nor any pending event can fire mid-chain
(defprogram *bie-nomask* #x500
  (il 1 #x2) (wrch 1 1)
  (il 1 1) (ila 2 bntgt) (il 3 4) (il 4 0)
  bnloop
  (bihz 1 2 :rb 16)
  (ai 4 4 1)
  (bi 2 :rb 16)
  bntgt
  (ai 4 4 10)
  (ai 3 3 -1)
  (brnz 3 bnloop)
  (stop #x17))

;; bie with ONLY SPU_EVENT_TM (#x20) unmasked and decrementer due 51 insns later:
;; the chain started with spu-ie = 0 (full turn budget), so bie must exit via its link guard
;; so spu-rec-run caps the budget at the decrementer deadline and fires at the exact boundary
(defprogram *bie-handler* 0
  (rdch 11 0)
  (wrch 2 11)
  (ai 4 4 100)
  (stop #x18))

(defprogram *bie-dec50* #x600
  (ila 6 bdstart) (bi 6 :rb 32)
  bdstart
  (il 1 #x20) (wrch 1 1) (wrch 2 1)
  (il 2 52) (br bdset)
  bdset (wrch 7 2)
  (il 4 0) (il 3 100) (ila 6 bdloop)
  (bi 6 :rb 16)
  bdloop
  (ai 4 4 1)
  (ai 3 3 -1)
  (brnz 3 bdloop)
  (stop #x19))

(declaim (type isa.spu:spu *ref* *rec* *zero*))
(defparameter *ref* (isa.spu:make-spu))
(defparameter *rec* (isa.spu:make-spu))
(defparameter *zero* (isa.spu:make-spu))

(defmacro put-words (addr words)
  (let ((n (get words 'words)))
    `(progn
       (dotimes (i ,n)
         (isa.spu:spu-ls-store *ref* (+ ,addr (* 4 i)) 4 (aref ,words i))
         (isa.spu:spu-ls-store *rec* (+ ,addr (* 4 i)) 4 (aref ,words i)))
       (lcode-wrote 0 ,addr ,(* 4 n))
       nil)))

(defun run-case (label pc)
  (declare (type u32 pc))
  (isa.spu:spu-start *ref* pc)
  (isa.spu:spu-start *rec* pc)
  (let* ((e0 (lcode-entered))
         (l0 (lcode-linked))
         (rref (isa.spu:spu-run *ref* 1000))
         (rrec (spu-rec-run *rec* 0 1000)))
    (host-write-string label)
    (host-write-string ": ran ") (host-write-udec rrec)
    (host-write-string " r4 ") (host-write-udec (ldb (byte 32 96) (aref (isa.spu:spu-gpr *rec*) 4)))
    (host-write-string " entered ") (host-write-udec (- (lcode-entered) e0))
    (host-write-string " linked ") (host-write-udec (- (lcode-linked) l0))
    (host-write-string (if (and (= rref rrec) (spu-mirror-same *rec* *ref*)) " same" " DIFF"))
    (host-newline))
  nil)

(defun run-probe-case (label pc)
  (declare (type u32 pc))
  (isa.spu:spu-start *ref* pc)
  (isa.spu:spu-start *rec* pc)
  (let* ((e0 (lcode-entered))
         (l0 (lcode-linked))
         (p0 (lcode-probed))
         (rref (isa.spu:spu-run *ref* 1000))
         (rrec (spu-rec-run *rec* 0 1000)))
    (host-write-string label)
    (host-write-string ": ran ") (host-write-udec rrec)
    (host-write-string " r4 ") (host-write-udec (ldb (byte 32 96) (aref (isa.spu:spu-gpr *rec*) 4)))
    (host-write-string " entered ") (host-write-udec (- (lcode-entered) e0))
    (host-write-string " linked ") (host-write-udec (- (lcode-linked) l0))
    (host-write-string " probed ") (host-write-udec (- (lcode-probed) p0))
    (host-write-string (if (and (= rref rrec) (spu-mirror-same *rec* *ref*)) " same" " DIFF"))
    (host-newline))
  nil)

(define-entry main "main" ()
  (spu-mirror-copy *ref* *zero*)
  (spu-mirror-copy *rec* *zero*)
  (lcode-wrote 0 0 #x40000)
  (put-words #x2000 *other*)
  (put-words 0 *loop*)
  (put-words #x40 *xloop*)
  (put-words #xFFC *xbody*)
  ;; make page 2 a code page
  (run-case "other warm" #x2000)
  ;; warm up page-0 loop links
  (run-case "page0 warm" 0)
  ;; write to page 2 (bumps epoch, leaves page 0 stamps untouched): page-0 links survive
  (let ((b0 (lcode-bumps)))
    (lcode-wrote 0 #x2000 4)
    (host-write-string "write page2 bumps ") (host-write-udec (- (lcode-bumps) b0)) (host-newline))
  (run-case "page0 after page2 write" 0)
  ;; overwrite body on page 0: link breaks, new code runs
  (put-words #x10 *body-new*)
  (run-case "page0 after page0 write" 0)
  ;; warm up cross-page target block (0x0FFC: p0=0, p1=1)
  (run-case "other warm2" #x2000)
  (run-case "xpage warm" #x40)
  ;; write to page 2: cross-page links survive
  (let ((b0 (lcode-bumps)))
    (lcode-wrote 0 #x2000 4)
    (host-write-string "write page2 bumps ") (host-write-udec (- (lcode-bumps) b0)) (host-newline))
  (run-case "xpage after page2 write" #x40)
  ;; overwrite second page (p1=1 at 0x1000) of cross-page block: link breaks, new code runs
  (put-words #x1000 *xbody-p1-new*)
  (run-case "xpage after page1 write" #x40)
  ;; local-code fast-table probe: polymorphic bi $lr with 3 callers, program swap at #x300
  (put-words #x200 *callee*)
  (put-words #x100 *poly*)
  (put-words #x300 *swap-a*)
  (run-probe-case "probe warm" #x100)
  (run-probe-case "probe steady" #x100)
  ;; write to page 2 (unrelated page): probe still hits with 1 entry
  (run-case "other warm3" #x2000)
  (let ((b0 (lcode-bumps)))
    (lcode-wrote 0 #x2000 4)
    (host-write-string "write page2 bumps ") (host-write-udec (- (lcode-bumps) b0)) (host-newline))
  (run-probe-case "probe after page2 write" #x100)
  ;; swap program B at #x300 while return target #x304 waits in the fast table: probe misses, new code runs
  (put-words #x300 *swap-b*)
  (run-probe-case "probe after swap" #x100)
  (run-probe-case "probe after swap steady" #x100)
  ;; cross-page probe target at #xFFC (p0=0, p1=1): write only p1 (#x1000), probe misses and runs new code
  (put-words #x140 *xpoly*)
  (put-words #xFF8 *xswap*)
  (run-probe-case "xprobe warm" #x140)
  (run-probe-case "xprobe steady" #x140)
  (put-words #x1000 *xswap-p1-new*)
  (run-probe-case "xprobe after page1 write" #x140)
  ;; timebase-reading return target (#x404 ends in rdch SPU_RdDec): probe must refuse it (probed 0, exact dec)
  (put-words #x210 *callee2*)
  (put-words #x180 *tbpoly*)
  (put-words #x400 *tb-ret*)
  (run-probe-case "tbprobe warm" #x180)
  (run-probe-case "tbprobe steady" #x180)
  ;; bihze untaken + bie taken with event-mask = 0: chains in 1 entry after warm
  (put-words #x500 *bie-nomask*)
  (run-probe-case "bie nomask warm" #x500)
  (run-probe-case "bie nomask steady" #x500)
  ;; bie with only SPU_EVENT_TM (#x20) unmasked, decrementer due 50 insns later: must exit and fire exact
  (put-words 0 *bie-handler*)
  (put-words #x600 *bie-dec50*)
  (run-probe-case "bie dec50 warm" #x600)
  (run-probe-case "bie dec50 steady" #x600))

#-ctil (main)
