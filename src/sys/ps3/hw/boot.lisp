;;;; boot.lisp - LV0 placed in XDR as lv0ldr leaves it: the boot-direct start of the PS3's lle.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; On the console, the first loader (lv0ldr) runs in an isolated SPU with
;;;; the console's own root key: it decrypts LV0 into XDR and starts the PPU
;;;; at 0x100 in it ([CELLBOOT]: "Lv0 is decrypted to the PPU RAM by lv0ldr.
;;;; Lv0ldr then starts the PPU executing Lv0 from RAM at address 0x100").
;;;; No description runs lv0ldr, so the run starts where it leaves LV0
;;;; (docs/design.md, "boot-direct"; the user's choice (a) of 2026-12-19):
;;;; --lv0 names LV0 as an ELF (the firmware's lv0 decrypted by the user, kept
;;;; on the user's machine), each PT_LOAD segment is placed at its physical
;;;; address (p_paddr) in XDR, and thread 0 starts at the system reset
;;;; vector, real address 0x100 ([PPCISA] Book III 5.5.1: hypervisor real
;;;; mode, HRMOR 0). The ELF's entry is a function descriptor whose code
;;;; address is that vector *(our reading of the 4.84 images: LV0's e_entry
;;;; 0xC60 and LV1's 0x3B1390 each hold 0x100)*; it is checked, so an image
;;;; that starts elsewhere is refused, not guessed.
;;;;
;;;; LV0 starts LV1 through lv1ldr, another isolated SPU loader: --lv1 names
;;;; LV1's ELF for that boundary (placed the same way when LV0 asks for it).

(in-package :sys.ps3.hw)

(declaim (type u32 *opt-lv0* *opt-lv1* *opt-flash* *opt-ros* *opt-otheros* *elf-at*))
(defparameter *opt-otheros* +patac-no-arg+)
(defparameter *elf-at* 0)                  ; the ELF's bytes in the staging area

(defconstant +elf-max+ #x1000000)          ; 16 MiB: the largest image taken
(defconstant +reset-vector+ #x100)

(defun place-segments (elf size)
  "every PT_LOAD segment of the ELF at ELF (SIZE bytes) at its p_paddr in XDR -> FMT-OK, or FMT-E-FORMAT"
  (declare (type u32 elf size))
  (dotimes (i (guest-ref elf64-ehdr phnum elf) fmt-ok)
    (let* ((ph (elf-phdr elf i))
           (off (guest-ref elf64-phdr offset ph))
           (pa (guest-ref elf64-phdr paddr ph))
           (filesz (guest-ref elf64-phdr filesz ph))
           (memsz (guest-ref elf64-phdr memsz ph)))
      (declare (type u64 off pa filesz memsz))
      (when (and (= (guest-ref elf64-phdr type ph) pt-load) (/= memsz 0))
        (when (or (> (+ off filesz) size) (> filesz memsz) (> (+ pa memsz) +xdr-size+))
          (say 0 "ps3: segment " (udec i) " does not fit: offset " (hex off 8) " paddr " (hex pa 11)
               " size " (hex memsz 8))
          (return fmt-e-format))
        (dotimes (k filesz) (phys-write (+ pa k) 1 (mem-read 8 (+ elf off k))))
        (loop for k from filesz below memsz do (phys-write (+ pa k) 1 0))
        (say 1 "ps3: segment " (udec i) " at " (hex pa 8) ", " (hex memsz 8) " bytes")))))

(defmacro def-image-loader (name option what)
  "(NAME) places OPTION's ELF in XDR and checks its entry -> 0, or an error (said); WHAT names it"
  `(defun ,name ()
     (arg-file-load (size ,option (setq *elf-at* (stage-alloc (wrap 32 size))) 64 +elf-max+ :name name :len len)
         "ps3" ,what
       (let ((elf *elf-at*))
         (declare (type u32 elf))
         (unless (= (elf-check elf (wrap 32 size) em-ppc64) fmt-ok)
           (say 0 "ps3: " (text name len) " is not a 64-bit big-endian PowerPC ELF (" ,what ", decrypted)")
           (return-from ,name fmt-e-format))
         (let ((r (place-segments elf (wrap 32 size))))
           (declare (type s32 r))
           (unless (= r fmt-ok) (return-from ,name r)))
         (let* ((entry (guest-ref elf64-ehdr entry elf)) (code (phys-read entry 8)))
           (declare (type u64 entry code))
           (unless (= code +reset-vector+)
             (say 0 "ps3: " ,what "'s entry descriptor at " (hex entry 8) " names " (hex code 8)
                  ", not the reset vector 0x100: this image is not one the boot describes")
             (return-from ,name fmt-e-unsupported)))
         0))))

(def-image-loader load-lv0 *opt-lv0* "LV0's ELF")

;; what lv0ldr leaves below LV0's code, at real address 0. LV0's boot path (0x0800A6B8) reads the word at 0
;; and, when it is above 0x4FF, takes byte 4 as the syscon protocol: 1 is the only one its send path
;; takes (0x0800BC6C returns -8 for any other, and LV0 then stops at "write_init_msg fail -8"). LV0's own
;; segment holds zeros there, and nothing in LV0 writes it, so the loader before it does. The values are
;; the smallest that LV0 accepts *(our reading of Rebug 4.84.2's LV0; what the word means, and what the
;; console's loader puts there, is not known: unverified)*.
(defconstant +lv0ldr-word+ #x500)
(defconstant +syscon-protocol+ 1)

(defun lv0ldr-handoff ()
  (phys-write 0 4 +lv0ldr-word+)
  (phys-write 4 1 +syscon-protocol+)
  nil)
(def-image-loader load-lv1 *opt-lv1* "LV1's ELF")

(defun load-otheros ()
  "place the raw OtherOS image (--otheros FILE, e.g. petitboot dtbImage.ps3.bin) at real address 0 -> 0 or error"
  (let ((top *stage-top*))
    (declare (type u32 top))
    (arg-file-load (size *opt-otheros* (setq *elf-at* (stage-alloc (wrap 32 size))) 256 +elf-max+ :name name :len len)
        "ps3" "the OtherOS image (--otheros)"
      (dotimes (i size)
        (phys-write i 1 (mem-read 8 (+ *elf-at* i))))
      (setq *stage-top* top)
      (say 1 "ps3: otheros: " (text name len) " placed at 0 (" (udec size) " bytes)")
      0)))

;; the flash's image (flash.lisp): --flash FILE, a 16 MiB dump of the user's own console, or else
;; --ros FILE, the CORE_OS package's decrypted payload (+ROS-BODY+ bytes), from which the generic image is
;; built. One of the two is needed: LV0 reads the flash's format before anything else it loads.
(defun load-flash (given)
  "GIVEN: 1 when --flash names a file, 2 when only --ros does, 0 when neither (main.lisp tells)"
  (declare (type u32 given))
  (setq *flash* (stage-alloc +flash-size+))
  (cond ((= given 1)
         (arg-file-load (size *opt-flash* *flash* +flash-size+ +flash-size+) "ps3" "the flash image (--flash)"
           (say 1 "ps3: flash: the image of --flash, 16 MiB")
           0))
        ((= given 2)
         (let ((ros (stage-alloc +ros-body+)))
           (declare (type u32 ros))
           (arg-file-load (size *opt-ros* ros +ros-body+ +ros-body+) "ps3" "the CoreOS payload (--ros)"
             (flash-build ros)
             (say 1 "ps3: flash: built from the CoreOS payload of --ros; each console's own regions erased")
             0)))
        (t (say 0 "ps3: the lle needs the flash's image: --flash FILE (a 16 MiB dump of the console) or"
                " --ros FILE (the CORE_OS package's decrypted payload)")
           fmt-e-io)))
