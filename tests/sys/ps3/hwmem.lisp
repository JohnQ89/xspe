;;;; hwmem.lisp - the PS3's lle PPU: its inline loads and stores (src/rec/ppc.lisp, REC-HW-MEM) as machine code.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Lowered to C the blocks are the host's own code. Each of the 45 integer loads and stores with an inline access runs
;;;; on random registers and displacements, in 64-bit and 32-bit mode with MSR[DR] set and in real mode, at addresses
;;;; that end a page or a line of code, on pages that are writable, not contiguous, read-only, not yet changed (C
;;;; clear), not mapped, and a block's own: through THREAD-RUN with the recompiler off, then on with an empty TLB, then on with
;;;; the entries that run left. The three must leave the same registers, interrupt state and memory. With no plans
;;;; (hwrecplans.lisp) every other instruction is interpreted.

(in-package :sys.ps3.hw)

;; the options main.lisp declares
(declaim (type u32 *opt-lv0* *opt-lv1* *opt-flash* *opt-ros* *opt-keys*))
(defparameter *opt-lv0* #xFFFFFFFF)
(defparameter *opt-lv1* #xFFFFFFFF)
(defparameter *opt-flash* #xFFFFFFFF)
(defparameter *opt-ros* #xFFFFFFFF)
(defparameter *opt-keys* #xFFFFFFFF)

(defconstant +at+ #x4000)
(defconstant +htab+ #x40000)
(defconstant +rounds+ 48)
(defconstant +values+ 42)

(eval-when (:compile-toplevel :load-toplevel :execute)
  ;; name, the word without its operands, form (0 D, 1 DS, 2 X)
  (defparameter *mem-forms*
    (append
     (loop for (n op) in '((lbz 34) (lbzu 35) (lhz 40) (lhzu 41) (lha 42) (lhau 43) (lwz 32) (lwzu 33)
                           (stb 38) (stbu 39) (sth 44) (sthu 45) (stw 36) (stwu 37))
           collect (list n (ash op 26) 0))
     (loop for (n op x) in '((ld 58 0) (ldu 58 1) (lwa 58 2) (std 62 0) (stdu 62 1))
           collect (list n (logior (ash op 26) x) 1))
     (loop for (n x) in '((lbzx 87) (lbzux 119) (lhzx 279) (lhzux 311) (lhax 343) (lhaux 375) (lwzx 23) (lwzux 55)
                          (lwax 341) (lwaux 373) (ldx 21) (ldux 53) (lhbrx 790) (lwbrx 534) (ldbrx 532)
                          (stbx 215) (stbux 247) (sthx 407) (sthux 439) (stwx 151) (stwux 183) (stdx 149) (stdux 181)
                          (sthbrx 918) (stwbrx 662) (stdbrx 660))
           collect (list n (logior (ash 31 26) (ash x 1)) 2)))))

(declaim (type u64 *seed* *msr*) (type (simple-array u64 (32)) *g*) (type (simple-array u64 (126)) *left*)
         (type u32 *word* *differ*))
(defparameter *seed* #x9E3779B97F4A7C15)
(defparameter *g* (make-array 32 :element-type 'u64 :initial-element 0))
(defparameter *left* (make-array 126 :element-type 'u64 :initial-element 0) "what each of the three ways left")
(defparameter *word* 0)
(defparameter *msr* 0)
(defparameter *differ* 0)

(defun rnd (n)
  (declare (type u32 n))
  (let ((s *seed*))
    (declare (type u64 s))
    (setq s (logxor s (wrap 64 (ash s 13))))
    (setq s (logxor s (ash s -7)))
    (setq s (logxor s (wrap 64 (ash s 17))))
    (setq *seed* s)
    (wrap 32 (mod (ash s -11) n))))

(defun rnd64 () (logior (ash (wrap 64 (rnd #xFFFFFFFF)) 32) (rnd #xFFFFFFFF)))

(defun put-pte (page pa flags)
  "EA page number PAGE of the VSID 1 at real page PA"
  (declare (type u32 page pa flags))
  (let ((g (+ +htab+ (* 128 (logand (logxor 1 page) #x7FF)))))
    (declare (type u32 g))
    (phys-write g 8 (logior (ash #x20 7) 1))
    (phys-write (+ g 8) 8 (logior pa flags)))
  nil)

(defun put-page (from to mul)
  (declare (type u32 from to) (type u64 mul))
  (loop for a of-type u32 from from below to by 8 do (phys-write a 8 (wrap 64 (* (+ a 1) mul))))
  nil)

(defun put-memory ()
  "the pages, the page table and the program as every run finds them"
  (put-page #x30000 #x33000 #xBF58476D1CE4E5B9)
  (put-page #x51000 #x52000 #x94D049BB133111EB)
  (put-page +at+ (+ +at+ #x1000) 0)
  (put-pte #x10 #x30000 #x182)
  (put-pte #x11 #x51000 #x182)
  (put-pte #x12 #x32000 #x183)                  ; read-only
  (put-pte #x14 #x4000 #x182)                   ; the program's own page
  (put-pte #x16 #x31000 #x102)                  ; C clear: its first store sets it
  (phys-write +at+ 4 *word*)
  (phys-write (+ +at+ 4) 4 #x48000000)
  nil)

(defun hash-of (from to)
  (declare (type u32 from to))
  (let ((h 0))
    (declare (type u64 h))
    (loop for a of-type u32 from from below to by 8
          do (setq h (wrap 64 (* (logxor h (phys-read a 8)) #x100000001B3))))
    h))

(defun keep (way j v)
  (declare (type u32 way j) (type u64 v))
  (setf (aref *left* (+ (* way +values+) j)) v)
  nil)

(defun run-way (way)
  "WAY 0 the interpreter, 1 blocks and an empty TLB, 2 blocks and the TLB as it is"
  (declare (type u32 way))
  (let ((c (aref *threads* 0)))
    (put-memory)
    (when (< way 2) (isa.ppc::ppc64-tlb-flush c))
    (setq rec::*rec-enabled* (if (= way 0) 0 1) *slice-i* 0)
    (dotimes (r 32) (setf (aref (ppu-gpr c) r) (aref *g* r)))
    (setf (ppu-pc c) +at+ (ppu-msr c) *msr* (ppu-exc c) 0 (ppu-cr c) 0
          (aref (ppu-spr c) 26) 0 (aref (ppu-spr c) 27) 0 (aref (ppu-spr c) 19) 0 (aref (ppu-spr c) 18) 0
          (ppu-dec-due c) #xFFFFFFFF (ppu-hdec-due c) #xFFFFFFFF)
    (thread-run 0 2)
    (dotimes (r 32) (keep way r (aref (ppu-gpr c) r)))
    (keep way 32 (ppu-pc c))
    (keep way 33 (ppu-msr c))
    (keep way 34 (aref (ppu-spr c) 26))
    (keep way 35 (aref (ppu-spr c) 27))
    (keep way 36 (aref (ppu-spr c) 19))
    (keep way 37 (aref (ppu-spr c) 18))
    (keep way 38 (ppu-exc c))
    (keep way 39 (hash-of #x30000 #x33000))
    (keep way 40 (hash-of #x51000 #x52000))
    (keep way 41 (hash-of +at+ (+ +at+ #x1000))))
  nil)

(defun pick-ea ()
  "an address in one of the pages, often at a page's or a line's end"
  (let ((page (case (rnd 7) (0 #x10) (1 #x11) (2 #x12) (3 #x13) (4 #x14) (5 #x16) (t #x10)))
        (off (case (rnd 4)
               (0 (+ #xFF8 (rnd 8)))
               (1 (+ (* 256 (rnd 16)) #xF8 (rnd 8)))
               (2 (* 8 (rnd 512)))
               (t (rnd #x1000)))))
    (declare (type u32 page off))
    (logior (ash page 12) off)))

(defun one-case (base form mode)
  "a word of BASE with random operands, the registers it adds made to reach PICK-EA's address. In 32-bit mode (MODE 1)
   the sum has high bits, which the access leaves out"
  (declare (type u32 base form mode))
  (let* ((rt (rnd 32)) (ra (if (= (rnd 8) 0) 0 (rnd 32))) (rb (rnd 32)) (ea (pick-ea))
         (d (if (= form 1) (logand (rnd #x10000) #xFFFC) (rnd #x10000)))
         (sum (if (= mode 1) (logior (ash (wrap 64 (rnd #xFFFFFFFF)) 32) ea) ea)))
    (declare (type u32 rt ra rb ea d) (type u64 sum))
    (dotimes (r 32) (setf (aref *g* r) (rnd64)))
    ;; r0 as the base is 0 in the forms with no update: the displacement alone, kept in the pages below 8000h
    (when (and (= ra 0) (/= form 2)) (setq d (logand d #x7FFC)))
    (cond ((/= form 2) (setf (aref *g* ra) (wrap 64 (- sum (sext 16 d)))))
          ((= ra rb) (setf (aref *g* ra) (ash sum -1)))
          (t (setf (aref *g* rb) (rnd #x8000))
             (setf (aref *g* ra) (wrap 64 (- sum (aref *g* rb))))))
    (setq *word* (logior base (ash rt 21) (ash ra 16) (if (= form 2) (ash rb 11) d))
          *msr* (case mode (0 #x9000000000000010) (1 #x1000000000000010) (t #x9000000000000000))))
  nil)

(defun case-differs ()
  "1 when a way of the blocks left anything else than the interpreter; the first few are told"
  (let ((bad 0))
    (declare (type u32 bad))
    (loop for way of-type u32 from 1 to 2
          do (dotimes (j +values+)
               (let ((want (aref *left* j)) (got (aref *left* (+ (* way +values+) j))))
                 (declare (type u64 want got))
                 (unless (= want got)
                   (when (and (= bad 0) (< *differ* 12))
                     (host-write-string "  word ") (host-write-hex *word* 8)
                     (host-write-string " msr ") (host-write-hex *msr* 16)
                     (host-write-string " way ") (host-write-udec way)
                     (host-write-string " value ") (host-write-udec j)
                     (host-write-string ": interpreter ") (host-write-hex want 16)
                     (host-write-string ", block ") (host-write-hex got 16) (host-newline))
                   (setq bad 1)))))
    (setq *differ* (+ *differ* bad))
    bad))

(defun form-cases (base form)
  "how many cases of a form left the same all three ways"
  (declare (type u32 base form))
  (let ((good 0))
    (declare (type u32 good))
    (dotimes (mode 3)
      (dotimes (i +rounds+)
        (one-case base form mode)
        (run-way 0)
        (run-way 1)
        (run-way 2)
        (when (= (case-differs) 0) (setq good (+ good 1)))))
    good))

(defmacro run-forms ()
  `(progn
     ,@(loop for (n w form) in *mem-forms*
             collect `(let ((good (form-cases ,w ,form)))
                        (declare (type u32 good))
                        (host-write-string ,(format nil "~(~A~): " n)) (host-write-udec good)
                        (host-write-string ,(format nil " of ~D as the interpreter" (* 3 +rounds+)))
                        (host-newline)))))

(define-entry main "main" ()
  (mem-reset)
  (cpu-reset)
  (let ((c (aref *threads* 0)) (native 0))
    (declare (type u64 native))
    (setf (aref (ppu-spr c) isa.ppc::+spr-sdr1+) +htab+
          (aref (ppu-slb-e c) 0) (ash 1 27)
          (aref (ppu-slb-v c) 0) (logior (ash 1 12) #x400))
    (loop for a of-type u32 from #x300 to #x700 by #x80 do (phys-write a 4 #x48000000))
    (setq native (rec::rec-ran-native))
    (run-forms)
    (host-write-string "instructions with an inline access ran: ")
    (if (> (- (rec::rec-ran-native) native) 6480) (host-write-string "yes") (host-write-string "no"))
    (host-newline))
  nil)
