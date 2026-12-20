;;;; ar.lisp - the members of an archive, which the link takes as a set of xcc's objects (ar.c)
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The format is the common one of ar(1) ([FBSD-AR5]; "/SYM64/" from memory of GNU's, unverified): the magic
;;;; "!<arch>\n", then for each member a head of 60 bytes (the name in 16, the date in 12, the owner in 6, the
;;;; group in 6, the mode in 8, the size in 10, in decimal, then "`\n") and its bytes, to an even place. GNU's form
;;;; ends a name with '/', keeps the long names in the member "//" (a name "/N" is at N there) and its symbol
;;;; table in "/" or "/SYM64/"; BSD's form gives a long name as "#1/N", its N bytes first in the member's bytes,
;;;; and its symbol table in "__.SYMDEF". The symbol tables are left out: the link reads each member's
;;;; definitions from its C. ar.c's cc_ar_is has no caller, and is not here.

(in-package :xcc)

(defconstant +members-cap+ (cap "members" 16384) "the members of every archive of the link")
(defconstant +member-name-max+ 512 "ar.c's name[512]: a member's name, its 0 counted")

(defstore mb *mb*
  ;; each member (cc.h's struct cc_member): "ARCHIVE(MEMBER)" (a string), its bare member name MNAME,
  ;; its bytes in the text pool with a 0 after them, their size, alive flag (for --ar d), and offset in "//"
  (n) (name +members-cap+) (mname +members-cap+) (start +members-cap+) (size +members-cap+)
  (long-off +members-cap+) (alive +members-cap+ (unsigned-byte 8)))
(defaccess mb *mb*)

(defstore arw *arw*
  ;; buffered writer for xcc --ar: host file handle, file offset, buffered bytes in +io+, ok flag
  (h nil (signed-byte 32)) (pos nil (unsigned-byte 64)) (buf) (ok))
(defaccess arw *arw*)

(defun c-space-at (c)
  "isspace (C) of C's locale"
  (declare (type (unsigned-byte 32) c))
  (or (= c 32) (and (>= c 9) (<= c 13))))

(defun text-udec (at max)
  "strtoul (AT, NULL, 10) of the text pool, at most MAX bytes from AT"
  (declare (type (unsigned-byte 32) at max))
  (let ((k 0) (v 0))
    (declare (type (unsigned-byte 32) k) (type (unsigned-byte 64) v))
    (loop while (and (< k max) (c-space-at (tx text (+ at k)))) do (setq k (+ k 1)))
    (when (and (< k max) (= (tx text (+ at k)) 43)) (setq k (+ k 1)))
    (loop while (and (< k max) (>= (tx text (+ at k)) 48) (<= (tx text (+ at k)) 57))
          do (setq v (min #xFFFFFFFFFFFFFFFF (+ (* v 10) (- (tx text (+ at k)) 48))) k (+ k 1)))
    v))

(defun member-add (path nm nl data size)
  "a member: its name \"PATH(NAME)\" of NL bytes at NM of the text pool, its bare name, and a copy of its
   SIZE bytes at DATA, a 0 after them"
  (declare (type (unsigned-byte 32) path nm nl data size))
  (let ((mb-b (st-begin)) (mn 0))
    (declare (type (unsigned-byte 32) mb-b mn))
    (dotimes (k nl) (st-byte (tx text (+ nm k))))
    (setq mn (st-end mb-b))
    (let ((b (st-begin)) (at (tx ntext)))
      (declare (type (unsigned-byte 32) b at))
      (dotimes (k (st-length path)) (st-byte (st-at path k)))
      (st-byte 40)
      (dotimes (k nl) (st-byte (tx text (+ nm k))))
      (st-byte 41)
      (cond ((>= (mb n) +members-cap+) (xcc-full +full-strs+))
            ((> (+ at size 1) +text-cap+) (xcc-full +full-text+))
            (t (dotimes (k size) (setf (tx text (+ at k)) (tx text (+ data k))))
               (setf (tx text (+ at size)) 0 (tx ntext) (+ at size 1)
                     (mb name (mb n)) (st-end b) (mb mname (mb n)) mn
                     (mb start (mb n)) at (mb size (mb n)) size
                     (mb alive (mb n)) 1 (mb n) (+ (mb n) 1)))))))

(defmacro text-starts (at text)
  `(and ,@(loop for c across text for k from 0 collect `(= (tx text (+ ,at ,k)) ,(char-code c)))))

(defun ar-read (path)
  "the members of the archive at string PATH, after those there are (ar.c's cc_ar_read) -> 1, or 0 with the
   reason in the message (no newline)"
  (declare (type (unsigned-byte 32) path))
  (let ((s (tx nscr)) (p 0) (n 0) (at 8) (names 0) (nnames 0) (have-names 0))
    (declare (type (unsigned-byte 32) s p n at names nnames) (type (unsigned-byte 8) have-names))
    (scr-st path)
    (setq p (text-read s (- (tx nscr) s) 1) n (tx nread))
    (setf (tx nscr) s)
    (block read
      (when (/= (tx full) 0) (return-from read 0))
      (when (= p #xFFFFFFFF) (msg-lit "xcc: cannot read ") (msg-st path) (return-from read 0))
      (unless (and (>= n 8) (text-starts p "!<arch>
"))
        (msg-lit "xcc: ") (msg-st path) (msg-lit " is not an archive: no \"!<arch>\" at its start")
        (return-from read 0))
      (loop while (<= (+ at 60) n)
            do (let* ((h (+ p at)) (data (+ h 60)) (size 0) (len 16))
                 (declare (type (unsigned-byte 32) h data len) (type (unsigned-byte 64) size))
                 (unless (and (= (tx text (+ h 58)) 96) (= (tx text (+ h 59)) 10))
                   (msg-lit "xcc: ") (msg-st path) (msg-lit ": the head of a member at byte ") (msg-udec at)
                   (msg-lit " is not an archive's")
                   (return-from read 0))
                 (setq size (text-udec (+ h 48) 10))
                 (when (> (+ at 60 size) n)
                   (msg-lit "xcc: ") (msg-st path) (msg-lit ": a member at byte ") (msg-udec at)
                   (msg-lit " goes past the end")
                   (return-from read 0))
                 (setq at (+ at 60 size (logand size 1)))
                 (loop while (and (> len 0) (= (tx text (+ h len -1)) 32)) do (setq len (- len 1)))
                 (cond
                   ;; the symbol tables
                   ((or (and (= len 1) (= (tx text h) 47)) (and (= len 7) (text-starts h "/SYM64/"))
                        (and (>= len 9) (text-starts h "__.SYMDEF"))))
                   ;; GNU's long names
                   ((and (= len 2) (text-starts h "//")) (setq names data nnames size have-names 1))
                   ((and (> len 1) (= (tx text h) 47) (>= (tx text (+ h 1)) 48) (<= (tx text (+ h 1)) 57))
                    (let ((off (text-udec (+ h 1) 15)) (k 0))
                      (declare (type (unsigned-byte 64) off) (type (unsigned-byte 32) k))
                      (when (or (= have-names 0) (>= off nnames))
                        (msg-lit "xcc: ") (msg-st path) (msg-lit ": a member's long name is past the table of names")
                        (return-from read 0))
                      (loop while (and (< (+ off k) nnames) (/= (tx text (+ names off k)) 47)
                                       (/= (tx text (+ names off k)) 10) (< (+ k 1) +member-name-max+))
                            do (setq k (+ k 1)))
                      (member-add path (+ names off) k data size)))
                   ;; BSD's long names
                   ((and (> len 3) (text-starts h "#1/"))
                    (let ((nl (text-udec (+ h 3) 13)))
                      (declare (type (unsigned-byte 64) nl))
                      (when (or (> nl size) (> (+ nl 1) +member-name-max+))
                        (msg-lit "xcc: ") (msg-st path) (msg-lit ": a member's long name is past its bytes")
                        (return-from read 0))
                      (member-add path data nl (+ data nl) (- size nl))))
                   (t (when (and (> len 0) (= (tx text (+ h len -1)) 47)) (setq len (- len 1)))
                      (member-add path h len data size)))))
      1)))

;;; ---- xcc --ar: static archive writer, lister and extractor (A1) -----------------------------------------

(defun ar-base (h)
  "the basename of string H after its last '/' or '\\' -> a string"
  (declare (type (unsigned-byte 32) h))
  (let ((sl #xFFFFFFFF))
    (declare (type (unsigned-byte 32) sl))
    (dotimes (k (st-length h))
      (when (or (= (st-at h k) 47) (= (st-at h k) 92)) (setq sl k)))
    (if (= sl #xFFFFFFFF) h (st-sub h (+ sl 1) (st-length h)))))

(defun ar-exists-p (h)
  "does the host file named by string H exist and open -> 1 or 0"
  (declare (type (unsigned-byte 32) h))
  (let ((s (tx nscr)) (ok 0))
    (declare (type (unsigned-byte 32) s) (type (unsigned-byte 8) ok))
    (scr-st h)
    (when (= (scr-to-stage s (- (tx nscr) s)) 1)
      (let ((fd (lib::host-file-open +stage+ (- (tx nscr) s))))
        (declare (type (signed-byte 32) fd))
        (when (>= fd 0)
          (lib::host-file-close fd)
          (setq ok 1))))
    (setf (tx nscr) s)
    ok))

(defun arw-open (path)
  "open host file PATH for buffered archive writing -> 1 or 0"
  (declare (type (unsigned-byte 32) path))
  (let ((s (tx nscr)) (ok 0))
    (declare (type (unsigned-byte 32) s) (type (unsigned-byte 8) ok))
    (scr-st path)
    (when (= (scr-to-stage s (- (tx nscr) s)) 1)
      (let ((fd (lib::host-file-create +stage+ (- (tx nscr) s))))
        (declare (type (signed-byte 32) fd))
        (when (>= fd 0)
          (setf (arw h) fd (arw pos) 0 (arw buf) 0 (arw ok) 1)
          (setq ok 1))))
    (setf (tx nscr) s)
    ok))

(defun arw-flush ()
  "flush buffered bytes in +io+ to the open archive file"
  (let ((n (arw buf)))
    (declare (type (unsigned-byte 32) n))
    (when (and (= (arw ok) 1) (> n 0))
      (if (= (lib::host-file-write (arw h) (arw pos) +io+ n) n)
          (setf (arw pos) (+ (arw pos) n) (arw buf) 0)
          (setf (arw ok) 0 (arw buf) 0)))))

(defun arw-byte (c)
  "emit one byte C to the buffered archive writer"
  (declare (type (unsigned-byte 32) c))
  (when (= (arw ok) 1)
    (when (>= (arw buf) +io-max+) (arw-flush))
    (when (= (arw ok) 1)
      (mem-write 8 (+ +io+ (arw buf)) (logand c 255))
      (setf (arw buf) (+ (arw buf) 1)))))

(defmacro arw-lit (text)
  `(progn ,@(loop for c across text collect `(arw-byte ,(char-code c)))))

(defun arw-spaces (n)
  (declare (type (unsigned-byte 32) n))
  (dotimes (k n) (arw-byte 32)))

(defun arw-udec-pad (u width)
  "emit unsigned U in decimal, left-aligned and space-padded to WIDTH bytes"
  (declare (type (unsigned-byte 64) u) (type (unsigned-byte 32) width))
  (let ((mark (tx nscr)) (len 0))
    (declare (type (unsigned-byte 32) mark len))
    (scr-udec u)
    (setq len (- (tx nscr) mark))
    (dotimes (k (min len width)) (arw-byte (tx scr (+ mark k))))
    (when (< len width) (arw-spaces (- width len)))
    (setf (tx nscr) mark)))

(defun arw-close ()
  "flush and close the open archive file -> 1 on success, 0 on write error"
  (arw-flush)
  (lib::host-file-close (arw h))
  (arw ok))

(defun ar-add-file (path replace-p)
  "read host file PATH and append it (or replace matching basename when REPLACE-P is 1) -> 1, or 0 with msg"
  (declare (type (unsigned-byte 32) path replace-p))
  (let ((s (tx nscr)) (data 0) (sz 0))
    (declare (type (unsigned-byte 32) s data sz))
    (scr-st path)
    (setq data (text-read s (- (tx nscr) s) 1) sz (tx nread))
    (setf (tx nscr) s)
    (when (/= (tx full) 0) (return-from ar-add-file 0))
    (when (= data #xFFFFFFFF)
      (msg-lit "xcc: --ar: cannot read ") (msg-st path)
      (return-from ar-add-file 0))
    (let ((bn (ar-base path)) (hit #xFFFFFFFF))
      (declare (type (unsigned-byte 32) bn hit))
      (when (= replace-p 1)
        (dotimes (k (mb n))
          (when (and (= hit #xFFFFFFFF) (= (mb alive k) 1) (st-eq (mb mname k) bn))
            (setq hit k))))
      (cond ((/= hit #xFFFFFFFF)
             (setf (mb start hit) data (mb size hit) sz)
             1)
            ((>= (mb n) +members-cap+) (xcc-full +full-strs+) 0)
            (t (setf (mb name (mb n)) bn (mb mname (mb n)) bn
                     (mb start (mb n)) data (mb size (mb n)) sz
                     (mb alive (mb n)) 1 (mb n) (+ (mb n) 1))
               1)))))

(defun ar-delete-name (name)
  "mark the first alive member whose basename matches NAME as deleted"
  (declare (type (unsigned-byte 32) name))
  (let ((bn (ar-base name)) (done 0))
    (declare (type (unsigned-byte 32) bn) (type (unsigned-byte 8) done))
    (dotimes (k (mb n))
      (when (and (= done 0) (= (mb alive k) 1) (st-eq (mb mname k) bn))
        (setf (mb alive k) 0)
        (setq done 1)))))

(defun ar-write (path)
  "write all alive members of *mb* to PATH in deterministic GNU ar(5) format -> 1, or 0 with msg"
  (declare (type (unsigned-byte 32) path))
  (when (= (arw-open path) 0)
    (msg-lit "xcc: --ar: cannot write ") (msg-st path)
    (return-from ar-write 0))
  ;; compute GNU "//" long-name table size and offsets for members with len > 15
  (let ((long-sz 0))
    (declare (type (unsigned-byte 32) long-sz))
    (dotimes (k (mb n))
      (when (= (mb alive k) 1)
        (let ((nl (st-length (mb mname k))))
          (declare (type (unsigned-byte 32) nl))
          (if (> nl 15)
              (progn (setf (mb long-off k) long-sz)
                     (setq long-sz (+ long-sz nl 2)))
              (setf (mb long-off k) #xFFFFFFFF)))))
    ;; archive magic: "!<arch>\n"
    (arw-lit "!<arch>
")
    ;; optional GNU "//" long-name table member
    (when (> long-sz 0)
      (arw-lit "//              ")
      (arw-spaces 32)
      (arw-udec-pad long-sz 10)
      (arw-byte 96) (arw-byte 10)
      (dotimes (k (mb n))
        (when (and (= (mb alive k) 1) (/= (mb long-off k) #xFFFFFFFF))
          (let ((nm (mb mname k)))
            (declare (type (unsigned-byte 32) nm))
            (dotimes (j (st-length nm)) (arw-byte (st-at nm j)))
            (arw-byte 47) (arw-byte 10))))
      (when (= (logand long-sz 1) 1) (arw-byte 10)))
    ;; regular members: deterministic metadata (mtime=0, uid=0, gid=0, mode=100644)
    (dotimes (k (mb n))
      (when (= (mb alive k) 1)
        (let ((nm (mb mname k)) (sz (mb size k)) (st-off (mb start k)))
          (declare (type (unsigned-byte 32) nm sz st-off))
          (if (= (mb long-off k) #xFFFFFFFF)
              (let ((nl (st-length nm)))
                (declare (type (unsigned-byte 32) nl))
                (dotimes (j nl) (arw-byte (st-at nm j)))
                (arw-byte 47)
                (arw-spaces (- 15 nl)))
              (progn
                (arw-byte 47)
                (arw-udec-pad (mb long-off k) 15)))
          (arw-lit "0           0     0     100644  ")
          (arw-udec-pad sz 10)
          (arw-byte 96) (arw-byte 10)
          (dotimes (j sz) (arw-byte (tx text (+ st-off j))))
          (when (= (logand sz 1) 1) (arw-byte 10))))))
  (if (= (arw-close) 1)
      1
      (progn (msg-lit "xcc: --ar: error writing ") (msg-st path) 0)))

(defun ar-list ()
  "write each alive member's bare name, one a line, to stdout"
  (setf (tx nout) 0)
  (dotimes (k (mb n))
    (when (= (mb alive k) 1)
      (out-st (mb mname k))
      (out-byte 10)))
  (write-out-stdout))

(defun ar-extract-member (k)
  "extract member K into the current directory under its safe basename -> 1, or 0 with msg"
  (declare (type (unsigned-byte 32) k))
  (let ((bn (ar-base (mb mname k))))
    (declare (type (unsigned-byte 32) bn))
    (when (or (= (st-length bn) 0) (st-is bn ".") (st-is bn ".."))
      (msg-lit "xcc: --ar: unsafe member name ") (msg-st (mb mname k))
      (return-from ar-extract-member 0))
    (when (= (arw-open bn) 0)
      (msg-lit "xcc: --ar: cannot create ") (msg-st bn)
      (return-from ar-extract-member 0))
    (let ((st-off (mb start k)) (sz (mb size k)))
      (declare (type (unsigned-byte 32) st-off sz))
      (dotimes (j sz) (arw-byte (tx text (+ st-off j)))))
    (if (= (arw-close) 1)
        1
        (progn (msg-lit "xcc: --ar: error writing ") (msg-st bn) 0))))
