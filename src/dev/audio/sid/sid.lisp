;;;; sid.lisp - MOS 6581 / 8580 Sound Interface Device (SID) 3-voice synthesizer.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Shared 3-voice analog/digital hybrid synth (C64, C128, CBM-II, MAX):
;;;;   - 3 voices (regs 00h..14h, 7 bytes each):
;;;;       +0/+1  16-bit frequency added to 24-bit phase accumulator each cycle
;;;;       +2/+3  12-bit pulse width
;;;;       +4     control: bit 0=Gate, 1=Sync, 2=RingMod, 3=Test,
;;;;                       4=Triangle, 5=Sawtooth, 6=Pulse, 7=Noise
;;;;       +5     Attack (7..4) / Decay (3..0)
;;;;       +6     Sustain (7..4) / Release (3..0)
;;;;   - 15h/16h  11-bit resonant filter cutoff (15h bits 2..0, 16h bits 7..0)
;;;;   - 17h      Filter resonance (7..4) + voice routing (0=V1, 1=V2, 2=V3, 3=Ext)
;;;;   - 18h      Master volume (3..0) + LP(4)/BP(5)/HP(6) + Voice 3 off (7)
;;;;   - 19h/1Ah  POTX / POTY paddle inputs (read-only)
;;;;   - 1Bh/1Ch  OSC3 (Voice 3 upper 8-bit wave) / ENV3 (Voice 3 8-bit ADSR)

(in-package :dev.audio.sid)

(declaim (type (simple-array u8 (32)) *sid-regs*)
         (type (simple-array u32 (3)) *sid-acc* *sid-lfsr*)
         (type (simple-array u16 (3)) *sid-wave* *sid-env-cnt* *sid-env-exp*)
         (type (simple-array u8 (3)) *sid-env* *sid-env-state* *sid-prev-bit19* *sid-msb-rise*)
         (type (simple-array u16 (16)) *sid-rate-period*)
         (type u8 *sid-potx* *sid-poty* *sid-osc3* *sid-env3*)
         (type s32 *sid-vlp* *sid-vbp* *sid-vhp* *sid-out*)
         (type u64 *sid-writes*))

;; Authentic MOS 6581/8580 ADSR LFSR rate periods (in ~1 MHz clock cycles)
(defparameter *sid-rate-period*
  (make-array 16 :element-type 'u16
              :initial-contents '(    9    32    63    95   149   220   267   313
                                    392   977  1954  3126  3907 11720 19532 31251)))

