;;;; mem.lisp - Portfolio's guest memory: big-endian access, refusals, lists and the allocator.
;;;; SPDX-License-Identifier: GPL-3.0-or-later AND MIT
;;;;
;;;; Lists (list.h's List: a node, then an anchor whose halves are pseudo-nodes)
;;;; and the memory flags are as [3DOKIT] gives them from the 1993 kernel. The
;;;; allocator is not the kernel's: Portfolio gives a task whole pages and keeps
;;;; its free fragments inside guest memory, and this one keeps a table, rounds
;;;; to 16 bytes and takes DRAM before VRAM. A program's addresses differ from a
;;;; console's (README.md, "Gaps").
;;;;
;;;; PF-LIST-INIT, PF-INSERT-BEFORE, PF-REM-NODE and PF-INSERT-FROM-TAIL make the
;;;; stores of 3dokit's runtime/pf_kernel.cpp in its order, and are derived from it:
;;;;
;;;;   Copyright (c) 2026 Samuele Voltan
;;;;
;;;;   Permission is hereby granted, free of charge, to any person obtaining a copy
;;;;   of this software and associated documentation files (the "Software"), to deal
;;;;   in the Software without restriction, including without limitation the rights
;;;;   to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
;;;;   copies of the Software, and to permit persons to whom the Software is
;;;;   furnished to do so, subject to the following conditions:
;;;;
;;;;   The above copyright notice and this permission notice shall be included in all
;;;;   copies or substantial portions of the Software.
;;;;
;;;;   THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
;;;;   IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
;;;;   FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
;;;;   AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
;;;;   LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
;;;;   OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
;;;;   SOFTWARE.

(in-package :os.portfolio)

(defconstant +pf-halt-exit+ 1)
(defconstant +pf-halt-refused+ 2)

(declaim (type u8 *pf-halted*)
         (type u32 *pf-status*))
(defparameter *pf-halted* 0)
(defparameter *pf-status* 0)

(defun pf-halt (reason status)
  (declare (type u32 reason status))
  (setq *pf-halted* (wrap 8 reason) *pf-status* status)
  (portfolio-halt reason status)
  nil)

;; say why, one time, and stop the program: a call that is not implemented never answers. What the
;; same call would refuse after that follows from the first and is not said
(defmacro pf-refuse (&rest items)
  `(when (= *pf-halted* 0)
     (say 0 "portfolio: refused: " ,@items)
     (pf-halt +pf-halt-refused+ 0)))

;;; ---- the board's memory -------------------------------------------------------------

(declaim (type u32 *pf-dram* *pf-dram-end* *pf-vram* *pf-vram-end* *pf-os-next* *pf-os-end*))
(defparameter *pf-dram* 0)
(defparameter *pf-dram-end* 0)
(defparameter *pf-vram* 0)
(defparameter *pf-vram-end* 0)
(defparameter *pf-os-next* 0)          ; Portfolio's own structures, taken once at boot and by items
(defparameter *pf-os-end* 0)

(defun pf-ram-p (a n)
  "are the N bytes at A all in DRAM, or all in VRAM?"
  (declare (type u32 a n))
  (let ((end (+ a n)))
    (declare (type u64 end))
    (or (and (>= a *pf-dram*) (<= end *pf-dram-end*))
        (and (>= a *pf-vram*) (<= end *pf-vram-end*)))))

;;; Core's flat memory also holds what the board keeps for itself (its ROM, the screen, the
;;; staging), and on a 32-bit host an address can be the host's own. So every access at an
;;; address that a program may have written goes through these four, which stop it outside
;;; the RAM. PF-S8 and PF-S32 read the staging, whose addresses are ours.

(declaim (type u32 *pf-call*))
(defparameter *pf-call* 0)             ; the number of the call that is running

(defun pf-in-ram (a n)
  "are the N bytes at A in DRAM or VRAM? If not, the program is stopped, by the call's name, and the rest of the call
  reads 0 and writes nothing"
  (declare (type u32 a n))
  (cond
    ((/= *pf-halted* 0) nil)
    ((pf-ram-p a n) t)
    (t (when (>= *fmt-verbose* 0)
         (host-write-string "portfolio: refused: ")
         (pf-say-call *pf-call*))
       (say 0 ": the address " (hex a 8) " is not in DRAM or VRAM")
       (pf-halt +pf-halt-refused+ *pf-call*)
       nil)))

(defun pf-r8 (a)
  (declare (type u32 a))
  (if (pf-in-ram a 1) (mem-read 8 a) 0))
(defun pf-r32 (a)
  (declare (type u32 a))
  (if (pf-in-ram a 4) (mem-read 32 a :be) 0))
(defun pf-w8 (a v)
  (declare (type u32 a v))
  (when (pf-in-ram a 1) (mem-write 8 a (wrap 8 v)))
  nil)
(defun pf-w32 (a v)
  (declare (type u32 a v))
  (when (pf-in-ram a 4) (mem-write 32 a v :be))
  nil)

(defun pf-s8 (a)
  (declare (type u32 a))
  (mem-read 8 a))
(defun pf-s32 (a)
  (declare (type u32 a))
  (mem-read 32 a :be))

(defun pf-os-alloc (n)
  "N zeroed bytes of Portfolio's own area -> their address, 0 (said) when it is full"
  (declare (type u32 n))
  (let ((a *pf-os-next*) (end (+ *pf-os-next* (logand (+ n 15) #xFFFFFFF0))))
    (declare (type u32 a end))
    (if (> end *pf-os-end*)
        (progn (pf-refuse "the kernel's own memory is full") 0)
        (progn
          (dotimes (i n) (pf-w8 (+ a i) 0))
          (setq *pf-os-next* end)
          a))))

;;; ---- lists ---------------------------------------------------------------------------

(defconstant +list-head+ #x14)
(defconstant +list-tail+ #x18)
(defconstant +list-last+ #x1C)
(defconstant +list-size+ #x20)
(defconstant +pf-list-max+ 65536)       ; a walk of more nodes is refused: the links make a ring

(defun pf-list-init (l name)
  (declare (type u32 l name))
  (pf-w8 (+ l 8) 1)                             ; KERNELNODE
  (pf-w8 (+ l 9) 2)                             ; LISTNODE
  (pf-w8 (+ l 11) #x80)                         ; NODE_NAMEVALID
  (pf-w32 (+ l 12) +list-size+)
  (pf-w32 (+ l 16) name)
  (pf-w32 (+ l +list-head+) (+ l +list-tail+))
  (pf-w32 (+ l +list-tail+) 0)
  (pf-w32 (+ l +list-last+) (+ l +list-head+))
  nil)

(defun pf-insert-before (at n)
  (declare (type u32 at n))
  (let ((prev (pf-r32 (wrap 32 (+ at 4)))))
    (declare (type u32 prev))
    (pf-w32 n at)
    (pf-w32 (+ n 4) prev)
    (pf-w32 prev n)
    (pf-w32 (wrap 32 (+ at 4)) n))
  nil)

(defun pf-add-head (l n)
  (declare (type u32 l n))
  (pf-insert-before (pf-r32 (+ l +list-head+)) n))

(defun pf-add-tail (l n)
  (declare (type u32 l n))
  (pf-insert-before (+ l +list-tail+) n))

(defun pf-rem-head (l)
  (declare (type u32 l))
  (let ((n (pf-r32 (+ l +list-head+))))
    (declare (type u32 n))
    (if (= n (+ l +list-tail+))
        0
        (let ((next (pf-r32 n)))
          (declare (type u32 next))
          (pf-w32 (+ l +list-head+) next)
          (pf-w32 (wrap 32 (+ next 4)) (+ l +list-head+))
          n))))

(defun pf-rem-tail (l)
  (declare (type u32 l))
  (let ((n (pf-r32 (+ l +list-last+))))
    (declare (type u32 n))
    (if (= n (+ l +list-head+))
        0
        (let ((prev (pf-r32 (wrap 32 (+ n 4)))))
          (declare (type u32 prev))
          (pf-w32 (+ l +list-last+) prev)
          (pf-w32 prev (+ l +list-tail+))
          n))))

(defun pf-rem-node (n)
  (declare (type u32 n))
  (let ((next (pf-r32 n)) (prev (pf-r32 (+ n 4))))
    (declare (type u32 next prev))
    (when (/= next 0)
      (pf-w32 prev next)
      (pf-w32 (wrap 32 (+ next 4)) prev)
      (pf-w32 n 0)))
  nil)

(defun pf-insert-from-tail (l n)
  "after the last node whose priority is at least N's"
  (declare (type u32 l n))
  (let ((at (pf-r32 (+ l +list-last+))) (steps 0))
    (declare (type u32 at steps))
    (loop while (and (= *pf-halted* 0) (/= at (+ l +list-head+))
                     (< (pf-r8 (wrap 32 (+ at 10))) (pf-r8 (+ n 10))))
          do (setq at (pf-r32 (wrap 32 (+ at 4))) steps (+ steps 1))
             (when (> steps +pf-list-max+)
               (pf-refuse "InsertNodeFromTail: the list at " (hex l 8) " does not end in " (udec +pf-list-max+) " nodes")))
    (when (= *pf-halted* 0) (pf-insert-before (pf-r32 at) n)))
  nil)

;;; ---- the allocator -------------------------------------------------------------------

(defconstant +memtype-fill+   #x00000100)
(defconstant +memtype-mypool+ #x00000200)
(defconstant +memtype-vram+   #x00010000)
(defconstant +memtype-dma+    #x00020000)
(defconstant +memtype-cel+    #x00040000)
(defconstant +memtype-dram+   #x00080000)
(defconstant +memtype-syspage+ #x04000000) ; GetPageSize: the system's page, not VRAM's own
;; DRAM and VRAM are both DMA's and the cel engine's; the alignment, bank and
;; internal flags are refused
(defconstant +memtype-known+ #x000F03FF)

(defconstant +dram-page+ 32768)
(defconstant +vram-page+ 16384)
(defconstant +vram-own-page+ 2048)      ; the SPORT's VRAM page

(defconstant +pf-blocks+ 1024)
(declaim (type (simple-array u32 (1024)) *pf-blk-base* *pf-blk-size*)
         (type u32 *pf-blk-count* *pf-heap*))
(defparameter *pf-blk-base* (make-array 1024 :element-type 'u32 :initial-element 0))
(defparameter *pf-blk-size* (make-array 1024 :element-type 'u32 :initial-element 0))
(defparameter *pf-blk-count* 0)
(defparameter *pf-heap* 0)             ; the first DRAM address a program's allocations may take
(declaim (type u32 *pf-heap-end*))
(defparameter *pf-heap-end* 0)         ; and the end of them: the stack's bottom

(defun pf-fit (lo hi n)
  "the first address in [LO, HI) with N bytes free, 0 when there is none"
  (declare (type u32 lo hi n))
  (let ((c (logand (+ lo 15) #xFFFFFFF0)) (moved 1))
    (declare (type u32 c) (type u8 moved))
    (loop while (= moved 1) do
      (setq moved 0)
      (dotimes (i *pf-blk-count*)
        (let ((b (aref *pf-blk-base* i)) (s (aref *pf-blk-size* i)))
          (declare (type u32 b s))
          (when (and (< c (+ b s)) (< b (+ c n)))
            (setq c (+ b s) moved 1)))))
    (if (<= (+ c n) hi) c 0)))

(defun pf-alloc (size flags)
  "SIZE bytes of the memory that FLAGS asks for -> their address, 0 when there are none"
  (declare (type s32 size) (type u32 flags))
  (cond
    ((/= (logand flags (logxor +memtype-known+ #xFFFFFFFF)) 0)
     (pf-refuse "AllocMem: memory flags " (hex flags 8) " (alignment and bank flags are not implemented)")
     0)
    ((or (<= size 0) (> size #x400000)) 0)
    ((>= *pf-blk-count* +pf-blocks+)
     (pf-refuse "AllocMem: more than " (udec +pf-blocks+) " blocks")
     0)
    (t
     (let ((n (logand (+ size 15) #xFFFFFFF0)) (a 0))
       (declare (type u32 n a))
       (when (= (logand flags +memtype-vram+) 0)
         (setq a (pf-fit *pf-heap* *pf-heap-end* n)))
       (when (and (= a 0) (= (logand flags +memtype-dram+) 0))
         (setq a (pf-fit *pf-vram* *pf-vram-end* n)))
       (when (/= a 0)
         (setf (aref *pf-blk-base* *pf-blk-count*) a
               (aref *pf-blk-size* *pf-blk-count*) n)
         (setq *pf-blk-count* (+ *pf-blk-count* 1))
         (when (/= (logand flags +memtype-fill+) 0)
           (dotimes (i n) (pf-w8 (+ a i) (logand flags #xFF)))))
       a))))

(defun pf-free (a size)
  (declare (type u32 a) (type s32 size))
  (when (/= a 0)
    (let ((n (logand (+ (wrap 32 size) 15) #xFFFFFFF0)) (at -1))
      (declare (type u32 n) (type s32 at))
      (dotimes (i *pf-blk-count*)
        (when (and (= (aref *pf-blk-base* i) a) (= (aref *pf-blk-size* i) n))
          (setq at i)))
      (if (< at 0)
          (pf-refuse "FreeMem: " (hex a 8) " of " (dec size) " bytes is no block that AllocMem gave")
          (let ((last (- *pf-blk-count* 1)))
            (declare (type u32 last))
            (setf (aref *pf-blk-base* at) (aref *pf-blk-base* last)
                  (aref *pf-blk-size* at) (aref *pf-blk-size* last))
            (setq *pf-blk-count* last)))))
  nil)
