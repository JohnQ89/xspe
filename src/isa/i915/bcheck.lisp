;;;; bcheck.lisp - every batch checked before the kernel's driver gets it: known commands only, lengths, addresses in our buffers, an end.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The GPU of fbsd-srv also runs the user's desktop. A batch that hangs the GPU resets it; a batch that
;;;; writes outside our buffers can damage what others have there. So I915-DRM-EXEC (drm.lisp) gives the
;;;; driver no batch that this check refuses:
;;;;
;;;;   * each command is one of *I915-BATCH-ALLOWED* on the model's generation, read from its header as
;;;;     genxml's opcode and mask (i915-cmd-opcode); any other command is refused, MI_BATCH_BUFFER_START
;;;;     (a jump to another batch) among them, and the privileged MI commands;
;;;;   * its length (genxml's "DWord Length" plus the bias, or its fixed length) stays in the batch;
;;;;   * each field of type "address" is 0 (not used) or inside one of the buffers the batch is given (drm-gpu,
;;;;     drm-bytes, drm-use): in another the GPU would find no page;
;;;;   * the fields of *I915-BATCH-ZERO* are 0: no write through the global GTT, no MMIO write after a
;;;;     PIPE_CONTROL;
;;;;   * MI_LOAD_REGISTER_IMM writes only the registers of *I915-LRI-ALLOWED*;
;;;;   * STATE_BASE_ADDRESS: each base given (its "Modify Enable" set) with its size, inside one buffer;
;;;;     MEDIA_CURBE_LOAD's and MEDIA_INTERFACE_DESCRIPTOR_LOAD's data inside the dynamic state;
;;;;   * each interface descriptor's binding table and its RENDER_SURFACE_STATEs inside the surface state's
;;;;     64 KiB, each surface linear 2D, its rows (pitch x height) inside one buffer, or a raw buffer, its bytes
;;;;     inside one, or null;
;;;;   * GPGPU_WALKER: at most +I915-WALK-GROUPS+ thread groups (no long run);
;;;;   * an MI_BATCH_BUFFER_END, and after it MI_NOOP only.
;;;;
;;;; It also says whether the batch ends with a dispatch's writes still in the data cache (DRM-UNFLUSHED): such a
;;;; batch runs, but gives no sync file to another unit (I915-DRM-EXEC-FENCED). A draw leaves its writes in the render
;;;; and depth caches too: 3DPRIMITIVE sets it when *I915-BATCH-ALLOWED* takes it, and only a flush of those caches
;;;; beside the data cache's clears it then.
;;;;
;;;;   (i915-batch-check d bo dwords)   1, or 0 with the dword, the command and the reason said
;;;;
;;;; The tests (tests/isa/i915/bcheck.lisp) give it good batches and one bad batch for each rule.

(in-package :isa.i915)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *i915-batch-allowed*
    '("MI_NOOP" "MI_BATCH_BUFFER_END" "MI_STORE_DATA_IMM" "MI_LOAD_REGISTER_IMM" "PIPE_CONTROL"
      "PIPELINE_SELECT" "STATE_BASE_ADDRESS" "MEDIA_VFE_STATE" "MEDIA_CURBE_LOAD"
      "MEDIA_INTERFACE_DESCRIPTOR_LOAD" "GPGPU_WALKER" "MEDIA_STATE_FLUSH")
    "the commands a batch of ours may hold (those the generation has)")
  (defparameter *i915-batch-zero*
    '(("MI_STORE_DATA_IMM" "Use Global GTT") ("PIPE_CONTROL" "Destination Address Type")
      ("PIPE_CONTROL" "LRI Post Sync Operation"))
    "fields that must be 0 (where the generation's command has them)")
  (defparameter *i915-lri-allowed* '("GPGPU_DISPATCHDIMX" "GPGPU_DISPATCHDIMY" "GPGPU_DISPATCHDIMZ")
    "the registers MI_LOAD_REGISTER_IMM may write (those the generation has): an indirect dispatch's size"))

