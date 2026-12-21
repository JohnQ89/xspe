;; Sparse page table packed single-word L1 software TLB coherence test (src/core/pt.lisp).
;; Covers:
;;   - Packed 1024-entry single-word TLB miss/fill/hit (pt-translate, pt-entry, pt-field, pt-span)
;;   - Power-of-2 stride non-collision and exact XOR-shift slot collision/eviction
;;   - Single-page PUT/DROP coherence
;;   - Selective small-range MAP/PROTECT/UNMAP invalidation (preserves unrelated hot TLB entries)
;;   - Bulk range (>256 pages) MAP/UNMAP O(1) generation-tagged flush and generation wraparound
;;   - Out-of-packed-range PA exact fallback (no truncation when PA exceeds format target bits)
;;   - Bus-backed sparse table immediate FILL population, single-page INVALIDATE, and full INVALIDATE
;;   - Unpacked 2-word TLB fallback for wide formats exceeding 64 packed bits (44-bit VA + 56-bit PA)
(in-package :core)

(defptentry tlb-pde
  (ps 0 0 :present :page :small) (pb 1 1 :present :page :big)
  (nb 31 8 :next :page :big :shift 4) (ns 63 40 :next :page :small :shift 4))
(defptentry tlb-pte
  (v 0 0 :present) (kind 15 8 :attr) (addr 47 16 :target :shift 12))
(defptfmt tlb-toy
  :va-bits 24 :entry-bytes 8 :page-sizes ((:small 12) (:big 16))
  :levels ((:pd :entry tlb-pde :index (23 20)) (:pt :entry tlb-pte :index ((:small 19 12) (:big 19 16))))
  :sparse-attrs (kind))

(defptentry tlb-bpde
  (p 0 0 :present) (frame 31 12 :next :shift 12))
(defptentry tlb-bpte
  (p 0 0 :present) (frame 31 12 :target :shift 12))
(defptfmt tlb-bus
  :va-bits 32 :entry-bytes 4 :page-sizes ((:small 12)) :faults :recoverable
  :levels ((:pd :entry tlb-bpde :index (31 22)) (:pt :entry tlb-bpte :index (21 12))))

;; Wide format: 44-bit VA (kb=32) + 56-bit PA (pbits=44) -> exceeds 64 packed bits -> unpacked 2-word TLB
(defptentry tlb-wpde
  (p 0 0 :present) (next 63 12 :next :shift 12))
(defptentry tlb-wpte
  (p 0 0 :present) (kind 15 8 :attr) (addr 63 20 :target :shift 12))
(defptfmt tlb-wide
  :va-bits 44 :entry-bytes 8 :page-sizes ((:small 12))
  :levels ((:pd :entry tlb-wpde :index (43 28)) (:pt :entry tlb-wpte :index (27 12)))
  :sparse-attrs (kind))

