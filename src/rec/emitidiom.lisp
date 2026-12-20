;;;; emitidiom.lisp - host-neutral JIT loop-idiom fast-path emitter.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Unified host-neutral code generator for src/rec/idiom.lisp's verified self-loop idioms
;;;; (copy, fill). Every host-specific encoding, feature tier, and register choice lives in
;;;; a thin host hook file (src/rec/emit<family>idiom.lisp: emitx86idiom.lisp, emita64idiom.lisp).
;;;;
;;;; Compile-time host hooks (in eval-when):
;;;;   (jid-host-enabled-p)    -> T when the active CPU host supplies idiom encoding hooks
;;;;   (jid-host-regs)         -> plist of caller-saved scratch registers:
;;;;                              (:budget R :cnt R :lim R :save R :dst R :src R :val R :rem R)
;;;;   (jid-host-tier-specs)   -> list of (tier-id alias-width loop-width pre-singles post-singles)
;;;;                              ordered highest-tier first
;;;;
;;;; Run-time host hooks (static subset, zero allocation):
;;;;   (jid-host-tier)                       -> u8 active vector tier gated on *rec-host-features*
;;;;   (jid-host-budget-iters insns)         -> :budget = floor(chain->left / insns)
;;;;   (jid-host-add-imm reg imm)            -> reg += imm (u64)
;;;;   (jid-host-sub-imm reg imm)            -> reg -= imm (u64)
;;;;   (jid-host-add-reg dst src)            -> dst += src (u64)
;;;;   (jid-host-sub-reg dst src)            -> dst -= src (u64)
;;;;   (jid-host-branch-lt-imm reg imm)      -> unsigned reg < imm forward branch fixup (u32)
;;;;   (jid-host-branch-gt-reg a b)          -> unsigned a > b forward branch fixup (u32)
;;;;   (jid-host-branch-le-reg a b)          -> unsigned a <= b forward branch fixup (u32)
;;;;   (jid-host-branch-z reg)               -> reg == 0 forward branch fixup (u32)
;;;;   (jid-host-branch-nz reg)              -> reg != 0 forward branch fixup (u32)
;;;;   (jid-host-jmp)                        -> unconditional forward branch fixup (u32, for rec-patch-rel32)
;;;;   (jid-host-loop-ge-imm reg imm target) -> unsigned reg >= imm backward branch to target
;;;;   (jid-host-dec-and-loop-nz reg target) -> reg -= 1; branch backward to target if reg != 0
;;;;   (jid-host-load-u8-disp dst base disp) -> dst = *(u8*)(base + disp), zero-extended
;;;;   (jid-host-copy-chunk tier width)      -> copy WIDTH bytes [:src] -> [:dst], advance ptrs
;;;;   (jid-host-fill-splat tier)            -> broadcast low byte of :val into vector reg 0
;;;;   (jid-host-fill-chunk tier width)      -> store WIDTH bytes from vector reg 0 (or :val for 1B) to [:dst]
;;;;   (jid-host-vec-epilogue tier)          -> optional tier cleanup before post-singles/tail
;;;;   (jid-host-finish-chain save-reg insns)-> ran = save-reg * insns; debit chain; jump *rec-exit*

