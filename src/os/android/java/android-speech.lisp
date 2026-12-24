;;;; android-speech.lisp - Java classes of android-speech, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("android/content/" "Context" "Intent")
  ("android/os/" "Bundle" "Handler" "Looper" "Parcel")
  ("android/speech/" "RecognitionListener" "RecognitionSupport" "RecognitionSupportCallback"
    "SpeechRecognizer")
  ("java/lang/" "Object" "Runnable" "String")
  ("java/util/" "List")
  ("java/util/concurrent/" "Executor"))
(java-class "~RecognitionListener;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "onReadyForSpeech" "(~Bundle;)V" (params) (:public :abstract))
  (:method "onBeginningOfSpeech" "()V" () (:public :abstract))
  (:method "onRmsChanged" "(F)V" (rmsd-b) (:public :abstract))
  (:method "onBufferReceived" "([B)V" (buffer) (:public :abstract))
  (:method "onEndOfSpeech" "()V" () (:public :abstract))
  (:method "onError" "(I)V" (error) (:public :abstract))
  (:method "onResults" "(~Bundle;)V" (results) (:public :abstract))
  (:method "onPartialResults" "(~Bundle;)V" (partial-results) (:public :abstract))
  (:method "onEvent" "(I~Bundle;)V" (event-type params) (:public :abstract))
  (:method "onSegmentResults" "(~Bundle;)V" (segment-results) (:public))
  (:method "onEndOfSegmentedSession" "()V" () (:public))
  (:method "onLanguageDetection" "(~Bundle;)V" (results) (:public)))
(java-class "~RecognitionSupport;"
  (:super "~Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final) :source t)
  (:fields "~List;" (:private :final) "installed" "pending" "supported" "online")
  (:method "<init>" "(~List;~List;~List;~List;)V" (installed pending supported online) (:constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "installed" installed)
    (java-set-field "pending" pending)
    (java-set-field "supported" supported)
    (java-set-field "online" online))
  (:get "getInstalledOnDeviceLanguages" "installed")
  (:get "getPendingOnDeviceLanguages" "pending")
  (:get "getSupportedOnDeviceLanguages" "supported")
  (:get "getOnlineLanguages" "online")
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(~Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "~Parcel;" "writeValue" "(~Object;)V" this)))
(java-class "~RecognitionSupportCallback;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "onSupportResult" "(~RecognitionSupport;)V" (recognition-support) (:public :abstract))
  (:method "onError" "(I)V" (error) (:public :abstract)))
(java-class "~SpeechRecognizer;"
  (:super "~Object;" :access (:public) :source t)
  (:field "RESULTS_RECOGNITION" "~String;" (:public :static :final) (dex-const-string "results_recognition"))
  (:field "CONFIDENCE_SCORES" "~String;" (:public :static :final) (dex-const-string "confidence_scores"))
  (:consts ("ERROR_NETWORK_TIMEOUT" 1) ("ERROR_NETWORK" 2) ("ERROR_AUDIO" 3) ("ERROR_SERVER" 4)
    ("ERROR_CLIENT" 5) ("ERROR_SPEECH_TIMEOUT" 6) ("ERROR_NO_MATCH" 7) ("ERROR_RECOGNIZER_BUSY" 8)
    ("ERROR_INSUFFICIENT_PERMISSIONS" 9) ("ERROR_TOO_MANY_REQUESTS" 10) ("ERROR_SERVER_DISCONNECTED" 11)
    ("ERROR_LANGUAGE_NOT_SUPPORTED" 12) ("ERROR_LANGUAGE_UNAVAILABLE" 13) ("ERROR_CANNOT_CHECK_SUPPORT" 14))
  (:field "main" "~Handler;" (:private :final))
  (:field "listener" "~RecognitionListener;" (:private))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "main" (java-new "~Handler;" "(~Looper;)V"
                             (dex-invoke-static "~Looper;" "getMainLooper" "()~Looper;"))))
  (:method "isRecognitionAvailable" "(~Context;)Z" (context) (:public :static) (java-return 0))
  (:method "isOnDeviceRecognitionAvailable" "(~Context;)Z" (context) (:public :static) (java-return 0))
  (:method "createSpeechRecognizer" "(~Context;)~SpeechRecognizer;" (context) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "createSpeechRecognizer" "(~Context;Landroid/content/ComponentName;)~SpeechRecognizer;"
      (context service-component) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "createOnDeviceSpeechRecognizer" "(~Context;)~SpeechRecognizer;" (context) (:public :static)
    (java-return (java-new :self "()V")))
  (:set "setRecognitionListener" "listener" listener)
  (:method "startListening" "(~Intent;)V" (recognizer-intent) (:public)
    (let ((l (java-field "listener")))
      (when (dex-if-nez l)
        (dex-invoke-virtual (java-field "main") "~Handler;" "post" "(~Runnable;)Z"
          (dex-invoke-custom "~Runnable;" "run" "()V"
            (:invoke-static :self "lambda$startListening$0" "(~RecognitionListener;)V") l)))))
  (:method "stopListening" "()V" () (:public))
  (:method "cancel" "()V" () (:public))
  (:method "destroy" "()V" () (:public) (java-set-field "listener" 0))
  (:method "checkRecognitionSupport" "(~Intent;~Executor;~RecognitionSupportCallback;)V"
      (recognizer-intent executor support-listener) (:public)
    (dex-invoke-interface executor "~Executor;" "execute" "(~Runnable;)V"
      (dex-invoke-custom "~Runnable;" "run" "()V"
        (:invoke-static :self "lambda$checkRecognitionSupport$1" "(~RecognitionSupportCallback;)V")
        support-listener)))
  (:method "triggerModelDownload" "(~Intent;)V" (recognizer-intent) (:public))
  (:method "lambda$startListening$0" "(~RecognitionListener;)V" (l) (:private :static :synthetic)
    (dex-invoke-interface l "~RecognitionListener;" "onError" "(I)V" (java-sget "ERROR_CLIENT")))
  (:method "lambda$checkRecognitionSupport$1" "(~RecognitionSupportCallback;)V" (support-listener)
      (:private :static :synthetic)
    (dex-invoke-interface support-listener "~RecognitionSupportCallback;" "onError" "(I)V"
      (java-sget "ERROR_CANNOT_CHECK_SUPPORT"))))
