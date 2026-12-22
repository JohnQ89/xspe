;;;; android-credentials.lisp - Java classes of android-credentials, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/credentials/ClearCredentialStateException;"
  (:super "Ljava/lang/Exception;" :access (:public)
    :source "android/credentials/ClearCredentialStateException.java")
  (:field "TYPE_UNKNOWN" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.ClearCredentialStateException.TYPE_UNKNOWN"))
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (type message) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" type
      message 0))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" (type message cause)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
      message cause)
    (java-set-field "type" "Ljava/lang/String;" type))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (type cause) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" type
      0 cause))
  (:method "<init>" "(Ljava/lang/String;)V" (type) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" type
      0 0))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getMessage" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Exception;" "getMessage" "()Ljava/lang/String;"))))
(java-class "Landroid/credentials/ClearCredentialStateRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/credentials/ClearCredentialStateRequest.java")
  (:field "data" "Landroid/os/Bundle;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/os/Bundle;)V" (data) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "data" "Landroid/os/Bundle;" data))
  (:method "getData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "data" "Landroid/os/Bundle;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/credentials/ClearCredentialStateRequest$1;" "()V"))))
(java-class "Landroid/credentials/ClearCredentialStateRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/credentials/ClearCredentialStateRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/credentials/ClearCredentialStateRequest;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/credentials/ClearCredentialStateRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/credentials/ClearCredentialStateRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/credentials/ClearCredentialStateRequest;" size))))
(java-class "Landroid/credentials/CreateCredentialException;"
  (:super "Ljava/lang/Exception;" :access (:public)
    :source "android/credentials/CreateCredentialException.java")
  (:field "TYPE_UNKNOWN" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.CreateCredentialException.TYPE_UNKNOWN"))
  (:field "TYPE_NO_CREATE_OPTIONS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.CreateCredentialException.TYPE_NO_CREATE_OPTIONS"))
  (:field "TYPE_USER_CANCELED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.CreateCredentialException.TYPE_USER_CANCELED"))
  (:field "TYPE_INTERRUPTED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.CreateCredentialException.TYPE_INTERRUPTED"))
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (type message) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" type
      message 0))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" (type message cause)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
      message cause)
    (java-set-field "type" "Ljava/lang/String;" type))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (type cause) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" type
      0 cause))
  (:method "<init>" "(Ljava/lang/String;)V" (type) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" type
      0 0))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getMessage" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Exception;" "getMessage" "()Ljava/lang/String;"))))
(java-class "Landroid/credentials/CreateCredentialRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/credentials/CreateCredentialRequest.java")
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "origin" "Ljava/lang/String;" (:private :final))
  (:field "credentialData" "Landroid/os/Bundle;" (:private :final))
  (:field "candidateQueryData" "Landroid/os/Bundle;" (:private :final))
  (:field "systemProviderRequired" "Z" (:private :final))
  (:field "alwaysSendAppInfo" "Z" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/credentials/CreateCredentialRequest$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "type" "Ljava/lang/String;"
      (dex-iget-object b "Landroid/credentials/CreateCredentialRequest$Builder;" "type" "Ljava/lang/String;"))
    (java-set-field "origin" "Ljava/lang/String;"
      (dex-iget-object b "Landroid/credentials/CreateCredentialRequest$Builder;" "origin" "Ljava/lang/String;"))
    (java-set-field "credentialData" "Landroid/os/Bundle;"
      (dex-iget-object b "Landroid/credentials/CreateCredentialRequest$Builder;" "credentialData"
        "Landroid/os/Bundle;"))
    (java-set-field "candidateQueryData" "Landroid/os/Bundle;"
      (dex-iget-object b "Landroid/credentials/CreateCredentialRequest$Builder;" "candidateQueryData"
        "Landroid/os/Bundle;"))
    (java-set-field "systemProviderRequired" "Z"
      (dex-iget-boolean b "Landroid/credentials/CreateCredentialRequest$Builder;" "systemProviderRequired" "Z"))
    (java-set-field "alwaysSendAppInfo" "Z"
      (dex-iget-boolean b "Landroid/credentials/CreateCredentialRequest$Builder;" "alwaysSendAppInfo" "Z")))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getCredentialData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "credentialData" "Landroid/os/Bundle;")))
  (:method "getCandidateQueryData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "candidateQueryData" "Landroid/os/Bundle;")))
  (:method "isSystemProviderRequired" "()Z" () (:public)
    (java-return (java-field "systemProviderRequired" "Z")))
  (:method "alwaysSendAppInfoToProvider" "()Z" () (:public)
    (java-return (java-field "alwaysSendAppInfo" "Z")))
  (:method "getOrigin" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "origin" "Ljava/lang/String;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/credentials/CreateCredentialRequest$1;" "()V"))))
