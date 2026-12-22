;;;; trust.lisp - what a kept plan's proof trusts, from the proof's status to the note, the counts and the verdict's text.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; core's refusal.lisp: a proof in parts keeps what each part trusts, in either order; the note is a warning, not a
;;;; refusal, and reads back to the same names; a :lemma is proved, so it is no trust.
(in-package :core)

(let* ((*print-pretty* nil)
       (sum '(:proved :exact ("sum's error") :lemma "no NaN")) (odd '(:proved :exact ("round, to odd" "sum's error")))
       (relaxed '(:proved :assume :unsafe-rm->rne)) (bare '(:proved)) (no '(:refuted ((x . 1)))))
  (format t "two parts: ~S~%  ~S~%  ~S~%  ~S~%  ~S~%" (static-sides-proved sum bare) (static-sides-proved bare sum)
          (static-sides-proved sum odd) (static-sides-proved relaxed odd) (static-sides-proved odd no))
  (dolist (s (list sum odd relaxed bare no '(:unknown)))
    (format t "~S trusts ~S~%" s (proof-trusts s)))
  (let* ((notes (append (trust-note 'fmadds (proof-trusts odd)) (trust-note 'fadds (proof-trusts sum))
                        (trust-note 'add (proof-trusts bare))
                        '((divw "no covering of one") (fadds "partial: no covering of a case") (nop "warning: proved, 0 samples applied"))))
         (plans '((fmadds v) (fadds v) (add v) (nop v))))
    (dolist (n notes) (format t "~S names ~S~%" n (note-trusts n)))
    (format t "~A~%nothing trusted: ~S~%" (trust-summary notes) (trust-summary (cdddr notes)))
    (dolist (n '(fmadds fadds add divw nop)) (format t "~(~A~): ~A~%" n (plan-verdict n plans notes)))))
