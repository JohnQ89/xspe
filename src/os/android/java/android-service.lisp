;;;; android-service.lisp - Java classes of android-service, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/service/autofill/AutofillService;"
  (:super "Landroid/app/Service;" :access (:public :abstract)
    :source "android/service/autofill/AutofillService.java")
  (:field "SERVICE_INTERFACE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.service.autofill.AutofillService"))
  (:field "SERVICE_META_DATA" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.autofill"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Service;" "<init>" "()V"))
  (:method "onBind" "(Landroid/content/Intent;)Landroid/os/IBinder;" (intent) (:public :final)
    (java-return 0))
  (:method "onConnected" "()V" () (:public))
  (:method "onFillRequest"
      "(Landroid/service/autofill/FillRequest;Landroid/os/CancellationSignal;Landroid/service/autofill/FillCallback;)V"
      (request cancellation-signal callback) (:public :abstract))
  (:method "onSaveRequest" "(Landroid/service/autofill/SaveRequest;Landroid/service/autofill/SaveCallback;)V"
      (request callback) (:public :abstract))
  (:method "onSavedDatasetsInfoRequest" "(Landroid/service/autofill/SavedDatasetsInfoCallback;)V" (callback)
      (:public)
    (dex-invoke-interface callback "Landroid/service/autofill/SavedDatasetsInfoCallback;" "onError" "(I)V"
      (dex-sget "Landroid/service/autofill/SavedDatasetsInfoCallback;" "ERROR_UNSUPPORTED" "I")))
  (:method "onDisconnected" "()V" () (:public))
  (:method "getFillEventHistory" "()Landroid/service/autofill/FillEventHistory;" () (:public :final)
    (java-return 0)))
