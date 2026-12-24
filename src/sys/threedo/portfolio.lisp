;;;; portfolio.lisp - the 3DO's side of Portfolio (src/os/portfolio): its hooks on this ARM60, and the boot of a program.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; With --portfolio the machine answers a program's software interrupts from
;;;; Portfolio's description instead of the guest's vector. Calls take no guest
;;;; time. Portfolio's own structures are at $1000-$FFFF, above the exception
;;;; vectors and below the load address.

(in-package :sys.threedo)

(defconstant +pf-os+      #x00001000)
(defconstant +pf-os-size+ #x0000F000)

(declaim (type u8 *td-portfolio*)
         (type s32 *td-disc*))
(defparameter *td-portfolio* 0)        ; 1: Portfolio answers this program
(defparameter *td-disc* -1)            ; the disc image's host file
(define-run-variables *td-disc*)       ; a file this run opened: a loaded state leaves it

(defun portfolio-arg (i)
  (declare (type u32 i))
  (if (< i 4)
      (aref (arm-r *cpu*) i)
      (td-peek32 (wrap 32 (+ (aref (arm-r *cpu*) 13) (* 4 (- i 4)))))))

(defun portfolio-set-result (v)
  (declare (type u32 v))
  (setf (aref (arm-r *cpu*) 0) v)
  nil)

(defun portfolio-sp () (aref (arm-r *cpu*) 13))

(defun portfolio-write-trap (addr number)
  (declare (type u32 addr number))
  (mem-write 32 addr (logior #xEF000000 (logand number #x00FFFFFF)) :be)     ; SWI number
  (mem-write 32 (+ addr 4) #xE1A0F00E :be)                                   ; MOV pc, lr
  nil)

(defun portfolio-enter (pc argc argv kernelbase sp sl lr)
  (declare (type u32 pc argc argv kernelbase sp sl lr))
  (let ((cpu *cpu*))
    (declare (type arm cpu))
    (arm-write-cpsr cpu +mode-usr+)
    (dotimes (i 15) (setf (aref (arm-r cpu) i) 0))
    (setf (aref (arm-r cpu) 5) argc
          (aref (arm-r cpu) 6) argv
          (aref (arm-r cpu) 7) kernelbase
          (aref (arm-r cpu) 10) sl
          (aref (arm-r cpu) 13) sp
          (aref (arm-r cpu) 14) lr
          (arm-pc cpu) pc
          (arm-npc cpu) pc))
  nil)

(defun portfolio-halt (reason status)
  (declare (type u32 reason status))
  (if (= reason +pf-halt-exit+)
      (progn (say 0 "portfolio: exit, status " (udec status))
             (setq *td-stop* 2))
      (setq *td-stop* 3))
  nil)

(defun portfolio-disc-read (offset ea n)
  (declare (type u64 offset) (type u32 ea n))
  (if (< *td-disc* 0)
      -1
      (wrap 32 (host-file-read *td-disc* offset ea n))))

(defun td-portfolio-swi (cpu imm)
  (declare (type arm cpu) (type u32 imm) (ignore cpu))
  (pf-call imm))

(defun td-portfolio-boot ()
  "Portfolio over this machine's DRAM and VRAM, after TD-POWER-ON -> 0, or 1 (said)"
  (setq *td-portfolio* 1)
  (pf-boot +pf-os+ +pf-os-size+ +dram+ +dram-size+ #x00200000 +vram-size+))

(defun td-portfolio-run-program (buf size)
  "load the AIF program of SIZE bytes staged at BUF under Portfolio -> 0, or 1"
  (declare (type u32 buf size))
  (if (/= (td-portfolio-boot) 0)
      1
      (pf-load-program buf size +load-base+)))

(defun td-portfolio-run-disc ()
  "boot the disc image open in *TD-DISC* under Portfolio -> 0, or 1"
  (if (or (/= (td-portfolio-boot) 0) (/= (pf-disc-open) 0))
      1
      (pf-boot-disc +load-base+)))

(defun td-portfolio-load (path-arg)
  "the program or disc image named by argument PATH-ARG, run under Portfolio -> 0, or an FMT-E status"
  (declare (type u32 path-arg))
  (let* ((name (stage-alloc 4096))
         (len (host-arg path-arg name 4000))
         (h (if (< len 0) -1 (host-file-open name len))))
    (declare (type u32 name) (type s32 len h))
    (if (< h 0)
        (progn (say 0 "threedo: cannot open the image") fmt-e-io)
        (let ((size (host-file-size h))
              (head (stage-alloc 16)))
          (declare (type s64 size) (type u32 head))
          (cond
            ((< size 128)
             (host-file-close h)
             (say 0 "threedo: the image is too small for Portfolio")
             fmt-e-format)
            (t
             (host-file-read h 0 head 12)
             ;; an Opera volume header, or a raw sector's sync before one
             (if (or (and (= (mem-read 8 head) 1) (= (mem-read 8 (+ head 1)) #x5A))
                     (and (= (mem-read 8 head) 0) (= (mem-read 8 (+ head 1)) #xFF)))
                 (progn
                   (setq *td-disc* h)
                   (if (= (td-portfolio-run-disc) 0) 0 fmt-e-format))
                 (if (> size +dram-size+)
                     (progn (host-file-close h)
                            (say 0 "threedo: the program is larger than DRAM")
                            fmt-e-format)
                     (let ((buf (stage-alloc (wrap 32 size))))
                       (declare (type u32 buf))
                       (let ((got (host-file-read h 0 buf (wrap 32 size))))
                         (declare (type s64 got))
                         (host-file-close h)
                         (cond ((/= got size) (say 0 "threedo: cannot read the program") fmt-e-io)
                               ((= (td-portfolio-run-program buf (wrap 32 size)) 0) 0)
                               (t fmt-e-format))))))))))))
