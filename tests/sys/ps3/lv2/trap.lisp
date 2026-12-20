;; the PPU runs an HLE thunk: opcode 1 traps into the HLE function it names
(in-package :sys.ps3.lv2)

(let ((cpu (make-ppu)))
  (loop for c across "hello" for i from 0 do (mem-write 8 (+ #x30000 i) (char-code c)))
  (mem-write 8 #x30005 0)
  (mem-write 32 #x10000 (hle-trap-word (hle-index "sysPrxForUser" "_sys_strlen")))
  (setf (aref (ppu-gpr cpu) 3) #x30000
        (ppu-lr cpu) #x20000
        (ppu-pc cpu) #x10000)
  (ppu-step cpu)
  (format t "strlen ~D pc ~X~%" (aref (ppu-gpr cpu) 3) (ppu-pc cpu)))

;; A VMX exponential estimate must advance the PPU without an illegal instruction trap.
;; llvm-mc -triple=powerpc64 encodes vexptefp 7,5 as 10 E0 29 8A. [AVPEM] Table 6-5.
(let ((cpu (make-ppu)))
  (mem-write 32 #x10000 #x10E0298A)
  (flet ((estimate (input vscr expected)
           (setf (ppu-pc cpu) #x10000 (ppu-vscr cpu) vscr (aref (ppu-vr cpu) 5) input)
           (ppu-step cpu)
           (unless (and (= (ppu-exc cpu) 0) (= (ppu-pc cpu) #x10004)
                        (= (aref (ppu-vr cpu) 7) expected) (= (ppu-vscr cpu) vscr))
             (error "wrong VMX exponential estimate or trap"))))
    ;; -1, 0, 1, 3. Then the infinities, a signalling NaN and -127 with NJ clear and set.
    (estimate #xBF800000000000003F80000040400000 1 #x3F0000003F8000004000000041000000)
    (estimate #xFF8000007F8000007F800001C2FE0000 0 #x000000007F8000007FC0000100400000)
    (estimate #xFF8000007F8000007F800001C2FE0000 #x10000 #x000000007F8000007FC0000100000000)))

;; A VMX log2 estimate must advance the PPU without an illegal instruction trap.
;; llvm-mc -triple=powerpc64 encodes vlogefp 7,5 as 10 E0 29 CA. [AVPEM] Table 6-6.
(let ((cpu (make-ppu)))
  (mem-write 32 #x10000 #x10E029CA)
  (flet ((estimate (input vscr expected)
           (setf (ppu-pc cpu) #x10000 (ppu-vscr cpu) vscr (aref (ppu-vr cpu) 5) input)
           (ppu-step cpu)
           (unless (and (= (ppu-exc cpu) 0) (= (ppu-pc cpu) #x10004)
                        (= (aref (ppu-vr cpu) 7) expected) (= (ppu-vscr cpu) vscr))
             (error "wrong VMX log2 estimate or trap"))))
    ;; 0.5, 1, 2, 8; then +0, -0, +inf, -1; then sNaN, -inf, +2^-127, -2^-127 with NJ clear and set.
    (estimate #x3F0000003F8000004000000041000000 1 #xBF800000000000003F80000040400000)
    (estimate #x00000000800000007F800000BF800000 0 #xFF800000FF8000007F8000007FC00000)
    (estimate #x7F800001FF8000000040000080400000 0 #x7FC000017FC00000C2FE00007FC00000)
    (estimate #x7F800001FF8000000040000080400000 #x10000 #x7FC000017FC00000FF800000FF800000)))
