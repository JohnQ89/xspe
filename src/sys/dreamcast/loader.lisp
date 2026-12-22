;;;; loader.lisp - Dreamcast ELF32 (SH-4), 1ST_READ.BIN, BIOS, Flash and GD-ROM disc loaders.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.dreamcast)

(defun elf-parse-sh (buf size)
  "Parse little-endian ELF32 (EM_SH=42) staged at BUF (SIZE bytes) into Main RAM -> 0, or fmt-e-format, said."
  (declare (type u32 buf size))
  (if (< size 52)
      (progn (say 0 "dreamcast: the ELF image has " (udec size) " bytes, less than its 52-byte header")
             fmt-e-format)
      (let ((e-class (mem-read 8 (+ buf 4)))
            (e-data (mem-read 8 (+ buf 5)))
            (e-mach (mem-read 16 (+ buf 18) :le))
            (e-entry (mem-read 32 (+ buf 24) :le))
            (e-phoff (mem-read 32 (+ buf 28) :le))
            (e-phentsize (mem-read 16 (+ buf 42) :le))
            (e-phnum (mem-read 16 (+ buf 44) :le))
            (bad 0))
        (declare (type u8 e-class e-data bad)
                 (type u16 e-mach e-phentsize e-phnum)
                 (type u32 e-entry e-phoff))
        (if (or (/= e-class 1) (/= e-data 1) (/= e-mach 42))
            (progn (say 0 "dreamcast: the ELF is not little-endian 32-bit SH (class " (udec e-class)
                        ", data " (udec e-data) ", machine " (udec e-mach) ")")
                   fmt-e-format)
            (progn
              (dotimes (i e-phnum)
                (let ((ph (+ e-phoff (* i e-phentsize))))
                  (declare (type u64 ph))
                  (if (> (+ ph 32) size)
                      (progn (say 0 "dreamcast: ELF program header " (udec i) " is past the file's end ("
                                  (udec size) " bytes)")
                             (setq bad 1))
                      (let ((p-type (mem-read 32 (+ buf ph) :le))
                            (p-off (mem-read 32 (+ buf ph 4) :le))
                            (p-vaddr (mem-read 32 (+ buf ph 8) :le))
                            (p-paddr (mem-read 32 (+ buf ph 12) :le))
                            (p-filesz (mem-read 32 (+ buf ph 16) :le))
                            (p-memsz (mem-read 32 (+ buf ph 20) :le)))
                        (declare (type u32 p-type p-off p-vaddr p-paddr p-filesz p-memsz))
                        (when (= p-type 1)
                          (let* ((pa (logand (if (/= p-paddr 0) p-paddr p-vaddr) #x1FFFFFFF))
                                 (ram-off (if (and (>= pa #x0C000000) (< pa #x10000000))
                                              (logand pa #x00FFFFFF)
                                              #xFFFFFFFF)))
                            (declare (type u32 pa ram-off))
                            (cond
                              ((> (+ p-off p-filesz) size)
                               (say 0 "dreamcast: ELF segment " (udec i) " (" (udec p-filesz) " bytes at "
                                    (udec p-off) ") is past the file's end (" (udec size) " bytes)")
                               (setq bad 1))
                              ((> p-filesz p-memsz)
                               (say 0 "dreamcast: ELF segment " (udec i) " has " (udec p-filesz)
                                    " bytes in the file and only " (udec p-memsz) " in memory")
                               (setq bad 1))
                              ((or (= ram-off #xFFFFFFFF)
                                   (> (+ ram-off p-memsz) +ram-size+))
                               (say 0 "dreamcast: ELF segment " (udec i) " (" (hex pa 8) ", " (udec p-memsz)
                                    " bytes) falls outside the 16 MiB of Main RAM")
                               (setq bad 1))
                              (t
                               (let ((dst (+ +ram+ ram-off)))
                                 (declare (type u32 dst))
                                 (dotimes (k p-filesz)
                                   (mem-write 8 (+ dst k) (mem-read 8 (+ buf p-off k))))
                                 (when (> p-memsz p-filesz)
                                   (dotimes (k (- p-memsz p-filesz))
                                     (mem-write 8 (+ dst p-filesz k) 0))))))))))))
              (if (= bad 1)
                  fmt-e-format
                  (progn
                    (setq *entry* e-entry)
                    (say 1 "dreamcast: ELF32 (SH-4) loaded, " (udec e-phnum) " program headers, entry "
                         (hex *entry* 8))
                    0)))))))

(defun image-parse-bytes (buf size)
  "Load an ELF32 or raw 1ST_READ.BIN image staged at BUF (SIZE bytes) into Main RAM -> 0, or fmt-e-format, said."
  (declare (type u32 buf size))
  (if (and (>= size 52)
           (= (mem-read 8 buf) #x7F)
           (= (mem-read 8 (+ buf 1)) #x45)
           (= (mem-read 8 (+ buf 2)) #x4C)
           (= (mem-read 8 (+ buf 3)) #x46))
      (elf-parse-sh buf size)
      (if (> (+ #x10000 size) +ram-size+)
          (progn (say 0 "dreamcast: 1ST_READ.BIN (" (udec size) " bytes) does not fit in the 16 MiB of Main RAM from "
                      "0C010000")
                 fmt-e-format)
          (progn
            (dotimes (i size)
              (mem-write 8 (+ +ram+ #x10000 i) (mem-read 8 (+ buf i))))
            (setq *entry* #x8C010000)
            (say 1 "dreamcast: 1ST_READ.BIN loaded (" (udec size) " bytes), entry 8C010000")
            0))))

(defun image-load (path-arg)
  "Load a Dreamcast ELF32 or 1ST_READ.BIN from CLI arg PATH-ARG."
  (declare (type u32 path-arg))
  (let ((buf 0))
    (declare (type u32 buf))
    (arg-file-load (size path-arg (setq buf (stage-alloc size)) 2 +ram-size+)
                   "dreamcast" "the image"
      (image-parse-bytes buf size))))

(defun bios-load (path-arg)
  (declare (type u32 path-arg))
  (arg-file-load (size path-arg +bios+ 4 +bios-max+)
                 "dreamcast" "the Boot ROM"
    (setq *bios-size* size)
    (say 1 "dreamcast: Boot ROM loaded (" (udec size) " bytes)")
    0))

(defun flash-load (path-arg)
  (declare (type u32 path-arg))
  (arg-file-load (size path-arg +flash+ 4 +flash-max+)
                 "dreamcast" "the Flash ROM"
    (setq *flash-size* size)
    (say 1 "dreamcast: Flash ROM loaded (" (udec size) " bytes)")
    0))

(defun disc-load (path-arg)
  (declare (type u32 path-arg))
  (arg-file-load (size path-arg +gd-buf+ 16 +gd-buf-size+)
                 "dreamcast" "the GD-ROM disc image"
    (setq *disc-size* size)
    (say 1 "dreamcast: GD-ROM disc image loaded (" (udec size) " bytes)")
    0))
