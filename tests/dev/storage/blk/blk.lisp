;;;; blk.lisp - tests of the block medium's writes: the overlay's file, its next run, in place, a commit.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Each step stands for a run of the kit: the medium opened over the image, the wide space's map empty, BLK-STORE
;;;; with its choice. The image blk-t.img has 8 blocks of 512 bytes, block N all the byte "1" + N:
;;;;  1. the first run: a new overlay's file blk-t.img.xov takes block 2's write; the image keeps its bytes;
;;;;  2. the next run loads it: block 2 as written, 1 block;
;;;;  3. written in place while the overlay is not committed: refused, no writes;
;;;;  4. a commit: block 2 into the image, the file removed, a new one made;
;;;;  5. a commit (of no blocks) and in place: block 5 written into the image, no overlay's file left;
;;;;  6. an overlay's file of another image's size: left as it is, the writes last the run;
;;;;  7. a save state: it has the medium's struct, the disks it was made with and the wide space, but no host file.
;;;;     It is loaded in a run whose image has another handle: refused when the disk's writes go elsewhere, it is on
;;;;     another drive, the image has another size or name (to its last letter), or its overlay's map cannot be read,
;;;;     with both files byte for byte as they were; else the writes go to this run's files, and the overlay's file
;;;;     keeps what was written after the state was made;
;;;;  8. an overlay's file with no map, only its header: left as it is, the writes last the run;
;;;;  9. an empty image named before the disk: not opened, and a state is loaded beside it;
;;;; 10. a write that the overlay's file does not take: the block is not marked as written;
;;;; 11. a commit of an overlay's file cut before a block that its map names, and of one with no map: the blocks that
;;;;     are there go into the image, the others stay the image's, and the file is kept.
;;;; The files are removed at the start and at the end.

(in-package :dev.storage.blk)

(declaim (type blk *m*) (type u32 *fails* *nm* *nm2* *nx* *nx2* *buf* *long* *big*))
(defparameter *m* (make-blk))
(defparameter *fails* 0)
(defparameter *nm* 0)     ; "blk-t.img"
(defparameter *nx* 0)     ; "blk-t.img.xov"
(defparameter *nm2* 0)    ; "blk-u.img"
(defparameter *nx2* 0)    ; "blk-u.img.xov"
(defparameter *long* 0)   ; a name of 70 letters
(defparameter *big* 0)    ; 8 KiB: an overlay's file of 8 blocks
(defparameter *buf* 0)    ; 4096 flat bytes

