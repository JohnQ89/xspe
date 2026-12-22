;;;; link.lisp - direct block-to-block linking, static-target classification, pre-linking, and unlinking tests.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Verifies:
;;;;   1. Static-target classification and link-cell economy:
;;;;      - direct jump (b) / direct call (bl) / fall-through: *rec-blk-known* = 1, 1 cell, no probe
;;;;      - conditional branch (beq, bdnz): *rec-blk-exit-n* = 2, 2 cells, no dead probe
;;;;      - indirect branch (blr): *rec-blk-exit-n* = 0, 2 cells, probe active
;;;;   2. Alternating 2-way conditional branch diamond + 4-site direct call/return loop:
;;;;      bit-exact parity against ppu-run whole and across small budgets 1..24, warm entered = 1.
;;;;   3. Cold back-edge pre-linking: a self-looping block runs all iterations on its very first
;;;;      entry (cold entered = 1, zero dispatcher round-trips).
;;;;   4. Pre-link reverse-edge attachment + rec-drop + rec-unlink-dropped + rec-reset + code rewrite.

(in-package :rec)

(defun lv2-syscall (cpu)
  (declare (type ppu cpu))
  (setf (aref (ppu-gpr cpu) 3) (wrap 64 (+ (aref (ppu-gpr cpu) 3) 1000))))
(defun hle-trap (cpu index)
  (declare (type ppu cpu) (ignore index))
  (setf (ppu-npc cpu) (ppu-lr cpu)))

