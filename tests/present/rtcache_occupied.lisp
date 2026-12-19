;;;; rtcache_occupied.lisp - verify rtcache-occupied-p and do-rtcache-overlapping skip in ctil-lowered C.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defun check-u32 (label got want)
  (declare (type u32 got want))
  (if (= got want)
      (progn (host-write-string "ok ") (host-write-string label) (host-newline))
      (progn (host-write-string "FAIL ") (host-write-string label)
             (host-write-string " got=") (host-write-udec got)
             (host-write-string " want=") (host-write-udec want) (host-newline)
             (host-exit-status 1)))
  nil)

(defun count-overlaps (gva bytes)
  (declare (type u64 gva bytes))
  (let ((n 0))
    (declare (type u32 n))
    (do-rtcache-overlapping (slot gva bytes)
      (setq n (+ n 1)))
    n))

(define-entry main "main" ()
  (rtcache-reset)
  (check-u32 "empty occupied-p" (rtcache-occupied-p) 0)
  (check-u32 "empty overlaps" (count-overlaps #x10000 4096) 0)

  ;; Record image 7 in slot 0 -> occupied transitions 0 -> 1
  (rtcache-record 0 7 1 #x10000 64 64 1 1 0 256 0 16384 0)
  (check-u32 "record 0->7 occupied-p" (rtcache-occupied-p) 1)
  (check-u32 "record 0->7 overlaps hit" (count-overlaps #x10000 4096) 1)
  (check-u32 "record 0->7 overlaps miss" (count-overlaps #x80000 4096) 0)

  ;; Prove do-rtcache-overlapping genuinely tests (/= (rtcache-occupied-p) 0) in ctil C:
  ;; temporarily zeroing rtc-occupied while slot 0 still holds metadata must skip the loop.
  (setf (rtc-occupied *rtcache*) 0)
  (check-u32 "occupied=0 skips loop in C" (count-overlaps #x10000 4096) 0)
  (setf (rtc-occupied *rtcache*) 1)

  ;; Overwrite slot 0 with non-zero image 9 -> occupied stays 1
  (rtcache-record 0 9 1 #x10000 64 64 1 1 0 256 0 16384 0)
  (check-u32 "record 7->9 occupied" (rtc-occupied *rtcache*) 1)

  ;; Overwrite slot 0 with image 0 -> occupied decrements 1 -> 0
  (rtcache-record 0 0 1 #x10000 64 64 1 1 0 256 0 16384 0)
  (check-u32 "record 9->0 occupied-p" (rtcache-occupied-p) 0)
  (check-u32 "record 9->0 occupied" (rtc-occupied *rtcache*) 0)

  ;; Record two slots, clear one, clear twice (no underflow), then reset
  (rtcache-record 1 11 1 #x20000 32 32 1 1 0 128 0 4096 0)
  (rtcache-record 2 12 1 #x20000 32 32 1 1 0 128 0 4096 0)
  (check-u32 "two slots occupied" (rtc-occupied *rtcache*) 2)
  (check-u32 "two slots overlaps" (count-overlaps #x20000 4096) 2)
  (rtcache-clear-slot *rtcache* 1)
  (rtcache-clear-slot *rtcache* 1)
  (check-u32 "clear twice no underflow" (rtc-occupied *rtcache*) 1)
  (rtcache-reset)
  (check-u32 "reset occupied" (rtc-occupied *rtcache*) 0))
