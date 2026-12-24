;;;; decode.lisp - an audio packet: floors, residues, coupling, the MDCT, the overlap and the position
;;;; ([VORBIS1] 4.3, Appendix A.2).
;;;; SPDX-License-Identifier: GPL-3.0-or-later AND BSD-3-Clause
;;;;
;;;; The trimming by granule positions is that of vorbis_synthesis_blockin in
;;;; lib/block.c of [LIBVORBIS] (Copyright (c) 2002-2020 Xiph.org Foundation,
;;;; BSD).
;;;;
;;;; libvorbis's notice: Redistribution and use in source and binary forms,
;;;; with or without modification, are permitted provided that the following
;;;; conditions are met: - Redistributions of source code must retain the
;;;; above copyright notice, this list of conditions and the following
;;;; disclaimer. - Redistributions in binary form must reproduce the above
;;;; copyright notice, this list of conditions and the following disclaimer
;;;; in the documentation and/or other materials provided with the
;;;; distribution. - Neither the name of the Xiph.org Foundation nor the
;;;; names of its contributors may be used to endorse or promote products
;;;; derived from this software without specific prior written permission.
;;;; THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
;;;; ``AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
;;;; LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A
;;;; PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE FOUNDATION OR
;;;; CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
;;;; EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO,
;;;; PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR
;;;; PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF
;;;; LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING
;;;; NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
;;;; SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

(in-package :lib.vorbis)

(defun vb-floors (vd map half)
  "4.3.2 to 4.3.5: the floors, the residues and the inverse coupling of a packet's channels, into VD-X"
  (declare (type vorbis-dec vd) (type u32 map half))
  (let ((br (vd-br vd))
        (bk (vd-books vd))
        (fl (vd-floors vd))
        (rs (vd-residues vd))
        (mp (vd-maps vd))
        (x (vd-x vd))
        (channels (vd-channels vd))
        (nonzero 0))
    (declare (type u32 channels nonzero))
    (dotimes (c channels)
      (let* ((f (aref (mp-floor mp) (+ (* map 16) (aref (mp-mux mp) (+ (* map +vb-channels+) c)))))
             (used (if (= (aref (fl-type fl) f) 0)
                       (vb-floor0-decode br fl f c bk)
                       (vb-floor1-decode br fl f c bk))))
        (declare (type u32 f used))
        (setf (aref (fl-used fl) c) used)
        (when (= used 1) (setq nonzero (logior nonzero (ash 1 c))))
        (dotimes (i half) (setf (aref x (+ (* c +vb-half+) i)) 0.0))))
    ;; 4.3.3: a coupled pair with one vector used has both decoded
    (dotimes (j (aref (mp-steps mp) map))
      (let ((mag (aref (mp-magnitude mp) (+ (* map 256) j)))
            (ang (aref (mp-angle mp) (+ (* map 256) j))))
        (declare (type u32 mag ang))
        (when (or (logbitp mag nonzero) (logbitp ang nonzero))
          (setq nonzero (logior nonzero (ash 1 mag) (ash 1 ang))))))
    ;; 4.3.4, in submap order
    (dotimes (s (aref (mp-submaps mp) map))
      (let ((n 0))
        (declare (type u32 n))
        (dotimes (c channels)
          (when (= (aref (mp-mux mp) (+ (* map +vb-channels+) c)) s)
            (setf (aref (rs-bundle rs) n) c
                  (aref (rs-decode rs) n) (if (logbitp c nonzero) 1 0))
            (incf n)))
        (unless (= n 0)
          (vb-residue-decode br rs (aref (mp-residue mp) (+ (* map 16) s)) bk x n half))))
    ;; 4.3.5
    (do ((j (- (aref (mp-steps mp) map) 1) (- j 1))) ((< j 0))
      (declare (type s32 j))
      (let ((mag (* (aref (mp-magnitude mp) (+ (* map 256) j)) +vb-half+))
            (ang (* (aref (mp-angle mp) (+ (* map 256) j)) +vb-half+)))
        (declare (type u32 mag ang))
        (dotimes (i half)
          (let ((m (aref x (+ mag i)))
                (a (aref x (+ ang i))))
            (declare (type single-float m a))
            (if (> m 0.0)
                (if (> a 0.0)
                    (setf (aref x (+ ang i)) (- m a))
                    (setf (aref x (+ ang i)) m (aref x (+ mag i)) (+ m a)))
                (if (> a 0.0)
                    (setf (aref x (+ ang i)) (+ m a))
                    (setf (aref x (+ ang i)) m (aref x (+ mag i)) (- m a))))))))
    ;; 4.3.6
    (dotimes (c channels)
      (let ((f (aref (mp-floor mp) (+ (* map 16) (aref (mp-mux mp) (+ (* map +vb-channels+) c)))))
            (base (* c +vb-half+)))
        (declare (type u32 f base))
        (cond ((= (aref (fl-used fl) c) 0) (dotimes (i half) (setf (aref x (+ base i)) 0.0)))
              ((= (aref (fl-type fl) f) 0) (vb-floor0-curve fl f c x base half))
              (t (vb-floor1-curve fl f c x base half))))))
  nil)

(defun vb-sample (out at v format)
  "write the sample V at wide address OUT as sample AT"
  (declare (type u64 out) (type u32 at format) (type single-float v))
  (if (= format +vorbis-f32+)
      (wmem-write 32 (+ out (* 4 at)) (f32-bits v) :le)
      (let ((s (* v 32768.0))
            (i 0))
        (declare (type single-float s) (type s32 i))
        ;; round to nearest even, saturated; a NaN is 0
        (cond ((>= s 32767.0) (setq i 32767))
              ((<= s -32768.0) (setq i -32768))
              ((= s s)
               (let* ((low (floor s))
                      (rest (- s (float low 1.0))))
                 (declare (type s32 low) (type single-float rest))
                 (setq i (if (or (> rest 0.5) (and (= rest 0.5) (logbitp 0 low))) (+ low 1) low)))))
        (wmem-write 16 (+ out (* 2 at)) (wrap 16 i) :le)))
  nil)

