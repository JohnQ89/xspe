;;;; android-adservices.lisp - Java classes of android-adservices, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/adservices/adid/AdId;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/adservices/adid/AdId.java")
  (:field "ZERO_OUT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "00000000-0000-0000-0000-000000000000"))
  (:field "adId" "Ljava/lang/String;" (:private :final))
  (:field "limitAdTracking" "Z" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Z)V" (ad-id is-limit-ad-tracking-enabled) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "adId" "Ljava/lang/String;" ad-id)
    (java-set-field "limitAdTracking" "Z" is-limit-ad-tracking-enabled))
  (:method "getAdId" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "adId" "Ljava/lang/String;")))
  (:method "isLimitAdTrackingEnabled" "()Z" () (:public) (java-return (java-field "limitAdTracking" "Z")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance a :self o)
                              (dex-if-nez (dex-invoke-virtual (java-field "adId" "Ljava/lang/String;")
                                            "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                            (dex-iget-object a :self "adId" "Ljava/lang/String;"))))
                            (dex-if-eq (java-field "limitAdTracking" "Z")
                              (dex-iget-boolean a :self "limitAdTracking" "Z"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-mul-int
                     (dex-invoke-virtual (java-field "adId" "Ljava/lang/String;") "Ljava/lang/String;"
                       "hashCode" "()I") 2) (if (dex-if-nez (java-field "limitAdTracking" "Z")) 1 0)))))
(java-class "Landroid/adservices/adid/AdIdManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/adservices/adid/AdIdManager.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "get" "(Landroid/content/Context;)Landroid/adservices/adid/AdIdManager;" (context)
      (:public :static)
    (java-return (java-new :self "()V")))
  (:method "getAdId" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V" (executor callback)
      (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor callback))
  (:method "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V" (executor receiver)
      (:private :static)
    (when (dex-if-eqz receiver) (java-return))
    (let ((r (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
               (:invoke-static :self "lambda$unavailable$0" "(Landroid/os/OutcomeReceiver;)V") receiver)))
      (if (dex-if-nez executor)
        (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V" r)
        (dex-invoke-interface r "Ljava/lang/Runnable;" "run" "()V"))))
  (:method "lambda$unavailable$0" "(Landroid/os/OutcomeReceiver;)V" (receiver) (:private :static :synthetic)
    (dex-invoke-interface receiver "Landroid/os/OutcomeReceiver;" "onError" "(Ljava/lang/Throwable;)V"
      (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
        (dex-const-string "AdServices is not available")))))
(java-class "Landroid/adservices/adselection/AdSelectionConfig;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/adservices/adselection/AdSelectionConfig.java")
  (:field "seller" "Landroid/adservices/common/AdTechIdentifier;" (:private :final))
  (:field "decisionLogicUri" "Landroid/net/Uri;" (:private :final))
  (:field "trustedScoringSignalsUri" "Landroid/net/Uri;" (:private :final))
  (:field "buyers" "Ljava/util/List;" (:private :final))
  (:field "adSelectionSignals" "Landroid/adservices/common/AdSelectionSignals;" (:private :final))
  (:field "sellerSignals" "Landroid/adservices/common/AdSelectionSignals;" (:private :final))
  (:field "perBuyerSignals" "Ljava/util/Map;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/adservices/adselection/AdSelectionConfig$Builder;)V" (b)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "seller" "Landroid/adservices/common/AdTechIdentifier;"
      (dex-iget-object b "Landroid/adservices/adselection/AdSelectionConfig$Builder;" "seller"
        "Landroid/adservices/common/AdTechIdentifier;"))
    (java-set-field "decisionLogicUri" "Landroid/net/Uri;"
      (dex-iget-object b "Landroid/adservices/adselection/AdSelectionConfig$Builder;" "decisionLogicUri"
        "Landroid/net/Uri;"))
    (java-set-field "trustedScoringSignalsUri" "Landroid/net/Uri;"
      (dex-iget-object b "Landroid/adservices/adselection/AdSelectionConfig$Builder;"
        "trustedScoringSignalsUri" "Landroid/net/Uri;"))
    (java-set-field "buyers" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
        (dex-iget-object b "Landroid/adservices/adselection/AdSelectionConfig$Builder;" "buyers"
          "Ljava/util/List;")))
    (java-set-field "adSelectionSignals" "Landroid/adservices/common/AdSelectionSignals;"
      (dex-iget-object b "Landroid/adservices/adselection/AdSelectionConfig$Builder;" "adSelectionSignals"
        "Landroid/adservices/common/AdSelectionSignals;"))
    (java-set-field "sellerSignals" "Landroid/adservices/common/AdSelectionSignals;"
      (dex-iget-object b "Landroid/adservices/adselection/AdSelectionConfig$Builder;" "sellerSignals"
        "Landroid/adservices/common/AdSelectionSignals;"))
    (java-set-field "perBuyerSignals" "Ljava/util/Map;"
      (dex-invoke-static "Ljava/util/Map;" "copyOf" "(Ljava/util/Map;)Ljava/util/Map;"
        (dex-iget-object b "Landroid/adservices/adselection/AdSelectionConfig$Builder;" "perBuyerSignals"
          "Ljava/util/Map;"))))
  (:method "getSeller" "()Landroid/adservices/common/AdTechIdentifier;" () (:public)
    (java-return (java-field "seller" "Landroid/adservices/common/AdTechIdentifier;")))
  (:method "getDecisionLogicUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "decisionLogicUri" "Landroid/net/Uri;")))
  (:method "getCustomAudienceBuyers" "()Ljava/util/List;" () (:public)
    (java-return (java-field "buyers" "Ljava/util/List;")))
  (:method "getAdSelectionSignals" "()Landroid/adservices/common/AdSelectionSignals;" () (:public)
    (java-return (java-field "adSelectionSignals" "Landroid/adservices/common/AdSelectionSignals;")))
  (:method "getSellerSignals" "()Landroid/adservices/common/AdSelectionSignals;" () (:public)
    (java-return (java-field "sellerSignals" "Landroid/adservices/common/AdSelectionSignals;")))
  (:method "getPerBuyerSignals" "()Ljava/util/Map;" () (:public)
    (java-return (java-field "perBuyerSignals" "Ljava/util/Map;")))
  (:method "getTrustedScoringSignalsUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "trustedScoringSignalsUri" "Landroid/net/Uri;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/adservices/adselection/AdSelectionConfig$1;" "()V"))))
(java-class "Landroid/adservices/adselection/AdSelectionConfig$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/adservices/adselection/AdSelectionConfig.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/adservices/adselection/AdSelectionConfig;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/adservices/adselection/AdSelectionConfig;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/adservices/adselection/AdSelectionConfig;" (size) (:public)
    (java-return (dex-new-array "[Landroid/adservices/adselection/AdSelectionConfig;" size))))
(java-class "Landroid/adservices/adselection/AdSelectionConfig$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/adselection/AdSelectionConfig.java"
    :outer "Landroid/adservices/adselection/AdSelectionConfig;")
  (:field "seller" "Landroid/adservices/common/AdTechIdentifier;" (:private))
  (:field "decisionLogicUri" "Landroid/net/Uri;" (:private))
  (:field "trustedScoringSignalsUri" "Landroid/net/Uri;" (:private))
  (:field "buyers" "Ljava/util/List;" (:private))
  (:field "adSelectionSignals" "Landroid/adservices/common/AdSelectionSignals;" (:private))
  (:field "sellerSignals" "Landroid/adservices/common/AdSelectionSignals;" (:private))
  (:field "perBuyerSignals" "Ljava/util/Map;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "buyers" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;"))
    (java-set-field "adSelectionSignals" "Landroid/adservices/common/AdSelectionSignals;"
      (dex-sget-object "Landroid/adservices/common/AdSelectionSignals;" "EMPTY"
        "Landroid/adservices/common/AdSelectionSignals;"))
    (java-set-field "sellerSignals" "Landroid/adservices/common/AdSelectionSignals;"
      (dex-sget-object "Landroid/adservices/common/AdSelectionSignals;" "EMPTY"
        "Landroid/adservices/common/AdSelectionSignals;"))
    (java-set-field "perBuyerSignals" "Ljava/util/Map;"
      (dex-invoke-static "Ljava/util/Map;" "of" "()Ljava/util/Map;")))
  (:method "setSeller"
      "(Landroid/adservices/common/AdTechIdentifier;)Landroid/adservices/adselection/AdSelectionConfig$Builder;"
      (seller) (:public)
    (java-set-field "seller" "Landroid/adservices/common/AdTechIdentifier;" seller)
    (java-return this))
  (:method "setDecisionLogicUri"
      "(Landroid/net/Uri;)Landroid/adservices/adselection/AdSelectionConfig$Builder;" (uri) (:public)
    (java-set-field "decisionLogicUri" "Landroid/net/Uri;" uri)
    (java-return this))
  (:method "setCustomAudienceBuyers"
      "(Ljava/util/List;)Landroid/adservices/adselection/AdSelectionConfig$Builder;" (custom-audience-buyers)
      (:public)
    (java-set-field "buyers" "Ljava/util/List;" custom-audience-buyers)
    (java-return this))
  (:method "setAdSelectionSignals"
      "(Landroid/adservices/common/AdSelectionSignals;)Landroid/adservices/adselection/AdSelectionConfig$Builder;"
      (signals) (:public)
    (java-set-field "adSelectionSignals" "Landroid/adservices/common/AdSelectionSignals;" signals)
    (java-return this))
  (:method "setSellerSignals"
      "(Landroid/adservices/common/AdSelectionSignals;)Landroid/adservices/adselection/AdSelectionConfig$Builder;"
      (signals) (:public)
    (java-set-field "sellerSignals" "Landroid/adservices/common/AdSelectionSignals;" signals)
    (java-return this))
  (:method "setPerBuyerSignals" "(Ljava/util/Map;)Landroid/adservices/adselection/AdSelectionConfig$Builder;"
      (signals) (:public)
    (java-set-field "perBuyerSignals" "Ljava/util/Map;" signals)
    (java-return this))
  (:method "setTrustedScoringSignalsUri"
      "(Landroid/net/Uri;)Landroid/adservices/adselection/AdSelectionConfig$Builder;" (uri) (:public)
    (java-set-field "trustedScoringSignalsUri" "Landroid/net/Uri;" uri)
    (java-return this))
  (:method "build" "()Landroid/adservices/adselection/AdSelectionConfig;" () (:public)
    (java-return (java-new "Landroid/adservices/adselection/AdSelectionConfig;"
                   "(Landroid/adservices/adselection/AdSelectionConfig$Builder;)V" this))))
