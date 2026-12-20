;;;; sm53brx.lisp - SM53 BRX constant-bank jump table resolution (isel_sm53brx).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Verifies that DEFINE-SPV-TRANSLATOR with :CONST-READ resolves indirect BRX jump tables
;;;; loaded via LDC from a constant bank after bounded index expressions (IMNMX.U32 and
;;;; LOP.AND + SHL), while still refusing unbounded or out-of-range BRX tables with reason 14.

(in-package :isel)

(declaim (type (simple-array (unsigned-byte 32) (64)) *brx-test-cb*))
(defparameter *brx-test-cb* (make-array 64 :element-type '(unsigned-byte 32) :initial-element 0))

(defun brx-test-const-word (stage bank word-off)
  "Test constant-bank reader: serves bank 1 words 0..63 from *BRX-TEST-CB*, else unavailable."
  (declare (type (unsigned-byte 8) stage) (type (unsigned-byte 32) bank word-off) (ignore stage))
  (if (and (= bank 1) (< word-off 64))
      (aref *brx-test-cb* word-off)
      #xFFFFFFFFFFFFFFFF))

(define-spv-translator sm53brx :isa isa.nvsass::sm53 :hosts (:spv-float)
  :decode isa.nvsass::sm53-decode :guard isa.nvsass::sm53-guard :skip isa.nvsass::sm53-sched-p
  :combine isa.nvsass::*sm53-modifier-sets*
  :arrays ((isa.nvsass::*sm53-cb* :bank-words 16384 :set 1 :storage 2 :banks 18))
  :const-read isel::brx-test-const-word
  :names (isa.nvsass::exit
          isa.nvsass::mov32i isa.nvsass::mov-r isa.nvsass::iadd32i
          isa.nvsass::imnmx-i isa.nvsass::lop-i isa.nvsass::shl-i
          isa.nvsass::ldc isa.nvsass::ssy isa.nvsass::sync
          isa.nvsass::bra isa.nvsass::brx))

(let ((x (make-sm53brx-xl)))
  (flet ((run-case (name items fill-cb)
           (dotimes (k 64) (setf (aref *brx-test-cb* k) 0))
           (multiple-value-bind (words labels) (isa.nvsass:sm53-program items)
             (funcall fill-cb labels)
             (let ((n (length words)))
               (dotimes (i n) (setf (aref (sm53brx-code x) i) (aref words i)))
               (let ((m (sm53brx-translate x n 0 1)))
                 (format t "~A: ok=~D why=~D words>0=~D~%"
                         name (if (and (= (sm53brx-why x) 0) (> m 0)) 1 0)
                         (sm53brx-why x) (if (> m 0) 1 0)))))))
    ;; 1. IMNMX.U32 (min 2) + SHL 2 + LDC c[1][r + 0xc0] + BRX with SSY/SYNC cases
    (run-case "imnmx-jump-table"
              '(:base
                (ssy :target (:to :done))
                (iadd32i :rd 12 :ra 0 :imm32 #xFFFFFFFF)
                (imnmx-i :rd 12 :ra 12 :imm 2 :signed 0 :pred-s 7 :pred-s-not 0)
                (shl-i :rd 12 :ra 12 :imm 2)
                (ldc :rd 12 :ra 12 :bank 1 :offset #xC0 :size 4 :dyn 0)
                (brx :ra 12 :target (:to :base))
                :c0 (mov32i :rd 1 :imm32 10) (sync)
                :c1 (mov32i :rd 1 :imm32 20) (sync)
                :c2 (mov32i :rd 1 :imm32 30) (sync)
                :done (exit))
              (lambda (labels)
                (let ((base (cdr (assoc :base labels))))
                  (setf (aref *brx-test-cb* 48) (- (cdr (assoc :c0 labels)) base)
                        (aref *brx-test-cb* 49) (- (cdr (assoc :c1 labels)) base)
                        (aref *brx-test-cb* 50) (- (cdr (assoc :c2 labels)) base)))))

    ;; 2. LOP.AND (mask 1) + SHL 2 + LDC c[1][r + 0x40] + MOV copy + BRX with BRA merge
    (run-case "lop-mask-jump-table"
              '(:base
                (lop-i :rd 4 :ra 0 :imm 1 :op 0 :pred-d 7)
                (shl-i :rd 4 :ra 4 :imm 2)
                (ldc :rd 5 :ra 4 :bank 1 :offset #x40 :size 4 :dyn 0)
                (mov-r :rd 6 :rb 5 :mask 15)
                (brx :ra 6 :target (:to :base))
                :a0 (mov32i :rd 1 :imm32 11) (bra :target (:to :end))
                :a1 (mov32i :rd 1 :imm32 22)
                :end (exit))
              (lambda (labels)
                (let ((base (cdr (assoc :base labels))))
                  (setf (aref *brx-test-cb* 16) (- (cdr (assoc :a0 labels)) base)
                        (aref *brx-test-cb* 17) (- (cdr (assoc :a1 labels)) base)))))

    ;; 3. Unbounded LDC + BRX (no IMNMX/LOP clamp) must still refuse with reason 14
    (run-case "unbounded-refused"
              '((shl-i :rd 12 :ra 0 :imm 2)
                (ldc :rd 12 :ra 12 :bank 1 :offset #xC0 :size 4 :dyn 0)
                (brx :ra 12 :target 0)
                :c0 (exit))
              (lambda (labels)
                (declare (ignore labels))
                (setf (aref *brx-test-cb* 48) 0)))

    ;; 4. Out-of-range jump table target must still refuse with reason 14
    (run-case "oob-target-refused"
              '((imnmx-i :rd 12 :ra 0 :imm 1 :signed 0 :pred-s 7 :pred-s-not 0)
                (shl-i :rd 12 :ra 12 :imm 2)
                (ldc :rd 12 :ra 12 :bank 1 :offset #xC0 :size 4 :dyn 0)
                (brx :ra 12 :target 0)
                :c0 (exit))
              (lambda (labels)
                (declare (ignore labels))
                (setf (aref *brx-test-cb* 48) 0
                      (aref *brx-test-cb* 49) #x10000)))))
