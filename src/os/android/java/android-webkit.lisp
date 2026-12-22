;;;; android-webkit.lisp - Java classes of android-webkit, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/webkit/ConsoleMessage;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/ConsoleMessage.java")
  (:field "message" "Ljava/lang/String;" (:private :final))
  (:field "sourceId" "Ljava/lang/String;" (:private :final))
  (:field "line" "I" (:private :final))
  (:field "level" "Landroid/webkit/ConsoleMessage$MessageLevel;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;ILandroid/webkit/ConsoleMessage$MessageLevel;)V"
      (message source-id line-number level) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "message" "Ljava/lang/String;" message)
    (java-set-field "sourceId" "Ljava/lang/String;" source-id)
    (java-set-field "line" "I" line-number)
    (java-set-field "level" "Landroid/webkit/ConsoleMessage$MessageLevel;" level))
  (:method "messageLevel" "()Landroid/webkit/ConsoleMessage$MessageLevel;" () (:public)
    (java-return (java-field "level" "Landroid/webkit/ConsoleMessage$MessageLevel;")))
  (:method "message" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "message" "Ljava/lang/String;")))
  (:method "sourceId" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "sourceId" "Ljava/lang/String;")))
  (:method "lineNumber" "()I" () (:public) (java-return (java-field "line" "I"))))
