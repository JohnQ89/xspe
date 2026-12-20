;;;; chdcodec.lisp - LZMA1 (xz), FLAC (flac), ECMA-130 CD ECC and CHD CRC-16: evaluated and lowered to C.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Cross-checked against real xz (--format=lzma --lzma1=lc=3,lp=0,pb=2), real
;;;; flac (--blocksize=588 -5 stereo 16-bit 44.1 kHz), and ECMA-130 Mode 1 P/Q ECC.

(in-package :lib)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun chdc-hex (s)
    (loop for i from 0 below (length s) by 2 collect (parse-integer s :start i :end (+ i 2) :radix 16))))

(defmacro chdc-bytes (&rest parts)
  (let ((hex (apply #'concatenate 'string parts)))
    `(make-array ,(floor (length hex) 2) :element-type '(unsigned-byte 8) :initial-contents ',(chdc-hex hex))))

(declaim (type (simple-array (unsigned-byte 8) (195)) *chdc-lz-alone*)
         (type (simple-array (unsigned-byte 8) (512)) *chdc-lz-raw*)
         (type (simple-array (unsigned-byte 8) (1324)) *chdc-flac-raw*)
         (type (simple-array (unsigned-byte 8) (16)) *chdc-pcm-first16* *chdc-pcm-last16*)
         (type u32 *chdc-fails*))

(defparameter *chdc-fails* 0)

;; Real xz --format=lzma --lzma1=lc=3,lp=0,pb=2,dict=4096 of *chdc-lz-raw* (512 bytes -> 195 bytes)
(defparameter *chdc-lz-alone*
  (chdc-bytes
    "5d00100000ffffffffffffffff0020908476ba8a75d8570e1835b72a9d3169b064a7315306e6bbfb49946377a20b6c65"
    "8cbb1133f7bc6f7e897d783d2fa2ddbf0eabf6c96f33c9b466bf8c4edbb6d95d725688383a1edae8f9fb114bfeb06e08"
    "48361abee66252a98c544c34d4f614a2e4e1a702203f9ac4283f9d27865c0923f815c6512cb7f7b96fef1c3615649dbc"
    "9b35cfefdc169e042b7aaafdd2de9fc952e4c3731de1bc5bd2619b21f16b1a8db0554d06ff27bc06a9600deadd1ffff1"
    "f44000"))

(defparameter *chdc-lz-raw*
  (chdc-bytes
    "414243444546474142434445464741424344454647414243444546474142434445464741424344454647414243444546"
    "474142434445464741424344454647414142434445464741424344454647414243444546474142434445464741424344"
    "45464741424344454647414243444546474142434445464741424344454647418db2d7fc21466b90b5daff24496e93b8"
    "dd02274c7196bbe0052a4f7499bee3082d52779cc1e60b30557a9fc4e90e33587da2c7ec11365b80a5caef14395e83a8"
    "cdf2173c6186abd0f51a3f6489aed3f81d42678cb1d6fb20456a8fb4d9fe23486d92b7dc01264b7095badf04294e7398"
    "bde2072c51769bc0e50a2f54799ec3e88db2d7fc21466b90b4daff24496e93b8dd02274d7196bbe0052a4f7499bee208"
    "2d52779cc1e60b30557b9fc4e90e33587da2c7ec10365b80a5caef14395e83a9cdf2173c6186abd0f51a3e6489aed3f8"
    "1d42678cb1d7fb20456a8fb4d9fe23486c92b7dc01264b7095badf05294e7398bde2072c51769ac0e50a2f54799ec3e8"
    "55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa"
    "55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa"
    "55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa55aaaaaa"))

;; Real flac -5 --blocksize=588 (1 stereo CD-DA sector = 2352 bytes -> 1324-byte raw FLAC frame)
(defparameter *chdc-flac-raw*
  (chdc-bytes
    "fff8791800024bda480000046508bb0cf110f893b295073e897360169fe5f8b616d5bd63fb5e2bdef3abc5fedf65a962"
    "6c8d1991888c4cc6c84c6cc6c463641b2108cc444344246909e6b6dffdf5e3fbebe78f6bd5f556d2e5f3aebea23a1bc3"
    "6846864c26624323322191908ccc864323190998959a54679a2c5b156dfde7fd6acef7d75c5f0b1e75b6d9d2726cc989"
    "88d98cd0c8c44623321b1918c44231118d89991b5422d6fe5b7ac5b0bed5fe2ffffa58b55e7ef67be4faa644ac8c8c88"
    "464421320999999888c66c43231910c9b1a42724a8ba78b2bdb5edf4b3c7bd6abdebd616d5f2ff354bb2356352232213"
    "31b613221b11b19088c4c36664223664c8a6aacb72c5e87f9fdef6feb56d7f1ebdebe2faa8b25d368488c8cc8cc88668"
    "66c24323331a088c6125bcc0337efc71e76f597bbbe51f5efca7f1bfed410d095436d11d455518546ad1c5000e6623c2"
    "8f0a3aa8e0a3468bda28e887a19e840a063fd7fbbfc4fd4be37ee0f52c0011d4e2bef676b7adfd33e7b72ef905c4be0b"
    "6f9776fb8bdb26d03643b06d7840018e8ad1d646b1b58faced6ceba75fdb18d9b6d636fdba8deaf017875c70e5440014"
    "ded1feadf66bbb1e16f2a7a4bd9bf08fa07ddff57fdca026834a16a87da272001d3a465d1b747451dd478d1dd47351b3"
    "464516544c50f342b505f4027f5bf49f708002061e03ec6f447937c1ddd0ec97553a2fcdbe5171a3867c00de86e8b6f3"
    "b548003081629afbd73eb63599ac7d636b275a5ae0d796c27649b45db46e47779beb8002cd58a5c89e6173fba75d77ed"
    "b77d3c65e70f567ba3e45f59fc77f07fe340ec003c3086ba22e8a8a2fe8d3a38a8eba3c28efa3ae8e1a34a8bfa29e88b"
    "a1a6845a072001ec4fc0fc6fd63e3fee7f55f9bbc63df2eda75dba71cfce60f2238a1c1cdf4c00172eb90db3ed13649b"
    "09d78eb835a5ac8d62eb1f59bad8d73ebf362bb33daa40017b0ba4de8f007869c6be517377a33d55eca7747c21e4ef46"
    "7b1fe03f3bfb94003eb1faf402d06142bd0f544c5167464d1b547351dd47851df473d1b7465516b44dc003b58859a0ce"
    "809fecfeabeedf3ff837b33d21e52f0af75bb31d5ae8ef38794f000571b0e380bbd4dd3edf36afb35d8bebfb5d1ad9d6"
    "76b1f58bac9d68eb7b5e1000625ac8b683b65dc66ee37cdc18e267213979cf8e9a75c7b61deef15f9a7d4f0004383c73"
    "ea9f89fdeffb2819a10a867a2228a5a2fa8d0a3828eaa3c28f0a3b28e280073e9183454d11d436d08f410ffd3f8bf92f"
    "af7c9bdd9eb1f3a78dfbf1dbbebe4001428d02e63f2378abc21df76eff729b6bda3ec9f619af3d70eb4f595ac6d634001"
    "90cad7d736be7627b2fda8eddb73fbcddfe70bf8cbc9de6bf44ba9fd8dee5c001290e48f42fb0bdf9f36fb67e87fa540"
    "0d059429d0ef44a5163463d1b147351db000e6123be8e8a3728cca2de89da1fe85da0de80dff07ebbef7f45f867b4bd2"
    "be5980024ddbb9d9feaff48f9cfcade39f0fb815bd9dd5ee076b7b38d8d6c035d5ada800320d58fac6d646b435bbaeed"
    "826c7f67db61dc46ecf7c5c13e2371fb96dcf28002891ad7da9ef4789bcc7ea1f6e7c5be9ff84fdc7f9e815a0f6864a2"
    "168a2a2ee001d0446f51d547851e147651c946b51854565121438d099412ffe7f93f98fb1fcae00086075bf9efc79dfe"
    "ee0f60ba8bd07e66f24f8b7c26df9ef13731b6fda5ecaa000c4557b6b8f5a9acbd636b1b597ad5d726be361fb2dda66d"
    "cb737bc8dfbf0aa000af264bf347a19d4aec3f717c09e42f3ffaefdeff30fb3fe73f99ffda09e85080076f9127457518"
    "946bd1cb476d1e1477d1d146f519d45d514144150c341dd02301e48"))

(defparameter *chdc-pcm-first16* (chdc-bytes "00005bcc046555d008bb4f970cf14920"))
(defparameter *chdc-pcm-last16*  (chdc-bytes "d771cd81d76bc51fd792bce3d7f1b4d1"))

(defmacro chdc-say-ok (name ok)
  `(progn
     (host-write-string ,name)
     (if ,ok
         (host-write-string " ok")
         (progn (setq *chdc-fails* (+ *chdc-fails* 1)) (host-write-string " WRONG")))
     (host-newline)))

(define-entry main "main" ()
  (setq *chdc-fails* 0)
  (stage-reset)
  (let ((src (stage-alloc 4096))
        (dst (stage-alloc 4096))
        (sec (stage-alloc 4096)))
    (declare (type u32 src dst sec))
    ;; 1. LZMA1 standalone (.lzma) from real xz
    (put-table src *chdc-lz-alone* 0 195)
    (let ((r (lzma-decode-alone src 195 dst 512))
          (eq 1))
      (declare (type s32 r) (type u8 eq))
      (when (= r 512)
        (dotimes (i 512)
          (when (/= (mem-read 8 (+ dst i)) (aref *chdc-lz-raw* i)) (setq eq 0))))
      (chdc-say-ok "lzma_alone" (and (= r 512) (= eq 1))))
    ;; 2. LZMA1 raw headerless (CHD lc=3, lp=0, pb=2)
    (guest-zero dst 512)
    (let ((r (lzma-decode (+ src 13) (- 195 13) dst 512 3 0 2))
          (eq 1))
      (declare (type s32 r) (type u8 eq))
      (when (= r 512)
        (dotimes (i 512)
          (when (/= (mem-read 8 (+ dst i)) (aref *chdc-lz-raw* i)) (setq eq 0))))
      (chdc-say-ok "lzma_raw" (and (= r 512) (= eq 1))))
    ;; 3. LZMA1 refusal: bad leading byte
    (mem-write 8 (+ src 13) #xFF)
    (chdc-say-ok "lzma_bad_hdr" (< (lzma-decode (+ src 13) (- 195 13) dst 512 3 0 2) 0))
    ;; 4. FLAC raw frame -> big-endian 16-bit stereo PCM (as CHD cdfl uses)
    (put-table src *chdc-flac-raw* 0 1324)
    (let ((r (flac-decode src 1324 dst 588 16 1))
          (eq 1))
      (declare (type s32 r) (type u8 eq))
      (dotimes (i 16)
        (when (/= (mem-read 8 (+ dst i)) (aref *chdc-pcm-first16* i)) (setq eq 0))
        (when (/= (mem-read 8 (+ dst (- 2352 16) i)) (aref *chdc-pcm-last16* i)) (setq eq 0)))
      (chdc-say-ok "flac_be"
                   (and (= r 588) (= *flac-consumed* 1324) (= eq 1)
                        (= (crc32 dst 2352) #xBE2AD5C6))))
    ;; 5. FLAC raw frame -> little-endian 16-bit stereo PCM
    (let ((r (flac-decode src 1324 dst 588 16 0)))
      (declare (type s32 r))
      (chdc-say-ok "flac_le"
                   (and (= r 588) (= *flac-consumed* 1324)
                        (= (crc32 dst 2352) #x7A144442))))
    ;; 6. FLAC refusal: corrupted CRC-16
    (mem-write 8 (+ src 1323) (logxor (mem-read 8 (+ src 1323)) #x01))
    (chdc-say-ok "flac_bad_crc16" (< (flac-decode src 1324 dst 588 16 1) 0))
    ;; 7. ECMA-130 Mode 1 P/Q ECC regeneration
    (guest-zero sec 2352)
    (mem-write 8 (+ sec 12) #x00)
    (mem-write 8 (+ sec 13) #x02)
    (mem-write 8 (+ sec 14) #x10)
    (mem-write 8 (+ sec 15) #x01)
    (dotimes (i 2048)
      (mem-write 8 (+ sec 16 i) (if (= (mod i 16) 0) #x5A (logand (+ (* i 13) 7) #xFF))))
    (mem-write 8 (+ sec 2064) #x12)
    (mem-write 8 (+ sec 2065) #x34)
    (mem-write 8 (+ sec 2066) #x56)
    (mem-write 8 (+ sec 2067) #x78)
    (chd-ecc-generate sec)
    (chdc-say-ok "cd_ecc_pq"
                 (and (= (crc32 (+ sec 2076) 172) #x4F54DC0B)
                      (= (crc32 (+ sec 2248) 104) #x34C1C886)
                      (= (crc32 sec 2352) #xAA8BA5CF)))
    ;; 8. CHD CRC-16-CCITT ("123456789" -> 0x29B1)
    (put-literal src "123456789")
    (chdc-say-ok "chd_crc16" (= (chd-crc16 src 9) #x29B1)))
  (if (= *chdc-fails* 0)
      (host-write-string "all ok")
      (progn (host-write-udec *chdc-fails*) (host-write-string " WRONG")))
  (host-newline))

#-ctil (main)
