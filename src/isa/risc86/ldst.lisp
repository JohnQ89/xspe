;;;; ldst.lisp - AMD Zen RISC86 segmented Load/Store (LdOp, StOp, StNOp) semantics.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Modelled after [ZENTOOL] (ucode.h struct LdStOp, parse.c, disas.c,
;;;; test/stop.sh), [AOHPM] Table 3.4 and [US6336178B1]:
;;;;   - Address = reg[reg1] + (if op3=0 then reg[reg0] else 0) + disp
;;;;     where disp = imm * (4 if wordsz=1 and width=0, 8 if wordsz=1 and width=1, else 1).
;;;;   - Segment (bits 13:10): ls (6, linear), ms (5, MSR/internal), ps (9, physical), vs (0).
;;;;   - ldst (bit 45): 1 = load into reg[reg2] (32-bit zero-extended or 64-bit),
;;;;                    0 = store reg[reg2] into segment[addr].
;;;;   - OPCLASS_STN (#b100, .p suffix) suppresses memory faults.

(in-package :isa.risc86)

(defun risc86-ldst-ea (cpu reg1 reg0 op3 imm wordsz width)
  "Compute segmented effective address for LdStOp."
  (declare (type risc86-cpu cpu) (type u8 reg1 reg0 op3 wordsz width) (type u64 imm))
  (let* ((base (risc86-get-r cpu reg1))
         (idx (if (= op3 0) (risc86-get-r cpu reg0) 0))
         (scale (if (= wordsz 0) 1 (if (/= width 0) 8 4)))
         (disp (wrap 64 (* imm scale))))
    (declare (type u64 base idx scale disp))
    (wrap 64 (+ (wrap 64 (+ base idx)) disp))))

(defun risc86-ldst-exec (cpu seg reg2 reg1 reg0 op3 imm wordsz width ldst non-faulting)
  "Execute a LdStOp load (LDST=1) or store (LDST=0) against segment SEG."
  (declare (type risc86-cpu cpu)
           (type u8 seg reg2 reg1 reg0 op3 wordsz width ldst non-faulting)
           (type u64 imm))
  (let ((ea (risc86-ldst-ea cpu reg1 reg0 op3 imm wordsz width)))
    (declare (type u64 ea))
    (if (/= ldst 0)
        (let ((v (risc86-seg-read cpu seg ea width non-faulting)))
          (declare (type u64 v))
          (when (= (risc86-exc cpu) +exc-none+)
            (risc86-set-r cpu reg2 v)))
        (risc86-seg-write cpu seg ea (risc86-get-r cpu reg2) width non-faulting)))
  0)

;;; ---- LdStOp DEFINSNs across OPCLASS_LD (#b010), OPCLASS_ST (#b101), OPCLASS_STN (#b100) ---

(defrisc86 ldop +opclass-ld+ +op-ld+ t
  "Load-unit segmented LdStOp (OPCLASS_LD #b010; [ZENTOOL] ucode.h, [AOHPM] Table 3.4)")

(definsn risc86 ldop
  ".. 010 0000 ......... ldst:1 width:1 size:2 .... op3:1 . reg2:5 reg1:5 reg0:5 . wordsz:1 ..... seg:4 imm:10"
  (:asm "ldop" reg2 seg reg1 reg0 imm)
  (:doc "Load-unit segmented LdStOp (OPCLASS_LD #b010; [ZENTOOL])")
  (let ((wq (if (or (/= width 0) (= size 3)) 1 0)))
    (declare (type u8 wq))
    (risc86-ldst-exec cpu seg reg2 reg1 reg0 op3 imm wordsz wq ldst 0)))

(defrisc86 stop +opclass-st+ +op-st+ t
  "Store-unit segmented LdStOp (OPCLASS_ST #b101; [ZENTOOL] parse.c, test/stop.sh)")

(definsn risc86 stop
  ".. 101 0000 ......... ldst:1 width:1 size:2 .... op3:1 . reg2:5 reg1:5 reg0:5 . wordsz:1 ..... seg:4 imm:10"
  (:asm "stop" reg2 seg reg1 reg0 imm)
  (:doc "Store-unit segmented LdStOp (OPCLASS_ST #b101; [ZENTOOL] test/stop.sh)")
  (let ((wq (if (or (/= width 0) (= size 3)) 1 0)))
    (declare (type u8 wq))
    (risc86-ldst-exec cpu seg reg2 reg1 reg0 op3 imm wordsz wq ldst 0)))

(defrisc86 stnop +opclass-stn+ +op-st+ t
  "Non-faulting (.p) Store-unit segmented LdStOp (OPCLASS_STN #b100; [ZENTOOL] test/stop.sh)")

(definsn risc86 stnop
  ".. 100 0000 ......... ldst:1 width:1 size:2 .... op3:1 . reg2:5 reg1:5 reg0:5 . wordsz:1 ..... seg:4 imm:10"
  (:asm "stnop" reg2 seg reg1 reg0 imm)
  (:doc "Non-faulting (.p) Store-unit segmented LdStOp (OPCLASS_STN #b100; [ZENTOOL])")
  (let ((wq (if (or (/= width 0) (= size 3)) 1 0)))
    (declare (type u8 wq))
    (risc86-ldst-exec cpu seg reg2 reg1 reg0 op3 imm wordsz wq ldst 1)))
