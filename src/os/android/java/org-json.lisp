;;;; org-json.lisp - Java classes of org-json, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Lorg/json/JSON;"
  (:super "Ljava/lang/Object;" :access (:final) :source "org/json/JSON.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "checkDouble" "(D)D" (d) (:static)
    (when (or
            (dex-if-nez (dex-invoke-static "Ljava/lang/Double;" "isInfinite" "(D)Z" d))
            (dex-if-nez (dex-invoke-static "Ljava/lang/Double;" "isNaN" "(D)Z" d)))
      (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                   (java-string "Forbidden numeric value: " ("D" d)))))
    (java-return d))
  (:method "toBoolean" "(Ljava/lang/Object;)Ljava/lang/Boolean;" (value) (:static)
    :form
    (let ((b 0) (s 0))
      (block method
        (when (java-instance b "Ljava/lang/Boolean;" value) (java-return b))
        (when (java-instance s "Ljava/lang/String;" value)
          (progn
            (when (dex-if-nez (dex-invoke-virtual (dex-const-string "true") "Ljava/lang/String;"
                                "equalsIgnoreCase" "(Ljava/lang/String;)Z" s))
              (java-return (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 1)))
            (when (dex-if-nez (dex-invoke-virtual (dex-const-string "false") "Ljava/lang/String;"
                                "equalsIgnoreCase" "(Ljava/lang/String;)Z" s))
              (java-return (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 0)))))
        (java-return 0))))
  (:method "toDouble" "(Ljava/lang/Object;)Ljava/lang/Double;" (value) (:static)
    :form
    (let ((d 0) (n 0) (s 0))
      (block method
        (when (java-instance d "Ljava/lang/Double;" value) (java-return d))
        (when (java-instance n "Ljava/lang/Number;" value)
          (java-return (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
                         (dex-invoke-virtual n "Ljava/lang/Number;" "doubleValue" "()D"))))
        (when (java-instance s "Ljava/lang/String;" value)
          (dex-try
            (java-return (dex-invoke-static "Ljava/lang/Double;" "valueOf"
                           "(Ljava/lang/String;)Ljava/lang/Double;" s))
            (:catch ("Ljava/lang/NumberFormatException;") ignored)))
        (java-return 0))))
  (:method "toInteger" "(Ljava/lang/Object;)Ljava/lang/Integer;" (value) (:static)
    :form
    (let ((i 0) (n 0) (s 0))
      (block method
        (when (java-instance i "Ljava/lang/Integer;" value) (java-return i))
        (when (java-instance n "Ljava/lang/Number;" value)
          (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                         (dex-invoke-virtual n "Ljava/lang/Number;" "intValue" "()I"))))
        (when (java-instance s "Ljava/lang/String;" value)
          (dex-try
            (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                           (dex-double-to-int (dex-invoke-static "Ljava/lang/Double;" "parseDouble"
                                                "(Ljava/lang/String;)D" s))))
            (:catch ("Ljava/lang/NumberFormatException;") ignored)))
        (java-return 0))))
  (:method "toLong" "(Ljava/lang/Object;)Ljava/lang/Long;" (value) (:static)
    :form
    (let ((l 0) (n 0) (s 0))
      (block method
        (when (java-instance l "Ljava/lang/Long;" value) (java-return l))
        (when (java-instance n "Ljava/lang/Number;" value)
          (java-return (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                         (dex-invoke-virtual n "Ljava/lang/Number;" "longValue" "()J"))))
        (when (java-instance s "Ljava/lang/String;" value)
          (dex-try
            (java-return (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                           (dex-double-to-long (dex-invoke-static "Ljava/lang/Double;" "parseDouble"
                                                 "(Ljava/lang/String;)D" s))))
            (:catch ("Ljava/lang/NumberFormatException;") ignored)))
        (java-return 0))))
  (:method "toString" "(Ljava/lang/Object;)Ljava/lang/String;" (value) (:static)
    :form
    (let ((s 0))
      (block method
        (when (java-instance s "Ljava/lang/String;" value) (java-return s))
        (java-return (if (dex-if-nez value)
                       (dex-invoke-static "Lsnx/dalvik/Digits;" "valueOf"
                         "(Ljava/lang/Object;)Ljava/lang/String;" value)
                       0)))))
  (:method "typeMismatch" "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;"
      (index-or-name actual required-type) (:static)
    (when (dex-if-eqz actual)
      (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                   (java-string "Value at " ("Ljava/lang/Object;" index-or-name) " is null."))))
    (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                 (java-string "Value " ("Ljava/lang/Object;" actual) " at "
                   ("Ljava/lang/Object;" index-or-name) " of type "
                   ("Ljava/lang/String;" (dex-invoke-virtual
                                           (dex-invoke-virtual actual "Ljava/lang/Object;" "getClass"
                                             "()Ljava/lang/Class;") "Ljava/lang/Class;" "getName"
                                           "()Ljava/lang/String;")) " cannot be converted to "
                   ("Ljava/lang/String;" required-type)))))
  (:method "typeMismatch" "(Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;"
      (actual required-type) (:static)
    (when (dex-if-eqz actual)
      (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Value is null."))))
    (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                 (java-string "Value " ("Ljava/lang/Object;" actual) " of type "
                   ("Ljava/lang/String;" (dex-invoke-virtual
                                           (dex-invoke-virtual actual "Ljava/lang/Object;" "getClass"
                                             "()Ljava/lang/Class;") "Ljava/lang/Class;" "getName"
                                           "()Ljava/lang/String;")) " cannot be converted to "
                   ("Ljava/lang/String;" required-type))))))
