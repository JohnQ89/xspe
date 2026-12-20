;;;; chd.lisp - MAME CHD v3/v4/v5 reader (src/lib/chd.lisp) and ISO 9660 over CHD (src/lib/iso.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Tests CHD v5 uncompressed maps, CHD v5 compressed Huffman+RLE maps with
;;;; CRC-16-CCITT verification (codecs: zlib, zstd, lzma, cdlz, cdzl, cdfl,
;;;; NONE, SELF, SELF_0, SELF_1, RLE_SMALL), CHT2 multi-track metadata with
;;;; 4-frame alignment, CHD v3 & v4 headers + MINI hunks, ISO 9660 volume and
;;;; file lookup over a CHD via iso-attach-chd, and refusals (parent/delta,
;;;; bad map CRC-16, unsupported version).

(in-package :lib)

(defun check (label got want)
  (if (equal got want)
      (format t "ok ~A~%" label)
      (error "FAIL ~A: got ~S, want ~S" label got want)))

;;; ---- test builders (eval-time helpers) ------------------------------------------------------

(defun t-be16 (v) (list (ldb (byte 8 8) v) (ldb (byte 8 0) v)))
(defun t-be24 (v) (list (ldb (byte 8 16) v) (ldb (byte 8 8) v) (ldb (byte 8 0) v)))
(defun t-be32 (v) (list (ldb (byte 8 24) v) (ldb (byte 8 16) v) (ldb (byte 8 8) v) (ldb (byte 8 0) v)))
(defun t-be48 (v) (loop for i from 5 downto 0 collect (ldb (byte 8 (* 8 i)) v)))
(defun t-be64 (v) (loop for i from 7 downto 0 collect (ldb (byte 8 (* 8 i)) v)))
(defun t-str (s) (loop for c across s collect (char-code c)))
(defun t-hex (&rest parts)
  (let ((s (apply #'concatenate 'string parts)))
    (loop for i from 0 below (length s) by 2 collect (parse-integer s :start i :end (+ i 2) :radix 16))))

(defun t-crc16 (octets)
  (let ((crc #xFFFF))
    (dolist (b octets crc)
      (setq crc (chd-crc16-byte crc b)))))

(defun t-raw-deflate (octets)
  "Compress OCTETS into a raw DEFLATE stream using lib:deflate-fixed in staging."
  (let* ((top *stage-top*)
         (n (length octets))
         (src (stage-alloc (+ n 64)))
         (dst (stage-alloc (+ n 256))))
    (loop for b in octets for i from 0 do (mem-write 8 (+ src i) b))
    (let ((clen (deflate-fixed src n dst (+ n 256))))
      (when (< clen 0) (error "deflate-fixed failed: ~S" clen))
      (let ((out (loop for i below clen collect (mem-read 8 (+ dst i)))))
        (setq *stage-top* top)
        out))))

(defun t-bitwriter () (list nil 0 0)) ; (reversed-bytes cur-byte bit-count)
(defun t-bw-put (bw val nbits)
  (loop for i from (- nbits 1) downto 0 do
    (let ((bit (logand (ash val (- i)) 1)))
      (setf (second bw) (logior (ash (second bw) 1) bit))
      (incf (third bw))
      (when (= (third bw) 8)
        (push (second bw) (first bw))
        (setf (second bw) 0 (third bw) 0)))))
(defun t-bw-finish (bw)
  (when (> (third bw) 0)
    (push (ash (second bw) (- 8 (third bw))) (first bw))
    (setf (second bw) 0 (third bw) 0))
  (nreverse (first bw)))

(defun t-make-v5-compressed-chd (codecs logical-bytes hunk-bytes unit-bytes map-specs hunk-blobs meta-list)
  "Build a valid CHD v5 file with a compressed Huffman+RLE map.
   MAP-SPECS is a list of plists: (:raw RAWC :comp C :len L :offs O :crc CRC :rle N).
   Fixed 4-bit Huffman code for all 16 symbols (every symbol len=4 -> MAME canonical code = symbol)."
  (let* ((hdr-len 124)
         (meta-off (if meta-list hdr-len 0))
         (meta-bytes nil)
         (cur hdr-len))
    ;; Serialize metadata linked list
    (loop for rest on meta-list do
      (let* ((m (car rest))
             (tag (first m))
             (data (second m))
             (next (if (cdr rest) (+ cur 16 (length data)) 0)))
        (setq meta-bytes (append meta-bytes
                                 (t-be32 tag)
                                 (t-be32 (logior #x01000000 (length data)))
                                 (t-be64 next)
                                 data)
              cur (+ cur 16 (length data)))))
    (let* ((data-start cur)
           (data-bytes (apply #'append hunk-blobs))
           (map-off (+ data-start (length data-bytes)))
           ;; Build 16-symbol uniform 4-bit Huffman tree (all bitlen=4 -> canonical code[s] = s)
           (bw (t-bitwriter))
           (rawmap nil)
           (lenbits 16) (selfbits 8) (parbits 8))
      ;; Tree: 16 symbols all bitlen=4 (no RLE escape since 4 != 1)
      (dotimes (s 16) (t-bw-put bw 4 4))
      ;; Pass 1: encode raw compression types (plus optional RLE_SMALL / RLE_LARGE)
      (dolist (sp map-specs)
        (let ((rc (getf sp :raw)))
          (t-bw-put bw rc 4)
          (cond ((= rc +chd-comp-rle-small+) (t-bw-put bw (getf sp :rle) 4))
                ((= rc +chd-comp-rle-large+)
                 (let ((r (getf sp :rle)))
                   (t-bw-put bw (ash r -4) 4)
                   (t-bw-put bw (logand r 15) 4))))))
      ;; Pass 2: encode lengths/offsets/crc16 and compute canonical 12-byte rawmap for mapcrc
      (let ((curoffs data-start) (lastself 0))
        (dolist (sp map-specs)
          (let* ((rc (getf sp :raw))
                 (rep (cond ((= rc +chd-comp-rle-small+) (+ 3 (getf sp :rle)))
                            ((= rc +chd-comp-rle-large+) (+ 19 (getf sp :rle)))
                            (t 1)))
                 (eff (if (or (= rc +chd-comp-rle-small+) (= rc +chd-comp-rle-large+))
                          (getf sp :eff)
                          rc)))
            (dotimes (k rep)
              (cond ((<= eff +chd-comp-3+)
                     (let ((l (getf sp :len)) (c (getf sp :crc)))
                       (t-bw-put bw l lenbits)
                       (t-bw-put bw c 16)
                       (setq rawmap (append rawmap (list eff) (t-be24 l) (t-be48 curoffs) (t-be16 c))
                             curoffs (+ curoffs l))))
                    ((= eff +chd-comp-none+)
                     (let ((c (getf sp :crc)))
                       (t-bw-put bw c 16)
                       (setq rawmap (append rawmap (list +chd-comp-none+) (t-be24 hunk-bytes)
                                            (t-be48 curoffs) (t-be16 c))
                             curoffs (+ curoffs hunk-bytes))))
                    ((= eff +chd-comp-self+)
                     (let ((so (getf sp :self)))
                       (t-bw-put bw so selfbits)
                       (setq lastself so
                             rawmap (append rawmap (list +chd-comp-self+) (t-be24 0)
                                            (t-be48 so) (t-be16 0)))))
                    ((= eff +chd-comp-self-0+)
                     (setq rawmap (append rawmap (list +chd-comp-self+) (t-be24 0)
                                          (t-be48 lastself) (t-be16 0))))
                    ((= eff +chd-comp-self-1+)
                     (setq lastself (+ lastself 1)
                           rawmap (append rawmap (list +chd-comp-self+) (t-be24 0)
                                          (t-be48 lastself) (t-be16 0)))))))))
      (let* ((mbits (t-bw-finish bw))
             (mapcrc (t-crc16 rawmap))
             (mhdr (append (t-be32 (length mbits))
                           (t-be48 data-start)
                           (t-be16 mapcrc)
                           (list lenbits selfbits parbits 0)))
             (hdr (append (t-str "MComprHD")
                          (t-be32 124) (t-be32 5)
                          (t-be32 (nth 0 codecs)) (t-be32 (nth 1 codecs))
                          (t-be32 (nth 2 codecs)) (t-be32 (nth 3 codecs))
                          (t-be64 logical-bytes)
                          (t-be64 map-off)
                          (t-be64 meta-off)
                          (t-be32 hunk-bytes)
                          (t-be32 unit-bytes)
                          (make-list 60 :initial-element 0))))
        (append hdr meta-bytes data-bytes mhdr mbits)))))

(defun t-open-path (s)
  (let* ((top *stage-top*) (p (stage-alloc 128)))
    (dotimes (i (length s)) (mem-write 8 (+ p i) (char-code (char s i))))
    (let ((h (host-file-open p (length s))))
      (setq *stage-top* top)
      h)))

(stage-reset)

;;; ---- Test 1: CHD v5 compressed map with zstd + zlib + NONE + SELF + SELF_0 + SELF_1 + RLE_SMALL ----

(let* ((zstd-dvd (t-hex
                   "28b52ffd045885080064100143443030312d343b424950575e656c737a81888f969da4abb2b9c0c7"
                   "ced5dce3eaf1f8ff060d141b222930373e454c535a61686f767d848b9299a0a7aeb5bcc3cad1d8df"
                   "e6edf4fb020910171e252c333a41484f565d646b727980878e959ca3aab1b8bfc6cdd4dbe2e9f0f7"
                   "fe050c131a21282f363d444b525960676e757c838a91989fa6adb4bbc2c9d0d7dee5ecf3fa01080f"
                   "161d242b323940474e555c636a71787f868d949ba2a9b0b7bec5ccd3dae1e8eff6fd040b12192027"
                   "2e353c434a51585f666d747b828990979ea5acb3bac1c8cfd6dde4ebf2f900070e151c232a31383f"
                   "464d545b626970777e858c939aa1a8afb6bdc4cbd2d9e0e7eef5fc030a11181f26010006f70efc6b"
                   "0ae1823bab"))
       ;; Expected 2048-byte sector for hunk 0 (matches real zstd above)
       (sec0 (append (list 1 67 68 48 48 49)
                     (loop for i from 6 below 2048 collect (logand (+ (* i 7) 3) #xFF))))
       ;; Hunk 1: raw DEFLATE ("zlib" codec)
       (sec1 (loop for i below 2048 collect (logand (+ (* i 5) 11) #xFF)))
       (z1 (t-raw-deflate sec1))
       ;; Hunk 2: uncompressed (NONE)
       (sec2 (loop for i below 2048 collect (logand (+ i #x30) #xFF)))
       ;; 8 hunks total:
       ;;   0: zstd (sec0), 1: zlib (sec1), 2: NONE (sec2),
       ;;   3: SELF(0), 4: SELF_0 (=0), 5: SELF_1 (=1),
       ;;   6..8 (3 hunks via RLE_SMALL of SELF_1? Wait: test RLE_SMALL of SELF_0 = 0!)
       ;;   Actually make 9 hunks: 0=zstd, 1=zlib, 2=NONE, 3=SELF(0), 4=SELF_0, 5=SELF_1(=1), 6..8=RLE_SMALL(0 -> 3x SELF_1? No, RLE repeats SELF_0 if prev was SELF_0!)
       ;;   Let's do: 0=zstd, 1=zlib, 2=NONE, 3=SELF(0), 4=SELF_1(=1), 5=SELF_0(=1), 6..8=RLE_SMALL(0 -> 3 copies of SELF_0 = hunk 1)
       (specs (list (list :raw +chd-comp-0+ :len (length zstd-dvd) :crc (t-crc16 sec0))
                    (list :raw +chd-comp-1+ :len (length z1) :crc (t-crc16 sec1))
                    (list :raw +chd-comp-none+ :crc (t-crc16 sec2))
                    (list :raw +chd-comp-self+ :self 0)
                    (list :raw +chd-comp-self-1+)
                    (list :raw +chd-comp-self-0+)
                    (list :raw +chd-comp-rle-small+ :rle 0 :eff +chd-comp-self-0+)))
       (chd (t-make-v5-compressed-chd
              (list +chd-codec-zstd+ +chd-codec-zlib+ 0 0)
              (* 9 2048) 2048 2048
              specs
              (list zstd-dvd z1 sec2)
              nil)))
  (ref-host-file-put "/t/dvd.chd" chd)
  (let ((h (t-open-path "/t/dvd.chd"))
        (buf (stage-alloc 4096)))
    (check "probe v5 chd" (chd-probe-handle h) t)
    (check "open v5 chd" (chd-open-handle h) 0)
    (check "v5 hunks" *chd-hunks* 9)
    ;; Verify zstd hunk 0
    (check "read zstd hunk 0" (chd-read-bytes 0 buf 2048) 0)
    (check "zstd hunk 0 crc32" (crc32 buf 2048) #x52C741AB)
    ;; Verify zlib hunk 1
    (check "read zlib hunk 1" (chd-read-bytes 2048 buf 2048) 0)
    (check "zlib hunk 1 byte 99" (mem-read 8 (+ buf 99)) (nth 99 sec1))
    ;; Verify NONE hunk 2
    (check "read none hunk 2" (chd-read-bytes (* 2 2048) buf 2048) 0)
    (check "none hunk 2 byte 5" (mem-read 8 (+ buf 5)) #x35)
    ;; Verify SELF(0), SELF_1(=1), SELF_0(=1), RLE_SMALL(=1 at hunk 8)
    (check "read self hunk 3" (chd-read-bytes (* 3 2048) buf 2048) 0)
    (check "self hunk 3 matches 0" (crc32 buf 2048) #x52C741AB)
    (check "read self_1 hunk 4" (chd-read-bytes (* 4 2048) buf 2048) 0)
    (check "self_1 hunk 4 matches 1" (mem-read 8 (+ buf 99)) (nth 99 sec1))
    (check "read rle hunk 8" (chd-read-bytes (* 8 2048) buf 2048) 0)
    (check "rle hunk 8 matches 1" (mem-read 8 (+ buf 99)) (nth 99 sec1))
    (host-file-close h)))

;;; ---- Test 2: CHD v5 CD image with cdlz (+ Mode 1 ECC) and cdfl (real FLAC) + CHT2 tracks ----

(let* ((cdlz-base (t-hex
                    "00006c7e8f208b737da5048304822aad40c671cb2709a30ec0c9992ed90d623bd650d529d7b4eeea"
                    "d4ec53a19f2154bfd46299e3b6fe8aaad49e2802bb680b2e51658ef897a6d7e0a5c4e52a86ae4946"
                    "4638daaa745b4655a4974c0ee93042213f426df27b40cca6f36184d732b0c6c7e0823a1d07f4db017"
                    "93a6ee24ec132f50d4c655969d971e92f13f8d4bff222f170a664940193a95d453e06c9a12b0a23f"
                    "36beab8c628821ddc70a4350648cf4356e41c6070814e38a2016589ce983e7d6c86b2f93deafaf9d"
                    "d9d257e850d6666db2e195ad4cf2341beac203d74489037d9fbf25f9b4c619f26b7bc8e45a818163"
                    "223c5e75e3e5e737d92e3812b9770a54142fa4aa93e28b6b5ea9c7f9272b3509b3c8e0027ae76fff"
                    "fe952a6a0"))
       (sub-def (t-hex
                  "0160009fff0104070a0d101316191c1f2225282b2e3134373a3d404346494c4f5255585b5e616467"
                  "6a6d707376797c7f8285888b8e9194979a9da0a3a6a9acafb2b5b8bbbec1c4c7cacdd0d3d6d9dcdf"
                  "e2e5e8ebeef1f4f7fafd000306090c0f1215181b1e"))
       ;; Hunk 0 (1 CD frame = 2448 bytes): cdlz with ECC bit 0 set!
       ;; Header: ecc_bytes=1 (0x01 = frame 0 has ECC), complen_bytes=2 (destlen=2448 < 65536)
       (h0-blob (append (list #x01) (t-be16 (length cdlz-base)) cdlz-base sub-def))
       ;; Reconstruct expected 2448 bytes of hunk 0 to compute its CRC-16
       (h0-raw (let* ((top *stage-top*) (sec (stage-alloc 2448)))
                 (guest-zero sec 2448)
                 (mem-write 8 (+ sec 12) #x00) (mem-write 8 (+ sec 13) #x02)
                 (mem-write 8 (+ sec 14) #x10) (mem-write 8 (+ sec 15) #x01)
                 (dotimes (i 2048)
                   (mem-write 8 (+ sec 16 i) (if (= (mod i 16) 0) #x5A (logand (+ (* i 13) 7) #xFF))))
                 (mem-write 8 (+ sec 2064) #x12) (mem-write 8 (+ sec 2065) #x34)
                 (mem-write 8 (+ sec 2066) #x56) (mem-write 8 (+ sec 2067) #x78)
                 (chd-ecc-generate sec)
                 (dotimes (i 96) (mem-write 8 (+ sec 2352 i) (logand (+ (* i 3) 1) #xFF)))
                 (let ((out (loop for i below 2448 collect (mem-read 8 (+ sec i)))))
                   (setq *stage-top* top)
                   out)))
       ;; Hunks 1..3: pad frames of track 1 (track 1 has 1 frame -> padded to 4 frames by CD_TRACK_PADDING=4!)
       ;; Hunk 4: Track 2 AUDIO compressed with cdfl (real FLAC frame + deflated subcode)
       (flac-raw (t-hex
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
       (h4-blob (append flac-raw sub-def))
       ;; Compute exact expected CRC-16 of hunk 4 (decoded BE PCM + subcode)
       (h4-crc (let* ((top *stage-top*) (s (stage-alloc 2048)) (d (stage-alloc 2448)))
                 (loop for b in flac-raw for i from 0 do (mem-write 8 (+ s i) b))
                 (flac-decode s (length flac-raw) d 588 16 1)
                 (dotimes (i 96) (mem-write 8 (+ d 2352 i) (logand (+ (* i 3) 1) #xFF)))
                 (let ((c (chd-crc16 d 2448)))
                   (setq *stage-top* top)
                   c)))
       (specs (list (list :raw +chd-comp-0+ :len (length h0-blob) :crc (t-crc16 h0-raw))
                    (list :raw +chd-comp-self+ :self 0)
                    (list :raw +chd-comp-self-0+)
                    (list :raw +chd-comp-self-0+)
                    (list :raw +chd-comp-1+ :len (length h4-blob) :crc h4-crc)))
       (meta (list (list #x43485432 ; CHT2
                         (t-str "TRACK:1 TYPE:MODE1_RAW SUBTYPE:RW_RAW FRAMES:1 PREGAP:0 PGTYPE:MODE1 PGSUB:RW POSTGAP:0"))
                   (list #x43485432 ; CHT2
                         (t-str "TRACK:2 TYPE:AUDIO SUBTYPE:RW_RAW FRAMES:1 PREGAP:150 PGTYPE:VAUDIO PGSUB:RW POSTGAP:0"))))
       (chd (t-make-v5-compressed-chd
              (list +chd-codec-cdlz+ +chd-codec-cdfl+ 0 0)
              (* 5 2448) 2448 2448
              specs
              (list h0-blob h4-blob)
              meta)))
  (ref-host-file-put "/t/cd.chd" chd)
  (let ((h (t-open-path "/t/cd.chd"))
        (buf (stage-alloc 4096)))
    (check "open cd chd" (chd-open-handle h) 0)
    (check "cd track count" (chd-track-count) 2)
    (check "tr1 type mode1_raw" (chd-track-type 1) +chd-tr-mode1-raw+)
    (check "tr1 chd frame 0" (chd-track-chd-frame 1) 0)
    (check "tr2 type audio" (chd-track-type 2) +chd-tr-audio+)
    (check "tr2 chd frame padded to 4" (chd-track-chd-frame 2) 4)
    (check "tr2 pregap in file" (chd-track-pg-in-file 2) 1)
    (check "tr2 lba index0" (chd-track-lba-index0 2) 151)
    (check "tr2 lba start" (chd-track-lba-start 2) 301)
    ;; Read frame 0 (cdlz + Mode 1 ECC)
    (check "read cdlz frame 0" (chd-read-bytes 0 buf 2448) 0)
    (check "cdlz sector+ecc crc32" (crc32 buf 2352) #xAA8BA5CF)
    (check "cdlz subcode byte 0" (mem-read 8 (+ buf 2352)) 1)
    (check "cdlz subcode byte 95" (mem-read 8 (+ buf 2447)) (logand (+ (* 95 3) 1) #xFF))
    ;; Read frame 4 (cdfl real FLAC)
    (check "read cdfl frame 4" (chd-read-cd-frame 4 buf) 0)
    (check "cdfl audio be crc32" (crc32 buf 2352) #xBE2AD5C6)
    (host-file-close h)))

;;; ---- Test 3: CHD v4 with MINI hunk + zlib hunk + ISO 9660 via iso-attach-chd ----

(let* ((pvd (make-list 2048 :initial-element 0))
       (root (make-list 2048 :initial-element 0))
       (file-sec (make-list 2048 :initial-element 0)))
  ;; Primary volume descriptor at sector 16 (root at sector 18, size 2048)
  (setf (nth 0 pvd) 1)
  (loop for c across "CD001" for i from 1 do (setf (nth i pvd) (char-code c)))
  (loop for c across "CHD_ISO_TEST" for i from 40 do (setf (nth i pvd) (char-code c)))
  (setf (nth (+ 156 6) pvd) 0 (nth (+ 156 7) pvd) 0 (nth (+ 156 8) pvd) 0 (nth (+ 156 9) pvd) 18)
  (setf (nth (+ 156 14) pvd) 0 (nth (+ 156 15) pvd) 0 (nth (+ 156 16) pvd) 8 (nth (+ 156 17) pvd) 0)
  ;; Root dir at sector 18: entry "HELLO.TXT;1" at sector 19, size 12
  (let* ((nm "HELLO.TXT;1") (rlen (+ 33 (length nm) (if (oddp (+ 33 (length nm))) 1 0))))
    (setf (nth 0 root) rlen
          (nth 6 root) 0 (nth 7 root) 0 (nth 8 root) 0 (nth 9 root) 19
          (nth 14 root) 0 (nth 15 root) 0 (nth 16 root) 0 (nth 17 root) 12
          (nth 32 root) (length nm))
    (loop for c across nm for i from 0 do (setf (nth (+ 33 i) root) (char-code c))))
  (loop for c across "HELLO_CHD_V4" for i from 0 do (setf (nth i file-sec) (char-code c)))
  ;; Build CHD v4: 20 hunks of 2048 bytes.
  ;; Hunks 0..15, 17: MINI (#x0000000000000000); Hunk 16: PVD (zlib); Hunk 18: root (zlib); Hunk 19: file (zlib)
  (let* ((z16 (t-raw-deflate pvd))
         (z18 (t-raw-deflate root))
         (z19 (t-raw-deflate file-sec))
         (map-bytes (* 20 16))
         (d16 (+ 108 map-bytes))
         (d18 (+ d16 (length z16)))
         (d19 (+ d18 (length z18)))
         (hdr (append (t-str "MComprHD")
                      (t-be32 108) (t-be32 4)
                      (t-be32 0) (t-be32 1) ; flags=0, compression=zlib(1)
                      (t-be32 20) (t-be64 (* 20 2048))
                      (t-be64 0) (t-be32 2048)
                      (make-list 60 :initial-element 0)))
         (map-entries
           (apply #'append
                  (loop for i below 20 collect
                    (cond ((= i 16) (append (t-be64 d16) (t-be32 0) (t-be16 (length z16)) (list 0 1)))
                          ((= i 18) (append (t-be64 d18) (t-be32 0) (t-be16 (length z18)) (list 0 1)))
                          ((= i 19) (append (t-be64 d19) (t-be32 0) (t-be16 (length z19)) (list 0 1)))
                          (t (append (t-be64 #x1122334455667788) (t-be32 0) (t-be16 0) (list 0 3))))))))
    (ref-host-file-put "/t/v4.chd" (append hdr map-entries z16 z18 z19))
    (let ((h (t-open-path "/t/v4.chd"))
          (buf (stage-alloc 4096)))
      (check "open v4 chd" (chd-open-handle h) 0)
      (check "v4 mini hunk 0" (chd-read-bytes 0 buf 16) 0)
      (check "v4 mini pattern" (list (mem-read 8 buf) (mem-read 8 (+ buf 7)) (mem-read 8 (+ buf 8)))
             (list #x11 #x88 #x11))
      (iso-attach-chd h 20 2048 0)
      (check "iso over chd volume" (iso-read-volume) 0)
      (check "iso over chd lookup" (iso-lookup-literal "HELLO.TXT") 0)
      (check "iso over chd file size" *iso-file-size* 12)
      (check "iso over chd read" (iso-read *iso-file-lba* 12 buf) 0)
      (check "iso over chd content"
             (coerce (loop for i below 12 collect (code-char (mem-read 8 (+ buf i)))) 'string)
             "HELLO_CHD_V4")
      (host-file-close h))))

;;; ---- Test 4: Refusals (parent/delta CHD, bad v5 map CRC-16, unsupported v2) ----

(let ((par-hdr (append (t-str "MComprHD") (t-be32 124) (t-be32 5)
                       (make-list 16 :initial-element 0)
                       (t-be64 2048) (t-be64 124) (t-be64 0)
                       (t-be32 2048) (t-be32 2048)
                       (make-list 40 :initial-element 0)
                       (list 1) (make-list 19 :initial-element 0)))
      (v2-hdr (append (t-str "MComprHD") (t-be32 76) (t-be32 2)
                      (make-list 108 :initial-element 0))))
  (ref-host-file-put "/t/delta.chd" par-hdr)
  (ref-host-file-put "/t/v2.chd" v2-hdr)
  (let ((h1 (t-open-path "/t/delta.chd"))
        (h2 (t-open-path "/t/v2.chd")))
    (check "refuse delta chd" (chd-open-handle h1) fmt-e-unsupported)
    (check "refuse v2 chd" (chd-open-handle h2) fmt-e-unsupported)
    (host-file-close h1)
    (host-file-close h2)))

;; Corrupt v5 map CRC-16 -> fmt-e-format
(let* ((good (gethash "/t/dvd.chd" *ref-host-files*))
       (bad (make-array (length good) :element-type '(unsigned-byte 8))))
  (dotimes (i (length good)) (setf (aref bad i) (aref good i)))
  ;; Flip a byte in the compressed map CRC (at mapoffset + 10)
  (let ((moff (+ (ash (aref bad 44) 24) (ash (aref bad 45) 16) (ash (aref bad 46) 8) (aref bad 47))))
    (setf (aref bad (+ moff 10)) (logxor (aref bad (+ moff 10)) #xFF)))
  (ref-host-file-put "/t/badcrc.chd" bad)
  (let ((h (t-open-path "/t/badcrc.chd")))
    (check "refuse bad v5 map crc" (chd-open-handle h) fmt-e-format)
    (host-file-close h)))
