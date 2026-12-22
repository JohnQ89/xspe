;;;; airgpu_util.lisp - shared helpers of the AIR GPU differential and validation tests.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A generator prints the AIR MTLB modules, cases, inputs and references as
;;;; #xspe-file lines (tests/isel/fileout.lisp); airgpu.cmake and
;;;; tests/isa/air/val.cmake write them with xspe_files_from_out. airgpurun.m
;;;; runs the cases on the Metal device and compares. All words are little-endian.

(in-package :isel)

(defun gpu-air-failed-p (sh)
  "1 when the AIR SHADER SH failed to lower or emit."
  (declare (type isa.air:air-shader sh))
  (if (= (isa.air:ais-failed sh) 0) 0 1))

(defun gpu-air-write-module (name sh)
  "Print the MTLB bytes of SH as file NAME.metallib -> the module's byte length."
  (declare (type string name) (type isa.air:air-shader sh))
  (let* ((n (isa.air:ais-finish sh))
         (buf (isa.air:air-shader-mtlb-bytes sh)))
    (when (or (= n 0) (/= (isa.air:ais-failed sh) 0))
      (error "AIR module ~A did not emit (~D bytes, failed ~D)" name n (isa.air:ais-failed sh)))
    (file-out-bytes (format nil "~A.metallib" name) buf n)
    n))

(defun gpu-air-write-u32s (name ext arr n)
  "Print the first N u32 elements of ARR as file NAME.EXT, little-endian words."
  (declare (type string name ext) (type (simple-array (unsigned-byte 32) (*)) arr) (type u32 n))
  (file-out-words (format nil "~A.~A" name ext) arr n)
  nil)
