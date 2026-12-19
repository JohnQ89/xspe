;;;; adlerhw_run.lisp - lowered native SIMD Adler-32 verification against pure-Lisp SW fallback.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Compiled to native C with <build>/gen/adlerhwpl.lisp loaded before src/lib/adlerhw.lisp.
;;;; Runs the real emitted host DEFINSN SIMD kernel via host-code-commit-kern / host-code-run-mem
;;;; and verifies bit-exact parity against adler32-update-sw across:
;;;;  - Known RFC 1950 vectors ("", "Wikipedia", "123456789")
;;;;  - Exhaustive byte lengths 0..512 (covering <64B SW, 64..512B SIMD + XMM tail + SW tail)
;;;;  - NMAX chunk boundary & all-0xFF overflow stress with max (65520, 65520) state
;;;;  - Unaligned guest offsets (+1, +3, +7, +13, +15) over 273B and 6000B
;;;;  - Multi-MiB inputs (2 MiB aligned and 2 MiB + 13B odd tail)
;;;;  - Chained incremental adler32-update and zlib-deflate / zlib-inflate round-trip
;;;;  - Native kernel active check + dynamic capability probe

(in-package :lib)

(declaim (type (simple-array u32 (5)) *adler-unalign-offs*)
         (type (simple-array u32 (10)) *adler-nmax-lens*)
         (type u32 *adler-fails*))

(defparameter *adler-unalign-offs* (make-array 5 :element-type 'u32 :initial-contents '(1 3 7 13 15)))
(defparameter *adler-nmax-lens*
  (make-array 10 :element-type 'u32 :initial-contents '(64 128 255 4080 5504 5536 5552 5553 11008 16656)))
(defparameter *adler-fails* 0)

