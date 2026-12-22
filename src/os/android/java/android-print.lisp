;;;; android-print.lisp - Java classes of android-print, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/print/PageRange;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/print/PageRange.java")
  (:field "ALL_PAGES" "Landroid/print/PageRange;" (:public :static :final))
  (:field "start" "I" (:private :final))
  (:field "end" "I" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(II)V" (start end) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-ltz start)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "start cannot be less than zero."))))
    (when (dex-if-ltz end)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "end cannot be less than zero."))))
    (when (dex-if-gt start end)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "start must be lesser than end."))))
    (java-set-field "start" "I" start)
    (java-set-field "end" "I" end))
  (:method "getStart" "()I" () (:public) (java-return (java-field "start" "I")))
  (:method "getEnd" "()I" () (:public) (java-return (java-field "end" "I")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((r 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance r :self o)
                              (dex-if-eq (dex-iget r :self "start" "I") (java-field "start" "I")))
                            (dex-if-eq (dex-iget r :self "end" "I") (java-field "end" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int (dex-mul-int (java-field "start" "I") 31) (java-field "end" "I"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-eq this (dex-sget-object :self "ALL_PAGES" :self))
                   (dex-const-string "PageRange[<all pages>]")
                   (java-string "PageRange[" ("I" (java-field "start" "I")) " - " ("I" (java-field "end" "I"))
                     "]"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "ALL_PAGES"
      :self (java-new :self "(II)V" 0 (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I")))
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/print/PageRange$1;" "()V"))))
(java-class "Landroid/print/PageRange$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/print/PageRange.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/print/PageRange;" (in) (:public)
    (java-return (dex-check-cast "Landroid/print/PageRange;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/print/PageRange;" (size) (:public)
    (java-return (dex-new-array "[Landroid/print/PageRange;" size))))
(java-class "Landroid/print/PrintAttributes;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/print/PrintAttributes.java")
  (:field "COLOR_MODE_MONOCHROME" "I" (:public :static :final) 1)
  (:field "COLOR_MODE_COLOR" "I" (:public :static :final) 2)
  (:field "DUPLEX_MODE_NONE" "I" (:public :static :final) 1)
  (:field "DUPLEX_MODE_LONG_EDGE" "I" (:public :static :final) 2)
  (:field "DUPLEX_MODE_SHORT_EDGE" "I" (:public :static :final) 4)
  (:field "mediaSize" "Landroid/print/PrintAttributes$MediaSize;" (:private))
  (:field "resolution" "Landroid/print/PrintAttributes$Resolution;" (:private))
  (:field "minMargins" "Landroid/print/PrintAttributes$Margins;" (:private))
  (:field "colorMode" "I" (:private))
  (:field "duplexMode" "I" (:private))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getMediaSize" "()Landroid/print/PrintAttributes$MediaSize;" () (:public)
    (java-return (java-field "mediaSize" "Landroid/print/PrintAttributes$MediaSize;")))
  (:method "getResolution" "()Landroid/print/PrintAttributes$Resolution;" () (:public)
    (java-return (java-field "resolution" "Landroid/print/PrintAttributes$Resolution;")))
  (:method "getMinMargins" "()Landroid/print/PrintAttributes$Margins;" () (:public)
    (java-return (java-field "minMargins" "Landroid/print/PrintAttributes$Margins;")))
  (:method "getColorMode" "()I" () (:public) (java-return (java-field "colorMode" "I")))
  (:method "getDuplexMode" "()I" () (:public) (java-return (java-field "duplexMode" "I")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (and
                                  (and
                                    (java-instance a :self o)
                                    (dex-if-eq (dex-iget a :self "colorMode" "I") (java-field "colorMode" "I")))
                                  (dex-if-eq (dex-iget a :self "duplexMode" "I") (java-field "duplexMode" "I")))
                                (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                              "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                              (dex-iget-object a :self "mediaSize"
                                                "Landroid/print/PrintAttributes$MediaSize;")
                                              (java-field "mediaSize"
                                                "Landroid/print/PrintAttributes$MediaSize;"))))
                              (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                            "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                            (dex-iget-object a :self "resolution"
                                              "Landroid/print/PrintAttributes$Resolution;")
                                            (java-field "resolution"
                                              "Landroid/print/PrintAttributes$Resolution;"))))
                            (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                          "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                          (dex-iget-object a :self "minMargins"
                                            "Landroid/print/PrintAttributes$Margins;")
                                          (java-field "minMargins" "Landroid/print/PrintAttributes$Margins;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hash" "([Ljava/lang/Object;)I"
                   (java-array "[Ljava/lang/Object;"
                     (java-field "mediaSize" "Landroid/print/PrintAttributes$MediaSize;")
                     (java-field "resolution" "Landroid/print/PrintAttributes$Resolution;")
                     (java-field "minMargins" "Landroid/print/PrintAttributes$Margins;")
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "colorMode" "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "duplexMode" "I"))))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/print/PrintAttributes$1;" "()V"))))
(java-class "Landroid/print/PrintAttributes$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/print/PrintAttributes.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/print/PrintAttributes;" (in) (:public)
    (java-return (dex-check-cast "Landroid/print/PrintAttributes;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/print/PrintAttributes;" (size) (:public)
    (java-return (dex-new-array "[Landroid/print/PrintAttributes;" size))))
(java-class "Landroid/print/PrintAttributes$MediaSize;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/print/PrintAttributes.java"
    :outer "Landroid/print/PrintAttributes;")
  (:field "UNKNOWN_PORTRAIT" "Landroid/print/PrintAttributes$MediaSize;" (:public :static :final))
  (:field "UNKNOWN_LANDSCAPE" "Landroid/print/PrintAttributes$MediaSize;" (:public :static :final))
  (:field "id" "Ljava/lang/String;" (:private :final))
  (:field "label" "Ljava/lang/String;" (:private :final))
  (:field "widthMils" "I" (:private :final))
  (:field "heightMils" "I" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;II)V" (id label width-mils height-mils)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-lez width-mils)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "widthMils cannot be less than or equal to zero."))))
    (when (dex-if-lez height-mils)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "heightMils cannot be less than or equal to zero."))))
    (java-set-field "id" "Ljava/lang/String;" id)
    (java-set-field "label" "Ljava/lang/String;" label)
    (java-set-field "widthMils" "I" width-mils)
    (java-set-field "heightMils" "I" height-mils))
  (:method "getId" "()Ljava/lang/String;" () (:public) (java-return (java-field "id" "Ljava/lang/String;")))
  (:method "getLabel" "(Landroid/content/pm/PackageManager;)Ljava/lang/String;" (package-manager) (:public)
    (java-return (java-field "label" "Ljava/lang/String;")))
  (:method "getWidthMils" "()I" () (:public) (java-return (java-field "widthMils" "I")))
  (:method "getHeightMils" "()I" () (:public) (java-return (java-field "heightMils" "I")))
  (:method "isPortrait" "()Z" () (:public)
    (java-return (b2i (dex-if-ge (java-field "heightMils" "I") (java-field "widthMils" "I")))))
  (:method "asPortrait" "()Landroid/print/PrintAttributes$MediaSize;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual this :self "isPortrait" "()Z"))
                   this
                   (java-new :self "(Ljava/lang/String;Ljava/lang/String;II)V"
                     (java-field "id" "Ljava/lang/String;") (java-field "label" "Ljava/lang/String;")
                     (java-field "heightMils" "I") (java-field "widthMils" "I")))))
  (:method "asLandscape" "()Landroid/print/PrintAttributes$MediaSize;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual this :self "isPortrait" "()Z"))
                   (java-new :self "(Ljava/lang/String;Ljava/lang/String;II)V"
                     (java-field "id" "Ljava/lang/String;") (java-field "label" "Ljava/lang/String;")
                     (java-field "heightMils" "I") (java-field "widthMils" "I"))
                   this)))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((m 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance m :self o)
                              (dex-if-eq (dex-iget m :self "widthMils" "I") (java-field "widthMils" "I")))
                            (dex-if-eq (dex-iget m :self "heightMils" "I") (java-field "heightMils" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int (dex-mul-int (java-field "widthMils" "I") 31) (java-field "heightMils" "I"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "UNKNOWN_PORTRAIT"
      :self (java-new :self "(Ljava/lang/String;Ljava/lang/String;II)V" (dex-const-string "UNKNOWN_PORTRAIT")
              (dex-const-string "android") 1 (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I")))
    (dex-sput-object :self "UNKNOWN_LANDSCAPE"
      :self (java-new :self "(Ljava/lang/String;Ljava/lang/String;II)V" (dex-const-string "UNKNOWN_LANDSCAPE")
              (dex-const-string "android") (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I") 1))))
(java-class "Landroid/print/PrintAttributes$Resolution;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/print/PrintAttributes.java"
    :outer "Landroid/print/PrintAttributes;")
  (:field "id" "Ljava/lang/String;" (:private :final))
  (:field "label" "Ljava/lang/String;" (:private :final))
  (:field "horizontalDpi" "I" (:private :final))
  (:field "verticalDpi" "I" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;II)V" (id label horizontal-dpi vertical-dpi)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "id" "Ljava/lang/String;" id)
    (java-set-field "label" "Ljava/lang/String;" label)
    (java-set-field "horizontalDpi" "I" horizontal-dpi)
    (java-set-field "verticalDpi" "I" vertical-dpi))
  (:method "getId" "()Ljava/lang/String;" () (:public) (java-return (java-field "id" "Ljava/lang/String;")))
  (:method "getLabel" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "label" "Ljava/lang/String;")))
  (:method "getHorizontalDpi" "()I" () (:public) (java-return (java-field "horizontalDpi" "I")))
  (:method "getVerticalDpi" "()I" () (:public) (java-return (java-field "verticalDpi" "I")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((r 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance r :self o)
                              (dex-if-eq (dex-iget r :self "horizontalDpi" "I")
                                (java-field "horizontalDpi" "I")))
                            (dex-if-eq (dex-iget r :self "verticalDpi" "I") (java-field "verticalDpi" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int (dex-mul-int (java-field "horizontalDpi" "I") 31) (java-field "verticalDpi" "I")))))
(java-class "Landroid/print/PrintAttributes$Margins;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/print/PrintAttributes.java"
    :outer "Landroid/print/PrintAttributes;")
  (:field "NO_MARGINS" "Landroid/print/PrintAttributes$Margins;" (:public :static :final))
  (:field "left" "I" (:private :final))
  (:field "top" "I" (:private :final))
  (:field "right" "I" (:private :final))
  (:field "bottom" "I" (:private :final))
  (:method "<init>" "(IIII)V" (left-mils top-mils right-mils bottom-mils) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "left" "I" left-mils)
    (java-set-field "top" "I" top-mils)
    (java-set-field "right" "I" right-mils)
    (java-set-field "bottom" "I" bottom-mils))
  (:method "getLeftMils" "()I" () (:public) (java-return (java-field "left" "I")))
  (:method "getTopMils" "()I" () (:public) (java-return (java-field "top" "I")))
  (:method "getRightMils" "()I" () (:public) (java-return (java-field "right" "I")))
  (:method "getBottomMils" "()I" () (:public) (java-return (java-field "bottom" "I")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((m 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (and
                                  (java-instance m :self o)
                                  (dex-if-eq (dex-iget m :self "left" "I") (java-field "left" "I")))
                                (dex-if-eq (dex-iget m :self "top" "I") (java-field "top" "I")))
                              (dex-if-eq (dex-iget m :self "right" "I") (java-field "right" "I")))
                            (dex-if-eq (dex-iget m :self "bottom" "I") (java-field "bottom" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hash" "([Ljava/lang/Object;)I"
                   (java-array "[Ljava/lang/Object;"
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "left" "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "top" "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "right" "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "bottom" "I"))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "NO_MARGINS" :self (java-new :self "(IIII)V" 0 0 0 0))))
(java-class "Landroid/print/PrintAttributes$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/print/PrintAttributes.java"
    :outer "Landroid/print/PrintAttributes;")
  (:field "attributes" "Landroid/print/PrintAttributes;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "attributes" "Landroid/print/PrintAttributes;"
      (java-new "Landroid/print/PrintAttributes;" "()V")))
  (:method "setMediaSize" "(Landroid/print/PrintAttributes$MediaSize;)Landroid/print/PrintAttributes$Builder;"
      (media-size) (:public)
    (let* ((%object-1 (java-field "attributes" "Landroid/print/PrintAttributes;")))
      (dex-iput-object %object-1 "Landroid/print/PrintAttributes;" "mediaSize"
        "Landroid/print/PrintAttributes$MediaSize;" media-size))
    (java-return this))
  (:method "setResolution"
      "(Landroid/print/PrintAttributes$Resolution;)Landroid/print/PrintAttributes$Builder;" (resolution)
      (:public)
    (let* ((%object-1 (java-field "attributes" "Landroid/print/PrintAttributes;")))
      (dex-iput-object %object-1 "Landroid/print/PrintAttributes;" "resolution"
        "Landroid/print/PrintAttributes$Resolution;" resolution))
    (java-return this))
  (:method "setMinMargins" "(Landroid/print/PrintAttributes$Margins;)Landroid/print/PrintAttributes$Builder;"
      (margins) (:public)
    (let* ((%object-1 (java-field "attributes" "Landroid/print/PrintAttributes;")))
      (dex-iput-object %object-1 "Landroid/print/PrintAttributes;" "minMargins"
        "Landroid/print/PrintAttributes$Margins;" margins))
    (java-return this))
  (:method "setColorMode" "(I)Landroid/print/PrintAttributes$Builder;" (color-mode) (:public)
    (let* ((%object-1 (java-field "attributes" "Landroid/print/PrintAttributes;")))
      (dex-iput %object-1 "Landroid/print/PrintAttributes;" "colorMode" "I" color-mode))
    (java-return this))
  (:method "setDuplexMode" "(I)Landroid/print/PrintAttributes$Builder;" (duplex-mode) (:public)
    (let* ((%object-1 (java-field "attributes" "Landroid/print/PrintAttributes;")))
      (dex-iput %object-1 "Landroid/print/PrintAttributes;" "duplexMode" "I" duplex-mode))
    (java-return this))
  (:method "build" "()Landroid/print/PrintAttributes;" () (:public)
    (let ((a (java-new "Landroid/print/PrintAttributes;" "()V")))
      (dex-iput-object a "Landroid/print/PrintAttributes;" "mediaSize"
        "Landroid/print/PrintAttributes$MediaSize;"
        (dex-iget-object (java-field "attributes" "Landroid/print/PrintAttributes;")
          "Landroid/print/PrintAttributes;" "mediaSize" "Landroid/print/PrintAttributes$MediaSize;"))
      (dex-iput-object a "Landroid/print/PrintAttributes;" "resolution"
        "Landroid/print/PrintAttributes$Resolution;"
        (dex-iget-object (java-field "attributes" "Landroid/print/PrintAttributes;")
          "Landroid/print/PrintAttributes;" "resolution" "Landroid/print/PrintAttributes$Resolution;"))
      (dex-iput-object a "Landroid/print/PrintAttributes;" "minMargins"
        "Landroid/print/PrintAttributes$Margins;"
        (dex-iget-object (java-field "attributes" "Landroid/print/PrintAttributes;")
          "Landroid/print/PrintAttributes;" "minMargins" "Landroid/print/PrintAttributes$Margins;"))
      (dex-iput a "Landroid/print/PrintAttributes;" "colorMode" "I"
        (dex-iget (java-field "attributes" "Landroid/print/PrintAttributes;")
          "Landroid/print/PrintAttributes;" "colorMode" "I"))
      (dex-iput a "Landroid/print/PrintAttributes;" "duplexMode" "I"
        (dex-iget (java-field "attributes" "Landroid/print/PrintAttributes;")
          "Landroid/print/PrintAttributes;" "duplexMode" "I"))
      (java-return a))))
(java-class "Landroid/print/PrintDocumentAdapter;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/print/PrintDocumentAdapter.java")
  (:field "EXTRA_PRINT_PREVIEW" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "EXTRA_PRINT_PREVIEW"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onStart" "()V" () (:public))
  (:method "onLayout"
      "(Landroid/print/PrintAttributes;Landroid/print/PrintAttributes;Landroid/os/CancellationSignal;Landroid/print/PrintDocumentAdapter$LayoutResultCallback;Landroid/os/Bundle;)V"
      (old-attributes new-attributes cancellation-signal callback extras) (:public :abstract))
  (:method "onWrite"
      "([Landroid/print/PageRange;Landroid/os/ParcelFileDescriptor;Landroid/os/CancellationSignal;Landroid/print/PrintDocumentAdapter$WriteResultCallback;)V"
      (pages destination cancellation-signal callback) (:public :abstract))
  (:method "onFinish" "()V" () (:public)))
(java-class "Landroid/print/PrintDocumentAdapter$LayoutResultCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/print/PrintDocumentAdapter.java" :outer "Landroid/print/PrintDocumentAdapter;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onLayoutFinished" "(Landroid/print/PrintDocumentInfo;Z)V" (info changed) (:public))
  (:method "onLayoutFailed" "(Ljava/lang/CharSequence;)V" (error) (:public))
  (:method "onLayoutCancelled" "()V" () (:public)))
(java-class "Landroid/print/PrintDocumentAdapter$WriteResultCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/print/PrintDocumentAdapter.java" :outer "Landroid/print/PrintDocumentAdapter;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onWriteFinished" "([Landroid/print/PageRange;)V" (pages) (:public))
  (:method "onWriteFailed" "(Ljava/lang/CharSequence;)V" (error) (:public))
  (:method "onWriteCancelled" "()V" () (:public)))
(java-class "Landroid/print/PrintDocumentInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/print/PrintDocumentInfo.java")
  (:field "PAGE_COUNT_UNKNOWN" "I" (:public :static :final) -1)
  (:field "CONTENT_TYPE_UNKNOWN" "I" (:public :static :final) -1)
  (:field "CONTENT_TYPE_DOCUMENT" "I" (:public :static :final) 0)
  (:field "CONTENT_TYPE_PHOTO" "I" (:public :static :final) 1)
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "pageCount" "I" (:private :final))
  (:field "contentType" "I" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;II)V" (name page-count content-type) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-set-field "pageCount" "I" page-count)
    (java-set-field "contentType" "I" content-type))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "getPageCount" "()I" () (:public) (java-return (java-field "pageCount" "I")))
  (:method "getContentType" "()I" () (:public) (java-return (java-field "contentType" "I")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/print/PrintDocumentInfo$1;" "()V"))))
(java-class "Landroid/print/PrintDocumentInfo$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/print/PrintDocumentInfo.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/print/PrintDocumentInfo;" (in) (:public)
    (java-return (dex-check-cast "Landroid/print/PrintDocumentInfo;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/print/PrintDocumentInfo;" (size) (:public)
    (java-return (dex-new-array "[Landroid/print/PrintDocumentInfo;" size))))
(java-class "Landroid/print/PrintDocumentInfo$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/print/PrintDocumentInfo.java"
    :outer "Landroid/print/PrintDocumentInfo;")
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "pageCount" "I" (:private))
  (:field "contentType" "I" (:private))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "pageCount" "I" (dex-sget "Landroid/print/PrintDocumentInfo;" "PAGE_COUNT_UNKNOWN" "I"))
    (java-set-field "contentType" "I"
      (dex-sget "Landroid/print/PrintDocumentInfo;" "CONTENT_TYPE_DOCUMENT" "I"))
    (when (or (dex-if-eqz name) (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "name cannot be empty"))))
    (java-set-field "name" "Ljava/lang/String;" name))
  (:method "setPageCount" "(I)Landroid/print/PrintDocumentInfo$Builder;" (page-count) (:public)
    (when (and
            (dex-if-ltz page-count)
            (dex-if-ne page-count (dex-sget "Landroid/print/PrintDocumentInfo;" "PAGE_COUNT_UNKNOWN" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "pageCount must be greater than or equal to zero or PAGE_COUNT_UNKNOWN"))))
    (java-set-field "pageCount" "I" page-count)
    (java-return this))
  (:method "setContentType" "(I)Landroid/print/PrintDocumentInfo$Builder;" (type) (:public)
    (java-set-field "contentType" "I" type)
    (java-return this))
  (:method "build" "()Landroid/print/PrintDocumentInfo;" () (:public)
    (java-return (java-new "Landroid/print/PrintDocumentInfo;" "(Ljava/lang/String;II)V"
                   (java-field "name" "Ljava/lang/String;") (java-field "pageCount" "I")
                   (java-field "contentType" "I")))))
(java-class "Landroid/print/PrintJob;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/print/PrintJob.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/print/PrintManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/print/PrintManager.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "print"
      "(Ljava/lang/String;Landroid/print/PrintDocumentAdapter;Landroid/print/PrintAttributes;)Landroid/print/PrintJob;"
      (print-job-name document-adapter attributes) (:public)
    (java-return 0)))
