;; cellCamera, libgem and cellMic with nothing plugged in: before and after their init, and what each writes

(in-package :sys.ps3.lv2)

(hle-reset)
(let ((cpu (make-cpu)) (cam (hle-module "cellCamera")) (gem (hle-module "libgem")) (mic (hle-module "cellMic"))
      (out #x00200000) (attr #x00200100))
  (flet ((ask (module name &rest args) (apply #'call cpu module (compute-nid name) args) (r3 cpu)))
    ;; the camera
    (check "camera: read before init" (ask cam "cellCameraReadEx" 0 out) cell_camera_error_not_init)
    (check "camera: attached before init" (ask cam "cellCameraIsAttached" 0) 0)
    ;; which check comes first differs from call to call
    (check "camera: before init, the parameters or the device first"
           (list (ask cam "cellCameraOpen" 0 0) (ask cam "cellCameraOpen" 0 out) (ask cam "cellCameraOpenEx" 0 0)
                 (ask cam "cellCameraOpenEx" 0 out) (ask cam "cellCameraStart" 1) (ask cam "cellCameraStart" 0)
                 (ask cam "cellCameraGetAttribute" 1 0 out 0))
           (list cell_camera_error_param cell_camera_error_not_init cell_camera_error_param
                 cell_camera_error_device_not_found cell_camera_error_param cell_camera_error_not_init
                 cell_camera_error_not_init))
    (check "camera: init, twice" (list (ask cam "cellCameraInit") (ask cam "cellCameraInit"))
           (list cell_ok cell_camera_error_already_init))
    (check "camera: a queue to hear of one" (ask cam "cellCameraSetNotifyEventQueue2" 1 2 3) cell_ok)
    (check "camera: attached, available, open, started"
           (mapcar (lambda (n) (ask cam n 0)) '("cellCameraIsAttached" "cellCameraIsAvailable" "cellCameraIsOpen"
                                                "cellCameraIsStarted"))
           '(0 0 0 0))
    (check "camera: its type, open" (list (ask cam "cellCameraGetType" 0 out) (ask cam "cellCameraOpenEx" 0 out))
           (list cell_camera_error_device_not_found cell_camera_error_device_not_found))
    (mem-write 32 out #x5A5A5A5A)
    (check "camera: read, buffer, start: none is open"
           (list (ask cam "cellCameraReadEx" 0 out) (ask cam "cellCameraGetBufferInfoEx" 0 out)
                 (ask cam "cellCameraStart" 0) (mem-read 32 out))
           (list cell_camera_error_not_open cell_camera_error_not_open cell_camera_error_not_open #x5A5A5A5A))
    (check "camera: a second one: its type, read, open, buffer"
           (list (ask cam "cellCameraGetType" 1 out) (ask cam "cellCameraReadEx" 1 out)
                 (ask cam "cellCameraOpen" 1 out) (ask cam "cellCameraGetBufferInfoEx" 1 out))
           (list cell_camera_error_device_not_found cell_camera_error_not_open cell_camera_error_param
                 cell_camera_error_param))
    (check "camera: end, twice" (list (ask cam "cellCameraEnd") (ask cam "cellCameraEnd"))
           (list cell_ok cell_camera_error_not_init))
    ;; the motion controller
    (check "gem: memory for 1, 4, 5" (list (ask gem "cellGemGetMemorySize" 1) (ask gem "cellGemGetMemorySize" 4)
                                           (ask gem "cellGemGetMemorySize" 5))
           (list #x120000 #x140000 cell_gem_error_invalid_parameter))
    (check "gem: info before init" (ask gem "cellGemGetInfo" out) cell_gem_error_uninitialized)
    (check "gem: init for none" (ask gem "cellGemInit" 0) cell_gem_error_invalid_parameter)
    (mem-write 32 attr 2) (mem-write 32 (+ attr 4) 2) (mem-write 32 (+ attr 8) 0) (mem-write 32 (+ attr 12) 0)
    (check "gem: init without SPURS" (ask gem "cellGemInit" attr) cell_gem_error_invalid_parameter)
    (mem-write 32 (+ attr 12) #x00210000)
    (check "gem: init for 2, twice" (list (ask gem "cellGemInit" attr) (ask gem "cellGemInit" attr))
           (list cell_ok cell_gem_error_already_initialized))
    (guest-fill out 44 #x5A)
    (check "gem: 2 asked for, none there"
           (list (ask gem "cellGemGetInfo" out) (loop for i below 11 collect (mem-read 32 (+ out (* 4 i)))))
           (list cell_ok '(2 0 0 0 0 0 0 0 0 0 #x5A5A5A5A)))
    (check "gem: the state of 1, of 2, with no place" (list (ask gem "cellGemGetState" 1 0 0 out)
                                                            (ask gem "cellGemGetState" 2 0 0 out)
                                                            (ask gem "cellGemGetState" 0 0 0 0))
           (list cell_gem_not_connected cell_gem_error_invalid_parameter cell_gem_error_invalid_parameter))
    (check "gem: the inertial state of one not there" (ask gem "cellGemGetInertialState" 0 0 0 out)
           cell_gem_error_invalid_parameter)
    (check "gem: finish with nothing begun" (ask gem "cellGemUpdateFinish") cell_gem_error_update_not_started)
    (check "gem: an update without a picture"
           (list (ask gem "cellGemUpdateStart" 0 0) (ask gem "cellGemUpdateStart" 0 0) (ask gem "cellGemUpdateFinish"))
           (list cell_gem_no_video cell_gem_error_update_not_finished cell_gem_no_video))
    (check "gem: an update with one, no camera's" (list (ask gem "cellGemUpdateStart" #x00220000 0)
                                                        (ask gem "cellGemUpdateFinish"))
           (list cell_gem_no_video cell_ok))
    (check "gem: an update with one not aligned" (list (ask gem "cellGemUpdateStart" #x00220010 0)
                                                       (ask gem "cellGemUpdateFinish"))
           (list cell_gem_error_invalid_alignment cell_ok))
    (check "gem: end, twice" (list (ask gem "cellGemEnd") (ask gem "cellGemEnd"))
           (list cell_ok cell_gem_error_uninitialized))
    ;; the microphone
    (check "mic: open before init" (ask mic "cellMicOpen" 0 48000) cell_micin_error_not_init)
    (check "mic: init, twice" (list (ask mic "cellMicInit") (ask mic "cellMicInit"))
           (list cell_ok cell_micin_error_already_init))
    (check "mic: attached, open" (list (ask mic "cellMicIsAttached" 0) (ask mic "cellMicIsOpen" 0)) '(0 0))
    (check "mic: open, start" (list (ask mic "cellMicOpenEx" 0 48000 1 48000 128 1) (ask mic "cellMicStart" 0))
           (list cell_micin_error_device_not_found cell_micin_error_device_not_found))
    (check "mic: end, twice" (list (ask mic "cellMicEnd") (ask mic "cellMicEnd"))
           (list cell_ok cell_micin_error_not_init))))