(java-class "Landroid/credentials/CreateCredentialRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/credentials/CreateCredentialRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/credentials/CreateCredentialRequest;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/credentials/CreateCredentialRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/credentials/CreateCredentialRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/credentials/CreateCredentialRequest;" size))))
(java-class "Landroid/credentials/CreateCredentialRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/credentials/CreateCredentialRequest.java"
    :outer "Landroid/credentials/CreateCredentialRequest;")
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "credentialData" "Landroid/os/Bundle;" (:private :final))
  (:field "candidateQueryData" "Landroid/os/Bundle;" (:private :final))
  (:field "origin" "Ljava/lang/String;" (:private))
  (:field "systemProviderRequired" "Z" (:private))
  (:field "alwaysSendAppInfo" "Z" (:private))
  (:method "<init>" "(Ljava/lang/String;Landroid/os/Bundle;Landroid/os/Bundle;)V"
      (type credential-data candidate-query-data) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "credentialData" "Landroid/os/Bundle;" credential-data)
    (java-set-field "candidateQueryData" "Landroid/os/Bundle;" candidate-query-data))
  (:method "setAlwaysSendAppInfoToProvider" "(Z)Landroid/credentials/CreateCredentialRequest$Builder;" (value)
      (:public)
    (java-set-field "alwaysSendAppInfo" "Z" value)
    (java-return this))
  (:method "setIsSystemProviderRequired" "(Z)Landroid/credentials/CreateCredentialRequest$Builder;" (value)
      (:public)
    (java-set-field "systemProviderRequired" "Z" value)
    (java-return this))
  (:method "setOrigin" "(Ljava/lang/String;)Landroid/credentials/CreateCredentialRequest$Builder;" (origin)
      (:public)
    (java-set-field "origin" "Ljava/lang/String;" origin)
    (java-return this))
  (:method "build" "()Landroid/credentials/CreateCredentialRequest;" () (:public)
    (java-return (java-new "Landroid/credentials/CreateCredentialRequest;"
                   "(Landroid/credentials/CreateCredentialRequest$Builder;)V" this))))
(java-class "Landroid/credentials/CreateCredentialResponse;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/credentials/CreateCredentialResponse.java")
  (:field "data" "Landroid/os/Bundle;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/os/Bundle;)V" (data) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "data" "Landroid/os/Bundle;" data))
  (:method "getData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "data" "Landroid/os/Bundle;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/credentials/CreateCredentialResponse$1;" "()V"))))
(java-class "Landroid/credentials/CreateCredentialResponse$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/credentials/CreateCredentialResponse.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/credentials/CreateCredentialResponse;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/credentials/CreateCredentialResponse;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/credentials/CreateCredentialResponse;" (size) (:public)
    (java-return (dex-new-array "[Landroid/credentials/CreateCredentialResponse;" size))))
