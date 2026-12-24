;; hostmem-lines.lisp - the first offset of tests/core/hostmem.lisp: the line AREAS, 256 MiB on a 32-bit host, at the place
;; that the build's plan gives it (tests/core/hostmap-build.lisp).
(in-package :core)
(defconstant +hostmem-at+ (build-line-at ps3 areas))
