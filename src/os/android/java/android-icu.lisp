;;;; android-icu.lisp - Java classes of android-icu, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/icu/text/DecimalFormat;"
  (:super "Landroid/icu/text/NumberFormat;" :access (:public) :source "android/icu/text/DecimalFormat.java")
  (:field "format" "Ljava/text/NumberFormat;" (:private :final))
  (:method "<init>" "(Ljava/text/NumberFormat;)V" (format) (:constructor)
    (dex-invoke-direct this "Landroid/icu/text/NumberFormat;" "<init>" "()V")
    (java-set-field "format" "Ljava/text/NumberFormat;" format))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/icu/text/NumberFormat;" "<init>" "()V")
    (java-set-field "format" "Ljava/text/NumberFormat;" (java-new "Ljava/text/DecimalFormat;" "()V")))
  (:method "<init>" "(Ljava/lang/String;)V" (pattern) (:public :constructor)
    (dex-invoke-direct this "Landroid/icu/text/NumberFormat;" "<init>" "()V")
    (java-set-field "format" "Ljava/text/NumberFormat;"
      (java-new "Ljava/text/DecimalFormat;" "(Ljava/lang/String;)V" pattern)))
  (:method "<init>" "(Ljava/lang/String;Landroid/icu/text/DecimalFormatSymbols;)V" (pattern symbols)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/icu/text/NumberFormat;" "<init>" "()V")
    (java-set-field "format" "Ljava/text/NumberFormat;"
      (java-new "Ljava/text/DecimalFormat;" "(Ljava/lang/String;Ljava/text/DecimalFormatSymbols;)V" pattern
        (dex-iget-object symbols "Landroid/icu/text/DecimalFormatSymbols;" "symbols"
          "Ljava/text/DecimalFormatSymbols;"))))
  (:method "format" "(D)Ljava/lang/String;" (number) (:public)
    (java-return (dex-invoke-virtual (java-field "format" "Ljava/text/NumberFormat;")
                   "Ljava/text/NumberFormat;" "format" "(D)Ljava/lang/String;" number)))
  (:method "format" "(J)Ljava/lang/String;" (number) (:public)
    (java-return (dex-invoke-virtual (java-field "format" "Ljava/text/NumberFormat;")
                   "Ljava/text/NumberFormat;" "format" "(J)Ljava/lang/String;" number)))
  (:method "format" "(Ljava/math/BigDecimal;)Ljava/lang/String;" (number) (:public)
    (java-return (dex-invoke-virtual (java-field "format" "Ljava/text/NumberFormat;")
                   "Ljava/text/NumberFormat;" "format" "(Ljava/lang/Object;)Ljava/lang/String;" number)))
  (:method "getGroupingSize" "()I" () (:public)
    :form
    (let ((d 0))
      (block method
        (java-return (if (java-instance d "Ljava/text/DecimalFormat;"
                           (java-field "format" "Ljava/text/NumberFormat;"))
                       (dex-invoke-virtual d "Ljava/text/DecimalFormat;" "getGroupingSize" "()I")
                       3)))))
  (:method "setGroupingSize" "(I)V" (new-value) (:public)
    :form
    (let ((d 0))
      (block method
        (when (java-instance d "Ljava/text/DecimalFormat;" (java-field "format" "Ljava/text/NumberFormat;"))
          (dex-invoke-virtual d "Ljava/text/DecimalFormat;" "setGroupingSize" "(I)V" new-value)))))
  (:method "parse" "(Ljava/lang/String;)Ljava/lang/Number;" (text) (:public)
    (java-return (dex-invoke-virtual (java-field "format" "Ljava/text/NumberFormat;")
                   "Ljava/text/NumberFormat;" "parse" "(Ljava/lang/String;)Ljava/lang/Number;" text)))
  (:method "setMaximumFractionDigits" "(I)V" (new-value) (:public)
    (dex-invoke-virtual (java-field "format" "Ljava/text/NumberFormat;") "Ljava/text/NumberFormat;"
      "setMaximumFractionDigits" "(I)V" new-value))
  (:method "setMinimumFractionDigits" "(I)V" (new-value) (:public)
    (dex-invoke-virtual (java-field "format" "Ljava/text/NumberFormat;") "Ljava/text/NumberFormat;"
      "setMinimumFractionDigits" "(I)V" new-value))
  (:method "setGroupingUsed" "(Z)V" (new-value) (:public)
    (dex-invoke-virtual (java-field "format" "Ljava/text/NumberFormat;") "Ljava/text/NumberFormat;"
      "setGroupingUsed" "(Z)V" new-value))
  (:method "setMaximumSignificantDigits" "(I)V" (max) (:public))
  (:method "setMinimumSignificantDigits" "(I)V" (min) (:public))
  (:method "setSignificantDigitsUsed" "(Z)V" (use-significant-digits) (:public))
  (:method "setRoundingMode" "(I)V" (rounding-mode) (:public)
    :form
    (let ((d 0))
      (block method
        (when (java-instance d "Ljava/text/DecimalFormat;" (java-field "format" "Ljava/text/NumberFormat;"))
          (dex-invoke-virtual d "Ljava/text/DecimalFormat;" "setRoundingMode" "(Ljava/math/RoundingMode;)V"
            (dex-invoke-static "Ljava/math/RoundingMode;" "valueOf" "(I)Ljava/math/RoundingMode;"
              rounding-mode))))))
  (:method "setDecimalFormatSymbols" "(Landroid/icu/text/DecimalFormatSymbols;)V" (new-symbols) (:public)
    :form
    (let ((d 0))
      (block method
        (when (java-instance d "Ljava/text/DecimalFormat;" (java-field "format" "Ljava/text/NumberFormat;"))
          (dex-invoke-virtual d "Ljava/text/DecimalFormat;" "setDecimalFormatSymbols"
            "(Ljava/text/DecimalFormatSymbols;)V"
            (dex-iget-object new-symbols "Landroid/icu/text/DecimalFormatSymbols;" "symbols"
              "Ljava/text/DecimalFormatSymbols;"))))))
  (:method "getDecimalFormatSymbols" "()Landroid/icu/text/DecimalFormatSymbols;" () (:public)
    (java-return (java-new "Landroid/icu/text/DecimalFormatSymbols;" "()V")))
  (:method "applyPattern" "(Ljava/lang/String;)V" (pattern) (:public)
    :form
    (let ((d 0))
      (block method
        (when (java-instance d "Ljava/text/DecimalFormat;" (java-field "format" "Ljava/text/NumberFormat;"))
          (dex-invoke-virtual d "Ljava/text/DecimalFormat;" "applyPattern" "(Ljava/lang/String;)V" pattern)))))
  (:method "toPattern" "()Ljava/lang/String;" () (:public)
    :form
    (let ((d 0))
      (block method
        (java-return (if (java-instance d "Ljava/text/DecimalFormat;"
                           (java-field "format" "Ljava/text/NumberFormat;"))
                       (dex-invoke-virtual d "Ljava/text/DecimalFormat;" "toPattern" "()Ljava/lang/String;")
                       (dex-const-string "")))))))
