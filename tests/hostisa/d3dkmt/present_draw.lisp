;;;; present_draw.lisp - d3dkmt_nv_present_draw: the CPU draws a machine's pictures on XSPE_GPU=d3dkmt_nv.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded after tests/present/swdraw.lisp, which has drawn its pictures over a machine without an NVIDIA adapter.
;;;; They are drawn again with the reference card open, then with a chip that no channel is opened on. The card runs none of the clears and draws.

(in-package :present)

(defun check-card-idle ()
  (unless (= 0 *nv-clears* *nv-draws* *nv-dispatches*)
    (error "d3dkmt_nv_present_draw: the card ran a clear or a draw")))

(check-card-idle)
(present-close)
(hostisa.d3dkmt.nv:d3dkmt-nv-ref-enable)
(present-open 8 8 2)
(unless (= (present-nv-gpu) 1) (error "d3dkmt_nv_present_draw: the reference GPU did not open"))
(swdraw-run)
(check-card-idle)
;; a chip with no compute class (GB20x, sm120): no channel is opened, and the CPU still draws
(present-close)
(hostisa.d3dkmt.nv:d3dkmt-nv-ref-enable #x01B0 #x2C02)
(present-open 8 8 2)
(unless (= (present-nv-gpu) 0) (error "d3dkmt_nv_present_draw: a channel opened on sm120"))
(swdraw-run)
(check-card-idle)
;; the frame's end takes the picture to show, as every presenter's does (src/sys/nx/gpucomp.lisp): 0 is black
(present-frame-end *present* 0)
(present-close)