(java-class "Landroid/adservices/adselection/AdSelectionManager;"
  (:super "Ljava/lang/Object;" :access (:public)
    :source "android/adservices/adselection/AdSelectionManager.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "get" "(Landroid/content/Context;)Landroid/adservices/adselection/AdSelectionManager;" (context)
      (:public :static)
    (java-return (java-new :self "()V")))
  (:method "selectAds"
      "(Landroid/adservices/adselection/AdSelectionConfig;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (ad-selection-config executor receiver) (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor receiver))
  (:method "reportImpression"
      "(Landroid/adservices/adselection/ReportImpressionRequest;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (request executor receiver) (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor receiver))
  (:method "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V" (executor receiver)
      (:private :static)
    (when (dex-if-eqz receiver) (java-return))
    (let ((r (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
               (:invoke-static :self "lambda$unavailable$0" "(Landroid/os/OutcomeReceiver;)V") receiver)))
      (if (dex-if-nez executor)
        (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V" r)
        (dex-invoke-interface r "Ljava/lang/Runnable;" "run" "()V"))))
  (:method "lambda$unavailable$0" "(Landroid/os/OutcomeReceiver;)V" (receiver) (:private :static :synthetic)
    (dex-invoke-interface receiver "Landroid/os/OutcomeReceiver;" "onError" "(Ljava/lang/Throwable;)V"
      (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
        (dex-const-string "AdServices is not available")))))
(java-class "Landroid/adservices/adselection/AdSelectionOutcome;"
  (:super "Ljava/lang/Object;" :access (:public)
    :source "android/adservices/adselection/AdSelectionOutcome.java")
  (:field "id" "J" (:private :final))
  (:field "renderUri" "Landroid/net/Uri;" (:private :final))
  (:method "<init>" "(JLandroid/net/Uri;)V" (id render-uri) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "id" "J" id)
    (java-set-field "renderUri" "Landroid/net/Uri;" render-uri))
  (:method "getAdSelectionId" "()J" () (:public) (java-return (java-field "id" "J")))
  (:method "getRenderUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "renderUri" "Landroid/net/Uri;"))))
(java-class "Landroid/adservices/adselection/ReportImpressionRequest;"
  (:super "Ljava/lang/Object;" :access (:public)
    :source "android/adservices/adselection/ReportImpressionRequest.java")
  (:field "adSelectionId" "J" (:private :final))
  (:field "config" "Landroid/adservices/adselection/AdSelectionConfig;" (:private :final))
  (:method "<init>" "(JLandroid/adservices/adselection/AdSelectionConfig;)V"
      (ad-selection-id ad-selection-config) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "adSelectionId" "J" ad-selection-id)
    (java-set-field "config" "Landroid/adservices/adselection/AdSelectionConfig;" ad-selection-config))
  (:method "getAdSelectionId" "()J" () (:public) (java-return (java-field "adSelectionId" "J")))
  (:method "getAdSelectionConfig" "()Landroid/adservices/adselection/AdSelectionConfig;" () (:public)
    (java-return (java-field "config" "Landroid/adservices/adselection/AdSelectionConfig;"))))
(java-class "Landroid/adservices/appsetid/AppSetId;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/adservices/appsetid/AppSetId.java")
  (:field "SCOPE_APP" "I" (:public :static :final) 1)
  (:field "SCOPE_DEVELOPER" "I" (:public :static :final) 2)
  (:field "id" "Ljava/lang/String;" (:private :final))
  (:field "scope" "I" (:private :final))
  (:method "<init>" "(Ljava/lang/String;I)V" (app-set-id app-set-id-scope) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "id" "Ljava/lang/String;" app-set-id)
    (java-set-field "scope" "I" app-set-id-scope))
  (:method "getId" "()Ljava/lang/String;" () (:public) (java-return (java-field "id" "Ljava/lang/String;")))
  (:method "getScope" "()I" () (:public) (java-return (java-field "scope" "I")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance a :self o)
                              (dex-if-nez (dex-invoke-virtual (java-field "id" "Ljava/lang/String;")
                                            "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                            (dex-iget-object a :self "id" "Ljava/lang/String;"))))
                            (dex-if-eq (java-field "scope" "I") (dex-iget a :self "scope" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-mul-int
                     (dex-invoke-virtual (java-field "id" "Ljava/lang/String;") "Ljava/lang/String;"
                       "hashCode" "()I") 31) (java-field "scope" "I")))))
(java-class "Landroid/adservices/appsetid/AppSetIdManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/adservices/appsetid/AppSetIdManager.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "get" "(Landroid/content/Context;)Landroid/adservices/appsetid/AppSetIdManager;" (context)
      (:public :static)
    (java-return (java-new :self "()V")))
  (:method "getAppSetId" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V" (executor callback)
      (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor callback))
  (:method "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V" (executor receiver)
      (:private :static)
    (when (dex-if-eqz receiver) (java-return))
    (let ((r (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
               (:invoke-static :self "lambda$unavailable$0" "(Landroid/os/OutcomeReceiver;)V") receiver)))
      (if (dex-if-nez executor)
        (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V" r)
        (dex-invoke-interface r "Ljava/lang/Runnable;" "run" "()V"))))
  (:method "lambda$unavailable$0" "(Landroid/os/OutcomeReceiver;)V" (receiver) (:private :static :synthetic)
    (dex-invoke-interface receiver "Landroid/os/OutcomeReceiver;" "onError" "(Ljava/lang/Throwable;)V"
      (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
        (dex-const-string "AdServices is not available")))))
(java-class "Landroid/adservices/common/AdData;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/adservices/common/AdData.java")
  (:field "renderUri" "Landroid/net/Uri;" (:private :final))
  (:field "metadata" "Ljava/lang/String;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/net/Uri;Ljava/lang/String;)V" (render-uri metadata) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "renderUri" "Landroid/net/Uri;" render-uri)
    (java-set-field "metadata" "Ljava/lang/String;" metadata))
  (:method "getRenderUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "renderUri" "Landroid/net/Uri;")))
  (:method "getMetadata" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "metadata" "Ljava/lang/String;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/adservices/common/AdData$1;" "()V"))))
