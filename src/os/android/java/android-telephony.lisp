;;;; android-telephony.lisp - Java classes of android-telephony, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/telephony/PhoneStateListener;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/telephony/PhoneStateListener.java")
  (:field "LISTEN_NONE" "I" (:public :static :final) 0)
  (:field "LISTEN_SERVICE_STATE" "I" (:public :static :final) 1)
  (:field "LISTEN_SIGNAL_STRENGTH" "I" (:public :static :final) 2)
  (:field "LISTEN_CALL_STATE" "I" (:public :static :final) 32)
  (:field "LISTEN_DATA_CONNECTION_STATE" "I" (:public :static :final) 64)
  (:field "LISTEN_DATA_ACTIVITY" "I" (:public :static :final) 128)
  (:field "LISTEN_SIGNAL_STRENGTHS" "I" (:public :static :final) 256)
  (:field "LISTEN_CELL_INFO" "I" (:public :static :final) 1024)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Ljava/util/concurrent/Executor;)V" (executor) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onCallStateChanged" "(ILjava/lang/String;)V" (state phone-number) (:public))
  (:method "onSignalStrengthsChanged" "(Landroid/telephony/SignalStrength;)V" (signal-strength) (:public))
  (:method "onDataConnectionStateChanged" "(I)V" (state) (:public))
  (:method "onDataActivity" "(I)V" (direction) (:public))
  (:method "onServiceStateChanged" "(Ljava/lang/Object;)V" (service-state) (:public)))
(java-class "Landroid/telephony/SignalStrength;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/telephony/SignalStrength.java")
  (:field "SIGNAL_STRENGTH_NONE_OR_UNKNOWN" "I" (:public :static :final) 0)
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getLevel" "()I" () (:public) (java-return (dex-sget :self "SIGNAL_STRENGTH_NONE_OR_UNKNOWN" "I")))
  (:method "isGsm" "()Z" () (:public) (java-return 0)))
(java-class "Landroid/telephony/SubscriptionManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/telephony/SubscriptionManager.java")
  (:field "INVALID_SUBSCRIPTION_ID" "I" (:public :static :final) -1)
  (:field "INVALID_SIM_SLOT_INDEX" "I" (:public :static :final) -1)
  (:field "DEFAULT_SUBSCRIPTION_ID" "I" (:public :static :final) 2147483647)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getSlotIndex" "(I)I" (subscription-id) (:public :static)
    (java-return (dex-sget :self "INVALID_SIM_SLOT_INDEX" "I")))
  (:method "getDefaultSubscriptionId" "()I" () (:public :static)
    (java-return (dex-sget :self "INVALID_SUBSCRIPTION_ID" "I")))
  (:method "getDefaultDataSubscriptionId" "()I" () (:public :static)
    (java-return (dex-sget :self "INVALID_SUBSCRIPTION_ID" "I")))
  (:method "isValidSubscriptionId" "(I)Z" (subscription-id) (:public :static) (java-return 0))
  (:method "getActiveSubscriptionInfoList" "()Ljava/util/List;" () (:public) (java-return 0))
  (:method "getActiveSubscriptionInfoCount" "()I" () (:public) (java-return 0)))