(java-class "Landroid/webkit/ConsoleMessage$MessageLevel;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum)
    :source "android/webkit/ConsoleMessage.java" :outer "Landroid/webkit/ConsoleMessage;")
  (:field "TIP" "Landroid/webkit/ConsoleMessage$MessageLevel;" (:public :static :final :enum))
  (:field "LOG" "Landroid/webkit/ConsoleMessage$MessageLevel;" (:public :static :final :enum))
  (:field "WARNING" "Landroid/webkit/ConsoleMessage$MessageLevel;" (:public :static :final :enum))
  (:field "ERROR" "Landroid/webkit/ConsoleMessage$MessageLevel;" (:public :static :final :enum))
  (:field "DEBUG" "Landroid/webkit/ConsoleMessage$MessageLevel;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/webkit/ConsoleMessage$MessageLevel;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/webkit/ConsoleMessage$MessageLevel;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/webkit/ConsoleMessage$MessageLevel;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/webkit/ConsoleMessage$MessageLevel;")
        "[Landroid/webkit/ConsoleMessage$MessageLevel;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/webkit/ConsoleMessage$MessageLevel;" (name)
      (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "TIP" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "TIP") 0))
    (dex-sput-object :self "LOG" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "LOG") 1))
    (dex-sput-object :self "WARNING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "WARNING") 2))
    (dex-sput-object :self "ERROR"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "ERROR") 3))
    (dex-sput-object :self "DEBUG"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "DEBUG") 4))
    (let ((%values (dex-new-array "[Landroid/webkit/ConsoleMessage$MessageLevel;" 5)))
      (dex-aput-object %values 0 (dex-sget-object :self "TIP" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "LOG" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "WARNING" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "ERROR" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "DEBUG" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/webkit/ConsoleMessage$MessageLevel;" %values))))
(java-class "Landroid/webkit/CookieManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/CookieManager.java")
  (:field "instance" "Landroid/webkit/CookieManager;" (:private :static :final))
  (:field "cookies" "Ljava/util/Map;" (:private :final))
  (:field "accept" "Z" (:private))
  (:method "<init>" "()V" () (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "cookies" "Ljava/util/Map;" (java-new "Ljava/util/LinkedHashMap;" "()V"))
    (java-set-field "accept" "Z" 1))
  (:method "getInstance" "()Landroid/webkit/CookieManager;" () (:public :static)
    (java-return (dex-sget-object :self "instance" :self)))
  (:method "host" "(Ljava/lang/String;)Ljava/lang/String;" (url) (:private :static)
    (dex-try
      (let ((h (dex-invoke-virtual
                 (dex-invoke-static "Ljava/net/URI;" "create" "(Ljava/lang/String;)Ljava/net/URI;" url)
                 "Ljava/net/URI;" "getHost" "()Ljava/lang/String;")))
        (java-return (if (dex-if-nez h) h url)))
      (:catch ("Ljava/lang/IllegalArgumentException;") e (java-return url))))
  (:method "setAcceptCookie" "(Z)V" (accept) (:public :synchronized) (java-set-field "accept" "Z" accept))
  (:method "acceptCookie" "()Z" () (:public :synchronized) (java-return (java-field "accept" "Z")))
  (:method "setAcceptThirdPartyCookies" "(Landroid/webkit/WebView;Z)V" (webview accept) (:public))
  (:method "acceptThirdPartyCookies" "(Landroid/webkit/WebView;)Z" (webview) (:public) (java-return 0))
  (:method "setCookie" "(Ljava/lang/String;Ljava/lang/String;)V" (url value) (:public :synchronized)
    (let ((eq (dex-invoke-virtual value "Ljava/lang/String;" "indexOf" "(I)I" 61)))
      (let ((semi (dex-invoke-virtual value "Ljava/lang/String;" "indexOf" "(I)I" 59)))
        (when (dex-if-lez eq) (java-return))
        (let ((name (dex-invoke-virtual
                      (dex-invoke-virtual value "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0 eq)
                      "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
          (let ((v (dex-invoke-virtual
                     (dex-invoke-virtual value "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;"
                       (dex-add-int eq 1) (if (dex-if-gt semi eq)
                                            semi
                                            (dex-invoke-virtual value "Ljava/lang/String;" "length" "()I")))
                     "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
            (dex-check-cast "Ljava/lang/String;"
              (dex-invoke-virtual
                (dex-check-cast "Ljava/util/LinkedHashMap;"
                  (dex-invoke-interface (java-field "cookies" "Ljava/util/Map;") "Ljava/util/Map;"
                    "computeIfAbsent" "(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;"
                    (dex-invoke-static :self "host" "(Ljava/lang/String;)Ljava/lang/String;" url)
                    (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                      "(Ljava/lang/Object;)Ljava/lang/Object;"
                      (:invoke-static :self "lambda$setCookie$0"
                        "(Ljava/lang/String;)Ljava/util/LinkedHashMap;")))) "Ljava/util/LinkedHashMap;" "put"
                "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name v)))))))
  (:method "setCookie" "(Ljava/lang/String;Ljava/lang/String;Landroid/webkit/ValueCallback;)V"
      (url value callback) (:public)
    (dex-invoke-virtual this :self "setCookie" "(Ljava/lang/String;Ljava/lang/String;)V" url value)
    (when (dex-if-nez callback)
      (dex-invoke-interface callback "Landroid/webkit/ValueCallback;" "onReceiveValue" "(Ljava/lang/Object;)V"
        (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 1))))
  (:method "getCookie" "(Ljava/lang/String;)Ljava/lang/String;" (url) (:public :synchronized)
    (let ((m (dex-check-cast "Ljava/util/LinkedHashMap;"
               (dex-invoke-interface (java-field "cookies" "Ljava/util/Map;") "Ljava/util/Map;" "get"
                 "(Ljava/lang/Object;)Ljava/lang/Object;"
                 (dex-invoke-static :self "host" "(Ljava/lang/String;)Ljava/lang/String;" url)))))
      (when (or
              (dex-if-eqz m)
              (dex-if-nez (dex-invoke-virtual m "Ljava/util/LinkedHashMap;" "isEmpty" "()Z")))
        (java-return 0))
      (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
        (java-for-each (e "Ljava/util/Set;"
                         (dex-invoke-virtual m "Ljava/util/LinkedHashMap;" "entrySet" "()Ljava/util/Set;")
                         :as "Ljava/util/Map$Entry;")
          (when (dex-if-gtz (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "length" "()I"))
            (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "; ")))
          (dex-invoke-virtual
            (dex-invoke-virtual
              (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                (dex-check-cast "Ljava/lang/String;"
                  (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;")))
              "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 61)
            "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
            (dex-check-cast "Ljava/lang/String;"
              (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue" "()Ljava/lang/Object;"))))
        (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))))
  (:method "removeAllCookie" "()V" () (:public :synchronized)
    (dex-invoke-interface (java-field "cookies" "Ljava/util/Map;") "Ljava/util/Map;" "clear" "()V"))
  (:method "removeAllCookies" "(Landroid/webkit/ValueCallback;)V" (callback) (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-interface (java-field "cookies" "Ljava/util/Map;") "Ljava/util/Map;" "clear" "()V")
        (dex-monitor-exit %monitor-1)))
    (when (dex-if-nez callback)
      (dex-invoke-interface callback "Landroid/webkit/ValueCallback;" "onReceiveValue" "(Ljava/lang/Object;)V"
        (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 1))))
  (:method "removeSessionCookie" "()V" () (:public))
  (:method "removeSessionCookies" "(Landroid/webkit/ValueCallback;)V" (callback) (:public)
    (when (dex-if-nez callback)
      (dex-invoke-interface callback "Landroid/webkit/ValueCallback;" "onReceiveValue" "(Ljava/lang/Object;)V"
        (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 1))))
  (:method "removeExpiredCookie" "()V" () (:public))
  (:method "hasCookies" "()Z" () (:public :synchronized)
    (java-return (b2i (not (dex-if-nez (dex-invoke-interface (java-field "cookies" "Ljava/util/Map;")
                                         "Ljava/util/Map;" "isEmpty" "()Z"))))))
  (:method "flush" "()V" () (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "instance" :self (java-new :self "()V")))
  (:method "lambda$setCookie$0" "(Ljava/lang/String;)Ljava/util/LinkedHashMap;" (k)
      (:private :static :synthetic)
    (java-return (java-new "Ljava/util/LinkedHashMap;" "()V"))))
(java-class "Landroid/webkit/CookieSyncManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/webkit/CookieSyncManager.java")
  (:field "instance" "Landroid/webkit/CookieSyncManager;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createInstance" "(Landroid/content/Context;)Landroid/webkit/CookieSyncManager;" (context)
      (:public :static)
    (java-return (dex-sget-object :self "instance" :self)))
  (:method "getInstance" "()Landroid/webkit/CookieSyncManager;" () (:public :static)
    (java-return (dex-sget-object :self "instance" :self)))
  (:method "sync" "()V" () (:public))
  (:method "startSync" "()V" () (:public))
  (:method "stopSync" "()V" () (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "instance" :self (java-new :self "()V"))))
(java-class "Landroid/webkit/DownloadListener;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/webkit/DownloadListener.java")
  (:method "onDownloadStart" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;J)V"
      (url user-agent content-disposition mimetype content-length) (:public :abstract)))
(java-class "Landroid/webkit/GeolocationPermissions;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/GeolocationPermissions.java")
  (:field "INSTANCE" "Landroid/webkit/GeolocationPermissions;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/webkit/GeolocationPermissions;" () (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "getOrigins" "(Landroid/webkit/ValueCallback;)V" (callback) (:public)
    (when (dex-if-nez callback)
      (dex-invoke-interface callback "Landroid/webkit/ValueCallback;" "onReceiveValue" "(Ljava/lang/Object;)V"
        (java-new "Ljava/util/HashSet;" "()V"))))
  (:method "getAllowed" "(Ljava/lang/String;Landroid/webkit/ValueCallback;)V" (origin callback) (:public)
    (when (dex-if-nez callback)
      (dex-invoke-interface callback "Landroid/webkit/ValueCallback;" "onReceiveValue" "(Ljava/lang/Object;)V"
        (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 0))))
  (:method "clear" "(Ljava/lang/String;)V" (origin) (:public))
  (:method "allow" "(Ljava/lang/String;)V" (origin) (:public))
  (:method "clearAll" "()V" () (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
(java-class "Landroid/webkit/GeolocationPermissions$Callback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/webkit/GeolocationPermissions.java" :outer "Landroid/webkit/GeolocationPermissions;")
  (:method "invoke" "(Ljava/lang/String;ZZ)V" (origin allow retain) (:public :abstract)))
(java-class "Landroid/webkit/HttpAuthHandler;"
  (:super "Landroid/os/Handler;" :access (:public) :source "android/webkit/HttpAuthHandler.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Landroid/os/Handler;" "<init>" "()V"))
  (:method "useHttpAuthUsernamePassword" "()Z" () (:public) (java-return 0))
  (:method "cancel" "()V" () (:public))
  (:method "proceed" "(Ljava/lang/String;Ljava/lang/String;)V" (username password) (:public)))
(java-class "Landroid/webkit/JavascriptInterface;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/annotation/Annotation;")
    :access (:public :abstract :interface :annotation) :source "android/webkit/JavascriptInterface.java"))
(java-class "Landroid/webkit/JsResult;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/JsResult.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "cancel" "()V" () (:public :final))
  (:method "confirm" "()V" () (:public :final)))
(java-class "Landroid/webkit/MimeTypeMap;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/MimeTypeMap.java")
  (:field "INSTANCE" "Landroid/webkit/MimeTypeMap;" (:private :static :final))
  (:field "TYPES" "Ljava/util/Map;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getSingleton" "()Landroid/webkit/MimeTypeMap;" () (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "getFileExtensionFromUrl" "(Ljava/lang/String;)Ljava/lang/String;" (url) (:public :static)
    (when (dex-if-eqz url) (java-return (dex-const-string "")))
    (let ((q (dex-invoke-virtual url "Ljava/lang/String;" "indexOf" "(I)I" 63)))
      (when (dex-if-gez q)
        (setq url (dex-invoke-virtual url "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0 q)))
      (let ((slash (dex-invoke-virtual url "Ljava/lang/String;" "lastIndexOf" "(I)I" 47)))
        (let ((dot (dex-invoke-virtual url "Ljava/lang/String;" "lastIndexOf" "(I)I" 46)))
          (java-return (if (dex-if-gt dot slash)
                         (dex-invoke-virtual url "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                           (dex-add-int dot 1))
                         (dex-const-string "")))))))
  (:method "hasMimeType" "(Ljava/lang/String;)Z" (mime-type) (:public)
    (java-return (dex-invoke-interface (dex-sget-object :self "TYPES" "Ljava/util/Map;") "Ljava/util/Map;"
                   "containsValue" "(Ljava/lang/Object;)Z" mime-type)))
  (:method "getMimeTypeFromExtension" "(Ljava/lang/String;)Ljava/lang/String;" (extension) (:public)
    (java-return (if (dex-if-nez extension)
                   (dex-check-cast "Ljava/lang/String;"
                     (dex-invoke-interface (dex-sget-object :self "TYPES" "Ljava/util/Map;") "Ljava/util/Map;"
                       "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                       (dex-invoke-virtual extension "Ljava/lang/String;" "toLowerCase"
                         "(Ljava/util/Locale;)Ljava/lang/String;"
                         (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;"))))
                   0)))
  (:method "hasExtension" "(Ljava/lang/String;)Z" (extension) (:public)
    (java-return (b2i (dex-if-nez (dex-invoke-virtual this :self "getMimeTypeFromExtension"
                                    "(Ljava/lang/String;)Ljava/lang/String;" extension)))))
  (:method "getExtensionFromMimeType" "(Ljava/lang/String;)Ljava/lang/String;" (mime-type) (:public)
    (java-for-each (e "Ljava/util/Set;"
                     (dex-invoke-interface (dex-sget-object :self "TYPES" "Ljava/util/Map;") "Ljava/util/Map;"
                       "entrySet" "()Ljava/util/Set;") :as "Ljava/util/Map$Entry;")
      (when (dex-if-nez (dex-invoke-virtual
                          (dex-check-cast "Ljava/lang/String;"
                            (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue" "()Ljava/lang/Object;"))
                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" mime-type))
        (java-return (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;")))))
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))
    (dex-sput-object :self "TYPES" "Ljava/util/Map;"
      (dex-invoke-static "Ljava/util/Map;" "ofEntries" "([Ljava/util/Map$Entry;)Ljava/util/Map;"
        (java-array "[Ljava/util/Map$Entry;"
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "txt")
            (dex-const-string "text/plain"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "html")
            (dex-const-string "text/html"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "htm")
            (dex-const-string "text/html"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "css")
            (dex-const-string "text/css"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "js")
            (dex-const-string "text/javascript"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "json")
            (dex-const-string "application/json"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "xml")
            (dex-const-string "text/xml"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "csv")
            (dex-const-string "text/csv"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "md")
            (dex-const-string "text/markdown"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "png")
            (dex-const-string "image/png"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "jpg")
            (dex-const-string "image/jpeg"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "jpeg")
            (dex-const-string "image/jpeg"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "gif")
            (dex-const-string "image/gif"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "webp")
            (dex-const-string "image/webp"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "svg")
            (dex-const-string "image/svg+xml"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "pdf")
            (dex-const-string "application/pdf"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "zip")
            (dex-const-string "application/zip"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "mp3")
            (dex-const-string "audio/mpeg"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "mp4")
            (dex-const-string "video/mp4"))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;" (dex-const-string "apk")
            (dex-const-string "application/vnd.android.package-archive")))))))
(java-class "Landroid/webkit/PermissionRequest;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/webkit/PermissionRequest.java")
  (:field "RESOURCE_VIDEO_CAPTURE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.webkit.resource.VIDEO_CAPTURE"))
  (:field "RESOURCE_AUDIO_CAPTURE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.webkit.resource.AUDIO_CAPTURE"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getOrigin" "()Landroid/net/Uri;" () (:public :abstract))
  (:method "getResources" "()[Ljava/lang/String;" () (:public :abstract))
  (:method "grant" "([Ljava/lang/String;)V" (resources) (:public :abstract))
  (:method "deny" "()V" () (:public :abstract)))
(java-class "Landroid/webkit/RenderProcessGoneDetail;"
  (:super "Ljava/lang/Object;" :access (:public :abstract)
    :source "android/webkit/RenderProcessGoneDetail.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "didCrash" "()Z" () (:public :abstract))
  (:method "rendererPriorityAtExit" "()I" () (:public :abstract)))
(java-class "Landroid/webkit/ServiceWorkerClient;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/ServiceWorkerClient.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "shouldInterceptRequest"
      "(Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;" (request) (:public)
    (java-return 0)))
(java-class "Landroid/webkit/ServiceWorkerController;"
  (:super "Ljava/lang/Object;" :access (:public :abstract)
    :source "android/webkit/ServiceWorkerController.java")
  (:field "INSTANCE" "Landroid/webkit/ServiceWorkerController;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/webkit/ServiceWorkerController;" () (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "getServiceWorkerWebSettings" "()Landroid/webkit/ServiceWorkerWebSettings;" () (:public :abstract))
  (:method "setServiceWorkerClient" "(Landroid/webkit/ServiceWorkerClient;)V" (client) (:public :abstract))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new "Landroid/webkit/ServiceWorkerController$1;" "()V"))))
(java-class "Landroid/webkit/ServiceWorkerController$1;"
  (:super "Landroid/webkit/ServiceWorkerController;" :source "android/webkit/ServiceWorkerController.java")
  (:field "settings" "Landroid/webkit/ServiceWorkerWebSettings;" (:private :final))
  (:field "client" "Landroid/webkit/ServiceWorkerClient;" (:private))
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Landroid/webkit/ServiceWorkerController;" "<init>" "()V")
    (java-set-field "settings" "Landroid/webkit/ServiceWorkerWebSettings;"
      (java-new "Landroid/webkit/ServiceWorkerWebSettings$Values;" "()V")))
  (:method "getServiceWorkerWebSettings" "()Landroid/webkit/ServiceWorkerWebSettings;" () (:public)
    (java-return (java-field "settings" "Landroid/webkit/ServiceWorkerWebSettings;")))
  (:method "setServiceWorkerClient" "(Landroid/webkit/ServiceWorkerClient;)V" (client) (:public)
    (java-set-field "client" "Landroid/webkit/ServiceWorkerClient;" client)))
(java-class "Landroid/webkit/ServiceWorkerWebSettings;"
  (:super "Ljava/lang/Object;" :access (:public :abstract)
    :source "android/webkit/ServiceWorkerWebSettings.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setCacheMode" "(I)V" (mode) (:public :abstract))
  (:method "getCacheMode" "()I" () (:public :abstract))
  (:method "setAllowContentAccess" "(Z)V" (allow) (:public :abstract))
  (:method "getAllowContentAccess" "()Z" () (:public :abstract))
  (:method "setAllowFileAccess" "(Z)V" (allow) (:public :abstract))
  (:method "getAllowFileAccess" "()Z" () (:public :abstract))
  (:method "setBlockNetworkLoads" "(Z)V" (flag) (:public :abstract))
  (:method "getBlockNetworkLoads" "()Z" () (:public :abstract)))
(java-class "Landroid/webkit/ServiceWorkerWebSettings$Values;"
  (:super "Landroid/webkit/ServiceWorkerWebSettings;" :access (:static :final)
    :source "android/webkit/ServiceWorkerWebSettings.java" :outer "Landroid/webkit/ServiceWorkerWebSettings;")
  (:field "cacheMode" "I" (:private))
  (:field "content" "Z" (:private))
  (:field "file" "Z" (:private))
  (:field "block" "Z" (:private))
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Landroid/webkit/ServiceWorkerWebSettings;" "<init>" "()V")
    (java-set-field "cacheMode" "I" (dex-sget "Landroid/webkit/WebSettings;" "LOAD_DEFAULT" "I"))
    (java-set-field "content" "Z" 1))
  (:method "setCacheMode" "(I)V" (mode) (:public) (java-set-field "cacheMode" "I" mode))
  (:method "getCacheMode" "()I" () (:public) (java-return (java-field "cacheMode" "I")))
  (:method "setAllowContentAccess" "(Z)V" (allow) (:public) (java-set-field "content" "Z" allow))
  (:method "getAllowContentAccess" "()Z" () (:public) (java-return (java-field "content" "Z")))
  (:method "setAllowFileAccess" "(Z)V" (allow) (:public) (java-set-field "file" "Z" allow))
  (:method "getAllowFileAccess" "()Z" () (:public) (java-return (java-field "file" "Z")))
  (:method "setBlockNetworkLoads" "(Z)V" (flag) (:public) (java-set-field "block" "Z" flag))
  (:method "getBlockNetworkLoads" "()Z" () (:public) (java-return (java-field "block" "Z"))))
(java-class "Landroid/webkit/SslErrorHandler;"
  (:super "Landroid/os/Handler;" :access (:public) :source "android/webkit/SslErrorHandler.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/os/Handler;" "<init>" "()V"))
  (:method "proceed" "()V" () (:public))
  (:method "cancel" "()V" () (:public)))
(java-class "Landroid/webkit/URLUtil;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/webkit/URLUtil.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "starts" "(Ljava/lang/String;Ljava/lang/String;)Z" (url prefix) (:private :static)
    (java-return (b2i (and
                        (and
                          (dex-if-nez url)
                          (dex-if-ge (dex-invoke-virtual url "Ljava/lang/String;" "length" "()I")
                            (dex-invoke-virtual prefix "Ljava/lang/String;" "length" "()I")))
                        (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "regionMatches"
                                      "(ZILjava/lang/String;II)Z" 1 0 prefix 0
                                      (dex-invoke-virtual prefix "Ljava/lang/String;" "length" "()I")))))))
  (:method "isAssetUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (b2i (and
                        (dex-if-nez url)
                        (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith"
                                      "(Ljava/lang/String;)Z" (dex-const-string "file:///android_asset/")))))))
  (:method "isResourceUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (b2i (and
                        (dex-if-nez url)
                        (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith"
                                      "(Ljava/lang/String;)Z" (dex-const-string "file:///android_res/")))))))
  (:method "isCookielessProxyUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (b2i (and
                        (dex-if-nez url)
                        (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith"
                                      "(Ljava/lang/String;)Z" (dex-const-string "file:///cookieless_proxy/")))))))
  (:method "isFileUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (b2i (and
                        (and
                          (and
                            (dex-if-nez url)
                            (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith"
                                          "(Ljava/lang/String;)Z" (dex-const-string "file://"))))
                          (not (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith"
                                             "(Ljava/lang/String;)Z"
                                             (dex-const-string "file:///android_asset/")))))
                        (not (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith"
                                           "(Ljava/lang/String;)Z"
                                           (dex-const-string "file:///cookieless_proxy/"))))))))
  (:method "isAboutUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (dex-invoke-static :self "starts" "(Ljava/lang/String;Ljava/lang/String;)Z" url
                   (dex-const-string "about:"))))
  (:method "isDataUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (dex-invoke-static :self "starts" "(Ljava/lang/String;Ljava/lang/String;)Z" url
                   (dex-const-string "data:"))))
  (:method "isJavaScriptUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (dex-invoke-static :self "starts" "(Ljava/lang/String;Ljava/lang/String;)Z" url
                   (dex-const-string "javascript:"))))
  (:method "isHttpUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (b2i (and
                        (and
                          (dex-if-nez url)
                          (dex-if-gt (dex-invoke-virtual url "Ljava/lang/String;" "length" "()I") 6))
                        (dex-if-nez (dex-invoke-virtual
                                      (dex-invoke-virtual url "Ljava/lang/String;" "substring"
                                        "(II)Ljava/lang/String;" 0 7) "Ljava/lang/String;" "equalsIgnoreCase"
                                      "(Ljava/lang/String;)Z" (dex-const-string "http://")))))))
  (:method "isHttpsUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (b2i (and
                        (and
                          (dex-if-nez url)
                          (dex-if-gt (dex-invoke-virtual url "Ljava/lang/String;" "length" "()I") 7))
                        (dex-if-nez (dex-invoke-virtual
                                      (dex-invoke-virtual url "Ljava/lang/String;" "substring"
                                        "(II)Ljava/lang/String;" 0 8) "Ljava/lang/String;" "equalsIgnoreCase"
                                      "(Ljava/lang/String;)Z" (dex-const-string "https://")))))))
  (:method "isNetworkUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (b2i (and
                        (and
                          (dex-if-nez url)
                          (not (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "isEmpty" "()Z"))))
                        (or
                          (dex-if-nez (dex-invoke-static :self "isHttpUrl" "(Ljava/lang/String;)Z" url))
                          (dex-if-nez (dex-invoke-static :self "isHttpsUrl" "(Ljava/lang/String;)Z" url)))))))
  (:method "isContentUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (dex-invoke-static :self "starts" "(Ljava/lang/String;Ljava/lang/String;)Z" url
                   (dex-const-string "content:"))))
  (:method "isValidUrl" "(Ljava/lang/String;)Z" (url) (:public :static)
    (java-return (b2i (and
                        (and
                          (dex-if-nez url)
                          (not (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "isEmpty" "()Z"))))
                        (or
                          (or
                            (or
                              (or
                                (or
                                  (or
                                    (or
                                      (dex-if-nez (dex-invoke-static :self "isAssetUrl"
                                                    "(Ljava/lang/String;)Z" url))
                                      (dex-if-nez (dex-invoke-static :self "isResourceUrl"
                                                    "(Ljava/lang/String;)Z" url)))
                                    (dex-if-nez (dex-invoke-static :self "isFileUrl" "(Ljava/lang/String;)Z"
                                                  url)))
                                  (dex-if-nez (dex-invoke-static :self "isAboutUrl" "(Ljava/lang/String;)Z"
                                                url)))
                                (dex-if-nez (dex-invoke-static :self "isHttpUrl" "(Ljava/lang/String;)Z" url)))
                              (dex-if-nez (dex-invoke-static :self "isHttpsUrl" "(Ljava/lang/String;)Z" url)))
                            (dex-if-nez (dex-invoke-static :self "isJavaScriptUrl" "(Ljava/lang/String;)Z" url)))
                          (dex-if-nez (dex-invoke-static :self "isContentUrl" "(Ljava/lang/String;)Z" url)))))))
  (:method "stripAnchor" "(Ljava/lang/String;)Ljava/lang/String;" (url) (:public :static)
    (let ((anchor (dex-invoke-virtual url "Ljava/lang/String;" "indexOf" "(I)I" 35)))
      (java-return (if (dex-if-ne anchor -1)
                     (dex-invoke-virtual url "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0
                       anchor)
                     url))))
  (:method "guessUrl" "(Ljava/lang/String;)Ljava/lang/String;" (in-url) (:public :static)
    (let ((url (dex-invoke-virtual in-url "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
      (when (or
              (or
                (or
                  (or
                    (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "isEmpty" "()Z"))
                    (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith"
                                  "(Ljava/lang/String;)Z" (dex-const-string "about:"))))
                  (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith"
                                "(Ljava/lang/String;)Z" (dex-const-string "data:"))))
                (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                              (dex-const-string "file:"))))
              (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                            (dex-const-string "javascript:"))))
        (java-return url))
      (when (dex-if-nez (dex-invoke-virtual url "Ljava/lang/String;" "endsWith" "(Ljava/lang/String;)Z"
                          (dex-const-string ".")))
        (setq url (dex-invoke-virtual url "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0
                    (dex-sub-int (dex-invoke-virtual url "Ljava/lang/String;" "length" "()I") 1))))
      (dex-try
        (let ((u (java-new "Ljava/net/URI;" "(Ljava/lang/String;)V" url)))
          (when (dex-if-eqz (dex-invoke-virtual u "Ljava/net/URI;" "getScheme" "()Ljava/lang/String;"))
            (setq url (java-string "http://" ("Ljava/lang/String;" url)))))
        (:catch ("Ljava/net/URISyntaxException;") e
          (setq url (java-string "http://" ("Ljava/lang/String;" url)))))
      (java-return url)))
  (:method "guessFileName" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
      (url content-disposition mime-type) (:public :static)
    (let ((name 0))
      (when (dex-if-nez content-disposition)
        (let ((m (dex-invoke-virtual
                   (dex-invoke-static "Ljava/util/regex/Pattern;" "compile"
                     "(Ljava/lang/String;I)Ljava/util/regex/Pattern;"
                     (dex-const-string "attachment;\\s*filename\\s*=\\s*(\"?)([^\"]*)\\1\\s*$")
                     (dex-sget "Ljava/util/regex/Pattern;" "CASE_INSENSITIVE" "I"))
                   "Ljava/util/regex/Pattern;" "matcher" "(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;"
                   content-disposition)))
          (when (dex-if-nez (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "find" "()Z"))
            (setq name (dex-invoke-virtual m "Ljava/util/regex/Matcher;" "group" "(I)Ljava/lang/String;" 2)))
          (when (dex-if-nez name)
            (setq name (dex-invoke-virtual name "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                         (dex-add-int (dex-invoke-virtual name "Ljava/lang/String;" "lastIndexOf" "(I)I" 47) 1))))))
      (when (dex-if-eqz name)
        (let ((decoded (dex-invoke-static "Landroid/net/Uri;" "decode"
                         "(Ljava/lang/String;)Ljava/lang/String;" url)))
          (when (dex-if-nez decoded)
            (let ((q (dex-invoke-virtual decoded "Ljava/lang/String;" "indexOf" "(I)I" 63)))
              (when (dex-if-gtz q)
                (setq decoded (dex-invoke-virtual decoded "Ljava/lang/String;" "substring"
                                "(II)Ljava/lang/String;" 0 q)))
              (when (not (dex-if-nez (dex-invoke-virtual decoded "Ljava/lang/String;" "endsWith"
                                       "(Ljava/lang/String;)Z" (dex-const-string "/"))))
                (let ((slash (dex-add-int
                               (dex-invoke-virtual decoded "Ljava/lang/String;" "lastIndexOf" "(I)I" 47) 1)))
                  (when (dex-if-gtz slash)
                    (setq name (dex-invoke-virtual decoded "Ljava/lang/String;" "substring"
                                 "(I)Ljava/lang/String;" slash)))))))))
      (when (or (dex-if-eqz name) (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "isEmpty" "()Z")))
        (setq name (dex-const-string "downloadfile")))
      (when (dex-if-ltz (dex-invoke-virtual name "Ljava/lang/String;" "indexOf" "(I)I" 46))
        (let ((ext (if (dex-if-nez mime-type)
                     (dex-invoke-virtual
                       (dex-invoke-static "Landroid/webkit/MimeTypeMap;" "getSingleton"
                         "()Landroid/webkit/MimeTypeMap;") "Landroid/webkit/MimeTypeMap;"
                       "getExtensionFromMimeType" "(Ljava/lang/String;)Ljava/lang/String;" mime-type)
                     0)))
          (setq name (java-string ("Ljava/lang/String;" name)
                       ("Ljava/lang/String;" (if (dex-if-nez ext)
                                               (java-string "." ("Ljava/lang/String;" ext))
                                               (if (and
                                                     (dex-if-nez mime-type)
                                                     (dex-if-nez (dex-invoke-virtual
                                                                   (dex-invoke-virtual mime-type
                                                                     "Ljava/lang/String;" "toLowerCase"
                                                                     "()Ljava/lang/String;")
                                                                   "Ljava/lang/String;" "startsWith"
                                                                   "(Ljava/lang/String;)Z"
                                                                   (dex-const-string "text/"))))
                                                 (if (dex-if-nez (dex-invoke-virtual mime-type
                                                                   "Ljava/lang/String;" "equalsIgnoreCase"
                                                                   "(Ljava/lang/String;)Z"
                                                                   (dex-const-string "text/html")))
                                                   (dex-const-string ".html")
                                                   (dex-const-string ".txt"))
                                                 (dex-const-string ".bin"))))))))
      (java-return name))))
(java-class "Landroid/webkit/ValueCallback;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/webkit/ValueCallback.java")
  (:method "onReceiveValue" "(Ljava/lang/Object;)V" (value) (:public :abstract)))
(java-class "Landroid/webkit/WebBackForwardList;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;" "Ljava/io/Serializable;")
    :access (:public) :source "android/webkit/WebBackForwardList.java")
  (:field "items" "Ljava/util/ArrayList;" (:private :final))
  (:field "current" "I" (:private :final))
  (:method "<init>" "(Ljava/util/List;I)V" (items current) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "items" "Ljava/util/ArrayList;"
      (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V" items))
    (java-set-field "current" "I" current))
  (:method "getCurrentItem" "()Landroid/webkit/WebHistoryItem;" () (:public :synchronized)
    (java-return (if (and
                       (dex-if-gez (java-field "current" "I"))
                       (dex-if-lt (java-field "current" "I")
                         (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "size" "()I")))
                   (dex-check-cast "Landroid/webkit/WebHistoryItem;"
                     (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                       "get" "(I)Ljava/lang/Object;" (java-field "current" "I")))
                   0)))
  (:method "getCurrentIndex" "()I" () (:public :synchronized) (java-return (java-field "current" "I")))
  (:method "getItemAtIndex" "(I)Landroid/webkit/WebHistoryItem;" (index) (:public :synchronized)
    (java-return (if (and
                       (dex-if-gez index)
                       (dex-if-lt index (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;")
                                          "Ljava/util/ArrayList;" "size" "()I")))
                   (dex-check-cast "Landroid/webkit/WebHistoryItem;"
                     (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                       "get" "(I)Ljava/lang/Object;" index))
                   0)))
  (:method "getSize" "()I" () (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "clone" "()Landroid/webkit/WebBackForwardList;" () (:protected :synchronized)
    (java-return (java-new :self "(Ljava/util/List;I)V" (java-field "items" "Ljava/util/ArrayList;")
                   (java-field "current" "I")))))
(java-class "Landroid/webkit/WebChromeClient;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/WebChromeClient.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onProgressChanged" "(Landroid/webkit/WebView;I)V" (view new-progress) (:public))
  (:method "onReceivedTitle" "(Landroid/webkit/WebView;Ljava/lang/String;)V" (view title) (:public))
  (:method "onReceivedIcon" "(Landroid/webkit/WebView;Landroid/graphics/Bitmap;)V" (view icon) (:public))
  (:method "onShowCustomView" "(Landroid/view/View;Landroid/webkit/WebChromeClient$CustomViewCallback;)V"
      (view callback) (:public))
  (:method "onHideCustomView" "()V" () (:public))
  (:method "onCreateWindow" "(Landroid/webkit/WebView;ZZLandroid/os/Message;)Z"
      (view is-dialog is-user-gesture result-msg) (:public)
    (java-return 0))
  (:method "onCloseWindow" "(Landroid/webkit/WebView;)V" (window) (:public))
  (:method "onJsAlert"
      "(Landroid/webkit/WebView;Ljava/lang/String;Ljava/lang/String;Landroid/webkit/JsResult;)Z"
      (view url message result) (:public)
    (java-return 0))
  (:method "onJsConfirm"
      "(Landroid/webkit/WebView;Ljava/lang/String;Ljava/lang/String;Landroid/webkit/JsResult;)Z"
      (view url message result) (:public)
    (java-return 0))
  (:method "onPermissionRequest" "(Landroid/webkit/PermissionRequest;)V" (request) (:public)
    (dex-invoke-virtual request "Landroid/webkit/PermissionRequest;" "deny" "()V"))
  (:method "onPermissionRequestCanceled" "(Landroid/webkit/PermissionRequest;)V" (request) (:public))
  (:method "onConsoleMessage" "(Landroid/webkit/ConsoleMessage;)Z" (console-message) (:public)
    (java-return 0))
  (:method "getDefaultVideoPoster" "()Landroid/graphics/Bitmap;" () (:public) (java-return 0))
  (:method "getVideoLoadingProgressView" "()Landroid/view/View;" () (:public) (java-return 0))
  (:method "onShowFileChooser"
      "(Landroid/webkit/WebView;Landroid/webkit/ValueCallback;Landroid/webkit/WebChromeClient$FileChooserParams;)Z"
      (web-view file-path-callback file-chooser-params) (:public)
    (java-return 0))
  (:method "onReceivedTouchIconUrl" "(Landroid/webkit/WebView;Ljava/lang/String;Z)V" (view url precomposed)
      (:public)))
(java-class "Landroid/webkit/WebChromeClient$CustomViewCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/webkit/WebChromeClient.java" :outer "Landroid/webkit/WebChromeClient;")
  (:method "onCustomViewHidden" "()V" () (:public :abstract)))
