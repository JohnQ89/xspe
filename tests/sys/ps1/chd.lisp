;;;; chd.lisp - PS1 disc image reader (src/sys/ps1/disc.lisp) over a multi-track CHD v5 (cdzl + cdfl).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Builds a valid 2-track PS1 CHD v5:
;;;;   Track 1: MODE2_RAW, 20 frames (ISO 9660 PVD at sector 16, root dir at 18,
;;;;            SYSTEM.CNF at 19), compressed with cdzl, padded to 20 (multiple of 4)
;;;;   Track 2: AUDIO, 1 frame with 0 pregap, compressed with cdfl (real FLAC audio)
;;;; Opens it through PS1's DISC-OPEN, verifies track table, ISO 9660 DISC-ROOT
;;;; and SYSTEM.CNF read, and verifies CD-DA audio 16-bit big-endian -> little-endian
;;;; byte-swapping on Track 2!

(in-package :sys.ps1)

(defun check (label got want)
  (if (equal got want)
      (format t "ok ~A~%" label)
      (error "FAIL ~A: got ~S, want ~S" label got want)))

(defun p1-be16 (v) (list (ldb (byte 8 8) v) (ldb (byte 8 0) v)))
(defun p1-be24 (v) (list (ldb (byte 8 16) v) (ldb (byte 8 8) v) (ldb (byte 8 0) v)))
(defun p1-be32 (v) (list (ldb (byte 8 24) v) (ldb (byte 8 16) v) (ldb (byte 8 8) v) (ldb (byte 8 0) v)))
(defun p1-be48 (v) (loop for i from 5 downto 0 collect (ldb (byte 8 (* 8 i)) v)))
(defun p1-be64 (v) (loop for i from 7 downto 0 collect (ldb (byte 8 (* 8 i)) v)))
(defun p1-str (s) (loop for c across s collect (char-code c)))
(defun p1-hex (&rest parts)
  (let ((s (apply #'concatenate 'string parts)))
    (loop for i from 0 below (length s) by 2 collect (parse-integer s :start i :end (+ i 2) :radix 16))))

(defun p1-raw-deflate (octets)
  (let* ((top *stage-top*) (n (length octets))
         (src (stage-alloc (+ n 64))) (dst (stage-alloc (+ n 256))))
    (loop for b in octets for i from 0 do (mem-write 8 (+ src i) b))
    (let ((clen (deflate-fixed src n dst (+ n 256))))
      (when (< clen 0) (error "deflate-fixed failed: ~S" clen))
      (let ((out (loop for i below clen collect (mem-read 8 (+ dst i)))))
        (setq *stage-top* top)
        out))))

(defun p1-mode2-sector (user2048)
  "Wrap 2048 user bytes into a 2352-byte Mode 2 Form 1 raw sector."
  (let ((sec (make-array 2352 :element-type '(unsigned-byte 8) :initial-element 0)))
    (dotimes (i 10) (setf (aref sec (+ 1 i)) #xFF))
    (setf (aref sec 15) 2 (aref sec 18) 8 (aref sec 22) 8)
    (loop for b in user2048 for i from 0 do (setf (aref sec (+ 24 i)) b))
    (coerce sec 'list)))

(defun p1-cdzl-hunk (sec2352)
  (let* ((zb (p1-raw-deflate sec2352))
         (zs (p1-raw-deflate (make-list 96 :initial-element 0))))
    (append (list 0) (p1-be16 (length zb)) zb zs)))

(defun p1-crc16 (octets)
  (let ((crc #xFFFF))
    (dolist (b octets crc)
      (setq crc (lib::chd-crc16-byte crc b)))))

(stage-reset)

(let* ((pvd (make-list 2048 :initial-element 0))
       (root (make-list 2048 :initial-element 0))
       (cnf (make-list 2048 :initial-element 0))
       (zero-sec (p1-mode2-sector (make-list 2048 :initial-element 0)))
       (zero-sub (make-list 96 :initial-element 0)))
  (setf (nth 0 pvd) 1)
  (loop for c across "CD001" for i from 1 do (setf (nth i pvd) (char-code c)))
  (setf (nth (+ 156 6) pvd) 0 (nth (+ 156 7) pvd) 0 (nth (+ 156 8) pvd) 0 (nth (+ 156 9) pvd) 18)
  (setf (nth (+ 156 14) pvd) 0 (nth (+ 156 15) pvd) 0 (nth (+ 156 16) pvd) 8 (nth (+ 156 17) pvd) 0)
  (let* ((nm "SYSTEM.CNF;1") (rlen (+ 33 (length nm) (if (oddp (+ 33 (length nm))) 1 0))))
    (setf (nth 0 root) rlen
          (nth 6 root) 0 (nth 7 root) 0 (nth 8 root) 0 (nth 9 root) 19
          (nth 14 root) 0 (nth 15 root) 0 (nth 16 root) 0 (nth 17 root) 25
          (nth 32 root) (length nm))
    (loop for c across nm for i from 0 do (setf (nth (+ 33 i) root) (char-code c))))
  (loop for c across "BOOT = cdrom:\\SLUS_000.01" for i from 0 do (setf (nth i cnf) (char-code c)))
  ;; Build 21-hunk CHD v5 (hunkbytes=2448, 1 frame/hunk):
  ;;   Track 1: 19 frames? No, 20 frames (0..19, multiple of 4): 0..15,17 = zero, 16=PVD, 18=root, 19=SYSTEM.CNF
  ;;   Track 2: 1 frame at CHD frame 20 (CD-DA AUDIO compressed with real FLAC via cdfl!)
  (let* ((flac-raw
           (p1-hex
             "fff8791800024bda480000046508bb0cf110f893b295073e897360169fe5f8b616d5bd63fb5e2bde"
             "f3abc5fedf65a9626c8d1991888c4cc6c84c6cc6c463641b2108cc444344246909e6b6dffdf5e3fb"
             "ebe78f6bd5f556d2e5f3aebea23a1bc36846864c26624323322191908ccc864323190998959a5467"
             "9a2c5b156dfde7fd6acef7d75c5f0b1e75b6d9d2726cc98988d98cd0c8c44623321b1918c4423111"
             "8d89991b5422d6fe5b7ac5b0bed5fe2ffffa58b55e7ef67be4faa644ac8c8c884644213209999998"
             "88c66c43231910c9b1a42724a8ba78b2bdb5edf4b3c7bd6abdebd616d5f2ff354bb2356352232213"
             "31b613221b11b19088c4c36664223664c8a6aacb72c5e87f9fdef6feb56d7f1ebdebe2faa8b25d36"
             "8488c8cc8cc8866866c24323331a088c6125bcc0337efc71e76f597bbbe51f5efca7f1bfed410d09"
             "5436d11d455518546ad1c5000e6623c28f0a3aa8e0a3468bda28e887a19e840a063fd7fbbfc4fd4b"
             "e37ee0f52c0011d4e2bef676b7adfd33e7b72ef905c4be0b6f9776fb8bdb26d03643b06d7840018e"
             "8ad1d646b1b58faced6ceba75fdb18d9b6d636fdba8deaf017875c70e5440014ded1feadf66bbb1e"
             "16f2a7a4bd9bf08fa07ddff57fdca026834a16a87da272001d3a465d1b747451dd478d1dd47351b3"
             "464516544c50f342b505f4027f5bf49f708002061e03ec6f447937c1ddd0ec97553a2fcdbe5171a3"
             "867c00de86e8b6f3b548003081629afbd73eb63599ac7d636b275a5ae0d796c27649b45db46e4777"
             "9beb8002cd58a5c89e6173fba75d77edb77d3c65e70f567ba3e45f59fc77f07fe340ec003c3086ba"
             "22e8a8a2fe8d3a38a8eba3c28efa3ae8e1a34a8bfa29e88ba1a6845a072001ec4fc0fc6fd63e3fee"
             "7f55f9bbc63df2eda75dba71cfce60f2238a1c1cdf4c00172eb90db3ed13649b09d78eb835a5ac8d"
             "62eb1f59bad8d73ebf362bb33daa40017b0ba4de8f007869c6be517377a33d55eca7747c21e4ef46"
             "7b1fe03f3bfb94003eb1faf402d06142bd0f544c5167464d1b547351dd47851df473d1b7465516b4"
             "4dc003b58859a0ce809fecfeabeedf3ff837b33d21e52f0af75bb31d5ae8ef38794f000571b0e380"
             "bbd4dd3edf36afb35d8bebfb5d1ad9d676b1f58bac9d68eb7b5e1000625ac8b683b65dc66ee37cdc"
             "18e267213979cf8e9a75c7b61deef15f9a7d4f0004383c73ea9f89fdeffb2819a10a867a2228a5a2"
             "fa8d0a3828eaa3c28f0a3b28e280073e9183454d11d436d08f410ffd3f8bf92faf7c9bdd9eb1f3a7"
             "8dfbf1dbbebe4001428d02e63f2378abc21df76eff729b6bda3ec9f619af3d70eb4f595ac6d634001"
             "90cad7d736be7627b2fda8eddb73fbcddfe70bf8cbc9de6bf44ba9fd8dee5c001290e48f42fb0bdf9"
             "f36fb67e87fa5400d059429d0ef44a5163463d1b147351db000e6123be8e8a3728cca2de89da1fe8"
             "5da0de80dff07ebbef7f45f867b4bd2be5980024ddbb9d9feaff48f9cfcade39f0fb815bd9dd5ee0"
             "76b7b38d8d6c035d5ada800320d58fac6d646b435bbaeed826c7f67db61dc46ecf7c5c13e2371fb9"
             "6dcf28002891ad7da9ef4789bcc7ea1f6e7c5be9ff84fdc7f9e815a0f6864a2168a2a2ee001d0446"
             "f51d547851e147651c946b51854565121438d099412ffe7f93f98fb1fcae00086075bf9efc79dfee"
             "e0f60ba8bd07e66f24f8b7c26df9ef13731b6fda5ecaa000c4557b6b8f5a9acbd636b1b597ad5d72"
             "6be361fb2dda66dcb737bc8dfbf0aa000af264bf347a19d4aec3f717c09e42f3ffaefdeff30fb3fe"
             "73f99ffda09e85080076f9127457518946bd1cb476d1e1477d1d146f519d45d514144150c341dd02"
             "301e48"))
         (s16 (p1-mode2-sector pvd)) (b16 (p1-cdzl-hunk s16))
         (s18 (p1-mode2-sector root)) (b18 (p1-cdzl-hunk s18))
         (s19 (p1-mode2-sector cnf)) (b19 (p1-cdzl-hunk s19))
         (b0  (p1-cdzl-hunk zero-sec))
         (b20 (append flac-raw (p1-raw-deflate zero-sub)))
         (c20 (let* ((top *stage-top*) (s (stage-alloc 2048)) (d (stage-alloc 2448)))
                (loop for b in flac-raw for i from 0 do (mem-write 8 (+ s i) b))
                (flac-decode s (length flac-raw) d 588 16 1)
                (guest-zero (+ d 2352) 96)
                (let ((c (chd-crc16 d 2448))) (setq *stage-top* top) c)))
         ;; Metadata: Track 1 (20 frames MODE2_RAW), Track 2 (1 frame AUDIO)
         (m1 (p1-str "TRACK:1 TYPE:MODE2_RAW SUBTYPE:NONE FRAMES:20 PREGAP:0 PGTYPE:MODE2 PGSUB:NONE POSTGAP:0"))
         (m2 (p1-str "TRACK:2 TYPE:AUDIO SUBTYPE:NONE FRAMES:1 PREGAP:0 PGTYPE:AUDIO PGSUB:NONE POSTGAP:0"))
         (m1-off 124)
         (m2-off (+ m1-off 16 (length m1)))
         (data-start (+ m2-off 16 (length m2)))
         (meta-bytes (append (p1-be32 #x43485432) (p1-be32 (logior #x01000000 (length m1))) (p1-be64 m2-off) m1
                             (p1-be32 #x43485432) (p1-be32 (logior #x01000000 (length m2))) (p1-be64 0) m2))
         (blobs (list b0 b16 b18 b19 b20))
         (data-bytes (apply #'append blobs))
         (map-off (+ data-start (length data-bytes)))
         ;; Compressed v5 map: uniform 4-bit Huffman for 16 symbols
         (bits nil) (curb 0) (nb 0) (rawmap nil))
    (flet ((putb (val n)
             (loop for i from (- n 1) downto 0 do
               (setq curb (logior (ash curb 1) (logand (ash val (- i)) 1)) nb (+ nb 1))
               (when (= nb 8) (push curb bits) (setq curb 0 nb 0)))))
      (dotimes (s 16) (putb 4 4))
      ;; 21 hunks: 0=cdzl(b0), 1..15=SELF(0), 16=cdzl(b16), 17=SELF(0), 18=cdzl(b18), 19=cdzl(b19), 20=cdfl(b20)
      (putb 0 4)
      (dotimes (k 15) (putb 5 4))
      (putb 0 4) (putb 5 4) (putb 0 4) (putb 0 4) (putb 1 4)
      ;; Pass 2
      (let ((co data-start))
        (flet ((emit-c (comp blen crc)
                 (putb blen 16) (putb crc 16)
                 (setq rawmap (append rawmap (list comp) (p1-be24 blen) (p1-be48 co) (p1-be16 crc))
                       co (+ co blen)))
               (emit-self (idx)
                 (putb idx 8)
                 (setq rawmap (append rawmap (list 5) (p1-be24 0) (p1-be48 idx) (p1-be16 0)))))
          (emit-c 0 (length b0) (p1-crc16 (append zero-sec zero-sub)))
          (dotimes (k 15) (emit-self 0))
          (emit-c 0 (length b16) (p1-crc16 (append s16 zero-sub)))
          (emit-self 0)
          (emit-c 0 (length b18) (p1-crc16 (append s18 zero-sub)))
          (emit-c 0 (length b19) (p1-crc16 (append s19 zero-sub)))
          (emit-c 1 (length b20) c20)))
      (when (> nb 0) (push (ash curb (- 8 nb)) bits))
      (let* ((mbits (nreverse bits))
             (mhdr (append (p1-be32 (length mbits)) (p1-be48 data-start)
                           (p1-be16 (p1-crc16 rawmap)) (list 16 8 8 0)))
             (hdr (append (p1-str "MComprHD") (p1-be32 124) (p1-be32 5)
                          (p1-be32 +chd-codec-cdzl+) (p1-be32 +chd-codec-cdfl+) (p1-be32 0) (p1-be32 0)
                          (p1-be64 (* 21 2448)) (p1-be64 map-off) (p1-be64 m1-off)
                          (p1-be32 2448) (p1-be32 2448)
                          (make-list 60 :initial-element 0))))
        (ref-host-file-put "/t/ps1game.chd" (append hdr meta-bytes data-bytes mhdr mbits))))))

;; Open via PS1's disc-open and verify ISO 9660 + CD-DA audio byte-swap!
(setq *ref-host-args* (list "/t/ps1game.chd"))
(check "ps1 disc-open chd" (disc-open 0) 0)
(check "ps1 chd tracks" *disc-tracks* 2)
(check "ps1 tr1 start" (disc-track-start 1) 150)
(check "ps1 tr1 type mode2" (disc-track-type 1) 0)
(check "ps1 tr2 start" (disc-track-start 2) 170)
(check "ps1 tr2 type audio" (disc-track-type 2) 2)
(check "ps1 disc end" (disc-end-lba) 171)
(check "ps1 disc-root" (disc-root) 0)
(check "ps1 lookup SYSTEM.CNF" (iso-lookup-literal "SYSTEM.CNF") 0)
(let ((buf (stage-alloc 4096)))
  (iso-read *iso-file-lba* 2048 buf)
  (check "ps1 SYSTEM.CNF content"
         (coerce (loop for i below 25 collect (code-char (mem-read 8 (+ buf i)))) 'string)
         "BOOT = cdrom:\\SLUS_000.01")
  ;; Read Track 2 CD-DA audio sector (absolute LBA 170) -> must be little-endian PCM (CRC32 0x7A144442)!
  (check "ps1 read track 2 audio" (disc-read-sector 170 buf) 2)
  (check "ps1 audio swapped to LE" (crc32 buf 2352) #x7A144442))
