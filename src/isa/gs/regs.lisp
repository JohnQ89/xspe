;;;; regs.lisp - the GS's general registers as an ISA: addresses, fields, semantics.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The GS's instructions are writes of a 64-bit value to a general
;;;; register [GSUM] "General Purpose Registers", as the RSX's are method
;;;; writes (src/isa/rsx). Each register is described once:
;;;;
;;;;   (defgsreg TEST (#x47 #x48) ((ate 0 1) (atst 1 3) (alpha-ref 4 8) ...)
;;;;     "Pixel test control"
;;;;     body)
;;;;
;;;; with its address (or one per drawing context, the _1 and _2 pair) and
;;;; its fields as (name lowest-bit size). Each address is one DEFINSN of the
;;;; ISA GS, TEST_1 and TEST_2 of a pair, whose word is the address above the
;;;; value and whose fields are the value's. A write stores the value in its
;;;; register (GEN); the body is what else it does, with the fields bound and
;;;; CTX the context (0 or 1). Most registers only configure the next
;;;; primitives and do no more: drawing (draw.lisp) reads the registers of
;;;; the primitive's context and says them in the abstract graphics state
;;;; (GS-STATE). What a write sets off beyond the registers is a call by
;;;; name: GS-DRAW-PRIM (a primitive is complete), GS-CLUT-LOAD (a CLUT load
;;;; begins), GS-TRANSFER-BEGUN, GS-LOCAL-TO-HOST, GS-LOCAL-TO-LOCAL and
;;;; GS-HWREG (a transfer begins, is made, takes 64 bits).
;;;;
;;;; GS-WRITE is the ISA's executor on the address and the value.
;;;; (gs-field TEST ate v) reads a field of a register's value by its name.
;;;; Field layouts are the manual's, as PCSX2's GSRegs.h [PCSX2] gives them
;;;; too.
;;;;
;;;; No instruction, for want of a source of what they do: the addresses with
;;;; no register (GS-UNASSIGNED keeps the value and counts the write).
;;;; TEXFLUSH invalidates the texture page buffer, which is no state here:
;;;; texels are read from local memory.

(in-package :isa.gs)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun gs-context-name (name ctx) (intern (format nil "~A_~D" name (+ ctx 1)) :isa.gs))

  (defun gs-reg-insn (name)
    "the instruction that writes the general or privileged register NAME, a pair's for the first context"
    (or (loop for isa in '(gs gs-priv)
              thereis (loop for n in (list (string name) (string (gs-context-name name 0)))
                            thereis (find n (isa-insn-list isa) :key #'insn-name :test #'string=)))
        (error "no GS register ~A" name)))

  (defun gs-reg-value (name field-values)
    "the value of register NAME whose fields are FIELD-VALUES (field form ...), as a form"
    (let ((i (gs-reg-insn name)))
      `(logior ,@(loop for (f v) on field-values by #'cddr
                       for (nil nil lsb) = (insn-field-byte (insn-isa i) (insn-name i) f)
                       collect (if (= lsb 0) v `(ash ,v ,lsb)))))))