(java-class "Landroid/webkit/WebChromeClient$FileChooserParams;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/webkit/WebChromeClient.java" :outer "Landroid/webkit/WebChromeClient;")
  (:field "MODE_OPEN" "I" (:public :static :final) 0)
  (:field "MODE_OPEN_MULTIPLE" "I" (:public :static :final) 1)
  (:field "MODE_SAVE" "I" (:public :static :final) 3)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getMode" "()I" () (:public :abstract))
  (:method "getAcceptTypes" "()[Ljava/lang/String;" () (:public :abstract))
  (:method "isCaptureEnabled" "()Z" () (:public :abstract))
  (:method "getTitle" "()Ljava/lang/CharSequence;" () (:public :abstract))
  (:method "getFilenameHint" "()Ljava/lang/String;" () (:public :abstract))
  (:method "createIntent" "()Landroid/content/Intent;" () (:public :abstract))
  (:method "parseResult" "(ILandroid/content/Intent;)[Landroid/net/Uri;" (result-code data) (:public :static)
    (java-return 0)))
(java-class "Landroid/webkit/WebHistoryItem;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public)
    :source "android/webkit/WebHistoryItem.java")
  (:field "url" "Ljava/lang/String;" (:private :final))
  (:field "originalUrl" "Ljava/lang/String;" (:private :final))
  (:field "title" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V" (url original-url title)
      (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "url" "Ljava/lang/String;" url)
    (java-set-field "originalUrl" "Ljava/lang/String;" original-url)
    (java-set-field "title" "Ljava/lang/String;" title))
  (:method "getId" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/lang/System;" "identityHashCode" "(Ljava/lang/Object;)I" this)))
  (:method "getUrl" "()Ljava/lang/String;" () (:public) (java-return (java-field "url" "Ljava/lang/String;")))
  (:method "getOriginalUrl" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "originalUrl" "Ljava/lang/String;")))
  (:method "getTitle" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "title" "Ljava/lang/String;")))
  (:method "getFavicon" "()Landroid/graphics/Bitmap;" () (:public) (java-return 0))
  (:method "clone" "()Landroid/webkit/WebHistoryItem;" () (:protected)
    (java-return (java-new :self "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"
                   (java-field "url" "Ljava/lang/String;") (java-field "originalUrl" "Ljava/lang/String;")
                   (java-field "title" "Ljava/lang/String;")))))
