;; hostmap-forced.lisp - hostmap-build.lisp's build with the map given (XSPE_HOST_MAP=add:40020000), not searched.
(in-package :core)
(defmodel build :family build :role :build
  :machine :ps3 :host-map :flat :mem-size 4294967296 :mem-regions #xFFFF :host-space :linux-i386
  :space-map (:add #x40020000))
