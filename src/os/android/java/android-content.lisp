;;;; android-content.lisp - Java classes of android-content, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/content/ActivityNotFoundException;"
  (:super "Ljava/lang/RuntimeException;" :access (:public)
    :source "android/content/ActivityNotFoundException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "(Ljava/lang/String;)V" name)))
(java-class "Landroid/content/AttributionSource;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/content/AttributionSource.java")
  (:field "uid" "I" (:private :final))
  (:field "packageName" "Ljava/lang/String;" (:private :final))
  (:field "attributionTag" "Ljava/lang/String;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(ILjava/lang/String;Ljava/lang/String;)V" (uid package-name attribution-tag)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "uid" "I" uid)
    (java-set-field "packageName" "Ljava/lang/String;" package-name)
    (java-set-field "attributionTag" "Ljava/lang/String;" attribution-tag))
  (:method "getUid" "()I" () (:public) (java-return (java-field "uid" "I")))
  (:method "getPid" "()I" () (:public) (java-return (dex-invoke-static "Landroid/os/Process;" "myPid" "()I")))
  (:method "getPackageName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "packageName" "Ljava/lang/String;")))
  (:method "getAttributionTag" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "attributionTag" "Ljava/lang/String;")))
  (:method "getNext" "()Landroid/content/AttributionSource;" () (:public) (java-return 0))
  (:method "isTrusted" "(Landroid/content/Context;)Z" (context) (:public) (java-return 1))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (java-instance a :self o)
                                (dex-if-eq (dex-iget a :self "uid" "I") (java-field "uid" "I")))
                              (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                            "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                            (dex-iget-object a :self "packageName" "Ljava/lang/String;")
                                            (java-field "packageName" "Ljava/lang/String;"))))
                            (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                          "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                          (dex-iget-object a :self "attributionTag" "Ljava/lang/String;")
                                          (java-field "attributionTag" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hash" "([Ljava/lang/Object;)I"
                   (java-array "[Ljava/lang/Object;"
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "uid" "I")) (java-field "packageName" "Ljava/lang/String;")
                     (java-field "attributionTag" "Ljava/lang/String;")))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "uid" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "packageName" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "attributionTag" "Ljava/lang/String;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/content/AttributionSource$1;" "()V"))))
(java-class "Landroid/content/AttributionSource$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/content/AttributionSource.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/content/AttributionSource;" (in) (:public)
    (java-return (java-new "Landroid/content/AttributionSource;" "(ILjava/lang/String;Ljava/lang/String;)V"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;"))))
  (:method "newArray" "(I)[Landroid/content/AttributionSource;" (size) (:public)
    (java-return (dex-new-array "[Landroid/content/AttributionSource;" size))))
(java-class "Landroid/content/AttributionSource$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/content/AttributionSource.java" :outer "Landroid/content/AttributionSource;")
  (:field "uid" "I" (:private :final))
  (:field "packageName" "Ljava/lang/String;" (:private))
  (:field "attributionTag" "Ljava/lang/String;" (:private))
  (:method "<init>" "(I)V" (uid) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "uid" "I" uid))
  (:method "<init>" "(Landroid/content/AttributionSource;)V" (current) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "uid" "I" (dex-iget current "Landroid/content/AttributionSource;" "uid" "I"))
    (java-set-field "packageName" "Ljava/lang/String;"
      (dex-iget-object current "Landroid/content/AttributionSource;" "packageName" "Ljava/lang/String;"))
    (java-set-field "attributionTag" "Ljava/lang/String;"
      (dex-iget-object current "Landroid/content/AttributionSource;" "attributionTag" "Ljava/lang/String;")))
  (:method "setPackageName" "(Ljava/lang/String;)Landroid/content/AttributionSource$Builder;" (value)
      (:public)
    (java-set-field "packageName" "Ljava/lang/String;" value)
    (java-return this))
  (:method "setAttributionTag" "(Ljava/lang/String;)Landroid/content/AttributionSource$Builder;" (value)
      (:public)
    (java-set-field "attributionTag" "Ljava/lang/String;" value)
    (java-return this))
  (:method "setPid" "(I)Landroid/content/AttributionSource$Builder;" (value) (:public) (java-return this))
  (:method "setNext" "(Landroid/content/AttributionSource;)Landroid/content/AttributionSource$Builder;"
      (value) (:public)
    (java-return this))
  (:method "build" "()Landroid/content/AttributionSource;" () (:public)
    (java-return (java-new "Landroid/content/AttributionSource;" "(ILjava/lang/String;Ljava/lang/String;)V"
                   (java-field "uid" "I") (java-field "packageName" "Ljava/lang/String;")
                   (java-field "attributionTag" "Ljava/lang/String;")))))
(java-class "Landroid/content/BroadcastReceiver;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/content/BroadcastReceiver.java")
  (:field "pendingResult" "Landroid/content/BroadcastReceiver$PendingResult;" (:private))
  (:field "debugUnregister" "Z" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onReceive" "(Landroid/content/Context;Landroid/content/Intent;)V" (context intent)
      (:public :abstract))
  (:method "goAsync" "()Landroid/content/BroadcastReceiver$PendingResult;" () (:public :final)
    (let ((r (if (dex-if-nez (java-field "pendingResult" "Landroid/content/BroadcastReceiver$PendingResult;"))
               (java-field "pendingResult" "Landroid/content/BroadcastReceiver$PendingResult;")
               (java-new "Landroid/content/BroadcastReceiver$PendingResult;" "()V"))))
      (java-set-field "pendingResult" "Landroid/content/BroadcastReceiver$PendingResult;" 0)
      (java-return r)))
  (:method "peekService" "(Landroid/content/Context;Landroid/content/Intent;)Landroid/os/IBinder;"
      (my-context service) (:public)
    (java-return 0))
  (:method "setResultCode" "(I)V" (code) (:public :final))
  (:method "getResultCode" "()I" () (:public :final) (java-return 0))
  (:method "setResultData" "(Ljava/lang/String;)V" (data) (:public :final))
  (:method "getResultData" "()Ljava/lang/String;" () (:public :final) (java-return 0))
  (:method "setResultExtras" "(Landroid/os/Bundle;)V" (extras) (:public :final))
  (:method "getResultExtras" "(Z)Landroid/os/Bundle;" (make-map) (:public :final)
    (java-return (if (dex-if-nez make-map) (java-new "Landroid/os/Bundle;" "()V") 0)))
  (:method "setResult" "(ILjava/lang/String;Landroid/os/Bundle;)V" (code data extras) (:public :final))
  (:method "getAbortBroadcast" "()Z" () (:public :final) (java-return 0))
  (:method "abortBroadcast" "()V" () (:public :final))
  (:method "clearAbortBroadcast" "()V" () (:public :final))
  (:method "isOrderedBroadcast" "()Z" () (:public :final) (java-return 0))
  (:method "isInitialStickyBroadcast" "()Z" () (:public :final) (java-return 0))
  (:method "setOrderedHint" "(Z)V" (is-ordered) (:public :final))
  (:method "setPendingResult" "(Landroid/content/BroadcastReceiver$PendingResult;)V" (result) (:public :final)
    (java-set-field "pendingResult" "Landroid/content/BroadcastReceiver$PendingResult;" result))
  (:method "getPendingResult" "()Landroid/content/BroadcastReceiver$PendingResult;" () (:public :final)
    (java-return (java-field "pendingResult" "Landroid/content/BroadcastReceiver$PendingResult;")))
  (:method "setDebugUnregister" "(Z)V" (debug) (:public :final) (java-set-field "debugUnregister" "Z" debug))
  (:method "getDebugUnregister" "()Z" () (:public :final) (java-return (java-field "debugUnregister" "Z"))))
(java-class "Landroid/content/BroadcastReceiver$PendingResult;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/content/BroadcastReceiver.java"
    :outer "Landroid/content/BroadcastReceiver;")
  (:field "code" "I" (:private))
  (:field "data" "Ljava/lang/String;" (:private))
  (:field "extras" "Landroid/os/Bundle;" (:private))
  (:field "abort" "Z" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setResultCode" "(I)V" (code) (:public :final) (java-set-field "code" "I" code))
  (:method "getResultCode" "()I" () (:public :final) (java-return (java-field "code" "I")))
  (:method "setResultData" "(Ljava/lang/String;)V" (data) (:public :final)
    (java-set-field "data" "Ljava/lang/String;" data))
  (:method "getResultData" "()Ljava/lang/String;" () (:public :final)
    (java-return (java-field "data" "Ljava/lang/String;")))
  (:method "setResultExtras" "(Landroid/os/Bundle;)V" (extras) (:public :final)
    (java-set-field "extras" "Landroid/os/Bundle;" extras))
  (:method "getResultExtras" "(Z)Landroid/os/Bundle;" (make-map) (:public :final)
    (when (and (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;")) (dex-if-nez make-map))
      (java-set-field "extras" "Landroid/os/Bundle;" (java-new "Landroid/os/Bundle;" "()V")))
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "setResult" "(ILjava/lang/String;Landroid/os/Bundle;)V" (code data extras) (:public :final)
    (java-set-field "code" "I" code)
    (java-set-field "data" "Ljava/lang/String;" data)
    (java-set-field "extras" "Landroid/os/Bundle;" extras))
  (:method "getAbortBroadcast" "()Z" () (:public :final) (java-return (java-field "abort" "Z")))
  (:method "abortBroadcast" "()V" () (:public :final) (java-set-field "abort" "Z" 1))
  (:method "clearAbortBroadcast" "()V" () (:public :final) (java-set-field "abort" "Z" 0))
  (:method "finish" "()V" () (:public :final)))
(java-class "Landroid/content/ClipData;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/ClipData.java")
  (:field "description" "Landroid/content/ClipDescription;" (:private :final))
  (:field "items" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "(Ljava/lang/CharSequence;[Ljava/lang/String;Landroid/content/ClipData$Item;)V"
      (label mime-types item) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/content/ClipDescription;Landroid/content/ClipData$Item;)V"
      (java-new "Landroid/content/ClipDescription;" "(Ljava/lang/CharSequence;[Ljava/lang/String;)V" label
        mime-types) item))
  (:method "<init>" "(Landroid/content/ClipDescription;Landroid/content/ClipData$Item;)V" (description item)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "items" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "description" "Landroid/content/ClipDescription;" description)
    (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" item))
  (:method "<init>" "(Landroid/content/ClipData;)V" (other) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "items" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "description" "Landroid/content/ClipDescription;"
      (dex-iget-object other :self "description" "Landroid/content/ClipDescription;"))
    (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "addAll"
      "(Ljava/util/Collection;)Z" (dex-iget-object other :self "items" "Ljava/util/ArrayList;")))
  (:method "newPlainText" "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/content/ClipData;"
      (label text) (:public :static)
    (java-return (java-new
                   :self "(Ljava/lang/CharSequence;[Ljava/lang/String;Landroid/content/ClipData$Item;)V" label
                   (java-array "[Ljava/lang/String;"
                     (dex-sget-object "Landroid/content/ClipDescription;" "MIMETYPE_TEXT_PLAIN"
                       "Ljava/lang/String;"))
                   (java-new "Landroid/content/ClipData$Item;" "(Ljava/lang/CharSequence;)V" text))))
  (:method "newHtmlText"
      "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;Ljava/lang/String;)Landroid/content/ClipData;"
      (label text html-text) (:public :static)
    (java-return (java-new
                   :self "(Ljava/lang/CharSequence;[Ljava/lang/String;Landroid/content/ClipData$Item;)V" label
                   (java-array "[Ljava/lang/String;"
                     (dex-sget-object "Landroid/content/ClipDescription;" "MIMETYPE_TEXT_HTML"
                       "Ljava/lang/String;"))
                   (java-new "Landroid/content/ClipData$Item;" "(Ljava/lang/CharSequence;Ljava/lang/String;)V"
                     text html-text))))
  (:method "newIntent" "(Ljava/lang/CharSequence;Landroid/content/Intent;)Landroid/content/ClipData;"
      (label intent) (:public :static)
    (java-return (java-new
                   :self "(Ljava/lang/CharSequence;[Ljava/lang/String;Landroid/content/ClipData$Item;)V" label
                   (java-array "[Ljava/lang/String;"
                     (dex-sget-object "Landroid/content/ClipDescription;" "MIMETYPE_TEXT_INTENT"
                       "Ljava/lang/String;"))
                   (java-new "Landroid/content/ClipData$Item;" "(Landroid/content/Intent;)V" intent))))
  (:method "newRawUri" "(Ljava/lang/CharSequence;Landroid/net/Uri;)Landroid/content/ClipData;" (label uri)
      (:public :static)
    (java-return (java-new
                   :self "(Ljava/lang/CharSequence;[Ljava/lang/String;Landroid/content/ClipData$Item;)V" label
                   (java-array "[Ljava/lang/String;"
                     (dex-sget-object "Landroid/content/ClipDescription;" "MIMETYPE_TEXT_URILIST"
                       "Ljava/lang/String;"))
                   (java-new "Landroid/content/ClipData$Item;" "(Landroid/net/Uri;)V" uri))))
  (:method "newUri"
      "(Landroid/content/ContentResolver;Ljava/lang/CharSequence;Landroid/net/Uri;)Landroid/content/ClipData;"
      (resolver label uri) (:public :static)
    (java-return (dex-invoke-static :self "newRawUri"
                   "(Ljava/lang/CharSequence;Landroid/net/Uri;)Landroid/content/ClipData;" label uri)))
  (:method "getDescription" "()Landroid/content/ClipDescription;" () (:public)
    (java-return (java-field "description" "Landroid/content/ClipDescription;")))
  (:method "addItem" "(Landroid/content/ClipData$Item;)V" (item) (:public)
    (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" item))
  (:method "addItem" "(Landroid/content/ContentResolver;Landroid/content/ClipData$Item;)V" (resolver item)
      (:public)
    (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" item))
  (:method "getItemCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "getItemAt" "(I)Landroid/content/ClipData$Item;" (index) (:public)
    (java-return (dex-check-cast "Landroid/content/ClipData$Item;"
                   (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                     "get" "(I)Ljava/lang/Object;" index))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/content/ClipData$Item;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/content/ClipData.java"
    :outer "Landroid/content/ClipData;")
  (:field "text" "Ljava/lang/CharSequence;" (:private :final))
  (:field "html" "Ljava/lang/String;" (:private :final))
  (:field "intent" "Landroid/content/Intent;" (:private :final))
  (:field "uri" "Landroid/net/Uri;" (:private :final))
  (:method "<init>" "(Ljava/lang/CharSequence;)V" (text) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/CharSequence;Ljava/lang/String;Landroid/content/Intent;Landroid/net/Uri;)V" text 0 0 0))
  (:method "<init>" "(Ljava/lang/CharSequence;Ljava/lang/String;)V" (text html-text) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/CharSequence;Ljava/lang/String;Landroid/content/Intent;Landroid/net/Uri;)V" text html-text
      0 0))
  (:method "<init>" "(Landroid/content/Intent;)V" (intent) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/CharSequence;Ljava/lang/String;Landroid/content/Intent;Landroid/net/Uri;)V" 0 0 intent 0))
  (:method "<init>" "(Landroid/net/Uri;)V" (uri) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/CharSequence;Ljava/lang/String;Landroid/content/Intent;Landroid/net/Uri;)V" 0 0 0 uri))
  (:method "<init>" "(Ljava/lang/CharSequence;Landroid/content/Intent;Landroid/net/Uri;)V" (text intent uri)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/CharSequence;Ljava/lang/String;Landroid/content/Intent;Landroid/net/Uri;)V" text 0 intent
      uri))
  (:method "<init>" "(Ljava/lang/CharSequence;Ljava/lang/String;Landroid/content/Intent;Landroid/net/Uri;)V"
      (text html-text intent uri) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "text" "Ljava/lang/CharSequence;" text)
    (java-set-field "html" "Ljava/lang/String;" html-text)
    (java-set-field "intent" "Landroid/content/Intent;" intent)
    (java-set-field "uri" "Landroid/net/Uri;" uri))
  (:method "getText" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "text" "Ljava/lang/CharSequence;")))
  (:method "getHtmlText" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "html" "Ljava/lang/String;")))
  (:method "getIntent" "()Landroid/content/Intent;" () (:public)
    (java-return (java-field "intent" "Landroid/content/Intent;")))
  (:method "getUri" "()Landroid/net/Uri;" () (:public) (java-return (java-field "uri" "Landroid/net/Uri;")))
  (:method "getTextLinks" "()Landroid/view/textclassifier/TextLinks;" () (:public) (java-return 0))
  (:method "coerceToText" "(Landroid/content/Context;)Ljava/lang/CharSequence;" (context) (:public)
    (java-return (if (dex-if-nez (java-field "text" "Ljava/lang/CharSequence;"))
                   (java-field "text" "Ljava/lang/CharSequence;")
                   (if (dex-if-nez (java-field "uri" "Landroid/net/Uri;"))
                     (dex-invoke-virtual (java-field "uri" "Landroid/net/Uri;") "Landroid/net/Uri;" "toString"
                       "()Ljava/lang/String;")
                     (if (dex-if-nez (java-field "intent" "Landroid/content/Intent;"))
                       (dex-invoke-virtual (java-field "intent" "Landroid/content/Intent;")
                         "Landroid/content/Intent;" "toUri" "(I)Ljava/lang/String;" 0)
                       (dex-const-string ""))))))
  (:method "coerceToStyledText" "(Landroid/content/Context;)Ljava/lang/CharSequence;" (context) (:public)
    (java-return (dex-invoke-virtual this :self "coerceToText"
                   "(Landroid/content/Context;)Ljava/lang/CharSequence;" context)))
  (:method "coerceToHtmlText" "(Landroid/content/Context;)Ljava/lang/String;" (context) (:public)
    (java-return (if (dex-if-nez (java-field "html" "Ljava/lang/String;"))
                   (java-field "html" "Ljava/lang/String;")
                   (dex-invoke-static "Ljava/lang/String;" "valueOf" "(Ljava/lang/Object;)Ljava/lang/String;"
                     (dex-invoke-virtual this :self "coerceToText"
                       "(Landroid/content/Context;)Ljava/lang/CharSequence;" context))))))
(java-class "Landroid/content/ClipDescription;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/ClipDescription.java")
  (:field "MIMETYPE_TEXT_PLAIN" "Ljava/lang/String;" (:public :static :final) (dex-const-string "text/plain"))
  (:field "MIMETYPE_TEXT_HTML" "Ljava/lang/String;" (:public :static :final) (dex-const-string "text/html"))
  (:field "MIMETYPE_TEXT_URILIST" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "text/uri-list"))
  (:field "MIMETYPE_TEXT_INTENT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "text/vnd.android.intent"))
  (:field "MIMETYPE_UNKNOWN" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "application/octet-stream"))
  (:field "label" "Ljava/lang/CharSequence;" (:private :final))
  (:field "mimeTypes" "[Ljava/lang/String;" (:private :final))
  (:field "CLASSIFICATION_NOT_COMPLETE" "I" (:public :static :final) 1)
  (:field "CLASSIFICATION_NOT_PERFORMED" "I" (:public :static :final) 2)
  (:field "CLASSIFICATION_COMPLETE" "I" (:public :static :final) 3)
  (:method "<init>" "(Ljava/lang/CharSequence;[Ljava/lang/String;)V" (label mime-types) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "label" "Ljava/lang/CharSequence;" label)
    (java-set-field "mimeTypes" "[Ljava/lang/String;" mime-types))
  (:method "<init>" "(Landroid/content/ClipDescription;)V" (o) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "label" "Ljava/lang/CharSequence;"
      (dex-iget-object o :self "label" "Ljava/lang/CharSequence;"))
    (java-set-field "mimeTypes" "[Ljava/lang/String;"
      (dex-iget-object o :self "mimeTypes" "[Ljava/lang/String;")))
  (:method "getLabel" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "label" "Ljava/lang/CharSequence;")))
  (:method "getMimeTypeCount" "()I" () (:public)
    (java-return (dex-array-length (java-field "mimeTypes" "[Ljava/lang/String;"))))
  (:method "getMimeType" "(I)Ljava/lang/String;" (index) (:public)
    (java-return (dex-aget-object (java-field "mimeTypes" "[Ljava/lang/String;") index)))
  (:method "hasMimeType" "(Ljava/lang/String;)Z" (mime-type) (:public)
    (java-for-each (m "[Ljava/lang/String;" (java-field "mimeTypes" "[Ljava/lang/String;"))
      (when (dex-if-nez (dex-invoke-static :self "compareMimeTypes" "(Ljava/lang/String;Ljava/lang/String;)Z"
                          m mime-type))
        (java-return 1)))
    (java-return 0))
  (:method "compareMimeTypes" "(Ljava/lang/String;Ljava/lang/String;)Z" (concrete-type desired-type)
      (:public :static)
    (when (or
            (dex-if-nez (dex-invoke-virtual desired-type "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                          (dex-const-string "*/*")))
            (dex-if-nez (dex-invoke-virtual concrete-type "Ljava/lang/String;" "equals"
                          "(Ljava/lang/Object;)Z" desired-type)))
      (java-return 1))
    (java-return (b2i (and
                        (dex-if-nez (dex-invoke-virtual desired-type "Ljava/lang/String;" "endsWith"
                                      "(Ljava/lang/String;)Z" (dex-const-string "/*")))
                        (dex-if-nez (dex-invoke-virtual concrete-type "Ljava/lang/String;" "startsWith"
                                      "(Ljava/lang/String;)Z"
                                      (dex-invoke-virtual desired-type "Ljava/lang/String;" "substring"
                                        "(II)Ljava/lang/String;" 0
                                        (dex-sub-int
                                          (dex-invoke-virtual desired-type "Ljava/lang/String;" "length" "()I")
                                          1))))))))
  (:method "getExtras" "()Landroid/os/PersistableBundle;" () (:public) (java-return 0))
  (:method "setExtras" "(Landroid/os/PersistableBundle;)V" (extras) (:public))
  (:method "getTimestamp" "()J" () (:public) (java-return (dex-int-to-long 0)))
  (:method "isStyledText" "()Z" () (:public) (java-return 0))
  (:method "getClassificationStatus" "()I" () (:public)
    (java-return (dex-sget :self "CLASSIFICATION_NOT_PERFORMED" "I")))
  (:method "getConfidenceScore" "(Ljava/lang/String;)F" (entity) (:public)
    (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Classification not complete"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/content/ClipboardManager;"
  (:super "Landroid/text/ClipboardManager;" :access (:public) :source "android/content/ClipboardManager.java")
  (:field "primary" "Landroid/content/ClipData;" (:private))
  (:field "listeners" "Ljava/util/concurrent/CopyOnWriteArrayList;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/ClipboardManager;" "<init>" "()V")
    (java-set-field "listeners" "Ljava/util/concurrent/CopyOnWriteArrayList;"
      (java-new "Ljava/util/concurrent/CopyOnWriteArrayList;" "()V")))
  (:method "setPrimaryClip" "(Landroid/content/ClipData;)V" (clip) (:public)
    (java-set-field "primary" "Landroid/content/ClipData;" clip)
    (java-for-each (l "Ljava/util/concurrent/CopyOnWriteArrayList;"
                     (java-field "listeners" "Ljava/util/concurrent/CopyOnWriteArrayList;")
                     :as "Landroid/content/ClipboardManager$OnPrimaryClipChangedListener;"
                     :by dex-invoke-virtual)
      (dex-invoke-interface l "Landroid/content/ClipboardManager$OnPrimaryClipChangedListener;"
        "onPrimaryClipChanged" "()V")))
  (:method "clearPrimaryClip" "()V" () (:public)
    (dex-invoke-virtual this :self "setPrimaryClip" "(Landroid/content/ClipData;)V" 0))
  (:method "getPrimaryClip" "()Landroid/content/ClipData;" () (:public)
    (java-return (java-field "primary" "Landroid/content/ClipData;")))
  (:method "getPrimaryClipDescription" "()Landroid/content/ClipDescription;" () (:public)
    (java-return (if (dex-if-nez (java-field "primary" "Landroid/content/ClipData;"))
                   (dex-invoke-virtual (java-field "primary" "Landroid/content/ClipData;")
                     "Landroid/content/ClipData;" "getDescription" "()Landroid/content/ClipDescription;")
                   0)))
  (:method "hasPrimaryClip" "()Z" () (:public)
    (java-return (b2i (dex-if-nez (java-field "primary" "Landroid/content/ClipData;")))))
  (:method "addPrimaryClipChangedListener"
      "(Landroid/content/ClipboardManager$OnPrimaryClipChangedListener;)V" (what) (:public)
    (dex-invoke-virtual (java-field "listeners" "Ljava/util/concurrent/CopyOnWriteArrayList;")
      "Ljava/util/concurrent/CopyOnWriteArrayList;" "add" "(Ljava/lang/Object;)Z" what))
  (:method "removePrimaryClipChangedListener"
      "(Landroid/content/ClipboardManager$OnPrimaryClipChangedListener;)V" (what) (:public)
    (dex-invoke-virtual (java-field "listeners" "Ljava/util/concurrent/CopyOnWriteArrayList;")
      "Ljava/util/concurrent/CopyOnWriteArrayList;" "remove" "(Ljava/lang/Object;)Z" what))
  (:method "getText" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (if (and
                       (dex-if-nez (java-field "primary" "Landroid/content/ClipData;"))
                       (dex-if-gtz (dex-invoke-virtual (java-field "primary" "Landroid/content/ClipData;")
                                     "Landroid/content/ClipData;" "getItemCount" "()I")))
                   (dex-invoke-virtual
                     (dex-invoke-virtual (java-field "primary" "Landroid/content/ClipData;")
                       "Landroid/content/ClipData;" "getItemAt" "(I)Landroid/content/ClipData$Item;" 0)
                     "Landroid/content/ClipData$Item;" "getText" "()Ljava/lang/CharSequence;")
                   0)))
  (:method "setText" "(Ljava/lang/CharSequence;)V" (text) (:public)
    (dex-invoke-virtual this :self "setPrimaryClip" "(Landroid/content/ClipData;)V"
      (dex-invoke-static "Landroid/content/ClipData;" "newPlainText"
        "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/content/ClipData;" 0 text)))
  (:method "hasText" "()Z" () (:public)
    (java-return (b2i (dex-if-nez (dex-invoke-virtual this :self "getText" "()Ljava/lang/CharSequence;"))))))
(java-class "Landroid/content/ClipboardManager$OnPrimaryClipChangedListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/content/ClipboardManager.java" :outer "Landroid/content/ClipboardManager;")
  (:method "onPrimaryClipChanged" "()V" () (:public :abstract)))
(java-class "Landroid/content/ComponentCallbacks;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/content/ComponentCallbacks.java")
  (:method "onConfigurationChanged" "(Landroid/content/res/Configuration;)V" (new-config) (:public :abstract))
  (:method "onLowMemory" "()V" () (:public :abstract)))
(java-class "Landroid/content/ComponentCallbacks2;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/content/ComponentCallbacks;")
    :access (:public :abstract :interface) :source "android/content/ComponentCallbacks2.java")
  (:field "TRIM_MEMORY_COMPLETE" "I" (:public :static :final) 80)
  (:field "TRIM_MEMORY_MODERATE" "I" (:public :static :final) 60)
  (:field "TRIM_MEMORY_BACKGROUND" "I" (:public :static :final) 40)
  (:field "TRIM_MEMORY_UI_HIDDEN" "I" (:public :static :final) 20)
  (:field "TRIM_MEMORY_RUNNING_CRITICAL" "I" (:public :static :final) 15)
  (:field "TRIM_MEMORY_RUNNING_LOW" "I" (:public :static :final) 10)
  (:field "TRIM_MEMORY_RUNNING_MODERATE" "I" (:public :static :final) 5)
  (:method "onTrimMemory" "(I)V" (level) (:public :abstract)))
(java-class "Landroid/content/ComponentName;"
  (:super "Ljava/lang/Object;"
    :interfaces ("Landroid/os/Parcelable;" "Ljava/lang/Cloneable;" "Ljava/lang/Comparable;")
    :access (:public :final) :source "android/content/ComponentName.java")
  (:field "pkg" "Ljava/lang/String;" (:private :final))
  (:field "cls" "Ljava/lang/String;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (pkg cls) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz pkg)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "package name is null"))))
    (when (dex-if-eqz cls)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "class name is null"))))
    (java-set-field "pkg" "Ljava/lang/String;" pkg)
    (java-set-field "cls" "Ljava/lang/String;" cls))
  (:method "<init>" "(Landroid/content/Context;Ljava/lang/String;)V" (pkg cls) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-invoke-virtual pkg "Landroid/content/Context;" "getPackageName" "()Ljava/lang/String;") cls))
  (:method "<init>" "(Landroid/content/Context;Ljava/lang/Class;)V" (pkg cls) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-invoke-virtual pkg "Landroid/content/Context;" "getPackageName" "()Ljava/lang/String;")
      (dex-invoke-virtual cls "Ljava/lang/Class;" "getName" "()Ljava/lang/String;")))
  (:method "createRelative" "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/ComponentName;" (pkg cls)
      (:public :static)
    (java-return (java-new :self "(Ljava/lang/String;Ljava/lang/String;)V" pkg
                   (if (dex-if-nez (dex-invoke-virtual cls "Ljava/lang/String;" "startsWith"
                                     "(Ljava/lang/String;)Z" (dex-const-string ".")))
                     (java-string ("Ljava/lang/String;" pkg) ("Ljava/lang/String;" cls))
                     cls))))
  (:method "createRelative" "(Landroid/content/Context;Ljava/lang/String;)Landroid/content/ComponentName;"
      (pkg cls) (:public :static)
    (java-return (dex-invoke-static :self "createRelative"
                   "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/ComponentName;"
                   (dex-invoke-virtual pkg "Landroid/content/Context;" "getPackageName" "()Ljava/lang/String;")
                   cls)))
  (:method "getPackageName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "pkg" "Ljava/lang/String;")))
  (:method "getClassName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "cls" "Ljava/lang/String;")))
  (:method "getShortClassName" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual (java-field "cls" "Ljava/lang/String;")
                                   "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                                   (java-string ("Ljava/lang/String;" (java-field "pkg" "Ljava/lang/String;"))
                                     ".")))
                   (dex-invoke-virtual (java-field "cls" "Ljava/lang/String;") "Ljava/lang/String;"
                     "substring" "(I)Ljava/lang/String;"
                     (dex-invoke-virtual (java-field "pkg" "Ljava/lang/String;") "Ljava/lang/String;" "length"
                       "()I"))
                   (java-field "cls" "Ljava/lang/String;"))))
  (:method "flattenToString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("Ljava/lang/String;" (java-field "pkg" "Ljava/lang/String;")) "/"
                   ("Ljava/lang/String;" (java-field "cls" "Ljava/lang/String;")))))
  (:method "flattenToShortString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("Ljava/lang/String;" (java-field "pkg" "Ljava/lang/String;")) "/"
                   ("Ljava/lang/String;" (dex-invoke-virtual this :self "getShortClassName"
                                           "()Ljava/lang/String;")))))
  (:method "toShortString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "{"
                   ("Ljava/lang/String;" (dex-invoke-virtual this :self "flattenToShortString"
                                           "()Ljava/lang/String;")) "}")))
  (:method "unflattenFromString" "(Ljava/lang/String;)Landroid/content/ComponentName;" (str) (:public :static)
    (let ((sep (dex-invoke-virtual str "Ljava/lang/String;" "indexOf" "(I)I" 47)))
      (when (or
              (dex-if-ltz sep)
              (dex-if-ge (dex-add-int sep 1) (dex-invoke-virtual str "Ljava/lang/String;" "length" "()I")))
        (java-return 0))
      (let ((p (dex-invoke-virtual str "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0 sep)))
        (let ((c (dex-invoke-virtual str "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                   (dex-add-int sep 1))))
          (java-return (java-new :self "(Ljava/lang/String;Ljava/lang/String;)V" p
                         (if (dex-if-nez (dex-invoke-virtual c "Ljava/lang/String;" "startsWith"
                                           "(Ljava/lang/String;)Z" (dex-const-string ".")))
                           (java-string ("Ljava/lang/String;" p) ("Ljava/lang/String;" c))
                           c)))))))
  (:method "clone" "()Landroid/content/ComponentName;" () (:public)
    (java-return (java-new :self "(Ljava/lang/String;Ljava/lang/String;)V"
                   (java-field "pkg" "Ljava/lang/String;") (java-field "cls" "Ljava/lang/String;"))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((c 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance c :self o)
                              (dex-if-nez (dex-invoke-virtual
                                            (dex-iget-object c :self "pkg" "Ljava/lang/String;")
                                            "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                            (java-field "pkg" "Ljava/lang/String;"))))
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-iget-object c :self "cls" "Ljava/lang/String;")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                          (java-field "cls" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-invoke-virtual (java-field "pkg" "Ljava/lang/String;") "Ljava/lang/String;" "hashCode"
                     "()I") (dex-invoke-virtual (java-field "cls" "Ljava/lang/String;") "Ljava/lang/String;"
                              "hashCode" "()I"))))
  (:method "compareTo" "(Landroid/content/ComponentName;)I" (that) (:public)
    (let ((v (dex-invoke-virtual (java-field "pkg" "Ljava/lang/String;") "Ljava/lang/String;" "compareTo"
               "(Ljava/lang/String;)I" (dex-iget-object that :self "pkg" "Ljava/lang/String;"))))
      (java-return (if (dex-if-nez v)
                     v
                     (dex-invoke-virtual (java-field "cls" "Ljava/lang/String;") "Ljava/lang/String;"
                       "compareTo" "(Ljava/lang/String;)I"
                       (dex-iget-object that :self "cls" "Ljava/lang/String;"))))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "ComponentInfo{" ("Ljava/lang/String;" (java-field "pkg" "Ljava/lang/String;"))
                   "/" ("Ljava/lang/String;" (java-field "cls" "Ljava/lang/String;")) "}")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "pkg" "Ljava/lang/String;"))
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "cls" "Ljava/lang/String;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/content/ComponentName$1;" "()V"))))
(java-class "Landroid/content/ComponentName$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/content/ComponentName.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/content/ComponentName;" (in) (:public)
    (java-return (java-new "Landroid/content/ComponentName;" "(Ljava/lang/String;Ljava/lang/String;)V"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;")
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;"))))
  (:method "newArray" "(I)[Landroid/content/ComponentName;" (size) (:public)
    (java-return (dex-new-array "[Landroid/content/ComponentName;" size))))
(java-class "Landroid/content/ContentProvider;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/content/ComponentCallbacks2;")
    :access (:public :abstract) :source "android/content/ContentProvider.java")
  (:field "context" "Landroid/content/Context;" (:private))
  (:field "authority" "Ljava/lang/String;" (:private))
  (:field "readPermission" "Ljava/lang/String;" (:private))
  (:field "writePermission" "Ljava/lang/String;" (:private))
  (:field "exported" "Z" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "attachInfo" "(Landroid/content/Context;Landroid/content/pm/ProviderInfo;)V" (context info)
      (:public)
    (when (dex-if-nez (java-field "context" "Landroid/content/Context;")) (java-return))
    (java-set-field "context" "Landroid/content/Context;" context)
    (when (dex-if-nez info)
      (progn
        (java-set-field "authority" "Ljava/lang/String;"
          (dex-iget-object info "Landroid/content/pm/ProviderInfo;" "authority" "Ljava/lang/String;"))
        (java-set-field "readPermission" "Ljava/lang/String;"
          (dex-iget-object info "Landroid/content/pm/ProviderInfo;" "readPermission" "Ljava/lang/String;"))
        (java-set-field "writePermission" "Ljava/lang/String;"
          (dex-iget-object info "Landroid/content/pm/ProviderInfo;" "writePermission" "Ljava/lang/String;"))
        (java-set-field "exported" "Z"
          (dex-iget-boolean info "Landroid/content/pm/ComponentInfo;" "exported" "Z"))))
    (dex-invoke-virtual this :self "onCreate" "()Z"))
  (:method "getContext" "()Landroid/content/Context;" () (:public :final)
    (java-return (java-field "context" "Landroid/content/Context;")))
  (:method "requireContext" "()Landroid/content/Context;" () (:public :final)
    (when (dex-if-eqz (java-field "context" "Landroid/content/Context;"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Cannot find context from the provider."))))
    (java-return (java-field "context" "Landroid/content/Context;")))
  (:method "getCallingPackage" "()Ljava/lang/String;" () (:public :final)
    (java-return (if (dex-if-nez (java-field "context" "Landroid/content/Context;"))
                   (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                     "Landroid/content/Context;" "getPackageName" "()Ljava/lang/String;")
                   0)))
  (:method "getCallingPackageUnchecked" "()Ljava/lang/String;" () (:public :final)
    (java-return (dex-invoke-virtual this :self "getCallingPackage" "()Ljava/lang/String;")))
  (:method "getCallingAttributionTag" "()Ljava/lang/String;" () (:public :final) (java-return 0))
  (:method "setReadPermission" "(Ljava/lang/String;)V" (permission) (:protected :final)
    (java-set-field "readPermission" "Ljava/lang/String;" permission))
  (:method "getReadPermission" "()Ljava/lang/String;" () (:public :final)
    (java-return (java-field "readPermission" "Ljava/lang/String;")))
  (:method "setWritePermission" "(Ljava/lang/String;)V" (permission) (:protected :final)
    (java-set-field "writePermission" "Ljava/lang/String;" permission))
  (:method "getWritePermission" "()Ljava/lang/String;" () (:public :final)
    (java-return (java-field "writePermission" "Ljava/lang/String;")))
  (:method "setAuthorities" "(Ljava/lang/String;)V" (authorities) (:protected :final)
    (java-set-field "authority" "Ljava/lang/String;" authorities))
  (:method "getAuthority" "()Ljava/lang/String;" () (:public :final)
    (java-return (java-field "authority" "Ljava/lang/String;")))
  (:method "onCreate" "()Z" () (:public :abstract))
  (:method "onConfigurationChanged" "(Landroid/content/res/Configuration;)V" (new-config) (:public))
  (:method "onLowMemory" "()V" () (:public))
  (:method "onTrimMemory" "(I)V" (level) (:public))
  (:method "query"
      "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (uri projection selection selection-args sort-order) (:public :abstract))
  (:method "query"
      "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
      (uri projection selection selection-args sort-order cancellation-signal) (:public)
    (java-return (dex-invoke-virtual this :self "query"
                   "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
                   uri projection selection selection-args sort-order)))
  (:method "query"
      "(Landroid/net/Uri;[Ljava/lang/String;Landroid/os/Bundle;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
      (uri projection query-args cancellation-signal) (:public)
    (let ((selection (if (dex-if-nez query-args)
                       (dex-invoke-virtual query-args "Landroid/os/Bundle;" "getString"
                         "(Ljava/lang/String;)Ljava/lang/String;"
                         (dex-sget-object "Landroid/content/ContentResolver;" "QUERY_ARG_SQL_SELECTION"
                           "Ljava/lang/String;"))
                       0)))
      (let ((args (if (dex-if-nez query-args)
                    (dex-invoke-virtual query-args "Landroid/os/Bundle;" "getStringArray"
                      "(Ljava/lang/String;)[Ljava/lang/String;"
                      (dex-sget-object "Landroid/content/ContentResolver;" "QUERY_ARG_SQL_SELECTION_ARGS"
                        "Ljava/lang/String;"))
                    0)))
        (let ((sort (if (dex-if-nez query-args)
                      (dex-invoke-virtual query-args "Landroid/os/Bundle;" "getString"
                        "(Ljava/lang/String;)Ljava/lang/String;"
                        (dex-sget-object "Landroid/content/ContentResolver;" "QUERY_ARG_SQL_SORT_ORDER"
                          "Ljava/lang/String;"))
                      0)))
          (java-return (dex-invoke-virtual this :self "query"
                         "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
                         uri projection selection args sort cancellation-signal))))))
  (:method "getType" "(Landroid/net/Uri;)Ljava/lang/String;" (uri) (:public :abstract))
  (:method "getTypeAnonymous" "(Landroid/net/Uri;)Ljava/lang/String;" (uri) (:public)
    (java-return (dex-invoke-virtual this :self "getType" "(Landroid/net/Uri;)Ljava/lang/String;" uri)))
  (:method "canonicalize" "(Landroid/net/Uri;)Landroid/net/Uri;" (url) (:public) (java-return 0))
  (:method "uncanonicalize" "(Landroid/net/Uri;)Landroid/net/Uri;" (url) (:public) (java-return url))
  (:method "refresh" "(Landroid/net/Uri;Landroid/os/Bundle;Landroid/os/CancellationSignal;)Z"
      (uri extras cancellation-signal) (:public)
    (java-return 0))
  (:method "insert" "(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;" (uri values)
      (:public :abstract))
  (:method "insert" "(Landroid/net/Uri;Landroid/content/ContentValues;Landroid/os/Bundle;)Landroid/net/Uri;"
      (uri values extras) (:public)
    (java-return (dex-invoke-virtual this :self "insert"
                   "(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;" uri values)))
  (:method "bulkInsert" "(Landroid/net/Uri;[Landroid/content/ContentValues;)I" (uri values) (:public)
    (let ((n 0))
      (java-for-each (v "[Landroid/content/ContentValues;" values)
        (when (dex-if-nez (dex-invoke-virtual this :self "insert"
                            "(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;" uri v))
          (setq n (dex-add-int n 1))))
      (java-return n)))
  (:method "delete" "(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I" (uri selection selection-args)
      (:public :abstract))
  (:method "delete" "(Landroid/net/Uri;Landroid/os/Bundle;)I" (uri extras) (:public)
    (java-return (dex-invoke-virtual this :self "delete"
                   "(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I" uri
                   (if (dex-if-nez extras)
                     (dex-invoke-virtual extras "Landroid/os/Bundle;" "getString"
                       "(Ljava/lang/String;)Ljava/lang/String;"
                       (dex-sget-object "Landroid/content/ContentResolver;" "QUERY_ARG_SQL_SELECTION"
                         "Ljava/lang/String;"))
                     0) 0)))
  (:method "update" "(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I"
      (uri values selection selection-args) (:public :abstract))
  (:method "update" "(Landroid/net/Uri;Landroid/content/ContentValues;Landroid/os/Bundle;)I"
      (uri values extras) (:public)
    (java-return (dex-invoke-virtual this :self "update"
                   "(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I"
                   uri values
                   (if (dex-if-nez extras)
                     (dex-invoke-virtual extras "Landroid/os/Bundle;" "getString"
                       "(Ljava/lang/String;)Ljava/lang/String;"
                       (dex-sget-object "Landroid/content/ContentResolver;" "QUERY_ARG_SQL_SELECTION"
                         "Ljava/lang/String;"))
                     0) 0)))
  (:method "openFile" "(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;" (uri mode)
      (:public)
    (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                 (java-string "No files supported by provider at " ("Ljava/lang/Object;" uri)))))
  (:method "openFile"
      "(Landroid/net/Uri;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/os/ParcelFileDescriptor;"
      (uri mode signal) (:public)
    (java-return (dex-invoke-virtual this :self "openFile"
                   "(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;" uri mode)))
  (:method "openAssetFile" "(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;"
      (uri mode) (:public)
    (let ((fd (dex-invoke-virtual this :self "openFile"
                "(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;" uri mode)))
      (java-return (if (dex-if-nez fd)
                     (java-new "Landroid/content/res/AssetFileDescriptor;"
                       "(Landroid/os/ParcelFileDescriptor;JJ)V" fd (dex-int-to-long 0) (dex-int-to-long -1))
                     0))))
  (:method "openAssetFile"
      "(Landroid/net/Uri;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/content/res/AssetFileDescriptor;"
      (uri mode signal) (:public)
    (java-return (dex-invoke-virtual this :self "openAssetFile"
                   "(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;" uri mode)))
  (:method "getStreamTypes" "(Landroid/net/Uri;Ljava/lang/String;)[Ljava/lang/String;" (uri mime-type-filter)
      (:public)
    (java-return 0))
  (:method "openTypedAssetFile"
      "(Landroid/net/Uri;Ljava/lang/String;Landroid/os/Bundle;)Landroid/content/res/AssetFileDescriptor;"
      (uri mime-type-filter opts) (:public)
    (java-return (dex-invoke-virtual this :self "openAssetFile"
                   "(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;" uri
                   (dex-const-string "r"))))
  (:method "call" "(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
      (method arg extras) (:public)
    (java-return 0))
  (:method "call"
      "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
      (authority method arg extras) (:public)
    (java-return (dex-invoke-virtual this :self "call"
                   "(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;" method arg
                   extras)))
  (:method "shutdown" "()V" () (:public))
  (:method "applyBatch" "(Ljava/util/ArrayList;)[Landroid/content/ContentProviderResult;" (operations)
      (:public)
    (java-return (dex-new-array "[Landroid/content/ContentProviderResult;" 0)))
  (:method "isTemporary" "()Z" () (:protected) (java-return 0)))
(java-class "Landroid/content/ContentProviderClient;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/AutoCloseable;") :access (:public)
    :source "android/content/ContentProviderClient.java")
  (:field "provider" "Landroid/content/ContentProvider;" (:private :final))
  (:method "<init>" "(Landroid/content/ContentProvider;)V" (provider) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "provider" "Landroid/content/ContentProvider;" provider))
  (:method "getLocalContentProvider" "()Landroid/content/ContentProvider;" () (:public)
    (java-return (java-field "provider" "Landroid/content/ContentProvider;")))
  (:method "query"
      "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (url projection selection selection-args sort-order) (:public)
    (java-return (dex-invoke-virtual (java-field "provider" "Landroid/content/ContentProvider;")
                   "Landroid/content/ContentProvider;" "query"
                   "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
                   url projection selection selection-args sort-order)))
  (:method "query"
      "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
      (url projection selection selection-args sort-order cancellation-signal) (:public)
    (java-return (dex-invoke-virtual (java-field "provider" "Landroid/content/ContentProvider;")
                   "Landroid/content/ContentProvider;" "query"
                   "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
                   url projection selection selection-args sort-order cancellation-signal)))
  (:method "insert" "(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;" (url initial-values)
      (:public)
    (java-return (dex-invoke-virtual (java-field "provider" "Landroid/content/ContentProvider;")
                   "Landroid/content/ContentProvider;" "insert"
                   "(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;" url initial-values)))
  (:method "delete" "(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I" (url selection selection-args)
      (:public)
    (java-return (dex-invoke-virtual (java-field "provider" "Landroid/content/ContentProvider;")
                   "Landroid/content/ContentProvider;" "delete"
                   "(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I" url selection selection-args)))
  (:method "update" "(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I"
      (url values selection selection-args) (:public)
    (java-return (dex-invoke-virtual (java-field "provider" "Landroid/content/ContentProvider;")
                   "Landroid/content/ContentProvider;" "update"
                   "(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I"
                   url values selection selection-args)))
  (:method "call" "(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
      (method arg extras) (:public)
    (java-return (dex-invoke-virtual (java-field "provider" "Landroid/content/ContentProvider;")
                   "Landroid/content/ContentProvider;" "call"
                   "(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;" method arg
                   extras)))
  (:method "getType" "(Landroid/net/Uri;)Ljava/lang/String;" (url) (:public)
    (java-return (dex-invoke-virtual (java-field "provider" "Landroid/content/ContentProvider;")
                   "Landroid/content/ContentProvider;" "getType" "(Landroid/net/Uri;)Ljava/lang/String;" url)))
  (:method "close" "()V" () (:public))
  (:method "release" "()Z" () (:public) (java-return 1)))
(java-class "Landroid/content/ContentProviderOperation;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/ContentProviderOperation.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/content/ContentProviderResult;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/ContentProviderResult.java")
  (:field "uri" "Landroid/net/Uri;" (:public :final))
  (:field "count" "Ljava/lang/Integer;" (:public :final))
  (:method "<init>" "(Landroid/net/Uri;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "uri" "Landroid/net/Uri;" uri)
    (java-set-field "count" "Ljava/lang/Integer;" 0))
  (:method "<init>" "(I)V" (count) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "uri" "Landroid/net/Uri;" 0)
    (java-set-field "count" "Ljava/lang/Integer;"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" count))))
(java-class "Landroid/content/ContentResolver;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/content/ContentResolver.java")
  (:field "SCHEME_CONTENT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "content"))
  (:field "SCHEME_ANDROID_RESOURCE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.resource"))
  (:field "SCHEME_FILE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "file"))
  (:field "CURSOR_ITEM_BASE_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "vnd.android.cursor.item"))
  (:field "CURSOR_DIR_BASE_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "vnd.android.cursor.dir"))
  (:field "QUERY_ARG_SQL_SELECTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android:query-arg-sql-selection"))
  (:field "QUERY_ARG_SQL_SELECTION_ARGS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android:query-arg-sql-selection-args"))
  (:field "QUERY_ARG_SQL_SORT_ORDER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android:query-arg-sql-sort-order"))
  (:field "QUERY_ARG_LIMIT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android:query-arg-limit"))
  (:field "QUERY_ARG_OFFSET" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android:query-arg-offset"))
  (:field "NOTIFY_SYNC_TO_NETWORK" "I" (:public :static :final) 1)
  (:field "NOTIFY_SKIP_NOTIFY_FOR_DESCENDANTS" "I" (:public :static :final) 2)
  (:field "NOTIFY_INSERT" "I" (:public :static :final) 4)
  (:field "NOTIFY_UPDATE" "I" (:public :static :final) 8)
  (:field "NOTIFY_DELETE" "I" (:public :static :final) 16)
  (:field "SYNC_EXTRAS_MANUAL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "force"))
  (:field "SYNC_EXTRAS_EXPEDITED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "expedited"))
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "observers" "Ljava/util/ArrayList;" (:private :static :final))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "context" "Landroid/content/Context;" context))
  (:method "provider" "(Ljava/lang/String;)Landroid/content/ContentProvider;" (authority)
      (:protected :abstract))
  (:method "providerFor" "(Landroid/net/Uri;)Landroid/content/ContentProvider;" (uri) (:private)
    (when (not (dex-if-nez (dex-invoke-virtual (dex-sget-object :self "SCHEME_CONTENT" "Ljava/lang/String;")
                             "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                             (dex-invoke-virtual uri "Landroid/net/Uri;" "getScheme" "()Ljava/lang/String;"))))
      (java-return 0))
    (java-return (dex-invoke-virtual this :self "provider"
                   "(Ljava/lang/String;)Landroid/content/ContentProvider;"
                   (dex-invoke-virtual uri "Landroid/net/Uri;" "getAuthority" "()Ljava/lang/String;"))))
  (:method "getType" "(Landroid/net/Uri;)Ljava/lang/String;" (url) (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" url)))
      (java-return (if (dex-if-nez p)
                     (dex-invoke-virtual p "Landroid/content/ContentProvider;" "getType"
                       "(Landroid/net/Uri;)Ljava/lang/String;" url)
                     0))))
  (:method "getStreamTypes" "(Landroid/net/Uri;Ljava/lang/String;)[Ljava/lang/String;" (url mime-type-filter)
      (:public)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" url)))
      (java-return (if (dex-if-nez p)
                     (dex-invoke-virtual p "Landroid/content/ContentProvider;" "getStreamTypes"
                       "(Landroid/net/Uri;Ljava/lang/String;)[Ljava/lang/String;" url mime-type-filter)
                     0))))
  (:method "query"
      "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (uri projection selection selection-args sort-order) (:public :final)
    (java-return (dex-invoke-virtual this :self "query"
                   "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
                   uri projection selection selection-args sort-order 0)))
  (:method "query"
      "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
      (uri projection selection selection-args sort-order cancellation-signal) (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" uri)))
      (java-return (if (dex-if-nez p)
                     (dex-invoke-virtual p "Landroid/content/ContentProvider;" "query"
                       "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
                       uri projection selection selection-args sort-order cancellation-signal)
                     0))))
  (:method "query"
      "(Landroid/net/Uri;[Ljava/lang/String;Landroid/os/Bundle;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
      (uri projection query-args cancellation-signal) (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" uri)))
      (java-return (if (dex-if-nez p)
                     (dex-invoke-virtual p "Landroid/content/ContentProvider;" "query"
                       "(Landroid/net/Uri;[Ljava/lang/String;Landroid/os/Bundle;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
                       uri projection query-args cancellation-signal)
                     0))))
  (:method "insert" "(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;" (url values)
      (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" url)))
      (when (dex-if-eqz p)
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "Unknown URL " ("Ljava/lang/Object;" url)))))
      (java-return (dex-invoke-virtual p "Landroid/content/ContentProvider;" "insert"
                     "(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;" url values))))
  (:method "insert" "(Landroid/net/Uri;Landroid/content/ContentValues;Landroid/os/Bundle;)Landroid/net/Uri;"
      (url values extras) (:public :final)
    (java-return (dex-invoke-virtual this :self "insert"
                   "(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;" url values)))
  (:method "bulkInsert" "(Landroid/net/Uri;[Landroid/content/ContentValues;)I" (url values) (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" url)))
      (when (dex-if-eqz p)
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "Unknown URL " ("Ljava/lang/Object;" url)))))
      (java-return (dex-invoke-virtual p "Landroid/content/ContentProvider;" "bulkInsert"
                     "(Landroid/net/Uri;[Landroid/content/ContentValues;)I" url values))))
  (:method "delete" "(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I" (url where selection-args)
      (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" url)))
      (when (dex-if-eqz p)
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "Unknown URL " ("Ljava/lang/Object;" url)))))
      (java-return (dex-invoke-virtual p "Landroid/content/ContentProvider;" "delete"
                     "(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I" url where selection-args))))
  (:method "update" "(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I"
      (uri values where selection-args) (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" uri)))
      (when (dex-if-eqz p)
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "Unknown URI " ("Ljava/lang/Object;" uri)))))
      (java-return (dex-invoke-virtual p "Landroid/content/ContentProvider;" "update"
                     "(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I"
                     uri values where selection-args))))
  (:method "call"
      "(Landroid/net/Uri;Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
      (uri method arg extras) (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" uri)))
      (when (dex-if-eqz p)
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "Unknown URI " ("Ljava/lang/Object;" uri)))))
      (java-return (dex-invoke-virtual p "Landroid/content/ContentProvider;" "call"
                     "(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;" method arg
                     extras))))
  (:method "call"
      "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
      (authority method arg extras) (:public :final)
    (let ((p (dex-invoke-virtual this :self "provider" "(Ljava/lang/String;)Landroid/content/ContentProvider;"
               authority)))
      (when (dex-if-eqz p)
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "Unknown authority " ("Ljava/lang/String;" authority)))))
      (java-return (dex-invoke-virtual p "Landroid/content/ContentProvider;" "call"
                     "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
                     authority method arg extras))))
  (:method "acquireContentProviderClient" "(Landroid/net/Uri;)Landroid/content/ContentProviderClient;" (uri)
      (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" uri)))
      (java-return (if (dex-if-nez p)
                     (java-new "Landroid/content/ContentProviderClient;"
                       "(Landroid/content/ContentProvider;)V" p)
                     0))))
  (:method "acquireContentProviderClient" "(Ljava/lang/String;)Landroid/content/ContentProviderClient;" (name)
      (:public :final)
    (let ((p (dex-invoke-virtual this :self "provider" "(Ljava/lang/String;)Landroid/content/ContentProvider;"
               name)))
      (java-return (if (dex-if-nez p)
                     (java-new "Landroid/content/ContentProviderClient;"
                       "(Landroid/content/ContentProvider;)V" p)
                     0))))
  (:method "acquireUnstableContentProviderClient" "(Landroid/net/Uri;)Landroid/content/ContentProviderClient;"
      (uri) (:public :final)
    (java-return (dex-invoke-virtual this :self "acquireContentProviderClient"
                   "(Landroid/net/Uri;)Landroid/content/ContentProviderClient;" uri)))
  (:method "acquireUnstableContentProviderClient"
      "(Ljava/lang/String;)Landroid/content/ContentProviderClient;" (name) (:public :final)
    (java-return (dex-invoke-virtual this :self "acquireContentProviderClient"
                   "(Ljava/lang/String;)Landroid/content/ContentProviderClient;" name)))
  (:method "canonicalize" "(Landroid/net/Uri;)Landroid/net/Uri;" (url) (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" url)))
      (java-return (if (dex-if-nez p)
                     (dex-invoke-virtual p "Landroid/content/ContentProvider;" "canonicalize"
                       "(Landroid/net/Uri;)Landroid/net/Uri;" url)
                     0))))
  (:method "uncanonicalize" "(Landroid/net/Uri;)Landroid/net/Uri;" (url) (:public :final)
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" url)))
      (java-return (if (dex-if-nez p)
                     (dex-invoke-virtual p "Landroid/content/ContentProvider;" "uncanonicalize"
                       "(Landroid/net/Uri;)Landroid/net/Uri;" url)
                     url))))
  (:method "openInputStream" "(Landroid/net/Uri;)Ljava/io/InputStream;" (uri) (:public :final)
    (when (dex-if-nez (dex-invoke-virtual (dex-sget-object :self "SCHEME_FILE" "Ljava/lang/String;")
                        "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                        (dex-invoke-virtual uri "Landroid/net/Uri;" "getScheme" "()Ljava/lang/String;")))
      (java-return (java-new "Ljava/io/FileInputStream;" "(Ljava/io/File;)V"
                     (java-new "Ljava/io/File;" "(Ljava/lang/String;)V"
                       (dex-invoke-virtual uri "Landroid/net/Uri;" "getPath" "()Ljava/lang/String;")))))
    (let ((fd (dex-invoke-virtual this :self "openFileDescriptor"
                "(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;" uri
                (dex-const-string "r"))))
      (java-return (java-new "Landroid/os/ParcelFileDescriptor$AutoCloseInputStream;"
                     "(Landroid/os/ParcelFileDescriptor;)V" fd))))
  (:method "openOutputStream" "(Landroid/net/Uri;)Ljava/io/OutputStream;" (uri) (:public :final)
    (java-return (dex-invoke-virtual this :self "openOutputStream"
                   "(Landroid/net/Uri;Ljava/lang/String;)Ljava/io/OutputStream;" uri (dex-const-string "w"))))
  (:method "openOutputStream" "(Landroid/net/Uri;Ljava/lang/String;)Ljava/io/OutputStream;" (uri mode)
      (:public :final)
    (when (dex-if-nez (dex-invoke-virtual (dex-sget-object :self "SCHEME_FILE" "Ljava/lang/String;")
                        "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                        (dex-invoke-virtual uri "Landroid/net/Uri;" "getScheme" "()Ljava/lang/String;")))
      (java-return (java-new "Ljava/io/FileOutputStream;" "(Ljava/io/File;Z)V"
                     (java-new "Ljava/io/File;" "(Ljava/lang/String;)V"
                       (dex-invoke-virtual uri "Landroid/net/Uri;" "getPath" "()Ljava/lang/String;"))
                     (dex-invoke-virtual mode "Ljava/lang/String;" "contains" "(Ljava/lang/CharSequence;)Z"
                       (dex-const-string "a")))))
    (java-return (java-new "Landroid/os/ParcelFileDescriptor$AutoCloseOutputStream;"
                   "(Landroid/os/ParcelFileDescriptor;)V"
                   (dex-invoke-virtual this :self "openFileDescriptor"
                     "(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;" uri mode))))
  (:method "openFileDescriptor" "(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;"
      (uri mode) (:public :final)
    (java-return (dex-invoke-virtual this :self "openFileDescriptor"
                   "(Landroid/net/Uri;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/os/ParcelFileDescriptor;"
                   uri mode 0)))
  (:method "openFileDescriptor"
      "(Landroid/net/Uri;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/os/ParcelFileDescriptor;"
      (uri mode cancellation-signal) (:public :final)
    (when (dex-if-nez (dex-invoke-virtual (dex-sget-object :self "SCHEME_FILE" "Ljava/lang/String;")
                        "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                        (dex-invoke-virtual uri "Landroid/net/Uri;" "getScheme" "()Ljava/lang/String;")))
      (java-return (dex-invoke-static "Landroid/os/ParcelFileDescriptor;" "open"
                     "(Ljava/io/File;I)Landroid/os/ParcelFileDescriptor;"
                     (java-new "Ljava/io/File;" "(Ljava/lang/String;)V"
                       (dex-invoke-virtual uri "Landroid/net/Uri;" "getPath" "()Ljava/lang/String;"))
                     (dex-invoke-static "Landroid/os/ParcelFileDescriptor;" "parseMode"
                       "(Ljava/lang/String;)I" mode))))
    (let ((p (dex-invoke-direct this :self "providerFor"
               "(Landroid/net/Uri;)Landroid/content/ContentProvider;" uri)))
      (when (dex-if-eqz p)
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                     (java-string "No content provider: " ("Ljava/lang/Object;" uri)))))
      (java-return (dex-invoke-virtual p "Landroid/content/ContentProvider;" "openFile"
                     "(Landroid/net/Uri;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/os/ParcelFileDescriptor;"
                     uri mode cancellation-signal))))
  (:method "openAssetFileDescriptor"
      "(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;" (uri mode)
      (:public :final)
    (java-return (java-new "Landroid/content/res/AssetFileDescriptor;"
                   "(Landroid/os/ParcelFileDescriptor;JJ)V"
                   (dex-invoke-virtual this :self "openFileDescriptor"
                     "(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;" uri mode)
                   (dex-int-to-long 0) (dex-int-to-long -1))))
  (:method "openTypedAssetFileDescriptor"
      "(Landroid/net/Uri;Ljava/lang/String;Landroid/os/Bundle;)Landroid/content/res/AssetFileDescriptor;"
      (uri mime-type opts) (:public :final)
    (java-return (dex-invoke-virtual this :self "openAssetFileDescriptor"
                   "(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;" uri
                   (dex-const-string "r"))))
  (:method "takePersistableUriPermission" "(Landroid/net/Uri;I)V" (uri mode-flags) (:public))
  (:method "releasePersistableUriPermission" "(Landroid/net/Uri;I)V" (uri mode-flags) (:public))
  (:method "getPersistedUriPermissions" "()Ljava/util/List;" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Collections;" "emptyList" "()Ljava/util/List;")))
  (:method "registerContentObserver" "(Landroid/net/Uri;ZLandroid/database/ContentObserver;)V"
      (uri notify-for-descendants observer) (:public :final)
    (let ((%monitor-1 (dex-sget-object :self "observers" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (dex-sget-object :self "observers" "Ljava/util/ArrayList;")
          "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
          (java-array "[Ljava/lang/Object;" uri
            (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" notify-for-descendants)
            observer))
        (dex-monitor-exit %monitor-1))))
  (:method "unregisterContentObserver" "(Landroid/database/ContentObserver;)V" (observer) (:public :final)
    (let ((%monitor-1 (dex-sget-object :self "observers" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (dex-sget-object :self "observers" "Ljava/util/ArrayList;")
          "Ljava/util/ArrayList;" "removeIf" "(Ljava/util/function/Predicate;)Z"
          (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
            (:invoke-static :self "lambda$unregisterContentObserver$0"
              "(Landroid/database/ContentObserver;[Ljava/lang/Object;)Z") observer))
        (dex-monitor-exit %monitor-1))))
  (:method "notifyChange" "(Landroid/net/Uri;Landroid/database/ContentObserver;)V" (uri observer) (:public)
    (dex-invoke-virtual this :self "notifyChange" "(Landroid/net/Uri;Landroid/database/ContentObserver;I)V"
      uri observer 0))
  (:method "notifyChange" "(Landroid/net/Uri;Landroid/database/ContentObserver;Z)V"
      (uri observer sync-to-network) (:public)
    (dex-invoke-virtual this :self "notifyChange" "(Landroid/net/Uri;Landroid/database/ContentObserver;I)V"
      uri observer 0))
  (:method "notifyChange" "(Landroid/net/Uri;Landroid/database/ContentObserver;I)V" (uri observer flags)
      (:public)
    (let ((to (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((u (dex-invoke-virtual uri "Landroid/net/Uri;" "toString" "()Ljava/lang/String;")))
        (let ((%monitor-1 (dex-sget-object :self "observers" "Ljava/util/ArrayList;")))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (java-for-each (o "Ljava/util/ArrayList;"
                             (dex-sget-object :self "observers" "Ljava/util/ArrayList;")
                             :as "[Ljava/lang/Object;" :by dex-invoke-virtual)
              (let ((r (dex-invoke-virtual (dex-aget-object o 0) "Ljava/lang/Object;" "toString"
                         "()Ljava/lang/String;")))
                (let ((match (b2i (or
                                    (or
                                      (dex-if-nez (dex-invoke-virtual u "Ljava/lang/String;" "equals"
                                                    "(Ljava/lang/Object;)Z" r))
                                      (and
                                        (dex-if-nez (dex-check-cast "Ljava/lang/Boolean;"
                                                      (dex-aget-object o 1)))
                                        (dex-if-nez (dex-invoke-virtual u "Ljava/lang/String;" "startsWith"
                                                      "(Ljava/lang/String;)Z"
                                                      (if (dex-if-nez (dex-invoke-virtual r
                                                                        "Ljava/lang/String;" "endsWith"
                                                                        "(Ljava/lang/String;)Z"
                                                                        (dex-const-string "/")))
                                                        r
                                                        (java-string ("Ljava/lang/String;" r) "/"))))))
                                    (and
                                      (dex-if-eqz (dex-and-int flags (dex-sget
                                                                       :self
                                                                       "NOTIFY_SKIP_NOTIFY_FOR_DESCENDANTS"
                                                                       "I")))
                                      (dex-if-nez (dex-invoke-virtual r "Ljava/lang/String;" "startsWith"
                                                    "(Ljava/lang/String;)Z"
                                                    (if (dex-if-nez (dex-invoke-virtual u "Ljava/lang/String;"
                                                                      "endsWith" "(Ljava/lang/String;)Z"
                                                                      (dex-const-string "/")))
                                                      u
                                                      (java-string ("Ljava/lang/String;" u) "/")))))))))
                  (when (and (dex-if-nez match) (dex-if-ne (dex-aget-object o 2) observer))
                    (dex-invoke-virtual to "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                      (dex-check-cast "Landroid/database/ContentObserver;" (dex-aget-object o 2)))))))
            (dex-monitor-exit %monitor-1)))
        (java-for-each (o-2 "Ljava/util/ArrayList;" to :as "Landroid/database/ContentObserver;"
                         :by dex-invoke-virtual)
          (dex-invoke-virtual o-2 "Landroid/database/ContentObserver;" "dispatchChange"
            "(ZLandroid/net/Uri;)V" 0 uri)))))
  (:method "notifyChange" "(Ljava/util/Collection;Landroid/database/ContentObserver;I)V" (uris observer flags)
      (:public)
    (java-for-each (u "Ljava/util/Collection;" uris :as "Landroid/net/Uri;")
      (dex-invoke-virtual this :self "notifyChange" "(Landroid/net/Uri;Landroid/database/ContentObserver;I)V"
        u observer flags)))
  (:method "requestSync" "(Landroid/accounts/Account;Ljava/lang/String;Landroid/os/Bundle;)V"
      (account authority extras) (:public :static))
  (:method "getMasterSyncAutomatically" "()Z" () (:public :static) (java-return 1))
  (:method "validateSyncExtrasBundle" "(Landroid/os/Bundle;)V" (extras) (:public :static)
    (java-for-each (key "Ljava/util/Set;"
                     (dex-invoke-virtual extras "Landroid/os/Bundle;" "keySet" "()Ljava/util/Set;")
                     :as "Ljava/lang/String;")
      (let ((v (dex-invoke-virtual extras "Landroid/os/Bundle;" "get" "(Ljava/lang/String;)Ljava/lang/Object;"
                 key)))
        (when (or
                (or
                  (or
                    (or
                      (or
                        (or
                          (or (dex-if-eqz v) (dex-if-nez (dex-instance-of v "Ljava/lang/Long;")))
                          (dex-if-nez (dex-instance-of v "Ljava/lang/Integer;")))
                        (dex-if-nez (dex-instance-of v "Ljava/lang/Boolean;")))
                      (dex-if-nez (dex-instance-of v "Ljava/lang/Float;")))
                    (dex-if-nez (dex-instance-of v "Ljava/lang/Double;")))
                  (dex-if-nez (dex-instance-of v "Ljava/lang/String;")))
                (dex-if-nez (dex-instance-of v "Landroid/accounts/Account;")))
          (return-from continue))
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "unexpected value type: "
                       ("Ljava/lang/String;" (dex-invoke-virtual
                                               (dex-invoke-virtual v "Ljava/lang/Object;" "getClass"
                                                 "()Ljava/lang/Class;") "Ljava/lang/Class;" "getName"
                                               "()Ljava/lang/String;"))))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "observers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "lambda$unregisterContentObserver$0" "(Landroid/database/ContentObserver;[Ljava/lang/Object;)Z"
      (observer o) (:private :static :synthetic)
    (java-return (b2i (dex-if-eq (dex-aget-object o 2) observer)))))
(java-class "Landroid/content/ContentUris;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/ContentUris.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "parseId" "(Landroid/net/Uri;)J" (content-uri) (:public :static)
    (let ((last (dex-invoke-virtual content-uri "Landroid/net/Uri;" "getLastPathSegment"
                  "()Ljava/lang/String;")))
      (java-return (if (dex-if-eqz last)
                     (dex-int-to-long -1)
                     (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;)J" last)))))
  (:method "appendId" "(Landroid/net/Uri$Builder;J)Landroid/net/Uri$Builder;" (builder id) (:public :static)
    (java-return (dex-invoke-virtual builder "Landroid/net/Uri$Builder;" "appendEncodedPath"
                   "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                   (dex-invoke-static "Ljava/lang/String;" "valueOf" "(J)Ljava/lang/String;" id))))
  (:method "withAppendedId" "(Landroid/net/Uri;J)Landroid/net/Uri;" (content-uri id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-static :self "appendId" "(Landroid/net/Uri$Builder;J)Landroid/net/Uri$Builder;"
                     (dex-invoke-virtual content-uri "Landroid/net/Uri;" "buildUpon"
                       "()Landroid/net/Uri$Builder;") id) "Landroid/net/Uri$Builder;" "build"
                   "()Landroid/net/Uri;")))
  (:method "removeId" "(Landroid/net/Uri;)Landroid/net/Uri;" (content-uri) (:public :static)
    (let ((segments (dex-invoke-virtual content-uri "Landroid/net/Uri;" "getPathSegments" "()Ljava/util/List;")))
      (let ((b (dex-invoke-virtual
                 (dex-invoke-virtual content-uri "Landroid/net/Uri;" "buildUpon" "()Landroid/net/Uri$Builder;")
                 "Landroid/net/Uri$Builder;" "path" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" 0)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-sub-int
                                     (dex-invoke-interface segments "Ljava/util/List;" "size" "()I") 1))
                      (setq i (dex-add-int i 1)))
            (dex-invoke-virtual b "Landroid/net/Uri$Builder;" "appendPath"
              "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
              (dex-check-cast "Ljava/lang/String;"
                (dex-invoke-interface segments "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" i)))))
        (java-return (dex-invoke-virtual b "Landroid/net/Uri$Builder;" "build" "()Landroid/net/Uri;"))))))
(java-class "Landroid/content/ContentValues;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/content/ContentValues.java")
  (:field "values" "Ljava/util/HashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "values" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "(I)V" 8)))
  (:method "<init>" "(I)V" (size) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "values" "Ljava/util/HashMap;"
      (java-new "Ljava/util/HashMap;" "(I)V" (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" size 1))))
  (:method "<init>" "(Landroid/content/ContentValues;)V" (from) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "values" "Ljava/util/HashMap;"
      (java-new "Ljava/util/HashMap;" "(Ljava/util/Map;)V"
        (dex-iget-object from :self "values" "Ljava/util/HashMap;"))))
  (:method "put" "(Ljava/lang/String;Ljava/lang/String;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putAll" "(Landroid/content/ContentValues;)V" (other) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "putAll"
      "(Ljava/util/Map;)V" (dex-iget-object other :self "values" "Ljava/util/HashMap;")))
  (:method "put" "(Ljava/lang/String;Ljava/lang/Byte;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "put" "(Ljava/lang/String;Ljava/lang/Short;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "put" "(Ljava/lang/String;Ljava/lang/Integer;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "put" "(Ljava/lang/String;Ljava/lang/Long;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "put" "(Ljava/lang/String;Ljava/lang/Float;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "put" "(Ljava/lang/String;Ljava/lang/Double;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "put" "(Ljava/lang/String;Ljava/lang/Boolean;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "put" "(Ljava/lang/String;[B)V" (key value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putNull" "(Ljava/lang/String;)V" (key) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key 0))
  (:method "size" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "size"
                   "()I")))
  (:method "isEmpty" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "isEmpty" "()Z")))
  (:method "remove" "(Ljava/lang/String;)V" (key) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "remove"
      "(Ljava/lang/Object;)Ljava/lang/Object;" key))
  (:method "clear" "()V" () (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "clear" "()V"))
  (:method "containsKey" "(Ljava/lang/String;)Z" (key) (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "containsKey" "(Ljava/lang/Object;)Z" key)))
  (:method "get" "(Ljava/lang/String;)Ljava/lang/Object;" (key) (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                   "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
  (:method "getAsString" "(Ljava/lang/String;)Ljava/lang/String;" (key) (:public)
    (let ((v (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
      (java-return (if (dex-if-nez v)
                     (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")
                     0))))
  (:method "getAsLong" "(Ljava/lang/String;)Ljava/lang/Long;" (key) (:public)
    :form
    (let ((n 0))
      (block method
        (let ((v (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                   "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
          (dex-try
            (java-return (if (java-instance n "Ljava/lang/Number;" v)
                           (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                             (dex-invoke-virtual n "Ljava/lang/Number;" "longValue" "()J"))
                           (if (dex-if-nez v)
                             (dex-invoke-static "Ljava/lang/Long;" "valueOf"
                               "(Ljava/lang/String;)Ljava/lang/Long;"
                               (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;"))
                             0)))
            (:catch ("Ljava/lang/NumberFormatException;") e (java-return 0)))))))
  (:method "getAsInteger" "(Ljava/lang/String;)Ljava/lang/Integer;" (key) (:public)
    :form
    (let ((n 0))
      (block method
        (let ((v (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                   "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
          (dex-try
            (java-return (if (java-instance n "Ljava/lang/Number;" v)
                           (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                             (dex-invoke-virtual n "Ljava/lang/Number;" "intValue" "()I"))
                           (if (dex-if-nez v)
                             (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                               "(Ljava/lang/String;)Ljava/lang/Integer;"
                               (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;"))
                             0)))
            (:catch ("Ljava/lang/NumberFormatException;") e (java-return 0)))))))
  (:method "getAsShort" "(Ljava/lang/String;)Ljava/lang/Short;" (key) (:public)
    (let ((i (dex-invoke-virtual this :self "getAsInteger" "(Ljava/lang/String;)Ljava/lang/Integer;" key)))
      (java-return (if (dex-if-nez i)
                     (dex-invoke-static "Ljava/lang/Short;" "valueOf" "(S)Ljava/lang/Short;"
                       (dex-invoke-virtual i "Ljava/lang/Integer;" "shortValue" "()S"))
                     0))))
  (:method "getAsByte" "(Ljava/lang/String;)Ljava/lang/Byte;" (key) (:public)
    (let ((i (dex-invoke-virtual this :self "getAsInteger" "(Ljava/lang/String;)Ljava/lang/Integer;" key)))
      (java-return (if (dex-if-nez i)
                     (dex-invoke-static "Ljava/lang/Byte;" "valueOf" "(B)Ljava/lang/Byte;"
                       (dex-invoke-virtual i "Ljava/lang/Integer;" "byteValue" "()B"))
                     0))))
  (:method "getAsDouble" "(Ljava/lang/String;)Ljava/lang/Double;" (key) (:public)
    :form
    (let ((n 0))
      (block method
        (let ((v (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                   "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
          (dex-try
            (java-return (if (java-instance n "Ljava/lang/Number;" v)
                           (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
                             (dex-invoke-virtual n "Ljava/lang/Number;" "doubleValue" "()D"))
                           (if (dex-if-nez v)
                             (dex-invoke-static "Ljava/lang/Double;" "valueOf"
                               "(Ljava/lang/String;)Ljava/lang/Double;"
                               (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;"))
                             0)))
            (:catch ("Ljava/lang/NumberFormatException;") e (java-return 0)))))))
  (:method "getAsFloat" "(Ljava/lang/String;)Ljava/lang/Float;" (key) (:public)
    (let ((d (dex-invoke-virtual this :self "getAsDouble" "(Ljava/lang/String;)Ljava/lang/Double;" key)))
      (java-return (if (dex-if-nez d)
                     (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;"
                       (dex-invoke-virtual d "Ljava/lang/Double;" "floatValue" "()F"))
                     0))))
  (:method "getAsBoolean" "(Ljava/lang/String;)Ljava/lang/Boolean;" (key) (:public)
    :form
    (let ((b 0) (n 0) (s 0))
      (block method
        (let ((v (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                   "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
          (when (java-instance b "Ljava/lang/Boolean;" v) (java-return b))
          (when (java-instance n "Ljava/lang/Number;" v)
            (java-return (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;"
                           (b2i (dex-if-nez (dex-invoke-virtual n "Ljava/lang/Number;" "intValue" "()I"))))))
          (java-return (if (java-instance s "Ljava/lang/CharSequence;" v)
                         (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;"
                           (b2i (or
                                  (dex-if-nez (dex-invoke-static "Ljava/lang/Boolean;" "valueOf"
                                                "(Ljava/lang/String;)Ljava/lang/Boolean;"
                                                (dex-invoke-interface s "Ljava/lang/CharSequence;" "toString"
                                                  "()Ljava/lang/String;")))
                                  (dex-if-nez (dex-invoke-virtual (dex-const-string "1") "Ljava/lang/String;"
                                                "equals" "(Ljava/lang/Object;)Z"
                                                (dex-invoke-interface s "Ljava/lang/CharSequence;" "toString"
                                                  "()Ljava/lang/String;"))))))
                         0))))))
  (:method "getAsByteArray" "(Ljava/lang/String;)[B" (key) (:public)
    :form
    (let ((b 0))
      (block method
        (let ((v (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                   "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
          (java-return (if (java-instance b "[B" v) b 0))))))
  (:method "valueSet" "()Ljava/util/Set;" () (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "entrySet" "()Ljava/util/Set;")))
  (:method "keySet" "()Ljava/util/Set;" () (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "keySet" "()Ljava/util/Set;")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((c 0))
      (block method
        (java-return (b2i (and
                            (java-instance c :self o)
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-iget-object c :self "values" "Ljava/util/HashMap;")
                                          "Ljava/util/HashMap;" "equals" "(Ljava/lang/Object;)Z"
                                          (java-field "values" "Ljava/util/HashMap;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "hashCode" "()I")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "toString" "()Ljava/lang/String;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (parcel flags) (:public)
    (dex-invoke-virtual parcel "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V"
      (java-new :self "(Landroid/content/ContentValues;)V" this))))
(java-class "Landroid/content/Context;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/content/Context.java")
  (:field "MODE_PRIVATE" "I" (:public :static :final) 0)
  (:field "MODE_WORLD_READABLE" "I" (:public :static :final) 1)
  (:field "MODE_WORLD_WRITEABLE" "I" (:public :static :final) 2)
  (:field "MODE_APPEND" "I" (:public :static :final) 32768)
  (:field "MODE_MULTI_PROCESS" "I" (:public :static :final) 4)
  (:field "MODE_ENABLE_WRITE_AHEAD_LOGGING" "I" (:public :static :final) 8)
  (:field "MODE_NO_LOCALIZED_COLLATORS" "I" (:public :static :final) 16)
  (:field "BIND_AUTO_CREATE" "I" (:public :static :final) 1)
  (:field "BIND_DEBUG_UNBIND" "I" (:public :static :final) 2)
  (:field "BIND_NOT_FOREGROUND" "I" (:public :static :final) 4)
  (:field "BIND_ABOVE_CLIENT" "I" (:public :static :final) 8)
  (:field "BIND_ALLOW_OOM_MANAGEMENT" "I" (:public :static :final) 16)
  (:field "BIND_WAIVE_PRIORITY" "I" (:public :static :final) 32)
  (:field "BIND_IMPORTANT" "I" (:public :static :final) 64)
  (:field "BIND_ADJUST_WITH_ACTIVITY" "I" (:public :static :final) 128)
  (:field "BIND_NOT_PERCEPTIBLE" "I" (:public :static :final) 256)
  (:field "BIND_INCLUDE_CAPABILITIES" "I" (:public :static :final) 4096)
  (:field "RECEIVER_VISIBLE_TO_INSTANT_APPS" "I" (:public :static :final) 1)
  (:field "RECEIVER_EXPORTED" "I" (:public :static :final) 2)
  (:field "RECEIVER_NOT_EXPORTED" "I" (:public :static :final) 4)
  (:field "CONTEXT_INCLUDE_CODE" "I" (:public :static :final) 1)
  (:field "CONTEXT_IGNORE_SECURITY" "I" (:public :static :final) 2)
  (:field "CONTEXT_RESTRICTED" "I" (:public :static :final) 4)
  (:field "ACTIVITY_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "activity"))
  (:field "ALARM_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "alarm"))
  (:field "APP_OPS_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "appops"))
  (:field "AUDIO_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "audio"))
  (:field "AUTOFILL_MANAGER_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "autofill"))
  (:field "ACCESSIBILITY_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "accessibility"))
  (:field "CLIPBOARD_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "clipboard"))
  (:field "CONNECTIVITY_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "connectivity"))
  (:field "CONTENT_CAPTURE_MANAGER_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "content_capture"))
  (:field "DISPLAY_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "display"))
  (:field "DOWNLOAD_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "download"))
  (:field "INPUT_METHOD_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "input_method"))
  (:field "INPUT_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "input"))
  (:field "JOB_SCHEDULER_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "jobscheduler"))
  (:field "KEYGUARD_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "keyguard"))
  (:field "LAYOUT_INFLATER_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "layout_inflater"))
  (:field "LOCATION_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "location"))
  (:field "NOTIFICATION_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "notification"))
  (:field "POWER_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "power"))
  (:field "SEARCH_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "search"))
  (:field "SENSOR_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "sensor"))
  (:field "STORAGE_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "storage"))
  (:field "TELEPHONY_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "phone"))
  (:field "TEXT_CLASSIFICATION_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "textclassification"))
  (:field "TEXT_SERVICES_MANAGER_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "textservices"))
  (:field "UI_MODE_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "uimode"))
  (:field "USER_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "user"))
  (:field "VIBRATOR_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "vibrator"))
  (:field "VIBRATOR_MANAGER_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "vibrator_manager"))
  (:field "WALLPAPER_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "wallpaper"))
  (:field "WIFI_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "wifi"))
  (:field "WINDOW_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "window"))
  (:field "BATTERY_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "batterymanager"))
  (:field "CAMERA_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "camera"))
  (:field "DEVICE_POLICY_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "device_policy"))
  (:field "LOCALE_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "locale"))
  (:field "TRANSLATION_MANAGER_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "translation"))
  (:field "STATUS_BAR_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "statusbar"))
  (:field "CREDENTIAL_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "credential"))
  (:field "ROLE_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "role"))
  (:field "PRINT_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "print"))
  (:field "SHORTCUT_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "shortcut"))
  (:field "USAGE_STATS_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "usagestats"))
  (:field "MEDIA_SESSION_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "media_session"))
  (:field "NETWORK_STATS_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "netstats"))
  (:field "PERFORMANCE_HINT_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "performance_hint"))
  (:field "GAME_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "game"))
  (:field "NSD_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "servicediscovery"))
  (:field "BIOMETRIC_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "biometric"))
  (:field "FINGERPRINT_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "fingerprint"))
  (:field "USB_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "usb"))
  (:field "CONSUMER_IR_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "consumer_ir"))
  (:field "MEDIA_PROJECTION_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "media_projection"))
  (:field "TV_INPUT_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "tv_input"))
  (:field "RESTRICTIONS_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "restrictions"))
  (:field "LAUNCHER_APPS_SERVICE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "launcherapps"))
  (:field "DROPBOX_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "dropbox"))
  (:field "CAPTIONING_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "captioning"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getAssets" "()Landroid/content/res/AssetManager;" () (:public :abstract))
  (:method "getResources" "()Landroid/content/res/Resources;" () (:public :abstract))
  (:method "getPackageManager" "()Landroid/content/pm/PackageManager;" () (:public :abstract))
  (:method "getContentResolver" "()Landroid/content/ContentResolver;" () (:public :abstract))
  (:method "getMainLooper" "()Landroid/os/Looper;" () (:public :abstract))
  (:method "getApplicationContext" "()Landroid/content/Context;" () (:public :abstract))
  (:method "setTheme" "(I)V" (resid) (:public :abstract))
  (:method "getTheme" "()Landroid/content/res/Resources$Theme;" () (:public :abstract))
  (:method "getClassLoader" "()Ljava/lang/ClassLoader;" () (:public :abstract))
  (:method "getPackageName" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getApplicationInfo" "()Landroid/content/pm/ApplicationInfo;" () (:public :abstract))
  (:method "getPackageResourcePath" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getPackageCodePath" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getSharedPreferences" "(Ljava/lang/String;I)Landroid/content/SharedPreferences;" (name mode)
      (:public :abstract))
  (:method "moveSharedPreferencesFrom" "(Landroid/content/Context;Ljava/lang/String;)Z" (source-context name)
      (:public :abstract))
  (:method "deleteSharedPreferences" "(Ljava/lang/String;)Z" (name) (:public :abstract))
  (:method "openFileInput" "(Ljava/lang/String;)Ljava/io/FileInputStream;" (name) (:public :abstract))
  (:method "openFileOutput" "(Ljava/lang/String;I)Ljava/io/FileOutputStream;" (name mode) (:public :abstract))
  (:method "deleteFile" "(Ljava/lang/String;)Z" (name) (:public :abstract))
  (:method "getFileStreamPath" "(Ljava/lang/String;)Ljava/io/File;" (name) (:public :abstract))
  (:method "getDataDir" "()Ljava/io/File;" () (:public :abstract))
  (:method "getFilesDir" "()Ljava/io/File;" () (:public :abstract))
  (:method "getNoBackupFilesDir" "()Ljava/io/File;" () (:public :abstract))
  (:method "getExternalFilesDir" "(Ljava/lang/String;)Ljava/io/File;" (type) (:public :abstract))
  (:method "getExternalFilesDirs" "(Ljava/lang/String;)[Ljava/io/File;" (type) (:public :abstract))
  (:method "getObbDir" "()Ljava/io/File;" () (:public :abstract))
  (:method "getObbDirs" "()[Ljava/io/File;" () (:public :abstract))
  (:method "getCacheDir" "()Ljava/io/File;" () (:public :abstract))
  (:method "getCodeCacheDir" "()Ljava/io/File;" () (:public :abstract))
  (:method "getExternalCacheDir" "()Ljava/io/File;" () (:public :abstract))
  (:method "getExternalCacheDirs" "()[Ljava/io/File;" () (:public :abstract))
  (:method "getExternalMediaDirs" "()[Ljava/io/File;" () (:public :abstract))
  (:method "fileList" "()[Ljava/lang/String;" () (:public :abstract))
  (:method "getDir" "(Ljava/lang/String;I)Ljava/io/File;" (name mode) (:public :abstract))
  (:method "openOrCreateDatabase"
      "(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;"
      (name mode factory) (:public :abstract))
  (:method "openOrCreateDatabase"
      "(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;Landroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
      (name mode factory error-handler) (:public :abstract))
  (:method "moveDatabaseFrom" "(Landroid/content/Context;Ljava/lang/String;)Z" (source-context name)
      (:public :abstract))
  (:method "deleteDatabase" "(Ljava/lang/String;)Z" (name) (:public :abstract))
  (:method "getDatabasePath" "(Ljava/lang/String;)Ljava/io/File;" (name) (:public :abstract))
  (:method "databaseList" "()[Ljava/lang/String;" () (:public :abstract))
  (:method "startActivity" "(Landroid/content/Intent;)V" (intent) (:public :abstract))
  (:method "startActivity" "(Landroid/content/Intent;Landroid/os/Bundle;)V" (intent options)
      (:public :abstract))
  (:method "startActivities" "([Landroid/content/Intent;)V" (intents) (:public :abstract))
  (:method "startActivities" "([Landroid/content/Intent;Landroid/os/Bundle;)V" (intents options)
      (:public :abstract))
  (:method "startIntentSender" "(Landroid/content/IntentSender;Landroid/content/Intent;III)V"
      (intent fill-in-intent flags-mask flags-values extra-flags) (:public :abstract))
  (:method "sendBroadcast" "(Landroid/content/Intent;)V" (intent) (:public :abstract))
  (:method "sendBroadcast" "(Landroid/content/Intent;Ljava/lang/String;)V" (intent receiver-permission)
      (:public :abstract))
  (:method "sendOrderedBroadcast" "(Landroid/content/Intent;Ljava/lang/String;)V" (intent receiver-permission)
      (:public :abstract))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;)Landroid/content/Intent;"
      (receiver filter) (:public :abstract))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;"
      (receiver filter flags) (:public :abstract))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;)Landroid/content/Intent;"
      (receiver filter broadcast-permission scheduler) (:public :abstract))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;"
      (receiver filter broadcast-permission scheduler flags) (:public :abstract))
  (:method "unregisterReceiver" "(Landroid/content/BroadcastReceiver;)V" (receiver) (:public :abstract))
  (:method "startService" "(Landroid/content/Intent;)Landroid/content/ComponentName;" (service)
      (:public :abstract))
  (:method "startForegroundService" "(Landroid/content/Intent;)Landroid/content/ComponentName;" (service)
      (:public :abstract))
  (:method "stopService" "(Landroid/content/Intent;)Z" (service) (:public :abstract))
  (:method "bindService" "(Landroid/content/Intent;Landroid/content/ServiceConnection;I)Z"
      (service conn flags) (:public :abstract))
  (:method "unbindService" "(Landroid/content/ServiceConnection;)V" (conn) (:public :abstract))
  (:method "getSystemService" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public :abstract))
  (:method "getSystemServiceName" "(Ljava/lang/Class;)Ljava/lang/String;" (service-class) (:public :abstract))
  (:method "checkPermission" "(Ljava/lang/String;II)I" (permission pid uid) (:public :abstract))
  (:method "checkCallingOrSelfPermission" "(Ljava/lang/String;)I" (permission) (:public :abstract))
  (:method "checkSelfPermission" "(Ljava/lang/String;)I" (permission) (:public :abstract))
  (:method "checkCallingPermission" "(Ljava/lang/String;)I" (permission) (:public :abstract))
  (:method "enforceCallingOrSelfPermission" "(Ljava/lang/String;Ljava/lang/String;)V" (permission message)
      (:public :abstract))
  (:method "checkUriPermission" "(Landroid/net/Uri;III)I" (uri pid uid mode-flags) (:public :abstract))
  (:method "grantUriPermission" "(Ljava/lang/String;Landroid/net/Uri;I)V" (to-package uri mode-flags)
      (:public :abstract))
  (:method "revokeUriPermission" "(Landroid/net/Uri;I)V" (uri mode-flags) (:public :abstract))
  (:method "createPackageContext" "(Ljava/lang/String;I)Landroid/content/Context;" (package-name flags)
      (:public :abstract))
  (:method "createConfigurationContext" "(Landroid/content/res/Configuration;)Landroid/content/Context;"
      (override-configuration) (:public :abstract))
  (:method "createDisplayContext" "(Landroid/view/Display;)Landroid/content/Context;" (display)
      (:public :abstract))
  (:method "createDeviceProtectedStorageContext" "()Landroid/content/Context;" () (:public :abstract))
  (:method "isDeviceProtectedStorage" "()Z" () (:public :abstract))
  (:method "getMainExecutor" "()Ljava/util/concurrent/Executor;" () (:public)
    (let ((h (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
               (dex-invoke-virtual this :self "getMainLooper" "()Landroid/os/Looper;"))))
      (java-return (dex-invoke-custom "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
                     (:invoke-virtual "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z") h))))
  (:method "getOpPackageName" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual this :self "getPackageName" "()Ljava/lang/String;")))
  (:method "getAttributionTag" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getAttributionSource" "()Landroid/content/AttributionSource;" () (:public)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (java-new "Landroid/content/AttributionSource$Builder;" "(I)V"
                         (dex-invoke-static "Landroid/os/Process;" "myUid" "()I"))
                       "Landroid/content/AttributionSource$Builder;" "setPackageName"
                       "(Ljava/lang/String;)Landroid/content/AttributionSource$Builder;"
                       (dex-invoke-virtual this :self "getOpPackageName" "()Ljava/lang/String;"))
                     "Landroid/content/AttributionSource$Builder;" "setAttributionTag"
                     "(Ljava/lang/String;)Landroid/content/AttributionSource$Builder;"
                     (dex-invoke-virtual this :self "getAttributionTag" "()Ljava/lang/String;"))
                   "Landroid/content/AttributionSource$Builder;" "build"
                   "()Landroid/content/AttributionSource;")))
  (:method "createAttributionContext" "(Ljava/lang/String;)Landroid/content/Context;" (attribution-tag)
      (:public)
    (java-return this))
  (:method "createContext" "(Ljava/lang/Object;)Landroid/content/Context;" (context-params) (:public)
    (java-return this))
  (:method "createWindowContext" "(ILandroid/os/Bundle;)Landroid/content/Context;" (type options) (:public)
    (java-return this))
  (:method "createWindowContext" "(Landroid/view/Display;ILandroid/os/Bundle;)Landroid/content/Context;"
      (display type options) (:public)
    (java-return this))
  (:method "createContextForSplit" "(Ljava/lang/String;)Landroid/content/Context;" (split-name) (:public)
    (java-return this))
  (:method "checkCallingOrSelfUriPermission" "(Landroid/net/Uri;I)I" (uri mode-flags) (:public)
    (java-return (dex-invoke-virtual this :self "checkUriPermission" "(Landroid/net/Uri;III)I" uri
                   (dex-invoke-static "Landroid/os/Process;" "myPid" "()I")
                   (dex-invoke-static "Landroid/os/Process;" "myUid" "()I") mode-flags)))
  (:method "sendOrderedBroadcast"
      "(Landroid/content/Intent;Ljava/lang/String;Landroid/content/BroadcastReceiver;Landroid/os/Handler;ILjava/lang/String;Landroid/os/Bundle;)V"
      (intent receiver-permission result-receiver scheduler initial-code initial-data initial-extras)
      (:public)
    (dex-invoke-virtual this :self "sendOrderedBroadcast" "(Landroid/content/Intent;Ljava/lang/String;)V"
      intent receiver-permission)
    (when (dex-if-eqz result-receiver) (java-return))
    (let ((result (java-new "Landroid/content/BroadcastReceiver$PendingResult;" "()V")))
      (dex-invoke-virtual result "Landroid/content/BroadcastReceiver$PendingResult;" "setResult"
        "(ILjava/lang/String;Landroid/os/Bundle;)V" initial-code initial-data initial-extras)
      (let ((h (if (dex-if-nez scheduler)
                 scheduler
                 (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                   (dex-invoke-virtual this :self "getMainLooper" "()Landroid/os/Looper;")))))
        (dex-invoke-virtual h "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-direct :self "lambda$sendOrderedBroadcast$0"
              "(Landroid/content/BroadcastReceiver;Landroid/content/BroadcastReceiver$PendingResult;Landroid/content/Intent;)V")
            this result-receiver result intent)))))
  (:method "isRestricted" "()Z" () (:public) (java-return 0))
  (:method "isUiContext" "()Z" () (:public) (java-return 0))
  (:method "getDisplay" "()Landroid/view/Display;" () (:public)
    (java-return (dex-sget-object "Landroid/view/Display;" "DEFAULT" "Landroid/view/Display;")))
  (:method "getDisplayId" "()I" () (:public) (java-return 0))
  (:method "registerComponentCallbacks" "(Landroid/content/ComponentCallbacks;)V" (callback) (:public)
    (let ((app (dex-invoke-virtual this :self "getApplicationContext" "()Landroid/content/Context;")))
      (when (and (dex-if-nez app) (dex-if-ne app this))
        (dex-invoke-virtual app :self "registerComponentCallbacks" "(Landroid/content/ComponentCallbacks;)V"
          callback))))
  (:method "unregisterComponentCallbacks" "(Landroid/content/ComponentCallbacks;)V" (callback) (:public)
    (let ((app (dex-invoke-virtual this :self "getApplicationContext" "()Landroid/content/Context;")))
      (when (and (dex-if-nez app) (dex-if-ne app this))
        (dex-invoke-virtual app :self "unregisterComponentCallbacks" "(Landroid/content/ComponentCallbacks;)V"
          callback))))
  (:method "getText" "(I)Ljava/lang/CharSequence;" (res-id) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getText" "(I)Ljava/lang/CharSequence;" res-id)))
  (:method "getString" "(I)Ljava/lang/String;" (res-id) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getString" "(I)Ljava/lang/String;" res-id)))
  (:method "getString" "(I[Ljava/lang/Object;)Ljava/lang/String;" (res-id format-args)
      (:public :final :varargs)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getString" "(I[Ljava/lang/Object;)Ljava/lang/String;"
                   res-id format-args)))
  (:method "getColor" "(I)I" (id) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getColor" "(ILandroid/content/res/Resources$Theme;)I" id
                   (dex-invoke-virtual this :self "getTheme" "()Landroid/content/res/Resources$Theme;"))))
  (:method "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" (id) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getDrawable"
                   "(ILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;" id
                   (dex-invoke-virtual this :self "getTheme" "()Landroid/content/res/Resources$Theme;"))))
  (:method "getColorStateList" "(I)Landroid/content/res/ColorStateList;" (id) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getColorStateList"
                   "(ILandroid/content/res/Resources$Theme;)Landroid/content/res/ColorStateList;" id
                   (dex-invoke-virtual this :self "getTheme" "()Landroid/content/res/Resources$Theme;"))))
  (:method "obtainStyledAttributes" "([I)Landroid/content/res/TypedArray;" (attrs) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getTheme" "()Landroid/content/res/Resources$Theme;")
                   "Landroid/content/res/Resources$Theme;" "obtainStyledAttributes"
                   "([I)Landroid/content/res/TypedArray;" attrs)))
  (:method "obtainStyledAttributes" "(I[I)Landroid/content/res/TypedArray;" (resid attrs) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getTheme" "()Landroid/content/res/Resources$Theme;")
                   "Landroid/content/res/Resources$Theme;" "obtainStyledAttributes"
                   "(I[I)Landroid/content/res/TypedArray;" resid attrs)))
  (:method "obtainStyledAttributes" "(Landroid/util/AttributeSet;[I)Landroid/content/res/TypedArray;"
      (set attrs) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getTheme" "()Landroid/content/res/Resources$Theme;")
                   "Landroid/content/res/Resources$Theme;" "obtainStyledAttributes"
                   "(Landroid/util/AttributeSet;[III)Landroid/content/res/TypedArray;" set attrs 0 0)))
  (:method "obtainStyledAttributes" "(Landroid/util/AttributeSet;[III)Landroid/content/res/TypedArray;"
      (set attrs def-style-attr def-style-res) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getTheme" "()Landroid/content/res/Resources$Theme;")
                   "Landroid/content/res/Resources$Theme;" "obtainStyledAttributes"
                   "(Landroid/util/AttributeSet;[III)Landroid/content/res/TypedArray;" set attrs
                   def-style-attr def-style-res)))
  (:method "getSystemService" "(Ljava/lang/Class;)Ljava/lang/Object;" (service-class) (:public :final)
    (let ((name (dex-invoke-virtual this :self "getSystemServiceName" "(Ljava/lang/Class;)Ljava/lang/String;"
                  service-class)))
      (java-return (if (dex-if-nez name)
                     (dex-invoke-virtual this :self "getSystemService"
                       "(Ljava/lang/String;)Ljava/lang/Object;" name)
                     0))))
  (:method "sendBroadcastAsUser" "(Landroid/content/Intent;Landroid/os/UserHandle;)V" (intent user) (:public)
    (dex-invoke-virtual this :self "sendBroadcast" "(Landroid/content/Intent;)V" intent))
  (:method "bindService"
      "(Landroid/content/Intent;ILjava/util/concurrent/Executor;Landroid/content/ServiceConnection;)Z"
      (service flags executor conn) (:public)
    (java-return (dex-invoke-virtual this :self "bindService"
                   "(Landroid/content/Intent;Landroid/content/ServiceConnection;I)Z" service conn flags)))
  (:method "bindIsolatedService"
      "(Landroid/content/Intent;ILjava/lang/String;Ljava/util/concurrent/Executor;Landroid/content/ServiceConnection;)Z"
      (service flags instance-name executor conn) (:public)
    (java-return (dex-invoke-virtual this :self "bindService"
                   "(Landroid/content/Intent;Landroid/content/ServiceConnection;I)Z" service conn flags)))
  (:method "updateServiceGroup" "(Landroid/content/ServiceConnection;II)V" (conn group importance) (:public))
  (:method "lambda$sendOrderedBroadcast$0"
      "(Landroid/content/BroadcastReceiver;Landroid/content/BroadcastReceiver$PendingResult;Landroid/content/Intent;)V"
      (result-receiver result intent) (:private :synthetic)
    (dex-invoke-virtual result-receiver "Landroid/content/BroadcastReceiver;" "setPendingResult"
      "(Landroid/content/BroadcastReceiver$PendingResult;)V" result)
    (dex-invoke-virtual result-receiver "Landroid/content/BroadcastReceiver;" "onReceive"
      "(Landroid/content/Context;Landroid/content/Intent;)V" this intent)))
(java-class "Landroid/content/ContextWrapper;"
  (:super "Landroid/content/Context;" :access (:public) :source "android/content/ContextWrapper.java")
  (:field "mBase" "Landroid/content/Context;")
  (:method "<init>" "(Landroid/content/Context;)V" (base) (:public :constructor)
    (dex-invoke-direct this "Landroid/content/Context;" "<init>" "()V")
    (java-set-field "mBase" "Landroid/content/Context;" base))
  (:method "attachBaseContext" "(Landroid/content/Context;)V" (base) (:protected)
    (when (dex-if-nez (java-field "mBase" "Landroid/content/Context;"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Base context already set"))))
    (java-set-field "mBase" "Landroid/content/Context;" base))
  (:method "getBaseContext" "()Landroid/content/Context;" () (:public)
    (java-return (java-field "mBase" "Landroid/content/Context;")))
  (:method "getAssets" "()Landroid/content/res/AssetManager;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getAssets" "()Landroid/content/res/AssetManager;")))
  (:method "getResources" "()Landroid/content/res/Resources;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getResources" "()Landroid/content/res/Resources;")))
  (:method "getPackageManager" "()Landroid/content/pm/PackageManager;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getPackageManager" "()Landroid/content/pm/PackageManager;")))
  (:method "getContentResolver" "()Landroid/content/ContentResolver;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getContentResolver" "()Landroid/content/ContentResolver;")))
  (:method "getMainLooper" "()Landroid/os/Looper;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getMainLooper" "()Landroid/os/Looper;")))
  (:method "getApplicationContext" "()Landroid/content/Context;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getApplicationContext" "()Landroid/content/Context;")))
  (:method "setTheme" "(I)V" (resid) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "setTheme" "(I)V" resid))
  (:method "getTheme" "()Landroid/content/res/Resources$Theme;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getTheme" "()Landroid/content/res/Resources$Theme;")))
  (:method "getClassLoader" "()Ljava/lang/ClassLoader;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getClassLoader" "()Ljava/lang/ClassLoader;")))
  (:method "getPackageName" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getPackageName" "()Ljava/lang/String;")))
  (:method "getApplicationInfo" "()Landroid/content/pm/ApplicationInfo;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getApplicationInfo" "()Landroid/content/pm/ApplicationInfo;")))
  (:method "getPackageResourcePath" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getPackageResourcePath" "()Ljava/lang/String;")))
  (:method "getPackageCodePath" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getPackageCodePath" "()Ljava/lang/String;")))
  (:method "getSharedPreferences" "(Ljava/lang/String;I)Landroid/content/SharedPreferences;" (name mode)
      (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getSharedPreferences"
                   "(Ljava/lang/String;I)Landroid/content/SharedPreferences;" name mode)))
  (:method "moveSharedPreferencesFrom" "(Landroid/content/Context;Ljava/lang/String;)Z" (source-context name)
      (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "moveSharedPreferencesFrom"
                   "(Landroid/content/Context;Ljava/lang/String;)Z" source-context name)))
  (:method "deleteSharedPreferences" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "deleteSharedPreferences" "(Ljava/lang/String;)Z" name)))
  (:method "openFileInput" "(Ljava/lang/String;)Ljava/io/FileInputStream;" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "openFileInput" "(Ljava/lang/String;)Ljava/io/FileInputStream;"
                   name)))
  (:method "openFileOutput" "(Ljava/lang/String;I)Ljava/io/FileOutputStream;" (name mode) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "openFileOutput"
                   "(Ljava/lang/String;I)Ljava/io/FileOutputStream;" name mode)))
  (:method "deleteFile" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "deleteFile" "(Ljava/lang/String;)Z" name)))
  (:method "getFileStreamPath" "(Ljava/lang/String;)Ljava/io/File;" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getFileStreamPath" "(Ljava/lang/String;)Ljava/io/File;" name)))
  (:method "getDataDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getDataDir" "()Ljava/io/File;")))
  (:method "getFilesDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getFilesDir" "()Ljava/io/File;")))
  (:method "getNoBackupFilesDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getNoBackupFilesDir" "()Ljava/io/File;")))
  (:method "getExternalFilesDir" "(Ljava/lang/String;)Ljava/io/File;" (type) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getExternalFilesDir" "(Ljava/lang/String;)Ljava/io/File;" type)))
  (:method "getExternalFilesDirs" "(Ljava/lang/String;)[Ljava/io/File;" (type) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getExternalFilesDirs" "(Ljava/lang/String;)[Ljava/io/File;"
                   type)))
  (:method "getObbDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getObbDir" "()Ljava/io/File;")))
  (:method "getObbDirs" "()[Ljava/io/File;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getObbDirs" "()[Ljava/io/File;")))
  (:method "getCacheDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getCacheDir" "()Ljava/io/File;")))
  (:method "getCodeCacheDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getCodeCacheDir" "()Ljava/io/File;")))
  (:method "getExternalCacheDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getExternalCacheDir" "()Ljava/io/File;")))
  (:method "getExternalCacheDirs" "()[Ljava/io/File;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getExternalCacheDirs" "()[Ljava/io/File;")))
  (:method "getExternalMediaDirs" "()[Ljava/io/File;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getExternalMediaDirs" "()[Ljava/io/File;")))
  (:method "fileList" "()[Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "fileList" "()[Ljava/lang/String;")))
  (:method "getDir" "(Ljava/lang/String;I)Ljava/io/File;" (name mode) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getDir" "(Ljava/lang/String;I)Ljava/io/File;" name mode)))
  (:method "openOrCreateDatabase"
      "(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;"
      (name mode factory) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "openOrCreateDatabase"
                   "(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;"
                   name mode factory)))
  (:method "openOrCreateDatabase"
      "(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;Landroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
      (name mode factory error-handler) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "openOrCreateDatabase"
                   "(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;Landroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
                   name mode factory error-handler)))
  (:method "moveDatabaseFrom" "(Landroid/content/Context;Ljava/lang/String;)Z" (source-context name) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "moveDatabaseFrom"
                   "(Landroid/content/Context;Ljava/lang/String;)Z" source-context name)))
  (:method "deleteDatabase" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "deleteDatabase" "(Ljava/lang/String;)Z" name)))
  (:method "getDatabasePath" "(Ljava/lang/String;)Ljava/io/File;" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getDatabasePath" "(Ljava/lang/String;)Ljava/io/File;" name)))
  (:method "databaseList" "()[Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "databaseList" "()[Ljava/lang/String;")))
  (:method "startActivity" "(Landroid/content/Intent;)V" (intent) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "startActivity" "(Landroid/content/Intent;)V" intent))
  (:method "startActivity" "(Landroid/content/Intent;Landroid/os/Bundle;)V" (intent options) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "startActivity" "(Landroid/content/Intent;Landroid/os/Bundle;)V" intent options))
  (:method "startActivities" "([Landroid/content/Intent;)V" (intents) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "startActivities" "([Landroid/content/Intent;)V" intents))
  (:method "startActivities" "([Landroid/content/Intent;Landroid/os/Bundle;)V" (intents options) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "startActivities" "([Landroid/content/Intent;Landroid/os/Bundle;)V" intents options))
  (:method "startIntentSender" "(Landroid/content/IntentSender;Landroid/content/Intent;III)V"
      (intent fill-in-intent flags-mask flags-values extra-flags) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "startIntentSender" "(Landroid/content/IntentSender;Landroid/content/Intent;III)V" intent fill-in-intent
      flags-mask flags-values extra-flags))
  (:method "sendBroadcast" "(Landroid/content/Intent;)V" (intent) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "sendBroadcast" "(Landroid/content/Intent;)V" intent))
  (:method "sendBroadcast" "(Landroid/content/Intent;Ljava/lang/String;)V" (intent receiver-permission)
      (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "sendBroadcast" "(Landroid/content/Intent;Ljava/lang/String;)V" intent receiver-permission))
  (:method "sendOrderedBroadcast" "(Landroid/content/Intent;Ljava/lang/String;)V" (intent receiver-permission)
      (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "sendOrderedBroadcast" "(Landroid/content/Intent;Ljava/lang/String;)V" intent receiver-permission))
  (:method "sendOrderedBroadcast"
      "(Landroid/content/Intent;Ljava/lang/String;Landroid/content/BroadcastReceiver;Landroid/os/Handler;ILjava/lang/String;Landroid/os/Bundle;)V"
      (intent receiver-permission result-receiver scheduler initial-code initial-data initial-extras)
      (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "sendOrderedBroadcast"
      "(Landroid/content/Intent;Ljava/lang/String;Landroid/content/BroadcastReceiver;Landroid/os/Handler;ILjava/lang/String;Landroid/os/Bundle;)V"
      intent receiver-permission result-receiver scheduler initial-code initial-data initial-extras))
  (:method "checkCallingOrSelfUriPermission" "(Landroid/net/Uri;I)I" (uri mode-flags) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "checkCallingOrSelfUriPermission" "(Landroid/net/Uri;I)I" uri
                   mode-flags)))
  (:method "createContextForSplit" "(Ljava/lang/String;)Landroid/content/Context;" (split-name) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "createContextForSplit"
                   "(Ljava/lang/String;)Landroid/content/Context;" split-name)))
  (:method "createWindowContext" "(Landroid/view/Display;ILandroid/os/Bundle;)Landroid/content/Context;"
      (display type options) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "createWindowContext"
                   "(Landroid/view/Display;ILandroid/os/Bundle;)Landroid/content/Context;" display type
                   options)))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;)Landroid/content/Intent;"
      (receiver filter) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "registerReceiver"
                   "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;)Landroid/content/Intent;"
                   receiver filter)))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;"
      (receiver filter flags) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "registerReceiver"
                   "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;"
                   receiver filter flags)))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;)Landroid/content/Intent;"
      (receiver filter broadcast-permission scheduler) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "registerReceiver"
                   "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;)Landroid/content/Intent;"
                   receiver filter broadcast-permission scheduler)))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;"
      (receiver filter broadcast-permission scheduler flags) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "registerReceiver"
                   "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;"
                   receiver filter broadcast-permission scheduler flags)))
  (:method "unregisterReceiver" "(Landroid/content/BroadcastReceiver;)V" (receiver) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "unregisterReceiver" "(Landroid/content/BroadcastReceiver;)V" receiver))
  (:method "startService" "(Landroid/content/Intent;)Landroid/content/ComponentName;" (service) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "startService"
                   "(Landroid/content/Intent;)Landroid/content/ComponentName;" service)))
  (:method "startForegroundService" "(Landroid/content/Intent;)Landroid/content/ComponentName;" (service)
      (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "startForegroundService"
                   "(Landroid/content/Intent;)Landroid/content/ComponentName;" service)))
  (:method "stopService" "(Landroid/content/Intent;)Z" (service) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "stopService" "(Landroid/content/Intent;)Z" service)))
  (:method "bindService" "(Landroid/content/Intent;Landroid/content/ServiceConnection;I)Z"
      (service conn flags) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "bindService"
                   "(Landroid/content/Intent;Landroid/content/ServiceConnection;I)Z" service conn flags)))
  (:method "unbindService" "(Landroid/content/ServiceConnection;)V" (conn) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "unbindService" "(Landroid/content/ServiceConnection;)V" conn))
  (:method "getSystemService" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getSystemService" "(Ljava/lang/String;)Ljava/lang/Object;"
                   name)))
  (:method "getSystemServiceName" "(Ljava/lang/Class;)Ljava/lang/String;" (service-class) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getSystemServiceName" "(Ljava/lang/Class;)Ljava/lang/String;"
                   service-class)))
  (:method "checkPermission" "(Ljava/lang/String;II)I" (permission pid uid) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "checkPermission" "(Ljava/lang/String;II)I" permission pid uid)))
  (:method "checkCallingOrSelfPermission" "(Ljava/lang/String;)I" (permission) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "checkCallingOrSelfPermission" "(Ljava/lang/String;)I"
                   permission)))
  (:method "checkSelfPermission" "(Ljava/lang/String;)I" (permission) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "checkSelfPermission" "(Ljava/lang/String;)I" permission)))
  (:method "checkCallingPermission" "(Ljava/lang/String;)I" (permission) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "checkCallingPermission" "(Ljava/lang/String;)I" permission)))
  (:method "enforceCallingOrSelfPermission" "(Ljava/lang/String;Ljava/lang/String;)V" (permission message)
      (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "enforceCallingOrSelfPermission" "(Ljava/lang/String;Ljava/lang/String;)V" permission message))
  (:method "checkUriPermission" "(Landroid/net/Uri;III)I" (uri pid uid mode-flags) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "checkUriPermission" "(Landroid/net/Uri;III)I" uri pid uid
                   mode-flags)))
  (:method "grantUriPermission" "(Ljava/lang/String;Landroid/net/Uri;I)V" (to-package uri mode-flags)
      (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "grantUriPermission" "(Ljava/lang/String;Landroid/net/Uri;I)V" to-package uri mode-flags))
  (:method "revokeUriPermission" "(Landroid/net/Uri;I)V" (uri mode-flags) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "revokeUriPermission" "(Landroid/net/Uri;I)V" uri mode-flags))
  (:method "createPackageContext" "(Ljava/lang/String;I)Landroid/content/Context;" (package-name flags)
      (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "createPackageContext"
                   "(Ljava/lang/String;I)Landroid/content/Context;" package-name flags)))
  (:method "createConfigurationContext" "(Landroid/content/res/Configuration;)Landroid/content/Context;"
      (override-configuration) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "createConfigurationContext"
                   "(Landroid/content/res/Configuration;)Landroid/content/Context;" override-configuration)))
  (:method "createDisplayContext" "(Landroid/view/Display;)Landroid/content/Context;" (display) (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "createDisplayContext"
                   "(Landroid/view/Display;)Landroid/content/Context;" display)))
  (:method "createDeviceProtectedStorageContext" "()Landroid/content/Context;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "createDeviceProtectedStorageContext"
                   "()Landroid/content/Context;")))
  (:method "isDeviceProtectedStorage" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "isDeviceProtectedStorage" "()Z")))
  (:method "getMainExecutor" "()Ljava/util/concurrent/Executor;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getMainExecutor" "()Ljava/util/concurrent/Executor;")))
  (:method "getOpPackageName" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getOpPackageName" "()Ljava/lang/String;")))
  (:method "getAttributionTag" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getAttributionTag" "()Ljava/lang/String;")))
  (:method "getAttributionSource" "()Landroid/content/AttributionSource;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getAttributionSource" "()Landroid/content/AttributionSource;")))
  (:method "isRestricted" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "isRestricted" "()Z")))
  (:method "getDisplay" "()Landroid/view/Display;" () (:public)
    (java-return (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getDisplay" "()Landroid/view/Display;")))
  (:method "registerComponentCallbacks" "(Landroid/content/ComponentCallbacks;)V" (callback) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "registerComponentCallbacks" "(Landroid/content/ComponentCallbacks;)V" callback))
  (:method "unregisterComponentCallbacks" "(Landroid/content/ComponentCallbacks;)V" (callback) (:public)
    (dex-invoke-virtual (java-field "mBase" "Landroid/content/Context;") "Landroid/content/Context;"
      "unregisterComponentCallbacks" "(Landroid/content/ComponentCallbacks;)V" callback)))
(java-class "Landroid/content/DialogInterface;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/content/DialogInterface.java")
  (:field "BUTTON_POSITIVE" "I" (:public :static :final) -1)
  (:field "BUTTON_NEGATIVE" "I" (:public :static :final) -2)
  (:field "BUTTON_NEUTRAL" "I" (:public :static :final) -3)
  (:method "cancel" "()V" () (:public :abstract))
  (:method "dismiss" "()V" () (:public :abstract)))
(java-class "Landroid/content/DialogInterface$OnCancelListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/content/DialogInterface.java" :outer "Landroid/content/DialogInterface;")
  (:method "onCancel" "(Landroid/content/DialogInterface;)V" (dialog) (:public :abstract)))
(java-class "Landroid/content/DialogInterface$OnDismissListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/content/DialogInterface.java" :outer "Landroid/content/DialogInterface;")
  (:method "onDismiss" "(Landroid/content/DialogInterface;)V" (dialog) (:public :abstract)))
(java-class "Landroid/content/DialogInterface$OnShowListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/content/DialogInterface.java" :outer "Landroid/content/DialogInterface;")
  (:method "onShow" "(Landroid/content/DialogInterface;)V" (dialog) (:public :abstract)))
(java-class "Landroid/content/DialogInterface$OnClickListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/content/DialogInterface.java" :outer "Landroid/content/DialogInterface;")
  (:method "onClick" "(Landroid/content/DialogInterface;I)V" (dialog which) (:public :abstract)))
(java-class "Landroid/content/DialogInterface$OnMultiChoiceClickListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/content/DialogInterface.java" :outer "Landroid/content/DialogInterface;")
  (:method "onClick" "(Landroid/content/DialogInterface;IZ)V" (dialog which is-checked) (:public :abstract)))
(java-class "Landroid/content/DialogInterface$OnKeyListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/content/DialogInterface.java" :outer "Landroid/content/DialogInterface;")
  (:method "onKey" "(Landroid/content/DialogInterface;ILandroid/view/KeyEvent;)Z" (dialog key-code event)
      (:public :abstract)))
(java-class "Landroid/content/Intent;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;" "Ljava/lang/Cloneable;")
    :access (:public) :source "android/content/Intent.java")
  (:field "ACTION_MAIN" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.MAIN"))
  (:field "ACTION_VIEW" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.VIEW"))
  (:field "ACTION_SEND" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.SEND"))
  (:field "ACTION_SENDTO" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.SENDTO"))
  (:field "ACTION_EDIT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.EDIT"))
  (:field "ACTION_PICK" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.PICK"))
  (:field "ACTION_GET_CONTENT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.GET_CONTENT"))
  (:field "ACTION_OPEN_DOCUMENT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.OPEN_DOCUMENT"))
  (:field "ACTION_CREATE_DOCUMENT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.CREATE_DOCUMENT"))
  (:field "ACTION_CHOOSER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.CHOOSER"))
  (:field "ACTION_OPEN_DOCUMENT_TREE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.OPEN_DOCUMENT_TREE"))
  (:field "ACTION_BOOT_COMPLETED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.BOOT_COMPLETED"))
  (:field "ACTION_TIME_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.TIME_SET"))
  (:field "ACTION_TIMEZONE_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.TIMEZONE_CHANGED"))
  (:field "ACTION_LOCALE_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.LOCALE_CHANGED"))
  (:field "ACTION_CONFIGURATION_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.CONFIGURATION_CHANGED"))
  (:field "ACTION_SCREEN_ON" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.SCREEN_ON"))
  (:field "ACTION_SCREEN_OFF" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.SCREEN_OFF"))
  (:field "ACTION_POWER_CONNECTED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.ACTION_POWER_CONNECTED"))
  (:field "ACTION_POWER_DISCONNECTED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.ACTION_POWER_DISCONNECTED"))
  (:field "ACTION_BATTERY_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.BATTERY_CHANGED"))
  (:field "ACTION_BATTERY_LOW" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.BATTERY_LOW"))
  (:field "ACTION_BATTERY_OKAY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.BATTERY_OKAY"))
  (:field "ACTION_DEVICE_STORAGE_LOW" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.DEVICE_STORAGE_LOW"))
  (:field "ACTION_DEVICE_STORAGE_OK" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.DEVICE_STORAGE_OK"))
  (:field "ACTION_PACKAGE_REPLACED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.PACKAGE_REPLACED"))
  (:field "ACTION_MY_PACKAGE_REPLACED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.MY_PACKAGE_REPLACED"))
  (:field "ACTION_CLOSE_SYSTEM_DIALOGS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.CLOSE_SYSTEM_DIALOGS"))
  (:field "ACTION_DIAL" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.DIAL"))
  (:field "ACTION_INSERT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.INSERT"))
  (:field "ACTION_DELETE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.DELETE"))
  (:field "ACTION_APPLICATION_DETAILS_SETTINGS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.settings.APPLICATION_DETAILS_SETTINGS"))
  (:field "CATEGORY_DEFAULT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.category.DEFAULT"))
  (:field "CATEGORY_LAUNCHER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.category.LAUNCHER"))
  (:field "CATEGORY_BROWSABLE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.category.BROWSABLE"))
  (:field "CATEGORY_OPENABLE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.category.OPENABLE"))
  (:field "CATEGORY_HOME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.category.HOME"))
  (:field "CATEGORY_LEANBACK_LAUNCHER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.category.LEANBACK_LAUNCHER"))
  (:field "EXTRA_TEXT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.TEXT"))
  (:field "EXTRA_SUBJECT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.SUBJECT"))
  (:field "EXTRA_STREAM" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.STREAM"))
  (:field "EXTRA_TITLE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.TITLE"))
  (:field "EXTRA_INTENT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.INTENT"))
  (:field "EXTRA_EMAIL" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.EMAIL"))
  (:field "EXTRA_MIME_TYPES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.MIME_TYPES"))
  (:field "EXTRA_ALLOW_MULTIPLE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.ALLOW_MULTIPLE"))
  (:field "EXTRA_LOCAL_ONLY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.LOCAL_ONLY"))
  (:field "EXTRA_HTML_TEXT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.HTML_TEXT"))
  (:field "EXTRA_CHOOSER_TARGETS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.CHOOSER_TARGETS"))
  (:field "EXTRA_INITIAL_INTENTS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.INITIAL_INTENTS"))
  (:field "EXTRA_PACKAGE_NAME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.extra.PACKAGE_NAME"))
  (:field "FLAG_GRANT_READ_URI_PERMISSION" "I" (:public :static :final) 1)
  (:field "FLAG_GRANT_WRITE_URI_PERMISSION" "I" (:public :static :final) 2)
  (:field "FLAG_FROM_BACKGROUND" "I" (:public :static :final) 4)
  (:field "FLAG_DEBUG_LOG_RESOLUTION" "I" (:public :static :final) 8)
  (:field "FLAG_EXCLUDE_STOPPED_PACKAGES" "I" (:public :static :final) 16)
  (:field "FLAG_INCLUDE_STOPPED_PACKAGES" "I" (:public :static :final) 32)
  (:field "FLAG_GRANT_PERSISTABLE_URI_PERMISSION" "I" (:public :static :final) 64)
  (:field "FLAG_GRANT_PREFIX_URI_PERMISSION" "I" (:public :static :final) 128)
  (:field "FLAG_ACTIVITY_NO_HISTORY" "I" (:public :static :final) 1073741824)
  (:field "FLAG_ACTIVITY_SINGLE_TOP" "I" (:public :static :final) 536870912)
  (:field "FLAG_ACTIVITY_NEW_TASK" "I" (:public :static :final) 268435456)
  (:field "FLAG_ACTIVITY_MULTIPLE_TASK" "I" (:public :static :final) 134217728)
  (:field "FLAG_ACTIVITY_CLEAR_TOP" "I" (:public :static :final) 67108864)
  (:field "FLAG_ACTIVITY_FORWARD_RESULT" "I" (:public :static :final) 33554432)
  (:field "FLAG_ACTIVITY_EXCLUDE_FROM_RECENTS" "I" (:public :static :final) 8388608)
  (:field "FLAG_ACTIVITY_REORDER_TO_FRONT" "I" (:public :static :final) 131072)
  (:field "FLAG_ACTIVITY_NO_ANIMATION" "I" (:public :static :final) 65536)
  (:field "FLAG_ACTIVITY_CLEAR_TASK" "I" (:public :static :final) 32768)
  (:field "FLAG_ACTIVITY_TASK_ON_HOME" "I" (:public :static :final) 16384)
  (:field "FLAG_ACTIVITY_NEW_DOCUMENT" "I" (:public :static :final) 524288)
  (:field "FLAG_RECEIVER_REGISTERED_ONLY" "I" (:public :static :final) 1073741824)
  (:field "FLAG_RECEIVER_FOREGROUND" "I" (:public :static :final) 268435456)
  (:field "FILL_IN_ACTION" "I" (:public :static :final) 1)
  (:field "FILL_IN_DATA" "I" (:public :static :final) 2)
  (:field "FILL_IN_CATEGORIES" "I" (:public :static :final) 4)
  (:field "FILL_IN_COMPONENT" "I" (:public :static :final) 8)
  (:field "FILL_IN_PACKAGE" "I" (:public :static :final) 16)
  (:field "URI_INTENT_SCHEME" "I" (:public :static :final) 1)
  (:field "action" "Ljava/lang/String;" (:private))
  (:field "type" "Ljava/lang/String;" (:private))
  (:field "pkg" "Ljava/lang/String;" (:private))
  (:field "identifier" "Ljava/lang/String;" (:private))
  (:field "data" "Landroid/net/Uri;" (:private))
  (:field "component" "Landroid/content/ComponentName;" (:private))
  (:field "flags" "I" (:private))
  (:field "categories" "Ljava/util/TreeSet;" (:private))
  (:field "extras" "Landroid/os/Bundle;" (:private))
  (:field "clipData" "Landroid/content/ClipData;" (:private))
  (:field "selector" "Landroid/content/Intent;" (:private))
  (:field "sourceBounds" "Landroid/graphics/Rect;" (:private))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Landroid/content/Intent;)V" (o) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "action" "Ljava/lang/String;" (dex-iget-object o :self "action" "Ljava/lang/String;"))
    (java-set-field "type" "Ljava/lang/String;" (dex-iget-object o :self "type" "Ljava/lang/String;"))
    (java-set-field "pkg" "Ljava/lang/String;" (dex-iget-object o :self "pkg" "Ljava/lang/String;"))
    (java-set-field "data" "Landroid/net/Uri;" (dex-iget-object o :self "data" "Landroid/net/Uri;"))
    (java-set-field "component" "Landroid/content/ComponentName;"
      (dex-iget-object o :self "component" "Landroid/content/ComponentName;"))
    (java-set-field "flags" "I" (dex-iget o :self "flags" "I"))
    (java-set-field "identifier" "Ljava/lang/String;"
      (dex-iget-object o :self "identifier" "Ljava/lang/String;"))
    (java-set-field "clipData" "Landroid/content/ClipData;"
      (dex-iget-object o :self "clipData" "Landroid/content/ClipData;"))
    (when (dex-if-nez (dex-iget-object o :self "sourceBounds" "Landroid/graphics/Rect;"))
      (java-set-field "sourceBounds" "Landroid/graphics/Rect;"
        (java-new "Landroid/graphics/Rect;" "(Landroid/graphics/Rect;)V"
          (dex-iget-object o :self "sourceBounds" "Landroid/graphics/Rect;"))))
    (when (dex-if-nez (dex-iget-object o :self "categories" "Ljava/util/TreeSet;"))
      (java-set-field "categories" "Ljava/util/TreeSet;"
        (java-new "Ljava/util/TreeSet;" "(Ljava/util/SortedSet;)V"
          (dex-iget-object o :self "categories" "Ljava/util/TreeSet;"))))
    (when (dex-if-nez (dex-iget-object o :self "extras" "Landroid/os/Bundle;"))
      (java-set-field "extras" "Landroid/os/Bundle;"
        (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V"
          (dex-iget-object o :self "extras" "Landroid/os/Bundle;")))))
  (:method "<init>" "(Ljava/lang/String;)V" (action) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "action" "Ljava/lang/String;" action))
  (:method "<init>" "(Ljava/lang/String;Landroid/net/Uri;)V" (action uri) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "action" "Ljava/lang/String;" action)
    (java-set-field "data" "Landroid/net/Uri;" uri))
  (:method "<init>" "(Landroid/content/Context;Ljava/lang/Class;)V" (package-context cls)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "component" "Landroid/content/ComponentName;"
      (java-new "Landroid/content/ComponentName;" "(Landroid/content/Context;Ljava/lang/Class;)V"
        package-context cls)))
  (:method "<init>" "(Ljava/lang/String;Landroid/net/Uri;Landroid/content/Context;Ljava/lang/Class;)V"
      (action uri package-context cls) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Landroid/net/Uri;)V" action uri)
    (java-set-field "component" "Landroid/content/ComponentName;"
      (java-new "Landroid/content/ComponentName;" "(Landroid/content/Context;Ljava/lang/Class;)V"
        package-context cls)))
  (:method "createChooser" "(Landroid/content/Intent;Ljava/lang/CharSequence;)Landroid/content/Intent;"
      (target title) (:public :static)
    (let ((i (java-new :self "(Ljava/lang/String;)V"
               (dex-sget-object :self "ACTION_CHOOSER" "Ljava/lang/String;"))))
      (dex-invoke-virtual i :self "putExtra"
        "(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;"
        (dex-sget-object :self "EXTRA_INTENT" "Ljava/lang/String;") target)
      (java-return i)))
  (:method "createChooser"
      "(Landroid/content/Intent;Ljava/lang/CharSequence;Landroid/content/IntentSender;)Landroid/content/Intent;"
      (target title sender) (:public :static)
    (let ((i (dex-invoke-static :self "createChooser"
               "(Landroid/content/Intent;Ljava/lang/CharSequence;)Landroid/content/Intent;" target title)))
      (when (dex-if-nez title)
        (dex-invoke-virtual i :self "putExtra"
          "(Ljava/lang/String;Ljava/lang/CharSequence;)Landroid/content/Intent;"
          (dex-sget-object :self "EXTRA_TITLE" "Ljava/lang/String;") title))
      (java-return i)))
  (:method "makeMainActivity" "(Landroid/content/ComponentName;)Landroid/content/Intent;" (main-activity)
      (:public :static)
    (let ((i (java-new :self "(Ljava/lang/String;)V"
               (dex-sget-object :self "ACTION_MAIN" "Ljava/lang/String;"))))
      (dex-invoke-virtual i :self "setComponent" "(Landroid/content/ComponentName;)Landroid/content/Intent;"
        main-activity)
      (dex-invoke-virtual i :self "addCategory" "(Ljava/lang/String;)Landroid/content/Intent;"
        (dex-sget-object :self "CATEGORY_LAUNCHER" "Ljava/lang/String;"))
      (java-return i)))
  (:method "makeMainSelectorActivity" "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;"
      (selector-action selector-category) (:public :static)
    (let ((i (java-new :self "(Ljava/lang/String;)V"
               (dex-sget-object :self "ACTION_MAIN" "Ljava/lang/String;"))))
      (dex-invoke-virtual i :self "addCategory" "(Ljava/lang/String;)Landroid/content/Intent;"
        (dex-sget-object :self "CATEGORY_LAUNCHER" "Ljava/lang/String;"))
      (let ((selector (java-new :self "()V")))
        (dex-invoke-virtual selector :self "setAction" "(Ljava/lang/String;)Landroid/content/Intent;"
          selector-action)
        (dex-invoke-virtual selector :self "addCategory" "(Ljava/lang/String;)Landroid/content/Intent;"
          selector-category)
        (dex-invoke-virtual i :self "setSelector" "(Landroid/content/Intent;)V" selector)
        (java-return i))))
  (:method "parseUri" "(Ljava/lang/String;I)Landroid/content/Intent;" (uri flags) (:public :static)
    (java-return (java-new :self "(Ljava/lang/String;Landroid/net/Uri;)V"
                   (dex-sget-object :self "ACTION_VIEW" "Ljava/lang/String;")
                   (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;" uri))))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (java-new :self "(Landroid/content/Intent;)V" this)))
  (:method "cloneFilter" "()Landroid/content/Intent;" () (:public)
    (let ((i (java-new :self "()V")))
      (dex-iput-object i :self "action" "Ljava/lang/String;" (java-field "action" "Ljava/lang/String;"))
      (dex-iput-object i :self "data" "Landroid/net/Uri;" (java-field "data" "Landroid/net/Uri;"))
      (dex-iput-object i :self "type" "Ljava/lang/String;" (java-field "type" "Ljava/lang/String;"))
      (dex-iput-object i :self "pkg" "Ljava/lang/String;" (java-field "pkg" "Ljava/lang/String;"))
      (dex-iput-object i :self "component" "Landroid/content/ComponentName;"
        (java-field "component" "Landroid/content/ComponentName;"))
      (java-return i)))
  (:method "getAction" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "action" "Ljava/lang/String;")))
  (:method "setAction" "(Ljava/lang/String;)Landroid/content/Intent;" (action) (:public)
    (java-set-field "action" "Ljava/lang/String;" action)
    (java-return this))
  (:method "getData" "()Landroid/net/Uri;" () (:public) (java-return (java-field "data" "Landroid/net/Uri;")))
  (:method "getDataString" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-nez (java-field "data" "Landroid/net/Uri;"))
                   (dex-invoke-virtual (java-field "data" "Landroid/net/Uri;") "Landroid/net/Uri;" "toString"
                     "()Ljava/lang/String;")
                   0)))
  (:method "getScheme" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-nez (java-field "data" "Landroid/net/Uri;"))
                   (dex-invoke-virtual (java-field "data" "Landroid/net/Uri;") "Landroid/net/Uri;" "getScheme"
                     "()Ljava/lang/String;")
                   0)))
  (:method "setData" "(Landroid/net/Uri;)Landroid/content/Intent;" (data) (:public)
    (java-set-field "data" "Landroid/net/Uri;" data)
    (java-set-field "type" "Ljava/lang/String;" 0)
    (java-return this))
  (:method "setDataAndNormalize" "(Landroid/net/Uri;)Landroid/content/Intent;" (data) (:public)
    (java-return (dex-invoke-virtual this :self "setData" "(Landroid/net/Uri;)Landroid/content/Intent;" data)))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "setType" "(Ljava/lang/String;)Landroid/content/Intent;" (type) (:public)
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "data" "Landroid/net/Uri;" 0)
    (java-return this))
  (:method "setTypeAndNormalize" "(Ljava/lang/String;)Landroid/content/Intent;" (type) (:public)
    (java-return (dex-invoke-virtual this :self "setType" "(Ljava/lang/String;)Landroid/content/Intent;" type)))
  (:method "setDataAndType" "(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/Intent;" (data type)
      (:public)
    (java-set-field "data" "Landroid/net/Uri;" data)
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-return this))
  (:method "resolveType" "(Landroid/content/Context;)Ljava/lang/String;" (context) (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "resolveType" "(Landroid/content/ContentResolver;)Ljava/lang/String;" (resolver) (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "resolveTypeIfNeeded" "(Landroid/content/ContentResolver;)Ljava/lang/String;" (resolver) (:public)
    (java-return (if (dex-if-nez (java-field "component" "Landroid/content/ComponentName;"))
                   (java-field "type" "Ljava/lang/String;")
                   (dex-invoke-virtual this :self "resolveType"
                     "(Landroid/content/ContentResolver;)Ljava/lang/String;" resolver))))
  (:method "getSourceBounds" "()Landroid/graphics/Rect;" () (:public)
    (java-return (java-field "sourceBounds" "Landroid/graphics/Rect;")))
  (:method "setSourceBounds" "(Landroid/graphics/Rect;)V" (r) (:public)
    (java-set-field "sourceBounds" "Landroid/graphics/Rect;"
      (if (dex-if-nez r) (java-new "Landroid/graphics/Rect;" "(Landroid/graphics/Rect;)V" r) 0)))
  (:method "getPackage" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "pkg" "Ljava/lang/String;")))
  (:method "setPackage" "(Ljava/lang/String;)Landroid/content/Intent;" (package-name) (:public)
    (java-set-field "pkg" "Ljava/lang/String;" package-name)
    (java-return this))
  (:method "getComponent" "()Landroid/content/ComponentName;" () (:public)
    (java-return (java-field "component" "Landroid/content/ComponentName;")))
  (:method "setComponent" "(Landroid/content/ComponentName;)Landroid/content/Intent;" (component) (:public)
    (java-set-field "component" "Landroid/content/ComponentName;" component)
    (java-return this))
  (:method "setClassName" "(Landroid/content/Context;Ljava/lang/String;)Landroid/content/Intent;"
      (package-context class-name) (:public)
    (java-set-field "component" "Landroid/content/ComponentName;"
      (java-new "Landroid/content/ComponentName;" "(Landroid/content/Context;Ljava/lang/String;)V"
        package-context class-name))
    (java-return this))
  (:method "setClassName" "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;"
      (package-name class-name) (:public)
    (java-set-field "component" "Landroid/content/ComponentName;"
      (java-new "Landroid/content/ComponentName;" "(Ljava/lang/String;Ljava/lang/String;)V" package-name
        class-name))
    (java-return this))
  (:method "setClass" "(Landroid/content/Context;Ljava/lang/Class;)Landroid/content/Intent;"
      (package-context cls) (:public)
    (java-set-field "component" "Landroid/content/ComponentName;"
      (java-new "Landroid/content/ComponentName;" "(Landroid/content/Context;Ljava/lang/Class;)V"
        package-context cls))
    (java-return this))
  (:method "resolveActivity" "(Landroid/content/pm/PackageManager;)Landroid/content/ComponentName;" (pm)
      (:public)
    (java-return (java-field "component" "Landroid/content/ComponentName;")))
  (:method "resolveActivityInfo" "(Landroid/content/pm/PackageManager;I)Landroid/content/pm/ActivityInfo;"
      (pm flags) (:public)
    (when (dex-if-nez (java-field "component" "Landroid/content/ComponentName;"))
      (dex-try
        (java-return (dex-invoke-virtual pm "Landroid/content/pm/PackageManager;" "getActivityInfo"
                       "(Landroid/content/ComponentName;I)Landroid/content/pm/ActivityInfo;"
                       (java-field "component" "Landroid/content/ComponentName;") flags))
        (:catch ("Landroid/content/pm/PackageManager$NameNotFoundException;") e (java-return 0))))
    (let ((info (dex-invoke-virtual pm "Landroid/content/pm/PackageManager;" "resolveActivity"
                  "(Landroid/content/Intent;I)Landroid/content/pm/ResolveInfo;" this
                  (dex-or-int flags (dex-sget "Landroid/content/pm/PackageManager;" "MATCH_DEFAULT_ONLY" "I")))))
      (java-return (if (dex-if-nez info)
                     (dex-iget-object info "Landroid/content/pm/ResolveInfo;" "activityInfo"
                       "Landroid/content/pm/ActivityInfo;")
                     0))))
  (:method "getFlags" "()I" () (:public) (java-return (java-field "flags" "I")))
  (:method "setFlags" "(I)Landroid/content/Intent;" (flags) (:public)
    (java-set-field "flags" "I" flags)
    (java-return this))
  (:method "addFlags" "(I)Landroid/content/Intent;" (flags) (:public)
    (java-set-field "flags" "I" (dex-or-int (java-field "flags" "I") flags))
    (java-return this))
  (:method "removeFlags" "(I)V" (flags) (:public)
    (java-set-field "flags" "I" (dex-and-int (java-field "flags" "I") (dex-not-int flags))))
  (:method "getIdentifier" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "identifier" "Ljava/lang/String;")))
  (:method "setIdentifier" "(Ljava/lang/String;)Landroid/content/Intent;" (identifier) (:public)
    (java-set-field "identifier" "Ljava/lang/String;" identifier)
    (java-return this))
  (:method "hasCategory" "(Ljava/lang/String;)Z" (category) (:public)
    (java-return (b2i (and
                        (dex-if-nez (java-field "categories" "Ljava/util/TreeSet;"))
                        (dex-if-nez (dex-invoke-virtual (java-field "categories" "Ljava/util/TreeSet;")
                                      "Ljava/util/TreeSet;" "contains" "(Ljava/lang/Object;)Z" category))))))
  (:method "getCategories" "()Ljava/util/Set;" () (:public)
    (java-return (java-field "categories" "Ljava/util/TreeSet;")))
  (:method "addCategory" "(Ljava/lang/String;)Landroid/content/Intent;" (category) (:public)
    (when (dex-if-eqz (java-field "categories" "Ljava/util/TreeSet;"))
      (java-set-field "categories" "Ljava/util/TreeSet;" (java-new "Ljava/util/TreeSet;" "()V")))
    (dex-invoke-virtual (java-field "categories" "Ljava/util/TreeSet;") "Ljava/util/TreeSet;" "add"
      "(Ljava/lang/Object;)Z" category)
    (java-return this))
  (:method "removeCategory" "(Ljava/lang/String;)V" (category) (:public)
    (when (dex-if-nez (java-field "categories" "Ljava/util/TreeSet;"))
      (dex-invoke-virtual (java-field "categories" "Ljava/util/TreeSet;") "Ljava/util/TreeSet;" "remove"
        "(Ljava/lang/Object;)Z" category)))
  (:method "getSelector" "()Landroid/content/Intent;" () (:public)
    (java-return (java-field "selector" :self)))
  (:method "setSelector" "(Landroid/content/Intent;)V" (selector) (:public)
    (java-set-field "selector" :self selector))
  (:method "getClipData" "()Landroid/content/ClipData;" () (:public)
    (java-return (java-field "clipData" "Landroid/content/ClipData;")))
  (:method "setClipData" "(Landroid/content/ClipData;)V" (clip) (:public)
    (java-set-field "clipData" "Landroid/content/ClipData;" clip))
  (:method "setExtrasClassLoader" "(Ljava/lang/ClassLoader;)V" (loader) (:public)
    (when (dex-if-nez (java-field "extras" "Landroid/os/Bundle;"))
      (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "setClassLoader"
        "(Ljava/lang/ClassLoader;)V" loader)))
  (:method "hasExtra" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (b2i (and
                        (dex-if-nez (java-field "extras" "Landroid/os/Bundle;"))
                        (dex-if-nez (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;")
                                      "Landroid/os/Bundle;" "containsKey" "(Ljava/lang/String;)Z" name))))))
  (:method "hasFileDescriptors" "()Z" () (:public) (java-return 0))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (if (dex-if-nez (java-field "extras" "Landroid/os/Bundle;"))
                   (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V"
                     (java-field "extras" "Landroid/os/Bundle;"))
                   0)))
  (:method "ex" "()Landroid/os/Bundle;" () (:private)
    (when (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
      (java-set-field "extras" "Landroid/os/Bundle;" (java-new "Landroid/os/Bundle;" "()V")))
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "putExtras" "(Landroid/content/Intent;)Landroid/content/Intent;" (src) (:public)
    (when (dex-if-nez (dex-iget-object src :self "extras" "Landroid/os/Bundle;"))
      (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
        "putAll" "(Landroid/os/Bundle;)V" (dex-iget-object src :self "extras" "Landroid/os/Bundle;")))
    (java-return this))
  (:method "putExtras" "(Landroid/os/Bundle;)Landroid/content/Intent;" (extras) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putAll" "(Landroid/os/Bundle;)V" extras)
    (java-return this))
  (:method "replaceExtras" "(Landroid/content/Intent;)Landroid/content/Intent;" (src) (:public)
    (java-set-field "extras" "Landroid/os/Bundle;"
      (if (dex-if-nez (dex-iget-object src :self "extras" "Landroid/os/Bundle;"))
        (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V"
          (dex-iget-object src :self "extras" "Landroid/os/Bundle;"))
        0))
    (java-return this))
  (:method "replaceExtras" "(Landroid/os/Bundle;)Landroid/content/Intent;" (extras) (:public)
    (java-set-field "extras" "Landroid/os/Bundle;"
      (if (dex-if-nez extras) (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V" extras) 0))
    (java-return this))
  (:method "removeExtra" "(Ljava/lang/String;)V" (name) (:public)
    (when (dex-if-nez (java-field "extras" "Landroid/os/Bundle;"))
      (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "remove"
        "(Ljava/lang/String;)V" name)))
  (:method "putExtra" "(Ljava/lang/String;Z)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putBoolean" "(Ljava/lang/String;Z)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;B)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putByte" "(Ljava/lang/String;B)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;C)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putChar" "(Ljava/lang/String;C)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;S)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putShort" "(Ljava/lang/String;S)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;I)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putInt" "(Ljava/lang/String;I)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;J)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putLong" "(Ljava/lang/String;J)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;F)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putFloat" "(Ljava/lang/String;F)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;D)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putDouble" "(Ljava/lang/String;D)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putString" "(Ljava/lang/String;Ljava/lang/String;)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;Ljava/lang/CharSequence;)Landroid/content/Intent;" (name value)
      (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putCharSequence" "(Ljava/lang/String;Ljava/lang/CharSequence;)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;" (name value)
      (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putParcelable" "(Ljava/lang/String;Landroid/os/Parcelable;)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;[Landroid/os/Parcelable;)Landroid/content/Intent;" (name value)
      (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putParcelableArray" "(Ljava/lang/String;[Landroid/os/Parcelable;)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;Ljava/io/Serializable;)Landroid/content/Intent;" (name value)
      (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putSerializable" "(Ljava/lang/String;Ljava/io/Serializable;)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;[Z)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putBooleanArray" "(Ljava/lang/String;[Z)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;[B)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putByteArray" "(Ljava/lang/String;[B)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;[I)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putIntArray" "(Ljava/lang/String;[I)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;[J)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putLongArray" "(Ljava/lang/String;[J)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;[Ljava/lang/String;)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putStringArray" "(Ljava/lang/String;[Ljava/lang/String;)V" name value)
    (java-return this))
  (:method "putExtra" "(Ljava/lang/String;Landroid/os/Bundle;)Landroid/content/Intent;" (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putBundle" "(Ljava/lang/String;Landroid/os/Bundle;)V" name value)
    (java-return this))
  (:method "putParcelableArrayListExtra" "(Ljava/lang/String;Ljava/util/ArrayList;)Landroid/content/Intent;"
      (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putParcelableArrayList" "(Ljava/lang/String;Ljava/util/ArrayList;)V" name value)
    (java-return this))
  (:method "putIntegerArrayListExtra" "(Ljava/lang/String;Ljava/util/ArrayList;)Landroid/content/Intent;"
      (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putIntegerArrayList" "(Ljava/lang/String;Ljava/util/ArrayList;)V" name value)
    (java-return this))
  (:method "putStringArrayListExtra" "(Ljava/lang/String;Ljava/util/ArrayList;)Landroid/content/Intent;"
      (name value) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
      "putStringArrayList" "(Ljava/lang/String;Ljava/util/ArrayList;)V" name value)
    (java-return this))
  (:method "getBooleanExtra" "(Ljava/lang/String;Z)Z" (name def) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   def
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getBoolean" "(Ljava/lang/String;Z)Z" name def))))
  (:method "getByteExtra" "(Ljava/lang/String;B)B" (name def) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   def
                   (dex-invoke-virtual
                     (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                       "getByte" "(Ljava/lang/String;B)Ljava/lang/Byte;" name def) "Ljava/lang/Byte;"
                     "byteValue" "()B"))))
  (:method "getShortExtra" "(Ljava/lang/String;S)S" (name def) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   def
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getShort" "(Ljava/lang/String;S)S" name def))))
  (:method "getCharExtra" "(Ljava/lang/String;C)C" (name def) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   def
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getChar" "(Ljava/lang/String;C)C" name def))))
  (:method "getIntExtra" "(Ljava/lang/String;I)I" (name def) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   def
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getInt" "(Ljava/lang/String;I)I" name def))))
  (:method "getLongExtra" "(Ljava/lang/String;J)J" (name def) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   def
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getLong" "(Ljava/lang/String;J)J" name def))))
  (:method "getFloatExtra" "(Ljava/lang/String;F)F" (name def) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   def
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getFloat" "(Ljava/lang/String;F)F" name def))))
  (:method "getDoubleExtra" "(Ljava/lang/String;D)D" (name def) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   def
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getDouble" "(Ljava/lang/String;D)D" name def))))
  (:method "getStringExtra" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getString" "(Ljava/lang/String;)Ljava/lang/String;" name))))
  (:method "getCharSequenceExtra" "(Ljava/lang/String;)Ljava/lang/CharSequence;" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getCharSequence" "(Ljava/lang/String;)Ljava/lang/CharSequence;" name))))
  (:method "getParcelableExtra" "(Ljava/lang/String;)Landroid/os/Parcelable;" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getParcelable" "(Ljava/lang/String;)Landroid/os/Parcelable;" name))))
  (:method "getParcelableExtra" "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" (name clazz)
      (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getParcelable" "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" name clazz))))
  (:method "getParcelableArrayExtra" "(Ljava/lang/String;)[Landroid/os/Parcelable;" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getParcelableArray" "(Ljava/lang/String;)[Landroid/os/Parcelable;" name))))
  (:method "getParcelableArrayListExtra" "(Ljava/lang/String;)Ljava/util/ArrayList;" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getParcelableArrayList" "(Ljava/lang/String;)Ljava/util/ArrayList;" name))))
  (:method "getSerializableExtra" "(Ljava/lang/String;)Ljava/io/Serializable;" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getSerializable" "(Ljava/lang/String;)Ljava/io/Serializable;" name))))
  (:method "getSerializableExtra" "(Ljava/lang/String;Ljava/lang/Class;)Ljava/io/Serializable;" (name clazz)
      (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getSerializable" "(Ljava/lang/String;Ljava/lang/Class;)Ljava/io/Serializable;" name
                     clazz))))
  (:method "getIntegerArrayListExtra" "(Ljava/lang/String;)Ljava/util/ArrayList;" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getIntegerArrayList" "(Ljava/lang/String;)Ljava/util/ArrayList;" name))))
  (:method "getStringArrayListExtra" "(Ljava/lang/String;)Ljava/util/ArrayList;" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getStringArrayList" "(Ljava/lang/String;)Ljava/util/ArrayList;" name))))
  (:method "getBooleanArrayExtra" "(Ljava/lang/String;)[Z" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getBooleanArray" "(Ljava/lang/String;)[Z" name))))
  (:method "getByteArrayExtra" "(Ljava/lang/String;)[B" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getByteArray" "(Ljava/lang/String;)[B" name))))
  (:method "getIntArrayExtra" "(Ljava/lang/String;)[I" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getIntArray" "(Ljava/lang/String;)[I" name))))
  (:method "getLongArrayExtra" "(Ljava/lang/String;)[J" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getLongArray" "(Ljava/lang/String;)[J" name))))
  (:method "getStringArrayExtra" "(Ljava/lang/String;)[Ljava/lang/String;" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getStringArray" "(Ljava/lang/String;)[Ljava/lang/String;" name))))
  (:method "getBundleExtra" "(Ljava/lang/String;)Landroid/os/Bundle;" (name) (:public)
    (java-return (if (dex-if-eqz (java-field "extras" "Landroid/os/Bundle;"))
                   0
                   (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                     "getBundle" "(Ljava/lang/String;)Landroid/os/Bundle;" name))))
  (:method "filterEquals" "(Landroid/content/Intent;)Z" (o) (:public)
    (java-return (b2i (and
                        (and
                          (and
                            (and
                              (and
                                (and
                                  (and
                                    (dex-if-nez o)
                                    (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                                  "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                                  (java-field "action" "Ljava/lang/String;")
                                                  (dex-iget-object o :self "action" "Ljava/lang/String;"))))
                                  (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                                "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                                (java-field "data" "Landroid/net/Uri;")
                                                (dex-iget-object o :self "data" "Landroid/net/Uri;"))))
                                (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                              "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                              (java-field "type" "Ljava/lang/String;")
                                              (dex-iget-object o :self "type" "Ljava/lang/String;"))))
                              (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                            "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                            (java-field "pkg" "Ljava/lang/String;")
                                            (dex-iget-object o :self "pkg" "Ljava/lang/String;"))))
                            (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                          "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                          (java-field "component" "Landroid/content/ComponentName;")
                                          (dex-iget-object o :self "component"
                                            "Landroid/content/ComponentName;"))))
                          (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                        "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                        (java-field "categories" "Ljava/util/TreeSet;")
                                        (dex-iget-object o :self "categories" "Ljava/util/TreeSet;"))))
                        (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                      "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                      (java-field "identifier" "Ljava/lang/String;")
                                      (dex-iget-object o :self "identifier" "Ljava/lang/String;")))))))
  (:method "filterHashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hash" "([Ljava/lang/Object;)I"
                   (java-array "[Ljava/lang/Object;" (java-field "action" "Ljava/lang/String;")
                     (java-field "data" "Landroid/net/Uri;") (java-field "type" "Ljava/lang/String;")
                     (java-field "pkg" "Ljava/lang/String;")
                     (java-field "component" "Landroid/content/ComponentName;")
                     (java-field "categories" "Ljava/util/TreeSet;")
                     (java-field "identifier" "Ljava/lang/String;")))))
  (:method "fillIn" "(Landroid/content/Intent;I)I" (other flags) (:public)
    (when (dex-if-eqz (java-field "action" "Ljava/lang/String;"))
      (java-set-field "action" "Ljava/lang/String;"
        (dex-iget-object other :self "action" "Ljava/lang/String;")))
    (when (and
            (dex-if-eqz (java-field "data" "Landroid/net/Uri;"))
            (dex-if-eqz (java-field "type" "Ljava/lang/String;")))
      (progn
        (java-set-field "data" "Landroid/net/Uri;" (dex-iget-object other :self "data" "Landroid/net/Uri;"))
        (java-set-field "type" "Ljava/lang/String;" (dex-iget-object other :self "type" "Ljava/lang/String;"))))
    (when (dex-if-eqz (java-field "component" "Landroid/content/ComponentName;"))
      (java-set-field "component" "Landroid/content/ComponentName;"
        (dex-iget-object other :self "component" "Landroid/content/ComponentName;")))
    (when (dex-if-nez (dex-iget-object other :self "extras" "Landroid/os/Bundle;"))
      (dex-invoke-virtual (dex-invoke-direct this :self "ex" "()Landroid/os/Bundle;") "Landroid/os/Bundle;"
        "putAll" "(Landroid/os/Bundle;)V" (dex-iget-object other :self "extras" "Landroid/os/Bundle;")))
    (java-return 0))
  (:method "toUri" "(I)Ljava/lang/String;" (flags) (:public)
    (java-return (java-string
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "data" "Landroid/net/Uri;"))
                                           (dex-invoke-virtual (java-field "data" "Landroid/net/Uri;")
                                             "Landroid/net/Uri;" "toString" "()Ljava/lang/String;")
                                           (dex-const-string ""))) "#Intent;"
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "action" "Ljava/lang/String;"))
                                           (java-string "action="
                                             ("Ljava/lang/String;" (java-field "action" "Ljava/lang/String;"))
                                             ";")
                                           (dex-const-string ""))) "end")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "Intent { "
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "action" "Ljava/lang/String;"))
                                           (java-string "act="
                                             ("Ljava/lang/String;" (java-field "action" "Ljava/lang/String;"))
                                             " ")
                                           (dex-const-string "")))
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "data" "Landroid/net/Uri;"))
                                           (java-string "dat="
                                             ("Ljava/lang/Object;" (java-field "data" "Landroid/net/Uri;"))
                                             " ")
                                           (dex-const-string "")))
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "component"
                                                           "Landroid/content/ComponentName;"))
                                           (java-string "cmp="
                                             ("Ljava/lang/String;" (dex-invoke-virtual
                                                                     (java-field "component"
                                                                       "Landroid/content/ComponentName;")
                                                                     "Landroid/content/ComponentName;"
                                                                     "flattenToShortString"
                                                                     "()Ljava/lang/String;")) " ")
                                           (dex-const-string "")))
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "extras" "Landroid/os/Bundle;"))
                                           (dex-const-string "(has extras) ")
                                           (dex-const-string ""))) "}")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V"
      (java-new :self "(Landroid/content/Intent;)V" this)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/content/Intent$1;" "()V"))))
(java-class "Landroid/content/Intent$ShortcutIconResource;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static)
    :source "android/content/Intent.java" :outer "Landroid/content/Intent;")
  (:field "packageName" "Ljava/lang/String;" (:public))
  (:field "resourceName" "Ljava/lang/String;" (:public))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "fromContext" "(Landroid/content/Context;I)Landroid/content/Intent$ShortcutIconResource;"
      (context resource-id) (:public :static)
    (let ((r (java-new :self "()V")))
      (dex-iput-object r :self "packageName" "Ljava/lang/String;"
        (dex-invoke-virtual context "Landroid/content/Context;" "getPackageName" "()Ljava/lang/String;"))
      (dex-iput-object r :self "resourceName" "Ljava/lang/String;"
        (dex-invoke-virtual
          (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
            "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;" "getResourceName"
          "(I)Ljava/lang/String;" resource-id))
      (java-return r)))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "resourceName" "Ljava/lang/String;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "packageName" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "resourceName" "Ljava/lang/String;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/content/Intent$ShortcutIconResource$1;" "()V"))))
(java-class "Landroid/content/Intent$ShortcutIconResource$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/content/Intent.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/content/Intent$ShortcutIconResource;" (in)
      (:public)
    (let ((r (java-new "Landroid/content/Intent$ShortcutIconResource;" "()V")))
      (dex-iput-object r "Landroid/content/Intent$ShortcutIconResource;" "packageName" "Ljava/lang/String;"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;"))
      (dex-iput-object r "Landroid/content/Intent$ShortcutIconResource;" "resourceName" "Ljava/lang/String;"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;"))
      (java-return r)))
  (:method "newArray" "(I)[Landroid/content/Intent$ShortcutIconResource;" (size) (:public)
    (java-return (dex-new-array "[Landroid/content/Intent$ShortcutIconResource;" size))))
(java-class "Landroid/content/Intent$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/content/Intent.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/content/Intent;" (in) (:public)
    (java-return (dex-check-cast "Landroid/content/Intent;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/content/Intent;" (size) (:public)
    (java-return (dex-new-array "[Landroid/content/Intent;" size))))
(java-class "Landroid/content/IntentFilter;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/IntentFilter.java")
  (:field "SYSTEM_HIGH_PRIORITY" "I" (:public :static :final) 1000)
  (:field "SYSTEM_LOW_PRIORITY" "I" (:public :static :final) -1000)
  (:field "MATCH_CATEGORY_EMPTY" "I" (:public :static :final) 1048576)
  (:field "MATCH_ADJUSTMENT_NORMAL" "I" (:public :static :final) 32768)
  (:field "NO_MATCH_ACTION" "I" (:public :static :final) -3)
  (:field "actions" "Ljava/util/ArrayList;" (:private :final))
  (:field "categories" "Ljava/util/ArrayList;" (:private :final))
  (:field "schemes" "Ljava/util/ArrayList;" (:private :final))
  (:field "types" "Ljava/util/ArrayList;" (:private :final))
  (:field "priority" "I" (:private))
  (:field "authorities" "Ljava/util/ArrayList;" (:private :final))
  (:field "paths" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "actions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "categories" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "schemes" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "types" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "authorities" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "paths" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "<init>" "(Ljava/lang/String;)V" (action) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "actions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "categories" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "schemes" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "types" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "authorities" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "paths" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-invoke-virtual this :self "addAction" "(Ljava/lang/String;)V" action))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (action data-type) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "actions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "categories" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "schemes" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "types" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "authorities" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "paths" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-invoke-virtual this :self "addAction" "(Ljava/lang/String;)V" action)
    (dex-invoke-virtual this :self "addDataType" "(Ljava/lang/String;)V" data-type))
  (:method "<init>" "(Landroid/content/IntentFilter;)V" (o) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "actions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "categories" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "schemes" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "types" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "authorities" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "paths" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "addAll"
      "(Ljava/util/Collection;)Z" (dex-iget-object o :self "actions" "Ljava/util/ArrayList;"))
    (dex-invoke-virtual (java-field "categories" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "addAll"
      "(Ljava/util/Collection;)Z" (dex-iget-object o :self "categories" "Ljava/util/ArrayList;"))
    (dex-invoke-virtual (java-field "schemes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "addAll"
      "(Ljava/util/Collection;)Z" (dex-iget-object o :self "schemes" "Ljava/util/ArrayList;"))
    (dex-invoke-virtual (java-field "types" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "addAll"
      "(Ljava/util/Collection;)Z" (dex-iget-object o :self "types" "Ljava/util/ArrayList;"))
    (java-set-field "priority" "I" (dex-iget o :self "priority" "I")))
  (:method "addAction" "(Ljava/lang/String;)V" (action) (:public :final)
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" action)))
      (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" action)))
  (:method "countActions" "()I" () (:public :final)
    (java-return (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "getAction" "(I)Ljava/lang/String;" (index) (:public :final)
    (java-return (dex-check-cast "Ljava/lang/String;"
                   (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                     "get" "(I)Ljava/lang/Object;" index))))
  (:method "hasAction" "(Ljava/lang/String;)Z" (action) (:public :final)
    (java-return (b2i (and
                        (dex-if-nez action)
                        (dex-if-nez (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;")
                                      "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" action))))))
  (:method "matchAction" "(Ljava/lang/String;)Z" (action) (:public :final)
    (java-return (dex-invoke-virtual this :self "hasAction" "(Ljava/lang/String;)Z" action)))
  (:method "actionsIterator" "()Ljava/util/Iterator;" () (:public :final)
    (java-return (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "iterator" "()Ljava/util/Iterator;")))
  (:method "addCategory" "(Ljava/lang/String;)V" (category) (:public :final)
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "categories" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" category)))
      (dex-invoke-virtual (java-field "categories" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" category)))
  (:method "countCategories" "()I" () (:public :final)
    (java-return (dex-invoke-virtual (java-field "categories" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "getCategory" "(I)Ljava/lang/String;" (index) (:public :final)
    (java-return (dex-check-cast "Ljava/lang/String;"
                   (dex-invoke-virtual (java-field "categories" "Ljava/util/ArrayList;")
                     "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" index))))
  (:method "hasCategory" "(Ljava/lang/String;)Z" (category) (:public :final)
    (java-return (dex-invoke-virtual (java-field "categories" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "contains" "(Ljava/lang/Object;)Z" category)))
  (:method "addDataScheme" "(Ljava/lang/String;)V" (scheme) (:public :final)
    (dex-invoke-virtual (java-field "schemes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" scheme))
  (:method "addDataType" "(Ljava/lang/String;)V" (type) (:public :final)
    (dex-invoke-virtual (java-field "types" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" type))
  (:method "addDataPath" "(Ljava/lang/String;I)V" (path type) (:public :final)
    (dex-invoke-virtual (java-field "paths" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" path))
  (:method "addDataAuthority" "(Ljava/lang/String;Ljava/lang/String;)V" (host port) (:public :final)
    (dex-invoke-virtual (java-field "authorities" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (if (dex-if-nez port) (java-string ("Ljava/lang/String;" host) ":" ("Ljava/lang/String;" port)) host)))
  (:method "countDataAuthorities" "()I" () (:public :final)
    (java-return (dex-invoke-virtual (java-field "authorities" "Ljava/util/ArrayList;")
                   "Ljava/util/ArrayList;" "size" "()I")))
  (:method "countDataPaths" "()I" () (:public :final)
    (java-return (dex-invoke-virtual (java-field "paths" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "setPriority" "(I)V" (priority) (:public :final) (java-set-field "priority" "I" priority))
  (:method "getPriority" "()I" () (:public :final) (java-return (java-field "priority" "I")))
  (:method "match"
      "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/net/Uri;Ljava/util/Set;Ljava/lang/String;)I"
      (action type scheme data categories log-tag) (:public :final)
    (java-return (if (dex-if-nez (dex-invoke-virtual this :self "hasAction" "(Ljava/lang/String;)Z" action))
                   (dex-add-int (dex-sget :self "MATCH_CATEGORY_EMPTY" "I")
                     (dex-sget :self "MATCH_ADJUSTMENT_NORMAL" "I"))
                   (dex-sget :self "NO_MATCH_ACTION" "I"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/content/IntentFilter$MalformedMimeTypeException;"
  (:super "Landroid/util/AndroidException;" :access (:public :static)
    :source "android/content/IntentFilter.java" :outer "Landroid/content/IntentFilter;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V" name)))
(java-class "Landroid/content/IntentSender;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/IntentSender.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "sendIntent"
      "(Landroid/content/Context;ILandroid/content/Intent;Landroid/content/IntentSender$OnFinished;Landroid/os/Handler;)V"
      (context code intent on-finished handler) (:public)
    (when (dex-if-eqz on-finished) (java-return))
    (let ((r (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
               (:invoke-direct :self "lambda$sendIntent$0"
                 "(Landroid/content/IntentSender$OnFinished;Landroid/content/Intent;I)V") this on-finished
               intent code)))
      (if (dex-if-nez handler)
        (dex-invoke-virtual handler "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z" r)
        (dex-invoke-interface r "Ljava/lang/Runnable;" "run" "()V"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "lambda$sendIntent$0" "(Landroid/content/IntentSender$OnFinished;Landroid/content/Intent;I)V"
      (on-finished intent code) (:private :synthetic)
    (dex-invoke-interface on-finished "Landroid/content/IntentSender$OnFinished;" "onSendFinished"
      "(Landroid/content/IntentSender;Landroid/content/Intent;ILjava/lang/String;Landroid/os/Bundle;)V" this
      intent code 0 0)))
(java-class "Landroid/content/IntentSender$SendIntentException;"
  (:super "Landroid/util/AndroidException;" :access (:public :static)
    :source "android/content/IntentSender.java" :outer "Landroid/content/IntentSender;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V" name))
  (:method "<init>" "(Ljava/lang/Exception;)V" (cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/Exception;)V" cause)))
(java-class "Landroid/content/IntentSender$OnFinished;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/content/IntentSender.java" :outer "Landroid/content/IntentSender;")
  (:method "onSendFinished"
      "(Landroid/content/IntentSender;Landroid/content/Intent;ILjava/lang/String;Landroid/os/Bundle;)V"
      (intent-sender intent result-code result-data result-extras) (:public :abstract)))
(java-class "Landroid/content/LocusId;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/content/LocusId.java")
  (:field "id" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;)V" (id) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (or (dex-if-eqz id) (dex-if-nez (dex-invoke-virtual id "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "id cannot be empty"))))
    (java-set-field "id" "Ljava/lang/String;" id))
  (:method "getId" "()Ljava/lang/String;" () (:public) (java-return (java-field "id" "Ljava/lang/String;")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((l 0))
      (block method
        (java-return (b2i (and
                            (java-instance l :self o)
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-iget-object l :self "id" "Ljava/lang/String;")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                          (java-field "id" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "id" "Ljava/lang/String;") "Ljava/lang/String;" "hashCode"
                   "()I")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "LocusId["
                   ("I" (dex-invoke-virtual (java-field "id" "Ljava/lang/String;") "Ljava/lang/String;"
                          "length" "()I")) "_chars]")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "id" "Ljava/lang/String;"))))
(java-class "Landroid/content/RestrictionsManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/RestrictionsManager.java")
  (:field "ACTION_PERMISSION_RESPONSE_RECEIVED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.content.action.PERMISSION_RESPONSE_RECEIVED"))
  (:field "ACTION_REQUEST_PERMISSION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.content.action.REQUEST_PERMISSION"))
  (:field "ACTION_REQUEST_LOCAL_APPROVAL" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.content.action.REQUEST_LOCAL_APPROVAL"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getApplicationRestrictions" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-new "Landroid/os/Bundle;" "()V")))
  (:method "getApplicationRestrictionsPerAdmin" "()Ljava/util/List;" () (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "hasRestrictionsProvider" "()Z" () (:public) (java-return 0))
  (:method "requestPermission" "(Ljava/lang/String;Ljava/lang/String;Landroid/os/PersistableBundle;)V"
      (request-type request-id request) (:public))
  (:method "createLocalApprovalIntent" "()Landroid/content/Intent;" () (:public) (java-return 0))
  (:method "notifyPermissionResponse" "(Ljava/lang/String;Landroid/os/PersistableBundle;)V"
      (package-name response) (:public)))
(java-class "Landroid/content/ServiceConnection;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/content/ServiceConnection.java")
  (:method "onServiceConnected" "(Landroid/content/ComponentName;Landroid/os/IBinder;)V" (name service)
      (:public :abstract))
  (:method "onServiceDisconnected" "(Landroid/content/ComponentName;)V" (name) (:public :abstract))
  (:method "onBindingDied" "(Landroid/content/ComponentName;)V" (name) (:public))
  (:method "onNullBinding" "(Landroid/content/ComponentName;)V" (name) (:public)))
(java-class "Landroid/content/SharedPreferences;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/content/SharedPreferences.java")
  (:method "getAll" "()Ljava/util/Map;" () (:public :abstract))
  (:method "getString" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (key def-value)
      (:public :abstract))
  (:method "getStringSet" "(Ljava/lang/String;Ljava/util/Set;)Ljava/util/Set;" (key def-values)
      (:public :abstract))
  (:method "getInt" "(Ljava/lang/String;I)I" (key def-value) (:public :abstract))
  (:method "getLong" "(Ljava/lang/String;J)J" (key def-value) (:public :abstract))
  (:method "getFloat" "(Ljava/lang/String;F)F" (key def-value) (:public :abstract))
  (:method "getBoolean" "(Ljava/lang/String;Z)Z" (key def-value) (:public :abstract))
  (:method "contains" "(Ljava/lang/String;)Z" (key) (:public :abstract))
  (:method "edit" "()Landroid/content/SharedPreferences$Editor;" () (:public :abstract))
  (:method "registerOnSharedPreferenceChangeListener"
      "(Landroid/content/SharedPreferences$OnSharedPreferenceChangeListener;)V" (listener) (:public :abstract))
  (:method "unregisterOnSharedPreferenceChangeListener"
      "(Landroid/content/SharedPreferences$OnSharedPreferenceChangeListener;)V" (listener) (:public :abstract)))
(java-class "Landroid/content/SharedPreferences$OnSharedPreferenceChangeListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/content/SharedPreferences.java" :outer "Landroid/content/SharedPreferences;")
  (:method "onSharedPreferenceChanged" "(Landroid/content/SharedPreferences;Ljava/lang/String;)V"
      (shared-preferences key) (:public :abstract)))
(java-class "Landroid/content/SharedPreferences$Editor;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/content/SharedPreferences.java" :outer "Landroid/content/SharedPreferences;")
  (:method "putString" "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;"
      (key value) (:public :abstract))
  (:method "putStringSet" "(Ljava/lang/String;Ljava/util/Set;)Landroid/content/SharedPreferences$Editor;"
      (key values) (:public :abstract))
  (:method "putInt" "(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;" (key value)
      (:public :abstract))
  (:method "putLong" "(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;" (key value)
      (:public :abstract))
  (:method "putFloat" "(Ljava/lang/String;F)Landroid/content/SharedPreferences$Editor;" (key value)
      (:public :abstract))
  (:method "putBoolean" "(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;" (key value)
      (:public :abstract))
  (:method "remove" "(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;" (key) (:public :abstract))
  (:method "clear" "()Landroid/content/SharedPreferences$Editor;" () (:public :abstract))
  (:method "commit" "()Z" () (:public :abstract))
  (:method "apply" "()V" () (:public :abstract)))
(java-class "Landroid/content/UriMatcher;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/UriMatcher.java")
  (:field "NO_MATCH" "I" (:public :static :final) -1)
  (:field "code" "I" (:private))
  (:field "text" "Ljava/lang/String;" (:private :final))
  (:field "children" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "(I)V" (code) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(ILjava/lang/String;)V" code 0))
  (:method "<init>" "(ILjava/lang/String;)V" (code text) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "children" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "code" "I" code)
    (java-set-field "text" "Ljava/lang/String;" text))
  (:method "addURI" "(Ljava/lang/String;Ljava/lang/String;I)V" (authority path code) (:public)
    (when (and
            (dex-if-nez path)
            (dex-if-nez (dex-invoke-virtual path "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                          (dex-const-string "/"))))
      (setq path (dex-invoke-virtual path "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" 1)))
    (let ((tokens (java-new "Ljava/util/ArrayList;" "()V")))
      (dex-invoke-virtual tokens "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" authority)
      (when (and
              (dex-if-nez path)
              (not (dex-if-nez (dex-invoke-virtual path "Ljava/lang/String;" "isEmpty" "()Z"))))
        (java-for-each (t% "[Ljava/lang/String;"
                         (dex-invoke-virtual path "Ljava/lang/String;" "split"
                           "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string "/")))
          (dex-invoke-virtual tokens "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" t%)))
      (let ((node this))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-invoke-virtual tokens "Ljava/util/ArrayList;" "size" "()I"))
                      (setq i (dex-add-int i 1)))
            (let ((token (dex-check-cast "Ljava/lang/String;"
                           (dex-invoke-virtual tokens "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))
              (let ((next 0))
                (java-for-each (c "Ljava/util/ArrayList;"
                                 (dex-iget-object node :self "children" "Ljava/util/ArrayList;") :as :self
                                 :by dex-invoke-virtual)
                  (when (dex-if-nez (dex-invoke-virtual (dex-iget-object c :self "text" "Ljava/lang/String;")
                                      "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" token))
                    (progn (setq next c) (return-from break))))
                (when (dex-if-eqz next)
                  (progn
                    (setq next (java-new :self "(ILjava/lang/String;)V" (dex-sget :self "NO_MATCH" "I") token))
                    (dex-invoke-virtual (dex-iget-object node :self "children" "Ljava/util/ArrayList;")
                      "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" next)))
                (setq node next)))))
        (dex-iput node :self "code" "I" code))))
  (:method "match" "(Landroid/net/Uri;)I" (uri) (:public)
    (let ((segments (dex-invoke-virtual uri "Landroid/net/Uri;" "getPathSegments" "()Ljava/util/List;")))
      (let ((n (dex-invoke-interface segments "Ljava/util/List;" "size" "()I")))
        (when (and
                (dex-if-eqz n)
                (dex-if-eqz (dex-invoke-virtual uri "Landroid/net/Uri;" "getAuthority" "()Ljava/lang/String;")))
          (java-return (java-field "code" "I")))
        (let ((node this))
          (let* ((i -1))
            (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
              (let ((s (if (dex-if-ltz i)
                         (dex-invoke-virtual uri "Landroid/net/Uri;" "getAuthority" "()Ljava/lang/String;")
                         (dex-check-cast "Ljava/lang/String;"
                           (dex-invoke-interface segments "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" i)))))
                (when (dex-if-eqz s) (setq s (dex-const-string "")))
                (let ((exact 0))
                  (let ((number 0))
                    (let ((any 0))
                      (java-for-each (c "Ljava/util/ArrayList;"
                                       (dex-iget-object node :self "children" "Ljava/util/ArrayList;") :as
                                       :self :by dex-invoke-virtual)
                        (if (dex-if-nez (dex-invoke-virtual
                                          (dex-iget-object c :self "text" "Ljava/lang/String;")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" s))
                          (setq exact c)
                          (if (and
                                (dex-if-nez (dex-invoke-virtual
                                              (dex-iget-object c :self "text" "Ljava/lang/String;")
                                              "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                              (dex-const-string "#")))
                                (dex-if-nez (dex-invoke-static :self "isNumber" "(Ljava/lang/String;)Z" s)))
                            (setq number c)
                            (when (dex-if-nez (dex-invoke-virtual
                                                (dex-iget-object c :self "text" "Ljava/lang/String;")
                                                "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                                (dex-const-string "*")))
                              (setq any c)))))
                      (setq node (if (dex-if-nez exact) exact (if (dex-if-nez number) number any)))
                      (when (dex-if-eqz node) (java-return (dex-sget :self "NO_MATCH" "I")))))))))
          (java-return (dex-iget node :self "code" "I"))))))
  (:method "isNumber" "(Ljava/lang/String;)Z" (s) (:private :static)
    (when (dex-if-nez (dex-invoke-virtual s "Ljava/lang/String;" "isEmpty" "()Z")) (java-return 0))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (or
                (dex-if-lt (dex-invoke-virtual s "Ljava/lang/String;" "charAt" "(I)C" i) 48)
                (dex-if-gt (dex-invoke-virtual s "Ljava/lang/String;" "charAt" "(I)C" i) 57))
          (java-return 0))))
    (java-return 1)))
(java-class "Landroid/content/pm/ActivityInfo;"
  (:super "Landroid/content/pm/ComponentInfo;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/pm/ActivityInfo.java")
  (:field "CONFIG_MCC" "I" (:public :static :final) 1)
  (:field "CONFIG_MNC" "I" (:public :static :final) 2)
  (:field "CONFIG_LOCALE" "I" (:public :static :final) 4)
  (:field "CONFIG_TOUCHSCREEN" "I" (:public :static :final) 8)
  (:field "CONFIG_KEYBOARD" "I" (:public :static :final) 16)
  (:field "CONFIG_KEYBOARD_HIDDEN" "I" (:public :static :final) 32)
  (:field "CONFIG_NAVIGATION" "I" (:public :static :final) 64)
  (:field "CONFIG_ORIENTATION" "I" (:public :static :final) 128)
  (:field "CONFIG_SCREEN_LAYOUT" "I" (:public :static :final) 256)
  (:field "CONFIG_UI_MODE" "I" (:public :static :final) 512)
  (:field "CONFIG_SCREEN_SIZE" "I" (:public :static :final) 1024)
  (:field "CONFIG_SMALLEST_SCREEN_SIZE" "I" (:public :static :final) 2048)
  (:field "CONFIG_DENSITY" "I" (:public :static :final) 4096)
  (:field "CONFIG_LAYOUT_DIRECTION" "I" (:public :static :final) 8192)
  (:field "CONFIG_COLOR_MODE" "I" (:public :static :final) 16384)
  (:field "CONFIG_GRAMMATICAL_GENDER" "I" (:public :static :final) 32768)
  (:field "CONFIG_FONT_WEIGHT_ADJUSTMENT" "I" (:public :static :final) 268435456)
  (:field "CONFIG_FONT_SCALE" "I" (:public :static :final) 1073741824)
  (:field "SCREEN_ORIENTATION_UNSPECIFIED" "I" (:public :static :final) -1)
  (:field "SCREEN_ORIENTATION_LANDSCAPE" "I" (:public :static :final) 0)
  (:field "SCREEN_ORIENTATION_PORTRAIT" "I" (:public :static :final) 1)
  (:field "SCREEN_ORIENTATION_USER" "I" (:public :static :final) 2)
  (:field "SCREEN_ORIENTATION_BEHIND" "I" (:public :static :final) 3)
  (:field "SCREEN_ORIENTATION_SENSOR" "I" (:public :static :final) 4)
  (:field "SCREEN_ORIENTATION_NOSENSOR" "I" (:public :static :final) 5)
  (:field "SCREEN_ORIENTATION_LOCKED" "I" (:public :static :final) 14)
  (:field "LAUNCH_MULTIPLE" "I" (:public :static :final) 0)
  (:field "LAUNCH_SINGLE_TOP" "I" (:public :static :final) 1)
  (:field "LAUNCH_SINGLE_TASK" "I" (:public :static :final) 2)
  (:field "LAUNCH_SINGLE_INSTANCE" "I" (:public :static :final) 3)
  (:field "COLOR_MODE_DEFAULT" "I" (:public :static :final) 0)
  (:field "theme" "I" (:public))
  (:field "launchMode" "I" (:public))
  (:field "flags" "I" (:public))
  (:field "screenOrientation" "I" (:public))
  (:field "configChanges" "I" (:public))
  (:field "softInputMode" "I" (:public))
  (:field "uiOptions" "I" (:public))
  (:field "colorMode" "I" (:public))
  (:field "taskAffinity" "Ljava/lang/String;" (:public))
  (:field "targetActivity" "Ljava/lang/String;" (:public))
  (:field "permission" "Ljava/lang/String;" (:public))
  (:field "parentActivityName" "Ljava/lang/String;" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/ComponentInfo;" "<init>" "()V")
    (java-set-field "screenOrientation" "I" (dex-sget :self "SCREEN_ORIENTATION_UNSPECIFIED" "I")))
  (:method "<init>" "(Landroid/content/pm/ActivityInfo;)V" (o) (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/ComponentInfo;" "<init>"
      "(Landroid/content/pm/ComponentInfo;)V" o)
    (java-set-field "screenOrientation" "I" (dex-sget :self "SCREEN_ORIENTATION_UNSPECIFIED" "I"))
    (java-set-field "theme" "I" (dex-iget o :self "theme" "I"))
    (java-set-field "launchMode" "I" (dex-iget o :self "launchMode" "I"))
    (java-set-field "flags" "I" (dex-iget o :self "flags" "I"))
    (java-set-field "screenOrientation" "I" (dex-iget o :self "screenOrientation" "I"))
    (java-set-field "configChanges" "I" (dex-iget o :self "configChanges" "I"))
    (java-set-field "softInputMode" "I" (dex-iget o :self "softInputMode" "I"))
    (java-set-field "taskAffinity" "Ljava/lang/String;"
      (dex-iget-object o :self "taskAffinity" "Ljava/lang/String;"))
    (java-set-field "targetActivity" "Ljava/lang/String;"
      (dex-iget-object o :self "targetActivity" "Ljava/lang/String;"))
    (java-set-field "permission" "Ljava/lang/String;"
      (dex-iget-object o :self "permission" "Ljava/lang/String;"))
    (java-set-field "parentActivityName" "Ljava/lang/String;"
      (dex-iget-object o :self "parentActivityName" "Ljava/lang/String;")))
  (:method "getThemeResource" "()I" () (:public :final)
    (java-return (if (dex-if-nez (java-field "theme" "I"))
                   (java-field "theme" "I")
                   (if (dex-if-nez (dex-iget-object this "Landroid/content/pm/ComponentInfo;"
                                     "applicationInfo" "Landroid/content/pm/ApplicationInfo;"))
                     (dex-iget
                       (dex-iget-object this "Landroid/content/pm/ComponentInfo;" "applicationInfo"
                         "Landroid/content/pm/ApplicationInfo;") "Landroid/content/pm/ApplicationInfo;"
                       "theme" "I")
                     0))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest f) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/content/pm/ApplicationInfo;"
  (:super "Landroid/content/pm/PackageItemInfo;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/pm/ApplicationInfo.java")
  (:field "FLAG_SYSTEM" "I" (:public :static :final) 1)
  (:field "FLAG_DEBUGGABLE" "I" (:public :static :final) 2)
  (:field "FLAG_HAS_CODE" "I" (:public :static :final) 4)
  (:field "FLAG_PERSISTENT" "I" (:public :static :final) 8)
  (:field "FLAG_FACTORY_TEST" "I" (:public :static :final) 16)
  (:field "FLAG_ALLOW_TASK_REPARENTING" "I" (:public :static :final) 32)
  (:field "FLAG_ALLOW_CLEAR_USER_DATA" "I" (:public :static :final) 64)
  (:field "FLAG_UPDATED_SYSTEM_APP" "I" (:public :static :final) 128)
  (:field "FLAG_TEST_ONLY" "I" (:public :static :final) 256)
  (:field "FLAG_SUPPORTS_SMALL_SCREENS" "I" (:public :static :final) 512)
  (:field "FLAG_SUPPORTS_NORMAL_SCREENS" "I" (:public :static :final) 1024)
  (:field "FLAG_SUPPORTS_LARGE_SCREENS" "I" (:public :static :final) 2048)
  (:field "FLAG_RESIZEABLE_FOR_SCREENS" "I" (:public :static :final) 4096)
  (:field "FLAG_SUPPORTS_SCREEN_DENSITIES" "I" (:public :static :final) 8192)
  (:field "FLAG_VM_SAFE_MODE" "I" (:public :static :final) 16384)
  (:field "FLAG_ALLOW_BACKUP" "I" (:public :static :final) 32768)
  (:field "FLAG_KILL_AFTER_RESTORE" "I" (:public :static :final) 65536)
  (:field "FLAG_RESTORE_ANY_VERSION" "I" (:public :static :final) 131072)
  (:field "FLAG_EXTERNAL_STORAGE" "I" (:public :static :final) 262144)
  (:field "FLAG_SUPPORTS_XLARGE_SCREENS" "I" (:public :static :final) 524288)
  (:field "FLAG_LARGE_HEAP" "I" (:public :static :final) 1048576)
  (:field "FLAG_STOPPED" "I" (:public :static :final) 2097152)
  (:field "FLAG_SUPPORTS_RTL" "I" (:public :static :final) 4194304)
  (:field "FLAG_INSTALLED" "I" (:public :static :final) 8388608)
  (:field "FLAG_IS_DATA_ONLY" "I" (:public :static :final) 16777216)
  (:field "FLAG_IS_GAME" "I" (:public :static :final) 33554432)
  (:field "FLAG_FULL_BACKUP_ONLY" "I" (:public :static :final) 67108864)
  (:field "FLAG_USES_CLEARTEXT_TRAFFIC" "I" (:public :static :final) 134217728)
  (:field "FLAG_EXTRACT_NATIVE_LIBS" "I" (:public :static :final) 268435456)
  (:field "FLAG_HARDWARE_ACCELERATED" "I" (:public :static :final) 536870912)
  (:field "FLAG_SUSPENDED" "I" (:public :static :final) 1073741824)
  (:field "FLAG_MULTIARCH" "I" (:public :static :final) -2147483648)
  (:field "CATEGORY_UNDEFINED" "I" (:public :static :final) -1)
  (:field "taskAffinity" "Ljava/lang/String;" (:public))
  (:field "permission" "Ljava/lang/String;" (:public))
  (:field "processName" "Ljava/lang/String;" (:public))
  (:field "className" "Ljava/lang/String;" (:public))
  (:field "backupAgentName" "Ljava/lang/String;" (:public))
  (:field "manageSpaceActivityName" "Ljava/lang/String;" (:public))
  (:field "sourceDir" "Ljava/lang/String;" (:public))
  (:field "publicSourceDir" "Ljava/lang/String;" (:public))
  (:field "nativeLibraryDir" "Ljava/lang/String;" (:public))
  (:field "dataDir" "Ljava/lang/String;" (:public))
  (:field "deviceProtectedDataDir" "Ljava/lang/String;" (:public))
  (:field "appComponentFactory" "Ljava/lang/String;" (:public))
  (:field "splitNames" "[Ljava/lang/String;" (:public))
  (:field "splitSourceDirs" "[Ljava/lang/String;" (:public))
  (:field "splitPublicSourceDirs" "[Ljava/lang/String;" (:public))
  (:field "sharedLibraryFiles" "[Ljava/lang/String;" (:public))
  (:field "theme" "I" (:public))
  (:field "flags" "I" (:public))
  (:field "descriptionRes" "I" (:public))
  (:field "uid" "I" (:public))
  (:field "minSdkVersion" "I" (:public))
  (:field "targetSdkVersion" "I" (:public))
  (:field "compileSdkVersion" "I" (:public))
  (:field "category" "I" (:public))
  (:field "requiresSmallestWidthDp" "I" (:public))
  (:field "compatibleWidthLimitDp" "I" (:public))
  (:field "largestWidthLimitDp" "I" (:public))
  (:field "compileSdkVersionCodename" "Ljava/lang/String;" (:public))
  (:field "enabled" "Z" (:public))
  (:field "uiOptions" "I" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/PackageItemInfo;" "<init>" "()V")
    (java-set-field "flags" "I"
      (dex-or-int
        (dex-or-int (dex-or-int (dex-sget :self "FLAG_HAS_CODE" "I") (dex-sget :self "FLAG_INSTALLED" "I"))
          (dex-sget :self "FLAG_SUPPORTS_RTL" "I")) (dex-sget :self "FLAG_HARDWARE_ACCELERATED" "I")))
    (java-set-field "uid" "I" (dex-sget "Landroid/os/Process;" "APP_UID" "I"))
    (java-set-field "category" "I" (dex-sget :self "CATEGORY_UNDEFINED" "I"))
    (java-set-field "enabled" "Z" 1))
  (:method "<init>" "(Landroid/content/pm/ApplicationInfo;)V" (o) (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/PackageItemInfo;" "<init>"
      "(Landroid/content/pm/PackageItemInfo;)V" o)
    (java-set-field "flags" "I"
      (dex-or-int
        (dex-or-int (dex-or-int (dex-sget :self "FLAG_HAS_CODE" "I") (dex-sget :self "FLAG_INSTALLED" "I"))
          (dex-sget :self "FLAG_SUPPORTS_RTL" "I")) (dex-sget :self "FLAG_HARDWARE_ACCELERATED" "I")))
    (java-set-field "uid" "I" (dex-sget "Landroid/os/Process;" "APP_UID" "I"))
    (java-set-field "category" "I" (dex-sget :self "CATEGORY_UNDEFINED" "I"))
    (java-set-field "enabled" "Z" 1)
    (java-set-field "taskAffinity" "Ljava/lang/String;"
      (dex-iget-object o :self "taskAffinity" "Ljava/lang/String;"))
    (java-set-field "permission" "Ljava/lang/String;"
      (dex-iget-object o :self "permission" "Ljava/lang/String;"))
    (java-set-field "processName" "Ljava/lang/String;"
      (dex-iget-object o :self "processName" "Ljava/lang/String;"))
    (java-set-field "className" "Ljava/lang/String;"
      (dex-iget-object o :self "className" "Ljava/lang/String;"))
    (java-set-field "sourceDir" "Ljava/lang/String;"
      (dex-iget-object o :self "sourceDir" "Ljava/lang/String;"))
    (java-set-field "publicSourceDir" "Ljava/lang/String;"
      (dex-iget-object o :self "publicSourceDir" "Ljava/lang/String;"))
    (java-set-field "nativeLibraryDir" "Ljava/lang/String;"
      (dex-iget-object o :self "nativeLibraryDir" "Ljava/lang/String;"))
    (java-set-field "dataDir" "Ljava/lang/String;" (dex-iget-object o :self "dataDir" "Ljava/lang/String;"))
    (java-set-field "deviceProtectedDataDir" "Ljava/lang/String;"
      (dex-iget-object o :self "deviceProtectedDataDir" "Ljava/lang/String;"))
    (java-set-field "appComponentFactory" "Ljava/lang/String;"
      (dex-iget-object o :self "appComponentFactory" "Ljava/lang/String;"))
    (java-set-field "theme" "I" (dex-iget o :self "theme" "I"))
    (java-set-field "flags" "I" (dex-iget o :self "flags" "I"))
    (java-set-field "uid" "I" (dex-iget o :self "uid" "I"))
    (java-set-field "minSdkVersion" "I" (dex-iget o :self "minSdkVersion" "I"))
    (java-set-field "targetSdkVersion" "I" (dex-iget o :self "targetSdkVersion" "I"))
    (java-set-field "enabled" "Z" (dex-iget-boolean o :self "enabled" "Z"))
    (java-set-field "category" "I" (dex-iget o :self "category" "I")))
  (:method "isProfileableByShell" "()Z" () (:public) (java-return 0))
  (:method "isResourceOverlay" "()Z" () (:public) (java-return 0))
  (:method "getGwpAsanMode" "()I" () (:public) (java-return -1))
  (:method "getMemtagMode" "()I" () (:public) (java-return -1))
  (:method "areAttributionsUserVisible" "()Z" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest f) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/content/pm/ComponentInfo;"
  (:super "Landroid/content/pm/PackageItemInfo;" :access (:public)
    :source "android/content/pm/ComponentInfo.java")
  (:field "applicationInfo" "Landroid/content/pm/ApplicationInfo;" (:public))
  (:field "processName" "Ljava/lang/String;" (:public))
  (:field "splitName" "Ljava/lang/String;" (:public))
  (:field "attributionTags" "[Ljava/lang/String;" (:public))
  (:field "descriptionRes" "I" (:public))
  (:field "enabled" "Z" (:public))
  (:field "exported" "Z" (:public))
  (:field "directBootAware" "Z" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/PackageItemInfo;" "<init>" "()V")
    (java-set-field "enabled" "Z" 1))
  (:method "<init>" "(Landroid/content/pm/ComponentInfo;)V" (o) (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/PackageItemInfo;" "<init>"
      "(Landroid/content/pm/PackageItemInfo;)V" o)
    (java-set-field "enabled" "Z" 1)
    (java-set-field "applicationInfo" "Landroid/content/pm/ApplicationInfo;"
      (dex-iget-object o :self "applicationInfo" "Landroid/content/pm/ApplicationInfo;"))
    (java-set-field "processName" "Ljava/lang/String;"
      (dex-iget-object o :self "processName" "Ljava/lang/String;"))
    (java-set-field "descriptionRes" "I" (dex-iget o :self "descriptionRes" "I"))
    (java-set-field "enabled" "Z" (dex-iget-boolean o :self "enabled" "Z"))
    (java-set-field "exported" "Z" (dex-iget-boolean o :self "exported" "Z"))
    (java-set-field "directBootAware" "Z" (dex-iget-boolean o :self "directBootAware" "Z")))
  (:method "isEnabled" "()Z" () (:public)
    (java-return (b2i (and
                        (dex-if-nez (java-field "enabled" "Z"))
                        (or
                          (dex-if-eqz (java-field "applicationInfo" "Landroid/content/pm/ApplicationInfo;"))
                          (dex-if-nez (dex-iget-boolean
                                        (java-field "applicationInfo" "Landroid/content/pm/ApplicationInfo;")
                                        "Landroid/content/pm/ApplicationInfo;" "enabled" "Z")))))))
  (:method "getIconResource" "()I" () (:public :final)
    (java-return (if (dex-if-nez (dex-iget this "Landroid/content/pm/PackageItemInfo;" "icon" "I"))
                   (dex-iget this "Landroid/content/pm/PackageItemInfo;" "icon" "I")
                   (if (dex-if-nez (java-field "applicationInfo" "Landroid/content/pm/ApplicationInfo;"))
                     (dex-iget (java-field "applicationInfo" "Landroid/content/pm/ApplicationInfo;")
                       "Landroid/content/pm/PackageItemInfo;" "icon" "I")
                     0)))))
(java-class "Landroid/content/pm/FeatureInfo;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/pm/FeatureInfo.java")
  (:field "name" "Ljava/lang/String;" (:public))
  (:field "reqGlEsVersion" "I" (:public))
  (:field "flags" "I" (:public))
  (:field "version" "I" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/content/pm/InstallSourceInfo;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/pm/InstallSourceInfo.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstallingPackageName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getInitiatingPackageName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getOriginatingPackageName" "()Ljava/lang/String;" () (:public) (java-return 0)))
(java-class "Landroid/content/pm/LauncherApps;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/pm/LauncherApps.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getProfiles" "()Ljava/util/List;" () (:public)
    (let ((l (java-new "Ljava/util/ArrayList;" "()V")))
      (dex-invoke-interface l "Ljava/util/List;" "add" "(Ljava/lang/Object;)Z"
        (dex-invoke-static "Landroid/os/Process;" "myUserHandle" "()Landroid/os/UserHandle;"))
      (java-return l)))
  (:method "hasShortcutHostPermission" "()Z" () (:public) (java-return 0))
  (:method "isPackageEnabled" "(Ljava/lang/String;Landroid/os/UserHandle;)Z" (package-name user) (:public)
    (java-return 0)))
(java-class "Landroid/content/pm/ModuleInfo;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/pm/ModuleInfo.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstallingPackageName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getInitiatingPackageName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getOriginatingPackageName" "()Ljava/lang/String;" () (:public) (java-return 0)))
(java-class "Landroid/content/pm/PackageInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/pm/PackageInfo.java")
  (:field "packageName" "Ljava/lang/String;" (:public))
  (:field "versionName" "Ljava/lang/String;" (:public))
  (:field "sharedUserId" "Ljava/lang/String;" (:public))
  (:field "requestedPermissions" "[Ljava/lang/String;" (:public))
  (:field "splitNames" "[Ljava/lang/String;" (:public))
  (:field "versionCode" "I" (:public))
  (:field "sharedUserLabel" "I" (:public))
  (:field "baseRevisionCode" "I" (:public))
  (:field "requestedPermissionsFlags" "[I" (:public))
  (:field "firstInstallTime" "J" (:public))
  (:field "lastUpdateTime" "J" (:public))
  (:field "applicationInfo" "Landroid/content/pm/ApplicationInfo;" (:public))
  (:field "activities" "[Landroid/content/pm/ActivityInfo;" (:public))
  (:field "receivers" "[Landroid/content/pm/ActivityInfo;" (:public))
  (:field "services" "[Landroid/content/pm/ServiceInfo;" (:public))
  (:field "providers" "[Landroid/content/pm/ProviderInfo;" (:public))
  (:field "signatures" "[Landroid/content/pm/Signature;" (:public))
  (:field "signingInfo" "Landroid/content/pm/SigningInfo;" (:public))
  (:field "longVersionCode" "J" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getLongVersionCode" "()J" () (:public)
    (java-return (if (dex-if-nez (dex-cmp-long (java-field "longVersionCode" "J") (dex-int-to-long 0)))
                   (java-field "longVersionCode" "J")
                   (dex-int-to-long (java-field "versionCode" "I")))))
  (:method "setLongVersionCode" "(J)V" (long-version-code) (:public)
    (java-set-field "longVersionCode" "J" long-version-code)
    (java-set-field "versionCode" "I" (dex-long-to-int long-version-code)))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest f) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/content/pm/PackageInstaller;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/pm/PackageInstaller.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstallingPackageName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getInitiatingPackageName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getOriginatingPackageName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getAllSessions" "()Ljava/util/List;" () (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "()V"))))
(java-class "Landroid/content/pm/PackageInstaller$SessionInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static)
    :source "android/content/pm/PackageInstaller.java" :outer "Landroid/content/pm/PackageInstaller;")
  (:field "appPackageName" "Ljava/lang/String;")
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getAppPackageName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "appPackageName" "Ljava/lang/String;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/content/pm/PackageInstaller$SessionInfo$1;" "()V"))))
(java-class "Landroid/content/pm/PackageInstaller$SessionInfo$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/content/pm/PackageInstaller.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/content/pm/PackageInstaller$SessionInfo;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/content/pm/PackageInstaller$SessionInfo;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/content/pm/PackageInstaller$SessionInfo;" (size) (:public)
    (java-return (dex-new-array "[Landroid/content/pm/PackageInstaller$SessionInfo;" size))))
(java-class "Landroid/content/pm/PackageItemInfo;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/pm/PackageItemInfo.java")
  (:field "name" "Ljava/lang/String;" (:public))
  (:field "packageName" "Ljava/lang/String;" (:public))
  (:field "labelRes" "I" (:public))
  (:field "icon" "I" (:public))
  (:field "banner" "I" (:public))
  (:field "logo" "I" (:public))
  (:field "nonLocalizedLabel" "Ljava/lang/CharSequence;" (:public))
  (:field "metaData" "Landroid/os/Bundle;" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Landroid/content/pm/PackageItemInfo;)V" (o) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "name" "Ljava/lang/String;" (dex-iget-object o :self "name" "Ljava/lang/String;"))
    (java-set-field "packageName" "Ljava/lang/String;"
      (dex-iget-object o :self "packageName" "Ljava/lang/String;"))
    (java-set-field "labelRes" "I" (dex-iget o :self "labelRes" "I"))
    (java-set-field "icon" "I" (dex-iget o :self "icon" "I"))
    (java-set-field "banner" "I" (dex-iget o :self "banner" "I"))
    (java-set-field "logo" "I" (dex-iget o :self "logo" "I"))
    (java-set-field "nonLocalizedLabel" "Ljava/lang/CharSequence;"
      (dex-iget-object o :self "nonLocalizedLabel" "Ljava/lang/CharSequence;"))
    (java-set-field "metaData" "Landroid/os/Bundle;"
      (dex-iget-object o :self "metaData" "Landroid/os/Bundle;")))
  (:method "loadLabel" "(Landroid/content/pm/PackageManager;)Ljava/lang/CharSequence;" (pm) (:public)
    (when (dex-if-nez (java-field "nonLocalizedLabel" "Ljava/lang/CharSequence;"))
      (java-return (java-field "nonLocalizedLabel" "Ljava/lang/CharSequence;")))
    (let ((l (if (dex-if-nez (java-field "labelRes" "I"))
               (dex-invoke-virtual pm "Landroid/content/pm/PackageManager;" "getText"
                 "(Ljava/lang/String;ILandroid/content/pm/ApplicationInfo;)Ljava/lang/CharSequence;"
                 (java-field "packageName" "Ljava/lang/String;") (java-field "labelRes" "I") 0)
               0)))
      (java-return (if (dex-if-nez l)
                     l
                     (if (dex-if-nez (java-field "name" "Ljava/lang/String;"))
                       (java-field "name" "Ljava/lang/String;")
                       (java-field "packageName" "Ljava/lang/String;"))))))
  (:method "loadIcon" "(Landroid/content/pm/PackageManager;)Landroid/graphics/drawable/Drawable;" (pm)
      (:public)
    (java-return 0))
  (:method "loadXmlMetaData"
      "(Landroid/content/pm/PackageManager;Ljava/lang/String;)Landroid/content/res/XmlResourceParser;"
      (pm name) (:public)
    (when (dex-if-eqz (java-field "metaData" "Landroid/os/Bundle;")) (java-return 0))
    (let ((resid (dex-invoke-virtual (java-field "metaData" "Landroid/os/Bundle;") "Landroid/os/Bundle;"
                   "getInt" "(Ljava/lang/String;)I" name)))
      (when (dex-if-eqz resid) (java-return 0))
      (dex-try
        (java-return (dex-invoke-virtual
                       (dex-invoke-virtual pm "Landroid/content/pm/PackageManager;"
                         "getResourcesForApplication" "(Ljava/lang/String;)Landroid/content/res/Resources;"
                         (java-field "packageName" "Ljava/lang/String;")) "Landroid/content/res/Resources;"
                       "getXml" "(I)Landroid/content/res/XmlResourceParser;" resid))
        (:catch ("Landroid/content/pm/PackageManager$NameNotFoundException;"
                  "Landroid/content/res/Resources$NotFoundException;") e
          (java-return 0))))))
(java-class "Landroid/content/pm/PackageManager;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/content/pm/PackageManager.java")
  (:field "GET_ACTIVITIES" "I" (:public :static :final) 1)
  (:field "GET_RECEIVERS" "I" (:public :static :final) 2)
  (:field "GET_SERVICES" "I" (:public :static :final) 4)
  (:field "GET_PROVIDERS" "I" (:public :static :final) 8)
  (:field "GET_INSTRUMENTATION" "I" (:public :static :final) 16)
  (:field "GET_INTENT_FILTERS" "I" (:public :static :final) 32)
  (:field "GET_SIGNATURES" "I" (:public :static :final) 64)
  (:field "GET_RESOLVED_FILTER" "I" (:public :static :final) 64)
  (:field "GET_META_DATA" "I" (:public :static :final) 128)
  (:field "GET_GIDS" "I" (:public :static :final) 256)
  (:field "GET_DISABLED_COMPONENTS" "I" (:public :static :final) 512)
  (:field "MATCH_DISABLED_COMPONENTS" "I" (:public :static :final) 512)
  (:field "GET_SHARED_LIBRARY_FILES" "I" (:public :static :final) 1024)
  (:field "GET_URI_PERMISSION_PATTERNS" "I" (:public :static :final) 2048)
  (:field "GET_PERMISSIONS" "I" (:public :static :final) 4096)
  (:field "GET_UNINSTALLED_PACKAGES" "I" (:public :static :final) 8192)
  (:field "MATCH_UNINSTALLED_PACKAGES" "I" (:public :static :final) 8192)
  (:field "GET_CONFIGURATIONS" "I" (:public :static :final) 16384)
  (:field "MATCH_DISABLED_UNTIL_USED_COMPONENTS" "I" (:public :static :final) 32768)
  (:field "MATCH_DEFAULT_ONLY" "I" (:public :static :final) 65536)
  (:field "MATCH_ALL" "I" (:public :static :final) 131072)
  (:field "MATCH_DIRECT_BOOT_UNAWARE" "I" (:public :static :final) 262144)
  (:field "MATCH_DIRECT_BOOT_AWARE" "I" (:public :static :final) 524288)
  (:field "MATCH_SYSTEM_ONLY" "I" (:public :static :final) 1048576)
  (:field "GET_SIGNING_CERTIFICATES" "I" (:public :static :final) 134217728)
  (:field "MATCH_APEX" "I" (:public :static :final) 1073741824)
  (:field "COMPONENT_ENABLED_STATE_DEFAULT" "I" (:public :static :final) 0)
  (:field "COMPONENT_ENABLED_STATE_ENABLED" "I" (:public :static :final) 1)
  (:field "COMPONENT_ENABLED_STATE_DISABLED" "I" (:public :static :final) 2)
  (:field "COMPONENT_ENABLED_STATE_DISABLED_USER" "I" (:public :static :final) 3)
  (:field "COMPONENT_ENABLED_STATE_DISABLED_UNTIL_USED" "I" (:public :static :final) 4)
  (:field "DONT_KILL_APP" "I" (:public :static :final) 1)
  (:field "SYNCHRONOUS" "I" (:public :static :final) 2)
  (:field "PERMISSION_GRANTED" "I" (:public :static :final) 0)
  (:field "PERMISSION_DENIED" "I" (:public :static :final) -1)
  (:field "SIGNATURE_MATCH" "I" (:public :static :final) 0)
  (:field "SIGNATURE_NO_MATCH" "I" (:public :static :final) -3)
  (:field "SIGNATURE_UNKNOWN_PACKAGE" "I" (:public :static :final) -4)
  (:field "FEATURE_TOUCHSCREEN" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.touchscreen"))
  (:field "FEATURE_WIFI" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.wifi"))
  (:field "FEATURE_CAMERA" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.camera"))
  (:field "FEATURE_TELEPHONY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.telephony"))
  (:field "FEATURE_LEANBACK" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.software.leanback"))
  (:field "FEATURE_WATCH" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.type.watch"))
  (:field "FEATURE_AUTOMOTIVE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.type.automotive"))
  (:field "FEATURE_PC" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.type.pc"))
  (:field "FEATURE_FAKETOUCH" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.faketouch"))
  (:field "FEATURE_SCREEN_PORTRAIT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.screen.portrait"))
  (:field "FEATURE_SCREEN_LANDSCAPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.screen.landscape"))
  (:field "FEATURE_VULKAN_HARDWARE_VERSION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.vulkan.version"))
  (:field "FEATURE_APP_WIDGETS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.software.app_widgets"))
  (:field "FEATURE_INPUT_METHODS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.software.input_methods"))
  (:field "FEATURE_BACKUP" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.software.backup"))
  (:field "FEATURE_PRINTING" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.software.print"))
  (:field "FEATURE_EMBEDDED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.hardware.type.embedded"))
  (:field "CERT_INPUT_RAW_X509" "I" (:public :static :final) 0)
  (:field "CERT_INPUT_SHA256" "I" (:public :static :final) 1)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getPackageInfo" "(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;" (package-name flags)
      (:public :abstract))
  (:method "getPackageInfo"
      "(Ljava/lang/String;Landroid/content/pm/PackageManager$PackageInfoFlags;)Landroid/content/pm/PackageInfo;"
      (package-name flags) (:public)
    (java-return (dex-invoke-virtual this :self "getPackageInfo"
                   "(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;" package-name
                   (dex-long-to-int (dex-invoke-virtual flags
                                      "Landroid/content/pm/PackageManager$PackageInfoFlags;" "getValue" "()J")))))
  (:method "getApplicationInfo" "(Ljava/lang/String;I)Landroid/content/pm/ApplicationInfo;"
      (package-name flags) (:public :abstract))
  (:method "getApplicationInfo"
      "(Ljava/lang/String;Landroid/content/pm/PackageManager$ApplicationInfoFlags;)Landroid/content/pm/ApplicationInfo;"
      (package-name flags) (:public)
    (java-return (dex-invoke-virtual this :self "getApplicationInfo"
                   "(Ljava/lang/String;I)Landroid/content/pm/ApplicationInfo;" package-name
                   (dex-long-to-int (dex-invoke-virtual flags
                                      "Landroid/content/pm/PackageManager$ApplicationInfoFlags;" "getValue"
                                      "()J")))))
  (:method "getActivityInfo" "(Landroid/content/ComponentName;I)Landroid/content/pm/ActivityInfo;"
      (component flags) (:public :abstract))
  (:method "getActivityInfo"
      "(Landroid/content/ComponentName;Landroid/content/pm/PackageManager$ComponentInfoFlags;)Landroid/content/pm/ActivityInfo;"
      (component flags) (:public)
    (java-return (dex-invoke-virtual this :self "getActivityInfo"
                   "(Landroid/content/ComponentName;I)Landroid/content/pm/ActivityInfo;" component
                   (dex-long-to-int (dex-invoke-virtual flags
                                      "Landroid/content/pm/PackageManager$ComponentInfoFlags;" "getValue"
                                      "()J")))))
  (:method "getReceiverInfo" "(Landroid/content/ComponentName;I)Landroid/content/pm/ActivityInfo;"
      (component flags) (:public :abstract))
  (:method "getServiceInfo" "(Landroid/content/ComponentName;I)Landroid/content/pm/ServiceInfo;"
      (component flags) (:public :abstract))
  (:method "getProviderInfo" "(Landroid/content/ComponentName;I)Landroid/content/pm/ProviderInfo;"
      (component flags) (:public :abstract))
  (:method "getProviderInfo"
      "(Landroid/content/ComponentName;Landroid/content/pm/PackageManager$ComponentInfoFlags;)Landroid/content/pm/ProviderInfo;"
      (component flags) (:public)
    (java-return (dex-invoke-virtual this :self "getProviderInfo"
                   "(Landroid/content/ComponentName;I)Landroid/content/pm/ProviderInfo;" component
                   (dex-long-to-int (dex-invoke-virtual flags
                                      "Landroid/content/pm/PackageManager$ComponentInfoFlags;" "getValue"
                                      "()J")))))
  (:method "resolveContentProvider" "(Ljava/lang/String;I)Landroid/content/pm/ProviderInfo;" (authority flags)
      (:public :abstract))
  (:method "getInstalledPackages" "(I)Ljava/util/List;" (flags) (:public :abstract))
  (:method "getInstalledApplications" "(I)Ljava/util/List;" (flags) (:public :abstract))
  (:method "queryIntentActivities" "(Landroid/content/Intent;I)Ljava/util/List;" (intent flags)
      (:public :abstract))
  (:method "queryIntentActivities"
      "(Landroid/content/Intent;Landroid/content/pm/PackageManager$ResolveInfoFlags;)Ljava/util/List;"
      (intent flags) (:public)
    (java-return (dex-invoke-virtual this :self "queryIntentActivities"
                   "(Landroid/content/Intent;I)Ljava/util/List;" intent
                   (dex-long-to-int (dex-invoke-virtual flags
                                      "Landroid/content/pm/PackageManager$ResolveInfoFlags;" "getValue" "()J")))))
  (:method "queryIntentServices" "(Landroid/content/Intent;I)Ljava/util/List;" (intent flags)
      (:public :abstract))
  (:method "queryBroadcastReceivers" "(Landroid/content/Intent;I)Ljava/util/List;" (intent flags)
      (:public :abstract))
  (:method "queryIntentContentProviders" "(Landroid/content/Intent;I)Ljava/util/List;" (intent flags)
      (:public :abstract))
  (:method "resolveActivity" "(Landroid/content/Intent;I)Landroid/content/pm/ResolveInfo;" (intent flags)
      (:public :abstract))
  (:method "resolveActivity"
      "(Landroid/content/Intent;Landroid/content/pm/PackageManager$ResolveInfoFlags;)Landroid/content/pm/ResolveInfo;"
      (intent flags) (:public)
    (java-return (dex-invoke-virtual this :self "resolveActivity"
                   "(Landroid/content/Intent;I)Landroid/content/pm/ResolveInfo;" intent
                   (dex-long-to-int (dex-invoke-virtual flags
                                      "Landroid/content/pm/PackageManager$ResolveInfoFlags;" "getValue" "()J")))))
  (:method "resolveService" "(Landroid/content/Intent;I)Landroid/content/pm/ResolveInfo;" (intent flags)
      (:public :abstract))
  (:method "getLaunchIntentForPackage" "(Ljava/lang/String;)Landroid/content/Intent;" (package-name)
      (:public :abstract))
  (:method "checkPermission" "(Ljava/lang/String;Ljava/lang/String;)I" (perm-name package-name)
      (:public :abstract))
  (:method "hasSystemFeature" "(Ljava/lang/String;)Z" (feature-name) (:public :abstract))
  (:method "hasSystemFeature" "(Ljava/lang/String;I)Z" (feature-name version) (:public)
    (java-return (dex-invoke-virtual this :self "hasSystemFeature" "(Ljava/lang/String;)Z" feature-name)))
  (:method "getSystemAvailableFeatures" "()[Landroid/content/pm/FeatureInfo;" () (:public)
    (java-return (dex-new-array "[Landroid/content/pm/FeatureInfo;" 0)))
  (:method "setComponentEnabledSetting" "(Landroid/content/ComponentName;II)V"
      (component-name new-state flags) (:public :abstract))
  (:method "getComponentEnabledSetting" "(Landroid/content/ComponentName;)I" (component-name)
      (:public :abstract))
  (:method "setApplicationEnabledSetting" "(Ljava/lang/String;II)V" (package-name new-state flags)
      (:public :abstract))
  (:method "getApplicationEnabledSetting" "(Ljava/lang/String;)I" (package-name) (:public :abstract))
  (:method "getInstallerPackageName" "(Ljava/lang/String;)Ljava/lang/String;" (package-name)
      (:public :abstract))
  (:method "getInstallSourceInfo" "(Ljava/lang/String;)Landroid/content/pm/InstallSourceInfo;" (package-name)
      (:public)
    (java-return (java-new "Landroid/content/pm/InstallSourceInfo;" "()V")))
  (:method "getApplicationLabel" "(Landroid/content/pm/ApplicationInfo;)Ljava/lang/CharSequence;" (info)
      (:public :abstract))
  (:method "getApplicationIcon" "(Landroid/content/pm/ApplicationInfo;)Landroid/graphics/drawable/Drawable;"
      (info) (:public :abstract))
  (:method "getApplicationIcon" "(Ljava/lang/String;)Landroid/graphics/drawable/Drawable;" (package-name)
      (:public :abstract))
  (:method "getText" "(Ljava/lang/String;ILandroid/content/pm/ApplicationInfo;)Ljava/lang/CharSequence;"
      (package-name resid app-info) (:public :abstract))
  (:method "getResourcesForApplication"
      "(Landroid/content/pm/ApplicationInfo;)Landroid/content/res/Resources;" (app) (:public :abstract))
  (:method "getResourcesForApplication" "(Ljava/lang/String;)Landroid/content/res/Resources;" (package-name)
      (:public :abstract))
  (:method "getPackagesForUid" "(I)[Ljava/lang/String;" (uid) (:public :abstract))
  (:method "getNameForUid" "(I)Ljava/lang/String;" (uid) (:public :abstract))
  (:method "getPackageUid" "(Ljava/lang/String;I)I" (package-name flags) (:public :abstract))
  (:method "isSafeMode" "()Z" () (:public :abstract))
  (:method "getPermissionInfo" "(Ljava/lang/String;I)Landroid/content/pm/PermissionInfo;" (perm-name flags)
      (:public :abstract))
  (:method "checkSignatures" "(Ljava/lang/String;Ljava/lang/String;)I" (package-name1 package-name2)
      (:public :abstract))
  (:method "isInstantApp" "()Z" () (:public) (java-return 0))
  (:method "isInstantApp" "(Ljava/lang/String;)Z" (package-name) (:public) (java-return 0))
  (:method "canRequestPackageInstalls" "()Z" () (:public) (java-return 0))
  (:method "getPackageInstaller" "()Landroid/content/pm/PackageInstaller;" () (:public) (java-return 0))
  (:method "isPackageSuspended" "()Z" () (:public) (java-return 0))
  (:method "isDeviceUpgrading" "()Z" () (:public) (java-return 0))
  (:method "getLeanbackLaunchIntentForPackage" "(Ljava/lang/String;)Landroid/content/Intent;" (package-name)
      (:public)
    (java-return 0))
  (:method "getModuleInfo" "(Ljava/lang/String;I)Landroid/content/pm/ModuleInfo;" (package-name flags)
      (:public)
    (dex-throw (java-new "Landroid/content/pm/PackageManager$NameNotFoundException;" "(Ljava/lang/String;)V"
                 package-name)))
  (:method "getDefaultActivityIcon" "()Landroid/graphics/drawable/Drawable;" () (:public) (java-return 0))
  (:method "getActivityIcon" "(Landroid/content/ComponentName;)Landroid/graphics/drawable/Drawable;"
      (activity-name) (:public)
    (java-return 0))
  (:method "resolveContentProvider"
      "(Ljava/lang/String;Landroid/content/pm/PackageManager$ComponentInfoFlags;)Landroid/content/pm/ProviderInfo;"
      (authority flags) (:public)
    (java-return (dex-invoke-virtual this :self "resolveContentProvider"
                   "(Ljava/lang/String;I)Landroid/content/pm/ProviderInfo;" authority
                   (dex-long-to-int (dex-invoke-virtual flags
                                      "Landroid/content/pm/PackageManager$ComponentInfoFlags;" "getValue"
                                      "()J")))))
  (:method "getDrawable"
      "(Ljava/lang/String;ILandroid/content/pm/ApplicationInfo;)Landroid/graphics/drawable/Drawable;"
      (package-name resid app-info) (:public)
    (when (dex-if-eqz resid) (java-return 0))
    (dex-try
      (let ((r (if (dex-if-nez app-info)
                 (dex-invoke-virtual this :self "getResourcesForApplication"
                   "(Landroid/content/pm/ApplicationInfo;)Landroid/content/res/Resources;" app-info)
                 (dex-invoke-virtual this :self "getResourcesForApplication"
                   "(Ljava/lang/String;)Landroid/content/res/Resources;" package-name))))
        (java-return (dex-invoke-virtual r "Landroid/content/res/Resources;" "getDrawable"
                       "(I)Landroid/graphics/drawable/Drawable;" resid)))
      (:catch ("Landroid/content/pm/PackageManager$NameNotFoundException;" "Ljava/lang/RuntimeException;") e
        (java-return 0))))
  (:method "hasSigningCertificate" "(Ljava/lang/String;[BI)Z" (package-name certificate type) (:public)
    (dex-try
      (let ((info (dex-invoke-virtual this :self "getPackageInfo"
                    "(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;" package-name
                    (dex-sget :self "GET_SIGNING_CERTIFICATES" "I"))))
        (let ((signers (if (dex-if-nez (dex-iget-object info "Landroid/content/pm/PackageInfo;" "signingInfo"
                                         "Landroid/content/pm/SigningInfo;"))
                         (dex-invoke-virtual
                           (dex-iget-object info "Landroid/content/pm/PackageInfo;" "signingInfo"
                             "Landroid/content/pm/SigningInfo;") "Landroid/content/pm/SigningInfo;"
                           "getApkContentsSigners" "()[Landroid/content/pm/Signature;")
                         (dex-iget-object info "Landroid/content/pm/PackageInfo;" "signatures"
                           "[Landroid/content/pm/Signature;"))))
          (when (dex-if-eqz signers) (java-return 0))
          (java-for-each (s "[Landroid/content/pm/Signature;" signers)
            (let ((b (dex-invoke-virtual s "Landroid/content/pm/Signature;" "toByteArray" "()[B")))
              (when (dex-if-eq type (dex-sget :self "CERT_INPUT_SHA256" "I"))
                (setq b (dex-invoke-virtual
                          (dex-invoke-static "Ljava/security/MessageDigest;" "getInstance"
                            "(Ljava/lang/String;)Ljava/security/MessageDigest;" (dex-const-string "SHA-256"))
                          "Ljava/security/MessageDigest;" "digest" "([B)[B" b)))
              (when (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals" "([B[B)Z" b certificate))
                (java-return 1))))))
      (:catch ("Landroid/content/pm/PackageManager$NameNotFoundException;"
                "Ljava/security/NoSuchAlgorithmException;") e
        (java-return 0)))
    (java-return 0))
  (:method "isAutoRevokeWhitelisted" "()Z" () (:public) (java-return 1))
  (:method "isPermissionRevokedByPolicy" "(Ljava/lang/String;Ljava/lang/String;)Z" (perm-name package-name)
      (:public)
    (java-return 0))
  (:method "queryIntentActivityOptions"
      "(Landroid/content/ComponentName;[Landroid/content/Intent;Landroid/content/Intent;I)Ljava/util/List;"
      (caller specifics intent flags) (:public)
    (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((seen (java-new "Ljava/util/HashSet;" "()V")))
        (when (dex-if-nez specifics)
          (let* ((i 0))
            (java-loop ((dex-if-lt i (dex-array-length specifics)) (setq i (dex-add-int i 1)))
              (when (dex-if-eqz (dex-aget-object specifics i)) (return-from continue))
              (let ((r (dex-invoke-virtual this :self "resolveActivity"
                         "(Landroid/content/Intent;I)Landroid/content/pm/ResolveInfo;"
                         (dex-aget-object specifics i) flags)))
                (when (or
                        (or
                          (dex-if-eqz r)
                          (dex-if-eqz (dex-iget-object r "Landroid/content/pm/ResolveInfo;" "activityInfo"
                                        "Landroid/content/pm/ActivityInfo;")))
                        (not (dex-if-nez (dex-invoke-virtual seen "Ljava/util/HashSet;" "add"
                                           "(Ljava/lang/Object;)Z"
                                           (java-string
                                             ("Ljava/lang/String;" (dex-iget-object
                                                                     (dex-iget-object r
                                                                       "Landroid/content/pm/ResolveInfo;"
                                                                       "activityInfo"
                                                                       "Landroid/content/pm/ActivityInfo;")
                                                                     "Landroid/content/pm/PackageItemInfo;"
                                                                     "packageName" "Ljava/lang/String;")) "/"
                                             ("Ljava/lang/String;" (dex-iget-object
                                                                     (dex-iget-object r
                                                                       "Landroid/content/pm/ResolveInfo;"
                                                                       "activityInfo"
                                                                       "Landroid/content/pm/ActivityInfo;")
                                                                     "Landroid/content/pm/PackageItemInfo;"
                                                                     "name" "Ljava/lang/String;")))))))
                  (return-from continue))
                (dex-iput r "Landroid/content/pm/ResolveInfo;" "specificIndex" "I" i)
                (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" r)))))
        (java-for-each (r-2 "Ljava/util/List;"
                         (dex-invoke-virtual this :self "queryIntentActivities"
                           "(Landroid/content/Intent;I)Ljava/util/List;" intent flags)
                         :as "Landroid/content/pm/ResolveInfo;")
          (when (or
                  (dex-if-eqz (dex-iget-object r-2 "Landroid/content/pm/ResolveInfo;" "activityInfo"
                                "Landroid/content/pm/ActivityInfo;"))
                  (dex-if-nez (dex-invoke-virtual seen "Ljava/util/HashSet;" "add" "(Ljava/lang/Object;)Z"
                                (java-string
                                  ("Ljava/lang/String;" (dex-iget-object
                                                          (dex-iget-object r-2
                                                            "Landroid/content/pm/ResolveInfo;" "activityInfo"
                                                            "Landroid/content/pm/ActivityInfo;")
                                                          "Landroid/content/pm/PackageItemInfo;" "packageName"
                                                          "Ljava/lang/String;")) "/"
                                  ("Ljava/lang/String;" (dex-iget-object
                                                          (dex-iget-object r-2
                                                            "Landroid/content/pm/ResolveInfo;" "activityInfo"
                                                            "Landroid/content/pm/ActivityInfo;")
                                                          "Landroid/content/pm/PackageItemInfo;" "name"
                                                          "Ljava/lang/String;"))))))
            (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" r-2)))
        (java-return out))))
  (:method "getUserBadgedLabel" "(Ljava/lang/CharSequence;Landroid/os/UserHandle;)Ljava/lang/CharSequence;"
      (label user) (:public)
    (java-return label)))
(java-class "Landroid/content/pm/PackageManager$NameNotFoundException;"
  (:super "Landroid/util/AndroidException;" :access (:public :static)
    :source "android/content/pm/PackageManager.java" :outer "Landroid/content/pm/PackageManager;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V" name)))
(java-class "Landroid/content/pm/PackageManager$PackageInfoFlags;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/content/pm/PackageManager.java" :outer "Landroid/content/pm/PackageManager;")
  (:field "value" "J" (:private :final))
  (:method "<init>" "(J)V" (value) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "value" "J" value))
  (:method "of" "(J)Landroid/content/pm/PackageManager$PackageInfoFlags;" (value) (:public :static)
    (java-return (java-new :self "(J)V" value)))
  (:method "getValue" "()J" () (:public) (java-return (java-field "value" "J"))))
(java-class "Landroid/content/pm/PackageManager$ApplicationInfoFlags;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/content/pm/PackageManager.java" :outer "Landroid/content/pm/PackageManager;")
  (:field "value" "J" (:private :final))
  (:method "<init>" "(J)V" (value) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "value" "J" value))
  (:method "of" "(J)Landroid/content/pm/PackageManager$ApplicationInfoFlags;" (value) (:public :static)
    (java-return (java-new :self "(J)V" value)))
  (:method "getValue" "()J" () (:public) (java-return (java-field "value" "J"))))
(java-class "Landroid/content/pm/PackageManager$ComponentInfoFlags;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/content/pm/PackageManager.java" :outer "Landroid/content/pm/PackageManager;")
  (:field "value" "J" (:private :final))
  (:method "<init>" "(J)V" (value) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "value" "J" value))
  (:method "of" "(J)Landroid/content/pm/PackageManager$ComponentInfoFlags;" (value) (:public :static)
    (java-return (java-new :self "(J)V" value)))
  (:method "getValue" "()J" () (:public) (java-return (java-field "value" "J"))))
(java-class "Landroid/content/pm/PackageManager$ResolveInfoFlags;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/content/pm/PackageManager.java" :outer "Landroid/content/pm/PackageManager;")
  (:field "value" "J" (:private :final))
  (:method "<init>" "(J)V" (value) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "value" "J" value))
  (:method "of" "(J)Landroid/content/pm/PackageManager$ResolveInfoFlags;" (value) (:public :static)
    (java-return (java-new :self "(J)V" value)))
  (:method "getValue" "()J" () (:public) (java-return (java-field "value" "J"))))
(java-class "Landroid/content/pm/PermissionInfo;"
  (:super "Landroid/content/pm/PackageItemInfo;" :access (:public)
    :source "android/content/pm/PermissionInfo.java")
  (:field "PROTECTION_NORMAL" "I" (:public :static :final) 0)
  (:field "PROTECTION_DANGEROUS" "I" (:public :static :final) 1)
  (:field "PROTECTION_SIGNATURE" "I" (:public :static :final) 2)
  (:field "protectionLevel" "I" (:public))
  (:field "group" "Ljava/lang/String;" (:public))
  (:field "PROTECTION_MASK_BASE" "I" (:public :static :final) 15)
  (:field "PROTECTION_MASK_FLAGS" "I" (:public :static :final) 65520)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/PackageItemInfo;" "<init>" "()V"))
  (:method "getProtection" "()I" () (:public)
    (java-return (dex-and-int (java-field "protectionLevel" "I") (dex-sget :self "PROTECTION_MASK_BASE" "I"))))
  (:method "getProtectionFlags" "()I" () (:public)
    (java-return (dex-and-int (java-field "protectionLevel" "I")
                   (dex-not-int (dex-sget :self "PROTECTION_MASK_BASE" "I"))))))
(java-class "Landroid/content/pm/ProviderInfo;"
  (:super "Landroid/content/pm/ComponentInfo;" :interfaces ("Landroid/os/Parcelable;")
    :access (:public :final) :source "android/content/pm/ProviderInfo.java")
  (:field "authority" "Ljava/lang/String;" (:public))
  (:field "readPermission" "Ljava/lang/String;" (:public))
  (:field "writePermission" "Ljava/lang/String;" (:public))
  (:field "grantUriPermissions" "Z" (:public))
  (:field "forceUriPermissions" "Z" (:public))
  (:field "multiprocess" "Z" (:public))
  (:field "isSyncable" "Z" (:public))
  (:field "initOrder" "I" (:public))
  (:field "flags" "I" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/ComponentInfo;" "<init>" "()V"))
  (:method "<init>" "(Landroid/content/pm/ProviderInfo;)V" (o) (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/ComponentInfo;" "<init>"
      "(Landroid/content/pm/ComponentInfo;)V" o)
    (java-set-field "authority" "Ljava/lang/String;"
      (dex-iget-object o :self "authority" "Ljava/lang/String;"))
    (java-set-field "readPermission" "Ljava/lang/String;"
      (dex-iget-object o :self "readPermission" "Ljava/lang/String;"))
    (java-set-field "writePermission" "Ljava/lang/String;"
      (dex-iget-object o :self "writePermission" "Ljava/lang/String;"))
    (java-set-field "grantUriPermissions" "Z" (dex-iget-boolean o :self "grantUriPermissions" "Z"))
    (java-set-field "multiprocess" "Z" (dex-iget-boolean o :self "multiprocess" "Z"))
    (java-set-field "initOrder" "I" (dex-iget o :self "initOrder" "I"))
    (java-set-field "flags" "I" (dex-iget o :self "flags" "I")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest f) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/content/pm/ResolveInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/pm/ResolveInfo.java")
  (:field "activityInfo" "Landroid/content/pm/ActivityInfo;" (:public))
  (:field "serviceInfo" "Landroid/content/pm/ServiceInfo;" (:public))
  (:field "providerInfo" "Landroid/content/pm/ProviderInfo;" (:public))
  (:field "filter" "Landroid/content/IntentFilter;" (:public))
  (:field "priority" "I" (:public))
  (:field "preferredOrder" "I" (:public))
  (:field "match" "I" (:public))
  (:field "specificIndex" "I" (:public))
  (:field "labelRes" "I" (:public))
  (:field "icon" "I" (:public))
  (:field "nonLocalizedLabel" "Ljava/lang/CharSequence;" (:public))
  (:field "resolvePackageName" "Ljava/lang/String;" (:public))
  (:field "isDefault" "Z" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "specificIndex" "I" -1))
  (:method "loadLabel" "(Landroid/content/pm/PackageManager;)Ljava/lang/CharSequence;" (pm) (:public)
    (let ((ci (if (dex-if-nez (java-field "activityInfo" "Landroid/content/pm/ActivityInfo;"))
                (java-field "activityInfo" "Landroid/content/pm/ActivityInfo;")
                (if (dex-if-nez (java-field "serviceInfo" "Landroid/content/pm/ServiceInfo;"))
                  (java-field "serviceInfo" "Landroid/content/pm/ServiceInfo;")
                  (java-field "providerInfo" "Landroid/content/pm/ProviderInfo;")))))
      (java-return (if (dex-if-nez ci)
                     (dex-invoke-virtual ci "Landroid/content/pm/ComponentInfo;" "loadLabel"
                       "(Landroid/content/pm/PackageManager;)Ljava/lang/CharSequence;" pm)
                     (java-field "nonLocalizedLabel" "Ljava/lang/CharSequence;")))))
  (:method "loadIcon" "(Landroid/content/pm/PackageManager;)Landroid/graphics/drawable/Drawable;" (pm)
      (:public)
    (let ((ci (if (dex-if-nez (java-field "activityInfo" "Landroid/content/pm/ActivityInfo;"))
                (java-field "activityInfo" "Landroid/content/pm/ActivityInfo;")
                (if (dex-if-nez (java-field "serviceInfo" "Landroid/content/pm/ServiceInfo;"))
                  (java-field "serviceInfo" "Landroid/content/pm/ServiceInfo;")
                  (java-field "providerInfo" "Landroid/content/pm/ProviderInfo;")))))
      (when (and (dex-if-nez (java-field "icon" "I")) (dex-if-nez ci))
        (let ((d (dex-invoke-virtual pm "Landroid/content/pm/PackageManager;" "getDrawable"
                   "(Ljava/lang/String;ILandroid/content/pm/ApplicationInfo;)Landroid/graphics/drawable/Drawable;"
                   (dex-iget-object ci "Landroid/content/pm/PackageItemInfo;" "packageName"
                     "Ljava/lang/String;") (java-field "icon" "I")
                   (dex-iget-object ci "Landroid/content/pm/ComponentInfo;" "applicationInfo"
                     "Landroid/content/pm/ApplicationInfo;"))))
          (when (dex-if-nez d) (java-return d))))
      (java-return (if (dex-if-nez ci)
                     (dex-invoke-virtual ci "Landroid/content/pm/ComponentInfo;" "loadIcon"
                       "(Landroid/content/pm/PackageManager;)Landroid/graphics/drawable/Drawable;" pm)
                     0))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest f) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/content/pm/ServiceInfo;"
  (:super "Landroid/content/pm/ComponentInfo;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/pm/ServiceInfo.java")
  (:field "FOREGROUND_SERVICE_TYPE_NONE" "I" (:public :static :final) 0)
  (:field "FOREGROUND_SERVICE_TYPE_DATA_SYNC" "I" (:public :static :final) 1)
  (:field "FOREGROUND_SERVICE_TYPE_MANIFEST" "I" (:public :static :final) -1)
  (:field "FOREGROUND_SERVICE_TYPE_SHORT_SERVICE" "I" (:public :static :final) 2048)
  (:field "permission" "Ljava/lang/String;" (:public))
  (:field "flags" "I" (:public))
  (:field "foregroundServiceType" "I" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/ComponentInfo;" "<init>" "()V"))
  (:method "<init>" "(Landroid/content/pm/ServiceInfo;)V" (o) (:public :constructor)
    (dex-invoke-direct this "Landroid/content/pm/ComponentInfo;" "<init>"
      "(Landroid/content/pm/ComponentInfo;)V" o)
    (java-set-field "permission" "Ljava/lang/String;"
      (dex-iget-object o :self "permission" "Ljava/lang/String;"))
    (java-set-field "flags" "I" (dex-iget o :self "flags" "I"))
    (java-set-field "foregroundServiceType" "I" (dex-iget o :self "foregroundServiceType" "I")))
  (:method "getForegroundServiceType" "()I" () (:public)
    (java-return (java-field "foregroundServiceType" "I")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest f) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/content/pm/ShortcutInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/content/pm/ShortcutInfo.java")
  (:field "DISABLED_REASON_NOT_DISABLED" "I" (:public :static :final) 0)
  (:field "DISABLED_REASON_BY_APP" "I" (:public :static :final) 1)
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:field "id" "Ljava/lang/String;" (:final))
  (:field "packageName" "Ljava/lang/String;" (:final))
  (:field "activity" "Landroid/content/ComponentName;")
  (:field "categories" "Ljava/util/Set;")
  (:field "shortLabel" "Ljava/lang/CharSequence;")
  (:field "longLabel" "Ljava/lang/CharSequence;")
  (:field "disabledMessage" "Ljava/lang/CharSequence;")
  (:field "intents" "[Landroid/content/Intent;")
  (:field "extras" "Landroid/os/PersistableBundle;")
  (:field "locusId" "Landroid/content/LocusId;")
  (:field "icon" "Landroid/graphics/drawable/Icon;")
  (:field "rank" "I")
  (:field "dynamic" "Z")
  (:field "pinned" "Z")
  (:field "enabled" "Z")
  (:field "longLived" "Z")
  (:field "changed" "J")
  (:field "SURFACE_LAUNCHER" "I" (:public :static :final) 1)
  (:field "excludedSurfaces" "I" (:private))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (id package-name) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "dynamic" "Z" 1)
    (java-set-field "enabled" "Z" 1)
    (java-set-field "changed" "J" (dex-invoke-static "Ljava/lang/System;" "currentTimeMillis" "()J"))
    (java-set-field "id" "Ljava/lang/String;" id)
    (java-set-field "packageName" "Ljava/lang/String;" package-name))
  (:method "getId" "()Ljava/lang/String;" () (:public) (java-return (java-field "id" "Ljava/lang/String;")))
  (:method "getPackage" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "packageName" "Ljava/lang/String;")))
  (:method "getActivity" "()Landroid/content/ComponentName;" () (:public)
    (java-return (java-field "activity" "Landroid/content/ComponentName;")))
  (:method "getCategories" "()Ljava/util/Set;" () (:public)
    (java-return (java-field "categories" "Ljava/util/Set;")))
  (:method "getShortLabel" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "shortLabel" "Ljava/lang/CharSequence;")))
  (:method "getLongLabel" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "longLabel" "Ljava/lang/CharSequence;")))
  (:method "getDisabledMessage" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "disabledMessage" "Ljava/lang/CharSequence;")))
  (:method "getDisabledReason" "()I" () (:public)
    (java-return (if (dex-if-nez (java-field "enabled" "Z"))
                   (dex-sget :self "DISABLED_REASON_NOT_DISABLED" "I")
                   (dex-sget :self "DISABLED_REASON_BY_APP" "I"))))
  (:method "getIntent" "()Landroid/content/Intent;" () (:public)
    (java-return (if (and
                       (dex-if-nez (java-field "intents" "[Landroid/content/Intent;"))
                       (dex-if-gtz (dex-array-length (java-field "intents" "[Landroid/content/Intent;"))))
                   (dex-aget-object (java-field "intents" "[Landroid/content/Intent;")
                     (dex-sub-int (dex-array-length (java-field "intents" "[Landroid/content/Intent;")) 1))
                   0)))
  (:method "getIntents" "()[Landroid/content/Intent;" () (:public)
    (java-return (if (dex-if-nez (java-field "intents" "[Landroid/content/Intent;"))
                   (dex-check-cast "[Landroid/content/Intent;"
                     (dex-invoke-virtual (java-field "intents" "[Landroid/content/Intent;")
                       "[Landroid/content/Intent;" "clone" "()Ljava/lang/Object;"))
                   0)))
  (:method "getExtras" "()Landroid/os/PersistableBundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/PersistableBundle;")))
  (:method "getLocusId" "()Landroid/content/LocusId;" () (:public)
    (java-return (java-field "locusId" "Landroid/content/LocusId;")))
  (:method "getRank" "()I" () (:public) (java-return (java-field "rank" "I")))
  (:method "getLastChangedTimestamp" "()J" () (:public) (java-return (java-field "changed" "J")))
  (:method "getUserHandle" "()Landroid/os/UserHandle;" () (:public)
    (java-return (dex-invoke-static "Landroid/os/Process;" "myUserHandle" "()Landroid/os/UserHandle;")))
  (:method "isDynamic" "()Z" () (:public) (java-return (java-field "dynamic" "Z")))
  (:method "isPinned" "()Z" () (:public) (java-return (java-field "pinned" "Z")))
  (:method "isCached" "()Z" () (:public) (java-return 0))
  (:method "isDeclaredInManifest" "()Z" () (:public) (java-return 0))
  (:method "isImmutable" "()Z" () (:public) (java-return 0))
  (:method "isEnabled" "()Z" () (:public) (java-return (java-field "enabled" "Z")))
  (:method "isExcludedFromSurfaces" "(I)Z" (surface) (:public)
    (java-return (b2i (dex-if-nez (dex-and-int (java-field "excludedSurfaces" "I") surface)))))
  (:method "getExcludedFromSurfaces" "()I" () (:public) (java-return (java-field "excludedSurfaces" "I")))
  (:method "hasKeyFieldsOnly" "()Z" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/content/pm/ShortcutInfo$1;" "()V"))))
(java-class "Landroid/content/pm/ShortcutInfo$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/content/pm/ShortcutInfo.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/content/pm/ShortcutInfo;" (source) (:public)
    (java-return (dex-check-cast "Landroid/content/pm/ShortcutInfo;"
                   (dex-invoke-virtual source "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/content/pm/ShortcutInfo;" (size) (:public)
    (java-return (dex-new-array "[Landroid/content/pm/ShortcutInfo;" size))))
(java-class "Landroid/content/pm/ShortcutInfo$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/content/pm/ShortcutInfo.java"
    :outer "Landroid/content/pm/ShortcutInfo;")
  (:field "info" "Landroid/content/pm/ShortcutInfo;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;Ljava/lang/String;)V" (context id) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (or (dex-if-eqz id) (dex-if-nez (dex-invoke-virtual id "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "id cannot be empty"))))
    (java-set-field "info" "Landroid/content/pm/ShortcutInfo;"
      (java-new "Landroid/content/pm/ShortcutInfo;" "(Ljava/lang/String;Ljava/lang/String;)V" id
        (dex-invoke-virtual context "Landroid/content/Context;" "getPackageName" "()Ljava/lang/String;"))))
  (:method "setActivity" "(Landroid/content/ComponentName;)Landroid/content/pm/ShortcutInfo$Builder;"
      (activity) (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput-object %object-1 "Landroid/content/pm/ShortcutInfo;" "activity"
        "Landroid/content/ComponentName;" activity))
    (java-return this))
  (:method "setCategories" "(Ljava/util/Set;)Landroid/content/pm/ShortcutInfo$Builder;" (categories) (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput-object %object-1 "Landroid/content/pm/ShortcutInfo;" "categories" "Ljava/util/Set;" categories))
    (java-return this))
  (:method "setShortLabel" "(Ljava/lang/CharSequence;)Landroid/content/pm/ShortcutInfo$Builder;" (label)
      (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput-object %object-1 "Landroid/content/pm/ShortcutInfo;" "shortLabel" "Ljava/lang/CharSequence;"
        label))
    (java-return this))
  (:method "setLongLabel" "(Ljava/lang/CharSequence;)Landroid/content/pm/ShortcutInfo$Builder;" (label)
      (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput-object %object-1 "Landroid/content/pm/ShortcutInfo;" "longLabel" "Ljava/lang/CharSequence;"
        label))
    (java-return this))
  (:method "setDisabledMessage" "(Ljava/lang/CharSequence;)Landroid/content/pm/ShortcutInfo$Builder;"
      (message) (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput-object %object-1 "Landroid/content/pm/ShortcutInfo;" "disabledMessage"
        "Ljava/lang/CharSequence;" message))
    (java-return this))
  (:method "setIntent" "(Landroid/content/Intent;)Landroid/content/pm/ShortcutInfo$Builder;" (intent)
      (:public)
    (java-return (dex-invoke-virtual this :self "setIntents"
                   "([Landroid/content/Intent;)Landroid/content/pm/ShortcutInfo$Builder;"
                   (java-array "[Landroid/content/Intent;" intent))))
  (:method "setIntents" "([Landroid/content/Intent;)Landroid/content/pm/ShortcutInfo$Builder;" (intents)
      (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput-object %object-1 "Landroid/content/pm/ShortcutInfo;" "intents" "[Landroid/content/Intent;"
        (dex-check-cast "[Landroid/content/Intent;"
          (dex-invoke-virtual intents "[Landroid/content/Intent;" "clone" "()Ljava/lang/Object;"))))
    (java-return this))
  (:method "setExtras" "(Landroid/os/PersistableBundle;)Landroid/content/pm/ShortcutInfo$Builder;" (extras)
      (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput-object %object-1 "Landroid/content/pm/ShortcutInfo;" "extras" "Landroid/os/PersistableBundle;"
        extras))
    (java-return this))
  (:method "setLocusId" "(Landroid/content/LocusId;)Landroid/content/pm/ShortcutInfo$Builder;" (locus-id)
      (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput-object %object-1 "Landroid/content/pm/ShortcutInfo;" "locusId" "Landroid/content/LocusId;"
        locus-id))
    (java-return this))
  (:method "setIcon" "(Landroid/graphics/drawable/Icon;)Landroid/content/pm/ShortcutInfo$Builder;" (icon)
      (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput-object %object-1 "Landroid/content/pm/ShortcutInfo;" "icon" "Landroid/graphics/drawable/Icon;"
        icon))
    (java-return this))
  (:method "setRank" "(I)Landroid/content/pm/ShortcutInfo$Builder;" (rank) (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput %object-1 "Landroid/content/pm/ShortcutInfo;" "rank" "I" rank))
    (java-return this))
  (:method "setLongLived" "(Z)Landroid/content/pm/ShortcutInfo$Builder;" (long-lived) (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput-boolean %object-1 "Landroid/content/pm/ShortcutInfo;" "longLived" "Z" long-lived))
    (java-return this))
  (:method "setPerson" "(Landroid/app/Person;)Landroid/content/pm/ShortcutInfo$Builder;" (person) (:public)
    (java-return this))
  (:method "setPersons" "([Landroid/app/Person;)Landroid/content/pm/ShortcutInfo$Builder;" (persons) (:public)
    (java-return this))
  (:method "setExcludedFromSurfaces" "(I)Landroid/content/pm/ShortcutInfo$Builder;" (surfaces) (:public)
    (let* ((%object-1 (java-field "info" "Landroid/content/pm/ShortcutInfo;")))
      (dex-iput %object-1 "Landroid/content/pm/ShortcutInfo;" "excludedSurfaces" "I" surfaces))
    (java-return this))
  (:method "build" "()Landroid/content/pm/ShortcutInfo;" () (:public)
    (when (dex-if-eqz (dex-iget-object (java-field "info" "Landroid/content/pm/ShortcutInfo;")
                        "Landroid/content/pm/ShortcutInfo;" "shortLabel" "Ljava/lang/CharSequence;"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Shortcut must have a short label"))))
    (java-return (java-field "info" "Landroid/content/pm/ShortcutInfo;"))))
(java-class "Landroid/content/pm/ShortcutManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/pm/ShortcutManager.java")
  (:field "FLAG_MATCH_MANIFEST" "I" (:public :static :final) 1)
  (:field "FLAG_MATCH_DYNAMIC" "I" (:public :static :final) 2)
  (:field "FLAG_MATCH_PINNED" "I" (:public :static :final) 4)
  (:field "FLAG_MATCH_CACHED" "I" (:public :static :final) 8)
  (:field "MAX" "I" (:private :static :final) 15)
  (:field "dynamic" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "dynamic" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "setDynamicShortcuts" "(Ljava/util/List;)Z" (shortcuts) (:public :synchronized)
    (when (dex-if-gt (dex-invoke-interface shortcuts "Ljava/util/List;" "size" "()I")
            (dex-sget :self "MAX" "I"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Max number of dynamic shortcuts exceeded"))))
    (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V")
    (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "addAll"
      "(Ljava/util/Collection;)Z" shortcuts)
    (java-return 1))
  (:method "getDynamicShortcuts" "()Ljava/util/List;" () (:public :synchronized)
    (java-return (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                   (java-field "dynamic" "Ljava/util/ArrayList;"))))
  (:method "getManifestShortcuts" "()Ljava/util/List;" () (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "getPinnedShortcuts" "()Ljava/util/List;" () (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "getShortcuts" "(I)Ljava/util/List;" (match-flags) (:public :synchronized)
    (java-return (if (dex-if-nez (dex-and-int match-flags (dex-sget :self "FLAG_MATCH_DYNAMIC" "I")))
                   (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                     (java-field "dynamic" "Ljava/util/ArrayList;"))
                   (java-new "Ljava/util/ArrayList;" "()V"))))
  (:method "addDynamicShortcuts" "(Ljava/util/List;)Z" (shortcuts) (:public :synchronized)
    (java-for-each (s "Ljava/util/List;" shortcuts :as "Landroid/content/pm/ShortcutInfo;")
      (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "removeIf"
        "(Ljava/util/function/Predicate;)Z"
        (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
          (:invoke-static :self "lambda$addDynamicShortcuts$0"
            "(Landroid/content/pm/ShortcutInfo;Landroid/content/pm/ShortcutInfo;)Z") s))
      (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" s))
    (java-return 1))
  (:method "pushDynamicShortcut" "(Landroid/content/pm/ShortcutInfo;)V" (shortcut) (:public :synchronized)
    (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "removeIf"
      "(Ljava/util/function/Predicate;)Z"
      (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
        (:invoke-static :self "lambda$pushDynamicShortcut$1"
          "(Landroid/content/pm/ShortcutInfo;Landroid/content/pm/ShortcutInfo;)Z") shortcut))
    (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" shortcut)
    (java-loop ((dex-if-gt
                  (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "size" "()I") (dex-sget :self "MAX" "I")))
      (dex-check-cast "Landroid/content/pm/ShortcutInfo;"
        (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
          "(I)Ljava/lang/Object;" 0))))
  (:method "removeDynamicShortcuts" "(Ljava/util/List;)V" (ids) (:public :synchronized)
    (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "removeIf"
      "(Ljava/util/function/Predicate;)Z"
      (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
        (:invoke-static :self "lambda$removeDynamicShortcuts$2"
          "(Ljava/util/List;Landroid/content/pm/ShortcutInfo;)Z") ids)))
  (:method "removeAllDynamicShortcuts" "()V" () (:public :synchronized)
    (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V"))
  (:method "removeLongLivedShortcuts" "(Ljava/util/List;)V" (ids) (:public :synchronized)
    (dex-invoke-virtual this :self "removeDynamicShortcuts" "(Ljava/util/List;)V" ids))
  (:method "updateShortcuts" "(Ljava/util/List;)Z" (shortcuts) (:public :synchronized)
    (java-for-each (s "Ljava/util/List;" shortcuts :as "Landroid/content/pm/ShortcutInfo;")
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;")
                                   "Ljava/util/ArrayList;" "size" "()I"))
                    (setq i (dex-add-int i 1)))
          (when (dex-if-nez (dex-invoke-virtual
                              (dex-iget-object
                                (dex-check-cast "Landroid/content/pm/ShortcutInfo;"
                                  (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;")
                                    "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
                                "Landroid/content/pm/ShortcutInfo;" "id" "Ljava/lang/String;")
                              "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                              (dex-iget-object s "Landroid/content/pm/ShortcutInfo;" "id" "Ljava/lang/String;")))
            (dex-check-cast "Landroid/content/pm/ShortcutInfo;"
              (dex-invoke-virtual (java-field "dynamic" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "set"
                "(ILjava/lang/Object;)Ljava/lang/Object;" i s))))))
    (java-return 1))
  (:method "disableShortcuts" "(Ljava/util/List;)V" (ids) (:public :synchronized)
    (java-for-each (d "Ljava/util/ArrayList;" (java-field "dynamic" "Ljava/util/ArrayList;")
                     :as "Landroid/content/pm/ShortcutInfo;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-interface ids "Ljava/util/List;" "contains" "(Ljava/lang/Object;)Z"
                          (dex-iget-object d "Landroid/content/pm/ShortcutInfo;" "id" "Ljava/lang/String;")))
        (dex-iput-boolean d "Landroid/content/pm/ShortcutInfo;" "enabled" "Z" 0))))
  (:method "disableShortcuts" "(Ljava/util/List;Ljava/lang/CharSequence;)V" (ids disabled-message) (:public)
    (dex-invoke-virtual this :self "disableShortcuts" "(Ljava/util/List;)V" ids))
  (:method "enableShortcuts" "(Ljava/util/List;)V" (ids) (:public :synchronized)
    (java-for-each (d "Ljava/util/ArrayList;" (java-field "dynamic" "Ljava/util/ArrayList;")
                     :as "Landroid/content/pm/ShortcutInfo;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-interface ids "Ljava/util/List;" "contains" "(Ljava/lang/Object;)Z"
                          (dex-iget-object d "Landroid/content/pm/ShortcutInfo;" "id" "Ljava/lang/String;")))
        (dex-iput-boolean d "Landroid/content/pm/ShortcutInfo;" "enabled" "Z" 1))))
  (:method "getMaxShortcutCountPerActivity" "()I" () (:public) (java-return (dex-sget :self "MAX" "I")))
  (:method "isRateLimitingActive" "()Z" () (:public) (java-return 0))
  (:method "getIconMaxWidth" "()I" () (:public) (java-return 192))
  (:method "getIconMaxHeight" "()I" () (:public) (java-return 192))
  (:method "reportShortcutUsed" "(Ljava/lang/String;)V" (shortcut-id) (:public))
  (:method "isRequestPinShortcutSupported" "()Z" () (:public) (java-return 0))
  (:method "requestPinShortcut" "(Landroid/content/pm/ShortcutInfo;Landroid/content/IntentSender;)Z"
      (shortcut result-intent) (:public)
    (java-return 0))
  (:method "createShortcutResultIntent" "(Landroid/content/pm/ShortcutInfo;)Landroid/content/Intent;"
      (shortcut) (:public)
    (java-return (java-new "Landroid/content/Intent;" "()V")))
  (:method "lambda$addDynamicShortcuts$0"
      "(Landroid/content/pm/ShortcutInfo;Landroid/content/pm/ShortcutInfo;)Z" (s d)
      (:private :static :synthetic)
    (java-return (dex-invoke-virtual
                   (dex-iget-object d "Landroid/content/pm/ShortcutInfo;" "id" "Ljava/lang/String;")
                   "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                   (dex-iget-object s "Landroid/content/pm/ShortcutInfo;" "id" "Ljava/lang/String;"))))
  (:method "lambda$pushDynamicShortcut$1"
      "(Landroid/content/pm/ShortcutInfo;Landroid/content/pm/ShortcutInfo;)Z" (shortcut d)
      (:private :static :synthetic)
    (java-return (dex-invoke-virtual
                   (dex-iget-object d "Landroid/content/pm/ShortcutInfo;" "id" "Ljava/lang/String;")
                   "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                   (dex-iget-object shortcut "Landroid/content/pm/ShortcutInfo;" "id" "Ljava/lang/String;"))))
  (:method "lambda$removeDynamicShortcuts$2" "(Ljava/util/List;Landroid/content/pm/ShortcutInfo;)Z" (ids d)
      (:private :static :synthetic)
    (java-return (dex-invoke-interface ids "Ljava/util/List;" "contains" "(Ljava/lang/Object;)Z"
                   (dex-iget-object d "Landroid/content/pm/ShortcutInfo;" "id" "Ljava/lang/String;")))))
(java-class "Landroid/content/pm/Signature;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/pm/Signature.java")
  (:field "bytes" "[B" (:private :final))
  (:method "<init>" "([B)V" (signature) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "bytes" "[B"
      (dex-check-cast "[B" (dex-invoke-virtual signature "[B" "clone" "()Ljava/lang/Object;"))))
  (:method "<init>" "(Ljava/lang/String;)V" (text) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "bytes" "[B"
      (dex-invoke-virtual text "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
        (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "US_ASCII" "Ljava/nio/charset/Charset;"))))
  (:method "toByteArray" "()[B" () (:public)
    (java-return (dex-check-cast "[B" (dex-invoke-virtual (java-field "bytes" "[B") "[B" "clone"
                                        "()Ljava/lang/Object;"))))
  (:method "toChars" "()[C" () (:public)
    (let ((c (dex-new-array "[C" (dex-mul-int (dex-array-length (java-field "bytes" "[B")) 2))))
      (let ((h (dex-const-string "0123456789abcdef")))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length (java-field "bytes" "[B"))) (setq i (dex-add-int i 1)))
            (let* ((%array-3 c) (%index-4 (dex-mul-int 2 i)))
              (dex-aput-char %array-3 %index-4
                (dex-invoke-virtual h "Ljava/lang/String;" "charAt" "(I)C"
                  (dex-and-int (dex-shr-int (dex-aget-byte (java-field "bytes" "[B") i) 4) 15))))
            (let* ((%array-5 c) (%index-6 (dex-add-int (dex-mul-int 2 i) 1)))
              (dex-aput-char %array-5 %index-6
                (dex-invoke-virtual h "Ljava/lang/String;" "charAt" "(I)C"
                  (dex-and-int (dex-aget-byte (java-field "bytes" "[B") i) 15))))))
        (java-return c))))
  (:method "toCharsString" "()Ljava/lang/String;" () (:public)
    (java-return (java-new "Ljava/lang/String;" "([C)V" (dex-invoke-virtual this :self "toChars" "()[C"))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((s 0))
      (block method
        (java-return (b2i (and
                            (java-instance s :self o)
                            (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals" "([B[B)Z"
                                          (dex-iget-object s :self "bytes" "[B") (java-field "bytes" "[B")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Arrays;" "hashCode" "([B)I" (java-field "bytes" "[B"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest f) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeByteArray" "([B)V" (java-field "bytes" "[B"))))
(java-class "Landroid/content/pm/SigningInfo;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/content/pm/SigningInfo.java")
  (:field "signers" "[Landroid/content/pm/Signature;" (:private :final))
  (:method "<init>" "([Landroid/content/pm/Signature;)V" (signers) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "signers" "[Landroid/content/pm/Signature;" signers))
  (:method "hasMultipleSigners" "()Z" () (:public) (java-return 0))
  (:method "hasPastSigningCertificates" "()Z" () (:public) (java-return 0))
  (:method "getSigningCertificateHistory" "()[Landroid/content/pm/Signature;" () (:public)
    (java-return (java-field "signers" "[Landroid/content/pm/Signature;")))
  (:method "getApkContentsSigners" "()[Landroid/content/pm/Signature;" () (:public)
    (java-return (java-field "signers" "[Landroid/content/pm/Signature;"))))
(java-class "Landroid/content/res/AssetFileDescriptor;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/io/Closeable;") :access (:public)
    :source "android/content/res/AssetFileDescriptor.java")
  (:field "UNKNOWN_LENGTH" "J" (:public :static :final) -1)
  (:field "fd" "Landroid/os/ParcelFileDescriptor;" (:private :final))
  (:field "start" "J" (:private :final))
  (:field "length" "J" (:private :final))
  (:method "<init>" "(Landroid/os/ParcelFileDescriptor;JJ)V" (fd start-offset length) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "fd" "Landroid/os/ParcelFileDescriptor;" fd)
    (java-set-field "start" "J" start-offset)
    (java-set-field "length" "J" length))
  (:method "getParcelFileDescriptor" "()Landroid/os/ParcelFileDescriptor;" () (:public)
    (java-return (java-field "fd" "Landroid/os/ParcelFileDescriptor;")))
  (:method "getFileDescriptor" "()Ljava/io/FileDescriptor;" () (:public)
    (java-return (dex-invoke-virtual (java-field "fd" "Landroid/os/ParcelFileDescriptor;")
                   "Landroid/os/ParcelFileDescriptor;" "getFileDescriptor" "()Ljava/io/FileDescriptor;")))
  (:method "getStartOffset" "()J" () (:public) (java-return (java-field "start" "J")))
  (:method "getLength" "()J" () (:public)
    (java-return (if (dex-if-gez (dex-cmp-long (java-field "length" "J") (dex-int-to-long 0)))
                   (java-field "length" "J")
                   (dex-invoke-virtual (java-field "fd" "Landroid/os/ParcelFileDescriptor;")
                     "Landroid/os/ParcelFileDescriptor;" "getStatSize" "()J"))))
  (:method "getDeclaredLength" "()J" () (:public) (java-return (java-field "length" "J")))
  (:method "close" "()V" () (:public)
    (dex-invoke-virtual (java-field "fd" "Landroid/os/ParcelFileDescriptor;")
      "Landroid/os/ParcelFileDescriptor;" "close" "()V"))
  (:method "createInputStream" "()Ljava/io/FileInputStream;" () (:public)
    (let ((in (java-new "Landroid/os/ParcelFileDescriptor$AutoCloseInputStream;"
                "(Landroid/os/ParcelFileDescriptor;)V" (java-field "fd" "Landroid/os/ParcelFileDescriptor;"))))
      (dex-invoke-virtual
        (dex-invoke-virtual in "Landroid/os/ParcelFileDescriptor$AutoCloseInputStream;" "getChannel"
          "()Ljava/nio/channels/FileChannel;") "Ljava/nio/channels/FileChannel;" "position"
        "(J)Ljava/nio/channels/FileChannel;" (java-field "start" "J"))
      (java-return in)))
  (:method "createOutputStream" "()Ljava/io/FileOutputStream;" () (:public)
    (java-return (java-new "Landroid/os/ParcelFileDescriptor$AutoCloseOutputStream;"
                   "(Landroid/os/ParcelFileDescriptor;)V"
                   (java-field "fd" "Landroid/os/ParcelFileDescriptor;")))))
(java-class "Landroid/content/res/AssetManager;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/AutoCloseable;") :access (:public :final)
    :source "android/content/res/AssetManager.java")
  (:field "ACCESS_UNKNOWN" "I" (:public :static :final) 0)
  (:field "ACCESS_RANDOM" "I" (:public :static :final) 1)
  (:field "ACCESS_STREAMING" "I" (:public :static :final) 2)
  (:field "ACCESS_BUFFER" "I" (:public :static :final) 3)
  (:field "handle" "J" (:private))
  (:field "FRAMEWORK_THEME" "[I" (:private :static :final))
  (:field "FRAMEWORK_COLORS" "[I" (:private :static :final))
  (:field "FRAMEWORK_COLOR_NAMES" "[Ljava/lang/String;" (:private :static :final))
  (:field "FRAMEWORK_INTEGERS" "[I" (:private :static :final))
  (:field "FRAMEWORK_INTEGER_NAMES" "[Ljava/lang/String;" (:private :static :final))
  (:field "FRAMEWORK_NAMED" "[I" (:private :static :final))
  (:field "FRAMEWORK_NAMES" "[Ljava/lang/String;" (:private :static :final))
  (:field "FRAMEWORK_STRING_IDS" "[I" (:private :static :final))
  (:field "FRAMEWORK_STRINGS" "[Ljava/lang/String;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handle" "J" (dex-invoke-static :self "nativeCreate" "()J")))
  (:method "forApk" "()Landroid/content/res/AssetManager;" () (:public :static)
    (let ((a (java-new :self "()V")))
      (let ((apks (dex-add-int 1 (dex-array-length (dex-invoke-static "Lsnx/android/Apk;" "splitPaths"
                                                     "()[Ljava/lang/String;")))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i apks) (setq i (dex-add-int i 1)))
            (let ((table (dex-invoke-static "Lsnx/android/Apk;" "readFrom" "(ILjava/lang/String;)[B" i
                           (dex-const-string "resources.arsc"))))
              (when (dex-if-nez table)
                (let ((%monitor-3 a))
                  (dex-monitor-enter %monitor-3)
                  (unwind-protect
                    (dex-invoke-static :self "nativeAddTable" "(J[B)I" (dex-iget-wide a :self "handle" "J")
                      table)
                    (dex-monitor-exit %monitor-3)))))))
        (java-return a))))
  (:method "handle" "()J" () (:synchronized) (java-return (java-field "handle" "J")))
  (:method "setConfiguration" "(Landroid/content/res/Configuration;Landroid/util/DisplayMetrics;)V" (c m)
      (:public :synchronized)
    (let ((l (dex-invoke-virtual
               (dex-invoke-virtual c "Landroid/content/res/Configuration;" "getLocales"
                 "()Landroid/os/LocaleList;") "Landroid/os/LocaleList;" "get" "(I)Ljava/util/Locale;" 0)))
      (dex-invoke-static :self "nativeSetConfiguration" "(JLjava/lang/String;Ljava/lang/String;IIIIIIIIIII)V"
        (java-field "handle" "J")
        (if (dex-if-nez l) (dex-invoke-virtual l "Ljava/util/Locale;" "getLanguage" "()Ljava/lang/String;") 0)
        (if (dex-if-nez l) (dex-invoke-virtual l "Ljava/util/Locale;" "getCountry" "()Ljava/lang/String;") 0)
        (if (dex-if-nez (dex-iget c "Landroid/content/res/Configuration;" "densityDpi" "I"))
          (dex-iget c "Landroid/content/res/Configuration;" "densityDpi" "I")
          (dex-iget m "Landroid/util/DisplayMetrics;" "densityDpi" "I"))
        (dex-sget "Landroid/os/Build$VERSION;" "SDK_INT" "I")
        (dex-iget c "Landroid/content/res/Configuration;" "orientation" "I")
        (dex-iget c "Landroid/content/res/Configuration;" "uiMode" "I")
        (dex-iget c "Landroid/content/res/Configuration;" "screenWidthDp" "I")
        (dex-iget c "Landroid/content/res/Configuration;" "screenHeightDp" "I")
        (dex-iget c "Landroid/content/res/Configuration;" "smallestScreenWidthDp" "I")
        (dex-and-int (dex-iget c "Landroid/content/res/Configuration;" "screenLayout" "I") 255)
        (dex-iget c "Landroid/content/res/Configuration;" "touchscreen" "I")
        (dex-iget c "Landroid/content/res/Configuration;" "keyboard" "I")
        (dex-iget c "Landroid/content/res/Configuration;" "navigation" "I"))))
  (:method "getResourceValue" "(ILandroid/util/TypedValue;Z)Z" (resid out resolve) (:synchronized)
    (when (dex-if-gez (dex-invoke-static :self "nativeGetResourceValue" "(JILandroid/util/TypedValue;Z)I"
                        (java-field "handle" "J") resid out resolve))
      (java-return 1))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length (dex-sget-object :self "FRAMEWORK_STRING_IDS" "[I")))
                  (setq i (dex-add-int i 1)))
        (when (dex-if-eq (dex-aget (dex-sget-object :self "FRAMEWORK_STRING_IDS" "[I") i) resid)
          (progn
            (dex-iput out "Landroid/util/TypedValue;" "type" "I"
              (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
            (dex-iput out "Landroid/util/TypedValue;" "data" "I" 0)
            (dex-iput out "Landroid/util/TypedValue;" "resourceId" "I" resid)
            (dex-iput out "Landroid/util/TypedValue;" "assetCookie" "I" 0)
            (dex-iput-object out "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;"
              (dex-aget-object (dex-sget-object :self "FRAMEWORK_STRINGS" "[Ljava/lang/String;") i))
            (java-return 1)))))
    (let* ((i-2 0))
      (java-loop ((dex-if-lt i-2 (dex-array-length (dex-sget-object :self "FRAMEWORK_INTEGERS" "[I")))
                  (setq i-2 (dex-add-int i-2 2)))
        (when (dex-if-eq (dex-aget (dex-sget-object :self "FRAMEWORK_INTEGERS" "[I") i-2) resid)
          (progn
            (dex-iput out "Landroid/util/TypedValue;" "type" "I"
              (dex-sget "Landroid/util/TypedValue;" "TYPE_INT_DEC" "I"))
            (dex-iput out "Landroid/util/TypedValue;" "data" "I"
              (dex-aget (dex-sget-object :self "FRAMEWORK_INTEGERS" "[I") (dex-add-int i-2 1)))
            (dex-iput out "Landroid/util/TypedValue;" "resourceId" "I" resid)
            (dex-iput out "Landroid/util/TypedValue;" "assetCookie" "I" 0)
            (dex-iput-object out "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;" 0)
            (java-return 1)))))
    (let* ((i-3 0))
      (java-loop ((dex-if-lt i-3 (dex-array-length (dex-sget-object :self "FRAMEWORK_COLORS" "[I")))
                  (setq i-3 (dex-add-int i-3 2)))
        (when (dex-if-eq (dex-aget (dex-sget-object :self "FRAMEWORK_COLORS" "[I") i-3) resid)
          (progn
            (dex-iput out "Landroid/util/TypedValue;" "type" "I"
              (dex-sget "Landroid/util/TypedValue;" "TYPE_INT_COLOR_ARGB8" "I"))
            (dex-iput out "Landroid/util/TypedValue;" "data" "I"
              (dex-aget (dex-sget-object :self "FRAMEWORK_COLORS" "[I") (dex-add-int i-3 1)))
            (dex-iput out "Landroid/util/TypedValue;" "resourceId" "I" resid)
            (dex-iput out "Landroid/util/TypedValue;" "assetCookie" "I" 0)
            (dex-iput-object out "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;" 0)
            (java-return 1)))))
    (java-return 0))
  (:method "getPooledString" "(II)Ljava/lang/String;" (cookie index) (:synchronized)
    (java-return (dex-invoke-static :self "nativeGetPooledString" "(JII)Ljava/lang/String;"
                   (java-field "handle" "J") cookie index)))
  (:method "getBag" "(I)[I" (resid) (:synchronized)
    (java-return (dex-invoke-static :self "nativeGetBag" "(JI)[I" (java-field "handle" "J") resid)))
  (:method "getResourceName" "(I)Ljava/lang/String;" (resid) (:synchronized)
    (let ((name (dex-invoke-static :self "nativeGetResourceName" "(JI)Ljava/lang/String;"
                  (java-field "handle" "J") resid)))
      (let* ((i 0))
        (java-loop ((and
                      (dex-if-eqz name)
                      (dex-if-lt i (dex-array-length (dex-sget-object :self "FRAMEWORK_NAMED" "[I"))))
                    (setq i (dex-add-int i 1)))
          (when (dex-if-eq (dex-aget (dex-sget-object :self "FRAMEWORK_NAMED" "[I") i) resid)
            (setq name (dex-aget-object (dex-sget-object :self "FRAMEWORK_NAMES" "[Ljava/lang/String;") i)))))
      (let ((strings (java-array "[Ljava/lang/String;" (dex-const-string "cancel") (dex-const-string "copy")
                       (dex-const-string "cut") (dex-const-string "no") (dex-const-string "ok")
                       (dex-const-string "paste") (dex-const-string "selectAll")
                       (dex-const-string "unknownName") (dex-const-string "untitled") (dex-const-string "yes"))))
        (let* ((i-2 0))
          (java-loop ((and
                        (dex-if-eqz name)
                        (dex-if-lt i-2 (dex-array-length (dex-sget-object :self "FRAMEWORK_STRING_IDS" "[I"))))
                      (setq i-2 (dex-add-int i-2 1)))
            (when (dex-if-eq (dex-aget (dex-sget-object :self "FRAMEWORK_STRING_IDS" "[I") i-2) resid)
              (setq name (java-string "android:string/" ("Ljava/lang/String;" (dex-aget-object strings i-2)))))))
        (let* ((i-3 0))
          (java-loop ((and
                        (dex-if-eqz name)
                        (dex-if-lt i-3 (dex-array-length (dex-sget-object :self "FRAMEWORK_INTEGERS" "[I"))))
                      (setq i-3 (dex-add-int i-3 2)))
            (when (dex-if-eq (dex-aget (dex-sget-object :self "FRAMEWORK_INTEGERS" "[I") i-3) resid)
              (setq name (java-string "android:integer/"
                           ("Ljava/lang/String;" (dex-aget-object
                                                   (dex-sget-object :self "FRAMEWORK_INTEGER_NAMES"
                                                     "[Ljava/lang/String;") (dex-div-int i-3 2))))))))
        (let* ((i-4 0))
          (java-loop ((and
                        (dex-if-eqz name)
                        (dex-if-lt i-4 (dex-array-length (dex-sget-object :self "FRAMEWORK_COLORS" "[I"))))
                      (setq i-4 (dex-add-int i-4 2)))
            (when (dex-if-eq (dex-aget (dex-sget-object :self "FRAMEWORK_COLORS" "[I") i-4) resid)
              (setq name (java-string "android:color/"
                           ("Ljava/lang/String;" (dex-aget-object
                                                   (dex-sget-object :self "FRAMEWORK_COLOR_NAMES"
                                                     "[Ljava/lang/String;") (dex-div-int i-4 2))))))))
        (java-return name))))
  (:method "getResourceIdentifier" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I" (name type pkg)
      (:synchronized)
    (java-return (dex-invoke-static :self "nativeGetResourceIdentifier"
                   "(JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)I" (java-field "handle" "J") name
                   type pkg)))
  (:method "createTheme" "()J" () (:synchronized)
    (java-return (dex-invoke-static :self "nativeThemeCreate" "(J)J" (java-field "handle" "J"))))
  (:method "destroyTheme" "(J)V" (theme) ()
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-static :self "nativeThemeDestroy" "(J)V" theme)
        (dex-monitor-exit %monitor-1))))
  (:method "applyStyle" "(JIZ)V" (theme resid force) (:synchronized)
    (dex-invoke-static :self "nativeThemeApplyStyle" "(JIZ)V" theme resid force))
  (:method "copyTheme" "(JJ)V" (dst src) (:synchronized)
    (dex-invoke-static :self "nativeThemeCopy" "(JJ)V" dst src))
  (:method "clearTheme" "(J)V" (theme) (:synchronized)
    (dex-invoke-static :self "nativeThemeClear" "(J)V" theme))
  (:method "getThemeValue" "(JILandroid/util/TypedValue;Z)Z" (theme attr out resolve) (:synchronized)
    (when (dex-if-gez (dex-invoke-static :self "nativeThemeGetAttributeValue"
                        "(JILandroid/util/TypedValue;Z)I" theme attr out resolve))
      (java-return 1))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length (dex-sget-object :self "FRAMEWORK_THEME" "[I")))
                  (setq i (dex-add-int i 2)))
        (when (dex-if-eq (dex-aget (dex-sget-object :self "FRAMEWORK_THEME" "[I") i) attr)
          (progn
            (dex-iput out "Landroid/util/TypedValue;" "type" "I"
              (dex-sget "Landroid/util/TypedValue;" "TYPE_REFERENCE" "I"))
            (dex-iput out "Landroid/util/TypedValue;" "data" "I"
              (dex-aget (dex-sget-object :self "FRAMEWORK_THEME" "[I") (dex-add-int i 1)))
            (dex-iput out "Landroid/util/TypedValue;" "resourceId" "I"
              (dex-aget (dex-sget-object :self "FRAMEWORK_THEME" "[I") (dex-add-int i 1)))
            (dex-iput out "Landroid/util/TypedValue;" "assetCookie" "I" 0)
            (dex-iput-object out "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;" 0)
            (java-return 1)))))
    (java-return 0))
  (:method "getThemeStyles" "(J)[I" (theme) (:synchronized)
    (java-return (dex-invoke-static :self "nativeThemeGetStyles" "(J)[I" theme)))
  (:method "applyStyle" "(JLandroid/content/res/XmlBlock$Parser;II[I[I[I)V"
      (theme xml def-style-attr def-style-res attrs values indices) (:synchronized)
    (dex-invoke-static :self "nativeApplyStyle" "(JJII[I[I[I)V" theme
      (if (dex-if-nez xml)
        (dex-invoke-virtual xml "Landroid/content/res/XmlBlock$Parser;" "state" "()J")
        (dex-int-to-long 0)) def-style-attr def-style-res attrs values indices))
  (:method "resolveAttrs" "(JII[I[I[I[I)Z" (theme def-style-attr def-style-res in-values attrs values indices)
      (:synchronized)
    (java-return (dex-invoke-static :self "nativeResolveAttrs" "(JII[I[I[I[I)Z" theme def-style-attr
                   def-style-res in-values attrs values indices)))
  (:method "retrieveAttributes" "(Landroid/content/res/XmlBlock$Parser;[I[I[I)Z" (xml attrs values indices)
      (:synchronized)
    (java-return (dex-invoke-static :self "nativeRetrieveAttributes" "(JJ[I[I[I)Z" (java-field "handle" "J")
                   (if (dex-if-nez xml)
                     (dex-invoke-virtual xml "Landroid/content/res/XmlBlock$Parser;" "state" "()J")
                     (dex-int-to-long 0)) attrs values indices)))
  (:method "open" "(Ljava/lang/String;)Ljava/io/InputStream;" (file-name) (:public)
    (java-return (dex-invoke-virtual this :self "open" "(Ljava/lang/String;I)Ljava/io/InputStream;" file-name
                   (dex-sget :self "ACCESS_STREAMING" "I"))))
  (:method "open" "(Ljava/lang/String;I)Ljava/io/InputStream;" (file-name access-mode) (:public)
    (let ((data (dex-invoke-static "Lsnx/android/Apk;" "read" "(Ljava/lang/String;)[B"
                  (java-string "assets/" ("Ljava/lang/String;" file-name)))))
      (when (dex-if-eqz data)
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V" file-name)))
      (java-return (java-new "Ljava/io/ByteArrayInputStream;" "([B)V" data))))
  (:method "openNonAsset" "(Ljava/lang/String;)Ljava/io/InputStream;" (file-name) (:public)
    (let ((data (dex-invoke-static "Lsnx/android/Apk;" "read" "(Ljava/lang/String;)[B" file-name)))
      (when (dex-if-eqz data)
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V" file-name)))
      (java-return (java-new "Ljava/io/ByteArrayInputStream;" "([B)V" data))))
  (:method "openFd" "(Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;" (file-name) (:public)
    (java-return (dex-invoke-static :self "fdOf"
                   "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;"
                   (java-string "assets/" ("Ljava/lang/String;" file-name))
                   (java-string "apk-assets/" ("Ljava/lang/String;" file-name)))))
  (:method "openNonAssetFd" "(Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;" (file-name)
      (:public)
    (java-return (dex-invoke-static :self "fdOf"
                   "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;" file-name
                   (java-string "apk-files/" ("Ljava/lang/String;" file-name)))))
  (:method "fdOf" "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;"
      (member copy) (:private :static)
    (let ((data (dex-invoke-static "Lsnx/android/Apk;" "read" "(Ljava/lang/String;)[B" member)))
      (when (dex-if-eqz data)
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V" member)))
      (when (not (dex-if-nez (dex-invoke-static "Lsnx/android/Apk;" "stored" "(Ljava/lang/String;)Z" member)))
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                     (dex-const-string
                       "This file can not be opened as a file descriptor; it is probably compressed"))))
      (let ((file (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                    (dex-invoke-static "Lsnx/android/Main;" "dataRoot" "()Ljava/io/File;") copy)))
        (when (or
                (not (dex-if-nez (dex-invoke-virtual file "Ljava/io/File;" "isFile" "()Z")))
                (dex-if-nez (dex-cmp-long (dex-invoke-virtual file "Ljava/io/File;" "length" "()J")
                              (dex-int-to-long (dex-array-length data)))))
          (progn
            (dex-invoke-virtual (dex-invoke-virtual file "Ljava/io/File;" "getParentFile" "()Ljava/io/File;")
              "Ljava/io/File;" "mkdirs" "()Z")
            (dex-invoke-static "Ljava/nio/file/Files;" "write"
              "(Ljava/nio/file/Path;[B[Ljava/nio/file/OpenOption;)Ljava/nio/file/Path;"
              (dex-invoke-virtual file "Ljava/io/File;" "toPath" "()Ljava/nio/file/Path;") data
              (java-array "[Ljava/nio/file/OpenOption;"))))
        (java-return (java-new "Landroid/content/res/AssetFileDescriptor;"
                       "(Landroid/os/ParcelFileDescriptor;JJ)V"
                       (dex-invoke-static "Landroid/os/ParcelFileDescriptor;" "open"
                         "(Ljava/io/File;I)Landroid/os/ParcelFileDescriptor;" file
                         (dex-sget "Landroid/os/ParcelFileDescriptor;" "MODE_READ_ONLY" "I"))
                       (dex-int-to-long 0) (dex-int-to-long (dex-array-length data)))))))
  (:method "list" "(Ljava/lang/String;)[Ljava/lang/String;" (path) (:public)
    (let ((prefix (java-string "assets/" ("Ljava/lang/String;" (if (dex-if-nez (dex-invoke-virtual path
                                                                                 "Ljava/lang/String;"
                                                                                 "isEmpty" "()Z"))
                                                                 (dex-const-string "")
                                                                 (java-string ("Ljava/lang/String;" path) "/"))))))
      (let ((names (java-new "Ljava/util/TreeSet;" "()V")))
        (java-for-each (n "[Ljava/lang/String;" (dex-invoke-static "Lsnx/android/Apk;" "list"
                                                  "()[Ljava/lang/String;"))
          (when (not (dex-if-nez (dex-invoke-virtual n "Ljava/lang/String;" "startsWith"
                                   "(Ljava/lang/String;)Z" prefix)))
            (return-from continue))
          (let ((rest (dex-invoke-virtual n "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                        (dex-invoke-virtual prefix "Ljava/lang/String;" "length" "()I"))))
            (let ((slash (dex-invoke-virtual rest "Ljava/lang/String;" "indexOf" "(I)I" 47)))
              (dex-invoke-virtual names "Ljava/util/TreeSet;" "add" "(Ljava/lang/Object;)Z"
                (if (dex-if-ltz slash)
                  rest
                  (dex-invoke-virtual rest "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0 slash))))))
        (java-return (dex-check-cast "[Ljava/lang/String;"
                       (dex-invoke-virtual names "Ljava/util/TreeSet;" "toArray"
                         "([Ljava/lang/Object;)[Ljava/lang/Object;" (dex-new-array "[Ljava/lang/String;" 0)))))))
  (:method "openXmlResourceParser" "(Ljava/lang/String;)Landroid/content/res/XmlResourceParser;" (file-name)
      (:public)
    (java-return (dex-invoke-virtual this :self "openXmlResourceParser"
                   "(ILjava/lang/String;)Landroid/content/res/XmlResourceParser;" 1 file-name)))
  (:method "openXmlResourceParser" "(ILjava/lang/String;)Landroid/content/res/XmlResourceParser;"
      (cookie file-name) (:public)
    (let ((data (dex-invoke-static "Lsnx/android/Apk;" "read" "(Ljava/lang/String;)[B" file-name)))
      (when (dex-if-eqz data)
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V" file-name)))
      (java-return (dex-invoke-virtual (java-new "Landroid/content/res/XmlBlock;" "([B)V" data)
                     "Landroid/content/res/XmlBlock;" "newParser" "()Landroid/content/res/XmlResourceParser;"))))
  (:method "getLocales" "()[Ljava/lang/String;" () (:public)
    (java-return (java-array "[Ljava/lang/String;"
                   (dex-invoke-virtual
                     (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;")
                     "Ljava/util/Locale;" "toLanguageTag" "()Ljava/lang/String;"))))
  (:method "close" "()V" () (:public :synchronized)
    (when (dex-if-nez (dex-cmp-long (java-field "handle" "J") (dex-int-to-long 0)))
      (dex-invoke-static :self "nativeDestroy" "(J)V" (java-field "handle" "J")))
    (java-set-field "handle" "J" (dex-int-to-long 0)))
  (:todo "nativeCreate" "()J" () (:private :static :native))
  (:todo "nativeDestroy" "(J)V" (h) (:private :static :native))
  (:todo "nativeAddTable" "(J[B)I" (h table) (:private :static :native))
  (:todo "nativeSetConfiguration" "(JLjava/lang/String;Ljava/lang/String;IIIIIIIIIII)V"
    (h language country density sdk orientation ui-mode width-dp height-dp smallest-dp screen-layout
      touchscreen keyboard navigation) (:private :static :native))
  (:todo "nativeGetResourceValue" "(JILandroid/util/TypedValue;Z)I" (h resid out resolve)
    (:private :static :native))
  (:todo "nativeGetPooledString" "(JII)Ljava/lang/String;" (h cookie index) (:private :static :native))
  (:todo "nativeGetBag" "(JI)[I" (h resid) (:private :static :native))
  (:todo "nativeGetResourceName" "(JI)Ljava/lang/String;" (h resid) (:private :static :native))
  (:todo "nativeGetResourceIdentifier" "(JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)I"
    (h name type pkg) (:private :static :native))
  (:todo "nativeThemeCreate" "(J)J" (h) (:private :static :native))
  (:todo "nativeThemeDestroy" "(J)V" (theme) (:private :static :native))
  (:todo "nativeThemeApplyStyle" "(JIZ)V" (theme resid force) (:private :static :native))
  (:todo "nativeThemeCopy" "(JJ)V" (dst src) (:private :static :native))
  (:todo "nativeThemeClear" "(J)V" (theme) (:private :static :native))
  (:todo "nativeThemeGetAttributeValue" "(JILandroid/util/TypedValue;Z)I" (theme attr out resolve)
    (:private :static :native))
  (:todo "nativeThemeGetStyles" "(J)[I" (theme) (:private :static :native))
  (:todo "nativeApplyStyle" "(JJII[I[I[I)V" (theme xml def-style-attr def-style-res attrs values indices)
    (:private :static :native))
  (:todo "nativeResolveAttrs" "(JII[I[I[I[I)Z"
    (theme def-style-attr def-style-res in-values attrs values indices) (:private :static :native))
  (:todo "nativeRetrieveAttributes" "(JJ[I[I[I)Z" (h xml attrs values indices) (:private :static :native))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "FRAMEWORK_THEME" "[I" (java-array "[I" 16843529 33488897))
    (dex-sput-object :self "FRAMEWORK_COLORS" "[I"
      (java-array "[I" 17170432 -5592406 17170443 -1 17170444 -16777216 17170445 0 17170446 -16777216 17170447
        -1))
    (dex-sput-object :self "FRAMEWORK_COLOR_NAMES" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "darker_gray") (dex-const-string "white")
        (dex-const-string "black") (dex-const-string "transparent") (dex-const-string "background_dark")
        (dex-const-string "background_light")))
    (dex-sput-object :self "FRAMEWORK_INTEGERS" "[I" (java-array "[I" 17694720 200 17694721 400 17694722 500))
    (dex-sput-object :self "FRAMEWORK_INTEGER_NAMES" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "config_shortAnimTime")
        (dex-const-string "config_mediumAnimTime") (dex-const-string "config_longAnimTime")))
    (dex-sput-object :self "FRAMEWORK_NAMED" "[I" (java-array "[I" 33488897))
    (dex-sput-object :self "FRAMEWORK_NAMES" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "android:style/Theme.Dialog.Alert")))
    (dex-sput-object :self "FRAMEWORK_STRING_IDS" "[I"
      (java-array "[I" 17039360 17039361 17039363 17039369 17039370 17039371 17039373 17039374 17039375
        17039379))
    (dex-sput-object :self "FRAMEWORK_STRINGS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "Cancel") (dex-const-string "Copy")
        (dex-const-string "Cut") (dex-const-string "No") (dex-const-string "OK") (dex-const-string "Paste")
        (dex-const-string "Select all") (dex-const-string "Unknown") (dex-const-string "<Untitled>")
        (dex-const-string "Yes")))))
(java-class "Landroid/content/res/ColorStateList;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/content/res/ColorStateList.java")
  (:field "EMPTY" "[[I" (:private :static :final))
  (:field "stateSpecs" "[[I" (:private))
  (:field "colors" "[I" (:private))
  (:field "defaultColor" "I" (:private))
  (:method "<init>" "([[I[I)V" (states colors) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "stateSpecs" "[[I" states)
    (java-set-field "colors" "[I" colors)
    (java-set-field "defaultColor" "I" (if (dex-if-gtz (dex-array-length colors)) (dex-aget colors 0) 0))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length states)) (setq i (dex-add-int i 1)))
        (when (dex-if-eqz (dex-array-length (dex-aget-object states i)))
          (progn (java-set-field "defaultColor" "I" (dex-aget colors i)) (return-from break))))))
  (:method "valueOf" "(I)Landroid/content/res/ColorStateList;" (color) (:public :static)
    (java-return (java-new :self "([[I[I)V" (dex-sget-object :self "EMPTY" "[[I") (java-array "[I" color))))
  (:method "createFromXml"
      "(Landroid/content/res/Resources;Lorg/xmlpull/v1/XmlPullParser;Landroid/content/res/Resources$Theme;)Landroid/content/res/ColorStateList;"
      (r parser theme) (:public :static)
    (let ((type 0))
      (java-loop ((and
                    (dex-if-ne
                      (setq type (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;" "next" "()I"))
                      (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                    (dex-if-ne type (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I")))))
      (when (dex-if-ne type (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
        (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                     (dex-const-string "No start tag found"))))
      (when (not (dex-if-nez (dex-invoke-virtual
                               (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;" "getName"
                                 "()Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                               (dex-const-string "selector"))))
        (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                     (java-string
                       ("Ljava/lang/String;" (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;"
                                               "getPositionDescription" "()Ljava/lang/String;"))
                       ": invalid color state list tag "
                       ("Ljava/lang/String;" (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;"
                                               "getName" "()Ljava/lang/String;"))))))
      (let ((states (java-new "Ljava/util/ArrayList;" "()V")))
        (let ((colors (java-new "Ljava/util/ArrayList;" "()V")))
          (let ((depth (dex-add-int
                         (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;" "getDepth" "()I") 1)))
            (java-loop ((and
                          (dex-if-ne
                            (setq type (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;" "next"
                                         "()I")) (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I"))
                          (or
                            (dex-if-ge
                              (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;" "getDepth" "()I")
                              depth)
                            (dex-if-ne type (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I")))))
              (when (or
                      (or
                        (dex-if-ne type (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                        (dex-if-gt
                          (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;" "getDepth" "()I")
                          depth))
                      (not (dex-if-nez (dex-invoke-virtual
                                         (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;"
                                           "getName" "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                         "(Ljava/lang/Object;)Z" (dex-const-string "item")))))
                (return-from continue))
              (let ((attrs (dex-check-cast "Landroid/util/AttributeSet;" parser)))
                (let ((color -65536))
                  (let ((alpha (dex-int-to-float 1)))
                    (let ((spec (java-new "Ljava/util/ArrayList;" "()V")))
                      (let* ((i 0))
                        (java-loop ((dex-if-lt i (dex-invoke-interface attrs "Landroid/util/AttributeSet;"
                                                   "getAttributeCount" "()I"))
                                    (setq i (dex-add-int i 1)))
                          (let ((name (dex-invoke-interface attrs "Landroid/util/AttributeSet;"
                                        "getAttributeNameResource" "(I)I" i)))
                            (let ((p (dex-check-cast "Landroid/content/res/XmlBlock$Parser;" parser)))
                              (if (dex-if-eq name 16843173)
                                (setq color (dex-invoke-static :self "resolveColor"
                                              "(Landroid/content/res/Resources;Landroid/content/res/Resources$Theme;II)I"
                                              r theme
                                              (dex-invoke-virtual p "Landroid/content/res/XmlBlock$Parser;"
                                                "getAttributeDataType" "(I)I" i)
                                              (dex-invoke-virtual p "Landroid/content/res/XmlBlock$Parser;"
                                                "getAttributeData" "(I)I" i)))
                                (if (dex-if-eq name 16843551)
                                  (setq alpha (dex-invoke-interface attrs "Landroid/util/AttributeSet;"
                                                "getAttributeFloatValue" "(IF)F" i (dex-int-to-float 1)))
                                  (when (and
                                          (dex-if-nez name)
                                          (dex-if-nez (dex-invoke-virtual
                                                        (dex-invoke-static "Ljava/lang/String;" "valueOf"
                                                          "(Ljava/lang/Object;)Ljava/lang/String;"
                                                          (dex-invoke-interface attrs
                                                            "Landroid/util/AttributeSet;" "getAttributeName"
                                                            "(I)Ljava/lang/String;" i)) "Ljava/lang/String;"
                                                        "startsWith" "(Ljava/lang/String;)Z"
                                                        (dex-const-string "state_"))))
                                    (dex-invoke-virtual spec "Ljava/util/ArrayList;" "add"
                                      "(Ljava/lang/Object;)Z"
                                      (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                        "(I)Ljava/lang/Integer;"
                                        (if (dex-if-nez (dex-invoke-interface attrs
                                                          "Landroid/util/AttributeSet;"
                                                          "getAttributeBooleanValue" "(IZ)Z" i 0))
                                          name
                                          (dex-neg-int name)))))))))))
                      (let ((a (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                                 (dex-mul-float (dex-int-to-float (dex-and-int (dex-ushr-int color 24) 255))
                                   alpha))))
                        (dex-invoke-virtual colors "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                          (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                            (dex-or-int (dex-and-int color 16777215)
                              (dex-shl-int
                                (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                  (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" 255 a)) 24))))
                        (let ((s (dex-new-array "[I" (dex-invoke-virtual spec "Ljava/util/ArrayList;" "size"
                                                       "()I"))))
                          (let* ((i-2 0))
                            (java-loop ((dex-if-lt i-2 (dex-array-length s)) (setq i-2 (dex-add-int i-2 1)))
                              (let* ((%array-10 s) (%index-11 i-2))
                                (dex-aput %array-10 %index-11
                                  (dex-invoke-virtual
                                    (dex-check-cast "Ljava/lang/Integer;"
                                      (dex-invoke-virtual spec "Ljava/util/ArrayList;" "get"
                                        "(I)Ljava/lang/Object;" i-2)) "Ljava/lang/Integer;" "intValue" "()I")))))
                          (dex-invoke-virtual states "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" s))))))))
            (let ((c (dex-new-array "[I" (dex-invoke-virtual colors "Ljava/util/ArrayList;" "size" "()I"))))
              (let* ((i-3 0))
                (java-loop ((dex-if-lt i-3 (dex-array-length c)) (setq i-3 (dex-add-int i-3 1)))
                  (let* ((%array-15 c) (%index-16 i-3))
                    (dex-aput %array-15 %index-16
                      (dex-invoke-virtual
                        (dex-check-cast "Ljava/lang/Integer;"
                          (dex-invoke-virtual colors "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i-3))
                        "Ljava/lang/Integer;" "intValue" "()I")))))
              (java-return (java-new :self "([[I[I)V"
                             (dex-check-cast "[[I" (dex-invoke-virtual states "Ljava/util/ArrayList;"
                                                     "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                                                     (dex-new-array "[[I" 0))) c))))))))
  (:method "resolveColor" "(Landroid/content/res/Resources;Landroid/content/res/Resources$Theme;II)I"
      (r theme type data) (:private :static)
    (let ((v (java-new "Landroid/util/TypedValue;" "()V")))
      (when (and
              (and
                (dex-if-eq type (dex-sget "Landroid/util/TypedValue;" "TYPE_ATTRIBUTE" "I"))
                (dex-if-nez theme))
              (dex-if-nez (dex-invoke-virtual theme "Landroid/content/res/Resources$Theme;" "resolveAttribute"
                            "(ILandroid/util/TypedValue;Z)Z" data v 1)))
        (progn
          (setq type (dex-iget v "Landroid/util/TypedValue;" "type" "I"))
          (setq data (dex-iget v "Landroid/util/TypedValue;" "data" "I"))))
      (when (dex-if-eq type (dex-sget "Landroid/util/TypedValue;" "TYPE_REFERENCE" "I"))
        (java-return (dex-invoke-virtual r "Landroid/content/res/Resources;" "getColor"
                       "(ILandroid/content/res/Resources$Theme;)I" data theme)))
      (java-return data)))
  (:method "withAlpha" "(I)Landroid/content/res/ColorStateList;" (alpha) (:public)
    (let ((c (dex-check-cast "[I" (dex-invoke-virtual (java-field "colors" "[I") "[I" "clone"
                                    "()Ljava/lang/Object;"))))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-array-length c)) (setq i (dex-add-int i 1)))
          (let* ((%array-3 c) (%index-4 i))
            (dex-aput %array-3 %index-4
              (dex-or-int (dex-and-int (dex-aget c i) 16777215) (dex-shl-int alpha 24))))))
      (java-return (java-new :self "([[I[I)V" (java-field "stateSpecs" "[[I") c))))
  (:method "withLStar" "(F)Landroid/content/res/ColorStateList;" (l-star) (:public) (java-return this))
  (:method "isStateful" "()Z" () (:public)
    (java-return (b2i (and
                        (dex-if-ge (dex-array-length (java-field "stateSpecs" "[[I")) 1)
                        (dex-if-gtz (dex-array-length (dex-aget-object (java-field "stateSpecs" "[[I") 0)))))))
  (:method "isOpaque" "()Z" () (:public)
    (java-for-each (c "[I" (java-field "colors" "[I"))
      (when (dex-if-ne (dex-ushr-int c 24) 255) (java-return 0)))
    (java-return 1))
  (:method "getDefaultColor" "()I" () (:public) (java-return (java-field "defaultColor" "I")))
  (:method "getChangingConfigurations" "()I" () (:public) (java-return 0))
  (:method "getColorForState" "([II)I" (state-set default-color) (:public)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length (java-field "stateSpecs" "[[I"))) (setq i (dex-add-int i 1)))
        (when (dex-if-nez (dex-invoke-static "Landroid/util/StateSet;" "stateSetMatches" "([I[I)Z"
                            (dex-aget-object (java-field "stateSpecs" "[[I") i) state-set))
          (java-return (dex-aget (java-field "colors" "[I") i)))))
    (java-return default-color))
  (:method "getStates" "()[[I" () (:public) (java-return (java-field "stateSpecs" "[[I")))
  (:method "getColors" "()[I" () (:public) (java-return (java-field "colors" "[I")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "ColorStateList{colors="
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/util/Arrays;" "toString"
                                           "([I)Ljava/lang/String;" (java-field "colors" "[I"))) "}")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "EMPTY" "[[I" (java-array "[[I" (dex-new-array "[I" 0)))))
(java-class "Landroid/content/res/Configuration;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Comparable;") :access (:public :final)
    :source "android/content/res/Configuration.java")
  (:field "ORIENTATION_UNDEFINED" "I" (:public :static :final) 0)
  (:field "ORIENTATION_PORTRAIT" "I" (:public :static :final) 1)
  (:field "ORIENTATION_LANDSCAPE" "I" (:public :static :final) 2)
  (:field "UI_MODE_TYPE_MASK" "I" (:public :static :final) 15)
  (:field "UI_MODE_TYPE_UNDEFINED" "I" (:public :static :final) 0)
  (:field "UI_MODE_TYPE_NORMAL" "I" (:public :static :final) 1)
  (:field "UI_MODE_TYPE_DESK" "I" (:public :static :final) 2)
  (:field "UI_MODE_TYPE_CAR" "I" (:public :static :final) 3)
  (:field "UI_MODE_TYPE_TELEVISION" "I" (:public :static :final) 4)
  (:field "UI_MODE_TYPE_APPLIANCE" "I" (:public :static :final) 5)
  (:field "UI_MODE_TYPE_WATCH" "I" (:public :static :final) 6)
  (:field "UI_MODE_TYPE_VR_HEADSET" "I" (:public :static :final) 7)
  (:field "UI_MODE_NIGHT_MASK" "I" (:public :static :final) 48)
  (:field "UI_MODE_NIGHT_UNDEFINED" "I" (:public :static :final) 0)
  (:field "UI_MODE_NIGHT_NO" "I" (:public :static :final) 16)
  (:field "UI_MODE_NIGHT_YES" "I" (:public :static :final) 32)
  (:field "SCREENLAYOUT_SIZE_MASK" "I" (:public :static :final) 15)
  (:field "SCREENLAYOUT_SIZE_UNDEFINED" "I" (:public :static :final) 0)
  (:field "SCREENLAYOUT_SIZE_SMALL" "I" (:public :static :final) 1)
  (:field "SCREENLAYOUT_SIZE_NORMAL" "I" (:public :static :final) 2)
  (:field "SCREENLAYOUT_SIZE_LARGE" "I" (:public :static :final) 3)
  (:field "SCREENLAYOUT_SIZE_XLARGE" "I" (:public :static :final) 4)
  (:field "SCREENLAYOUT_LONG_MASK" "I" (:public :static :final) 48)
  (:field "SCREENLAYOUT_LONG_UNDEFINED" "I" (:public :static :final) 0)
  (:field "SCREENLAYOUT_LONG_NO" "I" (:public :static :final) 16)
  (:field "SCREENLAYOUT_LONG_YES" "I" (:public :static :final) 32)
  (:field "SCREENLAYOUT_LAYOUTDIR_MASK" "I" (:public :static :final) 192)
  (:field "SCREENLAYOUT_LAYOUTDIR_SHIFT" "I" (:public :static :final) 6)
  (:field "SCREENLAYOUT_LAYOUTDIR_UNDEFINED" "I" (:public :static :final) 0)
  (:field "SCREENLAYOUT_LAYOUTDIR_LTR" "I" (:public :static :final) 64)
  (:field "SCREENLAYOUT_LAYOUTDIR_RTL" "I" (:public :static :final) 128)
  (:field "SCREENLAYOUT_ROUND_MASK" "I" (:public :static :final) 768)
  (:field "SCREENLAYOUT_ROUND_NO" "I" (:public :static :final) 256)
  (:field "SCREENLAYOUT_ROUND_YES" "I" (:public :static :final) 512)
  (:field "SCREENLAYOUT_UNDEFINED" "I" (:public :static :final) 0)
  (:field "TOUCHSCREEN_UNDEFINED" "I" (:public :static :final) 0)
  (:field "TOUCHSCREEN_NOTOUCH" "I" (:public :static :final) 1)
  (:field "TOUCHSCREEN_FINGER" "I" (:public :static :final) 3)
  (:field "KEYBOARD_UNDEFINED" "I" (:public :static :final) 0)
  (:field "KEYBOARD_NOKEYS" "I" (:public :static :final) 1)
  (:field "KEYBOARD_QWERTY" "I" (:public :static :final) 2)
  (:field "KEYBOARD_12KEY" "I" (:public :static :final) 3)
  (:field "KEYBOARDHIDDEN_UNDEFINED" "I" (:public :static :final) 0)
  (:field "KEYBOARDHIDDEN_NO" "I" (:public :static :final) 1)
  (:field "KEYBOARDHIDDEN_YES" "I" (:public :static :final) 2)
  (:field "HARDKEYBOARDHIDDEN_UNDEFINED" "I" (:public :static :final) 0)
  (:field "HARDKEYBOARDHIDDEN_NO" "I" (:public :static :final) 1)
  (:field "HARDKEYBOARDHIDDEN_YES" "I" (:public :static :final) 2)
  (:field "NAVIGATION_UNDEFINED" "I" (:public :static :final) 0)
  (:field "NAVIGATION_NONAV" "I" (:public :static :final) 1)
  (:field "NAVIGATION_DPAD" "I" (:public :static :final) 2)
  (:field "NAVIGATION_TRACKBALL" "I" (:public :static :final) 3)
  (:field "NAVIGATION_WHEEL" "I" (:public :static :final) 4)
  (:field "NAVIGATIONHIDDEN_UNDEFINED" "I" (:public :static :final) 0)
  (:field "NAVIGATIONHIDDEN_NO" "I" (:public :static :final) 1)
  (:field "NAVIGATIONHIDDEN_YES" "I" (:public :static :final) 2)
  (:field "COLOR_MODE_UNDEFINED" "I" (:public :static :final) 0)
  (:field "SCREEN_WIDTH_DP_UNDEFINED" "I" (:public :static :final) 0)
  (:field "SCREEN_HEIGHT_DP_UNDEFINED" "I" (:public :static :final) 0)
  (:field "SMALLEST_SCREEN_WIDTH_DP_UNDEFINED" "I" (:public :static :final) 0)
  (:field "DENSITY_DPI_UNDEFINED" "I" (:public :static :final) 0)
  (:field "FONT_WEIGHT_ADJUSTMENT_UNDEFINED" "I" (:public :static :final) 2147483647)
  (:field "GRAMMATICAL_GENDER_NOT_SPECIFIED" "I" (:public :static :final) 0)
  (:field "fontScale" "F" (:public))
  (:field "mcc" "I" (:public))
  (:field "mnc" "I" (:public))
  (:field "locale" "Ljava/util/Locale;" (:public))
  (:field "locales" "Landroid/os/LocaleList;" (:private))
  (:field "screenLayout" "I" (:public))
  (:field "touchscreen" "I" (:public))
  (:field "keyboard" "I" (:public))
  (:field "keyboardHidden" "I" (:public))
  (:field "hardKeyboardHidden" "I" (:public))
  (:field "navigation" "I" (:public))
  (:field "navigationHidden" "I" (:public))
  (:field "orientation" "I" (:public))
  (:field "uiMode" "I" (:public))
  (:field "screenWidthDp" "I" (:public))
  (:field "screenHeightDp" "I" (:public))
  (:field "smallestScreenWidthDp" "I" (:public))
  (:field "densityDpi" "I" (:public))
  (:field "colorMode" "I" (:public))
  (:field "fontWeightAdjustment" "I" (:public))
  (:field "seq" "I" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "locales" "Landroid/os/LocaleList;"
      (dex-invoke-static "Landroid/os/LocaleList;" "getEmptyLocaleList" "()Landroid/os/LocaleList;"))
    (dex-invoke-virtual this :self "setToDefaults" "()V"))
  (:method "<init>" "(Landroid/content/res/Configuration;)V" (o) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "locales" "Landroid/os/LocaleList;"
      (dex-invoke-static "Landroid/os/LocaleList;" "getEmptyLocaleList" "()Landroid/os/LocaleList;"))
    (dex-invoke-virtual this :self "setTo" "(Landroid/content/res/Configuration;)V" o))
  (:method "setToDefaults" "()V" () (:public)
    (java-set-field "fontScale" "F" (dex-int-to-float 1))
    (java-set-field "mcc" "I" (let ((%value-1 0)) (java-set-field "mnc" "I" %value-1) %value-1))
    (java-set-field "locales" "Landroid/os/LocaleList;"
      (dex-invoke-static "Landroid/os/LocaleList;" "getEmptyLocaleList" "()Landroid/os/LocaleList;"))
    (java-set-field "locale" "Ljava/util/Locale;" 0)
    (java-set-field "screenLayout" "I"
      (let ((%value-14 (let ((%value-13 (let ((%value-12 (let ((%value-11 (let ((%value-10 (let ((%value-9 (let ((%value-8 (let ((%value-7 (let ((%value-6 (let ((%value-5 (let ((%value-4 (let ((%value-3 (let ((%value-2
                                                                                                                                                                                                                   0))
                                                                                                                                                                                                             (java-set-field
                                                                                                                                                                                                               "colorMode"
                                                                                                                                                                                                               "I"
                                                                                                                                                                                                               %value-2)
                                                                                                                                                                                                             %value-2)))
                                                                                                                                                                                             (java-set-field
                                                                                                                                                                                               "densityDpi"
                                                                                                                                                                                               "I"
                                                                                                                                                                                               %value-3)
                                                                                                                                                                                             %value-3)))
                                                                                                                                                                             (java-set-field
                                                                                                                                                                               "smallestScreenWidthDp"
                                                                                                                                                                               "I"
                                                                                                                                                                               %value-4)
                                                                                                                                                                             %value-4)))
                                                                                                                                                             (java-set-field
                                                                                                                                                               "screenHeightDp"
                                                                                                                                                               "I"
                                                                                                                                                               %value-5)
                                                                                                                                                             %value-5)))
                                                                                                                                             (java-set-field
                                                                                                                                               "screenWidthDp"
                                                                                                                                               "I"
                                                                                                                                               %value-6)
                                                                                                                                             %value-6)))
                                                                                                                             (java-set-field
                                                                                                                               "uiMode"
                                                                                                                               "I"
                                                                                                                               %value-7)
                                                                                                                             %value-7)))
                                                                                                             (java-set-field
                                                                                                               "orientation"
                                                                                                               "I"
                                                                                                               %value-8)
                                                                                                             %value-8)))
                                                                                             (java-set-field
                                                                                               "navigationHidden"
                                                                                               "I" %value-9)
                                                                                             %value-9)))
                                                                            (java-set-field "navigation" "I"
                                                                              %value-10)
                                                                            %value-10)))
                                                           (java-set-field "hardKeyboardHidden" "I" %value-11)
                                                           %value-11)))
                                          (java-set-field "keyboardHidden" "I" %value-12)
                                          %value-12)))
                         (java-set-field "keyboard" "I" %value-13)
                         %value-13)))
        (java-set-field "touchscreen" "I" %value-14)
        %value-14))
    (java-set-field "fontWeightAdjustment" "I" (dex-sget :self "FONT_WEIGHT_ADJUSTMENT_UNDEFINED" "I"))
    (java-set-field "seq" "I" 0))
  (:method "unset" "()V" () (:public)
    (dex-invoke-virtual this :self "setToDefaults" "()V")
    (java-set-field "fontScale" "F" (dex-int-to-float 0)))
  (:method "setTo" "(Landroid/content/res/Configuration;)V" (o) (:public)
    (java-set-field "fontScale" "F" (dex-iget o :self "fontScale" "F"))
    (java-set-field "mcc" "I" (dex-iget o :self "mcc" "I"))
    (java-set-field "mnc" "I" (dex-iget o :self "mnc" "I"))
    (java-set-field "locale" "Ljava/util/Locale;" (dex-iget-object o :self "locale" "Ljava/util/Locale;"))
    (java-set-field "locales" "Landroid/os/LocaleList;"
      (dex-iget-object o :self "locales" "Landroid/os/LocaleList;"))
    (java-set-field "screenLayout" "I" (dex-iget o :self "screenLayout" "I"))
    (java-set-field "touchscreen" "I" (dex-iget o :self "touchscreen" "I"))
    (java-set-field "keyboard" "I" (dex-iget o :self "keyboard" "I"))
    (java-set-field "keyboardHidden" "I" (dex-iget o :self "keyboardHidden" "I"))
    (java-set-field "hardKeyboardHidden" "I" (dex-iget o :self "hardKeyboardHidden" "I"))
    (java-set-field "navigation" "I" (dex-iget o :self "navigation" "I"))
    (java-set-field "navigationHidden" "I" (dex-iget o :self "navigationHidden" "I"))
    (java-set-field "orientation" "I" (dex-iget o :self "orientation" "I"))
    (java-set-field "uiMode" "I" (dex-iget o :self "uiMode" "I"))
    (java-set-field "screenWidthDp" "I" (dex-iget o :self "screenWidthDp" "I"))
    (java-set-field "screenHeightDp" "I" (dex-iget o :self "screenHeightDp" "I"))
    (java-set-field "smallestScreenWidthDp" "I" (dex-iget o :self "smallestScreenWidthDp" "I"))
    (java-set-field "densityDpi" "I" (dex-iget o :self "densityDpi" "I"))
    (java-set-field "colorMode" "I" (dex-iget o :self "colorMode" "I"))
    (java-set-field "fontWeightAdjustment" "I" (dex-iget o :self "fontWeightAdjustment" "I"))
    (java-set-field "seq" "I" (dex-iget o :self "seq" "I")))
  (:method "getLocales" "()Landroid/os/LocaleList;" () (:public)
    (java-return (java-field "locales" "Landroid/os/LocaleList;")))
  (:method "setLocales" "(Landroid/os/LocaleList;)V" (l) (:public)
    (java-set-field "locales" "Landroid/os/LocaleList;"
      (if (dex-if-eqz l)
        (dex-invoke-static "Landroid/os/LocaleList;" "getEmptyLocaleList" "()Landroid/os/LocaleList;")
        l))
    (java-set-field "locale" "Ljava/util/Locale;"
      (dex-invoke-virtual (java-field "locales" "Landroid/os/LocaleList;") "Landroid/os/LocaleList;" "get"
        "(I)Ljava/util/Locale;" 0)))
  (:method "setLocale" "(Ljava/util/Locale;)V" (l) (:public)
    (dex-invoke-virtual this :self "setLocales" "(Landroid/os/LocaleList;)V"
      (if (dex-if-eqz l)
        0
        (java-new "Landroid/os/LocaleList;" "([Ljava/util/Locale;)V" (java-array "[Ljava/util/Locale;" l)))))
  (:method "getLayoutDirection" "()I" () (:public)
    (java-return (if (dex-if-eq
                       (dex-and-int (java-field "screenLayout" "I")
                         (dex-sget :self "SCREENLAYOUT_LAYOUTDIR_MASK" "I"))
                       (dex-sget :self "SCREENLAYOUT_LAYOUTDIR_RTL" "I"))
                   1
                   0)))
  (:method "setLayoutDirection" "(Ljava/util/Locale;)V" (l) (:public)
    (let ((dir (if (and
                     (dex-if-nez l)
                     (dex-if-eq
                       (dex-invoke-static "Landroid/text/TextUtils;" "getLayoutDirectionFromLocale"
                         "(Ljava/util/Locale;)I" l) 1))
                 (dex-sget :self "SCREENLAYOUT_LAYOUTDIR_RTL" "I")
                 (dex-sget :self "SCREENLAYOUT_LAYOUTDIR_LTR" "I"))))
      (java-set-field "screenLayout" "I"
        (dex-or-int
          (dex-and-int (java-field "screenLayout" "I")
            (dex-not-int (dex-sget :self "SCREENLAYOUT_LAYOUTDIR_MASK" "I"))) dir))))
  (:method "isNightModeActive" "()Z" () (:public)
    (java-return (b2i (dex-if-eq
                        (dex-and-int (java-field "uiMode" "I") (dex-sget :self "UI_MODE_NIGHT_MASK" "I"))
                        (dex-sget :self "UI_MODE_NIGHT_YES" "I")))))
  (:method "isLayoutSizeAtLeast" "(I)Z" (size) (:public)
    (let ((cur (dex-and-int (java-field "screenLayout" "I") (dex-sget :self "SCREENLAYOUT_SIZE_MASK" "I"))))
      (java-return (b2i (and
                          (dex-if-ne cur (dex-sget :self "SCREENLAYOUT_SIZE_UNDEFINED" "I"))
                          (dex-if-ge cur size))))))
  (:method "isScreenRound" "()Z" () (:public)
    (java-return (b2i (dex-if-eq
                        (dex-and-int (java-field "screenLayout" "I")
                          (dex-sget :self "SCREENLAYOUT_ROUND_MASK" "I"))
                        (dex-sget :self "SCREENLAYOUT_ROUND_YES" "I")))))
  (:method "isScreenWideColorGamut" "()Z" () (:public) (java-return 0))
  (:method "isScreenHdr" "()Z" () (:public) (java-return 0))
  (:method "getGrammaticalGender" "()I" () (:public)
    (java-return (dex-sget :self "GRAMMATICAL_GENDER_NOT_SPECIFIED" "I")))
  (:method "diff" "(Landroid/content/res/Configuration;)I" (o) (:public)
    (let ((d 0))
      (when (and
              (dex-if-gtz (dex-cmpl-float (dex-iget o :self "fontScale" "F") (dex-int-to-float 0)))
              (dex-if-nez (dex-cmpl-float (java-field "fontScale" "F") (dex-iget o :self "fontScale" "F"))))
        (setq d (dex-or-int d 1073741824)))
      (when (and
              (dex-if-nez (dex-iget o :self "mcc" "I"))
              (dex-if-ne (java-field "mcc" "I") (dex-iget o :self "mcc" "I")))
        (setq d (dex-or-int d 1)))
      (when (and
              (dex-if-nez (dex-iget o :self "mnc" "I"))
              (dex-if-ne (java-field "mnc" "I") (dex-iget o :self "mnc" "I")))
        (setq d (dex-or-int d 2)))
      (when (and
              (not (dex-if-nez (dex-invoke-virtual
                                 (dex-iget-object o :self "locales" "Landroid/os/LocaleList;")
                                 "Landroid/os/LocaleList;" "isEmpty" "()Z")))
              (not (dex-if-nez (dex-invoke-virtual (java-field "locales" "Landroid/os/LocaleList;")
                                 "Landroid/os/LocaleList;" "equals" "(Ljava/lang/Object;)Z"
                                 (dex-iget-object o :self "locales" "Landroid/os/LocaleList;")))))
        (setq d (dex-or-int d (dex-or-int 4 8192))))
      (when (and
              (dex-if-nez (dex-iget o :self "touchscreen" "I"))
              (dex-if-ne (java-field "touchscreen" "I") (dex-iget o :self "touchscreen" "I")))
        (setq d (dex-or-int d 8)))
      (when (and
              (dex-if-nez (dex-iget o :self "keyboard" "I"))
              (dex-if-ne (java-field "keyboard" "I") (dex-iget o :self "keyboard" "I")))
        (setq d (dex-or-int d 16)))
      (when (and
              (dex-if-nez (dex-iget o :self "keyboardHidden" "I"))
              (dex-if-ne (java-field "keyboardHidden" "I") (dex-iget o :self "keyboardHidden" "I")))
        (setq d (dex-or-int d 32)))
      (when (and
              (dex-if-nez (dex-iget o :self "navigation" "I"))
              (dex-if-ne (java-field "navigation" "I") (dex-iget o :self "navigation" "I")))
        (setq d (dex-or-int d 64)))
      (when (and
              (dex-if-nez (dex-iget o :self "orientation" "I"))
              (dex-if-ne (java-field "orientation" "I") (dex-iget o :self "orientation" "I")))
        (setq d (dex-or-int d 128)))
      (when (and
              (dex-if-nez (dex-iget o :self "screenLayout" "I"))
              (dex-if-ne (java-field "screenLayout" "I") (dex-iget o :self "screenLayout" "I")))
        (setq d (dex-or-int d 256)))
      (when (and
              (dex-if-nez (dex-iget o :self "uiMode" "I"))
              (dex-if-ne (java-field "uiMode" "I") (dex-iget o :self "uiMode" "I")))
        (setq d (dex-or-int d 512)))
      (when (and
              (dex-if-nez (dex-iget o :self "screenWidthDp" "I"))
              (dex-if-ne (java-field "screenWidthDp" "I") (dex-iget o :self "screenWidthDp" "I")))
        (setq d (dex-or-int d 1024)))
      (when (and
              (dex-if-nez (dex-iget o :self "screenHeightDp" "I"))
              (dex-if-ne (java-field "screenHeightDp" "I") (dex-iget o :self "screenHeightDp" "I")))
        (setq d (dex-or-int d 1024)))
      (when (and
              (dex-if-nez (dex-iget o :self "smallestScreenWidthDp" "I"))
              (dex-if-ne (java-field "smallestScreenWidthDp" "I")
                (dex-iget o :self "smallestScreenWidthDp" "I")))
        (setq d (dex-or-int d 2048)))
      (when (and
              (dex-if-nez (dex-iget o :self "densityDpi" "I"))
              (dex-if-ne (java-field "densityDpi" "I") (dex-iget o :self "densityDpi" "I")))
        (setq d (dex-or-int d 4096)))
      (when (and
              (dex-if-ne (dex-iget o :self "fontWeightAdjustment" "I")
                (dex-sget :self "FONT_WEIGHT_ADJUSTMENT_UNDEFINED" "I"))
              (dex-if-ne (java-field "fontWeightAdjustment" "I") (dex-iget o :self "fontWeightAdjustment" "I")))
        (setq d (dex-or-int d 268435456)))
      (java-return d)))
  (:method "updateFrom" "(Landroid/content/res/Configuration;)I" (o) (:public)
    (let ((changed (dex-invoke-virtual this :self "diff" "(Landroid/content/res/Configuration;)I" o)))
      (when (dex-if-gtz (dex-cmpl-float (dex-iget o :self "fontScale" "F") (dex-int-to-float 0)))
        (java-set-field "fontScale" "F" (dex-iget o :self "fontScale" "F")))
      (when (dex-if-nez (dex-iget o :self "mcc" "I")) (java-set-field "mcc" "I" (dex-iget o :self "mcc" "I")))
      (when (dex-if-nez (dex-iget o :self "mnc" "I")) (java-set-field "mnc" "I" (dex-iget o :self "mnc" "I")))
      (when (not (dex-if-nez (dex-invoke-virtual (dex-iget-object o :self "locales" "Landroid/os/LocaleList;")
                               "Landroid/os/LocaleList;" "isEmpty" "()Z")))
        (dex-invoke-virtual this :self "setLocales" "(Landroid/os/LocaleList;)V"
          (dex-iget-object o :self "locales" "Landroid/os/LocaleList;")))
      (when (dex-if-nez (dex-iget o :self "touchscreen" "I"))
        (java-set-field "touchscreen" "I" (dex-iget o :self "touchscreen" "I")))
      (when (dex-if-nez (dex-iget o :self "keyboard" "I"))
        (java-set-field "keyboard" "I" (dex-iget o :self "keyboard" "I")))
      (when (dex-if-nez (dex-iget o :self "keyboardHidden" "I"))
        (java-set-field "keyboardHidden" "I" (dex-iget o :self "keyboardHidden" "I")))
      (when (dex-if-nez (dex-iget o :self "hardKeyboardHidden" "I"))
        (java-set-field "hardKeyboardHidden" "I" (dex-iget o :self "hardKeyboardHidden" "I")))
      (when (dex-if-nez (dex-iget o :self "navigation" "I"))
        (java-set-field "navigation" "I" (dex-iget o :self "navigation" "I")))
      (when (dex-if-nez (dex-iget o :self "navigationHidden" "I"))
        (java-set-field "navigationHidden" "I" (dex-iget o :self "navigationHidden" "I")))
      (when (dex-if-nez (dex-iget o :self "orientation" "I"))
        (java-set-field "orientation" "I" (dex-iget o :self "orientation" "I")))
      (when (dex-if-nez (dex-iget o :self "screenLayout" "I"))
        (java-set-field "screenLayout" "I" (dex-iget o :self "screenLayout" "I")))
      (when (dex-if-nez (dex-iget o :self "uiMode" "I"))
        (java-set-field "uiMode" "I" (dex-iget o :self "uiMode" "I")))
      (when (dex-if-nez (dex-iget o :self "screenWidthDp" "I"))
        (java-set-field "screenWidthDp" "I" (dex-iget o :self "screenWidthDp" "I")))
      (when (dex-if-nez (dex-iget o :self "screenHeightDp" "I"))
        (java-set-field "screenHeightDp" "I" (dex-iget o :self "screenHeightDp" "I")))
      (when (dex-if-nez (dex-iget o :self "smallestScreenWidthDp" "I"))
        (java-set-field "smallestScreenWidthDp" "I" (dex-iget o :self "smallestScreenWidthDp" "I")))
      (when (dex-if-nez (dex-iget o :self "densityDpi" "I"))
        (java-set-field "densityDpi" "I" (dex-iget o :self "densityDpi" "I")))
      (when (dex-if-nez (dex-iget o :self "colorMode" "I"))
        (java-set-field "colorMode" "I" (dex-iget o :self "colorMode" "I")))
      (when (dex-if-ne (dex-iget o :self "fontWeightAdjustment" "I")
              (dex-sget :self "FONT_WEIGHT_ADJUSTMENT_UNDEFINED" "I"))
        (java-set-field "fontWeightAdjustment" "I" (dex-iget o :self "fontWeightAdjustment" "I")))
      (when (dex-if-nez changed) (java-set-field "seq" "I" (dex-add-int (java-field "seq" "I") 1)))
      (java-return changed)))
  (:method "needNewResources" "(II)Z" (config-changes interesting-changes) (:public :static)
    (java-return (b2i (dex-if-nez (dex-and-int config-changes (dex-or-int interesting-changes 1073741824))))))
  (:method "compareTo" "(Landroid/content/res/Configuration;)I" (that) (:public)
    (java-return (dex-invoke-static "Ljava/lang/Integer;" "compare" "(II)I"
                   (dex-invoke-virtual this :self "hashCode" "()I")
                   (dex-invoke-virtual that :self "hashCode" "()I"))))
  (:method "equals" "(Landroid/content/res/Configuration;)Z" (that) (:public)
    (java-return (b2i (and
                        (dex-if-nez that)
                        (or
                          (dex-if-eq that this)
                          (and
                            (dex-if-eqz (dex-invoke-virtual this :self "diff"
                                          "(Landroid/content/res/Configuration;)I" that))
                            (dex-if-eqz (dex-invoke-virtual that :self "diff"
                                          "(Landroid/content/res/Configuration;)I" this))))))))
  (:method "equals" "(Ljava/lang/Object;)Z" (that) (:public)
    :form
    (let ((c 0))
      (block method
        (java-return (b2i (and
                            (java-instance c :self that)
                            (dex-if-nez (dex-invoke-virtual this :self "equals"
                                          "(Landroid/content/res/Configuration;)Z" c))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-add-int
                     (dex-add-int
                       (dex-add-int
                         (dex-add-int
                           (dex-add-int
                             (dex-mul-int
                               (dex-float-to-int (dex-mul-float (java-field "fontScale" "F")
                                                   (dex-int-to-float 100))) 31)
                             (dex-mul-int
                               (dex-invoke-virtual (java-field "locales" "Landroid/os/LocaleList;")
                                 "Landroid/os/LocaleList;" "hashCode" "()I") 17))
                           (dex-mul-int (java-field "uiMode" "I") 13))
                         (dex-mul-int (java-field "screenWidthDp" "I") 7))
                       (dex-mul-int (java-field "screenHeightDp" "I") 5))
                     (dex-mul-int (java-field "densityDpi" "I") 3)) (java-field "orientation" "I"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "{" ("F" (java-field "fontScale" "F")) " "
                   ("Ljava/lang/Object;" (java-field "locales" "Landroid/os/LocaleList;")) " "
                   ("I" (java-field "screenWidthDp" "I")) "x" ("I" (java-field "screenHeightDp" "I")) "dp "
                   ("I" (java-field "densityDpi" "I")) "dpi uiMode=0x"
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                           "(I)Ljava/lang/String;" (java-field "uiMode" "I"))) " orientation="
                   ("I" (java-field "orientation" "I")) "}"))))
(java-class "Landroid/content/res/Resources;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/content/res/Resources.java")
  (:field "ID_NULL" "I" (:public :static :final) 0)
  (:field "system" "Landroid/content/res/Resources;" (:private :static))
  (:field "CLEANER" "Ljava/lang/ref/Cleaner;" (:private :static :final))
  (:field "assets" "Landroid/content/res/AssetManager;" (:private :final))
  (:field "metrics" "Landroid/util/DisplayMetrics;" (:private :final))
  (:field "configuration" "Landroid/content/res/Configuration;" (:private :final))
  (:field "classLoader" "Ljava/lang/ClassLoader;" (:private))
  (:field "ALL" "Ljava/util/WeakHashMap;" (:private :static :final))
  (:field "ATTR_NAME" "I" (:private :static :final) 16842755)
  (:field "ATTR_VALUE" "I" (:private :static :final) 16842788)
  (:method "getSystem" "()Landroid/content/res/Resources;" () (:public :static)
    (let ((%monitor-1 (dex-const-class :self)))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-eqz (dex-sget-object :self "system" :self))
            (dex-sput-object :self "system"
              :self (java-new
                      :self
                      "(Landroid/content/res/AssetManager;Landroid/util/DisplayMetrics;Landroid/content/res/Configuration;)V"
                      (dex-invoke-static "Landroid/content/res/AssetManager;" "forApk"
                        "()Landroid/content/res/AssetManager;")
                      (dex-invoke-static "Lsnx/android/Device;" "metrics" "()Landroid/util/DisplayMetrics;")
                      (dex-invoke-static "Lsnx/android/Device;" "configuration"
                        "()Landroid/content/res/Configuration;"))))
          (java-return (dex-sget-object :self "system" :self)))
        (dex-monitor-exit %monitor-1))))
  (:method "<init>"
      "(Landroid/content/res/AssetManager;Landroid/util/DisplayMetrics;Landroid/content/res/Configuration;)V"
      (assets metrics config) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "metrics" "Landroid/util/DisplayMetrics;" (java-new "Landroid/util/DisplayMetrics;" "()V"))
    (java-set-field "configuration" "Landroid/content/res/Configuration;"
      (java-new "Landroid/content/res/Configuration;" "()V"))
    (java-set-field "assets" "Landroid/content/res/AssetManager;" assets)
    (dex-invoke-virtual this :self "updateConfiguration"
      "(Landroid/content/res/Configuration;Landroid/util/DisplayMetrics;)V" config metrics)
    (let ((%monitor-1 (dex-sget-object :self "ALL" "Ljava/util/WeakHashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-check-cast "Ljava/lang/Boolean;"
          (dex-invoke-virtual (dex-sget-object :self "ALL" "Ljava/util/WeakHashMap;")
            "Ljava/util/WeakHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" this
            (dex-sget-object "Ljava/lang/Boolean;" "TRUE" "Ljava/lang/Boolean;")))
        (dex-monitor-exit %monitor-1))))
  (:method "deviceChanged" "(Landroid/content/res/Configuration;Landroid/util/DisplayMetrics;)V" (device m)
      (:public :static)
    (let ((all 0))
      (let ((%monitor-1 (dex-sget-object :self "ALL" "Ljava/util/WeakHashMap;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (setq all (dex-check-cast "[Landroid/content/res/Resources;"
                      (dex-invoke-interface
                        (dex-invoke-virtual (dex-sget-object :self "ALL" "Ljava/util/WeakHashMap;")
                          "Ljava/util/WeakHashMap;" "keySet" "()Ljava/util/Set;") "Ljava/util/Set;" "toArray"
                        "([Ljava/lang/Object;)[Ljava/lang/Object;"
                        (dex-new-array "[Landroid/content/res/Resources;" 0))))
          (dex-monitor-exit %monitor-1)))
      (java-for-each (r "[Landroid/content/res/Resources;" all)
        (let ((%monitor-4 r))
          (dex-monitor-enter %monitor-4)
          (unwind-protect
            (let ((c (java-new "Landroid/content/res/Configuration;" "(Landroid/content/res/Configuration;)V"
                       (dex-iget-object r :self "configuration" "Landroid/content/res/Configuration;"))))
              (dex-iput c "Landroid/content/res/Configuration;" "orientation" "I"
                (dex-iget device "Landroid/content/res/Configuration;" "orientation" "I"))
              (dex-iput c "Landroid/content/res/Configuration;" "screenWidthDp" "I"
                (dex-iget device "Landroid/content/res/Configuration;" "screenWidthDp" "I"))
              (dex-iput c "Landroid/content/res/Configuration;" "screenHeightDp" "I"
                (dex-iget device "Landroid/content/res/Configuration;" "screenHeightDp" "I"))
              (dex-iput c "Landroid/content/res/Configuration;" "smallestScreenWidthDp" "I"
                (dex-iget device "Landroid/content/res/Configuration;" "smallestScreenWidthDp" "I"))
              (dex-iput c "Landroid/content/res/Configuration;" "screenLayout" "I"
                (dex-iget device "Landroid/content/res/Configuration;" "screenLayout" "I"))
              (let ((dm (java-new "Landroid/util/DisplayMetrics;" "()V")))
                (dex-invoke-virtual dm "Landroid/util/DisplayMetrics;" "setTo"
                  "(Landroid/util/DisplayMetrics;)V"
                  (dex-iget-object r :self "metrics" "Landroid/util/DisplayMetrics;"))
                (dex-iput dm "Landroid/util/DisplayMetrics;" "widthPixels" "I"
                  (dex-iget m "Landroid/util/DisplayMetrics;" "widthPixels" "I"))
                (dex-iput dm "Landroid/util/DisplayMetrics;" "heightPixels" "I"
                  (dex-iget m "Landroid/util/DisplayMetrics;" "heightPixels" "I"))
                (dex-invoke-virtual r :self "updateConfiguration"
                  "(Landroid/content/res/Configuration;Landroid/util/DisplayMetrics;)V" c dm)))
            (dex-monitor-exit %monitor-4))))))
  (:method "<init>" "(Ljava/lang/ClassLoader;)V" (class-loader) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/content/res/AssetManager;Landroid/util/DisplayMetrics;Landroid/content/res/Configuration;)V"
      (dex-invoke-static "Landroid/content/res/AssetManager;" "forApk" "()Landroid/content/res/AssetManager;")
      (dex-invoke-static "Lsnx/android/Device;" "metrics" "()Landroid/util/DisplayMetrics;")
      (dex-invoke-static "Lsnx/android/Device;" "configuration" "()Landroid/content/res/Configuration;"))
    (java-set-field "classLoader" "Ljava/lang/ClassLoader;" class-loader))
  (:method "getAssets" "()Landroid/content/res/AssetManager;" () (:public :final)
    (java-return (java-field "assets" "Landroid/content/res/AssetManager;")))
  (:method "getClassLoader" "()Ljava/lang/ClassLoader;" () (:public)
    (java-return (if (dex-if-nez (java-field "classLoader" "Ljava/lang/ClassLoader;"))
                   (java-field "classLoader" "Ljava/lang/ClassLoader;")
                   (dex-invoke-virtual (dex-invoke-virtual this :self "getClass" "()Ljava/lang/Class;")
                     "Ljava/lang/Class;" "getClassLoader" "()Ljava/lang/ClassLoader;"))))
  (:method "getConfiguration" "()Landroid/content/res/Configuration;" () (:public)
    (java-return (java-field "configuration" "Landroid/content/res/Configuration;")))
  (:method "getDisplayMetrics" "()Landroid/util/DisplayMetrics;" () (:public)
    (java-return (java-field "metrics" "Landroid/util/DisplayMetrics;")))
  (:method "updateConfiguration" "(Landroid/content/res/Configuration;Landroid/util/DisplayMetrics;)V"
      (config m) (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-nez config)
            (dex-invoke-virtual (java-field "configuration" "Landroid/content/res/Configuration;")
              "Landroid/content/res/Configuration;" "setTo" "(Landroid/content/res/Configuration;)V" config))
          (when (dex-if-nez m)
            (dex-invoke-virtual (java-field "metrics" "Landroid/util/DisplayMetrics;")
              "Landroid/util/DisplayMetrics;" "setTo" "(Landroid/util/DisplayMetrics;)V" m))
          (dex-invoke-virtual (java-field "assets" "Landroid/content/res/AssetManager;")
            "Landroid/content/res/AssetManager;" "setConfiguration"
            "(Landroid/content/res/Configuration;Landroid/util/DisplayMetrics;)V"
            (java-field "configuration" "Landroid/content/res/Configuration;")
            (java-field "metrics" "Landroid/util/DisplayMetrics;")))
        (dex-monitor-exit %monitor-1))))
  (:method "notFound" "(I)Landroid/content/res/Resources$NotFoundException;" (id) (:private :static)
    (java-return (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                   (java-string "Resource ID #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;" id))))))
  (:method "getValue" "(ILandroid/util/TypedValue;Z)V" (id out-value resolve-refs) (:public)
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "assets" "Landroid/content/res/AssetManager;")
                             "Landroid/content/res/AssetManager;" "getResourceValue"
                             "(ILandroid/util/TypedValue;Z)Z" id out-value resolve-refs)))
      (dex-throw (dex-invoke-static :self "notFound" "(I)Landroid/content/res/Resources$NotFoundException;" id))))
  (:method "getValue" "(Ljava/lang/String;Landroid/util/TypedValue;Z)V" (name out-value resolve-refs)
      (:public)
    (let ((id (dex-invoke-virtual this :self "getIdentifier"
                "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I" name (dex-const-string "string") 0)))
      (when (dex-if-eqz id)
        (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                     (java-string "String resource name " ("Ljava/lang/String;" name)))))
      (dex-invoke-virtual this :self "getValue" "(ILandroid/util/TypedValue;Z)V" id out-value resolve-refs)))
  (:method "getValueForDensity" "(IILandroid/util/TypedValue;Z)V" (id density out-value resolve-refs)
      (:public)
    (dex-invoke-virtual this :self "getValue" "(ILandroid/util/TypedValue;Z)V" id out-value resolve-refs))
  (:method "value" "(I)Landroid/util/TypedValue;" (id) ()
    (let ((v (java-new "Landroid/util/TypedValue;" "()V")))
      (dex-invoke-virtual this :self "getValue" "(ILandroid/util/TypedValue;Z)V" id v 1)
      (java-return v)))
  (:method "getText" "(I)Ljava/lang/CharSequence;" (id) (:public)
    (let ((v (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)))
      (when (and
              (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
              (dex-if-nez (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")))
        (java-return (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")))
      (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                   (java-string "String resource ID #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;" id)))))))
  (:method "getText" "(ILjava/lang/CharSequence;)Ljava/lang/CharSequence;" (id def) (:public)
    (let ((v (java-new "Landroid/util/TypedValue;" "()V")))
      (java-return (if (and
                         (dex-if-nez (dex-invoke-virtual
                                       (java-field "assets" "Landroid/content/res/AssetManager;")
                                       "Landroid/content/res/AssetManager;" "getResourceValue"
                                       "(ILandroid/util/TypedValue;Z)Z" id v 1))
                         (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                           (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I")))
                     (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")
                     def))))
  (:method "getString" "(I)Ljava/lang/String;" (id) (:public)
    (java-return (dex-invoke-interface
                   (dex-invoke-virtual this :self "getText" "(I)Ljava/lang/CharSequence;" id)
                   "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")))
  (:method "getString" "(I[Ljava/lang/Object;)Ljava/lang/String;" (id format-args) (:public :varargs)
    (java-return (dex-invoke-static "Ljava/lang/String;" "format"
                   "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                   (if (dex-if-nez (dex-invoke-virtual
                                     (dex-invoke-virtual
                                       (java-field "configuration" "Landroid/content/res/Configuration;")
                                       "Landroid/content/res/Configuration;" "getLocales"
                                       "()Landroid/os/LocaleList;") "Landroid/os/LocaleList;" "get"
                                     "(I)Ljava/util/Locale;" 0))
                     (dex-invoke-virtual
                       (dex-invoke-virtual (java-field "configuration" "Landroid/content/res/Configuration;")
                         "Landroid/content/res/Configuration;" "getLocales" "()Landroid/os/LocaleList;")
                       "Landroid/os/LocaleList;" "get" "(I)Ljava/util/Locale;" 0)
                     (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;"))
                   (dex-invoke-virtual this :self "getString" "(I)Ljava/lang/String;" id) format-args)))
  (:method "getQuantityText" "(II)Ljava/lang/CharSequence;" (id quantity) (:public)
    (let ((locale (dex-invoke-virtual
                    (dex-invoke-virtual (java-field "configuration" "Landroid/content/res/Configuration;")
                      "Landroid/content/res/Configuration;" "getLocales" "()Landroid/os/LocaleList;")
                    "Landroid/os/LocaleList;" "get" "(I)Ljava/util/Locale;" 0)))
      (when (dex-if-eqz locale)
        (setq locale (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;")))
      (let ((item (dex-invoke-virtual
                    (dex-invoke-static "Landroid/icu/text/PluralRules;" "forLocale"
                      "(Ljava/util/Locale;)Landroid/icu/text/PluralRules;" locale)
                    "Landroid/icu/text/PluralRules;" "select" "(D)Ljava/lang/String;"
                    (dex-int-to-double quantity))))
        (let ((bag (dex-invoke-virtual this :self "bag" "(I)[I" id)))
          (let ((at (dex-invoke-static :self "quantityEntry" "([ILjava/lang/String;)I" bag item)))
            (when (dex-if-gez at)
              (java-return (dex-invoke-direct this :self "bagString" "([II)Ljava/lang/CharSequence;" bag at)))
            (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                         (java-string "Plural resource ID #0x"
                           ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                                   "(I)Ljava/lang/String;" id)) " quantity=" ("I" quantity)
                           " item=" ("Ljava/lang/String;" item)))))))))
  (:method "quantityEntry" "([ILjava/lang/String;)I" (bag keyword) (:static)
    (let ((want (block switch-1
                  (let ((%switch-2 keyword))
                    (tagbody
                      (dex-string-switch %switch-2 (("zero") case-3) (("one") case-4) (("two") case-5)
                        (("few") case-6) (("many") case-7) (:default case-8))
                      case-3
                      (return-from switch-1 16777221)
                      case-4
                      (return-from switch-1 16777222)
                      case-5
                      (return-from switch-1 16777223)
                      case-6
                      (return-from switch-1 16777224)
                      case-7
                      (return-from switch-1 16777225)
                      case-8
                      (return-from switch-1 16777220))))))
      (let ((other -1))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length bag)) (setq i (dex-add-int i 8)))
            (when (dex-if-eq (dex-aget bag i) want) (java-return i))
            (when (dex-if-eq (dex-aget bag i) 16777220) (setq other i))))
        (java-return other))))
  (:method "getQuantityString" "(II)Ljava/lang/String;" (id quantity) (:public)
    (java-return (dex-invoke-interface
                   (dex-invoke-virtual this :self "getQuantityText" "(II)Ljava/lang/CharSequence;" id quantity)
                   "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")))
  (:method "getQuantityString" "(II[Ljava/lang/Object;)Ljava/lang/String;" (id quantity format-args)
      (:public :varargs)
    (java-return (dex-invoke-static "Ljava/lang/String;" "format"
                   "(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                   (dex-invoke-virtual this :self "getQuantityString" "(II)Ljava/lang/String;" id quantity)
                   format-args)))
  (:method "bag" "(I)[I" (id) ()
    (let ((bag (dex-invoke-virtual (java-field "assets" "Landroid/content/res/AssetManager;")
                 "Landroid/content/res/AssetManager;" "getBag" "(I)[I" id)))
      (when (dex-if-eqz bag)
        (dex-throw (dex-invoke-static :self "notFound" "(I)Landroid/content/res/Resources$NotFoundException;"
                     id)))
      (java-return bag)))
  (:method "bagString" "([II)Ljava/lang/CharSequence;" (bag i) (:private)
    (java-return (if (dex-if-eq (dex-aget bag (dex-add-int i 1))
                       (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
                   (dex-invoke-virtual (java-field "assets" "Landroid/content/res/AssetManager;")
                     "Landroid/content/res/AssetManager;" "getPooledString" "(II)Ljava/lang/String;"
                     (dex-aget bag (dex-add-int i 3)) (dex-aget bag (dex-add-int i 2)))
                   0)))
  (:method "getTextArray" "(I)[Ljava/lang/CharSequence;" (id) (:public)
    (let ((bag (dex-invoke-virtual this :self "bag" "(I)[I" id)))
      (let ((out (dex-new-array "[Ljava/lang/CharSequence;" (dex-div-int (dex-array-length bag) 8))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length out)) (setq i (dex-add-int i 1)))
            (let* ((%array-3 out) (%index-4 i))
              (dex-aput-object %array-3 %index-4
                (dex-invoke-direct this :self "bagString" "([II)Ljava/lang/CharSequence;" bag
                  (dex-mul-int i 8))))))
        (java-return out))))
  (:method "getStringArray" "(I)[Ljava/lang/String;" (id) (:public)
    (let ((bag (dex-invoke-virtual this :self "bag" "(I)[I" id)))
      (let ((out (dex-new-array "[Ljava/lang/String;" (dex-div-int (dex-array-length bag) 8))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length out)) (setq i (dex-add-int i 1)))
            (let ((s (dex-invoke-direct this :self "bagString" "([II)Ljava/lang/CharSequence;" bag
                       (dex-mul-int i 8))))
              (let* ((%array-3 out) (%index-4 i))
                (dex-aput-object %array-3 %index-4
                  (if (dex-if-nez s)
                    (dex-invoke-interface s "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")
                    0))))))
        (java-return out))))
  (:method "getIntArray" "(I)[I" (id) (:public)
    (let ((bag (dex-invoke-virtual this :self "bag" "(I)[I" id)))
      (let ((out (dex-new-array "[I" (dex-div-int (dex-array-length bag) 8))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length out)) (setq i (dex-add-int i 1)))
            (let* ((%array-3 out) (%index-4 i))
              (dex-aput %array-3 %index-4 (dex-aget bag (dex-add-int (dex-mul-int i 8) 2))))))
        (java-return out))))
  (:method "obtainTypedArray" "(I)Landroid/content/res/TypedArray;" (id) (:public)
    (let ((bag (dex-invoke-virtual this :self "bag" "(I)[I" id)))
      (let ((n (dex-div-int (dex-array-length bag) 8)))
        (let ((a (dex-invoke-static "Landroid/content/res/TypedArray;" "obtain"
                   "(Landroid/content/res/Resources;I)Landroid/content/res/TypedArray;" this n)))
          (let* ((i 0))
            (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
              (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
                bag (dex-add-int (dex-mul-int i 8) 1)
                (dex-iget-object a "Landroid/content/res/TypedArray;" "data" "[I")
                (dex-mul-int i (dex-sget "Landroid/content/res/TypedArray;" "STYLE_NUM_ENTRIES" "I"))
                (dex-sget "Landroid/content/res/TypedArray;" "STYLE_NUM_ENTRIES" "I"))
              (when (dex-if-ne
                      (dex-aget (dex-iget-object a "Landroid/content/res/TypedArray;" "data" "[I")
                        (dex-mul-int i (dex-sget "Landroid/content/res/TypedArray;" "STYLE_NUM_ENTRIES" "I")))
                      (dex-sget "Landroid/util/TypedValue;" "TYPE_NULL" "I"))
                (let* ((%array-3 (dex-iget-object a "Landroid/content/res/TypedArray;" "indices" "[I"))
                       (%index-4 (let* ((%array-5 (dex-iget-object a "Landroid/content/res/TypedArray;"
                                                    "indices" "[I"))
                                        (%index-6 0))
                                   (let* ((%old-7 (dex-aget %array-5 %index-6))
                                          (%new-8 (dex-add-int %old-7 1)))
                                     (dex-aput %array-5 %index-6 %new-8)
                                     %new-8))))
                  (dex-aput %array-3 %index-4 i)))))
          (java-return a)))))
  (:method "getInteger" "(I)I" (id) (:public)
    (let ((v (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)))
      (when (and
              (dex-if-ge (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_INT" "I"))
              (dex-if-le (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_INT" "I")))
        (java-return (dex-iget v "Landroid/util/TypedValue;" "data" "I")))
      (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                   (java-string "Resource ID #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;" id)) " type #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;"
                                             (dex-iget v "Landroid/util/TypedValue;" "type" "I")))
                     " is not valid")))))
  (:method "getBoolean" "(I)Z" (id) (:public)
    (java-return (b2i (dex-if-nez (dex-invoke-virtual this :self "getInteger" "(I)I" id)))))
  (:method "getFloat" "(I)F" (id) (:public)
    (let ((v (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_FLOAT" "I"))
        (java-return (dex-invoke-virtual v "Landroid/util/TypedValue;" "getFloat" "()F")))
      (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                   (java-string "Resource ID #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;" id)) " is not a float")))))
  (:method "getFraction" "(III)F" (id base pbase) (:public)
    (java-return (dex-invoke-static "Landroid/util/TypedValue;" "complexToFraction" "(IFF)F"
                   (dex-iget (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)
                     "Landroid/util/TypedValue;" "data" "I") (dex-int-to-float base) (dex-int-to-float pbase))))
  (:method "getDimension" "(I)F" (id) (:public)
    (let ((v (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_DIMENSION" "I"))
        (java-return (dex-invoke-static "Landroid/util/TypedValue;" "complexToDimension"
                       "(ILandroid/util/DisplayMetrics;)F" (dex-iget v "Landroid/util/TypedValue;" "data" "I")
                       (java-field "metrics" "Landroid/util/DisplayMetrics;"))))
      (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                   (java-string "Resource ID #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;" id)) " is not a dimension")))))
  (:method "getDimensionPixelOffset" "(I)I" (id) (:public)
    (let ((v (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_DIMENSION" "I"))
        (java-return (dex-invoke-static "Landroid/util/TypedValue;" "complexToDimensionPixelOffset"
                       "(ILandroid/util/DisplayMetrics;)I" (dex-iget v "Landroid/util/TypedValue;" "data" "I")
                       (java-field "metrics" "Landroid/util/DisplayMetrics;"))))
      (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                   (java-string "Resource ID #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;" id)) " is not a dimension")))))
  (:method "getDimensionPixelSize" "(I)I" (id) (:public)
    (let ((v (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_DIMENSION" "I"))
        (java-return (dex-invoke-static "Landroid/util/TypedValue;" "complexToDimensionPixelSize"
                       "(ILandroid/util/DisplayMetrics;)I" (dex-iget v "Landroid/util/TypedValue;" "data" "I")
                       (java-field "metrics" "Landroid/util/DisplayMetrics;"))))
      (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                   (java-string "Resource ID #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;" id)) " is not a dimension")))))
  (:method "getColor" "(I)I" (id) (:public)
    (java-return (dex-invoke-virtual this :self "getColor" "(ILandroid/content/res/Resources$Theme;)I" id 0)))
  (:method "getColor" "(ILandroid/content/res/Resources$Theme;)I" (id theme) (:public)
    (let ((v (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)))
      (when (and
              (dex-if-ge (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_INT" "I"))
              (dex-if-le (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_INT" "I")))
        (java-return (dex-iget v "Landroid/util/TypedValue;" "data" "I")))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
        (java-return (dex-invoke-virtual
                       (dex-invoke-virtual this :self "loadColorStateList"
                         "(Landroid/util/TypedValue;ILandroid/content/res/Resources$Theme;)Landroid/content/res/ColorStateList;"
                         v id theme) "Landroid/content/res/ColorStateList;" "getDefaultColor" "()I")))
      (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                   (java-string "Resource ID #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;" id)) " type #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;"
                                             (dex-iget v "Landroid/util/TypedValue;" "type" "I")))
                     " is not valid")))))
  (:method "getColorStateList" "(I)Landroid/content/res/ColorStateList;" (id) (:public)
    (java-return (dex-invoke-virtual this :self "getColorStateList"
                   "(ILandroid/content/res/Resources$Theme;)Landroid/content/res/ColorStateList;" id 0)))
  (:method "getColorStateList" "(ILandroid/content/res/Resources$Theme;)Landroid/content/res/ColorStateList;"
      (id theme) (:public)
    (let ((v (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)))
      (java-return (dex-invoke-virtual this :self "loadColorStateList"
                     "(Landroid/util/TypedValue;ILandroid/content/res/Resources$Theme;)Landroid/content/res/ColorStateList;"
                     v id theme))))
  (:method "loadColorStateList"
      "(Landroid/util/TypedValue;ILandroid/content/res/Resources$Theme;)Landroid/content/res/ColorStateList;"
      (v id theme) ()
    (when (and
            (dex-if-ge (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_COLOR_INT" "I"))
            (dex-if-le (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_COLOR_INT" "I")))
      (java-return (dex-invoke-static "Landroid/content/res/ColorStateList;" "valueOf"
                     "(I)Landroid/content/res/ColorStateList;"
                     (dex-iget v "Landroid/util/TypedValue;" "data" "I"))))
    (when (and
            (and
              (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
              (dex-if-nez (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")))
            (dex-if-nez (dex-invoke-virtual
                          (dex-invoke-interface
                            (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")
                            "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;") "Ljava/lang/String;"
                          "endsWith" "(Ljava/lang/String;)Z" (dex-const-string ".xml"))))
      (dex-try-with ((p (dex-invoke-virtual this :self "getXmlFile"
                          "(Ljava/lang/String;)Landroid/content/res/XmlResourceParser;"
                          (dex-invoke-interface
                            (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")
                            "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;"))))
        (java-return (dex-invoke-static "Landroid/content/res/ColorStateList;" "createFromXml"
                       "(Landroid/content/res/Resources;Lorg/xmlpull/v1/XmlPullParser;Landroid/content/res/Resources$Theme;)Landroid/content/res/ColorStateList;"
                       this p theme))
        (:catch ("Ljava/lang/Exception;") e
          (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;"
                       "(Ljava/lang/String;Ljava/lang/Exception;)V"
                       (java-string "File "
                         ("Ljava/lang/CharSequence;"
                           (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;"))
                         " from color state list resource ID #0x"
                         ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                                 "(I)Ljava/lang/String;" id))) e)))))
    (dex-throw (dex-invoke-static :self "notFound" "(I)Landroid/content/res/Resources$NotFoundException;" id)))
  (:method "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" (id) (:public)
    (java-return (dex-invoke-virtual this :self "getDrawable"
                   "(ILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;" id 0)))
  (:method "getDrawable" "(ILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;"
      (id theme) (:public)
    (java-return (dex-invoke-static "Landroid/graphics/drawable/Drawable;" "load"
                   "(Landroid/content/res/Resources;ILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;"
                   this id theme)))
  (:method "getDrawableForDensity" "(II)Landroid/graphics/drawable/Drawable;" (id density) (:public)
    (java-return (dex-invoke-virtual this :self "getDrawableForDensity"
                   "(IILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;" id density
                   0)))
  (:method "getMovie" "(I)Landroid/graphics/Movie;" (id) (:public)
    (let ((is (dex-invoke-virtual this :self "openRawResource" "(I)Ljava/io/InputStream;" id)))
      (let ((movie (dex-invoke-static "Landroid/graphics/Movie;" "decodeStream"
                     "(Ljava/io/InputStream;)Landroid/graphics/Movie;" is)))
        (dex-try
          (dex-invoke-virtual is "Ljava/io/InputStream;" "close" "()V")
          (:catch ("Ljava/io/IOException;") e))
        (java-return movie))))
  (:method "parseBundleExtra" "(Ljava/lang/String;Landroid/util/AttributeSet;Landroid/os/Bundle;)V"
      (tag-name attrs out-bundle) (:public)
    (let ((sa (dex-invoke-virtual this :self "obtainAttributes"
                "(Landroid/util/AttributeSet;[I)Landroid/content/res/TypedArray;" attrs
                (java-array "[I" (dex-sget :self "ATTR_NAME" "I") (dex-sget :self "ATTR_VALUE" "I")))))
      (let ((name (dex-invoke-virtual sa "Landroid/content/res/TypedArray;" "getString"
                    "(I)Ljava/lang/String;" 0)))
        (when (dex-if-eqz name)
          (progn
            (dex-invoke-virtual sa "Landroid/content/res/TypedArray;" "recycle" "()V")
            (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                         (java-string "<" ("Ljava/lang/String;" tag-name)
                           "> requires an android:name attribute at "
                           ("Ljava/lang/String;" (dex-invoke-interface attrs "Landroid/util/AttributeSet;"
                                                   "getPositionDescription" "()Ljava/lang/String;")))))))
        (let ((v (dex-invoke-virtual sa "Landroid/content/res/TypedArray;" "peekValue"
                   "(I)Landroid/util/TypedValue;" 1)))
          (when (dex-if-eqz v)
            (progn
              (dex-invoke-virtual sa "Landroid/content/res/TypedArray;" "recycle" "()V")
              (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                           (java-string "<" ("Ljava/lang/String;" tag-name)
                             "> requires an android:value or android:resource attribute at "
                             ("Ljava/lang/String;" (dex-invoke-interface attrs "Landroid/util/AttributeSet;"
                                                     "getPositionDescription" "()Ljava/lang/String;")))))))
          (if (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
            (dex-invoke-virtual out-bundle "Landroid/os/Bundle;" "putCharSequence"
              "(Ljava/lang/String;Ljava/lang/CharSequence;)V" name
              (dex-invoke-virtual v "Landroid/util/TypedValue;" "coerceToString" "()Ljava/lang/CharSequence;"))
            (if (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                  (dex-sget "Landroid/util/TypedValue;" "TYPE_INT_BOOLEAN" "I"))
              (dex-invoke-virtual out-bundle "Landroid/os/Bundle;" "putBoolean" "(Ljava/lang/String;Z)V" name
                (b2i (dex-if-nez (dex-iget v "Landroid/util/TypedValue;" "data" "I"))))
              (if (and
                    (dex-if-ge (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                      (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_INT" "I"))
                    (dex-if-le (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                      (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_INT" "I")))
                (dex-invoke-virtual out-bundle "Landroid/os/Bundle;" "putInt" "(Ljava/lang/String;I)V" name
                  (dex-iget v "Landroid/util/TypedValue;" "data" "I"))
                (if (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                      (dex-sget "Landroid/util/TypedValue;" "TYPE_FLOAT" "I"))
                  (dex-invoke-virtual out-bundle "Landroid/os/Bundle;" "putFloat" "(Ljava/lang/String;F)V"
                    name (dex-invoke-virtual v "Landroid/util/TypedValue;" "getFloat" "()F"))
                  (progn
                    (dex-invoke-virtual sa "Landroid/content/res/TypedArray;" "recycle" "()V")
                    (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                                 (java-string "<" ("Ljava/lang/String;" tag-name)
                                   "> only supports string, integer, float, color, and boolean at "
                                   ("Ljava/lang/String;" (dex-invoke-interface attrs
                                                           "Landroid/util/AttributeSet;"
                                                           "getPositionDescription" "()Ljava/lang/String;"))))))))))
          (dex-invoke-virtual sa "Landroid/content/res/TypedArray;" "recycle" "()V")))))
  (:method "parseBundleExtras" "(Landroid/content/res/XmlResourceParser;Landroid/os/Bundle;)V"
      (parser out-bundle) (:public)
    (let ((outer-depth (dex-invoke-interface parser "Landroid/content/res/XmlResourceParser;" "getDepth" "()I")))
      (let ((type 0))
        (java-loop ((and
                      (dex-if-ne
                        (setq type (dex-invoke-interface parser "Landroid/content/res/XmlResourceParser;"
                                     "next" "()I"))
                        (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I"))
                      (or
                        (dex-if-ne type (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))
                        (dex-if-gt
                          (dex-invoke-interface parser "Landroid/content/res/XmlResourceParser;" "getDepth"
                            "()I") outer-depth))))
          (when (dex-if-ne type (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
            (return-from continue))
          (when (dex-if-nez (dex-invoke-virtual
                              (dex-invoke-interface parser "Landroid/content/res/XmlResourceParser;" "getName"
                                "()Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                              (dex-const-string "extra")))
            (dex-invoke-virtual this :self "parseBundleExtra"
              "(Ljava/lang/String;Landroid/util/AttributeSet;Landroid/os/Bundle;)V" (dex-const-string "extra")
              parser out-bundle))
          (let ((depth (dex-invoke-interface parser "Landroid/content/res/XmlResourceParser;" "getDepth" "()I")))
            (java-loop ((and
                          (dex-if-ne
                            (setq type (dex-invoke-interface parser "Landroid/content/res/XmlResourceParser;"
                                         "next" "()I"))
                            (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I"))
                          (or
                            (dex-if-ne type (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))
                            (dex-if-gt
                              (dex-invoke-interface parser "Landroid/content/res/XmlResourceParser;"
                                "getDepth" "()I") depth))))))))))
  (:method "getDrawableForDensity"
      "(IILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;" (id density theme)
      (:public)
    (java-return (dex-invoke-virtual this :self "getDrawable"
                   "(ILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;" id theme)))
  (:method "getFont" "(I)Landroid/graphics/Typeface;" (id) (:public)
    (java-return (dex-sget-object "Landroid/graphics/Typeface;" "DEFAULT" "Landroid/graphics/Typeface;")))
  (:method "getXmlFile" "(Ljava/lang/String;)Landroid/content/res/XmlResourceParser;" (path) ()
    (let ((data (dex-invoke-static "Lsnx/android/Apk;" "read" "(Ljava/lang/String;)[B" path)))
      (when (dex-if-eqz data)
        (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                     (java-string "File " ("Ljava/lang/String;" path)))))
      (java-return (dex-invoke-virtual (java-new "Landroid/content/res/XmlBlock;" "([B)V" data)
                     "Landroid/content/res/XmlBlock;" "newParser" "()Landroid/content/res/XmlResourceParser;"))))
  (:method "getXml" "(I)Landroid/content/res/XmlResourceParser;" (id) (:public)
    (java-return (dex-invoke-virtual this :self "loadXml"
                   "(ILjava/lang/String;)Landroid/content/res/XmlResourceParser;" id (dex-const-string "xml"))))
  (:method "getLayout" "(I)Landroid/content/res/XmlResourceParser;" (id) (:public)
    (java-return (dex-invoke-virtual this :self "loadXml"
                   "(ILjava/lang/String;)Landroid/content/res/XmlResourceParser;" id
                   (dex-const-string "layout"))))
  (:method "getAnimation" "(I)Landroid/content/res/XmlResourceParser;" (id) (:public)
    (java-return (dex-invoke-virtual this :self "loadXml"
                   "(ILjava/lang/String;)Landroid/content/res/XmlResourceParser;" id (dex-const-string "anim"))))
  (:method "loadXml" "(ILjava/lang/String;)Landroid/content/res/XmlResourceParser;" (id kind) ()
    (let ((v (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)))
      (when (and
              (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
              (dex-if-nez (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")))
        (java-return (dex-invoke-virtual this :self "getXmlFile"
                       "(Ljava/lang/String;)Landroid/content/res/XmlResourceParser;"
                       (dex-invoke-interface
                         (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")
                         "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;"))))
      (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                   (java-string "Resource ID #0x"
                     ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                             "(I)Ljava/lang/String;" id)) " (" ("Ljava/lang/String;" kind)
                     ") is not an XML file")))))
  (:method "openRawResource" "(I)Ljava/io/InputStream;" (id) (:public)
    (let ((v (dex-invoke-virtual this :self "value" "(I)Landroid/util/TypedValue;" id)))
      (let ((data (if (and
                        (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                          (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
                        (dex-if-nez (dex-iget-object v "Landroid/util/TypedValue;" "string"
                                      "Ljava/lang/CharSequence;")))
                    (dex-invoke-static "Lsnx/android/Apk;" "read" "(Ljava/lang/String;)[B"
                      (dex-invoke-interface
                        (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")
                        "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;"))
                    0)))
        (when (dex-if-eqz data)
          (dex-throw (dex-invoke-static :self "notFound"
                       "(I)Landroid/content/res/Resources$NotFoundException;" id)))
        (java-return (java-new "Ljava/io/ByteArrayInputStream;" "([B)V" data)))))
  (:method "openRawResource" "(ILandroid/util/TypedValue;)Ljava/io/InputStream;" (id value) (:public)
    (dex-invoke-virtual this :self "getValue" "(ILandroid/util/TypedValue;Z)V" id value 1)
    (java-return (dex-invoke-virtual this :self "openRawResource" "(I)Ljava/io/InputStream;" id)))
  (:method "openRawResourceFd" "(I)Landroid/content/res/AssetFileDescriptor;" (id) (:public)
    (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                 (dex-const-string "snx: openRawResourceFd of a resource"))))
  (:method "getIdentifier" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I"
      (name def-type def-package) (:public)
    (when (dex-if-eqz name) (java-return 0))
    (dex-try
      (java-return (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I" name))
      (:catch ("Ljava/lang/NumberFormatException;") ignored))
    (let ((pkg def-package))
      (let ((type def-type))
        (let ((entry name))
          (when (dex-if-nez (dex-invoke-virtual entry "Ljava/lang/String;" "startsWith"
                              "(Ljava/lang/String;)Z" (dex-const-string "@")))
            (setq entry (dex-invoke-virtual entry "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" 1)))
          (let ((colon (dex-invoke-virtual entry "Ljava/lang/String;" "indexOf" "(I)I" 58)))
            (when (dex-if-gez colon)
              (progn
                (setq pkg (dex-invoke-virtual entry "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;"
                            0 colon))
                (setq entry (dex-invoke-virtual entry "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                              (dex-add-int colon 1)))))
            (let ((slash (dex-invoke-virtual entry "Ljava/lang/String;" "indexOf" "(I)I" 47)))
              (when (dex-if-gez slash)
                (progn
                  (setq type (dex-invoke-virtual entry "Ljava/lang/String;" "substring"
                               "(II)Ljava/lang/String;" 0 slash))
                  (setq entry (dex-invoke-virtual entry "Ljava/lang/String;" "substring"
                                "(I)Ljava/lang/String;" (dex-add-int slash 1)))))
              (java-return (if (dex-if-eqz type)
                             0
                             (dex-invoke-virtual (java-field "assets" "Landroid/content/res/AssetManager;")
                               "Landroid/content/res/AssetManager;" "getResourceIdentifier"
                               "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I" entry type pkg)))))))))
  (:method "getResourceName" "(I)Ljava/lang/String;" (id) (:public)
    (let ((name (dex-invoke-virtual (java-field "assets" "Landroid/content/res/AssetManager;")
                  "Landroid/content/res/AssetManager;" "getResourceName" "(I)Ljava/lang/String;" id)))
      (when (dex-if-eqz name)
        (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                     (java-string "Unable to find resource ID #0x"
                       ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                               "(I)Ljava/lang/String;" id))))))
      (java-return name)))
  (:method "getResourcePackageName" "(I)Ljava/lang/String;" (id) (:public)
    (let ((n (dex-invoke-virtual this :self "getResourceName" "(I)Ljava/lang/String;" id)))
      (java-return (dex-invoke-virtual n "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0
                     (dex-invoke-virtual n "Ljava/lang/String;" "indexOf" "(I)I" 58)))))
  (:method "getResourceTypeName" "(I)Ljava/lang/String;" (id) (:public)
    (let ((n (dex-invoke-virtual this :self "getResourceName" "(I)Ljava/lang/String;" id)))
      (java-return (dex-invoke-virtual n "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;"
                     (dex-add-int (dex-invoke-virtual n "Ljava/lang/String;" "indexOf" "(I)I" 58) 1)
                     (dex-invoke-virtual n "Ljava/lang/String;" "indexOf" "(I)I" 47)))))
  (:method "getResourceEntryName" "(I)Ljava/lang/String;" (id) (:public)
    (let ((n (dex-invoke-virtual this :self "getResourceName" "(I)Ljava/lang/String;" id)))
      (java-return (dex-invoke-virtual n "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                     (dex-add-int (dex-invoke-virtual n "Ljava/lang/String;" "indexOf" "(I)I" 47) 1)))))
  (:method "newTheme" "()Landroid/content/res/Resources$Theme;" () (:public :final)
    (java-return (java-new "Landroid/content/res/Resources$Theme;"
                   "(Landroid/content/res/Resources;Landroid/content/res/Resources;)V" this this)))
  (:method "obtainAttributes" "(Landroid/util/AttributeSet;[I)Landroid/content/res/TypedArray;" (set attrs)
      (:public)
    :form
    (let ((p 0))
      (block method
        (let ((a (dex-invoke-static "Landroid/content/res/TypedArray;" "obtain"
                   "(Landroid/content/res/Resources;I)Landroid/content/res/TypedArray;" this
                   (dex-array-length attrs))))
          (let ((parser (if (java-instance p "Landroid/content/res/XmlBlock$Parser;" set) p 0)))
            (dex-invoke-virtual (java-field "assets" "Landroid/content/res/AssetManager;")
              "Landroid/content/res/AssetManager;" "retrieveAttributes"
              "(Landroid/content/res/XmlBlock$Parser;[I[I[I)Z" parser attrs
              (dex-iget-object a "Landroid/content/res/TypedArray;" "data" "[I")
              (dex-iget-object a "Landroid/content/res/TypedArray;" "indices" "[I"))
            (dex-iput-object a "Landroid/content/res/TypedArray;" "xml"
              "Landroid/content/res/XmlBlock$Parser;" parser)
            (java-return a))))))
  (:method "flushLayoutCache" "()V" () (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CLEANER" "Ljava/lang/ref/Cleaner;"
      (dex-invoke-static "Ljava/lang/ref/Cleaner;" "create" "()Ljava/lang/ref/Cleaner;"))
    (dex-sput-object :self "ALL" "Ljava/util/WeakHashMap;" (java-new "Ljava/util/WeakHashMap;" "()V"))))
(java-class "Landroid/content/res/Resources$NotFoundException;"
  (:super "Ljava/lang/RuntimeException;" :access (:public :static)
    :source "android/content/res/Resources.java" :outer "Landroid/content/res/Resources;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "(Ljava/lang/String;)V" name))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Exception;)V" (name cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" name cause)))
(java-class "Landroid/content/res/Resources$Theme;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/content/res/Resources.java"
    :outer "Landroid/content/res/Resources;")
  (:field "this$0" "Landroid/content/res/Resources;" (:final :synthetic))
  (:field "handle" "J" (:private :final))
  (:method "<init>" "(Landroid/content/res/Resources;Landroid/content/res/Resources;)V" (%outer owner)
      (:constructor)
    (java-set-field "this$0" "Landroid/content/res/Resources;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handle" "J"
      (dex-invoke-virtual
        (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
          "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
        "Landroid/content/res/AssetManager;" "createTheme" "()J"))
    (dex-invoke-virtual
      (dex-sget-object "Landroid/content/res/Resources;" "CLEANER" "Ljava/lang/ref/Cleaner;")
      "Ljava/lang/ref/Cleaner;" "register"
      "(Ljava/lang/Object;Ljava/lang/Runnable;)Ljava/lang/ref/Cleaner$Cleanable;" this
      (java-new "Landroid/content/res/Resources$Theme$Release;" "(Landroid/content/res/AssetManager;J)V"
        (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
          "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
        (java-field "handle" "J"))))
  (:method "handle" "()J" () () (java-return (java-field "handle" "J")))
  (:method "applyStyle" "(IZ)V" (res-id force) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
        "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
      "Landroid/content/res/AssetManager;" "applyStyle" "(JIZ)V" (java-field "handle" "J") res-id force))
  (:method "setTo" "(Landroid/content/res/Resources$Theme;)V" (other) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
        "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
      "Landroid/content/res/AssetManager;" "copyTheme" "(JJ)V" (java-field "handle" "J")
      (dex-iget-wide other :self "handle" "J")))
  (:method "getResources" "()Landroid/content/res/Resources;" () (:public)
    (java-return (java-field "this$0" "Landroid/content/res/Resources;")))
  (:method "rebase" "()V" () (:public)
    (let ((styles (dex-invoke-virtual
                    (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
                      "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
                    "Landroid/content/res/AssetManager;" "getThemeStyles" "(J)[I" (java-field "handle" "J"))))
      (dex-invoke-virtual
        (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
          "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
        "Landroid/content/res/AssetManager;" "clearTheme" "(J)V" (java-field "handle" "J"))
      (let* ((i 0))
        (java-loop ((and (dex-if-nez styles) (dex-if-lt i (dex-array-length styles)))
                    (setq i (dex-add-int i 2)))
          (dex-invoke-virtual
            (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
              "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
            "Landroid/content/res/AssetManager;" "applyStyle" "(JIZ)V" (java-field "handle" "J")
            (dex-aget styles i) (b2i (dex-if-nez (dex-aget styles (dex-add-int i 1)))))))))
  (:method "rebase" "(Landroid/content/res/Resources$Theme;)V" (other) (:public)
    (dex-invoke-virtual this :self "setTo" "(Landroid/content/res/Resources$Theme;)V" other))
  (:method "resolveAttribute" "(ILandroid/util/TypedValue;Z)Z" (resid out-value resolve-refs) (:public)
    (java-return (dex-invoke-virtual
                   (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
                     "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
                   "Landroid/content/res/AssetManager;" "getThemeValue" "(JILandroid/util/TypedValue;Z)Z"
                   (java-field "handle" "J") resid out-value resolve-refs)))
  (:method "obtainStyledAttributes" "([I)Landroid/content/res/TypedArray;" (attrs) (:public)
    (java-return (dex-invoke-virtual this :self "obtainStyledAttributes"
                   "(Landroid/util/AttributeSet;[III)Landroid/content/res/TypedArray;" 0 attrs 0 0)))
  (:method "obtainStyledAttributes" "(I[I)Landroid/content/res/TypedArray;" (res-id attrs) (:public)
    (java-return (dex-invoke-virtual this :self "obtainStyledAttributes"
                   "(Landroid/util/AttributeSet;[III)Landroid/content/res/TypedArray;" 0 attrs 0 res-id)))
  (:method "obtainStyledAttributes" "(Landroid/util/AttributeSet;[III)Landroid/content/res/TypedArray;"
      (set attrs def-style-attr def-style-res) (:public)
    :form
    (let ((p 0))
      (block method
        (let ((a (dex-invoke-static "Landroid/content/res/TypedArray;" "obtain"
                   "(Landroid/content/res/Resources;I)Landroid/content/res/TypedArray;"
                   (java-field "this$0" "Landroid/content/res/Resources;") (dex-array-length attrs))))
          (let ((parser (if (java-instance p "Landroid/content/res/XmlBlock$Parser;" set) p 0)))
            (dex-invoke-virtual
              (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
                "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
              "Landroid/content/res/AssetManager;" "applyStyle"
              "(JLandroid/content/res/XmlBlock$Parser;II[I[I[I)V" (java-field "handle" "J") parser
              def-style-attr def-style-res attrs
              (dex-iget-object a "Landroid/content/res/TypedArray;" "data" "[I")
              (dex-iget-object a "Landroid/content/res/TypedArray;" "indices" "[I"))
            (dex-iput-object a "Landroid/content/res/TypedArray;" "theme" :self this)
            (dex-iput-object a "Landroid/content/res/TypedArray;" "xml"
              "Landroid/content/res/XmlBlock$Parser;" parser)
            (java-return a))))))
  (:method "resolveAttributes" "([I[I)Landroid/content/res/TypedArray;" (values attrs) (:public)
    (let ((a (dex-invoke-static "Landroid/content/res/TypedArray;" "obtain"
               "(Landroid/content/res/Resources;I)Landroid/content/res/TypedArray;"
               (java-field "this$0" "Landroid/content/res/Resources;") (dex-array-length attrs))))
      (dex-invoke-virtual
        (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
          "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
        "Landroid/content/res/AssetManager;" "resolveAttrs" "(JII[I[I[I[I)Z" (java-field "handle" "J") 0 0
        values attrs (dex-iget-object a "Landroid/content/res/TypedArray;" "data" "[I")
        (dex-iget-object a "Landroid/content/res/TypedArray;" "indices" "[I"))
      (dex-iput-object a "Landroid/content/res/TypedArray;" "theme" :self this)
      (java-return a)))
  (:method "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" (id) (:public)
    (java-return (dex-invoke-virtual (java-field "this$0" "Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getDrawable"
                   "(ILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;" id this)))
  (:method "getChangingConfigurations" "()I" () (:public) (java-return 0))
  (:method "getExplicitStyle" "(Landroid/util/AttributeSet;)I" (set) (:public)
    (java-return (if (dex-if-nez set)
                   (dex-invoke-interface set "Landroid/util/AttributeSet;" "getStyleAttribute" "()I")
                   0)))
  (:method "getAttributeResolutionStack" "(III)[I" (def-style-attr def-style-res explicit-style-res) (:public)
    (java-return (dex-new-array "[I" 0)))
  (:method "dump" "(ILjava/lang/String;Ljava/lang/String;)V" (priority tag prefix) (:public))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (let ((styles (dex-invoke-virtual
                    (dex-iget-object (java-field "this$0" "Landroid/content/res/Resources;")
                      "Landroid/content/res/Resources;" "assets" "Landroid/content/res/AssetManager;")
                    "Landroid/content/res/AssetManager;" "getThemeStyles" "(J)[I" (java-field "handle" "J"))))
      (let ((b (java-new "Ljava/lang/StringBuilder;" "(Ljava/lang/String;)V" (dex-const-string "Theme{"))))
        (let* ((i 0))
          (java-loop ((and (dex-if-nez styles) (dex-if-lt i (dex-array-length styles)))
                      (setq i (dex-add-int i 2)))
            (dex-invoke-virtual
              (dex-invoke-virtual
                (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                  (if (dex-if-gtz i) (dex-const-string ", ") (dex-const-string "")))
                "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                (dex-const-string "0x")) "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
              (dex-invoke-static "Ljava/lang/Integer;" "toHexString" "(I)Ljava/lang/String;"
                (dex-aget styles i)))))
        (java-return (dex-invoke-virtual
                       (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                         "(C)Ljava/lang/StringBuilder;" 125) "Ljava/lang/StringBuilder;" "toString"
                       "()Ljava/lang/String;"))))))
(java-class "Landroid/content/res/Resources$Theme$Release;"
  (:super "Ljava/lang/Record;" :interfaces ("Ljava/lang/Runnable;") :access (:private :static :final)
    :source "android/content/res/Resources.java" :outer "Landroid/content/res/Resources$Theme;")
  (:field "assets" "Landroid/content/res/AssetManager;" (:private :final))
  (:field "handle" "J" (:private :final))
  (:method "<init>" "(Landroid/content/res/AssetManager;J)V" (assets handle) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Record;" "<init>" "()V"))
  (:method "run" "()V" () (:public)
    (dex-invoke-virtual (java-field "assets" "Landroid/content/res/AssetManager;")
      "Landroid/content/res/AssetManager;" "destroyTheme" "(J)V" (java-field "handle" "J"))))
(java-class "Landroid/content/res/TypedArray;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/AutoCloseable;") :access (:public)
    :source "android/content/res/TypedArray.java")
  (:field "STYLE_NUM_ENTRIES" "I" (:static :final) 7)
  (:field "STYLE_TYPE" "I" (:static :final) 0)
  (:field "STYLE_DATA" "I" (:static :final) 1)
  (:field "STYLE_ASSET_COOKIE" "I" (:static :final) 2)
  (:field "STYLE_RESOURCE_ID" "I" (:static :final) 3)
  (:field "STYLE_CHANGING_CONFIGURATIONS" "I" (:static :final) 4)
  (:field "STYLE_DENSITY" "I" (:static :final) 5)
  (:field "STYLE_SOURCE_RESOURCE_ID" "I" (:static :final) 6)
  (:field "resources" "Landroid/content/res/Resources;" (:private :final))
  (:field "data" "[I" (:final))
  (:field "indices" "[I" (:final))
  (:field "length" "I" (:private :final))
  (:field "theme" "Landroid/content/res/Resources$Theme;")
  (:field "xml" "Landroid/content/res/XmlBlock$Parser;")
  (:field "recycled" "Z" (:private))
  (:method "<init>" "(Landroid/content/res/Resources;I)V" (resources length) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "resources" "Landroid/content/res/Resources;" resources)
    (java-set-field "length" "I" length)
    (java-set-field "data" "[I"
      (dex-new-array "[I" (dex-mul-int length (dex-sget :self "STYLE_NUM_ENTRIES" "I"))))
    (java-set-field "indices" "[I" (dex-new-array "[I" (dex-add-int length 1))))
  (:method "obtain" "(Landroid/content/res/Resources;I)Landroid/content/res/TypedArray;" (res length)
      (:static)
    (java-return (java-new :self "(Landroid/content/res/Resources;I)V" res length)))
  (:method "at" "(I)I" (index) (:private)
    (when (dex-if-nez (java-field "recycled" "Z"))
      (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Cannot make calls to a recycled instance!"))))
    (java-return (dex-mul-int index (dex-sget :self "STYLE_NUM_ENTRIES" "I"))))
  (:method "length" "()I" () (:public) (java-return (java-field "length" "I")))
  (:method "getIndexCount" "()I" () (:public) (java-return (dex-aget (java-field "indices" "[I") 0)))
  (:method "getIndex" "(I)I" (at) (:public)
    (java-return (dex-aget (java-field "indices" "[I") (dex-add-int 1 at))))
  (:method "getResources" "()Landroid/content/res/Resources;" () (:public)
    (java-return (java-field "resources" "Landroid/content/res/Resources;")))
  (:method "getType" "(I)I" (index) (:public)
    (java-return (dex-aget (java-field "data" "[I")
                   (dex-add-int (dex-invoke-direct this :self "at" "(I)I" index)
                     (dex-sget :self "STYLE_TYPE" "I")))))
  (:method "hasValue" "(I)Z" (index) (:public)
    (java-return (b2i (dex-if-ne
                        (dex-aget (java-field "data" "[I")
                          (dex-add-int (dex-invoke-direct this :self "at" "(I)I" index)
                            (dex-sget :self "STYLE_TYPE" "I")))
                        (dex-sget "Landroid/util/TypedValue;" "TYPE_NULL" "I")))))
  (:method "hasValueOrEmpty" "(I)Z" (index) (:public)
    (let ((i (dex-invoke-direct this :self "at" "(I)I" index)))
      (java-return (b2i (or
                          (dex-if-ne
                            (dex-aget (java-field "data" "[I")
                              (dex-add-int i (dex-sget :self "STYLE_TYPE" "I")))
                            (dex-sget "Landroid/util/TypedValue;" "TYPE_NULL" "I"))
                          (dex-if-eq
                            (dex-aget (java-field "data" "[I")
                              (dex-add-int i (dex-sget :self "STYLE_DATA" "I")))
                            (dex-sget "Landroid/util/TypedValue;" "DATA_NULL_EMPTY" "I")))))))
  (:method "getChangingConfigurations" "()I" () (:public)
    (let ((c 0))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (java-field "length" "I")) (setq i (dex-add-int i 1)))
          (setq c (dex-or-int c (dex-aget (java-field "data" "[I")
                                  (dex-add-int (dex-mul-int i (dex-sget :self "STYLE_NUM_ENTRIES" "I"))
                                    (dex-sget :self "STYLE_CHANGING_CONFIGURATIONS" "I")))))))
      (java-return c)))
  (:method "getSourceResourceId" "(II)I" (index def) (:public)
    (let ((r (dex-aget (java-field "data" "[I")
               (dex-add-int (dex-invoke-direct this :self "at" "(I)I" index)
                 (dex-sget :self "STYLE_SOURCE_RESOURCE_ID" "I")))))
      (java-return (if (dex-if-nez r) r def))))
  (:method "value" "(ILandroid/util/TypedValue;)Z" (index out) (:private)
    (let ((i (dex-invoke-direct this :self "at" "(I)I" index)))
      (let ((type (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_TYPE" "I")))))
        (when (dex-if-eq type (dex-sget "Landroid/util/TypedValue;" "TYPE_NULL" "I")) (java-return 0))
        (dex-iput out "Landroid/util/TypedValue;" "type" "I" type)
        (dex-iput out "Landroid/util/TypedValue;" "data" "I"
          (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_DATA" "I"))))
        (dex-iput out "Landroid/util/TypedValue;" "assetCookie" "I"
          (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_ASSET_COOKIE" "I"))))
        (dex-iput out "Landroid/util/TypedValue;" "resourceId" "I"
          (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_RESOURCE_ID" "I"))))
        (dex-iput out "Landroid/util/TypedValue;" "changingConfigurations" "I"
          (dex-aget (java-field "data" "[I")
            (dex-add-int i (dex-sget :self "STYLE_CHANGING_CONFIGURATIONS" "I"))))
        (dex-iput out "Landroid/util/TypedValue;" "density" "I"
          (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_DENSITY" "I"))))
        (dex-iput out "Landroid/util/TypedValue;" "sourceResourceId" "I"
          (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_SOURCE_RESOURCE_ID" "I"))))
        (dex-iput-object out "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;"
          (if (dex-if-eq type (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
            (dex-invoke-direct this :self "string" "(II)Ljava/lang/CharSequence;"
              (dex-iget out "Landroid/util/TypedValue;" "assetCookie" "I")
              (dex-iget out "Landroid/util/TypedValue;" "data" "I"))
            0))
        (when (and
                (dex-if-eq type (dex-sget "Landroid/util/TypedValue;" "TYPE_REFERENCE" "I"))
                (dex-if-nez (dex-iget out "Landroid/util/TypedValue;" "data" "I")))
          (dex-try
            (let ((r (java-new "Landroid/util/TypedValue;" "()V")))
              (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                "Landroid/content/res/Resources;" "getValue" "(ILandroid/util/TypedValue;Z)V"
                (dex-iget out "Landroid/util/TypedValue;" "data" "I") r 1)
              (dex-iput out "Landroid/util/TypedValue;" "type" "I"
                (dex-iget r "Landroid/util/TypedValue;" "type" "I"))
              (dex-iput out "Landroid/util/TypedValue;" "data" "I"
                (dex-iget r "Landroid/util/TypedValue;" "data" "I"))
              (dex-iput-object out "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;"
                (dex-iget-object r "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;"))
              (dex-iput out "Landroid/util/TypedValue;" "assetCookie" "I"
                (dex-iget r "Landroid/util/TypedValue;" "assetCookie" "I"))
              (dex-iput out "Landroid/util/TypedValue;" "density" "I"
                (dex-iget r "Landroid/util/TypedValue;" "density" "I")))
            (:catch ("Landroid/content/res/Resources$NotFoundException;") e)))
        (java-return 1))))
  (:method "string" "(II)Ljava/lang/CharSequence;" (cookie index) (:private)
    (when (dex-if-ltz cookie)
      (java-return (if (dex-if-nez (java-field "xml" "Landroid/content/res/XmlBlock$Parser;"))
                     (dex-invoke-virtual
                       (dex-invoke-virtual (java-field "xml" "Landroid/content/res/XmlBlock$Parser;")
                         "Landroid/content/res/XmlBlock$Parser;" "block" "()Landroid/content/res/XmlBlock;")
                       "Landroid/content/res/XmlBlock;" "string" "(I)Ljava/lang/String;" index)
                     0)))
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                     "Landroid/content/res/Resources;" "getAssets" "()Landroid/content/res/AssetManager;")
                   "Landroid/content/res/AssetManager;" "getPooledString" "(II)Ljava/lang/String;" cookie
                   index)))
  (:method "getValue" "(ILandroid/util/TypedValue;)Z" (index out) (:public)
    (java-return (dex-invoke-direct this :self "value" "(ILandroid/util/TypedValue;)Z" index out)))
  (:method "peekValue" "(I)Landroid/util/TypedValue;" (index) (:public)
    (let ((v (java-new "Landroid/util/TypedValue;" "()V")))
      (java-return (if (dex-if-nez (dex-invoke-direct this :self "value" "(ILandroid/util/TypedValue;)Z" index
                                     v))
                     v
                     0))))
  (:method "getText" "(I)Ljava/lang/CharSequence;" (index) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v) (java-return 0))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
        (java-return (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")))
      (java-return (dex-invoke-virtual v "Landroid/util/TypedValue;" "coerceToString"
                     "()Ljava/lang/CharSequence;"))))
  (:method "getString" "(I)Ljava/lang/String;" (index) (:public)
    (let ((s (dex-invoke-virtual this :self "getText" "(I)Ljava/lang/CharSequence;" index)))
      (java-return (if (dex-if-nez s)
                     (dex-invoke-interface s "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")
                     0))))
  (:method "getNonResourceString" "(I)Ljava/lang/String;" (index) (:public)
    (let ((i (dex-invoke-direct this :self "at" "(I)I" index)))
      (java-return (if (and
                         (dex-if-eq
                           (dex-aget (java-field "data" "[I")
                             (dex-add-int i (dex-sget :self "STYLE_TYPE" "I")))
                           (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
                         (dex-if-ltz (dex-aget (java-field "data" "[I")
                                       (dex-add-int i (dex-sget :self "STYLE_ASSET_COOKIE" "I")))))
                     (dex-invoke-virtual this :self "getString" "(I)Ljava/lang/String;" index)
                     0))))
  (:method "getNonConfigurationString" "(II)Ljava/lang/String;" (index allowed-changing-configs) (:public)
    (java-return (dex-invoke-virtual this :self "getString" "(I)Ljava/lang/String;" index)))
  (:method "getBoolean" "(IZ)Z" (index def) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v) (java-return def))
      (when (and
              (dex-if-ge (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_INT" "I"))
              (dex-if-le (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_INT" "I")))
        (java-return (b2i (dex-if-nez (dex-iget v "Landroid/util/TypedValue;" "data" "I")))))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
        (java-return (dex-invoke-static "Ljava/lang/Boolean;" "parseBoolean" "(Ljava/lang/String;)Z"
                       (dex-invoke-static "Ljava/lang/String;" "valueOf"
                         "(Ljava/lang/Object;)Ljava/lang/String;"
                         (dex-iget-object v "Landroid/util/TypedValue;" "string" "Ljava/lang/CharSequence;")))))
      (java-return def)))
  (:method "getInt" "(II)I" (index def) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v) (java-return def))
      (when (and
              (dex-if-ge (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_INT" "I"))
              (dex-if-le (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_INT" "I")))
        (java-return (dex-iget v "Landroid/util/TypedValue;" "data" "I")))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
        (dex-try
          (java-return (dex-invoke-virtual
                         (dex-invoke-static "Ljava/lang/Integer;" "decode"
                           "(Ljava/lang/String;)Ljava/lang/Integer;"
                           (dex-invoke-static "Ljava/lang/String;" "valueOf"
                             "(Ljava/lang/Object;)Ljava/lang/String;"
                             (dex-iget-object v "Landroid/util/TypedValue;" "string"
                               "Ljava/lang/CharSequence;"))) "Ljava/lang/Integer;" "intValue" "()I"))
          (:catch ("Ljava/lang/NumberFormatException;") e (java-return def))))
      (java-return def)))
  (:method "getInteger" "(II)I" (index def) (:public)
    (java-return (dex-invoke-virtual this :self "getInt" "(II)I" index def)))
  (:method "getFloat" "(IF)F" (index def) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v) (java-return def))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_FLOAT" "I"))
        (java-return (dex-invoke-virtual v "Landroid/util/TypedValue;" "getFloat" "()F")))
      (when (and
              (dex-if-ge (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_INT" "I"))
              (dex-if-le (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_INT" "I")))
        (java-return (dex-int-to-float (dex-iget v "Landroid/util/TypedValue;" "data" "I"))))
      (java-return def)))
  (:method "getColor" "(II)I" (index def) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v) (java-return def))
      (when (and
              (dex-if-ge (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_INT" "I"))
              (dex-if-le (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_INT" "I")))
        (java-return (dex-iget v "Landroid/util/TypedValue;" "data" "I")))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
        (java-return (dex-invoke-virtual
                       (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                         "Landroid/content/res/Resources;" "loadColorStateList"
                         "(Landroid/util/TypedValue;ILandroid/content/res/Resources$Theme;)Landroid/content/res/ColorStateList;"
                         v (dex-iget v "Landroid/util/TypedValue;" "resourceId" "I")
                         (java-field "theme" "Landroid/content/res/Resources$Theme;"))
                       "Landroid/content/res/ColorStateList;" "getDefaultColor" "()I")))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_ATTRIBUTE" "I"))
        (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                     (java-string "Failed to resolve attribute at index " ("I" index) ": "
                       ("Ljava/lang/Object;" v)))))
      (java-return def)))
  (:method "getColorStateList" "(I)Landroid/content/res/ColorStateList;" (index) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v) (java-return 0))
      (java-return (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                     "Landroid/content/res/Resources;" "loadColorStateList"
                     "(Landroid/util/TypedValue;ILandroid/content/res/Resources$Theme;)Landroid/content/res/ColorStateList;"
                     v (dex-iget v "Landroid/util/TypedValue;" "resourceId" "I")
                     (java-field "theme" "Landroid/content/res/Resources$Theme;")))))
  (:method "getDimension" "(IF)F" (index def) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v) (java-return def))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_DIMENSION" "I"))
        (java-return (dex-invoke-static "Landroid/util/TypedValue;" "complexToDimension"
                       "(ILandroid/util/DisplayMetrics;)F" (dex-iget v "Landroid/util/TypedValue;" "data" "I")
                       (dex-invoke-direct this :self "metrics" "()Landroid/util/DisplayMetrics;"))))
      (java-return def)))
  (:method "getDimensionPixelOffset" "(II)I" (index def) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v) (java-return def))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_DIMENSION" "I"))
        (java-return (dex-invoke-static "Landroid/util/TypedValue;" "complexToDimensionPixelOffset"
                       "(ILandroid/util/DisplayMetrics;)I" (dex-iget v "Landroid/util/TypedValue;" "data" "I")
                       (dex-invoke-direct this :self "metrics" "()Landroid/util/DisplayMetrics;"))))
      (java-return def)))
  (:method "getDimensionPixelSize" "(II)I" (index def) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v) (java-return def))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_DIMENSION" "I"))
        (java-return (dex-invoke-static "Landroid/util/TypedValue;" "complexToDimensionPixelSize"
                       "(ILandroid/util/DisplayMetrics;)I" (dex-iget v "Landroid/util/TypedValue;" "data" "I")
                       (dex-invoke-direct this :self "metrics" "()Landroid/util/DisplayMetrics;"))))
      (java-return def)))
  (:method "getLayoutDimension" "(ILjava/lang/String;)I" (index name) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v)
        (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                     (java-string
                       ("Ljava/lang/String;" (dex-invoke-virtual this :self "getPositionDescription"
                                               "()Ljava/lang/String;")) ": You must supply a "
                       ("Ljava/lang/String;" name) " attribute."))))
      (java-return (dex-invoke-virtual this :self "getLayoutDimension" "(II)I" index 0))))
  (:method "getLayoutDimension" "(II)I" (index def) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (when (dex-if-eqz v) (java-return def))
      (when (and
              (dex-if-ge (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_INT" "I"))
              (dex-if-le (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_INT" "I")))
        (java-return (dex-iget v "Landroid/util/TypedValue;" "data" "I")))
      (when (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
              (dex-sget "Landroid/util/TypedValue;" "TYPE_DIMENSION" "I"))
        (java-return (dex-invoke-static "Landroid/util/TypedValue;" "complexToDimensionPixelSize"
                       "(ILandroid/util/DisplayMetrics;)I" (dex-iget v "Landroid/util/TypedValue;" "data" "I")
                       (dex-invoke-direct this :self "metrics" "()Landroid/util/DisplayMetrics;"))))
      (java-return def)))
  (:method "getFraction" "(IIIF)F" (index base pbase def) (:public)
    (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
      (java-return (if (and
                         (dex-if-nez v)
                         (dex-if-eq (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                           (dex-sget "Landroid/util/TypedValue;" "TYPE_FRACTION" "I")))
                     (dex-invoke-static "Landroid/util/TypedValue;" "complexToFraction" "(IFF)F"
                       (dex-iget v "Landroid/util/TypedValue;" "data" "I") (dex-int-to-float base)
                       (dex-int-to-float pbase))
                     def))))
  (:method "getResourceId" "(II)I" (index def) (:public)
    (let ((i (dex-invoke-direct this :self "at" "(I)I" index)))
      (when (dex-if-eq (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_TYPE" "I")))
              (dex-sget "Landroid/util/TypedValue;" "TYPE_NULL" "I"))
        (java-return def))
      (let ((r (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_RESOURCE_ID" "I")))))
        (when (dex-if-nez r) (java-return r))
        (java-return (if (dex-if-eq
                           (dex-aget (java-field "data" "[I")
                             (dex-add-int i (dex-sget :self "STYLE_TYPE" "I")))
                           (dex-sget "Landroid/util/TypedValue;" "TYPE_REFERENCE" "I"))
                       (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_DATA" "I")))
                       def)))))
  (:method "getThemeAttributeId" "(II)I" (index def) (:public)
    (let ((i (dex-invoke-direct this :self "at" "(I)I" index)))
      (java-return (if (dex-if-eq
                         (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_TYPE" "I")))
                         (dex-sget "Landroid/util/TypedValue;" "TYPE_ATTRIBUTE" "I"))
                     (dex-aget (java-field "data" "[I") (dex-add-int i (dex-sget :self "STYLE_DATA" "I")))
                     def))))
  (:method "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" (index) (:public)
    (let ((id (dex-invoke-virtual this :self "getResourceId" "(II)I" index 0)))
      (when (dex-if-nez id)
        (java-return (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                       "Landroid/content/res/Resources;" "getDrawable"
                       "(ILandroid/content/res/Resources$Theme;)Landroid/graphics/drawable/Drawable;" id
                       (java-field "theme" "Landroid/content/res/Resources$Theme;"))))
      (let ((v (dex-invoke-virtual this :self "peekValue" "(I)Landroid/util/TypedValue;" index)))
        (when (and
                (and
                  (dex-if-nez v)
                  (dex-if-ge (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                    (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_COLOR_INT" "I")))
                (dex-if-le (dex-iget v "Landroid/util/TypedValue;" "type" "I")
                  (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_COLOR_INT" "I")))
          (java-return (java-new "Landroid/graphics/drawable/ColorDrawable;" "(I)V"
                         (dex-iget v "Landroid/util/TypedValue;" "data" "I"))))
        (java-return 0))))
  (:method "getFont" "(I)Landroid/graphics/Typeface;" (index) (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual this :self "hasValue" "(I)Z" index))
                   (dex-sget-object "Landroid/graphics/Typeface;" "DEFAULT" "Landroid/graphics/Typeface;")
                   0)))
  (:method "getTextArray" "(I)[Ljava/lang/CharSequence;" (index) (:public)
    (let ((id (dex-invoke-virtual this :self "getResourceId" "(II)I" index 0)))
      (java-return (if (dex-if-nez id)
                     (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                       "Landroid/content/res/Resources;" "getTextArray" "(I)[Ljava/lang/CharSequence;" id)
                     0))))
  (:method "metrics" "()Landroid/util/DisplayMetrics;" () (:private)
    (java-return (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getDisplayMetrics" "()Landroid/util/DisplayMetrics;")))
  (:method "getPositionDescription" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-nez (java-field "xml" "Landroid/content/res/XmlBlock$Parser;"))
                   (dex-invoke-virtual (java-field "xml" "Landroid/content/res/XmlBlock$Parser;")
                     "Landroid/content/res/XmlBlock$Parser;" "getPositionDescription" "()Ljava/lang/String;")
                   (dex-const-string "<internal>"))))
  (:method "recycle" "()V" () (:public) (java-set-field "recycled" "Z" 1))
  (:method "close" "()V" () (:public) (dex-invoke-virtual this :self "recycle" "()V"))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "TypedArray{length=" ("I" (java-field "length" "I")) " values="
                   ("I" (dex-aget (java-field "indices" "[I") 0)) "}"))))
(java-class "Landroid/content/res/XmlBlock;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/AutoCloseable;") :access (:public :final)
    :source "android/content/res/XmlBlock.java")
  (:field "handle" "J" (:private))
  (:field "strings" "[Ljava/lang/String;" (:private :final))
  (:method "<init>" "([B)V" (data) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handle" "J" (dex-invoke-static :self "nativeCreate" "([B)J" data))
    (when (dex-if-eqz (dex-cmp-long (java-field "handle" "J") (dex-int-to-long 0)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "not compiled XML"))))
    (java-set-field "strings" "[Ljava/lang/String;"
      (dex-new-array "[Ljava/lang/String;"
        (dex-invoke-static :self "nativeStringCount" "(J)I" (java-field "handle" "J")))))
  (:method "string" "(I)Ljava/lang/String;" (index) (:public)
    (when (or
            (dex-if-ltz index)
            (dex-if-ge index (dex-array-length (java-field "strings" "[Ljava/lang/String;"))))
      (java-return 0))
    (let ((s (dex-aget-object (java-field "strings" "[Ljava/lang/String;") index)))
      (when (dex-if-eqz s)
        (let* ((%array-1 (java-field "strings" "[Ljava/lang/String;")) (%index-2 index))
          (dex-aput-object %array-1 %index-2
            (setq s (dex-invoke-static :self "nativeGetString" "(JI)Ljava/lang/String;"
                      (java-field "handle" "J") index)))))
      (java-return s)))
  (:method "newParser" "()Landroid/content/res/XmlResourceParser;" () (:public)
    (java-return (java-new "Landroid/content/res/XmlBlock$Parser;"
                   "(Landroid/content/res/XmlBlock;Landroid/content/res/XmlBlock;)V" this this)))
  (:method "close" "()V" () (:public :synchronized)
    (when (dex-if-nez (dex-cmp-long (java-field "handle" "J") (dex-int-to-long 0)))
      (dex-invoke-static :self "nativeDestroy" "(J)V" (java-field "handle" "J")))
    (java-set-field "handle" "J" (dex-int-to-long 0)))
  (:method "coerce" "(II)Ljava/lang/String;" (type data) (:static)
    (java-return (dex-invoke-static "Landroid/util/TypedValue;" "coerceToString" "(II)Ljava/lang/String;" type
                   data)))
  (:todo "nativeCreate" "([B)J" (data) (:private :static :native))
  (:todo "nativeStringCount" "(J)I" (block) (:private :static :native))
  (:todo "nativeGetString" "(JI)Ljava/lang/String;" (block index) (:private :static :native))
  (:todo "nativeDestroy" "(J)V" (block) (:private :static :native))
  (:todo "nativeCreateParseState" "(J)J" (block) (:private :static :native))
  (:todo "nativeDestroyParseState" "(J)V" (state) (:private :static :native))
  (:todo "nativeNext" "(J)I" (state) (:private :static :native))
  (:todo "nativeGetDepth" "(J)I" (state) (:private :static :native))
  (:todo "nativeGetLineNumber" "(J)I" (state) (:private :static :native))
  (:todo "nativeGetNamespace" "(J)I" (state) (:private :static :native))
  (:todo "nativeGetName" "(J)I" (state) (:private :static :native))
  (:todo "nativeGetText" "(J)I" (state) (:private :static :native))
  (:todo "nativeGetAttributeCount" "(J)I" (state) (:private :static :native))
  (:todo "nativeGetAttributeNamespace" "(JI)I" (state index) (:private :static :native))
  (:todo "nativeGetAttributeName" "(JI)I" (state index) (:private :static :native))
  (:todo "nativeGetAttributeResource" "(JI)I" (state index) (:private :static :native))
  (:todo "nativeGetAttributeDataType" "(JI)I" (state index) (:private :static :native))
  (:todo "nativeGetAttributeData" "(JI)I" (state index) (:private :static :native))
  (:todo "nativeGetAttributeStringValue" "(JI)I" (state index) (:private :static :native))
  (:todo "nativeGetAttributeIndex" "(JLjava/lang/String;Ljava/lang/String;)I" (state namespace name)
    (:private :static :native))
  (:todo "nativeGetIdAttribute" "(J)I" (state) (:private :static :native))
  (:todo "nativeGetClassAttribute" "(J)I" (state) (:private :static :native))
  (:todo "nativeGetStyleAttribute" "(J)I" (state) (:private :static :native)))
(java-class "Landroid/content/res/XmlBlock$Parser;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/content/res/XmlResourceParser;")
    :access (:public :final) :source "android/content/res/XmlBlock.java"
    :outer "Landroid/content/res/XmlBlock;")
  (:field "this$0" "Landroid/content/res/XmlBlock;" (:final :synthetic))
  (:field "block" "Landroid/content/res/XmlBlock;" (:private :final))
  (:field "state" "J" (:private))
  (:field "event" "I" (:private))
  (:method "state" "()J" () () (java-return (java-field "state" "J")))
  (:method "block" "()Landroid/content/res/XmlBlock;" () ()
    (java-return (java-field "block" "Landroid/content/res/XmlBlock;")))
  (:method "<init>" "(Landroid/content/res/XmlBlock;Landroid/content/res/XmlBlock;)V" (%outer block)
      (:constructor)
    (java-set-field "this$0" "Landroid/content/res/XmlBlock;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "event" "I" (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_DOCUMENT" "I"))
    (java-set-field "block" "Landroid/content/res/XmlBlock;" block)
    (java-set-field "state" "J"
      (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeCreateParseState" "(J)J"
        (dex-iget-wide block "Landroid/content/res/XmlBlock;" "handle" "J"))))
  (:method "setFeature" "(Ljava/lang/String;Z)V" (name value) (:public)
    (when (and
            (dex-if-nez (dex-invoke-virtual
                          (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "FEATURE_PROCESS_NAMESPACES"
                            "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" name))
            (dex-if-nez value))
      (java-return))
    (when (and
            (dex-if-nez (dex-invoke-virtual
                          (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;"
                            "FEATURE_REPORT_NAMESPACE_ATTRIBUTES" "Ljava/lang/String;") "Ljava/lang/String;"
                          "equals" "(Ljava/lang/Object;)Z" name))
            (dex-if-nez value))
      (java-return))
    (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                 (java-string "unsupported feature: " ("Ljava/lang/String;" name)))))
  (:method "getFeature" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (b2i (or
                        (dex-if-nez (dex-invoke-virtual
                                      (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;"
                                        "FEATURE_PROCESS_NAMESPACES" "Ljava/lang/String;")
                                      "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" name))
                        (dex-if-nez (dex-invoke-virtual
                                      (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;"
                                        "FEATURE_REPORT_NAMESPACE_ATTRIBUTES" "Ljava/lang/String;")
                                      "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" name))))))
  (:method "setProperty" "(Ljava/lang/String;Ljava/lang/Object;)V" (name value) (:public)
    (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                 (dex-const-string "setProperty() not supported"))))
  (:method "getProperty" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public) (java-return 0))
  (:method "setInput" "(Ljava/io/Reader;)V" (in) (:public)
    (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                 (dex-const-string "setInput() not supported"))))
  (:method "setInput" "(Ljava/io/InputStream;Ljava/lang/String;)V" (in encoding) (:public)
    (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                 (dex-const-string "setInput() not supported"))))
  (:method "defineEntityReplacementText" "(Ljava/lang/String;Ljava/lang/String;)V" (name text) (:public)
    (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                 (dex-const-string "defineEntityReplacementText() not supported"))))
  (:method "getNamespacePrefix" "(I)Ljava/lang/String;" (pos) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "()V")))
  (:method "getInputEncoding" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getNamespace" "(Ljava/lang/String;)Ljava/lang/String;" (prefix) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "()V")))
  (:method "getNamespaceCount" "(I)I" (depth) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "()V")))
  (:method "getPositionDescription" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "Binary XML file line #"
                   ("I" (dex-invoke-virtual this :self "getLineNumber" "()I")))))
  (:method "getNamespaceUri" "(I)Ljava/lang/String;" (pos) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "()V")))
  (:method "getColumnNumber" "()I" () (:public) (java-return -1))
  (:method "getDepth" "()I" () (:public)
    (java-return (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetDepth" "(J)I"
                   (java-field "state" "J"))))
  (:method "getText" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "block" "Landroid/content/res/XmlBlock;")
                   "Landroid/content/res/XmlBlock;" "string" "(I)Ljava/lang/String;"
                   (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetText" "(J)I"
                     (java-field "state" "J")))))
  (:method "getLineNumber" "()I" () (:public)
    (java-return (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetLineNumber" "(J)I"
                   (java-field "state" "J"))))
  (:method "getEventType" "()I" () (:public) (java-return (java-field "event" "I")))
  (:method "isWhitespace" "()Z" () (:public)
    (let ((text (dex-invoke-virtual this :self "getText" "()Ljava/lang/String;")))
      (java-return (b2i (or
                          (dex-if-eqz text)
                          (dex-if-nez (dex-invoke-virtual text "Ljava/lang/String;" "isBlank" "()Z")))))))
  (:method "getPrefix" "()Ljava/lang/String;" () (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "()V")))
  (:method "getTextCharacters" "([I)[C" (holder) (:public)
    (let ((text (dex-invoke-virtual this :self "getText" "()Ljava/lang/String;")))
      (when (dex-if-eqz text) (java-return 0))
      (let* ((%array-1 holder) (%index-2 0)) (dex-aput %array-1 %index-2 0))
      (let* ((%array-3 holder) (%index-4 1))
        (dex-aput %array-3 %index-4 (dex-invoke-virtual text "Ljava/lang/String;" "length" "()I")))
      (java-return (dex-invoke-virtual text "Ljava/lang/String;" "toCharArray" "()[C"))))
  (:method "getNamespace" "()Ljava/lang/String;" () (:public)
    (let ((ns (dex-invoke-virtual (java-field "block" "Landroid/content/res/XmlBlock;")
                "Landroid/content/res/XmlBlock;" "string" "(I)Ljava/lang/String;"
                (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetNamespace" "(J)I"
                  (java-field "state" "J")))))
      (java-return (if (dex-if-nez ns) ns (dex-const-string "")))))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "block" "Landroid/content/res/XmlBlock;")
                   "Landroid/content/res/XmlBlock;" "string" "(I)Ljava/lang/String;"
                   (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetName" "(J)I"
                     (java-field "state" "J")))))
  (:method "getAttributeNamespace" "(I)Ljava/lang/String;" (index) (:public)
    (let ((ns (dex-invoke-virtual (java-field "block" "Landroid/content/res/XmlBlock;")
                "Landroid/content/res/XmlBlock;" "string" "(I)Ljava/lang/String;"
                (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeNamespace" "(JI)I"
                  (java-field "state" "J") index))))
      (java-return (if (dex-if-nez ns) ns (dex-const-string "")))))
  (:method "getAttributeName" "(I)Ljava/lang/String;" (index) (:public)
    (java-return (dex-invoke-virtual (java-field "block" "Landroid/content/res/XmlBlock;")
                   "Landroid/content/res/XmlBlock;" "string" "(I)Ljava/lang/String;"
                   (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeName" "(JI)I"
                     (java-field "state" "J") index))))
  (:method "getAttributePrefix" "(I)Ljava/lang/String;" (index) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "()V")))
  (:method "isEmptyElementTag" "()Z" () (:public) (java-return 0))
  (:method "getAttributeCount" "()I" () (:public)
    (java-return (if (dex-if-eq (java-field "event" "I")
                       (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                   (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeCount" "(J)I"
                     (java-field "state" "J"))
                   -1)))
  (:method "getAttributeValue" "(I)Ljava/lang/String;" (index) (:public)
    (let ((raw (dex-invoke-virtual (java-field "block" "Landroid/content/res/XmlBlock;")
                 "Landroid/content/res/XmlBlock;" "string" "(I)Ljava/lang/String;"
                 (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeStringValue" "(JI)I"
                   (java-field "state" "J") index))))
      (when (dex-if-nez raw) (java-return raw))
      (java-return (dex-invoke-static "Landroid/content/res/XmlBlock;" "coerce" "(II)Ljava/lang/String;"
                     (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeDataType" "(JI)I"
                       (java-field "state" "J") index)
                     (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeData" "(JI)I"
                       (java-field "state" "J") index)))))
  (:method "getAttributeType" "(I)Ljava/lang/String;" (index) (:public)
    (java-return (dex-const-string "CDATA")))
  (:method "isAttributeDefault" "(I)Z" (index) (:public) (java-return 0))
  (:method "nextToken" "()I" () (:public) (java-return (dex-invoke-virtual this :self "next" "()I")))
  (:method "getAttributeValue" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (namespace name)
      (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeIndex"
               "(JLjava/lang/String;Ljava/lang/String;)I" (java-field "state" "J") namespace name)))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeValue" "(I)Ljava/lang/String;" i)
                     0))))
  (:method "next" "()I" () (:public)
    (when (dex-if-eqz (dex-cmp-long (java-field "state" "J") (dex-int-to-long 0)))
      (java-return (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I")))
    (java-set-field "event" "I"
      (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeNext" "(J)I" (java-field "state" "J")))
    (java-return (java-field "event" "I")))
  (:method "require" "(ILjava/lang/String;Ljava/lang/String;)V" (type namespace name) (:public)
    (when (or
            (or
              (dex-if-ne type (java-field "event" "I"))
              (and
                (dex-if-nez namespace)
                (not (dex-if-nez (dex-invoke-virtual namespace "Ljava/lang/String;" "equals"
                                   "(Ljava/lang/Object;)Z"
                                   (dex-invoke-virtual this :self "getNamespace" "()Ljava/lang/String;"))))))
            (and
              (dex-if-nez name)
              (not (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                 (dex-invoke-virtual this :self "getName" "()Ljava/lang/String;"))))))
      (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                   (java-string "expected "
                     ("Ljava/lang/String;" (dex-aget-object
                                             (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "TYPES"
                                               "[Ljava/lang/String;") type)) " "
                     ("Ljava/lang/String;" (dex-invoke-virtual this :self "getPositionDescription"
                                             "()Ljava/lang/String;")))))))
  (:method "nextText" "()Ljava/lang/String;" () (:public)
    (when (dex-if-ne (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
      (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                   (java-string
                     ("Ljava/lang/String;" (dex-invoke-virtual this :self "getPositionDescription"
                                             "()Ljava/lang/String;")) ": parser must be on START_TAG"))))
    (let ((e (dex-invoke-virtual this :self "next" "()I")))
      (when (dex-if-eq e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "TEXT" "I"))
        (let ((result (dex-invoke-virtual this :self "getText" "()Ljava/lang/String;")))
          (when (dex-if-ne (dex-invoke-virtual this :self "next" "()I")
                  (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))
            (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                         (java-string
                           ("Ljava/lang/String;" (dex-invoke-virtual this :self "getPositionDescription"
                                                   "()Ljava/lang/String;"))
                           ": text must be followed by END_TAG"))))
          (java-return result)))
      (when (dex-if-eq e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))
        (java-return (dex-const-string "")))
      (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                   (java-string
                     ("Ljava/lang/String;" (dex-invoke-virtual this :self "getPositionDescription"
                                             "()Ljava/lang/String;")) ": parser must be on START_TAG or TEXT")))))
  (:method "nextTag" "()I" () (:public)
    (let ((e (dex-invoke-virtual this :self "next" "()I")))
      (when (and
              (dex-if-eq e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "TEXT" "I"))
              (dex-if-nez (dex-invoke-virtual this :self "isWhitespace" "()Z")))
        (setq e (dex-invoke-virtual this :self "next" "()I")))
      (when (and
              (dex-if-ne e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
              (dex-if-ne e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I")))
        (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;"
                     "(Ljava/lang/String;Lorg/xmlpull/v1/XmlPullParser;Ljava/lang/Throwable;)V"
                     (java-string
                       ("Ljava/lang/String;" (dex-invoke-virtual this :self "getPositionDescription"
                                               "()Ljava/lang/String;")) ": expected start or end tag") this 0)))
      (java-return e)))
  (:method "getAttributeNameResource" "(I)I" (index) (:public)
    (java-return (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeResource" "(JI)I"
                   (java-field "state" "J") index)))
  (:method "getAttributeListValue" "(Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;I)I"
      (namespace attribute options def) (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeIndex"
               "(JLjava/lang/String;Ljava/lang/String;)I" (java-field "state" "J") namespace attribute)))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeListValue" "(I[Ljava/lang/String;I)I" i
                       options def)
                     def))))
  (:method "getAttributeBooleanValue" "(Ljava/lang/String;Ljava/lang/String;Z)Z" (namespace attribute def)
      (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeIndex"
               "(JLjava/lang/String;Ljava/lang/String;)I" (java-field "state" "J") namespace attribute)))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeBooleanValue" "(IZ)Z" i def)
                     def))))
  (:method "getAttributeResourceValue" "(Ljava/lang/String;Ljava/lang/String;I)I" (namespace attribute def)
      (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeIndex"
               "(JLjava/lang/String;Ljava/lang/String;)I" (java-field "state" "J") namespace attribute)))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeResourceValue" "(II)I" i def)
                     def))))
  (:method "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I" (namespace attribute def)
      (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeIndex"
               "(JLjava/lang/String;Ljava/lang/String;)I" (java-field "state" "J") namespace attribute)))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeIntValue" "(II)I" i def)
                     def))))
  (:method "getAttributeUnsignedIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I" (namespace attribute def)
      (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeIndex"
               "(JLjava/lang/String;Ljava/lang/String;)I" (java-field "state" "J") namespace attribute)))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeUnsignedIntValue" "(II)I" i def)
                     def))))
  (:method "getAttributeFloatValue" "(Ljava/lang/String;Ljava/lang/String;F)F" (namespace attribute def)
      (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeIndex"
               "(JLjava/lang/String;Ljava/lang/String;)I" (java-field "state" "J") namespace attribute)))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeFloatValue" "(IF)F" i def)
                     def))))
  (:method "getAttributeListValue" "(I[Ljava/lang/String;I)I" (index options def) (:public)
    (let ((type (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeDataType" "(JI)I"
                  (java-field "state" "J") index)))
      (let ((data (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeData" "(JI)I"
                    (java-field "state" "J") index)))
        (when (dex-if-eq type 3)
          (let ((value (dex-invoke-virtual (java-field "block" "Landroid/content/res/XmlBlock;")
                         "Landroid/content/res/XmlBlock;" "string" "(I)Ljava/lang/String;"
                         (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeStringValue"
                           "(JI)I" (java-field "state" "J") index))))
            (let* ((i 0))
              (java-loop ((and (dex-if-nez options) (dex-if-lt i (dex-array-length options)))
                          (setq i (dex-add-int i 1)))
                (when (dex-if-nez (dex-invoke-virtual (dex-aget-object options i) "Ljava/lang/String;"
                                    "equals" "(Ljava/lang/Object;)Z" value))
                  (java-return i))))
            (java-return def)))
        (java-return (if (and (dex-if-ge type 16) (dex-if-le type 31)) data def)))))
  (:method "getAttributeBooleanValue" "(IZ)Z" (index def) (:public)
    (let ((type (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeDataType" "(JI)I"
                  (java-field "state" "J") index)))
      (java-return (if (and (dex-if-ge type 16) (dex-if-le type 31))
                     (b2i (dex-if-nez (dex-invoke-static "Landroid/content/res/XmlBlock;"
                                        "nativeGetAttributeData" "(JI)I" (java-field "state" "J") index)))
                     def))))
  (:method "getAttributeResourceValue" "(II)I" (index def) (:public)
    (let ((type (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeDataType" "(JI)I"
                  (java-field "state" "J") index)))
      (java-return (if (dex-if-eq type 1)
                     (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeData" "(JI)I"
                       (java-field "state" "J") index)
                     def))))
  (:method "getAttributeIntValue" "(II)I" (index def) (:public)
    (let ((type (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeDataType" "(JI)I"
                  (java-field "state" "J") index)))
      (java-return (if (and (dex-if-ge type 16) (dex-if-le type 31))
                     (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeData" "(JI)I"
                       (java-field "state" "J") index)
                     def))))
  (:method "getAttributeUnsignedIntValue" "(II)I" (index def) (:public)
    (java-return (dex-invoke-virtual this :self "getAttributeIntValue" "(II)I" index def)))
  (:method "getAttributeFloatValue" "(IF)F" (index def) (:public)
    (let ((type (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeDataType" "(JI)I"
                  (java-field "state" "J") index)))
      (java-return (if (dex-if-eq type 4)
                     (dex-invoke-static "Ljava/lang/Float;" "intBitsToFloat" "(I)F"
                       (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeData" "(JI)I"
                         (java-field "state" "J") index))
                     def))))
  (:method "getIdAttribute" "()Ljava/lang/String;" () (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetIdAttribute" "(J)I"
               (java-field "state" "J"))))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeValue" "(I)Ljava/lang/String;" i)
                     0))))
  (:method "getClassAttribute" "()Ljava/lang/String;" () (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetClassAttribute" "(J)I"
               (java-field "state" "J"))))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeValue" "(I)Ljava/lang/String;" i)
                     0))))
  (:method "getIdAttributeResourceValue" "(I)I" (def) (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetIdAttribute" "(J)I"
               (java-field "state" "J"))))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeResourceValue" "(II)I" i def)
                     def))))
  (:method "getStyleAttribute" "()I" () (:public)
    (let ((i (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetStyleAttribute" "(J)I"
               (java-field "state" "J"))))
      (java-return (if (dex-if-gez i)
                     (dex-invoke-virtual this :self "getAttributeResourceValue" "(II)I" i 0)
                     0))))
  (:method "getAttributeDataType" "(I)I" (index) (:public)
    (java-return (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeDataType" "(JI)I"
                   (java-field "state" "J") index)))
  (:method "getAttributeData" "(I)I" (index) (:public)
    (java-return (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeGetAttributeData" "(JI)I"
                   (java-field "state" "J") index)))
  (:method "close" "()V" () (:public :synchronized)
    (when (dex-if-nez (dex-cmp-long (java-field "state" "J") (dex-int-to-long 0)))
      (dex-invoke-static "Landroid/content/res/XmlBlock;" "nativeDestroyParseState" "(J)V"
        (java-field "state" "J")))
    (java-set-field "state" "J" (dex-int-to-long 0))))
(java-class "Landroid/content/res/XmlResourceParser;"
  (:super "Ljava/lang/Object;"
    :interfaces ("Lorg/xmlpull/v1/XmlPullParser;" "Landroid/util/AttributeSet;" "Ljava/lang/AutoCloseable;")
    :access (:public :abstract :interface) :source "android/content/res/XmlResourceParser.java")
  (:method "getAttributeNamespace" "(I)Ljava/lang/String;" (index) (:public :abstract))
  (:method "close" "()V" () (:public :abstract)))
