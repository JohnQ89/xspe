;; state3d.lisp's test lowered to C: every number as a factor and an operation, a million states
(in-package :dev.gpu.nvgpu)
(define-entry main "main" ()
  (if (= (+ (values-test) (states-test 1000000)) 0) 0 1))
