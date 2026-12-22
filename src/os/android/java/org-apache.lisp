;;;; org-apache.lisp - Java classes of org-apache, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Lorg/apache/http/Header;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "org/apache/http/Header.java")
  (:method "getName" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getValue" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getElements" "()[Lorg/apache/http/HeaderElement;" () (:public :abstract)))
(java-class "Lorg/apache/http/HeaderElement;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/HeaderElement.java")
  (:method "getName" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getValue" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getParameters" "()[Lorg/apache/http/NameValuePair;" () (:public :abstract))
  (:method "getParameterByName" "(Ljava/lang/String;)Lorg/apache/http/NameValuePair;" (name)
      (:public :abstract))
  (:method "getParameterCount" "()I" () (:public :abstract))
  (:method "getParameter" "(I)Lorg/apache/http/NameValuePair;" (index) (:public :abstract)))
(java-class "Lorg/apache/http/HeaderIterator;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/util/Iterator;") :access (:public :abstract :interface)
    :source "org/apache/http/HeaderIterator.java")
  (:method "hasNext" "()Z" () (:public :abstract))
  (:method "nextHeader" "()Lorg/apache/http/Header;" () (:public :abstract)))
(java-class "Lorg/apache/http/HttpEntity;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/HttpEntity.java")
  (:method "isRepeatable" "()Z" () (:public :abstract))
  (:method "isChunked" "()Z" () (:public :abstract))
  (:method "getContentLength" "()J" () (:public :abstract))
  (:method "getContentType" "()Lorg/apache/http/Header;" () (:public :abstract))
  (:method "getContentEncoding" "()Lorg/apache/http/Header;" () (:public :abstract))
  (:method "getContent" "()Ljava/io/InputStream;" () (:public :abstract))
  (:method "writeTo" "(Ljava/io/OutputStream;)V" (outstream) (:public :abstract))
  (:method "isStreaming" "()Z" () (:public :abstract))
  (:method "consumeContent" "()V" () (:public :abstract)))
(java-class "Lorg/apache/http/HttpEntityEnclosingRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/HttpRequest;")
    :access (:public :abstract :interface) :source "org/apache/http/HttpEntityEnclosingRequest.java")
  (:method "expectContinue" "()Z" () (:public :abstract))
  (:method "setEntity" "(Lorg/apache/http/HttpEntity;)V" (entity) (:public :abstract))
  (:method "getEntity" "()Lorg/apache/http/HttpEntity;" () (:public :abstract)))
(java-class "Lorg/apache/http/HttpException;"
  (:super "Ljava/lang/Exception;" :access (:public) :source "org/apache/http/HttpException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;)V" message))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (message cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
      message cause)))
(java-class "Lorg/apache/http/HttpHost;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public :final)
    :source "org/apache/http/HttpHost.java")
  (:field "DEFAULT_SCHEME_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http"))
  (:field "hostname" "Ljava/lang/String;" (:private :final))
  (:field "schemeName" "Ljava/lang/String;" (:private :final))
  (:field "port" "I" (:private :final))
  (:method "<init>" "(Ljava/lang/String;ILjava/lang/String;)V" (hostname port scheme) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz hostname)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Host name may not be null"))))
    (java-set-field "hostname" "Ljava/lang/String;" hostname)
    (java-set-field "port" "I" port)
    (java-set-field "schemeName" "Ljava/lang/String;"
      (if (dex-if-nez scheme)
        (dex-invoke-virtual scheme "Ljava/lang/String;" "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
          (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;"))
        (dex-sget-object :self "DEFAULT_SCHEME_NAME" "Ljava/lang/String;"))))
  (:method "<init>" "(Ljava/lang/String;I)V" (hostname port) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;ILjava/lang/String;)V" hostname port 0))
  (:method "<init>" "(Ljava/lang/String;)V" (hostname) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;ILjava/lang/String;)V" hostname -1 0))
  (:method "<init>" "(Lorg/apache/http/HttpHost;)V" (httphost) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;ILjava/lang/String;)V"
      (dex-iget-object httphost :self "hostname" "Ljava/lang/String;") (dex-iget httphost :self "port" "I")
      (dex-iget-object httphost :self "schemeName" "Ljava/lang/String;")))
  (:method "getHostName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "hostname" "Ljava/lang/String;")))
  (:method "getPort" "()I" () (:public) (java-return (java-field "port" "I")))
  (:method "getSchemeName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "schemeName" "Ljava/lang/String;")))
  (:method "toURI" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("Ljava/lang/String;" (java-field "schemeName" "Ljava/lang/String;")) "://"
                   ("Ljava/lang/String;" (dex-invoke-virtual this :self "toHostString" "()Ljava/lang/String;")))))
  (:method "toHostString" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-ne (java-field "port" "I") -1)
                   (java-string ("Ljava/lang/String;" (java-field "hostname" "Ljava/lang/String;")) ":"
                     ("I" (java-field "port" "I")))
                   (java-field "hostname" "Ljava/lang/String;"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual this :self "toURI" "()Ljava/lang/String;")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((h 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (java-instance h :self o)
                                (dex-if-nez (dex-invoke-virtual (java-field "hostname" "Ljava/lang/String;")
                                              "Ljava/lang/String;" "equalsIgnoreCase" "(Ljava/lang/String;)Z"
                                              (dex-iget-object h :self "hostname" "Ljava/lang/String;"))))
                              (dex-if-eq (java-field "port" "I") (dex-iget h :self "port" "I")))
                            (dex-if-nez (dex-invoke-virtual (java-field "schemeName" "Ljava/lang/String;")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                          (dex-iget-object h :self "schemeName" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-xor-int
                   (dex-xor-int
                     (dex-invoke-virtual
                       (dex-invoke-virtual (java-field "hostname" "Ljava/lang/String;") "Ljava/lang/String;"
                         "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
                         (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;"))
                       "Ljava/lang/String;" "hashCode" "()I") (java-field "port" "I"))
                   (dex-invoke-virtual (java-field "schemeName" "Ljava/lang/String;") "Ljava/lang/String;"
                     "hashCode" "()I"))))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
(java-class "Lorg/apache/http/HttpMessage;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/HttpMessage.java")
  (:method "getProtocolVersion" "()Lorg/apache/http/ProtocolVersion;" () (:public :abstract))
  (:method "containsHeader" "(Ljava/lang/String;)Z" (name) (:public :abstract))
  (:method "getHeaders" "(Ljava/lang/String;)[Lorg/apache/http/Header;" (name) (:public :abstract))
  (:method "getFirstHeader" "(Ljava/lang/String;)Lorg/apache/http/Header;" (name) (:public :abstract))
  (:method "getLastHeader" "(Ljava/lang/String;)Lorg/apache/http/Header;" (name) (:public :abstract))
  (:method "getAllHeaders" "()[Lorg/apache/http/Header;" () (:public :abstract))
  (:method "addHeader" "(Lorg/apache/http/Header;)V" (header) (:public :abstract))
  (:method "addHeader" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:public :abstract))
  (:method "setHeader" "(Lorg/apache/http/Header;)V" (header) (:public :abstract))
  (:method "setHeader" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:public :abstract))
  (:method "setHeaders" "([Lorg/apache/http/Header;)V" (headers) (:public :abstract))
  (:method "removeHeader" "(Lorg/apache/http/Header;)V" (header) (:public :abstract))
  (:method "removeHeaders" "(Ljava/lang/String;)V" (name) (:public :abstract))
  (:method "headerIterator" "()Lorg/apache/http/HeaderIterator;" () (:public :abstract))
  (:method "headerIterator" "(Ljava/lang/String;)Lorg/apache/http/HeaderIterator;" (name) (:public :abstract))
  (:method "getParams" "()Lorg/apache/http/params/HttpParams;" () (:public :abstract))
  (:method "setParams" "(Lorg/apache/http/params/HttpParams;)V" (params) (:public :abstract)))
(java-class "Lorg/apache/http/HttpRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/HttpMessage;")
    :access (:public :abstract :interface) :source "org/apache/http/HttpRequest.java")
  (:method "getRequestLine" "()Lorg/apache/http/RequestLine;" () (:public :abstract)))
(java-class "Lorg/apache/http/HttpRequestInterceptor;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/HttpRequestInterceptor.java")
  (:method "process" "(Lorg/apache/http/HttpRequest;Lorg/apache/http/protocol/HttpContext;)V"
      (request context) (:public :abstract)))
(java-class "Lorg/apache/http/HttpResponse;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/HttpMessage;")
    :access (:public :abstract :interface) :source "org/apache/http/HttpResponse.java")
  (:method "getStatusLine" "()Lorg/apache/http/StatusLine;" () (:public :abstract))
  (:method "setStatusLine" "(Lorg/apache/http/StatusLine;)V" (statusline) (:public :abstract))
  (:method "setStatusLine" "(Lorg/apache/http/ProtocolVersion;I)V" (ver code) (:public :abstract))
  (:method "setStatusLine" "(Lorg/apache/http/ProtocolVersion;ILjava/lang/String;)V" (ver code reason)
      (:public :abstract))
  (:method "setStatusCode" "(I)V" (code) (:public :abstract))
  (:method "setReasonPhrase" "(Ljava/lang/String;)V" (reason) (:public :abstract))
  (:method "getEntity" "()Lorg/apache/http/HttpEntity;" () (:public :abstract))
  (:method "setEntity" "(Lorg/apache/http/HttpEntity;)V" (entity) (:public :abstract))
  (:method "getLocale" "()Ljava/util/Locale;" () (:public :abstract))
  (:method "setLocale" "(Ljava/util/Locale;)V" (loc) (:public :abstract)))
(java-class "Lorg/apache/http/HttpResponseInterceptor;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/HttpResponseInterceptor.java")
  (:method "process" "(Lorg/apache/http/HttpResponse;Lorg/apache/http/protocol/HttpContext;)V"
      (response context) (:public :abstract)))
(java-class "Lorg/apache/http/HttpStatus;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/HttpStatus.java")
  (:field "SC_CONTINUE" "I" (:public :static :final) 100)
  (:field "SC_OK" "I" (:public :static :final) 200)
  (:field "SC_CREATED" "I" (:public :static :final) 201)
  (:field "SC_ACCEPTED" "I" (:public :static :final) 202)
  (:field "SC_NO_CONTENT" "I" (:public :static :final) 204)
  (:field "SC_PARTIAL_CONTENT" "I" (:public :static :final) 206)
  (:field "SC_MULTIPLE_CHOICES" "I" (:public :static :final) 300)
  (:field "SC_MOVED_PERMANENTLY" "I" (:public :static :final) 301)
  (:field "SC_MOVED_TEMPORARILY" "I" (:public :static :final) 302)
  (:field "SC_SEE_OTHER" "I" (:public :static :final) 303)
  (:field "SC_NOT_MODIFIED" "I" (:public :static :final) 304)
  (:field "SC_TEMPORARY_REDIRECT" "I" (:public :static :final) 307)
  (:field "SC_BAD_REQUEST" "I" (:public :static :final) 400)
  (:field "SC_UNAUTHORIZED" "I" (:public :static :final) 401)
  (:field "SC_FORBIDDEN" "I" (:public :static :final) 403)
  (:field "SC_NOT_FOUND" "I" (:public :static :final) 404)
  (:field "SC_REQUEST_TIMEOUT" "I" (:public :static :final) 408)
  (:field "SC_INTERNAL_SERVER_ERROR" "I" (:public :static :final) 500)
  (:field "SC_NOT_IMPLEMENTED" "I" (:public :static :final) 501)
  (:field "SC_BAD_GATEWAY" "I" (:public :static :final) 502)
  (:field "SC_SERVICE_UNAVAILABLE" "I" (:public :static :final) 503)
  (:field "SC_GATEWAY_TIMEOUT" "I" (:public :static :final) 504))
(java-class "Lorg/apache/http/HttpVersion;"
  (:super "Lorg/apache/http/ProtocolVersion;" :access (:public :final)
    :source "org/apache/http/HttpVersion.java")
  (:field "HTTP" "Ljava/lang/String;" (:public :static :final) (dex-const-string "HTTP"))
  (:field "HTTP_0_9" "Lorg/apache/http/HttpVersion;" (:public :static :final))
  (:field "HTTP_1_0" "Lorg/apache/http/HttpVersion;" (:public :static :final))
  (:field "HTTP_1_1" "Lorg/apache/http/HttpVersion;" (:public :static :final))
  (:method "<init>" "(II)V" (major minor) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/ProtocolVersion;" "<init>" "(Ljava/lang/String;II)V"
      (dex-sget-object :self "HTTP" "Ljava/lang/String;") major minor))
  (:method "forVersion" "(II)Lorg/apache/http/ProtocolVersion;" (major minor) (:public)
    (java-return (if (and
                       (dex-if-eq major (dex-iget this "Lorg/apache/http/ProtocolVersion;" "major" "I"))
                       (dex-if-eq minor (dex-iget this "Lorg/apache/http/ProtocolVersion;" "minor" "I")))
                   this
                   (java-new :self "(II)V" major minor))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "HTTP_0_9" :self (java-new :self "(II)V" 0 9))
    (dex-sput-object :self "HTTP_1_0" :self (java-new :self "(II)V" 1 0))
    (dex-sput-object :self "HTTP_1_1" :self (java-new :self "(II)V" 1 1))))
(java-class "Lorg/apache/http/NameValuePair;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/NameValuePair.java")
  (:method "getName" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getValue" "()Ljava/lang/String;" () (:public :abstract)))
(java-class "Lorg/apache/http/NoHttpResponseException;"
  (:super "Ljava/io/IOException;" :access (:public) :source "org/apache/http/NoHttpResponseException.java")
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Ljava/io/IOException;" "<init>" "(Ljava/lang/String;)V" message)))
(java-class "Lorg/apache/http/ParseException;"
  (:super "Ljava/lang/RuntimeException;" :access (:public) :source "org/apache/http/ParseException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "(Ljava/lang/String;)V" message)))
(java-class "Lorg/apache/http/ProtocolException;"
  (:super "Lorg/apache/http/HttpException;" :access (:public) :source "org/apache/http/ProtocolException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/HttpException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/HttpException;" "<init>" "(Ljava/lang/String;)V" message))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (message cause) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/HttpException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" message cause)))
(java-class "Lorg/apache/http/ProtocolVersion;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/io/Serializable;" "Ljava/lang/Cloneable;")
    :access (:public) :source "org/apache/http/ProtocolVersion.java")
  (:field "protocol" "Ljava/lang/String;" (:protected :final))
  (:field "major" "I" (:protected :final))
  (:field "minor" "I" (:protected :final))
  (:method "<init>" "(Ljava/lang/String;II)V" (protocol major minor) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz protocol)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Protocol name may not be null"))))
    (java-set-field "protocol" "Ljava/lang/String;" protocol)
    (java-set-field "major" "I" major)
    (java-set-field "minor" "I" minor))
  (:method "getProtocol" "()Ljava/lang/String;" () (:public :final)
    (java-return (java-field "protocol" "Ljava/lang/String;")))
  (:method "getMajor" "()I" () (:public :final) (java-return (java-field "major" "I")))
  (:method "getMinor" "()I" () (:public :final) (java-return (java-field "minor" "I")))
  (:method "forVersion" "(II)Lorg/apache/http/ProtocolVersion;" (major minor) (:public)
    (java-return (if (and
                       (dex-if-eq major (java-field "major" "I"))
                       (dex-if-eq minor (java-field "minor" "I")))
                   this
                   (java-new :self "(Ljava/lang/String;II)V" (java-field "protocol" "Ljava/lang/String;")
                     major minor))))
  (:method "hashCode" "()I" () (:public :final)
    (java-return (dex-xor-int
                   (dex-xor-int
                     (dex-invoke-virtual (java-field "protocol" "Ljava/lang/String;") "Ljava/lang/String;"
                       "hashCode" "()I") (dex-mul-int (java-field "major" "I") 100000))
                   (java-field "minor" "I"))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((v 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (java-instance v :self o)
                                (dex-if-nez (dex-invoke-virtual (java-field "protocol" "Ljava/lang/String;")
                                              "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                              (dex-iget-object v :self "protocol" "Ljava/lang/String;"))))
                              (dex-if-eq (java-field "major" "I") (dex-iget v :self "major" "I")))
                            (dex-if-eq (java-field "minor" "I") (dex-iget v :self "minor" "I"))))))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("Ljava/lang/String;" (java-field "protocol" "Ljava/lang/String;")) ("C" 47)
                   ("I" (java-field "major" "I")) ("C" 46) ("I" (java-field "minor" "I")))))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
(java-class "Lorg/apache/http/RequestLine;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/RequestLine.java")
  (:method "getMethod" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getProtocolVersion" "()Lorg/apache/http/ProtocolVersion;" () (:public :abstract))
  (:method "getUri" "()Ljava/lang/String;" () (:public :abstract)))
(java-class "Lorg/apache/http/StatusLine;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/StatusLine.java")
  (:method "getProtocolVersion" "()Lorg/apache/http/ProtocolVersion;" () (:public :abstract))
  (:method "getStatusCode" "()I" () (:public :abstract))
  (:method "getReasonPhrase" "()Ljava/lang/String;" () (:public :abstract)))
(java-class "Lorg/apache/http/auth/AuthScope;"
  (:super "Ljava/lang/Object;" :access (:public) :source "org/apache/http/auth/AuthScope.java")
  (:field "ANY_HOST" "Ljava/lang/String;" (:public :static :final))
  (:field "ANY_REALM" "Ljava/lang/String;" (:public :static :final))
  (:field "ANY_SCHEME" "Ljava/lang/String;" (:public :static :final))
  (:field "ANY_PORT" "I" (:public :static :final) -1)
  (:field "ANY" "Lorg/apache/http/auth/AuthScope;" (:public :static :final))
  (:field "scheme" "Ljava/lang/String;" (:private :final))
  (:field "realm" "Ljava/lang/String;" (:private :final))
  (:field "host" "Ljava/lang/String;" (:private :final))
  (:field "port" "I" (:private :final))
  (:method "<init>" "(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;)V" (host port realm scheme)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "host" "Ljava/lang/String;"
      (if (dex-if-nez host)
        (dex-invoke-virtual host "Ljava/lang/String;" "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
          (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;"))
        0))
    (java-set-field "port" "I" (if (dex-if-ltz port) (dex-sget :self "ANY_PORT" "I") port))
    (java-set-field "realm" "Ljava/lang/String;" realm)
    (java-set-field "scheme" "Ljava/lang/String;"
      (if (dex-if-nez scheme)
        (dex-invoke-virtual scheme "Ljava/lang/String;" "toUpperCase" "(Ljava/util/Locale;)Ljava/lang/String;"
          (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;"))
        0)))
  (:method "<init>" "(Ljava/lang/String;ILjava/lang/String;)V" (host port realm) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;)V" host
      port realm (dex-sget-object :self "ANY_SCHEME" "Ljava/lang/String;")))
  (:method "<init>" "(Ljava/lang/String;I)V" (host port) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;)V" host
      port (dex-sget-object :self "ANY_REALM" "Ljava/lang/String;")
      (dex-sget-object :self "ANY_SCHEME" "Ljava/lang/String;")))
  (:method "<init>" "(Lorg/apache/http/auth/AuthScope;)V" (authscope) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;)V"
      (dex-iget-object authscope :self "host" "Ljava/lang/String;") (dex-iget authscope :self "port" "I")
      (dex-iget-object authscope :self "realm" "Ljava/lang/String;")
      (dex-iget-object authscope :self "scheme" "Ljava/lang/String;")))
  (:method "getHost" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "host" "Ljava/lang/String;")))
  (:method "getPort" "()I" () (:public) (java-return (java-field "port" "I")))
  (:method "getRealm" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "realm" "Ljava/lang/String;")))
  (:method "getScheme" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "scheme" "Ljava/lang/String;")))
  (:method "match" "(Lorg/apache/http/auth/AuthScope;)I" (that) (:public)
    (let ((factor 0))
      (if (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                        "(Ljava/lang/Object;Ljava/lang/Object;)Z" (java-field "scheme" "Ljava/lang/String;")
                        (dex-iget-object that :self "scheme" "Ljava/lang/String;")))
        (setq factor (dex-add-int factor 1))
        (when (and
                (dex-if-nez (java-field "scheme" "Ljava/lang/String;"))
                (dex-if-nez (dex-iget-object that :self "scheme" "Ljava/lang/String;")))
          (java-return -1)))
      (if (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                        "(Ljava/lang/Object;Ljava/lang/Object;)Z" (java-field "realm" "Ljava/lang/String;")
                        (dex-iget-object that :self "realm" "Ljava/lang/String;")))
        (setq factor (dex-add-int factor 2))
        (when (and
                (dex-if-nez (java-field "realm" "Ljava/lang/String;"))
                (dex-if-nez (dex-iget-object that :self "realm" "Ljava/lang/String;")))
          (java-return -1)))
      (if (dex-if-eq (java-field "port" "I") (dex-iget that :self "port" "I"))
        (setq factor (dex-add-int factor 4))
        (when (and
                (dex-if-ne (java-field "port" "I") (dex-sget :self "ANY_PORT" "I"))
                (dex-if-ne (dex-iget that :self "port" "I") (dex-sget :self "ANY_PORT" "I")))
          (java-return -1)))
      (if (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                        "(Ljava/lang/Object;Ljava/lang/Object;)Z" (java-field "host" "Ljava/lang/String;")
                        (dex-iget-object that :self "host" "Ljava/lang/String;")))
        (setq factor (dex-add-int factor 8))
        (when (and
                (dex-if-nez (java-field "host" "Ljava/lang/String;"))
                (dex-if-nez (dex-iget-object that :self "host" "Ljava/lang/String;")))
          (java-return -1)))
      (java-return factor)))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (and
                                  (java-instance a :self o)
                                  (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                                "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                                (java-field "host" "Ljava/lang/String;")
                                                (dex-iget-object a :self "host" "Ljava/lang/String;"))))
                                (dex-if-eq (java-field "port" "I") (dex-iget a :self "port" "I")))
                              (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                            "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                            (java-field "realm" "Ljava/lang/String;")
                                            (dex-iget-object a :self "realm" "Ljava/lang/String;"))))
                            (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                          "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                          (java-field "scheme" "Ljava/lang/String;")
                                          (dex-iget-object a :self "scheme" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hash" "([Ljava/lang/Object;)I"
                   (java-array "[Ljava/lang/Object;" (java-field "host" "Ljava/lang/String;")
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                       (java-field "port" "I")) (java-field "realm" "Ljava/lang/String;")
                     (java-field "scheme" "Ljava/lang/String;")))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "ANY_HOST" "Ljava/lang/String;" 0)
    (dex-sput-object :self "ANY_REALM" "Ljava/lang/String;" 0)
    (dex-sput-object :self "ANY_SCHEME" "Ljava/lang/String;" 0)
    (dex-sput-object :self "ANY"
      :self (java-new :self "(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;)V"
              (dex-sget-object :self "ANY_HOST" "Ljava/lang/String;") (dex-sget :self "ANY_PORT" "I")
              (dex-sget-object :self "ANY_REALM" "Ljava/lang/String;")
              (dex-sget-object :self "ANY_SCHEME" "Ljava/lang/String;")))))
(java-class "Lorg/apache/http/auth/Credentials;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/auth/Credentials.java")
  (:method "getUserPrincipal" "()Ljava/security/Principal;" () (:public :abstract))
  (:method "getPassword" "()Ljava/lang/String;" () (:public :abstract)))
(java-class "Lorg/apache/http/auth/UsernamePasswordCredentials;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/auth/Credentials;") :access (:public)
    :source "org/apache/http/auth/UsernamePasswordCredentials.java")
  (:field "userName" "Ljava/lang/String;" (:private :final))
  (:field "password" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (user-name password) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz user-name)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Username may not be null"))))
    (java-set-field "userName" "Ljava/lang/String;" user-name)
    (java-set-field "password" "Ljava/lang/String;" password))
  (:method "<init>" "(Ljava/lang/String;)V" (username-password) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (let ((colon (dex-invoke-virtual username-password "Ljava/lang/String;" "indexOf" "(I)I" 58)))
      (java-set-field "userName" "Ljava/lang/String;"
        (if (dex-if-gez colon)
          (dex-invoke-virtual username-password "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0
            colon)
          username-password))
      (java-set-field "password" "Ljava/lang/String;"
        (if (dex-if-gez colon)
          (dex-invoke-virtual username-password "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
            (dex-add-int colon 1))
          0))))
  (:method "getUserName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "userName" "Ljava/lang/String;")))
  (:method "getUserPrincipal" "()Ljava/security/Principal;" () (:public)
    (java-return (dex-invoke-custom "Ljava/security/Principal;" "getName" "()Ljava/lang/String;"
                   (:invoke-direct :self "lambda$getUserPrincipal$0" "()Ljava/lang/String;") this)))
  (:method "getPassword" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "password" "Ljava/lang/String;")))
  (:method "lambda$getUserPrincipal$0" "()Ljava/lang/String;" () (:private :synthetic)
    (java-return (java-field "userName" "Ljava/lang/String;"))))
(java-class "Lorg/apache/http/client/ClientProtocolException;"
  (:super "Ljava/io/IOException;" :access (:public)
    :source "org/apache/http/client/ClientProtocolException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/io/IOException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (s) (:public :constructor)
    (dex-invoke-direct this "Ljava/io/IOException;" "<init>" "(Ljava/lang/String;)V" s))
  (:method "<init>" "(Ljava/lang/Throwable;)V" (cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/io/IOException;" "<init>" "(Ljava/lang/Throwable;)V" cause))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (message cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/io/IOException;" "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
      message cause)))
(java-class "Lorg/apache/http/client/CookieStore;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/client/CookieStore.java")
  (:method "addCookie" "(Lorg/apache/http/cookie/Cookie;)V" (cookie) (:public :abstract))
  (:method "getCookies" "()Ljava/util/List;" () (:public :abstract))
  (:method "clearExpired" "(Ljava/util/Date;)Z" (date) (:public :abstract))
  (:method "clear" "()V" () (:public :abstract)))
(java-class "Lorg/apache/http/client/CredentialsProvider;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/client/CredentialsProvider.java")
  (:method "setCredentials" "(Lorg/apache/http/auth/AuthScope;Lorg/apache/http/auth/Credentials;)V"
      (authscope credentials) (:public :abstract))
  (:method "getCredentials" "(Lorg/apache/http/auth/AuthScope;)Lorg/apache/http/auth/Credentials;" (authscope)
      (:public :abstract))
  (:method "clear" "()V" () (:public :abstract)))
(java-class "Lorg/apache/http/client/HttpClient;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/client/HttpClient.java")
  (:method "getParams" "()Lorg/apache/http/params/HttpParams;" () (:public :abstract))
  (:method "getConnectionManager" "()Lorg/apache/http/conn/ClientConnectionManager;" () (:public :abstract))
  (:method "execute" "(Lorg/apache/http/client/methods/HttpUriRequest;)Lorg/apache/http/HttpResponse;"
      (request) (:public :abstract))
  (:method "execute"
      "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/protocol/HttpContext;)Lorg/apache/http/HttpResponse;"
      (request context) (:public :abstract))
  (:method "execute" "(Lorg/apache/http/HttpHost;Lorg/apache/http/HttpRequest;)Lorg/apache/http/HttpResponse;"
      (target request) (:public :abstract))
  (:method "execute"
      "(Lorg/apache/http/HttpHost;Lorg/apache/http/HttpRequest;Lorg/apache/http/protocol/HttpContext;)Lorg/apache/http/HttpResponse;"
      (target request context) (:public :abstract))
  (:method "execute"
      "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/client/ResponseHandler;)Ljava/lang/Object;"
      (request response-handler) (:public :abstract))
  (:method "execute"
      "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/client/ResponseHandler;Lorg/apache/http/protocol/HttpContext;)Ljava/lang/Object;"
      (request response-handler context) (:public :abstract)))
(java-class "Lorg/apache/http/client/HttpRequestRetryHandler;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/client/HttpRequestRetryHandler.java")
  (:method "retryRequest" "(Ljava/io/IOException;ILorg/apache/http/protocol/HttpContext;)Z"
      (exception execution-count context) (:public :abstract)))
(java-class "Lorg/apache/http/client/HttpResponseException;"
  (:super "Lorg/apache/http/client/ClientProtocolException;" :access (:public)
    :source "org/apache/http/client/HttpResponseException.java")
  (:field "statusCode" "I" (:private :final))
  (:method "<init>" "(ILjava/lang/String;)V" (status-code s) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/ClientProtocolException;" "<init>"
      "(Ljava/lang/String;)V" s)
    (java-set-field "statusCode" "I" status-code))
  (:method "getStatusCode" "()I" () (:public) (java-return (java-field "statusCode" "I"))))
