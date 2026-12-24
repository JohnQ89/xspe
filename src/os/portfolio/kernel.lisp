;;;; kernel.lisp - the kernel folio's calls that are implemented: items, semaphores, signals, memory, lists, the console.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; There is one task. A call that would make another, or would wait for what
;;;; only another or a timer could give, is refused. What each call does is as
;;;; [3DOKIT] reads it in the 1993 kernel.

(in-package :os.portfolio)

;;; ---- tags ----------------------------------------------------------------------------

(declaim (type u32 *pf-tag-name* *pf-tag-pri*))
(defparameter *pf-tag-name* 0)
(defparameter *pf-tag-pri* 0)

(defun pf-read-tags (tags)
  "the name and priority that the TagArg list at TAGS gives -> 1, or 0 after a refusal of a tag not implemented"
  (declare (type u32 tags))
  (setq *pf-tag-name* 0 *pf-tag-pri* 0)
  (let ((a tags) (ok 1) (steps 0))
    (declare (type u32 a steps) (type u8 ok))
    (loop while (and (/= a 0) (= ok 1)) do
      (if (or (not (pf-ram-p a 8)) (> steps 256))
          (progn (pf-refuse "a tag list at " (hex a 8) " is not in memory or does not end") (setq ok 0))
          (let ((tag (pf-r32 a)) (arg (pf-r32 (+ a 4))))
            (declare (type u32 tag arg))
            (setq steps (+ steps 1))
            (cond ((= tag 0) (setq a 0))                        ; TAG_END
                  ((= tag 255) (setq a (+ a 8)))                ; TAG_NOP
                  ((= tag 254) (setq a arg))                    ; TAG_JUMP
                  ((= tag 1) (setq *pf-tag-name* arg a (+ a 8)))  ; TAG_ITEM_NAME
                  ((= tag 2) (setq *pf-tag-pri* (logand arg #xFF) a (+ a 8)))  ; TAG_ITEM_PRI
                  (t (pf-refuse "item tag " (udec tag) " is not implemented") (setq ok 0))))))
    ok))

(defun pf-tag-name-ok ()
  "is the name that PF-READ-TAGS found none, or one that an item can have? If not, the program is stopped"
  (or (= *pf-tag-name* 0)
      (/= (pf-with-string (n *pf-tag-name* +pf-name-max+) "TAG_ITEM_NAME" (+ n 1)) 0)))

;;; ---- items ---------------------------------------------------------------------------

(defconstant +sem-bit+ #x24)
(defconstant +sem-owner+ #x28)
(defconstant +sem-nest+ #x2C)
(defconstant +sem-waiters+ #x30)
(defconstant +sem-size+ #x50)

(defpf create-sized-item (ctype tags size)
  (if (/= ctype #x107)                  ; MKNODEID(KERNELNODE, SEMA4NODE)
      (progn (pf-refuse "CreateSizedItem of node type " (hex (wrap 32 ctype) 8) " is not implemented") 0)
      (if (or (= (pf-read-tags tags) 0) (not (pf-tag-name-ok)))
          0
          (let ((i (pf-item-new +kernel-node+ +semaphore-node+ *pf-tag-pri* +sem-size+ *pf-tag-name*)))
            (declare (type u32 i))
            (if (= i 0)
                +err-nomem+
                (let ((n (pf-item-node (sext 32 i))))
                  (declare (type u32 n))
                  (pf-w32 (+ n +sem-owner+) #xFFFFFFFF)
                  (pf-list-init (+ n +sem-waiters+) 0)
                  i))))))

(defpf delete-item (item)
  (let ((n (pf-item-node item)))
    (declare (type u32 n))
    (cond
      ((= n 0) +err-baditem+)
      ((or (/= (pf-check-item item +kernel-node+ +semaphore-node+) 0) (/= (pf-check-item item +pf-file+ 2) 0))
       (if (/= (pf-r32 (+ n 28)) (pf-r32 (+ *pf-task* 24)))
           +err-notpriv+
           (progn (pf-item-free item) 0)))
      (t (pf-refuse "DeleteItem of item " (dec item) ": only semaphores and files are implemented") 0))))

(defun pf-find (ctype tags)
  "FindItem -> the item or the kernel's error; folios and semaphores are what there is"
  (declare (type s32 ctype) (type u32 tags))
  (let ((subsys (logand (ash (wrap 32 ctype) -8) #xFF))
        (type (logand (wrap 32 ctype) #xFF)))
    (declare (type u32 subsys type))
    (cond
      ((not (and (= subsys +kernel-node+) (or (= type +folio-node+) (= type +semaphore-node+))))
       (pf-refuse "FindItem of node type " (hex (wrap 32 ctype) 8) " is not implemented")
       0)
      ((= (pf-read-tags tags) 0) 0)
      ((= *pf-tag-name* 0)
       (pf-refuse "FindItem with no TAG_ITEM_NAME is not implemented")
       0)
      ((not (pf-tag-name-ok)) 0)
      (t
       (let ((i (pf-find-named subsys type *pf-tag-name*)))
         (declare (type u32 i))
         (cond ((/= i 0) i)
               ((= type +folio-node+)
                (pf-refuse "folio \"" (text *pf-tag-name* (pf-strlen *pf-tag-name* +pf-name-max+)) "\" is not implemented")
                0)
               (t +err-notfound+)))))))

(defun pf-open (item args)
  (declare (type s32 item) (type u32 args))
  (cond ((= (pf-item-node item) 0) +err-baditem+)
        ((/= args 0) (pf-refuse "OpenItem with arguments is not implemented") 0)
        (t (setf (aref *pf-item-opens* item) (+ (aref *pf-item-opens* item) 1))
           (wrap 32 item))))

(defpf find-item (ctype tags) (pf-find ctype tags))

(defpf find-and-open-item (ctype tags)
  (let ((i (pf-find ctype tags)))
    (declare (type u32 i))
    (if (or (= i 0) (/= (logand i #x80000000) 0))
        i
        (pf-open (sext 32 i) 0))))

(defpf open-item (item args) (pf-open item args))

(defpf close-item (item)
  (cond ((= (pf-item-node item) 0) +err-baditem+)
        (t (when (> (aref *pf-item-opens* item) 0)
             (setf (aref *pf-item-opens* item) (- (aref *pf-item-opens* item) 1)))
           0)))

(defpf lookup-item (item) (pf-item-node item))

(defpf check-item (item subsys type) (pf-check-item item (logand subsys #xFF) (logand type #xFF)))

(defpf item-opened (task item)
  (cond ((= (pf-check-item task +kernel-node+ +task-node+) 0) +err-baditem+)
        ((and (/= (pf-item-node item) 0) (> (aref *pf-item-opens* item) 0)) 0)
        (t +err-notfound+)))

;;; ---- semaphores ------------------------------------------------------------------------

(defpf lock-item (item flags)
  (let ((s (pf-check-item item +kernel-node+ +semaphore-node+)))
    (declare (type u32 s))
    (cond
      ((= s 0) +err-baditem+)
      ((/= (logand flags #xFFFFFFFE) 0) +err-lockflags+)        ; SEM_WAIT alone
      ((= (pf-r32 (+ s +sem-bit+)) 0)
       (pf-w32 (+ s +sem-bit+) 1)
       (pf-w32 (+ s +sem-nest+) 1)
       (pf-w32 (+ s +sem-owner+) (wrap 32 (pf-task-item)))
       1)
      ;; held: by the caller, as there is no other task
      (t (pf-w32 (+ s +sem-nest+) (+ (pf-r32 (+ s +sem-nest+)) 1))
         1))))

(defpf unlock-item (item)
  (let ((s (pf-check-item item +kernel-node+ +semaphore-node+)))
    (declare (type u32 s))
    (cond
      ((= s 0) +err-baditem+)
      ((/= (pf-r32 (+ s +sem-owner+)) (wrap 32 (pf-task-item))) +err-notowner+)
      (t (let ((n (- (pf-r32 (+ s +sem-nest+)) 1)))
           (declare (type u32 n))
           (pf-w32 (+ s +sem-nest+) n)
           (when (= n 0)
             (pf-w32 (+ s +sem-bit+) 0)
             (pf-w32 (+ s +sem-owner+) #xFFFFFFFF))
           0)))))

;;; ---- signals ---------------------------------------------------------------------------
;;; A task's t_WaitBits, t_SigBits and t_AllocatedSigs ([3DOKIT]). Bits 0-7 are
;;; the system's and every task has them.

(defconstant +t-waitbits+ #x30)
(defconstant +t-sigbits+ #x34)
(defconstant +t-allocated+ #x38)
(defconstant +sigf-abort+ 4)

(defpf alloc-signal (sigs)
  (let ((have (pf-r32 (+ *pf-task* +t-allocated+))))
    (declare (type u32 have))
    (cond
      ((/= sigs 0)
       (cond ((/= (logand sigs #x800000FF) 0) +err-illegalsignal+)
             ((/= (logand sigs have) 0) 0)
             (t (pf-w32 (+ *pf-task* +t-allocated+) (logior have sigs))
                sigs)))
      ((= have #x7FFFFFFF) 0)
      (t (let ((bit #x40000000))
           (declare (type u32 bit))
           (loop while (/= (logand bit have) 0) do (setq bit (ash bit -1)))
           (pf-w32 (+ *pf-task* +t-allocated+) (logior have bit))
           (pf-w32 (+ *pf-task* +t-sigbits+) (logand (pf-r32 (+ *pf-task* +t-sigbits+)) (logxor bit #xFFFFFFFF)))
           bit)))))

(defpf free-signal (sigs)
  (let ((have (pf-r32 (+ *pf-task* +t-allocated+))))
    (declare (type u32 have))
    (if (or (/= (logand sigs #x800000FF) 0) (/= (logand sigs (logxor have #xFFFFFFFF)) 0))
        +err-illegalsignal+
        (progn (pf-w32 (+ *pf-task* +t-allocated+) (logand have (logxor sigs #xFFFFFFFF)))
               0))))

(defpf send-signal (task sigs)
  (cond
    ((and (/= task 0) (/= (wrap 32 task) (wrap 32 (pf-task-item)))) +err-baditem+)
    ;; the system's bits are a privileged task's to send, and this task's privilege is not modelled
    ((/= (logand sigs #xFF) 0) (pf-refuse "SendSignal of the system's signals is not implemented") 0)
    ((/= (logand sigs #x80000000) 0) +err-illegalsignal+)
    (t (when (= (logand sigs (logxor (pf-r32 (+ *pf-task* +t-allocated+)) #xFFFFFFFF)) 0)
         (pf-w32 (+ *pf-task* +t-sigbits+) (logior (pf-r32 (+ *pf-task* +t-sigbits+)) sigs)))
       0)))

(defpf wait-signal (sigs)
  (if (/= (logand sigs (logxor (pf-r32 (+ *pf-task* +t-allocated+)) #xFFFFFFFF)) 0)
      +err-illegalsignal+
      (let* ((wait (logior sigs +sigf-abort+))
             (got (logand (pf-r32 (+ *pf-task* +t-sigbits+)) wait)))
        (declare (type u32 wait got))
        (if (= got 0)
            (progn
              (pf-w32 (+ *pf-task* +t-waitbits+) wait)
              (pf-refuse "WaitSignal " (hex sigs 8) " would wait for ever: threads, timers and IO are not implemented")
              0)
            (progn
              (pf-w32 (+ *pf-task* +t-sigbits+) (logand (pf-r32 (+ *pf-task* +t-sigbits+)) (logxor got #xFFFFFFFF)))
              got)))))

;; with one task the ready queue is empty: the caller goes on
(defpf yield () nil)

;;; ---- memory ----------------------------------------------------------------------------
;;; The lists argument names whose memory it is. There is one task, so its
;;; t_FreeMemoryLists is the only one that a call may name.

(declaim (type u32 *pf-memlists*))
(defparameter *pf-memlists* 0)

(defpf alloc-mem-from-mem-lists (lists size flags)
  (if (/= lists *pf-memlists*)
      (progn (pf-refuse "AllocMem from memory lists at " (hex lists 8) " that are not the task's") 0)
      (pf-alloc size flags)))

(defpf free-mem-to-mem-lists (lists p size)
  (if (/= lists *pf-memlists*)
      (pf-refuse "FreeMem to memory lists at " (hex lists 8) " that are not the task's")
      (pf-free p size)))

(defpf get-page-size (flags)
  (cond ((= (logand flags +memtype-vram+) 0) +dram-page+)
        ((= (logand flags +memtype-syspage+) 0) +vram-own-page+)
        (t +vram-page+)))

(defmacro pf-with-ram (((a n) &rest more) call &body body)
  "run BODY when each range is in DRAM or VRAM, else refuse CALL"
  `(if (not (pf-ram-p ,a ,n))
       (progn (pf-refuse ,call ": the " (udec ,n) " bytes at " (hex ,a 8) " are not in DRAM or VRAM") 0)
       ,(if more `(pf-with-ram ,more ,call ,@body) `(progn ,@body))))

(defpf pf-memset (p c n)
  (pf-with-ram ((p n)) "memset"
    (dotimes (i n) (pf-w8 (+ p i) (logand (wrap 32 c) #xFF)))
    p))

;; ranges that overlap are copied right, as the 1993 kernel does ([3DOKIT]), so from the end when S is below D
(defpf pf-memcpy (d s n)
  (pf-with-ram ((d n) (s n)) "memcpy"
    (if (< s d)
        (let ((i n))
          (declare (type u32 i))
          (loop while (> i 0) do
            (setq i (- i 1))
            (pf-w8 (+ d i) (pf-r8 (+ s i)))))
        (dotimes (i n) (pf-w8 (+ d i) (pf-r8 (+ s i)))))
    d))

;;; ---- lists -----------------------------------------------------------------------------

(defpf init-list (list name)
  (pf-with-ram ((list +list-size+)) "InitList"
    (pf-list-init list name)))

(defpf add-head (list node)
  (pf-with-ram ((list +list-size+) (node 12)) "AddHead" (pf-add-head list node)))

(defpf add-tail (list node)
  (pf-with-ram ((list +list-size+) (node 12)) "AddTail" (pf-add-tail list node)))

(defpf insert-node-from-tail (list node)
  (pf-with-ram ((list +list-size+) (node 12)) "InsertNodeFromTail" (pf-insert-from-tail list node)))

(defpf rem-head (list)
  (pf-with-ram ((list +list-size+)) "RemHead" (pf-rem-head list)))

(defpf rem-tail (list)
  (pf-with-ram ((list +list-size+)) "RemTail" (pf-rem-tail list)))

(defpf rem-node (node)
  (pf-with-ram ((node 12)) "RemNode" (pf-rem-node node)))

;;; ---- the program's start and end --------------------------------------------------------

;; Kernel -120, which a program's startup calls before main with argc and argv:
;; it parses a command line that CreateTask left at the stack's top. A booted
;; program has none (a 0 there), and argc and argv stay as they are
(defpf startup (argc argv)
  (when (/= (pf-r32 (portfolio-sp)) 0)
    (pf-refuse "a command line for the program's startup is not implemented")))

(defpf exit-program (status)
  (pf-halt +pf-halt-exit+ (wrap 32 status)))

(defpf exit-task (status)
  (pf-halt +pf-halt-exit+ (wrap 32 status)))

;;; ---- the debug console -------------------------------------------------------------------

(declaim (type u32 *pf-va*))
(defparameter *pf-va* 0)

(defun pf-next-va ()
  (let ((i *pf-va*))
    (declare (type u32 i))
    (setq *pf-va* (+ i 1))
    (portfolio-arg i)))

(defconstant +pf-print-max+ 4096)       ; a longer format or %s is refused

(defun pf-printf (fmt)
  "the string at FMT, whose end the caller has found, with %d, %u, %x, %c, %s and %%, its arguments from word 1 of the
  call"
  (declare (type u32 fmt))
  (setq *pf-va* 1)
  (let ((i 0) (go 1))
    (declare (type u32 i) (type u8 go))
    (loop while (= go 1) do
      (let ((c (pf-r8 (+ fmt i))))
        (declare (type u8 c))
        (setq i (+ i 1))
        (cond
          ((= c 0) (setq go 0))
          ((/= c 37) (host-write-char c))
          (t
           (let ((f (pf-r8 (+ fmt i))))
             (declare (type u8 f))
             (setq i (+ i 1))
             (cond ((= f 37) (host-write-char 37))
                   ((= f 100) (host-write-dec (sext 32 (pf-next-va))))
                   ((= f 117) (host-write-udec (pf-next-va)))
                   ((= f 120) (let ((v (pf-next-va)))
                                (declare (type u32 v))
                                (let ((digits 1))
                                  (declare (type u32 digits))
                                  (loop while (and (< digits 8) (/= (ash v (- (* 4 digits))) 0))
                                        do (setq digits (+ digits 1)))
                                  (host-write-hex v digits))))
                   ((= f 99) (host-write-char (logand (pf-next-va) #xFF)))
                   ((= f 115) (let ((s (pf-next-va)))
                                (declare (type u32 s))
                                (let ((n (pf-strlen s +pf-print-max+)))
                                  (declare (type u32 n))
                                  (if (= n +pf-no-string+)
                                      (progn (host-newline)
                                             (pf-refuse "kprintf: the string of %s at " (hex s 8)
                                                        " leaves DRAM and VRAM or is longer than " (udec +pf-print-max+)
                                                        " bytes")
                                             (setq go 0))
                                      (host-write-bytes s n)))))
                   (t (host-newline)
                      (pf-refuse "kprintf: a format other than %d %u %x %c %s %% is not implemented")
                      (setq go 0)))))))))
  nil)

(defpf kprintf (fmt)
  (pf-with-string (n fmt +pf-print-max+) "kprintf" (pf-printf fmt) n))
