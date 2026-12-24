;;;; audio.lisp - Sound of the Namco Z80 board: the WSG on 3.072 MHz (96 kHz of samples), 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.pacman)

(define-machine-sound pac-audio
  (:clock +cpu-hz+)
  (:chips (wsg namcowsg))
  (:frames 48000 :at wsg)
  (:full 8192)
  (:power-on (wsg-set-enable 0)))
