;;;; boot.lisp - the kit's boot (src/sys/dreamcast/main.lisp) with an IMAGE that is not there: a negative code.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Evaluated only: main.lisp has the kit's own entry. The lowered form of the same path is kit_options'.

(in-package :sys.dreamcast.main)

(setq *ref-host-args* '("no/such/image.elf") *opt-image* 0)
(format t "an IMAGE that is not there:~%")
(format t "  -> machine-boot ~D~%" (machine-boot))
