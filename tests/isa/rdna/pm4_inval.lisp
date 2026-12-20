;;;; pm4_inval.lisp - Surgical PKT3_ACQUIRE_MEM (GL2_WB, GL2_DISCARD, GL2_RANGE=2), 64-bit VA/size splitting,
;;;; and WAIT_REG_MEM(GE) verification across GFX9, GFX10, GFX11, and GFX12 (etaniv71 doc 14).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.rdna)

(let ((wrong 0))
  (labels ((chk (label cond)
             (unless cond
               (incf wrong)
               (format t "FAIL: ~A~%" label)))
           (ib-words (map n)
             (loop for k below n collect (host-amdgpu-map-read32 map (* 4 k)))))
    (let* ((gfx (rdna-gfx))
           (gfx9-p (< gfx 10))
           (gfx12-p (>= gfx 12))
           (want-gl0  (cond (gfx12-p #x00000180) (gfx9-p #x88400000) (t #x00000380)))
           (want-ic   (cond (gfx12-p #x00000181) (gfx9-p #xA8400000) (t #x00000381)))
           (want-wb   (if gfx9-p #x80040008 #x00008000))
           (want-disc (if gfx9-p #x80840000 #x00006000))
           (want-rng  (if gfx9-p #x00000000 #x00001000))
           (want-wbi  (cond (gfx12-p #x0000C180) (gfx9-p #x88C40000) (t #x0000C380)))
           (want-all  (cond (gfx12-p #x0000C181) (gfx9-p #xA8C40000) (t #x0000C381)))
           (cs-hdr    (if gfx9-p #xC0055802 #xC0065802))
           (gfx-hdr   (if gfx9-p #xC0055800 #xC0065800))
           (pkt-dw    (if gfx9-p 7 8)))
      ;; 1. Verify per-generation GCR / CP_COHER_CNTL constants
      (chk "gcr-gl0-gl1-inv"     (= +gcr-gl0-gl1-inv+     want-gl0))
      (chk "gcr-icache-inv"      (= +gcr-icache-inv+      want-ic))
      (chk "gcr-gl2-wb"          (= +gcr-gl2-wb+          want-wb))
      (chk "gcr-gl2-discard-inv" (= +gcr-gl2-discard-inv+ want-disc))
      (chk "gcr-gl2-range"       (= +gcr-gl2-range+       want-rng))
      (chk "gcr-gl2-wb-inv"      (= +gcr-gl2-wb-inv+      want-wbi))
      (chk "gcr-all-inv"         (= +gcr-all-inv+         want-all))

      ;; Open reference kernel BO to capture emitted PM4 dwords
      (setq *amdgpu-ref-mode* :amdgpu
            *amdgpu-ref-trace* nil
            *amdgpu-ref-nodes* (list (list (cond (gfx12-p 152) (gfx9-p 142) ((= gfx 11) 148) (t 143)) #x73DF)))
      (let ((g (make-amdgpu)) (ib (make-rdna-ib)))
        (chk "kmd-open" (= (amdgpu-open g) 1))
        (let* ((vm-rw (logior (amdgpu-const "AMDGPU_VM_PAGE_READABLE")
                              (amdgpu-const "AMDGPU_VM_PAGE_WRITEABLE")))
               (bo (amdgpu-bo-alloc g 4096 (amdgpu-const "AMDGPU_GEM_DOMAIN_GTT")
                                    (amdgpu-const "AMDGPU_GEM_CREATE_CPU_ACCESS_REQUIRED") vm-rw))
               (m (aref (amdgpu-bo-map g) bo)))
          (labels ((expect-acq (label hdr sz-lo sz-hi ba-lo ba-hi gcr)
                     (let* ((got (ib-words m (rdna-ib-pos ib)))
                            (want (if gfx9-p
                                      (list hdr gcr sz-lo sz-hi ba-lo ba-hi #x0000000A)
                                      (list hdr 0 sz-lo sz-hi ba-lo ba-hi #x0000000A gcr))))
                       (chk (format nil "~A-len" label) (= (rdna-ib-pos ib) pkt-dw))
                       (chk label (equal got want)))))
            ;; 2. Full-cache GL2_WB only (keeps GL2 clean & hot)
            (rdna-ib-reset ib m)
            (rdna-ib-acquire-mem ib +gcr-gl2-wb+)
            (expect-acq "full-gl2-wb" cs-hdr #xFFFFFFFF #x000000FF 0 0 want-wb)

            ;; 3. Range-scoped 4 KiB aligned GL2_WB+INV (GL2_RANGE=2 on GFX10+)
            (rdna-ib-reset ib m)
            (rdna-ib-acquire-mem-range ib #x0000000110020000 4096 +gcr-gl2-wb-inv+)
            (expect-acq "range-4k" cs-hdr #x00000010 0 #x01100200 0 (logior want-wbi want-rng))

            ;; 4. Unaligned range spanning 2 x 256B lines: [0x1080, 0x1180) -> [0x1000, 0x1200)
            (rdna-ib-reset ib m)
            (rdna-ib-acquire-mem-range ib #x0000000000001080 256 +gcr-gl2-wb+)
            (expect-acq "range-unaligned" cs-hdr 2 0 #x10 0 (logior want-wb want-rng))

            ;; 5. Single byte at end of 256B line: [0x10FF, 0x1100) -> 1 unit at 0x1000
            (rdna-ib-reset ib m)
            (rdna-ib-acquire-mem-range ib #x00000000000010FF 1 +gcr-gl2-wb+)
            (expect-acq "range-1byte" cs-hdr 1 0 #x10 0 (logior want-wb want-rng))

            ;; 6. >40-bit VA and >32-bit sz256 splitting across BASE/BASE_HI and SIZE/SIZE_HI
            (rdna-ib-reset ib m)
            (rdna-ib-acquire-mem-range ib #x0000800123456700 #x0000010000000100
                                       (logior +gcr-gl2-range+ +gcr-gl2-wb-inv+))
            (expect-acq "range-hi64" cs-hdr #x00000001 #x00000001 #x01234567 #x00000080
                        (logior want-wbi want-rng))

            ;; 7. size=0 fallback clears GL2_RANGE back to ALL (0) and emits full address span
            (rdna-ib-reset ib m)
            (rdna-ib-acquire-mem-range ib #x0000000110020000 0 (logior +gcr-gl2-range+ +gcr-gl2-wb+))
            (expect-acq "range-size0-fallback" cs-hdr #xFFFFFFFF #x000000FF 0 0 want-wb)

            ;; 8. GL2_DISCARD|INV range-scoped (2 MiB dead scratch) and full-cache
            (rdna-ib-reset ib m)
            (rdna-ib-acquire-mem-discard ib #x0000000200000000 #x00200000)
            (expect-acq "discard-range-2m" cs-hdr #x00002000 0 #x02000000 0 (logior want-disc want-rng))

            (rdna-ib-reset ib m)
            (rdna-ib-acquire-mem-discard ib 0 0)
            (expect-acq "discard-full" cs-hdr #xFFFFFFFF #x000000FF 0 0 want-disc)

            ;; 9. Graphics-ring range-scoped PKT3_ACQUIRE_MEM
            (rdna-ib-reset ib m)
            (rdna-ib-gfx-acquire-mem-range ib #x0000000300040000 65536 +gcr-gl2-wb-inv+)
            (expect-acq "gfx-range-64k" gfx-hdr #x00000100 0 #x03000400 0 (logior want-wbi want-rng))

            ;; 10. WAIT_REG_MEM(GE = #x15) on compute and graphics rings
            (rdna-ib-reset ib m)
            (rdna-ib-wait-reg-mem-ge ib #x0000008012345678 42 1 0)
            (chk "wait-ge-compute"
                 (equal (ib-words m (rdna-ib-pos ib))
                        '(#xC0053C02 #x00000015 #x12345678 #x00000080 42 #xFFFFFFFF 1)))

            (rdna-ib-reset ib m)
            (rdna-ib-wait-reg-mem-ge ib #x0000008012345678 99 4 1)
            (chk "wait-ge-gfx"
                 (equal (ib-words m (rdna-ib-pos ib))
                        '(#xC0053C00 #x00000015 #x12345678 #x00000080 99 #xFFFFFFFF 4)))

            ;; 11. rdna-ib-gfx-flush-cb-db-wait uses WAIT_REG_MEM(GE = #x15), never EQ (#x13)
            (rdna-ib-reset ib m)
            (rdna-ib-gfx-flush-cb-db-wait ib #x0000001000040000 7)
            (let ((ws (ib-words m (rdna-ib-pos ib))))
              (chk "cb-db-wait-len" (= (rdna-ib-pos ib) 15))
              (chk "cb-db-wait-ge-hdr" (= (nth 8 ws) #xC0053C00))
              (chk "cb-db-wait-ge-op"  (= (nth 9 ws) #x00000015))
              (chk "cb-db-wait-ge-ref" (= (nth 12 ws) 7)))))
        (amdgpu-close g))

      (format t "pm4_inval gfx=~D: wb=~8,'0X discard=~8,'0X range=~8,'0X wrong=~D~%"
              gfx +gcr-gl2-wb+ +gcr-gl2-discard-inv+ +gcr-gl2-range+ wrong)
      (when (> wrong 0)
        (error "pm4_inval: ~D check(s) failed on gfx~D" wrong gfx)))))
