;;;; dsp_ucode.lisp - DSP ucode HashEctor CRC classification, startup mails, and unknown reporting (#3935, #4195, [DOLPHIN]).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;; Copyright 2026 the ScarletNX contributors
;;;;
;;;; Loops over all 30 HashEctor CRCs from [DOLPHIN] Source/Core/Core/HW/DSPHLE/UCodes/UCodes.cpp
;;;; (UCodeFactory), verifies startup and probe mails, confirms unknown CRCs of former size/signature
;;;; fallback shapes stay kind 0, and confirms each unknown CRC is reported once at log level 1.

(in-package :sys.gc)

(defun r16 (pa) (gc-read16 pa))
(defun w16 (pa v) (gc-write16 pa v))
(defun w32 (pa v) (gc-write32 pa v))
(defun send-mail (m)
  (w16 #x0C005000 (logand (ash m -16) #xFFFF))
  (w16 #x0C005002 (logand m #xFFFF)))
(defun read-mail ()
  (let ((hi (r16 #x0C005004)))
    (if (= (ldb (byte 1 15) hi) 0)
        0
        (logior (ash (logand hi #x7FFF) 16) (r16 #x0C005006)))))
(defun pass (cycles) (setq *now* (+ *now* cycles)) (run-events))

(defun craft-iram (addr len target-crc &optional tag16)
  "fill LEN bytes (>= 16) at ADDR with zero bytes (plus optional aligned big-endian TAG16 at +0)
   and an 11-byte suffix whose HashEctor equals TARGET-CRC"
  (dotimes (i len) (gc-write8 (+ addr i) 0))
  (when tag16
    (gc-write8 addr (logand (ash tag16 -8) #xFF))
    (gc-write8 (+ addr 1) (logand tag16 #xFF)))
  ;; HashEctor is linear over GF(2): diff = target ^ HashEctor(prefix || 11 zero bytes).
  (let* ((base (dsp-iram-crc32 addr len))
         (diff (logxor target-crc base))
         (tail (+ addr (- len 11))))
    ;; Byte k (0..10) of the 11-byte suffix rotates left by 3*(11-k) mod 32:
    ;; k=10..2 cover bits 3..29 (3 bits each), k=1 covers bits 30,31,0, k=0 covers bits 1,2.
    (gc-write8 tail (logand (ash diff -1) 3))
    (gc-write8 (+ tail 1) (logior (logand (ash diff -30) 3) (ash (logand diff 1) 2)))
    (loop for k from 2 to 10
          for pos = (* 3 (- 11 k))
          do (gc-write8 (+ tail k) (logand (ash diff (- pos)) 7))))
  (let ((got (dsp-iram-crc32 addr len)))
    (unless (= got target-crc)
      (error "craft-iram: got CRC ~8,'0X, want ~8,'0X" got target-crc))))

(defun boot-ucode-by-crc (crc &key (len #x0400) tag16 (reset t))
  "craft LEN-byte IRAM with HashEctor CRC, boot via INIT loader -> (kind boot-mail second-mail)"
  (when reset
    (gc-reset)
    (w32 #x0C003000 #xFFFFFFFF)
    (w16 #x0C00500A #x0100)
    (read-mail)) ; drain #x80544348
  (craft-iram #x00020000 len crc tag16)
  (send-mail #x80F3A001) (send-mail #x00020000)
  (send-mail #x80F3A002) (send-mail len)
  (send-mail #x80F3C002) (send-mail #x00000000)
  (send-mail #x80F3B002) (send-mail #x00000000)
  (send-mail #x80F3D001) (send-mail #x00000010)
  (let* ((kind *dsp-ucode-kind*)
         (m1 (read-mail)))
    (w16 #x0C00500A #x0180)
    (pass 4000)
    (let ((m2 (read-mail)))
      (list kind m1 m2))))

(defun check-case (label crc want-kind want-m2 &key (len #x0400) tag16 probe-mail want-probe (reset t))
  (let* ((res (boot-ucode-by-crc crc :len len :tag16 tag16 :reset reset))
         (kind (first res)) (m1 (second res)) (m2 (third res))
         (pm 0))
    (unless (and (= kind want-kind) (= m1 #x5CD10000) (= m2 want-m2))
      (error "~A (CRC ~8,'0X): got kind=~D m1=~8,'0X m2=~8,'0X, want kind=~D m1=5CD10000 m2=~8,'0X"
             label crc kind m1 m2 want-kind want-m2))
    (when probe-mail
      (w16 #x0C00500A #x0180)
      (send-mail probe-mail)
      (setq pm (read-mail))
      (unless (= pm want-probe)
        (error "~A (CRC ~8,'0X) probe ~8,'0X: got ~8,'0X, want ~8,'0X"
               label crc probe-mail pm want-probe)))
    (format t "~A (~8,'0X): kind=~D boot=~8,'0X ready=~8,'0X~:[~; probe=~8,'0X~]~%"
            label crc kind m1 m2 probe-mail pm)))

;; All 30 CRCs in [DOLPHIN] DSPHLE/UCodes/UCodes.cpp (UCodeFactory)
(let ((table '((#x65D6CC6F 3)                                                   ; CARD (1)
               (#xDD7E72D5 4)                                                   ; GBA (1)
               ;; Zelda / JAudio (14)
               (#x86840740 2) (#x6CA33A6D 2) (#xD643001F 2) (#x6BA3B3EA 2)
               (#x24B22038 2) (#x2FCDF1EC 2) (#xDF059F68 2) (#x4BE6A5CB 2)
               (#x267FD05A 2) (#x42F64AC4 2) (#x56D36052 2) (#x6C3F6F94 2)
               (#xB7EB9A9C 2) (#xEAEB38CC 2)
               ;; AX (6)
               (#x3AD3B7AC 1) (#x3DAF59B9 1) (#x4E8A8B21 1) (#x07F88145 1)
               (#xE2136399 1) (#x3389A79E 1)
               ;; AXWii (8)
               (#x2EA36CE6 1) (#x5EF56DA3 1) (#x347112BA 1) (#xFA450138 1)
               (#xADBC06BD 1) (#x4CC52064 1) (#xD9C4BF34 1) (#x7699AF32 1)))
      (checked 0))
  (setq *fmt-verbose* 0)
  (dolist (entry table)
    (let* ((crc (first entry)) (want-kind (second entry))
           (want-m2 (if (= want-kind 2) #x08881111 0))
           (res (boot-ucode-by-crc crc)))
      (unless (and (= (first res) want-kind) (= (second res) #x5CD10000) (= (third res) want-m2))
        (error "table CRC ~8,'0X: got ~S, want kind=~D boot=5CD10000 ready=~8,'0X"
               crc res want-kind want-m2))
      (setq checked (+ checked 1))))
  (format t "all-table-crcs: ~D/30 passed~%" checked))

;; Protocol probes for CARD, GBA, AX, AXWii, and Zelda (including #xF355 tag)
(check-case "card"       #x65D6CC6F 3 0 :probe-mail #xFF000000 :want-probe #x00000001)
(check-case "gba"        #xDD7E72D5 4 0 :probe-mail #x00000000 :want-probe #x5CD10003)
(check-case "ax-1"       #x3AD3B7AC 1 0 :probe-mail #x00000000 :want-probe 0)
(check-case "axwii-1"    #x347112BA 1 0 :probe-mail #x00000000 :want-probe 0)
(check-case "zelda-f355" #x4BE6A5CB 2 #x73551111 :tag16 #xF355)

;; Unknown CRCs must NOT be guessed by size/signature and must report once per distinct CRC at level 1
(gc-reset)
(w32 #x0C003000 #xFFFFFFFF)
(w16 #x0C00500A #x0100)
(read-mail)
(setq *fmt-verbose* 1 *dsp-said* 1) ; suppress generic first-mail banner so only unknown ucode lines print
(check-case "unk-small-card-sz"  #x11111111 0 0 :len #x00C0 :reset nil)
(check-case "unk-small-card-dup" #x11111111 0 0 :len #x00C0 :reset nil)
(check-case "unk-gba-sz"         #x22222222 0 0 :len #x01A0 :reset nil)
(check-case "unk-zelda-sig-8888" #x33333333 0 0 :len #x1CE0 :tag16 #x8888 :reset nil)
(check-case "unk-zelda-sig-f355" #x44444444 0 0 :len #x1CE0 :tag16 #xF355 :reset nil)
(check-case "dropped-old"        #x97A779C2 0 0 :len #x0400 :reset nil)
(format t "unknown-said: ~D~%" *dsp-unknown-said*)
