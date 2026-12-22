;;;; android-media.lisp - Java classes of android-media, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/media/AudioAttributes;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/media/AudioAttributes.java")
  (:field "USAGE_UNKNOWN" "I" (:public :static :final) 0)
  (:field "USAGE_MEDIA" "I" (:public :static :final) 1)
  (:field "USAGE_VOICE_COMMUNICATION" "I" (:public :static :final) 2)
  (:field "USAGE_VOICE_COMMUNICATION_SIGNALLING" "I" (:public :static :final) 3)
  (:field "USAGE_ALARM" "I" (:public :static :final) 4)
  (:field "USAGE_NOTIFICATION" "I" (:public :static :final) 5)
  (:field "USAGE_NOTIFICATION_RINGTONE" "I" (:public :static :final) 6)
  (:field "USAGE_NOTIFICATION_COMMUNICATION_REQUEST" "I" (:public :static :final) 7)
  (:field "USAGE_NOTIFICATION_COMMUNICATION_INSTANT" "I" (:public :static :final) 8)
  (:field "USAGE_NOTIFICATION_COMMUNICATION_DELAYED" "I" (:public :static :final) 9)
  (:field "USAGE_NOTIFICATION_EVENT" "I" (:public :static :final) 10)
  (:field "USAGE_ASSISTANCE_ACCESSIBILITY" "I" (:public :static :final) 11)
  (:field "USAGE_ASSISTANCE_NAVIGATION_GUIDANCE" "I" (:public :static :final) 12)
  (:field "USAGE_ASSISTANCE_SONIFICATION" "I" (:public :static :final) 13)
  (:field "USAGE_GAME" "I" (:public :static :final) 14)
  (:field "USAGE_ASSISTANT" "I" (:public :static :final) 16)
  (:field "CONTENT_TYPE_UNKNOWN" "I" (:public :static :final) 0)
  (:field "CONTENT_TYPE_SPEECH" "I" (:public :static :final) 1)
  (:field "CONTENT_TYPE_MUSIC" "I" (:public :static :final) 2)
  (:field "CONTENT_TYPE_MOVIE" "I" (:public :static :final) 3)
  (:field "CONTENT_TYPE_SONIFICATION" "I" (:public :static :final) 4)
  (:field "FLAG_AUDIBILITY_ENFORCED" "I" (:public :static :final) 1)
  (:field "FLAG_HW_AV_SYNC" "I" (:public :static :final) 16)
  (:field "FLAG_LOW_LATENCY" "I" (:public :static :final) 256)
  (:field "ALLOW_CAPTURE_BY_ALL" "I" (:public :static :final) 1)
  (:field "ALLOW_CAPTURE_BY_SYSTEM" "I" (:public :static :final) 2)
  (:field "ALLOW_CAPTURE_BY_NONE" "I" (:public :static :final) 3)
  (:field "usage" "I" (:private :final))
  (:field "contentType" "I" (:private :final))
  (:field "flags" "I" (:private :final))
  (:field "legacyStream" "I" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(IIII)V" (usage content-type flags legacy-stream) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "usage" "I" usage)
    (java-set-field "contentType" "I" content-type)
    (java-set-field "flags" "I" flags)
    (java-set-field "legacyStream" "I" legacy-stream))
  (:method "getUsage" "()I" () (:public) (java-return (java-field "usage" "I")))
  (:method "getContentType" "()I" () (:public) (java-return (java-field "contentType" "I")))
  (:method "getFlags" "()I" () (:public) (java-return (java-field "flags" "I")))
  (:method "getVolumeControlStream" "()I" () (:public)
    (when (dex-if-ne (java-field "legacyStream" "I")
            (dex-sget "Landroid/media/AudioManager;" "USE_DEFAULT_STREAM_TYPE" "I"))
      (java-return (java-field "legacyStream" "I")))
    (java-return (block switch-1
                   (let ((%switch-2 (java-field "usage" "I")))
                     (tagbody
                       (dex-sparse-switch %switch-2 ((2) case-3) ((3) case-4) ((4) case-5) ((6) case-6)
                         ((5 7 8 9 10) case-7) ((11) case-8) ((13) case-9) (:default case-10))
                       case-3
                       (return-from switch-1 (dex-sget "Landroid/media/AudioManager;" "STREAM_VOICE_CALL" "I"))
                       case-4
                       (return-from switch-1 (dex-sget "Landroid/media/AudioManager;" "STREAM_DTMF" "I"))
                       case-5
                       (return-from switch-1 (dex-sget "Landroid/media/AudioManager;" "STREAM_ALARM" "I"))
                       case-6
                       (return-from switch-1 (dex-sget "Landroid/media/AudioManager;" "STREAM_RING" "I"))
                       case-7
                       (return-from switch-1 (dex-sget "Landroid/media/AudioManager;" "STREAM_NOTIFICATION"
                                               "I"))
                       case-8
                       (return-from switch-1 (dex-sget "Landroid/media/AudioManager;" "STREAM_ACCESSIBILITY"
                                               "I"))
                       case-9
                       (return-from switch-1 (dex-sget "Landroid/media/AudioManager;" "STREAM_SYSTEM" "I"))
                       case-10
                       (return-from switch-1 (dex-sget "Landroid/media/AudioManager;" "STREAM_MUSIC" "I")))))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (java-instance a :self o)
                                (dex-if-eq (dex-iget a :self "usage" "I") (java-field "usage" "I")))
                              (dex-if-eq (dex-iget a :self "contentType" "I") (java-field "contentType" "I")))
                            (dex-if-eq (dex-iget a :self "flags" "I") (java-field "flags" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hash" "([Ljava/lang/Object;)I"
                   (java-array "[Ljava/lang/Object;"
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "usage" "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "contentType" "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "flags" "I"))))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "AudioAttributes: usage=" ("I" (java-field "usage" "I")) " content="
                   ("I" (java-field "contentType" "I")) " flags=0x"
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                           "(I)Ljava/lang/String;" (java-field "flags" "I"))))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest f) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "usage" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "contentType" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "flags" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "legacyStream" "I")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/AudioAttributes$1;" "()V"))))
(java-class "Landroid/media/AudioAttributes$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/AudioAttributes.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/AudioAttributes;" (in) (:public)
    (java-return (java-new "Landroid/media/AudioAttributes;" "(IIII)V"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I"))))
  (:method "newArray" "(I)[Landroid/media/AudioAttributes;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/AudioAttributes;" size))))
(java-class "Landroid/media/AudioAttributes$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/media/AudioAttributes.java"
    :outer "Landroid/media/AudioAttributes;")
  (:field "usage" "I" (:private))
  (:field "contentType" "I" (:private))
  (:field "flags" "I" (:private))
  (:field "legacyStream" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "usage" "I" (dex-sget "Landroid/media/AudioAttributes;" "USAGE_UNKNOWN" "I"))
    (java-set-field "contentType" "I" (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_UNKNOWN" "I"))
    (java-set-field "legacyStream" "I" (dex-sget "Landroid/media/AudioManager;" "USE_DEFAULT_STREAM_TYPE" "I")))
  (:method "<init>" "(Landroid/media/AudioAttributes;)V" (aa) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "usage" "I" (dex-sget "Landroid/media/AudioAttributes;" "USAGE_UNKNOWN" "I"))
    (java-set-field "contentType" "I" (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_UNKNOWN" "I"))
    (java-set-field "legacyStream" "I" (dex-sget "Landroid/media/AudioManager;" "USE_DEFAULT_STREAM_TYPE" "I"))
    (java-set-field "usage" "I" (dex-iget aa "Landroid/media/AudioAttributes;" "usage" "I"))
    (java-set-field "contentType" "I" (dex-iget aa "Landroid/media/AudioAttributes;" "contentType" "I"))
    (java-set-field "flags" "I" (dex-iget aa "Landroid/media/AudioAttributes;" "flags" "I"))
    (java-set-field "legacyStream" "I" (dex-iget aa "Landroid/media/AudioAttributes;" "legacyStream" "I")))
  (:method "build" "()Landroid/media/AudioAttributes;" () (:public)
    (java-return (java-new "Landroid/media/AudioAttributes;" "(IIII)V" (java-field "usage" "I")
                   (java-field "contentType" "I") (java-field "flags" "I") (java-field "legacyStream" "I"))))
  (:method "setUsage" "(I)Landroid/media/AudioAttributes$Builder;" (usage) (:public)
    (java-set-field "usage" "I" usage)
    (java-return this))
  (:method "setContentType" "(I)Landroid/media/AudioAttributes$Builder;" (content-type) (:public)
    (java-set-field "contentType" "I" content-type)
    (java-return this))
  (:method "setFlags" "(I)Landroid/media/AudioAttributes$Builder;" (flags) (:public)
    (java-set-field "flags" "I" (dex-or-int (java-field "flags" "I") (dex-and-int flags 1023)))
    (java-return this))
  (:method "setAllowedCapturePolicy" "(I)Landroid/media/AudioAttributes$Builder;" (capture-policy) (:public)
    (java-return this))
  (:method "setHapticChannelsMuted" "(Z)Landroid/media/AudioAttributes$Builder;" (muted) (:public)
    (java-return this))
  (:method "setLegacyStreamType" "(I)Landroid/media/AudioAttributes$Builder;" (stream-type) (:public)
    (java-set-field "legacyStream" "I" stream-type)
    (block break-1
      (let ((%switch-2 stream-type))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((1) case-4) ((2) case-5) ((3) case-6) ((4) case-7)
            ((5) case-8) ((8) case-9) ((10) case-10) (:default case-11))
          case-3
          (java-set-field "contentType" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_SPEECH" "I"))
          (java-set-field "usage" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "USAGE_VOICE_COMMUNICATION" "I"))
          (return-from break-1)
          case-4
          (java-set-field "contentType" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_SONIFICATION" "I"))
          (java-set-field "usage" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "USAGE_ASSISTANCE_SONIFICATION" "I"))
          (return-from break-1)
          case-5
          (java-set-field "contentType" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_SONIFICATION" "I"))
          (java-set-field "usage" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "USAGE_NOTIFICATION_RINGTONE" "I"))
          (return-from break-1)
          case-6
          (java-set-field "contentType" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_MUSIC" "I"))
          (java-set-field "usage" "I" (dex-sget "Landroid/media/AudioAttributes;" "USAGE_MEDIA" "I"))
          (return-from break-1)
          case-7
          (java-set-field "contentType" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_SONIFICATION" "I"))
          (java-set-field "usage" "I" (dex-sget "Landroid/media/AudioAttributes;" "USAGE_ALARM" "I"))
          (return-from break-1)
          case-8
          (java-set-field "contentType" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_SONIFICATION" "I"))
          (java-set-field "usage" "I" (dex-sget "Landroid/media/AudioAttributes;" "USAGE_NOTIFICATION" "I"))
          (return-from break-1)
          case-9
          (java-set-field "contentType" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_SONIFICATION" "I"))
          (java-set-field "usage" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "USAGE_VOICE_COMMUNICATION_SIGNALLING" "I"))
          (return-from break-1)
          case-10
          (java-set-field "contentType" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_SPEECH" "I"))
          (java-set-field "usage" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "USAGE_ASSISTANCE_ACCESSIBILITY" "I"))
          (return-from break-1)
          case-11
          (java-set-field "contentType" "I"
            (dex-sget "Landroid/media/AudioAttributes;" "CONTENT_TYPE_UNKNOWN" "I"))
          (java-set-field "usage" "I" (dex-sget "Landroid/media/AudioAttributes;" "USAGE_UNKNOWN" "I"))
          (return-from break-1))))
    (java-return this)))
(java-class "Landroid/media/AudioDeviceCallback;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/media/AudioDeviceCallback.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onAudioDevicesAdded" "([Landroid/media/AudioDeviceInfo;)V" (added-devices) (:public))
  (:method "onAudioDevicesRemoved" "([Landroid/media/AudioDeviceInfo;)V" (removed-devices) (:public)))
(java-class "Landroid/media/AudioDeviceInfo;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/AudioDeviceInfo.java")
  (:field "TYPE_UNKNOWN" "I" (:public :static :final) 0)
  (:field "TYPE_BUILTIN_EARPIECE" "I" (:public :static :final) 1)
  (:field "TYPE_BUILTIN_SPEAKER" "I" (:public :static :final) 2)
  (:field "TYPE_WIRED_HEADSET" "I" (:public :static :final) 3)
  (:field "TYPE_WIRED_HEADPHONES" "I" (:public :static :final) 4)
  (:field "TYPE_LINE_ANALOG" "I" (:public :static :final) 5)
  (:field "TYPE_LINE_DIGITAL" "I" (:public :static :final) 6)
  (:field "TYPE_BLUETOOTH_SCO" "I" (:public :static :final) 7)
  (:field "TYPE_BLUETOOTH_A2DP" "I" (:public :static :final) 8)
  (:field "TYPE_HDMI" "I" (:public :static :final) 9)
  (:field "TYPE_HDMI_ARC" "I" (:public :static :final) 10)
  (:field "TYPE_USB_DEVICE" "I" (:public :static :final) 11)
  (:field "TYPE_USB_ACCESSORY" "I" (:public :static :final) 12)
  (:field "TYPE_DOCK" "I" (:public :static :final) 13)
  (:field "TYPE_FM" "I" (:public :static :final) 14)
  (:field "TYPE_BUILTIN_MIC" "I" (:public :static :final) 15)
  (:field "TYPE_FM_TUNER" "I" (:public :static :final) 16)
  (:field "TYPE_TV_TUNER" "I" (:public :static :final) 17)
  (:field "TYPE_TELEPHONY" "I" (:public :static :final) 18)
  (:field "TYPE_AUX_LINE" "I" (:public :static :final) 19)
  (:field "TYPE_IP" "I" (:public :static :final) 20)
  (:field "TYPE_BUS" "I" (:public :static :final) 21)
  (:field "TYPE_USB_HEADSET" "I" (:public :static :final) 22)
  (:field "TYPE_HEARING_AID" "I" (:public :static :final) 23)
  (:field "TYPE_BUILTIN_SPEAKER_SAFE" "I" (:public :static :final) 24)
  (:field "TYPE_REMOTE_SUBMIX" "I" (:public :static :final) 25)
  (:field "TYPE_BLE_HEADSET" "I" (:public :static :final) 26)
  (:field "TYPE_BLE_SPEAKER" "I" (:public :static :final) 27)
  (:field "TYPE_HDMI_EARC" "I" (:public :static :final) 29)
  (:field "TYPE_BLE_BROADCAST" "I" (:public :static :final) 30)
  (:field "id" "I" (:private :final))
  (:field "type" "I" (:private :final))
  (:field "sink" "Z" (:private :final))
  (:method "<init>" "(IIZ)V" (id type sink) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "id" "I" id)
    (java-set-field "type" "I" type)
    (java-set-field "sink" "Z" sink))
  (:method "getId" "()I" () (:public) (java-return (java-field "id" "I")))
  (:method "getType" "()I" () (:public) (java-return (java-field "type" "I")))
  (:method "isSink" "()Z" () (:public) (java-return (java-field "sink" "Z")))
  (:method "isSource" "()Z" () (:public) (java-return (b2i (not (dex-if-nez (java-field "sink" "Z"))))))
  (:method "getProductName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-const-string "ScarletNX")))
  (:method "getAddress" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "")))
  (:method "getSampleRates" "()[I" () (:public)
    (java-return (java-array "[I" (dex-sget "Landroid/media/AudioTrack;" "NATIVE_RATE" "I"))))
  (:method "getChannelCounts" "()[I" () (:public) (java-return (java-array "[I" 1 2)))
  (:method "getEncodings" "()[I" () (:public) (java-return (java-array "[I" 2 4))))
(java-class "Landroid/media/AudioFocusRequest;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/AudioFocusRequest.java")
  (:field "focusGain" "I" (:private :final))
  (:field "attributes" "Landroid/media/AudioAttributes;" (:private :final))
  (:field "listener" "Landroid/media/AudioManager$OnAudioFocusChangeListener;" (:private :final))
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:field "delayed" "Z" (:private :final))
  (:field "pauses" "Z" (:private :final))
  (:field "locks" "Z" (:private :final))
  (:method "<init>" "(Landroid/media/AudioFocusRequest$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "focusGain" "I" (dex-iget b "Landroid/media/AudioFocusRequest$Builder;" "focusGain" "I"))
    (java-set-field "attributes" "Landroid/media/AudioAttributes;"
      (dex-iget-object b "Landroid/media/AudioFocusRequest$Builder;" "attributes"
        "Landroid/media/AudioAttributes;"))
    (java-set-field "listener" "Landroid/media/AudioManager$OnAudioFocusChangeListener;"
      (dex-iget-object b "Landroid/media/AudioFocusRequest$Builder;" "listener"
        "Landroid/media/AudioManager$OnAudioFocusChangeListener;"))
    (java-set-field "handler" "Landroid/os/Handler;"
      (dex-iget-object b "Landroid/media/AudioFocusRequest$Builder;" "handler" "Landroid/os/Handler;"))
    (java-set-field "delayed" "Z"
      (dex-iget-boolean b "Landroid/media/AudioFocusRequest$Builder;" "delayed" "Z"))
    (java-set-field "pauses" "Z" (dex-iget-boolean b "Landroid/media/AudioFocusRequest$Builder;" "pauses" "Z"))
    (java-set-field "locks" "Z" (dex-iget-boolean b "Landroid/media/AudioFocusRequest$Builder;" "locks" "Z")))
  (:method "getFocusGain" "()I" () (:public) (java-return (java-field "focusGain" "I")))
  (:method "getAudioAttributes" "()Landroid/media/AudioAttributes;" () (:public)
    (java-return (java-field "attributes" "Landroid/media/AudioAttributes;")))
  (:method "acceptsDelayedFocusGain" "()Z" () (:public) (java-return (java-field "delayed" "Z")))
  (:method "willPauseWhenDucked" "()Z" () (:public) (java-return (java-field "pauses" "Z")))
  (:method "locksFocus" "()Z" () (:public) (java-return (java-field "locks" "Z"))))
