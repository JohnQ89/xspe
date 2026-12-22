;; a rule for a DEFHOST whose result is no integer
(in-package :core)
(defhost host-body-ratio () single-float 1.0)
(defhost-bodies ("HOST-BODY-RATIO") :signed -1 :unsigned 0)
