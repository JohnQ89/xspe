;;;; android-text.lisp - Java classes of android-text, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/text/AndroidCharacter;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/text/AndroidCharacter.java")
  (:field "EAST_ASIAN_WIDTH_NEUTRAL" "I" (:public :static :final) 0)
  (:field "EAST_ASIAN_WIDTH_AMBIGUOUS" "I" (:public :static :final) 1)
  (:field "EAST_ASIAN_WIDTH_HALF_WIDTH" "I" (:public :static :final) 2)
  (:field "EAST_ASIAN_WIDTH_FULL_WIDTH" "I" (:public :static :final) 3)
  (:field "EAST_ASIAN_WIDTH_NARROW" "I" (:public :static :final) 4)
  (:field "EAST_ASIAN_WIDTH_WIDE" "I" (:public :static :final) 5)
  (:field "MIRRORS" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string (dex-utf16 40 41 60 62 91 93 123 125 171 187 8249 8250 8261 8262 8317 8318 8333 8334
                        8804 8805 8712 8715 8834 8835 8838 8839 9001 9002 10214 10215 10216 10217 10218 10219
                        12296 12297 12298 12299 12300 12301 12302 12303 12304 12305 12308 12309 12310 12311
                        12312 12313 12314 12315 65288 65289 65308 65310 65339 65341 65371 65373 65375 65376
                        65378 65379)))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getMirror" "(C)C" (ch) (:public :static)
    (let ((i (dex-invoke-virtual (dex-sget-object :self "MIRRORS" "Ljava/lang/String;") "Ljava/lang/String;"
               "indexOf" "(I)I" ch)))
      (java-return (if (dex-if-ltz i)
                     ch
                     (dex-invoke-virtual (dex-sget-object :self "MIRRORS" "Ljava/lang/String;")
                       "Ljava/lang/String;" "charAt" "(I)C" (dex-xor-int i 1))))))
  (:method "mirror" "([CII)Z" (text start count) (:public :static)
    (let ((changed 0))
      (let* ((i start))
        (java-loop ((dex-if-lt i (dex-add-int start count)) (setq i (dex-add-int i 1)))
          (let ((m (dex-invoke-static :self "getMirror" "(C)C" (dex-aget-char text i))))
            (when (dex-if-ne m (dex-aget-char text i))
              (progn
                (let* ((%array-3 text) (%index-4 i)) (dex-aput-char %array-3 %index-4 m))
                (setq changed 1))))))
      (java-return changed))))
(java-class "Landroid/text/Annotation;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/ParcelableSpan;") :access (:public)
    :source "android/text/Annotation.java")
  (:field "key" "Ljava/lang/String;" (:private :final))
  (:field "value" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (key value) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "key" "Ljava/lang/String;" key)
    (java-set-field "value" "Ljava/lang/String;" value))
  (:method "getKey" "()Ljava/lang/String;" () (:public) (java-return (java-field "key" "Ljava/lang/String;")))
  (:method "getValue" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "value" "Ljava/lang/String;")))
  (:method "getSpanTypeId" "()I" () (:public) (java-return 18))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "key" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "value" "Ljava/lang/String;"))))
(java-class "Landroid/text/BoringLayout;"
  (:super "Landroid/text/Layout;" :access (:public) :source "android/text/BoringLayout.java")
  (:method "<init>"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFLandroid/text/BoringLayout$Metrics;Z)V"
      (source paint outerwidth align spacing-mult spacing-add metrics include-pad) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFLandroid/text/BoringLayout$Metrics;ZLandroid/text/TextUtils$TruncateAt;I)V"
      source paint outerwidth align spacing-mult spacing-add metrics include-pad 0 outerwidth))
  (:method "<init>"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFLandroid/text/BoringLayout$Metrics;ZLandroid/text/TextUtils$TruncateAt;I)V"
      (source paint outerwidth align spacing-mult spacing-add metrics include-pad ellipsize ellipsized-width)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/text/Layout;" "<init>"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FF)V" source paint
      outerwidth align spacing-mult spacing-add)
    (dex-invoke-virtual this :self "generate" "(IIILandroid/text/TextUtils$TruncateAt;IZ[I[I)V" 0
      (dex-invoke-interface source "Ljava/lang/CharSequence;" "length" "()I") 1 ellipsize ellipsized-width
      include-pad 0 0))
  (:method "<init>"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFLandroid/text/BoringLayout$Metrics;ZLandroid/text/TextUtils$TruncateAt;IZ)V"
      (source paint outer-width align spacing-mult spacing-add metrics include-pad ellipsize ellipsized-width
        use-fallback-line-spacing) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFLandroid/text/BoringLayout$Metrics;ZLandroid/text/TextUtils$TruncateAt;I)V"
      source paint outer-width align spacing-mult spacing-add metrics include-pad ellipsize ellipsized-width))
  (:method "make"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFLandroid/text/BoringLayout$Metrics;Z)Landroid/text/BoringLayout;"
      (source paint outer-width align spacing-mult spacing-add metrics include-pad) (:public :static)
    (java-return (java-new
                   :self
                   "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFLandroid/text/BoringLayout$Metrics;Z)V"
                   source paint outer-width align spacing-mult spacing-add metrics include-pad)))
  (:method "isBoring" "(Ljava/lang/CharSequence;Landroid/text/TextPaint;)Landroid/text/BoringLayout$Metrics;"
      (text paint) (:public :static)
    (java-return (dex-invoke-static :self "isBoring"
                   "(Ljava/lang/CharSequence;Landroid/text/TextPaint;Landroid/text/BoringLayout$Metrics;)Landroid/text/BoringLayout$Metrics;"
                   text paint 0)))
  (:method "isBoring"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;Landroid/text/BoringLayout$Metrics;)Landroid/text/BoringLayout$Metrics;"
      (text paint metrics) (:public :static)
    (java-return (dex-invoke-static :self "isBoring"
                   "(Ljava/lang/CharSequence;Landroid/text/TextPaint;Landroid/text/TextDirectionHeuristic;ZLandroid/text/BoringLayout$Metrics;)Landroid/text/BoringLayout$Metrics;"
                   text paint
                   (dex-sget-object "Landroid/text/TextDirectionHeuristics;" "FIRSTSTRONG_LTR"
                     "Landroid/text/TextDirectionHeuristic;") 0 metrics)))
  (:method "isBoring"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;Landroid/text/TextDirectionHeuristic;Landroid/text/BoringLayout$Metrics;)Landroid/text/BoringLayout$Metrics;"
      (text paint text-dir metrics) (:public :static)
    (java-return (dex-invoke-static :self "isBoring"
                   "(Ljava/lang/CharSequence;Landroid/text/TextPaint;Landroid/text/TextDirectionHeuristic;ZLandroid/text/BoringLayout$Metrics;)Landroid/text/BoringLayout$Metrics;"
                   text paint text-dir 0 metrics)))
  (:method "isBoring"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;Landroid/text/TextDirectionHeuristic;ZLandroid/text/BoringLayout$Metrics;)Landroid/text/BoringLayout$Metrics;"
      (text paint text-dir use-fallback-line-spacing metrics) (:public :static)
    :form
    (let ((s 0) (s-2 0))
      (block method
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I"))
                      (setq i (dex-add-int i 1)))
            (let ((c (dex-invoke-interface text "Ljava/lang/CharSequence;" "charAt" "(I)C" i)))
              (when (or
                      (or
                        (or (or (dex-if-eq c 10) (dex-if-eq c 9)) (and (dex-if-ge c 1424) (dex-if-le c 2303)))
                        (and (dex-if-ge c 55296) (dex-if-le c 57343)))
                      (and (dex-if-ge c 64285) (dex-if-le c 65276)))
                (java-return 0)))))
        (when (and
                (java-instance s "Landroid/text/Spanned;" text)
                (dex-if-gtz (dex-array-length (dex-check-cast "[Landroid/text/style/ParagraphStyle;"
                                                (dex-invoke-interface s "Landroid/text/Spanned;" "getSpans"
                                                  "(IILjava/lang/Class;)[Ljava/lang/Object;" 0
                                                  (dex-invoke-interface text "Ljava/lang/CharSequence;"
                                                    "length" "()I") (dex-const-class
                                                                      "Landroid/text/style/ParagraphStyle;"))))))
          (java-return 0))
        (when (and
                (java-instance s-2 "Landroid/text/Spanned;" text)
                (dex-if-gtz (dex-array-length (dex-check-cast "[Landroid/text/style/MetricAffectingSpan;"
                                                (dex-invoke-interface s-2 "Landroid/text/Spanned;" "getSpans"
                                                  "(IILjava/lang/Class;)[Ljava/lang/Object;" 0
                                                  (dex-invoke-interface text "Ljava/lang/CharSequence;"
                                                    "length" "()I") (dex-const-class
                                                                      "Landroid/text/style/MetricAffectingSpan;"))))))
          (java-return 0))
        (let ((m (if (dex-if-nez metrics) metrics (java-new "Landroid/text/BoringLayout$Metrics;" "()V"))))
          (dex-invoke-virtual paint "Landroid/text/TextPaint;" "getFontMetricsInt"
            "(Landroid/graphics/Paint$FontMetricsInt;)I" m)
          (dex-iput m "Landroid/text/BoringLayout$Metrics;" "width" "I"
            (dex-double-to-int (dex-invoke-static "Ljava/lang/Math;" "ceil" "(D)D"
                                 (dex-float-to-double (dex-invoke-virtual paint "Landroid/text/TextPaint;"
                                                        "measureText" "(Ljava/lang/CharSequence;II)F" text 0
                                                        (dex-invoke-interface text "Ljava/lang/CharSequence;"
                                                          "length" "()I"))))))
          (java-return m)))))
  (:method "isBoring"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;Landroid/text/TextDirectionHeuristic;ZLandroid/graphics/Paint$FontMetrics;Landroid/text/BoringLayout$Metrics;)Landroid/text/BoringLayout$Metrics;"
      (text paint text-dir use-fallback-line-spacing minimum-font-metrics metrics) (:public :static)
    (java-return (dex-invoke-static :self "isBoring"
                   "(Ljava/lang/CharSequence;Landroid/text/TextPaint;Landroid/text/TextDirectionHeuristic;ZLandroid/text/BoringLayout$Metrics;)Landroid/text/BoringLayout$Metrics;"
                   text paint text-dir use-fallback-line-spacing metrics))))
(java-class "Landroid/text/BoringLayout$Metrics;"
  (:super "Landroid/graphics/Paint$FontMetricsInt;" :access (:public :static)
    :source "android/text/BoringLayout.java" :outer "Landroid/text/BoringLayout;")
  (:field "width" "I" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/graphics/Paint$FontMetricsInt;" "<init>" "()V"))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string
                   ("Ljava/lang/String;" (dex-invoke-super this "Landroid/graphics/Paint$FontMetricsInt;"
                                           "toString" "()Ljava/lang/String;")) " width="
                   ("I" (java-field "width" "I"))))))
(java-class "Landroid/text/ClipboardManager;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/text/ClipboardManager.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getText" "()Ljava/lang/CharSequence;" () (:public :abstract))
  (:method "setText" "(Ljava/lang/CharSequence;)V" (text) (:public :abstract))
  (:method "hasText" "()Z" () (:public :abstract)))
(java-class "Landroid/text/Editable;"
  (:super "Ljava/lang/Object;"
    :interfaces
    ("Ljava/lang/CharSequence;" "Landroid/text/GetChars;" "Landroid/text/Spannable;" "Ljava/lang/Appendable;")
    :access (:public :abstract :interface) :source "android/text/Editable.java")
  (:method "replace" "(IILjava/lang/CharSequence;II)Landroid/text/Editable;" (st en source start end)
      (:public :abstract))
  (:method "replace" "(IILjava/lang/CharSequence;)Landroid/text/Editable;" (st en text) (:public :abstract))
  (:method "insert" "(ILjava/lang/CharSequence;II)Landroid/text/Editable;" (where text start end)
      (:public :abstract))
  (:method "insert" "(ILjava/lang/CharSequence;)Landroid/text/Editable;" (where text) (:public :abstract))
  (:method "delete" "(II)Landroid/text/Editable;" (st en) (:public :abstract))
  (:method "append" "(Ljava/lang/CharSequence;)Landroid/text/Editable;" (text) (:public :abstract))
  (:method "append" "(Ljava/lang/CharSequence;II)Landroid/text/Editable;" (text start end) (:public :abstract))
  (:method "append" "(C)Landroid/text/Editable;" (text) (:public :abstract))
  (:method "clear" "()V" () (:public :abstract))
  (:method "clearSpans" "()V" () (:public :abstract))
  (:method "setFilters" "([Landroid/text/InputFilter;)V" (filters) (:public :abstract))
  (:method "getFilters" "()[Landroid/text/InputFilter;" () (:public :abstract)))