(java-class "Lorg/apache/http/client/RedirectHandler;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/client/RedirectHandler.java")
  (:method "isRedirectRequested" "(Lorg/apache/http/HttpResponse;Lorg/apache/http/protocol/HttpContext;)Z"
      (response context) (:public :abstract))
  (:method "getLocationURI"
      "(Lorg/apache/http/HttpResponse;Lorg/apache/http/protocol/HttpContext;)Ljava/net/URI;"
      (response context) (:public :abstract)))
(java-class "Lorg/apache/http/client/ResponseHandler;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/client/ResponseHandler.java")
  (:method "handleResponse" "(Lorg/apache/http/HttpResponse;)Ljava/lang/Object;" (response)
      (:public :abstract)))
(java-class "Lorg/apache/http/client/entity/UrlEncodedFormEntity;"
  (:super "Lorg/apache/http/entity/StringEntity;" :access (:public)
    :source "org/apache/http/client/entity/UrlEncodedFormEntity.java")
  (:method "<init>" "(Ljava/util/List;Ljava/lang/String;)V" (parameters encoding) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/entity/StringEntity;" "<init>"
      "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-invoke-static "Lorg/apache/http/client/utils/URLEncodedUtils;" "format"
        "(Ljava/util/List;Ljava/lang/String;)Ljava/lang/String;" parameters encoding) encoding)
    (dex-invoke-virtual this :self "setContentType" "(Ljava/lang/String;)V"
      (java-string "application/x-www-form-urlencoded"
        ("Ljava/lang/String;" (if (dex-if-nez encoding)
                                (java-string "; charset=" ("Ljava/lang/String;" encoding))
                                (dex-const-string ""))))))
  (:method "<init>" "(Ljava/util/List;)V" (parameters) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/util/List;Ljava/lang/String;)V" parameters
      (dex-const-string "ISO-8859-1"))))
(java-class "Lorg/apache/http/client/methods/AbortableHttpRequest;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/client/methods/AbortableHttpRequest.java")
  (:method "abort" "()V" () (:public :abstract)))
(java-class "Lorg/apache/http/client/methods/HttpDelete;"
  (:super "Lorg/apache/http/client/methods/HttpRequestBase;" :access (:public)
    :source "org/apache/http/client/methods/HttpDelete.java")
  (:field "METHOD_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "DELETE"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V"))
  (:method "<init>" "(Ljava/net/URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V" uri))
  (:method "<init>" "(Ljava/lang/String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V"
      (dex-invoke-static "Ljava/net/URI;" "create" "(Ljava/lang/String;)Ljava/net/URI;" uri)))
  (:method "getMethod" "()Ljava/lang/String;" () (:public)
    (java-return (dex-sget-object :self "METHOD_NAME" "Ljava/lang/String;"))))
(java-class "Lorg/apache/http/client/methods/HttpEntityEnclosingRequestBase;"
  (:super "Lorg/apache/http/client/methods/HttpRequestBase;"
    :interfaces ("Lorg/apache/http/HttpEntityEnclosingRequest;") :access (:public :abstract)
    :source "org/apache/http/client/methods/HttpEntityEnclosingRequestBase.java")
  (:field "entity" "Lorg/apache/http/HttpEntity;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V"))
  (:method "getEntity" "()Lorg/apache/http/HttpEntity;" () (:public)
    (java-return (java-field "entity" "Lorg/apache/http/HttpEntity;")))
  (:method "setEntity" "(Lorg/apache/http/HttpEntity;)V" (entity) (:public)
    (java-set-field "entity" "Lorg/apache/http/HttpEntity;" entity))
  (:method "expectContinue" "()Z" () (:public)
    (let ((expect (dex-invoke-virtual this :self "getFirstHeader"
                    "(Ljava/lang/String;)Lorg/apache/http/Header;" (dex-const-string "Expect"))))
      (java-return (b2i (and
                          (dex-if-nez expect)
                          (dex-if-nez (dex-invoke-virtual (dex-const-string "100-continue")
                                        "Ljava/lang/String;" "equalsIgnoreCase" "(Ljava/lang/String;)Z"
                                        (dex-invoke-interface expect "Lorg/apache/http/Header;" "getValue"
                                          "()Ljava/lang/String;")))))))))
(java-class "Lorg/apache/http/client/methods/HttpGet;"
  (:super "Lorg/apache/http/client/methods/HttpRequestBase;" :access (:public)
    :source "org/apache/http/client/methods/HttpGet.java")
  (:field "METHOD_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "GET"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V"))
  (:method "<init>" "(Ljava/net/URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V" uri))
  (:method "<init>" "(Ljava/lang/String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V"
      (dex-invoke-static "Ljava/net/URI;" "create" "(Ljava/lang/String;)Ljava/net/URI;" uri)))
  (:method "getMethod" "()Ljava/lang/String;" () (:public)
    (java-return (dex-sget-object :self "METHOD_NAME" "Ljava/lang/String;"))))
(java-class "Lorg/apache/http/client/methods/HttpHead;"
  (:super "Lorg/apache/http/client/methods/HttpRequestBase;" :access (:public)
    :source "org/apache/http/client/methods/HttpHead.java")
  (:field "METHOD_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "HEAD"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V"))
  (:method "<init>" "(Ljava/net/URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V" uri))
  (:method "<init>" "(Ljava/lang/String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V"
      (dex-invoke-static "Ljava/net/URI;" "create" "(Ljava/lang/String;)Ljava/net/URI;" uri)))
  (:method "getMethod" "()Ljava/lang/String;" () (:public)
    (java-return (dex-sget-object :self "METHOD_NAME" "Ljava/lang/String;"))))
(java-class "Lorg/apache/http/client/methods/HttpOptions;"
  (:super "Lorg/apache/http/client/methods/HttpRequestBase;" :access (:public)
    :source "org/apache/http/client/methods/HttpOptions.java")
  (:field "METHOD_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "OPTIONS"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V"))
  (:method "<init>" "(Ljava/net/URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V" uri))
  (:method "<init>" "(Ljava/lang/String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V"
      (dex-invoke-static "Ljava/net/URI;" "create" "(Ljava/lang/String;)Ljava/net/URI;" uri)))
  (:method "getMethod" "()Ljava/lang/String;" () (:public)
    (java-return (dex-sget-object :self "METHOD_NAME" "Ljava/lang/String;"))))
(java-class "Lorg/apache/http/client/methods/HttpPost;"
  (:super "Lorg/apache/http/client/methods/HttpEntityEnclosingRequestBase;" :access (:public)
    :source "org/apache/http/client/methods/HttpPost.java")
  (:field "METHOD_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "POST"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpEntityEnclosingRequestBase;" "<init>" "()V"))
  (:method "<init>" "(Ljava/net/URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpEntityEnclosingRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V" uri))
  (:method "<init>" "(Ljava/lang/String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpEntityEnclosingRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V"
      (dex-invoke-static "Ljava/net/URI;" "create" "(Ljava/lang/String;)Ljava/net/URI;" uri)))
  (:method "getMethod" "()Ljava/lang/String;" () (:public)
    (java-return (dex-sget-object :self "METHOD_NAME" "Ljava/lang/String;"))))
(java-class "Lorg/apache/http/client/methods/HttpPut;"
  (:super "Lorg/apache/http/client/methods/HttpEntityEnclosingRequestBase;" :access (:public)
    :source "org/apache/http/client/methods/HttpPut.java")
  (:field "METHOD_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "PUT"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpEntityEnclosingRequestBase;" "<init>" "()V"))
  (:method "<init>" "(Ljava/net/URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpEntityEnclosingRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V" uri))
  (:method "<init>" "(Ljava/lang/String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpEntityEnclosingRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V"
      (dex-invoke-static "Ljava/net/URI;" "create" "(Ljava/lang/String;)Ljava/net/URI;" uri)))
  (:method "getMethod" "()Ljava/lang/String;" () (:public)
    (java-return (dex-sget-object :self "METHOD_NAME" "Ljava/lang/String;"))))
(java-class "Lorg/apache/http/client/methods/HttpRequestBase;"
  (:super "Lorg/apache/http/message/AbstractHttpMessage;"
    :interfaces
    ("Lorg/apache/http/client/methods/HttpUriRequest;" "Lorg/apache/http/client/methods/AbortableHttpRequest;"
      "Ljava/lang/Cloneable;") :access (:public :abstract)
    :source "org/apache/http/client/methods/HttpRequestBase.java")
  (:field "uri" "Ljava/net/URI;" (:private))
  (:field "aborted" "Z" (:private :volatile))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/message/AbstractHttpMessage;" "<init>" "()V"))
  (:method "getMethod" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getProtocolVersion" "()Lorg/apache/http/ProtocolVersion;" () (:public)
    (java-return (dex-invoke-static "Lorg/apache/http/params/HttpProtocolParams;" "getVersion"
                   "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/ProtocolVersion;"
                   (dex-invoke-virtual this :self "getParams" "()Lorg/apache/http/params/HttpParams;"))))
  (:method "getURI" "()Ljava/net/URI;" () (:public) (java-return (java-field "uri" "Ljava/net/URI;")))
  (:method "setURI" "(Ljava/net/URI;)V" (uri) (:public) (java-set-field "uri" "Ljava/net/URI;" uri))
  (:method "getRequestLine" "()Lorg/apache/http/RequestLine;" () (:public)
    (let ((path (if (dex-if-nez (java-field "uri" "Ljava/net/URI;"))
                  (dex-invoke-virtual (java-field "uri" "Ljava/net/URI;") "Ljava/net/URI;" "toASCIIString"
                    "()Ljava/lang/String;")
                  0)))
      (java-return (java-new "Lorg/apache/http/message/BasicRequestLine;"
                     "(Ljava/lang/String;Ljava/lang/String;Lorg/apache/http/ProtocolVersion;)V"
                     (dex-invoke-virtual this :self "getMethod" "()Ljava/lang/String;")
                     (if (or
                           (dex-if-eqz path)
                           (dex-if-nez (dex-invoke-virtual path "Ljava/lang/String;" "isEmpty" "()Z")))
                       (dex-const-string "/")
                       path) (dex-invoke-virtual this :self "getProtocolVersion"
                               "()Lorg/apache/http/ProtocolVersion;")))))
  (:method "abort" "()V" () (:public) (java-set-field "aborted" "Z" 1))
  (:method "isAborted" "()Z" () (:public) (java-return (java-field "aborted" "Z")))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Lorg/apache/http/message/AbstractHttpMessage;" "clone"
                   "()Ljava/lang/Object;"))))
(java-class "Lorg/apache/http/client/methods/HttpTrace;"
  (:super "Lorg/apache/http/client/methods/HttpRequestBase;" :access (:public)
    :source "org/apache/http/client/methods/HttpTrace.java")
  (:field "METHOD_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "TRACE"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V"))
  (:method "<init>" "(Ljava/net/URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V" uri))
  (:method "<init>" "(Ljava/lang/String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/client/methods/HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(Ljava/net/URI;)V"
      (dex-invoke-static "Ljava/net/URI;" "create" "(Ljava/lang/String;)Ljava/net/URI;" uri)))
  (:method "getMethod" "()Ljava/lang/String;" () (:public)
    (java-return (dex-sget-object :self "METHOD_NAME" "Ljava/lang/String;"))))
(java-class "Lorg/apache/http/client/methods/HttpUriRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/HttpRequest;")
    :access (:public :abstract :interface) :source "org/apache/http/client/methods/HttpUriRequest.java")
  (:method "getMethod" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getURI" "()Ljava/net/URI;" () (:public :abstract))
  (:method "abort" "()V" () (:public :abstract))
  (:method "isAborted" "()Z" () (:public :abstract)))
