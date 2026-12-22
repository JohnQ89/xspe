;; The guarded call (src/rec/guest.lisp, "the guarded call") on PPU recompiled onto x86-64: the fold of
;; tests/rec/ppcdevirtfold.lisp in the translator's first pass, over the classes of tests/rec/devirtppc.lisp (Base;
;; Derived : Base; Leaf : Derived; Other; Mix : Base, Other) with ppc64-elf 4-byte pointers and 8-byte OPDs
;; {entry, TOC} laid out big-endian in guest memory. Three OPD virtual calls through CTR (lwz vptr; lwz slot;
;; lwz entry; lwz toc; mtctr; bctrl), one of each decision: a constructor's vptr (proven), a known object's vptr
;; seen when the block is translated (guarded on the vptr), an object not known whose slot is the same function in
;; every vtable that has it (guarded on the slot). Each runs with the vtable the fold proved and, the block kept,
;; with another vtable word where one may be given: its first block alone (which of its two exits it left by: the
;; direct one, through its own cell, or the plain one, through the block's), then the rest; whole again, through
;; the cells the first run filled; one instruction at a time; each against the PPU interpreter from the same state,
;; checking both return value (r3) and OPD TOC (r2). Then the direct exit's cell (guest.lisp, "the guarded call":
;; pc-unique): the target's code gone via LV2's os-code-gone and other code there, and link-cell wrap while a
;; direct exit lives.
(in-package :rec)

