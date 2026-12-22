;;;; fpmodea64.lisp - A64 host FP mode switching (FPCR), chain-entry offset, and :v128 trap check encoding
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :rec)

(defun a64fp-word (at)
  (logior (aref *rec-code* at) (ash (aref *rec-code* (+ at 1)) 8)
          (ash (aref *rec-code* (+ at 2)) 16) (ash (aref *rec-code* (+ at 3)) 24)))

(defun a64fp-check (label from expected)
  (let ((n (length expected)))
    (unless (= (- *rec-pos* from) (* 4 n))
      (error "~A: expected ~D bytes, got ~D" label (* 4 n) (- *rec-pos* from)))
    (loop for w in expected for i from 0 do
      (let ((got (a64fp-word (+ from (* 4 i)))))
        (unless (= got w)
          (error "~A word ~D: expected #x~8,'0X, got #x~8,'0X" label i w got))))
    (format t "~A: ok (~D words)~%" label n)))

;; 1. Host constants
(format t "a64 fp constants: reset=#x~X entry_bytes=~D~%"
        (rec-host-fp-reset-word) (rec-host-fp-mode-entry-bytes))
(unless (and (= (rec-fp-reset-word) 0)
             (= (rec-host-fp-reset-word) 0)
             (= (rec-host-fp-mode-entry-bytes) 12))
  (error "unexpected A64 FP host constants"))

;; 2. rec-fp-mode-load: fixed 3 words (MOVZ X16, lo16; MOVK X16, hi16, LSL #16; MSR FPCR, X16)
;; FPCR FZ=bit 24 + RMode=3 (RZ, bits 23:22) = #x01C00000
(rec-begin-insn)
(let ((p *rec-pos*))
  (rec-fp-mode-load #x01C00000)
  (a64fp-check "fp-mode-load rtz+fz" p '(#xD2800010 #xF2A03810 #xD51B4410)))

(let ((p *rec-pos*))
  (rec-fp-mode-load 0)
  (a64fp-check "fp-mode-load reset" p '(#xD2800010 #xF2A00010 #xD51B4410)))

;; 3. rec-vtrap-check: UMOV X16, V3.D[0]; UMOV X17, V3.D[1]; ORR X16, X16, X17; CBNZ X16, #0
(let ((p *rec-pos*))
  (let ((end (rec-vtrap-check 3)))
    (unless (= end *rec-pos*)
      (error "rec-vtrap-check return offset mismatch"))
    (a64fp-check "vtrap-check v3" p '(#x4E083C70 #x4E183C71 #xAA110210 #xB5000010))))

;; 4. Prologue / epilogue / chain-entry offset delta with non-reset chain mode
(setq *rec-pc-bytes* 4 *rec-pc-at* 2048 *rec-npc-at* 2052 *rec-chain* 1
      *rec-cell-now* 0 *rec-native-before* 1 *rec-chain-guard* -1 *rec-cell-per-inst* 0 *rec-exit* 0
      *rec-nalias* 0 *rec-gprs* 0 *rec-gprs-held* 0 *rec-aot* 0)

(setq *rec-fp-chain-word* +rec-fp-reset+)
(let* ((e0 (rec-emit-prologue))
       (pro0 (- *rec-pos* e0))
       (link0-start *rec-pos*))
  (rec-emit-link 1 1)
  (let ((add-w0 nil))
    ;; Find the ADD X10, X10, #imm12 right before BR X10 (#xD61F0140)
    (loop for p from link0-start below *rec-pos* by 4 do
      (when (= (a64fp-word p) #xD61F0140)
        (setq add-w0 (a64fp-word (- p 4)))))
    (setq *rec-fp-chain-word* #x01C00000)
    (let* ((e1 (rec-emit-prologue))
           (pro1 (- *rec-pos* e1))
           (link1-start *rec-pos*))
      (rec-emit-link 1 1)
      (let ((add-w1 nil))
        (loop for p from link1-start below *rec-pos* by 4 do
          (when (= (a64fp-word p) #xD61F0140)
            (setq add-w1 (a64fp-word (- p 4)))))
        (let ((epi-delta (- e1 e0))
              (pro-delta (- pro1 pro0))
              (imm0 (ldb (byte 12 10) add-w0))
              (imm1 (ldb (byte 12 10) add-w1)))
          (format t "a64 chain deltas: epilogue=+~D prologue=+~D chain_entry=+~D (~D->~D)~%"
                  epi-delta pro-delta (- imm1 imm0) imm0 imm1)
          (unless (and (= epi-delta 12) (= pro-delta 12) (= (- imm1 imm0) 12))
            (error "A64 FP chain-mode byte deltas wrong")))))))

;; 5. Mode state tracking: deduplication, C call reset/restore, and clobber reload
(setq *rec-fp-chain-word* #x01C00000)
(rec-emit-prologue)
(let ((p0 *rec-pos*))
  (rec-fp-ensure #x01C00000)
  (let ((same (- *rec-pos* p0)))
    (rec-fp-ensure +rec-fp-reset+)
    (let ((to-reset (- *rec-pos* (+ p0 same))))
      (rec-fp-ensure +rec-fp-reset+)
      (let ((same-reset (- *rec-pos* (+ p0 same to-reset))))
        (rec-fp-restore-chain)
        (let ((back (- *rec-pos* (+ p0 same to-reset same-reset))))
          (rec-fp-note-clobbered)
          (let ((p1 *rec-pos*))
            (rec-fp-ensure #x01C00000)
            (let ((reloaded (- *rec-pos* p1)))
              (format t "a64 state bytes: same=~D to_reset=~D same_reset=~D back=~D clobber_reload=~D~%"
                      same to-reset same-reset back reloaded)
              (unless (and (= same 0) (= to-reset 12) (= same-reset 0) (= back 12) (= reloaded 12))
                (error "A64 FP mode state machine emitted wrong switch sizes")))))))))
