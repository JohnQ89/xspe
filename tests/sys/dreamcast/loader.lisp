;;;; loader.lisp - Dreamcast evaluated & lowered: an image the loader takes, and each one it refuses, named.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The images are made here, in staging memory: a little-endian SH-4 ELF32 of one segment, then the same with
;;;; one thing wrong. The golden files hold what the loader says of each. The lowered form is the one that traps
;;;; when a sum does not fit its declared type (a program header past 4 GiB).

(in-package :sys.dreamcast)

(declaim (type u32 *img*))
(defparameter *img* 0)

(defun make-elf (&key (class 1) (data 1) (machine 42) (phoff 52) (phnum 1) (off 84) (paddr #x8C010000) (filesz 8) (memsz 16))
  "an ELF32 at *IMG* with one PT_LOAD segment"
  (declare (type u32 class data machine phoff phnum off paddr filesz memsz))
  (dotimes (i 4096) (mem-write 8 (+ *img* i) 0))
  (mem-write 32 *img* #x464C457F :le)
  (mem-write 8 (+ *img* 4) class)
  (mem-write 8 (+ *img* 5) data)
  (mem-write 16 (+ *img* 18) machine :le)
  (mem-write 32 (+ *img* 24) #x8C010000 :le)
  (mem-write 32 (+ *img* 28) phoff :le)
  (mem-write 16 (+ *img* 42) 32 :le)
  (mem-write 16 (+ *img* 44) phnum :le)
  (when (<= (+ phoff 32) 4096)
    (let ((ph (+ *img* phoff)))
      (mem-write 32 ph 1 :le)
      (mem-write 32 (+ ph 4) off :le)
      (mem-write 32 (+ ph 12) paddr :le)
      (mem-write 32 (+ ph 16) filesz :le)
      (mem-write 32 (+ ph 20) memsz :le)))
  (dotimes (i 8) (mem-write 8 (+ *img* 84 i) (+ #x10 i)))
  nil)

(defmacro try-image (what size &rest wrong)
  "WHAT, then what the loader does with SIZE bytes of the ELF with WRONG (MAKE-ELF's arguments) in it"
  `(progn
     (make-elf ,@wrong)
     (say 0 ,what ":")
     (if (= (image-parse-bytes *img* ,size) 0) (say 0 "  -> loaded") (say 0 "  -> refused"))))

(define-entry main "main" ()
  (dreamcast-reset)
  (setq *img* (stage-alloc 4096))
  (mem-write 32 (+ +ram+ #x10008) #xFFFFFFFF :le)
  (try-image "an ELF of one segment" 92)
  (say 0 "  its bytes " (hex (mem-read 32 (+ +ram+ #x10000) :le) 8) " " (hex (mem-read 32 (+ +ram+ #x10004) :le) 8)
       ", the rest of the segment " (udec (mem-read 32 (+ +ram+ #x10008) :le)))
  (try-image "a 64-bit ELF" 92 :class 2)
  (try-image "a big-endian ELF" 92 :data 2)
  (try-image "an ELF of another CPU" 92 :machine 40)
  (try-image "a program header past the file" 92 :phoff 80)
  (try-image "a program header that ends past 4 GiB" 92 :phoff #xFFFFFFF0)
  (try-image "a second program header that starts past 4 GiB" 92 :phoff #xFFFFFFF0 :phnum 2)
  (try-image "a segment past the file" 92 :filesz 9)
  (try-image "a segment larger than the RAM" 92 :paddr #x8D000000 :memsz #x1000001)
  (try-image "a segment outside the RAM" 92 :paddr #x84000000)
  (try-image "a segment with more bytes in the file than in memory, at the RAM's end" 92 :paddr #x8CFFFFFC :memsz 4)
  (say 0 "  the 4 bytes past the RAM " (hex (mem-read 32 (+ +ram+ +ram-size+) :le) 8))
  (make-elf)
  (mem-write 32 *img* 0 :le)
  (say 0 "a raw 1ST_READ.BIN larger than the RAM:")
  (if (= (image-parse-bytes *img* #x1000000) 0) (say 0 "  -> loaded") (say 0 "  -> refused")))