(java-class "Lorg/apache/http/client/params/ClientPNames;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/client/params/ClientPNames.java")
  (:field "CONNECTION_MANAGER_FACTORY_CLASS_NAME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.connection-manager.factory-class-name"))
  (:field "CONNECTION_MANAGER_FACTORY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.connection-manager.factory-object"))
  (:field "HANDLE_REDIRECTS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.handle-redirects"))
  (:field "REJECT_RELATIVE_REDIRECT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.reject-relative-redirect"))
  (:field "MAX_REDIRECTS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.max-redirects"))
  (:field "ALLOW_CIRCULAR_REDIRECTS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.allow-circular-redirects"))
  (:field "HANDLE_AUTHENTICATION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.handle-authentication"))
  (:field "COOKIE_POLICY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.cookie-policy"))
  (:field "VIRTUAL_HOST" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.virtual-host"))
  (:field "DEFAULT_HEADERS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.default-headers"))
  (:field "DEFAULT_HOST" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.default-host")))
(java-class "Lorg/apache/http/client/protocol/ClientContext;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/client/protocol/ClientContext.java")
  (:field "COOKIESPEC_REGISTRY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.cookiespec-registry"))
  (:field "AUTHSCHEME_REGISTRY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.authscheme-registry"))
  (:field "COOKIE_STORE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.cookie-store"))
  (:field "COOKIE_SPEC" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.cookie-spec"))
  (:field "COOKIE_ORIGIN" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.cookie-origin"))
  (:field "CREDS_PROVIDER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.auth.credentials-provider"))
  (:field "TARGET_AUTH_STATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.auth.target-scope"))
  (:field "PROXY_AUTH_STATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.auth.proxy-scope"))
  (:field "AUTH_SCHEME_PREF" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.auth.scheme-pref"))
  (:field "USER_TOKEN" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.user-token")))
(java-class "Lorg/apache/http/client/utils/URLEncodedUtils;"
  (:super "Ljava/lang/Object;" :access (:public) :source "org/apache/http/client/utils/URLEncodedUtils.java")
  (:field "CONTENT_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "application/x-www-form-urlencoded"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "format" "(Ljava/util/List;Ljava/lang/String;)Ljava/lang/String;" (parameters encoding)
      (:public :static)
    (let ((charset (if (dex-if-nez encoding) encoding (dex-const-string "ISO-8859-1"))))
      (let ((result (java-new "Ljava/lang/StringBuilder;" "()V")))
        (dex-try
          (java-for-each (p "Ljava/util/List;" parameters :as "Lorg/apache/http/NameValuePair;")
            (when (dex-if-gtz (dex-invoke-virtual result "Ljava/lang/StringBuilder;" "length" "()I"))
              (dex-invoke-virtual result "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                38))
            (dex-invoke-virtual result "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
              (dex-invoke-static "Ljava/net/URLEncoder;" "encode"
                "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                (dex-invoke-interface p "Lorg/apache/http/NameValuePair;" "getName" "()Ljava/lang/String;")
                charset))
            (when (dex-if-nez (dex-invoke-interface p "Lorg/apache/http/NameValuePair;" "getValue"
                                "()Ljava/lang/String;"))
              (dex-invoke-virtual
                (dex-invoke-virtual result "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                  61) "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                (dex-invoke-static "Ljava/net/URLEncoder;" "encode"
                  "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                  (dex-invoke-interface p "Lorg/apache/http/NameValuePair;" "getValue" "()Ljava/lang/String;")
                  charset))))
          (:catch ("Ljava/io/UnsupportedEncodingException;") e
            (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/Throwable;)V" e))))
        (java-return (dex-invoke-virtual result "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))))
  (:method "parse" "(Ljava/net/URI;Ljava/lang/String;)Ljava/util/List;" (uri encoding) (:public :static)
    (let ((result (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((query (dex-invoke-virtual uri "Ljava/net/URI;" "getRawQuery" "()Ljava/lang/String;")))
        (when (or
                (dex-if-eqz query)
                (dex-if-nez (dex-invoke-virtual query "Ljava/lang/String;" "isEmpty" "()Z")))
          (java-return result))
        (let ((charset (if (dex-if-nez encoding) encoding (dex-const-string "ISO-8859-1"))))
          (dex-try
            (java-for-each (part "[Ljava/lang/String;"
                             (dex-invoke-virtual query "Ljava/lang/String;" "split"
                               "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string "&")))
              (let ((eq (dex-invoke-virtual part "Ljava/lang/String;" "indexOf" "(I)I" 61)))
                (let ((name (dex-invoke-static "Ljava/net/URLDecoder;" "decode"
                              "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                              (if (dex-if-gez eq)
                                (dex-invoke-virtual part "Ljava/lang/String;" "substring"
                                  "(II)Ljava/lang/String;" 0 eq)
                                part) charset)))
                  (let ((value (if (dex-if-gez eq)
                                 (dex-invoke-static "Ljava/net/URLDecoder;" "decode"
                                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                   (dex-invoke-virtual part "Ljava/lang/String;" "substring"
                                     "(I)Ljava/lang/String;" (dex-add-int eq 1)) charset)
                                 0)))
                    (dex-invoke-interface result "Ljava/util/List;" "add" "(Ljava/lang/Object;)Z"
                      (java-new "Lorg/apache/http/message/BasicNameValuePair;"
                        "(Ljava/lang/String;Ljava/lang/String;)V" name value))))))
            (:catch ("Ljava/io/UnsupportedEncodingException;") e
              (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/Throwable;)V" e))))
          (java-return result))))))
(java-class "Lorg/apache/http/conn/ClientConnectionManager;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/conn/ClientConnectionManager.java")
  (:method "getSchemeRegistry" "()Lorg/apache/http/conn/scheme/SchemeRegistry;" () (:public :abstract))
  (:method "closeIdleConnections" "(JLjava/util/concurrent/TimeUnit;)V" (idletime tunit) (:public :abstract))
  (:method "closeExpiredConnections" "()V" () (:public :abstract))
  (:method "shutdown" "()V" () (:public :abstract)))
(java-class "Lorg/apache/http/conn/ConnectTimeoutException;"
  (:super "Ljava/io/InterruptedIOException;" :access (:public)
    :source "org/apache/http/conn/ConnectTimeoutException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/io/InterruptedIOException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Ljava/io/InterruptedIOException;" "<init>" "(Ljava/lang/String;)V" message)))
(java-class "Lorg/apache/http/conn/EofSensorInputStream;"
  (:super "Ljava/io/FilterInputStream;" :access (:public)
    :source "org/apache/http/conn/EofSensorInputStream.java")
  (:method "<init>" "(Ljava/io/InputStream;)V" (in) (:public :constructor)
    (dex-invoke-direct this "Ljava/io/FilterInputStream;" "<init>" "(Ljava/io/InputStream;)V" in))
  (:method "releaseConnection" "()V" () (:public) (dex-invoke-virtual this :self "close" "()V"))
  (:method "abortConnection" "()V" () (:public) (dex-invoke-virtual this :self "close" "()V")))
(java-class "Lorg/apache/http/conn/params/ConnManagerParams;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "org/apache/http/conn/params/ConnManagerParams.java")
  (:field "TIMEOUT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.conn-manager.timeout"))
  (:field "MAX_CONNECTIONS_PER_ROUTE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.conn-manager.max-per-route"))
  (:field "MAX_TOTAL_CONNECTIONS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.conn-manager.max-total"))
  (:field "DEFAULT_MAX_TOTAL_CONNECTIONS" "I" (:public :static :final) 20)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getTimeout" "(Lorg/apache/http/params/HttpParams;)J" (params) (:public :static)
    (java-return (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getLongParameter"
                   "(Ljava/lang/String;J)J" (dex-sget-object :self "TIMEOUT" "Ljava/lang/String;")
                   (dex-int-to-long 0))))
  (:method "setTimeout" "(Lorg/apache/http/params/HttpParams;J)V" (params timeout) (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setLongParameter"
      "(Ljava/lang/String;J)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object :self "TIMEOUT" "Ljava/lang/String;") timeout))
  (:method "setMaxConnectionsPerRoute"
      "(Lorg/apache/http/params/HttpParams;Lorg/apache/http/conn/params/ConnPerRoute;)V"
      (params conn-per-route) (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setParameter"
      "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object :self "MAX_CONNECTIONS_PER_ROUTE" "Ljava/lang/String;") conn-per-route))
  (:method "getMaxConnectionsPerRoute"
      "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/conn/params/ConnPerRoute;" (params)
      (:public :static)
    :form
    (let ((c 0))
      (block method
        (java-return (if (java-instance c "Lorg/apache/http/conn/params/ConnPerRoute;"
                           (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getParameter"
                             "(Ljava/lang/String;)Ljava/lang/Object;"
                             (dex-sget-object :self "MAX_CONNECTIONS_PER_ROUTE" "Ljava/lang/String;")))
                       c
                       (java-new "Lorg/apache/http/conn/params/ConnPerRouteBean;" "()V"))))))
  (:method "setMaxTotalConnections" "(Lorg/apache/http/params/HttpParams;I)V" (params max-total-connections)
      (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setIntParameter"
      "(Ljava/lang/String;I)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object :self "MAX_TOTAL_CONNECTIONS" "Ljava/lang/String;") max-total-connections))
  (:method "getMaxTotalConnections" "(Lorg/apache/http/params/HttpParams;)I" (params) (:public :static)
    (java-return (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getIntParameter"
                   "(Ljava/lang/String;I)I"
                   (dex-sget-object :self "MAX_TOTAL_CONNECTIONS" "Ljava/lang/String;")
                   (dex-sget :self "DEFAULT_MAX_TOTAL_CONNECTIONS" "I")))))
(java-class "Lorg/apache/http/conn/params/ConnPerRoute;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/conn/params/ConnPerRoute.java")
  (:method "getMaxForRoute" "(Ljava/lang/Object;)I" (route) (:public :abstract)))
(java-class "Lorg/apache/http/conn/params/ConnPerRouteBean;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/conn/params/ConnPerRoute;")
    :access (:public :final) :source "org/apache/http/conn/params/ConnPerRouteBean.java")
  (:field "DEFAULT_MAX_CONNECTIONS_PER_ROUTE" "I" (:public :static :final) 2)
  (:field "defaultMax" "I" (:private))
  (:method "<init>" "(I)V" (default-max) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (dex-invoke-virtual this :self "setDefaultMaxPerRoute" "(I)V" default-max))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(I)V" (dex-sget :self "DEFAULT_MAX_CONNECTIONS_PER_ROUTE" "I")))
  (:method "getDefaultMax" "()I" () (:public) (java-return (java-field "defaultMax" "I")))
  (:method "setDefaultMaxPerRoute" "(I)V" (max) (:public)
    (when (dex-if-lt max 1)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "The maximum must be greater than 0."))))
    (java-set-field "defaultMax" "I" max))
  (:method "getMaxForRoute" "(Ljava/lang/Object;)I" (route) (:public)
    (java-return (java-field "defaultMax" "I"))))
(java-class "Lorg/apache/http/conn/scheme/HostNameResolver;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/conn/scheme/HostNameResolver.java")
  (:method "resolve" "(Ljava/lang/String;)Ljava/net/InetAddress;" (hostname) (:public :abstract)))
(java-class "Lorg/apache/http/conn/scheme/LayeredSocketFactory;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/conn/scheme/SocketFactory;")
    :access (:public :abstract :interface) :source "org/apache/http/conn/scheme/LayeredSocketFactory.java")
  (:method "createSocket" "(Ljava/net/Socket;Ljava/lang/String;IZ)Ljava/net/Socket;"
      (socket host port auto-close) (:public :abstract)))
(java-class "Lorg/apache/http/conn/scheme/PlainSocketFactory;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/conn/scheme/SocketFactory;")
    :access (:public :final) :source "org/apache/http/conn/scheme/PlainSocketFactory.java")
  (:field "DEFAULT_FACTORY" "Lorg/apache/http/conn/scheme/PlainSocketFactory;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getSocketFactory" "()Lorg/apache/http/conn/scheme/PlainSocketFactory;" () (:public :static)
    (java-return (dex-sget-object :self "DEFAULT_FACTORY" :self)))
  (:method "createSocket" "()Ljava/net/Socket;" () (:public)
    (java-return (java-new "Ljava/net/Socket;" "()V")))
  (:method "connectSocket"
      "(Ljava/net/Socket;Ljava/lang/String;ILjava/net/InetAddress;ILorg/apache/http/params/HttpParams;)Ljava/net/Socket;"
      (sock host port local-address local-port params) (:public)
    (when (dex-if-eqz sock) (setq sock (dex-invoke-virtual this :self "createSocket" "()Ljava/net/Socket;")))
    (when (or (dex-if-nez local-address) (dex-if-gtz local-port))
      (dex-invoke-virtual sock "Ljava/net/Socket;" "bind" "(Ljava/net/SocketAddress;)V"
        (java-new "Ljava/net/InetSocketAddress;" "(Ljava/net/InetAddress;I)V" local-address
          (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" local-port 0))))
    (dex-invoke-virtual sock "Ljava/net/Socket;" "connect" "(Ljava/net/SocketAddress;I)V"
      (java-new "Ljava/net/InetSocketAddress;" "(Ljava/lang/String;I)V" host port)
      (if (dex-if-nez params)
        (dex-invoke-static "Lorg/apache/http/params/HttpConnectionParams;" "getConnectionTimeout"
          "(Lorg/apache/http/params/HttpParams;)I" params)
        0))
    (java-return sock))
  (:method "isSecure" "(Ljava/net/Socket;)Z" (sock) (:public) (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "DEFAULT_FACTORY" :self (java-new :self "()V"))))
(java-class "Lorg/apache/http/conn/scheme/Scheme;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "org/apache/http/conn/scheme/Scheme.java")
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "socketFactory" "Lorg/apache/http/conn/scheme/SocketFactory;" (:private :final))
  (:field "defaultPort" "I" (:private :final))
  (:field "layered" "Z" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Lorg/apache/http/conn/scheme/SocketFactory;I)V" (name factory port)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz name)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Scheme name may not be null"))))
    (when (dex-if-eqz factory)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Socket factory may not be null"))))
    (when (or (dex-if-lez port) (dex-if-gt port 65535))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Port is invalid: " ("I" port)))))
    (java-set-field "name" "Ljava/lang/String;"
      (dex-invoke-virtual name "Ljava/lang/String;" "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
        (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;")))
    (java-set-field "socketFactory" "Lorg/apache/http/conn/scheme/SocketFactory;" factory)
    (java-set-field "defaultPort" "I" port)
    (java-set-field "layered" "Z"
      (b2i (dex-if-nez (dex-instance-of factory "Lorg/apache/http/conn/scheme/LayeredSocketFactory;")))))
  (:method "getDefaultPort" "()I" () (:public) (java-return (java-field "defaultPort" "I")))
  (:method "getSocketFactory" "()Lorg/apache/http/conn/scheme/SocketFactory;" () (:public)
    (java-return (java-field "socketFactory" "Lorg/apache/http/conn/scheme/SocketFactory;")))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "isLayered" "()Z" () (:public) (java-return (java-field "layered" "Z")))
  (:method "resolvePort" "(I)I" (port) (:public)
    (java-return (if (dex-if-lez port) (java-field "defaultPort" "I") port)))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("Ljava/lang/String;" (java-field "name" "Ljava/lang/String;")) ("C" 58)
                   ("I" (java-field "defaultPort" "I"))))))
(java-class "Lorg/apache/http/conn/scheme/SchemeRegistry;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "org/apache/http/conn/scheme/SchemeRegistry.java")
  (:field "registeredSchemes" "Ljava/util/LinkedHashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "registeredSchemes" "Ljava/util/LinkedHashMap;"
      (java-new "Ljava/util/LinkedHashMap;" "()V")))
  (:method "getScheme" "(Ljava/lang/String;)Lorg/apache/http/conn/scheme/Scheme;" (name)
      (:public :synchronized)
    (let ((s (dex-invoke-virtual this :self "get" "(Ljava/lang/String;)Lorg/apache/http/conn/scheme/Scheme;"
               name)))
      (when (dex-if-eqz s)
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Scheme '" ("Ljava/lang/String;" name) "' not registered."))))
      (java-return s)))
  (:method "getScheme" "(Lorg/apache/http/HttpHost;)Lorg/apache/http/conn/scheme/Scheme;" (host)
      (:public :synchronized)
    (java-return (dex-invoke-virtual this :self "getScheme"
                   "(Ljava/lang/String;)Lorg/apache/http/conn/scheme/Scheme;"
                   (dex-invoke-virtual host "Lorg/apache/http/HttpHost;" "getSchemeName"
                     "()Ljava/lang/String;"))))
  (:method "get" "(Ljava/lang/String;)Lorg/apache/http/conn/scheme/Scheme;" (name) (:public :synchronized)
    (java-return (dex-check-cast "Lorg/apache/http/conn/scheme/Scheme;"
                   (dex-invoke-virtual (java-field "registeredSchemes" "Ljava/util/LinkedHashMap;")
                     "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" name))))
  (:method "register" "(Lorg/apache/http/conn/scheme/Scheme;)Lorg/apache/http/conn/scheme/Scheme;" (sch)
      (:public :synchronized)
    (java-return (dex-check-cast "Lorg/apache/http/conn/scheme/Scheme;"
                   (dex-invoke-virtual (java-field "registeredSchemes" "Ljava/util/LinkedHashMap;")
                     "Ljava/util/LinkedHashMap;" "put"
                     "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                     (dex-invoke-virtual sch "Lorg/apache/http/conn/scheme/Scheme;" "getName"
                       "()Ljava/lang/String;") sch))))
  (:method "unregister" "(Ljava/lang/String;)Lorg/apache/http/conn/scheme/Scheme;" (name)
      (:public :synchronized)
    (java-return (dex-check-cast "Lorg/apache/http/conn/scheme/Scheme;"
                   (dex-invoke-virtual (java-field "registeredSchemes" "Ljava/util/LinkedHashMap;")
                     "Ljava/util/LinkedHashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" name))))
  (:method "getSchemeNames" "()Ljava/util/List;" () (:public :synchronized)
    (java-return (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                   (dex-invoke-virtual (java-field "registeredSchemes" "Ljava/util/LinkedHashMap;")
                     "Ljava/util/LinkedHashMap;" "keySet" "()Ljava/util/Set;")))))
(java-class "Lorg/apache/http/conn/scheme/SocketFactory;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/conn/scheme/SocketFactory.java")
  (:method "createSocket" "()Ljava/net/Socket;" () (:public :abstract))
  (:method "connectSocket"
      "(Ljava/net/Socket;Ljava/lang/String;ILjava/net/InetAddress;ILorg/apache/http/params/HttpParams;)Ljava/net/Socket;"
      (sock host port local-address local-port params) (:public :abstract))
  (:method "isSecure" "(Ljava/net/Socket;)Z" (sock) (:public :abstract)))
(java-class "Lorg/apache/http/conn/ssl/AbstractVerifier;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/conn/ssl/X509HostnameVerifier;")
    :access (:public :abstract) :source "org/apache/http/conn/ssl/AbstractVerifier.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "verify" "(Ljava/lang/String;Ljavax/net/ssl/SSLSocket;)V" (host ssl) (:public :final)
    (when (dex-if-eqz host)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "host to verify is null"))))
    (let ((session (dex-invoke-virtual ssl "Ljavax/net/ssl/SSLSocket;" "getSession"
                     "()Ljavax/net/ssl/SSLSession;")))
      (let ((certs (dex-invoke-interface session "Ljavax/net/ssl/SSLSession;" "getPeerCertificates"
                     "()[Ljava/security/cert/Certificate;")))
        (dex-invoke-virtual this :self "verify" "(Ljava/lang/String;Ljava/security/cert/X509Certificate;)V"
          host (dex-check-cast "Ljava/security/cert/X509Certificate;" (dex-aget-object certs 0))))))
  (:method "verify" "(Ljava/lang/String;Ljavax/net/ssl/SSLSession;)Z" (host session) (:public :final)
    (dex-try
      (progn
        (dex-invoke-virtual this :self "verify" "(Ljava/lang/String;Ljava/security/cert/X509Certificate;)V"
          host (dex-check-cast "Ljava/security/cert/X509Certificate;"
                 (dex-aget-object
                   (dex-invoke-interface session "Ljavax/net/ssl/SSLSession;" "getPeerCertificates"
                     "()[Ljava/security/cert/Certificate;") 0)))
        (java-return 1))
      (:catch ("Ljavax/net/ssl/SSLException;") e (java-return 0))))
  (:method "verify" "(Ljava/lang/String;Ljava/security/cert/X509Certificate;)V" (host cert) (:public :final)
    :form
    (let ((s 0))
      (block method
        (let ((alts (java-new "Ljava/util/ArrayList;" "()V")))
          (dex-try
            (when (dex-if-nez (dex-invoke-virtual cert "Ljava/security/cert/X509Certificate;"
                                "getSubjectAlternativeNames" "()Ljava/util/Collection;"))
              (java-for-each (alt "Ljava/util/Collection;"
                               (dex-invoke-virtual cert "Ljava/security/cert/X509Certificate;"
                                 "getSubjectAlternativeNames" "()Ljava/util/Collection;")
                               :as "Ljava/util/List;")
                (when (and
                        (dex-if-ge (dex-invoke-interface alt "Ljava/util/List;" "size" "()I") 2)
                        (java-instance s "Ljava/lang/String;"
                          (dex-invoke-interface alt "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 1)))
                  (dex-invoke-virtual alts "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" s))))
            (:catch ("Ljava/security/cert/CertificateParsingException;") e))
          (let ((cn 0))
            (java-for-each (part "[Ljava/lang/String;"
                             (dex-invoke-virtual
                               (dex-invoke-virtual
                                 (dex-invoke-virtual cert "Ljava/security/cert/X509Certificate;"
                                   "getSubjectX500Principal" "()Ljavax/security/auth/x500/X500Principal;")
                                 "Ljavax/security/auth/x500/X500Principal;" "getName" "()Ljava/lang/String;")
                               "Ljava/lang/String;" "split" "(Ljava/lang/String;)[Ljava/lang/String;"
                               (dex-const-string ",")))
              (when (dex-if-nez (dex-invoke-virtual
                                  (dex-invoke-virtual part "Ljava/lang/String;" "trim" "()Ljava/lang/String;")
                                  "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                                  (dex-const-string "CN=")))
                (setq cn (dex-invoke-virtual
                           (dex-invoke-virtual part "Ljava/lang/String;" "trim" "()Ljava/lang/String;")
                           "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" 3))))
            (dex-invoke-virtual this :self "verify"
              "(Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)V" host
              (if (dex-if-nez cn) (java-array "[Ljava/lang/String;" cn) 0)
              (dex-check-cast "[Ljava/lang/String;"
                (dex-invoke-virtual alts "Ljava/util/ArrayList;" "toArray"
                  "([Ljava/lang/Object;)[Ljava/lang/Object;" (dex-new-array "[Ljava/lang/String;" 0)))))))))
  (:method "verify" "(Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;Z)V"
      (host cns subject-alts strict-with-sub-domains) (:public :final)
    (let ((names (java-new "Ljava/util/ArrayList;" "()V")))
      (when (and
              (and (dex-if-nez cns) (dex-if-gtz (dex-array-length cns)))
              (dex-if-nez (dex-aget-object cns 0)))
        (dex-invoke-virtual names "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
          (dex-aget-object cns 0)))
      (when (dex-if-nez subject-alts)
        (dex-invoke-static "Ljava/util/Collections;" "addAll" "(Ljava/util/Collection;[Ljava/lang/Object;)Z"
          names subject-alts))
      (let ((h (dex-invoke-virtual
                 (dex-invoke-virtual host "Ljava/lang/String;" "trim" "()Ljava/lang/String;")
                 "Ljava/lang/String;" "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
                 (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;"))))
        (java-for-each (name "Ljava/util/ArrayList;" names :as "Ljava/lang/String;" :by dex-invoke-virtual)
          (let ((n (dex-invoke-virtual name "Ljava/lang/String;" "toLowerCase"
                     "(Ljava/util/Locale;)Ljava/lang/String;"
                     (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;"))))
            (when (dex-if-nez (dex-invoke-virtual n "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" h))
              (java-return))
            (when (and
                    (and
                      (dex-if-nez (dex-invoke-virtual n "Ljava/lang/String;" "startsWith"
                                    "(Ljava/lang/String;)Z" (dex-const-string "*.")))
                      (dex-if-nez (dex-invoke-virtual h "Ljava/lang/String;" "endsWith"
                                    "(Ljava/lang/String;)Z"
                                    (dex-invoke-virtual n "Ljava/lang/String;" "substring"
                                      "(I)Ljava/lang/String;" 1))))
                    (or
                      (not (dex-if-nez strict-with-sub-domains))
                      (dex-if-eq (dex-invoke-virtual h "Ljava/lang/String;" "indexOf" "(I)I" 46)
                        (dex-add-int
                          (dex-sub-int (dex-invoke-virtual h "Ljava/lang/String;" "length" "()I")
                            (dex-invoke-virtual n "Ljava/lang/String;" "length" "()I")) 1))))
              (java-return))))
        (dex-throw (java-new "Ljavax/net/ssl/SSLException;" "(Ljava/lang/String;)V"
                     (java-string "hostname in certificate didn't match: <" ("Ljava/lang/String;" host)
                       "> != " ("Ljava/lang/Object;" names))))))))
(java-class "Lorg/apache/http/conn/ssl/AllowAllHostnameVerifier;"
  (:super "Lorg/apache/http/conn/ssl/AbstractVerifier;" :access (:public)
    :source "org/apache/http/conn/ssl/AllowAllHostnameVerifier.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/conn/ssl/AbstractVerifier;" "<init>" "()V"))
  (:method "verify" "(Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)V" (host cns subject-alts)
      (:public :final))
  (:method "toString" "()Ljava/lang/String;" () (:public :final) (java-return (dex-const-string "ALLOW_ALL"))))
(java-class "Lorg/apache/http/conn/ssl/BrowserCompatHostnameVerifier;"
  (:super "Lorg/apache/http/conn/ssl/AbstractVerifier;" :access (:public)
    :source "org/apache/http/conn/ssl/BrowserCompatHostnameVerifier.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/conn/ssl/AbstractVerifier;" "<init>" "()V"))
  (:method "verify" "(Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)V" (host cns subject-alts)
      (:public :final)
    (dex-invoke-virtual this :self "verify" "(Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;Z)V"
      host cns subject-alts 0))
  (:method "toString" "()Ljava/lang/String;" () (:public :final)
    (java-return (dex-const-string "BROWSER_COMPATIBLE"))))
(java-class "Lorg/apache/http/conn/ssl/SSLSocketFactory;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/conn/scheme/LayeredSocketFactory;")
    :access (:public) :source "org/apache/http/conn/ssl/SSLSocketFactory.java")
  (:field "TLS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "TLS"))
  (:field "SSL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "SSL"))
  (:field "SSLV2" "Ljava/lang/String;" (:public :static :final) (dex-const-string "SSLv2"))
  (:field "ALLOW_ALL_HOSTNAME_VERIFIER" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"
    (:public :static :final))
  (:field "BROWSER_COMPATIBLE_HOSTNAME_VERIFIER" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"
    (:public :static :final))
  (:field "STRICT_HOSTNAME_VERIFIER" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"
    (:public :static :final))
  (:field "DEFAULT_FACTORY" "Lorg/apache/http/conn/ssl/SSLSocketFactory;" (:private :static :final))
  (:field "socketfactory" "Ljavax/net/ssl/SSLSocketFactory;" (:private :final))
  (:field "hostnameVerifier" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;" (:private))
  (:method "getSocketFactory" "()Lorg/apache/http/conn/ssl/SSLSocketFactory;" () (:public :static)
    (java-return (dex-sget-object :self "DEFAULT_FACTORY" :self)))
  (:method "<init>"
      "(Ljava/lang/String;Ljava/security/KeyStore;Ljava/lang/String;Ljava/security/KeyStore;Ljava/security/SecureRandom;Lorg/apache/http/conn/scheme/HostNameResolver;)V"
      (algorithm keystore keystore-password truststore random name-resolver) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "hostnameVerifier" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"
      (dex-sget-object :self "BROWSER_COMPATIBLE_HOSTNAME_VERIFIER"
        "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"))
    (let ((context (dex-invoke-static "Ljavax/net/ssl/SSLContext;" "getInstance"
                     "(Ljava/lang/String;)Ljavax/net/ssl/SSLContext;"
                     (if (dex-if-nez algorithm) algorithm (dex-sget-object :self "TLS" "Ljava/lang/String;")))))
      (let ((keys 0))
        (when (dex-if-nez keystore)
          (let ((kmf (dex-invoke-static "Ljavax/net/ssl/KeyManagerFactory;" "getInstance"
                       "(Ljava/lang/String;)Ljavax/net/ssl/KeyManagerFactory;"
                       (dex-invoke-static "Ljavax/net/ssl/KeyManagerFactory;" "getDefaultAlgorithm"
                         "()Ljava/lang/String;"))))
            (dex-invoke-virtual kmf "Ljavax/net/ssl/KeyManagerFactory;" "init" "(Ljava/security/KeyStore;[C)V"
              keystore (if (dex-if-nez keystore-password)
                         (dex-invoke-virtual keystore-password "Ljava/lang/String;" "toCharArray" "()[C")
                         0))
            (setq keys (dex-invoke-virtual kmf "Ljavax/net/ssl/KeyManagerFactory;" "getKeyManagers"
                         "()[Ljavax/net/ssl/KeyManager;"))))
        (let ((trust 0))
          (when (dex-if-nez truststore)
            (let ((tmf (dex-invoke-static "Ljavax/net/ssl/TrustManagerFactory;" "getInstance"
                         "(Ljava/lang/String;)Ljavax/net/ssl/TrustManagerFactory;"
                         (dex-invoke-static "Ljavax/net/ssl/TrustManagerFactory;" "getDefaultAlgorithm"
                           "()Ljava/lang/String;"))))
              (dex-invoke-virtual tmf "Ljavax/net/ssl/TrustManagerFactory;" "init"
                "(Ljava/security/KeyStore;)V" truststore)
              (setq trust (dex-invoke-virtual tmf "Ljavax/net/ssl/TrustManagerFactory;" "getTrustManagers"
                            "()[Ljavax/net/ssl/TrustManager;"))))
          (dex-invoke-virtual context "Ljavax/net/ssl/SSLContext;" "init"
            "([Ljavax/net/ssl/KeyManager;[Ljavax/net/ssl/TrustManager;Ljava/security/SecureRandom;)V" keys
            trust random)
          (java-set-field "socketfactory" "Ljavax/net/ssl/SSLSocketFactory;"
            (dex-invoke-virtual context "Ljavax/net/ssl/SSLContext;" "getSocketFactory"
              "()Ljavax/net/ssl/SSLSocketFactory;"))))))
  (:method "<init>" "(Ljava/security/KeyStore;Ljava/lang/String;Ljava/security/KeyStore;)V"
      (keystore keystore-password truststore) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/String;Ljava/security/KeyStore;Ljava/lang/String;Ljava/security/KeyStore;Ljava/security/SecureRandom;Lorg/apache/http/conn/scheme/HostNameResolver;)V"
      (dex-sget-object :self "TLS" "Ljava/lang/String;") keystore keystore-password truststore 0 0))
  (:method "<init>" "(Ljava/security/KeyStore;Ljava/lang/String;)V" (keystore keystore-password)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/String;Ljava/security/KeyStore;Ljava/lang/String;Ljava/security/KeyStore;Ljava/security/SecureRandom;Lorg/apache/http/conn/scheme/HostNameResolver;)V"
      (dex-sget-object :self "TLS" "Ljava/lang/String;") keystore keystore-password 0 0 0))
  (:method "<init>" "(Ljava/security/KeyStore;)V" (truststore) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/String;Ljava/security/KeyStore;Ljava/lang/String;Ljava/security/KeyStore;Ljava/security/SecureRandom;Lorg/apache/http/conn/scheme/HostNameResolver;)V"
      (dex-sget-object :self "TLS" "Ljava/lang/String;") 0 0 truststore 0 0))
  (:method "<init>" "(Ljavax/net/ssl/SSLSocketFactory;)V" (socketfactory) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "hostnameVerifier" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"
      (dex-sget-object :self "BROWSER_COMPATIBLE_HOSTNAME_VERIFIER"
        "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"))
    (java-set-field "socketfactory" "Ljavax/net/ssl/SSLSocketFactory;" socketfactory))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "hostnameVerifier" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"
      (dex-sget-object :self "BROWSER_COMPATIBLE_HOSTNAME_VERIFIER"
        "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"))
    (java-set-field "socketfactory" "Ljavax/net/ssl/SSLSocketFactory;"
      (dex-check-cast "Ljavax/net/ssl/SSLSocketFactory;"
        (dex-invoke-static "Ljavax/net/ssl/SSLSocketFactory;" "getDefault" "()Ljavax/net/SocketFactory;"))))
  (:method "createSocket" "()Ljava/net/Socket;" () (:public)
    (java-return (dex-invoke-virtual (java-field "socketfactory" "Ljavax/net/ssl/SSLSocketFactory;")
                   "Ljavax/net/ssl/SSLSocketFactory;" "createSocket" "()Ljava/net/Socket;")))
  (:method "connectSocket"
      "(Ljava/net/Socket;Ljava/lang/String;ILjava/net/InetAddress;ILorg/apache/http/params/HttpParams;)Ljava/net/Socket;"
      (sock host port local-address local-port params) (:public)
    (let ((ssl (dex-check-cast "Ljavax/net/ssl/SSLSocket;"
                 (if (dex-if-nez sock)
                   sock
                   (dex-invoke-virtual this :self "createSocket" "()Ljava/net/Socket;")))))
      (when (or (dex-if-nez local-address) (dex-if-gtz local-port))
        (dex-invoke-virtual ssl "Ljavax/net/ssl/SSLSocket;" "bind" "(Ljava/net/SocketAddress;)V"
          (java-new "Ljava/net/InetSocketAddress;" "(Ljava/net/InetAddress;I)V" local-address
            (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" local-port 0))))
      (dex-invoke-virtual ssl "Ljavax/net/ssl/SSLSocket;" "connect" "(Ljava/net/SocketAddress;I)V"
        (java-new "Ljava/net/InetSocketAddress;" "(Ljava/lang/String;I)V" host port)
        (if (dex-if-nez params)
          (dex-invoke-static "Lorg/apache/http/params/HttpConnectionParams;" "getConnectionTimeout"
            "(Lorg/apache/http/params/HttpParams;)I" params)
          0))
      (when (dex-if-nez params)
        (dex-invoke-virtual ssl "Ljavax/net/ssl/SSLSocket;" "setSoTimeout" "(I)V"
          (dex-invoke-static "Lorg/apache/http/params/HttpConnectionParams;" "getSoTimeout"
            "(Lorg/apache/http/params/HttpParams;)I" params)))
      (dex-invoke-interface (java-field "hostnameVerifier" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;")
        "Lorg/apache/http/conn/ssl/X509HostnameVerifier;" "verify"
        "(Ljava/lang/String;Ljavax/net/ssl/SSLSocket;)V" host ssl)
      (java-return ssl)))
  (:method "isSecure" "(Ljava/net/Socket;)Z" (sock) (:public)
    (when (dex-if-eqz sock)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Socket may not be null."))))
    (java-return (b2i (and
                        (dex-if-nez (dex-instance-of sock "Ljavax/net/ssl/SSLSocket;"))
                        (not (dex-if-nez (dex-invoke-virtual sock "Ljava/net/Socket;" "isClosed" "()Z")))))))
  (:method "createSocket" "(Ljava/net/Socket;Ljava/lang/String;IZ)Ljava/net/Socket;"
      (socket host port auto-close) (:public)
    (let ((ssl (dex-check-cast "Ljavax/net/ssl/SSLSocket;"
                 (dex-invoke-virtual (java-field "socketfactory" "Ljavax/net/ssl/SSLSocketFactory;")
                   "Ljavax/net/ssl/SSLSocketFactory;" "createSocket"
                   "(Ljava/net/Socket;Ljava/lang/String;IZ)Ljava/net/Socket;" socket host port auto-close))))
      (dex-invoke-interface (java-field "hostnameVerifier" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;")
        "Lorg/apache/http/conn/ssl/X509HostnameVerifier;" "verify"
        "(Ljava/lang/String;Ljavax/net/ssl/SSLSocket;)V" host ssl)
      (java-return ssl)))
  (:method "setHostnameVerifier" "(Lorg/apache/http/conn/ssl/X509HostnameVerifier;)V" (hostname-verifier)
      (:public)
    (when (dex-if-eqz hostname-verifier)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Hostname verifier may not be null"))))
    (java-set-field "hostnameVerifier" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;" hostname-verifier))
  (:method "getHostnameVerifier" "()Lorg/apache/http/conn/ssl/X509HostnameVerifier;" () (:public)
    (java-return (java-field "hostnameVerifier" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "ALLOW_ALL_HOSTNAME_VERIFIER" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"
      (java-new "Lorg/apache/http/conn/ssl/AllowAllHostnameVerifier;" "()V"))
    (dex-sput-object :self "BROWSER_COMPATIBLE_HOSTNAME_VERIFIER"
      "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"
      (java-new "Lorg/apache/http/conn/ssl/BrowserCompatHostnameVerifier;" "()V"))
    (dex-sput-object :self "STRICT_HOSTNAME_VERIFIER" "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"
      (java-new "Lorg/apache/http/conn/ssl/StrictHostnameVerifier;" "()V"))
    (dex-sput-object :self "DEFAULT_FACTORY" :self (java-new :self "()V"))))
(java-class "Lorg/apache/http/conn/ssl/StrictHostnameVerifier;"
  (:super "Lorg/apache/http/conn/ssl/AbstractVerifier;" :access (:public)
    :source "org/apache/http/conn/ssl/StrictHostnameVerifier.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/conn/ssl/AbstractVerifier;" "<init>" "()V"))
  (:method "verify" "(Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)V" (host cns subject-alts)
      (:public :final)
    (dex-invoke-virtual this :self "verify" "(Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;Z)V"
      host cns subject-alts 1))
  (:method "toString" "()Ljava/lang/String;" () (:public :final) (java-return (dex-const-string "STRICT"))))
(java-class "Lorg/apache/http/conn/ssl/X509HostnameVerifier;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljavax/net/ssl/HostnameVerifier;")
    :access (:public :abstract :interface) :source "org/apache/http/conn/ssl/X509HostnameVerifier.java")
  (:method "verify" "(Ljava/lang/String;Ljavax/net/ssl/SSLSocket;)V" (host ssl) (:public :abstract))
  (:method "verify" "(Ljava/lang/String;Ljava/security/cert/X509Certificate;)V" (host cert)
      (:public :abstract))
  (:method "verify" "(Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)V" (host cns subject-alts)
      (:public :abstract)))
(java-class "Lorg/apache/http/cookie/Cookie;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/cookie/Cookie.java")
  (:method "getName" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getValue" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getComment" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getCommentURL" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getExpiryDate" "()Ljava/util/Date;" () (:public :abstract))
  (:method "isPersistent" "()Z" () (:public :abstract))
  (:method "getDomain" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getPath" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getPorts" "()[I" () (:public :abstract))
  (:method "isSecure" "()Z" () (:public :abstract))
  (:method "getVersion" "()I" () (:public :abstract))
  (:method "isExpired" "(Ljava/util/Date;)Z" (date) (:public :abstract)))
(java-class "Lorg/apache/http/cookie/CookieOrigin;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "org/apache/http/cookie/CookieOrigin.java")
  (:field "host" "Ljava/lang/String;" (:private :final))
  (:field "path" "Ljava/lang/String;" (:private :final))
  (:field "port" "I" (:private :final))
  (:field "secure" "Z" (:private :final))
  (:method "<init>" "(Ljava/lang/String;ILjava/lang/String;Z)V" (host port path secure) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz host)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Host of origin may not be null"))))
    (when (dex-if-eqz path)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Path of origin may not be null"))))
    (when (dex-if-ltz port)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Invalid port: " ("I" port)))))
    (java-set-field "host" "Ljava/lang/String;"
      (dex-invoke-virtual host "Ljava/lang/String;" "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
        (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;")))
    (java-set-field "port" "I" port)
    (java-set-field "path" "Ljava/lang/String;"
      (if (dex-if-nez (dex-invoke-virtual
                        (dex-invoke-virtual path "Ljava/lang/String;" "trim" "()Ljava/lang/String;")
                        "Ljava/lang/String;" "isEmpty" "()Z"))
        (dex-const-string "/")
        path))
    (java-set-field "secure" "Z" secure))
  (:method "getHost" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "host" "Ljava/lang/String;")))
  (:method "getPath" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "path" "Ljava/lang/String;")))
  (:method "getPort" "()I" () (:public) (java-return (java-field "port" "I")))
  (:method "isSecure" "()Z" () (:public) (java-return (java-field "secure" "Z"))))
(java-class "Lorg/apache/http/cookie/CookieSpec;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/cookie/CookieSpec.java")
  (:method "getVersion" "()I" () (:public :abstract))
  (:method "parse" "(Lorg/apache/http/Header;Lorg/apache/http/cookie/CookieOrigin;)Ljava/util/List;"
      (header origin) (:public :abstract))
  (:method "validate" "(Lorg/apache/http/cookie/Cookie;Lorg/apache/http/cookie/CookieOrigin;)V"
      (cookie origin) (:public :abstract))
  (:method "match" "(Lorg/apache/http/cookie/Cookie;Lorg/apache/http/cookie/CookieOrigin;)Z" (cookie origin)
      (:public :abstract))
  (:method "formatCookies" "(Ljava/util/List;)Ljava/util/List;" (cookies) (:public :abstract))
  (:method "getVersionHeader" "()Lorg/apache/http/Header;" () (:public :abstract)))
(java-class "Lorg/apache/http/cookie/CookieSpecFactory;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/cookie/CookieSpecFactory.java")
  (:method "newInstance" "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/cookie/CookieSpec;" (params)
      (:public :abstract)))
(java-class "Lorg/apache/http/cookie/CookieSpecRegistry;"
  (:super "Ljava/lang/Object;" :access (:public :final)
    :source "org/apache/http/cookie/CookieSpecRegistry.java")
  (:field "registeredSpecs" "Ljava/util/LinkedHashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "registeredSpecs" "Ljava/util/LinkedHashMap;" (java-new "Ljava/util/LinkedHashMap;" "()V")))
  (:method "register" "(Ljava/lang/String;Lorg/apache/http/cookie/CookieSpecFactory;)V" (name factory)
      (:public :synchronized)
    (when (dex-if-eqz name)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Name may not be null"))))
    (when (dex-if-eqz factory)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Cookie spec factory may not be null"))))
    (dex-check-cast "Lorg/apache/http/cookie/CookieSpecFactory;"
      (dex-invoke-virtual (java-field "registeredSpecs" "Ljava/util/LinkedHashMap;")
        "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-virtual name "Ljava/lang/String;" "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
          (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;")) factory)))
  (:method "unregister" "(Ljava/lang/String;)V" (id) (:public :synchronized)
    (dex-check-cast "Lorg/apache/http/cookie/CookieSpecFactory;"
      (dex-invoke-virtual (java-field "registeredSpecs" "Ljava/util/LinkedHashMap;")
        "Ljava/util/LinkedHashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-virtual id "Ljava/lang/String;" "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
          (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;")))))
  (:method "getCookieSpec"
      "(Ljava/lang/String;Lorg/apache/http/params/HttpParams;)Lorg/apache/http/cookie/CookieSpec;"
      (name params) (:public :synchronized)
    (let ((factory (dex-check-cast "Lorg/apache/http/cookie/CookieSpecFactory;"
                     (dex-invoke-virtual (java-field "registeredSpecs" "Ljava/util/LinkedHashMap;")
                       "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                       (dex-invoke-virtual name "Ljava/lang/String;" "toLowerCase"
                         "(Ljava/util/Locale;)Ljava/lang/String;"
                         (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;"))))))
      (when (dex-if-eqz factory)
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Unsupported cookie spec: " ("Ljava/lang/String;" name)))))
      (java-return (dex-invoke-interface factory "Lorg/apache/http/cookie/CookieSpecFactory;" "newInstance"
                     "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/cookie/CookieSpec;" params))))
  (:method "getCookieSpec" "(Ljava/lang/String;)Lorg/apache/http/cookie/CookieSpec;" (name)
      (:public :synchronized)
    (java-return (dex-invoke-virtual this :self "getCookieSpec"
                   "(Ljava/lang/String;Lorg/apache/http/params/HttpParams;)Lorg/apache/http/cookie/CookieSpec;"
                   name 0)))
  (:method "getSpecNames" "()Ljava/util/List;" () (:public :synchronized)
    (java-return (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                   (dex-invoke-virtual (java-field "registeredSpecs" "Ljava/util/LinkedHashMap;")
                     "Ljava/util/LinkedHashMap;" "keySet" "()Ljava/util/Set;")))))
(java-class "Lorg/apache/http/cookie/MalformedCookieException;"
  (:super "Lorg/apache/http/ProtocolException;" :access (:public)
    :source "org/apache/http/cookie/MalformedCookieException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/ProtocolException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/ProtocolException;" "<init>" "(Ljava/lang/String;)V" message))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (message cause) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/ProtocolException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" message cause)))
(java-class "Lorg/apache/http/cookie/SetCookie;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/cookie/Cookie;")
    :access (:public :abstract :interface) :source "org/apache/http/cookie/SetCookie.java")
  (:method "setValue" "(Ljava/lang/String;)V" (value) (:public :abstract))
  (:method "setComment" "(Ljava/lang/String;)V" (comment) (:public :abstract))
  (:method "setExpiryDate" "(Ljava/util/Date;)V" (expiry-date) (:public :abstract))
  (:method "setDomain" "(Ljava/lang/String;)V" (domain) (:public :abstract))
  (:method "setPath" "(Ljava/lang/String;)V" (path) (:public :abstract))
  (:method "setSecure" "(Z)V" (secure) (:public :abstract))
  (:method "setVersion" "(I)V" (version) (:public :abstract)))
(java-class "Lorg/apache/http/entity/AbstractHttpEntity;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/HttpEntity;") :access (:public :abstract)
    :source "org/apache/http/entity/AbstractHttpEntity.java")
  (:field "contentType" "Lorg/apache/http/Header;" (:protected))
  (:field "contentEncoding" "Lorg/apache/http/Header;" (:protected))
  (:field "chunked" "Z" (:protected))
  (:method "<init>" "()V" () (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getContentType" "()Lorg/apache/http/Header;" () (:public)
    (java-return (java-field "contentType" "Lorg/apache/http/Header;")))
  (:method "getContentEncoding" "()Lorg/apache/http/Header;" () (:public)
    (java-return (java-field "contentEncoding" "Lorg/apache/http/Header;")))
  (:method "isChunked" "()Z" () (:public) (java-return (java-field "chunked" "Z")))
  (:method "setContentType" "(Lorg/apache/http/Header;)V" (content-type) (:public)
    (java-set-field "contentType" "Lorg/apache/http/Header;" content-type))
  (:method "setContentType" "(Ljava/lang/String;)V" (ct-string) (:public)
    (java-set-field "contentType" "Lorg/apache/http/Header;"
      (if (dex-if-nez ct-string)
        (java-new "Lorg/apache/http/message/BasicHeader;" "(Ljava/lang/String;Ljava/lang/String;)V"
          (dex-const-string "Content-Type") ct-string)
        0)))
  (:method "setContentEncoding" "(Lorg/apache/http/Header;)V" (content-encoding) (:public)
    (java-set-field "contentEncoding" "Lorg/apache/http/Header;" content-encoding))
  (:method "setContentEncoding" "(Ljava/lang/String;)V" (ce-string) (:public)
    (java-set-field "contentEncoding" "Lorg/apache/http/Header;"
      (if (dex-if-nez ce-string)
        (java-new "Lorg/apache/http/message/BasicHeader;" "(Ljava/lang/String;Ljava/lang/String;)V"
          (dex-const-string "Content-Encoding") ce-string)
        0)))
  (:method "setChunked" "(Z)V" (b) (:public) (java-set-field "chunked" "Z" b))
  (:method "consumeContent" "()V" () (:public)
    (when (dex-if-nez (dex-invoke-virtual this :self "isStreaming" "()Z"))
      (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                   (dex-const-string "streaming entity does not implement consumeContent()"))))))
(java-class "Lorg/apache/http/entity/BasicHttpEntity;"
  (:super "Lorg/apache/http/entity/AbstractHttpEntity;" :access (:public)
    :source "org/apache/http/entity/BasicHttpEntity.java")
  (:field "content" "Ljava/io/InputStream;" (:private))
  (:field "contentObtained" "Z" (:private))
  (:field "length" "J" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/entity/AbstractHttpEntity;" "<init>" "()V")
    (java-set-field "length" "J" (dex-int-to-long -1)))
  (:method "getContentLength" "()J" () (:public) (java-return (java-field "length" "J")))
  (:method "getContent" "()Ljava/io/InputStream;" () (:public)
    (when (dex-if-eqz (java-field "content" "Ljava/io/InputStream;"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Content has not been provided"))))
    (when (dex-if-nez (java-field "contentObtained" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Content has been consumed"))))
    (java-set-field "contentObtained" "Z" 1)
    (java-return (java-field "content" "Ljava/io/InputStream;")))
  (:method "isRepeatable" "()Z" () (:public) (java-return 0))
  (:method "setContentLength" "(J)V" (len) (:public) (java-set-field "length" "J" len))
  (:method "setContent" "(Ljava/io/InputStream;)V" (instream) (:public)
    (java-set-field "content" "Ljava/io/InputStream;" instream)
    (java-set-field "contentObtained" "Z" 0))
  (:method "writeTo" "(Ljava/io/OutputStream;)V" (outstream) (:public)
    (dex-try-with ((in (dex-invoke-virtual this :self "getContent" "()Ljava/io/InputStream;")))
      (dex-invoke-virtual in "Ljava/io/InputStream;" "transferTo" "(Ljava/io/OutputStream;)J" outstream)))
  (:method "isStreaming" "()Z" () (:public)
    (java-return (b2i (and
                        (not (dex-if-nez (java-field "contentObtained" "Z")))
                        (dex-if-nez (java-field "content" "Ljava/io/InputStream;"))))))
  (:method "consumeContent" "()V" () (:public)
    (when (dex-if-nez (java-field "content" "Ljava/io/InputStream;"))
      (dex-invoke-virtual (java-field "content" "Ljava/io/InputStream;") "Ljava/io/InputStream;" "close" "()V"))))
(java-class "Lorg/apache/http/entity/ByteArrayEntity;"
  (:super "Lorg/apache/http/entity/AbstractHttpEntity;" :interfaces ("Ljava/lang/Cloneable;")
    :access (:public) :source "org/apache/http/entity/ByteArrayEntity.java")
  (:field "content" "[B" (:protected :final))
  (:method "<init>" "([B)V" (b) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/entity/AbstractHttpEntity;" "<init>" "()V")
    (when (dex-if-eqz b)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Source byte array may not be null"))))
    (java-set-field "content" "[B" b))
  (:method "isRepeatable" "()Z" () (:public) (java-return 1))
  (:method "getContentLength" "()J" () (:public)
    (java-return (dex-int-to-long (dex-array-length (java-field "content" "[B")))))
  (:method "getContent" "()Ljava/io/InputStream;" () (:public)
    (java-return (java-new "Ljava/io/ByteArrayInputStream;" "([B)V" (java-field "content" "[B"))))
  (:method "writeTo" "(Ljava/io/OutputStream;)V" (outstream) (:public)
    (dex-invoke-virtual outstream "Ljava/io/OutputStream;" "write" "([B)V" (java-field "content" "[B")))
  (:method "isStreaming" "()Z" () (:public) (java-return 0))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Lorg/apache/http/entity/AbstractHttpEntity;" "clone"
                   "()Ljava/lang/Object;"))))
(java-class "Lorg/apache/http/entity/HttpEntityWrapper;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/HttpEntity;") :access (:public)
    :source "org/apache/http/entity/HttpEntityWrapper.java")
  (:field "wrappedEntity" "Lorg/apache/http/HttpEntity;" (:protected))
  (:method "<init>" "(Lorg/apache/http/HttpEntity;)V" (wrapped) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz wrapped)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "wrapped entity must not be null"))))
    (java-set-field "wrappedEntity" "Lorg/apache/http/HttpEntity;" wrapped))
  (:method "isRepeatable" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "wrappedEntity" "Lorg/apache/http/HttpEntity;")
                   "Lorg/apache/http/HttpEntity;" "isRepeatable" "()Z")))
  (:method "isChunked" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "wrappedEntity" "Lorg/apache/http/HttpEntity;")
                   "Lorg/apache/http/HttpEntity;" "isChunked" "()Z")))
  (:method "getContentLength" "()J" () (:public)
    (java-return (dex-invoke-interface (java-field "wrappedEntity" "Lorg/apache/http/HttpEntity;")
                   "Lorg/apache/http/HttpEntity;" "getContentLength" "()J")))
  (:method "getContentType" "()Lorg/apache/http/Header;" () (:public)
    (java-return (dex-invoke-interface (java-field "wrappedEntity" "Lorg/apache/http/HttpEntity;")
                   "Lorg/apache/http/HttpEntity;" "getContentType" "()Lorg/apache/http/Header;")))
  (:method "getContentEncoding" "()Lorg/apache/http/Header;" () (:public)
    (java-return (dex-invoke-interface (java-field "wrappedEntity" "Lorg/apache/http/HttpEntity;")
                   "Lorg/apache/http/HttpEntity;" "getContentEncoding" "()Lorg/apache/http/Header;")))
  (:method "getContent" "()Ljava/io/InputStream;" () (:public)
    (java-return (dex-invoke-interface (java-field "wrappedEntity" "Lorg/apache/http/HttpEntity;")
                   "Lorg/apache/http/HttpEntity;" "getContent" "()Ljava/io/InputStream;")))
  (:method "writeTo" "(Ljava/io/OutputStream;)V" (outstream) (:public)
    (dex-invoke-interface (java-field "wrappedEntity" "Lorg/apache/http/HttpEntity;")
      "Lorg/apache/http/HttpEntity;" "writeTo" "(Ljava/io/OutputStream;)V" outstream))
  (:method "isStreaming" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "wrappedEntity" "Lorg/apache/http/HttpEntity;")
                   "Lorg/apache/http/HttpEntity;" "isStreaming" "()Z")))
  (:method "consumeContent" "()V" () (:public)
    (dex-invoke-interface (java-field "wrappedEntity" "Lorg/apache/http/HttpEntity;")
      "Lorg/apache/http/HttpEntity;" "consumeContent" "()V"))
  (:method "finalize" "()V" () (:protected) (dex-invoke-super this "Ljava/lang/Object;" "finalize" "()V")))
(java-class "Lorg/apache/http/entity/InputStreamEntity;"
  (:super "Lorg/apache/http/entity/AbstractHttpEntity;" :access (:public)
    :source "org/apache/http/entity/InputStreamEntity.java")
  (:field "content" "Ljava/io/InputStream;" (:private :final))
  (:field "length" "J" (:private :final))
  (:field "consumed" "Z" (:private))
  (:method "<init>" "(Ljava/io/InputStream;J)V" (instream length) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/entity/AbstractHttpEntity;" "<init>" "()V")
    (when (dex-if-eqz instream)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Source input stream may not be null"))))
    (java-set-field "content" "Ljava/io/InputStream;" instream)
    (java-set-field "length" "J" length))
  (:method "isRepeatable" "()Z" () (:public) (java-return 0))
  (:method "getContentLength" "()J" () (:public) (java-return (java-field "length" "J")))
  (:method "getContent" "()Ljava/io/InputStream;" () (:public)
    (java-return (java-field "content" "Ljava/io/InputStream;")))
  (:method "writeTo" "(Ljava/io/OutputStream;)V" (outstream) (:public)
    (let ((buffer (dex-new-array "[B" 4096)))
      (let ((remaining (java-field "length" "J")))
        (let ((n 0))
          (java-loop ((and
                        (or
                          (dex-if-ltz (dex-cmp-long (java-field "length" "J") (dex-int-to-long 0)))
                          (dex-if-gtz (dex-cmp-long remaining (dex-int-to-long 0))))
                        (dex-if-ne
                          (setq n (dex-invoke-virtual (java-field "content" "Ljava/io/InputStream;")
                                    "Ljava/io/InputStream;" "read" "([BII)I" buffer 0
                                    (if (dex-if-ltz (dex-cmp-long (java-field "length" "J")
                                                      (dex-int-to-long 0)))
                                      (dex-array-length buffer)
                                      (dex-long-to-int (dex-invoke-static "Ljava/lang/Math;" "min" "(JJ)J"
                                                         (dex-int-to-long (dex-array-length buffer)) remaining)))))
                          -1)))
            (dex-invoke-virtual outstream "Ljava/io/OutputStream;" "write" "([BII)V" buffer 0 n)
            (setq remaining (dex-sub-long remaining (dex-int-to-long n))))
          (java-set-field "consumed" "Z" 1)))))
  (:method "isStreaming" "()Z" () (:public)
    (java-return (b2i (not (dex-if-nez (java-field "consumed" "Z"))))))
  (:method "consumeContent" "()V" () (:public)
    (java-set-field "consumed" "Z" 1)
    (dex-invoke-virtual (java-field "content" "Ljava/io/InputStream;") "Ljava/io/InputStream;" "close" "()V")))
(java-class "Lorg/apache/http/entity/StringEntity;"
  (:super "Lorg/apache/http/entity/AbstractHttpEntity;" :interfaces ("Ljava/lang/Cloneable;")
    :access (:public) :source "org/apache/http/entity/StringEntity.java")
  (:field "content" "[B" (:protected :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (s charset) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/entity/AbstractHttpEntity;" "<init>" "()V")
    (when (dex-if-eqz s)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Source string may not be null"))))
    (when (dex-if-eqz charset) (setq charset (dex-const-string "ISO-8859-1")))
    (java-set-field "content" "[B"
      (dex-invoke-virtual s "Ljava/lang/String;" "getBytes" "(Ljava/lang/String;)[B" charset))
    (dex-invoke-virtual this :self "setContentType" "(Ljava/lang/String;)V"
      (java-string "text/plain; charset=" ("Ljava/lang/String;" charset))))
  (:method "<init>" "(Ljava/lang/String;)V" (s) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" s 0))
  (:method "isRepeatable" "()Z" () (:public) (java-return 1))
  (:method "getContentLength" "()J" () (:public)
    (java-return (dex-int-to-long (dex-array-length (java-field "content" "[B")))))
  (:method "getContent" "()Ljava/io/InputStream;" () (:public)
    (java-return (java-new "Ljava/io/ByteArrayInputStream;" "([B)V" (java-field "content" "[B"))))
  (:method "writeTo" "(Ljava/io/OutputStream;)V" (outstream) (:public)
    (dex-invoke-virtual outstream "Ljava/io/OutputStream;" "write" "([B)V" (java-field "content" "[B")))
  (:method "isStreaming" "()Z" () (:public) (java-return 0))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Lorg/apache/http/entity/AbstractHttpEntity;" "clone"
                   "()Ljava/lang/Object;"))))
(java-class "Lorg/apache/http/impl/client/AbstractHttpClient;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/client/HttpClient;") :access (:public :abstract)
    :source "org/apache/http/impl/client/AbstractHttpClient.java")
  (:field "defaultParams" "Lorg/apache/http/params/HttpParams;" (:private))
  (:field "connManager" "Lorg/apache/http/conn/ClientConnectionManager;" (:private))
  (:field "requestInterceptors" "Ljava/util/ArrayList;" (:private :final))
  (:field "responseInterceptors" "Ljava/util/ArrayList;" (:private :final))
  (:field "retryHandler" "Lorg/apache/http/client/HttpRequestRetryHandler;" (:private))
  (:field "redirectHandler" "Lorg/apache/http/client/RedirectHandler;" (:private))
  (:field "credsProvider" "Lorg/apache/http/client/CredentialsProvider;" (:private))
  (:field "cookieStore" "Lorg/apache/http/client/CookieStore;" (:private))
  (:field "supportedCookieSpecs" "Lorg/apache/http/cookie/CookieSpecRegistry;" (:private))
  (:method "<init>" "(Lorg/apache/http/conn/ClientConnectionManager;Lorg/apache/http/params/HttpParams;)V"
      (conman params) (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "requestInterceptors" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "responseInterceptors" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "defaultParams" "Lorg/apache/http/params/HttpParams;" params)
    (java-set-field "connManager" "Lorg/apache/http/conn/ClientConnectionManager;" conman))
  (:method "createHttpParams" "()Lorg/apache/http/params/HttpParams;" () (:protected :abstract))
  (:method "createClientConnectionManager" "()Lorg/apache/http/conn/ClientConnectionManager;" ()
      (:protected :abstract))
  (:method "getParams" "()Lorg/apache/http/params/HttpParams;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "defaultParams" "Lorg/apache/http/params/HttpParams;"))
      (java-set-field "defaultParams" "Lorg/apache/http/params/HttpParams;"
        (dex-invoke-virtual this :self "createHttpParams" "()Lorg/apache/http/params/HttpParams;")))
    (java-return (java-field "defaultParams" "Lorg/apache/http/params/HttpParams;")))
  (:method "setParams" "(Lorg/apache/http/params/HttpParams;)V" (params) (:public :synchronized)
    (java-set-field "defaultParams" "Lorg/apache/http/params/HttpParams;" params))
  (:method "getConnectionManager" "()Lorg/apache/http/conn/ClientConnectionManager;" ()
      (:public :final :synchronized)
    (when (dex-if-eqz (java-field "connManager" "Lorg/apache/http/conn/ClientConnectionManager;"))
      (java-set-field "connManager" "Lorg/apache/http/conn/ClientConnectionManager;"
        (dex-invoke-virtual this :self "createClientConnectionManager"
          "()Lorg/apache/http/conn/ClientConnectionManager;")))
    (java-return (java-field "connManager" "Lorg/apache/http/conn/ClientConnectionManager;")))
  (:method "getCookieSpecs" "()Lorg/apache/http/cookie/CookieSpecRegistry;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "supportedCookieSpecs" "Lorg/apache/http/cookie/CookieSpecRegistry;"))
      (progn
        (java-set-field "supportedCookieSpecs" "Lorg/apache/http/cookie/CookieSpecRegistry;"
          (java-new "Lorg/apache/http/cookie/CookieSpecRegistry;" "()V"))
        (dex-invoke-virtual (java-field "supportedCookieSpecs" "Lorg/apache/http/cookie/CookieSpecRegistry;")
          "Lorg/apache/http/cookie/CookieSpecRegistry;" "register"
          "(Ljava/lang/String;Lorg/apache/http/cookie/CookieSpecFactory;)V" (dex-const-string "compatibility")
          (dex-invoke-custom "Lorg/apache/http/cookie/CookieSpecFactory;" "newInstance"
            "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/cookie/CookieSpec;"
            (:invoke-static :self "lambda$getCookieSpecs$0"
              "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/cookie/CookieSpec;")))
        (dex-invoke-virtual (java-field "supportedCookieSpecs" "Lorg/apache/http/cookie/CookieSpecRegistry;")
          "Lorg/apache/http/cookie/CookieSpecRegistry;" "register"
          "(Ljava/lang/String;Lorg/apache/http/cookie/CookieSpecFactory;)V" (dex-const-string "best-match")
          (dex-invoke-custom "Lorg/apache/http/cookie/CookieSpecFactory;" "newInstance"
            "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/cookie/CookieSpec;"
            (:invoke-static :self "lambda$getCookieSpecs$1"
              "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/cookie/CookieSpec;")))))
    (java-return (java-field "supportedCookieSpecs" "Lorg/apache/http/cookie/CookieSpecRegistry;")))
  (:method "setCookieSpecs" "(Lorg/apache/http/cookie/CookieSpecRegistry;)V" (cookie-spec-registry)
      (:public :synchronized)
    (java-set-field "supportedCookieSpecs" "Lorg/apache/http/cookie/CookieSpecRegistry;" cookie-spec-registry))
  (:method "getCookieStore" "()Lorg/apache/http/client/CookieStore;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "cookieStore" "Lorg/apache/http/client/CookieStore;"))
      (java-set-field "cookieStore" "Lorg/apache/http/client/CookieStore;"
        (java-new "Lorg/apache/http/impl/client/BasicCookieStore;" "()V")))
    (java-return (java-field "cookieStore" "Lorg/apache/http/client/CookieStore;")))
  (:method "setCookieStore" "(Lorg/apache/http/client/CookieStore;)V" (cookie-store) (:public :synchronized)
    (java-set-field "cookieStore" "Lorg/apache/http/client/CookieStore;" cookie-store))
  (:method "getCredentialsProvider" "()Lorg/apache/http/client/CredentialsProvider;" ()
      (:public :final :synchronized)
    (when (dex-if-eqz (java-field "credsProvider" "Lorg/apache/http/client/CredentialsProvider;"))
      (java-set-field "credsProvider" "Lorg/apache/http/client/CredentialsProvider;"
        (java-new "Lorg/apache/http/impl/client/BasicCredentialsProvider;" "()V")))
    (java-return (java-field "credsProvider" "Lorg/apache/http/client/CredentialsProvider;")))
  (:method "setCredentialsProvider" "(Lorg/apache/http/client/CredentialsProvider;)V" (creds-provider)
      (:public :synchronized)
    (java-set-field "credsProvider" "Lorg/apache/http/client/CredentialsProvider;" creds-provider))
  (:method "getHttpRequestRetryHandler" "()Lorg/apache/http/client/HttpRequestRetryHandler;" ()
      (:public :final :synchronized)
    (when (dex-if-eqz (java-field "retryHandler" "Lorg/apache/http/client/HttpRequestRetryHandler;"))
      (java-set-field "retryHandler" "Lorg/apache/http/client/HttpRequestRetryHandler;"
        (java-new "Lorg/apache/http/impl/client/DefaultHttpRequestRetryHandler;" "()V")))
    (java-return (java-field "retryHandler" "Lorg/apache/http/client/HttpRequestRetryHandler;")))
  (:method "setHttpRequestRetryHandler" "(Lorg/apache/http/client/HttpRequestRetryHandler;)V" (retry-handler)
      (:public :synchronized)
    (java-set-field "retryHandler" "Lorg/apache/http/client/HttpRequestRetryHandler;" retry-handler))
  (:method "getRedirectHandler" "()Lorg/apache/http/client/RedirectHandler;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "redirectHandler" "Lorg/apache/http/client/RedirectHandler;"))
      (java-set-field "redirectHandler" "Lorg/apache/http/client/RedirectHandler;"
        (java-new "Lorg/apache/http/impl/client/DefaultRedirectHandler;" "()V")))
    (java-return (java-field "redirectHandler" "Lorg/apache/http/client/RedirectHandler;")))
  (:method "setRedirectHandler" "(Lorg/apache/http/client/RedirectHandler;)V" (redirect-handler)
      (:public :synchronized)
    (java-set-field "redirectHandler" "Lorg/apache/http/client/RedirectHandler;" redirect-handler))
  (:method "addRequestInterceptor" "(Lorg/apache/http/HttpRequestInterceptor;)V" (itcp)
      (:public :synchronized)
    (when (dex-if-nez itcp)
      (dex-invoke-virtual (java-field "requestInterceptors" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
        "add" "(Ljava/lang/Object;)Z" itcp)))
  (:method "addRequestInterceptor" "(Lorg/apache/http/HttpRequestInterceptor;I)V" (itcp index)
      (:public :synchronized)
    (when (dex-if-nez itcp)
      (dex-invoke-virtual (java-field "requestInterceptors" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
        "add" "(ILjava/lang/Object;)V" index itcp)))
  (:method "addResponseInterceptor" "(Lorg/apache/http/HttpResponseInterceptor;)V" (itcp)
      (:public :synchronized)
    (when (dex-if-nez itcp)
      (dex-invoke-virtual (java-field "responseInterceptors" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
        "add" "(Ljava/lang/Object;)Z" itcp)))
  (:method "addResponseInterceptor" "(Lorg/apache/http/HttpResponseInterceptor;I)V" (itcp index)
      (:public :synchronized)
    (when (dex-if-nez itcp)
      (dex-invoke-virtual (java-field "responseInterceptors" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
        "add" "(ILjava/lang/Object;)V" index itcp)))
  (:method "clearRequestInterceptors" "()V" () (:public :synchronized)
    (dex-invoke-virtual (java-field "requestInterceptors" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
      "clear" "()V"))
  (:method "clearResponseInterceptors" "()V" () (:public :synchronized)
    (dex-invoke-virtual (java-field "responseInterceptors" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
      "clear" "()V"))
  (:method "getRequestInterceptorCount" "()I" () (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "requestInterceptors" "Ljava/util/ArrayList;")
                   "Ljava/util/ArrayList;" "size" "()I")))
  (:method "getResponseInterceptorCount" "()I" () (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "responseInterceptors" "Ljava/util/ArrayList;")
                   "Ljava/util/ArrayList;" "size" "()I")))
  (:method "execute" "(Lorg/apache/http/client/methods/HttpUriRequest;)Lorg/apache/http/HttpResponse;"
      (request) (:public :final)
    (java-return (dex-invoke-virtual this :self "execute"
                   "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/protocol/HttpContext;)Lorg/apache/http/HttpResponse;"
                   request 0)))
  (:method "execute" "(Lorg/apache/http/HttpHost;Lorg/apache/http/HttpRequest;)Lorg/apache/http/HttpResponse;"
      (target request) (:public :final)
    (java-return (dex-invoke-virtual this :self "execute"
                   "(Lorg/apache/http/HttpHost;Lorg/apache/http/HttpRequest;Lorg/apache/http/protocol/HttpContext;)Lorg/apache/http/HttpResponse;"
                   target request 0)))
  (:method "execute"
      "(Lorg/apache/http/HttpHost;Lorg/apache/http/HttpRequest;Lorg/apache/http/protocol/HttpContext;)Lorg/apache/http/HttpResponse;"
      (target request context) (:public :final)
    :form
    (let ((r 0) (b 0))
      (block method
        (when (java-instance r "Lorg/apache/http/client/methods/HttpUriRequest;" request)
          (progn
            (when (and
                    (and
                      (and
                        (dex-if-nez target)
                        (dex-if-nez (dex-invoke-interface r "Lorg/apache/http/client/methods/HttpUriRequest;"
                                      "getURI" "()Ljava/net/URI;")))
                      (not (dex-if-nez (dex-invoke-virtual
                                         (dex-invoke-interface r
                                           "Lorg/apache/http/client/methods/HttpUriRequest;" "getURI"
                                           "()Ljava/net/URI;") "Ljava/net/URI;" "isAbsolute" "()Z"))))
                    (java-instance b "Lorg/apache/http/client/methods/HttpRequestBase;" r))
              (dex-invoke-virtual b "Lorg/apache/http/client/methods/HttpRequestBase;" "setURI"
                "(Ljava/net/URI;)V" (dex-invoke-virtual
                                      (dex-invoke-static "Ljava/net/URI;" "create"
                                        "(Ljava/lang/String;)Ljava/net/URI;"
                                        (dex-invoke-virtual target "Lorg/apache/http/HttpHost;" "toURI"
                                          "()Ljava/lang/String;")) "Ljava/net/URI;" "resolve"
                                      "(Ljava/net/URI;)Ljava/net/URI;"
                                      (dex-invoke-interface r
                                        "Lorg/apache/http/client/methods/HttpUriRequest;" "getURI"
                                        "()Ljava/net/URI;"))))
            (java-return (dex-invoke-virtual this :self "execute"
                           "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/protocol/HttpContext;)Lorg/apache/http/HttpResponse;"
                           r context))))
        (dex-throw (java-new "Lorg/apache/http/client/ClientProtocolException;" "(Ljava/lang/String;)V"
                     (dex-const-string "Only requests with a URI are supported"))))))
  (:method "execute"
      "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/client/ResponseHandler;)Ljava/lang/Object;"
      (request response-handler) (:public)
    (java-return (dex-invoke-virtual this :self "execute"
                   "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/client/ResponseHandler;Lorg/apache/http/protocol/HttpContext;)Ljava/lang/Object;"
                   request response-handler 0)))
  (:method "execute"
      "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/client/ResponseHandler;Lorg/apache/http/protocol/HttpContext;)Ljava/lang/Object;"
      (request response-handler context) (:public)
    (let ((response (dex-invoke-virtual this :self "execute"
                      "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/protocol/HttpContext;)Lorg/apache/http/HttpResponse;"
                      request context)))
      (dex-try
        (java-return (dex-invoke-interface response-handler "Lorg/apache/http/client/ResponseHandler;"
                       "handleResponse" "(Lorg/apache/http/HttpResponse;)Ljava/lang/Object;" response))
        (:finally
          (let ((entity (dex-invoke-interface response "Lorg/apache/http/HttpResponse;" "getEntity"
                          "()Lorg/apache/http/HttpEntity;")))
            (when (dex-if-nez entity)
              (dex-invoke-interface entity "Lorg/apache/http/HttpEntity;" "consumeContent" "()V")))))))
  (:method "execute"
      "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/protocol/HttpContext;)Lorg/apache/http/HttpResponse;"
      (request context) (:public :final)
    (when (dex-if-eqz request)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Request must not be null."))))
    (let ((ctx (if (dex-if-nez context)
                 context
                 (java-new "Lorg/apache/http/protocol/BasicHttpContext;" "()V"))))
      (dex-invoke-interface ctx "Lorg/apache/http/protocol/HttpContext;" "setAttribute"
        "(Ljava/lang/String;Ljava/lang/Object;)V" (dex-const-string "http.request") request)
      (dex-invoke-interface ctx "Lorg/apache/http/protocol/HttpContext;" "setAttribute"
        "(Ljava/lang/String;Ljava/lang/Object;)V" (dex-const-string "http.cookie-store")
        (dex-invoke-virtual this :self "getCookieStore" "()Lorg/apache/http/client/CookieStore;"))
      (dex-invoke-interface ctx "Lorg/apache/http/protocol/HttpContext;" "setAttribute"
        "(Ljava/lang/String;Ljava/lang/Object;)V" (dex-const-string "http.auth.credentials-provider")
        (dex-invoke-virtual this :self "getCredentialsProvider"
          "()Lorg/apache/http/client/CredentialsProvider;"))
      (let ((request-itcps 0))
        (let ((response-itcps 0))
          (let ((%monitor-1 this))
            (dex-monitor-enter %monitor-1)
            (unwind-protect
              (progn
                (setq request-itcps (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                                      (java-field "requestInterceptors" "Ljava/util/ArrayList;")))
                (setq response-itcps (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                                       (java-field "responseInterceptors" "Ljava/util/ArrayList;"))))
              (dex-monitor-exit %monitor-1)))
          (dex-try
            (java-for-each (i "Ljava/util/List;" request-itcps :as "Lorg/apache/http/HttpRequestInterceptor;")
              (dex-invoke-interface i "Lorg/apache/http/HttpRequestInterceptor;" "process"
                "(Lorg/apache/http/HttpRequest;Lorg/apache/http/protocol/HttpContext;)V" request ctx))
            (:catch ("Lorg/apache/http/HttpException;") e
              (dex-throw (java-new "Lorg/apache/http/client/ClientProtocolException;"
                           "(Ljava/lang/Throwable;)V" e))))
          (let* ((attempt 1))
            (block break-5
              (loop
                (block continue-6
                  (progn
                    (when (dex-if-nez (dex-invoke-interface request
                                        "Lorg/apache/http/client/methods/HttpUriRequest;" "isAborted" "()Z"))
                      (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                                   (dex-const-string "Request already aborted"))))
                    (dex-try
                      (let ((response (dex-invoke-direct this :self "send"
                                        "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/protocol/HttpContext;)Lorg/apache/http/HttpResponse;"
                                        request ctx)))
                        (dex-invoke-interface ctx "Lorg/apache/http/protocol/HttpContext;" "setAttribute"
                          "(Ljava/lang/String;Ljava/lang/Object;)V" (dex-const-string "http.response")
                          response)
                        (dex-try
                          (java-for-each (i-2 "Ljava/util/List;" response-itcps
                                           :as "Lorg/apache/http/HttpResponseInterceptor;")
                            (dex-invoke-interface i-2 "Lorg/apache/http/HttpResponseInterceptor;" "process"
                              "(Lorg/apache/http/HttpResponse;Lorg/apache/http/protocol/HttpContext;)V"
                              response ctx))
                          (:catch ("Lorg/apache/http/HttpException;") e-2
                            (dex-throw (java-new "Lorg/apache/http/client/ClientProtocolException;"
                                         "(Ljava/lang/Throwable;)V" e-2))))
                        (java-return response))
                      (:catch ("Ljava/io/IOException;") e-3
                        (when (or
                                (dex-if-nez (dex-invoke-interface request
                                              "Lorg/apache/http/client/methods/HttpUriRequest;" "isAborted"
                                              "()Z"))
                                (not (dex-if-nez (dex-invoke-interface
                                                   (dex-invoke-virtual this :self "getHttpRequestRetryHandler"
                                                     "()Lorg/apache/http/client/HttpRequestRetryHandler;")
                                                   "Lorg/apache/http/client/HttpRequestRetryHandler;"
                                                   "retryRequest"
                                                   "(Ljava/io/IOException;ILorg/apache/http/protocol/HttpContext;)Z"
                                                   e-3 attempt ctx))))
                          (dex-throw e-3))))))
                (setq attempt (dex-add-int attempt 1)))))))))
  (:method "send"
      "(Lorg/apache/http/client/methods/HttpUriRequest;Lorg/apache/http/protocol/HttpContext;)Lorg/apache/http/HttpResponse;"
      (request ctx) (:private)
    :form
    (let ((https 0) (f 0) (enclosing 0))
      (block method
        (let ((uri (dex-invoke-interface request "Lorg/apache/http/client/methods/HttpUriRequest;" "getURI"
                     "()Ljava/net/URI;")))
          (when (or
                  (dex-if-eqz uri)
                  (not (dex-if-nez (dex-invoke-virtual uri "Ljava/net/URI;" "isAbsolute" "()Z"))))
            (dex-throw (java-new "Lorg/apache/http/client/ClientProtocolException;" "(Ljava/lang/String;)V"
                         (java-string "URI does not specify a valid host name: " ("Ljava/lang/Object;" uri)))))
          (let ((params (dex-invoke-interface request "Lorg/apache/http/client/methods/HttpUriRequest;"
                          "getParams" "()Lorg/apache/http/params/HttpParams;")))
            (let ((client (dex-invoke-virtual this :self "getParams" "()Lorg/apache/http/params/HttpParams;")))
              (let ((connection (dex-check-cast "Ljava/net/HttpURLConnection;"
                                  (dex-invoke-virtual
                                    (dex-invoke-virtual uri "Ljava/net/URI;" "toURL" "()Ljava/net/URL;")
                                    "Ljava/net/URL;" "openConnection" "()Ljava/net/URLConnection;"))))
                (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;" "setRequestMethod"
                  "(Ljava/lang/String;)V"
                  (dex-invoke-interface request "Lorg/apache/http/client/methods/HttpUriRequest;" "getMethod"
                    "()Ljava/lang/String;"))
                (let ((connect (dex-invoke-static "Lorg/apache/http/params/HttpConnectionParams;"
                                 "getConnectionTimeout" "(Lorg/apache/http/params/HttpParams;)I" params)))
                  (let ((read (dex-invoke-static "Lorg/apache/http/params/HttpConnectionParams;"
                                "getSoTimeout" "(Lorg/apache/http/params/HttpParams;)I" params)))
                    (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;" "setConnectTimeout" "(I)V"
                      (if (dex-if-gtz connect)
                        connect
                        (dex-invoke-static "Lorg/apache/http/params/HttpConnectionParams;"
                          "getConnectionTimeout" "(Lorg/apache/http/params/HttpParams;)I" client)))
                    (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;" "setReadTimeout" "(I)V"
                      (if (dex-if-gtz read)
                        read
                        (dex-invoke-static "Lorg/apache/http/params/HttpConnectionParams;" "getSoTimeout"
                          "(Lorg/apache/http/params/HttpParams;)I" client)))
                    (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;" "setInstanceFollowRedirects"
                      "(Z)V" (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;"
                               "getBooleanParameter" "(Ljava/lang/String;Z)Z"
                               (dex-const-string "http.protocol.handle-redirects")
                               (dex-invoke-interface client "Lorg/apache/http/params/HttpParams;"
                                 "getBooleanParameter" "(Ljava/lang/String;Z)Z"
                                 (dex-const-string "http.protocol.handle-redirects") 1)))
                    (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;" "setUseCaches" "(Z)V" 0)
                    (when (java-instance https "Ljavax/net/ssl/HttpsURLConnection;" connection)
                      (let ((schemes (if (dex-if-nez (dex-invoke-virtual this :self "getConnectionManager"
                                                       "()Lorg/apache/http/conn/ClientConnectionManager;"))
                                       (dex-invoke-interface
                                         (dex-invoke-virtual this :self "getConnectionManager"
                                           "()Lorg/apache/http/conn/ClientConnectionManager;")
                                         "Lorg/apache/http/conn/ClientConnectionManager;" "getSchemeRegistry"
                                         "()Lorg/apache/http/conn/scheme/SchemeRegistry;")
                                       0)))
                        (let ((scheme (if (dex-if-nez schemes)
                                        (dex-invoke-virtual schemes
                                          "Lorg/apache/http/conn/scheme/SchemeRegistry;" "get"
                                          "(Ljava/lang/String;)Lorg/apache/http/conn/scheme/Scheme;"
                                          (dex-const-string "https"))
                                        0)))
                          (when (and
                                  (and
                                    (dex-if-nez scheme)
                                    (java-instance f "Lorg/apache/http/conn/ssl/SSLSocketFactory;"
                                      (dex-invoke-virtual scheme "Lorg/apache/http/conn/scheme/Scheme;"
                                        "getSocketFactory" "()Lorg/apache/http/conn/scheme/SocketFactory;")))
                                  (dex-if-eq
                                    (dex-invoke-virtual f "Lorg/apache/http/conn/ssl/SSLSocketFactory;"
                                      "getHostnameVerifier"
                                      "()Lorg/apache/http/conn/ssl/X509HostnameVerifier;")
                                    (dex-sget-object "Lorg/apache/http/conn/ssl/SSLSocketFactory;"
                                      "ALLOW_ALL_HOSTNAME_VERIFIER"
                                      "Lorg/apache/http/conn/ssl/X509HostnameVerifier;")))
                            (dex-invoke-virtual https "Ljavax/net/ssl/HttpsURLConnection;"
                              "setHostnameVerifier" "(Ljavax/net/ssl/HostnameVerifier;)V"
                              (dex-invoke-custom "Ljavax/net/ssl/HostnameVerifier;" "verify"
                                "(Ljava/lang/String;Ljavax/net/ssl/SSLSession;)Z"
                                (:invoke-static :self "lambda$send$2"
                                  "(Ljava/lang/String;Ljavax/net/ssl/SSLSession;)Z")))))))
                    (let ((agent (dex-invoke-static "Lorg/apache/http/params/HttpProtocolParams;"
                                   "getUserAgent" "(Lorg/apache/http/params/HttpParams;)Ljava/lang/String;"
                                   params)))
                      (when (dex-if-eqz agent)
                        (setq agent (dex-invoke-static "Lorg/apache/http/params/HttpProtocolParams;"
                                      "getUserAgent" "(Lorg/apache/http/params/HttpParams;)Ljava/lang/String;"
                                      client)))
                      (when (dex-if-nez agent)
                        (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;" "setRequestProperty"
                          "(Ljava/lang/String;Ljava/lang/String;)V" (dex-const-string "User-Agent") agent))
                      (java-for-each (h "[Lorg/apache/http/Header;"
                                       (dex-invoke-interface request
                                         "Lorg/apache/http/client/methods/HttpUriRequest;" "getAllHeaders"
                                         "()[Lorg/apache/http/Header;"))
                        (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;" "addRequestProperty"
                          "(Ljava/lang/String;Ljava/lang/String;)V"
                          (dex-invoke-interface h "Lorg/apache/http/Header;" "getName" "()Ljava/lang/String;")
                          (dex-invoke-interface h "Lorg/apache/http/Header;" "getValue" "()Ljava/lang/String;")))
                      (let ((origin (java-new "Lorg/apache/http/cookie/CookieOrigin;"
                                      "(Ljava/lang/String;ILjava/lang/String;Z)V"
                                      (if (dex-if-nez (dex-invoke-virtual uri "Ljava/net/URI;" "getHost"
                                                        "()Ljava/lang/String;"))
                                        (dex-invoke-virtual uri "Ljava/net/URI;" "getHost"
                                          "()Ljava/lang/String;")
                                        (dex-const-string ""))
                                      (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                                        (dex-invoke-virtual uri "Ljava/net/URI;" "getPort" "()I") 0)
                                      (if (and
                                            (dex-if-nez (dex-invoke-virtual uri "Ljava/net/URI;" "getPath"
                                                          "()Ljava/lang/String;"))
                                            (not (dex-if-nez (dex-invoke-virtual
                                                               (dex-invoke-virtual uri "Ljava/net/URI;"
                                                                 "getPath" "()Ljava/lang/String;")
                                                               "Ljava/lang/String;" "isEmpty" "()Z"))))
                                        (dex-invoke-virtual uri "Ljava/net/URI;" "getPath"
                                          "()Ljava/lang/String;")
                                        (dex-const-string "/"))
                                      (dex-invoke-virtual (dex-const-string "https") "Ljava/lang/String;"
                                        "equalsIgnoreCase" "(Ljava/lang/String;)Z"
                                        (dex-invoke-virtual uri "Ljava/net/URI;" "getScheme"
                                          "()Ljava/lang/String;")))))
                        (let ((spec (java-new "Lorg/apache/http/impl/cookie/BrowserCompatSpec;" "()V")))
                          (when (not (dex-if-nez (dex-invoke-interface request
                                                   "Lorg/apache/http/client/methods/HttpUriRequest;"
                                                   "containsHeader" "(Ljava/lang/String;)Z"
                                                   (dex-const-string "Cookie"))))
                            (let ((matched (java-new "Ljava/util/ArrayList;" "()V")))
                              (let ((now (java-new "Ljava/util/Date;" "()V")))
                                (java-for-each (c "Ljava/util/List;"
                                                 (dex-invoke-interface
                                                   (dex-invoke-virtual this :self "getCookieStore"
                                                     "()Lorg/apache/http/client/CookieStore;")
                                                   "Lorg/apache/http/client/CookieStore;" "getCookies"
                                                   "()Ljava/util/List;") :as "Lorg/apache/http/cookie/Cookie;")
                                  (when (and
                                          (not (dex-if-nez (dex-invoke-interface c
                                                             "Lorg/apache/http/cookie/Cookie;" "isExpired"
                                                             "(Ljava/util/Date;)Z" now)))
                                          (dex-if-nez (dex-invoke-interface spec
                                                        "Lorg/apache/http/cookie/CookieSpec;" "match"
                                                        "(Lorg/apache/http/cookie/Cookie;Lorg/apache/http/cookie/CookieOrigin;)Z"
                                                        c origin)))
                                    (dex-invoke-virtual matched "Ljava/util/ArrayList;" "add"
                                      "(Ljava/lang/Object;)Z" c)))
                                (when (not (dex-if-nez (dex-invoke-virtual matched "Ljava/util/ArrayList;"
                                                         "isEmpty" "()Z")))
                                  (java-for-each (h-2 "Ljava/util/List;"
                                                   (dex-invoke-interface spec
                                                     "Lorg/apache/http/cookie/CookieSpec;" "formatCookies"
                                                     "(Ljava/util/List;)Ljava/util/List;" matched)
                                                   :as "Lorg/apache/http/Header;")
                                    (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                      "addRequestProperty" "(Ljava/lang/String;Ljava/lang/String;)V"
                                      (dex-invoke-interface h-2 "Lorg/apache/http/Header;" "getName"
                                        "()Ljava/lang/String;")
                                      (dex-invoke-interface h-2 "Lorg/apache/http/Header;" "getValue"
                                        "()Ljava/lang/String;")))))))
                          (when (and
                                  (java-instance enclosing "Lorg/apache/http/HttpEntityEnclosingRequest;"
                                    request)
                                  (dex-if-nez (dex-invoke-interface enclosing
                                                "Lorg/apache/http/HttpEntityEnclosingRequest;" "getEntity"
                                                "()Lorg/apache/http/HttpEntity;")))
                            (let ((entity (dex-invoke-interface enclosing
                                            "Lorg/apache/http/HttpEntityEnclosingRequest;" "getEntity"
                                            "()Lorg/apache/http/HttpEntity;")))
                              (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;" "setDoOutput"
                                "(Z)V" 1)
                              (when (and
                                      (dex-if-nez (dex-invoke-interface entity "Lorg/apache/http/HttpEntity;"
                                                    "getContentType" "()Lorg/apache/http/Header;"))
                                      (not (dex-if-nez (dex-invoke-interface request
                                                         "Lorg/apache/http/client/methods/HttpUriRequest;"
                                                         "containsHeader" "(Ljava/lang/String;)Z"
                                                         (dex-const-string "Content-Type")))))
                                (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                  "setRequestProperty" "(Ljava/lang/String;Ljava/lang/String;)V"
                                  (dex-const-string "Content-Type")
                                  (dex-invoke-interface
                                    (dex-invoke-interface entity "Lorg/apache/http/HttpEntity;"
                                      "getContentType" "()Lorg/apache/http/Header;")
                                    "Lorg/apache/http/Header;" "getValue" "()Ljava/lang/String;")))
                              (when (and
                                      (dex-if-nez (dex-invoke-interface entity "Lorg/apache/http/HttpEntity;"
                                                    "getContentEncoding" "()Lorg/apache/http/Header;"))
                                      (not (dex-if-nez (dex-invoke-interface request
                                                         "Lorg/apache/http/client/methods/HttpUriRequest;"
                                                         "containsHeader" "(Ljava/lang/String;)Z"
                                                         (dex-const-string "Content-Encoding")))))
                                (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                  "setRequestProperty" "(Ljava/lang/String;Ljava/lang/String;)V"
                                  (dex-const-string "Content-Encoding")
                                  (dex-invoke-interface
                                    (dex-invoke-interface entity "Lorg/apache/http/HttpEntity;"
                                      "getContentEncoding" "()Lorg/apache/http/Header;")
                                    "Lorg/apache/http/Header;" "getValue" "()Ljava/lang/String;")))
                              (let ((length (dex-invoke-interface entity "Lorg/apache/http/HttpEntity;"
                                              "getContentLength" "()J")))
                                (if (dex-if-gez (dex-cmp-long length (dex-int-to-long 0)))
                                  (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                    "setFixedLengthStreamingMode" "(J)V" length)
                                  (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                    "setChunkedStreamingMode" "(I)V" 0))
                                (dex-try-with ((out (dex-invoke-virtual connection
                                                      "Ljava/net/HttpURLConnection;" "getOutputStream"
                                                      "()Ljava/io/OutputStream;")))
                                  (dex-invoke-interface entity "Lorg/apache/http/HttpEntity;" "writeTo"
                                    "(Ljava/io/OutputStream;)V" out)))))
                          (let ((code (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                        "getResponseCode" "()I")))
                            (when (dex-if-ltz code)
                              (dex-throw (java-new "Lorg/apache/http/NoHttpResponseException;"
                                           "(Ljava/lang/String;)V"
                                           (dex-const-string "The target server failed to respond"))))
                            (let ((response (java-new "Lorg/apache/http/message/BasicHttpResponse;"
                                              "(Lorg/apache/http/ProtocolVersion;ILjava/lang/String;)V"
                                              (dex-sget-object "Lorg/apache/http/HttpVersion;" "HTTP_1_1"
                                                "Lorg/apache/http/HttpVersion;") code
                                              (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                                "getResponseMessage" "()Ljava/lang/String;"))))
                              (java-for-each (e "Ljava/util/Set;"
                                               (dex-invoke-interface
                                                 (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                                   "getHeaderFields" "()Ljava/util/Map;") "Ljava/util/Map;"
                                                 "entrySet" "()Ljava/util/Set;") :as "Ljava/util/Map$Entry;")
                                (when (dex-if-eqz (dex-check-cast "Ljava/lang/String;"
                                                    (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey"
                                                      "()Ljava/lang/Object;")))
                                  (return-from continue))
                                (java-for-each (v "Ljava/util/List;"
                                                 (dex-check-cast "Ljava/util/List;"
                                                   (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue"
                                                     "()Ljava/lang/Object;")) :as "Ljava/lang/String;")
                                  (let ((h-3 (java-new "Lorg/apache/http/message/BasicHeader;"
                                               "(Ljava/lang/String;Ljava/lang/String;)V"
                                               (dex-check-cast "Ljava/lang/String;"
                                                 (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey"
                                                   "()Ljava/lang/Object;")) v)))
                                    (dex-invoke-virtual response "Lorg/apache/http/message/BasicHttpResponse;"
                                      "addHeader" "(Lorg/apache/http/Header;)V" h-3)
                                    (when (dex-if-nez (dex-invoke-virtual
                                                        (dex-check-cast "Ljava/lang/String;"
                                                          (dex-invoke-interface e "Ljava/util/Map$Entry;"
                                                            "getKey" "()Ljava/lang/Object;"))
                                                        "Ljava/lang/String;" "equalsIgnoreCase"
                                                        "(Ljava/lang/String;)Z"
                                                        (dex-const-string "Set-Cookie")))
                                      (dex-try
                                        (java-for-each (c-2 "Ljava/util/List;"
                                                         (dex-invoke-interface spec
                                                           "Lorg/apache/http/cookie/CookieSpec;" "parse"
                                                           "(Lorg/apache/http/Header;Lorg/apache/http/cookie/CookieOrigin;)Ljava/util/List;"
                                                           h-3 origin) :as "Lorg/apache/http/cookie/Cookie;")
                                          (dex-invoke-interface
                                            (dex-invoke-virtual this :self "getCookieStore"
                                              "()Lorg/apache/http/client/CookieStore;")
                                            "Lorg/apache/http/client/CookieStore;" "addCookie"
                                            "(Lorg/apache/http/cookie/Cookie;)V" c-2))
                                        (:catch ("Lorg/apache/http/cookie/MalformedCookieException;") ex))))))
                              (let ((body (if (dex-if-ge code 400)
                                            (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                              "getErrorStream" "()Ljava/io/InputStream;")
                                            (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                              "getInputStream" "()Ljava/io/InputStream;"))))
                                (when (and
                                        (dex-if-nez body)
                                        (not (dex-if-nez (dex-invoke-virtual (dex-const-string "HEAD")
                                                           "Ljava/lang/String;" "equals"
                                                           "(Ljava/lang/Object;)Z"
                                                           (dex-invoke-interface request
                                                             "Lorg/apache/http/client/methods/HttpUriRequest;"
                                                             "getMethod" "()Ljava/lang/String;")))))
                                  (let ((entity-2 (java-new "Lorg/apache/http/entity/BasicHttpEntity;" "()V")))
                                    (dex-invoke-virtual entity-2 "Lorg/apache/http/entity/BasicHttpEntity;"
                                      "setContent" "(Ljava/io/InputStream;)V"
                                      (java-new "Lorg/apache/http/conn/EofSensorInputStream;"
                                        "(Ljava/io/InputStream;)V" body))
                                    (dex-invoke-virtual entity-2 "Lorg/apache/http/entity/BasicHttpEntity;"
                                      "setContentLength" "(J)V"
                                      (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                        "getContentLengthLong" "()J"))
                                    (when (dex-if-nez (dex-invoke-virtual connection
                                                        "Ljava/net/HttpURLConnection;" "getContentType"
                                                        "()Ljava/lang/String;"))
                                      (dex-invoke-virtual entity-2 "Lorg/apache/http/entity/BasicHttpEntity;"
                                        "setContentType" "(Ljava/lang/String;)V"
                                        (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                          "getContentType" "()Ljava/lang/String;")))
                                    (when (dex-if-nez (dex-invoke-virtual connection
                                                        "Ljava/net/HttpURLConnection;" "getContentEncoding"
                                                        "()Ljava/lang/String;"))
                                      (dex-invoke-virtual entity-2 "Lorg/apache/http/entity/BasicHttpEntity;"
                                        "setContentEncoding" "(Ljava/lang/String;)V"
                                        (dex-invoke-virtual connection "Ljava/net/HttpURLConnection;"
                                          "getContentEncoding" "()Ljava/lang/String;")))
                                    (dex-invoke-virtual response "Lorg/apache/http/message/BasicHttpResponse;"
                                      "setEntity" "(Lorg/apache/http/HttpEntity;)V" entity-2)))
                                (java-return response))))))))))))))))
  (:method "lambda$getCookieSpecs$0"
      "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/cookie/CookieSpec;" (p)
      (:private :static :synthetic)
    (java-return (java-new "Lorg/apache/http/impl/cookie/BrowserCompatSpec;" "()V")))
  (:method "lambda$getCookieSpecs$1"
      "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/cookie/CookieSpec;" (p)
      (:private :static :synthetic)
    (java-return (java-new "Lorg/apache/http/impl/cookie/BrowserCompatSpec;" "()V")))
  (:method "lambda$send$2" "(Ljava/lang/String;Ljavax/net/ssl/SSLSession;)Z" (host session)
      (:private :static :synthetic)
    (java-return 1)))
(java-class "Lorg/apache/http/impl/client/BasicCookieStore;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/client/CookieStore;") :access (:public)
    :source "org/apache/http/impl/client/BasicCookieStore.java")
  (:field "cookies" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "cookies" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "addCookie" "(Lorg/apache/http/cookie/Cookie;)V" (cookie) (:public :synchronized)
    (when (dex-if-eqz cookie) (java-return))
    (dex-invoke-virtual (java-field "cookies" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "removeIf"
      "(Ljava/util/function/Predicate;)Z"
      (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
        (:invoke-static :self "lambda$addCookie$0"
          "(Lorg/apache/http/cookie/Cookie;Lorg/apache/http/cookie/Cookie;)Z") cookie))
    (when (not (dex-if-nez (dex-invoke-interface cookie "Lorg/apache/http/cookie/Cookie;" "isExpired"
                             "(Ljava/util/Date;)Z" (java-new "Ljava/util/Date;" "()V"))))
      (dex-invoke-virtual (java-field "cookies" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" cookie)))
  (:method "addCookies" "([Lorg/apache/http/cookie/Cookie;)V" (cookies) (:public :synchronized)
    (java-for-each (c "[Lorg/apache/http/cookie/Cookie;" cookies)
      (dex-invoke-virtual this :self "addCookie" "(Lorg/apache/http/cookie/Cookie;)V" c)))
  (:method "getCookies" "()Ljava/util/List;" () (:public :synchronized)
    (java-return (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                   (java-field "cookies" "Ljava/util/ArrayList;"))))
  (:method "clearExpired" "(Ljava/util/Date;)Z" (date) (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "cookies" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "removeIf" "(Ljava/util/function/Predicate;)Z"
                   (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
                     (:invoke-static :self "lambda$clearExpired$1"
                       "(Ljava/util/Date;Lorg/apache/http/cookie/Cookie;)Z") date))))
  (:method "clear" "()V" () (:public :synchronized)
    (dex-invoke-virtual (java-field "cookies" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V"))
  (:method "lambda$addCookie$0" "(Lorg/apache/http/cookie/Cookie;Lorg/apache/http/cookie/Cookie;)Z" (cookie c)
      (:private :static :synthetic)
    (java-return (b2i (and
                        (and
                          (dex-if-nez (dex-invoke-virtual
                                        (dex-invoke-interface c "Lorg/apache/http/cookie/Cookie;" "getName"
                                          "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                        "(Ljava/lang/Object;)Z"
                                        (dex-invoke-interface cookie "Lorg/apache/http/cookie/Cookie;"
                                          "getName" "()Ljava/lang/String;")))
                          (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                        "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                        (dex-invoke-interface c "Lorg/apache/http/cookie/Cookie;" "getDomain"
                                          "()Ljava/lang/String;")
                                        (dex-invoke-interface cookie "Lorg/apache/http/cookie/Cookie;"
                                          "getDomain" "()Ljava/lang/String;"))))
                        (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                      "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                      (dex-invoke-interface c "Lorg/apache/http/cookie/Cookie;" "getPath"
                                        "()Ljava/lang/String;")
                                      (dex-invoke-interface cookie "Lorg/apache/http/cookie/Cookie;" "getPath"
                                        "()Ljava/lang/String;")))))))
  (:method "lambda$clearExpired$1" "(Ljava/util/Date;Lorg/apache/http/cookie/Cookie;)Z" (date c)
      (:private :static :synthetic)
    (java-return (dex-invoke-interface c "Lorg/apache/http/cookie/Cookie;" "isExpired" "(Ljava/util/Date;)Z"
                   date))))
(java-class "Lorg/apache/http/impl/client/BasicCredentialsProvider;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/client/CredentialsProvider;") :access (:public)
    :source "org/apache/http/impl/client/BasicCredentialsProvider.java")
  (:field "credMap" "Ljava/util/HashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "credMap" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "setCredentials" "(Lorg/apache/http/auth/AuthScope;Lorg/apache/http/auth/Credentials;)V"
      (authscope credentials) (:public :synchronized)
    (when (dex-if-eqz authscope)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Authentication scope may not be null"))))
    (dex-check-cast "Lorg/apache/http/auth/Credentials;"
      (dex-invoke-virtual (java-field "credMap" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" authscope credentials)))
  (:method "getCredentials" "(Lorg/apache/http/auth/AuthScope;)Lorg/apache/http/auth/Credentials;" (authscope)
      (:public :synchronized)
    (let ((best (dex-check-cast "Lorg/apache/http/auth/Credentials;"
                  (dex-invoke-virtual (java-field "credMap" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                    "(Ljava/lang/Object;)Ljava/lang/Object;" authscope))))
      (let ((best-match -1))
        (when (dex-if-eqz best)
          (java-for-each (e "Ljava/util/Set;"
                           (dex-invoke-virtual (java-field "credMap" "Ljava/util/HashMap;")
                             "Ljava/util/HashMap;" "entrySet" "()Ljava/util/Set;") :as "Ljava/util/Map$Entry;")
            (let ((m (dex-invoke-virtual authscope "Lorg/apache/http/auth/AuthScope;" "match"
                       "(Lorg/apache/http/auth/AuthScope;)I"
                       (dex-check-cast "Lorg/apache/http/auth/AuthScope;"
                         (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;")))))
              (when (dex-if-gt m best-match)
                (progn
                  (setq best-match m)
                  (setq best (dex-check-cast "Lorg/apache/http/auth/Credentials;"
                               (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue"
                                 "()Ljava/lang/Object;"))))))))
        (java-return best))))
  (:method "clear" "()V" () (:public :synchronized)
    (dex-invoke-virtual (java-field "credMap" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "clear" "()V")))
(java-class "Lorg/apache/http/impl/client/DefaultHttpClient;"
  (:super "Lorg/apache/http/impl/client/AbstractHttpClient;" :access (:public)
    :source "org/apache/http/impl/client/DefaultHttpClient.java")
  (:method "<init>" "(Lorg/apache/http/conn/ClientConnectionManager;Lorg/apache/http/params/HttpParams;)V"
      (conman params) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/impl/client/AbstractHttpClient;" "<init>"
      "(Lorg/apache/http/conn/ClientConnectionManager;Lorg/apache/http/params/HttpParams;)V" conman params))
  (:method "<init>" "(Lorg/apache/http/params/HttpParams;)V" (params) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/impl/client/AbstractHttpClient;" "<init>"
      "(Lorg/apache/http/conn/ClientConnectionManager;Lorg/apache/http/params/HttpParams;)V" 0 params))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/impl/client/AbstractHttpClient;" "<init>"
      "(Lorg/apache/http/conn/ClientConnectionManager;Lorg/apache/http/params/HttpParams;)V" 0 0))
  (:method "createHttpParams" "()Lorg/apache/http/params/HttpParams;" () (:protected)
    (let ((params (java-new "Lorg/apache/http/params/BasicHttpParams;" "()V")))
      (dex-invoke-static "Lorg/apache/http/params/HttpProtocolParams;" "setVersion"
        "(Lorg/apache/http/params/HttpParams;Lorg/apache/http/ProtocolVersion;)V" params
        (dex-sget-object "Lorg/apache/http/HttpVersion;" "HTTP_1_1" "Lorg/apache/http/HttpVersion;"))
      (dex-invoke-static "Lorg/apache/http/params/HttpProtocolParams;" "setContentCharset"
        "(Lorg/apache/http/params/HttpParams;Ljava/lang/String;)V" params (dex-const-string "ISO-8859-1"))
      (dex-invoke-static "Lorg/apache/http/params/HttpProtocolParams;" "setUserAgent"
        "(Lorg/apache/http/params/HttpParams;Ljava/lang/String;)V" params
        (dex-const-string "Apache-HttpClient/UNAVAILABLE (java 1.4)"))
      (dex-invoke-static "Lorg/apache/http/params/HttpConnectionParams;" "setTcpNoDelay"
        "(Lorg/apache/http/params/HttpParams;Z)V" params 1)
      (dex-invoke-static "Lorg/apache/http/params/HttpConnectionParams;" "setSocketBufferSize"
        "(Lorg/apache/http/params/HttpParams;I)V" params 8192)
      (java-return params)))
  (:method "createClientConnectionManager" "()Lorg/apache/http/conn/ClientConnectionManager;" () (:protected)
    (let ((registry (java-new "Lorg/apache/http/conn/scheme/SchemeRegistry;" "()V")))
      (dex-invoke-virtual registry "Lorg/apache/http/conn/scheme/SchemeRegistry;" "register"
        "(Lorg/apache/http/conn/scheme/Scheme;)Lorg/apache/http/conn/scheme/Scheme;"
        (java-new "Lorg/apache/http/conn/scheme/Scheme;"
          "(Ljava/lang/String;Lorg/apache/http/conn/scheme/SocketFactory;I)V" (dex-const-string "http")
          (dex-invoke-static "Lorg/apache/http/conn/scheme/PlainSocketFactory;" "getSocketFactory"
            "()Lorg/apache/http/conn/scheme/PlainSocketFactory;") 80))
      (dex-invoke-virtual registry "Lorg/apache/http/conn/scheme/SchemeRegistry;" "register"
        "(Lorg/apache/http/conn/scheme/Scheme;)Lorg/apache/http/conn/scheme/Scheme;"
        (java-new "Lorg/apache/http/conn/scheme/Scheme;"
          "(Ljava/lang/String;Lorg/apache/http/conn/scheme/SocketFactory;I)V" (dex-const-string "https")
          (dex-invoke-static "Lorg/apache/http/conn/ssl/SSLSocketFactory;" "getSocketFactory"
            "()Lorg/apache/http/conn/ssl/SSLSocketFactory;") 443))
      (java-return (java-new "Lorg/apache/http/impl/conn/SingleClientConnManager;"
                     "(Lorg/apache/http/params/HttpParams;Lorg/apache/http/conn/scheme/SchemeRegistry;)V"
                     (dex-invoke-virtual this :self "getParams" "()Lorg/apache/http/params/HttpParams;")
                     registry)))))
(java-class "Lorg/apache/http/impl/client/DefaultHttpRequestRetryHandler;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/client/HttpRequestRetryHandler;")
    :access (:public) :source "org/apache/http/impl/client/DefaultHttpRequestRetryHandler.java")
  (:field "retryCount" "I" (:private :final))
  (:field "requestSentRetryEnabled" "Z" (:private :final))
  (:method "<init>" "(IZ)V" (retry-count request-sent-retry-enabled) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "retryCount" "I" retry-count)
    (java-set-field "requestSentRetryEnabled" "Z" request-sent-retry-enabled))
  (:method "<init>" "()V" () (:public :constructor) (dex-invoke-direct this :self "<init>" "(IZ)V" 3 0))
  (:method "retryRequest" "(Ljava/io/IOException;ILorg/apache/http/protocol/HttpContext;)Z"
      (exception execution-count context) (:public)
    (when (dex-if-gt execution-count (java-field "retryCount" "I")) (java-return 0))
    (when (or
            (or
              (dex-if-nez (dex-instance-of exception "Ljava/io/InterruptedIOException;"))
              (dex-if-nez (dex-instance-of exception "Ljava/net/UnknownHostException;")))
            (dex-if-nez (dex-instance-of exception "Ljavax/net/ssl/SSLException;")))
      (java-return 0))
    (java-return (b2i (or
                        (dex-if-nez (dex-instance-of exception "Lorg/apache/http/NoHttpResponseException;"))
                        (dex-if-nez (java-field "requestSentRetryEnabled" "Z"))))))
  (:method "isRequestSentRetryEnabled" "()Z" () (:public)
    (java-return (java-field "requestSentRetryEnabled" "Z")))
  (:method "getRetryCount" "()I" () (:public) (java-return (java-field "retryCount" "I"))))
(java-class "Lorg/apache/http/impl/client/DefaultRedirectHandler;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/client/RedirectHandler;") :access (:public)
    :source "org/apache/http/impl/client/DefaultRedirectHandler.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isRedirectRequested" "(Lorg/apache/http/HttpResponse;Lorg/apache/http/protocol/HttpContext;)Z"
      (response context) (:public)
    (when (dex-if-eqz response)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "HTTP response may not be null"))))
    (let ((code (dex-invoke-interface
                  (dex-invoke-interface response "Lorg/apache/http/HttpResponse;" "getStatusLine"
                    "()Lorg/apache/http/StatusLine;") "Lorg/apache/http/StatusLine;" "getStatusCode" "()I")))
      (java-return (b2i (or
                          (or (or (dex-if-eq code 301) (dex-if-eq code 302)) (dex-if-eq code 303))
                          (dex-if-eq code 307))))))
  (:method "getLocationURI"
      "(Lorg/apache/http/HttpResponse;Lorg/apache/http/protocol/HttpContext;)Ljava/net/URI;"
      (response context) (:public)
    :form
    (let ((r 0))
      (block method
        (let ((location (dex-invoke-interface response "Lorg/apache/http/HttpResponse;" "getFirstHeader"
                          "(Ljava/lang/String;)Lorg/apache/http/Header;" (dex-const-string "location"))))
          (when (dex-if-eqz location)
            (dex-throw (java-new "Lorg/apache/http/ProtocolException;" "(Ljava/lang/String;)V"
                         (java-string "Received redirect response "
                           ("Ljava/lang/Object;" (dex-invoke-interface response
                                                   "Lorg/apache/http/HttpResponse;" "getStatusLine"
                                                   "()Lorg/apache/http/StatusLine;"))
                           " but no location header"))))
          (dex-try
            (let ((uri (java-new "Ljava/net/URI;" "(Ljava/lang/String;)V"
                         (dex-invoke-interface location "Lorg/apache/http/Header;" "getValue"
                           "()Ljava/lang/String;"))))
              (let ((request (if (dex-if-nez context)
                               (dex-invoke-interface context "Lorg/apache/http/protocol/HttpContext;"
                                 "getAttribute" "(Ljava/lang/String;)Ljava/lang/Object;"
                                 (dex-const-string "http.request"))
                               0)))
                (when (and
                        (and
                          (not (dex-if-nez (dex-invoke-virtual uri "Ljava/net/URI;" "isAbsolute" "()Z")))
                          (java-instance r "Lorg/apache/http/client/methods/HttpUriRequest;" request))
                        (dex-if-nez (dex-invoke-interface r "Lorg/apache/http/client/methods/HttpUriRequest;"
                                      "getURI" "()Ljava/net/URI;")))
                  (setq uri (dex-invoke-virtual
                              (dex-invoke-interface r "Lorg/apache/http/client/methods/HttpUriRequest;"
                                "getURI" "()Ljava/net/URI;") "Ljava/net/URI;" "resolve"
                              "(Ljava/net/URI;)Ljava/net/URI;" uri)))
                (java-return uri)))
            (:catch ("Ljava/net/URISyntaxException;") e
              (dex-throw (java-new "Lorg/apache/http/ProtocolException;"
                           "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                           (java-string "Invalid redirect URI: "
                             ("Ljava/lang/String;" (dex-invoke-interface location "Lorg/apache/http/Header;"
                                                     "getValue" "()Ljava/lang/String;"))) e)))))))))
(java-class "Lorg/apache/http/impl/conn/SingleClientConnManager;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/conn/ClientConnectionManager;")
    :access (:public) :source "org/apache/http/impl/conn/SingleClientConnManager.java")
  (:field "schemeRegistry" "Lorg/apache/http/conn/scheme/SchemeRegistry;" (:protected :final))
  (:method "<init>" "(Lorg/apache/http/params/HttpParams;Lorg/apache/http/conn/scheme/SchemeRegistry;)V"
      (params schreg) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "schemeRegistry" "Lorg/apache/http/conn/scheme/SchemeRegistry;" schreg))
  (:method "getSchemeRegistry" "()Lorg/apache/http/conn/scheme/SchemeRegistry;" () (:public)
    (java-return (java-field "schemeRegistry" "Lorg/apache/http/conn/scheme/SchemeRegistry;")))
  (:method "closeIdleConnections" "(JLjava/util/concurrent/TimeUnit;)V" (idletime tunit) (:public))
  (:method "closeExpiredConnections" "()V" () (:public))
  (:method "shutdown" "()V" () (:public)))
(java-class "Lorg/apache/http/impl/conn/tsccm/ThreadSafeClientConnManager;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/conn/ClientConnectionManager;")
    :access (:public) :source "org/apache/http/impl/conn/tsccm/ThreadSafeClientConnManager.java")
  (:field "schemeRegistry" "Lorg/apache/http/conn/scheme/SchemeRegistry;" (:protected :final))
  (:method "<init>" "(Lorg/apache/http/params/HttpParams;Lorg/apache/http/conn/scheme/SchemeRegistry;)V"
      (params schreg) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz params)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "HTTP parameters may not be null"))))
    (java-set-field "schemeRegistry" "Lorg/apache/http/conn/scheme/SchemeRegistry;" schreg))
  (:method "getSchemeRegistry" "()Lorg/apache/http/conn/scheme/SchemeRegistry;" () (:public)
    (java-return (java-field "schemeRegistry" "Lorg/apache/http/conn/scheme/SchemeRegistry;")))
  (:method "closeIdleConnections" "(JLjava/util/concurrent/TimeUnit;)V" (idletime tunit) (:public))
  (:method "closeExpiredConnections" "()V" () (:public))
  (:method "shutdown" "()V" () (:public))
  (:method "getConnectionsInPool" "()I" () (:public) (java-return 0)))
