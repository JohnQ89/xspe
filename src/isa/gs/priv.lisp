;;;; priv.lisp - the GS's privileged registers: the display circuits, CSR, IMR, SIGLBLID; the picture shown.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; [GSUM] "Privileged Registers", mapped at #x12000000 for the EE: each a
;;;; DEFINSN of the ISA GS-PRIV, whose word is the register's number (0-15 at
;;;; #x12000000 + 16 n, 16-31 at #x12001000 + 16 (n - 16)) above the 64-bit
;;;; value. A write stores the value, but for CSR's, whose event bits (0-4)
;;;; clear where 1 is written and whose RESET resets the GS; the other bits of
;;;; CSR are the GS's. A number with no register keeps what is written. The
;;;; fields are PCSX2's GSRegs.h's too [PCSX2]; those of SRFSH, SYNCH1 and
;;;; SYNCH2 have no source here.
;;;;
;;;; The picture: the read circuit 2 alone, circuit 1 alone, or circuit 1
;;;; over circuit 2 with the alpha MMOD chooses (circuit 1's pixels or
;;;; ALP), as the PCRTC merges them. Its size is DW + 1 over MAGH + 1 by DH
;;;; + 1 over MAGV + 1, in the lines of a frame.
;;;;
;;;; Interlaced frame mode (SMODE2 INT 1, FFMD 1): a field shows every
;;;; other line of the frame, and the circuits read the field's rows from
;;;; DBY on, one row a field line. CSR.FIELD tells the field shown (0 the
;;;; even field, 1 the odd field, whose lines lie one frame line lower):
;;;; the machine makes the picture of a field at the blank that ends it,
;;;; before GS-VSYNC changes the field (src/sys/ps2/run.lisp).
;;;; Field row Y is frame line 2Y + FIELD; the frame line of the other
;;;; field shows the same row (bob: a line doubled, not a black line).
;;;; GS-DISPLAY-ROW gives the row each line of the picture reads, and the
;;;; GPU's picture (src/sys/ps2/gsqueue.lisp, GSVK-PICTURE) takes the same two
;;;; facts, GS-DISPLAY-FIELD and GS-DISPLAY-HALVES. Without them each field
;;;; showed at the same place, and the picture moved one line up and down
;;;; at each field. Field mode (FFMD 0) and a progressive picture read row
;;;; Y for line Y. The display offsets DX/DY and the background colour are
;;;; not modelled.

(in-package :isa.gs)

