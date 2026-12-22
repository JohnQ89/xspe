;;;; nodevice.lisp - cellCamera, libgem and cellMic with nothing plugged in.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; xspe models no camera, motion controller or microphone, and a game asks after them all the same, each frame at
;;;; times. Unanswered, a call says CELL_OK with nothing written: a camera was read, a controller has a state. The
;;;; libraries work here as on a console with none of the three: they initialize and end, nothing is attached, and
;;;; what needs the device says that it is not there. The codes, the order of the checks and which of them each
;;;; call makes are RPCS3's with its handlers off ([RPCS3] cellCamera.cpp, cellGem.cpp, cellMic.cpp; facts only),
;;;; but for cellMicIsAttached, which says 1 there and 0 here. The calls not listed say so in the log, as any
;;;; unknown import.

(in-package :sys.ps3.lv2)

(declaim (type (unsigned-byte 32) *camera-init* *mic-init* *gem-init* *gem-max* *gem-updating* *gem-frame*))
(defparameter *camera-init* 0)
(defparameter *mic-init* 0)
(defparameter *gem-init* 0)
(defparameter *gem-max* 0)           ; the controllers the game asked for at the init
(defparameter *gem-updating* 0)      ; between cellGemUpdateStart and cellGemUpdateFinish
(defparameter *gem-frame* 0)         ; the picture given to the first

(defun nodevice-reset ()
  (setq *camera-init* 0 *mic-init* 0 *gem-init* 0 *gem-max* 0 *gem-updating* 0 *gem-frame* 0)
  nil)

;;; ---- cellCamera -----------------------------------------------------------------------------

