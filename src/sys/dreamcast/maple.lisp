;;;; maple.lisp - Dreamcast Maple Bus DMA, Controller, VMU, Jump Pack, Keyboard and Mouse devices.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.dreamcast)

;;; ---------------------------------------------------------------------------
;;; 1. Controller HID mapping
;;; ---------------------------------------------------------------------------

(defhid-pad dc-pad
  (c     :button :place (25 25)   :bit 0  :low t)
  (b     :button :place (40 0)    :bit 1  :low t)
  (a     :button :place (30 10)   :bit 2  :low t)
  (start :button :place (0 10)    :bit 3  :low t :role :start)
  (up    :button :place (-30 -10) :bit 4  :low t)
  (down  :button :place (-30 10)  :bit 5  :low t)
  (left  :button :place (-40 0)   :bit 6  :low t)
  (right :button :place (-20 0)   :bit 7  :low t)
  (z     :button :place (15 25)   :bit 8  :low t)
  (y     :button :place (30 -10)  :bit 9  :low t)
  (x     :button :place (20 0)    :bit 10 :low t)
  (d     :button :place (0 -10)   :bit 11 :low t :role :select)
  (lt    :axis   :axis :z :place (-30 -30) :form :u8)
  (rt    :axis   :axis :z :place (30 -30)  :form :u8)
  (lx    :axis   :axis :x :place (-15 -15) :form :u8)
  (ly    :axis   :axis :y :place (-15 -15) :form :u8))

;;; ---------------------------------------------------------------------------
;;; 2. State
;;; ---------------------------------------------------------------------------

(declaim (type u64 *maple-in*)
         (type u32 *vmu-buf* *rumble-cfg*)
         (type u8 *vmu-persist* *maple-kbd-mod* *maple-kbd-leds* *maple-mouse-btn*)
         (type s32 *maple-mouse-dx* *maple-mouse-dy* *maple-mouse-dz*)
         (type (simple-array u8 (4)) *maple-port-kind*)
         (type (simple-array u8 (6)) *maple-kbd-keys*)
         (type (simple-array u32 (32768)) *vmu-ram*)
         (type (simple-array u32 (48)) *vmu-lcd*))