(defun tlb-miss (va access)
  (declare (type u64 va) (type u8 access) (ignore va access))
  #xBEEF)
(defun tlb-fault (va access level reason)
  (declare (type u64 va) (type u8 access level reason) (ignore va access level reason))
  0)
(defun tlbp-read32 (a) (declare (type u32 a)) (mem-read 32 a :le))
(defun tlbp-write32 (a v) (declare (type u32 a v)) (mem-write 32 a v :le))

(defpt tlbs :format tlb-toy :storage (:arena) :bounds (:cover #x400000 :leaf-bits 4) :form :sparse
  :miss tlb-miss :target (:wide 39))
(defpt tlbb :format tlb-bus :storage (:bus tlbp 32) :root #x10000 :form :sparse
  :bounds (:cover #x1000000 :leaf-bits 8) :fault tlb-fault :target (:flat))
(defpt tlbw :format tlb-wide :storage (:arena) :bounds (:cover #x1000000 :leaf-bits 16) :form :sparse
  :miss tlb-miss :target (:wide 39))

(defun chk (what got want)
  (declare (type u64 got want))
  (host-write-string (if (= got want) "ok " "FAIL ")) (host-write-string what) (host-write-string ": ")
  (host-write-hex got 8)
  (unless (= got want) (host-write-string " want ") (host-write-hex want 8))
  (host-newline))

(defun chk64 (what got want)
  (declare (type u64 got want))
  (host-write-string (if (= got want) "ok " "FAIL ")) (host-write-string what) (host-write-string ": ")
  (host-write-hex got 16)
  (unless (= got want) (host-write-string " want ") (host-write-hex want 16))
  (host-newline))

;; Count active TLB entries matching the current generation for tlbs (gen in bits 46..63, shift 44, mask #xFFFFC)
(defun tlb-count-live-s ()
  (let ((n 0) (g *tlbs-pt-tlb-gen*))
    (declare (type u32 n) (type u64 g))
    (dotimes (i 1024)
      (when (= (logand (ash (aref *tlbs-pt-tlb* i) -44) #xFFFFC) g)
        (setq n (+ n 1))))
    n))

;; Count active TLB entries matching the current generation for tlbb (gen in bits 42..63, shift 32, mask #xFFFFFC00)
(defun tlb-count-live-b ()
  (let ((n 0) (g *tlbb-pt-tlb-gen*))
    (declare (type u32 n) (type u64 g))
    (dotimes (i 1024)
      (when (= (logand (ash (aref *tlbb-pt-tlb* i) -32) #xFFFFFC00) g)
        (setq n (+ n 1))))
    n))

(defun build-bus-tables ()
  (dotimes (i 2048) (mem-write 32 (+ #x10000 (* i 4)) 0 :le))
  (mem-write 32 #x10000 #x11001 :le)
  (mem-write 32 (+ #x11000 (* 4 #x20)) #x80001 :le)
  (mem-write 32 (+ #x11000 (* 4 #x21)) #x81001 :le)
  nil)

(define-entry main "main" ()
  (host-wmem-reserve 39)
  (pt-reset tlbs)
  (chk "initial tlb empty" (tlb-count-live-s) 0)
  ;; miss -> populate -> hit (key #x100 -> hi=0, slot 256)
  (chk "map page" (pt-map tlbs #x100000 #x2000000 #x1000 :attrs ((kind 7))) 1)
  (chk "tlb slot 256 empty before lookup" (aref *tlbs-pt-tlb* 256) 0)
  (chk "miss populates tlb" (pt-translate tlbs #x100123 +pt-read+) #x2000123)
  (chk "tlb slot 256 tag matches gen" (ash (aref *tlbs-pt-tlb* 256) -44) *tlbs-pt-tlb-gen*)
  (chk "tlb hit same page" (pt-translate tlbs #x100456 +pt-read+) #x2000456)
  (chk "tlb hit kind" (pt-field tlbs (pt-entry tlbs #x100789) 'kind) 7)
  (chk "span max=1 hits tlb" (ldb (byte 64 0) (pt-span tlbs #x100800 1 +pt-read+)) #x2000800)
  (chk "span max=1 len" (ldb (byte 64 64) (pt-span tlbs #x100800 1 +pt-read+)) 1)
  ;; power-of-2 stride (+256 KiB, key #x140 -> slot 320): no collision, and small map keeps slot 256 warm!
  (chk "map +256K page" (pt-map tlbs #x140000 #x3000000 #x1000 :attrs ((kind 9))) 1)
  (chk "small map kept slot 256 live" (tlb-count-live-s) 1)
  (chk "lookup +256K page" (pt-translate tlbs #x140020 +pt-read+) #x3000020)
  (chk "both 256K-strided pages live" (tlb-count-live-s) 2)
  ;; exact XOR-shift collision on slot 256: key #x521 has hi=1, f(1)=#x21, lo=#x121 -> #x121^#x21 = #x100 = 256
  (chk "map colliding page" (pt-map tlbs #x521000 #x3500000 #x1000 :attrs ((kind 4))) 1)
  (chk "colliding map cleared slot 256" (aref *tlbs-pt-tlb* 256) 0)
  (chk "lookup page A" (pt-translate tlbs #x100010 +pt-read+) #x2000010)
  (chk "lookup colliding page B" (pt-translate tlbs #x521020 +pt-read+) #x3500020)
  (chk "slot 256 holds B tag" (ash (aref *tlbs-pt-tlb* 256) -44) (logior *tlbs-pt-tlb-gen* 1))
  (chk "refill page A" (pt-translate tlbs #x100030 +pt-read+) #x2000030)
  (chk "slot 256 holds A tag" (ash (aref *tlbs-pt-tlb* 256) -44) *tlbs-pt-tlb-gen*)
  ;; single-page PUT and DROP coherence
  (let ((c (tlbs-pt-chunk #x100 0)))
    (declare (type u32 c))
    (tlbs-pt-put c #x100 (logior 1 #x4000000 (ash 5 56)))
    (chk "put cleared slot 256" (aref *tlbs-pt-tlb* 256) 0)
    (chk "after put translate" (pt-translate tlbs #x100040 +pt-read+) #x4000040)
    (chk "after put kind" (pt-field tlbs (pt-entry tlbs #x100040) 'kind) 5)
    (tlbs-pt-drop c #x100)
    (chk "drop cleared slot 256" (aref *tlbs-pt-tlb* 256) 0)
    (chk "after drop miss" (pt-translate tlbs #x100040 +pt-read+) #xBEEF))
  ;; selective PROTECT and UNMAP coherence (unrelated page #x140 stays live!)
  (chk "remap page A" (pt-map tlbs #x100000 #x5000000 #x1000 :attrs ((kind 2))) 1)
  (chk "warm page A before protect" (pt-field tlbs (pt-entry tlbs #x100000) 'kind) 2)
  (pt-protect tlbs #x100000 #x1000 :attrs ((kind 11)))
  (chk "protect cleared slot 256" (aref *tlbs-pt-tlb* 256) 0)
  (chk "protect preserved unrelated slot 320" (tlb-count-live-s) 1)
  (chk "after protect kind" (pt-field tlbs (pt-entry tlbs #x100000) 'kind) 11)
  (pt-unmap tlbs #x100000 #x1000)
  (chk "unmap cleared slot 256" (aref *tlbs-pt-tlb* 256) 0)
  (chk "unmap preserved unrelated slot 320" (tlb-count-live-s) 1)
  (chk "after unmap miss" (pt-translate tlbs #x100000 +pt-read+) #xBEEF)
  ;; bulk MAP (>256 pages = #x101000 bytes) bumps generation O(1) and invalidates all prior entries
  (let ((g0 *tlbs-pt-tlb-gen*))
    (declare (type u64 g0))
    (chk "bulk map 257 pages" (pt-map tlbs #x600000 #x7000000 #x101000 :attrs ((kind 3))) 1)
    (chk "bulk map bumped gen" (if (/= *tlbs-pt-tlb-gen* g0) 1 0) 1)
    (chk "bulk map invalidated live entries" (tlb-count-live-s) 0))
  ;; generation wraparound: set gen to gen-limit (#xFFFFC), populate, flush -> resets to gen-step (4) and clears array
  (setq *tlbs-pt-tlb-gen* #xFFFFC)
  (chk "warm at gen limit" (pt-translate tlbs #x600000 +pt-read+) #x7000000)
  (chk "1 entry live at gen limit" (tlb-count-live-s) 1)
  (tlbs-pt-tlb-flush)
  (chk "wraparound reset gen to 4" *tlbs-pt-tlb-gen* 4)
  (chk "wraparound cleared array" (tlb-count-live-s) 0)
  ;; out-of-packed-range PA (> 44 bits): exact via DIR/LEAF without truncating into packed TLB
  (chk "map 45-bit PA" (pt-map tlbs #x300000 #x100000000000 #x1000 :attrs ((kind 13))) 1)
  (chk64 "45-bit PA exact translate" (pt-translate tlbs #x300123 +pt-read+) #x100000000123)
  (chk "45-bit PA skipped packed tlb" (aref *tlbs-pt-tlb* 768) 0)
  ;; RESET coherence (O(1) gen bump)
  (chk "warm page 1" (pt-translate tlbs #x600000 +pt-read+) #x7000000)
  (chk "warm page 2" (pt-translate tlbs #x601000 +pt-read+) #x7001000)
  (chk "tlb has 2 live entries" (tlb-count-live-s) 2)
  (pt-reset tlbs)
  (chk "reset flushed tlb" (tlb-count-live-s) 0)
  (chk "after reset miss" (pt-translate tlbs #x600000 +pt-read+) #xBEEF)
  ;; bus-backed sparse table: FILL populates TLB immediately; single-page and full INVALIDATE
  (build-bus-tables)
  (chk "bus fill page 0x20" (pt-translate tlbb #x20010 +pt-read+) #x80010)
  (chk "bus fill populated slot 32" (ash (aref *tlbb-pt-tlb* 32) -32) *tlbb-pt-tlb-gen*)
  (chk "bus warm tlb 0x20" (pt-translate tlbb #x20020 +pt-read+) #x80020)
  (mem-write 32 (+ #x11000 (* 4 #x20)) #x90001 :le)
  (chk "bus cached before inv" (pt-translate tlbb #x20030 +pt-read+) #x80030)
  (pt-invalidate tlbb #x20000)
  (chk "bus single inv cleared slot" (aref *tlbb-pt-tlb* 32) 0)
  (chk "bus after single inv" (pt-translate tlbb #x20030 +pt-read+) #x90030)
  (chk "bus fill page 0x21" (pt-translate tlbb #x21000 +pt-read+) #x81000)
  (chk "bus tlb slot 33 populated" (ash (aref *tlbb-pt-tlb* 33) -32) *tlbb-pt-tlb-gen*)
  (mem-write 32 (+ #x11000 (* 4 #x21)) #x91001 :le)
  (pt-invalidate tlbb)
  (chk "bus full inv flushed tlb" (tlb-count-live-b) 0)
  (chk "bus after full inv" (pt-translate tlbb #x21004 +pt-read+) #x91004)
  ;; unpacked 2-word TLB fallback (44-bit VA + 56-bit PA)
  (pt-reset tlbw)
  (chk "wide map" (pt-map tlbw #x1000000000 #x200000000000 #x2000 :attrs ((kind 19))) 1)
  (chk64 "wide miss translate" (pt-translate tlbw #x1000000456 +pt-read+) #x200000000456)
  (chk64 "wide hit translate" (pt-translate tlbw #x1000000789 +pt-read+) #x200000000789)
  (chk "wide hit kind" (pt-field tlbw (pt-entry tlbw #x1000000789) 'kind) 19)
  (pt-protect tlbw #x1000000000 #x1000 :attrs ((kind 23)))
  (chk "wide after protect kind" (pt-field tlbw (pt-entry tlbw #x1000000000) 'kind) 23)
  (pt-unmap tlbw #x1000000000 #x1000)
  (chk "wide after unmap miss" (pt-translate tlbw #x1000000000 +pt-read+) #xBEEF))

#-ctil (main)
