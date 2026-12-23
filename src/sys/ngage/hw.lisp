;;;; hw.lisp - N-Gage LCD controller, keypad, timer and audio MMIO at FF000000h.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): a device's registers decoded by a case. Wanted: DEFDEVREG (src/core/devreg.lisp).

(in-package :sys.ngage)

(defconstant +lcd-fmt-rgb444+ 0)        ; 12-bit 0x0RGB little-endian halfwords (S60 native)
(defconstant +lcd-fmt-rgb565+ 1)        ; 16-bit R5G6B5 little-endian halfwords
(defconstant +lcd-fmt-xrgb8888+ 2)      ; 32-bit 0x00RRGGBB little-endian words

(declaim (type u32 *lcd-ctrl* *lcd-fb-addr* *lcd-vbl* *keypad-state*
               *audio-ctrl* *audio-rate* *audio-vol* *audio-samples*))

(defparameter *lcd-ctrl* 1)             ; bit0=enable, bits2..1=format (0=RGB444, 1=RGB565, 2=XRGB8888)
(defparameter *lcd-fb-addr* +vram-base+)
(defparameter *lcd-vbl* 0)
(defparameter *keypad-state* 0)
(defparameter *audio-ctrl* 0)
(defparameter *audio-rate* 16000)
(defparameter *audio-vol* 255)
(defparameter *audio-samples* 0)

(defun hw-reset ()
  (setq *lcd-ctrl* 1 *lcd-fb-addr* +vram-base+ *lcd-vbl* 0 *keypad-state* 0
        *audio-ctrl* 0 *audio-rate* 16000 *audio-vol* 255 *audio-samples* 0)
  nil)

(defun hw-tick-count ()
  "64 Hz Symbian tick counter derived from *now*."
  (wrap 32 (floor (* *now* 64) +cpu-hz+)))

(defun hw-read32 (off)
  (declare (type u32 off))
  (case (logand off #xFFC)
    (#x000 *lcd-ctrl*)
    (#x004 *lcd-fb-addr*)
    (#x008 +screen-w+)
    (#x00C +screen-h+)
    (#x010 *lcd-vbl*)
    (#x100 *keypad-state*)
    (#x200 (hw-tick-count))
    (#x300 *audio-ctrl*)
    (#x304 *audio-rate*)
    (#x308 *audio-vol*)
    (#x30C *audio-samples*)
    (#x400 +device-uid+)
    (t 0)))

(defun hw-write32 (off v)
  (declare (type u32 off v))
  (case (logand off #xFFC)
    (#x000 (setq *lcd-ctrl* (logand v 7)))
    (#x004 (setq *lcd-fb-addr* v))
    (#x300 (setq *audio-ctrl* v))
    (#x304 (when (> v 0) (setq *audio-rate* v)))
    (#x308 (setq *audio-vol* (logand v #xFF)))
    (#x30C (setq *audio-samples* (+ *audio-samples* v))))
  nil)