(defparameter *sid-regs* (make-array 32 :element-type 'u8 :initial-element 0))
(defparameter *sid-acc* (make-array 3 :element-type 'u32 :initial-element 0))
(defparameter *sid-lfsr* (make-array 3 :element-type 'u32 :initial-element #x7FFFF8))
(defparameter *sid-wave* (make-array 3 :element-type 'u16 :initial-element 0))
(defparameter *sid-env* (make-array 3 :element-type 'u8 :initial-element 0))
;; ADSR state: 0=Release/Idle, 1=Attack, 2=Decay/Sustain
(defparameter *sid-env-state* (make-array 3 :element-type 'u8 :initial-element 0))
(defparameter *sid-env-cnt* (make-array 3 :element-type 'u16 :initial-element 0))
(defparameter *sid-env-exp* (make-array 3 :element-type 'u16 :initial-element 0))
(defparameter *sid-prev-bit19* (make-array 3 :element-type 'u8 :initial-element 0))
(defparameter *sid-msb-rise* (make-array 3 :element-type 'u8 :initial-element 0))
(defparameter *sid-potx* #xFF)
(defparameter *sid-poty* #xFF)
(defparameter *sid-osc3* 0)
(defparameter *sid-env3* 0)
(defparameter *sid-vlp* 0)
(defparameter *sid-vbp* 0)
(defparameter *sid-vhp* 0)
(defparameter *sid-out* 0)
(defparameter *sid-writes* 0)

(defun sid-reset ()
  "reset all 3 SID voices, ADSR envelopes, noise LFSRs and state-variable filter"
  (dotimes (i 32) (setf (aref *sid-regs* i) 0))
  (dotimes (v 3)
    (setf (aref *sid-acc* v) 0
          (aref *sid-lfsr* v) #x7FFFF8
          (aref *sid-wave* v) 0
          (aref *sid-env* v) 0
          (aref *sid-env-state* v) 0
          (aref *sid-env-cnt* v) 0
          (aref *sid-env-exp* v) 0
          (aref *sid-prev-bit19* v) 0
          (aref *sid-msb-rise* v) 0))
  (setq *sid-potx* #xFF *sid-poty* #xFF *sid-osc3* 0 *sid-env3* 0
        *sid-vlp* 0 *sid-vbp* 0 *sid-vhp* 0 *sid-out* 0 *sid-writes* 0)
  nil)

(defun sid-set-pots (px py)
  (declare (type u8 px py))
  (setq *sid-potx* px *sid-poty* py)
  nil)

(defun sid-write (reg v)
  "write byte V to SID register REG (00h..1Fh)"
  (declare (type u8 reg v))
  (let ((r (logand reg #x1F)))
    (declare (type u8 r))
    (setq *sid-writes* (+ *sid-writes* 1))
    (when (<= r #x18)
      (let ((prev (aref *sid-regs* r)))
        (declare (type u8 prev))
        (setf (aref *sid-regs* r) v)
        ;; Check voice control register writes (04h, 0Bh, 12h) for Gate & Test
        (when (or (= r #x04) (= r #x0B) (= r #x12))
          (let ((vc (cond ((= r #x04) 0) ((= r #x0B) 1) (t 2))))
            (declare (type u8 vc))
            (when (logbitp 3 v)
              (setf (aref *sid-acc* vc) 0))
            (cond
              ((and (logbitp 0 v) (not (logbitp 0 prev)))
               (setf (aref *sid-env-state* vc) 1))
              ((and (not (logbitp 0 v)) (logbitp 0 prev))
               (setf (aref *sid-env-state* vc) 0))))))))
  nil)

(defun sid-read (reg)
  "read SID register REG (19h=POTX, 1Ah=POTY, 1Bh=OSC3, 1Ch=ENV3)"
  (declare (type u8 reg))
  (case (logand reg #x1F)
    (#x19 *sid-potx*)
    (#x1A *sid-poty*)
    (#x1B *sid-osc3*)
    (#x1C *sid-env3*)
    (t 0)))

(defun sid-exp-div (env)
  "SID exponential decay/release counter threshold for envelope level ENV"
  (declare (type u8 env))
  (cond
    ((<= env #x06) 30)
    ((<= env #x0E) 16)
    ((<= env #x1A)  8)
    ((<= env #x36)  4)
    ((<= env #x5D)  2)
    (t 1)))

;;; ---- the voices' oscillators and envelopes ----------------------------------------------------------------

(defvoice sid-osc (v 3)                 ; a 24-bit phase; the noise's LFSR is shifted when its bit 19 rises
  (:let (ctrl u8 (aref *sid-regs* (+ (* v 7) 4))) (old u32 (aref *sid-acc* v)))
  (:add (aref *sid-acc* v) (logior (aref *sid-regs* (* v 7)) (ash (aref *sid-regs* (+ (* v 7) 1)) 8)) 24)
  (:branch (:while (logbitp 3 ctrl)) (:set (aref *sid-acc* v) 0))       ; test
  (:set (aref *sid-msb-rise* v) (if (and (not (logbitp 23 old)) (logbitp 23 (aref *sid-acc* v))) 1 0))
  (:let (b19 u8 (logand (ash (aref *sid-acc* v) -19) 1)) (prev u8 (aref *sid-prev-bit19* v)))
  (:set (aref *sid-prev-bit19* v) b19)
  (:while (and (= prev 0) (= b19 1)))
  (:shift (aref *sid-lfsr* v) :left 23
          (logand (logxor (ash (aref *sid-lfsr* v) -22) (ash (aref *sid-lfsr* v) -17)) 1))
  (:branch (:while (= (aref *sid-lfsr* v) 0)) (:set (aref *sid-lfsr* v) #x7FFFF8)))

(defvoice sid-sync (v 3)                ; hard sync, after every phase has moved: V0 <- V2, V1 <- V0, V2 <- V1
  (:while (and (logbitp 1 (aref *sid-regs* (+ (* v 7) 4))) (= (aref *sid-msb-rise* (if (= v 0) 2 (- v 1))) 1)))
  (:set (aref *sid-acc* v) 0))

(defvoice sid-envelope (v 3)            ; states: 1 attack, 2 decay and sustain, 0 release
  (:let (st u8 (aref *sid-env-state* v))
        (ad u8 (aref *sid-regs* (+ (* v 7) 5)))
        (sr u8 (aref *sid-regs* (+ (* v 7) 6))))
  (:every (aref *sid-rate-period*
                (case st (1 (logand (ash ad -4) #x0F)) (2 (logand ad #x0F)) (t (logand sr #x0F))))
          :up (aref *sid-env-cnt* v))
  (:let (e u8 (aref *sid-env* v)))
  (:branch (:while (= st 1))            ; the attack, linear to 255
           (:branch (:while (= e 255)) (:set (aref *sid-env-state* v) 2))
           (:branch (:while (< e 255))
                    (:set (aref *sid-env* v) (+ e 1))
                    (:branch (:while (= e 254)) (:set (aref *sid-env-state* v) 2))))
  ;; down to the sustain level (its nibble * 17) or, released, to 0, slower as the level falls
  (:while (and (/= st 1) (> e (if (= st 2) (* (logand (ash sr -4) #x0F) 17) 0))))
  (:every (sid-exp-div e) :up (aref *sid-env-exp* v))
  (:set (aref *sid-env* v) (- e 1)))

(defvoices sid-oscillators (sid-osc sid-sync))
(defvoices sid-envelopes (sid-envelope))

(defun sid-voice-wave (v src-v)
  "compute 12-bit waveform output (0..4095) for voice V with sync/ring-mod source SRC-V"
  (declare (type u8 v src-v))
  (let* ((base (* v 7))
         (ctrl (aref *sid-regs* (+ base 4)))
         (acc (aref *sid-acc* v))
         (top12 (logand (ash acc -12) #xFFF))
         (pw (logior (aref *sid-regs* (+ base 2))
                     (ash (logand (aref *sid-regs* (+ base 3)) #x0F) 8)))
         (wmask (logand (ash ctrl -4) #x0F))
         (out #xFFF))
    (declare (type u8 base ctrl wmask) (type u32 acc) (type u16 top12 pw out))
    (when (= wmask 0)
      (return-from sid-voice-wave 0))
    ;; Triangle (bit 4) with optional Ring Modulation (bit 2) from SRC-V MSB
    (when (logbitp 4 ctrl)
      (let* ((msb (logand (ash acc -23) 1))
             (ring (if (logbitp 2 ctrl) (logand (ash (aref *sid-acc* src-v) -23) 1) 0))
             (inv (logxor msb ring))
             (tri (logand (ash (if (= inv 1) (logxor top12 #xFFF) top12) 1) #xFFF)))
        (declare (type u8 msb ring inv) (type u16 tri))
        (setq out (logand out tri))))
    ;; Sawtooth (bit 5)
    (when (logbitp 5 ctrl)
      (setq out (logand out top12)))
    ;; Pulse (bit 6)
    (when (logbitp 6 ctrl)
      (let ((p (if (or (logbitp 3 ctrl) (>= top12 pw)) #xFFF 0)))
        (declare (type u16 p))
        (setq out (logand out p))))
    ;; Noise (bit 7): 8 bits drawn from 23-bit LFSR shifted into top of 12-bit DAC
    (when (logbitp 7 ctrl)
      (let* ((sr (aref *sid-lfsr* v))
             (nb (logior (if (logbitp 22 sr) #x800 0)
                         (if (logbitp 20 sr) #x400 0)
                         (if (logbitp 16 sr) #x200 0)
                         (if (logbitp 13 sr) #x100 0)
                         (if (logbitp 11 sr) #x080 0)
                         (if (logbitp  7 sr) #x040 0)
                         (if (logbitp  4 sr) #x020 0)
                         (if (logbitp  2 sr) #x010 0))))
        (declare (type u32 sr) (type u16 nb))
        (setq out (logand out nb))))
    out))

;;; BY HAND (#4131): the waveforms' combination, each voice's way to the filter or past it, and the filter. Wanted: a form
;;; of a mix that is no sum.
(defun sid-step ()
  "advance SID oscillators, noise LFSRs, ADSR envelopes and state-variable filter by 1 cycle"
  (sid-oscillators)
  (sid-envelopes)
  ;; the waveforms
  (let ((vf-in 0) (vdirect 0)
        (rf (aref *sid-regs* #x17))
        (mv (aref *sid-regs* #x18)))
    (declare (type s32 vf-in vdirect) (type u8 rf mv))
    (dotimes (v 3)
      (let* ((src (if (= v 0) 2 (- v 1)))
             (w (sid-voice-wave v src))
             (centered (- (the s32 w) 2048))
             (e (aref *sid-env* v))
             (vo (ash (* centered (the s32 e)) -8)))
        (declare (type u8 src e) (type u16 w) (type s32 centered vo))
        (setf (aref *sid-wave* v) w)
        (when (= v 2)
          (setq *sid-osc3* (logand (ash w -4) #xFF)
                *sid-env3* e))
        (unless (and (= v 2) (logbitp 7 mv))
          (if (logbitp v rf)
              (setq vf-in (+ vf-in vo))
              (setq vdirect (+ vdirect vo))))))
    ;; 4. 2-pole state-variable resonant filter (LP, BP, HP)
    (let* ((fc (logior (logand (aref *sid-regs* #x15) 7)
                       (ash (aref *sid-regs* #x16) 3)))
           (res (logand (ash rf -4) #x0F))
           ;; f in fixed-point (Q12): ~8..512
           (f (+ 8 (ash fc -2)))
           ;; damping q in Q8: lower with higher resonance (256..48)
           (q (- 256 (* res 13)))
           (vhp (- vf-in *sid-vlp* (ash (* *sid-vbp* q) -8)))
           (vbp (+ *sid-vbp* (ash (* f vhp) -12)))
           (vlp (+ *sid-vlp* (ash (* f vbp) -12)))
           (fout 0))
      (declare (type u16 fc) (type u8 res) (type s32 f q vhp vbp vlp fout))
      (when (> vbp 32767) (setq vbp 32767))
      (when (< vbp -32768) (setq vbp -32768))
      (when (> vlp 32767) (setq vlp 32767))
      (when (< vlp -32768) (setq vlp -32768))
      (setq *sid-vhp* vhp *sid-vbp* vbp *sid-vlp* vlp)
      (when (logbitp 4 mv) (setq fout (+ fout vlp)))
      (when (logbitp 5 mv) (setq fout (+ fout vbp)))
      (when (logbitp 6 mv) (setq fout (+ fout vhp)))
      (let* ((vol (logand mv #x0F))
             (mixed (ash (* (+ vdirect fout) (the s32 vol)) -4)))
        (declare (type u8 vol) (type s32 mixed))
        (when (> mixed 32767) (setq mixed 32767))
        (when (< mixed -32768) (setq mixed -32768))
        (setq *sid-out* mixed))))
  nil)

(defun sid-step-n (n)
  (declare (type u32 n))
  (dotimes (i n) (sid-step))
  nil)

(defun sid-sample ()
  "return current signed 16-bit mono SID output sample"
  *sid-out*)
