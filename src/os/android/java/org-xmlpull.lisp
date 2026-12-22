;;;; org-xmlpull.lisp - Java classes of org-xmlpull, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Lorg/xmlpull/v1/XmlPullParser;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/xmlpull/v1/XmlPullParser.java")
  (:field "NO_NAMESPACE" "Ljava/lang/String;" (:public :static :final) (dex-const-string ""))
  (:field "START_DOCUMENT" "I" (:public :static :final) 0)
  (:field "END_DOCUMENT" "I" (:public :static :final) 1)
  (:field "START_TAG" "I" (:public :static :final) 2)
  (:field "END_TAG" "I" (:public :static :final) 3)
  (:field "TEXT" "I" (:public :static :final) 4)
  (:field "CDSECT" "I" (:public :static :final) 5)
  (:field "ENTITY_REF" "I" (:public :static :final) 6)
  (:field "IGNORABLE_WHITESPACE" "I" (:public :static :final) 7)
  (:field "PROCESSING_INSTRUCTION" "I" (:public :static :final) 8)
  (:field "COMMENT" "I" (:public :static :final) 9)
  (:field "DOCDECL" "I" (:public :static :final) 10)
  (:field "TYPES" "[Ljava/lang/String;" (:public :static :final))
  (:field "FEATURE_PROCESS_NAMESPACES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http://xmlpull.org/v1/doc/features.html#process-namespaces"))
  (:field "FEATURE_REPORT_NAMESPACE_ATTRIBUTES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http://xmlpull.org/v1/doc/features.html#report-namespace-prefixes"))
  (:field "FEATURE_PROCESS_DOCDECL" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http://xmlpull.org/v1/doc/features.html#process-docdecl"))
  (:field "FEATURE_VALIDATION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http://xmlpull.org/v1/doc/features.html#validation"))
  (:method "setFeature" "(Ljava/lang/String;Z)V" (name state) (:public :abstract))
  (:method "getFeature" "(Ljava/lang/String;)Z" (name) (:public :abstract))
  (:method "setProperty" "(Ljava/lang/String;Ljava/lang/Object;)V" (name value) (:public :abstract))
  (:method "getProperty" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public :abstract))
  (:method "setInput" "(Ljava/io/Reader;)V" (in) (:public :abstract))
  (:method "setInput" "(Ljava/io/InputStream;Ljava/lang/String;)V" (input-stream input-encoding)
      (:public :abstract))
  (:method "getInputEncoding" "()Ljava/lang/String;" () (:public :abstract))
  (:method "defineEntityReplacementText" "(Ljava/lang/String;Ljava/lang/String;)V"
      (entity-name replacement-text) (:public :abstract))
  (:method "getNamespaceCount" "(I)I" (depth) (:public :abstract))
  (:method "getNamespacePrefix" "(I)Ljava/lang/String;" (pos) (:public :abstract))
  (:method "getNamespaceUri" "(I)Ljava/lang/String;" (pos) (:public :abstract))
  (:method "getNamespace" "(Ljava/lang/String;)Ljava/lang/String;" (prefix) (:public :abstract))
  (:method "getDepth" "()I" () (:public :abstract))
  (:method "getPositionDescription" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getLineNumber" "()I" () (:public :abstract))
  (:method "getColumnNumber" "()I" () (:public :abstract))
  (:method "isWhitespace" "()Z" () (:public :abstract))
  (:method "getText" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getTextCharacters" "([I)[C" (holder-for-start-and-length) (:public :abstract))
  (:method "getNamespace" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getName" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getPrefix" "()Ljava/lang/String;" () (:public :abstract))
  (:method "isEmptyElementTag" "()Z" () (:public :abstract))
  (:method "getAttributeCount" "()I" () (:public :abstract))
  (:method "getAttributeNamespace" "(I)Ljava/lang/String;" (index) (:public :abstract))
  (:method "getAttributeName" "(I)Ljava/lang/String;" (index) (:public :abstract))
  (:method "getAttributePrefix" "(I)Ljava/lang/String;" (index) (:public :abstract))
  (:method "getAttributeType" "(I)Ljava/lang/String;" (index) (:public :abstract))
  (:method "isAttributeDefault" "(I)Z" (index) (:public :abstract))
  (:method "getAttributeValue" "(I)Ljava/lang/String;" (index) (:public :abstract))
  (:method "getAttributeValue" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (namespace name)
      (:public :abstract))
  (:method "getEventType" "()I" () (:public :abstract))
  (:method "next" "()I" () (:public :abstract))
  (:method "nextToken" "()I" () (:public :abstract))
  (:method "require" "(ILjava/lang/String;Ljava/lang/String;)V" (type namespace name) (:public :abstract))
  (:method "nextText" "()Ljava/lang/String;" () (:public :abstract))
  (:method "nextTag" "()I" () (:public :abstract))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "TYPES" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "START_DOCUMENT") (dex-const-string "END_DOCUMENT")
        (dex-const-string "START_TAG") (dex-const-string "END_TAG") (dex-const-string "TEXT")
        (dex-const-string "CDSECT") (dex-const-string "ENTITY_REF") (dex-const-string "IGNORABLE_WHITESPACE")
        (dex-const-string "PROCESSING_INSTRUCTION") (dex-const-string "COMMENT") (dex-const-string "DOCDECL")))))
