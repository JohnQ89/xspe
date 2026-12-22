;;;; run.lisp - insns.lisp's main under ctil --eval; then each DEFINSN's own function against the executor that takes parts.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A tool runs an instruction as its function on the whole word (the prover's samples do); the machine runs
;;;; the executor on the address and the value (DEFINE-EXECUTOR's :parts). Both must leave the same state: for
;;;; each instruction 16 pseudo-random words, on two machines that start each round as the last left them.

(in-package :isa.gs)
#+ctil (main)

(defvar *seed* 1)
(defun bits64 () (setq *seed* (ldb (byte 64 0) (+ (* *seed* 6364136223846793005) 1442695040888963407))) (logxor *seed* (ash *seed* -33)))

(defun state (g)
  "every register DEFREGS declares, and the counts of what was set off"
  (append (loop for f in '(gsm-reg gsm-priv gsm-vx gsm-vy gsm-vz gsm-vc gsm-vq gsm-vs gsm-vt gsm-vu gsm-vv gsm-vf)
                collect (coerce (funcall f g) 'list))
          (loop for f in '(gsm-vn gsm-vstrip gsm-cur-c gsm-cur-q gsm-cur-s gsm-cur-t gsm-cur-u gsm-cur-v gsm-cur-f
                           gsm-packed-q gsm-xfer-dir gsm-xfer-x gsm-xfer-y gsm-xfer-acc gsm-xfer-bits gsm-xfer-there
                           gsm-cbp0 gsm-cbp1 gsm-clut-loads gsm-draws gsm-xfers gsm-events gsm-unknown)
                collect (funcall f g))))
(defun tag-state (f) (loop for r in '(gif-active gif-nloop gif-flg gif-nreg gif-regs gif-ri gif-eop gif-pre gif-prim gif-tags)
                           collect (funcall r f)))

(defun agree (isa parts executor a b state)
  "do ISA's instructions leave the same STATE on A by EXECUTOR and on B by their own functions?"
  (let ((bits (isa-word-bits (find-isa isa))) (differ nil) (n 0))
    (dolist (i (isa-insn-list isa))
      (dotimes (k 16)
        (let ((word (logior (insn-match i) (logandc2 (ldb (byte bits 0) (logior (bits64) (ash (bits64) 64) (ash (bits64) 128)))
                                                     (insn-mask i)))))
          ;; a local to local copy and its reads are the reference's memory work, of any size: small ones here
          (when (eq isa 'gs)
            (setf (aref (gsm-reg a) #x52) (word 2 2) (aref (gsm-reg b) #x52) (word 2 2)))
          (apply executor a (let ((at bits)) (loop for w in parts collect (ldb (byte w (decf at w)) word))))
          (funcall (insn-fn i) b word)
          (incf n)
          (unless (equal (funcall state a) (funcall state b)) (pushnew (insn-name i) differ)))))
    (format t "~(~A~): ~D instructions, ~D words: ~:[~(~S~) differ~;the same states~]~%"
            isa (length (isa-insn-list isa)) n (null differ) differ)))

(let ((a (make-gsm)) (b (make-gsm)))
  (gs-reset a) (gs-reset b)
  (agree 'gs '(8 64) #'gs-write a b #'state)
  (agree 'gif-packed '(8 64 64) #'gif-packed a b #'state)
  (agree 'gs-priv '(8 64) #'gs-priv-put a b #'state))
(agree 'gif '(64 64) #'gif-take-tag (make-gif) (make-gif) #'tag-state)

;; the listing of a command, from its encoding
(format t "~A~%~A~%" (isa-listing 'gs (logior (ash #x47 64) #x5000B)) (isa-listing 'gs-priv (ash 16 64)))
