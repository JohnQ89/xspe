;;;; android-telephony.lisp - Java classes of android-telephony, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("android/os/" "Process")
  ("android/telephony/" "PhoneStateListener" "SignalStrength" "SubscriptionManager" "TelephonyManager"
    "TelephonyManager$CellInfoCallback")
  ("android/telephony/cdma/" "CdmaCellLocation")
  ("android/telephony/mbms/" "ServiceInfo")
  ("java/lang/" "Double" "Object" "Runnable" "String")
  ("java/util/" "List" "Locale" "Map" "Set")
  ("java/util/concurrent/" "Executor"))
(java-class "~PhoneStateListener;"
  (:super "~Object;" :access (:public) :source t)
  (:consts ("LISTEN_NONE" 0) ("LISTEN_SERVICE_STATE" 1) ("LISTEN_SIGNAL_STRENGTH" 2) ("LISTEN_CALL_STATE" 32)
    ("LISTEN_DATA_CONNECTION_STATE" 64) ("LISTEN_DATA_ACTIVITY" 128) ("LISTEN_SIGNAL_STRENGTHS" 256)
    ("LISTEN_CELL_INFO" 1024))
  (:super-init "()V" ())
  (:method "<init>" "(~Executor;)V" (executor) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V"))
  (:method "onCallStateChanged" "(I~String;)V" (state phone-number) (:public))
  (:method "onSignalStrengthsChanged" "(~SignalStrength;)V" (signal-strength) (:public))
  (:method "onDataConnectionStateChanged" "(I)V" (state) (:public))
  (:method "onDataActivity" "(I)V" (direction) (:public))
  (:method "onServiceStateChanged" "(~Object;)V" (service-state) (:public)))
(java-class "~SignalStrength;"
  (:super "~Object;" :access (:public) :source t)
  (:const "SIGNAL_STRENGTH_NONE_OR_UNKNOWN" 0)
  (:super-init "()V" () (:constructor))
  (:method "getLevel" "()I" () (:public) (java-return (java-sget "SIGNAL_STRENGTH_NONE_OR_UNKNOWN")))
  (:method "isGsm" "()Z" () (:public) (java-return 0)))
(java-class "~SubscriptionManager;"
  (:super "~Object;" :access (:public) :source t)
  (:consts ("INVALID_SUBSCRIPTION_ID" -1) ("INVALID_SIM_SLOT_INDEX" -1) ("DEFAULT_SUBSCRIPTION_ID" 2147483647))
  (:super-init "()V" ())
  (:method "getSlotIndex" "(I)I" (subscription-id) (:public :static)
    (java-return (java-sget "INVALID_SIM_SLOT_INDEX")))
  (:method "getDefaultSubscriptionId" "()I" () (:public :static)
    (java-return (java-sget "INVALID_SUBSCRIPTION_ID")))
  (:method "getDefaultDataSubscriptionId" "()I" () (:public :static)
    (java-return (java-sget "INVALID_SUBSCRIPTION_ID")))
  (:method "isValidSubscriptionId" "(I)Z" (subscription-id) (:public :static) (java-return 0))
  (:method "getActiveSubscriptionInfoList" "()~List;" () (:public) (java-return 0))
  (:method "getActiveSubscriptionInfoCount" "()I" () (:public) (java-return 0)))
(java-class "~TelephonyManager;"
  (:super "~Object;" :access (:public) :source t)
  (:consts ("PHONE_TYPE_NONE" 0) ("PHONE_TYPE_GSM" 1) ("PHONE_TYPE_CDMA" 2) ("PHONE_TYPE_SIP" 3)
    ("SIM_STATE_UNKNOWN" 0) ("SIM_STATE_ABSENT" 1) ("SIM_STATE_READY" 5) ("NETWORK_TYPE_UNKNOWN" 0)
    ("DATA_ACTIVITY_NONE" 0) ("DATA_DISCONNECTED" 0) ("CALL_STATE_IDLE" 0))
  (:super-init "()V" ())
  (:method "noPermission" "()Ljava/lang/SecurityException;" () (:private :static)
    (java-return (java-new "Ljava/lang/SecurityException;" "(~String;)V"
                   (java-string "getDeviceId: The user " ("I" (dex-invoke-static "~Process;" "myUid" "()I"))
                     " does not meet the requirements to access device identifiers."))))
  (:method "getDeviceId" "()~String;" () (:public) (dex-throw (java-static "noPermission")))
  (:method "getDeviceId" "(I)~String;" (slot-index) (:public) (dex-throw (java-static "noPermission")))
  (:method "getImei" "()~String;" () (:public) (dex-throw (java-static "noPermission")))
  (:method "getImei" "(I)~String;" (slot-index) (:public) (dex-throw (java-static "noPermission")))
  (:method "getSubscriberId" "()~String;" () (:public) (dex-throw (java-static "noPermission")))
  (:method "getLine1Number" "()~String;" () (:public) (java-return 0))
  (:method "getPhoneType" "()I" () (:public) (java-return (java-sget "PHONE_TYPE_NONE")))
  (:method "getSimState" "()I" () (:public) (java-return (java-sget "SIM_STATE_ABSENT")))
  (:method "getSimState" "(I)I" (slot-index) (:public) (java-return (java-sget "SIM_STATE_ABSENT")))
  (:method "getSimOperator" "()~String;" () (:public) (java-return (dex-const-string "")))
  (:method "getSimOperatorName" "()~String;" () (:public) (java-return (dex-const-string "")))
  (:method "getSimCountryIso" "()~String;" () (:public) (java-return (dex-const-string "")))
  (:method "getNetworkOperator" "()~String;" () (:public) (java-return (dex-const-string "")))
  (:method "getNetworkOperatorName" "()~String;" () (:public) (java-return (dex-const-string "")))
  (:method "getNetworkCountryIso" "()~String;" () (:public) (java-return (dex-const-string "")))
  (:method "getNetworkType" "()I" () (:public) (java-return (java-sget "NETWORK_TYPE_UNKNOWN")))
  (:method "getDataNetworkType" "()I" () (:public) (java-return (java-sget "NETWORK_TYPE_UNKNOWN")))
  (:method "getDataActivity" "()I" () (:public) (java-return (java-sget "DATA_ACTIVITY_NONE")))
  (:method "getDataState" "()I" () (:public) (java-return (java-sget "DATA_DISCONNECTED")))
  (:method "getCallState" "()I" () (:public) (java-return (java-sget "CALL_STATE_IDLE")))
  (:method "getSubscriptionId" "()I" () (:public)
    (java-return (dex-sget "~SubscriptionManager;" "INVALID_SUBSCRIPTION_ID" "I")))
  (:method "getPhoneCount" "()I" () (:public) (java-return 0))
  (:method "isNetworkRoaming" "()Z" () (:public) (java-return 0))
  (:method "hasIccCard" "()Z" () (:public) (java-return 0))
  (:method "isVoiceCapable" "()Z" () (:public) (java-return 0))
  (:method "isSmsCapable" "()Z" () (:public) (java-return 0))
  (:method "getSignalStrength" "()~SignalStrength;" () (:public) (java-return 0))
  (:method "createForSubscriptionId" "(I)~TelephonyManager;" (sub-id) (:public) (java-return this))
  (:method "listen" "(~PhoneStateListener;I)V" (listener events) (:public))
  (:method "requestCellInfoUpdate" "(~Executor;~TelephonyManager$CellInfoCallback;)V" (executor callback)
      (:public)
    (dex-invoke-interface executor "~Executor;" "execute" "(~Runnable;)V"
      (dex-invoke-custom "~Runnable;" "run" "()V"
        (:invoke-static :self "lambda$requestCellInfoUpdate$0" "(~TelephonyManager$CellInfoCallback;)V")
        callback)))
  (:method "lambda$requestCellInfoUpdate$0" "(~TelephonyManager$CellInfoCallback;)V" (callback)
      (:private :static :synthetic)
    (dex-invoke-virtual callback "~TelephonyManager$CellInfoCallback;" "onCellInfo" "(~List;)V"
      (java-new "Ljava/util/ArrayList;" "()V"))))
(java-class "~TelephonyManager$CellInfoCallback;"
  (:super "~Object;" :access (:public :static :abstract) :source t :outer "~TelephonyManager;")
  (:consts ("ERROR_TIMEOUT" 1) ("ERROR_MODEM_ERROR" 2))
  (:super-init "()V" ())
  (:method "onCellInfo" "(~List;)V" (cell-info) (:public :abstract))
  (:method "onError" "(ILjava/lang/Throwable;)V" (error-code detail) (:public)))
(java-class "~CdmaCellLocation;"
  (:super "~Object;" :access (:public) :source t)
  (:super-init "()V" ())
  (:method "convertQuartSecToDecDegrees" "(I)D" (quart-sec) (:public :static)
    (when (or
            (or
              (dex-if-nez (dex-invoke-static "~Double;" "isNaN" "(D)Z" (dex-int-to-double quart-sec)))
              (dex-if-lt quart-sec -2592000))
            (dex-if-gt quart-sec 2592000))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(~String;)V"
                   (java-string "Invalid coordiante value:" ("I" quart-sec)))))
    (java-return (dex-div-double (dex-int-to-double quart-sec) (dex-int-to-double (dex-mul-int 3600 4))))))
(java-class "~ServiceInfo;"
  (:super "~Object;" :access (:public) :source t)
  (:field "names" "~Map;" (:private :final))
  (:method "<init>" "(~Map;)V" (names) (:constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "names" (dex-invoke-static "~Map;" "copyOf" "(~Map;)~Map;" names)))
  (:method "getNamedContentLocales" "()~Set;" () (:public)
    (java-return (dex-invoke-interface (java-field "names") "~Map;" "keySet" "()~Set;")))
  (:method "getNameForLocale" "(~Locale;)Ljava/lang/CharSequence;" (locale) (:public)
    (let ((name (dex-check-cast "~String;"
                  (dex-invoke-interface (java-field "names") "~Map;" "get" "(~Object;)~Object;" locale))))
      (when (dex-if-eqz name)
        (dex-throw (java-new "Ljava/util/NoSuchElementException;" "(~String;)V"
                     (dex-const-string "Locale not supported"))))
      (java-return name))))