(defconstant +gs-csr-signal+ #x1)
(defconstant +gs-csr-finish+ #x2)
(defconstant +gs-csr-vsint+ #x8)

(defun gs-priv-index (addr)
  "the register index of the privileged address ADDR (an offset from #x12000000)"
  (declare (type (unsigned-byte 32) addr))
  (if (< addr #x1000) (ldb (byte 4 4) addr) (+ 16 (ldb (byte 4 4) addr))))

;; (defprivreg NAME n fields doc [body]): privileged register N; the BODY in the place of the value's store
(defmacro defprivreg (name n fields doc &body body)
  `(definsn gs-priv ,name ,(format nil "~8,'0B ~A" n (fields-encoding 64 fields))
     (:doc ,doc)
     ,@(or body `((set-reg priv ,n (ldb (byte 64 0) insn))))))

(defprivreg PMODE 0 ((en1 0 1) (en2 1 1) (crtmd 2 3) (mmod 5 1) (amod 6 1) (slbg 7 1) (alp 8 8))
  "Which read circuits are on, and how they merge")
(defprivreg SMODE1 1 ((rc 0 3) (lc 3 7) (t1248 10 2) (slck 12 1) (cmod 13 2) (ex 15 1) (prst 16 1) (sint 17 1)
                      (xpck 18 1) (pck2 19 2) (spml 21 4) (gcont 25 1) (phs 26 1) (pvs 27 1) (pehs 28 1) (pevs 29 1)
                      (clksel 30 2) (nvck 32 1) (slck2 33 1) (vcksel 34 2) (vhp 36 1))
  "The video clock and its synchronization")
(defprivreg SMODE2 2 ((int 0 1) (ffmd 1 1) (dpms 2 2)) "Interlace, and whether a field reads every other line")
(defprivreg SRFSH 3 () "The local memory's refresh")
(defprivreg SYNCH1 4 () "The horizontal synchronization")
(defprivreg SYNCH2 5 () "The horizontal synchronization")
(defprivreg SYNCV 6 ((vfp 0 10) (vfpe 10 10) (vbp 20 12) (vbpe 32 10) (vdp 42 11) (vs 53 11))
  "The vertical synchronization")
(defprivreg DISPFB1 7 ((fbp 0 9) (fbw 9 6) (psm 15 5) (dbx 32 11) (dby 43 11))
  "Circuit 1's frame buffer: base (2048-word pages), width (64 pixels), format, the picture's corner in it")
(defprivreg DISPLAY1 8 ((dx 0 12) (dy 12 11) (magh 23 4) (magv 27 2) (dw 32 12) (dh 44 11))
  "Circuit 1's place on the screen, magnification and size (each less 1)")
(defprivreg DISPFB2 9 ((fbp 0 9) (fbw 9 6) (psm 15 5) (dbx 32 11) (dby 43 11)) "Circuit 2's frame buffer")
(defprivreg DISPLAY2 10 ((dx 0 12) (dy 12 11) (magh 23 4) (magv 27 2) (dw 32 12) (dh 44 11)) "Circuit 2's place")
(defprivreg EXTBUF 11 ((exbp 0 14) (exbw 14 6) (fbin 20 2) (wffmd 22 1) (emoda 23 2) (emodc 25 2) (wdx 32 11)
                       (wdy 43 11))
  "The feedback write's buffer")
(defprivreg EXTDATA 12 ((sx 0 12) (sy 12 11) (smph 23 4) (smpv 27 2) (ww 32 12) (wh 44 11))
  "The feedback write's rectangle")
(defprivreg EXTWRITE 13 ((write 0 1)) "The feedback write on")
(defprivreg BGCOLOR 14 ((r 0 8) (gg 8 8) (b 16 8)) "The background colour")
(defprivreg CSR 16 ((signal 0 1) (finish 1 1) (hsint 2 1) (vsint 3 1) (edwint 4 1) (flush 8 1) (reset 9 1)
                    (nfield 12 1) (field 13 1) (fifo 14 2) (rev 16 8) (id 24 8))
  "The events (write 1: clear) and the status; RESET. FLUSH has no effect here: no drawing is pending"
  (if (= reset 1)
      (gs-reset cpu)
      (set-reg priv 16 (logand (reg priv 16) (logxor (ldb (byte 5 0) insn) #xFFFFFFFFFFFFFFFF)))))
(defprivreg IMR 17 ((sigmsk 8 1) (finishmsk 9 1) (hsmsk 10 1) (vsmsk 11 1) (edwmsk 12 1)) "The events masked (1)")
(defprivreg BUSDIR 20 ((dir 0 1)) "The bus's direction: 1 local to host")
(defprivreg SIGLBLID 24 ((sigid 0 32) (lblid 32 32)) "The ids SIGNAL and LABEL write")

(defun gs-priv-unassigned (g n value)
  "a write of a number with no register: kept"
  (declare (type gsm g) (type (unsigned-byte 8) n) (type (unsigned-byte 64) value))
  (setf (aref (gsm-priv g) (logand n 31)) value)
  nil)

(define-executor gs-priv-put gs-priv :illegal gs-priv-unassigned :parts ((n 8) (value 64)))

(defun gs-priv-write (g addr value bits)
  "the EE writes BITS (32 or 64) of VALUE at ADDR (an offset from #x12000000; a 32-bit write
   at +4 is the register's upper half: of CSR, nothing)"
  (declare (type gsm g) (type (unsigned-byte 32) addr) (type (unsigned-byte 64) value) (type (unsigned-byte 8) bits))
  (let ((i (gs-priv-index addr)) (high (logbitp 2 addr)))
    (unless (and high (= i 16))
      (gs-priv-put g i (cond ((= bits 64) value)
                             (high (dpb value (byte 32 32) (aref (gsm-priv g) i)))
                             (t (dpb value (byte 32 0) (aref (gsm-priv g) i)))))))
  nil)

(defun gs-priv-read (g addr)
  "the value read at ADDR (an offset from #x12000000), 64 bits"
  (declare (type gsm g) (type (unsigned-byte 32) addr))
  (aref (gsm-priv g) (gs-priv-index addr)))

(defun gs-vsync (g)
  "a vertical blank begins: CSR.VSINT, the field changes"
  (declare (type gsm g))
  (let ((csr (gsm-csr g)))
    (setf (gsm-csr g) (logxor (logior csr +gs-csr-vsint+) #x2000)))
  nil)

(defun gs-interrupt-p (g)
  "is an event of CSR (SIGNAL FINISH HSINT VSINT EDWINT) pending and not masked by IMR"
  (declare (type gsm g))
  (/= (logand (gsm-csr g) (lognot (ldb (byte 5 8) (gsm-imr g))) #x1F) 0))

(defun gs-circuit (g)
  "the circuit read for the picture: 2 when EN2, else 1 when EN1, else 0"
  (declare (type gsm g))
  (let ((pmode (aref (gsm-priv g) 0)))
    (cond ((logbitp 1 pmode) 2) ((logbitp 0 pmode) 1) (t 0))))

(defun gs-display-size (g)
  "the picture's size: width in the low 16 bits, height above (0 when no circuit is on)"
  (declare (type gsm g))
  (let ((c (gs-circuit g)))
    (if (= c 0)
        0
        (let* ((disp (aref (gsm-priv g) (if (= c 2) 10 8)))
               (w (floor (+ 1 (gs-field DISPLAY1 dw disp)) (+ 1 (gs-field DISPLAY1 magh disp))))
               (h (floor (+ 1 (gs-field DISPLAY1 dh disp)) (+ 1 (gs-field DISPLAY1 magv disp)))))
          (logior (min w 2048) (ash (min h 2048) 16))))))

(defun gs-display-halves (g)
  "1 in interlaced frame mode (SMODE2 INT 1, FFMD 1), where a field's row is every other line of the
   picture; else 0"
  (declare (type gsm g))
  (let ((smode2 (aref (gsm-priv g) 2)))
    (if (and (logbitp 0 smode2) (logbitp 1 smode2)) 1 0)))

(defun gs-display-field (g)
  "the line of the picture the shown field's row 0 is on: CSR.FIELD (1 the odd field, one line lower)
   in interlaced frame mode, else 0"
  (declare (type gsm g))
  (if (= (gs-display-halves g) 1) (ldb (byte 1 13) (gsm-csr g)) 0))

(defun gs-display-row (g y)
  "the row of the circuits' buffers that line Y of the picture reads: field row (Y - FIELD) / 2 in
   interlaced frame mode (the line above the field's row 0 shows row 0), else Y"
  (declare (type gsm g) (type (unsigned-byte 32) y))
  (let ((r (- y (min y (gs-display-field g)))))
    (declare (type (unsigned-byte 32) r))
    (if (= (gs-display-halves g) 1) (ash r -1) r)))

(defun gs-circuit-pixel (g dispfb x y)
  "pixel (X, Y) of the picture of the circuit reading DISPFB, as A8B8G8R8"
  (declare (type gsm g) (type (unsigned-byte 64) dispfb) (type (unsigned-byte 32) x y))
  (let ((psm (gs-field DISPFB1 psm dispfb)))
    (gs-color32 psm (gs-read-pixel g psm (* 32 (gs-field DISPFB1 fbp dispfb)) (gs-field DISPFB1 fbw dispfb)
                                   (logand (+ (gs-field DISPFB1 dbx dispfb) x) 2047)
                                   (logand (+ (gs-field DISPFB1 dby dispfb) y) 2047)))))

(defun gs-display-pixel (g x y)
  "pixel (X, Y) of the picture shown, as A8B8G8R8"
  (declare (type gsm g) (type (unsigned-byte 32) x y))
  (let* ((pmode (aref (gsm-priv g) 0)) (en1 (logbitp 0 pmode)) (en2 (logbitp 1 pmode))
         (row (gs-display-row g y)))
    (cond ((and en1 en2)
           (let* ((c1 (gs-circuit-pixel g (aref (gsm-priv g) 7) x row))
                  (c2 (gs-circuit-pixel g (aref (gsm-priv g) 9) x row))
                  (a (satu 8 (* 2 (if (logbitp 5 pmode) (gs-field PMODE alp pmode) (ldb (byte 8 24) c1)))))
                  (out 0))
             (declare (type (unsigned-byte 32) out))
             (dotimes (k 3)
               (let ((sh (* 8 k)))
                 (setq out (logior out (ash (floor (+ (* a (ldb (byte 8 sh) c1)) (* (- 255 a) (ldb (byte 8 sh) c2))) 255)
                                            sh)))))
             out))
          (en2 (gs-circuit-pixel g (aref (gsm-priv g) 9) x row))
          (en1 (gs-circuit-pixel g (aref (gsm-priv g) 7) x row))
          (t 0))))
