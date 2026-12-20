;;;; appldr.lisp - appldr and the isolated SPU modules it loads, as LV1's ss_server2 sees them, without running them.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The isolation boundary (isolate.lisp) holds here too: the module's work
;;;; is described in its place, from what LV1's process ss_server2 sends and
;;;; expects *(our reading of Rebug 4.84.2's LV1, its ss_server2 the SELF at
;;;; LV1 offset 0x0034BEB0 with authority 0x1070000033000001, unverified)*.
;;;;
;;;; appldr (authority 0x1FF000000A000001) is started with the loader
;;;; handshake of isolate.lisp. Its arguments at x'3E800' for a module
;;;; request (+72 = 3): +0 the requester's authority ID, +8 0x1070000001000001,
;;;; +16 the module's SELF, +24 the address of a buffer shared with the
;;;; module, +32 the buffer's size. The addresses are the process's
;;;; effective addresses: the loader reads them through its MFC's
;;;; translation (spe.lisp). appldr loads the module, whose authority ID is
;;;; read from the SELF's application information and checked here: sc_iso
;;;; (0x1070000020000001, "sc_iso.self") and spp_verifier
;;;; (0x1070000021000001, "spp_verifier.self") are described; another
;;;; module is named and refused. The module does not stop when loaded: it
;;;; runs on LV1's run request.
;;;;
;;;; When the module is loaded, appldr says so with the mailbox message 2:
;;;; SPU_Out_Mbox 2 and SPU_Out_Intr_Mbox 2, with the class 2 mailbox
;;;; interrupt. LV1's handshake step takes 1 (the request for arguments) or
;;;; 2 (the module loaded: the logical SPU's state becomes 3) and refuses any
;;;; other message with the error -31 (LV1 0x002B425C, 0x002B4348). LV1 then
;;;; writes SPU_RunCntl 01 (LV1 0x002B36DC): in isolation, that runs the
;;;; loaded module.
;;;;
;;;; spp_verifier: ss_server2's profile manager (verify_profile, ss_server2
;;;; 0x8000CF30) gives it the profile (default.spp) in the buffer and waits
;;;; for its stop: its SIGSPUSTOP handler takes code 0x100 as success, 0x10
;;;; as the error 17, 0x1005 and 0x1006 as 20, 0x1004 as 27 and any other as
;;;; 15 (ss_server2 0x8000CCFC). Here the module decrypts the profile in
;;;; place with the user's key pair (spp.lisp) and stops with 0x100; the
;;;; profile's signature is not checked. Without the keys it stops with 0x10.
;;;;
;;;; sc_iso serves requests. ss_server2's run of a request (ss_server2
;;;; 0x80016CEC):
;;;;   1. The module is ready: it writes 0x80 to SPU_Out_Intr_Mbox, with the
;;;;      class 2 mailbox interrupt, and LV1 sends the process its mailbox
;;;;      signal, 32 (ss_server2 0x800169F0, 0x8001616C).
;;;;   2. ss_server2 writes the request into the buffer: a header of four
;;;;      words, the sequence number, the mailbox message, the command and
;;;;      the size of the data after the header; then it writes the mailbox
;;;;      message, 1, to SPU_In_Mbox (ss_server2 0x8001BA10: it first needs
;;;;      four free entries in SPU_Mbox_Stat). Its reply to a message of the
;;;;      module is the mailbox message 3 (ss_server2 0x80016304).
;;;;   3. The module may ask ss_server2 for work through the mailbox: a
;;;;      header in the buffer and its mailbox message in SPU_Out_Intr_Mbox;
;;;;      command 0x83 asks for a round trip to syscon through /dev/sc3,
;;;;      command 0x100 for an abort (result 23) (ss_server2 0x80016934).
;;;;   4. The module writes its result into the buffer: a header (the
;;;;      sequence number, the message 0x82, the command and the size of the
;;;;      result) and the
;;;;      result after it. ss_server2's get_result checks each field of the
;;;;      header (ss_server2 0x800161E4). The sequence number is the count
;;;;      of the mailbox messages between the two since the module's start,
;;;;      each way, the ready message included: ss_server2 counts each that
;;;;      it takes (0x8001B8E8) and each that it writes (0x8001BA10) and
;;;;      compares the result's with its count. The request's own field is
;;;;      always 1 (ss_server2 0x80017744).
;;;;   5. The module ends the request with a stop-and-signal: code 0x100 is
;;;;      success, 0x102 gives the result 16, 0x104 20, 0x107 10, 0x10A 27
;;;;      and any other 15 (ss_server2 0x80016818). ss_server2 then reads the
;;;;      result from the buffer, and LV1 exits the isolation.
;;;;
;;;; The requests described (the command, then its result):
;;;;   0xFF get_property (ss_server2 0x80017730, 0x80019AE0): no data; the
;;;;     result is 16 bytes, the property in the first 8. ss_server2's
;;;;     set_product_mode keeps its bit 0 (ss_server2 0x8001054C). The
;;;;     property here is 0 *(our choice: no source gives its value)*.
;;;;   0x10 get_sc_status (ss_server2 0x8001A53C, 0x800199A8): no data; the
;;;;     result is 16 bytes, two words: set_product_mode's "version" and
;;;;     "mode" (ss_server2 0x800105C0). Here the version is 1 and the mode
;;;;     0xFF, product mode off *(our choice; that 0xFF is off is from
;;;;     memory of the PS3 Developer wiki, unverified)*.
;;;;
;;;; ss_server2's other commands are named and refused: 0x01 encrypt, 0x02
;;;; decrypt, 0x04 get_srh, 0x05 set_srh, 0x06 init_for_vtrm, 0x07
;;;; get_region_data, 0x08 set_region_data, 0x0C get_time, 0x0E
;;;; init_for_updater, 0x11 set_time, 0x12 set_rtc, 0x13 sc_binary_patch,
;;;; 0x15 correct_rtc_factory, 0x16 set_sc_status, 0x17 backup_root_info,
;;;; 0x18 restore_root_info, 0x19 pmode_srv_auth (the setup functions of
;;;; the vtables at ss_server2 0x8002D8F0 to 0x8002DBE8).
;;;;
;;;; appldr's message 2 comes +ISO-TIME+ ticks after appldr's start, and the
;;;; module's first act (sc_iso's ready message, spp_verifier's stop)
;;;; +ISO-TIME+ ticks after LV1's run request (isolate.lisp)
;;;; *(our choice: no document gives these times)*.
;;;; Each request the module cannot answer yet is named, and the module
;;;; stops with code 0x101, which ss_server2 takes as the error 15.

