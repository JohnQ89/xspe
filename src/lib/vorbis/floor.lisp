;;;; floor.lisp - the floor curves of types 0 and 1: setup, packet decode and synthesis ([VORBIS1] 6, 7, 10.1).
;;;; SPDX-License-Identifier: GPL-3.0-or-later AND BSD-3-Clause
;;;;
;;;; The order of the float operations of the type 0 curve and the inverse dB
;;;; table are those of lib/lsp.c, lib/floor0.c and lib/floor1.c of
;;;; [LIBVORBIS] (Copyright (c) 2002-2020 Xiph.org Foundation, BSD).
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

(declaim (type (simple-array single-float (256)) *vb-inverse-db*))
(defvar *vb-inverse-db*
  (make-array 256 :element-type 'single-float
   :initial-contents
   '(
       1.0649863e-07 1.1341951e-07 1.2079015e-07 1.2863978e-07 1.3699951e-07 1.4590251e-07 1.5538408e-07 1.6548181e-07
       1.7623575e-07 1.8768855e-07 1.9988561e-07 2.128753e-07 2.2670913e-07 2.4144197e-07 2.5713223e-07 2.7384213e-07
       2.9163793e-07 3.1059021e-07 3.3077411e-07 3.5226968e-07 3.7516214e-07 3.9954229e-07 4.2550680e-07 4.5315863e-07
       4.8260743e-07 5.1396998e-07 5.4737065e-07 5.8294187e-07 6.2082472e-07 6.6116941e-07 7.0413592e-07 7.4989464e-07
       7.9862701e-07 8.5052630e-07 9.0579828e-07 9.6466216e-07 1.0273513e-06 1.0941144e-06 1.1652161e-06 1.2409384e-06
       1.3215816e-06 1.4074654e-06 1.4989305e-06 1.5963394e-06 1.7000785e-06 1.8105592e-06 1.9282195e-06 2.0535261e-06
       2.1869758e-06 2.3290978e-06 2.4804557e-06 2.6416497e-06 2.8133190e-06 2.9961443e-06 3.1908506e-06 3.3982101e-06
       3.6190449e-06 3.8542308e-06 4.1047004e-06 4.3714470e-06 4.6555282e-06 4.9580707e-06 5.2802740e-06 5.6234160e-06
       5.9888572e-06 6.3780469e-06 6.7925283e-06 7.2339451e-06 7.7040476e-06 8.2047000e-06 8.7378876e-06 9.3057248e-06
       9.9104632e-06 1.0554501e-05 1.1240392e-05 1.1970856e-05 1.2748789e-05 1.3577278e-05 1.4459606e-05 1.5399272e-05
       1.6400004e-05 1.7465768e-05 1.8600792e-05 1.9809576e-05 2.1096914e-05 2.2467911e-05 2.3928002e-05 2.5482978e-05
       2.7139006e-05 2.8902651e-05 3.0780908e-05 3.2781225e-05 3.4911534e-05 3.7180282e-05 3.9596466e-05 4.2169667e-05
       4.4910090e-05 4.7828601e-05 5.0936773e-05 5.4246931e-05 5.7772202e-05 6.1526565e-05 6.5524908e-05 6.9783085e-05
       7.4317983e-05 7.9147585e-05 8.4291040e-05 8.9768747e-05 9.5602426e-05 0.00010181521 0.00010843174 0.00011547824
       0.00012298267 0.00013097477 0.00013948625 0.00014855085 0.00015820453 0.00016848555 0.00017943469 0.00019109536
       0.00020351382 0.00021673929 0.00023082423 0.00024582449 0.00026179955 0.00027881276 0.00029693158 0.00031622787
       0.00033677814 0.00035866388 0.00038197188 0.00040679456 0.00043323036 0.00046138411 0.00049136745 0.00052329927
       0.00055730621 0.00059352311 0.00063209358 0.00067317058 0.00071691700 0.00076350630 0.00081312324 0.00086596457
       0.00092223983 0.00098217216 0.0010459992 0.0011139742 0.0011863665 0.0012634633 0.0013455702 0.0014330129
       0.0015261382 0.0016253153 0.0017309374 0.0018434235 0.0019632195 0.0020908006 0.0022266726 0.0023713743
       0.0025254795 0.0026895994 0.0028643847 0.0030505286 0.0032487691 0.0034598925 0.0036847358 0.0039241906
       0.0041792066 0.0044507950 0.0047400328 0.0050480668 0.0053761186 0.0057254891 0.0060975636 0.0064938176
       0.0069158225 0.0073652516 0.0078438871 0.0083536271 0.0088964928 0.009474637 0.010090352 0.010746080
       0.011444421 0.012188144 0.012980198 0.013823725 0.014722068 0.015678791 0.016697687 0.017782797
       0.018938423 0.020169149 0.021479854 0.022875735 0.024362330 0.025945531 0.027631618 0.029427276
       0.031339626 0.033376252 0.035545228 0.037855157 0.040315199 0.042935108 0.045725273 0.048696758
       0.051861348 0.055231591 0.058820850 0.062643361 0.066714279 0.071049749 0.075666962 0.080584227
       0.085821044 0.091398179 0.097337747 0.10366330 0.11039993 0.11757434 0.12521498 0.13335215
       0.14201813 0.15124727 0.16107617 0.17154380 0.18269168 0.19456402 0.20720788 0.22067342
       0.23501402 0.25028656 0.26655159 0.28387361 0.30232132 0.32196786 0.34289114 0.36517414
       0.38890521 0.41417847 0.44109412 0.46975890 0.50028648 0.53279791 0.56742212 0.60429640
       0.64356699 0.68538959 0.72993007 0.77736504 0.82788260 0.88168307 0.9389798 1.0
       )))

