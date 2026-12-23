;;;; savefile.lisp - a save file written whole or not at all: beside it, its bytes counted, then renamed over it.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A machine that keeps a game's save in the guest's file system (--saves)
;;;; must not open the file itself to write it: a kit stopped in between, or
;;;; a full disk, leaves it empty or short. FILE-WRITE-WHOLE writes PATH.new
;;;; and gives it the name when every byte is there; until then PATH holds
;;;; what it held. PATH.new lies in PATH's folder, as a rename needs it; one
;;;; that a stop left is written over by the next save and never read as the
;;;; save (but on the PS3, whose files are only given the name .new when they
;;;; are whole: tools/ctil/resolute/lv2/lv2.c, fs_recover). The bytes are not
;;;; forced to the disk before the rename: a power cut can still cost them.
;;;;
;;;; A save that is a symbolic link stays one: the file it names is the one
;;;; replaced (host_fs_replace). One that may not be written (read-only) is not
;;;; replaced. Two kits with one save share its PATH.new, and the last to write
;;;; wins, as before.
;;;;
;;;; A save that is there and cannot be opened, or read to its end, is the
;;;; user's and no new one: a machine that ran on without it would write the
;;;; game's next save over it. SAVE-FILE-OPEN and SAVE-FILE-READ say so, and
;;;; the machine runs nothing. A machine that names a save after the game's
;;;; code (SAVE-NAME-PUT) names it after the image's sum where the code can be
;;;; in no file's name: homebrew's is often four zeros.
;;;;
;;;; A save file can be longer than the machine's save memory (another program
;;;; put a clock's time after it, or padded it): SAVE-FILE-TAIL brings what is
;;;; past the memory's bytes, so that the whole file is written back.
;;;;
;;;; A save state brings the save memory as it was, and the game's next save then goes over the file, with whatever was
;;;; saved since the state. The first write of a file after a load keeps what the file has beside it, as PATH.1 (or the next
;;;; number that is free), and says so; what a kept file has already is not kept twice. A load writes nothing by itself.
;;;; DEFINE-SAVES-OVER-STATES is that for a machine whose save memory is in its states.
;;;;
;;;; DEFINE-CARTRIDGE-SAVE is all of it for a machine whose save is named after
;;;; its image and is one piece of memory.
;;;;
;;;; Loaded after XSPE_LIB by the machines that use it (their files.cmake).

(in-package :lib)

