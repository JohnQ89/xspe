;;;; org-json.lisp - Java classes of org-json, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("java/lang/" "Boolean" "Byte" "CharSequence" "Class" "Double" "Enum" "Exception" "Float" "Integer" "Long"
    "Math" "Number" "NumberFormatException" "Object" "Package" "Short" "String" "StringBuilder" "Throwable")
  ("java/lang/reflect/" "Array")
  ("java/util/" "ArrayList" "Arrays" "Collection" "Iterator" "LinkedHashMap" "List" "Map" "Map$Entry" "Set")
  ("org/json/" "JSON" "JSONArray" "JSONException" "JSONObject" "JSONObject$1" "JSONStringer"
    "JSONStringer$Scope" "JSONTokener")
  ("snx/dalvik/" "Digits"))
(java-class "~JSON;"
  (:super "~Object;" :access (:final) :source t)
  (:super-init "()V" () (:private :constructor))
  (:method "checkDouble" "(D)D" (d) (:static)
    (when (or
            (dex-if-nez (dex-invoke-static "~Double;" "isInfinite" "(D)Z" d))
            (dex-if-nez (dex-invoke-static "~Double;" "isNaN" "(D)Z" d)))
      (dex-throw (java-new "~JSONException;" "(~String;)V" (java-string "Forbidden numeric value: " ("D" d)))))
    (java-return d))
  (:method "toBoolean" "(~Object;)~Boolean;" (value) (:static)
    :form
    (let ((b 0) (s 0))
      (block method
        (when (java-instance b "~Boolean;" value) (java-return b))
        (when (java-instance s "~String;" value)
          (progn
            (when (dex-if-nez (dex-invoke-virtual (dex-const-string "true") "~String;" "equalsIgnoreCase"
                                "(~String;)Z" s))
              (java-return (dex-invoke-static "~Boolean;" "valueOf" "(Z)~Boolean;" 1)))
            (when (dex-if-nez (dex-invoke-virtual (dex-const-string "false") "~String;" "equalsIgnoreCase"
                                "(~String;)Z" s))
              (java-return (dex-invoke-static "~Boolean;" "valueOf" "(Z)~Boolean;" 0)))))
        (java-return 0))))
  (:method "toDouble" "(~Object;)~Double;" (value) (:static)
    :form
    (let ((d 0) (n 0) (s 0))
      (block method
        (when (java-instance d "~Double;" value) (java-return d))
        (when (java-instance n "~Number;" value)
          (java-return (dex-invoke-static "~Double;" "valueOf" "(D)~Double;"
                         (dex-invoke-virtual n "~Number;" "doubleValue" "()D"))))
        (when (java-instance s "~String;" value)
          (dex-try
            (java-return (dex-invoke-static "~Double;" "valueOf" "(~String;)~Double;" s))
            (:catch ("~NumberFormatException;") ignored)))
        (java-return 0))))
  (:method "toInteger" "(~Object;)~Integer;" (value) (:static)
    :form
    (let ((i 0) (n 0) (s 0))
      (block method
        (when (java-instance i "~Integer;" value) (java-return i))
        (when (java-instance n "~Number;" value)
          (java-return (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;"
                         (dex-invoke-virtual n "~Number;" "intValue" "()I"))))
        (when (java-instance s "~String;" value)
          (dex-try
            (java-return (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;"
                           (dex-double-to-int (dex-invoke-static "~Double;" "parseDouble" "(~String;)D" s))))
            (:catch ("~NumberFormatException;") ignored)))
        (java-return 0))))
  (:method "toLong" "(~Object;)~Long;" (value) (:static)
    :form
    (let ((l 0) (n 0) (s 0))
      (block method
        (when (java-instance l "~Long;" value) (java-return l))
        (when (java-instance n "~Number;" value)
          (java-return (dex-invoke-static "~Long;" "valueOf" "(J)~Long;"
                         (dex-invoke-virtual n "~Number;" "longValue" "()J"))))
        (when (java-instance s "~String;" value)
          (dex-try
            (java-return (dex-invoke-static "~Long;" "valueOf" "(J)~Long;"
                           (dex-double-to-long (dex-invoke-static "~Double;" "parseDouble" "(~String;)D" s))))
            (:catch ("~NumberFormatException;") ignored)))
        (java-return 0))))
  (:method "toString" "(~Object;)~String;" (value) (:static)
    :form
    (let ((s 0))
      (block method
        (when (java-instance s "~String;" value) (java-return s))
        (java-return (if (dex-if-nez value)
                       (dex-invoke-static "~Digits;" "valueOf" "(~Object;)~String;" value)
                       0)))))
  (:method "typeMismatch" "(~Object;~Object;~String;)~JSONException;" (index-or-name actual required-type)
      (:static)
    (when (dex-if-eqz actual)
      (dex-throw (java-new "~JSONException;" "(~String;)V"
                   (java-string "Value at " ("~Object;" index-or-name) " is null."))))
    (dex-throw (java-new "~JSONException;" "(~String;)V"
                 (java-string "Value " ("~Object;" actual) " at " ("~Object;" index-or-name) " of type "
                   ("~String;" (dex-invoke-virtual
                                 (dex-invoke-virtual actual "~Object;" "getClass" "()~Class;") "~Class;"
                                 "getName" "()~String;")) " cannot be converted to "
                   ("~String;" required-type)))))
  (:method "typeMismatch" "(~Object;~String;)~JSONException;" (actual required-type) (:static)
    (when (dex-if-eqz actual)
      (dex-throw (java-new "~JSONException;" "(~String;)V" (dex-const-string "Value is null."))))
    (dex-throw (java-new "~JSONException;" "(~String;)V"
                 (java-string "Value " ("~Object;" actual) " of type "
                   ("~String;" (dex-invoke-virtual
                                 (dex-invoke-virtual actual "~Object;" "getClass" "()~Class;") "~Class;"
                                 "getName" "()~String;")) " cannot be converted to "
                   ("~String;" required-type))))))
