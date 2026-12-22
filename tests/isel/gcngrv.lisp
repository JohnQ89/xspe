;;;; gcngrv.lisp - every GCN ALU opcode as the shader translator emits it and as the scalar walk runs it (isel_gcngrv)
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; tests/isa/gcn/vectors.lisp's rows go in as constant registers, so the nodes that amdgrv.lisp makes for the
;;;; opcode fold to constants, compared with the row's values (bodies.lisp holds the bodies to the same rows). The walk
;;;; (GW-SALU) runs each scalar opcode on the same rows. An opcode with no lowering is listed: the translator refuses
;;;; it by name. A lane has one bit of EXEC, so an EXEC row of 64 bits is the scalar opcodes' alone.

(in-package :isel)

(defun gt-pair (file n v)
  (setf (aref file n) (ag-c (ldb (byte 32 0) v)) (aref file (+ n 1)) (ag-c (ldb (byte 32 32) v))))
(defun gt-value (file n &optional wide)
  "register N (WIDE: and the one after it) of FILE, :open when its node is no constant"
  (flet ((at (n) (if (grv-const-p (aref file n)) (grv-imm-of (aref file n)) :open)))
    (let ((lo (at n)) (hi (if wide (at (+ n 1)) 0))) (if (or (eq lo :open) (eq hi :open)) :open (logior lo (ash hi 32))))))

