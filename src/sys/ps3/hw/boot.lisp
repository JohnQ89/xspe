;;;; boot.lisp - LV1 placed in XDR as LV0 leaves it: the boot-direct start of the PS3's lle.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; On the console, the boot chain before LV1 runs in isolated SPUs with
;;;; the console's own keys (the bootloader, then LV0 and its LV1 loader),
;;;; which no description can run. The run starts where that chain leaves
;;;; LV1 (docs/design.md, "boot-direct"): --lv1 names LV1 as an ELF (the
;;;; firmware's lv1.self decrypted by the user, kept on the user's machine),
;;;; each PT_LOAD segment is placed at its physical address (p_paddr) in
;;;; XDR, and the threads start at the system reset vector, real address
;;;; 0x100 ([PPCISA] Book III 5.5.1: the system reset interrupt, in
;;;; hypervisor real mode with HRMOR 0). The ELF's entry is a function
;;;; descriptor whose code address is that vector *(our reading of the
;;;; 4.84 image: e_entry 0x3B1390 holds 0x100 and a TOC of 0)*; it is
;;;; checked, so an image that starts elsewhere is refused, not guessed.

(in-package :sys.ps3.hw)

(declaim (type u32 *opt-lv1* *lv1-at*))
(defparameter *lv1-at* 0)                  ; the ELF's bytes in the staging area

(defconstant +lv1-max+ #x1000000)          ; 16 MiB: the largest LV1 image taken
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
          (say 0 "ps3: LV1's segment " (udec i) " does not fit: offset " (hex off 8) " paddr " (hex pa 11)
               " size " (hex memsz 8))
          (return fmt-e-format))
        (dotimes (k filesz) (phys-write (+ pa k) 1 (mem-read 8 (+ elf off k))))
        (loop for k from filesz below memsz do (phys-write (+ pa k) 1 0))
        (say 1 "ps3: LV1 segment " (udec i) " at " (hex pa 8) ", " (hex memsz 8) " bytes")))))

(defun load-lv1 ()
  "--lv1's ELF placed in XDR, its entry checked -> 0, or an error (said)"
  (arg-file-load (size *opt-lv1* (setq *lv1-at* (stage-alloc (wrap 32 size))) 64 +lv1-max+ :name name :len len)
      "ps3" "LV1's ELF"
    (let ((elf *lv1-at*))
      (declare (type u32 elf))
      (unless (= (elf-check elf (wrap 32 size) em-ppc64) fmt-ok)
        (say 0 "ps3: " (text name len) " is not a 64-bit big-endian PowerPC ELF (LV1 decrypted)")
        (return-from load-lv1 fmt-e-format))
      (let ((r (place-segments elf (wrap 32 size))))
        (declare (type s32 r))
        (unless (= r fmt-ok) (return-from load-lv1 r)))
      (let* ((entry (guest-ref elf64-ehdr entry elf)) (code (phys-read entry 8)))
        (declare (type u64 entry code))
        (unless (= code +reset-vector+)
          (say 0 "ps3: LV1's entry descriptor at " (hex entry 8) " names " (hex code 8)
               ", not the reset vector 0x100: this image is not one the boot describes")
          (return-from load-lv1 fmt-e-unsupported)))
      0)))