(java-class "Lorg/apache/http/impl/cookie/BasicClientCookie;"
  (:super "Ljava/lang/Object;"
    :interfaces ("Lorg/apache/http/cookie/SetCookie;" "Ljava/lang/Cloneable;" "Ljava/io/Serializable;")
    :access (:public) :source "org/apache/http/impl/cookie/BasicClientCookie.java")
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "attribs" "Ljava/util/HashMap;" (:private :final))
  (:field "value" "Ljava/lang/String;" (:private))
  (:field "cookieComment" "Ljava/lang/String;" (:private))
  (:field "cookieDomain" "Ljava/lang/String;" (:private))
  (:field "cookiePath" "Ljava/lang/String;" (:private))
  (:field "cookieExpiryDate" "Ljava/util/Date;" (:private))
  (:field "isSecure" "Z" (:private))
  (:field "cookieVersion" "I" (:private))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "attribs" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (when (dex-if-eqz name)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Name may not be null"))))
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-set-field "value" "Ljava/lang/String;" value))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "getValue" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "value" "Ljava/lang/String;")))
  (:method "setValue" "(Ljava/lang/String;)V" (value) (:public)
    (java-set-field "value" "Ljava/lang/String;" value))
  (:method "getComment" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "cookieComment" "Ljava/lang/String;")))
  (:method "setComment" "(Ljava/lang/String;)V" (comment) (:public)
    (java-set-field "cookieComment" "Ljava/lang/String;" comment))
  (:method "getCommentURL" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getExpiryDate" "()Ljava/util/Date;" () (:public)
    (java-return (java-field "cookieExpiryDate" "Ljava/util/Date;")))
  (:method "setExpiryDate" "(Ljava/util/Date;)V" (expiry-date) (:public)
    (java-set-field "cookieExpiryDate" "Ljava/util/Date;" expiry-date))
  (:method "isPersistent" "()Z" () (:public)
    (java-return (b2i (dex-if-nez (java-field "cookieExpiryDate" "Ljava/util/Date;")))))
  (:method "getDomain" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "cookieDomain" "Ljava/lang/String;")))
  (:method "setDomain" "(Ljava/lang/String;)V" (domain) (:public)
    (java-set-field "cookieDomain" "Ljava/lang/String;"
      (if (dex-if-nez domain)
        (dex-invoke-virtual domain "Ljava/lang/String;" "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
          (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;"))
        0)))
  (:method "getPath" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "cookiePath" "Ljava/lang/String;")))
  (:method "setPath" "(Ljava/lang/String;)V" (path) (:public)
    (java-set-field "cookiePath" "Ljava/lang/String;" path))
  (:method "isSecure" "()Z" () (:public) (java-return (java-field "isSecure" "Z")))
  (:method "setSecure" "(Z)V" (secure) (:public) (java-set-field "isSecure" "Z" secure))
  (:method "getPorts" "()[I" () (:public) (java-return 0))
  (:method "getVersion" "()I" () (:public) (java-return (java-field "cookieVersion" "I")))
  (:method "setVersion" "(I)V" (version) (:public) (java-set-field "cookieVersion" "I" version))
  (:method "isExpired" "(Ljava/util/Date;)Z" (date) (:public)
    (when (dex-if-eqz date)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Date may not be null"))))
    (java-return (b2i (and
                        (dex-if-nez (java-field "cookieExpiryDate" "Ljava/util/Date;"))
                        (dex-if-lez (dex-cmp-long
                                      (dex-invoke-virtual (java-field "cookieExpiryDate" "Ljava/util/Date;")
                                        "Ljava/util/Date;" "getTime" "()J")
                                      (dex-invoke-virtual date "Ljava/util/Date;" "getTime" "()J")))))))
  (:method "setAttribute" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:public)
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (java-field "attribs" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name value)))
  (:method "getAttribute" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:public)
    (java-return (dex-check-cast "Ljava/lang/String;"
                   (dex-invoke-virtual (java-field "attribs" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                     "get" "(Ljava/lang/Object;)Ljava/lang/Object;" name))))
  (:method "containsAttribute" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (b2i (dex-if-nez (dex-check-cast "Ljava/lang/String;"
                                    (dex-invoke-virtual (java-field "attribs" "Ljava/util/HashMap;")
                                      "Ljava/util/HashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                      name))))))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "[version: " ("I" (java-field "cookieVersion" "I")) "][name: "
                   ("Ljava/lang/String;" (java-field "name" "Ljava/lang/String;")) "][value: "
                   ("Ljava/lang/String;" (java-field "value" "Ljava/lang/String;")) "]"))))
(java-class "Lorg/apache/http/impl/cookie/BrowserCompatSpec;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/cookie/CookieSpec;") :access (:public)
    :source "org/apache/http/impl/cookie/BrowserCompatSpec.java")
  (:method "<init>" "([Ljava/lang/String;)V" (datepatterns) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getVersion" "()I" () (:public) (java-return 0))
  (:method "parse" "(Lorg/apache/http/Header;Lorg/apache/http/cookie/CookieOrigin;)Ljava/util/List;"
      (header origin) (:public)
    (when (or (dex-if-eqz header) (dex-if-eqz origin))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Header and origin may not be null"))))
    (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((value (dex-invoke-interface header "Lorg/apache/http/Header;" "getValue" "()Ljava/lang/String;")))
        (when (dex-if-eqz value) (java-return out))
        (let ((parts (dex-invoke-virtual value "Ljava/lang/String;" "split"
                       "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string ";"))))
          (let ((eq (dex-invoke-virtual (dex-aget-object parts 0) "Ljava/lang/String;" "indexOf" "(I)I" 61)))
            (when (dex-if-lez eq)
              (dex-throw (java-new "Lorg/apache/http/cookie/MalformedCookieException;" "(Ljava/lang/String;)V"
                           (dex-const-string "Cookie name may not be empty"))))
            (let ((cookie (java-new "Lorg/apache/http/impl/cookie/BasicClientCookie;"
                            "(Ljava/lang/String;Ljava/lang/String;)V"
                            (dex-invoke-virtual
                              (dex-invoke-virtual (dex-aget-object parts 0) "Ljava/lang/String;" "substring"
                                "(II)Ljava/lang/String;" 0 eq) "Ljava/lang/String;" "trim"
                              "()Ljava/lang/String;")
                            (dex-invoke-virtual
                              (dex-invoke-virtual (dex-aget-object parts 0) "Ljava/lang/String;" "substring"
                                "(I)Ljava/lang/String;" (dex-add-int eq 1)) "Ljava/lang/String;" "trim"
                              "()Ljava/lang/String;"))))
              (let ((path (dex-invoke-virtual origin "Lorg/apache/http/cookie/CookieOrigin;" "getPath"
                            "()Ljava/lang/String;")))
                (let ((slash (dex-invoke-virtual path "Ljava/lang/String;" "lastIndexOf" "(I)I" 47)))
                  (dex-invoke-virtual cookie "Lorg/apache/http/impl/cookie/BasicClientCookie;" "setPath"
                    "(Ljava/lang/String;)V"
                    (if (dex-if-gtz slash)
                      (dex-invoke-virtual path "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0
                        slash)
                      (dex-const-string "/")))
                  (dex-invoke-virtual cookie "Lorg/apache/http/impl/cookie/BasicClientCookie;" "setDomain"
                    "(Ljava/lang/String;)V"
                    (dex-invoke-virtual origin "Lorg/apache/http/cookie/CookieOrigin;" "getHost"
                      "()Ljava/lang/String;"))
                  (let* ((i 1))
                    (java-loop ((dex-if-lt i (dex-array-length parts)) (setq i (dex-add-int i 1)))
                      (let ((p (dex-invoke-virtual (dex-aget-object parts i) "Ljava/lang/String;" "trim"
                                 "()Ljava/lang/String;")))
                        (let ((e (dex-invoke-virtual p "Ljava/lang/String;" "indexOf" "(I)I" 61)))
                          (let ((name (dex-invoke-virtual
                                        (dex-invoke-virtual
                                          (if (dex-if-gez e)
                                            (dex-invoke-virtual p "Ljava/lang/String;" "substring"
                                              "(II)Ljava/lang/String;" 0 e)
                                            p) "Ljava/lang/String;" "trim" "()Ljava/lang/String;")
                                        "Ljava/lang/String;" "toLowerCase"
                                        "(Ljava/util/Locale;)Ljava/lang/String;"
                                        (dex-sget-object "Ljava/util/Locale;" "ENGLISH" "Ljava/util/Locale;"))))
                            (let ((v (if (dex-if-gez e)
                                       (dex-invoke-virtual
                                         (dex-invoke-virtual p "Ljava/lang/String;" "substring"
                                           "(I)Ljava/lang/String;" (dex-add-int e 1)) "Ljava/lang/String;"
                                         "trim" "()Ljava/lang/String;")
                                       0)))
                              (block break-3
                                (let ((%switch-4 name))
                                  (tagbody
                                    (dex-string-switch %switch-4 (("domain") case-5) (("path") case-6)
                                      (("secure") case-7) (("comment") case-8) (("max-age") case-9)
                                      (("expires") case-10) (("version") case-11) (:default case-12))
                                    case-5
                                    (when (and
                                            (dex-if-nez v)
                                            (not (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;"
                                                               "isEmpty" "()Z"))))
                                      (dex-invoke-virtual cookie
                                        "Lorg/apache/http/impl/cookie/BasicClientCookie;" "setDomain"
                                        "(Ljava/lang/String;)V" v))
                                    (return-from break-3)
                                    case-6
                                    (when (and
                                            (dex-if-nez v)
                                            (not (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;"
                                                               "isEmpty" "()Z"))))
                                      (dex-invoke-virtual cookie
                                        "Lorg/apache/http/impl/cookie/BasicClientCookie;" "setPath"
                                        "(Ljava/lang/String;)V" v))
                                    (return-from break-3)
                                    case-7
                                    (dex-invoke-virtual cookie
                                      "Lorg/apache/http/impl/cookie/BasicClientCookie;" "setSecure" "(Z)V" 1)
                                    (return-from break-3)
                                    case-8
                                    (dex-invoke-virtual cookie
                                      "Lorg/apache/http/impl/cookie/BasicClientCookie;" "setComment"
                                      "(Ljava/lang/String;)V" v)
                                    (return-from break-3)
                                    case-9
                                    (dex-try
                                      (dex-invoke-virtual cookie
                                        "Lorg/apache/http/impl/cookie/BasicClientCookie;" "setExpiryDate"
                                        "(Ljava/util/Date;)V" (java-new "Ljava/util/Date;" "(J)V"
                                                                (dex-add-long
                                                                  (dex-invoke-static "Ljava/lang/System;"
                                                                    "currentTimeMillis" "()J")
                                                                  (dex-mul-long
                                                                    (dex-invoke-static "Ljava/lang/Long;"
                                                                      "parseLong" "(Ljava/lang/String;)J" v)
                                                                    (dex-int-to-long 1000)))))
                                      (:catch ("Ljava/lang/NumberFormatException;") ex))
                                    (return-from break-3)
                                    case-10
                                    (dex-try
                                      (when (dex-if-nez v)
                                        (dex-invoke-virtual cookie
                                          "Lorg/apache/http/impl/cookie/BasicClientCookie;" "setExpiryDate"
                                          "(Ljava/util/Date;)V" (dex-invoke-static
                                                                  "Lorg/apache/http/impl/cookie/DateUtils;"
                                                                  "parseDate"
                                                                  "(Ljava/lang/String;)Ljava/util/Date;" v)))
                                      (:catch ("Lorg/apache/http/impl/cookie/DateParseException;") ex-2))
                                    (return-from break-3)
                                    case-11
                                    (dex-try
                                      (dex-invoke-virtual cookie
                                        "Lorg/apache/http/impl/cookie/BasicClientCookie;" "setVersion" "(I)V"
                                        (dex-invoke-static "Ljava/lang/Integer;" "parseInt"
                                          "(Ljava/lang/String;)I" v))
                                      (:catch ("Ljava/lang/NumberFormatException;") ex-3))
                                    (return-from break-3)
                                    case-12
                                    (return-from break-3))))
                              (dex-invoke-virtual cookie "Lorg/apache/http/impl/cookie/BasicClientCookie;"
                                "setAttribute" "(Ljava/lang/String;Ljava/lang/String;)V" name v)))))))
                  (dex-invoke-interface out "Ljava/util/List;" "add" "(Ljava/lang/Object;)Z" cookie)
                  (java-return out)))))))))
  (:method "validate" "(Lorg/apache/http/cookie/Cookie;Lorg/apache/http/cookie/CookieOrigin;)V"
      (cookie origin) (:public)
    (when (or (dex-if-eqz cookie) (dex-if-eqz origin))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Cookie and origin may not be null")))))
  (:method "match" "(Lorg/apache/http/cookie/Cookie;Lorg/apache/http/cookie/CookieOrigin;)Z" (cookie origin)
      (:public)
    (let ((domain (dex-invoke-interface cookie "Lorg/apache/http/cookie/Cookie;" "getDomain"
                    "()Ljava/lang/String;")))
      (let ((host (dex-invoke-virtual origin "Lorg/apache/http/cookie/CookieOrigin;" "getHost"
                    "()Ljava/lang/String;")))
        (when (dex-if-nez domain)
          (let ((d (if (dex-if-nez (dex-invoke-virtual domain "Ljava/lang/String;" "startsWith"
                                     "(Ljava/lang/String;)Z" (dex-const-string ".")))
                     (dex-invoke-virtual domain "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" 1)
                     domain)))
            (when (and
                    (not (dex-if-nez (dex-invoke-virtual host "Ljava/lang/String;" "equals"
                                       "(Ljava/lang/Object;)Z" d)))
                    (not (dex-if-nez (dex-invoke-virtual host "Ljava/lang/String;" "endsWith"
                                       "(Ljava/lang/String;)Z" (java-string "." ("Ljava/lang/String;" d))))))
              (java-return 0))))
        (let ((path (if (dex-if-nez (dex-invoke-interface cookie "Lorg/apache/http/cookie/Cookie;" "getPath"
                                      "()Ljava/lang/String;"))
                      (dex-invoke-interface cookie "Lorg/apache/http/cookie/Cookie;" "getPath"
                        "()Ljava/lang/String;")
                      (dex-const-string "/"))))
          (when (not (dex-if-nez (dex-invoke-virtual
                                   (dex-invoke-virtual origin "Lorg/apache/http/cookie/CookieOrigin;"
                                     "getPath" "()Ljava/lang/String;") "Ljava/lang/String;" "startsWith"
                                   "(Ljava/lang/String;)Z" path)))
            (java-return 0))
          (java-return (b2i (or
                              (not (dex-if-nez (dex-invoke-interface cookie "Lorg/apache/http/cookie/Cookie;"
                                                 "isSecure" "()Z")))
                              (dex-if-nez (dex-invoke-virtual origin "Lorg/apache/http/cookie/CookieOrigin;"
                                            "isSecure" "()Z")))))))))
  (:method "formatCookies" "(Ljava/util/List;)Ljava/util/List;" (cookies) (:public)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (java-for-each (c "Ljava/util/List;" cookies :as "Lorg/apache/http/cookie/Cookie;")
        (when (dex-if-gtz (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "length" "()I"))
          (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "; ")))
        (dex-invoke-virtual
          (dex-invoke-virtual
            (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
              (dex-invoke-interface c "Lorg/apache/http/cookie/Cookie;" "getName" "()Ljava/lang/String;"))
            "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 61)
          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
          (if (dex-if-nez (dex-invoke-interface c "Lorg/apache/http/cookie/Cookie;" "getValue"
                            "()Ljava/lang/String;"))
            (dex-invoke-interface c "Lorg/apache/http/cookie/Cookie;" "getValue" "()Ljava/lang/String;")
            (dex-const-string ""))))
      (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
        (dex-invoke-interface out "Ljava/util/List;" "add" "(Ljava/lang/Object;)Z"
          (java-new "Lorg/apache/http/message/BasicHeader;" "(Ljava/lang/String;Ljava/lang/String;)V"
            (dex-const-string "Cookie")
            (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))
        (java-return out))))
  (:method "getVersionHeader" "()Lorg/apache/http/Header;" () (:public) (java-return 0))
  (:method "toString" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "compatibility"))))
(java-class "Lorg/apache/http/impl/cookie/DateParseException;"
  (:super "Ljava/lang/Exception;" :access (:public)
    :source "org/apache/http/impl/cookie/DateParseException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;)V" message)))
(java-class "Lorg/apache/http/impl/cookie/DateUtils;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "org/apache/http/impl/cookie/DateUtils.java")
  (:field "PATTERN_RFC1123" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "EEE, dd MMM yyyy HH:mm:ss zzz"))
  (:field "PATTERN_RFC1036" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "EEEE, dd-MMM-yy HH:mm:ss zzz"))
  (:field "PATTERN_ASCTIME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "EEE MMM d HH:mm:ss yyyy"))
  (:field "GMT" "Ljava/util/TimeZone;" (:public :static :final))
  (:field "DEFAULT_PATTERNS" "[Ljava/lang/String;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "parseDate" "(Ljava/lang/String;)Ljava/util/Date;" (date-value) (:public :static)
    (java-return (dex-invoke-static :self "parseDate"
                   "(Ljava/lang/String;[Ljava/lang/String;Ljava/util/Date;)Ljava/util/Date;" date-value 0 0)))
  (:method "parseDate" "(Ljava/lang/String;[Ljava/lang/String;)Ljava/util/Date;" (date-value date-formats)
      (:public :static)
    (java-return (dex-invoke-static :self "parseDate"
                   "(Ljava/lang/String;[Ljava/lang/String;Ljava/util/Date;)Ljava/util/Date;" date-value
                   date-formats 0)))
  (:method "parseDate" "(Ljava/lang/String;[Ljava/lang/String;Ljava/util/Date;)Ljava/util/Date;"
      (date-value date-formats start-date) (:public :static)
    (when (dex-if-eqz date-value)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "dateValue is null"))))
    (let ((v date-value))
      (when (and
              (and
                (dex-if-gt (dex-invoke-virtual v "Ljava/lang/String;" "length" "()I") 1)
                (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                              (dex-const-string "'"))))
              (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "endsWith" "(Ljava/lang/String;)Z"
                            (dex-const-string "'"))))
        (setq v (dex-invoke-virtual v "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 1
                  (dex-sub-int (dex-invoke-virtual v "Ljava/lang/String;" "length" "()I") 1))))
      (java-for-each (pattern "[Ljava/lang/String;"
                       (if (dex-if-nez date-formats)
                         date-formats
                         (dex-sget-object :self "DEFAULT_PATTERNS" "[Ljava/lang/String;")))
        (let ((format (java-new "Ljava/text/SimpleDateFormat;" "(Ljava/lang/String;Ljava/util/Locale;)V"
                        pattern (dex-sget-object "Ljava/util/Locale;" "US" "Ljava/util/Locale;"))))
          (dex-invoke-virtual format "Ljava/text/SimpleDateFormat;" "setTimeZone" "(Ljava/util/TimeZone;)V"
            (dex-sget-object :self "GMT" "Ljava/util/TimeZone;"))
          (dex-try
            (java-return (dex-invoke-virtual format "Ljava/text/SimpleDateFormat;" "parse"
                           "(Ljava/lang/String;)Ljava/util/Date;" v))
            (:catch ("Ljava/text/ParseException;") e))))
      (dex-throw (java-new "Lorg/apache/http/impl/cookie/DateParseException;" "(Ljava/lang/String;)V"
                   (java-string "Unable to parse the date " ("Ljava/lang/String;" date-value))))))
  (:method "formatDate" "(Ljava/util/Date;)Ljava/lang/String;" (date) (:public :static)
    (java-return (dex-invoke-static :self "formatDate"
                   "(Ljava/util/Date;Ljava/lang/String;)Ljava/lang/String;" date
                   (dex-sget-object :self "PATTERN_RFC1123" "Ljava/lang/String;"))))
  (:method "formatDate" "(Ljava/util/Date;Ljava/lang/String;)Ljava/lang/String;" (date pattern)
      (:public :static)
    (let ((format (java-new "Ljava/text/SimpleDateFormat;" "(Ljava/lang/String;Ljava/util/Locale;)V" pattern
                    (dex-sget-object "Ljava/util/Locale;" "US" "Ljava/util/Locale;"))))
      (dex-invoke-virtual format "Ljava/text/SimpleDateFormat;" "setTimeZone" "(Ljava/util/TimeZone;)V"
        (dex-sget-object :self "GMT" "Ljava/util/TimeZone;"))
      (java-return (dex-invoke-virtual format "Ljava/text/SimpleDateFormat;" "format"
                     "(Ljava/util/Date;)Ljava/lang/String;" date))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "GMT" "Ljava/util/TimeZone;"
      (dex-invoke-static "Ljava/util/TimeZone;" "getTimeZone" "(Ljava/lang/String;)Ljava/util/TimeZone;"
        (dex-const-string "GMT")))
    (dex-sput-object :self "DEFAULT_PATTERNS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-sget-object :self "PATTERN_RFC1036" "Ljava/lang/String;")
        (dex-sget-object :self "PATTERN_RFC1123" "Ljava/lang/String;")
        (dex-sget-object :self "PATTERN_ASCTIME" "Ljava/lang/String;")))))
