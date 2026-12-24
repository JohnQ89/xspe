;;;; org-chromium.lisp - Java classes of org-chromium, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("android/webkit/" "WebSettings")
  ("java/lang/" "Boolean" "Byte" "Character" "Class" "Double" "Float" "Integer" "Long" "Object" "Short"
    "String" "System")
  ("java/lang/reflect/" "Array" "InvocationHandler" "Method")
  ("java/util/" "List" "Map" "Set")
  ("org/chromium/support_lib_glue/" "SupportLibReflectionUtil" "SupportLibReflectionUtil$Converter"
    "SupportLibReflectionUtil$Factory" "SupportLibReflectionUtil$Inert" "SupportLibReflectionUtil$Settings"))
(java-class "~SupportLibReflectionUtil;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "FEATURES" "[~String;" (:private :static :final))
  (:super-init "()V" () (:private :constructor))
  (:method "createWebViewProviderFactory" "()~InvocationHandler;" () (:public :static)
    (java-return (java-new "~SupportLibReflectionUtil$Factory;" "()V")))
  (:method "empty" "(~Class;)~Object;" (type) (:static)
    (when (dex-if-eq type (dex-const-class "V")) (java-return 0))
    (when (dex-if-eq type (dex-const-class "Z"))
      (java-return (dex-invoke-static "~Boolean;" "valueOf" "(Z)~Boolean;" 0)))
    (when (dex-if-eq type (dex-const-class "I"))
      (java-return (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" 0)))
    (when (dex-if-eq type (dex-const-class "J"))
      (java-return (dex-invoke-static "~Long;" "valueOf" "(J)~Long;" 0)))
    (when (dex-if-eq type (dex-const-class "F"))
      (java-return (dex-invoke-static "~Float;" "valueOf" "(F)~Float;" (dex-const-float #x0))))
    (when (dex-if-eq type (dex-const-class "D"))
      (java-return (dex-invoke-static "~Double;" "valueOf" "(D)~Double;" (dex-const-double #x0))))
    (when (dex-if-eq type (dex-const-class "S"))
      (java-return (dex-invoke-static "~Short;" "valueOf" "(S)~Short;" (dex-int-to-short 0))))
    (when (dex-if-eq type (dex-const-class "B"))
      (java-return (dex-invoke-static "~Byte;" "valueOf" "(B)~Byte;" (dex-int-to-byte 0))))
    (when (dex-if-eq type (dex-const-class "C"))
      (java-return (dex-invoke-static "~Character;" "valueOf" "(C)~Character;" 0)))
    (when (dex-if-nez (dex-invoke-virtual type "~Class;" "isArray" "()Z"))
      (java-return (dex-invoke-static "~Array;" "newInstance" "(~Class;I)~Object;"
                     (dex-invoke-virtual type "~Class;" "getComponentType" "()~Class;") 0)))
    (when (dex-if-eq type (dex-const-class "~Set;")) (java-return (dex-invoke-static "~Set;" "of" "()~Set;")))
    (when (or
            (dex-if-eq type (dex-const-class "~List;"))
            (dex-if-eq type (dex-const-class "Ljava/util/Collection;")))
      (java-return (dex-invoke-static "~List;" "of" "()~List;")))
    (when (dex-if-eq type (dex-const-class "~Map;")) (java-return (dex-invoke-static "~Map;" "of" "()~Map;")))
    (when (dex-if-eq type (dex-const-class "~InvocationHandler;"))
      (java-return (java-new "~SupportLibReflectionUtil$Inert;" "()V")))
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "FEATURES" (java-array "[~String;" (dex-const-string "ALGORITHMIC_DARKENING")))))
(java-class "~SupportLibReflectionUtil$Inert;"
  (:super "~Object;" :interfaces ("~InvocationHandler;") :access (:static) :source t
    :outer "~SupportLibReflectionUtil;")
  (:super-init "()V" () (:constructor))
  (:method "invoke" "(~Object;~Method;[~Object;)~Object;" (proxy method args) (:public)
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual method "~Method;" "getName" "()~String;")))
        (tagbody
          (dex-string-switch %switch-2 (("equals") case-3) (("hashCode") case-4) (("toString") case-5)
            (:default case-6))
          case-3
          (java-return (dex-invoke-static "~Boolean;" "valueOf" "(Z)~Boolean;"
                         (b2i (and
                                (and (dex-if-nez args) (dex-if-eq (dex-array-length args) 1))
                                (dex-if-eq proxy (dex-aget-object args 0))))))
          case-4
          (java-return (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;"
                         (dex-invoke-static "~System;" "identityHashCode" "(~Object;)I" proxy)))
          case-5
          (java-return (dex-invoke-virtual (dex-invoke-virtual this :self "getClass" "()~Class;") "~Class;"
                         "getSimpleName" "()~String;"))
          case-6
          (java-return (dex-invoke-static "~SupportLibReflectionUtil;" "empty" "(~Class;)~Object;"
                         (dex-invoke-virtual method "~Method;" "getReturnType" "()~Class;"))))))))
(java-class "~SupportLibReflectionUtil$Factory;"
  (:super "~SupportLibReflectionUtil$Inert;" :access (:static :final) :source t
    :outer "~SupportLibReflectionUtil;")
  (:super-init "()V" () (:constructor))
  (:method "invoke" "(~Object;~Method;[~Object;)~Object;" (proxy method args) (:public)
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual method "~Method;" "getName" "()~String;")))
        (tagbody
          (dex-string-switch %switch-2 (("getSupportedFeatures") case-3)
            (("getWebkitToCompatConverter") case-4) (:default case-5))
          case-3
          (java-return (dex-check-cast "[~String;"
                         (dex-invoke-virtual
                           (dex-sget-object "~SupportLibReflectionUtil;" "FEATURES" "[~String;") "[~String;"
                           "clone" "()~Object;")))
          case-4
          (java-return (java-new "~SupportLibReflectionUtil$Converter;" "()V"))
          case-5
          (java-return (dex-invoke-super this "~SupportLibReflectionUtil$Inert;" "invoke"
                         "(~Object;~Method;[~Object;)~Object;" proxy method args)))))))
(java-class "~SupportLibReflectionUtil$Converter;"
  (:super "~SupportLibReflectionUtil$Inert;" :access (:static :final) :source t
    :outer "~SupportLibReflectionUtil;")
  (:super-init "()V" () (:constructor))
  (:method "invoke" "(~Object;~Method;[~Object;)~Object;" (proxy method args) (:public)
    :form
    (let ((s 0))
      (block method
        (when (and
                (and
                  (and
                    (dex-if-nez (dex-invoke-virtual
                                  (dex-invoke-virtual method "~Method;" "getName" "()~String;") "~String;"
                                  "equals" "(~Object;)Z" (dex-const-string "convertSettings")))
                    (dex-if-nez args))
                  (dex-if-eq (dex-array-length args) 1))
                (java-instance s "~WebSettings;" (dex-aget-object args 0)))
          (java-return (java-new "~SupportLibReflectionUtil$Settings;" "(~WebSettings;)V" s)))
        (java-return (dex-invoke-super this "~SupportLibReflectionUtil$Inert;" "invoke"
                       "(~Object;~Method;[~Object;)~Object;" proxy method args))))))
(java-class "~SupportLibReflectionUtil$Settings;"
  (:super "~SupportLibReflectionUtil$Inert;" :access (:static :final) :source t
    :outer "~SupportLibReflectionUtil;")
  (:field "settings" "~WebSettings;" (:private :final))
  (:field "values" "~Map;" (:private :final))
  (:method "<init>" "(~WebSettings;)V" (settings) (:constructor)
    (dex-invoke-direct this "~SupportLibReflectionUtil$Inert;" "<init>" "()V")
    (java-set-field "values" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "settings" settings))
  (:method "invoke" "(~Object;~Method;[~Object;)~Object;" (proxy method args) (:public)
    (let ((name (dex-invoke-virtual method "~Method;" "getName" "()~String;")))
      (dex-try
        (let ((own (dex-invoke-virtual (dex-const-class "~WebSettings;") "~Class;" "getMethod"
                     "(~String;[~Class;)~Method;" name
                     (dex-invoke-virtual method "~Method;" "getParameterTypes" "()[~Class;"))))
          (java-return (dex-invoke-virtual own "~Method;" "invoke" "(~Object;[~Object;)~Object;"
                         (java-field "settings") args)))
        (:catch ("Ljava/lang/NoSuchMethodException;") e)
        (:catch ("Ljava/lang/ReflectiveOperationException;") e-2
          (java-return (dex-invoke-static "~SupportLibReflectionUtil;" "empty" "(~Class;)~Object;"
                         (dex-invoke-virtual method "~Method;" "getReturnType" "()~Class;")))))
      (let ((n (if (dex-if-nez args) (dex-array-length args) 0)))
        (when (and
                (dex-if-nez (dex-invoke-virtual name "~String;" "startsWith" "(~String;)Z"
                              (dex-const-string "set")))
                (dex-if-eq n 1))
          (progn
            (dex-invoke-interface (java-field "values") "~Map;" "put" "(~Object;~Object;)~Object;"
              (dex-invoke-virtual name "~String;" "substring" "(I)~String;" 3) (dex-aget-object args 0))
            (java-return 0)))
        (let ((key (if (dex-if-nez (dex-invoke-virtual name "~String;" "startsWith" "(~String;)Z"
                                     (dex-const-string "get")))
                     (dex-invoke-virtual name "~String;" "substring" "(I)~String;" 3)
                     (if (dex-if-nez (dex-invoke-virtual name "~String;" "startsWith" "(~String;)Z"
                                       (dex-const-string "is")))
                       (dex-invoke-virtual name "~String;" "substring" "(I)~String;" 2)
                       0))))
          (when (and
                  (and (dex-if-nez key) (dex-if-eqz n))
                  (dex-if-nez (dex-invoke-interface (java-field "values") "~Map;" "containsKey" "(~Object;)Z"
                                key)))
            (java-return (dex-invoke-interface (java-field "values") "~Map;" "get" "(~Object;)~Object;" key)))
          (java-return (dex-invoke-super this "~SupportLibReflectionUtil$Inert;" "invoke"
                         "(~Object;~Method;[~Object;)~Object;" proxy method args)))))))
