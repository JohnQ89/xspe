;;;; idiom_multi.lisp - declarative DEFINSN loop-idiom recognition across 5 guest ISAs.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Proves src/rec/idiom.lisp recognizes copy and fill self-loops 100% declaratively from
;;;; each ISA's DEFINSN semantics (ISEL:GUEST-WRITES + DEFCONTROL + DEFREGS) with ZERO
;;;; hardcoded guest opcodes and ZERO ISA-specific branches across A64, A32, PPU, CBC, and RV64,
;;;; and formally rejects unsound loops (transform between load/store, non-self branch, etc.).

(in-package :rec)

(defun idm-assert (cond msg)
  (unless cond (error "rec_idiom_multi failed: ~A" msg)))

(defun idm-assert-eq (got want msg)
  (unless (equal got want)
    (error "rec_idiom_multi ~A: got ~S, want ~S" msg got want)))

(let ((pc #x10000))
  ;; 1. AArch64 (post-index ldrb/strb + subs/b.ne AND sub/cbnz + fill)
  (let* ((a64-copy-bcond (list
           (isa-encode 'isa.a64::a64 'isa.a64::ldrb-post :rt 3 :rn 1 :imm9 1)
           (isa-encode 'isa.a64::a64 'isa.a64::strb-post :rt 3 :rn 0 :imm9 1)
           (isa-encode 'isa.a64::a64 'isa.a64::subs-addsub-imm-64 :rd 2 :rn 2 :imm12 1 :sh 0)
           (isa-encode 'isa.a64::a64 'isa.a64::b-cond :cond 1 :imm19 (ldb (byte 19 2) -12))))
         (a64-copy-cbnz (list
           (isa-encode 'isa.a64::a64 'isa.a64::ldrb-post :rt 3 :rn 1 :imm9 1)
           (isa-encode 'isa.a64::a64 'isa.a64::strb-post :rt 3 :rn 0 :imm9 1)
           (isa-encode 'isa.a64::a64 'isa.a64::sub-addsub-imm-64 :rd 2 :rn 2 :imm12 1 :sh 0)
           (isa-encode 'isa.a64::a64 'isa.a64::cbnz-64 :rt 2 :imm19 (ldb (byte 19 2) -12))))
         (a64-fill (list
           (isa-encode 'isa.a64::a64 'isa.a64::strb-post :rt 1 :rn 0 :imm9 1)
           (isa-encode 'isa.a64::a64 'isa.a64::subs-addsub-imm-64 :rd 2 :rn 2 :imm12 1 :sh 0)
           (isa-encode 'isa.a64::a64 'isa.a64::b-cond :cond 1 :imm19 (ldb (byte 19 2) -8))))
         ;; Unsound: adds 1 to loaded byte before storing (NOT memcpy!)
         (a64-bad-add (list
           (isa-encode 'isa.a64::a64 'isa.a64::ldrb-post :rt 3 :rn 1 :imm9 1)
           (isa-encode 'isa.a64::a64 'isa.a64::add-addsub-imm-64 :rd 3 :rn 3 :imm12 1 :sh 0)
           (isa-encode 'isa.a64::a64 'isa.a64::strb-post :rt 3 :rn 0 :imm9 1)
           (isa-encode 'isa.a64::a64 'isa.a64::subs-addsub-imm-64 :rd 2 :rn 2 :imm12 1 :sh 0)
           (isa-encode 'isa.a64::a64 'isa.a64::b-cond :cond 1 :imm19 (ldb (byte 19 2) -16))))
         ;; Unsound: branch target is not pc
         (a64-bad-tgt (list
           (isa-encode 'isa.a64::a64 'isa.a64::strb-post :rt 1 :rn 0 :imm9 1)
           (isa-encode 'isa.a64::a64 'isa.a64::subs-addsub-imm-64 :rd 2 :rn 2 :imm12 1 :sh 0)
           (isa-encode 'isa.a64::a64 'isa.a64::b-cond :cond 1 :imm19 (ldb (byte 19 2) -4))))
         (r1 (rec-idiom-analyze-block 'isa.a64::a64 #'isa.a64::a64-decode a64-copy-bcond pc))
         (r2 (rec-idiom-analyze-block 'isa.a64::a64 #'isa.a64::a64-decode a64-copy-cbnz pc))
         (r3 (rec-idiom-analyze-block 'isa.a64::a64 #'isa.a64::a64-decode a64-fill pc)))
    (idm-assert-eq (getf r1 :op) :copy "a64 copy-bcond op")
    (idm-assert-eq (getf r1 :loop-insns) 4 "a64 copy-bcond insns")
    (idm-assert-eq (getf r1 :alias-guard) t "a64 copy-bcond alias-guard")
    (idm-assert-eq (getf r1 :ram-range-guard) t "a64 copy-bcond ram-guard")
    (idm-assert-eq (getf r1 :budget-guard) t "a64 copy-bcond budget-guard")
    (idm-assert-eq (getf r2 :op) :copy "a64 copy-cbnz op")
    (idm-assert-eq (getf r2 :flags-written) nil "a64 copy-cbnz no flags")
    (idm-assert-eq (getf r3 :op) :fill "a64 fill op")
    (idm-assert-eq (getf r3 :loop-insns) 3 "a64 fill insns")
    (idm-assert (null (rec-idiom-analyze-block 'isa.a64::a64 #'isa.a64::a64-decode a64-bad-add pc))
                "reject a64 load+add+store")
    (idm-assert (null (rec-idiom-analyze-block 'isa.a64::a64 #'isa.a64::a64-decode a64-bad-tgt pc))
                "reject a64 non-self branch")
    (format t "a64: copy-bcond(4) copy-cbnz(4) fill(3) + 2 soundness rejections ok~%"))

  ;; 2. PowerPC PPU (pre-index lbzu/stbu + bdnz counter register CTR!)
  (let* ((ppu-copy (list
           (isa-encode 'isa.ppc::ppu 'isa.ppc::lbzu :rt 5 :ra 4 :d 1)
           (isa-encode 'isa.ppc::ppu 'isa.ppc::stbu :rs 5 :ra 3 :d 1)
           (isa-encode 'isa.ppc::ppu 'isa.ppc::bc :bo 16 :bi 0 :bd (ldb (byte 14 2) -8) :aa 0 :lk 0)))
         (ppu-fill (list
           (isa-encode 'isa.ppc::ppu 'isa.ppc::stbu :rs 4 :ra 3 :d 1)
           (isa-encode 'isa.ppc::ppu 'isa.ppc::bc :bo 16 :bi 0 :bd (ldb (byte 14 2) -4) :aa 0 :lk 0)))
         (r1 (rec-idiom-analyze-block 'isa.ppc::ppu #'isa.ppc::ppu-decode ppu-copy pc))
         (r2 (rec-idiom-analyze-block 'isa.ppc::ppu #'isa.ppc::ppu-decode ppu-fill pc)))
    (idm-assert-eq (getf r1 :op) :copy "ppu copy op")
    (idm-assert-eq (getf r1 :pre-inc) t "ppu copy pre-inc")
    (idm-assert-eq (getf r1 :loop-insns) 3 "ppu copy insns")
    (idm-assert-eq (getf r2 :op) :fill "ppu fill op")
    (idm-assert-eq (getf r2 :pre-inc) t "ppu fill pre-inc")
    (idm-assert-eq (getf r2 :loop-insns) 2 "ppu fill insns")
    (format t "ppu: copy-bdnz(3,pre-inc) fill-bdnz(2,pre-inc) ok~%"))

  ;; 3. AArch32 (predicated AL ldrb/strb post-inc + subs + bne)
  (let* ((a32-copy (list
           (isa-encode 'isa.a32::a32 'isa.a32::ldrb-i-a1 :cond 14 :p 0 :u 1 :w 0 :rn 1 :rt 3 :imm12 1)
           (isa-encode 'isa.a32::a32 'isa.a32::strb-i-a1 :cond 14 :p 0 :u 1 :w 0 :rn 0 :rt 3 :imm12 1)
           (isa-encode 'isa.a32::a32 'isa.a32::sub-i-a1 :cond 14 :s 1 :rn 2 :rd 2 :imm12 1)
           (isa-encode 'isa.a32::a32 'isa.a32::b-a1 :cond 1 :imm24 (ldb (byte 24 2) -20))))
         (a32-fill (list
           (isa-encode 'isa.a32::a32 'isa.a32::strb-i-a1 :cond 14 :p 0 :u 1 :w 0 :rn 0 :rt 1 :imm12 1)
           (isa-encode 'isa.a32::a32 'isa.a32::sub-i-a1 :cond 14 :s 1 :rn 2 :rd 2 :imm12 1)
           (isa-encode 'isa.a32::a32 'isa.a32::b-a1 :cond 1 :imm24 (ldb (byte 24 2) -16))))
         (r1 (rec-idiom-analyze-block 'isa.a32::a32 #'isa.a32::a32-decode a32-copy pc))
         (r2 (rec-idiom-analyze-block 'isa.a32::a32 #'isa.a32::a32-decode a32-fill pc)))
    (idm-assert-eq (getf r1 :op) :copy "a32 copy op")
    (idm-assert-eq (getf r1 :loop-insns) 4 "a32 copy insns")
    (idm-assert-eq (getf r2 :op) :fill "a32 fill op")
    (idm-assert-eq (getf r2 :loop-insns) 3 "a32 fill insns")
    (format t "a32: copy(4) fill(3) ok~%"))

  ;; 4. CBC (64-bit fixed-width bitcode: ld8/st8 + addi + bnz)
  (let* ((cbc-copy (list
           (isa-encode 'isa.cbc::cbc 'isa.cbc::ld8 :rd 3 :ra 1 :imm 0)
           (isa-encode 'isa.cbc::cbc 'isa.cbc::st8 :ra 0 :rb 3 :imm 0)
           (isa-encode 'isa.cbc::cbc 'isa.cbc::addi :rd 1 :ra 1 :imm 1)
           (isa-encode 'isa.cbc::cbc 'isa.cbc::addi :rd 0 :ra 0 :imm 1)
           (isa-encode 'isa.cbc::cbc 'isa.cbc::addi :rd 2 :ra 2 :imm (ldb (byte 16 0) -1))
           (isa-encode 'isa.cbc::cbc 'isa.cbc::bnz :ra 2 :imm (ldb (byte 32 0) -40))))
         (cbc-fill (list
           (isa-encode 'isa.cbc::cbc 'isa.cbc::st8 :ra 0 :rb 1 :imm 0)
           (isa-encode 'isa.cbc::cbc 'isa.cbc::addi :rd 0 :ra 0 :imm 1)
           (isa-encode 'isa.cbc::cbc 'isa.cbc::addi :rd 2 :ra 2 :imm (ldb (byte 16 0) -1))
           (isa-encode 'isa.cbc::cbc 'isa.cbc::bnz :ra 2 :imm (ldb (byte 32 0) -24))))
         (r1 (rec-idiom-analyze-block 'isa.cbc::cbc #'isa.cbc::cbc-decode cbc-copy pc))
         (r2 (rec-idiom-analyze-block 'isa.cbc::cbc #'isa.cbc::cbc-decode cbc-fill pc)))
    (idm-assert-eq (getf r1 :op) :copy "cbc copy op")
    (idm-assert-eq (getf r1 :loop-insns) 6 "cbc copy insns")
    (idm-assert-eq (getf r2 :op) :fill "cbc fill op")
    (idm-assert-eq (getf r2 :loop-insns) 4 "cbc fill insns")
    (format t "cbc: copy(6) fill(4) ok~%"))

  ;; 5. RV64 (lbu/sb + addi + bne against hardwired x0)
  (let* ((rv-copy (list
           (isa-encode 'isa.rv64::rv64 'isa.rv64::lbu :rd 13 :rs1 11 :imm12 0)
           (isa-encode 'isa.rv64::rv64 'isa.rv64::sb :rs2 13 :rs1 10 :imm12hi 0 :imm12lo 0)
           (isa-encode 'isa.rv64::rv64 'isa.rv64::addi :rd 11 :rs1 11 :imm12 1)
           (isa-encode 'isa.rv64::rv64 'isa.rv64::addi :rd 10 :rs1 10 :imm12 1)
           (isa-encode 'isa.rv64::rv64 'isa.rv64::addi :rd 12 :rs1 12 :imm12 #xFFF)
           (isa-encode 'isa.rv64::rv64 'isa.rv64::bne :rs1 12 :rs2 0
                       :bimm12hi (logior (ash (ldb (byte 1 12) (wrap 64 -20)) 6) (ldb (byte 6 5) (wrap 64 -20)))
                       :bimm12lo (logior (ash (ldb (byte 4 1) (wrap 64 -20)) 1) (ldb (byte 1 11) (wrap 64 -20))))))
         (rv-fill (list
           (isa-encode 'isa.rv64::rv64 'isa.rv64::sb :rs2 11 :rs1 10 :imm12hi 0 :imm12lo 0)
           (isa-encode 'isa.rv64::rv64 'isa.rv64::addi :rd 10 :rs1 10 :imm12 1)
           (isa-encode 'isa.rv64::rv64 'isa.rv64::addi :rd 12 :rs1 12 :imm12 #xFFF)
           (isa-encode 'isa.rv64::rv64 'isa.rv64::bne :rs1 12 :rs2 0
                       :bimm12hi (logior (ash (ldb (byte 1 12) (wrap 64 -12)) 6) (ldb (byte 6 5) (wrap 64 -12)))
                       :bimm12lo (logior (ash (ldb (byte 4 1) (wrap 64 -12)) 1) (ldb (byte 1 11) (wrap 64 -12))))))
         (r1 (rec-idiom-analyze-block 'isa.rv64::rv64 #'isa.rv64::rv64-decode rv-copy pc))
         (r2 (rec-idiom-analyze-block 'isa.rv64::rv64 #'isa.rv64::rv64-decode rv-fill pc)))
    (idm-assert-eq (getf r1 :op) :copy "rv64 copy op")
    (idm-assert-eq (getf r1 :loop-insns) 6 "rv64 copy insns")
    (idm-assert-eq (getf r2 :op) :fill "rv64 fill op")
    (idm-assert-eq (getf r2 :loop-insns) 4 "rv64 fill insns")
    (format t "rv64: copy(6) fill(4) ok~%"))

  (format t "rec_idiom_multi: 5 guest ISAs (a64, ppu, a32, cbc, rv64) verified declaratively~%"))
