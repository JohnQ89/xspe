;;;; compute.lisp - the raw compute dispatch (src/isa/adreno/compute.lisp) and its program (csprog.lisp) against turnip's own on the a830.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The reference is turnip's vkCmdDispatch of tests/isa/adreno/bringup/tucomp.comp (4 workgroups of 64), captured
;;;; on the POCO F8 Pro with FD_RD_DUMP=full and decoded by Mesa's cffdump: its CS registers' values, its storage
;;;; buffer's descriptor (the capture file's bytes), and five of its program's instruction words. Ours, given the
;;;; capture's addresses, must write the same: every CS register (but SP_CS_CNTL_0's EARLYPREAMBLE: ours has no
;;;; preamble), the descriptor's 16 dwords, the words of the instructions both programs share. The a610 refuses.

(in-package :isa.adreno)

(setq *kmd-trace* nil)
(defvar *k* (make-kmd))
(setf (aref (kmd-map *k*) 0) (host-adreno-map 0 0 16384))

;; turnip's instructions (hi lo) and ours that are the same instruction: the program's own words, and the shl and
;; the add as turnip writes them (r48.x the shl's destination, the add's (ss) and (nop3) fields)
(when (= (adreno-chip) 8)
  (dolist (c (list (list "shl.b r48.x, r48.x, 6" #x46d000c0 #x200600c0
                         (ir3-encode "shl.b" :full 1 :dst #xc0 :src1 (csp-gpr #xc0) :src2 (csp-imm 6)))
                   (list "(ss)(nop3) add.u r0.x, r48.x, (last)r0.x" #x42181800 #x040000c0
                         (ir3-encode "add.u" :full 1 :ss 1 :src1_r 1 :src2_r 1 :dst 0 :src1 (csp-gpr #xc0)
                                     :src2 (csp-gpr 0 1)))
                   (list "(rpt2)nop (its second)" #x00000200 #x00000000 (second (csp-program)))
                   (list "stib.b.untyped.1d.u32.1.imm.base0 r0.w, r0.x, 0 (its store)" #xc0260003 #x00674100
                         (nth 10 (csp-program)))
                   (list "end (its last)" #x03000000 #x00000000 (car (last (csp-program))))))
    (destructuring-bind (text hi lo ours) c
      (format t "~A: ~:[MISMATCH ~16,'0X~;turnip's word~]~%" text (= ours (logior (ash hi 32) lo)) ours))))

;; the registers a dispatch writes, from its stream: ((offset . value) ...) in order
(defun stream-writes (from to)
  (let ((m (aref (kmd-map *k*) 0)) (i from) (out nil))
    (loop while (< i to)
          do (let ((h (host-adreno-map-read32 m (* 4 i))))
               (cond ((= (ldb (byte 4 28) h) 4)
                      (let ((reg (ldb (byte 19 8) h)) (n (ldb (byte 7 0) h)))
                        (dotimes (j n) (push (cons (+ reg j) (host-adreno-map-read32 m (* 4 (+ i 1 j)))) out))
                        (setq i (+ i 1 n))))
                     ((= (ldb (byte 4 28) h) 7)
                      (let ((op (ldb (byte 7 16) h)) (n (ldb (byte 14 0) h)))
                        (push (list :op op (loop for j from 1 to n collect (host-adreno-map-read32 m (* 4 (+ i j))))) out)
                        (setq i (+ i 1 n))))
                     (t (format t "dword ~D: ~8,'0X is no packet~%" i h) (setq i to)))))
    (nreverse out)))

;; 18 instructions: turnip's count before it pads them with nops (its program's listing, shps to end)
(let ((end (adreno-compute-dispatch *k* 0 0 #x4000035680 18 #x4000056000 4 1 2 *acs-no-consts* 0)))
  (if (= end 0)
      (format t "dispatch: refused~%")
      (let ((w (stream-writes 0 end)) (bad 0))
        ;; turnip's CS state (cffdump's decode of the capture): offset, value; SP_CS_CNTL_0 less EARLYPREAMBLE
        (dolist (e '((#xab00 . 5) (#xa9cd . #x101) (#xa9bb . #x105) (#xa9b0 . #x80104080) (#xa9bc . 2)
                     (#xa9b3 . 0) (#xa9b4 . #x00035680) (#xa9b5 . #x40) (#xa9b6 . 0) (#xa9b7 . 0) (#xa9b8 . 0)
                     (#xa9b9 . #x80000000) (#xa9bd . 0) (#xa9c5 . 0) (#xa9b1 . 1) (#xa9db . #x44400afc) (#xa9c6 . 0)
                     (#xa9c2 . #x00fcfcc0) (#xa9c3 . #x81fc) (#xa9be . 0) (#xa9e8 . #x00056003) (#xa9e9 . #x40)
                     (#xa9d4 . #xff) (#xa9d5 . #x100) (#xa9d6 . 0) (#xa9d7 . 1) (#xa9d8 . 0) (#xa9d9 . 1)
                     (#xa9da . 0) (#xa9df . #xfc)))
          (let ((ours (cdr (find (car e) (remove-if-not #'consp (remove-if (lambda (x) (keywordp (car x))) w))
                                 :key #'car :from-end t))))
            (unless (eql ours (cdr e))
              (setq bad (+ bad 1))
              (format t "register ~4,'0X: ours ~A, turnip's ~8,'0X~%" (car e) (and ours (format nil "~8,'0X" ours))
                      (cdr e)))))
        (format t "dispatch: ~D dwords, ~:[~D registers differ~;every CS register turnip's~]~%" end (= bad 0) bad)
        (format t "SP_UPDATE_CNTL in order: ~{~X~^ ~}~%"
                (loop for x in w when (and (consp x) (eql (car x) #xab1f)) collect (cdr x)))
        (dolist (x w)
          (when (eq (car x) :op)
            (format t "packet ~2,'0X:~{ ~8,'0X~}~%" (second x) (third x)))))))

;; a program 64 bytes beside a unit of 16 instructions: the a830 would run others
(format t "a program beside its place: ~D~%" (adreno-compute-dispatch *k* 0 0 #x40000356C0 18 #x4000056000 4 1 2 *acs-no-consts* 0))

;; the descriptor: turnip's 16 dwords, read from the capture file at 0x4000056000, for 1024 bytes at 0x4000057000
(let ((m (host-adreno-map 0 0 64)))
  (if (= (adreno-buffer-descriptor m 0 #x4000057000 1024) 0)
      (format t "descriptor: refused~%")
  (let ((ours (loop for i below 16 collect (host-adreno-map-read32 m (* 4 i))))
        (turnip (append '(#x00057000 #x00180040 #x00000200 #x00358c18) (make-list 12 :initial-element 0))))
    (format t "descriptor: ~:[MISMATCH~% ours   ~{~8,'0X~^ ~}~% turnip ~{~8,'0X~^ ~}~;turnip's 16 dwords~*~*~]~%"
            (equal ours turnip) ours turnip))))
