;;;; bands.lisp - --check-bands (src/sys/nds/bands.lisp) on frames whose memories change between their lines.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; No CPU runs: the test writes as the ARM9 does and calls each line's HBlank itself. For each frame: the bands, the
;;;; draws, and the pixels that differ from the processor's. The frames, in order: nothing changes; the backdrop's
;;;; colour at line 50; a bank that is shown (display mode 2) at line 10 and one that nothing reads at line 20; a
;;;; register that is a value (the master brightness's factor) at line 30 and one that chooses the code (its mode) at 60;
;;;; the shown bank taken away at line 100 and given back; a capture into bank B, then bank B shown; the main memory
;;;; display, filled as it goes; a write past the marks at line 40, which the comparison has to find. Then OAM at
;;;; line 70; a write at line 20 to a bank that is shown only from line 80 on, which waits until then; the palettes by
;;;; DMA at line 90 and, in a bank that is the ARM7's until line 60, a write by the ARM7; the map of a shown background,
;;;; and at the frame's end a tile of an object that is shown; a capture 64 lines further down in the bank that is
;;;; shown, so that lines 64 and 128 read what lines 0 and 64 captured, and the same read as the capture's source B; a
;;;; state loaded, after which all is copied.

(in-package :sys.nds)

(declaim (type u32 *t-line* *t-case*) (type u64 *t-bad*))
(defvar *t-line* 0)
(defvar *t-case* 0)
(defvar *t-bad* 0)

(defun t-writes ()
  "what the frame's case writes after line *T-LINE*'s HBlank, so for the next line"
  (let ((l *t-line*))
    (declare (type u32 l))
    (case *t-case*
      (1 (when (= l 49) (bus-write 16 #x05000000 #x001F)))
      (2 (when (= l 9) (bus-write 16 (+ #x06800000 (* 2 256 100)) #x03E0))
         (when (= l 19) (bus-write 16 #x06840000 #x7FFF)))
      (3 (when (= l 29) (bus-write 16 #x0400006C #x4005))
         (when (= l 59) (bus-write 16 #x0400006C #x8005)))
      (4 (when (= l 99) (bus-write 8 #x04000240 #x00))
         (when (= l 149) (bus-write 8 #x04000240 #x80)))
      (7 (dotimes (i 128) (bus-write 32 #x04000068 (wrap 32 (* #x00210021 (logand (+ l i) 31))))))
      (8 (when (= l 39) (mem-write 16 +pal-base+ #x7C00 :le)))
      (9 (when (= l 69) (bus-write 16 #x07000000 #x0200)))
      (10 (when (= l 19) (bus-write 16 (+ #x06840000 (* 2 256 100)) #x03E0))
          (when (= l 79) (bus-write 32 #x04000000 #x000A0000)))
      (11 (when (= l 89) (dma-write 16 #x05000000 #x7FE0))
          (when (= l 29) (bus7-write 16 (+ #x06000000 (* 2 256 100)) #x7C1F))
          (when (= l 59) (bus-write 8 #x04000242 #x80)))
      (12 (when (= l 99) (bus-write 16 (+ #x06000000 #x800 (* 64 13)) 1))
          (when (= l 149) (bus-write 32 #x06400020 #x11111111)))
      (t nil)))
  nil)

(defun t-frame (k)
  (declare (type u32 k))
  (setq *t-case* k)
  (when (= k 7) (setq *t-line* 0) (t-writes))            ; the display FIFO's line 0 comes before its HBlank
  (dotimes (l 263)
    (nds-gpu-line l)
    (setq *t-line* l)
    (when (< l 191) (t-writes))
    (when (= l 192)
      (nds-gpu-vblank)
      (say 0 "frame " (udec k) ": bands " (udec *bands-in-frame*) ", draws " (udec *draws-in-frame*) ", differ "
           (udec (- *bands-bad-pixels* *t-bad*)))
      (setq *t-bad* *bands-bad-pixels*)))
  nil)

(define-entry main "main" ()
  (board-power-on)
  (nds-gpu-reset)
  (setq *opt-bands* 1)
  (bus-write 16 #x04000304 #x820F)
  (bus-write 8 #x04000240 #x80)                           ; banks A, B and C in the LCDC space
  (bus-write 8 #x04000241 #x80)
  (bus-write 8 #x04000242 #x80)
  (dotimes (i 24576) (bus-write 32 (+ #x06800000 (* 4 i)) (wrap 32 (* i #x00410083))))
  (bus-write 16 #x05000000 #x7C1F)
  (bus-write 32 #x04000000 #x00010000)                    ; engine A: its graphics, no layer: the backdrop
  (t-frame 0)
  (t-frame 1)
  (bus-write 32 #x04000000 #x00020000)                    ; bank A shown
  (t-frame 2)
  (t-frame 3)
  (bus-write 16 #x0400006C 0)
  (t-frame 4)
  (bus-write 32 #x04000064 #x80310010)                    ; the graphics into bank B, 256 x 192
  (bus-write 32 #x04000000 #x00010000)
  (t-frame 5)                                             ; a capture begins with a frame
  (t-frame 5)
  (bus-write 32 #x04000000 #x00060000)                    ; bank B shown
  (t-frame 6)
  (bus-write 32 #x04000000 #x00030000)                    ; the main memory display
  (t-frame 7)
  (bus-write 32 #x04000000 #x00010000)
  (t-frame 8)
  (bus-write 16 #x05000000 #x7C1F)                        ; marked again
  (t-frame 9)
  (bus-write 32 #x04000000 #x00020000)                    ; bank A shown, C from line 80
  (t-frame 10)
  (bus-write 8 #x04000242 #x82)                           ; bank C the ARM7's until line 60; then it is shown
  (bus-write 32 #x04000000 #x000A0000)
  (t-frame 11)
  ;; bank A the backgrounds', bank E the objects': background 0 of 16 colours, tile 1 all colour 1; object 0 at 8, 160
  (bus-write 8 #x04000240 #x81)
  (bus-write 8 #x04000244 #x82)
  (dotimes (i 1024) (bus-write 16 (+ #x06000800 (* 2 i)) 0))
  (dotimes (i 8) (bus-write 32 (+ #x06000000 (* 4 i)) 0) (bus-write 32 (+ #x06000020 (* 4 i)) #x11111111))
  (dotimes (i 16) (bus-write 32 (+ #x06400000 (* 4 i)) 0))
  (dotimes (i 128) (bus-write 16 (+ #x07000000 (* 8 i)) #x0200))
  (bus-write 16 #x07000000 160)
  (bus-write 16 #x07000002 8)
  (bus-write 16 #x07000004 1)
  (bus-write 16 #x05000002 #x03E0)
  (bus-write 16 #x05000202 #x001F)
  (bus-write 16 #x04000008 #x0100)
  (bus-write 32 #x04000000 #x00011110)
  (t-frame 12)
  (bus-write 8 #x04000240 #x80)
  (bus-write 32 #x04000064 #x80350010)                    ; the graphics into bank B from 8000h on, bank B shown
  (bus-write 32 #x04000000 #x00060000)
  (t-frame 13)                                            ; a capture begins with a frame
  (bus-write 32 #x04000064 #x80350010)
  (t-frame 13)
  (bus-write 32 #x04000064 #xC0350810)                    ; the graphics blended with bank B, which is not shown
  (bus-write 32 #x04000000 #x00050000)
  (t-frame 14)
  (bus-write 32 #x04000064 #xC0350810)
  (t-frame 14)
  (bus-write 32 #x04000000 #x00010000)
  (t-frame 15)
  (mem-write 16 +pal-base+ #x001F :le)                    ; other memories, as a state's: no writer has marked them
  (board-loaded)
  (t-frame 15)
  (bands-say))

#-ctil (main)
