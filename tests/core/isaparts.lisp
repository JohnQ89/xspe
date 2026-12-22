;;;; isaparts.lisp - an ISA of register writes: the executor that takes its word in parts, against the whole word's.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; VC's instruction word has 72 bits, an address (8) above a value (64). The states wanted are worked out by
;;;; hand from the encodings: a field at the value's top and one at its bottom, one in the address, the value
;;;; read whole, an address its encoding excludes, one that no encoding has. The executor of the whole word
;;;; (DEFINE-EXECUTOR without :PARTS) runs the same words and must leave the same states. What the parts cannot
;;;; give is refused: tests/reject/partwhole.lisp, partfield.lisp.
;;;;
;;;; Then what a table of registers is written with: an encoding from a layout (FIELDS-ENCODING), a field of a
;;;; register's value by its name (INSN-FIELD-BYTE), and semantics that instructions share (DEFSEMANTICS), which a
;;;; tool reads in the body's place.

(in-package :core)

(defstruct (vc (:conc-name vc-))
  (r (make-array 4 :element-type '(unsigned-byte 64) :initial-element 0) :type (simple-array (unsigned-byte 64) (4)))
  (n 0 :type (unsigned-byte 8))
  (lost 0 :type (unsigned-byte 64)))

(defisa vc :width 8 :word 72 :state vc)
(defregs vc (r :count 4 :width 64) (n :width 8))

(definsn vc cut "00000001 hi:4 ----------------------------------------------------- --- - lo:3"
  (set-reg r 0 hi)
  (set-reg r 1 lo))
(definsn vc keep "0000001 which:1 ----------------------------------------------------------------"
  (set-reg r (+ 2 which) (ldb (byte 64 0) insn)))
(definsn vc count "0001 at:4!1111 ------------------------------------------------------ by:10"
  (set-reg n (wrap 8 (+ (reg n) at by))))

;; a body's own variables with the parts' names do not take the parts' place in what it reads of INSN
(definsn vc own "00000101 -------------------------------------------------------- by:8"
  (let ((value 7) (addr 0))
    (set-reg n (+ value addr (ldb (byte 8 0) insn)))))

(defun vc-parts-illegal (cpu addr value)
  (declare (type vc cpu) (type (unsigned-byte 8) addr) (type (unsigned-byte 64) value))
  (setf (vc-lost cpu) (logxor value addr))
  nil)
(defun vc-illegal (cpu insn)
  (declare (type vc cpu) (type (unsigned-byte 72) insn))
  (setf (vc-lost cpu) (logxor (ldb (byte 64 0) insn) (ldb (byte 8 64) insn)))
  nil)

(define-executor vc-write vc :illegal vc-parts-illegal :parts ((addr 8) (value 64)))
(define-executor vc-execute vc :illegal vc-illegal)

(defun vc-state (cpu) (list (coerce (vc-r cpu) 'list) (vc-n cpu) (vc-lost cpu)))

(let ((a (make-vc)) (b (make-vc)))
  (dolist (c '((#x01 #xA000000000000005 "cut: the top 4 bits and the low 3" ((10 5 0 0) 0 0))
               (#x03 #xFEDCBA9876543210 "keep 1: the value whole" ((10 5 0 #xFEDCBA9876543210) 0 0))
               (#x02 #x8000000000000001 "keep 0" ((10 5 #x8000000000000001 #xFEDCBA9876543210) 0 0))
               (#x1E #xFFFFFFFFFFFFFC07 "count: 14 + 7, the bits above 10 unread"
                ((10 5 #x8000000000000001 #xFEDCBA9876543210) 21 0))
               (#x10 #x3FF "count: 21 + 1023 in 8 bits" ((10 5 #x8000000000000001 #xFEDCBA9876543210) 20 0))
               (#x05 #x20 "own: 7 + #x20" ((10 5 #x8000000000000001 #xFEDCBA9876543210) 39 0))
               (#x1F #x100 "excluded: #x100 xor #x1F" ((10 5 #x8000000000000001 #xFEDCBA9876543210) 39 #x11F))
               (#x81 #x1 "no encoding: 1 xor #x81" ((10 5 #x8000000000000001 #xFEDCBA9876543210) 39 #x80))))
    (destructuring-bind (addr value text want) c
      (vc-write a addr value)
      (vc-execute b (logior (ash addr 64) value))
      (format t "~2,'0X ~16,'0X ~A~:[: parts WRONG, ~S~;~*~]~:[: whole WRONG, ~S~;~*~]~%" addr value text
              (equal (vc-state a) want) (vc-state a) (equal (vc-state b) want) (vc-state b)))))

;; KEEP's encoding by hand: 64 - 4 - 60 = 0 bits left at the top, 60 - 8 - 12 = 40 between, 8 at the bottom
(format t "encoding: ~A~%" (fields-encoding 64 '((lo 8 12) (top 60 4))))
(format t "encoding: ~A~%" (fields-encoding 8 '((a 0 3) (b 5 1))))
(format t "CUT's fields: hi ~A lo ~A, of #xA000000000000005 ~D and ~D~%"
        (insn-field-byte 'vc 'cut 'hi) (insn-field-byte 'vc 'cut 'lo)
        (ldb (byte 4 60) #xA000000000000005) (ldb (byte 3 0) #xA000000000000005))

(defsemantics vc vc-add ((to (unsigned-byte 2)) (v (unsigned-byte 64)))
  "register TO plus V, in 64 bits"
  (set-reg r to (wrap 64 (+ (reg r to) v)))
  nil)
(let ((c (make-vc)))
  (vc-add c 1 #xFFFFFFFFFFFFFFFF)
  (vc-add c 1 3)
  (format t "shared: -1 + 3 = ~D; read as ~(~S~)~%" (aref (vc-r c) 1)
          (macroexpand-1 (list (get 'vc-add :expansion) 1 3))))