;; the surfaces our shaders use, as the check, the emitters and the EU guest name them
(defconstant +surf-r32-uint+ 215 "SURFACE_FORMAT R32_UINT ([MESAINTEL] isl.h, ISL_FORMAT_R32_UINT): typed messages")
(defconstant +surf-raw+ 511 "SURFACE_FORMAT RAW ([MESAINTEL] isl.h, ISL_FORMAT_RAW): untyped messages, a byte address")

(defconstant +i915-walk-groups+ 1048576 "GPGPU_WALKER's thread groups at most")

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun i915-check-names ()
    "the allowed commands the generation has, those with the widest opcode mask first"
    (stable-sort (remove-if-not (lambda (n) (find-if (lambda (f) (and (string= (first f) n)
                                                                     (member (i915-gen) (getf (second f) :gens))))
                                                    *i915-cmds*))
                                *i915-batch-allowed*)
                 #'> :key (lambda (n) (logcount (second (i915-cmd-opcode (i915-cmd-spec n)))))))

  (defun i915-check-field-read (spec field at)
    "a form reading FIELD of command SPEC whose header is dword AT of the map M (the variable): one dword, or
     two read as a qword"
    (destructuring-bind (name lo hi &rest r) (i915-field-spec spec field)
      (declare (ignore name r))
      (let* ((k (floor lo 32)) (l (- lo (* 32 k))) (h (- hi (* 32 k))))
        (cond ((<= h 31) `(bit-field (host-dev-map-read32 m (* 4 (+ ,at ,k))) ,l ,(1+ (- h l))))
              ((<= h 63) `(bit-field (logior (host-dev-map-read32 m (* 4 (+ ,at ,k)))
                                             (ash (host-dev-map-read32 m (* 4 (+ ,at ,(1+ k)))) 32))
                                     ,l ,(1+ (- h l))))
              (t (error "~A.~A spans three dwords" (first spec) field))))))

  (defun i915-check-address-read (spec field at)
    "an address field's value as a byte address: its bits in place, the bits below them 0"
    (destructuring-bind (name lo hi &rest r) (i915-field-spec spec field)
      (declare (ignore name r))
      `(ash ,(i915-check-field-read spec field at) ,(- lo (* 32 (floor lo 32)))))))

(defmacro i915-check-get (cmd field at)
  "FIELD of command CMD at dword AT of the map M; 0 where the generation has no CMD"
  (if (member cmd (i915-check-names) :test #'string=)
      (i915-check-field-read (i915-cmd-spec cmd) field at)
      0))

(defmacro i915-check-flushes (at)
  "1 when the PIPE_CONTROL at dword AT waits for the work before it and flushes the data cache, else 0 (always
   where the generation's has no such flush)"
  (let ((spec (and (member "PIPE_CONTROL" (i915-check-names) :test #'string=) (i915-cmd-spec "PIPE_CONTROL"))))
    (if (every (lambda (f) (find f (and spec (i915-spec-fields spec)) :key #'first :test #'string=))
               '("DC Flush Enable" "Command Streamer Stall Enable"))
        `(logand (i915-check-get "PIPE_CONTROL" "DC Flush Enable" ,at)
                 (i915-check-get "PIPE_CONTROL" "Command Streamer Stall Enable" ,at))
        0)))

(defmacro i915-check-classify (w)
  "the number (from 1) of the allowed command whose header W is, or 0"
  `(cond ,@(loop for n in (i915-check-names) for k from 1
                 collect (destructuring-bind (op mask) (i915-cmd-opcode (i915-cmd-spec n))
                           `((= (logand ,w ,mask) ,op) ,k)))
         (t 0)))

(defmacro i915-check-name (k)
  "the name of allowed command K"
  `(cond ,@(loop for n in (i915-check-names) for i from 1 collect `((= ,k ,i) ,n)) (t "?")))