(in-package :rec)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun jid-emit-bulk-forms (is-copy r-cnt specs)
    "Build the compile-time specialized bulk copy or fill emitter body from host tier SPECS."
    (let* ((chunk-fn (if is-copy 'jid-host-copy-chunk 'jid-host-fill-chunk))
           (post-singles (fifth (first specs)))
           (tier-branches
             (loop for spec in specs
                   collect (destructuring-bind (tid alias-w loop-w pre-singles post-s) spec
                             (declare (ignore alias-w post-s))
                             `((= tier ,tid)
                               ,@(unless is-copy `((jid-host-fill-splat ,tid)))
                               (setq skip-loop (jid-host-branch-lt-imm ,r-cnt ,loop-w))
                               (setq lbl-loop *rec-pos*)
                               (,chunk-fn ,tid ,loop-w)
                               (jid-host-sub-imm ,r-cnt ,loop-w)
                               (jid-host-loop-ge-imm ,r-cnt ,loop-w lbl-loop)
                               (rec-patch-rel32 skip-loop)
                               ,@(loop for sw in pre-singles
                                       append `((setq skip-s (jid-host-branch-lt-imm ,r-cnt ,sw))
                                                (,chunk-fn ,tid ,sw)
                                                (jid-host-sub-imm ,r-cnt ,sw)
                                                (rec-patch-rel32 skip-s)))
                               (jid-host-vec-epilogue ,tid))))))
      `(let ((lbl-loop 0) (skip-loop 0) (skip-s 0) (lbl-tail 0) (skip-tail 0))
         (declare (type u32 lbl-loop skip-loop skip-s lbl-tail skip-tail)
                  (ignorable skip-s))
         ,(if (= (length tier-branches) 1)
              `(progn ,@(cdar tier-branches))
              `(cond
                 ,@(butlast tier-branches)
                 (t ,@(cdr (car (last tier-branches))))))
         ,@(loop for sw in post-singles
                 append `((setq skip-s (jid-host-branch-lt-imm ,r-cnt ,sw))
                          (,chunk-fn 0 ,sw)
                          (jid-host-sub-imm ,r-cnt ,sw)
                          (rec-patch-rel32 skip-s)))
         (setq skip-tail (jid-host-branch-z ,r-cnt))
         (setq lbl-tail *rec-pos*)
         (,chunk-fn 0 1)
         (jid-host-dec-and-loop-nz ,r-cnt lbl-tail)
         (rec-patch-rel32 skip-tail)
         nil))))

(defmacro define-rec-jit-idiom ()
  (if (and (fboundp 'jid-host-enabled-p) (jid-host-enabled-p))
      (let* ((regs (jid-host-regs))
             (r-budget (getf regs :budget))
             (r-cnt (getf regs :cnt))
             (r-lim (getf regs :lim))
             (r-save (getf regs :save))
             (r-dst (getf regs :dst))
             (r-src (getf regs :src))
             (r-val (getf regs :val))
             (r-rem (getf regs :rem))
             (specs (jid-host-tier-specs))
             (alias-cases (loop for (tid alias-w) in specs collect `((= tier ,tid) ,alias-w))))
        `(progn
           (defun jid-alias-width (tier)
             "Minimum safe non-aliasing forward distance (dst - src) for host vector TIER."
             (declare (type u8 tier) (ignorable tier))
             ,(if (= (length alias-cases) 1)
                  (second (first alias-cases))
                  `(cond ,@(butlast alias-cases) (t ,(second (car (last alias-cases)))))))

           (defun jid-emit-copy-bulk (tier)
             "Copy :cnt bytes from [:src] to [:dst] (non-aliasing, :cnt >= 16). Advances :src/:dst, zeroes :cnt."
             (declare (type u8 tier) (ignorable tier))
             ,(jid-emit-bulk-forms t r-cnt specs))

           (defun jid-emit-fill-bulk (tier)
             "Fill :cnt bytes at [:dst] with low byte of :val (:cnt >= 16). Advances :dst, zeroes :cnt."
             (declare (type u8 tier) (ignorable tier))
             ,(jid-emit-bulk-forms nil r-cnt specs))

           (defun rec-jit-emit-idiom-fastpath ()
             "Emit guarded host-native vector fast-path prefix for the matched JIT self-loop."
             (when (or (/= *rec-chain* 1) (= *rec-aot* 1) (= *jid-op* +jid-none+)
                       (= *rec-idiom-ram-limit* 0) (= *jid-flags-written* 1))
               (return-from rec-jit-emit-idiom-fastpath nil))
             (unless (or (= *jid-op* +jid-copy+) (= *jid-op* +jid-fill+))
               (return-from rec-jit-emit-idiom-fastpath nil))
             (let* ((tier (jid-host-tier))
                    (vec-w (jid-alias-width tier))
                    (ram-lim *rec-idiom-ram-limit*)
                    (insns *jid-insns*)
                    (fb1 0) (fb2 0) (fb3 0) (fb4 0) (fb5 0) (fb6 0))
               (declare (type u8 tier) (type u32 vec-w insns fb1 fb2 fb3 fb4 fb5 fb6)
                        (type u64 ram-lim))
               ;; 1. Exact budget iterations: r-budget = floor(chain->left / insns) >= 16
               (jid-host-budget-iters insns)
               (setq fb1 (jid-host-branch-lt-imm ,r-budget 16))
               ;; 2. k = min(guest_cnt, r-budget) >= 16
               (rec-load-gpr ,r-cnt *jid-cnt*)
               (let ((keep (jid-host-branch-le-reg ,r-cnt ,r-budget)))
                 (declare (type u32 keep))
                 (rec-mov ,r-cnt ,r-budget)
                 (rec-patch-rel32 keep))
               (setq fb2 (jid-host-branch-lt-imm ,r-cnt 16))
               ;; 3. Flat-RAM bounds & no-wraparound: k <= ram-lim, dst_eff <= ram-lim - k
               (rec-mov-imm ,r-lim ram-lim)
               (setq fb3 (jid-host-branch-gt-reg ,r-cnt ,r-lim))
               (jid-host-sub-reg ,r-lim ,r-cnt)
               (rec-load-gpr ,r-dst *jid-dst*)
               (when (= *jid-pre-dst* 1)
                 (jid-host-add-imm ,r-dst 1))
               (setq fb4 (jid-host-branch-gt-reg ,r-dst ,r-lim))
               ;; 4. Copy-only source bounds & forward-overlap alias guard: (u64)(dst - src) >= vec-w
               (when (= *jid-op* +jid-copy+)
                 (rec-load-gpr ,r-src *jid-src*)
                 (when (= *jid-pre-src* 1)
                   (jid-host-add-imm ,r-src 1))
                 (setq fb5 (jid-host-branch-gt-reg ,r-src ,r-lim))
                 (rec-mov ,r-val ,r-dst)
                 (jid-host-sub-reg ,r-val ,r-src)
                 (setq fb6 (jid-host-branch-lt-imm ,r-val vec-w)))
               ;; 5. Save k and run host vector bulk kernel
               (rec-mov ,r-save ,r-cnt)
               (jid-host-add-reg ,r-dst (rec-reg :membase))
               (if (= *jid-op* +jid-copy+)
                   (progn
                     (jid-host-add-reg ,r-src (rec-reg :membase))
                     (jid-emit-copy-bulk tier)
                     (when (= *jid-has-tmp* 1)
                       (jid-host-load-u8-disp ,r-val ,r-src -1)
                       (rec-store-gpr *jid-tmp* ,r-val))
                     (rec-load-gpr ,r-val *jid-src*)
                     (jid-host-add-reg ,r-val ,r-save)
                     (rec-store-gpr *jid-src* ,r-val))
                   (progn
                     (rec-load-gpr ,r-val *jid-val*)
                     (jid-emit-fill-bulk tier)))
               ;; 6. Commit exact guest dst, cnt, and next PC/NPC
               (rec-load-gpr ,r-val *jid-dst*)
               (jid-host-add-reg ,r-val ,r-save)
               (rec-store-gpr *jid-dst* ,r-val)
               (rec-load-gpr ,r-rem *jid-cnt*)
               (jid-host-sub-reg ,r-rem ,r-save)
               (rec-store-gpr *jid-cnt* ,r-rem)
               (let ((j-notdone (jid-host-branch-nz ,r-rem))
                     (j-after 0))
                 (declare (type u32 j-notdone j-after))
                 (rec-store-pc (rec-pc-off) *jid-exit-pc*)
                 (rec-store-pc (rec-npc-off) *jid-exit-pc*)
                 (setq j-after (jid-host-jmp))
                 (rec-patch-rel32 j-notdone)
                 (rec-store-pc (rec-pc-off) *jid-loop-pc*)
                 (rec-store-pc (rec-npc-off) *jid-loop-pc*)
                 (rec-patch-rel32 j-after))
               ;; 7. Debit exact ran = k * insns from chain budget and jump to block exit
               (jid-host-finish-chain ,r-save insns)
               ;; 8. Fallback landing: reload hot aliases and fall through to unmodified scalar block
               (rec-patch-rel32 fb1)
               (rec-patch-rel32 fb2)
               (rec-patch-rel32 fb3)
               (rec-patch-rel32 fb4)
               (when (= *jid-op* +jid-copy+)
                 (rec-patch-rel32 fb5)
                 (rec-patch-rel32 fb6))
               (rec-load-hot)
               (setq *rec-idiom-blocks* (+ *rec-idiom-blocks* 1))
               t))))
      `(defun rec-jit-emit-idiom-fastpath () nil)))

(define-rec-jit-idiom)
