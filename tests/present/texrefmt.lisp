;;;; texrefmt.lisp - synthetic surface format for the shared refusal accounting test.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(deftexfmt present-refusal-surface
  (:code #x1F2A0 :usage (:color) :props (:endian :little) :channels (r g b a))
  (32 (a 8 unorm) (r 8 unorm) (g 8 unorm) (b 8 unorm)))
