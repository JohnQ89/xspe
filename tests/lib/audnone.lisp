;;;; audnone.lisp - a build model with no audio device host (audio-none: XSPE_AUDIO_HOST=none), for lib_audout_none and lower_audnone.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :core)
(defmodel build :family build :role :build :features (:audio-none))
