;;;; euexec.lisp - gen 9's EU as a guest: a thread's registers, the Pre_Xe decoder, SIMD8 and SIMD16 lanes, flags, control flow, the data port.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; One hardware thread at a time, in the static subset (ctil lowers it): 128 GRFs of 32 bytes, the flag
;;;; registers f0 and f1 (two 16-bit subregisters each), an instruction pointer, and a channel's own
;;;; instruction pointer for each of 32 channels. The program is *EU-PROG*, instruction K in words 2K and
;;;; 2K + 1 (as euenc.lisp writes *EU-CODE*).
;;;;
;;;; Decoding. Every field is read where gen/eu.lisp puts it, by the paths euenc.lisp writes with (EU-FIELD:
;;;; a field, then sub-fields relative to it, as Mesa's gen_encoding_pre_xe.cpp names them, [MESAINTEL]
;;;; 26.3.1). Taken: Align1, direct addressing, the register regions <vs;w,hs> of the GRF, immediates of
;;;; the types ud d uw w v uv, the null register. Refused (*EU-WHY*, the thread stops): compact
;;;; instructions, Align16, indirect addressing, the types other than ud d uw w ub b (and a mov of f to f,
;;;; a copy), predicate controls other than none and normal, SIMD32, sends other than below.
;;;;
;;;; Semantics. What an ALU form computes on one lane is eusem.lisp's, the same bodies the isel pairs are
;;;; proved with: EU-SEM-LANE is generated from them (each form of no negated source and of type ud or d;
;;;; cmp, sel and math told apart by their condition modifier or function, the signed forms by the
;;;; source's type). Around a form, as Mesa's encoder describes the operands: a source is read in its type
;;;; and extended to 32 bits (signed for d w b v), then its abs and negate apply; the result is written in
;;;; the destination's type (its low bytes). The signedness of an operation is source 0's. A condition
;;;; modifier on a form other than cmp, sel and math sets the flag from the result against 0. cmp writes
;;;; the flag and all ones (or 0) to its destination. The lanes are all computed before any is written.
;;;; Model choices (*(unverified)* on the device): math INT DIV by 0 gives quotient FFFFFFFFh and the
;;;; dividend as the remainder; INT_MIN / -1 gives INT_MIN and 0; saturation on integers is refused. A form
;;;; wider than eusem.lisp's :max-exec for it (integer division beyond SIMD8) is refused.
;;;;
;;;; Channels. Channel C of an instruction of execution size N and quarter Q is lane I + 8Q (+ 4 for the
;;;; second nibble). It runs when the thread dispatched it, its own instruction pointer is this one, and
;;;; (predicated) its flag bit holds; NoMask runs every lane of N. Control flow is the per-channel
;;;; instruction pointer of the PRMs' model, with Mesa's JIP and UIP (gen_control_flow.cpp; byte offsets
;;;; from the instruction, 16 an instruction):
;;;;   if        the channels whose predicate fails wait at JIP (after the else, or the endif)
;;;;   else      the running channels wait at UIP (the endif)
;;;;   endif     the running channels go on
;;;;   while     the running channels whose predicate holds go to JIP (the loop's start), the others on
;;;;   break     ... wait past UIP (the while: after the loop); continue: at UIP (the while, which tests them)
;;;; After an instruction the thread goes on to the next when a channel waits there; otherwise a while goes
;;;; to JIP when a channel waits there, and any other branch jumps to its JIP (out of the scope that has no
;;;; channel left). A plain instruction with no channel goes on. At most *EU-STEP-LIMIT* steps a thread.
;;;;
;;;; Sends ([MESAINTEL] brw_eu.h, gen_enums.h): the message descriptor is an immediate (bits 0-7 the binding
;;;; table index, 8-13 the message control, 14-18 the type, 19 a header, 20-24 the reply's registers, 25-28
;;;; the message's). Taken:
;;;;   the thread spawner (SFID 7) with EOT    the thread ends
;;;;   data port 1 (SFID 12), untyped surface read (type 1) and write (9), SIMD8 or SIMD16 (control bits
;;;;   4-5: 2 or 1), the channels R G B A not masked (bits 0-3 set: masked), the binding table indices 253
;;;;   and 255 (stateless: A32 offsets from the general state's base); typed surface read (5) and write
;;;;   (13), SIMD8 of slot group 1 or 2, one channel, no header, to the binding table's surfaces
;;;;   (*EU-SURF-BASE* ...: linear 2D R32_UINT, set by the reference kernel's walk), bounds-checked;
;;;;   untyped atomic (2) of the operation add (control bits 0-3: 7, gen_enums.h's GEN_AOP_ADD), SIMD16
;;;;   (bit 4: 0) or SIMD8, the old values returned (bit 5), no header, to 253 or 255: the lanes in order
;;;;   data port 0 (SFID 10), the memory fence (type 7) with a header, commit (control bit 5: the reply
;;;;   register, written 0 *(unverified)*); the guest's memory is in order, so it orders nothing more
;;;; Each lane's dword goes to the data port's memory: map *EU-DP-MAP* (host-dev-map: the reference kernel's
;;;; buffer, or a device's), the general state's base at its byte *EU-DP-BASE*, *EU-DP-SIZE* bytes from it.
;;;; An access past them is counted (*EU-FAULTS*) and not made.
;;;;
;;;;   (eu-thread-start dispatch)  the GRFs and flags cleared, every channel of DISPATCH (a mask) at 0
;;;;   (eu-grf-set off size v) (eu-grf-get off size)   the payload in, results out
;;;;   (eu-run)                    steps until EOT, a refusal or the limit -> *EU-STATE*: 1 ended, 2 refused
;;;;                               (*EU-WHY*, at *EU-IP*), 3 the limit

(in-package :isa.i915)

(defconstant +eu-why-op+ 1 "an opcode the executor does not take")
(defconstant +eu-why-type+ 2 "a type, or a saturation")
(defconstant +eu-why-operand+ 3 "an operand: Align16, indirect, a register file, past the GRFs")
(defconstant +eu-why-send+ 4 "a send: its function, message or binding table index")
(defconstant +eu-why-compact+ 5 "a compact instruction")
(defconstant +eu-why-pred+ 6 "a predicate control, or SIMD32")
(defconstant +eu-why-end+ 7 "past the program's end")
(defconstant +eu-why-width+ 8 "a form wider than the hardware takes it (eusem.lisp's :max-exec)")

(declaim (type (simple-array u8 (4096)) *eu-grf*)
         (type (simple-array u32 (2)) *eu-flag*)
         (type (simple-array u32 (32)) *eu-cip* *eu-res*)
         (type (simple-array u64 (16384)) *eu-prog*)
         (type u32 *eu-ip* *eu-nprog* *eu-dispatch* *eu-state* *eu-why* *eu-faults* *eu-step-limit*)
         (type u64 *eu-steps*))
(defvar *eu-grf* (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0) "r0 .. r127")
(defvar *eu-flag* (make-array 2 :element-type '(unsigned-byte 32) :initial-element 0)
  "f0 and f1: subregister 0 the low 16 bits, 1 the high")
(defvar *eu-cip* (make-array 32 :element-type '(unsigned-byte 32) :initial-element 0)
  "each channel's instruction pointer (an instruction's index); FFFFFFFFh not dispatched")
(defvar *eu-res* (make-array 32 :element-type '(unsigned-byte 32) :initial-element 0) "an instruction's lanes")
(defvar *eu-prog* (make-array 16384 :element-type '(unsigned-byte 64) :initial-element 0) "the program")
(defparameter *eu-nprog* 0 "its instructions")
(defparameter *eu-ip* 0)
(defparameter *eu-dispatch* 0 "the channels dispatched")
(defparameter *eu-state* 0 "0 running, 1 ended (EOT), 2 refused, 3 the step limit")
(defparameter *eu-why* 0)
(defparameter *eu-faults* 0 "data port accesses outside their memory, since the last EU-THREAD-START")
(defparameter *eu-steps* 0)
(defparameter *eu-cr0* 0 "cr0.0, the control register: the thread's dispatch clears it (IEEE mode, RTNE, denormals flushed)")
(defparameter *eu-step-limit* 1000000)
;; the data port's memories: the binding table's surfaces (0 on), and +EU-STATELESS+ the general state. Each is
;; *EU-MEM-SIZE* bytes from byte *EU-MEM-BASE* of the map *EU-MEM-MAP*. A surface is a raw buffer (untyped messages:
;; *EU-SURF-PITCH* 0) or a linear 2D R32_UINT one (typed messages); the reference kernel's walk sets them from
;; STATE_BASE_ADDRESS, the interface descriptor's binding table and the RENDER_SURFACE_STATEs
(defconstant +eu-stateless+ 16 "binding table index 253 or 255's memory")
(declaim (type (simple-array u32 (16)) *eu-surf-w* *eu-surf-h* *eu-surf-pitch*)
         (type (simple-array u32 (17)) *eu-mem-map*) (type (simple-array u64 (17)) *eu-mem-base* *eu-mem-size*)
         (type u32 *eu-nsurf*))
(defvar *eu-mem-map* (make-array 17 :element-type 'u32 :initial-element 0))
(defvar *eu-mem-base* (make-array 17 :element-type 'u64 :initial-element 0))
(defvar *eu-mem-size* (make-array 17 :element-type 'u64 :initial-element 0))
(defvar *eu-surf-w* (make-array 16 :element-type 'u32 :initial-element 0))
(defvar *eu-surf-h* (make-array 16 :element-type 'u32 :initial-element 0))
(defvar *eu-surf-pitch* (make-array 16 :element-type 'u32 :initial-element 0))
(defparameter *eu-nsurf* 0 "the binding table's entries")

(defmacro eu-f (path)
  "field PATH (EU-FIELD) of the instruction's halves, the locals W0 (bits 0-63) and W1 (64-127)"
  (destructuring-bind (hi lo) (eu-field path)
    (unless (= (floor hi 64) (floor lo 64)) (error "the EU field ~S crosses bit 64" path))
    `(ldb (byte ,(1+ (- hi lo)) ,(mod lo 64)) ,(if (< hi 64) 'w0 'w1))))

(defun eu-refuse (why)
  (declare (type u32 why))
  (when (= *eu-state* 0) (setq *eu-state* 2 *eu-why* why))
  0)

;;; ---- registers

(defun eu-grf-get (off size)
  "SIZE bytes (1 2 4) of the GRFs at byte OFF, little-endian"
  (declare (type u32 off size))
  (if (> (+ off size) 4096)
      (eu-refuse +eu-why-operand+)
      (let ((v 0))
        (declare (type u32 v))
        (dotimes (k size v) (setq v (logior v (ash (aref *eu-grf* (+ off k)) (* 8 k))))))))

(defun eu-grf-set (off size v)
  (declare (type u32 off size v))
  (if (> (+ off size) 4096)
      (eu-refuse +eu-why-operand+)
      (dotimes (k size) (setf (aref *eu-grf* (+ off k)) (bit-field v (* 8 k) 8))))
  nil)

(defun eu-flag-bit (flag ch)
  "channel CH's bit of flag subregister FLAG (0 f0.0, 1 f0.1, 2 f1.0, 3 f1.1)"
  (declare (type u32 flag ch))
  (bit-field (aref *eu-flag* (ash flag -1)) (+ (* 16 (logand flag 1)) ch) 1))

(defun eu-flag-set (flag ch b)
  (declare (type u32 flag ch b))
  (let ((at (+ (* 16 (logand flag 1)) ch)) (r (ash flag -1)))
    (declare (type u32 at r))
    (setf (aref *eu-flag* r) (logior (logand (aref *eu-flag* r) (wrap 32 (lognot (ash 1 at)))) (ash (logand b 1) at))))
  nil)

;;; ---- types and operands

(defun eu-type-size (ty)
  "the bytes of register type TY (euenc.lisp's numbers: ud 0, d 1, uw 2, w 3, ub 4, b 5, f 7)"
  (declare (type u32 ty))
  (cond ((<= ty 1) 4) ((<= ty 3) 2) ((<= ty 5) 1) ((= ty 7) 4) ((= ty 10) 2) (t 8)))

(defun eu-type-class (ty)
  "a register type's class for the forms: 0 unsigned, 1 signed integers, 2 F, 3 HF"
  (declare (type u32 ty))
  (cond ((= ty 7) 2) ((= ty 10) 3) ((= (eu-type-signed ty) 1) 1) (t 0)))

(defun eu-type-signed (ty) (declare (type u32 ty)) (if (or (= ty 1) (= ty 3) (= ty 5)) 1 0))
(defun eu-imm-signed (ty) "an immediate's type: d w v" (declare (type u32 ty)) (if (or (= ty 1) (= ty 3) (= ty 6)) 1 0))

(defun eu-extend (v size signed)
  "V of SIZE bytes as 32 bits"
  (declare (type u32 v size signed))
  (cond ((= size 4) v)
        ((= signed 1) (wrap 32 (sext (* 8 size) (bit-field v 0 (* 8 size)))))
        (t (bit-field v 0 (* 8 size)))))

(defun eu-stride-of (code)
  "a vertical or horizontal stride's code as elements: 0 0, n 2^(n-1)"
  (declare (type u32 code))
  (if (= code 0) 0 (ash 1 (- code 1))))

(defun eu-imm-lane (ty imm i)
  "lane I of an immediate of type TY (an immediate's number) and bits IMM, as 32 bits"
  (declare (type u32 ty imm i))
  (cond ((<= ty 1) imm)
        ((= ty 2) (bit-field imm 0 16))
        ((= ty 3) (wrap 32 (sext 16 (bit-field imm 0 16))))
        ((= ty 6) (wrap 32 (sext 4 (bit-field imm (* 4 (logand i 7)) 4))))
        ((= ty 4) (bit-field imm (* 4 (logand i 7)) 4))
        ((= ty 7) imm)
        (t (eu-refuse +eu-why-type+))))

(defun eu-reg-lane (nr sub ty vsc wc hsc i)
  "lane I of the GRF region rNR.SUB<vs;w,hs> (their codes) of type TY, as 32 bits"
  (declare (type u32 nr sub ty vsc wc hsc i))
  (if (or (= vsc 15) (> wc 4))
      (eu-refuse +eu-why-operand+)
      (let* ((w (ash 1 wc)) (size (eu-type-size ty))
             (el (+ (* (floor i w) (eu-stride-of vsc)) (* (mod i w) (eu-stride-of hsc)))))
        (declare (type u32 w size el))
        (eu-extend (eu-grf-get (+ (* 32 nr) sub (* el size)) size) size (eu-type-signed ty)))))

(defmacro eu-src-lane (file-path type-path operand-path i)
  "lane I of a source: its file, its type and its operand's sub-fields at those paths; abs and negate applied"
  `(let ((file (eu-f ,file-path)) (ty (eu-f ,type-path)))
     (declare (type u32 file ty))
     (cond ((= file +eu-imm+) (eu-imm-lane ty (eu-f ("SOURCES" "IMM_32")) ,i))
           ((= file +eu-grf+)
            (if (= (eu-f (,@operand-path "SRC_ADDRESS_MODE")) 1)
                (eu-refuse +eu-why-operand+)
                (let ((v (eu-reg-lane (eu-f (,@operand-path "SRC_NR")) (eu-f (,@operand-path "SRC_A1_SUBNR")) ty
                                      (eu-f (,@operand-path "SRC_VSTRIDE")) (eu-f (,@operand-path "SRC_A1_WIDTH"))
                                      (eu-f (,@operand-path "SRC_A1_HSTRIDE")) ,i)))
                  (declare (type u32 v))
                  (if (or (= ty 7) (= ty 10))
                      (eu-float-modifiers ty v (eu-f (,@operand-path "SRC_ABS")) (eu-f (,@operand-path "SRC_NEGATE")))
                      (progn
                        (when (and (= (eu-f (,@operand-path "SRC_ABS")) 1) (= (eu-type-signed ty) 1) (>= v #x80000000))
                          (setq v (wrap 32 (- v))))
                        (if (= (eu-f (,@operand-path "SRC_NEGATE")) 1) (wrap 32 (- v)) v))))))
           ;; the null register reads 0, cr0 the control register; any other ARF is refused
           ((and (= file +eu-arf+) (= (eu-f (,@operand-path "SRC_NR")) 0)) 0)
           ((and (= file +eu-arf+) (= (eu-f (,@operand-path "SRC_NR")) +eu-cr0+)) *eu-cr0*)
           (t (eu-refuse +eu-why-operand+)))))

(defun eu-float-modifiers (ty v abs neg)
  "the F (TY 7) or HF (10) source V with ABS and NEG: the sign bit cleared, then flipped; not on a NaN
   ([KBLPRM7] \"Source modifiers are not applied to NAN\")"
  (declare (type u32 ty v abs neg))
  (let ((sign (if (= ty 7) #x80000000 #x8000)))
    (declare (type u32 sign))
    (if (if (= ty 7) (fnan-p :f32 v) (fnan-p :f16 v))
        v
        (let ((x (if (= abs 1) (logand v (wrap 32 (lognot sign))) v)))
          (declare (type u32 x))
          (if (= neg 1) (logxor x sign) x)))))

(defun eu-src0 (w0 w1 i)
  (declare (type u64 w0 w1) (type u32 i))
  (eu-src-lane ("OPERAND_CONTROLS" "SRC0_FILE") ("OPERAND_CONTROLS" "SRC0_TYPE") ("SOURCES" "SRC0_OPERAND") i))

(defun eu-src1 (w0 w1 i)
  (declare (type u64 w0 w1) (type u32 i))
  (eu-src-lane ("SOURCES" "SRC1_FILE") ("SOURCES" "SRC1_TYPE") ("SOURCES" "SRC1_OPERAND") i))

(defun eu-src0-signed (w0 w1)
  (declare (type u64 w0 w1))
  (let ((ty (eu-f ("OPERAND_CONTROLS" "SRC0_TYPE"))))
    (declare (type u32 ty))
    (if (= (eu-f ("OPERAND_CONTROLS" "SRC0_FILE")) +eu-imm+) (eu-imm-signed ty) (eu-type-signed ty))))

;;; ---- the forms of eusem.lisp, one lane

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun eu-sem-choices ()
    "((op-number cmod-or-nil signed-or-nil params body) ...): eusem.lisp's forms the executor takes"
    (let ((forms (remove-if (lambda (s) (let ((e (getf (rest s) :emit)))
                                          (or (null e)
                                              (null (assoc (i915-encoding) (getf (rest (i915-op-spec (first e))) :hw)
                                                           :test #'string=))
                                              (/= (third e) 0)
                                              (> (length (getf (rest s) :params)) 3)
                                              (not (member (fourth e) '("ud" "d" "f" "hf") :test #'string=)))))
                            (i915-sem-list))))
      (mapcar (lambda (s)
                (let* ((e (getf (rest s) :emit)) (op (first e))
                       (by-cmod (member op '("cmp" "cmpn" "sel" "csel" "math") :test #'string=))
                       (twins (remove-if-not (lambda (o) (let ((f (getf (rest o) :emit)))
                                                           (and (string= (first f) op)
                                                                (or (not by-cmod) (= (second f) (second e))))))
                                             forms)))
                  (list (i915-op-hw op) (and by-cmod (second e))
                        ;; the sources' class: F 2, HF 3; an integer form's signedness when it has a twin
                        ;; of the other, else any integer (:int)
                        (cond ((string= (fourth e) "f") 2) ((string= (fourth e) "hf") 3)
                              ((> (length (remove-if (lambda (o) (member (fourth (getf (rest o) :emit)) '("f" "hf")
                                                                         :test #'string=))
                                                     twins))
                                  1)
                               (if (string= (fourth e) "d") 1 0))
                              (t :int))
                        ;; the destination's class: a conversion's (mov), or the sources'
                        (let ((d (fifth e)))
                          (cond ((null d) nil) ((string= d "f") 2) ((string= d "hf") 3) ((string= d "d") 1) (t 0)))
                        (getf (rest s) :params) (getf (rest s) :body))))
              forms))))

(defmacro eu-sem-lane (op cmod sgn dcls a b c)
  "the lane of the eusem form for opcode OP, condition modifier (or function) CMOD, the sources' class
   SGN (EU-TYPE-CLASS) and the destination's DCLS (a mov's conversion) on the lanes A B C (a predicate's
   bit for sel) -> 2^32 + the result, or 0 when no form is that instruction"
  `(cond ,@(mapcar (lambda (ch)
                     (destructuring-bind (hw cm sg dc params body) ch
                       `((and (= ,op ,hw) ,@(and cm `((= ,cmod ,cm)))
                              ,(if (eq sg :int) `(< ,sgn 2) `(= ,sgn ,sg))
                              ,@(and dc `((= ,dcls ,dc))))
                         (let (,@(mapcar #'list params (subseq (list a b c) 0 (length params))))
                           (declare (type u32 ,@params))
                           (logior #x100000000 (wrap 32 ,body))))))
                   (eu-sem-choices))
         (t 0)))

(defmacro eu-two-sources-p (op)
  "1 when opcode OP reads source 1 (gen/eu.lisp's :srcs 2): the other's bits there are source 0's immediate"
  `(if (or ,@(mapcar (lambda (o) `(= ,op ,(second (assoc (i915-encoding) (getf (rest o) :hw) :test #'string=))))
                     (remove-if-not (lambda (o) (and (eql (getf (rest o) :srcs) 2)
                                                     (assoc (i915-encoding) (getf (rest o) :hw) :test #'string=)))
                                    *i915-ops*)))
       1 0))

(defmacro eu-sem-max-exec (op cmod)
  "the widest execution size eusem.lisp gives the form of opcode OP and condition modifier (or function) CMOD"
  `(cond ,@(loop for s in (i915-sem-list)
                 for e = (getf (rest s) :emit)
                 when (and e
                           (assoc (i915-encoding) (getf (rest (i915-op-spec (first e))) :hw) :test #'string=)
                           (< (getf (rest s) :max-exec) 32))
                   collect `((and (= ,op ,(i915-op-hw (first e))) (= ,cmod ,(second e))) ,(getf (rest s) :max-exec)))
         (t 32)))

(defun eu-cond (cmod x signed)
  "condition modifier CMOD of the 32-bit X against 0 (z 1, nz 2, g 3, ge 4, l 5, le 6) -> 1 or 0"
  (declare (type u32 cmod x signed))
  (let ((neg (if (and (= signed 1) (>= x #x80000000)) 1 0)))
    (declare (type u32 neg))
    (cond ((= cmod 1) (b2i (= x 0)))
          ((= cmod 2) (b2i (/= x 0)))
          ((= cmod 3) (b2i (and (= neg 0) (/= x 0))))
          ((= cmod 4) (b2i (= neg 0)))
          ((= cmod 5) (b2i (= neg 1)))
          ((= cmod 6) (b2i (or (= neg 1) (= x 0))))
          (t 0))))

(defun eu-lane (op cmod sgn dcls a b c)
  "one lane of the ALU instruction OP, its sources of class SGN and its destination of DCLS
   (EU-TYPE-CLASS) -> its result (eusem.lisp's form, a mov's copy, a predicated sel's choice, or the
   model's choice for a division that eusem leaves undefined)"
  (declare (type u32 op cmod sgn dcls a b c))
  (cond ((and (= op (eu-op "mov")) (or (= sgn dcls) (and (< sgn 2) (< dcls 2)))) a)
        ((and (= op (eu-op "sel")) (= cmod 0)) (if (= c 1) a b))
        ((and (= op (eu-op "math")) (or (= cmod 12) (= cmod 13))
              (or (= b 0) (and (= sgn 1) (= a #x80000000) (= b #xFFFFFFFF))))
         (cond ((= b 0) (if (= cmod 12) #xFFFFFFFF a))
               (t (if (= cmod 12) #x80000000 0))))
        (t (let ((r (eu-sem-lane op cmod sgn dcls a b c)))
             (declare (type u64 r))
             (if (= (ash r -32) 1) (wrap 32 r) (eu-refuse +eu-why-op+))))))

;;; ---- channels

(defun eu-group (w0 w1)
  "the instruction's first channel: 8 x the quarter, + 4 for the second nibble"
  (declare (type u64 w0 w1))
  (+ (* 8 (eu-f ("CONTROLS" "CONTROLS_A" "QTR_CONTROL"))) (* 4 (eu-f ("CONTROLS" "CONTROLS_A" "NIB_CONTROL")))))

(defun eu-flag-of (w0 w1)
  "the instruction's flag subregister (0 f0.0 .. 3 f1.1)"
  (declare (type u64 w0 w1))
  (+ (* 2 (eu-f ("OPERAND_CONTROLS" "FLAG_NR"))) (eu-f ("OPERAND_CONTROLS" "FLAG_SUBNR"))))

(defun eu-pred (w0 w1 ch)
  "channel CH's predicate: 1 with none"
  (declare (type u64 w0 w1) (type u32 ch))
  (let ((pc (eu-f ("CONTROLS" "CONTROLS_A" "PRED_CONTROL"))))
    (declare (type u32 pc))
    (cond ((= pc 0) 1)
          ((= pc 1) (logxor (eu-flag-bit (eu-flag-of w0 w1) ch) (eu-f ("CONTROLS" "CONTROLS_A" "PRED_INV"))))
          (t (eu-refuse +eu-why-pred+)))))

(defun eu-running (w0 w1 n)
  "the lanes (a mask of N) that run: dispatched and at this instruction, or every one under NoMask"
  (declare (type u64 w0 w1) (type u32 n))
  (let ((g (eu-group w0 w1)) (m 0))
    (declare (type u32 g m))
    (dotimes (i n m)
      (when (or (= (eu-f ("OPERAND_CONTROLS" "NO_MASK")) 1)
                (and (= (bit-field *eu-dispatch* (+ g i) 1) 1) (= (aref *eu-cip* (+ g i)) *eu-ip*)))
        (setq m (logior m (ash 1 i)))))))

(defun eu-waiting-at (ip)
  "1 when a dispatched channel's instruction pointer is IP"
  (declare (type u32 ip))
  (let ((r 0))
    (declare (type u32 r))
    (dotimes (c 32 r)
      (when (and (= (bit-field *eu-dispatch* c 1) 1) (= (aref *eu-cip* c) ip)) (setq r 1)))))

;;; ---- the data port

(defun eu-dp-mem (bti)
  "the memory an untyped message of binding table index BTI reaches: a raw buffer's, +EU-STATELESS+, or FFFFFFFFh"
  (declare (type u32 bti))
  (cond ((or (= bti 253) (= bti 255)) +eu-stateless+)
        ((and (< bti *eu-nsurf*) (= (aref *eu-surf-pitch* (logand bti 15)) 0)) bti)
        (t #xFFFFFFFF)))

(defun eu-dp-read (mem a)
  "the dword at byte A of memory MEM; past its end 0 ([KBLPRM7] page 173)"
  (declare (type u32 mem a))
  (if (> (+ a 4) (aref *eu-mem-size* mem))
      (progn (setq *eu-faults* (+ *eu-faults* 1)) 0)
      (host-dev-map-read32 (aref *eu-mem-map* mem) (wrap 32 (+ (aref *eu-mem-base* mem) a)))))

(defun eu-dp-write (mem a v)
  "V to byte A of memory MEM; past its end dropped"
  (declare (type u32 mem a v))
  (if (> (+ a 4) (aref *eu-mem-size* mem))
      (setq *eu-faults* (+ *eu-faults* 1))
      (host-dev-map-write32 (aref *eu-mem-map* mem) (wrap 32 (+ (aref *eu-mem-base* mem) a)) v))
  nil)

(defun eu-send-dc1 (w0 w1 on desc)
  "an untyped surface read or write of data port 1 for the lanes ON"
  (declare (type u64 w0 w1) (type u32 on desc))
  (let* ((type (bit-field desc 14 5)) (ctl (bit-field desc 8 6)) (bti (bit-field desc 0 8))
         (simd (bit-field ctl 4 2)) (n (if (= simd 1) 16 8)) (regs (if (= simd 1) 2 1))
         (header (bit-field desc 19 1)) (mlen (bit-field desc 25 4)) (rlen (bit-field desc 20 5))
         (src (* 32 (+ (eu-f ("SOURCES" "SRC0_OPERAND" "SRC_NR")) header)))
         (dst (* 32 (eu-f ("OPERAND_CONTROLS" "DST_OPERAND" "DST_NR")))) (comps 0) (mem (eu-dp-mem bti)))
    (declare (type u32 type ctl bti simd n regs header mlen rlen src dst comps mem))
    (dotimes (k 4) (when (= (bit-field ctl k 1) 0) (setq comps (+ comps 1))))
    (cond ((= type 2)
           ;; untyped atomic (GEN_AOP_AND 1, GEN_AOP_OR 2, GEN_AOP_ADD 7): SIMD16 (control bit 4 0) or SIMD8,
           ;; the address then the operand, a lane's old value back when bit 5 is set
           (let* ((aop (bit-field ctl 0 4)) (r8 (bit-field ctl 4 1)) (an (if (= r8 1) 8 16))
                  (ar (if (= r8 1) 1 2)) (ret (bit-field ctl 5 1)))
             (declare (type u32 aop r8 an ar ret))
             (if (or (and (/= aop 1) (/= aop 2) (/= aop 7)) (= header 1) (= mem #xFFFFFFFF)
                     (/= mlen (* 2 ar)) (/= rlen (* ret ar)))
                 (eu-refuse +eu-why-send+)
                 (dotimes (i an)
                   (when (= (bit-field on i 1) 1)
                     (let* ((a (eu-grf-get (+ src (* 4 i)) 4))
                            (old (eu-dp-read mem a))
                            (arg (eu-grf-get (+ src (* 32 ar) (* 4 i)) 4))
                            (nv (cond ((= aop 1) (logand old arg))
                                      ((= aop 2) (logior old arg))
                                      (t (wrap 32 (+ old arg))))))
                       (declare (type u32 a old arg nv))
                       (eu-dp-write mem a nv)
                       (when (= ret 1) (eu-grf-set (+ dst (* 4 i)) 4 old))))))))
          ((or (= type 5) (= type 13))
           ;; typed: SIMD8 of slot group 1 or 2 (control bits 4-5), u and v then the data, a register each;
           ;; outside the surface a read gives 0 and a write is dropped
           (if (or (= simd 0) (= simd 3) (>= bti *eu-nsurf*) (/= mem #xFFFFFFFF) (/= comps 1) (= header 1)
                   (/= mlen (if (= type 13) 3 2)) (/= rlen (if (= type 13) 0 1)))
               (eu-refuse +eu-why-send+)
               (dotimes (i 8)
                 (when (= (bit-field on i 1) 1)
                   (let ((u (eu-grf-get (+ src (* 4 i)) 4)) (v (eu-grf-get (+ src 32 (* 4 i)) 4)))
                     (declare (type u32 u v))
                     (if (and (< u (aref *eu-surf-w* bti)) (< v (aref *eu-surf-h* bti)))
                         (let ((a (+ (* v (aref *eu-surf-pitch* bti)) (* 4 u))))
                           (declare (type u32 a))
                           (if (= type 13)
                               (eu-dp-write bti a (eu-grf-get (+ src 64 (* 4 i)) 4))
                               (eu-grf-set (+ dst (* 4 i)) 4 (eu-dp-read bti a))))
                         (when (= type 5) (eu-grf-set (+ dst (* 4 i)) 4 0))))))))
          ((or (= simd 0) (= simd 3) (= mem #xFFFFFFFF)) (eu-refuse +eu-why-send+))
          ((= type 9)
           (if (/= mlen (+ header (* regs (+ 1 comps))))
               (eu-refuse +eu-why-send+)
               (dotimes (i n)
                 (when (= (bit-field on i 1) 1)
                   (let ((a (eu-grf-get (+ src (* 4 i)) 4)) (j 0))
                     (declare (type u32 a j))
                     (dotimes (k 4)
                       (when (= (bit-field ctl k 1) 0)
                         (setq j (+ j 1))
                         (eu-dp-write mem (wrap 32 (+ a (* 4 k))) (eu-grf-get (+ src (* 32 regs j) (* 4 i)) 4)))))))))
          ((= type 1)
           (if (or (/= mlen (+ header regs)) (/= rlen (* regs comps)))
               (eu-refuse +eu-why-send+)
               (dotimes (i n)
                 (when (= (bit-field on i 1) 1)
                   (let ((a (eu-grf-get (+ src (* 4 i)) 4)) (j 0))
                     (declare (type u32 a j))
                     (dotimes (k 4)
                       (when (= (bit-field ctl k 1) 0)
                         (eu-grf-set (+ dst (* 32 regs j) (* 4 i)) 4 (eu-dp-read mem (wrap 32 (+ a (* 4 k)))))
                         (setq j (+ j 1)))))))))
          (t (eu-refuse +eu-why-send+))))
  nil)

(defun eu-send-exec (w0 w1 on)
  "a send of the lanes ON"
  (declare (type u64 w0 w1) (type u32 on))
  (let ((sfid (eu-f ("SEND_SFID"))) (desc (eu-f ("SEND_MSG" "SEND_DESC_IMM"))))
    (declare (type u32 sfid desc))
    (cond ((or (= (eu-f ("SEND_DESC_IS_REG")) 1) (= (eu-f ("SEND_EX_DESC_IS_REG")) 1)) (eu-refuse +eu-why-send+))
          ((= sfid +eu-sfid-ts+)
           (if (= (eu-f ("SEND_MSG" "SEND_EOT")) 1) (setq *eu-state* 1) (eu-refuse +eu-why-send+)))
          ((= sfid +eu-sfid-dc1+)
           (eu-send-dc1 w0 w1 on desc)
           (when (= (eu-f ("SEND_MSG" "SEND_EOT")) 1) (setq *eu-state* 1)))
          ((= sfid +eu-sfid-dc0+)
           ;; the memory fence: a header (r0), its reply (commit) a register
           (let ((rlen (bit-field desc 20 5)))
             (declare (type u32 rlen))
             (if (or (/= (bit-field desc 14 5) 7) (/= (bit-field desc 19 1) 1) (/= (bit-field desc 25 4) 1)
                     (/= rlen (bit-field desc 13 1)) (= (eu-f ("SEND_MSG" "SEND_EOT")) 1))
                 (eu-refuse +eu-why-send+)
                 (when (= rlen 1)
                   (dotimes (k 8) (eu-grf-set (+ (* 32 (eu-f ("OPERAND_CONTROLS" "DST_OPERAND" "DST_NR"))) (* 4 k)) 4 0))))))
          (t (eu-refuse +eu-why-send+))))
  nil)

;;; ---- an ALU instruction

(defun eu-alu-exec (w0 w1 op n on)
  "an ALU instruction of N lanes, ON those that run"
  (declare (type u64 w0 w1) (type u32 op n on))
  (let* ((g (eu-group w0 w1)) (cmod (eu-f ("CONTROLS" "COND_MODIFIER"))) (sgn (eu-src0-signed w0 w1))
         (dty (eu-f ("OPERAND_CONTROLS" "DST_TYPE"))) (dsize (eu-type-size dty))
         (s0ty (eu-f ("OPERAND_CONTROLS" "SRC0_TYPE"))) (flag (eu-flag-of w0 w1))
         (pc (eu-f ("CONTROLS" "CONTROLS_A" "PRED_CONTROL")))
         (sel (= op (eu-op "sel"))) (cmp (= op (eu-op "cmp")))
         (fcmod (and (/= cmod 0) (not sel) (not cmp) (/= op (eu-op "math"))))
         (wr 0))
    (declare (type u32 g cmod sgn dty dsize s0ty flag pc wr))
    (when (= (eu-f ("CONTROLS" "CONTROLS_B" "SATURATE")) 1) (eu-refuse +eu-why-type+))
    (when (> n (eu-sem-max-exec op cmod)) (eu-refuse +eu-why-width+))
    ;; the integer types, F and HF (an immediate's F is the register's number too)
    (unless (or (<= dty 5) (= dty 7) (= dty 10)) (eu-refuse +eu-why-type+))
    (when (and (/= (eu-f ("OPERAND_CONTROLS" "SRC0_FILE")) +eu-imm+) (> s0ty 5) (/= s0ty 7) (/= s0ty 10))
      (eu-refuse +eu-why-type+))
    ;; cmp of floats into an integer destination: the device compares wrongly (gen 9, measured with
    ;; tests/isa/i915/grvfk.lisp: flt(+0, 1.0) false); Mesa writes it as the sources' type. Refused
    (when (and cmp (>= (eu-src0-class w0 w1) 2) (< (eu-type-class dty) 2)
               (/= (eu-f ("OPERAND_CONTROLS" "DST_FILE")) +eu-arf+))
      (eu-refuse +eu-why-type+))
    ;; a condition modifier on a float's result (not cmp, sel or math): not modelled
    (when (and fcmod (>= (eu-type-class dty) 2)) (eu-refuse +eu-why-type+))
    (dotimes (i n)
      (when (= (bit-field on i 1) 1)
        (let ((p (eu-pred w0 w1 (+ g i))))
          (declare (type u32 p))
          ;; a predicate disables its lane, but sel's chooses between the sources
          (when (or sel (= p 1))
            (let* ((a (eu-src0 w0 w1 i))
                   (b (if (and (= (eu-two-sources-p op) 1) (/= (eu-f ("OPERAND_CONTROLS" "SRC0_FILE")) +eu-imm+))
                          (eu-src1 w0 w1 i)
                          0))
                   (r (eu-float-lane op (if (and sel (/= pc 0)) 0 cmod) (eu-src0-class w0 w1) (eu-type-class dty)
                                     a b p)))
              (declare (type u32 a b r))
              (setq wr (logior wr (ash 1 i)))
              (setf (aref *eu-res* i) (if cmp (if (= r 1) #xFFFFFFFF 0) r))
              (when cmp (eu-flag-set flag (+ g i) r))
              (when fcmod (eu-flag-set flag (+ g i) (eu-cond cmod (eu-extend r dsize (eu-type-signed dty))
                                                             (eu-type-signed dty)))))))))
    (when (= *eu-state* 0)
      (let ((file (eu-f ("OPERAND_CONTROLS" "DST_FILE"))))
        (declare (type u32 file))
        (cond ((= file +eu-grf+)
               (when (= (eu-f ("OPERAND_CONTROLS" "DST_OPERAND" "DST_ADDR_MODE")) 1) (eu-refuse +eu-why-operand+))
               (let ((at (+ (* 32 (eu-f ("OPERAND_CONTROLS" "DST_OPERAND" "DST_NR")))
                            (eu-f ("OPERAND_CONTROLS" "DST_OPERAND" "DST_A1_SUBNR"))))
                     (hs (eu-stride-of (eu-f ("OPERAND_CONTROLS" "DST_OPERAND" "DST_A1_HSTRIDE")))))
                 (declare (type u32 at hs))
                 (dotimes (i n)
                   (when (= (bit-field wr i 1) 1) (eu-grf-set (+ at (* i hs dsize)) dsize (aref *eu-res* i))))))
              ((and (= file +eu-arf+) (= (eu-f ("OPERAND_CONTROLS" "DST_OPERAND" "DST_NR")) 0)) nil)
              ;; cr0.0: the control register (one lane)
              ((and (= file +eu-arf+) (= (eu-f ("OPERAND_CONTROLS" "DST_OPERAND" "DST_NR")) +eu-cr0+)
                    (= (eu-f ("OPERAND_CONTROLS" "DST_OPERAND" "DST_A1_SUBNR")) 0) (= dsize 4))
               (when (= (bit-field wr 0 1) 1) (setq *eu-cr0* (aref *eu-res* 0))))
              (t (eu-refuse +eu-why-operand+))))))
  nil)

(defun eu-src0-class (w0 w1)
  "source 0's class (EU-TYPE-CLASS); an immediate's by its immediate number (V signed, F 7)"
  (declare (type u64 w0 w1))
  (let ((ty (eu-f ("OPERAND_CONTROLS" "SRC0_TYPE"))))
    (declare (type u32 ty))
    (if (= (eu-f ("OPERAND_CONTROLS" "SRC0_FILE")) +eu-imm+)
        (cond ((= ty 7) 2) ((= ty 11) 3) ((= (eu-imm-signed ty) 1) 1) (t 0))
        (eu-type-class ty))))

(defun eu-flush (cls v)
  "the float V of class CLS (2 F, 3 HF) flushed to its signed zero when it is a denormal and cr0.0 keeps
   none of its kind (bit 7 F, bit 10 HF: [KBLPRM7] cr0, \"Denorm flushing preserves sign\")"
  (declare (type u32 cls v))
  (cond ((and (= cls 2) (= (bit-field *eu-cr0* 7 1) 0) (fsubnormal-p :f32 v)) (logand v #x80000000))
        ((and (= cls 3) (= (bit-field *eu-cr0* 10 1) 0) (fsubnormal-p :f16 v)) (logand v #x8000))
        (t v)))

(defun eu-float-lane (op cmod scls dcls a b c)
  "EU-LANE with the floats' denormals: an F or HF source flushed (cr0.0), and a float result; math's
   sources always (its tables: a denormal is a zero there); a copy or a predicated sel untouched"
  (declare (type u32 op cmod scls dcls a b c))
  (if (or (and (= op (eu-op "mov")) (= scls dcls)) (and (= op (eu-op "sel")) (= cmod 0)) (< (max scls dcls) 2))
      (eu-lane op cmod scls dcls a b c)
      (let* ((math (= op (eu-op "math")))
             (fa (if (and math (= scls 2) (fsubnormal-p :f32 a)) (logand a #x80000000) (eu-flush scls a)))
             (fb (if (and math (= scls 2) (fsubnormal-p :f32 b)) (logand b #x80000000) (eu-flush scls b)))
             (r (eu-lane op cmod scls dcls fa fb c)))
        (declare (type u32 fa fb r))
        (cond ((= op (eu-op "cmp")) r)
              ((and (/= op (eu-op "math")) (>= scls 2) (>= dcls 2) (= (eu-nan-p dcls r) 1))
               (eu-nan-result scls dcls fa fb 0 2))
              (t (eu-flush dcls r))))))

(defun eu-nan-p (cls v)
  "1 when V of float class CLS (2 F, 3 HF) is a NaN"
  (declare (type u32 cls v))
  (if (if (= cls 2) (fnan-p :f32 v) (fnan-p :f16 v)) 1 0))

(defun eu-nan-quiet (scls dcls v)
  "the NaN V of class SCLS quieted, in class DCLS: its payload's high bits ([KBLPRM7] \"Floating-Point
   NaN\": an sNaN quietized, a qNaN propagated)"
  (declare (type u32 scls dcls v))
  (let* ((s (if (= scls 2) (ash v -31) (bit-field v 15 1)))
         (m (if (= scls 2) (logand v #x7FFFFF) (ash (logand v #x3FF) 13))))
    (declare (type u32 s m))
    (if (= dcls 2)
        (logior (ash s 31) #x7FC00000 m)
        (logior (ash s 15) #x7E00 (ash m -13)))))

(defun eu-nan-result (scls dcls a b c n)
  "the EU's NaN result of an operation of the sources A B (C) of class SCLS: the first NaN source of N
   (src0 first) quieted, or the default NaN when none is (an invalid operation's: 7FC00000h; the device's
   measurement decides, tests/isa/i915/grvf*.lisp). The kit's primitives return the default NaN for
   every NaN result: the back end makes the EU's NaNs the kit's (grvi915.lisp, BE-NAN-SET)"
  (declare (type u32 scls dcls a b c n))
  (cond ((= (eu-nan-p scls a) 1) (eu-nan-quiet scls dcls a))
        ((and (>= n 2) (= (eu-nan-p scls b) 1)) (eu-nan-quiet scls dcls b))
        ((and (>= n 3) (= (eu-nan-p scls c) 1)) (eu-nan-quiet scls dcls c))
        ((= dcls 2) #x7FC00000)
        (t #x7E00)))

;;; ---- three sources (mad), Align16

(defmacro eu-src3-lane (n i)
  "lane I of three-source operand N: a dword replicated (rep_ctrl) or the region's dwords in order (the
   swizzle xyzw only), its abs and negate"
  (let ((at (format nil "THREE_SRC~D_OPERAND" n)))
    `(let* ((rep (eu-f (,at "THREE_SRC_REP_CTRL")))
            (at (+ (* 32 (eu-f (,at "THREE_SRC_NR"))) (* 4 (eu-f (,at "THREE_SRC_SUBNR"))))))
       (declare (type u32 rep at))
       (when (and (= rep 0) (/= (eu-f (,at "THREE_SRC_SWIZZLE")) #xE4)) (eu-refuse +eu-why-operand+))
       (eu-float-modifiers 7 (eu-grf-get (if (= rep 1) at (+ at (* 4 ,i))) 4)
                           (eu-f (,(format nil "THREE_SRC~D_ABS" n))) (eu-f (,(format nil "THREE_SRC~D_NEGATE" n)))))))

(defun eu-alu3-exec (w0 w1)
  "mad (F only): DST = SRC0 + SRC1 * SRC2 in each running lane, fused (eusem.lisp's mad.f), denormals
   by cr0.0, a NaN result the EU's (EU-NAN-RESULT)"
  (declare (type u64 w0 w1))
  (let* ((n (ash 1 (eu-f ("CONTROLS" "CONTROLS_A" "EXEC_SIZE"))))
         (g (+ (* 8 (eu-f ("CONTROLS" "CONTROLS_A" "QTR_CONTROL"))) (* 4 (eu-f ("CONTROLS" "CONTROLS_A" "NIB_CONTROL")))))
         (pc (eu-f ("CONTROLS" "CONTROLS_A" "PRED_CONTROL")))
         (inv (eu-f ("CONTROLS" "CONTROLS_A" "PRED_INV")))
         (flag (+ (* 2 (eu-f ("THREE_FLAG_NR"))) (eu-f ("THREE_FLAG_SUBNR"))))
         (dst (+ (* 32 (eu-f ("THREE_DST_NR"))) (* 4 (eu-f ("THREE_DST_SUBNR")))))
         (wr 0))
    (declare (type u32 n g pc inv flag dst wr))
    (when (or (/= (eu-f ("THREE_SRC_TYPE")) 0) (/= (eu-f ("THREE_DST_TYPE")) 0)
              (/= (eu-f ("THREE_DST_WRITEMASK")) #xF) (/= (eu-f ("CONTROLS" "COND_MODIFIER")) 0)
              (= (eu-f ("CONTROLS" "CONTROLS_B" "SATURATE")) 1) (> pc 1) (> n 16) (> (+ g n) 32))
      (eu-refuse +eu-why-type+))
    (dotimes (i n)
      (let ((c (+ g i)))
        (declare (type u32 c))
        (when (and (= *eu-state* 0)
                   (or (= (eu-f ("THREE_NO_MASK")) 1)
                       (and (= (bit-field *eu-dispatch* c 1) 1) (= (aref *eu-cip* c) *eu-ip*)))
                   (or (= pc 0) (= (logxor (eu-flag-bit flag c) inv) 1)))
          (let ((a (eu-flush 2 (eu-src3-lane 0 i))) (b (eu-flush 2 (eu-src3-lane 1 i)))
                (cc (eu-flush 2 (eu-src3-lane 2 i))))
            (declare (type u32 a b cc))
            (setf (aref *eu-res* i)
                  (let ((r (eu-mad-lane b cc a)))
                    (declare (type u32 r))
                    (if (fnan-p :f32 r) (eu-nan-result 2 2 a b cc 3) (eu-flush 2 r))))
            (setq wr (logior wr (ash 1 i)))))))
    (when (= *eu-state* 0)
      (dotimes (i n)
        (when (= (bit-field wr i 1) 1) (eu-grf-set (+ dst (* 4 i)) 4 (aref *eu-res* i))))))
  nil)

(defmacro eu-mad-lane-form (a b c)
  "eusem.lisp's mad.f on A B C (A * B + C)"
  (let ((s (rest (i915-sem "mad.f"))))
    `(let (,@(mapcar #'list (getf s :params) (list a b c)))
       (declare (type u32 ,@(getf s :params)))
       (wrap 32 ,(getf s :body)))))

(defun eu-mad-lane (a b c) (declare (type u32 a b c)) (eu-mad-lane-form a b c))

;;; ---- control flow

(defun eu-branch-exec (w0 w1 op n on)
  "if, else, endif, while, break, continue of N lanes, ON those that run -> the next instruction"
  (declare (type u64 w0 w1) (type u32 op n on))
  (let* ((g (eu-group w0 w1)) (ip *eu-ip*)
         (jip (wrap 32 (+ ip (ash (sext 32 (eu-f ("BRANCH_JIP"))) -4))))
         (uip (wrap 32 (+ ip (ash (sext 32 (eu-f ("BRANCH_UIP"))) -4)))))
    (declare (type u32 g ip jip uip))
    (dotimes (i n)
      (when (= (bit-field on i 1) 1)
        (let ((p (eu-pred w0 w1 (+ g i))) (c (+ g i)))
          (declare (type u32 p c))
          (setf (aref *eu-cip* c)
                (cond ((= op (eu-op "if")) (if (= p 1) (+ ip 1) jip))
                      ((= op (eu-op "else")) uip)
                      ((= op (eu-op "while")) (if (= p 1) jip (+ ip 1)))
                      ((= op (eu-op "break")) (if (= p 1) (+ uip 1) (+ ip 1)))
                      ((= op (eu-op "continue")) (if (= p 1) uip (+ ip 1)))
                      (t (+ ip 1)))))))
    (cond ((= (eu-waiting-at (+ ip 1)) 1)
           (if (and (= op (eu-op "while")) (= (eu-waiting-at jip) 1)) jip (+ ip 1)))
          ((= op (eu-op "while")) (if (= (eu-waiting-at jip) 1) jip (+ ip 1)))
          (t jip))))

;;; ---- a step, a thread

(defun eu-step ()
  "the instruction at *EU-IP*"
  (let ((ip *eu-ip*))
    (declare (type u32 ip))
    (when (>= ip *eu-nprog*) (return-from eu-step (eu-refuse +eu-why-end+)))
    (let* ((w0 (aref *eu-prog* (* 2 ip))) (w1 (aref *eu-prog* (+ 1 (* 2 ip))))
           (op (eu-f ("HW_OPCODE"))) (ec (eu-f ("CONTROLS" "CONTROLS_A" "EXEC_SIZE"))) (n (ash 1 ec)) (on 0))
      (declare (type u64 w0 w1) (type u32 op ec n on))
      (cond ((= (bit-field w0 29 1) 1) (eu-refuse +eu-why-compact+))
            ;; mad: three sources, Align16 only on gen 9
            ((= op (eu-op "mad"))
             (eu-alu3-exec w0 w1)
             (dotimes (c 32)
               (when (= (aref *eu-cip* c) ip) (setf (aref *eu-cip* c) (+ ip 1))))
             (setq *eu-ip* (+ ip 1)))
            ((= (eu-f ("CONTROLS" "CONTROLS_A" "ACCESS_MODE")) 1) (eu-refuse +eu-why-operand+))
            ((or (> ec 4) (> (+ (eu-group w0 w1) n) 32)) (eu-refuse +eu-why-pred+))
            (t
             (setq on (eu-running w0 w1 n))
             (cond ((or (= op (eu-op "if")) (= op (eu-op "else")) (= op (eu-op "endif")) (= op (eu-op "while"))
                        (= op (eu-op "break")) (= op (eu-op "continue")))
                    (setq *eu-ip* (eu-branch-exec w0 w1 op n on)))
                   (t
                    (cond ((= op (eu-op "nop")) nil)
                          ((or (= op (eu-op "send")) (= op (eu-op "sendc")))
                           (let ((m 0) (g (eu-group w0 w1)))
                             (declare (type u32 m g))
                             (dotimes (i n) (when (and (= (bit-field on i 1) 1) (= (eu-pred w0 w1 (+ g i)) 1))
                                              (setq m (logior m (ash 1 i)))))
                             (eu-send-exec w0 w1 m)))
                          (t (eu-alu-exec w0 w1 op n on)))
                    ;; every channel at this instruction goes on, whatever lanes it had (a SIMD8 instruction
                    ;; of a SIMD16 thread leaves no channel behind)
                    (dotimes (c 32)
                      (when (= (aref *eu-cip* c) ip) (setf (aref *eu-cip* c) (+ ip 1))))
                    (setq *eu-ip* (+ ip 1))))))))
  nil)

(defun eu-thread-start (dispatch)
  "a thread of the channels DISPATCH: the GRFs and flags 0, each channel at instruction 0"
  (declare (type u32 dispatch))
  (dotimes (k 4096) (setf (aref *eu-grf* k) 0))
  (setf (aref *eu-flag* 0) 0 (aref *eu-flag* 1) 0)
  (dotimes (c 32) (setf (aref *eu-cip* c) (if (= (bit-field dispatch c 1) 1) 0 #xFFFFFFFF)))
  (setq *eu-dispatch* dispatch *eu-ip* 0 *eu-state* 0 *eu-why* 0 *eu-steps* 0 *eu-cr0* 0)
  nil)

(defun eu-run ()
  "steps until EOT, a refusal or the step limit -> *EU-STATE*"
  (loop
    (when (/= *eu-state* 0) (return *eu-state*))
    (when (>= *eu-steps* *eu-step-limit*) (setq *eu-state* 3) (return 3))
    (setq *eu-steps* (+ *eu-steps* 1))
    (eu-step)))

(defun eu-load-code (n)
  "the N instructions of *EU-CODE* (euenc.lisp) as the program"
  (declare (type u32 n))
  (dotimes (k (* 2 n)) (setf (aref *eu-prog* k) (aref *eu-code* k)))
  (setq *eu-nprog* n)
  nil)

;;; ---- the reference kernel's dispatch (ctil --eval)
;;;
;;; drm.lisp's reference kernel keeps the last STATE_BASE_ADDRESS, MEDIA_CURBE_LOAD and
;;; MEDIA_INTERFACE_DESCRIPTOR_LOAD of a batch and gives GPGPU_WALKER here. Each thread of each group runs
;;; on the guest above: the kernel from the instruction base plus the descriptor's Kernel Start Pointer,
;;; r0.1, r0.6 and r0.7 the group's X, Y and Z (brw_from_nir.cpp's emit_work_group_id_setup), r1 on the
;;; CURBE's registers from the descriptor's read offset; the channels SIMD8 or SIMD16 (the walker's SIMD
;;; Size), the last thread of a group's row those of the Right Execution Mask. The data port is the buffer
;;; the general state's base lies in, General State Buffer Size pages of it. A thread that does not end
;;; with EOT stops the reference with its reason.

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun drm-ref-field (spec words field)
    "FIELD of the command or struct SPEC whose dwords are WORDS: an address or an offset whole (its bits in
     place in the dword it starts in, the bits below 0), any other its value"
    (destructuring-bind (name lo hi type &rest r) (i915-field-spec spec field)
      (declare (ignore name r))
      (let ((big (loop for w in words for k from 0 sum (ash w (* 32 k)))))
        (if (member type '("address" "offset") :test #'string=)
            (ash (ldb (byte (1+ (- hi lo)) lo) big) (- lo (* 32 (floor lo 32))))
            (ldb (byte (1+ (- hi lo)) lo) big)))))

  (defun drm-ref-object-at (objects addr)
    "(gpu . bytes) of the buffer of OBJECTS that holds the GPU address ADDR"
    (or (find-if (lambda (o) (and (>= addr (car o)) (< addr (+ (car o) (length (cdr o)))))) objects)
        (error "the GPU address ~X is in no buffer given" addr)))

  (defun drm-ref-u32 (bytes at)
    (let ((v 0)) (dotimes (i 4 v) (setq v (logior v (ash (aref bytes (+ at i)) (* 8 i)))))))

  (defun drm-ref-mem (k object base bytes)
    "the data port's memory K := BYTES bytes from the GPU address BASE, in OBJECT"
    (setf (aref *eu-mem-map* k) (or (first (find (cdr object) *dev-maps* :key #'cddr))
                                    (error "the data port's memory ~D is in a buffer nobody maps" k))
          (aref *eu-mem-base* k) (- base (car object))
          (aref *eu-mem-size* k) bytes))

  (defun drm-ref-walk (state objects)
    "GPGPU_WALKER (the first of STATE, ((name . dwords) ...)) run on the EU guest"
    (flet ((cmd (name) (or (cdr (assoc name state :test #'string=)) (error "a dispatch with no ~A" name)))
           (f (kind name words field) (drm-ref-field (i915-spec kind name) words field)))
      (let* ((sba (cmd "STATE_BASE_ADDRESS")) (walker (cmd "GPGPU_WALKER"))
             (gsba (f :cmd "STATE_BASE_ADDRESS" sba "General State Base Address"))
             (dsba (f :cmd "STATE_BASE_ADDRESS" sba "Dynamic State Base Address"))
             (isba (f :cmd "STATE_BASE_ADDRESS" sba "Instruction Base Address"))
             (gsize (* 4096 (f :cmd "STATE_BASE_ADDRESS" sba "General State Buffer Size")))
             (curbe (cmd "MEDIA_CURBE_LOAD")) (idl (cmd "MEDIA_INTERFACE_DESCRIPTOR_LOAD"))
             (idd-at (+ dsba (f :cmd "MEDIA_INTERFACE_DESCRIPTOR_LOAD" idl "Interface Descriptor Data Start Address")
                        (* 32 (f :cmd "GPGPU_WALKER" walker "Interface Descriptor Offset"))))
             (ido (drm-ref-object-at objects idd-at))
             (idd (loop for k below 8 collect (drm-ref-u32 (cdr ido) (+ (- idd-at (car ido)) (* 4 k)))))
             (ksp (+ isba (f :struct "INTERFACE_DESCRIPTOR_DATA" idd "Kernel Start Pointer")))
             (ko (drm-ref-object-at objects ksp))
             (read-len (f :struct "INTERFACE_DESCRIPTOR_DATA" idd "Constant URB Entry Read Length"))
             (read-off (f :struct "INTERFACE_DESCRIPTOR_DATA" idd "Constant URB Entry Read Offset"))
             (curbe-at (+ dsba (f :cmd "MEDIA_CURBE_LOAD" curbe "CURBE Data Start Address")))
             (co (drm-ref-object-at objects curbe-at))
             (simd (f :cmd "GPGPU_WALKER" walker "SIMD Size"))
             (width (1+ (f :cmd "GPGPU_WALKER" walker "Thread Width Counter Maximum")))
             (right (logand (f :cmd "GPGPU_WALKER" walker "Right Execution Mask") (if (= simd 0) #xFF #xFFFF)))
             (go (drm-ref-object-at objects gsba))
             (ssba (f :cmd "STATE_BASE_ADDRESS" sba "Surface State Base Address"))
             (bt-count (f :struct "INTERFACE_DESCRIPTOR_DATA" idd "Binding Table Entry Count"))
             (bt-at (+ ssba (f :struct "INTERFACE_DESCRIPTOR_DATA" idd "Binding Table Pointer")))
             (threads 0) (steps 0))
        (drm-ref-mem +eu-stateless+ go gsba (min gsize (- (length (cdr go)) (- gsba (car go)))))
        ;; the binding table's surfaces
        (setq *eu-nsurf* (min bt-count 16))
        (dotimes (k *eu-nsurf*)
          (let* ((bo (drm-ref-object-at objects bt-at))
                 (ss-at (+ ssba (logand (drm-ref-u32 (cdr bo) (+ (- bt-at (car bo)) (* 4 k))) #xFFFFFFC0)))
                 (so (drm-ref-object-at objects ss-at))
                 (ss (loop for j below 16 collect (drm-ref-u32 (cdr so) (+ (- ss-at (car so)) (* 4 j)))))
                 (sf (lambda (field) (drm-ref-field (i915-spec :struct "RENDER_SURFACE_STATE") ss field)))
                 (type (funcall sf "Surface Type")) (format (funcall sf "Surface Format"))
                 (w (funcall sf "Width")) (h (funcall sf "Height"))
                 (base (funcall sf "Surface Base Address")))
            (unless (and (= (funcall sf "Tile Mode") 0)
                         (or (and (= type 1) (= format +surf-r32-uint+)) (and (= type 4) (= format +surf-raw+))))
              (error "binding table entry ~D: neither a linear 2D R32_UINT surface nor a raw buffer" k))
            (setf (aref *eu-surf-w* k) (1+ w) (aref *eu-surf-h* k) (1+ h)
                  (aref *eu-surf-pitch* k) (if (= type 4) 0 (1+ (funcall sf "Surface Pitch"))))
            (drm-ref-mem k (drm-ref-object-at objects base) base
                         (if (= type 4)
                             (+ 1 w (ash h 7) (ash (funcall sf "Depth") 21))
                             (* (1+ h) (aref *eu-surf-pitch* k))))))
        (when (> simd 1) (error "a GPGPU_WALKER of SIMD32"))
        (when (> (+ (* 32 read-off) (* 32 read-len)) (- (length (cdr co)) (- curbe-at (car co))))
          (error "the CURBE's registers past its buffer"))
        ;; the kernel: the instructions from its start to its buffer's end, 8192 at most
        (let ((n (min 8192 (floor (- (length (cdr ko)) (- ksp (car ko))) 16))))
          (dotimes (k n)
            (let ((b (+ (- ksp (car ko)) (* 16 k))))
              (setf (aref *eu-prog* (* 2 k)) (logior (drm-ref-u32 (cdr ko) b) (ash (drm-ref-u32 (cdr ko) (+ b 4)) 32))
                    (aref *eu-prog* (+ 1 (* 2 k)))
                    (logior (drm-ref-u32 (cdr ko) (+ b 8)) (ash (drm-ref-u32 (cdr ko) (+ b 12)) 32)))))
          (setq *eu-nprog* n))
        (setq *eu-faults* 0)
        (loop for z from (f :cmd "GPGPU_WALKER" walker "Thread Group ID Starting/Resume Z")
                below (f :cmd "GPGPU_WALKER" walker "Thread Group ID Z Dimension") do
          (loop for y from (f :cmd "GPGPU_WALKER" walker "Thread Group ID Starting Y")
                  below (f :cmd "GPGPU_WALKER" walker "Thread Group ID Y Dimension") do
            (loop for x from (f :cmd "GPGPU_WALKER" walker "Thread Group ID Starting X")
                    below (f :cmd "GPGPU_WALKER" walker "Thread Group ID X Dimension") do
              (dotimes (tx width)
                (eu-thread-start (if (= tx (- width 1)) right (if (= simd 0) #xFF #xFFFF)))
                (eu-grf-set 4 4 x)
                (eu-grf-set 24 4 y)
                (eu-grf-set 28 4 z)
                (dotimes (k (* 8 read-len))
                  (eu-grf-set (+ 32 (* 4 k)) 4 (drm-ref-u32 (cdr co) (+ (- curbe-at (car co)) (* 32 read-off) (* 4 k)))))
                (let ((st (eu-run)))
                  (incf threads)
                  (incf steps *eu-steps*)
                  (unless (= st 1)
                    (error "EU thread of group (~D ~D ~D): state ~D, reason ~D at instruction ~D" x y z st *eu-why*
                           *eu-ip*)))))))
        (when *drm-trace*
          (format t "  the EU guest ran ~D threads, ~D instructions, ~D data port faults~%" threads steps
                  *eu-faults*))))))