(in-package :sys.ps3.hw)

(defconstant +auth-appldr+ #x1FF000000A000001)
(defconstant +appldr-module+ 3)             ; the argument at +72 of a module request
(defconstant +auth-sciso+ #x1070000020000001)
(defconstant +auth-sppver+ #x1070000021000001)
(defconstant +appldr-loaded+ 2)             ; SPU_Out_Mbox and SPU_Out_Intr_Mbox: the module is loaded
(defconstant +sciso-ready+ #x80)            ; SPU_Out_Intr_Mbox: the module is ready (ss_server2 0x800169F0)
(defconstant +sciso-req+ 1)                 ; SPU_In_Mbox: a request is in the buffer
(defconstant +sciso-reply+ 3)               ; SPU_In_Mbox: ss_server2's reply to the module's message
(defconstant +sciso-ok+ #x100)              ; the stop code of success
(defconstant +sciso-err+ #x101)
(defconstant +sciso-result+ #x82)           ; the result header's message (ss_server2 0x80016284)
(defconstant +scm-get-property+ #xFF)
(defconstant +sciso-property+ 0)            ; get_property's answer (our choice)
(defconstant +scm-get-sc-status+ #x10)
(defconstant +sciso-status-version+ 1)      ; get_sc_status's answer (our choice)
(defconstant +sciso-status-mode+ #xFF)             ; a stop code ss_server2 takes as the error 15

;; the step of each SPE's described work, done again after an MFC fault: 1 appldr reads the module's
;; SELF, 2 sc_iso reads a request
(declaim (type (simple-array u64 (8)) *mod-buf* *mod-self*) (type (simple-array u32 (8)) *mod-auth* *mod-size* *mod-step*))
(defparameter *mod-buf* (make-array 8 :element-type 'u64 :initial-element 0))    ; each module's buffer
(defparameter *mod-size* (make-array 8 :element-type 'u32 :initial-element 0))   ; and its size
(defparameter *mod-self* (make-array 8 :element-type 'u64 :initial-element 0))   ; the SELF appldr loads
(defparameter *mod-auth* (make-array 8 :element-type 'u32 :initial-element 0))   ; 1: the module runs, 2: loaded
(declaim (type (simple-array u32 (8)) *mod-kind*))
(defparameter *mod-kind* (make-array 8 :element-type 'u32 :initial-element 0))   ; 1: sc_iso, 2: spp_verifier
(defparameter *mod-step* (make-array 8 :element-type 'u32 :initial-element 0))
(declaim (type (simple-array u32 (8)) *mod-seq*))
(defparameter *mod-seq* (make-array 8 :element-type 'u32 :initial-element 0))    ; the mailbox messages each way

(defun sciso-reset ()
  (dotimes (n +spe-n+)
    (setf (aref *mod-buf* n) 0 (aref *mod-size* n) 0 (aref *mod-self* n) 0 (aref *mod-auth* n) 0 (aref *mod-step* n) 0
          (aref *mod-seq* n) 0 (aref *mod-kind* n) 0))
  nil)

(defun sciso-end (n)
  "the isolation exit of SPE N: its module is gone"
  (declare (type u32 n))
  (setf (aref *mod-auth* n) 0 (aref *mod-step* n) 0 (aref *mod-kind* n) 0)
  nil)

(defun appldr-go (n)
  "appldr's work on SPE N, the arguments in the LS: a module's load, or the request named and refused"
  (declare (type u32 n))
  (let ((req (ls-read n (+ +args-lsa+ 72) 8)))
    (declare (type u64 req))
    (if (/= req +appldr-module+)
        (say 0 "ps3: spe " (udec n) ": appldr's request " (hex req 16)
             " is not described: only a module's load is (it stays running)")
        (progn
          (setf (aref *mod-self* n) (ls-read n (+ +args-lsa+ 16) 8)
                (aref *mod-buf* n) (ls-read n (+ +args-lsa+ 24) 8)
                (aref *mod-size* n) (ls-read n (+ +args-lsa+ 32) 8)
                (aref *mod-step* n) 1)
          (sciso-resume n))))
  nil)

(defun appldr-load (n)
  "appldr reads the module's SELF through the MFC: a described module is loaded, another named and refused"
  (declare (type u32 n))
  (let ((self (aref *mod-self* n)))
    (declare (type u64 self))
    (when (= (mfc-reach n self #x30 0 2) 1)
      (let ((io (if (= (mfc-read n self 4) #x53434500) (mfc-read n (+ self #x28) 8) 0)))
        (declare (type u64 io))
        (when (or (= io 0) (= (mfc-reach n (+ self io) 8 0 2) 1))
          (let ((auth (if (= io 0) 0 (mfc-read n (+ self io) 8))))
            (declare (type u64 auth))
            (setf (aref *mod-step* n) 0)
            (if (and (/= auth +auth-sciso+) (/= auth +auth-sppver+))
                (say 0 "ps3: spe " (udec n) ": appldr is asked to load the module at " (hex self 8)
                     " with authority " (hex auth 16)
                     ", which is not described: only sc_iso and spp_verifier are (it stays running)")
                (progn
                  (setf (aref *mod-kind* n) (if (= auth +auth-sciso+) 1 2))
                  (if (= auth +auth-sciso+)
                      (say 1 "ps3: spe " (udec n) ": appldr loads sc_iso from " (hex self 8) ", its buffer at "
                           (hex (aref *mod-buf* n) 8) " (" (hex (aref *mod-size* n) 0)
                           " bytes; its signature is not checked)")
                      (say 1 "ps3: spe " (udec n) ": appldr loads spp_verifier from " (hex self 8) ", its buffer at "
                           (hex (aref *mod-buf* n) 8) " (" (hex (aref *mod-size* n) 0)
                           " bytes; its signature is not checked)"))
                  (isolate-later n 0 1))))))))
  nil)

(defun appldr-loaded (n)
  "appldr on SPE N has loaded its module: its message 2, then the module's ready message later"
  (declare (type u32 n))
  (setf (aref *out-mbox* n) +appldr-loaded+ (aref *out-full* n) 1
        (aref *oi-mbox* n) +appldr-loaded+ (aref *oi-full* n) 1 (aref *mod-auth* n) 2)
  (int2-raise n +int2-mbox+)
  nil)

(defun module-run (n)
  "a run request (SPU_RunCntl 01) on isolated SPE N: 1 when a loaded module runs: sc_iso's ready message
   later, or spp_verifier's stop of success"
  (declare (type u32 n))
  (if (= (aref *mod-auth* n) 2)
      (progn
        (setf (aref *mod-auth* n) 1)
        (if (= (aref *mod-kind* n) 1)
            (isolate-later n 0 2)
            (spp-run n))
        1)
      0))

(defun spp-run (n)
  "spp_verifier's work on SPE N: the profile in its buffer decrypted (spp.lisp), then its stop; when an
   address faults, the work waits for MFC_CNTL R"
  (declare (type u32 n))
  (setf (aref *mod-step* n) 3)
  (let ((r (spp-decrypt n (aref *mod-buf* n) (aref *mod-size* n))))
    (declare (type s32 r))
    (unless (< r 0)
      (setf (aref *mod-step* n) 0)
      (isolate-later n (if (= r 1) +sciso-ok+ +spp-fail+) 0)))
  nil)

(defun sciso-ready (n)
  "sc_iso on SPE N is loaded and running: its ready message"
  (declare (type u32 n))
  (setf (aref *oi-mbox* n) +sciso-ready+ (aref *oi-full* n) 1 (aref *mod-seq* n) 1)
  (int2-raise n +int2-mbox+)
  nil)

(defun sciso-mbox (n)
  "SPE N's inbound mailbox written while sc_iso runs there: a request taken from the buffer"
  (declare (type u32 n))
  (when (and (= (aref *mod-auth* n) 1) (= (aref *mod-kind* n) 1))
    (let ((m (in-mbox-take n)))
      (declare (type u32 m))
      (setf (aref *mod-seq* n) (+ (aref *mod-seq* n) 1))
      (if (/= m +sciso-req+)
          (progn (say 0 "ps3: spe " (udec n) ": sc_iso's mailbox message " (hex m 8) " is not described")
                 (isolate-later n +sciso-err+ 0))
          (progn (setf (aref *mod-step* n) 2)
                 (sciso-resume n)))))
  nil)

(defun sciso-answer (n cmd size)
  "sc_iso's result header on SPE N: its sequence number, the message 0x82, CMD and the result's SIZE; then the
   stop of success"
  (declare (type u32 n cmd size))
  (let ((buf (aref *mod-buf* n)))
    (declare (type u64 buf))
    (mfc-write n buf 4 (aref *mod-seq* n)) (mfc-write n (+ buf 4) 4 +sciso-result+)
    (mfc-write n (+ buf 8) 4 cmd) (mfc-write n (+ buf 12) 4 size)
    (isolate-later n +sciso-ok+ 0))
  nil)

(defun sciso-request (n)
  "sc_iso reads the request in its buffer through the MFC and answers it"
  (declare (type u32 n))
  (let ((buf (aref *mod-buf* n)))
    (declare (type u64 buf))
    (when (= (mfc-reach n buf 32 1 2) 1)
      (setf (aref *mod-step* n) 0)
      (let ((seq (mfc-read n buf 4)) (msg (mfc-read n (+ buf 4) 4))
            (cmd (mfc-read n (+ buf 8) 4)) (size (mfc-read n (+ buf 12) 4)))
        (declare (type u32 seq msg cmd size))
        (cond ((= cmd +scm-get-property+)
               (say 1 "ps3: spe " (udec n) ": sc_iso: get_property gives " (hex +sciso-property+ 16)
                    " (our choice)")
               (mfc-write n (+ buf 16) 8 +sciso-property+) (mfc-write n (+ buf 24) 8 0)
               (sciso-answer n cmd 16))
              ((= cmd +scm-get-sc-status+)
               (say 1 "ps3: spe " (udec n) ": sc_iso: get_sc_status gives version " (udec +sciso-status-version+)
                    ", mode " (hex +sciso-status-mode+ 2) " (our choice)")
               (mfc-write n (+ buf 16) 4 +sciso-status-version+) (mfc-write n (+ buf 20) 4 +sciso-status-mode+)
               (mfc-write n (+ buf 24) 8 0)
               (sciso-answer n cmd 16))
(t
               (say 0 "ps3: spe " (udec n) ": sc_iso's request " (hex cmd 8) " (sequence " (hex seq 8) ", message "
                    (hex msg 8) ", " (hex size 0) " bytes: " (hex (mfc-read n (+ buf 16) 8) 16) " "
                    (hex (mfc-read n (+ buf 24) 8) 16) ") is not described: it stops with " (hex +sciso-err+ 4))
               (isolate-later n +sciso-err+ 0))))))
  nil)

(defun sciso-resume (n)
  "SPE N's described work, its step done (again, after MFC_CNTL R)"
  (declare (type u32 n))
  (let ((step (aref *mod-step* n)))
    (declare (type u32 step))
    (cond ((= step 1) (appldr-load n))
          ((= step 2) (sciso-request n))
          ((= step 3) (spp-run n))))
  nil)
