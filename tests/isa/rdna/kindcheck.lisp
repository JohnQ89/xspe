;;;; kindcheck.lisp - src/lib/amdsrc.lisp's kinds of every scalar and vector ALU opcode's sources against AMD's own table.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; After kinds.lisp (from AMD's machine-readable files), the RDNA table of a model and GCN's. AMD has no such file for gfx7:
;;;; its opcodes are held against RDNA 1's of the same name, a binary16 source being read as 32 bits there (no half
;;;; constants, [AMDCI] Table 6.1), and those with no namesake are counted, the ones with a 64-bit source by name.

(in-package :isa.rdna)

(defun kind-name (name width i gfx7)
  (nth (lib.amdsrc:amd-src-kind name width i gfx7) '("b64" "f64" "i64" "32" "f16")))

(defun kind-check (what ops gfx7)
  "OPS: (name width alu-p) of WHAT's opcodes, those with semantics; ALU-P: a lane or the scalar unit computes it alone"
  (let ((opcodes 0) (sources 0) (wrong 0) (alone 0) (alone64 nil))
    (dolist (o ops)
      (destructuring-bind (name width alu-p) o
        (let ((amd (first (find-if (lambda (g) (member name (rest g) :test #'string=)) *amd-kinds*))))
          (if (null amd)
              (progn (incf alone)
                     (when (and alu-p (notevery (lambda (i) (string= (kind-name name width i gfx7) "32")) '(0 1)))
                       (push name alone64)))
              (progn (incf opcodes)
                     (loop for a in amd for i from 0
                           unless (string= a "-")
                             ;; a carry or condition mask, S2 of a 32-bit opcode, is no operand of a kind: the readers take
                             ;; the wave's bits. A constant of two packed halves is a binary16 in the low one
                             unless (and (= i 2) (= width 32) (string= a "b64"))
                             do (let ((want (cond ((and (= gfx7 1) (search "f16" a)) "32") ((string= a "2f16") "f16") (t a)))
                                      (got (kind-name name width i gfx7)))
                                  (incf sources)
                                  (unless (string= want got)
                                    (incf wrong) (format t "~A S~D: ~A, AMD has ~A~%" name i got want)))))))))
    (format t "~A: ~D sources of ~D opcodes, ~D wrong; ~D not in AMD's file, of them computed with a 64-bit source:~{ ~A~}~%"
            what sources opcodes wrong alone (sort alone64 #'string<))
    wrong))

(flet ((alu-p (name) (or (eql 0 (search "s_" name)) (eql 0 (search "v_" name)))))
  (let ((wrong (+ (kind-check "RDNA" (loop for (n) in (rdna-encodings) for name = (string-downcase (symbol-name n))
                                           for s = (find-rdna-sem n)
                                           when (and s (alu-p name)) collect (list name (rdnas-width s) (rdna-alu-sem-p (rdnas-body s))))
                              0)
                  (kind-check "GCN" (let ((seen nil))
                                      (dolist (o (isa.gcn:gcn-op-list) (reverse seen))
                                        (let ((name (string-downcase (symbol-name (isa.gcn:gcno-name o))))
                                              (s (isa.gcn:find-gcn-sem (isa.gcn:gcno-name o))))
                                          (when (and s (alu-p name))
                                            (pushnew (list name (isa.gcn:gcns-width s)
                                                           (isa.gcn:gcn-alu-sem-p (isa.gcn:gcns-body s)))
                                                     seen :key #'first :test #'string=)))))
                              1))))
    (unless (= wrong 0) (error "~D sources differ from AMD's table" wrong))))