(defparameter *maple-in* 0)
(defparameter *vmu-buf* 0)
(defparameter *rumble-cfg* 0)
(defparameter *vmu-persist* 0)
(defparameter *maple-port-kind* (make-array 4 :element-type 'u8 :initial-element 0)) ; 0=pad, 1=kbd, 2=mouse
(defparameter *maple-kbd-mod* 0)
(defparameter *maple-kbd-leds* 0)
(defparameter *maple-kbd-keys* (make-array 6 :element-type 'u8 :initial-element 0))
(defparameter *maple-mouse-btn* #xFF) ; active-low: bit 2=L, bit 1=R, bit 3=M, bit 0=C
(defparameter *maple-mouse-dx* 0)
(defparameter *maple-mouse-dy* 0)
(defparameter *maple-mouse-dz* 0)
(defparameter *vmu-ram* (make-array 32768 :element-type 'u32 :initial-element 0))
(defparameter *vmu-lcd* (make-array 48 :element-type 'u32 :initial-element 0))

(defhost host-fs-open ((path u32) (len u32) (flags u32)) s32 -1)
(defhost host-fs-close ((h u32)) s32 0)
(defhost host-fs-size ((h u32)) s64 0)
(defhost host-fs-read ((h u32) (ea u32) (n u64)) s64 0)
(defhost host-fs-write ((h u32) (ea u32) (n u64)) s64 n)
(defhost host-fs-seek ((h u32) (off s64) (whence u32)) s64 off)
(defhost host-fs-mkdir ((path u32) (len u32)) s32 0)

(defun vmu-path ()
  "Write /dreamcast/vmu-a1.bin into *VMU-BUF* and return its length."
  (put-literal *vmu-buf* "/dreamcast/vmu-a1.bin"))

(defun vmu-open ()
  "Load persistent 128 KiB VMU image from <fs-root>/dreamcast/vmu-a1.bin if present."
  (when (= *vmu-buf* 0) (setq *vmu-buf* (stage-alloc 1024)))
  (put-literal *vmu-buf* "/dreamcast")
  (host-fs-mkdir *vmu-buf* 10)
  (setq *vmu-persist* 1)
  (let* ((len (vmu-path))
         (h (host-fs-open *vmu-buf* len 0))
         (s (+ *vmu-buf* 64)))
    (declare (type u32 len s) (type s32 h))
    (when (>= h 0)
      (let ((uh (wrap 32 h)))
        (declare (type u32 uh))
        (when (= (host-fs-size uh) 131072)
          (let ((ok 1))
            (declare (type u8 ok))
            (dotimes (blk 256)
              (when (= ok 1)
                (if (= (host-fs-read uh s 512) 512)
                    (let ((woff (* blk 128)))
                      (declare (type u32 woff))
                      (dotimes (i 128)
                        (setf (aref *vmu-ram* (+ woff i)) (mem-read 32 (+ s (* i 4)) :le))))
                    (setq ok 0))))))
        (host-fs-close uh))))
  nil)

(defun vmu-flush-block (blk)
  "Persist 512-byte VMU block BLK (or full 128 KiB image when new) to <fs-root>/dreamcast/vmu-a1.bin."
  (declare (type u32 blk))
  (when (= *vmu-persist* 0) (return-from vmu-flush-block nil))
  (when (= *vmu-buf* 0) (setq *vmu-buf* (stage-alloc 1024)))
  (let* ((len (vmu-path))
         (h (host-fs-open *vmu-buf* len #o101))
         (s (+ *vmu-buf* 64)))
    (declare (type u32 len s) (type s32 h))
    (when (>= h 0)
      (let ((uh (wrap 32 h)))
        (declare (type u32 uh))
        (if (< (host-fs-size uh) 131072)
            (progn
              (host-fs-seek uh 0 0)
              (dotimes (b 256)
                (let ((woff (* b 128)))
                  (declare (type u32 woff))
                  (dotimes (i 128)
                    (mem-write 32 (+ s (* i 4)) (aref *vmu-ram* (+ woff i)) :le)))
                (host-fs-write uh s 512)))
            (let ((b (logand blk 255))
                  (woff (* (logand blk 255) 128)))
              (declare (type u32 b woff))
              (host-fs-seek uh (the s64 (* b 512)) 0)
              (dotimes (i 128)
                (mem-write 32 (+ s (* i 4)) (aref *vmu-ram* (+ woff i)) :le))
              (host-fs-write uh s 512)))
        (host-fs-close uh))))
  nil)

(defun vmu-format ()
  "Initialize 128 KiB VMU (256 x 512-byte blocks) with a standard empty FAT/root/directory."
  (dotimes (i 32768) (setf (aref *vmu-ram* i) 0))
  ;; Root block 255 (word offset 255 * 128 = 32640)
  (let ((root (* 255 128)))
    (declare (type u32 root))
    (setf (aref *vmu-ram* (+ root 0))  #x55555555
          (aref *vmu-ram* (+ root 1))  #x55555555
          (aref *vmu-ram* (+ root 2))  #x55555555
          (aref *vmu-ram* (+ root 3))  #x55555555
          ;; 0x44: root=255, 0x46: fat=254, 0x48: fat_sz=1, 0x4A: dir=253, 0x4C: dir_sz=13, 0x50: user=200
          (aref *vmu-ram* (+ root 16)) #x00000000
          (aref *vmu-ram* (+ root 17)) #x00FE00FF
          (aref *vmu-ram* (+ root 18)) #x00FD0001
          (aref *vmu-ram* (+ root 19)) #x0000000D
          (aref *vmu-ram* (+ root 20)) #x001F00C8))
  ;; FAT block 254 (word offset 254 * 128 = 32512; 256 u16 entries packed 2 per u32)
  (let ((fat (* 254 128)))
    (declare (type u32 fat))
    (dotimes (p 128)
      (let* ((b0 (* p 2))
             (b1 (+ b0 1))
             (e0 (cond ((< b0 200) #xFFFC)
                       ((and (>= b0 242) (<= b0 253)) (- b0 1))
                       (t #xFFFA)))
             (e1 (cond ((< b1 200) #xFFFC)
                       ((and (>= b1 242) (<= b1 253)) (- b1 1))
                       (t #xFFFA))))
        (declare (type u32 b0 b1 e0 e1))
        (setf (aref *vmu-ram* (+ fat p)) (logior e0 (ash e1 16))))))
  nil)

(defun maple-set-port-kind (port kind)
  "Configure Maple main port PORT (0..3) device kind: 0=Controller, 1=Keyboard, 2=Mouse."
  (declare (type u32 port) (type u8 kind))
  (when (< port 4) (setf (aref *maple-port-kind* port) kind))
  nil)

(defun maple-reset ()
  (setq *maple-in* 0
        *rumble-cfg* 0
        *maple-dma-count* 0
        *maple-kbd-mod* 0
        *maple-kbd-leds* 0
        *maple-mouse-btn* #xFF
        *maple-mouse-dx* 0
        *maple-mouse-dy* 0
        *maple-mouse-dz* 0)
  (dotimes (i 4) (setf (aref *maple-port-kind* i) 0))
  (dotimes (i 6) (setf (aref *maple-kbd-keys* i) 0))
  (dotimes (i 48) (setf (aref *vmu-lcd* i) 0))
  (vmu-format)
  nil)

;;; ---------------------------------------------------------------------------
;;; 3. Pad word helpers
;;; ---------------------------------------------------------------------------

(defun maple-pad-word0 (in)
  "Pack the first condition word: [kcode15..0 | rt23..16 | lt31..24]."
  (declare (type u64 in))
  (let* ((btns (logior (hid-pad-buttons dc-pad in 0) #xF000))
         (rt   (hid-pad-axis dc-pad rt 0 in))
         (lt   (hid-pad-axis dc-pad lt 0 in)))
    (declare (type u32 btns rt lt))
    (logior btns
            (ash rt 16)
            (ash lt 24))))

(defun maple-pad-word1 (in)
  "Pack the second condition word: [lx7..0 | ly15..8 | 0x80 at bits 31..16]."
  (declare (type u64 in))
  (let* ((lx (hid-pad-axis dc-pad lx 0 in))
         (ly (hid-pad-axis dc-pad ly 0 in)))
    (declare (type u32 lx ly))
    (logior lx
            (ash ly 8)
            #x80800000)))

;;; ---------------------------------------------------------------------------
;;; 4. Low-level write helper
;;; ---------------------------------------------------------------------------

(defun maple-write-u32 (addr v)
  "Write a 32-bit LE word into RAM at ADDR."
  (declare (type u32 addr v))
  (let ((a (logand addr #x00FFFFFC)))
    (declare (type u32 a))
    (mem-write 32 (+ +ram+ a) v :le))
  nil)

;;; ---------------------------------------------------------------------------
;;; 5. Maple DMA handler
;;; ---------------------------------------------------------------------------

(defun maple-dma-start ()
  "Process Maple DMA descriptors when *sb-mden* is asserted."
  (when (= *sb-mden* 1)
    (setq *maple-in* (host-hid-sample 0))
    (setq *maple-dma-count* (+ *maple-dma-count* 1))

    (let ((addr (logand *sb-mdstar* #x00FFFFE0))
          (done 0))
      (declare (type u32 addr) (type u8 done))
      (dotimes (desc 256)
        (when (= done 0)
          (let* ((h1       (mem-read 32 (+ +ram+ (logand addr #x00FFFFFF)) :le))
                 (pattern  (ldb (byte 3 8) h1))
                 (last     (ldb (byte 1 31) h1)))
            (declare (type u32 h1 pattern last))
            (if (/= pattern 0)
                ;; Non-zero transfer pattern (e.g. 6/7 NOP padding, 2 gun, 3/4 reset): 1 word only
                (setq addr (+ addr 4))
                (let* ((recv      (mem-read 32 (+ +ram+ (logand (+ addr 4) #x00FFFFFF)) :le))
                       (len-words (+ (logand h1 #xFF) 1))
                       (port      (ldb (byte 2 16) h1))
                       (mhdr      (mem-read 32 (+ +ram+ (logand (+ addr 8) #x00FFFFFF)) :le))
                       (cmd       (logand mhdr #xFF))
                       (dst       (ldb (byte 8 8) mhdr))
                       (src       (ldb (byte 8 16) mhdr)))
                  (declare (type u32 recv len-words port mhdr cmd dst src))

                  ;; Ports 0..3 Controllers (dst bit 5 = 0x20), Port 0 Sub 1 VMU (0x01), Port 0 Sub 2 Jump Pack (0x02)
                  (cond
                    ((/= (logand dst #x20) 0)
                     ;; Main port device: 0=Controller (Port A advertises VMU+Jump Pack), 1=Keyboard, 2=Mouse
                     (let* ((kind (aref *maple-port-kind* port))
                            (rsrc (if (and (= port 0) (= kind 0)) (logior dst #x03) dst))
                            (pin (if (= port 0) *maple-in* (host-hid-sample port))))
                       (declare (type u8 kind) (type u32 rsrc) (type u64 pin))
                       (cond
                         ((= cmd #x01)
                          (maple-write-u32 recv
                            (logior #x05 (ash src 8) (ash rsrc 16) (ash 28 24)))
                          (dotimes (i 27) (maple-write-u32 (+ recv 4 (* 4 i)) 0))
                          (cond
                            ((= kind 1) ; Keyboard (func 0x00000040 BE = #x40000000 LE)
                             (maple-write-u32 (+ recv 4)  #x40000000)
                             (maple-write-u32 (+ recv 8)  #x00000201) ; US 104-key
                             (maple-write-u32 (+ recv 20) #x000000FF)
                             (maple-write-u32 (+ recv 24) #x6279654B) ; "Keyb"
                             (maple-write-u32 (+ recv 28) #x6472616F)) ; "oard"
                            ((= kind 2) ; Mouse (func 0x00000200 BE = #x00020000 LE)
                             (maple-write-u32 (+ recv 4)  #x00020000)
                             (maple-write-u32 (+ recv 8)  #x000E0100) ; 3 buttons + 3 axes
                             (maple-write-u32 (+ recv 20) #x000000FF)
                             (maple-write-u32 (+ recv 24) #x73756F4D) ; "Mous"
                             (maple-write-u32 (+ recv 28) #x20202065)) ; "e   "
                            (t ; Standard Controller
                             (maple-write-u32 (+ recv 4)  #x01000000)
                             (maple-write-u32 (+ recv 8)  #xFE060F00)
                             (maple-write-u32 (+ recv 20) #x000000FF))))

                         ((or (= cmd #x03) (= cmd #x04))
                          ;; DeviceReset / DeviceKill -> ACK header only
                          (maple-write-u32 recv
                            (logior #x07 (ash src 8) (ash rsrc 16))))

                         ((= cmd #x09)
                          ;; MDCF_GetCondition
                          (cond
                            ((= kind 1) ; Keyboard: 3 words (func, mod|leds|k0|k1, k2|k3|k4|k5)
                             (maple-write-u32 recv
                               (logior #x08 (ash src 8) (ash rsrc 16) (ash 3 24)))
                             (maple-write-u32 (+ recv 4) #x40000000)
                             (maple-write-u32 (+ recv 8)
                               (logior (the u32 *maple-kbd-mod*)
                                       (ash (the u32 *maple-kbd-leds*) 8)
                                       (ash (the u32 (aref *maple-kbd-keys* 0)) 16)
                                       (ash (the u32 (aref *maple-kbd-keys* 1)) 24)))
                             (maple-write-u32 (+ recv 12)
                               (logior (the u32 (aref *maple-kbd-keys* 2))
                                       (ash (the u32 (aref *maple-kbd-keys* 3)) 8)
                                       (ash (the u32 (aref *maple-kbd-keys* 4)) 16)
                                       (ash (the u32 (aref *maple-kbd-keys* 5)) 24))))
                            ((= kind 2) ; Mouse: 5 words (func, buttons, dx|dy biased +0x200, dz|0x200, 0x200|0x200)
                             (let ((ax (wrap 32 (min 1023 (max 0 (+ 512 *maple-mouse-dx*)))))
                                   (ay (wrap 32 (min 1023 (max 0 (+ 512 *maple-mouse-dy*)))))
                                   (az (wrap 32 (min 1023 (max 0 (+ 512 *maple-mouse-dz*))))))
                               (declare (type u32 ax ay az))
                               (maple-write-u32 recv
                                 (logior #x08 (ash src 8) (ash rsrc 16) (ash 5 24)))
                               (maple-write-u32 (+ recv 4)  #x00020000)
                               (maple-write-u32 (+ recv 8)  (logior #xFFFFFF00 (the u32 *maple-mouse-btn*)))
                               (maple-write-u32 (+ recv 12) (logior ax (ash ay 16)))
                               (maple-write-u32 (+ recv 16) (logior az #x02000000))
                               (maple-write-u32 (+ recv 20) #x02000200)
                               (setq *maple-mouse-dx* 0 *maple-mouse-dy* 0 *maple-mouse-dz* 0)))
                            (t ; Controller
                             (maple-write-u32 recv
                               (logior #x08 (ash src 8) (ash rsrc 16) (ash 3 24)))
                             (maple-write-u32 (+ recv 4)  #x01000000)
                             (maple-write-u32 (+ recv 8)  (maple-pad-word0 pin))
                             (maple-write-u32 (+ recv 12) (maple-pad-word1 pin)))))

                         (t
                          ;; Unknown command -> MDRE_UnknownCmd
                          (maple-write-u32 recv #xFFFFFFFC)))))

                    ((and (= port 0) (= (logand dst #x1F) #x01))
                     ;; Port A Sub-device 1: 128 KiB VMU (Storage 0x02 + LCD 0x04 + Clock 0x08 = #x0E000000)
                     (let ((req-func (mem-read 32 (+ +ram+ (logand (+ addr 12) #x00FFFFFF)) :le))
                           (req-w2   (mem-read 32 (+ +ram+ (logand (+ addr 16) #x00FFFFFF)) :le)))
                       (declare (type u32 req-func req-w2))
                       (say 3 "dreamcast: VMU cmd=" (hex cmd 2) " dst=" (hex dst 2) " func=" (hex req-func 8) " w2=" (hex req-w2 8))
                       (cond
                         ((= cmd #x01)
                          ;; DeviceRequest -> 28-word VMU info (Storage + 48x32 LCD + Clock)
                          (maple-write-u32 recv
                            (logior #x05 (ash src 8) (ash dst 16) (ash 28 24)))
                          (maple-write-u32 (+ recv 4)  #x0E000000) ; Clock | LCD | Storage
                          (maple-write-u32 (+ recv 8)  #x7E7E3F40) ; Clock func_data (highest bit = func_data[0])
                          (maple-write-u32 (+ recv 12) #x00101F2F) ; LCD func_data (48x32 monochrome)
                          (maple-write-u32 (+ recv 16) #x00410F00) ; Storage func_data (1 part, 512B/blk, 4w/1r)
                          (dotimes (i 24)
                            (maple-write-u32 (+ recv 20 (* 4 i)) 0))
                          (maple-write-u32 (+ recv 20) #x000000FF)
                          ;; Product name "Visual Memory"
                          (maple-write-u32 (+ recv 24) #x75736956)
                          (maple-write-u32 (+ recv 28) #x4D206C61)
                          (maple-write-u32 (+ recv 32) #x726F6D65)
                          (maple-write-u32 (+ recv 36) #x20202079))

                         ((or (= cmd #x03) (= cmd #x04))
                          ;; DeviceReset / DeviceKill -> ACK
                          (maple-write-u32 recv
                            (logior #x07 (ash src 8) (ash dst 16))))

                         ((= cmd #x09)
                          ;; GetCondition -> Clock buttons/date or ACK
                          (maple-write-u32 recv
                            (logior #x08 (ash src 8) (ash dst 16) (ash 2 24)))
                          (maple-write-u32 (+ recv 4) req-func)
                          (maple-write-u32 (+ recv 8) #xFFFFFFFF))

                         ((= cmd #x0D)
                          ;; GetLastError / Block Sync -> persist completed storage block and reply ACK
                          (when (= req-func #x02000000)
                            (let ((blk (logand (logior (ash (ldb (byte 8 16) req-w2) 8)
                                                       (ldb (byte 8 24) req-w2))
                                               255)))
                              (declare (type u32 blk))
                              (vmu-flush-block blk)))
                          (maple-write-u32 recv
                            (logior #x07 (ash src 8) (ash dst 16))))

                         ((= cmd #x0A)
                          ;; GetMemoryInfo -> Storage geometry (7 words) or LCD geometry (2 words)
                          (if (= req-func #x04000000)
                              (progn
                                (maple-write-u32 recv
                                  (logior #x08 (ash src 8) (ash dst 16) (ash 2 24)))
                                (maple-write-u32 (+ recv 4) #x04000000)
                                (maple-write-u32 (+ recv 8) #x00101F2F))
                              (progn
                                (maple-write-u32 recv
                                  (logior #x08 (ash src 8) (ash dst 16) (ash 7 24)))
                                (maple-write-u32 (+ recv 4)  #x02000000)
                                (maple-write-u32 (+ recv 8)  #x000000FF) ; max_blk=255, min_blk=0
                                (maple-write-u32 (+ recv 12) #x00FE00FF) ; inf_pos=255, fat_pos=254
                                (maple-write-u32 (+ recv 16) #x00FD0001) ; fat_sz=1, dir_pos=253
                                (maple-write-u32 (+ recv 20) #x0000000D) ; dir_sz=13, icon_shape=0
                                (maple-write-u32 (+ recv 24) #x001F00C8) ; user_blks=200, extra_blks=31
                                (maple-write-u32 (+ recv 28) 0))))

                         ((= cmd #x0B)
                          ;; BlockRead -> Storage (130 words), LCD (50 words), or Clock (4 words)
                          (cond
                            ((= req-func #x04000000)
                             (maple-write-u32 recv
                               (logior #x08 (ash src 8) (ash dst 16) (ash 50 24)))
                             (maple-write-u32 (+ recv 4) req-func)
                             (maple-write-u32 (+ recv 8) req-w2)
                             (dotimes (i 48)
                               (maple-write-u32 (+ recv 12 (* i 4)) (aref *vmu-lcd* i))))
                            ((= req-func #x08000000)
                             ;; 1999-09-09 00:00:00 Thu
                             (maple-write-u32 recv
                               (logior #x08 (ash src 8) (ash dst 16) (ash 4 24)))
                             (maple-write-u32 (+ recv 4) req-func)
                             (maple-write-u32 (+ recv 8) req-w2)
                             (maple-write-u32 (+ recv 12) #x090907CF)
                             (maple-write-u32 (+ recv 16) #x04000000))
                            (t
                             (let* ((blk (logand (logior (ash (ldb (byte 8 16) req-w2) 8)
                                                         (ldb (byte 8 24) req-w2))
                                                 255))
                                    (woff (* blk 128)))
                               (declare (type u32 blk woff))
                               (maple-write-u32 recv
                                 (logior #x08 (ash src 8) (ash dst 16) (ash 130 24)))
                               (maple-write-u32 (+ recv 4) req-func)
                               (maple-write-u32 (+ recv 8) req-w2)
                               (dotimes (i 128)
                                 (maple-write-u32 (+ recv 12 (* i 4)) (aref *vmu-ram* (+ woff i))))))))

                         ((= cmd #x0C)
                          ;; BlockWrite -> Storage (32-word phase), LCD (48-word bitmap), or Clock
                          (cond
                            ((= req-func #x04000000)
                             (let ((nwords (if (> len-words 3) (min 48 (- len-words 3)) 0)))
                               (declare (type u32 nwords))
                               (dotimes (i nwords)
                                 (setf (aref *vmu-lcd* i)
                                       (mem-read 32 (+ +ram+ (logand (+ addr 20 (* i 4)) #x00FFFFFF)) :le)))))
                            ((= req-func #x02000000)
                             (let* ((phase (logand (ldb (byte 8 8) req-w2) 3))
                                    (blk (logand (logior (ash (ldb (byte 8 16) req-w2) 8)
                                                         (ldb (byte 8 24) req-w2))
                                                 255))
                                    (nwords (if (> len-words 3) (min 32 (- len-words 3)) 0))
                                    (woff (+ (* blk 128) (* phase 32))))
                               (declare (type u32 phase blk nwords woff))
                               (dotimes (i nwords)
                                 (setf (aref *vmu-ram* (+ woff i))
                                       (mem-read 32 (+ +ram+ (logand (+ addr 20 (* i 4)) #x00FFFFFF)) :le))))))
                          (maple-write-u32 recv
                            (logior #x07 (ash src 8) (ash dst 16))))

                         (t
                          (maple-write-u32 recv #xFFFFFFFC)))))

                    ((and (= port 0) (= (logand dst #x1F) #x02))
                     ;; Port A Sub-device 2: Puru Puru Pack / Jump Pack (func 0x00000100 BE = #x00010000 LE)
                     (let ((req-func (mem-read 32 (+ +ram+ (logand (+ addr 12) #x00FFFFFF)) :le))
                           (req-w2   (mem-read 32 (+ +ram+ (logand (+ addr 16) #x00FFFFFF)) :le)))
                       (declare (type u32 req-func req-w2))
                       (cond
                         ((= cmd #x01)
                          (maple-write-u32 recv
                            (logior #x05 (ash src 8) (ash dst 16) (ash 28 24)))
                          (maple-write-u32 (+ recv 4)  #x00010000) ; Vibration
                          (maple-write-u32 (+ recv 8)  #x01010000) ; 1 source, 1 wave
                          (maple-write-u32 (+ recv 12) 0)
                          (maple-write-u32 (+ recv 16) 0)
                          (dotimes (i 24)
                            (maple-write-u32 (+ recv 20 (* 4 i)) 0))
                          (maple-write-u32 (+ recv 20) #x000000FF)
                          ;; Product name "Puru Puru Pack"
                          (maple-write-u32 (+ recv 24) #x75727550)
                          (maple-write-u32 (+ recv 28) #x72755020)
                          (maple-write-u32 (+ recv 32) #x61502075)
                          (maple-write-u32 (+ recv 36) #x20206B63))

                         ((or (= cmd #x03) (= cmd #x04) (= cmd #x0D))
                          (maple-write-u32 recv
                            (logior #x07 (ash src 8) (ash dst 16))))

                         ((= cmd #x0A)
                          (maple-write-u32 recv
                            (logior #x08 (ash src 8) (ash dst 16) (ash 2 24)))
                          (maple-write-u32 (+ recv 4) #x00010000)
                          (maple-write-u32 (+ recv 8) #x00000110))

                         ((= cmd #x09)
                          (maple-write-u32 recv
                            (logior #x08 (ash src 8) (ash dst 16) (ash 2 24)))
                          (maple-write-u32 (+ recv 4) req-func)
                          (maple-write-u32 (+ recv 8) *rumble-cfg*))

                         ((= cmd #x0E)
                          ;; SetCondition -> store vibration pulse config and ACK
                          (setq *rumble-cfg* req-w2)
                          (maple-write-u32 recv
                            (logior #x07 (ash src 8) (ash dst 16))))

                         (t
                          (maple-write-u32 recv #xFFFFFFFC)))))

                    (t
                     ;; Unconnected port -> no response
                     (maple-write-u32 recv #xFFFFFFFF)))

                  ;; Advance to next descriptor
                  (setq addr (+ addr 8 (* len-words 4)))))

            ;; Stop after the LAST descriptor
            (when (= last 1)
              (setq done 1)))))

      ;; Signal completion
      (setq *sb-mdst* 0)
      (holly-raise-nrm +ist-maple-dma+)))
  nil)
