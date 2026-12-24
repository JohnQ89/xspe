;;;; stream.lisp - a whole Ogg Vorbis stream: the pages' packets through the decoder ([VORBIS1] Appendix A,
;;;; [RFC3533]).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :lib.vorbis)

(defstruct (vorbis-ogg (:conc-name vog-))
  (ogg (make-ogg) :type ogg)
  (dec (make-vorbis-dec) :type vorbis-dec)
  (packet 0 :type (unsigned-byte 64))       ; the caller's wide buffer for a packet, and its size
  (capacity 0 :type (unsigned-byte 32))
  (links 0 :type (unsigned-byte 32))        ; logical streams started (chaining)
  (bad-packets 0 :type (unsigned-byte 32))  ; audio packets refused and passed over
  (cut 0 :type (unsigned-byte 1)))          ; the data ends inside a page

(defun vb-vorbis-start-p (ea len)
  "1 when the LEN bytes at wide address EA begin an identification header"
  (declare (type u64 ea) (type u32 len))
  (if (and (>= len 7)
           (= (wmem-read 8 ea) 1)
           (= (wmem-read 8 (+ ea 1)) 118) (= (wmem-read 8 (+ ea 2)) 111) (= (wmem-read 8 (+ ea 3)) 114)
           (= (wmem-read 8 (+ ea 4)) 98) (= (wmem-read 8 (+ ea 5)) 105) (= (wmem-read 8 (+ ea 6)) 115))
      1 0))

(defun vb-ogg-headers (vs n)
  "read the headers of the next Vorbis stream, the first from the packet of N bytes just read (N -1: none) -> 0,
+VORBIS-END+ when there is no Vorbis stream left, or a code"
  (declare (type vorbis-ogg vs) (type s32 n))
  (let ((og (vog-ogg vs))
        (vd (vog-dec vs))
        (buf (vog-packet vs))
        (len n))
    (declare (type s32 len) (type u64 buf))
    (vorbis-init vd)
    (loop
      (when (< len 0)
        (setq len (ogg-packet og buf (vog-capacity vs)))
        (cond ((= len +ogg-end+)
               (return-from vb-ogg-headers (if (= (vd-headers vd) 0) +vorbis-end+ +vorbis-e-header+)))
              ((< len 0) (return-from vb-ogg-headers +vorbis-e-ogg+))))
      (if (and (= (vd-headers vd) 0) (= (vb-vorbis-start-p buf len) 0))
          (ogg-reject og)                   ; another codec's stream
          (let ((r (vorbis-header vd buf len)))
            (declare (type s32 r))
            (unless (= r 0) (return-from vb-ogg-headers r))
            (when (= (vd-headers vd) 3)
              (incf (vog-links vs))
              (return-from vb-ogg-headers 0))))
      (setq len -1))))

(defun vorbis-ogg-open (vs ea len packet capacity)
  "the Ogg Vorbis stream of LEN bytes at guest address EA, PACKET the wide buffer of CAPACITY bytes for its
packets; read its headers -> 0, or a code"
  (declare (type vorbis-ogg vs) (type u32 ea len capacity) (type u64 packet))
  (ogg-open (vog-ogg vs) ea len)
  (setf (vog-packet vs) packet (vog-capacity vs) capacity (vog-links vs) 0 (vog-bad-packets vs) 0 (vog-cut vs) 0)
  (let ((r (vb-ogg-headers vs -1)))
    (declare (type s32 r))
    (if (= r +vorbis-end+) +vorbis-e-header+ r)))

(defun vorbis-ogg-decode (vs out max format)
  "the samples of the next packet that gives any, as VORBIS-DECODE writes them -> the samples a channel,
+VORBIS-END+, or a code. After +VORBIS-E-GAP+ or +VORBIS-E-OGG+ the next call goes on past the fault (a
stream cut inside a page gives +VORBIS-E-OGG+ once, then +VORBIS-END+). The
channels and the rate can change between two calls (chaining, VOG-LINKS)"
  (declare (type vorbis-ogg vs) (type u64 out) (type u32 max format))
  (let ((og (vog-ogg vs))
        (vd (vog-dec vs))
        (buf (vog-packet vs)))
    (declare (type u64 buf))
    (when (= (vog-cut vs) 1) (return-from vorbis-ogg-decode +vorbis-end+))
    (loop
      (let ((len (ogg-packet og buf (vog-capacity vs))))
        (declare (type s32 len))
        (cond ((= len +ogg-end+) (return-from vorbis-ogg-decode +vorbis-end+))
              ((= len +ogg-e-gap+)
               (vorbis-restart vd)
               (return-from vorbis-ogg-decode +vorbis-e-gap+))
              ((= len +ogg-e-truncated+)
               (setf (vog-cut vs) 1)
               (return-from vorbis-ogg-decode +vorbis-e-ogg+))
              ((< len 0) (return-from vorbis-ogg-decode +vorbis-e-ogg+))
              ((= (og-pkt-bos og) 1)
               (let ((r (vb-ogg-headers vs len)))
                 (declare (type s32 r))
                 (unless (= r 0) (return-from vorbis-ogg-decode r))))
              (t
               (let ((r (vorbis-decode vd buf len (og-pkt-granule og) (og-pkt-eos og) out max format)))
                 (declare (type s32 r))
                 (cond ((or (= r +vorbis-e-not-audio+) (= r +vorbis-e-packet+)) (incf (vog-bad-packets vs)))
                       ((/= r 0) (return-from vorbis-ogg-decode r))))))))))
