;; tests/sys/ps3/lv2/prxweak.lisp lowered to C: four threads exercising the
;; weakened sysPrxForUser calls (spinlock, thread_once, system_time, is_stack,
;; memset/memcpy/strlen) on the deterministic scheduler, on host threads under
;; the machine lock, and on host threads with :weak-locks.
(in-package :sys.ps3.lv2)

(defvar *cpu* (make-ppu))
(declaim (type ppu *cpu*))

(define-entry main "main" ()
  (let ((n (if (sched-host-mode-p) 2000 200)))
    (declare (type (unsigned-byte 32) n))
    (show-word "rounds a thread" n)
    (show-word "count" (run-program-prxweak *cpu* n 1000000000000)))
  (host-write-string "stop ")
  (host-write-dec *sched-stop*)
  (host-write-string " threads ")
  (host-write-udec *thr-created*)
  (host-newline)
  (show-word "spinlock" (mem-read 32 (+ prog-data #x300)))
  (show-word "once" (mem-read 32 (+ prog-data #x310)))
  (show-word "libc ok" (mem-read 32 (+ prog-data #x314)))
  (show-word "is_stack yes" (mem-read 32 (+ prog-data #x318)))
  (show-word "is_stack no" (mem-read 32 (+ prog-data #x31C)))
  (let ((t0 (mem-read 64 (+ prog-data #x320)))
        (t1 (mem-read 64 (+ prog-data #x328))))
    (declare (type (unsigned-byte 64) t0 t1))
    (show-word "time ok" (if (>= t1 t0) 1 0)))
  (show-word "calls done without the machine lock" (if (> (prxweak-weak-calls) 0) 1 0))
  (show-word "weak upgrades" (wrap 32 (prxweak-weak-upgrades))))

#-ctil (main)
