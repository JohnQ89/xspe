;;;; cbcidfold.lisp - declarative DEFINSN JIT loop-idiom registration for CBC.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded after src/rec/idiom.lisp and before cbcx86.lisp (auto-generated DEFINE-REC-GUEST).
;;;; Zero hardcoded guest opcodes: DEFINE-REC-IDIOM inspects ISEL:GUEST-WRITES on (ISA-INSN-LIST cbc).

(in-package :rec)

(define-rec-idiom cbcid :isa isa.cbc::cbc :decode isa.cbc::cbc-decode)
(define-rec-guest-idiom :cbc cbcid)