(defun adler-fill (ea n seed)
  (declare (type u32 ea n seed))
  (dotimes (i n)
    (mem-write 8 (+ ea i) (logand (+ (* i 73) seed) #xFF))))

(defun adler-fill-const (ea n val)
  (declare (type u32 ea n val))
  (dotimes (i n)
    (mem-write 8 (+ ea i) val)))

(define-entry main "main" ()
  (stage-reset)
  (let ((buf  (stage-alloc #x200100))
        (zbuf (stage-alloc #x10000))
        (out  (stage-alloc #x10000)))
    (declare (type u32 buf zbuf out))
    ;; 1. Native kernel active check
    (let ((ok (if (and (> *adler-hw-kind* 0) (> *adler32-hw-len* 0)) 1 0)))
      (declare (type u32 ok))
      (when (= ok 0) (setq *adler-fails* (+ *adler-fails* 1)))
      (host-write-string (if (= ok 1) "Native SIMD Adler-32 kernel active: ok"
                             "Native SIMD Adler-32 kernel active: FAIL"))
      (host-newline))
    ;; 2. Known RFC 1950 vectors
    (let ((ok 1))
      (declare (type u32 ok))
      (when (/= (adler32 buf 0) 1) (setq ok 0))
      ;; "Wikipedia"
      (mem-write 8 (+ buf 0) 87) (mem-write 8 (+ buf 1) 105) (mem-write 8 (+ buf 2) 107)
      (mem-write 8 (+ buf 3) 105) (mem-write 8 (+ buf 4) 112) (mem-write 8 (+ buf 5) 101)
      (mem-write 8 (+ buf 6) 100) (mem-write 8 (+ buf 7) 105) (mem-write 8 (+ buf 8) 97)
      (when (/= (adler32 buf 9) #x11E60398) (setq ok 0))
      ;; "123456789"
      (dotimes (i 9) (mem-write 8 (+ buf i) (+ 49 i)))
      (when (/= (adler32 buf 9) #x091E01DE) (setq ok 0))
      (when (= ok 0) (setq *adler-fails* (+ *adler-fails* 1)))
      (host-write-string (if (= ok 1) "Known RFC 1950 vectors: ok"
                             "Known RFC 1950 vectors: FAIL"))
      (host-newline))
    ;; 3. Exhaustive lengths 0..512 bytes (HW vs SW)
    (adler-fill buf 540 17)
    (let ((ok 1))
      (declare (type u32 ok))
      (dotimes (n 513)
        (when (/= (adler32 buf n) (adler32-update-sw 1 buf n))
          (setq ok 0)))
      (when (= ok 0) (setq *adler-fails* (+ *adler-fails* 1)))
      (host-write-string (if (= ok 1) "Exhaustive 0..512B (HW vs SW): ok"
                             "Exhaustive 0..512B (HW vs SW): FAIL"))
      (host-newline))
    ;; 4. All-0xFF overflow stress across NMAX boundaries with max initial (65520, 65520)
    (adler-fill-const buf 17000 #xFF)
    (let ((ok 1)
          (max-init (logior (ash 65520 16) 65520)))
      (declare (type u32 ok max-init))
      (dotimes (i 10)
        (let ((n (aref *adler-nmax-lens* i)))
          (declare (type u32 n))
          (when (/= (adler32 buf n) (adler32-update-sw 1 buf n)) (setq ok 0))
          (when (/= (adler32-update max-init buf n) (adler32-update-sw max-init buf n)) (setq ok 0))))
      (when (= ok 0) (setq *adler-fails* (+ *adler-fails* 1)))
      (host-write-string (if (= ok 1) "NMAX all-0xFF overflow stress: ok"
                             "NMAX all-0xFF overflow stress: FAIL"))
      (host-newline))
    ;; 5. Unaligned guest offsets (+1, +3, +7, +13, +15) over 273B and 6000B
    (adler-fill buf 6100 53)
    (let ((ok 1))
      (declare (type u32 ok))
      (dotimes (oi 5)
        (let ((p (+ buf (aref *adler-unalign-offs* oi))))
          (declare (type u32 p))
          (when (/= (adler32 p 273) (adler32-update-sw 1 p 273)) (setq ok 0))
          (when (/= (adler32 p 6000) (adler32-update-sw 1 p 6000)) (setq ok 0))))
      (when (= ok 0) (setq *adler-fails* (+ *adler-fails* 1)))
      (host-write-string (if (= ok 1) "Unaligned offsets (+1/+3/+7/+13/+15): ok"
                             "Unaligned offsets (+1/+3/+7/+13/+15): FAIL"))
      (host-newline))
    ;; 6. Multi-MiB inputs (2 MiB aligned and 2 MiB + 13B odd tail) + chained incremental
    (let ((big #x200000) (big-odd #x20000D) (ok 1))
      (declare (type u32 big big-odd ok))
      (adler-fill buf big-odd 91)
      (let ((w-big (adler32-update-sw 1 buf big))
            (w-odd (adler32-update-sw 1 buf big-odd)))
        (declare (type u32 w-big w-odd))
        (when (/= (adler32 buf big) w-big) (setq ok 0))
        (when (/= (adler32 buf big-odd) w-odd) (setq ok 0))
        ;; Chained incremental across odd split points
        (let* ((c1 (adler32-update 1 buf 137))
               (c2 (adler32-update c1 (+ buf 137) 10000))
               (c3 (adler32-update c2 (+ buf 10137) (- big-odd 10137))))
          (declare (type u32 c1 c2 c3))
          (when (/= c3 w-odd) (setq ok 0))))
      (when (= ok 0) (setq *adler-fails* (+ *adler-fails* 1)))
      (host-write-string (if (= ok 1) "Multi-MiB (2 MiB + tail) & incremental: ok"
                             "Multi-MiB (2 MiB + tail) & incremental: FAIL"))
      (host-newline))
    ;; 7. zlib-deflate + zlib-inflate end-to-end round-trip using SIMD Adler-32
    (let ((n 32768) (ok 1))
      (declare (type u32 n ok))
      (adler-fill buf n 29)
      (let ((zlen (zlib-deflate buf n zbuf #x10000)))
        (declare (type s32 zlen))
        (if (<= zlen 0)
            (setq ok 0)
            (let ((rlen (zlib-inflate zbuf zlen out #x10000)))
              (declare (type s32 rlen))
              (if (/= rlen n)
                  (setq ok 0)
                  (dotimes (i n)
                    (when (/= (mem-read 8 (+ buf i)) (mem-read 8 (+ out i)))
                      (setq ok 0)))))))
      (when (= ok 0) (setq *adler-fails* (+ *adler-fails* 1)))
      (host-write-string (if (= ok 1) "zlib-deflate/zlib-inflate round-trip: ok"
                             "zlib-deflate/zlib-inflate round-trip: FAIL"))
      (host-newline))
    ;; 8. Dynamic capability probe consistency
    (let ((ok (adler-hw-dynamic-ok-p *adler32-hw-req*)))
      (declare (type u32 ok))
      (when (= ok 0) (setq *adler-fails* (+ *adler-fails* 1)))
      (host-write-string (if (= ok 1) "Dynamic capability probe: ok"
                             "Dynamic capability probe: FAIL"))
      (host-newline))
    (if (= *adler-fails* 0)
        (progn (host-write-string "ALL LOWERED ADLERHW CHECKS PASSED") (host-newline) 0)
        (progn (host-write-string "ADLERHW CHECKS FAILED") (host-newline) 1))))
