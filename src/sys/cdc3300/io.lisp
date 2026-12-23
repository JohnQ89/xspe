;;;; io.lisp - CDC 3300 262K 24-bit core storage, 16x2K Page Index File relocation & bank control,
;;;;           six concurrent 18-bit buffered data channels, console typewriter, paper tape & card reader.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): console and channels, a copy a machine. Wanted: one console and channel model of the family.
;;;;
;;;; Implements the four equipment hooks of src/isa/cdc48/io.lisp (XSPE_CDC48_IO OFF):
;;;;   - cdc48-exf-select (cpu code):
;;;;       #o0010          select Console Typewriter in 6-bit CDC BCD mode (4 chars/24-bit word, MSB first)
;;;;       #o0011          select Console Typewriter in 7-bit ASCII mode (1 char/word, bits 6..0)
;;;;       #o0020          select Paper Tape Reader (1 byte/word from --input buffer)
;;;;       #o0030          select Paper Tape Punch (1 byte/word to punch buffer)
;;;;       #o0034          select Card Reader (1 byte/word from --cards buffer)
;;;;       #o0040..#o0047  set channel completion interrupt mask (low 3 bits)
;;;;       #o0050..#o0057  set Operand Bank Register OB (0..7, unpaged mode)
;;;;       #o0060..#o0067  set Instruction Bank Register IB (0..7, unpaged mode)
;;;;       #o0100          load unpaged Storage Protect Bounds from A (lo) and Q (hi) & enable
;;;;       #o0101          disable Storage Protect and clear bounds/page fault
;;;;       #o0120..#o0137  load Page Index File (PIF) entry 0..15 from A:
;;;;                         bits 6..0 = physical 2K page frame (0..127),
;;;;                         bit 7     = write-protect (1 = read-only),
;;;;                         bit 8     = valid/present (1 = mapped)
;;;;       #o0140          enable PIF relocation (paged program mode)
;;;;       #o0141          disable PIF relocation (unpaged executive mode)
;;;;   - cdc48-exf-sense (cpu code):
;;;;       #o0150 / #o0151 storage-protect / page fault set / clear
;;;;       #o0210          Console Typewriter ready (1)
;;;;       #o0220          Paper Tape Reader data ready (1 if bytes remain, 0 at EOF)
;;;;       #o0234          Card Reader data ready (1 if bytes remain, 0 at EOF)
;;;;       #o0201..#o0206  data channel C transfer-complete flag (1 if done, clears latch)
;;;;   - cdc48-transfer (cpu kind m n):
;;;;       kind 1..6: start concurrent buffered 18-bit data channel C (odd=input, even=output)
;;;;                  using two-word BCW at logical M (FWA in bits 17..0) and M+1 (LWA in bits 17..0)
;;;;       kind 8 (INP): synchronous N-word input from selected equipment into M..M+N-1
;;;;       kind 9 (OUT): synchronous N-word output from M..M+N-1 to selected equipment
;;;;   - cdc48-channel-active (cpu c):
;;;;       returns 1 while buffered data channel C (1..6) is actively transferring words, else 0

(in-package :sys.cdc3300)

(defconstant +nbanks+ 8)
(defconstant +bank-words+ 32768)
(defconstant +npages+ 128)
(defconstant +page-words+ 2048)
(defconstant +mwords+ 262144)           ; 128 x 2,048 = 262,144 24-bit words (18-bit physical space)
(defconstant +equip-none+ 0)
(defconstant +equip-tty-bcd+ 1)
(defconstant +equip-tty-ascii+ 2)
(defconstant +equip-pt-read+ 3)
(defconstant +equip-pt-punch+ 4)
(defconstant +equip-card-read+ 5)

(declaim (type cdc48 *cpu*)
         (type u64 *insns* *slices* *loaded* *insn-limit* *slice-limit*)
         (type u8 *c3300-stop* *slice-done* *selected-equip* *tty-host-echo* *chan-int-mask*)
         (type u32 *tty-out-len* *pt-in-pos* *pt-in-len* *pt-out-len* *card-in-pos* *card-in-len*)
         (type (simple-array u8 (1024)) *tty-out* *pt-in-buf* *pt-out-buf* *card-in-buf*)
         (type (simple-array u8 (7)) *chan-active* *chan-done* *chan-equip*)
         (type (simple-array u32 (7)) *chan-cur* *chan-lwa*))

