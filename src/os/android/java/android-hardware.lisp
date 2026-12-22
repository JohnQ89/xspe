;;;; android-hardware.lisp - Java classes of android-hardware, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/hardware/Camera;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/hardware/Camera.java")
  (:field "ACTION_NEW_PICTURE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.action.NEW_PICTURE"))
  (:field "ACTION_NEW_VIDEO" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.action.NEW_VIDEO"))
  (:field "CAMERA_ERROR_UNKNOWN" "I" (:public :static :final) 1)
  (:field "CAMERA_ERROR_EVICTED" "I" (:public :static :final) 2)
  (:field "CAMERA_ERROR_SERVER_DIED" "I" (:public :static :final) 100)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getNumberOfCameras" "()I" () (:public :static) (java-return 0))
  (:method "getCameraInfo" "(ILandroid/hardware/Camera$CameraInfo;)V" (camera-id camera-info)
      (:public :static)
    (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                 (java-string "Unknown camera ID " ("I" camera-id)))))
  (:method "open" "(I)Landroid/hardware/Camera;" (camera-id) (:public :static)
    (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Fail to connect to camera service"))))
  (:method "open" "()Landroid/hardware/Camera;" () (:public :static) (java-return 0))
  (:method "release" "()V" () (:public :final))
  (:method "setPreviewDisplay" "(Landroid/view/SurfaceHolder;)V" (holder) (:public :final))
  (:method "startPreview" "()V" () (:public :final))
  (:method "stopPreview" "()V" () (:public :final))
  (:method "setOneShotPreviewCallback" "(Landroid/hardware/Camera$PreviewCallback;)V" (cb) (:public :final))
  (:method "setPreviewCallback" "(Landroid/hardware/Camera$PreviewCallback;)V" (cb) (:public :final))
  (:method "autoFocus" "(Landroid/hardware/Camera$AutoFocusCallback;)V" (cb) (:public :final))
  (:method "cancelAutoFocus" "()V" () (:public :final))
  (:method "setDisplayOrientation" "(I)V" (degrees) (:public :final))
  (:method "setParameters" "(Landroid/hardware/Camera$Parameters;)V" (params) (:public))
  (:method "getParameters" "()Landroid/hardware/Camera$Parameters;" () (:public)
    (java-return (java-new "Landroid/hardware/Camera$Parameters;" "(Landroid/hardware/Camera;)V" this))))
(java-class "Landroid/hardware/Camera$AutoFocusCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/hardware/Camera.java" :outer "Landroid/hardware/Camera;")
  (:method "onAutoFocus" "(ZLandroid/hardware/Camera;)V" (success camera) (:public :abstract)))
(java-class "Landroid/hardware/Camera$PreviewCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/hardware/Camera.java" :outer "Landroid/hardware/Camera;")
  (:method "onPreviewFrame" "([BLandroid/hardware/Camera;)V" (data camera) (:public :abstract)))
