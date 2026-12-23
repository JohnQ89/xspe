;;;; hw.lisp - MSM7201A MDP display, gamepad, timer, VIC IRQ, audio PCM and Adreno 130 MMIO.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): a device's registers decoded by a case. Wanted: DEFDEVREG (src/core/devreg.lisp).

(in-package :sys.zeebo)

(declaim (type u32 *mdp-ctrl* *mdp-fb-addr* *mdp-w* *mdp-h* *mdp-stride*
               *pad-state* *pad-stick* *vic-status* *vic-mask*
               *audio-ctrl* *audio-samples*
               *gles-clear-rgb565* *gles-viewport* *gles-draws*))

(defparameter *mdp-ctrl* 1)                  ; bit 0 = enable, bits 2..1 = fmt (0=RGB565, 1=XRGB8888)
(defparameter *mdp-fb-addr* +vram-base+)
(defparameter *mdp-w* +screen-w+)
(defparameter *mdp-h* +screen-h+)
(defparameter *mdp-stride* (* +screen-w+ 2))
(defparameter *pad-state* 0)                 ; active-high button bitmask
(defparameter *pad-stick* #x00800080)        ; centred X=128, Y=128
(defparameter *vic-status* 0)
(defparameter *vic-mask* 0)
(defparameter *audio-ctrl* #x00005622)       ; 22050 Hz PCM default
(defparameter *audio-samples* 0)
(defparameter *gles-clear-rgb565* 0)
(defparameter *gles-viewport* (logior +screen-w+ (ash +screen-h+ 16)))
(defparameter *gles-draws* 0)

(defun hw-reset ()
  (setq *mdp-ctrl* 1
        *mdp-fb-addr* +vram-base+
        *mdp-w* +screen-w+
        *mdp-h* +screen-h+
        *mdp-stride* (* +screen-w+ 2)
        *pad-state* 0
        *pad-stick* #x00800080
        *vic-status* 0
        *vic-mask* 0
        *audio-ctrl* #x00005622
        *audio-samples* 0
        *gles-clear-rgb565* 0
        *gles-viewport* (logior +screen-w+ (ash +screen-h+ 16))
        *gles-draws* 0)
  nil)

(defun hw-set-pad (buttons stick)
  (declare (type u32 buttons stick))
  (setq *pad-state* buttons *pad-stick* stick)
  nil)

(declaim (notinline zeebo-present-frame))

(defun hw-mmio-read32 (off)
  "Read 32-bit MMIO register at offset OFF from +MMIO-BASE+."
  (declare (type u32 off))
  (case (logand off #xFFFC)
    ;; MDP display controller
    (#x0000 *mdp-ctrl*)
    (#x0004 *mdp-fb-addr*)
    (#x0008 *mdp-w*)
    (#x000C *mdp-h*)
    (#x0010 *mdp-stride*)
    (#x0014 (wrap 32 *frames*))
    ;; Gamepad input
    (#x0020 *pad-state*)
    (#x0024 *pad-stick*)
    ;; Monotonic microsecond timer & frame counter
    (#x0030 (wrap 32 (zeebo-clock-usec)))
    (#x0034 (wrap 32 *frames*))
    ;; VIC interrupt controller
    (#x0040 *vic-status*)
    (#x0044 *vic-mask*)
    (#x0048 0)
    ;; Audio PCM
    (#x0050 *audio-ctrl*)
    (#x0054 *audio-samples*)
    ;; Adreno 130 / GLES 1.x identification & status
    (#x0060 #x01300000)                      ; Adreno 130 core ID
    (#x0064 0)                               ; idle / ready
    (#x0068 *gles-clear-rgb565*)
    (#x006C *gles-viewport*)
    (#x0070 *gles-draws*)
    (otherwise
     (setq *unmapped-reads* (+ *unmapped-reads* 1))
     0)))

(defun hw-mmio-write32 (off v)
  "Write 32-bit MMIO register V at offset OFF from +MMIO-BASE+."
  (declare (type u32 off v))
  (case (logand off #xFFFC)
    ;; MDP display controller
    (#x0000 (setq *mdp-ctrl* v))
    (#x0004 (setq *mdp-fb-addr* v))
    (#x0008 (setq *mdp-w* (max 1 (min 640 v))))
    (#x000C (setq *mdp-h* (max 1 (min 480 v))))
    (#x0010 (setq *mdp-stride* v))
    (#x0014
     (setq *frames* (+ *frames* 1) *vblanks* (+ *vblanks* 1)
           *vic-status* (logior *vic-status* 1))
     (zeebo-present-frame))
    ;; VIC interrupt controller
    (#x0044 (setq *vic-mask* v))
    (#x0048 (setq *vic-status* (logand *vic-status* (wrap 32 (lognot v)))))
    ;; Audio PCM
    (#x0050 (setq *audio-ctrl* v))
    (#x0054 (setq *audio-samples* (wrap 32 (+ *audio-samples* v))))
    ;; Adreno 130 / GLES 1.x control
    (#x0068 (setq *gles-clear-rgb565* (logand v #xFFFF)))
    (#x006C (setq *gles-viewport* v))
    (otherwise
     (setq *unmapped-writes* (+ *unmapped-writes* 1))))
  nil)
