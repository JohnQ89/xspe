;;;; android-accessibilityservice.lisp - Java classes of android-accessibilityservice, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/accessibilityservice/AccessibilityServiceInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/accessibilityservice/AccessibilityServiceInfo.java")
  (:field "CAPABILITY_CAN_RETRIEVE_WINDOW_CONTENT" "I" (:public :static :final) 1)
  (:field "CAPABILITY_CAN_REQUEST_TOUCH_EXPLORATION" "I" (:public :static :final) 2)
  (:field "CAPABILITY_CAN_REQUEST_FILTER_KEY_EVENTS" "I" (:public :static :final) 8)
  (:field "CAPABILITY_CAN_CONTROL_MAGNIFICATION" "I" (:public :static :final) 16)
  (:field "CAPABILITY_CAN_PERFORM_GESTURES" "I" (:public :static :final) 32)
  (:field "CAPABILITY_CAN_REQUEST_FINGERPRINT_GESTURES" "I" (:public :static :final) 64)
  (:field "CAPABILITY_CAN_TAKE_SCREENSHOT" "I" (:public :static :final) 128)
  (:field "FEEDBACK_SPOKEN" "I" (:public :static :final) 1)
  (:field "FEEDBACK_HAPTIC" "I" (:public :static :final) 2)
  (:field "FEEDBACK_AUDIBLE" "I" (:public :static :final) 4)
  (:field "FEEDBACK_VISUAL" "I" (:public :static :final) 8)
  (:field "FEEDBACK_GENERIC" "I" (:public :static :final) 16)
  (:field "FEEDBACK_BRAILLE" "I" (:public :static :final) 32)
  (:field "FEEDBACK_ALL_MASK" "I" (:public :static :final) -1)
  (:field "eventTypes" "I" (:public))
  (:field "feedbackType" "I" (:public))
  (:field "flags" "I" (:public))
  (:field "notificationTimeout" "J" (:public))
  (:field "packageNames" "[Ljava/lang/String;" (:public))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getCapabilities" "()I" () (:public) (java-return 0))
  (:method "loadDescription" "(Landroid/content/pm/PackageManager;)Ljava/lang/String;" (package-manager)
      (:public)
    (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/accessibilityservice/AccessibilityServiceInfo$1;" "()V"))))
(java-class "Landroid/accessibilityservice/AccessibilityServiceInfo$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/accessibilityservice/AccessibilityServiceInfo.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/accessibilityservice/AccessibilityServiceInfo;"
      (in) (:public)
    (java-return (dex-check-cast "Landroid/accessibilityservice/AccessibilityServiceInfo;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/accessibilityservice/AccessibilityServiceInfo;" (size) (:public)
    (java-return (dex-new-array "[Landroid/accessibilityservice/AccessibilityServiceInfo;" size))))