(java-class "Landroid/webkit/WebMessage;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/WebMessage.java")
  (:field "data" "Ljava/lang/String;" (:private :final))
  (:field "ports" "[Landroid/webkit/WebMessagePort;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;)V" (data) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;[Landroid/webkit/WebMessagePort;)V" data 0))
  (:method "<init>" "(Ljava/lang/String;[Landroid/webkit/WebMessagePort;)V" (data ports)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "data" "Ljava/lang/String;" data)
    (java-set-field "ports" "[Landroid/webkit/WebMessagePort;" ports))
  (:method "getData" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "data" "Ljava/lang/String;")))
  (:method "getPorts" "()[Landroid/webkit/WebMessagePort;" () (:public)
    (java-return (java-field "ports" "[Landroid/webkit/WebMessagePort;"))))
(java-class "Landroid/webkit/WebMessagePort;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/webkit/WebMessagePort.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "postMessage" "(Landroid/webkit/WebMessage;)V" (message) (:public :abstract))
  (:method "close" "()V" () (:public :abstract))
  (:method "setWebMessageCallback" "(Landroid/webkit/WebMessagePort$WebMessageCallback;)V" (callback)
      (:public :abstract))
  (:method "setWebMessageCallback" "(Landroid/webkit/WebMessagePort$WebMessageCallback;Landroid/os/Handler;)V"
      (callback handler) (:public :abstract)))
