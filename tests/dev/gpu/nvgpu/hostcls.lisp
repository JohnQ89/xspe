;; One class number for the guest's GPU and for the host's card (src/dev/gpu/nvgpu/mxcls.lisp, DEFINE-MX-HOST-CLASS):
;; the GM20B's 3D class, 0xB197, registered a second time as the host's, with other numbers on purpose so that a
;; mixed-up table shows. Each side reads its own, and a second host class stays apart from both.

(in-package :dev.gpu.nvgpu)

(defun show (when)
  (format t "~A: guest class ~X no-operation ~X format 2 ~X~%" when +class-3d+ (mx-method-index :3d 'no-operation)
          (mx-method-index :3d 'set-color-target-format 2)))
(show "before")

(define-mx-host-class #xB197 "HOST_A" "none"
  (no-operation #x7 () ((v 15 8 (one #x1))))
  (host-only #x9 (4) ((v 31 0))))
(define-mx-host-class #xC797 "HOST_B" "none"
  (no-operation #x8 () ((v 7 0))))

(show "after")
(format t "host B197 no-operation ~X field ~X value ~X word ~X, host-only 3 ~X~%" (mxr (:host #xB197) no-operation)
        (mxf (:host #xB197) no-operation v #x1234) (mxv (:host #xB197) no-operation v one)
        (mxw (:host #xB197) no-operation (v one)) (mxr (:host #xB197) host-only 3))
(format t "host C797 no-operation ~X field ~X~%" (mxr (:host #xC797) no-operation)
        (mxf (:host #xC797) no-operation v #x1234))
;; a name of one side is no name of the other
(defun known (engine name)
  (if (gethash (mx-key engine name) *mx-class-methods*) "found" "absent"))
(format t "host-only of the guest ~A, set-color-target-format of the host ~A, host-only of C797 ~A~%"
        (known :3d 'host-only) (known '(:host #xB197) 'set-color-target-format)
        (known '(:host #xC797) 'host-only))
