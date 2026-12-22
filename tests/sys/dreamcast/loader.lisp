;;;; loader.lisp - the Dreamcast's loader: an image it takes, and each one it refuses, named.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The images are made here, in staging memory: a little-endian SH-4 ELF32 of one segment, then the same with
;;;; one thing wrong. The golden file holds what the loader says of each.

(in-package :sys.dreamcast)

(defparameter *img* (stage-alloc 4096))

(defun make-elf (&key (class 1) (data 1) (machine 42) (phoff 52) (off 84) (paddr #x8C010000) (filesz 8) (memsz 16))
  "an ELF32 at *IMG* with one PT_LOAD segment"
  (dotimes (i 4096) (mem-write 8 (+ *img* i) 0))
  (mem-write 32 *img* #x464C457F :le)
  (mem-write 8 (+ *img* 4) class)
  (mem-write 8 (+ *img* 5) data)
  (mem-write 16 (+ *img* 18) machine :le)
  (mem-write 32 (+ *img* 24) #x8C010000 :le)
  (mem-write 32 (+ *img* 28) phoff :le)
  (mem-write 16 (+ *img* 42) 32 :le)
  (mem-write 16 (+ *img* 44) 1 :le)
  (when (<= (+ phoff 32) 4096)
    (let ((ph (+ *img* phoff)))
      (mem-write 32 ph 1 :le)
      (mem-write 32 (+ ph 4) off :le)
      (mem-write 32 (+ ph 12) paddr :le)
      (mem-write 32 (+ ph 16) filesz :le)
      (mem-write 32 (+ ph 20) memsz :le)))
  (dotimes (i 8) (mem-write 8 (+ *img* 84 i) (+ #x10 i))))

(defun try-image (what size)
  (format t "~A:~%" what)
  (format t "  -> ~A~%" (if (= (image-parse-bytes *img* size) 0) "loaded" "refused")))

(dreamcast-reset)
(mem-write 32 (+ +ram+ #x10008) #xFFFFFFFF :le)
(make-elf)
(try-image "an ELF of one segment" 92)
(format t "  its bytes ~8,'0X ~8,'0X, the rest of the segment ~D~%"
        (mem-read 32 (+ +ram+ #x10000) :le) (mem-read 32 (+ +ram+ #x10004) :le) (mem-read 32 (+ +ram+ #x10008) :le))
(make-elf :class 2) (try-image "a 64-bit ELF" 92)
(make-elf :data 2) (try-image "a big-endian ELF" 92)
(make-elf :machine 40) (try-image "an ELF of another CPU" 92)
(make-elf :phoff 80) (try-image "a program header past the file" 92)
(make-elf :filesz 9) (try-image "a segment past the file" 92)
(make-elf :paddr #x8D000000 :memsz #x1000001) (try-image "a segment larger than the RAM" 92)
(make-elf :paddr #x84000000) (try-image "a segment outside the RAM" 92)
(mem-write 32 *img* 0 :le)
(try-image "a raw 1ST_READ.BIN larger than the RAM" #x1000000)