(java-class "Landroid/media/AudioFocusRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/media/AudioFocusRequest.java"
    :outer "Landroid/media/AudioFocusRequest;")
  (:field "focusGain" "I" (:private))
  (:field "attributes" "Landroid/media/AudioAttributes;" (:private))
  (:field "listener" "Landroid/media/AudioManager$OnAudioFocusChangeListener;" (:private))
  (:field "handler" "Landroid/os/Handler;" (:private))
  (:field "delayed" "Z" (:private))
  (:field "pauses" "Z" (:private))
  (:field "locks" "Z" (:private))
  (:method "<init>" "(I)V" (focus-gain) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "attributes" "Landroid/media/AudioAttributes;"
      (dex-invoke-virtual (java-new "Landroid/media/AudioAttributes$Builder;" "()V")
        "Landroid/media/AudioAttributes$Builder;" "build" "()Landroid/media/AudioAttributes;"))
    (dex-invoke-virtual this :self "setFocusGain" "(I)Landroid/media/AudioFocusRequest$Builder;" focus-gain))
  (:method "<init>" "(Landroid/media/AudioFocusRequest;)V" (request) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "attributes" "Landroid/media/AudioAttributes;"
      (dex-invoke-virtual (java-new "Landroid/media/AudioAttributes$Builder;" "()V")
        "Landroid/media/AudioAttributes$Builder;" "build" "()Landroid/media/AudioAttributes;"))
    (java-set-field "focusGain" "I" (dex-iget request "Landroid/media/AudioFocusRequest;" "focusGain" "I"))
    (java-set-field "attributes" "Landroid/media/AudioAttributes;"
      (dex-iget-object request "Landroid/media/AudioFocusRequest;" "attributes"
        "Landroid/media/AudioAttributes;"))
    (java-set-field "listener" "Landroid/media/AudioManager$OnAudioFocusChangeListener;"
      (dex-iget-object request "Landroid/media/AudioFocusRequest;" "listener"
        "Landroid/media/AudioManager$OnAudioFocusChangeListener;"))
    (java-set-field "handler" "Landroid/os/Handler;"
      (dex-iget-object request "Landroid/media/AudioFocusRequest;" "handler" "Landroid/os/Handler;"))
    (java-set-field "delayed" "Z" (dex-iget-boolean request "Landroid/media/AudioFocusRequest;" "delayed" "Z"))
    (java-set-field "pauses" "Z" (dex-iget-boolean request "Landroid/media/AudioFocusRequest;" "pauses" "Z"))
    (java-set-field "locks" "Z" (dex-iget-boolean request "Landroid/media/AudioFocusRequest;" "locks" "Z")))
  (:method "setFocusGain" "(I)Landroid/media/AudioFocusRequest$Builder;" (focus-gain) (:public)
    (when (or
            (dex-if-lt focus-gain (dex-sget "Landroid/media/AudioManager;" "AUDIOFOCUS_GAIN" "I"))
            (dex-if-gt focus-gain (dex-sget "Landroid/media/AudioManager;"
                                    "AUDIOFOCUS_GAIN_TRANSIENT_EXCLUSIVE" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Illegal audio focus gain type " ("I" focus-gain)))))
    (java-set-field "focusGain" "I" focus-gain)
    (java-return this))
  (:method "setOnAudioFocusChangeListener"
      "(Landroid/media/AudioManager$OnAudioFocusChangeListener;)Landroid/media/AudioFocusRequest$Builder;"
      (listener) (:public)
    (when (dex-if-eqz listener)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Illegal null focus listener"))))
    (java-set-field "listener" "Landroid/media/AudioManager$OnAudioFocusChangeListener;" listener)
    (java-set-field "handler" "Landroid/os/Handler;" 0)
    (java-return this))
  (:method "setOnAudioFocusChangeListener"
      "(Landroid/media/AudioManager$OnAudioFocusChangeListener;Landroid/os/Handler;)Landroid/media/AudioFocusRequest$Builder;"
      (listener handler) (:public)
    (when (or (dex-if-eqz listener) (dex-if-eqz handler))
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Illegal null focus listener or handler"))))
    (java-set-field "listener" "Landroid/media/AudioManager$OnAudioFocusChangeListener;" listener)
    (java-set-field "handler" "Landroid/os/Handler;" handler)
    (java-return this))
  (:method "setAudioAttributes" "(Landroid/media/AudioAttributes;)Landroid/media/AudioFocusRequest$Builder;"
      (attributes) (:public)
    (when (dex-if-eqz attributes)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Illegal null AudioAttributes"))))
    (java-set-field "attributes" "Landroid/media/AudioAttributes;" attributes)
    (java-return this))
  (:method "setWillPauseWhenDucked" "(Z)Landroid/media/AudioFocusRequest$Builder;" (pause-on-duck) (:public)
    (java-set-field "pauses" "Z" pause-on-duck)
    (java-return this))
  (:method "setAcceptsDelayedFocusGain" "(Z)Landroid/media/AudioFocusRequest$Builder;"
      (accepts-delayed-focus-gain) (:public)
    (java-set-field "delayed" "Z" accepts-delayed-focus-gain)
    (java-return this))
  (:method "setForceDucking" "(Z)Landroid/media/AudioFocusRequest$Builder;" (force-ducking) (:public)
    (java-return this))
  (:method "build" "()Landroid/media/AudioFocusRequest;" () (:public)
    (when (and
            (or (dex-if-nez (java-field "delayed" "Z")) (dex-if-nez (java-field "pauses" "Z")))
            (dex-if-eqz (java-field "listener" "Landroid/media/AudioManager$OnAudioFocusChangeListener;")))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Can't use delayed focus or pause on duck without a listener"))))
    (java-return (java-new "Landroid/media/AudioFocusRequest;" "(Landroid/media/AudioFocusRequest$Builder;)V"
                   this))))
(java-class "Landroid/media/AudioFormat;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/media/AudioFormat.java")
  (:field "ENCODING_INVALID" "I" (:public :static :final) 0)
  (:field "ENCODING_DEFAULT" "I" (:public :static :final) 1)
  (:field "ENCODING_PCM_16BIT" "I" (:public :static :final) 2)
  (:field "ENCODING_PCM_8BIT" "I" (:public :static :final) 3)
  (:field "ENCODING_PCM_FLOAT" "I" (:public :static :final) 4)
  (:field "ENCODING_AC3" "I" (:public :static :final) 5)
  (:field "ENCODING_E_AC3" "I" (:public :static :final) 6)
  (:field "ENCODING_DTS" "I" (:public :static :final) 7)
  (:field "ENCODING_DTS_HD" "I" (:public :static :final) 8)
  (:field "ENCODING_MP3" "I" (:public :static :final) 9)
  (:field "ENCODING_AAC_LC" "I" (:public :static :final) 10)
  (:field "ENCODING_AAC_HE_V1" "I" (:public :static :final) 11)
  (:field "ENCODING_AAC_HE_V2" "I" (:public :static :final) 12)
  (:field "ENCODING_IEC61937" "I" (:public :static :final) 13)
  (:field "ENCODING_DOLBY_TRUEHD" "I" (:public :static :final) 14)
  (:field "ENCODING_AAC_ELD" "I" (:public :static :final) 15)
  (:field "ENCODING_AAC_XHE" "I" (:public :static :final) 16)
  (:field "ENCODING_AC4" "I" (:public :static :final) 17)
  (:field "ENCODING_E_AC3_JOC" "I" (:public :static :final) 18)
  (:field "ENCODING_DOLBY_MAT" "I" (:public :static :final) 19)
  (:field "ENCODING_OPUS" "I" (:public :static :final) 20)
  (:field "ENCODING_PCM_24BIT_PACKED" "I" (:public :static :final) 21)
  (:field "ENCODING_PCM_32BIT" "I" (:public :static :final) 22)
  (:field "SAMPLE_RATE_UNSPECIFIED" "I" (:public :static :final) 0)
  (:field "CHANNEL_INVALID" "I" (:public :static :final) 0)
  (:field "CHANNEL_OUT_DEFAULT" "I" (:public :static :final) 1)
  (:field "CHANNEL_OUT_FRONT_LEFT" "I" (:public :static :final) 4)
  (:field "CHANNEL_OUT_FRONT_RIGHT" "I" (:public :static :final) 8)
  (:field "CHANNEL_OUT_FRONT_CENTER" "I" (:public :static :final) 16)
  (:field "CHANNEL_OUT_LOW_FREQUENCY" "I" (:public :static :final) 32)
  (:field "CHANNEL_OUT_BACK_LEFT" "I" (:public :static :final) 64)
  (:field "CHANNEL_OUT_BACK_RIGHT" "I" (:public :static :final) 128)
  (:field "CHANNEL_OUT_MONO" "I" (:public :static :final) 4)
  (:field "CHANNEL_OUT_STEREO" "I" (:public :static :final) 12)
  (:field "CHANNEL_OUT_QUAD" "I" (:public :static :final) 204)
  (:field "CHANNEL_OUT_5POINT1" "I" (:public :static :final) 252)
  (:field "CHANNEL_IN_DEFAULT" "I" (:public :static :final) 1)
  (:field "CHANNEL_IN_LEFT" "I" (:public :static :final) 4)
  (:field "CHANNEL_IN_RIGHT" "I" (:public :static :final) 8)
  (:field "CHANNEL_IN_FRONT" "I" (:public :static :final) 16)
  (:field "CHANNEL_IN_BACK" "I" (:public :static :final) 32)
  (:field "CHANNEL_IN_MONO" "I" (:public :static :final) 16)
  (:field "CHANNEL_IN_STEREO" "I" (:public :static :final) 12)
  (:field "encoding" "I" (:private :final))
  (:field "sampleRate" "I" (:private :final))
  (:field "channelMask" "I" (:private :final))
  (:field "channelIndexMask" "I" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(IIII)V" (encoding sample-rate channel-mask channel-index-mask) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "encoding" "I" encoding)
    (java-set-field "sampleRate" "I" sample-rate)
    (java-set-field "channelMask" "I" channel-mask)
    (java-set-field "channelIndexMask" "I" channel-index-mask))
  (:method "getEncoding" "()I" () (:public) (java-return (java-field "encoding" "I")))
  (:method "getSampleRate" "()I" () (:public) (java-return (java-field "sampleRate" "I")))
  (:method "getChannelMask" "()I" () (:public) (java-return (java-field "channelMask" "I")))
  (:method "getChannelIndexMask" "()I" () (:public) (java-return (java-field "channelIndexMask" "I")))
  (:method "getChannelCount" "()I" () (:public)
    (let ((n (dex-invoke-static "Ljava/lang/Integer;" "bitCount" "(I)I" (java-field "channelIndexMask" "I"))))
      (java-return (if (dex-if-nez n)
                     n
                     (dex-invoke-static "Ljava/lang/Integer;" "bitCount" "(I)I" (java-field "channelMask" "I"))))))
  (:method "getFrameSizeInBytes" "()I" () (:public)
    (let ((sample (block switch-1
                    (let ((%switch-2 (java-field "encoding" "I")))
                      (tagbody
                        (dex-sparse-switch %switch-2 ((3) case-3) ((2 1) case-4) ((21) case-5) ((4 22) case-6)
                          (:default case-7))
                        case-3
                        (return-from switch-1 1)
                        case-4
                        (return-from switch-1 2)
                        case-5
                        (return-from switch-1 3)
                        case-6
                        (return-from switch-1 4)
                        case-7
                        (return-from switch-1 0))))))
      (java-return (if (dex-if-nez sample)
                     (dex-mul-int sample (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 1
                                           (dex-invoke-virtual this :self "getChannelCount" "()I")))
                     1))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((f 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (and
                                  (java-instance f :self o)
                                  (dex-if-eq (dex-iget f :self "encoding" "I") (java-field "encoding" "I")))
                                (dex-if-eq (dex-iget f :self "sampleRate" "I") (java-field "sampleRate" "I")))
                              (dex-if-eq (dex-iget f :self "channelMask" "I") (java-field "channelMask" "I")))
                            (dex-if-eq (dex-iget f :self "channelIndexMask" "I")
                              (java-field "channelIndexMask" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hash" "([Ljava/lang/Object;)I"
                   (java-array "[Ljava/lang/Object;"
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "encoding" "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "sampleRate" "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "channelMask" "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "channelIndexMask" "I"))))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "AudioFormat: props=0, enc=" ("I" (java-field "encoding" "I")) ", chan=0x"
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                           "(I)Ljava/lang/String;" (java-field "channelMask" "I")))
                   ", chan_index=0x"
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                           "(I)Ljava/lang/String;" (java-field "channelIndexMask" "I")))
                   ", rate=" ("I" (java-field "sampleRate" "I")))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "encoding" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "sampleRate" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "channelMask" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "channelIndexMask" "I")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/AudioFormat$1;" "()V"))))
(java-class "Landroid/media/AudioFormat$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/AudioFormat.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/AudioFormat;" (in) (:public)
    (java-return (java-new "Landroid/media/AudioFormat;" "(IIII)V"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I"))))
  (:method "newArray" "(I)[Landroid/media/AudioFormat;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/AudioFormat;" size))))
(java-class "Landroid/media/AudioFormat$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/media/AudioFormat.java"
    :outer "Landroid/media/AudioFormat;")
  (:field "encoding" "I" (:private))
  (:field "sampleRate" "I" (:private))
  (:field "channelMask" "I" (:private))
  (:field "channelIndexMask" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "encoding" "I" (dex-sget "Landroid/media/AudioFormat;" "ENCODING_INVALID" "I"))
    (java-set-field "sampleRate" "I" (dex-sget "Landroid/media/AudioFormat;" "SAMPLE_RATE_UNSPECIFIED" "I"))
    (java-set-field "channelMask" "I" (dex-sget "Landroid/media/AudioFormat;" "CHANNEL_INVALID" "I")))
  (:method "<init>" "(Landroid/media/AudioFormat;)V" (af) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "encoding" "I" (dex-sget "Landroid/media/AudioFormat;" "ENCODING_INVALID" "I"))
    (java-set-field "sampleRate" "I" (dex-sget "Landroid/media/AudioFormat;" "SAMPLE_RATE_UNSPECIFIED" "I"))
    (java-set-field "channelMask" "I" (dex-sget "Landroid/media/AudioFormat;" "CHANNEL_INVALID" "I"))
    (java-set-field "encoding" "I" (dex-iget af "Landroid/media/AudioFormat;" "encoding" "I"))
    (java-set-field "sampleRate" "I" (dex-iget af "Landroid/media/AudioFormat;" "sampleRate" "I"))
    (java-set-field "channelMask" "I" (dex-iget af "Landroid/media/AudioFormat;" "channelMask" "I"))
    (java-set-field "channelIndexMask" "I" (dex-iget af "Landroid/media/AudioFormat;" "channelIndexMask" "I")))
  (:method "setEncoding" "(I)Landroid/media/AudioFormat$Builder;" (encoding) (:public)
    (when (dex-if-eq encoding (dex-sget "Landroid/media/AudioFormat;" "ENCODING_DEFAULT" "I"))
      (setq encoding (dex-sget "Landroid/media/AudioFormat;" "ENCODING_PCM_16BIT" "I")))
    (when (or
            (dex-if-lt encoding (dex-sget "Landroid/media/AudioFormat;" "ENCODING_PCM_16BIT" "I"))
            (dex-if-gt encoding (dex-sget "Landroid/media/AudioFormat;" "ENCODING_PCM_32BIT" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Invalid encoding " ("I" encoding)))))
    (java-set-field "encoding" "I" encoding)
    (java-return this))
  (:method "setSampleRate" "(I)Landroid/media/AudioFormat$Builder;" (sample-rate) (:public)
    (when (and
            (or (dex-if-lt sample-rate 4000) (dex-if-gt sample-rate 192000))
            (dex-if-ne sample-rate (dex-sget "Landroid/media/AudioFormat;" "SAMPLE_RATE_UNSPECIFIED" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Invalid sample rate " ("I" sample-rate)))))
    (java-set-field "sampleRate" "I" sample-rate)
    (java-return this))
  (:method "setChannelMask" "(I)Landroid/media/AudioFormat$Builder;" (channel-mask) (:public)
    (when (dex-if-eq channel-mask (dex-sget "Landroid/media/AudioFormat;" "CHANNEL_INVALID" "I"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Invalid zero channel mask"))))
    (java-set-field "channelMask" "I" channel-mask)
    (java-return this))
  (:method "setChannelIndexMask" "(I)Landroid/media/AudioFormat$Builder;" (channel-index-mask) (:public)
    (when (dex-if-eqz channel-index-mask)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Invalid zero channel index mask"))))
    (java-set-field "channelIndexMask" "I" channel-index-mask)
    (java-return this))
  (:method "build" "()Landroid/media/AudioFormat;" () (:public)
    (java-return (java-new "Landroid/media/AudioFormat;" "(IIII)V" (java-field "encoding" "I")
                   (java-field "sampleRate" "I") (java-field "channelMask" "I")
                   (java-field "channelIndexMask" "I")))))
(java-class "Landroid/media/AudioManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/media/AudioManager.java")
  (:field "STREAM_VOICE_CALL" "I" (:public :static :final) 0)
  (:field "STREAM_SYSTEM" "I" (:public :static :final) 1)
  (:field "STREAM_RING" "I" (:public :static :final) 2)
  (:field "STREAM_MUSIC" "I" (:public :static :final) 3)
  (:field "STREAM_ALARM" "I" (:public :static :final) 4)
  (:field "STREAM_NOTIFICATION" "I" (:public :static :final) 5)
  (:field "STREAM_DTMF" "I" (:public :static :final) 8)
  (:field "STREAM_ACCESSIBILITY" "I" (:public :static :final) 10)
  (:field "USE_DEFAULT_STREAM_TYPE" "I" (:public :static :final) -2147483648)
  (:field "ADJUST_RAISE" "I" (:public :static :final) 1)
  (:field "ADJUST_LOWER" "I" (:public :static :final) -1)
  (:field "ADJUST_SAME" "I" (:public :static :final) 0)
  (:field "ADJUST_MUTE" "I" (:public :static :final) -100)
  (:field "ADJUST_UNMUTE" "I" (:public :static :final) 100)
  (:field "ADJUST_TOGGLE_MUTE" "I" (:public :static :final) 101)
  (:field "FLAG_SHOW_UI" "I" (:public :static :final) 1)
  (:field "FLAG_ALLOW_RINGER_MODES" "I" (:public :static :final) 2)
  (:field "FLAG_PLAY_SOUND" "I" (:public :static :final) 4)
  (:field "FLAG_REMOVE_SOUND_AND_VIBRATE" "I" (:public :static :final) 8)
  (:field "FLAG_VIBRATE" "I" (:public :static :final) 16)
  (:field "RINGER_MODE_SILENT" "I" (:public :static :final) 0)
  (:field "RINGER_MODE_VIBRATE" "I" (:public :static :final) 1)
  (:field "RINGER_MODE_NORMAL" "I" (:public :static :final) 2)
  (:field "MODE_INVALID" "I" (:public :static :final) -2)
  (:field "MODE_CURRENT" "I" (:public :static :final) -1)
  (:field "MODE_NORMAL" "I" (:public :static :final) 0)
  (:field "MODE_RINGTONE" "I" (:public :static :final) 1)
  (:field "MODE_IN_CALL" "I" (:public :static :final) 2)
  (:field "MODE_IN_COMMUNICATION" "I" (:public :static :final) 3)
  (:field "MODE_CALL_SCREENING" "I" (:public :static :final) 4)
  (:field "AUDIOFOCUS_NONE" "I" (:public :static :final) 0)
  (:field "AUDIOFOCUS_GAIN" "I" (:public :static :final) 1)
  (:field "AUDIOFOCUS_GAIN_TRANSIENT" "I" (:public :static :final) 2)
  (:field "AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK" "I" (:public :static :final) 3)
  (:field "AUDIOFOCUS_GAIN_TRANSIENT_EXCLUSIVE" "I" (:public :static :final) 4)
  (:field "AUDIOFOCUS_LOSS" "I" (:public :static :final) -1)
  (:field "AUDIOFOCUS_LOSS_TRANSIENT" "I" (:public :static :final) -2)
  (:field "AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK" "I" (:public :static :final) -3)
  (:field "AUDIOFOCUS_REQUEST_FAILED" "I" (:public :static :final) 0)
  (:field "AUDIOFOCUS_REQUEST_GRANTED" "I" (:public :static :final) 1)
  (:field "AUDIOFOCUS_REQUEST_DELAYED" "I" (:public :static :final) 2)
  (:field "GET_DEVICES_INPUTS" "I" (:public :static :final) 1)
  (:field "GET_DEVICES_OUTPUTS" "I" (:public :static :final) 2)
  (:field "GET_DEVICES_ALL" "I" (:public :static :final) 3)
  (:field "FX_KEY_CLICK" "I" (:public :static :final) 0)
  (:field "FX_FOCUS_NAVIGATION_UP" "I" (:public :static :final) 1)
  (:field "FX_FOCUS_NAVIGATION_DOWN" "I" (:public :static :final) 2)
  (:field "FX_FOCUS_NAVIGATION_LEFT" "I" (:public :static :final) 3)
  (:field "FX_FOCUS_NAVIGATION_RIGHT" "I" (:public :static :final) 4)
  (:field "FX_KEYPRESS_STANDARD" "I" (:public :static :final) 5)
  (:field "FX_KEYPRESS_SPACEBAR" "I" (:public :static :final) 6)
  (:field "FX_KEYPRESS_DELETE" "I" (:public :static :final) 7)
  (:field "FX_KEYPRESS_RETURN" "I" (:public :static :final) 8)
  (:field "FX_KEYPRESS_INVALID" "I" (:public :static :final) 9)
  (:field "ERROR" "I" (:public :static :final) -1)
  (:field "ERROR_DEAD_OBJECT" "I" (:public :static :final) -6)
  (:field "AUDIO_SESSION_ID_GENERATE" "I" (:public :static :final) 0)
  (:field "ACTION_AUDIO_BECOMING_NOISY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.AUDIO_BECOMING_NOISY"))
  (:field "ACTION_HEADSET_PLUG" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.HEADSET_PLUG"))
  (:field "ACTION_SCO_AUDIO_STATE_UPDATED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.ACTION_SCO_AUDIO_STATE_UPDATED"))
  (:field "RINGER_MODE_CHANGED_ACTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.RINGER_MODE_CHANGED"))
  (:field "EXTRA_SCO_AUDIO_STATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.extra.SCO_AUDIO_STATE"))
  (:field "PROPERTY_OUTPUT_SAMPLE_RATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.property.OUTPUT_SAMPLE_RATE"))
  (:field "PROPERTY_OUTPUT_FRAMES_PER_BUFFER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.property.OUTPUT_FRAMES_PER_BUFFER"))
  (:field "PROPERTY_SUPPORT_MIC_NEAR_ULTRASOUND" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.property.SUPPORT_MIC_NEAR_ULTRASOUND"))
  (:field "PROPERTY_SUPPORT_SPEAKER_NEAR_ULTRASOUND" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.property.SUPPORT_SPEAKER_NEAR_ULTRASOUND"))
  (:field "MAX" "[I" (:private :static :final))
  (:field "volume" "[I" (:private :static :final))
  (:field "muted" "[Z" (:private :static :final))
  (:field "mode" "I" (:private :static))
  (:field "micMute" "Z" (:private :static))
  (:field "speakerphone" "Z" (:private :static))
  (:field "SPEAKER" "Landroid/media/AudioDeviceInfo;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "stream" "(I)I" (stream-type) (:private :static)
    (when (or
            (dex-if-ltz stream-type)
            (dex-if-ge stream-type (dex-array-length (dex-sget-object :self "MAX" "[I"))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Bad stream type " ("I" stream-type)))))
    (java-return stream-type))
  (:method "getStreamMaxVolume" "(I)I" (stream-type) (:public)
    (java-return (dex-aget (dex-sget-object :self "MAX" "[I")
                   (dex-invoke-static :self "stream" "(I)I" stream-type))))
  (:method "getStreamMinVolume" "(I)I" (stream-type) (:public)
    (dex-invoke-static :self "stream" "(I)I" stream-type)
    (java-return (if (dex-if-eq stream-type (dex-sget :self "STREAM_VOICE_CALL" "I")) 1 0)))
  (:method "getStreamVolume" "(I)I" (stream-type) (:public)
    (let ((%monitor-1 (dex-sget-object :self "volume" "[I")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (if (dex-if-nez (dex-aget-boolean (dex-sget-object :self "muted" "[Z")
                                       (dex-invoke-static :self "stream" "(I)I" stream-type)))
                       0
                       (dex-aget (dex-sget-object :self "volume" "[I") stream-type)))
        (dex-monitor-exit %monitor-1))))
  (:method "isStreamMute" "(I)Z" (stream-type) (:public)
    (let ((%monitor-1 (dex-sget-object :self "volume" "[I")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-aget-boolean (dex-sget-object :self "muted" "[Z")
                       (dex-invoke-static :self "stream" "(I)I" stream-type)))
        (dex-monitor-exit %monitor-1))))
  (:method "setStreamVolume" "(III)V" (stream-type index flags) (:public)
    (let ((%monitor-1 (dex-sget-object :self "volume" "[I")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let* ((%array-2 (dex-sget-object :self "volume" "[I"))
               (%index-3 (dex-invoke-static :self "stream" "(I)I" stream-type)))
          (dex-aput %array-2 %index-3
            (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
              (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" index
                (dex-aget (dex-sget-object :self "MAX" "[I") stream-type)))))
        (dex-monitor-exit %monitor-1))))
  (:method "adjustStreamVolume" "(III)V" (stream-type direction flags) (:public)
    (let ((%monitor-1 (dex-sget-object :self "volume" "[I")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let ((s (dex-invoke-static :self "stream" "(I)I" stream-type)))
          (block break-2
            (let ((%switch-3 direction))
              (tagbody
                (dex-sparse-switch %switch-3 ((1 -1) case-4) ((-100) case-9) ((100) case-12) ((101) case-15)
                  ((0) case-18) (:default case-19))
                case-4
                (let* ((%array-5 (dex-sget-object :self "muted" "[Z")) (%index-6 s))
                  (dex-aput-boolean %array-5 %index-6 0))
                (let* ((%array-7 (dex-sget-object :self "volume" "[I")) (%index-8 s))
                  (dex-aput %array-7 %index-8
                    (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                      (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                        (dex-add-int (dex-aget (dex-sget-object :self "volume" "[I") s) direction)
                        (dex-aget (dex-sget-object :self "MAX" "[I") s)))))
                (return-from break-2)
                case-9
                (let* ((%array-10 (dex-sget-object :self "muted" "[Z")) (%index-11 s))
                  (dex-aput-boolean %array-10 %index-11 1))
                (return-from break-2)
                case-12
                (let* ((%array-13 (dex-sget-object :self "muted" "[Z")) (%index-14 s))
                  (dex-aput-boolean %array-13 %index-14 0))
                (return-from break-2)
                case-15
                (let* ((%array-16 (dex-sget-object :self "muted" "[Z")) (%index-17 s))
                  (dex-aput-boolean %array-16 %index-17
                    (b2i (not (dex-if-nez (dex-aget-boolean (dex-sget-object :self "muted" "[Z") s))))))
                (return-from break-2)
                case-18
                (return-from break-2)
                case-19
                (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                             (java-string "Bad direction " ("I" direction))))
                (return-from break-2)))))
        (dex-monitor-exit %monitor-1))))
  (:method "adjustVolume" "(II)V" (direction flags) (:public)
    (dex-invoke-virtual this :self "adjustStreamVolume" "(III)V" (dex-sget :self "STREAM_MUSIC" "I") direction
      flags))
  (:method "adjustSuggestedStreamVolume" "(III)V" (direction suggested-stream-type flags) (:public)
    (dex-invoke-virtual this :self "adjustStreamVolume" "(III)V"
      (if (dex-if-eq suggested-stream-type (dex-sget :self "USE_DEFAULT_STREAM_TYPE" "I"))
        (dex-sget :self "STREAM_MUSIC" "I")
        suggested-stream-type) direction flags))
  (:method "getRingerMode" "()I" () (:public) (java-return (dex-sget :self "RINGER_MODE_NORMAL" "I")))
  (:method "setRingerMode" "(I)V" (ringer-mode) (:public))
  (:method "getMode" "()I" () (:public) (java-return (dex-sget :self "mode" "I")))
  (:method "setMode" "(I)V" (mode) (:public) (dex-sput :self "mode" "I" mode))
  (:method "isMusicActive" "()Z" () (:public) (java-return 0))
  (:method "isVolumeFixed" "()Z" () (:public) (java-return 0))
  (:method "getDevices" "(I)[Landroid/media/AudioDeviceInfo;" (flags) (:public)
    (java-return (if (dex-if-nez (dex-and-int flags (dex-sget :self "GET_DEVICES_OUTPUTS" "I")))
                   (java-array "[Landroid/media/AudioDeviceInfo;"
                     (dex-sget-object :self "SPEAKER" "Landroid/media/AudioDeviceInfo;"))
                   (dex-new-array "[Landroid/media/AudioDeviceInfo;" 0))))
  (:method "registerAudioDeviceCallback" "(Landroid/media/AudioDeviceCallback;Landroid/os/Handler;)V"
      (callback handler) (:public)
    (when (dex-if-eqz callback)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Illegal null AudioDeviceCallback argument"))))
    (let ((h (if (dex-if-nez handler)
               handler
               (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                 (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))))
      (let ((devices (dex-invoke-virtual this :self "getDevices" "(I)[Landroid/media/AudioDeviceInfo;"
                       (dex-sget :self "GET_DEVICES_ALL" "I"))))
        (dex-invoke-virtual h "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-static :self "lambda$registerAudioDeviceCallback$0"
              "(Landroid/media/AudioDeviceCallback;[Landroid/media/AudioDeviceInfo;)V") callback devices)))))
  (:method "unregisterAudioDeviceCallback" "(Landroid/media/AudioDeviceCallback;)V" (callback) (:public))
  (:method "getParameters" "(Ljava/lang/String;)Ljava/lang/String;" (keys) (:public)
    (java-return (dex-const-string "")))
  (:method "setParameters" "(Ljava/lang/String;)V" (key-value-pairs) (:public))
  (:method "getProperty" "(Ljava/lang/String;)Ljava/lang/String;" (key) (:public)
    (java-return (block switch-1
                   (let ((%switch-2 key))
                     (tagbody
                       (dex-string-switch %switch-2 (("android.media.property.OUTPUT_SAMPLE_RATE") case-3)
                         (("android.media.property.OUTPUT_FRAMES_PER_BUFFER") case-4)
                         (("android.media.property.SUPPORT_MIC_NEAR_ULTRASOUND"
                            "android.media.property.SUPPORT_SPEAKER_NEAR_ULTRASOUND")
                          case-5) (:default case-6))
                       case-3
                       (return-from switch-1 (dex-invoke-static "Ljava/lang/Integer;" "toString"
                                               "(I)Ljava/lang/String;"
                                               (dex-sget "Landroid/media/AudioTrack;" "NATIVE_RATE" "I")))
                       case-4
                       (return-from switch-1 (dex-const-string "256"))
                       case-5
                       (return-from switch-1 (dex-const-string "false"))
                       case-6
                       (return-from switch-1 0))))))
  (:method "generateAudioSessionId" "()I" () (:public)
    (java-return (dex-invoke-static "Landroid/media/AudioTrack;" "newSessionId" "()I")))
  (:method "isMicrophoneMute" "()Z" () (:public) (java-return (dex-sget-boolean :self "micMute" "Z")))
  (:method "setMicrophoneMute" "(Z)V" (on) (:public) (dex-sput-boolean :self "micMute" "Z" on))
  (:method "isSpeakerphoneOn" "()Z" () (:public) (java-return (dex-sget-boolean :self "speakerphone" "Z")))
  (:method "setSpeakerphoneOn" "(Z)V" (on) (:public) (dex-sput-boolean :self "speakerphone" "Z" on))
  (:method "isWiredHeadsetOn" "()Z" () (:public) (java-return 0))
  (:method "setWiredHeadsetOn" "(Z)V" (on) (:public))
  (:method "isBluetoothA2dpOn" "()Z" () (:public) (java-return 0))
  (:method "isBluetoothScoOn" "()Z" () (:public) (java-return 0))
  (:method "isBluetoothScoAvailableOffCall" "()Z" () (:public) (java-return 0))
  (:method "setBluetoothScoOn" "(Z)V" (on) (:public))
  (:method "startBluetoothSco" "()V" () (:public))
  (:method "stopBluetoothSco" "()V" () (:public))
  (:method "playSoundEffect" "(I)V" (effect-type) (:public))
  (:method "playSoundEffect" "(IF)V" (effect-type volume) (:public))
  (:method "loadSoundEffects" "()V" () (:public))
  (:method "unloadSoundEffects" "()V" () (:public))
  (:method "requestAudioFocus" "(Landroid/media/AudioManager$OnAudioFocusChangeListener;II)I"
      (l stream-type duration-hint) (:public)
    (java-return (dex-sget :self "AUDIOFOCUS_REQUEST_GRANTED" "I")))
  (:method "abandonAudioFocus" "(Landroid/media/AudioManager$OnAudioFocusChangeListener;)I" (l) (:public)
    (java-return (dex-sget :self "AUDIOFOCUS_REQUEST_GRANTED" "I")))
  (:method "requestAudioFocus" "(Landroid/media/AudioFocusRequest;)I" (focus-request) (:public)
    (when (dex-if-eqz focus-request)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Illegal null AudioFocusRequest"))))
    (java-return (dex-sget :self "AUDIOFOCUS_REQUEST_GRANTED" "I")))
  (:method "abandonAudioFocusRequest" "(Landroid/media/AudioFocusRequest;)I" (focus-request) (:public)
    (when (dex-if-eqz focus-request)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Illegal null AudioFocusRequest"))))
    (java-return (dex-sget :self "AUDIOFOCUS_REQUEST_GRANTED" "I")))
  (:method "setCommunicationDevice" "(Landroid/media/AudioDeviceInfo;)Z" (device) (:public)
    (when (dex-if-eqz device)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Illegal null AudioDeviceInfo"))))
    (java-return 0))
  (:method "getCommunicationDevice" "()Landroid/media/AudioDeviceInfo;" () (:public) (java-return 0))
  (:method "clearCommunicationDevice" "()V" () (:public))
  (:method "registerMediaButtonEventReceiver" "(Landroid/content/ComponentName;)V" (event-receiver) (:public))
  (:method "registerMediaButtonEventReceiver" "(Landroid/app/PendingIntent;)V" (event-receiver) (:public))
  (:method "unregisterMediaButtonEventReceiver" "(Landroid/content/ComponentName;)V" (event-receiver)
      (:public))
  (:method "unregisterMediaButtonEventReceiver" "(Landroid/app/PendingIntent;)V" (event-receiver) (:public))
  (:method "registerRemoteControlClient" "(Landroid/media/RemoteControlClient;)V" (rc-client) (:public))
  (:method "unregisterRemoteControlClient" "(Landroid/media/RemoteControlClient;)V" (rc-client) (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "MAX" "[I" (java-array "[I" 5 7 7 15 7 7 15 7 15 15 15))
    (dex-sput-object :self "volume" "[I"
      (dex-check-cast "[I" (dex-invoke-virtual (dex-sget-object :self "MAX" "[I") "[I" "clone"
                             "()Ljava/lang/Object;")))
    (dex-sput-object :self "muted" "[Z"
      (dex-new-array "[Z" (dex-array-length (dex-sget-object :self "MAX" "[I"))))
    (dex-sput :self "mode" "I" (dex-sget :self "MODE_NORMAL" "I"))
    (dex-sput-object :self "SPEAKER" "Landroid/media/AudioDeviceInfo;"
      (java-new "Landroid/media/AudioDeviceInfo;" "(IIZ)V" 1
        (dex-sget "Landroid/media/AudioDeviceInfo;" "TYPE_BUILTIN_SPEAKER" "I") 1)))
  (:method "lambda$registerAudioDeviceCallback$0"
      "(Landroid/media/AudioDeviceCallback;[Landroid/media/AudioDeviceInfo;)V" (callback devices)
      (:private :static :synthetic)
    (dex-invoke-virtual callback "Landroid/media/AudioDeviceCallback;" "onAudioDevicesAdded"
      "([Landroid/media/AudioDeviceInfo;)V" devices)))
(java-class "Landroid/media/AudioManager$OnAudioFocusChangeListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/AudioManager.java" :outer "Landroid/media/AudioManager;")
  (:method "onAudioFocusChange" "(I)V" (focus-change) (:public :abstract)))
(java-class "Landroid/media/AudioRecord;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/media/AudioRecord.java")
  (:field "STATE_UNINITIALIZED" "I" (:public :static :final) 0)
  (:field "STATE_INITIALIZED" "I" (:public :static :final) 1)
  (:field "RECORDSTATE_STOPPED" "I" (:public :static :final) 1)
  (:field "RECORDSTATE_RECORDING" "I" (:public :static :final) 3)
  (:field "SUCCESS" "I" (:public :static :final) 0)
  (:field "ERROR" "I" (:public :static :final) -1)
  (:field "ERROR_BAD_VALUE" "I" (:public :static :final) -2)
  (:field "ERROR_INVALID_OPERATION" "I" (:public :static :final) -3)
  (:field "ERROR_DEAD_OBJECT" "I" (:public :static :final) -6)
  (:field "READ_BLOCKING" "I" (:public :static :final) 0)
  (:field "READ_NON_BLOCKING" "I" (:public :static :final) 1)
  (:field "sampleRate" "I" (:private :final))
  (:field "channelConfig" "I" (:private :final))
  (:field "audioFormat" "I" (:private :final))
  (:field "audioSource" "I" (:private :final))
  (:method "<init>" "(IIIII)V"
      (audio-source sample-rate-in-hz channel-config audio-format buffer-size-in-bytes) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (or (dex-if-lt sample-rate-in-hz 4000) (dex-if-gt sample-rate-in-hz 192000))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string ("I" sample-rate-in-hz) "Hz is not a supported sample rate."))))
    (when (dex-if-lez buffer-size-in-bytes)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Invalid audio buffer size " ("I" buffer-size-in-bytes)))))
    (java-set-field "audioSource" "I" audio-source)
    (java-set-field "sampleRate" "I" sample-rate-in-hz)
    (java-set-field "channelConfig" "I" channel-config)
    (java-set-field "audioFormat" "I" audio-format))
  (:method "getMinBufferSize" "(III)I" (sample-rate-in-hz channel-config audio-format) (:public :static)
    (java-return (dex-sget :self "ERROR" "I")))
  (:method "getState" "()I" () (:public) (java-return (dex-sget :self "STATE_UNINITIALIZED" "I")))
  (:method "getRecordingState" "()I" () (:public) (java-return (dex-sget :self "RECORDSTATE_STOPPED" "I")))
  (:method "getSampleRate" "()I" () (:public) (java-return (java-field "sampleRate" "I")))
  (:method "getAudioSource" "()I" () (:public) (java-return (java-field "audioSource" "I")))
  (:method "getAudioFormat" "()I" () (:public) (java-return (java-field "audioFormat" "I")))
  (:method "getChannelConfiguration" "()I" () (:public) (java-return (java-field "channelConfig" "I")))
  (:method "getAudioSessionId" "()I" () (:public) (java-return 0))
  (:method "startRecording" "()V" () (:public)
    (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                 (dex-const-string "startRecording() called on an uninitialized AudioRecord."))))
  (:method "stop" "()V" () (:public)
    (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                 (dex-const-string "stop() called on an uninitialized AudioRecord."))))
  (:method "release" "()V" () (:public))
  (:method "read" "([BII)I" (audio-data offset-in-bytes size-in-bytes) (:public)
    (java-return (dex-sget :self "ERROR_INVALID_OPERATION" "I")))
  (:method "read" "([SII)I" (audio-data offset-in-shorts size-in-shorts) (:public)
    (java-return (dex-sget :self "ERROR_INVALID_OPERATION" "I")))
  (:method "read" "(Ljava/nio/ByteBuffer;I)I" (audio-buffer size-in-bytes) (:public)
    (java-return (dex-sget :self "ERROR_INVALID_OPERATION" "I")))
  (:method "read" "([BIII)I" (audio-data offset-in-bytes size-in-bytes read-mode) (:public)
    (java-return (dex-sget :self "ERROR_INVALID_OPERATION" "I")))
  (:method "read" "([SIII)I" (audio-data offset-in-shorts size-in-shorts read-mode) (:public)
    (java-return (dex-sget :self "ERROR_INVALID_OPERATION" "I")))
  (:method "read" "([FIII)I" (audio-data offset-in-floats size-in-floats read-mode) (:public)
    (java-return (dex-sget :self "ERROR_INVALID_OPERATION" "I")))
  (:method "read" "(Ljava/nio/ByteBuffer;II)I" (audio-buffer size-in-bytes read-mode) (:public)
    (java-return (dex-sget :self "ERROR_INVALID_OPERATION" "I")))
  (:method "getFormat" "()Landroid/media/AudioFormat;" () (:public)
    (let ((b (dex-invoke-virtual
               (dex-invoke-virtual (java-new "Landroid/media/AudioFormat$Builder;" "()V")
                 "Landroid/media/AudioFormat$Builder;" "setEncoding" "(I)Landroid/media/AudioFormat$Builder;"
                 (java-field "audioFormat" "I")) "Landroid/media/AudioFormat$Builder;" "setSampleRate"
               "(I)Landroid/media/AudioFormat$Builder;" (java-field "sampleRate" "I"))))
      (when (dex-if-nez (java-field "channelConfig" "I"))
        (dex-invoke-virtual b "Landroid/media/AudioFormat$Builder;" "setChannelMask"
          "(I)Landroid/media/AudioFormat$Builder;" (java-field "channelConfig" "I")))
      (java-return (dex-invoke-virtual b "Landroid/media/AudioFormat$Builder;" "build"
                     "()Landroid/media/AudioFormat;"))))
  (:method "setPreferredDevice" "(Landroid/media/AudioDeviceInfo;)Z" (device-info) (:public)
    (java-return (b2i (dex-if-eqz device-info))))
  (:method "getPreferredDevice" "()Landroid/media/AudioDeviceInfo;" () (:public) (java-return 0))
  (:method "setPreferredMicrophoneDirection" "(I)Z" (direction) (:public) (java-return 0))
  (:method "setPreferredMicrophoneFieldDimension" "(F)Z" (zoom) (:public)
    (when (or
            (dex-if-ltz (dex-cmpg-float zoom (dex-int-to-float -1)))
            (dex-if-gtz (dex-cmpl-float zoom (dex-int-to-float 1))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Argument must fall between -1 & 1 (inclusive)"))))
    (java-return 0)))
(java-class "Landroid/media/AudioTrack;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/media/AudioTrack.java")
  (:field "MODE_STATIC" "I" (:public :static :final) 0)
  (:field "MODE_STREAM" "I" (:public :static :final) 1)
  (:field "STATE_UNINITIALIZED" "I" (:public :static :final) 0)
  (:field "STATE_INITIALIZED" "I" (:public :static :final) 1)
  (:field "STATE_NO_STATIC_DATA" "I" (:public :static :final) 2)
  (:field "PLAYSTATE_STOPPED" "I" (:public :static :final) 1)
  (:field "PLAYSTATE_PAUSED" "I" (:public :static :final) 2)
  (:field "PLAYSTATE_PLAYING" "I" (:public :static :final) 3)
  (:field "SUCCESS" "I" (:public :static :final) 0)
  (:field "ERROR" "I" (:public :static :final) -1)
  (:field "ERROR_BAD_VALUE" "I" (:public :static :final) -2)
  (:field "ERROR_INVALID_OPERATION" "I" (:public :static :final) -3)
  (:field "ERROR_DEAD_OBJECT" "I" (:public :static :final) -6)
  (:field "WRITE_BLOCKING" "I" (:public :static :final) 0)
  (:field "WRITE_NON_BLOCKING" "I" (:public :static :final) 1)
  (:field "NATIVE_RATE" "I" (:static :final) 48000)
  (:field "sessions" "Ljava/util/concurrent/atomic/AtomicInteger;" (:private :static :final))
  (:field "streamType" "I" (:private :final))
  (:field "sampleRate" "I" (:private :final))
  (:field "channelConfig" "I" (:private :final))
  (:field "audioFormat" "I" (:private :final))
  (:field "mode" "I" (:private :final))
  (:field "frameSize" "I" (:private :final))
  (:field "bufferFrames" "I" (:private :final))
  (:field "sessionId" "I" (:private :final))
  (:field "state" "I" (:private))
  (:field "playState" "I" (:private))
  (:field "written" "J" (:private))
  (:field "headBase" "J" (:private))
  (:field "playStart" "J" (:private))
  (:field "volume" "F" (:private))
  (:method "newSessionId" "()I" () (:static)
    (java-return (dex-invoke-virtual
                   (dex-sget-object :self "sessions" "Ljava/util/concurrent/atomic/AtomicInteger;")
                   "Ljava/util/concurrent/atomic/AtomicInteger;" "getAndIncrement" "()I")))
  (:method "channels" "(I)I" (config) (:private :static)
    (when (dex-if-eq config 2) (java-return 1))
    (when (dex-if-eq config 3) (java-return 2))
    (let ((n (dex-invoke-static "Ljava/lang/Integer;" "bitCount" "(I)I" config)))
      (java-return (if (dex-if-gtz n) n 0))))
  (:method "bytesPerSample" "(I)I" (format) (:private :static)
    (java-return (block switch-1
                   (let ((%switch-2 format))
                     (tagbody
                       (dex-sparse-switch %switch-2 ((1 2) case-3) ((3) case-4) ((4) case-5) (:default case-6))
                       case-3
                       (return-from switch-1 2)
                       case-4
                       (return-from switch-1 1)
                       case-5
                       (return-from switch-1 4)
                       case-6
                       (return-from switch-1 0))))))
  (:method "<init>" "(IIIIII)V"
      (stream-type sample-rate-in-hz channel-config audio-format buffer-size-in-bytes mode)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(IIIIIII)V" stream-type sample-rate-in-hz channel-config
      audio-format buffer-size-in-bytes mode 0))
  (:method "<init>" "(IIIIIII)V"
      (stream-type sample-rate-in-hz channel-config audio-format buffer-size-in-bytes mode session-id)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "playState" "I" (dex-sget :self "PLAYSTATE_STOPPED" "I"))
    (java-set-field "volume" "F" (dex-const-float #x3F800000))
    (when (or (dex-if-lt sample-rate-in-hz 4000) (dex-if-gt sample-rate-in-hz 192000))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string ("I" sample-rate-in-hz) "Hz is not a supported sample rate."))))
    (let ((ch (dex-invoke-static :self "channels" "(I)I" channel-config)))
      (let ((bps (dex-invoke-static :self "bytesPerSample" "(I)I" audio-format)))
        (when (dex-if-eqz ch)
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (dex-const-string "Unsupported channel mask"))))
        (when (dex-if-eqz bps)
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (dex-const-string "Unsupported audio encoding."))))
        (when (and
                (dex-if-ne mode (dex-sget :self "MODE_STATIC" "I"))
                (dex-if-ne mode (dex-sget :self "MODE_STREAM" "I")))
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (dex-const-string "Invalid mode."))))
        (when (or
                (dex-if-lez buffer-size-in-bytes)
                (dex-if-nez (dex-rem-int buffer-size-in-bytes (dex-mul-int ch bps))))
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (dex-const-string "Invalid audio buffer size."))))
        (java-set-field "streamType" "I" stream-type)
        (java-set-field "sampleRate" "I" sample-rate-in-hz)
        (java-set-field "channelConfig" "I" channel-config)
        (java-set-field "audioFormat" "I" audio-format)
        (java-set-field "mode" "I" mode)
        (java-set-field "frameSize" "I" (dex-mul-int ch bps))
        (java-set-field "bufferFrames" "I" (dex-div-int buffer-size-in-bytes (java-field "frameSize" "I")))
        (java-set-field "sessionId" "I"
          (if (dex-if-nez session-id) session-id (dex-invoke-static :self "newSessionId" "()I")))
        (java-set-field "state" "I"
          (if (dex-if-eq mode (dex-sget :self "MODE_STATIC" "I"))
            (dex-sget :self "STATE_NO_STATIC_DATA" "I")
            (dex-sget :self "STATE_INITIALIZED" "I"))))))
  (:method "getMinBufferSize" "(III)I" (sample-rate-in-hz channel-config audio-format) (:public :static)
    (let ((ch (dex-invoke-static :self "channels" "(I)I" channel-config)))
      (let ((bps (dex-invoke-static :self "bytesPerSample" "(I)I" audio-format)))
        (when (or
                (or (or (dex-if-eqz ch) (dex-if-eqz bps)) (dex-if-lt sample-rate-in-hz 4000))
                (dex-if-gt sample-rate-in-hz 192000))
          (java-return (dex-sget :self "ERROR_BAD_VALUE" "I")))
        (java-return (dex-mul-int (dex-mul-int (dex-div-int sample-rate-in-hz 50) ch) bps)))))
  (:method "getMinVolume" "()F" () (:public :static) (java-return (dex-const-float #x0)))
  (:method "getMaxVolume" "()F" () (:public :static) (java-return (dex-const-float #x3F800000)))
  (:method "getNativeOutputSampleRate" "(I)I" (stream-type) (:public :static)
    (java-return (dex-sget :self "NATIVE_RATE" "I")))
  (:method "getState" "()I" () (:public) (java-return (java-field "state" "I")))
  (:method "getStreamType" "()I" () (:public) (java-return (java-field "streamType" "I")))
  (:method "getSampleRate" "()I" () (:public) (java-return (java-field "sampleRate" "I")))
  (:method "getPlaybackRate" "()I" () (:public) (java-return (java-field "sampleRate" "I")))
  (:method "getAudioFormat" "()I" () (:public) (java-return (java-field "audioFormat" "I")))
  (:method "getChannelConfiguration" "()I" () (:public) (java-return (java-field "channelConfig" "I")))
  (:method "getChannelCount" "()I" () (:public)
    (java-return (dex-div-int (java-field "frameSize" "I")
                   (dex-invoke-static :self "bytesPerSample" "(I)I" (java-field "audioFormat" "I")))))
  (:method "getAudioSessionId" "()I" () (:public) (java-return (java-field "sessionId" "I")))
  (:method "getBufferSizeInFrames" "()I" () (:public) (java-return (java-field "bufferFrames" "I")))
  (:method "getBufferCapacityInFrames" "()I" () (:public) (java-return (java-field "bufferFrames" "I")))
  (:method "getPlayState" "()I" () (:public :synchronized) (java-return (java-field "playState" "I")))
  (:method "head" "()J" () (:private)
    (when (dex-if-ne (java-field "playState" "I") (dex-sget :self "PLAYSTATE_PLAYING" "I"))
      (java-return (java-field "headBase" "J")))
    (let ((played (dex-div-long
                    (dex-mul-long
                      (dex-sub-long
                        (dex-invoke-static "Landroid/os/SystemClock;" "elapsedRealtimeNanos" "()J")
                        (java-field "playStart" "J")) (dex-int-to-long (java-field "sampleRate" "I")))
                    1000000000)))
      (java-return (dex-invoke-static "Ljava/lang/Math;" "min" "(JJ)J" (java-field "written" "J")
                     (dex-add-long (java-field "headBase" "J") played)))))
  (:method "getPlaybackHeadPosition" "()I" () (:public :synchronized)
    (java-return (dex-long-to-int (dex-invoke-direct this :self "head" "()J"))))
  (:method "check" "()V" () (:private)
    (when (dex-if-eq (java-field "state" "I") (dex-sget :self "STATE_UNINITIALIZED" "I"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "play() called on uninitialized AudioTrack.")))))
  (:method "play" "()V" () (:public :synchronized)
    (dex-invoke-direct this :self "check" "()V")
    (when (dex-if-eq (java-field "playState" "I") (dex-sget :self "PLAYSTATE_PLAYING" "I")) (java-return))
    (java-set-field "playState" "I" (dex-sget :self "PLAYSTATE_PLAYING" "I"))
    (java-set-field "playStart" "J"
      (dex-invoke-static "Landroid/os/SystemClock;" "elapsedRealtimeNanos" "()J"))
    (dex-invoke-virtual this :self "notifyAll" "()V"))
  (:method "pause" "()V" () (:public :synchronized)
    (dex-invoke-direct this :self "check" "()V")
    (java-set-field "headBase" "J" (dex-invoke-direct this :self "head" "()J"))
    (java-set-field "playState" "I" (dex-sget :self "PLAYSTATE_PAUSED" "I")))
  (:method "stop" "()V" () (:public :synchronized)
    (dex-invoke-direct this :self "check" "()V")
    (java-set-field "headBase" "J"
      (if (dex-if-eq (java-field "mode" "I") (dex-sget :self "MODE_STREAM" "I"))
        (dex-invoke-direct this :self "head" "()J")
        (dex-int-to-long 0)))
    (when (dex-if-eq (java-field "mode" "I") (dex-sget :self "MODE_STREAM" "I"))
      (java-set-field "written" "J" (java-field "headBase" "J")))
    (java-set-field "playState" "I" (dex-sget :self "PLAYSTATE_STOPPED" "I"))
    (dex-invoke-virtual this :self "notifyAll" "()V"))
  (:method "flush" "()V" () (:public :synchronized)
    (when (and
            (dex-if-eq (java-field "mode" "I") (dex-sget :self "MODE_STREAM" "I"))
            (dex-if-ne (java-field "playState" "I") (dex-sget :self "PLAYSTATE_PLAYING" "I")))
      (java-set-field "written" "J" (java-field "headBase" "J"))))
  (:method "release" "()V" () (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (and
                  (dex-if-ne (java-field "state" "I") (dex-sget :self "STATE_UNINITIALIZED" "I"))
                  (dex-if-ne (java-field "playState" "I") (dex-sget :self "PLAYSTATE_STOPPED" "I")))
            (dex-invoke-virtual this :self "stop" "()V"))
          (java-set-field "state" "I" (dex-sget :self "STATE_UNINITIALIZED" "I"))
          (dex-invoke-virtual this :self "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "setVolume" "(F)I" (gain) (:public)
    (java-set-field "volume" "F"
      (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-const-float #x0)
        (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F" gain (dex-const-float #x3F800000))))
    (java-return (dex-sget :self "SUCCESS" "I")))
  (:method "setStereoVolume" "(FF)I" (left-gain right-gain) (:public)
    (java-return (dex-invoke-virtual this :self "setVolume" "(F)I"
                   (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" left-gain right-gain))))
  (:method "take" "(IZ)I" (size-in-bytes blocking) (:private)
    (when (dex-if-eq (java-field "state" "I") (dex-sget :self "STATE_UNINITIALIZED" "I"))
      (java-return (dex-sget :self "ERROR_INVALID_OPERATION" "I")))
    (when (dex-if-ltz size-in-bytes) (java-return (dex-sget :self "ERROR_BAD_VALUE" "I")))
    (let ((frames (dex-int-to-long (dex-div-int size-in-bytes (java-field "frameSize" "I")))))
      (let ((%monitor-1 this))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (progn
            (when (dex-if-eq (java-field "mode" "I") (dex-sget :self "MODE_STATIC" "I"))
              (progn
                (java-set-field "written" "J" (dex-add-long (java-field "written" "J") frames))
                (java-set-field "state" "I" (dex-sget :self "STATE_INITIALIZED" "I"))
                (java-return (dex-long-to-int (dex-mul-long frames (dex-int-to-long (java-field "frameSize"
                                                                                      "I")))))))
            (let ((done (dex-int-to-long 0)))
              (java-loop ((and
                            (dex-if-ltz (dex-cmp-long done frames))
                            (dex-if-ne (java-field "state" "I") (dex-sget :self "STATE_UNINITIALIZED" "I"))))
                (let ((room (dex-sub-long (dex-int-to-long (java-field "bufferFrames" "I"))
                              (dex-sub-long (java-field "written" "J")
                                (dex-invoke-direct this :self "head" "()J")))))
                  (when (dex-if-gtz (dex-cmp-long room (dex-int-to-long 0)))
                    (let ((n (dex-invoke-static "Ljava/lang/Math;" "min" "(JJ)J" room
                               (dex-sub-long frames done))))
                      (java-set-field "written" "J" (dex-add-long (java-field "written" "J") n))
                      (setq done (dex-add-long done n))
                      (return-from continue)))
                  (when (or
                          (not (dex-if-nez blocking))
                          (dex-if-ne (java-field "playState" "I") (dex-sget :self "PLAYSTATE_PLAYING" "I")))
                    (return-from break))
                  (let ((wait-ms (dex-invoke-static "Ljava/lang/Math;" "max" "(JJ)J" (dex-int-to-long 1)
                                   (dex-div-long
                                     (dex-mul-long
                                       (dex-sub-long
                                         (dex-sub-long (java-field "written" "J")
                                           (dex-invoke-direct this :self "head" "()J"))
                                         (dex-int-to-long (dex-div-int (java-field "bufferFrames" "I") 2)))
                                       (dex-int-to-long 1000)) (dex-int-to-long (java-field "sampleRate" "I"))))))
                    (dex-try
                      (dex-invoke-virtual this :self "wait" "(J)V" wait-ms)
                      (:catch ("Ljava/lang/InterruptedException;") e (return-from break))))))
              (java-return (dex-long-to-int (dex-mul-long done (dex-int-to-long (java-field "frameSize" "I")))))))
          (dex-monitor-exit %monitor-1)))))
  (:method "write" "([BII)I" (audio-data offset-in-bytes size-in-bytes) (:public)
    (when (or
            (or (or (dex-if-eqz audio-data) (dex-if-ltz offset-in-bytes)) (dex-if-ltz size-in-bytes))
            (dex-if-gt (dex-add-int offset-in-bytes size-in-bytes) (dex-array-length audio-data)))
      (java-return (dex-sget :self "ERROR_BAD_VALUE" "I")))
    (java-return (dex-invoke-direct this :self "take" "(IZ)I" size-in-bytes 1)))
  (:method "write" "([BIII)I" (audio-data offset-in-bytes size-in-bytes write-mode) (:public)
    (when (or
            (or (or (dex-if-eqz audio-data) (dex-if-ltz offset-in-bytes)) (dex-if-ltz size-in-bytes))
            (dex-if-gt (dex-add-int offset-in-bytes size-in-bytes) (dex-array-length audio-data)))
      (java-return (dex-sget :self "ERROR_BAD_VALUE" "I")))
    (java-return (dex-invoke-direct this :self "take" "(IZ)I" size-in-bytes
                   (b2i (dex-if-eq write-mode (dex-sget :self "WRITE_BLOCKING" "I"))))))
  (:method "write" "([SII)I" (audio-data offset-in-shorts size-in-shorts) (:public)
    (when (or
            (or (or (dex-if-eqz audio-data) (dex-if-ltz offset-in-shorts)) (dex-if-ltz size-in-shorts))
            (dex-if-gt (dex-add-int offset-in-shorts size-in-shorts) (dex-array-length audio-data)))
      (java-return (dex-sget :self "ERROR_BAD_VALUE" "I")))
    (let ((r (dex-invoke-direct this :self "take" "(IZ)I" (dex-mul-int size-in-shorts 2) 1)))
      (java-return (if (dex-if-gtz r) (dex-div-int r 2) r))))
  (:method "write" "([FIII)I" (audio-data offset-in-floats size-in-floats write-mode) (:public)
    (when (or
            (or (or (dex-if-eqz audio-data) (dex-if-ltz offset-in-floats)) (dex-if-ltz size-in-floats))
            (dex-if-gt (dex-add-int offset-in-floats size-in-floats) (dex-array-length audio-data)))
      (java-return (dex-sget :self "ERROR_BAD_VALUE" "I")))
    (let ((r (dex-invoke-direct this :self "take" "(IZ)I" (dex-mul-int size-in-floats 4)
               (b2i (dex-if-eq write-mode (dex-sget :self "WRITE_BLOCKING" "I"))))))
      (java-return (if (dex-if-gtz r) (dex-div-int r 4) r))))
  (:method "write" "(Ljava/nio/ByteBuffer;II)I" (audio-data size-in-bytes write-mode) (:public)
    (when (or
            (or (dex-if-eqz audio-data) (dex-if-ltz size-in-bytes))
            (dex-if-gt size-in-bytes (dex-invoke-virtual audio-data "Ljava/nio/ByteBuffer;" "remaining" "()I")))
      (java-return (dex-sget :self "ERROR_BAD_VALUE" "I")))
    (let ((r (dex-invoke-direct this :self "take" "(IZ)I" size-in-bytes
               (b2i (dex-if-eq write-mode (dex-sget :self "WRITE_BLOCKING" "I"))))))
      (when (dex-if-gtz r)
        (dex-invoke-virtual audio-data "Ljava/nio/ByteBuffer;" "position" "(I)Ljava/nio/ByteBuffer;"
          (dex-add-int (dex-invoke-virtual audio-data "Ljava/nio/ByteBuffer;" "position" "()I") r)))
      (java-return r)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "sessions" "Ljava/util/concurrent/atomic/AtomicInteger;"
      (java-new "Ljava/util/concurrent/atomic/AtomicInteger;" "(I)V" 1))))
(java-class "Landroid/media/ExifInterface;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/media/ExifInterface.java")
  (:field "TAG_ORIENTATION" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Orientation"))
  (:field "TAG_IMAGE_WIDTH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "ImageWidth"))
  (:field "TAG_IMAGE_LENGTH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "ImageLength"))
  (:field "TAG_MAKE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Make"))
  (:field "TAG_MODEL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Model"))
  (:field "TAG_DATETIME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "DateTime"))
  (:field "TAG_DATETIME_ORIGINAL" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "DateTimeOriginal"))
  (:field "TAG_PIXEL_X_DIMENSION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "PixelXDimension"))
  (:field "TAG_PIXEL_Y_DIMENSION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "PixelYDimension"))
  (:field "TAG_SOFTWARE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Software"))
  (:field "TAG_FLASH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Flash"))
  (:field "TAG_WHITE_BALANCE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "WhiteBalance"))
  (:field "ORIENTATION_UNDEFINED" "I" (:public :static :final) 0)
  (:field "ORIENTATION_NORMAL" "I" (:public :static :final) 1)
  (:field "ORIENTATION_FLIP_HORIZONTAL" "I" (:public :static :final) 2)
  (:field "ORIENTATION_ROTATE_180" "I" (:public :static :final) 3)
  (:field "ORIENTATION_FLIP_VERTICAL" "I" (:public :static :final) 4)
  (:field "ORIENTATION_TRANSPOSE" "I" (:public :static :final) 5)
  (:field "ORIENTATION_ROTATE_90" "I" (:public :static :final) 6)
  (:field "ORIENTATION_TRANSVERSE" "I" (:public :static :final) 7)
  (:field "ORIENTATION_ROTATE_270" "I" (:public :static :final) 8)
  (:field "NAMES" "Ljava/util/HashMap;" (:private :static :final))
  (:field "attributes" "Ljava/util/HashMap;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;)V" (filename) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "attributes" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (when (dex-if-eqz filename)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "filename cannot be null"))))
    (dex-try-with ((in (java-new "Ljava/io/FileInputStream;" "(Ljava/lang/String;)V" filename)))
      (dex-invoke-direct this :self "load" "(Ljava/io/InputStream;)V" in)))
  (:method "<init>" "(Ljava/io/File;)V" (file) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "attributes" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (when (dex-if-eqz file)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "file cannot be null"))))
    (dex-try-with ((in (java-new "Ljava/io/FileInputStream;" "(Ljava/io/File;)V" file)))
      (dex-invoke-direct this :self "load" "(Ljava/io/InputStream;)V" in)))
  (:method "<init>" "(Ljava/io/FileDescriptor;)V" (file-descriptor) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "attributes" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (dex-invoke-direct this :self "load" "(Ljava/io/InputStream;)V"
      (java-new "Ljava/io/FileInputStream;" "(Ljava/io/FileDescriptor;)V" file-descriptor)))
  (:method "<init>" "(Ljava/io/InputStream;)V" (input-stream) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "attributes" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (when (dex-if-eqz input-stream)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "inputStream cannot be null"))))
    (dex-invoke-direct this :self "load" "(Ljava/io/InputStream;)V" input-stream))
  (:method "getAttribute" "(Ljava/lang/String;)Ljava/lang/String;" (tag) (:public)
    (java-return (dex-check-cast "Ljava/lang/String;"
                   (dex-invoke-virtual (java-field "attributes" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                     "get" "(Ljava/lang/Object;)Ljava/lang/Object;" tag))))
  (:method "hasAttribute" "(Ljava/lang/String;)Z" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "attributes" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "containsKey" "(Ljava/lang/Object;)Z" tag)))
  (:method "getAttributeInt" "(Ljava/lang/String;I)I" (tag default-value) (:public)
    (let ((v (dex-check-cast "Ljava/lang/String;"
               (dex-invoke-virtual (java-field "attributes" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                 "(Ljava/lang/Object;)Ljava/lang/Object;" tag))))
      (when (dex-if-eqz v) (java-return default-value))
      (dex-try
        (java-return (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I" v))
        (:catch ("Ljava/lang/NumberFormatException;") e (java-return default-value)))))
  (:method "getAttributeDouble" "(Ljava/lang/String;D)D" (tag default-value) (:public)
    (let ((v (dex-check-cast "Ljava/lang/String;"
               (dex-invoke-virtual (java-field "attributes" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                 "(Ljava/lang/Object;)Ljava/lang/Object;" tag))))
      (when (dex-if-eqz v) (java-return default-value))
      (dex-try
        (java-return (dex-invoke-static "Ljava/lang/Double;" "parseDouble" "(Ljava/lang/String;)D" v))
        (:catch ("Ljava/lang/NumberFormatException;") e (java-return default-value)))))
  (:method "load" "(Ljava/io/InputStream;)V" (in) (:private)
    (let ((head (dex-invoke-virtual in "Ljava/io/InputStream;" "readNBytes" "(I)[B" 2)))
      (when (or
              (or
                (dex-if-lt (dex-array-length head) 2)
                (dex-if-ne (dex-and-int (dex-aget-byte head 0) 255) 255))
              (dex-if-ne (dex-and-int (dex-aget-byte head 1) 255) 216))
        (java-return))
      (java-loop (t)
        (let ((marker (dex-invoke-virtual in "Ljava/io/InputStream;" "read" "()I")))
          (when (dex-if-ne marker 255) (java-return))
          (let ((type (dex-invoke-virtual in "Ljava/io/InputStream;" "read" "()I")))
            (when (or (or (dex-if-eq type 217) (dex-if-eq type 218)) (dex-if-ltz type)) (java-return))
            (let ((len-bytes (dex-invoke-virtual in "Ljava/io/InputStream;" "readNBytes" "(I)[B" 2)))
              (when (dex-if-lt (dex-array-length len-bytes) 2) (java-return))
              (let ((len (dex-sub-int
                           (dex-or-int (dex-shl-int (dex-and-int (dex-aget-byte len-bytes 0) 255) 8)
                             (dex-and-int (dex-aget-byte len-bytes 1) 255)) 2)))
                (when (dex-if-ltz len) (java-return))
                (let ((segment (dex-invoke-virtual in "Ljava/io/InputStream;" "readNBytes" "(I)[B" len)))
                  (when (dex-if-lt (dex-array-length segment) len) (java-return))
                  (when (and
                          (and
                            (and
                              (and
                                (and (dex-if-eq type 225) (dex-if-gt len 14))
                                (dex-if-eq (dex-aget-byte segment 0) 69))
                              (dex-if-eq (dex-aget-byte segment 1) 120))
                            (dex-if-eq (dex-aget-byte segment 2) 105))
                          (dex-if-eq (dex-aget-byte segment 3) 102))
                    (progn
                      (dex-invoke-direct this :self "parseTiff" "(Ljava/nio/ByteBuffer;)V"
                        (dex-invoke-virtual
                          (dex-invoke-static "Ljava/nio/ByteBuffer;" "wrap" "([BII)Ljava/nio/ByteBuffer;"
                            segment 6 (dex-sub-int len 6)) "Ljava/nio/ByteBuffer;" "slice"
                          "()Ljava/nio/ByteBuffer;"))
                      (java-return)))))))))))
  (:method "parseTiff" "(Ljava/nio/ByteBuffer;)V" (b) (:private)
    (when (dex-if-lt (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "remaining" "()I") 8) (java-return))
    (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "order" "(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;"
      (if (dex-if-eq (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "(I)B" 0) 73)
        (dex-sget-object "Ljava/nio/ByteOrder;" "LITTLE_ENDIAN" "Ljava/nio/ByteOrder;")
        (dex-sget-object "Ljava/nio/ByteOrder;" "BIG_ENDIAN" "Ljava/nio/ByteOrder;")))
    (let ((exif-ifd (dex-invoke-direct this :self "parseIfd" "(Ljava/nio/ByteBuffer;I)I" b
                      (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "(I)I" 4))))
      (when (dex-if-gtz exif-ifd)
        (dex-invoke-direct this :self "parseIfd" "(Ljava/nio/ByteBuffer;I)I" b exif-ifd))))
  (:method "parseIfd" "(Ljava/nio/ByteBuffer;I)I" (b offset) (:private)
    (when (or
            (dex-if-ltz offset)
            (dex-if-gt (dex-add-int offset 2) (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "limit" "()I")))
      (java-return 0))
    (let ((count (dex-and-int (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getShort" "(I)S" offset) 65535)))
      (let ((exif 0))
        (let* ((i 0))
          (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
            (let ((e (dex-add-int (dex-add-int offset 2) (dex-mul-int 12 i))))
              (when (dex-if-gt (dex-add-int e 12) (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "limit" "()I"))
                (return-from break))
              (let ((tag (dex-and-int (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getShort" "(I)S" e) 65535)))
                (let ((format (dex-and-int
                                (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getShort" "(I)S"
                                  (dex-add-int e 2)) 65535)))
                  (let ((n (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "(I)I" (dex-add-int e 4))))
                    (when (dex-if-eq tag 34665)
                      (progn
                        (setq exif (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "(I)I"
                                     (dex-add-int e 8)))
                        (return-from continue)))
                    (let ((name (dex-check-cast "Ljava/lang/String;"
                                  (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;")
                                    "Ljava/util/HashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                    (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                      "(I)Ljava/lang/Integer;" tag)))))
                      (when (or (dex-if-eqz name) (dex-if-lez n)) (return-from continue))
                      (block break-3
                        (let ((%switch-4 format))
                          (tagbody
                            (dex-sparse-switch %switch-4 ((3) case-5) ((4) case-6) ((2) case-7)
                              (:default case-11))
                            case-5
                            (dex-check-cast "Ljava/lang/String;"
                              (dex-invoke-virtual (java-field "attributes" "Ljava/util/HashMap;")
                                "Ljava/util/HashMap;" "put"
                                "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
                                (dex-invoke-static "Ljava/lang/Integer;" "toString" "(I)Ljava/lang/String;"
                                  (dex-and-int
                                    (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getShort" "(I)S"
                                      (dex-add-int e 8)) 65535))))
                            (return-from break-3)
                            case-6
                            (dex-check-cast "Ljava/lang/String;"
                              (dex-invoke-virtual (java-field "attributes" "Ljava/util/HashMap;")
                                "Ljava/util/HashMap;" "put"
                                "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
                                (dex-invoke-static "Ljava/lang/Long;" "toString" "(J)Ljava/lang/String;"
                                  (dex-and-long
                                    (dex-int-to-long (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt"
                                                       "(I)I" (dex-add-int e 8))) 4294967295))))
                            (return-from break-3)
                            case-7
                            (let ((at (if (dex-if-le n 4)
                                        (dex-add-int e 8)
                                        (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "(I)I"
                                          (dex-add-int e 8)))))
                              (when (or
                                      (dex-if-ltz at)
                                      (dex-if-gt (dex-add-int at n)
                                        (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "limit" "()I")))
                                (return-from break-3))
                              (let ((s (java-new "Ljava/lang/StringBuilder;" "()V")))
                                (let* ((k 0))
                                  (java-loop ((and
                                                (dex-if-lt k n)
                                                (dex-if-nez (dex-invoke-virtual b "Ljava/nio/ByteBuffer;"
                                                              "get" "(I)B" (dex-add-int at k))))
                                              (setq k (dex-add-int k 1)))
                                    (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                                      "(C)Ljava/lang/StringBuilder;"
                                      (dex-int-to-char (dex-and-int
                                                         (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get"
                                                           "(I)B" (dex-add-int at k)) 255)))))
                                (dex-check-cast "Ljava/lang/String;"
                                  (dex-invoke-virtual (java-field "attributes" "Ljava/util/HashMap;")
                                    "Ljava/util/HashMap;" "put"
                                    "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
                                    (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "toString"
                                      "()Ljava/lang/String;")))))
                            (return-from break-3)
                            case-11
                            (return-from break-3)))))))))))
        (java-return exif))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "NAMES" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 256)
        (dex-sget-object :self "TAG_IMAGE_WIDTH" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 257)
        (dex-sget-object :self "TAG_IMAGE_LENGTH" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 271)
        (dex-sget-object :self "TAG_MAKE" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 272)
        (dex-sget-object :self "TAG_MODEL" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 274)
        (dex-sget-object :self "TAG_ORIENTATION" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 305)
        (dex-sget-object :self "TAG_SOFTWARE" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 306)
        (dex-sget-object :self "TAG_DATETIME" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 36867)
        (dex-sget-object :self "TAG_DATETIME_ORIGINAL" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 37385)
        (dex-sget-object :self "TAG_FLASH" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 40962)
        (dex-sget-object :self "TAG_PIXEL_X_DIMENSION" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 40963)
        (dex-sget-object :self "TAG_PIXEL_Y_DIMENSION" "Ljava/lang/String;")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "NAMES" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 41987)
        (dex-sget-object :self "TAG_WHITE_BALANCE" "Ljava/lang/String;")))))
(java-class "Landroid/media/Image;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/AutoCloseable;") :access (:public :abstract)
    :source "android/media/Image.java")
  (:method "<init>" "()V" () (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getFormat" "()I" () (:public :abstract))
  (:method "getWidth" "()I" () (:public :abstract))
  (:method "getHeight" "()I" () (:public :abstract))
  (:method "getTimestamp" "()J" () (:public :abstract))
  (:method "setTimestamp" "(J)V" (timestamp) (:public))
  (:method "getCropRect" "()Landroid/graphics/Rect;" () (:public)
    (java-return (java-new "Landroid/graphics/Rect;" "(IIII)V" 0 0
                   (dex-invoke-virtual this :self "getWidth" "()I")
                   (dex-invoke-virtual this :self "getHeight" "()I"))))
  (:method "setCropRect" "(Landroid/graphics/Rect;)V" (crop-rect) (:public))
  (:method "getPlanes" "()[Landroid/media/Image$Plane;" () (:public :abstract))
  (:method "close" "()V" () (:public :abstract)))
(java-class "Landroid/media/Image$Plane;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract) :source "android/media/Image.java"
    :outer "Landroid/media/Image;")
  (:method "<init>" "()V" () (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getRowStride" "()I" () (:public :abstract))
  (:method "getPixelStride" "()I" () (:public :abstract))
  (:method "getBuffer" "()Ljava/nio/ByteBuffer;" () (:public :abstract)))
(java-class "Landroid/media/MediaCodec;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/MediaCodec.java")
  (:field "BUFFER_FLAG_KEY_FRAME" "I" (:public :static :final) 1)
  (:field "BUFFER_FLAG_CODEC_CONFIG" "I" (:public :static :final) 2)
  (:field "BUFFER_FLAG_END_OF_STREAM" "I" (:public :static :final) 4)
  (:field "BUFFER_FLAG_PARTIAL_FRAME" "I" (:public :static :final) 8)
  (:field "CONFIGURE_FLAG_ENCODE" "I" (:public :static :final) 1)
  (:field "INFO_TRY_AGAIN_LATER" "I" (:public :static :final) -1)
  (:field "INFO_OUTPUT_FORMAT_CHANGED" "I" (:public :static :final) -2)
  (:field "INFO_OUTPUT_BUFFERS_CHANGED" "I" (:public :static :final) -3)
  (:field "CRYPTO_MODE_UNENCRYPTED" "I" (:public :static :final) 0)
  (:field "CRYPTO_MODE_AES_CTR" "I" (:public :static :final) 1)
  (:field "CRYPTO_MODE_AES_CBC" "I" (:public :static :final) 2)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createDecoderByType" "(Ljava/lang/String;)Landroid/media/MediaCodec;" (type) (:public :static)
    (when (dex-if-eqz type)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "type"))))
    (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                 (java-string "snx: no decoder for " ("Ljava/lang/String;" type)))))
  (:method "createEncoderByType" "(Ljava/lang/String;)Landroid/media/MediaCodec;" (type) (:public :static)
    (when (dex-if-eqz type)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "type"))))
    (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                 (java-string "snx: no encoder for " ("Ljava/lang/String;" type)))))
  (:method "createByCodecName" "(Ljava/lang/String;)Landroid/media/MediaCodec;" (name) (:public :static)
    (when (dex-if-eqz name)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "name"))))
    (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                 (java-string "snx: no codec " ("Ljava/lang/String;" name)))))
  (:method "configure" "(Landroid/media/MediaFormat;Landroid/view/Surface;Landroid/media/MediaCrypto;I)V"
      (format surface crypto flags) (:public))
  (:method "start" "()V" () (:public))
  (:method "stop" "()V" () (:public))
  (:method "flush" "()V" () (:public))
  (:method "release" "()V" () (:public))
  (:method "reset" "()V" () (:public))
  (:method "dequeueInputBuffer" "(J)I" (timeout-us) (:public)
    (java-return (dex-sget :self "INFO_TRY_AGAIN_LATER" "I")))
  (:method "dequeueOutputBuffer" "(Landroid/media/MediaCodec$BufferInfo;J)I" (info timeout-us) (:public)
    (java-return (dex-sget :self "INFO_TRY_AGAIN_LATER" "I")))
  (:method "queueInputBuffer" "(IIIJI)V" (index offset size presentation-time-us flags) (:public))
  (:method "releaseOutputBuffer" "(IZ)V" (index render) (:public))
  (:method "getInputBuffer" "(I)Ljava/nio/ByteBuffer;" (index) (:public) (java-return 0))
  (:method "getOutputBuffer" "(I)Ljava/nio/ByteBuffer;" (index) (:public) (java-return 0))
  (:method "getInputBuffers" "()[Ljava/nio/ByteBuffer;" () (:public)
    (java-return (dex-new-array "[Ljava/nio/ByteBuffer;" 0)))
  (:method "getOutputBuffers" "()[Ljava/nio/ByteBuffer;" () (:public)
    (java-return (dex-new-array "[Ljava/nio/ByteBuffer;" 0)))
  (:method "getOutputFormat" "()Landroid/media/MediaFormat;" () (:public)
    (java-return (java-new "Landroid/media/MediaFormat;" "()V"))))
(java-class "Landroid/media/MediaCodec$BufferInfo;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/media/MediaCodec.java"
    :outer "Landroid/media/MediaCodec;")
  (:field "offset" "I" (:public))
  (:field "size" "I" (:public))
  (:field "flags" "I" (:public))
  (:field "presentationTimeUs" "J" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "set" "(IIJI)V" (new-offset new-size new-time-us new-flags) (:public)
    (java-set-field "offset" "I" new-offset)
    (java-set-field "size" "I" new-size)
    (java-set-field "presentationTimeUs" "J" new-time-us)
    (java-set-field "flags" "I" new-flags)))
(java-class "Landroid/media/MediaCodec$CryptoInfo;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/media/MediaCodec.java"
    :outer "Landroid/media/MediaCodec;")
  (:field "numSubSamples" "I" (:public))
  (:field "mode" "I" (:public))
  (:field "numBytesOfClearData" "[I" (:public))
  (:field "numBytesOfEncryptedData" "[I" (:public))
  (:field "key" "[B" (:public))
  (:field "iv" "[B" (:public))
  (:field "pattern" "Landroid/media/MediaCodec$CryptoInfo$Pattern;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "pattern" "Landroid/media/MediaCodec$CryptoInfo$Pattern;"
      (java-new "Landroid/media/MediaCodec$CryptoInfo$Pattern;" "(II)V" 0 0)))
  (:method "set" "(I[I[I[B[BI)V"
      (new-num-sub-samples new-num-bytes-of-clear-data new-num-bytes-of-encrypted-data new-key new-iv new-mode)
      (:public)
    (java-set-field "numSubSamples" "I" new-num-sub-samples)
    (java-set-field "numBytesOfClearData" "[I" new-num-bytes-of-clear-data)
    (java-set-field "numBytesOfEncryptedData" "[I" new-num-bytes-of-encrypted-data)
    (java-set-field "key" "[B" new-key)
    (java-set-field "iv" "[B" new-iv)
    (java-set-field "mode" "I" new-mode)
    (java-set-field "pattern" "Landroid/media/MediaCodec$CryptoInfo$Pattern;"
      (java-new "Landroid/media/MediaCodec$CryptoInfo$Pattern;" "(II)V" 0 0)))
  (:method "setPattern" "(Landroid/media/MediaCodec$CryptoInfo$Pattern;)V" (new-pattern) (:public)
    (java-set-field "pattern" "Landroid/media/MediaCodec$CryptoInfo$Pattern;"
      (if (dex-if-nez new-pattern)
        new-pattern
        (java-new "Landroid/media/MediaCodec$CryptoInfo$Pattern;" "(II)V" 0 0))))
  (:method "getPattern" "()Landroid/media/MediaCodec$CryptoInfo$Pattern;" () (:public)
    (java-return (java-new "Landroid/media/MediaCodec$CryptoInfo$Pattern;" "(II)V"
                   (dex-invoke-virtual (java-field "pattern" "Landroid/media/MediaCodec$CryptoInfo$Pattern;")
                     "Landroid/media/MediaCodec$CryptoInfo$Pattern;" "getEncryptBlocks" "()I")
                   (dex-invoke-virtual (java-field "pattern" "Landroid/media/MediaCodec$CryptoInfo$Pattern;")
                     "Landroid/media/MediaCodec$CryptoInfo$Pattern;" "getSkipBlocks" "()I")))))