(java-class "Lorg/apache/http/message/AbstractHttpMessage;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/HttpMessage;") :access (:public :abstract)
    :source "org/apache/http/message/AbstractHttpMessage.java")
  (:field "headergroup" "Ljava/util/ArrayList;" (:protected :final))
  (:field "params" "Lorg/apache/http/params/HttpParams;" (:protected))
  (:method "<init>" "(Lorg/apache/http/params/HttpParams;)V" (params) (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "headergroup" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "params" "Lorg/apache/http/params/HttpParams;" params))
  (:method "<init>" "()V" () (:protected :constructor)
    (dex-invoke-direct this :self "<init>" "(Lorg/apache/http/params/HttpParams;)V" 0))
  (:method "containsHeader" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (b2i (dex-if-nez (dex-invoke-virtual this :self "getFirstHeader"
                                    "(Ljava/lang/String;)Lorg/apache/http/Header;" name)))))
  (:method "getHeaders" "(Ljava/lang/String;)[Lorg/apache/http/Header;" (name) (:public)
    (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
      (java-for-each (h "Ljava/util/ArrayList;" (java-field "headergroup" "Ljava/util/ArrayList;")
                       :as "Lorg/apache/http/Header;" :by dex-invoke-virtual)
        (when (dex-if-nez (dex-invoke-virtual
                            (dex-invoke-interface h "Lorg/apache/http/Header;" "getName"
                              "()Ljava/lang/String;") "Ljava/lang/String;" "equalsIgnoreCase"
                            "(Ljava/lang/String;)Z" name))
          (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" h)))
      (java-return (dex-check-cast "[Lorg/apache/http/Header;"
                     (dex-invoke-virtual out "Ljava/util/ArrayList;" "toArray"
                       "([Ljava/lang/Object;)[Ljava/lang/Object;"
                       (dex-new-array "[Lorg/apache/http/Header;" 0))))))
  (:method "getFirstHeader" "(Ljava/lang/String;)Lorg/apache/http/Header;" (name) (:public)
    (java-for-each (h "Ljava/util/ArrayList;" (java-field "headergroup" "Ljava/util/ArrayList;")
                     :as "Lorg/apache/http/Header;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-virtual
                          (dex-invoke-interface h "Lorg/apache/http/Header;" "getName" "()Ljava/lang/String;")
                          "Ljava/lang/String;" "equalsIgnoreCase" "(Ljava/lang/String;)Z" name))
        (java-return h)))
    (java-return 0))
  (:method "getLastHeader" "(Ljava/lang/String;)Lorg/apache/http/Header;" (name) (:public)
    (let* ((i (dex-sub-int
                (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "size" "()I") 1)))
      (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
        (when (dex-if-nez (dex-invoke-virtual
                            (dex-invoke-interface
                              (dex-check-cast "Lorg/apache/http/Header;"
                                (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;")
                                  "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
                              "Lorg/apache/http/Header;" "getName" "()Ljava/lang/String;")
                            "Ljava/lang/String;" "equalsIgnoreCase" "(Ljava/lang/String;)Z" name))
          (java-return (dex-check-cast "Lorg/apache/http/Header;"
                         (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))))
    (java-return 0))
  (:method "getAllHeaders" "()[Lorg/apache/http/Header;" () (:public)
    (java-return (dex-check-cast "[Lorg/apache/http/Header;"
                   (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;")
                     "Ljava/util/ArrayList;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                     (dex-new-array "[Lorg/apache/http/Header;" 0)))))
  (:method "addHeader" "(Lorg/apache/http/Header;)V" (header) (:public)
    (when (dex-if-nez header)
      (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" header)))
  (:method "addHeader" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:public)
    (dex-invoke-virtual this :self "addHeader" "(Lorg/apache/http/Header;)V"
      (java-new "Lorg/apache/http/message/BasicHeader;" "(Ljava/lang/String;Ljava/lang/String;)V" name value)))
  (:method "setHeader" "(Lorg/apache/http/Header;)V" (header) (:public)
    (when (dex-if-eqz header) (java-return))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "size" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (dex-if-nez (dex-invoke-virtual
                            (dex-invoke-interface
                              (dex-check-cast "Lorg/apache/http/Header;"
                                (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;")
                                  "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
                              "Lorg/apache/http/Header;" "getName" "()Ljava/lang/String;")
                            "Ljava/lang/String;" "equalsIgnoreCase" "(Ljava/lang/String;)Z"
                            (dex-invoke-interface header "Lorg/apache/http/Header;" "getName"
                              "()Ljava/lang/String;")))
          (progn
            (dex-check-cast "Lorg/apache/http/Header;"
              (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                "set" "(ILjava/lang/Object;)Ljava/lang/Object;" i header))
            (java-return)))))
    (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" header))
  (:method "setHeader" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:public)
    (dex-invoke-virtual this :self "setHeader" "(Lorg/apache/http/Header;)V"
      (java-new "Lorg/apache/http/message/BasicHeader;" "(Ljava/lang/String;Ljava/lang/String;)V" name value)))
  (:method "setHeaders" "([Lorg/apache/http/Header;)V" (headers) (:public)
    (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear"
      "()V")
    (when (dex-if-nez headers)
      (java-for-each (h "[Lorg/apache/http/Header;" headers)
        (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
          "(Ljava/lang/Object;)Z" h))))
  (:method "removeHeader" "(Lorg/apache/http/Header;)V" (header) (:public)
    (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
      "(Ljava/lang/Object;)Z" header))
  (:method "removeHeaders" "(Ljava/lang/String;)V" (name) (:public)
    (dex-invoke-virtual (java-field "headergroup" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "removeIf"
      "(Ljava/util/function/Predicate;)Z"
      (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
        (:invoke-static :self "lambda$removeHeaders$0" "(Ljava/lang/String;Lorg/apache/http/Header;)Z") name)))
  (:method "headerIterator" "()Lorg/apache/http/HeaderIterator;" () (:public)
    (java-return (dex-invoke-static :self "iterator"
                   "([Lorg/apache/http/Header;)Lorg/apache/http/HeaderIterator;"
                   (dex-invoke-virtual this :self "getAllHeaders" "()[Lorg/apache/http/Header;"))))
  (:method "headerIterator" "(Ljava/lang/String;)Lorg/apache/http/HeaderIterator;" (name) (:public)
    (java-return (dex-invoke-static :self "iterator"
                   "([Lorg/apache/http/Header;)Lorg/apache/http/HeaderIterator;"
                   (dex-invoke-virtual this :self "getHeaders" "(Ljava/lang/String;)[Lorg/apache/http/Header;"
                     name))))
  (:method "iterator" "([Lorg/apache/http/Header;)Lorg/apache/http/HeaderIterator;" (headers)
      (:private :static)
    (let ((it (dex-invoke-interface
                (dex-invoke-static "Ljava/util/Arrays;" "asList" "([Ljava/lang/Object;)Ljava/util/List;"
                  headers) "Ljava/util/List;" "iterator" "()Ljava/util/Iterator;")))
      (java-return (java-new "Lorg/apache/http/message/AbstractHttpMessage$1;" "(Ljava/util/Iterator;)V" it))))
  (:method "getParams" "()Lorg/apache/http/params/HttpParams;" () (:public)
    (when (dex-if-eqz (java-field "params" "Lorg/apache/http/params/HttpParams;"))
      (java-set-field "params" "Lorg/apache/http/params/HttpParams;"
        (java-new "Lorg/apache/http/params/BasicHttpParams;" "()V")))
    (java-return (java-field "params" "Lorg/apache/http/params/HttpParams;")))
  (:method "setParams" "(Lorg/apache/http/params/HttpParams;)V" (params) (:public)
    (when (dex-if-eqz params)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "HTTP parameters may not be null"))))
    (java-set-field "params" "Lorg/apache/http/params/HttpParams;" params))
  (:method "lambda$removeHeaders$0" "(Ljava/lang/String;Lorg/apache/http/Header;)Z" (name h)
      (:private :static :synthetic)
    (java-return (dex-invoke-virtual
                   (dex-invoke-interface h "Lorg/apache/http/Header;" "getName" "()Ljava/lang/String;")
                   "Ljava/lang/String;" "equalsIgnoreCase" "(Ljava/lang/String;)Z" name))))
(java-class "Lorg/apache/http/message/AbstractHttpMessage$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/HeaderIterator;")
    :source "org/apache/http/message/AbstractHttpMessage.java")
  (:field "val$it" "Ljava/util/Iterator;" (:final :synthetic))
  (:method "<init>" "(Ljava/util/Iterator;)V" (it) (:constructor)
    (java-set-field "val$it" "Ljava/util/Iterator;" it)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "hasNext" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "val$it" "Ljava/util/Iterator;") "Ljava/util/Iterator;"
                   "hasNext" "()Z")))
  (:method "nextHeader" "()Lorg/apache/http/Header;" () (:public)
    (java-return (dex-check-cast "Lorg/apache/http/Header;"
                   (dex-invoke-interface (java-field "val$it" "Ljava/util/Iterator;") "Ljava/util/Iterator;"
                     "next" "()Ljava/lang/Object;"))))
  (:method "next" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-check-cast "Lorg/apache/http/Header;"
                   (dex-invoke-interface (java-field "val$it" "Ljava/util/Iterator;") "Ljava/util/Iterator;"
                     "next" "()Ljava/lang/Object;")))))
(java-class "Lorg/apache/http/message/BasicHeader;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/Header;" "Ljava/lang/Cloneable;")
    :access (:public) :source "org/apache/http/message/BasicHeader.java")
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "value" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz name)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Name may not be null"))))
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-set-field "value" "Ljava/lang/String;" value))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "getValue" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "value" "Ljava/lang/String;")))
  (:method "getElements" "()[Lorg/apache/http/HeaderElement;" () (:public)
    (java-return (dex-invoke-static "Lorg/apache/http/message/BasicHeaderElement;" "parse"
                   "(Ljava/lang/String;)[Lorg/apache/http/HeaderElement;"
                   (java-field "value" "Ljava/lang/String;"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("Ljava/lang/String;" (java-field "name" "Ljava/lang/String;")) ": "
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "value" "Ljava/lang/String;"))
                                           (java-field "value" "Ljava/lang/String;")
                                           (dex-const-string ""))))))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
