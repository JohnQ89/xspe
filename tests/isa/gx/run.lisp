;;;; run.lisp - insns.lisp's main under ctil --eval; then each DEFINSN's own function against the executor that takes parts.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A tool runs an instruction as its function on the whole word (the prover's samples do); the machine runs
;;;; the executors, on the word in parts (DEFINE-EXECUTOR's :parts). Both must leave the same state: for each
;;;; instruction 8 pseudo-random words, on two machines that start each round as the last left them.

(in-package :isa.gx)
#+ctil (main)

(defvar *seed* 1)
(defun bits64 () (setq *seed* (ldb (byte 64 0) (+ (* *seed* 6364136223846793005) 1442695040888963407))) (logxor *seed* (ash *seed* -33)))

(defun state (g)
  "every register DEFREGS declares, and the counts of what was set off"
  (append (loop for f in '(fl-cp fl-xf fl-xr fl-bp fl-kreg) collect (coerce (funcall f g) 'list))
          (loop for f in '(fl-bp-mask fl-state fl-need fl-have fl-args fl-xf-addr fl-xf-left fl-prim fl-vat fl-vtx-left
                           fl-vtx-size fl-vtx-n fl-finish fl-token fl-token-int fl-draws fl-copies fl-vertices)
                collect (funcall f g))
          (loop for i below +gap-count+ collect (gx-gap-count g i))))

(defun shorter (name word)
  "WORD with a length that takes no hours: 15 bytes of a list, 255 vertices of a draw, 7 lines of a TLUT"
  (cond ((string= name "CALL_DL") (logandc2 word #xFFFFFFF0))
        ((string= name "DRAW") (logandc2 word #xFF00))
        ((string= name "TLUT_LOAD") (logandc2 word #x1FE000))
        (t word)))

(defun agree (isa parts executor a b)
  "do ISA's instructions leave the same state on A by EXECUTOR and on B by their own functions?"
  (let ((bits (isa-word-bits (find-isa isa))) (differ nil) (n 0))
    (dolist (i (isa-insn-list isa))
      (dotimes (k 8)
        (let ((word (shorter (insn-name i)
                             (logior (insn-match i) (logandc2 (ldb (byte bits 0) (logior (bits64) (ash (bits64) 64)))
                                                              (insn-mask i))))))
          (apply executor a (let ((at bits)) (loop for w in parts collect (ldb (byte w (decf at w)) word))))
          (funcall (insn-fn i) b word)
          (incf n)
          (unless (equal (state a) (state b)) (pushnew (insn-name i) differ)))))
    (format t "~(~A~): ~D instructions, ~D words: ~:[~(~S~) differ~;the same states~]~%"
            isa (length (isa-insn-list isa)) n (null differ) differ)))

(let ((a (make-flipper)) (b (make-flipper)))
  (gx-reset a) (gx-reset b)
  (agree 'gx-bp '(32) #'gx-bp-put a b)
  (agree 'gx-cp '(8 32) #'gx-cp-put a b)
  (agree 'gx-xf '(16 32) #'gx-xf-put a b)
  (agree 'gx '(8 64) #'gx-command a b))

;; the listing of a command, from its encoding
(format t "~A~%~A~%~A~%" (isa-listing 'gx (logior (ash #x90 64) 3)) (isa-listing 'gx-bp #x4100021D)
        (isa-listing 'gx-xf (logior (ash #x1043 32) #x280)))
