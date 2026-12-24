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
;;;;   :gate COND      with voices: the sum goes out while COND holds, else 0
;;;;   :latch PLACE    with voices: the sum is taken into PLACE at each step, and :out gives PLACE; for two sides (PLACE
;;;;                   PLACE). Each voice's level is taken at the end of its own clock
;;;;   :shift N, :clip BITS    with :latch: the sum shifted by N, then held within BITS signed bits. In :voices then,
;;;;                   (:shift N VOICE ...) is some of the voices, whose own sum is shifted by N before it is added
;;;;
;;;; A chip whose mix is more than a sum, or whose voices have clocks of their own, uses the two halves by themselves:
;;;;   (defvoices NAME (VOICE ...))      the function NAME, without arguments: a clock of each of these voices, in this order
;;;;   (voices-level (VOICE ...) [SIDE]) what they sound now, added; SIDE 1 is the right one
;;;;   (voice-now VOICE [SIDE])          one of equal voices, whose index is the caller's variable of that name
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
;;;;   (:while COND :silent)     and the voice gives 0 at a clock where COND did not hold: where the level is taken at each
;;;;                             clock, in a chip with :latch and for a board's own voice (:voice in DEFINE-MACHINE-SOUND)
;;;;   (:from (COND SOURCE) ...) another clock than the chip's step: the SOURCE of the first COND that holds, :clock for the
;;;;                             step or (WIRE [N]), the :pulse of a voice before
;;;;   (:held COND PLACE VALUE)  while COND holds PLACE is VALUE and the clock stops
;;;;   (:every PERIOD :down COUNTER)     one clock in PERIOD passes: COUNTER counts down and takes PERIOD at its end, so
;;;;                             a new period is heard when the running one is over
;;;;   (:every LAST :through COUNTER)    COUNTER counts down to 0 and takes LAST at the clock after: LAST + 1 clocks
;;;;   (:every PERIOD :up COUNTER)       COUNTER counts up from 0 and is compared with PERIOD at each clock
;;;;   (:every LAST :match COUNTER BITS) COUNTER counts up from 0 in BITS bits; the clock at which it is LAST passes,
;;;;                             LAST + 1 clocks after the one before; a LAST that it has gone past is met after the wrap
;;;;   (:toggle PLACE :rising)   PLACE turns over, and the clock passes when it becomes 1; :falling: when it becomes 0
;;;; and these always pass it on:
;;;;   (:toggle PLACE)           a flip-flop: 0 and 1 in turn
;;;;   (:shift PLACE :right BITS IN)     a shift register of BITS bits: the bit IN comes in at the top; :left: at the bottom
;;;;   (:add PLACE STEP BITS [WAVE])     a phase: STEP is added, in BITS bits; its lowest WAVE bits are one wave (BITS)
;;;;   (:ramp PLACE FIRST LAST :up UP :stopped FLAG (COND END) ...)     one step from FIRST to LAST while the bit UP is 1,
;;;;                             else from LAST to FIRST. A clock that finds it at the end takes the END of the first COND
;;;;                             that holds: :again (from its start), :turn (UP turns over), :stay, :start or a value:
;;;;                             there, and FLAG becomes 1
;;;;   (:choose PLACE (COND KIND [FORM]) ...)    a flip-flop that registers feed from several waves: the first COND that
;;;;                             holds says which, :square (it turns over), or :noise, :bits or :fm with the FORM of it
;;;;   (:fm OUT CALL)            the variable OUT, for the lines after it, is what CALL gives at this clock, a function that
;;;;                             DEFFM (src/dev/audio/fm) makes of a channel's operators, or one by hand; where the level is
;;;;                             taken at each clock
;;;;   (:sample PLACE CALL)      CALL, a decoder, brings the next sample into PLACE
;;;;   (:lasts COUNTER FLAG)     COUNTER goes down by one, and FLAG to 0 at the clock that finds it at 0
;;;;   (:set PLACE FORM)         a register that takes FORM
;;;;   (:let (NAME TYPE FORM) ...)       values as they are now, for the lines after it
;;;;   (:branch LINE ...)        lines of their own on a branch: what stops the clock there does not stop it here
;;;;   (:pulse WIRE [N])         bit N (0) of WIRE is 1 for the rest of this step: voices after this one read it
;;;;   (:do FORM)                what the rest of the chip is told, as an interrupt
;;;; The level, one line; RIGHT is the right side's, for a chip with two of :out:
;;;;   (:square ON AMP [RIGHT])  AMP while ON holds, else its negative
;;;;   (:on-off ON AMP [RIGHT])  AMP while ON holds, else 0
;;;;   (:wave SAMPLE AMP [RIGHT] [:shift N])     a signed sample times AMP, shifted by N (-1: halved, rounded down)
;;;;   (:level FORM [RIGHT])     a DAC: signed
;;;;
;;;; The lines are data. (VOICE-FACTS NAME) reads off them what a synthesizer, an OPL's voice among them, needs to play the
;;;; same note, as forms over the chip's registers: a list of
;;;;   :kinds ((COND KIND) ...)  :square :noise :bits :ramp :wave :sample :fm :dac, by the first COND that holds
;;;;   :num, :den                waves a second (of a noise: shifts) are the voice's clock * NUM / DEN; after :choose this is
;;;;                             the square's, and the other kinds are looked at twice as often
;;;;   :call CALL                of :fm and :sample; an :fm has its pitch, levels and envelopes there, not here
;;;;   :clock ((COND DEN) ...)   the voice's clock is the chip's step / DEN; (WIRE N) for DEN: a pulse of the voice's own kind
;;;;   :amp (LEFT [RIGHT])       the amplitude
;;;;   :gates (COND ...)         it sounds, or moves, while they hold
;;;;   :moving (COND ...)        gates that the voices themselves open and close: the note is thinned by them
;;;;   :with (VOICE ...)         other voices that its level reads
;;;;   :hidden (WORD ...)        what of these cannot be read, :kinds :num or :amp, because a function's body or a DAC hides
;;;;                             it: such a voice can only be played as samples
;;;; (VOICE-FACT NAME WORD [N]) is the form itself, or the Nth of a list, where a program wants the value.
;;;;
;;;; Loaded with src/lib and by each chip (soundchip.cmake); no plan search reads it.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(defsoundchip defvoice defvoices voices-level voice-facts voice-fact voice-now voice-sound sound-chip sound-words sound-number))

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

  (defparameter *voice-levels* '(:square :on-off :wave :level) "the lines that say the level")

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
            (:from `((when (cond ,@(mapcar (lambda (c)
                                             (let ((from (second c)))
                                               (list (first c) (if (eq from :clock) t `(logbitp ,(or (second from) 0) ,(first from))))))
                                           args))
                       ,@then)))
            (:held `((if ,a (setf ,b ,c) (progn ,@then))))
            (:every
             (case b
               (:down `((if (<= ,c 1) (progn (setf ,c ,a) ,@then) (setf ,c (- ,c 1)))))
               (:through `((if (= ,c 0) (progn (setf ,c ,a) ,@then) (setf ,c (- ,c 1)))))
               (:up `((let ((,n (+ ,c 1)))
                        (declare (type u32 ,n))
                        (if (>= ,n ,a) (progn (setf ,c 0) ,@then) (setf ,c ,n)))))
               (:match `((if (/= ,c ,a)
                             (setf ,c (logand (+ ,c 1) ,(voice-mask (fourth args))))
                             (progn (setf ,c 0) ,@then))))
               (t (error "DEFVOICE ~S: ~S counts neither :down, :through, :up nor :match" who (first lines)))))
            (:toggle `((setf ,a (logxor ,a 1)) ,@(if b `((when (= ,a ,(if (eq b :rising) 1 0)) ,@then)) then)))
            (:fm `((setq ,a ,b) ,@then))
            (:sample `(,b ,@then))
            (:shift
             (let ((in (fourth args)))
               `((setf ,a ,(case b
                             (:right `(logior (ash ,a -1) (ash ,in ,(voice-top c))))
                             (:left `(logand (logior (ash ,a 1) ,in) ,(voice-mask c)))
                             (t (error "DEFVOICE ~S: ~S shifts neither :right nor :left" who (first lines)))))
                 ,@then)))
            (:add `((setf ,a (logand (+ ,a ,b) ,(voice-mask c))) ,@then))
            (:ramp `(,@(voice-ramp who a b c (cdddr args)) ,@then))
            (:choose
             `((setf ,a (cond ,@(mapcar (lambda (c)
                                          (list (first c)
                                                (case (second c)
                                                  (:square `(logxor ,a 1))
                                                  ((:noise :bits :fm) (third c))
                                                  (t (error "DEFVOICE ~S: ~S is no wave to :choose" who c)))))
                                        (rest args))))
               ,@then))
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
    (remove-if (lambda (l) (member (first l) *voice-levels*)) (rest (voice-of name))))

  (defun voice-amps (line)
    "the amplitudes of a level's LINE: (LEFT [RIGHT])"
    (let ((forms (if (eq (first line) :level) (rest line) (rest (rest line)))))
      (loop for f in forms until (eq f :shift) collect f)))

  (defun voice-level (name &optional (side 0))
    "the level of the voice NAME, left (0) or right (1), or NIL"
    (let ((l (find-if (lambda (l) (member (first l) *voice-levels*)) (rest (voice-of name)))))
      (when l
        (let* ((amps (voice-amps l)) (amp (if (= side 1) (first (last amps)) (first amps))) (shift (second (member :shift l))))
          (case (first l)
            (:square `(if ,(second l) ,amp (- (the s32 ,amp))))
            (:on-off `(if ,(second l) ,amp 0))
            (:wave (let ((wave `(* (the s32 ,(second l)) (the s32 ,amp)))) (if shift `(ash ,wave ,shift) wave)))
            (t amp))))))

  (defun voice-add (name sum &optional (side 0))
    "the voice NAME's level added to the variable SUM"
    (when (voice-level name side) `((setq ,sum (+ ,sum (the s32 ,(voice-level name side)))))))

  (defun voices-sum (voices side gate)
    "the levels of VOICES added, 0 while GATE, if there is one, does not hold"
    (let ((sum `(let ((sum 0))
                  (declare (type s32 sum))
                  ,@(loop for v in voices when (voice-level v side) append (voice-each v (voice-add v 'sum side)))
                  sum)))
      (if gate `(if ,gate ,sum 0) sum)))

  (defun voice-words (lines)
    "the words of LINES, those on branches too"
    (loop for l in lines append (if (eq (first l) :branch) (voice-words (rest l)) (list (first l)))))

  (defun voice-wires (lines)
    "the names that a :pulse in LINES gives"
    (loop for l in lines
          append (case (first l) (:pulse (list (second l))) (:branch (voice-wires (rest l))) (t nil))))

  (defun voice-step (name)
    "a clock of the voice NAME"
    (when (or (some (lambda (l) (member :silent l)) (voice-lines name)) (member :fm (voice-words (voice-lines name))))
      (error "DEFVOICE ~S: :silent and :fm are for a voice whose level is taken at each clock (:latch)" name))
    (voice-each name (voice-clock name (voice-lines name))))

  (defun voice-sound (name sum &optional right)
    "a clock of the voice NAME, and its level added to the variable SUM, and to RIGHT if there is one"
    (let* ((lines (voice-lines name)) (silent (member :silent (first lines)))
           (outs (loop for l in lines when (eq (first l) :fm) collect (second l)))
           (add (append (voice-add name sum) (when right (voice-add name right 1)))))
      (when (some (lambda (l) (member :silent l)) (if silent (rest lines) lines))
        (error "DEFVOICE ~S: :silent stands in the first line" name))
      (let ((forms (if silent
                       `((when ,(second (first lines)) ,@(voice-clock name (rest lines)) ,@add))
                       (append (voice-clock name lines) add))))
        (voice-each name (if outs
                             `((let ,(mapcar (lambda (o) (list o 0)) outs) (declare (type s32 ,@outs)) ,@forms))
                             forms)))))

  (defun voice-wired (voices forms)
    "FORMS inside the wires that VOICES pulse"
    (let ((wires (remove-duplicates (loop for v in voices append (voice-wires (voice-lines v))))))
      (if wires
          `((let ,(mapcar (lambda (w) (list w 0)) wires) (declare (type u32 ,@wires)) ,@forms))
          forms)))

  (defun voices-step (name voices)
    "the function NAME: a clock of each of VOICES"
    `(defun ,name ()
       ,@(voice-wired voices (loop for v in voices append (voice-step v)))
       nil))

  (defun voices-latch (name voices places gate shift clip)
    "the function NAME: a clock of each of VOICES, and the sum of their levels into PLACES, the left one and the right one"
    (flet ((out (sum)
             (let* ((v (if shift `(ash ,sum ,shift) sum))
                    (v (if clip `(max ,(- (ash 1 (- clip 1))) (min ,(- (ash 1 (- clip 1)) 1) ,v)) v)))
               (if gate `(if ,gate ,v 0) v)))
           (sides (l r) (if (rest places) (append l r) l))
           (sound (vs) (loop for v in vs append (voice-sound v 'left (when (rest places) 'right)))))
      `(defun ,name ()
         (let ,(sides '((left 0)) '((right 0)))
           (declare (type s32 ,@(sides '(left) '(right))))
           ,@(voice-wired (loop for v in voices append (if (consp v) (cddr v) (list v)))
                          (loop for v in voices
                                append (if (consp v)
                                           `((let ,(sides '((all-left left)) '((all-right right)))
                                               (declare (type s32 ,@(sides '(all-left) '(all-right))))
                                               (setq ,@(sides '(left 0) '(right 0)))
                                               ,@(sound (cddr v))
                                               (setq ,@(sides `(left (+ all-left (ash left ,(second v))))
                                                              `(right (+ all-right (ash right ,(second v))))))))
                                           (sound (list v)))))
           (setf ,@(sides (list (first places) (out 'left)) (list (second places) (out 'right)))))
         nil)))

  ;; ---- what the lines say
  (defun voice-put (lets form)
    "FORM with the values of LETS, ((NAME . FORM) ...), for their names"
    (cond ((consp form) (cons (voice-put lets (car form)) (voice-put lets (cdr form))))
          ((and form (symbolp form) (assoc form lets)) (cdr (assoc form lets)))
          (t form)))

  (defun voice-has (form place)
    (or (equal form place) (and (consp form) (or (voice-has (car form) place) (voice-has (cdr form) place)))))

  (defun voice-moves (lines lets periods gates clock)
    "what LINES move: ((PLACE WORD ARGS PERIODS GATES CLOCK) ...), each with what its clock went through"
    (let ((out nil))
      (dolist (line lines (nreverse out))
        (let* ((word (first line)) (args (if (eq word :let) (rest line) (voice-put lets (rest line)))) (a (first args)))
          (case word
            (:while (setq gates (append gates (list a))))
            (:from (setq clock args))
            (:held (push (list (second args) word args periods gates clock) out)
             (setq gates (append gates (list `(not ,a)))))
            (:every (setq periods (append periods (list (if (member (second args) '(:match :through)) `(+ ,a 1) `(max 1 ,a))))))
            (:let (let ((new (mapcar (lambda (v) (cons (first v) (voice-put lets (third v)))) args)))
                    (setq lets (append new lets))))
            (:branch (dolist (m (voice-moves args nil periods gates clock)) (push m out)))
            (:lasts (push (list (second args) word args periods gates clock) out))
            (:ramp (push (list a word args periods gates clock) out)
             (push (list (seventh args) :stopped args periods gates clock) out))
            ((:toggle :shift :add :choose :set :pulse :fm :sample)
             (push (list a word args periods gates clock) out)
             (when (and (eq word :toggle) (second args)) (setq periods (append periods (list 2))))))))))

  (defun voice-all-moves (name)
    (voice-moves (voice-lines name) nil nil nil '((t :clock))))

  (defun voice-reads-p (form place)
    "FORM reads bits of PLACE by CL's own operators, or is a function of PLACE alone"
    (cond ((atom form) t)
          ((equal form place) t)
          ((and (= (length form) 2) (equal (second form) place)) t)
          ((member (first form) '(logand logior logxor logbitp ash = /= if not and or 1+ 1- + - aref))
           (every (lambda (f) (voice-reads-p f place)) (rest form)))
          (t nil)))

  (defun voice-kinds (move others)
    "((COND KIND) ...) of what MOVE moves, or NIL if its lines do not say it"
    (let ((place (first move)) (word (second move)) (args (third move)))
      (case word
        (:toggle '((t :square)))
        (:add '((t :wave)))
        (:fm '((t :fm)))
        (:sample '((t :sample)))
        (:ramp '((t :ramp)))
        (:shift (let ((in (fourth args)))
                  (cond ((constantp in) '((t :bits)))
                        ((and (voice-has in place) (voice-reads-p in place)) '((t :noise))))))
        (:choose (mapcar (lambda (c) (list (first c) (second c))) (rest args)))
        (:set (let ((from (find-if (lambda (m) (and (not (equal (first m) place)) (voice-has (second args) (first m)))) others)))
                (when (and from (voice-reads-p (second args) (first from))) (voice-kinds from nil)))))))

  (defun voice-wire (wire)
    "the (VOICE . move) that pulses WIRE"
    (dolist (v *sound-voices*)
      (dolist (m (voice-all-moves (first v)))
        (when (and (eq (second m) :pulse) (eq (first m) wire)) (return-from voice-wire (cons (first v) m))))))

  (defun voice-times (forms) (if (rest forms) (cons '* forms) (if forms (first forms) 1)))

  (defun voice-facts (name)
    "what the voice NAME plays, as forms over its registers: see the head of this file"
    (let* ((moves (voice-all-moves name))
           (lets (let ((all nil))       ; the level's line sees the lets on the way to it
                   (dolist (l (voice-lines name) all)
                     (when (eq (first l) :let)
                       (setq all (append (mapcar (lambda (v) (cons (first v) (voice-put all (third v)))) (rest l)) all))))))
           (level (find-if (lambda (l) (member (first l) *voice-levels*)) (rest (voice-of name))))
           (word (first level))
           (shape (voice-put lets (second level)))
           (halved (second (member :shift level)))
           (amp (mapcar (lambda (a) (if halved `(ash ,a ,halved) a)) (if (eq word :level) nil (voice-put lets (voice-amps level)))))
           (from (find-if (lambda (m) (and (member (second m) '(:toggle :shift :add :ramp :choose :set :fm :sample))
                                           (or (null level) (voice-has shape (first m)))))
                          (reverse moves)))
           (from-kind (second from))
           (args (third from))
           (call (find-if (lambda (m) (and from (equal (first m) (first from)) (member (second m) '(:fm :sample)))) moves))
           (fm-p (eq (second call) :fm))
           (kinds (cond ((eq word :level) '((t :dac))) (from (voice-kinds from moves))))
           (others (loop for v in *sound-voices*
                         unless (eq (first v) name)
                           append (mapcar (lambda (m) (cons (first v) m)) (voice-all-moves (first v)))))
           (moved (append (mapcar #'first (remove-if (lambda (m) (member (second m) '(:held :pulse))) moves)) (mapcar #'second others)))
           (wires (loop for v in *sound-voices* append (voice-wires (voice-lines (first v)))))
           (gates (fifth from)))
      (flet ((moving-p (g) (some (lambda (p) (voice-has g p)) moved))
             (den (source)
               (let ((wire (when (consp source) (voice-wire (first source)))))
                 (cond ((eq source :clock) 1)
                       ((and wire (not (eq (car wire) name))) (voice-times (fourth (cdr wire))))
                       (t source)))))
        (list :index (first (voice-of name))
              :kinds kinds
              :num (cond (fm-p nil) ((eq from-kind :add) (second args)) (t 1))
              :den (unless fm-p (voice-times (append (fourth from)
                                        (case from-kind
                                          ((:toggle :choose) '(2))
                                          (:add (list (ash 1 (+ 1 (voice-top (or (fourth args) (third args)))))))
                                          (:ramp (list `(+ 1 (abs (- ,(third args) ,(second args))))))))))
              :call (second (third call))
              :clock (mapcar (lambda (c) (list (first c) (den (second c)))) (sixth from))
              :amp amp
              :gates (remove-if #'moving-p gates)
              :moving (remove-if-not #'moving-p gates)
              :with (remove-duplicates
                     (loop for o in others when (or (voice-has shape (second o)) (voice-has amp (second o))) collect (first o)))
              :hidden (append (when (null kinds) '(:kinds))
                              (when (or (null from) (some (lambda (g) (some (lambda (w) (voice-has g w)) wires)) gates)) '(:num))
                              (when (and level (null amp)) '(:amp))))))))

(defmacro defvoice (name index &rest lines)
  (unless (or (null index) (and (= (length index) 2) (symbolp (first index))))
    (error "DEFVOICE ~S: (INDEX COUNT) or (), not ~S" name index))
  (when (> (count-if (lambda (l) (member (first l) *voice-levels*)) lines) 1)
    (error "DEFVOICE ~S: more than one level" name))
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (setq *sound-voices* (cons '(,name ,index ,@lines) (remove ',name *sound-voices* :key #'car)))
     ',name))

;;; ---- the chip ------------------------------------------------------------------------------------------

(defmacro voice-fact (name word &optional n)
  (let ((fact (getf (voice-facts name) word)))
    (if n (nth n fact) fact)))

(defmacro defvoices (name voices)
  (voices-step name voices))

(defmacro voice-now (name &optional (side 0))
  (voice-level name side))

(defmacro voices-level (voices &optional (side 0))
  (voices-sum voices side nil))

(defmacro defsoundchip (name &rest props &key (divider 1) reset step out voices gate latch shift clip)
  (sound-words name '(:divider :reset :step :out :voices :gate :latch :shift :clip) props)
  (unless (and step (member (length out) '(1 2)))
    (error "DEFSOUNDCHIP ~S: :step FORM and :out (LEVEL) or (LEFT RIGHT) are needed" name))
  (sound-number name divider)
  `(progn
     (eval-when (:compile-toplevel :load-toplevel :execute)
       (setq *sound-chips* (cons '(,name :divider ,divider :reset ,reset :step ,step :out ,out)
                                 (remove ',name *sound-chips* :key #'car)))
       ',name)
     ,@(when voices
         (dolist (v voices)
           (when (and (consp v) (not (and latch (eq (first v) :shift) (integerp (second v)) (cddr v))))
             (error "DEFSOUNDCHIP ~S: ~S is no voice, and no (:shift N VOICE ...) of a chip with :latch" name v)))
         (let ((latches (if (and latch (= (length out) 2)) latch (when latch (list latch)))))
           (unless (and (= (length step) 1) (every (lambda (o) (= (length o) 1)) out))
             (error "DEFSOUNDCHIP ~S: the voices make the functions of :step and :out, without arguments" name))
           (unless (or (null latch) (and (listp latches) (= (length latches) (length out))))
             (error "DEFSOUNDCHIP ~S: :latch ~S is not one place for each of :out" name latch))
           `(,(if latch (voices-latch (first step) voices latches gate shift clip) (voices-step (first step) voices))
             ,@(loop for o in out for side from 0
                     collect `(defun ,(first o) () ,(if latch (nth side latches) (voices-sum voices side gate)))))))
     ,@(when (or (and (or gate latch) (not voices)) (and (or shift clip) (not latch)))
         (error "DEFSOUNDCHIP ~S: :gate and :latch are for :voices, :shift and :clip for :latch" name))))
