;;;; spp.lisp - spp_verifier's decryption of a profile (SPP) in place, with the user's keys from --keys.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; ss_server2's profile manager gives spp_verifier the profile (default.spp)
;;;; in the module's buffer (appldr.lisp). The profile is an SCE container of
;;;; type 4, encrypted as a SELF is: after the SCE header, the metadata info
;;;; (a 128-bit key and IV, each with 16 bytes of zero padding) is AES-256-CBC
;;;; with the profile key pair (ERK, RIV); that key and IV decrypt (AES-128-CTR)
;;;; the metadata header, the section headers and the data keys up to the
;;;; header's size; each section with encryption 3 is then AES-128-CTR with
;;;; its own key and IV from that table. Layout facts as in the loader's
;;;; self.lisp ([RPCS3] Crypto/unself.h); the profile's header type 4 is read
;;;; from Rebug 4.84.2's default.spp.
;;;;
;;;; After the module, ss_server2 reads the profile's content in the clear
;;;; (iimgr parses it; with the content still encrypted iimgr fails, ss_server2
;;;; exits and pme_init powers the console off). So the module leaves each
;;;; section decrypted in its place in the buffer, and the SCE header as it
;;;; was *(our reading of ss_server2 0x8000CF30: what else the module writes
;;;; is not known, unverified)*. The signature is not checked.
;;;;
;;;; The key pair comes from the user's keys file (--keys FILE, lines
;;;; "name = hex", lib's keyfile.lisp): spp_erk (32 bytes) and spp_riv (16)
;;;; *(the names are our choice)*. The kit holds no key. Without them, or
;;;; when the metadata does not decrypt (its padding is not zero), the
;;;; profile stays as it was, named, and the module stops with 0x10, which
;;;; ss_server2 takes as its error 17 (ss_server2 0x8000CCFC) *(our choice)*.
;;;;
;;;; (spp-keys-load given): the keys file of --keys (GIVEN 1), read at the boot.
;;;; (spp-decrypt n buf size) -> 1 when the profile of SIZE bytes at the
;;;; process address BUF is decrypted; 0 when it is not (said); -1 when an
;;;; address faulted (the MFC's fault is raised; the work waits for MFC_CNTL R).

(in-package :sys.ps3.hw)

(declaim (type u32 *opt-keys*))

(defconstant +spp-type+ 4)                  ; the SCE header's type of a profile
(defconstant +spp-max+ #x40000)             ; the largest profile taken (our choice)
(defconstant +spp-fail+ #x10)               ; the stop code when the profile is not decrypted (our choice)

(declaim (type (simple-array (unsigned-byte 8) (32)) *spp-erk*)
         (type (simple-array (unsigned-byte 8) (16)) *spp-riv*)
         (type u32 *spp-key*))
(defparameter *spp-erk* (make-array 32 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *spp-riv* (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *spp-key* 0)                  ; 1 when both keys were read

(defun spp-key-bytes (text len which out)
  "key WHICH (0 spp_erk, 32 bytes; 1 spp_riv, 16) of the staged keys file into OUT -> 1, or 0 (said)"
  (declare (type u32 text len which out))
  (let ((r (if (= which 0)
               (keyfile-find-name text len "spp_erk" out 32)
               (keyfile-find-name text len "spp_riv" out 16))))
    (declare (type (signed-byte 32) r))
    (cond ((= r 1) 1)
          ((and (= r 0) (= which 0)) (say 0 "ps3: keys: no spp_erk line") 0)
          ((= r 0) (say 0 "ps3: keys: no spp_riv line") 0)
          ((= which 0) (say 0 "ps3: keys: spp_erk is not 32 bytes of hex") 0)
          (t (say 0 "ps3: keys: spp_riv is not 16 bytes of hex") 0))))

(defun spp-keys-load (given)
  "the profile key pair from the keys file of --keys, when GIVEN is 1"
  (declare (type u32 given))
  (setq *spp-key* 0)
  (dotimes (i 32) (setf (aref *spp-erk* i) 0))
  (dotimes (i 16) (setf (aref *spp-riv* i) 0))
  (when (= given 1)
    (let* ((top *stage-top*) (path (stage-alloc 4096)) (plen (host-arg *opt-keys* path 4000)))
      (declare (type u32 top path) (type s32 plen))
      (let ((text (if (< plen 0) 0 (keyfile-stage path plen #x100000))))
        (declare (type u32 text))
        (if (= text 0)
            (say 0 "ps3: keys: the keys file cannot be read: profiles stay encrypted")
            (let* ((n *keyfile-len*) (b (stage-alloc 48))
                   (ok (logand (spp-key-bytes text n 0 b) (spp-key-bytes text n 1 (+ b 32)))))
              (declare (type u32 n b ok))
              (when (= ok 1)
                (dotimes (i 32) (setf (aref *spp-erk* i) (mem-read 8 (+ b i))))
                (dotimes (i 16) (setf (aref *spp-riv* i) (mem-read 8 (+ b 32 i))))
                (setq *spp-key* 1)
                (say 1 "ps3: keys: the profile key pair (spp_erk, spp_riv) read"))
              (dotimes (i 48) (mem-write 8 (+ b i) 0))
              (guest-zero text n))))
      (setq *stage-top* top)))
  nil)

(defun spp-open (p size)
  "the staged profile at P (SIZE bytes): its metadata decrypted in place -> the address of its metadata
   header, or 0 (said)"
  (declare (type u32 p size))
  (let* ((meta (mem-read 32 (+ p 12))) (hsize (mem-read 64 (+ p 16))) (info (+ p #x20 meta)))
    (declare (type u32 meta info) (type u64 hsize))
    (cond ((or (/= (mem-read 32 p) #x53434500) (/= (mem-read 16 (+ p 10)) +spp-type+))
           (say 0 "ps3: spp_verifier: the buffer holds no profile (no SCE header of type 4)") 0)
          ((or (> hsize size) (> (+ #x20 meta 96) hsize))
           (say 0 "ps3: spp_verifier: the profile's header size " (hex hsize 0) " is not in its " (hex size 0)
                " bytes")
           0)
          (t
           (aes-set-key-table *spp-erk* 0 256)
           (aes-set-iv-table *spp-riv* 0)
           (aes-cbc-decrypt info 64)
           (if (or (/= (mem-read 64 (+ info 16)) 0) (/= (mem-read 64 (+ info 24)) 0)
                   (/= (mem-read 64 (+ info 48)) 0) (/= (mem-read 64 (+ info 56)) 0))
               (progn (say 0 "ps3: spp_verifier: the profile's metadata does not decrypt (spp_erk, spp_riv?)") 0)
               (progn
                 (aes-set-key info 128)
                 (aes-set-iv (+ info 32))
                 (aes-ctr (+ info 64) (- (wrap 32 hsize) (+ #x20 meta 64)))
                 (+ info 64)))))))

(defun spp-sections (p size headers)
  "the sections the metadata header at HEADERS lists, decrypted in the staged profile at P -> 1, or 0 (said)"
  (declare (type u32 p size headers))
  (let* ((count (mem-read 32 (+ headers 12))) (nkeys (mem-read 32 (+ headers 16)))
         (sections (+ headers 32)) (keys (+ sections (* 48 count))))
    (declare (type u32 count nkeys sections keys))
    (if (or (> count 64) (> nkeys 256) (> (+ (- keys p) (* 16 nkeys)) size))
        (progn (say 0 "ps3: spp_verifier: the profile's section table is not in its header") 0)
        (let ((ok 1))
          (declare (type u32 ok))
          (dotimes (i count ok)
            (let* ((s (+ sections (* 48 i))) (off (mem-read 64 s)) (n (mem-read 64 (+ s 8)))
                   (k (mem-read 32 (+ s 36))) (v (mem-read 32 (+ s 40))))
              (declare (type u32 s k v) (type u64 off n))
              (cond ((> (+ off n) size)
                     (say 0 "ps3: spp_verifier: section " (udec i) " is not in the profile")
                     (setq ok 0) (return 0))
                    ((= (mem-read 32 (+ s 44)) 2)
                     (say 0 "ps3: spp_verifier: section " (udec i) " is compressed, which is not described")
                     (setq ok 0) (return 0))
                    ((= (mem-read 32 (+ s 32)) 3)
                     (if (or (>= k nkeys) (>= v nkeys))
                         (progn (say 0 "ps3: spp_verifier: section " (udec i) " names no key") (setq ok 0) (return 0))
                         (progn (aes-set-key (+ keys (* 16 k)) 128)
                                (aes-set-iv (+ keys (* 16 v)))
                                (aes-ctr (+ p (wrap 32 off)) (wrap 32 n))))))))))))

(defun spp-put (n buf p headers)
  "each section of the decrypted profile staged at P written back to the buffer at BUF"
  (declare (type u32 n p headers) (type u64 buf))
  (let* ((count (mem-read 32 (+ headers 12))) (sections (+ headers 32)))
    (declare (type u32 count sections))
    (dotimes (i count)
      (let* ((s (+ sections (* 48 i))) (off (wrap 32 (mem-read 64 s))) (sz (wrap 32 (mem-read 64 (+ s 8)))))
        (declare (type u32 s off sz))
        (dotimes (j sz) (mfc-write n (+ buf off j) 1 (mem-read 8 (+ p off j)))))))
  nil)

(defun spp-decrypt (n buf size)
  (declare (type u32 n size) (type u64 buf))
  (cond ((= *spp-key* 0)
         (say 0 "ps3: spe " (udec n) ": spp_verifier: no profile key pair (--keys with spp_erk and spp_riv): "
              "the profile stays encrypted")
         0)
        ((or (< size #x100) (> size +spp-max+))
         (say 0 "ps3: spe " (udec n) ": spp_verifier: a profile of " (hex size 0) " bytes is not taken") 0)
        ((= (mfc-reach n buf size 1 2) 0) -1)
        (t
         (let* ((top *stage-top*) (p (stage-alloc size)) (r 0))
           (declare (type u32 top p) (type s32 r))
           (dotimes (i size) (mem-write 8 (+ p i) (mfc-read n (+ buf i) 1)))
           (let ((headers (spp-open p size)))
             (declare (type u32 headers))
             (when (and (/= headers 0) (= (spp-sections p size headers) 1))
               (spp-put n buf p headers)
               (say 1 "ps3: spe " (udec n) ": spp_verifier decrypts the profile at " (hex buf 8) " ("
                    (hex size 0) " bytes, its sections decrypted: " (udec (mem-read 32 (+ headers 12)))
                    "; its signature is not checked)")
               (setq r 1)))
           (guest-zero p size)
           (setq *stage-top* top)
           r))))