(java-class "Lorg/json/JSONArray;"
  (:super "Ljava/lang/Object;" :access (:public) :source "org/json/JSONArray.java")
  (:field "values" "Ljava/util/List;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "values" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "<init>" "(Ljava/util/Collection;)V" (copy-from) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "()V")
    (when (dex-if-nez copy-from)
      (java-for-each (o "Ljava/util/Collection;" copy-from)
        (dex-invoke-virtual this :self "put" "(Ljava/lang/Object;)Lorg/json/JSONArray;"
          (dex-invoke-static "Lorg/json/JSONObject;" "wrap" "(Ljava/lang/Object;)Ljava/lang/Object;" o)))))
  (:method "<init>" "(Lorg/json/JSONTokener;)V" (read-from) (:public :constructor)
    :form
    (let ((a 0))
      (block method
        (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
        (let ((object (dex-invoke-virtual read-from "Lorg/json/JSONTokener;" "nextValue"
                        "()Ljava/lang/Object;")))
          (when (not (java-instance a :self object))
            (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                         "(Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;" object
                         (dex-const-string "JSONArray"))))
          (java-set-field "values" "Ljava/util/List;" (dex-iget-object a :self "values" "Ljava/util/List;"))))))
  (:method "<init>" "(Ljava/lang/String;)V" (json) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Lorg/json/JSONTokener;)V"
      (java-new "Lorg/json/JSONTokener;" "(Ljava/lang/String;)V" json)))
  (:method "<init>" "(Ljava/lang/Object;)V" (array) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (not (dex-if-nez (dex-invoke-virtual
                             (dex-invoke-virtual array "Ljava/lang/Object;" "getClass" "()Ljava/lang/Class;")
                             "Ljava/lang/Class;" "isArray" "()Z")))
      (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                   (java-string "Not a primitive array: "
                     ("Ljava/lang/Object;" (dex-invoke-virtual array "Ljava/lang/Object;" "getClass"
                                             "()Ljava/lang/Class;"))))))
    (let ((length (dex-invoke-static "Ljava/lang/reflect/Array;" "getLength" "(Ljava/lang/Object;)I" array)))
      (java-set-field "values" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "(I)V" length))
      (let* ((i 0))
        (java-loop ((dex-if-lt i length) (setq i (dex-add-int i 1)))
          (dex-invoke-virtual this :self "put" "(Ljava/lang/Object;)Lorg/json/JSONArray;"
            (dex-invoke-static "Lorg/json/JSONObject;" "wrap" "(Ljava/lang/Object;)Ljava/lang/Object;"
              (dex-invoke-static "Ljava/lang/reflect/Array;" "get" "(Ljava/lang/Object;I)Ljava/lang/Object;"
                array i)))))))
  (:method "length" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "size"
                   "()I")))
  (:method "put" "(Z)Lorg/json/JSONArray;" (value) (:public)
    (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" value))
    (java-return this))
  (:method "put" "(D)Lorg/json/JSONArray;" (value) (:public)
    (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
        (dex-invoke-static "Lorg/json/JSON;" "checkDouble" "(D)D" value)))
    (java-return this))
  (:method "put" "(I)Lorg/json/JSONArray;" (value) (:public)
    (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value))
    (java-return this))
  (:method "put" "(J)Lorg/json/JSONArray;" (value) (:public)
    (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z" (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value))
    (java-return this))
  (:method "put" "(Ljava/lang/Object;)Lorg/json/JSONArray;" (value) (:public)
    (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z" value)
    (java-return this))
  (:method "checkedPut" "(Ljava/lang/Object;)V" (value) ()
    :form
    (let ((n 0))
      (block method
        (when (java-instance n "Ljava/lang/Number;" value)
          (dex-invoke-static "Lorg/json/JSON;" "checkDouble" "(D)D"
            (dex-invoke-virtual n "Ljava/lang/Number;" "doubleValue" "()D")))
        (dex-invoke-virtual this :self "put" "(Ljava/lang/Object;)Lorg/json/JSONArray;" value))))
  (:method "put" "(IZ)Lorg/json/JSONArray;" (index value) (:public)
    (java-return (dex-invoke-virtual this :self "put" "(ILjava/lang/Object;)Lorg/json/JSONArray;" index
                   (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" value))))
  (:method "put" "(ID)Lorg/json/JSONArray;" (index value) (:public)
    (java-return (dex-invoke-virtual this :self "put" "(ILjava/lang/Object;)Lorg/json/JSONArray;" index
                   (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;" value))))
  (:method "put" "(II)Lorg/json/JSONArray;" (index value) (:public)
    (java-return (dex-invoke-virtual this :self "put" "(ILjava/lang/Object;)Lorg/json/JSONArray;" index
                   (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value))))
  (:method "put" "(IJ)Lorg/json/JSONArray;" (index value) (:public)
    (java-return (dex-invoke-virtual this :self "put" "(ILjava/lang/Object;)Lorg/json/JSONArray;" index
                   (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value))))
  (:method "put" "(ILjava/lang/Object;)Lorg/json/JSONArray;" (index value) (:public)
    :form
    (let ((n 0))
      (block method
        (when (java-instance n "Ljava/lang/Number;" value)
          (dex-invoke-static "Lorg/json/JSON;" "checkDouble" "(D)D"
            (dex-invoke-virtual n "Ljava/lang/Number;" "doubleValue" "()D")))
        (java-loop ((dex-if-le
                      (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "size"
                        "()I") index))
          (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "add"
            "(Ljava/lang/Object;)Z" 0))
        (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "set"
          "(ILjava/lang/Object;)Ljava/lang/Object;" index value)
        (java-return this))))
  (:method "isNull" "(I)Z" (index) (:public)
    (let ((value (dex-invoke-virtual this :self "opt" "(I)Ljava/lang/Object;" index)))
      (java-return (b2i (or
                          (dex-if-eqz value)
                          (dex-if-eq value (dex-sget-object "Lorg/json/JSONObject;" "NULL"
                                             "Ljava/lang/Object;")))))))
  (:method "get" "(I)Ljava/lang/Object;" (index) (:public)
    (dex-try
      (let ((value (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "get"
                     "(I)Ljava/lang/Object;" index)))
        (when (dex-if-eqz value)
          (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                       (java-string "Value at " ("I" index) " is null."))))
        (java-return value))
      (:catch ("Ljava/lang/IndexOutOfBoundsException;") e
        (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                     (java-string "Index " ("I" index) " out of range [0.."
                       ("I" (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;"
                              "size" "()I")) ")") e)))))
  (:method "opt" "(I)Ljava/lang/Object;" (index) (:public)
    (java-return (if (or
                       (dex-if-ltz index)
                       (dex-if-ge index (dex-invoke-interface (java-field "values" "Ljava/util/List;")
                                          "Ljava/util/List;" "size" "()I")))
                   0
                   (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "get"
                     "(I)Ljava/lang/Object;" index))))
  (:method "remove" "(I)Ljava/lang/Object;" (index) (:public)
    (java-return (if (or
                       (dex-if-ltz index)
                       (dex-if-ge index (dex-invoke-interface (java-field "values" "Ljava/util/List;")
                                          "Ljava/util/List;" "size" "()I")))
                   0
                   (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "remove"
                     "(I)Ljava/lang/Object;" index))))
  (:method "getBoolean" "(I)Z" (index) (:public)
    (let ((object (dex-invoke-virtual this :self "get" "(I)Ljava/lang/Object;" index)))
      (let ((result (dex-invoke-static "Lorg/json/JSON;" "toBoolean" "(Ljava/lang/Object;)Ljava/lang/Boolean;"
                      object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;"
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" index)
                       object (dex-const-string "boolean"))))
        (java-return (dex-invoke-virtual result "Ljava/lang/Boolean;" "booleanValue" "()Z")))))
  (:method "optBoolean" "(I)Z" (index) (:public)
    (java-return (dex-invoke-virtual this :self "optBoolean" "(IZ)Z" index 0)))
  (:method "optBoolean" "(IZ)Z" (index fallback) (:public)
    (let ((r (dex-invoke-static "Lorg/json/JSON;" "toBoolean" "(Ljava/lang/Object;)Ljava/lang/Boolean;"
               (dex-invoke-virtual this :self "opt" "(I)Ljava/lang/Object;" index))))
      (java-return (if (dex-if-nez r)
                     (dex-invoke-virtual r "Ljava/lang/Boolean;" "booleanValue" "()Z")
                     fallback))))
  (:method "getDouble" "(I)D" (index) (:public)
    (let ((object (dex-invoke-virtual this :self "get" "(I)Ljava/lang/Object;" index)))
      (let ((result (dex-invoke-static "Lorg/json/JSON;" "toDouble" "(Ljava/lang/Object;)Ljava/lang/Double;"
                      object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;"
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" index)
                       object (dex-const-string "double"))))
        (java-return (dex-invoke-virtual result "Ljava/lang/Double;" "doubleValue" "()D")))))
  (:method "optDouble" "(I)D" (index) (:public)
    (java-return (dex-invoke-virtual this :self "optDouble" "(ID)D" index
                   (dex-sget-wide "Ljava/lang/Double;" "NaN" "D"))))
  (:method "optDouble" "(ID)D" (index fallback) (:public)
    (let ((r (dex-invoke-static "Lorg/json/JSON;" "toDouble" "(Ljava/lang/Object;)Ljava/lang/Double;"
               (dex-invoke-virtual this :self "opt" "(I)Ljava/lang/Object;" index))))
      (java-return (if (dex-if-nez r)
                     (dex-invoke-virtual r "Ljava/lang/Double;" "doubleValue" "()D")
                     fallback))))
  (:method "getInt" "(I)I" (index) (:public)
    (let ((object (dex-invoke-virtual this :self "get" "(I)Ljava/lang/Object;" index)))
      (let ((result (dex-invoke-static "Lorg/json/JSON;" "toInteger" "(Ljava/lang/Object;)Ljava/lang/Integer;"
                      object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;"
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" index)
                       object (dex-const-string "int"))))
        (java-return (dex-invoke-virtual result "Ljava/lang/Integer;" "intValue" "()I")))))
  (:method "optInt" "(I)I" (index) (:public)
    (java-return (dex-invoke-virtual this :self "optInt" "(II)I" index 0)))
  (:method "optInt" "(II)I" (index fallback) (:public)
    (let ((r (dex-invoke-static "Lorg/json/JSON;" "toInteger" "(Ljava/lang/Object;)Ljava/lang/Integer;"
               (dex-invoke-virtual this :self "opt" "(I)Ljava/lang/Object;" index))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "Ljava/lang/Integer;" "intValue" "()I") fallback))))
  (:method "getLong" "(I)J" (index) (:public)
    (let ((object (dex-invoke-virtual this :self "get" "(I)Ljava/lang/Object;" index)))
      (let ((result (dex-invoke-static "Lorg/json/JSON;" "toLong" "(Ljava/lang/Object;)Ljava/lang/Long;"
                      object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;"
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" index)
                       object (dex-const-string "long"))))
        (java-return (dex-invoke-virtual result "Ljava/lang/Long;" "longValue" "()J")))))
  (:method "optLong" "(I)J" (index) (:public)
    (java-return (dex-invoke-virtual this :self "optLong" "(IJ)J" index 0)))
  (:method "optLong" "(IJ)J" (index fallback) (:public)
    (let ((r (dex-invoke-static "Lorg/json/JSON;" "toLong" "(Ljava/lang/Object;)Ljava/lang/Long;"
               (dex-invoke-virtual this :self "opt" "(I)Ljava/lang/Object;" index))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "Ljava/lang/Long;" "longValue" "()J") fallback))))
  (:method "getString" "(I)Ljava/lang/String;" (index) (:public)
    (let ((object (dex-invoke-virtual this :self "get" "(I)Ljava/lang/Object;" index)))
      (let ((result (dex-invoke-static "Lorg/json/JSON;" "toString" "(Ljava/lang/Object;)Ljava/lang/String;"
                      object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;"
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" index)
                       object (dex-const-string "String"))))
        (java-return result))))
  (:method "optString" "(I)Ljava/lang/String;" (index) (:public)
    (java-return (dex-invoke-virtual this :self "optString" "(ILjava/lang/String;)Ljava/lang/String;" index
                   (dex-const-string ""))))
  (:method "optString" "(ILjava/lang/String;)Ljava/lang/String;" (index fallback) (:public)
    (let ((r (dex-invoke-static "Lorg/json/JSON;" "toString" "(Ljava/lang/Object;)Ljava/lang/String;"
               (dex-invoke-virtual this :self "opt" "(I)Ljava/lang/Object;" index))))
      (java-return (if (dex-if-nez r) r fallback))))
  (:method "getJSONArray" "(I)Lorg/json/JSONArray;" (index) (:public)
    :form
    (let ((a 0))
      (block method
        (let ((object (dex-invoke-virtual this :self "get" "(I)Ljava/lang/Object;" index)))
          (when (java-instance a :self object) (java-return a))
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;"
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" index)
                       object (dex-const-string "JSONArray")))))))
  (:method "optJSONArray" "(I)Lorg/json/JSONArray;" (index) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (if (java-instance a
                           :self (dex-invoke-virtual this :self "opt" "(I)Ljava/lang/Object;" index))
                       a
                       0)))))
  (:method "getJSONObject" "(I)Lorg/json/JSONObject;" (index) (:public)
    :form
    (let ((o 0))
      (block method
        (let ((object (dex-invoke-virtual this :self "get" "(I)Ljava/lang/Object;" index)))
          (when (java-instance o "Lorg/json/JSONObject;" object) (java-return o))
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;"
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" index)
                       object (dex-const-string "JSONObject")))))))
  (:method "optJSONObject" "(I)Lorg/json/JSONObject;" (index) (:public)
    :form
    (let ((o 0))
      (block method
        (java-return (if (java-instance o "Lorg/json/JSONObject;"
                           (dex-invoke-virtual this :self "opt" "(I)Ljava/lang/Object;" index))
                       o
                       0)))))
  (:method "toJSONObject" "(Lorg/json/JSONArray;)Lorg/json/JSONObject;" (names) (:public)
    (let ((result (java-new "Lorg/json/JSONObject;" "()V")))
      (let ((length (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                      (dex-invoke-virtual names :self "length" "()I")
                      (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "size"
                        "()I"))))
        (when (dex-if-eqz length) (java-return 0))
        (let* ((i 0))
          (java-loop ((dex-if-lt i length) (setq i (dex-add-int i 1)))
            (dex-invoke-virtual result "Lorg/json/JSONObject;" "put"
              "(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;"
              (dex-invoke-static "Lorg/json/JSON;" "toString" "(Ljava/lang/Object;)Ljava/lang/String;"
                (dex-invoke-virtual names :self "opt" "(I)Ljava/lang/Object;" i))
              (dex-invoke-virtual this :self "opt" "(I)Ljava/lang/Object;" i))))
        (java-return result))))
  (:method "join" "(Ljava/lang/String;)Ljava/lang/String;" (separator) (:public)
    (let ((stringer (java-new "Lorg/json/JSONStringer;" "()V")))
      (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "open"
        "(Lorg/json/JSONStringer$Scope;Ljava/lang/String;)Lorg/json/JSONStringer;"
        (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NULL" "Lorg/json/JSONStringer$Scope;")
        (dex-const-string ""))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-interface (java-field "values" "Ljava/util/List;")
                                   "Ljava/util/List;" "size" "()I"))
                    (setq i (dex-add-int i 1)))
          (when (dex-if-gtz i)
            (dex-invoke-virtual
              (dex-iget-object stringer "Lorg/json/JSONStringer;" "out" "Ljava/lang/StringBuilder;")
              "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" separator))
          (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "value"
            "(Ljava/lang/Object;)Lorg/json/JSONStringer;"
            (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "get"
              "(I)Ljava/lang/Object;" i))))
      (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "close"
        "(Lorg/json/JSONStringer$Scope;Lorg/json/JSONStringer$Scope;Ljava/lang/String;)Lorg/json/JSONStringer;"
        (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NULL" "Lorg/json/JSONStringer$Scope;")
        (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NULL" "Lorg/json/JSONStringer$Scope;")
        (dex-const-string ""))
      (java-return (dex-invoke-virtual
                     (dex-iget-object stringer "Lorg/json/JSONStringer;" "out" "Ljava/lang/StringBuilder;")
                     "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (dex-try
      (let ((stringer (java-new "Lorg/json/JSONStringer;" "()V")))
        (dex-invoke-virtual this :self "writeTo" "(Lorg/json/JSONStringer;)V" stringer)
        (java-return (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "toString" "()Ljava/lang/String;")))
      (:catch ("Lorg/json/JSONException;") e (java-return 0))))
  (:method "toString" "(I)Ljava/lang/String;" (indent-spaces) (:public)
    (let ((stringer (java-new "Lorg/json/JSONStringer;" "(I)V" indent-spaces)))
      (dex-invoke-virtual this :self "writeTo" "(Lorg/json/JSONStringer;)V" stringer)
      (java-return (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "toString" "()Ljava/lang/String;"))))
  (:method "writeTo" "(Lorg/json/JSONStringer;)V" (stringer) ()
    (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "array" "()Lorg/json/JSONStringer;")
    (java-for-each (value "Ljava/util/List;" (java-field "values" "Ljava/util/List;"))
      (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "value"
        "(Ljava/lang/Object;)Lorg/json/JSONStringer;" value))
    (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "endArray" "()Lorg/json/JSONStringer;"))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (b2i (and
                            (java-instance a :self o)
                            (dex-if-nez (dex-invoke-interface
                                          (dex-iget-object a :self "values" "Ljava/util/List;")
                                          "Ljava/util/List;" "equals" "(Ljava/lang/Object;)Z"
                                          (java-field "values" "Ljava/util/List;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "values" "Ljava/util/List;") "Ljava/util/List;" "hashCode"
                   "()I"))))
(java-class "Lorg/json/JSONException;"
  (:super "Ljava/lang/Exception;" :access (:public) :source "org/json/JSONException.java")
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;)V" message))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (message cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
      message cause))
  (:method "<init>" "(Ljava/lang/Throwable;)V" (cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/Throwable;)V" cause)))
(java-class "Lorg/json/JSONObject;"
  (:super "Ljava/lang/Object;" :access (:public) :source "org/json/JSONObject.java")
  (:field "NULL" "Ljava/lang/Object;" (:public :static :final))
  (:field "values" "Ljava/util/LinkedHashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "values" "Ljava/util/LinkedHashMap;" (java-new "Ljava/util/LinkedHashMap;" "()V")))
  (:method "<init>" "(Ljava/util/Map;)V" (copy-from) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "()V")
    (java-for-each (o "Ljava/util/Set;" (dex-invoke-interface copy-from "Ljava/util/Map;" "entrySet"
                                          "()Ljava/util/Set;"))
      (let ((e (dex-check-cast "Ljava/util/Map$Entry;" o)))
        (let ((key (dex-check-cast "Ljava/lang/String;"
                     (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;"))))
          (when (dex-if-eqz key)
            (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                         (dex-const-string "key == null"))))
          (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;"
            "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
            (dex-invoke-static :self "wrap" "(Ljava/lang/Object;)Ljava/lang/Object;"
              (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue" "()Ljava/lang/Object;")))))))
  (:method "<init>" "(Lorg/json/JSONTokener;)V" (read-from) (:public :constructor)
    :form
    (let ((o 0))
      (block method
        (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
        (let ((object (dex-invoke-virtual read-from "Lorg/json/JSONTokener;" "nextValue"
                        "()Ljava/lang/Object;")))
          (when (not (java-instance o :self object))
            (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                         "(Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;" object
                         (dex-const-string "JSONObject"))))
          (java-set-field "values" "Ljava/util/LinkedHashMap;"
            (dex-iget-object o :self "values" "Ljava/util/LinkedHashMap;"))))))
  (:method "<init>" "(Ljava/lang/String;)V" (json) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Lorg/json/JSONTokener;)V"
      (java-new "Lorg/json/JSONTokener;" "(Ljava/lang/String;)V" json)))
  (:method "<init>" "(Lorg/json/JSONObject;[Ljava/lang/String;)V" (copy-from names) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "()V")
    (java-for-each (name "[Ljava/lang/String;" names)
      (let ((value (dex-invoke-virtual copy-from :self "opt" "(Ljava/lang/String;)Ljava/lang/Object;" name)))
        (when (dex-if-nez value)
          (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;"
            "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name value)))))
  (:method "length" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                   "Ljava/util/LinkedHashMap;" "size" "()I")))
  (:method "put" "(Ljava/lang/String;Z)Lorg/json/JSONObject;" (name value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
      (dex-invoke-virtual this :self "checkName" "(Ljava/lang/String;)Ljava/lang/String;" name)
      (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" value))
    (java-return this))
  (:method "put" "(Ljava/lang/String;D)Lorg/json/JSONObject;" (name value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
      (dex-invoke-virtual this :self "checkName" "(Ljava/lang/String;)Ljava/lang/String;" name)
      (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
        (dex-invoke-static "Lorg/json/JSON;" "checkDouble" "(D)D" value)))
    (java-return this))
  (:method "put" "(Ljava/lang/String;I)Lorg/json/JSONObject;" (name value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
      (dex-invoke-virtual this :self "checkName" "(Ljava/lang/String;)Ljava/lang/String;" name)
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value))
    (java-return this))
  (:method "put" "(Ljava/lang/String;J)Lorg/json/JSONObject;" (name value) (:public)
    (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
      (dex-invoke-virtual this :self "checkName" "(Ljava/lang/String;)Ljava/lang/String;" name)
      (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value))
    (java-return this))
  (:method "put" "(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;" (name value) (:public)
    :form
    (let ((n 0))
      (block method
        (when (dex-if-eqz value)
          (progn
            (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;"
              "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" name)
            (java-return this)))
        (when (java-instance n "Ljava/lang/Number;" value)
          (dex-invoke-static "Lorg/json/JSON;" "checkDouble" "(D)D"
            (dex-invoke-virtual n "Ljava/lang/Number;" "doubleValue" "()D")))
        (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;"
          "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
          (dex-invoke-virtual this :self "checkName" "(Ljava/lang/String;)Ljava/lang/String;" name) value)
        (java-return this))))
  (:method "putOpt" "(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;" (name value) (:public)
    (when (or (dex-if-eqz name) (dex-if-eqz value)) (java-return this))
    (java-return (dex-invoke-virtual this :self "put"
                   "(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;" name value)))
  (:method "accumulate" "(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;" (name value) (:public)
    :form
    (let ((a 0))
      (block method
        (let ((current (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                         "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                         (dex-invoke-virtual this :self "checkName" "(Ljava/lang/String;)Ljava/lang/String;"
                           name))))
          (when (dex-if-eqz current)
            (java-return (dex-invoke-virtual this :self "put"
                           "(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;" name value)))
          (if (java-instance a "Lorg/json/JSONArray;" current)
            (dex-invoke-virtual a "Lorg/json/JSONArray;" "checkedPut" "(Ljava/lang/Object;)V" value)
            (let ((array (java-new "Lorg/json/JSONArray;" "()V")))
              (dex-invoke-virtual array "Lorg/json/JSONArray;" "checkedPut" "(Ljava/lang/Object;)V" current)
              (dex-invoke-virtual array "Lorg/json/JSONArray;" "checkedPut" "(Ljava/lang/Object;)V" value)
              (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                name array)))
          (java-return this)))))
  (:method "append" "(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;" (name value) (:public)
    :form
    (let ((a 0))
      (block method
        (let ((current (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                         "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                         (dex-invoke-virtual this :self "checkName" "(Ljava/lang/String;)Ljava/lang/String;"
                           name))))
          (let ((array 0))
            (if (java-instance a "Lorg/json/JSONArray;" current)
              (setq array a)
              (if (dex-if-eqz current)
                (progn
                  (setq array (java-new "Lorg/json/JSONArray;" "()V"))
                  (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                    "Ljava/util/LinkedHashMap;" "put"
                    "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name array))
                (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                             (java-string "Key " ("Ljava/lang/String;" name) " is not a JSONArray")))))
            (dex-invoke-virtual array "Lorg/json/JSONArray;" "checkedPut" "(Ljava/lang/Object;)V" value)
            (java-return this))))))
  (:method "checkName" "(Ljava/lang/String;)Ljava/lang/String;" (name) ()
    (when (dex-if-eqz name)
      (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Names must be non-null"))))
    (java-return name))
  (:method "remove" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                   "Ljava/util/LinkedHashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" name)))
  (:method "isNull" "(Ljava/lang/String;)Z" (name) (:public)
    (let ((value (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                   "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" name)))
      (java-return (b2i (or
                          (dex-if-eqz value)
                          (dex-if-eq value (dex-sget-object :self "NULL" "Ljava/lang/Object;")))))))
  (:method "has" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                   "Ljava/util/LinkedHashMap;" "containsKey" "(Ljava/lang/Object;)Z" name)))
  (:method "get" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public)
    (let ((result (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                    "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" name)))
      (when (dex-if-eqz result)
        (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                     (java-string "No value for " ("Ljava/lang/String;" name)))))
      (java-return result)))
  (:method "opt" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public)
    (java-return (if (dex-if-eqz name)
                   0
                   (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                     "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" name))))
  (:method "getBoolean" "(Ljava/lang/String;)Z" (name) (:public)
    (let ((object (dex-invoke-virtual this :self "get" "(Ljava/lang/String;)Ljava/lang/Object;" name)))
      (let ((result (dex-invoke-static "Lorg/json/JSON;" "toBoolean" "(Ljava/lang/Object;)Ljava/lang/Boolean;"
                      object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;" name
                       object (dex-const-string "boolean"))))
        (java-return (dex-invoke-virtual result "Ljava/lang/Boolean;" "booleanValue" "()Z")))))
  (:method "optBoolean" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (dex-invoke-virtual this :self "optBoolean" "(Ljava/lang/String;Z)Z" name 0)))
  (:method "optBoolean" "(Ljava/lang/String;Z)Z" (name fallback) (:public)
    (let ((r (dex-invoke-static "Lorg/json/JSON;" "toBoolean" "(Ljava/lang/Object;)Ljava/lang/Boolean;"
               (dex-invoke-virtual this :self "opt" "(Ljava/lang/String;)Ljava/lang/Object;" name))))
      (java-return (if (dex-if-nez r)
                     (dex-invoke-virtual r "Ljava/lang/Boolean;" "booleanValue" "()Z")
                     fallback))))
  (:method "getDouble" "(Ljava/lang/String;)D" (name) (:public)
    (let ((object (dex-invoke-virtual this :self "get" "(Ljava/lang/String;)Ljava/lang/Object;" name)))
      (let ((result (dex-invoke-static "Lorg/json/JSON;" "toDouble" "(Ljava/lang/Object;)Ljava/lang/Double;"
                      object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;" name
                       object (dex-const-string "double"))))
        (java-return (dex-invoke-virtual result "Ljava/lang/Double;" "doubleValue" "()D")))))
  (:method "optDouble" "(Ljava/lang/String;)D" (name) (:public)
    (java-return (dex-invoke-virtual this :self "optDouble" "(Ljava/lang/String;D)D" name
                   (dex-sget-wide "Ljava/lang/Double;" "NaN" "D"))))
  (:method "optDouble" "(Ljava/lang/String;D)D" (name fallback) (:public)
    (let ((r (dex-invoke-static "Lorg/json/JSON;" "toDouble" "(Ljava/lang/Object;)Ljava/lang/Double;"
               (dex-invoke-virtual this :self "opt" "(Ljava/lang/String;)Ljava/lang/Object;" name))))
      (java-return (if (dex-if-nez r)
                     (dex-invoke-virtual r "Ljava/lang/Double;" "doubleValue" "()D")
                     fallback))))
  (:method "getInt" "(Ljava/lang/String;)I" (name) (:public)
    (let ((object (dex-invoke-virtual this :self "get" "(Ljava/lang/String;)Ljava/lang/Object;" name)))
      (let ((result (dex-invoke-static "Lorg/json/JSON;" "toInteger" "(Ljava/lang/Object;)Ljava/lang/Integer;"
                      object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;" name
                       object (dex-const-string "int"))))
        (java-return (dex-invoke-virtual result "Ljava/lang/Integer;" "intValue" "()I")))))
  (:method "optInt" "(Ljava/lang/String;)I" (name) (:public)
    (java-return (dex-invoke-virtual this :self "optInt" "(Ljava/lang/String;I)I" name 0)))
  (:method "optInt" "(Ljava/lang/String;I)I" (name fallback) (:public)
    (let ((r (dex-invoke-static "Lorg/json/JSON;" "toInteger" "(Ljava/lang/Object;)Ljava/lang/Integer;"
               (dex-invoke-virtual this :self "opt" "(Ljava/lang/String;)Ljava/lang/Object;" name))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "Ljava/lang/Integer;" "intValue" "()I") fallback))))
  (:method "getLong" "(Ljava/lang/String;)J" (name) (:public)
    (let ((object (dex-invoke-virtual this :self "get" "(Ljava/lang/String;)Ljava/lang/Object;" name)))
      (let ((result (dex-invoke-static "Lorg/json/JSON;" "toLong" "(Ljava/lang/Object;)Ljava/lang/Long;"
                      object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;" name
                       object (dex-const-string "long"))))
        (java-return (dex-invoke-virtual result "Ljava/lang/Long;" "longValue" "()J")))))
  (:method "optLong" "(Ljava/lang/String;)J" (name) (:public)
    (java-return (dex-invoke-virtual this :self "optLong" "(Ljava/lang/String;J)J" name 0)))
  (:method "optLong" "(Ljava/lang/String;J)J" (name fallback) (:public)
    (let ((r (dex-invoke-static "Lorg/json/JSON;" "toLong" "(Ljava/lang/Object;)Ljava/lang/Long;"
               (dex-invoke-virtual this :self "opt" "(Ljava/lang/String;)Ljava/lang/Object;" name))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "Ljava/lang/Long;" "longValue" "()J") fallback))))
  (:method "getString" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:public)
    (let ((object (dex-invoke-virtual this :self "get" "(Ljava/lang/String;)Ljava/lang/Object;" name)))
      (let ((result (dex-invoke-static "Lorg/json/JSON;" "toString" "(Ljava/lang/Object;)Ljava/lang/String;"
                      object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;" name
                       object (dex-const-string "String"))))
        (java-return result))))
  (:method "optString" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:public)
    (java-return (dex-invoke-virtual this :self "optString"
                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" name (dex-const-string ""))))
  (:method "optString" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (name fallback) (:public)
    (let ((r (dex-invoke-static "Lorg/json/JSON;" "toString" "(Ljava/lang/Object;)Ljava/lang/String;"
               (dex-invoke-virtual this :self "opt" "(Ljava/lang/String;)Ljava/lang/Object;" name))))
      (java-return (if (dex-if-nez r) r fallback))))
  (:method "getJSONArray" "(Ljava/lang/String;)Lorg/json/JSONArray;" (name) (:public)
    :form
    (let ((a 0))
      (block method
        (let ((object (dex-invoke-virtual this :self "get" "(Ljava/lang/String;)Ljava/lang/Object;" name)))
          (when (java-instance a "Lorg/json/JSONArray;" object) (java-return a))
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;" name
                       object (dex-const-string "JSONArray")))))))
  (:method "optJSONArray" "(Ljava/lang/String;)Lorg/json/JSONArray;" (name) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (if (java-instance a "Lorg/json/JSONArray;"
                           (dex-invoke-virtual this :self "opt" "(Ljava/lang/String;)Ljava/lang/Object;" name))
                       a
                       0)))))
  (:method "getJSONObject" "(Ljava/lang/String;)Lorg/json/JSONObject;" (name) (:public)
    :form
    (let ((o 0))
      (block method
        (let ((object (dex-invoke-virtual this :self "get" "(Ljava/lang/String;)Ljava/lang/Object;" name)))
          (when (java-instance o :self object) (java-return o))
          (dex-throw (dex-invoke-static "Lorg/json/JSON;" "typeMismatch"
                       "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Lorg/json/JSONException;" name
                       object (dex-const-string "JSONObject")))))))
  (:method "optJSONObject" "(Ljava/lang/String;)Lorg/json/JSONObject;" (name) (:public)
    :form
    (let ((o 0))
      (block method
        (java-return (if (java-instance o
                           :self (dex-invoke-virtual this :self "opt" "(Ljava/lang/String;)Ljava/lang/Object;"
                                   name))
                       o
                       0)))))
  (:method "toJSONArray" "(Lorg/json/JSONArray;)Lorg/json/JSONArray;" (names) (:public)
    (let ((result (java-new "Lorg/json/JSONArray;" "()V")))
      (when (dex-if-eqz names) (java-return 0))
      (let ((length (dex-invoke-virtual names "Lorg/json/JSONArray;" "length" "()I")))
        (when (dex-if-eqz length) (java-return 0))
        (let* ((i 0))
          (java-loop ((dex-if-lt i length) (setq i (dex-add-int i 1)))
            (dex-invoke-virtual result "Lorg/json/JSONArray;" "put" "(Ljava/lang/Object;)Lorg/json/JSONArray;"
              (dex-invoke-virtual this :self "opt" "(Ljava/lang/String;)Ljava/lang/Object;"
                (dex-invoke-static "Lorg/json/JSON;" "toString" "(Ljava/lang/Object;)Ljava/lang/String;"
                  (dex-invoke-virtual names "Lorg/json/JSONArray;" "opt" "(I)Ljava/lang/Object;" i))))))
        (java-return result))))
  (:method "keys" "()Ljava/util/Iterator;" () (:public)
    (java-return (dex-invoke-interface
                   (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                     "Ljava/util/LinkedHashMap;" "keySet" "()Ljava/util/Set;") "Ljava/util/Set;" "iterator"
                   "()Ljava/util/Iterator;")))
  (:method "keySet" "()Ljava/util/Set;" () (:public)
    (java-return (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                   "Ljava/util/LinkedHashMap;" "keySet" "()Ljava/util/Set;")))
  (:method "names" "()Lorg/json/JSONArray;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                                   "Ljava/util/LinkedHashMap;" "isEmpty" "()Z"))
                   0
                   (java-new "Lorg/json/JSONArray;" "(Ljava/util/Collection;)V"
                     (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                       (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                         "Ljava/util/LinkedHashMap;" "keySet" "()Ljava/util/Set;"))))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (dex-try
      (let ((stringer (java-new "Lorg/json/JSONStringer;" "()V")))
        (dex-invoke-virtual this :self "writeTo" "(Lorg/json/JSONStringer;)V" stringer)
        (java-return (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "toString" "()Ljava/lang/String;")))
      (:catch ("Lorg/json/JSONException;") e (java-return 0))))
  (:method "toString" "(I)Ljava/lang/String;" (indent-spaces) (:public)
    (let ((stringer (java-new "Lorg/json/JSONStringer;" "(I)V" indent-spaces)))
      (dex-invoke-virtual this :self "writeTo" "(Lorg/json/JSONStringer;)V" stringer)
      (java-return (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "toString" "()Ljava/lang/String;"))))
  (:method "writeTo" "(Lorg/json/JSONStringer;)V" (stringer) ()
    (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "object" "()Lorg/json/JSONStringer;")
    (java-for-each (e "Ljava/util/Set;"
                     (dex-invoke-virtual (java-field "values" "Ljava/util/LinkedHashMap;")
                       "Ljava/util/LinkedHashMap;" "entrySet" "()Ljava/util/Set;") :as "Ljava/util/Map$Entry;")
      (dex-invoke-virtual
        (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "key"
          "(Ljava/lang/String;)Lorg/json/JSONStringer;"
          (dex-check-cast "Ljava/lang/String;"
            (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;")))
        "Lorg/json/JSONStringer;" "value" "(Ljava/lang/Object;)Lorg/json/JSONStringer;"
        (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue" "()Ljava/lang/Object;")))
    (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "endObject" "()Lorg/json/JSONStringer;"))
  (:method "numberToString" "(Ljava/lang/Number;)Ljava/lang/String;" (number) (:public :static)
    (when (dex-if-eqz number)
      (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Number must be non-null"))))
    (let ((d (dex-invoke-virtual number "Ljava/lang/Number;" "doubleValue" "()D")))
      (dex-invoke-static "Lorg/json/JSON;" "checkDouble" "(D)D" d)
      (when (dex-if-nez (dex-invoke-virtual number "Ljava/lang/Number;" "equals" "(Ljava/lang/Object;)Z"
                          (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
                            (dex-neg-double (dex-const-double #x0)))))
        (java-return (dex-const-string "-0")))
      (let ((long-value (dex-invoke-virtual number "Ljava/lang/Number;" "longValue" "()J")))
        (when (dex-if-eqz (dex-cmpl-double d (dex-long-to-double long-value)))
          (java-return (dex-invoke-static "Ljava/lang/Long;" "toString" "(J)Ljava/lang/String;" long-value)))
        (java-return (dex-invoke-static "Lsnx/dalvik/Digits;" "valueOf"
                       "(Ljava/lang/Object;)Ljava/lang/String;" number)))))
  (:method "quote" "(Ljava/lang/String;)Ljava/lang/String;" (data) (:public :static)
    (when (dex-if-eqz data) (java-return (dex-const-string "\"\"")))
    (dex-try
      (let ((stringer (java-new "Lorg/json/JSONStringer;" "()V")))
        (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "open"
          "(Lorg/json/JSONStringer$Scope;Ljava/lang/String;)Lorg/json/JSONStringer;"
          (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NULL" "Lorg/json/JSONStringer$Scope;")
          (dex-const-string ""))
        (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "value"
          "(Ljava/lang/Object;)Lorg/json/JSONStringer;" data)
        (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "close"
          "(Lorg/json/JSONStringer$Scope;Lorg/json/JSONStringer$Scope;Ljava/lang/String;)Lorg/json/JSONStringer;"
          (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NULL" "Lorg/json/JSONStringer$Scope;")
          (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NULL" "Lorg/json/JSONStringer$Scope;")
          (dex-const-string ""))
        (java-return (dex-invoke-virtual stringer "Lorg/json/JSONStringer;" "toString" "()Ljava/lang/String;")))
      (:catch ("Lorg/json/JSONException;") e (dex-throw (java-new "Ljava/lang/AssertionError;" "()V")))))
  (:method "wrap" "(Ljava/lang/Object;)Ljava/lang/Object;" (o) (:public :static)
    :form
    (let ((c 0) (m 0))
      (block method
        (when (dex-if-eqz o) (java-return (dex-sget-object :self "NULL" "Ljava/lang/Object;")))
        (when (or
                (or
                  (dex-if-nez (dex-instance-of o "Lorg/json/JSONArray;"))
                  (dex-if-nez (dex-instance-of o :self)))
                (dex-if-nez (dex-invoke-virtual o "Ljava/lang/Object;" "equals" "(Ljava/lang/Object;)Z"
                              (dex-sget-object :self "NULL" "Ljava/lang/Object;"))))
          (java-return o))
        (dex-try
          (progn
            (when (java-instance c "Ljava/util/Collection;" o)
              (java-return (java-new "Lorg/json/JSONArray;" "(Ljava/util/Collection;)V" c)))
            (when (dex-if-nez (dex-invoke-virtual
                                (dex-invoke-virtual o "Ljava/lang/Object;" "getClass" "()Ljava/lang/Class;")
                                "Ljava/lang/Class;" "isArray" "()Z"))
              (java-return (java-new "Lorg/json/JSONArray;" "(Ljava/lang/Object;)V" o)))
            (when (java-instance m "Ljava/util/Map;" o) (java-return (java-new :self "(Ljava/util/Map;)V" m)))
            (when (or
                    (or
                      (or
                        (or
                          (or
                            (or
                              (or
                                (or
                                  (dex-if-nez (dex-instance-of o "Ljava/lang/Boolean;"))
                                  (dex-if-nez (dex-instance-of o "Ljava/lang/Byte;")))
                                (dex-if-nez (dex-instance-of o "Ljava/lang/Character;")))
                              (dex-if-nez (dex-instance-of o "Ljava/lang/Double;")))
                            (dex-if-nez (dex-instance-of o "Ljava/lang/Float;")))
                          (dex-if-nez (dex-instance-of o "Ljava/lang/Integer;")))
                        (dex-if-nez (dex-instance-of o "Ljava/lang/Long;")))
                      (dex-if-nez (dex-instance-of o "Ljava/lang/Short;")))
                    (dex-if-nez (dex-instance-of o "Ljava/lang/String;")))
              (java-return o))
            (when (and
                    (dex-if-nez (dex-invoke-virtual
                                  (dex-invoke-virtual o "Ljava/lang/Object;" "getClass" "()Ljava/lang/Class;")
                                  "Ljava/lang/Class;" "getPackage" "()Ljava/lang/Package;"))
                    (dex-if-nez (dex-invoke-virtual
                                  (dex-invoke-virtual
                                    (dex-invoke-virtual
                                      (dex-invoke-virtual o "Ljava/lang/Object;" "getClass"
                                        "()Ljava/lang/Class;") "Ljava/lang/Class;" "getPackage"
                                      "()Ljava/lang/Package;") "Ljava/lang/Package;" "getName"
                                    "()Ljava/lang/String;") "Ljava/lang/String;" "startsWith"
                                  "(Ljava/lang/String;)Z" (dex-const-string "java."))))
              (java-return (dex-invoke-virtual o "Ljava/lang/Object;" "toString" "()Ljava/lang/String;"))))
          (:catch ("Ljava/lang/Exception;") ignored))
        (java-return 0))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "NULL" "Ljava/lang/Object;" (java-new "Lorg/json/JSONObject$1;" "()V"))))
(java-class "Lorg/json/JSONObject$1;"
  (:super "Ljava/lang/Object;" :source "org/json/JSONObject.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    (java-return (b2i (or (dex-if-eq o this) (dex-if-eqz o)))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hashCode" "(Ljava/lang/Object;)I" 0)))
  (:method "toString" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "null"))))
(java-class "Lorg/json/JSONStringer;"
  (:super "Ljava/lang/Object;" :access (:public) :source "org/json/JSONStringer.java")
  (:field "out" "Ljava/lang/StringBuilder;" (:final))
  (:field "stack" "Ljava/util/List;" (:private :final))
  (:field "indent" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "out" "Ljava/lang/StringBuilder;" (java-new "Ljava/lang/StringBuilder;" "()V"))
    (java-set-field "stack" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "indent" "Ljava/lang/String;" 0))
  (:method "<init>" "(I)V" (indent-spaces) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "out" "Ljava/lang/StringBuilder;" (java-new "Ljava/lang/StringBuilder;" "()V"))
    (java-set-field "stack" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V"))
    (let ((chars (dex-new-array "[C" indent-spaces)))
      (dex-invoke-static "Ljava/util/Arrays;" "fill" "([CC)V" chars 32)
      (java-set-field "indent" "Ljava/lang/String;" (java-new "Ljava/lang/String;" "([C)V" chars))))
  (:method "array" "()Lorg/json/JSONStringer;" () (:public)
    (java-return (dex-invoke-virtual this :self "open"
                   "(Lorg/json/JSONStringer$Scope;Ljava/lang/String;)Lorg/json/JSONStringer;"
                   (dex-sget-object "Lorg/json/JSONStringer$Scope;" "EMPTY_ARRAY"
                     "Lorg/json/JSONStringer$Scope;") (dex-const-string "["))))
  (:method "endArray" "()Lorg/json/JSONStringer;" () (:public)
    (java-return (dex-invoke-virtual this :self "close"
                   "(Lorg/json/JSONStringer$Scope;Lorg/json/JSONStringer$Scope;Ljava/lang/String;)Lorg/json/JSONStringer;"
                   (dex-sget-object "Lorg/json/JSONStringer$Scope;" "EMPTY_ARRAY"
                     "Lorg/json/JSONStringer$Scope;")
                   (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NONEMPTY_ARRAY"
                     "Lorg/json/JSONStringer$Scope;") (dex-const-string "]"))))
  (:method "object" "()Lorg/json/JSONStringer;" () (:public)
    (java-return (dex-invoke-virtual this :self "open"
                   "(Lorg/json/JSONStringer$Scope;Ljava/lang/String;)Lorg/json/JSONStringer;"
                   (dex-sget-object "Lorg/json/JSONStringer$Scope;" "EMPTY_OBJECT"
                     "Lorg/json/JSONStringer$Scope;") (dex-const-string "{"))))
  (:method "endObject" "()Lorg/json/JSONStringer;" () (:public)
    (java-return (dex-invoke-virtual this :self "close"
                   "(Lorg/json/JSONStringer$Scope;Lorg/json/JSONStringer$Scope;Ljava/lang/String;)Lorg/json/JSONStringer;"
                   (dex-sget-object "Lorg/json/JSONStringer$Scope;" "EMPTY_OBJECT"
                     "Lorg/json/JSONStringer$Scope;")
                   (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NONEMPTY_OBJECT"
                     "Lorg/json/JSONStringer$Scope;") (dex-const-string "}"))))
  (:method "open" "(Lorg/json/JSONStringer$Scope;Ljava/lang/String;)Lorg/json/JSONStringer;"
      (empty open-bracket) ()
    (when (and
            (dex-if-nez (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;"
                          "isEmpty" "()Z"))
            (dex-if-gtz (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;")
                          "Ljava/lang/StringBuilder;" "length" "()I")))
      (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Nesting problem: multiple top-level roots"))))
    (dex-invoke-direct this :self "beforeValue" "()V")
    (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;" "add"
      "(Ljava/lang/Object;)Z" empty)
    (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" open-bracket)
    (java-return this))
  (:method "close"
      "(Lorg/json/JSONStringer$Scope;Lorg/json/JSONStringer$Scope;Ljava/lang/String;)Lorg/json/JSONStringer;"
      (empty nonempty close-bracket) ()
    (let ((context (dex-invoke-direct this :self "peek" "()Lorg/json/JSONStringer$Scope;")))
      (when (and (dex-if-ne context nonempty) (dex-if-ne context empty))
        (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                     (dex-const-string "Nesting problem"))))
      (dex-check-cast "Lorg/json/JSONStringer$Scope;"
        (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;" "remove"
          "(I)Ljava/lang/Object;"
          (dex-sub-int
            (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;" "size" "()I") 1)))
      (when (dex-if-eq context nonempty) (dex-invoke-direct this :self "newline" "()V"))
      (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
        "(Ljava/lang/String;)Ljava/lang/StringBuilder;" close-bracket)
      (java-return this)))
  (:method "peek" "()Lorg/json/JSONStringer$Scope;" () (:private)
    (when (dex-if-nez (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;"
                        "isEmpty" "()Z"))
      (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Nesting problem"))))
    (java-return (dex-check-cast "Lorg/json/JSONStringer$Scope;"
                   (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;" "get"
                     "(I)Ljava/lang/Object;"
                     (dex-sub-int
                       (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;" "size"
                         "()I") 1)))))
  (:method "replaceTop" "(Lorg/json/JSONStringer$Scope;)V" (top-of-stack) (:private)
    (dex-check-cast "Lorg/json/JSONStringer$Scope;"
      (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;" "set"
        "(ILjava/lang/Object;)Ljava/lang/Object;"
        (dex-sub-int
          (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;" "size" "()I") 1)
        top-of-stack)))
  (:method "value" "(Ljava/lang/Object;)Lorg/json/JSONStringer;" (value) (:public)
    :form
    (let ((a 0) (o 0) (n 0))
      (block method
        (when (dex-if-nez (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;"
                            "isEmpty" "()Z"))
          (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                       (dex-const-string "Nesting problem"))))
        (when (java-instance a "Lorg/json/JSONArray;" value)
          (progn
            (dex-invoke-virtual a "Lorg/json/JSONArray;" "writeTo" "(Lorg/json/JSONStringer;)V" this)
            (java-return this)))
        (when (java-instance o "Lorg/json/JSONObject;" value)
          (progn
            (dex-invoke-virtual o "Lorg/json/JSONObject;" "writeTo" "(Lorg/json/JSONStringer;)V" this)
            (java-return this)))
        (dex-invoke-direct this :self "beforeValue" "()V")
        (if (or
              (or (dex-if-eqz value) (dex-if-nez (dex-instance-of value "Ljava/lang/Boolean;")))
              (dex-if-eq value (dex-sget-object "Lorg/json/JSONObject;" "NULL" "Ljava/lang/Object;")))
          (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
            "append" "(Ljava/lang/Object;)Ljava/lang/StringBuilder;" value)
          (if (java-instance n "Ljava/lang/Number;" value)
            (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
              "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
              (dex-invoke-static "Lorg/json/JSONObject;" "numberToString"
                "(Ljava/lang/Number;)Ljava/lang/String;" n))
            (dex-invoke-direct this :self "string" "(Ljava/lang/String;)V"
              (dex-invoke-virtual value "Ljava/lang/Object;" "toString" "()Ljava/lang/String;"))))
        (java-return this))))
  (:method "value" "(Z)Lorg/json/JSONStringer;" (value) (:public)
    (java-return (dex-invoke-virtual this :self "value" "(Ljava/lang/Object;)Lorg/json/JSONStringer;"
                   (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" value))))
  (:method "value" "(D)Lorg/json/JSONStringer;" (value) (:public)
    (java-return (dex-invoke-virtual this :self "value" "(Ljava/lang/Object;)Lorg/json/JSONStringer;"
                   (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
                     (dex-invoke-static "Lorg/json/JSON;" "checkDouble" "(D)D" value)))))
  (:method "value" "(J)Lorg/json/JSONStringer;" (value) (:public)
    (java-return (dex-invoke-virtual this :self "value" "(Ljava/lang/Object;)Lorg/json/JSONStringer;"
                   (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value))))
  (:method "string" "(Ljava/lang/String;)V" (value) (:private)
    (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
      "(C)Ljava/lang/StringBuilder;" 34)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual value "Ljava/lang/String;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (let ((c (dex-invoke-virtual value "Ljava/lang/String;" "charAt" "(I)C" i)))
          (block break-3
            (let ((%switch-4 c))
              (tagbody
                (dex-sparse-switch %switch-4 ((34) case-5) ((92) case-6) ((47) case-7) ((9) case-8)
                  ((8) case-9) ((10) case-10) ((13) case-11) ((12) case-12) (:default case-13))
                case-5
                case-6
                case-7
                (dex-invoke-virtual
                  (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;")
                    "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 92)
                  "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" c)
                (return-from break-3)
                case-8
                (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
                  "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "\\t"))
                (return-from break-3)
                case-9
                (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
                  "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "\\b"))
                (return-from break-3)
                case-10
                (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
                  "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "\\n"))
                (return-from break-3)
                case-11
                (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
                  "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "\\r"))
                (return-from break-3)
                case-12
                (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
                  "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "\\f"))
                (return-from break-3)
                case-13
                (if (dex-if-le c 31)
                  (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;")
                    "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                    (dex-invoke-static "Ljava/lang/String;" "format"
                      "(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;" (dex-const-string "\\u%04x")
                      (java-array "[Ljava/lang/Object;"
                        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" c))))
                  (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;")
                    "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" c))))))))
    (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
      "(C)Ljava/lang/StringBuilder;" 34))
  (:method "newline" "()V" () (:private)
    (when (dex-if-eqz (java-field "indent" "Ljava/lang/String;")) (java-return))
    (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
      "(C)Ljava/lang/StringBuilder;" 10)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-interface (java-field "stack" "Ljava/util/List;")
                                 "Ljava/util/List;" "size" "()I"))
                  (setq i (dex-add-int i 1)))
        (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
          "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (java-field "indent" "Ljava/lang/String;")))))
  (:method "key" "(Ljava/lang/String;)Lorg/json/JSONStringer;" (name) (:public)
    (when (dex-if-eqz name)
      (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Names must be non-null"))))
    (dex-invoke-direct this :self "beforeKey" "()V")
    (dex-invoke-direct this :self "string" "(Ljava/lang/String;)V" name)
    (java-return this))
  (:method "beforeKey" "()V" () (:private)
    (let ((context (dex-invoke-direct this :self "peek" "()Lorg/json/JSONStringer$Scope;")))
      (if (dex-if-eq context (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NONEMPTY_OBJECT"
                               "Lorg/json/JSONStringer$Scope;"))
        (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
          "append" "(C)Ljava/lang/StringBuilder;" 44)
        (when (dex-if-ne context (dex-sget-object "Lorg/json/JSONStringer$Scope;" "EMPTY_OBJECT"
                                   "Lorg/json/JSONStringer$Scope;"))
          (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                       (dex-const-string "Nesting problem")))))
      (dex-invoke-direct this :self "newline" "()V")
      (dex-invoke-direct this :self "replaceTop" "(Lorg/json/JSONStringer$Scope;)V"
        (dex-sget-object "Lorg/json/JSONStringer$Scope;" "DANGLING_KEY" "Lorg/json/JSONStringer$Scope;"))))
  (:method "beforeValue" "()V" () (:private)
    (when (dex-if-nez (dex-invoke-interface (java-field "stack" "Ljava/util/List;") "Ljava/util/List;"
                        "isEmpty" "()Z"))
      (java-return))
    (let ((context (dex-invoke-direct this :self "peek" "()Lorg/json/JSONStringer$Scope;")))
      (if (dex-if-eq context (dex-sget-object "Lorg/json/JSONStringer$Scope;" "EMPTY_ARRAY"
                               "Lorg/json/JSONStringer$Scope;"))
        (progn
          (dex-invoke-direct this :self "replaceTop" "(Lorg/json/JSONStringer$Scope;)V"
            (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NONEMPTY_ARRAY" "Lorg/json/JSONStringer$Scope;"))
          (dex-invoke-direct this :self "newline" "()V"))
        (if (dex-if-eq context (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NONEMPTY_ARRAY"
                                 "Lorg/json/JSONStringer$Scope;"))
          (progn
            (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
              "append" "(C)Ljava/lang/StringBuilder;" 44)
            (dex-invoke-direct this :self "newline" "()V"))
          (if (dex-if-eq context (dex-sget-object "Lorg/json/JSONStringer$Scope;" "DANGLING_KEY"
                                   "Lorg/json/JSONStringer$Scope;"))
            (progn
              (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
                "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                (if (dex-if-eqz (java-field "indent" "Ljava/lang/String;"))
                  (dex-const-string ":")
                  (dex-const-string ": ")))
              (dex-invoke-direct this :self "replaceTop" "(Lorg/json/JSONStringer$Scope;)V"
                (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NONEMPTY_OBJECT"
                  "Lorg/json/JSONStringer$Scope;")))
            (when (dex-if-ne context (dex-sget-object "Lorg/json/JSONStringer$Scope;" "NULL"
                                       "Lorg/json/JSONStringer$Scope;"))
              (dex-throw (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                           (dex-const-string "Nesting problem")))))))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-eqz (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;")
                                   "Ljava/lang/StringBuilder;" "length" "()I"))
                   0
                   (dex-invoke-virtual (java-field "out" "Ljava/lang/StringBuilder;")
                     "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))))
(java-class "Lorg/json/JSONStringer$Scope;"
  (:super "Ljava/lang/Enum;" :access (:static :final :enum) :source "org/json/JSONStringer.java"
    :outer "Lorg/json/JSONStringer;")
  (:field "EMPTY_ARRAY" "Lorg/json/JSONStringer$Scope;" (:public :static :final :enum))
  (:field "NONEMPTY_ARRAY" "Lorg/json/JSONStringer$Scope;" (:public :static :final :enum))
  (:field "EMPTY_OBJECT" "Lorg/json/JSONStringer$Scope;" (:public :static :final :enum))
  (:field "DANGLING_KEY" "Lorg/json/JSONStringer$Scope;" (:public :static :final :enum))
  (:field "NONEMPTY_OBJECT" "Lorg/json/JSONStringer$Scope;" (:public :static :final :enum))
  (:field "NULL" "Lorg/json/JSONStringer$Scope;" (:public :static :final :enum))
  (:field "$VALUES" "[Lorg/json/JSONStringer$Scope;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Lorg/json/JSONStringer$Scope;" () (:public :static)
    :form
    (dex-check-cast "[Lorg/json/JSONStringer$Scope;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Lorg/json/JSONStringer$Scope;")
        "[Lorg/json/JSONStringer$Scope;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Lorg/json/JSONStringer$Scope;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "EMPTY_ARRAY"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "EMPTY_ARRAY") 0))
    (dex-sput-object :self "NONEMPTY_ARRAY"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NONEMPTY_ARRAY") 1))
    (dex-sput-object :self "EMPTY_OBJECT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "EMPTY_OBJECT") 2))
    (dex-sput-object :self "DANGLING_KEY"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "DANGLING_KEY") 3))
    (dex-sput-object :self "NONEMPTY_OBJECT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NONEMPTY_OBJECT") 4))
    (dex-sput-object :self "NULL" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NULL") 5))
    (let ((%values (dex-new-array "[Lorg/json/JSONStringer$Scope;" 6)))
      (dex-aput-object %values 0 (dex-sget-object :self "EMPTY_ARRAY" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "NONEMPTY_ARRAY" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "EMPTY_OBJECT" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "DANGLING_KEY" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "NONEMPTY_OBJECT" :self))
      (dex-aput-object %values 5 (dex-sget-object :self "NULL" :self))
      (dex-sput-object :self "$VALUES" "[Lorg/json/JSONStringer$Scope;" %values))))
(java-class "Lorg/json/JSONTokener;"
  (:super "Ljava/lang/Object;" :access (:public) :source "org/json/JSONTokener.java")
  (:field "in" "Ljava/lang/String;" (:private :final))
  (:field "pos" "I" (:private))
  (:method "<init>" "(Ljava/lang/String;)V" (in) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (and
            (dex-if-nez in)
            (dex-if-nez (dex-invoke-virtual in "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                          (dex-const-string (dex-utf16 65279)))))
      (setq in (dex-invoke-virtual in "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" 1)))
    (java-set-field "in" "Ljava/lang/String;" in))
  (:method "nextValue" "()Ljava/lang/Object;" () (:public)
    (let ((c (dex-invoke-direct this :self "nextCleanInternal" "()I")))
      (block break-1
        (let ((%switch-2 c))
          (tagbody
            (dex-sparse-switch %switch-2 ((-1) case-3) ((123) case-4) ((91) case-5) ((39) case-6)
              ((34) case-7) (:default case-8))
            case-3
            (dex-throw (dex-invoke-virtual this :self "syntaxError"
                         "(Ljava/lang/String;)Lorg/json/JSONException;" (dex-const-string "End of input")))
            case-4
            (java-return (dex-invoke-direct this :self "readObject" "()Lorg/json/JSONObject;"))
            case-5
            (java-return (dex-invoke-direct this :self "readArray" "()Lorg/json/JSONArray;"))
            case-6
            case-7
            (java-return (dex-invoke-virtual this :self "nextString" "(C)Ljava/lang/String;"
                           (dex-int-to-char c)))
            case-8
            (java-set-field "pos" "I" (dex-sub-int (java-field "pos" "I") 1))
            (java-return (dex-invoke-direct this :self "readLiteral" "()Ljava/lang/Object;")))))))
  (:method "nextCleanInternal" "()I" () (:private)
    (java-loop ((dex-if-lt (java-field "pos" "I")
                  (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "length"
                    "()I")))
      (let ((c (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "charAt" "(I)C"
                 (let* ((%old-3 (java-field "pos" "I")) (%new-4 (dex-add-int %old-3 1)))
                   (java-set-field "pos" "I" %new-4)
                   %old-3))))
        (block break-5
          (let ((%switch-6 c))
            (tagbody
              (dex-sparse-switch %switch-6 ((9) case-7) ((32) case-8) ((10) case-9) ((13) case-10)
                ((47) case-11) ((35) case-13) (:default case-14))
              case-7
              case-8
              case-9
              case-10
              (return-from continue)
              case-11
              (when (dex-if-eq (java-field "pos" "I")
                      (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "length"
                        "()I"))
                (java-return c))
              (let ((peek (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;"
                            "charAt" "(I)C" (java-field "pos" "I"))))
                (when (dex-if-eq peek 42)
                  (let ((end (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;"
                               "indexOf" "(Ljava/lang/String;I)I" (dex-const-string "*/")
                               (dex-add-int (java-field "pos" "I") 1))))
                    (when (dex-if-eq end -1)
                      (dex-throw (dex-invoke-virtual this :self "syntaxError"
                                   "(Ljava/lang/String;)Lorg/json/JSONException;"
                                   (dex-const-string "Unterminated comment"))))
                    (java-set-field "pos" "I" (dex-add-int end 2))
                    (return-from continue)))
                (when (dex-if-eq peek 47)
                  (progn
                    (java-set-field "pos" "I" (dex-add-int (java-field "pos" "I") 1))
                    (dex-invoke-direct this :self "skipToEndOfLine" "()V")
                    (return-from continue)))
                (java-return c))
              case-13
              (dex-invoke-direct this :self "skipToEndOfLine" "()V")
              (return-from continue)
              case-14
              (java-return c))))))
    (java-return -1))
  (:method "skipToEndOfLine" "()V" () (:private)
    (java-loop ((dex-if-lt (java-field "pos" "I")
                  (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "length"
                    "()I"))
                (let* ((%old-4 (java-field "pos" "I")) (%new-5 (dex-add-int %old-4 1)))
                  (java-set-field "pos" "I" %new-5)
                  %new-5))
      (let ((c (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "charAt" "(I)C"
                 (java-field "pos" "I"))))
        (when (or (dex-if-eq c 13) (dex-if-eq c 10))
          (progn (java-set-field "pos" "I" (dex-add-int (java-field "pos" "I") 1)) (return-from break))))))
  (:method "nextString" "(C)Ljava/lang/String;" (quote) (:public)
    (let ((b 0))
      (let ((start (java-field "pos" "I")))
        (java-loop ((dex-if-lt (java-field "pos" "I")
                      (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "length"
                        "()I")))
          (let ((c (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "charAt"
                     "(I)C" (let* ((%old-3 (java-field "pos" "I")) (%new-4 (dex-add-int %old-3 1)))
                              (java-set-field "pos" "I" %new-4)
                              %old-3))))
            (when (dex-if-eq c quote)
              (progn
                (when (dex-if-eqz b)
                  (java-return (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;"
                                 "substring" "(II)Ljava/lang/String;" start
                                 (dex-sub-int (java-field "pos" "I") 1))))
                (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                  "(Ljava/lang/CharSequence;II)Ljava/lang/StringBuilder;"
                  (java-field "in" "Ljava/lang/String;") start (dex-sub-int (java-field "pos" "I") 1))
                (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString"
                               "()Ljava/lang/String;"))))
            (when (dex-if-eq c 92)
              (progn
                (when (dex-if-eq (java-field "pos" "I")
                        (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;"
                          "length" "()I"))
                  (dex-throw (dex-invoke-virtual this :self "syntaxError"
                               "(Ljava/lang/String;)Lorg/json/JSONException;"
                               (dex-const-string "Unterminated escape sequence"))))
                (when (dex-if-eqz b) (setq b (java-new "Ljava/lang/StringBuilder;" "()V")))
                (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                  "(Ljava/lang/CharSequence;II)Ljava/lang/StringBuilder;"
                  (java-field "in" "Ljava/lang/String;") start (dex-sub-int (java-field "pos" "I") 1))
                (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                  (dex-invoke-direct this :self "readEscape" "()C"))
                (setq start (java-field "pos" "I"))))))
        (dex-throw (dex-invoke-virtual this :self "syntaxError" "(Ljava/lang/String;)Lorg/json/JSONException;"
                     (dex-const-string "Unterminated string"))))))
  (:method "readEscape" "()C" () (:private)
    (let ((e (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "charAt" "(I)C"
               (let* ((%old-1 (java-field "pos" "I")) (%new-2 (dex-add-int %old-1 1)))
                 (java-set-field "pos" "I" %new-2)
                 %old-1))))
      (block break-3
        (let ((%switch-4 e))
          (tagbody
            (dex-sparse-switch %switch-4 ((117) case-5) ((116) case-6) ((98) case-7) ((110) case-8)
              ((114) case-9) ((102) case-10) (:default case-11))
            case-5
            (when (dex-if-gt (dex-add-int (java-field "pos" "I") 4)
                    (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "length"
                      "()I"))
              (dex-throw (dex-invoke-virtual this :self "syntaxError"
                           "(Ljava/lang/String;)Lorg/json/JSONException;"
                           (dex-const-string "Unterminated escape sequence"))))
            (let ((hex (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;"
                         "substring" "(II)Ljava/lang/String;" (java-field "pos" "I")
                         (dex-add-int (java-field "pos" "I") 4))))
              (java-set-field "pos" "I" (dex-add-int (java-field "pos" "I") 4))
              (dex-try
                (java-return (dex-int-to-char (dex-invoke-static "Ljava/lang/Integer;" "parseInt"
                                                "(Ljava/lang/String;I)I" hex 16)))
                (:catch ("Ljava/lang/NumberFormatException;") x
                  (dex-throw (dex-invoke-virtual this :self "syntaxError"
                               "(Ljava/lang/String;)Lorg/json/JSONException;"
                               (java-string "Invalid escape sequence: " ("Ljava/lang/String;" hex)))))))
            case-6
            (java-return 9)
            case-7
            (java-return 8)
            case-8
            (java-return 10)
            case-9
            (java-return 13)
            case-10
            (java-return 12)
            case-11
            (java-return e))))))
  (:method "readLiteral" "()Ljava/lang/Object;" () (:private)
    (let ((literal (dex-invoke-direct this :self "nextToInternal" "(Ljava/lang/String;)Ljava/lang/String;"
                     (dex-const-string (dex-utf16 123 125 91 93 47 92 58 44 61 59 35 32 9 12)))))
      (when (dex-if-nez (dex-invoke-virtual literal "Ljava/lang/String;" "isEmpty" "()Z"))
        (dex-throw (dex-invoke-virtual this :self "syntaxError" "(Ljava/lang/String;)Lorg/json/JSONException;"
                     (dex-const-string "Expected literal value"))))
      (when (dex-if-nez (dex-invoke-virtual (dex-const-string "null") "Ljava/lang/String;" "equalsIgnoreCase"
                          "(Ljava/lang/String;)Z" literal))
        (java-return (dex-sget-object "Lorg/json/JSONObject;" "NULL" "Ljava/lang/Object;")))
      (when (dex-if-nez (dex-invoke-virtual (dex-const-string "true") "Ljava/lang/String;" "equalsIgnoreCase"
                          "(Ljava/lang/String;)Z" literal))
        (java-return (dex-sget-object "Ljava/lang/Boolean;" "TRUE" "Ljava/lang/Boolean;")))
      (when (dex-if-nez (dex-invoke-virtual (dex-const-string "false") "Ljava/lang/String;" "equalsIgnoreCase"
                          "(Ljava/lang/String;)Z" literal))
        (java-return (dex-sget-object "Ljava/lang/Boolean;" "FALSE" "Ljava/lang/Boolean;")))
      (when (dex-if-eq (dex-invoke-virtual literal "Ljava/lang/String;" "indexOf" "(I)I" 46) -1)
        (let ((base 10))
          (let ((number literal))
            (if (or
                  (dex-if-nez (dex-invoke-virtual number "Ljava/lang/String;" "startsWith"
                                "(Ljava/lang/String;)Z" (dex-const-string "0x")))
                  (dex-if-nez (dex-invoke-virtual number "Ljava/lang/String;" "startsWith"
                                "(Ljava/lang/String;)Z" (dex-const-string "0X"))))
              (progn
                (setq number (dex-invoke-virtual number "Ljava/lang/String;" "substring"
                               "(I)Ljava/lang/String;" 2))
                (setq base 16))
              (when (and
                      (dex-if-nez (dex-invoke-virtual number "Ljava/lang/String;" "startsWith"
                                    "(Ljava/lang/String;)Z" (dex-const-string "0")))
                      (dex-if-gt (dex-invoke-virtual number "Ljava/lang/String;" "length" "()I") 1))
                (progn
                  (setq number (dex-invoke-virtual number "Ljava/lang/String;" "substring"
                                 "(I)Ljava/lang/String;" 1))
                  (setq base 8))))
            (dex-try
              (let ((v (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;I)J" number base)))
                (java-return (if (and
                                   (dex-if-lez (dex-cmp-long v (dex-int-to-long (dex-sget
                                                                                  "Ljava/lang/Integer;"
                                                                                  "MAX_VALUE" "I"))))
                                   (dex-if-gez (dex-cmp-long v (dex-int-to-long (dex-sget
                                                                                  "Ljava/lang/Integer;"
                                                                                  "MIN_VALUE" "I")))))
                               (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                                 (dex-long-to-int v))
                               (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" v))))
              (:catch ("Ljava/lang/NumberFormatException;") ignored)))))
      (dex-try
        (java-return (dex-invoke-static "Ljava/lang/Double;" "valueOf"
                       "(Ljava/lang/String;)Ljava/lang/Double;" literal))
        (:catch ("Ljava/lang/NumberFormatException;") ignored-2))
      (java-return literal)))
  (:method "nextToInternal" "(Ljava/lang/String;)Ljava/lang/String;" (excluded) (:private)
    (let ((start (java-field "pos" "I")))
      (java-loop ((dex-if-lt (java-field "pos" "I")
                    (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "length"
                      "()I"))
                  (let* ((%old-3 (java-field "pos" "I")) (%new-4 (dex-add-int %old-3 1)))
                    (java-set-field "pos" "I" %new-4)
                    %new-4))
        (let ((c (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "charAt"
                   "(I)C" (java-field "pos" "I"))))
          (when (or
                  (or (dex-if-eq c 13) (dex-if-eq c 10))
                  (dex-if-ne (dex-invoke-virtual excluded "Ljava/lang/String;" "indexOf" "(I)I" c) -1))
            (java-return (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;"
                           "substring" "(II)Ljava/lang/String;" start (java-field "pos" "I"))))))
      (java-return (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "substring"
                     "(I)Ljava/lang/String;" start))))
  (:method "readObject" "()Lorg/json/JSONObject;" () (:private)
    (let ((result (java-new "Lorg/json/JSONObject;" "()V")))
      (let ((first (dex-invoke-direct this :self "nextCleanInternal" "()I")))
        (when (dex-if-eq first 125) (java-return result))
        (when (dex-if-ne first -1) (java-set-field "pos" "I" (dex-sub-int (java-field "pos" "I") 1)))
        (java-loop (t)
          (let ((name (dex-invoke-virtual this :self "nextValue" "()Ljava/lang/Object;")))
            (when (not (dex-if-nez (dex-instance-of name "Ljava/lang/String;")))
              (progn
                (when (dex-if-eqz name)
                  (dex-throw (dex-invoke-virtual this :self "syntaxError"
                               "(Ljava/lang/String;)Lorg/json/JSONException;"
                               (dex-const-string "Names cannot be null"))))
                (dex-throw (dex-invoke-virtual this :self "syntaxError"
                             "(Ljava/lang/String;)Lorg/json/JSONException;"
                             (java-string "Names must be strings, but " ("Ljava/lang/Object;" name)
                               " is of type " ("Ljava/lang/String;" (dex-invoke-virtual
                                                                      (dex-invoke-virtual name
                                                                        "Ljava/lang/Object;" "getClass"
                                                                        "()Ljava/lang/Class;")
                                                                      "Ljava/lang/Class;" "getName"
                                                                      "()Ljava/lang/String;")))))))
            (let ((separator (dex-invoke-direct this :self "nextCleanInternal" "()I")))
              (when (and (dex-if-ne separator 58) (dex-if-ne separator 61))
                (dex-throw (dex-invoke-virtual this :self "syntaxError"
                             "(Ljava/lang/String;)Lorg/json/JSONException;"
                             (java-string "Expected ':' after " ("Ljava/lang/Object;" name)))))
              (when (and
                      (dex-if-lt (java-field "pos" "I")
                        (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;"
                          "length" "()I"))
                      (dex-if-eq
                        (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;"
                          "charAt" "(I)C" (java-field "pos" "I")) 62))
                (java-set-field "pos" "I" (dex-add-int (java-field "pos" "I") 1)))
              (dex-invoke-virtual result "Lorg/json/JSONObject;" "put"
                "(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;"
                (dex-check-cast "Ljava/lang/String;" name)
                (dex-invoke-virtual this :self "nextValue" "()Ljava/lang/Object;"))
              (block break-5
                (let ((%switch-6 (dex-invoke-direct this :self "nextCleanInternal" "()I")))
                  (tagbody
                    (dex-sparse-switch %switch-6 ((125) case-7) ((59) case-8) ((44) case-9) (:default case-10))
                    case-7
                    (java-return result)
                    case-8
                    case-9
                    (return-from continue)
                    case-10
                    (dex-throw (dex-invoke-virtual this :self "syntaxError"
                                 "(Ljava/lang/String;)Lorg/json/JSONException;"
                                 (dex-const-string "Unterminated object"))))))))))))
  (:method "readArray" "()Lorg/json/JSONArray;" () (:private)
    (let ((result (java-new "Lorg/json/JSONArray;" "()V")))
      (let ((has-trailing-separator 0))
        (java-loop (t)
          (block break-3
            (let ((%switch-4 (dex-invoke-direct this :self "nextCleanInternal" "()I")))
              (tagbody
                (dex-sparse-switch %switch-4 ((-1) case-5) ((93) case-6) ((44) case-7) ((59) case-8)
                  (:default case-9))
                case-5
                (dex-throw (dex-invoke-virtual this :self "syntaxError"
                             "(Ljava/lang/String;)Lorg/json/JSONException;"
                             (dex-const-string "Unterminated array")))
                case-6
                (when (dex-if-nez has-trailing-separator)
                  (dex-invoke-virtual result "Lorg/json/JSONArray;" "put"
                    "(Ljava/lang/Object;)Lorg/json/JSONArray;" 0))
                (java-return result)
                case-7
                case-8
                (dex-invoke-virtual result "Lorg/json/JSONArray;" "put"
                  "(Ljava/lang/Object;)Lorg/json/JSONArray;" 0)
                (setq has-trailing-separator 1)
                (return-from continue)
                case-9
                (java-set-field "pos" "I" (dex-sub-int (java-field "pos" "I") 1)))))
          (dex-invoke-virtual result "Lorg/json/JSONArray;" "put" "(Ljava/lang/Object;)Lorg/json/JSONArray;"
            (dex-invoke-virtual this :self "nextValue" "()Ljava/lang/Object;"))
          (block break-11
            (let ((%switch-12 (dex-invoke-direct this :self "nextCleanInternal" "()I")))
              (tagbody
                (dex-sparse-switch %switch-12 ((93) case-13) ((44) case-14) ((59) case-15) (:default case-16))
                case-13
                (java-return result)
                case-14
                case-15
                (setq has-trailing-separator 1)
                (return-from continue)
                case-16
                (dex-throw (dex-invoke-virtual this :self "syntaxError"
                             "(Ljava/lang/String;)Lorg/json/JSONException;"
                             (dex-const-string "Unterminated array"))))))))))
  (:method "syntaxError" "(Ljava/lang/String;)Lorg/json/JSONException;" (message) (:public)
    (java-return (java-new "Lorg/json/JSONException;" "(Ljava/lang/String;)V"
                   (java-string ("Ljava/lang/String;" message) ("Ljava/lang/Object;" this)))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string " at character " ("I" (java-field "pos" "I")) " of "
                   ("Ljava/lang/String;" (java-field "in" "Ljava/lang/String;")))))
  (:method "more" "()Z" () (:public)
    (java-return (b2i (dex-if-lt (java-field "pos" "I")
                        (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;"
                          "length" "()I")))))
  (:method "next" "()C" () (:public)
    (java-return (if (dex-if-lt (java-field "pos" "I")
                       (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;"
                         "length" "()I"))
                   (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "charAt"
                     "(I)C" (let* ((%old-1 (java-field "pos" "I")) (%new-2 (dex-add-int %old-1 1)))
                              (java-set-field "pos" "I" %new-2)
                              %old-1))
                   0)))
  (:method "next" "(C)C" (c) (:public)
    (let ((result (dex-invoke-virtual this :self "next" "()C")))
      (when (dex-if-ne result c)
        (dex-throw (dex-invoke-virtual this :self "syntaxError" "(Ljava/lang/String;)Lorg/json/JSONException;"
                     (java-string "Expected " ("C" c) " but was " ("C" result)))))
      (java-return result)))
  (:method "nextClean" "()C" () (:public)
    (let ((c (dex-invoke-direct this :self "nextCleanInternal" "()I")))
      (java-return (if (dex-if-eq c -1) 0 (dex-int-to-char c)))))
  (:method "next" "(I)Ljava/lang/String;" (length) (:public)
    (when (dex-if-gt (dex-add-int (java-field "pos" "I") length)
            (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "length" "()I"))
      (dex-throw (dex-invoke-virtual this :self "syntaxError" "(Ljava/lang/String;)Lorg/json/JSONException;"
                   (java-string ("I" length) " is out of bounds"))))
    (let ((result (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "substring"
                    "(II)Ljava/lang/String;" (java-field "pos" "I")
                    (dex-add-int (java-field "pos" "I") length))))
      (java-set-field "pos" "I" (dex-add-int (java-field "pos" "I") length))
      (java-return result)))
  (:method "nextTo" "(Ljava/lang/String;)Ljava/lang/String;" (excluded) (:public)
    (java-return (dex-invoke-virtual
                   (dex-invoke-direct this :self "nextToInternal" "(Ljava/lang/String;)Ljava/lang/String;"
                     excluded) "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
  (:method "nextTo" "(C)Ljava/lang/String;" (excluded) (:public)
    (java-return (dex-invoke-virtual
                   (dex-invoke-direct this :self "nextToInternal" "(Ljava/lang/String;)Ljava/lang/String;"
                     (dex-invoke-static "Ljava/lang/String;" "valueOf" "(C)Ljava/lang/String;" excluded))
                   "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
  (:method "skipPast" "(Ljava/lang/String;)V" (thru) (:public)
    (let ((i (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "indexOf"
               "(Ljava/lang/String;I)I" thru (java-field "pos" "I"))))
      (java-set-field "pos" "I"
        (if (dex-if-eq i -1)
          (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "length" "()I")
          (dex-add-int i (dex-invoke-virtual thru "Ljava/lang/String;" "length" "()I"))))))
  (:method "skipTo" "(C)C" (to) (:public)
    (let ((i (dex-invoke-virtual (java-field "in" "Ljava/lang/String;") "Ljava/lang/String;" "indexOf" "(II)I"
               to (java-field "pos" "I"))))
      (when (dex-if-eq i -1) (java-return 0))
      (java-set-field "pos" "I" i)
      (java-return to)))
  (:method "back" "()V" () (:public)
    (when (dex-if-eq
            (let* ((%old-1 (java-field "pos" "I")) (%new-2 (dex-sub-int %old-1 1)))
              (java-set-field "pos" "I" %new-2)
              %new-2) -1)
      (java-set-field "pos" "I" 0)))
  (:method "dehexchar" "(C)I" (hex) (:public :static)
    (when (and (dex-if-ge hex 48) (dex-if-le hex 57)) (java-return (dex-sub-int hex 48)))
    (when (and (dex-if-ge hex 65) (dex-if-le hex 70)) (java-return (dex-add-int (dex-sub-int hex 65) 10)))
    (when (and (dex-if-ge hex 97) (dex-if-le hex 102)) (java-return (dex-add-int (dex-sub-int hex 97) 10)))
    (java-return -1)))