(java-class "Landroid/icu/text/DecimalFormatSymbols;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/icu/text/DecimalFormatSymbols.java")
  (:field "symbols" "Ljava/text/DecimalFormatSymbols;" (:final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "symbols" "Ljava/text/DecimalFormatSymbols;"
      (java-new "Ljava/text/DecimalFormatSymbols;" "()V")))
  (:method "<init>" "(Ljava/util/Locale;)V" (locale) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "symbols" "Ljava/text/DecimalFormatSymbols;"
      (java-new "Ljava/text/DecimalFormatSymbols;" "(Ljava/util/Locale;)V" locale)))
  (:method "getInstance" "(Ljava/util/Locale;)Landroid/icu/text/DecimalFormatSymbols;" (locale)
      (:public :static)
    (java-return (java-new :self "(Ljava/util/Locale;)V" locale)))
  (:method "getDecimalSeparator" "()C" () (:public)
    (java-return (dex-invoke-virtual (java-field "symbols" "Ljava/text/DecimalFormatSymbols;")
                   "Ljava/text/DecimalFormatSymbols;" "getDecimalSeparator" "()C")))
  (:method "getGroupingSeparator" "()C" () (:public)
    (java-return (dex-invoke-virtual (java-field "symbols" "Ljava/text/DecimalFormatSymbols;")
                   "Ljava/text/DecimalFormatSymbols;" "getGroupingSeparator" "()C")))
  (:method "getMinusSign" "()C" () (:public)
    (java-return (dex-invoke-virtual (java-field "symbols" "Ljava/text/DecimalFormatSymbols;")
                   "Ljava/text/DecimalFormatSymbols;" "getMinusSign" "()C")))
  (:method "getZeroDigit" "()C" () (:public)
    (java-return (dex-invoke-virtual (java-field "symbols" "Ljava/text/DecimalFormatSymbols;")
                   "Ljava/text/DecimalFormatSymbols;" "getZeroDigit" "()C")))
  (:method "getDigitStrings" "()[Ljava/lang/String;" () (:public)
    (let ((digits (dex-new-array "[Ljava/lang/String;" 10)))
      (let* ((i 0))
        (java-loop ((dex-if-lt i 10)
                    (let* ((%old-5 i) (%new-6 (dex-add-int %old-5 1))) (setq i %new-6) %old-5))
          (let* ((%array-3 digits) (%index-4 i))
            (dex-aput-object %array-3 %index-4
              (dex-invoke-static "Ljava/lang/String;" "valueOf" "(C)Ljava/lang/String;"
                (dex-int-to-char (dex-add-int
                                   (dex-invoke-virtual
                                     (java-field "symbols" "Ljava/text/DecimalFormatSymbols;")
                                     "Ljava/text/DecimalFormatSymbols;" "getZeroDigit" "()C") i)))))))
      (java-return digits)))
  (:method "getExponentSeparator" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "symbols" "Ljava/text/DecimalFormatSymbols;")
                   "Ljava/text/DecimalFormatSymbols;" "getExponentSeparator" "()Ljava/lang/String;")))
  (:method "setDecimalSeparator" "(C)V" (c) (:public)
    (dex-invoke-virtual (java-field "symbols" "Ljava/text/DecimalFormatSymbols;")
      "Ljava/text/DecimalFormatSymbols;" "setDecimalSeparator" "(C)V" c))
  (:method "setGroupingSeparator" "(C)V" (c) (:public)
    (dex-invoke-virtual (java-field "symbols" "Ljava/text/DecimalFormatSymbols;")
      "Ljava/text/DecimalFormatSymbols;" "setGroupingSeparator" "(C)V" c))
  (:method "setZeroDigit" "(C)V" (c) (:public)
    (dex-invoke-virtual (java-field "symbols" "Ljava/text/DecimalFormatSymbols;")
      "Ljava/text/DecimalFormatSymbols;" "setZeroDigit" "(C)V" c)))
