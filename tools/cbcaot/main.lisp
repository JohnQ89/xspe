;;;; main.lisp - cbcaot's command line: an image xcc --native --exe made, ahead of time (src/rec/aot.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;;   cbcaot IMAGE > OBJECT                 the object, which a system linker links with libcbcaot_rt.a
;;;;   cbcaot [--march=NAME --features=LIST --mtune=CORE] [--runtime FILE] --exec OUT IMAGE
;;;;                                         the executable OUT, with no linker (src/rec/elfexe.lisp): the
;;;;                                         runtime FILE (else cbcaot_exe of cbcaot's build, exepath.lisp)
;;;;                                         with the object's sections. xcc's link (xcc -o) runs this
;;;;   cbcaot_a64 [--needed LIB] --shared OUT IMAGE
;;;;                                         the AArch64 ET_DYN shared library OUT (tools/cbcaot/elfso.lisp,
;;;;                                         N2c), exporting cbc_aot_main(argc, argv, envp) with DT_NEEDED LIB
;;;;                                         (default libcbcaot_lib_a64.so)
;;;;
;;;; The CPU (xcc's -march, tools/xcc/README.md "The CPU of the link", C7): --features=LIST (or standalone
;;;; --march=NAME) sets *rec-host-features* so x86-64 lowering gates non-baseline forms (AVX, AVX-512, etc.)
;;;; and falls back to baseline SSE2 forms or the interpreter step when a requested feature is absent.

(in-package :rec)

(defconstant +aot-tpl+ #xF0000000 "the runtime's file, read for --exec, up to the top of the 4 GiB")

;; is argument I's text, which aot-cli read to +aot-names+, the literal TEXT (PREFIX 1: does it start with it)?
(defmacro aot-arg-is (n text &optional (prefix 0))
  `(and ,(if (= prefix 1) `(>= ,n ,(length text)) `(= ,n ,(length text)))
        ,@(loop for c across text for i from 0 collect `(= (mem-read 8 (+ +aot-names+ ,i)) ,(char-code c)))))

;; the runtime's path of cbcaot's build (exepath.lisp's +cbcaot-exe-path+) at EA -> its length
(defmacro aot-put-exe-path (ea)
  `(progn ,@(loop for c across +cbcaot-exe-path+ for i from 0 collect `(mem-write 8 (+ ,ea ,i) ,(char-code c)))
          ,(length +cbcaot-exe-path+)))

(defmacro aot-put-needed-default (ea)
  (let ((s "libcbcaot_lib_a64.so"))
    `(progn ,@(loop for c across s for i from 0 collect `(mem-write 8 (+ ,ea ,i) ,(char-code c)))
            ,(length s))))

