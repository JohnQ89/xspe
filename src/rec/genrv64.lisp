;;;; genrv64.lisp - emitters made from isel plans, at build time: RV64 DEFINSN forms.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The host layer of gen.lisp for RV64 (src/isel/rv64.lisp automatic DEFINSN
;;;; tiles via host.lisp, emitrv64.lisp runtime). Every RV64 instruction is a
;;;; pure three-address form with no condition flags and no tied operands.

(in-package :rec)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *rv64-tile-table* nil "cached hash table: tile op -> tile plist")

  (defun tile-of (op)
    "the RV64 DEFINSN tile OP (derived from src/isa/rv64 via isel:insn-tiles)"
    (unless *rv64-tile-table*
      (let ((ht (make-hash-table :test 'equal)))
        (dolist (tl (isel:insn-tiles 'isa.rv64::rv64))
          (setf (gethash (getf tl :op) ht) tl))
        (setq *rv64-tile-table* ht)))
    (gethash op *rv64-tile-table*))

  (define-rec-gen-defaults)
  (defun copy-units (kind) (if (eq kind :i64) 1 0))

  (defparameter *rv64-mem-insns*
    '("LB" "LH" "LW" "LBU" "LHU" "LWU" "LD" "SB" "SH" "SW" "SD")
    "RV64 load/store instructions whose rs1 operand addresses guest memory ([membase + rs1])")

  (defun rv64-mem-insn-p (insn-name)
    (and (symbolp insn-name) (member (symbol-name insn-name) *rv64-mem-insns* :test #'string=)))

  (defun rv64-emit-insn-form (tile rd vals)
    "build the runtime form(s) emitting RV64 DEFINSN tile TILE into RD (nil for a store) with operand VALS"
    (let* ((insn-name (or (getf tile :insn) (getf tile :op)))
           (params (getf tile :params))
           (fixed (getf tile :fixed))
           (mem-p (rv64-mem-insn-p insn-name))
           (pre nil)
           (fields nil))
      (when rd (setq fields (list :rd rd)))
      ;; Add fixed fields (zero-alias specializations); if a memory op fixes rs1=0, base is membase directly
      (dolist (fv fixed)
        (let ((fname (symbol-name (car fv))) (val (cdr fv)))
          (if (and mem-p (string= fname "RS1") (eql val 0))
              (setq fields (append fields (list :rs1 '(rec-reg :membase))))
              (setq fields (append fields (list (rec-field-key (car fv)) val))))))
      ;; Add dynamic operand fields; for memory ops, offset rs1 by membase in +rv64-ip0+
      (loop for p in params for v in vals
            do (if (and mem-p (string= (symbol-name p) "RS1"))
                   (progn
                     (push `(rec-rv64 (rv64w add :rd +rv64-ip0+ :rs1 (rec-reg :membase) :rs2 ,v)) pre)
                     (setq fields (append fields (list :rs1 '+rv64-ip0+))))
                   (setq fields (append fields (list (rec-field-key p) v)))))
      (if pre
          `(progn ,@(nreverse pre) (rec-rv64 (rv64w ,insn-name ,@fields)))
          `(rec-rv64 (rv64w ,insn-name ,@fields)))))

  (defun gen-rv64-op (p kind want new-var emit operands node const-slot)
    "RV64 :op emitter callback for GEN-PLAN-CORE"
    (declare (ignore kind node const-slot))
    (labels ((free-operands (args okinds keep)
               (loop for a in args for k in okinds
                     when (eq k :i64) do (funcall emit `(rec-temp-free ,a ,keep))))
             (mem-node (space-p)
               (destructuring-bind ((m what w) rkind okinds &rest children) (cdr p)
                 (declare (ignore m rkind children))
                 (let ((args (funcall operands p))
                       (fn (if space-p 'rec-rv64-space 'rec-rv64-mem)))
                   (if (eq what :load)
                       (let ((r (funcall new-var 'u8)))
                         (funcall emit `(setq ,r (rec-dest ,want 255 255 255)))
                         (funcall emit `(,fn 1 ,w ,r ,(first args)))
                         (free-operands args okinds r)
                         r)
                       (progn
                         (funcall emit `(,fn 0 ,w ,(first args) ,(second args)))
                         (when space-p
                           (funcall emit `(rec-space-stored ,(second args) ,(floor w 8))))
                         (free-operands args okinds 255)
                         nil)))))
             (form-node ()
               (let* ((op (second p))
                      (tile (or (tile-of op) (error "genrv64: no RV64 tile for ~S" op)))
                      (rkind (third p))
                      (okinds (fourth p))
                      (args (funcall operands p)))
                 (if (eq rkind :effect)
                     (progn
                       (funcall emit (rv64-emit-insn-form tile nil args))
                       (free-operands args okinds 255)
                       nil)
                     (let ((r (funcall new-var 'u8)))
                       (funcall emit `(setq ,r (rec-dest ,want 255 255 255)))
                       (funcall emit (rv64-emit-insn-form tile r args))
                       (free-operands args okinds r)
                       r)))))
      (cond
        ((and (consp (second p)) (eq (car (second p)) :mem)) (mem-node nil))
        ((and (consp (second p)) (eq (car (second p)) :smem)) (mem-node t))
        ((tile-of (second p)) (form-node))
        (t (error "genrv64: no emitter for plan node ~S" (second p))))))

  (defun gen-plan (plan kind want &optional share path)
    "-> (values forms result-var vars) emitting PLAN on RV64"
    (gen-plan-core plan kind want share path #'gen-rv64-op :share-kinds '(:i64))))
