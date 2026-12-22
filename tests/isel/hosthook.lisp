;;;; hosthook.lisp - a host whose tiles take a constant only through a unify hook names one (tile.lisp, :unify-hook).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A tile's field can stand in its body in a form no guest's constant has: a shift to the right counts by (- sh),
;;;; and the expression by -3. Without a hook that makes the two one (INSN-UNIFY-HOOK, host.lisp) the tile is in the
;;;; table and never matches, and nothing says so: the instruction that needs it has no plan. So each tile with an
;;;; immediate field is matched against its own body with 3 in each field. One that fails, and matches under the
;;;; DEFINSN hosts' hook, is refused where its host names no hook. (One that fails under both is counted alone:
;;;; SIMP may give its body another form.) The PowerPC's table without its hook is the case that must be found.

(in-package :isel)

(defun immediate-kind-p (kind) (and (consp kind) (member (car kind) '(:field :imm))))

(defun own-instance (tile)
  "TILE's body with 3 in each immediate field and a register for every other operand, nil for a tile with none"
  (let ((fields (loop for p in (getf tile :params) for k in (getf tile :okinds) when (immediate-kind-p k) collect p)))
    (and fields (simp (sublis (loop for p in (getf tile :params) collect (cons p (if (member p fields) 3 (list :reg p))))
                              (getf tile :body))))))

(defun hook-check (name host)
  "say HOST's tiles with an immediate and those only the DEFINSN hosts' hook matches -> those, where HOST has none"
  (with-isel-host (host)
    (let ((n 0) (other 0) (lost nil))
      (dolist (tile (funcall *tile-source*))
        (let ((x (own-instance tile)))
          (when x
            (incf n)
            (when (eq (tile-match tile x) :fail)
              (if (eq (let ((*unify-hook* (insn-unify-hook 64))) (tile-match tile x)) :fail)
                  (incf other)
                  (push (getf tile :op) lost))))))
      (format t "~(~A~): ~A, ~D tiles with an immediate; not matched: ~D under either hook, ~D without the DEFINSN hosts'~{ ~(~S~)~}~%"
              name (if (getf host :unify-hook) "a hook of its own" "no hook") n other (length lost)
              (loop for op in (reverse lost) repeat 6 collect op))
      (and (null (getf host :unify-hook)) lost))))

(let ((*print-pretty* nil) (refused nil))
  (dolist (e (sort (copy-list *isel-hosts*) #'string< :key #'car))
    (when (hook-check (car e) (cdr e)) (push (car e) refused)))
  (let ((ppc (cdr (assoc :ppc *isel-hosts*))))
    (when (and ppc (null (hook-check "ppc without its hook" (list* :unify-hook nil ppc))))
      (error "the PowerPC's table without its hook was not found")))
  (when refused (error "hosts that need a :unify-hook and name none: ~{~(~A~)~^ ~}" (reverse refused)))
  (format t "every host whose tiles need a hook names one~%"))