(defmacro defgsreg (name addresses fields doc &body body)
  (let ((as (if (consp addresses) addresses (list addresses))))
    `(progn
       ,@(loop for a in as for ctx from 0
               collect `(definsn gs ,(if (cdr as) (gs-context-name name ctx) name)
                          ,(format nil "~8,'0B ~A" a (fields-encoding 64 fields))
                          (:doc ,doc)
                          (set-reg gen ,a (ldb (byte 64 0) insn))
                          ,@(subst ctx 'ctx body))))))

;; (gs-field name field v): FIELD of V, a value of register NAME
(defmacro gs-field (name field v)
  (let ((i (gs-reg-insn name))) `(ldb ,(insn-field-byte (insn-isa i) (insn-name i) field) ,v)))

;; (greg name [ctx]): the stored value of general register NAME (of context CTX) of the GS G
(defmacro greg (name &optional (ctx 0))
  (let* ((i (gs-reg-insn name)) (a (ash (insn-match i) -64)))
    `(aref (gsm-reg g) ,(if (string= (insn-name i) name) a `(+ ,a ,ctx)))))

;; (gs-put name field v ...): the write of general register NAME with these fields
(defmacro gs-put (name &rest field-values)
  `(gs-write cpu ,(ash (insn-match (gs-reg-insn name)) -64) ,(gs-reg-value name field-values)))

;;; ---- the registers -------------------------------------------------------------------------

(defgsreg PRIM #x00 ((prim 0 3) (iip 3 1) (tme 4 1) (fge 5 1) (abe 6 1) (aa1 7 1) (fst 8 1)
                     (ctxt 9 1) (fix 10 1))
  "Drawing primitive setting: the type starts a new primitive (the queue is emptied)"
  (set-reg vn 0)
  (set-reg vstrip 0))

(defun gs-float (bits)
  "the PS2 float of BITS as a host float: one of all exponent bits is a number there, past the host's range
   [PS2TEK] \"IEEE 754 Differences\", so it is the host's largest of its sign"
  (declare (type (unsigned-byte 32) bits))
  (bits-f32 (if (= (ldb (byte 8 23) bits) 255) (logior (logand bits #x80000000) #x7F7FFFFF) bits)))

(defgsreg RGBAQ #x01 ((r 0 8) (gg 8 8) (b 16 8) (a 24 8) (q 32 32))
  "Vertex colour and Q"
  (set-reg cur-c (ldb (byte 32 0) insn))
  (set-reg cur-q (gs-float q)))

(defgsreg ST #x02 ((s 0 32) (tt 32 32))
  "Vertex texture coordinates S, T (floats)"
  (set-reg cur-s (gs-float s))
  (set-reg cur-t (gs-float tt)))

(defgsreg UV #x03 ((u 0 14) (v 16 14))
  "Vertex texel coordinates U, V (12.4 fixed point)"
  (set-reg cur-u u)
  (set-reg cur-v v))

(defgsreg XYZF2 #x04 ((x 0 16) (y 16 16) (z 32 24) (f 56 8))
  "Vertex position, depth and fog; a drawing kick"
  (gs-kick cpu x y z f 1))

(defgsreg XYZ2 #x05 ((x 0 16) (y 16 16) (z 32 32))
  "Vertex position and depth; a drawing kick"
  (gs-kick cpu x y z (reg cur-f) 1))

(defgsreg TEX0 (#x06 #x07) ((tbp0 0 14) (tbw 14 6) (psm 20 6) (tw 26 4) (th 30 4) (tcc 34 1) (tfx 35 2)
                            (cbp 37 14) (cpsm 51 4) (csm 55 1) (csa 56 5) (cld 61 3))
  "Texture: base, width, format, size, function, CLUT; loads the CLUT as CLD says"
  (gs-clut-control cpu cld cbp (ldb (byte 64 0) insn)))

(defgsreg CLAMP (#x08 #x09) ((wms 0 2) (wmt 2 2) (minu 4 10) (maxu 14 10) (minv 24 10) (maxv 34 10))
  "Texture wrap modes")

(defgsreg FOG #x0A ((f 56 8))
  "Vertex fog coefficient"
  (set-reg cur-f f))

(defgsreg XYZF3 #x0C ((x 0 16) (y 16 16) (z 32 24) (f 56 8))
  "Vertex position, depth and fog; no drawing kick"
  (gs-kick cpu x y z f 0))

(defgsreg XYZ3 #x0D ((x 0 16) (y 16 16) (z 32 32))
  "Vertex position and depth; no drawing kick"
  (gs-kick cpu x y z (reg cur-f) 0))

(defgsreg TEX1 (#x14 #x15) ((lcm 0 1) (mxl 2 3) (mmag 5 1) (mmin 6 3) (mtba 9 1) (l 19 2) (k 32 12))
  "Texture filtering and level of detail")

(defgsreg TEX2 (#x16 #x17) ((psm 20 6) (cbp 37 14) (cpsm 51 4) (csm 55 1) (csa 56 5) (cld 61 3))
  "TEX0's format and CLUT fields alone (bits 20-25 and 37-63); loads the CLUT as CLD says"
  (let ((tex0 (dpb psm (byte 6 20) (dpb (ldb (byte 27 37) insn) (byte 27 37) (reg gen (+ #x06 ctx))))))
    (declare (type (unsigned-byte 64) tex0))
    (set-reg gen (+ #x06 ctx) tex0)
    (gs-clut-control cpu cld cbp tex0)))

(defgsreg XYOFFSET (#x18 #x19) ((ofx 0 16) (ofy 32 16))
  "The offset of the primitive coordinate system (12.4)")

(defgsreg PRMODECONT #x1A ((ac 0 1))
  "1: PRIM's attributes apply, 0: PRMODE's")

(defgsreg PRMODE #x1B ((iip 3 1) (tme 4 1) (fge 5 1) (abe 6 1) (aa1 7 1) (fst 8 1) (ctxt 9 1) (fix 10 1))
  "Primitive attributes when PRMODECONT.AC is 0")

(defgsreg TEXCLUT #x1C ((cbw 0 6) (cou 6 6) (cov 12 10))
  "CLUT position for CSM2")

(defgsreg SCANMSK #x22 ((msk 0 2))
  "Raster mask: 2 skips even lines, 3 odd lines")

(defgsreg MIPTBP1 (#x34 #x35) ((tbp1 0 14) (tbw1 14 6) (tbp2 20 14) (tbw2 34 6) (tbp3 40 14) (tbw3 54 6))
  "Mipmap levels 1-3")

(defgsreg MIPTBP2 (#x36 #x37) ((tbp4 0 14) (tbw4 14 6) (tbp5 20 14) (tbw5 34 6) (tbp6 40 14) (tbw6 54 6))
  "Mipmap levels 4-6")

(defgsreg TEXA #x3B ((ta0 0 8) (aem 15 1) (ta1 32 8))
  "Alpha of 16 and 24-bit texels")

(defgsreg FOGCOL #x3D ((fcr 0 8) (fcg 8 8) (fcb 16 8))
  "Fog colour")

(defgsreg TEXFLUSH #x3F ()
  "Texture page buffer flush: nothing to do, texels are read from local memory")

(defgsreg SCISSOR (#x40 #x41) ((scax0 0 11) (scax1 16 11) (scay0 32 11) (scay1 48 11))
  "Scissor rectangle, inclusive, in window coordinates")

(defgsreg ALPHA (#x42 #x43) ((a 0 2) (b 2 2) (c 4 2) (d 6 2) (fix 32 8))
  "Alpha blending: ((A - B) * C >> 7) + D; A B D: 0 Cs 1 Cd 2 zero, C: 0 As 1 Ad 2 FIX")

(defgsreg DIMX #x44 ((dm00 0 3) (dm01 4 3) (dm02 8 3) (dm03 12 3) (dm10 16 3) (dm11 20 3) (dm12 24 3) (dm13 28 3)
                     (dm20 32 3) (dm21 36 3) (dm22 40 3) (dm23 44 3) (dm30 48 3) (dm31 52 3) (dm32 56 3) (dm33 60 3))
  "The dither matrix: 4 x 4 signed 3-bit values, row-major, 4 bits apart")

(defgsreg DTHE #x45 ((dthe 0 1))
  "Dithering on")

(defgsreg COLCLAMP #x46 ((clamp 0 1))
  "1: colours clamp to 0..255, 0: they wrap (the low 8 bits)")

(defgsreg TEST (#x47 #x48) ((ate 0 1) (atst 1 3) (alpha-ref 4 8) (afail 12 2) (date 14 1) (datm 15 1)
                            (zte 16 1) (ztst 17 2))
  "Pixel tests: alpha, destination alpha, depth")

(defgsreg PABE #x49 ((pabe 0 1))
  "Per-pixel blending: only where the source alpha's top bit is set")

(defgsreg FBA (#x4A #x4B) ((fba 0 1))
  "Alpha correction: the stored alpha's top bit set")

(defgsreg FRAME (#x4C #x4D) ((fbp 0 9) (fbw 16 6) (psm 24 6) (fbmsk 32 32))
  "Frame buffer: base (2048-word pages), width (64 pixels), format, write mask")

(defgsreg ZBUF (#x4E #x4F) ((zbp 0 9) (psm 24 4) (zmsk 32 1))
  "Depth buffer: base, format (PSMZ*, the low 4 bits), write mask")

(defgsreg BITBLTBUF #x50 ((sbp 0 14) (sbw 16 6) (spsm 24 6) (dbp 32 14) (dbw 48 6) (dpsm 56 6))
  "Transfer source and destination buffers")

(defgsreg TRXPOS #x51 ((ssax 0 11) (ssay 16 11) (dsax 32 11) (dsay 48 11) (dir 59 2))
  "Transfer rectangles' corners and the direction of a local copy")

(defgsreg TRXREG #x52 ((rrw 0 12) (rrh 32 12))
  "Transfer rectangle size")

(defgsreg TRXDIR #x53 ((xdir 0 2))
  "Transfer activation: 0 host to local, 1 local to host, 2 local to local, 3 none"
  (set-reg xfer-dir xdir)
  (set-reg xfer-x 0)
  (set-reg xfer-y 0)
  (set-reg xfer-acc 0)
  (set-reg xfer-bits 0)
  (set-reg xfer-there 0)
  (set-reg xfers (wrap 64 (+ (reg xfers) 1)))
  (case xdir
    (0 (gs-transfer-begun cpu))
    (1 (gs-local-to-host cpu))
    (2 (gs-local-to-local cpu) (set-reg xfer-dir 3))))

(defgsreg HWREG #x54 ((data 0 64))
  "Transfer data, host to local: the next 64 bits of the transfer under way; none is, nothing"
  (gs-hwreg cpu data))

(defgsreg SIGNAL #x60 ((id 0 32) (idmsk 32 32))
  "SIGNAL event: SIGLBLID's signal id under the mask, CSR.SIGNAL"
  (let ((old (reg priv 24)))
    (set-reg priv 24 (dpb (logior (logand (ldb (byte 32 0) old) (logxor idmsk #xFFFFFFFF)) (logand id idmsk))
                          (byte 32 0) old)))
  (gs-event cpu 0))

(defgsreg FINISH #x61 ()
  "FINISH event: CSR.FINISH once drawing is done (at once here)"
  (gs-event cpu 1))

(defgsreg LABEL #x62 ((id 0 32) (idmsk 32 32))
  "SIGLBLID's label id under the mask"
  (let ((old (reg priv 24)))
    (set-reg priv 24 (dpb (logior (logand (ldb (byte 32 32) old) (logxor idmsk #xFFFFFFFF)) (logand id idmsk))
                          (byte 32 32) old))))

;;; ---- the dispatcher ------------------------------------------------------------------------

(defsemantics gs gs-event ((bit (unsigned-byte 8)))
  "the SIGNAL (BIT 0) or FINISH (1) event: its CSR bit; a machine reads CSR and IMR for the interrupt"
  (set-reg priv 16 (logior (reg priv 16) (ash 1 bit)))
  (set-reg events (wrap 32 (+ (reg events) 1)))
  nil)

(defun gs-unassigned (g addr value)
  "a write of an address with no register: kept, counted"
  (declare (type gsm g) (type (unsigned-byte 8) addr) (type (unsigned-byte 64) value))
  (setf (aref (gsm-reg g) (logand addr #x7F)) value
        (gsm-unknown g) (wrap 32 (+ (gsm-unknown g) 1)))
  nil)

(define-executor gs-write gs :illegal gs-unassigned :parts ((addr 8) (value 64)))