(defconstant +vb-classes+ 16)
(defconstant +vb-posts+ 65)            ; 7.2.2

(defstruct (vfloors (:conc-name fl-))
  (count 0 :type (unsigned-byte 32))
  (type (make-array #.+vb-configs+ :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.+vb-configs+)))
  ;; type 0, by floor
  (order (make-array #.+vb-configs+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-configs+)))
  (rate (make-array #.+vb-configs+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-configs+)))
  (barkmap (make-array #.+vb-configs+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-configs+)))
  (ampbits (make-array #.+vb-configs+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-configs+)))
  (ampoff (make-array #.+vb-configs+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-configs+)))
  (nbooks (make-array #.+vb-configs+ :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (#.+vb-configs+)))
  (books (make-array #.(* +vb-configs+ 16) :element-type '(unsigned-byte 16) :initial-element 0)
   :type (simple-array (unsigned-byte 16) (#.(* +vb-configs+ 16))))
  ;; type 1, by floor; by floor and partition, class, class and subclass, or post
  (partitions (make-array #.+vb-configs+ :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.+vb-configs+)))
  (class-of (make-array #.(* +vb-configs+ 32) :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.(* +vb-configs+ 32))))
  (cdim (make-array #.(* +vb-configs+ +vb-classes+) :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.(* +vb-configs+ +vb-classes+))))
  (csubs (make-array #.(* +vb-configs+ +vb-classes+) :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.(* +vb-configs+ +vb-classes+))))
  (master (make-array #.(* +vb-configs+ +vb-classes+) :element-type '(unsigned-byte 16) :initial-element 0)
   :type (simple-array (unsigned-byte 16) (#.(* +vb-configs+ +vb-classes+))))
  (subbook (make-array #.(* +vb-configs+ +vb-classes+ 8) :element-type '(signed-byte 16) :initial-element 0)
   :type (simple-array (signed-byte 16) (#.(* +vb-configs+ +vb-classes+ 8))))
  (multiplier (make-array #.+vb-configs+ :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.+vb-configs+)))
  (posts (make-array #.+vb-configs+ :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.+vb-configs+)))
  (x (make-array #.(* +vb-configs+ +vb-posts+) :element-type '(unsigned-byte 16) :initial-element 0)
   :type (simple-array (unsigned-byte 16) (#.(* +vb-configs+ +vb-posts+))))
  (order-x (make-array #.(* +vb-configs+ +vb-posts+) :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.(* +vb-configs+ +vb-posts+))))
  (low (make-array #.(* +vb-configs+ +vb-posts+) :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.(* +vb-configs+ +vb-posts+))))
  (high (make-array #.(* +vb-configs+ +vb-posts+) :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.(* +vb-configs+ +vb-posts+))))
  ;; a packet's floor of each channel, between its decode and its synthesis
  (used (make-array #.+vb-channels+ :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.+vb-channels+)))
  (y (make-array #.(* +vb-channels+ +vb-posts+) :element-type '(signed-byte 32) :initial-element 0)
   :type (simple-array (signed-byte 32) (#.(* +vb-channels+ +vb-posts+))))
  (step (make-array #.(* +vb-channels+ +vb-posts+) :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (#.(* +vb-channels+ +vb-posts+))))
  (amplitude (make-array #.+vb-channels+ :element-type 'single-float :initial-element 0.0)
   :type (simple-array single-float (#.+vb-channels+)))
  (lsp (make-array #.(* +vb-channels+ 256) :element-type 'single-float :initial-element 0.0)
   :type (simple-array single-float (#.(* +vb-channels+ 256)))))

;;; ---- setup ---------------------------------------------------------------------

(defun vb-floor0-setup (br fl f bk)
  (declare (type vbr br) (type vfloors fl) (type u32 f) (type vbooks bk))
  (let ((order (br-read br 8)) (rate (br-read br 16)) (barkmap (br-read br 16))
        (ampbits (br-read br 6)) (ampoff (br-read br 8)) (n (+ (br-read br 4) 1)))
    (declare (type u32 order rate barkmap ampbits ampoff n))
    ;; an amplitude wider than one read of the unpacker is refused, as [LIBVORBIS]'s reads are
    (when (or (< order 1) (< rate 1) (< barkmap 1) (> ampbits 32)) (return-from vb-floor0-setup +vorbis-e-floor+))
    (setf (aref (fl-order fl) f) order (aref (fl-rate fl) f) rate (aref (fl-barkmap fl) f) barkmap
          (aref (fl-ampbits fl) f) ampbits (aref (fl-ampoff fl) f) ampoff (aref (fl-nbooks fl) f) n)
    (dotimes (i n)
      (let ((b (br-read br 8)))
        (declare (type u32 b))
        (when (or (>= b (bk-count bk)) (= (aref (bk-lookup bk) b) 0))
          (return-from vb-floor0-setup +vorbis-e-floor+))
        (setf (aref (fl-books fl) (+ (* f 16) i)) b)))
    (if (= (br-eop br) 1) +vorbis-e-floor+ 0)))

(defun vb-floor1-neighbours (fl f posts)
  "for each post its nearest earlier neighbours below and above (9.2.4, 9.2.5), and the posts' order by X"
  (declare (type vfloors fl) (type u32 f posts))
  (let ((base (* f +vb-posts+)))
    (declare (type u32 base))
    (dotimes (i posts)
      (let ((x (aref (fl-x fl) (+ base i))) (lo 0) (hi 1))
        (declare (type u32 x lo hi))
        (dotimes (j i)
          (let ((v (aref (fl-x fl) (+ base j))))
            (declare (type u32 v))
            (when (and (< v x) (> v (aref (fl-x fl) (+ base lo)))) (setq lo j))
            (when (and (> v x) (< v (aref (fl-x fl) (+ base hi)))) (setq hi j))))
        (setf (aref (fl-low fl) (+ base i)) lo (aref (fl-high fl) (+ base i)) hi)))
    ;; insertion sort of the indices
    (dotimes (i posts)
      (let ((x (aref (fl-x fl) (+ base i))) (j i))
        (declare (type u32 x j))
        (loop while (and (> j 0) (> (aref (fl-x fl) (+ base (aref (fl-order-x fl) (+ base j -1)))) x)) do
          (setf (aref (fl-order-x fl) (+ base j)) (aref (fl-order-x fl) (+ base j -1)))
          (decf j))
        (setf (aref (fl-order-x fl) (+ base j)) i))))
  nil)

(defun vb-floor1-setup (br fl f bk)
  (declare (type vbr br) (type vfloors fl) (type u32 f) (type vbooks bk))
  (let ((partitions (br-read br 5)) (classes 0) (books (bk-count bk)))
    (declare (type u32 partitions classes books))
    (setf (aref (fl-partitions fl) f) partitions)
    (dotimes (i partitions)
      (let ((c (br-read br 4)))
        (declare (type u32 c))
        (setf (aref (fl-class-of fl) (+ (* f 32) i)) c)
        (setq classes (max classes (+ c 1)))))
    (dotimes (c classes)
      (let ((at (+ (* f +vb-classes+) c)) (dim (+ (br-read br 3) 1)) (subs (br-read br 2)) (master 0))
        (declare (type u32 at dim subs master))
        (unless (= subs 0)
          (setq master (br-read br 8))
          (when (>= master books) (return-from vb-floor1-setup +vorbis-e-floor+)))
        (setf (aref (fl-cdim fl) at) dim (aref (fl-csubs fl) at) subs (aref (fl-master fl) at) master)
        (dotimes (j (ash 1 subs))
          (let ((book (- (br-read br 8) 1)))
            (declare (type s32 book))
            (when (>= book books) (return-from vb-floor1-setup +vorbis-e-floor+))
            (setf (aref (fl-subbook fl) (+ (* at 8) j)) book)))))
    (setf (aref (fl-multiplier fl) f) (+ (br-read br 2) 1))
    (let ((rangebits (br-read br 4)) (posts 2) (base (* f +vb-posts+)))
      (declare (type u32 rangebits posts base))
      (setf (aref (fl-x fl) base) 0 (aref (fl-x fl) (+ base 1)) (ash 1 rangebits))
      (dotimes (i partitions)
        (dotimes (j (aref (fl-cdim fl) (+ (* f +vb-classes+) (aref (fl-class-of fl) (+ (* f 32) i)))))
          (when (>= posts +vb-posts+) (return-from vb-floor1-setup +vorbis-e-floor+))
          (let ((x (br-read br rangebits)))
            (declare (type u32 x))
            (dotimes (k posts)
              (when (= (aref (fl-x fl) (+ base k)) x) (return-from vb-floor1-setup +vorbis-e-floor+)))
            (setf (aref (fl-x fl) (+ base posts)) x)
            (incf posts))))
      (when (= (br-eop br) 1) (return-from vb-floor1-setup +vorbis-e-floor+))
      (setf (aref (fl-posts fl) f) posts)
      (vb-floor1-neighbours fl f posts))
    0))

;;; ---- packet decode -------------------------------------------------------------

(defun vb-render-point (x0 y0 x1 y1 x)
  "9.2.6"
  (declare (type s32 x0 y0 x1 y1 x))
  (let* ((dy (- y1 y0)) (adx (- x1 x0)) (off (floor (* (abs dy) (- x x0)) adx)))
    (declare (type s32 dy adx off))
    (if (< dy 0) (- y0 off) (+ y0 off))))

(defun vb-floor1-unwrap (fl f c)
  "7.2.4 step 1: the channel's final Y values and which posts the curve goes through, from the values read"
  (declare (type vfloors fl) (type u32 f c))
  (let* ((base (* f +vb-posts+))
         (at (* c +vb-posts+))
         (range (case (aref (fl-multiplier fl) f) (1 256) (2 128) (3 86) (otherwise 64))))
    (declare (type u32 base at) (type s32 range))
    (setf (aref (fl-step fl) at) 1 (aref (fl-step fl) (+ at 1)) 1)
    (do ((i 2 (+ i 1))) ((>= i (aref (fl-posts fl) f)))
      (declare (type u32 i))
      (let* ((lo (aref (fl-low fl) (+ base i)))
             (hi (aref (fl-high fl) (+ base i)))
             (predicted (vb-render-point (aref (fl-x fl) (+ base lo)) (logand (aref (fl-y fl) (+ at lo)) #x7FFF)
                                         (aref (fl-x fl) (+ base hi)) (logand (aref (fl-y fl) (+ at hi)) #x7FFF)
                                         (aref (fl-x fl) (+ base i))))
             (highroom (- range predicted))
             (room (* 2 (min highroom predicted)))
             (val (aref (fl-y fl) (+ at i))))
        (declare (type u32 lo hi) (type s32 predicted highroom room val))
        (if (= val 0)
            (setf (aref (fl-step fl) (+ at i)) 0 (aref (fl-y fl) (+ at i)) (logand predicted #x7FFF))
            (progn
              (setf (aref (fl-step fl) (+ at lo)) 1 (aref (fl-step fl) (+ at hi)) 1 (aref (fl-step fl) (+ at i)) 1)
              (let ((diff (cond ((>= val room) (if (> highroom predicted) (- val predicted) (- -1 (- val highroom))))
                                ((logbitp 0 val) (- (ash (+ val 1) -1)))
                                (t (ash val -1)))))
                (declare (type s32 diff))
                (setf (aref (fl-y fl) (+ at i)) (logand (+ diff predicted) #x7FFF))))))))
  nil)

(defun vb-floor1-decode (br fl f c bk)
  "7.2.3 for channel C -> 1, or 0 when its floor is unused"
  (declare (type vbr br) (type vfloors fl) (type u32 f c) (type vbooks bk))
  (unless (= (br-flag br) 1) (return-from vb-floor1-decode 0))
  (let* ((at (* c +vb-posts+))
         (bits (vb-ilog (- (case (aref (fl-multiplier fl) f) (1 256) (2 128) (3 86) (otherwise 64)) 1)))
         (offset 2))
    (declare (type u32 at bits offset))
    (setf (aref (fl-y fl) at) (br-read br bits))
    (setf (aref (fl-y fl) (+ at 1)) (br-read br bits))
    (dotimes (i (aref (fl-partitions fl) f))
      (let* ((class (+ (* f +vb-classes+) (aref (fl-class-of fl) (+ (* f 32) i))))
             (cbits (aref (fl-csubs fl) class))
             (mask (- (ash 1 cbits) 1))
             (cval 0))
        (declare (type u32 class cbits mask) (type s32 cval))
        (unless (= cbits 0)
          (setq cval (vb-scalar br bk (aref (fl-master fl) class)))
          (when (< cval 0) (return-from vb-floor1-decode 0)))
        (dotimes (j (aref (fl-cdim fl) class))
          (let ((book (aref (fl-subbook fl) (+ (* class 8) (logand cval mask))))
                (v 0))
            (declare (type s32 book v))
            (setq cval (ash cval (- cbits)))
            (when (>= book 0)
              (setq v (vb-scalar br bk book))
              (when (< v 0) (return-from vb-floor1-decode 0)))
            (setf (aref (fl-y fl) (+ at offset j)) v)))
        (incf offset (aref (fl-cdim fl) class))))
    (when (= (br-eop br) 1) (return-from vb-floor1-decode 0))
    (vb-floor1-unwrap fl f c)
    1))

(defun vb-floor0-decode (br fl f c bk)
  "6.2.2 for channel C -> 1, or 0 when its floor is unused"
  (declare (type vbr br) (type vfloors fl) (type u32 f c) (type vbooks bk))
  (let* ((ampbits (aref (fl-ampbits fl) f))
         (raw (br-read br ampbits))
         (order (aref (fl-order fl) f))
         (at (* c 256)))
    (declare (type u32 ampbits raw order at))
    (when (= raw 0) (return-from vb-floor0-decode 0))
    (setf (aref (fl-amplitude fl) c)
          (* (/ (float raw 1.0) (float (- (ash 1 ampbits) 1) 1.0)) (float (aref (fl-ampoff fl) f) 1.0)))
    (let ((booknum (br-read br (vb-ilog (aref (fl-nbooks fl) f))))
          (j 0)
          (last 0.0))
      (declare (type u32 booknum j) (type single-float last))
      (when (or (= (br-eop br) 1) (>= booknum (aref (fl-nbooks fl) f))) (return-from vb-floor0-decode 0))
      (let ((book (aref (fl-books fl) (+ (* f 16) booknum))))
        (declare (type u32 book))
        (loop while (< j order) do
          (unless (= (vb-vector br bk book) 1) (return-from vb-floor0-decode 0))
          (dotimes (k (aref (bk-dim bk) book))
            (when (>= j order) (return))
            (setf (aref (fl-lsp fl) (+ at j)) (+ (aref (bk-vec bk) k) last))
            (incf j))
          (setq last (aref (fl-lsp fl) (+ at j -1))))))
    1))

;;; ---- synthesis -----------------------------------------------------------------

(defun vb-floor1-curve (fl f c x base n)
  "7.2.4 step 2: multiply the N values of X from BASE by the channel's curve"
  (declare (type vfloors fl) (type u32 f c base n) (type (simple-array single-float (32768)) x))
  (let* ((posts (aref (fl-posts fl) f))
         (first (* f +vb-posts+))
         (at (* c +vb-posts+))
         (mult (aref (fl-multiplier fl) f))
         (lx 0)
         (hx 0)
         (ly (max 0 (min 255 (* (logand (aref (fl-y fl) at) #x7FFF) mult)))))
    (declare (type u32 posts first at) (type s32 mult lx hx ly))
    (do ((k 1 (+ k 1))) ((>= k posts))
      (declare (type u32 k))
      (let ((i (aref (fl-order-x fl) (+ first k))))
        (declare (type u32 i))
        (when (= (aref (fl-step fl) (+ at i)) 1)
          (let ((hy (max 0 (min 255 (* (logand (aref (fl-y fl) (+ at i)) #x7FFF) mult)))))
            (declare (type s32 hy))
            (setq hx (aref (fl-x fl) (+ first i)))
            (vb-render-line x base n lx ly hx hy)
            (setq lx hx ly hy)))))
    (let ((tail (aref *vb-inverse-db* ly)))
      (declare (type single-float tail))
      (do ((i hx (+ i 1))) ((>= i n))
        (declare (type s32 i))
        (setf (aref x (+ base i)) (* (aref x (+ base i)) tail)))))
  nil)

(defun vb-render-line (x base n x0 y0 x1 y1)
  "9.2.7: multiply X from BASE + X0 to X1 (below N) by the inverse dB of the integer line"
  (declare (type (simple-array single-float (32768)) x) (type u32 base n) (type s32 x0 y0 x1 y1))
  (let* ((dy (- y1 y0))
         (adx (- x1 x0))
         (slope (truncate dy adx))
         (sy (if (< dy 0) (- slope 1) (+ slope 1)))
         (ady (- (abs dy) (* (abs slope) adx)))
         (y y0)
         (err 0)
         (end (min x1 n)))
    (declare (type s32 dy adx slope sy ady y err end))
    (when (< x0 end)
      (setf (aref x (+ base x0)) (* (aref x (+ base x0)) (aref *vb-inverse-db* y))))
    (do ((i (+ x0 1) (+ i 1))) ((>= i end))
      (declare (type s32 i))
      (incf err ady)
      (if (>= err adx)
          (progn (decf err adx) (incf y sy))
          (incf y slope))
      (setf (aref x (+ base i)) (* (aref x (+ base i)) (aref *vb-inverse-db* y)))))
  nil)

(defun vb-bark (f)
  "the Bark scale of 6.2.3, with its float constants as [LIBVORBIS] toBARK has them"
  (declare (type single-float f))
  (let ((a (atan (float (* 0.00074 f) 1d0)))
        (b (atan (float (* f f 1.85e-8) 1d0)))
        (c (float (* 1e-4 f) 1d0)))
    (declare (type double-float a b c))
    (+ (* (float 13.1 1d0) a) (* (float 2.24 1d0) b) c)))

(defun vb-floor0-curve (fl f c x base n)
  "6.2.3: multiply the N values of X from BASE by the channel's curve"
  (declare (type vfloors fl) (type u32 f c base n) (type (simple-array single-float (32768)) x))
  (let* ((order (aref (fl-order fl) f))
         (ln (aref (fl-barkmap fl) f))
         (rate (float (aref (fl-rate fl) f) 1.0))
         (half (/ rate 2.0))
         (scale (float (/ (float ln 1d0) (vb-bark half)) 1.0))
         (wdel (float (/ pi (float ln 1d0)) 1.0))
         (amp (aref (fl-amplitude fl) c))
         (ampoff (float (aref (fl-ampoff fl) f) 1.0))
         (at (* c 256))
         (prev -1)
         (value 0.0))
    (declare (type u32 order ln at) (type s32 prev) (type single-float rate half scale wdel amp ampoff value))
    ;; the coefficients as twice their cosines, in place: the channel's curve is made once
    (dotimes (i order)
      (setf (aref (fl-lsp fl) (+ at i)) (* 2.0 (float (cos (float (aref (fl-lsp fl) (+ at i)) 1d0)) 1.0))))
    (dotimes (i n)
      (let* ((freq (* (/ half (float n 1.0)) (float i 1.0)))
             (k (min (floor (float (* (vb-bark freq) (float scale 1d0)) 1d0)) (- ln 1))))
        (declare (type single-float freq) (type s32 k))
        (unless (= k prev)
          (setq prev k)
          (let ((w (* 2.0 (float (cos (float (* wdel (float k 1.0)) 1d0)) 1.0)))
                (p 0.5)
                (q 0.5)
                (j 1))
            (declare (type single-float w p q) (type u32 j))
            (loop while (< j order) do
              (setq q (* q (- w (aref (fl-lsp fl) (+ at j -1)))))
              (setq p (* p (- w (aref (fl-lsp fl) (+ at j)))))
              (incf j 2))
            (if (= j order)
                (progn (setq q (* q (- w (aref (fl-lsp fl) (+ at j -1)))))
                       (setq p (* p (* p (- 4.0 (* w w)))))
                       (setq q (* q q)))
                (progn (setq p (* p (* p (- 2.0 w))))
                       (setq q (* q (* q (+ 2.0 w))))))
            ;; in double up to the exponential, as lsp.c's fromdB of its mixed expression
            (let ((db (- (/ (float amp 1d0) (sqrt (float (+ p q) 1d0))) (float ampoff 1d0))))
              (declare (type double-float db))
              (setq value (float (exp (* db (float 0.11512925 1d0))) 1.0)))))
        (setf (aref x (+ base i)) (* (aref x (+ base i)) value)))))
  nil)