(defconstant save-file-max #x100000)    ; the longest save file of a cartridge, with what other programs put after it

(defhost host-fs-open ((path u32) (len u32) (flags u32)) s32 -1)
(defhost host-fs-close ((h u32)) s32 0)
(defhost host-fs-read ((h u32) (ea u32) (n u64)) s64 0)
(defhost host-fs-size ((h u32)) s64 0)
(defhost host-fs-seek ((h u32) (off s64) (whence u32)) s64 off)
(defhost host-fs-write ((h u32) (ea u32) (n u64)) s64 n)
(defhost host-fs-mkdir ((path u32) (len u32)) s32 0)
(defhost host-fs-unlink ((path u32) (len u32)) s32 0)
(defhost host-fs-replace ((from u32) (flen u32) (to u32) (tlen u32)) s32 -1)

;; each of a machine's save files by its number, 0 to 3
(declaim (type (simple-array u8 (4)) *save-file-wait* *save-file-failed*) (type u8 *save-file-last*))
;; the calls left out after a failure; 1: the last write failed, and that was said
(defparameter *save-file-wait* (make-array 4 :element-type 'u8 :initial-element 0))
(defparameter *save-file-failed* (make-array 4 :element-type 'u8 :initial-element 0))
(defparameter *save-file-last* 0)        ; 1: the run ends, 2: a state is about to load: no later try comes (SAVE-FILES-LAST)
(declaim (type (simple-array u8 (4)) *save-file-over*))
(defparameter *save-file-over* (make-array 4 :element-type 'u8 :initial-element 0)) ; 1: a state was loaded since the file was written

(defun save-code-p (at)
  "can the game code, the 4 guest bytes at AT, be in a file's name on every host? A 0 ends a name, a / divides it"
  (declare (type u32 at))
  (dotimes (i 4)
    (let ((c (mem-read 8 (+ at i))))
      ;; " * / : < > ? \ |
      (when (or (< c 32) (= c 34) (= c 42) (= c 47) (= c 58) (= c 60) (= c 62) (= c 63) (= c 92) (= c 124))
        (return-from save-code-p nil))))
  t)

(defun save-name-sum (at ea n)
  "0 when the game code at AT names the save; else what does, the CRC-32 of the image, the N guest bytes at EA. The machine
   keeps it beside the image, in its state too"
  (declare (type u32 at ea n))
  (if (save-code-p at) 0 (max 1 (crc32 ea n))))

(defun save-hex-put (to v)
  "V's 8 hex digits at TO -> 8"
  (declare (type u32 to v))
  (dotimes (i 8 8)
    (let ((d (logand (ash v (- (* 4 (- 7 i)))) #xF)))
      (mem-write 8 (+ to i) (if (< d 10) (+ 48 d) (+ 55 d))))))

(defun save-name-put (to at sum)
  "the save's name at TO: the game code at AT, or SAVE-NAME-SUM's SUM -> its length, 4 or 8, so that neither is the other's"
  (declare (type u32 to at sum))
  (if (/= sum 0)
      (save-hex-put to sum)
      (progn (guest-move to at 4) 4)))

(defun save-name-say (at sum)
  (declare (type u32 at sum))
  (when (/= sum 0)
    (say 0 "save: the game's code (" (hex (mem-read 32 at :be) 8) "h) can be in no file's name: its save is named after the"
         " image's CRC-32, " (hex sum 8)))
  nil)

(defun save-file-open (path len)
  "the save file named by the LEN bytes at PATH, to read -> its handle; -1 when there is none, a new save; -2 when it is
   there and cannot be opened (said)"
  (declare (type u32 path len))
  (let ((h (host-fs-open path len 0)))
    (declare (type s32 h))
    (if (>= h -1)
        h
        (progn (say 0 "save: " (text path len)
                    " is there and cannot be opened: nothing is run, the file stays as it is")
               -2))))

(defun save-file-read (h path len ea n)
  "the save file open as H, named by the LEN bytes at PATH, to guest EA, N bytes at most -> how many; -2 when it has
   more than could be read (said)"
  (declare (type u32 h path len ea) (type u64 n))
  (let ((size (host-fs-size h)) (got (host-fs-read h ea n)))
    (declare (type s64 size got))
    (if (>= got (max 0 (min size (the s64 n))))
        got
        (progn (say 0 "save: " (text path len)
                    " is there and cannot be read: nothing is run, the file stays as it is")
               -2))))

(defun save-file-size (h)
  "how many bytes the save file open as H has: SAVE-FILE-READ stops at the bytes asked for, and says nothing of more"
  (declare (type u32 h))
  (host-fs-size h))

(defun save-file-close (h)
  "close a save file handle opened by SAVE-FILE-OPEN"
  (declare (type u32 h))
  (host-fs-close h))

(defun save-file-mkdir (path len)
  "create the save directory named by the LEN bytes at PATH"
  (declare (type u32 path len))
  (host-fs-mkdir path len))

(defun file-write-whole (path len ea n)
  "the N guest bytes at EA as the guest file named by the LEN bytes at PATH -> 1; 0 when not every byte could be
   written, and the file is what it was"
  (declare (type u32 path len ea) (type u64 n))
  (let* ((top *stage-top*) (new (stage-alloc (+ len 4))) (nlen (+ len 4)) (r 0))
    (declare (type u32 new nlen) (type u8 r))
    (unless (= new 0)
      (guest-move new path len)
      (put-literal (+ new len) ".new")
      (let ((h (host-fs-open new nlen #o1101)))   ; write, create, truncate
        (when (>= h 0)
          (let ((done (host-fs-write h ea n)))
            (when (and (= (host-fs-close h) 0) (= done n) (= (host-fs-replace new nlen path len) 0)) (setq r 1)))
          (when (= r 0) (host-fs-unlink new nlen)))))
    (setq *stage-top* top)
    r))

(defun save-file-tail (path len ea n max)
  "what the save file named by the LEN bytes at PATH has past the save memory's N bytes at EA, read to EA + N ->
   the bytes of the whole file to write, N when it has no more; 0 when its size cannot be told, the rest cannot be
   read, or it has more than MAX"
  (declare (type u32 path len ea) (type u64 n max))
  (let ((h (host-fs-open path len 0)) (all n))
    (declare (type s32 h) (type u64 all))
    (cond ((>= h 0)
           (let* ((size (host-fs-size h)) (more (- size (the s64 n))))
             (declare (type s64 size more))
             (cond ((< size 0) (setq all 0))
                   ((> more 0)
                    (setq all (if (and (<= size (the s64 max)) (= (host-fs-seek h n 0) n)
                                       (= (host-fs-read h (wrap 32 (+ ea n)) more) more))
                                  (wrap 64 size)
                                  0)))))
           (host-fs-close h))
          ((< h -1) (setq all 0)))
    all))

(defun save-file-waits (k)
  "1: this vertical blank's try to write the machine's save file K is left out, as the last one failed (60 of them)"
  (declare (type u8 k))
  (if (and (> (aref *save-file-wait* k) 0) (= *save-file-last* 0))
      (progn (setf (aref *save-file-wait* k) (- (aref *save-file-wait* k) 1)) 1)
      0))

(defun save-file-tried (k path len done)
  "the machine's save file K was written (DONE 1) or could not be -> its new dirty flag: 0 written; 1 not, said the
   first time, and SAVE-FILE-WAITS leaves out 60 vertical blanks"
  (declare (type u8 k done) (type u32 path len))
  (cond ((= done 1)
         (when (= (aref *save-file-failed* k) 1) (say 0 "save: " (text path len) " is written again"))
         (setf (aref *save-file-failed* k) 0 (aref *save-file-wait* k) 0)
         0)
        (t (cond ((= *save-file-last* 1)
                  (say 0 "save: cannot write " (text path len)
                       " at the end of the run: what changed since it was last written is lost"))
                 ((= *save-file-last* 2)
                  (say 0 "save: cannot write " (text path len)
                       " before a state is loaded: what changed since it was last written is lost with the load"))
                 ((= (aref *save-file-failed* k) 0)
                  (say 0 "save: cannot write " (text path len) ": the file stays as it was; tried again later")))
           (setf (aref *save-file-failed* k) 1 (aref *save-file-wait* k) 60)
           1)))

(defun save-file-same-p (path len ea n)
  "1 when the file named by the LEN bytes at PATH is the N guest bytes at EA, 0 when it is another; -1 when there is none"
  (declare (type u32 path len ea) (type u64 n))
  (let ((h (host-fs-open path len 0)) (same 0) (top *stage-top*))
    (declare (type s32 h) (type s32 same))
    (when (= h -1) (return-from save-file-same-p -1))
    (when (>= h 0)
      (when (= (host-fs-size h) (the s64 n))
        (let ((b (stage-alloc (wrap 32 n))))
          (declare (type u32 b))
          (when (and (/= b 0) (= (host-fs-read h b n) (the s64 n)))
            (setq same 1)
            (dotimes (i (wrap 32 n)) (when (/= (mem-read 8 (+ b i)) (mem-read 8 (+ ea i))) (setq same 0) (return))))))
      (host-fs-close h))
    (setq *stage-top* top)
    same))

(defconstant save-kept-max 99)          ; as many older saves are kept beside a file

(defun save-kept-name (at len i)
  "\".I\" after the LEN bytes at AT, I from 1 to 99 -> the length of all"
  (declare (type u32 at len i))
  (mem-write 8 (+ at len) 46)
  (if (< i 10)
      (progn (mem-write 8 (+ at len 1) (+ 48 i)) (+ len 2))
      (progn (mem-write 8 (+ at len 1) (+ 48 (floor i 10))) (mem-write 8 (+ at len 2) (+ 48 (mod i 10))) (+ len 3))))

(defun save-file-keep (path len)
  "a state was loaded, and the save file named by the LEN bytes at PATH is about to be written: what it has is kept beside
   it, said -> 1; 0 when it is there and could not be kept"
  (declare (type u32 path len))
  (let* ((top *stage-top*) (h (host-fs-open path len 0)) (size (if (>= h 0) (host-fs-size h) 0))
         (kept (stage-alloc (+ len 4))) (b (if (<= 0 size save-file-max) (stage-alloc (max 1 (wrap 32 size))) 0)) (r 0))
    (declare (type s32 h) (type s64 size) (type u32 top kept b) (type u8 r))
    (cond ((= h -1) (setq r 1))         ; no file: nothing is lost
          ((and (>= h 0) (/= kept 0) (/= b 0) (= (host-fs-read h b (wrap 64 size)) size))
           (guest-move kept path len)
           (let ((i 1))
             (declare (type u32 i))
             (loop
               (when (> i save-kept-max)
                 (say 0 "save: " (udec save-kept-max) " older saves are kept beside " (text path len)
                      " already: what it has now is written over and not kept. Those that are not wanted can be deleted")
                 (setq r 1)
                 (return))
               (let* ((klen (save-kept-name kept len i))
                      (same (save-file-same-p kept klen b (wrap 64 size))))
                 (declare (type u32 klen) (type s32 same))
                 (when (= same 1) (setq r 1) (return))
                 (when (= same -1)
                   (setq r (file-write-whole kept klen b (wrap 64 size)))
                   (when (= r 1)
                     (say 0 "save: a state was loaded, and the game saves over " (text path len)
                          ", which may be newer: what it had is kept as " (text kept klen)))
                   (return)))
               (setq i (+ i 1))))))
    (when (>= h 0) (host-fs-close h))
    (setq *stage-top* top)
    r))

(defun save-file-put (k path len ea n)
  "FILE-WRITE-WHOLE of the machine's save file K, after what SAVE-FILE-KEEP keeps of it"
  (declare (type u8 k) (type u32 path len ea) (type u64 n))
  (when (= (aref *save-file-over* k) 1)
    (when (and (/= (save-file-same-p path len ea n) 1) (= (save-file-keep path len) 0)) (return-from save-file-put 0))
    (setf (aref *save-file-over* k) 0))
  (file-write-whole path len ea n))

(defun save-file-flush (k path len ea n)
  "the machine's save file K changed, at a vertical blank -> its new dirty flag, SAVE-FILE-TRIED's. N 0,
   SAVE-FILE-TAIL's failure, is a write that failed"
  (declare (type u8 k) (type u32 path len ea) (type u64 n))
  (if (= (save-file-waits k) 1)
      1
      (save-file-tried k path len (if (and (/= n 0) (= (save-file-put k path len ea n) 1)) 1 0))))

(defmacro save-files-last (&body flush)
  "FLUSH, a machine's own, as the run ends: a save not yet written is tried once more, and its loss said"
  `(progn (setq *save-file-last* 1) ,@flush (setq *save-file-last* 0)))

(defmacro define-saves-over-states (flush &rest dirty)
  "a machine whose save memory is in its states: FLUSH writes the saves that changed, each place DIRTY says that one did.
   (SAVES-BEFORE-LOAD), before a state loads: what waits is written, or its loss said. (SAVES-LOADED), after it: nothing
   is written until the game saves, and then the file's own save is kept"
  `(progn
     (defun ,(intern "SAVES-BEFORE-LOAD" *package*) () (setq *save-file-last* 2) ,flush (setq *save-file-last* 0) nil)
     (defun ,(intern "SAVES-LOADED" *package*) ()
       (setf ,@(loop for d in dirty append (list d 0)))
       (dotimes (k 4) (setf (aref *save-file-over* k) 1 (aref *save-file-wait* k) 0))
       nil)))

(defun save-file-rest (path len ea n got)
  "GOT, SAVE-FILE-READ's answer for the N bytes of save memory at EA; -2 for a file that has more behind them than could
   be written back (said)"
  (declare (type u32 path len ea) (type u64 n) (type s64 got))
  (if (or (< got (the s64 n)) (/= (save-file-tail path len ea n save-file-max) 0))
      got
      (progn (say 0 "save: " (text path len) " has more than " (udec save-file-max)
                  " bytes or cannot be read: nothing is run, the file stays as it is")
             -2)))

(defmacro define-cartridge-save (load store dir name name-len buf ea)
  "LOAD and STORE, a cartridge's save file FS-ROOT/DIR/NAME.sav (NAME the image's file name: NAME-LEN bytes at the guest
   address NAME). BUF holds a staging buffer of 4096 bytes for its path. The save memory is at EA, with SAVE-FILE-MAX
   bytes of its own. (LOAD n) reads its N bytes: how many the file had, -1 when there is none, -2 when it cannot be read
   whole or has more than SAVE-FILE-MAX (said; nothing is to run). (STORE n) writes them, with what the file has past
   them -> the new dirty flag, SAVE-FILE-FLUSH's"
  (let ((path (intern (format nil "~A-PATH" (symbol-name load)) *package*)) (dir-path (format nil "/~A/" dir)))
    `(progn
       (defun ,path ()
         ,(format nil "\"~ANAME.sav\" in staging -> its length" dir-path)
         (when (= ,buf 0) (setq ,buf (stage-alloc 4096)))
         (let ((n (put-literal ,buf ,dir-path)) (k (min ,name-len 3000)))
           (declare (type u32 n k))
           (dotimes (j k) (mem-write 8 (+ ,buf n j) (mem-read 8 (+ ,name j))))
           (+ n k (put-literal (+ ,buf n k) ".sav"))))
       (defun ,load (n)
         (declare (type u32 n))
         (let* ((len (,path))
                (h (progn (save-file-mkdir ,buf ,(1- (length dir-path))) (save-file-open ,buf len)))
                (got h))
           (declare (type u32 len) (type s32 h) (type s64 got))
           (when (>= h 0)
             (setq got (save-file-read h ,buf len ,ea n))
             (save-file-close h)
             (setq got (save-file-rest ,buf len ,ea n got)))
           got))
       (defun ,store (n)
         (declare (type u32 n))
         (let ((len (,path)))
           (declare (type u32 len))
           (save-file-flush 0 ,buf len ,ea (save-file-tail ,buf len ,ea n save-file-max)))))))