;; the HLE hooks, stubbed (src/sys/ps3/lv2 defines the real ones)
(defun lv2-syscall (cpu) (declare (type ppu cpu) (ignore cpu)) nil)
(defun hle-trap (cpu index) (declare (type ppu cpu) (ignore cpu index)) nil)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defconstant +vc-org+ #x100000
    "the image: code to #x101000, read-only data (type_infos, names, vtables) to #x102F00, OPDs at #x103000,
     writable data at #x103800..#x104000")
  (defparameter *vc-fns* '(:base-d0 :base-foo :base-bar :der-d0 :der-bar :leaf-d0 :leaf-bar :other-a :mix-d0
                           :mix-extra :mix-other-a))
  (defun vc-fn (f) (+ +vc-org+ (* 16 (1+ (position f *vc-fns*)))))
  (defun vc-opd (f) (+ #x103000 (* 8 (position f *vc-fns*))))

  (defun vc-image ()
    "the image's bytes (tests/rec/devirtppc.lisp's big-endian Itanium image with 4-byte pointers and 8-byte OPDs;
     each function a li r3 of its number + 1 and a blr; the three OPD virtual calls; the objects and a vtable in
     writable data) -> (values the bytes, the vtables' address points)"
    (let ((img (make-array 16384 :element-type '(unsigned-byte 8) :initial-element 0))
          (ro #x101000) (x1 #x103F00) (x2 #x103F40) (x3 #x103F80) (w 4)
          (names '(("4Base" . #x101800) ("7Derived" . #x101810) ("4Leaf" . #x101820) ("5Other" . #x101830)
                   ("3Mix" . #x101840)))
          (aps nil))
      (labels ((put (n a v)
                 (dotimes (k n)
                   (setf (aref img (+ (- a +vc-org+) (- n 1 k))) (ldb (byte 8 (* 8 k)) v))))
               (word (a v) (put w a v))
               (code (a words) (loop for x in words for k from 0 do (put 4 (+ a (* 4 k)) x)))
               (name (s) (cdr (assoc s names :test #'string=))))
        (dolist (n names) (loop for ch across (car n) for k from 0 do (put 1 (+ (cdr n) k) (char-code ch))))
        ;; OPDs at #x103000, 8 bytes apart: {entry, TOC = #x1F0000 + k}
        (loop for f in *vc-fns* for k from 1
              do (let ((d (vc-opd f)))
                   (word d (vc-fn f))
                   (word (+ d 4) (+ #x1F0000 k))))
        (let ((tb ro) (td (+ ro (* 2 w))) (tl (+ ro (* 5 w))) (to (+ ro (* 8 w))) (tm (+ ro (* 10 w)))
              (p (+ ro #x200)))
          ;; the type_infos: __class (x1), __si (x2), __vmi (x3) [ITANIUMCXX] 2.9.4
          (word tb x1) (word (+ tb w) (name "4Base"))
          (word td x2) (word (+ td w) (name "7Derived")) (word (+ td (* 2 w)) tb)
          (word tl x2) (word (+ tl w) (name "4Leaf")) (word (+ tl (* 2 w)) td)
          (word to x1) (word (+ to w) (name "5Other"))
          (word tm x3) (word (+ tm w) (name "3Mix"))
          (put 4 (+ tm (* 2 w)) 0) (put 4 (+ tm (* 2 w) 4) 2)
          (word (+ tm (* 2 w) 8) tb) (word (+ tm (* 3 w) 8) 2)
          (word (+ tm (* 4 w) 8) to) (word (+ tm (* 5 w) 8) (logior (ash w 8) 2))
          ;; the vtables, each [offset to top][type_info][slots], a 0 word after each group [ITANIUMCXX] 2.5.2
          (dolist (g (list (list tb 0 '(:base-d0 :base-foo :base-bar))
                           (list td 0 '(:der-d0 :base-foo :der-bar))
                           (list tl 0 '(:leaf-d0 :base-foo :leaf-bar))
                           (list to 0 '(:other-a))
                           (list tm 0 '(:mix-d0 :base-foo :base-bar :mix-extra))
                           (list tm (- w) '(:mix-other-a))
                           (list 0 0 '(:other-a :base-foo))))
            (word p (ldb (byte 32 0) (second g))) (word (+ p w) (first g))
            (push (+ p (* 2 w)) aps)
            (loop for f in (third g) for k from 0 do (word (+ p (* 2 w) (* k w)) (vc-opd f)))
            (setq p (+ p (* 2 w) (* w (length (third g))) w))))
        (setq aps (reverse aps))
        (loop for f in *vc-fns* for k from 1
              do (code (vc-fn f) (ppu-assemble (list (list 'li 3 k) '(blr)) (vc-fn f))))
        (let ((der (nth 1 aps)) (obj2 #x103810))
          ;; a constructor's store of Derived's vptr in the object at r3, then the OPD call through slot 1: proven
          (code #x100800 (ppu-assemble (list (list 'lis 9 (ldb (byte 16 16) der))
                                             (list 'ori 9 9 (ldb (byte 16 0) der))
                                             '(stw 9 0 3)
                                             '(lwz 9 0 3)
                                             '(lwz 9 4 9)
                                             '(lwz 0 0 9)
                                             '(lwz 2 4 9)
                                             '(mtctr 0)
                                             '(bctrl)
                                             0
                                             '(b 0))
                                       #x100800))
          ;; the object at a known address, its vptr seen when the block is translated, OPD call through slot 2
          (code #x100840 (ppu-assemble (list (list 'lis 4 (ldb (byte 16 16) obj2))
                                             (list 'ori 4 4 (ldb (byte 16 0) obj2))
                                             '(lwz 5 0 4)
                                             '(lwz 5 8 5)
                                             '(lwz 0 0 5)
                                             '(lwz 2 4 5)
                                             '(mtctr 0)
                                             '(bctrl)
                                             0
                                             '(b 0))
                                       #x100840))
          ;; an object not known (r3), OPD call through slot 1, which every vtable that has it gives as Base's foo
          (code #x100880 (ppu-assemble '((lwz 9 0 3)
                                         (lwz 9 4 9)
                                         (lwz 0 0 9)
                                         (lwz 2 4 9)
                                         (mtctr 0)
                                         (bctrl)
                                         0
                                         (b 0))
                                       #x100880))
          ;; writable data: the objects (the constructor's at #x103800, the known one, a Leaf, one whose vptr is a
          ;; vtable in writable data) and that vtable, whose slot 1 is Other's a
          (word obj2 (nth 2 aps))
          (word #x103820 (nth 2 aps))
          (word #x103830 #x103900)
          (word #x103900 (vc-opd :other-a)) (word #x103904 (vc-opd :other-a))))
      (values img aps))))

(defmacro define-vc-image ()
  (multiple-value-bind (img aps) (vc-image)
    `(progn
       (defconstant +vc-der-vt+ ,(nth 1 aps) "Derived's vtable")
       (defconstant +vc-leaf-vt+ ,(nth 2 aps) "Leaf's vtable")
       (defconstant +vc-leaf-bar+ ,(vc-fn :leaf-bar) "Leaf's bar, slot 2 of its vtable")
       (defconstant +vc-new-li+ ,(first (ppu-assemble '((li 3 77)) 0)) "other code for Leaf's bar")
       (declaim (type (simple-array u8 (16384)) *vc-image*))
       (defparameter *vc-image* (make-array 16384 :element-type '(unsigned-byte 8)
                                                  :initial-contents ',(coerce img 'list))))))

(define-vc-image)

(defconstant +vc-none+ #xFFFFFFFFFFFFFFFF "no stop address")

(declaim (type ppu *a* *b*))
(defvar *a* (make-ppu))
(defvar *b* (make-ppu))

(defun vc-load ()
  "the image in guest memory, read by the RTTI reader"
  (dotimes (i 16384) (mem-write 8 (+ +vc-org+ i) (aref *vc-image* i)))
  (core::dvt-reset)
  (core::dvt-ranges #x100000 #x104000 #x101000 #x102F00 #x100000 #x101000)
  (core::dvt-learn) (core::dvt-scan) (core::dvt-finish)
  nil)

(defun vc-init (cpu pc r3)
  "CPU at PC, R3 its first argument, every other register 0"
  (declare (type ppu cpu) (type u64 pc r3))
  (dotimes (i 32)
    (setf (aref (ppu-gpr cpu) i) 0
          (aref (ppu-fpr cpu) i) 0
          (aref (ppu-vr cpu) i) 0))
  (setf (aref (ppu-gpr cpu) 3) r3
        (ppu-cr cpu) 0 (ppu-xer cpu) 0 (ppu-ctr cpu) 0 (ppu-lr cpu) 0
        (ppu-pc cpu) pc (ppu-npc cpu) 0 (ppu-exc cpu) 0
        (ppu-reserve-addr cpu) 0 (ppu-reserve-valid cpu) 0 (ppu-reserve-data cpu) 0
        (ppu-fpscr cpu) 0 (ppu-vscr cpu) 0)
  nil)

(defun vc-same-p (na nb)
  "the interpreter's NA instructions and state, *a*'s, those of the recompiled run, NB and *b*'s"
  (declare (type u32 na nb))
  (let ((ok (and (= na nb) (= (ppu-cr *a*) (ppu-cr *b*)) (= (ppu-xer *a*) (ppu-xer *b*))
                 (= (ppu-ctr *a*) (ppu-ctr *b*)) (= (ppu-lr *a*) (ppu-lr *b*))
                 (= (ppu-pc *a*) (ppu-pc *b*)) (= (ppu-npc *a*) (ppu-npc *b*))
                 (= (ppu-exc *a*) (ppu-exc *b*)))))
    (dotimes (i 32)
      (unless (= (aref (ppu-gpr *a*) i) (aref (ppu-gpr *b*) i)) (setq ok nil)))
    ok))

(defun vc-rest (n budget)
  "*b*'s run on from N instructions run, BUDGET at a time, to its exception -> all it ran"
  (declare (type u32 n budget))
  (loop
    (when (or (/= (ppu-exc *b*) 0) (>= n 100)) (return n))
    (setq n (+ n (rec-run *b* +vc-none+ budget)))))

(defun vc-said (ok)
  (host-write-string (if ok " same" " DIFFER")))

(defun vc-phase (what pc r3 len)
  "the code at PC from R3, its first block LEN instructions (the file's header)"
  (declare (type u64 pc r3) (type u32 len))
  (let ((na 0) (linked (rec-linked)))
    (declare (type u32 na) (type u64 linked))
    (vc-init *a* pc r3)
    (setq na (ppu-run *a* +vc-none+ 100))
    (host-write-string what) (host-write-string ": ")
    (vc-init *b* pc r3)
    (let* ((n (rec-run *b* +vc-none+ len)) (cell (host-rec-pending-cell)) (plain (aref *rec-cell* (rec-slot pc))))
      (declare (type u32 n cell plain))
      (host-write-string (cond ((or (= cell plain) (= cell (+ plain 1))) "the plain exit")
                               ((= cell +code-full+) "no exit")
                               (t "the direct exit")))
      (host-write-string ", r3 ") (host-write-dec (aref (ppu-gpr *a*) 3))
      (host-write-string ", r2 ") (host-write-hex (aref (ppu-gpr *a*) 2) 8)
      (host-write-string "; first block then the rest")
      (vc-said (vc-same-p na (vc-rest n 100))))
    (setq linked (rec-linked))
    (vc-init *b* pc r3)
    (host-write-string ", whole") (vc-said (vc-same-p na (vc-rest 0 100)))
    (host-write-string (if (> (rec-linked) linked) " linked" " not linked"))
    (vc-init *b* pc r3)
    (host-write-string ", one at a time") (vc-said (vc-same-p na (vc-rest 0 1)))
    (host-newline)))

(define-entry main "main" ()
  (rec-reset)
  (vc-load)
  (vc-phase "a constructor's vptr, proven" #x100800 #x103800 9)
  (vc-phase "a known object's vptr seen, Leaf's" #x100840 0 8)
  (mem-write 32 #x103810 +vc-der-vt+)
  (vc-phase "the same object, its vptr Derived's" #x100840 0 8)
  (mem-write 32 #x103810 +vc-leaf-vt+)
  (vc-phase "the same object, Leaf's again" #x100840 0 8)
  (vc-phase "an object not known, a Leaf, slot 1" #x100880 #x103820 6)
  (vc-phase "an object not known, another vtable's slot 1" #x100880 #x103830 6)
  ;; the target's code gone (as LV2's OS-CODE-GONE says) and other code there: every block dropped
  (mem-write 32 +vc-leaf-bar+ +vc-new-li+)
  (sys.ps3.lv2::os-code-gone +vc-leaf-bar+ 8)
  (rec-drop-stale)
  (vc-phase "the target's code gone, other code there" #x100840 0 8)
  ;; the link cells' count at its end, a direct exit living (the one above): the next block's cells are given
  ;; out again, so it does not go in, every block is dropped, and it goes in again with cells from 0
  (setq *rec-cells* (- +code-links+ 1))
  (vc-phase "a constructor's vptr, the link cells taken again" #x100800 #x103800 9)
  (host-write-string "every block dropped for the link cells ") (host-write-udec *rec-resets-cells*)
  (host-write-string ", link cells given out since then ") (host-write-udec *rec-cells*) (host-newline)
  (host-write-string "guarded exits written ") (host-write-udec *rec-devirt-exits*)
  (host-write-string "; branches through a slot ") (host-write-udec (aref dvf-counts 0))
  (host-write-string ": none ") (host-write-udec (aref dvf-counts 1))
  (host-write-string ", direct ") (host-write-udec (aref dvf-counts 2))
  (host-write-string ", guarded on the vptr ") (host-write-udec (aref dvf-counts 3))
  (host-write-string ", guarded on the slot ") (host-write-udec (aref dvf-counts 4))
  (host-newline)
  0)

#-ctil (main)