(java-class "Landroid/credentials/Credential;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/credentials/Credential.java")
  (:field "TYPE_PASSWORD_CREDENTIAL" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.TYPE_PASSWORD_CREDENTIAL"))
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "data" "Landroid/os/Bundle;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;Landroid/os/Bundle;)V" (type data) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "data" "Landroid/os/Bundle;" data))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "data" "Landroid/os/Bundle;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/credentials/Credential$1;" "()V"))))
(java-class "Landroid/credentials/Credential$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/credentials/Credential.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/credentials/Credential;" (in) (:public)
    (java-return (dex-check-cast "Landroid/credentials/Credential;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/credentials/Credential;" (size) (:public)
    (java-return (dex-new-array "[Landroid/credentials/Credential;" size))))
(java-class "Landroid/credentials/CredentialManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/credentials/CredentialManager.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getCredential"
      "(Landroid/content/Context;Landroid/credentials/GetCredentialRequest;Landroid/os/CancellationSignal;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (context request cancellation-signal executor callback) (:public)
    (dex-invoke-static :self "noCredential" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor callback))
  (:method "getCredential"
      "(Landroid/content/Context;Landroid/credentials/PrepareGetCredentialResponse$PendingGetCredentialHandle;Landroid/os/CancellationSignal;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (context pending-get-credential-handle cancellation-signal executor callback) (:public)
    (dex-invoke-static :self "noCredential" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor callback))
  (:method "prepareGetCredential"
      "(Landroid/credentials/GetCredentialRequest;Landroid/os/CancellationSignal;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (request cancellation-signal executor callback) (:public)
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$prepareGetCredential$0" "(Landroid/os/OutcomeReceiver;)V") callback)))
  (:method "createCredential"
      "(Landroid/content/Context;Landroid/credentials/CreateCredentialRequest;Landroid/os/CancellationSignal;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (context request cancellation-signal executor callback) (:public)
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$createCredential$1" "(Landroid/os/OutcomeReceiver;)V") callback)))
  (:method "clearCredentialState"
      "(Landroid/credentials/ClearCredentialStateRequest;Landroid/os/CancellationSignal;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (request cancellation-signal executor callback) (:public)
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$clearCredentialState$2" "(Landroid/os/OutcomeReceiver;)V") callback)))
  (:method "noCredential" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V" (executor callback)
      (:private :static)
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$noCredential$3" "(Landroid/os/OutcomeReceiver;)V") callback)))
  (:method "lambda$prepareGetCredential$0" "(Landroid/os/OutcomeReceiver;)V" (callback)
      (:private :static :synthetic)
    (dex-invoke-interface callback "Landroid/os/OutcomeReceiver;" "onResult" "(Ljava/lang/Object;)V"
      (java-new "Landroid/credentials/PrepareGetCredentialResponse;" "()V")))
  (:method "lambda$createCredential$1" "(Landroid/os/OutcomeReceiver;)V" (callback)
      (:private :static :synthetic)
    (dex-invoke-interface callback "Landroid/os/OutcomeReceiver;" "onError" "(Ljava/lang/Throwable;)V"
      (java-new "Landroid/credentials/CreateCredentialException;" "(Ljava/lang/String;Ljava/lang/String;)V"
        (dex-sget-object "Landroid/credentials/CreateCredentialException;" "TYPE_NO_CREATE_OPTIONS"
          "Ljava/lang/String;") (dex-const-string "No credential provider"))))
  (:method "lambda$clearCredentialState$2" "(Landroid/os/OutcomeReceiver;)V" (callback)
      (:private :static :synthetic)
    (dex-invoke-interface callback "Landroid/os/OutcomeReceiver;" "onResult" "(Ljava/lang/Object;)V" 0))
  (:method "lambda$noCredential$3" "(Landroid/os/OutcomeReceiver;)V" (callback) (:private :static :synthetic)
    (dex-invoke-interface callback "Landroid/os/OutcomeReceiver;" "onError" "(Ljava/lang/Throwable;)V"
      (java-new "Landroid/credentials/GetCredentialException;" "(Ljava/lang/String;Ljava/lang/String;)V"
        (dex-sget-object "Landroid/credentials/GetCredentialException;" "TYPE_NO_CREDENTIAL"
          "Ljava/lang/String;") (dex-const-string "No credentials available")))))
(java-class "Landroid/credentials/CredentialOption;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/credentials/CredentialOption.java")
  (:field "FLATTENED_REQUEST" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.GetCredentialOption.FLATTENED_REQUEST_STRING"))
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "retrievalData" "Landroid/os/Bundle;" (:private :final))
  (:field "queryData" "Landroid/os/Bundle;" (:private :final))
  (:field "systemProviderRequired" "Z" (:private :final))
  (:field "allowedProviders" "Ljava/util/Set;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/credentials/CredentialOption$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "type" "Ljava/lang/String;"
      (dex-iget-object b "Landroid/credentials/CredentialOption$Builder;" "type" "Ljava/lang/String;"))
    (java-set-field "retrievalData" "Landroid/os/Bundle;"
      (dex-iget-object b "Landroid/credentials/CredentialOption$Builder;" "retrievalData"
        "Landroid/os/Bundle;"))
    (java-set-field "queryData" "Landroid/os/Bundle;"
      (dex-iget-object b "Landroid/credentials/CredentialOption$Builder;" "queryData" "Landroid/os/Bundle;"))
    (java-set-field "systemProviderRequired" "Z"
      (dex-iget-boolean b "Landroid/credentials/CredentialOption$Builder;" "systemProviderRequired" "Z"))
    (java-set-field "allowedProviders" "Ljava/util/Set;"
      (dex-invoke-static "Ljava/util/Set;" "copyOf" "(Ljava/util/Collection;)Ljava/util/Set;"
        (dex-iget-object b "Landroid/credentials/CredentialOption$Builder;" "allowedProviders"
          "Ljava/util/Set;"))))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getCredentialRetrievalData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "retrievalData" "Landroid/os/Bundle;")))
  (:method "getCandidateQueryData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "queryData" "Landroid/os/Bundle;")))
  (:method "isSystemProviderRequired" "()Z" () (:public)
    (java-return (java-field "systemProviderRequired" "Z")))
  (:method "getAllowedProviders" "()Ljava/util/Set;" () (:public)
    (java-return (java-field "allowedProviders" "Ljava/util/Set;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/credentials/CredentialOption$1;" "()V"))))