(java-class "Landroid/telephony/TelephonyManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/telephony/TelephonyManager.java")
  (:field "PHONE_TYPE_NONE" "I" (:public :static :final) 0)
  (:field "PHONE_TYPE_GSM" "I" (:public :static :final) 1)
  (:field "PHONE_TYPE_CDMA" "I" (:public :static :final) 2)
  (:field "PHONE_TYPE_SIP" "I" (:public :static :final) 3)
  (:field "SIM_STATE_UNKNOWN" "I" (:public :static :final) 0)
  (:field "SIM_STATE_ABSENT" "I" (:public :static :final) 1)
  (:field "SIM_STATE_READY" "I" (:public :static :final) 5)
  (:field "NETWORK_TYPE_UNKNOWN" "I" (:public :static :final) 0)
  (:field "DATA_ACTIVITY_NONE" "I" (:public :static :final) 0)
  (:field "DATA_DISCONNECTED" "I" (:public :static :final) 0)
  (:field "CALL_STATE_IDLE" "I" (:public :static :final) 0)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "noPermission" "()Ljava/lang/SecurityException;" () (:private :static)
    (java-return (java-new "Ljava/lang/SecurityException;" "(Ljava/lang/String;)V"
                   (java-string "getDeviceId: The user "
                     ("I" (dex-invoke-static "Landroid/os/Process;" "myUid" "()I"))
                     " does not meet the requirements to access device identifiers."))))
  (:method "getDeviceId" "()Ljava/lang/String;" () (:public)
    (dex-throw (dex-invoke-static :self "noPermission" "()Ljava/lang/SecurityException;")))
  (:method "getDeviceId" "(I)Ljava/lang/String;" (slot-index) (:public)
    (dex-throw (dex-invoke-static :self "noPermission" "()Ljava/lang/SecurityException;")))
  (:method "getImei" "()Ljava/lang/String;" () (:public)
    (dex-throw (dex-invoke-static :self "noPermission" "()Ljava/lang/SecurityException;")))
  (:method "getImei" "(I)Ljava/lang/String;" (slot-index) (:public)
    (dex-throw (dex-invoke-static :self "noPermission" "()Ljava/lang/SecurityException;")))
  (:method "getSubscriberId" "()Ljava/lang/String;" () (:public)
    (dex-throw (dex-invoke-static :self "noPermission" "()Ljava/lang/SecurityException;")))
  (:method "getLine1Number" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getPhoneType" "()I" () (:public) (java-return (dex-sget :self "PHONE_TYPE_NONE" "I")))
  (:method "getSimState" "()I" () (:public) (java-return (dex-sget :self "SIM_STATE_ABSENT" "I")))
  (:method "getSimState" "(I)I" (slot-index) (:public) (java-return (dex-sget :self "SIM_STATE_ABSENT" "I")))
  (:method "getSimOperator" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "")))
  (:method "getSimOperatorName" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "")))
  (:method "getSimCountryIso" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "")))
  (:method "getNetworkOperator" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "")))
  (:method "getNetworkOperatorName" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "")))
  (:method "getNetworkCountryIso" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "")))
  (:method "getNetworkType" "()I" () (:public) (java-return (dex-sget :self "NETWORK_TYPE_UNKNOWN" "I")))
  (:method "getDataNetworkType" "()I" () (:public) (java-return (dex-sget :self "NETWORK_TYPE_UNKNOWN" "I")))
  (:method "getDataActivity" "()I" () (:public) (java-return (dex-sget :self "DATA_ACTIVITY_NONE" "I")))
  (:method "getDataState" "()I" () (:public) (java-return (dex-sget :self "DATA_DISCONNECTED" "I")))
  (:method "getCallState" "()I" () (:public) (java-return (dex-sget :self "CALL_STATE_IDLE" "I")))
  (:method "getSubscriptionId" "()I" () (:public)
    (java-return (dex-sget "Landroid/telephony/SubscriptionManager;" "INVALID_SUBSCRIPTION_ID" "I")))
  (:method "getPhoneCount" "()I" () (:public) (java-return 0))
  (:method "isNetworkRoaming" "()Z" () (:public) (java-return 0))
  (:method "hasIccCard" "()Z" () (:public) (java-return 0))
  (:method "isVoiceCapable" "()Z" () (:public) (java-return 0))
  (:method "isSmsCapable" "()Z" () (:public) (java-return 0))
  (:method "getSignalStrength" "()Landroid/telephony/SignalStrength;" () (:public) (java-return 0))
  (:method "createForSubscriptionId" "(I)Landroid/telephony/TelephonyManager;" (sub-id) (:public)
    (java-return this))
  (:method "listen" "(Landroid/telephony/PhoneStateListener;I)V" (listener events) (:public))
  (:method "requestCellInfoUpdate"
      "(Ljava/util/concurrent/Executor;Landroid/telephony/TelephonyManager$CellInfoCallback;)V"
      (executor callback) (:public)
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$requestCellInfoUpdate$0"
          "(Landroid/telephony/TelephonyManager$CellInfoCallback;)V") callback)))
  (:method "lambda$requestCellInfoUpdate$0" "(Landroid/telephony/TelephonyManager$CellInfoCallback;)V"
      (callback) (:private :static :synthetic)
    (dex-invoke-virtual callback "Landroid/telephony/TelephonyManager$CellInfoCallback;" "onCellInfo"
      "(Ljava/util/List;)V" (java-new "Ljava/util/ArrayList;" "()V"))))
(java-class "Landroid/telephony/TelephonyManager$CellInfoCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/telephony/TelephonyManager.java" :outer "Landroid/telephony/TelephonyManager;")
  (:field "ERROR_TIMEOUT" "I" (:public :static :final) 1)
  (:field "ERROR_MODEM_ERROR" "I" (:public :static :final) 2)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onCellInfo" "(Ljava/util/List;)V" (cell-info) (:public :abstract))
  (:method "onError" "(ILjava/lang/Throwable;)V" (error-code detail) (:public)))
(java-class "Landroid/telephony/cdma/CdmaCellLocation;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/telephony/cdma/CdmaCellLocation.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "convertQuartSecToDecDegrees" "(I)D" (quart-sec) (:public :static)
    (when (or
            (or
              (dex-if-nez (dex-invoke-static "Ljava/lang/Double;" "isNaN" "(D)Z" (dex-int-to-double quart-sec)))
              (dex-if-lt quart-sec -2592000))
            (dex-if-gt quart-sec 2592000))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Invalid coordiante value:" ("I" quart-sec)))))
    (java-return (dex-div-double (dex-int-to-double quart-sec) (dex-int-to-double (dex-mul-int 3600 4))))))
(java-class "Landroid/telephony/mbms/ServiceInfo;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/telephony/mbms/ServiceInfo.java")
  (:field "names" "Ljava/util/Map;" (:private :final))
  (:method "<init>" "(Ljava/util/Map;)V" (names) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "names" "Ljava/util/Map;"
      (dex-invoke-static "Ljava/util/Map;" "copyOf" "(Ljava/util/Map;)Ljava/util/Map;" names)))
  (:method "getNamedContentLocales" "()Ljava/util/Set;" () (:public)
    (java-return (dex-invoke-interface (java-field "names" "Ljava/util/Map;") "Ljava/util/Map;" "keySet"
                   "()Ljava/util/Set;")))
  (:method "getNameForLocale" "(Ljava/util/Locale;)Ljava/lang/CharSequence;" (locale) (:public)
    (let ((name (dex-check-cast "Ljava/lang/String;"
                  (dex-invoke-interface (java-field "names" "Ljava/util/Map;") "Ljava/util/Map;" "get"
                    "(Ljava/lang/Object;)Ljava/lang/Object;" locale))))
      (when (dex-if-eqz name)
        (dex-throw (java-new "Ljava/util/NoSuchElementException;" "(Ljava/lang/String;)V"
                     (dex-const-string "Locale not supported"))))
      (java-return name))))
