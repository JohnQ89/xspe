;;;; nncoremask.lisp - regression test for svcSetThreadCoreMask core migration,
;;;; host-mode per-core exclusion, 64K nn::os::Mutex capacity, and static recursive mutexes.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :os.horizon.nn)

(defconstant +base+ #x06100000)
(defparameter *cpu* (make-a64))

(defun check (label got want)
  (if (equal got want)
      (format t "ok ~A~%" label)
      (error "FAIL ~A: got ~S, want ~S" label got want)))

(defun call-svc (fn &rest args)
  (loop for a in args for i from 0 do (setf (aref (a64-x *cpu*) i) (wrap 64 a)))
  (funcall fn *cpu*)
  (aref (a64-x *cpu*) 0))

(kernel-reset)
(sync-mtx-reset)
(os.horizon.kernel::vm-change +base+ #x100000 7 os.horizon.kernel::ms-normal os.horizon.kernel::perm-rw os.horizon.kernel::ma-all 0)

;; 1. Horizon reports 4 virtual cores (+cores+) for host-mode per-core exclusion
(check "os-host-core-limit" (sched:os-host-core-limit) 4)

;; 2. svcSetThreadCoreMask immediately updates *thr-core* (including core = -1 migration)
(let ((h-self #xFFFF8000))
  (setf (aref *k-cpu* 0) *cpu*
        (aref *thr-state* 0) thread-ready
        (aref *thr-core* 0) 0
        (aref *thr-mask* 0) 1
        (aref os.horizon.kernel::*k-ideal* 0) 0
        *thr-current* 0)
  (let ((r1 (call-svc #'os.horizon.kernel::svc-set-thread-core-mask h-self 2 4)))
    (check "coremask explicit rc" r1 os.horizon.kernel::rc-ok)
    (check "coremask explicit core" (aref *thr-core* 0) 2))
  ;; core=-1 with mask excluding current core (2 -> mask 2 = core 1) migrates immediately
  (let ((r2 (call-svc #'os.horizon.kernel::svc-set-thread-core-mask h-self -1 2)))
    (check "coremask migrate rc" r2 os.horizon.kernel::rc-ok)
    (check "coremask migrate core" (aref *thr-core* 0) 1))
  ;; core=-1 with mask including current core (1 in mask 3) preserves core 1
  (let ((r3 (call-svc #'os.horizon.kernel::svc-set-thread-core-mask h-self -1 3)))
    (check "coremask preserve rc" r3 os.horizon.kernel::rc-ok)
    (check "coremask preserve core" (aref *thr-core* 0) 1)))

;; 3. Host-mode per-core mutual exclusion (sched-host-core-take / sched-host-core-release)
(setf (aref *thr-state* 0) thread-ready (aref *thr-core* 0) 1 (aref *thr-mask* 0) 2 (aref *thr-prio* 0) 44
      (aref *thr-state* 1) thread-ready (aref *thr-core* 1) 1 (aref *thr-mask* 1) 2 (aref *thr-prio* 1) 44
      (aref *thr-state* 2) thread-ready (aref *thr-core* 2) 1 (aref *thr-mask* 2) 6 (aref *thr-prio* 2) 44
      sched::*sched-core-busy* 0)
(let ((c0 (sched::sched-host-core-take 0))
      (c1-busy (sched::sched-host-core-take 1))
      (c2-alt (sched::sched-host-core-take 2)))
  (check "core-take slot 0 gets core 1" c0 1)
  (check "core-take slot 1 parks while core 1 busy" c1-busy -1)
  (check "core-take slot 2 spills to free core 2" c2-alt 2)
  (sched::sched-host-core-release c0 0)
  (let ((c1-after (sched::sched-host-core-take 1)))
    (check "core-take slot 1 acquires core 1 after release" c1-after 1)
    (sched::sched-host-core-release c1-after 1))
  (sched::sched-host-core-release c2-alt 2)
  (check "core-busy empty after all releases" sched::*sched-core-busy* 0))

;; 4. nn::os::Mutex table scales past 4096 simultaneous live mutexes (5000 live)
(setf *thr-current* 0)
(let ((n 5000) (all-owned t))
  (dotimes (i n)
    (let ((addr (+ +base+ #x10000 (* i #x40))))
      (hk/os-mutex-init *cpu* addr 0 0)
      (hk/os-mutex-lock *cpu* addr)))
  (dotimes (i n)
    (let ((addr (+ +base+ #x10000 (* i #x40))))
      (unless (= (hk/os-mutex-mine *cpu* addr) 1)
        (setq all-owned nil))))
  (check "5000 simultaneous live mutexes all owned" all-owned t)
  (check "live mutex count == 5000" *sync-mtx-count* 5000)
  (dotimes (i n)
    (let ((addr (+ +base+ #x10000 (* i #x40))))
      (hk/os-mutex-unlock *cpu* addr)
      (hk/os-mutex-fini *cpu* addr)))
  (check "live mutex count == 0 after fini" *sync-mtx-count* 0))

;; 5. Statically initialized recursive MutexType (state=1, isRecursive=1 without InitializeMutex)
(let ((m (+ +base+ #x400)))
  (dotimes (i #x20) (ww8 (+ m i) 0))
  (ww8 m 1)
  (ww8 (+ m 1) 1)
  (hk/os-mutex-lock *cpu* m)
  (let ((try2 (hk/os-mutex-trylock *cpu* m))
        (mine1 (hk/os-mutex-mine *cpu* m)))
    (hk/os-mutex-unlock *cpu* m)
    (let ((mine-mid (hk/os-mutex-mine *cpu* m)))
      (hk/os-mutex-unlock *cpu* m)
      (check "static recursive trylock succeeds" try2 1)
      (check "static recursive mine at depth 2" mine1 1)
      (check "static recursive mine at depth 1" mine-mid 1)
      (check "static recursive mine at depth 0" (hk/os-mutex-mine *cpu* m) 0))))

;; A parked thread can change state or affinity before it is signalled.
;; Compare selection across word boundaries, including bit 63 of each word.
(sched::sched-threads-reset)
(dotimes (i thread-max)
  (setf (aref *thr-state* i) thread-ready (aref *thr-mask* i) 2
        (aref *thr-prio* i) 20 (aref *thr-stamp* i) 5)
  (sched::sched-host-core-parked i t)
  (unless (= (sched::sched-host-core-waiter (logxor i 1) 1 4) i)
    (error "missing parked slot ~D" i))
  (sched::sched-host-core-parked i nil))
(dolist (i '(255 192 191 128 127 64 63 62))
  (sched::sched-host-core-parked i t))
(unless (and (= (sched::sched-host-core-waiter 62 1 4) 63)
             (= (sched::sched-host-core-better 0 1 4) thread-max))
  (error "slot order or priority tie"))
(setf (aref *thr-state* 62) thread-waiting (aref *thr-mask* 63) 1
      (aref *thr-stamp* 128) 4 (aref *thr-prio* 255) 19)
(unless (= (sched::sched-host-core-better 0 1 4) 255) (error "priority across words"))
(sched::sched-host-core-parked 255 nil)
(unless (= (sched::sched-host-core-better 0 1 4) 128) (error "oldest eligible peer"))
(sched::sched-host-core-parked 128 nil)
(unless (= (sched::sched-host-core-waiter 0 1 4) 64) (error "state or affinity change"))
(sched::sched-threads-reset)
(setf (aref *thr-state* 64) thread-ready (aref *thr-mask* 64) 2)
(unless (= (sched::sched-host-core-waiter 0 1 4) thread-max) (error "parked bits after reset"))
