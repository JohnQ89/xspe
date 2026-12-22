;;;; dex.lisp - what src/os/android/dex.lisp runs, and what it refuses: each refusal by its words, with the machine
;;;; stopped, and never a value a program could take for the method's
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :os.android)

(defparameter *dt-fail* 0)
(defparameter *dt-base* #x70000000)

(defun dt-eq (name got want)
  (when (/= got want)
    (setq *dt-fail* (+ *dt-fail* 1))
    (format t "FAIL ~A: got ~X want ~X~%" name got want)))

;;; A DEX 039 file [DEXFMT]: Lp/C; with one public static method m of descriptor SIG (a list of type descriptors, the
;;; result's first), its code CODE in REGS registers of which INS are arguments.

(defun dt-w8 (at v) (mem-write 8 (+ *dt-base* at) v))
(defun dt-w16 (at v) (mem-write 16 (+ *dt-base* at) v :le))
(defun dt-w32 (at v) (mem-write 32 (+ *dt-base* at) v :le))

(defun dt-uleb (at v)
  "V at AT as an unsigned LEB128 -> the offset after it"
  (loop
    (let ((b (logand v #x7F)))
      (setq v (ash v -7))
      (dt-w8 at (if (= v 0) b (logior b #x80)))
      (setq at (+ at 1))
      (when (= v 0) (return at)))))

(defun dt-build (sig code regs ins)
  "write the file -> its size"
  (dotimes (i #x400) (dt-w8 i 0))
  (let* ((types (append '("Lp/C;" "Ljava/lang/Object;") sig))
         (strings (append types '("m")))
         (nt (length types)) (ns (length strings)) (np (length (cdr sig)))
         (str-ids #x70) (type-ids (+ str-ids (* ns 4))) (protos (+ type-ids (* nt 4)))
         (methods (+ protos 12)) (classes (+ methods 8)) (params (+ classes 32))
         (at (+ params 4 (* np 2) 2)) (code-at #x200) (data-at #x300))
    (dotimes (i ns)
      (dt-w32 (+ str-ids (* i 4)) at)
      (setq at (dt-uleb at (length (nth i strings))))
      (dotimes (k (length (nth i strings))) (dt-w8 (+ at k) (char-code (char (nth i strings) k))))
      (setq at (+ at (length (nth i strings)) 1)))
    (dotimes (i nt) (dt-w32 (+ type-ids (* i 4)) i))
    (dt-w32 params np)
    (dotimes (i np) (dt-w16 (+ params 4 (* i 2)) (+ i 3)))
    (dt-w32 protos 0) (dt-w32 (+ protos 4) 2) (dt-w32 (+ protos 8) (if (= np 0) 0 params))
    (dt-w16 methods 0) (dt-w16 (+ methods 2) 0) (dt-w32 (+ methods 4) (- ns 1))
    (dt-w32 classes 0) (dt-w32 (+ classes 4) 1) (dt-w32 (+ classes 8) 1) (dt-w32 (+ classes 24) data-at)
    (dt-w16 code-at regs) (dt-w16 (+ code-at 2) ins) (dt-w32 (+ code-at 12) (length code))
    (dotimes (i (length code)) (dt-w16 (+ code-at 16 (* i 2)) (nth i code)))
    (setq at data-at)
    (dolist (v (list 0 0 1 0 0 9 code-at)) (setq at (dt-uleb at v)))
    (dt-w32 0 #x0A786564) (dt-w32 4 #x00393330)
    (dt-w32 32 #x400) (dt-w32 36 112) (dt-w32 40 #x12345678)
    (dt-w32 56 ns) (dt-w32 60 str-ids) (dt-w32 64 nt) (dt-w32 68 type-ids) (dt-w32 72 1) (dt-w32 76 protos)
    (dt-w32 88 1) (dt-w32 92 methods) (dt-w32 96 1) (dt-w32 100 classes)
    #x400))

(defun dt-load (size)
  (dex-reset)
  (setq *android-stop* 0)
  (dex-load-bytes *dt-base* size))

(defun dt-run (sig code regs ins a b)
  "the file loaded and its method called as JNI's CallStaticIntMethod does"
  (dt-eq "load" (dt-load (dt-build sig code regs ins)) fmt-ok)
  (android-jni-call +jni-call-static-int+ +jni-env-ptr+ 0 1 a b 0))

(defun dt-runs (name sig code regs ins a b want)
  (dt-eq name (dt-run sig code regs ins a b) want)
  (dt-eq name *android-stop* 0))

(defun dt-refuses (name sig code regs ins)
  (format t "~A: " name)
  (dt-eq name (dt-run sig code regs ins 5 0) 0)
  (dt-eq name *android-stop* 3))

(mem-reset)
(jni-reset)

(defparameter *ii* '("I" "I" "I"))
(dt-runs "a * 3 + b + b + 7" *ii* '(#x00DA #x0302 #x30B0 #x30B0 #x00D8 #x0700 #x000F) 4 2 5 6 34)
(dt-runs "div-int" *ii* '(#x0093 #x0302 #x000F) 4 2 (- (expt 2 64) 17) 5 (- (expt 2 64) 3))
(dt-runs "rem-int/lit8" *ii* '(#x00DC #x0502 #x000F) 4 2 17 0 2)

(dt-refuses "no such instruction here" *ii* '(#x0012 #x1070 #x0000 #x0000 #x000F) 4 2)
(dt-refuses "div-int by 0" *ii* '(#x0093 #x0302 #x000F) 4 2)
(dt-refuses "rem-int/2addr by 0" *ii* '(#x32B4 #x020F) 4 2)
(dt-refuses "div-int/lit16 by 0" *ii* '(#x20D3 #x0000 #x000F) 4 2)
(dt-refuses "rem-int/lit8 by 0" *ii* '(#x00DC #x0002 #x000F) 4 2)
(dt-refuses "the end of the code" *ii* '(#x0012) 4 2)
(dt-refuses "a loop without end" *ii* '(#x0028) 4 2)
(dt-refuses "registers" *ii* '(#x000F) 65 2)
(dt-refuses "argument words" '("I" "I" "I" "I" "I") '(#x000F) 4 4)
(dt-refuses "a long" '("I" "J") '(#x000F) 4 2)
(dt-refuses "a float" '("F") '(#x000F) 4 0)

;; one of src/os/android/java has a name's hash alone, and no bytecode; and a method there is not
(dex-reset)
(setq *android-stop* 0)
(dex-register-method-hash (dex-register-class-hash 1 0 0) 2 3 1 0 0 0 0)
(dt-eq "no bytecode" (dex-exec-method 1 0 0 0) 0)
(dt-eq "no bytecode" *android-stop* 3)
(dt-eq "a second refusal says nothing" (dex-exec-method 1 0 0 0) 0)
(setq *android-stop* 0)
(dt-eq "no such method" (dex-exec-method 2 0 0 0) 0)
(dt-eq "no such method" *android-stop* 3)

;; a malformed file is not half loaded in silence
(let ((size (dt-build *ii* '(#x000F) 4 2)))
  (dt-eq "whole" (dt-load size) fmt-ok)
  (dt-w32 (+ #x70 (* 6 4)) 99) ; type 0's string, of 6
  (dt-eq "a class's name" (dt-load size) fmt-e-format)
  (setq size (dt-build *ii* '(#x000F) 4 2))
  (dt-w32 #x20C #x10000)
  (dt-eq "code past the file" (dt-load size) fmt-e-format)
  (setq size (dt-build *ii* '(#x000F) 4 5))
  (dt-eq "more arguments than registers" (dt-load size) fmt-e-format)
  (setq size (dt-build *ii* '(#x000F) 4 2))
  (dt-w32 88 0)
  (dt-eq "a method past the methods" (dt-load size) fmt-e-format)
  (dt-eq "no stop: the loader answers" *android-stop* 0))

;; the class index: each class at its hash, the first one kept, and none after the last
(dex-reset)
(setq *android-stop* 0)
(dotimes (i 3000) (dt-eq "new" (dex-register-class-hash (+ (* i 65537) 1) 0 0) i))
(dotimes (i 3000) (dt-eq "found" (dex-find-class-hash (+ (* i 65537) 1)) i))
(dt-eq "as it was" (dex-register-class-hash 1 7 9) 0)
(dt-eq "its superclass" (aref *dex-cls-super* 0) 7)
(dt-eq "not there" (dex-find-class-hash 2) -1)
(dt-eq "a superclass 40 up" (progn (dotimes (i 40) (dex-register-class-hash (+ (* i 65537) 1) (+ (* (+ i 1) 65537) 1) 0))
                                   (dex-register-method-hash 40 5 6 1 0 0 0 0)
                                   (dex-find-method-hash 1 5 6 0))
       1)
(setq *dex-class-count* +dex-max-classes+)
(dt-eq "a full table" (dex-register-class-hash 2 0 0) #xFFFFFFFF)
(dt-eq "a full table" *android-stop* 3)
(setq *android-stop* 0 *dex-method-count* +dex-max-methods+)
(dt-eq "a full method table" (dex-register-method-hash 0 5 6 1 0 0 0 0) 0)
(dt-eq "a full method table" *android-stop* 3)
(dex-reset)
(dt-eq "none after a reset" (dex-find-class-hash 1) -1)

(format t "android_dex: ~D failures~%" *dt-fail*)