;; does the token of LEN bytes at EA match literal NAME (normalizing '_' to '-')?
(defmacro aot-tok-is (ea len name)
  `(and (= ,len ,(length name))
        ,@(loop for c across name for j from 0
                for cc = (char-code c)
                collect (if (char= c #\-)
                            `(let ((b (mem-read 8 (+ ,ea ,j))))
                               (or (= b ,(char-code #\-)) (= b ,(char-code #\_))))
                            `(= (mem-read 8 (+ ,ea ,j)) ,cc)))))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun aot-x86-mask-of (kws)
    "bitwise OR of *rec-x86-feature-bits* masks for feature keywords KWS"
    (let ((m 0))
      (when (boundp '*rec-x86-feature-bits*)
        (dolist (kw kws)
          (let ((b (rec-x86-feature-bit kw)))
            (when b (setq m (logior m (ash 1 b)))))))
      m)))

;; parse comma-separated --features=LIST at EA (N bytes) into *rec-host-features* -> 0 ok, 1 unknown feature
(defmacro aot-parse-features (ea n)
  (let* ((is-x86 (and (boundp '*rec-x86-feature-bits*) (not (rec-i386-p))))
         (base-names (if is-x86
                         '("mmx" "fxsr" "sse" "sse2" "3dnow" "3dnow-a" "crc32" "cx16" "lahf-lm")
                         '("armv8-a" "neon" "fp" "asimd" "rv64g" "rv64gc")))
         (opt-pairs (when is-x86
                      (append (loop for kw in *rec-x86-feature-bits* for bit from 0
                                    collect (cons (string-downcase (symbol-name kw)) (ash 1 bit)))
                              (list (cons "bmi" (ash 1 (rec-x86-feature-bit :bmi1))))))))
    `(let ((mask 0) (start 0) (bad 0))
       (declare (type u64 mask) (type u32 start) (type u8 bad))
       (dotimes (i (+ ,n 1))
         (when (or (= i ,n) (= (mem-read 8 (+ ,ea i)) ,(char-code #\,)))
           (let ((tlen (- i start)))
             (declare (type u32 tlen))
             (when (> tlen 0)
               (let ((tok (+ ,ea start)))
                 (declare (type u64 tok))
                 (cond ,@(loop for bn in base-names
                               collect `((aot-tok-is tok tlen ,bn) nil))
                       ,@(loop for (nm . bitmask) in opt-pairs
                               collect `((aot-tok-is tok tlen ,nm)
                                         (setq mask (logior mask ,bitmask))))
                       (t
                        (host-write-string "cbcaot: unknown CPU feature '")
                        (dotimes (k (min tlen 64)) (host-write-char (mem-read 8 (+ tok k))))
                        (host-write-string "' in --features") (host-newline)
                        (setq bad 1))))))
           (setq start (+ i 1))))
       (when (= bad 0)
         (setq *rec-host-features* mask))
       bad)))

;; resolve standalone --march=NAME at EA (N bytes): sets *aot-march-mask* and *aot-march-known*
(defmacro aot-parse-march (ea n)
  (let* ((is-x86 (and (boundp '*rec-x86-feature-bits*) (not (rec-i386-p))))
         (v2 '(:sse3 :ssse3 :sse4-1 :sse4-2 :popcnt :sahf))
         (v3 (append v2 '(:avx :avx2 :bmi1 :bmi2 :f16c :fma :lzcnt :movbe :xsave)))
         (v4 (append v3 '(:avx512f :avx512bw :avx512cd :avx512dq :avx512vl))))
    (if is-x86
        `(cond ((aot-tok-is ,ea ,n "native") (setq *aot-march-mask* #xFFFFFFFFFFFFFFFF *aot-march-known* 1))
               ((aot-tok-is ,ea ,n "x86-64") (setq *aot-march-mask* 0 *aot-march-known* 1))
               ((aot-tok-is ,ea ,n "k8-sse3") (setq *aot-march-mask* ,(aot-x86-mask-of '(:sse3)) *aot-march-known* 1))
               ((aot-tok-is ,ea ,n "x86-64-v2") (setq *aot-march-mask* ,(aot-x86-mask-of v2) *aot-march-known* 1))
               ((aot-tok-is ,ea ,n "x86-64-v3") (setq *aot-march-mask* ,(aot-x86-mask-of v3) *aot-march-known* 1))
               ((aot-tok-is ,ea ,n "x86-64-v4") (setq *aot-march-mask* ,(aot-x86-mask-of v4) *aot-march-known* 1))
               (t (setq *aot-march-known* 0)))
        `(cond ((or (aot-tok-is ,ea ,n "native") (aot-tok-is ,ea ,n "armv8-a"))
                (setq *aot-march-mask* #xFFFFFFFFFFFFFFFF *aot-march-known* 1))
               (t (setq *aot-march-known* 0))))))

(declaim (type u64 *aot-march-mask*) (type u8 *aot-march-known*))
(defparameter *aot-march-mask* #xFFFFFFFFFFFFFFFF "feature bitmask derived from standalone --march=")
(defparameter *aot-march-known* 0 "1 when --march= matched a built-in architecture level")

(declaim (type u32 *aot-runtime-arg* *aot-needed-arg*) (type u8 *aot-shared*))
(defparameter *aot-runtime-arg* #xFFFFFFFF "--runtime's argument, #xFFFFFFFF: cbcaot_exe of the build")
(defparameter *aot-needed-arg* #xFFFFFFFF "--needed's argument, #xFFFFFFFF: libcbcaot_lib_a64.so")
(defparameter *aot-shared* 0 "1 when --shared OUT was given instead of --exec OUT")

(defun aot-shared (out)
  "the AArch64 ET_DYN shared library into the file named by argument OUT -> the process's status"
  (declare (type u32 out))
  (let ((nlen (if (= *aot-needed-arg* #xFFFFFFFF)
                  (aot-put-needed-default +aot-stage+)
                  (lib::host-arg *aot-needed-arg* +aot-stage+ 4000))))
    (declare (type s32 nlen))
    (when (<= nlen 0)
      (host-write-string "cbcaot: --needed requires a runtime library name") (host-newline)
      (return-from aot-shared 2))
    (let ((size (elfout::elf-shared-write +aot-out+ (- +aot-top+ +aot-out+) +aot-stage+ (wrap 32 nlen))))
      (declare (type u64 size))
      (when (= size 0)
        (return-from aot-shared 2))
      (let* ((pn (lib::host-arg out +aot-stage+ 4000)) (w (lib::host-file-create +aot-stage+ (wrap 32 pn))))
        (declare (type s32 pn w))
        (when (or (<= pn 0) (< w 0))
          (host-write-string "cbcaot: the shared library's file does not open for writing") (host-newline)
          (return-from aot-shared 2))
        (let ((done (lib::host-file-write w 0 +aot-out+ (wrap 32 size))))
          (declare (type s64 done))
          (lib::host-file-close w)
          (if (= done size)
              0
              (progn (host-write-string "cbcaot: the shared library's bytes do not write") (host-newline) 2)))))))

(defun aot-exec (out)
  "the executable (or shared library with --shared) into the file named by argument OUT -> the process's status"
  (declare (type u32 out))
  (when (= *aot-shared* 1)
    (return-from aot-exec (aot-shared out)))
  (let* ((n (if (= *aot-runtime-arg* #xFFFFFFFF)
                (aot-put-exe-path +aot-stage+)
                (lib::host-arg *aot-runtime-arg* +aot-stage+ 4000)))
         (h (lib::host-file-open +aot-stage+ (wrap 32 n))))
    (declare (type s32 n h))
    (when (< h 0)
      (host-write-string "cbcaot: the runtime ")
      (dotimes (i n) (host-write-char (mem-read 8 (+ +aot-stage+ i))))
      (host-write-string " does not open") (host-newline)
      (return-from aot-exec 2))
    (let ((tsize (lib::host-file-size h)))
      (declare (type s64 tsize))
      (when (or (<= tsize 0) (> tsize (- +aot-top+ +aot-tpl+))
                (/= (lib::host-file-read h 0 +aot-tpl+ (wrap 32 tsize)) tsize))
        (host-write-string "cbcaot: the runtime's bytes do not read, or are more than ")
        (host-write-udec (- +aot-top+ +aot-tpl+)) (host-newline)
        (lib::host-file-close h)
        (return-from aot-exec 2))
      (lib::host-file-close h)
      ;; the image's memory, then the ways in that runtime.c maps after it (16 bytes a function on x86-64, 32 on
      ;; AArch64; at most a function a code word)
      (let* ((page #x1000)
             (limit (+ (* page (ceiling (+ *aot-base* (* 8 *aot-words*) *aot-bss*) page))
                       (* page (ceiling (* 32 *aot-ncode*) page))))
             (size (elfout:elf-exec-write +aot-tpl+ tsize +aot-out+ (- +aot-tpl+ +aot-out+) limit)))
        (declare (type u64 page limit size))
        (when (= size 0)
          (return-from aot-exec 2))
        (let* ((pn (lib::host-arg out +aot-stage+ 4000)) (w (lib::host-file-create +aot-stage+ (wrap 32 pn))))
          (declare (type s32 pn w))
          (when (or (<= pn 0) (< w 0))
            (host-write-string "cbcaot: the executable's file does not open for writing") (host-newline)
            (return-from aot-exec 2))
          (let ((done (lib::host-file-write w 0 +aot-out+ (wrap 32 size))))
            (declare (type s64 done))
            (lib::host-file-close w)
            (if (= done size)
                0
                (progn (host-write-string "cbcaot: the executable's bytes do not write") (host-newline) 2))))))))

(defun aot-cli ()
  "the command line, then the object or the executable -> the process's status"
  (let ((image #xFFFFFFFF) (exec #xFFFFFFFF) (i 0) (bad 0) (abi-set 0) (feats-set 0) (march-set 0))
    (declare (type u32 image exec i) (type u8 bad abi-set feats-set march-set))
    (loop
      (let ((n (lib::host-arg i +aot-names+ 8000)))
        (declare (type s32 n))
        (when (< n 0) (return))
        (cond ((aot-arg-is n "--exec")
               (when (= *aot-shared* 1)
                 (host-write-string "cbcaot: --exec and --shared cannot be combined") (host-newline) (setq bad 1))
               (setq i (+ i 1) exec i))
              ((aot-arg-is n "--shared")
               (when (and (/= exec #xFFFFFFFF) (= *aot-shared* 0))
                 (host-write-string "cbcaot: --exec and --shared cannot be combined") (host-newline) (setq bad 1))
               (setq i (+ i 1) exec i *aot-shared* 1))
              ((aot-arg-is n "--runtime")
               (setq i (+ i 1) *aot-runtime-arg* i))
              ((aot-arg-is n "--needed")
               (setq i (+ i 1) *aot-needed-arg* i))
              ((aot-arg-is n "--format=elf") (setq *aot-format* 0))
              ((aot-arg-is n "--format=coff")
               (setq *aot-format* 1)
               (when (= abi-set 0) (setq *aot-abi* 1)))
              ((aot-arg-is n "--format=macho") (setq *aot-format* 2))
              ((aot-arg-is n "--abi=sysv") (setq *aot-abi* 0 abi-set 1))
              ((aot-arg-is n "--abi=win64") (setq *aot-abi* 1 abi-set 1))
              ((aot-arg-is n "--features=" 1)
               (setq feats-set 1)
               (when (/= (aot-parse-features (+ +aot-names+ 11) (wrap 32 (- n 11))) 0)
                 (setq bad 1)))
              ((aot-arg-is n "--march=" 1)
               (if (= n 8)
                   (progn (host-write-string "cbcaot: --march= requires a CPU name") (host-newline) (setq bad 1))
                   (progn (setq march-set 1)
                          (aot-parse-march (+ +aot-names+ 8) (wrap 32 (- n 8))))))
              ((aot-arg-is n "--mtune=" 1)
               (when (= n 8)
                 (host-write-string "cbcaot: --mtune= requires a core name") (host-newline) (setq bad 1)))
              ((and (> n 0) (= (mem-read 8 +aot-names+) (aot-ch #\-)))
               (host-write-string "cbcaot: the option ")
               (dotimes (k (min n 200)) (host-write-char (mem-read 8 (+ +aot-names+ k))))
               (host-write-string " is not one of --exec, --shared, --runtime, --needed, --format=elf|coff|macho, --abi=sysv|win64, --march=, --features= and --mtune=")
               (host-newline) (setq bad 1))
              ((= image #xFFFFFFFF) (setq image i))
              (t (host-write-string "cbcaot: one image only") (host-newline) (setq bad 1)))
        (setq i (+ i 1))))
    (when (and (= bad 0) (= feats-set 0) (= march-set 1))
      (if (= *aot-march-known* 1)
          (setq *rec-host-features* *aot-march-mask*)
          (progn (host-write-string "cbcaot: unknown --march= CPU (give --features= or a baseline level)")
                 (host-newline) (setq bad 1))))
    (cond ((= bad 1) 2)
          ((or (= image #xFFFFFFFF) (and (/= exec #xFFFFFFFF) (< (lib::host-arg exec +aot-names+ 8000) 0)))
           (host-write-string "usage: cbcaot IMAGE > OBJECT, cbcaot [--runtime FILE] --exec OUT IMAGE, or cbcaot_a64 [--needed LIB] --shared OUT IMAGE; IMAGE made by xcc --native --exe")
           (host-newline)
           2)
          (t (aot-run image exec)))))

(define-entry main "main" ()
  ;; what the tool says goes to stderr: stdout is the object's
  (run:host-console-error 1)
  (run:host-exit-status (aot-cli)))
