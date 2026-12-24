;;;; low.lisp - 3DO evaluated and lowered to C: boots an ARM60 AIF binary with SPORT, 2-node VDL and CLIO IRQs.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.threedo)

(declaim (type (simple-array u32 (113)) *td-aif-words*))

;; 452-byte ARM60 (ARMv3) AIF executable loaded at $00010000:
;; - AIF header ($00..$7F): entry branch to +$80, exit SWI $EF000011 at +$10, base $00010000
;; - Main ($80..$124):
;;     * MADAM SPORT fills VRAM $00200000 (2 KiB) with blue (#x001F), writes a yellow and a green pixel at $00200000 (big-endian: the high half is the left one)
;;     * Builds 2-node VDL chain at $00018000 (120 lines VRAM + 120 lines red bg fill)
;;     * Installs ARM IRQ vector at $00000018 -> $00010180
;;     * Starts CLIO Timer 1 (period 5000, auto-reload) + enables INT0 V0 (bit 0) & T1 (bit 3)
;;     * Writes sentinel $3D000042 at $00000800, clears CPSR.I, spins
;; - IRQ handler ($180..$1C0): clears CLIO INT0, increments $00000804 (V0) and $00000808 (T1), returns via SUBS PC, LR, #4
(defparameter *td-aif-words*
  (make-array 113 :element-type 'u32 :initial-contents
    '(;; AIF header (32 words: $00..$7C)
      #xE1A00000 #xE1A00000 #xE1A00000 #xEA00001B
      #xEF000011 #x00000200 #x00000000 #x00000000
      #x00000040 #x00000000 #x00010000 #x00000000
      #x00000000 #x00000000 #x00000000 #x00000000
      #x00000000 #x00000000 #x00000000 #x00000000
      #x00000000 #x00000000 #x00000000 #x00000000
      #x00000000 #x00000000 #x00000000 #x00000000
      #x00000000 #x00000000 #x00000000 #x00000000
      ;; Main ($80..$124)
      #xE59F40B8 #xE59F50B8 #xE59F00B8 #xE5840044
      #xE3A01000 #xE5841050 #xE3A02001 #xE584204C
      #xE59F60A4 #xE59F00A4 #xE5860000 #xE59F70A0
      #xE59F00A0 #xE5870000 #xE5876004 #xE5876008
      #xE2870020 #xE587000C #xE59F008C #xE5870020
      #xE5871024 #xE5871028 #xE587102C #xE59F007C
      #xE5870030 #xE5857030 #xE3A00003 #xE5850034
      #xE59F006C #xE5810018 #xE59F0068 #xE5850108
      #xE585010C #xE3A00002 #xE5850208 #xE5850200
      #xE3A00009 #xE5850048 #xE59F004C #xE5810800
      #xE321F053 #xEAFFFFFE
      ;; Padding ($128..$13C)
      #xE1A00000 #xE1A00000 #xE1A00000 #xE1A00000 #xE1A00000 #xE1A00000
      ;; Literal pool ($140..$16C)
      #x03300000 #x03400000 #x001F001F #x00200000
      #x03E07FE0 #x00018000 #x00020078 #x00000278
      #xC0FF0000 #xEA004058 #x00001388 #x3D000042
      ;; Padding ($170..$17C)
      #x00000000 #x00000000 #x00000000 #x00000000
      ;; IRQ handler ($180..$1C0)
      #xE92D000F #xE59F0034 #xE5901040 #xE5801044
      #xE3A02000 #xE3110001 #x15923804 #x12833001
      #x15823804 #xE3110008 #x15923808 #x12833001
      #x15823808 #xE8BD000F #xE25EF004 #x00000000
      #x03400000)))

(define-entry main "main" ()
  (setq *rom-size* 0)
  (dotimes (i +dram-size+) (mem-write 8 (+ +dram+ i) 0))
  (dotimes (i +vram-size+) (mem-write 8 (+ +vram+ i) 0))
  (let ((buf (stage-alloc 452)))
    (dotimes (i 113)
      (mem-write 32 (+ buf (* i 4)) (aref *td-aif-words* i) :be))
    (let ((rc (image-load-bytes buf 452)))
      (declare (type s32 rc))
      (say 0 "aif rc " (udec rc) ", entry " (hex *entry* 8))))
  (td-power-on 0)
  (setq *hash-every* 1)
  (dotimes (f 2)
    (setq *frame-limit* (+ *frames* 1) *td-stop* 0)
    (td-run))
  (say 0 "frames " (udec *frames*)
       ", sentinel " (hex (td-peek32 #x0800) 8)
       ", v0 " (udec (td-peek32 #x0804))
       ", t1 " (udec (td-peek32 #x0808)))
  ;; Verify pixels: (0,0) yellow, (1,0) green, (10,0) blue SPORT fill, (10,180) red VDL node 1
  (say 0 "pixels p0 " (hex (screen-pixel 0 0) 6)
       " p1 " (hex (screen-pixel 1 0) 6)
       " top " (hex (screen-pixel 10 0) 6)
       " bot " (hex (screen-pixel 10 180) 6)))
