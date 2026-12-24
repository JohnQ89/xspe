;;;; mem.lisp - 3DO 32-bit memory map, cycle clock and ARM60 (XSPE_A32_BUS) bus callbacks.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#1259): this machine's bus, its regions tested in code. Wanted: DEFBUSMAP.
;;;;
;;;; The ARM60 runs big-endian [3DOKIT]: a word's first byte is its most significant
;;;; one, in memory and in the ASICs' registers. LDR from an address off a word
;;;; boundary rotates as the a32 model does (little-endian form) *(unverified)*.
;;;;
;;;; 3DO physical address map:
;;;;   $00000000-$001FFFFF  2 MiB DRAM (boot ROM overlay when *ROM-OVERLAY* = 1)
;;;;   $00200000-$002FFFFF  1 MiB VRAM
;;;;   $03000000-$030FFFFF  1 MiB BIOS ROM1
;;;;   $03140000-$0315FFFF  32 KiB NVRAM (byte on 4-byte word stride)
;;;;   $03300000-$033FFFFF  MADAM ASIC registers
;;;;   $03400000-$034FFFFF  CLIO ASIC registers

(in-package :sys.threedo)

(defun td-cycles (n)
  "advance the 12.5 MHz ARM60 clock by N cycles, stepping CLIO timers and scanlines"
  (declare (type u32 n))
  (setq *cycles* (wrap 64 (+ *cycles* n)))
  (clio-tick n)
  (let ((lc (+ *line-cycle* n)))
    (declare (type u32 lc))
    (loop while (>= lc +cycles-per-line+) do
      (setq lc (- lc +cycles-per-line+))
      (let ((next (+ *scanline* 1)))
        (declare (type u16 next))
        (cond
          ((= next +active-lines+)
           (setq *scanline* next)
           (clio-raise-int0 +int0-v0+))
          ((>= next +lines-per-frame+)
           (setq *scanline* 0
                 *frames* (wrap 64 (+ *frames* 1))
                 *frame-done* 1)
           (vdl-render-frame)
           (td-frame)
           (clio-raise-int0 +int0-v1+))
          (t
           (setq *scanline* next)))))
    (setq *line-cycle* lc))
  nil)