(java-class "Landroid/adservices/common/AdData$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/adservices/common/AdData.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/adservices/common/AdData;" (in) (:public)
    (java-return (dex-check-cast "Landroid/adservices/common/AdData;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/adservices/common/AdData;" (size) (:public)
    (java-return (dex-new-array "[Landroid/adservices/common/AdData;" size))))
(java-class "Landroid/adservices/common/AdData$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/common/AdData.java" :outer "Landroid/adservices/common/AdData;")
  (:field "renderUri" "Landroid/net/Uri;" (:private))
  (:field "metadata" "Ljava/lang/String;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setRenderUri" "(Landroid/net/Uri;)Landroid/adservices/common/AdData$Builder;" (render-uri)
      (:public)
    (java-set-field "renderUri" "Landroid/net/Uri;" render-uri)
    (java-return this))
  (:method "setMetadata" "(Ljava/lang/String;)Landroid/adservices/common/AdData$Builder;" (metadata) (:public)
    (java-set-field "metadata" "Ljava/lang/String;" metadata)
    (java-return this))
  (:method "build" "()Landroid/adservices/common/AdData;" () (:public)
    (java-return (java-new "Landroid/adservices/common/AdData;" "(Landroid/net/Uri;Ljava/lang/String;)V"
                   (java-field "renderUri" "Landroid/net/Uri;") (java-field "metadata" "Ljava/lang/String;")))))
(java-class "Landroid/adservices/common/AdSelectionSignals;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/adservices/common/AdSelectionSignals.java")
  (:field "EMPTY" "Landroid/adservices/common/AdSelectionSignals;" (:public :static :final))
  (:field "signals" "Ljava/lang/String;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;)V" (signals) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "signals" "Ljava/lang/String;" signals))
  (:method "fromString" "(Ljava/lang/String;)Landroid/adservices/common/AdSelectionSignals;" (source)
      (:public :static)
    (when (dex-if-eqz source)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "source"))))
    (java-return (java-new :self "(Ljava/lang/String;)V" source)))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "signals" "Ljava/lang/String;")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((s 0))
      (block method
        (java-return (b2i (and
                            (java-instance s :self o)
                            (dex-if-nez (dex-invoke-virtual (java-field "signals" "Ljava/lang/String;")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                          (dex-iget-object s :self "signals" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "signals" "Ljava/lang/String;") "Ljava/lang/String;"
                   "hashCode" "()I")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "EMPTY"
      :self (dex-invoke-static :self "fromString"
              "(Ljava/lang/String;)Landroid/adservices/common/AdSelectionSignals;" (dex-const-string "{}")))
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/adservices/common/AdSelectionSignals$1;" "()V"))))
(java-class "Landroid/adservices/common/AdSelectionSignals$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/adservices/common/AdSelectionSignals.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/adservices/common/AdSelectionSignals;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/adservices/common/AdSelectionSignals;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/adservices/common/AdSelectionSignals;" (size) (:public)
    (java-return (dex-new-array "[Landroid/adservices/common/AdSelectionSignals;" size))))
(java-class "Landroid/adservices/common/AdTechIdentifier;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/adservices/common/AdTechIdentifier.java")
  (:field "id" "Ljava/lang/String;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;)V" (id) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "id" "Ljava/lang/String;" id))
  (:method "fromString" "(Ljava/lang/String;)Landroid/adservices/common/AdTechIdentifier;" (source)
      (:public :static)
    (when (dex-if-eqz source)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "source"))))
    (java-return (java-new :self "(Ljava/lang/String;)V" source)))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "id" "Ljava/lang/String;")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((t% 0))
      (block method
        (java-return (b2i (and
                            (java-instance t% :self o)
                            (dex-if-nez (dex-invoke-virtual (java-field "id" "Ljava/lang/String;")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                          (dex-iget-object t% :self "id" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "id" "Ljava/lang/String;") "Ljava/lang/String;" "hashCode"
                   "()I")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/adservices/common/AdTechIdentifier$1;" "()V"))))
(java-class "Landroid/adservices/common/AdTechIdentifier$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/adservices/common/AdTechIdentifier.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/adservices/common/AdTechIdentifier;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/adservices/common/AdTechIdentifier;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/adservices/common/AdTechIdentifier;" (size) (:public)
    (java-return (dex-new-array "[Landroid/adservices/common/AdTechIdentifier;" size))))
(java-class "Landroid/adservices/customaudience/CustomAudience;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/adservices/customaudience/CustomAudience.java")
  (:field "buyer" "Landroid/adservices/common/AdTechIdentifier;" (:private :final))
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "activationTime" "Ljava/time/Instant;" (:private :final))
  (:field "expirationTime" "Ljava/time/Instant;" (:private :final))
  (:field "dailyUpdateUri" "Landroid/net/Uri;" (:private :final))
  (:field "biddingLogicUri" "Landroid/net/Uri;" (:private :final))
  (:field "userBiddingSignals" "Landroid/adservices/common/AdSelectionSignals;" (:private :final))
  (:field "trustedBiddingData" "Landroid/adservices/customaudience/TrustedBiddingData;" (:private :final))
  (:field "ads" "Ljava/util/List;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/adservices/customaudience/CustomAudience$Builder;)V" (b)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "buyer" "Landroid/adservices/common/AdTechIdentifier;"
      (dex-iget-object b "Landroid/adservices/customaudience/CustomAudience$Builder;" "buyer"
        "Landroid/adservices/common/AdTechIdentifier;"))
    (java-set-field "name" "Ljava/lang/String;"
      (dex-iget-object b "Landroid/adservices/customaudience/CustomAudience$Builder;" "name"
        "Ljava/lang/String;"))
    (java-set-field "activationTime" "Ljava/time/Instant;"
      (dex-iget-object b "Landroid/adservices/customaudience/CustomAudience$Builder;" "activationTime"
        "Ljava/time/Instant;"))
    (java-set-field "expirationTime" "Ljava/time/Instant;"
      (dex-iget-object b "Landroid/adservices/customaudience/CustomAudience$Builder;" "expirationTime"
        "Ljava/time/Instant;"))
    (java-set-field "dailyUpdateUri" "Landroid/net/Uri;"
      (dex-iget-object b "Landroid/adservices/customaudience/CustomAudience$Builder;" "dailyUpdateUri"
        "Landroid/net/Uri;"))
    (java-set-field "biddingLogicUri" "Landroid/net/Uri;"
      (dex-iget-object b "Landroid/adservices/customaudience/CustomAudience$Builder;" "biddingLogicUri"
        "Landroid/net/Uri;"))
    (java-set-field "userBiddingSignals" "Landroid/adservices/common/AdSelectionSignals;"
      (dex-iget-object b "Landroid/adservices/customaudience/CustomAudience$Builder;" "userBiddingSignals"
        "Landroid/adservices/common/AdSelectionSignals;"))
    (java-set-field "trustedBiddingData" "Landroid/adservices/customaudience/TrustedBiddingData;"
      (dex-iget-object b "Landroid/adservices/customaudience/CustomAudience$Builder;" "trustedBiddingData"
        "Landroid/adservices/customaudience/TrustedBiddingData;"))
    (java-set-field "ads" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
        (dex-iget-object b "Landroid/adservices/customaudience/CustomAudience$Builder;" "ads"
          "Ljava/util/List;"))))
  (:method "getBuyer" "()Landroid/adservices/common/AdTechIdentifier;" () (:public)
    (java-return (java-field "buyer" "Landroid/adservices/common/AdTechIdentifier;")))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "getActivationTime" "()Ljava/time/Instant;" () (:public)
    (java-return (java-field "activationTime" "Ljava/time/Instant;")))
  (:method "getExpirationTime" "()Ljava/time/Instant;" () (:public)
    (java-return (java-field "expirationTime" "Ljava/time/Instant;")))
  (:method "getDailyUpdateUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "dailyUpdateUri" "Landroid/net/Uri;")))
  (:method "getBiddingLogicUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "biddingLogicUri" "Landroid/net/Uri;")))
  (:method "getUserBiddingSignals" "()Landroid/adservices/common/AdSelectionSignals;" () (:public)
    (java-return (java-field "userBiddingSignals" "Landroid/adservices/common/AdSelectionSignals;")))
  (:method "getTrustedBiddingData" "()Landroid/adservices/customaudience/TrustedBiddingData;" () (:public)
    (java-return (java-field "trustedBiddingData" "Landroid/adservices/customaudience/TrustedBiddingData;")))
  (:method "getAds" "()Ljava/util/List;" () (:public) (java-return (java-field "ads" "Ljava/util/List;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/adservices/customaudience/CustomAudience$1;" "()V"))))
(java-class "Landroid/adservices/customaudience/CustomAudience$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/adservices/customaudience/CustomAudience.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/adservices/customaudience/CustomAudience;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/adservices/customaudience/CustomAudience;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/adservices/customaudience/CustomAudience;" (size) (:public)
    (java-return (dex-new-array "[Landroid/adservices/customaudience/CustomAudience;" size))))
