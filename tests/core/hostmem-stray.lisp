;; hostmem-stray.lisp - accesses in none of the lines that the PS3 declares (src/sys/ps3/space.lisp): its page at 0, as a
;; program reads through a null pointer, and 90000000h. On a 32-bit host nothing is mapped there at the start; the program
;; sees what a 64-bit host's window gives, zeros that keep what is written, and the kit says each page once.
(in-package :core)

(defun show (what v)
  (declare (type (unsigned-byte 64) v))
  (host-write-string what)
  (host-write-string " ")
  (host-write-hex v 16)
  (host-newline))

(define-entry main "main" ()
  (show "null" (mem-read 64 #x20 :be))
  (show "null, again" (mem-read 32 #x40 :be))
  (mem-write 32 #x90000010 #x89ABCDEF :be)
  (show "kept" (mem-read 64 #x9000000C :be)))