(java-class "Landroid/media/MediaCodec$CryptoInfo$Pattern;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/media/MediaCodec.java"
    :outer "Landroid/media/MediaCodec$CryptoInfo;")
  (:field "encrypt" "I" (:private))
  (:field "skip" "I" (:private))
  (:method "<init>" "(II)V" (blocks-to-encrypt blocks-to-skip) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (dex-invoke-virtual this :self "set" "(II)V" blocks-to-encrypt blocks-to-skip))
  (:method "set" "(II)V" (blocks-to-encrypt blocks-to-skip) (:public)
    (java-set-field "encrypt" "I" blocks-to-encrypt)
    (java-set-field "skip" "I" blocks-to-skip))
  (:method "getSkipBlocks" "()I" () (:public) (java-return (java-field "skip" "I")))
  (:method "getEncryptBlocks" "()I" () (:public) (java-return (java-field "encrypt" "I"))))
(java-class "Landroid/media/MediaCrypto;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/MediaCrypto.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isCryptoSchemeSupported" "(Ljava/util/UUID;)Z" (uuid) (:public :static) (java-return 0))
  (:method "requiresSecureDecoderComponent" "(Ljava/lang/String;)Z" (mime) (:public) (java-return 0))
  (:method "setMediaDrmSession" "([B)V" (session-id) (:public))
  (:method "release" "()V" () (:public)))
(java-class "Landroid/media/MediaDescription;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/media/MediaDescription.java")
  (:field "BT_FOLDER_TYPE_MIXED" "J" (:public :static :final) 0)
  (:field "BT_FOLDER_TYPE_TITLES" "J" (:public :static :final) 1)
  (:field "BT_FOLDER_TYPE_ALBUMS" "J" (:public :static :final) 2)
  (:field "BT_FOLDER_TYPE_ARTISTS" "J" (:public :static :final) 3)
  (:field "BT_FOLDER_TYPE_GENRES" "J" (:public :static :final) 4)
  (:field "BT_FOLDER_TYPE_PLAYLISTS" "J" (:public :static :final) 5)
  (:field "BT_FOLDER_TYPE_YEARS" "J" (:public :static :final) 6)
  (:field "EXTRA_BT_FOLDER_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.extra.BT_FOLDER_TYPE"))
  (:field "mediaId" "Ljava/lang/String;" (:private :final))
  (:field "title" "Ljava/lang/CharSequence;" (:private :final))
  (:field "subtitle" "Ljava/lang/CharSequence;" (:private :final))
  (:field "description" "Ljava/lang/CharSequence;" (:private :final))
  (:field "icon" "Landroid/graphics/Bitmap;" (:private :final))
  (:field "iconUri" "Landroid/net/Uri;" (:private :final))
  (:field "mediaUri" "Landroid/net/Uri;" (:private :final))
  (:field "extras" "Landroid/os/Bundle;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>"
      "(Ljava/lang/String;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Landroid/graphics/Bitmap;Landroid/net/Uri;Landroid/os/Bundle;Landroid/net/Uri;)V"
      (media-id title subtitle description icon icon-uri extras media-uri) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "mediaId" "Ljava/lang/String;" media-id)
    (java-set-field "title" "Ljava/lang/CharSequence;" title)
    (java-set-field "subtitle" "Ljava/lang/CharSequence;" subtitle)
    (java-set-field "description" "Ljava/lang/CharSequence;" description)
    (java-set-field "icon" "Landroid/graphics/Bitmap;" icon)
    (java-set-field "iconUri" "Landroid/net/Uri;" icon-uri)
    (java-set-field "extras" "Landroid/os/Bundle;" extras)
    (java-set-field "mediaUri" "Landroid/net/Uri;" media-uri))
  (:method "getMediaId" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "mediaId" "Ljava/lang/String;")))
  (:method "getTitle" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "title" "Ljava/lang/CharSequence;")))
  (:method "getSubtitle" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "subtitle" "Ljava/lang/CharSequence;")))
  (:method "getDescription" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "description" "Ljava/lang/CharSequence;")))
  (:method "getIconBitmap" "()Landroid/graphics/Bitmap;" () (:public)
    (java-return (java-field "icon" "Landroid/graphics/Bitmap;")))
  (:method "getIconUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "iconUri" "Landroid/net/Uri;")))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "getMediaUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "mediaUri" "Landroid/net/Uri;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("Ljava/lang/CharSequence;" (java-field "title" "Ljava/lang/CharSequence;"))
                   ", " ("Ljava/lang/CharSequence;" (java-field "subtitle" "Ljava/lang/CharSequence;")) ", "
                   ("Ljava/lang/CharSequence;" (java-field "description" "Ljava/lang/CharSequence;")))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "mediaId" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeCharSequence" "(Ljava/lang/CharSequence;)V"
      (java-field "title" "Ljava/lang/CharSequence;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeCharSequence" "(Ljava/lang/CharSequence;)V"
      (java-field "subtitle" "Ljava/lang/CharSequence;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeCharSequence" "(Ljava/lang/CharSequence;)V"
      (java-field "description" "Ljava/lang/CharSequence;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V"
      (java-field "icon" "Landroid/graphics/Bitmap;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V"
      (java-field "iconUri" "Landroid/net/Uri;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeBundle" "(Landroid/os/Bundle;)V"
      (java-field "extras" "Landroid/os/Bundle;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V"
      (java-field "mediaUri" "Landroid/net/Uri;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/MediaDescription$1;" "()V"))))
(java-class "Landroid/media/MediaDescription$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/MediaDescription.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/MediaDescription;" (in) (:public)
    (java-return (java-new "Landroid/media/MediaDescription;"
                   "(Ljava/lang/String;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Landroid/graphics/Bitmap;Landroid/net/Uri;Landroid/os/Bundle;Landroid/net/Uri;)V"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readCharSequence"
                     "()Ljava/lang/CharSequence;")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readCharSequence"
                     "()Ljava/lang/CharSequence;")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readCharSequence"
                     "()Ljava/lang/CharSequence;")
                   (dex-check-cast "Landroid/graphics/Bitmap;"
                     (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                       "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))
                   (dex-check-cast "Landroid/net/Uri;"
                     (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                       "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readBundle" "()Landroid/os/Bundle;")
                   (dex-check-cast "Landroid/net/Uri;"
                     (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                       "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0)))))
  (:method "newArray" "(I)[Landroid/media/MediaDescription;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/MediaDescription;" size))))
(java-class "Landroid/media/MediaDescription$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/media/MediaDescription.java"
    :outer "Landroid/media/MediaDescription;")
  (:field "mediaId" "Ljava/lang/String;" (:private))
  (:field "title" "Ljava/lang/CharSequence;" (:private))
  (:field "subtitle" "Ljava/lang/CharSequence;" (:private))
  (:field "description" "Ljava/lang/CharSequence;" (:private))
  (:field "icon" "Landroid/graphics/Bitmap;" (:private))
  (:field "iconUri" "Landroid/net/Uri;" (:private))
  (:field "mediaUri" "Landroid/net/Uri;" (:private))
  (:field "extras" "Landroid/os/Bundle;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setMediaId" "(Ljava/lang/String;)Landroid/media/MediaDescription$Builder;" (media-id) (:public)
    (java-set-field "mediaId" "Ljava/lang/String;" media-id)
    (java-return this))
  (:method "setTitle" "(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;" (title) (:public)
    (java-set-field "title" "Ljava/lang/CharSequence;" title)
    (java-return this))
  (:method "setSubtitle" "(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;" (subtitle)
      (:public)
    (java-set-field "subtitle" "Ljava/lang/CharSequence;" subtitle)
    (java-return this))
  (:method "setDescription" "(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;" (description)
      (:public)
    (java-set-field "description" "Ljava/lang/CharSequence;" description)
    (java-return this))
  (:method "setIconBitmap" "(Landroid/graphics/Bitmap;)Landroid/media/MediaDescription$Builder;" (icon)
      (:public)
    (java-set-field "icon" "Landroid/graphics/Bitmap;" icon)
    (java-return this))
  (:method "setIconUri" "(Landroid/net/Uri;)Landroid/media/MediaDescription$Builder;" (icon-uri) (:public)
    (java-set-field "iconUri" "Landroid/net/Uri;" icon-uri)
    (java-return this))
  (:method "setExtras" "(Landroid/os/Bundle;)Landroid/media/MediaDescription$Builder;" (extras) (:public)
    (java-set-field "extras" "Landroid/os/Bundle;" extras)
    (java-return this))
  (:method "setMediaUri" "(Landroid/net/Uri;)Landroid/media/MediaDescription$Builder;" (media-uri) (:public)
    (java-set-field "mediaUri" "Landroid/net/Uri;" media-uri)
    (java-return this))
  (:method "build" "()Landroid/media/MediaDescription;" () (:public)
    (java-return (java-new "Landroid/media/MediaDescription;"
                   "(Ljava/lang/String;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Landroid/graphics/Bitmap;Landroid/net/Uri;Landroid/os/Bundle;Landroid/net/Uri;)V"
                   (java-field "mediaId" "Ljava/lang/String;") (java-field "title" "Ljava/lang/CharSequence;")
                   (java-field "subtitle" "Ljava/lang/CharSequence;")
                   (java-field "description" "Ljava/lang/CharSequence;")
                   (java-field "icon" "Landroid/graphics/Bitmap;") (java-field "iconUri" "Landroid/net/Uri;")
                   (java-field "extras" "Landroid/os/Bundle;") (java-field "mediaUri" "Landroid/net/Uri;")))))
(java-class "Landroid/media/MediaDrm;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/AutoCloseable;") :access (:public :final)
    :source "android/media/MediaDrm.java")
  (:method "isCryptoSchemeSupported" "(Ljava/util/UUID;)Z" (uuid) (:public :static) (java-return 0))
  (:method "<init>" "(Ljava/util/UUID;)V" (uuid) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (dex-throw (java-new "Landroid/media/MediaDrm$UnsupportedSchemeException;" "(Ljava/lang/String;)V"
                 (dex-const-string "snx: no DRM"))))
  (:method "close" "()V" () (:public))
  (:method "release" "()V" () (:public)))
(java-class "Landroid/media/MediaDrm$UnsupportedSchemeException;"
  (:super "Ljava/lang/Exception;" :access (:public :static :final) :source "android/media/MediaDrm.java"
    :outer "Landroid/media/MediaDrm;")
  (:method "<init>" "(Ljava/lang/String;)V" (detail-message) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;)V" detail-message)))
(java-class "Landroid/media/MediaExtractor;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/MediaExtractor.java")
  (:field "SEEK_TO_PREVIOUS_SYNC" "I" (:public :static :final) 0)
  (:field "SEEK_TO_NEXT_SYNC" "I" (:public :static :final) 1)
  (:field "SEEK_TO_CLOSEST_SYNC" "I" (:public :static :final) 2)
  (:field "SAMPLE_FLAG_SYNC" "I" (:public :static :final) 1)
  (:field "SAMPLE_FLAG_ENCRYPTED" "I" (:public :static :final) 2)
  (:field "SAMPLE_FLAG_PARTIAL_FRAME" "I" (:public :static :final) 4)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setDataSource" "(Ljava/lang/String;)V" (path) (:public)
    (when (and
            (dex-if-nez (dex-invoke-virtual path "Ljava/lang/String;" "contains" "(Ljava/lang/CharSequence;)Z"
                          (dex-const-string "://")))
            (not (dex-if-nez (dex-invoke-virtual path "Ljava/lang/String;" "startsWith"
                               "(Ljava/lang/String;)Z" (dex-const-string "file://")))))
      (java-return))
    (let ((f (java-new "Ljava/io/File;" "(Ljava/lang/String;)V"
               (if (dex-if-nez (dex-invoke-virtual path "Ljava/lang/String;" "startsWith"
                                 "(Ljava/lang/String;)Z" (dex-const-string "file://")))
                 (dex-invoke-virtual path "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" 7)
                 path))))
      (when (not (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "canRead" "()Z")))
        (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                     (dex-const-string "Failed to instantiate extractor."))))))
  (:method "setDataSource" "(Ljava/lang/String;Ljava/util/Map;)V" (path headers) (:public)
    (dex-invoke-virtual this :self "setDataSource" "(Ljava/lang/String;)V" path))
  (:method "setDataSource" "(Landroid/content/Context;Landroid/net/Uri;Ljava/util/Map;)V"
      (context uri headers) (:public))
  (:method "setDataSource" "(Ljava/io/FileDescriptor;)V" (fd) (:public))
  (:method "setDataSource" "(Ljava/io/FileDescriptor;JJ)V" (fd offset length) (:public))
  (:method "setDataSource" "(Landroid/content/res/AssetFileDescriptor;)V" (afd) (:public))
  (:method "getTrackCount" "()I" () (:public) (java-return 0))
  (:method "getTrackFormat" "(I)Landroid/media/MediaFormat;" (index) (:public)
    (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                 (java-string "track " ("I" index) " does not exist"))))
  (:method "selectTrack" "(I)V" (index) (:public)
    (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                 (java-string "track " ("I" index) " does not exist"))))
  (:method "unselectTrack" "(I)V" (index) (:public)
    (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                 (java-string "track " ("I" index) " does not exist"))))
  (:method "seekTo" "(JI)V" (time-us mode) (:public))
  (:method "advance" "()Z" () (:public) (java-return 0))
  (:method "readSampleData" "(Ljava/nio/ByteBuffer;I)I" (byte-buf offset) (:public) (java-return -1))
  (:method "getSampleTrackIndex" "()I" () (:public) (java-return -1))
  (:method "getSampleTime" "()J" () (:public) (java-return (dex-int-to-long -1)))
  (:method "getSampleSize" "()J" () (:public) (java-return (dex-int-to-long -1)))
  (:method "getSampleFlags" "()I" () (:public) (java-return -1))
  (:method "getCachedDuration" "()J" () (:public) (java-return (dex-int-to-long -1)))
  (:method "hasCacheReachedEndOfStream" "()Z" () (:public) (java-return 1))
  (:method "release" "()V" () (:public)))
