;;;; mtl.lisp - the Metal present (XSPE_GPU=mtl): src/isa/mtl's commands, with QuartzCore's nextDrawable, host-only.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; docs/hostisa.md. Metal is an ISA of src/isa (src/isa/mtl, its waits in wait.lisp); CAMetalLayer's nextDrawable
;;;; is QuartzCore's and blocks up to a second for a free drawable (maximumDrawableCount, 3 by default), unless
;;;; allowsNextDrawableTimeout. Declared only: Apple-only, compiled nowhere here.

(in-package :isel)

(defhostisa metal
  :api :mtl
  :row ("XSPE_GPU" "mtl")
  :clock :monotonic
  :presents t
  :resources ((layer :surface) (drawable :slots 3) (queue :queue))
  ;; presentDrawable:atTime: aims at a host time; addPresentedHandler's presentedTime the stamp
  :sources ((presented :kind :periodic :latch-real 1000000 :latch-real-verified nil))
  :scanout (:source presented :complete "presented-handler" :issue ("next-drawable" "commit" "presentDrawable:atTime:")))

(defhostcmd metal next-drawable :kind :sync :on :display :writes (layer) :gives drawable)
(defhostcmd metal presented-handler :kind :wait :takes shown :on :vblank)
;; MTLCommandBuffer commit: the queue is handed the frame's commands; the layer
;; reports when it was shown through presented-handler above.
(defhostcmd metal commit :kind :issue :writes (queue))
;; presentDrawable:atTime: hands the drawable to the layer at a host time.
(defhostcmd metal |presentDrawable:atTime:| :kind :issue :reads (drawable))