(java-class "Landroid/icu/text/NumberFormat;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/icu/text/NumberFormat.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "(Ljava/util/Locale;)Landroid/icu/text/NumberFormat;" (locale) (:public :static)
    (java-return (java-new "Landroid/icu/text/DecimalFormat;" "(Ljava/text/NumberFormat;)V"
                   (dex-invoke-static "Ljava/text/NumberFormat;" "getInstance"
                     "(Ljava/util/Locale;)Ljava/text/NumberFormat;" locale))))
  (:method "getInstance" "()Landroid/icu/text/NumberFormat;" () (:public :static)
    (java-return (dex-invoke-static :self "getInstance" "(Ljava/util/Locale;)Landroid/icu/text/NumberFormat;"
                   (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;"))))
  (:method "format" "(D)Ljava/lang/String;" (number) (:public :abstract))
  (:method "format" "(J)Ljava/lang/String;" (number) (:public :abstract))
  (:method "parse" "(Ljava/lang/String;)Ljava/lang/Number;" (text) (:public :abstract))
  (:method "setMaximumFractionDigits" "(I)V" (new-value) (:public :abstract))
  (:method "setMinimumFractionDigits" "(I)V" (new-value) (:public :abstract))
  (:method "setGroupingUsed" "(Z)V" (new-value) (:public :abstract)))
(java-class "Landroid/icu/text/PluralRules;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/io/Serializable;") :access (:public)
    :source "android/icu/text/PluralRules.java")
  (:field "serialVersionUID" "J" (:private :static :final) 1)
  (:field "KEYWORD_ZERO" "Ljava/lang/String;" (:public :static :final) (dex-const-string "zero"))
  (:field "KEYWORD_ONE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "one"))
  (:field "KEYWORD_TWO" "Ljava/lang/String;" (:public :static :final) (dex-const-string "two"))
  (:field "KEYWORD_FEW" "Ljava/lang/String;" (:public :static :final) (dex-const-string "few"))
  (:field "KEYWORD_MANY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "many"))
  (:field "KEYWORD_OTHER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "other"))
  (:field "DEFAULT" "Landroid/icu/text/PluralRules;" (:public :static :final))
  (:field "RULES" "[[Ljava/lang/String;" (:private :static :final))
  (:field "description" "Ljava/lang/String;" (:private :final))
  (:field "keywords" "[Ljava/lang/String;" (:private :final))
  (:field "conditions" "[[[Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;)V" (description) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "description" "Ljava/lang/String;" description)
    (let ((rules (if (dex-if-nez (dex-invoke-virtual description "Ljava/lang/String;" "isEmpty" "()Z"))
                   (dex-new-array "[Ljava/lang/String;" 0)
                   (dex-invoke-virtual description "Ljava/lang/String;" "split"
                     "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string ";")))))
      (java-set-field "keywords" "[Ljava/lang/String;"
        (dex-new-array "[Ljava/lang/String;" (dex-array-length rules)))
      (java-set-field "conditions" "[[[Ljava/lang/String;"
        (dex-new-array "[[[Ljava/lang/String;" (dex-array-length rules)))
      (let* ((k 0))
        (java-loop ((dex-if-lt k (dex-array-length rules)) (setq k (dex-add-int k 1)))
          (let ((colon (dex-invoke-virtual (dex-aget-object rules k) "Ljava/lang/String;" "indexOf" "(I)I" 58)))
            (let* ((%array-3 (java-field "keywords" "[Ljava/lang/String;")) (%index-4 k))
              (dex-aput-object %array-3 %index-4
                (dex-invoke-virtual
                  (dex-invoke-virtual (dex-aget-object rules k) "Ljava/lang/String;" "substring"
                    "(II)Ljava/lang/String;" 0 colon) "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
            (let ((or
                    (dex-invoke-virtual
                      (dex-invoke-virtual (dex-aget-object rules k) "Ljava/lang/String;" "substring"
                        "(I)Ljava/lang/String;" (dex-add-int colon 1)) "Ljava/lang/String;" "split"
                      "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string " or "))))
              (let* ((%array-5 (java-field "conditions" "[[[Ljava/lang/String;")) (%index-6 k))
                (dex-aput-object %array-5 %index-6
                  (dex-new-array "[[Ljava/lang/String;" (dex-array-length or))))
              (let* ((o 0))
                (java-loop ((dex-if-lt o (dex-array-length or)) (setq o (dex-add-int o 1)))
                  (let* ((%array-9 (dex-aget-object (java-field "conditions" "[[[Ljava/lang/String;") k))
                         (%index-10 o))
                    (dex-aput-object %array-9 %index-10
                      (dex-invoke-virtual
                        (dex-invoke-virtual (dex-aget-object or o) "Ljava/lang/String;" "trim"
                          "()Ljava/lang/String;") "Ljava/lang/String;" "split"
                        "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string " and "))))))))))))
  (:method "forLocale" "(Ljava/util/Locale;)Landroid/icu/text/PluralRules;" (locale) (:public :static)
    (let ((language (dex-invoke-virtual locale "Ljava/util/Locale;" "getLanguage" "()Ljava/lang/String;")))
      (let ((region (java-string ("Ljava/lang/String;" language) "_"
                      ("Ljava/lang/String;" (dex-invoke-virtual locale "Ljava/util/Locale;" "getCountry"
                                              "()Ljava/lang/String;")))))
        (let ((found 0))
          (java-for-each (r "[[Ljava/lang/String;" (dex-sget-object :self "RULES" "[[Ljava/lang/String;"))
            (java-for-each (l "[Ljava/lang/String;" (dex-invoke-virtual (dex-aget-object r 1)
                                                      "Ljava/lang/String;" "split"
                                                      "(Ljava/lang/String;)[Ljava/lang/String;"
                                                      (dex-const-string " ")))
              (when (dex-if-nez (dex-invoke-virtual l "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                  region))
                (java-return (java-new :self "(Ljava/lang/String;)V" (dex-aget-object r 0))))
              (when (dex-if-nez (dex-invoke-virtual l "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                  language))
                (setq found (dex-aget-object r 0)))))
          (java-return (if (dex-if-nez found)
                         (java-new :self "(Ljava/lang/String;)V" found)
                         (dex-sget-object :self "DEFAULT" :self)))))))
  (:method "forLocale" "(Landroid/icu/util/ULocale;)Landroid/icu/text/PluralRules;" (locale) (:public :static)
    (java-return (dex-invoke-static :self "forLocale" "(Ljava/util/Locale;)Landroid/icu/text/PluralRules;"
                   (dex-invoke-virtual locale "Landroid/icu/util/ULocale;" "toLocale" "()Ljava/util/Locale;"))))
  (:method "select" "(D)Ljava/lang/String;" (number) (:public)
    (let ((operands (dex-invoke-static :self "operands" "(D)[D" number)))
      (let* ((k 0))
        (java-loop ((dex-if-lt k (dex-array-length (java-field "keywords" "[Ljava/lang/String;")))
                    (setq k (dex-add-int k 1)))
          (java-for-each (and
                           "[[Ljava/lang/String;"
                           (dex-aget-object (java-field "conditions" "[[[Ljava/lang/String;") k))
            (let ((all 1))
              (java-for-each (relation "[Ljava/lang/String;" and)
                (setq all (b2i (and
                                 (dex-if-nez all)
                                 (dex-if-nez (dex-invoke-static :self "holds" "(Ljava/lang/String;[D)Z"
                                               relation operands))))))
              (when (dex-if-nez all)
                (java-return (dex-aget-object (java-field "keywords" "[Ljava/lang/String;") k)))))))
      (java-return (dex-sget-object :self "KEYWORD_OTHER" "Ljava/lang/String;"))))
  (:method "getKeywords" "()Ljava/util/Set;" () (:public)
    (let ((all (java-new "Ljava/util/LinkedHashSet;" "()V")))
      (dex-invoke-static "Ljava/util/Collections;" "addAll" "(Ljava/util/Collection;[Ljava/lang/Object;)Z" all
        (java-field "keywords" "[Ljava/lang/String;"))
      (dex-invoke-interface all "Ljava/util/Set;" "add" "(Ljava/lang/Object;)Z"
        (dex-sget-object :self "KEYWORD_OTHER" "Ljava/lang/String;"))
      (java-return all)))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "description" "Ljava/lang/String;")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((p 0))
      (block method
        (java-return (b2i (and
                            (java-instance p :self o)
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-iget-object p :self "description" "Ljava/lang/String;")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                          (java-field "description" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "description" "Ljava/lang/String;") "Ljava/lang/String;"
                   "hashCode" "()I")))
  (:method "operands" "(D)[D" (number) (:private :static)
    (let ((n (dex-invoke-static "Ljava/lang/Math;" "abs" "(D)D" number)))
      (let ((i (dex-invoke-static "Ljava/lang/Math;" "floor" "(D)D" n)))
        (let ((v 0))
          (when (and
                  (and
                    (dex-if-nez (dex-cmpl-double n i))
                    (not (dex-if-nez (dex-invoke-static "Ljava/lang/Double;" "isInfinite" "(D)Z" n))))
                  (not (dex-if-nez (dex-invoke-static "Ljava/lang/Double;" "isNaN" "(D)Z" n))))
            (if (dex-if-ltz (dex-cmpg-double n (dex-const-double #x41CDCD6500000000)))
              (let ((digits (dex-rem-long (dex-double-to-long (dex-mul-double n (dex-int-to-double 1000000)))
                              (dex-int-to-long 1000000))))
                (let* ((mask 10) (count 6))
                  (java-loop ((and (dex-if-gtz count) (dex-if-eqz v))
                              (setq mask (dex-mul-int mask 10))
                              (setq count (dex-sub-int count 1)))
                    (when (dex-if-nez (dex-cmp-long (dex-rem-long digits (dex-int-to-long mask))
                                        (dex-int-to-long 0)))
                      (setq v count)))))
              (let ((sci (dex-invoke-static "Ljava/lang/String;" "format"
                           "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                           (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;")
                           (dex-const-string "%1.15e")
                           (java-array "[Ljava/lang/Object;"
                             (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;" n)))))
                (let ((e (dex-invoke-virtual sci "Ljava/lang/String;" "lastIndexOf" "(I)I" 101)))
                  (setq v (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                            (dex-sub-int (dex-sub-int e 2)
                              (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                                (dex-invoke-virtual
                                  (dex-invoke-virtual sci "Ljava/lang/String;" "substring"
                                    "(I)Ljava/lang/String;" (dex-add-int e 1)) "Ljava/lang/String;" "replace"
                                  "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;"
                                  (dex-const-string "+") (dex-const-string ""))))))
                  (let* ((k (dex-sub-int e 1)))
                    (java-loop ((and
                                  (dex-if-gtz v)
                                  (dex-if-eq (dex-invoke-virtual sci "Ljava/lang/String;" "charAt" "(I)C" k)
                                    48))
                                (setq k (dex-sub-int k 1)))
                      (setq v (dex-sub-int v 1))))))))
          (let ((scale (dex-double-to-long (dex-invoke-static "Ljava/lang/Math;" "pow" "(DD)D"
                                             (dex-int-to-double 10) (dex-int-to-double v)))))
            (let ((f (if (dex-if-eqz v)
                       (dex-int-to-long 0)
                       (dex-rem-long
                         (dex-invoke-static "Ljava/lang/Math;" "round" "(D)J"
                           (dex-mul-double n (dex-long-to-double scale))) scale))))
              (let ((t% f))
                (let ((w v))
                  (java-loop ((and
                                (dex-if-nez (dex-cmp-long t% (dex-int-to-long 0)))
                                (dex-if-eqz (dex-cmp-long (dex-rem-long t% (dex-int-to-long 10))
                                              (dex-int-to-long 0)))))
                    (setq t% (dex-div-long t% (dex-int-to-long 10)))
                    (setq w (dex-sub-int w 1)))
                  (when (dex-if-eqz (dex-cmp-long f (dex-int-to-long 0))) (setq w 0))
                  (java-return (java-array "[D" n i (dex-int-to-double v) (dex-int-to-double w)
                                 (dex-long-to-double f) (dex-long-to-double t%)))))))))))
  (:method "holds" "(Ljava/lang/String;[D)Z" (relation operands) (:private :static)
    (let ((not (dex-invoke-virtual relation "Ljava/lang/String;" "contains" "(Ljava/lang/CharSequence;)Z"
                 (dex-const-string "!="))))
      (let ((at (dex-invoke-virtual relation "Ljava/lang/String;" "indexOf" "(Ljava/lang/String;)I"
                  (if (dex-if-nez not) (dex-const-string "!=") (dex-const-string "=")))))
        (let ((left (dex-invoke-virtual
                      (dex-invoke-virtual relation "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0
                        at) "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
          (let ((value (block switch-1
                         (let ((%switch-2 (dex-invoke-virtual left "Ljava/lang/String;" "charAt" "(I)C" 0)))
                           (tagbody
                             (dex-sparse-switch %switch-2 ((110) case-3) ((105) case-4) ((118) case-5)
                               ((119) case-6) ((102) case-7) ((116) case-8) ((101 99) case-9)
                               (:default case-10))
                             case-3
                             (return-from switch-1 (dex-aget-wide operands 0))
                             case-4
                             (return-from switch-1 (dex-aget-wide operands 1))
                             case-5
                             (return-from switch-1 (dex-aget-wide operands 2))
                             case-6
                             (return-from switch-1 (dex-aget-wide operands 3))
                             case-7
                             (return-from switch-1 (dex-aget-wide operands 4))
                             case-8
                             (return-from switch-1 (dex-aget-wide operands 5))
                             case-9
                             (return-from switch-1 0)
                             case-10
                             (dex-throw (java-new "Ljava/lang/IllegalArgumentException;"
                                          "(Ljava/lang/String;)V"
                                          (java-string "snx: plural rule operand " ("Ljava/lang/String;" left)
                                            " in " ("Ljava/lang/String;" relation)))))))))
            (let ((modulo (dex-invoke-virtual left "Ljava/lang/String;" "indexOf" "(I)I" 37)))
              (when (dex-if-gtz modulo)
                (setq value (dex-rem-double value (dex-long-to-double (dex-invoke-static "Ljava/lang/Long;"
                                                                        "parseLong" "(Ljava/lang/String;)J"
                                                                        (dex-invoke-virtual
                                                                          (dex-invoke-virtual left
                                                                            "Ljava/lang/String;" "substring"
                                                                            "(I)Ljava/lang/String;"
                                                                            (dex-add-int modulo 1))
                                                                          "Ljava/lang/String;" "trim"
                                                                          "()Ljava/lang/String;"))))))
              (let ((in 0))
                (java-for-each (item "[Ljava/lang/String;"
                                 (dex-invoke-virtual
                                   (dex-invoke-virtual relation "Ljava/lang/String;" "substring"
                                     "(I)Ljava/lang/String;" (dex-add-int at (if (dex-if-nez not) 2 1)))
                                   "Ljava/lang/String;" "split" "(Ljava/lang/String;)[Ljava/lang/String;"
                                   (dex-const-string ",")))
                  (let ((dots (dex-invoke-virtual item "Ljava/lang/String;" "indexOf" "(Ljava/lang/String;)I"
                                (dex-const-string ".."))))
                    (if (dex-if-ltz dots)
                      (setq in (dex-or-int in (b2i (dex-if-eqz (dex-cmpl-double value (dex-long-to-double (dex-invoke-static
                                                                                                            "Ljava/lang/Long;"
                                                                                                            "parseLong"
                                                                                                            "(Ljava/lang/String;)J"
                                                                                                            (dex-invoke-virtual
                                                                                                              item
                                                                                                              "Ljava/lang/String;"
                                                                                                              "trim"
                                                                                                              "()Ljava/lang/String;"))))))))
                      (setq in (dex-or-int in (b2i (and
                                                     (and
                                                       (dex-if-eqz (dex-cmpl-double value (dex-invoke-static
                                                                                            "Ljava/lang/Math;"
                                                                                            "floor" "(D)D"
                                                                                            value)))
                                                       (dex-if-gez (dex-cmpl-double value (dex-long-to-double (dex-invoke-static
                                                                                                                "Ljava/lang/Long;"
                                                                                                                "parseLong"
                                                                                                                "(Ljava/lang/String;)J"
                                                                                                                (dex-invoke-virtual
                                                                                                                  (dex-invoke-virtual
                                                                                                                    item
                                                                                                                    "Ljava/lang/String;"
                                                                                                                    "substring"
                                                                                                                    "(II)Ljava/lang/String;"
                                                                                                                    0
                                                                                                                    dots)
                                                                                                                  "Ljava/lang/String;"
                                                                                                                  "trim"
                                                                                                                  "()Ljava/lang/String;"))))))
                                                     (dex-if-lez (dex-cmpg-double value (dex-long-to-double (dex-invoke-static
                                                                                                              "Ljava/lang/Long;"
                                                                                                              "parseLong"
                                                                                                              "(Ljava/lang/String;)J"
                                                                                                              (dex-invoke-virtual
                                                                                                                (dex-invoke-virtual
                                                                                                                  item
                                                                                                                  "Ljava/lang/String;"
                                                                                                                  "substring"
                                                                                                                  "(I)Ljava/lang/String;"
                                                                                                                  (dex-add-int
                                                                                                                    dots
                                                                                                                    2))
                                                                                                                "Ljava/lang/String;"
                                                                                                                "trim"
                                                                                                                "()Ljava/lang/String;"))))))))))))
                (java-return (b2i (dex-if-ne in not))))))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "DEFAULT" :self (java-new :self "(Ljava/lang/String;)V" (dex-const-string "")))
    (dex-sput-object :self "RULES" "[[Ljava/lang/String;"
      (java-array "[[Ljava/lang/String;"
        (java-array "[Ljava/lang/String;" (dex-const-string "one: i = 0 or n = 1")
          (dex-const-string "am as bn doi fa gu hi kn pcm zu"))
        (java-array "[Ljava/lang/String;" (dex-const-string "one: i = 0 or n = 1;few: n = 2..10")
          (dex-const-string "shi"))
        (java-array "[Ljava/lang/String;" (dex-const-string "one: i = 0,1") (dex-const-string "ff hy kab"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: i = 0,1;many: e = 0 and i != 0 and i % 1000000 = 0 and v = 0 or e != 0..5")
          (dex-const-string "fr"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: i = 0..1;many: e = 0 and i != 0 and i % 1000000 = 0 and v = 0 or e != 0..5")
          (dex-const-string "pt"))
        (java-array "[Ljava/lang/String;" (dex-const-string "one: i = 1 and v = 0")
          (dex-const-string "ast de en et fi fy gl ia lij nl sc sv sw ur yi"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: i = 1 and v = 0 or i = 0 and v != 0;two: i = 2 and v = 0")
          (dex-const-string "he"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: i = 1 and v = 0;few: i = 2..4 and v = 0;many: v != 0")
          (dex-const-string "cs sk"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: i = 1 and v = 0;few: v != 0 or n = 0 or n != 1 and n % 100 = 1..19")
          (dex-const-string "ro"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: i = 1 and v = 0;few: v = 0 and i % 10 = 2..4 and i % 100 != 12..14;many: v = 0 and i != 1 and i % 10 = 0..1 or v = 0 and i % 10 = 5..9 or v = 0 and i % 100 = 12..14")
          (dex-const-string "pl"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: i = 1 and v = 0;many: e = 0 and i != 0 and i % 1000000 = 0 and v = 0 or e != 0..5")
          (dex-const-string "ca it pt_PT vec"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: n % 10 = 1 and n % 100 != 11,71,91;two: n % 10 = 2 and n % 100 != 12,72,92;few: n % 10 = 3..4,9 and n % 100 != 10..19,70..79,90..99;many: n != 0 and n % 1000000 = 0")
          (dex-const-string "br"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: n % 10 = 1 and n % 100 != 11..19;few: n % 10 = 2..9 and n % 100 != 11..19;many: f != 0")
          (dex-const-string "lt"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: n % 10 = 1 and n % 100 != 11;few: n % 10 = 2..4 and n % 100 != 12..14;many: n % 10 = 0 or n % 10 = 5..9 or n % 100 = 11..14")
          (dex-const-string "be"))
        (java-array "[Ljava/lang/String;" (dex-const-string "one: n = 0,1 or i = 0 and f = 1")
          (dex-const-string "si"))
        (java-array "[Ljava/lang/String;" (dex-const-string "one: n = 0..1")
          (dex-const-string "ak bho csw ln mg nso pa ti"))
        (java-array "[Ljava/lang/String;" (dex-const-string "one: n = 0..1 or n = 11..99")
          (dex-const-string "tzm"))
        (java-array "[Ljava/lang/String;" (dex-const-string "one: n = 1")
          (dex-const-string
            "af asa az bem bez bg brx ce cgg chr ckb ee el eo eu fo fur gsw ha haw hu jgo jmc ka kk kkj kl ks ksb ku ky lb lg mas mgo ml mn mr nb nd ne nn nnh no nyn om or os ps rm rof rwk saq sd seh sn so sq st syr ta te teo tk tn tr ug uz vun wae xh xog"))
        (java-array "[Ljava/lang/String;" (dex-const-string "one: n = 1 or t != 0 and i = 0,1")
          (dex-const-string "da"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: n = 1,11;two: n = 2,12;few: n = 3..10,13..19") (dex-const-string "gd"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: n = 1;two: n = 2;few: n = 0 or n % 100 = 3..10;many: n % 100 = 11..19")
          (dex-const-string "mt"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: n = 1;two: n = 2;few: n = 3..6;many: n = 7..10") (dex-const-string "ga"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: n = 1;many: e = 0 and i != 0 and i % 1000000 = 0 and v = 0 or e != 0..5")
          (dex-const-string "es"))
        (java-array "[Ljava/lang/String;" (dex-const-string "one: n = 1;two: n = 2")
          (dex-const-string "naq sat se smn sms"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: t = 0 and i % 10 = 1 and i % 100 != 11 or t % 10 = 1 and t % 100 != 11")
          (dex-const-string "is"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "one: v = 0 and i % 10 = 1 and i % 100 != 11 or f % 10 = 1 and f % 100 != 11")
          (dex-const-string "mk"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: v = 0 and i % 10 = 1 and i % 100 != 11 or f % 10 = 1 and f % 100 != 11;few: v = 0 and i % 10 = 2..4 and i % 100 != 12..14 or f % 10 = 2..4 and f % 100 != 12..14")
          (dex-const-string "bs hr sr"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: v = 0 and i % 10 = 1 and i % 100 != 11;few: v = 0 and i % 10 = 2..4 and i % 100 != 12..14;many: v = 0 and i % 10 = 0 or v = 0 and i % 10 = 5..9 or v = 0 and i % 100 = 11..14")
          (dex-const-string "ru uk"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: v = 0 and i % 10 = 1;two: v = 0 and i % 10 = 2;few: v = 0 and i % 100 = 0,20,40,60,80;many: v != 0")
          (dex-const-string "gv"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: v = 0 and i % 100 = 1 or f % 100 = 1;two: v = 0 and i % 100 = 2 or f % 100 = 2;few: v = 0 and i % 100 = 3..4 or f % 100 = 3..4")
          (dex-const-string "dsb hsb"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: v = 0 and i % 100 = 1;two: v = 0 and i % 100 = 2;few: v = 0 and i % 100 = 3..4 or v != 0")
          (dex-const-string "sl"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "one: v = 0 and i = 1,2,3 or v = 0 and i % 10 != 4,6,9 or v != 0 and f % 10 != 4,6,9")
          (dex-const-string "ceb fil"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "zero: n % 10 = 0 or n % 100 = 11..19 or v = 2 and f % 100 = 11..19;one: n % 10 = 1 and n % 100 != 11 or v = 2 and f % 10 = 1 and f % 100 != 11 or v != 2 and f % 10 = 1")
          (dex-const-string "lv"))
        (java-array "[Ljava/lang/String;" (dex-const-string "zero: n = 0;one: i = 0,1 and n != 0")
          (dex-const-string "lag"))
        (java-array "[Ljava/lang/String;" (dex-const-string "zero: n = 0;one: n = 1")
          (dex-const-string "blo ksh"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string
            "zero: n = 0;one: n = 1;two: n % 100 = 2,22,42,62,82 or n % 1000 = 0 and n % 100000 = 1000..20000,40000,60000,80000 or n != 0 and n % 1000000 = 100000;few: n % 100 = 3,23,43,63,83;many: n != 1 and n % 100 = 1,21,41,61,81")
          (dex-const-string "kw"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "zero: n = 0;one: n = 1;two: n = 2;few: n % 100 = 3..10;many: n % 100 = 11..99")
          (dex-const-string "ar"))
        (java-array "[Ljava/lang/String;"
          (dex-const-string "zero: n = 0;one: n = 1;two: n = 2;few: n = 3;many: n = 6")
          (dex-const-string "cy"))))))
(java-class "Landroid/icu/util/ULocale;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/io/Serializable;" "Ljava/lang/Comparable;")
    :access (:public :final) :source "android/icu/util/ULocale.java")
  (:field "serialVersionUID" "J" (:private :static :final) 1)
  (:field "LIKELY" "Ljava/util/Map;" (:private :static :final))
  (:field "ROOT" "Landroid/icu/util/ULocale;" (:public :static :final))
  (:field "ENGLISH" "Landroid/icu/util/ULocale;" (:public :static :final))
  (:field "US" "Landroid/icu/util/ULocale;" (:public :static :final))
  (:field "JAPANESE" "Landroid/icu/util/ULocale;" (:public :static :final))
  (:field "CHINESE" "Landroid/icu/util/ULocale;" (:public :static :final))
  (:field "locale" "Ljava/util/Locale;" (:private :final))
  (:method "<init>" "(Ljava/util/Locale;)V" (locale) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "locale" "Ljava/util/Locale;" locale))
  (:method "<init>" "(Ljava/lang/String;)V" (locale-id) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/util/Locale;)V"
      (dex-invoke-static "Ljava/util/Locale;" "forLanguageTag" "(Ljava/lang/String;)Ljava/util/Locale;"
        (dex-invoke-virtual locale-id "Ljava/lang/String;" "replace" "(CC)Ljava/lang/String;" 95 45))))
  (:method "forLocale" "(Ljava/util/Locale;)Landroid/icu/util/ULocale;" (loc) (:public :static)
    (java-return (if (dex-if-eqz loc) 0 (java-new :self "(Ljava/util/Locale;)V" loc))))
  (:method "forLanguageTag" "(Ljava/lang/String;)Landroid/icu/util/ULocale;" (language-tag) (:public :static)
    (java-return (java-new :self "(Ljava/util/Locale;)V"
                   (dex-invoke-static "Ljava/util/Locale;" "forLanguageTag"
                     "(Ljava/lang/String;)Ljava/util/Locale;" language-tag))))
  (:method "getDefault" "()Landroid/icu/util/ULocale;" () (:public :static)
    (java-return (java-new :self "(Ljava/util/Locale;)V"
                   (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;"))))
  (:method "toLocale" "()Ljava/util/Locale;" () (:public)
    (java-return (java-field "locale" "Ljava/util/Locale;")))
  (:method "getLanguage" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "locale" "Ljava/util/Locale;") "Ljava/util/Locale;"
                   "getLanguage" "()Ljava/lang/String;")))
  (:method "getScript" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "locale" "Ljava/util/Locale;") "Ljava/util/Locale;"
                   "getScript" "()Ljava/lang/String;")))
  (:method "getCountry" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "locale" "Ljava/util/Locale;") "Ljava/util/Locale;"
                   "getCountry" "()Ljava/lang/String;")))
  (:method "getVariant" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "locale" "Ljava/util/Locale;") "Ljava/util/Locale;"
                   "getVariant" "()Ljava/lang/String;")))
  (:method "toLanguageTag" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "locale" "Ljava/util/Locale;") "Ljava/util/Locale;"
                   "toLanguageTag" "()Ljava/lang/String;")))
  (:method "addLikelySubtags" "(Landroid/icu/util/ULocale;)Landroid/icu/util/ULocale;" (loc) (:public :static)
    (let ((lang (dex-invoke-virtual loc :self "getLanguage" "()Ljava/lang/String;")))
      (let ((script (dex-invoke-virtual loc :self "getScript" "()Ljava/lang/String;")))
        (let ((region (dex-invoke-virtual loc :self "getCountry" "()Ljava/lang/String;")))
          (let ((likely (dex-check-cast "[Ljava/lang/String;"
                          (dex-invoke-interface (dex-sget-object :self "LIKELY" "Ljava/util/Map;")
                            "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                            (if (dex-if-nez (dex-invoke-virtual lang "Ljava/lang/String;" "isEmpty" "()Z"))
                              (dex-const-string "en")
                              lang)))))
            (when (dex-if-eqz likely) (java-return loc))
            (when (and
                    (and
                      (dex-if-nez (dex-invoke-virtual lang "Ljava/lang/String;" "equals"
                                    "(Ljava/lang/Object;)Z" (dex-const-string "zh")))
                      (dex-if-nez (dex-invoke-virtual script "Ljava/lang/String;" "isEmpty" "()Z")))
                    (or
                      (or
                        (dex-if-nez (dex-invoke-virtual region "Ljava/lang/String;" "equals"
                                      "(Ljava/lang/Object;)Z" (dex-const-string "TW")))
                        (dex-if-nez (dex-invoke-virtual region "Ljava/lang/String;" "equals"
                                      "(Ljava/lang/Object;)Z" (dex-const-string "HK"))))
                      (dex-if-nez (dex-invoke-virtual region "Ljava/lang/String;" "equals"
                                    "(Ljava/lang/Object;)Z" (dex-const-string "MO")))))
              (setq script (dex-const-string "Hant")))
            (let ((b (dex-invoke-virtual (java-new "Ljava/util/Locale$Builder;" "()V")
                       "Ljava/util/Locale$Builder;" "setLocale"
                       "(Ljava/util/Locale;)Ljava/util/Locale$Builder;"
                       (dex-iget-object loc :self "locale" "Ljava/util/Locale;"))))
              (when (dex-if-nez (dex-invoke-virtual lang "Ljava/lang/String;" "isEmpty" "()Z"))
                (dex-invoke-virtual b "Ljava/util/Locale$Builder;" "setLanguage"
                  "(Ljava/lang/String;)Ljava/util/Locale$Builder;" (dex-const-string "en")))
              (when (dex-if-nez (dex-invoke-virtual script "Ljava/lang/String;" "isEmpty" "()Z"))
                (dex-invoke-virtual b "Ljava/util/Locale$Builder;" "setScript"
                  "(Ljava/lang/String;)Ljava/util/Locale$Builder;" (dex-aget-object likely 0)))
              (when (dex-if-nez (dex-invoke-virtual region "Ljava/lang/String;" "isEmpty" "()Z"))
                (dex-invoke-virtual b "Ljava/util/Locale$Builder;" "setRegion"
                  "(Ljava/lang/String;)Ljava/util/Locale$Builder;"
                  (if (and
                        (dex-if-nez (dex-invoke-virtual lang "Ljava/lang/String;" "equals"
                                      "(Ljava/lang/Object;)Z" (dex-const-string "zh")))
                        (dex-if-nez (dex-invoke-virtual (dex-const-string "Hant") "Ljava/lang/String;"
                                      "equals" "(Ljava/lang/Object;)Z" script)))
                    (dex-const-string "TW")
                    (dex-aget-object likely 1))))
              (java-return (java-new :self "(Ljava/util/Locale;)V"
                             (dex-invoke-virtual b "Ljava/util/Locale$Builder;" "build" "()Ljava/util/Locale;")))))))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((u 0))
      (block method
        (java-return (b2i (and
                            (java-instance u :self o)
                            (dex-if-nez (dex-invoke-virtual (java-field "locale" "Ljava/util/Locale;")
                                          "Ljava/util/Locale;" "equals" "(Ljava/lang/Object;)Z"
                                          (dex-iget-object u :self "locale" "Ljava/util/Locale;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "locale" "Ljava/util/Locale;") "Ljava/util/Locale;"
                   "hashCode" "()I")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "locale" "Ljava/util/Locale;") "Ljava/util/Locale;"
                   "toString" "()Ljava/lang/String;")))
  (:method "compareTo" "(Landroid/icu/util/ULocale;)I" (other) (:public)
    (java-return (dex-invoke-virtual (dex-invoke-virtual this :self "toString" "()Ljava/lang/String;")
                   "Ljava/lang/String;" "compareTo" "(Ljava/lang/String;)I"
                   (dex-invoke-virtual other :self "toString" "()Ljava/lang/String;"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "LIKELY" "Ljava/util/Map;"
      (dex-invoke-static "Ljava/util/Map;" "ofEntries" "([Ljava/util/Map$Entry;)Ljava/util/Map;"
        (java-array "[Ljava/util/Map$Entry;"
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "ar")
            (java-array "[Ljava/lang/String;" (dex-const-string "Arab") (dex-const-string "EG")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "bn")
            (java-array "[Ljava/lang/String;" (dex-const-string "Beng") (dex-const-string "BD")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "de")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "DE")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "el")
            (java-array "[Ljava/lang/String;" (dex-const-string "Grek") (dex-const-string "GR")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "en")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "US")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "es")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "ES")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "fa")
            (java-array "[Ljava/lang/String;" (dex-const-string "Arab") (dex-const-string "IR")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "fr")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "FR")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "he")
            (java-array "[Ljava/lang/String;" (dex-const-string "Hebr") (dex-const-string "IL")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "hi")
            (java-array "[Ljava/lang/String;" (dex-const-string "Deva") (dex-const-string "IN")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "id")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "ID")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "it")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "IT")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "ja")
            (java-array "[Ljava/lang/String;" (dex-const-string "Jpan") (dex-const-string "JP")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "ko")
            (java-array "[Ljava/lang/String;" (dex-const-string "Kore") (dex-const-string "KR")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "nl")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "NL")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "pl")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "PL")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "pt")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "BR")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "ru")
            (java-array "[Ljava/lang/String;" (dex-const-string "Cyrl") (dex-const-string "RU")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "sv")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "SE")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "th")
            (java-array "[Ljava/lang/String;" (dex-const-string "Thai") (dex-const-string "TH")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "tr")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "TR")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "uk")
            (java-array "[Ljava/lang/String;" (dex-const-string "Cyrl") (dex-const-string "UA")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "vi")
            (java-array "[Ljava/lang/String;" (dex-const-string "Latn") (dex-const-string "VN")))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "zh")
            (java-array "[Ljava/lang/String;" (dex-const-string "Hans") (dex-const-string "CN"))))))
    (dex-sput-object :self "ROOT"
      :self (java-new :self "(Ljava/util/Locale;)V"
              (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")))
    (dex-sput-object :self "ENGLISH"
      :self (java-new :self "(Ljava/util/Locale;)V"
              (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;")))
    (dex-sput-object :self "US"
      :self (java-new :self "(Ljava/util/Locale;)V"
              (dex-sget-object "Ljava/util/Locale;" "US" "Ljava/util/Locale;")))
    (dex-sput-object :self "JAPANESE"
      :self (java-new :self "(Ljava/util/Locale;)V"
              (dex-sget-object "Ljava/util/Locale;" "JAPANESE" "Ljava/util/Locale;")))
    (dex-sput-object :self "CHINESE"
      :self (java-new :self "(Ljava/util/Locale;)V"
              (dex-sget-object "Ljava/util/Locale;" "CHINESE" "Ljava/util/Locale;")))))
