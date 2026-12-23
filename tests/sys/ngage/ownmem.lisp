;;;; ownmem.lisp - N-Gage loader staging fits below 20000000h in a 1 GiB window.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.ngage)

(ngage-reset)
(format t "window: stage=~8,'0X size=~8,'0X ng-stage=~8,'0X ng-size=~8,'0X~%"
        stage-base stage-size +stage-base+ +stage-size+)

;; Sentinel at lib staging's start (20000000h in a 1 GiB window) stays untouched across load
(mem-write 32 stage-base #xCAFEBABE)
(mem-write 32 +stage-base+ #xE3A0002A :le)       ; mov r0, #42
(mem-write 32 (+ +stage-base+ 4) #xEF000000 :le) ; swi #0
(let ((rc (ngage-load-bytes +stage-base+ 8)))
  (format t "load: rc=~D entry=~8,'0X w0=~8,'0X w1=~8,'0X stage=~8,'0X~%"
          rc *ng-entry* (ng-read32 +code-base+) (ng-read32 (+ +code-base+ 4))
          (mem-read 32 stage-base)))
