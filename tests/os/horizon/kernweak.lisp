;; the kernel's tests lowered to C in host mode with :weak-locks (tests/sched/hostweak.lisp):
;; runs parts 1-4 plus parts 7-9 exercising all 6 weakened pure/per-thread A64 SVCs without
;; sched_lock, SetThreadCoreMask core migration under a weak loop, and SetThreadActivity pause.
(in-package :os.horizon.kernel)

(define-entry main "main" ()
  (host-wmem-reserve +aspace-bits+)
  (kern-part 1 0)
  (kern-part 2 0)
  (kern-part 3 0)
  (kern-part 4 20000)
  (kern-part 7 0)
  (kern-part 8 0)
  (kern-part 9 0))

#-ctil (main)