(java-class "Landroid/webkit/WebMessagePort$WebMessageCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/webkit/WebMessagePort.java" :outer "Landroid/webkit/WebMessagePort;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onMessage" "(Landroid/webkit/WebMessagePort;Landroid/webkit/WebMessage;)V" (port message)
      (:public)))
(java-class "Landroid/webkit/WebResourceError;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/webkit/WebResourceError.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getErrorCode" "()I" () (:public :abstract))
  (:method "getDescription" "()Ljava/lang/CharSequence;" () (:public :abstract)))
(java-class "Landroid/webkit/WebResourceRequest;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/webkit/WebResourceRequest.java")
  (:method "getUrl" "()Landroid/net/Uri;" () (:public :abstract))
  (:method "isForMainFrame" "()Z" () (:public :abstract))
  (:method "isRedirect" "()Z" () (:public :abstract))
  (:method "hasGesture" "()Z" () (:public :abstract))
  (:method "getMethod" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getRequestHeaders" "()Ljava/util/Map;" () (:public :abstract)))
(java-class "Landroid/webkit/WebResourceResponse;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/WebResourceResponse.java")
  (:field "mimeType" "Ljava/lang/String;" (:private))
  (:field "encoding" "Ljava/lang/String;" (:private))
  (:field "reason" "Ljava/lang/String;" (:private))
  (:field "status" "I" (:private))
  (:field "headers" "Ljava/util/Map;" (:private))
  (:field "data" "Ljava/io/InputStream;" (:private))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/io/InputStream;)V" (mime-type encoding data)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "status" "I" 200)
    (java-set-field "mimeType" "Ljava/lang/String;" mime-type)
    (java-set-field "encoding" "Ljava/lang/String;" encoding)
    (java-set-field "data" "Ljava/io/InputStream;" data))
  (:method "<init>"
      "(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Ljava/util/Map;Ljava/io/InputStream;)V"
      (mime-type encoding status-code reason-phrase response-headers data) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/io/InputStream;)V"
      mime-type encoding data)
    (java-set-field "status" "I" status-code)
    (java-set-field "reason" "Ljava/lang/String;" reason-phrase)
    (java-set-field "headers" "Ljava/util/Map;" response-headers))
  (:method "setMimeType" "(Ljava/lang/String;)V" (mime-type) (:public)
    (java-set-field "mimeType" "Ljava/lang/String;" mime-type))
  (:method "getMimeType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "mimeType" "Ljava/lang/String;")))
  (:method "setEncoding" "(Ljava/lang/String;)V" (encoding) (:public)
    (java-set-field "encoding" "Ljava/lang/String;" encoding))
  (:method "getEncoding" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "encoding" "Ljava/lang/String;")))
  (:method "setStatusCodeAndReasonPhrase" "(ILjava/lang/String;)V" (status-code reason-phrase) (:public)
    (java-set-field "status" "I" status-code)
    (java-set-field "reason" "Ljava/lang/String;" reason-phrase))
  (:method "getStatusCode" "()I" () (:public) (java-return (java-field "status" "I")))
  (:method "getReasonPhrase" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "reason" "Ljava/lang/String;")))
  (:method "setResponseHeaders" "(Ljava/util/Map;)V" (headers) (:public)
    (java-set-field "headers" "Ljava/util/Map;" headers))
  (:method "getResponseHeaders" "()Ljava/util/Map;" () (:public)
    (java-return (java-field "headers" "Ljava/util/Map;")))
  (:method "setData" "(Ljava/io/InputStream;)V" (data) (:public)
    (java-set-field "data" "Ljava/io/InputStream;" data))
  (:method "getData" "()Ljava/io/InputStream;" () (:public)
    (java-return (java-field "data" "Ljava/io/InputStream;"))))
(java-class "Landroid/webkit/WebSettings;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/webkit/WebSettings.java")
  (:field "LOAD_DEFAULT" "I" (:public :static :final) -1)
  (:field "LOAD_NORMAL" "I" (:public :static :final) 0)
  (:field "LOAD_CACHE_ELSE_NETWORK" "I" (:public :static :final) 1)
  (:field "LOAD_NO_CACHE" "I" (:public :static :final) 2)
  (:field "LOAD_CACHE_ONLY" "I" (:public :static :final) 3)
  (:field "MIXED_CONTENT_ALWAYS_ALLOW" "I" (:public :static :final) 0)
  (:field "MIXED_CONTENT_NEVER_ALLOW" "I" (:public :static :final) 1)
  (:field "MIXED_CONTENT_COMPATIBILITY_MODE" "I" (:public :static :final) 2)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getDefaultUserAgent" "(Landroid/content/Context;)Ljava/lang/String;" (context) (:public :static)
    (java-return (dex-const-string
                   "Mozilla/5.0 (Linux; Android 16; ScarletNX) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Mobile Safari/537.36")))
  (:method "setJavaScriptEnabled" "(Z)V" (flag) (:public :abstract))
  (:method "getJavaScriptEnabled" "()Z" () (:public :abstract))
  (:method "setDomStorageEnabled" "(Z)V" (flag) (:public :abstract))
  (:method "getDomStorageEnabled" "()Z" () (:public :abstract))
  (:method "setUserAgentString" "(Ljava/lang/String;)V" (ua) (:public :abstract))
  (:method "getUserAgentString" "()Ljava/lang/String;" () (:public :abstract))
  (:method "setCacheMode" "(I)V" (mode) (:public :abstract))
  (:method "getCacheMode" "()I" () (:public :abstract))
  (:method "setTextZoom" "(I)V" (text-zoom) (:public :abstract))
  (:method "getTextZoom" "()I" () (:public :abstract))
  (:method "setMixedContentMode" "(I)V" (mode) (:public :abstract))
  (:method "getMixedContentMode" "()I" () (:public :abstract))
  (:method "setLayoutAlgorithm" "(Landroid/webkit/WebSettings$LayoutAlgorithm;)V" (l) (:public :abstract))
  (:method "getLayoutAlgorithm" "()Landroid/webkit/WebSettings$LayoutAlgorithm;" () (:public :abstract))
  (:method "setPluginState" "(Landroid/webkit/WebSettings$PluginState;)V" (state) (:public :abstract))
  (:method "setFlag" "(Ljava/lang/String;Z)V" (name flag) (:abstract))
  (:method "setValue" "(Ljava/lang/String;I)V" (name value) (:abstract))
  (:method "setSupportZoom" "(Z)V" (support) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "supportZoom") support))
  (:method "setBuiltInZoomControls" "(Z)V" (enabled) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "builtInZoom") enabled))
  (:method "setDisplayZoomControls" "(Z)V" (enabled) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "displayZoom") enabled))
  (:method "setAllowFileAccess" "(Z)V" (allow) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "fileAccess") allow))
  (:method "setAllowContentAccess" "(Z)V" (allow) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "contentAccess") allow))
  (:method "setLoadWithOverviewMode" "(Z)V" (overview) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "overview") overview))
  (:method "setUseWideViewPort" "(Z)V" (use) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "wideViewPort") use))
  (:method "setSupportMultipleWindows" "(Z)V" (support) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "multipleWindows")
      support))
  (:method "setLoadsImagesAutomatically" "(Z)V" (flag) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "images") flag))
  (:method "setBlockNetworkImage" "(Z)V" (flag) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "blockImages") flag))
  (:method "setBlockNetworkLoads" "(Z)V" (flag) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "blockLoads") flag))
  (:method "setDatabaseEnabled" "(Z)V" (flag) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "database") flag))
  (:method "setAppCacheEnabled" "(Z)V" (flag) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "appCache") flag))
  (:method "setAppCachePath" "(Ljava/lang/String;)V" (path) (:public))
  (:method "setSavePassword" "(Z)V" (save) (:public))
  (:method "setSaveFormData" "(Z)V" (save) (:public))
  (:method "setGeolocationEnabled" "(Z)V" (flag) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "geolocation") flag))
  (:method "setAllowFileAccessFromFileURLs" "(Z)V" (flag) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "fileFromFile") flag))
  (:method "setAllowUniversalAccessFromFileURLs" "(Z)V" (flag) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "universal") flag))
  (:method "setJavaScriptCanOpenWindowsAutomatically" "(Z)V" (flag) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "jsWindows") flag))
  (:method "setMediaPlaybackRequiresUserGesture" "(Z)V" (require) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "mediaGesture")
      require))
  (:method "setNeedInitialFocus" "(Z)V" (flag) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "initialFocus") flag))
  (:method "setDefaultTextEncodingName" "(Ljava/lang/String;)V" (encoding) (:public))
  (:method "setDefaultFontSize" "(I)V" (size) (:public)
    (dex-invoke-virtual this :self "setValue" "(Ljava/lang/String;I)V" (dex-const-string "fontSize") size))
  (:method "setMinimumFontSize" "(I)V" (size) (:public)
    (dex-invoke-virtual this :self "setValue" "(Ljava/lang/String;I)V" (dex-const-string "minFontSize") size))
  (:method "setRenderPriority" "(Landroid/webkit/WebSettings$RenderPriority;)V" (priority) (:public))
  (:method "setDefaultZoom" "(Landroid/webkit/WebSettings$ZoomDensity;)V" (zoom) (:public))
  (:method "setOffscreenPreRaster" "(Z)V" (enabled) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "preRaster") enabled))
  (:method "setSafeBrowsingEnabled" "(Z)V" (enabled) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "safeBrowsing")
      enabled))
  (:method "setForceDark" "(I)V" (force-dark) (:public)
    (dex-invoke-virtual this :self "setValue" "(Ljava/lang/String;I)V" (dex-const-string "forceDark")
      force-dark))
  (:method "setAlgorithmicDarkeningAllowed" "(Z)V" (allow) (:public)
    (dex-invoke-virtual this :self "setFlag" "(Ljava/lang/String;Z)V" (dex-const-string "darkening") allow)))
