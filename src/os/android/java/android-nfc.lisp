;;;; android-nfc.lisp - Java classes of android-nfc, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/nfc/NfcAdapter;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/nfc/NfcAdapter.java")
  (:field "ACTION_NDEF_DISCOVERED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.nfc.action.NDEF_DISCOVERED"))
  (:field "ACTION_TECH_DISCOVERED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.nfc.action.TECH_DISCOVERED"))
  (:field "ACTION_TAG_DISCOVERED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.nfc.action.TAG_DISCOVERED"))
  (:field "ACTION_ADAPTER_STATE_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.nfc.action.ADAPTER_STATE_CHANGED"))
  (:field "EXTRA_TAG" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.nfc.extra.TAG"))
  (:field "EXTRA_NDEF_MESSAGES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.nfc.extra.NDEF_MESSAGES"))
  (:field "EXTRA_ID" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.nfc.extra.ID"))
  (:field "EXTRA_ADAPTER_STATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.nfc.extra.ADAPTER_STATE"))
  (:field "STATE_OFF" "I" (:public :static :final) 1)
  (:field "STATE_TURNING_ON" "I" (:public :static :final) 2)
  (:field "STATE_ON" "I" (:public :static :final) 3)
  (:field "STATE_TURNING_OFF" "I" (:public :static :final) 4)
  (:field "FLAG_READER_NFC_A" "I" (:public :static :final) 1)
  (:field "FLAG_READER_NFC_B" "I" (:public :static :final) 2)
  (:field "FLAG_READER_NFC_F" "I" (:public :static :final) 4)
  (:field "FLAG_READER_NFC_V" "I" (:public :static :final) 8)
  (:field "FLAG_READER_NFC_BARCODE" "I" (:public :static :final) 16)
  (:field "FLAG_READER_SKIP_NDEF_CHECK" "I" (:public :static :final) 128)
  (:field "FLAG_READER_NO_PLATFORM_SOUNDS" "I" (:public :static :final) 256)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getDefaultAdapter" "(Landroid/content/Context;)Landroid/nfc/NfcAdapter;" (context)
      (:public :static)
    (java-return 0))
  (:method "isEnabled" "()Z" () (:public) (java-return 0))
  (:method "enableForegroundDispatch"
      "(Landroid/app/Activity;Landroid/app/PendingIntent;[Landroid/content/IntentFilter;[[Ljava/lang/String;)V"
      (activity intent filters tech-lists) (:public))
  (:method "disableForegroundDispatch" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "enableReaderMode"
      "(Landroid/app/Activity;Landroid/nfc/NfcAdapter$ReaderCallback;ILandroid/os/Bundle;)V"
      (activity callback flags extras) (:public))
  (:method "disableReaderMode" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "ignore" "(Landroid/nfc/Tag;ILandroid/nfc/NfcAdapter$OnTagRemovedListener;Landroid/os/Handler;)Z"
      (tag debounce-ms tag-removed-listener handler) (:public)
    (java-return 0)))
(java-class "Landroid/nfc/NfcAdapter$ReaderCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/nfc/NfcAdapter.java" :outer "Landroid/nfc/NfcAdapter;")
  (:method "onTagDiscovered" "(Landroid/nfc/Tag;)V" (tag) (:public :abstract)))
(java-class "Landroid/nfc/NfcAdapter$OnTagRemovedListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/nfc/NfcAdapter.java" :outer "Landroid/nfc/NfcAdapter;")
  (:method "onTagRemoved" "()V" () (:public :abstract)))
(java-class "Landroid/nfc/NfcManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/nfc/NfcManager.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getDefaultAdapter" "()Landroid/nfc/NfcAdapter;" () (:public) (java-return 0)))
(java-class "Landroid/nfc/Tag;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/nfc/Tag.java")
  (:field "id" "[B" (:private :final))
  (:field "techList" "[Ljava/lang/String;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "([B[Ljava/lang/String;)V" (id tech-list) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "id" "[B" id)
    (java-set-field "techList" "[Ljava/lang/String;" tech-list))
  (:method "getId" "()[B" () (:public)
    (java-return (dex-check-cast "[B" (dex-invoke-virtual (java-field "id" "[B") "[B" "clone"
                                        "()Ljava/lang/Object;"))))
  (:method "getTechList" "()[Ljava/lang/String;" () (:public)
    (java-return (dex-check-cast "[Ljava/lang/String;"
                   (dex-invoke-virtual (java-field "techList" "[Ljava/lang/String;") "[Ljava/lang/String;"
                     "clone" "()Ljava/lang/Object;"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;" (java-new "Landroid/nfc/Tag$1;" "()V"))))
(java-class "Landroid/nfc/Tag$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;") :source "android/nfc/Tag.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/nfc/Tag;" (in) (:public)
    (java-return (dex-check-cast "Landroid/nfc/Tag;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/nfc/Tag;" (size) (:public)
    (java-return (dex-new-array "[Landroid/nfc/Tag;" size))))
(java-class "Landroid/nfc/tech/NfcA;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/io/Closeable;") :access (:public :final)
    :source "android/nfc/tech/NfcA.java")
  (:field "tag" "Landroid/nfc/Tag;" (:private :final))
  (:field "connected" "Z" (:private))
  (:method "<init>" "(Landroid/nfc/Tag;)V" (tag) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "tag" "Landroid/nfc/Tag;" tag))
  (:method "get" "(Landroid/nfc/Tag;)Landroid/nfc/tech/NfcA;" (tag) (:public :static)
    (when (dex-if-eqz tag) (java-return 0))
    (java-for-each (t% "[Ljava/lang/String;"
                     (dex-invoke-virtual tag "Landroid/nfc/Tag;" "getTechList" "()[Ljava/lang/String;"))
      (when (dex-if-nez (dex-invoke-virtual
                          (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                            "()Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" t%))
        (java-return (java-new :self "(Landroid/nfc/Tag;)V" tag))))
    (java-return 0))
  (:method "getTag" "()Landroid/nfc/Tag;" () (:public) (java-return (java-field "tag" "Landroid/nfc/Tag;")))
  (:method "connect" "()V" () (:public)
    (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                 (dex-const-string "NFC is not available"))))
  (:method "isConnected" "()Z" () (:public) (java-return (java-field "connected" "Z")))
  (:method "close" "()V" () (:public) (java-set-field "connected" "Z" 0))
  (:method "getMaxTransceiveLength" "()I" () (:public) (java-return 253))
  (:method "transceive" "([B)[B" (data) (:public)
    (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Tag is not connected"))))
  (:method "getAtqa" "()[B" () (:public) (java-return (dex-new-array "[B" 2)))
  (:method "getSak" "()S" () (:public) (java-return 0))
  (:method "setTimeout" "(I)V" (timeout) (:public))
  (:method "getTimeout" "()I" () (:public) (java-return 0)))
