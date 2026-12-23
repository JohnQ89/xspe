;;;; audnone.lisp - XSPE_AUDIO_HOST=none still writes --audio-out's file and stays quiet without it (#3763).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Lowered with the :audio-none build model (tests/lib/audnone.lisp) against the unix resolute:
;;;;   - With `--audio-out PATH PATH`, AOUT-START opens the file (returns 1), AOUT-FRAME writes
;;;;     512 stereo s16le frames (2048 bytes) of a known ramp, and reading PATH back matches the
;;;;     exact byte count and FNV-1a hash.
;;;;   - Without `--audio-out`, AOUT-START returns 0 and commits 0 frames.
(in-package :lib)

(defun an-fnv-u16 (h x)
  (declare (type u32 h) (type s32 x))
  (let* ((h1 (wrap 32 (* (logxor h (logand x #xFF)) 16777619)))
         (h2 (wrap 32 (* (logxor h1 (logand (ash x -8) #xFF)) 16777619))))
    (declare (type u32 h1 h2))
    h2))

(define-entry main "main" ()
  (let ((open (aout-start 48000))
        (want 2166136261))
    (declare (type u8 open) (type u32 want))
    (dotimes (i 512)
      (let ((l (aud-sat16 (- (* 37 i) 32768)))
            (r (aud-sat16 (- 32767 (* 37 i)))))
        (declare (type s32 l r))
        (aout-frame l r)
        (setq want (an-fnv-u16 (an-fnv-u16 want l) r))))
    (host-write-string "open ") (host-write-udec open)
    (host-write-string " committed ") (host-write-udec *aout-committed*)
    (host-newline)
    (when (= open 1)
      (let* ((p (stage-alloc 1024))
             (plen (host-arg 1 p 1000))
             (h (if (> plen 0) (host-file-open p plen) -1)))
        (declare (type u32 p) (type s32 plen h))
        (if (< h 0)
            (progn (host-write-string "file open failed") (host-newline))
            (let* ((sz (host-file-size (wrap 32 h)))
                   (buf (stage-alloc 4096))
                   (got (if (and (> sz 0) (<= sz 4096))
                            (host-file-read (wrap 32 h) 0 buf (wrap 32 sz))
                            -1))
                   (hash 2166136261))
              (declare (type s64 sz got) (type u32 buf hash))
              (host-file-close (wrap 32 h))
              (when (= got 2048)
                (dotimes (k 2048)
                  (setq hash (wrap 32 (* (logxor hash (mem-read 8 (+ buf k))) 16777619)))))
              (host-write-string "bytes ") (host-write-dec got)
              (host-write-string " match ") (host-write-udec (if (= hash want) 1 0))
              (host-newline)))))))