(java-class "Landroid/text/Editable$Factory;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/text/Editable.java"
    :outer "Landroid/text/Editable;")
  (:field "INSTANCE" "Landroid/text/Editable$Factory;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/text/Editable$Factory;" () (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "newEditable" "(Ljava/lang/CharSequence;)Landroid/text/Editable;" (source) (:public)
    (java-return (java-new "Landroid/text/SpannableStringBuilder;" "(Ljava/lang/CharSequence;)V" source)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
(java-class "Landroid/text/GetChars;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/CharSequence;") :access (:public :abstract :interface)
    :source "android/text/GetChars.java")
  (:method "getChars" "(II[CI)V" (start end dest destoff) (:public :abstract)))
(java-class "Landroid/text/GraphemeClusterSegmentFinder;"
  (:super "Landroid/text/SegmentFinder;" :access (:public)
    :source "android/text/GraphemeClusterSegmentFinder.java")
  (:field "it" "Ljava/text/BreakIterator;" (:private :final))
  (:field "length" "I" (:private :final))
  (:method "<init>" "(Ljava/lang/CharSequence;Landroid/text/TextPaint;)V" (text paint) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/SegmentFinder;" "<init>" "()V")
    (java-set-field "it" "Ljava/text/BreakIterator;"
      (dex-invoke-static "Ljava/text/BreakIterator;" "getCharacterInstance" "()Ljava/text/BreakIterator;"))
    (dex-invoke-virtual (java-field "it" "Ljava/text/BreakIterator;") "Ljava/text/BreakIterator;" "setText"
      "(Ljava/lang/String;)V"
      (dex-invoke-interface text "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;"))
    (java-set-field "length" "I" (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I")))
  (:method "previousStartBoundary" "(I)I" (offset) (:public)
    (java-return (if (dex-if-lez offset)
                   (dex-sget "Landroid/text/SegmentFinder;" "DONE" "I")
                   (dex-invoke-virtual (java-field "it" "Ljava/text/BreakIterator;")
                     "Ljava/text/BreakIterator;" "preceding" "(I)I"
                     (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" offset (java-field "length" "I"))))))
  (:method "previousEndBoundary" "(I)I" (offset) (:public)
    (java-return (if (dex-if-lez offset)
                   (dex-sget "Landroid/text/SegmentFinder;" "DONE" "I")
                   (if (dex-if-eqz (dex-invoke-virtual (java-field "it" "Ljava/text/BreakIterator;")
                                     "Ljava/text/BreakIterator;" "preceding" "(I)I"
                                     (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" offset
                                       (java-field "length" "I"))))
                     (dex-sget "Landroid/text/SegmentFinder;" "DONE" "I")
                     (dex-invoke-virtual (java-field "it" "Ljava/text/BreakIterator;")
                       "Ljava/text/BreakIterator;" "current" "()I")))))
  (:method "nextStartBoundary" "(I)I" (offset) (:public)
    (let ((n (if (dex-if-ge offset (java-field "length" "I"))
               (dex-sget "Landroid/text/SegmentFinder;" "DONE" "I")
               (dex-invoke-virtual (java-field "it" "Ljava/text/BreakIterator;") "Ljava/text/BreakIterator;"
                 "following" "(I)I" offset))))
      (java-return (if (dex-if-ge n (java-field "length" "I"))
                     (dex-sget "Landroid/text/SegmentFinder;" "DONE" "I")
                     n))))
  (:method "nextEndBoundary" "(I)I" (offset) (:public)
    (java-return (if (dex-if-ge offset (java-field "length" "I"))
                   (dex-sget "Landroid/text/SegmentFinder;" "DONE" "I")
                   (dex-invoke-virtual (java-field "it" "Ljava/text/BreakIterator;")
                     "Ljava/text/BreakIterator;" "following" "(I)I" offset)))))
(java-class "Landroid/text/Html;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/text/Html.java")
  (:field "TO_HTML_PARAGRAPH_LINES_CONSECUTIVE" "I" (:public :static :final) 0)
  (:field "TO_HTML_PARAGRAPH_LINES_INDIVIDUAL" "I" (:public :static :final) 1)
  (:field "FROM_HTML_SEPARATOR_LINE_BREAK_PARAGRAPH" "I" (:public :static :final) 1)
  (:field "FROM_HTML_SEPARATOR_LINE_BREAK_HEADING" "I" (:public :static :final) 2)
  (:field "FROM_HTML_SEPARATOR_LINE_BREAK_LIST_ITEM" "I" (:public :static :final) 4)
  (:field "FROM_HTML_SEPARATOR_LINE_BREAK_LIST" "I" (:public :static :final) 8)
  (:field "FROM_HTML_SEPARATOR_LINE_BREAK_DIV" "I" (:public :static :final) 16)
  (:field "FROM_HTML_SEPARATOR_LINE_BREAK_BLOCKQUOTE" "I" (:public :static :final) 32)
  (:field "FROM_HTML_OPTION_USE_CSS_COLORS" "I" (:public :static :final) 256)
  (:field "FROM_HTML_MODE_LEGACY" "I" (:public :static :final) 0)
  (:field "FROM_HTML_MODE_COMPACT" "I" (:public :static :final) 63)
  (:field "HEADING_SIZES" "[F" (:private :static :final))
  (:field "ATTR" "Ljava/util/regex/Pattern;" (:private :static :final))
  (:field "ENTITY" "Ljava/util/regex/Pattern;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "fromHtml" "(Ljava/lang/String;)Landroid/text/Spanned;" (source) (:public :static)
    (java-return (dex-invoke-static :self "fromHtml"
                   "(Ljava/lang/String;ILandroid/text/Html$ImageGetter;Landroid/text/Html$TagHandler;)Landroid/text/Spanned;"
                   source (dex-sget :self "FROM_HTML_MODE_LEGACY" "I") 0 0)))
  (:method "fromHtml" "(Ljava/lang/String;I)Landroid/text/Spanned;" (source flags) (:public :static)
    (java-return (dex-invoke-static :self "fromHtml"
                   "(Ljava/lang/String;ILandroid/text/Html$ImageGetter;Landroid/text/Html$TagHandler;)Landroid/text/Spanned;"
                   source flags 0 0)))
  (:method "fromHtml"
      "(Ljava/lang/String;Landroid/text/Html$ImageGetter;Landroid/text/Html$TagHandler;)Landroid/text/Spanned;"
      (source image-getter tag-handler) (:public :static)
    (java-return (dex-invoke-static :self "fromHtml"
                   "(Ljava/lang/String;ILandroid/text/Html$ImageGetter;Landroid/text/Html$TagHandler;)Landroid/text/Spanned;"
                   source (dex-sget :self "FROM_HTML_MODE_LEGACY" "I") image-getter tag-handler)))
  (:method "fromHtml"
      "(Ljava/lang/String;ILandroid/text/Html$ImageGetter;Landroid/text/Html$TagHandler;)Landroid/text/Spanned;"
      (source flags image-getter tag-handler) (:public :static)
    (let ((out (java-new "Landroid/text/SpannableStringBuilder;" "()V")))
      (let ((open (java-new "Ljava/util/ArrayList;" "()V")))
        (let ((i 0))
          (let ((n (dex-invoke-virtual source "Ljava/lang/String;" "length" "()I")))
            (java-loop ((dex-if-lt i n))
              (let ((c (dex-invoke-virtual source "Ljava/lang/String;" "charAt" "(I)C" i)))
                (when (dex-if-eq c 60)
                  (progn
                    (when (dex-if-nez (dex-invoke-virtual source "Ljava/lang/String;" "startsWith"
                                        "(Ljava/lang/String;I)Z" (dex-const-string "<!--") i))
                      (let ((e (dex-invoke-virtual source "Ljava/lang/String;" "indexOf"
                                 "(Ljava/lang/String;I)I" (dex-const-string "-->") (dex-add-int i 4))))
                        (setq i (if (dex-if-ltz e) n (dex-add-int e 3)))
                        (return-from continue)))
                    (let ((e-2 (dex-invoke-virtual source "Ljava/lang/String;" "indexOf" "(II)I" 62 i)))
                      (when (dex-if-ltz e-2) (setq e-2 n))
                      (let ((body (dex-invoke-virtual
                                    (dex-invoke-virtual source "Ljava/lang/String;" "substring"
                                      "(II)Ljava/lang/String;" (dex-add-int i 1) e-2) "Ljava/lang/String;"
                                    "trim" "()Ljava/lang/String;")))
                        (setq i (dex-add-int e-2 1))
                        (let ((closing (dex-invoke-virtual body "Ljava/lang/String;" "startsWith"
                                         "(Ljava/lang/String;)Z" (dex-const-string "/"))))
                          (when (dex-if-nez closing)
                            (setq body (dex-invoke-virtual body "Ljava/lang/String;" "substring"
                                         "(I)Ljava/lang/String;" 1)))
                          (let ((self-closing (dex-invoke-virtual body "Ljava/lang/String;" "endsWith"
                                                "(Ljava/lang/String;)Z" (dex-const-string "/"))))
                            (when (dex-if-nez self-closing)
                              (setq body (dex-invoke-virtual body "Ljava/lang/String;" "substring"
                                           "(II)Ljava/lang/String;" 0
                                           (dex-sub-int
                                             (dex-invoke-virtual body "Ljava/lang/String;" "length" "()I") 1))))
                            (let ((sp 0))
                              (java-loop ((and
                                            (dex-if-lt sp (dex-invoke-virtual body "Ljava/lang/String;"
                                                            "length" "()I"))
                                            (not (dex-if-nez (dex-invoke-static "Ljava/lang/Character;"
                                                               "isWhitespace" "(C)Z" (dex-invoke-virtual body
                                                                                       "Ljava/lang/String;"
                                                                                       "charAt" "(I)C" sp))))))
                                (setq sp (dex-add-int sp 1)))
                              (let ((tag (dex-invoke-virtual
                                           (dex-invoke-virtual body "Ljava/lang/String;" "substring"
                                             "(II)Ljava/lang/String;" 0 sp) "Ljava/lang/String;" "toLowerCase"
                                           "(Ljava/util/Locale;)Ljava/lang/String;"
                                           (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;"))))
                                (when (or
                                        (or
                                          (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "isEmpty"
                                                        "()Z"))
                                          (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;"
                                                        "startsWith" "(Ljava/lang/String;)Z"
                                                        (dex-const-string "!"))))
                                        (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "startsWith"
                                                      "(Ljava/lang/String;)Z" (dex-const-string "?"))))
                                  (return-from continue))
                                (if (dex-if-nez closing)
                                  (dex-invoke-static :self "end"
                                    "(Landroid/text/SpannableStringBuilder;Ljava/util/ArrayList;Ljava/lang/String;ILandroid/text/Html$TagHandler;)V"
                                    out open tag flags tag-handler)
                                  (let ((attrs (java-new "Ljava/util/HashMap;" "()V")))
                                    (let ((m (dex-invoke-virtual
                                               (dex-sget-object :self "ATTR" "Ljava/util/regex/Pattern;")
                                               "Ljava/util/regex/Pattern;" "matcher"
                                               "(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;"
                                               (dex-invoke-virtual body "Ljava/lang/String;" "substring"
                                                 "(I)Ljava/lang/String;" sp))))
                                      (java-loop ((dex-if-nez (dex-invoke-virtual m
                                                                "Ljava/util/regex/Matcher;" "find" "()Z")))
                                        (let ((v (if (dex-if-nez (dex-invoke-virtual m
                                                                   "Ljava/util/regex/Matcher;" "group"
                                                                   "(I)Ljava/lang/String;" 2))
                                                   (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "group"
                                                     "(I)Ljava/lang/String;" 2)
                                                   (if (dex-if-nez (dex-invoke-virtual m
                                                                     "Ljava/util/regex/Matcher;" "group"
                                                                     "(I)Ljava/lang/String;" 3))
                                                     (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "group"
                                                       "(I)Ljava/lang/String;" 3)
                                                     (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "group"
                                                       "(I)Ljava/lang/String;" 4)))))
                                          (dex-check-cast "Ljava/lang/String;"
                                            (dex-invoke-interface attrs "Ljava/util/Map;" "put"
                                              "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                                              (dex-invoke-virtual
                                                (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "group"
                                                  "(I)Ljava/lang/String;" 1) "Ljava/lang/String;"
                                                "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
                                                (dex-sget-object "Ljava/util/Locale;" "ROOT"
                                                  "Ljava/util/Locale;"))
                                              (if (dex-if-nez v)
                                                (dex-invoke-static :self "decode"
                                                  "(Ljava/lang/String;)Ljava/lang/String;" v)
                                                (dex-const-string ""))))))
                                      (dex-invoke-static :self "start"
                                        "(Landroid/text/SpannableStringBuilder;Ljava/util/ArrayList;Ljava/lang/String;Ljava/util/Map;ILandroid/text/Html$ImageGetter;Landroid/text/Html$TagHandler;)V"
                                        out open tag attrs flags image-getter tag-handler)
                                      (when (dex-if-nez self-closing)
                                        (dex-invoke-static :self "end"
                                          "(Landroid/text/SpannableStringBuilder;Ljava/util/ArrayList;Ljava/lang/String;ILandroid/text/Html$TagHandler;)V"
                                          out open tag flags tag-handler)))))
                                (return-from continue)))))))))
                (let ((e-3 (dex-invoke-virtual source "Ljava/lang/String;" "indexOf" "(II)I" 60 i)))
                  (when (dex-if-ltz e-3) (setq e-3 n))
                  (let ((text (dex-invoke-static :self "decode" "(Ljava/lang/String;)Ljava/lang/String;"
                                (dex-invoke-virtual source "Ljava/lang/String;" "substring"
                                  "(II)Ljava/lang/String;" i e-3))))
                    (setq i e-3)
                    (let* ((k 0))
                      (java-loop ((dex-if-lt k (dex-invoke-virtual text "Ljava/lang/String;" "length" "()I"))
                                  (setq k (dex-add-int k 1)))
                        (let ((t% (dex-invoke-virtual text "Ljava/lang/String;" "charAt" "(I)C" k)))
                          (if (or
                                (or (or (dex-if-eq t% 32) (dex-if-eq t% 10)) (dex-if-eq t% 9))
                                (dex-if-eq t% 13))
                            (let ((len (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;"
                                         "length" "()I")))
                              (let ((last (if (dex-if-eqz len)
                                            10
                                            (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;"
                                              "charAt" "(I)C" (dex-sub-int len 1)))))
                                (when (and (dex-if-ne last 32) (dex-if-ne last 10))
                                  (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "append"
                                    "(C)Landroid/text/SpannableStringBuilder;" 32))))
                            (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "append"
                              "(C)Landroid/text/SpannableStringBuilder;" t%)))))))))
            (java-return out))))))
  (:method "separator" "(Ljava/lang/String;I)I" (tag flags) (:private :static)
    (let ((bit 0))
      (block break-1
        (let ((%switch-2 tag))
          (tagbody
            (dex-string-switch %switch-2 (("p") case-3) (("div") case-4) (("li") case-5) (("ul") case-6)
              (("ol") case-7) (("blockquote") case-8) (:default case-9))
            case-3
            (setq bit (dex-sget :self "FROM_HTML_SEPARATOR_LINE_BREAK_PARAGRAPH" "I"))
            (return-from break-1)
            case-4
            (setq bit (dex-sget :self "FROM_HTML_SEPARATOR_LINE_BREAK_DIV" "I"))
            (return-from break-1)
            case-5
            (setq bit (dex-sget :self "FROM_HTML_SEPARATOR_LINE_BREAK_LIST_ITEM" "I"))
            (return-from break-1)
            case-6
            case-7
            (setq bit (dex-sget :self "FROM_HTML_SEPARATOR_LINE_BREAK_LIST" "I"))
            (return-from break-1)
            case-8
            (setq bit (dex-sget :self "FROM_HTML_SEPARATOR_LINE_BREAK_BLOCKQUOTE" "I"))
            (return-from break-1)
            case-9
            (when (and
                    (and
                      (and
                        (dex-if-eq (dex-invoke-virtual tag "Ljava/lang/String;" "length" "()I") 2)
                        (dex-if-eq (dex-invoke-virtual tag "Ljava/lang/String;" "charAt" "(I)C" 0) 104))
                      (dex-if-ge (dex-invoke-virtual tag "Ljava/lang/String;" "charAt" "(I)C" 1) 49))
                    (dex-if-le (dex-invoke-virtual tag "Ljava/lang/String;" "charAt" "(I)C" 1) 54))
              (progn
                (setq bit (dex-sget :self "FROM_HTML_SEPARATOR_LINE_BREAK_HEADING" "I"))
                (return-from break-1)))
            (java-return 0))))
      (java-return (if (dex-if-nez (dex-and-int flags bit)) 1 2))))
  (:method "newlines" "(Landroid/text/SpannableStringBuilder;I)V" (out count) (:private :static)
    (let ((len (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "length" "()I")))
      (when (dex-if-eqz len) (java-return))
      (let ((have 0))
        (java-loop ((and
                      (dex-if-lt have len)
                      (dex-if-eq
                        (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "charAt" "(I)C"
                          (dex-sub-int (dex-sub-int len 1) have)) 10)))
          (setq have (dex-add-int have 1)))
        (when (and
                (dex-if-eqz have)
                (dex-if-eq
                  (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "charAt" "(I)C"
                    (dex-sub-int len 1)) 32))
          (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "delete"
            "(II)Landroid/text/SpannableStringBuilder;" (dex-sub-int len 1) len))
        (java-loop ((dex-if-lt have count) (setq have (dex-add-int have 1)))
          (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "append"
            "(C)Landroid/text/SpannableStringBuilder;" 10)))))
  (:method "start"
      "(Landroid/text/SpannableStringBuilder;Ljava/util/ArrayList;Ljava/lang/String;Ljava/util/Map;ILandroid/text/Html$ImageGetter;Landroid/text/Html$TagHandler;)V"
      (out open tag attrs flags getter handler) (:private :static)
    (let ((sep (dex-invoke-static :self "separator" "(Ljava/lang/String;I)I" tag flags)))
      (when (dex-if-gtz sep)
        (dex-invoke-static :self "newlines" "(Landroid/text/SpannableStringBuilder;I)V" out sep))
      (block break-1
        (let ((%switch-2 tag))
          (tagbody
            (dex-string-switch %switch-2 (("br") case-3) (("img") case-4) (("p") case-5) (("div") case-6)
              (("ul") case-7) (("ol") case-8) (("li") case-9) (("blockquote") case-10) (("b") case-11)
              (("strong") case-12) (("i") case-13) (("em") case-14) (("cite") case-15) (("dfn") case-16)
              (("u") case-17) (("ins") case-18) (("s") case-19) (("strike") case-20) (("del") case-21)
              (("sub") case-22) (("sup") case-23) (("big") case-24) (("small") case-25) (("tt") case-26)
              (("a") case-27) (("font") case-28) (("span") case-29) (("h1") case-30) (("h2") case-31)
              (("h3") case-32) (("h4") case-33) (("h5") case-34) (("h6") case-35) (:default case-36))
            case-3
            (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "append"
              "(C)Landroid/text/SpannableStringBuilder;" 10)
            (java-return)
            case-4
            (let ((src (dex-check-cast "Ljava/lang/String;"
                         (dex-invoke-interface attrs "Ljava/util/Map;" "get"
                           "(Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "src")))))
              (let ((d (if (dex-if-nez getter)
                         (dex-invoke-interface getter "Landroid/text/Html$ImageGetter;" "getDrawable"
                           "(Ljava/lang/String;)Landroid/graphics/drawable/Drawable;" src)
                         0)))
                (when (dex-if-eqz d) (setq d (java-new "Landroid/graphics/drawable/ColorDrawable;" "(I)V" 0)))
                (let ((len (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "length" "()I")))
                  (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "append"
                    "(C)Landroid/text/SpannableStringBuilder;" 65532)
                  (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "setSpan"
                    "(Ljava/lang/Object;III)V"
                    (java-new "Landroid/text/style/ImageSpan;"
                      "(Landroid/graphics/drawable/Drawable;Ljava/lang/String;)V" d src) len
                    (dex-add-int len 1) (dex-sget "Landroid/text/Spanned;" "SPAN_EXCLUSIVE_EXCLUSIVE" "I"))
                  (java-return))))
            case-5
            case-6
            case-7
            case-8
            case-9
            case-10
            case-11
            case-12
            case-13
            case-14
            case-15
            case-16
            case-17
            case-18
            case-19
            case-20
            case-21
            case-22
            case-23
            case-24
            case-25
            case-26
            case-27
            case-28
            case-29
            case-30
            case-31
            case-32
            case-33
            case-34
            case-35
            (dex-invoke-virtual open "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
              (java-new "Landroid/text/Html$Open;" "(Ljava/lang/String;ILjava/util/Map;)V" tag
                (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "length" "()I") attrs))
            (java-return)
            case-36
            (when (dex-if-nez handler)
              (dex-invoke-interface handler "Landroid/text/Html$TagHandler;" "handleTag"
                "(ZLjava/lang/String;Landroid/text/Editable;Lorg/xml/sax/XMLReader;)V" 1 tag out 0)))))))
  (:method "end"
      "(Landroid/text/SpannableStringBuilder;Ljava/util/ArrayList;Ljava/lang/String;ILandroid/text/Html$TagHandler;)V"
      (out open tag flags handler) (:private :static)
    (when (or
            (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                          (dex-const-string "br")))
            (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                          (dex-const-string "img"))))
      (java-return))
    (let ((at (dex-sub-int (dex-invoke-virtual open "Ljava/util/ArrayList;" "size" "()I") 1)))
      (java-loop ((and
                    (dex-if-gez at)
                    (not (dex-if-nez (dex-invoke-virtual
                                       (dex-iget-object
                                         (dex-check-cast "Landroid/text/Html$Open;"
                                           (dex-invoke-virtual open "Ljava/util/ArrayList;" "get"
                                             "(I)Ljava/lang/Object;" at)) "Landroid/text/Html$Open;" "tag"
                                         "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                       "(Ljava/lang/Object;)Z" tag)))))
        (setq at (dex-sub-int at 1)))
      (when (dex-if-ltz at)
        (progn
          (when (and
                  (dex-if-nez handler)
                  (dex-if-eqz (dex-invoke-static :self "separator" "(Ljava/lang/String;I)I" tag flags)))
            (dex-invoke-interface handler "Landroid/text/Html$TagHandler;" "handleTag"
              "(ZLjava/lang/String;Landroid/text/Editable;Lorg/xml/sax/XMLReader;)V" 0 tag out 0))
          (java-return)))
      (let ((o (dex-check-cast "Landroid/text/Html$Open;"
                 (dex-invoke-virtual open "Ljava/util/ArrayList;" "remove" "(I)Ljava/lang/Object;" at))))
        (let ((sep (dex-invoke-static :self "separator" "(Ljava/lang/String;I)I" tag flags)))
          (when (dex-if-gtz sep)
            (dex-invoke-static :self "newlines" "(Landroid/text/SpannableStringBuilder;I)V" out sep))
          (let ((s (dex-iget o "Landroid/text/Html$Open;" "start" "I")))
            (let ((e (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "length" "()I")))
              (when (dex-if-eq s e) (java-return))
              (block break-4
                (let ((%switch-5 tag))
                  (tagbody
                    (dex-string-switch %switch-5 (("b") case-6) (("strong") case-7) (("i") case-8)
                      (("em") case-9) (("cite") case-10) (("dfn") case-11) (("u") case-12) (("ins") case-13)
                      (("s") case-14) (("strike") case-15) (("del") case-16) (("sub") case-17)
                      (("sup") case-18) (("big") case-19) (("small") case-20) (("tt") case-21) (("a") case-22)
                      (("font") case-23) (("span") case-24) (("p") case-25) (("div") case-26)
                      (:default case-27))
                    case-6
                    case-7
                    (dex-invoke-static :self "span"
                      "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                      (java-new "Landroid/text/style/StyleSpan;" "(I)V"
                        (dex-sget "Landroid/graphics/Typeface;" "BOLD" "I")) s e)
                    (return-from break-4)
                    case-8
                    case-9
                    case-10
                    case-11
                    (dex-invoke-static :self "span"
                      "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                      (java-new "Landroid/text/style/StyleSpan;" "(I)V"
                        (dex-sget "Landroid/graphics/Typeface;" "ITALIC" "I")) s e)
                    (return-from break-4)
                    case-12
                    case-13
                    (dex-invoke-static :self "span"
                      "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                      (java-new "Landroid/text/style/UnderlineSpan;" "()V") s e)
                    (return-from break-4)
                    case-14
                    case-15
                    case-16
                    (dex-invoke-static :self "span"
                      "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                      (java-new "Landroid/text/style/StrikethroughSpan;" "()V") s e)
                    (return-from break-4)
                    case-17
                    (dex-invoke-static :self "span"
                      "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                      (java-new "Landroid/text/style/SubscriptSpan;" "()V") s e)
                    (return-from break-4)
                    case-18
                    (dex-invoke-static :self "span"
                      "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                      (java-new "Landroid/text/style/SuperscriptSpan;" "()V") s e)
                    (return-from break-4)
                    case-19
                    (dex-invoke-static :self "span"
                      "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                      (java-new "Landroid/text/style/RelativeSizeSpan;" "(F)V" (dex-const-float #x3FA00000)) s
                      e)
                    (return-from break-4)
                    case-20
                    (dex-invoke-static :self "span"
                      "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                      (java-new "Landroid/text/style/RelativeSizeSpan;" "(F)V" (dex-const-float #x3F4CCCCD)) s
                      e)
                    (return-from break-4)
                    case-21
                    (dex-invoke-static :self "span"
                      "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                      (java-new "Landroid/text/style/TypefaceSpan;" "(Ljava/lang/String;)V"
                        (dex-const-string "monospace")) s e)
                    (return-from break-4)
                    case-22
                    (when (dex-if-nez (dex-check-cast "Ljava/lang/String;"
                                        (dex-invoke-interface
                                          (dex-iget-object o "Landroid/text/Html$Open;" "attrs"
                                            "Ljava/util/Map;") "Ljava/util/Map;" "get"
                                          "(Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "href"))))
                      (dex-invoke-static :self "span"
                        "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                        (java-new "Landroid/text/style/URLSpan;" "(Ljava/lang/String;)V"
                          (dex-check-cast "Ljava/lang/String;"
                            (dex-invoke-interface
                              (dex-iget-object o "Landroid/text/Html$Open;" "attrs" "Ljava/util/Map;")
                              "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                              (dex-const-string "href")))) s e))
                    (return-from break-4)
                    case-23
                    (let ((face (dex-check-cast "Ljava/lang/String;"
                                  (dex-invoke-interface
                                    (dex-iget-object o "Landroid/text/Html$Open;" "attrs" "Ljava/util/Map;")
                                    "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                    (dex-const-string "face")))))
                      (when (and
                              (dex-if-nez face)
                              (not (dex-if-nez (dex-invoke-virtual face "Ljava/lang/String;" "isEmpty" "()Z"))))
                        (dex-invoke-static :self "span"
                          "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                          (java-new "Landroid/text/style/TypefaceSpan;" "(Ljava/lang/String;)V" face) s e))
                      (dex-invoke-static :self "color"
                        "(Landroid/text/SpannableStringBuilder;Ljava/lang/String;II)V" out
                        (dex-check-cast "Ljava/lang/String;"
                          (dex-invoke-interface
                            (dex-iget-object o "Landroid/text/Html$Open;" "attrs" "Ljava/util/Map;")
                            "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                            (dex-const-string "color"))) s e)
                      (return-from break-4))
                    case-24
                    case-25
                    case-26
                    (let ((style (dex-check-cast "Ljava/lang/String;"
                                   (dex-invoke-interface
                                     (dex-iget-object o "Landroid/text/Html$Open;" "attrs" "Ljava/util/Map;")
                                     "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                     (dex-const-string "style")))))
                      (let ((m (if (dex-if-nez style)
                                 (dex-invoke-virtual
                                   (dex-invoke-static "Ljava/util/regex/Pattern;" "compile"
                                     "(Ljava/lang/String;)Ljava/util/regex/Pattern;"
                                     (dex-const-string "(?:^|;)\\s*color\\s*:\\s*([^;]+)"))
                                   "Ljava/util/regex/Pattern;" "matcher"
                                   "(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;" style)
                                 0)))
                        (when (and
                                (dex-if-nez m)
                                (dex-if-nez (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "find" "()Z")))
                          (dex-invoke-static :self "color"
                            "(Landroid/text/SpannableStringBuilder;Ljava/lang/String;II)V" out
                            (dex-invoke-virtual
                              (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "group"
                                "(I)Ljava/lang/String;" 1) "Ljava/lang/String;" "trim" "()Ljava/lang/String;")
                            s e))
                        (return-from break-4)))
                    case-27
                    (when (and
                            (dex-if-eq (dex-invoke-virtual tag "Ljava/lang/String;" "length" "()I") 2)
                            (dex-if-eq (dex-invoke-virtual tag "Ljava/lang/String;" "charAt" "(I)C" 0) 104))
                      (let ((end e))
                        (java-loop ((and
                                      (dex-if-gt end s)
                                      (dex-if-eq
                                        (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;"
                                          "charAt" "(I)C" (dex-sub-int end 1)) 10)))
                          (setq end (dex-sub-int end 1)))
                        (when (dex-if-gt end s)
                          (progn
                            (dex-invoke-static :self "span"
                              "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                              (java-new "Landroid/text/style/RelativeSizeSpan;" "(F)V"
                                (dex-aget (dex-sget-object :self "HEADING_SIZES" "[F")
                                  (dex-sub-int (dex-invoke-virtual tag "Ljava/lang/String;" "charAt" "(I)C" 1)
                                    49))) s end)
                            (dex-invoke-static :self "span"
                              "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
                              (java-new "Landroid/text/style/StyleSpan;" "(I)V"
                                (dex-sget "Landroid/graphics/Typeface;" "BOLD" "I")) s end))))))))))))))
  (:method "span" "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" (out what start end)
      (:private :static)
    (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "setSpan" "(Ljava/lang/Object;III)V" what
      start end (dex-sget "Landroid/text/Spanned;" "SPAN_EXCLUSIVE_EXCLUSIVE" "I")))
  (:method "color" "(Landroid/text/SpannableStringBuilder;Ljava/lang/String;II)V" (out c start end)
      (:private :static)
    (when (or (dex-if-eqz c) (dex-if-nez (dex-invoke-virtual c "Ljava/lang/String;" "isEmpty" "()Z")))
      (java-return))
    (dex-try
      (dex-invoke-static :self "span" "(Landroid/text/SpannableStringBuilder;Ljava/lang/Object;II)V" out
        (java-new "Landroid/text/style/ForegroundColorSpan;" "(I)V"
          (dex-or-int (dex-invoke-static "Landroid/graphics/Color;" "parseColor" "(Ljava/lang/String;)I" c)
            -16777216)) start end)
      (:catch ("Ljava/lang/IllegalArgumentException;") e)))
  (:method "decode" "(Ljava/lang/String;)Ljava/lang/String;" (s) (:private :static)
    (when (dex-if-ltz (dex-invoke-virtual s "Ljava/lang/String;" "indexOf" "(I)I" 38)) (java-return s))
    (let ((m (dex-invoke-virtual (dex-sget-object :self "ENTITY" "Ljava/util/regex/Pattern;")
               "Ljava/util/regex/Pattern;" "matcher" "(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;" s)))
      (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
        (let ((last 0))
          (java-loop ((dex-if-nez (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "find" "()Z")))
            (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/CharSequence;II)Ljava/lang/StringBuilder;" s last
              (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "start" "()I"))
            (let ((name (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "group" "(I)Ljava/lang/String;" 1)))
              (let ((r 0))
                (dex-try
                  (if (or
                        (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "startsWith"
                                      "(Ljava/lang/String;)Z" (dex-const-string "#x")))
                        (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "startsWith"
                                      "(Ljava/lang/String;)Z" (dex-const-string "#X"))))
                    (setq r (java-new "Ljava/lang/String;" "([C)V"
                              (dex-invoke-static "Ljava/lang/Character;" "toChars" "(I)[C"
                                (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;I)I"
                                  (dex-invoke-virtual name "Ljava/lang/String;" "substring"
                                    "(I)Ljava/lang/String;" 2) 16))))
                    (if (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "startsWith"
                                      "(Ljava/lang/String;)Z" (dex-const-string "#")))
                      (setq r (java-new "Ljava/lang/String;" "([C)V"
                                (dex-invoke-static "Ljava/lang/Character;" "toChars" "(I)[C"
                                  (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                                    (dex-invoke-virtual name "Ljava/lang/String;" "substring"
                                      "(I)Ljava/lang/String;" 1)))))
                      (setq r (block switch-3
                                (let ((%switch-4 name))
                                  (tagbody
                                    (dex-string-switch %switch-4 (("lt") case-5) (("gt") case-6)
                                      (("amp") case-7) (("quot") case-8) (("apos") case-9) (("nbsp") case-10)
                                      (("copy") case-11) (("reg") case-12) (:default case-13))
                                    case-5
                                    (return-from switch-3 (dex-const-string "<"))
                                    case-6
                                    (return-from switch-3 (dex-const-string ">"))
                                    case-7
                                    (return-from switch-3 (dex-const-string "&"))
                                    case-8
                                    (return-from switch-3 (dex-const-string "\""))
                                    case-9
                                    (return-from switch-3 (dex-const-string "'"))
                                    case-10
                                    (return-from switch-3 (dex-const-string (dex-utf16 160)))
                                    case-11
                                    (return-from switch-3 (dex-const-string (dex-utf16 169)))
                                    case-12
                                    (return-from switch-3 (dex-const-string (dex-utf16 174)))
                                    case-13
                                    (return-from switch-3 (dex-invoke-virtual m "Ljava/util/regex/Matcher;"
                                                            "group" "()Ljava/lang/String;"))))))))
                  (:catch ("Ljava/lang/IllegalArgumentException;") e
                    (setq r (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "group" "()Ljava/lang/String;"))))
                (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;" r)
                (setq last (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "end" "()I")))))
          (java-return (dex-invoke-virtual
                         (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                           "(Ljava/lang/CharSequence;II)Ljava/lang/StringBuilder;" s last
                           (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I"))
                         "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))))
  (:method "toHtml" "(Landroid/text/Spanned;)Ljava/lang/String;" (text) (:public :static)
    (java-return (dex-invoke-static :self "toHtml" "(Landroid/text/Spanned;I)Ljava/lang/String;" text
                   (dex-sget :self "TO_HTML_PARAGRAPH_LINES_CONSECUTIVE" "I"))))
  (:method "toHtml" "(Landroid/text/Spanned;I)Ljava/lang/String;" (text option) (:public :static)
    (let ((out (java-new "Ljava/lang/StringBuilder;" "()V")))
      (let ((len (dex-invoke-interface text "Landroid/text/Spanned;" "length" "()I")))
        (when (dex-if-nez (dex-and-int option (dex-sget :self "TO_HTML_PARAGRAPH_LINES_INDIVIDUAL" "I")))
          (progn
            (let* ((i 0))
              (java-loop ((dex-if-le i len))
                (let ((nl (dex-invoke-static "Landroid/text/TextUtils;" "indexOf"
                            "(Ljava/lang/CharSequence;CII)I" text 10 i len)))
                  (let ((end (if (dex-if-ltz nl) len nl)))
                    (if (dex-if-eq end i)
                      (when (dex-if-gez nl)
                        (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                          (dex-const-string (dex-utf16 60 98 114 62 10))))
                      (progn
                        (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<p dir=\"ltr\">"))
                        (dex-invoke-static :self "withinStyle"
                          "(Ljava/lang/StringBuilder;Landroid/text/Spanned;II)V" out text i end)
                        (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                          (dex-const-string (dex-utf16 60 47 112 62 10)))))
                    (when (dex-if-ltz nl) (return-from break))
                    (setq i (dex-add-int nl 1))))))
            (java-return (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
        (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<p dir=\"ltr\">"))
        (let* ((i-2 0))
          (java-loop ((dex-if-lt i-2 len))
            (let ((nl-2 (dex-invoke-static "Landroid/text/TextUtils;" "indexOf"
                          "(Ljava/lang/CharSequence;CII)I" text 10 i-2 len)))
              (let ((end-2 (if (dex-if-ltz nl-2) len nl-2)))
                (dex-invoke-static :self "withinStyle" "(Ljava/lang/StringBuilder;Landroid/text/Spanned;II)V"
                  out text i-2 end-2)
                (when (dex-if-ltz nl-2) (return-from break))
                (let ((count 0))
                  (java-loop ((and
                                (dex-if-lt end-2 len)
                                (dex-if-eq
                                  (dex-invoke-interface text "Landroid/text/Spanned;" "charAt" "(I)C" end-2)
                                  10)))
                    (setq count (dex-add-int count 1))
                    (setq end-2 (dex-add-int end-2 1)))
                  (if (dex-if-eq count 1)
                    (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                      (dex-const-string (dex-utf16 60 98 114 62 10)))
                    (if (dex-if-eq end-2 len)
                      (progn
                        (let* ((k 2))
                          (java-loop ((dex-if-lt k count) (setq k (dex-add-int k 1)))
                            (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<br>"))))
                        (java-return (dex-invoke-virtual
                                       (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                                         "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                         (dex-const-string (dex-utf16 60 47 112 62 10)))
                                       "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))
                      (progn
                        (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                          (dex-const-string (dex-utf16 60 47 112 62 10)))
                        (let* ((k-2 2))
                          (java-loop ((dex-if-lt k-2 count) (setq k-2 (dex-add-int k-2 1)))
                            (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<br>"))))
                        (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<p dir=\"ltr\">")))))
                  (setq i-2 end-2))))))
        (java-return (dex-invoke-virtual
                       (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                         "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                         (dex-const-string (dex-utf16 60 47 112 62 10))) "Ljava/lang/StringBuilder;"
                       "toString" "()Ljava/lang/String;")))))
  (:method "withinStyle" "(Ljava/lang/StringBuilder;Landroid/text/Spanned;II)V" (out text start end)
      (:private :static)
    :form
    (let ((st 0) (t% 0) (u 0) (f 0) (img 0))
      (block method
        (let* ((i start) (next 0))
          (java-loop ((dex-if-lt i end) (setq i next))
            (setq next (dex-invoke-interface text "Landroid/text/Spanned;" "nextSpanTransition"
                         "(IILjava/lang/Class;)I" i end
                         (dex-const-class "Landroid/text/style/CharacterStyle;")))
            (let ((spans (dex-check-cast "[Landroid/text/style/CharacterStyle;"
                           (dex-invoke-interface text "Landroid/text/Spanned;" "getSpans"
                             "(IILjava/lang/Class;)[Ljava/lang/Object;" i next
                             (dex-const-class "Landroid/text/style/CharacterStyle;")))))
              (let ((closes (java-new "Ljava/util/ArrayList;" "()V")))
                (let ((replaced 0))
                  (java-for-each (s "[Landroid/text/style/CharacterStyle;" spans)
                    (if (java-instance st "Landroid/text/style/StyleSpan;" s)
                      (progn
                        (when (dex-if-nez (dex-and-int
                                            (dex-invoke-virtual st "Landroid/text/style/StyleSpan;" "getStyle"
                                              "()I") (dex-sget "Landroid/graphics/Typeface;" "BOLD" "I")))
                          (progn
                            (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<b>"))
                            (dex-invoke-virtual closes "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                              (dex-const-string "</b>"))))
                        (when (dex-if-nez (dex-and-int
                                            (dex-invoke-virtual st "Landroid/text/style/StyleSpan;" "getStyle"
                                              "()I") (dex-sget "Landroid/graphics/Typeface;" "ITALIC" "I")))
                          (progn
                            (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<i>"))
                            (dex-invoke-virtual closes "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                              (dex-const-string "</i>")))))
                      (if (and
                            (java-instance t% "Landroid/text/style/TypefaceSpan;" s)
                            (dex-if-nez (dex-invoke-virtual (dex-const-string "monospace")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                          (dex-invoke-virtual t% "Landroid/text/style/TypefaceSpan;"
                                            "getFamily" "()Ljava/lang/String;"))))
                        (progn
                          (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                            "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<tt>"))
                          (dex-invoke-virtual closes "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                            (dex-const-string "</tt>")))
                        (if (dex-if-nez (dex-instance-of s "Landroid/text/style/SuperscriptSpan;"))
                          (progn
                            (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<sup>"))
                            (dex-invoke-virtual closes "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                              (dex-const-string "</sup>")))
                          (if (dex-if-nez (dex-instance-of s "Landroid/text/style/SubscriptSpan;"))
                            (progn
                              (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<sub>"))
                              (dex-invoke-virtual closes "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                                (dex-const-string "</sub>")))
                            (if (dex-if-nez (dex-instance-of s "Landroid/text/style/UnderlineSpan;"))
                              (progn
                                (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "<u>"))
                                (dex-invoke-virtual closes "Ljava/util/ArrayList;" "add"
                                  "(Ljava/lang/Object;)Z" (dex-const-string "</u>")))
                              (if (dex-if-nez (dex-instance-of s "Landroid/text/style/StrikethroughSpan;"))
                                (progn
                                  (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                    (dex-const-string "<span style=\"text-decoration:line-through;\">"))
                                  (dex-invoke-virtual closes "Ljava/util/ArrayList;" "add"
                                    "(Ljava/lang/Object;)Z" (dex-const-string "</span>")))
                                (if (java-instance u "Landroid/text/style/URLSpan;" s)
                                  (progn
                                    (dex-invoke-virtual
                                      (dex-invoke-virtual
                                        (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                          (dex-const-string "<a href=\"")) "Ljava/lang/StringBuilder;"
                                        "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                        (dex-invoke-virtual u "Landroid/text/style/URLSpan;" "getURL"
                                          "()Ljava/lang/String;")) "Ljava/lang/StringBuilder;" "append"
                                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "\">"))
                                    (dex-invoke-virtual closes "Ljava/util/ArrayList;" "add"
                                      "(Ljava/lang/Object;)Z" (dex-const-string "</a>")))
                                  (if (java-instance f "Landroid/text/style/ForegroundColorSpan;" s)
                                    (progn
                                      (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                                        "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                        (dex-invoke-static "Ljava/lang/String;" "format"
                                          "(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                                          (dex-const-string "<span style=\"color:#%06X;\">")
                                          (java-array "[Ljava/lang/Object;"
                                            (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                              "(I)Ljava/lang/Integer;"
                                              (dex-and-int
                                                (dex-invoke-virtual f
                                                  "Landroid/text/style/ForegroundColorSpan;"
                                                  "getForegroundColor" "()I") 16777215)))))
                                      (dex-invoke-virtual closes "Ljava/util/ArrayList;" "add"
                                        "(Ljava/lang/Object;)Z" (dex-const-string "</span>")))
                                    (when (java-instance img "Landroid/text/style/ImageSpan;" s)
                                      (progn
                                        (dex-invoke-virtual
                                          (dex-invoke-virtual
                                            (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                              (dex-const-string "<img src=\"")) "Ljava/lang/StringBuilder;"
                                            "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                            (dex-invoke-virtual img "Landroid/text/style/ImageSpan;"
                                              "getSource" "()Ljava/lang/String;")) "Ljava/lang/StringBuilder;"
                                          "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                          (dex-const-string "\">"))
                                        (setq replaced 1))))))))))))
                  (when (not (dex-if-nez replaced))
                    (dex-invoke-static :self "escape" "(Ljava/lang/StringBuilder;Ljava/lang/CharSequence;II)V"
                      out text i next))
                  (let* ((k (dex-sub-int (dex-invoke-virtual closes "Ljava/util/ArrayList;" "size" "()I") 1)))
                    (java-loop ((dex-if-gez k) (setq k (dex-sub-int k 1)))
                      (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                        "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                        (dex-check-cast "Ljava/lang/String;"
                          (dex-invoke-virtual closes "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" k)))))))))))))
  (:method "escapeHtml" "(Ljava/lang/CharSequence;)Ljava/lang/String;" (text) (:public :static)
    (let ((out (java-new "Ljava/lang/StringBuilder;" "()V")))
      (dex-invoke-static :self "escape" "(Ljava/lang/StringBuilder;Ljava/lang/CharSequence;II)V" out text 0
        (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I"))
      (java-return (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
  (:method "escape" "(Ljava/lang/StringBuilder;Ljava/lang/CharSequence;II)V" (out text start end)
      (:private :static)
    (let* ((i start))
      (java-loop ((dex-if-lt i end) (setq i (dex-add-int i 1)))
        (let ((c (dex-invoke-interface text "Ljava/lang/CharSequence;" "charAt" "(I)C" i)))
          (if (dex-if-eq c 60)
            (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&lt;"))
            (if (dex-if-eq c 62)
              (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&gt;"))
              (if (dex-if-eq c 38)
                (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&amp;"))
                (if (and
                      (and
                        (dex-if-nez (dex-invoke-static "Ljava/lang/Character;" "isHighSurrogate" "(C)Z" c))
                        (dex-if-lt (dex-add-int i 1) end))
                      (dex-if-nez (dex-invoke-static "Ljava/lang/Character;" "isLowSurrogate" "(C)Z"
                                    (dex-invoke-interface text "Ljava/lang/CharSequence;" "charAt" "(I)C"
                                      (dex-add-int i 1)))))
                  (dex-invoke-virtual
                    (dex-invoke-virtual
                      (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                        "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&#"))
                      "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
                      (dex-invoke-static "Ljava/lang/Character;" "toCodePoint" "(CC)I" c
                        (dex-invoke-interface text "Ljava/lang/CharSequence;" "charAt" "(I)C"
                          (setq i (dex-add-int i 1))))) "Ljava/lang/StringBuilder;" "append"
                    "(C)Ljava/lang/StringBuilder;" 59)
                  (if (or (dex-if-gt c 126) (dex-if-lt c 32))
                    (dex-invoke-virtual
                      (dex-invoke-virtual
                        (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&#"))
                        "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;" c)
                      "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 59)
                    (if (dex-if-eq c 32)
                      (progn
                        (java-loop ((and
                                      (dex-if-lt (dex-add-int i 1) end)
                                      (dex-if-eq
                                        (dex-invoke-interface text "Ljava/lang/CharSequence;" "charAt" "(I)C"
                                          (dex-add-int i 1)) 32)))
                          (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                            "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&nbsp;"))
                          (setq i (dex-add-int i 1)))
                        (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                          "(C)Ljava/lang/StringBuilder;" 32))
                      (dex-invoke-virtual out "Ljava/lang/StringBuilder;" "append"
                        "(C)Ljava/lang/StringBuilder;" c)))))))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "HEADING_SIZES" "[F"
      (java-array "[F" (dex-const-float #x3FC00000) (dex-const-float #x3FB33333) (dex-const-float #x3FA66666)
        (dex-const-float #x3F99999A) (dex-const-float #x3F8CCCCD) (dex-const-float #x3F800000)))
    (dex-sput-object :self "ATTR" "Ljava/util/regex/Pattern;"
      (dex-invoke-static "Ljava/util/regex/Pattern;" "compile" "(Ljava/lang/String;)Ljava/util/regex/Pattern;"
        (dex-const-string "([A-Za-z_:][-\\w:.]*)\\s*(?:=\\s*(?:\"([^\"]*)\"|'([^']*)'|([^\\s\"'>]+)))?")))
    (dex-sput-object :self "ENTITY" "Ljava/util/regex/Pattern;"
      (dex-invoke-static "Ljava/util/regex/Pattern;" "compile" "(Ljava/lang/String;)Ljava/util/regex/Pattern;"
        (dex-const-string "&(#[0-9]+|#[xX][0-9a-fA-F]+|[A-Za-z]+);")))))
(java-class "Landroid/text/Html$ImageGetter;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface) :source "android/text/Html.java"
    :outer "Landroid/text/Html;")
  (:method "getDrawable" "(Ljava/lang/String;)Landroid/graphics/drawable/Drawable;" (source)
      (:public :abstract)))
(java-class "Landroid/text/Html$TagHandler;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface) :source "android/text/Html.java"
    :outer "Landroid/text/Html;")
  (:method "handleTag" "(ZLjava/lang/String;Landroid/text/Editable;Lorg/xml/sax/XMLReader;)V"
      (opening tag output xml-reader) (:public :abstract)))
(java-class "Landroid/text/Html$Open;"
  (:super "Ljava/lang/Object;" :access (:private :static :final) :source "android/text/Html.java"
    :outer "Landroid/text/Html;")
  (:field "tag" "Ljava/lang/String;" (:final))
  (:field "start" "I" (:final))
  (:field "attrs" "Ljava/util/Map;" (:final))
  (:method "<init>" "(Ljava/lang/String;ILjava/util/Map;)V" (tag start attrs) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "tag" "Ljava/lang/String;" tag)
    (java-set-field "start" "I" start)
    (java-set-field "attrs" "Ljava/util/Map;" attrs)))
(java-class "Landroid/text/InputFilter;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/text/InputFilter.java")
  (:method "filter" "(Ljava/lang/CharSequence;IILandroid/text/Spanned;II)Ljava/lang/CharSequence;"
      (source start end dest dstart dend) (:public :abstract)))
(java-class "Landroid/text/InputFilter$LengthFilter;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/InputFilter;") :access (:public :static)
    :source "android/text/InputFilter.java" :outer "Landroid/text/InputFilter;")
  (:field "max" "I" (:private :final))
  (:method "<init>" "(I)V" (max) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "max" "I" max))
  (:method "getMax" "()I" () (:public) (java-return (java-field "max" "I")))
  (:method "filter" "(Ljava/lang/CharSequence;IILandroid/text/Spanned;II)Ljava/lang/CharSequence;"
      (source start end dest dstart dend) (:public)
    (let ((keep (dex-sub-int (java-field "max" "I")
                  (dex-sub-int (dex-invoke-interface dest "Landroid/text/Spanned;" "length" "()I")
                    (dex-sub-int dend dstart)))))
      (when (dex-if-lez keep) (java-return (dex-const-string "")))
      (when (dex-if-ge keep (dex-sub-int end start)) (java-return 0))
      (setq keep (dex-add-int keep start))
      (when (and
              (dex-if-nez (dex-invoke-static "Ljava/lang/Character;" "isHighSurrogate" "(C)Z"
                            (dex-invoke-interface source "Ljava/lang/CharSequence;" "charAt" "(I)C"
                              (dex-sub-int keep 1))))
              (dex-if-eq (setq keep (dex-sub-int keep 1)) start))
        (java-return (dex-const-string "")))
      (java-return (dex-invoke-interface source "Ljava/lang/CharSequence;" "subSequence"
                     "(II)Ljava/lang/CharSequence;" start keep)))))
(java-class "Landroid/text/InputFilter$AllCaps;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/InputFilter;") :access (:public :static)
    :source "android/text/InputFilter.java" :outer "Landroid/text/InputFilter;")
  (:field "locale" "Ljava/util/Locale;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "locale" "Ljava/util/Locale;" 0))
  (:method "<init>" "(Ljava/util/Locale;)V" (locale) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "locale" "Ljava/util/Locale;" locale))
  (:method "filter" "(Ljava/lang/CharSequence;IILandroid/text/Spanned;II)Ljava/lang/CharSequence;"
      (source start end dest dstart dend) (:public)
    (let ((in (dex-invoke-interface
                (dex-invoke-interface source "Ljava/lang/CharSequence;" "subSequence"
                  "(II)Ljava/lang/CharSequence;" start end) "Ljava/lang/CharSequence;" "toString"
                "()Ljava/lang/String;")))
      (let ((up (dex-invoke-virtual in "Ljava/lang/String;" "toUpperCase"
                  "(Ljava/util/Locale;)Ljava/lang/String;"
                  (if (dex-if-nez (java-field "locale" "Ljava/util/Locale;"))
                    (java-field "locale" "Ljava/util/Locale;")
                    (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;")))))
        (java-return (if (dex-if-nez (dex-invoke-virtual up "Ljava/lang/String;" "equals"
                                       "(Ljava/lang/Object;)Z" in))
                       0
                       up))))))
(java-class "Landroid/text/InputType;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/text/InputType.java")
  (:field "TYPE_MASK_CLASS" "I" (:public :static :final) 15)
  (:field "TYPE_MASK_VARIATION" "I" (:public :static :final) 4080)
  (:field "TYPE_MASK_FLAGS" "I" (:public :static :final) 16773120)
  (:field "TYPE_NULL" "I" (:public :static :final) 0)
  (:field "TYPE_CLASS_TEXT" "I" (:public :static :final) 1)
  (:field "TYPE_TEXT_FLAG_CAP_CHARACTERS" "I" (:public :static :final) 4096)
  (:field "TYPE_TEXT_FLAG_CAP_WORDS" "I" (:public :static :final) 8192)
  (:field "TYPE_TEXT_FLAG_CAP_SENTENCES" "I" (:public :static :final) 16384)
  (:field "TYPE_TEXT_FLAG_AUTO_CORRECT" "I" (:public :static :final) 32768)
  (:field "TYPE_TEXT_FLAG_AUTO_COMPLETE" "I" (:public :static :final) 65536)
  (:field "TYPE_TEXT_FLAG_MULTI_LINE" "I" (:public :static :final) 131072)
  (:field "TYPE_TEXT_FLAG_IME_MULTI_LINE" "I" (:public :static :final) 262144)
  (:field "TYPE_TEXT_FLAG_NO_SUGGESTIONS" "I" (:public :static :final) 524288)
  (:field "TYPE_TEXT_VARIATION_NORMAL" "I" (:public :static :final) 0)
  (:field "TYPE_TEXT_VARIATION_URI" "I" (:public :static :final) 16)
  (:field "TYPE_TEXT_VARIATION_EMAIL_ADDRESS" "I" (:public :static :final) 32)
  (:field "TYPE_TEXT_VARIATION_PASSWORD" "I" (:public :static :final) 128)
  (:field "TYPE_TEXT_VARIATION_VISIBLE_PASSWORD" "I" (:public :static :final) 144)
  (:field "TYPE_TEXT_VARIATION_WEB_PASSWORD" "I" (:public :static :final) 224)
  (:field "TYPE_CLASS_NUMBER" "I" (:public :static :final) 2)
  (:field "TYPE_NUMBER_FLAG_SIGNED" "I" (:public :static :final) 4096)
  (:field "TYPE_NUMBER_FLAG_DECIMAL" "I" (:public :static :final) 8192)
  (:field "TYPE_NUMBER_VARIATION_NORMAL" "I" (:public :static :final) 0)
  (:field "TYPE_NUMBER_VARIATION_PASSWORD" "I" (:public :static :final) 16)
  (:field "TYPE_CLASS_PHONE" "I" (:public :static :final) 3)
  (:field "TYPE_CLASS_DATETIME" "I" (:public :static :final) 4)
  (:field "TYPE_DATETIME_VARIATION_NORMAL" "I" (:public :static :final) 0)
  (:field "TYPE_DATETIME_VARIATION_DATE" "I" (:public :static :final) 16)
  (:field "TYPE_DATETIME_VARIATION_TIME" "I" (:public :static :final) 32))
(java-class "Landroid/text/Layout;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/text/Layout.java")
  (:field "DIR_LEFT_TO_RIGHT" "I" (:public :static :final) 1)
  (:field "DIR_RIGHT_TO_LEFT" "I" (:public :static :final) -1)
  (:field "BREAK_STRATEGY_SIMPLE" "I" (:public :static :final) 0)
  (:field "BREAK_STRATEGY_HIGH_QUALITY" "I" (:public :static :final) 1)
  (:field "BREAK_STRATEGY_BALANCED" "I" (:public :static :final) 2)
  (:field "HYPHENATION_FREQUENCY_NONE" "I" (:public :static :final) 0)
  (:field "HYPHENATION_FREQUENCY_NORMAL" "I" (:public :static :final) 1)
  (:field "HYPHENATION_FREQUENCY_FULL" "I" (:public :static :final) 2)
  (:field "HYPHENATION_FREQUENCY_NORMAL_FAST" "I" (:public :static :final) 3)
  (:field "HYPHENATION_FREQUENCY_FULL_FAST" "I" (:public :static :final) 4)
  (:field "JUSTIFICATION_MODE_NONE" "I" (:public :static :final) 0)
  (:field "JUSTIFICATION_MODE_INTER_WORD" "I" (:public :static :final) 1)
  (:field "JUSTIFICATION_MODE_INTER_CHARACTER" "I" (:public :static :final) 2)
  (:field "DEFAULT_LINESPACING_MULTIPLIER" "F" (:public :static :final) (dex-const-float #x3F800000))
  (:field "DEFAULT_LINESPACING_ADDITION" "F" (:public :static :final) (dex-const-float #x0))
  (:field "INCLUSION_STRATEGY_ANY_OVERLAP" "Landroid/text/Layout$TextInclusionStrategy;"
    (:public :static :final))
  (:field "INCLUSION_STRATEGY_CONTAINS_CENTER" "Landroid/text/Layout$TextInclusionStrategy;"
    (:public :static :final))
  (:field "INCLUSION_STRATEGY_CONTAINS_ALL" "Landroid/text/Layout$TextInclusionStrategy;"
    (:public :static :final))
  (:field "text" "Ljava/lang/CharSequence;" (:private))
  (:field "paint" "Landroid/text/TextPaint;" (:private))
  (:field "width" "I" (:private))
  (:field "alignment" "Landroid/text/Layout$Alignment;" (:private))
  (:field "spacingMult" "F" (:private))
  (:field "spacingAdd" "F" (:private))
  (:field "lineCount" "I")
  (:field "starts" "[I")
  (:field "tops" "[I")
  (:field "ascents" "[I")
  (:field "descents" "[I")
  (:field "ellipsisStarts" "[I")
  (:field "ellipsisCounts" "[I")
  (:field "margins" "[I")
  (:field "lineWidths" "[F")
  (:field "advances" "[F")
  (:field "topPadding" "I")
  (:field "bottomPadding" "I")
  (:field "leftIndents" "[I" (:private))
  (:field "rightIndents" "[I" (:private))
  (:method "<init>" "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FF)V"
      (text paint width align spacing-mult spacing-add) (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "starts" "[I" (dex-new-array "[I" 2))
    (java-set-field "tops" "[I" (dex-new-array "[I" 2))
    (java-set-field "ascents" "[I" (dex-new-array "[I" 1))
    (java-set-field "descents" "[I" (dex-new-array "[I" 1))
    (java-set-field "ellipsisStarts" "[I" (dex-new-array "[I" 1))
    (java-set-field "ellipsisCounts" "[I" (dex-new-array "[I" 1))
    (java-set-field "margins" "[I" (dex-new-array "[I" 1))
    (java-set-field "lineWidths" "[F" (dex-new-array "[F" 1))
    (java-set-field "advances" "[F" (dex-new-array "[F" 0))
    (when (dex-if-ltz width)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Layout: " ("I" width) " < 0"))))
    (java-set-field "text" "Ljava/lang/CharSequence;" text)
    (java-set-field "paint" "Landroid/text/TextPaint;" paint)
    (java-set-field "width" "I" width)
    (java-set-field "alignment" "Landroid/text/Layout$Alignment;"
      (if (dex-if-nez align)
        align
        (dex-sget-object "Landroid/text/Layout$Alignment;" "ALIGN_NORMAL" "Landroid/text/Layout$Alignment;")))
    (java-set-field "spacingMult" "F" spacing-mult)
    (java-set-field "spacingAdd" "F" spacing-add))
  (:method "measuring" "(Landroid/text/TextPaint;Landroid/text/Spanned;IIZ)Landroid/text/TextPaint;"
      (base sp start end draw) (:private :static)
    (let ((wp (java-new "Landroid/text/TextPaint;" "()V")))
      (dex-invoke-virtual wp "Landroid/text/TextPaint;" "set" "(Landroid/text/TextPaint;)V" base)
      (when (dex-if-eqz sp) (java-return wp))
      (java-for-each (s "[Landroid/text/style/MetricAffectingSpan;"
                       (dex-check-cast "[Landroid/text/style/MetricAffectingSpan;"
                         (dex-invoke-static :self "covering"
                           "(Landroid/text/Spanned;IILjava/lang/Class;)[Ljava/lang/Object;" sp start end
                           (dex-const-class "Landroid/text/style/MetricAffectingSpan;"))))
        (dex-invoke-virtual s "Landroid/text/style/MetricAffectingSpan;" "updateMeasureState"
          "(Landroid/text/TextPaint;)V" wp))
      (when (dex-if-nez draw)
        (java-for-each (s-2 "[Landroid/text/style/CharacterStyle;"
                         (dex-check-cast "[Landroid/text/style/CharacterStyle;"
                           (dex-invoke-static :self "covering"
                             "(Landroid/text/Spanned;IILjava/lang/Class;)[Ljava/lang/Object;" sp start end
                             (dex-const-class "Landroid/text/style/CharacterStyle;"))))
          (dex-invoke-virtual s-2 "Landroid/text/style/CharacterStyle;" "updateDrawState"
            "(Landroid/text/TextPaint;)V" wp)))
      (java-return wp)))
  (:method "covering" "(Landroid/text/Spanned;IILjava/lang/Class;)[Ljava/lang/Object;" (sp start end type)
      (:private :static)
    (let ((all (dex-invoke-interface sp "Landroid/text/Spanned;" "getSpans"
                 "(IILjava/lang/Class;)[Ljava/lang/Object;" start end type)))
      (let ((n 0))
        (java-for-each (s "[Ljava/lang/Object;" all)
          (let ((a (dex-invoke-interface sp "Landroid/text/Spanned;" "getSpanStart" "(Ljava/lang/Object;)I" s)))
            (let ((b (dex-invoke-interface sp "Landroid/text/Spanned;" "getSpanEnd" "(Ljava/lang/Object;)I" s)))
              (when (and (and (dex-if-lt a b) (dex-if-lt a end)) (dex-if-gt b start))
                (let* ((%array-3 all)
                       (%index-4 (let* ((%old-5 n) (%new-6 (dex-add-int %old-5 1))) (setq n %new-6) %old-5)))
                  (dex-aput-object %array-3 %index-4 s))))))
        (java-return (if (dex-if-eq n (dex-array-length all))
                       all
                       (dex-invoke-static "Ljava/util/Arrays;" "copyOf"
                         "([Ljava/lang/Object;I)[Ljava/lang/Object;" all n))))))
  (:method "measure" "(Ljava/lang/CharSequence;II)[Landroid/graphics/Paint$FontMetricsInt;" (t% start end)
      (:private)
    :form
    (let ((s 0))
      (block method
        (java-set-field "advances" "[F"
          (dex-new-array "[F" (dex-invoke-interface t% "Ljava/lang/CharSequence;" "length" "()I")))
        (let ((fm (dex-new-array "[Landroid/graphics/Paint$FontMetricsInt;"
                    (dex-add-int (dex-invoke-interface t% "Ljava/lang/CharSequence;" "length" "()I") 1))))
          (let ((sp (if (java-instance s "Landroid/text/Spanned;" t%) s 0)))
            (let ((chars (dex-new-array "[C" (dex-invoke-interface t% "Ljava/lang/CharSequence;" "length"
                                               "()I"))))
              (dex-invoke-static "Landroid/text/TextUtils;" "getChars" "(Ljava/lang/CharSequence;II[CI)V" t% 0
                (dex-invoke-interface t% "Ljava/lang/CharSequence;" "length" "()I") chars 0)
              (let ((base (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                            "Landroid/text/TextPaint;" "getFontMetricsInt"
                            "()Landroid/graphics/Paint$FontMetricsInt;")))
                (let* ((i start))
                  (java-loop ((dex-if-lt i end))
                    (let ((next (if (dex-if-nez sp)
                                  (dex-invoke-interface sp "Landroid/text/Spanned;" "nextSpanTransition"
                                    "(IILjava/lang/Class;)I" i end
                                    (dex-const-class "Landroid/text/style/MetricAffectingSpan;"))
                                  end)))
                      (let ((wp (dex-invoke-static :self "measuring"
                                  "(Landroid/text/TextPaint;Landroid/text/Spanned;IIZ)Landroid/text/TextPaint;"
                                  (java-field "paint" "Landroid/text/TextPaint;") sp i next 0)))
                        (let ((m (dex-invoke-virtual wp "Landroid/text/TextPaint;" "getFontMetricsInt"
                                   "()Landroid/graphics/Paint$FontMetricsInt;")))
                          (let ((rep (if (dex-if-nez sp)
                                       (dex-check-cast "[Landroid/text/style/ReplacementSpan;"
                                         (dex-invoke-static :self "covering"
                                           "(Landroid/text/Spanned;IILjava/lang/Class;)[Ljava/lang/Object;" sp
                                           i next (dex-const-class "Landroid/text/style/ReplacementSpan;")))
                                       (dex-new-array "[Landroid/text/style/ReplacementSpan;" 0))))
                            (if (dex-if-gtz (dex-array-length rep))
                              (let ((rm (java-new "Landroid/graphics/Paint$FontMetricsInt;" "()V")))
                                (dex-invoke-virtual rm "Landroid/graphics/Paint$FontMetricsInt;" "set"
                                  "(Landroid/graphics/Paint$FontMetricsInt;)V" m)
                                (let* ((%array-3 (java-field "advances" "[F")) (%index-4 i))
                                  (dex-aput %array-3 %index-4
                                    (dex-int-to-float (dex-invoke-virtual (dex-aget-object rep 0)
                                                        "Landroid/text/style/ReplacementSpan;" "getSize"
                                                        "(Landroid/graphics/Paint;Ljava/lang/CharSequence;IILandroid/graphics/Paint$FontMetricsInt;)I"
                                                        wp t% i next rm))))
                                (setq m rm))
                              (let* ((p i))
                                (java-loop ((dex-if-lt p next))
                                  (let ((nl p))
                                    (java-loop ((and
                                                  (dex-if-lt nl next)
                                                  (dex-if-ne (dex-aget-char chars nl) 10)))
                                      (setq nl (dex-add-int nl 1)))
                                    (when (dex-if-gt nl p)
                                      (dex-invoke-virtual wp "Landroid/text/TextPaint;" "getTextRunAdvances"
                                        "([CIIIIZ[FI)F" chars p (dex-sub-int nl p) p (dex-sub-int nl p) 0
                                        (java-field "advances" "[F") p))
                                    (setq p (if (dex-if-lt nl next) (dex-add-int nl 1) next))))))
                            (let* ((k i))
                              (java-loop ((dex-if-lt k next) (setq k (dex-add-int k 1)))
                                (let* ((%array-12 fm) (%index-13 k)) (dex-aput-object %array-12 %index-13 m))))
                            (setq i next)))))))
                (let* ((%array-15 fm)
                       (%index-16 (dex-invoke-interface t% "Ljava/lang/CharSequence;" "length" "()I")))
                  (dex-aput-object %array-15 %index-16 base))
                (let* ((k-2 0))
                  (java-loop ((dex-if-lt k-2 (dex-invoke-interface t% "Ljava/lang/CharSequence;" "length"
                                               "()I"))
                              (setq k-2 (dex-add-int k-2 1)))
                    (when (dex-if-eqz (dex-aget-object fm k-2))
                      (let* ((%array-19 fm) (%index-20 k-2)) (dex-aput-object %array-19 %index-20 base)))))
                (java-return fm))))))))
  (:method "ensure" "(I)V" (lines) (:private)
    (when (dex-if-lt (dex-add-int lines 1) (dex-array-length (java-field "starts" "[I"))) (java-return))
    (let ((n (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" (dex-add-int lines 2)
               (dex-mul-int (dex-array-length (java-field "starts" "[I")) 2))))
      (java-set-field "starts" "[I"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "starts" "[I") n))
      (java-set-field "tops" "[I"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "tops" "[I") n))
      (java-set-field "ascents" "[I"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "ascents" "[I") n))
      (java-set-field "descents" "[I"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "descents" "[I") n))
      (java-set-field "ellipsisStarts" "[I"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "ellipsisStarts" "[I") n))
      (java-set-field "ellipsisCounts" "[I"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "ellipsisCounts" "[I") n))
      (java-set-field "margins" "[I"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "margins" "[I") n))
      (java-set-field "lineWidths" "[F"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([FI)[F" (java-field "lineWidths" "[F") n))))
  (:method "generate" "(IIILandroid/text/TextUtils$TruncateAt;IZ[I[I)V"
      (start end max-lines ellipsize ellipsized-width include-pad left-indents right-indents) ()
    :form
    (let ((s 0) (wd 0))
      (block method
        (java-set-field "leftIndents" "[I" left-indents)
        (java-set-field "rightIndents" "[I" right-indents)
        (let ((t% (java-field "text" "Ljava/lang/CharSequence;")))
          (let ((fm (dex-invoke-direct this :self "measure"
                      "(Ljava/lang/CharSequence;II)[Landroid/graphics/Paint$FontMetricsInt;" t% start end)))
            (let ((sp (if (java-instance s "Landroid/text/Spanned;" t%) s 0)))
              (let ((str (dex-invoke-interface t% "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")))
                (let ((break-before (dex-new-array "[Z" (dex-add-int
                                                          (dex-invoke-interface t% "Ljava/lang/CharSequence;"
                                                            "length" "()I") 1))))
                  (let ((lb (dex-invoke-static "Ljava/text/BreakIterator;" "getLineInstance"
                              "(Ljava/util/Locale;)Ljava/text/BreakIterator;"
                              (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                                "Landroid/text/TextPaint;" "getTextLocale" "()Ljava/util/Locale;"))))
                    (dex-invoke-virtual lb "Ljava/text/BreakIterator;" "setText" "(Ljava/lang/String;)V" str)
                    (let* ((b (dex-invoke-virtual lb "Ljava/text/BreakIterator;" "first" "()I")))
                      (java-loop ((dex-if-ne b (dex-sget "Ljava/text/BreakIterator;" "DONE" "I"))
                                  (setq b (dex-invoke-virtual lb "Ljava/text/BreakIterator;" "next" "()I")))
                        (let* ((%array-3 break-before) (%index-4 b)) (dex-aput-boolean %array-3 %index-4 1))))
                    (java-set-field "lineCount" "I" 0)
                    (let ((pos start))
                      (let ((v 0))
                        (when (dex-if-lez max-lines)
                          (setq max-lines (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I")))
                        (block break-5
                          (loop
                            (block continue-6
                              (progn
                                (dex-invoke-direct this :self "ensure" "(I)V" (java-field "lineCount" "I"))
                                (let ((para-start pos))
                                  (java-loop ((and
                                                (dex-if-gt para-start start)
                                                (dex-if-ne
                                                  (dex-invoke-virtual str "Ljava/lang/String;" "charAt" "(I)C"
                                                    (dex-sub-int para-start 1)) 10)))
                                    (setq para-start (dex-sub-int para-start 1)))
                                  (let ((para-end (dex-invoke-virtual str "Ljava/lang/String;" "indexOf"
                                                    "(II)I" 10 pos)))
                                    (when (or (dex-if-ltz para-end) (dex-if-ge para-end end))
                                      (setq para-end end))
                                    (let ((margin 0))
                                      (when (dex-if-nez sp)
                                        (java-for-each (m "[Landroid/text/style/LeadingMarginSpan;"
                                                         (dex-check-cast
                                                           "[Landroid/text/style/LeadingMarginSpan;"
                                                           (dex-invoke-interface sp "Landroid/text/Spanned;"
                                                             "getSpans"
                                                             "(IILjava/lang/Class;)[Ljava/lang/Object;"
                                                             para-start para-end (dex-const-class
                                                                                   "Landroid/text/style/LeadingMarginSpan;"))))
                                          (setq margin (dex-add-int margin (dex-invoke-interface m
                                                                             "Landroid/text/style/LeadingMarginSpan;"
                                                                             "getLeadingMargin" "(Z)I"
                                                                             (b2i (dex-if-eq pos para-start)))))))
                                      (let ((indent (dex-add-int
                                                      (dex-invoke-static :self "indent" "([II)I" left-indents
                                                        (java-field "lineCount" "I"))
                                                      (dex-invoke-static :self "indent" "([II)I" right-indents
                                                        (java-field "lineCount" "I")))))
                                        (let ((avail (dex-int-to-float (dex-invoke-static "Ljava/lang/Math;"
                                                                         "max" "(II)I" 1 (dex-sub-int
                                                                                           (dex-sub-int
                                                                                             (java-field
                                                                                               "width" "I")
                                                                                             margin) indent)))))
                                          (let ((i pos))
                                            (let ((w (dex-int-to-float 0)))
                                              (let ((last-break -1))
                                                (java-loop ((dex-if-lt i para-end))
                                                  (let ((ch (dex-invoke-virtual str "Ljava/lang/String;"
                                                              "charAt" "(I)C" i)))
                                                    (when (and
                                                            (and
                                                              (dex-if-gtz (dex-cmpl-float
                                                                            (dex-add-float w (dex-aget
                                                                                               (java-field
                                                                                                 "advances"
                                                                                                 "[F") i))
                                                                            avail))
                                                              (not (dex-if-nez (dex-invoke-static
                                                                                 "Ljava/lang/Character;"
                                                                                 "isWhitespace" "(C)Z" ch))))
                                                            (dex-if-gt i pos))
                                                      (return-from break))
                                                    (setq w (dex-add-float w (dex-aget
                                                                               (java-field "advances" "[F") i)))
                                                    (setq i (dex-add-int i 1))
                                                    (when (and
                                                            (dex-if-nez (dex-aget-boolean break-before i))
                                                            (dex-if-lt i para-end))
                                                      (setq last-break i))))
                                                (let ((line-end 0))
                                                  (if (dex-if-lt i para-end)
                                                    (setq line-end (if (dex-if-gt last-break pos)
                                                                     last-break
                                                                     (dex-invoke-static "Ljava/lang/Math;"
                                                                       "max" "(II)I" i (dex-add-int pos 1))))
                                                    (setq line-end (if (dex-if-lt para-end end)
                                                                     (dex-add-int para-end 1)
                                                                     para-end)))
                                                  (let ((last (b2i (dex-if-ge line-end end))))
                                                    (let ((ell-start 0))
                                                      (let ((ell-count 0))
                                                        (when (and
                                                                (dex-if-eq (java-field "lineCount" "I")
                                                                  (dex-sub-int max-lines 1))
                                                                (not (dex-if-nez last)))
                                                          (progn
                                                            (when (or
                                                                    (dex-if-eq ellipsize (dex-sget-object
                                                                                           "Landroid/text/TextUtils$TruncateAt;"
                                                                                           "END"
                                                                                           "Landroid/text/TextUtils$TruncateAt;"))
                                                                    (dex-if-eq ellipsize (dex-sget-object
                                                                                           "Landroid/text/TextUtils$TruncateAt;"
                                                                                           "END_SMALL"
                                                                                           "Landroid/text/TextUtils$TruncateAt;")))
                                                              (let ((ell-w (dex-invoke-virtual
                                                                             (java-field "paint"
                                                                               "Landroid/text/TextPaint;")
                                                                             "Landroid/text/TextPaint;"
                                                                             "measureText"
                                                                             "(Ljava/lang/String;)F"
                                                                             (dex-const-string (dex-utf16 8230)))))
                                                                (let ((room (dex-sub-float
                                                                              (if (dex-if-gtz ellipsized-width)
                                                                                (dex-invoke-static
                                                                                  "Ljava/lang/Math;" "min"
                                                                                  "(FF)F"
                                                                                  (dex-int-to-float
                                                                                    ellipsized-width) avail)
                                                                                avail) ell-w)))
                                                                  (let ((visible line-end))
                                                                    (java-loop ((and
                                                                                  (dex-if-gt visible pos)
                                                                                  (or
                                                                                    (dex-if-eq
                                                                                      (dex-invoke-virtual str
                                                                                        "Ljava/lang/String;"
                                                                                        "charAt" "(I)C" (dex-sub-int
                                                                                                          visible
                                                                                                          1))
                                                                                      10)
                                                                                    (dex-if-nez (dex-invoke-static
                                                                                                  "Ljava/lang/Character;"
                                                                                                  "isWhitespace"
                                                                                                  "(C)Z" (dex-invoke-virtual
                                                                                                           str
                                                                                                           "Ljava/lang/String;"
                                                                                                           "charAt"
                                                                                                           "(I)C" (dex-sub-int
                                                                                                                    visible
                                                                                                                    1)))))))
                                                                      (setq visible (dex-sub-int visible 1)))
                                                                    (let ((sum (dex-int-to-float 0)))
                                                                      (let ((k pos))
                                                                        (java-loop ((and
                                                                                      (dex-if-lt k visible)
                                                                                      (dex-if-lez (dex-cmpg-float
                                                                                                    (dex-add-float
                                                                                                      sum (dex-aget
                                                                                                            (java-field
                                                                                                              "advances"
                                                                                                              "[F")
                                                                                                            k))
                                                                                                    room))))
                                                                          (setq sum (dex-add-float sum (dex-aget
                                                                                                         (java-field
                                                                                                           "advances"
                                                                                                           "[F") (let* ((%old-20
                                                                                                                          k)
                                                                                                                        (%new-21 (dex-add-int
                                                                                                                                   %old-20
                                                                                                                                   1)))
                                                                                                                   (setq
                                                                                                                     k
                                                                                                                     %new-21)
                                                                                                                   %old-20)))))
                                                                        (let ((text-end para-end))
                                                                          (when (or
                                                                                  (dex-if-lt k text-end)
                                                                                  (dex-if-lt line-end end))
                                                                            (progn
                                                                              (setq ell-start (dex-sub-int k
                                                                                                pos))
                                                                              (setq ell-count (dex-sub-int
                                                                                                text-end k))
                                                                              (setq line-end text-end))))))))))
                                                            (setq last 1)))
                                                        (let ((m-2 (java-new
                                                                     "Landroid/graphics/Paint$FontMetricsInt;"
                                                                     "()V")))
                                                          (dex-invoke-virtual m-2
                                                            "Landroid/graphics/Paint$FontMetricsInt;" "set"
                                                            "(Landroid/graphics/Paint$FontMetricsInt;)V"
                                                            (dex-aget-object fm (dex-invoke-static
                                                                                  "Ljava/lang/Math;" "min"
                                                                                  "(II)I" pos (dex-invoke-interface
                                                                                                t%
                                                                                                "Ljava/lang/CharSequence;"
                                                                                                "length" "()I"))))
                                                          (let* ((k-2 pos))
                                                            (java-loop ((and
                                                                          (dex-if-lt k-2 line-end)
                                                                          (dex-if-lt k-2 (dex-invoke-interface
                                                                                           t%
                                                                                           "Ljava/lang/CharSequence;"
                                                                                           "length" "()I")))
                                                                        (setq k-2 (dex-add-int k-2 1)))
                                                              (dex-iput m-2
                                                                "Landroid/graphics/Paint$FontMetricsInt;"
                                                                "ascent" "I" (dex-invoke-static
                                                                               "Ljava/lang/Math;" "min"
                                                                               "(II)I"
                                                                               (dex-iget m-2
                                                                                 "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                 "ascent" "I") (dex-iget
                                                                                                 (dex-aget-object
                                                                                                   fm k-2)
                                                                                                 "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                                 "ascent" "I")))
                                                              (dex-iput m-2
                                                                "Landroid/graphics/Paint$FontMetricsInt;"
                                                                "descent" "I" (dex-invoke-static
                                                                                "Ljava/lang/Math;" "max"
                                                                                "(II)I"
                                                                                (dex-iget m-2
                                                                                  "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                  "descent" "I") (dex-iget
                                                                                                   (dex-aget-object
                                                                                                     fm k-2)
                                                                                                   "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                                   "descent"
                                                                                                   "I")))
                                                              (dex-iput m-2
                                                                "Landroid/graphics/Paint$FontMetricsInt;"
                                                                "top" "I" (dex-invoke-static
                                                                            "Ljava/lang/Math;" "min" "(II)I"
                                                                            (dex-iget m-2
                                                                              "Landroid/graphics/Paint$FontMetricsInt;"
                                                                              "top" "I") (dex-iget
                                                                                           (dex-aget-object fm
                                                                                             k-2)
                                                                                           "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                           "top" "I")))
                                                              (dex-iput m-2
                                                                "Landroid/graphics/Paint$FontMetricsInt;"
                                                                "bottom" "I" (dex-invoke-static
                                                                               "Ljava/lang/Math;" "max"
                                                                               "(II)I"
                                                                               (dex-iget m-2
                                                                                 "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                 "bottom" "I") (dex-iget
                                                                                                 (dex-aget-object
                                                                                                   fm k-2)
                                                                                                 "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                                 "bottom" "I")))))
                                                          (when (dex-if-nez sp)
                                                            (java-for-each (h
                                                                             "[Landroid/text/style/LineHeightSpan;"
                                                                             (dex-check-cast
                                                                               "[Landroid/text/style/LineHeightSpan;"
                                                                               (dex-invoke-interface sp
                                                                                 "Landroid/text/Spanned;"
                                                                                 "getSpans"
                                                                                 "(IILjava/lang/Class;)[Ljava/lang/Object;"
                                                                                 pos line-end (dex-const-class
                                                                                                "Landroid/text/style/LineHeightSpan;"))))
                                                              (let ((span-start (dex-invoke-interface sp
                                                                                  "Landroid/text/Spanned;"
                                                                                  "getSpanStart"
                                                                                  "(Ljava/lang/Object;)I" h)))
                                                                (let ((span-top (dex-aget
                                                                                  (java-field "tops" "[I")
                                                                                  (dex-invoke-static
                                                                                    "Ljava/lang/Math;" "max"
                                                                                    "(II)I" 0 (if (dex-if-eqz (java-field
                                                                                                                "lineCount"
                                                                                                                "I"))
                                                                                                0
                                                                                                (dex-invoke-direct
                                                                                                  this
                                                                                                  :self
                                                                                                  "getLineForOffsetIn"
                                                                                                  "(II)I"
                                                                                                  span-start (java-field
                                                                                                               "lineCount"
                                                                                                               "I")))))))
                                                                  (if (java-instance wd
                                                                        "Landroid/text/style/LineHeightSpan$WithDensity;"
                                                                        h)
                                                                    (dex-invoke-interface wd
                                                                      "Landroid/text/style/LineHeightSpan$WithDensity;"
                                                                      "chooseHeight"
                                                                      "(Ljava/lang/CharSequence;IIIILandroid/graphics/Paint$FontMetricsInt;Landroid/text/TextPaint;)V"
                                                                      t% pos line-end span-top v m-2
                                                                      (java-field "paint"
                                                                        "Landroid/text/TextPaint;"))
                                                                    (dex-invoke-interface h
                                                                      "Landroid/text/style/LineHeightSpan;"
                                                                      "chooseHeight"
                                                                      "(Ljava/lang/CharSequence;IIIILandroid/graphics/Paint$FontMetricsInt;)V"
                                                                      t% pos line-end span-top v m-2))))))
                                                          (let ((ascent (dex-iget m-2
                                                                          "Landroid/graphics/Paint$FontMetricsInt;"
                                                                          "ascent" "I")))
                                                            (let ((descent (dex-iget m-2
                                                                             "Landroid/graphics/Paint$FontMetricsInt;"
                                                                             "descent" "I")))
                                                              (when (and
                                                                      (dex-if-nez include-pad)
                                                                      (dex-if-eqz (java-field "lineCount" "I")))
                                                                (progn
                                                                  (java-set-field "topPadding" "I"
                                                                    (dex-sub-int
                                                                      (dex-iget m-2
                                                                        "Landroid/graphics/Paint$FontMetricsInt;"
                                                                        "top" "I") (dex-iget m-2
                                                                                     "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                     "ascent" "I")))
                                                                  (setq ascent (dex-iget m-2
                                                                                 "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                 "top" "I"))))
                                                              (when (and
                                                                      (dex-if-nez include-pad)
                                                                      (dex-if-nez last))
                                                                (progn
                                                                  (java-set-field "bottomPadding" "I"
                                                                    (dex-sub-int
                                                                      (dex-iget m-2
                                                                        "Landroid/graphics/Paint$FontMetricsInt;"
                                                                        "bottom" "I") (dex-iget m-2
                                                                                        "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                        "descent" "I")))
                                                                  (setq descent (dex-iget m-2
                                                                                  "Landroid/graphics/Paint$FontMetricsInt;"
                                                                                  "bottom" "I"))))
                                                              (let ((extra (if (dex-if-nez last)
                                                                             0
                                                                             (dex-invoke-static
                                                                               "Ljava/lang/Math;" "round"
                                                                               "(F)I" (dex-add-float
                                                                                        (dex-mul-float
                                                                                          (dex-int-to-float (dex-sub-int
                                                                                                              descent
                                                                                                              ascent))
                                                                                          (dex-sub-float
                                                                                            (java-field
                                                                                              "spacingMult"
                                                                                              "F") (dex-int-to-float
                                                                                                     1))) (java-field
                                                                                                            "spacingAdd"
                                                                                                            "F"))))))
                                                                (let* ((%array-27 (java-field "starts" "[I"))
                                                                       (%index-28 (java-field "lineCount" "I")))
                                                                  (dex-aput %array-27 %index-28 pos))
                                                                (let* ((%array-29 (java-field "tops" "[I"))
                                                                       (%index-30 (java-field "lineCount" "I")))
                                                                  (dex-aput %array-29 %index-30 v))
                                                                (let* ((%array-31 (java-field "ascents" "[I"))
                                                                       (%index-32 (java-field "lineCount" "I")))
                                                                  (dex-aput %array-31 %index-32 ascent))
                                                                (let* ((%array-33 (java-field "descents" "[I"))
                                                                       (%index-34 (java-field "lineCount" "I")))
                                                                  (dex-aput %array-33 %index-34
                                                                    (dex-add-int descent extra)))
                                                                (let* ((%array-35 (java-field "ellipsisStarts"
                                                                                    "[I"))
                                                                       (%index-36 (java-field "lineCount" "I")))
                                                                  (dex-aput %array-35 %index-36 ell-start))
                                                                (let* ((%array-37 (java-field "ellipsisCounts"
                                                                                    "[I"))
                                                                       (%index-38 (java-field "lineCount" "I")))
                                                                  (dex-aput %array-37 %index-38 ell-count))
                                                                (let* ((%array-39 (java-field "margins" "[I"))
                                                                       (%index-40 (java-field "lineCount" "I")))
                                                                  (dex-aput %array-39 %index-40 margin))
                                                                (let ((lw (dex-int-to-float 0)))
                                                                  (let ((visible-end (if (dex-if-gtz ell-count)
                                                                                       (dex-add-int pos
                                                                                         ell-start)
                                                                                       line-end)))
                                                                    (let ((trim visible-end))
                                                                      (java-loop ((and
                                                                                    (dex-if-gt trim pos)
                                                                                    (or
                                                                                      (dex-if-eq
                                                                                        (dex-invoke-virtual
                                                                                          str
                                                                                          "Ljava/lang/String;"
                                                                                          "charAt" "(I)C" (dex-sub-int
                                                                                                            trim
                                                                                                            1))
                                                                                        10)
                                                                                      (dex-if-nez (dex-invoke-static
                                                                                                    "Ljava/lang/Character;"
                                                                                                    "isWhitespace"
                                                                                                    "(C)Z" (dex-invoke-virtual
                                                                                                             str
                                                                                                             "Ljava/lang/String;"
                                                                                                             "charAt"
                                                                                                             "(I)C" (dex-sub-int
                                                                                                                      trim
                                                                                                                      1)))))))
                                                                        (setq trim (dex-sub-int trim 1)))
                                                                      (let* ((k-3 pos))
                                                                        (java-loop ((dex-if-lt k-3 trim)
                                                                                    (setq k-3 (dex-add-int k-3
                                                                                                1)))
                                                                          (setq lw (dex-add-float lw (dex-aget
                                                                                                       (java-field
                                                                                                         "advances"
                                                                                                         "[F")
                                                                                                       k-3)))))
                                                                      (when (dex-if-gtz ell-count)
                                                                        (setq lw (dex-add-float lw (dex-invoke-virtual
                                                                                                     (java-field
                                                                                                       "paint"
                                                                                                       "Landroid/text/TextPaint;")
                                                                                                     "Landroid/text/TextPaint;"
                                                                                                     "measureText"
                                                                                                     "(Ljava/lang/String;)F"
                                                                                                     (dex-const-string (dex-utf16
                                                                                                                         8230))))))
                                                                      (let* ((%array-47 (java-field
                                                                                          "lineWidths" "[F"))
                                                                             (%index-48 (java-field
                                                                                          "lineCount" "I")))
                                                                        (dex-aput %array-47 %index-48 lw))
                                                                      (setq v (dex-add-int v (dex-sub-int
                                                                                               (dex-add-int
                                                                                                 descent extra)
                                                                                               ascent)))
                                                                      (java-set-field "lineCount" "I"
                                                                        (dex-add-int
                                                                          (java-field "lineCount" "I") 1))
                                                                      (setq pos line-end)
                                                                      (when (dex-if-nez last)
                                                                        (return-from break-5)))))))))))))))))))))))
                            (unless (or
                                      (dex-if-lt pos end)
                                      (and
                                        (and
                                          (and (dex-if-eq pos end) (dex-if-gt end start))
                                          (dex-if-eq
                                            (dex-invoke-virtual str "Ljava/lang/String;" "charAt" "(I)C"
                                              (dex-sub-int end 1)) 10))
                                        (dex-if-lt (java-field "lineCount" "I") max-lines)))
                              (return-from break-5))))
                        (dex-invoke-direct this :self "ensure" "(I)V" (java-field "lineCount" "I"))
                        (let* ((%array-50 (java-field "starts" "[I"))
                               (%index-51 (java-field "lineCount" "I")))
                          (dex-aput %array-50 %index-51 pos))
                        (let* ((%array-52 (java-field "tops" "[I")) (%index-53 (java-field "lineCount" "I")))
                          (dex-aput %array-52 %index-53 v)))))))))))))
  (:method "getLineForOffsetIn" "(II)I" (offset count) (:private)
    (let ((line 0))
      (java-loop ((and
                    (dex-if-lt (dex-add-int line 1) count)
                    (dex-if-le (dex-aget (java-field "starts" "[I") (dex-add-int line 1)) offset)))
        (setq line (dex-add-int line 1)))
      (java-return line)))
  (:method "indent" "([II)I" (indents line) (:private :static)
    (when (or (dex-if-eqz indents) (dex-if-eqz (dex-array-length indents))) (java-return 0))
    (java-return (dex-aget indents (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" line
                                     (dex-sub-int (dex-array-length indents) 1)))))
  (:method "getText" "()Ljava/lang/CharSequence;" () (:public :final)
    (java-return (java-field "text" "Ljava/lang/CharSequence;")))
  (:method "getPaint" "()Landroid/text/TextPaint;" () (:public :final)
    (java-return (java-field "paint" "Landroid/text/TextPaint;")))
  (:method "getWidth" "()I" () (:public :final) (java-return (java-field "width" "I")))
  (:method "getEllipsizedWidth" "()I" () (:public) (java-return (java-field "width" "I")))
  (:method "increaseWidthTo" "(I)V" (wid) (:public :final)
    (java-set-field "width" "I"
      (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" (java-field "width" "I") wid)))
  (:method "getHeight" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getLineTop" "(I)I"
                   (dex-invoke-virtual this :self "getLineCount" "()I"))))
  (:method "getHeight" "(Z)I" (cap) (:public) (java-return (dex-invoke-virtual this :self "getHeight" "()I")))
  (:method "getAlignment" "()Landroid/text/Layout$Alignment;" () (:public :final)
    (java-return (java-field "alignment" "Landroid/text/Layout$Alignment;")))
  (:method "getSpacingMultiplier" "()F" () (:public :final) (java-return (java-field "spacingMult" "F")))
  (:method "getSpacingAdd" "()F" () (:public :final) (java-return (java-field "spacingAdd" "F")))
  (:method "getLineSpacingMultiplier" "()F" () (:public :final) (java-return (java-field "spacingMult" "F")))
  (:method "getLineSpacingAmount" "()F" () (:public :final) (java-return (java-field "spacingAdd" "F")))
  (:method "getLineCount" "()I" () (:public) (java-return (java-field "lineCount" "I")))
  (:method "getLineTop" "(I)I" (line) (:public)
    (java-return (dex-aget (java-field "tops" "[I")
                   (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                     (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" line (java-field "lineCount" "I"))))))
  (:method "getLineDescent" "(I)I" (line) (:public)
    (java-return (dex-aget (java-field "descents" "[I") line)))
  (:method "getLineAscent" "(I)I" (line) (:public) (java-return (dex-aget (java-field "ascents" "[I") line)))
  (:method "getLineStart" "(I)I" (line) (:public)
    (java-return (dex-aget (java-field "starts" "[I")
                   (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                     (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" line (java-field "lineCount" "I"))))))
  (:method "getLineEnd" "(I)I" (line) (:public :final)
    (java-return (dex-invoke-virtual this :self "getLineStart" "(I)I" (dex-add-int line 1))))
  (:method "getLineVisibleEnd" "(I)I" (line) (:public)
    (let ((end (dex-invoke-virtual this :self "getLineEnd" "(I)I" line)))
      (let ((start (dex-invoke-virtual this :self "getLineStart" "(I)I" line)))
        (when (dex-if-gtz (dex-aget (java-field "ellipsisCounts" "[I") line))
          (java-return (dex-add-int start (dex-aget (java-field "ellipsisStarts" "[I") line))))
        (java-loop ((and
                      (dex-if-gt end start)
                      (or
                        (dex-if-eq
                          (dex-invoke-interface (java-field "text" "Ljava/lang/CharSequence;")
                            "Ljava/lang/CharSequence;" "charAt" "(I)C" (dex-sub-int end 1)) 10)
                        (dex-if-nez (dex-invoke-static "Ljava/lang/Character;" "isWhitespace" "(C)Z"
                                      (dex-invoke-interface (java-field "text" "Ljava/lang/CharSequence;")
                                        "Ljava/lang/CharSequence;" "charAt" "(I)C" (dex-sub-int end 1)))))))
          (setq end (dex-sub-int end 1)))
        (java-return end))))
  (:method "getLineBottom" "(I)I" (line) (:public :final)
    (java-return (dex-invoke-virtual this :self "getLineTop" "(I)I" (dex-add-int line 1))))
  (:method "getLineBottom" "(IZ)I" (line include-line-spacing) (:public :final)
    (java-return (dex-invoke-virtual this :self "getLineBottom" "(I)I" line)))
  (:method "getLineBaseline" "(I)I" (line) (:public :final)
    (java-return (dex-sub-int (dex-invoke-virtual this :self "getLineTop" "(I)I" (dex-add-int line 1))
                   (dex-invoke-virtual this :self "getLineDescent" "(I)I" line))))
  (:method "getLineBounds" "(ILandroid/graphics/Rect;)I" (line bounds) (:public)
    (when (dex-if-nez bounds)
      (dex-invoke-virtual bounds "Landroid/graphics/Rect;" "set" "(IIII)V" 0
        (dex-invoke-virtual this :self "getLineTop" "(I)I" line) (java-field "width" "I")
        (dex-invoke-virtual this :self "getLineTop" "(I)I" (dex-add-int line 1))))
    (java-return (dex-invoke-virtual this :self "getLineBaseline" "(I)I" line)))
  (:method "getTopPadding" "()I" () (:public) (java-return (java-field "topPadding" "I")))
  (:method "getBottomPadding" "()I" () (:public) (java-return (java-field "bottomPadding" "I")))
  (:method "getEllipsisStart" "(I)I" (line) (:public)
    (java-return (dex-aget (java-field "ellipsisStarts" "[I") line)))
  (:method "getEllipsisCount" "(I)I" (line) (:public)
    (java-return (dex-aget (java-field "ellipsisCounts" "[I") line)))
  (:method "getParagraphDirection" "(I)I" (line) (:public)
    (java-return (dex-sget :self "DIR_LEFT_TO_RIGHT" "I")))
  (:method "getParagraphAlignment" "(I)Landroid/text/Layout$Alignment;" (line) (:public :final)
    (java-return (java-field "alignment" "Landroid/text/Layout$Alignment;")))
  (:method "getParagraphLeft" "(I)I" (line) (:public :final) (java-return 0))
  (:method "getParagraphRight" "(I)I" (line) (:public :final) (java-return (java-field "width" "I")))
  (:method "getLineContainsTab" "(I)Z" (line) (:public) (java-return 0))
  (:method "isRtlCharAt" "(I)Z" (offset) (:public) (java-return 0))
  (:method "isLevelBoundary" "(I)Z" (offset) (:public) (java-return 0))
  (:method "isFallbackLineSpacingEnabled" "()Z" () (:public) (java-return 0))
  (:method "getLineMax" "(I)F" (line) (:public) (java-return (dex-aget (java-field "lineWidths" "[F") line)))
  (:method "getLineWidth" "(I)F" (line) (:public)
    (java-return (dex-aget (java-field "lineWidths" "[F") line)))
  (:method "getIndentAdjust" "(ILandroid/text/Layout$Alignment;)I" (line alignment) (:public) (java-return 0))
  (:method "getLineLeft" "(I)F" (line) (:public)
    (let ((left (dex-add-int (dex-invoke-static :self "indent" "([II)I" (java-field "leftIndents" "[I") line)
                  (dex-aget (java-field "margins" "[I") line))))
      (let ((right (dex-invoke-static :self "indent" "([II)I" (java-field "rightIndents" "[I") line)))
        (let ((lw (dex-aget (java-field "lineWidths" "[F") line)))
          (block break-1
            (let ((%switch-2 (dex-invoke-virtual (java-field "alignment" "Landroid/text/Layout$Alignment;")
                               "Landroid/text/Layout$Alignment;" "ordinal" "()I")))
              (tagbody
                (dex-sparse-switch %switch-2 ((1) case-3) ((4) case-4) ((2) case-5) (:default case-6))
                case-3
                case-4
                (java-return (dex-sub-float (dex-int-to-float (dex-sub-int (java-field "width" "I") right)) lw))
                case-5
                (java-return (dex-add-float (dex-int-to-float left)
                               (dex-div-float
                                 (dex-sub-float
                                   (dex-int-to-float (dex-sub-int (dex-sub-int (java-field "width" "I") left)
                                                       right)) lw) (dex-const-float #x40000000))))
                case-6
                (java-return (dex-int-to-float left)))))))))
  (:method "getLineRight" "(I)F" (line) (:public)
    (java-return (dex-add-float (dex-invoke-virtual this :self "getLineLeft" "(I)F" line)
                   (dex-aget (java-field "lineWidths" "[F") line))))
  (:method "getLineForOffset" "(I)I" (offset) (:public)
    (let ((low 0))
      (let ((high (dex-sub-int (java-field "lineCount" "I") 1)))
        (java-loop ((dex-if-lt low high))
          (let ((mid (dex-ushr-int (dex-add-int (dex-add-int low high) 1) 1)))
            (if (dex-if-le (dex-aget (java-field "starts" "[I") mid) offset)
              (setq low mid)
              (setq high (dex-sub-int mid 1)))))
        (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0 low)))))
  (:method "getLineForVertical" "(I)I" (vertical) (:public)
    (let ((low 0))
      (let ((high (dex-sub-int (java-field "lineCount" "I") 1)))
        (java-loop ((dex-if-lt low high))
          (let ((mid (dex-ushr-int (dex-add-int (dex-add-int low high) 1) 1)))
            (if (dex-if-le (dex-aget (java-field "tops" "[I") mid) vertical)
              (setq low mid)
              (setq high (dex-sub-int mid 1)))))
        (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0 low)))))
  (:method "getPrimaryHorizontal" "(I)F" (offset) (:public)
    (let ((line (dex-invoke-virtual this :self "getLineForOffset" "(I)I" offset)))
      (let ((x (dex-invoke-virtual this :self "getLineLeft" "(I)F" line)))
        (let ((end (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" offset
                     (dex-add-int (dex-invoke-virtual this :self "getLineVisibleEnd" "(I)I" line)
                       (if (dex-if-gtz (dex-aget (java-field "ellipsisCounts" "[I") line)) 0 1)))))
          (let* ((k (dex-invoke-virtual this :self "getLineStart" "(I)I" line)))
            (java-loop ((and
                          (and (dex-if-lt k end) (dex-if-lt k offset))
                          (dex-if-lt k (dex-array-length (java-field "advances" "[F"))))
                        (setq k (dex-add-int k 1)))
              (setq x (dex-add-float x (dex-aget (java-field "advances" "[F") k)))))
          (java-return x)))))
  (:method "getPrimaryHorizontal" "(IZ)F" (offset clamped) (:public)
    (java-return (dex-invoke-virtual this :self "getPrimaryHorizontal" "(I)F" offset)))
  (:method "getSecondaryHorizontal" "(I)F" (offset) (:public)
    (java-return (dex-invoke-virtual this :self "getPrimaryHorizontal" "(I)F" offset)))
  (:method "getSecondaryHorizontal" "(IZ)F" (offset clamped) (:public)
    (java-return (dex-invoke-virtual this :self "getPrimaryHorizontal" "(I)F" offset)))
  (:method "getOffsetForHorizontal" "(IF)I" (line horiz) (:public)
    (let ((start (dex-invoke-virtual this :self "getLineStart" "(I)I" line)))
      (let ((end (dex-invoke-virtual this :self "getLineVisibleEnd" "(I)I" line)))
        (let ((x (dex-invoke-virtual this :self "getLineLeft" "(I)F" line)))
          (let* ((k start))
            (java-loop ((dex-if-lt k end) (setq k (dex-add-int k 1)))
              (let ((a (dex-aget (java-field "advances" "[F") k)))
                (when (dex-if-ltz (dex-cmpg-float horiz (dex-add-float x (dex-div-float a (dex-int-to-float 2)))))
                  (java-return k))
                (setq x (dex-add-float x a)))))
          (java-return end)))))
  (:method "getOffsetForHorizontal" "(IFZ)I" (line horiz primary) (:public)
    (java-return (dex-invoke-virtual this :self "getOffsetForHorizontal" "(IF)I" line horiz)))
  (:method "getOffsetToLeftOf" "(I)I" (offset) (:public)
    (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0 (dex-sub-int offset 1))))
  (:method "getOffsetToRightOf" "(I)I" (offset) (:public)
    (java-return (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                   (dex-invoke-interface (java-field "text" "Ljava/lang/CharSequence;")
                     "Ljava/lang/CharSequence;" "length" "()I") (dex-add-int offset 1))))
  (:method "getDesiredWidth" "(Ljava/lang/CharSequence;Landroid/text/TextPaint;)F" (source paint)
      (:public :static)
    (java-return (dex-invoke-static :self "getDesiredWidth"
                   "(Ljava/lang/CharSequence;IILandroid/text/TextPaint;)F" source 0
                   (dex-invoke-interface source "Ljava/lang/CharSequence;" "length" "()I") paint)))
  (:method "getDesiredWidth" "(Ljava/lang/CharSequence;IILandroid/text/TextPaint;)F" (source start end paint)
      (:public :static)
    (let ((max (dex-int-to-float 0)))
      (let ((l (java-new "Landroid/text/StaticLayout;"
                 "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFZ)V"
                 (dex-invoke-interface source "Ljava/lang/CharSequence;" "subSequence"
                   "(II)Ljava/lang/CharSequence;" start end) paint
                 (dex-div-int (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I") 4)
                 (dex-sget-object "Landroid/text/Layout$Alignment;" "ALIGN_NORMAL"
                   "Landroid/text/Layout$Alignment;") (dex-int-to-float 1) (dex-int-to-float 0) 0)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-invoke-virtual l "Landroid/text/StaticLayout;" "getLineCount" "()I"))
                      (setq i (dex-add-int i 1)))
            (setq max (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" max
                        (dex-invoke-virtual l "Landroid/text/StaticLayout;" "getLineWidth" "(I)F" i)))))
        (java-return max))))
  (:method "getDesiredWidth"
      "(Ljava/lang/CharSequence;IILandroid/text/TextPaint;Landroid/text/TextDirectionHeuristic;)F"
      (source start end paint text-dir) (:public :static)
    (java-return (dex-invoke-static :self "getDesiredWidth"
                   "(Ljava/lang/CharSequence;IILandroid/text/TextPaint;)F" source start end paint)))
  (:method "getRangeForRect"
      "(Landroid/graphics/RectF;Landroid/text/SegmentFinder;Landroid/text/Layout$TextInclusionStrategy;)[I"
      (area segment-finder inclusion-strategy) (:public)
    (let ((first (dex-invoke-virtual this :self "getLineForVertical" "(I)I"
                   (dex-float-to-int (dex-iget area "Landroid/graphics/RectF;" "top" "F")))))
      (let ((last (dex-invoke-virtual this :self "getLineForVertical" "(I)I"
                    (dex-float-to-int (dex-iget area "Landroid/graphics/RectF;" "bottom" "F")))))
        (let ((start -1))
          (let ((end -1))
            (let* ((line first))
              (java-loop ((dex-if-le line last) (setq line (dex-add-int line 1)))
                (let ((a (dex-invoke-virtual this :self "getOffsetForHorizontal" "(IF)I" line
                           (dex-iget area "Landroid/graphics/RectF;" "left" "F"))))
                  (let ((b (dex-invoke-virtual this :self "getOffsetForHorizontal" "(IF)I" line
                             (dex-iget area "Landroid/graphics/RectF;" "right" "F"))))
                    (when (dex-if-lt a b) (progn (when (dex-if-ltz start) (setq start a)) (setq end b)))))))
            (java-return (if (dex-if-ltz start) 0 (java-array "[I" start end))))))))
  (:method "getSelectionPath" "(IILandroid/graphics/Path;)V" (start end dest) (:public)
    (dex-invoke-virtual dest "Landroid/graphics/Path;" "reset" "()V")
    (when (dex-if-eq start end) (java-return))
    (when (dex-if-lt end start) (let ((t% end)) (setq end start) (setq start t%)))
    (let ((first (dex-invoke-virtual this :self "getLineForOffset" "(I)I" start)))
      (let ((last (dex-invoke-virtual this :self "getLineForOffset" "(I)I" end)))
        (let* ((line first))
          (java-loop ((dex-if-le line last) (setq line (dex-add-int line 1)))
            (let ((l (if (dex-if-eq line first)
                       (dex-invoke-virtual this :self "getPrimaryHorizontal" "(I)F" start)
                       (dex-invoke-virtual this :self "getLineLeft" "(I)F" line))))
              (let ((r (if (dex-if-eq line last)
                         (dex-invoke-virtual this :self "getPrimaryHorizontal" "(I)F" end)
                         (dex-invoke-virtual this :self "getLineRight" "(I)F" line))))
                (dex-invoke-virtual dest "Landroid/graphics/Path;" "addRect"
                  "(FFFFLandroid/graphics/Path$Direction;)V" l
                  (dex-int-to-float (dex-invoke-virtual this :self "getLineTop" "(I)I" line))
                  (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" l r)
                  (dex-int-to-float (dex-invoke-virtual this :self "getLineBottom" "(I)I" line))
                  (dex-sget-object "Landroid/graphics/Path$Direction;" "CW"
                    "Landroid/graphics/Path$Direction;")))))))))
  (:method "getCursorPath" "(ILandroid/graphics/Path;Ljava/lang/CharSequence;)V" (point dest editing-buffer)
      (:public)
    (dex-invoke-virtual dest "Landroid/graphics/Path;" "reset" "()V")
    (let ((line (dex-invoke-virtual this :self "getLineForOffset" "(I)I" point)))
      (let ((x (dex-sub-float (dex-invoke-virtual this :self "getPrimaryHorizontal" "(I)F" point)
                 (dex-const-float #x3F000000))))
        (dex-invoke-virtual dest "Landroid/graphics/Path;" "moveTo" "(FF)V" x
          (dex-int-to-float (dex-invoke-virtual this :self "getLineTop" "(I)I" line)))
        (dex-invoke-virtual dest "Landroid/graphics/Path;" "lineTo" "(FF)V" x
          (dex-int-to-float (dex-invoke-virtual this :self "getLineBottom" "(I)I" line))))))
  (:method "draw" "(Landroid/graphics/Canvas;)V" (canvas) (:public)
    (dex-invoke-virtual this :self "draw"
      "(Landroid/graphics/Canvas;Landroid/graphics/Path;Landroid/graphics/Paint;I)V" canvas 0 0 0))
  (:method "draw" "(Landroid/graphics/Canvas;Landroid/graphics/Path;Landroid/graphics/Paint;I)V"
      (c highlight highlight-paint cursor-offset-vertical) (:public)
    :form
    (let ((s 0))
      (block method
        (when (and (dex-if-nez highlight) (dex-if-nez highlight-paint))
          (progn
            (dex-invoke-virtual c "Landroid/graphics/Canvas;" "translate" "(FF)V" (dex-int-to-float 0)
              (dex-int-to-float cursor-offset-vertical))
            (dex-invoke-virtual c "Landroid/graphics/Canvas;" "drawPath"
              "(Landroid/graphics/Path;Landroid/graphics/Paint;)V" highlight highlight-paint)
            (dex-invoke-virtual c "Landroid/graphics/Canvas;" "translate" "(FF)V" (dex-int-to-float 0)
              (dex-int-to-float (dex-neg-int cursor-offset-vertical)))))
        (let ((sp (if (java-instance s "Landroid/text/Spanned;" (java-field "text" "Ljava/lang/CharSequence;"))
                    s
                    0)))
          (let* ((line 0))
            (java-loop ((dex-if-lt line (java-field "lineCount" "I")) (setq line (dex-add-int line 1)))
              (let ((start (dex-invoke-virtual this :self "getLineStart" "(I)I" line)))
                (let ((end (dex-invoke-virtual this :self "getLineVisibleEnd" "(I)I" line)))
                  (let ((top (dex-invoke-virtual this :self "getLineTop" "(I)I" line)))
                    (let ((bottom (dex-invoke-virtual this :self "getLineBottom" "(I)I" line)))
                      (let ((baseline (dex-invoke-virtual this :self "getLineBaseline" "(I)I" line)))
                        (let ((x (dex-invoke-virtual this :self "getLineLeft" "(I)F" line)))
                          (let ((last-paint (java-field "paint" "Landroid/text/TextPaint;")))
                            (let* ((i start))
                              (java-loop ((dex-if-lt i end))
                                (let ((next (if (dex-if-nez sp)
                                              (dex-invoke-interface sp "Landroid/text/Spanned;"
                                                "nextSpanTransition" "(IILjava/lang/Class;)I" i end
                                                (dex-const-class "Landroid/text/style/CharacterStyle;"))
                                              end)))
                                  (let ((wp (dex-invoke-static :self "measuring"
                                              "(Landroid/text/TextPaint;Landroid/text/Spanned;IIZ)Landroid/text/TextPaint;"
                                              (java-field "paint" "Landroid/text/TextPaint;") sp i next 1)))
                                    (setq last-paint wp)
                                    (let ((w (dex-int-to-float 0)))
                                      (let* ((k i))
                                        (java-loop ((dex-if-lt k next) (setq k (dex-add-int k 1)))
                                          (setq w (dex-add-float w (dex-aget (java-field "advances" "[F") k)))))
                                      (when (dex-if-nez (dex-iget wp "Landroid/text/TextPaint;" "bgColor" "I"))
                                        (let ((bg (java-new "Landroid/graphics/Paint;" "()V")))
                                          (dex-invoke-virtual bg "Landroid/graphics/Paint;" "setColor" "(I)V"
                                            (dex-iget wp "Landroid/text/TextPaint;" "bgColor" "I"))
                                          (dex-invoke-virtual c "Landroid/graphics/Canvas;" "drawRect"
                                            "(FFFFLandroid/graphics/Paint;)V" x (dex-int-to-float top)
                                            (dex-add-float x w) (dex-int-to-float bottom) bg)))
                                      (let ((rep (if (dex-if-nez sp)
                                                   (dex-check-cast "[Landroid/text/style/ReplacementSpan;"
                                                     (dex-invoke-static :self "covering"
                                                       "(Landroid/text/Spanned;IILjava/lang/Class;)[Ljava/lang/Object;"
                                                       sp i next (dex-const-class
                                                                   "Landroid/text/style/ReplacementSpan;")))
                                                   (dex-new-array "[Landroid/text/style/ReplacementSpan;" 0))))
                                        (if (dex-if-gtz (dex-array-length rep))
                                          (dex-invoke-virtual (dex-aget-object rep 0)
                                            "Landroid/text/style/ReplacementSpan;" "draw"
                                            "(Landroid/graphics/Canvas;Ljava/lang/CharSequence;IIFIIILandroid/graphics/Paint;)V"
                                            c (java-field "text" "Ljava/lang/CharSequence;") i next x top
                                            baseline bottom wp)
                                          (dex-invoke-virtual c "Landroid/graphics/Canvas;" "drawTextRun"
                                            "(Ljava/lang/CharSequence;IIIIFFZLandroid/graphics/Paint;)V"
                                            (java-field "text" "Ljava/lang/CharSequence;") i next i next x
                                            (dex-int-to-float (dex-add-int baseline (dex-iget wp
                                                                                      "Landroid/text/TextPaint;"
                                                                                      "baselineShift" "I"))) 0
                                            wp))
                                        (setq x (dex-add-float x w))
                                        (setq i next)))))))
                            (when (dex-if-gtz (dex-aget (java-field "ellipsisCounts" "[I") line))
                              (dex-invoke-virtual c "Landroid/graphics/Canvas;" "drawText"
                                "(Ljava/lang/String;FFLandroid/graphics/Paint;)V"
                                (dex-const-string (dex-utf16 8230)) x (dex-int-to-float baseline) last-paint)))))))))))))))
  (:method "drawText" "(Landroid/graphics/Canvas;)V" (canvas) (:public)
    (dex-invoke-virtual this :self "draw" "(Landroid/graphics/Canvas;)V" canvas))
  (:method "drawBackground" "(Landroid/graphics/Canvas;)V" (canvas) (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INCLUSION_STRATEGY_ANY_OVERLAP" "Landroid/text/Layout$TextInclusionStrategy;"
      (dex-invoke-custom "Landroid/text/Layout$TextInclusionStrategy;" "isSegmentInside"
        "(Landroid/graphics/RectF;Landroid/graphics/RectF;)Z"
        (:invoke-static "Landroid/graphics/RectF;" "intersects"
          "(Landroid/graphics/RectF;Landroid/graphics/RectF;)Z")))
    (dex-sput-object :self "INCLUSION_STRATEGY_CONTAINS_CENTER" "Landroid/text/Layout$TextInclusionStrategy;"
      (dex-invoke-custom "Landroid/text/Layout$TextInclusionStrategy;" "isSegmentInside"
        "(Landroid/graphics/RectF;Landroid/graphics/RectF;)Z"
        (:invoke-static :self "lambda$static$0" "(Landroid/graphics/RectF;Landroid/graphics/RectF;)Z")))
    (dex-sput-object :self "INCLUSION_STRATEGY_CONTAINS_ALL" "Landroid/text/Layout$TextInclusionStrategy;"
      (dex-invoke-custom "Landroid/text/Layout$TextInclusionStrategy;" "isSegmentInside"
        "(Landroid/graphics/RectF;Landroid/graphics/RectF;)Z"
        (:invoke-static :self "lambda$static$1" "(Landroid/graphics/RectF;Landroid/graphics/RectF;)Z"))))
  (:method "lambda$static$0" "(Landroid/graphics/RectF;Landroid/graphics/RectF;)Z" (s a)
      (:private :static :synthetic)
    (java-return (dex-invoke-virtual a "Landroid/graphics/RectF;" "contains" "(FF)Z"
                   (dex-invoke-virtual s "Landroid/graphics/RectF;" "centerX" "()F")
                   (dex-invoke-virtual s "Landroid/graphics/RectF;" "centerY" "()F"))))
  (:method "lambda$static$1" "(Landroid/graphics/RectF;Landroid/graphics/RectF;)Z" (s a)
      (:private :static :synthetic)
    (java-return (dex-invoke-virtual a "Landroid/graphics/RectF;" "contains" "(Landroid/graphics/RectF;)Z" s))))
(java-class "Landroid/text/Layout$Alignment;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/text/Layout.java"
    :outer "Landroid/text/Layout;")
  (:field "ALIGN_NORMAL" "Landroid/text/Layout$Alignment;" (:public :static :final :enum))
  (:field "ALIGN_OPPOSITE" "Landroid/text/Layout$Alignment;" (:public :static :final :enum))
  (:field "ALIGN_CENTER" "Landroid/text/Layout$Alignment;" (:public :static :final :enum))
  (:field "ALIGN_LEFT" "Landroid/text/Layout$Alignment;" (:public :static :final :enum))
  (:field "ALIGN_RIGHT" "Landroid/text/Layout$Alignment;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/text/Layout$Alignment;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/text/Layout$Alignment;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/text/Layout$Alignment;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/text/Layout$Alignment;")
        "[Landroid/text/Layout$Alignment;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/text/Layout$Alignment;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "ALIGN_NORMAL"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "ALIGN_NORMAL") 0))
    (dex-sput-object :self "ALIGN_OPPOSITE"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "ALIGN_OPPOSITE") 1))
    (dex-sput-object :self "ALIGN_CENTER"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "ALIGN_CENTER") 2))
    (dex-sput-object :self "ALIGN_LEFT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "ALIGN_LEFT") 3))
    (dex-sput-object :self "ALIGN_RIGHT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "ALIGN_RIGHT") 4))
    (let ((%values (dex-new-array "[Landroid/text/Layout$Alignment;" 5)))
      (dex-aput-object %values 0 (dex-sget-object :self "ALIGN_NORMAL" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "ALIGN_OPPOSITE" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "ALIGN_CENTER" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "ALIGN_LEFT" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "ALIGN_RIGHT" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/text/Layout$Alignment;" %values))))
(java-class "Landroid/text/Layout$TextInclusionStrategy;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/text/Layout.java" :outer "Landroid/text/Layout;")
  (:method "isSegmentInside" "(Landroid/graphics/RectF;Landroid/graphics/RectF;)Z" (segment-bounds area)
      (:public :abstract)))
(java-class "Landroid/text/NoCopySpan;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/text/NoCopySpan.java"))
(java-class "Landroid/text/NoCopySpan$Concrete;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/NoCopySpan;") :access (:public :static)
    :source "android/text/NoCopySpan.java" :outer "Landroid/text/NoCopySpan;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/text/ParcelableSpan;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :abstract :interface)
    :source "android/text/ParcelableSpan.java")
  (:method "getSpanTypeId" "()I" () (:public :abstract)))
(java-class "Landroid/text/PrecomputedText;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/Spannable;") :access (:public)
    :source "android/text/PrecomputedText.java")
  (:field "text" "Landroid/text/SpannableString;" (:private :final))
  (:field "params" "Landroid/text/PrecomputedText$Params;" (:private :final))
  (:field "paragraphEnds" "[I" (:private :final))
  (:method "<init>" "(Ljava/lang/CharSequence;Landroid/text/PrecomputedText$Params;)V" (text params)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "text" "Landroid/text/SpannableString;"
      (java-new "Landroid/text/SpannableString;" "(Ljava/lang/CharSequence;)V" text))
    (java-set-field "params" "Landroid/text/PrecomputedText$Params;" params)
    (let ((n 0))
      (let ((len (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I")))
        (let ((ends (dex-new-array "[I" 4)))
          (let* ((start 0))
            (java-loop ((dex-if-lt start len))
              (let ((lf (dex-invoke-static "Landroid/text/TextUtils;" "indexOf"
                          "(Ljava/lang/CharSequence;CI)I" text 10 start)))
                (let ((end (if (dex-if-ltz lf) len (dex-add-int lf 1))))
                  (when (dex-if-eq n (dex-array-length ends))
                    (setq ends (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" ends
                                 (dex-mul-int n 2))))
                  (let* ((%array-3 ends)
                         (%index-4 (let* ((%old-5 n) (%new-6 (dex-add-int %old-5 1))) (setq n %new-6) %old-5)))
                    (dex-aput %array-3 %index-4 end))
                  (setq start end)))))
          (java-set-field "paragraphEnds" "[I"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" ends n))))))
  (:method "create"
      "(Ljava/lang/CharSequence;Landroid/text/PrecomputedText$Params;)Landroid/text/PrecomputedText;"
      (text params) (:public :static)
    (java-return (java-new :self "(Ljava/lang/CharSequence;Landroid/text/PrecomputedText$Params;)V" text
                   params)))
  (:method "getParams" "()Landroid/text/PrecomputedText$Params;" () (:public)
    (java-return (java-field "params" "Landroid/text/PrecomputedText$Params;")))
  (:method "getParagraphCount" "()I" () (:public)
    (java-return (dex-array-length (java-field "paragraphEnds" "[I"))))
  (:method "getParagraphStart" "(I)I" (para-index) (:public)
    (dex-invoke-direct this :self "checkParagraph" "(I)V" para-index)
    (java-return (if (dex-if-eqz para-index)
                   0
                   (dex-aget (java-field "paragraphEnds" "[I") (dex-sub-int para-index 1)))))
  (:method "getParagraphEnd" "(I)I" (para-index) (:public)
    (dex-invoke-direct this :self "checkParagraph" "(I)V" para-index)
    (java-return (dex-aget (java-field "paragraphEnds" "[I") para-index)))
  (:method "checkParagraph" "(I)V" (i) (:private)
    (when (or (dex-if-ltz i) (dex-if-ge i (dex-array-length (java-field "paragraphEnds" "[I"))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "paraIndex must be in [0, "
                     ("I" (dex-array-length (java-field "paragraphEnds" "[I"))) ")")))))
  (:method "length" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;")
                   "Landroid/text/SpannableString;" "length" "()I")))
  (:method "charAt" "(I)C" (i) (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;")
                   "Landroid/text/SpannableString;" "charAt" "(I)C" i)))
  (:method "subSequence" "(II)Ljava/lang/CharSequence;" (start end) (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;")
                   "Landroid/text/SpannableString;" "subSequence" "(II)Ljava/lang/CharSequence;" start end)))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;")
                   "Landroid/text/SpannableString;" "toString" "()Ljava/lang/String;")))
  (:method "setSpan" "(Ljava/lang/Object;III)V" (what start end flags) (:public)
    (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;") "Landroid/text/SpannableString;"
      "setSpan" "(Ljava/lang/Object;III)V" what start end flags))
  (:method "removeSpan" "(Ljava/lang/Object;)V" (what) (:public)
    (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;") "Landroid/text/SpannableString;"
      "removeSpan" "(Ljava/lang/Object;)V" what))
  (:method "getSpans" "(IILjava/lang/Class;)[Ljava/lang/Object;" (start end type) (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;")
                   "Landroid/text/SpannableString;" "getSpans" "(IILjava/lang/Class;)[Ljava/lang/Object;"
                   start end type)))
  (:method "getSpanStart" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;")
                   "Landroid/text/SpannableString;" "getSpanStart" "(Ljava/lang/Object;)I" tag)))
  (:method "getSpanEnd" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;")
                   "Landroid/text/SpannableString;" "getSpanEnd" "(Ljava/lang/Object;)I" tag)))
  (:method "getSpanFlags" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;")
                   "Landroid/text/SpannableString;" "getSpanFlags" "(Ljava/lang/Object;)I" tag)))
  (:method "nextSpanTransition" "(IILjava/lang/Class;)I" (start limit type) (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Landroid/text/SpannableString;")
                   "Landroid/text/SpannableString;" "nextSpanTransition" "(IILjava/lang/Class;)I" start limit
                   type))))
(java-class "Landroid/text/PrecomputedText$Params;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/text/PrecomputedText.java"
    :outer "Landroid/text/PrecomputedText;")
  (:field "paint" "Landroid/text/TextPaint;" (:private :final))
  (:field "textDir" "Landroid/text/TextDirectionHeuristic;" (:private :final))
  (:field "breakStrategy" "I" (:private :final))
  (:field "hyphenationFrequency" "I" (:private :final))
  (:method "<init>" "(Landroid/text/TextPaint;Landroid/text/TextDirectionHeuristic;II)V"
      (paint text-dir break-strategy hyphenation-frequency) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "paint" "Landroid/text/TextPaint;" paint)
    (java-set-field "textDir" "Landroid/text/TextDirectionHeuristic;" text-dir)
    (java-set-field "breakStrategy" "I" break-strategy)
    (java-set-field "hyphenationFrequency" "I" hyphenation-frequency))
  (:method "getTextPaint" "()Landroid/text/TextPaint;" () (:public)
    (java-return (java-field "paint" "Landroid/text/TextPaint;")))
  (:method "getTextDirection" "()Landroid/text/TextDirectionHeuristic;" () (:public)
    (java-return (java-field "textDir" "Landroid/text/TextDirectionHeuristic;")))
  (:method "getBreakStrategy" "()I" () (:public) (java-return (java-field "breakStrategy" "I")))
  (:method "getHyphenationFrequency" "()I" () (:public) (java-return (java-field "hyphenationFrequency" "I"))))
(java-class "Landroid/text/PrecomputedText$Params$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/text/PrecomputedText.java"
    :outer "Landroid/text/PrecomputedText$Params;")
  (:field "paint" "Landroid/text/TextPaint;" (:private :final))
  (:field "textDir" "Landroid/text/TextDirectionHeuristic;" (:private))
  (:field "breakStrategy" "I" (:private))
  (:field "hyphenationFrequency" "I" (:private))
  (:method "<init>" "(Landroid/text/TextPaint;)V" (paint) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "textDir" "Landroid/text/TextDirectionHeuristic;"
      (dex-sget-object "Landroid/text/TextDirectionHeuristics;" "FIRSTSTRONG_LTR"
        "Landroid/text/TextDirectionHeuristic;"))
    (java-set-field "breakStrategy" "I" (dex-sget "Landroid/text/Layout;" "BREAK_STRATEGY_HIGH_QUALITY" "I"))
    (java-set-field "hyphenationFrequency" "I"
      (dex-sget "Landroid/text/Layout;" "HYPHENATION_FREQUENCY_NORMAL" "I"))
    (java-set-field "paint" "Landroid/text/TextPaint;" paint))
  (:method "<init>" "(Landroid/text/PrecomputedText$Params;)V" (params) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "textDir" "Landroid/text/TextDirectionHeuristic;"
      (dex-sget-object "Landroid/text/TextDirectionHeuristics;" "FIRSTSTRONG_LTR"
        "Landroid/text/TextDirectionHeuristic;"))
    (java-set-field "breakStrategy" "I" (dex-sget "Landroid/text/Layout;" "BREAK_STRATEGY_HIGH_QUALITY" "I"))
    (java-set-field "hyphenationFrequency" "I"
      (dex-sget "Landroid/text/Layout;" "HYPHENATION_FREQUENCY_NORMAL" "I"))
    (java-set-field "paint" "Landroid/text/TextPaint;"
      (dex-iget-object params "Landroid/text/PrecomputedText$Params;" "paint" "Landroid/text/TextPaint;"))
    (java-set-field "textDir" "Landroid/text/TextDirectionHeuristic;"
      (dex-iget-object params "Landroid/text/PrecomputedText$Params;" "textDir"
        "Landroid/text/TextDirectionHeuristic;"))
    (java-set-field "breakStrategy" "I"
      (dex-iget params "Landroid/text/PrecomputedText$Params;" "breakStrategy" "I"))
    (java-set-field "hyphenationFrequency" "I"
      (dex-iget params "Landroid/text/PrecomputedText$Params;" "hyphenationFrequency" "I")))
  (:method "setBreakStrategy" "(I)Landroid/text/PrecomputedText$Params$Builder;" (strategy) (:public)
    (java-set-field "breakStrategy" "I" strategy)
    (java-return this))
  (:method "setHyphenationFrequency" "(I)Landroid/text/PrecomputedText$Params$Builder;" (frequency) (:public)
    (java-set-field "hyphenationFrequency" "I" frequency)
    (java-return this))
  (:method "setTextDirection"
      "(Landroid/text/TextDirectionHeuristic;)Landroid/text/PrecomputedText$Params$Builder;" (text-dir)
      (:public)
    (java-set-field "textDir" "Landroid/text/TextDirectionHeuristic;" text-dir)
    (java-return this))
  (:method "build" "()Landroid/text/PrecomputedText$Params;" () (:public)
    (java-return (java-new "Landroid/text/PrecomputedText$Params;"
                   "(Landroid/text/TextPaint;Landroid/text/TextDirectionHeuristic;II)V"
                   (java-field "paint" "Landroid/text/TextPaint;")
                   (java-field "textDir" "Landroid/text/TextDirectionHeuristic;")
                   (java-field "breakStrategy" "I") (java-field "hyphenationFrequency" "I")))))
(java-class "Landroid/text/SegmentFinder;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/text/SegmentFinder.java")
  (:field "DONE" "I" (:public :static :final) -1)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "previousStartBoundary" "(I)I" (offset) (:public :abstract))
  (:method "previousEndBoundary" "(I)I" (offset) (:public :abstract))
  (:method "nextStartBoundary" "(I)I" (offset) (:public :abstract))
  (:method "nextEndBoundary" "(I)I" (offset) (:public :abstract)))
(java-class "Landroid/text/SegmentFinder$PrescribedSegmentFinder;"
  (:super "Landroid/text/SegmentFinder;" :access (:public :static) :source "android/text/SegmentFinder.java"
    :outer "Landroid/text/SegmentFinder;")
  (:field "segments" "[I" (:private :final))
  (:method "<init>" "([I)V" (segments) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/SegmentFinder;" "<init>" "()V")
    (java-set-field "segments" "[I"
      (dex-check-cast "[I" (dex-invoke-virtual segments "[I" "clone" "()Ljava/lang/Object;"))))
  (:method "previousStartBoundary" "(I)I" (offset) (:public)
    (let* ((i (dex-sub-int (dex-array-length (java-field "segments" "[I")) 2)))
      (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 2)))
        (when (dex-if-lt (dex-aget (java-field "segments" "[I") i) offset)
          (java-return (dex-aget (java-field "segments" "[I") i)))))
    (java-return (dex-sget "Landroid/text/SegmentFinder;" "DONE" "I")))
  (:method "previousEndBoundary" "(I)I" (offset) (:public)
    (let* ((i (dex-sub-int (dex-array-length (java-field "segments" "[I")) 1)))
      (java-loop ((dex-if-ge i 1) (setq i (dex-sub-int i 2)))
        (when (dex-if-lt (dex-aget (java-field "segments" "[I") i) offset)
          (java-return (dex-aget (java-field "segments" "[I") i)))))
    (java-return (dex-sget "Landroid/text/SegmentFinder;" "DONE" "I")))
  (:method "nextStartBoundary" "(I)I" (offset) (:public)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length (java-field "segments" "[I"))) (setq i (dex-add-int i 2)))
        (when (dex-if-gt (dex-aget (java-field "segments" "[I") i) offset)
          (java-return (dex-aget (java-field "segments" "[I") i)))))
    (java-return (dex-sget "Landroid/text/SegmentFinder;" "DONE" "I")))
  (:method "nextEndBoundary" "(I)I" (offset) (:public)
    (let* ((i 1))
      (java-loop ((dex-if-lt i (dex-array-length (java-field "segments" "[I"))) (setq i (dex-add-int i 2)))
        (when (dex-if-gt (dex-aget (java-field "segments" "[I") i) offset)
          (java-return (dex-aget (java-field "segments" "[I") i)))))
    (java-return (dex-sget "Landroid/text/SegmentFinder;" "DONE" "I"))))
(java-class "Landroid/text/Selection;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/text/Selection.java")
  (:field "SELECTION_START" "Ljava/lang/Object;" (:public :static :final))
  (:field "SELECTION_END" "Ljava/lang/Object;" (:public :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getSelectionStart" "(Ljava/lang/CharSequence;)I" (text) (:public :static :final)
    :form
    (let ((s 0))
      (block method
        (java-return (if (java-instance s "Landroid/text/Spanned;" text)
                       (dex-invoke-interface s "Landroid/text/Spanned;" "getSpanStart" "(Ljava/lang/Object;)I"
                         (dex-sget-object :self "SELECTION_START" "Ljava/lang/Object;"))
                       -1)))))
  (:method "getSelectionEnd" "(Ljava/lang/CharSequence;)I" (text) (:public :static :final)
    :form
    (let ((s 0))
      (block method
        (java-return (if (java-instance s "Landroid/text/Spanned;" text)
                       (dex-invoke-interface s "Landroid/text/Spanned;" "getSpanStart" "(Ljava/lang/Object;)I"
                         (dex-sget-object :self "SELECTION_END" "Ljava/lang/Object;"))
                       -1)))))
  (:method "setSelection" "(Landroid/text/Spannable;II)V" (text start stop) (:public :static)
    (when (or
            (dex-if-ne (dex-invoke-static :self "getSelectionStart" "(Ljava/lang/CharSequence;)I" text) start)
            (dex-if-ne (dex-invoke-static :self "getSelectionEnd" "(Ljava/lang/CharSequence;)I" text) stop))
      (progn
        (dex-invoke-interface text "Landroid/text/Spannable;" "setSpan" "(Ljava/lang/Object;III)V"
          (dex-sget-object :self "SELECTION_START" "Ljava/lang/Object;") start start
          (dex-or-int (dex-sget "Landroid/text/Spanned;" "SPAN_POINT_POINT" "I")
            (dex-sget "Landroid/text/Spanned;" "SPAN_INTERMEDIATE" "I")))
        (dex-invoke-interface text "Landroid/text/Spannable;" "setSpan" "(Ljava/lang/Object;III)V"
          (dex-sget-object :self "SELECTION_END" "Ljava/lang/Object;") stop stop
          (dex-sget "Landroid/text/Spanned;" "SPAN_POINT_POINT" "I")))))
  (:method "setSelection" "(Landroid/text/Spannable;I)V" (text index) (:public :static :final)
    (dex-invoke-static :self "setSelection" "(Landroid/text/Spannable;II)V" text index index))
  (:method "selectAll" "(Landroid/text/Spannable;)V" (text) (:public :static :final)
    (dex-invoke-static :self "setSelection" "(Landroid/text/Spannable;II)V" text 0
      (dex-invoke-interface text "Landroid/text/Spannable;" "length" "()I")))
  (:method "extendSelection" "(Landroid/text/Spannable;I)V" (text index) (:public :static :final)
    (when (dex-if-ne
            (dex-invoke-interface text "Landroid/text/Spannable;" "getSpanStart" "(Ljava/lang/Object;)I"
              (dex-sget-object :self "SELECTION_END" "Ljava/lang/Object;")) index)
      (dex-invoke-interface text "Landroid/text/Spannable;" "setSpan" "(Ljava/lang/Object;III)V"
        (dex-sget-object :self "SELECTION_END" "Ljava/lang/Object;") index index
        (dex-sget "Landroid/text/Spanned;" "SPAN_POINT_POINT" "I"))))
  (:method "removeSelection" "(Landroid/text/Spannable;)V" (text) (:public :static :final)
    (dex-invoke-interface text "Landroid/text/Spannable;" "removeSpan" "(Ljava/lang/Object;)V"
      (dex-sget-object :self "SELECTION_START" "Ljava/lang/Object;"))
    (dex-invoke-interface text "Landroid/text/Spannable;" "removeSpan" "(Ljava/lang/Object;)V"
      (dex-sget-object :self "SELECTION_END" "Ljava/lang/Object;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "SELECTION_START" "Ljava/lang/Object;"
      (java-new "Landroid/text/NoCopySpan$Concrete;" "()V"))
    (dex-sput-object :self "SELECTION_END" "Ljava/lang/Object;"
      (java-new "Landroid/text/NoCopySpan$Concrete;" "()V"))))
(java-class "Landroid/text/SpanSet;"
  (:super "Ljava/lang/Object;" :access (:final) :source "android/text/SpanSet.java")
  (:field "spans" "Ljava/util/ArrayList;" (:final))
  (:field "ranges" "Ljava/util/ArrayList;" (:final))
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "spans" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "ranges" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "<init>" "(Landroid/text/SpanSet;)V" (o) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "spans" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "ranges" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "addAll"
      "(Ljava/util/Collection;)Z" (dex-iget-object o :self "spans" "Ljava/util/ArrayList;"))
    (java-for-each (r "Ljava/util/ArrayList;" (dex-iget-object o :self "ranges" "Ljava/util/ArrayList;")
                     :as "[I" :by dex-invoke-virtual)
      (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z"
        (dex-check-cast "[I" (dex-invoke-virtual r "[I" "clone" "()Ljava/lang/Object;")))))
  (:method "set" "(Ljava/lang/Object;IIII)V" (what start end flags length) ()
    (when (or (or (dex-if-gt start end) (dex-if-ltz start)) (dex-if-gt end length))
      (dex-throw (java-new "Ljava/lang/IndexOutOfBoundsException;" "(Ljava/lang/String;)V"
                   (java-string "setSpan (" ("I" start) " ... " ("I" end) ") ends beyond length " ("I" length)))))
    (let ((i (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
               "indexOf" "(Ljava/lang/Object;)I" what)))
      (when (dex-if-gez i)
        (progn
          (dex-check-cast "[I" (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "set" "(ILjava/lang/Object;)Ljava/lang/Object;" i
                                 (java-array "[I" start end flags)))
          (java-return)))
      (let ((priority (dex-and-int flags (dex-sget "Landroid/text/Spanned;" "SPAN_PRIORITY" "I"))))
        (let ((at (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "size" "()I")))
          (when (dex-if-nez priority)
            (progn
              (setq at 0)
              (java-loop ((dex-if-lt at (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;")
                                          "Ljava/util/ArrayList;" "size" "()I"))
                          (setq at (dex-add-int at 1)))
                (when (dex-if-lt
                        (dex-and-int
                          (dex-aget
                            (dex-check-cast "[I" (dex-invoke-virtual
                                                   (java-field "ranges" "Ljava/util/ArrayList;")
                                                   "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" at))
                            2) (dex-sget "Landroid/text/Spanned;" "SPAN_PRIORITY" "I")) priority)
                  (return-from break)))))
          (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
            "(ILjava/lang/Object;)V" at what)
          (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
            "(ILjava/lang/Object;)V" at (java-array "[I" start end flags))))))
  (:method "remove" "(Ljava/lang/Object;)V" (what) ()
    (let ((i (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
               "indexOf" "(Ljava/lang/Object;)I" what)))
      (when (dex-if-gez i)
        (progn
          (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
            "(I)Ljava/lang/Object;" i)
          (dex-check-cast "[I" (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "remove" "(I)Ljava/lang/Object;" i))))))
  (:method "start" "(Ljava/lang/Object;)I" (what) ()
    (let ((i (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
               "indexOf" "(Ljava/lang/Object;)I" what)))
      (java-return (if (dex-if-gez i)
                     (dex-aget
                       (dex-check-cast "[I" (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;")
                                              "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)) 0)
                     -1))))
  (:method "end" "(Ljava/lang/Object;)I" (what) ()
    (let ((i (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
               "indexOf" "(Ljava/lang/Object;)I" what)))
      (java-return (if (dex-if-gez i)
                     (dex-aget
                       (dex-check-cast "[I" (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;")
                                              "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)) 1)
                     -1))))
  (:method "flags" "(Ljava/lang/Object;)I" (what) ()
    (let ((i (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
               "indexOf" "(Ljava/lang/Object;)I" what)))
      (java-return (if (dex-if-gez i)
                     (dex-aget
                       (dex-check-cast "[I" (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;")
                                              "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)) 2)
                     0))))
  (:method "get" "(IILjava/lang/Class;)[Ljava/lang/Object;" (start end type) ()
    (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((k (if (dex-if-nez type) type (dex-const-class "Ljava/lang/Object;"))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;")
                                     "Ljava/util/ArrayList;" "size" "()I"))
                      (setq i (dex-add-int i 1)))
            (let ((s (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                       "get" "(I)Ljava/lang/Object;" i)))
              (when (not (dex-if-nez (dex-invoke-virtual k "Ljava/lang/Class;" "isInstance"
                                       "(Ljava/lang/Object;)Z" s)))
                (return-from continue))
              (let ((r (dex-check-cast "[I" (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;")
                                              "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))
                (let ((ss (dex-aget r 0)))
                  (let ((se (dex-aget r 1)))
                    (when (or (dex-if-gt ss end) (dex-if-lt se start)) (return-from continue))
                    (when (and (dex-if-ne ss se) (dex-if-ne start end))
                      (when (or (dex-if-eq ss end) (dex-if-eq se start)) (return-from continue)))
                    (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" s)))))))
        (java-return (dex-invoke-virtual out "Ljava/util/ArrayList;" "toArray"
                       "([Ljava/lang/Object;)[Ljava/lang/Object;"
                       (dex-check-cast "[Ljava/lang/Object;"
                         (dex-invoke-static "Ljava/lang/reflect/Array;" "newInstance"
                           "(Ljava/lang/Class;I)Ljava/lang/Object;" k
                           (dex-invoke-virtual out "Ljava/util/ArrayList;" "size" "()I"))))))))
  (:method "nextTransition" "(IILjava/lang/Class;)I" (start limit type) ()
    (let ((k (if (dex-if-nez type) type (dex-const-class "Ljava/lang/Object;"))))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;")
                                   "Ljava/util/ArrayList;" "size" "()I"))
                    (setq i (dex-add-int i 1)))
          (when (not (dex-if-nez (dex-invoke-virtual k "Ljava/lang/Class;" "isInstance"
                                   "(Ljava/lang/Object;)Z"
                                   (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;")
                                     "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))
            (return-from continue))
          (let ((r (dex-check-cast "[I" (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;")
                                          "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))
            (when (and (dex-if-gt (dex-aget r 0) start) (dex-if-lt (dex-aget r 0) limit))
              (setq limit (dex-aget r 0)))
            (when (and (dex-if-gt (dex-aget r 1) start) (dex-if-lt (dex-aget r 1) limit))
              (setq limit (dex-aget r 1))))))
      (java-return limit)))
  (:method "replace" "(III)V" (start end count) ()
    (let ((delta (dex-sub-int count (dex-sub-int end start))))
      (let* ((i (dex-sub-int
                  (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "size" "()I") 1)))
        (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
          (let ((r (dex-check-cast "[I" (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;")
                                          "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))
            (let* ((%array-3 r) (%index-4 0))
              (dex-aput %array-3 %index-4
                (dex-invoke-static :self "move" "(IIIIZ)I" (dex-aget r 0) start end delta
                  (b2i (dex-if-eq (dex-and-int (dex-aget r 2) 240) 32)))))
            (let* ((%array-5 r) (%index-6 1))
              (dex-aput %array-5 %index-6
                (dex-invoke-static :self "move" "(IIIIZ)I" (dex-aget r 1) start end delta
                  (b2i (dex-if-eq (dex-and-int (dex-aget r 2) 15) 2)))))
            (when (dex-if-gt (dex-aget r 0) (dex-aget r 1))
              (let* ((%array-7 r) (%index-8 0)) (dex-aput %array-7 %index-8 (dex-aget r 1))))
            (when (and
                    (and
                      (and
                        (and
                          (dex-if-eq (dex-aget r 0) (dex-aget r 1))
                          (dex-if-eq
                            (dex-and-int (dex-aget r 2)
                              (dex-sget "Landroid/text/Spanned;" "SPAN_POINT_MARK_MASK" "I"))
                            (dex-sget "Landroid/text/Spanned;" "SPAN_EXCLUSIVE_EXCLUSIVE" "I")))
                        (dex-if-gt end start))
                      (dex-if-eqz count))
                    (dex-if-eq (dex-aget r 0) start))
              (progn
                (dex-invoke-virtual (java-field "spans" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "remove" "(I)Ljava/lang/Object;" i)
                (dex-check-cast "[I" (dex-invoke-virtual (java-field "ranges" "Ljava/util/ArrayList;")
                                       "Ljava/util/ArrayList;" "remove" "(I)Ljava/lang/Object;" i)))))))))
  (:method "move" "(IIIIZ)I" (at start end delta point) (:private :static)
    (when (dex-if-lt at start) (java-return at))
    (when (dex-if-gt at end) (java-return (dex-add-int at delta)))
    (when (and (dex-if-eq at start) (dex-if-eq start end))
      (java-return (if (dex-if-nez point) (dex-add-int at delta) at)))
    (when (dex-if-eq at end) (java-return (dex-add-int at delta)))
    (java-return (if (dex-if-nez point) (dex-add-int end delta) start))))
(java-class "Landroid/text/SpanWatcher;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/NoCopySpan;")
    :access (:public :abstract :interface) :source "android/text/SpanWatcher.java")
  (:method "onSpanAdded" "(Landroid/text/Spannable;Ljava/lang/Object;II)V" (text what start end)
      (:public :abstract))
  (:method "onSpanRemoved" "(Landroid/text/Spannable;Ljava/lang/Object;II)V" (text what start end)
      (:public :abstract))
  (:method "onSpanChanged" "(Landroid/text/Spannable;Ljava/lang/Object;IIII)V"
      (text what ostart oend nstart nend) (:public :abstract)))
(java-class "Landroid/text/Spannable;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/Spanned;") :access (:public :abstract :interface)
    :source "android/text/Spannable.java")
  (:method "setSpan" "(Ljava/lang/Object;III)V" (what start end flags) (:public :abstract))
  (:method "removeSpan" "(Ljava/lang/Object;)V" (what) (:public :abstract))
  (:method "removeSpan" "(Ljava/lang/Object;I)V" (what flags) (:public)
    (dex-invoke-interface this :self "removeSpan" "(Ljava/lang/Object;)V" what)))
(java-class "Landroid/text/Spannable$Factory;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/text/Spannable.java"
    :outer "Landroid/text/Spannable;")
  (:field "INSTANCE" "Landroid/text/Spannable$Factory;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/text/Spannable$Factory;" () (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "newSpannable" "(Ljava/lang/CharSequence;)Landroid/text/Spannable;" (source) (:public)
    (java-return (java-new "Landroid/text/SpannableString;" "(Ljava/lang/CharSequence;)V" source)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
(java-class "Landroid/text/SpannableString;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/Spannable;" "Landroid/text/GetChars;")
    :access (:public) :source "android/text/SpannableString.java")
  (:field "text" "Ljava/lang/String;" (:private :final))
  (:field "spans" "Landroid/text/SpanSet;" (:private :final))
  (:method "<init>" "(Ljava/lang/CharSequence;)V" (source) (:public :constructor)
    :form
    (let ((s 0))
      (block method
        (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
        (java-set-field "spans" "Landroid/text/SpanSet;" (java-new "Landroid/text/SpanSet;" "()V"))
        (java-set-field "text" "Ljava/lang/String;"
          (dex-invoke-interface source "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;"))
        (when (java-instance s "Landroid/text/Spanned;" source)
          (dex-invoke-static "Landroid/text/SpannedString;" "copySpans"
            "(Landroid/text/Spanned;IILandroid/text/SpanSet;I)V" s 0
            (dex-invoke-interface source "Ljava/lang/CharSequence;" "length" "()I")
            (java-field "spans" "Landroid/text/SpanSet;") 0)))))
  (:method "<init>" "(Ljava/lang/CharSequence;Z)V" (source ignore-no-copy-span) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/CharSequence;)V" source))
  (:method "valueOf" "(Ljava/lang/CharSequence;)Landroid/text/SpannableString;" (source) (:public :static)
    :form
    (let ((s 0))
      (block method
        (java-return (if (java-instance s :self source)
                       s
                       (java-new :self "(Ljava/lang/CharSequence;)V" source))))))
  (:method "length" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "length"
                   "()I")))
  (:method "charAt" "(I)C" (i) (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "charAt"
                   "(I)C" i)))
  (:method "subSequence" "(II)Ljava/lang/CharSequence;" (start end) (:public)
    (java-return (java-new :self "(Ljava/lang/CharSequence;)V"
                   (java-new "Landroid/text/SpannableStringBuilder;" "(Ljava/lang/CharSequence;II)V" this
                     start end))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "text" "Ljava/lang/String;")))
  (:method "getChars" "(II[CI)V" (start end dest off) (:public)
    (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "getChars" "(II[CI)V"
      start end dest off))
  (:method "setSpan" "(Ljava/lang/Object;III)V" (what start end flags) (:public)
    (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;" "set"
      "(Ljava/lang/Object;IIII)V" what start end flags
      (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "length" "()I")))
  (:method "removeSpan" "(Ljava/lang/Object;)V" (what) (:public)
    (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;" "remove"
      "(Ljava/lang/Object;)V" what))
  (:method "getSpans" "(IILjava/lang/Class;)[Ljava/lang/Object;" (start end type) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "get" "(IILjava/lang/Class;)[Ljava/lang/Object;" start end type)))
  (:method "getSpanStart" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "start" "(Ljava/lang/Object;)I" tag)))
  (:method "getSpanEnd" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "end" "(Ljava/lang/Object;)I" tag)))
  (:method "getSpanFlags" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "flags" "(Ljava/lang/Object;)I" tag)))
  (:method "nextSpanTransition" "(IILjava/lang/Class;)I" (start limit type) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "nextTransition" "(IILjava/lang/Class;)I" start limit type)))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((s 0))
      (block method
        (java-return (b2i (and
                            (java-instance s "Landroid/text/Spanned;" o)
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-invoke-interface s "Landroid/text/Spanned;" "toString"
                                            "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                          "(Ljava/lang/Object;)Z" (java-field "text" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "hashCode"
                   "()I"))))
(java-class "Landroid/text/SpannableStringBuilder;"
  (:super "Ljava/lang/Object;"
    :interfaces
    ("Ljava/lang/CharSequence;" "Landroid/text/GetChars;" "Landroid/text/Spannable;" "Landroid/text/Editable;"
      "Ljava/lang/Appendable;") :access (:public) :source "android/text/SpannableStringBuilder.java")
  (:field "text" "Ljava/lang/StringBuilder;" (:private :final))
  (:field "spans" "Landroid/text/SpanSet;" (:private))
  (:field "filters" "[Landroid/text/InputFilter;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "text" "Ljava/lang/StringBuilder;" (java-new "Ljava/lang/StringBuilder;" "()V"))
    (java-set-field "spans" "Landroid/text/SpanSet;" (java-new "Landroid/text/SpanSet;" "()V"))
    (java-set-field "filters" "[Landroid/text/InputFilter;" (dex-new-array "[Landroid/text/InputFilter;" 0)))
  (:method "<init>" "(Ljava/lang/CharSequence;)V" (text) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/CharSequence;II)V" text 0
      (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I")))
  (:method "<init>" "(Ljava/lang/CharSequence;II)V" (text start end) (:public :constructor)
    :form
    (let ((s 0))
      (block method
        (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
        (java-set-field "text" "Ljava/lang/StringBuilder;" (java-new "Ljava/lang/StringBuilder;" "()V"))
        (java-set-field "spans" "Landroid/text/SpanSet;" (java-new "Landroid/text/SpanSet;" "()V"))
        (java-set-field "filters" "[Landroid/text/InputFilter;"
          (dex-new-array "[Landroid/text/InputFilter;" 0))
        (dex-invoke-virtual (java-field "text" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
          "append" "(Ljava/lang/CharSequence;II)Ljava/lang/StringBuilder;" text start end)
        (when (java-instance s "Landroid/text/Spanned;" text)
          (dex-invoke-static "Landroid/text/SpannedString;" "copySpans"
            "(Landroid/text/Spanned;IILandroid/text/SpanSet;I)V" s start end
            (java-field "spans" "Landroid/text/SpanSet;") 0)))))
  (:method "valueOf" "(Ljava/lang/CharSequence;)Landroid/text/SpannableStringBuilder;" (source)
      (:public :static)
    :form
    (let ((s 0))
      (block method
        (java-return (if (java-instance s :self source)
                       s
                       (java-new :self "(Ljava/lang/CharSequence;)V" source))))))
  (:method "length" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Ljava/lang/StringBuilder;")
                   "Ljava/lang/StringBuilder;" "length" "()I")))
  (:method "charAt" "(I)C" (i) (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Ljava/lang/StringBuilder;")
                   "Ljava/lang/StringBuilder;" "charAt" "(I)C" i)))
  (:method "subSequence" "(II)Ljava/lang/CharSequence;" (start end) (:public)
    (java-return (java-new :self "(Ljava/lang/CharSequence;II)V" this start end)))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Ljava/lang/StringBuilder;")
                   "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))
  (:method "getChars" "(II[CI)V" (start end dest off) (:public)
    (dex-invoke-virtual (java-field "text" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "getChars"
      "(II[CI)V" start end dest off))
  (:method "replace" "(IILjava/lang/CharSequence;II)Landroid/text/SpannableStringBuilder;"
      (start end tb tbstart tbend) (:public)
    :form
    (let ((s 0))
      (block method
        (java-for-each (f "[Landroid/text/InputFilter;" (java-field "filters" "[Landroid/text/InputFilter;"))
          (let ((r (dex-invoke-interface f "Landroid/text/InputFilter;" "filter"
                     "(Ljava/lang/CharSequence;IILandroid/text/Spanned;II)Ljava/lang/CharSequence;" tb tbstart
                     tbend this start end)))
            (when (dex-if-nez r)
              (progn
                (setq tb r)
                (setq tbstart 0)
                (setq tbend (dex-invoke-interface r "Ljava/lang/CharSequence;" "length" "()I"))))))
        (let ((watchers (dex-check-cast "[Landroid/text/TextWatcher;"
                          (dex-invoke-virtual this :self "getSpans" "(IILjava/lang/Class;)[Ljava/lang/Object;"
                            start (dex-add-int start (dex-sub-int end start))
                            (dex-const-class "Landroid/text/TextWatcher;")))))
          (let ((count (dex-sub-int tbend tbstart)))
            (java-for-each (w "[Landroid/text/TextWatcher;" watchers)
              (dex-invoke-interface w "Landroid/text/TextWatcher;" "beforeTextChanged"
                "(Ljava/lang/CharSequence;III)V" this start (dex-sub-int end start) count))
            (dex-invoke-virtual (java-field "text" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
              "replace" "(IILjava/lang/String;)Ljava/lang/StringBuilder;" start end
              (dex-invoke-interface
                (dex-invoke-interface tb "Ljava/lang/CharSequence;" "subSequence"
                  "(II)Ljava/lang/CharSequence;" tbstart tbend) "Ljava/lang/CharSequence;" "toString"
                "()Ljava/lang/String;"))
            (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
              "replace" "(III)V" start end count)
            (when (java-instance s "Landroid/text/Spanned;" tb)
              (dex-invoke-static "Landroid/text/SpannedString;" "copySpans"
                "(Landroid/text/Spanned;IILandroid/text/SpanSet;I)V" s tbstart tbend
                (java-field "spans" "Landroid/text/SpanSet;") start))
            (java-for-each (w-2 "[Landroid/text/TextWatcher;" watchers)
              (dex-invoke-interface w-2 "Landroid/text/TextWatcher;" "onTextChanged"
                "(Ljava/lang/CharSequence;III)V" this start (dex-sub-int end start) count))
            (java-for-each (w-3 "[Landroid/text/TextWatcher;" watchers)
              (dex-invoke-interface w-3 "Landroid/text/TextWatcher;" "afterTextChanged"
                "(Landroid/text/Editable;)V" this))
            (java-return this))))))
  (:method "replace" "(IILjava/lang/CharSequence;)Landroid/text/SpannableStringBuilder;" (start end tb)
      (:public)
    (java-return (dex-invoke-virtual this :self "replace"
                   "(IILjava/lang/CharSequence;II)Landroid/text/SpannableStringBuilder;" start end tb 0
                   (dex-invoke-interface tb "Ljava/lang/CharSequence;" "length" "()I"))))
  (:method "insert" "(ILjava/lang/CharSequence;II)Landroid/text/SpannableStringBuilder;" (where tb start end)
      (:public)
    (java-return (dex-invoke-virtual this :self "replace"
                   "(IILjava/lang/CharSequence;II)Landroid/text/SpannableStringBuilder;" where where tb start
                   end)))
  (:method "insert" "(ILjava/lang/CharSequence;)Landroid/text/SpannableStringBuilder;" (where tb) (:public)
    (java-return (dex-invoke-virtual this :self "replace"
                   "(IILjava/lang/CharSequence;II)Landroid/text/SpannableStringBuilder;" where where tb 0
                   (dex-invoke-interface tb "Ljava/lang/CharSequence;" "length" "()I"))))
  (:method "delete" "(II)Landroid/text/SpannableStringBuilder;" (start end) (:public)
    (java-return (dex-invoke-virtual this :self "replace"
                   "(IILjava/lang/CharSequence;II)Landroid/text/SpannableStringBuilder;" start end
                   (dex-const-string "") 0 0)))
  (:method "append" "(Ljava/lang/CharSequence;)Landroid/text/SpannableStringBuilder;" (t%) (:public)
    (let ((n (dex-invoke-virtual this :self "length" "()I")))
      (java-return (dex-invoke-virtual this :self "replace"
                     "(IILjava/lang/CharSequence;II)Landroid/text/SpannableStringBuilder;" n n t% 0
                     (dex-invoke-interface t% "Ljava/lang/CharSequence;" "length" "()I")))))
  (:method "append" "(Ljava/lang/CharSequence;Ljava/lang/Object;I)Landroid/text/SpannableStringBuilder;"
      (t% what flags) (:public)
    (let ((start (dex-invoke-virtual this :self "length" "()I")))
      (dex-invoke-virtual this :self "append"
        "(Ljava/lang/CharSequence;)Landroid/text/SpannableStringBuilder;" t%)
      (dex-invoke-virtual this :self "setSpan" "(Ljava/lang/Object;III)V" what start
        (dex-invoke-virtual this :self "length" "()I") flags)
      (java-return this)))
  (:method "append" "(Ljava/lang/CharSequence;II)Landroid/text/SpannableStringBuilder;" (t% start end)
      (:public)
    (let ((n (dex-invoke-virtual this :self "length" "()I")))
      (java-return (dex-invoke-virtual this :self "replace"
                     "(IILjava/lang/CharSequence;II)Landroid/text/SpannableStringBuilder;" n n t% start end))))
  (:method "append" "(C)Landroid/text/SpannableStringBuilder;" (t%) (:public)
    (java-return (dex-invoke-virtual this :self "append"
                   "(Ljava/lang/CharSequence;)Landroid/text/SpannableStringBuilder;"
                   (dex-invoke-static "Ljava/lang/String;" "valueOf" "(C)Ljava/lang/String;" t%))))
  (:method "clear" "()V" () (:public)
    (dex-invoke-virtual this :self "replace"
      "(IILjava/lang/CharSequence;II)Landroid/text/SpannableStringBuilder;" 0
      (dex-invoke-virtual this :self "length" "()I") (dex-const-string "") 0 0))
  (:method "clearSpans" "()V" () (:public)
    (java-set-field "spans" "Landroid/text/SpanSet;" (java-new "Landroid/text/SpanSet;" "()V")))
  (:method "setFilters" "([Landroid/text/InputFilter;)V" (filters) (:public)
    (java-set-field "filters" "[Landroid/text/InputFilter;" filters))
  (:method "getFilters" "()[Landroid/text/InputFilter;" () (:public)
    (java-return (java-field "filters" "[Landroid/text/InputFilter;")))
  (:method "setSpan" "(Ljava/lang/Object;III)V" (what start end flags) (:public)
    (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;" "set"
      "(Ljava/lang/Object;IIII)V" what start end flags
      (dex-invoke-virtual (java-field "text" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "length"
        "()I")))
  (:method "removeSpan" "(Ljava/lang/Object;)V" (what) (:public)
    (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;" "remove"
      "(Ljava/lang/Object;)V" what))
  (:method "getSpans" "(IILjava/lang/Class;)[Ljava/lang/Object;" (start end type) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "get" "(IILjava/lang/Class;)[Ljava/lang/Object;" start end type)))
  (:method "getSpans" "(IILjava/lang/Class;Z)[Ljava/lang/Object;" (start end type sort-by-insertion-order)
      (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "get" "(IILjava/lang/Class;)[Ljava/lang/Object;" start end type)))
  (:method "getSpanStart" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "start" "(Ljava/lang/Object;)I" tag)))
  (:method "getSpanEnd" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "end" "(Ljava/lang/Object;)I" tag)))
  (:method "getSpanFlags" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "flags" "(Ljava/lang/Object;)I" tag)))
  (:method "nextSpanTransition" "(IILjava/lang/Class;)I" (start limit type) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "nextTransition" "(IILjava/lang/Class;)I" start limit type)))
  (:method "getTextWatcherDepth" "()I" () (:public) (java-return 0))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((s 0))
      (block method
        (java-return (b2i (and
                            (java-instance s "Landroid/text/Spanned;" o)
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-invoke-interface s "Landroid/text/Spanned;" "toString"
                                            "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                          "(Ljava/lang/Object;)Z"
                                          (dex-invoke-virtual this :self "toString" "()Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-virtual (dex-invoke-virtual this :self "toString" "()Ljava/lang/String;")
                   "Ljava/lang/String;" "hashCode" "()I"))))
(java-class "Landroid/text/Spanned;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/CharSequence;") :access (:public :abstract :interface)
    :source "android/text/Spanned.java")
  (:field "SPAN_POINT_MARK_MASK" "I" (:public :static :final) 51)
  (:field "SPAN_MARK_MARK" "I" (:public :static :final) 17)
  (:field "SPAN_MARK_POINT" "I" (:public :static :final) 18)
  (:field "SPAN_POINT_MARK" "I" (:public :static :final) 33)
  (:field "SPAN_POINT_POINT" "I" (:public :static :final) 34)
  (:field "SPAN_PARAGRAPH" "I" (:public :static :final) 51)
  (:field "SPAN_INCLUSIVE_EXCLUSIVE" "I" (:public :static :final) 17)
  (:field "SPAN_INCLUSIVE_INCLUSIVE" "I" (:public :static :final) 18)
  (:field "SPAN_EXCLUSIVE_EXCLUSIVE" "I" (:public :static :final) 33)
  (:field "SPAN_EXCLUSIVE_INCLUSIVE" "I" (:public :static :final) 34)
  (:field "SPAN_COMPOSING" "I" (:public :static :final) 256)
  (:field "SPAN_INTERMEDIATE" "I" (:public :static :final) 512)
  (:field "SPAN_USER_SHIFT" "I" (:public :static :final) 24)
  (:field "SPAN_USER" "I" (:public :static :final) -16777216)
  (:field "SPAN_PRIORITY_SHIFT" "I" (:public :static :final) 16)
  (:field "SPAN_PRIORITY" "I" (:public :static :final) 16711680)
  (:method "getSpans" "(IILjava/lang/Class;)[Ljava/lang/Object;" (start end type) (:public :abstract))
  (:method "getSpanStart" "(Ljava/lang/Object;)I" (tag) (:public :abstract))
  (:method "getSpanEnd" "(Ljava/lang/Object;)I" (tag) (:public :abstract))
  (:method "getSpanFlags" "(Ljava/lang/Object;)I" (tag) (:public :abstract))
  (:method "nextSpanTransition" "(IILjava/lang/Class;)I" (start limit type) (:public :abstract)))
(java-class "Landroid/text/SpannedString;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/Spanned;" "Landroid/text/GetChars;")
    :access (:public :final) :source "android/text/SpannedString.java")
  (:field "text" "Ljava/lang/String;" (:private :final))
  (:field "spans" "Landroid/text/SpanSet;" (:private :final))
  (:method "<init>" "(Ljava/lang/CharSequence;)V" (source) (:public :constructor)
    :form
    (let ((s 0))
      (block method
        (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
        (java-set-field "text" "Ljava/lang/String;"
          (dex-invoke-interface source "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;"))
        (java-set-field "spans" "Landroid/text/SpanSet;" (java-new "Landroid/text/SpanSet;" "()V"))
        (when (java-instance s "Landroid/text/Spanned;" source)
          (dex-invoke-static :self "copySpans" "(Landroid/text/Spanned;IILandroid/text/SpanSet;I)V" s 0
            (dex-invoke-interface source "Ljava/lang/CharSequence;" "length" "()I")
            (java-field "spans" "Landroid/text/SpanSet;") 0)))))
  (:method "copySpans" "(Landroid/text/Spanned;IILandroid/text/SpanSet;I)V" (s start end into offset)
      (:static)
    (java-for-each (o "[Ljava/lang/Object;" (dex-invoke-interface s "Landroid/text/Spanned;" "getSpans"
                                              "(IILjava/lang/Class;)[Ljava/lang/Object;" start end
                                              (dex-const-class "Ljava/lang/Object;")))
      (when (dex-if-nez (dex-instance-of o "Landroid/text/NoCopySpan;")) (return-from continue))
      (let ((st (dex-add-int
                  (dex-sub-int
                    (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                      (dex-invoke-interface s "Landroid/text/Spanned;" "getSpanStart" "(Ljava/lang/Object;)I"
                        o) start) start) offset)))
        (let ((en (dex-add-int
                    (dex-sub-int
                      (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                        (dex-invoke-interface s "Landroid/text/Spanned;" "getSpanEnd" "(Ljava/lang/Object;)I"
                          o) end) start) offset)))
          (dex-invoke-virtual (dex-iget-object into "Landroid/text/SpanSet;" "spans" "Ljava/util/ArrayList;")
            "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" o)
          (dex-invoke-virtual (dex-iget-object into "Landroid/text/SpanSet;" "ranges" "Ljava/util/ArrayList;")
            "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
            (java-array "[I" st en (dex-invoke-interface s "Landroid/text/Spanned;" "getSpanFlags"
                                     "(Ljava/lang/Object;)I" o)))))))
  (:method "valueOf" "(Ljava/lang/CharSequence;)Landroid/text/SpannedString;" (source) (:public :static)
    :form
    (let ((s 0))
      (block method
        (java-return (if (java-instance s :self source)
                       s
                       (java-new :self "(Ljava/lang/CharSequence;)V" source))))))
  (:method "length" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "length"
                   "()I")))
  (:method "charAt" "(I)C" (i) (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "charAt"
                   "(I)C" i)))
  (:method "subSequence" "(II)Ljava/lang/CharSequence;" (start end) (:public)
    (let ((b (java-new "Landroid/text/SpannableStringBuilder;" "(Ljava/lang/CharSequence;II)V" this start end)))
      (java-return (java-new :self "(Ljava/lang/CharSequence;)V" b))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "text" "Ljava/lang/String;")))
  (:method "getChars" "(II[CI)V" (start end dest off) (:public)
    (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "getChars" "(II[CI)V"
      start end dest off))
  (:method "getSpans" "(IILjava/lang/Class;)[Ljava/lang/Object;" (start end type) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "get" "(IILjava/lang/Class;)[Ljava/lang/Object;" start end type)))
  (:method "getSpanStart" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "start" "(Ljava/lang/Object;)I" tag)))
  (:method "getSpanEnd" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "end" "(Ljava/lang/Object;)I" tag)))
  (:method "getSpanFlags" "(Ljava/lang/Object;)I" (tag) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "flags" "(Ljava/lang/Object;)I" tag)))
  (:method "nextSpanTransition" "(IILjava/lang/Class;)I" (start limit type) (:public)
    (java-return (dex-invoke-virtual (java-field "spans" "Landroid/text/SpanSet;") "Landroid/text/SpanSet;"
                   "nextTransition" "(IILjava/lang/Class;)I" start limit type)))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((s 0))
      (block method
        (java-return (b2i (and
                            (java-instance s "Landroid/text/Spanned;" o)
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-invoke-interface s "Landroid/text/Spanned;" "toString"
                                            "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                          "(Ljava/lang/Object;)Z" (java-field "text" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "hashCode"
                   "()I"))))
(java-class "Landroid/text/StaticLayout;"
  (:super "Landroid/text/Layout;" :access (:public) :source "android/text/StaticLayout.java")
  (:method "<init>" "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFZ)V"
      (source paint width align spacingmult spacingadd includepad) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/CharSequence;IILandroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFZ)V" source 0
      (dex-invoke-interface source "Ljava/lang/CharSequence;" "length" "()I") paint width align spacingmult
      spacingadd includepad))
  (:method "<init>" "(Ljava/lang/CharSequence;IILandroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFZ)V"
      (source bufstart bufend paint outerwidth align spacingmult spacingadd includepad) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/CharSequence;IILandroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFZLandroid/text/TextUtils$TruncateAt;I)V"
      source bufstart bufend paint outerwidth align spacingmult spacingadd includepad 0 0))
  (:method "<init>"
      "(Ljava/lang/CharSequence;IILandroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFZLandroid/text/TextUtils$TruncateAt;I)V"
      (source bufstart bufend paint outerwidth align spacingmult spacingadd includepad ellipsize
        ellipsized-width) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/Layout;" "<init>"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FF)V" source paint
      outerwidth align spacingmult spacingadd)
    (dex-invoke-virtual this :self "generate" "(IIILandroid/text/TextUtils$TruncateAt;IZ[I[I)V" bufstart
      bufend (if (dex-if-nez ellipsize) 1 0) ellipsize ellipsized-width includepad 0 0))
  (:method "<init>" "(Landroid/text/StaticLayout$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Landroid/text/Layout;" "<init>"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FF)V"
      (dex-iget-object b "Landroid/text/StaticLayout$Builder;" "text" "Ljava/lang/CharSequence;")
      (dex-iget-object b "Landroid/text/StaticLayout$Builder;" "paint" "Landroid/text/TextPaint;")
      (dex-iget b "Landroid/text/StaticLayout$Builder;" "width" "I")
      (dex-iget-object b "Landroid/text/StaticLayout$Builder;" "alignment" "Landroid/text/Layout$Alignment;")
      (dex-iget b "Landroid/text/StaticLayout$Builder;" "spacingMult" "F")
      (dex-iget b "Landroid/text/StaticLayout$Builder;" "spacingAdd" "F"))
    (dex-invoke-virtual this :self "generate" "(IIILandroid/text/TextUtils$TruncateAt;IZ[I[I)V"
      (dex-iget b "Landroid/text/StaticLayout$Builder;" "start" "I")
      (dex-iget b "Landroid/text/StaticLayout$Builder;" "end" "I")
      (dex-iget b "Landroid/text/StaticLayout$Builder;" "maxLines" "I")
      (dex-iget-object b "Landroid/text/StaticLayout$Builder;" "ellipsize"
        "Landroid/text/TextUtils$TruncateAt;")
      (dex-iget b "Landroid/text/StaticLayout$Builder;" "ellipsizedWidth" "I")
      (dex-iget-boolean b "Landroid/text/StaticLayout$Builder;" "includePad" "Z")
      (dex-iget-object b "Landroid/text/StaticLayout$Builder;" "leftIndents" "[I")
      (dex-iget-object b "Landroid/text/StaticLayout$Builder;" "rightIndents" "[I"))))
(java-class "Landroid/text/StaticLayout$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/text/StaticLayout.java"
    :outer "Landroid/text/StaticLayout;")
  (:field "text" "Ljava/lang/CharSequence;")
  (:field "start" "I")
  (:field "end" "I")
  (:field "width" "I")
  (:field "maxLines" "I")
  (:field "ellipsizedWidth" "I")
  (:field "paint" "Landroid/text/TextPaint;")
  (:field "alignment" "Landroid/text/Layout$Alignment;")
  (:field "spacingMult" "F")
  (:field "spacingAdd" "F")
  (:field "includePad" "Z")
  (:field "ellipsize" "Landroid/text/TextUtils$TruncateAt;")
  (:field "leftIndents" "[I")
  (:field "rightIndents" "[I")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "maxLines" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "alignment" "Landroid/text/Layout$Alignment;"
      (dex-sget-object "Landroid/text/Layout$Alignment;" "ALIGN_NORMAL" "Landroid/text/Layout$Alignment;"))
    (java-set-field "spacingMult" "F" (dex-int-to-float 1))
    (java-set-field "includePad" "Z" 1))
  (:method "obtain" "(Ljava/lang/CharSequence;IILandroid/text/TextPaint;I)Landroid/text/StaticLayout$Builder;"
      (source start end paint width) (:public :static)
    (let ((b (java-new :self "()V")))
      (dex-iput-object b :self "text" "Ljava/lang/CharSequence;" source)
      (dex-iput b :self "start" "I" start)
      (dex-iput b :self "end" "I" end)
      (dex-iput-object b :self "paint" "Landroid/text/TextPaint;" paint)
      (dex-iput b :self "width" "I" width)
      (dex-iput b :self "ellipsizedWidth" "I" width)
      (java-return b)))
  (:method "setText" "(Ljava/lang/CharSequence;)Landroid/text/StaticLayout$Builder;" (source) (:public)
    (java-return (dex-invoke-virtual this :self "setText"
                   "(Ljava/lang/CharSequence;II)Landroid/text/StaticLayout$Builder;" source 0
                   (dex-invoke-interface source "Ljava/lang/CharSequence;" "length" "()I"))))
  (:method "setText" "(Ljava/lang/CharSequence;II)Landroid/text/StaticLayout$Builder;" (source start end)
      (:public)
    (java-set-field "text" "Ljava/lang/CharSequence;" source)
    (java-set-field "start" "I" start)
    (java-set-field "end" "I" end)
    (java-return this))
  (:method "setPaint" "(Landroid/text/TextPaint;)Landroid/text/StaticLayout$Builder;" (paint) (:public)
    (java-set-field "paint" "Landroid/text/TextPaint;" paint)
    (java-return this))
  (:method "setWidth" "(I)Landroid/text/StaticLayout$Builder;" (width) (:public)
    (java-set-field "width" "I" width)
    (java-return this))
  (:method "setAlignment" "(Landroid/text/Layout$Alignment;)Landroid/text/StaticLayout$Builder;" (alignment)
      (:public)
    (java-set-field "alignment" "Landroid/text/Layout$Alignment;" alignment)
    (java-return this))
  (:method "setTextDirection" "(Landroid/text/TextDirectionHeuristic;)Landroid/text/StaticLayout$Builder;"
      (text-dir) (:public)
    (java-return this))
  (:method "setLineSpacing" "(FF)Landroid/text/StaticLayout$Builder;" (spacing-add spacing-mult) (:public)
    (java-set-field "spacingAdd" "F" spacing-add)
    (java-set-field "spacingMult" "F" spacing-mult)
    (java-return this))
  (:method "setIncludePad" "(Z)Landroid/text/StaticLayout$Builder;" (include-pad) (:public)
    (java-set-field "includePad" "Z" include-pad)
    (java-return this))
  (:method "setUseLineSpacingFromFallbacks" "(Z)Landroid/text/StaticLayout$Builder;"
      (use-line-spacing-from-fallbacks) (:public)
    (java-return this))
  (:method "setEllipsizedWidth" "(I)Landroid/text/StaticLayout$Builder;" (ellipsized-width) (:public)
    (java-set-field "ellipsizedWidth" "I" ellipsized-width)
    (java-return this))
  (:method "setEllipsize" "(Landroid/text/TextUtils$TruncateAt;)Landroid/text/StaticLayout$Builder;"
      (ellipsize) (:public)
    (java-set-field "ellipsize" "Landroid/text/TextUtils$TruncateAt;" ellipsize)
    (java-return this))
  (:method "setMaxLines" "(I)Landroid/text/StaticLayout$Builder;" (max-lines) (:public)
    (java-set-field "maxLines" "I" max-lines)
    (java-return this))
  (:method "setBreakStrategy" "(I)Landroid/text/StaticLayout$Builder;" (break-strategy) (:public)
    (java-return this))
  (:method "setHyphenationFrequency" "(I)Landroid/text/StaticLayout$Builder;" (hyphenation-frequency)
      (:public)
    (java-return this))
  (:method "setIndents" "([I[I)Landroid/text/StaticLayout$Builder;" (left-indents right-indents) (:public)
    (java-set-field "leftIndents" "[I" left-indents)
    (java-set-field "rightIndents" "[I" right-indents)
    (java-return this))
  (:method "setJustificationMode" "(I)Landroid/text/StaticLayout$Builder;" (justification-mode) (:public)
    (java-return this))
  (:method "setLineBreakConfig" "(Landroid/graphics/text/LineBreakConfig;)Landroid/text/StaticLayout$Builder;"
      (line-break-config) (:public)
    (java-return this))
  (:method "setUseBoundsForWidth" "(Z)Landroid/text/StaticLayout$Builder;" (use-bounds-for-width) (:public)
    (java-return this))
  (:method "setShiftDrawingOffsetForStartOverhang" "(Z)Landroid/text/StaticLayout$Builder;" (shift) (:public)
    (java-return this))
  (:method "setMinimumFontMetrics" "(Landroid/graphics/Paint$FontMetrics;)Landroid/text/StaticLayout$Builder;"
      (minimum-font-metrics) (:public)
    (java-return this))
  (:method "build" "()Landroid/text/StaticLayout;" () (:public)
    (java-return (java-new "Landroid/text/StaticLayout;" "(Landroid/text/StaticLayout$Builder;)V" this))))
(java-class "Landroid/text/TextDirectionHeuristic;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/text/TextDirectionHeuristic.java")
  (:method "isRtl" "([CII)Z" (array start count) (:public :abstract))
  (:method "isRtl" "(Ljava/lang/CharSequence;II)Z" (cs start count) (:public :abstract)))
(java-class "Landroid/text/TextDirectionHeuristics;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/text/TextDirectionHeuristics.java")
  (:field "LTR" "Landroid/text/TextDirectionHeuristic;" (:public :static :final))
  (:field "RTL" "Landroid/text/TextDirectionHeuristic;" (:public :static :final))
  (:field "FIRSTSTRONG_LTR" "Landroid/text/TextDirectionHeuristic;" (:public :static :final))
  (:field "FIRSTSTRONG_RTL" "Landroid/text/TextDirectionHeuristic;" (:public :static :final))
  (:field "ANYRTL_LTR" "Landroid/text/TextDirectionHeuristic;" (:public :static :final))
  (:field "LOCALE" "Landroid/text/TextDirectionHeuristic;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "rtl" "(C)Z" (c) (:private :static)
    (let ((d (dex-invoke-static "Ljava/lang/Character;" "getDirectionality" "(C)B" c)))
      (java-return (b2i (or
                          (dex-if-eq d (dex-sget-byte "Ljava/lang/Character;" "DIRECTIONALITY_RIGHT_TO_LEFT"
                                         "B"))
                          (dex-if-eq d (dex-sget-byte "Ljava/lang/Character;"
                                         "DIRECTIONALITY_RIGHT_TO_LEFT_ARABIC" "B")))))))
  (:method "ltr" "(C)Z" (c) (:private :static)
    (java-return (b2i (dex-if-eq (dex-invoke-static "Ljava/lang/Character;" "getDirectionality" "(C)B" c)
                        (dex-sget-byte "Ljava/lang/Character;" "DIRECTIONALITY_LEFT_TO_RIGHT" "B")))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "LTR" "Landroid/text/TextDirectionHeuristic;"
      (java-new "Landroid/text/TextDirectionHeuristics$Heuristic;" "(IZ)V" 0 0))
    (dex-sput-object :self "RTL" "Landroid/text/TextDirectionHeuristic;"
      (java-new "Landroid/text/TextDirectionHeuristics$Heuristic;" "(IZ)V" 1 1))
    (dex-sput-object :self "FIRSTSTRONG_LTR" "Landroid/text/TextDirectionHeuristic;"
      (java-new "Landroid/text/TextDirectionHeuristics$Heuristic;" "(IZ)V" 3 0))
    (dex-sput-object :self "FIRSTSTRONG_RTL" "Landroid/text/TextDirectionHeuristic;"
      (java-new "Landroid/text/TextDirectionHeuristics$Heuristic;" "(IZ)V" 3 1))
    (dex-sput-object :self "ANYRTL_LTR" "Landroid/text/TextDirectionHeuristic;"
      (java-new "Landroid/text/TextDirectionHeuristics$Heuristic;" "(IZ)V" 2 0))
    (dex-sput-object :self "LOCALE" "Landroid/text/TextDirectionHeuristic;"
      (dex-sget-object :self "FIRSTSTRONG_LTR" "Landroid/text/TextDirectionHeuristic;"))))
(java-class "Landroid/text/TextDirectionHeuristics$Heuristic;"
  (:super "Ljava/lang/Record;" :interfaces ("Landroid/text/TextDirectionHeuristic;")
    :access (:private :static :final) :source "android/text/TextDirectionHeuristics.java"
    :outer "Landroid/text/TextDirectionHeuristics;")
  (:field "kind" "I" (:private :final))
  (:field "fallback" "Z" (:private :final))
  (:method "<init>" "(IZ)V" (kind fallback) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Record;" "<init>" "()V"))
  (:method "isRtl" "([CII)Z" (array start count) (:public)
    (java-return (dex-invoke-virtual this :self "isRtl" "(Ljava/lang/CharSequence;II)Z"
                   (java-new "Ljava/lang/String;" "([CII)V" array start count) 0 count)))
  (:method "isRtl" "(Ljava/lang/CharSequence;II)Z" (cs start count) (:public)
    (block break-1
      (let ((%switch-2 (java-field "kind" "I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((1) case-4) ((2) case-5) (:default case-9))
          case-3
          (java-return 0)
          case-4
          (java-return 1)
          case-5
          (let* ((i start))
            (java-loop ((dex-if-lt i (dex-add-int start count)) (setq i (dex-add-int i 1)))
              (when (dex-if-nez (dex-invoke-static "Landroid/text/TextDirectionHeuristics;" "rtl" "(C)Z"
                                  (dex-invoke-interface cs "Ljava/lang/CharSequence;" "charAt" "(I)C" i)))
                (java-return 1))))
          (java-return (java-field "fallback" "Z"))
          case-9
          (let* ((i-2 start))
            (java-loop ((dex-if-lt i-2 (dex-add-int start count)) (setq i-2 (dex-add-int i-2 1)))
              (let ((c (dex-invoke-interface cs "Ljava/lang/CharSequence;" "charAt" "(I)C" i-2)))
                (when (dex-if-nez (dex-invoke-static "Landroid/text/TextDirectionHeuristics;" "rtl" "(C)Z" c))
                  (java-return 1))
                (when (dex-if-nez (dex-invoke-static "Landroid/text/TextDirectionHeuristics;" "ltr" "(C)Z" c))
                  (java-return 0)))))
          (java-return (java-field "fallback" "Z")))))))
(java-class "Landroid/text/TextPaint;"
  (:super "Landroid/graphics/Paint;" :access (:public) :source "android/text/TextPaint.java")
  (:field "bgColor" "I" (:public))
  (:field "baselineShift" "I" (:public))
  (:field "linkColor" "I" (:public))
  (:field "drawableState" "[I" (:public))
  (:field "density" "F" (:public))
  (:field "underlineColor" "I" (:public))
  (:field "underlineThickness" "F" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/graphics/Paint;" "<init>" "()V")
    (java-set-field "density" "F" (dex-const-float #x3F800000)))
  (:method "<init>" "(I)V" (flags) (:public :constructor)
    (dex-invoke-direct this "Landroid/graphics/Paint;" "<init>" "(I)V" flags)
    (java-set-field "density" "F" (dex-const-float #x3F800000)))
  (:method "<init>" "(Landroid/graphics/Paint;)V" (p) (:public :constructor)
    (dex-invoke-direct this "Landroid/graphics/Paint;" "<init>" "(Landroid/graphics/Paint;)V" p)
    (java-set-field "density" "F" (dex-const-float #x3F800000)))
  (:method "set" "(Landroid/text/TextPaint;)V" (tp) (:public)
    (dex-invoke-super this "Landroid/graphics/Paint;" "set" "(Landroid/graphics/Paint;)V" tp)
    (java-set-field "bgColor" "I" (dex-iget tp :self "bgColor" "I"))
    (java-set-field "baselineShift" "I" (dex-iget tp :self "baselineShift" "I"))
    (java-set-field "linkColor" "I" (dex-iget tp :self "linkColor" "I"))
    (java-set-field "drawableState" "[I" (dex-iget-object tp :self "drawableState" "[I"))
    (java-set-field "density" "F" (dex-iget tp :self "density" "F"))
    (java-set-field "underlineColor" "I" (dex-iget tp :self "underlineColor" "I"))
    (java-set-field "underlineThickness" "F" (dex-iget tp :self "underlineThickness" "F")))
  (:method "setUnderlineText" "(IF)V" (color thickness) (:public)
    (java-set-field "underlineColor" "I" color)
    (java-set-field "underlineThickness" "F" thickness)))
(java-class "Landroid/text/TextUtils;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/text/TextUtils.java")
  (:field "CAP_MODE_CHARACTERS" "I" (:public :static :final) 4096)
  (:field "CAP_MODE_WORDS" "I" (:public :static :final) 8192)
  (:field "CAP_MODE_SENTENCES" "I" (:public :static :final) 16384)
  (:field "SAFE_STRING_FLAG_TRIM" "I" (:public :static :final) 1)
  (:field "SAFE_STRING_FLAG_SINGLE_LINE" "I" (:public :static :final) 2)
  (:field "SAFE_STRING_FLAG_FIRST_LINE" "I" (:public :static :final) 4)
  (:field "CHAR_SEQUENCE_CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isEmpty" "(Ljava/lang/CharSequence;)Z" (s) (:public :static)
    (java-return (b2i (or
                        (dex-if-eqz s)
                        (dex-if-eqz (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I"))))))
  (:method "isGraphic" "(Ljava/lang/CharSequence;)Z" (s) (:public :static)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (and
                (not (dex-if-nez (dex-invoke-static "Ljava/lang/Character;" "isWhitespace" "(C)Z"
                                   (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C" i))))
                (not (dex-if-nez (dex-invoke-static "Ljava/lang/Character;" "isISOControl" "(C)Z"
                                   (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C" i)))))
          (java-return 1))))
    (java-return 0))
  (:method "isDigitsOnly" "(Ljava/lang/CharSequence;)Z" (s) (:public :static)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (not (dex-if-nez (dex-invoke-static "Ljava/lang/Character;" "isDigit" "(C)Z"
                                 (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C" i))))
          (java-return 0))))
    (java-return 1))
  (:method "getTrimmedLength" "(Ljava/lang/CharSequence;)I" (s) (:public :static)
    (let ((start 0))
      (let ((end (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I")))
        (java-loop ((and
                      (dex-if-lt start end)
                      (dex-if-le (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C" start) 32)))
          (setq start (dex-add-int start 1)))
        (java-loop ((and
                      (dex-if-gt end start)
                      (dex-if-le
                        (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C" (dex-sub-int end 1))
                        32)))
          (setq end (dex-sub-int end 1)))
        (java-return (dex-sub-int end start)))))
  (:method "equals" "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Z" (a b) (:public :static)
    (when (dex-if-eq a b) (java-return 1))
    (when (or
            (or (dex-if-eqz a) (dex-if-eqz b))
            (dex-if-ne (dex-invoke-interface a "Ljava/lang/CharSequence;" "length" "()I")
              (dex-invoke-interface b "Ljava/lang/CharSequence;" "length" "()I")))
      (java-return 0))
    (when (and
            (dex-if-nez (dex-instance-of a "Ljava/lang/String;"))
            (dex-if-nez (dex-instance-of b "Ljava/lang/String;")))
      (java-return (dex-invoke-interface a "Ljava/lang/CharSequence;" "equals" "(Ljava/lang/Object;)Z" b)))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-interface a "Ljava/lang/CharSequence;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (dex-if-ne (dex-invoke-interface a "Ljava/lang/CharSequence;" "charAt" "(I)C" i)
                (dex-invoke-interface b "Ljava/lang/CharSequence;" "charAt" "(I)C" i))
          (java-return 0))))
    (java-return 1))
  (:method "join" "(Ljava/lang/CharSequence;[Ljava/lang/Object;)Ljava/lang/String;" (delimiter tokens)
      (:public :static)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-array-length tokens)) (setq i (dex-add-int i 1)))
          (dex-invoke-virtual
            (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/CharSequence;)Ljava/lang/StringBuilder;"
              (if (dex-if-gtz i) delimiter (dex-const-string ""))) "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/Object;)Ljava/lang/StringBuilder;" (dex-aget-object tokens i))))
      (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
  (:method "join" "(Ljava/lang/CharSequence;Ljava/lang/Iterable;)Ljava/lang/String;" (delimiter tokens)
      (:public :static)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (let ((it (dex-invoke-interface tokens "Ljava/lang/Iterable;" "iterator" "()Ljava/util/Iterator;")))
        (java-loop ((dex-if-nez (dex-invoke-interface it "Ljava/util/Iterator;" "hasNext" "()Z")))
          (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/Object;)Ljava/lang/StringBuilder;"
            (dex-invoke-interface it "Ljava/util/Iterator;" "next" "()Ljava/lang/Object;"))
          (when (dex-if-nez (dex-invoke-interface it "Ljava/util/Iterator;" "hasNext" "()Z"))
            (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/CharSequence;)Ljava/lang/StringBuilder;" delimiter)))
        (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))))
  (:method "split" "(Ljava/lang/String;Ljava/lang/String;)[Ljava/lang/String;" (text expression)
      (:public :static)
    (java-return (if (dex-if-nez (dex-invoke-virtual text "Ljava/lang/String;" "isEmpty" "()Z"))
                   (dex-new-array "[Ljava/lang/String;" 0)
                   (dex-invoke-virtual text "Ljava/lang/String;" "split"
                     "(Ljava/lang/String;I)[Ljava/lang/String;" expression -1))))
  (:method "expandTemplate" "(Ljava/lang/CharSequence;[Ljava/lang/CharSequence;)Ljava/lang/CharSequence;"
      (template values) (:public :static :varargs)
    (when (dex-if-gt (dex-array-length values) 9)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "max of 9 values are supported"))))
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (let ((t% (dex-invoke-interface template "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-invoke-virtual t% "Ljava/lang/String;" "length" "()I"))
                      (setq i (dex-add-int i 1)))
            (let ((c (dex-invoke-virtual t% "Ljava/lang/String;" "charAt" "(I)C" i)))
              (when (or
                      (dex-if-ne c 94)
                      (dex-if-ge (dex-add-int i 1) (dex-invoke-virtual t% "Ljava/lang/String;" "length" "()I")))
                (progn
                  (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" c)
                  (return-from continue)))
              (let ((next (dex-invoke-virtual t% "Ljava/lang/String;" "charAt" "(I)C" (dex-add-int i 1))))
                (when (dex-if-eq next 94)
                  (progn
                    (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                      94)
                    (setq i (dex-add-int i 1))
                    (return-from continue)))
                (when (dex-if-nez (dex-invoke-static "Ljava/lang/Character;" "isDigit" "(C)Z" next))
                  (let ((which (dex-sub-int next 49)))
                    (when (or (dex-if-ltz which) (dex-if-ge which (dex-array-length values)))
                      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                                   (java-string "template requests value ^" ("I" (dex-add-int which 1))
                                     "; only " ("I" (dex-array-length values)) " provided"))))
                    (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/CharSequence;)Ljava/lang/StringBuilder;" (dex-aget-object values which))
                    (setq i (dex-add-int i 1))
                    (return-from continue)))
                (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" c)))))
        (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))))
  (:method "concat" "([Ljava/lang/CharSequence;)Ljava/lang/CharSequence;" (text) (:public :static :varargs)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (java-for-each (t% "[Ljava/lang/CharSequence;" text)
        (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/CharSequence;)Ljava/lang/StringBuilder;" t%))
      (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
  (:method "substring" "(Ljava/lang/CharSequence;II)Ljava/lang/String;" (source start end) (:public :static)
    (java-return (dex-invoke-interface
                   (dex-invoke-interface source "Ljava/lang/CharSequence;" "subSequence"
                     "(II)Ljava/lang/CharSequence;" start end) "Ljava/lang/CharSequence;" "toString"
                   "()Ljava/lang/String;")))
  (:method "getChars" "(Ljava/lang/CharSequence;II[CI)V" (s start end dest destoff) (:public :static)
    :form
    (let ((str 0) (g 0))
      (block method
        (when (java-instance str "Ljava/lang/String;" s)
          (progn
            (dex-invoke-virtual str "Ljava/lang/String;" "getChars" "(II[CI)V" start end dest destoff)
            (java-return)))
        (when (java-instance g "Landroid/text/GetChars;" s)
          (progn
            (dex-invoke-interface g "Landroid/text/GetChars;" "getChars" "(II[CI)V" start end dest destoff)
            (java-return)))
        (let* ((i start))
          (java-loop ((dex-if-lt i end) (setq i (dex-add-int i 1)))
            (let* ((%array-3 dest)
                   (%index-4 (let* ((%old-5 destoff) (%new-6 (dex-add-int %old-5 1)))
                               (setq destoff %new-6)
                               %old-5)))
              (dex-aput-char %array-3 %index-4
                (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C" i))))))))
  (:method "indexOf" "(Ljava/lang/CharSequence;C)I" (s ch) (:public :static)
    (java-return (dex-invoke-static :self "indexOf" "(Ljava/lang/CharSequence;CI)I" s ch 0)))
  (:method "indexOf" "(Ljava/lang/CharSequence;CI)I" (s ch start) (:public :static)
    (let* ((i start))
      (java-loop ((dex-if-lt i (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (dex-if-eq (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C" i) ch)
          (java-return i))))
    (java-return -1))
  (:method "indexOf" "(Ljava/lang/CharSequence;CII)I" (s ch start end) (:public :static)
    (let* ((i (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" start 0))
           (n (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" end
                (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I"))))
      (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
        (when (dex-if-eq (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C" i) ch)
          (java-return i))))
    (java-return -1))
  (:method "lastIndexOf" "(Ljava/lang/CharSequence;C)I" (s ch) (:public :static)
    (java-return (dex-invoke-static :self "lastIndexOf" "(Ljava/lang/CharSequence;CII)I" s ch 0
                   (dex-sub-int (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I") 1))))
  (:method "lastIndexOf" "(Ljava/lang/CharSequence;CI)I" (s ch last) (:public :static)
    (java-return (dex-invoke-static :self "lastIndexOf" "(Ljava/lang/CharSequence;CII)I" s ch 0 last)))
  (:method "lastIndexOf" "(Ljava/lang/CharSequence;CII)I" (s ch start last) (:public :static)
    (when (dex-if-ltz last) (java-return -1))
    (let* ((i (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" last
                (dex-sub-int (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I") 1))))
      (java-loop ((dex-if-ge i (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" start 0))
                  (setq i (dex-sub-int i 1)))
        (when (dex-if-eq (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C" i) ch)
          (java-return i))))
    (java-return -1))
  (:method "indexOf" "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)I" (s needle) (:public :static)
    (java-return (dex-invoke-static :self "indexOf" "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;II)I" s
                   needle 0 (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I"))))
  (:method "indexOf" "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;I)I" (s needle start) (:public :static)
    (java-return (dex-invoke-static :self "indexOf" "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;II)I" s
                   needle start (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I"))))
  (:method "indexOf" "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;II)I" (s needle start end)
      (:public :static)
    (let ((n (dex-invoke-interface needle "Ljava/lang/CharSequence;" "length" "()I")))
      (when (dex-if-eqz n) (java-return start))
      (setq end (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" end
                  (dex-invoke-interface s "Ljava/lang/CharSequence;" "length" "()I")))
      (let* ((i (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" start 0)))
        (block break-1
          (loop
            (unless (dex-if-le (dex-add-int i n) end) (return-from break-1))
            (block continue-2
              (progn
                (let* ((k 0))
                  (java-loop ((dex-if-lt k n) (setq k (dex-add-int k 1)))
                    (when (dex-if-ne
                            (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C"
                              (dex-add-int i k)) (dex-invoke-interface needle "Ljava/lang/CharSequence;"
                                                   "charAt" "(I)C" k))
                      (return-from continue-2))))
                (java-return i)))
            (setq i (dex-add-int i 1)))))
      (java-return -1)))
  (:method "getOffsetAfter" "(Ljava/lang/CharSequence;I)I" (text offset) (:public :static)
    :form
    (let ((sp 0))
      (block method
        (let ((len (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I")))
          (when (dex-if-ge offset len) (java-return len))
          (setq offset (dex-add-int offset (if (and
                                                 (and
                                                   (dex-if-nez (dex-invoke-static "Ljava/lang/Character;"
                                                                 "isHighSurrogate" "(C)Z"
                                                                 (dex-invoke-interface text
                                                                   "Ljava/lang/CharSequence;" "charAt" "(I)C"
                                                                   offset)))
                                                   (dex-if-lt (dex-add-int offset 1) len))
                                                 (dex-if-nez (dex-invoke-static "Ljava/lang/Character;"
                                                               "isLowSurrogate" "(C)Z"
                                                               (dex-invoke-interface text
                                                                 "Ljava/lang/CharSequence;" "charAt" "(I)C"
                                                                 (dex-add-int offset 1)))))
                                             2
                                             1)))
          (when (java-instance sp "Landroid/text/Spanned;" text)
            (java-for-each (r "[Landroid/text/style/ReplacementSpan;"
                             (dex-check-cast "[Landroid/text/style/ReplacementSpan;"
                               (dex-invoke-interface sp "Landroid/text/Spanned;" "getSpans"
                                 "(IILjava/lang/Class;)[Ljava/lang/Object;" offset offset
                                 (dex-const-class "Landroid/text/style/ReplacementSpan;"))))
              (let ((a (dex-invoke-interface sp "Landroid/text/Spanned;" "getSpanStart"
                         "(Ljava/lang/Object;)I" r)))
                (let ((b (dex-invoke-interface sp "Landroid/text/Spanned;" "getSpanEnd"
                           "(Ljava/lang/Object;)I" r)))
                  (when (and (dex-if-lt a offset) (dex-if-gt b offset)) (setq offset b))))))
          (java-return offset)))))
  (:method "getOffsetBefore" "(Ljava/lang/CharSequence;I)I" (text offset) (:public :static)
    :form
    (let ((sp 0))
      (block method
        (when (dex-if-lez offset) (java-return 0))
        (when (dex-if-eq offset 1) (java-return 0))
        (setq offset (dex-sub-int offset (if (and
                                               (dex-if-nez (dex-invoke-static "Ljava/lang/Character;"
                                                             "isLowSurrogate" "(C)Z"
                                                             (dex-invoke-interface text
                                                               "Ljava/lang/CharSequence;" "charAt" "(I)C"
                                                               (dex-sub-int offset 1))))
                                               (dex-if-nez (dex-invoke-static "Ljava/lang/Character;"
                                                             "isHighSurrogate" "(C)Z"
                                                             (dex-invoke-interface text
                                                               "Ljava/lang/CharSequence;" "charAt" "(I)C"
                                                               (dex-sub-int offset 2)))))
                                           2
                                           1)))
        (when (java-instance sp "Landroid/text/Spanned;" text)
          (java-for-each (r "[Landroid/text/style/ReplacementSpan;"
                           (dex-check-cast "[Landroid/text/style/ReplacementSpan;"
                             (dex-invoke-interface sp "Landroid/text/Spanned;" "getSpans"
                               "(IILjava/lang/Class;)[Ljava/lang/Object;" offset offset
                               (dex-const-class "Landroid/text/style/ReplacementSpan;"))))
            (let ((a (dex-invoke-interface sp "Landroid/text/Spanned;" "getSpanStart" "(Ljava/lang/Object;)I"
                       r)))
              (let ((b (dex-invoke-interface sp "Landroid/text/Spanned;" "getSpanEnd" "(Ljava/lang/Object;)I"
                         r)))
                (when (and (dex-if-lt a offset) (dex-if-gt b offset)) (setq offset a))))))
        (java-return offset))))
  (:method "stringOrSpannedString" "(Ljava/lang/CharSequence;)Ljava/lang/CharSequence;" (source)
      (:public :static)
    (when (dex-if-eqz source) (java-return 0))
    (when (dex-if-nez (dex-instance-of source "Landroid/text/SpannedString;")) (java-return source))
    (when (dex-if-nez (dex-instance-of source "Landroid/text/Spanned;"))
      (java-return (java-new "Landroid/text/SpannedString;" "(Ljava/lang/CharSequence;)V" source)))
    (java-return (dex-invoke-interface source "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")))
  (:method "htmlEncode" "(Ljava/lang/String;)Ljava/lang/String;" (s) (:public :static)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (java-for-each (c "[C" (dex-invoke-virtual s "Ljava/lang/String;" "toCharArray" "()[C"))
        (block break-3
          (let ((%switch-4 c))
            (tagbody
              (dex-sparse-switch %switch-4 ((60) case-5) ((62) case-6) ((38) case-7) ((39) case-8)
                ((34) case-9) (:default case-10))
              case-5
              (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&lt;"))
              (return-from break-3)
              case-6
              (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&gt;"))
              (return-from break-3)
              case-7
              (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&amp;"))
              (return-from break-3)
              case-8
              (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&#39;"))
              (return-from break-3)
              case-9
              (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "&quot;"))
              (return-from break-3)
              case-10
              (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" c)
              (return-from break-3)))))
      (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
  (:method "getLayoutDirectionFromLocale" "(Ljava/util/Locale;)I" (locale) (:public :static)
    (when (dex-if-eqz locale) (java-return 0))
    (let ((d (dex-invoke-static "Ljava/lang/Character;" "getDirectionality" "(I)B"
               (dex-invoke-static "Ljava/lang/Character;" "codePointAt" "(Ljava/lang/CharSequence;I)I"
                 (java-string
                   ("Ljava/lang/String;" (dex-invoke-virtual locale "Ljava/util/Locale;" "getDisplayName"
                                           "(Ljava/util/Locale;)Ljava/lang/String;" locale)) " ") 0))))
      (let ((lang (dex-invoke-virtual locale "Ljava/util/Locale;" "getLanguage" "()Ljava/lang/String;")))
        (java-return (if (or
                           (or
                             (or
                               (or
                                 (or
                                   (dex-if-nez (dex-invoke-virtual lang "Ljava/lang/String;" "equals"
                                                 "(Ljava/lang/Object;)Z" (dex-const-string "ar")))
                                   (dex-if-nez (dex-invoke-virtual lang "Ljava/lang/String;" "equals"
                                                 "(Ljava/lang/Object;)Z" (dex-const-string "fa"))))
                                 (dex-if-nez (dex-invoke-virtual lang "Ljava/lang/String;" "equals"
                                               "(Ljava/lang/Object;)Z" (dex-const-string "he"))))
                               (dex-if-nez (dex-invoke-virtual lang "Ljava/lang/String;" "equals"
                                             "(Ljava/lang/Object;)Z" (dex-const-string "iw"))))
                             (dex-if-nez (dex-invoke-virtual lang "Ljava/lang/String;" "equals"
                                           "(Ljava/lang/Object;)Z" (dex-const-string "ur"))))
                           (dex-if-eq d (dex-sget-byte "Ljava/lang/Character;"
                                          "DIRECTIONALITY_RIGHT_TO_LEFT_ARABIC" "B")))
                       1
                       0)))))
  (:method "ellipsize"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;FLandroid/text/TextUtils$TruncateAt;)Ljava/lang/CharSequence;"
      (text p avail where) (:public :static)
    (java-return (dex-invoke-static :self "ellipsize"
                   "(Ljava/lang/CharSequence;Landroid/text/TextPaint;FLandroid/text/TextUtils$TruncateAt;ZLandroid/text/TextUtils$EllipsizeCallback;)Ljava/lang/CharSequence;"
                   text p avail where 0 0)))
  (:method "ellipsize"
      "(Ljava/lang/CharSequence;Landroid/text/TextPaint;FLandroid/text/TextUtils$TruncateAt;ZLandroid/text/TextUtils$EllipsizeCallback;)Ljava/lang/CharSequence;"
      (text paint avail where preserve-length callback) (:public :static)
    (when (dex-if-lez (dex-cmpg-float
                        (dex-invoke-virtual paint "Landroid/text/TextPaint;" "measureText"
                          "(Ljava/lang/CharSequence;II)F" text 0
                          (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I")) avail))
      (java-return text))
    (let ((e (dex-const-string (dex-utf16 8230))))
      (let ((end (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I")))
        (java-loop ((and
                      (dex-if-gtz end)
                      (dex-if-gtz (dex-cmpl-float
                                    (dex-add-float
                                      (dex-invoke-virtual paint "Landroid/text/TextPaint;" "measureText"
                                        "(Ljava/lang/CharSequence;II)F" text 0 end)
                                      (dex-invoke-virtual paint "Landroid/text/TextPaint;" "measureText"
                                        "(Ljava/lang/String;)F" e)) avail))))
          (setq end (dex-sub-int end 1)))
        (java-return (java-string
                       ("Ljava/lang/CharSequence;"
                         (dex-invoke-interface text "Ljava/lang/CharSequence;" "subSequence"
                           "(II)Ljava/lang/CharSequence;" 0 end)) ("Ljava/lang/String;" e))))))
  (:method "getCapsMode" "(Ljava/lang/CharSequence;II)I" (cs off req-modes) (:public :static) (java-return 0))
  (:method "writeToParcel" "(Ljava/lang/CharSequence;Landroid/os/Parcel;I)V" (cs p parcelable-flags)
      (:public :static)
    (dex-invoke-virtual p "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" cs))
  (:method "nullIfEmpty" "(Ljava/lang/String;)Ljava/lang/String;" (str) (:public :static)
    (java-return (if (dex-if-nez (dex-invoke-static :self "isEmpty" "(Ljava/lang/CharSequence;)Z" str)) 0 str)))
  (:method "emptyIfNull" "(Ljava/lang/String;)Ljava/lang/String;" (str) (:public :static)
    (java-return (if (dex-if-eqz str) (dex-const-string "") str)))
  (:method "trimToSize" "(Ljava/lang/CharSequence;I)Ljava/lang/CharSequence;" (text size) (:public :static)
    (java-return (if (or
                       (dex-if-eqz text)
                       (dex-if-le (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I") size))
                   text
                   (dex-invoke-interface text "Ljava/lang/CharSequence;" "subSequence"
                     "(II)Ljava/lang/CharSequence;" 0 size))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CHAR_SEQUENCE_CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/text/TextUtils$1;" "()V"))))
(java-class "Landroid/text/TextUtils$TruncateAt;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/text/TextUtils.java"
    :outer "Landroid/text/TextUtils;")
  (:field "START" "Landroid/text/TextUtils$TruncateAt;" (:public :static :final :enum))
  (:field "MIDDLE" "Landroid/text/TextUtils$TruncateAt;" (:public :static :final :enum))
  (:field "END" "Landroid/text/TextUtils$TruncateAt;" (:public :static :final :enum))
  (:field "MARQUEE" "Landroid/text/TextUtils$TruncateAt;" (:public :static :final :enum))
  (:field "END_SMALL" "Landroid/text/TextUtils$TruncateAt;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/text/TextUtils$TruncateAt;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/text/TextUtils$TruncateAt;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/text/TextUtils$TruncateAt;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/text/TextUtils$TruncateAt;")
        "[Landroid/text/TextUtils$TruncateAt;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/text/TextUtils$TruncateAt;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "START"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "START") 0))
    (dex-sput-object :self "MIDDLE"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "MIDDLE") 1))
    (dex-sput-object :self "END" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "END") 2))
    (dex-sput-object :self "MARQUEE"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "MARQUEE") 3))
    (dex-sput-object :self "END_SMALL"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "END_SMALL") 4))
    (let ((%values (dex-new-array "[Landroid/text/TextUtils$TruncateAt;" 5)))
      (dex-aput-object %values 0 (dex-sget-object :self "START" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "MIDDLE" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "END" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "MARQUEE" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "END_SMALL" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/text/TextUtils$TruncateAt;" %values))))
(java-class "Landroid/text/TextUtils$EllipsizeCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/text/TextUtils.java" :outer "Landroid/text/TextUtils;")
  (:method "ellipsized" "(II)V" (start end) (:public :abstract)))
(java-class "Landroid/text/TextUtils$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/text/TextUtils.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Ljava/lang/CharSequence;" (p) (:public)
    (java-return (dex-check-cast "Ljava/lang/CharSequence;"
                   (dex-invoke-virtual p "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Ljava/lang/CharSequence;" (size) (:public)
    (java-return (dex-new-array "[Ljava/lang/CharSequence;" size))))
(java-class "Landroid/text/TextWatcher;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/NoCopySpan;")
    :access (:public :abstract :interface) :source "android/text/TextWatcher.java")
  (:method "beforeTextChanged" "(Ljava/lang/CharSequence;III)V" (s start count after) (:public :abstract))
  (:method "onTextChanged" "(Ljava/lang/CharSequence;III)V" (s start before count) (:public :abstract))
  (:method "afterTextChanged" "(Landroid/text/Editable;)V" (s) (:public :abstract)))
(java-class "Landroid/text/format/DateFormat;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/text/format/DateFormat.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "format" "(Ljava/lang/CharSequence;Ljava/util/Date;)Ljava/lang/CharSequence;" (in-format in-date)
      (:public :static)
    (java-return (dex-invoke-virtual
                   (java-new "Ljava/text/SimpleDateFormat;" "(Ljava/lang/String;)V"
                     (dex-invoke-interface in-format "Ljava/lang/CharSequence;" "toString"
                       "()Ljava/lang/String;")) "Ljava/text/SimpleDateFormat;" "format"
                   "(Ljava/util/Date;)Ljava/lang/String;" in-date)))
  (:method "format" "(Ljava/lang/CharSequence;J)Ljava/lang/CharSequence;" (in-format in-time-in-millis)
      (:public :static)
    (java-return (dex-invoke-static :self "format"
                   "(Ljava/lang/CharSequence;Ljava/util/Date;)Ljava/lang/CharSequence;" in-format
                   (java-new "Ljava/util/Date;" "(J)V" in-time-in-millis))))
  (:method "format" "(Ljava/lang/CharSequence;Ljava/util/Calendar;)Ljava/lang/CharSequence;"
      (in-format in-date) (:public :static)
    (java-return (dex-invoke-static :self "format"
                   "(Ljava/lang/CharSequence;Ljava/util/Date;)Ljava/lang/CharSequence;" in-format
                   (dex-invoke-virtual in-date "Ljava/util/Calendar;" "getTime" "()Ljava/util/Date;"))))
  (:method "is24HourFormat" "(Landroid/content/Context;)Z" (context) (:public :static) (java-return 1))
  (:method "getDateFormat" "(Landroid/content/Context;)Ljava/text/DateFormat;" (context) (:public :static)
    (java-return (dex-invoke-static "Ljava/text/DateFormat;" "getDateInstance" "(I)Ljava/text/DateFormat;"
                   (dex-sget "Ljava/text/DateFormat;" "SHORT" "I"))))
  (:method "getTimeFormat" "(Landroid/content/Context;)Ljava/text/DateFormat;" (context) (:public :static)
    (java-return (dex-invoke-static "Ljava/text/DateFormat;" "getTimeInstance" "(I)Ljava/text/DateFormat;"
                   (dex-sget "Ljava/text/DateFormat;" "SHORT" "I"))))
  (:method "getBestDateTimePattern" "(Ljava/util/Locale;Ljava/lang/String;)Ljava/lang/String;"
      (locale skeleton) (:public :static)
    (java-return skeleton)))
(java-class "Landroid/text/format/DateUtils;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/text/format/DateUtils.java")
  (:field "SECOND_IN_MILLIS" "J" (:public :static :final) 1000)
  (:field "MINUTE_IN_MILLIS" "J" (:public :static :final) 60000)
  (:field "HOUR_IN_MILLIS" "J" (:public :static :final) 3600000)
  (:field "DAY_IN_MILLIS" "J" (:public :static :final) 86400000)
  (:field "WEEK_IN_MILLIS" "J" (:public :static :final) 604800000)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isToday" "(J)Z" (when) (:public :static)
    (let ((z (dex-invoke-static "Ljava/time/ZoneId;" "systemDefault" "()Ljava/time/ZoneId;")))
      (java-return (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-static "Ljava/time/Instant;" "ofEpochMilli" "(J)Ljava/time/Instant;" when)
                         "Ljava/time/Instant;" "atZone" "(Ljava/time/ZoneId;)Ljava/time/ZonedDateTime;" z)
                       "Ljava/time/ZonedDateTime;" "toLocalDate" "()Ljava/time/LocalDate;")
                     "Ljava/time/LocalDate;" "equals" "(Ljava/lang/Object;)Z"
                     (dex-invoke-static "Ljava/time/LocalDate;" "now"
                       "(Ljava/time/ZoneId;)Ljava/time/LocalDate;" z)))))
  (:method "getRelativeTimeSpanString" "(JJJ)Ljava/lang/CharSequence;" (time now min-resolution)
      (:public :static)
    (let ((d (dex-sub-long now time)))
      (let ((a (dex-invoke-static "Ljava/lang/Math;" "abs" "(J)J" d)))
        (let ((unit 0))
          (let ((n 0))
            (if (and
                  (dex-if-ltz (dex-cmp-long a (dex-sget-wide :self "MINUTE_IN_MILLIS" "J")))
                  (dex-if-ltz (dex-cmp-long min-resolution (dex-sget-wide :self "MINUTE_IN_MILLIS" "J"))))
              (progn
                (setq n (dex-div-long a (dex-sget-wide :self "SECOND_IN_MILLIS" "J")))
                (setq unit (if (dex-if-eqz (dex-cmp-long n (dex-int-to-long 1)))
                             (dex-const-string "second")
                             (dex-const-string "seconds"))))
              (if (and
                    (dex-if-ltz (dex-cmp-long a (dex-sget-wide :self "HOUR_IN_MILLIS" "J")))
                    (dex-if-ltz (dex-cmp-long min-resolution (dex-sget-wide :self "HOUR_IN_MILLIS" "J"))))
                (progn
                  (setq n (dex-div-long a (dex-sget-wide :self "MINUTE_IN_MILLIS" "J")))
                  (setq unit (if (dex-if-eqz (dex-cmp-long n (dex-int-to-long 1)))
                               (dex-const-string "minute")
                               (dex-const-string "minutes"))))
                (if (and
                      (dex-if-ltz (dex-cmp-long a (dex-sget-wide :self "DAY_IN_MILLIS" "J")))
                      (dex-if-ltz (dex-cmp-long min-resolution (dex-sget-wide :self "DAY_IN_MILLIS" "J"))))
                  (progn
                    (setq n (dex-div-long a (dex-sget-wide :self "HOUR_IN_MILLIS" "J")))
                    (setq unit (if (dex-if-eqz (dex-cmp-long n (dex-int-to-long 1)))
                                 (dex-const-string "hour")
                                 (dex-const-string "hours"))))
                  (if (dex-if-ltz (dex-cmp-long a (dex-sget-wide :self "WEEK_IN_MILLIS" "J")))
                    (progn
                      (setq n (dex-div-long a (dex-sget-wide :self "DAY_IN_MILLIS" "J")))
                      (when (dex-if-eqz (dex-cmp-long n (dex-int-to-long 1)))
                        (java-return (if (dex-if-gez (dex-cmp-long d (dex-int-to-long 0)))
                                       (dex-const-string "Yesterday")
                                       (dex-const-string "Tomorrow"))))
                      (setq unit (dex-const-string "days")))
                    (java-return (dex-invoke-virtual
                                   (dex-invoke-static "Ljava/text/DateFormat;" "getDateInstance"
                                     "(I)Ljava/text/DateFormat;"
                                     (dex-sget "Ljava/text/DateFormat;" "MEDIUM" "I"))
                                   "Ljava/text/DateFormat;" "format" "(Ljava/util/Date;)Ljava/lang/String;"
                                   (java-new "Ljava/util/Date;" "(J)V" time)))))))
            (java-return (if (dex-if-gez (dex-cmp-long d (dex-int-to-long 0)))
                           (java-string ("J" n) " " ("Ljava/lang/String;" unit) " ago")
                           (java-string "In " ("J" n) " " ("Ljava/lang/String;" unit)))))))))
  (:method "getRelativeTimeSpanString" "(J)Ljava/lang/CharSequence;" (start-time) (:public :static)
    (java-return (dex-invoke-static :self "getRelativeTimeSpanString" "(JJJ)Ljava/lang/CharSequence;"
                   start-time (dex-invoke-static "Ljava/lang/System;" "currentTimeMillis" "()J")
                   (dex-sget-wide :self "MINUTE_IN_MILLIS" "J"))))
  (:method "formatElapsedTime" "(J)Ljava/lang/String;" (elapsed-seconds) (:public :static)
    (let ((h (dex-div-long elapsed-seconds (dex-int-to-long 3600))))
      (let ((m (dex-rem-long (dex-div-long elapsed-seconds (dex-int-to-long 60)) (dex-int-to-long 60))))
        (let ((s (dex-rem-long elapsed-seconds (dex-int-to-long 60))))
          (java-return (if (dex-if-gtz (dex-cmp-long h (dex-int-to-long 0)))
                         (dex-invoke-static "Ljava/lang/String;" "format"
                           "(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                           (dex-const-string "%d:%02d:%02d")
                           (java-array "[Ljava/lang/Object;"
                             (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" h)
                             (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" m)
                             (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" s)))
                         (dex-invoke-static "Ljava/lang/String;" "format"
                           "(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                           (dex-const-string "%02d:%02d")
                           (java-array "[Ljava/lang/Object;"
                             (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" m)
                             (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" s))))))))))
(java-class "Landroid/text/format/Formatter;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/text/format/Formatter.java")
  (:field "UNITS" "[Ljava/lang/String;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "formatFileSize" "(Landroid/content/Context;J)Ljava/lang/String;" (context size-bytes)
      (:public :static)
    (java-return (dex-invoke-static :self "format" "(Landroid/content/Context;JZ)Ljava/lang/String;" context
                   size-bytes 0)))
  (:method "formatShortFileSize" "(Landroid/content/Context;J)Ljava/lang/String;" (context size-bytes)
      (:public :static)
    (java-return (dex-invoke-static :self "format" "(Landroid/content/Context;JZ)Ljava/lang/String;" context
                   size-bytes 1)))
  (:method "formatIpAddress" "(I)Ljava/lang/String;" (ipv4-address) (:public :static)
    (java-return (java-string ("I" (dex-and-int ipv4-address 255)) "."
                   ("I" (dex-and-int (dex-shr-int ipv4-address 8) 255)) "."
                   ("I" (dex-and-int (dex-shr-int ipv4-address 16) 255)) "."
                   ("I" (dex-and-int (dex-ushr-int ipv4-address 24) 255)))))
  (:method "format" "(Landroid/content/Context;JZ)Ljava/lang/String;" (context size-bytes shorter)
      (:private :static)
    (when (dex-if-eqz context) (java-return (dex-const-string "")))
    (let ((negative (b2i (dex-if-ltz (dex-cmp-long size-bytes (dex-int-to-long 0))))))
      (let ((result (if (dex-if-nez negative)
                      (dex-neg-double (dex-long-to-double size-bytes))
                      (dex-long-to-double size-bytes))))
        (let ((unit 0))
          (java-loop ((and
                        (dex-if-gtz (dex-cmpl-double result (dex-int-to-double 900)))
                        (dex-if-lt unit (dex-sub-int
                                          (dex-array-length (dex-sget-object :self "UNITS"
                                                              "[Ljava/lang/String;")) 1))))
            (setq result (dex-div-double result (dex-int-to-double 1000)))
            (setq unit (dex-add-int unit 1)))
          (let ((number 0))
            (if (or (dex-if-eqz unit) (dex-if-gez (dex-cmpl-double result (dex-int-to-double 100))))
              (setq number (dex-invoke-static "Ljava/lang/String;" "format"
                             "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                             (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;")
                             (dex-const-string "%.0f")
                             (java-array "[Ljava/lang/Object;"
                               (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
                                 result))))
              (if (dex-if-ltz (dex-cmpg-double result (dex-int-to-double 1)))
                (setq number (dex-invoke-static "Ljava/lang/String;" "format"
                               "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                               (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;")
                               (dex-const-string "%.2f")
                               (java-array "[Ljava/lang/Object;"
                                 (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
                                   result))))
                (if (dex-if-ltz (dex-cmpg-double result (dex-int-to-double 10)))
                  (setq number (dex-invoke-static "Ljava/lang/String;" "format"
                                 "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                                 (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;")
                                 (if (dex-if-nez shorter) (dex-const-string "%.1f") (dex-const-string "%.2f"))
                                 (java-array "[Ljava/lang/Object;"
                                   (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
                                     result))))
                  (setq number (dex-invoke-static "Ljava/lang/String;" "format"
                                 "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                                 (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;")
                                 (if (dex-if-nez shorter) (dex-const-string "%.0f") (dex-const-string "%.2f"))
                                 (java-array "[Ljava/lang/Object;"
                                   (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
                                     result)))))))
            (java-return (java-string
                           ("Ljava/lang/String;" (if (dex-if-nez negative)
                                                   (dex-const-string "-")
                                                   (dex-const-string ""))) ("Ljava/lang/String;" number) " "
                           ("Ljava/lang/String;" (dex-aget-object
                                                   (dex-sget-object :self "UNITS" "[Ljava/lang/String;") unit)))))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "UNITS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "B") (dex-const-string "kB") (dex-const-string "MB")
        (dex-const-string "GB") (dex-const-string "TB") (dex-const-string "PB")))))
(java-class "Landroid/text/method/BaseKeyListener;"
  (:super "Landroid/text/method/MetaKeyKeyListener;" :interfaces ("Landroid/text/method/KeyListener;")
    :access (:public :abstract) :source "android/text/method/BaseKeyListener.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/method/MetaKeyKeyListener;" "<init>" "()V"))
  (:method "backspace" "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z"
      (view content key-code event) (:public)
    (java-return (dex-invoke-static :self "delete" "(Landroid/text/Editable;Z)Z" content 0)))
  (:method "forwardDelete" "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z"
      (view content key-code event) (:public)
    (java-return (dex-invoke-static :self "delete" "(Landroid/text/Editable;Z)Z" content 1)))
  (:method "delete" "(Landroid/text/Editable;Z)Z" (content forward) (:private :static)
    (let ((a (dex-invoke-static "Landroid/text/Selection;" "getSelectionStart" "(Ljava/lang/CharSequence;)I"
               content)))
      (let ((b (dex-invoke-static "Landroid/text/Selection;" "getSelectionEnd" "(Ljava/lang/CharSequence;)I"
                 content)))
        (when (or (dex-if-ltz a) (dex-if-ltz b)) (java-return 0))
        (let ((start (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" a b)))
          (let ((end (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" a b)))
            (when (dex-if-eq start end)
              (progn
                (if (dex-if-nez forward)
                  (setq end (dex-invoke-static "Landroid/text/TextUtils;" "getOffsetAfter"
                              "(Ljava/lang/CharSequence;I)I" content start))
                  (setq start (dex-invoke-static "Landroid/text/TextUtils;" "getOffsetBefore"
                                "(Ljava/lang/CharSequence;I)I" content start)))
                (when (dex-if-eq start end) (java-return 0))))
            (dex-invoke-interface content "Landroid/text/Editable;" "delete" "(II)Landroid/text/Editable;"
              start end)
            (java-return 1))))))
  (:method "onKeyDown" "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z"
      (view content key-code event) (:public)
    (let ((handled 0))
      (if (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_DEL" "I"))
        (setq handled (dex-invoke-virtual this :self "backspace"
                        "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z" view content
                        key-code event))
        (if (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_FORWARD_DEL" "I"))
          (setq handled (dex-invoke-virtual this :self "forwardDelete"
                          "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z" view content
                          key-code event))
          (java-return (dex-invoke-super this "Landroid/text/method/MetaKeyKeyListener;" "onKeyDown"
                         "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z" view content
                         key-code event))))
      (when (dex-if-nez handled)
        (dex-invoke-static "Landroid/text/method/MetaKeyKeyListener;" "adjustMetaAfterKeypress"
          "(Landroid/text/Spannable;)V" content))
      (java-return handled)))
  (:method "onKeyOther" "(Landroid/view/View;Landroid/text/Editable;Landroid/view/KeyEvent;)Z"
      (view content event) (:public)
    (java-return 0)))
(java-class "Landroid/text/method/KeyListener;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/text/method/KeyListener.java")
  (:method "getInputType" "()I" () (:public :abstract))
  (:method "onKeyDown" "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z"
      (view text key-code event) (:public :abstract))
  (:method "onKeyUp" "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z"
      (view text key-code event) (:public :abstract))
  (:method "onKeyOther" "(Landroid/view/View;Landroid/text/Editable;Landroid/view/KeyEvent;)Z"
      (view text event) (:public :abstract))
  (:method "clearMetaKeyState" "(Landroid/view/View;Landroid/text/Editable;I)V" (view content states)
      (:public :abstract)))
(java-class "Landroid/text/method/LinkMovementMethod;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/method/MovementMethod;") :access (:public)
    :source "android/text/method/LinkMovementMethod.java")
  (:field "INSTANCE" "Landroid/text/method/LinkMovementMethod;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/text/method/MovementMethod;" () (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
(java-class "Landroid/text/method/MetaKeyKeyListener;"
  (:super "Ljava/lang/Object;" :access (:public :abstract)
    :source "android/text/method/MetaKeyKeyListener.java")
  (:field "META_SHIFT_ON" "I" (:public :static :final) 1)
  (:field "META_ALT_ON" "I" (:public :static :final) 2)
  (:field "META_SYM_ON" "I" (:public :static :final) 4)
  (:field "META_CAP_LOCKED" "I" (:public :static :final) 256)
  (:field "META_ALT_LOCKED" "I" (:public :static :final) 512)
  (:field "META_SYM_LOCKED" "I" (:public :static :final) 1024)
  (:field "CAP" "Ljava/lang/Object;" (:private :static :final))
  (:field "ALT" "Ljava/lang/Object;" (:private :static :final))
  (:field "SYM" "Ljava/lang/Object;" (:private :static :final))
  (:field "PRESSED" "I" (:private :static :final) 16777233)
  (:field "RELEASED" "I" (:private :static :final) 33554449)
  (:field "USED" "I" (:private :static :final) 50331665)
  (:field "LOCKED" "I" (:private :static :final) 67108881)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "state" "(Ljava/lang/CharSequence;Ljava/lang/Object;II)I" (text what on locked) (:private :static)
    :form
    (let ((sp 0))
      (block method
        (when (not (java-instance sp "Landroid/text/Spanned;" text)) (java-return 0))
        (let ((flags (dex-invoke-interface sp "Landroid/text/Spanned;" "getSpanFlags" "(Ljava/lang/Object;)I"
                       what)))
          (java-return (if (dex-if-eq flags (dex-sget :self "LOCKED" "I"))
                         locked
                         (if (dex-if-nez flags) on 0)))))))
  (:method "getMetaState" "(Ljava/lang/CharSequence;)I" (text) (:public :static :final)
    (java-return (dex-or-int
                   (dex-or-int
                     (dex-invoke-static :self "state" "(Ljava/lang/CharSequence;Ljava/lang/Object;II)I" text
                       (dex-sget-object :self "CAP" "Ljava/lang/Object;") (dex-sget :self "META_SHIFT_ON" "I")
                       (dex-sget :self "META_CAP_LOCKED" "I"))
                     (dex-invoke-static :self "state" "(Ljava/lang/CharSequence;Ljava/lang/Object;II)I" text
                       (dex-sget-object :self "ALT" "Ljava/lang/Object;") (dex-sget :self "META_ALT_ON" "I")
                       (dex-sget :self "META_ALT_LOCKED" "I")))
                   (dex-invoke-static :self "state" "(Ljava/lang/CharSequence;Ljava/lang/Object;II)I" text
                     (dex-sget-object :self "SYM" "Ljava/lang/Object;") (dex-sget :self "META_SYM_ON" "I")
                     (dex-sget :self "META_SYM_LOCKED" "I")))))
  (:method "getMetaState" "(Ljava/lang/CharSequence;Landroid/view/KeyEvent;)I" (text event)
      (:public :static :final)
    (let ((meta (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getMetaState" "()I")))
      (java-return (if (dex-if-nez (dex-instance-of text "Landroid/text/Spanned;"))
                     (dex-or-int meta (dex-invoke-static :self "getMetaState" "(Ljava/lang/CharSequence;)I"
                                        text))
                     meta))))
  (:method "getMetaState" "(Ljava/lang/CharSequence;I)I" (text meta) (:public :static :final)
    (block break-1
      (let ((%switch-2 meta))
        (tagbody
          (dex-sparse-switch %switch-2 ((1) case-3) ((2) case-4) ((4) case-5) (:default case-6))
          case-3
          (java-return (dex-invoke-static :self "state" "(Ljava/lang/CharSequence;Ljava/lang/Object;II)I" text
                         (dex-sget-object :self "CAP" "Ljava/lang/Object;") 1 2))
          case-4
          (java-return (dex-invoke-static :self "state" "(Ljava/lang/CharSequence;Ljava/lang/Object;II)I" text
                         (dex-sget-object :self "ALT" "Ljava/lang/Object;") 1 2))
          case-5
          (java-return (dex-invoke-static :self "state" "(Ljava/lang/CharSequence;Ljava/lang/Object;II)I" text
                         (dex-sget-object :self "SYM" "Ljava/lang/Object;") 1 2))
          case-6
          (java-return 0)))))
  (:method "adjustMetaAfterKeypress" "(Landroid/text/Spannable;)V" (content) (:public :static)
    (dex-invoke-static :self "adjust" "(Landroid/text/Spannable;Ljava/lang/Object;)V" content
      (dex-sget-object :self "CAP" "Ljava/lang/Object;"))
    (dex-invoke-static :self "adjust" "(Landroid/text/Spannable;Ljava/lang/Object;)V" content
      (dex-sget-object :self "ALT" "Ljava/lang/Object;"))
    (dex-invoke-static :self "adjust" "(Landroid/text/Spannable;Ljava/lang/Object;)V" content
      (dex-sget-object :self "SYM" "Ljava/lang/Object;")))
  (:method "adjust" "(Landroid/text/Spannable;Ljava/lang/Object;)V" (content what) (:private :static)
    (let ((flags (dex-invoke-interface content "Landroid/text/Spannable;" "getSpanFlags"
                   "(Ljava/lang/Object;)I" what)))
      (if (dex-if-eq flags (dex-sget :self "PRESSED" "I"))
        (dex-invoke-interface content "Landroid/text/Spannable;" "setSpan" "(Ljava/lang/Object;III)V" what 0 0
          (dex-sget :self "USED" "I"))
        (when (dex-if-eq flags (dex-sget :self "RELEASED" "I"))
          (dex-invoke-interface content "Landroid/text/Spannable;" "removeSpan" "(Ljava/lang/Object;)V" what)))))
  (:method "isMetaTracker" "(Ljava/lang/CharSequence;Ljava/lang/Object;)Z" (text what) (:public :static)
    (java-return (b2i (or
                        (or
                          (dex-if-eq what (dex-sget-object :self "CAP" "Ljava/lang/Object;"))
                          (dex-if-eq what (dex-sget-object :self "ALT" "Ljava/lang/Object;")))
                        (dex-if-eq what (dex-sget-object :self "SYM" "Ljava/lang/Object;"))))))
  (:method "resetMetaState" "(Landroid/text/Spannable;)V" (text) (:public :static)
    (dex-invoke-interface text "Landroid/text/Spannable;" "removeSpan" "(Ljava/lang/Object;)V"
      (dex-sget-object :self "CAP" "Ljava/lang/Object;"))
    (dex-invoke-interface text "Landroid/text/Spannable;" "removeSpan" "(Ljava/lang/Object;)V"
      (dex-sget-object :self "ALT" "Ljava/lang/Object;"))
    (dex-invoke-interface text "Landroid/text/Spannable;" "removeSpan" "(Ljava/lang/Object;)V"
      (dex-sget-object :self "SYM" "Ljava/lang/Object;")))
  (:method "resetLockedMeta" "(Landroid/text/Spannable;)V" (content) (:protected :static)
    (java-for-each (what "[Ljava/lang/Object;"
                     (java-array "[Ljava/lang/Object;" (dex-sget-object :self "CAP" "Ljava/lang/Object;")
                       (dex-sget-object :self "ALT" "Ljava/lang/Object;")
                       (dex-sget-object :self "SYM" "Ljava/lang/Object;")))
      (when (dex-if-eq
              (dex-invoke-interface content "Landroid/text/Spannable;" "getSpanFlags" "(Ljava/lang/Object;)I"
                what) (dex-sget :self "LOCKED" "I"))
        (dex-invoke-interface content "Landroid/text/Spannable;" "removeSpan" "(Ljava/lang/Object;)V" what))))
  (:method "tracker" "(I)Ljava/lang/Object;" (key-code) (:private :static)
    (when (or
            (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_SHIFT_LEFT" "I"))
            (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_SHIFT_RIGHT" "I")))
      (java-return (dex-sget-object :self "CAP" "Ljava/lang/Object;")))
    (when (or
            (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_ALT_LEFT" "I"))
            (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_ALT_RIGHT" "I")))
      (java-return (dex-sget-object :self "ALT" "Ljava/lang/Object;")))
    (java-return (if (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_SYM" "I"))
                   (dex-sget-object :self "SYM" "Ljava/lang/Object;")
                   0)))
  (:method "onKeyDown" "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z"
      (view content key-code event) (:public)
    (let ((what (dex-invoke-static :self "tracker" "(I)Ljava/lang/Object;" key-code)))
      (when (dex-if-eqz what) (java-return 0))
      (let ((flags (dex-invoke-interface content "Landroid/text/Editable;" "getSpanFlags"
                     "(Ljava/lang/Object;)I" what)))
        (if (dex-if-eq flags (dex-sget :self "RELEASED" "I"))
          (dex-invoke-interface content "Landroid/text/Editable;" "setSpan" "(Ljava/lang/Object;III)V" what 0
            0 (dex-sget :self "LOCKED" "I"))
          (if (dex-if-eq flags (dex-sget :self "LOCKED" "I"))
            (dex-invoke-interface content "Landroid/text/Editable;" "removeSpan" "(Ljava/lang/Object;)V" what)
            (when (and
                    (dex-if-ne flags (dex-sget :self "PRESSED" "I"))
                    (dex-if-ne flags (dex-sget :self "USED" "I")))
              (dex-invoke-interface content "Landroid/text/Editable;" "setSpan" "(Ljava/lang/Object;III)V"
                what 0 0 (dex-sget :self "PRESSED" "I")))))
        (java-return 1))))
  (:method "onKeyUp" "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z"
      (view content key-code event) (:public)
    (let ((what (dex-invoke-static :self "tracker" "(I)Ljava/lang/Object;" key-code)))
      (when (dex-if-eqz what) (java-return 0))
      (let ((flags (dex-invoke-interface content "Landroid/text/Editable;" "getSpanFlags"
                     "(Ljava/lang/Object;)I" what)))
        (if (dex-if-eq flags (dex-sget :self "USED" "I"))
          (dex-invoke-interface content "Landroid/text/Editable;" "removeSpan" "(Ljava/lang/Object;)V" what)
          (when (dex-if-eq flags (dex-sget :self "PRESSED" "I"))
            (dex-invoke-interface content "Landroid/text/Editable;" "setSpan" "(Ljava/lang/Object;III)V" what
              0 0 (dex-sget :self "RELEASED" "I"))))
        (java-return 1))))
  (:method "clearMetaKeyState" "(Landroid/view/View;Landroid/text/Editable;I)V" (view content states)
      (:public)
    (dex-invoke-static :self "clearMetaKeyState" "(Landroid/text/Editable;I)V" content states))
  (:method "clearMetaKeyState" "(Landroid/text/Editable;I)V" (content states) (:public :static)
    (when (dex-if-nez (dex-and-int states (dex-sget :self "META_SHIFT_ON" "I")))
      (dex-invoke-interface content "Landroid/text/Editable;" "removeSpan" "(Ljava/lang/Object;)V"
        (dex-sget-object :self "CAP" "Ljava/lang/Object;")))
    (when (dex-if-nez (dex-and-int states (dex-sget :self "META_ALT_ON" "I")))
      (dex-invoke-interface content "Landroid/text/Editable;" "removeSpan" "(Ljava/lang/Object;)V"
        (dex-sget-object :self "ALT" "Ljava/lang/Object;")))
    (when (dex-if-nez (dex-and-int states (dex-sget :self "META_SYM_ON" "I")))
      (dex-invoke-interface content "Landroid/text/Editable;" "removeSpan" "(Ljava/lang/Object;)V"
        (dex-sget-object :self "SYM" "Ljava/lang/Object;"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CAP" "Ljava/lang/Object;" (java-new "Landroid/text/NoCopySpan$Concrete;" "()V"))
    (dex-sput-object :self "ALT" "Ljava/lang/Object;" (java-new "Landroid/text/NoCopySpan$Concrete;" "()V"))
    (dex-sput-object :self "SYM" "Ljava/lang/Object;" (java-new "Landroid/text/NoCopySpan$Concrete;" "()V"))))
(java-class "Landroid/text/method/MovementMethod;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/text/method/MovementMethod.java")
  (:method "canSelectArbitrarily" "()Z" () (:public) (java-return 0)))
(java-class "Landroid/text/method/NumberKeyListener;"
  (:super "Landroid/text/method/BaseKeyListener;" :interfaces ("Landroid/text/InputFilter;")
    :access (:public :abstract) :source "android/text/method/NumberKeyListener.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/method/BaseKeyListener;" "<init>" "()V"))
  (:method "getAcceptedChars" "()[C" () (:protected :abstract))
  (:method "lookup" "(Landroid/view/KeyEvent;Landroid/text/Spannable;)I" (event content) (:protected)
    (java-return (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getMatch" "([CI)C"
                   (dex-invoke-virtual this :self "getAcceptedChars" "()[C")
                   (dex-invoke-static "Landroid/text/method/MetaKeyKeyListener;" "getMetaState"
                     "(Ljava/lang/CharSequence;Landroid/view/KeyEvent;)I" content event))))
  (:method "ok" "([CC)Z" (accept c) (:protected :static)
    (java-for-each (a "[C" accept) (when (dex-if-eq a c) (java-return 1)))
    (java-return 0))
  (:method "filter" "(Ljava/lang/CharSequence;IILandroid/text/Spanned;II)Ljava/lang/CharSequence;"
      (source start end dest dstart dend) (:public)
    (let ((accept (dex-invoke-virtual this :self "getAcceptedChars" "()[C")))
      (let ((i start))
        (java-loop ((and
                      (dex-if-lt i end)
                      (dex-if-nez (dex-invoke-static :self "ok" "([CC)Z" accept
                                    (dex-invoke-interface source "Ljava/lang/CharSequence;" "charAt" "(I)C" i)))))
          (setq i (dex-add-int i 1)))
        (when (dex-if-eq i end) (java-return 0))
        (when (dex-if-eq (dex-sub-int end start) 1) (java-return (dex-const-string "")))
        (let ((filtered (java-new "Landroid/text/SpannableStringBuilder;" "(Ljava/lang/CharSequence;II)V"
                          source start end)))
          (let* ((k (dex-sub-int (dex-sub-int end start) 1)))
            (java-loop ((dex-if-ge k (dex-sub-int i start)) (setq k (dex-sub-int k 1)))
              (when (not (dex-if-nez (dex-invoke-static :self "ok" "([CC)Z" accept
                                       (dex-invoke-interface source "Ljava/lang/CharSequence;" "charAt" "(I)C"
                                         (dex-add-int start k)))))
                (dex-invoke-virtual filtered "Landroid/text/SpannableStringBuilder;" "delete"
                  "(II)Landroid/text/SpannableStringBuilder;" k (dex-add-int k 1)))))
          (java-return filtered)))))
  (:method "onKeyDown" "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z"
      (view content key-code event) (:public)
    (let ((a (dex-invoke-static "Landroid/text/Selection;" "getSelectionStart" "(Ljava/lang/CharSequence;)I"
               content)))
      (let ((b (dex-invoke-static "Landroid/text/Selection;" "getSelectionEnd" "(Ljava/lang/CharSequence;)I"
                 content)))
        (let ((start (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                       (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" a b))))
          (let ((end (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                       (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" a b))))
            (let ((c (if (dex-if-nez event)
                       (dex-invoke-virtual this :self "lookup"
                         "(Landroid/view/KeyEvent;Landroid/text/Spannable;)I" event content)
                       0)))
              (when (and
                      (dex-if-nez c)
                      (dex-if-nez (dex-invoke-static :self "ok" "([CC)Z"
                                    (dex-invoke-virtual this :self "getAcceptedChars" "()[C")
                                    (dex-int-to-char c))))
                (progn
                  (dex-invoke-interface content "Landroid/text/Editable;" "replace"
                    "(IILjava/lang/CharSequence;)Landroid/text/Editable;" start end
                    (dex-invoke-static "Ljava/lang/String;" "valueOf" "(C)Ljava/lang/String;"
                      (dex-int-to-char c)))
                  (dex-invoke-static "Landroid/text/method/MetaKeyKeyListener;" "adjustMetaAfterKeypress"
                    "(Landroid/text/Spannable;)V" content)
                  (java-return 1)))
              (java-return (dex-invoke-super this "Landroid/text/method/BaseKeyListener;" "onKeyDown"
                             "(Landroid/view/View;Landroid/text/Editable;ILandroid/view/KeyEvent;)Z" view
                             content key-code event)))))))))
(java-class "Landroid/text/method/PasswordTransformationMethod;"
  (:super "Ljava/lang/Object;"
    :interfaces ("Landroid/text/method/TransformationMethod;" "Landroid/text/TextWatcher;") :access (:public)
    :source "android/text/method/PasswordTransformationMethod.java")
  (:field "DOT" "C" (:private :static :final) 8226)
  (:field "instance" "Landroid/text/method/PasswordTransformationMethod;" (:private :static))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/text/method/PasswordTransformationMethod;" () (:public :static)
    (when (dex-if-eqz (dex-sget-object :self "instance" :self))
      (dex-sput-object :self "instance" :self (java-new :self "()V")))
    (java-return (dex-sget-object :self "instance" :self)))
  (:method "getTransformation" "(Ljava/lang/CharSequence;Landroid/view/View;)Ljava/lang/CharSequence;"
      (source view) (:public)
    (java-return (java-new "Landroid/text/method/PasswordTransformationMethod$Dots;"
                   "(Ljava/lang/CharSequence;)V" source)))
  (:method "onFocusChanged" "(Landroid/view/View;Ljava/lang/CharSequence;ZILandroid/graphics/Rect;)V"
      (view source-text focused direction previously-focused-rect) (:public))
  (:method "beforeTextChanged" "(Ljava/lang/CharSequence;III)V" (s start count after) (:public))
  (:method "onTextChanged" "(Ljava/lang/CharSequence;III)V" (s start before count) (:public))
  (:method "afterTextChanged" "(Landroid/text/Editable;)V" (s) (:public)))
(java-class "Landroid/text/method/PasswordTransformationMethod$Dots;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/CharSequence;" "Landroid/text/GetChars;")
    :access (:private :static :final) :source "android/text/method/PasswordTransformationMethod.java"
    :outer "Landroid/text/method/PasswordTransformationMethod;")
  (:field "source" "Ljava/lang/CharSequence;" (:private :final))
  (:method "<init>" "(Ljava/lang/CharSequence;)V" (source) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "source" "Ljava/lang/CharSequence;" source))
  (:method "length" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "source" "Ljava/lang/CharSequence;")
                   "Ljava/lang/CharSequence;" "length" "()I")))
  (:method "charAt" "(I)C" (i) (:public)
    (dex-invoke-interface (java-field "source" "Ljava/lang/CharSequence;") "Ljava/lang/CharSequence;" "charAt"
      "(I)C" i)
    (java-return (dex-sget-char "Landroid/text/method/PasswordTransformationMethod;" "DOT" "C")))
  (:method "subSequence" "(II)Ljava/lang/CharSequence;" (start end) (:public)
    (java-return (dex-invoke-virtual
                   (dex-invoke-static "Ljava/lang/String;" "valueOf" "(C)Ljava/lang/String;"
                     (dex-sget-char "Landroid/text/method/PasswordTransformationMethod;" "DOT" "C"))
                   "Ljava/lang/String;" "repeat" "(I)Ljava/lang/String;"
                   (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0 (dex-sub-int end start)))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-interface
                   (dex-invoke-virtual this :self "subSequence" "(II)Ljava/lang/CharSequence;" 0
                     (dex-invoke-virtual this :self "length" "()I")) "Ljava/lang/CharSequence;" "toString"
                   "()Ljava/lang/String;")))
  (:method "getChars" "(II[CI)V" (start end dest off) (:public)
    (dex-invoke-static "Ljava/util/Arrays;" "fill" "([CIIC)V" dest off
      (dex-sub-int (dex-add-int off end) start)
      (dex-sget-char "Landroid/text/method/PasswordTransformationMethod;" "DOT" "C"))))
(java-class "Landroid/text/method/ReplacementTransformationMethod;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/method/TransformationMethod;")
    :access (:public :abstract) :source "android/text/method/ReplacementTransformationMethod.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getOriginal" "()[C" () (:protected :abstract))
  (:method "getReplacement" "()[C" () (:protected :abstract))
  (:method "getTransformation" "(Ljava/lang/CharSequence;Landroid/view/View;)Ljava/lang/CharSequence;"
      (source v) (:public)
    (let ((original (dex-invoke-virtual this :self "getOriginal" "()[C")))
      (let ((replacement (dex-invoke-virtual this :self "getReplacement" "()[C")))
        (let ((chars (dex-invoke-virtual
                       (dex-invoke-interface source "Ljava/lang/CharSequence;" "toString"
                         "()Ljava/lang/String;") "Ljava/lang/String;" "toCharArray" "()[C")))
          (let ((changed 0))
            (let* ((i 0))
              (java-loop ((dex-if-lt i (dex-array-length chars)) (setq i (dex-add-int i 1)))
                (let* ((k 0))
                  (java-loop ((dex-if-lt k (dex-array-length original)) (setq k (dex-add-int k 1)))
                    (when (dex-if-eq (dex-aget-char chars i) (dex-aget-char original k))
                      (progn
                        (let* ((%array-5 chars) (%index-6 i))
                          (dex-aput-char %array-5 %index-6 (dex-aget-char replacement k)))
                        (setq changed 1)
                        (return-from break)))))))
            (when (not (dex-if-nez changed)) (java-return source))
            (when (not (dex-if-nez (dex-instance-of source "Landroid/text/Spanned;")))
              (java-return (java-new "Ljava/lang/String;" "([C)V" chars)))
            (let ((out (java-new "Landroid/text/SpannableStringBuilder;" "(Ljava/lang/CharSequence;)V" source)))
              (let* ((i-2 0))
                (java-loop ((dex-if-lt i-2 (dex-array-length chars)) (setq i-2 (dex-add-int i-2 1)))
                  (when (dex-if-ne (dex-aget-char chars i-2)
                          (dex-invoke-interface source "Ljava/lang/CharSequence;" "charAt" "(I)C" i-2))
                    (dex-invoke-virtual out "Landroid/text/SpannableStringBuilder;" "replace"
                      "(IILjava/lang/CharSequence;)Landroid/text/SpannableStringBuilder;" i-2
                      (dex-add-int i-2 1) (dex-invoke-static "Ljava/lang/String;" "valueOf"
                                            "(C)Ljava/lang/String;" (dex-aget-char chars i-2))))))
              (java-return out)))))))
  (:method "onFocusChanged" "(Landroid/view/View;Ljava/lang/CharSequence;ZILandroid/graphics/Rect;)V"
      (view source-text focused direction previously-focused-rect) (:public)))
(java-class "Landroid/text/method/SingleLineTransformationMethod;"
  (:super "Landroid/text/method/ReplacementTransformationMethod;" :access (:public)
    :source "android/text/method/SingleLineTransformationMethod.java")
  (:field "ORIGINAL" "[C" (:private :static :final))
  (:field "REPLACEMENT" "[C" (:private :static :final))
  (:field "instance" "Landroid/text/method/SingleLineTransformationMethod;" (:private :static))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/method/ReplacementTransformationMethod;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/text/method/SingleLineTransformationMethod;" () (:public :static)
    (when (dex-if-eqz (dex-sget-object :self "instance" :self))
      (dex-sput-object :self "instance" :self (java-new :self "()V")))
    (java-return (dex-sget-object :self "instance" :self)))
  (:method "getOriginal" "()[C" () (:protected) (java-return (dex-sget-object :self "ORIGINAL" "[C")))
  (:method "getReplacement" "()[C" () (:protected) (java-return (dex-sget-object :self "REPLACEMENT" "[C")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "ORIGINAL" "[C" (java-array "[C" 10 13))
    (dex-sput-object :self "REPLACEMENT" "[C" (java-array "[C" 32 65279))))
(java-class "Landroid/text/method/TransformationMethod;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/text/method/TransformationMethod.java")
  (:method "getTransformation" "(Ljava/lang/CharSequence;Landroid/view/View;)Ljava/lang/CharSequence;"
      (source view) (:public :abstract))
  (:method "onFocusChanged" "(Landroid/view/View;Ljava/lang/CharSequence;ZILandroid/graphics/Rect;)V"
      (view source-text focused direction previously-focused-rect) (:public :abstract)))
(java-class "Landroid/text/style/AbsoluteSizeSpan;"
  (:super "Landroid/text/style/MetricAffectingSpan;" :access (:public)
    :source "android/text/style/AbsoluteSizeSpan.java")
  (:field "size" "I" (:private :final))
  (:field "dip" "Z" (:private :final))
  (:method "<init>" "(I)V" (size) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(IZ)V" size 0))
  (:method "<init>" "(IZ)V" (size dip) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V")
    (java-set-field "size" "I" size)
    (java-set-field "dip" "Z" dip))
  (:method "getSize" "()I" () (:public) (java-return (java-field "size" "I")))
  (:method "getDip" "()Z" () (:public) (java-return (java-field "dip" "Z")))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual this :self "updateMeasureState" "(Landroid/text/TextPaint;)V" ds))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setTextSize" "(F)V"
      (if (dex-if-nez (java-field "dip" "Z"))
        (dex-mul-float (dex-int-to-float (java-field "size" "I"))
          (dex-iget ds "Landroid/text/TextPaint;" "density" "F"))
        (dex-int-to-float (java-field "size" "I"))))))
(java-class "Landroid/text/style/BackgroundColorSpan;"
  (:super "Landroid/text/style/CharacterStyle;" :interfaces ("Landroid/text/style/UpdateAppearance;")
    :access (:public) :source "android/text/style/BackgroundColorSpan.java")
  (:field "color" "I" (:private :final))
  (:method "<init>" "(I)V" (color) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/CharacterStyle;" "<init>" "()V")
    (java-set-field "color" "I" color))
  (:method "getBackgroundColor" "()I" () (:public) (java-return (java-field "color" "I")))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (tp) (:public)
    (dex-iput tp "Landroid/text/TextPaint;" "bgColor" "I" (java-field "color" "I"))))
(java-class "Landroid/text/style/CharacterStyle;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/text/style/CharacterStyle.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (tp) (:public :abstract))
  (:method "wrap" "(Landroid/text/style/CharacterStyle;)Landroid/text/style/CharacterStyle;" (cs)
      (:public :static)
    (java-return cs))
  (:method "getUnderlying" "()Landroid/text/style/CharacterStyle;" () (:public) (java-return this)))
(java-class "Landroid/text/style/ClickableSpan;"
  (:super "Landroid/text/style/CharacterStyle;" :interfaces ("Landroid/text/style/UpdateAppearance;")
    :access (:public :abstract) :source "android/text/style/ClickableSpan.java")
  (:field "nextId" "I" (:private :static))
  (:field "id" "I" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/CharacterStyle;" "<init>" "()V")
    (java-set-field "id" "I" (let* ((%old-1 (dex-sget :self "nextId" "I")) (%new-2 (dex-add-int %old-1 1)))
                               (dex-sput :self "nextId" "I" %new-2)
                               %old-1)))
  (:method "onClick" "(Landroid/view/View;)V" (widget) (:public :abstract))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setColor" "(I)V"
      (dex-iget ds "Landroid/text/TextPaint;" "linkColor" "I"))
    (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setUnderlineText" "(Z)V" 1))
  (:method "getId" "()I" () (:public) (java-return (java-field "id" "I"))))
(java-class "Landroid/text/style/DynamicDrawableSpan;"
  (:super "Landroid/text/style/ReplacementSpan;" :access (:public :abstract)
    :source "android/text/style/DynamicDrawableSpan.java")
  (:field "ALIGN_BOTTOM" "I" (:public :static :final) 0)
  (:field "ALIGN_BASELINE" "I" (:public :static :final) 1)
  (:field "ALIGN_CENTER" "I" (:public :static :final) 2)
  (:field "mVerticalAlignment" "I" (:protected :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/ReplacementSpan;" "<init>" "()V")
    (java-set-field "mVerticalAlignment" "I" (dex-sget :self "ALIGN_BOTTOM" "I")))
  (:method "<init>" "(I)V" (vertical-alignment) (:protected :constructor)
    (dex-invoke-direct this "Landroid/text/style/ReplacementSpan;" "<init>" "()V")
    (java-set-field "mVerticalAlignment" "I" vertical-alignment))
  (:method "getVerticalAlignment" "()I" () (:public) (java-return (java-field "mVerticalAlignment" "I")))
  (:method "getDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public :abstract))
  (:method "getSize"
      "(Landroid/graphics/Paint;Ljava/lang/CharSequence;IILandroid/graphics/Paint$FontMetricsInt;)I"
      (paint text start end fm) (:public)
    (let ((rect (dex-invoke-virtual
                  (dex-invoke-virtual this :self "getDrawable" "()Landroid/graphics/drawable/Drawable;")
                  "Landroid/graphics/drawable/Drawable;" "getBounds" "()Landroid/graphics/Rect;")))
      (when (dex-if-nez fm)
        (progn
          (dex-iput fm "Landroid/graphics/Paint$FontMetricsInt;" "ascent" "I"
            (dex-neg-int (dex-iget rect "Landroid/graphics/Rect;" "bottom" "I")))
          (dex-iput fm "Landroid/graphics/Paint$FontMetricsInt;" "descent" "I" 0)
          (dex-iput fm "Landroid/graphics/Paint$FontMetricsInt;" "top" "I"
            (dex-iget fm "Landroid/graphics/Paint$FontMetricsInt;" "ascent" "I"))
          (dex-iput fm "Landroid/graphics/Paint$FontMetricsInt;" "bottom" "I" 0)))
      (java-return (dex-iget rect "Landroid/graphics/Rect;" "right" "I"))))
  (:method "draw" "(Landroid/graphics/Canvas;Ljava/lang/CharSequence;IIFIIILandroid/graphics/Paint;)V"
      (canvas text start end x top y bottom paint) (:public)
    (let ((b (dex-invoke-virtual this :self "getDrawable" "()Landroid/graphics/drawable/Drawable;")))
      (let ((h (dex-invoke-virtual
                 (dex-invoke-virtual b "Landroid/graphics/drawable/Drawable;" "getBounds"
                   "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "height" "()I")))
        (let ((trans-y (dex-sub-int bottom (dex-iget
                                             (dex-invoke-virtual b "Landroid/graphics/drawable/Drawable;"
                                               "getBounds" "()Landroid/graphics/Rect;")
                                             "Landroid/graphics/Rect;" "bottom" "I"))))
          (if (dex-if-eq (java-field "mVerticalAlignment" "I") (dex-sget :self "ALIGN_BASELINE" "I"))
            (setq trans-y (dex-sub-int trans-y (dex-iget
                                                 (dex-invoke-virtual paint "Landroid/graphics/Paint;"
                                                   "getFontMetricsInt"
                                                   "()Landroid/graphics/Paint$FontMetricsInt;")
                                                 "Landroid/graphics/Paint$FontMetricsInt;" "descent" "I")))
            (when (dex-if-eq (java-field "mVerticalAlignment" "I") (dex-sget :self "ALIGN_CENTER" "I"))
              (setq trans-y (dex-sub-int (dex-add-int top (dex-div-int (dex-sub-int bottom top) 2))
                              (dex-div-int h 2)))))
          (let ((save (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "save" "()I")))
            (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "translate" "(FF)V" x
              (dex-int-to-float trans-y))
            (dex-invoke-virtual b "Landroid/graphics/drawable/Drawable;" "draw" "(Landroid/graphics/Canvas;)V"
              canvas)
            (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "restoreToCount" "(I)V" save)))))))
(java-class "Landroid/text/style/ForegroundColorSpan;"
  (:super "Landroid/text/style/CharacterStyle;" :interfaces ("Landroid/text/style/UpdateAppearance;")
    :access (:public) :source "android/text/style/ForegroundColorSpan.java")
  (:field "color" "I" (:private :final))
  (:method "<init>" "(I)V" (color) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/CharacterStyle;" "<init>" "()V")
    (java-set-field "color" "I" color))
  (:method "getForegroundColor" "()I" () (:public) (java-return (java-field "color" "I")))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (tp) (:public)
    (dex-invoke-virtual tp "Landroid/text/TextPaint;" "setColor" "(I)V" (java-field "color" "I"))))
(java-class "Landroid/text/style/ImageSpan;"
  (:super "Landroid/text/style/DynamicDrawableSpan;" :access (:public)
    :source "android/text/style/ImageSpan.java")
  (:field "drawable" "Landroid/graphics/drawable/Drawable;" (:private :final))
  (:field "source" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Landroid/graphics/drawable/Drawable;)V" (drawable) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/graphics/drawable/Drawable;I)V" drawable
      (dex-sget "Landroid/text/style/DynamicDrawableSpan;" "ALIGN_BOTTOM" "I")))
  (:method "<init>" "(Landroid/graphics/drawable/Drawable;I)V" (drawable vertical-alignment)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/graphics/drawable/Drawable;Ljava/lang/String;I)V"
      drawable 0 vertical-alignment))
  (:method "<init>" "(Landroid/graphics/drawable/Drawable;Ljava/lang/String;)V" (drawable source)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/graphics/drawable/Drawable;Ljava/lang/String;I)V"
      drawable source (dex-sget "Landroid/text/style/DynamicDrawableSpan;" "ALIGN_BOTTOM" "I")))
  (:method "<init>" "(Landroid/graphics/drawable/Drawable;Ljava/lang/String;I)V"
      (drawable source vertical-alignment) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/DynamicDrawableSpan;" "<init>" "(I)V" vertical-alignment)
    (java-set-field "drawable" "Landroid/graphics/drawable/Drawable;" drawable)
    (java-set-field "source" "Ljava/lang/String;" source))
  (:method "<init>" "(Landroid/content/Context;Landroid/graphics/Bitmap;)V" (context bitmap)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/graphics/Bitmap;I)V" context
      bitmap (dex-sget "Landroid/text/style/DynamicDrawableSpan;" "ALIGN_BOTTOM" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/graphics/Bitmap;I)V"
      (context bitmap vertical-alignment) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/graphics/drawable/Drawable;I)V"
      (dex-invoke-static :self "bitmapDrawable"
        "(Landroid/content/Context;Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Drawable;" context
        bitmap) vertical-alignment))
  (:method "bitmapDrawable"
      "(Landroid/content/Context;Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Drawable;"
      (context bitmap) (:private :static)
    (let ((d (java-new "Landroid/graphics/drawable/BitmapDrawable;"
               "(Landroid/content/res/Resources;Landroid/graphics/Bitmap;)V"
               (if (dex-if-nez context)
                 (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
                   "()Landroid/content/res/Resources;")
                 0) bitmap)))
      (dex-invoke-virtual d "Landroid/graphics/drawable/BitmapDrawable;" "setBounds" "(IIII)V" 0 0
        (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
          (dex-invoke-virtual d "Landroid/graphics/drawable/BitmapDrawable;" "getIntrinsicWidth" "()I"))
        (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
          (dex-invoke-virtual d "Landroid/graphics/drawable/BitmapDrawable;" "getIntrinsicHeight" "()I")))
      (java-return d)))
  (:method "getDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "drawable" "Landroid/graphics/drawable/Drawable;")))
  (:method "getSource" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "source" "Ljava/lang/String;"))))
(java-class "Landroid/text/style/LeadingMarginSpan;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/style/ParagraphStyle;")
    :access (:public :abstract :interface) :source "android/text/style/LeadingMarginSpan.java")
  (:method "getLeadingMargin" "(Z)I" (first) (:public :abstract))
  (:method "drawLeadingMargin"
      "(Landroid/graphics/Canvas;Landroid/graphics/Paint;IIIIILjava/lang/CharSequence;IIZLandroid/text/Layout;)V"
      (c p x dir top baseline bottom text start end first layout) (:public :abstract)))
(java-class "Landroid/text/style/LeadingMarginSpan$LeadingMarginSpan2;"
  (:super "Ljava/lang/Object;"
    :interfaces ("Landroid/text/style/LeadingMarginSpan;" "Landroid/text/style/WrapTogetherSpan;")
    :access (:public :static :abstract :interface) :source "android/text/style/LeadingMarginSpan.java"
    :outer "Landroid/text/style/LeadingMarginSpan;")
  (:method "getLeadingMarginLineCount" "()I" () (:public :abstract)))
(java-class "Landroid/text/style/LeadingMarginSpan$Standard;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/style/LeadingMarginSpan;")
    :access (:public :static) :source "android/text/style/LeadingMarginSpan.java"
    :outer "Landroid/text/style/LeadingMarginSpan;")
  (:field "first" "I" (:private :final))
  (:field "rest" "I" (:private :final))
  (:method "<init>" "(II)V" (first rest) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "first" "I" first)
    (java-set-field "rest" "I" rest))
  (:method "<init>" "(I)V" (every) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(II)V" every every))
  (:method "getLeadingMargin" "(Z)I" (first) (:public)
    (java-return (if (dex-if-nez first) (java-field "first" "I") (java-field "rest" "I"))))
  (:method "drawLeadingMargin"
      "(Landroid/graphics/Canvas;Landroid/graphics/Paint;IIIIILjava/lang/CharSequence;IIZLandroid/text/Layout;)V"
      (c p x dir top baseline bottom text start end first layout) (:public)))
(java-class "Landroid/text/style/LineHeightSpan;"
  (:super "Ljava/lang/Object;"
    :interfaces ("Landroid/text/style/ParagraphStyle;" "Landroid/text/style/WrapTogetherSpan;")
    :access (:public :abstract :interface) :source "android/text/style/LineHeightSpan.java")
  (:method "chooseHeight" "(Ljava/lang/CharSequence;IIIILandroid/graphics/Paint$FontMetricsInt;)V"
      (text start end spanstartv line-height fm) (:public :abstract)))
(java-class "Landroid/text/style/LineHeightSpan$WithDensity;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/style/LineHeightSpan;")
    :access (:public :static :abstract :interface) :source "android/text/style/LineHeightSpan.java"
    :outer "Landroid/text/style/LineHeightSpan;")
  (:method "chooseHeight"
      "(Ljava/lang/CharSequence;IIIILandroid/graphics/Paint$FontMetricsInt;Landroid/text/TextPaint;)V"
      (text start end spanstartv line-height fm paint) (:public :abstract)))
(java-class "Landroid/text/style/LineHeightSpan$Standard;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/style/LineHeightSpan;") :access (:public :static)
    :source "android/text/style/LineHeightSpan.java" :outer "Landroid/text/style/LineHeightSpan;")
  (:field "height" "I" (:private :final))
  (:method "<init>" "(I)V" (height) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "height" "I" height))
  (:method "getHeight" "()I" () (:public) (java-return (java-field "height" "I")))
  (:method "chooseHeight" "(Ljava/lang/CharSequence;IIIILandroid/graphics/Paint$FontMetricsInt;)V"
      (text start end spanstartv line-height fm) (:public)
    (let ((original (dex-sub-int (dex-iget fm "Landroid/graphics/Paint$FontMetricsInt;" "descent" "I")
                      (dex-iget fm "Landroid/graphics/Paint$FontMetricsInt;" "ascent" "I"))))
      (when (dex-if-lez original) (java-return))
      (let ((ratio (dex-div-float (dex-int-to-float (java-field "height" "I")) (dex-int-to-float original))))
        (dex-iput fm "Landroid/graphics/Paint$FontMetricsInt;" "descent" "I"
          (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
            (dex-mul-float
              (dex-int-to-float (dex-iget fm "Landroid/graphics/Paint$FontMetricsInt;" "descent" "I")) ratio)))
        (dex-iput fm "Landroid/graphics/Paint$FontMetricsInt;" "ascent" "I"
          (dex-sub-int (dex-iget fm "Landroid/graphics/Paint$FontMetricsInt;" "descent" "I")
            (java-field "height" "I")))))))
(java-class "Landroid/text/style/LocaleSpan;"
  (:super "Landroid/text/style/MetricAffectingSpan;" :access (:public)
    :source "android/text/style/LocaleSpan.java")
  (:field "locales" "Landroid/os/LocaleList;" (:private :final))
  (:method "<init>" "(Ljava/util/Locale;)V" (locale) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V")
    (java-set-field "locales" "Landroid/os/LocaleList;"
      (if (dex-if-eqz locale)
        (dex-invoke-static "Landroid/os/LocaleList;" "getEmptyLocaleList" "()Landroid/os/LocaleList;")
        (java-new "Landroid/os/LocaleList;" "([Ljava/util/Locale;)V" (java-array "[Ljava/util/Locale;" locale)))))
  (:method "<init>" "(Landroid/os/LocaleList;)V" (locales) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V")
    (java-set-field "locales" "Landroid/os/LocaleList;" locales))
  (:method "getLocale" "()Ljava/util/Locale;" () (:public)
    (java-return (dex-invoke-virtual (java-field "locales" "Landroid/os/LocaleList;")
                   "Landroid/os/LocaleList;" "get" "(I)Ljava/util/Locale;" 0)))
  (:method "getLocales" "()Landroid/os/LocaleList;" () (:public)
    (java-return (java-field "locales" "Landroid/os/LocaleList;")))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setTextLocales" "(Landroid/os/LocaleList;)V"
      (java-field "locales" "Landroid/os/LocaleList;")))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (paint) (:public)
    (dex-invoke-virtual paint "Landroid/text/TextPaint;" "setTextLocales" "(Landroid/os/LocaleList;)V"
      (java-field "locales" "Landroid/os/LocaleList;"))))
(java-class "Landroid/text/style/MetricAffectingSpan;"
  (:super "Landroid/text/style/CharacterStyle;" :interfaces ("Landroid/text/style/UpdateLayout;")
    :access (:public :abstract) :source "android/text/style/MetricAffectingSpan.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/CharacterStyle;" "<init>" "()V"))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (text-paint) (:public :abstract))
  (:method "getUnderlying" "()Landroid/text/style/MetricAffectingSpan;" () (:public) (java-return this)))
(java-class "Landroid/text/style/ParagraphStyle;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/text/style/ParagraphStyle.java"))
(java-class "Landroid/text/style/RelativeSizeSpan;"
  (:super "Landroid/text/style/MetricAffectingSpan;" :access (:public)
    :source "android/text/style/RelativeSizeSpan.java")
  (:field "proportion" "F" (:private :final))
  (:method "<init>" "(F)V" (proportion) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V")
    (java-set-field "proportion" "F" proportion))
  (:method "getSizeChange" "()F" () (:public) (java-return (java-field "proportion" "F")))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual this :self "updateMeasureState" "(Landroid/text/TextPaint;)V" ds))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setTextSize" "(F)V"
      (dex-mul-float (dex-invoke-virtual ds "Landroid/text/TextPaint;" "getTextSize" "()F")
        (java-field "proportion" "F")))))
(java-class "Landroid/text/style/ReplacementSpan;"
  (:super "Landroid/text/style/MetricAffectingSpan;" :access (:public :abstract)
    :source "android/text/style/ReplacementSpan.java")
  (:field "contentDescription" "Ljava/lang/CharSequence;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V"))
  (:method "getSize"
      "(Landroid/graphics/Paint;Ljava/lang/CharSequence;IILandroid/graphics/Paint$FontMetricsInt;)I"
      (paint text start end fm) (:public :abstract))
  (:method "draw" "(Landroid/graphics/Canvas;Ljava/lang/CharSequence;IIFIIILandroid/graphics/Paint;)V"
      (canvas text start end x top y bottom paint) (:public :abstract))
  (:method "getContentDescription" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "contentDescription" "Ljava/lang/CharSequence;")))
  (:method "setContentDescription" "(Ljava/lang/CharSequence;)V" (d) (:public)
    (java-set-field "contentDescription" "Ljava/lang/CharSequence;" d))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (p) (:public))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)))
(java-class "Landroid/text/style/ScaleXSpan;"
  (:super "Landroid/text/style/MetricAffectingSpan;" :access (:public)
    :source "android/text/style/ScaleXSpan.java")
  (:field "proportion" "F" (:private :final))
  (:method "<init>" "(F)V" (proportion) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V")
    (java-set-field "proportion" "F" proportion))
  (:method "getScaleX" "()F" () (:public) (java-return (java-field "proportion" "F")))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual this :self "updateMeasureState" "(Landroid/text/TextPaint;)V" ds))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setTextScaleX" "(F)V"
      (dex-mul-float (dex-invoke-virtual ds "Landroid/text/TextPaint;" "getTextScaleX" "()F")
        (java-field "proportion" "F")))))
(java-class "Landroid/text/style/StrikethroughSpan;"
  (:super "Landroid/text/style/CharacterStyle;" :interfaces ("Landroid/text/style/UpdateAppearance;")
    :access (:public) :source "android/text/style/StrikethroughSpan.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/CharacterStyle;" "<init>" "()V"))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setStrikeThruText" "(Z)V" 1)))
(java-class "Landroid/text/style/StyleSpan;"
  (:super "Landroid/text/style/MetricAffectingSpan;" :access (:public)
    :source "android/text/style/StyleSpan.java")
  (:field "style" "I" (:private :final))
  (:method "<init>" "(I)V" (style) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V")
    (java-set-field "style" "I" style))
  (:method "getStyle" "()I" () (:public) (java-return (java-field "style" "I")))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-direct this :self "apply" "(Landroid/text/TextPaint;)V" ds))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (paint) (:public)
    (dex-invoke-direct this :self "apply" "(Landroid/text/TextPaint;)V" paint))
  (:method "apply" "(Landroid/text/TextPaint;)V" (p) (:private)
    (let ((old (dex-invoke-virtual p "Landroid/text/TextPaint;" "getTypeface" "()Landroid/graphics/Typeface;")))
      (let ((want (dex-or-int
                    (if (dex-if-nez old)
                      (dex-invoke-virtual old "Landroid/graphics/Typeface;" "getStyle" "()I")
                      0) (java-field "style" "I"))))
        (dex-invoke-virtual p "Landroid/text/TextPaint;" "setTypeface"
          "(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;"
          (dex-invoke-static "Landroid/graphics/Typeface;" "create"
            "(Landroid/graphics/Typeface;I)Landroid/graphics/Typeface;" old want))))))
(java-class "Landroid/text/style/SubscriptSpan;"
  (:super "Landroid/text/style/MetricAffectingSpan;" :interfaces ("Landroid/text/ParcelableSpan;")
    :access (:public) :source "android/text/style/SubscriptSpan.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V"))
  (:method "<init>" "(Landroid/os/Parcel;)V" (src) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V"))
  (:method "getSpanTypeId" "()I" () (:public) (java-return 15))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (text-paint) (:public)
    (dex-iput text-paint "Landroid/text/TextPaint;" "baselineShift" "I"
      (dex-sub-int (dex-iget text-paint "Landroid/text/TextPaint;" "baselineShift" "I")
        (dex-float-to-int (dex-div-float
                            (dex-invoke-virtual text-paint "Landroid/text/TextPaint;" "ascent" "()F")
                            (dex-int-to-float 2))))))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (text-paint) (:public)
    (dex-iput text-paint "Landroid/text/TextPaint;" "baselineShift" "I"
      (dex-sub-int (dex-iget text-paint "Landroid/text/TextPaint;" "baselineShift" "I")
        (dex-float-to-int (dex-div-float
                            (dex-invoke-virtual text-paint "Landroid/text/TextPaint;" "ascent" "()F")
                            (dex-int-to-float 2)))))))
(java-class "Landroid/text/style/SuperscriptSpan;"
  (:super "Landroid/text/style/MetricAffectingSpan;" :interfaces ("Landroid/text/ParcelableSpan;")
    :access (:public) :source "android/text/style/SuperscriptSpan.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V"))
  (:method "<init>" "(Landroid/os/Parcel;)V" (src) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V"))
  (:method "getSpanTypeId" "()I" () (:public) (java-return 14))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (text-paint) (:public)
    (dex-iput text-paint "Landroid/text/TextPaint;" "baselineShift" "I"
      (dex-add-int (dex-iget text-paint "Landroid/text/TextPaint;" "baselineShift" "I")
        (dex-float-to-int (dex-div-float
                            (dex-invoke-virtual text-paint "Landroid/text/TextPaint;" "ascent" "()F")
                            (dex-int-to-float 2))))))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (text-paint) (:public)
    (dex-iput text-paint "Landroid/text/TextPaint;" "baselineShift" "I"
      (dex-add-int (dex-iget text-paint "Landroid/text/TextPaint;" "baselineShift" "I")
        (dex-float-to-int (dex-div-float
                            (dex-invoke-virtual text-paint "Landroid/text/TextPaint;" "ascent" "()F")
                            (dex-int-to-float 2)))))))
(java-class "Landroid/text/style/TextAppearanceSpan;"
  (:super "Landroid/text/style/MetricAffectingSpan;" :interfaces ("Landroid/text/ParcelableSpan;")
    :access (:public) :source "android/text/style/TextAppearanceSpan.java")
  (:field "family" "Ljava/lang/String;" (:private :final))
  (:field "style" "I" (:private :final))
  (:field "size" "I" (:private :final))
  (:field "color" "Landroid/content/res/ColorStateList;" (:private :final))
  (:field "linkColor" "Landroid/content/res/ColorStateList;" (:private :final))
  (:method "<init>"
      "(Ljava/lang/String;IILandroid/content/res/ColorStateList;Landroid/content/res/ColorStateList;)V"
      (family style size color link-color) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V")
    (java-set-field "family" "Ljava/lang/String;" family)
    (java-set-field "style" "I" style)
    (java-set-field "size" "I" size)
    (java-set-field "color" "Landroid/content/res/ColorStateList;" color)
    (java-set-field "linkColor" "Landroid/content/res/ColorStateList;" link-color))
  (:method "getFamily" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "family" "Ljava/lang/String;")))
  (:method "getTextColor" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "color" "Landroid/content/res/ColorStateList;")))
  (:method "getLinkTextColor" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "linkColor" "Landroid/content/res/ColorStateList;")))
  (:method "getTextSize" "()I" () (:public) (java-return (java-field "size" "I")))
  (:method "getTextStyle" "()I" () (:public) (java-return (java-field "style" "I")))
  (:method "getSpanTypeId" "()I" () (:public) (java-return 17))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "family" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "style" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "size" "I")))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual this :self "updateMeasureState" "(Landroid/text/TextPaint;)V" ds)
    (when (dex-if-nez (java-field "color" "Landroid/content/res/ColorStateList;"))
      (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setColor" "(I)V"
        (dex-invoke-virtual (java-field "color" "Landroid/content/res/ColorStateList;")
          "Landroid/content/res/ColorStateList;" "getColorForState" "([II)I"
          (dex-iget-object ds "Landroid/text/TextPaint;" "drawableState" "[I") 0)))
    (when (dex-if-nez (java-field "linkColor" "Landroid/content/res/ColorStateList;"))
      (dex-iput ds "Landroid/text/TextPaint;" "linkColor" "I"
        (dex-invoke-virtual (java-field "linkColor" "Landroid/content/res/ColorStateList;")
          "Landroid/content/res/ColorStateList;" "getColorForState" "([II)I"
          (dex-iget-object ds "Landroid/text/TextPaint;" "drawableState" "[I") 0))))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (when (or (dex-if-nez (java-field "family" "Ljava/lang/String;")) (dex-if-nez (java-field "style" "I")))
      (let ((tf (dex-invoke-virtual ds "Landroid/text/TextPaint;" "getTypeface"
                  "()Landroid/graphics/Typeface;")))
        (let ((old (if (dex-if-nez tf)
                     (dex-invoke-virtual tf "Landroid/graphics/Typeface;" "getStyle" "()I")
                     0)))
          (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setTypeface"
            "(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;"
            (if (dex-if-nez (java-field "family" "Ljava/lang/String;"))
              (dex-invoke-static "Landroid/graphics/Typeface;" "create"
                "(Ljava/lang/String;I)Landroid/graphics/Typeface;" (java-field "family" "Ljava/lang/String;")
                (dex-or-int (java-field "style" "I") old))
              (dex-invoke-static "Landroid/graphics/Typeface;" "create"
                "(Landroid/graphics/Typeface;I)Landroid/graphics/Typeface;" tf
                (dex-or-int (java-field "style" "I") old)))))))
    (when (dex-if-gtz (java-field "size" "I"))
      (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setTextSize" "(F)V"
        (dex-int-to-float (java-field "size" "I"))))))
(java-class "Landroid/text/style/TtsSpan;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/text/style/TtsSpan.java")
  (:field "TYPE_VERBATIM" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.type.verbatim"))
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "args" "Landroid/os/PersistableBundle;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Landroid/os/PersistableBundle;)V" (type args) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "args" "Landroid/os/PersistableBundle;" args))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getArgs" "()Landroid/os/PersistableBundle;" () (:public)
    (java-return (java-field "args" "Landroid/os/PersistableBundle;"))))
(java-class "Landroid/text/style/TtsSpan$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/text/style/TtsSpan.java"
    :outer "Landroid/text/style/TtsSpan;")
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "args" "Landroid/os/PersistableBundle;" (:final))
  (:method "<init>" "(Ljava/lang/String;)V" (type) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "args" "Landroid/os/PersistableBundle;" (java-new "Landroid/os/PersistableBundle;" "()V"))
    (java-set-field "type" "Ljava/lang/String;" type))
  (:method "setStringArgument" "(Ljava/lang/String;Ljava/lang/String;)Landroid/text/style/TtsSpan$Builder;"
      (arg value) (:public)
    (dex-invoke-virtual (java-field "args" "Landroid/os/PersistableBundle;") "Landroid/os/PersistableBundle;"
      "putString" "(Ljava/lang/String;Ljava/lang/String;)V" arg value)
    (java-return this))
  (:method "build" "()Landroid/text/style/TtsSpan;" () (:public)
    (java-return (java-new "Landroid/text/style/TtsSpan;"
                   "(Ljava/lang/String;Landroid/os/PersistableBundle;)V"
                   (java-field "type" "Ljava/lang/String;")
                   (java-field "args" "Landroid/os/PersistableBundle;")))))
(java-class "Landroid/text/style/TtsSpan$VerbatimBuilder;"
  (:super "Landroid/text/style/TtsSpan$Builder;" :access (:public :static)
    :source "android/text/style/TtsSpan.java" :outer "Landroid/text/style/TtsSpan;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/TtsSpan$Builder;" "<init>" "(Ljava/lang/String;)V"
      (dex-sget-object "Landroid/text/style/TtsSpan;" "TYPE_VERBATIM" "Ljava/lang/String;")))
  (:method "<init>" "(Ljava/lang/String;)V" (verbatim) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/TtsSpan$Builder;" "<init>" "(Ljava/lang/String;)V"
      (dex-sget-object "Landroid/text/style/TtsSpan;" "TYPE_VERBATIM" "Ljava/lang/String;"))
    (dex-check-cast
      :self (dex-invoke-virtual this :self "setStringArgument"
              "(Ljava/lang/String;Ljava/lang/String;)Landroid/text/style/TtsSpan$Builder;"
              (dex-const-string "android.arg.verbatim") verbatim))))
(java-class "Landroid/text/style/TypefaceSpan;"
  (:super "Landroid/text/style/MetricAffectingSpan;" :access (:public)
    :source "android/text/style/TypefaceSpan.java")
  (:field "family" "Ljava/lang/String;" (:private :final))
  (:field "typeface" "Landroid/graphics/Typeface;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;)V" (family) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V")
    (java-set-field "family" "Ljava/lang/String;" family)
    (java-set-field "typeface" "Landroid/graphics/Typeface;" 0))
  (:method "<init>" "(Landroid/graphics/Typeface;)V" (typeface) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/MetricAffectingSpan;" "<init>" "()V")
    (java-set-field "family" "Ljava/lang/String;" 0)
    (java-set-field "typeface" "Landroid/graphics/Typeface;" typeface))
  (:method "getFamily" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "family" "Ljava/lang/String;")))
  (:method "getTypeface" "()Landroid/graphics/Typeface;" () (:public)
    (java-return (java-field "typeface" "Landroid/graphics/Typeface;")))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-direct this :self "apply" "(Landroid/text/TextPaint;)V" ds))
  (:method "updateMeasureState" "(Landroid/text/TextPaint;)V" (paint) (:public)
    (dex-invoke-direct this :self "apply" "(Landroid/text/TextPaint;)V" paint))
  (:method "apply" "(Landroid/text/TextPaint;)V" (p) (:private)
    (let ((old (dex-invoke-virtual p "Landroid/text/TextPaint;" "getTypeface" "()Landroid/graphics/Typeface;")))
      (let ((style (if (dex-if-nez old)
                     (dex-invoke-virtual old "Landroid/graphics/Typeface;" "getStyle" "()I")
                     0)))
        (dex-invoke-virtual p "Landroid/text/TextPaint;" "setTypeface"
          "(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;"
          (if (dex-if-nez (java-field "typeface" "Landroid/graphics/Typeface;"))
            (dex-invoke-static "Landroid/graphics/Typeface;" "create"
              "(Landroid/graphics/Typeface;I)Landroid/graphics/Typeface;"
              (java-field "typeface" "Landroid/graphics/Typeface;") style)
            (dex-invoke-static "Landroid/graphics/Typeface;" "create"
              "(Ljava/lang/String;I)Landroid/graphics/Typeface;" (java-field "family" "Ljava/lang/String;")
              style)))))))
(java-class "Landroid/text/style/URLSpan;"
  (:super "Landroid/text/style/ClickableSpan;" :access (:public) :source "android/text/style/URLSpan.java")
  (:field "url" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;)V" (url) (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/ClickableSpan;" "<init>" "()V")
    (java-set-field "url" "Ljava/lang/String;" url))
  (:method "getURL" "()Ljava/lang/String;" () (:public) (java-return (java-field "url" "Ljava/lang/String;")))
  (:method "onClick" "(Landroid/view/View;)V" (widget) (:public)
    (let ((intent (java-new "Landroid/content/Intent;" "(Ljava/lang/String;Landroid/net/Uri;)V"
                    (dex-sget-object "Landroid/content/Intent;" "ACTION_VIEW" "Ljava/lang/String;")
                    (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
                      (java-field "url" "Ljava/lang/String;")))))
      (dex-invoke-virtual
        (dex-invoke-virtual widget "Landroid/view/View;" "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "startActivity" "(Landroid/content/Intent;)V" intent))))
(java-class "Landroid/text/style/UnderlineSpan;"
  (:super "Landroid/text/style/CharacterStyle;" :interfaces ("Landroid/text/style/UpdateAppearance;")
    :access (:public) :source "android/text/style/UnderlineSpan.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/text/style/CharacterStyle;" "<init>" "()V"))
  (:method "updateDrawState" "(Landroid/text/TextPaint;)V" (ds) (:public)
    (dex-invoke-virtual ds "Landroid/text/TextPaint;" "setUnderlineText" "(Z)V" 1)))
(java-class "Landroid/text/style/UpdateAppearance;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/text/style/UpdateAppearance.java"))
(java-class "Landroid/text/style/UpdateLayout;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/style/UpdateAppearance;")
    :access (:public :abstract :interface) :source "android/text/style/UpdateLayout.java"))
(java-class "Landroid/text/style/WrapTogetherSpan;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/style/ParagraphStyle;")
    :access (:public :abstract :interface) :source "android/text/style/WrapTogetherSpan.java"))
(java-class "Landroid/text/util/Linkify;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/text/util/Linkify.java")
  (:field "WEB_URLS" "I" (:public :static :final) 1)
  (:field "EMAIL_ADDRESSES" "I" (:public :static :final) 2)
  (:field "PHONE_NUMBERS" "I" (:public :static :final) 4)
  (:field "MAP_ADDRESSES" "I" (:public :static :final) 8)
  (:field "ALL" "I" (:public :static :final) 15)
  (:field "WEB" "Ljava/util/regex/Pattern;" (:private :static :final))
  (:field "EMAIL" "Ljava/util/regex/Pattern;" (:private :static :final))
  (:field "PHONE" "Ljava/util/regex/Pattern;" (:private :static :final))
  (:field "sUrlMatchFilter" "Landroid/text/util/Linkify$MatchFilter;" (:public :static :final))
  (:field "sPhoneNumberMatchFilter" "Landroid/text/util/Linkify$MatchFilter;" (:public :static :final))
  (:field "sPhoneNumberTransformFilter" "Landroid/text/util/Linkify$TransformFilter;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "addLinks" "(Landroid/text/Spannable;I)Z" (text mask) (:public :static :final)
    (when (dex-if-eqz mask) (java-return 0))
    (java-for-each (old "[Landroid/text/style/URLSpan;"
                     (dex-check-cast "[Landroid/text/style/URLSpan;"
                       (dex-invoke-interface text "Landroid/text/Spannable;" "getSpans"
                         "(IILjava/lang/Class;)[Ljava/lang/Object;" 0
                         (dex-invoke-interface text "Landroid/text/Spannable;" "length" "()I")
                         (dex-const-class "Landroid/text/style/URLSpan;"))))
      (dex-invoke-interface text "Landroid/text/Spannable;" "removeSpan" "(Ljava/lang/Object;)V" old))
    (let ((found 0))
      (when (dex-if-nez (dex-and-int mask (dex-sget :self "WEB_URLS" "I")))
        (setq found (dex-or-int found (dex-invoke-static :self "addLinks"
                                        "(Landroid/text/Spannable;Ljava/util/regex/Pattern;Ljava/lang/String;[Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)Z"
                                        text (dex-sget-object :self "WEB" "Ljava/util/regex/Pattern;")
                                        (dex-const-string "http://")
                                        (java-array "[Ljava/lang/String;" (dex-const-string "https://")
                                          (dex-const-string "rtsp://") (dex-const-string "ftp://"))
                                        (dex-sget-object :self "sUrlMatchFilter"
                                          "Landroid/text/util/Linkify$MatchFilter;") 0))))
      (when (dex-if-nez (dex-and-int mask (dex-sget :self "EMAIL_ADDRESSES" "I")))
        (setq found (dex-or-int found (dex-invoke-static :self "addLinks"
                                        "(Landroid/text/Spannable;Ljava/util/regex/Pattern;Ljava/lang/String;[Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)Z"
                                        text (dex-sget-object :self "EMAIL" "Ljava/util/regex/Pattern;")
                                        (dex-const-string "mailto:") 0 0 0))))
      (when (dex-if-nez (dex-and-int mask (dex-sget :self "PHONE_NUMBERS" "I")))
        (setq found (dex-or-int found (dex-invoke-static :self "addLinks"
                                        "(Landroid/text/Spannable;Ljava/util/regex/Pattern;Ljava/lang/String;[Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)Z"
                                        text (dex-sget-object :self "PHONE" "Ljava/util/regex/Pattern;")
                                        (dex-const-string "tel:") 0
                                        (dex-sget-object :self "sPhoneNumberMatchFilter"
                                          "Landroid/text/util/Linkify$MatchFilter;")
                                        (dex-sget-object :self "sPhoneNumberTransformFilter"
                                          "Landroid/text/util/Linkify$TransformFilter;")))))
      (java-return found)))
  (:method "addLinks" "(Landroid/widget/TextView;I)Z" (text mask) (:public :static :final)
    :form
    (let ((s 0))
      (block method
        (when (dex-if-eqz mask) (java-return 0))
        (let ((t% (dex-invoke-virtual text "Landroid/widget/TextView;" "getText" "()Ljava/lang/CharSequence;")))
          (when (java-instance s "Landroid/text/Spannable;" t%)
            (progn
              (when (not (dex-if-nez (dex-invoke-static :self "addLinks" "(Landroid/text/Spannable;I)Z" s mask)))
                (java-return 0))
              (dex-invoke-static :self "addLinkMovementMethod" "(Landroid/widget/TextView;)V" text)
              (java-return 1)))
          (let ((s-2 (dex-invoke-static "Landroid/text/SpannableString;" "valueOf"
                       "(Ljava/lang/CharSequence;)Landroid/text/SpannableString;" t%)))
            (when (not (dex-if-nez (dex-invoke-static :self "addLinks" "(Landroid/text/Spannable;I)Z" s-2 mask)))
              (java-return 0))
            (dex-invoke-static :self "addLinkMovementMethod" "(Landroid/widget/TextView;)V" text)
            (dex-invoke-virtual text "Landroid/widget/TextView;" "setText" "(Ljava/lang/CharSequence;)V" s-2)
            (java-return 1))))))
  (:method "addLinkMovementMethod" "(Landroid/widget/TextView;)V" (t%) (:private :static)
    (let ((m (dex-invoke-virtual t% "Landroid/widget/TextView;" "getMovementMethod"
               "()Landroid/text/method/MovementMethod;")))
      (when (not (dex-if-nez (dex-instance-of m "Landroid/text/method/LinkMovementMethod;")))
        (dex-invoke-virtual t% "Landroid/widget/TextView;" "setMovementMethod"
          "(Landroid/text/method/MovementMethod;)V"
          (dex-invoke-static "Landroid/text/method/LinkMovementMethod;" "getInstance"
            "()Landroid/text/method/MovementMethod;")))))
  (:method "addLinks" "(Landroid/widget/TextView;Ljava/util/regex/Pattern;Ljava/lang/String;)V"
      (text pattern scheme) (:public :static :final)
    (dex-invoke-static :self "addLinks"
      "(Landroid/widget/TextView;Ljava/util/regex/Pattern;Ljava/lang/String;[Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)V"
      text pattern scheme 0 0 0))
  (:method "addLinks"
      "(Landroid/widget/TextView;Ljava/util/regex/Pattern;Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)V"
      (text pattern scheme match-filter transform-filter) (:public :static :final)
    (dex-invoke-static :self "addLinks"
      "(Landroid/widget/TextView;Ljava/util/regex/Pattern;Ljava/lang/String;[Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)V"
      text pattern scheme 0 match-filter transform-filter))
  (:method "addLinks"
      "(Landroid/widget/TextView;Ljava/util/regex/Pattern;Ljava/lang/String;[Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)V"
      (text pattern default-scheme schemes match-filter transform-filter) (:public :static :final)
    (let ((s (dex-invoke-static "Landroid/text/SpannableString;" "valueOf"
               "(Ljava/lang/CharSequence;)Landroid/text/SpannableString;"
               (dex-invoke-virtual text "Landroid/widget/TextView;" "getText" "()Ljava/lang/CharSequence;"))))
      (when (dex-if-nez (dex-invoke-static :self "addLinks"
                          "(Landroid/text/Spannable;Ljava/util/regex/Pattern;Ljava/lang/String;[Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)Z"
                          s pattern default-scheme schemes match-filter transform-filter))
        (progn
          (dex-invoke-virtual text "Landroid/widget/TextView;" "setText" "(Ljava/lang/CharSequence;)V" s)
          (dex-invoke-static :self "addLinkMovementMethod" "(Landroid/widget/TextView;)V" text)))))
  (:method "addLinks" "(Landroid/text/Spannable;Ljava/util/regex/Pattern;Ljava/lang/String;)Z"
      (text pattern scheme) (:public :static :final)
    (java-return (dex-invoke-static :self "addLinks"
                   "(Landroid/text/Spannable;Ljava/util/regex/Pattern;Ljava/lang/String;[Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)Z"
                   text pattern scheme 0 0 0)))
  (:method "addLinks"
      "(Landroid/text/Spannable;Ljava/util/regex/Pattern;Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)Z"
      (spannable pattern scheme match-filter transform-filter) (:public :static :final)
    (java-return (dex-invoke-static :self "addLinks"
                   "(Landroid/text/Spannable;Ljava/util/regex/Pattern;Ljava/lang/String;[Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)Z"
                   spannable pattern scheme 0 match-filter transform-filter)))
  (:method "addLinks"
      "(Landroid/text/Spannable;Ljava/util/regex/Pattern;Ljava/lang/String;[Ljava/lang/String;Landroid/text/util/Linkify$MatchFilter;Landroid/text/util/Linkify$TransformFilter;)Z"
      (spannable pattern default-scheme schemes match-filter transform-filter) (:public :static :final)
    (when (or (dex-if-eqz spannable) (dex-if-eqz pattern))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "spannable and pattern must not be null"))))
    (let ((first (if (dex-if-eqz default-scheme)
                   (dex-const-string "")
                   (dex-invoke-virtual default-scheme "Ljava/lang/String;" "toLowerCase"
                     "(Ljava/util/Locale;)Ljava/lang/String;"
                     (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")))))
      (let ((all (dex-new-array "[Ljava/lang/String;"
                   (dex-add-int (if (dex-if-nez schemes) (dex-array-length schemes) 0) 1))))
        (let* ((%array-1 all) (%index-2 0)) (dex-aput-object %array-1 %index-2 first))
        (let* ((i 1))
          (java-loop ((dex-if-lt i (dex-array-length all)) (setq i (dex-add-int i 1)))
            (let* ((%array-5 all) (%index-6 i))
              (dex-aput-object %array-5 %index-6
                (if (dex-if-eqz (dex-aget-object schemes (dex-sub-int i 1)))
                  (dex-const-string "")
                  (dex-invoke-virtual (dex-aget-object schemes (dex-sub-int i 1)) "Ljava/lang/String;"
                    "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
                    (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")))))))
        (let ((found 0))
          (let ((m (dex-invoke-virtual pattern "Ljava/util/regex/Pattern;" "matcher"
                     "(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;" spannable)))
            (java-loop ((dex-if-nez (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "find" "()Z")))
              (let ((start (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "start" "()I")))
                (let ((end (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "end" "()I")))
                  (when (and
                          (dex-if-nez match-filter)
                          (not (dex-if-nez (dex-invoke-interface match-filter
                                             "Landroid/text/util/Linkify$MatchFilter;" "acceptMatch"
                                             "(Ljava/lang/CharSequence;II)Z" spannable start end))))
                    (return-from continue))
                  (dex-invoke-interface spannable "Landroid/text/Spannable;" "setSpan"
                    "(Ljava/lang/Object;III)V"
                    (java-new "Landroid/text/style/URLSpan;" "(Ljava/lang/String;)V"
                      (dex-invoke-static :self "makeUrl"
                        "(Ljava/lang/String;[Ljava/lang/String;Ljava/util/regex/Matcher;Landroid/text/util/Linkify$TransformFilter;)Ljava/lang/String;"
                        (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "group" "(I)Ljava/lang/String;" 0)
                        all m transform-filter)) start end
                    (dex-sget "Landroid/text/Spanned;" "SPAN_EXCLUSIVE_EXCLUSIVE" "I"))
                  (setq found 1))))
            (java-return found))))))
  (:method "makeUrl"
      "(Ljava/lang/String;[Ljava/lang/String;Ljava/util/regex/Matcher;Landroid/text/util/Linkify$TransformFilter;)Ljava/lang/String;"
      (url schemes m filter) (:private :static)
    (when (dex-if-nez filter)
      (setq url (dex-invoke-interface filter "Landroid/text/util/Linkify$TransformFilter;" "transformUrl"
                  "(Ljava/util/regex/Matcher;Ljava/lang/String;)Ljava/lang/String;" m url)))
    (java-for-each (scheme "[Ljava/lang/String;" schemes)
      (when (and
              (not (dex-if-nez (dex-invoke-virtual scheme "Ljava/lang/String;" "isEmpty" "()Z")))
              (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "regionMatches"
                            "(ZILjava/lang/String;II)Z" 1 0 scheme 0
                            (dex-invoke-virtual scheme "Ljava/lang/String;" "length" "()I"))))
        (java-return (if (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith"
                                       "(Ljava/lang/String;)Z" scheme))
                       url
                       (java-string ("Ljava/lang/String;" scheme)
                         ("Ljava/lang/String;" (dex-invoke-virtual url "Ljava/lang/String;" "substring"
                                                 "(I)Ljava/lang/String;"
                                                 (dex-invoke-virtual scheme "Ljava/lang/String;" "length"
                                                   "()I"))))))))
    (java-return (java-string ("Ljava/lang/String;" (dex-aget-object schemes 0)) ("Ljava/lang/String;" url))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "WEB" "Ljava/util/regex/Pattern;"
      (dex-invoke-static "Ljava/util/regex/Pattern;" "compile"
        "(Ljava/lang/String;I)Ljava/util/regex/Pattern;"
        (dex-const-string
          "((?:(?:https?|rtsp|ftp)://)?(?:[\\w-]+(?::[^@\\s]*)?@)?(?:(?:[A-Za-z0-9\\u00a0-\\uffff](?:[A-Za-z0-9\\u00a0-\\uffff-]{0,62}[A-Za-z0-9\\u00a0-\\uffff])?\\.)+[A-Za-z\\u00a0-\\uffff]{2,63}|(?:\\d{1,3}\\.){3}\\d{1,3})(?::\\d{1,5})?(?:[/?#][^\\s]*)?)")
        (dex-sget "Ljava/util/regex/Pattern;" "CASE_INSENSITIVE" "I")))
    (dex-sput-object :self "EMAIL" "Ljava/util/regex/Pattern;"
      (dex-invoke-static "Ljava/util/regex/Pattern;" "compile" "(Ljava/lang/String;)Ljava/util/regex/Pattern;"
        (dex-const-string
          "[A-Za-z0-9+._%-]{1,256}@[A-Za-z0-9][A-Za-z0-9-]{0,64}(?:\\.[A-Za-z0-9][A-Za-z0-9-]{0,25})+")))
    (dex-sput-object :self "PHONE" "Ljava/util/regex/Pattern;"
      (dex-invoke-static "Ljava/util/regex/Pattern;" "compile" "(Ljava/lang/String;)Ljava/util/regex/Pattern;"
        (dex-const-string "(?:\\+[0-9]+[\\- .]*)?(?:\\([0-9]+\\)[\\- .]*)?[0-9][0-9\\- .]{3,}[0-9]")))
    (dex-sput-object :self "sUrlMatchFilter" "Landroid/text/util/Linkify$MatchFilter;"
      (dex-invoke-custom "Landroid/text/util/Linkify$MatchFilter;" "acceptMatch"
        "(Ljava/lang/CharSequence;II)Z"
        (:invoke-static :self "lambda$static$0" "(Ljava/lang/CharSequence;II)Z")))
    (dex-sput-object :self "sPhoneNumberMatchFilter" "Landroid/text/util/Linkify$MatchFilter;"
      (dex-invoke-custom "Landroid/text/util/Linkify$MatchFilter;" "acceptMatch"
        "(Ljava/lang/CharSequence;II)Z"
        (:invoke-static :self "lambda$static$1" "(Ljava/lang/CharSequence;II)Z")))
    (dex-sput-object :self "sPhoneNumberTransformFilter" "Landroid/text/util/Linkify$TransformFilter;"
      (dex-invoke-custom "Landroid/text/util/Linkify$TransformFilter;" "transformUrl"
        "(Ljava/util/regex/Matcher;Ljava/lang/String;)Ljava/lang/String;"
        (:invoke-static :self "lambda$static$2"
          "(Ljava/util/regex/Matcher;Ljava/lang/String;)Ljava/lang/String;"))))
  (:method "lambda$static$0" "(Ljava/lang/CharSequence;II)Z" (s start end) (:private :static :synthetic)
    (java-return (b2i (or
                        (dex-if-eqz start)
                        (dex-if-ne
                          (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C"
                            (dex-sub-int start 1)) 64)))))
  (:method "lambda$static$1" "(Ljava/lang/CharSequence;II)Z" (s start end) (:private :static :synthetic)
    (let ((digits 0))
      (let* ((i start))
        (java-loop ((dex-if-lt i end) (setq i (dex-add-int i 1)))
          (when (and
                  (dex-if-nez (dex-invoke-static "Ljava/lang/Character;" "isDigit" "(C)Z"
                                (dex-invoke-interface s "Ljava/lang/CharSequence;" "charAt" "(I)C" i)))
                  (dex-if-ge (setq digits (dex-add-int digits 1)) 5))
            (java-return 1))))
      (java-return 0)))
  (:method "lambda$static$2" "(Ljava/util/regex/Matcher;Ljava/lang/String;)Ljava/lang/String;" (match url)
      (:private :static :synthetic)
    (java-return (dex-invoke-virtual url "Ljava/lang/String;" "replaceAll"
                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "[^0-9+]")
                   (dex-const-string "")))))
(java-class "Landroid/text/util/Linkify$MatchFilter;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/text/util/Linkify.java" :outer "Landroid/text/util/Linkify;")
  (:method "acceptMatch" "(Ljava/lang/CharSequence;II)Z" (s start end) (:public :abstract)))
(java-class "Landroid/text/util/Linkify$TransformFilter;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/text/util/Linkify.java" :outer "Landroid/text/util/Linkify;")
  (:method "transformUrl" "(Ljava/util/regex/Matcher;Ljava/lang/String;)Ljava/lang/String;" (match url)
      (:public :abstract)))