(java-class "Landroid/webkit/WebSettings$LayoutAlgorithm;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/webkit/WebSettings.java"
    :outer "Landroid/webkit/WebSettings;")
  (:field "NORMAL" "Landroid/webkit/WebSettings$LayoutAlgorithm;" (:public :static :final :enum))
  (:field "SINGLE_COLUMN" "Landroid/webkit/WebSettings$LayoutAlgorithm;" (:public :static :final :enum))
  (:field "NARROW_COLUMNS" "Landroid/webkit/WebSettings$LayoutAlgorithm;" (:public :static :final :enum))
  (:field "TEXT_AUTOSIZING" "Landroid/webkit/WebSettings$LayoutAlgorithm;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/webkit/WebSettings$LayoutAlgorithm;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/webkit/WebSettings$LayoutAlgorithm;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/webkit/WebSettings$LayoutAlgorithm;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/webkit/WebSettings$LayoutAlgorithm;")
        "[Landroid/webkit/WebSettings$LayoutAlgorithm;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/webkit/WebSettings$LayoutAlgorithm;" (name)
      (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "NORMAL"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NORMAL") 0))
    (dex-sput-object :self "SINGLE_COLUMN"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "SINGLE_COLUMN") 1))
    (dex-sput-object :self "NARROW_COLUMNS"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NARROW_COLUMNS") 2))
    (dex-sput-object :self "TEXT_AUTOSIZING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "TEXT_AUTOSIZING") 3))
    (let ((%values (dex-new-array "[Landroid/webkit/WebSettings$LayoutAlgorithm;" 4)))
      (dex-aput-object %values 0 (dex-sget-object :self "NORMAL" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "SINGLE_COLUMN" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "NARROW_COLUMNS" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "TEXT_AUTOSIZING" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/webkit/WebSettings$LayoutAlgorithm;" %values))))
(java-class "Landroid/webkit/WebSettings$PluginState;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/webkit/WebSettings.java"
    :outer "Landroid/webkit/WebSettings;")
  (:field "ON" "Landroid/webkit/WebSettings$PluginState;" (:public :static :final :enum))
  (:field "ON_DEMAND" "Landroid/webkit/WebSettings$PluginState;" (:public :static :final :enum))
  (:field "OFF" "Landroid/webkit/WebSettings$PluginState;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/webkit/WebSettings$PluginState;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/webkit/WebSettings$PluginState;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/webkit/WebSettings$PluginState;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/webkit/WebSettings$PluginState;")
        "[Landroid/webkit/WebSettings$PluginState;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/webkit/WebSettings$PluginState;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "ON" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "ON") 0))
    (dex-sput-object :self "ON_DEMAND"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "ON_DEMAND") 1))
    (dex-sput-object :self "OFF" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "OFF") 2))
    (let ((%values (dex-new-array "[Landroid/webkit/WebSettings$PluginState;" 3)))
      (dex-aput-object %values 0 (dex-sget-object :self "ON" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "ON_DEMAND" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "OFF" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/webkit/WebSettings$PluginState;" %values))))
(java-class "Landroid/webkit/WebSettings$RenderPriority;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/webkit/WebSettings.java"
    :outer "Landroid/webkit/WebSettings;")
  (:field "NORMAL" "Landroid/webkit/WebSettings$RenderPriority;" (:public :static :final :enum))
  (:field "HIGH" "Landroid/webkit/WebSettings$RenderPriority;" (:public :static :final :enum))
  (:field "LOW" "Landroid/webkit/WebSettings$RenderPriority;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/webkit/WebSettings$RenderPriority;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/webkit/WebSettings$RenderPriority;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/webkit/WebSettings$RenderPriority;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/webkit/WebSettings$RenderPriority;")
        "[Landroid/webkit/WebSettings$RenderPriority;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/webkit/WebSettings$RenderPriority;" (name)
      (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "NORMAL"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NORMAL") 0))
    (dex-sput-object :self "HIGH" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "HIGH") 1))
    (dex-sput-object :self "LOW" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "LOW") 2))
    (let ((%values (dex-new-array "[Landroid/webkit/WebSettings$RenderPriority;" 3)))
      (dex-aput-object %values 0 (dex-sget-object :self "NORMAL" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "HIGH" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "LOW" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/webkit/WebSettings$RenderPriority;" %values))))
(java-class "Landroid/webkit/WebSettings$ZoomDensity;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/webkit/WebSettings.java"
    :outer "Landroid/webkit/WebSettings;")
  (:field "FAR" "Landroid/webkit/WebSettings$ZoomDensity;" (:public :static :final :enum))
  (:field "MEDIUM" "Landroid/webkit/WebSettings$ZoomDensity;" (:public :static :final :enum))
  (:field "CLOSE" "Landroid/webkit/WebSettings$ZoomDensity;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/webkit/WebSettings$ZoomDensity;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/webkit/WebSettings$ZoomDensity;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/webkit/WebSettings$ZoomDensity;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/webkit/WebSettings$ZoomDensity;")
        "[Landroid/webkit/WebSettings$ZoomDensity;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/webkit/WebSettings$ZoomDensity;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "FAR" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "FAR") 0))
    (dex-sput-object :self "MEDIUM"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "MEDIUM") 1))
    (dex-sput-object :self "CLOSE"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CLOSE") 2))
    (let ((%values (dex-new-array "[Landroid/webkit/WebSettings$ZoomDensity;" 3)))
      (dex-aput-object %values 0 (dex-sget-object :self "FAR" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "MEDIUM" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "CLOSE" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/webkit/WebSettings$ZoomDensity;" %values))))
(java-class "Landroid/webkit/WebSettings$Values;"
  (:super "Landroid/webkit/WebSettings;" :access (:static :final) :source "android/webkit/WebSettings.java"
    :outer "Landroid/webkit/WebSettings;")
  (:field "values" "Ljava/util/HashMap;" (:private :final))
  (:field "userAgent" "Ljava/lang/String;" (:private))
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Landroid/webkit/WebSettings;" "<init>" "()V")
    (java-set-field "values" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "userAgent" "Ljava/lang/String;"
      (dex-invoke-static "Landroid/webkit/WebSettings;" "getDefaultUserAgent"
        "(Landroid/content/Context;)Ljava/lang/String;" 0)))
  (:method "get" "(Ljava/lang/String;Ljava/lang/Object;)Ljava/lang/Object;" (key fallback) (:private)
    (let ((v (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
      (java-return (if (dex-if-nez v) v fallback))))
  (:method "setJavaScriptEnabled" "(Z)V" (flag) (:public :synchronized)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "js")
      (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" flag)))
  (:method "getJavaScriptEnabled" "()Z" () (:public :synchronized)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Boolean;"
                     (dex-invoke-direct this :self "get"
                       "(Ljava/lang/String;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "js")
                       (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 0)))
                   "Ljava/lang/Boolean;" "booleanValue" "()Z")))
  (:method "setDomStorageEnabled" "(Z)V" (flag) (:public :synchronized)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "dom")
      (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" flag)))
  (:method "getDomStorageEnabled" "()Z" () (:public :synchronized)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Boolean;"
                     (dex-invoke-direct this :self "get"
                       "(Ljava/lang/String;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "dom")
                       (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 0)))
                   "Ljava/lang/Boolean;" "booleanValue" "()Z")))
  (:method "setUserAgentString" "(Ljava/lang/String;)V" (ua) (:public :synchronized)
    (java-set-field "userAgent" "Ljava/lang/String;"
      (if (dex-if-nez ua)
        ua
        (dex-invoke-static "Landroid/webkit/WebSettings;" "getDefaultUserAgent"
          "(Landroid/content/Context;)Ljava/lang/String;" 0))))
  (:method "getUserAgentString" "()Ljava/lang/String;" () (:public :synchronized)
    (java-return (java-field "userAgent" "Ljava/lang/String;")))
  (:method "setCacheMode" "(I)V" (mode) (:public :synchronized)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "cache")
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" mode)))
  (:method "getCacheMode" "()I" () (:public :synchronized)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Integer;"
                     (dex-invoke-direct this :self "get"
                       "(Ljava/lang/String;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "cache")
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                         (dex-sget "Landroid/webkit/WebSettings;" "LOAD_DEFAULT" "I")))) "Ljava/lang/Integer;"
                   "intValue" "()I")))
  (:method "setTextZoom" "(I)V" (text-zoom) (:public :synchronized)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "zoom")
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" text-zoom)))
  (:method "getTextZoom" "()I" () (:public :synchronized)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Integer;"
                     (dex-invoke-direct this :self "get"
                       "(Ljava/lang/String;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "zoom")
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 100)))
                   "Ljava/lang/Integer;" "intValue" "()I")))
  (:method "setMixedContentMode" "(I)V" (mode) (:public :synchronized)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "mixed")
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" mode)))
  (:method "getMixedContentMode" "()I" () (:public :synchronized)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Integer;"
                     (dex-invoke-direct this :self "get"
                       "(Ljava/lang/String;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "mixed")
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                         (dex-sget "Landroid/webkit/WebSettings;" "MIXED_CONTENT_NEVER_ALLOW" "I"))))
                   "Ljava/lang/Integer;" "intValue" "()I")))
  (:method "setLayoutAlgorithm" "(Landroid/webkit/WebSettings$LayoutAlgorithm;)V" (l) (:public :synchronized)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "layout") l))
  (:method "getLayoutAlgorithm" "()Landroid/webkit/WebSettings$LayoutAlgorithm;" () (:public :synchronized)
    (java-return (dex-check-cast "Landroid/webkit/WebSettings$LayoutAlgorithm;"
                   (dex-invoke-direct this :self "get"
                     "(Ljava/lang/String;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "layout")
                     (dex-sget-object "Landroid/webkit/WebSettings$LayoutAlgorithm;" "NARROW_COLUMNS"
                       "Landroid/webkit/WebSettings$LayoutAlgorithm;")))))
  (:method "setPluginState" "(Landroid/webkit/WebSettings$PluginState;)V" (state) (:public :synchronized)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "plugins") state))
  (:method "setFlag" "(Ljava/lang/String;Z)V" (name flag) (:public :synchronized)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
      (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" flag)))
  (:method "setValue" "(Ljava/lang/String;I)V" (name value) (:public :synchronized)
    (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value))))
