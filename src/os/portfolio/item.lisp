;;;; item.lisp - Portfolio's items and their nodes, the folios and their vector tables, and DEFPF.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; An ItemNode (nodes.h) is: next, previous (+0, +4), subsystem, type, priority
;;;; and flags (+8 to +11), size (+12), name (+16), version and revision (+20,
;;;; +21), item number (+24), owner (+28), 36 bytes ([3DOKIT]). A folio is one,
;;;; with its functions' addresses in words below it. The item numbers are not a
;;;; console's.

(in-package :os.portfolio)

;;; ---- DEFPF ---------------------------------------------------------------------------
;;; (defpf lisp-name (parameter ...) body...) implements the call that svc.lisp
;;; declares as LISP-NAME: the parameters are the declared arguments by their
;;; place, and the body's value is the result when the call has one. A call with
;;; no DEFPF is refused by name (dispatch.lisp).

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *pf-implemented* nil "the numbers of the calls with a DEFPF"))

(defmacro defpf (lisp-name params &body body)
  (let* ((d (or (svc-decl-by-name lisp-name) (error "DEFPF ~(~A~): svc.lisp declares no such call" lisp-name)))
         (number (first d))
         (plist (fourth d))
         (args (getf plist :args))
         (fn (intern (format nil "PF/~A" (symbol-name lisp-name)))))
    (when (eq (getf plist :signature) :unknown)
      (error "DEFPF ~(~A~): its arguments are not declared" lisp-name))
    (unless (= (length params) (length args))
      (error "DEFPF ~(~A~): ~D parameters, and it has ~D arguments" lisp-name (length params) (length args)))
    (let ((binds (loop for p in params for a in args for i from 0
                       collect (list p (if (eq (second a) 's32)
                                           `(sext 32 (portfolio-arg ,i))
                                           `(portfolio-arg ,i)))))
          (decls (loop for p in params for a in args
                       collect `(type ,(second a) ,p))))
      `(progn
         (eval-when (:compile-toplevel :load-toplevel :execute)
           (pushnew ,number *pf-implemented*))
         (defun ,fn ()
           (let ,binds
             (declare ,@decls (ignorable ,@params))
             ,(if (eq (getf plist :ret) 'void)
                  `(progn ,@body nil)
                  `(portfolio-set-result (wrap 32 (progn ,@body))))))))))

;;; ---- errors --------------------------------------------------------------------------
;;; The kernel's Err values as [3DOKIT] gives them; an Err is negative.

(defconstant +err-baditem+       #xD57B9001)
(defconstant +err-badtagval+     #xD57B9003)
(defconstant +err-notpriv+       #xD57B9004)
(defconstant +err-notfound+      #xD57B9005)
(defconstant +err-nomem+         #xD57B9006)
(defconstant +err-aborted+       #xD57B900A)
(defconstant +err-notowner+      #xD57B9012)
(defconstant +err-illegalsignal+ #xD57B9116)
;; what LockItem answers to flags it does not take; [3DOKIT] gives it no name
(defconstant +err-lockflags+     #xD57B9117)

;;; ---- guest strings -------------------------------------------------------------------

(defconstant +pf-no-string+ #xFFFFFFFF)
(defconstant +pf-name-max+ 127)         ; what an item's block has room for

(defun pf-strlen (a max)
  "the length of the string at A, +PF-NO-STRING+ when it leaves the RAM or has no NUL after MAX bytes; it says nothing"
  (declare (type u32 a max))
  (let ((n 0) (go 1))
    (declare (type u32 n) (type u8 go))
    (loop while (= go 1) do
      (cond ((or (> n max) (not (pf-ram-p a (+ n 1)))) (setq n +pf-no-string+ go 0))
            ((= (pf-r8 (+ a n)) 0) (setq go 0))
            (t (setq n (+ n 1)))))
    n))

(defmacro pf-with-string ((len a max) call &body body)
  "run BODY with LEN the length of the string at A, else refuse CALL -> 0"
  `(let ((,len (pf-strlen ,a ,max)))
     (declare (type u32 ,len))
     (if (= ,len +pf-no-string+)
         (progn (pf-refuse ,call ": the string at " (hex ,a 8) " leaves DRAM and VRAM or is longer than " (udec ,max)
                           " bytes")
                0)
         (progn ,@body))))

(defun pf-same-name-p (a b)
  "the strings at A and B, letter case aside"
  (declare (type u32 a b))
  (let ((i 0) (same 1) (go 1))
    (declare (type u32 i) (type u8 same go))
    (loop while (= go 1) do
      (let ((x (upcase8 (pf-r8 (wrap 32 (+ a i))))) (y (upcase8 (pf-r8 (wrap 32 (+ b i))))))
        (declare (type u8 x y))
        (cond ((/= x y) (setq same 0 go 0))
              ((or (= x 0) (>= i 255)) (setq go 0))
              (t (setq i (+ i 1))))))
    (= same 1)))

;;; ---- items ---------------------------------------------------------------------------

(defconstant +pf-items+ 128)
(defconstant +item-block+ 256)          ; a node, then its name at +128
(defconstant +item-name+ 128)
(defconstant +kernel-node+ 1)
(defconstant +folio-node+ 4)
(defconstant +task-node+ 5)
(defconstant +semaphore-node+ 7)

(declaim (type (simple-array u32 (128)) *pf-item-nodes* *pf-item-blocks* *pf-item-opens*))
(defparameter *pf-item-nodes* (make-array 128 :element-type 'u32 :initial-element 0))
(defparameter *pf-item-blocks* (make-array 128 :element-type 'u32 :initial-element 0))
(defparameter *pf-item-opens* (make-array 128 :element-type 'u32 :initial-element 0))
(declaim (type u32 *pf-task*))
(defparameter *pf-task* 0)              ; the one task's node

(defun pf-item-node (item)
  "the node of ITEM, 0 when there is no such item"
  (declare (type s32 item))
  (if (and (> item 0) (< item +pf-items+))
      (aref *pf-item-nodes* item)
      0))

(defun pf-task-item ()
  (sext 32 (pf-r32 (+ *pf-task* 24))))

(defun pf-node-init (node subsys type pri size item)
  (declare (type u32 node subsys type pri size item))
  (pf-w8 (+ node 8) subsys)
  (pf-w8 (+ node 9) type)
  (pf-w8 (+ node 10) pri)
  (pf-w8 (+ node 11) #x10)              ; NODE_ITEMVALID
  (pf-w32 (+ node 12) size)
  (pf-w32 (+ node 24) item)
  nil)

(defun pf-node-name (node name)
  "NODE's name is the string at NAME (copied by the caller)"
  (declare (type u32 node name))
  (pf-w32 (+ node 16) name)
  (pf-w8 (+ node 11) (logior (pf-r8 (+ node 11)) #x80))         ; NODE_NAMEVALID
  nil)

(defun pf-item-slot ()
  "a free item number, 0 (said) when all are in use"
  (let ((found 0) (i 1))
    (declare (type u32 found i))
    (loop while (and (= found 0) (< i +pf-items+)) do
      (when (= (aref *pf-item-nodes* i) 0) (setq found i))
      (setq i (+ i 1)))
    (when (= found 0) (pf-refuse "more than " (udec (- +pf-items+ 1)) " items"))
    found))

(defun pf-item-adopt (node)
  "give the node at NODE, outside the item blocks, an item number -> it"
  (declare (type u32 node))
  (let ((i (pf-item-slot)))
    (declare (type u32 i))
    (when (/= i 0)
      (setf (aref *pf-item-nodes* i) node)
      (pf-w32 (+ node 24) i))
    i))

(defun pf-item-new (subsys type pri size name)
  "a new item of SIZE bytes owned by the task, with a copy of the string at NAME (0: none), which the caller has
  checked -> its number, 0 on failure"
  (declare (type u32 subsys type pri size name))
  (let ((i (pf-item-slot)))
    (declare (type u32 i))
    (when (/= i 0)
      (when (= (aref *pf-item-blocks* i) 0)
        (setf (aref *pf-item-blocks* i) (pf-os-alloc +item-block+)))
      (let ((node (aref *pf-item-blocks* i)))
        (declare (type u32 node))
        (if (= node 0)
            (setq i 0)
            (progn
              (dotimes (k +item-block+) (pf-w8 (+ node k) 0))
              (pf-node-init node subsys type pri size i)
              (pf-w32 (+ node 28) (pf-r32 (+ *pf-task* 24)))
              (when (/= name 0)
                (let ((n (pf-strlen name +pf-name-max+)))
                  (declare (type u32 n))
                  (dotimes (k n) (pf-w8 (+ node +item-name+ k) (pf-r8 (+ name k))))
                  (pf-node-name node (+ node +item-name+))))
              (setf (aref *pf-item-nodes* i) node
                    (aref *pf-item-opens* i) 0)))))
    i))

(defun pf-item-free (item)
  (declare (type s32 item))
  (setf (aref *pf-item-nodes* item) 0
        (aref *pf-item-opens* item) 0)
  nil)

(defun pf-check-item (item subsys type)
  "the node of ITEM when it is of SUBSYS and TYPE, else 0"
  (declare (type s32 item) (type u32 subsys type))
  (let ((n (pf-item-node item)))
    (declare (type u32 n))
    (if (and (/= n 0) (= (pf-r8 (+ n 8)) subsys) (= (pf-r8 (+ n 9)) type))
        n
        0)))

(defun pf-find-named (subsys type name)
  "the item of SUBSYS and TYPE whose name is the string at NAME, 0 when none"
  (declare (type u32 subsys type name))
  (let ((found 0) (i 1))
    (declare (type u32 found i))
    (loop while (and (= found 0) (< i +pf-items+)) do
      (let ((n (pf-item-node (sext 32 i))))
        (declare (type u32 n))
        (when (and (/= n 0) (= (pf-r8 (+ n 8)) subsys) (= (pf-r8 (+ n 9)) type)
                   (/= (pf-r32 (+ n 16)) 0) (pf-same-name-p (pf-r32 (+ n 16)) name))
          (setq found i)))
      (setq i (+ i 1)))
    found))

;;; ---- folios ---------------------------------------------------------------------------

;; the lowest word below each folio's base is the function at its last offset
(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun pf-folio-slots (folio)
    "the number of vectors up to FOLIO's last declared one"
    (loop for d in *svc-decls*
          for n = (first d)
          when (and (>= n #xF00000) (= (logand (ash n -16) 15) folio))
            maximize (logand n #xFFFF))))

(defconstant +pf-trap-bytes+ 8)

(declaim (type (simple-array u32 (16)) *pf-folio-bases*))
(defparameter *pf-folio-bases* (make-array 16 :element-type 'u32 :initial-element 0))

(defun pf-folio-base (folio)
  (declare (type u32 folio))
  (aref *pf-folio-bases* folio))

(defun pf-make-trap (number)
  "a trap for software interrupt NUMBER in the kernel's memory -> its address"
  (declare (type u32 number))
  (let ((a (pf-os-alloc +pf-trap-bytes+)))
    (declare (type u32 a))
    (when (/= a 0) (portfolio-write-trap a number))
    a))

(defun pf-make-folio (folio slots name)
  "folio FOLIO with SLOTS vectors and the name at NAME: its node, an item, and a trap below it for each vector"
  (declare (type u32 folio slots name))
  (let ((block (pf-os-alloc (+ (* 4 slots) #x120))))
    (declare (type u32 block))
    (when (/= block 0)
      (let ((base (logand (+ block (* 4 slots) 3) #xFFFFFFFC)))
        (declare (type u32 base))
        (pf-node-init base +kernel-node+ +folio-node+ 0 #x100 0)
        (pf-node-name base name)
        (pf-item-adopt base)
        (dotimes (k slots)
          (pf-w32 (- base (* 4 (+ k 1)))
                  (pf-make-trap (logior #xF00000 (ash folio 16) (+ k 1)))))
        (setf (aref *pf-folio-bases* folio) base))))
  nil)