(java-class "Landroid/hardware/Camera$CameraInfo;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/hardware/Camera.java"
    :outer "Landroid/hardware/Camera;")
  (:field "CAMERA_FACING_BACK" "I" (:public :static :final) 0)
  (:field "CAMERA_FACING_FRONT" "I" (:public :static :final) 1)
  (:field "facing" "I" (:public))
  (:field "orientation" "I" (:public))
  (:field "canDisableShutterSound" "Z" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/hardware/Camera$Parameters;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/hardware/Camera.java"
    :outer "Landroid/hardware/Camera;")
  (:field "this$0" "Landroid/hardware/Camera;" (:final :synthetic))
  (:field "FLASH_MODE_OFF" "Ljava/lang/String;" (:public :static :final) (dex-const-string "off"))
  (:field "FLASH_MODE_AUTO" "Ljava/lang/String;" (:public :static :final) (dex-const-string "auto"))
  (:field "FLASH_MODE_ON" "Ljava/lang/String;" (:public :static :final) (dex-const-string "on"))
  (:field "FLASH_MODE_RED_EYE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "red-eye"))
  (:field "FLASH_MODE_TORCH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "torch"))
  (:field "FOCUS_MODE_AUTO" "Ljava/lang/String;" (:public :static :final) (dex-const-string "auto"))
  (:field "FOCUS_MODE_INFINITY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "infinity"))
  (:field "FOCUS_MODE_MACRO" "Ljava/lang/String;" (:public :static :final) (dex-const-string "macro"))
  (:field "FOCUS_MODE_FIXED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "fixed"))
  (:field "FOCUS_MODE_EDOF" "Ljava/lang/String;" (:public :static :final) (dex-const-string "edof"))
  (:field "FOCUS_MODE_CONTINUOUS_VIDEO" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "continuous-video"))
  (:field "FOCUS_MODE_CONTINUOUS_PICTURE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "continuous-picture"))
  (:field "map" "Ljava/util/LinkedHashMap;" (:private :final))
  (:method "<init>" "(Landroid/hardware/Camera;)V" (%outer) (:private :constructor)
    (java-set-field "this$0" "Landroid/hardware/Camera;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "map" "Ljava/util/LinkedHashMap;" (java-new "Ljava/util/LinkedHashMap;" "()V")))
  (:method "flatten" "()Ljava/lang/String;" () (:public)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (java-for-each (e "Ljava/util/Set;"
                       (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                         "Ljava/util/LinkedHashMap;" "entrySet" "()Ljava/util/Set;")
                       :as "Ljava/util/Map$Entry;")
        (when (dex-if-gtz (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "length" "()I"))
          (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 59))
        (dex-invoke-virtual
          (dex-invoke-virtual
            (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
              (dex-check-cast "Ljava/lang/String;"
                (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;")))
            "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 61)
          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
          (dex-check-cast "Ljava/lang/String;"
            (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue" "()Ljava/lang/Object;"))))
      (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
  (:method "unflatten" "(Ljava/lang/String;)V" (flattened) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "clear"
      "()V")
    (java-for-each (kv "[Ljava/lang/String;"
                     (dex-invoke-virtual flattened "Ljava/lang/String;" "split"
                       "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string ";")))
      (let ((i (dex-invoke-virtual kv "Ljava/lang/String;" "indexOf" "(I)I" 61)))
        (when (dex-if-gtz i)
          (dex-check-cast "Ljava/lang/String;"
            (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;"
              "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
              (dex-invoke-virtual kv "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0 i)
              (dex-invoke-virtual kv "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                (dex-add-int i 1))))))))
  (:method "remove" "(Ljava/lang/String;)V" (key) (:public)
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "remove"
        "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
  (:method "set" "(Ljava/lang/String;Ljava/lang/String;)V" (key value) (:public)
    (when (or
            (or
              (dex-if-ne (dex-invoke-virtual key "Ljava/lang/String;" "indexOf" "(I)I" 61) -1)
              (dex-if-ne (dex-invoke-virtual key "Ljava/lang/String;" "indexOf" "(I)I" 59) -1))
            (dex-if-ne (dex-invoke-virtual key "Ljava/lang/String;" "indexOf" "(I)I" 0) -1))
      (java-return))
    (when (or
            (or
              (dex-if-ne (dex-invoke-virtual value "Ljava/lang/String;" "indexOf" "(I)I" 61) -1)
              (dex-if-ne (dex-invoke-virtual value "Ljava/lang/String;" "indexOf" "(I)I" 59) -1))
            (dex-if-ne (dex-invoke-virtual value "Ljava/lang/String;" "indexOf" "(I)I" 0) -1))
      (java-return))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value)))
  (:method "set" "(Ljava/lang/String;I)V" (key value) (:public)
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
        (dex-invoke-static "Ljava/lang/Integer;" "toString" "(I)Ljava/lang/String;" value))))
  (:method "get" "(Ljava/lang/String;)Ljava/lang/String;" (key) (:public)
    (java-return (dex-check-cast "Ljava/lang/String;"
                   (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                     "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" key))))
  (:method "getInt" "(Ljava/lang/String;)I" (key) (:public)
    (java-return (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                   (dex-check-cast "Ljava/lang/String;"
                     (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                       "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" key)))))
  (:method "setPreviewSize" "(II)V" (width height) (:public)
    (dex-invoke-virtual this :self "set" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "preview-size") (java-string ("I" width) "x" ("I" height))))
  (:method "getFlashMode" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual this :self "get" "(Ljava/lang/String;)Ljava/lang/String;"
                   (dex-const-string "flash-mode"))))
  (:method "setFlashMode" "(Ljava/lang/String;)V" (value) (:public)
    (if (dex-if-nez value)
      (dex-invoke-virtual this :self "set" "(Ljava/lang/String;Ljava/lang/String;)V"
        (dex-const-string "flash-mode") value)
      (dex-invoke-virtual this :self "remove" "(Ljava/lang/String;)V" (dex-const-string "flash-mode"))))
  (:method "getFocusMode" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual this :self "get" "(Ljava/lang/String;)Ljava/lang/String;"
                   (dex-const-string "focus-mode"))))
  (:method "setFocusMode" "(Ljava/lang/String;)V" (value) (:public)
    (if (dex-if-nez value)
      (dex-invoke-virtual this :self "set" "(Ljava/lang/String;Ljava/lang/String;)V"
        (dex-const-string "focus-mode") value)
      (dex-invoke-virtual this :self "remove" "(Ljava/lang/String;)V" (dex-const-string "focus-mode"))))
  (:method "getSupportedFlashModes" "()Ljava/util/List;" () (:public) (java-return 0))
  (:method "getSupportedFocusModes" "()Ljava/util/List;" () (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "()V"))))
(java-class "Landroid/hardware/ConsumerIrManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/hardware/ConsumerIrManager.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "hasIrEmitter" "()Z" () (:public) (java-return 0))
  (:method "transmit" "(I[I)V" (carrier-frequency pattern) (:public))
  (:method "getCarrierFrequencies" "()[Landroid/hardware/ConsumerIrManager$CarrierFrequencyRange;" ()
      (:public)
    (java-return 0)))
(java-class "Landroid/hardware/ConsumerIrManager$CarrierFrequencyRange;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/hardware/ConsumerIrManager.java"
    :outer "Landroid/hardware/ConsumerIrManager;")
  (:field "this$0" "Landroid/hardware/ConsumerIrManager;" (:final :synthetic))
  (:field "min" "I" (:private :final))
  (:field "max" "I" (:private :final))
  (:method "<init>" "(Landroid/hardware/ConsumerIrManager;II)V" (%outer min max) (:public :constructor)
    (java-set-field "this$0" "Landroid/hardware/ConsumerIrManager;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "min" "I" min)
    (java-set-field "max" "I" max))
  (:method "getMinFrequency" "()I" () (:public) (java-return (java-field "min" "I")))
  (:method "getMaxFrequency" "()I" () (:public) (java-return (java-field "max" "I"))))
(java-class "Landroid/hardware/HardwareBuffer;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;" "Ljava/lang/AutoCloseable;")
    :access (:public :final) :source "android/hardware/HardwareBuffer.java")
  (:field "RGBA_8888" "I" (:public :static :final) 1)
  (:field "RGBX_8888" "I" (:public :static :final) 2)
  (:field "RGB_888" "I" (:public :static :final) 3)
  (:field "RGB_565" "I" (:public :static :final) 4)
  (:field "RGBA_FP16" "I" (:public :static :final) 22)
  (:field "RGBA_1010102" "I" (:public :static :final) 43)
  (:field "BLOB" "I" (:public :static :final) 33)
  (:field "YCBCR_420_888" "I" (:public :static :final) 35)
  (:field "D_16" "I" (:public :static :final) 48)
  (:field "D_24" "I" (:public :static :final) 49)
  (:field "DS_24UI8" "I" (:public :static :final) 50)
  (:field "D_FP32" "I" (:public :static :final) 51)
  (:field "DS_FP32UI8" "I" (:public :static :final) 52)
  (:field "S_UI8" "I" (:public :static :final) 53)
  (:field "R_8" "I" (:public :static :final) 56)
  (:field "USAGE_CPU_READ_RARELY" "J" (:public :static :final) 2)
  (:field "USAGE_CPU_READ_OFTEN" "J" (:public :static :final) 3)
  (:field "USAGE_CPU_WRITE_RARELY" "J" (:public :static :final) 32)
  (:field "USAGE_CPU_WRITE_OFTEN" "J" (:public :static :final) 48)
  (:field "USAGE_GPU_SAMPLED_IMAGE" "J" (:public :static :final) 256)
  (:field "USAGE_GPU_COLOR_OUTPUT" "J" (:public :static :final) 512)
  (:field "USAGE_PROTECTED_CONTENT" "J" (:public :static :final) 16384)
  (:field "USAGE_VIDEO_ENCODE" "J" (:public :static :final) 65536)
  (:field "USAGE_GPU_DATA_BUFFER" "J" (:public :static :final) 16777216)
  (:field "width" "I" (:private :final))
  (:field "height" "I" (:private :final))
  (:field "format" "I" (:private :final))
  (:field "layers" "I" (:private :final))
  (:field "usage" "J" (:private :final))
  (:field "closed" "Z" (:private))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(IIIIJ)V" (width height format layers usage) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "width" "I" width)
    (java-set-field "height" "I" height)
    (java-set-field "format" "I" format)
    (java-set-field "layers" "I" layers)
    (java-set-field "usage" "J" usage))
  (:method "check" "()V" () (:private)
    (when (dex-if-nez (java-field "closed" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string
                     "This HardwareBuffer has been closed and its dimensions cannot be obtained.")))))
  (:method "getWidth" "()I" () (:public)
    (dex-invoke-direct this :self "check" "()V")
    (java-return (java-field "width" "I")))
  (:method "getHeight" "()I" () (:public)
    (dex-invoke-direct this :self "check" "()V")
    (java-return (java-field "height" "I")))
  (:method "getFormat" "()I" () (:public)
    (dex-invoke-direct this :self "check" "()V")
    (java-return (java-field "format" "I")))
  (:method "getLayers" "()I" () (:public)
    (dex-invoke-direct this :self "check" "()V")
    (java-return (java-field "layers" "I")))
  (:method "getUsage" "()J" () (:public)
    (dex-invoke-direct this :self "check" "()V")
    (java-return (java-field "usage" "J")))
  (:method "isClosed" "()Z" () (:public) (java-return (java-field "closed" "Z")))
  (:method "close" "()V" () (:public) (java-set-field "closed" "Z" 1))
  (:method "describeContents" "()I" () (:public)
    (java-return (dex-sget "Landroid/os/Parcelable;" "CONTENTS_FILE_DESCRIPTOR" "I")))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/hardware/HardwareBuffer$1;" "()V"))))
(java-class "Landroid/hardware/HardwareBuffer$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/hardware/HardwareBuffer.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/hardware/HardwareBuffer;" (in) (:public)
    (java-return (dex-check-cast "Landroid/hardware/HardwareBuffer;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/hardware/HardwareBuffer;" (size) (:public)
    (java-return (dex-new-array "[Landroid/hardware/HardwareBuffer;" size))))
(java-class "Landroid/hardware/Sensor;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/hardware/Sensor.java")
  (:field "TYPE_ACCELEROMETER" "I" (:public :static :final) 1)
  (:field "TYPE_MAGNETIC_FIELD" "I" (:public :static :final) 2)
  (:field "TYPE_ORIENTATION" "I" (:public :static :final) 3)
  (:field "TYPE_GYROSCOPE" "I" (:public :static :final) 4)
  (:field "TYPE_LIGHT" "I" (:public :static :final) 5)
  (:field "TYPE_PRESSURE" "I" (:public :static :final) 6)
  (:field "TYPE_PROXIMITY" "I" (:public :static :final) 8)
  (:field "TYPE_GRAVITY" "I" (:public :static :final) 9)
  (:field "TYPE_LINEAR_ACCELERATION" "I" (:public :static :final) 10)
  (:field "TYPE_ROTATION_VECTOR" "I" (:public :static :final) 11)
  (:field "TYPE_RELATIVE_HUMIDITY" "I" (:public :static :final) 12)
  (:field "TYPE_AMBIENT_TEMPERATURE" "I" (:public :static :final) 13)
  (:field "TYPE_MAGNETIC_FIELD_UNCALIBRATED" "I" (:public :static :final) 14)
  (:field "TYPE_GAME_ROTATION_VECTOR" "I" (:public :static :final) 15)
  (:field "TYPE_GYROSCOPE_UNCALIBRATED" "I" (:public :static :final) 16)
  (:field "TYPE_SIGNIFICANT_MOTION" "I" (:public :static :final) 17)
  (:field "TYPE_STEP_DETECTOR" "I" (:public :static :final) 18)
  (:field "TYPE_STEP_COUNTER" "I" (:public :static :final) 19)
  (:field "TYPE_GEOMAGNETIC_ROTATION_VECTOR" "I" (:public :static :final) 20)
  (:field "TYPE_ALL" "I" (:public :static :final) -1)
  (:field "type" "I" (:private :final))
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "vendor" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(ILjava/lang/String;Ljava/lang/String;)V" (type name vendor) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "type" "I" type)
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-set-field "vendor" "Ljava/lang/String;" vendor))
  (:method "getType" "()I" () (:public) (java-return (java-field "type" "I")))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "getVendor" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "vendor" "Ljava/lang/String;")))
  (:method "getVersion" "()I" () (:public) (java-return 1))
  (:method "getMaximumRange" "()F" () (:public) (java-return (dex-int-to-float 0)))
  (:method "getResolution" "()F" () (:public) (java-return (dex-int-to-float 0)))
  (:method "getPower" "()F" () (:public) (java-return (dex-int-to-float 0)))
  (:method "getMinDelay" "()I" () (:public) (java-return 0)))
(java-class "Landroid/hardware/SensorEvent;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/hardware/SensorEvent.java")
  (:field "values" "[F" (:public :final))
  (:field "sensor" "Landroid/hardware/Sensor;" (:public))
  (:field "accuracy" "I" (:public))
  (:field "timestamp" "J" (:public))
  (:method "<init>" "(I)V" (value-size) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "values" "[F" (dex-new-array "[F" value-size))))
(java-class "Landroid/hardware/SensorEventListener;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/hardware/SensorEventListener.java")
  (:method "onSensorChanged" "(Landroid/hardware/SensorEvent;)V" (event) (:public :abstract))
  (:method "onAccuracyChanged" "(Landroid/hardware/Sensor;I)V" (sensor accuracy) (:public :abstract)))
(java-class "Landroid/hardware/SensorManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/hardware/SensorManager.java")
  (:field "GRAVITY_EARTH" "F" (:public :static :final) (dex-const-float #x411CE80A))
  (:field "STANDARD_GRAVITY" "F" (:public :static :final) (dex-const-float #x411CE80A))
  (:field "SENSOR_DELAY_FASTEST" "I" (:public :static :final) 0)
  (:field "SENSOR_DELAY_GAME" "I" (:public :static :final) 1)
  (:field "SENSOR_DELAY_UI" "I" (:public :static :final) 2)
  (:field "SENSOR_DELAY_NORMAL" "I" (:public :static :final) 3)
  (:field "SENSOR_STATUS_NO_CONTACT" "I" (:public :static :final) -1)
  (:field "SENSOR_STATUS_UNRELIABLE" "I" (:public :static :final) 0)
  (:field "SENSOR_STATUS_ACCURACY_LOW" "I" (:public :static :final) 1)
  (:field "SENSOR_STATUS_ACCURACY_MEDIUM" "I" (:public :static :final) 2)
  (:field "SENSOR_STATUS_ACCURACY_HIGH" "I" (:public :static :final) 3)
  (:field "AXIS_X" "I" (:public :static :final) 1)
  (:field "AXIS_Y" "I" (:public :static :final) 2)
  (:field "AXIS_Z" "I" (:public :static :final) 3)
  (:field "AXIS_MINUS_X" "I" (:public :static :final) 129)
  (:field "AXIS_MINUS_Y" "I" (:public :static :final) 130)
  (:field "AXIS_MINUS_Z" "I" (:public :static :final) 131)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getSensorList" "(I)Ljava/util/List;" (type) (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "getDefaultSensor" "(I)Landroid/hardware/Sensor;" (type) (:public) (java-return 0))
  (:method "getDefaultSensor" "(IZ)Landroid/hardware/Sensor;" (type wake-up) (:public) (java-return 0))
  (:method "registerListener" "(Landroid/hardware/SensorEventListener;Landroid/hardware/Sensor;I)Z"
      (listener sensor sampling-period-us) (:public)
    (java-return 0))
  (:method "registerListener" "(Landroid/hardware/SensorEventListener;Landroid/hardware/Sensor;II)Z"
      (listener sensor sampling-period-us max-report-latency-us) (:public)
    (java-return 0))
  (:method "registerListener"
      "(Landroid/hardware/SensorEventListener;Landroid/hardware/Sensor;ILandroid/os/Handler;)Z"
      (listener sensor sampling-period-us handler) (:public)
    (java-return 0))
  (:method "registerListener"
      "(Landroid/hardware/SensorEventListener;Landroid/hardware/Sensor;IILandroid/os/Handler;)Z"
      (listener sensor sampling-period-us max-report-latency-us handler) (:public)
    (java-return 0))
  (:method "unregisterListener" "(Landroid/hardware/SensorEventListener;)V" (listener) (:public))
  (:method "unregisterListener" "(Landroid/hardware/SensorEventListener;Landroid/hardware/Sensor;)V"
      (listener sensor) (:public))
  (:method "getRotationMatrix" "([F[F[F[F)Z" (r i gravity geomagnetic) (:public :static)
    (let ((ax (dex-aget gravity 0)))
      (let ((ay (dex-aget gravity 1)))
        (let ((az (dex-aget gravity 2)))
          (let ((normsq-a (dex-add-float (dex-add-float (dex-mul-float ax ax) (dex-mul-float ay ay))
                            (dex-mul-float az az))))
            (let ((free-fall (dex-div-float
                               (dex-mul-float (dex-sget :self "GRAVITY_EARTH" "F")
                                 (dex-sget :self "GRAVITY_EARTH" "F")) (dex-const-float #x42C80000))))
              (when (dex-if-ltz (dex-cmpg-float normsq-a free-fall)) (java-return 0))
              (let ((ex (dex-aget geomagnetic 0)))
                (let ((ey (dex-aget geomagnetic 1)))
                  (let ((ez (dex-aget geomagnetic 2)))
                    (let ((hx (dex-sub-float (dex-mul-float ey az) (dex-mul-float ez ay))))
                      (let ((hy (dex-sub-float (dex-mul-float ez ax) (dex-mul-float ex az))))
                        (let ((hz (dex-sub-float (dex-mul-float ex ay) (dex-mul-float ey ax))))
                          (let ((norm-h (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "sqrt"
                                                               "(D)D" (dex-float-to-double (dex-add-float
                                                                                             (dex-add-float
                                                                                               (dex-mul-float
                                                                                                 hx hx) (dex-mul-float
                                                                                                          hy
                                                                                                          hy)) (dex-mul-float
                                                                                                                 hz
                                                                                                                 hz)))))))
                            (when (dex-if-ltz (dex-cmpg-float norm-h (dex-const-float #x3DCCCCCD)))
                              (java-return 0))
                            (let ((inv-h (dex-div-float (dex-const-float #x3F800000) norm-h)))
                              (setq hx (dex-mul-float hx inv-h))
                              (setq hy (dex-mul-float hy inv-h))
                              (setq hz (dex-mul-float hz inv-h))
                              (let ((inv-a (dex-div-float (dex-const-float #x3F800000)
                                             (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "sqrt"
                                                                    "(D)D" (dex-float-to-double normsq-a))))))
                                (setq ax (dex-mul-float ax inv-a))
                                (setq ay (dex-mul-float ay inv-a))
                                (setq az (dex-mul-float az inv-a))
                                (let ((mx (dex-sub-float (dex-mul-float ay hz) (dex-mul-float az hy))))
                                  (let ((my (dex-sub-float (dex-mul-float az hx) (dex-mul-float ax hz))))
                                    (let ((mz (dex-sub-float (dex-mul-float ax hy) (dex-mul-float ay hx))))
                                      (if (and (dex-if-nez r) (dex-if-eq (dex-array-length r) 9))
                                        (progn
                                          (let* ((%array-1 r) (%index-2 0)) (dex-aput %array-1 %index-2 hx))
                                          (let* ((%array-3 r) (%index-4 1)) (dex-aput %array-3 %index-4 hy))
                                          (let* ((%array-5 r) (%index-6 2)) (dex-aput %array-5 %index-6 hz))
                                          (let* ((%array-7 r) (%index-8 3)) (dex-aput %array-7 %index-8 mx))
                                          (let* ((%array-9 r) (%index-10 4)) (dex-aput %array-9 %index-10 my))
                                          (let* ((%array-11 r) (%index-12 5))
                                            (dex-aput %array-11 %index-12 mz))
                                          (let* ((%array-13 r) (%index-14 6))
                                            (dex-aput %array-13 %index-14 ax))
                                          (let* ((%array-15 r) (%index-16 7))
                                            (dex-aput %array-15 %index-16 ay))
                                          (let* ((%array-17 r) (%index-18 8))
                                            (dex-aput %array-17 %index-18 az)))
                                        (when (and (dex-if-nez r) (dex-if-eq (dex-array-length r) 16))
                                          (progn
                                            (let* ((%array-19 r) (%index-20 0))
                                              (dex-aput %array-19 %index-20 hx))
                                            (let* ((%array-21 r) (%index-22 1))
                                              (dex-aput %array-21 %index-22 hy))
                                            (let* ((%array-23 r) (%index-24 2))
                                              (dex-aput %array-23 %index-24 hz))
                                            (let* ((%array-25 r) (%index-26 3))
                                              (dex-aput %array-25 %index-26 (dex-int-to-float 0)))
                                            (let* ((%array-27 r) (%index-28 4))
                                              (dex-aput %array-27 %index-28 mx))
                                            (let* ((%array-29 r) (%index-30 5))
                                              (dex-aput %array-29 %index-30 my))
                                            (let* ((%array-31 r) (%index-32 6))
                                              (dex-aput %array-31 %index-32 mz))
                                            (let* ((%array-33 r) (%index-34 7))
                                              (dex-aput %array-33 %index-34 (dex-int-to-float 0)))
                                            (let* ((%array-35 r) (%index-36 8))
                                              (dex-aput %array-35 %index-36 ax))
                                            (let* ((%array-37 r) (%index-38 9))
                                              (dex-aput %array-37 %index-38 ay))
                                            (let* ((%array-39 r) (%index-40 10))
                                              (dex-aput %array-39 %index-40 az))
                                            (let* ((%array-41 r) (%index-42 11))
                                              (dex-aput %array-41 %index-42 (dex-int-to-float 0)))
                                            (let* ((%array-43 r) (%index-44 12))
                                              (dex-aput %array-43 %index-44 (dex-int-to-float 0)))
                                            (let* ((%array-45 r) (%index-46 13))
                                              (dex-aput %array-45 %index-46 (dex-int-to-float 0)))
                                            (let* ((%array-47 r) (%index-48 14))
                                              (dex-aput %array-47 %index-48 (dex-int-to-float 0)))
                                            (let* ((%array-49 r) (%index-50 15))
                                              (dex-aput %array-49 %index-50 (dex-int-to-float 1))))))
                                      (when (dex-if-nez i)
                                        (let ((inv-e (dex-div-float (dex-const-float #x3F800000)
                                                       (dex-double-to-float (dex-invoke-static
                                                                              "Ljava/lang/Math;" "sqrt" "(D)D"
                                                                              (dex-float-to-double (dex-add-float
                                                                                                     (dex-add-float
                                                                                                       (dex-mul-float
                                                                                                         ex ex) (dex-mul-float
                                                                                                                  ey
                                                                                                                  ey)) (dex-mul-float
                                                                                                                         ez
                                                                                                                         ez))))))))
                                          (let ((c (dex-mul-float
                                                     (dex-add-float
                                                       (dex-add-float (dex-mul-float ex mx)
                                                         (dex-mul-float ey my)) (dex-mul-float ez mz)) inv-e)))
                                            (let ((s (dex-mul-float
                                                       (dex-add-float
                                                         (dex-add-float (dex-mul-float ex ax)
                                                           (dex-mul-float ey ay)) (dex-mul-float ez az)) inv-e)))
                                              (if (dex-if-eq (dex-array-length i) 9)
                                                (progn
                                                  (let* ((%array-51 i) (%index-52 0))
                                                    (dex-aput %array-51 %index-52 (dex-int-to-float 1)))
                                                  (let* ((%array-53 i) (%index-54 1))
                                                    (dex-aput %array-53 %index-54 (dex-int-to-float 0)))
                                                  (let* ((%array-55 i) (%index-56 2))
                                                    (dex-aput %array-55 %index-56 (dex-int-to-float 0)))
                                                  (let* ((%array-57 i) (%index-58 3))
                                                    (dex-aput %array-57 %index-58 (dex-int-to-float 0)))
                                                  (let* ((%array-59 i) (%index-60 4))
                                                    (dex-aput %array-59 %index-60 c))
                                                  (let* ((%array-61 i) (%index-62 5))
                                                    (dex-aput %array-61 %index-62 s))
                                                  (let* ((%array-63 i) (%index-64 6))
                                                    (dex-aput %array-63 %index-64 (dex-int-to-float 0)))
                                                  (let* ((%array-65 i) (%index-66 7))
                                                    (dex-aput %array-65 %index-66 (dex-neg-float s)))
                                                  (let* ((%array-67 i) (%index-68 8))
                                                    (dex-aput %array-67 %index-68 c)))
                                                (when (dex-if-eq (dex-array-length i) 16)
                                                  (progn
                                                    (let* ((%array-69 i) (%index-70 0))
                                                      (dex-aput %array-69 %index-70 (dex-int-to-float 1)))
                                                    (let* ((%array-71 i) (%index-72 1))
                                                      (dex-aput %array-71 %index-72 (dex-int-to-float 0)))
                                                    (let* ((%array-73 i) (%index-74 2))
                                                      (dex-aput %array-73 %index-74 (dex-int-to-float 0)))
                                                    (let* ((%array-75 i) (%index-76 3))
                                                      (dex-aput %array-75 %index-76 (dex-int-to-float 0)))
                                                    (let* ((%array-77 i) (%index-78 4))
                                                      (dex-aput %array-77 %index-78 (dex-int-to-float 0)))
                                                    (let* ((%array-79 i) (%index-80 5))
                                                      (dex-aput %array-79 %index-80 c))
                                                    (let* ((%array-81 i) (%index-82 6))
                                                      (dex-aput %array-81 %index-82 s))
                                                    (let* ((%array-83 i) (%index-84 7))
                                                      (dex-aput %array-83 %index-84 (dex-int-to-float 0)))
                                                    (let* ((%array-85 i) (%index-86 8))
                                                      (dex-aput %array-85 %index-86 (dex-int-to-float 0)))
                                                    (let* ((%array-87 i) (%index-88 9))
                                                      (dex-aput %array-87 %index-88 (dex-neg-float s)))
                                                    (let* ((%array-89 i) (%index-90 10))
                                                      (dex-aput %array-89 %index-90 c))
                                                    (let* ((%array-91 i) (%index-92 11))
                                                      (dex-aput %array-91 %index-92 (dex-int-to-float 0)))
                                                    (let* ((%array-93 i) (%index-94 12))
                                                      (dex-aput %array-93 %index-94 (dex-int-to-float 0)))
                                                    (let* ((%array-95 i) (%index-96 13))
                                                      (dex-aput %array-95 %index-96 (dex-int-to-float 0)))
                                                    (let* ((%array-97 i) (%index-98 14))
                                                      (dex-aput %array-97 %index-98 (dex-int-to-float 0)))
                                                    (let* ((%array-99 i) (%index-100 15))
                                                      (dex-aput %array-99 %index-100 (dex-int-to-float 1))))))))))
                                      (java-return 1)))))))))))))))))))
  (:method "getOrientation" "([F[F)[F" (r values) (:public :static)
    (if (dex-if-eq (dex-array-length r) 9)
      (progn
        (let* ((%array-1 values) (%index-2 0))
          (dex-aput %array-1 %index-2
            (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "atan2" "(DD)D"
                                   (dex-float-to-double (dex-aget r 1)) (dex-float-to-double (dex-aget r 4))))))
        (let* ((%array-3 values) (%index-4 1))
          (dex-aput %array-3 %index-4
            (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "asin" "(D)D"
                                   (dex-float-to-double (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F"
                                                          (dex-int-to-float -1) (dex-invoke-static
                                                                                  "Ljava/lang/Math;" "min"
                                                                                  "(FF)F" (dex-int-to-float 1)
                                                                                  (dex-neg-float (dex-aget r 7)))))))))
        (let* ((%array-5 values) (%index-6 2))
          (dex-aput %array-5 %index-6
            (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "atan2" "(DD)D"
                                   (dex-float-to-double (dex-neg-float (dex-aget r 6)))
                                   (dex-float-to-double (dex-aget r 8)))))))
      (progn
        (let* ((%array-7 values) (%index-8 0))
          (dex-aput %array-7 %index-8
            (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "atan2" "(DD)D"
                                   (dex-float-to-double (dex-aget r 1)) (dex-float-to-double (dex-aget r 5))))))
        (let* ((%array-9 values) (%index-10 1))
          (dex-aput %array-9 %index-10
            (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "asin" "(D)D"
                                   (dex-float-to-double (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F"
                                                          (dex-int-to-float -1) (dex-invoke-static
                                                                                  "Ljava/lang/Math;" "min"
                                                                                  "(FF)F" (dex-int-to-float 1)
                                                                                  (dex-neg-float (dex-aget r 9)))))))))
        (let* ((%array-11 values) (%index-12 2))
          (dex-aput %array-11 %index-12
            (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "atan2" "(DD)D"
                                   (dex-float-to-double (dex-neg-float (dex-aget r 8)))
                                   (dex-float-to-double (dex-aget r 10))))))))
    (java-return values))
  (:method "getRotationMatrixFromVector" "([F[F)V" (r rotation-vector) (:public :static)
    (let ((q1 (dex-aget rotation-vector 0)))
      (let ((q2 (dex-aget rotation-vector 1)))
        (let ((q3 (dex-aget rotation-vector 2)))
          (let ((q0 0))
            (if (dex-if-ge (dex-array-length rotation-vector) 4)
              (setq q0 (dex-aget rotation-vector 3))
              (progn
                (setq q0 (dex-sub-float
                           (dex-sub-float (dex-sub-float (dex-int-to-float 1) (dex-mul-float q1 q1))
                             (dex-mul-float q2 q2)) (dex-mul-float q3 q3)))
                (setq q0 (if (dex-if-gtz (dex-cmpl-float q0 (dex-int-to-float 0)))
                           (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "sqrt" "(D)D"
                                                  (dex-float-to-double q0)))
                           (dex-int-to-float 0)))))
            (let ((sq1 (dex-mul-float (dex-mul-float (dex-int-to-float 2) q1) q1)))
              (let ((sq2 (dex-mul-float (dex-mul-float (dex-int-to-float 2) q2) q2)))
                (let ((sq3 (dex-mul-float (dex-mul-float (dex-int-to-float 2) q3) q3)))
                  (let ((q1q2 (dex-mul-float (dex-mul-float (dex-int-to-float 2) q1) q2)))
                    (let ((q3q0 (dex-mul-float (dex-mul-float (dex-int-to-float 2) q3) q0)))
                      (let ((q1q3 (dex-mul-float (dex-mul-float (dex-int-to-float 2) q1) q3)))
                        (let ((q2q0 (dex-mul-float (dex-mul-float (dex-int-to-float 2) q2) q0)))
                          (let ((q2q3 (dex-mul-float (dex-mul-float (dex-int-to-float 2) q2) q3)))
                            (let ((q1q0 (dex-mul-float (dex-mul-float (dex-int-to-float 2) q1) q0)))
                              (if (dex-if-eq (dex-array-length r) 9)
                                (progn
                                  (let* ((%array-1 r) (%index-2 0))
                                    (dex-aput %array-1 %index-2
                                      (dex-sub-float (dex-sub-float (dex-int-to-float 1) sq2) sq3)))
                                  (let* ((%array-3 r) (%index-4 1))
                                    (dex-aput %array-3 %index-4 (dex-sub-float q1q2 q3q0)))
                                  (let* ((%array-5 r) (%index-6 2))
                                    (dex-aput %array-5 %index-6 (dex-add-float q1q3 q2q0)))
                                  (let* ((%array-7 r) (%index-8 3))
                                    (dex-aput %array-7 %index-8 (dex-add-float q1q2 q3q0)))
                                  (let* ((%array-9 r) (%index-10 4))
                                    (dex-aput %array-9 %index-10
                                      (dex-sub-float (dex-sub-float (dex-int-to-float 1) sq1) sq3)))
                                  (let* ((%array-11 r) (%index-12 5))
                                    (dex-aput %array-11 %index-12 (dex-sub-float q2q3 q1q0)))
                                  (let* ((%array-13 r) (%index-14 6))
                                    (dex-aput %array-13 %index-14 (dex-sub-float q1q3 q2q0)))
                                  (let* ((%array-15 r) (%index-16 7))
                                    (dex-aput %array-15 %index-16 (dex-add-float q2q3 q1q0)))
                                  (let* ((%array-17 r) (%index-18 8))
                                    (dex-aput %array-17 %index-18
                                      (dex-sub-float (dex-sub-float (dex-int-to-float 1) sq1) sq2))))
                                (when (dex-if-eq (dex-array-length r) 16)
                                  (progn
                                    (let* ((%array-19 r) (%index-20 0))
                                      (dex-aput %array-19 %index-20
                                        (dex-sub-float (dex-sub-float (dex-int-to-float 1) sq2) sq3)))
                                    (let* ((%array-21 r) (%index-22 1))
                                      (dex-aput %array-21 %index-22 (dex-sub-float q1q2 q3q0)))
                                    (let* ((%array-23 r) (%index-24 2))
                                      (dex-aput %array-23 %index-24 (dex-add-float q1q3 q2q0)))
                                    (let* ((%array-25 r) (%index-26 3))
                                      (dex-aput %array-25 %index-26 (dex-int-to-float 0)))
                                    (let* ((%array-27 r) (%index-28 4))
                                      (dex-aput %array-27 %index-28 (dex-add-float q1q2 q3q0)))
                                    (let* ((%array-29 r) (%index-30 5))
                                      (dex-aput %array-29 %index-30
                                        (dex-sub-float (dex-sub-float (dex-int-to-float 1) sq1) sq3)))
                                    (let* ((%array-31 r) (%index-32 6))
                                      (dex-aput %array-31 %index-32 (dex-sub-float q2q3 q1q0)))
                                    (let* ((%array-33 r) (%index-34 7))
                                      (dex-aput %array-33 %index-34 (dex-int-to-float 0)))
                                    (let* ((%array-35 r) (%index-36 8))
                                      (dex-aput %array-35 %index-36 (dex-sub-float q1q3 q2q0)))
                                    (let* ((%array-37 r) (%index-38 9))
                                      (dex-aput %array-37 %index-38 (dex-add-float q2q3 q1q0)))
                                    (let* ((%array-39 r) (%index-40 10))
                                      (dex-aput %array-39 %index-40
                                        (dex-sub-float (dex-sub-float (dex-int-to-float 1) sq1) sq2)))
                                    (let* ((%array-41 r) (%index-42 11))
                                      (dex-aput %array-41 %index-42 (dex-int-to-float 0)))
                                    (let* ((%array-43 r) (%index-44 12))
                                      (dex-aput %array-43 %index-44 (dex-int-to-float 0)))
                                    (let* ((%array-45 r) (%index-46 13))
                                      (dex-aput %array-45 %index-46 (dex-int-to-float 0)))
                                    (let* ((%array-47 r) (%index-48 14))
                                      (dex-aput %array-47 %index-48 (dex-int-to-float 0)))
                                    (let* ((%array-49 r) (%index-50 15))
                                      (dex-aput %array-49 %index-50 (dex-int-to-float 1)))))))))))))))))))))
(java-class "Landroid/hardware/biometrics/BiometricManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/hardware/biometrics/BiometricManager.java")
  (:field "BIOMETRIC_SUCCESS" "I" (:public :static :final) 0)
  (:field "BIOMETRIC_ERROR_HW_UNAVAILABLE" "I" (:public :static :final) 1)
  (:field "BIOMETRIC_ERROR_NONE_ENROLLED" "I" (:public :static :final) 11)
  (:field "BIOMETRIC_ERROR_NO_HARDWARE" "I" (:public :static :final) 12)
  (:field "BIOMETRIC_ERROR_SECURITY_UPDATE_REQUIRED" "I" (:public :static :final) 15)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "canAuthenticate" "()I" () (:public)
    (java-return (dex-sget :self "BIOMETRIC_ERROR_NO_HARDWARE" "I")))
  (:method "canAuthenticate" "(I)I" (authenticators) (:public)
    (java-return (if (dex-if-nez (dex-and-int authenticators
                                   (dex-not-int (dex-sget
                                                  "Landroid/hardware/biometrics/BiometricManager$Authenticators;"
                                                  "DEVICE_CREDENTIAL" "I"))))
                   (dex-sget :self "BIOMETRIC_ERROR_NO_HARDWARE" "I")
                   (dex-sget :self "BIOMETRIC_ERROR_NONE_ENROLLED" "I")))))
(java-class "Landroid/hardware/biometrics/BiometricManager$Authenticators;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/hardware/biometrics/BiometricManager.java"
    :outer "Landroid/hardware/biometrics/BiometricManager;")
  (:field "BIOMETRIC_STRONG" "I" (:public :static :final) 15)
  (:field "BIOMETRIC_WEAK" "I" (:public :static :final) 255)
  (:field "DEVICE_CREDENTIAL" "I" (:public :static :final) 32768))
(java-class "Landroid/hardware/camera2/CameraManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/hardware/camera2/CameraManager.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getCameraIdList" "()[Ljava/lang/String;" () (:public)
    (java-return (dex-new-array "[Ljava/lang/String;" 0)))
  (:method "setTorchMode" "(Ljava/lang/String;Z)V" (camera-id enabled) (:public)
    (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                 (java-string "Camera " ("Ljava/lang/String;" camera-id) " is not available")))))
(java-class "Landroid/hardware/display/DisplayManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/hardware/display/DisplayManager.java")
  (:field "DISPLAY_CATEGORY_PRESENTATION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.display.category.PRESENTATION"))
  (:field "VIRTUAL_DISPLAY_FLAG_PUBLIC" "I" (:public :static :final) 1)
  (:field "VIRTUAL_DISPLAY_FLAG_PRESENTATION" "I" (:public :static :final) 2)
  (:field "VIRTUAL_DISPLAY_FLAG_SECURE" "I" (:public :static :final) 4)
  (:field "VIRTUAL_DISPLAY_FLAG_OWN_CONTENT_ONLY" "I" (:public :static :final) 8)
  (:field "VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR" "I" (:public :static :final) 16)
  (:field "virtuals" "Ljava/util/ArrayList;" (:private :static :final))
  (:field "listeners" "Ljava/util/ArrayList;" (:private :static :final))
  (:field "nextId" "I" (:private :static))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getDisplay" "(I)Landroid/view/Display;" (display-id) (:public)
    (when (dex-if-eq display-id (dex-sget "Landroid/view/Display;" "DEFAULT_DISPLAY" "I"))
      (java-return (dex-sget-object "Landroid/view/Display;" "DEFAULT" "Landroid/view/Display;")))
    (let ((%monitor-1 (dex-sget-object :self "virtuals" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-for-each (d "Ljava/util/ArrayList;" (dex-sget-object :self "virtuals" "Ljava/util/ArrayList;")
                         :as "Landroid/view/Display;" :by dex-invoke-virtual)
          (when (dex-if-eq (dex-invoke-virtual d "Landroid/view/Display;" "getDisplayId" "()I") display-id)
            (java-return d)))
        (dex-monitor-exit %monitor-1)))
    (java-return 0))
  (:method "getDisplays" "()[Landroid/view/Display;" () (:public)
    (let ((all (java-new "Ljava/util/ArrayList;" "()V")))
      (dex-invoke-virtual all "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
        (dex-sget-object "Landroid/view/Display;" "DEFAULT" "Landroid/view/Display;"))
      (let ((%monitor-1 (dex-sget-object :self "virtuals" "Ljava/util/ArrayList;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (dex-invoke-virtual all "Ljava/util/ArrayList;" "addAll" "(Ljava/util/Collection;)Z"
            (dex-sget-object :self "virtuals" "Ljava/util/ArrayList;"))
          (dex-monitor-exit %monitor-1)))
      (java-return (dex-check-cast "[Landroid/view/Display;"
                     (dex-invoke-virtual all "Ljava/util/ArrayList;" "toArray"
                       "([Ljava/lang/Object;)[Ljava/lang/Object;" (dex-new-array "[Landroid/view/Display;" 0))))))
  (:method "getDisplays" "(Ljava/lang/String;)[Landroid/view/Display;" (category) (:public)
    (when (dex-if-eqz category)
      (java-return (dex-invoke-virtual this :self "getDisplays" "()[Landroid/view/Display;")))
    (when (not (dex-if-nez (dex-invoke-virtual
                             (dex-sget-object :self "DISPLAY_CATEGORY_PRESENTATION" "Ljava/lang/String;")
                             "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" category)))
      (java-return (dex-new-array "[Landroid/view/Display;" 0)))
    (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((%monitor-1 (dex-sget-object :self "virtuals" "Ljava/util/ArrayList;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (java-for-each (d "Ljava/util/ArrayList;" (dex-sget-object :self "virtuals" "Ljava/util/ArrayList;")
                           :as "Landroid/view/Display;" :by dex-invoke-virtual)
            (when (dex-if-nez (dex-and-int (dex-invoke-virtual d "Landroid/view/Display;" "getFlags" "()I")
                                (dex-sget "Landroid/view/Display;" "FLAG_PRESENTATION" "I")))
              (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" d)))
          (dex-monitor-exit %monitor-1)))
      (java-return (dex-check-cast "[Landroid/view/Display;"
                     (dex-invoke-virtual out "Ljava/util/ArrayList;" "toArray"
                       "([Ljava/lang/Object;)[Ljava/lang/Object;" (dex-new-array "[Landroid/view/Display;" 0))))))
  (:method "registerDisplayListener"
      "(Landroid/hardware/display/DisplayManager$DisplayListener;Landroid/os/Handler;)V" (listener handler)
      (:public)
    (when (dex-if-eqz listener)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "listener must not be null"))))
    (let ((%monitor-1 (dex-sget-object :self "listeners" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-for-each (l "Ljava/util/ArrayList;"
                           (dex-sget-object :self "listeners" "Ljava/util/ArrayList;")
                           :as "[Ljava/lang/Object;" :by dex-invoke-virtual)
            (when (dex-if-eq (dex-aget-object l 0) listener) (java-return)))
          (dex-invoke-virtual (dex-sget-object :self "listeners" "Ljava/util/ArrayList;")
            "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
            (java-array "[Ljava/lang/Object;" listener handler)))
        (dex-monitor-exit %monitor-1))))
  (:method "unregisterDisplayListener" "(Landroid/hardware/display/DisplayManager$DisplayListener;)V"
      (listener) (:public)
    (let ((%monitor-1 (dex-sget-object :self "listeners" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (dex-sget-object :self "listeners" "Ljava/util/ArrayList;")
          "Ljava/util/ArrayList;" "removeIf" "(Ljava/util/function/Predicate;)Z"
          (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
            (:invoke-static :self "lambda$unregisterDisplayListener$0"
              "(Landroid/hardware/display/DisplayManager$DisplayListener;[Ljava/lang/Object;)Z") listener))
        (dex-monitor-exit %monitor-1))))
  (:method "createVirtualDisplay"
      "(Ljava/lang/String;IIILandroid/view/Surface;I)Landroid/hardware/display/VirtualDisplay;"
      (name width height density-dpi surface flags) (:public)
    (java-return (dex-invoke-virtual this :self "createVirtualDisplay"
                   "(Ljava/lang/String;IIILandroid/view/Surface;ILandroid/hardware/display/VirtualDisplay$Callback;Landroid/os/Handler;)Landroid/hardware/display/VirtualDisplay;"
                   name width height density-dpi surface flags 0 0)))
  (:method "createVirtualDisplay"
      "(Ljava/lang/String;IIILandroid/view/Surface;ILandroid/hardware/display/VirtualDisplay$Callback;Landroid/os/Handler;)Landroid/hardware/display/VirtualDisplay;"
      (name width height density-dpi surface flags callback handler) (:public)
    (when (or (or (or (dex-if-eqz name) (dex-if-lez width)) (dex-if-lez height)) (dex-if-lez density-dpi))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "invalid virtual display"))))
    (let ((display-flags (if (dex-if-nez (dex-and-int flags (dex-sget
                                                              :self "VIRTUAL_DISPLAY_FLAG_PRESENTATION" "I")))
                           (dex-sget "Landroid/view/Display;" "FLAG_PRESENTATION" "I")
                           0)))
      (when (and
              (dex-if-eqz (dex-and-int flags (dex-sget :self "VIRTUAL_DISPLAY_FLAG_PUBLIC" "I")))
              (dex-if-eqz (dex-and-int flags (dex-sget :self "VIRTUAL_DISPLAY_FLAG_PRESENTATION" "I"))))
        (setq display-flags (dex-or-int display-flags (dex-sget "Landroid/view/Display;" "FLAG_PRIVATE" "I"))))
      (when (dex-if-nez (dex-and-int flags (dex-sget :self "VIRTUAL_DISPLAY_FLAG_SECURE" "I")))
        (setq display-flags (dex-or-int display-flags (dex-sget "Landroid/view/Display;" "FLAG_SECURE" "I"))))
      (let ((d 0))
        (let ((%monitor-1 (dex-sget-object :self "virtuals" "Ljava/util/ArrayList;")))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (progn
              (setq d (dex-invoke-static "Landroid/view/Display;" "virtual"
                        "(ILjava/lang/String;IIII)Landroid/view/Display;"
                        (let* ((%old-2 (dex-sget :self "nextId" "I")) (%new-3 (dex-add-int %old-2 1)))
                          (dex-sput :self "nextId" "I" %new-3)
                          %old-2) name display-flags width height density-dpi))
              (dex-invoke-virtual (dex-sget-object :self "virtuals" "Ljava/util/ArrayList;")
                "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" d))
            (dex-monitor-exit %monitor-1)))
        (dex-invoke-static :self "notify" "(II)V"
          (dex-invoke-virtual d "Landroid/view/Display;" "getDisplayId" "()I") 0)
        (java-return (java-new "Landroid/hardware/display/VirtualDisplay;"
                       "(Landroid/hardware/display/DisplayManager;Landroid/view/Display;Landroid/view/Surface;)V"
                       this d surface)))))
  (:method "release" "(Landroid/view/Display;)V" (d) ()
    (let ((removed 0))
      (let ((%monitor-1 (dex-sget-object :self "virtuals" "Ljava/util/ArrayList;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (setq removed (dex-invoke-virtual (dex-sget-object :self "virtuals" "Ljava/util/ArrayList;")
                          "Ljava/util/ArrayList;" "remove" "(Ljava/lang/Object;)Z" d))
          (dex-monitor-exit %monitor-1)))
      (dex-invoke-virtual d "Landroid/view/Display;" "invalidate" "()V")
      (when (dex-if-nez removed)
        (dex-invoke-static :self "notify" "(II)V"
          (dex-invoke-virtual d "Landroid/view/Display;" "getDisplayId" "()I") 1))))
  (:method "notify" "(II)V" (id what) (:private :static)
    :form
    (let ((x 0))
      (block method
        (let ((all 0))
          (let ((%monitor-1 (dex-sget-object :self "listeners" "Ljava/util/ArrayList;")))
            (dex-monitor-enter %monitor-1)
            (unwind-protect
              (setq all (dex-check-cast "[[Ljava/lang/Object;"
                          (dex-invoke-virtual (dex-sget-object :self "listeners" "Ljava/util/ArrayList;")
                            "Ljava/util/ArrayList;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                            (dex-new-array "[[Ljava/lang/Object;" 0))))
              (dex-monitor-exit %monitor-1)))
          (java-for-each (l "[[Ljava/lang/Object;" all)
            (let ((listener (dex-check-cast "Landroid/hardware/display/DisplayManager$DisplayListener;"
                              (dex-aget-object l 0))))
              (let ((h (if (java-instance x "Landroid/os/Handler;" (dex-aget-object l 1))
                         x
                         (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                           (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))))
                (dex-invoke-virtual h "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
                  (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                    (:invoke-static :self "lambda$notify$1"
                      "(ILandroid/hardware/display/DisplayManager$DisplayListener;I)V") what listener id)))))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "virtuals" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-sput-object :self "listeners" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-sput :self "nextId" "I" 2))
  (:method "lambda$unregisterDisplayListener$0"
      "(Landroid/hardware/display/DisplayManager$DisplayListener;[Ljava/lang/Object;)Z" (listener l)
      (:private :static :synthetic)
    (java-return (b2i (dex-if-eq (dex-aget-object l 0) listener))))
  (:method "lambda$notify$1" "(ILandroid/hardware/display/DisplayManager$DisplayListener;I)V"
      (what listener id) (:private :static :synthetic)
    (if (dex-if-eqz what)
      (dex-invoke-interface listener "Landroid/hardware/display/DisplayManager$DisplayListener;"
        "onDisplayAdded" "(I)V" id)
      (if (dex-if-eq what 1)
        (dex-invoke-interface listener "Landroid/hardware/display/DisplayManager$DisplayListener;"
          "onDisplayRemoved" "(I)V" id)
        (dex-invoke-interface listener "Landroid/hardware/display/DisplayManager$DisplayListener;"
          "onDisplayChanged" "(I)V" id)))))
(java-class "Landroid/hardware/display/DisplayManager$DisplayListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/hardware/display/DisplayManager.java" :outer "Landroid/hardware/display/DisplayManager;")
  (:method "onDisplayAdded" "(I)V" (display-id) (:public :abstract))
  (:method "onDisplayRemoved" "(I)V" (display-id) (:public :abstract))
  (:method "onDisplayChanged" "(I)V" (display-id) (:public :abstract)))
(java-class "Landroid/hardware/display/VirtualDisplay;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/hardware/display/VirtualDisplay.java")
  (:field "manager" "Landroid/hardware/display/DisplayManager;" (:private :final))
  (:field "display" "Landroid/view/Display;" (:private :final))
  (:field "surface" "Landroid/view/Surface;" (:private))
  (:method "<init>" "(Landroid/hardware/display/DisplayManager;Landroid/view/Display;Landroid/view/Surface;)V"
      (manager display surface) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "manager" "Landroid/hardware/display/DisplayManager;" manager)
    (java-set-field "display" "Landroid/view/Display;" display)
    (java-set-field "surface" "Landroid/view/Surface;" surface))
  (:method "getDisplay" "()Landroid/view/Display;" () (:public)
    (java-return (java-field "display" "Landroid/view/Display;")))
  (:method "getSurface" "()Landroid/view/Surface;" () (:public)
    (java-return (java-field "surface" "Landroid/view/Surface;")))
  (:method "setSurface" "(Landroid/view/Surface;)V" (surface) (:public)
    (java-set-field "surface" "Landroid/view/Surface;" surface))
  (:method "resize" "(III)V" (width height density-dpi) (:public))
  (:method "release" "()V" () (:public)
    (dex-invoke-virtual (java-field "manager" "Landroid/hardware/display/DisplayManager;")
      "Landroid/hardware/display/DisplayManager;" "release" "(Landroid/view/Display;)V"
      (java-field "display" "Landroid/view/Display;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "VirtualDisplay{display="
                   ("Ljava/lang/Object;" (java-field "display" "Landroid/view/Display;")) "}"))))
(java-class "Landroid/hardware/display/VirtualDisplay$Callback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/hardware/display/VirtualDisplay.java" :outer "Landroid/hardware/display/VirtualDisplay;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onPaused" "()V" () (:public))
  (:method "onResumed" "()V" () (:public))
  (:method "onStopped" "()V" () (:public)))
(java-class "Landroid/hardware/fingerprint/FingerprintManager;"
  (:super "Ljava/lang/Object;" :access (:public)
    :source "android/hardware/fingerprint/FingerprintManager.java")
  (:field "FINGERPRINT_ERROR_HW_UNAVAILABLE" "I" (:public :static :final) 1)
  (:field "FINGERPRINT_ERROR_UNABLE_TO_PROCESS" "I" (:public :static :final) 2)
  (:field "FINGERPRINT_ERROR_TIMEOUT" "I" (:public :static :final) 3)
  (:field "FINGERPRINT_ERROR_NO_SPACE" "I" (:public :static :final) 4)
  (:field "FINGERPRINT_ERROR_CANCELED" "I" (:public :static :final) 5)
  (:field "FINGERPRINT_ERROR_LOCKOUT" "I" (:public :static :final) 7)
  (:field "FINGERPRINT_ERROR_VENDOR" "I" (:public :static :final) 8)
  (:field "FINGERPRINT_ERROR_LOCKOUT_PERMANENT" "I" (:public :static :final) 9)
  (:field "FINGERPRINT_ERROR_USER_CANCELED" "I" (:public :static :final) 10)
  (:field "FINGERPRINT_ERROR_NO_FINGERPRINTS" "I" (:public :static :final) 11)
  (:field "FINGERPRINT_ERROR_HW_NOT_PRESENT" "I" (:public :static :final) 12)
  (:field "FINGERPRINT_ACQUIRED_GOOD" "I" (:public :static :final) 0)
  (:field "FINGERPRINT_ACQUIRED_PARTIAL" "I" (:public :static :final) 1)
  (:field "FINGERPRINT_ACQUIRED_INSUFFICIENT" "I" (:public :static :final) 2)
  (:field "FINGERPRINT_ACQUIRED_IMAGER_DIRTY" "I" (:public :static :final) 3)
  (:field "FINGERPRINT_ACQUIRED_TOO_SLOW" "I" (:public :static :final) 4)
  (:field "FINGERPRINT_ACQUIRED_TOO_FAST" "I" (:public :static :final) 5)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isHardwareDetected" "()Z" () (:public) (java-return 0))
  (:method "hasEnrolledFingerprints" "()Z" () (:public) (java-return 0))
  (:method "authenticate"
      "(Landroid/hardware/fingerprint/FingerprintManager$CryptoObject;Landroid/os/CancellationSignal;ILandroid/hardware/fingerprint/FingerprintManager$AuthenticationCallback;Landroid/os/Handler;)V"
      (crypto cancel flags callback handler) (:public)
    (when (dex-if-eqz callback)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Must supply an authentication callback"))))
    (let ((h (if (dex-if-nez handler)
               handler
               (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                 (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))))
      (dex-invoke-virtual h "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-static :self "lambda$authenticate$0"
            "(Landroid/hardware/fingerprint/FingerprintManager$AuthenticationCallback;)V") callback))))
  (:method "lambda$authenticate$0"
      "(Landroid/hardware/fingerprint/FingerprintManager$AuthenticationCallback;)V" (callback)
      (:private :static :synthetic)
    (dex-invoke-virtual callback "Landroid/hardware/fingerprint/FingerprintManager$AuthenticationCallback;"
      "onAuthenticationError" "(ILjava/lang/CharSequence;)V"
      (dex-sget :self "FINGERPRINT_ERROR_HW_UNAVAILABLE" "I")
      (dex-const-string "Fingerprint hardware not available."))))
(java-class "Landroid/hardware/fingerprint/FingerprintManager$CryptoObject;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/hardware/fingerprint/FingerprintManager.java"
    :outer "Landroid/hardware/fingerprint/FingerprintManager;")
  (:field "crypto" "Ljava/lang/Object;" (:private :final))
  (:method "<init>" "(Ljava/security/Signature;)V" (signature) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "crypto" "Ljava/lang/Object;" signature))
  (:method "<init>" "(Ljavax/crypto/Cipher;)V" (cipher) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "crypto" "Ljava/lang/Object;" cipher))
  (:method "<init>" "(Ljavax/crypto/Mac;)V" (mac) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "crypto" "Ljava/lang/Object;" mac))
  (:method "getSignature" "()Ljava/security/Signature;" () (:public)
    :form
    (let ((s 0))
      (block method
        (java-return (if (java-instance s "Ljava/security/Signature;"
                           (java-field "crypto" "Ljava/lang/Object;"))
                       s
                       0)))))
  (:method "getCipher" "()Ljavax/crypto/Cipher;" () (:public)
    :form
    (let ((c 0))
      (block method
        (java-return (if (java-instance c "Ljavax/crypto/Cipher;" (java-field "crypto" "Ljava/lang/Object;"))
                       c
                       0)))))
  (:method "getMac" "()Ljavax/crypto/Mac;" () (:public)
    :form
    (let ((m 0))
      (block method
        (java-return (if (java-instance m "Ljavax/crypto/Mac;" (java-field "crypto" "Ljava/lang/Object;"))
                       m
                       0))))))
(java-class "Landroid/hardware/fingerprint/FingerprintManager$AuthenticationResult;"
  (:super "Ljava/lang/Object;" :access (:public :static)
    :source "android/hardware/fingerprint/FingerprintManager.java"
    :outer "Landroid/hardware/fingerprint/FingerprintManager;")
  (:field "crypto" "Landroid/hardware/fingerprint/FingerprintManager$CryptoObject;" (:private :final))
  (:method "<init>" "(Landroid/hardware/fingerprint/FingerprintManager$CryptoObject;)V" (crypto)
      (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "crypto" "Landroid/hardware/fingerprint/FingerprintManager$CryptoObject;" crypto))
  (:method "getCryptoObject" "()Landroid/hardware/fingerprint/FingerprintManager$CryptoObject;" () (:public)
    (java-return (java-field "crypto" "Landroid/hardware/fingerprint/FingerprintManager$CryptoObject;"))))
(java-class "Landroid/hardware/fingerprint/FingerprintManager$AuthenticationCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/hardware/fingerprint/FingerprintManager.java"
    :outer "Landroid/hardware/fingerprint/FingerprintManager;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onAuthenticationError" "(ILjava/lang/CharSequence;)V" (error-code err-string) (:public))
  (:method "onAuthenticationHelp" "(ILjava/lang/CharSequence;)V" (help-code help-string) (:public))
  (:method "onAuthenticationSucceeded"
      "(Landroid/hardware/fingerprint/FingerprintManager$AuthenticationResult;)V" (result) (:public))
  (:method "onAuthenticationFailed" "()V" () (:public)))
(java-class "Landroid/hardware/input/InputManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/hardware/input/InputManager.java")
  (:field "ACTION_QUERY_KEYBOARD_LAYOUTS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.input.action.QUERY_KEYBOARD_LAYOUTS"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "verifyInputEvent" "(Landroid/view/InputEvent;)Landroid/view/VerifiedInputEvent;" (event) (:public)
    (java-return 0))
  (:method "getInputDeviceIds" "()[I" () (:public) (java-return (dex-new-array "[I" 0)))
  (:method "getInputDevice" "(I)Landroid/view/InputDevice;" (id) (:public) (java-return 0))
  (:method "registerInputDeviceListener"
      "(Landroid/hardware/input/InputManager$InputDeviceListener;Landroid/os/Handler;)V" (listener handler)
      (:public))
  (:method "unregisterInputDeviceListener" "(Landroid/hardware/input/InputManager$InputDeviceListener;)V"
      (listener) (:public)))
(java-class "Landroid/hardware/input/InputManager$InputDeviceListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/hardware/input/InputManager.java" :outer "Landroid/hardware/input/InputManager;")
  (:method "onInputDeviceAdded" "(I)V" (device-id) (:public :abstract))
  (:method "onInputDeviceRemoved" "(I)V" (device-id) (:public :abstract))
  (:method "onInputDeviceChanged" "(I)V" (device-id) (:public :abstract)))
(java-class "Landroid/hardware/usb/UsbManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/hardware/usb/UsbManager.java")
  (:field "ACTION_USB_DEVICE_ATTACHED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.usb.action.USB_DEVICE_ATTACHED"))
  (:field "ACTION_USB_DEVICE_DETACHED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.usb.action.USB_DEVICE_DETACHED"))
  (:field "ACTION_USB_ACCESSORY_ATTACHED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.usb.action.USB_ACCESSORY_ATTACHED"))
  (:field "ACTION_USB_ACCESSORY_DETACHED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.usb.action.USB_ACCESSORY_DETACHED"))
  (:field "EXTRA_DEVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "device"))
  (:field "EXTRA_ACCESSORY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "accessory"))
  (:field "EXTRA_PERMISSION_GRANTED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "permission"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
