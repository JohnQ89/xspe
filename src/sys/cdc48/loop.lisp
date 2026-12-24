;;;; loop.lisp - the 1604 and 3000 series' reset, step (with the channels' ticks) and slice.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cdc48)

(defun power-on (&optional (clear-core 1) (start 0) (keys 1) (bank 0))
  "reset the processor, core (if CLEAR-CORE=1), the banks, the pages, storage protect and the channels"
  (declare (type u8 clear-core keys bank) (type u32 start))
  (setq *insns* 0 *slices* 0 *insn-limit* 0 *slice-limit* 0 *stop* 0 *slice-done* 0)
  (when (= clear-core 1) (clear-core))
  (io-reset)
  (let ((cpu *cpu*) (b (logand bank 7)))
    (declare (type cdc48 cpu) (type u8 b))
    (cdc48-init-cpu cpu keys)
    ;; the Page Index File: the logical pages 0 to 15 are bank B's 2K frames, present and writable
    (dotimes (p 16)
      (setf (aref (cdc48-pif cpu) p) (logior #x100 (+ (* b 16) p))))
    (setf (cdc48-ob cpu) b
          (cdc48-ib cpu) b
          (cdc48-reloc cpu) 0
          (cdc48-protect cpu) 0
          (cdc48-bounds-lo cpu) 0
          (cdc48-bounds-hi cpu) +mwords+)
    (macrolet ((start-cpu () `(,(cdc48-sym (model-name) "START") cpu start))) (start-cpu)))
  nil)

(defun cpu-step (cpu)
  "an instruction, and a word of each active channel"
  (declare (type cdc48 cpu))
  (macrolet ((step-cpu () `(,(cdc48-sym (model-name) "STEP") cpu))) (step-cpu))
  (setq *insns* (wrap 64 (+ *insns* 1)))
  (tick-channels)
  nil)

(defun cpu-run (max-steps)
  "run up to MAX-STEPS instructions until stop, fault, refusal, or limit -> steps executed"
  (declare (type u32 max-steps))
  (let ((cpu *cpu*))
    (declare (type cdc48 cpu))
    (run-slice (*stop* *slice-done* *insns* *insn-limit* *slices* *slice-limit* max-steps)
        (/= (cdc48-stop cpu) +stop-run+)
        (/= (cdc48-exc cpu) 0)
        (cpu-step cpu))))
