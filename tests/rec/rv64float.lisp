;;;; rv64float.lisp - singles and doubles in RV64's 64-bit float registers (tools/cbcaot/fpreg.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A single in a 64-bit float register is boxed: its upper half is all ones, or a word of singles reads a NaN
;;;; (docs/refs.md, the RISC-V manual, "NaN Boxing of Narrower Values"). The guest's register has zeros there. So
;;;; random float words, loads, stores and copies over registers that are a single's, a double's or both go through
;;;; the ahead-of-time compiler's own emitters, with the homes the function's plan allows, and the words it wrote run
;;;; on isa.rv64's interpreter: the memory, every register stored at the end, must be what isa.cbc's interpreter has.

(in-package :rec)

(defconstant +rvfl-code+ #x10000)
(defconstant +rvfl-host+ #x20000)
(defconstant +rvfl-data+ #x40000)
(defconstant +rvfl-ctx+ #x50000)
(defconstant +rvfl-n+ 24 "64-bit words of data; eight more take the registers at the end")

(defvar *rvfl-seed* 7)
(defun rvfl-random (n)
  (setq *rvfl-seed* (logand (+ (* *rvfl-seed* 1103515245) 12345) #x7fffffff))
  (mod (ash *rvfl-seed* -12) n))
(defun rvfl-pick (list) (nth (rvfl-random (length list)) list))

(defparameter *rvfl-values*
  '(0 #x3f800000 #xbf800000 #x40490fdb #x7f800000 #x7fc00000 #x7f812345 #xffc00001 #x00000001 #xffffffff
    #x3ff0000000000000 #xbff8000000000000 #x400921fb54442d18 #x7ff0000000000000 #x7ff8000000000000 #xfff4000000000001
    #xffffffff3f800000 #x123456783fc00000 #x8000000000000000 #x0000000100000000))

(defun rvfl-program ()
  "random words: r80 to r82 are singles alone, r83 and r84 doubles alone, r85 to r87 both"
  (let ((words (loop for r from 80 to 87
                     collect (list (if (< r 83) 'ld32 'ld64) r (* 8 (rvfl-random +rvfl-n+)) 0))))
    (flet ((one (w) (rvfl-pick (if (= w 32) '(80 81 82 80 81 82 85 86 87) '(83 84 83 84 85 86 87))))
           (own (w) (rvfl-pick (if (= w 32) '(80 81 82) '(83 84))))
           (off () (* 8 (rvfl-random +rvfl-n+))))
      (dotimes (k (+ 6 (rvfl-random 24)))
        (let* ((w (rvfl-pick '(32 64))) (single (= w 32)))
          (setq words
                (append words
                        (list (case (rvfl-random 9)
                                ((0 1 2) (list (rvfl-pick (if single '(fadd32 fsub32 fmul32 fdiv32)
                                                              '(fadd64 fsub64 fmul64 fdiv64)))
                                               (one w) (one w) (one w)))
                                (3 (list (if single 'fsqrt32 'fsqrt64) (one w) (one w)))
                                (4 (if single (list 'fcvt32 (one 32) (one 64)) (list 'fcvt64 (one 64) (one 32))))
                                (5 (list (if single 'ld32 'ld64) (one w) (off) 0))
                                (6 (list (if single 'st32 'st64) (+ 80 (rvfl-random 8)) (off) 0))
                                (7 (list 'zext64 (own w) (own w)))
                                (t (list 'zext64 (rvfl-pick '(85 86 87)) (+ 80 (rvfl-random 8)))))))))))
    (append words (loop for r from 80 to 87 collect (list 'st64 r (* 8 (+ +rvfl-n+ (- r 80))) 0)) '((jr 254)))))

(defun rvfl-int-word (insn)
  "a word the float emitters leave alone, through the context as any other's would be"
  (let ((op (ldb (byte 8 56) insn)) (wc (ldb (byte 4 52) insn))
        (d (ldb (byte 8 32) insn)) (a (ldb (byte 8 16) insn)) (b (ldb (byte 8 0) insn)) (x 5) (y 6))
    (ecase op
      (#x18 (rec-load-gpr x a) (rec-store-gpr d x))
      (#x20 (rec-load-gpr y a)
       (rec-rv64 (if (= wc 2)
                     (rv64w lwu :rd x :rs1 y :imm12 (ldb (byte 12 0) insn))
                     (rv64w ld :rd x :rs1 y :imm12 (ldb (byte 12 0) insn))))
       (rec-store-gpr d x))
      (#x21 (rec-load-gpr y a) (rec-load-gpr x b)
       (rec-rv64 (if (= wc 2)
                     (rv64-store sw x y (ldb (byte 12 32) insn))
                     (rv64-store sd x y (ldb (byte 12 32) insn))))))))

(defun rvfl-homes ()
  "the plan the weights allow: up to four homes -> their number"
  (let ((n 0))
    (dotimes (k 16) (setf (aref *aot-fp-plan* k) 65535))
    (dolist (g '(80 83 85 81 86 84 82))
      (when (and (< n 4) (> (aref *aot-fp-wts* g) 0))
        (setf (aref *aot-fp-plan* n) g)
        (incf n)))
    (rec-aot-fp-plan-set n *aot-fp-plan*)
    n))

(defun rvfl-emit (words)
  (setq *aot-base* +rvfl-code+ *aot-ncode* (length words) *aot-words* (length words) *aot-entry* +rvfl-code+
        *aot-nsyms* 1 *aot-flags* 1 *rec-aot* 1 *rec-aot-frame* 1 *rec-aot-block-n* (1- (length words)) *rec-pos* 0)
  (loop for w in words for i from 0 do (aot-put-word (+ +aot-load+ (* 8 i)) w))
  (loop for x in (list +rvfl-code+ 1 0 0) for i from 0 do (aot-put-word (+ +aot-syms+ (* 8 i)) x))
  (aot-mark-all)
  (aot-live-fn 0 (length words))
  (dotimes (g 256) (setf (aref *rec-alias* g) +no-reg+ (aref *aot-fp-wts* g) (if (<= 80 g 87) 1 0)))
  (rec-aot-fp-widths 0 (length words))
  (let ((n (rvfl-homes)))
    (rec-aot-fp-load-frame)
    (loop for w in (butlast words) for i from 0
          do (setq *rec-insn-pc* (+ +rvfl-code+ (* 8 i)) *rec-insn-index* i)
             (rec-begin-insn)
             (rec-aot-pre-insn w)
             (if (rec-aot-own-p w) (rec-aot-own *rec-insn-pc* i w) (rvfl-int-word w))
             (rec-aot-post-insn w))
    n))

(defun rvfl-data (data) (loop for v in data for i from 0 do (aot-put-word (+ +rvfl-data+ (* 8 i)) v)))
(defun rvfl-seen () (loop for i below (+ +rvfl-n+ 8) collect (aot-word (+ +rvfl-data+ (* 8 i)))))

(defun rvfl-run (program data)
  "PROGRAM over DATA on both interpreters -> what the memory should be, what it is, and the homes"
  (let ((words (isa.cbc::cbc-assemble program +rvfl-code+)) (cpu (isa.cbc::make-cbc)) (host (isa.rv64::make-rv64))
        (want nil) (homes 0))
    (dotimes (i 8) (aot-put-word (+ +rvfl-data+ (* 8 (+ i +rvfl-n+))) 0))
    (rvfl-data data)
    (setf (aref (isa.cbc::cbc-r cpu) 0) +rvfl-data+)
    (dolist (w (butlast words)) (isa.cbc::cbc-step-word cpu w))
    (setq want (rvfl-seen) homes (rvfl-emit words))
    (rvfl-data data)
    (dotimes (g 256) (aot-put-word (+ +rvfl-ctx+ (* 8 g)) 0))
    (aot-put-word +rvfl-ctx+ +rvfl-data+)
    (dotimes (p *rec-pos*) (mem-write 8 (+ +rvfl-host+ p) (aref *rec-code* p)))
    (setf (aref (isa.rv64::rv64-x host) (rec-reg :context)) +rvfl-ctx+
          (isa.rv64::rv64-pc host) +rvfl-host+)
    (isa.rv64::rv64-run host (+ +rvfl-host+ *rec-pos*) 100000)
    (unless (and (= (isa.rv64::rv64-exc host) 0) (= (isa.rv64::rv64-pc host) (+ +rvfl-host+ *rec-pos*)))
      (error "rv64float: stopped at ~X, exception ~D" (isa.rv64::rv64-pc host) (isa.rv64::rv64-exc host)))
    (values want (rvfl-seen) homes)))

(defun rvfl-wrong-p (program data)
  (multiple-value-bind (want got) (rvfl-run program data) (not (equal want got))))

(defun rvfl-show (program data)
  "PROGRAM, wrong over DATA, without the words it is wrong without, and where"
  (loop for k from (- (length program) 2) downto 0
        do (let ((less (append (subseq program 0 k) (nthcdr (1+ k) program))))
             (when (rvfl-wrong-p less data) (setq program less))))
  (format t "~{  ~S~%~}" program)
  (multiple-value-bind (want got) (rvfl-run program data)
    (loop for w in want for g in got for i from 0
          unless (= w g) do (format t "  ~:[data ~D~;r~D~] is ~X, not ~X~%" (>= i +rvfl-n+)
                                    (if (>= i +rvfl-n+) (+ 80 (- i +rvfl-n+)) i) g w))))

(let ((wrong 0) (homes 0) (count 400))
  (dotimes (k count)
    (let ((program (rvfl-program)) (data (loop repeat +rvfl-n+ collect (rvfl-pick *rvfl-values*))))
      (multiple-value-bind (want got n) (rvfl-run program data)
        (incf homes n)
        (unless (equal want got)
          (incf wrong)
          (when (<= wrong 3) (rvfl-show program data))))))
  (format t "~D programs, ~D homes, ~D wrong~%" count homes wrong))
