;;;; pkg.lisp - PS3 PKG archives (PS3HEN debug SHA-1 and retail AES-128-CTR): unpack, custom paths, boot, refusals.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.ps3.loader)

(defconstant pkg-test-work #x50000000)

;;; ---- test builders (eval-time helpers) ------------------------------------------------------

(defun tp-be16 (v) (list (ldb (byte 8 8) v) (ldb (byte 8 0) v)))
(defun tp-be32 (v) (list (ldb (byte 8 24) v) (ldb (byte 8 16) v) (ldb (byte 8 8) v) (ldb (byte 8 0) v)))
(defun tp-be64 (v) (loop for i from 7 downto 0 collect (ldb (byte 8 (* 8 i)) v)))
(defun tp-le16 (v) (list (ldb (byte 8 0) v) (ldb (byte 8 8) v)))
(defun tp-le32 (v) (list (ldb (byte 8 0) v) (ldb (byte 8 8) v) (ldb (byte 8 16) v) (ldb (byte 8 24) v)))
(defun tp-str (s) (loop for c across s collect (char-code c)))

(defun tp-make-sfo (title-id title category)
  "Build a valid PARAM.SFO with TITLE_ID, TITLE and CATEGORY UTF-8 entries."
  (let* ((pairs (list (cons "CATEGORY" category) (cons "TITLE" title) (cons "TITLE_ID" title-id)))
         (keys nil) (koffs nil) (data nil) (doffs nil))
    (dolist (p pairs)
      (push (length keys) koffs)
      (setq keys (append keys (tp-str (car p)) (list 0)))
      (push (length data) doffs)
      (let* ((v (append (tp-str (cdr p)) (list 0)))
             (pad (mod (- 4 (mod (length v) 4)) 4)))
        (setq data (append data v (make-list pad :initial-element 0)))))
    (setq koffs (nreverse koffs) doffs (nreverse doffs))
    (let* ((k-off (+ 20 (* 16 (length pairs))))
           (k-pad (mod (- 4 (mod (length keys) 4)) 4))
           (d-off (+ k-off (length keys) k-pad))
           (hdr (append (list 0 80 83 70) (tp-le32 #x00000101)
                        (tp-le32 k-off) (tp-le32 d-off) (tp-le32 (length pairs))))
           (entries
             (apply #'append
                    (loop for p in pairs for ko in koffs for do in doffs collect
                      (let* ((len (+ (length (cdr p)) 1))
                             (mlen (* 4 (ceiling len 4))))
                        (append (tp-le16 ko) (tp-le16 #x0204)
                                (tp-le32 len) (tp-le32 mlen) (tp-le32 do)))))))
      (append hdr entries keys (make-list k-pad :initial-element 0) data))))

(defun tp-encrypt-payload (plain retail-p digest riv)
  "Encrypt PKG payload bytes PLAIN with PS3 Debug SHA-1 (RETAIL-P=nil) or Retail AES-128-CTR."
  (let* ((n (length plain))
         (ea pkg-test-work))
    (poke-octets ea plain)
    (if retail-p
        (progn
          (aes-set-key-table *pkg-aes-key* 0 128)
          (dotimes (i 16) (setf (aref *aes-iv* i) (nth i riv)))
          (aes-ctr ea n))
        (progn
          (dotimes (i 64) (setf (aref *pkg-dbg-key* i) 0))
          (dotimes (i 8)
            (let ((lo (nth i digest)) (hi (nth (+ 8 i) digest)))
              (setf (aref *pkg-dbg-key* i) lo (aref *pkg-dbg-key* (+ 8 i)) lo
                    (aref *pkg-dbg-key* (+ 16 i)) hi (aref *pkg-dbg-key* (+ 24 i)) hi)))
          (pkg-decrypt-blocks-debug ea n 0)))
    (peek-octets ea n)))

(defun tp-build-pkg (entries &key (retail nil) (pkg-type 1)
                             (content-id "UP0001-TEST00001_00-0000000000000000")
                             (digest (hex-octets "0123456789ABCDEF1122334455667788"))
                             (riv (hex-octets "A0B1C2D3E4F5061728394A5B6C7D8E9F"))
                             (meta-entries nil))
  "Build a valid PS3 .pkg (debug/PS3HEN or retail).
   ENTRIES: list of (name flags data-octets); directory entries have flags = #x04 and data = nil."
  (let* ((icnt (length entries))
         (table-len (* icnt 32))
         (cur table-len)
         (names-and-data nil)
         (records nil))
    (dolist (e entries)
      (let* ((name (first e))
             (flags (second e))
             (data (third e))
             (nbytes (tp-str name))
             (noff cur)
             (nsz (length nbytes)))
        ;; Intentionally keep names unaligned to exercise unaligned offset decryption!
        (setq names-and-data (append names-and-data nbytes)
              cur (+ cur nsz))
        (let ((doff cur) (dsz (length data)))
          (when (> dsz 0)
            (setq names-and-data (append names-and-data data)
                  cur (+ cur dsz)))
          (setq records (append records
                                (tp-be32 noff) (tp-be32 nsz)
                                (tp-be64 doff) (tp-be64 dsz)
                                (tp-be32 flags) (tp-be32 0))))))
    (let* ((plain-payload (append records names-and-data))
           (enc-payload (tp-encrypt-payload plain-payload retail digest riv))
           (meta-bytes
             (apply #'append
                    (mapcar (lambda (m) (append (tp-be32 (car m)) (tp-be32 (length (cdr m))) (cdr m)))
                            meta-entries)))
           (data-off (+ #xC0 (length meta-bytes)))
           (total (+ data-off (length enc-payload)))
           (cid-raw (tp-str content-id))
           (cid-48 (append cid-raw (make-list (- 48 (length cid-raw)) :initial-element 0)))
           (hdr (append (tp-be32 +pkg-magic+)
                        (tp-be16 (if retail #x8000 #x0000))
                        (tp-be16 pkg-type)
                        (tp-be32 #xC0)
                        (tp-be32 (length meta-entries))
                        (tp-be32 data-off)
                        (tp-be32 icnt)
                        (tp-be64 total)
                        (tp-be64 data-off)
                        (tp-be64 (length enc-payload))
                        cid-48
                        digest
                        riv
                        (make-list 64 :initial-element 0))))
      (append hdr meta-bytes enc-payload))))

(defun tp-probe-str (s)
  (let* ((top *stage-top*) (p (stage-alloc 128)))
    (poke-string p s)
    (let ((r (pkg-probe p (length s)))) (setq *stage-top* top) r)))

(defun tp-unpack-str (pkg-path root-path)
  (let* ((top *stage-top*) (p (stage-alloc 256)) (r (stage-alloc 256)))
    (poke-string p pkg-path)
    (poke-string r root-path)
    (let ((res (pkg-unpack-file p (length pkg-path) r (length root-path))))
      (setq *stage-top* top)
      res)))

(defun tp-file-str (path)
  (let ((v (gethash path *ref-host-files*)))
    (and v (coerce (loop for i below (length v) collect (code-char (aref v i))) 'string))))

;;; ---- build a runnable PPU ELF64 (using mkelf.lisp: imports, TLS, sys_process_exit) ----

(defparameter *tp-eboot*
  (let ((n (make-test-elf #x51000000)))
    (peek-octets #x51000000 n)))

;;; ---- 1. Probe checks ----

(stage-reset)
(ref-host-file-put "/t/plain.bin" (list 1 2 3 4 5 6 7 8))
(ref-host-file-put "/t/bad.pkg" (list #x50 #x4B #x03 #x04 0 0 0 0))
(check "probe missing" (tp-probe-str "/t/nope.pkg") 0)
(check "probe non-pkg" (tp-probe-str "/t/plain.bin") 0)
(check "probe bad .pkg suffix" (tp-probe-str "/t/bad.pkg") 2)

;;; ---- 2. PS3HEN Debug PKG (SHA-1 stream cipher + custom dev_hdd0/ and dev_rewrite/ paths + boot) ----

(let* ((sfo (tp-make-sfo "HENA00001" "PS3HEN Sample" "HG"))
       (dbg-pkg
         (tp-build-pkg
           (list (list "USRDIR" #x04 nil)
                 (list "PARAM.SFO" #x03 sfo)
                 (list "USRDIR/EBOOT.BIN" #x03 *tp-eboot*)
                 (list "USRDIR/DATA.TXT" #x03 (tp-str "HEN_PAYLOAD_OK"))
                 (list "dev_hdd0/plugins/boot_plugins.txt" #x03 (tp-str "/dev_hdd0/webftp_server.sprx"))
                 (list "dev_rewrite/vsh/resource/hen.xml" #x03 (tp-str "<hen/>")))
           :retail nil
           :content-id "UP9000-HENA00001_00-PS3HENHOMEBREW00")))
  (ref-host-file-put "/t/ps3hen_debug.pkg" dbg-pkg)
  (check "probe valid debug pkg" (tp-probe-str "/t/ps3hen_debug.pkg") 1)
  (check "unpack debug pkg count" (tp-unpack-str "/t/ps3hen_debug.pkg" "/fs-dbg") 5)
  (check "debug pkg data file" (tp-file-str "/fs-dbg/dev_hdd0/game/HENA00001/USRDIR/DATA.TXT") "HEN_PAYLOAD_OK")
  (check "debug pkg custom dev_hdd0" (tp-file-str "/fs-dbg/dev_hdd0/plugins/boot_plugins.txt")
         "/dev_hdd0/webftp_server.sprx")
  (check "debug pkg sandboxed dev_rewrite" (tp-file-str "/fs-dbg/dev_flash/vsh/resource/hen.xml") "<hen/>")
  ;; Boot directly via ldr-boot and run to process exit!
  (let ((cpu (make-ppu)))
    (check "ldr-boot debug pkg" (ldr-boot-literal cpu "/t/ps3hen_debug.pkg") 0)
    (check "debug pkg argv0"
           (peek-string *ldr-argv0* *ldr-argv0-len*)
           "/dev_hdd0/game/HENA00001/USRDIR/EBOOT.BIN")
    ;; Run through strlen, 2 unknown imports (from make-test-elf), and exit
    (ldr-run cpu 1000)
    (ldr-run cpu 1000)
    (ldr-run cpu 1000)
    (check "debug pkg runs to exit" *run-stop* run-exit)
    (check "debug pkg strlen result r31" (aref (ppu-gpr cpu) 31) 5)))

;;; ---- 3. Retail PS3 PKG (AES-128-CTR with 128-bit IV carry + metadata 0x01/0x02/0x0E + boot) ----

(let* ((sfo (tp-make-sfo "NPUB12345" "Retail Sample" "HG"))
       ;; RIV ending in FFFFFFFFFFFFFFFE to test 128-bit IV carry across block boundary!
       (carry-riv (hex-octets "0011223344556677FFFFFFFFFFFFFFFE"))
       (ret-pkg
         (tp-build-pkg
           (list (list "USRDIR" #x04 nil)
                 (list "PARAM.SFO" #x03 sfo)
                 (list "USRDIR/EBOOT.BIN" #x01 *tp-eboot*)
                 (list "USRDIR/INFO.TXT" #x0E (tp-str "RETAIL_CTR_CARRY_OK")))
           :retail t
           :riv carry-riv
           :content-id "UP0001-NPUB12345_00-RETAILTEST000000"
           :meta-entries (list (cons #x01 (tp-be32 3))
                               (cons #x02 (tp-be32 5))
                               (cons #x0E (append (tp-str "NPUB12345") (list 0)))))))
  (ref-host-file-put "/t/retail.pkg" ret-pkg)
  (check "unpack retail pkg count" (tp-unpack-str "/t/retail.pkg" "/fs-ret") 3)
  (check "retail pkg drm meta" *pkg-drm-type* 3)
  (check "retail pkg content meta" *pkg-content-type* 5)
  (check "retail pkg file with IV carry"
         (tp-file-str "/fs-ret/dev_hdd0/game/NPUB12345/USRDIR/INFO.TXT")
         "RETAIL_CTR_CARRY_OK")
  (let ((cpu (make-ppu)))
    (check "ldr-boot retail pkg" (ldr-boot-literal cpu "/t/retail.pkg") 0)
    (ldr-run cpu 1000)
    (ldr-run cpu 1000)
    (ldr-run cpu 1000)
    (check "retail pkg runs to exit" *run-stop* run-exit)))

;;; ---- 4. Data-only PKG (no EBOOT) and error / security rejections ----

(let ((data-pkg (tp-build-pkg (list (list "USRDIR/DLC.DAT" #x03 (tp-str "DLC_ONLY")))
                              :retail nil
                              :content-id "UP0001-BLUS99999_00-DLCPACK000000000"))
      (psp-pkg (tp-build-pkg (list (list "USRDIR/A" #x03 (tp-str "x"))) :retail nil :pkg-type 2))
      (trav-pkg (tp-build-pkg (list (list "../escape.txt" #x03 (tp-str "bad"))) :retail nil)))
  (ref-host-file-put "/t/dlc.pkg" data-pkg)
  (ref-host-file-put "/t/psp.pkg" psp-pkg)
  (ref-host-file-put "/t/trav.pkg" trav-pkg)
  (check "unpack dlc pkg ok" (tp-unpack-str "/t/dlc.pkg" "/fs-dlc") 1)
  (check "dlc pkg uses content_id title"
         (tp-file-str "/fs-dlc/dev_hdd0/game/BLUS99999/USRDIR/DLC.DAT")
         "DLC_ONLY")
  (let ((cpu (make-ppu)))
    (check "boot dlc pkg without eboot returns notfound" (ldr-boot-literal cpu "/t/dlc.pkg") ldr-e-notfound))
  (check "err bad magic" (tp-unpack-str "/t/bad.pkg" "/fs-err") ldr-e-format)
  (check "err unsupported pkg_type 2" (tp-unpack-str "/t/psp.pkg" "/fs-err") ldr-e-unsupported)
  (check "err path traversal rejected" (tp-unpack-str "/t/trav.pkg" "/fs-err") ldr-e-format))