(java-class "Lorg/xmlpull/v1/XmlPullParserException;"
  (:super "Ljava/lang/Exception;" :access (:public) :source "org/xmlpull/v1/XmlPullParserException.java")
  (:field "detail" "Ljava/lang/Throwable;" (:protected))
  (:field "row" "I" (:protected))
  (:field "column" "I" (:protected))
  (:method "<init>" "(Ljava/lang/String;)V" (s) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;)V" s)
    (java-set-field "row" "I" -1)
    (java-set-field "column" "I" -1))
  (:method "<init>" "(Ljava/lang/String;Lorg/xmlpull/v1/XmlPullParser;Ljava/lang/Throwable;)V"
      (msg parser chain) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
      (java-string
        ("Ljava/lang/String;" (if (dex-if-eqz msg)
                                (dex-const-string "")
                                (java-string ("Ljava/lang/String;" msg) " ")))
        ("Ljava/lang/String;" (if (dex-if-eqz parser)
                                (dex-const-string "")
                                (java-string "(position:"
                                  ("Ljava/lang/String;" (dex-invoke-interface parser
                                                          "Lorg/xmlpull/v1/XmlPullParser;"
                                                          "getPositionDescription" "()Ljava/lang/String;"))
                                  ") ")))
        ("Ljava/lang/String;" (if (dex-if-eqz chain)
                                (dex-const-string "")
                                (java-string "caused by: " ("Ljava/lang/Object;" chain))))) chain)
    (java-set-field "row" "I" -1)
    (java-set-field "column" "I" -1)
    (when (dex-if-nez parser)
      (progn
        (java-set-field "row" "I"
          (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;" "getLineNumber" "()I"))
        (java-set-field "column" "I"
          (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;" "getColumnNumber" "()I"))))
    (java-set-field "detail" "Ljava/lang/Throwable;" chain))
  (:method "getDetail" "()Ljava/lang/Throwable;" () (:public)
    (java-return (java-field "detail" "Ljava/lang/Throwable;")))
  (:method "getLineNumber" "()I" () (:public) (java-return (java-field "row" "I")))
  (:method "getColumnNumber" "()I" () (:public) (java-return (java-field "column" "I"))))
(java-class "Lorg/xmlpull/v1/XmlPullParserFactory;"
  (:super "Ljava/lang/Object;" :access (:public) :source "org/xmlpull/v1/XmlPullParserFactory.java")
  (:field "PROPERTY_NAME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "org.xmlpull.v1.XmlPullParserFactory"))
  (:field "features" "Ljava/util/Map;" (:protected :final))
  (:method "<init>" "()V" () (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "features" "Ljava/util/Map;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "newInstance" "()Lorg/xmlpull/v1/XmlPullParserFactory;" () (:public :static)
    (java-return (java-new :self "()V")))
  (:method "newInstance" "(Ljava/lang/String;Ljava/lang/Class;)Lorg/xmlpull/v1/XmlPullParserFactory;"
      (class-names context) (:public :static)
    (java-return (dex-invoke-static :self "newInstance" "()Lorg/xmlpull/v1/XmlPullParserFactory;")))
  (:method "setFeature" "(Ljava/lang/String;Z)V" (name state) (:public)
    (dex-check-cast "Ljava/lang/Boolean;"
      (dex-invoke-interface (java-field "features" "Ljava/util/Map;") "Ljava/util/Map;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
        (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" state))))
  (:method "getFeature" "(Ljava/lang/String;)Z" (name) (:public)
    (let ((value (dex-check-cast "Ljava/lang/Boolean;"
                   (dex-invoke-interface (java-field "features" "Ljava/util/Map;") "Ljava/util/Map;" "get"
                     "(Ljava/lang/Object;)Ljava/lang/Object;" name))))
      (java-return (b2i (and (dex-if-nez value) (dex-if-nez value))))))
  (:method "setNamespaceAware" "(Z)V" (awareness) (:public)
    (dex-check-cast "Ljava/lang/Boolean;"
      (dex-invoke-interface (java-field "features" "Ljava/util/Map;") "Ljava/util/Map;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "FEATURE_PROCESS_NAMESPACES" "Ljava/lang/String;")
        (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" awareness))))
  (:method "isNamespaceAware" "()Z" () (:public)
    (java-return (dex-invoke-virtual this :self "getFeature" "(Ljava/lang/String;)Z"
                   (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "FEATURE_PROCESS_NAMESPACES"
                     "Ljava/lang/String;"))))
  (:method "setValidating" "(Z)V" (validating) (:public)
    (dex-check-cast "Ljava/lang/Boolean;"
      (dex-invoke-interface (java-field "features" "Ljava/util/Map;") "Ljava/util/Map;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "FEATURE_VALIDATION" "Ljava/lang/String;")
        (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" validating))))
  (:method "isValidating" "()Z" () (:public)
    (java-return (dex-invoke-virtual this :self "getFeature" "(Ljava/lang/String;)Z"
                   (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "FEATURE_VALIDATION" "Ljava/lang/String;"))))
  (:method "newPullParser" "()Lorg/xmlpull/v1/XmlPullParser;" () (:public)
    (let ((parser (dex-invoke-static "Landroid/util/Xml;" "newPullParser" "()Lorg/xmlpull/v1/XmlPullParser;")))
      (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;" "setFeature" "(Ljava/lang/String;Z)V"
        (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "FEATURE_PROCESS_NAMESPACES" "Ljava/lang/String;")
        (dex-invoke-virtual this :self "isNamespaceAware" "()Z"))
      (java-for-each (e "Ljava/util/Set;"
                       (dex-invoke-interface (java-field "features" "Ljava/util/Map;") "Ljava/util/Map;"
                         "entrySet" "()Ljava/util/Set;") :as "Ljava/util/Map$Entry;")
        (when (and
                (dex-if-nez (dex-check-cast "Ljava/lang/Boolean;"
                              (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue"
                                "()Ljava/lang/Object;")))
                (not (dex-if-nez (dex-invoke-virtual
                                   (dex-check-cast "Ljava/lang/String;"
                                     (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey"
                                       "()Ljava/lang/Object;")) "Ljava/lang/String;" "equals"
                                   "(Ljava/lang/Object;)Z"
                                   (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;"
                                     "FEATURE_PROCESS_NAMESPACES" "Ljava/lang/String;")))))
          (dex-invoke-interface parser "Lorg/xmlpull/v1/XmlPullParser;" "setFeature" "(Ljava/lang/String;Z)V"
            (dex-check-cast "Ljava/lang/String;"
              (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;")) 1)))
      (java-return parser)))
  (:method "newSerializer" "()Lorg/xmlpull/v1/XmlSerializer;" () (:public)
    (java-return (dex-invoke-static "Landroid/util/Xml;" "newSerializer" "()Lorg/xmlpull/v1/XmlSerializer;"))))
(java-class "Lorg/xmlpull/v1/XmlSerializer;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/xmlpull/v1/XmlSerializer.java")
  (:method "setFeature" "(Ljava/lang/String;Z)V" (name state) (:public :abstract))
  (:method "getFeature" "(Ljava/lang/String;)Z" (name) (:public :abstract))
  (:method "setProperty" "(Ljava/lang/String;Ljava/lang/Object;)V" (name value) (:public :abstract))
  (:method "getProperty" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public :abstract))
  (:method "setOutput" "(Ljava/io/OutputStream;Ljava/lang/String;)V" (os encoding) (:public :abstract))
  (:method "setOutput" "(Ljava/io/Writer;)V" (writer) (:public :abstract))
  (:method "startDocument" "(Ljava/lang/String;Ljava/lang/Boolean;)V" (encoding standalone)
      (:public :abstract))
  (:method "endDocument" "()V" () (:public :abstract))
  (:method "setPrefix" "(Ljava/lang/String;Ljava/lang/String;)V" (prefix namespace) (:public :abstract))
  (:method "getPrefix" "(Ljava/lang/String;Z)Ljava/lang/String;" (namespace generate-prefix)
      (:public :abstract))
  (:method "getDepth" "()I" () (:public :abstract))
  (:method "getNamespace" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getName" "()Ljava/lang/String;" () (:public :abstract))
  (:method "startTag" "(Ljava/lang/String;Ljava/lang/String;)Lorg/xmlpull/v1/XmlSerializer;" (namespace name)
      (:public :abstract))
  (:method "attribute"
      "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/xmlpull/v1/XmlSerializer;"
      (namespace name value) (:public :abstract))
  (:method "endTag" "(Ljava/lang/String;Ljava/lang/String;)Lorg/xmlpull/v1/XmlSerializer;" (namespace name)
      (:public :abstract))
  (:method "text" "(Ljava/lang/String;)Lorg/xmlpull/v1/XmlSerializer;" (text) (:public :abstract))
  (:method "text" "([CII)Lorg/xmlpull/v1/XmlSerializer;" (buf start len) (:public :abstract))
  (:method "cdsect" "(Ljava/lang/String;)V" (text) (:public :abstract))
  (:method "entityRef" "(Ljava/lang/String;)V" (text) (:public :abstract))
  (:method "processingInstruction" "(Ljava/lang/String;)V" (text) (:public :abstract))
  (:method "comment" "(Ljava/lang/String;)V" (text) (:public :abstract))
  (:method "docdecl" "(Ljava/lang/String;)V" (text) (:public :abstract))
  (:method "ignorableWhitespace" "(Ljava/lang/String;)V" (text) (:public :abstract))
  (:method "flush" "()V" () (:public :abstract)))
