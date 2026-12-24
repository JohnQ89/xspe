;;;; soundchip.lisp - what is true of a sound chip on every board that has it, said once in the chip's file (DEFSOUNDCHIP).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;;   (defsoundchip sn76489 :divider 16 :reset (sn-reset) :step (sn-step) :out ((sn-sample)))
;;;;
;;;;   :divider N      input clocks from one step to the next
;;;;   :reset FORM, :step FORM
;;;;   :out (LEVEL)    or (LEFT RIGHT): the signed levels that it gives now
;;;;
;;;;   :voices (NAME ...)   its voices (DEFVOICE): then :step's and :out's functions are made of them, each voice's clock in
;;;;                   this order, and the levels added
;;;;
;;;; A machine names the chip, its clock and its share of the mix in DEFINE-MACHINE-SOUND (src/lib/sound.lisp).
;;;;
;;;; A voice is a clock that goes through dividers, flip-flops and registers, and the level that comes out at the end:
;;;;
;;;;   (defvoice sn-tone (ch 3)                                            ; three equal ones, or () for one
;;;;     (:held (<= (aref *sn-tone* ch) 1) (aref *sn-out* ch) 1)
;;;;     (:every (aref *sn-tone* ch) :down (aref *sn-cnt* ch))
;;;;     (:toggle (aref *sn-out* ch))
;;;;     (:square (= (aref *sn-out* ch) 1) (aref *sn-vol-tab* (aref *sn-vol* ch))))
;;;;
;;;; Its lines stand in the clock's way, first to last. A PLACE is a variable, an AREF or a slot. These may stop the clock:
;;;;
;;;;   (:while COND)             it passes while COND holds
;;;;   (:while COND :silent)     and the voice gives 0 at a clock where COND did not hold: only for a board's own voice (:voice
;;;;                             in DEFINE-MACHINE-SOUND), whose level is taken at each of its clocks
;;;;   (:held COND PLACE VALUE)  while COND holds PLACE is VALUE and the clock stops
;;;;   (:every PERIOD :down COUNTER)     one clock in PERIOD passes: COUNTER counts down and takes PERIOD at its end, so
;;;;                             a new period is heard when the running one is over
;;;;   (:every PERIOD :up COUNTER)       COUNTER counts up from 0 and is compared with PERIOD at each clock
;;;;   (:every LAST :match COUNTER BITS) COUNTER counts up from 0 in BITS bits; the clock at which it is LAST passes, LAST + 1
;;;;                             clocks after the one before; a LAST that it has gone past is met after the wrap
;;;;   (:toggle PLACE :rising)   PLACE turns over, and the clock passes when it becomes 1
;;;; and these always pass it on:
;;;;   (:toggle PLACE)           a flip-flop: 0 and 1 in turn
;;;;   (:shift PLACE :right BITS IN)     a shift register of BITS bits: the bit IN comes in at the top; :left: at the bottom.
;;;;   (:add PLACE STEP BITS)    a phase: STEP is added, in BITS bits
;;;;   (:ramp PLACE FIRST LAST :up UP :stopped FLAG (COND END) ...)     one step from FIRST to LAST while the bit UP is 1, else
;;;;                             from LAST to FIRST. A clock that finds it at the end takes the END of the first COND that
;;;;                             holds: :again (from its start), :turn (UP turns over), :stay, :start or a value: there, and
;;;;                             FLAG becomes 1
;;;;   (:lasts COUNTER FLAG)     COUNTER goes down by one, and FLAG to 0 at the clock that finds it at 0
;;;;   (:set PLACE FORM)         a register that takes FORM
;;;;   (:let (NAME TYPE FORM) ...)       values as they are now, for the lines after it
;;;;   (:branch LINE ...)        lines of their own on a branch: what stops the clock there does not stop it here
;;;;   (:pulse WIRE [N])         bit N (0) of WIRE is 1 for the rest of this step: voices after this one read it
;;;;   (:do FORM)                what the rest of the chip is told, as an interrupt
;;;; The level, one line:
;;;;   (:level FORM)             signed
;;;;   (:square ON AMP)          AMP while ON holds, else its negative
;;;;
;;;; Loaded with src/lib and by each chip (soundchip.cmake); no plan search reads it.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(defsoundchip defvoice voice-sound sound-chip sound-words sound-number))

  (defparameter *sound-chips* nil "(NAME . plist) of each DEFSOUNDCHIP")
  (defparameter *sound-voices* nil "(NAME (INDEX COUNT) or NIL, line ...) of each DEFVOICE")

  (defun sound-chip (name)
    (or (rest (assoc (symbol-name name) *sound-chips* :key #'symbol-name :test #'string=))
        (error "no sound chip ~S (DEFSOUNDCHIP); there are ~{~A~^, ~}" name (mapcar #'car *sound-chips*))))

  (defun sound-words (who words given)
    (loop for (key) on given by #'cddr
          do (unless (member key words) (error "~A has no word ~S (~{~S~^ ~})" who key words))))

  (defun sound-number (who form)
    "FORM's value now, a positive number"
    (let ((v (if (constantp form) (eval form) form)))
      (unless (and (numberp v) (> v 0)) (error "~A: ~S is no positive number known here" who form))
      v)))

;;; ---- voices --------------------------------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun voice-ramp (who place first last words)
    "the forms of a :ramp of PLACE"
    (let ((up (getf words :up)) (flag (getf words :stopped))
          (ends (loop for x on words when (consp (first x)) return x)))
      (unless (and up ends (eq (first (first (last ends))) t))
        (error "DEFVOICE ~S: a :ramp needs :up and its ends, the last of them (T END)" who))
      (labels ((at (value) `((setf ,place ,value ,flag 1)))
               (end (e start)
                 (case e
                   (:again `((setf ,place ,start)))
                   (:turn `((setf ,up (logxor ,up 1))))
                   (:stay `((setf ,flag 1)))
                   (:start (at start))
                   (t (at e))))
               (way (start stop step)
                 `(if (/= ,place ,stop)
                      (setf ,place (+ ,place ,step))
                      (cond ,@(mapcar (lambda (e) (cons (first e) (end (second e) start))) ends)))))
        (when (and (null flag) (some (lambda (e) (not (member (second e) '(:again :turn)))) ends))
          (error "DEFVOICE ~S: a :ramp that can stop needs :stopped FLAG" who))
        `((if (= ,up 1) ,(way first last 1) ,(way last first -1))))))

  (defun voice-top (bits)
    "the number of the highest of BITS bits, BITS a number or a form that is constant in the build"
    (- (if (integerp bits) bits (eval bits)) 1))

  (defun voice-mask (bits)
    (- (ash 2 (voice-top bits)) 1))

  (defun voice-clock (who lines)
    "LINES as forms, each inside what lets its clock through"
    (when lines
      (destructuring-bind (word &rest args) (first lines)
        (let ((then (voice-clock who (rest lines))) (a (first args)) (b (second args)) (c (third args)) (n (gensym "N")))
          (case word
            (:while (unless (or (null b) (eq b :silent)) (error "DEFVOICE ~S: ~S is no word of :while" who b))
              `((when ,a ,@then)))
            (:held `((if ,a (setf ,b ,c) (progn ,@then))))
            (:every
             (case b
               (:down `((if (<= ,c 1) (progn (setf ,c ,a) ,@then) (setf ,c (- ,c 1)))))
               (:up `((let ((,n (+ ,c 1)))
                        (declare (type u32 ,n))
                        (if (>= ,n ,a) (progn (setf ,c 0) ,@then) (setf ,c ,n)))))
               (:match `((if (/= ,c ,a)
                             (setf ,c (logand (+ ,c 1) ,(voice-mask (fourth args))))
                             (progn (setf ,c 0) ,@then))))
               (t (error "DEFVOICE ~S: ~S counts neither :down nor :up nor :match" who (first lines)))))
            (:toggle `((setf ,a (logxor ,a 1)) ,@(if (eq b :rising) `((when (= ,a 1) ,@then)) then)))
            (:shift
             (let ((in (fourth args)))
               `((setf ,a ,(case b
                             (:right `(logior (ash ,a -1) (ash ,in ,(voice-top c))))
                             (:left `(logand (logior (ash ,a 1) ,in) ,(voice-mask c)))
                             (t (error "DEFVOICE ~S: ~S shifts neither :right nor :left" who (first lines)))))
                 ,@then)))
            (:add `((setf ,a (logand (+ ,a ,b) ,(voice-mask c))) ,@then))
            (:ramp `(,@(voice-ramp who a b c (cdddr args)) ,@then))
            (:lasts `((if (> ,a 0) (setf ,a (- ,a 1)) (setf ,b 0)) ,@then))
            (:set `((setf ,a ,b) ,@then))
            (:branch `(,@(voice-clock who args) ,@then))
            (:pulse `((setq ,a (logior ,a ,(if b `(ash 1 ,b) 1))) ,@then))
            (:do `(,a ,@then))
            (:let `((let ,(mapcar (lambda (v) (list (first v) (third v))) args)
                      (declare ,@(mapcar (lambda (v) `(type ,(second v) ,(first v))) args))
                      ,@then)))
            (t (error "DEFVOICE ~S: ~S is no line of a voice" who (first lines))))))))

  (defun voice-of (name)
    "the voice NAME: ((INDEX COUNT) or NIL, line ...)"
    (rest (or (assoc name *sound-voices*) (error "no voice ~S (DEFVOICE)" name))))

  (defun voice-each (name forms)
    "FORMS for each of the voices NAME"
    (let ((index (first (voice-of name)))) (if index `((dotimes ,index ,@forms)) forms)))

  (defun voice-lines (name)
    (remove-if (lambda (l) (member (first l) '(:level :square))) (rest (voice-of name))))

  (defun voice-level (name)
    "the level of the voice NAME, or NIL"
    (let ((l (find-if (lambda (l) (member (first l) '(:level :square))) (rest (voice-of name)))))
      (when l
        (if (eq (first l) :level) (second l) `(if ,(second l) ,(third l) (- (the s32 ,(third l))))))))

  (defun voice-add (name sum)
    "the voice NAME's level added to the variable SUM"
    (when (voice-level name) `((setq ,sum (+ ,sum (the s32 ,(voice-level name)))))))

  (defun voice-step (name)
    "a clock of the voice NAME"
    (when (some (lambda (l) (member :silent l)) (voice-lines name))
      (error "DEFVOICE ~S: :silent is for a voice whose level is taken at each clock" name))
    (voice-each name (voice-clock name (voice-lines name))))

  (defun voice-sound (name sum)
    "a clock of the voice NAME, and its level added to the variable SUM"
    (let* ((lines (voice-lines name)) (silent (member :silent (first lines))))
      (when (some (lambda (l) (member :silent l)) (if silent (rest lines) lines))
        (error "DEFVOICE ~S: :silent stands in the first line" name))
      (voice-each name (if silent
                           `((when ,(second (first lines)) ,@(voice-clock name (rest lines)) ,@(voice-add name sum)))
                           (append (voice-clock name lines) (voice-add name sum))))))

  (defun voice-wires (lines)
    "the names that a :pulse in LINES gives"
    (loop for l in lines
          append (case (first l) (:pulse (list (second l))) (:branch (voice-wires (rest l))) (t nil)))))

(defmacro defvoice (name index &rest lines)
  (unless (or (null index) (and (= (length index) 2) (symbolp (first index))))
    (error "DEFVOICE ~S: (INDEX COUNT) or (), not ~S" name index))
  (when (> (count-if (lambda (l) (member (first l) '(:level :square))) lines) 1)
    (error "DEFVOICE ~S: more than one level" name))
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (setq *sound-voices* (cons '(,name ,index ,@lines) (remove ',name *sound-voices* :key #'car)))
     ',name))

;;; ---- the chip ------------------------------------------------------------------------------------------

(defmacro defsoundchip (name &rest props &key (divider 1) reset step out voices)
  (sound-words name '(:divider :reset :step :out :voices) props)
  (unless (and step (member (length out) '(1 2)))
    (error "DEFSOUNDCHIP ~S: :step FORM and :out (LEVEL) or (LEFT RIGHT) are needed" name))
  (sound-number name divider)
  `(progn
     (eval-when (:compile-toplevel :load-toplevel :execute)
       (setq *sound-chips* (cons '(,name :divider ,divider :reset ,reset :step ,step :out ,out)
                                 (remove ',name *sound-chips* :key #'car)))
       ',name)
     ,@(when voices
         (unless (and (= (length step) 1) (= (length out) 1) (= (length (first out)) 1))
           (error "DEFSOUNDCHIP ~S: the voices make the functions of :step and :out, without arguments, one level" name))
         `((defun ,(first step) ()
             ,@(let ((wires (remove-duplicates (loop for v in voices append (voice-wires (voice-lines v)))))
                     (clocks (loop for v in voices append (voice-step v))))
                 (if wires
                     `((let ,(mapcar (lambda (w) (list w 0)) wires) (declare (type u32 ,@wires)) ,@clocks))
                     clocks))
             nil)
           (defun ,(first (first out)) ()
             (let ((sum 0))
               (declare (type s32 sum))
               ,@(loop for v in voices when (voice-level v) append (voice-each v (voice-add v 'sum)))
               sum))))))