(java-class "Landroid/credentials/CredentialOption$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/credentials/CredentialOption.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/credentials/CredentialOption;" (in) (:public)
    (java-return (dex-check-cast "Landroid/credentials/CredentialOption;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/credentials/CredentialOption;" (size) (:public)
    (java-return (dex-new-array "[Landroid/credentials/CredentialOption;" size))))
(java-class "Landroid/credentials/CredentialOption$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/credentials/CredentialOption.java" :outer "Landroid/credentials/CredentialOption;")
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "retrievalData" "Landroid/os/Bundle;" (:private :final))
  (:field "queryData" "Landroid/os/Bundle;" (:private :final))
  (:field "systemProviderRequired" "Z" (:private))
  (:field "allowedProviders" "Ljava/util/Set;" (:private))
  (:method "<init>" "(Ljava/lang/String;Landroid/os/Bundle;Landroid/os/Bundle;)V"
      (type credential-retrieval-data candidate-query-data) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "allowedProviders" "Ljava/util/Set;" (java-new "Ljava/util/HashSet;" "()V"))
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "retrievalData" "Landroid/os/Bundle;" credential-retrieval-data)
    (java-set-field "queryData" "Landroid/os/Bundle;" candidate-query-data))
  (:method "setIsSystemProviderRequired" "(Z)Landroid/credentials/CredentialOption$Builder;" (value) (:public)
    (java-set-field "systemProviderRequired" "Z" value)
    (java-return this))
  (:method "addAllowedProvider"
      "(Landroid/content/ComponentName;)Landroid/credentials/CredentialOption$Builder;" (allowed-provider)
      (:public)
    (dex-invoke-interface (java-field "allowedProviders" "Ljava/util/Set;") "Ljava/util/Set;" "add"
      "(Ljava/lang/Object;)Z" allowed-provider)
    (java-return this))
  (:method "setAllowedProviders" "(Ljava/util/Set;)Landroid/credentials/CredentialOption$Builder;" (providers)
      (:public)
    (java-set-field "allowedProviders" "Ljava/util/Set;"
      (java-new "Ljava/util/HashSet;" "(Ljava/util/Collection;)V" providers))
    (java-return this))
  (:method "build" "()Landroid/credentials/CredentialOption;" () (:public)
    (java-return (java-new "Landroid/credentials/CredentialOption;"
                   "(Landroid/credentials/CredentialOption$Builder;)V" this))))
(java-class "Landroid/credentials/GetCredentialException;"
  (:super "Ljava/lang/Exception;" :access (:public) :source "android/credentials/GetCredentialException.java")
  (:field "TYPE_UNKNOWN" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.GetCredentialException.TYPE_UNKNOWN"))
  (:field "TYPE_NO_CREDENTIAL" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.GetCredentialException.TYPE_NO_CREDENTIAL"))
  (:field "TYPE_USER_CANCELED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.GetCredentialException.TYPE_USER_CANCELED"))
  (:field "TYPE_INTERRUPTED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.GetCredentialException.TYPE_INTERRUPTED"))
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (type message) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" type
      message 0))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" (type message cause)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
      message cause)
    (java-set-field "type" "Ljava/lang/String;" type))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (type cause) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" type
      0 cause))
  (:method "<init>" "(Ljava/lang/String;)V" (type) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V" type
      0 0))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getMessage" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Exception;" "getMessage" "()Ljava/lang/String;"))))
(java-class "Landroid/credentials/GetCredentialRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/credentials/GetCredentialRequest.java")
  (:field "options" "Ljava/util/List;" (:private :final))
  (:field "data" "Landroid/os/Bundle;" (:private :final))
  (:field "origin" "Ljava/lang/String;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/util/List;Landroid/os/Bundle;Ljava/lang/String;)V" (options data origin)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "options" "Ljava/util/List;" options)
    (java-set-field "data" "Landroid/os/Bundle;" data)
    (java-set-field "origin" "Ljava/lang/String;" origin))
  (:method "getCredentialOptions" "()Ljava/util/List;" () (:public)
    (java-return (java-field "options" "Ljava/util/List;")))
  (:method "getData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "data" "Landroid/os/Bundle;")))
  (:method "getOrigin" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "origin" "Ljava/lang/String;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/credentials/GetCredentialRequest$1;" "()V"))))
