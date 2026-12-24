;;;; unit.lisp - a machine's unit (DEFUNIT, core/unit.lisp) in windows of time: on a host thread of its own, or in turns.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A small processor beside the main one may run on a host thread of its own, a unit of the machinery's (hooks.lisp), as the
;;;; PS3's SPUs and Horizon's GPU thread do, while the main processor and the devices run on the binary's thread. Time is cut
;;;; into windows at edges :WINDOW of the machine's :CLOCK apart. When the main processor's time reaches an edge, it takes what
;;;; the unit left it in the windows that ended, and gives the unit the time that it ran itself since the last edge: the unit runs
;;;; that by :SPAN while the main processor runs the next window. It waits only for a unit that is +UNIT-LAG+ windows behind.
;;;; Before the main processor touches what the unit shares, it waits for the unit's windows to end (NAME-SYNC): it sees the unit
;;;; as at that edge, and the unit sees the change from the next window on.
;;;;
;;;; What the unit changes of the main processor's state stands in its declaration (:LEAVES), each with the FORM that does it on
;;;; the main processor's thread. On the unit's thread it waits for the edge after the window, by its KIND:
;;;;
;;;;   (NAME :last ((KEY N) VALUE) FORM)   the last VALUE (1 to 255) for each KEY below N
;;;;   (NAME :each (AT BYTES END) FORM)    each line of BYTES that an AT lies in, once; every line below END when they were
;;;;                                       more than +UNIT-LEFT-LINES+
;;;;   (NAME :once () FORM)                once, however often
;;;;
;;;; in the order of the declaration. Everywhere else (NAME ...) is FORM at once.
;;;;
;;;; A run is the same each time unless the guest has the two race on shared memory inside a window.
;;;;
;;;; A build without host threads, or a host that starts none for it, has the unit take turns with the main processor on that
;;;; one's thread: the same windows, each run at once at the edge that ends it, or where the main processor touches what they
;;;; share, so that what the unit leaves is there at once and nothing is handed over. The run is the same every time.
;;;;
;;;; The third way, both in step, is the machine's own. DEFINE-UNIT-WINDOWS, after the DEFUNIT and before all that touches what
;;;; the unit shares, makes of a unit NAME, in its package:
;;;;
;;;;   *NAME-THREAD*          0: in step on the main processor's thread; 1: on its own; 2: in turns
;;;;   *NAME-TURNS*           set before the start, 1: without a host thread it takes turns, and is not in step
;;;;   *NAME-EDGE*            the time of the next edge, and *NAME-IN-FLIGHT*, 1 while a window may be under way
;;;;   *NAME-WINDOWS*         how many windows it ran
;;;;   (NAME-THREADED-P) (NAME-WINDOWED-P) (NAME-SIDE-P)   on its own thread in this run; in windows; is this its thread
;;;;   (NAME-NOW)             the time: on its thread its window's start
;;;;   (NAME-SYNC)            before the main processor touches what the unit shares
;;;;   (NAME-THREAD-REST)     before the host changes what the unit's thread runs (UNITS-REST). Nothing for a unit in turns: when
;;;;                          the host does that is no time of the guest's, so it is no turn of the unit's either
;;;;   (NAME-FROM-NOW)        its next window begins now, whatever time it was owed
;;;;   (NAME-AT-EDGE)         the main processor's time reached the edge
;;;;   (NAME-CAUGHT-UP)       a run's end: the unit is where the main processor is, and what it left is taken
;;;;   (NAME-WINDOWS-RESET)   the machine's reset, after NAME-SYNC
;;;;   (NAME ...)             for each of :LEAVES
;;;;
;;;; and DEFINE-UNIT-WINDOW-RUNS, once and after all that the FORMs name, what runs them, with
;;;;
;;;;   (NAME-THREAD-START)    at the boot: which of the three this run has
;;;;
;;;; and the machinery's hooks for the units (hooks.lisp), which are then all the machine's DEFUNITs with a :SPAN.

