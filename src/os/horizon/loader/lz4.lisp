;;;; lz4.lisp - the wide space's accesses for the loader, and LZ4 blocks decoded into it.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A loader reads its file into the staging area of the flat space
;;;; (lib's stage-alloc, host-file-read) and writes the program into the wide
;;;; space (src/core/mem.lisp), where A64 code runs: WR8 ... WW64 are its
;;;; little-endian accesses at an address taken to +ASPACE-BITS+ bits.
;;;;
;;;; LZ4's block format ([LZ4BLOCK], lz4_Block_format.md): a sequence is a
;;;; token, its high nibble the count of literals and its low nibble the
;;;; match length less 4 (15 in either: more bytes follow, each added, until
;;;; one below 255), the literals, then a 2-byte little-endian offset back
;;;; into what is decoded; the match may overlap what it writes (RLE when
;;;; offset is 1, doubling to >= 8 bytes for offsets 2..7, bulk 64-bit copy
;;;; once offset >= 8). The last sequence has literals only. An NSO's
;;;; compressed segment is one block (Switchbrew "NSO").

(in-package :os.horizon)

(defmacro wa (a) `(ldb (byte +aspace-bits+ 0) ,a))
(defmacro wr8 (a) `(wmem-read 8 (wa ,a)))
(defmacro wr16 (a) `(wmem-read 16 (wa ,a)))
(defmacro wr32 (a) `(wmem-read 32 (wa ,a)))
(defmacro wr64 (a) `(wmem-read 64 (wa ,a)))
(defmacro ww8 (a v) `(wmem-write 8 (wa ,a) ,v))
(defmacro ww16 (a v) `(wmem-write 16 (wa ,a) ,v))
(defmacro ww32 (a v) `(wmem-write 32 (wa ,a) ,v))
(defmacro ww64 (a v) `(wmem-write 64 (wa ,a) ,v))

(defmacro define-lz4-decoder (name doc dst-type rd8 rd16 rd32 rd64 wr8 wr16 wr32 wr64)
  `(defun ,name (src size dst max)
     ,doc
     (declare (type u32 src size) (type ,dst-type dst max))
     (let ((in 0) (out 0) (bad 0))
       (declare (type u64 in out) (type u8 bad))
       (loop
         (when (or (>= in size) (= bad 1)) (return))
         (let* ((token (mem-read 8 (wrap 32 (+ src in))))
                (lits (ash token -4))
                (ml-nib (logand token 15)))
           (declare (type u8 token ml-nib) (type u64 lits))
           (setq in (+ in 1))
           (when (= lits 15)
             (let ((b 255))
               (declare (type u8 b))
               (loop while (and (= b 255) (< in size))
                     do (setq b (mem-read 8 (wrap 32 (+ src in))) lits (+ lits b) in (+ in 1)))
               (when (= b 255) (setq bad 1))))
           (if (or (= bad 1) (> lits (- size in)) (> lits (- max out)))
               (setq bad 1)
               (progn
                 ;; Bulk literal copy: flat SRC+IN -> DST+OUT (exact length, zero overrun)
                 (when (> lits 0)
                   (let ((s (+ src in)) (d (+ dst out)) (i 0))
                     (declare (type u64 s d i))
                     (loop while (<= (+ i 32) lits) do
                       (,wr64 (+ d i) (mem-read 64 (wrap 32 (+ s i)) :le))
                       (,wr64 (+ d i 8) (mem-read 64 (wrap 32 (+ s i 8)) :le))
                       (,wr64 (+ d i 16) (mem-read 64 (wrap 32 (+ s i 16)) :le))
                       (,wr64 (+ d i 24) (mem-read 64 (wrap 32 (+ s i 24)) :le))
                       (setq i (+ i 32)))
                     (loop while (<= (+ i 8) lits) do
                       (,wr64 (+ d i) (mem-read 64 (wrap 32 (+ s i)) :le))
                       (setq i (+ i 8)))
                     (when (<= (+ i 4) lits)
                       (,wr32 (+ d i) (mem-read 32 (wrap 32 (+ s i)) :le))
                       (setq i (+ i 4)))
                     (when (<= (+ i 2) lits)
                       (,wr16 (+ d i) (mem-read 16 (wrap 32 (+ s i)) :le))
                       (setq i (+ i 2)))
                     (when (< i lits)
                       (,wr8 (+ d i) (mem-read 8 (wrap 32 (+ s i)))))))
                 (setq in (+ in lits) out (+ out lits))
                 (when (< in size)
                   (if (> 2 (- size in))
                       (setq bad 1)
                       (let ((off (mem-read 16 (wrap 32 (+ src in)) :le))
                             (len (+ ml-nib 4)))
                         (declare (type u64 off len))
                         (setq in (+ in 2))
                         (when (= ml-nib 15)
                           (let ((c 255))
                             (declare (type u8 c))
                             (loop while (and (= c 255) (< in size))
                                   do (setq c (mem-read 8 (wrap 32 (+ src in))) len (+ len c) in (+ in 1)))
                             (when (= c 255) (setq bad 1))))
                         (if (or (= bad 1) (= off 0) (> off out) (> len (- max out)))
                             (setq bad 1)
                             (progn
                               ;; Bulk match copy: DST+OUT-OFF -> DST+OUT (exact length, overlap-safe)
                               (let ((d (+ dst out)) (i 0))
                                 (declare (type u64 d i))
                                 (cond
                                   ((>= off 8)
                                    (let ((s (- d off)))
                                      (declare (type u64 s))
                                      (when (>= off 32)
                                        (loop while (<= (+ i 32) len) do
                                          (,wr64 (+ d i) (,rd64 (+ s i)))
                                          (,wr64 (+ d i 8) (,rd64 (+ s i 8)))
                                          (,wr64 (+ d i 16) (,rd64 (+ s i 16)))
                                          (,wr64 (+ d i 24) (,rd64 (+ s i 24)))
                                          (setq i (+ i 32))))
                                      (loop while (<= (+ i 8) len) do
                                        (,wr64 (+ d i) (,rd64 (+ s i)))
                                        (setq i (+ i 8)))
                                      (when (<= (+ i 4) len)
                                        (,wr32 (+ d i) (,rd32 (+ s i)))
                                        (setq i (+ i 4)))
                                      (when (<= (+ i 2) len)
                                        (,wr16 (+ d i) (,rd16 (+ s i)))
                                        (setq i (+ i 2)))
                                      (when (< i len)
                                        (,wr8 (+ d i) (,rd8 (+ s i))))))
                                   ((= off 1)
                                    (let* ((b (,rd8 (- d 1)))
                                           (w (wrap 64 (* (the u64 b) #x0101010101010101))))
                                      (declare (type u8 b) (type u64 w))
                                      (loop while (<= (+ i 32) len) do
                                        (,wr64 (+ d i) w)
                                        (,wr64 (+ d i 8) w)
                                        (,wr64 (+ d i 16) w)
                                        (,wr64 (+ d i 24) w)
                                        (setq i (+ i 32)))
                                      (loop while (<= (+ i 8) len) do
                                        (,wr64 (+ d i) w)
                                        (setq i (+ i 8)))
                                      (when (<= (+ i 4) len)
                                        (,wr32 (+ d i) (ldb (byte 32 0) w))
                                        (setq i (+ i 4)))
                                      (when (<= (+ i 2) len)
                                        (,wr16 (+ d i) (ldb (byte 16 0) w))
                                        (setq i (+ i 2)))
                                      (when (< i len)
                                        (,wr8 (+ d i) b))))
                                   (t
                                    (let ((step off))
                                      (declare (type u64 step))
                                      (loop while (and (< i len) (< step 8)) do
                                        (let ((chunk (min step (- len i))))
                                          (declare (type u64 chunk))
                                          (dotimes (k chunk)
                                            (,wr8 (+ d i k) (,rd8 (- (+ d i k) step))))
                                          (setq i (+ i chunk) step (* step 2))))
                                      (loop while (<= (+ i 8) len) do
                                        (,wr64 (+ d i) (,rd64 (- (+ d i) step)))
                                        (setq i (+ i 8)))
                                      (when (<= (+ i 4) len)
                                        (,wr32 (+ d i) (,rd32 (- (+ d i) step)))
                                        (setq i (+ i 4)))
                                      (when (<= (+ i 2) len)
                                        (,wr16 (+ d i) (,rd16 (- (+ d i) step)))
                                        (setq i (+ i 2)))
                                      (when (< i len)
                                        (,wr8 (+ d i) (,rd8 (- (+ d i) step))))))))
                               (setq out (+ out len)))))))))))
       (if (= bad 1) -1 out))))

(define-lz4-decoder lz4-decode
  "decode the LZ4 block of SIZE bytes at SRC (flat) to DST (wide), at most MAX
   bytes -> the bytes written, or -1 when the block is corrupt"
  u64 wr8 wr16 wr32 wr64 ww8 ww16 ww32 ww64)

(defmacro lz4-flat-r8 (a) `(mem-read 8 (wrap 32 ,a)))
(defmacro lz4-flat-r16 (a) `(mem-read 16 (wrap 32 ,a) :le))
(defmacro lz4-flat-r32 (a) `(mem-read 32 (wrap 32 ,a) :le))
(defmacro lz4-flat-r64 (a) `(mem-read 64 (wrap 32 ,a) :le))
(defmacro lz4-flat-w8 (a v) `(mem-write 8 (wrap 32 ,a) ,v))
(defmacro lz4-flat-w16 (a v) `(mem-write 16 (wrap 32 ,a) ,v :le))
(defmacro lz4-flat-w32 (a v) `(mem-write 32 (wrap 32 ,a) ,v :le))
(defmacro lz4-flat-w64 (a v) `(mem-write 64 (wrap 32 ,a) ,v :le))

(define-lz4-decoder lz4-decode-flat
  "decode the LZ4 block of SIZE bytes at SRC (flat) to DST (flat), at most MAX
   bytes -> the bytes written, or -1 when the block is corrupt"
  u32 lz4-flat-r8 lz4-flat-r16 lz4-flat-r32 lz4-flat-r64
      lz4-flat-w8 lz4-flat-w16 lz4-flat-w32 lz4-flat-w64)