(java-class "Landroid/adservices/customaudience/CustomAudience$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/customaudience/CustomAudience.java"
    :outer "Landroid/adservices/customaudience/CustomAudience;")
  (:field "buyer" "Landroid/adservices/common/AdTechIdentifier;" (:private))
  (:field "name" "Ljava/lang/String;" (:private))
  (:field "activationTime" "Ljava/time/Instant;" (:private))
  (:field "expirationTime" "Ljava/time/Instant;" (:private))
  (:field "dailyUpdateUri" "Landroid/net/Uri;" (:private))
  (:field "biddingLogicUri" "Landroid/net/Uri;" (:private))
  (:field "userBiddingSignals" "Landroid/adservices/common/AdSelectionSignals;" (:private))
  (:field "trustedBiddingData" "Landroid/adservices/customaudience/TrustedBiddingData;" (:private))
  (:field "ads" "Ljava/util/List;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "ads" "Ljava/util/List;" (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")))
  (:method "setBuyer"
      "(Landroid/adservices/common/AdTechIdentifier;)Landroid/adservices/customaudience/CustomAudience$Builder;"
      (buyer) (:public)
    (java-set-field "buyer" "Landroid/adservices/common/AdTechIdentifier;" buyer)
    (java-return this))
  (:method "setName" "(Ljava/lang/String;)Landroid/adservices/customaudience/CustomAudience$Builder;" (name)
      (:public)
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-return this))
  (:method "setActivationTime"
      "(Ljava/time/Instant;)Landroid/adservices/customaudience/CustomAudience$Builder;" (activation-time)
      (:public)
    (java-set-field "activationTime" "Ljava/time/Instant;" activation-time)
    (java-return this))
  (:method "setExpirationTime"
      "(Ljava/time/Instant;)Landroid/adservices/customaudience/CustomAudience$Builder;" (expiration-time)
      (:public)
    (java-set-field "expirationTime" "Ljava/time/Instant;" expiration-time)
    (java-return this))
  (:method "setDailyUpdateUri" "(Landroid/net/Uri;)Landroid/adservices/customaudience/CustomAudience$Builder;"
      (daily-update-uri) (:public)
    (java-set-field "dailyUpdateUri" "Landroid/net/Uri;" daily-update-uri)
    (java-return this))
  (:method "setBiddingLogicUri"
      "(Landroid/net/Uri;)Landroid/adservices/customaudience/CustomAudience$Builder;" (bidding-logic-uri)
      (:public)
    (java-set-field "biddingLogicUri" "Landroid/net/Uri;" bidding-logic-uri)
    (java-return this))
  (:method "setUserBiddingSignals"
      "(Landroid/adservices/common/AdSelectionSignals;)Landroid/adservices/customaudience/CustomAudience$Builder;"
      (signals) (:public)
    (java-set-field "userBiddingSignals" "Landroid/adservices/common/AdSelectionSignals;" signals)
    (java-return this))
  (:method "setTrustedBiddingData"
      "(Landroid/adservices/customaudience/TrustedBiddingData;)Landroid/adservices/customaudience/CustomAudience$Builder;"
      (data) (:public)
    (java-set-field "trustedBiddingData" "Landroid/adservices/customaudience/TrustedBiddingData;" data)
    (java-return this))
  (:method "setAds" "(Ljava/util/List;)Landroid/adservices/customaudience/CustomAudience$Builder;" (ads)
      (:public)
    (java-set-field "ads" "Ljava/util/List;"
      (if (dex-if-nez ads) ads (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")))
    (java-return this))
  (:method "build" "()Landroid/adservices/customaudience/CustomAudience;" () (:public)
    (java-return (java-new "Landroid/adservices/customaudience/CustomAudience;"
                   "(Landroid/adservices/customaudience/CustomAudience$Builder;)V" this))))
(java-class "Landroid/adservices/customaudience/CustomAudienceManager;"
  (:super "Ljava/lang/Object;" :access (:public)
    :source "android/adservices/customaudience/CustomAudienceManager.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "get" "(Landroid/content/Context;)Landroid/adservices/customaudience/CustomAudienceManager;"
      (context) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "joinCustomAudience"
      "(Landroid/adservices/customaudience/JoinCustomAudienceRequest;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (join-custom-audience-request executor receiver) (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor receiver))
  (:method "leaveCustomAudience"
      "(Landroid/adservices/customaudience/LeaveCustomAudienceRequest;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (leave-custom-audience-request executor receiver) (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor receiver))
  (:method "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V" (executor receiver)
      (:private :static)
    (when (dex-if-eqz receiver) (java-return))
    (let ((r (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
               (:invoke-static :self "lambda$unavailable$0" "(Landroid/os/OutcomeReceiver;)V") receiver)))
      (if (dex-if-nez executor)
        (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V" r)
        (dex-invoke-interface r "Ljava/lang/Runnable;" "run" "()V"))))
  (:method "lambda$unavailable$0" "(Landroid/os/OutcomeReceiver;)V" (receiver) (:private :static :synthetic)
    (dex-invoke-interface receiver "Landroid/os/OutcomeReceiver;" "onError" "(Ljava/lang/Throwable;)V"
      (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
        (dex-const-string "AdServices is not available")))))
(java-class "Landroid/adservices/customaudience/JoinCustomAudienceRequest;"
  (:super "Ljava/lang/Object;" :access (:public)
    :source "android/adservices/customaudience/JoinCustomAudienceRequest.java")
  (:field "audience" "Landroid/adservices/customaudience/CustomAudience;" (:private :final))
  (:method "<init>" "(Landroid/adservices/customaudience/CustomAudience;)V" (audience) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "audience" "Landroid/adservices/customaudience/CustomAudience;" audience))
  (:method "getCustomAudience" "()Landroid/adservices/customaudience/CustomAudience;" () (:public)
    (java-return (java-field "audience" "Landroid/adservices/customaudience/CustomAudience;"))))
(java-class "Landroid/adservices/customaudience/JoinCustomAudienceRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/customaudience/JoinCustomAudienceRequest.java"
    :outer "Landroid/adservices/customaudience/JoinCustomAudienceRequest;")
  (:field "audience" "Landroid/adservices/customaudience/CustomAudience;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setCustomAudience"
      "(Landroid/adservices/customaudience/CustomAudience;)Landroid/adservices/customaudience/JoinCustomAudienceRequest$Builder;"
      (custom-audience) (:public)
    (java-set-field "audience" "Landroid/adservices/customaudience/CustomAudience;" custom-audience)
    (java-return this))
  (:method "build" "()Landroid/adservices/customaudience/JoinCustomAudienceRequest;" () (:public)
    (java-return (java-new "Landroid/adservices/customaudience/JoinCustomAudienceRequest;"
                   "(Landroid/adservices/customaudience/CustomAudience;)V"
                   (java-field "audience" "Landroid/adservices/customaudience/CustomAudience;")))))
(java-class "Landroid/adservices/customaudience/LeaveCustomAudienceRequest;"
  (:super "Ljava/lang/Object;" :access (:public)
    :source "android/adservices/customaudience/LeaveCustomAudienceRequest.java")
  (:field "buyer" "Landroid/adservices/common/AdTechIdentifier;" (:private :final))
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Landroid/adservices/common/AdTechIdentifier;Ljava/lang/String;)V" (buyer name)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "buyer" "Landroid/adservices/common/AdTechIdentifier;" buyer)
    (java-set-field "name" "Ljava/lang/String;" name))
  (:method "getBuyer" "()Landroid/adservices/common/AdTechIdentifier;" () (:public)
    (java-return (java-field "buyer" "Landroid/adservices/common/AdTechIdentifier;")))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;"))))
(java-class "Landroid/adservices/customaudience/LeaveCustomAudienceRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/customaudience/LeaveCustomAudienceRequest.java"
    :outer "Landroid/adservices/customaudience/LeaveCustomAudienceRequest;")
  (:field "buyer" "Landroid/adservices/common/AdTechIdentifier;" (:private))
  (:field "name" "Ljava/lang/String;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setBuyer"
      "(Landroid/adservices/common/AdTechIdentifier;)Landroid/adservices/customaudience/LeaveCustomAudienceRequest$Builder;"
      (buyer) (:public)
    (java-set-field "buyer" "Landroid/adservices/common/AdTechIdentifier;" buyer)
    (java-return this))
  (:method "setName"
      "(Ljava/lang/String;)Landroid/adservices/customaudience/LeaveCustomAudienceRequest$Builder;" (name)
      (:public)
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-return this))
  (:method "build" "()Landroid/adservices/customaudience/LeaveCustomAudienceRequest;" () (:public)
    (java-return (java-new "Landroid/adservices/customaudience/LeaveCustomAudienceRequest;"
                   "(Landroid/adservices/common/AdTechIdentifier;Ljava/lang/String;)V"
                   (java-field "buyer" "Landroid/adservices/common/AdTechIdentifier;")
                   (java-field "name" "Ljava/lang/String;")))))
