;;;; hooks.lisp - what a board gives Portfolio: the caller's registers, traps, the machine's halt and the disc.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A board (src/sys/<machine>/) defines these again. Guest memory needs none:
;;;; Portfolio reads and writes it big-endian, at guest addresses that are core's
;;;; flat addresses.
;;;;
;;;; The defaults stop with an error, so a board that forgets one does not run on.

(in-package :os.portfolio)

(declaim (notinline portfolio-arg portfolio-set-result portfolio-sp portfolio-enter portfolio-write-trap
                    portfolio-halt portfolio-disc-read))

(defun portfolio-arg (i)
  "argument word I of the call: the ARM procedure call standard's r0-r3, then the stack"
  (declare (type u32 i))
  (error "PORTFOLIO-ARG ~D: the board defines no registers" i))

(defun portfolio-set-result (v)
  "the call's result, r0"
  (declare (type u32 v))
  (error "PORTFOLIO-SET-RESULT ~D: the board defines no registers" v))

(defun portfolio-sp ()
  "the caller's stack pointer"
  (error "PORTFOLIO-SP: the board defines no registers"))

(defun portfolio-enter (pc argc argv kernelbase sp sl lr)
  "start the program at PC: argc in r5, argv in r6, KernelBase in r7, the stack SP, its limit SL, LR for a return"
  (declare (type u32 pc argc argv kernelbase sp sl lr))
  (error "PORTFOLIO-ENTER ~D ~D ~D ~D ~D ~D ~D: the board defines no processor" pc argc argv kernelbase sp sl lr))

(defun portfolio-write-trap (addr number)
  "write +PF-TRAP-BYTES+ of code at ADDR that makes software interrupt NUMBER, then returns to the caller"
  (declare (type u32 addr number))
  (error "PORTFOLIO-WRITE-TRAP ~D ~D: the board defines no instructions" addr number))

(defun portfolio-halt (reason status)
  "the program is over: REASON is +PF-HALT-EXIT+ (STATUS its exit status) or +PF-HALT-REFUSED+"
  (declare (type u32 reason status))
  (error "PORTFOLIO-HALT ~D ~D: the board defines no halt" reason status))

(defun portfolio-disc-read (offset ea n)
  "N bytes at byte OFFSET of the disc's image file into guest memory at EA -> the bytes read, negative on a failure"
  (declare (type u64 offset) (type u32 ea n))
  (error "PORTFOLIO-DISC-READ ~D ~D ~D: the board defines no disc" offset ea n))
