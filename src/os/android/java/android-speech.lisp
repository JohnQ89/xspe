;;;; android-speech.lisp - Java classes of android-speech, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/speech/RecognitionListener;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/speech/RecognitionListener.java")
  (:method "onReadyForSpeech" "(Landroid/os/Bundle;)V" (params) (:public :abstract))
  (:method "onBeginningOfSpeech" "()V" () (:public :abstract))
  (:method "onRmsChanged" "(F)V" (rmsd-b) (:public :abstract))
  (:method "onBufferReceived" "([B)V" (buffer) (:public :abstract))
  (:method "onEndOfSpeech" "()V" () (:public :abstract))
  (:method "onError" "(I)V" (error) (:public :abstract))
  (:method "onResults" "(Landroid/os/Bundle;)V" (results) (:public :abstract))
  (:method "onPartialResults" "(Landroid/os/Bundle;)V" (partial-results) (:public :abstract))
  (:method "onEvent" "(ILandroid/os/Bundle;)V" (event-type params) (:public :abstract))
  (:method "onSegmentResults" "(Landroid/os/Bundle;)V" (segment-results) (:public))
  (:method "onEndOfSegmentedSession" "()V" () (:public))
  (:method "onLanguageDetection" "(Landroid/os/Bundle;)V" (results) (:public)))
(java-class "Landroid/speech/RecognitionSupport;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/speech/RecognitionSupport.java")
  (:field "installed" "Ljava/util/List;" (:private :final))
  (:field "pending" "Ljava/util/List;" (:private :final))
  (:field "supported" "Ljava/util/List;" (:private :final))
  (:field "online" "Ljava/util/List;" (:private :final))
  (:method "<init>" "(Ljava/util/List;Ljava/util/List;Ljava/util/List;Ljava/util/List;)V"
      (installed pending supported online) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "installed" "Ljava/util/List;" installed)
    (java-set-field "pending" "Ljava/util/List;" pending)
    (java-set-field "supported" "Ljava/util/List;" supported)
    (java-set-field "online" "Ljava/util/List;" online))
  (:method "getInstalledOnDeviceLanguages" "()Ljava/util/List;" () (:public)
    (java-return (java-field "installed" "Ljava/util/List;")))
  (:method "getPendingOnDeviceLanguages" "()Ljava/util/List;" () (:public)
    (java-return (java-field "pending" "Ljava/util/List;")))
  (:method "getSupportedOnDeviceLanguages" "()Ljava/util/List;" () (:public)
    (java-return (java-field "supported" "Ljava/util/List;")))
  (:method "getOnlineLanguages" "()Ljava/util/List;" () (:public)
    (java-return (java-field "online" "Ljava/util/List;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/speech/RecognitionSupportCallback;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/speech/RecognitionSupportCallback.java")
  (:method "onSupportResult" "(Landroid/speech/RecognitionSupport;)V" (recognition-support)
      (:public :abstract))
  (:method "onError" "(I)V" (error) (:public :abstract)))
(java-class "Landroid/speech/SpeechRecognizer;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/speech/SpeechRecognizer.java")
  (:field "RESULTS_RECOGNITION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "results_recognition"))
  (:field "CONFIDENCE_SCORES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "confidence_scores"))
  (:field "ERROR_NETWORK_TIMEOUT" "I" (:public :static :final) 1)
  (:field "ERROR_NETWORK" "I" (:public :static :final) 2)
  (:field "ERROR_AUDIO" "I" (:public :static :final) 3)
  (:field "ERROR_SERVER" "I" (:public :static :final) 4)
  (:field "ERROR_CLIENT" "I" (:public :static :final) 5)
  (:field "ERROR_SPEECH_TIMEOUT" "I" (:public :static :final) 6)
  (:field "ERROR_NO_MATCH" "I" (:public :static :final) 7)
  (:field "ERROR_RECOGNIZER_BUSY" "I" (:public :static :final) 8)
  (:field "ERROR_INSUFFICIENT_PERMISSIONS" "I" (:public :static :final) 9)
  (:field "ERROR_TOO_MANY_REQUESTS" "I" (:public :static :final) 10)
  (:field "ERROR_SERVER_DISCONNECTED" "I" (:public :static :final) 11)
  (:field "ERROR_LANGUAGE_NOT_SUPPORTED" "I" (:public :static :final) 12)
  (:field "ERROR_LANGUAGE_UNAVAILABLE" "I" (:public :static :final) 13)
  (:field "ERROR_CANNOT_CHECK_SUPPORT" "I" (:public :static :final) 14)
  (:field "main" "Landroid/os/Handler;" (:private :final))
  (:field "listener" "Landroid/speech/RecognitionListener;" (:private))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "main" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
  (:method "isRecognitionAvailable" "(Landroid/content/Context;)Z" (context) (:public :static)
    (java-return 0))
  (:method "isOnDeviceRecognitionAvailable" "(Landroid/content/Context;)Z" (context) (:public :static)
    (java-return 0))
  (:method "createSpeechRecognizer" "(Landroid/content/Context;)Landroid/speech/SpeechRecognizer;" (context)
      (:public :static)
    (java-return (java-new :self "()V")))
  (:method "createSpeechRecognizer"
      "(Landroid/content/Context;Landroid/content/ComponentName;)Landroid/speech/SpeechRecognizer;"
      (context service-component) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "createOnDeviceSpeechRecognizer" "(Landroid/content/Context;)Landroid/speech/SpeechRecognizer;"
      (context) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "setRecognitionListener" "(Landroid/speech/RecognitionListener;)V" (listener) (:public)
    (java-set-field "listener" "Landroid/speech/RecognitionListener;" listener))
  (:method "startListening" "(Landroid/content/Intent;)V" (recognizer-intent) (:public)
    (let ((l (java-field "listener" "Landroid/speech/RecognitionListener;")))
      (when (dex-if-nez l)
        (dex-invoke-virtual (java-field "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
          "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-static :self "lambda$startListening$0" "(Landroid/speech/RecognitionListener;)V") l)))))
  (:method "stopListening" "()V" () (:public))
  (:method "cancel" "()V" () (:public))
  (:method "destroy" "()V" () (:public) (java-set-field "listener" "Landroid/speech/RecognitionListener;" 0))
  (:method "checkRecognitionSupport"
      "(Landroid/content/Intent;Ljava/util/concurrent/Executor;Landroid/speech/RecognitionSupportCallback;)V"
      (recognizer-intent executor support-listener) (:public)
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$checkRecognitionSupport$1"
          "(Landroid/speech/RecognitionSupportCallback;)V") support-listener)))
  (:method "triggerModelDownload" "(Landroid/content/Intent;)V" (recognizer-intent) (:public))
  (:method "lambda$startListening$0" "(Landroid/speech/RecognitionListener;)V" (l)
      (:private :static :synthetic)
    (dex-invoke-interface l "Landroid/speech/RecognitionListener;" "onError" "(I)V"
      (dex-sget :self "ERROR_CLIENT" "I")))
  (:method "lambda$checkRecognitionSupport$1" "(Landroid/speech/RecognitionSupportCallback;)V"
      (support-listener) (:private :static :synthetic)
    (dex-invoke-interface support-listener "Landroid/speech/RecognitionSupportCallback;" "onError" "(I)V"
      (dex-sget :self "ERROR_CANNOT_CHECK_SUPPORT" "I"))))