(java-class "Landroid/adservices/customaudience/TrustedBiddingData;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/adservices/customaudience/TrustedBiddingData.java")
  (:field "uri" "Landroid/net/Uri;" (:private :final))
  (:field "keys" "Ljava/util/List;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/net/Uri;Ljava/util/List;)V" (uri keys) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "uri" "Landroid/net/Uri;" uri)
    (java-set-field "keys" "Ljava/util/List;" keys))
  (:method "getTrustedBiddingUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "uri" "Landroid/net/Uri;")))
  (:method "getTrustedBiddingKeys" "()Ljava/util/List;" () (:public)
    (java-return (java-field "keys" "Ljava/util/List;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/adservices/customaudience/TrustedBiddingData$1;" "()V"))))
(java-class "Landroid/adservices/customaudience/TrustedBiddingData$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/adservices/customaudience/TrustedBiddingData.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/adservices/customaudience/TrustedBiddingData;"
      (in) (:public)
    (java-return (dex-check-cast "Landroid/adservices/customaudience/TrustedBiddingData;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/adservices/customaudience/TrustedBiddingData;" (size) (:public)
    (java-return (dex-new-array "[Landroid/adservices/customaudience/TrustedBiddingData;" size))))
(java-class "Landroid/adservices/customaudience/TrustedBiddingData$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/customaudience/TrustedBiddingData.java"
    :outer "Landroid/adservices/customaudience/TrustedBiddingData;")
  (:field "uri" "Landroid/net/Uri;" (:private))
  (:field "keys" "Ljava/util/List;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keys" "Ljava/util/List;" (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")))
  (:method "setTrustedBiddingUri"
      "(Landroid/net/Uri;)Landroid/adservices/customaudience/TrustedBiddingData$Builder;"
      (trusted-bidding-uri) (:public)
    (java-set-field "uri" "Landroid/net/Uri;" trusted-bidding-uri)
    (java-return this))
  (:method "setTrustedBiddingKeys"
      "(Ljava/util/List;)Landroid/adservices/customaudience/TrustedBiddingData$Builder;"
      (trusted-bidding-keys) (:public)
    (java-set-field "keys" "Ljava/util/List;" trusted-bidding-keys)
    (java-return this))
  (:method "build" "()Landroid/adservices/customaudience/TrustedBiddingData;" () (:public)
    (java-return (java-new "Landroid/adservices/customaudience/TrustedBiddingData;"
                   "(Landroid/net/Uri;Ljava/util/List;)V" (java-field "uri" "Landroid/net/Uri;")
                   (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
                     (java-field "keys" "Ljava/util/List;"))))))
(java-class "Landroid/adservices/measurement/DeletionRequest;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/adservices/measurement/DeletionRequest.java")
  (:field "DELETION_MODE_ALL" "I" (:public :static :final) 0)
  (:field "DELETION_MODE_EXCLUDE_INTERNAL_DATA" "I" (:public :static :final) 1)
  (:field "MATCH_BEHAVIOR_DELETE" "I" (:public :static :final) 0)
  (:field "MATCH_BEHAVIOR_PRESERVE" "I" (:public :static :final) 1)
  (:field "deletionMode" "I" (:private :final))
  (:field "matchBehavior" "I" (:private :final))
  (:field "start" "Ljava/time/Instant;" (:private :final))
  (:field "end" "Ljava/time/Instant;" (:private :final))
  (:field "originUris" "Ljava/util/List;" (:private :final))
  (:field "domainUris" "Ljava/util/List;" (:private :final))
  (:method "<init>" "(Landroid/adservices/measurement/DeletionRequest$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "deletionMode" "I"
      (dex-iget b "Landroid/adservices/measurement/DeletionRequest$Builder;" "deletionMode" "I"))
    (java-set-field "matchBehavior" "I"
      (dex-iget b "Landroid/adservices/measurement/DeletionRequest$Builder;" "matchBehavior" "I"))
    (java-set-field "start" "Ljava/time/Instant;"
      (dex-iget-object b "Landroid/adservices/measurement/DeletionRequest$Builder;" "start"
        "Ljava/time/Instant;"))
    (java-set-field "end" "Ljava/time/Instant;"
      (dex-iget-object b "Landroid/adservices/measurement/DeletionRequest$Builder;" "end"
        "Ljava/time/Instant;"))
    (java-set-field "originUris" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
        (dex-iget-object b "Landroid/adservices/measurement/DeletionRequest$Builder;" "originUris"
          "Ljava/util/List;")))
    (java-set-field "domainUris" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
        (dex-iget-object b "Landroid/adservices/measurement/DeletionRequest$Builder;" "domainUris"
          "Ljava/util/List;"))))
  (:method "getDeletionMode" "()I" () (:public) (java-return (java-field "deletionMode" "I")))
  (:method "getMatchBehavior" "()I" () (:public) (java-return (java-field "matchBehavior" "I")))
  (:method "getStart" "()Ljava/time/Instant;" () (:public)
    (java-return (java-field "start" "Ljava/time/Instant;")))
  (:method "getEnd" "()Ljava/time/Instant;" () (:public)
    (java-return (java-field "end" "Ljava/time/Instant;")))
  (:method "getOriginUris" "()Ljava/util/List;" () (:public)
    (java-return (java-field "originUris" "Ljava/util/List;")))
  (:method "getDomainUris" "()Ljava/util/List;" () (:public)
    (java-return (java-field "domainUris" "Ljava/util/List;"))))