(java-class "Lorg/apache/http/message/BasicHeaderElement;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/HeaderElement;" "Ljava/lang/Cloneable;")
    :access (:public) :source "org/apache/http/message/BasicHeaderElement.java")
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "value" "Ljava/lang/String;" (:private :final))
  (:field "parameters" "[Lorg/apache/http/NameValuePair;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;[Lorg/apache/http/NameValuePair;)V"
      (name value parameters) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz name)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Name may not be null"))))
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-set-field "value" "Ljava/lang/String;" value)
    (java-set-field "parameters" "[Lorg/apache/http/NameValuePair;"
      (if (dex-if-nez parameters) parameters (dex-new-array "[Lorg/apache/http/NameValuePair;" 0))))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/String;Ljava/lang/String;[Lorg/apache/http/NameValuePair;)V" name value 0))
  (:method "parse" "(Ljava/lang/String;)[Lorg/apache/http/HeaderElement;" (value) (:static)
    (when (dex-if-eqz value) (java-return (dex-new-array "[Lorg/apache/http/HeaderElement;" 0)))
    (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
      (java-for-each (element "[Ljava/lang/String;"
                       (dex-invoke-virtual value "Ljava/lang/String;" "split"
                         "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string ",")))
        (let ((parts (dex-invoke-virtual element "Ljava/lang/String;" "split"
                       "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string ";"))))
          (let ((head (dex-invoke-static :self "pair" "(Ljava/lang/String;)Lorg/apache/http/NameValuePair;"
                        (dex-aget-object parts 0))))
            (when (dex-if-eqz head) (return-from continue))
            (let ((params (java-new "Ljava/util/ArrayList;" "()V")))
              (let* ((i 1))
                (java-loop ((dex-if-lt i (dex-array-length parts)) (setq i (dex-add-int i 1)))
                  (let ((p (dex-invoke-static :self "pair"
                             "(Ljava/lang/String;)Lorg/apache/http/NameValuePair;" (dex-aget-object parts i))))
                    (when (dex-if-nez p)
                      (dex-invoke-virtual params "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" p)))))
              (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                (java-new :self "(Ljava/lang/String;Ljava/lang/String;[Lorg/apache/http/NameValuePair;)V"
                  (dex-invoke-interface head "Lorg/apache/http/NameValuePair;" "getName"
                    "()Ljava/lang/String;")
                  (dex-invoke-interface head "Lorg/apache/http/NameValuePair;" "getValue"
                    "()Ljava/lang/String;")
                  (dex-check-cast "[Lorg/apache/http/NameValuePair;"
                    (dex-invoke-virtual params "Ljava/util/ArrayList;" "toArray"
                      "([Ljava/lang/Object;)[Ljava/lang/Object;"
                      (dex-new-array "[Lorg/apache/http/NameValuePair;" 0)))))))))
      (java-return (dex-check-cast "[Lorg/apache/http/HeaderElement;"
                     (dex-invoke-virtual out "Ljava/util/ArrayList;" "toArray"
                       "([Ljava/lang/Object;)[Ljava/lang/Object;"
                       (dex-new-array "[Lorg/apache/http/HeaderElement;" 0))))))
  (:method "pair" "(Ljava/lang/String;)Lorg/apache/http/NameValuePair;" (text) (:private :static)
    (let ((t% (dex-invoke-virtual text "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
      (when (dex-if-nez (dex-invoke-virtual t% "Ljava/lang/String;" "isEmpty" "()Z")) (java-return 0))
      (let ((eq (dex-invoke-virtual t% "Ljava/lang/String;" "indexOf" "(I)I" 61)))
        (when (dex-if-ltz eq)
          (java-return (java-new "Lorg/apache/http/message/BasicNameValuePair;"
                         "(Ljava/lang/String;Ljava/lang/String;)V" t% 0)))
        (let ((v (dex-invoke-virtual
                   (dex-invoke-virtual t% "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                     (dex-add-int eq 1)) "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
          (when (and
                  (and
                    (dex-if-ge (dex-invoke-virtual v "Ljava/lang/String;" "length" "()I") 2)
                    (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "startsWith"
                                  "(Ljava/lang/String;)Z" (dex-const-string "\""))))
                  (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "endsWith" "(Ljava/lang/String;)Z"
                                (dex-const-string "\""))))
            (setq v (dex-invoke-virtual v "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 1
                      (dex-sub-int (dex-invoke-virtual v "Ljava/lang/String;" "length" "()I") 1))))
          (java-return (java-new "Lorg/apache/http/message/BasicNameValuePair;"
                         "(Ljava/lang/String;Ljava/lang/String;)V"
                         (dex-invoke-virtual
                           (dex-invoke-virtual t% "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0
                             eq) "Ljava/lang/String;" "trim" "()Ljava/lang/String;") v))))))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "getValue" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "value" "Ljava/lang/String;")))
  (:method "getParameters" "()[Lorg/apache/http/NameValuePair;" () (:public)
    (java-return (dex-check-cast "[Lorg/apache/http/NameValuePair;"
                   (dex-invoke-virtual (java-field "parameters" "[Lorg/apache/http/NameValuePair;")
                     "[Lorg/apache/http/NameValuePair;" "clone" "()Ljava/lang/Object;"))))
  (:method "getParameterCount" "()I" () (:public)
    (java-return (dex-array-length (java-field "parameters" "[Lorg/apache/http/NameValuePair;"))))
  (:method "getParameter" "(I)Lorg/apache/http/NameValuePair;" (index) (:public)
    (java-return (dex-aget-object (java-field "parameters" "[Lorg/apache/http/NameValuePair;") index)))
  (:method "getParameterByName" "(Ljava/lang/String;)Lorg/apache/http/NameValuePair;" (n) (:public)
    (java-for-each (p "[Lorg/apache/http/NameValuePair;"
                     (java-field "parameters" "[Lorg/apache/http/NameValuePair;"))
      (when (dex-if-nez (dex-invoke-virtual
                          (dex-invoke-interface p "Lorg/apache/http/NameValuePair;" "getName"
                            "()Ljava/lang/String;") "Ljava/lang/String;" "equalsIgnoreCase"
                          "(Ljava/lang/String;)Z" n))
        (java-return p)))
    (java-return 0))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
(java-class "Lorg/apache/http/message/BasicHttpResponse;"
  (:super "Lorg/apache/http/message/AbstractHttpMessage;" :interfaces ("Lorg/apache/http/HttpResponse;")
    :access (:public) :source "org/apache/http/message/BasicHttpResponse.java")
  (:field "statusline" "Lorg/apache/http/StatusLine;" (:private))
  (:field "entity" "Lorg/apache/http/HttpEntity;" (:private))
  (:field "locale" "Ljava/util/Locale;" (:private))
  (:method "<init>" "(Lorg/apache/http/StatusLine;)V" (statusline) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/message/AbstractHttpMessage;" "<init>" "()V")
    (java-set-field "locale" "Ljava/util/Locale;"
      (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;"))
    (when (dex-if-eqz statusline)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Status line may not be null."))))
    (java-set-field "statusline" "Lorg/apache/http/StatusLine;" statusline))
  (:method "<init>" "(Lorg/apache/http/ProtocolVersion;ILjava/lang/String;)V" (ver code reason)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Lorg/apache/http/StatusLine;)V"
      (java-new "Lorg/apache/http/message/BasicStatusLine;"
        "(Lorg/apache/http/ProtocolVersion;ILjava/lang/String;)V" ver code reason)))
  (:method "getProtocolVersion" "()Lorg/apache/http/ProtocolVersion;" () (:public)
    (java-return (dex-invoke-interface (java-field "statusline" "Lorg/apache/http/StatusLine;")
                   "Lorg/apache/http/StatusLine;" "getProtocolVersion" "()Lorg/apache/http/ProtocolVersion;")))
  (:method "getStatusLine" "()Lorg/apache/http/StatusLine;" () (:public)
    (java-return (java-field "statusline" "Lorg/apache/http/StatusLine;")))
  (:method "setStatusLine" "(Lorg/apache/http/StatusLine;)V" (statusline) (:public)
    (when (dex-if-eqz statusline)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Status line may not be null"))))
    (java-set-field "statusline" "Lorg/apache/http/StatusLine;" statusline))
  (:method "setStatusLine" "(Lorg/apache/http/ProtocolVersion;I)V" (ver code) (:public)
    (java-set-field "statusline" "Lorg/apache/http/StatusLine;"
      (java-new "Lorg/apache/http/message/BasicStatusLine;"
        "(Lorg/apache/http/ProtocolVersion;ILjava/lang/String;)V" ver code 0)))
  (:method "setStatusLine" "(Lorg/apache/http/ProtocolVersion;ILjava/lang/String;)V" (ver code reason)
      (:public)
    (java-set-field "statusline" "Lorg/apache/http/StatusLine;"
      (java-new "Lorg/apache/http/message/BasicStatusLine;"
        "(Lorg/apache/http/ProtocolVersion;ILjava/lang/String;)V" ver code reason)))
  (:method "setStatusCode" "(I)V" (code) (:public)
    (java-set-field "statusline" "Lorg/apache/http/StatusLine;"
      (java-new "Lorg/apache/http/message/BasicStatusLine;"
        "(Lorg/apache/http/ProtocolVersion;ILjava/lang/String;)V"
        (dex-invoke-interface (java-field "statusline" "Lorg/apache/http/StatusLine;")
          "Lorg/apache/http/StatusLine;" "getProtocolVersion" "()Lorg/apache/http/ProtocolVersion;") code 0)))
  (:method "setReasonPhrase" "(Ljava/lang/String;)V" (reason) (:public)
    (java-set-field "statusline" "Lorg/apache/http/StatusLine;"
      (java-new "Lorg/apache/http/message/BasicStatusLine;"
        "(Lorg/apache/http/ProtocolVersion;ILjava/lang/String;)V"
        (dex-invoke-interface (java-field "statusline" "Lorg/apache/http/StatusLine;")
          "Lorg/apache/http/StatusLine;" "getProtocolVersion" "()Lorg/apache/http/ProtocolVersion;")
        (dex-invoke-interface (java-field "statusline" "Lorg/apache/http/StatusLine;")
          "Lorg/apache/http/StatusLine;" "getStatusCode" "()I") reason)))
  (:method "getEntity" "()Lorg/apache/http/HttpEntity;" () (:public)
    (java-return (java-field "entity" "Lorg/apache/http/HttpEntity;")))
  (:method "setEntity" "(Lorg/apache/http/HttpEntity;)V" (entity) (:public)
    (java-set-field "entity" "Lorg/apache/http/HttpEntity;" entity))
  (:method "getLocale" "()Ljava/util/Locale;" () (:public)
    (java-return (java-field "locale" "Ljava/util/Locale;")))
  (:method "setLocale" "(Ljava/util/Locale;)V" (loc) (:public)
    (java-set-field "locale" "Ljava/util/Locale;" loc)))
(java-class "Lorg/apache/http/message/BasicNameValuePair;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/NameValuePair;" "Ljava/lang/Cloneable;")
    :access (:public) :source "org/apache/http/message/BasicNameValuePair.java")
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "value" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz name)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Name may not be null"))))
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-set-field "value" "Ljava/lang/String;" value))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "getValue" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "value" "Ljava/lang/String;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-eqz (java-field "value" "Ljava/lang/String;"))
                   (java-field "name" "Ljava/lang/String;")
                   (java-string ("Ljava/lang/String;" (java-field "name" "Ljava/lang/String;")) "="
                     ("Ljava/lang/String;" (java-field "value" "Ljava/lang/String;"))))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((p 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance p :self o)
                              (dex-if-nez (dex-invoke-virtual (java-field "name" "Ljava/lang/String;")
                                            "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                            (dex-iget-object p :self "name" "Ljava/lang/String;"))))
                            (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                          "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                          (java-field "value" "Ljava/lang/String;")
                                          (dex-iget-object p :self "value" "Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-mul-int
                     (dex-invoke-virtual (java-field "name" "Ljava/lang/String;") "Ljava/lang/String;"
                       "hashCode" "()I") 31)
                   (dex-invoke-static "Ljava/util/Objects;" "hashCode" "(Ljava/lang/Object;)I"
                     (java-field "value" "Ljava/lang/String;")))))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
(java-class "Lorg/apache/http/message/BasicRequestLine;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/RequestLine;" "Ljava/lang/Cloneable;")
    :access (:public) :source "org/apache/http/message/BasicRequestLine.java")
  (:field "protoversion" "Lorg/apache/http/ProtocolVersion;" (:private :final))
  (:field "method" "Ljava/lang/String;" (:private :final))
  (:field "uri" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Lorg/apache/http/ProtocolVersion;)V"
      (method uri version) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "method" "Ljava/lang/String;" method)
    (java-set-field "uri" "Ljava/lang/String;" uri)
    (java-set-field "protoversion" "Lorg/apache/http/ProtocolVersion;" version))
  (:method "getMethod" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "method" "Ljava/lang/String;")))
  (:method "getProtocolVersion" "()Lorg/apache/http/ProtocolVersion;" () (:public)
    (java-return (java-field "protoversion" "Lorg/apache/http/ProtocolVersion;")))
  (:method "getUri" "()Ljava/lang/String;" () (:public) (java-return (java-field "uri" "Ljava/lang/String;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("Ljava/lang/String;" (java-field "method" "Ljava/lang/String;")) " "
                   ("Ljava/lang/String;" (java-field "uri" "Ljava/lang/String;")) " "
                   ("Ljava/lang/Object;" (java-field "protoversion" "Lorg/apache/http/ProtocolVersion;")))))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