(defun gt-words (f opcode simm)
  "the two dwords of format F's OPCODE: sources registers 0, 2 and 4 of the file, SDST 4 or VDST 6, carries to SGPR 20"
  (flet ((is (&rest names) (member f names :test #'string-equal)))
    (cond ((is "sop2") (values (logior (ash 2 30) (ash opcode 23) (ash 4 16) (ash 2 8)) 0))
          ((is "sop1") (values (logior (ash #x17D 23) (ash 4 16) (ash opcode 8)) 0))
          ((is "sopc") (values (logior (ash #x17E 23) (ash opcode 16) (ash 2 8)) 0))
          ((is "sopk") (values (logior (ash 11 28) (ash opcode 23) (ash 4 16) simm) 0))
          ((is "vop2") (values (logior (ash opcode 25) (ash 6 17) (ash 2 9) 256) 0))
          ((is "vop1") (values (logior (ash #x3F 25) (ash 6 17) (ash opcode 9) 256) 0))
          ((is "vopc") (values (logior (ash #x3E 25) (ash opcode 17) (ash 2 9) 256) 0))
          (t (values (logior (ash #x34 26) (ash opcode 17) (if (is "vop3b") (ash 20 8) 0) 6)
                     (logior 256 (ash 258 9) (ash 260 18)))))))

(defun gt-emit (o in)
  "opcode O's nodes on the row IN -> (d scc vcc exec), or nil when the translator has no lowering of it"
  (destructuring-bind (s0 s1 s2 d scc vcc exec k lane) in
    (declare (ignore lane))
    (let* ((f (symbol-name (isa.gcn:gcno-format o))) (scalar (char-equal (char f 0) #\s)) (x (make-gcn-xl))
           (name (string-downcase (symbol-name (isa.gcn:gcno-name o)))))
      (multiple-value-bind (lo hi) (gt-words f (isa.gcn:gcno-opcode o) (ldb (byte 16 0) s1))
        (grv-reset)
        (setf (gx-lo x) lo (gx-hi x) hi (gx-fmt x) (gcn-afmt lo) (gx-literal x) (ldb (byte 32 0) k) (gx-isa x) +amd-gfx7+)
        (loop for (n v) in `((0 ,s0) (2 ,s1) (4 ,d) (20 0) (106 ,vcc) (126 ,(if (search "saveexec" name) exec 1)))
              do (gt-pair *ag-sgpr* n v))
        (loop for (n v) in `((0 ,s0) (2 ,s1) (4 ,s2) (6 ,d)) do (gt-pair *ag-vgpr* n v))
        (setq *ag-scc* (ag-bconst scc))
        (unless (= (gcngrv-lane x (isa.gcn:gcno-index o)) 0)
          (list (cond (scalar (gt-value *ag-sgpr* 4 (not (gt-word-p name))))
                      ((string-equal f "vopc") (gt-value *ag-sgpr* 106))
                      (t (gt-value *ag-vgpr* 6 (not (gt-word-p name)))))
                (if (grv-const-p *ag-scc*) (grv-imm-of *ag-scc*) :open)
                (gt-value *ag-sgpr* (if (string-equal f "vop3b") 20 106))
                (gt-value *ag-sgpr* 126 scalar)))))))

(defun gt-word-p (name)
  "is NAME's result a register of 32 bits?"
  (or (not (search "64" name)) (search "_i32_" name) (search "_u32_b64" name) (search "v_cmp" name)))

(defun gt-walk (o in)
  "the scalar opcode O run by the walk on the row IN -> (d scc nil exec), or nil"
  (destructuring-bind (s0 s1 s2 d scc vcc exec k lane) in
    (declare (ignore s2 k lane))
    (let* ((w (make-gcn-walk)) (g (gw-sgpr w)) (lo (lambda (v) (ldb (byte 32 0) v))) (hi (lambda (v) (ldb (byte 32 32) v))))
      (setf (gw-scc w) scc (aref g 106) vcc (aref g 4) (funcall lo d) (aref g 5) (funcall hi d)
            (aref g 126) (funcall lo exec) (aref g 127) (funcall hi exec))
      (unless (= (gw-salu w (isa.gcn:gcno-index o)
                          (gt-words (symbol-name (isa.gcn:gcno-format o)) (isa.gcn:gcno-opcode o) (ldb (byte 16 0) s1))
                          (funcall lo s0) (funcall lo s1) (funcall hi s0) (funcall hi s1) 4 (funcall lo d) (funcall hi d))
                 0)
        (list (logior (aref g 4) (if (gt-word-p (string-downcase (symbol-name (isa.gcn:gcno-name o)))) 0 (ash (aref g 5) 32)))
              (gw-scc w) nil (logior (aref g 126) (ash (aref g 127) 32)))))))

(defun gt-inexact-p (name in want)
  "is the row IN of NAME outside what the translator keeps: V_LDEXP_F32 of a subnormal or to one (AG-LDEXP)?"
  (and (string= name "v_ldexp_f32") (or (fsubnormal-p :f32 (first in)) (fsubnormal-p :f32 (first want)))))

(defconstant +gt-rows+ 12 "the rows of a signature run here, its first ones (bodies.lisp runs all)")
(defun gt-run (what fn scalar-only)
  (let ((bad 0) (rows 0) (ops 0) (refused nil))
    (dolist (want isa.gcn::*gcn-wants*)
      (destructuring-bind (op sig &key d scc vcc exec) want
        (let* ((name (string-downcase (symbol-name op)))
               (o (find op (isa.gcn::gcn-op-list) :key #'isa.gcn:gcno-name))
               (scalar (char-equal (char (symbol-name (isa.gcn:gcno-format o)) 0) #\s)) (wrong 0) (first nil) (n 0))
          (when (or scalar (not scalar-only))
            (flet ((at (w i) (cond ((null w) nil) ((listp w) (nth i w)) ((logbitp i w) 1) (t 0))))
              (loop for row in (rest (assoc sig isa.gcn::*gcn-rows*)) repeat +gt-rows+ do
                (let* ((in (loop for i below 9 collect (or (nth i row) 0)))
                       (exp (list (at d n) (at scc n) (at vcc n) (at exec n))) (got (funcall fn o in)))
                  (incf n)
                  (cond ((null got) (pushnew name refused :test #'string=))
                        ((gt-inexact-p name in exp))
                        (t (incf rows)
                           (unless (every (lambda (e g) (or (null e) (eql e g))) exp got)
                             (when (= wrong 0) (setq first (list in exp got)))
                             (incf wrong)))))))
            (incf ops)
            (when (> wrong 0)
              (incf bad)
              (format t "~A ~A: ~D of ~D rows, first (~{~X~^ ~}) should give (~{~X~^ ~}) and gives (~{~X~^ ~})~%"
                      what name wrong n (first first) (second first) (third first)))))))
    (format t "~A: ~D opcodes, ~D rows, ~D opcodes wrong; ~D refused by name:~{ ~A~}~%" what ops rows bad (length refused)
            (reverse refused))))

;; S_MOV_B64 with EXEC its destination: the walk leaves D's value there, not the EXEC it began with
(let ((w (make-gcn-walk)) (o (find 'isa.gcn::s_mov_b64 (isa.gcn::gcn-op-list) :key #'isa.gcn:gcno-name)))
  (setf (aref (gw-sgpr w) 126) 1)
  (gw-salu w (isa.gcn:gcno-index o) 0 5 0 7 0 126 1 0)
  (format t "s_mov_b64 exec: ~X ~X~%" (aref (gw-sgpr w) 126) (aref (gw-sgpr w) 127)))

(gt-run "emitted" #'gt-emit nil)
(gt-run "walked" #'gt-walk t)
