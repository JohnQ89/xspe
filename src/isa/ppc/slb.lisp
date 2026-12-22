;;;; slb.lisp - the Cell's 64-bit address translation: the SLB, the page table walk and real mode.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded for a model with the feature :oea64 (cellhv, files.cmake), after util.lisp, before
;;;; oea64.lisp's instructions. It is [PPCISA] Book III chapter 4 (PowerISA 2.02; sections cited
;;;; below): the SLB (4.4), the storage description and the page table (4.5), the protection
;;;; (4.10) and real addressing mode (4.2.6). The machine's bus calls (ppc64-translate cpu ea
;;;; access) for each load, store and fetch (bus.lisp); a fault returns +ppc64-fault+ and leaves
;;;; the exception in ppu-exc (DAR and DSISR for a data fault, fault-srr1 for an instruction one),
;;;; and the machine's access returns nothing and writes nothing.
;;;;
;;;; Each thread keeps the translations it used last (ppu-tlb-ea, ppu-tlb-pa). The Cell's TLB is one for both
;;;; threads, so what invalidates it (tlbie, tlbiel, a write of SDR1) clears both copies (ppu-tlb-invalidated,
;;;; ppu-shared-spr-written: the machine's); an SLB instruction clears its own thread's.
;;;;
;;;; The SLB entry (4.4.1, Figure 21): slb-e holds the ESID word, bits 27:63 LSB-0 (manual ESID
;;;; 0:35 at LSB 63:28, V at LSB 27); slb-v holds the VSID word, the VSID 52 bits at LSB 63:12 and
;;;; Ks Kp N L C at LSB 11:7 (manual 89 93). slbmte writes both as the manual's Figure 32 says.
;;;;
;;;; The page table (4.5.1, 4.5.2): SDR1's HTABORG (manual 2:45) and HTABSIZE (59:63). A PTE is two
;;;; doublewords, read and written through ppc64-phys-read64 and ppc64-phys-write64, which the
;;;; machine defines again (the flat memory is the default, for tests). The physical reads and
;;;; writes of the walk are not translated (4.2.6.3: implicit accesses are real).

(in-package :isa.ppc)

;; no real address: the access faulted and the exception is in ppu-exc
(defconstant +ppc64-fault+ #xFFFFFFFFFFFFFFFF)

;; the kinds of access the translation is asked for
(defconstant +acc-load+ 0)
(defconstant +acc-store+ 1)
(defconstant +acc-fetch+ 2)

;; the physical doubleword the walk reads and writes (a machine's own definitions are the ones called)
(declaim (notinline ppc64-phys-read64 ppc64-phys-write64))
(defun ppc64-phys-read64 (pa)
  "the doubleword at physical address PA (the flat memory unless the machine defines it)"
  (declare (type (unsigned-byte 64) pa))
  (with-isa (ppu) (mem-read 64 pa (mem-order))))

(defun ppc64-phys-write64 (pa v)
  "the doubleword V stored at physical address PA (the flat memory unless the machine defines it)"
  (declare (type (unsigned-byte 64) pa v))
  (with-isa (ppu) (mem-write 64 pa v (mem-order)))
  nil)

;; the doubleword at PA changed from OLD to NEW, or left when it is OLD no more: the other thread or the hypervisor may
;; change an entry while a walk sets its R and C bits (4.9)
(declaim (notinline ppc64-phys-cas64))
(defun ppc64-phys-cas64 (pa old new)
  (declare (type (unsigned-byte 64) pa old new) (ignore old))
  (ppc64-phys-write64 pa new)
  nil)

;; What a machine that runs both threads at once has to do (its own definitions are the ones called):
;; PPC-FENCE, this thread's stores are seen by the other before it loads anything after them; PPC-ISYNC, no instruction
;; after this one is one fetched before it; PPC-ICBI, the block at EA is fetched again
(declaim (notinline ppc-fence ppc-isync ppc-icbi))
(defun ppc-fence () nil)
(defun ppc-isync (cpu) (declare (type ppu cpu) (ignore cpu)) nil)
(defun ppc-icbi (cpu ea) (declare (type ppu cpu) (type (unsigned-byte 64) ea) (ignore cpu ea)) nil)
(defun ppc-sync (l)
  "sync with L ([PPCISA] Book II 3.3.3): 0 sync and 2 ptesync order a store before a later load, 1 lwsync does not"
  (declare (type (unsigned-byte 2) l))
  (unless (= l 1) (ppc-fence))
  nil)

;;; the SLB instructions' values (4.11.3.1, Figures 32 to 34)

;;; the TLB/ERAT cache (256-entry direct-mapped by 4 KiB page): caches resolved (EA, PR) -> (RA, wr, exec)
;;; with targeted ESID invalidation on slbmte/slbie/slbia and full flush on tlbie/tlbiel/mtspr SDR1/HTAB updates.
;;; The other thread may flush CPU's entries while CPU walks the page table: the count moves first, and the walk looks
;;; at it after it put its entry in (ppc64-virtual), so one of the two takes the entry out.
(defun ppc64-tlb-flush (cpu)
  (declare (type ppu cpu))
  (setf (ppu-mmu-gen cpu) (wrap 64 (+ (ppu-mmu-gen cpu) 1))
        (ppu-kern-gen cpu) (wrap 64 (+ (ppu-kern-gen cpu) 1)))
  (ppc-fence)
  (let ((ta (ppu-tlb-ea cpu)))
    (dotimes (i 256) (setf (aref ta i) 0)))
  nil)

(defun ppc64-tlb-flush-user (cpu)
  "flush TLB entries and advance user mmu-gen while preserving kernel kern-gen (user PTE eviction)"
  (declare (type ppu cpu))
  (setf (ppu-mmu-gen cpu) (wrap 64 (+ (ppu-mmu-gen cpu) 1)))
  (ppc-fence)
  (let ((ta (ppu-tlb-ea cpu)))
    (dotimes (i 256) (setf (aref ta i) 0)))
  nil)

(defun ppc64-tlb-flush-esid (cpu esid)
  "invalidate TLB entries matching 256 MiB segment ESID (bits 63:28)"
  (declare (type ppu cpu) (type (unsigned-byte 64) esid))
  (let ((ta (ppu-tlb-ea cpu))
        (want (logand esid #xFFFFFFFFF0000000)))
    (declare (type (unsigned-byte 64) want))
    (dotimes (i 256)
      (when (= (logand (aref ta i) #xFFFFFFFFF0000000) want)
        (setf (aref ta i) 0))))
  nil)

(defun ppc64-tlb-flush-except-esid (cpu keep-esid)
  "invalidate all TLB entries except those matching 256 MiB segment KEEP-ESID (slbia preserving SLB entry 0)"
  (declare (type ppu cpu) (type (unsigned-byte 64) keep-esid))
  (let ((ta (ppu-tlb-ea cpu))
        (keep (logand keep-esid #xFFFFFFFFF0000000)))
    (declare (type (unsigned-byte 64) keep))
    (dotimes (i 256)
      (unless (= (logand (aref ta i) #xFFFFFFFFF0000000) keep)
        (setf (aref ta i) 0))))
  nil)

;; slbmte: the ESID word is RB's ESID and V (bits 0:36 of RB, LSB 63:27); the VSID word is RS's VSID,
;; Ks, Kp, N, L, C, LP (RS 0:56 and 58:59, LSB 63:7 and 5:4); the index is RB 52:63. An index past the
;; 64 entries is masked to 6 bits (the manual says the high bits must be zero: a programming error, not checked).
(defun slb64-write (cpu rs rb)
  (declare (type ppu cpu) (type (unsigned-byte 64) rs rb))
  (let* ((i (logand rb 63))
         (old-e (aref (ppu-slb-e cpu) i))
         (new-e (logand rb #xFFFFFFFFF8000000)))
    (declare (type (unsigned-byte 64) old-e new-e))
    (setf (aref (ppu-slb-e cpu) i) new-e
          (aref (ppu-slb-v cpu) i) (logand rs #xFFFFFFFFFFFFFFB0)
          (ppu-mmu-gen cpu) (wrap 64 (+ (ppu-mmu-gen cpu) 1)))
    (when (= i 0)
      (setf (ppu-kern-gen cpu) (wrap 64 (+ (ppu-kern-gen cpu) 1))))
    (when (= (ldb (byte 1 27) old-e) 1)
      (ppc64-tlb-flush-esid cpu old-e))
    (when (and (= (ldb (byte 1 27) new-e) 1)
               (/= (logand new-e #xFFFFFFFFF0000000) (logand old-e #xFFFFFFFFF0000000)))
      (ppc64-tlb-flush-esid cpu new-e)))
  nil)

;; slbie: the entry whose ESID (RB 0:35) and V are set loses its V; flush only matching TLB entries
(defun slb64-invalidate (cpu rb)
  (declare (type ppu cpu) (type (unsigned-byte 64) rb))
  (let ((esid (logand rb #xFFFFFFFFF0000000))
        (e0 (aref (ppu-slb-e cpu) 0)))
    (declare (type (unsigned-byte 64) esid e0))
    (dotimes (i 64)
      (let ((e (aref (ppu-slb-e cpu) i)))
        (when (and (= (ldb (byte 1 27) e) 1) (= (logand e #xFFFFFFFFF0000000) esid))
          (setf (aref (ppu-slb-e cpu) i) (logand e (lognot (ash 1 27)))))))
    (setf (ppu-mmu-gen cpu) (wrap 64 (+ (ppu-mmu-gen cpu) 1)))
    (when (and (= (ldb (byte 1 27) e0) 1) (= (logand e0 #xFFFFFFFFF0000000) esid))
      (setf (ppu-kern-gen cpu) (wrap 64 (+ (ppu-kern-gen cpu) 1))))
    (ppc64-tlb-flush-esid cpu esid))
  nil)

;; slbia: every entry but entry 0 loses its V ([PPCISA] Book III, [PEM64] slbia: "for each SLB entry
;; except SLB entry 0 SLBE[V] <- 0"); preserve TLB entries belonging to SLB entry 0 when valid
(defun slb64-invalidate-all (cpu)
  (declare (type ppu cpu))
  (loop for i from 1 below 64
        do (setf (aref (ppu-slb-e cpu) i) (logand (aref (ppu-slb-e cpu) i) (lognot (ash 1 27)))))
  (let ((e0 (aref (ppu-slb-e cpu) 0)))
    (declare (type (unsigned-byte 64) e0))
    (if (= (ldb (byte 1 27) e0) 1)
        (progn
          (setf (ppu-mmu-gen cpu) (wrap 64 (+ (ppu-mmu-gen cpu) 1)))
          (ppc64-tlb-flush-except-esid cpu e0))
        (ppc64-tlb-flush cpu)))
  nil)

;; slbmfee and slbmfev: the entry's ESID word and VSID word, RB's index
(defun slb64-esid-word (cpu rb)
  (declare (type ppu cpu) (type (unsigned-byte 64) rb))
  (aref (ppu-slb-e cpu) (logand rb 63)))

(defun slb64-vsid-word (cpu rb)
  (declare (type ppu cpu) (type (unsigned-byte 64) rb))
  (aref (ppu-slb-v cpu) (logand rb 63)))

;;; the search (4.4.2): the slot whose V is set and whose ESID (EA 0:35) matches, or 64 for a
;;; segment fault

(defun ppc64-slb-search (cpu ea)
  "the SLB slot that translates EA, or 64 when none does (a segment fault)"
  (declare (type ppu cpu) (type (unsigned-byte 64) ea))
  (let ((found 64) (esid (ash ea -28)))
    (declare (type (unsigned-byte 8) found) (type (unsigned-byte 36) esid))
    (dotimes (i 64)
      (let ((e (aref (ppu-slb-e cpu) i)))
        (when (and (= found 64) (= (ldb (byte 1 27) e) 1) (= (ash e -28) esid))
          (setq found i))))
    found))

;;; the faults (5.5.3 to 5.5.6). A data fault sets DAR (the effective address) and DSISR; an
;;; instruction fault leaves its SRR1 bits in fault-srr1 for the interrupt.

(defun ppc64-data-fault (cpu ea access bits)
  (declare (type ppu cpu) (type (unsigned-byte 64) ea) (type (unsigned-byte 2) access)
           (type (unsigned-byte 32) bits))
  (setf (aref (ppu-spr cpu) +spr-dar+) ea
        (aref (ppu-spr cpu) +spr-dsisr+) (logior bits (if (= access +acc-store+) +dsisr-store+ 0))
        (ppu-exc cpu) +exc-dsi+)
  +ppc64-fault+)

(defun ppc64-segment-fault (cpu ea access)
  (declare (type ppu cpu) (type (unsigned-byte 64) ea) (type (unsigned-byte 2) access))
  (if (= access +acc-fetch+)
      (setf (ppu-exc cpu) +exc-iseg+)
      (setf (aref (ppu-spr cpu) +spr-dar+) ea
            (ppu-exc cpu) +exc-dseg+))
  +ppc64-fault+)

(defun ppc64-not-found (cpu ea access)
  (declare (type ppu cpu) (type (unsigned-byte 64) ea) (type (unsigned-byte 2) access))
  (if (= access +acc-fetch+)
      (progn (setf (ppu-fault-srr1 cpu) +srr1-isi-notfound+ (ppu-exc cpu) +exc-isi+)
             +ppc64-fault+)
      (ppc64-data-fault cpu ea access +dsisr-notfound+)))

;;; real addressing mode (4.2.6): MSR[IR] for a fetch, MSR[DR] for data, both clear

(defmacro def-rmls-shift ()
  "PPC64-RMLS-SHIFT: the power of 2 of the real mode limit LPCR[RMLS] value N selects, from the
   model's :rmls-shifts (Book III leaves the limits to the implementation, 4.2.6.2)"
  (let ((shifts (getf (find-model (isa-model 'ppu)) :rmls-shifts)))
    (unless (= (length shifts) 16)
      (error "the PPU model gives no :rmls-shifts (16 powers of 2, one per LPCR[RMLS] value)"))
    `(defun ppc64-rmls-shift (n)
       (declare (type (unsigned-byte 4) n))
       (case n ,@(loop for s in shifts for k from 0 collect `(,k ,s)) (t 20)))))
(def-rmls-shift)

(defun ppc64-real (cpu ea access)
  "the real address of EA in real addressing mode (4.2.6.1 to 4.2.6.3)"
  (declare (type ppu cpu) (type (unsigned-byte 64) ea) (type (unsigned-byte 2) access))
  (let ((msr (ppu-msr cpu))
        (lpcr (aref (ppu-spr cpu) +spr-lpcr+))
        (mask62 (1- (ash 1 62))))
    (cond ((= (ldb (byte 1 +msr-hv+) msr) 1)
           ;; hypervisor: EA0 = 0 goes through HRMOR, EA0 = 1 is the real address (4.2.6.1)
           (if (= (ldb (byte 1 63) ea) 0)
               (logior (logand ea mask62) (logand (aref (ppu-spr cpu) +spr-hrmor+) mask62))
               (logand ea mask62)))
          ((and (= (ldb (byte 1 +lpcr-lpes1+) lpcr) 1)
                (< (logand ea mask62) (ash 1 (ppc64-rmls-shift (ldb (byte 4 +lpcr-rmls+) lpcr)))))
           ;; offset real mode (4.2.6.2): below the limit LPCR[RMLS] selects, EA bits 2:63 ORed with RMOR
           (logior (logand ea mask62) (logand (aref (ppu-spr cpu) +spr-rmor+) mask62)))
          (t
           ;; LPES1 = 0 and not hypervisor, or at or above the real mode limit: no access (Figure 31,
           ;; a storage exception, 4.10.2; [CBEHB] 11.2.3: SRR1[36] set)
           (if (= access +acc-fetch+)
               (progn (setf (ppu-fault-srr1 cpu) +srr1-isi-protect+ (ppu-exc cpu) +exc-isi+)
                      +ppc64-fault+)
               (ppc64-data-fault cpu ea access +dsisr-protect+))))))

;;; the page table (4.5)

;; The search takes the storage description register's value, not the thread: the Cell's MFC
;; searches the same page table through its own MFC_SDR, whose format is SDR1's ([CBEREG] 3.2.6.1).

;; the PTEG's real address for HASH (39 bits): SDR1's HTABORG 2:17 (high 16 bits), the hash's bits
;; 0:27 masked by HTABSIZE ORed with HTABORG's low 28 bits, the hash's bits 28:38 and seven zeros
(defun ppc64-pteg (sdr1 hash)
  (declare (type (unsigned-byte 64) sdr1) (type (unsigned-byte 39) hash))
  (let* ((mask (1- (ash 1 (ldb (byte 5 0) sdr1))))
         (lo28 (ldb (byte 28 18) sdr1))
         (hi16 (ldb (byte 16 46) sdr1))
         (mid (logior (logand (ash hash -11) mask) lo28)))
    (logior (ash hi16 46) (ash mid 18) (ash (logand hash #x7FF) 7))))

;; the PTE of the PTEG at HASH whose H bit is HBIT, V is set, L is LARGE, and whose AVPN (the
;; doubleword's bits 0:56, LSB 63:7) matches VA57 under MASK57; the PTE's address, or +ppc64-fault+
(defun ppc64-pte-find (sdr1 hash hbit va57 mask57 large)
  (declare (type (unsigned-byte 64) sdr1) (type (unsigned-byte 39) hash) (type (unsigned-byte 1) hbit large)
           (type (unsigned-byte 57) va57 mask57))
  (let ((base (ppc64-pteg sdr1 hash)) (found +ppc64-fault+))
    (declare (type (unsigned-byte 64) base found))
    (dotimes (i 8)
      (let* ((pte (+ base (* 16 i)))
             (dw0 (ppc64-phys-read64 pte)))
        (when (and (= found +ppc64-fault+)
                   (= (ldb (byte 1 0) dw0) 1)
                   (= (ldb (byte 1 1) dw0) hbit)
                   (= (ldb (byte 1 2) dw0) large)
                   (= (logand (logxor (ash dw0 -7) va57) mask57) 0))
          (setq found pte))))
    found))

;; the access permitted by the PTE's PP (2 bits) under the key (Figure 30): a store needs read/write,
;; a load or a fetch anything but no access
(defun ppc64-pp-read-p (key pp)
  (declare (type (unsigned-byte 1) key) (type (unsigned-byte 2) pp))
  (not (and (= key 1) (= pp 0))))

(defun ppc64-pp-write-p (key pp)
  (declare (type (unsigned-byte 1) key) (type (unsigned-byte 2) pp))
  (or (and (= key 0) (/= pp 3)) (and (= key 1) (= pp 2))))

;; the translation through the PTE at PTE: the checks of 4.10.1, the R and C bits (4.9), and the
;; real address (4.5.3: RPN 0:61-p with the low p bits of EA)
(defun ppc64-pte-use (cpu ea access pte slbw p)
  (declare (type ppu cpu) (type (unsigned-byte 64) ea pte slbw) (type (unsigned-byte 2) access)
           (type (unsigned-byte 6) p))
  (let* ((dw1 (ppc64-phys-read64 (+ pte 8)))
         (pp (ldb (byte 2 0) dw1))
         (n (logior (ldb (byte 1 2) dw1) (ldb (byte 1 9) slbw)))
         (g (ldb (byte 1 3) dw1))
         (pr (ldb (byte 1 +msr-pr+) (ppu-msr cpu)))
         (key (logior (logand (ldb (byte 1 10) slbw) pr) (logand (ldb (byte 1 11) slbw) (- 1 pr))))
         (fetch (= access +acc-fetch+))
         (store (= access +acc-store+)))
    (declare (type (unsigned-byte 1) pr key n g) (type (unsigned-byte 64) dw1))
    (cond ((and fetch (or (= n 1) (= g 1)))
           (setf (ppu-fault-srr1 cpu) +srr1-isi-guarded+ (ppu-exc cpu) +exc-isi+)
           +ppc64-fault+)
          ((if store (not (ppc64-pp-write-p key pp)) (not (ppc64-pp-read-p key pp)))
           (if fetch
               (progn (setf (ppu-fault-srr1 cpu) +srr1-isi-protect+ (ppu-exc cpu) +exc-isi+)
                      +ppc64-fault+)
               (ppc64-data-fault cpu ea access +dsisr-protect+)))
          (t
           (let* ((dw1b (logior dw1 (ash 1 8) (if store (ash 1 7) 0)))
                  (ra (logior (logand dw1 (logandc2 #x3FFFFFFFFFFFF000 (1- (ash 1 p))))
                              (logand ea (1- (ash 1 p)))))
                  (idx (logand (ash ea -12) 255))
                  (wr (if (and (= (ldb (byte 1 7) dw1b) 1) (ppc64-pp-write-p key pp)) 4 0))
                  (ex (if (and (= n 0) (= g 0)) 8 0)))
             (when (/= dw1b dw1) (ppc64-phys-cas64 (+ pte 8) dw1 dw1b))
             (setf (aref (ppu-tlb-ea cpu) idx) (logior (logand ea #xFFFFFFFFFFFFF000) (ash pr 1) wr ex 1)
                   (aref (ppu-tlb-pa cpu) idx) (logand ra #xFFFFFFFFFFFFF000))
             ra)))))

;; the PTE of EA in the segment of the VSID word SLBW, pages of 2^P bytes, in the page table SDR1
;; names: the primary hash, then the secondary (4.5.2); the PTE's address, or +ppc64-fault+
(defun ppc64-pte-search (sdr1 slbw ea p)
  (declare (type (unsigned-byte 64) sdr1 slbw ea) (type (unsigned-byte 6) p))
  (let* ((vsid (ash slbw -12))
         (large (ldb (byte 1 8) slbw))
         (off (logand ea #xFFFFFFF))
         (pgidx (logand (ash off (- p)) (1- (ash 1 (- 28 p)))))
         (h1 (logxor (logand vsid #x7FFFFFFFFF) pgidx))
         (h2 (logand (lognot h1) #x7FFFFFFFFF))
         (va57 (logior (ash vsid 5) (ash off -23)))
         (q (min 5 (- 28 p)))
         (mask57 (logandc2 (1- (ash 1 57)) (1- (ash 1 (- 5 q)))))
         (pte (ppc64-pte-find sdr1 h1 0 va57 mask57 large)))
    (declare (type (unsigned-byte 64) vsid off pte))
    (if (= pte +ppc64-fault+)
        (ppc64-pte-find sdr1 h2 1 va57 mask57 large)
        pte)))

;;; virtual addressing mode (4.4, 4.5)

(defun ppc64-virtual (cpu ea access)
  "the real address of EA under the SLB and the page table (MSR[IR] or MSR[DR] set)"
  (declare (type ppu cpu) (type (unsigned-byte 64) ea) (type (unsigned-byte 2) access))
  (let* ((idx (logand (ash ea -12) 255))
         (tag (aref (ppu-tlb-ea cpu) idx))
         (pr (ldb (byte 1 +msr-pr+) (ppu-msr cpu)))
         (want (logior (logand ea #xFFFFFFFFFFFFF000) (ash pr 1) 1)))
    (declare (type (unsigned-byte 8) idx) (type (unsigned-byte 64) tag want) (type (unsigned-byte 1) pr))
    (when (and (= (logand tag #xFFFFFFFFFFFFF003) want)
               (cond ((= access +acc-store+) (= (logand tag 4) 4))
                     ((= access +acc-fetch+) (= (logand tag 8) 8))
                     (t t)))
      (return-from ppc64-virtual (logior (aref (ppu-tlb-pa cpu) idx) (logand ea #xFFF)))))
  (with-isa (ppu)
    (let ((slot (ppc64-slb-search cpu ea)))
      (declare (type (unsigned-byte 8) slot))
      (if (= slot 64)
          (ppc64-segment-fault cpu ea access)
          (let* ((gen (ppu-mmu-gen cpu))
                 (slbw (aref (ppu-slb-v cpu) slot))
                 (large (ldb (byte 1 8) slbw))
                 (lp (ldb (byte 2 4) slbw))
                 (p (cond ((= large 0) 12)
                          ((= lp 1) 16)
                          (t (model-value :large-page-shift))))
                 (pte (ppc64-pte-search (aref (ppu-spr cpu) +spr-sdr1+) slbw ea p)))
            (declare (type (unsigned-byte 64) gen slbw pte) (type (unsigned-byte 6) p) (type (unsigned-byte 2) lp))
            (if (= pte +ppc64-fault+)
                (ppc64-not-found cpu ea access)
                (let ((ra (ppc64-pte-use cpu ea access pte slbw p)))
                  (declare (type (unsigned-byte 64) ra))
                  ;; flushed since the walk began: the entry it read may be the one that went (ppc64-tlb-flush)
                  (ppc-fence)
                  (unless (= (ppu-mmu-gen cpu) gen) (setf (aref (ppu-tlb-ea cpu) (logand (ash ea -12) 255)) 0))
                  ra)))))))

;;; the translation the machine's bus calls (4.2.6, 4.4, 4.5)

(defun ppc64-translate (cpu ea access)
  "the real address of EA for an access (+acc-load+, +acc-store+ or +acc-fetch+): EA's own in
   real addressing mode, else through the SLB and the page table; +ppc64-fault+ when it faults,
   with the exception in ppu-exc. In 32-bit mode (MSR[SF] = 0), the high 32 bits of EA are ignored."
  (declare (type ppu cpu) (type (unsigned-byte 64) ea) (type (unsigned-byte 2) access))
  (let* ((msr (ppu-msr cpu))
         (a (if (= (ldb (byte 1 +msr-sf+) msr) 0) (logand ea #xFFFFFFFF) ea))
         (on (ldb (byte 1 (if (= access +acc-fetch+) +msr-ir+ +msr-dr+)) msr)))
    (if (= on 0)
        (ppc64-real cpu a access)
        (ppc64-virtual cpu a access))))
