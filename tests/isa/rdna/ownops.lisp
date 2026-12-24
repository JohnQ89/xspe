;;;; ownops.lisp - the kinds that grvrdna.lisp lowers by hand are priced by the instructions that they write (rdna_ownops).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Each kind of ISA.RDNA's *RDNA-GRV-OWN-OPS* is compiled on values from memory; its words are decoded and held
;;;; against the list that its price is the sum of.

(in-package :isel)

(defun oo-u32 (v) (grv-make (grv-kind "const") +grv-u32+ v 0 0 0 0))
(defun oo-load (s a) (grv-make (grv-kind "load") +grv-u32+ 0 s a 0 2))
(defun oo-store (s a v) (grv-make (grv-kind "store") +grv-state+ 0 s a v 3))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *oo-args*
    '((:u32 (a) "popcnt" "clz" "fsin" "fcos" "ffract" "f2h" "fquant16" "fpack-unorm8" "funpack-unorm8")
      (:u32 (a b) "fdiv" "fmin2" "fmax2" "fpow")
      (:u32 (w) "trunc64" "hi64")
      (:u64 (a) "zext64" "sext64")
      (:u64 (a b) "pack64")
      (:u64 (w) "not64")
      (:u64 (w v) "add64" "sub64" "mul64" "and64" "or64" "xor64")
      (:u64 (w a) "shl64" "shr64" "asr64")
      (:u64 (p w v) "select64")
      (:bool (w v) "eq64" "ne64" "ult64" "ule64" "slt64" "sle64"))
    "((result arguments kind ...) ...): a and b are words from memory, w and v 64-bit values, p a bool"))

(defmacro oo-program (kind args result)
  "compile a graph that stores KIND of ARGS, then the arguments, which so stay in their registers -> its dwords or 0"
  `(progn
     (setq *grv-group-log2* 5)
     (grv-reset)
     (let* ((s (grv-make (grv-kind "state0") +grv-state+ 0 0 0 0 0))
            (off (grv "shl" (grv-make (grv-kind "local-id") +grv-u32+ 0 0 0 0 0) (oo-u32 2)))
            (a (oo-load s (grv "add" off (oo-u32 128))))
            (b (oo-load s (grv "add" off (oo-u32 256))))
            (c (oo-load s (grv "add" off (oo-u32 384))))
            (d (oo-load s (grv "add" off (oo-u32 512))))
            (w (grv "add64" (grv "pack64" a b) (grv "pack64" c d)))
            (v (grv "sub64" (grv "pack64" c a) (grv "pack64" d b)))
            (p (grv "ult" a c))
            (x (grv ,kind ,@args))
            (at 1024))
       (dolist (word (list ,(ecase result
                              (:u32 'x)
                              (:u64 '(grv "trunc64" (grv "add64" x v)))
                              (:bool '(grv "select" x a b)))
                           a b (grv "trunc64" w) (grv "hi64" w) (grv "trunc64" v) (grv "hi64" v) (grv "select" p b a)))
         (setq s (oo-store s (grv "add" off (oo-u32 at)) word))
         (incf at 128))
       (grv-root s)
       (grvrdna-compile))))

(defun oo-node (k)
  "the first node of kind K that has a register"
  (dotimes (x *grv-n*)
    (when (and (= (aref *grv-kind* x) k) (/= (aref *rd-reg* x) 0)) (return x))))

(defun oo-names (from to)
  "the names of the instructions in dwords FROM to TO of the program"
  (let ((names nil))
    (loop while (< from to)
          do (let* ((lo (aref *rd-code* from))
                    (hi (if (< (+ from 1) to) (aref *rd-code* (+ from 1)) 0))
                    (op (isa.rdna:rdna-decode lo hi)))
               (push (if (< op 0) "?" (string-downcase (string (first (nth op (isa.rdna::rdna-encodings)))))) names)
               (incf from (max 1 (isa.rdna:rdna-insn-dwords lo hi)))))
    (reverse names)))

(defun oo-check (kind k ndw)
  "KIND's emitter, called once more for its node, writes its instructions alone after the program
   -> 1 when they are not those that it is priced by"
  (let ((x (and (/= ndw 0) (oo-node k))) (from *rd-pc*)
        (ops (rest (assoc kind isa.rdna:*rdna-grv-own-ops* :test #'string=))))
    (when (null x)
      (format t "~A: not compiled, why ~D~%" kind *grvrdna-why*)
      (return-from oo-check 1))
    (when (= (rd-emit-own32 x k) 0) (rd-emit-wide x k))
    (let ((got (oo-names from *rd-pc*)))
      (when (equal (sort (copy-list got) #'string<) (sort (copy-list ops) #'string<)) (return-from oo-check 0))
      (format t "~A: writes~{ ~A~}, priced as~{ ~A~}~%" kind got ops)
      1)))

(defmacro oo-run ()
  `(let ((wrong 0))
     ,@(loop for (result args . kinds) in *oo-args*
             append (loop for kind in kinds
                          collect `(incf wrong (oo-check ,kind (grv-kind ,kind) (oo-program ,kind ,args ,result)))))
     (dolist (e isa.rdna:*rdna-grv-own-ops*)
       (unless (find-if (lambda (row) (member (first e) (cddr row) :test #'string=)) *oo-args*)
         (format t "~A: no arguments given~%" (first e))
         (incf wrong)))
     (format t "~D kinds lowered by hand, ~D priced by other instructions than they write~%"
             (length isa.rdna:*rdna-grv-own-ops*) wrong)))

(oo-run)