(defvar *cpu* (make-cdc48))
(defparameter *insns* 0)
(defparameter *slices* 0)
(defparameter *loaded* 0)
(defparameter *insn-limit* 0)
(defparameter *slice-limit* 0)
(defparameter *c3300-stop* 0)
(defparameter *slice-done* 0)
(defparameter *selected-equip* +equip-tty-bcd+)
(defparameter *tty-host-echo* 0)
(defparameter *chan-int-mask* 0)

(defparameter *tty-out* (make-array 1024 :element-type 'u8 :initial-element 0))
(defparameter *tty-out-len* 0)
(defparameter *pt-in-buf* (make-array 1024 :element-type 'u8 :initial-element 0))
(defparameter *pt-in-pos* 0)
(defparameter *pt-in-len* 0)
(defparameter *pt-out-buf* (make-array 1024 :element-type 'u8 :initial-element 0))
(defparameter *pt-out-len* 0)
(defparameter *card-in-buf* (make-array 1024 :element-type 'u8 :initial-element 0))
(defparameter *card-in-pos* 0)
(defparameter *card-in-len* 0)

;; 18-bit buffered data channels 1..6 (index 0 unused)
(defparameter *chan-active* (make-array 7 :element-type 'u8 :initial-element 0))
(defparameter *chan-done*   (make-array 7 :element-type 'u8 :initial-element 0))
(defparameter *chan-equip*  (make-array 7 :element-type 'u8 :initial-element 0))
(defparameter *chan-cur*    (make-array 7 :element-type 'u32 :initial-element 0))
(defparameter *chan-lwa*    (make-array 7 :element-type 'u32 :initial-element 0))

(defun c3300-word (a)
  "read 24-bit word from 18-bit physical core storage address A (0..262143)"
  (declare (type u32 a))
  (logand (mem-read 32 (* 4 (logand a #x3FFFF)) :be) #xFFFFFF))

(defun c3300-set-word (a v)
  "write 24-bit word V to 18-bit physical core storage address A (0..262143)"
  (declare (type u32 a v))
  (mem-write 32 (* 4 (logand a #x3FFFF)) (logand v #xFFFFFF) :be)
  nil)

(defun c3300-bcd-to-ascii (c)
  "convert 6-bit CDC internal BCD code C (0..63) to ASCII byte"
  (declare (type u8 c))
  (let ((v (logand c 63)))
    (declare (type u8 v))
    (cond
      ((and (>= v #o00) (<= v #o11)) (+ 48 v))            ; '0'..'9'
      ((and (>= v #o21) (<= v #o31)) (+ 65 (- v #o21)))   ; 'A'..'I'
      ((and (>= v #o41) (<= v #o51)) (+ 74 (- v #o41)))   ; 'J'..'R'
      ((and (>= v #o62) (<= v #o71)) (+ 83 (- v #o62)))   ; 'S'..'Z'
      ((= v #o60) 32)                                     ; ' '
      ((= v #o73) 44)                                     ; ','
      ((= v #o33) 46)                                     ; '.'
      ((= v #o52) 33)                                     ; '!'
      ((= v #o53) 36)                                     ; '$'
      ((= v #o54) 42)                                     ; '*'
      ((= v #o20) 43)                                     ; '+'
      ((= v #o40) 45)                                     ; '-'
      ((= v #o61) 47)                                     ; '/'
      ((= v #o13) 61)                                     ; '='
      ((= v #o74) 40)                                     ; '('
      ((= v #o34) 41)                                     ; ')'
      ((= v #o14) 10)                                     ; '\n'
      (t 32))))

(defun c3300-tty-emit (ch)
  (declare (type u8 ch))
  (when (< *tty-out-len* 1024)
    (setf (aref *tty-out* *tty-out-len*) ch)
    (setq *tty-out-len* (+ *tty-out-len* 1)))
  (when (= *tty-host-echo* 1)
    (host-write-char ch))
  nil)

(defun c3300-tty-reset ()
  (setq *tty-out-len* 0 *pt-out-len* 0)
  nil)

(defun c3300-pt-load-bytes (buf len)
  "load LEN bytes from guest scratch BUF into the paper tape reader buffer"
  (declare (type u32 buf len))
  (let ((n (min len 1024)))
    (declare (type u32 n))
    (dotimes (i n)
      (setf (aref *pt-in-buf* i) (mem-read 8 (+ buf i))))
    (setq *pt-in-pos* 0 *pt-in-len* n))
  nil)

(defun c3300-card-load-bytes (buf len)
  "load LEN bytes from guest scratch BUF into the card reader buffer"
  (declare (type u32 buf len))
  (let ((n (min len 1024)))
    (declare (type u32 n))
    (dotimes (i n)
      (setf (aref *card-in-buf* i) (mem-read 8 (+ buf i))))
    (setq *card-in-pos* 0 *card-in-len* n))
  nil)

(defun c3300-io-reset ()
  (setq *selected-equip* +equip-tty-bcd+
        *chan-int-mask* 0
        *tty-out-len* 0
        *pt-out-len* 0)
  (dotimes (c 7)
    (setf (aref *chan-active* c) 0
          (aref *chan-done* c) 0
          (aref *chan-equip* c) +equip-tty-bcd+
          (aref *chan-cur* c) 0
          (aref *chan-lwa* c) 0))
  nil)

(defun c3300-emit-word (equip w)
  "output one 24-bit word W to equipment EQUIP"
  (declare (type u8 equip) (type u32 w))
  (cond
    ((= equip +equip-tty-bcd+)
     (dotimes (k 4)
       (let ((code (logand (ash w (- (* 6 (- 3 k)))) 63)))
         (declare (type u8 code))
         (c3300-tty-emit (c3300-bcd-to-ascii code)))))
    ((= equip +equip-tty-ascii+)
     (c3300-tty-emit (logand w #x7F)))
    ((= equip +equip-pt-punch+)
     (when (< *pt-out-len* 1024)
       (setf (aref *pt-out-buf* *pt-out-len*) (logand w #xFF))
       (setq *pt-out-len* (+ *pt-out-len* 1)))))
  nil)

(defun c3300-read-word (equip)
  "read one 24-bit word from input equipment EQUIP -> word, or #xFFFFFFFF on EOF"
  (declare (type u8 equip))
  (cond
    ((and (= equip +equip-pt-read+) (< *pt-in-pos* *pt-in-len*))
     (let ((b (aref *pt-in-buf* *pt-in-pos*)))
       (declare (type u8 b))
       (setq *pt-in-pos* (+ *pt-in-pos* 1))
       (the u32 b)))
    ((and (= equip +equip-card-read+) (< *card-in-pos* *card-in-len*))
     (let ((b (aref *card-in-buf* *card-in-pos*)))
       (declare (type u8 b))
       (setq *card-in-pos* (+ *card-in-pos* 1))
       (the u32 b)))
    (t #xFFFFFFFF)))

(defun c3300-tick-channels ()
  "advance active 18-bit buffered data channels 1..6 by one 24-bit word transfer per CPU step"
  (loop for c from 1 to 6 do
    (when (= (aref *chan-active* c) 1)
      (let ((cur (aref *chan-cur* c))
            (lwa (aref *chan-lwa* c))
            (eqp (aref *chan-equip* c)))
        (declare (type u32 cur lwa) (type u8 eqp))
        (if (= cur lwa)
            (setf (aref *chan-active* c) 0
                  (aref *chan-done* c) 1)
            (if (= (logand c 1) 1)
                (let ((w (c3300-read-word eqp)))
                  (declare (type u32 w))
                  (if (= w #xFFFFFFFF)
                      (setf (aref *chan-active* c) 0
                            (aref *chan-done* c) 1)
                      (progn
                        (c3300-set-word cur w)
                        (let ((next (logand (+ cur 1) #x3FFFF)))
                          (declare (type u32 next))
                          (setf (aref *chan-cur* c) next)
                          (when (= next lwa)
                            (setf (aref *chan-active* c) 0
                                  (aref *chan-done* c) 1))))))
                (progn
                  (c3300-emit-word eqp (c3300-word cur))
                  (let ((next (logand (+ cur 1) #x3FFFF)))
                    (declare (type u32 next))
                    (setf (aref *chan-cur* c) next)
                    (when (= next lwa)
                      (setf (aref *chan-active* c) 0
                            (aref *chan-done* c) 1)))))))))
  nil)

;;; ---- ISA.CDC48 equipment, PIF & bank-control hooks (XSPE_CDC48_IO OFF) ----------------------

(in-package :isa.cdc48)

(defun cdc48-exf-select (cpu code)
  (declare (type cdc48 cpu) (type (unsigned-byte 32) code))
  (cond
    ((= code #o0010) (setq sys.cdc3300::*selected-equip* sys.cdc3300::+equip-tty-bcd+))
    ((= code #o0011) (setq sys.cdc3300::*selected-equip* sys.cdc3300::+equip-tty-ascii+))
    ((= code #o0020) (setq sys.cdc3300::*selected-equip* sys.cdc3300::+equip-pt-read+))
    ((= code #o0030) (setq sys.cdc3300::*selected-equip* sys.cdc3300::+equip-pt-punch+))
    ((= code #o0034) (setq sys.cdc3300::*selected-equip* sys.cdc3300::+equip-card-read+))
    ((and (>= code #o0040) (<= code #o0047))
     (setq sys.cdc3300::*chan-int-mask* (logand code 7)))
    ;; Unpaged bank registers OB / IB
    ((and (>= code #o0050) (<= code #o0057))
     (setf (cdc48-ob cpu) (logand code 7)))
    ((and (>= code #o0060) (<= code #o0067))
     (setf (cdc48-ib cpu) (logand code 7)))
    ;; Unpaged Storage Protect Bounds: A = 18-bit lower bound, Q = 18-bit upper bound
    ((= code #o0100)
     (setf (cdc48-bounds-lo cpu) (logand (aref (cdc48-r cpu) 0) #x3FFFF)
           (cdc48-bounds-hi cpu) (logand (aref (cdc48-r cpu) 1) #x3FFFF)
           (cdc48-protect cpu) 1))
    ((= code #o0101)
     (setf (cdc48-protect cpu) 0
           (cdc48-fault cpu) (logand (cdc48-fault cpu) (logxor #xFF +fault-bounds+))))
    ;; CDC 3300 Page Index File (PIF): #o0120..#o0137 loads entry 0..15 from A
    ((and (>= code #o0120) (<= code #o0137))
     (let ((slot (logand (- code #o0120) 15))
           (val (logand (aref (cdc48-r cpu) 0) #x1FF)))
       (declare (type (unsigned-byte 8) slot) (type (unsigned-byte 16) val))
       (setf (aref (cdc48-pif cpu) slot) val)))
    ;; Enable / disable PIF relocation (3311 Multiprogramming Module)
    ((= code #o0140)
     (setf (cdc48-reloc cpu) 1))
    ((= code #o0141)
     (setf (cdc48-reloc cpu) 0)))
  nil)

(defun cdc48-exf-sense (cpu code)
  (declare (type cdc48 cpu) (type (unsigned-byte 32) code))
  (cond
    ((= code #o0150)
     (the (unsigned-byte 32) (if (/= (logand (cdc48-fault cpu) +fault-bounds+) 0) 1 0)))
    ((= code #o0151)
     (the (unsigned-byte 32) (if (= (logand (cdc48-fault cpu) +fault-bounds+) 0) 1 0)))
    ((= code #o0210) (the (unsigned-byte 32) 1))
    ((= code #o0220)
     (the (unsigned-byte 32) (if (< sys.cdc3300::*pt-in-pos* sys.cdc3300::*pt-in-len*) 1 0)))
    ((= code #o0234)
     (the (unsigned-byte 32) (if (< sys.cdc3300::*card-in-pos* sys.cdc3300::*card-in-len*) 1 0)))
    ((and (>= code #o0201) (<= code #o0206))
     (let* ((ch (- code #o0200))
            (d (aref sys.cdc3300::*chan-done* ch)))
       (declare (type (unsigned-byte 8) ch d))
       (setf (aref sys.cdc3300::*chan-done* ch) 0)
       (the (unsigned-byte 32) d)))
    (t (the (unsigned-byte 32) 0))))

(defun cdc48-transfer (cpu kind m n)
  (declare (type cdc48 cpu) (type (unsigned-byte 32) kind m n))
  (cond
    ;; Buffered 18-bit channels 1..6: two-word BCW at logical M (FWA) and M+1 (LWA)
    ((and (>= kind 1) (<= kind 6))
     (let* ((pa0 (cdc48-translate24 cpu (logand m #x7FFF) 0))
            (pa1 (cdc48-translate24 cpu (logand (+ m 1) #x7FFF) 0))
            (fwa (logand (sys.cdc3300::c3300-word pa0) #x3FFFF))
            (lwa (logand (sys.cdc3300::c3300-word pa1) #x3FFFF))
            (eqp (if (= (logand kind 1) 1)
                     (if (= sys.cdc3300::*selected-equip* sys.cdc3300::+equip-card-read+)
                         sys.cdc3300::+equip-card-read+
                         sys.cdc3300::+equip-pt-read+)
                     (if (or (= sys.cdc3300::*selected-equip* sys.cdc3300::+equip-tty-bcd+)
                             (= sys.cdc3300::*selected-equip* sys.cdc3300::+equip-tty-ascii+)
                             (= sys.cdc3300::*selected-equip* sys.cdc3300::+equip-pt-punch+))
                         sys.cdc3300::*selected-equip*
                         sys.cdc3300::+equip-tty-bcd+))))
       (declare (type (unsigned-byte 32) pa0 pa1 fwa lwa) (type (unsigned-byte 8) eqp))
       (setf (aref sys.cdc3300::*chan-cur* kind) fwa
             (aref sys.cdc3300::*chan-lwa* kind) lwa
             (aref sys.cdc3300::*chan-equip* kind) eqp
             (aref sys.cdc3300::*chan-done* kind) 0
             (aref sys.cdc3300::*chan-active* kind) (if (= fwa lwa) 0 1))
       (when (= fwa lwa)
         (setf (aref sys.cdc3300::*chan-done* kind) 1))
       (the (unsigned-byte 32) 1)))
    ;; INP (kind 8): synchronous input of N 24-bit words into logical M..M+N-1
    ((= kind 8)
     (let ((ok 1))
       (declare (type (unsigned-byte 32) ok))
       (dotimes (i n)
         (let ((la (logand (+ m i) #x7FFF)))
           (declare (type (unsigned-byte 32) la))
           (when (= (cdc48-pif-check cpu la 1) 0)
             (setq ok 0)
             (return))
           (let ((w (sys.cdc3300::c3300-read-word sys.cdc3300::*selected-equip*)))
             (declare (type (unsigned-byte 32) w))
             (if (= w #xFFFFFFFF)
                 (progn (setq ok 0) (return))
                 (sys.cdc3300::c3300-set-word (cdc48-translate24 cpu la 0) w)))))
       (the (unsigned-byte 32) ok)))
    ;; OUT (kind 9): synchronous output of N 24-bit words from logical M..M+N-1
    ((= kind 9)
     (let ((ok 1))
       (declare (type (unsigned-byte 32) ok))
       (dotimes (i n)
         (let ((la (logand (+ m i) #x7FFF)))
           (declare (type (unsigned-byte 32) la))
           (when (= (cdc48-pif-check cpu la 0) 0)
             (setq ok 0)
             (return))
           (sys.cdc3300::c3300-emit-word sys.cdc3300::*selected-equip*
                                         (sys.cdc3300::c3300-word (cdc48-translate24 cpu la 0)))))
       (the (unsigned-byte 32) ok)))
    (t (the (unsigned-byte 32) 0))))

(defun cdc48-channel-active (cpu c)
  (declare (type cdc48 cpu) (type (unsigned-byte 32) c) (ignore cpu))
  (if (and (>= c 1) (<= c 6))
      (the (unsigned-byte 32) (aref sys.cdc3300::*chan-active* c))
      (the (unsigned-byte 32) 0)))

(in-package :sys.cdc3300)