(defconstant +base+ #x1000000000)          ; the overlay's base in the wide space
(defconstant +base2+ #x4000000000)         ; another drive's

(defun chk (what got want)
  (declare (type u64 got want))
  (host-write-string (if (= got want) "ok " "FAIL ")) (host-write-string what) (host-write-string ": ")
  (host-write-hex got 2)
  (unless (= got want)
    (host-write-string " want ") (host-write-hex want 2)
    (setq *fails* (+ *fails* 1)))
  (host-newline))

(defun fill-buf (v n)
  (declare (type u32 v n))
  (dotimes (i n) (mem-write 8 (+ *buf* i) v)))

(defun same-p (v n)
  "1 when the N bytes of the buffer are all V"
  (declare (type u32 v n))
  (let ((ok 1))
    (declare (type u32 ok))
    (dotimes (i n) (unless (= (mem-read 8 (+ *buf* i)) v) (setq ok 0)))
    ok))

(defun exists (p n)
  "1 when the host file named by the N bytes at P is there"
  (declare (type u32 p n))
  (let ((h (host-file-open p n)))
    (declare (type (signed-byte 32) h))
    (if (< h 0) 0 (progn (host-file-close (wrap 32 h)) 1))))

(defun image-block (p n k)
  "block K of the image named by the N bytes at P, read straight from the host file, all one byte -> it, else FFFFh"
  (declare (type u32 p n k))
  (let ((h (host-file-open p n)))
    (declare (type (signed-byte 32) h))
    (fill-buf 0 512)
    (host-file-read (wrap 32 h) (* k 512) *buf* 512)
    (host-file-close (wrap 32 h))
    (if (= (same-p (mem-read 8 *buf*) 512) 1) (mem-read 8 *buf*) #xFFFF)))

(defun make-image (p n blocks)
  "the image named by the N bytes at P: BLOCKS blocks, block K all the byte \"1\" + K"
  (declare (type u32 p n blocks))
  (let ((h (host-file-create p n)))
    (declare (type (signed-byte 32) h))
    (dotimes (k blocks)
      (fill-buf (+ 49 k) 512)
      (host-file-write (wrap 32 h) (* k 512) *buf* 512))
    (host-file-close (wrap 32 h))))

(defun run-start (m p n rw commit)
  "a run: the medium over the image, an empty map, BLK-STORE -> its answer"
  (declare (type blk m) (type u32 p n rw commit))
  (wmem-write 8 (+ +base+ +blk-overlay-map+) 0 :le)
  (blk-open m p n 512)
  (blk-set-overlay m +base+)
  (blk-store m p n rw commit))

(defun read-block (m k)
  "block K through the medium, all one byte -> it, else FFFFh"
  (declare (type blk m) (type u32 k))
  (fill-buf 0 512)
  (blk-read m k *buf*)
  (if (= (same-p (mem-read 8 *buf*) 512) 1) (mem-read 8 *buf*) #xFFFF))

(defun write-block (m k v)
  (declare (type blk m) (type u32 k v))
  (fill-buf v 512)
  (blk-write m k *buf*))

(defun clean ()
  (host-file-remove *nm* 9) (host-file-remove *nx* 13) (host-file-remove *nm2* 9) (host-file-remove *nx2* 13))

;;; ---- a save state ------------------------------------------------------------------------------------

(define-state-mirror blk-copy-all blk-same-all blk)
(declaim (type blk *st*) (type (simple-array u64 (200)) *st-disks*) (type (simple-array u8 (4096)) *st-wide*)
         (type u8 *st-map*) (type (signed-byte 32) *other*))
(defparameter *st* (make-blk))
(declaim (type blk *m2*))
(defparameter *m2* (make-blk))             ; another drive's medium
(defparameter *st-disks* (make-array 200 :element-type 'u64 :initial-element 0))
(defparameter *st-wide* (make-array 4096 :element-type 'u8 :initial-element 0))
(defparameter *st-map* 0)
(defparameter *other* -1)

(defun state-save (m)
  "what a state holds: the machine's globals, so the struct and the list of the disks, and the wide space"
  (declare (type blk m))
  (blk-state-note)
  (blk-copy-all *st* m)
  (dotimes (i 200) (setf (aref *st-disks* i) (aref *blk-disks* i)))
  (dotimes (i 4096) (setf (aref *st-wide* i) (wmem-read 8 (+ +base+ i))))
  (setq *st-map* (wmem-read 8 (+ +base+ +blk-overlay-map+)))
  nil)

(defun state-load (m)
  "the state in the place of the run's globals and wide space -> what the machine's check answers, + 4"
  (declare (type blk m))
  (blk-state-forget)
  (blk-copy-all m *st*)
  (dotimes (i 200) (setf (aref *blk-disks* i) (aref *st-disks* i)))
  (dotimes (i 4096) (wmem-write 8 (+ +base+ i) (aref *st-wide* i)))
  (wmem-write 8 (+ +base+ +blk-overlay-map+) *st-map*)
  (+ 4 (blk-state-check 0)))

(defun process-end (m)
  "the run's end, and a new process: no file open, the medium with no number"
  (declare (type blk m))
  (blk-close m)
  (when (>= *other* 0) (host-file-close (wrap 32 *other*)) (setq *other* -1))
  (setf (blk-no m) -1 (blk-overlay m) 0)
  (setq *blk-n* 0))

(defun other-file ()
  "another host file opened before the disk, so the disk's handles are others than in the run that saved"
  (setq *other* (host-file-open *nm2* 9)))

(defun file-sum (p n)
  "a sum over the bytes and places of the host file named by the N bytes at P, and its size"
  (declare (type u32 p n))
  (let ((h (host-file-open p n)) (sum 7))
    (declare (type (signed-byte 32) h) (type u64 sum))
    (when (>= h 0)
      (let ((size (host-file-size (wrap 32 h))) (at 0))
        (declare (type u64 at))
        (loop while (< (sext 64 at) size)
              do (fill-buf 0 512)
                 (host-file-read (wrap 32 h) at *buf* 512)
                 (dotimes (i 512) (setq sum (wrap 64 (+ (* sum 31) (mem-read 8 (+ *buf* i))))))
                 (setq at (+ at 512)))
        (setq sum (wrap 64 (+ (* sum 31) size))))
      (host-file-close (wrap 32 h)))
    sum))

(defun load-refused (what m)
  "the state loaded: refused, and both files as they were. A load that is not refused goes on to the guest's next write"
  (declare (type string what) (type blk m))
  (let ((image (file-sum *nm* 9)) (overlay (file-sum *nx* 13)) (r (state-load m)))
    (chk what r 0)
    (when (and (/= r 0) (blk-writable-p m)) (write-block m 3 84))
    (chk "7. the image as it was" (if (= (file-sum *nm* 9) image) 1 0) 1)
    (chk "7. the overlay's file as it was" (if (= (file-sum *nx* 13) overlay) 1 0) 1)))

(defun cut-overlay (n)
  "the overlay's file *NX* cut to its first N bytes"
  (declare (type u32 n))
  (let ((h (host-file-open *nx* 13)))
    (declare (type (signed-byte 32) h))
    (host-file-read (wrap 32 h) 0 *big* n)
    (host-file-close (wrap 32 h))
    (setq h (host-file-create *nx* 13))
    (host-file-write (wrap 32 h) 0 *big* n)
    (host-file-close (wrap 32 h)))
  nil)

(defun short-cases (m)
  (declare (type blk m))
  (host-file-remove *nx* 13)
  (make-image *nm* 9 8)
  ;; the overlay's file takes no write
  (run-start m *nm* 9 0 0)
  (host-file-close (wrap 32 (blk-ovf m)))
  (write-block m 3 70)
  (chk "10. a write that failed: no block written" (blk-written m) 0)
  (chk "10. block 3 the image's (4)" (read-block m 3) 52)
  (process-end m)
  ;; the file ends before block 5, which its map names
  (run-start m *nm* 9 0 0)
  (write-block m 2 90)
  (write-block m 5 89)
  (process-end m)
  (cut-overlay (+ 4096 (* 3 512)))
  (run-start m *nm* 9 0 0)
  (chk "11. block 5, not in the file: zeros" (read-block m 5) 0)
  (process-end m)
  (chk "11. committed in part: the overlay's file kept" (run-start m *nm* 9 0 1) +blk-store-loaded+)
  (chk "11. the image's block 2 committed (Z)" (image-block *nm* 9 2) 90)
  (chk "11. the image's block 5 kept (6)" (image-block *nm* 9 5) 54)
  (process-end m)
  (cut-overlay 64)
  (chk "11. no map: not committed, the run's" (run-start m *nm* 9 0 1) +blk-store-run+)
  (chk "11. the overlay's file kept" (exists *nx* 13) 1)
  (process-end m)
  nil)

(defun state-cases (m)
  (declare (type blk m))
  (clean)
  (make-image *nm* 9 8)
  (make-image *nm2* 9 2)
  (process-end m)
  ;; made with an overlay's file that has block 2
  (run-start m *nm* 9 0 0)
  (write-block m 2 90)
  (state-save m)
  (process-end m)
  ;; the same disk, block 4 written since: both blocks stay in the file, and a new one goes to this run's file
  (other-file)
  (run-start m *nm* 9 0 0)
  (write-block m 4 89)
  (chk "7. the same disk: loaded" (state-load m) 4)
  (write-block m 6 88)
  (chk "7. 3 blocks written" (blk-written m) 3)
  (process-end m)
  (chk "7. the next run loads the file" (run-start m *nm* 9 0 0) +blk-store-loaded+)
  (chk "7. block 2, before the state (Z)" (read-block m 2) 90)
  (chk "7. block 4, after the state (Y)" (read-block m 4) 89)
  (chk "7. block 6, after the load (X)" (read-block m 6) 88)
  (chk "7. the other file kept (1)" (image-block *nm2* 9 0) 49)
  (process-end m)
  ;; committed before the load: the file is new, so the state's map says nothing of it
  (run-start m *nm* 9 0 1)
  (chk "7. committed, then loaded" (state-load m) 4)
  (chk "7. no block in the new file" (blk-written m) 0)
  (chk "7. block 2 the image's (Z)" (read-block m 2) 90)
  (process-end m)
  ;; this run writes in place
  (run-start m *nm* 9 1 1)
  (load-refused "7. made with an overlay, this run in place: refused" m)
  ;; made in place, this run with an overlay
  (write-block m 1 87)
  (state-save m)
  (process-end m)
  (run-start m *nm* 9 0 0)
  (write-block m 5 86)
  (load-refused "7. made in place, this run with an overlay: refused" m)
  (process-end m)
  ;; no disk in this run; another image of the same size; one of another size
  (load-refused "7. no disk in this run: refused" m)
  (process-end m)
  (make-image *nm2* 9 8)
  (run-start m *nm2* 9 1 1)
  (load-refused "7. another image of that size: refused" m)
  (process-end m)
  (make-image *nm* 9 9)
  (host-file-remove *nx* 13)
  (run-start m *nm* 9 1 1)
  (load-refused "7. the image has another size: refused" m)
  (process-end m)
  ;; the same disk on another drive, block 4 written since: the state's drive has a map of its own, without block 4
  (make-image *nm* 9 8)
  (run-start m *nm* 9 0 0)
  (write-block m 2 90)
  (state-save m)
  (process-end m)
  (wmem-write 8 (+ +base2+ +blk-overlay-map+) 0 :le)
  (blk-open m *nm* 9 512)
  (blk-set-overlay m +base2+)
  (chk "7. the disk on another drive: its overlay loaded" (blk-store m *nm* 9 0 0) +blk-store-loaded+)
  (write-block m 4 89)
  (load-refused "7. a state of the other drive: refused" m)
  (process-end m)
  (run-start m *nm* 9 0 0)
  (chk "7. block 4, written before that load (Y)" (read-block m 4) 89)
  (process-end m)
  (host-file-remove *nx* 13)
  ;; the overlay's file cannot be read any more
  (run-start m *nm* 9 0 0)
  (write-block m 2 90)
  (state-save m)
  (host-file-close (wrap 32 (blk-ovf m)))
  (load-refused "7. the overlay's map cannot be read: refused" m)
  (process-end m)
  ;; two names of 70 letters, the last one another
  (dotimes (i 69) (mem-write 8 (+ *long* i) 98))
  (mem-write 8 (+ *long* 69) 49)
  (make-image *long* 70 8)
  (run-start m *long* 70 1 0)
  (state-save m)
  (chk "7. a name of 70 letters: loaded" (state-load m) 4)
  (process-end m)
  (host-file-remove *long* 70)
  (mem-write 8 (+ *long* 69) 50)
  (make-image *long* 70 8)
  (run-start m *long* 70 1 0)
  (chk "7. another last letter: refused" (state-load m) 0)
  (process-end m)
  (host-file-remove *long* 70)
  ;; the writes last the run: the state's map is the truth, its blocks are in the wide space with it
  (make-image *nm2* 9 2)
  (run-start m *nm2* 9 0 0)
  (process-end m)
  (make-image *nm2* 9 3)
  (run-start m *nm2* 9 0 0)
  (write-block m 1 85)
  (state-save m)
  (process-end m)
  (run-start m *nm2* 9 0 0)
  (chk "7. writes that last the run: loaded" (state-load m) 4)
  (chk "7. 1 block written" (blk-written m) 1)
  (chk "7. block 1, the state's (U)" (read-block m 1) 85)
  (process-end m)
  ;; an overlay's file cut after its header
  (run-start m *nm* 9 0 0)
  (process-end m)
  (cut-overlay 64)
  (let ((overlay (file-sum *nx* 13)))
    (chk "8. an overlay's file with no map: the run's" (run-start m *nm* 9 0 0) +blk-store-run+)
    (write-block m 0 81)
    (chk "8. block 0 as written in the run (Q)" (read-block m 0) 81)
    (process-end m)
    (chk "8. the overlay's file as it was" (if (= (file-sum *nx* 13) overlay) 1 0) 1))
  ;; an empty image before the disk
  (host-file-remove *nx* 13)
  (host-file-close (wrap 32 (host-file-create *nm2* 9)))
  (chk "9. an empty image: not opened" (blk-open *m2* *nm2* 9 512) 0)
  (run-start m *nm* 9 0 0)
  (chk "9. it took no number: the disk has the first" (wrap 32 (blk-no m)) 0)
  (write-block m 2 90)
  (state-save m)
  (write-block m 4 89)
  (let ((overlay (file-sum *nx* 13)))
    (chk "9. beside it: loaded" (state-load m) 4)
    (chk "9. the overlay's file as it was" (if (= (file-sum *nx* 13) overlay) 1 0) 1))
  (write-block m 6 88)
  (process-end m)
  (run-start m *nm* 9 0 0)
  (chk "9. block 4, after the state (Y)" (read-block m 4) 89)
  (chk "9. block 6, after the load (X)" (read-block m 6) 88)
  (process-end m)
  nil)

(defun set-names ()
  (setq *nm* (stage-alloc 16) *nx* (stage-alloc 16) *nm2* (stage-alloc 16) *nx2* (stage-alloc 16)
        *buf* (stage-alloc 4096) *long* (stage-alloc 80) *big* (stage-alloc 8192))
  (put-literal *nm* "blk-t.img") (put-literal *nx* "blk-t.img.xov")
  (put-literal *nm2* "blk-u.img") (put-literal *nx2* "blk-u.img.xov")
  nil)

(define-entry main "main" ()
  (host-wmem-reserve 40)
  (set-names)
  (clean)
  (make-image *nm* 9 8)
  (let ((m *m*))
    ;; 1. the first run
    (chk "1. a new overlay's file" (run-start m *nm* 9 0 0) +blk-store-new+)
    (write-block m 2 90)
    (chk "1. block 2 as written (Z)" (read-block m 2) 90)
    (chk "1. block 3 the image's (4)" (read-block m 3) 52)
    (blk-close m)
    (chk "1. the image's block 2 kept (3)" (image-block *nm* 9 2) 51)
    (chk "1. blk-t.img.xov made" (exists *nx* 13) 1)
    ;; 2. the next run
    (chk "2. the overlay's file loaded" (run-start m *nm* 9 0 0) +blk-store-loaded+)
    (chk "2. 1 block written" (blk-written m) 1)
    (chk "2. block 2 from the file (Z)" (read-block m 2) 90)
    (chk "2. block 1 the image's (2)" (read-block m 1) 50)
    (blk-close m)
    ;; 3. in place with an overlay not committed
    (chk "3. in place, the overlay not committed: refused" (run-start m *nm* 9 1 0) +blk-store-refused+)
    (chk "3. no writes" (if (blk-writable-p m) 1 0) 0)
    (blk-close m)
    ;; 4. a commit, then a new overlay's file
    (chk "4. committed, a new overlay's file" (run-start m *nm* 9 0 1) +blk-store-new+)
    (chk "4. the image's block 2 committed (Z)" (image-block *nm* 9 2) 90)
    (chk "4. block 2 through the medium (Z)" (read-block m 2) 90)
    (chk "4. no block written in the new file" (blk-written m) 0)
    (blk-close m)
    ;; 5. a commit and in place
    (chk "5. committed, then in place" (run-start m *nm* 9 1 1) +blk-store-rw+)
    (chk "5. no overlay's file left" (exists *nx* 13) 0)
    (write-block m 5 87)
    (chk "5. block 5 through the medium (W)" (read-block m 5) 87)
    (blk-close m)
    (chk "5. the image's block 5 written (W)" (image-block *nm* 9 5) 87)
    (chk "5. its block 6 kept (7)" (image-block *nm* 9 6) 55)
    ;; 6. an overlay's file of another image
    (make-image *nm2* 9 2)
    (chk "6. blk-u.img's overlay made" (run-start m *nm2* 9 0 0) +blk-store-new+)
    (blk-close m)
    (make-image *nm2* 9 3)
    (chk "6. blk-u.img of 3 blocks: the overlay's file does not fit, the run's" (run-start m *nm2* 9 0 0) +blk-store-run+)
    (write-block m 0 81)
    (chk "6. block 0 as written in the run (Q)" (read-block m 0) 81)
    (blk-close m)
    (chk "6. blk-u.img.xov left" (exists *nx2* 13) 1)
    (state-cases m)
    (short-cases m))
  (clean)
  (host-write-string "failures: ") (host-write-udec *fails*) (host-newline))

#-ctil (main)
