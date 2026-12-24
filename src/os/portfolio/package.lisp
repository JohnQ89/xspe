;;;; package.lisp - the OS.PORTFOLIO package: Portfolio, the 3DO's operating system, over no one ISA or board.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :os.portfolio
  (:use :cl :core :lib)
  (:export
    ;; the table of calls (svc.lisp)
    #:defsvc-decl #:*svc-decls* #:svc-decl #:svc-decl-by-name #:svc-arg #:pf-vector
    ;; what a board defines (hooks.lisp)
    #:portfolio-arg #:portfolio-set-result #:portfolio-sp #:portfolio-enter #:portfolio-write-trap
    #:portfolio-halt #:portfolio-disc-read
    ;; what a board calls (boot.lisp, dispatch.lisp)
    #:pf-boot #:pf-load-program #:pf-boot-disc #:pf-disc-open #:pf-folio-slots #:pf-call #:*pf-halted* #:*pf-status*
    #:+pf-halt-exit+ #:+pf-halt-refused+ #:+pf-trap-bytes+
    ;; for tests
    #:pf-item-node #:pf-folio-base #:pf-say-name #:pf-implemented-p))
