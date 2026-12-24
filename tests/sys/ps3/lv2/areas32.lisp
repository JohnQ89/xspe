;; areas32.lisp - LV2's address areas in the build for 32-bit Linux (tests/core/hostmap-build.lisp), whose host has
;; addresses for two: the third is refused as LV2 refuses it, and the build says why.

(in-package :sys.ps3.lv2)

(hle-reset)
(let ((cpu (make-cpu)) (out #x00200010))
  (check "the plan's areas" (list (hexs mm-areas-base) (hexs mm-areas-end)) (list "50000000" "70000000"))
  (sc cpu 330 #x40000000 #x400 #x10000000 out)
  (check "an area of 1 GiB" (r3 cpu) cell_enomem)
  (sc cpu 330 #x10000000 #x400 #x10000000 out)
  (check "area" (list (r3 cpu) (hexs (mem-read 32 out))) (list cell_ok "50000000"))
  (sc cpu 330 #x10000000 #x400 #x10000000 out)
  (check "area 2" (list (r3 cpu) (hexs (mem-read 32 out))) (list cell_ok "60000000"))
  (sc cpu 330 #x10000000 #x400 #x10000000 out)
  (check "area 3" (r3 cpu) cell_enomem))
