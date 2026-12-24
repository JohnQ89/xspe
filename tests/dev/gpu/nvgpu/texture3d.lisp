;;;; texture3d.lisp - a state's textures and samplers to the card's headers (src/dev/gpu/nvgpu/texture3d.lisp) and back by tic.lisp.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Every texture format of the console as a header must be read as that format again, and random textures and samplers
;;;; must come back as they were, but for what the header rounds: a level of detail to 1/256. Then what a card refuses,
;;;; each for its reason and with no word written. state3d.lisp has the dice.

(in-package :dev.gpu.nvgpu)

(define-mx-texture-key tex-key)
(defmacro mx-texture-number (components type)
  "a header's COMPONENTS and R_DATA_TYPE by name, as MX-TEXTURE-TEXFMT takes them"
  `(logior (mxtv :tic-bl components ,components) (ash (mxtv :tic-bl r-data-type ,type) 7)))
(defmacro tex-formats () `(quote ,(loop for (code kind nil) in *mx-gfx-texfmts* when (eq kind :texture) collect code)))
(defparameter *tex-first* (reduce #'min (tex-formats)))
(defparameter *tex-count* (length (tex-formats)))
(declaim (type (unsigned-byte 32) *tex-first* *tex-count*)
         (type (simple-array (unsigned-byte 32) (8)) *head* *sampler*))
(defvar *sampler* (make-array 8 :element-type '(unsigned-byte 32) :initial-element 0))
(defvar *head* (make-array 8 :element-type '(unsigned-byte 32) :initial-element 0))
(defconstant +tex-va+ #x3123456600)

(defun tex-plain (gfx u format)
  "unit U of GFX: a tiled texture of FORMAT, 64 by 64, one level, its channels as they are"
  (declare (type gfx gfx) (type (unsigned-byte 32) u format))
  (setf (gfx-ref gfx texture u enable) 1 (gfx-ref gfx texture u kind) (gfx-code texture-kind d2) (gfx-ref gfx texture u format) format
        (gfx-ref gfx texture u layout) (gfx-code texture-layout block-linear) (gfx-ref gfx texture u tile-mode) 0
        (gfx-ref gfx texture u width) 64 (gfx-ref gfx texture u height) 64 (gfx-ref gfx texture u depth) 1 (gfx-ref gfx texture u levels) 1
        (gfx-ref gfx texture u layers) 1 (gfx-ref gfx texture u base-layer) 0 (gfx-ref gfx texture u base-level) 0
        (gfx-ref gfx texture u samples) 1 (gfx-ref gfx texture u border) 0 (gfx-ref gfx texture u srgb) 0 (gfx-ref gfx texture u unnormalized) 0
        (gfx-ref gfx texture u pitch) (mx-tex-row-bytes (logand (tex-key format) #x7F) 64)
        (gfx-ref gfx texture u swizzle-r) (gfx-code component-swizzle r) (gfx-ref gfx texture u swizzle-g) (gfx-code component-swizzle g)
        (gfx-ref gfx texture u swizzle-b) (gfx-code component-swizzle b) (gfx-ref gfx texture u swizzle-a) (gfx-code component-swizzle a))
  nil)

(defun tex-formats-test ()
  "every texture format of the console, through a header -> how many do not come back. ASTC and ETC2 have no header: a
   graphics card lacks them"
  (let ((bad 0) (tegra 0))
    (declare (type (unsigned-byte 32) bad tegra))
    (dotimes (i *tex-count*)
      (let ((code (+ *tex-first* i)))
        (declare (type (unsigned-byte 32) code))
        (tex-plain *is* 0 code)
        (when (= (tex-key code) 0) (setq tegra (+ tegra 1)))
        (unless (or (= (tex-key code) 0)
                    (and (= (mx-texture-head *is* 0 (tex-key code) +tex-va+ *head*) 0)
                         (= (mx-tic-texture *back* 0 *head*) 1)
                         (= (gfx-ref *back* texture 0 format) code) (= (gfx-ref *back* texture 0 pitch) (gfx-ref *is* texture 0 pitch))))
          (setq bad (+ bad 1)))))
    (host-write-udec *tex-count*) (host-write-string " texture formats, ") (host-write-udec tegra)
    (host-write-string " of them Tegra's alone; not the same from their headers: ") (host-write-udec bad) (host-newline)
    bad))

(defun tex-words-test ()
  "the formats and the data types of a header by hand: every one of NVN's that a graphics card has (src/sys/nx/nvn/texture.lisp),
   and S8Z24, which it has not -> how many differ"
  (let ((bad 0) (count 0))
    (declare (type (unsigned-byte 32) bad count))
    (macrolet ((words (&rest all)
                 `(progn ,@(loop for w in all
                                 collect `(progn (setq count (+ count 1))
                                                 (unless (= (logand (tex-key (mx-texture-texfmt ,(logand w #x3FF))) #x7FFFF) ,w)
                                                   (setq bad (+ bad 1)) (host-write-string "  not ") (host-write-hex ,w 5) (host-newline)))))))
      (words #x12483 #x12488 #x1248C #x12498 #x1249B #x1249D #x124A7 #x124A8 #x24903 #x24908 #x24909 #x2490C #x24912 #x24913 #x24914
                   #x24915 #x24917 #x24918 #x2491B #x2491D #x24924 #x24925 #x24926 #x24927 #x24928 #x2493A #x24A29 #x253B0 #x36D81 #x36D82
                   #x36D83 #x36D84 #x36D88 #x36D8C #x36D8F #x36D98 #x36D9B #x36D9D #x49201 #x49202 #x49203 #x49204 #x49208 #x49209 #x4920C
                   #x4920F #x49218 #x4921B #x4921D #x7FF81 #x7FF82 #x7FF83 #x7FF84 #x7FF8C #x7FF8F #x7FF90 #x7FF91 #x7FF9B #x7FFA0 #x7FFA1 #x7FFAF
             ;; a depth in R, a stencil in G
             #x2512B))
    (host-write-udec count) (host-write-string " headers' formats and data types by hand; differ: ") (host-write-udec bad) (host-newline)
    bad))

(defun tex-srgb-test ()
  "a header with the sRGB switch on, for every format: the state says sRGB only where the hardware converts -> how many are
   not so. A type that is SNORM or UNORM forced to 16 bits counts as the plain one"
  (let ((bad 0) (on 0))
    (declare (type (unsigned-byte 32) bad on))
    (macrolet ((switched (format) `(progn (tex-plain *is* 0 ,format) (mx-texture-head *is* 0 (tex-key ,format) +tex-va+ *head*)
                                          (setf (aref *head* 4) (logior (aref *head* 4) (mx-tex-word :tic-bl 4 (s-r-g-b-conversion 1))))))
               (says (want components type)
                 `(let ((ty (mxtv :tic-bl r-data-type ,type)))
                    (switched (mx-texture-texfmt (mx-texture-number ,components ,type)))
                    ;; the header's own four types: the key has the plain one
                    (setf (aref *head* 0) (logior (logandc2 (aref *head* 0) #x7FF80) (ash ty 7) (ash ty 10) (ash ty 13) (ash ty 16)))
                    (unless (and (= (mx-tic-texture *back* 0 *head*) 1) (= (gfx-ref *back* texture 0 srgb) ,want)) (setq bad (+ bad 1))))))
      (dotimes (i *tex-count*)
        (let ((code (+ *tex-first* i)))
          (declare (type (unsigned-byte 32) code))
          (when (/= (tex-key code) 0)
            (switched code) (mx-tic-texture *back* 0 *head*)
            (when (/= (gfx-ref *back* texture 0 srgb) 0) (setq on (+ on 1))))))
      (says 7 sizes-a8b8g8r8 num-unorm) (says 7 sizes-a8b8g8r8 num-unorm-force-fp16) (says 1 sizes-g8r8 num-unorm) (says 7 sizes-bc7u num-unorm)
      (says 0 sizes-a8b8g8r8 num-snorm) (says 0 sizes-a8b8g8r8 num-snorm-force-fp16) (says 0 sizes-r8 num-snorm-force-fp16)
      (says 0 sizes-a8b8g8r8 num-uint) (says 0 sizes-dxn1 num-unorm) (says 0 sizes-bc6h-sf16 num-float) (says 0 sizes-z24s8 num-uint)
      (says 0 sizes-r16 num-unorm))
    (host-write-string "with the sRGB switch on, formats that convert: ") (host-write-udec on) (host-write-string "; wrong: ") (host-write-udec bad) (host-newline)
    bad))

(defun tex-swapped-test ()
  "a colour target's format with red and blue the other way round: the header's A8B8G8R8 with the two exchanged, worked out
   by hand, and a constant and the identity through it -> 0 when it is so"
  (let* ((code (mx-color-texfmt (mxv :3d set-color-target-format v a8r8g8b8))) (key (tex-key code)) (word 0)
         (unorm (mxtv :tic-bl r-data-type num-unorm)))
    (declare (type (unsigned-byte 32) code key word unorm))
    (tex-plain *is* 0 code)
    (setf (gfx-ref *is* texture 0 swizzle-g) (gfx-code component-swizzle identity) (gfx-ref *is* texture 0 swizzle-a) (gfx-code component-swizzle one))
    (mx-texture-head *is* 0 key +tex-va+ *head*)
    (setq word (logior (mxtv :tic-bl components sizes-a8b8g8r8) (ash unorm 7) (ash unorm 10) (ash unorm 13) (ash unorm 16)
                       (ash (mxtv :tic-bl x-source in-b) 19) (ash (mxtv :tic-bl x-source in-g) 22)
                       (ash (mxtv :tic-bl x-source in-r) 25) (ash (mxtv :tic-bl x-source in-one-float) 28)))
    (host-write-string "A8R8G8B8's header begins with ") (host-write-hex (aref *head* 0) 8) (host-write-string ", by hand ") (host-write-hex word 8) (host-newline)
    (if (= word (aref *head* 0)) 0 1)))

(defmacro tex-same (group &rest fields) `(and ,@(loop for f in fields collect `(= (gfx-ref *is* ,group u ,f) (gfx-ref *back* ,group u ,f)))))
(defun tex-any ()
  "a texture format of a graphics card by the dice"
  (let ((code 0))
    (declare (type (unsigned-byte 32) code))
    (loop while (= (tex-key code) 0) do (setq code (+ *tex-first* (dice *tex-count*))))
    code))
(defun tex-dice (u)
  "unit U of *IS* by the dice, as a card takes it"
  (declare (type (unsigned-byte 32) u))
  (let* ((code (tex-any)) (comps (logand (tex-key code) #x7F)) (w (+ 1 (dice 2048))) (h (+ 1 (dice 2048))) (n 1)
         (kind (case (dice 7) (0 (gfx-code texture-kind d3)) (1 (gfx-code texture-kind cube)) (2 (gfx-code texture-kind d2-array))
                 (3 (gfx-code texture-kind cube-array)) (t (gfx-code texture-kind d2))))
         (linear (if (and (= kind (gfx-code texture-kind d2)) (= (dice 2) 0)) 1 0)) (lim 1))
    (declare (type (unsigned-byte 32) code comps w h n linear lim) (type (unsigned-byte 8) kind))
    (tex-plain *is* u code)
    (when (or (= kind (gfx-code texture-kind cube)) (= kind (gfx-code texture-kind cube-array))) (setq h w))
    (unless (or (= kind (gfx-code texture-kind d2)) (= kind (gfx-code texture-kind cube))) (setq n (+ 1 (dice 64))))
    (let ((m (max w h (if (= kind (gfx-code texture-kind d3)) n 1))))
      (declare (type (unsigned-byte 32) m))
      (loop while (> m 1) do (setq m (ash m -1) lim (+ lim 1))))
    (setf (gfx-ref *is* texture u kind) kind (gfx-ref *is* texture u width) w (gfx-ref *is* texture u height) h
          (gfx-ref *is* texture u depth) (if (= kind (gfx-code texture-kind d3)) n 1)
          (gfx-ref *is* texture u layers) (cond ((= kind (gfx-code texture-kind cube)) 6) ((= kind (gfx-code texture-kind cube-array)) (* 6 n))
                                                ((= kind (gfx-code texture-kind d2-array)) n) (t 1))
          (gfx-ref *is* texture u levels) (if (= linear 1) 1 (+ 1 (dice lim)))
          (gfx-ref *is* texture u base-level) (dice (gfx-ref *is* texture u levels))
          (gfx-ref *is* texture u layout) (if (= linear 1) (gfx-code texture-layout linear) (gfx-code texture-layout block-linear))
          (gfx-ref *is* texture u tile-mode) (if (= linear 1) 0 (logior (dice 6) (ash (dice 6) 4)))
          (gfx-ref *is* texture u pitch) (if (= linear 1) (logandc2 (+ (mx-tex-row-bytes comps w) 31 (* 32 (dice 4))) 31) (mx-tex-row-bytes comps w))
          (gfx-ref *is* texture u srgb) (if (= (dice 2) 0) (mx-tic-srgb-mask comps (ldb (byte 3 7) (tex-key code))) 0) (gfx-ref *is* texture u unnormalized) (dice 2))
    (macrolet ((channel (&rest fields)
                 `(setf ,@(loop for f in fields append `((gfx-ref *is* texture u ,f) (+ (gfx-code component-swizzle zero) (dice 6)))))))
      (channel swizzle-r swizzle-g swizzle-b swizzle-a)))
  ;; a depth compare is the sampler's, and makes the texture's kind one with a shadow: a texture with depth has none
  (setf (gfx-ref *is* sampler u compare-enable) (if (= (gfx-ref *is* texture u kind) (gfx-code texture-kind d3)) 0 (dice 2)))
  (when (= (gfx-ref *is* sampler u compare-enable) 1)
    (macrolet ((shadow (&rest rows)
                 `(let ((k (gfx-ref *is* texture u kind)))
                    (declare (type (unsigned-byte 8) k))
                    (cond ,@(loop for (a b) in rows collect `((= k (gfx-code texture-kind ,a)) (setf (gfx-ref *is* texture u kind) (gfx-code texture-kind ,b))))))))
      (shadow (d2 d2-shadow) (d2-array d2-array-shadow) (cube cube-shadow) (cube-array cube-array-shadow))))
  (macrolet ((mode () '(case (dice 8) (0 (gfx-code address-mode repeat)) (1 (gfx-code address-mode mirrored-repeat)) (2 (gfx-code address-mode clamp-to-edge))
                    (3 (gfx-code address-mode clamp-to-border)) (4 (gfx-code address-mode mirror-clamp-to-edge)) (5 (gfx-code address-mode clamp))
                    (6 (gfx-code address-mode mirror-once-clamp-to-border)) (t (gfx-code address-mode mirror-once-clamp))))
             (eighth (n) `(/ (float (dice ,n) 1.0) 256.0))
             (part () '(if (= (gfx-ref *is* texture u srgb) 0) (/ (float (dice 256) 1.0) 255.0) (float (dice 2) 1.0))))
    (setf (gfx-ref *is* sampler u address-u) (mode) (gfx-ref *is* sampler u address-v) (mode) (gfx-ref *is* sampler u address-w) (mode)
          (gfx-ref *is* sampler u min-filter) (if (= (dice 2) 0) (gfx-code filter nearest) (gfx-code filter linear))
          (gfx-ref *is* sampler u mag-filter) (if (= (dice 2) 0) (gfx-code filter nearest) (gfx-code filter linear))
          (gfx-ref *is* sampler u mipmap-mode) (case (dice 3) (0 (gfx-code mipmap-mode nearest)) (1 (gfx-code mipmap-mode linear)) (t (gfx-code mipmap-mode none)))
          (gfx-ref *is* sampler u reduction) (case (dice 3) (0 (gfx-code reduction-mode average)) (1 (gfx-code reduction-mode min)) (t (gfx-code reduction-mode max)))
          (gfx-ref *is* sampler u anisotropy) (case (dice 8) (0 1.0) (1 2.0) (2 4.0) (3 6.0) (4 8.0) (5 10.0) (6 12.0) (t 16.0))
          (gfx-ref *is* sampler u lod-bias) (if (= (dice 2) 0) (eighth 4096) (- 0.0 (eighth 4097)))
          (gfx-ref *is* sampler u min-lod) (eighth 4096) (gfx-ref *is* sampler u max-lod) (eighth 4096)
          (gfx-ref *is* sampler u compare) (dice 8)
          (gfx-ref *is* sampler u border-r) (part) (gfx-ref *is* sampler u border-g) (part) (gfx-ref *is* sampler u border-b) (part)
          (gfx-ref *is* sampler u border-a) (part)))
  nil)

(defun tex-states-test (states)
  (declare (type (unsigned-byte 32) states))
  (let ((unlike 0) (refused 0) (u 0))
    (declare (type (unsigned-byte 32) unlike refused u))
    (dotimes (s states)
      (setq u (mod s 20))
      (tex-dice u)
      (let ((va (logior (ash (wrap 64 (dice 65536)) 32) (wrap 64 (* 512 (dice #x7FFFFF))))))
        (declare (type (unsigned-byte 64) va))
        (if (/= (logior (mx-texture-head *is* u (tex-key (gfx-ref *is* texture u format)) va *head*) (mx-sampler-head *is* u *sampler*)) 0)
            (setq refused (+ refused 1))
            (progn
              (mx-tic-texture *back* u *head*) (mx-tsc-sampler *back* u *sampler*)
              (unless (and (= (gfx-ref *back* texture u address) va)
                           (tex-same texture enable kind format layout tile-mode pitch width height depth levels layers base-layer base-level border
                                     swizzle-r swizzle-g swizzle-b swizzle-a srgb unnormalized)
                           (tex-same sampler address-u address-v address-w min-filter mag-filter mipmap-mode reduction anisotropy lod-bias min-lod
                                     max-lod compare-enable compare border-r border-g border-b border-a))
                (setq unlike (+ unlike 1)))))))
    (host-write-udec states) (host-write-string " textures and samplers to headers and back; differ: ") (host-write-udec unlike)
    (host-write-string ", refused: ") (host-write-udec refused) (host-newline)
    (+ unlike refused)))

(defun tex-ask (want va sampler)
  "unit 0 of *IS* at VA, or with SAMPLER 1 its sampler: 0 when it is refused for reason WANT with no word written, else 1"
  (declare (type (unsigned-byte 32) want sampler) (type (unsigned-byte 64) va))
  (dotimes (i 8) (setf (aref *head* i) #xDEADBEEF))
  (let ((why (if (= sampler 1)
                 (mx-sampler-head *is* 0 *head*)
                 (mx-texture-head *is* 0 (tex-key (gfx-ref *is* texture 0 format)) va *head*)))
        (written 0))
    (declare (type (unsigned-byte 32) why written))
    (dotimes (i 8) (unless (= (aref *head* i) #xDEADBEEF) (setq written 1)))
    (host-write-string "  ") (host-write-udec why) (host-write-string ": ") (host-write-string (mx-texture-refusal-name why)) (host-newline)
    (if (and (= why want) (= written 0)) 0 1)))

(defun tex-refusals-test ()
  "what a card cannot take, each for its reason and with no word written -> how many are not so"
  (let ((bad 0) (format (mx-texture-texfmt (mx-texture-number sizes-a8b8g8r8 num-unorm))))
    (declare (type (unsigned-byte 32) bad format))
      (macrolet ((refused (want va &rest places) `(progn (tex-plain *is* 0 format) (setf ,@(loop for (f v) in places append `((gfx-ref *is* texture 0 ,f) ,v))) (setq bad (+ bad (tex-ask ,want ,va 0)))))
                 (unsampled (want &rest places) `(progn (tex-dice 0) (setf ,@(loop for (g f v) in places append `((gfx-ref *is* ,g 0 ,f) ,v))) (setq bad (+ bad (tex-ask ,want 0 1))))))
        (refused 1 +tex-va+ (format 1))
        (refused 1 +tex-va+ (format (mx-texture-texfmt (mx-texture-number sizes-astc-2d-4x4 num-unorm))))
        (refused 12 +tex-va+ (kind (gfx-code texture-kind none)))
        (refused 12 +tex-va+ (kind (gfx-code texture-kind buffer)))
        (refused 2 +tex-va+ (layout (gfx-code texture-layout morton)))
        (refused 2 +tex-va+ (tile-mode 6))
        (refused 3 (+ +tex-va+ 256))
        (refused 3 +tex-va+ (pitch 512))
        (refused 3 (+ +tex-va+ 16) (layout (gfx-code texture-layout linear)))
        (refused 3 +tex-va+ (layout (gfx-code texture-layout linear)) (pitch 264))
        (refused 4 +tex-va+ (height 0))
        (refused 4 +tex-va+ (kind (gfx-code texture-kind cube)) (layers 5))
        (refused 5 +tex-va+ (layout (gfx-code texture-layout linear)) (levels 2))
        (refused 6 +tex-va+ (samples 4))
        (refused 7 +tex-va+ (srgb 3))
        (refused 7 +tex-va+ (srgb 7) (format (mx-texture-texfmt (mx-texture-number sizes-r16-g16-b16-a16 num-float))) (pitch 512))
        (refused 8 +tex-va+ (border 1))
        (refused 9 +tex-va+ (base-layer 1))
        (unsampled 10 (sampler address-u (gfx-code address-mode region-clamp)))
        (unsampled 10 (sampler mag-filter (gfx-code filter convolution)))
        (unsampled 11 (texture srgb 7) (sampler address-v (gfx-code address-mode clamp-to-border)) (sampler border-g 0.5)))
    (host-write-string "refused for another reason, or written all the same: ") (host-write-udec bad) (host-newline)
    bad))
