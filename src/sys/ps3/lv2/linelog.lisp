;;;; linelog.lisp - a log of what each reservation line went through, for a hang (--line-log).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; SPUs that wait for each other do it on 128-byte lines: a getllar reserves one, a putllc stores into it when
;;;; nobody else did, and a store by anyone ends the others' reservations and wakes those that sleep on it. When
;;;; a game stops there, the question is who stored last and who should have next. With --line-log the last 64
;;;; stores into each line are kept: every putllc and putlluc of an SPU, and its puts into a line that has a log
;;;; (mfc.lisp's MFC-LINE-NOTE), every stwcx. and stdcx. of a PPU thread and the HLE's own stores (LINE-STORED),
;;;; with the time, the pc and the first word changed (a put's: its first in the line). A line that an SPU polls
;;;; sees far more getllars than stores: of those only the count and the last of each SPU are kept. The signals
;;;; to each thread's SPU are kept the same way, by thread. The watchdog's dump prints the lines the SPUs hold or
;;;; held last, with their bytes now, and the signals of the threads on an SPU, oldest first.
;;;;
;;;; A PPU's plain store takes no reservation and is not here: --watch finds the writer of an address. The PPU's
;;;; stores are noted on host threads alone; their pc is the one the thread's context holds, not always the
;;;; store's own. An entry is written with the stripe of its line; two lines that share a slot take it from each
;;;; other, and the older one's history is lost.

(in-package :sys.ps3.lv2)

(defconstant ll-slots 1024)
(defconstant ll-depth 64)
(defconstant ll-put 4)                     ; an entry's operation: MFC-LINE-NOTE's 0 to 4, or the two after it
(defconstant ll-stored 5)
(defconstant ll-signal 6)
(defconstant ll-signal-key #xF0000000)     ; + 128 x the thread: the key of its signals, no line of memory's

(declaim (type (unsigned-byte 8) *line-log*)
         (type (simple-array (unsigned-byte 32) (1024)) *ll-line* *ll-next*)
         (type (simple-array (unsigned-byte 32) (16384)) *ll-gets* *ll-get-pc*)
         (type (simple-array (unsigned-byte 64) (16384)) *ll-get-usec*)
         (type (simple-array (unsigned-byte 64) (65536)) *ll-usec*)
         (type (simple-array (unsigned-byte 32) (65536)) *ll-who* *ll-pc* *ll-word*)
         (type (simple-array (unsigned-byte 16) (65536)) *ll-op*))
(defparameter *line-log* 0)          ; 1 with --line-log
(defparameter *ll-line* (make-array 1024 :element-type '(unsigned-byte 32) :initial-element 0))
;; the getllars of each SPU: how many, the last one's time and pc
(defparameter *ll-gets* (make-array 16384 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *ll-get-usec* (make-array 16384 :element-type '(unsigned-byte 64) :initial-element 0))
(defparameter *ll-get-pc* (make-array 16384 :element-type '(unsigned-byte 32) :initial-element 0))
;; the stores the line ever had
(defparameter *ll-next* (make-array 1024 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *ll-usec* (make-array 65536 :element-type '(unsigned-byte 64) :initial-element 0))
;; an SPU, or a PPU thread's id
(defparameter *ll-who* (make-array 65536 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *ll-pc* (make-array 65536 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *ll-word* (make-array 65536 :element-type '(unsigned-byte 32) :initial-element 0))
;; the operation, and the word's offset in the line << 8
(defparameter *ll-op* (make-array 65536 :element-type '(unsigned-byte 16) :initial-element 0))

(defun ll-slot (line)
  (declare (type (unsigned-byte 32) line))
  (ash (wrap 32 (* (ash line -7) #x9E3779B1)) -22))

(defun ll-take (line)
  "the slot of LINE, emptied when it was another line's"
  (declare (type (unsigned-byte 32) line))
  (let ((s (ll-slot line)))
    (declare (type (unsigned-byte 32) s))
    (unless (= (aref *ll-line* s) line)
      (setf (aref *ll-line* s) line (aref *ll-next* s) 0)
      (dotimes (i spu-max) (setf (aref *ll-gets* (+ (* s spu-max) i)) 0)))
    s))

(defun ll-note-get (line slot pc)
  "a getllar of LINE by the SPU SLOT"
  (declare (type (unsigned-byte 32) line slot pc))
  (when (< slot spu-max)
    (let ((i (+ (* (ll-take line) spu-max) slot)))
      (declare (type (unsigned-byte 32) i))
      (setf (aref *ll-gets* i) (wrap 32 (+ (aref *ll-gets* i) 1)) (aref *ll-get-usec* i) (clock-now)
            (aref *ll-get-pc* i) pc)))
  nil)

(defun ll-note (line op who pc offset word)
  "one more entry of LINE"
  (declare (type (unsigned-byte 32) line op who pc offset word))
  (let ((s (ll-take line)))
    (declare (type (unsigned-byte 32) s))
    (let ((i (+ (* s ll-depth) (mod (aref *ll-next* s) ll-depth))))
      (declare (type (unsigned-byte 32) i))
      (setf (aref *ll-usec* i) (clock-now) (aref *ll-who* i) who (aref *ll-pc* i) pc (aref *ll-word* i) word
            (aref *ll-op* i) (logior op (ash offset 8))
            (aref *ll-next* s) (wrap 32 (+ (aref *ll-next* s) 1)))))
  nil)

(defun ll-note-puts (cpu ea size)
  "a put of CPU's: an entry in each line of it that has a log, with its stripe taken"
  (declare (type isa.spu:spu cpu) (type (unsigned-byte 32) ea size))
  (let ((line (logand ea #xFFFFFF80)))
    (declare (type (unsigned-byte 32) line))
    (dotimes (i (ash (+ (- ea line) size 127) -7))
      (let ((at (+ line (* 128 i))))
        (declare (type (unsigned-byte 32) at))
        (when (= (aref *ll-line* (ll-slot at)) at)
          (spu-shared-stripe at
            (let ((w (logand (max at ea) #xFFFFFFFC)))
              (declare (type (unsigned-byte 32) w))
              (ll-note at ll-put (spu-slot-of cpu) (isa.spu:spu-pc cpu) (- w at) (mem-read 32 w)))
            0)))))
  nil)

(defun isa.spu::mfc-line-note (cpu ea size op)
  (declare (type isa.spu:spu cpu) (type (unsigned-byte 32) ea size) (type (unsigned-byte 8) op))
  (cond ((or (= *line-log* 0) (>= ea ll-signal-key)) nil)
        ((= op 0) (ll-note-get ea (spu-slot-of cpu) (isa.spu:spu-pc cpu)))
        ((= op ll-put) (ll-note-puts cpu ea size))
        (t
         (let ((off 0))
           (declare (type (unsigned-byte 32) off))
           ;; the first word that is no longer as the getllar read it
           (dotimes (i 128)
             (when (/= (aref (isa.spu:spu-llr-data cpu) i) (mem-read 8 (+ ea i)))
               (setq off (logand i 124))
               (return)))
           (ll-note ea op (spu-slot-of cpu) (isa.spu:spu-pc cpu) off (mem-read 32 (+ ea off))))))
  nil)

(defun ll-note-store (ea)
  "a PPU thread stored into EA's line: a stwcx., or the HLE for it. An SPU's store is noted by its command, and on
   its host thread there is no PPU thread here"
  (declare (type (unsigned-byte 64) ea))
  (when (= *line-log* 1)
    (let ((me (host-sched-self)) (a (logand (wrap 32 ea) #xFFFFFFFC)))
      (declare (type (unsigned-byte 32) me a))
      (when (< me ppu-thread-max)
        (spu-shared-stripe a
          (ll-note (logand a #xFFFFFF80) ll-stored (wrap 32 (ppu-thread-id me)) (wrap 32 (ppu-pc (thr-cpu me)))
                   (logand a 124) (mem-read 32 a))
          0))))
  nil)

(defun ll-note-signal (t1 k v from)
  "V sent to signal register K + 1 of thread T1, by the SPU FROM or, SPU-MAX, by a PPU thread"
  (declare (type (unsigned-byte 32) t1 k v from))
  (when (= *line-log* 1)
    (let ((key (+ ll-signal-key (* 128 t1))))
      (declare (type (unsigned-byte 32) key))
      (spu-shared-stripe key
        (ll-note key ll-signal from 0 (* 4 k) v)
        0)))
  nil)

(defun ll-report-line (line)
  (declare (type (unsigned-byte 32) line))
  (let* ((s (ll-slot line)) (n (aref *ll-next* s)) (kept (min n ll-depth)))
    (declare (type (unsigned-byte 32) s n kept))
    (when (= (aref *ll-line* s) line)
      (if (>= line ll-signal-key)
          (lib:say 0 "  SPU thread " (udec (ash (- line ll-signal-key) -7)) ", " (udec n) " signals:")
          (progn
            (lib:say 0 "  line " (hex line 8) ", " (udec n) " stores; now:")
            (dotimes (row 4)
              (host-write-string "   ")
              (dotimes (w 8)
                (host-write-string " ") (host-write-hex (mem-read 32 (+ line (* 32 row) (* 4 w))) 8))
              (host-newline))
            (dotimes (i spu-max)
              (let ((g (+ (* s spu-max) i)))
                (declare (type (unsigned-byte 32) g))
                (when (/= (aref *ll-gets* g) 0)
                  (lib:say 0 "    SPU " (udec i) ": " (udec (aref *ll-gets* g)) " getllars, the last at "
                           (udec (aref *ll-get-usec* g)) " us, pc " (hex (aref *ll-get-pc* g) 5)))))))
      (dotimes (k kept)
        (let* ((i (+ (* s ll-depth) (mod (+ (- n kept) k) ll-depth))) (op (logand (aref *ll-op* i) 255))
               (off (ash (aref *ll-op* i) -8)))
          (declare (type (unsigned-byte 32) i op off))
          (host-write-string "    ") (host-write-udec (aref *ll-usec* i)) (host-write-string " us ")
          (cond ((= op ll-stored) (host-write-string "thread ") (host-write-hex (aref *ll-who* i) 8))
                ((>= (aref *ll-who* i) spu-max) (host-write-string "the PPU"))
                (t (host-write-string "SPU ") (host-write-udec (aref *ll-who* i))))
          (host-write-string " pc ") (host-write-hex (aref *ll-pc* i) 8)
          (host-write-string (case op (1 " putllc") (2 " putllc failed") (3 " putlluc")
                               (4 " put") (5 " stored") (t " signal")))
          (host-write-string " +") (host-write-hex off 2)
          (host-write-string " ") (host-write-hex (aref *ll-word* i) 8)
          (host-newline)))))
  nil)

(defun ll-report ()
  "the watchdog's dump: the line each SPU in use holds or held last, each once, then the signals of the threads"
  (when (= *line-log* 1)
    (dotimes (i spu-max)
      (unless (= (aref *spu-state* i) spu-free)
        (let ((line (wrap 32 (isa.spu:spu-llr-ea (spu-cpu i)))) (again 0))
          (declare (type (unsigned-byte 32) line again))
          (dotimes (j i)
            (when (and (/= (aref *spu-state* j) spu-free) (= (wrap 32 (isa.spu:spu-llr-ea (spu-cpu j))) line))
              (setq again 1)))
          (when (= again 0) (ll-report-line line)))))
    (dotimes (i spu-max)
      (when (and (/= (aref *spu-state* i) spu-free) (= (aref *spu-owner* i) spu-owner-thread))
        (ll-report-line (+ ll-signal-key (* 128 (aref *spu-tag* i)))))))
  nil)