(java-class "~JSONArray;"
  (:super "~Object;" :access (:public) :source t)
  (:field "values" "~List;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "values" (java-new "~ArrayList;" "()V")))
  (:method "<init>" "(~Collection;)V" (copy-from) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "()V")
    (when (dex-if-nez copy-from)
      (java-for-each (o "~Collection;" copy-from)
        (dex-invoke-virtual this :self "put" "(~Object;)~JSONArray;"
          (dex-invoke-static "~JSONObject;" "wrap" "(~Object;)~Object;" o)))))
  (:method "<init>" "(~JSONTokener;)V" (read-from) (:public :constructor)
    :form
    (let ((a 0))
      (block method
        (dex-invoke-direct this "~Object;" "<init>" "()V")
        (let ((object (dex-invoke-virtual read-from "~JSONTokener;" "nextValue" "()~Object;")))
          (when (not (java-instance a :self object))
            (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~String;)~JSONException;" object
                         (dex-const-string "JSONArray"))))
          (java-set-field "values" (dex-iget-object a :self "values" "~List;"))))))
  (:method "<init>" "(~String;)V" (json) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~JSONTokener;)V" (java-new "~JSONTokener;" "(~String;)V" json)))
  (:method "<init>" "(~Object;)V" (array) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (not (dex-if-nez (dex-invoke-virtual (dex-invoke-virtual array "~Object;" "getClass" "()~Class;")
                             "~Class;" "isArray" "()Z")))
      (dex-throw (java-new "~JSONException;" "(~String;)V"
                   (java-string "Not a primitive array: "
                     ("~Object;" (dex-invoke-virtual array "~Object;" "getClass" "()~Class;"))))))
    (let ((length (dex-invoke-static "~Array;" "getLength" "(~Object;)I" array)))
      (java-set-field "values" (java-new "~ArrayList;" "(I)V" length))
      (let* ((i 0))
        (java-loop ((dex-if-lt i length) (setq i (dex-add-int i 1)))
          (dex-invoke-virtual this :self "put" "(~Object;)~JSONArray;"
            (dex-invoke-static "~JSONObject;" "wrap" "(~Object;)~Object;"
              (dex-invoke-static "~Array;" "get" "(~Object;I)~Object;" array i)))))))
  (:method "length" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "values") "~List;" "size" "()I")))
  (:method "put" "(Z)~JSONArray;" (value) (:public)
    (dex-invoke-interface (java-field "values") "~List;" "add" "(~Object;)Z"
      (dex-invoke-static "~Boolean;" "valueOf" "(Z)~Boolean;" value))
    (java-return this))
  (:method "put" "(D)~JSONArray;" (value) (:public)
    (dex-invoke-interface (java-field "values") "~List;" "add" "(~Object;)Z"
      (dex-invoke-static "~Double;" "valueOf" "(D)~Double;"
        (dex-invoke-static "~JSON;" "checkDouble" "(D)D" value)))
    (java-return this))
  (:method "put" "(I)~JSONArray;" (value) (:public)
    (dex-invoke-interface (java-field "values") "~List;" "add" "(~Object;)Z"
      (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" value))
    (java-return this))
  (:method "put" "(J)~JSONArray;" (value) (:public)
    (dex-invoke-interface (java-field "values") "~List;" "add" "(~Object;)Z"
      (dex-invoke-static "~Long;" "valueOf" "(J)~Long;" value))
    (java-return this))
  (:method "put" "(~Object;)~JSONArray;" (value) (:public)
    (dex-invoke-interface (java-field "values") "~List;" "add" "(~Object;)Z" value)
    (java-return this))
  (:method "checkedPut" "(~Object;)V" (value) ()
    :form
    (let ((n 0))
      (block method
        (when (java-instance n "~Number;" value)
          (dex-invoke-static "~JSON;" "checkDouble" "(D)D"
            (dex-invoke-virtual n "~Number;" "doubleValue" "()D")))
        (dex-invoke-virtual this :self "put" "(~Object;)~JSONArray;" value))))
  (:method "put" "(IZ)~JSONArray;" (index value) (:public)
    (java-return (dex-invoke-virtual this :self "put" "(I~Object;)~JSONArray;" index
                   (dex-invoke-static "~Boolean;" "valueOf" "(Z)~Boolean;" value))))
  (:method "put" "(ID)~JSONArray;" (index value) (:public)
    (java-return (dex-invoke-virtual this :self "put" "(I~Object;)~JSONArray;" index
                   (dex-invoke-static "~Double;" "valueOf" "(D)~Double;" value))))
  (:method "put" "(II)~JSONArray;" (index value) (:public)
    (java-return (dex-invoke-virtual this :self "put" "(I~Object;)~JSONArray;" index
                   (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" value))))
  (:method "put" "(IJ)~JSONArray;" (index value) (:public)
    (java-return (dex-invoke-virtual this :self "put" "(I~Object;)~JSONArray;" index
                   (dex-invoke-static "~Long;" "valueOf" "(J)~Long;" value))))
  (:method "put" "(I~Object;)~JSONArray;" (index value) (:public)
    :form
    (let ((n 0))
      (block method
        (when (java-instance n "~Number;" value)
          (dex-invoke-static "~JSON;" "checkDouble" "(D)D"
            (dex-invoke-virtual n "~Number;" "doubleValue" "()D")))
        (java-loop ((dex-if-le (dex-invoke-interface (java-field "values") "~List;" "size" "()I") index))
          (dex-invoke-interface (java-field "values") "~List;" "add" "(~Object;)Z" 0))
        (dex-invoke-interface (java-field "values") "~List;" "set" "(I~Object;)~Object;" index value)
        (java-return this))))
  (:method "isNull" "(I)Z" (index) (:public)
    (let ((value (java-self "opt" this index)))
      (java-return (b2i (or
                          (dex-if-eqz value)
                          (dex-if-eq value (dex-sget-object "~JSONObject;" "NULL" "~Object;")))))))
  (:method "get" "(I)~Object;" (index) (:public)
    (dex-try
      (let ((value (dex-invoke-interface (java-field "values") "~List;" "get" "(I)~Object;" index)))
        (when (dex-if-eqz value)
          (dex-throw (java-new "~JSONException;" "(~String;)V"
                       (java-string "Value at " ("I" index) " is null."))))
        (java-return value))
      (:catch ("Ljava/lang/IndexOutOfBoundsException;") e
        (dex-throw (java-new "~JSONException;" "(~String;~Throwable;)V"
                     (java-string "Index " ("I" index) " out of range [0.."
                       ("I" (dex-invoke-interface (java-field "values") "~List;" "size" "()I")) ")") e)))))
  (:method "opt" "(I)~Object;" (index) (:public)
    (java-return (if (or
                       (dex-if-ltz index)
                       (dex-if-ge index (dex-invoke-interface (java-field "values") "~List;" "size" "()I")))
                   0
                   (dex-invoke-interface (java-field "values") "~List;" "get" "(I)~Object;" index))))
  (:method "remove" "(I)~Object;" (index) (:public)
    (java-return (if (or
                       (dex-if-ltz index)
                       (dex-if-ge index (dex-invoke-interface (java-field "values") "~List;" "size" "()I")))
                   0
                   (dex-invoke-interface (java-field "values") "~List;" "remove" "(I)~Object;" index))))
  (:method "getBoolean" "(I)Z" (index) (:public)
    (let ((object (java-self "get" this index)))
      (let ((result (dex-invoke-static "~JSON;" "toBoolean" "(~Object;)~Boolean;" object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" index) object
                       (dex-const-string "boolean"))))
        (java-return (dex-invoke-virtual result "~Boolean;" "booleanValue" "()Z")))))
  (:method "optBoolean" "(I)Z" (index) (:public)
    (java-return (dex-invoke-virtual this :self "optBoolean" "(IZ)Z" index 0)))
  (:method "optBoolean" "(IZ)Z" (index fallback) (:public)
    (let ((r (dex-invoke-static "~JSON;" "toBoolean" "(~Object;)~Boolean;" (java-self "opt" this index))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "~Boolean;" "booleanValue" "()Z") fallback))))
  (:method "getDouble" "(I)D" (index) (:public)
    (let ((object (java-self "get" this index)))
      (let ((result (dex-invoke-static "~JSON;" "toDouble" "(~Object;)~Double;" object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" index) object
                       (dex-const-string "double"))))
        (java-return (dex-invoke-virtual result "~Double;" "doubleValue" "()D")))))
  (:method "optDouble" "(I)D" (index) (:public)
    (java-return (dex-invoke-virtual this :self "optDouble" "(ID)D" index (dex-sget-wide "~Double;" "NaN" "D"))))
  (:method "optDouble" "(ID)D" (index fallback) (:public)
    (let ((r (dex-invoke-static "~JSON;" "toDouble" "(~Object;)~Double;" (java-self "opt" this index))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "~Double;" "doubleValue" "()D") fallback))))
  (:method "getInt" "(I)I" (index) (:public)
    (let ((object (java-self "get" this index)))
      (let ((result (dex-invoke-static "~JSON;" "toInteger" "(~Object;)~Integer;" object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" index) object
                       (dex-const-string "int"))))
        (java-return (dex-invoke-virtual result "~Integer;" "intValue" "()I")))))
  (:method "optInt" "(I)I" (index) (:public)
    (java-return (dex-invoke-virtual this :self "optInt" "(II)I" index 0)))
  (:method "optInt" "(II)I" (index fallback) (:public)
    (let ((r (dex-invoke-static "~JSON;" "toInteger" "(~Object;)~Integer;" (java-self "opt" this index))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "~Integer;" "intValue" "()I") fallback))))
  (:method "getLong" "(I)J" (index) (:public)
    (let ((object (java-self "get" this index)))
      (let ((result (dex-invoke-static "~JSON;" "toLong" "(~Object;)~Long;" object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" index) object
                       (dex-const-string "long"))))
        (java-return (dex-invoke-virtual result "~Long;" "longValue" "()J")))))
  (:method "optLong" "(I)J" (index) (:public)
    (java-return (dex-invoke-virtual this :self "optLong" "(IJ)J" index 0)))
  (:method "optLong" "(IJ)J" (index fallback) (:public)
    (let ((r (dex-invoke-static "~JSON;" "toLong" "(~Object;)~Long;" (java-self "opt" this index))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "~Long;" "longValue" "()J") fallback))))
  (:method "getString" "(I)~String;" (index) (:public)
    (let ((object (java-self "get" this index)))
      (let ((result (dex-invoke-static "~JSON;" "toString" "(~Object;)~String;" object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" index) object
                       (dex-const-string "String"))))
        (java-return result))))
  (:method "optString" "(I)~String;" (index) (:public)
    (java-return (dex-invoke-virtual this :self "optString" "(I~String;)~String;" index (dex-const-string ""))))
  (:method "optString" "(I~String;)~String;" (index fallback) (:public)
    (let ((r (dex-invoke-static "~JSON;" "toString" "(~Object;)~String;" (java-self "opt" this index))))
      (java-return (if (dex-if-nez r) r fallback))))
  (:method "getJSONArray" "(I)~JSONArray;" (index) (:public)
    :form
    (let ((a 0))
      (block method
        (let ((object (java-self "get" this index)))
          (when (java-instance a :self object) (java-return a))
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" index) object
                       (dex-const-string "JSONArray")))))))
  (:method "optJSONArray" "(I)~JSONArray;" (index) (:public)
    :form
    (let ((a 0)) (block method (java-return (if (java-instance a :self (java-self "opt" this index)) a 0)))))
  (:method "getJSONObject" "(I)~JSONObject;" (index) (:public)
    :form
    (let ((o 0))
      (block method
        (let ((object (java-self "get" this index)))
          (when (java-instance o "~JSONObject;" object) (java-return o))
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" index) object
                       (dex-const-string "JSONObject")))))))
  (:method "optJSONObject" "(I)~JSONObject;" (index) (:public)
    :form
    (let ((o 0))
      (block method (java-return (if (java-instance o "~JSONObject;" (java-self "opt" this index)) o 0)))))
  (:method "toJSONObject" "(~JSONArray;)~JSONObject;" (names) (:public)
    (let ((result (java-new "~JSONObject;" "()V")))
      (let ((length (dex-invoke-static "~Math;" "min" "(II)I" (java-self "length" names)
                      (dex-invoke-interface (java-field "values") "~List;" "size" "()I"))))
        (when (dex-if-eqz length) (java-return 0))
        (let* ((i 0))
          (java-loop ((dex-if-lt i length) (setq i (dex-add-int i 1)))
            (dex-invoke-virtual result "~JSONObject;" "put" "(~String;~Object;)~JSONObject;"
              (dex-invoke-static "~JSON;" "toString" "(~Object;)~String;" (java-self "opt" names i))
              (java-self "opt" this i))))
        (java-return result))))
  (:method "join" "(~String;)~String;" (separator) (:public)
    (let ((stringer (java-new "~JSONStringer;" "()V")))
      (dex-invoke-virtual stringer "~JSONStringer;" "open" "(~JSONStringer$Scope;~String;)~JSONStringer;"
        (dex-sget-object "~JSONStringer$Scope;" "NULL" "~JSONStringer$Scope;") (dex-const-string ""))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-interface (java-field "values") "~List;" "size" "()I"))
                    (setq i (dex-add-int i 1)))
          (when (dex-if-gtz i)
            (dex-invoke-virtual (dex-iget-object stringer "~JSONStringer;" "out" "~StringBuilder;")
              "~StringBuilder;" "append" "(~String;)~StringBuilder;" separator))
          (dex-invoke-virtual stringer "~JSONStringer;" "value" "(~Object;)~JSONStringer;"
            (dex-invoke-interface (java-field "values") "~List;" "get" "(I)~Object;" i))))
      (dex-invoke-virtual stringer "~JSONStringer;" "close"
        "(~JSONStringer$Scope;~JSONStringer$Scope;~String;)~JSONStringer;"
        (dex-sget-object "~JSONStringer$Scope;" "NULL" "~JSONStringer$Scope;")
        (dex-sget-object "~JSONStringer$Scope;" "NULL" "~JSONStringer$Scope;") (dex-const-string ""))
      (java-return (dex-invoke-virtual (dex-iget-object stringer "~JSONStringer;" "out" "~StringBuilder;")
                     "~StringBuilder;" "toString" "()~String;"))))
  (:method "toString" "()~String;" () (:public)
    (dex-try
      (let ((stringer (java-new "~JSONStringer;" "()V")))
        (java-self "writeTo" this stringer)
        (java-return (dex-invoke-virtual stringer "~JSONStringer;" "toString" "()~String;")))
      (:catch ("~JSONException;") e (java-return 0))))
  (:method "toString" "(I)~String;" (indent-spaces) (:public)
    (let ((stringer (java-new "~JSONStringer;" "(I)V" indent-spaces)))
      (java-self "writeTo" this stringer)
      (java-return (dex-invoke-virtual stringer "~JSONStringer;" "toString" "()~String;"))))
  (:method "writeTo" "(~JSONStringer;)V" (stringer) ()
    (dex-invoke-virtual stringer "~JSONStringer;" "array" "()~JSONStringer;")
    (java-for-each (value "~List;" (java-field "values"))
      (dex-invoke-virtual stringer "~JSONStringer;" "value" "(~Object;)~JSONStringer;" value))
    (dex-invoke-virtual stringer "~JSONStringer;" "endArray" "()~JSONStringer;"))
  (:method "equals" "(~Object;)Z" (o) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (b2i (and
                            (java-instance a :self o)
                            (dex-if-nez (dex-invoke-interface (dex-iget-object a :self "values" "~List;")
                                          "~List;" "equals" "(~Object;)Z" (java-field "values")))))))))
  (:delegate-i "hashCode" "()I" () "values"))