(java-class "Landroid/webkit/WebStorage;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/WebStorage.java")
  (:field "INSTANCE" "Landroid/webkit/WebStorage;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/webkit/WebStorage;" () (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "getOrigins" "(Landroid/webkit/ValueCallback;)V" (callback) (:public)
    (when (dex-if-nez callback)
      (dex-invoke-interface callback "Landroid/webkit/ValueCallback;" "onReceiveValue" "(Ljava/lang/Object;)V"
        (java-new "Ljava/util/HashMap;" "()V"))))
  (:method "getUsageForOrigin" "(Ljava/lang/String;Landroid/webkit/ValueCallback;)V" (origin callback)
      (:public)
    (when (dex-if-nez callback)
      (dex-invoke-interface callback "Landroid/webkit/ValueCallback;" "onReceiveValue" "(Ljava/lang/Object;)V"
        (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" 0))))
  (:method "getQuotaForOrigin" "(Ljava/lang/String;Landroid/webkit/ValueCallback;)V" (origin callback)
      (:public)
    (when (dex-if-nez callback)
      (dex-invoke-interface callback "Landroid/webkit/ValueCallback;" "onReceiveValue" "(Ljava/lang/Object;)V"
        (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" 0))))
  (:method "deleteOrigin" "(Ljava/lang/String;)V" (origin) (:public))
  (:method "deleteAllData" "()V" () (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
(java-class "Landroid/webkit/WebStorage$QuotaUpdater;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/webkit/WebStorage.java" :outer "Landroid/webkit/WebStorage;")
  (:method "updateQuota" "(J)V" (new-quota) (:public :abstract)))
(java-class "Landroid/webkit/WebStorage$Origin;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/webkit/WebStorage.java"
    :outer "Landroid/webkit/WebStorage;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getOrigin" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getQuota" "()J" () (:public) (java-return (dex-int-to-long 0)))
  (:method "getUsage" "()J" () (:public) (java-return (dex-int-to-long 0))))
(java-class "Landroid/webkit/WebView;"
  (:super "Landroid/widget/FrameLayout;" :access (:public) :source "android/webkit/WebView.java")
  (:field "RENDERER_PRIORITY_WAIVED" "I" (:public :static :final) 0)
  (:field "RENDERER_PRIORITY_BOUND" "I" (:public :static :final) 1)
  (:field "RENDERER_PRIORITY_IMPORTANT" "I" (:public :static :final) 2)
  (:field "settings" "Landroid/webkit/WebSettings;" (:private :final))
  (:field "client" "Landroid/webkit/WebViewClient;" (:private))
  (:field "chrome" "Landroid/webkit/WebChromeClient;" (:private))
  (:field "url" "Ljava/lang/String;" (:private))
  (:field "title" "Ljava/lang/String;" (:private))
  (:field "main" "Landroid/os/Handler;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "settings" "Landroid/webkit/WebSettings;"
      (java-new "Landroid/webkit/WebSettings$Values;" "()V"))
    (java-set-field "client" "Landroid/webkit/WebViewClient;"
      (java-new "Landroid/webkit/WebViewClient;" "()V"))
    (java-set-field "main" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
  (:method "setWebContentsDebuggingEnabled" "(Z)V" (enabled) (:public :static))
  (:method "setDataDirectorySuffix" "(Ljava/lang/String;)V" (suffix) (:public :static))
  (:method "findAddress" "(Ljava/lang/String;)Ljava/lang/String;" (addr) (:public :static) (java-return 0))
  (:method "getCurrentWebViewPackage" "()Landroid/content/pm/PackageInfo;" () (:public :static)
    (let ((info (java-new "Landroid/content/pm/PackageInfo;" "()V")))
      (dex-iput-object info "Landroid/content/pm/PackageInfo;" "packageName" "Ljava/lang/String;"
        (dex-const-string "com.android.webview"))
      (dex-iput-object info "Landroid/content/pm/PackageInfo;" "versionName" "Ljava/lang/String;"
        (dex-const-string "136.0.0.0"))
      (dex-invoke-virtual info "Landroid/content/pm/PackageInfo;" "setLongVersionCode" "(J)V" 713600000)
      (java-return info)))
  (:method "clearClientCertPreferences" "(Ljava/lang/Runnable;)V" (on-cleared) (:public :static)
    (when (dex-if-nez on-cleared) (dex-invoke-interface on-cleared "Ljava/lang/Runnable;" "run" "()V")))
  (:method "getSettings" "()Landroid/webkit/WebSettings;" () (:public)
    (java-return (java-field "settings" "Landroid/webkit/WebSettings;")))
  (:method "setWebViewClient" "(Landroid/webkit/WebViewClient;)V" (client) (:public)
    (java-set-field "client" "Landroid/webkit/WebViewClient;"
      (if (dex-if-nez client) client (java-new "Landroid/webkit/WebViewClient;" "()V"))))
  (:method "getWebViewClient" "()Landroid/webkit/WebViewClient;" () (:public)
    (java-return (java-field "client" "Landroid/webkit/WebViewClient;")))
  (:method "setWebChromeClient" "(Landroid/webkit/WebChromeClient;)V" (client) (:public)
    (java-set-field "chrome" "Landroid/webkit/WebChromeClient;" client))
  (:method "getWebChromeClient" "()Landroid/webkit/WebChromeClient;" () (:public)
    (java-return (java-field "chrome" "Landroid/webkit/WebChromeClient;")))
  (:method "loadUrl" "(Ljava/lang/String;)V" (url) (:public)
    (java-set-field "url" "Ljava/lang/String;" url)
    (dex-invoke-virtual (java-field "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-direct :self "lambda$loadUrl$0" "(Ljava/lang/String;)V") this url)))
  (:method "loadUrl" "(Ljava/lang/String;Ljava/util/Map;)V" (url additional-http-headers) (:public)
    (dex-invoke-virtual this :self "loadUrl" "(Ljava/lang/String;)V" url))
  (:method "copyBackForwardList" "()Landroid/webkit/WebBackForwardList;" () (:public)
    (java-return (java-new "Landroid/webkit/WebBackForwardList;" "(Ljava/util/List;I)V"
                   (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;") -1)))
  (:method "canGoBackOrForward" "(I)Z" (steps) (:public) (java-return 0))
  (:method "goBackOrForward" "(I)V" (steps) (:public))
  (:method "saveState" "(Landroid/os/Bundle;)Landroid/webkit/WebBackForwardList;" (out-state) (:public)
    (java-return 0))
  (:method "restoreState" "(Landroid/os/Bundle;)Landroid/webkit/WebBackForwardList;" (in-state) (:public)
    (java-return 0))
  (:method "findAllAsync" "(Ljava/lang/String;)V" (find) (:public))
  (:method "findNext" "(Z)V" (forward) (:public))
  (:method "clearMatches" "()V" () (:public))
  (:method "postWebMessage" "(Landroid/webkit/WebMessage;Landroid/net/Uri;)V" (message target-origin)
      (:public))
  (:method "createWebMessageChannel" "()[Landroid/webkit/WebMessagePort;" () (:public)
    (java-return (dex-new-array "[Landroid/webkit/WebMessagePort;" 0)))
  (:method "getCertificate" "()Landroid/net/http/SslCertificate;" () (:public) (java-return 0))
  (:method "getScale" "()F" () (:public)
    (java-return (dex-iget
                   (dex-invoke-virtual
                     (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                     "Landroid/content/res/Resources;" "getDisplayMetrics" "()Landroid/util/DisplayMetrics;")
                   "Landroid/util/DisplayMetrics;" "density" "F")))
  (:method "getWebViewClassLoader" "()Ljava/lang/ClassLoader;" () (:public :static)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getClassLoader"
                   "()Ljava/lang/ClassLoader;")))
  (:method "getWebViewLooper" "()Landroid/os/Looper;" () (:public)
    (java-return (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))
  (:method "createPrintDocumentAdapter" "(Ljava/lang/String;)Landroid/print/PrintDocumentAdapter;"
      (document-name) (:public)
    (java-return 0))
  (:method "loadData" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V" (data mime-type encoding)
      (:public)
    (dex-invoke-virtual this :self "loadUrl" "(Ljava/lang/String;)V" (dex-const-string "about:blank")))
  (:method "loadDataWithBaseURL"
      "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"
      (base-url data mime-type encoding history-url) (:public)
    (dex-invoke-virtual this :self "loadUrl" "(Ljava/lang/String;)V"
      (if (dex-if-nez base-url) base-url (dex-const-string "about:blank"))))
  (:method "postUrl" "(Ljava/lang/String;[B)V" (url post-data) (:public)
    (dex-invoke-virtual this :self "loadUrl" "(Ljava/lang/String;)V" url))
  (:method "reload" "()V" () (:public)
    (when (dex-if-nez (java-field "url" "Ljava/lang/String;"))
      (dex-invoke-virtual this :self "loadUrl" "(Ljava/lang/String;)V" (java-field "url" "Ljava/lang/String;"))))
  (:method "stopLoading" "()V" () (:public))
  (:method "canGoBack" "()Z" () (:public) (java-return 0))
  (:method "canGoForward" "()Z" () (:public) (java-return 0))
  (:method "goBack" "()V" () (:public))
  (:method "goForward" "()V" () (:public))
  (:method "getUrl" "()Ljava/lang/String;" () (:public) (java-return (java-field "url" "Ljava/lang/String;")))
  (:method "getOriginalUrl" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "url" "Ljava/lang/String;")))
  (:method "getTitle" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "title" "Ljava/lang/String;")))
  (:method "getProgress" "()I" () (:public) (java-return 100))
  (:method "getContentHeight" "()I" () (:public) (java-return 0))
  (:method "evaluateJavascript" "(Ljava/lang/String;Landroid/webkit/ValueCallback;)V" (script result-callback)
      (:public)
    (when (dex-if-nez result-callback)
      (dex-invoke-virtual (java-field "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-static :self "lambda$evaluateJavascript$1" "(Landroid/webkit/ValueCallback;)V")
          result-callback))))
  (:method "addJavascriptInterface" "(Ljava/lang/Object;Ljava/lang/String;)V" (object name) (:public))
  (:method "removeJavascriptInterface" "(Ljava/lang/String;)V" (name) (:public))
  (:method "clearCache" "(Z)V" (include-disk-files) (:public))
  (:method "clearHistory" "()V" () (:public))
  (:method "clearFormData" "()V" () (:public))
  (:method "clearSslPreferences" "()V" () (:public))
  (:method "onPause" "()V" () (:public))
  (:method "onResume" "()V" () (:public))
  (:method "pauseTimers" "()V" () (:public))
  (:method "resumeTimers" "()V" () (:public))
  (:method "destroy" "()V" () (:public))
  (:method "setInitialScale" "(I)V" (scale-in-percent) (:public))
  (:method "setNetworkAvailable" "(Z)V" (network-up) (:public))
  (:method "setDownloadListener" "(Landroid/webkit/DownloadListener;)V" (listener) (:public))
  (:method "setFindListener" "(Landroid/webkit/WebView$FindListener;)V" (listener) (:public))
  (:method "setRendererPriorityPolicy" "(IZ)V" (renderer-requested-priority waived-when-not-visible) (:public))
  (:method "getHitTestResult" "()Landroid/webkit/WebView$HitTestResult;" () (:public)
    (java-return (java-new "Landroid/webkit/WebView$HitTestResult;" "()V")))
  (:method "requestFocusNodeHref" "(Landroid/os/Message;)V" (href-msg) (:public))
  (:method "zoomIn" "()Z" () (:public) (java-return 0))
  (:method "zoomOut" "()Z" () (:public) (java-return 0))
  (:method "flingScroll" "(II)V" (vx vy) (:public))
  (:method "pageUp" "(Z)Z" (top) (:public) (java-return 0))
  (:method "pageDown" "(Z)Z" (bottom) (:public) (java-return 0))
  (:method "startSafeBrowsing" "(Landroid/content/Context;Landroid/webkit/ValueCallback;)V" (context callback)
      (:public :static)
    (when (dex-if-nez callback)
      (dex-invoke-interface callback "Landroid/webkit/ValueCallback;" "onReceiveValue" "(Ljava/lang/Object;)V"
        (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 0))))
  (:method "buildLayer" "()V" () (:public))
  (:method "setScrollContainer" "(Z)V" (is-scroll-container) (:public))
  (:method "onOverScrolled" "(IIZZ)V" (scroll-x scroll-y clamped-x clamped-y) (:protected)
    (dex-invoke-virtual this :self "scrollTo" "(II)V" scroll-x scroll-y))
  (:method "onDraw" "(Landroid/graphics/Canvas;)V" (canvas) (:protected))
  (:method "lambda$loadUrl$0" "(Ljava/lang/String;)V" (url) (:private :synthetic)
    (dex-invoke-virtual (java-field "client" "Landroid/webkit/WebViewClient;")
      "Landroid/webkit/WebViewClient;" "onPageStarted"
      "(Landroid/webkit/WebView;Ljava/lang/String;Landroid/graphics/Bitmap;)V" this url 0)
    (when (dex-if-nez (java-field "chrome" "Landroid/webkit/WebChromeClient;"))
      (dex-invoke-virtual (java-field "chrome" "Landroid/webkit/WebChromeClient;")
        "Landroid/webkit/WebChromeClient;" "onProgressChanged" "(Landroid/webkit/WebView;I)V" this 100))
    (dex-invoke-virtual (java-field "client" "Landroid/webkit/WebViewClient;")
      "Landroid/webkit/WebViewClient;" "onPageFinished" "(Landroid/webkit/WebView;Ljava/lang/String;)V" this
      url))
  (:method "lambda$evaluateJavascript$1" "(Landroid/webkit/ValueCallback;)V" (result-callback)
      (:private :static :synthetic)
    (dex-invoke-interface result-callback "Landroid/webkit/ValueCallback;" "onReceiveValue"
      "(Ljava/lang/Object;)V" (dex-const-string "null"))))
(java-class "Landroid/webkit/WebView$WebViewTransport;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/WebView.java"
    :outer "Landroid/webkit/WebView;")
  (:field "this$0" "Landroid/webkit/WebView;" (:final :synthetic))
  (:field "view" "Landroid/webkit/WebView;" (:private))
  (:method "<init>" "(Landroid/webkit/WebView;)V" (%outer) (:public :constructor)
    (java-set-field "this$0" "Landroid/webkit/WebView;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setWebView" "(Landroid/webkit/WebView;)V" (webview) (:public :synchronized)
    (java-set-field "view" "Landroid/webkit/WebView;" webview))
  (:method "getWebView" "()Landroid/webkit/WebView;" () (:public :synchronized)
    (java-return (java-field "view" "Landroid/webkit/WebView;"))))
(java-class "Landroid/webkit/WebView$HitTestResult;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/webkit/WebView.java"
    :outer "Landroid/webkit/WebView;")
  (:field "UNKNOWN_TYPE" "I" (:public :static :final) 0)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getType" "()I" () (:public) (java-return (dex-sget :self "UNKNOWN_TYPE" "I")))
  (:method "getExtra" "()Ljava/lang/String;" () (:public) (java-return 0)))
(java-class "Landroid/webkit/WebView$FindListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/webkit/WebView.java" :outer "Landroid/webkit/WebView;")
  (:method "onFindResultReceived" "(IIZ)V" (active-match-ordinal number-of-matches is-done-counting)
      (:public :abstract)))
(java-class "Landroid/webkit/WebViewClient;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/WebViewClient.java")
  (:field "ERROR_UNKNOWN" "I" (:public :static :final) -1)
  (:field "ERROR_HOST_LOOKUP" "I" (:public :static :final) -2)
  (:field "ERROR_CONNECT" "I" (:public :static :final) -6)
  (:field "ERROR_TIMEOUT" "I" (:public :static :final) -8)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "shouldOverrideUrlLoading" "(Landroid/webkit/WebView;Ljava/lang/String;)Z" (view url) (:public)
    (java-return 0))
  (:method "shouldOverrideUrlLoading" "(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Z"
      (view request) (:public)
    (java-return (dex-invoke-virtual this :self "shouldOverrideUrlLoading"
                   "(Landroid/webkit/WebView;Ljava/lang/String;)Z" view
                   (dex-invoke-virtual
                     (dex-invoke-interface request "Landroid/webkit/WebResourceRequest;" "getUrl"
                       "()Landroid/net/Uri;") "Landroid/net/Uri;" "toString" "()Ljava/lang/String;"))))
  (:method "onPageStarted" "(Landroid/webkit/WebView;Ljava/lang/String;Landroid/graphics/Bitmap;)V"
      (view url favicon) (:public))
  (:method "onPageFinished" "(Landroid/webkit/WebView;Ljava/lang/String;)V" (view url) (:public))
  (:method "onLoadResource" "(Landroid/webkit/WebView;Ljava/lang/String;)V" (view url) (:public))
  (:method "onPageCommitVisible" "(Landroid/webkit/WebView;Ljava/lang/String;)V" (view url) (:public))
  (:method "shouldInterceptRequest"
      "(Landroid/webkit/WebView;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;" (view url) (:public)
    (java-return 0))
  (:method "shouldInterceptRequest"
      "(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;"
      (view request) (:public)
    (java-return (dex-invoke-virtual this :self "shouldInterceptRequest"
                   "(Landroid/webkit/WebView;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;" view
                   (dex-invoke-virtual
                     (dex-invoke-interface request "Landroid/webkit/WebResourceRequest;" "getUrl"
                       "()Landroid/net/Uri;") "Landroid/net/Uri;" "toString" "()Ljava/lang/String;"))))
  (:method "onReceivedError" "(Landroid/webkit/WebView;ILjava/lang/String;Ljava/lang/String;)V"
      (view error-code description failing-url) (:public))
  (:method "onReceivedError"
      "(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;Landroid/webkit/WebResourceError;)V"
      (view request error) (:public))
  (:method "onReceivedHttpError"
      "(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;Landroid/webkit/WebResourceResponse;)V"
      (view request error-response) (:public))
  (:method "onReceivedSslError"
      "(Landroid/webkit/WebView;Landroid/webkit/SslErrorHandler;Landroid/net/http/SslError;)V"
      (view handler error) (:public)
    (dex-invoke-virtual handler "Landroid/webkit/SslErrorHandler;" "cancel" "()V"))
  (:method "onUnhandledKeyEvent" "(Landroid/webkit/WebView;Landroid/view/KeyEvent;)V" (view event) (:public))
  (:method "shouldOverrideKeyEvent" "(Landroid/webkit/WebView;Landroid/view/KeyEvent;)Z" (view event)
      (:public)
    (java-return 0))
  (:method "doUpdateVisitedHistory" "(Landroid/webkit/WebView;Ljava/lang/String;Z)V" (view url is-reload)
      (:public))
  (:method "onScaleChanged" "(Landroid/webkit/WebView;FF)V" (view old-scale new-scale) (:public))
  (:method "onRenderProcessGone" "(Landroid/webkit/WebView;Landroid/webkit/RenderProcessGoneDetail;)Z"
      (view detail) (:public)
    (java-return 0))
  (:method "onReceivedHttpAuthRequest"
      "(Landroid/webkit/WebView;Landroid/webkit/HttpAuthHandler;Ljava/lang/String;Ljava/lang/String;)V"
      (view handler host realm) (:public)
    (dex-invoke-virtual handler "Landroid/webkit/HttpAuthHandler;" "cancel" "()V")))
(java-class "Landroid/webkit/WebViewDatabase;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/webkit/WebViewDatabase.java")
  (:field "INSTANCE" "Landroid/webkit/WebViewDatabase;" (:private :static :final))
  (:field "auth" "Ljava/util/HashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "auth" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "getInstance" "(Landroid/content/Context;)Landroid/webkit/WebViewDatabase;" (context)
      (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "hasUsernamePassword" "()Z" () (:public) (java-return 0))
  (:method "clearUsernamePassword" "()V" () (:public))
  (:method "hasHttpAuthUsernamePassword" "()Z" () (:public :synchronized)
    (java-return (b2i (not (dex-if-nez (dex-invoke-virtual (java-field "auth" "Ljava/util/HashMap;")
                                         "Ljava/util/HashMap;" "isEmpty" "()Z"))))))
  (:method "clearHttpAuthUsernamePassword" "()V" () (:public :synchronized)
    (dex-invoke-virtual (java-field "auth" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "clear" "()V"))
  (:method "setHttpAuthUsernamePassword"
      "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"
      (host realm username password) (:public :synchronized)
    (dex-check-cast "[Ljava/lang/String;"
      (dex-invoke-virtual (java-field "auth" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (java-string ("Ljava/lang/String;" host) ("Ljava/lang/String;" (dex-const-string (dex-utf16 10)))
          ("Ljava/lang/String;" realm)) (java-array "[Ljava/lang/String;" username password))))
  (:method "getHttpAuthUsernamePassword" "(Ljava/lang/String;Ljava/lang/String;)[Ljava/lang/String;"
      (host realm) (:public :synchronized)
    (let ((v (dex-check-cast "[Ljava/lang/String;"
               (dex-invoke-virtual (java-field "auth" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                 "(Ljava/lang/Object;)Ljava/lang/Object;"
                 (java-string ("Ljava/lang/String;" host)
                   ("Ljava/lang/String;" (dex-const-string (dex-utf16 10))) ("Ljava/lang/String;" realm))))))
      (java-return (if (dex-if-nez v)
                     (dex-check-cast "[Ljava/lang/String;"
                       (dex-invoke-virtual v "[Ljava/lang/String;" "clone" "()Ljava/lang/Object;"))
                     0))))
  (:method "hasFormData" "()Z" () (:public) (java-return 0))
  (:method "clearFormData" "()V" () (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