(java-class "Lorg/apache/http/message/BasicStatusLine;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/StatusLine;" "Ljava/lang/Cloneable;")
    :access (:public) :source "org/apache/http/message/BasicStatusLine.java")
  (:field "protoVersion" "Lorg/apache/http/ProtocolVersion;" (:private :final))
  (:field "statusCode" "I" (:private :final))
  (:field "reasonPhrase" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Lorg/apache/http/ProtocolVersion;ILjava/lang/String;)V"
      (version status-code reason-phrase) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz version)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Protocol version may not be null."))))
    (when (dex-if-ltz status-code)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Status code may not be negative."))))
    (java-set-field "protoVersion" "Lorg/apache/http/ProtocolVersion;" version)
    (java-set-field "statusCode" "I" status-code)
    (java-set-field "reasonPhrase" "Ljava/lang/String;" reason-phrase))
  (:method "getStatusCode" "()I" () (:public) (java-return (java-field "statusCode" "I")))
  (:method "getProtocolVersion" "()Lorg/apache/http/ProtocolVersion;" () (:public)
    (java-return (java-field "protoVersion" "Lorg/apache/http/ProtocolVersion;")))
  (:method "getReasonPhrase" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "reasonPhrase" "Ljava/lang/String;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string
                   ("Ljava/lang/Object;" (java-field "protoVersion" "Lorg/apache/http/ProtocolVersion;")) " "
                   ("I" (java-field "statusCode" "I"))
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "reasonPhrase" "Ljava/lang/String;"))
                                           (java-string " " ("Ljava/lang/String;" (java-field "reasonPhrase"
                                                                                    "Ljava/lang/String;")))
                                           (dex-const-string ""))))))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