(java-class "~JSONException;"
  (:super "~Exception;" :access (:public) :source t)
  (:super-init "(~String;)V" (message))
  (:super-init "(~String;~Throwable;)V" (message cause))
  (:super-init "(~Throwable;)V" (cause)))
(java-class "~JSONObject;"
  (:super "~Object;" :access (:public) :source t)
  (:field "NULL" "~Object;" (:public :static :final))
  (:field "values" "~LinkedHashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "values" (java-new "~LinkedHashMap;" "()V")))
  (:method "<init>" "(~Map;)V" (copy-from) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "()V")
    (java-for-each (o "~Set;" (dex-invoke-interface copy-from "~Map;" "entrySet" "()~Set;"))
      (let ((e (dex-check-cast "~Map$Entry;" o)))
        (let ((key (dex-check-cast "~String;" (dex-invoke-interface e "~Map$Entry;" "getKey" "()~Object;"))))
          (when (dex-if-eqz key)
            (dex-throw (java-new "Ljava/lang/NullPointerException;" "(~String;)V"
                         (dex-const-string "key == null"))))
          (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "put" "(~Object;~Object;)~Object;" key
            (java-static "wrap" (dex-invoke-interface e "~Map$Entry;" "getValue" "()~Object;")))))))
  (:method "<init>" "(~JSONTokener;)V" (read-from) (:public :constructor)
    :form
    (let ((o 0))
      (block method
        (dex-invoke-direct this "~Object;" "<init>" "()V")
        (let ((object (dex-invoke-virtual read-from "~JSONTokener;" "nextValue" "()~Object;")))
          (when (not (java-instance o :self object))
            (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~String;)~JSONException;" object
                         (dex-const-string "JSONObject"))))
          (java-set-field "values" (dex-iget-object o :self "values" "~LinkedHashMap;"))))))
  (:method "<init>" "(~String;)V" (json) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~JSONTokener;)V" (java-new "~JSONTokener;" "(~String;)V" json)))
  (:method "<init>" "(~JSONObject;[~String;)V" (copy-from names) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "()V")
    (java-for-each (name "[~String;" names)
      (let ((value (java-self "opt" copy-from name)))
        (when (dex-if-nez value)
          (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "put" "(~Object;~Object;)~Object;" name
            value)))))
  (:method "length" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "size" "()I")))
  (:method "put" "(~String;Z)~JSONObject;" (name value) (:public)
    (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "put" "(~Object;~Object;)~Object;"
      (java-self "checkName" this name) (dex-invoke-static "~Boolean;" "valueOf" "(Z)~Boolean;" value))
    (java-return this))
  (:method "put" "(~String;D)~JSONObject;" (name value) (:public)
    (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "put" "(~Object;~Object;)~Object;"
      (java-self "checkName" this name)
      (dex-invoke-static "~Double;" "valueOf" "(D)~Double;"
        (dex-invoke-static "~JSON;" "checkDouble" "(D)D" value)))
    (java-return this))
  (:method "put" "(~String;I)~JSONObject;" (name value) (:public)
    (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "put" "(~Object;~Object;)~Object;"
      (java-self "checkName" this name) (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" value))
    (java-return this))
  (:method "put" "(~String;J)~JSONObject;" (name value) (:public)
    (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "put" "(~Object;~Object;)~Object;"
      (java-self "checkName" this name) (dex-invoke-static "~Long;" "valueOf" "(J)~Long;" value))
    (java-return this))
  (:method "put" "(~String;~Object;)~JSONObject;" (name value) (:public)
    :form
    (let ((n 0))
      (block method
        (when (dex-if-eqz value)
          (progn
            (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "remove" "(~Object;)~Object;" name)
            (java-return this)))
        (when (java-instance n "~Number;" value)
          (dex-invoke-static "~JSON;" "checkDouble" "(D)D"
            (dex-invoke-virtual n "~Number;" "doubleValue" "()D")))
        (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "put" "(~Object;~Object;)~Object;"
          (java-self "checkName" this name) value)
        (java-return this))))
  (:method "putOpt" "(~String;~Object;)~JSONObject;" (name value) (:public)
    (when (or (dex-if-eqz name) (dex-if-eqz value)) (java-return this))
    (java-return (dex-invoke-virtual this :self "put" "(~String;~Object;)~JSONObject;" name value)))
  (:method "accumulate" "(~String;~Object;)~JSONObject;" (name value) (:public)
    :form
    (let ((a 0))
      (block method
        (let ((current (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "get" "(~Object;)~Object;"
                         (java-self "checkName" this name))))
          (when (dex-if-eqz current)
            (java-return (dex-invoke-virtual this :self "put" "(~String;~Object;)~JSONObject;" name value)))
          (if (java-instance a "~JSONArray;" current)
            (dex-invoke-virtual a "~JSONArray;" "checkedPut" "(~Object;)V" value)
            (let ((array (java-new "~JSONArray;" "()V")))
              (dex-invoke-virtual array "~JSONArray;" "checkedPut" "(~Object;)V" current)
              (dex-invoke-virtual array "~JSONArray;" "checkedPut" "(~Object;)V" value)
              (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "put" "(~Object;~Object;)~Object;"
                name array)))
          (java-return this)))))
  (:method "append" "(~String;~Object;)~JSONObject;" (name value) (:public)
    :form
    (let ((a 0))
      (block method
        (let ((current (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "get" "(~Object;)~Object;"
                         (java-self "checkName" this name))))
          (let ((array 0))
            (if (java-instance a "~JSONArray;" current)
              (setq array a)
              (if (dex-if-eqz current)
                (progn
                  (setq array (java-new "~JSONArray;" "()V"))
                  (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "put"
                    "(~Object;~Object;)~Object;" name array))
                (dex-throw (java-new "~JSONException;" "(~String;)V"
                             (java-string "Key " ("~String;" name) " is not a JSONArray")))))
            (dex-invoke-virtual array "~JSONArray;" "checkedPut" "(~Object;)V" value)
            (java-return this))))))
  (:method "checkName" "(~String;)~String;" (name) ()
    (when (dex-if-eqz name)
      (dex-throw (java-new "~JSONException;" "(~String;)V" (dex-const-string "Names must be non-null"))))
    (java-return name))
  (:method "remove" "(~String;)~Object;" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "remove" "(~Object;)~Object;"
                   name)))
  (:method "isNull" "(~String;)Z" (name) (:public)
    (let ((value (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "get" "(~Object;)~Object;" name)))
      (java-return (b2i (or (dex-if-eqz value) (dex-if-eq value (java-sget "NULL")))))))
  (:method "has" "(~String;)Z" (name) (:public)
    (java-return (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "containsKey" "(~Object;)Z" name)))
  (:method "get" "(~String;)~Object;" (name) (:public)
    (let ((result (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "get" "(~Object;)~Object;" name)))
      (when (dex-if-eqz result)
        (dex-throw (java-new "~JSONException;" "(~String;)V" (java-string "No value for " ("~String;" name)))))
      (java-return result)))
  (:method "opt" "(~String;)~Object;" (name) (:public)
    (java-return (if (dex-if-eqz name)
                   0
                   (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "get" "(~Object;)~Object;" name))))
  (:method "getBoolean" "(~String;)Z" (name) (:public)
    (let ((object (java-self "get" this name)))
      (let ((result (dex-invoke-static "~JSON;" "toBoolean" "(~Object;)~Boolean;" object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       name object (dex-const-string "boolean"))))
        (java-return (dex-invoke-virtual result "~Boolean;" "booleanValue" "()Z")))))
  (:method "optBoolean" "(~String;)Z" (name) (:public)
    (java-return (dex-invoke-virtual this :self "optBoolean" "(~String;Z)Z" name 0)))
  (:method "optBoolean" "(~String;Z)Z" (name fallback) (:public)
    (let ((r (dex-invoke-static "~JSON;" "toBoolean" "(~Object;)~Boolean;" (java-self "opt" this name))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "~Boolean;" "booleanValue" "()Z") fallback))))
  (:method "getDouble" "(~String;)D" (name) (:public)
    (let ((object (java-self "get" this name)))
      (let ((result (dex-invoke-static "~JSON;" "toDouble" "(~Object;)~Double;" object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       name object (dex-const-string "double"))))
        (java-return (dex-invoke-virtual result "~Double;" "doubleValue" "()D")))))
  (:method "optDouble" "(~String;)D" (name) (:public)
    (java-return (dex-invoke-virtual this :self "optDouble" "(~String;D)D" name
                   (dex-sget-wide "~Double;" "NaN" "D"))))
  (:method "optDouble" "(~String;D)D" (name fallback) (:public)
    (let ((r (dex-invoke-static "~JSON;" "toDouble" "(~Object;)~Double;" (java-self "opt" this name))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "~Double;" "doubleValue" "()D") fallback))))
  (:method "getInt" "(~String;)I" (name) (:public)
    (let ((object (java-self "get" this name)))
      (let ((result (dex-invoke-static "~JSON;" "toInteger" "(~Object;)~Integer;" object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       name object (dex-const-string "int"))))
        (java-return (dex-invoke-virtual result "~Integer;" "intValue" "()I")))))
  (:method "optInt" "(~String;)I" (name) (:public)
    (java-return (dex-invoke-virtual this :self "optInt" "(~String;I)I" name 0)))
  (:method "optInt" "(~String;I)I" (name fallback) (:public)
    (let ((r (dex-invoke-static "~JSON;" "toInteger" "(~Object;)~Integer;" (java-self "opt" this name))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "~Integer;" "intValue" "()I") fallback))))
  (:method "getLong" "(~String;)J" (name) (:public)
    (let ((object (java-self "get" this name)))
      (let ((result (dex-invoke-static "~JSON;" "toLong" "(~Object;)~Long;" object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       name object (dex-const-string "long"))))
        (java-return (dex-invoke-virtual result "~Long;" "longValue" "()J")))))
  (:method "optLong" "(~String;)J" (name) (:public)
    (java-return (dex-invoke-virtual this :self "optLong" "(~String;J)J" name 0)))
  (:method "optLong" "(~String;J)J" (name fallback) (:public)
    (let ((r (dex-invoke-static "~JSON;" "toLong" "(~Object;)~Long;" (java-self "opt" this name))))
      (java-return (if (dex-if-nez r) (dex-invoke-virtual r "~Long;" "longValue" "()J") fallback))))
  (:method "getString" "(~String;)~String;" (name) (:public)
    (let ((object (java-self "get" this name)))
      (let ((result (dex-invoke-static "~JSON;" "toString" "(~Object;)~String;" object)))
        (when (dex-if-eqz result)
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       name object (dex-const-string "String"))))
        (java-return result))))
  (:method "optString" "(~String;)~String;" (name) (:public)
    (java-return (dex-invoke-virtual this :self "optString" "(~String;~String;)~String;" name
                   (dex-const-string ""))))
  (:method "optString" "(~String;~String;)~String;" (name fallback) (:public)
    (let ((r (dex-invoke-static "~JSON;" "toString" "(~Object;)~String;" (java-self "opt" this name))))
      (java-return (if (dex-if-nez r) r fallback))))
  (:method "getJSONArray" "(~String;)~JSONArray;" (name) (:public)
    :form
    (let ((a 0))
      (block method
        (let ((object (java-self "get" this name)))
          (when (java-instance a "~JSONArray;" object) (java-return a))
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       name object (dex-const-string "JSONArray")))))))
  (:method "optJSONArray" "(~String;)~JSONArray;" (name) (:public)
    :form
    (let ((a 0))
      (block method (java-return (if (java-instance a "~JSONArray;" (java-self "opt" this name)) a 0)))))
  (:method "getJSONObject" "(~String;)~JSONObject;" (name) (:public)
    :form
    (let ((o 0))
      (block method
        (let ((object (java-self "get" this name)))
          (when (java-instance o :self object) (java-return o))
          (dex-throw (dex-invoke-static "~JSON;" "typeMismatch" "(~Object;~Object;~String;)~JSONException;"
                       name object (dex-const-string "JSONObject")))))))
  (:method "optJSONObject" "(~String;)~JSONObject;" (name) (:public)
    :form
    (let ((o 0)) (block method (java-return (if (java-instance o :self (java-self "opt" this name)) o 0)))))
  (:method "toJSONArray" "(~JSONArray;)~JSONArray;" (names) (:public)
    (let ((result (java-new "~JSONArray;" "()V")))
      (when (dex-if-eqz names) (java-return 0))
      (let ((length (dex-invoke-virtual names "~JSONArray;" "length" "()I")))
        (when (dex-if-eqz length) (java-return 0))
        (let* ((i 0))
          (java-loop ((dex-if-lt i length) (setq i (dex-add-int i 1)))
            (dex-invoke-virtual result "~JSONArray;" "put" "(~Object;)~JSONArray;"
              (java-self "opt" this (dex-invoke-static "~JSON;" "toString" "(~Object;)~String;"
                                      (dex-invoke-virtual names "~JSONArray;" "opt" "(I)~Object;" i))))))
        (java-return result))))
  (:method "keys" "()~Iterator;" () (:public)
    (java-return (dex-invoke-interface
                   (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "keySet" "()~Set;") "~Set;"
                   "iterator" "()~Iterator;")))
  (:delegate "keySet" "()~Set;" () "values")
  (:method "names" "()~JSONArray;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "isEmpty" "()Z"))
                   0
                   (java-new "~JSONArray;" "(~Collection;)V"
                     (java-new "~ArrayList;" "(~Collection;)V"
                       (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "keySet" "()~Set;"))))))
  (:method "toString" "()~String;" () (:public)
    (dex-try
      (let ((stringer (java-new "~JSONStringer;" "()V")))
        (java-self "writeTo" this stringer)
        (java-return (dex-invoke-virtual stringer "~JSONStringer;" "toString" "()~String;")))
      (:catch ("~JSONException;") e (java-return 0))))
  (:method "toString" "(I)~String;" (indent-spaces) (:public)
    (let ((stringer (java-new "~JSONStringer;" "(I)V" indent-spaces)))
      (java-self "writeTo" this stringer)
      (java-return (dex-invoke-virtual stringer "~JSONStringer;" "toString" "()~String;"))))
  (:method "writeTo" "(~JSONStringer;)V" (stringer) ()
    (dex-invoke-virtual stringer "~JSONStringer;" "object" "()~JSONStringer;")
    (java-for-each (e "~Set;"
                     (dex-invoke-virtual (java-field "values") "~LinkedHashMap;" "entrySet" "()~Set;")
                     :as "~Map$Entry;")
      (dex-invoke-virtual
        (dex-invoke-virtual stringer "~JSONStringer;" "key" "(~String;)~JSONStringer;"
          (dex-check-cast "~String;" (dex-invoke-interface e "~Map$Entry;" "getKey" "()~Object;")))
        "~JSONStringer;" "value" "(~Object;)~JSONStringer;"
        (dex-invoke-interface e "~Map$Entry;" "getValue" "()~Object;")))
    (dex-invoke-virtual stringer "~JSONStringer;" "endObject" "()~JSONStringer;"))
  (:method "numberToString" "(~Number;)~String;" (number) (:public :static)
    (when (dex-if-eqz number)
      (dex-throw (java-new "~JSONException;" "(~String;)V" (dex-const-string "Number must be non-null"))))
    (let ((d (dex-invoke-virtual number "~Number;" "doubleValue" "()D")))
      (dex-invoke-static "~JSON;" "checkDouble" "(D)D" d)
      (when (dex-if-nez (dex-invoke-virtual number "~Number;" "equals" "(~Object;)Z"
                          (dex-invoke-static "~Double;" "valueOf" "(D)~Double;"
                            (dex-neg-double (dex-const-double #x0)))))
        (java-return (dex-const-string "-0")))
      (let ((long-value (dex-invoke-virtual number "~Number;" "longValue" "()J")))
        (when (dex-if-eqz (dex-cmpl-double d (dex-long-to-double long-value)))
          (java-return (dex-invoke-static "~Long;" "toString" "(J)~String;" long-value)))
        (java-return (dex-invoke-static "~Digits;" "valueOf" "(~Object;)~String;" number)))))
  (:method "quote" "(~String;)~String;" (data) (:public :static)
    (when (dex-if-eqz data) (java-return (dex-const-string "\"\"")))
    (dex-try
      (let ((stringer (java-new "~JSONStringer;" "()V")))
        (dex-invoke-virtual stringer "~JSONStringer;" "open" "(~JSONStringer$Scope;~String;)~JSONStringer;"
          (dex-sget-object "~JSONStringer$Scope;" "NULL" "~JSONStringer$Scope;") (dex-const-string ""))
        (dex-invoke-virtual stringer "~JSONStringer;" "value" "(~Object;)~JSONStringer;" data)
        (dex-invoke-virtual stringer "~JSONStringer;" "close"
          "(~JSONStringer$Scope;~JSONStringer$Scope;~String;)~JSONStringer;"
          (dex-sget-object "~JSONStringer$Scope;" "NULL" "~JSONStringer$Scope;")
          (dex-sget-object "~JSONStringer$Scope;" "NULL" "~JSONStringer$Scope;") (dex-const-string ""))
        (java-return (dex-invoke-virtual stringer "~JSONStringer;" "toString" "()~String;")))
      (:catch ("~JSONException;") e (dex-throw (java-new "Ljava/lang/AssertionError;" "()V")))))
  (:method "wrap" "(~Object;)~Object;" (o) (:public :static)
    :form
    (let ((c 0) (m 0))
      (block method
        (when (dex-if-eqz o) (java-return (java-sget "NULL")))
        (when (or
                (or (dex-if-nez (dex-instance-of o "~JSONArray;")) (dex-if-nez (dex-instance-of o :self)))
                (dex-if-nez (dex-invoke-virtual o "~Object;" "equals" "(~Object;)Z" (java-sget "NULL"))))
          (java-return o))
        (dex-try
          (progn
            (when (java-instance c "~Collection;" o)
              (java-return (java-new "~JSONArray;" "(~Collection;)V" c)))
            (when (dex-if-nez (dex-invoke-virtual (dex-invoke-virtual o "~Object;" "getClass" "()~Class;")
                                "~Class;" "isArray" "()Z"))
              (java-return (java-new "~JSONArray;" "(~Object;)V" o)))
            (when (java-instance m "~Map;" o) (java-return (java-new :self "(~Map;)V" m)))
            (when (or
                    (or
                      (or
                        (or
                          (or
                            (or
                              (or
                                (or
                                  (dex-if-nez (dex-instance-of o "~Boolean;"))
                                  (dex-if-nez (dex-instance-of o "~Byte;")))
                                (dex-if-nez (dex-instance-of o "Ljava/lang/Character;")))
                              (dex-if-nez (dex-instance-of o "~Double;")))
                            (dex-if-nez (dex-instance-of o "~Float;")))
                          (dex-if-nez (dex-instance-of o "~Integer;")))
                        (dex-if-nez (dex-instance-of o "~Long;")))
                      (dex-if-nez (dex-instance-of o "~Short;")))
                    (dex-if-nez (dex-instance-of o "~String;")))
              (java-return o))
            (when (and
                    (dex-if-nez (dex-invoke-virtual (dex-invoke-virtual o "~Object;" "getClass" "()~Class;")
                                  "~Class;" "getPackage" "()~Package;"))
                    (dex-if-nez (dex-invoke-virtual
                                  (dex-invoke-virtual
                                    (dex-invoke-virtual
                                      (dex-invoke-virtual o "~Object;" "getClass" "()~Class;") "~Class;"
                                      "getPackage" "()~Package;") "~Package;" "getName" "()~String;")
                                  "~String;" "startsWith" "(~String;)Z" (dex-const-string "java."))))
              (java-return (dex-invoke-virtual o "~Object;" "toString" "()~String;"))))
          (:catch ("~Exception;") ignored))
        (java-return 0))))
  (:method "<clinit>" "()V" () (:static :constructor) (java-sput "NULL" (java-new "~JSONObject$1;" "()V"))))
(java-class "~JSONObject$1;"
  (:super "~Object;" :source t)
  (:super-init "()V" () (:constructor))
  (:method "equals" "(~Object;)Z" (o) (:public) (java-return (b2i (or (dex-if-eq o this) (dex-if-eqz o)))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hashCode" "(~Object;)I" 0)))
  (:method "toString" "()~String;" () (:public) (java-return (dex-const-string "null"))))
(java-class "~JSONStringer;"
  (:super "~Object;" :access (:public) :source t)
  (:field "out" "~StringBuilder;" (:final))
  (:field "stack" "~List;" (:private :final))
  (:field "indent" "~String;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "out" (java-new "~StringBuilder;" "()V"))
    (java-set-field "stack" (java-new "~ArrayList;" "()V"))
    (java-set-field "indent" 0))
  (:method "<init>" "(I)V" (indent-spaces) (:constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "out" (java-new "~StringBuilder;" "()V"))
    (java-set-field "stack" (java-new "~ArrayList;" "()V"))
    (let ((chars (dex-new-array "[C" indent-spaces)))
      (dex-invoke-static "~Arrays;" "fill" "([CC)V" chars 32)
      (java-set-field "indent" (java-new "~String;" "([C)V" chars))))
  (:method "array" "()~JSONStringer;" () (:public)
    (java-return (java-self "open" this
                   (dex-sget-object "~JSONStringer$Scope;" "EMPTY_ARRAY" "~JSONStringer$Scope;")
                   (dex-const-string "["))))
  (:method "endArray" "()~JSONStringer;" () (:public)
    (java-return (java-self "close" this
                   (dex-sget-object "~JSONStringer$Scope;" "EMPTY_ARRAY" "~JSONStringer$Scope;")
                   (dex-sget-object "~JSONStringer$Scope;" "NONEMPTY_ARRAY" "~JSONStringer$Scope;")
                   (dex-const-string "]"))))
  (:method "object" "()~JSONStringer;" () (:public)
    (java-return (java-self "open" this
                   (dex-sget-object "~JSONStringer$Scope;" "EMPTY_OBJECT" "~JSONStringer$Scope;")
                   (dex-const-string "{"))))
  (:method "endObject" "()~JSONStringer;" () (:public)
    (java-return (java-self "close" this
                   (dex-sget-object "~JSONStringer$Scope;" "EMPTY_OBJECT" "~JSONStringer$Scope;")
                   (dex-sget-object "~JSONStringer$Scope;" "NONEMPTY_OBJECT" "~JSONStringer$Scope;")
                   (dex-const-string "}"))))
  (:method "open" "(~JSONStringer$Scope;~String;)~JSONStringer;" (empty open-bracket) ()
    (when (and
            (dex-if-nez (dex-invoke-interface (java-field "stack") "~List;" "isEmpty" "()Z"))
            (dex-if-gtz (dex-invoke-virtual (java-field "out") "~StringBuilder;" "length" "()I")))
      (dex-throw (java-new "~JSONException;" "(~String;)V"
                   (dex-const-string "Nesting problem: multiple top-level roots"))))
    (java-self "beforeValue" this)
    (dex-invoke-interface (java-field "stack") "~List;" "add" "(~Object;)Z" empty)
    (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~String;)~StringBuilder;" open-bracket)
    (java-return this))
  (:method "close" "(~JSONStringer$Scope;~JSONStringer$Scope;~String;)~JSONStringer;"
      (empty nonempty close-bracket) ()
    (let ((context (java-self "peek" this)))
      (when (and (dex-if-ne context nonempty) (dex-if-ne context empty))
        (dex-throw (java-new "~JSONException;" "(~String;)V" (dex-const-string "Nesting problem"))))
      (dex-check-cast "~JSONStringer$Scope;"
        (dex-invoke-interface (java-field "stack") "~List;" "remove" "(I)~Object;"
          (dex-sub-int (dex-invoke-interface (java-field "stack") "~List;" "size" "()I") 1)))
      (when (dex-if-eq context nonempty) (java-self "newline" this))
      (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~String;)~StringBuilder;"
        close-bracket)
      (java-return this)))
  (:method "peek" "()~JSONStringer$Scope;" () (:private)
    (when (dex-if-nez (dex-invoke-interface (java-field "stack") "~List;" "isEmpty" "()Z"))
      (dex-throw (java-new "~JSONException;" "(~String;)V" (dex-const-string "Nesting problem"))))
    (java-return (dex-check-cast "~JSONStringer$Scope;"
                   (dex-invoke-interface (java-field "stack") "~List;" "get" "(I)~Object;"
                     (dex-sub-int (dex-invoke-interface (java-field "stack") "~List;" "size" "()I") 1)))))
  (:method "replaceTop" "(~JSONStringer$Scope;)V" (top-of-stack) (:private)
    (dex-check-cast "~JSONStringer$Scope;"
      (dex-invoke-interface (java-field "stack") "~List;" "set" "(I~Object;)~Object;"
        (dex-sub-int (dex-invoke-interface (java-field "stack") "~List;" "size" "()I") 1) top-of-stack)))
  (:method "value" "(~Object;)~JSONStringer;" (value) (:public)
    :form
    (let ((a 0) (o 0) (n 0))
      (block method
        (when (dex-if-nez (dex-invoke-interface (java-field "stack") "~List;" "isEmpty" "()Z"))
          (dex-throw (java-new "~JSONException;" "(~String;)V" (dex-const-string "Nesting problem"))))
        (when (java-instance a "~JSONArray;" value)
          (progn (dex-invoke-virtual a "~JSONArray;" "writeTo" "(~JSONStringer;)V" this) (java-return this)))
        (when (java-instance o "~JSONObject;" value)
          (progn (dex-invoke-virtual o "~JSONObject;" "writeTo" "(~JSONStringer;)V" this) (java-return this)))
        (java-self "beforeValue" this)
        (if (or
              (or (dex-if-eqz value) (dex-if-nez (dex-instance-of value "~Boolean;")))
              (dex-if-eq value (dex-sget-object "~JSONObject;" "NULL" "~Object;")))
          (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~Object;)~StringBuilder;" value)
          (if (java-instance n "~Number;" value)
            (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~String;)~StringBuilder;"
              (dex-invoke-static "~JSONObject;" "numberToString" "(~Number;)~String;" n))
            (java-self "string" this (dex-invoke-virtual value "~Object;" "toString" "()~String;"))))
        (java-return this))))
  (:method "value" "(Z)~JSONStringer;" (value) (:public)
    (java-return (dex-invoke-virtual this :self "value" "(~Object;)~JSONStringer;"
                   (dex-invoke-static "~Boolean;" "valueOf" "(Z)~Boolean;" value))))
  (:method "value" "(D)~JSONStringer;" (value) (:public)
    (java-return (dex-invoke-virtual this :self "value" "(~Object;)~JSONStringer;"
                   (dex-invoke-static "~Double;" "valueOf" "(D)~Double;"
                     (dex-invoke-static "~JSON;" "checkDouble" "(D)D" value)))))
  (:method "value" "(J)~JSONStringer;" (value) (:public)
    (java-return (dex-invoke-virtual this :self "value" "(~Object;)~JSONStringer;"
                   (dex-invoke-static "~Long;" "valueOf" "(J)~Long;" value))))
  (:method "string" "(~String;)V" (value) (:private)
    (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(C)~StringBuilder;" 34)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual value "~String;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (let ((c (dex-invoke-virtual value "~String;" "charAt" "(I)C" i)))
          (block break-3
            (let ((%switch-4 c))
              (tagbody
                (dex-sparse-switch %switch-4 ((34) case-5) ((92) case-6) ((47) case-7) ((9) case-8)
                  ((8) case-9) ((10) case-10) ((13) case-11) ((12) case-12) (:default case-13))
                case-5
                case-6
                case-7
                (dex-invoke-virtual
                  (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(C)~StringBuilder;" 92)
                  "~StringBuilder;" "append" "(C)~StringBuilder;" c)
                (return-from break-3)
                case-8
                (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~String;)~StringBuilder;"
                  (dex-const-string "\\t"))
                (return-from break-3)
                case-9
                (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~String;)~StringBuilder;"
                  (dex-const-string "\\b"))
                (return-from break-3)
                case-10
                (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~String;)~StringBuilder;"
                  (dex-const-string "\\n"))
                (return-from break-3)
                case-11
                (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~String;)~StringBuilder;"
                  (dex-const-string "\\r"))
                (return-from break-3)
                case-12
                (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~String;)~StringBuilder;"
                  (dex-const-string "\\f"))
                (return-from break-3)
                case-13
                (if (dex-if-le c 31)
                  (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append"
                    "(~String;)~StringBuilder;"
                    (dex-invoke-static "~String;" "format" "(~String;[~Object;)~String;"
                      (dex-const-string "\\u%04x")
                      (java-array "[~Object;" (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" c))))
                  (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(C)~StringBuilder;" c))))))))
    (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(C)~StringBuilder;" 34))
  (:method "newline" "()V" () (:private)
    (when (dex-if-eqz (java-field "indent")) (java-return))
    (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(C)~StringBuilder;" 10)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-interface (java-field "stack") "~List;" "size" "()I"))
                  (setq i (dex-add-int i 1)))
        (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~String;)~StringBuilder;"
          (java-field "indent")))))
  (:method "key" "(~String;)~JSONStringer;" (name) (:public)
    (when (dex-if-eqz name)
      (dex-throw (java-new "~JSONException;" "(~String;)V" (dex-const-string "Names must be non-null"))))
    (java-self "beforeKey" this)
    (java-self "string" this name)
    (java-return this))
  (:method "beforeKey" "()V" () (:private)
    (let ((context (java-self "peek" this)))
      (if (dex-if-eq context (dex-sget-object "~JSONStringer$Scope;" "NONEMPTY_OBJECT" "~JSONStringer$Scope;"))
        (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(C)~StringBuilder;" 44)
        (when (dex-if-ne context (dex-sget-object "~JSONStringer$Scope;" "EMPTY_OBJECT" "~JSONStringer$Scope;"))
          (dex-throw (java-new "~JSONException;" "(~String;)V" (dex-const-string "Nesting problem")))))
      (java-self "newline" this)
      (java-self "replaceTop" this
        (dex-sget-object "~JSONStringer$Scope;" "DANGLING_KEY" "~JSONStringer$Scope;"))))
  (:method "beforeValue" "()V" () (:private)
    (when (dex-if-nez (dex-invoke-interface (java-field "stack") "~List;" "isEmpty" "()Z")) (java-return))
    (let ((context (java-self "peek" this)))
      (if (dex-if-eq context (dex-sget-object "~JSONStringer$Scope;" "EMPTY_ARRAY" "~JSONStringer$Scope;"))
        (progn
          (java-self "replaceTop" this
            (dex-sget-object "~JSONStringer$Scope;" "NONEMPTY_ARRAY" "~JSONStringer$Scope;"))
          (java-self "newline" this))
        (if (dex-if-eq context (dex-sget-object "~JSONStringer$Scope;" "NONEMPTY_ARRAY" "~JSONStringer$Scope;"))
          (progn
            (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(C)~StringBuilder;" 44)
            (java-self "newline" this))
          (if (dex-if-eq context (dex-sget-object "~JSONStringer$Scope;" "DANGLING_KEY" "~JSONStringer$Scope;"))
            (progn
              (dex-invoke-virtual (java-field "out") "~StringBuilder;" "append" "(~String;)~StringBuilder;"
                (if (dex-if-eqz (java-field "indent")) (dex-const-string ":") (dex-const-string ": ")))
              (java-self "replaceTop" this
                (dex-sget-object "~JSONStringer$Scope;" "NONEMPTY_OBJECT" "~JSONStringer$Scope;")))
            (when (dex-if-ne context (dex-sget-object "~JSONStringer$Scope;" "NULL" "~JSONStringer$Scope;"))
              (dex-throw (java-new "~JSONException;" "(~String;)V" (dex-const-string "Nesting problem")))))))))
  (:method "toString" "()~String;" () (:public)
    (java-return (if (dex-if-eqz (dex-invoke-virtual (java-field "out") "~StringBuilder;" "length" "()I"))
                   0
                   (dex-invoke-virtual (java-field "out") "~StringBuilder;" "toString" "()~String;")))))
(java-class "~JSONStringer$Scope;"
  (:super "~Enum;" :access (:static :final :enum) :source t :outer "~JSONStringer;")
  (:enums "EMPTY_ARRAY" "NONEMPTY_ARRAY" "EMPTY_OBJECT" "DANGLING_KEY" "NONEMPTY_OBJECT" "NULL")
  (:field "$VALUES" "[~JSONStringer$Scope;" (:private :static :final :synthetic))
  (:method "<init>" "(~String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "~Enum;" "<init>" "(~String;I)V"))
  (:enum-methods)
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "EMPTY_ARRAY"
      :self (java-new :self "(~String;I)V" (dex-const-string "EMPTY_ARRAY") 0))
    (dex-sput-object :self "NONEMPTY_ARRAY"
      :self (java-new :self "(~String;I)V" (dex-const-string "NONEMPTY_ARRAY") 1))
    (dex-sput-object :self "EMPTY_OBJECT"
      :self (java-new :self "(~String;I)V" (dex-const-string "EMPTY_OBJECT") 2))
    (dex-sput-object :self "DANGLING_KEY"
      :self (java-new :self "(~String;I)V" (dex-const-string "DANGLING_KEY") 3))
    (dex-sput-object :self "NONEMPTY_OBJECT"
      :self (java-new :self "(~String;I)V" (dex-const-string "NONEMPTY_OBJECT") 4))
    (dex-sput-object :self "NULL" :self (java-new :self "(~String;I)V" (dex-const-string "NULL") 5))
    (let ((%values (dex-new-array "[~JSONStringer$Scope;" 6)))
      (dex-aput-object %values 0 (dex-sget-object :self "EMPTY_ARRAY" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "NONEMPTY_ARRAY" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "EMPTY_OBJECT" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "DANGLING_KEY" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "NONEMPTY_OBJECT" :self))
      (dex-aput-object %values 5 (dex-sget-object :self "NULL" :self))
      (java-sput "$VALUES" %values))))
(java-class "~JSONTokener;"
  (:super "~Object;" :access (:public) :source t)
  (:field "in" "~String;" (:private :final))
  (:field "pos" "I" (:private))
  (:method "<init>" "(~String;)V" (in) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (and
            (dex-if-nez in)
            (dex-if-nez (dex-invoke-virtual in "~String;" "startsWith" "(~String;)Z"
                          (dex-const-string (dex-utf16 65279)))))
      (setq in (dex-invoke-virtual in "~String;" "substring" "(I)~String;" 1)))
    (java-set-field "in" in))
  (:method "nextValue" "()~Object;" () (:public)
    (let ((c (java-self "nextCleanInternal" this)))
      (block break-1
        (let ((%switch-2 c))
          (tagbody
            (dex-sparse-switch %switch-2 ((-1) case-3) ((123) case-4) ((91) case-5) ((39) case-6)
              ((34) case-7) (:default case-8))
            case-3
            (dex-throw (java-self "syntaxError" this (dex-const-string "End of input")))
            case-4
            (java-return (java-self "readObject" this))
            case-5
            (java-return (java-self "readArray" this))
            case-6
            case-7
            (java-return (java-self "nextString" this (dex-int-to-char c)))
            case-8
            (java-set-field "pos" (dex-sub-int (java-field "pos") 1))
            (java-return (java-self "readLiteral" this)))))))
  (:method "nextCleanInternal" "()I" () (:private)
    (java-loop ((dex-if-lt (java-field "pos") (dex-invoke-virtual (java-field "in") "~String;" "length" "()I")))
      (let ((c (dex-invoke-virtual (java-field "in") "~String;" "charAt" "(I)C"
                 (let* ((%old-3 (java-field "pos")) (%new-4 (dex-add-int %old-3 1)))
                   (java-set-field "pos" %new-4)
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
              (when (dex-if-eq (java-field "pos")
                      (dex-invoke-virtual (java-field "in") "~String;" "length" "()I"))
                (java-return c))
              (let ((peek (dex-invoke-virtual (java-field "in") "~String;" "charAt" "(I)C" (java-field "pos"))))
                (when (dex-if-eq peek 42)
                  (let ((end (dex-invoke-virtual (java-field "in") "~String;" "indexOf" "(~String;I)I"
                               (dex-const-string "*/") (dex-add-int (java-field "pos") 1))))
                    (when (dex-if-eq end -1)
                      (dex-throw (java-self "syntaxError" this (dex-const-string "Unterminated comment"))))
                    (java-set-field "pos" (dex-add-int end 2))
                    (return-from continue)))
                (when (dex-if-eq peek 47)
                  (progn
                    (java-set-field "pos" (dex-add-int (java-field "pos") 1))
                    (java-self "skipToEndOfLine" this)
                    (return-from continue)))
                (java-return c))
              case-13
              (java-self "skipToEndOfLine" this)
              (return-from continue)
              case-14
              (java-return c))))))
    (java-return -1))
  (:method "skipToEndOfLine" "()V" () (:private)
    (java-loop ((dex-if-lt (java-field "pos") (dex-invoke-virtual (java-field "in") "~String;" "length" "()I"))
                (let* ((%old-4 (java-field "pos")) (%new-5 (dex-add-int %old-4 1)))
                  (java-set-field "pos" %new-5)
                  %new-5))
      (let ((c (dex-invoke-virtual (java-field "in") "~String;" "charAt" "(I)C" (java-field "pos"))))
        (when (or (dex-if-eq c 13) (dex-if-eq c 10))
          (progn (java-set-field "pos" (dex-add-int (java-field "pos") 1)) (return-from break))))))
  (:method "nextString" "(C)~String;" (quote) (:public)
    (let ((b 0))
      (let ((start (java-field "pos")))
        (java-loop ((dex-if-lt (java-field "pos")
                      (dex-invoke-virtual (java-field "in") "~String;" "length" "()I")))
          (let ((c (dex-invoke-virtual (java-field "in") "~String;" "charAt" "(I)C"
                     (let* ((%old-3 (java-field "pos")) (%new-4 (dex-add-int %old-3 1)))
                       (java-set-field "pos" %new-4)
                       %old-3))))
            (when (dex-if-eq c quote)
              (progn
                (when (dex-if-eqz b)
                  (java-return (dex-invoke-virtual (java-field "in") "~String;" "substring" "(II)~String;"
                                 start (dex-sub-int (java-field "pos") 1))))
                (dex-invoke-virtual b "~StringBuilder;" "append" "(~CharSequence;II)~StringBuilder;"
                  (java-field "in") start (dex-sub-int (java-field "pos") 1))
                (java-return (dex-invoke-virtual b "~StringBuilder;" "toString" "()~String;"))))
            (when (dex-if-eq c 92)
              (progn
                (when (dex-if-eq (java-field "pos")
                        (dex-invoke-virtual (java-field "in") "~String;" "length" "()I"))
                  (dex-throw (java-self "syntaxError" this (dex-const-string "Unterminated escape sequence"))))
                (when (dex-if-eqz b) (setq b (java-new "~StringBuilder;" "()V")))
                (dex-invoke-virtual b "~StringBuilder;" "append" "(~CharSequence;II)~StringBuilder;"
                  (java-field "in") start (dex-sub-int (java-field "pos") 1))
                (dex-invoke-virtual b "~StringBuilder;" "append" "(C)~StringBuilder;"
                  (java-self "readEscape" this))
                (setq start (java-field "pos"))))))
        (dex-throw (java-self "syntaxError" this (dex-const-string "Unterminated string"))))))
  (:method "readEscape" "()C" () (:private)
    (let ((e (dex-invoke-virtual (java-field "in") "~String;" "charAt" "(I)C"
               (let* ((%old-1 (java-field "pos")) (%new-2 (dex-add-int %old-1 1)))
                 (java-set-field "pos" %new-2)
                 %old-1))))
      (block break-3
        (let ((%switch-4 e))
          (tagbody
            (dex-sparse-switch %switch-4 ((117) case-5) ((116) case-6) ((98) case-7) ((110) case-8)
              ((114) case-9) ((102) case-10) (:default case-11))
            case-5
            (when (dex-if-gt (dex-add-int (java-field "pos") 4)
                    (dex-invoke-virtual (java-field "in") "~String;" "length" "()I"))
              (dex-throw (java-self "syntaxError" this (dex-const-string "Unterminated escape sequence"))))
            (let ((hex (dex-invoke-virtual (java-field "in") "~String;" "substring" "(II)~String;"
                         (java-field "pos") (dex-add-int (java-field "pos") 4))))
              (java-set-field "pos" (dex-add-int (java-field "pos") 4))
              (dex-try
                (java-return (dex-int-to-char (dex-invoke-static "~Integer;" "parseInt" "(~String;I)I" hex 16)))
                (:catch ("~NumberFormatException;") x
                  (dex-throw (java-self "syntaxError" this
                               (java-string "Invalid escape sequence: " ("~String;" hex)))))))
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
  (:method "readLiteral" "()~Object;" () (:private)
    (let ((literal (java-self "nextToInternal" this
                     (dex-const-string (dex-utf16 123 125 91 93 47 92 58 44 61 59 35 32 9 12)))))
      (when (dex-if-nez (dex-invoke-virtual literal "~String;" "isEmpty" "()Z"))
        (dex-throw (java-self "syntaxError" this (dex-const-string "Expected literal value"))))
      (when (dex-if-nez (dex-invoke-virtual (dex-const-string "null") "~String;" "equalsIgnoreCase"
                          "(~String;)Z" literal))
        (java-return (dex-sget-object "~JSONObject;" "NULL" "~Object;")))
      (when (dex-if-nez (dex-invoke-virtual (dex-const-string "true") "~String;" "equalsIgnoreCase"
                          "(~String;)Z" literal))
        (java-return (dex-sget-object "~Boolean;" "TRUE" "~Boolean;")))
      (when (dex-if-nez (dex-invoke-virtual (dex-const-string "false") "~String;" "equalsIgnoreCase"
                          "(~String;)Z" literal))
        (java-return (dex-sget-object "~Boolean;" "FALSE" "~Boolean;")))
      (when (dex-if-eq (dex-invoke-virtual literal "~String;" "indexOf" "(I)I" 46) -1)
        (let ((base 10))
          (let ((number literal))
            (if (or
                  (dex-if-nez (dex-invoke-virtual number "~String;" "startsWith" "(~String;)Z"
                                (dex-const-string "0x")))
                  (dex-if-nez (dex-invoke-virtual number "~String;" "startsWith" "(~String;)Z"
                                (dex-const-string "0X"))))
              (progn
                (setq number (dex-invoke-virtual number "~String;" "substring" "(I)~String;" 2))
                (setq base 16))
              (when (and
                      (dex-if-nez (dex-invoke-virtual number "~String;" "startsWith" "(~String;)Z"
                                    (dex-const-string "0")))
                      (dex-if-gt (dex-invoke-virtual number "~String;" "length" "()I") 1))
                (progn
                  (setq number (dex-invoke-virtual number "~String;" "substring" "(I)~String;" 1))
                  (setq base 8))))
            (dex-try
              (let ((v (dex-invoke-static "~Long;" "parseLong" "(~String;I)J" number base)))
                (java-return (if (and
                                   (dex-if-lez (dex-cmp-long v (dex-int-to-long (dex-sget "~Integer;"
                                                                                  "MAX_VALUE" "I"))))
                                   (dex-if-gez (dex-cmp-long v (dex-int-to-long (dex-sget "~Integer;"
                                                                                  "MIN_VALUE" "I")))))
                               (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" (dex-long-to-int v))
                               (dex-invoke-static "~Long;" "valueOf" "(J)~Long;" v))))
              (:catch ("~NumberFormatException;") ignored)))))
      (dex-try
        (java-return (dex-invoke-static "~Double;" "valueOf" "(~String;)~Double;" literal))
        (:catch ("~NumberFormatException;") ignored-2))
      (java-return literal)))
  (:method "nextToInternal" "(~String;)~String;" (excluded) (:private)
    (let ((start (java-field "pos")))
      (java-loop ((dex-if-lt (java-field "pos")
                    (dex-invoke-virtual (java-field "in") "~String;" "length" "()I"))
                  (let* ((%old-3 (java-field "pos")) (%new-4 (dex-add-int %old-3 1)))
                    (java-set-field "pos" %new-4)
                    %new-4))
        (let ((c (dex-invoke-virtual (java-field "in") "~String;" "charAt" "(I)C" (java-field "pos"))))
          (when (or
                  (or (dex-if-eq c 13) (dex-if-eq c 10))
                  (dex-if-ne (dex-invoke-virtual excluded "~String;" "indexOf" "(I)I" c) -1))
            (java-return (dex-invoke-virtual (java-field "in") "~String;" "substring" "(II)~String;" start
                           (java-field "pos"))))))
      (java-return (dex-invoke-virtual (java-field "in") "~String;" "substring" "(I)~String;" start))))
  (:method "readObject" "()~JSONObject;" () (:private)
    (let ((result (java-new "~JSONObject;" "()V")))
      (let ((first (java-self "nextCleanInternal" this)))
        (when (dex-if-eq first 125) (java-return result))
        (when (dex-if-ne first -1) (java-set-field "pos" (dex-sub-int (java-field "pos") 1)))
        (java-loop (t)
          (let ((name (java-self "nextValue" this)))
            (when (not (dex-if-nez (dex-instance-of name "~String;")))
              (progn
                (when (dex-if-eqz name)
                  (dex-throw (java-self "syntaxError" this (dex-const-string "Names cannot be null"))))
                (dex-throw (java-self "syntaxError" this
                             (java-string "Names must be strings, but " ("~Object;" name) " is of type "
                               ("~String;" (dex-invoke-virtual
                                             (dex-invoke-virtual name "~Object;" "getClass" "()~Class;")
                                             "~Class;" "getName" "()~String;")))))))
            (let ((separator (java-self "nextCleanInternal" this)))
              (when (and (dex-if-ne separator 58) (dex-if-ne separator 61))
                (dex-throw (java-self "syntaxError" this (java-string "Expected ':' after " ("~Object;" name)))))
              (when (and
                      (dex-if-lt (java-field "pos")
                        (dex-invoke-virtual (java-field "in") "~String;" "length" "()I"))
                      (dex-if-eq
                        (dex-invoke-virtual (java-field "in") "~String;" "charAt" "(I)C" (java-field "pos"))
                        62))
                (java-set-field "pos" (dex-add-int (java-field "pos") 1)))
              (dex-invoke-virtual result "~JSONObject;" "put" "(~String;~Object;)~JSONObject;"
                (dex-check-cast "~String;" name) (java-self "nextValue" this))
              (block break-5
                (let ((%switch-6 (java-self "nextCleanInternal" this)))
                  (tagbody
                    (dex-sparse-switch %switch-6 ((125) case-7) ((59) case-8) ((44) case-9) (:default case-10))
                    case-7
                    (java-return result)
                    case-8
                    case-9
                    (return-from continue)
                    case-10
                    (dex-throw (java-self "syntaxError" this (dex-const-string "Unterminated object"))))))))))))
  (:method "readArray" "()~JSONArray;" () (:private)
    (let ((result (java-new "~JSONArray;" "()V")))
      (let ((has-trailing-separator 0))
        (java-loop (t)
          (block break-3
            (let ((%switch-4 (java-self "nextCleanInternal" this)))
              (tagbody
                (dex-sparse-switch %switch-4 ((-1) case-5) ((93) case-6) ((44) case-7) ((59) case-8)
                  (:default case-9))
                case-5
                (dex-throw (java-self "syntaxError" this (dex-const-string "Unterminated array")))
                case-6
                (when (dex-if-nez has-trailing-separator)
                  (dex-invoke-virtual result "~JSONArray;" "put" "(~Object;)~JSONArray;" 0))
                (java-return result)
                case-7
                case-8
                (dex-invoke-virtual result "~JSONArray;" "put" "(~Object;)~JSONArray;" 0)
                (setq has-trailing-separator 1)
                (return-from continue)
                case-9
                (java-set-field "pos" (dex-sub-int (java-field "pos") 1)))))
          (dex-invoke-virtual result "~JSONArray;" "put" "(~Object;)~JSONArray;" (java-self "nextValue" this))
          (block break-11
            (let ((%switch-12 (java-self "nextCleanInternal" this)))
              (tagbody
                (dex-sparse-switch %switch-12 ((93) case-13) ((44) case-14) ((59) case-15) (:default case-16))
                case-13
                (java-return result)
                case-14
                case-15
                (setq has-trailing-separator 1)
                (return-from continue)
                case-16
                (dex-throw (java-self "syntaxError" this (dex-const-string "Unterminated array"))))))))))
  (:method "syntaxError" "(~String;)~JSONException;" (message) (:public)
    (java-return (java-new "~JSONException;" "(~String;)V"
                   (java-string ("~String;" message) ("~Object;" this)))))
  (:method "toString" "()~String;" () (:public)
    (java-return (java-string " at character " ("I" (java-field "pos")) " of " ("~String;" (java-field "in")))))
  (:method "more" "()Z" () (:public)
    (java-return (b2i (dex-if-lt (java-field "pos")
                        (dex-invoke-virtual (java-field "in") "~String;" "length" "()I")))))
  (:method "next" "()C" () (:public)
    (java-return (if (dex-if-lt (java-field "pos")
                       (dex-invoke-virtual (java-field "in") "~String;" "length" "()I"))
                   (dex-invoke-virtual (java-field "in") "~String;" "charAt" "(I)C"
                     (let* ((%old-1 (java-field "pos")) (%new-2 (dex-add-int %old-1 1)))
                       (java-set-field "pos" %new-2)
                       %old-1))
                   0)))
  (:method "next" "(C)C" (c) (:public)
    (let ((result (dex-invoke-virtual this :self "next" "()C")))
      (when (dex-if-ne result c)
        (dex-throw (java-self "syntaxError" this (java-string "Expected " ("C" c) " but was " ("C" result)))))
      (java-return result)))
  (:method "nextClean" "()C" () (:public)
    (let ((c (java-self "nextCleanInternal" this))) (java-return (if (dex-if-eq c -1) 0 (dex-int-to-char c)))))
  (:method "next" "(I)~String;" (length) (:public)
    (when (dex-if-gt (dex-add-int (java-field "pos") length)
            (dex-invoke-virtual (java-field "in") "~String;" "length" "()I"))
      (dex-throw (java-self "syntaxError" this (java-string ("I" length) " is out of bounds"))))
    (let ((result (dex-invoke-virtual (java-field "in") "~String;" "substring" "(II)~String;"
                    (java-field "pos") (dex-add-int (java-field "pos") length))))
      (java-set-field "pos" (dex-add-int (java-field "pos") length))
      (java-return result)))
  (:method "nextTo" "(~String;)~String;" (excluded) (:public)
    (java-return (dex-invoke-virtual (java-self "nextToInternal" this excluded) "~String;" "trim" "()~String;")))
  (:method "nextTo" "(C)~String;" (excluded) (:public)
    (java-return (dex-invoke-virtual
                   (java-self "nextToInternal" this
                     (dex-invoke-static "~String;" "valueOf" "(C)~String;" excluded)) "~String;" "trim"
                   "()~String;")))
  (:method "skipPast" "(~String;)V" (thru) (:public)
    (let ((i (dex-invoke-virtual (java-field "in") "~String;" "indexOf" "(~String;I)I" thru (java-field "pos"))))
      (java-set-field "pos" (if (dex-if-eq i -1)
                              (dex-invoke-virtual (java-field "in") "~String;" "length" "()I")
                              (dex-add-int i (dex-invoke-virtual thru "~String;" "length" "()I"))))))
  (:method "skipTo" "(C)C" (to) (:public)
    (let ((i (dex-invoke-virtual (java-field "in") "~String;" "indexOf" "(II)I" to (java-field "pos"))))
      (when (dex-if-eq i -1) (java-return 0))
      (java-set-field "pos" i)
      (java-return to)))
  (:method "back" "()V" () (:public)
    (when (dex-if-eq
            (let* ((%old-1 (java-field "pos")) (%new-2 (dex-sub-int %old-1 1)))
              (java-set-field "pos" %new-2)
              %new-2) -1)
      (java-set-field "pos" 0)))
  (:method "dehexchar" "(C)I" (hex) (:public :static)
    (when (and (dex-if-ge hex 48) (dex-if-le hex 57)) (java-return (dex-sub-int hex 48)))
    (when (and (dex-if-ge hex 65) (dex-if-le hex 70)) (java-return (dex-add-int (dex-sub-int hex 65) 10)))
    (when (and (dex-if-ge hex 97) (dex-if-le hex 102)) (java-return (dex-add-int (dex-sub-int hex 97) 10)))
    (java-return -1)))
