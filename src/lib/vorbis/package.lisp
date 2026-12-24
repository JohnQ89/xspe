;;;; package.lisp - the LIB.VORBIS package: the Vorbis I decoder.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :lib.vorbis
  (:use :cl :core :lib)
  (:export #:vorbis-dec #:make-vorbis-dec #:vorbis-init #:vorbis-header #:vorbis-decode #:vorbis-restart
           #:vorbis-channels #:vorbis-rate #:vorbis-headers-done
           ;; a whole Ogg Vorbis stream (stream.lisp)
           #:vorbis-ogg #:make-vorbis-ogg #:vorbis-ogg-open #:vorbis-ogg-decode #:vog-ogg #:vog-dec
           #:vog-links #:vog-bad-packets
           #:+vorbis-ok+ #:+vorbis-s16+ #:+vorbis-f32+ #:+vorbis-end+
           #:+vorbis-e-state+ #:+vorbis-e-header+ #:+vorbis-e-version+ #:+vorbis-e-capacity+
           #:+vorbis-e-codebook+ #:+vorbis-e-time+ #:+vorbis-e-floor+ #:+vorbis-e-residue+
           #:+vorbis-e-mapping+ #:+vorbis-e-mode+ #:+vorbis-e-not-audio+ #:+vorbis-e-packet+
           #:+vorbis-e-buffer+ #:+vorbis-e-gap+ #:+vorbis-e-ogg+))