(java-class "Landroid/adservices/measurement/DeletionRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/measurement/DeletionRequest.java"
    :outer "Landroid/adservices/measurement/DeletionRequest;")
  (:field "deletionMode" "I" (:private))
  (:field "matchBehavior" "I" (:private))
  (:field "start" "Ljava/time/Instant;" (:private))
  (:field "end" "Ljava/time/Instant;" (:private))
  (:field "originUris" "Ljava/util/List;" (:private))
  (:field "domainUris" "Ljava/util/List;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "deletionMode" "I"
      (dex-sget "Landroid/adservices/measurement/DeletionRequest;" "DELETION_MODE_ALL" "I"))
    (java-set-field "matchBehavior" "I"
      (dex-sget "Landroid/adservices/measurement/DeletionRequest;" "MATCH_BEHAVIOR_DELETE" "I"))
    (java-set-field "start" "Ljava/time/Instant;"
      (dex-sget-object "Ljava/time/Instant;" "MIN" "Ljava/time/Instant;"))
    (java-set-field "end" "Ljava/time/Instant;"
      (dex-sget-object "Ljava/time/Instant;" "MAX" "Ljava/time/Instant;"))
    (java-set-field "originUris" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;"))
    (java-set-field "domainUris" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")))
  (:method "setDeletionMode" "(I)Landroid/adservices/measurement/DeletionRequest$Builder;" (deletion-mode)
      (:public)
    (java-set-field "deletionMode" "I" deletion-mode)
    (java-return this))
  (:method "setMatchBehavior" "(I)Landroid/adservices/measurement/DeletionRequest$Builder;" (match-behavior)
      (:public)
    (java-set-field "matchBehavior" "I" match-behavior)
    (java-return this))
  (:method "setStart" "(Ljava/time/Instant;)Landroid/adservices/measurement/DeletionRequest$Builder;" (start)
      (:public)
    (java-set-field "start" "Ljava/time/Instant;" start)
    (java-return this))
  (:method "setEnd" "(Ljava/time/Instant;)Landroid/adservices/measurement/DeletionRequest$Builder;" (end)
      (:public)
    (java-set-field "end" "Ljava/time/Instant;" end)
    (java-return this))
  (:method "setOriginUris" "(Ljava/util/List;)Landroid/adservices/measurement/DeletionRequest$Builder;"
      (origin-uris) (:public)
    (java-set-field "originUris" "Ljava/util/List;"
      (if (dex-if-nez origin-uris)
        origin-uris
        (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")))
    (java-return this))
  (:method "setDomainUris" "(Ljava/util/List;)Landroid/adservices/measurement/DeletionRequest$Builder;"
      (domain-uris) (:public)
    (java-set-field "domainUris" "Ljava/util/List;"
      (if (dex-if-nez domain-uris)
        domain-uris
        (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")))
    (java-return this))
  (:method "build" "()Landroid/adservices/measurement/DeletionRequest;" () (:public)
    (java-return (java-new "Landroid/adservices/measurement/DeletionRequest;"
                   "(Landroid/adservices/measurement/DeletionRequest$Builder;)V" this))))
(java-class "Landroid/adservices/measurement/MeasurementManager;"
  (:super "Ljava/lang/Object;" :access (:public)
    :source "android/adservices/measurement/MeasurementManager.java")
  (:field "MEASUREMENT_API_STATE_DISABLED" "I" (:public :static :final) 0)
  (:field "MEASUREMENT_API_STATE_ENABLED" "I" (:public :static :final) 1)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "get" "(Landroid/content/Context;)Landroid/adservices/measurement/MeasurementManager;" (context)
      (:public :static)
    (java-return (java-new :self "()V")))
  (:method "registerSource"
      "(Landroid/net/Uri;Landroid/view/InputEvent;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (attribution-source input-event executor callback) (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor callback))
  (:method "registerTrigger" "(Landroid/net/Uri;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (trigger executor callback) (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor callback))
  (:method "registerWebSource"
      "(Landroid/adservices/measurement/WebSourceRegistrationRequest;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (request executor callback) (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor callback))
  (:method "registerWebTrigger"
      "(Landroid/adservices/measurement/WebTriggerRegistrationRequest;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (request executor callback) (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor callback))
  (:method "deleteRegistrations"
      "(Landroid/adservices/measurement/DeletionRequest;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (deletion-request executor callback) (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor callback))
  (:method "getMeasurementApiStatus" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (executor callback) (:public)
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$getMeasurementApiStatus$0" "(Landroid/os/OutcomeReceiver;)V") callback)))
  (:method "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V" (executor receiver)
      (:private :static)
    (when (dex-if-eqz receiver) (java-return))
    (let ((r (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
               (:invoke-static :self "lambda$unavailable$1" "(Landroid/os/OutcomeReceiver;)V") receiver)))
      (if (dex-if-nez executor)
        (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V" r)
        (dex-invoke-interface r "Ljava/lang/Runnable;" "run" "()V"))))
  (:method "lambda$getMeasurementApiStatus$0" "(Landroid/os/OutcomeReceiver;)V" (callback)
      (:private :static :synthetic)
    (dex-invoke-interface callback "Landroid/os/OutcomeReceiver;" "onResult" "(Ljava/lang/Object;)V"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
        (dex-sget :self "MEASUREMENT_API_STATE_DISABLED" "I"))))
  (:method "lambda$unavailable$1" "(Landroid/os/OutcomeReceiver;)V" (receiver) (:private :static :synthetic)
    (dex-invoke-interface receiver "Landroid/os/OutcomeReceiver;" "onError" "(Ljava/lang/Throwable;)V"
      (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
        (dex-const-string "AdServices is not available")))))
(java-class "Landroid/adservices/measurement/WebSourceParams;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/adservices/measurement/WebSourceParams.java")
  (:field "registrationUri" "Landroid/net/Uri;" (:private :final))
  (:field "debugKeyAllowed" "Z" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/net/Uri;Z)V" (uri debug-key-allowed) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "registrationUri" "Landroid/net/Uri;" uri)
    (java-set-field "debugKeyAllowed" "Z" debug-key-allowed))
  (:method "getRegistrationUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "registrationUri" "Landroid/net/Uri;")))
  (:method "isDebugKeyAllowed" "()Z" () (:public) (java-return (java-field "debugKeyAllowed" "Z")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/adservices/measurement/WebSourceParams$1;" "()V"))))
(java-class "Landroid/adservices/measurement/WebSourceParams$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/adservices/measurement/WebSourceParams.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/adservices/measurement/WebSourceParams;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/adservices/measurement/WebSourceParams;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/adservices/measurement/WebSourceParams;" (size) (:public)
    (java-return (dex-new-array "[Landroid/adservices/measurement/WebSourceParams;" size))))
(java-class "Landroid/adservices/measurement/WebSourceParams$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/measurement/WebSourceParams.java"
    :outer "Landroid/adservices/measurement/WebSourceParams;")
  (:field "registrationUri" "Landroid/net/Uri;" (:private :final))
  (:field "debugKeyAllowed" "Z" (:private))
  (:method "<init>" "(Landroid/net/Uri;)V" (registration-uri) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "registrationUri" "Landroid/net/Uri;" registration-uri))
  (:method "setDebugKeyAllowed" "(Z)Landroid/adservices/measurement/WebSourceParams$Builder;"
      (debug-key-allowed) (:public)
    (java-set-field "debugKeyAllowed" "Z" debug-key-allowed)
    (java-return this))
  (:method "build" "()Landroid/adservices/measurement/WebSourceParams;" () (:public)
    (java-return (java-new "Landroid/adservices/measurement/WebSourceParams;" "(Landroid/net/Uri;Z)V"
                   (java-field "registrationUri" "Landroid/net/Uri;") (java-field "debugKeyAllowed" "Z")))))
(java-class "Landroid/adservices/measurement/WebSourceRegistrationRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/adservices/measurement/WebSourceRegistrationRequest.java")
  (:field "params" "Ljava/util/List;" (:private :final))
  (:field "topOriginUri" "Landroid/net/Uri;" (:private :final))
  (:field "verifiedDestination" "Landroid/net/Uri;" (:private :final))
  (:field "appDestination" "Landroid/net/Uri;" (:private :final))
  (:field "webDestination" "Landroid/net/Uri;" (:private :final))
  (:field "inputEvent" "Landroid/view/InputEvent;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;)V" (b)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "params" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
        (dex-iget-object b "Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;" "params"
          "Ljava/util/List;")))
    (java-set-field "topOriginUri" "Landroid/net/Uri;"
      (dex-iget-object b "Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;"
        "topOriginUri" "Landroid/net/Uri;"))
    (java-set-field "verifiedDestination" "Landroid/net/Uri;"
      (dex-iget-object b "Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;"
        "verifiedDestination" "Landroid/net/Uri;"))
    (java-set-field "appDestination" "Landroid/net/Uri;"
      (dex-iget-object b "Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;"
        "appDestination" "Landroid/net/Uri;"))
    (java-set-field "webDestination" "Landroid/net/Uri;"
      (dex-iget-object b "Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;"
        "webDestination" "Landroid/net/Uri;"))
    (java-set-field "inputEvent" "Landroid/view/InputEvent;"
      (dex-iget-object b "Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;" "inputEvent"
        "Landroid/view/InputEvent;")))
  (:method "getSourceParams" "()Ljava/util/List;" () (:public)
    (java-return (java-field "params" "Ljava/util/List;")))
  (:method "getTopOriginUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "topOriginUri" "Landroid/net/Uri;")))
  (:method "getInputEvent" "()Landroid/view/InputEvent;" () (:public)
    (java-return (java-field "inputEvent" "Landroid/view/InputEvent;")))
  (:method "getVerifiedDestination" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "verifiedDestination" "Landroid/net/Uri;")))
  (:method "getAppDestination" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "appDestination" "Landroid/net/Uri;")))
  (:method "getWebDestination" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "webDestination" "Landroid/net/Uri;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/adservices/measurement/WebSourceRegistrationRequest$1;" "()V"))))
(java-class "Landroid/adservices/measurement/WebSourceRegistrationRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/adservices/measurement/WebSourceRegistrationRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel"
      "(Landroid/os/Parcel;)Landroid/adservices/measurement/WebSourceRegistrationRequest;" (in) (:public)
    (java-return (dex-check-cast "Landroid/adservices/measurement/WebSourceRegistrationRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/adservices/measurement/WebSourceRegistrationRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/adservices/measurement/WebSourceRegistrationRequest;" size))))
(java-class "Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/measurement/WebSourceRegistrationRequest.java"
    :outer "Landroid/adservices/measurement/WebSourceRegistrationRequest;")
  (:field "params" "Ljava/util/List;" (:private :final))
  (:field "topOriginUri" "Landroid/net/Uri;" (:private :final))
  (:field "verifiedDestination" "Landroid/net/Uri;" (:private))
  (:field "appDestination" "Landroid/net/Uri;" (:private))
  (:field "webDestination" "Landroid/net/Uri;" (:private))
  (:field "inputEvent" "Landroid/view/InputEvent;" (:private))
  (:method "<init>" "(Ljava/util/List;Landroid/net/Uri;)V" (web-source-params top-origin-uri)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "params" "Ljava/util/List;" web-source-params)
    (java-set-field "topOriginUri" "Landroid/net/Uri;" top-origin-uri))
  (:method "setInputEvent"
      "(Landroid/view/InputEvent;)Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;"
      (input-event) (:public)
    (java-set-field "inputEvent" "Landroid/view/InputEvent;" input-event)
    (java-return this))
  (:method "setVerifiedDestination"
      "(Landroid/net/Uri;)Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;"
      (verified-destination) (:public)
    (java-set-field "verifiedDestination" "Landroid/net/Uri;" verified-destination)
    (java-return this))
  (:method "setAppDestination"
      "(Landroid/net/Uri;)Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;"
      (app-destination) (:public)
    (java-set-field "appDestination" "Landroid/net/Uri;" app-destination)
    (java-return this))
  (:method "setWebDestination"
      "(Landroid/net/Uri;)Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;"
      (web-destination) (:public)
    (java-set-field "webDestination" "Landroid/net/Uri;" web-destination)
    (java-return this))
  (:method "build" "()Landroid/adservices/measurement/WebSourceRegistrationRequest;" () (:public)
    (java-return (java-new "Landroid/adservices/measurement/WebSourceRegistrationRequest;"
                   "(Landroid/adservices/measurement/WebSourceRegistrationRequest$Builder;)V" this))))
