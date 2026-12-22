;;;; rv64link.lisp - RV64 direct block-to-block linking, cell repatch, and table probe executed on isa.rv64.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Verifies emitrv64.lisp's direct linking end-to-end by executing emitted RV64G machine words
;;;; through isa.rv64's interpreter (rv64-run):
;;;;   1. Fixed 8-word 64-bit constant loader (rec-rv64-imm64-fixed) across edge-case addresses.
;;;;   2. Chained multi-block execution (Block A -> Block B -> Block C -> miss -> epilogue return):
;;;;      - Direct post-prologue chain-entry jump (addi t0, t0, (rec-rv64-chain-entry-off); jr t0)
;;;;      - 2-way inline link cache: Way 0 hit, Way 1 hit, budget exhaustion (short), and empty miss
;;;;      - Known-PC single-way exit (*rec-link-known* = 1) skipping key comparison
;;;;      - Exact chain->total, chain->left, chain->native, chain->last accounting and s0..s11/sp preservation
;;;;   3. RV64 table probe stub (rec-probe-stub-write-at + rec-emit-link-probe) across home hit,
;;;;      collision chain, tombstone skip, wrap-around, hook skip, zero-len skip, budget check, and miss.

(in-package :rec)

(defun rv64lk-poke (addr width v)
  (ecase width
    (8  (mem-write 8 addr v))
    (32 (dotimes (k 4) (mem-write 8 (+ addr k) (ldb (byte 8 (* 8 k)) v))))
    (64 (dotimes (k 8) (mem-write 8 (+ addr k) (ldb (byte 8 (* 8 k)) v))))))

(defun rv64lk-peek (addr width)
  (ecase width
    (8  (isa.rv64::rv-load 8 addr))
    (32 (isa.rv64::rv-load 32 addr))
    (64 (isa.rv64::rv-load 64 addr))))

(defun rv64lk-load-code (base)
  (dotimes (i *rec-pos*) (mem-write 8 (+ base i) (aref *rec-code* i))))