(java-class "Landroid/print/pdf/PrintedPdfDocument;"
  (:super "Landroid/graphics/pdf/PdfDocument;" :access (:public)
    :source "android/print/pdf/PrintedPdfDocument.java")
  (:field "width" "I" (:private :final))
  (:field "height" "I" (:private :final))
  (:field "content" "Landroid/graphics/Rect;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;Landroid/print/PrintAttributes;)V" (context attributes)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/graphics/pdf/PdfDocument;" "<init>" "()V")
    (let ((size (dex-invoke-virtual attributes "Landroid/print/PrintAttributes;" "getMediaSize"
                  "()Landroid/print/PrintAttributes$MediaSize;")))
      (let ((margins (dex-invoke-virtual attributes "Landroid/print/PrintAttributes;" "getMinMargins"
                       "()Landroid/print/PrintAttributes$Margins;")))
        (java-set-field "width" "I"
          (dex-invoke-static :self "points" "(I)I"
            (dex-invoke-virtual size "Landroid/print/PrintAttributes$MediaSize;" "getWidthMils" "()I")))
        (java-set-field "height" "I"
          (dex-invoke-static :self "points" "(I)I"
            (dex-invoke-virtual size "Landroid/print/PrintAttributes$MediaSize;" "getHeightMils" "()I")))
        (java-set-field "content" "Landroid/graphics/Rect;"
          (if (dex-if-eqz margins)
            (java-new "Landroid/graphics/Rect;" "(IIII)V" 0 0 (java-field "width" "I")
              (java-field "height" "I"))
            (java-new "Landroid/graphics/Rect;" "(IIII)V"
              (dex-invoke-static :self "points" "(I)I"
                (dex-invoke-virtual margins "Landroid/print/PrintAttributes$Margins;" "getLeftMils" "()I"))
              (dex-invoke-static :self "points" "(I)I"
                (dex-invoke-virtual margins "Landroid/print/PrintAttributes$Margins;" "getTopMils" "()I"))
              (dex-sub-int (java-field "width" "I")
                (dex-invoke-static :self "points" "(I)I"
                  (dex-invoke-virtual margins "Landroid/print/PrintAttributes$Margins;" "getRightMils" "()I")))
              (dex-sub-int (java-field "height" "I")
                (dex-invoke-static :self "points" "(I)I"
                  (dex-invoke-virtual margins "Landroid/print/PrintAttributes$Margins;" "getBottomMils" "()I")))))))))
  (:method "points" "(I)I" (mils) (:private :static)
    (java-return (dex-long-to-int (dex-div-long (dex-mul-long (dex-int-to-long mils) 72)
                                    (dex-int-to-long 1000)))))
  (:method "startPage" "(I)Landroid/graphics/pdf/PdfDocument$Page;" (page-number) (:public)
    (java-return (dex-invoke-virtual this :self "startPage"
                   "(Landroid/graphics/pdf/PdfDocument$PageInfo;)Landroid/graphics/pdf/PdfDocument$Page;"
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (java-new "Landroid/graphics/pdf/PdfDocument$PageInfo$Builder;" "(III)V"
                         (java-field "width" "I") (java-field "height" "I") page-number)
                       "Landroid/graphics/pdf/PdfDocument$PageInfo$Builder;" "setContentRect"
                       "(Landroid/graphics/Rect;)Landroid/graphics/pdf/PdfDocument$PageInfo$Builder;"
                       (java-field "content" "Landroid/graphics/Rect;"))
                     "Landroid/graphics/pdf/PdfDocument$PageInfo$Builder;" "create"
                     "()Landroid/graphics/pdf/PdfDocument$PageInfo;"))))
  (:method "getPageWidth" "()I" () (:public) (java-return (java-field "width" "I")))
  (:method "getPageHeight" "()I" () (:public) (java-return (java-field "height" "I")))
  (:method "getPageContentRect" "()Landroid/graphics/Rect;" () (:public)
    (java-return (java-field "content" "Landroid/graphics/Rect;"))))
