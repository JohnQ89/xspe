;;;; addrspace.lisp - the searched map from a guest's address space to its host's (src/core/addrspace.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defun show-plan (guest host &rest keys)
  (multiple-value-bind (p why) (apply #'space-plan-or-why guest host keys)
    (format t "~(~A on ~A~): " guest host)
    (if (null p)
        (format t "refused: ~A~%" why)
        (progn
          (format t "~(~S~)~{ ~8,'0X~}, price ~D~%" (car (plan-map p)) (cdr (plan-map p)) (plan-price p))
          (dolist (x (sort (copy-list (plan-places p)) #'< :key (lambda (x) (or (second x) (+ (ash 1 40) (fourth x))))))
            (format t "  ~(~11A~) ~:[........~;~:*~8,'0X~] +~8,'0X -> ~8,'0X~%"
                    (sl-name (first x)) (second x) (third x) (fourth x)))))))

(format t ";; the PS3 on every host~%")
(dolist (h '(wide xspe-com linux-i386 win98)) (show-plan 'ps3 h))

(format t ";; a map given by hand is held to the same rules~%")
(show-plan 'ps3 'linux-i386 :map '(:xor #x40000000 #x00010000))
(show-plan 'ps3 'win98 :map '(:xor #x20000000 #x30000000))   ; one instruction less, and the program in two pieces
(show-plan 'ps3 'win98 :map '(:same))

;; a long line that has only one hole, and a short one that a displacement would then push out: an XOR swaps the two
(defspace swap-guest (:bits 32)
  (long  #x00000000 #x20000000 :fixed)
  (short #x40000000 #x10000000 :fixed))
(defspace swap-host (:bits 32 :sum 2 :disp t)
  (a #x10000000 #x30000000 :kept)
  (b #x60000000 #xA0000000 :kept))
(format t ";; an XOR where no displacement fits~%")
(show-plan 'swap-guest 'swap-host)

;; one memory at three places: a host that maps it three times needs no instruction, one that cannot masks
(defspace mirrors (:bits 32)
  (ram      #x00000000 #x20000000 :fixed)
  (uncached #xA0000000 #x20000000 :fixed :is ram)
  (combined #xC0000000 #x20000000 :fixed :is ram))
(defspace once (:bits 32 :sum 2 :disp t)
  (low  #x00000000 #x00010000 :kept)
  (high #x80000000 #x80000000 :kept))
(defspace twice (:bits 32 :sum 2 :disp t :twice t)
  (high #xF0000000 #x10000000 :kept))
(format t ";; mirrors~%")
(show-plan 'mirrors 'once)
(show-plan 'mirrors 'twice)

(format t ";; what cannot be had is refused, with the two lines that meet~%")
(defspace full (:bits 32) (all #x00000000 #xF0000000 :fixed))
(show-plan 'full 'once)
(defspace crowded (:bits 32) (ram #x00010000 #x7FF00000 :fixed) (ours nil #x00200000 :ours))
(show-plan 'crowded 'once)
(show-plan 'mirrors 'once :map '(:and #x3FFFFFFF #x00010000))

(format t ";; a slip in a row~%")
(dolist (lines '(((a 0 #x2000 :fixed) (b #x1000 #x1000 :told))
                 ((a 0 #x2000 :fixed) (a #x2000 #x1000 :told))
                 ((a nil #x2000 :fixed))
                 ((a 0 #x2001 :fixed))
                 ((a 0 #x2000 :mine))
                 ((a #xFFFFF000 #x2000 :kept))
                 ((a 0 #x1000 :fixed) (b #x1000 #x2000 :fixed :is a))))
  (format t "~A~%" (or (space-slip (read-space 'slip '(:bits 32) lines)) "taken")))

;; PLAN-FAULT on plans that the search did not make
(format t ";; a wrong plan is seen~%")
(let ((good (space-plan 'ps3 'linux-i386)))
  (flet ((with (map places)
           (format t "~A~%" (or (plan-fault (make-plan :guest (plan-guest good) :host (plan-host good) :map map :places places
                                                       :price 0))
                                "no fault")))
         (moved (name to)
           (mapcar (lambda (p) (if (same-name-p (sl-name (first p)) name) (list (first p) (second p) (third p) to) p))
                   (plan-places good))))
    (with (plan-map good) (plan-places good))
    (with (plan-map good) (rest (plan-places good)))
    (with (plan-map good) (moved 'stacks #x70000000))
    (with '(:add #x40000000) (plan-places good))
    (with (plan-map good) (moved 'image #x81010000))
    (with (plan-map good) (moved 'image #xBE000000))))