(java-class "Landroid/service/autofill/Dataset;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/autofill/Dataset.java")
  (:field "ids" "Ljava/util/ArrayList;" (:private :final))
  (:field "values" "Ljava/util/ArrayList;" (:private :final))
  (:field "authentication" "Landroid/content/IntentSender;" (:private :final))
  (:field "id" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Landroid/service/autofill/Dataset$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "ids" "Ljava/util/ArrayList;"
      (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
        (dex-iget-object b "Landroid/service/autofill/Dataset$Builder;" "ids" "Ljava/util/ArrayList;")))
    (java-set-field "values" "Ljava/util/ArrayList;"
      (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
        (dex-iget-object b "Landroid/service/autofill/Dataset$Builder;" "values" "Ljava/util/ArrayList;")))
    (java-set-field "authentication" "Landroid/content/IntentSender;"
      (dex-iget-object b "Landroid/service/autofill/Dataset$Builder;" "authentication"
        "Landroid/content/IntentSender;"))
    (java-set-field "id" "Ljava/lang/String;"
      (dex-iget-object b "Landroid/service/autofill/Dataset$Builder;" "id" "Ljava/lang/String;")))
  (:method "getId" "()Ljava/lang/String;" () (:public) (java-return (java-field "id" "Ljava/lang/String;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/service/autofill/Dataset$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/service/autofill/Dataset.java" :outer "Landroid/service/autofill/Dataset;")
  (:field "ids" "Ljava/util/ArrayList;" (:private :final))
  (:field "values" "Ljava/util/ArrayList;" (:private :final))
  (:field "authentication" "Landroid/content/IntentSender;" (:private))
  (:field "id" "Ljava/lang/String;" (:private))
  (:field "built" "Z" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "ids" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "values" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "<init>" "(Landroid/widget/RemoteViews;)V" (presentation) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "ids" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "values" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "<init>" "(Landroid/service/autofill/Presentations;)V" (presentations) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "ids" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "values" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "setAuthentication" "(Landroid/content/IntentSender;)Landroid/service/autofill/Dataset$Builder;"
      (authentication) (:public)
    (java-set-field "authentication" "Landroid/content/IntentSender;" authentication)
    (java-return this))
  (:method "setId" "(Ljava/lang/String;)Landroid/service/autofill/Dataset$Builder;" (id) (:public)
    (java-set-field "id" "Ljava/lang/String;" id)
    (java-return this))
  (:method "setInlinePresentation"
      "(Landroid/service/autofill/InlinePresentation;)Landroid/service/autofill/Dataset$Builder;"
      (inline-presentation) (:public)
    (java-return this))
  (:method "setValue"
      "(Landroid/view/autofill/AutofillId;Landroid/view/autofill/AutofillValue;)Landroid/service/autofill/Dataset$Builder;"
      (id value) (:public)
    (dex-invoke-virtual (java-field "ids" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" id)
    (dex-invoke-virtual (java-field "values" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" value)
    (java-return this))
  (:method "setValue"
      "(Landroid/view/autofill/AutofillId;Landroid/view/autofill/AutofillValue;Landroid/widget/RemoteViews;)Landroid/service/autofill/Dataset$Builder;"
      (id value presentation) (:public)
    (java-return (dex-invoke-virtual this :self "setValue"
                   "(Landroid/view/autofill/AutofillId;Landroid/view/autofill/AutofillValue;)Landroid/service/autofill/Dataset$Builder;"
                   id value)))
  (:method "setValue"
      "(Landroid/view/autofill/AutofillId;Landroid/view/autofill/AutofillValue;Landroid/widget/RemoteViews;Landroid/service/autofill/InlinePresentation;)Landroid/service/autofill/Dataset$Builder;"
      (id value presentation inline-presentation) (:public)
    (java-return (dex-invoke-virtual this :self "setValue"
                   "(Landroid/view/autofill/AutofillId;Landroid/view/autofill/AutofillValue;)Landroid/service/autofill/Dataset$Builder;"
                   id value)))
  (:method "setField"
      "(Landroid/view/autofill/AutofillId;Landroid/service/autofill/Field;)Landroid/service/autofill/Dataset$Builder;"
      (id field) (:public)
    (dex-invoke-virtual (java-field "ids" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" id)
    (dex-invoke-virtual (java-field "values" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" 0)
    (java-return this))
  (:method "build" "()Landroid/service/autofill/Dataset;" () (:public)
    (when (dex-if-nez (java-field "built" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "already built"))))
    (when (dex-if-nez (dex-invoke-virtual (java-field "ids" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                        "isEmpty" "()Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "at least one value must be set"))))
    (java-set-field "built" "Z" 1)
    (java-return (java-new "Landroid/service/autofill/Dataset;"
                   "(Landroid/service/autofill/Dataset$Builder;)V" this))))
(java-class "Landroid/service/autofill/Field;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/service/autofill/Field.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/service/autofill/Field$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/service/autofill/Field.java"
    :outer "Landroid/service/autofill/Field;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setValue" "(Landroid/view/autofill/AutofillValue;)Landroid/service/autofill/Field$Builder;"
      (value) (:public)
    (java-return this))
  (:method "setPresentations"
      "(Landroid/service/autofill/Presentations;)Landroid/service/autofill/Field$Builder;" (presentations)
      (:public)
    (java-return this))
  (:method "build" "()Landroid/service/autofill/Field;" () (:public)
    (java-return (java-new "Landroid/service/autofill/Field;" "()V"))))
(java-class "Landroid/service/autofill/FillCallback;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/service/autofill/FillCallback.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onSuccess" "(Landroid/service/autofill/FillResponse;)V" (response) (:public))
  (:method "onFailure" "(Ljava/lang/CharSequence;)V" (message) (:public)))
(java-class "Landroid/service/autofill/FillContext;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/autofill/FillContext.java")
  (:field "requestId" "I" (:private :final))
  (:field "structure" "Landroid/app/assist/AssistStructure;" (:private :final))
  (:method "<init>" "(ILandroid/app/assist/AssistStructure;)V" (request-id structure) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "requestId" "I" request-id)
    (java-set-field "structure" "Landroid/app/assist/AssistStructure;" structure))
  (:method "getRequestId" "()I" () (:public) (java-return (java-field "requestId" "I")))
  (:method "getStructure" "()Landroid/app/assist/AssistStructure;" () (:public)
    (java-return (java-field "structure" "Landroid/app/assist/AssistStructure;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/service/autofill/FillEventHistory;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "android/service/autofill/FillEventHistory.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getEvents" "()Ljava/util/List;" () (:public) (java-return 0)))
(java-class "Landroid/service/autofill/FillRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/autofill/FillRequest.java")
  (:field "FLAG_MANUAL_REQUEST" "I" (:public :static :final) 1)
  (:field "FLAG_COMPATIBILITY_MODE_REQUEST" "I" (:public :static :final) 2)
  (:field "id" "I" (:private :final))
  (:field "flags" "I" (:private :final))
  (:field "contexts" "Ljava/util/List;" (:private :final))
  (:method "<init>" "(ILjava/util/List;I)V" (id contexts flags) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "id" "I" id)
    (java-set-field "contexts" "Ljava/util/List;" contexts)
    (java-set-field "flags" "I" flags))
  (:method "getId" "()I" () (:public) (java-return (java-field "id" "I")))
  (:method "getFillContexts" "()Ljava/util/List;" () (:public)
    (java-return (java-field "contexts" "Ljava/util/List;")))
  (:method "getClientState" "()Landroid/os/Bundle;" () (:public) (java-return 0))
  (:method "getFlags" "()I" () (:public) (java-return (java-field "flags" "I")))
  (:method "getInlineSuggestionsRequest" "()Landroid/view/inputmethod/InlineSuggestionsRequest;" () (:public)
    (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/service/autofill/FillResponse;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/autofill/FillResponse.java")
  (:field "datasets" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "(Landroid/service/autofill/FillResponse$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "datasets" "Ljava/util/ArrayList;"
      (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
        (dex-iget-object b "Landroid/service/autofill/FillResponse$Builder;" "datasets"
          "Ljava/util/ArrayList;"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/service/autofill/FillResponse$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/service/autofill/FillResponse.java" :outer "Landroid/service/autofill/FillResponse;")
  (:field "datasets" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "datasets" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "addDataset" "(Landroid/service/autofill/Dataset;)Landroid/service/autofill/FillResponse$Builder;"
      (dataset) (:public)
    (when (dex-if-nez dataset)
      (dex-invoke-virtual (java-field "datasets" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" dataset))
    (java-return this))
  (:method "setIgnoredIds"
      "([Landroid/view/autofill/AutofillId;)Landroid/service/autofill/FillResponse$Builder;" (ids)
      (:public :varargs)
    (java-return this))
  (:method "setClientState" "(Landroid/os/Bundle;)Landroid/service/autofill/FillResponse$Builder;"
      (client-state) (:public)
    (java-return this))
  (:method "setAuthentication"
      "([Landroid/view/autofill/AutofillId;Landroid/content/IntentSender;Landroid/widget/RemoteViews;)Landroid/service/autofill/FillResponse$Builder;"
      (ids authentication presentation) (:public)
    (java-return this))
  (:method "setFlags" "(I)Landroid/service/autofill/FillResponse$Builder;" (flags) (:public)
    (java-return this))
  (:method "build" "()Landroid/service/autofill/FillResponse;" () (:public)
    (java-return (java-new "Landroid/service/autofill/FillResponse;"
                   "(Landroid/service/autofill/FillResponse$Builder;)V" this))))
(java-class "Landroid/service/autofill/InlinePresentation;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/autofill/InlinePresentation.java")
  (:field "slice" "Landroid/app/slice/Slice;" (:private :final))
  (:field "spec" "Landroid/widget/inline/InlinePresentationSpec;" (:private :final))
  (:field "pinned" "Z" (:private :final))
  (:method "<init>" "(Landroid/app/slice/Slice;Landroid/widget/inline/InlinePresentationSpec;Z)V"
      (slice inline-presentation-spec pinned) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "slice" "Landroid/app/slice/Slice;" slice)
    (java-set-field "spec" "Landroid/widget/inline/InlinePresentationSpec;" inline-presentation-spec)
    (java-set-field "pinned" "Z" pinned))
  (:method "getSlice" "()Landroid/app/slice/Slice;" () (:public)
    (java-return (java-field "slice" "Landroid/app/slice/Slice;")))
  (:method "getInlinePresentationSpec" "()Landroid/widget/inline/InlinePresentationSpec;" () (:public)
    (java-return (java-field "spec" "Landroid/widget/inline/InlinePresentationSpec;")))
  (:method "isPinned" "()Z" () (:public) (java-return (java-field "pinned" "Z")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/service/autofill/Presentations;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/service/autofill/Presentations.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/service/autofill/Presentations$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/service/autofill/Presentations.java" :outer "Landroid/service/autofill/Presentations;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setMenuPresentation"
      "(Landroid/widget/RemoteViews;)Landroid/service/autofill/Presentations$Builder;" (menu-presentation)
      (:public)
    (java-return this))
  (:method "setInlinePresentation"
      "(Landroid/service/autofill/InlinePresentation;)Landroid/service/autofill/Presentations$Builder;"
      (inline-presentation) (:public)
    (java-return this))
  (:method "setDialogPresentation"
      "(Landroid/widget/RemoteViews;)Landroid/service/autofill/Presentations$Builder;" (dialog-presentation)
      (:public)
    (java-return this))
  (:method "build" "()Landroid/service/autofill/Presentations;" () (:public)
    (java-return (java-new "Landroid/service/autofill/Presentations;" "()V"))))
(java-class "Landroid/service/autofill/SaveCallback;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/service/autofill/SaveCallback.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onSuccess" "()V" () (:public))
  (:method "onSuccess" "(Landroid/content/IntentSender;)V" (intent-sender) (:public))
  (:method "onFailure" "(Ljava/lang/CharSequence;)V" (message) (:public)))
(java-class "Landroid/service/autofill/SaveRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/autofill/SaveRequest.java")
  (:field "contexts" "Ljava/util/List;" (:private :final))
  (:method "<init>" "(Ljava/util/List;)V" (contexts) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "contexts" "Ljava/util/List;" contexts))
  (:method "getFillContexts" "()Ljava/util/List;" () (:public)
    (java-return (java-field "contexts" "Ljava/util/List;")))
  (:method "getClientState" "()Landroid/os/Bundle;" () (:public) (java-return 0))
  (:method "getDatasetIds" "()Ljava/util/List;" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/service/autofill/SavedDatasetsInfo;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "android/service/autofill/SavedDatasetsInfo.java")
  (:field "TYPE_OTHER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "other"))
  (:field "TYPE_PASSWORDS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "passwords"))
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "count" "I" (:private :final))
  (:method "<init>" "(Ljava/lang/String;I)V" (type count) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "count" "I" count))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getCount" "()I" () (:public) (java-return (java-field "count" "I"))))
(java-class "Landroid/service/autofill/SavedDatasetsInfoCallback;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/service/autofill/SavedDatasetsInfoCallback.java")
  (:field "ERROR_OTHER" "I" (:public :static :final) 0)
  (:field "ERROR_UNSUPPORTED" "I" (:public :static :final) 1)
  (:field "ERROR_NEEDS_USER_ACTION" "I" (:public :static :final) 2)
  (:method "onSuccess" "(Ljava/util/Set;)V" (results) (:public :abstract))
  (:method "onError" "(I)V" (error) (:public :abstract)))
(java-class "Landroid/service/credentials/Action;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/Action.java")
  (:field "slice" "Landroid/app/slice/Slice;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/app/slice/Slice;)V" (slice) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "slice" "Landroid/app/slice/Slice;" slice))
  (:method "getSlice" "()Landroid/app/slice/Slice;" () (:public)
    (java-return (java-field "slice" "Landroid/app/slice/Slice;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/Action$1;" "()V"))))
(java-class "Landroid/service/credentials/Action$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/Action.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/Action;" (in) (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/Action;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/Action;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/Action;" size))))
(java-class "Landroid/service/credentials/BeginCreateCredentialRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/service/credentials/BeginCreateCredentialRequest.java")
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "data" "Landroid/os/Bundle;" (:private :final))
  (:field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;Landroid/os/Bundle;Landroid/service/credentials/CallingAppInfo;)V"
      (type data calling-app-info) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "data" "Landroid/os/Bundle;" data)
    (java-set-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" calling-app-info))
  (:method "<init>" "(Ljava/lang/String;Landroid/os/Bundle;)V" (type data) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/String;Landroid/os/Bundle;Landroid/service/credentials/CallingAppInfo;)V" type data 0))
  (:method "getCallingAppInfo" "()Landroid/service/credentials/CallingAppInfo;" () (:public)
    (java-return (java-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;")))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "data" "Landroid/os/Bundle;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/BeginCreateCredentialRequest$1;" "()V"))))
(java-class "Landroid/service/credentials/BeginCreateCredentialRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/BeginCreateCredentialRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel"
      "(Landroid/os/Parcel;)Landroid/service/credentials/BeginCreateCredentialRequest;" (in) (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/BeginCreateCredentialRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/BeginCreateCredentialRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/BeginCreateCredentialRequest;" size))))
(java-class "Landroid/service/credentials/BeginCreateCredentialResponse;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/BeginCreateCredentialResponse.java")
  (:field "createEntries" "Ljava/util/List;" (:private :final))
  (:field "remoteCreateEntry" "Landroid/service/credentials/RemoteEntry;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/util/List;Landroid/service/credentials/RemoteEntry;)V"
      (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;") 0))
  (:method "<init>" "(Ljava/util/List;Landroid/service/credentials/RemoteEntry;)V" (entries remote)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "createEntries" "Ljava/util/List;" entries)
    (java-set-field "remoteCreateEntry" "Landroid/service/credentials/RemoteEntry;" remote))
  (:method "getCreateEntries" "()Ljava/util/List;" () (:public)
    (java-return (java-field "createEntries" "Ljava/util/List;")))
  (:method "getRemoteCreateEntry" "()Landroid/service/credentials/RemoteEntry;" () (:public)
    (java-return (java-field "remoteCreateEntry" "Landroid/service/credentials/RemoteEntry;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/BeginCreateCredentialResponse$1;" "()V"))))
(java-class "Landroid/service/credentials/BeginCreateCredentialResponse$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/BeginCreateCredentialResponse.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel"
      "(Landroid/os/Parcel;)Landroid/service/credentials/BeginCreateCredentialResponse;" (in) (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/BeginCreateCredentialResponse;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/BeginCreateCredentialResponse;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/BeginCreateCredentialResponse;" size))))
(java-class "Landroid/service/credentials/BeginCreateCredentialResponse$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/service/credentials/BeginCreateCredentialResponse.java"
    :outer "Landroid/service/credentials/BeginCreateCredentialResponse;")
  (:field "entries" "Ljava/util/List;" (:private :final))
  (:field "remote" "Landroid/service/credentials/RemoteEntry;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "entries" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "addCreateEntry"
      "(Landroid/service/credentials/CreateEntry;)Landroid/service/credentials/BeginCreateCredentialResponse$Builder;"
      (create-entry) (:public)
    (dex-invoke-interface (java-field "entries" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z" create-entry)
    (java-return this))
  (:method "setCreateEntries"
      "(Ljava/util/List;)Landroid/service/credentials/BeginCreateCredentialResponse$Builder;" (create-entries)
      (:public)
    (dex-invoke-interface (java-field "entries" "Ljava/util/List;") "Ljava/util/List;" "clear" "()V")
    (dex-invoke-interface (java-field "entries" "Ljava/util/List;") "Ljava/util/List;" "addAll"
      "(Ljava/util/Collection;)Z" create-entries)
    (java-return this))
  (:method "setRemoteCreateEntry"
      "(Landroid/service/credentials/RemoteEntry;)Landroid/service/credentials/BeginCreateCredentialResponse$Builder;"
      (remote-create-entry) (:public)
    (java-set-field "remote" "Landroid/service/credentials/RemoteEntry;" remote-create-entry)
    (java-return this))
  (:method "build" "()Landroid/service/credentials/BeginCreateCredentialResponse;" () (:public)
    (java-return (java-new "Landroid/service/credentials/BeginCreateCredentialResponse;"
                   "(Ljava/util/List;Landroid/service/credentials/RemoteEntry;)V"
                   (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
                     (java-field "entries" "Ljava/util/List;"))
                   (java-field "remote" "Landroid/service/credentials/RemoteEntry;")))))
(java-class "Landroid/service/credentials/BeginGetCredentialOption;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/service/credentials/BeginGetCredentialOption.java")
  (:field "id" "Ljava/lang/String;" (:private :final))
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "candidateQueryData" "Landroid/os/Bundle;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)V"
      (id type candidate-query-data) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "id" "Ljava/lang/String;" id)
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "candidateQueryData" "Landroid/os/Bundle;" candidate-query-data))
  (:method "getId" "()Ljava/lang/String;" () (:public) (java-return (java-field "id" "Ljava/lang/String;")))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getCandidateQueryData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "candidateQueryData" "Landroid/os/Bundle;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/BeginGetCredentialOption$1;" "()V"))))
(java-class "Landroid/service/credentials/BeginGetCredentialOption$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/BeginGetCredentialOption.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/BeginGetCredentialOption;"
      (in) (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/BeginGetCredentialOption;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/BeginGetCredentialOption;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/BeginGetCredentialOption;" size))))
(java-class "Landroid/service/credentials/BeginGetCredentialRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/BeginGetCredentialRequest.java")
  (:field "options" "Ljava/util/List;" (:private :final))
  (:field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/util/List;Landroid/service/credentials/CallingAppInfo;)V" (options info)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "options" "Ljava/util/List;" options)
    (java-set-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" info))
  (:method "getBeginGetCredentialOptions" "()Ljava/util/List;" () (:public)
    (java-return (java-field "options" "Ljava/util/List;")))
  (:method "getCallingAppInfo" "()Landroid/service/credentials/CallingAppInfo;" () (:public)
    (java-return (java-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/BeginGetCredentialRequest$1;" "()V"))))
(java-class "Landroid/service/credentials/BeginGetCredentialRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/BeginGetCredentialRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/BeginGetCredentialRequest;"
      (in) (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/BeginGetCredentialRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/BeginGetCredentialRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/BeginGetCredentialRequest;" size))))
(java-class "Landroid/service/credentials/BeginGetCredentialRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/service/credentials/BeginGetCredentialRequest.java"
    :outer "Landroid/service/credentials/BeginGetCredentialRequest;")
  (:field "options" "Ljava/util/List;" (:private :final))
  (:field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "options" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "setCallingAppInfo"
      "(Landroid/service/credentials/CallingAppInfo;)Landroid/service/credentials/BeginGetCredentialRequest$Builder;"
      (calling-app-info) (:public)
    (java-set-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" calling-app-info)
    (java-return this))
  (:method "addBeginGetCredentialOption"
      "(Landroid/service/credentials/BeginGetCredentialOption;)Landroid/service/credentials/BeginGetCredentialRequest$Builder;"
      (option) (:public)
    (dex-invoke-interface (java-field "options" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z" option)
    (java-return this))
  (:method "setBeginGetCredentialOptions"
      "(Ljava/util/List;)Landroid/service/credentials/BeginGetCredentialRequest$Builder;"
      (get-begin-credential-options) (:public)
    (dex-invoke-interface (java-field "options" "Ljava/util/List;") "Ljava/util/List;" "clear" "()V")
    (dex-invoke-interface (java-field "options" "Ljava/util/List;") "Ljava/util/List;" "addAll"
      "(Ljava/util/Collection;)Z" get-begin-credential-options)
    (java-return this))
  (:method "build" "()Landroid/service/credentials/BeginGetCredentialRequest;" () (:public)
    (java-return (java-new "Landroid/service/credentials/BeginGetCredentialRequest;"
                   "(Ljava/util/List;Landroid/service/credentials/CallingAppInfo;)V"
                   (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
                     (java-field "options" "Ljava/util/List;"))
                   (java-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;")))))
(java-class "Landroid/service/credentials/BeginGetCredentialResponse;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/BeginGetCredentialResponse.java")
  (:field "credentialEntries" "Ljava/util/List;" (:private :final))
  (:field "actions" "Ljava/util/List;" (:private :final))
  (:field "authenticationActions" "Ljava/util/List;" (:private :final))
  (:field "remoteCredentialEntry" "Landroid/service/credentials/RemoteEntry;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/util/List;Ljava/util/List;Ljava/util/List;Landroid/service/credentials/RemoteEntry;)V"
      (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")
      (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")
      (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;") 0))
  (:method "<init>"
      "(Ljava/util/List;Ljava/util/List;Ljava/util/List;Landroid/service/credentials/RemoteEntry;)V"
      (entries actions authentication-actions remote) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "credentialEntries" "Ljava/util/List;" entries)
    (java-set-field "actions" "Ljava/util/List;" actions)
    (java-set-field "authenticationActions" "Ljava/util/List;" authentication-actions)
    (java-set-field "remoteCredentialEntry" "Landroid/service/credentials/RemoteEntry;" remote))
  (:method "getCredentialEntries" "()Ljava/util/List;" () (:public)
    (java-return (java-field "credentialEntries" "Ljava/util/List;")))
  (:method "getActions" "()Ljava/util/List;" () (:public)
    (java-return (java-field "actions" "Ljava/util/List;")))
  (:method "getAuthenticationActions" "()Ljava/util/List;" () (:public)
    (java-return (java-field "authenticationActions" "Ljava/util/List;")))
  (:method "getRemoteCredentialEntry" "()Landroid/service/credentials/RemoteEntry;" () (:public)
    (java-return (java-field "remoteCredentialEntry" "Landroid/service/credentials/RemoteEntry;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/BeginGetCredentialResponse$1;" "()V"))))
(java-class "Landroid/service/credentials/BeginGetCredentialResponse$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/BeginGetCredentialResponse.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/BeginGetCredentialResponse;"
      (in) (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/BeginGetCredentialResponse;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/BeginGetCredentialResponse;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/BeginGetCredentialResponse;" size))))
(java-class "Landroid/service/credentials/BeginGetCredentialResponse$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/service/credentials/BeginGetCredentialResponse.java"
    :outer "Landroid/service/credentials/BeginGetCredentialResponse;")
  (:field "entries" "Ljava/util/List;" (:private :final))
  (:field "actions" "Ljava/util/List;" (:private :final))
  (:field "authenticationActions" "Ljava/util/List;" (:private :final))
  (:field "remote" "Landroid/service/credentials/RemoteEntry;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "entries" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "actions" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "authenticationActions" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "addCredentialEntry"
      "(Landroid/service/credentials/CredentialEntry;)Landroid/service/credentials/BeginGetCredentialResponse$Builder;"
      (credential-entry) (:public)
    (dex-invoke-interface (java-field "entries" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z" credential-entry)
    (java-return this))
  (:method "addAction"
      "(Landroid/service/credentials/Action;)Landroid/service/credentials/BeginGetCredentialResponse$Builder;"
      (action) (:public)
    (dex-invoke-interface (java-field "actions" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z" action)
    (java-return this))
  (:method "addAuthenticationAction"
      "(Landroid/service/credentials/Action;)Landroid/service/credentials/BeginGetCredentialResponse$Builder;"
      (authentication-action) (:public)
    (dex-invoke-interface (java-field "authenticationActions" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z" authentication-action)
    (java-return this))
  (:method "setRemoteCredentialEntry"
      "(Landroid/service/credentials/RemoteEntry;)Landroid/service/credentials/BeginGetCredentialResponse$Builder;"
      (remote-credential-entry) (:public)
    (java-set-field "remote" "Landroid/service/credentials/RemoteEntry;" remote-credential-entry)
    (java-return this))
  (:method "build" "()Landroid/service/credentials/BeginGetCredentialResponse;" () (:public)
    (java-return (java-new "Landroid/service/credentials/BeginGetCredentialResponse;"
                   "(Ljava/util/List;Ljava/util/List;Ljava/util/List;Landroid/service/credentials/RemoteEntry;)V"
                   (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
                     (java-field "entries" "Ljava/util/List;"))
                   (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
                     (java-field "actions" "Ljava/util/List;"))
                   (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
                     (java-field "authenticationActions" "Ljava/util/List;"))
                   (java-field "remote" "Landroid/service/credentials/RemoteEntry;")))))
(java-class "Landroid/service/credentials/CallingAppInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/CallingAppInfo.java")
  (:field "packageName" "Ljava/lang/String;" (:private :final))
  (:field "origin" "Ljava/lang/String;" (:private :final))
  (:field "signingInfo" "Landroid/content/pm/SigningInfo;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;Landroid/content/pm/SigningInfo;)V" (package-name signing-info)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/String;Landroid/content/pm/SigningInfo;Ljava/lang/String;)V" package-name signing-info 0))
  (:method "<init>" "(Ljava/lang/String;Landroid/content/pm/SigningInfo;Ljava/lang/String;)V"
      (package-name signing-info origin) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "packageName" "Ljava/lang/String;" package-name)
    (java-set-field "signingInfo" "Landroid/content/pm/SigningInfo;" signing-info)
    (java-set-field "origin" "Ljava/lang/String;" origin))
  (:method "getPackageName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "packageName" "Ljava/lang/String;")))
  (:method "getSigningInfo" "()Landroid/content/pm/SigningInfo;" () (:public)
    (java-return (java-field "signingInfo" "Landroid/content/pm/SigningInfo;")))
  (:method "getOrigin" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "origin" "Ljava/lang/String;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/CallingAppInfo$1;" "()V"))))
(java-class "Landroid/service/credentials/CallingAppInfo$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/CallingAppInfo.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/CallingAppInfo;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/CallingAppInfo;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/CallingAppInfo;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/CallingAppInfo;" size))))
(java-class "Landroid/service/credentials/ClearCredentialStateRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/ClearCredentialStateRequest.java")
  (:field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" (:private :final))
  (:field "data" "Landroid/os/Bundle;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/service/credentials/CallingAppInfo;Landroid/os/Bundle;)V"
      (calling-app-info data) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" calling-app-info)
    (java-set-field "data" "Landroid/os/Bundle;" data))
  (:method "getCallingAppInfo" "()Landroid/service/credentials/CallingAppInfo;" () (:public)
    (java-return (java-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;")))
  (:method "getData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "data" "Landroid/os/Bundle;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/ClearCredentialStateRequest$1;" "()V"))))
(java-class "Landroid/service/credentials/ClearCredentialStateRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/ClearCredentialStateRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/ClearCredentialStateRequest;"
      (in) (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/ClearCredentialStateRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/ClearCredentialStateRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/ClearCredentialStateRequest;" size))))
(java-class "Landroid/service/credentials/CreateCredentialRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/CreateCredentialRequest.java")
  (:field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" (:private :final))
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "data" "Landroid/os/Bundle;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/service/credentials/CallingAppInfo;Ljava/lang/String;Landroid/os/Bundle;)V"
      (calling-app-info type data) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" calling-app-info)
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "data" "Landroid/os/Bundle;" data))
  (:method "getCallingAppInfo" "()Landroid/service/credentials/CallingAppInfo;" () (:public)
    (java-return (java-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;")))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "data" "Landroid/os/Bundle;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/CreateCredentialRequest$1;" "()V"))))
(java-class "Landroid/service/credentials/CreateCredentialRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/CreateCredentialRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/CreateCredentialRequest;"
      (in) (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/CreateCredentialRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/CreateCredentialRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/CreateCredentialRequest;" size))))
(java-class "Landroid/service/credentials/CreateEntry;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/CreateEntry.java")
  (:field "slice" "Landroid/app/slice/Slice;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/app/slice/Slice;)V" (slice) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "slice" "Landroid/app/slice/Slice;" slice))
  (:method "getSlice" "()Landroid/app/slice/Slice;" () (:public)
    (java-return (java-field "slice" "Landroid/app/slice/Slice;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/CreateEntry$1;" "()V"))))
(java-class "Landroid/service/credentials/CreateEntry$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/CreateEntry.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/CreateEntry;" (in) (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/CreateEntry;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/CreateEntry;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/CreateEntry;" size))))
(java-class "Landroid/service/credentials/CredentialEntry;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/CredentialEntry.java")
  (:field "optionId" "Ljava/lang/String;" (:private :final))
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "slice" "Landroid/app/slice/Slice;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Landroid/app/slice/Slice;)V"
      (begin-get-credential-option-id type slice) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "optionId" "Ljava/lang/String;" begin-get-credential-option-id)
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "slice" "Landroid/app/slice/Slice;" slice))
  (:method "<init>" "(Landroid/service/credentials/BeginGetCredentialOption;Landroid/app/slice/Slice;)V"
      (begin-get-credential-option slice) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Landroid/app/slice/Slice;)V"
      (dex-invoke-virtual begin-get-credential-option "Landroid/service/credentials/BeginGetCredentialOption;"
        "getId" "()Ljava/lang/String;")
      (dex-invoke-virtual begin-get-credential-option "Landroid/service/credentials/BeginGetCredentialOption;"
        "getType" "()Ljava/lang/String;") slice))
  (:method "getBeginGetCredentialOptionId" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "optionId" "Ljava/lang/String;")))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getSlice" "()Landroid/app/slice/Slice;" () (:public)
    (java-return (java-field "slice" "Landroid/app/slice/Slice;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/CredentialEntry$1;" "()V"))))
(java-class "Landroid/service/credentials/CredentialEntry$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/CredentialEntry.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/CredentialEntry;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/CredentialEntry;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/CredentialEntry;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/CredentialEntry;" size))))
(java-class "Landroid/service/credentials/CredentialProviderService;"
  (:super "Landroid/app/Service;" :access (:public :abstract)
    :source "android/service/credentials/CredentialProviderService.java")
  (:field "SERVICE_INTERFACE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.service.credentials.CredentialProviderService"))
  (:field "SERVICE_META_DATA" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.credentials.provider"))
  (:field "EXTRA_GET_CREDENTIAL_REQUEST" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.service.credentials.extra.GET_CREDENTIAL_REQUEST"))
  (:field "EXTRA_CREATE_CREDENTIAL_REQUEST" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.service.credentials.extra.CREATE_CREDENTIAL_REQUEST"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Service;" "<init>" "()V"))
  (:method "onCreate" "()V" () (:public) (dex-invoke-super this "Landroid/app/Service;" "onCreate" "()V"))
  (:method "onBind" "(Landroid/content/Intent;)Landroid/os/IBinder;" (intent) (:public :final)
    (java-return 0))
  (:method "onBeginGetCredential"
      "(Landroid/service/credentials/BeginGetCredentialRequest;Landroid/os/CancellationSignal;Landroid/os/OutcomeReceiver;)V"
      (request cancellation-signal callback) (:public :abstract))
  (:method "onBeginCreateCredential"
      "(Landroid/service/credentials/BeginCreateCredentialRequest;Landroid/os/CancellationSignal;Landroid/os/OutcomeReceiver;)V"
      (request cancellation-signal callback) (:public :abstract))
  (:method "onClearCredentialState"
      "(Landroid/service/credentials/ClearCredentialStateRequest;Landroid/os/CancellationSignal;Landroid/os/OutcomeReceiver;)V"
      (request cancellation-signal callback) (:public :abstract)))
(java-class "Landroid/service/credentials/GetCredentialRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/GetCredentialRequest.java")
  (:field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" (:private :final))
  (:field "options" "Ljava/util/List;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/service/credentials/CallingAppInfo;Ljava/util/List;)V"
      (calling-app-info credential-options) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;" calling-app-info)
    (java-set-field "options" "Ljava/util/List;" credential-options))
  (:method "getCallingAppInfo" "()Landroid/service/credentials/CallingAppInfo;" () (:public)
    (java-return (java-field "callingAppInfo" "Landroid/service/credentials/CallingAppInfo;")))
  (:method "getCredentialOptions" "()Ljava/util/List;" () (:public)
    (java-return (java-field "options" "Ljava/util/List;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/GetCredentialRequest$1;" "()V"))))
(java-class "Landroid/service/credentials/GetCredentialRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/GetCredentialRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/GetCredentialRequest;" (in)
      (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/GetCredentialRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/GetCredentialRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/GetCredentialRequest;" size))))
(java-class "Landroid/service/credentials/RemoteEntry;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/service/credentials/RemoteEntry.java")
  (:field "slice" "Landroid/app/slice/Slice;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/app/slice/Slice;)V" (slice) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "slice" "Landroid/app/slice/Slice;" slice))
  (:method "getSlice" "()Landroid/app/slice/Slice;" () (:public)
    (java-return (java-field "slice" "Landroid/app/slice/Slice;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/service/credentials/RemoteEntry$1;" "()V"))))
(java-class "Landroid/service/credentials/RemoteEntry$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/service/credentials/RemoteEntry.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/service/credentials/RemoteEntry;" (in) (:public)
    (java-return (dex-check-cast "Landroid/service/credentials/RemoteEntry;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/service/credentials/RemoteEntry;" (size) (:public)
    (java-return (dex-new-array "[Landroid/service/credentials/RemoteEntry;" size))))
(java-class "Landroid/service/media/MediaBrowserService;"
  (:super "Landroid/app/Service;" :access (:public :abstract)
    :source "android/service/media/MediaBrowserService.java")
  (:field "SERVICE_INTERFACE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.browse.MediaBrowserService"))
  (:field "sessionToken" "Landroid/media/session/MediaSession$Token;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Service;" "<init>" "()V"))
  (:method "onCreate" "()V" () (:public) (dex-invoke-super this "Landroid/app/Service;" "onCreate" "()V"))
  (:method "onBind" "(Landroid/content/Intent;)Landroid/os/IBinder;" (intent) (:public) (java-return 0))
  (:method "onGetRoot"
      "(Ljava/lang/String;ILandroid/os/Bundle;)Landroid/service/media/MediaBrowserService$BrowserRoot;"
      (client-package-name client-uid root-hints) (:public :abstract))
  (:method "onLoadChildren" "(Ljava/lang/String;Landroid/service/media/MediaBrowserService$Result;)V"
      (parent-id result) (:public :abstract))
  (:method "onLoadChildren"
      "(Ljava/lang/String;Landroid/service/media/MediaBrowserService$Result;Landroid/os/Bundle;)V"
      (parent-id result options) (:public)
    (dex-invoke-virtual this :self "onLoadChildren"
      "(Ljava/lang/String;Landroid/service/media/MediaBrowserService$Result;)V" parent-id result))
  (:method "onLoadItem" "(Ljava/lang/String;Landroid/service/media/MediaBrowserService$Result;)V"
      (item-id result) (:public)
    (dex-invoke-virtual result "Landroid/service/media/MediaBrowserService$Result;" "sendResult"
      "(Ljava/lang/Object;)V" 0))
  (:method "setSessionToken" "(Landroid/media/session/MediaSession$Token;)V" (token) (:public)
    (when (dex-if-eqz token)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Session token may not be null."))))
    (when (dex-if-nez (java-field "sessionToken" "Landroid/media/session/MediaSession$Token;"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "The session token has already been set."))))
    (java-set-field "sessionToken" "Landroid/media/session/MediaSession$Token;" token))
  (:method "getSessionToken" "()Landroid/media/session/MediaSession$Token;" () (:public)
    (java-return (java-field "sessionToken" "Landroid/media/session/MediaSession$Token;")))
  (:method "getBrowserRootHints" "()Landroid/os/Bundle;" () (:public :final)
    (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                 (dex-const-string
                   "This should be called inside of onGetRoot or onLoadChildren or onLoadItem methods"))))
  (:method "getCurrentBrowserInfo" "()Landroid/media/session/MediaSessionManager$RemoteUserInfo;" ()
      (:public :final)
    (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                 (dex-const-string
                   "This should be called inside of onGetRoot or onLoadChildren or onLoadItem methods"))))
  (:method "notifyChildrenChanged" "(Ljava/lang/String;)V" (parent-id) (:public)
    (dex-invoke-virtual this :self "notifyChildrenChanged" "(Ljava/lang/String;Landroid/os/Bundle;)V"
      parent-id 0))
  (:method "notifyChildrenChanged" "(Ljava/lang/String;Landroid/os/Bundle;)V" (parent-id options) (:public)
    (when (dex-if-eqz parent-id)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "parentId cannot be null in notifyChildrenChanged"))))))
(java-class "Landroid/service/media/MediaBrowserService$BrowserRoot;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/service/media/MediaBrowserService.java"
    :outer "Landroid/service/media/MediaBrowserService;")
  (:field "EXTRA_RECENT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.service.media.extra.RECENT"))
  (:field "EXTRA_OFFLINE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.service.media.extra.OFFLINE"))
  (:field "EXTRA_SUGGESTED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.service.media.extra.SUGGESTED"))
  (:field "rootId" "Ljava/lang/String;" (:private :final))
  (:field "extras" "Landroid/os/Bundle;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Landroid/os/Bundle;)V" (root-id extras) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz root-id)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string
                     "The root id in BrowserRoot cannot be null. Use null for BrowserRoot instead."))))
    (java-set-field "rootId" "Ljava/lang/String;" root-id)
    (java-set-field "extras" "Landroid/os/Bundle;" extras))
  (:method "getRootId" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "rootId" "Ljava/lang/String;")))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;"))))
(java-class "Landroid/service/media/MediaBrowserService$Result;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/service/media/MediaBrowserService.java"
    :outer "Landroid/service/media/MediaBrowserService;")
  (:field "this$0" "Landroid/service/media/MediaBrowserService;" (:final :synthetic))
  (:field "debug" "Ljava/lang/Object;" (:private :final))
  (:field "detached" "Z" (:private))
  (:field "sent" "Z" (:private))
  (:method "<init>" "(Landroid/service/media/MediaBrowserService;Ljava/lang/Object;)V" (%outer debug)
      (:constructor)
    (java-set-field "this$0" "Landroid/service/media/MediaBrowserService;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "debug" "Ljava/lang/Object;" debug))
  (:method "sendResult" "(Ljava/lang/Object;)V" (result) (:public)
    (when (dex-if-nez (java-field "sent" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "sendResult() called twice for: "
                     ("Ljava/lang/Object;" (java-field "debug" "Ljava/lang/Object;"))))))
    (java-set-field "sent" "Z" 1))
  (:method "detach" "()V" () (:public)
    (when (dex-if-nez (java-field "detached" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "detach() called when detach() had already been called for: "
                     ("Ljava/lang/Object;" (java-field "debug" "Ljava/lang/Object;"))))))
    (when (dex-if-nez (java-field "sent" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "detach() called when sendResult() had already been called for: "
                     ("Ljava/lang/Object;" (java-field "debug" "Ljava/lang/Object;"))))))
    (java-set-field "detached" "Z" 1)))
(java-class "Landroid/service/notification/StatusBarNotification;"
  (:super "Ljava/lang/Object;" :access (:public)
    :source "android/service/notification/StatusBarNotification.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getId" "()I" () (:public) (java-return 0)))
