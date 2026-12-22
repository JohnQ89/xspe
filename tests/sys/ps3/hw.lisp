;;;; hw.lisp - the PS3's lle hardware on hand-made cases: syscon, the NOR flash, the Cell's registers, the SPEs.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Each case drives a unit through the physical map (PHYS-READ and
;;;; PHYS-WRITE, as the PPU does) and prints what the unit's description
;;;; says should be there. No firmware is used: the syscon packets, the ROS
;;;; payload and the SELF headers are made here. tests/golden/ps3_hw.out
;;;; holds the output; each line was checked against the source the unit
;;;; cites (src/sys/ps3/hw/*.lisp).

(in-package :sys.ps3.hw)

(defun out (what &rest vs)
  "WHAT, then each of VS in hexadecimal (a list's elements one by one)"
  (format t "~A:" what)
  (dolist (v vs) (if (listp v) (dolist (x v) (format t " ~2,'0X" x)) (format t " ~X" v)))
  (terpri))

;;; ---- syscon: a packet as LV0's send path builds it, and the reply read back

(defparameter *tc* 0)

(defun sc-call (service body &optional (channel 0))
  "BODY (a list of bytes) sent to SERVICE on CHANNEL through the Cell's page and the doorbell -> the reply's body,
   or :none"
  (let* ((d +sc-d+) (n (length body)) (end (+ 16 (* 4 (ceiling n 4)))) (sum 0))
    (dotimes (i (+ end 4)) (phys-write (+ d i) 1 0))
    (phys-write (+ d 8) 4 channel)
    (phys-write d 1 service) (phys-write (+ d 1) 1 1) (phys-write (+ d 2) 2 #x0042)
    (dotimes (i 6) (setq sum (+ sum (phys-read (+ d i) 1))))
    (phys-write (+ d 6) 2 (logior #x8000 (logand sum #xFFFF)))
    (phys-write (+ d 12) 2 n) (phys-write (+ d 14) 2 n)
    (loop for b in body for i from 16 do (phys-write (+ d i) 1 b))
    (setq sum 0)
    (dotimes (i end) (setq sum (+ sum (phys-read (+ d i) 1))))
    (phys-write (+ d end 2) 2 (logand (- #x10000 (logand sum #xFFFF)) #xFFFF))
    (setq *tc* (logand (+ *tc* 1) #xFFFF))
    (let ((before (phys-read (+ +sc-c+ #xFF2) 2)))
      (phys-write (+ d #xFF0) 4 (logior (ash *tc* 16) *tc*))
      (phys-write +sc-ring+ 4 1)
      (if (= before (phys-read (+ +sc-c+ #xFF2) 2))
          :none
          (let* ((c +sc-c+) (len (phys-read (+ c 12) 2)) (rend (+ 16 (* 4 (ceiling len 4)))) (rsum 0))
            (dotimes (i rend) (setq rsum (+ rsum (phys-read (+ c i) 1))))
            (unless (and (= (phys-read c 1) service) (= (phys-read (+ c 2) 2) #x0042)
                         (= (phys-read (+ c 6) 2)
                            (logior #x8000 (loop for i from 0 below 6 sum (phys-read (+ c i) 1))))
                         (= (phys-read (+ c rend 2) 2) (logand (- #x10000 (logand rsum #xFFFF)) #xFFFF)))
              (format t "reply to ~X: a bad header or sum~%" service))
            (loop for i from 0 below len collect (phys-read (+ c 16 i) 1)))))))

(defun syscon-cases ()
  (out "SERV_VERS 12: the protocol version" (sc-call #x18 '(1 #x12)))
  (out "SERV_VERS 14: NVS's version" (sc-call #x18 '(1 #x14)))
  (out "SETCFG 03 10: the reference clock (400 MHz)" (sc-call #x12 '(3 #x10)))
  (out "SETCFG 03 00: the multiplier's index" (sc-call #x12 '(3 0)))
  (out "SETCFG 20 10: the platform ID" (sc-call #x12 '(#x20 #x10)))
  (out "NVS block 0, offset 8, 4 bytes (erased)" (sc-call #x14 '(#x20 0 8 4)))
  (out "NVS block 2, offset 0x12, 2 bytes (0x48C13 is sys.flash.ext, 0)" (sc-call #x14 '(#x20 2 #x12 2)))
  (out "NVS block FF, offset 0, 1 byte (sys.boot.gos)" (sc-call #x14 '(#x20 #xFF 0 1)))
  (format t "NVS block 4, which is not there: ~A~%" (sc-call #x14 '(#x20 4 0 1)))
  (out "NVS write: block 1, offset 4, 2 bytes" (sc-call #x14 '(#x10 1 4 2 #x12 #x34)))
  (out "NVS read back: block 1, offset 3, 4 bytes" (sc-call #x14 '(#x20 1 3 4)))
  (format t "NVS write with a count its body does not hold: ~A~%" (sc-call #x14 '(#x10 1 4 3 #x12 #x34)))
  (out "SYSPM 12: the wake source set" (sc-call #x13 '(#x12 0 0 0 #x12 #x34 #x56 #x78)))
  (out "SYSPM 10: the wake source read" (sc-call #x13 '(#x10)))
  (out "SYSPM 33: status 0, the value 0 (our choice)" (sc-call #x13 (quote (#x33))))
  (out "SERV_VERS 12 on channel 3 (LV1's /dev/sc3): the body, the reply's channel" (sc-call #x18 '(1 #x12) 3)
       (phys-read (+ +sc-c+ 8) 4))
  ;; a packet whose body sum is wrong is refused: no reply
  (let ((before (phys-read (+ +sc-c+ #xFF2) 2)))
    (phys-write (+ +sc-d+ 19) 1 #x77)
    (setq *tc* (logand (+ *tc* 1) #xFFFF))
    (phys-write (+ +sc-d+ #xFF0) 4 (logior (ash *tc* 16) *tc*))
    (phys-write +sc-ring+ 4 1)
    (out "a bad body sum: syscon's send count before and after" before (phys-read (+ +sc-c+ #xFF2) 2)))
  ;; the interrupt (LV1's handler): +E004 bit 1 while a reply waits, source 14 while +E000 bit 1 enables it
  (out "+E004 with replies the Cell has not taken (bits 0, 1); source 14's input" (phys-read +sc-attn+ 4)
       (ldb (byte 1 14) *sbpic-in*))
  (phys-write +sc-ie+ 4 2)
  (out "+E000 written 2: read back, source 14's input" (phys-read +sc-ie+ 4) (ldb (byte 1 14) *sbpic-in*))
  (phys-write (+ +sc-d+ #xFF4) 4 (phys-read (+ +sc-c+ #xFF0) 4))
  (out "the Cell's taken count caught up: +E004, source 14's input" (phys-read +sc-attn+ 4)
       (ldb (byte 1 14) *sbpic-in*))
  (phys-write +sc-ie+ 4 0))

;;; ---- the NOR flash: its commands, and the image built from a made ROS payload

(defun fw (word v) (phys-write (+ +flash-pa+ (* 2 word)) 2 v))
(defun fr (word) (phys-read (+ +flash-pa+ (* 2 word)) 2))
(defun fb (off size) (phys-read (+ +flash-pa+ off) size))

(defun flash-cases ()
  (setq *flash* (stage-alloc +flash-size+))
  (let ((ros (stage-alloc +ros-body+)))
    (dotimes (i 64) (mem-write 8 (+ ros i) (logand (+ i #x40) #xFF)))
    (flash-build ros))
  (out "the image: words 0 to 3 at 0x14 and 0x1C" (fb #x14 4) (fb #x1C 4) (fb #x2C 4))
  (out "the flash format at 0x200" (fb #x200 4) (fb #x204 4) (fb #x208 4))
  (out "the region table: version, count, length" (fb #x400 4) (fb #x404 4) (fb #x408 8))
  (out "region 8 (ros0): offset from 0x400, length" (fb (+ #x410 (* 48 8)) 8) (fb (+ #x418 (* 48 8)) 8))
  (out "ros0's header and its first payload bytes" (fb #xC0000 8) (fb #xC0008 8) (fb #xC0010 4))
  (out "ros1's header and its first payload bytes" (fb #x7C0000 8) (fb #x7C0008 8) (fb #x7C0010 4))
  (out "asecure_loader: version, count, length; metldr.2's offset, length, name" (fb #x800 4) (fb #x804 4)
       (fb #x808 8) (fb #x810 8) (fb #x818 8) (fb #x820 8))
  (out "eEID: count, length; EID0's offset and length; EID5's number" (fb #x2F000 4) (fb #x2F004 4)
       (fb #x2F010 4) (fb #x2F014 4) (fb (+ #x2F010 (* 16 5) 8) 8))
  (out "an erased region (cvtrm)" (fb #xEC0000 8))
  (out "the second region's header (0xF00000)" (fb #xF00014 4) (fb #xF0001C 4) (fb #xF000C0 8))
  ;; the CFI query (98 at 55) and its exit (F0)
  (fw #x55 #x98)
  (out "CFI: Q R Y, the command set, the size (2^N bytes)" (fr #x10) (fr #x11) (fr #x12) (fr #x13) (fr #x27))
  (fw 0 #xF0)
  (out "after F0: the array again" (fb #x14 4))
  ;; autoselect: AA at 555, 55 at 2AA, 90 at 555
  (fw #x555 #xAA) (fw #x2AA #x55) (fw #x555 #x90)
  (out "autoselect: maker, device, device 2, device 3" (fr 0) (fr 1) (fr #xE) (fr #xF))
  (fw 0 #xF0)
  ;; a program command is not described: named, and the chip back to the array
  (fw #x555 #xAA) (fw #x2AA #x55) (fw #x555 #xA0)
  (out "after a program command: the array, unchanged" (fb #x14 4)))

;;; ---- the Cell's own registers

(defun be-cases ()
  (let ((b +be-base+))
    (out "spe_available, MIC_Mem_Cfg_0, MIC_Mnt_Cfg" (phys-read (+ b #x509C38) 4) (phys-read (+ b #x50A0C8) 8)
         (phys-read (+ b #x50A210) 8))
    (let ((n *unassigned*))
      (phys-write (+ b #x509C38) 4 0)
      (out "a write to spe_available: refused and named, the value kept" (- *unassigned* n)
           (phys-read (+ b #x509C38) 4)))
    (phys-write (+ b #x510908) 8 #x0020000012345679)
    (out "IOC_IOPT_CacheInvd after a write with B: B reads 0" (phys-read (+ b #x510908) 8))
    (phys-write (+ b #x50A210) 8 #xFFFFFFFFFFFFFFFF)
    (out "MIC_Mnt_Cfg: the bits not implemented read 0" (phys-read (+ b #x50A210) 8))
    (let ((n *unassigned*))
      (phys-read (+ b #x509C38) 8)
      (out "spe_available read at the wrong width: named" (- *unassigned* n)))))

;;; ---- the SPEs: proxy DMA, mailboxes, MFC_CNTL, the isolation boundary

(defun spe-ps (n off) (+ +be-base+ (* n #x80000) #x40000 off))
(defun spe-p2 (n off) (+ +be-base+ (* n #x80000) #x60000 off))
(defun spe-p1 (n off) (+ +p1-base+ (* n #x2000) off))

(defun proxy (n cmd lsa ea size)
  (phys-write (spe-ps n #x3004) 4 lsa)
  (phys-write (spe-ps n #x3008) 8 ea)
  (phys-write (spe-ps n #x3010) 4 (logior (ash size 16) 5))
  (phys-write (spe-ps n #x3014) 4 cmd)
  (phys-read (spe-ps n #x3014) 4))

(defun self-at (ea auth)
  "a SELF header at EA whose application information (at 0x70) names AUTH"
  (phys-write ea 4 #x53434500) (phys-write (+ ea #x28) 8 #x70) (phys-write (+ ea #x70) 8 auth))

;; a profile made here (no firmware): an SCE header of type 4, the metadata info at 0x60, the metadata header,
;; one section at 0x180 of 32 bytes and its key and IV; the section, the metadata and the info are encrypted as
;; spp.lisp reads them, with a test key pair. The plain section is the bytes 0x50 to 0x6F.
(defparameter *test-erk* (loop for i below 32 collect (logand (+ #x11 (* 7 i)) #xFF)))
(defparameter *test-riv* (loop for i below 16 collect (logand (+ #x21 (* 5 i)) #xFF)))

(defun spp-make (buf)
  (let ((p (stage-alloc #x200)) (k (stage-alloc 48)))
    (dotimes (i #x200) (mem-write 8 (+ p i) 0))
    (mem-write 32 p #x53434500) (mem-write 32 (+ p 4) 2) (mem-write 16 (+ p 10) 4)
    (mem-write 32 (+ p 12) #x40) (mem-write 64 (+ p 16) #x120) (mem-write 64 (+ p 24) #xE0)
    ;; the info: key 0xA0.., IV 0xB0.. (their padding zero)
    (dotimes (i 16) (mem-write 8 (+ p #x60 i) (+ #xA0 i)) (mem-write 8 (+ p #x80 i) (+ #xB0 i)))
    ;; the metadata header: 1 section, 2 keys; the section: 0x180, 0x20, encrypted 3, keys 0 and 1, not compressed
    (mem-write 32 (+ p #xA0 12) 1) (mem-write 32 (+ p #xA0 16) 2)
    (mem-write 64 (+ p #xC0) #x180) (mem-write 64 (+ p #xC8) #x20)
    (mem-write 32 (+ p #xE0) 3) (mem-write 32 (+ p #xE4) 0) (mem-write 32 (+ p #xE8) 1) (mem-write 32 (+ p #xEC) 1)
    (dotimes (i 16) (mem-write 8 (+ p #xF0 i) (+ #xC0 i)) (mem-write 8 (+ p #x100 i) (+ #xD0 i)))
    (dotimes (i 32) (mem-write 8 (+ p #x180 i) (+ #x50 i)))
    ;; encrypt: the section, then the metadata, then the info
    (aes-set-key (+ p #xF0) 128) (aes-set-iv (+ p #x100)) (aes-ctr (+ p #x180) #x20)
    (aes-set-key (+ p #x60) 128) (aes-set-iv (+ p #x80)) (aes-ctr (+ p #xA0) (- #x120 #xA0))
    (dotimes (i 32) (mem-write 8 (+ k i) (nth i *test-erk*)))
    (dotimes (i 16) (mem-write 8 (+ k 32 i) (nth i *test-riv*)))
    (aes-set-key k 256) (aes-set-iv (+ k 32)) (aes-cbc-encrypt (+ p #x60) 64)
    (dotimes (i #x200) (phys-write (+ buf i) 1 (mem-read 8 (+ p i))))))

(defun spp-test-keys (on)
  (setq *spp-key* on)
  (dotimes (i 32) (setf (aref *spp-erk* i) (if (= on 1) (nth i *test-erk*) 0)))
  (dotimes (i 16) (setf (aref *spp-riv* i) (if (= on 1) (nth i *test-riv*) 0))))

(defun spe-cases ()
  (out "SPU_Mbox_Stat at reset (four free inbound entries)" (phys-read (spe-ps 2 #x4014) 4))
  ;; get: 16 bytes of XDR into the LS; put: back to another place
  (dotimes (i 16) (phys-write (+ #x100000 i) 1 (+ #xA0 i)))
  (out "get: MFC_CMDStatus, then the LS at 0x200 through its MMIO view"
       (proxy 2 #x40 #x200 #x100000 16) (phys-read (+ +be-base+ (* 2 #x80000) #x200) 8)
       (phys-read (+ +be-base+ (* 2 #x80000) #x208) 8))
  (proxy 2 #x20 #x200 #x100100 16)
  (out "put: the 16 bytes at 0x100100" (phys-read #x100100 8) (phys-read #x100108 8))
  (phys-write (spe-ps 2 #x321C) 4 #x20)
  (out "MFC_QStatus, the proxy tag status for mask 0x20" (phys-read (spe-ps 2 #x3104) 4) (phys-read (spe-ps 2 #x322C) 4))
  (phys-write (spe-ps 2 #x400C) 4 #x11) (phys-write (spe-ps 2 #x400C) 4 #x22)
  (out "two inbound writes: SPU_Mbox_Stat" (phys-read (spe-ps 2 #x4014) 4))
  ;; MFC_CNTL: suspend, then purge, then normal
  (phys-write (spe-p2 2 #x3000) 8 1)
  (out "MFC_CNTL after Sc: Ss 11, Q 1" (phys-read (spe-p2 2 #x3000) 8))
  (phys-write (spe-p2 2 #x3000) 8 #x8000)
  (out "after Pc (Sc 0): Ps 11, Ss 00" (phys-read (spe-p2 2 #x3000) 8))
  (phys-write (spe-p2 2 #x3000) 8 #x10)
  (out "after Sm alone: Ss kept, Ps 00" (phys-read (spe-p2 2 #x3000) 8))
  ;; a run of the LS's code is named, and the SPU stays stopped
  (phys-write (spe-ps 2 #x401C) 4 1)
  (out "a run request: SPU_Status" (phys-read (spe-ps 2 #x4024) 4))
  ;; isolation: a load without SPU_PrivCntl[Le] is ignored
  (let ((n 3))
    (self-at #x200000 +auth-lv1ldr+)
    (self-at #x300000 #x1FF0000003000001)
    (phys-write (spe-ps n #x400C) 4 0) (phys-write (spe-ps n #x400C) 4 #x200000)
    (phys-write (spe-ps n #x401C) 4 3)
    (out "a load request without Le: SPU_Status, the inbound count" (phys-read (spe-ps n #x4024) 4)
         (- 4 (ldb (byte 3 8) (phys-read (spe-ps n #x4014) 4))))
    (phys-write (spe-p2 n #x4040) 8 4)
    (phys-write (spe-ps n #x401C) 4 3)
    (out "with Le: SPU_Status (IS, R), SPU_Mbox_Stat (I, P), INT_Stat_class2" (phys-read (spe-ps n #x4024) 4)
         (phys-read (spe-ps n #x4014) 4) (phys-read (spe-p1 n #x150) 8))
    (out "the loader's request: SPU_Out_Mbox, SPU_Out_Intr_Mbox, then SPU_Mbox_Stat"
         (phys-read (spe-ps n #x4004) 4) (phys-read (spe-p2 n #x4004) 4) (phys-read (spe-ps n #x4014) 4))
    (phys-write (spe-p1 n #x150) 8 1)
    (out "INT_Stat_class2 after a 1 written to bit 63" (phys-read (spe-p1 n #x150) 8))
    ;; the arguments name an image that is not LV1: refused, the SPU stays running
    (phys-write (+ +be-base+ (* n #x80000) #x3E800) 8 #x300000)
    (phys-write (+ +be-base+ (* n #x80000) #x3E000) 8 #xFF00000000)
    (out "an image that is not LV1: SPU_Status" (phys-read (spe-ps n #x4024) 4))
    ;; the stop LV0 takes as success (the work of placing LV1 needs --lv1: the runs check it), then the exit
    (isolate-stop n +stop-done+)
    (out "stop 10: SPU_Status, INT_Stat_class2" (phys-read (spe-ps n #x4024) 4) (phys-read (spe-p1 n #x150) 8))
    (phys-write (spe-ps n #x401C) 4 0)
    (phys-write (spe-ps n #x401C) 4 2)
    (out "the exit: SPU_Status (P, code 0, IS 0), the LS's open area cleared" (phys-read (spe-ps n #x4024) 4)
         (phys-read (+ +be-base+ (* n #x80000) #x3E800) 8))
    (phys-write (spe-ps n #x401C) 4 2)
    (out "an exit outside isolation: SPU_Status unchanged" (phys-read (spe-ps n #x4024) 4))
    ;; ss_init's request to lv2ldr: the program revoke list (+72 = 4). The stop comes +ISO-TIME+ ticks after the
    ;; write that starts the work, from the run loop's isolate-tick
    (self-at #x200000 +auth-lv2ldr+)
    (phys-write (spe-ps n #x400C) 4 0) (phys-write (spe-ps n #x400C) 4 #x200000)
    (phys-write (spe-ps n #x401C) 4 3)
    (phys-write (spe-p1 n #x150) 8 (phys-read (spe-p1 n #x150) 8))
    (phys-write (+ +be-base+ (* n #x80000) #x3E800) 8 #xA0001400)
    (phys-write (+ +be-base+ (* n #x80000) #x3E848) 8 4)
    (phys-write (+ +be-base+ (* n #x80000) #x3E000) 8 #xFF00000000)
    (out "lv2ldr's revoke list work started: SPU_Status (IS, R: no stop yet)" (phys-read (spe-ps n #x4024) 4))
    (setq *ticks* (+ *ticks* +iso-time+ -1)) (isolate-tick)
    (out "one tick before its time: SPU_Status (IS, R)" (phys-read (spe-ps n #x4024) 4))
    (setq *ticks* (+ *ticks* 1)) (isolate-tick)
    (out "at its time: SPU_Status (stop 11: 000B0082), INT_Stat_class2 (2: the stop)" (phys-read (spe-ps n #x4024) 4)
         (phys-read (spe-p1 n #x150) 8))
    (phys-write (spe-ps n #x401C) 4 0)
    (phys-write (spe-ps n #x401C) 4 2)
    ;; another lv2ldr request is named and refused: no stop
    (phys-write (spe-ps n #x400C) 4 0) (phys-write (spe-ps n #x400C) 4 #x200000)
    (phys-write (spe-ps n #x401C) 4 3)
    (phys-write (+ +be-base+ (* n #x80000) #x3E848) 8 7)
    (phys-write (+ +be-base+ (* n #x80000) #x3E000) 8 #xFF00000000)
    (setq *ticks* (+ *ticks* +iso-time+)) (isolate-tick)
    (out "lv2ldr's request 7: SPU_Status (IS, R)" (phys-read (spe-ps n #x4024) 4))
    (phys-write (spe-ps n #x401C) 4 0)
    (phys-write (spe-ps n #x401C) 4 2)))

;;; ---- the MFC's translation (spe.lisp): the SLB, MFC_SDR's page table, a fault and its restart

(defun mfc-cases ()
  (let ((n 4))
    ;; the page table at real x'100000' (HTABSIZE 0): VSID x'123', the page EA x'A0000000' at real x'300000',
    ;; PP 2 (read and write for both keys). Its PTEG is HTABORG | (hash & x'7FF') << 7, the hash the VSID.
    (phys-write (+ #x100000 (* #x123 #x80)) 8 (logior (ash (ash #x123 5) 7) 1))
    (phys-write (+ #x100000 (* #x123 #x80) 8) 8 (logior #x300000 2))
    (phys-write #x300010 8 #x1122334455667788)
    (phys-write (spe-p1 n #x0) 8 #x10)                      ; MFC_SR1[R]
    (phys-write (spe-p1 n #x400) 8 #x100000)                ; MFC_SDR
    ;; a get with no SLB entry: the segment fault, nothing moved
    (phys-write (spe-ps n #x3004) 4 #x100) (phys-write (spe-ps n #x3008) 8 #xA0000010)
    (phys-write (spe-ps n #x3010) 4 #x00080000) (phys-write (spe-ps n #x3014) 4 #x40)
    (out "a get with no SLB entry: INT_Stat_class1 (SF), MFC_DAR, the LS" (phys-read (spe-p1 n #x148) 8)
         (phys-read (spe-p1 n #x620) 8) (ls-read n #x100 8))
    ;; the SLB entry (index, VSID, ESID with V), the fault's bit reset, and MFC_CNTL R: the get is done
    (phys-write (spe-p2 n #x1108) 8 0)
    (phys-write (spe-p2 n #x1118) 8 (ash #x123 12))
    (phys-write (spe-p2 n #x1110) 8 (logior #xA0000000 #x8000000))
    (phys-write (spe-p1 n #x148) 8 1)
    (phys-write (spe-p2 n #x3000) 8 #x100000000)
    (out "after the SLB entry and MFC_CNTL R: the LS, INT_Stat_class1, the PTE's R and C" (ls-read n #x100 8)
         (phys-read (spe-p1 n #x148) 8) (ldb (byte 2 7) (phys-read (+ #x100000 (* #x123 #x80) 8) 8)))
    ;; a put to the next page, which has no PTE: the mapping fault, MFC_DSISR M and S
    (phys-write (spe-ps n #x3008) 8 #xA0001000) (phys-write (spe-ps n #x3014) 4 #x20)
    (out "a put with no PTE: INT_Stat_class1 (MF), MFC_DSISR (M, S), MFC_DAR" (phys-read (spe-p1 n #x148) 8)
         (phys-read (spe-p1 n #x610) 8) (phys-read (spe-p1 n #x620) 8))
    ;; a put through the PTE: the C bit set
    (phys-write (spe-ps n #x3008) 8 #xA0000020) (phys-write (spe-ps n #x3014) 4 #x20)
    (out "a put through the PTE: the bytes at real x'300020', the PTE's R and C" (phys-read #x300020 8)
         (ldb (byte 2 7) (phys-read (+ #x100000 (* #x123 #x80) 8) 8)))
    (phys-write (spe-p1 n #x0) 8 0)))

;;; ---- appldr and its modules (appldr.lisp): sc_iso's load, message 2, run, ready message and get_property;
;;; spp_verifier's stop

(defun sciso-cases ()
  (let ((n 5) (buf #x220000))
    (self-at #x200000 +auth-appldr+)
    (self-at #x210000 +auth-sciso+)
    (phys-write (spe-p2 n #x4040) 8 4)
    (phys-write (spe-ps n #x400C) 4 0) (phys-write (spe-ps n #x400C) 4 #x200000)
    (phys-write (spe-ps n #x401C) 4 3)
    (phys-read (spe-ps n #x4004) 4) (phys-read (spe-p2 n #x4004) 4)
    (phys-write (spe-p1 n #x150) 8 (phys-read (spe-p1 n #x150) 8))
    (phys-write (+ +be-base+ (* n #x80000) #x3E810) 8 #x210000)
    (phys-write (+ +be-base+ (* n #x80000) #x3E818) 8 buf)
    (phys-write (+ +be-base+ (* n #x80000) #x3E820) 8 #x270)
    (phys-write (+ +be-base+ (* n #x80000) #x3E848) 8 3)
    (phys-write (+ +be-base+ (* n #x80000) #x3E000) 8 #xFF00000000)
    (out "appldr's module request: SPU_Mbox_Stat (nothing yet)" (phys-read (spe-ps n #x4014) 4))
    (setq *ticks* (+ *ticks* +iso-time+)) (isolate-tick)
    (out "its time: SPU_Out_Mbox, SPU_Out_Intr_Mbox (2: loaded), INT_Stat_class2" (phys-read (spe-ps n #x4004) 4)
         (phys-read (spe-p2 n #x4004) 4) (phys-read (spe-p1 n #x150) 8))
    (phys-write (spe-p1 n #x150) 8 1)
    (setq *ticks* (+ *ticks* +iso-time+)) (isolate-tick)
    (out "no run request yet: SPU_Mbox_Stat" (phys-read (spe-ps n #x4014) 4))
    (phys-write (spe-ps n #x401C) 4 1)
    (setq *ticks* (+ *ticks* +iso-time+)) (isolate-tick)
    (out "after LV1's run request: SPU_Out_Intr_Mbox (80: ready), INT_Stat_class2" (phys-read (spe-p2 n #x4004) 4)
         (phys-read (spe-p1 n #x150) 8))
    (phys-write (spe-p1 n #x150) 8 1)
    ;; get_property: the header {1, 1, xFF, 0}, the mailbox message 1
    (phys-write buf 4 1) (phys-write (+ buf 4) 4 1) (phys-write (+ buf 8) 4 #xFF) (phys-write (+ buf 12) 4 0)
    (phys-write (+ buf 16) 8 #xFFFFFFFFFFFFFFFF)
    (phys-write (spe-ps n #x400C) 4 1)
    (setq *ticks* (+ *ticks* +iso-time+)) (isolate-tick)
    (out "get_property: SPU_Status (stop x'100', IS, P), the result header (2, 82, FF, 10), the property"
         (phys-read (spe-ps n #x4024) 4) (phys-read buf 4) (phys-read (+ buf 4) 4) (phys-read (+ buf 8) 4)
         (phys-read (+ buf 12) 4) (phys-read (+ buf 16) 8))
    (phys-write (spe-ps n #x401C) 4 0) (phys-write (spe-ps n #x401C) 4 2)
    (out "the exit: SPU_Status" (phys-read (spe-ps n #x4024) 4))
    ;; spp_verifier: loaded, run: the profile decrypted with the key pair, and its stop of success; then without
    ;; keys: the profile kept, and the stop 0x10
    (dolist (keys '(1 0))
      (spp-test-keys keys)
      (spp-make #x230000)
      (self-at #x210000 +auth-sppver+)
      (phys-write (spe-ps n #x400C) 4 0) (phys-write (spe-ps n #x400C) 4 #x200000)
      (phys-write (spe-ps n #x401C) 4 3)
      (phys-read (spe-ps n #x4004) 4) (phys-read (spe-p2 n #x4004) 4)
      (phys-write (+ +be-base+ (* n #x80000) #x3E810) 8 #x210000)
      (phys-write (+ +be-base+ (* n #x80000) #x3E818) 8 #x230000)
      (phys-write (+ +be-base+ (* n #x80000) #x3E820) 8 #x200)
      (phys-write (+ +be-base+ (* n #x80000) #x3E848) 8 3)
      (phys-write (+ +be-base+ (* n #x80000) #x3E000) 8 #xFF00000000)
      (setq *ticks* (+ *ticks* +iso-time+)) (isolate-tick)
      (out "spp_verifier loaded: SPU_Out_Intr_Mbox, SPU_Status (IS, R)" (phys-read (spe-p2 n #x4004) 4)
           (phys-read (spe-ps n #x4024) 4))
      (phys-write (spe-ps n #x401C) 4 1)
      (setq *ticks* (+ *ticks* +iso-time+)) (isolate-tick)
      (out (if (= keys 1)
               "spp_verifier run: SPU_Status (stop x'100', IS, P), the section (50.. 6F), the header kept"
               "spp_verifier without keys: SPU_Status (stop x'10', IS, P), the section (still encrypted), the header")
           (phys-read (spe-ps n #x4024) 4) (phys-read #x230180 8) (phys-read #x230198 8) (phys-read #x230000 8)
           (phys-read #x230060 8))
      (phys-write (spe-ps n #x401C) 4 0) (phys-write (spe-ps n #x401C) 4 2))
    (spp-test-keys 0)
    ;; another module is named and refused: it stays running
    (self-at #x210000 #x1070000025000001)
    (phys-write (spe-ps n #x400C) 4 0) (phys-write (spe-ps n #x400C) 4 #x200000)
    (phys-write (spe-ps n #x401C) 4 3)
    (phys-write (+ +be-base+ (* n #x80000) #x3E810) 8 #x210000)
    (phys-write (+ +be-base+ (* n #x80000) #x3E848) 8 3)
    (phys-write (+ +be-base+ (* n #x80000) #x3E000) 8 #xFF00000000)
    (setq *ticks* (+ *ticks* +iso-time+)) (isolate-tick)
    (out "another module: SPU_Status (IS, R)" (phys-read (spe-ps n #x4024) 4))
    (phys-write (spe-ps n #x401C) 4 0) (phys-write (spe-ps n #x401C) 4 2)))

;;; ---- the IIC: its ports, the threads' signal, an MFC's packet, IIC_IS

(defun iic (off) (+ +be-base+ #x508000 off))

(defun iic-cases ()
  (phys-write (iic #x410) 8 #x50)
  (phys-write (iic #x410) 8 #x50)
  (out "IGP0 priority 5 (twice: merged): IPP0, the signal with CPL 0" (phys-read (iic #x400) 8) (iic-signal 0))
  (phys-write (iic #x418) 8 #xFF)
  (out "CPL0 written FF (bits 56:60 kept): CPL0, the signal" (phys-read (iic #x418) 8) (iic-signal 0))
  (out "a destructive read: IPP0, then CPL0, the signal, IPP0" (phys-read (iic #x408) 8) (phys-read (iic #x418) 8)
       (iic-signal 0) (phys-read (iic #x400) 8))
  ;; SPE 1's class 2 mailbox interrupt, routed to thread 1 at priority 3
  (phys-write (spe-p1 1 #x110) 8 1)
  (phys-write (spe-p1 1 #x180) 8 #x300F0000)
  (phys-write (iic #x438) 8 #xF8)
  (mfc-int-raise 1 2 1)
  (out "SPE 1's mailbox interrupt: INT_Stat_class2, IPP1, the signal" (phys-read (spe-p1 1 #x150) 8)
       (phys-read (iic #x420) 8) (iic-signal 1))
  (mfc-int-raise 1 2 1)
  (out "the same bit again: no packet, nothing lost" *iic-lost*)
  (phys-write (spe-p1 1 #x150) 8 1)
  (mfc-int-raise 1 2 1)
  (out "CBEHB 9.6.4.3 after the bit is reset, a packet whose entry is full: retried, held, none lost" *iic-nheld*
       *iic-lost*)
  (out "9.6.2.3 IPP1 taken, then the reissue: the held packet pending again, nothing held, one reissue"
       (phys-read (iic #x428) 8) (phys-read (iic #x420) 8) *iic-nheld* *iic-reissues*)
  (out "IPP1 taken again: no retry since, no reissue" (phys-read (iic #x428) 8) (phys-read (iic #x420) 8)
       *iic-reissues*)
  (mfc-int-raise 2 2 2)
  (out "a masked bit: INT_Stat_class2 of SPE 2, IPP1" (phys-read (spe-p1 2 #x150) 8) (phys-read (iic #x420) 8))
  ;; IIC_IS routed by IIC_IR to thread 0 at priority 2
  (phys-write (iic #x440) 8 #xFFFFFFFFFFFF20EE)
  (out "IIC_IR (bits 48:51, 56:63 kept)" (phys-read (iic #x440) 8))
  (phys-write (iic #x440) 8 #x200E)
  (iic-is-set 4)
  (out "ATI in IIC_IS: IIC_IS, IPP0" (phys-read (iic #x448) 8) (phys-read (iic #x400) 8))
  (phys-write (iic #x448) 8 0)
  (out "0 written to IIC_IS: no effect" (phys-read (iic #x448) 8))
  (phys-write (iic #x448) 8 4)
  (out "4 written: reset" (phys-read (iic #x448) 8)))

(defun regs-cases ()
  (let ((b +be-base+) (n *unassigned*))
    (out "CIU_ModeSetup at POR, MIC_FIR at POR" (phys-read (+ b #x500948) 8) (phys-read (+ b #x50A230) 8))
    (phys-write (+ b #x50A0C8) 8 #xFFFFFFFFFFFFFFFF)
    (out "MIC_Mem_Cfg_0 after all ones (bits 0:11 kept)" (phys-read (+ b #x50A0C8) 8))
    (phys-write (+ b #x509C90) 8 #x1234)
    (out "a reserved place in RAS: written, read" (phys-read (+ b #x509C90) 8))
    (out "accesses no unit answered in these cases" (- *unassigned* n))))

;;; ---- the Southbridge: its interrupt controller (Spider's layout) and the registers no document describes

(defun sb-cases ()
  (let ((p +sbpic-base+) (n *unassigned*))
    (phys-write (+ p #xFF0) 4 0)
    (phys-write (+ p #xFF0) 4 #x10001)
    (out "the controller's clock control after 0x10001: reads back (bit 16 set)" (phys-read (+ p #xFF0) 4))
    (phys-write (+ p #x004) 4 1)
    (phys-write (+ p #x208) 4 #x31070E0E)
    (out "TIR_DEN, TIR_CFGA of source 1: kept" (phys-read (+ p #x004) 4) (phys-read (+ p #x208) 4))
    (out "TIR_CS with no source pending (63 in bits 31:24), TIR_PNDA" (phys-read (+ p #x144) 4) (phys-read (+ p #x100) 4))
    (phys-write (+ p #x0C0) 4 #x10F)
    (out "TIR_EDC (an action) reads 0" (phys-read (+ p #x0C0) 4))
    (phys-write (+ p #x100) 4 1)
    (out "a write to TIR_PNDA: named, no effect" (phys-read (+ p #x100) 4))
    (out "a device window's word before a write, after one" (phys-read (+ +sb-base+ #x1998) 4)
         (progn (phys-write (+ +sb-base+ #x1998) 4 #x10) (phys-read (+ +sb-base+ #x1998) 4)))
    (out "a 64-bit access there: no unit" (progn (phys-read (+ +sb-base+ #x1990) 8) (- *unassigned* n)))))

;;; ---- the Southbridge interrupt controller's inputs: pending bits, TIR_CS, the packets to the IIC (sbpic.lisp)

(defun sbpic-input-cases ()
  (sbpic-reset)
  (iic-reset)
  (let ((p +sbpic-base+))
    (phys-write (+ p #x004) 4 1)                            ; TIR_DEN
    (phys-write (+ p #x444) 4 1)                            ; TIR_PIEN
    (phys-write (+ p (+ #x200 (* 8 12))) 4 #x2101000E)     ; 12: enabled, level high, priority 1, thread 0
    (phys-write (+ p (+ #x200 (* 8 49))) 4 #x2300000E)     ; 49: enabled, rising edge
    (phys-write (+ p (+ #x200 (* 8 13))) 4 #x1100000E)     ; 13: bit 28 alone
    (sbpic-input 12 1)
    (out "source 12 high: TIR_PNDA, TIR_PNDB (bit 12), TIR_CS (12), IIC_IPP0 (V, class 2, ISRC BB, priority 1)"
         (phys-read (+ p #x100) 4) (phys-read (+ p #x104) 4) (phys-read (+ p #x144) 4) (phys-read (iic #x400) 8))
    (sbpic-input 12 1)
    (out "still high: no second packet" *sbpic-packets*)
    (phys-read (iic #x408) 8)
    (sbpic-input 12 0)
    (out "low: TIR_PNDB, TIR_CS (63)" (phys-read (+ p #x104) 4) (phys-read (+ p #x144) 4))
    (sbpic-input 12 1)
    (out "high again: a second packet; IIC_IPP0" *sbpic-packets* (phys-read (iic #x400) 8))
    (phys-read (iic #x408) 8)
    (sbpic-input 12 0)
    (sbpic-input 49 0)
    (sbpic-input 49 1)
    (sbpic-input 49 0)
    (out "49's rising edge, then low: latched in TIR_PNDA (bit 17)" (phys-read (+ p #x100) 4))
    (phys-write (+ p #x0C0) 4 #x101)
    (out "TIR_EDC 0x101 clears 49's latch: TIR_PNDA" (phys-read (+ p #x100) 4))
    (sbpic-input 13 1)
    (out "13 with CFGA bit 28 alone: not pending (TIR_PNDB), packets" (phys-read (+ p #x104) 4) *sbpic-packets*))
  (sbpic-reset)
  (iic-reset))

;;; ---- the RSX: the endian switch, PMC.ID, the command port, a kept register

(defun rsx-cases ()
  (let ((r +rsx-base+))
    (out "little-endian at reset: PMC.ENDIAN, PMC.ID as the Cell reads it" (phys-read (+ r 4) 4) (phys-read r 4))
    (phys-write (+ r 4) 4 #x01000001)
    (out "after 0x01000001: PMC.ENDIAN, PMC.ID" (phys-read (+ r 4) 4) (phys-read r 4))
    (phys-write (+ r 4) 4 #x00000001)
    (out "a write without bit 24: no flip" (phys-read (+ r 4) 4))
    (phys-write (+ r #x200) 4 #x01100000)
    (out "PMC.ENABLE kept" (phys-read (+ r #x200) 4))
    (phys-write (+ r #xC000) 4 #x00400001)
    (out "a command at +C000: bit 0 reads 0 at once" (phys-read (+ r #xC000) 4))
    (phys-write (+ r 4) 4 #x01000001)
    (out "back to little-endian: PMC.ENABLE's bytes reversed" (phys-read (+ r 4) 4) (phys-read (+ r #x200) 4))))

;;; ---- the IOC's translation ([CBEHB] 7.3, 7.4) and Gelic's transmit chain ([LINUX37] spider_net.h)

(defun gelic-cases ()
  (let ((g +gelic-base+))
    ;; translation on (E, HW), the IOST at 0x10000; segment 18 (I/O 0x1_2000_0000): 4 KB pages (PS 0001),
    ;; NPPT 0 (512 pages), its IOPT at 0x11000; page 0 -> real 0x21000, page 8 -> real 0x20000, both PP 11
    (phys-write (+ +be-base+ #x510918) 8 (logior (ash 1 63) #x10000 (ash 1 11)))
    (phys-write (+ #x10000 (* 18 8)) 8 (logior (ash 1 63) #x11000 1))
    (phys-write #x11000 8 (logior (ash 3 62) #x21000 2))
    (phys-write (+ #x11000 (* 8 8)) 8 (logior (ash 3 62) #x20000 2))
    (out "I/O 0x1_2000_8010 -> real; segment 0 (not valid) faults" (ioc-translate #x120008010 0)
         (= (ioc-translate #x8010 0) +io-fault+))
    (phys-write (+ #x11000 (* 9 8)) 8 (logior (ash 1 62) #x22000 2))
    (out "a read-only page (PP 01): a read allowed, a write faults" (ioc-translate #x120009000 0)
         (= (ioc-translate #x120009000 1) +io-fault+))
    (out "a page beyond NPPT (512 pages of 4 KB): faults" (= (ioc-translate #x120200000 0) +io-fault+))
    ;; the Southbridge's DMA ports (sb.lisp): the words LV1 writes for Gelic (port 2), ENCDEC (12) and the flash (14)
    (phys-write (+ +sb-ports+ (* 4 +sb-port-gelic+)) 4 #x00020010)
    (phys-write (+ +sb-ports+ (* 4 12)) 4 #x00070070)
    (phys-write (+ +sb-ports+ (* 4 14)) 4 #x00090070)
    (out "port words read back: Gelic, ENCDEC" (phys-read (+ +sb-ports+ 8) 4) (phys-read (+ +sb-ports+ 48) 4))
    (out "I/O addresses: Gelic 0xA0008000 (expect 1_2000_8000), ENCDEC 0x80010000 (7_0001_0000), the flash 0x80020000 (7_0002_0000)"
         (sb-dma-ioaddr +sb-port-gelic+ #xA0008000) (sb-dma-ioaddr 12 #x80010000) (sb-dma-ioaddr 14 #x80020000))
    (out "a bus address below 0x8000_0000 or above 0xFFFF_FFFF faults (expect T T)"
         (= (sb-dma-ioaddr 12 #x10000) +io-fault+) (= (sb-dma-ra 12 #x100000000 0) +io-fault+))
    ;; two descriptors at bus 0xA0008000 and 0xA0008020 (port 2: I/O 0x1_2000_8000), the second without its interrupt
    (phys-write #x20000 4 #xA0000000) (phys-write #x20004 4 #x40) (phys-write #x20008 4 #xA0008020)
    (phys-write #x2000C 4 #xA00D0000)
    (phys-write #x20020 4 #xA0000040) (phys-write #x20024 4 #x40) (phys-write #x20028 4 0)
    (phys-write #x2002C 4 #xA0840000)
    (phys-write (+ g #xE00) 4 #xA0008000)
    (phys-write (+ g #xE04) 4 #x80000000)
    (out "after TX_DMA_EN: the descriptors' status COMPLETE, the flags kept" (phys-read #x2000C 4) (phys-read #x2002C 4))
    (out "GHIINT0STS: GDTDCEINT (24) and GDTFDCINT (18); TX_DMA_EN read back" (phys-read g 4) (phys-read (+ g #xE04) 4))
    (phys-write g 4 #x01000000)
    (out "GHIINT0STS after a write of bit 24" (phys-read g 4))
    (out "frames counted" *gelic-frames*)
    (phys-write (+ +be-base+ #x510918) 8 0)))

;;; ---- ENCDEC (encdec.lisp): a chain of a parameter load, a move from the flash and a move in place

(defun ed-put (ra src sn dst dn next flags cmd)
  "a descriptor at real address RA"
  (phys-write ra 4 src) (phys-write (+ ra 4) 4 sn) (phys-write (+ ra 8) 4 dst) (phys-write (+ ra 12) 4 dn)
  (phys-write (+ ra 16) 4 next) (phys-write (+ ra 20) 4 0) (phys-write (+ ra 24) 2 flags) (phys-write (+ ra 26) 2 cmd)
  (phys-write (+ ra 28) 4 0))

(defun encdec-cases ()
  (let ((e +ed-base+))
    ;; port 12 as LV1 sets it (0x0007_0070): bus 0x8000_0000 is I/O 0x7_0000_0000, segment 112; its IOPT at 0x15000,
    ;; page 0 of 4 KB -> real 0x500000 (read and write)
    (phys-write (+ +sb-ports+ (* 4 12)) 4 #x00070070)
    (phys-write (+ +be-base+ #x510918) 8 (logior (ash 1 63) #x14000 (ash 1 11)))
    (phys-write (+ #x14000 (* 112 8)) 8 (logior (ash 1 63) #x15000 1))
    (phys-write #x15000 8 (logior (ash 3 62) #x500000))
    (dotimes (i 16) (phys-write (+ #x500400 i) 1 (+ #xA0 i)))
    (ed-put #x500000 #x80000400 16 0 0 #x80000020 #x8000 #x4400)
    (ed-put #x500020 #x1F000200 16 #x80000800 16 #x80000040 #x8000 #x4201)
    (ed-put #x500040 #x80000800 16 #x80000800 16 0 #xA000 #x4A01)
    (phys-write (+ e #x104) 4 #xFFFFFFFF)
    (phys-write e 4 #x80000000)
    (phys-write (+ e 4) 4 #x10)
    (phys-write (+ e 4) 4 #x80000011)
    (out "the flash's 16 bytes at 0x200 moved to bus 0x80000800 (expect the flash format words)"
         (phys-read #x500800 4) (phys-read #x500804 4) (phys-read #x500808 4) (fb #x200 4) (fb #x204 4) (fb #x208 4))
    (out "the last parameter byte (expect AF); +004 (expect 11: bit 31 cleared); +100 (expect 2); source 5's input (expect 1)"
         (aref *ed-param* 15) (phys-read (+ e 4) 4) (phys-read (+ e #x100) 4) (ldb (byte 1 5) *sbpic-in*))
    (phys-write (+ e #x100) 4 2)
    (out "+100 after 2 is written back (expect 0); source 5's input (expect 0)" (phys-read (+ e #x100) 4) (ldb (byte 1 5) *sbpic-in*))
    ;; a command not described stops the run: +100 bit 0
    (ed-put #x500060 0 0 0 0 0 #xA000 #x4100)
    (phys-write e 4 #x80000060)
    (phys-write (+ e 4) 4 #x80000011)
    (out "a run with command 0x4100: +100 (expect 1), source 5's input (expect 1)" (phys-read (+ e #x100) 4) (ldb (byte 1 5) *sbpic-in*))
    (phys-write (+ e #x100) 4 1)
    (phys-write (+ +be-base+ #x510918) 8 0)))

;;; ---- the threads: CTRL's enables ([CBEREG] 12.1.1) and a suspended thread's resume ([CBEHB] 10.8.2, Table 9-4)

(defun thread-cases ()
  (cpu-reset)
  (let ((t1 (aref *threads* 1)))
    (declare (type ppu t1))
    (setf (ppu-pc t1) #x2000 (ppu-msr t1) #x9000000000008002)
    (setq *now* 0)
    (ppu-ctrl-written (aref *threads* 0) #x00C00000)
    (out "thread 0 sets TE1: thread 1 running, at 0x100, SRR0, SRR1's reason (101), HV"
         (aref *running* 1) (ppu-pc t1) (aref (ppu-spr t1) 26) (ldb (byte 3 19) (aref (ppu-spr t1) 27))
         (ldb (byte 1 60) (ppu-msr t1)))
    (setq *now* 1)
    (setf (ppu-pc t1) #x2298)
    (ppu-ctrl-written t1 #x00800000)
    (out "thread 1 clears its own TE1: suspended; CTRL" (aref *running* 1) (aref (ppu-spr (aref *threads* 0)) 152))
    (setq *now* 0)
    (ppu-ctrl-written (aref *threads* 0) #x00800000)
    (out "thread 0 writes TE1 0: ignored for thread 1, still suspended" (aref *running* 1))
    ;; an external interrupt for thread 1 (IGP1, priority 5, CPL1 F8) with TSCR[WEXT] clear, then set
    (phys-write (iic #x438) 8 #xF8)
    (phys-write (iic #x430) 8 #x50)
    (thread-wake 1)
    (out "an external interrupt, WEXT clear: still suspended" (aref *running* 1))
    (setf (aref (ppu-spr t1) 921) (ash 1 20))
    (thread-wake 1)
    (out "with TSCR[WEXT]: resumed at 0x100, SRR0 the instruction after mtctrl, reason (100), CTRL"
         (aref *running* 1) (ppu-pc t1) (aref (ppu-spr t1) 26) (ldb (byte 3 19) (aref (ppu-spr t1) 27))
         (aref (ppu-spr (aref *threads* 0)) 152))
    (phys-read (iic #x428) 8)
    (cpu-reset))
  ;; the time base moves within a slice ([PPCISA] Book II 4.2): mftb r3, li r5 200, mtctr r5, bdnz . (200
  ;; times), mftb r4, b . at 0x3000 in real mode; the second mftb is 203 ticks on: 203 * 79.8 / 3200 = 5
  (let ((t0 (aref *threads* 0)))
    (declare (type ppu t0))
    (loop for w in '(#x7C6C42E6 #x38A000C8 #x7CA903A6 #x42000000 #x7C8C42E6 #x48000000) for a from #x3000 by 4
          do (phys-write a 4 w))
    (setf (ppu-pc t0) #x3000 (ppu-msr t0) #x9000000000000000)
    (setq *ticks* 0)
    (thread-run 0 210)
    (out "mftb twice in one slice, 203 ticks apart: the time base moved by"
         (- (aref (ppu-gpr t0) 4) (aref (ppu-gpr t0) 3)))
    (cpu-reset)))

;;; ---- the Southbridge's ATA controllers (patac.lisp): the SCC registers, a disk, the bus master's DMA through the IOC

(defun patac-ctl-at (n off) (+ +patac-ctl+ (* n #x1000) off))
(defun patac-bm-at (n off) (+ +patac-bm+ (* n #x1000) off))

(defun patac-cases ()
  (phys-write (patac-ctl-at 0 #x24) 4 #x80)
  (out "1. MODEREG (control +024) written 0x80: read back, expect 80; patac-p of control +FF0, expect 0"
       (phys-read (patac-ctl-at 0 #x24) 4) (patac-p (patac-ctl-at 0 #xFF0) 4))
  (out "2. no device on controller 2: its Status (bus master +03C), expect 0 (no device drives it: 00h)"
       (phys-read (patac-bm-at 1 #x3C) 4))
  ;; the image: 4 KiB, the byte at offset o is (o * 7 + 3) & FF
  (let ((img (make-array 4096 :element-type '(unsigned-byte 8))))
    (dotimes (o 4096) (setf (aref img o) (logand (+ (* o 7) 3) #xFF)))
    (ref-host-file-put "ps3-hdd.img" img))
  (setq *ref-host-args* (list "ps3-hdd.img"))
  (let* ((p (stage-alloc 4096)) (n (host-arg 0 p 4000)))
    (out "3. the disk on controller 2, unit 0 (ata-set-disk): expect 1" (dev.storage.ata:ata-set-disk *pa-ata1* 0 p n)))
  ;; a. IDENTIFY DEVICE through the taskfile: 256 words from Data
  (phys-write (patac-bm-at 1 #x38) 4 0)
  (phys-write (patac-bm-at 1 #x3C) 4 #xEC)
  (let ((w (loop for k from 0 below 256 collect (phys-read (patac-bm-at 1 #x20) 4))))
    (out "3a. IDENTIFY DEVICE: word 0 (expect 0: identify-disk sets none), words 60 and 61 (expect 8 and 0: 8 sectors)"
         (nth 0 w) (nth 60 w) (nth 61 w)))
  ;; b. READ DMA of LBA 2, one sector. Controller 2 is on port 11, whose word LV1 sets to 0x0004_0030 (sb.lisp): bus
  ;; 0xA0000000 is I/O 0x3_2000_0000, segment 50. The IOC: IOST at 0x12000, segment 50 at IOPT 0x13000, page 0 of 4 KB
  ;; -> real 0x400000 (read and write). The PRD table at bus 0xA0000100, the data at 0xA0000200.
  (phys-write (+ +sb-ports+ (* 4 (+ +sb-port-ata+ 1))) 4 #x00040030)
  (phys-write (+ +be-base+ #x510918) 8 (logior (ash 1 63) #x12000 (ash 1 11)))
  (phys-write (+ #x12000 (* 50 8)) 8 (logior (ash 1 63) #x13000 1))
  (phys-write #x13000 8 (logior (ash 3 62) #x400000))
  (phys-write #x400100 4 #xA0000200)                 ; PRD word 0: the region's bus address
  (phys-write #x400104 4 (logior (ash 1 31) 512))    ; PRD word 1: 512 bytes, EOT
  (phys-write (patac-bm-at 1 #x08) 4 #xA0000100)     ; TABLE_OFS
  (phys-write (patac-bm-at 1 #x00) 4 9)              ; CMD: WR | START (data to memory)
  (phys-write (patac-bm-at 1 #x28) 4 1)              ; sector count 1
  (phys-write (patac-bm-at 1 #x2C) 4 2)              ; LBA 2
  (phys-write (patac-bm-at 1 #x30) 4 0)
  (phys-write (patac-bm-at 1 #x34) 4 0)
  (phys-write (patac-bm-at 1 #x38) 4 #x40)          ; LBA mode, unit 0
  (phys-write (patac-bm-at 1 #x3C) 4 #xC8)           ; READ DMA: the engine runs
  (let ((bad 0))
    (dotimes (i 512)
      (unless (= (phys-read (+ #x400200 i) 1) (logand (+ (* (+ 1024 i) 7) 3) #xFF)) (setq bad (+ bad 1))))
    (out "3b. READ DMA of LBA 2: STATUS (expect 4: INTR), INTST (expect 7: ACTEINT, IOIRQS, INTRQ), CMD (expect 9), XDR bytes not sector 2 (expect 0)"
         (phys-read (patac-bm-at 1 4) 4) (phys-read (patac-bm-at 1 #x14) 4) (phys-read (patac-bm-at 1 0) 4) bad))
  ;; c. Status first (it clears the device's interrupt), then INTST's bits written back and read
  (let ((st (phys-read (patac-bm-at 1 #x3C) 4)))
    (out "3c. Status read (expect 50: ready, the device's interrupt cleared):" st)
    (out "    INTST after it (expect 5: ACTEINT, IOIRQS; INTRQ clear)" (phys-read (patac-bm-at 1 #x14) 4)))
  (let ((intst (phys-read (patac-bm-at 1 #x14) 4)))
    (phys-write (patac-bm-at 1 #x14) 4 intst)
    (out "    INTST after its bits are written back (expect 0)" (phys-read (patac-bm-at 1 #x14) 4))))

;;; ---- the TLB, which both threads share (isa.ppc's ppu-tlb-invalidated, cpu.lisp)

(defun map-page (table pa)
  "virtual page 0x1000 of the VSID 1 at real page PA, in the hash table at TABLE"
  (phys-write table 8 (logior (ash #x20 7) 1))
  (phys-write (+ table 8) 8 (logior pa 2)))

(defun page-word (k) (setq *now* k) (isa.ppc::ppc-bus-read32 #x1000))

(defun run-insn (k word r3)
  "thread K runs WORD in hypervisor real mode with R3 in r3 -> the exception it leaves"
  (let* ((c (aref *threads* k)) (msr (ppu-msr c)))
    (setq *now* k)
    (phys-write #x2000 4 word)
    (setf (aref (ppu-gpr c) 3) r3 (ppu-msr c) #x9000000000000000 (ppu-pc c) #x2000)
    (isa.ppc::ppu-step c)
    (setf (ppu-msr c) msr)
    (ppu-exc c)))

(defun tlb-cases ()
  "what one thread invalidates is gone for the other too, as LV1 needs it on the direct boot (--lv0, --lv1)"
  (cpu-reset)
  (dotimes (k 2)
    (let ((c (aref *threads* k)))
      (setf (ppu-msr c) #x9000000000000030              ; SF HV IR DR
            (aref (ppu-spr c) isa.ppc::+spr-sdr1+) #x40000
            (aref (ppu-slb-e c) 0) (ash 1 27)
            (aref (ppu-slb-v c) 0) (ash 1 12))
      (isa.ppc::ppc64-tlb-flush c)))
  (map-page #x40000 #x30000)
  (map-page #x80000 #x70000)
  (phys-write #x30000 4 #x11111111)
  (phys-write #x50000 4 #x22222222)
  (phys-write #x70000 4 #x33333333)
  (out "a page as threads 0 and 1 read it (expect 11111111 twice)" (page-word 0) (page-word 1))
  (map-page #x40000 #x50000)
  (let ((e (run-insn 0 #x7C001A64 #x1000)))
    (out "moved, then tlbie by thread 0: its exception (expect 0), both threads' word (expect 22222222 twice)"
         e (page-word 0) (page-word 1)))
  (let ((e (run-insn 0 #x7C7903A6 #x80000)))
    (out "SDR1 at another table, written by thread 0: its exception (expect 0), both threads' word (expect 33333333 twice)"
         e (page-word 0) (page-word 1)))
  (cpu-reset))

;;; ---- the two threads at once, a host thread each: what the other does in the middle of a page walk

(defun between-walk (pte what)
  "thread 1 reads the word at 0x1000, WHAT done by thread 0 right after the walk read the doubleword at PTE"
  (let ((read (symbol-function 'isa.ppc::ppc64-phys-read64)) (armed t))
    (setf (symbol-function 'isa.ppc::ppc64-phys-read64)
          (lambda (pa)
            (let ((v (funcall read pa)))
              (when (and armed (= pa pte)) (setq armed nil) (funcall what))
              v)))
    (prog1 (page-word 1)
      (setf (symbol-function 'isa.ppc::ppc64-phys-read64) read))))

(defun smp-cases ()
  (cpu-reset)
  (setq *smp-on* 1)
  (dotimes (k 2)
    (let ((c (aref *threads* k)))
      (setf (ppu-msr c) #x9000000000000030
            (aref (ppu-spr c) isa.ppc::+spr-sdr1+) #x40000
            (aref (ppu-slb-e c) 0) (ash 1 27)
            (aref (ppu-slb-v c) 0) (ash 1 12))
      (isa.ppc::ppc64-tlb-flush c)))
  (phys-write #x30000 4 #x11111111)
  (phys-write #x50000 4 #x22222222)
  (map-page #x40000 #x30000)
  (let ((w (between-walk #x40008 (lambda ()
                                   (map-page #x40000 #x50000)
                                   (ppu-tlb-invalidated (aref *threads* 0))))))
    (out "a page moved with tlbie by thread 0 while thread 1 walks to it: the walk's word, thread 1's next (expect 22222222)"
         w (page-word 1)))
  ;; the walk sets the entry's R bit in the word it read
  (map-page #x40000 #x30000)
  (ppu-tlb-invalidated (aref *threads* 0))
  (between-walk #x40008 (lambda () (phys-write #x40008 8 #x50002)))
  (out "an entry changed by thread 0 before thread 1's walk sets its R bit: the entry (expect 50002)" (phys-read #x40008 8))
  ;; sync, lwsync, ptesync: which of them orders a store before a later load
  (let ((n 0) (fence (symbol-function 'isa.ppc::ppc-fence)) (counts nil))
    (setf (symbol-function 'isa.ppc::ppc-fence) (lambda () (setq n (+ n 1)) nil))
    (dolist (w '(#x7C0004AC #x7C2004AC #x7C4004AC))
      (setq n 0)
      (run-insn 0 w 0)
      (push n counts))
    (setf (symbol-function 'isa.ppc::ppc-fence) fence)
    (out "sync, lwsync, ptesync: the host's full barriers (expect 1 0 1)" (reverse counts)))
  (setq *smp-on* 0)
  (cpu-reset))

;;; ---- LV1's hypercalls (lv1.lisp): storage, the clock, DMA, what is not described

(defun hcall (n &rest args)
  "hypercall N with ARGS from r3 on, by thread 0 -> its status, signed"
  (let ((c (aref *threads* 0)))
    (dotimes (i 6) (setf (aref (ppu-gpr c) (+ 3 i)) (wrap 64 (or (nth i args) 0))))
    (setf (aref (ppu-gpr c) 11) n)
    (lv1-hcall 0 c)
    (sext 64 (aref (ppu-gpr c) 3))))

(defun hcall-r (n) "output N (4 on) of the last hypercall" (aref (ppu-gpr (aref *threads* 0)) n))

(defun atapi (len &rest cdb)
  "the ATAPI command CDB with a buffer of LEN bytes at 0x100000 ([LINUX37] ps3rom.c, lv1_atapi_cmnd_block) -> its status"
  (dotimes (i 72) (phys-write (+ #x3000 i) 1 0))
  (loop for b in cdb for i from 0 do (phys-write (+ #x3000 i) 1 b))
  (phys-write #x3038 8 #x100000)
  (phys-write #x3040 4 len)
  (hcall 248 1 1 #x3000 72 #x100000 len)
  (hcall 249 1)
  (hcall-r 5))

(defun image (name sectors size)
  "the host file NAME: SECTORS of SIZE bytes, each byte its sector's number + 1"
  (let ((v (make-array (* sectors size) :element-type '(unsigned-byte 8))))
    (dotimes (i (length v)) (setf (aref v i) (+ (floor i size) 1)))
    (ref-host-file-put name v)))

(defun file-byte (name at) (let ((f (gethash name *ref-host-files*))) (if f (aref f at) :no-file)))

(defun otheros-disk (name rw)
  "OtherOS starts with --hdd NAME, and --hdd-rw when RW is 1; its sector 1 is written with AAh -> the write's status"
  (setq *ref-host-args* (list name) *opt-hdd* 0 *opt-hdd-rw* rw
        *lv1-hdd-open* 0 *lv1-hdd* (dev.storage.blk:make-blk))
  (lv1-reset)
  (dotimes (i 512) (phys-write (+ #x100000 i) 1 #xAA))
  (phys-write #x200 1 #x5A)                              ; guest memory where a disk with no overlay's sector 1 would be
  (hcall 246 2 0 1 1 0 #x100000))

(defun otheros-cases ()
  (setq *lv1-active* 1 *ref-host-args* (list "lv1-disc.iso") *opt-bd* 0 *lv1-bd-open* 0)
  (image "lv1-disc.iso" 10 2048)
  (lv1-reset)
  ;; the disc: 10 sectors
  (out "storage_read of the disc's last sector: status (expect 0), its first byte (expect A)"
       (hcall 245 1 0 9 1 0 #x100000) (phys-read #x100000 1))
  (out "storage_read past the disc's end, from 10 and 11 from 0: LV1_ILLEGAL_PARAMETER_VALUE twice (expect -11)"
       (hcall 245 1 0 10 1 0 #x100000) (hcall 245 1 0 0 11 0 #x100000))
  (out "READ(10) of the last sector (expect 0), past the end (expect 2052100), of 2 sectors into 2 KiB (expect 2052400)"
       (atapi 2048 #x28 0 0 0 0 9 0 0 1) (atapi 2048 #x28 0 0 0 0 10 0 0 1) (atapi 2048 #x28 0 0 0 0 0 0 0 2))
  (out "opcode BE, not described, twice: ILLEGAL REQUEST, invalid command (expect 2052000)" (atapi 8 #xBE) (atapi 8 #xBE))
  ;; the disk: 4 sectors
  (image "lv1-a.img" 4 512)
  (image "lv1-b.img" 4 512)
  (out "--hdd: a write's status (expect 0), the image's byte (expect 2), its overlay there (expect 1)"
       (otheros-disk "lv1-a.img" 0) (file-byte "lv1-a.img" 512) (if (gethash "lv1-a.img.xov" *ref-host-files*) 1 0))
  (hcall 245 2 0 1 1 0 #x101000)
  (out "read back (expect AA)" (phys-read #x101000 1))
  (out "storage_write past the disk's end (expect -11)" (hcall 246 2 0 4 1 0 #x100000))
  (out "--hdd-rw: a write's status (expect 0), the image's byte (expect AA)"
       (otheros-disk "lv1-b.img" 1) (file-byte "lv1-b.img" 512))
  (out "--hdd-rw over an overlay not committed: LV1_DENIED_BY_POLICY (expect -4), the image's byte (expect 2), guest memory (expect 5A)"
       (otheros-disk "lv1-a.img" 1) (file-byte "lv1-a.img" 512) (phys-read #x200 1))
  ;; the clock, the page table, DMA
  (hcall 232)
  (out "get_rtc: days since 2000-01-01 ([LINUX37] os-area.c; expect 4749 = 128D, 2013-01-01)" (floor (hcall-r 4) 86400))
  (phys-write +lv1-htab-pa+ 8 #x11)                      ; a bolted entry
  (out "invalidate_htab_entries is not described (expect -14), the page table as it was (expect 11)"
       (hcall 3 0 0 0 0) (phys-read +lv1-htab-pa+ 8))
  (out "map_device_dma_region, the OHCI's: linear (expect 0), not (expect -11); a disc's bounce buffer (expect 0)"
       (hcall 176 1 1 #x1000 #x80001000 4096 0) (hcall 176 1 1 #x1000 #x80002000 4096 0)
       (hcall 176 4 1 #x123000 #x80000000 4096 0))
  ;; what is answered without being described: a line once each, the answer as it was
  (dotimes (i 2)
    (out "not described: 170 171 172 174 197 of bus 1's device 7, outlet 5, attribute 777, parameter 9, 254 (expect 0s)"
         (hcall 170 1 7) (hcall 171 1 7) (hcall 172 1 7 #x5000 4096 12) (hcall 174 1 7) (hcall 197 1 7 3 0)
         (hcall 120 5) (hcall 225 1 #x777) (hcall 164 0 9 1) (hcall 254 1 1))
    (phys-write #x3000 8 #x0205000400000001)             ; an AV packet: AV_INIT
    (hcall 163 0 #x3000 8))
  (out "devices that are there: no line (expect 0s)" (hcall 170 1 1) (hcall 170 4 1) (hcall 174 4 2) (hcall 197 4 1 3 2))
  (setq *lv1-active* 0 *opt-bd* +patac-no-arg+ *opt-hdd* +patac-no-arg+ *opt-hdd-rw* 0)
  (cpu-reset))

(defun lv1-cases ()
  ;; Cross-page translated 64-bit load/store across two non-adjacent physical pages (0x30000 and 0x50000)
  ;; mapped to adjacent virtual pages (0x1000 and 0x2000), plus 128-bit load/store with bit 63 set
  (let ((c (aref *threads* 0)))
    (declare (type ppu c))
    (setq *now* 0 *lv1-active* 1)
    (lv1-reset)
    (lv1-ohci-reset)
    (setf (ppu-msr c) #x8000000000000030 ; SF | IR | DR
          (aref (ppu-spr c) isa.ppc::+spr-sdr1+) #x40000
          (aref (ppu-slb-e c) 0) (ash 1 27)
          (aref (ppu-slb-v c) 0) (ash 1 12))
    (dotimes (i 256) (phys-write (+ #x40000 (* i 8)) 8 0))
    ;; Map VA 0x1000 -> PA 0x30000 (hash = (1 xor 1) = 0 -> PTEG 0)
    (phys-write #x40000 8 (logior (ash #x20 7) 1))
    (phys-write #x40008 8 (logior #x30000 2))
    ;; Map VA 0x2000 -> PA 0x50000 (hash = (1 xor 2) = 3 -> PTEG 3 at +0x180)
    (phys-write #x40180 8 (logior (ash #x20 7) 1))
    (phys-write #x40188 8 (logior #x50000 2))
    (isa.ppc::ppc64-tlb-flush c)
    (isa.ppc::ppc-bus-write64 #x1FFC #x1122334455667788)
    (out "cross-page bus64: low page tail, high page head, read back"
         (phys-read #x30FFC 4) (phys-read #x50000 4) (isa.ppc::ppc-bus-read64 #x1FFC))
    (isa.ppc::ppc-bus-write128 #x1000 #xFEDCBA98765432100123456789ABCDEF)
    (let ((v128 (isa.ppc::ppc-bus-read128 #x1000)))
      (out "bus128 with bit 63 set: hi64, lo64" (ldb (byte 64 64) v128) (ldb (byte 64 0) v128)))
    ;; LV1 hypercalls: highmem allocate/release, repository (bus_1 OHCI), GPU iomap table + FB_BLIT + intr
    (flet ((hcall (n &optional (a0 0) (a1 0) (a2 0) (a3 0) (a4 0) (a5 0))
             (setf (aref (ppu-gpr c) 11) n (aref (ppu-gpr c) 3) a0 (aref (ppu-gpr c) 4) a1
                   (aref (ppu-gpr c) 5) a2 (aref (ppu-gpr c) 6) a3 (aref (ppu-gpr c) 7) a4 (aref (ppu-gpr c) 8) a5)
             (lv1-hcall 0 c)
             (aref (ppu-gpr c) 3)))
      (let ((st (hcall 0 #x01000000 24 0 0))
            (base (aref (ppu-gpr c) 4)))
        (out "lv1_allocate_memory 16 MiB: status, base" st base)
        (out "lv1_release_memory: status, next reset" (hcall 13 base) *lv1-mem-next*))
      (hcall 210)
      (hcall 221 1 #x0D000000 #x02700000 #x00900000 0)
      (hcall 221 1 #x0C000000 #x08400000 #x00200000 0)
      (hcall 225 1 #x601 0 #x0D010000 (logior (ash 1124 16) 644) (logior (ash 4544 32) 4544))
      (out "lv1_gpu FB_BLIT after second iomap: xdr, src-off, w, h"
           *lv1-fb-xdr* *lv1-fb-src-off* *lv1-fb-w* *lv1-fb-h*)
      ;; PS3 Southbridge OHCI via phys-read at +lv1-ohci-pa+
      (out "lv1 OHCI MMIO: HcRevision, HcRhDescriptorA, HcRhPortStatus[0]"
           (phys-read +lv1-ohci-pa+ 4) (phys-read (+ +lv1-ohci-pa+ #x48) 4)
           (phys-read (+ +lv1-ohci-pa+ #x54) 4)))
    ;; Targeted slbia: preserve SLB entry 0's TLB entry while clearing SLB entry 1's TLB entry
    (setf (aref (ppu-slb-e c) 1) (logior #x10000000 (ash 1 27))
          (aref (ppu-slb-v c) 1) (ash 2 12)
          (aref (ppu-tlb-ea c) 1) (logior #x1000 1)
          (aref (ppu-tlb-ea c) 2) (logior #x10002000 1))
    (isa.ppc::slb64-invalidate-all c)
    (out "slbia preserves SLB 0 TLB and clears SLB 1 TLB (expect 1001 0)"
         (aref (ppu-tlb-ea c) 1) (aref (ppu-tlb-ea c) 2))
    ;; DEC/HDEC tb-to-tick exact inverse: floor(T * 798 / 32000) >= due and < due at T - 1
    (flet ((tb-at (tick) (floor (* tick 798) 32000)))
      (let ((t1 (tb-to-tick 1)) (t2 (tb-to-tick 798)) (t3 (tb-to-tick 79800)))
        (out "tb-to-tick exact inverse (expect 1 0 31E 31D 137B8 137B7)"
             (tb-at t1) (tb-at (- t1 1))
             (tb-at t2) (tb-at (- t2 1))
             (tb-at t3) (tb-at (- t3 1)))))
    ;; Atomic ppc-bus-cas32 / ppc-bus-cas64 over translated XDR address
    (isa.ppc::ppc-bus-write32 #x1100 #xCAFEBABE)
    (let ((ok1 (isa.ppc::ppc-bus-cas32 #x1100 #xCAFEBABE #xDEADBEEF))
          (bad1 (isa.ppc::ppc-bus-cas32 #x1100 #xCAFEBABE #x12345678))
          (v32 (isa.ppc::ppc-bus-read32 #x1100)))
      (out "ppc-bus-cas32 match/mismatch/read (expect 1 0 DEADBEEF)" ok1 bad1 v32))
    (isa.ppc::ppc-bus-write64 #x1108 #x0102030405060708)
    (let ((ok2 (isa.ppc::ppc-bus-cas64 #x1108 #x0102030405060708 #x1122334455667788))
          (bad2 (isa.ppc::ppc-bus-cas64 #x1108 #x0102030405060708 #x9999999999999999))
          (v64 (isa.ppc::ppc-bus-read64 #x1108)))
      (out "ppc-bus-cas64 match/mismatch/read (expect 1 0 1122334455667788)" ok2 bad2 v64))
    (setq *lv1-active* 0)
    (cpu-reset))
  nil)

(defun hw-main ()
  (mem-reset)
  (syscon-cases)
  (flash-cases)
  (be-cases)
  (spe-cases)
  (mfc-cases)
  (sciso-cases)
  (iic-cases)
  (regs-cases)
  (sb-cases)
  (sbpic-input-cases)
  (rsx-cases)
  (gelic-cases)
  (thread-cases)
  (patac-cases)
  (encdec-cases)
  (tlb-cases)
  (smp-cases)
  (lv1-cases)
  (otheros-cases)
  (out "accesses no unit answered" *unassigned*))

(hw-main)
