;;;; ogg.lisp - the Ogg page and packet demultiplexer of RFC 3533, for Vorbis and for Opus in Ogg.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A physical stream is a run of pages [RFC3533] section 6: "OggS", a
;;;; version, the flags (continued, first, last), the granule position, the
;;;; serial number of the logical stream, the page's sequence number, a
;;;; CRC-32 (polynomial 04C11DB7, not reflected, from 0, over the page with
;;;; the CRC field as 0), the segment table and the segments. A packet is
;;;; the segments up to one shorter than 255 bytes, and may span pages.
;;;;
;;;; The pages are read in guest memory. A packet is assembled into the wide
;;;; space, where the decoders read it. One logical stream is followed at a
;;;; time: the first one whose first page comes, then, after its last page,
;;;; the next one that starts (chaining, section 4). The pages of other
;;;; streams (multiplexing) are passed over and counted; a caller whose codec
;;;; is not the one of the stream it got refuses it (OGG-REJECT).

(in-package :lib)

(defconstant +ogg-end+ -1)            ; no more pages
(defconstant +ogg-e-truncated+ -2)    ; a page runs past the data; it is not consumed
(defconstant +ogg-e-corrupt+ -3)      ; not a page, or its CRC or version is wrong: skipped
(defconstant +ogg-e-gap+ -4)          ; a page is missing: the packet in progress is dropped
(defconstant +ogg-e-too-big+ -5)      ; a packet longer than the caller's buffer: dropped

