;;;; qmd5.lisp - the words of a QMD 05_00 with a release, field by field against clcec0qmd.h.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :hostisa.nvrm)

(defun check-word (words i want)
  (unless (= (aref words i) want)
    (error "qmd5: word ~D is ~8,'0X, not ~8,'0X" i (aref words i) want)))

(let ((words (make-array 96 :element-type 'u32 :initial-element #xFFFFFFFF)))
  (macrolet ((get32 (o) `(aref words (ash ,o -2)))
             (set32 (o v) `(setf (aref words (ash ,o -2)) ,v)))
    (nvrm-qmd5-init-body get32 set32 0 #x123456780 2 3 4 5 6 7 16)
    (nvrm-qmd5-set-release-body get32 set32 0 #x1ABCDEF00 #xCAFE0005))
  (check-word words 4 #x011F0000)          ; GROUP_ID 149:144, TYPE 153:151
  (check-word words 9 #x0000000B)          ; RELEASE0 288 ENABLE, 290:289 ONE_WORD, 291 SYSMEMBAR
  (check-word words 14 #x30500100)         ; 456 call limit, 471:468 = 5, 476 477 invalidate
  (check-word words 15 #xABCDEF00)         ; RELEASE0 address 511:480
  (check-word words 16 #x00000001)         ; ... and 536:512
  (check-word words 17 #xCAFE0005)         ; payload 575:544
  (check-word words 19 #x00010000)         ; CWD_MEMBAR_TYPE 625:624
  (check-word words 32 #x12345678)         ; program >> 4, 1055:1024
  (check-word words 33 #x00000000)
  (check-word words 34 #x00060005)         ; threads 0 and 1
  (check-word words 35 #x00001007)         ; threads 2 (1127:1120), registers 16 at 1136:1128
  (check-word words 36 #x00B40800)         ; SM_CONFIG min 1, max 26, target 1 (1163..1180)
  (check-word words 39 #x00000002)         ; grid width 1279:1248
  (check-word words 40 #x00000003)
  (check-word words 41 #x00000004)
  (check-word words 95 0))
(format t "qmd5: the words of QMD 05_00 ok~%")