(defconstant +org+ #x10000)
(defconstant +none+ #xFFFFFFFFFFFFFFFF)

(defmacro def-ppu-prog (name program)
  (let ((words (ppu-assemble program +org+)))
    `(progn
       (declaim (type (simple-array u32 (,(length words))) ,name))
       (defparameter ,name (make-array ,(length words) :element-type '(unsigned-byte 32)
                                                       :initial-contents ',words)))))

;; 1. Alternating 2-way conditional branch diamond (200 rounds)
(def-ppu-prog *lk-diamond*
  ((li 6 200) (mtctr 6) (li 3 0) (li 4 0)
   hdr  (andi. 7 4 1) (beq els)
   thn  (addi 3 3 3) (xor 8 3 4) (b jn)
   els  (addi 3 3 5) (xor 8 3 4) (b jn)
   jn   (add 3 3 8) (addi 4 4 1) (bdnz hdr)
   done (nop)))

;; 2. Direct call (bl) + indirect return (blr) with 4 call sites (100 rounds)
(def-ppu-prog *lk-calls*
  ((li 6 100) (mtctr 6) (li 3 0) (li 4 1)
   loop (bl leaf) (addi 4 4 1) (bl leaf) (addi 4 4 2) (bl leaf) (addi 4 4 3) (bl leaf) (addi 4 4 4) (bdnz loop)
   done (nop)
   leaf (add 3 3 4) (xor 3 3 4) (addi 3 3 7) (blr)))

;; 3. Tight self-loop (500 rounds): back-edge pre-links at commit time so cold run enters once
(def-ppu-prog *lk-self*
  ((li 6 500) (mtctr 6) (li 3 0) (li 4 1) (b top)
   top  (add 3 3 4) (addi 4 4 1) (bdnz top)
   done (nop)))

;; 4. Rewritten self-loop at the same address (post rec-reset)
(def-ppu-prog *lk-self-v2*
  ((li 6 500) (mtctr 6) (li 3 0) (li 4 2) (b top)
   top  (add 3 3 4) (addi 4 4 3) (bdnz top)
   done (nop)))

(declaim (type ppu *lk-a* *lk-b*))
(defvar *lk-a* (make-ppu))
(defvar *lk-b* (make-ppu))

(defun lk-init (cpu)
  (declare (type ppu cpu))
  (dotimes (r 32) (setf (aref (ppu-gpr cpu) r) 0))
  (setf (ppu-cr cpu) 0 (ppu-xer cpu) 0 (ppu-lr cpu) 0 (ppu-ctr cpu) 0
        (ppu-pc cpu) +org+ (ppu-npc cpu) (+ +org+ 4) (ppu-exc cpu) 0)
  nil)

(defun lk-same-p (a b)
  (declare (type ppu a b))
  (let ((ok t))
    (dotimes (r 32)
      (unless (= (aref (ppu-gpr a) r) (aref (ppu-gpr b) r)) (setq ok nil)))
    (and ok (= (ppu-cr a) (ppu-cr b)) (= (ppu-xer a) (ppu-xer b))
         (= (ppu-lr a) (ppu-lr b)) (= (ppu-ctr a) (ppu-ctr b))
         (= (ppu-pc a) (ppu-pc b)) (= (ppu-exc a) (ppu-exc b)))))

(defmacro lk-load (prog done-idx)
  `(progn
     (dotimes (i (length ,prog)) (mem-write 32 (+ +org+ (* 4 i)) (aref ,prog i)))
     (mem-write 32 (+ +org+ (* 4 ,done-idx)) 0)
     nil))

(defun lk-run-budgeted (cpu budget)
  (declare (type ppu cpu) (type u32 budget))
  (let ((tot 0))
    (declare (type u32 tot))
    (loop
      (when (or (/= (ppu-exc cpu) 0) (>= tot 200000)) (return tot))
      (setq tot (+ tot (rec-run cpu +none+ budget))))))

(defun lk-check-loaded (name)
  (declare (type string name))
  ;; Reference interpreter run
  (lk-init *lk-a*)
  (let ((na (ppu-run *lk-a* +none+ 200000)) (bad 0))
    (declare (type u32 na bad))
    ;; Cold recompiled run
    (lk-init *lk-b*)
    (let* ((e0 (rec-entered))
           (nb (rec-run *lk-b* +none+ 200000))
           (ec (- (rec-entered) e0)))
      (declare (type u64 e0 ec) (type u32 nb))
      (unless (and (= na nb) (lk-same-p *lk-a* *lk-b*)) (setq bad (+ bad 1)))
      ;; Warm recompiled run: must stay in native chain (entered = 1)
      (lk-init *lk-b*)
      (let* ((ew0 (rec-entered))
             (nw (rec-run *lk-b* +none+ 200000))
             (ew (- (rec-entered) ew0)))
        (declare (type u64 ew0 ew) (type u32 nw))
        (unless (and (= na nw) (lk-same-p *lk-a* *lk-b*) (= ew 1)) (setq bad (+ bad 1)))
        ;; Small-budget stress (budgets 1..24)
        (loop for b of-type u32 from 1 to 24 do
          (lk-init *lk-b*)
          (let ((ns (lk-run-budgeted *lk-b* b)))
            (declare (type u32 ns))
            (unless (and (= na ns) (lk-same-p *lk-a* *lk-b*)) (setq bad (+ bad 1)))))
        (host-write-string name)
        (host-write-string ": insns ") (host-write-udec na)
        (host-write-string ", cold-entered ") (host-write-udec ec)
        (host-write-string ", warm-entered ") (host-write-udec ew)
        (host-write-string ", cells ") (host-write-udec *rec-cells*)
        (host-write-string ", ") (host-write-string (if (= bad 0) "ok" "FAIL"))
        (host-newline)
        bad))))

(defmacro lk-check-prog (name prog done-idx)
  `(progn
     (rec-reset)
     (lk-load ,prog ,done-idx)
     (lk-check-loaded ,name)))

(define-entry main "main" ()
  (let ((bad 0))
    (declare (type u32 bad))
    ;; 1. Verify static-target classification & cell economy directly on compiled blocks
    (rec-reset)
    (lk-load *lk-calls* 13)
    ;; Block at +org+ ends with (bl leaf) -> 1 static target, known-PC, 1 cell, no probe
    (let ((c0 *rec-cells*))
      (declare (type u32 c0))
      (rec-lookup +org+)
      (let ((c1 *rec-cells*) (k1 *rec-blk-known*) (n1 *rec-blk-exit-n*) (p1 *rec-exit-probes*))
        (declare (type u32 c1) (type u8 k1 n1 p1))
        ;; Block at leaf (+org+ + 56) ends with (blr) -> dynamic, 2 cells, probe active
        (rec-lookup (+ +org+ 56))
        (let ((c2 *rec-cells*) (k2 *rec-blk-known*) (n2 *rec-blk-exit-n*) (p2 *rec-exit-probes*))
          (declare (type u32 c2) (type u8 k2 n2 p2))
          ;; Block at bdnz (+org+ + 48) ends with conditional branch -> 2 static targets, 2 cells, NO probe
          (rec-lookup (+ +org+ 48))
          (let ((c3 *rec-cells*) (k3 *rec-blk-known*) (n3 *rec-blk-exit-n*) (p3 *rec-exit-probes*))
            (declare (type u32 c3) (type u8 k3 n3 p3))
            (unless (and (= (- c1 c0) 1) (= k1 1) (= n1 1) (= p1 0)
                         (= (- c2 c1) 2) (= k2 0) (= n2 0) (= p2 1)
                         (= (- c3 c2) 2) (= k3 0) (= n3 2) (= p3 0)
                         (= *rec-cells-once* 1))
              (setq bad (+ bad 1)))
            (host-write-string "classify: bl(cells=") (host-write-udec (- c1 c0))
            (host-write-string ",known=") (host-write-udec k1)
            (host-write-string ",probe=") (host-write-udec p1)
            (host-write-string ") blr(cells=") (host-write-udec (- c2 c1))
            (host-write-string ",n=") (host-write-udec n2)
            (host-write-string ",probe=") (host-write-udec p2)
            (host-write-string ") bdnz(cells=") (host-write-udec (- c3 c2))
            (host-write-string ",n=") (host-write-udec n3)
            (host-write-string ",probe=") (host-write-udec p3)
            (host-write-string ") once=") (host-write-udec *rec-cells-once*)
            (host-newline)))))

    ;; 2. Full differential + budget sweep on diamond, calls, and self-loop
    (setq bad (+ bad (lk-check-prog "diamond" *lk-diamond* 15)))
    (setq bad (+ bad (lk-check-prog "calls" *lk-calls* 13)))
    (setq bad (+ bad (lk-check-prog "selfloop" *lk-self* 8)))

    ;; 3. Cold self-loop pre-link check: enter directly at top (+org+ + 20) on cold cache
    (rec-reset)
    (lk-load *lk-self* 8)
    (lk-init *lk-b*)
    (setf (ppu-ctr *lk-b*) 500 (aref (ppu-gpr *lk-b*) 4) 1
          (ppu-pc *lk-b*) (+ +org+ 20) (ppu-npc *lk-b*) (+ +org+ 24))
    (let* ((e0 (rec-entered))
           (n (rec-run *lk-b* +none+ 200000))
           (ec (- (rec-entered) e0)))
      (declare (type u64 e0 ec) (type u32 n))
      ;; First entry compiles top, pre-links self-loop Way 0 -> top, runs all 500 iterations in 1 chain,
      ;; then exits once to compile done (illegal word) -> cold entered = 2 (never 3!)
      (unless (and (= ec 2) (= n 1501) (= (aref (ppu-gpr *lk-b*) 3) 125250))
        (setq bad (+ bad 1)))
      (host-write-string "cold-selfloop: insns ") (host-write-udec n)
      (host-write-string ", r3 ") (host-write-udec (aref (ppu-gpr *lk-b*) 3))
      (host-write-string ", cold-entered ") (host-write-udec ec)
      (host-newline))

    ;; 4. Pre-link reverse-edge attachment + rec-drop + rec-unlink-dropped
    (rec-reset)
    (setq *rec-unlinked* 0)
    (lk-load *lk-diamond* 15)
    (let* ((k0 +org+) (k1 (+ +org+ 24)) (k2 (+ +org+ 36))
           (s0 (rec-lookup k0)) (s1 (rec-lookup k1)) (s2 (rec-lookup k2))
           (ck (rec-new-cell))
           (cp (rec-new-cell-pair)))
      (declare (type u64 k0 k1 k2) (type u32 s0 s1 s2 ck cp) (ignorable s0))
      (rec-prelink-static ck 1 k1 0 1 1)
      (rec-prelink-static cp 2 k1 k2 2 1)
      (rec-drop k1)
      (rec-unlink-dropped)
      (let ((ok (and (= (aref *rec-cell-to* ck) 0)
                     (= (aref *rec-cell-to* cp) 0)
                     (= (aref *rec-cell-to* (+ cp 1)) (+ s2 1))
                     (= *rec-unlinked* 2))))
        (unless ok (setq bad (+ bad 1)))
        (host-write-string "prelink-unlink: unlinked ") (host-write-udec *rec-unlinked*)
        (host-write-string ", ck ") (host-write-udec (aref *rec-cell-to* ck))
        (host-write-string ", cp0 ") (host-write-udec (aref *rec-cell-to* cp))
        (host-write-string ", cp1-live ") (host-write-udec (if (= (aref *rec-cell-to* (+ cp 1)) (+ s2 1)) 1 0))
        (host-newline)
        (when (= s1 0) nil)))

    ;; 5. Code rewrite + rec-reset + re-run
    (rec-reset)
    (lk-load *lk-self-v2* 8)
    (lk-init *lk-a*)
    (lk-init *lk-b*)
    (let ((na (ppu-run *lk-a* +none+ 200000))
          (nb (rec-run *lk-b* +none+ 200000)))
      (declare (type u32 na nb))
      (unless (and (= na nb) (lk-same-p *lk-a* *lk-b*) (= *rec-cells-once* 1))
        (setq bad (+ bad 1)))
      (host-write-string "rewrite: r3 ") (host-write-udec (aref (ppu-gpr *lk-b*) 3))
      (host-write-string ", ") (host-write-string (if (and (= na nb) (lk-same-p *lk-a* *lk-b*)) "ok" "FAIL"))
      (host-newline))

    (if (= bad 0) 0 1)))

#-ctil (main)
