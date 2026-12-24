;;;; opera.lisp - the Opera filesystem of a 3DO disc: the volume header and its directories.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; [3DOKIT] disc.py. All words are big-endian. Block 0 is the volume header:
;;;; record type 1, five "Z", the block size (+#x4C), the root directory's blocks
;;;; (+#x58), the index of its last copy (+#x60) and each copy's first block
;;;; (+#x64). A directory is consecutive blocks; each has a 20-byte header whose
;;;; words +12 and +16 are the end of its entries and the first one. An entry is
;;;; flags, id, type, block size, byte count (+16), block count (+20), burst, gap,
;;;; a 32-byte name (+32), the last copy's index (+64) and each copy's block
;;;; (+68). The image is blocks of 2048 bytes, or raw Mode 1 sectors of 2352.

(in-package :os.portfolio)

(defconstant +opera-block+ 2048)
(defconstant +opera-last-in-block+ #x40000000)
(defconstant +opera-last-in-dir+ #x80000000)
(defconstant +opera-directory+ 7)

(declaim (type u32 *pf-sector* *pf-root-block* *pf-root-blocks*
               *pf-ent-flags* *pf-ent-size* *pf-ent-blocks* *pf-ent-block*)
         (type u8 *pf-disc* *pf-raw*))
(defparameter *pf-sector* 0)           ; a block's staging, 2048 bytes
(define-run-variables *pf-sector*)     ; an address this run gave out
(defparameter *pf-disc* 0)             ; 1: an Opera volume was read
(defparameter *pf-raw* 0)
(defparameter *pf-root-block* 0)
(defparameter *pf-root-blocks* 0)
(defparameter *pf-ent-flags* 0)        ; the entry that PF-LOOKUP found
(defparameter *pf-ent-size* 0)
(defparameter *pf-ent-blocks* 0)
(defparameter *pf-ent-block* 0)

(defun pf-read-block (n ea)
  "block N of the volume to EA -> 1, 0 (said) when the image does not have it"
  (declare (type u32 n ea))
  (let ((off (if (= *pf-raw* 1) (+ (* (the u64 n) 2352) 16) (* (the u64 n) +opera-block+))))
    (declare (type u64 off))
    (if (/= (portfolio-disc-read off ea +opera-block+) +opera-block+)
        (progn (pf-refuse "the disc image has no block " (udec n)) 0)
        1)))

(defun pf-disc-open ()
  "read the volume header of the image that the board has open -> 0, or 1 (said) when it is none"
  (setq *pf-disc* 0 *pf-raw* 0)
  (when (= *pf-sector* 0) (setq *pf-sector* (stage-alloc +opera-block+)))
  ;; a raw sector's sync: 00, ten FF, 00
  (when (and (= (portfolio-disc-read 0 *pf-sector* 12) 12) (= (pf-s8 *pf-sector*) 0) (= (pf-s8 (+ *pf-sector* 11)) 0))
    (let ((ff 0))
      (declare (type u32 ff))
      (dotimes (i 10) (when (= (pf-s8 (+ *pf-sector* 1 i)) #xFF) (setq ff (+ ff 1))))
      (when (= ff 10) (setq *pf-raw* 1))))
  (if (= (pf-read-block 0 *pf-sector*) 0)
      1
      (let ((b *pf-sector*) (z 0))
        (declare (type u32 b z))
        (dotimes (i 5) (when (= (pf-s8 (+ b 1 i)) #x5A) (setq z (+ z 1))))
        (cond
          ((or (/= (pf-s8 b) 1) (/= z 5))
           (say 0 "portfolio: the image has no Opera volume header")
           1)
          ((/= (pf-s32 (+ b #x4C)) +opera-block+)
           (say 0 "portfolio: an Opera volume with blocks of " (udec (pf-s32 (+ b #x4C))) " bytes is not implemented")
           1)
          (t
           (setq *pf-root-blocks* (pf-s32 (+ b #x58))
                 *pf-root-block* (pf-s32 (+ b #x64))
                 *pf-disc* 1)
           0)))))

(defun pf-name-is (ea name len)
  "is the 32-byte name at EA, in the staging, the LEN bytes at NAME, letter case aside?"
  (declare (type u32 ea name len))
  (if (>= len 32)
      nil
      (let ((same 1))
        (declare (type u8 same))
        (dotimes (i len)
          (when (/= (upcase8 (pf-s8 (+ ea i))) (upcase8 (pf-r8 (+ name i)))) (setq same 0)))
        (and (= same 1) (= (pf-s8 (+ ea len)) 0)))))

(defconstant +opera-dir-max+ 4096)

(defun pf-find-in-dir (first blocks name len)
  "find NAME (LEN bytes) in the directory of BLOCKS blocks from FIRST -> 1 with *PF-ENT-...*, else 0"
  (declare (type u32 first blocks name len))
  (let ((found 0) (end-of-dir 0) (k 0))
    (declare (type u32 k) (type u8 found end-of-dir))
    (loop while (and (= found 0) (= end-of-dir 0) (< k blocks) (< k +opera-dir-max+)) do
      (if (= (pf-read-block (+ first k) *pf-sector*) 0)
          (setq end-of-dir 1)
          (let ((end (pf-s32 (+ *pf-sector* 12))) (off (pf-s32 (+ *pf-sector* 16))) (go 1))
            (declare (type u32 end off) (type u8 go))
            (when (> end +opera-block+) (setq end +opera-block+))
            (loop while (and (= go 1) (<= (+ off 72) end)) do
              (let* ((e (+ *pf-sector* off))
                     (flags (pf-s32 e))
                     (last (pf-s32 (+ e 64))))
                (declare (type u32 e flags last))
                (cond
                  ((or (= flags #xFFFFFFFF) (> last 255)) (setq go 0))
                  ((pf-name-is (+ e 32) name len)
                   (setq *pf-ent-flags* flags
                         *pf-ent-size* (pf-s32 (+ e 16))
                         *pf-ent-blocks* (pf-s32 (+ e 20))
                         *pf-ent-block* (pf-s32 (+ e 68))
                         found 1 go 0))
                  (t
                   (setq off (+ off 68 (* 4 (+ last 1))))
                   (when (/= (logand flags +opera-last-in-dir+) 0) (setq end-of-dir 1 go 0))
                   (when (/= (logand flags +opera-last-in-block+) 0) (setq go 0))))))))
      (setq k (+ k 1)))
    (when (and (= found 0) (= end-of-dir 0) (< k blocks))
      (pf-refuse "a directory of " (udec blocks) " blocks is not implemented (" (udec +opera-dir-max+) " at most)"))
    found))

(defun pf-lookup (path len)
  "the entry of the LEN-byte path at PATH (names apart by /, from the root) -> 1, 0 when there is no such file"
  (declare (type u32 path len))
  (let ((dir *pf-root-block*) (blocks *pf-root-blocks*) (at 0) (ok 1))
    (declare (type u32 dir blocks at) (type u8 ok))
    (loop while (and (= ok 1) (< at len)) do
      (let ((end at))
        (declare (type u32 end))
        (loop while (and (< end len) (/= (pf-r8 (+ path end)) 47)) do (setq end (+ end 1)))
        (if (= (pf-find-in-dir dir blocks (+ path at) (- end at)) 0)
            (setq ok 0)
            (progn
              (when (< end len)
                (if (= (logand *pf-ent-flags* #xFF) +opera-directory+)
                    (setq dir *pf-ent-block* blocks *pf-ent-blocks*)
                    (setq ok 0)))
              (setq at (+ end 1))))))
    (if (and (= ok 1) (> len 0)) 1 0)))
