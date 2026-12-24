;;;; loader.lisp - 3DO executable (AIF / raw ARM60), Opera disc header detector, and optional BIOS loader.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Supported inputs:
;;;; - ARM Image Format (AIF): 128-byte header with exit SWI $EF000011 at +16;
;;;;   loads image at +LOAD-BASE+ ($010000), zeroes ZI, enters at +LOAD-BASE+.
;;;; - 3DO Opera filesystem disc header: byte 0 = $01 followed by five $5A sync
;;;;   bytes (offsets 1..5); parses volume block size and root directory metadata.
;;;; - Raw big-endian ARM60 flat binary: loaded at +LOAD-BASE+ ($010000).
;;;; - Optional 1 MiB 3DO BIOS ROM (--bios) loaded at $03000000 (overlaid at $0).

(in-package :sys.threedo)

(defun td-buf-be32 (buf off)
  (declare (type u32 buf off))
  (logior (ash (mem-read 8 (+ buf off)) 24)
          (ash (mem-read 8 (+ buf off 1)) 16)
          (ash (mem-read 8 (+ buf off 2)) 8)
          (mem-read 8 (+ buf off 3))))

(defun opera-header-p (buf size)
  "check for 3DO Opera volume record (record_type = 1, sync bytes 5A x 5)"
  (declare (type u32 buf size))
  (and (>= size 132)
       (= (mem-read 8 buf) #x01)
       (= (mem-read 8 (+ buf 1)) #x5A)
       (= (mem-read 8 (+ buf 2)) #x5A)
       (= (mem-read 8 (+ buf 3)) #x5A)
       (= (mem-read 8 (+ buf 4)) #x5A)
       (= (mem-read 8 (+ buf 5)) #x5A)))

(defun aif-header-p (buf size)
  "check for ARM Image Format (AIF) header (SWI $EF000011 exit instruction at +16)"
  (declare (type u32 buf size))
  (and (>= size 128)
       (= (td-buf-be32 buf 16) #xEF000011)))

(defun image-load-bytes (buf size)
  "load an AIF executable, Opera disc header, or raw ARM60 binary staged at BUF -> 0 or error"
  (declare (type u32 buf size))
  (setq *opera-detected* 0)
  (cond
    ((< size 4)
     (say 0 "threedo: image is smaller than 4 bytes")
     fmt-e-format)
    ((opera-header-p buf size)
     (let ((blk-size (td-buf-be32 buf 76))
           (blk-cnt (td-buf-be32 buf 80))
           (root-blk (td-buf-be32 buf 100)))
       (declare (type u32 blk-size blk-cnt root-blk))
       (setq *opera-detected* 1)
       (say 1 "threedo: Opera disc image detected (block " (udec blk-size)
            ", blocks " (udec blk-cnt) ", root " (udec root-blk) ")")
       ;; If an embedded ARM binary was placed at +LOAD-BASE+ or a BIOS is present, proceed cleanly
       (if (> *rom-size* 0)
           0
           (progn
             ;; Copy first sector into DRAM at +LOAD-BASE+ for inspection and default idle loop at entry
             (let ((n (min size 2048)))
               (declare (type u32 n))
               (dotimes (i n)
                 (mem-write 8 (+ +dram+ +load-base+ i) (mem-read 8 (+ buf i)))))
             (setq *entry* +load-base+)
             0))))
    ((aif-header-p buf size)
     (let* ((ro-size (td-buf-be32 buf 20))
            (rw-size (td-buf-be32 buf 24))
            (zi-size (td-buf-be32 buf 32))
            (base-cfg (td-buf-be32 buf 40))
            (base (if (and (>= base-cfg #x00000100) (< base-cfg +dram-size+))
                      (logand base-cfg #xFFFFFFFC)
                      +load-base+))
            (copy-len (min size (- +dram-size+ base)))
            (zi-base (+ base ro-size rw-size)))
       (declare (type u32 ro-size rw-size zi-size base-cfg base copy-len zi-base))
       (if (> (+ base size) +dram-size+)
           (progn
             (say 0 "threedo: AIF image exceeds 2 MiB DRAM")
             fmt-e-format)
           (progn
             (dotimes (i copy-len)
               (mem-write 8 (+ +dram+ base i) (mem-read 8 (+ buf i))))
             (when (and (> zi-size 0) (< zi-base +dram-size+))
               (let ((zlen (min zi-size (- +dram-size+ zi-base))))
                 (declare (type u32 zlen))
                 (dotimes (i zlen)
                   (mem-write 8 (+ +dram+ zi-base i) 0))))
             (setq *entry* base)
             (say 1 "threedo: AIF loaded at $" (hex base 8) " (ro " (udec ro-size)
                  ", rw " (udec rw-size) ", zi " (udec zi-size) ")")
             0))))
    (t
     (if (> (+ +load-base+ size) +dram-size+)
         (progn
           (say 0 "threedo: raw binary (" (udec size) " bytes) exceeds 2 MiB DRAM")
           fmt-e-format)
         (progn
           (dotimes (i size)
             (mem-write 8 (+ +dram+ +load-base+ i) (mem-read 8 (+ buf i))))
           (setq *entry* +load-base+)
           (say 1 "threedo: raw ARM60 binary loaded at $" (hex +load-base+ 8) " (" (udec size) " bytes)")
           0)))))

(defun image-load (path-arg)
  (declare (type u32 path-arg))
  (let ((buf 0))
    (declare (type u32 buf))
    (arg-file-load (size path-arg (setq buf (stage-alloc size)) 4 +dram-size+) "threedo" "the program image"
      (image-load-bytes buf size))))

(defun bios-load-bytes (buf size)
  (declare (type u32 buf size))
  (if (or (< size #x1000) (> size +rom-max+))
      (progn
        (say 0 "threedo: BIOS size (" (udec size) " bytes) out of supported range (4 KiB..1 MiB)")
        fmt-e-format)
      (progn
        (dotimes (i size)
          (mem-write 8 (+ +rom+ i) (mem-read 8 (+ buf i))))
        (setq *rom-size* size)
        (say 1 "threedo: BIOS ROM loaded (" (udec size) " bytes)")
        0)))

(defun bios-load (path-arg)
  (declare (type u32 path-arg))
  (let ((buf 0))
    (declare (type u32 buf))
    (arg-file-load (size path-arg (setq buf (stage-alloc size)) #x1000 +rom-max+) "threedo" "the BIOS ROM"
      (bios-load-bytes buf size))))
