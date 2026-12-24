;;;; grid5.lisp - on a Blackwell card, one grid of one EXIT instruction, its QMD 05_00 releasing a word (probe.cmake).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :hostisa.d3dkmt.nv)

(defvar *grid-nv* (make-d3dkmt-nv))
(declaim (type d3dkmt-nv *grid-nv*))
(defvar *grid-exec* (make-d3dkmt-nv-exec))
(declaim (type d3dkmt-nv-exec *grid-exec*))

(defun grid-method (off method value)
  "one method of the compute subchannel at byte OFF of the argument block -> the next offset"
  (declare (type u32 off method value))
  (host-d3dkmt-arg-set32 off (d3dkmt-nv-pb-header 1 method 1 1))
  (host-d3dkmt-arg-set32 (+ off 4) value)
  (+ off 8))

(define-entry main "main" ()
  (let ((g *grid-nv*)
        (ex *grid-exec*))
    (when (= (d3dkmt-nv-open g) 0)
      (host-write-string "SKIP: no NVIDIA WDDM adapter")
      (host-newline)
      (return-from main nil))
    (d3dkmt-nv-query-umdriverprivate g)
    (cond
      ((/= (d3dnv-sm g) 120)
       (host-write-string "SKIP: not an SM120 card")
       (host-newline))
      ((= (d3dkmt-nv-exec-open ex g 65536) 0)
       (host-write-string "d3dkmt_nv: FAIL exec-open")
       (host-newline))
      (t
       (let ((cpu (d3dnvx-cmd-cpu-va ex))
             (gpu (d3dnvx-cmd-gpu-va ex))
             (n 0)
             (i 0)
             (st 0)
             (passed 0))
         (declare (type u64 cpu gpu) (type u32 n i passed) (type s32 st))
         ;; the program at 0x2000: EXIT (opcode 0x94D, guard PT, 89:87 PT, delay 15, no barriers; [MESAGB20X] nak
         ;; sm70_encode.rs), sixteen times, so that a prefetch past the end reads EXIT too
         (host-d3dkmt-arg-clear)
         (loop while (< i 16) do
           (host-d3dkmt-arg-set32 (* i 16) #x0000794D)
           (host-d3dkmt-arg-set32 (+ (* i 16) 4) 0)
           (host-d3dkmt-arg-set32 (+ (* i 16) 8) #x03800000)
           (host-d3dkmt-arg-set32 (+ (* i 16) 12) #x000FDE00)
           (incf i))
         (host-d3dkmt-write-mem (+ cpu #x2000) 0 256)
         (hostisa.nvrm:nvrm-qmd5-init-body host-d3dkmt-arg-get32 host-d3dkmt-arg-set32
                                           0 (+ gpu #x2000) 1 1 1 1 1 1 16)
         (hostisa.nvrm:nvrm-qmd5-set-release-body host-d3dkmt-arg-get32 host-d3dkmt-arg-set32
                                                  0 (+ gpu #x3000) #x5A5A0120)
         (host-d3dkmt-write-mem (+ cpu #x1000) 0 384)
         (host-d3dkmt-write-u32 (+ cpu #x3000) 0)
         (host-d3dkmt-arg-clear)
         (setq n (grid-method n #x0000 #xCEC0))         ; SET_OBJECT
         (setq n (grid-method n #x02A0 1))              ; shared window 1 << 32 (A, B: clcec0.h)
         (setq n (grid-method n #x02A4 0))
         (setq n (grid-method n #x07B0 0))              ; local window 0xFF << 24
         (setq n (grid-method n #x07B4 #xFF000000))
         (incf n (hostisa.nvrm:nvrm-pb-emit-qmd-launch-class-body host-d3dkmt-arg-set32 n (+ gpu #x1000) #xCEC0))
         (incf n (d3dkmt-nv-pb-emit-sem-execute n (d3dnvx-hw-fence-gpu-va ex) 1))
         (host-d3dkmt-write-mem cpu 0 n)
         (setq st (d3dkmt-nv-exec-submit-pb ex 0 n))
         (when (= st 0)
           (setq passed (d3dkmt-nv-exec-wait-hw-fence ex g 1 2000)))
         ;; the grid's release, and the queue's fence behind its WFI
         (let ((spins 0))
           (declare (type u32 spins))
           (loop while (and (/= (host-d3dkmt-read-u32 (+ cpu #x3000)) #x5A5A0120) (< spins 2000000)) do
             (incf spins)))
         (host-write-string (if (and (= passed 1) (= (host-d3dkmt-read-u32 (+ cpu #x3000)) #x5A5A0120))
                                "d3dkmt_nv: PASS"
                                "d3dkmt_nv: FAIL"))
         (host-write-string " submit ")
         (host-write-hex (wrap 32 st) 8)
         (host-write-string " fence ")
         (host-write-udec passed)
         (host-write-string " release ")
         (host-write-hex (host-d3dkmt-read-u32 (+ cpu #x3000)) 8)
         (host-newline))))
    (d3dkmt-nv-exec-close ex g)
    (d3dkmt-nv-close g)))
