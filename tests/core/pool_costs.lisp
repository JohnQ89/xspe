;;;; pool_costs.lisp - unit tests for thread-count-aware pool-costs lookup (#2923).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(let ((fails 0))
  (flet ((chk (name cond)
           (unless cond
             (format t "FAIL: ~A~%" name)
             (incf fails))))
    ;; 1. Backward-compatible 1-arg lookup against committed *pool-costs*
    (let ((skl (pool-costs "SKL"))
          (z2 (pool-costs 'znver2))
          (z4 (pool-costs "znver4"))
          (none (pool-costs "UNKNOWN-UARCH")))
      (chk "1-arg SKL found" (and skl (= (getf skl :threads) 6)))
      (chk "1-arg ZNVER2 symbol found" (and z2 (= (getf z2 :threads) 16)))
      (chk "1-arg znver4 lowercase found" (and z4 (= (getf z4 :threads) 12)))
      (chk "1-arg unknown returns nil" (null none)))

    ;; 2. Multi-SKU (model, threads) lookup: exact match, nearest match, conservative tie-break
    (let ((*pool-costs*
            '(("ZNVER2" :threads 16 :start 78808 :item 29 :call 5 :machine "Ryzen 7 3700X")
              ("ZNVER2" :threads 8  :start 42000 :item 24 :call 5 :machine "4C/8T Zen 2")
              ("SKL"    :threads 6  :start 22400 :item 72 :call 6 :machine "i5-9400"))))
      (chk "1-arg returns first entry" (= (getf (pool-costs "ZNVER2") :threads) 16))
      (chk "2-arg exact 16T" (= (getf (pool-costs "ZNVER2" 16) :start) 78808))
      (chk "2-arg exact 8T" (= (getf (pool-costs "ZNVER2" 8) :start) 42000))
      (chk "2-arg nearest 10T -> 8T" (= (getf (pool-costs "ZNVER2" 10) :threads) 8))
      (chk "2-arg nearest 14T -> 16T" (= (getf (pool-costs "ZNVER2" 14) :threads) 16))
      (chk "2-arg tie 12T prefers fewer threads (8T)" (= (getf (pool-costs "ZNVER2" 12) :threads) 8))
      (chk "2-arg single-entry model fallback" (= (getf (pool-costs "SKL" 12) :threads) 6))
      (chk "2-arg nil/0 threads falls back to first"
           (and (= (getf (pool-costs "ZNVER2" nil) :threads) 16)
                (= (getf (pool-costs "ZNVER2" 0) :threads) 16)))
      (chk "2-arg unknown model returns nil" (null (pool-costs "NOPE" 8)))))

  (when (> fails 0)
    (error "core_pool_costs: ~D failure(s)" fails))
  (format t "core_pool_costs: all checks passed~%"))
