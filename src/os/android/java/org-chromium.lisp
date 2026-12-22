;;;; org-chromium.lisp - Java classes of org-chromium, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "org/chromium/support_lib_glue/SupportLibReflectionUtil.java")
  (:field "FEATURES" "[Ljava/lang/String;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createWebViewProviderFactory" "()Ljava/lang/reflect/InvocationHandler;" () (:public :static)
    (java-return (java-new "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Factory;" "()V")))
  (:method "empty" "(Ljava/lang/Class;)Ljava/lang/Object;" (type) (:static)
    (when (dex-if-eq type (dex-const-class "V")) (java-return 0))
    (when (dex-if-eq type (dex-const-class "Z"))
      (java-return (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 0)))
    (when (dex-if-eq type (dex-const-class "I"))
      (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 0)))
    (when (dex-if-eq type (dex-const-class "J"))
      (java-return (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" 0)))
    (when (dex-if-eq type (dex-const-class "F"))
      (java-return (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;"
                     (dex-const-float #x0))))
    (when (dex-if-eq type (dex-const-class "D"))
      (java-return (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
                     (dex-const-double #x0))))
    (when (dex-if-eq type (dex-const-class "S"))
      (java-return (dex-invoke-static "Ljava/lang/Short;" "valueOf" "(S)Ljava/lang/Short;"
                     (dex-int-to-short 0))))
    (when (dex-if-eq type (dex-const-class "B"))
      (java-return (dex-invoke-static "Ljava/lang/Byte;" "valueOf" "(B)Ljava/lang/Byte;" (dex-int-to-byte 0))))
    (when (dex-if-eq type (dex-const-class "C"))
      (java-return (dex-invoke-static "Ljava/lang/Character;" "valueOf" "(C)Ljava/lang/Character;" 0)))
    (when (dex-if-nez (dex-invoke-virtual type "Ljava/lang/Class;" "isArray" "()Z"))
      (java-return (dex-invoke-static "Ljava/lang/reflect/Array;" "newInstance"
                     "(Ljava/lang/Class;I)Ljava/lang/Object;"
                     (dex-invoke-virtual type "Ljava/lang/Class;" "getComponentType" "()Ljava/lang/Class;") 0)))
    (when (dex-if-eq type (dex-const-class "Ljava/util/Set;"))
      (java-return (dex-invoke-static "Ljava/util/Set;" "of" "()Ljava/util/Set;")))
    (when (or
            (dex-if-eq type (dex-const-class "Ljava/util/List;"))
            (dex-if-eq type (dex-const-class "Ljava/util/Collection;")))
      (java-return (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")))
    (when (dex-if-eq type (dex-const-class "Ljava/util/Map;"))
      (java-return (dex-invoke-static "Ljava/util/Map;" "of" "()Ljava/util/Map;")))
    (when (dex-if-eq type (dex-const-class "Ljava/lang/reflect/InvocationHandler;"))
      (java-return (java-new "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;" "()V")))
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "FEATURES" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "ALGORITHMIC_DARKENING")))))
(java-class "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/reflect/InvocationHandler;") :access (:static)
    :source "org/chromium/support_lib_glue/SupportLibReflectionUtil.java"
    :outer "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil;")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "invoke" "(Ljava/lang/Object;Ljava/lang/reflect/Method;[Ljava/lang/Object;)Ljava/lang/Object;"
      (proxy method args) (:public)
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual method "Ljava/lang/reflect/Method;" "getName"
                         "()Ljava/lang/String;")))
        (tagbody
          (dex-string-switch %switch-2 (("equals") case-3) (("hashCode") case-4) (("toString") case-5)
            (:default case-6))
          case-3
          (java-return (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;"
                         (b2i (and
                                (and (dex-if-nez args) (dex-if-eq (dex-array-length args) 1))
                                (dex-if-eq proxy (dex-aget-object args 0))))))
          case-4
          (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                         (dex-invoke-static "Ljava/lang/System;" "identityHashCode" "(Ljava/lang/Object;)I"
                           proxy)))
          case-5
          (java-return (dex-invoke-virtual (dex-invoke-virtual this :self "getClass" "()Ljava/lang/Class;")
                         "Ljava/lang/Class;" "getSimpleName" "()Ljava/lang/String;"))
          case-6
          (java-return (dex-invoke-static "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil;" "empty"
                         "(Ljava/lang/Class;)Ljava/lang/Object;"
                         (dex-invoke-virtual method "Ljava/lang/reflect/Method;" "getReturnType"
                           "()Ljava/lang/Class;"))))))))
(java-class "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Factory;"
  (:super "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;" :access (:static :final)
    :source "org/chromium/support_lib_glue/SupportLibReflectionUtil.java"
    :outer "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil;")
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;" "<init>" "()V"))
  (:method "invoke" "(Ljava/lang/Object;Ljava/lang/reflect/Method;[Ljava/lang/Object;)Ljava/lang/Object;"
      (proxy method args) (:public)
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual method "Ljava/lang/reflect/Method;" "getName"
                         "()Ljava/lang/String;")))
        (tagbody
          (dex-string-switch %switch-2 (("getSupportedFeatures") case-3)
            (("getWebkitToCompatConverter") case-4) (:default case-5))
          case-3
          (java-return (dex-check-cast "[Ljava/lang/String;"
                         (dex-invoke-virtual
                           (dex-sget-object "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil;"
                             "FEATURES" "[Ljava/lang/String;") "[Ljava/lang/String;" "clone"
                           "()Ljava/lang/Object;")))
          case-4
          (java-return (java-new "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Converter;" "()V"))
          case-5
          (java-return (dex-invoke-super this "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;"
                         "invoke"
                         "(Ljava/lang/Object;Ljava/lang/reflect/Method;[Ljava/lang/Object;)Ljava/lang/Object;"
                         proxy method args)))))))