(defconstant +ogg-rejects+ 16)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun ogg-crc-table ()
    (let ((v (make-array 256 :element-type '(unsigned-byte 32) :initial-element 0)))
      (dotimes (i 256 v)
        (let ((r (ash i 24)))
          (dotimes (k 8)
            (setq r (logand (if (logbitp 31 r) (logxor (ash r 1) #x04C11DB7) (ash r 1)) #xFFFFFFFF)))
          (setf (aref v i) r))))))

(declaim (type (simple-array (unsigned-byte 32) (256)) *ogg-crc*))
(defvar *ogg-crc* #.(ogg-crc-table))

(defstruct (ogg (:conc-name og-))
  (at 0 :type (unsigned-byte 32))          ; the next page
  (end 0 :type (unsigned-byte 32))         ; past the data
  (following 0 :type (unsigned-byte 1))    ; a logical stream is being read
  (data-seen 0 :type (unsigned-byte 1))    ; a page that starts no stream has come: a start now is a new link
  (serial 0 :type (unsigned-byte 32))
  (in-page 0 :type (unsigned-byte 1))      ; a page of it is being read
  (data 0 :type (unsigned-byte 32))        ; the next segment's bytes
  (nsegs 0 :type (unsigned-byte 16))
  (seg 0 :type (unsigned-byte 16))
  (flags 0 :type (unsigned-byte 8))
  (granule 0 :type (signed-byte 64))
  (seq 0 :type (unsigned-byte 32))         ; the page's sequence number
  (len 0 :type (unsigned-byte 32))         ; bytes of the packet in progress
  (partial 0 :type (unsigned-byte 1))      ; a packet is in progress
  (drop 0 :type (unsigned-byte 1))         ; pass over segments to the end of a broken packet
  (first-packet 0 :type (unsigned-byte 1)) ; no packet has ended on this first page yet
  ;; the packet OGG-PACKET gave
  (pkt-granule -1 :type (signed-byte 64))  ; its page's, when it is the last that ends there; -1 else
  (pkt-bos 0 :type (unsigned-byte 1))      ; the first packet of a logical stream
  (pkt-eos 0 :type (unsigned-byte 1))      ; the last packet of one
  ;; counts
  (skipped 0 :type (unsigned-byte 32))     ; pages of other streams
  (rejected 0 :type (unsigned-byte 32))    ; serials OGG-REJECT dropped
  (rejects (make-array #.+ogg-rejects+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+ogg-rejects+)))
  (table (make-array 255 :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (255))))

(defun ogg-open (og ea len)
  "read the LEN bytes of pages at guest address EA from their start"
  (declare (type ogg og) (type u32 ea len))
  (setf (og-at og) ea (og-end og) (wrap 32 (+ ea len)) (og-following og) 0 (og-in-page og) 0
        (og-data-seen og) 0 (og-len og) 0 (og-partial og) 0 (og-drop og) 0 (og-first-packet og) 0
        (og-pkt-granule og) -1 (og-pkt-bos og) 0 (og-pkt-eos og) 0
        (og-skipped og) 0 (og-rejected og) 0)
  nil)

(defun ogg-reject (og)
  "not this logical stream: its pages are passed over, and the next one that starts is followed"
  (declare (type ogg og))
  (when (= (og-following og) 1)
    (when (< (og-rejected og) #.+ogg-rejects+)
      (setf (aref (og-rejects og) (og-rejected og)) (og-serial og))
      (incf (og-rejected og)))
    (setf (og-following og) 0 (og-in-page og) 0 (og-partial og) 0 (og-drop og) 0 (og-len og) 0))
  nil)

(defun ogg-rejected-p (og serial)
  (declare (type ogg og) (type u32 serial))
  (dotimes (i (og-rejected og))
    (when (= (aref (og-rejects og) i) serial) (return-from ogg-rejected-p 1)))
  0)

(defun ogg-crc-bytes (ea n crc)
  (declare (type u32 ea n crc))
  (dotimes (i n)
    (setq crc (logxor (wrap 32 (ash crc 8))
                      (aref *ogg-crc* (logxor (ash crc -24) (mem-read 8 (+ ea i)))))))
  crc)

(defun ogg-page-crc (ea size)
  "the CRC of the page of SIZE bytes at EA, its CRC field read as 0"
  (declare (type u32 ea size))
  (let ((crc (ogg-crc-bytes ea 22 0)))
    (declare (type u32 crc))
    (dotimes (i 4) (setq crc (logxor (wrap 32 (ash crc 8)) (aref *ogg-crc* (ash crc -24)))))
    (ogg-crc-bytes (+ ea 26) (- size 26) crc)))

(defun ogg-capture-p (ea)
  (declare (type u32 ea))
  (= (mem-read 32 ea :le) #x5367674F))     ; "OggS"

(defun ogg-resync (og)
  "move past a bad page to the next capture pattern, or the end"
  (declare (type ogg og))
  (let ((at (wrap 32 (+ (og-at og) 1))) (end (og-end og)))
    (declare (type u32 at end))
    (loop while (and (<= (+ at 4) end) (not (ogg-capture-p at))) do (incf at))
    (setf (og-at og) (if (<= (+ at 4) end) at end)))
  nil)

(defun ogg-page (og)
  "read the next page of the stream followed -> 0, or an OGG- code. A page of another stream is passed over"
  (declare (type ogg og))
  (loop
    (let ((at (og-at og)) (end (og-end og)))
      (declare (type u32 at end))
      (when (>= at end) (return-from ogg-page +ogg-end+))
      (when (> (+ at 27) end) (return-from ogg-page +ogg-e-truncated+))
      (unless (and (ogg-capture-p at) (= (mem-read 8 (+ at 4)) 0))
        (ogg-resync og)
        (return-from ogg-page +ogg-e-corrupt+))
      (let* ((flags (mem-read 8 (+ at 5)))
             (nsegs (mem-read 8 (+ at 26)))
             (body 0))
        (declare (type u32 flags nsegs body))
        (when (> (+ at 27 nsegs) end) (return-from ogg-page +ogg-e-truncated+))
        (dotimes (i nsegs) (incf body (mem-read 8 (+ at 27 i))))
        (let ((size (+ 27 nsegs body)))
          (declare (type u32 size))
          (when (> (+ at size) end) (return-from ogg-page +ogg-e-truncated+))
          (unless (= (ogg-page-crc at size) (mem-read 32 (+ at 22) :le))
            (ogg-resync og)
            (return-from ogg-page +ogg-e-corrupt+))
          (setf (og-at og) (+ at size))
          (let ((serial (mem-read 32 (+ at 14) :le))
                (seq (mem-read 32 (+ at 18) :le))
                (take 0) (gap 0))
            (declare (type u32 serial seq take gap))
            ;; multiplexed streams all start before any data (section 4): a later start ends the stream
            ;; followed, one that lost its last page
            (if (logbitp 1 flags)
                (when (and (= (og-data-seen og) 1) (= (og-following og) 1))
                  (setf (og-following og) 0))
                (setf (og-data-seen og) 1))
            (cond ((= (og-following og) 0)
                   (when (and (logbitp 1 flags) (= (ogg-rejected-p og serial) 0))
                     (setf (og-following og) 1 (og-data-seen og) 0 (og-serial og) serial (og-seq og) seq
                           (og-partial og) 0 (og-drop og) 0 (og-len og) 0)
                     (setq take 1)))
                  ((= serial (og-serial og))
                   (unless (= seq (wrap 32 (+ (og-seq og) 1))) (setq gap 1))
                   (setf (og-seq og) seq)
                   (setq take 1)))
            (if (= take 0)
                (incf (og-skipped og))
                (progn
                  (setf (og-flags og) flags
                        (og-granule og) (let ((g (mem-read 64 (+ at 6) :le)))
                                          (if (logbitp 63 g) (- g (ash 1 64)) g))
                        (og-nsegs og) nsegs (og-seg og) 0
                        (og-data og) (+ at 27 nsegs)
                        (og-first-packet og) (if (logbitp 1 flags) 1 0)
                        (og-in-page og) 1)
                  (dotimes (i nsegs) (setf (aref (og-table og) i) (mem-read 8 (+ at 27 i))))
                  ;; a packet goes on only with a continued page, and a continued page only with a packet
                  (cond ((and (= (og-partial og) 1) (or (= gap 1) (not (logbitp 0 flags))))
                         (setq gap 1)
                         (setf (og-partial og) 0 (og-len og) 0 (og-drop og) (if (logbitp 0 flags) 1 0)))
                        ((and (= (og-partial og) 0) (logbitp 0 flags) (= (og-drop og) 0))
                         (setq gap 1)
                         (setf (og-drop og) 1))
                        ((not (logbitp 0 flags))
                         (setf (og-drop og) 0)))
                  (return-from ogg-page (if (= gap 1) +ogg-e-gap+ 0))))))))))

(defun ogg-last-end-p (og)
  "1 when no later packet ends on this page"
  (declare (type ogg og))
  (let ((i (og-seg og)))
    (declare (type u32 i))
    (loop while (< i (og-nsegs og)) do
      (when (< (aref (og-table og) i) 255) (return-from ogg-last-end-p 0))
      (incf i)))
  1)

(defun ogg-packet (og dst cap)
  "the next packet of the stream followed, into the CAP bytes at wide address DST -> its length, or an OGG- code
(OGG-PKT-GRANULE, -BOS and -EOS tell of it). After an error code but OGG-E-TRUNCATED, which leaves the page unread, the next call goes on"
  (declare (type ogg og) (type u64 dst) (type u32 cap))
  (loop
    (when (or (= (og-in-page og) 0) (>= (og-seg og) (og-nsegs og)))
      (when (and (= (og-in-page og) 1) (logbitp 2 (og-flags og)))
        (setf (og-following og) 0 (og-partial og) 0 (og-len og) 0 (og-drop og) 0))
      (setf (og-in-page og) 0)
      (let ((r (ogg-page og)))
        (declare (type s32 r))
        (unless (= r 0) (return-from ogg-packet r))))
    (when (< (og-seg og) (og-nsegs og))
      (let ((n (aref (og-table og) (og-seg og))) (ea (og-data og)) (len (og-len og)))
        (declare (type u32 n ea len))
        (incf (og-seg og))
        (setf (og-data og) (+ ea n))
        (cond ((= (og-drop og) 1)
               (when (< n 255) (setf (og-drop og) 0)))
              ((> (+ len n) cap)
               (setf (og-partial og) 0 (og-len og) 0 (og-drop og) (if (= n 255) 1 0))
               (return-from ogg-packet +ogg-e-too-big+))
              (t
               (dotimes (i n) (wmem-write 8 (+ dst len i) (mem-read 8 (+ ea i))))
               (incf len n)
               (if (= n 255)
                   (setf (og-len og) len (og-partial og) 1)
                   (let ((last (ogg-last-end-p og)))
                     (declare (type u32 last))
                     (setf (og-len og) 0 (og-partial og) 0
                           (og-pkt-granule og) (if (= last 1) (og-granule og) -1)
                           (og-pkt-bos og) (og-first-packet og)
                           (og-pkt-eos og) (if (and (= last 1) (logbitp 2 (og-flags og))) 1 0)
                           (og-first-packet og) 0)
                     (return-from ogg-packet len)))))))))
