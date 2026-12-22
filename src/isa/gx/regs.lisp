;;;; regs.lisp - GX's registers as ISAs: the CP's, the XF's and the BP's, their addresses, fields and what a write does.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A write of a register is an instruction whose word is the register's
;;;; address above the value: GX-BP (8 bits of address, 24 of value, as
;;;; LOAD_BP_REG brings them), GX-CP (8 and 32) and GX-XF (16 and 32). Each
;;;; register is described once:
;;;;
;;;;   (defbpreg Z_MODE #x40 ((test 0 1) (func 1 3) (update 4 1))
;;;;     "The depth test, and whether it writes")
;;;;
;;;; with its address and its fields as (name lowest-bit width). Registers
;;;; that repeat give their address as an encoding with a field I in it (the
;;;; TEV's stages: "110 i:4 0"), or, where no field gives them, a list: one
;;;; instruction each, NAME_0, NAME_1. A write stores the value (a BP
;;;; register's through the mask, GX-BP-STORE); the body is what else it does.
;;;; Most registers only set up what is drawn next: the vertices (vtx.lisp),
;;;; the raster (raster.lisp) and a GPU host's state (derive.lisp) read them,
;;;; by the names here:
;;;;
;;;;   (gx-reg g TEV_ORDER n)            the value of the Nth register from TEV_ORDER's first
;;;;   (gx-field Z_MODE func v)          field FUNC of V, a value of Z_MODE; (gx-flag Z_MODE update v), a bit as a test
;;;;   (gx-get g Z_MODE func)            both
;;;;
;;;; What a write sets off beyond the registers is a call by name: GX-COPY (a
;;;; copy of the EFB), GX-TLUT-LOAD.
;;;;
;;;; The layouts are [LIBOGC]'s (gx.c builds each word) and [DOLPHIN]'s
;;;; (VideoCommon: BPMemory.h, CPMemory.h, XFMemory.h, their .cpp for what a
;;;; write does). No instruction, for want of a source of what the register is
;;;; or because it is not described here; the value is kept, as every other:
;;;;
;;;;   BP 23h, 24h, 57h, 67h, CP 20h, XF 1006h, 1007h   the performance counters
;;;;   BP 46h, 58h, 69h      written once by libogc at the start (two clocks, a revision)
;;;;   BP 63h                a texture loaded ahead: the lower half of the texture memory is no state here
;;;;   XF 1000h-1004h        errors, diagnosis, internal state, the clock
;;;;   every address neither source names

(in-package :isa.gx)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun gx-reg-forms (isa address-bits value-bits name addresses fields doc body)
    "the DEFINSNs of register NAME: one, or one for each of a list of ADDRESSES"
    (loop for a in (if (consp addresses) addresses (list addresses)) for n from 0
          collect `(definsn ,isa ,(if (consp addresses) (intern (format nil "~A_~D" name n) :isa.gx) name)
                     ,(format nil "~A ~A" (if (integerp a) (format nil "~V,'0B" address-bits a) a)
                              (fields-encoding value-bits fields))
                     (:doc ,doc)
                     ,@body)))

  (defun gx-reg-insn (name)
    "the instruction that writes register NAME, the first of those that repeat"
    (or (loop for isa in '(gx-bp gx-cp gx-xf)
              thereis (loop for n in (list (string name) (format nil "~A_0" name))
                            thereis (find n (isa-insn-list isa) :key #'insn-name :test #'string=)))
        (error "no GX register ~A" name)))

  (defun gx-field-byte (name field)
    (let ((i (gx-reg-insn name))) (insn-field-byte (insn-isa i) (insn-name i) field))))

(defmacro defbpreg (name addresses fields doc &body body)
  `(progn ,@(gx-reg-forms 'gx-bp 8 24 name addresses fields doc
                          `((gx-bp-store cpu (ldb (byte 8 24) insn) (ldb (byte 24 0) insn)) ,@body))))

(defmacro defcpreg (name addresses fields doc &body body)
  `(progn ,@(gx-reg-forms 'gx-cp 8 32 name addresses fields doc
                          `((set-reg cp (ldb (byte 8 32) insn) (ldb (byte 32 0) insn)) ,@body))))

(defmacro defxfreg (name addresses fields doc &body body)
  `(progn ,@(gx-reg-forms 'gx-xf 16 32 name addresses fields doc
                          `((set-reg xr (- (ldb (byte 16 32) insn) #x1000) (ldb (byte 32 0) insn)) ,@body))))

;; (gx-address name [n]): the address of the register N past the first that NAME names
(defmacro gx-address (name &optional (n 0))
  (let* ((i (gx-reg-insn name)) (base (ash (insn-match i) (if (string= (insn-isa i) "GX-BP") -24 -32))))
    (cond ((integerp n) (+ base n))
          ((and (consp n) (eq (car n) '+)) `(+ ,base ,@(cdr n)))
          (t `(+ ,base ,n)))))

;; (gx-reg g name [n]): its value
(defmacro gx-reg (g name &optional (n 0))
  (let ((isa (string (insn-isa (gx-reg-insn name)))) (at (macroexpand-1 `(gx-address ,name ,n))))
    (cond ((string= isa "GX-BP") `(aref (fl-bp ,g) ,at))
          ((string= isa "GX-CP") `(aref (fl-cp ,g) ,at))
          (t `(aref (fl-xr ,g) (- ,at #x1000))))))

;; (gx-field name field v): FIELD of V, a value of register NAME
(defmacro gx-field (name field v) `(ldb ,(gx-field-byte name field) ,v))

;; (gx-flag name field v): is FIELD, one bit of V, set?
(defmacro gx-flag (name field v)
  (let ((b (gx-field-byte name field)))
    (assert (= (second b) 1))
    `(logbitp ,(third b) ,v)))

;; (gx-mask name field): FIELD's bits, where they lie
(defmacro gx-mask (name field)
  (destructuring-bind (w p) (cdr (gx-field-byte name field)) (ash (1- (ash 1 w)) p)))

;; (gx-field2 name even odd which v): field EVEN of V where WHICH is 0, ODD, as wide, where it is 1: a register
;; that holds two stages'
(defmacro gx-field2 (name even odd which v)
  (let ((e (gx-field-byte name even)) (o (gx-field-byte name odd)))
    (assert (= (second e) (second o)))
    `(ldb (byte ,(second e) (if (= ,which 1) ,(third o) ,(third e))) ,v)))

;; (gx-fieldn name field n v): of fields as wide in a row from FIELD on, the Nth of V
(defmacro gx-fieldn (name field n v)
  (destructuring-bind (w p) (cdr (gx-field-byte name field))
    `(ldb (byte ,w ,(if (= p 0) `(* ,w ,n) `(+ ,p (* ,w ,n)))) ,v)))

;; (gx-get g name field [n]): FIELD of the register N past NAME's first
(defmacro gx-get (g name field &optional (n 0)) `(gx-field ,name ,field (gx-reg ,g ,name ,n)))

;;; ---- BP: the raster, the texture units, the TEV, the pixel engine ----------------------------------

(defsemantics gx-bp gx-bp-store ((a (unsigned-byte 8)) (v (unsigned-byte 24)))
  "V in BP register A where the mask of FEh has ones; the mask serves one write"
  (let ((mask (reg bp-mask)))
    (declare (type (unsigned-byte 24) mask))
    (set-reg bp a (logior (logand (reg bp a) (logxor mask #xFFFFFF)) (logand v mask)))
    (set-reg bp-mask #xFFFFFF))
  nil)

(definsn gx-bp BP_MASK "11111110 mask:24"
  (:doc "The bits the next BP write changes")
  (set-reg bp-mask mask))

(defbpreg GEN_MODE #x00 ((texgens 0 4) (channels 4 3) (multisample 9 1) (stages 10 4) (cull 14 2) (indirect 16 3)
                         (zfreeze 19 1))
  "Texture coordinates, colour channels, TEV stages less one, culling, indirect stages")

(defbpreg COPY_PATTERN (#x01 #x02 #x03 #x04) ((x0 0 4) (y0 4 4) (x1 8 4) (y1 12 4) (x2 16 4) (y2 20 4))
  "Where a multisampled pixel's samples lie, three to a register")

(defbpreg IND_MATRIX_A (#x06 #x09 #x0C) ((ma 0 11) (mb 11 11) (scale 22 2))
  "Indirect matrix: its first column, the scale exponent's bits 0-1")
(defbpreg IND_MATRIX_B (#x07 #x0A #x0D) ((mc 0 11) (md 11 11) (scale 22 2))
  "Indirect matrix: its second column, the scale exponent's bits 2-3")
(defbpreg IND_MATRIX_C (#x08 #x0B #x0E) ((me 0 11) (mf 11 11) (scale 22 2))
  "Indirect matrix: its third column, the scale exponent's bit 4")
(defbpreg IND_MASK #x0F ((maps 0 8))
  "The texture maps the indirect stages read")
(defbpreg TEV_INDIRECT "0001 i:4" ((stage 0 2) (fmt 2 2) (bias 4 3) (bump 7 2) (matrix 9 4) (wrap-s 13 3) (wrap-t 16 3)
                                   (utclod 19 1) (add-prev 20 1))
  "What an indirect texture does to TEV stage I's coordinate")

(defbpreg SCISSOR_TL #x20 ((y 0 11) (x 12 11))
  "The scissor's first pixel, plus 342")
(defbpreg SCISSOR_BR #x21 ((y 0 11) (x 12 11))
  "The scissor's last pixel, plus 342")
(defbpreg LINE_POINT #x22 ((line 0 8) (point 8 8) (line-offset 16 3) (point-offset 19 3) (half 22 1))
  "Lines' width and points' size in sixths of a pixel, their texture offsets, half vertical aspect")

(defbpreg IND_SCALE (#x25 #x26) ((s0 0 4) (t0 4 4) (s1 8 4) (t1 12 4))
  "Two indirect stages' texture coordinate shifts")
(defbpreg IND_ORDER #x27 ((map0 0 3) (coord0 3 3) (map1 6 3) (coord1 9 3) (map2 12 3) (coord2 15 3) (map3 18 3)
                          (coord3 21 3))
  "The indirect stages' texture maps and coordinates")
(defbpreg TEV_ORDER "00101 i:3" ((map0 0 3) (coord0 3 3) (on0 6 1) (ras0 7 3) (map1 12 3) (coord1 15 3) (on1 18 1)
                                 (ras1 19 3))
  "TEV stages 2 I's and 2 I + 1's texture map, coordinate, and rasterized colour")

(defbpreg COORD_S "0011 i:3 0" ((size 0 16) (bias 16 1) (cylinder 17 1) (line 18 1) (point 19 1))
  "Texture coordinate I's S: its texture's width less one, lines' and points' offsets on")
(defbpreg COORD_T "0011 i:3 1" ((size 0 16) (bias 16 1) (cylinder 17 1))
  "Texture coordinate I's T: its texture's height less one")

(defbpreg Z_MODE #x40 ((test 0 1) (func 1 3) (update 4 1))
  "The depth test, and whether it writes")
(defbpreg BLEND_MODE #x41 ((blend 0 1) (logic 1 1) (dither 2 1) (color 3 1) (alpha 4 1) (dst 5 3) (src 8 3)
                           (subtract 11 1) (op 12 4))
  "Blending or a logic operation, dithering, the colour and alpha updates")
(defbpreg DST_ALPHA #x42 ((alpha 0 8) (on 8 1) (yuv 10 2))
  "A constant alpha written in place of the pixel's; which plane a Y8, U8 or V8 EFB holds")
(defbpreg PE_CONTROL #x43 ((format 0 3) (zformat 3 3) (early 6 1))
  "The EFB's pixel format, the depth's, the depth test before the texture")
(defbpreg FIELD_MASK #x44 ((odd 0 1) (even 1 1))
  "The fields drawn")
(defbpreg DRAW_DONE #x45 ()
  "The pixel engine's finish, raised when what came before is drawn (at once here)"
  (set-reg finish (wrap 32 (+ (reg finish) 1))))
(defbpreg TOKEN #x47 ((id 0 16))
  "The pixel engine's token"
  (set-reg token id))
(defbpreg TOKEN_INT #x48 ((id 0 16))
  "The pixel engine's token, with its interrupt"
  (set-reg token id)
  (set-reg token-int (wrap 32 (+ (reg token-int) 1))))

(defbpreg COPY_FROM #x49 ((x 0 10) (y 10 10))
  "A copy's first pixel")
(defbpreg COPY_SIZE #x4A ((w 0 10) (h 10 10))
  "A copy's width and height, less one")
(defbpreg COPY_TO #x4B ((address 0 24))
  "A copy's destination, in 32-byte units")
(defbpreg COPY_STRIDE #x4D ((stride 0 10))
  "A copy's line, or its row of tiles, in 32-byte units")
(defbpreg COPY_SCALE #x4E ((y 0 9))
  "A display copy's vertical scale, 256 / Y")
(defbpreg CLEAR_AR #x4F ((red 0 8) (alpha 8 8))
  "The clear's red and alpha")
(defbpreg CLEAR_GB #x50 ((blue 0 8) (green 8 8))
  "The clear's green and blue")
(defbpreg CLEAR_Z #x51 ((z 0 24))
  "The clear's depth")
(defbpreg COPY #x52 ((clamp-top 0 1) (clamp-bottom 1 1) (format-high 3 1) (format 4 3) (gamma 7 2) (half 9 1)
                     (scale 10 1) (clear 11 1) (field 12 2) (xfb 14 1) (intensity 15 1) (auto 16 1))
  "Copies the EFB to a texture or the external frame buffer"
  (gx-copy cpu))
(defbpreg COPY_FILTER_0 #x53 ((c0 0 6) (c1 6 6) (c2 12 6) (c3 18 6))
  "The copy's vertical filter: coefficients 0-3")
(defbpreg COPY_FILTER_1 #x54 ((c4 0 6) (c5 6 6) (c6 12 6))
  "The copy's vertical filter: coefficients 4-6")
(defbpreg BOX (#x55 #x56) ((first 0 10) (last 10 10))
  "The bounding box of what is drawn, set: kept, no drawing here widens it")
(defbpreg SCISSOR_OFFSET #x59 ((x 0 10) (y 10 10))
  "What the screen's coordinates lose, plus 342 and halved")

(defbpreg PRELOAD_FROM #x60 ((address 0 24))
  "A texture loaded ahead: its address in 32-byte units")
(defbpreg PRELOAD_EVEN #x61 ((line 0 15))
  "A texture loaded ahead: the texture memory's line for its even levels")
(defbpreg PRELOAD_ODD #x62 ((line 0 15))
  "A texture loaded ahead: the texture memory's line for its odd levels")
(defbpreg TLUT_FROM #x64 ((address 0 24))
  "A TLUT load's address in 32-byte units")
(defbpreg TLUT_LOAD #x65 ((at 0 10) (lines 10 11))
  "Loads a TLUT: AT its place in the texture memory's upper half in 512-byte units, LINES of 32 bytes"
  (gx-tlut-load cpu at lines))
(defbpreg TEX_INVALIDATE #x66 ((at 0 9) (size 9 4))
  "The texture cache's lines dropped: it is no state here, texels are read from memory")
(defbpreg FIELD_MODE #x68 ((half 0 1))
  "The textures' level of detail for half vertical aspect")

;; texture maps 0-3 at 80h, 4-7 at A0h: H the map's bit 2, I its bits 0-1
(defbpreg TEX_MODE_0 "10 h:1 000 i:2" ((wrap-s 0 2) (wrap-t 2 2) (mag 4 1) (mip 5 2) (min 7 1) (edge 8 1) (bias 9 8)
                                       (aniso 19 2) (clamp 21 1))
  "A texture map's wrap modes, filters and level of detail bias")
(defbpreg TEX_MODE_1 "10 h:1 001 i:2" ((min-lod 0 8) (max-lod 8 8))
  "A texture map's least and greatest level of detail, in sixteenths")
(defbpreg TEX_IMAGE_0 "10 h:1 010 i:2" ((width 0 10) (height 10 10) (format 20 4))
  "A texture map's width and height, less one, and format")
(defbpreg TEX_IMAGE_1 "10 h:1 011 i:2" ((line 0 15) (width 15 3) (height 18 3) (manual 21 1))
  "A texture map's cache for the even levels")
(defbpreg TEX_IMAGE_2 "10 h:1 100 i:2" ((line 0 15) (width 15 3) (height 18 3))
  "A texture map's cache for the odd levels")
(defbpreg TEX_IMAGE_3 "10 h:1 101 i:2" ((address 0 24))
  "A texture map's address in 32-byte units")
(defbpreg TEX_TLUT "10 h:1 110 i:2" ((at 0 10) (format 10 2))
  "A texture map's TLUT: its place in the texture memory's upper half in 512-byte units, and format")

(defbpreg TEV_COLOR "110 i:4 0" ((d 0 4) (c 4 4) (b 8 4) (a 12 4) (bias 16 2) (subtract 18 1) (clamp 19 1) (scale 20 2)
                                 (dest 22 2))
  "TEV stage I's colour: D + ((1 - C) A + C B), or less it, the bias, the scale, the register it goes to")
(defbpreg TEV_ALPHA "110 i:4 1" ((ras-swap 0 2) (tex-swap 2 2) (d 4 3) (c 7 3) (b 10 3) (a 13 3) (bias 16 2)
                                 (subtract 18 1) (clamp 19 1) (scale 20 2) (dest 22 2))
  "TEV stage I's alpha, and the swap tables its two colours go through")

;; E0h-E7h write the TEV's registers, or with bit 23 set its constants, which are apart and take no mask
(definsn gx-bp TEV_REG_AR "11100 i:2 0 0 alpha:11 - red:11"
  (:doc "TEV register I's (PREV, C0-C2) first red and alpha")
  (gx-bp-store cpu (ldb (byte 8 24) insn) (ldb (byte 24 0) insn)))
(definsn gx-bp TEV_REG_GB "11100 i:2 1 0 green:11 - blue:11"
  (:doc "TEV register I's first green and blue")
  (gx-bp-store cpu (ldb (byte 8 24) insn) (ldb (byte 24 0) insn)))
(definsn gx-bp TEV_KONST_AR "11100 i:2 0 1 --- alpha:8 ---- red:8"
  (:doc "TEV constant I's red and alpha")
  (set-reg kreg (* 2 i) (ldb (byte 24 0) insn))
  (set-reg bp-mask #xFFFFFF))
(definsn gx-bp TEV_KONST_GB "11100 i:2 1 1 --- green:8 ---- blue:8"
  (:doc "TEV constant I's green and blue")
  (set-reg kreg (+ (* 2 i) 1) (ldb (byte 24 0) insn))
  (set-reg bp-mask #xFFFFFF))

(defbpreg FOG_RANGE #xE8 ((center 0 10) (on 10 1))
  "Fog's correction by the distance from the screen's middle column")
(defbpreg FOG_RANGE_K (#xE9 #xEA #xEB #xEC #xED) ((k0 0 12) (k1 12 12))
  "The correction's factors, two to a register")
(defbpreg FOG_A #xEE ((mantissa 0 11) (exponent 11 8) (sign 19 1))
  "Fog's A, a float's upper 20 bits")
(defbpreg FOG_B #xEF ((magnitude 0 24))
  "Fog's B: its magnitude")
(defbpreg FOG_B_SHIFT #xF0 ((shift 0 5))
  "Fog's B: its shift")
(defbpreg FOG_C #xF1 ((mantissa 0 11) (exponent 11 8) (sign 19 1) (projection 20 1) (type 21 3))
  "Fog's C, the projection and the kind of fog, 0 none")
(defbpreg FOG_COLOR #xF2 ((blue 0 8) (green 8 8) (red 16 8))
  "Fog's colour")
(defbpreg ALPHA_TEST #xF3 ((ref0 0 8) (ref1 8 8) (func0 16 3) (func1 19 3) (logic 22 2))
  "The alpha test: two comparisons and how they join")
(defbpreg Z_TEXTURE_BIAS #xF4 ((bias 0 24))
  "What a depth texture adds")
(defbpreg Z_TEXTURE #xF5 ((format 0 2) (op 2 2))
  "A depth texture's format, and whether it replaces the depth or adds to it")

;; two registers a swap table, and one for each two stages, whose constants lie alike in both: no field of the address
;; counts them from F6h on
(defbpreg TEV_K_RG (#xF6 #xF8 #xFA #xFC) ((red 0 2) (green 2 2) (color0 4 5) (alpha0 9 5) (color1 14 5) (alpha1 19 5))
  "A swap table's red and green; two stages' constant colour and alpha")
(defbpreg TEV_K_BA (#xF7 #xF9 #xFB #xFD) ((blue 0 2) (alpha 2 2) (color0 4 5) (alpha0 9 5) (color1 14 5) (alpha1 19 5))
  "A swap table's blue and alpha; two stages' constant colour and alpha")

(defun gx-bp-unassigned (g w)
  "a BP register no source describes: kept as every other"
  (declare (type flipper g) (type u32 w))
  (gx-bp-store g (ldb (byte 8 24) w) (ldb (byte 24 0) w))
  nil)

;; one part, the whole word, puts the semantics in line: the many registers that only store share their code
(define-executor gx-bp-put gx-bp :illegal gx-bp-unassigned :parts ((w 32)))

;;; ---- CP: what a vertex holds and where its arrays are ------------------------------------------------

(defcpreg CP_MATRIX_A #x30 ((position 0 6) (tex0 6 6) (tex1 12 6) (tex2 18 6) (tex3 24 6))
  "The matrices' rows, a quarter: the position's and texture coordinates 0-3's (vertices here take the XF's, 1018h)")
(defcpreg CP_MATRIX_B #x40 ((tex4 0 6) (tex5 6 6) (tex6 12 6) (tex7 18 6))
  "The matrices' rows, a quarter: texture coordinates 4-7's (vertices here take the XF's, 1019h)")
(defcpreg VCD_LOW #x50 ((position-matrix 0 1) (tex-matrix 1 8) (position 9 2) (normal 11 2) (color0 13 2) (color1 15 2))
  "The vertex's matrix indices (1 there); its attributes: 0 absent, 1 whole, 2 and 3 an 8 and a 16-bit index")
(defcpreg VCD_HIGH #x60 ((tex0 0 2) (tex1 2 2) (tex2 4 2) (tex3 6 2) (tex4 8 2) (tex5 10 2) (tex6 12 2) (tex7 14 2))
  "The vertex's texture coordinates, as VCD_LOW's attributes")
(defcpreg VAT_A "01110 i:3" ((position-count 0 1) (position-type 1 3) (position-shift 4 5) (normal-count 9 1)
                             (normal-type 10 3) (color0-count 13 1) (color0-type 14 3) (color1-count 17 1)
                             (color1-type 18 3) (tex0 21 9) (byte-shift 30 1) (normal-index3 31 1))
  "Vertex format I: counts, types and shifts. TEX0 is a count (1 bit), a type (3) and a shift (5)")
(defcpreg VAT_B "10000 i:3" ((tex1 0 9) (tex2 9 9) (tex3 18 9) (tex4-low 27 4) (cache 31 1))
  "Vertex format I: texture coordinates 1-3, and 4's count and type")
(defcpreg VAT_C "10010 i:3" ((tex4-shift 0 5) (tex5 5 9) (tex6 14 9) (tex7 23 9))
  "Vertex format I: texture coordinate 4's shift, and 5-7")
(defcpreg ARRAY_BASE "1010 i:4" ((address 0 32))
  "Array I's address: 0 positions, 1 normals, 2 3 colours, 4-11 texture coordinates, 12-15 LOAD_INDX_A-D's")
(defcpreg ARRAY_STRIDE "1011 i:4" ((stride 0 8))
  "The bytes from one element of array I to the next")

(defun gx-cp-unassigned (g addr v)
  "a CP register no source describes: kept as every other"
  (declare (type flipper g) (type u8 addr) (type u32 v))
  (setf (aref (fl-cp g) addr) v)
  nil)

(define-executor gx-cp-put gx-cp :illegal gx-cp-unassigned :parts ((addr 8) (value 32)))

;;; ---- XF: the matrices, the lights, the viewport, the channels, the texture coordinate generators ------

(definsn gx-xf XF_MEMORY "00000 a:11 v:32"
  (:doc "A word of the XF's memory: position and texture matrices from 000h, normal 400h, post 500h, lights 600h")
  (set-reg xf a v))

(defxfreg CLIP_DISABLE #x1005 ((detect 0 1) (reject 1 1) (accelerate 2 1))
  "Steps of the clipping turned off")
(defxfreg VERTEX_SPECS #x1008 ((colors 0 2) (normals 2 2) (textures 4 4))
  "What the CP sends of a vertex")
(defxfreg CHANNELS #x1009 ((count 0 2))
  "The colour channels in use")
(defxfreg AMBIENT "0001000000001 01 i:1" ((color 0 32))
  "Channel I's ambient colour, #xRRGGBBAA")
(defxfreg MATERIAL "0001000000001 10 i:1" ((color 0 32))
  "Channel I's material colour, #xRRGGBBAA")
(defxfreg CHANNEL_COLOR "0001000000001 11 i:1" ((vertex 0 1) (light 1 1) (lights-low 2 4) (ambient-vertex 6 1)
                                                (diffuse 7 2) (attenuate 9 2) (lights-high 11 4))
  "Channel I's colour: the material from the vertex, lighting")
(defxfreg CHANNEL_ALPHA "0001000000010 00 i:1" ((vertex 0 1) (light 1 1) (lights-low 2 4) (ambient-vertex 6 1)
                                                (diffuse 7 2) (attenuate 9 2) (lights-high 11 4))
  "Channel I's alpha: the material from the vertex, lighting")
(defxfreg DUAL_TEXTURE #x1012 ((on 0 1))
  "The second transform of the texture coordinates (POST_TEXTURE)")
(defxfreg XF_MATRIX_A #x1018 ((position 0 6) (tex0 6 6) (tex1 12 6) (tex2 18 6) (tex3 24 6))
  "The matrices' rows, a quarter: the position's and texture coordinates 0-3's")
(defxfreg XF_MATRIX_B #x1019 ((tex4 0 6) (tex5 6 6) (tex6 12 6) (tex7 18 6))
  "The matrices' rows, a quarter: texture coordinates 4-7's")
(defxfreg VIEWPORT (#x101A #x101B #x101C #x101D #x101E #x101F) ((value 0 32))
  "The viewport, floats: the scale of x, y, z, then their offset")
(defxfreg PROJECTION (#x1020 #x1021 #x1022 #x1023 #x1024 #x1025) ((value 0 32))
  "The projection's six terms, floats")
(defxfreg PROJECTION_TYPE #x1026 ((orthographic 0 1))
  "The projection's kind")
(defxfreg TEXGENS #x103F ((count 0 4))
  "The texture coordinates made")
(defxfreg TEXGEN "0001000001000 i:3" ((stq 1 1) (abc1 2 1) (kind 4 3) (row 7 5) (emboss-from 12 3) (emboss-light 15 3))
  "Texture coordinate I: three terms or two, its input's form, how it is made and from what")
(defxfreg POST_TEXTURE "0001000001010 i:3" ((row 0 6) (normalize 8 1))
  "Texture coordinate I's second matrix, and whether it is normalized first")

(defun gx-xf-unassigned (g addr v)
  "an XF register no source describes: kept as every other; past them there is nothing"
  (declare (type flipper g) (type (unsigned-byte 16) addr) (type u32 v))
  (when (and (>= addr #x1000) (< addr (+ #x1000 +xr-count+))) (setf (aref (fl-xr g) (- addr #x1000)) v))
  nil)

(define-executor gx-xf-put gx-xf :illegal gx-xf-unassigned :parts ((addr 16) (value 32)))