(defun vb-overlap (vd b c first past out format)
  "4.3.8: channel C's finished samples, from the block before and the MDCT output of block size B; those from FIRST
to PAST go to OUT"
  (declare (type vorbis-dec vd) (type u32 b c first past format) (type u64 out))
  (let* ((im (vd-imdct vd))
         (n (aref (im-n im) b))
         (p (vd-previous vd))
         (channels (vd-channels vd))
         ;; the slope between the two is the shorter block's
         (s (ash (min p n) -1))
         (small (if (= (min p n) (vd-block0 vd)) 0 1))
         (w (* small 4096))
         (saved (* c +vb-half+))
         (ps (- (ash p -2) (ash s -1)))
         (cs (- (ash n -2) (ash s -1))))
    (declare (type u32 n p channels s small w saved ps cs))
    (do ((i first (+ i 1))) ((>= i past))
      (declare (type u32 i))
      (let ((v (cond ((< i ps) (aref (vd-saved vd) (+ saved i)))
                     ((< i (+ ps s))
                      (let ((k (- i ps)))
                        (declare (type u32 k))
                        (+ (* (aref (vd-saved vd) (+ saved i)) (aref (im-slope im) (+ w (- s 1 k))))
                           (* (aref (im-out im) (+ cs k)) (aref (im-slope im) (+ w k))))))
                     (t (aref (im-out im) (+ cs (- i ps)))))))
        (declare (type single-float v))
        (vb-sample out (+ (* (- i first) channels) c) v format))))
  nil)

(defun vorbis-decode (vd ea len granule eos out max format)
  "decode the audio packet of LEN bytes at wide address EA. GRANULE is its page's granule position when it is the
last packet that ends there, else -1; EOS 1 when it ends the stream. The samples of each channel go interleaved
to OUT (wide; FORMAT +VORBIS-S16+ or +VORBIS-F32+), room for MAX a channel -> the samples a channel, or a code
(+VORBIS-E-NOT-AUDIO+ and +VORBIS-E-PACKET+ leave the stream as it was)"
  (declare (type vorbis-dec vd) (type u64 ea out) (type u32 len eos max format) (type s64 granule))
  (unless (= (vd-headers vd) 3) (return-from vorbis-decode +vorbis-e-state+))
  (let ((br (vd-br vd)))
    (br-start br ea len)
    (let ((type (br-read br 1)))
      (declare (type u32 type))
      (when (or (= (br-eop br) 1) (= type 1)) (return-from vorbis-decode +vorbis-e-not-audio+)))
    (let ((mode (br-read br (vb-ilog (- (vd-modes vd) 1)))))
      (declare (type u32 mode))
      (when (or (= (br-eop br) 1) (>= mode (vd-modes vd))) (return-from vorbis-decode +vorbis-e-packet+))
      (let* ((b (aref (vd-mode-block vd) mode))
             (n (if (= b 1) (vd-block1 vd) (vd-block0 vd)))
             (half (ash n -1))
             (p (vd-previous vd))
             (count (if (= p 0) 0 (+ (ash p -2) (ash n -2))))
             (first 0)
             (past 0))
        (declare (type u32 b n half p count first past))
        ;; the window's flags (4.3.1): the overlap follows the block sizes of the two packets, which they repeat
        (when (= b 1)
          (br-read br 2)
          (when (= (br-eop br) 1) (return-from vorbis-decode +vorbis-e-packet+)))
        (when (> count max) (return-from vorbis-decode +vorbis-e-buffer+))
        (vb-floors vd (aref (vd-mode-map vd) mode) half)
        ;; the position (Appendix A.2). A changed page holds any 64 bits: a negative position, or one that no stream
        ;; reaches, is taken as none, and the sums below stay within 64 bits
        (unless (<= 0 granule #x3FFFFFFFFFFFFFFF) (setq granule -1))
        (setq past count)
        (let ((advance (+ (ash (if (= p 0) (vd-block0 vd) p) -2) (ash n -2)))
              (returned (vd-returned vd))
              (pos (vd-granulepos vd)))
          (declare (type u32 advance) (type s64 returned pos))
          (setq returned (if (= returned -1) 0 (+ returned advance)))
          (cond ((= pos -1)
                 (unless (= granule -1)
                   (setq pos granule)
                   ;; more samples than the position allows: cut at the end of the stream, else at its start
                   (when (> returned granule)
                     (let ((extra (min (- returned granule) count)))
                       (declare (type s64 extra))
                       (if (= eos 1) (decf past extra) (incf first extra))))))
                (t
                 (incf pos advance)
                 (unless (or (= granule -1) (= granule pos))
                   (when (and (> pos granule) (= eos 1))
                     (decf past (min (- pos granule) count)))
                   (setq pos granule))))
          (setf (vd-returned vd) returned (vd-granulepos vd) pos))
        (dotimes (c (vd-channels vd))
          (vb-imdct (vd-imdct vd) b (vd-x vd) (* c +vb-half+))
          (unless (= p 0)
            (vb-overlap vd b c first past out format))
          (dotimes (i half)
            (setf (aref (vd-saved vd) (+ (* c +vb-half+) i)) (aref (im-out (vd-imdct vd)) (+ half i)))))
        (setf (vd-previous vd) n)
        (if (= p 0) 0 (- past first))))))