(java-class "Landroid/adservices/measurement/WebTriggerParams;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/adservices/measurement/WebTriggerParams.java")
  (:field "registrationUri" "Landroid/net/Uri;" (:private :final))
  (:field "debugKeyAllowed" "Z" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/net/Uri;Z)V" (uri debug-key-allowed) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "registrationUri" "Landroid/net/Uri;" uri)
    (java-set-field "debugKeyAllowed" "Z" debug-key-allowed))
  (:method "getRegistrationUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "registrationUri" "Landroid/net/Uri;")))
  (:method "isDebugKeyAllowed" "()Z" () (:public) (java-return (java-field "debugKeyAllowed" "Z")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/adservices/measurement/WebTriggerParams$1;" "()V"))))
(java-class "Landroid/adservices/measurement/WebTriggerParams$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/adservices/measurement/WebTriggerParams.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/adservices/measurement/WebTriggerParams;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/adservices/measurement/WebTriggerParams;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/adservices/measurement/WebTriggerParams;" (size) (:public)
    (java-return (dex-new-array "[Landroid/adservices/measurement/WebTriggerParams;" size))))
(java-class "Landroid/adservices/measurement/WebTriggerParams$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/measurement/WebTriggerParams.java"
    :outer "Landroid/adservices/measurement/WebTriggerParams;")
  (:field "registrationUri" "Landroid/net/Uri;" (:private :final))
  (:field "debugKeyAllowed" "Z" (:private))
  (:method "<init>" "(Landroid/net/Uri;)V" (registration-uri) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "registrationUri" "Landroid/net/Uri;" registration-uri))
  (:method "setDebugKeyAllowed" "(Z)Landroid/adservices/measurement/WebTriggerParams$Builder;"
      (debug-key-allowed) (:public)
    (java-set-field "debugKeyAllowed" "Z" debug-key-allowed)
    (java-return this))
  (:method "build" "()Landroid/adservices/measurement/WebTriggerParams;" () (:public)
    (java-return (java-new "Landroid/adservices/measurement/WebTriggerParams;" "(Landroid/net/Uri;Z)V"
                   (java-field "registrationUri" "Landroid/net/Uri;") (java-field "debugKeyAllowed" "Z")))))