(java-class "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Converter;"
  (:super "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;" :access (:static :final)
    :source "org/chromium/support_lib_glue/SupportLibReflectionUtil.java"
    :outer "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil;")
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;" "<init>" "()V"))
  (:method "invoke" "(Ljava/lang/Object;Ljava/lang/reflect/Method;[Ljava/lang/Object;)Ljava/lang/Object;"
      (proxy method args) (:public)
    :form
    (let ((s 0))
      (block method
        (when (and
                (and
                  (and
                    (dex-if-nez (dex-invoke-virtual
                                  (dex-invoke-virtual method "Ljava/lang/reflect/Method;" "getName"
                                    "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                  "(Ljava/lang/Object;)Z" (dex-const-string "convertSettings")))
                    (dex-if-nez args))
                  (dex-if-eq (dex-array-length args) 1))
                (java-instance s "Landroid/webkit/WebSettings;" (dex-aget-object args 0)))
          (java-return (java-new "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Settings;"
                         "(Landroid/webkit/WebSettings;)V" s)))
        (java-return (dex-invoke-super this "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;"
                       "invoke"
                       "(Ljava/lang/Object;Ljava/lang/reflect/Method;[Ljava/lang/Object;)Ljava/lang/Object;"
                       proxy method args))))))
(java-class "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Settings;"
  (:super "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;" :access (:static :final)
    :source "org/chromium/support_lib_glue/SupportLibReflectionUtil.java"
    :outer "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil;")
  (:field "settings" "Landroid/webkit/WebSettings;" (:private :final))
  (:field "values" "Ljava/util/Map;" (:private :final))
  (:method "<init>" "(Landroid/webkit/WebSettings;)V" (settings) (:constructor)
    (dex-invoke-direct this "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;" "<init>" "()V")
    (java-set-field "values" "Ljava/util/Map;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "settings" "Landroid/webkit/WebSettings;" settings))
  (:method "invoke" "(Ljava/lang/Object;Ljava/lang/reflect/Method;[Ljava/lang/Object;)Ljava/lang/Object;"
      (proxy method args) (:public)
    (let ((name (dex-invoke-virtual method "Ljava/lang/reflect/Method;" "getName" "()Ljava/lang/String;")))
      (dex-try
        (let ((own (dex-invoke-virtual (dex-const-class "Landroid/webkit/WebSettings;") "Ljava/lang/Class;"
                     "getMethod" "(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;" name
                     (dex-invoke-virtual method "Ljava/lang/reflect/Method;" "getParameterTypes"
                       "()[Ljava/lang/Class;"))))
          (java-return (dex-invoke-virtual own "Ljava/lang/reflect/Method;" "invoke"
                         "(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;"
                         (java-field "settings" "Landroid/webkit/WebSettings;") args)))
        (:catch ("Ljava/lang/NoSuchMethodException;") e)
        (:catch ("Ljava/lang/ReflectiveOperationException;") e-2
          (java-return (dex-invoke-static "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil;" "empty"
                         "(Ljava/lang/Class;)Ljava/lang/Object;"
                         (dex-invoke-virtual method "Ljava/lang/reflect/Method;" "getReturnType"
                           "()Ljava/lang/Class;")))))
      (let ((n (if (dex-if-nez args) (dex-array-length args) 0)))
        (when (and
                (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                              (dex-const-string "set")))
                (dex-if-eq n 1))
          (progn
            (dex-invoke-interface (java-field "values" "Ljava/util/Map;") "Ljava/util/Map;" "put"
              "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
              (dex-invoke-virtual name "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" 3)
              (dex-aget-object args 0))
            (java-return 0)))
        (let ((key (if (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "startsWith"
                                     "(Ljava/lang/String;)Z" (dex-const-string "get")))
                     (dex-invoke-virtual name "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" 3)
                     (if (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "startsWith"
                                       "(Ljava/lang/String;)Z" (dex-const-string "is")))
                       (dex-invoke-virtual name "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" 2)
                       0))))
          (when (and
                  (and (dex-if-nez key) (dex-if-eqz n))
                  (dex-if-nez (dex-invoke-interface (java-field "values" "Ljava/util/Map;") "Ljava/util/Map;"
                                "containsKey" "(Ljava/lang/Object;)Z" key)))
            (java-return (dex-invoke-interface (java-field "values" "Ljava/util/Map;") "Ljava/util/Map;" "get"
                           "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
          (java-return (dex-invoke-super this "Lorg/chromium/support_lib_glue/SupportLibReflectionUtil$Inert;"
                         "invoke"
                         "(Ljava/lang/Object;Ljava/lang/reflect/Method;[Ljava/lang/Object;)Ljava/lang/Object;"
                         proxy method args)))))))