(defconstant cell_camera_error_already_init #x80140801)
(defconstant cell_camera_error_not_init #x80140803)
(defconstant cell_camera_error_param #x80140804)
(defconstant cell_camera_error_not_open #x80140806)
(defconstant cell_camera_error_device_not_found #x80140807)

(defhle "cellCamera" "cellCameraInit" ()
  (cond ((= *camera-init* 1) cell_camera_error_already_init)
        (t (setq *camera-init* 1) cell_ok)))

(defhle "cellCamera" "cellCameraEnd" ()
  (cond ((= *camera-init* 0) cell_camera_error_not_init)
        (t (setq *camera-init* 0) cell_ok)))

(defmacro define-camera-calls (checks answer &rest calls)
  "each of CALLS, a function of cellCamera and its parameters after the device's number: ANSWER, once CHECKS hold in
   their order: :init the library is initialized, :dev the device is number 0, :info the parameter INFO is given"
  `(progn ,@(loop for (name . params) in calls
                  collect `(defhle "cellCamera" ,name ((dev s32) ,@(loop for p in params collect (list p 'u32)))
                             (progn dev ,@params
                                    (cond ,@(loop for c in checks
                                                  collect (ecase c
                                                            (:init '((= *camera-init* 0) cell_camera_error_not_init))
                                                            (:dev '((/= dev 0) cell_camera_error_param))
                                                            (:info '((= info 0) cell_camera_error_param))))
                                          (t ,answer)))))))

;; what the picture's parameters are is not looked at: Open refuses some of them before it says this
(define-camera-calls (:info :init :dev) cell_camera_error_device_not_found ("cellCameraOpen" info))
(define-camera-calls (:info) cell_camera_error_device_not_found ("cellCameraOpenEx" info))
(define-camera-calls (:init) cell_camera_error_device_not_found
  ("cellCameraGetType" type) ("cellCameraGetBufferSize" info))
(define-camera-calls (:dev :init) cell_camera_error_not_open
  ("cellCameraClose") ("cellCameraReset") ("cellCameraStart") ("cellCameraStop"))
(define-camera-calls (:init :dev) cell_camera_error_not_open
  ("cellCameraGetAttribute" attribute arg1 arg2) ("cellCameraSetAttribute" attribute arg1 arg2)
  ("cellCameraReadComplete" buffer arg2) ("cellCameraGetBufferInfo" info) ("cellCameraGetBufferInfoEx" info))
(define-camera-calls (:init) cell_camera_error_not_open
  ("cellCameraRead" frame bytes) ("cellCameraReadEx" read))

(defmacro define-no-device-questions (module &rest names)
  "is it attached, open, started: no, whatever the device's number"
  `(progn ,@(loop for name in names collect `(defhle ,module ,name ((dev s32)) (progn dev 0)))))

(define-no-device-questions "cellCamera"
  "cellCameraIsAttached" "cellCameraIsAvailable" "cellCameraIsOpen" "cellCameraIsStarted")

;; a queue that would hear of a camera plugged in or out: none ever is
(defhle "cellCamera" "cellCameraSetNotifyEventQueue" ((key u64))
  (progn key (if (= *camera-init* 0) cell_camera_error_not_init cell_ok)))
(defhle "cellCamera" "cellCameraSetNotifyEventQueue2" ((key u64) (source u64) (flag u64))
  (progn key source flag (if (= *camera-init* 0) cell_camera_error_not_init cell_ok)))
(defhle "cellCamera" "cellCameraRemoveNotifyEventQueue" ((key u64))
  (progn key (if (= *camera-init* 0) cell_camera_error_not_init cell_ok)))
(defhle "cellCamera" "cellCameraRemoveNotifyEventQueue2" ((key u64))
  (progn key (if (= *camera-init* 0) cell_camera_error_not_init cell_ok)))

;;; ---- libgem: the motion controller ------------------------------------------------------------

(defconstant cell_gem_error_already_initialized #x80121802)
(defconstant cell_gem_error_uninitialized #x80121803)
(defconstant cell_gem_error_invalid_parameter #x80121804)
(defconstant cell_gem_error_invalid_alignment #x80121805)
(defconstant cell_gem_error_update_not_finished #x80121806)
(defconstant cell_gem_error_update_not_started #x80121807)
(defconstant cell_gem_not_connected 1)
(defconstant cell_gem_no_video 6)
(defconstant cell_gem_max_num 4)

(define-guest-struct gem-attribute (:pack 4) (version u32) (max-connect u32) (memory u32) (spurs u32))

(defhle "libgem" "cellGemGetMemorySize" ((max s32))
  (cond ((or (<= max 0) (> max cell_gem_max_num)) cell_gem_error_invalid_parameter)
        ((<= max 2) #x120000)
        (t #x140000)))

;; the memory the library would take, the game's or its own, is not used
(defhle "libgem" "cellGemInit" ((attribute u32))
  (cond ((or (= attribute 0) (= (guest-ref gem-attribute spurs attribute) 0)
             (= (guest-ref gem-attribute max-connect attribute) 0)
             (> (guest-ref gem-attribute max-connect attribute) cell_gem_max_num))
         cell_gem_error_invalid_parameter)
        ((= *gem-init* 1) cell_gem_error_already_initialized)
        (t (setq *gem-init* 1 *gem-updating* 0 *gem-frame* 0
                 *gem-max* (guest-ref gem-attribute max-connect attribute))
           cell_ok)))

(defhle "libgem" "cellGemEnd" ()
  (cond ((= *gem-init* 0) cell_gem_error_uninitialized)
        (t (setq *gem-init* 0) cell_ok)))

;; CellGemInfo: the most, how many are there, and the status (0: disconnected) and the port of each of the four
(defhle "libgem" "cellGemGetInfo" ((info u32))
  (cond ((= *gem-init* 0) cell_gem_error_uninitialized)
        ((= info 0) cell_gem_error_invalid_parameter)
        (t (guest-fill info 40 0)
           (mem-write 32 info *gem-max*)
           cell_ok)))

(defhle "libgem" "cellGemGetState" ((num u32) (flag u32) (time u64) (state u32))
  (progn time
         (cond ((= *gem-init* 0) cell_gem_error_uninitialized)
               ((or (>= num *gem-max*) (> flag 2) (= state 0)) cell_gem_error_invalid_parameter)
               (t cell_gem_not_connected))))

;; a controller that is not there is a wrong parameter to this one
(defhle "libgem" "cellGemGetInertialState" ((num u32) (flag u32) (time u64) (state u32))
  (progn num flag time state
         (if (= *gem-init* 0) cell_gem_error_uninitialized cell_gem_error_invalid_parameter)))

(defhle "libgem" "cellGemUpdateStart" ((frame u32) (time u64))
  (progn time
         (cond ((= *gem-init* 0) cell_gem_error_uninitialized)
               ((= *gem-updating* 1) cell_gem_error_update_not_finished)
               (t (setq *gem-updating* 1)
                  ;; a picture is a camera's, and there is none, whatever the address
                  (cond ((logtest frame 127) cell_gem_error_invalid_alignment)
                        (t (setq *gem-frame* frame) cell_gem_no_video))))))

(defhle "libgem" "cellGemUpdateFinish" ()
  (cond ((= *gem-init* 0) cell_gem_error_uninitialized)
        ((= *gem-updating* 0) cell_gem_error_update_not_started)
        (t (setq *gem-updating* 0)
           (if (= *gem-frame* 0) cell_gem_no_video cell_ok))))

;;; ---- cellMic --------------------------------------------------------------------------------

(defconstant cell_micin_error_already_init #x80140101)
(defconstant cell_micin_error_not_init #x80140103)
(defconstant cell_micin_error_device_not_found #x8014010E)

(defhle "cellMic" "cellMicInit" ()
  (cond ((= *mic-init* 1) cell_micin_error_already_init)
        (t (setq *mic-init* 1) cell_ok)))

(defhle "cellMic" "cellMicEnd" ()
  (cond ((= *mic-init* 0) cell_micin_error_not_init)
        (t (setq *mic-init* 0) cell_ok)))

(define-no-device-questions "cellMic" "cellMicIsAttached" "cellMicIsOpen")

(defmacro define-mic-calls (&rest calls)
  "each of CALLS, a function of cellMic and its parameters after the device's number: the device is not there"
  `(progn ,@(loop for (name . params) in calls
                  collect `(defhle "cellMic" ,name ((dev s32) ,@(loop for p in params collect (list p 'u32)))
                             (progn dev ,@params
                                    (if (= *mic-init* 0)
                                        cell_micin_error_not_init
                                        cell_micin_error_device_not_found))))))

(define-mic-calls
  ("cellMicOpen" rate) ("cellMicOpenRaw" rate channels) ("cellMicOpenEx" raw-rate channels rate buffer-ms type)
  ("cellMicStart") ("cellMicStop") ("cellMicClose") ("cellMicReset"))