(java-class "Landroid/credentials/GetCredentialRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/credentials/GetCredentialRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/credentials/GetCredentialRequest;" (in) (:public)
    (java-return (dex-check-cast "Landroid/credentials/GetCredentialRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/credentials/GetCredentialRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/credentials/GetCredentialRequest;" size))))
(java-class "Landroid/credentials/GetCredentialRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/credentials/GetCredentialRequest.java"
    :outer "Landroid/credentials/GetCredentialRequest;")
  (:field "data" "Landroid/os/Bundle;" (:private :final))
  (:field "options" "Ljava/util/List;" (:private :final))
  (:field "origin" "Ljava/lang/String;" (:private))
  (:method "<init>" "(Landroid/os/Bundle;)V" (data) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "options" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "data" "Landroid/os/Bundle;" data))
  (:method "addCredentialOption"
      "(Landroid/credentials/CredentialOption;)Landroid/credentials/GetCredentialRequest$Builder;"
      (credential-option) (:public)
    (dex-invoke-interface (java-field "options" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z" credential-option)
    (java-return this))
  (:method "setCredentialOptions" "(Ljava/util/List;)Landroid/credentials/GetCredentialRequest$Builder;"
      (credential-options) (:public)
    (dex-invoke-interface (java-field "options" "Ljava/util/List;") "Ljava/util/List;" "clear" "()V")
    (dex-invoke-interface (java-field "options" "Ljava/util/List;") "Ljava/util/List;" "addAll"
      "(Ljava/util/Collection;)Z" credential-options)
    (java-return this))
  (:method "setOrigin" "(Ljava/lang/String;)Landroid/credentials/GetCredentialRequest$Builder;" (origin)
      (:public)
    (java-set-field "origin" "Ljava/lang/String;" origin)
    (java-return this))
  (:method "build" "()Landroid/credentials/GetCredentialRequest;" () (:public)
    (java-return (java-new "Landroid/credentials/GetCredentialRequest;"
                   "(Ljava/util/List;Landroid/os/Bundle;Ljava/lang/String;)V"
                   (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
                     (java-field "options" "Ljava/util/List;")) (java-field "data" "Landroid/os/Bundle;")
                   (java-field "origin" "Ljava/lang/String;")))))
(java-class "Landroid/credentials/GetCredentialResponse;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/credentials/GetCredentialResponse.java")
  (:field "credential" "Landroid/credentials/Credential;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/credentials/Credential;)V" (credential) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "credential" "Landroid/credentials/Credential;" credential))
  (:method "getCredential" "()Landroid/credentials/Credential;" () (:public)
    (java-return (java-field "credential" "Landroid/credentials/Credential;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/credentials/GetCredentialResponse$1;" "()V"))))
(java-class "Landroid/credentials/GetCredentialResponse$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/credentials/GetCredentialResponse.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/credentials/GetCredentialResponse;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/credentials/GetCredentialResponse;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/credentials/GetCredentialResponse;" (size) (:public)
    (java-return (dex-new-array "[Landroid/credentials/GetCredentialResponse;" size))))
(java-class "Landroid/credentials/PrepareGetCredentialResponse;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "android/credentials/PrepareGetCredentialResponse.java")
  (:field "handle" "Landroid/credentials/PrepareGetCredentialResponse$PendingGetCredentialHandle;"
    (:private :final))
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handle" "Landroid/credentials/PrepareGetCredentialResponse$PendingGetCredentialHandle;"
      (java-new "Landroid/credentials/PrepareGetCredentialResponse$PendingGetCredentialHandle;" "()V")))
  (:method "hasCredentialResults" "(Ljava/lang/String;)Z" (credential-type) (:public) (java-return 0))
  (:method "hasAuthenticationResults" "()Z" () (:public) (java-return 0))
  (:method "hasRemoteResults" "()Z" () (:public) (java-return 0))
  (:method "getPendingGetCredentialHandle"
      "()Landroid/credentials/PrepareGetCredentialResponse$PendingGetCredentialHandle;" () (:public)
    (java-return (java-field "handle"
                   "Landroid/credentials/PrepareGetCredentialResponse$PendingGetCredentialHandle;"))))
(java-class "Landroid/credentials/PrepareGetCredentialResponse$PendingGetCredentialHandle;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/credentials/PrepareGetCredentialResponse.java"
    :outer "Landroid/credentials/PrepareGetCredentialResponse;")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