(java-class "Lorg/apache/http/params/AbstractHttpParams;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/params/HttpParams;") :access (:public :abstract)
    :source "org/apache/http/params/AbstractHttpParams.java")
  (:method "<init>" "()V" () (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getLongParameter" "(Ljava/lang/String;J)J" (name d) (:public)
    :form
    (let ((n 0))
      (block method
        (java-return (if (java-instance n "Ljava/lang/Number;"
                           (dex-invoke-virtual this :self "getParameter"
                             "(Ljava/lang/String;)Ljava/lang/Object;" name))
                       (dex-invoke-virtual n "Ljava/lang/Number;" "longValue" "()J")
                       d)))))
  (:method "setLongParameter" "(Ljava/lang/String;J)Lorg/apache/http/params/HttpParams;" (name value)
      (:public)
    (java-return (dex-invoke-virtual this :self "setParameter"
                   "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;" name
                   (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value))))
  (:method "getIntParameter" "(Ljava/lang/String;I)I" (name d) (:public)
    :form
    (let ((n 0))
      (block method
        (java-return (if (java-instance n "Ljava/lang/Number;"
                           (dex-invoke-virtual this :self "getParameter"
                             "(Ljava/lang/String;)Ljava/lang/Object;" name))
                       (dex-invoke-virtual n "Ljava/lang/Number;" "intValue" "()I")
                       d)))))
  (:method "setIntParameter" "(Ljava/lang/String;I)Lorg/apache/http/params/HttpParams;" (name value) (:public)
    (java-return (dex-invoke-virtual this :self "setParameter"
                   "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;" name
                   (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value))))
  (:method "getDoubleParameter" "(Ljava/lang/String;D)D" (name d) (:public)
    :form
    (let ((n 0))
      (block method
        (java-return (if (java-instance n "Ljava/lang/Number;"
                           (dex-invoke-virtual this :self "getParameter"
                             "(Ljava/lang/String;)Ljava/lang/Object;" name))
                       (dex-invoke-virtual n "Ljava/lang/Number;" "doubleValue" "()D")
                       d)))))
  (:method "setDoubleParameter" "(Ljava/lang/String;D)Lorg/apache/http/params/HttpParams;" (name value)
      (:public)
    (java-return (dex-invoke-virtual this :self "setParameter"
                   "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;" name
                   (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;" value))))
  (:method "getBooleanParameter" "(Ljava/lang/String;Z)Z" (name d) (:public)
    :form
    (let ((b 0))
      (block method
        (java-return (if (java-instance b "Ljava/lang/Boolean;"
                           (dex-invoke-virtual this :self "getParameter"
                             "(Ljava/lang/String;)Ljava/lang/Object;" name))
                       (dex-invoke-virtual b "Ljava/lang/Boolean;" "booleanValue" "()Z")
                       d)))))
  (:method "setBooleanParameter" "(Ljava/lang/String;Z)Lorg/apache/http/params/HttpParams;" (name value)
      (:public)
    (java-return (dex-invoke-virtual this :self "setParameter"
                   "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;" name
                   (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" value))))
  (:method "isParameterTrue" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (dex-invoke-virtual this :self "getBooleanParameter" "(Ljava/lang/String;Z)Z" name 0)))
  (:method "isParameterFalse" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (b2i (not (dex-if-nez (dex-invoke-virtual this :self "getBooleanParameter"
                                         "(Ljava/lang/String;Z)Z" name 0)))))))
(java-class "Lorg/apache/http/params/BasicHttpParams;"
  (:super "Lorg/apache/http/params/AbstractHttpParams;"
    :interfaces ("Ljava/io/Serializable;" "Ljava/lang/Cloneable;") :access (:public :final)
    :source "org/apache/http/params/BasicHttpParams.java")
  (:field "parameters" "Ljava/util/HashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/params/AbstractHttpParams;" "<init>" "()V")
    (java-set-field "parameters" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "getParameter" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "parameters" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "get" "(Ljava/lang/Object;)Ljava/lang/Object;" name)))
  (:method "setParameter" "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;"
      (name value) (:public :synchronized)
    (if (dex-if-nez value)
      (dex-invoke-virtual (java-field "parameters" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name value)
      (dex-invoke-virtual (java-field "parameters" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "remove"
        "(Ljava/lang/Object;)Ljava/lang/Object;" name))
    (java-return this))
  (:method "removeParameter" "(Ljava/lang/String;)Z" (name) (:public :synchronized)
    (java-return (b2i (dex-if-nez (dex-invoke-virtual (java-field "parameters" "Ljava/util/HashMap;")
                                    "Ljava/util/HashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                    name)))))
  (:method "setParameters" "([Ljava/lang/String;Ljava/lang/Object;)V" (names value) (:public :synchronized)
    (java-for-each (n "[Ljava/lang/String;" names)
      (dex-invoke-virtual this :self "setParameter"
        "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;" n value)))
  (:method "isParameterSet" "(Ljava/lang/String;)Z" (name) (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "parameters" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "containsKey" "(Ljava/lang/Object;)Z" name)))
  (:method "isParameterSetLocally" "(Ljava/lang/String;)Z" (name) (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "parameters" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "containsKey" "(Ljava/lang/Object;)Z" name)))
  (:method "clear" "()V" () (:public :synchronized)
    (dex-invoke-virtual (java-field "parameters" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "clear" "()V"))
  (:method "copy" "()Lorg/apache/http/params/HttpParams;" () (:public :synchronized)
    (let ((c (java-new :self "()V")))
      (dex-invoke-virtual (dex-iget-object c :self "parameters" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
        "putAll" "(Ljava/util/Map;)V" (java-field "parameters" "Ljava/util/HashMap;"))
      (java-return c)))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (dex-invoke-virtual this :self "copy" "()Lorg/apache/http/params/HttpParams;"))))
(java-class "Lorg/apache/http/params/CoreConnectionPNames;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/params/CoreConnectionPNames.java")
  (:field "SO_TIMEOUT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.socket.timeout"))
  (:field "TCP_NODELAY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.tcp.nodelay"))
  (:field "SOCKET_BUFFER_SIZE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.socket.buffer-size"))
  (:field "SO_LINGER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.socket.linger"))
  (:field "CONNECTION_TIMEOUT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.connection.timeout"))
  (:field "STALE_CONNECTION_CHECK" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.connection.stalecheck")))
(java-class "Lorg/apache/http/params/CoreProtocolPNames;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/params/CoreProtocolPNames.java")
  (:field "PROTOCOL_VERSION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.version"))
  (:field "HTTP_ELEMENT_CHARSET" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.element-charset"))
  (:field "HTTP_CONTENT_CHARSET" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.content-charset"))
  (:field "USER_AGENT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.useragent"))
  (:field "ORIGIN_SERVER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.origin-server"))
  (:field "STRICT_TRANSFER_ENCODING" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.strict-transfer-encoding"))
  (:field "USE_EXPECT_CONTINUE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.expect-continue"))
  (:field "WAIT_FOR_CONTINUE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.protocol.wait-for-continue")))
(java-class "Lorg/apache/http/params/HttpConnectionParams;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/params/CoreConnectionPNames;")
    :access (:public :final) :source "org/apache/http/params/HttpConnectionParams.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getSoTimeout" "(Lorg/apache/http/params/HttpParams;)I" (params) (:public :static)
    (java-return (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getIntParameter"
                   "(Ljava/lang/String;I)I"
                   (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "SO_TIMEOUT"
                     "Ljava/lang/String;") 0)))
  (:method "setSoTimeout" "(Lorg/apache/http/params/HttpParams;I)V" (params timeout) (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setIntParameter"
      "(Ljava/lang/String;I)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "SO_TIMEOUT" "Ljava/lang/String;")
      timeout))
  (:method "getTcpNoDelay" "(Lorg/apache/http/params/HttpParams;)Z" (params) (:public :static)
    (java-return (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getBooleanParameter"
                   "(Ljava/lang/String;Z)Z"
                   (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "TCP_NODELAY"
                     "Ljava/lang/String;") 1)))
  (:method "setTcpNoDelay" "(Lorg/apache/http/params/HttpParams;Z)V" (params value) (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setBooleanParameter"
      "(Ljava/lang/String;Z)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "TCP_NODELAY" "Ljava/lang/String;")
      value))
  (:method "getSocketBufferSize" "(Lorg/apache/http/params/HttpParams;)I" (params) (:public :static)
    (java-return (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getIntParameter"
                   "(Ljava/lang/String;I)I"
                   (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "SOCKET_BUFFER_SIZE"
                     "Ljava/lang/String;") -1)))
  (:method "setSocketBufferSize" "(Lorg/apache/http/params/HttpParams;I)V" (params size) (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setIntParameter"
      "(Ljava/lang/String;I)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "SOCKET_BUFFER_SIZE"
        "Ljava/lang/String;") size))
  (:method "getLinger" "(Lorg/apache/http/params/HttpParams;)I" (params) (:public :static)
    (java-return (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getIntParameter"
                   "(Ljava/lang/String;I)I"
                   (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "SO_LINGER"
                     "Ljava/lang/String;") -1)))
  (:method "setLinger" "(Lorg/apache/http/params/HttpParams;I)V" (params value) (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setIntParameter"
      "(Ljava/lang/String;I)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "SO_LINGER" "Ljava/lang/String;") value))
  (:method "getConnectionTimeout" "(Lorg/apache/http/params/HttpParams;)I" (params) (:public :static)
    (java-return (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getIntParameter"
                   "(Ljava/lang/String;I)I"
                   (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "CONNECTION_TIMEOUT"
                     "Ljava/lang/String;") 0)))
  (:method "setConnectionTimeout" "(Lorg/apache/http/params/HttpParams;I)V" (params timeout) (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setIntParameter"
      "(Ljava/lang/String;I)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "CONNECTION_TIMEOUT"
        "Ljava/lang/String;") timeout))
  (:method "isStaleCheckingEnabled" "(Lorg/apache/http/params/HttpParams;)Z" (params) (:public :static)
    (java-return (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getBooleanParameter"
                   "(Ljava/lang/String;Z)Z"
                   (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "STALE_CONNECTION_CHECK"
                     "Ljava/lang/String;") 1)))
  (:method "setStaleCheckingEnabled" "(Lorg/apache/http/params/HttpParams;Z)V" (params value)
      (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setBooleanParameter"
      "(Ljava/lang/String;Z)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreConnectionPNames;" "STALE_CONNECTION_CHECK"
        "Ljava/lang/String;") value)))
(java-class "Lorg/apache/http/params/HttpParams;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/params/HttpParams.java")
  (:method "getParameter" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public :abstract))
  (:method "setParameter" "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;"
      (name value) (:public :abstract))
  (:method "copy" "()Lorg/apache/http/params/HttpParams;" () (:public :abstract))
  (:method "removeParameter" "(Ljava/lang/String;)Z" (name) (:public :abstract))
  (:method "getLongParameter" "(Ljava/lang/String;J)J" (name default-value) (:public :abstract))
  (:method "setLongParameter" "(Ljava/lang/String;J)Lorg/apache/http/params/HttpParams;" (name value)
      (:public :abstract))
  (:method "getIntParameter" "(Ljava/lang/String;I)I" (name default-value) (:public :abstract))
  (:method "setIntParameter" "(Ljava/lang/String;I)Lorg/apache/http/params/HttpParams;" (name value)
      (:public :abstract))
  (:method "getDoubleParameter" "(Ljava/lang/String;D)D" (name default-value) (:public :abstract))
  (:method "setDoubleParameter" "(Ljava/lang/String;D)Lorg/apache/http/params/HttpParams;" (name value)
      (:public :abstract))
  (:method "getBooleanParameter" "(Ljava/lang/String;Z)Z" (name default-value) (:public :abstract))
  (:method "setBooleanParameter" "(Ljava/lang/String;Z)Lorg/apache/http/params/HttpParams;" (name value)
      (:public :abstract))
  (:method "isParameterTrue" "(Ljava/lang/String;)Z" (name) (:public :abstract))
  (:method "isParameterFalse" "(Ljava/lang/String;)Z" (name) (:public :abstract)))
(java-class "Lorg/apache/http/params/HttpProtocolParams;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/params/CoreProtocolPNames;")
    :access (:public :final) :source "org/apache/http/params/HttpProtocolParams.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getHttpElementCharset" "(Lorg/apache/http/params/HttpParams;)Ljava/lang/String;" (params)
      (:public :static)
    :form
    (let ((s 0))
      (block method
        (java-return (if (java-instance s "Ljava/lang/String;"
                           (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getParameter"
                             "(Ljava/lang/String;)Ljava/lang/Object;"
                             (dex-sget-object "Lorg/apache/http/params/CoreProtocolPNames;"
                               "HTTP_ELEMENT_CHARSET" "Ljava/lang/String;")))
                       s
                       (dex-const-string "US-ASCII"))))))
  (:method "setHttpElementCharset" "(Lorg/apache/http/params/HttpParams;Ljava/lang/String;)V" (params charset)
      (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setParameter"
      "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreProtocolPNames;" "HTTP_ELEMENT_CHARSET"
        "Ljava/lang/String;") charset))
  (:method "getContentCharset" "(Lorg/apache/http/params/HttpParams;)Ljava/lang/String;" (params)
      (:public :static)
    :form
    (let ((s 0))
      (block method
        (java-return (if (java-instance s "Ljava/lang/String;"
                           (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getParameter"
                             "(Ljava/lang/String;)Ljava/lang/Object;"
                             (dex-sget-object "Lorg/apache/http/params/CoreProtocolPNames;"
                               "HTTP_CONTENT_CHARSET" "Ljava/lang/String;")))
                       s
                       (dex-const-string "ISO-8859-1"))))))
  (:method "setContentCharset" "(Lorg/apache/http/params/HttpParams;Ljava/lang/String;)V" (params charset)
      (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setParameter"
      "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreProtocolPNames;" "HTTP_CONTENT_CHARSET"
        "Ljava/lang/String;") charset))
  (:method "getVersion" "(Lorg/apache/http/params/HttpParams;)Lorg/apache/http/ProtocolVersion;" (params)
      (:public :static)
    :form
    (let ((v 0))
      (block method
        (java-return (if (java-instance v "Lorg/apache/http/ProtocolVersion;"
                           (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getParameter"
                             "(Ljava/lang/String;)Ljava/lang/Object;"
                             (dex-sget-object "Lorg/apache/http/params/CoreProtocolPNames;" "PROTOCOL_VERSION"
                               "Ljava/lang/String;")))
                       v
                       (dex-sget-object "Lorg/apache/http/HttpVersion;" "HTTP_1_1"
                         "Lorg/apache/http/HttpVersion;"))))))
  (:method "setVersion" "(Lorg/apache/http/params/HttpParams;Lorg/apache/http/ProtocolVersion;)V"
      (params version) (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setParameter"
      "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreProtocolPNames;" "PROTOCOL_VERSION" "Ljava/lang/String;")
      version))
  (:method "getUserAgent" "(Lorg/apache/http/params/HttpParams;)Ljava/lang/String;" (params) (:public :static)
    (java-return (dex-check-cast "Ljava/lang/String;"
                   (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getParameter"
                     "(Ljava/lang/String;)Ljava/lang/Object;"
                     (dex-sget-object "Lorg/apache/http/params/CoreProtocolPNames;" "USER_AGENT"
                       "Ljava/lang/String;")))))
  (:method "setUserAgent" "(Lorg/apache/http/params/HttpParams;Ljava/lang/String;)V" (params useragent)
      (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setParameter"
      "(Ljava/lang/String;Ljava/lang/Object;)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreProtocolPNames;" "USER_AGENT" "Ljava/lang/String;")
      useragent))
  (:method "useExpectContinue" "(Lorg/apache/http/params/HttpParams;)Z" (params) (:public :static)
    (java-return (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "getBooleanParameter"
                   "(Ljava/lang/String;Z)Z"
                   (dex-sget-object "Lorg/apache/http/params/CoreProtocolPNames;" "USE_EXPECT_CONTINUE"
                     "Ljava/lang/String;") 0)))
  (:method "setUseExpectContinue" "(Lorg/apache/http/params/HttpParams;Z)V" (params b) (:public :static)
    (dex-invoke-interface params "Lorg/apache/http/params/HttpParams;" "setBooleanParameter"
      "(Ljava/lang/String;Z)Lorg/apache/http/params/HttpParams;"
      (dex-sget-object "Lorg/apache/http/params/CoreProtocolPNames;" "USE_EXPECT_CONTINUE"
        "Ljava/lang/String;") b)))
(java-class "Lorg/apache/http/protocol/BasicHttpContext;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/apache/http/protocol/HttpContext;") :access (:public)
    :source "org/apache/http/protocol/BasicHttpContext.java")
  (:field "parentContext" "Lorg/apache/http/protocol/HttpContext;" (:private :final))
  (:field "map" "Ljava/util/HashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Lorg/apache/http/protocol/HttpContext;)V" 0))
  (:method "<init>" "(Lorg/apache/http/protocol/HttpContext;)V" (parent-context) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "map" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "parentContext" "Lorg/apache/http/protocol/HttpContext;" parent-context))
  (:method "getAttribute" "(Ljava/lang/String;)Ljava/lang/Object;" (id) (:public)
    (when (dex-if-eqz id)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Id may not be null"))))
    (let ((o (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" id)))
      (java-return (if (and
                         (dex-if-eqz o)
                         (dex-if-nez (java-field "parentContext" "Lorg/apache/http/protocol/HttpContext;")))
                     (dex-invoke-interface
                       (java-field "parentContext" "Lorg/apache/http/protocol/HttpContext;")
                       "Lorg/apache/http/protocol/HttpContext;" "getAttribute"
                       "(Ljava/lang/String;)Ljava/lang/Object;" id)
                     o))))
  (:method "setAttribute" "(Ljava/lang/String;Ljava/lang/Object;)V" (id obj) (:public)
    (when (dex-if-eqz id)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Id may not be null"))))
    (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" id obj))
  (:method "removeAttribute" "(Ljava/lang/String;)Ljava/lang/Object;" (id) (:public)
    (java-return (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "remove"
                   "(Ljava/lang/Object;)Ljava/lang/Object;" id))))
(java-class "Lorg/apache/http/protocol/ExecutionContext;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/protocol/ExecutionContext.java")
  (:field "HTTP_CONNECTION" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.connection"))
  (:field "HTTP_REQUEST" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.request"))
  (:field "HTTP_RESPONSE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.response"))
  (:field "HTTP_TARGET_HOST" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "http.target_host"))
  (:field "HTTP_PROXY_HOST" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.proxy_host"))
  (:field "HTTP_REQ_SENT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http.request_sent")))
(java-class "Lorg/apache/http/protocol/HTTP;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "org/apache/http/protocol/HTTP.java")
  (:field "UTF_8" "Ljava/lang/String;" (:public :static :final) (dex-const-string "UTF-8"))
  (:field "UTF_16" "Ljava/lang/String;" (:public :static :final) (dex-const-string "UTF-16"))
  (:field "US_ASCII" "Ljava/lang/String;" (:public :static :final) (dex-const-string "US-ASCII"))
  (:field "ASCII" "Ljava/lang/String;" (:public :static :final) (dex-const-string "ASCII"))
  (:field "ISO_8859_1" "Ljava/lang/String;" (:public :static :final) (dex-const-string "ISO-8859-1"))
  (:field "DEFAULT_CONTENT_CHARSET" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "ISO-8859-1"))
  (:field "DEFAULT_PROTOCOL_CHARSET" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "US-ASCII"))
  (:field "OCTET_STREAM_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "application/octet-stream"))
  (:field "PLAIN_TEXT_TYPE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "text/plain"))
  (:field "CHARSET_PARAM" "Ljava/lang/String;" (:public :static :final) (dex-const-string "; charset="))
  (:field "DEFAULT_CONTENT_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "application/octet-stream"))
  (:field "TRANSFER_ENCODING" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "Transfer-Encoding"))
  (:field "CONTENT_LEN" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Content-Length"))
  (:field "CONTENT_TYPE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Content-Type"))
  (:field "CONTENT_ENCODING" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "Content-Encoding"))
  (:field "EXPECT_DIRECTIVE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Expect"))
  (:field "CONN_DIRECTIVE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Connection"))
  (:field "TARGET_HOST" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Host"))
  (:field "USER_AGENT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "User-Agent"))
  (:field "DATE_HEADER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Date"))
  (:field "SERVER_HEADER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Server"))
  (:field "CHUNK_CODING" "Ljava/lang/String;" (:public :static :final) (dex-const-string "chunked"))
  (:field "IDENTITY_CODING" "Ljava/lang/String;" (:public :static :final) (dex-const-string "identity"))
  (:field "CONN_CLOSE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Close"))
  (:field "CONN_KEEP_ALIVE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Keep-Alive"))
  (:field "EXPECT_CONTINUE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "100-continue"))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Lorg/apache/http/protocol/HttpContext;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "org/apache/http/protocol/HttpContext.java")
  (:field "RESERVED_PREFIX" "Ljava/lang/String;" (:public :static :final) (dex-const-string "http."))
  (:method "getAttribute" "(Ljava/lang/String;)Ljava/lang/Object;" (id) (:public :abstract))
  (:method "setAttribute" "(Ljava/lang/String;Ljava/lang/Object;)V" (id obj) (:public :abstract))
  (:method "removeAttribute" "(Ljava/lang/String;)Ljava/lang/Object;" (id) (:public :abstract)))
(java-class "Lorg/apache/http/protocol/SyncBasicHttpContext;"
  (:super "Lorg/apache/http/protocol/BasicHttpContext;" :access (:public)
    :source "org/apache/http/protocol/SyncBasicHttpContext.java")
  (:method "<init>" "(Lorg/apache/http/protocol/HttpContext;)V" (parent-context) (:public :constructor)
    (dex-invoke-direct this "Lorg/apache/http/protocol/BasicHttpContext;" "<init>"
      "(Lorg/apache/http/protocol/HttpContext;)V" parent-context))
  (:method "getAttribute" "(Ljava/lang/String;)Ljava/lang/Object;" (id) (:public :synchronized)
    (java-return (dex-invoke-super this "Lorg/apache/http/protocol/BasicHttpContext;" "getAttribute"
                   "(Ljava/lang/String;)Ljava/lang/Object;" id)))
  (:method "setAttribute" "(Ljava/lang/String;Ljava/lang/Object;)V" (id obj) (:public :synchronized)
    (dex-invoke-super this "Lorg/apache/http/protocol/BasicHttpContext;" "setAttribute"
      "(Ljava/lang/String;Ljava/lang/Object;)V" id obj))
  (:method "removeAttribute" "(Ljava/lang/String;)Ljava/lang/Object;" (id) (:public :synchronized)
    (java-return (dex-invoke-super this "Lorg/apache/http/protocol/BasicHttpContext;" "removeAttribute"
                   "(Ljava/lang/String;)Ljava/lang/Object;" id))))
(java-class "Lorg/apache/http/util/ByteArrayBuffer;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "org/apache/http/util/ByteArrayBuffer.java")
  (:field "buffer" "[B" (:private))
  (:field "len" "I" (:private))
  (:method "<init>" "(I)V" (capacity) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-ltz capacity)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Buffer capacity may not be negative"))))
    (java-set-field "buffer" "[B" (dex-new-array "[B" capacity)))
  (:method "expand" "(I)V" (newlen) (:private)
    (when (dex-if-gt newlen (dex-array-length (java-field "buffer" "[B")))
      (java-set-field "buffer" "[B"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([BI)[B" (java-field "buffer" "[B")
          (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
            (dex-shl-int (dex-array-length (java-field "buffer" "[B")) 1) newlen)))))
  (:method "append" "([BII)V" (b off length) (:public)
    (when (dex-if-eqz b) (java-return))
    (when (or
            (or (dex-if-ltz off) (dex-if-ltz length))
            (dex-if-gt (dex-add-int off length) (dex-array-length b)))
      (dex-throw (java-new "Ljava/lang/IndexOutOfBoundsException;" "()V")))
    (dex-invoke-direct this :self "expand" "(I)V" (dex-add-int (java-field "len" "I") length))
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V" b off
      (java-field "buffer" "[B") (java-field "len" "I") length)
    (java-set-field "len" "I" (dex-add-int (java-field "len" "I") length)))
  (:method "append" "(I)V" (b) (:public)
    (dex-invoke-direct this :self "expand" "(I)V" (dex-add-int (java-field "len" "I") 1))
    (let* ((%array-1 (java-field "buffer" "[B"))
           (%index-2 (let* ((%old-3 (java-field "len" "I")) (%new-4 (dex-add-int %old-3 1)))
                       (java-set-field "len" "I" %new-4)
                       %old-3)))
      (dex-aput-byte %array-1 %index-2 (dex-int-to-byte b))))
  (:method "clear" "()V" () (:public) (java-set-field "len" "I" 0))
  (:method "toByteArray" "()[B" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([BI)[B" (java-field "buffer" "[B")
                   (java-field "len" "I"))))
  (:method "byteAt" "(I)I" (i) (:public) (java-return (dex-aget-byte (java-field "buffer" "[B") i)))
  (:method "capacity" "()I" () (:public) (java-return (dex-array-length (java-field "buffer" "[B"))))
  (:method "length" "()I" () (:public) (java-return (java-field "len" "I")))
  (:method "buffer" "()[B" () (:public) (java-return (java-field "buffer" "[B")))
  (:method "setLength" "(I)V" (len) (:public) (java-set-field "len" "I" len))
  (:method "isEmpty" "()Z" () (:public) (java-return (b2i (dex-if-eqz (java-field "len" "I")))))
  (:method "isFull" "()Z" () (:public)
    (java-return (b2i (dex-if-eq (java-field "len" "I") (dex-array-length (java-field "buffer" "[B")))))))
(java-class "Lorg/apache/http/util/EntityUtils;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "org/apache/http/util/EntityUtils.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "toByteArray" "(Lorg/apache/http/HttpEntity;)[B" (entity) (:public :static)
    (when (dex-if-eqz entity)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "HTTP entity may not be null"))))
    (dex-try-with ((in (dex-invoke-interface entity "Lorg/apache/http/HttpEntity;" "getContent"
                         "()Ljava/io/InputStream;")))
      (progn
        (when (dex-if-eqz in) (java-return (dex-new-array "[B" 0)))
        (let ((out (java-new "Ljava/io/ByteArrayOutputStream;" "()V")))
          (dex-invoke-virtual in "Ljava/io/InputStream;" "transferTo" "(Ljava/io/OutputStream;)J" out)
          (java-return (dex-invoke-virtual out "Ljava/io/ByteArrayOutputStream;" "toByteArray" "()[B"))))))
  (:method "getContentCharSet" "(Lorg/apache/http/HttpEntity;)Ljava/lang/String;" (entity) (:public :static)
    (when (or
            (dex-if-eqz entity)
            (dex-if-eqz (dex-invoke-interface entity "Lorg/apache/http/HttpEntity;" "getContentType"
                          "()Lorg/apache/http/Header;")))
      (java-return 0))
    (java-for-each (e "[Lorg/apache/http/HeaderElement;"
                     (dex-invoke-interface
                       (dex-invoke-interface entity "Lorg/apache/http/HttpEntity;" "getContentType"
                         "()Lorg/apache/http/Header;") "Lorg/apache/http/Header;" "getElements"
                       "()[Lorg/apache/http/HeaderElement;"))
      (let ((p (dex-invoke-interface e "Lorg/apache/http/HeaderElement;" "getParameterByName"
                 "(Ljava/lang/String;)Lorg/apache/http/NameValuePair;" (dex-const-string "charset"))))
        (when (dex-if-nez p)
          (java-return (dex-invoke-interface p "Lorg/apache/http/NameValuePair;" "getValue"
                         "()Ljava/lang/String;")))))
    (java-return 0))
  (:method "toString" "(Lorg/apache/http/HttpEntity;Ljava/lang/String;)Ljava/lang/String;"
      (entity default-charset) (:public :static)
    (let ((charset (dex-invoke-static :self "getContentCharSet"
                     "(Lorg/apache/http/HttpEntity;)Ljava/lang/String;" entity)))
      (java-return (java-new "Ljava/lang/String;" "([BLjava/lang/String;)V"
                     (dex-invoke-static :self "toByteArray" "(Lorg/apache/http/HttpEntity;)[B" entity)
                     (if (dex-if-nez charset)
                       charset
                       (if (dex-if-nez default-charset) default-charset (dex-const-string "ISO-8859-1")))))))
  (:method "toString" "(Lorg/apache/http/HttpEntity;)Ljava/lang/String;" (entity) (:public :static)
    (java-return (dex-invoke-static :self "toString"
                   "(Lorg/apache/http/HttpEntity;Ljava/lang/String;)Ljava/lang/String;" entity 0))))
