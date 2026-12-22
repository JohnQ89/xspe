;;;; guest-gcn.lisp - GCN (gfx7) guest decoder, descriptor fields, and scalar-walk semantics for core:grv lowering.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; GCN 2 (gfx7, src/isa/gcn, the PS4's shader ISA) as amdgrv.lisp reads an
;;;; instruction: its families mapped onto the shared AMD families (GCN-AFMT),
;;;; its literal, the fields that differ from RDNA (SMRD, VOP3's opcode and
;;;; clamp, MTBUF's and the V#'s formats, the T#'s sizes), and its semantics
;;;; for the lane emitter and the scalar walk (GCN-GRV-SEM-OPS), from AMD's
;;;; Sea Islands guide [AMDCI] chapter 13 and 8.1-8.2.

(in-package :isel)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *guest-gcn-loaded* t)
  (defparameter *gcn-amd-families*
    '(sop2 sopk sop1 sopc sopp smem vop2 vop1 vopc vop3a vop3b vintrp exp mubuf mtbuf mimg ds))
  (defun gcn-grv-sem-ops (fmts)
    "(index name width body) of every GCN opcode with semantics in a family of FMTS (lower-case strings)"
    (loop for o in (isa.gcn::gcn-op-list)
          for sem = (isa.gcn:find-gcn-sem (isa.gcn:gcno-name o))
          when (and sem (member (string-downcase (symbol-name (isa.gcn:gcno-format o))) fmts :test #'string=))
            collect (list (isa.gcn:gcno-index o) (isa.gcn:gcno-name o) (isa.gcn:gcns-width sem) (isa.gcn:gcns-body sem))))
  (defun gcn-grv-format-index (name)
    "the GCN format index of the shared family NAME (SMEM is GCN's SMRD), or nil"
    (let* ((n (if (string= (symbol-name name) "SMEM") "SMRD" (symbol-name name)))
           (f (find n isa.gcn::*gcn-formats* :key (lambda (f) (symbol-name (isa.gcn::gcnf-name f))) :test #'string=)))
      (and f (isa.gcn::gcnf-index f)))))

(defmacro gcn-gfmt (name)
  (or (position (if (string= (symbol-name name) "SMRD") "SMEM" (symbol-name name)) *gcn-amd-families*
                :key #'symbol-name :test #'string=)
      (error "no AMD family ~A" name)))

(defmacro define-gcn-afmt ()
  `(defun gcn-afmt (lo)
     "the shared family (GFMT) of the GCN instruction whose first dword is LO, 255 for none"
     (declare (type u32 lo))
     (case (isa.gcn::gcn-format-of lo)
       ,@(loop for f in *gcn-amd-families* for i from 0
               for g = (gcn-grv-format-index f)
               when g collect `(,g ,i))
       (otherwise 255))))
(define-gcn-afmt)

(defun gcn-literal-of (lo)
  "1 when the instruction whose first dword is LO carries a 32-bit literal after it"
  (declare (type u32 lo))
  (let ((f (gcn-afmt lo)) (s0 (ldb (byte 8 0) lo)) (s1 (ldb (byte 8 8) lo)) (v0 (ldb (byte 9 0) lo)))
    (cond ((or (= f (gcn-gfmt vop2)) (= f (gcn-gfmt vop1)) (= f (gcn-gfmt vopc)))
           (if (or (= v0 255)
                   (and (= f (gcn-gfmt vop2)) (or (= (ldb (byte 6 25) lo) 32) (= (ldb (byte 6 25) lo) 33))))
               1 0))
          ((or (= f (gcn-gfmt sop2)) (= f (gcn-gfmt sopc))) (if (or (= s0 255) (= s1 255)) 1 0))
          ((= f (gcn-gfmt sop1)) (if (= s0 255) 1 0))
          ((= f (gcn-gfmt smrd)) (if (and (= (ldb (byte 1 8) lo) 0) (= (ldb (byte 8 0) lo) 255)) 1 0))
          (t 0))))

(defun gcn-insn-dwords (lo)
  (declare (type u32 lo))
  (+ (isa.gcn:gcn-insn-size lo) (gcn-literal-of lo)))

(defun gcn-literal (at lo)
  "the literal of the instruction at AT whose first dword is LO, 0 for none"
  (declare (type u32 at lo))
  (if (= (gcn-literal-of lo) 1) (mem-read 32 (+ at (* 4 (isa.gcn:gcn-insn-size lo))) :le) 0))

;; SMRD [AMDCI] 13.4: OFFSET [7:0], IMM [8], SBASE [14:9] (even SGPR / 2), SDST [21:15], OP [26:22]
(defmacro gcn-smem-op (lo) `(ldb (byte 5 22) ,lo))
(defmacro gcn-smem-base (lo) `(* 2 (ldb (byte 6 9) ,lo)))
(defmacro gcn-smem-dst (lo) `(ldb (byte 7 15) ,lo))
(defun gcn-smem-offset (lo literal sgpr)
  "the byte offset of the SMRD LO: IMM's dwords, the literal (OFFSET 255), or the SGPR OFFSET names"
  (declare (type u32 lo literal) (type (simple-array (unsigned-byte 32) (128)) sgpr))
  (if (= (ldb (byte 1 8) lo) 1) (* 4 (ldb (byte 8 0) lo))
      (if (= (ldb (byte 8 0) lo) 255) literal (aref sgpr (ldb (byte 8 0) lo)))))

;; VOP3a/b [AMDCI] 13.3.3: VDST [7:0], ABS [10:8] (VOP3b: SDST [14:8]), CLAMP [11], OP [25:17]
(defmacro gcn-vop3-op (lo) `(ldb (byte 9 17) ,lo))
(defmacro gcn-vop3-clamp (lo) `(ldb (byte 1 11) ,lo))

;; MTBUF [AMDCI] 13.6: OP [18:16], DFMT [22:19], NFMT [25:23]; V# word 3 (8.1.5): NUM_FORMAT [14:12], DATA_FORMAT [18:15]
(defmacro gcn-mtbuf-op (lo hi) (declare (ignore hi)) `(ldb (byte 3 16) ,lo))
(defmacro gcn-mtbuf-fmt (lo) `(logior (ldb (byte 4 19) ,lo) (ash (ldb (byte 3 23) ,lo) 4)))
(defmacro gcn-vsharp-fmt (v3) `(logior (ldb (byte 4 15) ,v3) (ash (ldb (byte 3 12) ,v3) 4)))

(defun gcn-tsharp-size (sgpr r i)
  "the T# in SGPRs R..R+7's level 0 size I (0 width, 1 height, 2 depth or slices, 3 levels) [AMDCI] 8.2.5"
  (declare (type (simple-array (unsigned-byte 32) (128)) sgpr) (type u32 r i))
  (let ((t2 (aref sgpr (+ r 2))) (t3 (aref sgpr (+ r 3))) (t4 (aref sgpr (+ r 4))) (t5 (aref sgpr (+ r 5))))
    (declare (type u32 t2 t3 t4 t5))
    (let ((ty (ldb (byte 4 28) t3)))
      (case i
        (0 (+ 1 (ldb (byte 14 0) t2)))
        (1 (if (or (= ty 8) (= ty 12)) 1 (+ 1 (ldb (byte 14 14) t2))))
        (2 (cond ((= ty 10) (+ 1 (ldb (byte 13 0) t4)))
                 ((or (= ty 12) (= ty 13))
                  (+ 1 (- (ldb (byte 13 13) t5) (min (ldb (byte 13 13) t5) (ldb (byte 13 0) t5)))))
                 (t 1)))
        (otherwise (+ 1 (- (ldb (byte 4 16) t3) (min (ldb (byte 4 16) t3) (ldb (byte 4 12) t3)))))))))

(defmacro define-gcn-walk-salu ()
  `(define-amd-walk gw-salu "GCN-" :isa.gcn gcn-grv-sem-ops isa.gcn:gcn-alu-sem-p 1))

(defun gcn-decode* (lo hi) (declare (type u32 lo hi)) (isa.gcn:gcn-decode lo hi))
