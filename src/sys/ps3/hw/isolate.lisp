;;;; isolate.lisp - the isolation boundary: what an isolated SPU's loader does, as LV0 sees it, without running it.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; An isolation load ([CBEARCH] 11) validates and decrypts an image with
;;;; keys that only the Cell holds, and runs it where nothing else can see.
;;;; The run does not cross this boundary (the user's choice of 2026-12-19):
;;;; the effect of the loader is described in its place, from what LV0
;;;; sends and expects *(our reading of Rebug 4.84.2's LV0, unverified)*.
;;;;
;;;; LV0 starts each loader through metldr ([PSDEVHV] "lv2ldr", "isoldr"):
;;;; metldr's address goes to the two signal notification registers, the
;;;; loader's 64-bit address to SPU_In_Mbox (high word first), and SPU_RunCntl
;;;; takes 11 (0x0800ED0C). The loader is a SELF, whose header and
;;;; application information are not encrypted: the application
;;;; information's offset is the doubleword at 0x28, and its first doubleword
;;;; is the program's authority ID *(our reading of the 4.84 images:
;;;; lv1ldr's is 0x1FF0000008000001 with type 6, lv1.self's is
;;;; 0x1FF0000002000001 with type 2)*.
;;;;
;;;; The handshake, as LV0's handler shows it (0x08000CF8, 0x08000A70):
;;;;   1. The loader asks for its arguments: SPU_Out_Mbox 1 and
;;;;      SPU_Out_Intr_Mbox 1, with the class 2 mailbox interrupt
;;;;      (INT_Stat_class2 bit 63). LV0 reads both and expects 1.
;;;;   2. LV0 puts the arguments in the open area of the LS by proxy DMA:
;;;;      x'3E800', 144 bytes, whose first doubleword is the address of the
;;;;      image to load (for lv1ldr, lv1.self's SELF); x'3EC00', 144 bytes;
;;;;      x'3F000', 4 KiB, the revoke list; and, for some loaders, EID0 at
;;;;      x'3E400' ([PSDEVHV]). Then LV0 writes 16 bytes at x'3E000', the
;;;;      last of its writes: here that write starts the loader's work.
;;;;   3. The loader stops with a stop-and-signal: SPU_Status P, its code in
;;;;      bits 0:15, and the class 2 stop interrupt (bit 62). LV0 takes code
;;;;      10 as success (0x08007D58); any other code is an error it names.
;;;;   4. LV0 stops the SPU and requests an isolation exit, then waits for
;;;;      the exit's stop-and-signal (0x08007DB4).
;;;;
;;;; lv1ldr's work is to place LV1 from lv1.self: here LV1 comes from --lv1,
;;;; the same image decrypted by the user, its segments placed at their
;;;; physical addresses (boot.lisp). The image LV0 names is checked first:
;;;; its authority ID must be LV1's. Other loaders are named and refused.

(in-package :sys.ps3.hw)

(defconstant +go-lsa+ #x3E000)              ; LV0's last write into the open area (LV0 0x08000BBC)
(defconstant +args-lsa+ #x3E800)            ; the loader's arguments (LV0 0x08000B2C)
(defconstant +auth-lv1ldr+ #x1FF0000008000001)
(defconstant +auth-lv1+ #x1FF0000002000001)
(defconstant +stop-done+ 10)                ; the stop code LV0 takes as success
(defconstant +int2-mbox+ #x1)               ; INT_Stat_class2, LSB-0: the mailbox interrupt
(defconstant +int2-stop+ #x2)               ; the stop-and-signal interrupt

(declaim (type (simple-array u64 (8)) *loader*))
(defparameter *loader* (make-array 8 :element-type 'u64 :initial-element 0))   ; each SPE's loader's address

(defun self-auth (ea)
  "the program authority ID in the SELF at real address EA, 0 when no SELF is there"
  (declare (type u64 ea))
  (if (= (phys-read ea 4) #x53434500)        ; "SCE\0"
      (phys-read (+ ea (phys-read (+ ea #x28) 8)) 8)
      0))

(defun int2-raise (n bits)
  "class 2 conditions BITS of SPE N recorded in INT_Stat_class2, and its interrupt packet sent (spe.lisp)"
  (declare (type u32 n) (type u64 bits))
  (mfc-int-raise n 2 bits)
  nil)

(defun isolate-load (n)
  "an isolation load request on SPE N: the loader's address taken from the inbound mailbox, and its request
   for arguments sent"
  (declare (type u32 n))
  (let* ((hi (in-mbox-take n)) (lo (in-mbox-take n)) (ea (logior (ash hi 32) lo)))
    (declare (type u64 hi lo ea))
    (setf (aref *loader* n) ea)
    (say 1 "ps3: spe " (udec n) ": isolation load of the loader at " (hex ea 8) " (authority "
         (hex (self-auth ea) 16) ")")
    (setf (aref *status* n) (logior +st-is+ +st-r+))
    (setf (aref *out-mbox* n) 1 (aref *out-full* n) 1 (aref *oi-mbox* n) 1 (aref *oi-full* n) 1)
    (int2-raise n +int2-mbox+))
  nil)

(defun isolate-stop (n code)
  "isolated SPE N stops with a stop-and-signal of CODE"
  (declare (type u32 n code))
  (setf (aref *status* n) (logior +st-is+ +st-p+ (ash code 16)))
  (int2-raise n +int2-stop+)
  nil)

(defun isolate-go (n)
  "LV0's last write into the open area of isolated SPE N: the loader's work"
  (declare (type u32 n))
  (let ((auth (self-auth (aref *loader* n))) (image (ls-read n +args-lsa+ 8)))
    (declare (type u64 auth image))
    (cond ((/= auth +auth-lv1ldr+)
           (say 0 "ps3: spe " (udec n) ": the loader with authority " (hex auth 16)
                " is not described: only lv1ldr's work is (it stays running)"))
          ((/= (self-auth image) +auth-lv1+)
           (say 0 "ps3: spe " (udec n) ": lv1ldr is asked to load the image at " (hex image 8) ", whose authority "
                (hex (self-auth image) 16) " is not LV1's: refused (it stays running)"))
          (t
           (say 1 "ps3: spe " (udec n) ": lv1ldr loads lv1.self at " (hex image 8) ": LV1 placed from --lv1")
           (if (= (load-lv1) 0)
               (isolate-stop n +stop-done+)
               (say 0 "ps3: spe " (udec n) ": lv1ldr: --lv1 could not be placed (it stays running)")))))
  nil)

(defun isolate-exit (n)
  "an isolation exit request on stopped SPE N: the exit function erases the SPU's state and ends with a
   stop-and-signal of code 0, outside isolation ([CBEARCH] 11, Figure 11-1)"
  (declare (type u32 n))
  (if (= (logand (aref *status* n) +st-is+) 0)
      (say 1 "ps3: spe " (udec n) ": an isolation exit outside isolation is ignored")
      (progn
        (dotimes (i +ls-size+) (mem-write 8 (+ (aref *ls* n) i) 0))
        (setf (aref *in-n* n) 0 (aref *out-full* n) 0 (aref *oi-full* n) 0 (aref *loader* n) 0)
        (setf (aref *status* n) +st-p+)
        (int2-raise n +int2-stop+)))
  nil)