;; 1. Verify rec-rv64-imm64-fixed produces exact 32-byte encodings for every 64-bit edge case
(let ((cases '(0 1 -1 2047 -2048 2048 #x7FFFF800 #x80000000 #xFFFFFFFF
               #x00007F1234567890 #xFFFF800000000000 #xDEADBEEFCAFEBABE #x123456789ABCDEF0)))
  (dolist (v0 cases)
    (let ((v (wrap 64 v0)) (cpu (isa.rv64::make-rv64)) (base #x10000))
      (setq *rec-pos* 0)
      (rec-rv64-imm64-fixed 28 v)
      (unless (= *rec-pos* 32)
        (error "rec-rv64-imm64-fixed length ~D /= 32" *rec-pos*))
      (rv64lk-load-code base)
      (setf (isa.rv64::rv64-pc cpu) base)
      (isa.rv64::rv64-run cpu (+ base 32) 100)
      (let ((got (aref (isa.rv64::rv64-x cpu) 28)))
        (unless (= got v)
          (error "rec-rv64-imm64-fixed mismatch for ~16,'0X: got ~16,'0X" v got)))))
  (format t "rv64 imm64-fixed: ~D/~D 64-bit cases bit-exact (32 bytes each)~%" (length cases) (length cases)))

;; 2. Verify end-to-end 2-way & known-PC block-to-block chaining via direct post-prologue entry jump!
(let* ((ctx-base #x40000) (mem-base #x50000) (chain-base #x60000)
       (cells-base #x70000) (sp-base #x80000) (ret-pc #x90000)
       (blk-a-base #x20000) (blk-b-base #x21000) (blk-c-base #x22000)
       (entry-a 0) (entry-b 0) (entry-c 0)
       (cell-a0 cells-base) (cell-a1 (+ cells-base 32))
       (cell-b0 (+ cells-base 64)) (cell-c0 (+ cells-base 96)))
  (setq *rec-pc-bytes* 8 *rec-pc-at* 512 *rec-npc-at* 520 *rec-gpr-base* 0 *rec-gpr-stride* 8 *rec-gpr-bytes* 8
        *rec-chain* 1 *rec-aot* 0 *rec-aot-frame* 0 *rec-aot-internal* 0
        *rec-chain-guard* -1 *rec-cell-per-inst* 0 *rec-link-probe* 0 *rec-link-ways* 2)
  (dotimes (g *rec-gprs-held*) (setf (aref *rec-alias* g) +no-reg+))

  ;; Helper to patch the 8-word cell address in *rec-code* directly to a guest-memory cell address
  (labels ((patch-cell (imm-pos addr)
             (let ((saved *rec-pos*))
               (setq *rec-pos* (- imm-pos 32))
               (rec-rv64-imm64-fixed 28 addr)
               (setq *rec-pos* saved)))
           (emit-inc-block (base cell-addr known-p next-pc insns native)
             ;; Block increments guest GPR 0 at [ctx + 0] by INSNs, sets pc = next-pc (unless next-pc = 0 -> reads [ctx+512]),
             ;; and chains via rec-emit-link!
             (setq *rec-cell-now* 0 *rec-native-before* native *rec-link-known* (if known-p 1 0))
             (let ((entry (rec-emit-prologue)))
               (unless (= (- *rec-pos* entry) (rec-rv64-chain-entry-off))
                 (error "RV64 chain-entry-off mismatch: got ~D, constant ~D" (- *rec-pos* entry) (rec-rv64-chain-entry-off)))
               (rec-rv64-ctx 8 1 13 0)
               (rec-rv64 (rv64w addi :rd 13 :rs1 13 :imm12 insns))
               (rec-rv64-ctx 8 0 13 0)
               (when (/= next-pc 0) (rec-store-pc (rec-pc-off) next-pc))
               (rec-emit-link insns insns)
               (patch-cell *rec-cell-imm* cell-addr)
               (rv64lk-load-code base)
               (+ base entry)))
           (fill-cell (addr entry pc len)
             (rv64lk-poke addr 64 entry)
             (rv64lk-poke (+ addr 8) 64 pc)
             (rv64lk-poke (+ addr 16) 32 len))
           (run-chain (entry init-pc left)
             (let ((cpu (isa.rv64::make-rv64)))
               (rv64lk-poke ctx-base 64 0)
               (rv64lk-poke (+ ctx-base 512) 64 init-pc)
               (rv64lk-poke chain-base 32 0)
               (rv64lk-poke (+ chain-base 4) 32 left)
               (rv64lk-poke (+ chain-base 8) 64 0)
               (rv64lk-poke (+ chain-base 16) 32 0)
               ;; Seed callee-saved s0..s11 with sentinel values to prove uniform preservation across chain
               (setf (aref (isa.rv64::rv64-x cpu) 1) ret-pc
                     (aref (isa.rv64::rv64-x cpu) 2) sp-base
                     (aref (isa.rv64::rv64-x cpu) 8) #xAA08
                     (aref (isa.rv64::rv64-x cpu) 9) #xAA09
                     (aref (isa.rv64::rv64-x cpu) 10) ctx-base
                     (aref (isa.rv64::rv64-x cpu) 11) mem-base
                     (aref (isa.rv64::rv64-x cpu) 12) chain-base
                     (isa.rv64::rv64-pc cpu) entry)
               (dotimes (k 10) (setf (aref (isa.rv64::rv64-x cpu) (+ 18 k)) (+ #xBB00 k)))
               (isa.rv64::rv64-run cpu ret-pc 10000)
               (unless (and (= (isa.rv64::rv64-pc cpu) ret-pc)
                            (= (isa.rv64::rv64-exc cpu) 0)
                            (= (aref (isa.rv64::rv64-x cpu) 2) sp-base)
                            (= (aref (isa.rv64::rv64-x cpu) 8) #xAA08)
                            (= (aref (isa.rv64::rv64-x cpu) 9) #xAA09))
                 (error "RV64 chain did not restore frame cleanly (pc=~X exc=~D sp=~X)"
                        (isa.rv64::rv64-pc cpu) (isa.rv64::rv64-exc cpu) (aref (isa.rv64::rv64-x cpu) 2)))
               (dotimes (k 10)
                 (unless (= (aref (isa.rv64::rv64-x cpu) (+ 18 k)) (+ #xBB00 k))
                   (error "RV64 callee-saved s~D clobbered" (+ k 2))))
               (list (aref (isa.rv64::rv64-x cpu) 10)       ; return value (total insns)
                     (rv64lk-peek ctx-base 64)              ; gpr0 sum
                     (rv64lk-peek (+ chain-base 4) 32)      ; left
                     (rv64lk-peek (+ chain-base 16) 32)     ; native
                     (rv64lk-peek (+ chain-base 8) 64)))))  ; last missed cell
    ;; Block A: 2-way branch exit (reads next pc from [ctx+512], 3 insns, 2 native)
    (setq entry-a (emit-inc-block blk-a-base cell-a0 nil 0 3 2))
    ;; Block B: known-PC single-way exit -> Block C (#x3000, 4 insns, 4 native)
    (setq entry-b (emit-inc-block blk-b-base cell-b0 t #x3000 4 4))
    ;; Block C: known-PC single-way exit -> empty cell-c0 (5 insns, 3 native)
    (setq entry-c (emit-inc-block blk-c-base cell-c0 t #x4000 5 3))

    ;; Link A Way 0 -> B (#x2000), A Way 1 -> C (#x3000), B -> C (#x3000), C -> empty
    (fill-cell cell-a0 entry-b #x2000 4)
    (fill-cell cell-a1 entry-c #x3000 5)
    (fill-cell cell-b0 entry-c #x3000 5)
    (fill-cell cell-c0 0 0 0)

    ;; Way 0 hit: A (3) -> B (4) -> C (5) -> miss at cell-c0 (total=12, sum=12, left=88, native=9)
    (let ((r0 (run-chain entry-a #x2000 100)))
      (unless (equal r0 (list 12 12 88 9 cell-c0))
        (error "RV64 Way 0 chain mismatch: got ~S" r0)))
    ;; Way 1 hit: A (3) -> C (5) -> miss at cell-c0 (total=8, sum=8, left=92, native=5)
    (let ((r1 (run-chain entry-a #x3000 100)))
      (unless (equal r1 (list 8 8 92 5 cell-c0))
        (error "RV64 Way 1 chain mismatch: got ~S" r1)))
    ;; Budget exhaustion: left=6 -> A (3, left=3) cannot enter B (len=4) -> returns total=3, left=3, last=cell-a0
    (let ((r2 (run-chain entry-a #x2000 6)))
      (unless (equal r2 (list 3 3 3 2 cell-a0))
        (error "RV64 short-budget mismatch: got ~S" r2)))
    ;; Way 0+1 miss on unknown PC #x9999 -> returns total=3, last=cell-a1
    (let ((r3 (run-chain entry-a #x9999 100)))
      (unless (equal r3 (list 3 3 97 2 cell-a1))
        (error "RV64 unknown-pc miss mismatch: got ~S" r3)))
    (format t "rv64 chain-exec: Way0 (A->B->C), Way1 (A->C), short-budget, miss, and s0..s11/sp intact~%")))

;; 3. Verify RV64 table probe stub + rec-emit-link-probe executed on isa.rv64
(let* ((stub-at #x100000) (exit-at #x101000) (ctx-base #x110000)
       (tags #x120000) (entries #x121000) (lens #x122000) (hooks #x123000)
       (rec #x124000) (sp-base #x140000) (ret-pc #x180000) (base #x200000)
       (bits 4) (shift 2) (n (ash 1 bits)) (cases 0) (bad 0) (probed 0))
  (setq *rec-pc-bytes* 8 *rec-pc-at* 512)
  (labels ((home (key)
             (ash (ldb (byte 64 0) (* (ash key (- shift)) #x9E3779B97F4A7C15)) (- bits 64)))
           (fill-slot (s key len hook entry)
             (rv64lk-poke (+ tags (* 8 s)) 64 (if (= key 0) 1 (+ key 1)))
             (rv64lk-poke (+ lens s) 8 len)
             (rv64lk-poke (+ hooks s) 8 hook)
             (rv64lk-poke (+ entries (* 4 s)) 32 entry))
           (key-at (h from) (loop for k from from by 4 when (= (home k) h) return k))
           (run-stub (key left)
             (let ((cpu (isa.rv64::make-rv64)))
               (rv64lk-poke (+ ctx-base 512) 64 key)
               (rv64lk-poke (+ rec 4) 32 left)
               (setf (aref (isa.rv64::rv64-x cpu) (rec-reg :context)) ctx-base
                     (aref (isa.rv64::rv64-x cpu) 7) rec
                     (aref (isa.rv64::rv64-x cpu) 28) #x5A5A
                     (aref (isa.rv64::rv64-x cpu) 1) ret-pc
                     (aref (isa.rv64::rv64-x cpu) 2) sp-base
                     (isa.rv64::rv64-pc cpu) stub-at)
               (isa.rv64::rv64-run cpu ret-pc 10000)
               (unless (and (= (isa.rv64::rv64-pc cpu) ret-pc)
                            (= (aref (isa.rv64::rv64-x cpu) 7) rec)
                            (= (aref (isa.rv64::rv64-x cpu) 28) #x5A5A))
                 (error "RV64 probe stub failed return/clobber check"))
               (aref (isa.rv64::rv64-x cpu) +rv64-ip0+)))
           (check (key left want)
             (incf cases)
             (unless (= want 0) (incf probed))
             (let ((got (run-stub key left)))
               (unless (and (= got want) (= (rv64lk-peek (+ rec 36) 32) probed))
                 (incf bad)
                 (format t "RV64 probe mismatch key=~X left=~D got=~X want=~X~%" key left got want)))))
    (dotimes (s n) (rv64lk-poke (+ tags (* 8 s)) 64 0))
    (rv64lk-poke (+ rec 36) 32 0)
    (rec-probe-stub-write-at tags entries lens hooks base shift bits)
    (rv64lk-load-code stub-at)
    (let* ((k1 (key-at 5 #x1000)) (k2 (key-at 5 (+ k1 4))) (k3 (key-at 5 (+ k2 4)))
           (k4 (key-at 5 (+ k3 4))) (kw (key-at 15 #x1000)) (kw2 (key-at 15 (+ kw 4)))
           (kh (key-at 9 #x1000)) (kz (key-at 10 #x1000)) (kl (key-at 11 #x1000)))
      (fill-slot 5 k1 4 0 #x40) (fill-slot 6 k2 4 0 #x80) (fill-slot 7 0 0 0 0) (fill-slot 8 k3 4 0 #xC0)
      (fill-slot 9 kh 4 1 #x100) (fill-slot 10 kz 0 0 #x140) (fill-slot 11 kl 6 0 #x180)
      (fill-slot 15 kw 2 0 #x1C0) (fill-slot 0 kw2 2 0 #x200)
      (check k1 10 (+ base #x40))
      (check k2 10 (+ base #x80))
      (check k3 10 (+ base #xC0))
      (check k4 10 0)
      (check kw2 10 (+ base #x200))
      (check kh 10 0)
      (check kz 10 0)
      (check kl 5 0)
      (check kl 6 (+ base #x180))
      ;; Verify rec-emit-link-probe calls stub and branches to hit vs falls through on miss
      (setq *rec-probe-stub* stub-at *rec-pos* 0)
      (rec-mov 20 1) ; save ret-pc in s4 (x20)
      (let ((skip (rec-emit-skip)) (hit *rec-pos*))
        (rec-mov-imm 10 1)
        (rec-mov 11 +rv64-ip0+)
        (rec-rv64 (rv64w jalr :rd 0 :rs1 20 :imm12 0))
        (rec-patch-rel32 skip)
        (rec-emit-link-probe hit)
        (rec-mov-imm 10 2)
        (rec-rv64 (rv64w jalr :rd 0 :rs1 20 :imm12 0)))
      (rv64lk-load-code exit-at)
      (flet ((run-exit (key)
               (let ((cpu (isa.rv64::make-rv64)))
                 (rv64lk-poke (+ ctx-base 512) 64 key)
                 (rv64lk-poke (+ rec 4) 32 10)
                 (setf (aref (isa.rv64::rv64-x cpu) (rec-reg :context)) ctx-base
                       (aref (isa.rv64::rv64-x cpu) 7) rec
                       (aref (isa.rv64::rv64-x cpu) 1) ret-pc
                       (aref (isa.rv64::rv64-x cpu) 2) sp-base
                       (isa.rv64::rv64-pc cpu) exit-at)
                 (isa.rv64::rv64-run cpu ret-pc 10000)
                 (list (aref (isa.rv64::rv64-x cpu) 10) (aref (isa.rv64::rv64-x cpu) 11)))))
        (unless (equal (run-exit k2) (list 1 (+ base #x80))) (incf bad))
        (unless (= (first (run-exit k4)) 2) (incf bad)))))
  (unless (= bad 0) (error "RV64 table probe failed ~D cases" bad))
  (format t "rv64 table-probe: ~D/~D cases + exit call/hit/miss bit-exact (probed=~D)~%" cases cases probed))