(java-class "Landroid/media/MediaFormat;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/MediaFormat.java")
  (:field "KEY_MIME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "mime"))
  (:field "KEY_LANGUAGE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "language"))
  (:field "KEY_SAMPLE_RATE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "sample-rate"))
  (:field "KEY_CHANNEL_COUNT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "channel-count"))
  (:field "KEY_WIDTH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "width"))
  (:field "KEY_HEIGHT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "height"))
  (:field "KEY_MAX_WIDTH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "max-width"))
  (:field "KEY_MAX_HEIGHT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "max-height"))
  (:field "KEY_MAX_INPUT_SIZE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "max-input-size"))
  (:field "KEY_BIT_RATE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "bitrate"))
  (:field "KEY_COLOR_FORMAT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "color-format"))
  (:field "KEY_FRAME_RATE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "frame-rate"))
  (:field "KEY_I_FRAME_INTERVAL" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "i-frame-interval"))
  (:field "KEY_DURATION" "Ljava/lang/String;" (:public :static :final) (dex-const-string "durationUs"))
  (:field "KEY_IS_ADTS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "is-adts"))
  (:field "KEY_AAC_PROFILE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "aac-profile"))
  (:field "KEY_PROFILE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "profile"))
  (:field "KEY_LEVEL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "level"))
  (:field "KEY_ROTATION" "Ljava/lang/String;" (:public :static :final) (dex-const-string "rotation-degrees"))
  (:field "KEY_PCM_ENCODING" "Ljava/lang/String;" (:public :static :final) (dex-const-string "pcm-encoding"))
  (:field "KEY_CHANNEL_MASK" "Ljava/lang/String;" (:public :static :final) (dex-const-string "channel-mask"))
  (:field "KEY_TRACK_ID" "Ljava/lang/String;" (:public :static :final) (dex-const-string "track-id"))
  (:field "MIMETYPE_VIDEO_AVC" "Ljava/lang/String;" (:public :static :final) (dex-const-string "video/avc"))
  (:field "MIMETYPE_VIDEO_HEVC" "Ljava/lang/String;" (:public :static :final) (dex-const-string "video/hevc"))
  (:field "MIMETYPE_VIDEO_VP8" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "video/x-vnd.on2.vp8"))
  (:field "MIMETYPE_VIDEO_VP9" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "video/x-vnd.on2.vp9"))
  (:field "MIMETYPE_VIDEO_AV1" "Ljava/lang/String;" (:public :static :final) (dex-const-string "video/av01"))
  (:field "MIMETYPE_AUDIO_AAC" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "audio/mp4a-latm"))
  (:field "MIMETYPE_AUDIO_MPEG" "Ljava/lang/String;" (:public :static :final) (dex-const-string "audio/mpeg"))
  (:field "MIMETYPE_AUDIO_OPUS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "audio/opus"))
  (:field "MIMETYPE_AUDIO_VORBIS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "audio/vorbis"))
  (:field "MIMETYPE_AUDIO_RAW" "Ljava/lang/String;" (:public :static :final) (dex-const-string "audio/raw"))
  (:field "map" "Ljava/util/HashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "map" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "<init>" "(Landroid/media/MediaFormat;)V" (other) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "map" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "putAll"
      "(Ljava/util/Map;)V" (dex-iget-object other :self "map" "Ljava/util/HashMap;")))
  (:method "createAudioFormat" "(Ljava/lang/String;II)Landroid/media/MediaFormat;"
      (mime sample-rate channel-count) (:public :static)
    (let ((f (java-new :self "()V")))
      (dex-invoke-virtual f :self "setString" "(Ljava/lang/String;Ljava/lang/String;)V"
        (dex-sget-object :self "KEY_MIME" "Ljava/lang/String;") mime)
      (dex-invoke-virtual f :self "setInteger" "(Ljava/lang/String;I)V"
        (dex-sget-object :self "KEY_SAMPLE_RATE" "Ljava/lang/String;") sample-rate)
      (dex-invoke-virtual f :self "setInteger" "(Ljava/lang/String;I)V"
        (dex-sget-object :self "KEY_CHANNEL_COUNT" "Ljava/lang/String;") channel-count)
      (java-return f)))
  (:method "createVideoFormat" "(Ljava/lang/String;II)Landroid/media/MediaFormat;" (mime width height)
      (:public :static)
    (let ((f (java-new :self "()V")))
      (dex-invoke-virtual f :self "setString" "(Ljava/lang/String;Ljava/lang/String;)V"
        (dex-sget-object :self "KEY_MIME" "Ljava/lang/String;") mime)
      (dex-invoke-virtual f :self "setInteger" "(Ljava/lang/String;I)V"
        (dex-sget-object :self "KEY_WIDTH" "Ljava/lang/String;") width)
      (dex-invoke-virtual f :self "setInteger" "(Ljava/lang/String;I)V"
        (dex-sget-object :self "KEY_HEIGHT" "Ljava/lang/String;") height)
      (java-return f)))
  (:method "containsKey" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "containsKey" "(Ljava/lang/Object;)Z" name)))
  (:method "getKeys" "()Ljava/util/Set;" () (:public)
    (java-return (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "keySet"
                   "()Ljava/util/Set;")))
  (:method "removeKey" "(Ljava/lang/String;)V" (name) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "remove"
      "(Ljava/lang/Object;)Ljava/lang/Object;" name))
  (:method "getInteger" "(Ljava/lang/String;)I" (name) (:public)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Integer;"
                     (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                       "(Ljava/lang/Object;)Ljava/lang/Object;" name)) "Ljava/lang/Integer;" "intValue" "()I")))
  (:method "getInteger" "(Ljava/lang/String;I)I" (name default-value) (:public)
    (let ((v (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" name)))
      (java-return (if (dex-if-nez v)
                     (dex-invoke-virtual (dex-check-cast "Ljava/lang/Integer;" v) "Ljava/lang/Integer;"
                       "intValue" "()I")
                     default-value))))
  (:method "getLong" "(Ljava/lang/String;)J" (name) (:public)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Long;"
                     (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                       "(Ljava/lang/Object;)Ljava/lang/Object;" name)) "Ljava/lang/Long;" "longValue" "()J")))
  (:method "getLong" "(Ljava/lang/String;J)J" (name default-value) (:public)
    (let ((v (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" name)))
      (java-return (if (dex-if-nez v)
                     (dex-invoke-virtual (dex-check-cast "Ljava/lang/Long;" v) "Ljava/lang/Long;" "longValue"
                       "()J")
                     default-value))))
  (:method "getFloat" "(Ljava/lang/String;)F" (name) (:public)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Float;"
                     (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                       "(Ljava/lang/Object;)Ljava/lang/Object;" name)) "Ljava/lang/Float;" "floatValue" "()F")))
  (:method "getFloat" "(Ljava/lang/String;F)F" (name default-value) (:public)
    (let ((v (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" name)))
      (java-return (if (dex-if-nez v)
                     (dex-invoke-virtual (dex-check-cast "Ljava/lang/Float;" v) "Ljava/lang/Float;"
                       "floatValue" "()F")
                     default-value))))
  (:method "getString" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:public)
    (java-return (dex-check-cast "Ljava/lang/String;"
                   (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                     "(Ljava/lang/Object;)Ljava/lang/Object;" name))))
  (:method "getString" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (name default-value)
      (:public)
    (let ((v (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" name)))
      (java-return (if (dex-if-nez v) (dex-check-cast "Ljava/lang/String;" v) default-value))))
  (:method "getByteBuffer" "(Ljava/lang/String;)Ljava/nio/ByteBuffer;" (name) (:public)
    (java-return (dex-check-cast "Ljava/nio/ByteBuffer;"
                   (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                     "(Ljava/lang/Object;)Ljava/lang/Object;" name))))
  (:method "setInteger" "(Ljava/lang/String;I)V" (name value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value)))
  (:method "setLong" "(Ljava/lang/String;J)V" (name value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
      (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value)))
  (:method "setFloat" "(Ljava/lang/String;F)V" (name value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
      (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;" value)))
  (:method "setString" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name value))
  (:method "setByteBuffer" "(Ljava/lang/String;Ljava/nio/ByteBuffer;)V" (name bytes) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name bytes))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "toString"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/media/MediaMetadata;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/media/MediaMetadata.java")
  (:field "METADATA_KEY_TITLE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.TITLE"))
  (:field "METADATA_KEY_ARTIST" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.ARTIST"))
  (:field "METADATA_KEY_DURATION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.DURATION"))
  (:field "METADATA_KEY_ALBUM" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.ALBUM"))
  (:field "METADATA_KEY_AUTHOR" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.AUTHOR"))
  (:field "METADATA_KEY_WRITER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.WRITER"))
  (:field "METADATA_KEY_COMPOSER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.COMPOSER"))
  (:field "METADATA_KEY_COMPILATION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.COMPILATION"))
  (:field "METADATA_KEY_DATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.DATE"))
  (:field "METADATA_KEY_YEAR" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.YEAR"))
  (:field "METADATA_KEY_GENRE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.GENRE"))
  (:field "METADATA_KEY_TRACK_NUMBER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.TRACK_NUMBER"))
  (:field "METADATA_KEY_NUM_TRACKS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.NUM_TRACKS"))
  (:field "METADATA_KEY_DISC_NUMBER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.DISC_NUMBER"))
  (:field "METADATA_KEY_ALBUM_ARTIST" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.ALBUM_ARTIST"))
  (:field "METADATA_KEY_ART" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.ART"))
  (:field "METADATA_KEY_ART_URI" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.ART_URI"))
  (:field "METADATA_KEY_ALBUM_ART" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.ALBUM_ART"))
  (:field "METADATA_KEY_ALBUM_ART_URI" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.ALBUM_ART_URI"))
  (:field "METADATA_KEY_USER_RATING" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.USER_RATING"))
  (:field "METADATA_KEY_RATING" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.RATING"))
  (:field "METADATA_KEY_DISPLAY_TITLE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.DISPLAY_TITLE"))
  (:field "METADATA_KEY_DISPLAY_SUBTITLE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.DISPLAY_SUBTITLE"))
  (:field "METADATA_KEY_DISPLAY_DESCRIPTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.DISPLAY_DESCRIPTION"))
  (:field "METADATA_KEY_DISPLAY_ICON" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.DISPLAY_ICON"))
  (:field "METADATA_KEY_DISPLAY_ICON_URI" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.DISPLAY_ICON_URI"))
  (:field "METADATA_KEY_MEDIA_ID" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.MEDIA_ID"))
  (:field "METADATA_KEY_MEDIA_URI" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.MEDIA_URI"))
  (:field "METADATA_KEY_BT_FOLDER_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.metadata.BT_FOLDER_TYPE"))
  (:field "bundle" "Landroid/os/Bundle;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/os/Bundle;)V" (bundle) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "bundle" "Landroid/os/Bundle;"
      (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V" bundle)))
  (:method "containsKey" "(Ljava/lang/String;)Z" (key) (:public)
    (java-return (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                   "containsKey" "(Ljava/lang/String;)Z" key)))
  (:method "getText" "(Ljava/lang/String;)Ljava/lang/CharSequence;" (key) (:public)
    (java-return (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                   "getCharSequence" "(Ljava/lang/String;)Ljava/lang/CharSequence;" key)))
  (:method "getString" "(Ljava/lang/String;)Ljava/lang/String;" (key) (:public)
    (let ((t% (dex-invoke-virtual this :self "getText" "(Ljava/lang/String;)Ljava/lang/CharSequence;" key)))
      (java-return (if (dex-if-nez t%)
                     (dex-invoke-interface t% "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")
                     0))))
  (:method "getLong" "(Ljava/lang/String;)J" (key) (:public)
    (java-return (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                   "getLong" "(Ljava/lang/String;J)J" key (dex-int-to-long 0))))
  (:method "getRating" "(Ljava/lang/String;)Landroid/media/Rating;" (key) (:public)
    (java-return (dex-check-cast "Landroid/media/Rating;"
                   (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getParcelable" "(Ljava/lang/String;)Landroid/os/Parcelable;" key))))
  (:method "getBitmap" "(Ljava/lang/String;)Landroid/graphics/Bitmap;" (key) (:public)
    (java-return (dex-check-cast "Landroid/graphics/Bitmap;"
                   (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getParcelable" "(Ljava/lang/String;)Landroid/os/Parcelable;" key))))
  (:method "size" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "size"
                   "()I")))
  (:method "keySet" "()Ljava/util/Set;" () (:public)
    (java-return (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                   "keySet" "()Ljava/util/Set;")))
  (:method "getDescription" "()Landroid/media/MediaDescription;" () (:public)
    (let ((b (dex-invoke-virtual (java-new "Landroid/media/MediaDescription$Builder;" "()V")
               "Landroid/media/MediaDescription$Builder;" "setMediaId"
               "(Ljava/lang/String;)Landroid/media/MediaDescription$Builder;"
               (dex-invoke-virtual this :self "getString" "(Ljava/lang/String;)Ljava/lang/String;"
                 (dex-sget-object :self "METADATA_KEY_MEDIA_ID" "Ljava/lang/String;")))))
      (let ((title (dex-invoke-virtual this :self "getText" "(Ljava/lang/String;)Ljava/lang/CharSequence;"
                     (dex-sget-object :self "METADATA_KEY_DISPLAY_TITLE" "Ljava/lang/String;"))))
        (if (dex-if-nez title)
          (dex-invoke-virtual
            (dex-invoke-virtual
              (dex-invoke-virtual b "Landroid/media/MediaDescription$Builder;" "setTitle"
                "(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;" title)
              "Landroid/media/MediaDescription$Builder;" "setSubtitle"
              "(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;"
              (dex-invoke-virtual this :self "getText" "(Ljava/lang/String;)Ljava/lang/CharSequence;"
                (dex-sget-object :self "METADATA_KEY_DISPLAY_SUBTITLE" "Ljava/lang/String;")))
            "Landroid/media/MediaDescription$Builder;" "setDescription"
            "(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;"
            (dex-invoke-virtual this :self "getText" "(Ljava/lang/String;)Ljava/lang/CharSequence;"
              (dex-sget-object :self "METADATA_KEY_DISPLAY_DESCRIPTION" "Ljava/lang/String;")))
          (dex-invoke-virtual
            (dex-invoke-virtual
              (dex-invoke-virtual b "Landroid/media/MediaDescription$Builder;" "setTitle"
                "(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;"
                (dex-invoke-virtual this :self "getText" "(Ljava/lang/String;)Ljava/lang/CharSequence;"
                  (dex-sget-object :self "METADATA_KEY_TITLE" "Ljava/lang/String;")))
              "Landroid/media/MediaDescription$Builder;" "setSubtitle"
              "(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;"
              (dex-invoke-virtual this :self "getText" "(Ljava/lang/String;)Ljava/lang/CharSequence;"
                (dex-sget-object :self "METADATA_KEY_ARTIST" "Ljava/lang/String;")))
            "Landroid/media/MediaDescription$Builder;" "setDescription"
            "(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;"
            (dex-invoke-virtual this :self "getText" "(Ljava/lang/String;)Ljava/lang/CharSequence;"
              (dex-sget-object :self "METADATA_KEY_ALBUM" "Ljava/lang/String;"))))
        (let ((icon (dex-invoke-virtual this :self "getBitmap" "(Ljava/lang/String;)Landroid/graphics/Bitmap;"
                      (dex-sget-object :self "METADATA_KEY_DISPLAY_ICON" "Ljava/lang/String;"))))
          (when (dex-if-eqz icon)
            (setq icon (dex-invoke-virtual this :self "getBitmap"
                         "(Ljava/lang/String;)Landroid/graphics/Bitmap;"
                         (dex-sget-object :self "METADATA_KEY_ART" "Ljava/lang/String;"))))
          (when (dex-if-eqz icon)
            (setq icon (dex-invoke-virtual this :self "getBitmap"
                         "(Ljava/lang/String;)Landroid/graphics/Bitmap;"
                         (dex-sget-object :self "METADATA_KEY_ALBUM_ART" "Ljava/lang/String;"))))
          (let ((icon-uri (dex-invoke-virtual this :self "getString" "(Ljava/lang/String;)Ljava/lang/String;"
                            (dex-sget-object :self "METADATA_KEY_DISPLAY_ICON_URI" "Ljava/lang/String;"))))
            (when (dex-if-eqz icon-uri)
              (setq icon-uri (dex-invoke-virtual this :self "getString"
                               "(Ljava/lang/String;)Ljava/lang/String;"
                               (dex-sget-object :self "METADATA_KEY_ART_URI" "Ljava/lang/String;"))))
            (when (dex-if-eqz icon-uri)
              (setq icon-uri (dex-invoke-virtual this :self "getString"
                               "(Ljava/lang/String;)Ljava/lang/String;"
                               (dex-sget-object :self "METADATA_KEY_ALBUM_ART_URI" "Ljava/lang/String;"))))
            (let ((media-uri (dex-invoke-virtual this :self "getString"
                               "(Ljava/lang/String;)Ljava/lang/String;"
                               (dex-sget-object :self "METADATA_KEY_MEDIA_URI" "Ljava/lang/String;"))))
              (java-return (dex-invoke-virtual
                             (dex-invoke-virtual
                               (dex-invoke-virtual
                                 (dex-invoke-virtual b "Landroid/media/MediaDescription$Builder;"
                                   "setIconBitmap"
                                   "(Landroid/graphics/Bitmap;)Landroid/media/MediaDescription$Builder;" icon)
                                 "Landroid/media/MediaDescription$Builder;" "setIconUri"
                                 "(Landroid/net/Uri;)Landroid/media/MediaDescription$Builder;"
                                 (if (dex-if-nez icon-uri)
                                   (dex-invoke-static "Landroid/net/Uri;" "parse"
                                     "(Ljava/lang/String;)Landroid/net/Uri;" icon-uri)
                                   0)) "Landroid/media/MediaDescription$Builder;" "setMediaUri"
                               "(Landroid/net/Uri;)Landroid/media/MediaDescription$Builder;"
                               (if (dex-if-nez media-uri)
                                 (dex-invoke-static "Landroid/net/Uri;" "parse"
                                   "(Ljava/lang/String;)Landroid/net/Uri;" media-uri)
                                 0)) "Landroid/media/MediaDescription$Builder;" "build"
                             "()Landroid/media/MediaDescription;"))))))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((m 0))
      (block method
        (when (or
                (not (java-instance m :self o))
                (dex-if-ne (dex-invoke-virtual m :self "size" "()I")
                  (dex-invoke-virtual this :self "size" "()I")))
          (java-return 0))
        (java-for-each (k "Ljava/util/Set;" (dex-invoke-virtual this :self "keySet" "()Ljava/util/Set;")
                         :as "Ljava/lang/String;")
          (when (not (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                   "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                   (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;")
                                     "Landroid/os/Bundle;" "get" "(Ljava/lang/String;)Ljava/lang/Object;" k)
                                   (dex-invoke-virtual
                                     (dex-iget-object m :self "bundle" "Landroid/os/Bundle;")
                                     "Landroid/os/Bundle;" "get" "(Ljava/lang/String;)Ljava/lang/Object;" k))))
            (java-return 0)))
        (java-return 1))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-interface (dex-invoke-virtual this :self "keySet" "()Ljava/util/Set;")
                   "Ljava/util/Set;" "hashCode" "()I")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeBundle" "(Landroid/os/Bundle;)V"
      (java-field "bundle" "Landroid/os/Bundle;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/MediaMetadata$1;" "()V"))))
(java-class "Landroid/media/MediaMetadata$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/MediaMetadata.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/MediaMetadata;" (in) (:public)
    (java-return (java-new "Landroid/media/MediaMetadata;" "(Landroid/os/Bundle;)V"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readBundle" "()Landroid/os/Bundle;"))))
  (:method "newArray" "(I)[Landroid/media/MediaMetadata;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/MediaMetadata;" size))))
(java-class "Landroid/media/MediaMetadata$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/media/MediaMetadata.java"
    :outer "Landroid/media/MediaMetadata;")
  (:field "bundle" "Landroid/os/Bundle;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "bundle" "Landroid/os/Bundle;" (java-new "Landroid/os/Bundle;" "()V")))
  (:method "<init>" "(Landroid/media/MediaMetadata;)V" (source) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "bundle" "Landroid/os/Bundle;"
      (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V"
        (dex-iget-object source "Landroid/media/MediaMetadata;" "bundle" "Landroid/os/Bundle;"))))
  (:method "putText" "(Ljava/lang/String;Ljava/lang/CharSequence;)Landroid/media/MediaMetadata$Builder;"
      (key value) (:public)
    (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putCharSequence"
      "(Ljava/lang/String;Ljava/lang/CharSequence;)V" key value)
    (java-return this))
  (:method "putString" "(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;"
      (key value) (:public)
    (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putCharSequence"
      "(Ljava/lang/String;Ljava/lang/CharSequence;)V" key value)
    (java-return this))
  (:method "putLong" "(Ljava/lang/String;J)Landroid/media/MediaMetadata$Builder;" (key value) (:public)
    (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putLong"
      "(Ljava/lang/String;J)V" key value)
    (java-return this))
  (:method "putRating" "(Ljava/lang/String;Landroid/media/Rating;)Landroid/media/MediaMetadata$Builder;"
      (key value) (:public)
    (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putParcelable"
      "(Ljava/lang/String;Landroid/os/Parcelable;)V" key value)
    (java-return this))
  (:method "putBitmap" "(Ljava/lang/String;Landroid/graphics/Bitmap;)Landroid/media/MediaMetadata$Builder;"
      (key value) (:public)
    (dex-invoke-virtual (java-field "bundle" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putParcelable"
      "(Ljava/lang/String;Landroid/os/Parcelable;)V" key value)
    (java-return this))
  (:method "build" "()Landroid/media/MediaMetadata;" () (:public)
    (java-return (java-new "Landroid/media/MediaMetadata;" "(Landroid/os/Bundle;)V"
                   (java-field "bundle" "Landroid/os/Bundle;")))))
(java-class "Landroid/media/MediaMetadataEditor;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/media/MediaMetadataEditor.java")
  (:field "BITMAP_KEY_ARTWORK" "I" (:public :static :final) 100)
  (:field "RATING_KEY_BY_OTHERS" "I" (:public :static :final) 101)
  (:field "RATING_KEY_BY_USER" "I" (:public :static :final) 268435457)
  (:field "mApplied" "Z" (:protected))
  (:field "values" "Ljava/util/HashMap;" (:protected :final))
  (:field "editable" "Ljava/util/HashSet;" (:private :final))
  (:method "<init>" "()V" () (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "values" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "editable" "Ljava/util/HashSet;" (java-new "Ljava/util/HashSet;" "()V")))
  (:method "check" "()V" () (:private)
    (when (dex-if-nez (java-field "mApplied" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Can't edit a previously applied MediaMetadataEditor")))))
  (:method "clear" "()V" () (:public :synchronized)
    (dex-invoke-direct this :self "check" "()V")
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "clear" "()V"))
  (:method "addEditableKey" "(I)V" (key) (:public :synchronized)
    (dex-invoke-direct this :self "check" "()V")
    (dex-invoke-virtual (java-field "editable" "Ljava/util/HashSet;") "Ljava/util/HashSet;" "add"
      "(Ljava/lang/Object;)Z" (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" key)))
  (:method "removeEditableKeys" "()V" () (:public :synchronized)
    (dex-invoke-direct this :self "check" "()V")
    (dex-invoke-virtual (java-field "editable" "Ljava/util/HashSet;") "Ljava/util/HashSet;" "clear" "()V"))
  (:method "getEditableKeys" "()[I" () (:public :synchronized)
    (java-return (if (dex-if-nez (dex-invoke-virtual (java-field "editable" "Ljava/util/HashSet;")
                                   "Ljava/util/HashSet;" "isEmpty" "()Z"))
                   0
                   (dex-invoke-interface
                     (dex-invoke-interface
                       (dex-invoke-virtual (java-field "editable" "Ljava/util/HashSet;") "Ljava/util/HashSet;"
                         "stream" "()Ljava/util/stream/Stream;") "Ljava/util/stream/Stream;" "mapToInt"
                       "(Ljava/util/function/ToIntFunction;)Ljava/util/stream/IntStream;"
                       (dex-invoke-custom "Ljava/util/function/ToIntFunction;" "applyAsInt"
                         "(Ljava/lang/Object;)I" (:invoke-virtual "Ljava/lang/Integer;" "intValue" "()I")))
                     "Ljava/util/stream/IntStream;" "toArray" "()[I"))))
  (:method "putString" "(ILjava/lang/String;)Landroid/media/MediaMetadataEditor;" (key value)
      (:public :synchronized)
    (dex-invoke-direct this :self "check" "()V")
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" key) value)
    (java-return this))
  (:method "putLong" "(IJ)Landroid/media/MediaMetadataEditor;" (key value) (:public :synchronized)
    (dex-invoke-direct this :self "check" "()V")
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" key)
      (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value))
    (java-return this))
  (:method "putBitmap" "(ILandroid/graphics/Bitmap;)Landroid/media/MediaMetadataEditor;" (key bitmap)
      (:public :synchronized)
    (dex-invoke-direct this :self "check" "()V")
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" key) bitmap)
    (java-return this))
  (:method "putObject" "(ILjava/lang/Object;)Landroid/media/MediaMetadataEditor;" (key value)
      (:public :synchronized)
    (dex-invoke-direct this :self "check" "()V")
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" key) value)
    (java-return this))
  (:method "getLong" "(IJ)J" (key default-value) (:public :synchronized)
    :form
    (let ((l 0))
      (block method
        (let ((v (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                   "(Ljava/lang/Object;)Ljava/lang/Object;"
                   (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" key))))
          (java-return (if (java-instance l "Ljava/lang/Long;" v)
                         (dex-invoke-virtual l "Ljava/lang/Long;" "longValue" "()J")
                         default-value))))))
  (:method "getString" "(ILjava/lang/String;)Ljava/lang/String;" (key default-value) (:public :synchronized)
    :form
    (let ((s 0))
      (block method
        (let ((v (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                   "(Ljava/lang/Object;)Ljava/lang/Object;"
                   (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" key))))
          (java-return (if (java-instance s "Ljava/lang/String;" v) s default-value))))))
  (:method "getBitmap" "(ILandroid/graphics/Bitmap;)Landroid/graphics/Bitmap;" (key default-value)
      (:public :synchronized)
    :form
    (let ((b 0))
      (block method
        (let ((v (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                   "(Ljava/lang/Object;)Ljava/lang/Object;"
                   (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" key))))
          (java-return (if (java-instance b "Landroid/graphics/Bitmap;" v) b default-value))))))
  (:method "getObject" "(ILjava/lang/Object;)Ljava/lang/Object;" (key default-value) (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "getOrDefault" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                   (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" key)
                   default-value)))
  (:method "apply" "()V" () (:public :abstract)))
(java-class "Landroid/media/MediaMetadataRetriever;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/AutoCloseable;") :access (:public)
    :source "android/media/MediaMetadataRetriever.java")
  (:field "METADATA_KEY_DURATION" "I" (:public :static :final) 9)
  (:field "METADATA_KEY_MIMETYPE" "I" (:public :static :final) 12)
  (:field "METADATA_KEY_VIDEO_WIDTH" "I" (:public :static :final) 18)
  (:field "METADATA_KEY_VIDEO_HEIGHT" "I" (:public :static :final) 19)
  (:field "OPTION_PREVIOUS_SYNC" "I" (:public :static :final) 0)
  (:field "OPTION_NEXT_SYNC" "I" (:public :static :final) 1)
  (:field "OPTION_CLOSEST_SYNC" "I" (:public :static :final) 2)
  (:field "OPTION_CLOSEST" "I" (:public :static :final) 3)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setDataSource" "(Ljava/lang/String;)V" (path) (:public))
  (:method "setDataSource" "(Landroid/content/Context;Landroid/net/Uri;)V" (context uri) (:public))
  (:method "setDataSource" "(Ljava/io/FileDescriptor;)V" (fd) (:public))
  (:method "extractMetadata" "(I)Ljava/lang/String;" (key-code) (:public) (java-return 0))
  (:method "getFrameAtTime" "(J)Landroid/graphics/Bitmap;" (time-us) (:public) (java-return 0))
  (:method "getFrameAtTime" "(JI)Landroid/graphics/Bitmap;" (time-us option) (:public) (java-return 0))
  (:method "getFrameAtTime" "()Landroid/graphics/Bitmap;" () (:public) (java-return 0))
  (:method "getScaledFrameAtTime" "(JIII)Landroid/graphics/Bitmap;" (time-us option dst-width dst-height)
      (:public)
    (java-return 0))
  (:method "close" "()V" () (:public))
  (:method "release" "()V" () (:public)))
(java-class "Landroid/media/MediaPlayer;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/media/MediaPlayer.java")
  (:field "MEDIA_ERROR_UNKNOWN" "I" (:public :static :final) 1)
  (:field "MEDIA_ERROR_SERVER_DIED" "I" (:public :static :final) 100)
  (:field "MEDIA_ERROR_IO" "I" (:public :static :final) -1004)
  (:field "MEDIA_ERROR_MALFORMED" "I" (:public :static :final) -1007)
  (:field "MEDIA_ERROR_UNSUPPORTED" "I" (:public :static :final) -1010)
  (:field "MEDIA_ERROR_TIMED_OUT" "I" (:public :static :final) -110)
  (:field "MEDIA_INFO_UNKNOWN" "I" (:public :static :final) 1)
  (:field "MEDIA_INFO_VIDEO_RENDERING_START" "I" (:public :static :final) 3)
  (:field "MEDIA_INFO_BUFFERING_START" "I" (:public :static :final) 701)
  (:field "MEDIA_INFO_BUFFERING_END" "I" (:public :static :final) 702)
  (:field "SEEK_PREVIOUS_SYNC" "I" (:public :static :final) 0)
  (:field "SEEK_NEXT_SYNC" "I" (:public :static :final) 1)
  (:field "SEEK_CLOSEST_SYNC" "I" (:public :static :final) 2)
  (:field "SEEK_CLOSEST" "I" (:public :static :final) 3)
  (:field "IDLE" "I" (:private :static :final) 0)
  (:field "INITIALIZED" "I" (:private :static :final) 1)
  (:field "PREPARING" "I" (:private :static :final) 2)
  (:field "PREPARED" "I" (:private :static :final) 3)
  (:field "STARTED" "I" (:private :static :final) 4)
  (:field "PAUSED" "I" (:private :static :final) 5)
  (:field "COMPLETED" "I" (:private :static :final) 6)
  (:field "STOPPED" "I" (:private :static :final) 7)
  (:field "END" "I" (:private :static :final) 8)
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:field "state" "I" (:private))
  (:field "sessionId" "I" (:private))
  (:field "looping" "Z" (:private))
  (:field "left" "F" (:private))
  (:field "right" "F" (:private))
  (:field "source" "Landroid/media/MediaPlayer$Source;" (:private))
  (:field "voice" "I" (:private))
  (:field "duration" "J" (:private))
  (:field "onPrepared" "Landroid/media/MediaPlayer$OnPreparedListener;" (:private))
  (:field "onCompletion" "Landroid/media/MediaPlayer$OnCompletionListener;" (:private))
  (:field "onBuffering" "Landroid/media/MediaPlayer$OnBufferingUpdateListener;" (:private))
  (:field "onSeek" "Landroid/media/MediaPlayer$OnSeekCompleteListener;" (:private))
  (:field "onVideoSize" "Landroid/media/MediaPlayer$OnVideoSizeChangedListener;" (:private))
  (:field "onError" "Landroid/media/MediaPlayer$OnErrorListener;" (:private))
  (:field "onInfo" "Landroid/media/MediaPlayer$OnInfoListener;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "state" "I" (dex-sget :self "IDLE" "I"))
    (java-set-field "sessionId" "I" (dex-invoke-static "Landroid/media/AudioTrack;" "newSessionId" "()I"))
    (java-set-field "left" "F" (dex-int-to-float 1))
    (java-set-field "right" "F" (dex-int-to-float 1))
    (let ((looper (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")))
      (java-set-field "handler" "Landroid/os/Handler;"
        (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
          (if (dex-if-nez looper)
            looper
            (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))))
  (:method "create" "(Landroid/content/Context;Landroid/net/Uri;)Landroid/media/MediaPlayer;" (context uri)
      (:public :static)
    (let ((mp (java-new :self "()V")))
      (dex-try
        (progn
          (dex-invoke-virtual mp :self "setDataSource" "(Landroid/content/Context;Landroid/net/Uri;)V" context
            uri)
          (dex-invoke-virtual mp :self "prepare" "()V")
          (java-return mp))
        (:catch ("Ljava/io/IOException;") e (java-return 0)))))
  (:method "create" "(Landroid/content/Context;I)Landroid/media/MediaPlayer;" (context resid)
      (:public :static)
    (let ((mp (java-new :self "()V")))
      (dex-invoke-direct mp :self "source" "(Landroid/media/MediaPlayer$Source;)V"
        (dex-invoke-custom "Landroid/media/MediaPlayer$Source;" "read" "()[B"
          (:invoke-static :self "lambda$create$0" "(Landroid/content/Context;I)[B") context resid))
      (dex-try
        (progn (dex-invoke-virtual mp :self "prepare" "()V") (java-return mp))
        (:catch ("Ljava/io/IOException;") e (java-return 0)))))
  (:method "source" "(Landroid/media/MediaPlayer$Source;)V" (s) (:private)
    (when (dex-if-ne (java-field "state" "I") (dex-sget :self "IDLE" "I"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "setDataSource called in state " ("I" (java-field "state" "I"))))))
    (java-set-field "source" "Landroid/media/MediaPlayer$Source;" s)
    (java-set-field "state" "I" (dex-sget :self "INITIALIZED" "I")))
  (:method "setDataSource" "(Landroid/content/Context;Landroid/net/Uri;)V" (context uri) (:public)
    (let ((scheme (dex-invoke-virtual uri "Landroid/net/Uri;" "getScheme" "()Ljava/lang/String;")))
      (if (dex-if-nez (dex-invoke-virtual (dex-const-string "file") "Ljava/lang/String;" "equals"
                        "(Ljava/lang/Object;)Z" scheme))
        (dex-invoke-virtual this :self "setDataSource" "(Ljava/lang/String;)V"
          (dex-invoke-virtual uri "Landroid/net/Uri;" "getPath" "()Ljava/lang/String;"))
        (if (or
              (or
                (dex-if-eqz scheme)
                (dex-if-nez (dex-invoke-virtual scheme "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                              (dex-const-string "android.resource"))))
              (dex-if-nez (dex-invoke-virtual scheme "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                            (dex-const-string "content"))))
          (dex-invoke-direct this :self "source" "(Landroid/media/MediaPlayer$Source;)V"
            (dex-invoke-custom "Landroid/media/MediaPlayer$Source;" "read" "()[B"
              (:invoke-static :self "lambda$setDataSource$1" "(Landroid/content/Context;Landroid/net/Uri;)[B")
              context uri))
          (dex-invoke-direct this :self "source" "(Landroid/media/MediaPlayer$Source;)V"
            (dex-invoke-custom "Landroid/media/MediaPlayer$Source;" "read" "()[B"
              (:invoke-static :self "lambda$setDataSource$2" "()[B")))))))
  (:method "setDataSource" "(Ljava/lang/String;)V" (path) (:public)
    (let ((scheme (dex-invoke-virtual
                    (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
                      path) "Landroid/net/Uri;" "getScheme" "()Ljava/lang/String;")))
      (let ((drive (b2i (and
                          (and
                            (and
                              (and
                                (dex-if-gt (dex-invoke-virtual path "Ljava/lang/String;" "length" "()I") 2)
                                (dex-if-ge
                                  (dex-or-int (dex-invoke-virtual path "Ljava/lang/String;" "charAt" "(I)C" 0)
                                    32) 97))
                              (dex-if-le
                                (dex-or-int (dex-invoke-virtual path "Ljava/lang/String;" "charAt" "(I)C" 0)
                                  32) 122))
                            (dex-if-eq (dex-invoke-virtual path "Ljava/lang/String;" "charAt" "(I)C" 1) 58))
                          (or
                            (dex-if-eq (dex-invoke-virtual path "Ljava/lang/String;" "charAt" "(I)C" 2) 92)
                            (dex-if-eq (dex-invoke-virtual path "Ljava/lang/String;" "charAt" "(I)C" 2) 47))))))
        (if (or
              (or (dex-if-eqz scheme) (dex-if-nez drive))
              (dex-if-nez (dex-invoke-virtual scheme "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                            (dex-const-string "file"))))
          (let ((file (if (or (dex-if-eqz scheme) (dex-if-nez drive))
                        path
                        (dex-invoke-virtual
                          (dex-invoke-static "Landroid/net/Uri;" "parse"
                            "(Ljava/lang/String;)Landroid/net/Uri;" path) "Landroid/net/Uri;" "getPath"
                          "()Ljava/lang/String;"))))
            (dex-try-with ((in (java-new "Ljava/io/FileInputStream;" "(Ljava/lang/String;)V" file)))
              (dex-invoke-direct this :self "source" "(Landroid/media/MediaPlayer$Source;)V"
                (dex-invoke-custom "Landroid/media/MediaPlayer$Source;" "read" "()[B"
                  (:invoke-static :self "lambda$setDataSource$3" "(Ljava/lang/String;)[B") file))))
          (dex-invoke-direct this :self "source" "(Landroid/media/MediaPlayer$Source;)V"
            (dex-invoke-custom "Landroid/media/MediaPlayer$Source;" "read" "()[B"
              (:invoke-static :self "lambda$setDataSource$4" "()[B")))))))
  (:method "setDataSource" "(Ljava/io/FileDescriptor;)V" (fd) (:public)
    (dex-invoke-virtual this :self "setDataSource" "(Ljava/io/FileDescriptor;JJ)V" fd (dex-int-to-long 0)
      (dex-int-to-long -1)))
  (:method "setDataSource" "(Ljava/io/FileDescriptor;JJ)V" (fd offset length) (:public)
    (let ((data (dex-invoke-static "Lsnx/android/media/Audio;" "read" "(Ljava/io/FileDescriptor;JJ)[B" fd
                  offset length)))
      (dex-invoke-direct this :self "source" "(Landroid/media/MediaPlayer$Source;)V"
        (dex-invoke-custom "Landroid/media/MediaPlayer$Source;" "read" "()[B"
          (:invoke-static :self "lambda$setDataSource$5" "([B)[B") data))))
  (:method "setDataSource" "(Landroid/content/res/AssetFileDescriptor;)V" (afd) (:public)
    (dex-invoke-virtual this :self "setDataSource" "(Ljava/io/FileDescriptor;JJ)V"
      (dex-invoke-virtual afd "Landroid/content/res/AssetFileDescriptor;" "getFileDescriptor"
        "()Ljava/io/FileDescriptor;")
      (dex-invoke-virtual afd "Landroid/content/res/AssetFileDescriptor;" "getStartOffset" "()J")
      (dex-invoke-virtual afd "Landroid/content/res/AssetFileDescriptor;" "getLength" "()J")))
  (:method "open" "()Z" () (:private)
    (dex-invoke-direct this :self "close" "()V")
    (let ((data 0))
      (dex-try
        (setq data (if (dex-if-nez (java-field "source" "Landroid/media/MediaPlayer$Source;"))
                     (dex-invoke-interface (java-field "source" "Landroid/media/MediaPlayer$Source;")
                       "Landroid/media/MediaPlayer$Source;" "read" "()[B")
                     (dex-new-array "[B" 0)))
        (:catch ("Ljava/io/IOException;") e
          (dex-invoke-static "Landroid/util/Log;" "w" "(Ljava/lang/String;Ljava/lang/String;)I"
            (dex-const-string "MediaPlayer") (java-string "cannot read the source: " ("Ljava/lang/Object;" e)))
          (java-return 0)))
      (let ((length (java-array "[J" (dex-int-to-long -1))))
        (java-set-field "voice" "I"
          (if (dex-if-gtz (dex-array-length data))
            (dex-invoke-static "Lsnx/android/media/Audio;" "nativeOpen" "([B[J)I" data length)
            0))
        (java-set-field "duration" "J"
          (if (dex-if-nez (java-field "voice" "I")) (dex-aget-wide length 0) (dex-int-to-long 0)))
        (when (dex-if-nez (java-field "voice" "I"))
          (progn
            (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(IIDD)V" (java-field "voice" "I")
              (dex-sget "Lsnx/android/media/Audio;" "VOLUME" "I")
              (dex-float-to-double (java-field "left" "F")) (dex-float-to-double (java-field "right" "F")))
            (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(IIDD)V" (java-field "voice" "I")
              (dex-sget "Lsnx/android/media/Audio;" "LOOPS" "I")
              (dex-int-to-double (if (dex-if-nez (java-field "looping" "Z")) -1 0)) (dex-int-to-double 0))
            (let ((v (java-field "voice" "I")))
              (dex-invoke-static "Lsnx/android/media/Audio;" "watch" "(ILjava/lang/Runnable;)V" v
                (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                  (:invoke-direct :self "lambda$open$6" "(I)V") this v)))))
        (java-set-field "state" "I" (dex-sget :self "PREPARED" "I"))
        (when (dex-if-nez (java-field "onVideoSize" "Landroid/media/MediaPlayer$OnVideoSizeChangedListener;"))
          (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
            "(Ljava/lang/Runnable;)Z"
            (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-direct :self "lambda$open$8" "()V")
              this)))
        (java-return 1))))
  (:method "close" "()V" () (:private)
    (when (dex-if-eqz (java-field "voice" "I")) (java-return))
    (dex-invoke-static "Lsnx/android/media/Audio;" "unwatch" "(I)V" (java-field "voice" "I"))
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V" (java-field "voice" "I")
      (dex-sget "Lsnx/android/media/Audio;" "STOP" "I"))
    (java-set-field "voice" "I" 0))
  (:method "prepare" "()V" () (:public)
    (when (and
            (dex-if-ne (java-field "state" "I") (dex-sget :self "INITIALIZED" "I"))
            (dex-if-ne (java-field "state" "I") (dex-sget :self "STOPPED" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "prepare called in state " ("I" (java-field "state" "I"))))))
    (when (not (dex-if-nez (dex-invoke-direct this :self "open" "()Z")))
      (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Prepare failed.: status=0x1")))))
  (:method "prepareAsync" "()V" () (:public)
    (when (and
            (dex-if-ne (java-field "state" "I") (dex-sget :self "INITIALIZED" "I"))
            (dex-if-ne (java-field "state" "I") (dex-sget :self "STOPPED" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "prepareAsync called in state " ("I" (java-field "state" "I"))))))
    (java-set-field "state" "I" (dex-sget :self "PREPARING" "I"))
    (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-direct :self "lambda$prepareAsync$9" "()V") this)))
  (:method "completed" "(I)V" (v) (:private)
    (when (or
            (or
              (dex-if-ne v (java-field "voice" "I"))
              (dex-if-ne (java-field "state" "I") (dex-sget :self "STARTED" "I")))
            (dex-if-nez (java-field "looping" "Z")))
      (java-return))
    (java-set-field "state" "I" (dex-sget :self "COMPLETED" "I"))
    (when (dex-if-nez (java-field "onCompletion" "Landroid/media/MediaPlayer$OnCompletionListener;"))
      (dex-invoke-interface (java-field "onCompletion" "Landroid/media/MediaPlayer$OnCompletionListener;")
        "Landroid/media/MediaPlayer$OnCompletionListener;" "onCompletion" "(Landroid/media/MediaPlayer;)V"
        this)))
  (:method "start" "()V" () (:public)
    (when (and
            (and
              (and
                (dex-if-ne (java-field "state" "I") (dex-sget :self "PREPARED" "I"))
                (dex-if-ne (java-field "state" "I") (dex-sget :self "STARTED" "I")))
              (dex-if-ne (java-field "state" "I") (dex-sget :self "PAUSED" "I")))
            (dex-if-ne (java-field "state" "I") (dex-sget :self "COMPLETED" "I")))
      (progn
        (dex-invoke-direct this :self "error" "(II)V" (dex-sget :self "MEDIA_ERROR_UNKNOWN" "I") -38)
        (java-return)))
    (when (dex-if-eq (java-field "state" "I") (dex-sget :self "COMPLETED" "I"))
      (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(IIDD)V" (java-field "voice" "I")
        (dex-sget "Lsnx/android/media/Audio;" "SEEK" "I") (dex-int-to-double 0) (dex-int-to-double 0)))
    (java-set-field "state" "I" (dex-sget :self "STARTED" "I"))
    (if (dex-if-nez (java-field "voice" "I"))
      (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V" (java-field "voice" "I")
        (dex-sget "Lsnx/android/media/Audio;" "RESUME" "I"))
      (when (not (dex-if-nez (java-field "looping" "Z")))
        (let ((v (java-field "voice" "I")))
          (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
            "(Ljava/lang/Runnable;)Z"
            (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
              (:invoke-direct :self "lambda$start$10" "(I)V") this v))))))
  (:method "error" "(II)V" (what extra) (:private)
    (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-direct :self "lambda$error$11" "(II)V")
        this what extra)))
  (:method "pause" "()V" () (:public)
    (when (dex-if-ne (java-field "state" "I") (dex-sget :self "STARTED" "I")) (java-return))
    (java-set-field "state" "I" (dex-sget :self "PAUSED" "I"))
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V" (java-field "voice" "I")
      (dex-sget "Lsnx/android/media/Audio;" "PAUSE" "I")))
  (:method "stop" "()V" () (:public)
    (when (or
            (dex-if-lt (java-field "state" "I") (dex-sget :self "PREPARED" "I"))
            (dex-if-gt (java-field "state" "I") (dex-sget :self "STOPPED" "I")))
      (java-return))
    (java-set-field "state" "I" (dex-sget :self "STOPPED" "I"))
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V" (java-field "voice" "I")
      (dex-sget "Lsnx/android/media/Audio;" "PAUSE" "I"))
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(IIDD)V" (java-field "voice" "I")
      (dex-sget "Lsnx/android/media/Audio;" "SEEK" "I") (dex-int-to-double 0) (dex-int-to-double 0)))
  (:method "reset" "()V" () (:public)
    (dex-invoke-direct this :self "close" "()V")
    (java-set-field "source" "Landroid/media/MediaPlayer$Source;" 0)
    (java-set-field "state" "I" (dex-sget :self "IDLE" "I")))
  (:method "release" "()V" () (:public)
    (dex-invoke-direct this :self "close" "()V")
    (java-set-field "source" "Landroid/media/MediaPlayer$Source;" 0)
    (java-set-field "state" "I" (dex-sget :self "END" "I")))
  (:method "seekTo" "(I)V" (msec) (:public)
    (dex-invoke-virtual this :self "seekTo" "(JI)V" (dex-int-to-long msec)
      (dex-sget :self "SEEK_PREVIOUS_SYNC" "I")))
  (:method "seekTo" "(JI)V" (msec mode) (:public)
    (when (or
            (or
              (dex-if-lt (java-field "state" "I") (dex-sget :self "PREPARED" "I"))
              (dex-if-eq (java-field "state" "I") (dex-sget :self "STOPPED" "I")))
            (dex-if-eq (java-field "state" "I") (dex-sget :self "END" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "seekTo called in state " ("I" (java-field "state" "I"))))))
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(IIDD)V" (java-field "voice" "I")
      (dex-sget "Lsnx/android/media/Audio;" "SEEK" "I")
      (dex-long-to-double (dex-invoke-static "Ljava/lang/Math;" "max" "(JJ)J" (dex-int-to-long 0) msec))
      (dex-int-to-double 0))
    (when (dex-if-eq (java-field "state" "I") (dex-sget :self "COMPLETED" "I"))
      (java-set-field "state" "I" (dex-sget :self "PAUSED" "I")))
    (when (dex-if-nez (java-field "onSeek" "Landroid/media/MediaPlayer$OnSeekCompleteListener;"))
      (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-direct :self "lambda$seekTo$12" "()V")
          this))))
  (:method "isPlaying" "()Z" () (:public)
    (java-return (b2i (dex-if-eq (java-field "state" "I") (dex-sget :self "STARTED" "I")))))
  (:method "getCurrentPosition" "()I" () (:public)
    (when (or
            (or
              (dex-if-eqz (java-field "voice" "I"))
              (dex-if-lt (java-field "state" "I") (dex-sget :self "PREPARED" "I")))
            (dex-if-eq (java-field "state" "I") (dex-sget :self "END" "I")))
      (java-return 0))
    (let ((ms (dex-invoke-static "Lsnx/android/media/Audio;" "nativePosition" "(I[Z)J"
                (java-field "voice" "I") 0)))
      (java-return (if (dex-if-ltz (dex-cmp-long ms (dex-int-to-long 0)))
                     0
                     (if (and
                           (dex-if-gtz (dex-cmp-long (java-field "duration" "J") (dex-int-to-long 0)))
                           (dex-if-gtz (dex-cmp-long ms (java-field "duration" "J"))))
                       (dex-long-to-int (java-field "duration" "J"))
                       (dex-long-to-int ms))))))
  (:method "getDuration" "()I" () (:public)
    (java-return (if (and
                       (dex-if-ge (java-field "state" "I") (dex-sget :self "PREPARED" "I"))
                       (dex-if-le (java-field "state" "I") (dex-sget :self "COMPLETED" "I")))
                   (dex-long-to-int (java-field "duration" "J"))
                   -1)))
  (:method "getVideoWidth" "()I" () (:public) (java-return 0))
  (:method "getVideoHeight" "()I" () (:public) (java-return 0))
  (:method "getAudioSessionId" "()I" () (:public) (java-return (java-field "sessionId" "I")))
  (:method "setAudioSessionId" "(I)V" (session-id) (:public)
    (when (dex-if-ne (java-field "state" "I") (dex-sget :self "IDLE" "I"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "setAudioSessionId called in state " ("I" (java-field "state" "I"))))))
    (java-set-field "sessionId" "I" session-id))
  (:method "isLooping" "()Z" () (:public) (java-return (java-field "looping" "Z")))
  (:method "setLooping" "(Z)V" (looping) (:public)
    (java-set-field "looping" "Z" looping)
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(IIDD)V" (java-field "voice" "I")
      (dex-sget "Lsnx/android/media/Audio;" "LOOPS" "I") (dex-int-to-double (if (dex-if-nez looping) -1 0))
      (dex-int-to-double 0)))
  (:method "setVolume" "(FF)V" (left-volume right-volume) (:public)
    (java-set-field "left" "F" (dex-invoke-static "Lsnx/android/media/Audio;" "volume" "(F)F" left-volume))
    (java-set-field "right" "F" (dex-invoke-static "Lsnx/android/media/Audio;" "volume" "(F)F" right-volume))
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(IIDD)V" (java-field "voice" "I")
      (dex-sget "Lsnx/android/media/Audio;" "VOLUME" "I") (dex-float-to-double (java-field "left" "F"))
      (dex-float-to-double (java-field "right" "F"))))
  (:method "setAudioStreamType" "(I)V" (streamtype) (:public))
  (:method "setAudioAttributes" "(Landroid/media/AudioAttributes;)V" (attributes) (:public)
    (when (dex-if-eqz attributes)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Cannot set AudioAttributes to null")))))
  (:method "setDisplay" "(Landroid/view/SurfaceHolder;)V" (sh) (:public))
  (:method "setSurface" "(Landroid/view/Surface;)V" (surface) (:public))
  (:method "setScreenOnWhilePlaying" "(Z)V" (screen-on) (:public))
  (:method "setWakeMode" "(Landroid/content/Context;I)V" (context mode) (:public))
  (:method "setOnPreparedListener" "(Landroid/media/MediaPlayer$OnPreparedListener;)V" (listener) (:public)
    (java-set-field "onPrepared" "Landroid/media/MediaPlayer$OnPreparedListener;" listener))
  (:method "setOnCompletionListener" "(Landroid/media/MediaPlayer$OnCompletionListener;)V" (listener)
      (:public)
    (java-set-field "onCompletion" "Landroid/media/MediaPlayer$OnCompletionListener;" listener))
  (:method "setOnBufferingUpdateListener" "(Landroid/media/MediaPlayer$OnBufferingUpdateListener;)V"
      (listener) (:public)
    (java-set-field "onBuffering" "Landroid/media/MediaPlayer$OnBufferingUpdateListener;" listener))
  (:method "setOnSeekCompleteListener" "(Landroid/media/MediaPlayer$OnSeekCompleteListener;)V" (listener)
      (:public)
    (java-set-field "onSeek" "Landroid/media/MediaPlayer$OnSeekCompleteListener;" listener))
  (:method "setOnVideoSizeChangedListener" "(Landroid/media/MediaPlayer$OnVideoSizeChangedListener;)V"
      (listener) (:public)
    (java-set-field "onVideoSize" "Landroid/media/MediaPlayer$OnVideoSizeChangedListener;" listener))
  (:method "setOnErrorListener" "(Landroid/media/MediaPlayer$OnErrorListener;)V" (listener) (:public)
    (java-set-field "onError" "Landroid/media/MediaPlayer$OnErrorListener;" listener))
  (:method "setOnInfoListener" "(Landroid/media/MediaPlayer$OnInfoListener;)V" (listener) (:public)
    (java-set-field "onInfo" "Landroid/media/MediaPlayer$OnInfoListener;" listener))
  (:method "lambda$create$0" "(Landroid/content/Context;I)[B" (context resid) (:private :static :synthetic)
    (java-return (dex-invoke-static "Lsnx/android/media/Audio;" "read" "(Landroid/content/Context;I)[B"
                   context resid)))
  (:method "lambda$setDataSource$1" "(Landroid/content/Context;Landroid/net/Uri;)[B" (context uri)
      (:private :static :synthetic)
    (java-return (dex-invoke-static "Lsnx/android/media/Audio;" "read"
                   "(Landroid/content/Context;Landroid/net/Uri;)[B" context uri)))
  (:method "lambda$setDataSource$2" "()[B" () (:private :static :synthetic)
    (java-return (dex-new-array "[B" 0)))
  (:method "lambda$setDataSource$3" "(Ljava/lang/String;)[B" (file) (:private :static :synthetic)
    (java-return (dex-invoke-static "Lsnx/android/media/Audio;" "read" "(Ljava/lang/String;)[B" file)))
  (:method "lambda$setDataSource$4" "()[B" () (:private :static :synthetic)
    (java-return (dex-new-array "[B" 0)))
  (:method "lambda$setDataSource$5" "([B)[B" (data) (:private :static :synthetic) (java-return data))
  (:method "lambda$static$7" "(I)V" (v) (:private :synthetic)
    (dex-invoke-direct this :self "completed" "(I)V" v))
  (:method "lambda$open$6" "(I)V" (v) (:private :synthetic)
    (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-direct :self "lambda$static$7" "(I)V")
        this v)))
  (:method "lambda$open$8" "()V" () (:private :synthetic)
    (dex-invoke-interface (java-field "onVideoSize" "Landroid/media/MediaPlayer$OnVideoSizeChangedListener;")
      "Landroid/media/MediaPlayer$OnVideoSizeChangedListener;" "onVideoSizeChanged"
      "(Landroid/media/MediaPlayer;II)V" this 0 0))
  (:method "lambda$prepareAsync$9" "()V" () (:private :synthetic)
    (when (dex-if-ne (java-field "state" "I") (dex-sget :self "PREPARING" "I")) (java-return))
    (when (not (dex-if-nez (dex-invoke-direct this :self "open" "()Z")))
      (progn
        (java-set-field "state" "I" (dex-sget :self "IDLE" "I"))
        (dex-invoke-direct this :self "error" "(II)V" (dex-sget :self "MEDIA_ERROR_UNKNOWN" "I")
          (dex-sget :self "MEDIA_ERROR_IO" "I"))
        (java-return)))
    (when (dex-if-nez (java-field "onBuffering" "Landroid/media/MediaPlayer$OnBufferingUpdateListener;"))
      (dex-invoke-interface (java-field "onBuffering" "Landroid/media/MediaPlayer$OnBufferingUpdateListener;")
        "Landroid/media/MediaPlayer$OnBufferingUpdateListener;" "onBufferingUpdate"
        "(Landroid/media/MediaPlayer;I)V" this 100))
    (when (dex-if-nez (java-field "onPrepared" "Landroid/media/MediaPlayer$OnPreparedListener;"))
      (dex-invoke-interface (java-field "onPrepared" "Landroid/media/MediaPlayer$OnPreparedListener;")
        "Landroid/media/MediaPlayer$OnPreparedListener;" "onPrepared" "(Landroid/media/MediaPlayer;)V" this)))
  (:method "lambda$start$10" "(I)V" (v) (:private :synthetic)
    (dex-invoke-direct this :self "completed" "(I)V" v))
  (:method "lambda$error$11" "(II)V" (what extra) (:private :synthetic)
    (let ((handled (b2i (and
                          (dex-if-nez (java-field "onError" "Landroid/media/MediaPlayer$OnErrorListener;"))
                          (dex-if-nez (dex-invoke-interface
                                        (java-field "onError" "Landroid/media/MediaPlayer$OnErrorListener;")
                                        "Landroid/media/MediaPlayer$OnErrorListener;" "onError"
                                        "(Landroid/media/MediaPlayer;II)Z" this what extra))))))
      (when (and
              (not (dex-if-nez handled))
              (dex-if-nez (java-field "onCompletion" "Landroid/media/MediaPlayer$OnCompletionListener;")))
        (dex-invoke-interface (java-field "onCompletion" "Landroid/media/MediaPlayer$OnCompletionListener;")
          "Landroid/media/MediaPlayer$OnCompletionListener;" "onCompletion" "(Landroid/media/MediaPlayer;)V"
          this))))
  (:method "lambda$seekTo$12" "()V" () (:private :synthetic)
    (dex-invoke-interface (java-field "onSeek" "Landroid/media/MediaPlayer$OnSeekCompleteListener;")
      "Landroid/media/MediaPlayer$OnSeekCompleteListener;" "onSeekComplete" "(Landroid/media/MediaPlayer;)V"
      this)))
(java-class "Landroid/media/MediaPlayer$OnPreparedListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/MediaPlayer.java" :outer "Landroid/media/MediaPlayer;")
  (:method "onPrepared" "(Landroid/media/MediaPlayer;)V" (mp) (:public :abstract)))
(java-class "Landroid/media/MediaPlayer$OnCompletionListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/MediaPlayer.java" :outer "Landroid/media/MediaPlayer;")
  (:method "onCompletion" "(Landroid/media/MediaPlayer;)V" (mp) (:public :abstract)))
(java-class "Landroid/media/MediaPlayer$OnBufferingUpdateListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/MediaPlayer.java" :outer "Landroid/media/MediaPlayer;")
  (:method "onBufferingUpdate" "(Landroid/media/MediaPlayer;I)V" (mp percent) (:public :abstract)))
(java-class "Landroid/media/MediaPlayer$OnSeekCompleteListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/MediaPlayer.java" :outer "Landroid/media/MediaPlayer;")
  (:method "onSeekComplete" "(Landroid/media/MediaPlayer;)V" (mp) (:public :abstract)))
(java-class "Landroid/media/MediaPlayer$OnVideoSizeChangedListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/MediaPlayer.java" :outer "Landroid/media/MediaPlayer;")
  (:method "onVideoSizeChanged" "(Landroid/media/MediaPlayer;II)V" (mp width height) (:public :abstract)))
(java-class "Landroid/media/MediaPlayer$OnErrorListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/MediaPlayer.java" :outer "Landroid/media/MediaPlayer;")
  (:method "onError" "(Landroid/media/MediaPlayer;II)Z" (mp what extra) (:public :abstract)))
(java-class "Landroid/media/MediaPlayer$OnInfoListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/MediaPlayer.java" :outer "Landroid/media/MediaPlayer;")
  (:method "onInfo" "(Landroid/media/MediaPlayer;II)Z" (mp what extra) (:public :abstract)))
(java-class "Landroid/media/MediaPlayer$Source;"
  (:super "Ljava/lang/Object;" :access (:private :static :abstract :interface)
    :source "android/media/MediaPlayer.java" :outer "Landroid/media/MediaPlayer;")
  (:method "read" "()[B" () (:public :abstract)))
(java-class "Landroid/media/MediaRouter;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/media/MediaRouter.java")
  (:field "ROUTE_TYPE_LIVE_AUDIO" "I" (:public :static :final) 1)
  (:field "ROUTE_TYPE_LIVE_VIDEO" "I" (:public :static :final) 2)
  (:field "ROUTE_TYPE_USER" "I" (:public :static :final) 8388608)
  (:field "CALLBACK_FLAG_PERFORM_ACTIVE_SCAN" "I" (:public :static :final) 1)
  (:field "CALLBACK_FLAG_UNFILTERED_EVENTS" "I" (:public :static :final) 2)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/media/Rating;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/media/Rating.java")
  (:field "RATING_NONE" "I" (:public :static :final) 0)
  (:field "RATING_HEART" "I" (:public :static :final) 1)
  (:field "RATING_THUMB_UP_DOWN" "I" (:public :static :final) 2)
  (:field "RATING_3_STARS" "I" (:public :static :final) 3)
  (:field "RATING_4_STARS" "I" (:public :static :final) 4)
  (:field "RATING_5_STARS" "I" (:public :static :final) 5)
  (:field "RATING_PERCENTAGE" "I" (:public :static :final) 6)
  (:field "RATING_NOT_RATED" "F" (:private :static :final) (dex-const-float #xBF800000))
  (:field "style" "I" (:private :final))
  (:field "value" "F" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(IF)V" (style value) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "style" "I" style)
    (java-set-field "value" "F" value))
  (:method "newUnratedRating" "(I)Landroid/media/Rating;" (rating-style) (:public :static)
    (java-return (if (and
                       (dex-if-ge rating-style (dex-sget :self "RATING_HEART" "I"))
                       (dex-if-le rating-style (dex-sget :self "RATING_PERCENTAGE" "I")))
                   (java-new :self "(IF)V" rating-style (dex-sget :self "RATING_NOT_RATED" "F"))
                   0)))
  (:method "newHeartRating" "(Z)Landroid/media/Rating;" (has-heart) (:public :static)
    (java-return (java-new :self "(IF)V" (dex-sget :self "RATING_HEART" "I")
                   (if (dex-if-nez has-heart) (dex-const-float #x3F800000) (dex-const-float #x0)))))
  (:method "newThumbRating" "(Z)Landroid/media/Rating;" (thumb-is-up) (:public :static)
    (java-return (java-new :self "(IF)V" (dex-sget :self "RATING_THUMB_UP_DOWN" "I")
                   (if (dex-if-nez thumb-is-up) (dex-const-float #x3F800000) (dex-const-float #x0)))))
  (:method "newStarRating" "(IF)Landroid/media/Rating;" (star-rating-style star-rating) (:public :static)
    (let ((max (block switch-1
                 (let ((%switch-2 star-rating-style))
                   (tagbody
                     (dex-sparse-switch %switch-2 ((3) case-3) ((4) case-4) ((5) case-5) (:default case-6))
                     case-3
                     (return-from switch-1 (dex-const-float #x40400000))
                     case-4
                     (return-from switch-1 (dex-const-float #x40800000))
                     case-5
                     (return-from switch-1 (dex-const-float #x40A00000))
                     case-6
                     (return-from switch-1 (dex-neg-float (dex-const-float #x3F800000))))))))
      (when (or
              (or
                (dex-if-ltz (dex-cmpg-float max (dex-int-to-float 0)))
                (dex-if-ltz (dex-cmpg-float star-rating (dex-int-to-float 0))))
              (dex-if-gtz (dex-cmpl-float star-rating max)))
        (java-return 0))
      (java-return (java-new :self "(IF)V" star-rating-style star-rating))))
  (:method "newPercentageRating" "(F)Landroid/media/Rating;" (percent) (:public :static)
    (java-return (if (or
                       (dex-if-ltz (dex-cmpg-float percent (dex-const-float #x0)))
                       (dex-if-gtz (dex-cmpl-float percent (dex-const-float #x42C80000))))
                   0
                   (java-new :self "(IF)V" (dex-sget :self "RATING_PERCENTAGE" "I") percent))))
  (:method "isRated" "()Z" () (:public)
    (java-return (b2i (dex-if-gez (dex-cmpl-float (java-field "value" "F") (dex-const-float #x0))))))
  (:method "getRatingStyle" "()I" () (:public) (java-return (java-field "style" "I")))
  (:method "hasHeart" "()Z" () (:public)
    (java-return (b2i (and
                        (dex-if-eq (java-field "style" "I") (dex-sget :self "RATING_HEART" "I"))
                        (dex-if-eqz (dex-cmpl-float (java-field "value" "F") (dex-const-float #x3F800000)))))))
  (:method "isThumbUp" "()Z" () (:public)
    (java-return (b2i (and
                        (dex-if-eq (java-field "style" "I") (dex-sget :self "RATING_THUMB_UP_DOWN" "I"))
                        (dex-if-eqz (dex-cmpl-float (java-field "value" "F") (dex-const-float #x3F800000)))))))
  (:method "getStarRating" "()F" () (:public)
    (java-return (if (and
                       (or
                         (or
                           (dex-if-eq (java-field "style" "I") (dex-sget :self "RATING_3_STARS" "I"))
                           (dex-if-eq (java-field "style" "I") (dex-sget :self "RATING_4_STARS" "I")))
                         (dex-if-eq (java-field "style" "I") (dex-sget :self "RATING_5_STARS" "I")))
                       (dex-if-nez (dex-invoke-virtual this :self "isRated" "()Z")))
                   (java-field "value" "F")
                   (dex-neg-float (dex-const-float #x3F800000)))))
  (:method "getPercentRating" "()F" () (:public)
    (java-return (if (and
                       (dex-if-eq (java-field "style" "I") (dex-sget :self "RATING_PERCENTAGE" "I"))
                       (dex-if-nez (dex-invoke-virtual this :self "isRated" "()Z")))
                   (java-field "value" "F")
                   (dex-neg-float (dex-const-float #x3F800000)))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "Rating:style=" ("I" (java-field "style" "I")) " rating="
                   ("Ljava/lang/String;" (if (dex-if-ltz (dex-cmpg-float (java-field "value" "F")
                                                           (dex-const-float #x0)))
                                           (dex-const-string "unrated")
                                           (dex-invoke-static "Ljava/lang/String;" "valueOf"
                                             "(F)Ljava/lang/String;" (java-field "value" "F")))))))
  (:method "describeContents" "()I" () (:public) (java-return (java-field "style" "I")))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "style" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeFloat" "(F)V" (java-field "value" "F")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/Rating$1;" "()V"))))
(java-class "Landroid/media/Rating$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/Rating.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/Rating;" (in) (:public)
    (java-return (java-new "Landroid/media/Rating;" "(IF)V"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readFloat" "()F"))))
  (:method "newArray" "(I)[Landroid/media/Rating;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/Rating;" size))))
(java-class "Landroid/media/RemoteControlClient;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/media/RemoteControlClient.java")
  (:field "PLAYSTATE_STOPPED" "I" (:public :static :final) 1)
  (:field "PLAYSTATE_PAUSED" "I" (:public :static :final) 2)
  (:field "PLAYSTATE_PLAYING" "I" (:public :static :final) 3)
  (:field "PLAYSTATE_FAST_FORWARDING" "I" (:public :static :final) 4)
  (:field "PLAYSTATE_REWINDING" "I" (:public :static :final) 5)
  (:field "PLAYSTATE_SKIPPING_FORWARDS" "I" (:public :static :final) 6)
  (:field "PLAYSTATE_SKIPPING_BACKWARDS" "I" (:public :static :final) 7)
  (:field "PLAYSTATE_BUFFERING" "I" (:public :static :final) 8)
  (:field "PLAYSTATE_ERROR" "I" (:public :static :final) 9)
  (:field "FLAG_KEY_MEDIA_PREVIOUS" "I" (:public :static :final) 1)
  (:field "FLAG_KEY_MEDIA_REWIND" "I" (:public :static :final) 2)
  (:field "FLAG_KEY_MEDIA_PLAY" "I" (:public :static :final) 4)
  (:field "FLAG_KEY_MEDIA_PLAY_PAUSE" "I" (:public :static :final) 8)
  (:field "FLAG_KEY_MEDIA_PAUSE" "I" (:public :static :final) 16)
  (:field "FLAG_KEY_MEDIA_STOP" "I" (:public :static :final) 32)
  (:field "FLAG_KEY_MEDIA_FAST_FORWARD" "I" (:public :static :final) 64)
  (:field "FLAG_KEY_MEDIA_NEXT" "I" (:public :static :final) 128)
  (:field "FLAG_KEY_MEDIA_POSITION_UPDATE" "I" (:public :static :final) 256)
  (:field "FLAG_KEY_MEDIA_RATING" "I" (:public :static :final) 512)
  (:field "mediaButtonIntent" "Landroid/app/PendingIntent;" (:private :final))
  (:field "playbackState" "I" (:private))
  (:field "transportControlFlags" "I" (:private))
  (:field "playbackPosition" "J" (:private))
  (:field "playbackSpeed" "F" (:private))
  (:field "metadataListener" "Landroid/media/RemoteControlClient$OnMetadataUpdateListener;" (:private))
  (:field "positionListener" "Landroid/media/RemoteControlClient$OnPlaybackPositionUpdateListener;" (:private))
  (:method "<init>" "(Landroid/app/PendingIntent;)V" (media-button-intent) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "playbackState" "I" (dex-sget :self "PLAYSTATE_STOPPED" "I"))
    (java-set-field "playbackSpeed" "F" (dex-const-float #x3F800000))
    (java-set-field "mediaButtonIntent" "Landroid/app/PendingIntent;" media-button-intent))
  (:method "<init>" "(Landroid/app/PendingIntent;Landroid/os/Looper;)V" (media-button-intent looper)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/app/PendingIntent;)V" media-button-intent))
  (:method "getMediaButtonIntent" "()Landroid/app/PendingIntent;" () (:public)
    (java-return (java-field "mediaButtonIntent" "Landroid/app/PendingIntent;")))
  (:method "editMetadata" "(Z)Landroid/media/RemoteControlClient$MetadataEditor;" (start-empty) (:public)
    (java-return (java-new "Landroid/media/RemoteControlClient$MetadataEditor;"
                   "(Landroid/media/RemoteControlClient;)V" this)))
  (:method "setPlaybackState" "(I)V" (state) (:public)
    (dex-invoke-virtual this :self "setPlaybackState" "(IJF)V" state (dex-int-to-long -1)
      (dex-const-float #x3F800000)))
  (:method "setPlaybackState" "(IJF)V" (state time-in-ms playback-speed) (:public)
    (java-set-field "playbackState" "I" state)
    (java-set-field "playbackPosition" "J" time-in-ms)
    (java-set-field "playbackSpeed" "F" playback-speed))
  (:method "setTransportControlFlags" "(I)V" (transport-control-flags) (:public)
    (java-set-field "transportControlFlags" "I" transport-control-flags))
  (:method "setMetadataUpdateListener" "(Landroid/media/RemoteControlClient$OnMetadataUpdateListener;)V" (l)
      (:public)
    (java-set-field "metadataListener" "Landroid/media/RemoteControlClient$OnMetadataUpdateListener;" l))
  (:method "setPlaybackPositionUpdateListener"
      "(Landroid/media/RemoteControlClient$OnPlaybackPositionUpdateListener;)V" (l) (:public)
    (java-set-field "positionListener" "Landroid/media/RemoteControlClient$OnPlaybackPositionUpdateListener;"
      l))
  (:method "setOnGetPlaybackPositionListener"
      "(Landroid/media/RemoteControlClient$OnGetPlaybackPositionListener;)V" (l) (:public)))
(java-class "Landroid/media/RemoteControlClient$OnMetadataUpdateListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/RemoteControlClient.java" :outer "Landroid/media/RemoteControlClient;")
  (:method "onMetadataUpdate" "(ILjava/lang/Object;)V" (key new-value) (:public :abstract)))
(java-class "Landroid/media/RemoteControlClient$OnPlaybackPositionUpdateListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/RemoteControlClient.java" :outer "Landroid/media/RemoteControlClient;")
  (:method "onPlaybackPositionUpdate" "(J)V" (new-position-ms) (:public :abstract)))
(java-class "Landroid/media/RemoteControlClient$OnGetPlaybackPositionListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/RemoteControlClient.java" :outer "Landroid/media/RemoteControlClient;")
  (:method "onGetPlaybackPosition" "()J" () (:public :abstract)))
(java-class "Landroid/media/RemoteControlClient$MetadataEditor;"
  (:super "Landroid/media/MediaMetadataEditor;" :access (:public)
    :source "android/media/RemoteControlClient.java" :outer "Landroid/media/RemoteControlClient;")
  (:field "this$0" "Landroid/media/RemoteControlClient;" (:final :synthetic))
  (:field "BITMAP_KEY_ARTWORK" "I" (:public :static :final) 100)
  (:method "<init>" "(Landroid/media/RemoteControlClient;)V" (%outer) (:private :constructor)
    (java-set-field "this$0" "Landroid/media/RemoteControlClient;" %outer)
    (dex-invoke-direct this "Landroid/media/MediaMetadataEditor;" "<init>" "()V"))
  (:method "putString" "(ILjava/lang/String;)Landroid/media/RemoteControlClient$MetadataEditor;" (key value)
      (:public :synchronized)
    (dex-invoke-super this "Landroid/media/MediaMetadataEditor;" "putString"
      "(ILjava/lang/String;)Landroid/media/MediaMetadataEditor;" key value)
    (java-return this))
  (:method "putLong" "(IJ)Landroid/media/RemoteControlClient$MetadataEditor;" (key value)
      (:public :synchronized)
    (dex-invoke-super this "Landroid/media/MediaMetadataEditor;" "putLong"
      "(IJ)Landroid/media/MediaMetadataEditor;" key value)
    (java-return this))
  (:method "putBitmap" "(ILandroid/graphics/Bitmap;)Landroid/media/RemoteControlClient$MetadataEditor;"
      (key bitmap) (:public :synchronized)
    (dex-invoke-super this "Landroid/media/MediaMetadataEditor;" "putBitmap"
      "(ILandroid/graphics/Bitmap;)Landroid/media/MediaMetadataEditor;" key bitmap)
    (java-return this))
  (:method "putObject" "(ILjava/lang/Object;)Landroid/media/RemoteControlClient$MetadataEditor;" (key object)
      (:public :synchronized)
    (dex-invoke-super this "Landroid/media/MediaMetadataEditor;" "putObject"
      "(ILjava/lang/Object;)Landroid/media/MediaMetadataEditor;" key object)
    (java-return this))
  (:method "clear" "()V" () (:public :synchronized)
    (dex-invoke-super this "Landroid/media/MediaMetadataEditor;" "clear" "()V"))
  (:method "apply" "()V" () (:public :synchronized)
    (dex-iput-boolean this "Landroid/media/MediaMetadataEditor;" "mApplied" "Z" 1)))
(java-class "Landroid/media/RingtoneManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/media/RingtoneManager.java")
  (:field "TYPE_RINGTONE" "I" (:public :static :final) 1)
  (:field "TYPE_NOTIFICATION" "I" (:public :static :final) 2)
  (:field "TYPE_ALARM" "I" (:public :static :final) 4)
  (:field "TYPE_ALL" "I" (:public :static :final) 7)
  (:field "ACTION_RINGTONE_PICKER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.RINGTONE_PICKER"))
  (:field "EXTRA_RINGTONE_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.ringtone.TYPE"))
  (:field "EXTRA_RINGTONE_PICKED_URI" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.ringtone.PICKED_URI"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getDefaultUri" "(I)Landroid/net/Uri;" (type) (:public :static)
    (java-return (block switch-1
                   (let ((%switch-2 (dex-and-int type (dex-sget :self "TYPE_ALL" "I"))))
                     (tagbody
                       (dex-sparse-switch %switch-2 ((1) case-3) ((2) case-4) ((4) case-5) (:default case-6))
                       case-3
                       (return-from switch-1 (dex-sget-object "Landroid/provider/Settings$System;"
                                               "DEFAULT_RINGTONE_URI" "Landroid/net/Uri;"))
                       case-4
                       (return-from switch-1 (dex-sget-object "Landroid/provider/Settings$System;"
                                               "DEFAULT_NOTIFICATION_URI" "Landroid/net/Uri;"))
                       case-5
                       (return-from switch-1 (dex-sget-object "Landroid/provider/Settings$System;"
                                               "DEFAULT_ALARM_ALERT_URI" "Landroid/net/Uri;"))
                       case-6
                       (return-from switch-1 0))))))
  (:method "getDefaultType" "(Landroid/net/Uri;)I" (default-ringtone-uri) (:public :static)
    (when (dex-if-nez (dex-invoke-virtual
                        (dex-sget-object "Landroid/provider/Settings$System;" "DEFAULT_RINGTONE_URI"
                          "Landroid/net/Uri;") "Landroid/net/Uri;" "equals" "(Ljava/lang/Object;)Z"
                        default-ringtone-uri))
      (java-return (dex-sget :self "TYPE_RINGTONE" "I")))
    (when (dex-if-nez (dex-invoke-virtual
                        (dex-sget-object "Landroid/provider/Settings$System;" "DEFAULT_NOTIFICATION_URI"
                          "Landroid/net/Uri;") "Landroid/net/Uri;" "equals" "(Ljava/lang/Object;)Z"
                        default-ringtone-uri))
      (java-return (dex-sget :self "TYPE_NOTIFICATION" "I")))
    (when (dex-if-nez (dex-invoke-virtual
                        (dex-sget-object "Landroid/provider/Settings$System;" "DEFAULT_ALARM_ALERT_URI"
                          "Landroid/net/Uri;") "Landroid/net/Uri;" "equals" "(Ljava/lang/Object;)Z"
                        default-ringtone-uri))
      (java-return (dex-sget :self "TYPE_ALARM" "I")))
    (java-return -1))
  (:method "isDefault" "(Landroid/net/Uri;)Z" (ringtone-uri) (:public :static)
    (java-return (b2i (dex-if-ne
                        (dex-invoke-static :self "getDefaultType" "(Landroid/net/Uri;)I" ringtone-uri) -1)))))
(java-class "Landroid/media/SoundPool;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/media/SoundPool.java")
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:field "maxStreams" "I" (:private :final))
  (:field "loader" "Ljava/util/concurrent/ExecutorService;" (:private :final))
  (:field "sounds" "Ljava/util/HashMap;" (:private :final))
  (:field "streams" "Ljava/util/ArrayList;" (:private :final))
  (:field "autoPaused" "Ljava/util/ArrayList;" (:private :final))
  (:field "listener" "Landroid/media/SoundPool$OnLoadCompleteListener;" (:private))
  (:field "nextSample" "I" (:private))
  (:field "released" "Z" (:private))
  (:method "<init>" "(III)V" (max-streams stream-type src-quality) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(ILandroid/media/AudioAttributes;)V" max-streams
      (dex-invoke-virtual (java-new "Landroid/media/AudioAttributes$Builder;" "()V")
        "Landroid/media/AudioAttributes$Builder;" "build" "()Landroid/media/AudioAttributes;")))
  (:method "<init>" "(ILandroid/media/AudioAttributes;)V" (max-streams attributes) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "loader" "Ljava/util/concurrent/ExecutorService;"
      (dex-invoke-static "Ljava/util/concurrent/Executors;" "newSingleThreadExecutor"
        "(Ljava/util/concurrent/ThreadFactory;)Ljava/util/concurrent/ExecutorService;"
        (dex-invoke-custom "Ljava/util/concurrent/ThreadFactory;" "newThread"
          "(Ljava/lang/Runnable;)Ljava/lang/Thread;"
          (:invoke-static :self "lambda$new$0" "(Ljava/lang/Runnable;)Ljava/lang/Thread;"))))
    (java-set-field "sounds" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "streams" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "autoPaused" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "nextSample" "I" 1)
    (java-set-field "maxStreams" "I" max-streams)
    (let ((looper (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")))
      (java-set-field "handler" "Landroid/os/Handler;"
        (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
          (if (dex-if-nez looper)
            looper
            (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))))
  (:method "setOnLoadCompleteListener" "(Landroid/media/SoundPool$OnLoadCompleteListener;)V" (listener)
      (:public)
    (java-set-field "listener" "Landroid/media/SoundPool$OnLoadCompleteListener;" listener))
  (:method "load" "(Landroid/media/SoundPool$Source;)I" (source) (:private :synchronized)
    (when (dex-if-nez (java-field "released" "Z")) (java-return 0))
    (let ((id (let* ((%old-1 (java-field "nextSample" "I")) (%new-2 (dex-add-int %old-1 1)))
                (java-set-field "nextSample" "I" %new-2)
                %old-1)))
      (dex-invoke-interface (java-field "loader" "Ljava/util/concurrent/ExecutorService;")
        "Ljava/util/concurrent/ExecutorService;" "execute" "(Ljava/lang/Runnable;)V"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-direct :self "lambda$load$1" "(Landroid/media/SoundPool$Source;I)V") this source id))
      (java-return id)))
  (:method "load" "(Ljava/lang/String;I)I" (path priority) (:public)
    (java-return (dex-invoke-direct this :self "load" "(Landroid/media/SoundPool$Source;)I"
                   (dex-invoke-custom "Landroid/media/SoundPool$Source;" "read" "()[B"
                     (:invoke-static :self "lambda$load$3" "(Ljava/lang/String;)[B") path))))
  (:method "load" "(Landroid/content/Context;II)I" (context res-id priority) (:public)
    (java-return (dex-invoke-direct this :self "load" "(Landroid/media/SoundPool$Source;)I"
                   (dex-invoke-custom "Landroid/media/SoundPool$Source;" "read" "()[B"
                     (:invoke-static :self "lambda$load$4" "(Landroid/content/Context;I)[B") context res-id))))
  (:method "load" "(Landroid/content/res/AssetFileDescriptor;I)I" (afd priority) (:public)
    (when (dex-if-eqz afd) (java-return 0))
    (let ((fd (dex-invoke-virtual afd "Landroid/content/res/AssetFileDescriptor;" "getFileDescriptor"
                "()Ljava/io/FileDescriptor;")))
      (let ((offset (dex-invoke-virtual afd "Landroid/content/res/AssetFileDescriptor;" "getStartOffset" "()J")))
        (let ((length (dex-invoke-virtual afd "Landroid/content/res/AssetFileDescriptor;" "getLength" "()J")))
          (let ((data 0))
            (dex-try
              (setq data (dex-invoke-static "Lsnx/android/media/Audio;" "read"
                           "(Ljava/io/FileDescriptor;JJ)[B" fd offset length))
              (:catch ("Ljava/io/IOException;") e (setq data (dex-new-array "[B" 0))))
            (let ((bytes data))
              (java-return (dex-invoke-direct this :self "load" "(Landroid/media/SoundPool$Source;)I"
                             (dex-invoke-custom "Landroid/media/SoundPool$Source;" "read" "()[B"
                               (:invoke-static :self "lambda$load$5" "([B)[B") bytes)))))))))
  (:method "load" "(Ljava/io/FileDescriptor;JJI)I" (fd offset length priority) (:public)
    (let ((data 0))
      (dex-try
        (setq data (dex-invoke-static "Lsnx/android/media/Audio;" "read" "(Ljava/io/FileDescriptor;JJ)[B" fd
                     offset length))
        (:catch ("Ljava/io/IOException;") e (setq data (dex-new-array "[B" 0))))
      (let ((bytes data))
        (java-return (dex-invoke-direct this :self "load" "(Landroid/media/SoundPool$Source;)I"
                       (dex-invoke-custom "Landroid/media/SoundPool$Source;" "read" "()[B"
                         (:invoke-static :self "lambda$load$6" "([B)[B") bytes))))))
  (:method "unload" "(I)Z" (sound-id) (:public :synchronized)
    (let ((sound (dex-check-cast "Ljava/lang/Long;"
                   (dex-invoke-virtual (java-field "sounds" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                     "remove" "(Ljava/lang/Object;)Ljava/lang/Object;"
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" sound-id)))))
      (when (dex-if-eqz sound) (java-return 0))
      (dex-invoke-static "Lsnx/android/media/Audio;" "nativeUnload" "(J)V"
        (dex-invoke-virtual sound "Ljava/lang/Long;" "longValue" "()J"))
      (java-return 1)))
  (:method "play" "(IFFIIF)I" (sound-id left-volume right-volume priority loop rate) (:public :synchronized)
    (let ((sound (if (dex-if-nez (java-field "released" "Z"))
                   0
                   (dex-check-cast "Ljava/lang/Long;"
                     (dex-invoke-virtual (java-field "sounds" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                       "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" sound-id))))))
      (when (dex-if-eqz sound) (java-return 0))
      (dex-invoke-virtual (java-field "streams" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "removeIf"
        "(Ljava/util/function/Predicate;)Z"
        (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
          (:invoke-static :self "lambda$play$7" "(Ljava/lang/Integer;)Z")))
      (java-loop ((dex-if-ge
                    (dex-invoke-virtual (java-field "streams" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                      "size" "()I") (java-field "maxStreams" "I")))
        (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V"
          (dex-invoke-virtual
            (dex-check-cast "Ljava/lang/Integer;"
              (dex-invoke-virtual (java-field "streams" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                "remove" "(I)Ljava/lang/Object;" 0)) "Ljava/lang/Integer;" "intValue" "()I")
          (dex-sget "Lsnx/android/media/Audio;" "STOP" "I")))
      (let ((r (if (dex-if-ltz (dex-cmpg-float rate (dex-const-float #x3F000000)))
                 (dex-const-float #x3F000000)
                 (if (dex-if-gtz (dex-cmpl-float rate (dex-const-float #x40000000)))
                   (dex-const-float #x40000000)
                   rate))))
        (let ((stream (dex-invoke-static "Lsnx/android/media/Audio;" "nativePlay" "(JFFIF)I"
                        (dex-invoke-virtual sound "Ljava/lang/Long;" "longValue" "()J")
                        (dex-invoke-static "Lsnx/android/media/Audio;" "volume" "(F)F" left-volume)
                        (dex-invoke-static "Lsnx/android/media/Audio;" "volume" "(F)F" right-volume) loop r)))
          (when (dex-if-nez stream)
            (dex-invoke-virtual (java-field "streams" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
              "(Ljava/lang/Object;)Z"
              (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" stream)))
          (java-return stream)))))
  (:method "pause" "(I)V" (stream-id) (:public)
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V" stream-id
      (dex-sget "Lsnx/android/media/Audio;" "PAUSE" "I")))
  (:method "resume" "(I)V" (stream-id) (:public)
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V" stream-id
      (dex-sget "Lsnx/android/media/Audio;" "RESUME" "I")))
  (:method "autoPause" "()V" () (:public :synchronized)
    (let ((%iterator-3 (dex-invoke-virtual (java-field "streams" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "iterator" "()Ljava/util/Iterator;"))
          (s 0))
      (block break-1
        (loop
          (unless (dex-if-nez (dex-invoke-interface %iterator-3 "Ljava/util/Iterator;" "hasNext" "()Z"))
            (return-from break-1))
          (setq s (dex-invoke-virtual
                    (dex-check-cast "Ljava/lang/Integer;"
                      (dex-invoke-interface %iterator-3 "Ljava/util/Iterator;" "next" "()Ljava/lang/Object;"))
                    "Ljava/lang/Integer;" "intValue" "()I"))
          (block continue-2
            (when (dex-if-gez (dex-cmp-long
                                (dex-invoke-static "Lsnx/android/media/Audio;" "nativePosition" "(I[Z)J" s 0)
                                (dex-int-to-long 0)))
              (progn
                (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V" s
                  (dex-sget "Lsnx/android/media/Audio;" "PAUSE" "I"))
                (dex-invoke-virtual (java-field "autoPaused" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "add" "(Ljava/lang/Object;)Z"
                  (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" s)))))))))
  (:method "autoResume" "()V" () (:public :synchronized)
    (let ((%iterator-3 (dex-invoke-virtual (java-field "autoPaused" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "iterator" "()Ljava/util/Iterator;"))
          (s 0))
      (block break-1
        (loop
          (unless (dex-if-nez (dex-invoke-interface %iterator-3 "Ljava/util/Iterator;" "hasNext" "()Z"))
            (return-from break-1))
          (setq s (dex-invoke-virtual
                    (dex-check-cast "Ljava/lang/Integer;"
                      (dex-invoke-interface %iterator-3 "Ljava/util/Iterator;" "next" "()Ljava/lang/Object;"))
                    "Ljava/lang/Integer;" "intValue" "()I"))
          (block continue-2
            (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V" s
              (dex-sget "Lsnx/android/media/Audio;" "RESUME" "I"))))))
    (dex-invoke-virtual (java-field "autoPaused" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear"
      "()V"))
  (:method "stop" "(I)V" (stream-id) (:public :synchronized)
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V" stream-id
      (dex-sget "Lsnx/android/media/Audio;" "STOP" "I"))
    (dex-invoke-virtual (java-field "streams" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" stream-id)))
  (:method "setVolume" "(IFF)V" (stream-id left-volume right-volume) (:public)
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(IIDD)V" stream-id
      (dex-sget "Lsnx/android/media/Audio;" "VOLUME" "I")
      (dex-float-to-double (dex-invoke-static "Lsnx/android/media/Audio;" "volume" "(F)F" left-volume))
      (dex-float-to-double (dex-invoke-static "Lsnx/android/media/Audio;" "volume" "(F)F" right-volume))))
  (:method "setPriority" "(II)V" (stream-id priority) (:public))
  (:method "setLoop" "(II)V" (stream-id loop) (:public)
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(IIDD)V" stream-id
      (dex-sget "Lsnx/android/media/Audio;" "LOOPS" "I") (dex-int-to-double loop) (dex-int-to-double 0)))
  (:method "setRate" "(IF)V" (stream-id rate) (:public)
    (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(IIDD)V" stream-id
      (dex-sget "Lsnx/android/media/Audio;" "RATE" "I")
      (dex-float-to-double (if (dex-if-ltz (dex-cmpg-float rate (dex-const-float #x3F000000)))
                             (dex-const-float #x3F000000)
                             (if (dex-if-gtz (dex-cmpl-float rate (dex-const-float #x40000000)))
                               (dex-const-float #x40000000)
                               rate))) (dex-int-to-double 0)))
  (:method "release" "()V" () (:public :synchronized)
    (java-set-field "released" "Z" 1)
    (let ((%iterator-3 (dex-invoke-virtual (java-field "streams" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "iterator" "()Ljava/util/Iterator;"))
          (s 0))
      (block break-1
        (loop
          (unless (dex-if-nez (dex-invoke-interface %iterator-3 "Ljava/util/Iterator;" "hasNext" "()Z"))
            (return-from break-1))
          (setq s (dex-invoke-virtual
                    (dex-check-cast "Ljava/lang/Integer;"
                      (dex-invoke-interface %iterator-3 "Ljava/util/Iterator;" "next" "()Ljava/lang/Object;"))
                    "Ljava/lang/Integer;" "intValue" "()I"))
          (block continue-2
            (dex-invoke-static "Lsnx/android/media/Audio;" "set" "(II)V" s
              (dex-sget "Lsnx/android/media/Audio;" "STOP" "I"))))))
    (dex-invoke-virtual (java-field "streams" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V")
    (let ((%iterator-6 (dex-invoke-interface
                         (dex-invoke-virtual (java-field "sounds" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                           "values" "()Ljava/util/Collection;") "Ljava/util/Collection;" "iterator"
                         "()Ljava/util/Iterator;"))
          (sound 0))
      (block break-4
        (loop
          (unless (dex-if-nez (dex-invoke-interface %iterator-6 "Ljava/util/Iterator;" "hasNext" "()Z"))
            (return-from break-4))
          (setq sound (dex-invoke-virtual
                        (dex-check-cast "Ljava/lang/Long;"
                          (dex-invoke-interface %iterator-6 "Ljava/util/Iterator;" "next"
                            "()Ljava/lang/Object;")) "Ljava/lang/Long;" "longValue" "()J"))
          (block continue-5 (dex-invoke-static "Lsnx/android/media/Audio;" "nativeUnload" "(J)V" sound)))))
    (dex-invoke-virtual (java-field "sounds" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "clear" "()V")
    (dex-invoke-interface (java-field "loader" "Ljava/util/concurrent/ExecutorService;")
      "Ljava/util/concurrent/ExecutorService;" "shutdown" "()V"))
  (:method "lambda$new$0" "(Ljava/lang/Runnable;)Ljava/lang/Thread;" (r) (:private :static :synthetic)
    (let ((t% (java-new "Ljava/lang/Thread;" "(Ljava/lang/Runnable;Ljava/lang/String;)V" r
                (dex-const-string "SoundPool"))))
      (dex-invoke-virtual t% "Ljava/lang/Thread;" "setDaemon" "(Z)V" 1)
      (java-return t%)))
  (:method "lambda$static$2" "(II)V" (id status) (:private :synthetic)
    (let ((l (java-field "listener" "Landroid/media/SoundPool$OnLoadCompleteListener;")))
      (when (and (dex-if-nez l) (not (dex-if-nez (java-field "released" "Z"))))
        (dex-invoke-interface l "Landroid/media/SoundPool$OnLoadCompleteListener;" "onLoadComplete"
          "(Landroid/media/SoundPool;II)V" this id status))))
  (:method "lambda$load$1" "(Landroid/media/SoundPool$Source;I)V" (source id) (:private :synthetic)
    (let ((sound (dex-int-to-long 0)))
      (dex-try
        (setq sound (dex-invoke-static "Lsnx/android/media/Audio;" "nativeLoad" "([B)J"
                      (dex-invoke-interface source "Landroid/media/SoundPool$Source;" "read" "()[B")))
        (:catch ("Ljava/io/IOException;" "Ljava/lang/RuntimeException;") e
          (dex-invoke-static "Landroid/util/Log;" "w" "(Ljava/lang/String;Ljava/lang/String;)I"
            (dex-const-string "SoundPool")
            (java-string "cannot load sound " ("I" id) ": " ("Ljava/lang/Object;" e)))))
      (let ((status (if (dex-if-nez (dex-cmp-long sound (dex-int-to-long 0))) 0 1)))
        (let ((%monitor-1 this))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (if (or
                  (dex-if-nez (java-field "released" "Z"))
                  (dex-if-eqz (dex-cmp-long sound (dex-int-to-long 0))))
              (when (dex-if-nez (dex-cmp-long sound (dex-int-to-long 0)))
                (dex-invoke-static "Lsnx/android/media/Audio;" "nativeUnload" "(J)V" sound))
              (dex-check-cast "Ljava/lang/Long;"
                (dex-invoke-virtual (java-field "sounds" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
                  "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                  (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" id)
                  (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" sound))))
            (dex-monitor-exit %monitor-1)))
        (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
          "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-direct :self "lambda$static$2" "(II)V") this id status)))))
  (:method "lambda$load$3" "(Ljava/lang/String;)[B" (path) (:private :static :synthetic)
    (java-return (dex-invoke-static "Lsnx/android/media/Audio;" "read" "(Ljava/lang/String;)[B" path)))
  (:method "lambda$load$4" "(Landroid/content/Context;I)[B" (context res-id) (:private :static :synthetic)
    (java-return (dex-invoke-static "Lsnx/android/media/Audio;" "read" "(Landroid/content/Context;I)[B"
                   context res-id)))
  (:method "lambda$load$5" "([B)[B" (bytes) (:private :static :synthetic) (java-return bytes))
  (:method "lambda$load$6" "([B)[B" (bytes) (:private :static :synthetic) (java-return bytes))
  (:method "lambda$play$7" "(Ljava/lang/Integer;)Z" (s) (:private :static :synthetic)
    (java-return (b2i (dex-if-ltz (dex-cmp-long
                                    (dex-invoke-static "Lsnx/android/media/Audio;" "nativePosition" "(I[Z)J"
                                      (dex-invoke-virtual s "Ljava/lang/Integer;" "intValue" "()I") 0)
                                    (dex-int-to-long 0)))))))
(java-class "Landroid/media/SoundPool$OnLoadCompleteListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/media/SoundPool.java" :outer "Landroid/media/SoundPool;")
  (:method "onLoadComplete" "(Landroid/media/SoundPool;II)V" (sound-pool sample-id status) (:public :abstract)))
(java-class "Landroid/media/SoundPool$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/media/SoundPool.java"
    :outer "Landroid/media/SoundPool;")
  (:field "maxStreams" "I" (:private))
  (:field "attributes" "Landroid/media/AudioAttributes;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "maxStreams" "I" 1))
  (:method "setMaxStreams" "(I)Landroid/media/SoundPool$Builder;" (max-streams) (:public)
    (when (dex-if-lez max-streams)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Strictly positive value required for the maximum number of streams"))))
    (java-set-field "maxStreams" "I" max-streams)
    (java-return this))
  (:method "setAudioAttributes" "(Landroid/media/AudioAttributes;)Landroid/media/SoundPool$Builder;"
      (attributes) (:public)
    (when (dex-if-eqz attributes)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Invalid null AudioAttributes"))))
    (java-set-field "attributes" "Landroid/media/AudioAttributes;" attributes)
    (java-return this))
  (:method "setAudioSessionId" "(I)Landroid/media/SoundPool$Builder;" (session-id) (:public)
    (java-return this))
  (:method "setContext" "(Landroid/content/Context;)Landroid/media/SoundPool$Builder;" (context) (:public)
    (java-return this))
  (:method "build" "()Landroid/media/SoundPool;" () (:public)
    (java-return (java-new "Landroid/media/SoundPool;" "(ILandroid/media/AudioAttributes;)V"
                   (java-field "maxStreams" "I")
                   (if (dex-if-nez (java-field "attributes" "Landroid/media/AudioAttributes;"))
                     (java-field "attributes" "Landroid/media/AudioAttributes;")
                     (dex-invoke-virtual (java-new "Landroid/media/AudioAttributes$Builder;" "()V")
                       "Landroid/media/AudioAttributes$Builder;" "build" "()Landroid/media/AudioAttributes;"))))))
(java-class "Landroid/media/SoundPool$Source;"
  (:super "Ljava/lang/Object;" :access (:private :static :abstract :interface)
    :source "android/media/SoundPool.java" :outer "Landroid/media/SoundPool;")
  (:method "read" "()[B" () (:public :abstract)))
(java-class "Landroid/media/ThumbnailUtils;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/media/ThumbnailUtils.java")
  (:field "OPTIONS_RECYCLE_INPUT" "I" (:public :static :final) 2)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createVideoThumbnail" "(Ljava/lang/String;I)Landroid/graphics/Bitmap;" (file-path kind)
      (:public :static)
    (java-return 0))
  (:method "createVideoThumbnail"
      "(Ljava/io/File;Landroid/util/Size;Landroid/os/CancellationSignal;)Landroid/graphics/Bitmap;"
      (file size signal) (:public :static)
    (when (dex-if-nez signal)
      (dex-invoke-virtual signal "Landroid/os/CancellationSignal;" "throwIfCanceled" "()V"))
    (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                 (java-string "snx: no video decoder for " ("Ljava/lang/Object;" file))))))
(java-class "Landroid/media/VolumeProvider;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/media/VolumeProvider.java")
  (:field "VOLUME_CONTROL_FIXED" "I" (:public :static :final) 0)
  (:field "VOLUME_CONTROL_RELATIVE" "I" (:public :static :final) 1)
  (:field "VOLUME_CONTROL_ABSOLUTE" "I" (:public :static :final) 2)
  (:field "control" "I" (:private :final))
  (:field "maxVolume" "I" (:private :final))
  (:field "controlId" "Ljava/lang/String;" (:private :final))
  (:field "currentVolume" "I" (:private))
  (:method "<init>" "(III)V" (volume-control max-volume current-volume) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(IIILjava/lang/String;)V" volume-control max-volume current-volume
      0))
  (:method "<init>" "(IIILjava/lang/String;)V" (volume-control max-volume current-volume volume-control-id)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "control" "I" volume-control)
    (java-set-field "maxVolume" "I" max-volume)
    (java-set-field "currentVolume" "I" current-volume)
    (java-set-field "controlId" "Ljava/lang/String;" volume-control-id))
  (:method "getVolumeControl" "()I" () (:public :final) (java-return (java-field "control" "I")))
  (:method "getMaxVolume" "()I" () (:public :final) (java-return (java-field "maxVolume" "I")))
  (:method "getCurrentVolume" "()I" () (:public :final) (java-return (java-field "currentVolume" "I")))
  (:method "getVolumeControlId" "()Ljava/lang/String;" () (:public :final)
    (java-return (java-field "controlId" "Ljava/lang/String;")))
  (:method "setCurrentVolume" "(I)V" (current-volume) (:public :final)
    (java-set-field "currentVolume" "I" current-volume))
  (:method "onSetVolumeTo" "(I)V" (volume) (:public))
  (:method "onAdjustVolume" "(I)V" (direction) (:public)))
(java-class "Landroid/media/browse/MediaBrowser;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/browse/MediaBrowser.java")
  (:field "EXTRA_PAGE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.browse.extra.PAGE"))
  (:field "EXTRA_PAGE_SIZE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.browse.extra.PAGE_SIZE"))
  (:field "DISCONNECTED" "I" (:private :static :final) 0)
  (:field "CONNECTING" "I" (:private :static :final) 1)
  (:field "serviceComponent" "Landroid/content/ComponentName;" (:private :final))
  (:field "callback" "Landroid/media/browse/MediaBrowser$ConnectionCallback;" (:private :final))
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:field "state" "I" (:private))
  (:method "<init>"
      "(Landroid/content/Context;Landroid/content/ComponentName;Landroid/media/browse/MediaBrowser$ConnectionCallback;Landroid/os/Bundle;)V"
      (context service-component callback root-hints) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "state" "I" (dex-sget :self "DISCONNECTED" "I"))
    (when (dex-if-eqz context)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "context must not be null"))))
    (when (dex-if-eqz service-component)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "service component must not be null"))))
    (when (dex-if-eqz callback)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "connection callback must not be null"))))
    (java-set-field "serviceComponent" "Landroid/content/ComponentName;" service-component)
    (java-set-field "callback" "Landroid/media/browse/MediaBrowser$ConnectionCallback;" callback)
    (let ((looper (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")))
      (java-set-field "handler" "Landroid/os/Handler;"
        (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
          (if (dex-if-nez looper)
            looper
            (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))))
  (:method "connect" "()V" () (:public)
    (when (dex-if-ne (java-field "state" "I") (dex-sget :self "DISCONNECTED" "I"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "connect() called while neither disconnecting nor disconnected (state="
                     ("I" (java-field "state" "I")) ")"))))
    (java-set-field "state" "I" (dex-sget :self "CONNECTING" "I"))
    (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-direct :self "lambda$connect$0" "()V")
        this)))
  (:method "disconnect" "()V" () (:public) (java-set-field "state" "I" (dex-sget :self "DISCONNECTED" "I")))
  (:method "isConnected" "()Z" () (:public) (java-return 0))
  (:method "getServiceComponent" "()Landroid/content/ComponentName;" () (:public)
    (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                 (java-string "getServiceComponent() called while not connected (state="
                   ("I" (java-field "state" "I")) ")"))))
  (:method "getRoot" "()Ljava/lang/String;" () (:public)
    (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                 (java-string "getRoot() called while not connected(state=" ("I" (java-field "state" "I")) ")"))))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                 (java-string "getExtras() called while not connected (state=" ("I" (java-field "state" "I"))
                   ")"))))
  (:method "getSessionToken" "()Landroid/media/session/MediaSession$Token;" () (:public)
    (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                 (java-string "getSessionToken() called while not connected(state="
                   ("I" (java-field "state" "I")) ")"))))
  (:method "subscribe" "(Ljava/lang/String;Landroid/media/browse/MediaBrowser$SubscriptionCallback;)V"
      (parent-id callback) (:public)
    (dex-invoke-virtual this :self "subscribe"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/browse/MediaBrowser$SubscriptionCallback;)V"
      parent-id 0 callback))
  (:method "subscribe"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/browse/MediaBrowser$SubscriptionCallback;)V"
      (parent-id options callback) (:public)
    (when (or
            (dex-if-eqz parent-id)
            (dex-if-nez (dex-invoke-virtual parent-id "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "parentId cannot be empty."))))
    (when (dex-if-eqz callback)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "callback cannot be null")))))
  (:method "unsubscribe" "(Ljava/lang/String;)V" (parent-id) (:public)
    (when (or
            (dex-if-eqz parent-id)
            (dex-if-nez (dex-invoke-virtual parent-id "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "parentId cannot be empty.")))))
  (:method "unsubscribe" "(Ljava/lang/String;Landroid/media/browse/MediaBrowser$SubscriptionCallback;)V"
      (parent-id callback) (:public)
    (when (or
            (dex-if-eqz parent-id)
            (dex-if-nez (dex-invoke-virtual parent-id "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "parentId cannot be empty."))))
    (when (dex-if-eqz callback)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "callback cannot be null")))))
  (:method "getItem" "(Ljava/lang/String;Landroid/media/browse/MediaBrowser$ItemCallback;)V" (media-id cb)
      (:public)
    (when (or
            (dex-if-eqz media-id)
            (dex-if-nez (dex-invoke-virtual media-id "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "mediaId cannot be empty."))))
    (when (dex-if-eqz cb)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "cb cannot be null."))))
    (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$getItem$1"
          "(Landroid/media/browse/MediaBrowser$ItemCallback;Ljava/lang/String;)V") cb media-id)))
  (:method "lambda$connect$0" "()V" () (:private :synthetic)
    (when (dex-if-ne (java-field "state" "I") (dex-sget :self "CONNECTING" "I")) (java-return))
    (java-set-field "state" "I" (dex-sget :self "DISCONNECTED" "I"))
    (dex-invoke-virtual (java-field "callback" "Landroid/media/browse/MediaBrowser$ConnectionCallback;")
      "Landroid/media/browse/MediaBrowser$ConnectionCallback;" "onConnectionFailed" "()V"))
  (:method "lambda$getItem$1" "(Landroid/media/browse/MediaBrowser$ItemCallback;Ljava/lang/String;)V"
      (cb media-id) (:private :static :synthetic)
    (dex-invoke-virtual cb "Landroid/media/browse/MediaBrowser$ItemCallback;" "onError"
      "(Ljava/lang/String;)V" media-id)))
(java-class "Landroid/media/browse/MediaBrowser$MediaItem;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static)
    :source "android/media/browse/MediaBrowser.java" :outer "Landroid/media/browse/MediaBrowser;")
  (:field "FLAG_BROWSABLE" "I" (:public :static :final) 1)
  (:field "FLAG_PLAYABLE" "I" (:public :static :final) 2)
  (:field "flags" "I" (:private :final))
  (:field "description" "Landroid/media/MediaDescription;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/media/MediaDescription;I)V" (description flags) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz description)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "description cannot be null"))))
    (when (or
            (dex-if-eqz (dex-invoke-virtual description "Landroid/media/MediaDescription;" "getMediaId"
                          "()Ljava/lang/String;"))
            (dex-if-nez (dex-invoke-virtual
                          (dex-invoke-virtual description "Landroid/media/MediaDescription;" "getMediaId"
                            "()Ljava/lang/String;") "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "description must have a non-empty media id"))))
    (java-set-field "flags" "I" flags)
    (java-set-field "description" "Landroid/media/MediaDescription;" description))
  (:method "getFlags" "()I" () (:public) (java-return (java-field "flags" "I")))
  (:method "isBrowsable" "()Z" () (:public)
    (java-return (b2i (dex-if-nez (dex-and-int (java-field "flags" "I") (dex-sget :self "FLAG_BROWSABLE" "I"))))))
  (:method "isPlayable" "()Z" () (:public)
    (java-return (b2i (dex-if-nez (dex-and-int (java-field "flags" "I") (dex-sget :self "FLAG_PLAYABLE" "I"))))))
  (:method "getDescription" "()Landroid/media/MediaDescription;" () (:public)
    (java-return (java-field "description" "Landroid/media/MediaDescription;")))
  (:method "getMediaId" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "description" "Landroid/media/MediaDescription;")
                   "Landroid/media/MediaDescription;" "getMediaId" "()Ljava/lang/String;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "MediaItem{mFlags=" ("I" (java-field "flags" "I")) ", mDescription="
                   ("Ljava/lang/Object;" (java-field "description" "Landroid/media/MediaDescription;")) "}")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "flags" "I"))
    (dex-invoke-virtual (java-field "description" "Landroid/media/MediaDescription;")
      "Landroid/media/MediaDescription;" "writeToParcel" "(Landroid/os/Parcel;I)V" out flags))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/browse/MediaBrowser$MediaItem$1;" "()V"))))
(java-class "Landroid/media/browse/MediaBrowser$MediaItem$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/browse/MediaBrowser.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/browse/MediaBrowser$MediaItem;" (in)
      (:public)
    (let ((f (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I")))
      (java-return (java-new "Landroid/media/browse/MediaBrowser$MediaItem;"
                     "(Landroid/media/MediaDescription;I)V"
                     (dex-check-cast "Landroid/media/MediaDescription;"
                       (dex-invoke-interface
                         (dex-sget-object "Landroid/media/MediaDescription;" "CREATOR"
                           "Landroid/os/Parcelable$Creator;") "Landroid/os/Parcelable$Creator;"
                         "createFromParcel" "(Landroid/os/Parcel;)Ljava/lang/Object;" in)) f))))
  (:method "newArray" "(I)[Landroid/media/browse/MediaBrowser$MediaItem;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/browse/MediaBrowser$MediaItem;" size))))
(java-class "Landroid/media/browse/MediaBrowser$ConnectionCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/media/browse/MediaBrowser.java"
    :outer "Landroid/media/browse/MediaBrowser;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onConnected" "()V" () (:public))
  (:method "onConnectionSuspended" "()V" () (:public))
  (:method "onConnectionFailed" "()V" () (:public)))
(java-class "Landroid/media/browse/MediaBrowser$SubscriptionCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/media/browse/MediaBrowser.java" :outer "Landroid/media/browse/MediaBrowser;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onChildrenLoaded" "(Ljava/lang/String;Ljava/util/List;)V" (parent-id children) (:public))
  (:method "onChildrenLoaded" "(Ljava/lang/String;Ljava/util/List;Landroid/os/Bundle;)V"
      (parent-id children options) (:public))
  (:method "onError" "(Ljava/lang/String;)V" (parent-id) (:public))
  (:method "onError" "(Ljava/lang/String;Landroid/os/Bundle;)V" (parent-id options) (:public)))
(java-class "Landroid/media/browse/MediaBrowser$ItemCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/media/browse/MediaBrowser.java" :outer "Landroid/media/browse/MediaBrowser;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onItemLoaded" "(Landroid/media/browse/MediaBrowser$MediaItem;)V" (item) (:public))
  (:method "onError" "(Ljava/lang/String;)V" (media-id) (:public)))
(java-class "Landroid/media/projection/MediaProjectionManager;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "android/media/projection/MediaProjectionManager.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createScreenCaptureIntent" "()Landroid/content/Intent;" () (:public)
    (java-return (dex-invoke-virtual (java-new "Landroid/content/Intent;" "()V") "Landroid/content/Intent;"
                   "setClassName" "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;"
                   (dex-const-string "com.android.systemui")
                   (dex-const-string
                     "com.android.systemui.mediaprojection.permission.MediaProjectionPermissionActivity")))))
(java-class "Landroid/media/session/MediaController;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/session/MediaController.java")
  (:field "session" "Landroid/media/session/MediaSession;" (:private :final))
  (:field "transportControls" "Landroid/media/session/MediaController$TransportControls;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;Landroid/media/session/MediaSession$Token;)V" (context token)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "transportControls" "Landroid/media/session/MediaController$TransportControls;"
      (java-new "Landroid/media/session/MediaController$TransportControls;"
        "(Landroid/media/session/MediaController;)V" this))
    (when (dex-if-eqz context)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "context shouldn't be null"))))
    (when (dex-if-eqz token)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "token shouldn't be null"))))
    (java-set-field "session" "Landroid/media/session/MediaSession;"
      (dex-iget-object token "Landroid/media/session/MediaSession$Token;" "session"
        "Landroid/media/session/MediaSession;")))
  (:method "getTransportControls" "()Landroid/media/session/MediaController$TransportControls;" () (:public)
    (java-return (java-field "transportControls" "Landroid/media/session/MediaController$TransportControls;")))
  (:method "isMediaKey" "(I)Z" (key-code) (:private :static)
    (java-return (block switch-1
                   (let ((%switch-2 key-code))
                     (tagbody
                       (dex-sparse-switch %switch-2 ((79 85 86 87 88 89 90 126 127 130) case-3)
                         (:default case-4))
                       case-3
                       (return-from switch-1 1)
                       case-4
                       (return-from switch-1 0))))))
  (:method "dispatchMediaButtonEvent" "(Landroid/view/KeyEvent;)Z" (key-event) (:public)
    (when (dex-if-eqz key-event)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "KeyEvent may not be null"))))
    (when (not (dex-if-nez (dex-invoke-static :self "isMediaKey" "(I)Z"
                             (dex-invoke-virtual key-event "Landroid/view/KeyEvent;" "getKeyCode" "()I"))))
      (java-return 0))
    (let ((intent (dex-invoke-virtual
                    (java-new "Landroid/content/Intent;" "(Ljava/lang/String;)V"
                      (dex-sget-object "Landroid/media/session/MediaSession;" "ACTION_MEDIA_BUTTON"
                        "Ljava/lang/String;")) "Landroid/content/Intent;" "putExtra"
                    "(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;"
                    (dex-sget-object "Landroid/media/session/MediaSession;" "EXTRA_KEY_EVENT"
                      "Ljava/lang/String;") key-event)))
      (dex-invoke-virtual (java-field "session" "Landroid/media/session/MediaSession;")
        "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
        (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
          (:invoke-static :self "lambda$dispatchMediaButtonEvent$0"
            "(Landroid/content/Intent;Landroid/media/session/MediaSession$Callback;)V") intent))
      (java-return 1)))
  (:method "getPlaybackState" "()Landroid/media/session/PlaybackState;" () (:public)
    (java-return (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "state" "Landroid/media/session/PlaybackState;")))
  (:method "getMetadata" "()Landroid/media/MediaMetadata;" () (:public)
    (java-return (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "metadata" "Landroid/media/MediaMetadata;")))
  (:method "getQueue" "()Ljava/util/List;" () (:public)
    (java-return (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "queue" "Ljava/util/List;")))
  (:method "getQueueTitle" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "queueTitle" "Ljava/lang/CharSequence;")))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "extras" "Landroid/os/Bundle;")))
  (:method "getRatingType" "()I" () (:public)
    (java-return (dex-iget (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "ratingType" "I")))
  (:method "getFlags" "()J" () (:public)
    (java-return (dex-iget-wide (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "flags" "J")))
  (:method "getPlaybackInfo" "()Landroid/media/session/MediaController$PlaybackInfo;" () (:public)
    (java-return (dex-invoke-static :self "playbackInfo"
                   "(Landroid/media/session/MediaSession;)Landroid/media/session/MediaController$PlaybackInfo;"
                   (java-field "session" "Landroid/media/session/MediaSession;"))))
  (:method "getSessionActivity" "()Landroid/app/PendingIntent;" () (:public)
    (java-return (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "sessionActivity" "Landroid/app/PendingIntent;")))
  (:method "getSessionToken" "()Landroid/media/session/MediaSession$Token;" () (:public)
    (java-return (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "token" "Landroid/media/session/MediaSession$Token;")))
  (:method "getPackageName" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "packageName" "()Ljava/lang/String;")))
  (:method "getTag" "()Ljava/lang/String;" () (:public)
    (java-return (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                   "Landroid/media/session/MediaSession;" "tag" "Ljava/lang/String;")))
  (:method "getSessionInfo" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-new "Landroid/os/Bundle;" "()V")))
  (:method "playbackInfo"
      "(Landroid/media/session/MediaSession;)Landroid/media/session/MediaController$PlaybackInfo;" (s)
      (:static)
    (let ((vp (dex-iget-object s "Landroid/media/session/MediaSession;" "volumeProvider"
                "Landroid/media/VolumeProvider;")))
      (when (dex-if-nez vp)
        (java-return (java-new "Landroid/media/session/MediaController$PlaybackInfo;"
                       "(IIIILandroid/media/AudioAttributes;)V"
                       (dex-sget "Landroid/media/session/MediaController$PlaybackInfo;" "PLAYBACK_TYPE_REMOTE"
                         "I")
                       (dex-invoke-virtual vp "Landroid/media/VolumeProvider;" "getVolumeControl" "()I")
                       (dex-invoke-virtual vp "Landroid/media/VolumeProvider;" "getMaxVolume" "()I")
                       (dex-invoke-virtual vp "Landroid/media/VolumeProvider;" "getCurrentVolume" "()I")
                       (dex-invoke-virtual
                         (dex-invoke-virtual (java-new "Landroid/media/AudioAttributes$Builder;" "()V")
                           "Landroid/media/AudioAttributes$Builder;" "setUsage"
                           "(I)Landroid/media/AudioAttributes$Builder;"
                           (dex-sget "Landroid/media/AudioAttributes;" "USAGE_MEDIA" "I"))
                         "Landroid/media/AudioAttributes$Builder;" "build" "()Landroid/media/AudioAttributes;"))))
      (let ((am (java-new "Landroid/media/AudioManager;" "()V")))
        (let ((stream (dex-invoke-virtual
                        (dex-iget-object s "Landroid/media/session/MediaSession;" "localAttributes"
                          "Landroid/media/AudioAttributes;") "Landroid/media/AudioAttributes;"
                        "getVolumeControlStream" "()I")))
          (java-return (java-new "Landroid/media/session/MediaController$PlaybackInfo;"
                         "(IIIILandroid/media/AudioAttributes;)V"
                         (dex-sget "Landroid/media/session/MediaController$PlaybackInfo;"
                           "PLAYBACK_TYPE_LOCAL" "I")
                         (dex-sget "Landroid/media/VolumeProvider;" "VOLUME_CONTROL_ABSOLUTE" "I")
                         (dex-invoke-virtual am "Landroid/media/AudioManager;" "getStreamMaxVolume" "(I)I"
                           stream)
                         (dex-invoke-virtual am "Landroid/media/AudioManager;" "getStreamVolume" "(I)I" stream)
                         (dex-iget-object s "Landroid/media/session/MediaSession;" "localAttributes"
                           "Landroid/media/AudioAttributes;")))))))
  (:method "setVolumeTo" "(II)V" (value flags) (:public)
    (let ((vp (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                "Landroid/media/session/MediaSession;" "volumeProvider" "Landroid/media/VolumeProvider;")))
      (if (dex-if-nez vp)
        (when (dex-if-eq (dex-invoke-virtual vp "Landroid/media/VolumeProvider;" "getVolumeControl" "()I")
                (dex-sget "Landroid/media/VolumeProvider;" "VOLUME_CONTROL_ABSOLUTE" "I"))
          (dex-invoke-virtual vp "Landroid/media/VolumeProvider;" "onSetVolumeTo" "(I)V" value))
        (dex-invoke-virtual (java-new "Landroid/media/AudioManager;" "()V") "Landroid/media/AudioManager;"
          "setStreamVolume" "(III)V"
          (dex-invoke-virtual
            (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
              "Landroid/media/session/MediaSession;" "localAttributes" "Landroid/media/AudioAttributes;")
            "Landroid/media/AudioAttributes;" "getVolumeControlStream" "()I") value flags))))
  (:method "adjustVolume" "(II)V" (direction flags) (:public)
    (let ((vp (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                "Landroid/media/session/MediaSession;" "volumeProvider" "Landroid/media/VolumeProvider;")))
      (if (dex-if-nez vp)
        (when (dex-if-ne (dex-invoke-virtual vp "Landroid/media/VolumeProvider;" "getVolumeControl" "()I")
                (dex-sget "Landroid/media/VolumeProvider;" "VOLUME_CONTROL_FIXED" "I"))
          (dex-invoke-virtual vp "Landroid/media/VolumeProvider;" "onAdjustVolume" "(I)V" direction))
        (dex-invoke-virtual (java-new "Landroid/media/AudioManager;" "()V") "Landroid/media/AudioManager;"
          "adjustStreamVolume" "(III)V"
          (dex-invoke-virtual
            (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
              "Landroid/media/session/MediaSession;" "localAttributes" "Landroid/media/AudioAttributes;")
            "Landroid/media/AudioAttributes;" "getVolumeControlStream" "()I") direction flags))))
  (:method "registerCallback" "(Landroid/media/session/MediaController$Callback;)V" (callback) (:public)
    (dex-invoke-virtual this :self "registerCallback"
      "(Landroid/media/session/MediaController$Callback;Landroid/os/Handler;)V" callback 0))
  (:method "registerCallback" "(Landroid/media/session/MediaController$Callback;Landroid/os/Handler;)V"
      (callback handler) (:public)
    (when (dex-if-eqz callback)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "callback must not be null"))))
    (let ((looper (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")))
      (let ((h (if (dex-if-nez handler)
                 handler
                 (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                   (if (dex-if-nez looper)
                     looper
                     (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))))
        (let ((%monitor-1 (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                            "Landroid/media/session/MediaSession;" "controllerCallbacks"
                            "Ljava/util/ArrayList;")))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (progn
              (java-for-each (e "Ljava/util/ArrayList;"
                               (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                                 "Landroid/media/session/MediaSession;" "controllerCallbacks"
                                 "Ljava/util/ArrayList;") :as "[Ljava/lang/Object;" :by dex-invoke-virtual)
                (when (dex-if-eq (dex-aget-object e 0) callback) (java-return)))
              (dex-invoke-virtual
                (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                  "Landroid/media/session/MediaSession;" "controllerCallbacks" "Ljava/util/ArrayList;")
                "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                (java-array "[Ljava/lang/Object;" callback h)))
            (dex-monitor-exit %monitor-1))))))
  (:method "unregisterCallback" "(Landroid/media/session/MediaController$Callback;)V" (callback) (:public)
    (when (dex-if-eqz callback)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "callback must not be null"))))
    (let ((%monitor-1 (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                        "Landroid/media/session/MediaSession;" "controllerCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual
          (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
            "Landroid/media/session/MediaSession;" "controllerCallbacks" "Ljava/util/ArrayList;")
          "Ljava/util/ArrayList;" "removeIf" "(Ljava/util/function/Predicate;)Z"
          (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
            (:invoke-static :self "lambda$unregisterCallback$1"
              "(Landroid/media/session/MediaController$Callback;[Ljava/lang/Object;)Z") callback))
        (dex-monitor-exit %monitor-1))))
  (:method "sendCommand" "(Ljava/lang/String;Landroid/os/Bundle;Landroid/os/ResultReceiver;)V"
      (command args cb) (:public)
    (when (or
            (dex-if-eqz command)
            (dex-if-nez (dex-invoke-virtual command "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "command cannot be null or empty"))))
    (dex-invoke-virtual (java-field "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$sendCommand$2"
          "(Ljava/lang/String;Landroid/os/Bundle;Landroid/os/ResultReceiver;Landroid/media/session/MediaSession$Callback;)V")
        command args cb)))
  (:method "lambda$dispatchMediaButtonEvent$0"
      "(Landroid/content/Intent;Landroid/media/session/MediaSession$Callback;)V" (intent cb)
      (:private :static :synthetic)
    (dex-invoke-virtual cb "Landroid/media/session/MediaSession$Callback;" "onMediaButtonEvent"
      "(Landroid/content/Intent;)Z" intent))
  (:method "lambda$unregisterCallback$1"
      "(Landroid/media/session/MediaController$Callback;[Ljava/lang/Object;)Z" (callback e)
      (:private :static :synthetic)
    (java-return (b2i (dex-if-eq (dex-aget-object e 0) callback))))
  (:method "lambda$sendCommand$2"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/os/ResultReceiver;Landroid/media/session/MediaSession$Callback;)V"
      (command args cb c) (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onCommand"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/os/ResultReceiver;)V" command args cb)))
(java-class "Landroid/media/session/MediaController$Callback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/media/session/MediaController.java" :outer "Landroid/media/session/MediaController;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onSessionDestroyed" "()V" () (:public))
  (:method "onSessionEvent" "(Ljava/lang/String;Landroid/os/Bundle;)V" (event extras) (:public))
  (:method "onPlaybackStateChanged" "(Landroid/media/session/PlaybackState;)V" (state) (:public))
  (:method "onMetadataChanged" "(Landroid/media/MediaMetadata;)V" (metadata) (:public))
  (:method "onQueueChanged" "(Ljava/util/List;)V" (queue) (:public))
  (:method "onQueueTitleChanged" "(Ljava/lang/CharSequence;)V" (title) (:public))
  (:method "onExtrasChanged" "(Landroid/os/Bundle;)V" (extras) (:public))
  (:method "onAudioInfoChanged" "(Landroid/media/session/MediaController$PlaybackInfo;)V" (info) (:public)))
(java-class "Landroid/media/session/MediaController$TransportControls;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/session/MediaController.java"
    :outer "Landroid/media/session/MediaController;")
  (:field "this$0" "Landroid/media/session/MediaController;" (:final :synthetic))
  (:method "<init>" "(Landroid/media/session/MediaController;)V" (%outer) (:private :constructor)
    (java-set-field "this$0" "Landroid/media/session/MediaController;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "prepare" "()V" () (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-virtual "Landroid/media/session/MediaSession$Callback;" "onPrepare" "()V"))))
  (:method "prepareFromMediaId" "(Ljava/lang/String;Landroid/os/Bundle;)V" (media-id extras) (:public)
    (when (or
            (dex-if-eqz media-id)
            (dex-if-nez (dex-invoke-virtual media-id "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "You must specify a non-empty String for prepareFromMediaId."))))
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$prepareFromMediaId$0"
          "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V") media-id
        extras)))
  (:method "prepareFromSearch" "(Ljava/lang/String;Landroid/os/Bundle;)V" (query extras) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$prepareFromSearch$1"
          "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V") query
        extras)))
  (:method "prepareFromUri" "(Landroid/net/Uri;Landroid/os/Bundle;)V" (uri extras) (:public)
    (when (or
            (dex-if-eqz uri)
            (dex-if-nez (dex-invoke-virtual (dex-sget-object "Landroid/net/Uri;" "EMPTY" "Landroid/net/Uri;")
                          "Landroid/net/Uri;" "equals" "(Ljava/lang/Object;)Z" uri)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "You must specify a non-empty Uri for prepareFromUri."))))
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$prepareFromUri$2"
          "(Landroid/net/Uri;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V") uri extras)))
  (:method "play" "()V" () (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-virtual "Landroid/media/session/MediaSession$Callback;" "onPlay" "()V"))))
  (:method "playFromMediaId" "(Ljava/lang/String;Landroid/os/Bundle;)V" (media-id extras) (:public)
    (when (or
            (dex-if-eqz media-id)
            (dex-if-nez (dex-invoke-virtual media-id "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "You must specify a non-empty String for playFromMediaId."))))
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$playFromMediaId$3"
          "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V") media-id
        extras)))
  (:method "playFromSearch" "(Ljava/lang/String;Landroid/os/Bundle;)V" (query extras) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$playFromSearch$4"
          "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V") query
        extras)))
  (:method "playFromUri" "(Landroid/net/Uri;Landroid/os/Bundle;)V" (uri extras) (:public)
    (when (or
            (dex-if-eqz uri)
            (dex-if-nez (dex-invoke-virtual (dex-sget-object "Landroid/net/Uri;" "EMPTY" "Landroid/net/Uri;")
                          "Landroid/net/Uri;" "equals" "(Ljava/lang/Object;)Z" uri)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "You must specify a non-empty Uri for playFromUri."))))
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$playFromUri$5"
          "(Landroid/net/Uri;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V") uri extras)))
  (:method "skipToQueueItem" "(J)V" (id) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$skipToQueueItem$6" "(JLandroid/media/session/MediaSession$Callback;)V")
        id)))
  (:method "pause" "()V" () (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-virtual "Landroid/media/session/MediaSession$Callback;" "onPause" "()V"))))
  (:method "stop" "()V" () (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-virtual "Landroid/media/session/MediaSession$Callback;" "onStop" "()V"))))
  (:method "seekTo" "(J)V" (pos) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$seekTo$7" "(JLandroid/media/session/MediaSession$Callback;)V") pos)))
  (:method "fastForward" "()V" () (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-virtual "Landroid/media/session/MediaSession$Callback;" "onFastForward" "()V"))))
  (:method "skipToNext" "()V" () (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-virtual "Landroid/media/session/MediaSession$Callback;" "onSkipToNext" "()V"))))
  (:method "rewind" "()V" () (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-virtual "Landroid/media/session/MediaSession$Callback;" "onRewind" "()V"))))
  (:method "skipToPrevious" "()V" () (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-virtual "Landroid/media/session/MediaSession$Callback;" "onSkipToPrevious" "()V"))))
  (:method "setRating" "(Landroid/media/Rating;)V" (rating) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setRating$8"
          "(Landroid/media/Rating;Landroid/media/session/MediaSession$Callback;)V") rating)))
  (:method "setPlaybackSpeed" "(F)V" (speed) (:public)
    (when (dex-if-eqz (dex-cmpl-float speed (dex-const-float #x0)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "speed must not be zero"))))
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setPlaybackSpeed$9" "(FLandroid/media/session/MediaSession$Callback;)V")
        speed)))
  (:method "sendCustomAction" "(Landroid/media/session/PlaybackState$CustomAction;Landroid/os/Bundle;)V"
      (custom-action args) (:public)
    (when (dex-if-eqz custom-action)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "CustomAction cannot be null."))))
    (dex-invoke-virtual this :self "sendCustomAction" "(Ljava/lang/String;Landroid/os/Bundle;)V"
      (dex-invoke-virtual custom-action "Landroid/media/session/PlaybackState$CustomAction;" "getAction"
        "()Ljava/lang/String;") args))
  (:method "sendCustomAction" "(Ljava/lang/String;Landroid/os/Bundle;)V" (action args) (:public)
    (when (or
            (dex-if-eqz action)
            (dex-if-nez (dex-invoke-virtual action "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "CustomAction cannot be null."))))
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/media/session/MediaController;")
        "Landroid/media/session/MediaController;" "session" "Landroid/media/session/MediaSession;")
      "Landroid/media/session/MediaSession;" "dispatch" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$sendCustomAction$10"
          "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V") action args)))
  (:method "lambda$prepareFromMediaId$0"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V"
      (media-id extras c) (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onPrepareFromMediaId"
      "(Ljava/lang/String;Landroid/os/Bundle;)V" media-id extras))
  (:method "lambda$prepareFromSearch$1"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V" (query extras c)
      (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onPrepareFromSearch"
      "(Ljava/lang/String;Landroid/os/Bundle;)V" (if (dex-if-nez query) query (dex-const-string "")) extras))
  (:method "lambda$prepareFromUri$2"
      "(Landroid/net/Uri;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V" (uri extras c)
      (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onPrepareFromUri"
      "(Landroid/net/Uri;Landroid/os/Bundle;)V" uri extras))
  (:method "lambda$playFromMediaId$3"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V"
      (media-id extras c) (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onPlayFromMediaId"
      "(Ljava/lang/String;Landroid/os/Bundle;)V" media-id extras))
  (:method "lambda$playFromSearch$4"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V" (query extras c)
      (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onPlayFromSearch"
      "(Ljava/lang/String;Landroid/os/Bundle;)V" (if (dex-if-nez query) query (dex-const-string "")) extras))
  (:method "lambda$playFromUri$5"
      "(Landroid/net/Uri;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V" (uri extras c)
      (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onPlayFromUri"
      "(Landroid/net/Uri;Landroid/os/Bundle;)V" uri extras))
  (:method "lambda$skipToQueueItem$6" "(JLandroid/media/session/MediaSession$Callback;)V" (id c)
      (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onSkipToQueueItem" "(J)V" id))
  (:method "lambda$seekTo$7" "(JLandroid/media/session/MediaSession$Callback;)V" (pos c)
      (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onSeekTo" "(J)V" pos))
  (:method "lambda$setRating$8" "(Landroid/media/Rating;Landroid/media/session/MediaSession$Callback;)V"
      (rating c) (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onSetRating"
      "(Landroid/media/Rating;)V" rating))
  (:method "lambda$setPlaybackSpeed$9" "(FLandroid/media/session/MediaSession$Callback;)V" (speed c)
      (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onSetPlaybackSpeed" "(F)V" speed))
  (:method "lambda$sendCustomAction$10"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaSession$Callback;)V" (action args c)
      (:private :static :synthetic)
    (dex-invoke-virtual c "Landroid/media/session/MediaSession$Callback;" "onCustomAction"
      "(Ljava/lang/String;Landroid/os/Bundle;)V" action args)))
(java-class "Landroid/media/session/MediaController$PlaybackInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static :final)
    :source "android/media/session/MediaController.java" :outer "Landroid/media/session/MediaController;")
  (:field "PLAYBACK_TYPE_LOCAL" "I" (:public :static :final) 1)
  (:field "PLAYBACK_TYPE_REMOTE" "I" (:public :static :final) 2)
  (:field "type" "I" (:private :final))
  (:field "control" "I" (:private :final))
  (:field "max" "I" (:private :final))
  (:field "current" "I" (:private :final))
  (:field "attributes" "Landroid/media/AudioAttributes;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(IIIILandroid/media/AudioAttributes;)V" (type control max current attributes)
      (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "type" "I" type)
    (java-set-field "control" "I" control)
    (java-set-field "max" "I" max)
    (java-set-field "current" "I" current)
    (java-set-field "attributes" "Landroid/media/AudioAttributes;" attributes))
  (:method "getPlaybackType" "()I" () (:public) (java-return (java-field "type" "I")))
  (:method "getAudioAttributes" "()Landroid/media/AudioAttributes;" () (:public)
    (java-return (java-field "attributes" "Landroid/media/AudioAttributes;")))
  (:method "getVolumeControl" "()I" () (:public) (java-return (java-field "control" "I")))
  (:method "getMaxVolume" "()I" () (:public) (java-return (java-field "max" "I")))
  (:method "getCurrentVolume" "()I" () (:public) (java-return (java-field "current" "I")))
  (:method "getVolumeControlId" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/session/MediaController$PlaybackInfo$1;" "()V"))))
(java-class "Landroid/media/session/MediaController$PlaybackInfo$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/session/MediaController.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/session/MediaController$PlaybackInfo;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/media/session/MediaController$PlaybackInfo;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/media/session/MediaController$PlaybackInfo;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/session/MediaController$PlaybackInfo;" size))))
(java-class "Landroid/media/session/MediaSession;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/session/MediaSession.java")
  (:field "FLAG_HANDLES_MEDIA_BUTTONS" "I" (:public :static :final) 1)
  (:field "FLAG_HANDLES_TRANSPORT_CONTROLS" "I" (:public :static :final) 2)
  (:field "ACTION_MEDIA_BUTTON" "Ljava/lang/String;" (:static :final)
    (dex-const-string "android.intent.action.MEDIA_BUTTON"))
  (:field "EXTRA_KEY_EVENT" "Ljava/lang/String;" (:static :final)
    (dex-const-string "android.intent.extra.KEY_EVENT"))
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "tag" "Ljava/lang/String;" (:final))
  (:field "token" "Landroid/media/session/MediaSession$Token;" (:final))
  (:field "callback" "Landroid/media/session/MediaSession$Callback;" (:private))
  (:field "callbackHandler" "Landroid/os/Handler;" (:private))
  (:field "active" "Z" (:private))
  (:field "released" "Z" (:private))
  (:field "controllerCallbacks" "Ljava/util/ArrayList;" (:final))
  (:field "metadata" "Landroid/media/MediaMetadata;")
  (:field "state" "Landroid/media/session/PlaybackState;")
  (:field "queue" "Ljava/util/List;")
  (:field "queueTitle" "Ljava/lang/CharSequence;")
  (:field "extras" "Landroid/os/Bundle;")
  (:field "flags" "J")
  (:field "ratingType" "I")
  (:field "sessionActivity" "Landroid/app/PendingIntent;")
  (:field "localAttributes" "Landroid/media/AudioAttributes;")
  (:field "volumeProvider" "Landroid/media/VolumeProvider;")
  (:method "<init>" "(Landroid/content/Context;Ljava/lang/String;)V" (context tag) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "token" "Landroid/media/session/MediaSession$Token;"
      (java-new "Landroid/media/session/MediaSession$Token;" "(Landroid/media/session/MediaSession;)V" this))
    (java-set-field "controllerCallbacks" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "localAttributes" "Landroid/media/AudioAttributes;"
      (dex-invoke-virtual
        (dex-invoke-virtual (java-new "Landroid/media/AudioAttributes$Builder;" "()V")
          "Landroid/media/AudioAttributes$Builder;" "setLegacyStreamType"
          "(I)Landroid/media/AudioAttributes$Builder;"
          (dex-sget "Landroid/media/AudioManager;" "STREAM_MUSIC" "I"))
        "Landroid/media/AudioAttributes$Builder;" "build" "()Landroid/media/AudioAttributes;"))
    (when (dex-if-eqz context)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "context cannot be null."))))
    (when (or (dex-if-eqz tag) (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "tag cannot be null or empty"))))
    (java-set-field "context" "Landroid/content/Context;" context)
    (java-set-field "tag" "Ljava/lang/String;" tag))
  (:method "<init>" "(Landroid/content/Context;Ljava/lang/String;Landroid/os/Bundle;)V"
      (context tag session-info) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Ljava/lang/String;)V" context tag))
  (:method "packageName" "()Ljava/lang/String;" () ()
    (java-return (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getPackageName" "()Ljava/lang/String;")))
  (:method "setCallback" "(Landroid/media/session/MediaSession$Callback;)V" (callback) (:public)
    (dex-invoke-virtual this :self "setCallback"
      "(Landroid/media/session/MediaSession$Callback;Landroid/os/Handler;)V" callback 0))
  (:method "setCallback" "(Landroid/media/session/MediaSession$Callback;Landroid/os/Handler;)V"
      (callback handler) (:public)
    (when (dex-if-nez (java-field "callback" "Landroid/media/session/MediaSession$Callback;"))
      (let* ((%object-1 (java-field "callback" "Landroid/media/session/MediaSession$Callback;")))
        (dex-iput-object %object-1 "Landroid/media/session/MediaSession$Callback;" "session" :self 0)))
    (java-set-field "callback" "Landroid/media/session/MediaSession$Callback;" callback)
    (when (dex-if-nez callback)
      (dex-iput-object callback "Landroid/media/session/MediaSession$Callback;" "session" :self this))
    (let ((looper (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")))
      (java-set-field "callbackHandler" "Landroid/os/Handler;"
        (if (dex-if-nez handler)
          handler
          (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
            (if (dex-if-nez looper)
              looper
              (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))))))
  (:method "dispatch" "(Ljava/util/function/Consumer;)V" (call) ()
    (let ((cb (java-field "callback" "Landroid/media/session/MediaSession$Callback;")))
      (when (or (dex-if-eqz cb) (dex-if-nez (java-field "released" "Z"))) (java-return))
      (dex-invoke-virtual (java-field "callbackHandler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-direct :self "lambda$dispatch$0"
            "(Landroid/media/session/MediaSession$Callback;Ljava/util/function/Consumer;)V") this cb call))))
  (:method "notifyControllers" "(Ljava/util/function/Consumer;)V" (call) ()
    (let ((snapshot 0))
      (let ((%monitor-1 (java-field "controllerCallbacks" "Ljava/util/ArrayList;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (setq snapshot (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                           (java-field "controllerCallbacks" "Ljava/util/ArrayList;")))
          (dex-monitor-exit %monitor-1)))
      (java-for-each (e "Ljava/util/List;" snapshot :as "[Ljava/lang/Object;")
        (let ((cb (dex-check-cast "Landroid/media/session/MediaController$Callback;" (dex-aget-object e 0))))
          (dex-invoke-virtual (dex-check-cast "Landroid/os/Handler;" (dex-aget-object e 1))
            "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
            (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
              (:invoke-static :self "lambda$notifyControllers$1"
                "(Ljava/util/function/Consumer;Landroid/media/session/MediaController$Callback;)V") call cb))))))
  (:method "setSessionActivity" "(Landroid/app/PendingIntent;)V" (pi%) (:public)
    (java-set-field "sessionActivity" "Landroid/app/PendingIntent;" pi%))
  (:method "setMediaButtonReceiver" "(Landroid/app/PendingIntent;)V" (mbr) (:public))
  (:method "setMediaButtonBroadcastReceiver" "(Landroid/content/ComponentName;)V" (broadcast-receiver)
      (:public))
  (:method "setFlags" "(I)V" (flags) (:public) (java-set-field "flags" "J" (dex-int-to-long flags)))
  (:method "setPlaybackToLocal" "(Landroid/media/AudioAttributes;)V" (attributes) (:public)
    (when (dex-if-eqz attributes)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Attributes cannot be null for local playback."))))
    (java-set-field "localAttributes" "Landroid/media/AudioAttributes;" attributes)
    (java-set-field "volumeProvider" "Landroid/media/VolumeProvider;" 0)
    (dex-invoke-virtual this :self "notifyControllers" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-direct :self "lambda$setPlaybackToLocal$2"
          "(Landroid/media/session/MediaController$Callback;)V") this)))
  (:method "setPlaybackToRemote" "(Landroid/media/VolumeProvider;)V" (volume-provider) (:public)
    (when (dex-if-eqz volume-provider)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "volumeProvider may not be null!"))))
    (java-set-field "volumeProvider" "Landroid/media/VolumeProvider;" volume-provider)
    (dex-invoke-virtual this :self "notifyControllers" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-direct :self "lambda$setPlaybackToRemote$3"
          "(Landroid/media/session/MediaController$Callback;)V") this)))
  (:method "setActive" "(Z)V" (active) (:public) (java-set-field "active" "Z" active))
  (:method "isActive" "()Z" () (:public) (java-return (java-field "active" "Z")))
  (:method "sendSessionEvent" "(Ljava/lang/String;Landroid/os/Bundle;)V" (event extras) (:public)
    (when (or (dex-if-eqz event) (dex-if-nez (dex-invoke-virtual event "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "event cannot be null or empty"))))
    (dex-invoke-virtual this :self "notifyControllers" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$sendSessionEvent$4"
          "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaController$Callback;)V") event
        extras)))
  (:method "release" "()V" () (:public)
    (java-set-field "released" "Z" 1)
    (java-set-field "active" "Z" 0)
    (dex-invoke-virtual this :self "notifyControllers" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-virtual "Landroid/media/session/MediaController$Callback;" "onSessionDestroyed" "()V")))
    (let ((%monitor-1 (java-field "controllerCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "controllerCallbacks" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "clear" "()V")
        (dex-monitor-exit %monitor-1))))
  (:method "getSessionToken" "()Landroid/media/session/MediaSession$Token;" () (:public)
    (java-return (java-field "token" "Landroid/media/session/MediaSession$Token;")))
  (:method "getController" "()Landroid/media/session/MediaController;" () (:public)
    (java-return (java-new "Landroid/media/session/MediaController;"
                   "(Landroid/content/Context;Landroid/media/session/MediaSession$Token;)V"
                   (java-field "context" "Landroid/content/Context;")
                   (java-field "token" "Landroid/media/session/MediaSession$Token;"))))
  (:method "setPlaybackState" "(Landroid/media/session/PlaybackState;)V" (state) (:public)
    (java-set-field "state" "Landroid/media/session/PlaybackState;" state)
    (dex-invoke-virtual this :self "notifyControllers" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setPlaybackState$5"
          "(Landroid/media/session/PlaybackState;Landroid/media/session/MediaController$Callback;)V") state)))
  (:method "setMetadata" "(Landroid/media/MediaMetadata;)V" (metadata) (:public)
    (java-set-field "metadata" "Landroid/media/MediaMetadata;" metadata)
    (dex-invoke-virtual this :self "notifyControllers" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setMetadata$6"
          "(Landroid/media/MediaMetadata;Landroid/media/session/MediaController$Callback;)V") metadata)))
  (:method "setQueue" "(Ljava/util/List;)V" (queue) (:public)
    (java-set-field "queue" "Ljava/util/List;"
      (if (dex-if-nez queue) (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V" queue) 0))
    (let ((q (java-field "queue" "Ljava/util/List;")))
      (dex-invoke-virtual this :self "notifyControllers" "(Ljava/util/function/Consumer;)V"
        (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
          (:invoke-static :self "lambda$setQueue$7"
            "(Ljava/util/List;Landroid/media/session/MediaController$Callback;)V") q))))
  (:method "setQueueTitle" "(Ljava/lang/CharSequence;)V" (title) (:public)
    (java-set-field "queueTitle" "Ljava/lang/CharSequence;" title)
    (dex-invoke-virtual this :self "notifyControllers" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setQueueTitle$8"
          "(Ljava/lang/CharSequence;Landroid/media/session/MediaController$Callback;)V") title)))
  (:method "setRatingType" "(I)V" (type) (:public) (java-set-field "ratingType" "I" type))
  (:method "setExtras" "(Landroid/os/Bundle;)V" (extras) (:public)
    (java-set-field "extras" "Landroid/os/Bundle;" extras)
    (dex-invoke-virtual this :self "notifyControllers" "(Ljava/util/function/Consumer;)V"
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setExtras$9"
          "(Landroid/os/Bundle;Landroid/media/session/MediaController$Callback;)V") extras)))
  (:method "getCurrentControllerInfo" "()Landroid/media/session/MediaSessionManager$RemoteUserInfo;" ()
      (:public :final)
    (java-return (java-new "Landroid/media/session/MediaSessionManager$RemoteUserInfo;"
                   "(Ljava/lang/String;II)V"
                   (dex-invoke-virtual this :self "packageName" "()Ljava/lang/String;")
                   (dex-invoke-static "Landroid/os/Process;" "myPid" "()I")
                   (dex-invoke-static "Landroid/os/Process;" "myUid" "()I"))))
  (:method "lambda$dispatch$0" "(Landroid/media/session/MediaSession$Callback;Ljava/util/function/Consumer;)V"
      (cb call) (:private :synthetic)
    (when (dex-if-eq (java-field "callback" "Landroid/media/session/MediaSession$Callback;") cb)
      (dex-invoke-interface call "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V" cb)))
  (:method "lambda$notifyControllers$1"
      "(Ljava/util/function/Consumer;Landroid/media/session/MediaController$Callback;)V" (call cb)
      (:private :static :synthetic)
    (dex-invoke-interface call "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V" cb))
  (:method "lambda$setPlaybackToLocal$2" "(Landroid/media/session/MediaController$Callback;)V" (cb)
      (:private :synthetic)
    (dex-invoke-virtual cb "Landroid/media/session/MediaController$Callback;" "onAudioInfoChanged"
      "(Landroid/media/session/MediaController$PlaybackInfo;)V"
      (dex-invoke-static "Landroid/media/session/MediaController;" "playbackInfo"
        "(Landroid/media/session/MediaSession;)Landroid/media/session/MediaController$PlaybackInfo;" this)))
  (:method "lambda$setPlaybackToRemote$3" "(Landroid/media/session/MediaController$Callback;)V" (cb)
      (:private :synthetic)
    (dex-invoke-virtual cb "Landroid/media/session/MediaController$Callback;" "onAudioInfoChanged"
      "(Landroid/media/session/MediaController$PlaybackInfo;)V"
      (dex-invoke-static "Landroid/media/session/MediaController;" "playbackInfo"
        "(Landroid/media/session/MediaSession;)Landroid/media/session/MediaController$PlaybackInfo;" this)))
  (:method "lambda$sendSessionEvent$4"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/media/session/MediaController$Callback;)V"
      (event extras cb) (:private :static :synthetic)
    (dex-invoke-virtual cb "Landroid/media/session/MediaController$Callback;" "onSessionEvent"
      "(Ljava/lang/String;Landroid/os/Bundle;)V" event extras))
  (:method "lambda$setPlaybackState$5"
      "(Landroid/media/session/PlaybackState;Landroid/media/session/MediaController$Callback;)V" (state cb)
      (:private :static :synthetic)
    (dex-invoke-virtual cb "Landroid/media/session/MediaController$Callback;" "onPlaybackStateChanged"
      "(Landroid/media/session/PlaybackState;)V" state))
  (:method "lambda$setMetadata$6"
      "(Landroid/media/MediaMetadata;Landroid/media/session/MediaController$Callback;)V" (metadata cb)
      (:private :static :synthetic)
    (dex-invoke-virtual cb "Landroid/media/session/MediaController$Callback;" "onMetadataChanged"
      "(Landroid/media/MediaMetadata;)V" metadata))
  (:method "lambda$setQueue$7" "(Ljava/util/List;Landroid/media/session/MediaController$Callback;)V" (q cb)
      (:private :static :synthetic)
    (dex-invoke-virtual cb "Landroid/media/session/MediaController$Callback;" "onQueueChanged"
      "(Ljava/util/List;)V" q))
  (:method "lambda$setQueueTitle$8"
      "(Ljava/lang/CharSequence;Landroid/media/session/MediaController$Callback;)V" (title cb)
      (:private :static :synthetic)
    (dex-invoke-virtual cb "Landroid/media/session/MediaController$Callback;" "onQueueTitleChanged"
      "(Ljava/lang/CharSequence;)V" title))
  (:method "lambda$setExtras$9" "(Landroid/os/Bundle;Landroid/media/session/MediaController$Callback;)V"
      (extras cb) (:private :static :synthetic)
    (dex-invoke-virtual cb "Landroid/media/session/MediaController$Callback;" "onExtrasChanged"
      "(Landroid/os/Bundle;)V" extras)))
(java-class "Landroid/media/session/MediaSession$Token;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static :final)
    :source "android/media/session/MediaSession.java" :outer "Landroid/media/session/MediaSession;")
  (:field "session" "Landroid/media/session/MediaSession;" (:final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/media/session/MediaSession;)V" (session) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "session" "Landroid/media/session/MediaSession;" session))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((t% 0))
      (block method
        (java-return (b2i (and
                            (java-instance t% :self o)
                            (dex-if-eq
                              (dex-iget-object t% :self "session" "Landroid/media/session/MediaSession;")
                              (java-field "session" "Landroid/media/session/MediaSession;"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/lang/System;" "identityHashCode" "(Ljava/lang/Object;)I"
                   (java-field "session" "Landroid/media/session/MediaSession;"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/session/MediaSession$Token$1;" "()V"))))
(java-class "Landroid/media/session/MediaSession$Token$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/session/MediaSession.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/session/MediaSession$Token;" (in) (:public)
    (java-return (dex-check-cast "Landroid/media/session/MediaSession$Token;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/media/session/MediaSession$Token;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/session/MediaSession$Token;" size))))
(java-class "Landroid/media/session/MediaSession$Callback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/media/session/MediaSession.java" :outer "Landroid/media/session/MediaSession;")
  (:field "session" "Landroid/media/session/MediaSession;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onCommand" "(Ljava/lang/String;Landroid/os/Bundle;Landroid/os/ResultReceiver;)V" (command args cb)
      (:public))
  (:method "onMediaButtonEvent" "(Landroid/content/Intent;)Z" (media-button-intent) (:public)
    (when (or
            (dex-if-eqz (java-field "session" "Landroid/media/session/MediaSession;"))
            (not (dex-if-nez (dex-invoke-virtual
                               (dex-sget-object "Landroid/media/session/MediaSession;" "ACTION_MEDIA_BUTTON"
                                 "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                               (dex-invoke-virtual media-button-intent "Landroid/content/Intent;" "getAction"
                                 "()Ljava/lang/String;")))))
      (java-return 0))
    (let ((ke (dex-check-cast "Landroid/view/KeyEvent;"
                (dex-invoke-virtual media-button-intent "Landroid/content/Intent;" "getParcelableExtra"
                  "(Ljava/lang/String;)Landroid/os/Parcelable;"
                  (dex-sget-object "Landroid/media/session/MediaSession;" "EXTRA_KEY_EVENT"
                    "Ljava/lang/String;")))))
      (when (or
              (dex-if-eqz ke)
              (dex-if-ne (dex-invoke-virtual ke "Landroid/view/KeyEvent;" "getAction" "()I")
                (dex-sget "Landroid/view/KeyEvent;" "ACTION_DOWN" "I")))
        (java-return 0))
      (let ((state (dex-iget-object (java-field "session" "Landroid/media/session/MediaSession;")
                     "Landroid/media/session/MediaSession;" "state" "Landroid/media/session/PlaybackState;")))
        (let ((actions (if (dex-if-nez state)
                         (dex-invoke-virtual state "Landroid/media/session/PlaybackState;" "getActions" "()J")
                         (dex-int-to-long 0))))
          (block break-1
            (let ((%switch-2 (dex-invoke-virtual ke "Landroid/view/KeyEvent;" "getKeyCode" "()I")))
              (tagbody
                (dex-sparse-switch %switch-2 ((126) case-3) ((127) case-4) ((87) case-5) ((88) case-6)
                  ((86) case-7) ((90) case-8) ((89) case-9) ((85 79) case-10) (:default case-11))
                case-3
                (when (dex-if-nez (dex-cmp-long
                                    (dex-and-long actions (dex-sget-wide
                                                            "Landroid/media/session/PlaybackState;"
                                                            "ACTION_PLAY" "J")) (dex-int-to-long 0)))
                  (dex-invoke-virtual this :self "onPlay" "()V"))
                (return-from break-1)
                case-4
                (when (dex-if-nez (dex-cmp-long
                                    (dex-and-long actions (dex-sget-wide
                                                            "Landroid/media/session/PlaybackState;"
                                                            "ACTION_PAUSE" "J")) (dex-int-to-long 0)))
                  (dex-invoke-virtual this :self "onPause" "()V"))
                (return-from break-1)
                case-5
                (when (dex-if-nez (dex-cmp-long
                                    (dex-and-long actions (dex-sget-wide
                                                            "Landroid/media/session/PlaybackState;"
                                                            "ACTION_SKIP_TO_NEXT" "J")) (dex-int-to-long 0)))
                  (dex-invoke-virtual this :self "onSkipToNext" "()V"))
                (return-from break-1)
                case-6
                (when (dex-if-nez (dex-cmp-long
                                    (dex-and-long actions (dex-sget-wide
                                                            "Landroid/media/session/PlaybackState;"
                                                            "ACTION_SKIP_TO_PREVIOUS" "J"))
                                    (dex-int-to-long 0)))
                  (dex-invoke-virtual this :self "onSkipToPrevious" "()V"))
                (return-from break-1)
                case-7
                (when (dex-if-nez (dex-cmp-long
                                    (dex-and-long actions (dex-sget-wide
                                                            "Landroid/media/session/PlaybackState;"
                                                            "ACTION_STOP" "J")) (dex-int-to-long 0)))
                  (dex-invoke-virtual this :self "onStop" "()V"))
                (return-from break-1)
                case-8
                (when (dex-if-nez (dex-cmp-long
                                    (dex-and-long actions (dex-sget-wide
                                                            "Landroid/media/session/PlaybackState;"
                                                            "ACTION_FAST_FORWARD" "J")) (dex-int-to-long 0)))
                  (dex-invoke-virtual this :self "onFastForward" "()V"))
                (return-from break-1)
                case-9
                (when (dex-if-nez (dex-cmp-long
                                    (dex-and-long actions (dex-sget-wide
                                                            "Landroid/media/session/PlaybackState;"
                                                            "ACTION_REWIND" "J")) (dex-int-to-long 0)))
                  (dex-invoke-virtual this :self "onRewind" "()V"))
                (return-from break-1)
                case-10
                (let ((playing (b2i (and
                                      (dex-if-nez state)
                                      (dex-if-eq
                                        (dex-invoke-virtual state "Landroid/media/session/PlaybackState;"
                                          "getState" "()I") (dex-sget "Landroid/media/session/PlaybackState;"
                                                              "STATE_PLAYING" "I"))))))
                  (let ((can-play (b2i (dex-if-nez (dex-cmp-long
                                                     (dex-and-long actions (dex-or-long
                                                                             (dex-sget-wide
                                                                               "Landroid/media/session/PlaybackState;"
                                                                               "ACTION_PLAY_PAUSE" "J")
                                                                             (dex-sget-wide
                                                                               "Landroid/media/session/PlaybackState;"
                                                                               "ACTION_PLAY" "J")))
                                                     (dex-int-to-long 0))))))
                    (let ((can-pause (b2i (dex-if-nez (dex-cmp-long
                                                        (dex-and-long actions (dex-or-long
                                                                                (dex-sget-wide
                                                                                  "Landroid/media/session/PlaybackState;"
                                                                                  "ACTION_PLAY_PAUSE" "J")
                                                                                (dex-sget-wide
                                                                                  "Landroid/media/session/PlaybackState;"
                                                                                  "ACTION_PAUSE" "J")))
                                                        (dex-int-to-long 0))))))
                      (if (and (dex-if-nez playing) (dex-if-nez can-pause))
                        (dex-invoke-virtual this :self "onPause" "()V")
                        (when (and (not (dex-if-nez playing)) (dex-if-nez can-play))
                          (dex-invoke-virtual this :self "onPlay" "()V"))))))
                (return-from break-1)
                case-11
                (java-return 0)
                (return-from break-1))))
          (java-return 1)))))
  (:method "onPrepare" "()V" () (:public))
  (:method "onPrepareFromMediaId" "(Ljava/lang/String;Landroid/os/Bundle;)V" (media-id extras) (:public))
  (:method "onPrepareFromSearch" "(Ljava/lang/String;Landroid/os/Bundle;)V" (query extras) (:public))
  (:method "onPrepareFromUri" "(Landroid/net/Uri;Landroid/os/Bundle;)V" (uri extras) (:public))
  (:method "onPlay" "()V" () (:public))
  (:method "onPlayFromSearch" "(Ljava/lang/String;Landroid/os/Bundle;)V" (query extras) (:public))
  (:method "onPlayFromMediaId" "(Ljava/lang/String;Landroid/os/Bundle;)V" (media-id extras) (:public))
  (:method "onPlayFromUri" "(Landroid/net/Uri;Landroid/os/Bundle;)V" (uri extras) (:public))
  (:method "onSkipToQueueItem" "(J)V" (id) (:public))
  (:method "onPause" "()V" () (:public))
  (:method "onSkipToNext" "()V" () (:public))
  (:method "onSkipToPrevious" "()V" () (:public))
  (:method "onFastForward" "()V" () (:public))
  (:method "onRewind" "()V" () (:public))
  (:method "onStop" "()V" () (:public))
  (:method "onSeekTo" "(J)V" (pos) (:public))
  (:method "onSetRating" "(Landroid/media/Rating;)V" (rating) (:public))
  (:method "onSetPlaybackSpeed" "(F)V" (speed) (:public))
  (:method "onCustomAction" "(Ljava/lang/String;Landroid/os/Bundle;)V" (action extras) (:public)))
(java-class "Landroid/media/session/MediaSession$QueueItem;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static :final)
    :source "android/media/session/MediaSession.java" :outer "Landroid/media/session/MediaSession;")
  (:field "UNKNOWN_ID" "I" (:public :static :final) -1)
  (:field "description" "Landroid/media/MediaDescription;" (:private :final))
  (:field "id" "J" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/media/MediaDescription;J)V" (description id) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz description)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Description cannot be null."))))
    (when (dex-if-eqz (dex-cmp-long id (dex-int-to-long (dex-sget :self "UNKNOWN_ID" "I"))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Id cannot be QueueItem.UNKNOWN_ID"))))
    (java-set-field "description" "Landroid/media/MediaDescription;" description)
    (java-set-field "id" "J" id))
  (:method "getDescription" "()Landroid/media/MediaDescription;" () (:public)
    (java-return (java-field "description" "Landroid/media/MediaDescription;")))
  (:method "getQueueId" "()J" () (:public) (java-return (java-field "id" "J")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((q 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance q :self o)
                              (dex-if-eqz (dex-cmp-long (dex-iget-wide q :self "id" "J") (java-field "id" "J"))))
                            (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                          "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                          (dex-iget-object q :self "description"
                                            "Landroid/media/MediaDescription;")
                                          (java-field "description" "Landroid/media/MediaDescription;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/lang/Long;" "hashCode" "(J)I" (java-field "id" "J"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "MediaSession.QueueItem {Description="
                   ("Ljava/lang/Object;" (java-field "description" "Landroid/media/MediaDescription;"))
                   ", Id=" ("J" (java-field "id" "J")) " }")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual (java-field "description" "Landroid/media/MediaDescription;")
      "Landroid/media/MediaDescription;" "writeToParcel" "(Landroid/os/Parcel;I)V" dest flags)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeLong" "(J)V" (java-field "id" "J")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/session/MediaSession$QueueItem$1;" "()V"))))
(java-class "Landroid/media/session/MediaSession$QueueItem$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/session/MediaSession.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/session/MediaSession$QueueItem;" (in)
      (:public)
    (java-return (java-new "Landroid/media/session/MediaSession$QueueItem;"
                   "(Landroid/media/MediaDescription;J)V"
                   (dex-check-cast "Landroid/media/MediaDescription;"
                     (dex-invoke-interface
                       (dex-sget-object "Landroid/media/MediaDescription;" "CREATOR"
                         "Landroid/os/Parcelable$Creator;") "Landroid/os/Parcelable$Creator;"
                       "createFromParcel" "(Landroid/os/Parcel;)Ljava/lang/Object;" in))
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readLong" "()J"))))
  (:method "newArray" "(I)[Landroid/media/session/MediaSession$QueueItem;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/session/MediaSession$QueueItem;" size))))
(java-class "Landroid/media/session/MediaSessionManager;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "android/media/session/MediaSessionManager.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isTrustedForMediaControl" "(Landroid/media/session/MediaSessionManager$RemoteUserInfo;)Z"
      (user-info) (:public)
    (when (dex-if-eqz user-info)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "userInfo may not be null"))))
    (java-return (b2i (dex-if-eq
                        (dex-invoke-virtual user-info
                          "Landroid/media/session/MediaSessionManager$RemoteUserInfo;" "getUid" "()I")
                        (dex-invoke-static "Landroid/os/Process;" "myUid" "()I"))))))
(java-class "Landroid/media/session/MediaSessionManager$RemoteUserInfo;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/media/session/MediaSessionManager.java"
    :outer "Landroid/media/session/MediaSessionManager;")
  (:field "packageName" "Ljava/lang/String;" (:private :final))
  (:field "pid" "I" (:private :final))
  (:field "uid" "I" (:private :final))
  (:method "<init>" "(Ljava/lang/String;II)V" (package-name pid uid) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz package-name)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "packageName shouldn't be null"))))
    (when (dex-if-nez (dex-invoke-virtual package-name "Ljava/lang/String;" "isEmpty" "()Z"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "packageName shouldn't be empty"))))
    (java-set-field "packageName" "Ljava/lang/String;" package-name)
    (java-set-field "pid" "I" pid)
    (java-set-field "uid" "I" uid))
  (:method "getPackageName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "packageName" "Ljava/lang/String;")))
  (:method "getPid" "()I" () (:public) (java-return (java-field "pid" "I")))
  (:method "getUid" "()I" () (:public) (java-return (java-field "uid" "I")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((r 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (java-instance r :self o)
                                (dex-if-nez (dex-invoke-virtual
                                              (java-field "packageName" "Ljava/lang/String;")
                                              "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                              (dex-iget-object r :self "packageName" "Ljava/lang/String;"))))
                              (dex-if-eq (java-field "pid" "I") (dex-iget r :self "pid" "I")))
                            (dex-if-eq (java-field "uid" "I") (dex-iget r :self "uid" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hash" "([Ljava/lang/Object;)I"
                   (java-array "[Ljava/lang/Object;" (java-field "packageName" "Ljava/lang/String;")
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "pid" "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "uid" "I")))))))
(java-class "Landroid/media/session/PlaybackState;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/media/session/PlaybackState.java")
  (:field "ACTION_STOP" "J" (:public :static :final) 1)
  (:field "ACTION_PAUSE" "J" (:public :static :final) 2)
  (:field "ACTION_PLAY" "J" (:public :static :final) 4)
  (:field "ACTION_REWIND" "J" (:public :static :final) 8)
  (:field "ACTION_SKIP_TO_PREVIOUS" "J" (:public :static :final) 16)
  (:field "ACTION_SKIP_TO_NEXT" "J" (:public :static :final) 32)
  (:field "ACTION_FAST_FORWARD" "J" (:public :static :final) 64)
  (:field "ACTION_SET_RATING" "J" (:public :static :final) 128)
  (:field "ACTION_SEEK_TO" "J" (:public :static :final) 256)
  (:field "ACTION_PLAY_PAUSE" "J" (:public :static :final) 512)
  (:field "ACTION_PLAY_FROM_MEDIA_ID" "J" (:public :static :final) 1024)
  (:field "ACTION_PLAY_FROM_SEARCH" "J" (:public :static :final) 2048)
  (:field "ACTION_SKIP_TO_QUEUE_ITEM" "J" (:public :static :final) 4096)
  (:field "ACTION_PLAY_FROM_URI" "J" (:public :static :final) 8192)
  (:field "ACTION_PREPARE" "J" (:public :static :final) 16384)
  (:field "ACTION_PREPARE_FROM_MEDIA_ID" "J" (:public :static :final) 32768)
  (:field "ACTION_PREPARE_FROM_SEARCH" "J" (:public :static :final) 65536)
  (:field "ACTION_PREPARE_FROM_URI" "J" (:public :static :final) 131072)
  (:field "ACTION_SET_PLAYBACK_SPEED" "J" (:public :static :final) 4194304)
  (:field "STATE_NONE" "I" (:public :static :final) 0)
  (:field "STATE_STOPPED" "I" (:public :static :final) 1)
  (:field "STATE_PAUSED" "I" (:public :static :final) 2)
  (:field "STATE_PLAYING" "I" (:public :static :final) 3)
  (:field "STATE_FAST_FORWARDING" "I" (:public :static :final) 4)
  (:field "STATE_REWINDING" "I" (:public :static :final) 5)
  (:field "STATE_BUFFERING" "I" (:public :static :final) 6)
  (:field "STATE_ERROR" "I" (:public :static :final) 7)
  (:field "STATE_CONNECTING" "I" (:public :static :final) 8)
  (:field "STATE_SKIPPING_TO_PREVIOUS" "I" (:public :static :final) 9)
  (:field "STATE_SKIPPING_TO_NEXT" "I" (:public :static :final) 10)
  (:field "STATE_SKIPPING_TO_QUEUE_ITEM" "I" (:public :static :final) 11)
  (:field "PLAYBACK_POSITION_UNKNOWN" "J" (:public :static :final) -1)
  (:field "state" "I" (:private :final))
  (:field "position" "J" (:private :final))
  (:field "bufferedPosition" "J" (:private :final))
  (:field "actions" "J" (:private :final))
  (:field "updateTime" "J" (:private :final))
  (:field "activeItemId" "J" (:private :final))
  (:field "speed" "F" (:private :final))
  (:field "customActions" "Ljava/util/ArrayList;" (:private :final))
  (:field "errorMessage" "Ljava/lang/CharSequence;" (:private :final))
  (:field "extras" "Landroid/os/Bundle;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(IJJFJJLjava/util/List;JLjava/lang/CharSequence;Landroid/os/Bundle;)V"
      (state position update-time speed buffered-position actions custom-actions active-item-id error extras)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "state" "I" state)
    (java-set-field "position" "J" position)
    (java-set-field "updateTime" "J" update-time)
    (java-set-field "speed" "F" speed)
    (java-set-field "bufferedPosition" "J" buffered-position)
    (java-set-field "actions" "J" actions)
    (java-set-field "customActions" "Ljava/util/ArrayList;"
      (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V" custom-actions))
    (java-set-field "activeItemId" "J" active-item-id)
    (java-set-field "errorMessage" "Ljava/lang/CharSequence;" error)
    (java-set-field "extras" "Landroid/os/Bundle;" extras))
  (:method "getState" "()I" () (:public) (java-return (java-field "state" "I")))
  (:method "getPosition" "()J" () (:public) (java-return (java-field "position" "J")))
  (:method "getBufferedPosition" "()J" () (:public) (java-return (java-field "bufferedPosition" "J")))
  (:method "getPlaybackSpeed" "()F" () (:public) (java-return (java-field "speed" "F")))
  (:method "getActions" "()J" () (:public) (java-return (java-field "actions" "J")))
  (:method "getCustomActions" "()Ljava/util/List;" () (:public)
    (java-return (java-field "customActions" "Ljava/util/ArrayList;")))
  (:method "getErrorMessage" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "errorMessage" "Ljava/lang/CharSequence;")))
  (:method "getLastPositionUpdateTime" "()J" () (:public) (java-return (java-field "updateTime" "J")))
  (:method "getActiveQueueItemId" "()J" () (:public) (java-return (java-field "activeItemId" "J")))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "isActive" "()Z" () (:public)
    (java-return (block switch-1
                   (let ((%switch-2 (java-field "state" "I")))
                     (tagbody
                       (dex-sparse-switch %switch-2 ((4 5 9 10 11 6 8 3) case-3) (:default case-4))
                       case-3
                       (return-from switch-1 1)
                       case-4
                       (return-from switch-1 0))))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "PlaybackState {state=" ("I" (java-field "state" "I")) ", position="
                   ("J" (java-field "position" "J")) ", speed=" ("F" (java-field "speed" "F")) "}")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/session/PlaybackState$1;" "()V"))))
(java-class "Landroid/media/session/PlaybackState$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/session/PlaybackState.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/session/PlaybackState;" (in) (:public)
    (java-return (dex-check-cast "Landroid/media/session/PlaybackState;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/media/session/PlaybackState;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/session/PlaybackState;" size))))
(java-class "Landroid/media/session/PlaybackState$CustomAction;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static :final)
    :source "android/media/session/PlaybackState.java" :outer "Landroid/media/session/PlaybackState;")
  (:field "action" "Ljava/lang/String;" (:private :final))
  (:field "name" "Ljava/lang/CharSequence;" (:private :final))
  (:field "icon" "I" (:private :final))
  (:field "extras" "Landroid/os/Bundle;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/CharSequence;ILandroid/os/Bundle;)V"
      (action name icon extras) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "action" "Ljava/lang/String;" action)
    (java-set-field "name" "Ljava/lang/CharSequence;" name)
    (java-set-field "icon" "I" icon)
    (java-set-field "extras" "Landroid/os/Bundle;" extras))
  (:method "getAction" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "action" "Ljava/lang/String;")))
  (:method "getName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "name" "Ljava/lang/CharSequence;")))
  (:method "getIcon" "()I" () (:public) (java-return (java-field "icon" "I")))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/media/session/PlaybackState$CustomAction$1;" "()V"))))
(java-class "Landroid/media/session/PlaybackState$CustomAction$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/media/session/PlaybackState.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/media/session/PlaybackState$CustomAction;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/media/session/PlaybackState$CustomAction;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/media/session/PlaybackState$CustomAction;" (size) (:public)
    (java-return (dex-new-array "[Landroid/media/session/PlaybackState$CustomAction;" size))))
(java-class "Landroid/media/session/PlaybackState$CustomAction$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/media/session/PlaybackState.java"
    :outer "Landroid/media/session/PlaybackState$CustomAction;")
  (:field "action" "Ljava/lang/String;" (:private :final))
  (:field "name" "Ljava/lang/CharSequence;" (:private :final))
  (:field "icon" "I" (:private :final))
  (:field "extras" "Landroid/os/Bundle;" (:private))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/CharSequence;I)V" (action name icon) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (or
            (dex-if-eqz action)
            (dex-if-nez (dex-invoke-virtual action "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "You must specify an action to build a CustomAction."))))
    (when (or
            (dex-if-eqz name)
            (dex-if-eqz (dex-invoke-interface name "Ljava/lang/CharSequence;" "length" "()I")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "You must specify a name to build a CustomAction."))))
    (when (dex-if-eqz icon)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "You must specify an icon resource id to build a CustomAction."))))
    (java-set-field "action" "Ljava/lang/String;" action)
    (java-set-field "name" "Ljava/lang/CharSequence;" name)
    (java-set-field "icon" "I" icon))
  (:method "setExtras" "(Landroid/os/Bundle;)Landroid/media/session/PlaybackState$CustomAction$Builder;"
      (extras) (:public)
    (java-set-field "extras" "Landroid/os/Bundle;" extras)
    (java-return this))
  (:method "build" "()Landroid/media/session/PlaybackState$CustomAction;" () (:public)
    (java-return (java-new "Landroid/media/session/PlaybackState$CustomAction;"
                   "(Ljava/lang/String;Ljava/lang/CharSequence;ILandroid/os/Bundle;)V"
                   (java-field "action" "Ljava/lang/String;") (java-field "name" "Ljava/lang/CharSequence;")
                   (java-field "icon" "I") (java-field "extras" "Landroid/os/Bundle;")))))
(java-class "Landroid/media/session/PlaybackState$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/media/session/PlaybackState.java" :outer "Landroid/media/session/PlaybackState;")
  (:field "customActions" "Ljava/util/ArrayList;" (:private :final))
  (:field "state" "I" (:private))
  (:field "position" "J" (:private))
  (:field "bufferedPosition" "J" (:private))
  (:field "actions" "J" (:private))
  (:field "updateTime" "J" (:private))
  (:field "activeItemId" "J" (:private))
  (:field "speed" "F" (:private))
  (:field "errorMessage" "Ljava/lang/CharSequence;" (:private))
  (:field "extras" "Landroid/os/Bundle;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "customActions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "activeItemId" "J"
      (dex-int-to-long (dex-sget "Landroid/media/session/MediaSession$QueueItem;" "UNKNOWN_ID" "I"))))
  (:method "<init>" "(Landroid/media/session/PlaybackState;)V" (from) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "customActions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "activeItemId" "J"
      (dex-int-to-long (dex-sget "Landroid/media/session/MediaSession$QueueItem;" "UNKNOWN_ID" "I")))
    (java-set-field "state" "I" (dex-iget from "Landroid/media/session/PlaybackState;" "state" "I"))
    (java-set-field "position" "J" (dex-iget-wide from "Landroid/media/session/PlaybackState;" "position" "J"))
    (java-set-field "bufferedPosition" "J"
      (dex-iget-wide from "Landroid/media/session/PlaybackState;" "bufferedPosition" "J"))
    (java-set-field "speed" "F" (dex-iget from "Landroid/media/session/PlaybackState;" "speed" "F"))
    (java-set-field "actions" "J" (dex-iget-wide from "Landroid/media/session/PlaybackState;" "actions" "J"))
    (dex-invoke-virtual (java-field "customActions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "addAll"
      "(Ljava/util/Collection;)Z"
      (dex-iget-object from "Landroid/media/session/PlaybackState;" "customActions" "Ljava/util/ArrayList;"))
    (java-set-field "errorMessage" "Ljava/lang/CharSequence;"
      (dex-iget-object from "Landroid/media/session/PlaybackState;" "errorMessage" "Ljava/lang/CharSequence;"))
    (java-set-field "updateTime" "J"
      (dex-iget-wide from "Landroid/media/session/PlaybackState;" "updateTime" "J"))
    (java-set-field "activeItemId" "J"
      (dex-iget-wide from "Landroid/media/session/PlaybackState;" "activeItemId" "J"))
    (java-set-field "extras" "Landroid/os/Bundle;"
      (dex-iget-object from "Landroid/media/session/PlaybackState;" "extras" "Landroid/os/Bundle;")))
  (:method "setState" "(IJFJ)Landroid/media/session/PlaybackState$Builder;"
      (state position playback-speed update-time) (:public)
    (java-set-field "state" "I" state)
    (java-set-field "position" "J" position)
    (java-set-field "speed" "F" playback-speed)
    (java-set-field "updateTime" "J" update-time)
    (java-return this))
  (:method "setState" "(IJF)Landroid/media/session/PlaybackState$Builder;" (state position playback-speed)
      (:public)
    (java-return (dex-invoke-virtual this :self "setState"
                   "(IJFJ)Landroid/media/session/PlaybackState$Builder;" state position playback-speed
                   (dex-invoke-static "Landroid/os/SystemClock;" "elapsedRealtime" "()J"))))
  (:method "setActions" "(J)Landroid/media/session/PlaybackState$Builder;" (actions) (:public)
    (java-set-field "actions" "J" actions)
    (java-return this))
  (:method "addCustomAction"
      "(Ljava/lang/String;Ljava/lang/String;I)Landroid/media/session/PlaybackState$Builder;"
      (action name icon) (:public)
    (java-return (dex-invoke-virtual this :self "addCustomAction"
                   "(Landroid/media/session/PlaybackState$CustomAction;)Landroid/media/session/PlaybackState$Builder;"
                   (java-new "Landroid/media/session/PlaybackState$CustomAction;"
                     "(Ljava/lang/String;Ljava/lang/CharSequence;ILandroid/os/Bundle;)V" action name icon 0))))
  (:method "addCustomAction"
      "(Landroid/media/session/PlaybackState$CustomAction;)Landroid/media/session/PlaybackState$Builder;"
      (custom-action) (:public)
    (when (dex-if-eqz custom-action)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "You may not add a null CustomAction to PlaybackState."))))
    (dex-invoke-virtual (java-field "customActions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" custom-action)
    (java-return this))
  (:method "setBufferedPosition" "(J)Landroid/media/session/PlaybackState$Builder;" (buffered-position)
      (:public)
    (java-set-field "bufferedPosition" "J" buffered-position)
    (java-return this))
  (:method "setActiveQueueItemId" "(J)Landroid/media/session/PlaybackState$Builder;" (id) (:public)
    (java-set-field "activeItemId" "J" id)
    (java-return this))
  (:method "setErrorMessage" "(Ljava/lang/CharSequence;)Landroid/media/session/PlaybackState$Builder;" (error)
      (:public)
    (java-set-field "errorMessage" "Ljava/lang/CharSequence;" error)
    (java-return this))
  (:method "setExtras" "(Landroid/os/Bundle;)Landroid/media/session/PlaybackState$Builder;" (extras) (:public)
    (java-set-field "extras" "Landroid/os/Bundle;" extras)
    (java-return this))
  (:method "build" "()Landroid/media/session/PlaybackState;" () (:public)
    (java-return (java-new "Landroid/media/session/PlaybackState;"
                   "(IJJFJJLjava/util/List;JLjava/lang/CharSequence;Landroid/os/Bundle;)V"
                   (java-field "state" "I") (java-field "position" "J") (java-field "updateTime" "J")
                   (java-field "speed" "F") (java-field "bufferedPosition" "J") (java-field "actions" "J")
                   (java-field "customActions" "Ljava/util/ArrayList;") (java-field "activeItemId" "J")
                   (java-field "errorMessage" "Ljava/lang/CharSequence;")
                   (java-field "extras" "Landroid/os/Bundle;")))))
(java-class "Landroid/media/tv/TvInputManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/media/tv/TvInputManager.java")
  (:field "INPUT_STATE_CONNECTED" "I" (:public :static :final) 0)
  (:field "INPUT_STATE_CONNECTED_STANDBY" "I" (:public :static :final) 1)
  (:field "INPUT_STATE_DISCONNECTED" "I" (:public :static :final) 2)
  (:field "ACTION_SETUP_INPUTS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.tv.action.SETUP_INPUTS"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInputState" "(Ljava/lang/String;)I" (input-id) (:public)
    (java-return (dex-sget :self "INPUT_STATE_DISCONNECTED" "I")))
  (:method "isParentalControlsEnabled" "()Z" () (:public) (java-return 0)))
