;; program P of tests/sys/ps3/lv2/pgfprg.lisp lowered to C: LV2's page
;; faults. tests/CMakeLists.txt runs it two ways: lower_pgfault on the
;; deterministic scheduler, which refuses to watch, and lower_pgfault_host
;; on host threads (tests/sched/hostmode.lisp), where a thread waits in the
;; host's fault handler.
(in-package :sys.ps3.lv2)

(defvar *cpu* (make-ppu))
(declaim (type ppu *cpu*))

(define-entry main "main" ()
  (run-program-p *cpu* 100000000))

#-ctil (main)