(java-class "Landroid/adservices/measurement/WebTriggerRegistrationRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/adservices/measurement/WebTriggerRegistrationRequest.java")
  (:field "params" "Ljava/util/List;" (:private :final))
  (:field "destination" "Landroid/net/Uri;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/util/List;Landroid/net/Uri;)V" (params destination) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "params" "Ljava/util/List;" params)
    (java-set-field "destination" "Landroid/net/Uri;" destination))
  (:method "getTriggerParams" "()Ljava/util/List;" () (:public)
    (java-return (java-field "params" "Ljava/util/List;")))
  (:method "getDestination" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "destination" "Landroid/net/Uri;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/adservices/measurement/WebTriggerRegistrationRequest$1;" "()V"))))
(java-class "Landroid/adservices/measurement/WebTriggerRegistrationRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/adservices/measurement/WebTriggerRegistrationRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel"
      "(Landroid/os/Parcel;)Landroid/adservices/measurement/WebTriggerRegistrationRequest;" (in) (:public)
    (java-return (dex-check-cast "Landroid/adservices/measurement/WebTriggerRegistrationRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/adservices/measurement/WebTriggerRegistrationRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/adservices/measurement/WebTriggerRegistrationRequest;" size))))
(java-class "Landroid/adservices/measurement/WebTriggerRegistrationRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/measurement/WebTriggerRegistrationRequest.java"
    :outer "Landroid/adservices/measurement/WebTriggerRegistrationRequest;")
  (:field "params" "Ljava/util/List;" (:private :final))
  (:field "destination" "Landroid/net/Uri;" (:private :final))
  (:method "<init>" "(Ljava/util/List;Landroid/net/Uri;)V" (web-trigger-params destination)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "params" "Ljava/util/List;" web-trigger-params)
    (java-set-field "destination" "Landroid/net/Uri;" destination))
  (:method "build" "()Landroid/adservices/measurement/WebTriggerRegistrationRequest;" () (:public)
    (java-return (java-new "Landroid/adservices/measurement/WebTriggerRegistrationRequest;"
                   "(Ljava/util/List;Landroid/net/Uri;)V"
                   (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
                     (java-field "params" "Ljava/util/List;")) (java-field "destination" "Landroid/net/Uri;")))))
(java-class "Landroid/adservices/topics/GetTopicsRequest;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "android/adservices/topics/GetTopicsRequest.java")
  (:field "adsSdkName" "Ljava/lang/String;" (:private :final))
  (:field "recordObservation" "Z" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Z)V" (ads-sdk-name record-observation) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "adsSdkName" "Ljava/lang/String;" ads-sdk-name)
    (java-set-field "recordObservation" "Z" record-observation))
  (:method "getAdsSdkName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "adsSdkName" "Ljava/lang/String;")))
  (:method "shouldRecordObservation" "()Z" () (:public) (java-return (java-field "recordObservation" "Z"))))
(java-class "Landroid/adservices/topics/GetTopicsRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/topics/GetTopicsRequest.java"
    :outer "Landroid/adservices/topics/GetTopicsRequest;")
  (:field "adsSdkName" "Ljava/lang/String;" (:private))
  (:field "recordObservation" "Z" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "adsSdkName" "Ljava/lang/String;" (dex-const-string ""))
    (java-set-field "recordObservation" "Z" 1))
  (:method "setAdsSdkName" "(Ljava/lang/String;)Landroid/adservices/topics/GetTopicsRequest$Builder;"
      (ads-sdk-name) (:public)
    (java-set-field "adsSdkName" "Ljava/lang/String;" ads-sdk-name)
    (java-return this))
  (:method "setShouldRecordObservation" "(Z)Landroid/adservices/topics/GetTopicsRequest$Builder;"
      (record-observation) (:public)
    (java-set-field "recordObservation" "Z" record-observation)
    (java-return this))
  (:method "build" "()Landroid/adservices/topics/GetTopicsRequest;" () (:public)
    (java-return (java-new "Landroid/adservices/topics/GetTopicsRequest;" "(Ljava/lang/String;Z)V"
                   (java-field "adsSdkName" "Ljava/lang/String;") (java-field "recordObservation" "Z")))))
(java-class "Landroid/adservices/topics/GetTopicsResponse;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "android/adservices/topics/GetTopicsResponse.java")
  (:field "topics" "Ljava/util/List;" (:private :final))
  (:method "<init>" "(Ljava/util/List;)V" (topics) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "topics" "Ljava/util/List;" topics))
  (:method "getTopics" "()Ljava/util/List;" () (:public)
    (java-return (java-field "topics" "Ljava/util/List;"))))
(java-class "Landroid/adservices/topics/GetTopicsResponse$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/adservices/topics/GetTopicsResponse.java"
    :outer "Landroid/adservices/topics/GetTopicsResponse;")
  (:field "topics" "Ljava/util/List;" (:private :final))
  (:method "<init>" "(Ljava/util/List;)V" (topics) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "topics" "Ljava/util/List;" topics))
  (:method "build" "()Landroid/adservices/topics/GetTopicsResponse;" () (:public)
    (java-return (java-new "Landroid/adservices/topics/GetTopicsResponse;" "(Ljava/util/List;)V"
                   (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
                     (java-field "topics" "Ljava/util/List;"))))))
(java-class "Landroid/adservices/topics/Topic;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/adservices/topics/Topic.java")
  (:field "taxonomyVersion" "J" (:private :final))
  (:field "modelVersion" "J" (:private :final))
  (:field "topicId" "I" (:private :final))
  (:method "<init>" "(JJI)V" (taxonomy-version model-version topic-id) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "taxonomyVersion" "J" taxonomy-version)
    (java-set-field "modelVersion" "J" model-version)
    (java-set-field "topicId" "I" topic-id))
  (:method "getTaxonomyVersion" "()J" () (:public) (java-return (java-field "taxonomyVersion" "J")))
  (:method "getModelVersion" "()J" () (:public) (java-return (java-field "modelVersion" "J")))
  (:method "getTopicId" "()I" () (:public) (java-return (java-field "topicId" "I")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((t% 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (java-instance t% :self o)
                                (dex-if-eqz (dex-cmp-long (dex-iget-wide t% :self "taxonomyVersion" "J")
                                              (java-field "taxonomyVersion" "J"))))
                              (dex-if-eqz (dex-cmp-long (dex-iget-wide t% :self "modelVersion" "J")
                                            (java-field "modelVersion" "J"))))
                            (dex-if-eq (dex-iget t% :self "topicId" "I") (java-field "topicId" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hash" "([Ljava/lang/Object;)I"
                   (java-array "[Ljava/lang/Object;"
                     (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                       (java-field "taxonomyVersion" "J"))
                     (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                       (java-field "modelVersion" "J"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "topicId" "I")))))))
(java-class "Landroid/adservices/topics/TopicsManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/adservices/topics/TopicsManager.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "get" "(Landroid/content/Context;)Landroid/adservices/topics/TopicsManager;" (context)
      (:public :static)
    (java-return (java-new :self "()V")))
  (:method "getTopics"
      "(Landroid/adservices/topics/GetTopicsRequest;Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      (get-topics-request executor callback) (:public)
    (dex-invoke-static :self "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V"
      executor callback))
  (:method "unavailable" "(Ljava/util/concurrent/Executor;Landroid/os/OutcomeReceiver;)V" (executor receiver)
      (:private :static)
    (when (dex-if-eqz receiver) (java-return))
    (let ((r (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
               (:invoke-static :self "lambda$unavailable$0" "(Landroid/os/OutcomeReceiver;)V") receiver)))
      (if (dex-if-nez executor)
        (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V" r)
        (dex-invoke-interface r "Ljava/lang/Runnable;" "run" "()V"))))
  (:method "lambda$unavailable$0" "(Landroid/os/OutcomeReceiver;)V" (receiver) (:private :static :synthetic)
    (dex-invoke-interface receiver "Landroid/os/OutcomeReceiver;" "onError" "(Ljava/lang/Throwable;)V"
      (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
        (dex-const-string "AdServices is not available")))))
