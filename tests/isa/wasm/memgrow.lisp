;;;; memgrow.lisp - W3C memory_grow.wast spec assertions on src/sys/wasm (#2223).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Converts all 9 executable modules and all 78 runtime assertions (assert_return, assert_trap) of
;;;; memory_grow.wast ([WASM3] test/core/memory_grow.wast):
;;;;   1. (memory 0): grow 0, 1, 0, 2, 800 (to 803 pages), fail 0x10000 and 64736, grow 1 (to 804 pages).
;;;;   2. (memory 0 10): exact max boundary up to 10 pages, then -1.
;;;;   3. (memory 1): check-memory-zero scanning every byte of pages 0..5 (393,216 bytes) after each grow.
;;;;   4. (memory 0): boundary loads/stores at 0 and 0x10000 before and after grow(1) and grow(4).
;;;;   5. (memory 1): memory.grow as operand of every control construct and instruction (37 exports).
;;;;   6. $Mgm / $Mgim1 / $Mgim2: growing an exported memory and importing it with the new current size (2, 3).
;;;;   7. (memory 1): grow(0x10000) -> -1, grow(0xFFFF) -> -1, grow(0xFFFFFFFF) -> -1 (wraparound guard), size -> 1.
;;;;   8. Reuse after WASM-STORE-RESET: dirty page 800, reset, re-grow 804 pages below *WL-MEM-HIGH*, read 0.

(in-package :sys.wasm)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun mg (&rest forms)
    (loop for f in forms append (coerce (apply #'wasm-assemble f) 'list)))
  (defun mg-func (locals &rest forms)
    (wm-body (append (wm-vec locals) (apply #'mg forms) (list #x0B))))
  (defun mg-type (params results)
    (append (list #x60) (wm-vec (mapcar #'list params)) (wm-vec (mapcar #'list results))))
  (defun mg-export (name kind index)
    (append (wm-name name) (list kind) (wm-leb index)))
  (defun mg-import-mem (module name min)
    (append (wm-name module) (wm-name name) (list 2 0) (wm-leb min)))

  ;; Module 1: (memory 0), grow
  (defparameter *mg-m1*
    (wm-module
     (wm-section 1 (wm-vec (list (mg-type '(#x7F) '(#x7F)))))
     (wm-section 3 (wm-vec (list (wm-leb 0))))
     (wm-section 5 (wm-vec (list (list 0 0))))
     (wm-section 7 (wm-vec (list (mg-export "grow" 0 0))))
     (wm-section 10 (wm-vec (list (mg-func '() '("local.get" 0) '("memory.grow" 0)))))))

  ;; Module 2: (memory 0 10), grow
  (defparameter *mg-m2*
    (wm-module
     (wm-section 1 (wm-vec (list (mg-type '(#x7F) '(#x7F)))))
     (wm-section 3 (wm-vec (list (wm-leb 0))))
     (wm-section 5 (wm-vec (list (list 1 0 10))))
     (wm-section 7 (wm-vec (list (mg-export "grow" 0 0))))
     (wm-section 10 (wm-vec (list (mg-func '() '("local.get" 0) '("memory.grow" 0)))))))

  ;; Module 3: (memory 1), grow + check-memory-zero
  (defparameter *mg-m3*
    (wm-module
     (wm-section 1 (wm-vec (list (mg-type '(#x7F) '(#x7F))
                                 (mg-type '(#x7F #x7F) '(#x7F)))))
     (wm-section 3 (wm-vec (mapcar #'wm-leb '(0 1))))
     (wm-section 5 (wm-vec (list (list 0 1))))
     (wm-section 7 (wm-vec (list (mg-export "grow" 0 0)
                                 (mg-export "check-memory-zero" 0 1))))
     (wm-section 10
      (wm-vec
       (list
        (mg-func '() '("local.get" 0) '("memory.grow" 0))
        (mg-func '((1 #x7F))
                 '("i32.const" 1) '("local.set" 2)
                 '("block" -64)
                 '("loop" -64)
                 '("local.get" 0) '("i32.load8_u" (0 0)) '("local.set" 2)
                 '("local.get" 2) '("i32.const" 0) '("i32.ne") '("br_if" 1)
                 '("local.get" 0) '("local.get" 1) '("i32.ge_u") '("br_if" 1)
                 '("local.get" 0) '("i32.const" 1) '("i32.add") '("local.set" 0)
                 '("local.get" 0) '("local.get" 1) '("i32.le_u") '("br_if" 0)
                 '("end")
                 '("end")
                 '("local.get" 2)))))))

  ;; Module 4: (memory 0), boundary accesses
  (defparameter *mg-m4*
    (wm-module
     (wm-section 1 (wm-vec (list (mg-type '() '(#x7F))       ; 0 () -> i32
                                 (mg-type '() '())           ; 1 () -> ()
                                 (mg-type '(#x7F) '(#x7F))))) ; 2 (i32) -> i32
     (wm-section 3 (wm-vec (mapcar #'wm-leb '(0 1 0 1 2 0))))
     (wm-section 5 (wm-vec (list (list 0 0))))
     (wm-section 7 (wm-vec (list (mg-export "load_at_zero" 0 0)
                                 (mg-export "store_at_zero" 0 1)
                                 (mg-export "load_at_page_size" 0 2)
                                 (mg-export "store_at_page_size" 0 3)
                                 (mg-export "grow" 0 4)
                                 (mg-export "size" 0 5))))
     (wm-section 10
      (wm-vec
       (list
        (mg-func '() '("i32.const" 0) '("i32.load" (2 0)))
        (mg-func '() '("i32.const" 0) '("i32.const" 2) '("i32.store" (2 0)))
        (mg-func '() '("i32.const" #x10000) '("i32.load" (2 0)))
        (mg-func '() '("i32.const" #x10000) '("i32.const" 3) '("i32.store" (2 0)))
        (mg-func '() '("local.get" 0) '("memory.grow" 0))
        (mg-func '() '("memory.size" 0)))))))

  ;; Module 5: (memory 1), memory.grow as operand of control constructs and instructions
  (defparameter *mg-m5*
    (wm-module
     (wm-section 1 (wm-vec (list (mg-type '() '(#x7F))                ; 0 () -> i32
                                 (mg-type '() '())                    ; 1 () -> ()
                                 (mg-type '(#x7F #x7F) '(#x7F))       ; 2 (i32 i32) -> i32
                                 (mg-type '(#x7F #x7F #x7F) '(#x7F))))) ; 3 $sig
     ;; 0: $f (type 3), 1..37: the 37 exported functions
     (wm-section 3 (wm-vec (mapcar #'wm-leb
                                   '(3 0 1 0 0 1 0 0 0 0 0 0 2 2 0 0 0 0 0 0 0 0 1 0 1 0 0 1 1 1 1 0 0 0 0 0 0 0))))
     (wm-section 4 (wm-vec (list (list #x70 1 1 1))))
     (wm-section 5 (wm-vec (list (list 0 1))))
     (wm-section 6 (wm-vec (list (list #x7F 1 #x41 0 #x0B))))
     (wm-section 7 (wm-vec (list (mg-export "as-br-value" 0 1)
                                 (mg-export "as-br_if-cond" 0 2)
                                 (mg-export "as-br_if-value" 0 3)
                                 (mg-export "as-br_if-value-cond" 0 4)
                                 (mg-export "as-br_table-index" 0 5)
                                 (mg-export "as-br_table-value" 0 6)
                                 (mg-export "as-br_table-value-index" 0 7)
                                 (mg-export "as-return-value" 0 8)
                                 (mg-export "as-if-cond" 0 9)
                                 (mg-export "as-if-then" 0 10)
                                 (mg-export "as-if-else" 0 11)
                                 (mg-export "as-select-first" 0 12)
                                 (mg-export "as-select-second" 0 13)
                                 (mg-export "as-select-cond" 0 14)
                                 (mg-export "as-call-first" 0 15)
                                 (mg-export "as-call-mid" 0 16)
                                 (mg-export "as-call-last" 0 17)
                                 (mg-export "as-call_indirect-first" 0 18)
                                 (mg-export "as-call_indirect-mid" 0 19)
                                 (mg-export "as-call_indirect-last" 0 20)
                                 (mg-export "as-call_indirect-index" 0 21)
                                 (mg-export "as-local.set-value" 0 22)
                                 (mg-export "as-local.tee-value" 0 23)
                                 (mg-export "as-global.set-value" 0 24)
                                 (mg-export "as-load-address" 0 25)
                                 (mg-export "as-loadN-address" 0 26)
                                 (mg-export "as-store-address" 0 27)
                                 (mg-export "as-store-value" 0 28)
                                 (mg-export "as-storeN-address" 0 29)
                                 (mg-export "as-storeN-value" 0 30)
                                 (mg-export "as-unary-operand" 0 31)
                                 (mg-export "as-binary-left" 0 32)
                                 (mg-export "as-binary-right" 0 33)
                                 (mg-export "as-test-operand" 0 34)
                                 (mg-export "as-compare-left" 0 35)
                                 (mg-export "as-compare-right" 0 36)
                                 (mg-export "as-memory.grow-size" 0 37))))
     ;; elem segment: table 0, offset 0, func 0 ($f)
     (wm-section 9 (wm-vec (list (list 0 #x41 0 #x0B 1 0))))
     (wm-section 10
      (wm-vec
       (list
        ;; 0: $f
        (mg-func '() '("i32.const" -1))
        ;; 1: as-br-value
        (mg-func '() '("block" -1) '("i32.const" 0) '("memory.grow" 0) '("br" 0) '("end"))
        ;; 2: as-br_if-cond
        (mg-func '() '("block" -64) '("i32.const" 0) '("memory.grow" 0) '("br_if" 0) '("end"))
        ;; 3: as-br_if-value
        (mg-func '() '("block" -1) '("i32.const" 0) '("memory.grow" 0) '("i32.const" 1) '("br_if" 0)
                 '("drop") '("i32.const" 7) '("end"))
        ;; 4: as-br_if-value-cond
        (mg-func '() '("block" -1) '("i32.const" 6) '("i32.const" 0) '("memory.grow" 0) '("br_if" 0)
                 '("drop") '("i32.const" 7) '("end"))
        ;; 5: as-br_table-index
        (mg-func '() '("block" -64) '("i32.const" 0) '("memory.grow" 0) '("br_table" (0 0) 0) '("end"))
        ;; 6: as-br_table-value
        (mg-func '() '("block" -1) '("i32.const" 0) '("memory.grow" 0) '("i32.const" 1) '("br_table" (0 0) 0)
                 '("i32.const" 7) '("end"))
        ;; 7: as-br_table-value-index
        (mg-func '() '("block" -1) '("i32.const" 6) '("i32.const" 0) '("memory.grow" 0) '("br_table" (0) 0)
                 '("i32.const" 7) '("end"))
        ;; 8: as-return-value
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("return"))
        ;; 9: as-if-cond
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("if" -1) '("i32.const" 0) '("else") '("i32.const" 1) '("end"))
        ;; 10: as-if-then
        (mg-func '() '("i32.const" 1) '("if" -1) '("i32.const" 0) '("memory.grow" 0) '("else") '("i32.const" 0) '("end"))
        ;; 11: as-if-else
        (mg-func '() '("i32.const" 0) '("if" -1) '("i32.const" 0) '("else") '("i32.const" 0) '("memory.grow" 0) '("end"))
        ;; 12: as-select-first
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("local.get" 0) '("local.get" 1) '("select"))
        ;; 13: as-select-second
        (mg-func '() '("local.get" 0) '("i32.const" 0) '("memory.grow" 0) '("local.get" 1) '("select"))
        ;; 14: as-select-cond
        (mg-func '() '("i32.const" 0) '("i32.const" 1) '("i32.const" 0) '("memory.grow" 0) '("select"))
        ;; 15..17: as-call-*
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("i32.const" 2) '("i32.const" 3) '("call" 0))
        (mg-func '() '("i32.const" 1) '("i32.const" 0) '("memory.grow" 0) '("i32.const" 3) '("call" 0))
        (mg-func '() '("i32.const" 1) '("i32.const" 2) '("i32.const" 0) '("memory.grow" 0) '("call" 0))
        ;; 18..21: as-call_indirect-*
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("i32.const" 2) '("i32.const" 3) '("i32.const" 0) '("call_indirect" 3 0))
        (mg-func '() '("i32.const" 1) '("i32.const" 0) '("memory.grow" 0) '("i32.const" 3) '("i32.const" 0) '("call_indirect" 3 0))
        (mg-func '() '("i32.const" 1) '("i32.const" 2) '("i32.const" 0) '("memory.grow" 0) '("i32.const" 0) '("call_indirect" 3 0))
        (mg-func '() '("i32.const" 1) '("i32.const" 2) '("i32.const" 3) '("i32.const" 0) '("memory.grow" 0) '("call_indirect" 3 0))
        ;; 22..24: local.set, local.tee, global.set
        (mg-func '((1 #x7F)) '("i32.const" 0) '("memory.grow" 0) '("local.set" 0))
        (mg-func '((1 #x7F)) '("i32.const" 0) '("memory.grow" 0) '("local.tee" 0))
        (mg-func '((1 #x7F)) '("i32.const" 0) '("memory.grow" 0) '("global.set" 0))
        ;; 25..30: load / store
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("i32.load" (2 0)))
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("i32.load8_s" (0 0)))
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("i32.const" 7) '("i32.store" (2 0)))
        (mg-func '() '("i32.const" 2) '("i32.const" 0) '("memory.grow" 0) '("i32.store" (2 0)))
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("i32.const" 7) '("i32.store8" (0 0)))
        (mg-func '() '("i32.const" 2) '("i32.const" 0) '("memory.grow" 0) '("i32.store16" (1 0)))
        ;; 31..37: unary, binary, test, compare, memory.grow
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("i32.clz"))
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("i32.const" 10) '("i32.add"))
        (mg-func '() '("i32.const" 10) '("i32.const" 0) '("memory.grow" 0) '("i32.sub"))
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("i32.eqz"))
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("i32.const" 10) '("i32.le_s"))
        (mg-func '() '("i32.const" 10) '("i32.const" 0) '("memory.grow" 0) '("i32.ne"))
        (mg-func '() '("i32.const" 0) '("memory.grow" 0) '("memory.grow" 0)))))))

  ;; Module 6 ($Mgm): (memory (export "memory") 1), grow() -> memory.grow(1)
  (defparameter *mg-m6*
    (wm-module
     (wm-section 1 (wm-vec (list (mg-type '() '(#x7F)))))
     (wm-section 3 (wm-vec (list (wm-leb 0))))
     (wm-section 5 (wm-vec (list (list 0 1))))
     (wm-section 7 (wm-vec (list (mg-export "memory" 2 0) (mg-export "grow" 0 0))))
     (wm-section 10 (wm-vec (list (mg-func '() '("i32.const" 1) '("memory.grow" 0)))))))

  ;; Module 7 ($Mgim1): import ("grown-memory", "memory") min 2, re-export "memory", grow() -> memory.grow(1)
  (defparameter *mg-m7*
    (wm-module
     (wm-section 1 (wm-vec (list (mg-type '() '(#x7F)))))
     (wm-section 2 (wm-vec (list (mg-import-mem "grown-memory" "memory" 2))))
     (wm-section 3 (wm-vec (list (wm-leb 0))))
     (wm-section 7 (wm-vec (list (mg-export "memory" 2 0) (mg-export "grow" 0 0))))
     (wm-section 10 (wm-vec (list (mg-func '() '("i32.const" 1) '("memory.grow" 0)))))))

  ;; Module 8 ($Mgim2): import ("grown-imported-memory", "memory") min 3, size() -> memory.size
  (defparameter *mg-m8*
    (wm-module
     (wm-section 1 (wm-vec (list (mg-type '() '(#x7F)))))
     (wm-section 2 (wm-vec (list (mg-import-mem "grown-imported-memory" "memory" 3))))
     (wm-section 3 (wm-vec (list (wm-leb 0))))
     (wm-section 7 (wm-vec (list (mg-export "size" 0 0))))
     (wm-section 10 (wm-vec (list (mg-func '() '("memory.size" 0)))))))

  ;; Module 9: (memory 1), grow(n), size()
  (defparameter *mg-m9*
    (wm-module
     (wm-section 1 (wm-vec (list (mg-type '(#x7F) '(#x7F)) (mg-type '() '(#x7F)))))
     (wm-section 3 (wm-vec (mapcar #'wm-leb '(0 1))))
     (wm-section 5 (wm-vec (list (list 0 1))))
     (wm-section 7 (wm-vec (list (mg-export "grow" 0 0) (mg-export "size" 0 1))))
     (wm-section 10 (wm-vec (list (mg-func '() '("local.get" 0) '("memory.grow" 0))
                                  (mg-func '() '("memory.size" 0))))))))

(defmacro define-mg (var size bytes)
  (let ((l (symbol-value bytes)))
    `(progn (defconstant ,size ,(length l))
            (declaim (type (simple-array (unsigned-byte 8) (,(length l))) ,var))
            (defparameter ,var (make-array ,(length l) :element-type '(unsigned-byte 8) :initial-contents ',l)))))

(define-mg *mg-t1* +mg-s1+ *mg-m1*)
(define-mg *mg-t2* +mg-s2+ *mg-m2*)
(define-mg *mg-t3* +mg-s3+ *mg-m3*)
(define-mg *mg-t4* +mg-s4+ *mg-m4*)
(define-mg *mg-t5* +mg-s5+ *mg-m5*)
(define-mg *mg-t6* +mg-s6+ *mg-m6*)
(define-mg *mg-t7* +mg-s7+ *mg-m7*)
(define-mg *mg-t8* +mg-s8+ *mg-m8*)
(define-mg *mg-t9* +mg-s9+ *mg-m9*)

(defconstant +mg-names+ #x0E0000)
(defconstant +mg-reg1+  #x0E1000)
(defconstant +mg-reg2+  #x0E2000)

(declaim (type u32 *mg-passed* *mg-failed*))
(defparameter *mg-passed* 0)
(defparameter *mg-failed* 0)

(defmacro mg-put-str (at s)
  `(progn ,@(loop for c across s for k from 0 collect `(mem-write 8 (+ ,at ,k) ,(char-code c)))
          ,(length s)))

(defmacro mg-load (table size m ix)
  `(progn (put-table ,m ,table 0 ,size) (wasm-instantiate ,m ,size ,ix #x4000)))

(defun mg-record (ok)
  (declare (type u32 ok))
  (if (= ok 1)
      (setq *mg-passed* (+ *mg-passed* 1))
      (setq *mg-failed* (+ *mg-failed* 1)))
  nil)

(defmacro mg-ret (inst name want &rest args)
  `(progn
     ,@(loop for a in args for k from 0 collect `(setf (aref *wr-args* ,k) ,a))
     (let ((s (wasm-call-export ,inst +mg-names+ (mg-put-str +mg-names+ ,name) ,(length args))))
       (declare (type u32 s))
       (let ((ok (if (and (= s +wr-done+) (= *wr-nresults* 1) (= (wrap 32 (aref *wr-results* 0)) (wrap 32 ,want))) 1 0)))
         (declare (type u32 ok))
         (mg-record ok)
         (when (= ok 0)
           (host-write-string ,(format nil "FAIL ~A: s=" name)) (host-write-dec s)
           (host-write-string " got=") (host-write-dec (sext 32 (aref *wr-results* 0)))
           (host-write-string " want=") (host-write-dec (sext 32 ,want))
           (host-newline))))))

(defmacro mg-void (inst name &rest args)
  `(progn
     ,@(loop for a in args for k from 0 collect `(setf (aref *wr-args* ,k) ,a))
     (let ((s (wasm-call-export ,inst +mg-names+ (mg-put-str +mg-names+ ,name) ,(length args))))
       (declare (type u32 s))
       (let ((ok (if (and (= s +wr-done+) (= *wr-nresults* 0)) 1 0)))
         (declare (type u32 ok))
         (mg-record ok)
         (when (= ok 0)
           (host-write-string ,(format nil "FAIL ~A (void): s=" name)) (host-write-dec s)
           (host-write-string " nres=") (host-write-dec *wr-nresults*)
           (host-newline))))))

(defmacro mg-trap (inst name want-trap &rest args)
  `(progn
     ,@(loop for a in args for k from 0 collect `(setf (aref *wr-args* ,k) ,a))
     (let ((s (wasm-call-export ,inst +mg-names+ (mg-put-str +mg-names+ ,name) ,(length args))))
       (declare (type u32 s))
       (let ((ok (if (and (= s +wr-trap+) (= *wr-trap* ,want-trap)) 1 0)))
         (declare (type u32 ok))
         (mg-record ok)
         (when (= ok 0)
           (host-write-string ,(format nil "FAIL ~A (trap): s=" name)) (host-write-dec s)
           (host-write-string " trap=") (host-write-dec *wr-trap*)
           (host-write-string " want=") (host-write-dec ,want-trap)
           (host-newline))))))

(defun mg-report (label)
  (declare (ignore label))
  (host-write-dec *mg-passed*) (host-write-string " passed, ")
  (host-write-dec *mg-failed*) (host-write-string " failed")
  (host-newline))

(define-entry main "main" ()
  (wasm-store-reset)
  (setq *wr-fuel* 10000000 *mg-passed* 0 *mg-failed* 0)

  ;; Module 1: (memory 0) up to 804 pages
  (let* ((m1 (mg-load *mg-t1* +mg-s1+ #x100000 #x110000))
         (mem1 (wasm-mem-addr m1 0))
         (base1 (aref *wl-m-base* mem1)))
    (declare (type u32 m1 mem1) (type u64 base1))
    (mg-ret m1 "grow" 0 0)
    (mg-ret m1 "grow" 0 1)
    (mg-ret m1 "grow" 1 0)
    (mg-ret m1 "grow" 1 2)
    (mg-ret m1 "grow" 3 800)
    (mg-ret m1 "grow" #xFFFFFFFF #x10000)
    (mg-ret m1 "grow" #xFFFFFFFF 64736)
    (mg-ret m1 "grow" 803 1)
    ;; Dirty bytes in page 0 and page 800 for the reset-and-reuse check at the end.
    (mem-write 8 (+ base1 123) #x5A)
    (mem-write 8 (+ base1 (* 800 +wl-page+) 7) #xA5))
  (host-write-string "m1 (804 pages): ") (mg-report 1)

  ;; Module 2: (memory 0 10)
  (let ((m2 (mg-load *mg-t2* +mg-s2+ #x120000 #x130000)))
    (declare (type u32 m2))
    (mg-ret m2 "grow" 0 0)
    (mg-ret m2 "grow" 0 1)
    (mg-ret m2 "grow" 1 1)
    (mg-ret m2 "grow" 2 2)
    (mg-ret m2 "grow" 4 6)
    (mg-ret m2 "grow" 10 0)
    (mg-ret m2 "grow" #xFFFFFFFF 1)
    (mg-ret m2 "grow" #xFFFFFFFF #x10000))
  (host-write-string "m2 (max 10): ") (mg-report 2)

  ;; Module 3: check-memory-zero across 6 full pages (0x00000..0x5ffff)
  (let ((m3 (mg-load *mg-t3* +mg-s3+ #x140000 #x150000)))
    (declare (type u32 m3))
    (mg-ret m3 "check-memory-zero" 0 0 #xFFFF)
    (mg-ret m3 "grow" 1 1)
    (mg-ret m3 "check-memory-zero" 0 #x10000 #x1FFFF)
    (mg-ret m3 "grow" 2 1)
    (mg-ret m3 "check-memory-zero" 0 #x20000 #x2FFFF)
    (mg-ret m3 "grow" 3 1)
    (mg-ret m3 "check-memory-zero" 0 #x30000 #x3FFFF)
    (mg-ret m3 "grow" 4 1)
    (mg-ret m3 "check-memory-zero" 0 #x40000 #x4FFFF)
    (mg-ret m3 "grow" 5 1)
    (mg-ret m3 "check-memory-zero" 0 #x50000 #x5FFFF))
  (host-write-string "m3 (zero 6 pages): ") (mg-report 3)

  ;; Module 4: memory access at boundary
  (let ((m4 (mg-load *mg-t4* +mg-s4+ #x160000 #x170000)))
    (declare (type u32 m4))
    (mg-ret m4 "size" 0)
    (mg-trap m4 "store_at_zero" 6)
    (mg-trap m4 "load_at_zero" 6)
    (mg-trap m4 "store_at_page_size" 6)
    (mg-trap m4 "load_at_page_size" 6)
    (mg-ret m4 "grow" 0 1)
    (mg-ret m4 "size" 1)
    (mg-ret m4 "load_at_zero" 0)
    (mg-void m4 "store_at_zero")
    (mg-ret m4 "load_at_zero" 2)
    (mg-trap m4 "store_at_page_size" 6)
    (mg-trap m4 "load_at_page_size" 6)
    (mg-ret m4 "grow" 1 4)
    (mg-ret m4 "size" 5)
    (mg-ret m4 "load_at_zero" 2)
    (mg-void m4 "store_at_zero")
    (mg-ret m4 "load_at_zero" 2)
    (mg-ret m4 "load_at_page_size" 0)
    (mg-void m4 "store_at_page_size")
    (mg-ret m4 "load_at_page_size" 3))
  (host-write-string "m4 (bounds): ") (mg-report 4)

  ;; Module 5: as operand of control constructs and instructions
  (let ((m5 (mg-load *mg-t5* +mg-s5+ #x180000 #x190000)))
    (declare (type u32 m5))
    (mg-ret m5 "as-br-value" 1)
    (mg-void m5 "as-br_if-cond")
    (mg-ret m5 "as-br_if-value" 1)
    (mg-ret m5 "as-br_if-value-cond" 6)
    (mg-void m5 "as-br_table-index")
    (mg-ret m5 "as-br_table-value" 1)
    (mg-ret m5 "as-br_table-value-index" 6)
    (mg-ret m5 "as-return-value" 1)
    (mg-ret m5 "as-if-cond" 0)
    (mg-ret m5 "as-if-then" 1)
    (mg-ret m5 "as-if-else" 1)
    (mg-ret m5 "as-select-first" 1 0 1)
    (mg-ret m5 "as-select-second" 1 0 0)
    (mg-ret m5 "as-select-cond" 0)
    (mg-ret m5 "as-call-first" #xFFFFFFFF)
    (mg-ret m5 "as-call-mid" #xFFFFFFFF)
    (mg-ret m5 "as-call-last" #xFFFFFFFF)
    (mg-ret m5 "as-call_indirect-first" #xFFFFFFFF)
    (mg-ret m5 "as-call_indirect-mid" #xFFFFFFFF)
    (mg-ret m5 "as-call_indirect-last" #xFFFFFFFF)
    (mg-trap m5 "as-call_indirect-index" 6)
    (mg-void m5 "as-local.set-value")
    (mg-ret m5 "as-local.tee-value" 1)
    (mg-void m5 "as-global.set-value")
    (mg-ret m5 "as-load-address" 0)
    (mg-ret m5 "as-loadN-address" 0)
    (mg-void m5 "as-store-address")
    (mg-void m5 "as-store-value")
    (mg-void m5 "as-storeN-address")
    (mg-void m5 "as-storeN-value")
    (mg-ret m5 "as-unary-operand" 31)
    (mg-ret m5 "as-binary-left" 11)
    (mg-ret m5 "as-binary-right" 9)
    (mg-ret m5 "as-test-operand" 0)
    (mg-ret m5 "as-compare-left" 1)
    (mg-ret m5 "as-compare-right" 1)
    (mg-ret m5 "as-memory.grow-size" 1))
  (host-write-string "m5 (operands): ") (mg-report 5)

  ;; Modules 6, 7, 8: grown memory imported with higher minimum (2, then 3)
  (let ((mgm (mg-load *mg-t6* +mg-s6+ #x1A0000 #x1B0000)))
    (declare (type u32 mgm))
    (wasm-register +mg-reg1+ (mg-put-str +mg-reg1+ "grown-memory") mgm)
    (mg-ret mgm "grow" 1)
    (let ((mgim1 (mg-load *mg-t7* +mg-s7+ #x1C0000 #x1D0000)))
      (declare (type u32 mgim1))
      (mg-record (if (/= mgim1 0) 1 0))
      (wasm-register +mg-reg2+ (mg-put-str +mg-reg2+ "grown-imported-memory") mgim1)
      (mg-ret mgim1 "grow" 2)
      (let ((mgim2 (mg-load *mg-t8* +mg-s8+ #x1E0000 #x1F0000)))
        (declare (type u32 mgim2))
        (mg-record (if (/= mgim2 0) 1 0))
        (mg-ret mgim2 "size" 3))))
  (host-write-string "m6..8 (grown import): ") (mg-report 6)

  ;; Module 9: overflow and cap bounds
  (let ((m9 (mg-load *mg-t9* +mg-s9+ #x200000 #x210000)))
    (declare (type u32 m9))
    (mg-ret m9 "grow" #xFFFFFFFF #x10000)
    (mg-ret m9 "size" 1)
    (mg-ret m9 "grow" #xFFFFFFFF #xFFFF)
    (mg-ret m9 "size" 1)
    (mg-ret m9 "grow" #xFFFFFFFF #xFFFFFFFF)
    (mg-ret m9 "size" 1))
  (host-write-string "m9 (overflow): ") (mg-report 9)

  ;; Reuse after reset: bulk zeroing 804 pages below *WL-MEM-HIGH*
  (wasm-store-reset)
  (let* ((m1 (mg-load *mg-t1* +mg-s1+ #x100000 #x110000))
         (mem1 (wasm-mem-addr m1 0))
         (base1 (aref *wl-m-base* mem1)))
    (declare (type u32 m1 mem1) (type u64 base1))
    (mg-record (if (= base1 *wl-mem-region*) 1 0))
    (mg-ret m1 "grow" 0 804)
    (mg-record (if (= (mem-read 8 (+ base1 123)) 0) 1 0))
    (mg-record (if (= (mem-read 8 (+ base1 (* 800 +wl-page+) 7)) 0) 1 0)))
  (host-write-string "reuse (804 pages zeroed): ") (mg-report 10)
  (if (= *mg-failed* 0) 0 1))
