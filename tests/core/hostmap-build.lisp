;; hostmap-build.lisp - the build of the PS3 on 32-bit Linux, as cmake/switch.cmake writes it with XSPE_HOST_MEM=lines: for
;; the tests of the way from its addresses to the host's (core_hostmap, lower_hostmem_lines).
(in-package :core)
(defmodel build :family build :role :build
  :machine :ps3 :host-map :flat :mem-size 4294967296 :mem-regions #xFFFF :host-space :linux-i386 :features ())
