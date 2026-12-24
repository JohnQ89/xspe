;;;; prices.lisp - what each instruction of the raw AMD host's plans costs on two chips (rdna_prices).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; navi22, then Van Gogh: the units, and where they are from (RDNA-OP-PRICE): the chip's own row, or the kind of
;;;; operation whose class is priced. The last line names those taken for a simple integer operation (:alu), which is
;;;; also where an operator that core's rule does not know would fall.

(in-package :isel)
(let ((ops (remove-duplicates (append (mapcar #'first *rdna-grv-tile-specs*)
                                      (loop for (nil . ops) in isa.rdna:*rdna-grv-own-ops* append ops)
                                      (list "v_mov_b32"))
                              :test #'string= :from-end t))
      (simple nil))
  (dolist (op ops)
    (format t "~A:" op)
    (dolist (m '("navi22-rdna" "vangogh-rdna"))
      (multiple-value-bind (units from) (isa.rdna:rdna-op-price op m)
        (when (eq from :alu) (pushnew op simple :test #'string=))
        (format t " ~D (~(~A~))" units from)))
    (terpri))
  (format t "~D instructions; by the class of a simple integer operation:~{ ~A~}~%"
          (length ops) (reverse simple)))