(defmacro i915-check-number (name)
  (let ((p (position name (i915-check-names) :test #'string=)))
    (if p (1+ p) 0)))

(defmacro i915-check-length (k w)
  "the length in dwords of allowed command K whose header is W"
  `(cond ,@(loop for n in (i915-check-names) for i from 1
                 collect (let* ((spec (i915-cmd-spec n))
                                (f (find "DWord Length" (i915-spec-fields spec) :key #'first :test #'string=)))
                           `((= ,k ,i)
                             ,(if f
                                  `(+ (bit-field ,w ,(second f) ,(1+ (- (third f) (second f))))
                                      ,(getf (second spec) :bias))
                                  (getf (second spec) :length)))))
         (t 1)))

(defun i915-check-say (at w what)
  "\"i915: the batch is refused: dword AT (W): WHAT\" -> 0"
  (declare (type u32 at w))
  (host-write-string "i915: the batch is refused: dword ")
  (host-write-udec at)
  (host-write-string " (")
  (host-write-hex w 8)
  (host-write-string "): ")
  (host-write-string what)
  (host-newline)
  0)

(defun i915-check-in (d a n)
  "1 when the N bytes at GPU address A are inside one buffer of D that the batch uses, else 0"
  (declare (type i915-drm d) (type u64 a n))
  (let ((r 0))
    (declare (type u8 r))
    (dotimes (i (drm-nbos d))
      (when (and (/= (aref (drm-use d) i) +drm-unused+) (>= a (aref (drm-gpu d) i))
                 (<= (+ a n) (+ (aref (drm-gpu d) i) (aref (drm-bytes d) i))))
        (setq r 1)))
    r))

(defmacro i915-check-addresses (k at)
  "the address fields of allowed command K at dword AT: each 0 or inside a buffer (4 bytes at least) -> 1, or
   the refusal (0)"
  `(cond ,@(loop for n in (i915-check-names) for i from 1
                 for spec = (i915-cmd-spec n)
                 for addrs = (remove-if-not (lambda (f) (and (string= (fourth f) "address") (not (getf (nthcdr 4 f) :outside))))
                                            (i915-spec-fields spec))
                 when addrs
                   collect `((= ,k ,i)
                             (let ((ok 1))
                               (declare (type u8 ok))
                               ,@(loop for f in addrs
                                       collect `(let ((a ,(i915-check-address-read spec (first f) at)))
                                                  (declare (type u64 a))
                                                  (when (and (/= a 0) (= (i915-check-in d a 4) 0))
                                                    (setq ok (i915-check-say ,at w ,(format nil "~A's ~A is in no buffer of ours" n (first f)))))))
                               ok)))
         (t 1)))

(defmacro i915-check-zeros (k at)
  "the fields of *I915-BATCH-ZERO* of allowed command K: 0 -> 1, or the refusal (0)"
  `(cond ,@(loop for n in (i915-check-names) for i from 1
                 for spec = (i915-cmd-spec n)
                 for zs = (remove-if-not (lambda (z) (and (string= (first z) n)
                                                          (find (second z) (i915-spec-fields spec) :key #'first :test #'string=)))
                                         *i915-batch-zero*)
                 when zs
                   collect `((= ,k ,i)
                             (cond ,@(loop for z in zs
                                           collect `((/= ,(i915-check-field-read spec (second z) at) 0)
                                                     (i915-check-say ,at w ,(format nil "~A's ~A is set" n (second z)))))
                                   (t 1))))
         (t 1)))

(defmacro i915-check-lri-reg-p (offset)
  "1 when the MMIO OFFSET is one of the registers *I915-LRI-ALLOWED* (each its whole length), else 0"
  `(if (or ,@(loop for r in *i915-lri-allowed*
                   for spec = (find-if (lambda (f) (and (string= (first f) r) (member (i915-gen) (getf (second f) :gens))))
                                       *i915-regs*)
                   when spec
                     collect (let ((num (getf (second spec) :num)) (len (* 4 (or (getf (second spec) :length) 1))))
                               `(and (>= ,offset ,num) (< ,offset ,(+ num len)))))
           nil)
       1 0))

(defmacro i915-check-sba (at)
  "STATE_BASE_ADDRESS at dword AT: each base that is modified inside a buffer with its size (4 KiB pages; the
   surface state's 64 KiB from its base) -> the dynamic state's base and size as (dyn-base dyn-size) set, 1;
   or the refusal (0)"
  (flet ((get (f) (i915-check-field-read (i915-cmd-spec "STATE_BASE_ADDRESS") f at))
         (addr (f) (i915-check-address-read (i915-cmd-spec "STATE_BASE_ADDRESS") f at)))
    `(let ((ok 1))
       (declare (type u8 ok))
       ,@(loop for (base size) in '(("General State" "General State Buffer Size")
                                    ("Dynamic State" "Dynamic State Buffer Size")
                                    ("Indirect Object" "Indirect Object Buffer Size")
                                    ("Instruction" "Instruction Buffer Size"))
               collect `(when (= ,(get (format nil "~A Base Address Modify Enable" base)) 1)
                          (let ((a ,(addr (format nil "~A Base Address" base))) (n (* 4096 ,(get size))))
                            (declare (type u64 a n))
                            (when (or (= n 0) (= (i915-check-in d a n) 0))
                              (setq ok (i915-check-say ,at w ,(format nil "STATE_BASE_ADDRESS's ~A (and its size) in no buffer of ours" base))))
                            ,@(when (string= base "Dynamic State") '((setq dyn-base a dyn-size n))))))
       (when (= ,(get "Surface State Base Address Modify Enable") 1)
         (setq ss-base ,(addr "Surface State Base Address"))
         (when (= (i915-check-in d ss-base 65536) 0)
           (setq ok (i915-check-say ,at w "STATE_BASE_ADDRESS's Surface State (64 KiB) in no buffer of ours"))))
       ok)))

(defun i915-check-bo-of (d a n)
  "the buffer of D the N bytes at GPU address A are inside, or 255"
  (declare (type i915-drm d) (type u64 a n))
  (let ((r 255))
    (declare (type u32 r))
    (dotimes (i (drm-nbos d))
      (when (and (/= (aref (drm-use d) i) +drm-unused+) (>= a (aref (drm-gpu d) i))
                 (<= (+ a n) (+ (aref (drm-gpu d) i) (aref (drm-bytes d) i))))
        (setq r i)))
    r))

(defmacro i915-check-struct (name field at)
  "FIELD of struct NAME at dword AT of the map M (an address field as its byte address)"
  (let ((spec (i915-struct-spec name)))
    (if (member (fourth (i915-field-spec spec field)) '("address" "offset") :test #'string=)
        (i915-check-address-read spec field at)
        (i915-check-field-read spec field at))))

(defun i915-check-surfaces (d at ss-base)
  "the binding table of the interface descriptor at GPU address AT and its RENDER_SURFACE_STATEs: the table
   and the states inside the surface state's 64 KiB, each surface linear 2D, a raw buffer (or null) and its bytes
   inside one buffer of ours -> 1, or 0 said"
  (declare (type i915-drm d) (type u64 at ss-base))
  (let ((bo (i915-check-bo-of d at 32)) (ssbo (i915-check-bo-of d ss-base 65536)))
    (declare (type u32 bo ssbo))
    (when (= bo 255) (return-from i915-check-surfaces (i915-check-say 0 0 "an interface descriptor in no buffer of ours")))
    ;; what the CPU cannot read is not checked, so not taken
    (when (or (= (aref (drm-map d) bo) 0) (and (/= ssbo 255) (= (aref (drm-map d) ssbo) 0)))
      (return-from i915-check-surfaces (i915-check-say 0 bo "an interface descriptor or surface state in a buffer with no map")))
    (let* ((m (aref (drm-map d) bo)) (idd (floor (- at (aref (drm-gpu d) bo)) 4))
           (count (i915-check-struct "INTERFACE_DESCRIPTOR_DATA" "Binding Table Entry Count" idd))
           (bt (i915-check-struct "INTERFACE_DESCRIPTOR_DATA" "Binding Table Pointer" idd)))
      (declare (type u32 m idd count) (type u64 bt))
      (when (= count 0) (return-from i915-check-surfaces 1))
      (when (or (= ssbo 255) (> (+ bt (* 4 count)) 65536))
        (return-from i915-check-surfaces (i915-check-say idd count "a binding table outside the surface state")))
      (let ((sm (aref (drm-map d) ssbo)) (base (- ss-base (aref (drm-gpu d) ssbo))))
        (declare (type u32 sm) (type u64 base))
        (dotimes (k count)
          (let ((off (logand (host-dev-map-read32 sm (+ base bt (* 4 k))) #xFFFFFFC0)))
            (declare (type u64 off))
            (when (> (+ off 64) 65536)
              (return-from i915-check-surfaces (i915-check-say k off "a surface state outside the surface state")))
            (let* ((m sm) (ss (floor (+ base off) 4))
                   (type (i915-check-struct "RENDER_SURFACE_STATE" "Surface Type" ss))
                   (tile (i915-check-struct "RENDER_SURFACE_STATE" "Tile Mode" ss))
                   (a (i915-check-struct "RENDER_SURFACE_STATE" "Surface Base Address" ss))
                   (w (i915-check-struct "RENDER_SURFACE_STATE" "Width" ss))
                   (h (i915-check-struct "RENDER_SURFACE_STATE" "Height" ss))
                   (depth (i915-check-struct "RENDER_SURFACE_STATE" "Depth" ss))
                   (pitch (+ 1 (i915-check-struct "RENDER_SURFACE_STATE" "Surface Pitch" ss))))
              (declare (type u32 m ss type tile) (type u64 a w h depth pitch))
              (cond ((= type 7) nil)
                    ((or (/= tile 0) (and (/= type 1) (/= type 4)))
                     (return-from i915-check-surfaces (i915-check-say k type "a surface neither linear 2D nor a buffer")))
                    ((= type 4)
                     ;; format RAW alone: its entries are bytes, the count less one in the three fields
                     (when (/= (i915-check-struct "RENDER_SURFACE_STATE" "Surface Format" ss) +surf-raw+)
                       (return-from i915-check-surfaces (i915-check-say k type "a buffer's surface not raw")))
                     (when (= (i915-check-in d a (+ 1 w (ash h 7) (ash depth 21))) 0)
                       (return-from i915-check-surfaces (i915-check-say k (wrap 32 a) "a raw buffer's bytes in no buffer of ours"))))
                    ((= (i915-check-in d a (* (+ h 1) pitch)) 0)
                     (return-from i915-check-surfaces (i915-check-say k (wrap 32 a) "a surface's rows in no buffer of ours"))))))))))
  1)

(defun i915-batch-check (d bo dwords)
  "the DWORDS of buffer BO of D checked as a batch -> 1, or 0 with the reason said"
  (declare (type i915-drm d) (type u8 bo) (type u32 dwords))
  (when (= (aref (drm-map d) bo) 0)
    (return-from i915-batch-check (i915-check-say 0 bo "a batch in a buffer with no map")))
  (setf (drm-unflushed d) 0)
  (let ((m (aref (drm-map d) bo)) (at 0) (ended 0) (dyn-base 0) (dyn-size 0) (ss-base 0))
    (declare (type u32 m at) (type u8 ended) (type u64 dyn-base dyn-size ss-base))
    (when (or (= dwords 0) (> (* 4 dwords) (aref (drm-bytes d) bo)))
      (return-from i915-batch-check (i915-check-say 0 dwords "a length of 0, or past the buffer")))
    (loop while (and (< at dwords) (= ended 0))
          do (let* ((w (host-dev-map-read32 m (* 4 at))) (k (i915-check-classify w)))
               (declare (type u32 w) (type u8 k))
               (when (= k 0)
                 (return-from i915-batch-check (i915-check-say at w "a command not allowed")))
               (let ((len (i915-check-length k w)))
                 (declare (type u32 len))
                 (when (> (+ at len) dwords)
                   (return-from i915-batch-check (i915-check-say at w "the command goes past the batch's end")))
                 (when (= (i915-check-addresses k at) 0) (return-from i915-batch-check 0))
                 (when (= (i915-check-zeros k at) 0) (return-from i915-batch-check 0))
                 (cond ((= k (i915-check-number "MI_BATCH_BUFFER_END")) (setq ended 1))
                       ((= k (i915-check-number "MI_LOAD_REGISTER_IMM"))
                        ;; pairs of (register offset, value) after the header
                        (when (= (logand len 1) 0)
                          (return-from i915-batch-check (i915-check-say at w "MI_LOAD_REGISTER_IMM of an odd length")))
                        (dotimes (j (floor len 2))
                          (let ((r (logand (host-dev-map-read32 m (* 4 (+ at 1 (* 2 j)))) #x7FFFFC)))
                            (declare (type u32 r))
                            (when (= (i915-check-lri-reg-p r) 0)
                              (return-from i915-batch-check
                                (i915-check-say at w "MI_LOAD_REGISTER_IMM to a register not allowed"))))))
                       ((= k (i915-check-number "STATE_BASE_ADDRESS"))
                        (when (= (i915-check-sba at) 0) (return-from i915-batch-check 0)))
                       ((or (= k (i915-check-number "MEDIA_CURBE_LOAD"))
                            (= k (i915-check-number "MEDIA_INTERFACE_DESCRIPTOR_LOAD")))
                        (let ((n (if (= k (i915-check-number "MEDIA_CURBE_LOAD"))
                                     (i915-check-get "MEDIA_CURBE_LOAD" "CURBE Total Data Length" at)
                                     (i915-check-get "MEDIA_INTERFACE_DESCRIPTOR_LOAD" "Interface Descriptor Total Length" at)))
                              (off (if (= k (i915-check-number "MEDIA_CURBE_LOAD"))
                                       (i915-check-get "MEDIA_CURBE_LOAD" "CURBE Data Start Address" at)
                                       (i915-check-get "MEDIA_INTERFACE_DESCRIPTOR_LOAD" "Interface Descriptor Data Start Address" at))))
                          (declare (type u64 n off))
                          (when (or (= dyn-size 0) (> (+ off n) dyn-size))
                            (return-from i915-batch-check
                              (i915-check-say at w "the media data is not inside the dynamic state")))
                          ;; each interface descriptor's surfaces
                          (when (= k (i915-check-number "MEDIA_INTERFACE_DESCRIPTOR_LOAD"))
                            (dotimes (j (floor n 32))
                              (when (= (i915-check-surfaces d (+ dyn-base off (* 32 j)) ss-base) 0)
                                (return-from i915-batch-check 0))))))
                       ((= k (i915-check-number "PIPE_CONTROL"))
                        (when (= (i915-check-flushes at) 1) (setf (drm-unflushed d) 0)))
                       ((= k (i915-check-number "GPGPU_WALKER"))
                        (setf (drm-unflushed d) 1)
                        (let ((x (i915-check-get "GPGPU_WALKER" "Thread Group ID X Dimension" at))
                              (y (i915-check-get "GPGPU_WALKER" "Thread Group ID Y Dimension" at))
                              (z (i915-check-get "GPGPU_WALKER" "Thread Group ID Z Dimension" at)))
                          (declare (type u64 x y z))
                          (when (> (* x y z) +i915-walk-groups+)
                            (return-from i915-batch-check (i915-check-say at w "GPGPU_WALKER of too many thread groups"))))))
                 (setq at (+ at len)))))
    (when (= ended 0)
      (return-from i915-batch-check (i915-check-say at 0 "no MI_BATCH_BUFFER_END")))
    (loop while (< at dwords)
          do (let ((w (host-dev-map-read32 m (* 4 at))))
               (declare (type u32 w))
               (unless (= w (i915-cmd-header "MI_NOOP"))
                 (return-from i915-batch-check (i915-check-say at w "a command after MI_BATCH_BUFFER_END")))
               (setq at (+ at 1))))
    1))
