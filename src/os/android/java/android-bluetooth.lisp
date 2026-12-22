;;;; android-bluetooth.lisp - Java classes of android-bluetooth, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/bluetooth/BluetoothAdapter;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/bluetooth/BluetoothAdapter.java")
  (:field "STATE_OFF" "I" (:public :static :final) 10)
  (:field "STATE_TURNING_ON" "I" (:public :static :final) 11)
  (:field "STATE_ON" "I" (:public :static :final) 12)
  (:field "STATE_TURNING_OFF" "I" (:public :static :final) 13)
  (:field "ACTION_STATE_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.bluetooth.adapter.action.STATE_CHANGED"))
  (:field "EXTRA_STATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.bluetooth.adapter.extra.STATE"))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getDefaultAdapter" "()Landroid/bluetooth/BluetoothAdapter;" () (:public :static) (java-return 0))
  (:method "isEnabled" "()Z" () (:public) (java-return 0))
  (:method "getState" "()I" () (:public) (java-return (dex-sget :self "STATE_OFF" "I")))
  (:method "getProfileProxy"
      "(Landroid/content/Context;Landroid/bluetooth/BluetoothProfile$ServiceListener;I)Z"
      (context listener profile) (:public)
    (java-return 0))
  (:method "closeProfileProxy" "(ILandroid/bluetooth/BluetoothProfile;)V" (profile proxy) (:public)))
(java-class "Landroid/bluetooth/BluetoothDevice;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/bluetooth/BluetoothDevice.java")
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/bluetooth/BluetoothDevice$1;" "()V"))))
(java-class "Landroid/bluetooth/BluetoothDevice$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/bluetooth/BluetoothDevice.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/bluetooth/BluetoothDevice;" (in) (:public)
    (java-return (dex-check-cast "Landroid/bluetooth/BluetoothDevice;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/bluetooth/BluetoothDevice;" (size) (:public)
    (java-return (dex-new-array "[Landroid/bluetooth/BluetoothDevice;" size))))
(java-class "Landroid/bluetooth/BluetoothManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/bluetooth/BluetoothManager.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getAdapter" "()Landroid/bluetooth/BluetoothAdapter;" () (:public) (java-return 0)))
(java-class "Landroid/bluetooth/BluetoothProfile;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/bluetooth/BluetoothProfile.java")
  (:field "HEADSET" "I" (:public :static :final) 1)
  (:field "A2DP" "I" (:public :static :final) 2)
  (:field "HEALTH" "I" (:public :static :final) 3)
  (:field "HID_DEVICE" "I" (:public :static :final) 19)
  (:field "HEARING_AID" "I" (:public :static :final) 21)
  (:field "LE_AUDIO" "I" (:public :static :final) 22)
  (:field "STATE_DISCONNECTED" "I" (:public :static :final) 0)
  (:field "STATE_CONNECTING" "I" (:public :static :final) 1)
  (:field "STATE_CONNECTED" "I" (:public :static :final) 2)
  (:field "STATE_DISCONNECTING" "I" (:public :static :final) 3)
  (:field "EXTRA_STATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.bluetooth.profile.extra.STATE"))
  (:field "EXTRA_PREVIOUS_STATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.bluetooth.profile.extra.PREVIOUS_STATE"))
  (:method "getConnectedDevices" "()Ljava/util/List;" () (:public :abstract))
  (:method "getDevicesMatchingConnectionStates" "([I)Ljava/util/List;" (states) (:public :abstract))
  (:method "getConnectionState" "(Landroid/bluetooth/BluetoothDevice;)I" (device) (:public :abstract)))
(java-class "Landroid/bluetooth/BluetoothProfile$ServiceListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/bluetooth/BluetoothProfile.java" :outer "Landroid/bluetooth/BluetoothProfile;")
  (:method "onServiceConnected" "(ILandroid/bluetooth/BluetoothProfile;)V" (profile proxy) (:public :abstract))
  (:method "onServiceDisconnected" "(I)V" (profile) (:public :abstract)))
