;;;; dwarf.lisp - DWARF v4 debug info (.debug_line, .debug_info, .debug_abbrev) for cbcaot (C4).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Reads xcc -g's CBCLINE1 trailer from a CBCEXE04 image, tracks native .text PCs for every
;;;; basic block's CBC instructions during AOT translation (host-neutral: x86-64, AArch64, RV64),
;;;; builds standard DWARF v4 .debug_line / .debug_abbrev / .debug_info sections, and appends them
;;;; (plus .symtab/.strtab for static executables) to elfexe (--exec) and elfso (--shared) outputs.
;;;; When -g is not passed (*dw-active* = 0), nothing is allocated or appended.

(in-package :elfout)

(defconstant +dw-magic+ #x31454E494C434243 "CBCLINE1 trailer magic")

;; Flat-memory scratch buffers in cbcaot's unused 14 MiB window (#x200000 .. #x1000000)
(defconstant +dw-line-buf+   #x00200000)
(defconstant +dw-line-room+  #x00800000) ; 8 MiB for .debug_line
(defconstant +dw-info-buf+   #x00A00000)
(defconstant +dw-info-room+  #x00400000) ; 4 MiB for .debug_info
(defconstant +dw-abbrev-buf+ #x00E00000)
(defconstant +dw-abbrev-room+ #x00010000) ; 64 KiB for .debug_abbrev
(defconstant +dw-sym-buf+    #x00E10000)
(defconstant +dw-sym-room+   #x001F0000) ; ~1.9 MiB for exe .symtab + .strtab

(defconstant +dw-max-files+ 4096)
(defconstant +dw-max-src+   524288)
(defconstant +dw-max-rows+  1048576)
(defconstant +dw-max-fns+   65536)

(declaim (type u8 *dw-active*)
         (type u32 *dw-nfiles* *dw-nsrc* *dw-nrows* *dw-nfns* *dw-code-end*
               *dw-nline* *dw-ninfo* *dw-nabbrev* *dw-last-pc* *dw-last-line*)
         (type u16 *dw-last-file*)
         (type (simple-array u64 (4096)) *dw-file-ea*)
         (type (simple-array u32 (4096)) *dw-file-len*)
         (type (simple-array u32 (524288)) *dw-src-word* *dw-src-file* *dw-src-line*)
         (type (simple-array u32 (1048576)) *dw-row-pc* *dw-row-line*)
         (type (simple-array u16 (1048576)) *dw-row-file*)
         (type (simple-array u64 (65536)) *dw-fn-name*)
         (type (simple-array u32 (65536)) *dw-fn-nlen* *dw-fn-lo* *dw-fn-hi* *dw-fn-line*)
         (type (simple-array u16 (65536)) *dw-fn-file*))

(defparameter *dw-active* 0 "1 when CBCLINE1 debug line data was loaded from the image")
(defparameter *dw-nfiles* 0)
(defparameter *dw-nsrc* 0)
(defparameter *dw-nrows* 0)
(defparameter *dw-nfns* 0)
(defparameter *dw-code-end* 0)
(defparameter *dw-nline* 0)
(defparameter *dw-ninfo* 0)
(defparameter *dw-nabbrev* 0)
(defparameter *dw-last-pc* #xFFFFFFFF)
(defparameter *dw-last-file* 0)
(defparameter *dw-last-line* 0)

(defparameter *dw-file-ea* (make-array +dw-max-files+ :element-type '(unsigned-byte 64) :initial-element 0))
(defparameter *dw-file-len* (make-array +dw-max-files+ :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dw-src-word* (make-array +dw-max-src+ :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dw-src-file* (make-array +dw-max-src+ :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dw-src-line* (make-array +dw-max-src+ :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dw-row-pc* (make-array +dw-max-rows+ :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dw-row-file* (make-array +dw-max-rows+ :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *dw-row-line* (make-array +dw-max-rows+ :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dw-fn-name* (make-array +dw-max-fns+ :element-type '(unsigned-byte 64) :initial-element 0))
(defparameter *dw-fn-nlen* (make-array +dw-max-fns+ :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dw-fn-lo* (make-array +dw-max-fns+ :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dw-fn-hi* (make-array +dw-max-fns+ :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *dw-fn-file* (make-array +dw-max-fns+ :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *dw-fn-line* (make-array +dw-max-fns+ :element-type '(unsigned-byte 32) :initial-element 0))

;;; ---- byte / LEB128 helpers -------------------------------------------------------------------------

(defun dw-get (n ea)
  (declare (type u32 n) (type u64 ea))
  (let ((v 0))
    (declare (type u64 v))
    (dotimes (i n) (setq v (logior v (ash (mem-read 8 (+ ea i)) (* 8 i)))))
    v))

(defun dw-line-byte (b)
  (declare (type u32 b))
  (when (< *dw-nline* +dw-line-room+)
    (mem-write 8 (+ +dw-line-buf+ *dw-nline*) (logand b 255))
    (setq *dw-nline* (+ *dw-nline* 1)))
  nil)

(defun dw-line-le (n v)
  (declare (type u32 n) (type u64 v))
  (dotimes (i n) (dw-line-byte (ldb (byte 8 (* 8 i)) v)))
  nil)

(defun dw-line-uleb (v)
  (declare (type u64 v))
  (loop
    (let ((b (logand v #x7F)))
      (declare (type u32 b))
      (setq v (ash v -7))
      (if (= v 0)
          (progn (dw-line-byte b) (return))
          (dw-line-byte (logior b #x80)))))
  nil)

(defun dw-line-sleb (v)
  (declare (type s64 v))
  (loop
    (let ((b (logand v #x7F)) (more 1))
      (declare (type u32 b) (type u8 more))
      (setq v (ash v -7))
      (when (or (and (= v 0) (= (logand b #x40) 0))
                (and (= v -1) (/= (logand b #x40) 0)))
        (setq more 0))
      (if (= more 0)
          (progn (dw-line-byte b) (return))
          (dw-line-byte (logior b #x80)))))
  nil)

(defun dw-info-byte (b)
  (declare (type u32 b))
  (when (< *dw-ninfo* +dw-info-room+)
    (mem-write 8 (+ +dw-info-buf+ *dw-ninfo*) (logand b 255))
    (setq *dw-ninfo* (+ *dw-ninfo* 1)))
  nil)

(defun dw-info-le (n v)
  (declare (type u32 n) (type u64 v))
  (dotimes (i n) (dw-info-byte (ldb (byte 8 (* 8 i)) v)))
  nil)

(defun dw-info-cstr (ea len)
  (declare (type u64 ea) (type u32 len))
  (dotimes (i len) (dw-info-byte (mem-read 8 (+ ea i))))
  (dw-info-byte 0)
  nil)

(defun dw-abbrev-byte (b)
  (declare (type u32 b))
  (when (< *dw-nabbrev* +dw-abbrev-room+)
    (mem-write 8 (+ +dw-abbrev-buf+ *dw-nabbrev*) (logand b 255))
    (setq *dw-nabbrev* (+ *dw-nabbrev* 1)))
  nil)

(defmacro dw-put-lit (ea text)
  `(progn ,@(loop for c across text for i from 0
                  collect `(mem-write 8 (+ ,ea ,i) ,(char-code c)))
          ,(length text)))

(defun dw-shdr (ea name type flags addr off size link info align entsize)
  (declare (type u64 ea name type flags addr off size link info align entsize))
  (elf-put 4 ea name) (elf-put 4 (+ ea 4) type) (elf-put 8 (+ ea 8) flags) (elf-put 8 (+ ea 16) addr)
  (elf-put 8 (+ ea 24) off) (elf-put 8 (+ ea 32) size) (elf-put 4 (+ ea 40) link) (elf-put 4 (+ ea 44) info)
  (elf-put 8 (+ ea 48) align) (elf-put 8 (+ ea 56) entsize)
  nil)

;;; ---- trailer loading & per-block PC recording ------------------------------------------------------

(defun dwarf-active-p ()
  (if (and (= *dw-active* 1) (> *dw-nrows* 0)) 1 0))

(defun dwarf-reset ()
  (setq *dw-active* 0 *dw-nfiles* 0 *dw-nsrc* 0 *dw-nrows* 0 *dw-nfns* 0 *dw-code-end* 0
        *dw-nline* 0 *dw-ninfo* 0 *dw-nabbrev* 0
        *dw-last-pc* #xFFFFFFFF *dw-last-file* 0 *dw-last-line* 0)
  nil)

(defun dwarf-parse-trailer (at end)
  "Parse xcc -g's CBCLINE1 trailer in flat memory [AT, END)."
  (declare (type u64 at end))
  (dwarf-reset)
  (when (< (- end at) 24) (return-from dwarf-parse-trailer nil))
  (when (/= (dw-get 8 at) +dw-magic+) (return-from dwarf-parse-trailer nil))
  (let ((nf (dw-get 8 (+ at 8))) (ne (dw-get 8 (+ at 16))) (p (+ at 24)))
    (declare (type u64 nf ne p))
    (when (or (= nf 0) (= ne 0) (> nf +dw-max-files+) (> ne +dw-max-src+))
      (return-from dwarf-parse-trailer nil))
    (dotimes (i (wrap 32 nf))
      (when (> (+ p 4) end) (return-from dwarf-parse-trailer nil))
      (let* ((nlen (wrap 32 (dw-get 4 p)))
             (pad (* 4 (ceiling nlen 4))))
        (declare (type u32 nlen pad))
        (setq p (+ p 4))
        (when (> (+ p pad) end) (return-from dwarf-parse-trailer nil))
        (setf (aref *dw-file-ea* i) p (aref *dw-file-len* i) nlen)
        (setq p (+ p pad))))
    (when (> (+ p (* 12 ne)) end) (return-from dwarf-parse-trailer nil))
    (dotimes (i (wrap 32 ne))
      (setf (aref *dw-src-word* i) (wrap 32 (dw-get 4 p))
            (aref *dw-src-file* i) (wrap 32 (dw-get 4 (+ p 4)))
            (aref *dw-src-line* i) (wrap 32 (dw-get 4 (+ p 8))))
      (setq p (+ p 12)))
    (setq *dw-nfiles* (wrap 32 nf) *dw-nsrc* (wrap 32 ne) *dw-active* 1))
  nil)

(defun dw-src-lookup (word-idx)
  "Binary search last CBCLINE1 entry with src-word <= WORD-IDX -> index or #xFFFFFFFF."
  (declare (type u32 word-idx))
  (let ((lo 0) (hi *dw-nsrc*))
    (declare (type u32 lo hi))
    (loop while (< lo hi) do
      (let ((mid (+ lo (ash (- hi lo) -1))))
        (declare (type u32 mid))
        (if (<= (aref *dw-src-word* mid) word-idx)
            (setq lo (+ mid 1))
            (setq hi mid))))
    (if (= lo 0) #xFFFFFFFF (- lo 1))))

(defun dw-push-row (pc file line)
  (declare (type u32 pc line) (type u16 file))
  (when (and (> file 0) (> line 0) (< *dw-nrows* +dw-max-rows+))
    (when (or (= *dw-nrows* 0)
              (and (> pc *dw-last-pc*)
                   (or (/= file *dw-last-file*) (/= line *dw-last-line*))))
      (setf (aref *dw-row-pc* *dw-nrows*) pc
            (aref *dw-row-file* *dw-nrows*) file
            (aref *dw-row-line* *dw-nrows*) line
            *dw-nrows* (+ *dw-nrows* 1)
            *dw-last-pc* pc *dw-last-file* file *dw-last-line* line)))
  nil)

(defun dwarf-record-block (w0 n text-at block-len ipos)
  "Record source-line rows for an AOT block covering CBC words [W0, W0+N) at .text offset TEXT-AT."
  (declare (type u32 w0 n text-at block-len) (type (simple-array u32 (64)) ipos))
  (when (= *dw-active* 0) (return-from dwarf-record-block nil))
  (let ((end (+ text-at block-len)))
    (declare (type u32 end))
    (when (> end *dw-code-end*) (setq *dw-code-end* end)))
  (dotimes (i (min n 64))
    (let ((idx (dw-src-lookup (+ w0 i))))
      (declare (type u32 idx))
      (when (/= idx #xFFFFFFFF)
        (let* ((f (wrap 16 (aref *dw-src-file* idx)))
               (l (aref *dw-src-line* idx))
               (pc (if (= i 0) text-at (+ text-at (aref ipos i)))))
          (declare (type u16 f) (type u32 l pc))
          (dw-push-row pc f l)))))
  nil)

(defun dwarf-record-func (name-ea name-len w0 text-off)
  "Record a C function at .text offset TEXT-OFF (entry CBC word W0) for DW_TAG_subprogram and .symtab."
  (declare (type u64 name-ea) (type u32 name-len w0 text-off))
  (when (or (= *dw-active* 0) (>= *dw-nfns* +dw-max-fns+))
    (return-from dwarf-record-func nil))
  (let* ((idx (dw-src-lookup w0))
         (f (if (/= idx #xFFFFFFFF) (wrap 16 (aref *dw-src-file* idx)) 1))
         (l (if (/= idx #xFFFFFFFF) (aref *dw-src-line* idx) 1))
         (k *dw-nfns*))
    (declare (type u32 idx l k) (type u16 f))
    (setf (aref *dw-fn-name* k) name-ea (aref *dw-fn-nlen* k) name-len
          (aref *dw-fn-lo* k) text-off (aref *dw-fn-hi* k) 0
          (aref *dw-fn-file* k) f (aref *dw-fn-line* k) l
          *dw-nfns* (+ k 1)))
  nil)

;;; ---- DWARF v4 section builders ---------------------------------------------------------------------

(defun dw-finalize-fn-ranges (text-size)
  "Compute disjoint [lo, hi) spans for every recorded function inside [0, *dw-code-end*]."
  (declare (type u32 text-size))
  (let ((limit (if (> *dw-code-end* 0) (min *dw-code-end* text-size) text-size)))
    (declare (type u32 limit))
    (dotimes (i *dw-nfns*)
      (let ((lo (aref *dw-fn-lo* i)) (hi limit))
        (declare (type u32 lo hi))
        (dotimes (j *dw-nfns*)
          (let ((o (aref *dw-fn-lo* j)))
            (declare (type u32 o))
            (when (and (> o lo) (< o hi)) (setq hi o))))
        (setf (aref *dw-fn-hi* i) hi))))
  nil)

(defun dw-build-line (text-vaddr text-size)
  "Build DWARF v4 .debug_line into +dw-line-buf+ for runtime .text address TEXT-VADDR."
  (declare (type u64 text-vaddr) (type u32 text-size))
  (setq *dw-nline* 0)
  ;; Header: unit_length (patched), version=4, header_length (patched)
  (dw-line-le 4 0)
  (dw-line-le 2 4)
  (dw-line-le 4 0)
  (let ((hdr-start *dw-nline*))
    (declare (type u32 hdr-start))
    (dw-line-byte 1)    ; minimum_instruction_length = 1
    (dw-line-byte 1)    ; maximum_operations_per_instruction = 1 (DWARF v4)
    (dw-line-byte 1)    ; default_is_stmt = 1
    (dw-line-byte #xFB) ; line_base = -5
    (dw-line-byte 14)   ; line_range = 14
    (dw-line-byte 13)   ; opcode_base = 13
    ;; standard_opcode_lengths[1..12]
    (dw-line-byte 0) (dw-line-byte 1) (dw-line-byte 1) (dw-line-byte 1)
    (dw-line-byte 1) (dw-line-byte 0) (dw-line-byte 0) (dw-line-byte 0)
    (dw-line-byte 1) (dw-line-byte 0) (dw-line-byte 0) (dw-line-byte 1)
    ;; include_directories: empty (0)
    (dw-line-byte 0)
    ;; file_names: 1..*dw-nfiles*
    (dotimes (i *dw-nfiles*)
      (let ((ea (aref *dw-file-ea* i)) (nlen (aref *dw-file-len* i)))
        (declare (type u64 ea) (type u32 nlen))
        (dotimes (k nlen) (dw-line-byte (mem-read 8 (+ ea k))))
        (dw-line-byte 0) ; NUL terminator
        (dw-line-byte 0) ; dir index 0
        (dw-line-byte 0) ; mtime 0
        (dw-line-byte 0))) ; size 0
    (dw-line-byte 0) ; end of file_names
    ;; Patch header_length
    (elf-put 4 (+ +dw-line-buf+ 6) (- *dw-nline* hdr-start)))
  ;; Line Number Program
  (when (> *dw-nrows* 0)
    (let ((cur-pc (aref *dw-row-pc* 0)) (cur-file 1) (cur-line 1))
      (declare (type u32 cur-pc cur-file cur-line))
      ;; DW_LNE_set_address (extended opcode 2, length 9 = 1 + 8)
      (dw-line-byte 0) (dw-line-byte 9) (dw-line-byte 2)
      (dw-line-le 8 (+ text-vaddr cur-pc))
      (dotimes (i *dw-nrows*)
        (let ((rpc (aref *dw-row-pc* i))
              (rf (aref *dw-row-file* i))
              (rl (aref *dw-row-line* i)))
          (declare (type u32 rpc rf rl))
          (when (or (= i 0) (>= rpc cur-pc))
            (when (/= rf cur-file)
              (dw-line-byte 4) ; DW_LNS_set_file
              (dw-line-uleb rf)
              (setq cur-file rf))
            (when (> rpc cur-pc)
              (dw-line-byte 2) ; DW_LNS_advance_pc
              (dw-line-uleb (- rpc cur-pc))
              (setq cur-pc rpc))
            (when (/= rl cur-line)
              (dw-line-byte 3) ; DW_LNS_advance_line
              (dw-line-sleb (- (the s64 rl) (the s64 cur-line)))
              (setq cur-line rl))
            (dw-line-byte 1)))) ; DW_LNS_copy
      ;; End sequence at end of .text
      (let* ((end-pc (if (> *dw-code-end* cur-pc) *dw-code-end* (if (> text-size cur-pc) text-size (+ cur-pc 1))))
             (da (- end-pc cur-pc)))
        (declare (type u32 end-pc da))
        (when (> da 0)
          (dw-line-byte 2)
          (dw-line-uleb da)))
      (dw-line-byte 0) (dw-line-byte 1) (dw-line-byte 1))) ; DW_LNE_end_sequence
  ;; Patch unit_length
  (elf-put 4 +dw-line-buf+ (- *dw-nline* 4))
  nil)

(defun dw-build-abbrev ()
  "Build minimal DWARF v4 .debug_abbrev (CU + subprogram) into +dw-abbrev-buf+."
  (setq *dw-nabbrev* 0)
  ;; Abbrev 1: DW_TAG_compile_unit (0x11), DW_CHILDREN_yes (1)
  (dw-abbrev-byte 1) (dw-abbrev-byte #x11) (dw-abbrev-byte 1)
  (dw-abbrev-byte #x25) (dw-abbrev-byte #x08) ; DW_AT_producer, DW_FORM_string
  (dw-abbrev-byte #x13) (dw-abbrev-byte #x05) ; DW_AT_language, DW_FORM_data2
  (dw-abbrev-byte #x03) (dw-abbrev-byte #x08) ; DW_AT_name, DW_FORM_string
  (dw-abbrev-byte #x1B) (dw-abbrev-byte #x08) ; DW_AT_comp_dir, DW_FORM_string
  (dw-abbrev-byte #x11) (dw-abbrev-byte #x01) ; DW_AT_low_pc, DW_FORM_addr
  (dw-abbrev-byte #x12) (dw-abbrev-byte #x06) ; DW_AT_high_pc, DW_FORM_data4 (offset from low_pc)
  (dw-abbrev-byte #x10) (dw-abbrev-byte #x17) ; DW_AT_stmt_list, DW_FORM_sec_offset
  (dw-abbrev-byte 0) (dw-abbrev-byte 0)
  ;; Abbrev 2: DW_TAG_subprogram (0x2E), DW_CHILDREN_no (0)
  (dw-abbrev-byte 2) (dw-abbrev-byte #x2E) (dw-abbrev-byte 0)
  (dw-abbrev-byte #x03) (dw-abbrev-byte #x08) ; DW_AT_name, DW_FORM_string
  (dw-abbrev-byte #x11) (dw-abbrev-byte #x01) ; DW_AT_low_pc, DW_FORM_addr
  (dw-abbrev-byte #x12) (dw-abbrev-byte #x06) ; DW_AT_high_pc, DW_FORM_data4 (offset from low_pc)
  (dw-abbrev-byte #x3A) (dw-abbrev-byte #x06) ; DW_AT_decl_file, DW_FORM_data4
  (dw-abbrev-byte #x3B) (dw-abbrev-byte #x06) ; DW_AT_decl_line, DW_FORM_data4
  (dw-abbrev-byte 0) (dw-abbrev-byte 0)
  ;; End of table
  (dw-abbrev-byte 0)
  nil)

(defun dw-build-info (text-vaddr text-size)
  "Build DWARF v4 .debug_info (1 CU + DW_TAG_subprogram per C function) into +dw-info-buf+."
  (declare (type u64 text-vaddr) (type u32 text-size))
  (setq *dw-ninfo* 0)
  ;; CU header: unit_length (patched), version=4, abbrev_offset=0, address_size=8
  (dw-info-le 4 0)
  (dw-info-le 2 4)
  (dw-info-le 4 0)
  (dw-info-byte 8)
  ;; DIE 1: DW_TAG_compile_unit (abbrev 1)
  (dw-info-byte 1)
  (dw-info-byte 120) (dw-info-byte 99) (dw-info-byte 99) (dw-info-byte 0) ; "xcc\0"
  (dw-info-le 2 #x000C)                                                    ; DW_LANG_C99
  (if (> *dw-nfiles* 0)
      (dw-info-cstr (aref *dw-file-ea* 0) (aref *dw-file-len* 0))
      (dw-info-byte 0))
  (dw-info-byte 46) (dw-info-byte 0)                                       ; ".\0"
  (dw-info-le 8 text-vaddr)
  (dw-info-le 4 text-size)
  (dw-info-le 4 0)                                                         ; stmt_list = 0
  ;; Child DIEs: DW_TAG_subprogram (abbrev 2)
  (dotimes (i *dw-nfns*)
    (let ((lo (aref *dw-fn-lo* i)) (hi (aref *dw-fn-hi* i)))
      (declare (type u32 lo hi))
      (when (and (< lo hi) (<= hi text-size))
        (dw-info-byte 2)
        (dw-info-cstr (aref *dw-fn-name* i) (aref *dw-fn-nlen* i))
        (dw-info-le 8 (+ text-vaddr lo))
        (dw-info-le 4 (- hi lo))
        (dw-info-le 4 (aref *dw-fn-file* i))
        (dw-info-le 4 (aref *dw-fn-line* i)))))
  ;; End of CU children
  (dw-info-byte 0)
  ;; Patch unit_length
  (elf-put 4 +dw-info-buf+ (- *dw-ninfo* 4))
  nil)

(defun dwarf-build (text-vaddr text-size)
  (declare (type u64 text-vaddr) (type u32 text-size))
  (dw-finalize-fn-ranges text-size)
  (dw-build-line text-vaddr text-size)
  (dw-build-abbrev)
  (dw-build-info text-vaddr text-size)
  nil)

;;; ---- ELF executable (--exec) and shared library (--shared) section appenders -----------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *dw-exe-shstr*
    "|.text|.symtab|.strtab|.debug_info|.debug_abbrev|.debug_line|.shstrtab|")
  (defparameter *dw-so-extra-shstr*
    ".debug_info|.debug_abbrev|.debug_line|")

  (defun dw-exe-sh-off-fn (name)
    (let ((p (search (concatenate 'string "|" name "|") *dw-exe-shstr*)))
      (unless p (error "dw-exe-sh-off: unknown ~S" name))
      (+ p 1))))

(defconstant +dw-exe-shstr-len+ (length *dw-exe-shstr*))
(defconstant +dw-so-extra-shstr-len+ (length *dw-so-extra-shstr*))

(defmacro dw-exe-sh-off (name) (dw-exe-sh-off-fn name))

(defmacro dw-put-exe-shstr (ea)
  `(progn ,@(loop for c across *dw-exe-shstr* for i from 0
                  collect `(mem-write 8 (+ ,ea ,i) ,(if (char= c #\|) 0 (char-code c))))))

(defmacro dw-put-so-extra-shstr (ea)
  `(progn ,@(loop for c across *dw-so-extra-shstr* for i from 0
                  collect `(mem-write 8 (+ ,ea ,i) ,(if (char= c #\|) 0 (char-code c))))))

(defun dwarf-append-exe (ea size room text-vaddr ftext ntext)
  "Append .symtab, .strtab, .debug_info, .debug_abbrev, .debug_line, .shstrtab, and section headers
   to the static ELF executable written at EA (current SIZE bytes) -> new size (0 on overflow)."
  (declare (type u64 ea size room text-vaddr ftext) (type u32 ntext))
  (when (= (dwarf-active-p) 0) (return-from dwarf-append-exe size))
  (dwarf-build text-vaddr ntext)
  ;; Build .symtab + .strtab in +dw-sym-buf+ (1 null sym + valid function syms)
  (let ((nvalid 0) (str-sz 1))
    (declare (type u32 nvalid str-sz))
    (dotimes (i *dw-nfns*)
      (let ((lo (aref *dw-fn-lo* i)) (hi (aref *dw-fn-hi* i)) (nl (aref *dw-fn-nlen* i)))
        (declare (type u32 lo hi nl))
        (when (and (< lo hi) (<= hi ntext) (< (+ (* 24 (+ nvalid 2)) str-sz nl 1) +dw-sym-room+))
          (setq nvalid (+ nvalid 1) str-sz (+ str-sz nl 1)))))
    (let* ((nsym (+ 1 nvalid))
           (sym-sz (* 24 nsym))
           (off-sym (elf-align size 8))
           (off-str (+ off-sym sym-sz))
           (off-info (elf-align (+ off-str str-sz) 4))
           (off-abbrev (+ off-info *dw-ninfo*))
           (off-line (+ off-abbrev *dw-nabbrev*))
           (off-shstr (+ off-line *dw-nline*))
           (off-shdr (elf-align (+ off-shstr +dw-exe-shstr-len+) 8))
           (new-size (+ off-shdr (* 8 64))))
      (declare (type u32 nsym sym-sz)
               (type u64 off-sym off-str off-info off-abbrev off-line off-shstr off-shdr new-size))
      (when (> new-size room)
        (elf-full "the executable's debug sections" new-size room)
        (return-from dwarf-append-exe 0))
      (loop for p from size below new-size do (mem-write 8 (+ ea p) 0))
      ;; Write .symtab (null entry 0 already zeroed) and .strtab (byte 0 already 0)
      (let ((si 1) (so 1))
        (declare (type u32 si so))
        (dotimes (i *dw-nfns*)
          (let ((lo (aref *dw-fn-lo* i)) (hi (aref *dw-fn-hi* i))
                (nea (aref *dw-fn-name* i)) (nl (aref *dw-fn-nlen* i)))
            (declare (type u32 lo hi nl) (type u64 nea))
            (when (and (< lo hi) (<= hi ntext) (< si nsym))
              (let ((se (+ ea off-sym (* 24 si))))
                (declare (type u64 se))
                (elf-put 4 se so)                   ; st_name
                (mem-write 8 (+ se 4) #x12)         ; STB_GLOBAL | STT_FUNC
                (mem-write 8 (+ se 5) 0)            ; STV_DEFAULT
                (elf-put 2 (+ se 6) 1)              ; st_shndx = .text (section 1)
                (elf-put 8 (+ se 8) (+ text-vaddr lo))
                (elf-put 8 (+ se 16) (- hi lo)))
              (dotimes (k nl) (mem-write 8 (+ ea off-str so k) (mem-read 8 (+ nea k))))
              (mem-write 8 (+ ea off-str so nl) 0)
              (setq si (+ si 1) so (+ so nl 1))))))
      ;; Copy .debug_info, .debug_abbrev, .debug_line, .shstrtab
      (dotimes (i *dw-ninfo*) (mem-write 8 (+ ea off-info i) (mem-read 8 (+ +dw-info-buf+ i))))
      (dotimes (i *dw-nabbrev*) (mem-write 8 (+ ea off-abbrev i) (mem-read 8 (+ +dw-abbrev-buf+ i))))
      (dotimes (i *dw-nline*) (mem-write 8 (+ ea off-line i) (mem-read 8 (+ +dw-line-buf+ i))))
      (dw-put-exe-shstr (+ ea off-shstr))
      ;; 8 Section Headers: 0=NULL, 1=.text, 2=.symtab, 3=.strtab, 4=.debug_info, 5=.debug_abbrev, 6=.debug_line, 7=.shstrtab
      (let ((sh (+ ea off-shdr)))
        (declare (type u64 sh))
        (dw-shdr (+ sh 64)  (dw-exe-sh-off ".text")         1 6 text-vaddr ftext ntext 0 0 16 0)
        (dw-shdr (+ sh 128) (dw-exe-sh-off ".symtab")       2 0 0 off-sym sym-sz 3 1 8 24)
        (dw-shdr (+ sh 192) (dw-exe-sh-off ".strtab")       3 0 0 off-str str-sz 0 0 1 0)
        (dw-shdr (+ sh 256) (dw-exe-sh-off ".debug_info")   1 0 0 off-info *dw-ninfo* 0 0 1 0)
        (dw-shdr (+ sh 320) (dw-exe-sh-off ".debug_abbrev") 1 0 0 off-abbrev *dw-nabbrev* 0 0 1 0)
        (dw-shdr (+ sh 384) (dw-exe-sh-off ".debug_line")   1 0 0 off-line *dw-nline* 0 0 1 0)
        (dw-shdr (+ sh 448) (dw-exe-sh-off ".shstrtab")     3 0 0 off-shstr +dw-exe-shstr-len+ 0 0 1 0))
      ;; Patch ELF64 header section table fields
      (elf-put 8 (+ ea 40) off-shdr)
      (elf-put 2 (+ ea 58) 64)
      (elf-put 2 (+ ea 60) 8)
      (elf-put 2 (+ ea 62) 7)
      new-size)))

(defun dwarf-append-so (ea off-shstr off-shdr off-text text-size total-size room)
  "Append .debug_info, .debug_abbrev, .debug_line and 3 extra section headers to an ET_DYN shared
   library written by elfso.lisp -> new total size (0 on overflow)."
  (declare (type u64 ea off-shstr off-shdr off-text total-size room) (type u32 text-size))
  (when (= (dwarf-active-p) 0) (return-from dwarf-append-so total-size))
  (dwarf-build off-text text-size)
  (let* ((old-shstr-len (wrap 32 (dw-get 8 (+ ea off-shdr (* 12 64) 32))))
         (new-shstr-len (+ old-shstr-len +dw-so-extra-shstr-len+))
         (off-info (elf-align total-size 4))
         (off-abbrev (+ off-info *dw-ninfo*))
         (off-line (+ off-abbrev *dw-nabbrev*))
         (off-new-shstr (+ off-line *dw-nline*))
         (off-new-shdr (elf-align (+ off-new-shstr new-shstr-len) 8))
         (new-size (+ off-new-shdr (* 16 64))))
    (declare (type u32 old-shstr-len new-shstr-len)
             (type u64 off-info off-abbrev off-line off-new-shstr off-new-shdr new-size))
    (when (> new-size room)
      (elf-full "the shared library's debug sections" new-size room)
      (return-from dwarf-append-so 0))
    (loop for p from total-size below new-size do (mem-write 8 (+ ea p) 0))
    (dotimes (i *dw-ninfo*) (mem-write 8 (+ ea off-info i) (mem-read 8 (+ +dw-info-buf+ i))))
    (dotimes (i *dw-nabbrev*) (mem-write 8 (+ ea off-abbrev i) (mem-read 8 (+ +dw-abbrev-buf+ i))))
    (dotimes (i *dw-nline*) (mem-write 8 (+ ea off-line i) (mem-read 8 (+ +dw-line-buf+ i))))
    ;; Extended .shstrtab: copy original + append ".debug_info\0.debug_abbrev\0.debug_line\0"
    (dotimes (i old-shstr-len) (mem-write 8 (+ ea off-new-shstr i) (mem-read 8 (+ ea off-shstr i))))
    (dw-put-so-extra-shstr (+ ea off-new-shstr old-shstr-len))
    ;; Copy original 13 section headers, redirect section 12 (.shstrtab), append 13..15
    (dotimes (i (* 13 64)) (mem-write 8 (+ ea off-new-shdr i) (mem-read 8 (+ ea off-shdr i))))
    (elf-put 8 (+ ea off-new-shdr (* 12 64) 24) off-new-shstr)
    (elf-put 8 (+ ea off-new-shdr (* 12 64) 32) new-shstr-len)
    (let ((sh (+ ea off-new-shdr)))
      (declare (type u64 sh))
      (dw-shdr (+ sh (* 13 64)) old-shstr-len 1 0 0 off-info *dw-ninfo* 0 0 1 0)
      (dw-shdr (+ sh (* 14 64)) (+ old-shstr-len 12) 1 0 0 off-abbrev *dw-nabbrev* 0 0 1 0)
      (dw-shdr (+ sh (* 15 64)) (+ old-shstr-len 26) 1 0 0 off-line *dw-nline* 0 0 1 0))
    (elf-put 8 (+ ea 40) off-new-shdr)
    (elf-put 2 (+ ea 60) 16)
    new-size))
