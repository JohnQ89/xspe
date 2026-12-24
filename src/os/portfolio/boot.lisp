;;;; boot.lisp - Portfolio's start: its folios and the program's task, then a program loaded and entered.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The kernel's own structures go in an area that the board gives. The program's
;;;; image is at the load address, its stack at the top of DRAM, and DRAM between
;;;; them and all VRAM are what AllocMem gives. At the entry ([3DOKIT] pf_os.cpp)
;;;; r5 is argc, r6 argv and r7 KernelBase. A return from the entry exits.
;;;;
;;;; A disc is booted by loading LaunchMe from its root: a console runs its own
;;;; kernel and shell first, and their scripts, which are not implemented.

(in-package :os.portfolio)

(defconstant +kb-memfreelists+ #x74)    ; [3DOKIT] pf.h
(defconstant +kb-currenttask+ #x98)
(defconstant +t-stackbase+ #x3C)
(defconstant +t-stacksize+ #x40)
(defconstant +t-memlists+ #xA8)
(defconstant +task-size+ #xDC)

(declaim (type u32 *pf-exit-trap* *pf-names*))
(defparameter *pf-exit-trap* 0)
(defparameter *pf-names* 0)

(defmacro pf-name (s)
  "the address of the C string S in the kernel's memory"
  `(let ((a (pf-os-alloc ,(+ (length s) 1))))
     (declare (type u32 a))
     (when (/= a 0) (put-literal a ,s))
     a))

(defun pf-boot (os os-size dram dram-size vram vram-size)
  "start Portfolio over the board's memory: its own area of OS-SIZE bytes at OS, in DRAM -> 0, 1 (said) on failure"
  (declare (type u32 os os-size dram dram-size vram vram-size))
  (setq *pf-halted* 0 *pf-status* 0 *pf-disc* 0 *pf-blk-count* 0
        *pf-dram* dram *pf-dram-end* (+ dram dram-size)
        *pf-vram* vram *pf-vram-end* (+ vram vram-size)
        *pf-os-next* os *pf-os-end* (+ os os-size))
  (dotimes (i +pf-items+)
    (setf (aref *pf-item-nodes* i) 0
          (aref *pf-item-blocks* i) 0
          (aref *pf-item-opens* i) 0))
  ;; the task, before anything is owned
  (setq *pf-task* (pf-os-alloc +task-size+))
  (pf-node-init *pf-task* +kernel-node+ +task-node+ 100 +task-size+ 0)
  (pf-item-adopt *pf-task*)
  (pf-w32 (+ *pf-task* +t-allocated+) #xFF)
  (setq *pf-memlists* (pf-os-alloc +list-size+))
  (pf-list-init *pf-memlists* (pf-name "task"))
  (pf-w32 (+ *pf-task* +t-memlists+) *pf-memlists*)
  (pf-node-name *pf-task* (pf-name "LaunchMe"))
  ;; the folios, by the names that FindFolio asks for
  (pf-make-folio +pf-kernel+ #.(pf-folio-slots 1) (pf-name "Kernel"))
  (pf-make-folio +pf-graphics+ #.(pf-folio-slots 2) (pf-name "Graphics"))
  (pf-make-folio +pf-file+ #.(pf-folio-slots 3) (pf-name "File"))
  (pf-make-folio +pf-audio+ #.(pf-folio-slots 4) (pf-name "audio"))
  (pf-make-folio +pf-math+ #.(pf-folio-slots 5) (pf-name "Operamath"))
  ;; no International folio: no source gives the name that FindItem would ask for
  (let ((kb (pf-folio-base +pf-kernel+)))
    (declare (type u32 kb))
    (pf-w32 (+ kb +kb-currenttask+) *pf-task*)
    (let ((free (pf-os-alloc +list-size+)))
      (declare (type u32 free))
      (pf-list-init free (pf-name "MemFreeLists"))
      (pf-w32 (+ kb +kb-memfreelists+) free)))
  (setq *pf-exit-trap* (pf-make-trap #x11))
  (if (= *pf-halted* 0) 0 1))

(defun pf-load-program (buf size base)
  "load the AIF image at BUF to BASE and enter it, after PF-BOOT -> 0, or 1 (said)"
  (declare (type u32 buf size base))
  (let* ((top (- *pf-dram-end* 16))
         (room (if (> top (+ base +pf-default-stack+)) (- top base +pf-default-stack+) 0)))
    (declare (type u32 top room))
    (if (/= (pf-load-aif buf size base room) 0)
        1
        (let ((sl (- top *pf-stack-size*)))
          (declare (type u32 sl))
          (if (or (> *pf-stack-size* (- top base)) (< sl *pf-image-end*))
              (progn (say 0 "portfolio: no room in DRAM for a stack of " (udec *pf-stack-size*) " bytes") 1)
              (let ((argv (pf-os-alloc 8))
                    (name (pf-name "LaunchMe")))
                (declare (type u32 argv name))
                (setq *pf-heap* *pf-image-end* *pf-heap-end* sl)
                (pf-w32 (+ *pf-task* +t-stackbase+) sl)
                (pf-w32 (+ *pf-task* +t-stacksize+) *pf-stack-size*)
                (pf-w32 argv name)
                (pf-w32 (+ argv 4) 0)
                (pf-w32 top 0)          ; no command line (the kernel's startup, Kernel -120)
                (say 1 "portfolio: program at " (hex base 8) ", " (udec size) " bytes, stack "
                     (udec *pf-stack-size*) ", KernelBase " (hex (pf-folio-base +pf-kernel+) 8))
                (portfolio-enter base 1 argv (pf-folio-base +pf-kernel+) top sl *pf-exit-trap*)
                0))))))

(defconstant +pf-launch-max+ #x200000)

(defun pf-boot-disc (base)
  "load LaunchMe from the root of the disc that PF-DISC-OPEN read to BASE and enter it -> 0, or 1 (said)"
  (declare (type u32 base))
  (let ((name (stage-alloc 16)))
    (declare (type u32 name))
    (put-literal name "LaunchMe")
    (cond
      ((= *pf-disc* 0) (say 0 "portfolio: no Opera volume is open") 1)
      ((= (pf-lookup name 8) 0) (say 0 "portfolio: the disc has no LaunchMe") 1)
      ((or (= *pf-ent-size* 0) (> *pf-ent-size* +pf-launch-max+))
       (say 0 "portfolio: LaunchMe is " (udec *pf-ent-size*) " bytes, which does not fit DRAM") 1)
      (t
       (let* ((size *pf-ent-size*)
              (first *pf-ent-block*)
              (blocks (ash (+ size (- +opera-block+ 1)) -11))
              (buf (stage-alloc (* blocks +opera-block+)))
              (ok 1))
         (declare (type u32 size first blocks buf) (type u8 ok))
         (if (= buf 0)
             (progn (say 0 "portfolio: no staging for LaunchMe") 1)
             (progn
               (dotimes (i blocks)
                 (when (= ok 1)
                   (setq ok (pf-read-block (+ first i) (+ buf (* i +opera-block+))))))
               (if (= ok 0) 1 (pf-load-program buf size base)))))))))
