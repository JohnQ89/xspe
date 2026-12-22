;;;; kmd.lisp - tests src/isa/rdna/kmd.lisp and pm4.lisp against the Lisp reference kernel.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.rdna)

(dolist (i *amdgpu-ioctls*)
  (format t "~A: ~8,'0X~%" (first i) (amdgpu-ioctl-number (first i))))

(defun run-ref (mode)
  (setq *amdgpu-ref-mode* mode *amdgpu-ref-maps* nil *amdgpu-ref-next-bo* 0 *amdgpu-ref-seq* 0)
  (format t "~%mode ~(~A~):~%" mode)
  (let ((g (make-amdgpu)) (ib (make-rdna-ib)))
    (when (= (amdgpu-open g) 1)
      (format t "open: fd ~D~%" (amdgpu-fd g))
      (when (and (= (amdgpu-query-info g) 1) (= (amdgpu-ctx-create g) 1) (= (amdgpu-syncobj-create g) 1))
        (format t "device ~4,'0X family ~D CUs ~D GC ~D.~D wave ~D~%"
                (amdgpu-device-id g) (amdgpu-family g) (amdgpu-cu-count g)
                (amdgpu-gc-major g) (amdgpu-gc-minor g) (amdgpu-wave-size g))
        (let* ((vm-rwx (logior (amdgpu-const "AMDGPU_VM_PAGE_READABLE")
                               (amdgpu-const "AMDGPU_VM_PAGE_WRITEABLE")
                               (amdgpu-const "AMDGPU_VM_PAGE_EXECUTABLE")))
               (ib-bo (amdgpu-bo-alloc g 4096 (amdgpu-const "AMDGPU_GEM_DOMAIN_GTT")
                                       (amdgpu-const "AMDGPU_GEM_CREATE_CPU_ACCESS_REQUIRED") vm-rwx))
               (sh-bo (amdgpu-bo-alloc g 4096 (amdgpu-const "AMDGPU_GEM_DOMAIN_GTT")
                                       (amdgpu-const "AMDGPU_GEM_CREATE_CPU_ACCESS_REQUIRED") vm-rwx))
               (ka-bo (amdgpu-bo-alloc g 4096 (amdgpu-const "AMDGPU_GEM_DOMAIN_GTT")
                                       (amdgpu-const "AMDGPU_GEM_CREATE_CPU_ACCESS_REQUIRED") vm-rwx))
               (io-bo (amdgpu-bo-alloc g 4096 (amdgpu-const "AMDGPU_GEM_DOMAIN_GTT")
                                       (amdgpu-const "AMDGPU_GEM_CREATE_CPU_ACCESS_REQUIRED") vm-rwx)))
          (format t "BOs: ib=~D (~X) sh=~D (~X) ka=~D (~X) io=~D (~X)~%"
                  ib-bo (aref (amdgpu-bo-va g) ib-bo)
                  sh-bo (aref (amdgpu-bo-va g) sh-bo)
                  ka-bo (aref (amdgpu-bo-va g) ka-bo)
                  io-bo (aref (amdgpu-bo-va g) io-bo))
          (rdna-ib-reset ib (aref (amdgpu-bo-map g) ib-bo))
          (rdna-ib-write-data32 ib (aref (amdgpu-bo-va g) io-bo) #xC0FFEE42)
          (rdna-ib-dispatch-w32 ib (aref (amdgpu-bo-va g) sh-bo) (aref (amdgpu-bo-va g) ka-bo) 8 1 64)
          (rdna-ib-pad ib (amdgpu-ib-size-align g))
          (format t "IB dwords: ~D~%" (rdna-ib-pos ib))
          (when (= (amdgpu-submit g (amdgpu-const "AMDGPU_HW_IP_COMPUTE") 0 ib-bo (rdna-ib-pos ib)
                                  (amdgpu-const "AMDGPU_IB_FLAG_EMIT_MEM_SYNC"))
                   1)
            (format t "submitted seq=~D wait_cs=~D wait_syncobj=~D~%"
                    (amdgpu-seq g)
                    (amdgpu-wait-cs g (amdgpu-const "AMDGPU_HW_IP_COMPUTE") 0 1000)
                    (amdgpu-wait-syncobj g 1000)))))
      (amdgpu-close g))))

(run-ref :none)
(run-ref :amdgpu)

;; the render node of the model's family (gfx1033: 144), not the first amdgpu node: here renderD128 is a GPU of
;; GC 12.0.0 (152, as a desktop's discrete GPU that runs the compositor), renderD129 the model's
(setq *amdgpu-ref-nodes* '((152 #x7590) (144 #x1435)))
(run-ref :amdgpu)
;; no node of the model's family: refused, with the family named
(setq *amdgpu-ref-nodes* '((152 #x7590)))
(run-ref :amdgpu)
(setq *amdgpu-ref-nodes* '((144 #x1435)))
;; a node given (--amdgpu-device) is the only one tried, though renderD128 is the model's: one that does not open, for
;; two errors, and one of another family are refused by name; the model's own is taken
(dolist (env '(("/dev/dri/renderD200" . -2) ("/dev/dri/renderD129" . -13)))
  (setq *amdgpu-ref-env* env)
  (run-ref :amdgpu))
(setq *amdgpu-ref-nodes* '((144 #x1435) (152 #x7590)) *amdgpu-ref-env* '("/dev/dri/renderD129" . 5))
(run-ref :amdgpu)
(setq *amdgpu-ref-env* '("/dev/dri/renderD128" . 4))
(run-ref :amdgpu)
(setq *amdgpu-ref-nodes* '((144 #x1435)) *amdgpu-ref-env* nil)