(in-package :sched)

(defconstant +unit-lag+ 8 "windows that a unit may be behind before the main processor waits, a power of two")
(defconstant +unit-left-lines+ 512 "lines that windows leave one by one")
(defconstant +unit-joined+ 4 "windows that one still waiting may grow to: fewer wakes, and no first window later")

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun unit-number (name) (position name (units-windowed)))
  (defun unit-threaded-form (name)
    "T in a run that has the unit on its own thread; nil in a build without them"
    (and (member :threads-host (core::build-features)) `(= ,(unit-symbol name "*~A-THREAD*") 1)))
  (defun unit-side-form (name)
    "T on that thread"
    (let ((threaded (unit-threaded-form name))) (and threaded `(and ,threaded (= (host-sched-self) (unit-who ,(unit-number name)))))))

  (defun unit-left-var (unit left stage &optional (what ""))
    "a variable of LEFT: at STAGE own the unit's in its window, done of the windows that ended, taken the main processor's copy"
    (intern (format nil "*~A-~A~A*" (symbol-name (first left)) (symbol-name stage) what) (unit-get unit :package)))

  (defun unit-left-vars (unit)
    "((variable type value) ...) for all that UNIT leaves"
    (loop for left in (unit-get unit :leaves)
          append (loop for stage in '(own done taken)
                       append (ecase (second left)
                                (:last (let ((n (second (first (third left)))))
                                         `((,(unit-left-var unit left stage) (simple-array (unsigned-byte 8) (,n)) (make-array ,n :element-type '(unsigned-byte 8) :initial-element 0)))))
                                (:each `((,(unit-left-var unit left stage) (simple-array (unsigned-byte 32) (,+unit-left-lines+))
                                          (make-array ,+unit-left-lines+ :element-type '(unsigned-byte 32) :initial-element 0))
                                         (,(unit-left-var unit left stage "-N") (unsigned-byte 32) 0)
                                         (,(unit-left-var unit left stage "-FULL") (unsigned-byte 8) 0)))
                                (:once `((,(unit-left-var unit left stage) (unsigned-byte 8) 0)))))))

  (defun unit-left-args (left)
    "its arguments, ((name type) ...)"
    (let ((args (third left)))
      (ecase (second left)
        (:last `((,(first (first args)) (unsigned-byte 8)) (,(second args) (unsigned-byte 8))))
        (:each `((,(first args) (unsigned-byte 32))))
        (:once nil))))

  (defun unit-left-do (left values)
    "its FORM, for VALUES"
    (let ((args (unit-left-args left)))
      (if args
          `(let ,(loop for (name) in args for v in values collect (list name v))
             (declare ,@(loop for (name type) in args collect `(type ,type ,name)))
             ,(fourth left))
          (fourth left))))

  (defun unit-left-stage (unit left)
    "the function that has LEFT wait on UNIT's thread, by its body"
    (let ((own (unit-left-var unit left 'own)) (n (unit-left-var unit left 'own "-N")) (full (unit-left-var unit left 'own "-FULL")) (names (mapcar #'first (unit-left-args left))))
      (ecase (second left)
        (:last `((setf (aref ,own ,(first names)) ,(second names))))
        (:each `((let ((line (logand ,(first names) ,(- #x100000000 (second (third left))))))
                   (declare (type (unsigned-byte 32) line))
                   (unless (and (> ,n 0) (= (aref ,own (- ,n 1)) line))
                     (if (< ,n +unit-left-lines+)
                         (setf (aref ,own ,n) line ,n (+ ,n 1))
                         (setq ,full 1))))))
        (:once `((setq ,own 1))))))

  (defun unit-left-function (unit left) (intern (format nil "~A-WAITS" (symbol-name (first left))) (unit-get unit :package)))

  (defun unit-left-ended (unit left pending)
    "the lock held, a window ended: what waited goes to that of the windows before"
    (flet ((v (stage &optional (what "")) (unit-left-var unit left stage what)))
      (ecase (second left)
        (:last `(dotimes (k ,(second (first (third left))))
                  (let ((value (aref ,(v 'own) k)))
                    (declare (type (unsigned-byte 8) value))
                    (unless (= value 0) (setf (aref ,(v 'done) k) value (aref ,(v 'own) k) 0 ,pending 1)))))
        (:each `(progn
                  (when (= ,(v 'own "-FULL") 1) (setq ,(v 'done "-FULL") 1 ,(v 'own "-FULL") 0 ,(v 'own "-N") 0 ,pending 1))
                  (when (> ,(v 'own "-N") 0)
                    (setq ,pending 1)
                    (when (= ,(v 'done "-FULL") 0)
                      (dotimes (k ,(v 'own "-N"))
                        (let ((line (aref ,(v 'own) k)) (n ,(v 'done "-N")))
                          (declare (type (unsigned-byte 32) line n))
                          (unless (and (> n 0) (= (aref ,(v 'done) (- n 1)) line))
                            (if (< n +unit-left-lines+)
                                (setf (aref ,(v 'done) n) line ,(v 'done "-N") (+ n 1))
                                (setq ,(v 'done "-FULL") 1))))))
                    (setq ,(v 'own "-N") 0))))
        (:once `(when (= ,(v 'own) 1) (setq ,(v 'done) 1 ,(v 'own) 0 ,pending 1))))))

  (defun unit-left-taken (unit left)
    "the lock held: what the windows left, to the main processor's copy"
    (flet ((v (stage &optional (what "")) (unit-left-var unit left stage what)))
      (ecase (second left)
        (:last `(dotimes (k ,(second (first (third left)))) (setf (aref ,(v 'taken) k) (aref ,(v 'done) k) (aref ,(v 'done) k) 0)))
        (:each `(progn
                  (setq ,(v 'taken "-FULL") ,(v 'done "-FULL") ,(v 'taken "-N") ,(v 'done "-N"))
                  (when (= ,(v 'done "-FULL") 0) (dotimes (k ,(v 'done "-N")) (setf (aref ,(v 'taken) k) (aref ,(v 'done) k))))
                  (setq ,(v 'done "-FULL") 0 ,(v 'done "-N") 0)))
        (:once `(setq ,(v 'taken) ,(v 'done) ,(v 'done) 0)))))

  (defun unit-left-done (unit left)
    "on the main processor's thread, no lock held: the FORMs of its copy"
    (flet ((v (&optional (what "")) (unit-left-var unit left 'taken what)))
      (ecase (second left)
        (:last `(dotimes (k ,(second (first (third left))))
                  (let ((value (aref ,(v) k)))
                    (declare (type (unsigned-byte 8) value))
                    (unless (= value 0)
                      (setf (aref ,(v) k) 0)
                      ,(unit-left-do left '(k value))))))
        (:each (destructuring-bind (bytes end) (rest (third left))
                 (let ((shift (- (integer-length bytes) 1)))
                   `(progn
                      (if (= ,(v "-FULL") 1)
                          (dotimes (k (ash ,end ,(- shift))) ,(unit-left-do left `((ash k ,shift))))
                          (dotimes (k ,(v "-N")) ,(unit-left-do left `((aref ,(v) k)))))
                      (setq ,(v "-N") 0 ,(v "-FULL") 0)))))
        (:once `(when (= ,(v) 1) (setq ,(v) 0) ,(unit-left-do left nil)))))))

(defmacro define-unit-windows (name)
  "see the header"
  (flet ((s (fmt) (unit-symbol name fmt)))
    (let* ((u8 '(unsigned-byte 8)) (u64 '(unsigned-byte 64))
           (times `(make-array ,+unit-lag+ :element-type '(unsigned-byte 64) :initial-element 0))
           (window (s "+~A-WINDOW+")) (thread (s "*~A-THREAD*")) (given (s "*~A-GIVEN*")) (edge (s "*~A-EDGE*"))
           (vars `((,thread ,u8 0) (,(s "*~A-TURNS*") ,u8 0) (,(s "*~A-IN-FLIGHT*") ,u8 0) (,(s "*~A-WINDOWS*") ,u64 0)
                   ;; the time up to which the unit was given its windows, and the one it runs: from when, and how much
                   (,edge ,u64 ,window) (,given ,u64 0) (,(s "*~A-FROM*") ,u64 0) (,(s "*~A-QUOTA*") ,u64 0)
                   ;; the machinery's lock guards these: the main processor waits, windows ended with something left, those queued
                   (,(s "*~A-MAIN-WAITS*") ,u8 0) (,(s "*~A-PENDING*") ,u8 0)
                   (,(s "*~A-Q-HEAD*") ,u8 0) (,(s "*~A-Q-TAIL*") ,u8 0) (,(s "*~A-Q-COUNT*") ,u8 0)
                   (,(s "*~A-Q-FROM*") (simple-array ,u64 (,+unit-lag+)) ,times) (,(s "*~A-Q-QUOTA*") (simple-array ,u64 (,+unit-lag+)) ,times)
                   ,@(unit-left-vars name)))
           (threaded (unit-threaded-form name)) (side (unit-side-form name)))
      `(progn
         (defconstant ,window ,(unit-get name :window))
         (declaim ,@(loop for (var type) in vars collect `(type ,type ,var)))
         ,@(loop for (var nil value) in vars collect `(defparameter ,var ,value))
         (define-run-variables ,@(mapcar #'first vars))
         (defun ,(s "~A-WINDOWS-RESET") ()
           ,@(loop for (var type value) in vars
                   unless (member var (list thread (s "*~A-TURNS*") (s "*~A-WINDOWS*")))
                     collect (if (eq (first type) 'simple-array) `(dotimes (k ,(first (third type))) (setf (aref ,var k) 0)) `(setq ,var ,value)))
           nil)
         (defmacro ,(s "~A-THREADED-P") () ',threaded)
         (defmacro ,(s "~A-WINDOWED-P") () '(/= ,thread 0))
         (defmacro ,(s "~A-SIDE-P") () ',side)
         (defmacro ,(s "~A-NOW") () '(if ,side ,(s "*~A-FROM*") ,(unit-get name :clock)))
         (defmacro ,(s "~A-FROM-NOW") () '(setq ,given ,(unit-get name :clock) ,edge (+ ,(unit-get name :clock) ,window)))
         (defmacro ,(s "~A-THREAD-REST") () ',(and threaded `(when ,threaded (,(s "~A-WAIT")))))
         (defmacro ,(s "~A-SYNC") () '(when (/= ,thread 0) (if ,threaded (,(s "~A-WAIT")) (,(s "~A-TURN")))))
         (defmacro ,(s "~A-AT-EDGE") () '(if ,threaded (,(s "~A-EDGE")) (,(s "~A-TURN"))))
         (defmacro ,(s "~A-CAUGHT-UP") () '(when (/= ,thread 0) (if ,threaded (progn (,(s "~A-EDGE")) (,(s "~A-WAIT"))) (,(s "~A-TURN")))))
         ,@(loop for left in (unit-get name :leaves)
                 for args = (unit-left-args left)
                 for given = (subseq '(one two) 0 (length args))
                 collect `(defun ,(unit-left-function name left) ,(mapcar #'first args)
                            (declare ,@(loop for (arg type) in args collect `(type ,type ,arg)))
                            ,@(unit-left-stage name left)
                            nil)
                 collect `(defmacro ,(first left) ,given
                            (unit-left-call ',name ',(first left) (list ,@given))))))))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun unit-left-call (unit name values)
    "(NAME VALUES) as it is written: at once, or on UNIT's thread at the edge"
    (let ((left (assoc name (unit-get unit :leaves))) (side (unit-side-form unit)))
      (if side
          `(if ,side (,(unit-left-function unit left) ,@values) ,(unit-left-do left values))
          (unit-left-do left values))))

  (defun unit-window-functions (name)
    "the main processor's side"
    (flet ((s (fmt) (unit-symbol name fmt)))
      (let ((clock (unit-get name :clock)) (idle (unit-get name :idle)) (leaves (unit-get name :leaves)) (window (s "+~A-WINDOW+"))
            (thread (s "*~A-THREAD*")) (turns (s "*~A-TURNS*")) (flying (s "*~A-IN-FLIGHT*")) (windows (s "*~A-WINDOWS*")) (edge (s "*~A-EDGE*")) (given (s "*~A-GIVEN*"))
            (waits (s "*~A-MAIN-WAITS*")) (pending (s "*~A-PENDING*")) (tail (s "*~A-Q-TAIL*")) (count (s "*~A-Q-COUNT*")) (q-from (s "*~A-Q-FROM*")) (q-quota (s "*~A-Q-QUOTA*")))
        (flet ((wait-while (test)
                 `(when ,test
                    (setq ,waits 1)
                    (loop while ,test do (sched-lock-wait thread-max 0 +sched-lc-unit-sync+))
                    (setq ,waits 0))))
          `((defun ,(s "~A-DRAIN-LOCKED") ()
              "the lock held: what the windows that ended left, to the main processor's copy -> 1 if any"
              (if (= ,pending 0)
                  0
                  (progn ,@(loop for l in leaves collect (unit-left-taken name l)) (setq ,pending 0) 1)))
            (defun ,(s "~A-TAKE") () ,@(loop for l in leaves collect (unit-left-done name l)) nil)
            (defun ,(s "~A-WAIT") ()
              "the main processor's thread: all windows end, and what they left is done"
              (when (/= ,flying 0)
                (let ((has 0))
                  (declare (type (unsigned-byte 8) has))
                  (sched-lock-enter +sched-lc-unit-sync+)
                  ,(wait-while `(> ,count 0))
                  (setq has (,(s "~A-DRAIN-LOCKED")) ,flying 0)
                  (sched-lock-leave)
                  (when (= has 1) (,(s "~A-TAKE")))))
              nil)
            (defun ,(s "~A-EDGE") ()
              "the main processor's time reached an edge: what the windows that ended left, and the next one"
              (let* ((from ,given) (now ,clock) (has 0) (active (if (or (= now from) ,idle) 0 1)))
                (declare (type (unsigned-byte 64) from now) (type (unsigned-byte 8) has active))
                (setq ,given now ,edge (+ now ,window))
                (when (or (= active 1) (/= ,flying 0))
                  (sched-lock-enter +sched-lc-unit-sync+)
                  (when (= active 1) ,(wait-while `(>= ,count +unit-lag+)))
                  (setq has (,(s "~A-DRAIN-LOCKED")))
                  (if (= active 1)
                      (let ((quota (- now from)) (last (logand (+ ,tail (- +unit-lag+ 1)) (- +unit-lag+ 1))))
                        (declare (type (unsigned-byte 64) quota) (type (unsigned-byte 8) last))
                        ;; the last one, when it waits behind another, grows
                        (if (and (>= ,count 2) (<= (+ (aref ,q-quota last) quota) (* +unit-joined+ ,window)))
                            (setf (aref ,q-quota last) (+ (aref ,q-quota last) quota))
                            (progn
                              (setf (aref ,q-from ,tail) from (aref ,q-quota ,tail) quota)
                              (setq ,tail (logand (+ ,tail 1) (- +unit-lag+ 1)) ,count (+ ,count 1))
                              (when (= ,count 1) (sched-unit-wake ,(unit-number name)))))
                        (setq ,flying 1))
                      (when (= ,count 0) (setq ,flying 0)))
                  (sched-lock-leave)
                  (when (= has 1) (,(s "~A-TAKE")))))
              nil)
            (defun ,(s "~A-TURN") ()
              "the unit's turn on the main processor's thread: the time since its last one. None when it has had that: an event runs
               with :CLOCK at its deadline, which both may have passed"
              (let ((from ,given) (now ,clock))
                (declare (type (unsigned-byte 64) from now))
                (when (> now from)
                  (setq ,given now ,edge (+ now ,window))
                  (unless ,idle
                    (setq ,windows (+ ,windows 1))
                    (,(unit-get name :span) (wrap 32 (- now from))))))
              nil)
            (defun ,(s "~A-THREAD-START") ()
              "the header"
              (setq ,thread (if (= ,turns 1) 2 0) ,given ,clock ,edge (+ ,clock ,window))
              ,@(when (unit-threaded-form name)
                  `((when (and (sched-host-mode-p) ,(unit-get name :apart))
                      (setq *sched-stop* sched-stop-running)
                      (sched-lock-enter +sched-lc-unit-sync+)
                      (setq ,thread (cond ((= (aref *unit-host* ,(unit-number name)) 1) 1)
                                          ((>= (host-sched-start (unit-who ,(unit-number name))) 0) (setf (aref *unit-host* ,(unit-number name)) 1) 1)
                                          (t 2)))
                      (sched-lock-leave)
                      (when (= ,thread 2)
                        (lib:say 0 ,(format nil "~(~A~): the host started no thread for it: it takes turns with the main processor" name))))))
              nil))))))

  (defun unit-window-hooks (names)
    "the machinery's hooks (hooks.lisp): a window that waits is a turn"
    (flet ((each (none f) `(case u ,@(loop for name in names for k from 0 collect `(,k ,@(funcall f (lambda (fmt) (unit-symbol name fmt)) name))) (t ,none))))
      `((defun os-unit-ready-p (u)
          (declare (type (unsigned-byte 32) u))
          (or ,@(loop for name in names for k from 0 collect `(and (= u ,k) (> ,(unit-symbol name "*~A-Q-COUNT*") 0)))))
        (defun os-unit-begin (u)
          (declare (type (unsigned-byte 32) u))
          ,(each nil (lambda (s name) (declare (ignore name))
                       `((setq ,(funcall s "*~A-FROM*") (aref ,(funcall s "*~A-Q-FROM*") ,(funcall s "*~A-Q-HEAD*"))
                               ,(funcall s "*~A-QUOTA*") (aref ,(funcall s "*~A-Q-QUOTA*") ,(funcall s "*~A-Q-HEAD*"))))))
          nil)
        (defun os-unit-run (u max)
          (declare (type (unsigned-byte 32) u) (type (unsigned-byte 64) max) (ignore max))
          ,(each 0 (lambda (s name)
                     `((let ((before ,(unit-get name :ran)))
                         (declare (type (unsigned-byte 64) before))
                         (,(unit-get name :span) (wrap 32 ,(funcall s "*~A-QUOTA*")))
                         (- ,(unit-get name :ran) before))))))
        (defun os-unit-end (u n)
          (declare (type (unsigned-byte 32) u) (type (unsigned-byte 64) n) (ignore n))
          ,(each nil (lambda (s name)
                       `(,@(loop for l in (unit-get name :leaves) collect (unit-left-ended name l (funcall s "*~A-PENDING*")))
                         (setq ,(funcall s "*~A-Q-HEAD*") (logand (+ ,(funcall s "*~A-Q-HEAD*") 1) (- +unit-lag+ 1))
                               ,(funcall s "*~A-Q-COUNT*") (- ,(funcall s "*~A-Q-COUNT*") 1)
                               ,(funcall s "*~A-WINDOWS*") (+ ,(funcall s "*~A-WINDOWS*") 1))
                         (when (= ,(funcall s "*~A-MAIN-WAITS*") 1) (sched-lock-signal thread-max)))))
          nil)))))

(defmacro define-unit-window-runs ()
  "see the header"
  (let ((names (units-windowed)))
    `(progn ,@(when (member :threads-host (core::build-features)) (unit-window-hooks names))
            ,@(loop for name in names append (unit-window-functions name)))))
