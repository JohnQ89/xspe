;; a second body for one DEFHOST
(in-package :core)
(defhost host-body-twice () u32 1)
(defhost-body host-body-twice () 2)
(defhost-body host-body-twice () 3)
