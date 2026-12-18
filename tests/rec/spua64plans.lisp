;;;; spua64plans.lisp - rec_spua64's plans (PPU -> A64 and SPU -> A64, the auto pairs'), sharded before src/rec/.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Runs ahead of src/rec/ in rec_spua64 and its parallel search fixtures (tests/rec/tests.cmake) so
;;;; that all shards share identical %input-digest keys in XSPE_SEARCH_CACHE and survive edits under
;;;; src/rec/.

(in-package :isel)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (run-sharded-plans
   (list (list :key "ppca64" :what "ppu -> a64, every instruction" :isa 'isa.ppc::ppu :parts 32 :auto t
               :narrow-scalar t :limit 3600 :var '*ppca64-auto*
               :search (lambda (part parts cache-file)
                         (auto-pair-plans "ppu -> a64, every instruction" 'isa.ppc::ppu (isel-host :a64)
                                          :part part :parts parts :narrow-scalar t :limit 3600
                                          :cache-file cache-file)))
         (list :key "spua64" :what "spu -> a64, every instruction" :isa 'isa.spu::spu :parts 32 :auto t
               :limit 3600 :var '*spua64-auto*
               :search (lambda (part parts cache-file)
                         (auto-pair-plans "spu -> a64, every instruction" 'isa.spu::spu (isel-host :a64)
                                          :part part :parts parts :limit 3600 :cache-file cache-file))))))
