;; a body with other parameters than its DEFHOST
(in-package :core)
(defhost host-body-count ((a u32) (b u32)) u32 (+ a b))
(defhost-body host-body-count (a) a)
