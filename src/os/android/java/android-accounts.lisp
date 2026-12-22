;;;; android-accounts.lisp - Java classes of android-accounts, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/accounts/Account;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/accounts/Account.java")
  (:field "name" "Ljava/lang/String;" (:public :final))
  (:field "type" "Ljava/lang/String;" (:public :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (name type) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-set-field "type" "Ljava/lang/String;" type))
  (:method "<init>" "(Landroid/os/Parcel;)V" (in) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;")
      (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance a :self o)
                              (dex-if-nez (dex-invoke-virtual (java-field "name" "Ljava/lang/String;")
                                            "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                            (dex-iget-object a :self "name" "Ljava/lang/String;"))))
                            (dex-if-nez (dex-invoke-virtual (java-field "type" "Ljava/lang/String;")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                          (dex-iget-object a :self "type" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-mul-int 31 (dex-invoke-virtual (java-field "name" "Ljava/lang/String;")
                                     "Ljava/lang/String;" "hashCode" "()I"))
                   (dex-invoke-virtual (java-field "type" "Ljava/lang/String;") "Ljava/lang/String;"
                     "hashCode" "()I"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "Account {name=" ("Ljava/lang/String;" (java-field "name" "Ljava/lang/String;"))
                   ", type=" ("Ljava/lang/String;" (java-field "type" "Ljava/lang/String;")) "}")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "name" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "type" "Ljava/lang/String;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/accounts/Account$1;" "()V"))))
(java-class "Landroid/accounts/Account$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/accounts/Account.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/accounts/Account;" (in) (:public)
    (java-return (java-new "Landroid/accounts/Account;" "(Landroid/os/Parcel;)V" in)))
  (:method "newArray" "(I)[Landroid/accounts/Account;" (size) (:public)
    (java-return (dex-new-array "[Landroid/accounts/Account;" size))))
(java-class "Landroid/accounts/AccountManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/accounts/AccountManager.java")
  (:field "KEY_ACCOUNT_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "authAccount"))
  (:field "KEY_ACCOUNT_TYPE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "accountType"))
  (:field "KEY_AUTHTOKEN" "Ljava/lang/String;" (:public :static :final) (dex-const-string "authtoken"))
  (:field "KEY_INTENT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "intent"))
  (:field "KEY_ERROR_CODE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "errorCode"))
  (:field "KEY_ERROR_MESSAGE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "errorMessage"))
  (:field "INSTANCE" "Landroid/accounts/AccountManager;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "get" "(Landroid/content/Context;)Landroid/accounts/AccountManager;" (context) (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "getAccounts" "()[Landroid/accounts/Account;" () (:public)
    (java-return (dex-new-array "[Landroid/accounts/Account;" 0)))
  (:method "getAccountsByType" "(Ljava/lang/String;)[Landroid/accounts/Account;" (type) (:public)
    (java-return (dex-new-array "[Landroid/accounts/Account;" 0)))
  (:method "getAccountsByTypeAndFeatures"
      "(Ljava/lang/String;[Ljava/lang/String;Landroid/accounts/AccountManagerCallback;Landroid/os/Handler;)Landroid/accounts/AccountManagerFuture;"
      (type features callback handler) (:public)
    (let ((future (java-new "Landroid/accounts/AccountManager$Done;" "(Ljava/lang/Object;)V"
                    (dex-new-array "[Landroid/accounts/Account;" 0))))
      (when (dex-if-nez callback)
        (dex-invoke-virtual
          (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
            (if (dex-if-nez handler)
              (dex-invoke-virtual handler "Landroid/os/Handler;" "getLooper" "()Landroid/os/Looper;")
              (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))
          "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-static :self "lambda$getAccountsByTypeAndFeatures$0"
              "(Landroid/accounts/AccountManagerCallback;Landroid/accounts/AccountManagerFuture;)V") callback
            future)))
      (java-return future)))
  (:method "invalidateAuthToken" "(Ljava/lang/String;Ljava/lang/String;)V" (account-type auth-token) (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V")))
  (:method "lambda$getAccountsByTypeAndFeatures$0"
      "(Landroid/accounts/AccountManagerCallback;Landroid/accounts/AccountManagerFuture;)V" (callback future)
      (:private :static :synthetic)
    (dex-invoke-interface callback "Landroid/accounts/AccountManagerCallback;" "run"
      "(Landroid/accounts/AccountManagerFuture;)V" future)))
(java-class "Landroid/accounts/AccountManager$Done;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/accounts/AccountManagerFuture;")
    :access (:private :static :final) :source "android/accounts/AccountManager.java"
    :outer "Landroid/accounts/AccountManager;")
  (:field "result" "Ljava/lang/Object;" (:private :final))
  (:method "<init>" "(Ljava/lang/Object;)V" (result) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "result" "Ljava/lang/Object;" result))
  (:method "cancel" "(Z)Z" (may-interrupt-if-running) (:public) (java-return 0))
  (:method "isCancelled" "()Z" () (:public) (java-return 0))
  (:method "isDone" "()Z" () (:public) (java-return 1))
  (:method "getResult" "()Ljava/lang/Object;" () (:public)
    (java-return (java-field "result" "Ljava/lang/Object;")))
  (:method "getResult" "(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;" (timeout unit) (:public)
    (java-return (java-field "result" "Ljava/lang/Object;"))))
(java-class "Landroid/accounts/AccountManagerCallback;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/accounts/AccountManagerCallback.java")
  (:method "run" "(Landroid/accounts/AccountManagerFuture;)V" (future) (:public :abstract)))
(java-class "Landroid/accounts/AccountManagerFuture;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/accounts/AccountManagerFuture.java")
  (:method "cancel" "(Z)Z" (may-interrupt-if-running) (:public :abstract))
  (:method "isCancelled" "()Z" () (:public :abstract))
  (:method "isDone" "()Z" () (:public :abstract))
  (:method "getResult" "()Ljava/lang/Object;" () (:public :abstract))
  (:method "getResult" "(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;" (timeout unit)
      (:public :abstract)))
(java-class "Landroid/accounts/AuthenticatorException;"
  (:super "Landroid/util/AndroidException;" :access (:public)
    :source "android/accounts/AuthenticatorException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V" message))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (message cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V" message)
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause))
  (:method "<init>" "(Ljava/lang/Exception;)V" (cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V"
      (if (dex-if-nez cause)
        (dex-invoke-virtual cause "Ljava/lang/Exception;" "toString" "()Ljava/lang/String;")
        0))
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause)))
(java-class "Landroid/accounts/OperationCanceledException;"
  (:super "Landroid/util/AndroidException;" :access (:public)
    :source "android/accounts/OperationCanceledException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V" message))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (message cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V" message)
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause))
  (:method "<init>" "(Ljava/lang/Exception;)V" (cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V"
      (if (dex-if-nez cause)
        (dex-invoke-virtual cause "Ljava/lang/Exception;" "toString" "()Ljava/lang/String;")
        0))
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause)))
