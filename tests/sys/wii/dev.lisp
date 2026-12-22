;;;; dev.lisp - the Wii's Hollywood additions on hand-made cases: MEM2, Broadway high BATs, Hollywood MMIO and IOS IPC.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.gc)

(defun w32 (pa v) (gc-write32 pa v))
(defun r32 (pa) (gc-read32 pa))
(defun w16 (pa v) (gc-write16 pa v))
(defun r16 (pa) (gc-read16 pa))
(defun w8 (pa v) (gc-write8 pa v))
(defun r8 (pa) (gc-read8 pa))

(defun write-cstr (pa s)
  (dotimes (i (length s))
    (w8 (+ pa i) (char-code (char s i))))
  (w8 (+ pa (length s)) 0))

(gc-reset)
(dol-boot)

;; 1. Broadway clocks & VI scaling (729 MHz -> 27 cycles/sample at 54 MHz, 54 at 27 MHz)
(format t "clock: cpu ~D, vi54 ~D" +cpu-hz+ (vi-ticks-per-half-line))
(w16 #x0C00206C 0)
(format t ", vi27 ~D~%" (vi-ticks-per-half-line))

;; 2. MEM2 reads/writes and Broadway high-BAT translation (90000000h cached, D0000000h uncached -> 10000000h)
(w32 #x10001000 #xCAFEBABE)
(w16 #x10001004 #x1234)
(w8 #x10001006 #x56)
(w8 #x10001007 #x78)
(format t "mem2: phys ~8,'0X ~8,'0X, bat4 ~8,'0X, bat5 ~8,'0X, ibat4 ~8,'0X~%"
        (r32 #x10001000) (r32 #x10001004)
        (ppc-translate *cpu* #x90001000 0)
        (ppc-translate *cpu* #xD0001000 0)
        (ppc-translate *cpu* #x90001000 1))
(format t "mem2-via-bus: cached ~8,'0X, uncached ~8,'0X~%"
        (ppc-bus-read32 #x90001000) (ppc-bus-read32 #xD0001004))

;; 3. Hollywood registers: HW_VERSION (0D800214h & 0D000214h), HW_AHBPROT, HW_TIMER
(setq *now* (* 384 42))
(format t "hw: ver ~8,'0X mirror ~8,'0X ahbprot ~8,'0X timer ~D~%"
        (r32 #x0D800214) (r32 #x0D000214) (r32 #x0D800060) (r32 #x0D800010))

;; 4. Hollywood mirror of AI at 0D006C00h matches 0C006C00h
(w32 #x0D006C04 #x00005A5A)
(format t "mirror-ai: 0C ~8,'0X 0D ~8,'0X~%" (r32 #x0C006C04) (r32 #x0D006C04))

;; 5. IOS IPC over Hollywood: open /dev/es, ES_GETDEVICEID ioctlv, close, and IRQ routing to PI +INT-ACR+
(w32 #x0C003000 #xFFFFFFFF)             ; clear PI causes
(w32 #x0D000034 +hw-irq-ipc+)           ; unmask IPC IRQ in HW_PPCIRQMASK
(w32 #x0D000004 #x10)                    ; enable IY1 in HW_IPC_PPCCTRL

;; IOS_OPEN "/dev/es"
(write-cstr #x10002000 "/dev/es")
(w32 #x10002100 1)                       ; cmd = IOS_OPEN
(w32 #x10002104 #xFFFFFFFF)              ; result sentinel
(w32 #x10002108 0)                       ; fd
(w32 #x1000210C #x10002000)             ; arg0 = path phys
(w32 #x10002110 0)                       ; arg1 = mode
(w32 #x0D000000 #x10002100)             ; HW_IPC_PPCMSG
(w32 #x0D000004 #x11)                    ; X1 | IY1
(let ((fd (r32 #x10002104)))
  (format t "ipc-open: fd ~D armmsg ~8,'0X ctrl ~2,'0X irqflag ~8,'0X pi ~8,'0X~%"
          fd (r32 #x0D000008) (r32 #x0D000004) (r32 #x0D000030) (r32 #x0C003000))
  ;; acknowledge reply + clear IPC IRQ
  (w32 #x0D000004 #x16)                  ; clear Y1/Y2, keep IY1
  (w32 #x0D000030 +hw-irq-ipc+)          ; W1C HW_PPCIRQFLAG
  (format t "ipc-ack: ctrl ~2,'0X irqflag ~8,'0X pi ~8,'0X~%"
          (r32 #x0D000004) (r32 #x0D000030) (r32 #x0C003000))
  ;; IOS_IOCTLV ES_GETDEVICEID (#x07): 0 in, 1 out vector -> #x10002200 (4 bytes)
  (w32 #x10002180 #x10002200)           ; vec[0].ptr
  (w32 #x10002184 4)                     ; vec[0].len
  (w32 #x10002100 7)                     ; cmd = IOS_IOCTLV
  (w32 #x10002104 #xFFFFFFFF)
  (w32 #x10002108 fd)
  (w32 #x1000210C #x07)                  ; ES_GETDEVICEID
  (w32 #x10002110 0)                     ; in_cnt
  (w32 #x10002114 1)                     ; out_cnt
  (w32 #x10002118 #x10002180)           ; vec phys
  (w32 #x0D000000 #x10002100)
  (w32 #x0D000004 #x11)
  (format t "ipc-es-devid: res ~D devid ~8,'0X~%" (r32 #x10002104) (r32 #x10002200))
  ;; IOS holds the next reply while Y1 is set: each one is acknowledged
  (w32 #x0D000004 #x16)
  ;; IOS_CLOSE
  (w32 #x10002100 2)
  (w32 #x10002104 #xFFFFFFFF)
  (w32 #x10002108 fd)
  (w32 #x0D000000 #x10002100)
  (w32 #x0D000004 #x11)
  (format t "ipc-close: res ~D~%" (r32 #x10002104))
  (w32 #x0D000004 #x16))

;; Unknown device returns IPC_ENOENT (-6 = FFFFFFFAh)
(write-cstr #x10002000 "/dev/missing")
(w32 #x10002100 1)
(w32 #x10002104 0)
(w32 #x1000210C #x10002000)
(w32 #x0D000000 #x10002100)
(w32 #x0D000004 #x11)
(format t "ipc-missing: res ~8,'0X requests ~D unknown ~D unmapped ~D~%"
        (r32 #x10002104) *ipc-requests* *io-unknown-count* *gc-unmapped*)
