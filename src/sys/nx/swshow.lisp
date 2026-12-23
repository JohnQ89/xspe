;;;; swshow.lisp - a Switch display buffer shown from the software rasterizer's surface (XSPE_PRESENT_SWRASTER).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The rasterizer (src/present/swraster.lisp) knows a target by its GPU address, and the display service names its
;;;; buffer by the CPU address: the surface shown is the one whose GPU address the GMMU maps to that buffer, the
;;;; last used where several do (as RTCACHE-FIND-FOR-CPU, src/core/gfx/rtcache.lisp, does for the other presenters).
;;;; Loaded after gpucomp.lisp, whose MX-SHOW-BUFFER this one replaces, by the Switch and the Switch 2.

(in-package :dev.gpu.nvgpu)

(declaim (type u32 *nxsw-flips* *nxsw-shown-guest*))
(defparameter *nxsw-flips* 0)
(defparameter *nxsw-shown-guest* 0)

(defun nxsw-surface-at (cpu-addr)
  "The GPU address of the last used colour surface that is mapped to CPU-ADDR, or 0 when none is."
  (declare (type (unsigned-byte 64) cpu-addr))
  (let ((want (ldb (byte 39 0) cpu-addr)) (found 0) (stamp 0))
    (declare (type (unsigned-byte 64) want found) (type (unsigned-byte 32) stamp))
    (dotimes (i present::+sw-surfaces+)
      (when (and (= (aref present::*sw-sf-used* i) 1) (= (aref present::*sw-sf-depth* i) 0))
        (let ((gva (aref present::*sw-sf-address* i)) (at (aref present::*sw-sf-stamp* i)))
          (declare (type (unsigned-byte 64) gva) (type (unsigned-byte 32) at))
          (when (and (/= gva 0) (= (ash gva -40) 0) (or (= found 0) (> at stamp)))
            (let ((pa (gmmu-translate gva)))
              (declare (type (unsigned-byte 64) pa))
              (when (and (/= pa 0) (= (ldb (byte 39 0) pa) want))
                (setq found gva stamp at)))))))
    found))

(defun mx-show-buffer (cpu-addr width height pitch layout block-height-log2 format
                       crop-l crop-t crop-r crop-b transform cpu-bytes)
  "Show the display surface from swraster if drawn, else from guest CPU memory."
  (declare (type (unsigned-byte 64) cpu-addr)
           (type (unsigned-byte 32) width height pitch layout block-height-log2 format
                 crop-l crop-t crop-r crop-b transform cpu-bytes))
  (when (or (= (present:pr-open present:*present*) 0) (= cpu-addr 0))
    (return-from mx-show-buffer 0))
  (setq *nxsw-flips* (wrap 32 (+ *nxsw-flips* 1)))
  (let ((gva (nxsw-surface-at cpu-addr)))
    (declare (type (unsigned-byte 64) gva))
    (if (and (/= gva 0) (= (present:present-sw-flip gva width height) 1))
        1
        (progn
          (setq *nxsw-shown-guest* (wrap 32 (+ *nxsw-shown-guest* 1)))
          (mx-show-cpu-buffer cpu-addr width height pitch layout block-height-log2 format
                              crop-l crop-t crop-r crop-b transform cpu-bytes)))))
