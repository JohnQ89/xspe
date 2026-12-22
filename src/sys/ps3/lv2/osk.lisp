;;;; osk.lisp - cellOskDialog (exported by cellSysutil): the system's on-screen keyboard, without a screen.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A game asks the system for a line of text: it sets the keyboard up (panels, place, devices), loads it with a
;;;; message, a text to start from and the most characters it takes, hears by sysutil events that it is there
;;;; (LOADED) and that the user is done (FINISHED), and unloads it, which gives the result and the text (UNLOADED
;;;; once it is gone). There is no keyboard to draw here, so the user answers at once, as the message dialogs'
;;;; does (msgdlg.lisp): OK, with --swkbd-text's text, else the game's own, else the console's user name; the log
;;;; says each time that nobody typed it.
;;;;
;;;; The checks, their order, the one state of the keyboard, its events and the sizes are those of system software
;;;; 4.93's libsysutil.sprx and vsh.self ([PS3OSK]). Not here: the memory container's size, which the console wants
;;;; for its panels and this keyboard does not use; and the separate windows, a keyboard that stays open while the
;;;; game runs (cellOskDialogSetSeparateWindowOption, cellOskDialogGetInputText), which have no body.

(in-package :sys.ps3.lv2)

(defconstant cell_oskdialog_error_param #x8002B504)
(defconstant cell_sysutil_oskdialog_loaded #x0502)
(defconstant cell_sysutil_oskdialog_finished #x0503)
(defconstant cell_sysutil_oskdialog_unloaded #x0504)
(defconstant cell_oskdialog_input_field_result_ok 0)
(defconstant cell_oskdialog_string_size 512)          ; UTF-16 units, the most a game may ask for
(defconstant osk-given-max 2048)                      ; the bytes of --swkbd-text read: 512 units take 1536 at most
(defconstant osk-panels-none #xC0008800)              ; the bits that name no panel

(define-guest-struct osk-param (:pack 4) (allow-panels u32) (first-panel u32) (x u32) (y u32) (prohibit u32))
(define-guest-struct osk-field (:pack 4) (message u32) (init-text u32) (limit u32))
(define-guest-struct osk-return (:pack 4) (result u32) (num-chars s32) (string u32))

(declaim (type (unsigned-byte 8) *osk-loaded* *osk-both-panels*)
         (type (unsigned-byte 32) *osk-text* *osk-len*))
(defparameter *osk-loaded* 0)        ; 1 from the load to the unload; the user has answered by then
(defparameter *osk-both-panels* 0)   ; 1 once the game allowed both panels: an initial one may be named
(defparameter *osk-text* 0)          ; the answer's units, then --swkbd-text's bytes (allocated at the first load)
(defparameter *osk-len* 0)           ; its units

(defun osk-reset ()
  (setq *osk-loaded* 0 *osk-both-panels* 0 *osk-text* 0 *osk-len* 0))

(defun osk-post (status)
  "a sysutil event of the keyboard; one the full queue loses is said"
  (declare (type (unsigned-byte 64) status))
  (when (= (sysutil-post-event status 0) 0)
    (lib:say 0 "ps3: cellOskDialog: the sysutil event " (hex status 4) " is lost: the event queue is full"))
  nil)

(defun osk-units (ea most)
  "the UTF-16 units at EA before a 0, MOST at most"
  (declare (type (unsigned-byte 32) ea most))
  (let ((n 0))
    (declare (type (unsigned-byte 32) n))
    (loop while (and (< n most) (/= (mem-read 16 (+ ea (* 2 n))) 0)) do (setq n (+ n 1)))
    n))

(defun osk-answer (init most)
  "the user's answer into *OSK-TEXT* and *OSK-LEN*: --swkbd-text's text, else the game's at INIT, else the user
   name, cut to MOST units; what it was is said"
  (declare (type (unsigned-byte 32) init most))
  (let* ((bytes (+ *osk-text* (* 2 cell_oskdialog_string_size))) (given (lib:host-swkbd-text bytes osk-given-max))
         (all 0))
    (declare (type (unsigned-byte 32) bytes all) (type (signed-byte 32) given))
    (cond ((>= given 0)
           (when (> given osk-given-max)
             (lib:say 1 "osk: the --swkbd-text text is " (dec given) " bytes: the keyboard reads its first "
                      (udec osk-given-max)))
           (setq all (lib:utf8-units bytes (min (wrap 32 given) osk-given-max) *osk-text* cell_oskdialog_string_size 1))
           (lib:say 1 "osk: nobody typed: the on-screen keyboard answers the --swkbd-text text"))
          ((> (setq all (osk-units init cell_oskdialog_string_size)) 0)
           (guest-copy *osk-text* init (* 2 all))
           (lib:say 1 "osk: nobody typed: the on-screen keyboard answers the game's own text"))
          (t
           (guest-write-literal bytes "User")
           (setq all (lib:utf8-units bytes 4 *osk-text* cell_oskdialog_string_size 1))
           (lib:say 1 "osk: nobody typed: the on-screen keyboard answers the console's user name")))
    (setq *osk-len* (lib:utf16-cut *osk-text* all most 1))
    (when (> all most)
      (lib:say 1 "osk: that text is cut from " (udec all) " characters to the game's " (udec most))))
  nil)

(defhle "cellSysutil" "cellOskDialogLoadAsync" ((container u32) (param u32) (field u32))
  (declare (ignorable container))
  (when (or (= param 0) (= field 0)) (return-from hle cell_oskdialog_error_param))
  (let ((allow (guest-ref osk-param allow-panels param)) (first (guest-ref osk-param first-panel param))
        (limit (guest-ref osk-field limit field)))
    (cond
      ((or (= (guest-ref osk-field message field) 0) (= (guest-ref osk-field init-text field) 0)
           (> limit cell_oskdialog_string_size))
       cell_oskdialog_error_param)
      ;; an SDK before 2.70 has the flags it does not know dropped
      ((and (> *process-sdk-version* #x26FFFF) (logtest (guest-ref osk-param prohibit param) #xFFFFEFF4))
       cell_oskdialog_error_param)
      ;; the first panel, when it is among the allowed ones, is one panel
      ((and (logtest allow first) (or (logtest first (wrap 32 (- first 1))) (logtest first osk-panels-none)))
       cell_oskdialog_error_param)
      ((= *osk-loaded* 1) cell_sysutil_error_status)
      (t
       (when (= *osk-text* 0)
         (setq *osk-text* (hle-alloc (+ (* 2 cell_oskdialog_string_size) osk-given-max) 16)))
       (when (= *osk-text* 0) (return-from hle cell_sysutil_error_memory))
       (osk-answer (guest-ref osk-field init-text field) limit)
       (setq *osk-loaded* 1)
       (osk-post cell_sysutil_oskdialog_loaded)
       (osk-post cell_sysutil_oskdialog_finished)
       cell_ok))))

;; the result, and the text up to the characters the game has room for, with a 0 after them
(defhle "cellSysutil" "cellOskDialogUnloadAsync" ((out u32))
  (cond
    ((or (= out 0) (< (guest-ref osk-return num-chars out) 0)) cell_oskdialog_error_param)
    ((= *osk-loaded* 0) cell_sysutil_error_status)
    (t
     (let ((n (min *osk-len* (wrap 32 (guest-ref osk-return num-chars out))))
           (string (guest-ref osk-return string out)))
       (declare (type (unsigned-byte 32) n string))
       (guest-set osk-return result out cell_oskdialog_input_field_result_ok)
       (when (/= string 0)
         (guest-copy string *osk-text* (* 2 n))
         (mem-write 16 (+ string (* 2 n)) 0)))
     (setq *osk-loaded* 0 *osk-both-panels* 0)
     (osk-post cell_sysutil_oskdialog_unloaded)
     cell_ok)))

;; the user has answered by the time a game can abort it: nothing is left to end
(defhle "cellSysutil" "cellOskDialogAbort" ()
  (if (= *osk-loaded* 1) cell_ok cell_sysutil_error_status))

;; the keyboard's width and height by type (0 to 8, a window of the separate ones from 4), on a TV of 1080 lines,
;; of 720 and of less; a type past them is 0 by 0
(declaim (type (simple-array (unsigned-byte 16) (54)) *osk-size*))
(defparameter *osk-size*
  (make-array 54 :element-type '(unsigned-byte 16)
              :initial-contents '(648 502 518 402 356 276    648 536 518 429 356 302    936 502 749 402 515 276
                                  936 536 749 429 515 302    0 59 0 47 0 33             0 98 0 79 0 59
                                  648 395 518 316 356 217    936 395 750 316 515 217    208 286 165 225 115 157)))

(defhle "cellSysutil" "cellOskDialogGetSize" ((width u32) (height u32) (type u32))
  (if (or (= width 0) (= height 0))
      cell_oskdialog_error_param
      (let* ((lines (video-resolution-height *video-resolution-id*))
             (i (+ (* 6 (min type 8)) (cond ((> lines 1079) 0) ((> lines 719) 2) (t 4)))))
        (declare (type (unsigned-byte 32) lines i))
        (mem-write 16 width (if (> type 8) 0 (aref *osk-size* i)))
        (mem-write 16 height (if (> type 8) 0 (aref *osk-size* (+ i 1))))
        cell_ok)))

;;; ---- how it looks: kept by nobody, as nothing is drawn ----
(defhle "cellSysutil" "cellOskDialogSetLayoutMode" ((mode s32)) (declare (ignorable mode)) cell_ok)
(defhle "cellSysutil" "cellOskDialogAddSupportLanguage" ((languages u32)) (declare (ignorable languages)) cell_ok)
(defhle "cellSysutil" "cellOskDialogDisableDimmer" () cell_ok)
(defhle "cellSysutil" "cellOskDialogSetDeviceMask" ((mask u32))
  (if (> mask #xFF) cell_oskdialog_error_param cell_ok))
(defhle "cellSysutil" "cellOskDialogSetInitialInputDevice" ((device u32))
  (if (> device 1) cell_oskdialog_error_param cell_ok))
(defhle "cellSysutil" "cellOskDialogSetKeyLayoutOption" ((option u32))
  (cond ((or (= option 0) (> option 3)) cell_oskdialog_error_param)
        (t (when (= option 3) (setq *osk-both-panels* 1)) cell_ok)))
;; refused until the game allowed both panels (cellOskDialogSetKeyLayoutOption), and again after an unload
(defhle "cellSysutil" "cellOskDialogSetInitialKeyLayout" ((layout u32))
  (if (or (> layout 2) (= *osk-both-panels* 0)) cell_oskdialog_error_param cell_ok))

(defhle-todo "cellSysutil"
  "cellOskDialogLoadAsyncExt" "cellOskDialogSetSeparateWindowOption" "cellOskDialogGetInputText")