(defun td-peek8 (a)
  "side-effect-free 8-bit read from 3DO physical address A"
  (declare (type u32 a))
  (cond
    ((and (< a *rom-size*) (= *rom-overlay* 1))
     (mem-read 8 (+ +rom+ a)))
    ((< a +dram-size+)
     (mem-read 8 (+ +dram+ a)))
    ((and (>= a #x00200000) (< a #x00300000))
     (mem-read 8 (+ +vram+ (- a #x00200000))))
    ((and (>= a #x03000000) (< a (+ #x03000000 *rom-size*)))
     (mem-read 8 (+ +rom+ (- a #x03000000))))
    ((and (>= a #x03140000) (< a #x03160000))
     (mem-read 8 (+ +nvram+ (ash (- a #x03140000) -2))))
    (t 0)))

(defun td-peek32 (a)
  "side-effect-free big-endian 32-bit read from 3DO physical address A"
  (declare (type u32 a))
  (let ((al (logand a #xFFFFFFFC)))
    (declare (type u32 al))
    (cond
      ((and (>= al #x03300000) (< al #x03400000))
       (madam-read32 (- al #x03300000)))
      ((and (>= al #x03400000) (< al #x03500000))
       (clio-read32 (- al #x03400000)))
      (t
       (logior (ash (td-peek8 al) 24)
               (ash (td-peek8 (+ al 1)) 16)
               (ash (td-peek8 (+ al 2)) 8)
               (td-peek8 (+ al 3)))))))

(defun td-read8 (a)
  (declare (type u32 a))
  (cond
    ((and (< a *rom-size*) (= *rom-overlay* 1))
     (mem-read 8 (+ +rom+ a)))
    ((< a +dram-size+)
     (mem-read 8 (+ +dram+ a)))
    ((and (>= a #x00200000) (< a #x00300000))
     (mem-read 8 (+ +vram+ (- a #x00200000))))
    ((and (>= a #x03000000) (< a (+ #x03000000 *rom-size*)))
     (mem-read 8 (+ +rom+ (- a #x03000000))))
    ((and (>= a #x03140000) (< a #x03160000))
     (mem-read 8 (+ +nvram+ (ash (- a #x03140000) -2))))
    ((and (>= a #x03300000) (< a #x03400000))
     (logand (ash (madam-read32 (- a #x03300000)) (- (* 8 (- 3 (logand a 3))))) #xFF))
    ((and (>= a #x03400000) (< a #x03500000))
     (logand (ash (clio-read32 (- a #x03400000)) (- (* 8 (- 3 (logand a 3))))) #xFF))
    (t
     (setq *unmapped* (wrap 32 (+ *unmapped* 1)))
     0)))

(defun td-read16 (a)
  (declare (type u32 a))
  (let ((al (logand a #xFFFFFFFE)))
    (declare (type u32 al))
    (logior (ash (td-read8 al) 8)
            (td-read8 (+ al 1)))))

(defun td-read32 (a)
  (declare (type u32 a))
  (let ((al (logand a #xFFFFFFFC)))
    (declare (type u32 al))
    (cond
      ((and (< (+ al 3) *rom-size*) (= *rom-overlay* 1))
       (mem-read 32 (+ +rom+ al) :be))
      ((< (+ al 3) +dram-size+)
       (mem-read 32 (+ +dram+ al) :be))
      ((and (>= al #x00200000) (< (+ al 3) #x00300000))
       (mem-read 32 (+ +vram+ (- al #x00200000)) :be))
      ((and (>= al #x03000000) (< (+ al 3) (+ #x03000000 *rom-size*)))
       (mem-read 32 (+ +rom+ (- al #x03000000)) :be))
      ((and (>= al #x03140000) (< al #x03160000))
       (mem-read 8 (+ +nvram+ (ash (- al #x03140000) -2))))
      ((and (>= al #x03300000) (< al #x03400000))
       (madam-read32 (- al #x03300000)))
      ((and (>= al #x03400000) (< al #x03500000))
       (clio-read32 (- al #x03400000)))
      (t
       (setq *unmapped* (wrap 32 (+ *unmapped* 1)))
       0))))

(defun td-write8 (a v)
  (declare (type u32 a) (type u8 v))
  (cond
    ((< a +dram-size+)
     (mem-write 8 (+ +dram+ a) v))
    ((and (>= a #x00200000) (< a #x00300000))
     (mem-write 8 (+ +vram+ (- a #x00200000)) v))
    ((and (>= a #x03140000) (< a #x03160000))
     (mem-write 8 (+ +nvram+ (ash (- a #x03140000) -2)) v))
    ((and (>= a #x03300000) (< a #x03400000))
     (madam-write32 (- a #x03300000) v))
    ((and (>= a #x03400000) (< a #x03500000))
     (clio-write32 (- a #x03400000) v))
    (t
     (setq *unmapped* (wrap 32 (+ *unmapped* 1)))))
  nil)

(defun td-write16 (a v)
  (declare (type u32 a) (type u16 v))
  (let ((al (logand a #xFFFFFFFE)))
    (declare (type u32 al))
    (td-write8 al (logand (ash v -8) #xFF))
    (td-write8 (+ al 1) (logand v #xFF)))
  nil)

(defun td-write32 (a v)
  (declare (type u32 a v))
  (let ((al (logand a #xFFFFFFFC)))
    (declare (type u32 al))
    (cond
      ((< (+ al 3) +dram-size+)
       (mem-write 32 (+ +dram+ al) v :be))
      ((and (>= al #x00200000) (< (+ al 3) #x00300000))
       (mem-write 32 (+ +vram+ (- al #x00200000)) v :be))
      ((and (>= al #x03140000) (< al #x03160000))
       (mem-write 8 (+ +nvram+ (ash (- al #x03140000) -2)) (logand v #xFF)))
      ((and (>= al #x03300000) (< al #x03400000))
       (madam-write32 (- al #x03300000) v))
      ((and (>= al #x03400000) (< al #x03500000))
       (clio-write32 (- al #x03400000) v))
      (t
       (setq *unmapped* (wrap 32 (+ *unmapped* 1))))))
  nil)

;;; ---- ARM60 bus callbacks (src/isa/a32/bus.lisp) -------------------------------------

(defun arm-bus-read8 (a)
  (declare (type u32 a))
  (td-cycles +bus-clocks+)
  (td-read8 a))

(defun arm-bus-read16 (a)
  (declare (type u32 a))
  (td-cycles +bus-clocks+)
  (td-read16 a))

(defun arm-bus-read32 (a)
  (declare (type u32 a))
  (td-cycles +bus-clocks+)
  (td-read32 a))

(defun arm-bus-read64 (a)
  (declare (type u32 a))
  (td-cycles (* 2 +bus-clocks+))
  (logior (td-read32 a) (ash (td-read32 (wrap 32 (+ a 4))) 32)))

(defun arm-bus-write8 (a v)
  (declare (type u32 a) (type u8 v))
  (td-cycles +bus-clocks+)
  (td-write8 a v)
  nil)

(defun arm-bus-write16 (a v)
  (declare (type u32 a) (type u16 v))
  (td-cycles +bus-clocks+)
  (td-write16 a v)
  nil)

(defun arm-bus-write32 (a v)
  (declare (type u32 a v))
  (td-cycles +bus-clocks+)
  (td-write32 a v)
  nil)

(defun arm-bus-write64 (a v)
  (declare (type u32 a) (type u64 v))
  (td-cycles (* 2 +bus-clocks+))
  (td-write32 a (wrap 32 v))
  (td-write32 (wrap 32 (+ a 4)) (wrap 32 (ash v -32)))
  nil)
