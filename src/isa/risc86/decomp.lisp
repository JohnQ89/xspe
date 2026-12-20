;;;; decomp.lisp - declarative x86-64 -> RISC86 OpQuad decomposition & znver cost bridge.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Maps x86-64 instruction forms to declarative AMD Zen RISC86 OpQuad sequences
;;;; (4 uops + seqword per quad) and derives core:cost-entry facts (latency,
;;;; reciprocal throughput, active uops, port mask) directly via RISC86-ANALYZE-QUADS.
;;;;
;;;; Entries carry an explicit :source tag:
;;;;   :zentool  uop form verified directly against [ZENTOOL] tests/docs
;;;;   :rom      extracted offline from a Zen microcode ROM via tools/risc86/rom_decomp.py
;;;;   :model    structural decomposition from [AOHPM] / AMD Zen SOG (replaceable by :rom)
;;;;
;;;; No raw vendor microcode ROM bytes are committed here (docs/design.md).

(in-package :isa.risc86)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *risc86-x86-decomps* nil
    "Alist of x86-64 -> RISC86 OpQuad decompositions:
     (name . (:xclass KEY :source SRC :doc STR :quads ((op0 op1 op2 op3 seq) ...))).")

  (defun %r86-register-decomp (name xclass source doc quads)
    (let ((entry (cons name (list :xclass xclass :source source :doc doc :quads quads))))
      (setq *risc86-x86-decomps*
            (cons entry (remove name *risc86-x86-decomps* :key #'car :test #'eq)))
      name))

  (defun risc86-decomp-find (name)
    "Look up declared x86-64 -> RISC86 decomposition by symbol NAME."
    (cdr (assoc name *risc86-x86-decomps* :test #'eq)))

  (defun risc86-decomp-analyze (name gen)
    "Load declared x86-64 -> RISC86 OpQuads for NAME into a fresh CPU and analyze for Zen GEN (1..5)."
    (let ((rec (risc86-decomp-find name)))
      (unless rec (return-from risc86-decomp-analyze nil))
      (let* ((quads (getf rec :quads))
             (cpu (make-risc86-cpu))
             (rep (make-risc86-cost-report))
             (idx 0))
        (risc86-reset cpu)
        (dolist (q quads)
          (setq idx (risc86-emit-quad cpu idx
                                      (first q) (second q) (third q) (fourth q) (fifth q))))
        (risc86-analyze-quads cpu 0 (max 1 (length quads)) gen rep))))

  (defun risc86-decomp-cost-entry (name gen)
    "Derive a core:cost-entry from NAME's RISC86 OpQuad decomposition on Zen GEN (1..5)."
    (let ((rep (risc86-decomp-analyze name gen)))
      (unless rep (return-from risc86-decomp-cost-entry nil))
      (let ((rec (risc86-decomp-find name)))
        (make-cost-entry
         :lat (r86c-crit-lat rep)
         :rtp (/ (float (r86c-rtp-mcyc rep) 1.0d0) 1000.0d0)
         :uops (r86c-uops rep)
         :ports (risc86-port-mask-string (r86c-port-mask rep))
         :src (getf rec :source)))))

  (defun risc86-decomp-compare-znver (name gen)
    "Compare RISC86-derived cost for NAME on Zen GEN against the loaded znver<GEN> cost-model row.
Returns plist (:name :xclass :derived-lat :derived-rtp :derived-uops :derived-ports
               :znver-lat :znver-rtp :znver-uops :znver-ports) or NIL if unknown."
    (let* ((rec (risc86-decomp-find name))
           (derived (and rec (risc86-decomp-cost-entry name gen))))
      (unless derived (return-from risc86-decomp-compare-znver nil))
      (let* ((xclass (getf rec :xclass))
             (zname (format nil "ZNVER~D" gen))
             (zm (find-cost-model zname nil))
             (ze (and zm xclass (cost-entry-for zm xclass :x))))
        (list :name name
              :xclass xclass
              :derived-lat (cost-lat derived)
              :derived-rtp (cost-rtp derived)
              :derived-uops (cost-uops derived)
              :derived-ports (cost-ports derived)
              :znver-lat (and ze (cost-lat ze))
              :znver-rtp (and ze (cost-rtp ze))
              :znver-uops (and ze (cost-uops ze))
              :znver-ports (and ze (cost-ports ze)))))))

(defmacro defx86decomp (name (&key xclass (source :model) (doc "")) &body quad-forms)
  "Declare an x86-64 -> RISC86 OpQuad decomposition (each QUAD-FORM evaluates to a 5-element
list (op0 op1 op2 op3 seq))."
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (%r86-register-decomp ',name ,xclass ,source ,doc (list ,@quad-forms))))

;;; ---- Fast-path 1-uop & multi-uop x86-64 -> RISC86 decompositions --------------------------

(defx86decomp x86-add-rr (:xclass :alu :source :zentool
                          :doc "ADD r64, r64 -> 1 RegOp (add.ss rax, rax, rbx)")
  (list (risc86-enc-regop +op-add+ +reg-rax+ +reg-rax+ +reg-rbx+ +sz-q+ 1)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-sub-rr (:xclass :alu :source :zentool
                          :doc "SUB r64, r64 -> 1 RegOp (sub.ss rax, rax, rbx)")
  (list (risc86-enc-regop +op-sub+ +reg-rax+ +reg-rax+ +reg-rbx+ +sz-q+ 1)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-xor-rr (:xclass :alu :source :zentool
                          :doc "XOR r64, r64 -> 1 RegOp (xor.ss rax, rax, rbx)")
  (list (risc86-enc-regop +op-xor+ +reg-rax+ +reg-rax+ +reg-rbx+ +sz-q+ 1)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-adc-rr (:xclass :adc :source :zentool
                          :doc "ADC r64, r64 -> 1 carry-consuming RegOp (adc.ss rax, rax, rbx)")
  (list (risc86-enc-regop +op-adc+ +reg-rax+ +reg-rax+ +reg-rbx+ +sz-q+ 1)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-shl-ri (:xclass :shift :source :zentool
                          :doc "SHL r64, imm -> 1 shift RegOp (shl.ss rax, rax, imm)")
  (list (risc86-enc-regop-imm +op-shl+ +reg-rax+ +reg-rax+ 3 +sz-q+ 1)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-rol-ri (:xclass :shift :source :zentool
                          :doc "ROL r64, imm -> 1 rotate RegOp (rol.ss rax, rax, imm)")
  (list (risc86-enc-regop-imm +op-rol+ +reg-rax+ +reg-rax+ 7 +sz-q+ 1)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-popcnt-rr (:xclass :bitcnt :source :zentool
                             :doc "POPCNT r64, r64 -> 1 RegOp (popcnt.ss rax, rbx)")
  (list (risc86-enc-regop +op-popcnt+ +reg-rax+ +reg-rbx+ 0 +sz-q+ 1)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-bswap-r (:xclass :alu :source :zentool
                           :doc "BSWAP r64 -> 1 RegOp (bswap rax, rax)")
  (list (risc86-enc-regop +op-bswap+ +reg-rax+ +reg-rax+ 0 +sz-q+ 0)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-mov-rm (:xclass :load :source :zentool
                          :doc "MOV r64, [r64] -> 1 LdStOp load from ls segment")
  (list (risc86-enc-ld +reg-rax+ +seg-ls+ +reg-rbx+ 0 0 0 +sz-q+ +opclass-ld+)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-mov-mr (:xclass :store :source :zentool
                          :doc "MOV [r64], r64 -> 1 LdStOp store to ls segment")
  (list (risc86-enc-st +seg-ls+ +reg-rbx+ +reg-rax+ 0 0 0 +sz-q+ 0)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-xchg-rr (:xclass :alu :source :model
                           :doc "XCHG r64, r64 -> 3 temp-reg move uops (r0 <- rax; rax <- rbx; rbx <- r0)")
  (list (risc86-enc-regop +op-mov+ 0 +reg-rax+ 0 +sz-q+ 0)
        (risc86-enc-regop +op-mov+ +reg-rax+ +reg-rbx+ 0 +sz-q+ 0)
        (risc86-enc-regop +op-mov+ +reg-rbx+ 0 0 +sz-q+ 0)
        (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-movbe-rm (:xclass :load :source :model
                            :doc "MOVBE r64, [r64] -> 2 uops: load r0 <- ls:[rbx], bswap rax <- r0")
  (list (risc86-enc-ld 0 +seg-ls+ +reg-rbx+ 0 0 0 +sz-q+ +opclass-ld+)
        (risc86-enc-regop +op-bswap+ +reg-rax+ 0 0 +sz-q+ 0)
        (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-push-r (:xclass :store :source :model
                          :doc "PUSH r64 -> 2 uops: sub rsp, 8; st ls:[rsp], rax")
  (list (risc86-enc-regop-imm +op-sub+ +reg-rsp+ +reg-rsp+ 8 +sz-q+ 0)
        (risc86-enc-st +seg-ls+ +reg-rsp+ +reg-rax+ 0 0 0 +sz-q+ 0)
        (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-pop-r (:xclass :load :source :model
                         :doc "POP r64 -> 2 uops: ld rax, ls:[rsp]; add rsp, 8")
  (list (risc86-enc-ld +reg-rax+ +seg-ls+ +reg-rsp+ 0 0 0 +sz-q+ +opclass-ld+)
        (risc86-enc-regop-imm +op-add+ +reg-rsp+ +reg-rsp+ 8 +sz-q+ 0)
        (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-shld-rri (:xclass :shiftcl :source :model
                            :doc "SHLD r64, r64, imm -> 3 uops: shl r0, rax, imm; shr r1, rbx, 64-imm; or.ss rax, r0, r1")
  (list (risc86-enc-regop-imm +op-shl+ 0 +reg-rax+ 8 +sz-q+ 0)
        (risc86-enc-regop-imm +op-shr+ 1 +reg-rbx+ 56 +sz-q+ 0)
        (risc86-enc-regop +op-or+ +reg-rax+ 0 1 +sz-q+ 1)
        (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))

(defx86decomp x86-rdmsr-patch (:xclass :rdtsc :source :zentool
                               :doc "Microcoded MS read (ms:0x262 MSR_AMD64_PATCH_LEVEL -> rax/rdx split, 2 quads)")
  (list (risc86-enc-regop-imm +op-mov+ 0 0 +msr-patch-level+ +sz-q+ 0)
        (risc86-enc-ld 1 +seg-ms+ 0 0 0 0 +sz-q+ +opclass-ld+)
        (risc86-enc-regop +op-mov+ +reg-rax+ 1 0 +sz-d+ 0)
        (risc86-enc-regop-imm +op-shr+ +reg-rdx+ 1 32 +sz-q+ 0)
        (risc86-enc-seq 1 +seq-relative+ 1))
  (list (risc86-enc-regop +op-mov+ +reg-rdx+ +reg-rdx+ 0 +sz-d+ 0)
        (risc86-enc-nop) (risc86-enc-nop) (risc86-enc-nop)
        (risc86-enc-seq 0 +seq-halt+ 0)))
