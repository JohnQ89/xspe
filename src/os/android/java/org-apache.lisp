;;;; org-apache.lisp - Java classes of org-apache, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("java/io/" "IOException" "InputStream" "OutputStream" "Serializable")
  ("java/lang/" "Boolean" "Cloneable" "Double" "Exception" "IllegalArgumentException" "IllegalStateException"
    "Integer" "Long" "Math" "Number" "Object" "String" "StringBuilder" "System" "Throwable")
  ("java/net/" "HttpURLConnection" "InetAddress" "InetSocketAddress" "Socket" "SocketAddress" "URI" "URL"
    "URLDecoder" "URLEncoder")
  ("java/security/" "KeyStore" "Principal" "SecureRandom")
  ("java/security/cert/" "Certificate" "X509Certificate")
  ("java/text/" "SimpleDateFormat")
  ("java/util/" "ArrayList" "Arrays" "Collection" "Date" "HashMap" "Iterator" "LinkedHashMap" "List" "Locale"
    "Map" "Map$Entry" "Objects" "Set" "TimeZone")
  ("java/util/concurrent/" "TimeUnit")
  ("java/util/function/" "Predicate")
  ("javax/net/ssl/" "HostnameVerifier" "HttpsURLConnection" "KeyManager" "KeyManagerFactory" "SSLContext"
    "SSLException" "SSLSession" "SSLSocket" "TrustManager" "TrustManagerFactory")
  ("javax/security/auth/x500/" "X500Principal")
  ("org/apache/http/" "Header" "HeaderElement" "HeaderIterator" "HttpEntity" "HttpEntityEnclosingRequest"
    "HttpException" "HttpHost" "HttpMessage" "HttpRequest" "HttpRequestInterceptor" "HttpResponse"
    "HttpResponseInterceptor" "HttpStatus" "HttpVersion" "NameValuePair" "NoHttpResponseException"
    "ProtocolException" "ProtocolVersion" "RequestLine" "StatusLine")
  ("org/apache/http/auth/" "AuthScope" "Credentials")
  ("org/apache/http/client/" "ClientProtocolException" "CookieStore" "CredentialsProvider" "HttpClient"
    "HttpRequestRetryHandler" "RedirectHandler" "ResponseHandler")
  ("org/apache/http/client/entity/" "UrlEncodedFormEntity")
  ("org/apache/http/client/methods/" "AbortableHttpRequest" "HttpDelete" "HttpEntityEnclosingRequestBase"
    "HttpGet" "HttpHead" "HttpOptions" "HttpPost" "HttpPut" "HttpRequestBase" "HttpTrace" "HttpUriRequest")
  ("org/apache/http/client/params/" "ClientPNames")
  ("org/apache/http/client/protocol/" "ClientContext")
  ("org/apache/http/client/utils/" "URLEncodedUtils")
  ("org/apache/http/conn/" "ClientConnectionManager" "EofSensorInputStream")
  ("org/apache/http/conn/params/" "ConnManagerParams" "ConnPerRoute" "ConnPerRouteBean")
  ("org/apache/http/conn/scheme/" "HostNameResolver" "LayeredSocketFactory" "PlainSocketFactory" "Scheme"
    "SchemeRegistry" "SocketFactory")
  ("org/apache/http/conn/ssl/" "AbstractVerifier" "AllowAllHostnameVerifier" "BrowserCompatHostnameVerifier"
    "SSLSocketFactory" "StrictHostnameVerifier" "X509HostnameVerifier")
  ("org/apache/http/cookie/" "Cookie" "CookieOrigin" "CookieSpec" "CookieSpecFactory" "CookieSpecRegistry"
    "MalformedCookieException" "SetCookie")
  ("org/apache/http/entity/" "AbstractHttpEntity" "BasicHttpEntity" "ByteArrayEntity" "HttpEntityWrapper"
    "InputStreamEntity" "StringEntity")
  ("org/apache/http/impl/client/" "AbstractHttpClient" "BasicCookieStore" "BasicCredentialsProvider"
    "DefaultHttpClient" "DefaultHttpRequestRetryHandler" "DefaultRedirectHandler")
  ("org/apache/http/impl/conn/" "SingleClientConnManager")
  ("org/apache/http/impl/conn/tsccm/" "ThreadSafeClientConnManager")
  ("org/apache/http/impl/cookie/" "BasicClientCookie" "BrowserCompatSpec" "DateParseException" "DateUtils")
  ("org/apache/http/message/" "AbstractHttpMessage" "AbstractHttpMessage$1" "BasicHeader" "BasicHeaderElement"
    "BasicHttpResponse" "BasicNameValuePair" "BasicRequestLine" "BasicStatusLine")
  ("org/apache/http/params/" "AbstractHttpParams" "BasicHttpParams" "CoreConnectionPNames"
    "CoreProtocolPNames" "HttpConnectionParams" "HttpParams" "HttpProtocolParams")
  ("org/apache/http/protocol/" "BasicHttpContext" "ExecutionContext" "HTTP" "HttpContext"
    "SyncBasicHttpContext")
  ("org/apache/http/util/" "ByteArrayBuffer" "EntityUtils"))
(java-class "~Header;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getName" "()~String;" () (:public :abstract))
  (:method "getValue" "()~String;" () (:public :abstract))
  (:method "getElements" "()[~HeaderElement;" () (:public :abstract)))
(java-class "~HeaderElement;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getName" "()~String;" () (:public :abstract))
  (:method "getValue" "()~String;" () (:public :abstract))
  (:method "getParameters" "()[~NameValuePair;" () (:public :abstract))
  (:method "getParameterByName" "(~String;)~NameValuePair;" (name) (:public :abstract))
  (:method "getParameterCount" "()I" () (:public :abstract))
  (:method "getParameter" "(I)~NameValuePair;" (index) (:public :abstract)))
(java-class "~HeaderIterator;"
  (:super "~Object;" :interfaces ("~Iterator;") :access (:public :abstract :interface) :source t)
  (:method "hasNext" "()Z" () (:public :abstract))
  (:method "nextHeader" "()~Header;" () (:public :abstract)))
(java-class "~HttpEntity;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "isRepeatable" "()Z" () (:public :abstract))
  (:method "isChunked" "()Z" () (:public :abstract))
  (:method "getContentLength" "()J" () (:public :abstract))
  (:method "getContentType" "()~Header;" () (:public :abstract))
  (:method "getContentEncoding" "()~Header;" () (:public :abstract))
  (:method "getContent" "()~InputStream;" () (:public :abstract))
  (:method "writeTo" "(~OutputStream;)V" (outstream) (:public :abstract))
  (:method "isStreaming" "()Z" () (:public :abstract))
  (:method "consumeContent" "()V" () (:public :abstract)))
(java-class "~HttpEntityEnclosingRequest;"
  (:super "~Object;" :interfaces ("~HttpRequest;") :access (:public :abstract :interface) :source t)
  (:method "expectContinue" "()Z" () (:public :abstract))
  (:method "setEntity" "(~HttpEntity;)V" (entity) (:public :abstract))
  (:method "getEntity" "()~HttpEntity;" () (:public :abstract)))
(java-class "~HttpException;"
  (:super "~Exception;" :access (:public) :source t)
  (:super-init "()V" ())
  (:super-init "(~String;)V" (message))
  (:super-init "(~String;~Throwable;)V" (message cause)))
(java-class "~HttpHost;"
  (:super "~Object;" :interfaces ("~Cloneable;") :access (:public :final) :source t)
  (:field "DEFAULT_SCHEME_NAME" "~String;" (:public :static :final) (dex-const-string "http"))
  (:fields "~String;" (:private :final) "hostname" "schemeName")
  (:field "port" "I" (:private :final))
  (:method "<init>" "(~String;I~String;)V" (hostname port scheme) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz hostname)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Host name may not be null"))))
    (java-set-field "hostname" hostname)
    (java-set-field "port" port)
    (java-set-field "schemeName"
      (if (dex-if-nez scheme)
        (dex-invoke-virtual scheme "~String;" "toLowerCase" "(~Locale;)~String;"
          (dex-sget-object "~Locale;" "ENGLISH" "~Locale;"))
        (java-sget "DEFAULT_SCHEME_NAME"))))
  (:method "<init>" "(~String;I)V" (hostname port) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~String;I~String;)V" hostname port 0))
  (:method "<init>" "(~String;)V" (hostname) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~String;I~String;)V" hostname -1 0))
  (:method "<init>" "(~HttpHost;)V" (httphost) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~String;I~String;)V"
      (dex-iget-object httphost :self "hostname" "~String;") (dex-iget httphost :self "port" "I")
      (dex-iget-object httphost :self "schemeName" "~String;")))
  (:get "getHostName" "hostname")
  (:get "getPort" "port")
  (:get "getSchemeName" "schemeName")
  (:method "toURI" "()~String;" () (:public)
    (java-return (java-string ("~String;" (java-field "schemeName")) "://"
                   ("~String;" (java-self "toHostString" this)))))
  (:method "toHostString" "()~String;" () (:public)
    (java-return (if (dex-if-ne (java-field "port") -1)
                   (java-string ("~String;" (java-field "hostname")) ":" ("I" (java-field "port")))
                   (java-field "hostname"))))
  (:method "toString" "()~String;" () (:public) (java-return (java-self "toURI" this)))
  (:method "equals" "(~Object;)Z" (o) (:public)
    :form
    (let ((h 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (java-instance h :self o)
                                (dex-if-nez (dex-invoke-virtual (java-field "hostname") "~String;"
                                              "equalsIgnoreCase" "(~String;)Z"
                                              (dex-iget-object h :self "hostname" "~String;"))))
                              (dex-if-eq (java-field "port") (dex-iget h :self "port" "I")))
                            (dex-if-nez (dex-invoke-virtual (java-field "schemeName") "~String;" "equals"
                                          "(~Object;)Z" (dex-iget-object h :self "schemeName" "~String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-xor-int
                   (dex-xor-int
                     (dex-invoke-virtual
                       (dex-invoke-virtual (java-field "hostname") "~String;" "toLowerCase"
                         "(~Locale;)~String;" (dex-sget-object "~Locale;" "ENGLISH" "~Locale;")) "~String;"
                       "hashCode" "()I") (java-field "port"))
                   (dex-invoke-virtual (java-field "schemeName") "~String;" "hashCode" "()I"))))
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~Object;" "clone" "()~Object;"))))
(java-class "~HttpMessage;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getProtocolVersion" "()~ProtocolVersion;" () (:public :abstract))
  (:method "containsHeader" "(~String;)Z" (name) (:public :abstract))
  (:method "getHeaders" "(~String;)[~Header;" (name) (:public :abstract))
  (:method "getFirstHeader" "(~String;)~Header;" (name) (:public :abstract))
  (:method "getLastHeader" "(~String;)~Header;" (name) (:public :abstract))
  (:method "getAllHeaders" "()[~Header;" () (:public :abstract))
  (:method "addHeader" "(~Header;)V" (header) (:public :abstract))
  (:method "addHeader" "(~String;~String;)V" (name value) (:public :abstract))
  (:method "setHeader" "(~Header;)V" (header) (:public :abstract))
  (:method "setHeader" "(~String;~String;)V" (name value) (:public :abstract))
  (:method "setHeaders" "([~Header;)V" (headers) (:public :abstract))
  (:method "removeHeader" "(~Header;)V" (header) (:public :abstract))
  (:method "removeHeaders" "(~String;)V" (name) (:public :abstract))
  (:method "headerIterator" "()~HeaderIterator;" () (:public :abstract))
  (:method "headerIterator" "(~String;)~HeaderIterator;" (name) (:public :abstract))
  (:method "getParams" "()~HttpParams;" () (:public :abstract))
  (:method "setParams" "(~HttpParams;)V" (params) (:public :abstract)))
(java-class "~HttpRequest;"
  (:super "~Object;" :interfaces ("~HttpMessage;") :access (:public :abstract :interface) :source t)
  (:method "getRequestLine" "()~RequestLine;" () (:public :abstract)))
(java-class "~HttpRequestInterceptor;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "process" "(~HttpRequest;~HttpContext;)V" (request context) (:public :abstract)))
(java-class "~HttpResponse;"
  (:super "~Object;" :interfaces ("~HttpMessage;") :access (:public :abstract :interface) :source t)
  (:method "getStatusLine" "()~StatusLine;" () (:public :abstract))
  (:method "setStatusLine" "(~StatusLine;)V" (statusline) (:public :abstract))
  (:method "setStatusLine" "(~ProtocolVersion;I)V" (ver code) (:public :abstract))
  (:method "setStatusLine" "(~ProtocolVersion;I~String;)V" (ver code reason) (:public :abstract))
  (:method "setStatusCode" "(I)V" (code) (:public :abstract))
  (:method "setReasonPhrase" "(~String;)V" (reason) (:public :abstract))
  (:method "getEntity" "()~HttpEntity;" () (:public :abstract))
  (:method "setEntity" "(~HttpEntity;)V" (entity) (:public :abstract))
  (:method "getLocale" "()~Locale;" () (:public :abstract))
  (:method "setLocale" "(~Locale;)V" (loc) (:public :abstract)))
(java-class "~HttpResponseInterceptor;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "process" "(~HttpResponse;~HttpContext;)V" (response context) (:public :abstract)))
(java-class "~HttpStatus;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:consts ("SC_CONTINUE" 100) ("SC_OK" 200) ("SC_CREATED" 201) ("SC_ACCEPTED" 202) ("SC_NO_CONTENT" 204)
    ("SC_PARTIAL_CONTENT" 206) ("SC_MULTIPLE_CHOICES" 300) ("SC_MOVED_PERMANENTLY" 301)
    ("SC_MOVED_TEMPORARILY" 302) ("SC_SEE_OTHER" 303) ("SC_NOT_MODIFIED" 304) ("SC_TEMPORARY_REDIRECT" 307)
    ("SC_BAD_REQUEST" 400) ("SC_UNAUTHORIZED" 401) ("SC_FORBIDDEN" 403) ("SC_NOT_FOUND" 404)
    ("SC_REQUEST_TIMEOUT" 408) ("SC_INTERNAL_SERVER_ERROR" 500) ("SC_NOT_IMPLEMENTED" 501)
    ("SC_BAD_GATEWAY" 502) ("SC_SERVICE_UNAVAILABLE" 503) ("SC_GATEWAY_TIMEOUT" 504)))
(java-class "~HttpVersion;"
  (:super "~ProtocolVersion;" :access (:public :final) :source t)
  (:field "HTTP" "~String;" (:public :static :final) (dex-const-string "HTTP"))
  (:fields "~HttpVersion;" (:public :static :final) "HTTP_0_9" "HTTP_1_0" "HTTP_1_1")
  (:method "<init>" "(II)V" (major minor) (:public :constructor)
    (dex-invoke-direct this "~ProtocolVersion;" "<init>" "(~String;II)V" (java-sget "HTTP") major minor))
  (:method "forVersion" "(II)~ProtocolVersion;" (major minor) (:public)
    (java-return (if (and
                       (dex-if-eq major (dex-iget this "~ProtocolVersion;" "major" "I"))
                       (dex-if-eq minor (dex-iget this "~ProtocolVersion;" "minor" "I")))
                   this
                   (java-new :self "(II)V" major minor))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "HTTP_0_9" :self (java-new :self "(II)V" 0 9))
    (dex-sput-object :self "HTTP_1_0" :self (java-new :self "(II)V" 1 0))
    (dex-sput-object :self "HTTP_1_1" :self (java-new :self "(II)V" 1 1))))
(java-class "~NameValuePair;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getName" "()~String;" () (:public :abstract))
  (:method "getValue" "()~String;" () (:public :abstract)))
(java-class "~NoHttpResponseException;"
  (:super "~IOException;" :access (:public) :source t)
  (:super-init "(~String;)V" (message)))
(java-class "Lorg/apache/http/ParseException;"
  (:super "Ljava/lang/RuntimeException;" :access (:public) :source t)
  (:super-init "()V" ())
  (:super-init "(~String;)V" (message)))
(java-class "~ProtocolException;"
  (:super "~HttpException;" :access (:public) :source t)
  (:super-init "()V" ())
  (:super-init "(~String;)V" (message))
  (:super-init "(~String;~Throwable;)V" (message cause)))
(java-class "~ProtocolVersion;"
  (:super "~Object;" :interfaces ("~Serializable;" "~Cloneable;") :access (:public) :source t)
  (:field "protocol" "~String;" (:protected :final))
  (:fields "I" (:protected :final) "major" "minor")
  (:method "<init>" "(~String;II)V" (protocol major minor) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz protocol)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Protocol name may not be null"))))
    (java-set-field "protocol" protocol)
    (java-set-field "major" major)
    (java-set-field "minor" minor))
  (:get "getProtocol" "protocol" (:public :final))
  (:get "getMajor" "major" (:public :final))
  (:get "getMinor" "minor" (:public :final))
  (:method "forVersion" "(II)~ProtocolVersion;" (major minor) (:public)
    (java-return (if (and (dex-if-eq major (java-field "major")) (dex-if-eq minor (java-field "minor")))
                   this
                   (java-new :self "(~String;II)V" (java-field "protocol") major minor))))
  (:method "hashCode" "()I" () (:public :final)
    (java-return (dex-xor-int
                   (dex-xor-int (dex-invoke-virtual (java-field "protocol") "~String;" "hashCode" "()I")
                     (dex-mul-int (java-field "major") 100000)) (java-field "minor"))))
  (:method "equals" "(~Object;)Z" (o) (:public)
    :form
    (let ((v 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (java-instance v :self o)
                                (dex-if-nez (dex-invoke-virtual (java-field "protocol") "~String;" "equals"
                                              "(~Object;)Z" (dex-iget-object v :self "protocol" "~String;"))))
                              (dex-if-eq (java-field "major") (dex-iget v :self "major" "I")))
                            (dex-if-eq (java-field "minor") (dex-iget v :self "minor" "I"))))))))
  (:method "toString" "()~String;" () (:public)
    (java-return (java-string ("~String;" (java-field "protocol")) ("C" 47) ("I" (java-field "major"))
                   ("C" 46) ("I" (java-field "minor")))))
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~Object;" "clone" "()~Object;"))))
(java-class "~RequestLine;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getMethod" "()~String;" () (:public :abstract))
  (:method "getProtocolVersion" "()~ProtocolVersion;" () (:public :abstract))
  (:method "getUri" "()~String;" () (:public :abstract)))
(java-class "~StatusLine;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getProtocolVersion" "()~ProtocolVersion;" () (:public :abstract))
  (:method "getStatusCode" "()I" () (:public :abstract))
  (:method "getReasonPhrase" "()~String;" () (:public :abstract)))
(java-class "~AuthScope;"
  (:super "~Object;" :access (:public) :source t)
  (:fields "~String;" (:public :static :final) "ANY_HOST" "ANY_REALM" "ANY_SCHEME")
  (:const "ANY_PORT" -1)
  (:field "ANY" "~AuthScope;" (:public :static :final))
  (:fields "~String;" (:private :final) "scheme" "realm" "host")
  (:field "port" "I" (:private :final))
  (:method "<init>" "(~String;I~String;~String;)V" (host port realm scheme) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "host" (if (dex-if-nez host)
                             (dex-invoke-virtual host "~String;" "toLowerCase" "(~Locale;)~String;"
                               (dex-sget-object "~Locale;" "ENGLISH" "~Locale;"))
                             0))
    (java-set-field "port" (if (dex-if-ltz port) (java-sget "ANY_PORT") port))
    (java-set-field "realm" realm)
    (java-set-field "scheme" (if (dex-if-nez scheme)
                               (dex-invoke-virtual scheme "~String;" "toUpperCase" "(~Locale;)~String;"
                                 (dex-sget-object "~Locale;" "ENGLISH" "~Locale;"))
                               0)))
  (:method "<init>" "(~String;I~String;)V" (host port realm) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~String;I~String;~String;)V" host port realm
      (java-sget "ANY_SCHEME")))
  (:method "<init>" "(~String;I)V" (host port) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~String;I~String;~String;)V" host port (java-sget "ANY_REALM")
      (java-sget "ANY_SCHEME")))
  (:method "<init>" "(~AuthScope;)V" (authscope) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~String;I~String;~String;)V"
      (dex-iget-object authscope :self "host" "~String;") (dex-iget authscope :self "port" "I")
      (dex-iget-object authscope :self "realm" "~String;")
      (dex-iget-object authscope :self "scheme" "~String;")))
  (:get "getHost" "host")
  (:get "getPort" "port")
  (:get "getRealm" "realm")
  (:get "getScheme" "scheme")
  (:method "match" "(~AuthScope;)I" (that) (:public)
    (let ((factor 0))
      (if (dex-if-nez (dex-invoke-static "~Objects;" "equals" "(~Object;~Object;)Z" (java-field "scheme")
                        (dex-iget-object that :self "scheme" "~String;")))
        (setq factor (dex-add-int factor 1))
        (when (and
                (dex-if-nez (java-field "scheme"))
                (dex-if-nez (dex-iget-object that :self "scheme" "~String;")))
          (java-return -1)))
      (if (dex-if-nez (dex-invoke-static "~Objects;" "equals" "(~Object;~Object;)Z" (java-field "realm")
                        (dex-iget-object that :self "realm" "~String;")))
        (setq factor (dex-add-int factor 2))
        (when (and
                (dex-if-nez (java-field "realm"))
                (dex-if-nez (dex-iget-object that :self "realm" "~String;")))
          (java-return -1)))
      (if (dex-if-eq (java-field "port") (dex-iget that :self "port" "I"))
        (setq factor (dex-add-int factor 4))
        (when (and
                (dex-if-ne (java-field "port") (java-sget "ANY_PORT"))
                (dex-if-ne (dex-iget that :self "port" "I") (java-sget "ANY_PORT")))
          (java-return -1)))
      (if (dex-if-nez (dex-invoke-static "~Objects;" "equals" "(~Object;~Object;)Z" (java-field "host")
                        (dex-iget-object that :self "host" "~String;")))
        (setq factor (dex-add-int factor 8))
        (when (and
                (dex-if-nez (java-field "host"))
                (dex-if-nez (dex-iget-object that :self "host" "~String;")))
          (java-return -1)))
      (java-return factor)))
  (:method "equals" "(~Object;)Z" (o) (:public)
    :form
    (let ((a 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (and
                                  (java-instance a :self o)
                                  (dex-if-nez (dex-invoke-static "~Objects;" "equals" "(~Object;~Object;)Z"
                                                (java-field "host") (dex-iget-object a :self "host" "~String;"))))
                                (dex-if-eq (java-field "port") (dex-iget a :self "port" "I")))
                              (dex-if-nez (dex-invoke-static "~Objects;" "equals" "(~Object;~Object;)Z"
                                            (java-field "realm") (dex-iget-object a :self "realm" "~String;"))))
                            (dex-if-nez (dex-invoke-static "~Objects;" "equals" "(~Object;~Object;)Z"
                                          (java-field "scheme") (dex-iget-object a :self "scheme" "~String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "~Objects;" "hash" "([~Object;)I"
                   (java-array "[~Object;" (java-field "host")
                     (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" (java-field "port"))
                     (java-field "realm") (java-field "scheme")))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "ANY_HOST" 0)
    (java-sput "ANY_REALM" 0)
    (java-sput "ANY_SCHEME" 0)
    (dex-sput-object :self "ANY"
      :self (java-new :self "(~String;I~String;~String;)V" (java-sget "ANY_HOST") (java-sget "ANY_PORT")
              (java-sget "ANY_REALM") (java-sget "ANY_SCHEME")))))
(java-class "~Credentials;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getUserPrincipal" "()~Principal;" () (:public :abstract))
  (:method "getPassword" "()~String;" () (:public :abstract)))
(java-class "Lorg/apache/http/auth/UsernamePasswordCredentials;"
  (:super "~Object;" :interfaces ("~Credentials;") :access (:public) :source t)
  (:fields "~String;" (:private :final) "userName" "password")
  (:method "<init>" "(~String;~String;)V" (user-name password) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz user-name)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Username may not be null"))))
    (java-set-field "userName" user-name)
    (java-set-field "password" password))
  (:method "<init>" "(~String;)V" (username-password) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (let ((colon (dex-invoke-virtual username-password "~String;" "indexOf" "(I)I" 58)))
      (java-set-field "userName"
        (if (dex-if-gez colon)
          (dex-invoke-virtual username-password "~String;" "substring" "(II)~String;" 0 colon)
          username-password))
      (java-set-field "password"
        (if (dex-if-gez colon)
          (dex-invoke-virtual username-password "~String;" "substring" "(I)~String;" (dex-add-int colon 1))
          0))))
  (:get "getUserName" "userName")
  (:method "getUserPrincipal" "()~Principal;" () (:public)
    (java-return (dex-invoke-custom "~Principal;" "getName" "()~String;"
                   (:invoke-direct :self "lambda$getUserPrincipal$0" "()~String;") this)))
  (:get "getPassword" "password")
  (:get "lambda$getUserPrincipal$0" "userName" (:private :synthetic)))
(java-class "~ClientProtocolException;"
  (:super "~IOException;" :access (:public) :source t)
  (:super-init "()V" ())
  (:super-init "(~String;)V" (s))
  (:super-init "(~Throwable;)V" (cause))
  (:super-init "(~String;~Throwable;)V" (message cause)))
(java-class "~CookieStore;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "addCookie" "(~Cookie;)V" (cookie) (:public :abstract))
  (:method "getCookies" "()~List;" () (:public :abstract))
  (:method "clearExpired" "(~Date;)Z" (date) (:public :abstract))
  (:method "clear" "()V" () (:public :abstract)))
(java-class "~CredentialsProvider;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "setCredentials" "(~AuthScope;~Credentials;)V" (authscope credentials) (:public :abstract))
  (:method "getCredentials" "(~AuthScope;)~Credentials;" (authscope) (:public :abstract))
  (:method "clear" "()V" () (:public :abstract)))
(java-class "~HttpClient;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getParams" "()~HttpParams;" () (:public :abstract))
  (:method "getConnectionManager" "()~ClientConnectionManager;" () (:public :abstract))
  (:method "execute" "(~HttpUriRequest;)~HttpResponse;" (request) (:public :abstract))
  (:method "execute" "(~HttpUriRequest;~HttpContext;)~HttpResponse;" (request context) (:public :abstract))
  (:method "execute" "(~HttpHost;~HttpRequest;)~HttpResponse;" (target request) (:public :abstract))
  (:method "execute" "(~HttpHost;~HttpRequest;~HttpContext;)~HttpResponse;" (target request context)
      (:public :abstract))
  (:method "execute" "(~HttpUriRequest;~ResponseHandler;)~Object;" (request response-handler)
      (:public :abstract))
  (:method "execute" "(~HttpUriRequest;~ResponseHandler;~HttpContext;)~Object;"
      (request response-handler context) (:public :abstract)))
(java-class "~HttpRequestRetryHandler;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "retryRequest" "(~IOException;I~HttpContext;)Z" (exception execution-count context)
      (:public :abstract)))
(java-class "Lorg/apache/http/client/HttpResponseException;"
  (:super "~ClientProtocolException;" :access (:public) :source t)
  (:field "statusCode" "I" (:private :final))
  (:method "<init>" "(I~String;)V" (status-code s) (:public :constructor)
    (dex-invoke-direct this "~ClientProtocolException;" "<init>" "(~String;)V" s)
    (java-set-field "statusCode" status-code))
  (:get "getStatusCode" "statusCode"))
(java-class "~RedirectHandler;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "isRedirectRequested" "(~HttpResponse;~HttpContext;)Z" (response context) (:public :abstract))
  (:method "getLocationURI" "(~HttpResponse;~HttpContext;)~URI;" (response context) (:public :abstract)))
(java-class "~ResponseHandler;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "handleResponse" "(~HttpResponse;)~Object;" (response) (:public :abstract)))
(java-class "~UrlEncodedFormEntity;"
  (:super "~StringEntity;" :access (:public) :source t)
  (:method "<init>" "(~List;~String;)V" (parameters encoding) (:public :constructor)
    (dex-invoke-direct this "~StringEntity;" "<init>" "(~String;~String;)V"
      (dex-invoke-static "~URLEncodedUtils;" "format" "(~List;~String;)~String;" parameters encoding) encoding)
    (dex-invoke-virtual this :self "setContentType" "(~String;)V"
      (java-string "application/x-www-form-urlencoded"
        ("~String;" (if (dex-if-nez encoding)
                      (java-string "; charset=" ("~String;" encoding))
                      (dex-const-string ""))))))
  (:method "<init>" "(~List;)V" (parameters) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~List;~String;)V" parameters (dex-const-string "ISO-8859-1"))))
(java-class "~AbortableHttpRequest;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "abort" "()V" () (:public :abstract)))
(java-class "~HttpDelete;"
  (:super "~HttpRequestBase;" :access (:public) :source t)
  (:field "METHOD_NAME" "~String;" (:public :static :final) (dex-const-string "DELETE"))
  (:super-init "()V" ())
  (:method "<init>" "(~URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V" uri))
  (:method "<init>" "(~String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V"
      (dex-invoke-static "~URI;" "create" "(~String;)~URI;" uri)))
  (:method "getMethod" "()~String;" () (:public) (java-return (java-sget "METHOD_NAME"))))
(java-class "~HttpEntityEnclosingRequestBase;"
  (:super "~HttpRequestBase;" :interfaces ("~HttpEntityEnclosingRequest;") :access (:public :abstract)
    :source t)
  (:field "entity" "~HttpEntity;" (:private))
  (:super-init "()V" ())
  (:get "getEntity" "entity")
  (:set "setEntity" "entity" entity)
  (:method "expectContinue" "()Z" () (:public)
    (let ((expect (dex-invoke-virtual this :self "getFirstHeader" "(~String;)~Header;"
                    (dex-const-string "Expect"))))
      (java-return (b2i (and
                          (dex-if-nez expect)
                          (dex-if-nez (dex-invoke-virtual (dex-const-string "100-continue") "~String;"
                                        "equalsIgnoreCase" "(~String;)Z"
                                        (dex-invoke-interface expect "~Header;" "getValue" "()~String;")))))))))
(java-class "~HttpGet;"
  (:super "~HttpRequestBase;" :access (:public) :source t)
  (:field "METHOD_NAME" "~String;" (:public :static :final) (dex-const-string "GET"))
  (:super-init "()V" ())
  (:method "<init>" "(~URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V" uri))
  (:method "<init>" "(~String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V"
      (dex-invoke-static "~URI;" "create" "(~String;)~URI;" uri)))
  (:method "getMethod" "()~String;" () (:public) (java-return (java-sget "METHOD_NAME"))))
(java-class "~HttpHead;"
  (:super "~HttpRequestBase;" :access (:public) :source t)
  (:field "METHOD_NAME" "~String;" (:public :static :final) (dex-const-string "HEAD"))
  (:super-init "()V" ())
  (:method "<init>" "(~URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V" uri))
  (:method "<init>" "(~String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V"
      (dex-invoke-static "~URI;" "create" "(~String;)~URI;" uri)))
  (:method "getMethod" "()~String;" () (:public) (java-return (java-sget "METHOD_NAME"))))
(java-class "~HttpOptions;"
  (:super "~HttpRequestBase;" :access (:public) :source t)
  (:field "METHOD_NAME" "~String;" (:public :static :final) (dex-const-string "OPTIONS"))
  (:super-init "()V" ())
  (:method "<init>" "(~URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V" uri))
  (:method "<init>" "(~String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V"
      (dex-invoke-static "~URI;" "create" "(~String;)~URI;" uri)))
  (:method "getMethod" "()~String;" () (:public) (java-return (java-sget "METHOD_NAME"))))
(java-class "~HttpPost;"
  (:super "~HttpEntityEnclosingRequestBase;" :access (:public) :source t)
  (:field "METHOD_NAME" "~String;" (:public :static :final) (dex-const-string "POST"))
  (:super-init "()V" ())
  (:method "<init>" "(~URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpEntityEnclosingRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V" uri))
  (:method "<init>" "(~String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpEntityEnclosingRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V"
      (dex-invoke-static "~URI;" "create" "(~String;)~URI;" uri)))
  (:method "getMethod" "()~String;" () (:public) (java-return (java-sget "METHOD_NAME"))))
(java-class "~HttpPut;"
  (:super "~HttpEntityEnclosingRequestBase;" :access (:public) :source t)
  (:field "METHOD_NAME" "~String;" (:public :static :final) (dex-const-string "PUT"))
  (:super-init "()V" ())
  (:method "<init>" "(~URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpEntityEnclosingRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V" uri))
  (:method "<init>" "(~String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpEntityEnclosingRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V"
      (dex-invoke-static "~URI;" "create" "(~String;)~URI;" uri)))
  (:method "getMethod" "()~String;" () (:public) (java-return (java-sget "METHOD_NAME"))))
(java-class "~HttpRequestBase;"
  (:super "~AbstractHttpMessage;" :interfaces ("~HttpUriRequest;" "~AbortableHttpRequest;" "~Cloneable;")
    :access (:public :abstract) :source t)
  (:field "uri" "~URI;" (:private))
  (:field "aborted" "Z" (:private :volatile))
  (:super-init "()V" ())
  (:method "getMethod" "()~String;" () (:public :abstract))
  (:method "getProtocolVersion" "()~ProtocolVersion;" () (:public)
    (java-return (dex-invoke-static "~HttpProtocolParams;" "getVersion" "(~HttpParams;)~ProtocolVersion;"
                   (dex-invoke-virtual this :self "getParams" "()~HttpParams;"))))
  (:get "getURI" "uri")
  (:set "setURI" "uri" uri)
  (:method "getRequestLine" "()~RequestLine;" () (:public)
    (let ((path (if (dex-if-nez (java-field "uri"))
                  (dex-invoke-virtual (java-field "uri") "~URI;" "toASCIIString" "()~String;")
                  0)))
      (java-return (java-new "~BasicRequestLine;" "(~String;~String;~ProtocolVersion;)V"
                     (java-self "getMethod" this)
                     (if (or
                           (dex-if-eqz path)
                           (dex-if-nez (dex-invoke-virtual path "~String;" "isEmpty" "()Z")))
                       (dex-const-string "/")
                       path) (java-self "getProtocolVersion" this)))))
  (:method "abort" "()V" () (:public) (java-set-field "aborted" 1))
  (:get "isAborted" "aborted")
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~AbstractHttpMessage;" "clone" "()~Object;"))))
(java-class "~HttpTrace;"
  (:super "~HttpRequestBase;" :access (:public) :source t)
  (:field "METHOD_NAME" "~String;" (:public :static :final) (dex-const-string "TRACE"))
  (:super-init "()V" ())
  (:method "<init>" "(~URI;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V" uri))
  (:method "<init>" "(~String;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "~HttpRequestBase;" "<init>" "()V")
    (dex-invoke-virtual this :self "setURI" "(~URI;)V"
      (dex-invoke-static "~URI;" "create" "(~String;)~URI;" uri)))
  (:method "getMethod" "()~String;" () (:public) (java-return (java-sget "METHOD_NAME"))))
(java-class "~HttpUriRequest;"
  (:super "~Object;" :interfaces ("~HttpRequest;") :access (:public :abstract :interface) :source t)
  (:method "getMethod" "()~String;" () (:public :abstract))
  (:method "getURI" "()~URI;" () (:public :abstract))
  (:method "abort" "()V" () (:public :abstract))
  (:method "isAborted" "()Z" () (:public :abstract)))
(java-class "~ClientPNames;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:field "CONNECTION_MANAGER_FACTORY_CLASS_NAME" "~String;" (:public :static :final)
    (dex-const-string "http.connection-manager.factory-class-name"))
  (:field "CONNECTION_MANAGER_FACTORY" "~String;" (:public :static :final)
    (dex-const-string "http.connection-manager.factory-object"))
  (:field "HANDLE_REDIRECTS" "~String;" (:public :static :final)
    (dex-const-string "http.protocol.handle-redirects"))
  (:field "REJECT_RELATIVE_REDIRECT" "~String;" (:public :static :final)
    (dex-const-string "http.protocol.reject-relative-redirect"))
  (:field "MAX_REDIRECTS" "~String;" (:public :static :final) (dex-const-string "http.protocol.max-redirects"))
  (:field "ALLOW_CIRCULAR_REDIRECTS" "~String;" (:public :static :final)
    (dex-const-string "http.protocol.allow-circular-redirects"))
  (:field "HANDLE_AUTHENTICATION" "~String;" (:public :static :final)
    (dex-const-string "http.protocol.handle-authentication"))
  (:field "COOKIE_POLICY" "~String;" (:public :static :final) (dex-const-string "http.protocol.cookie-policy"))
  (:field "VIRTUAL_HOST" "~String;" (:public :static :final) (dex-const-string "http.virtual-host"))
  (:field "DEFAULT_HEADERS" "~String;" (:public :static :final) (dex-const-string "http.default-headers"))
  (:field "DEFAULT_HOST" "~String;" (:public :static :final) (dex-const-string "http.default-host")))
(java-class "~ClientContext;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:field "COOKIESPEC_REGISTRY" "~String;" (:public :static :final)
    (dex-const-string "http.cookiespec-registry"))
  (:field "AUTHSCHEME_REGISTRY" "~String;" (:public :static :final)
    (dex-const-string "http.authscheme-registry"))
  (:field "COOKIE_STORE" "~String;" (:public :static :final) (dex-const-string "http.cookie-store"))
  (:field "COOKIE_SPEC" "~String;" (:public :static :final) (dex-const-string "http.cookie-spec"))
  (:field "COOKIE_ORIGIN" "~String;" (:public :static :final) (dex-const-string "http.cookie-origin"))
  (:field "CREDS_PROVIDER" "~String;" (:public :static :final)
    (dex-const-string "http.auth.credentials-provider"))
  (:field "TARGET_AUTH_STATE" "~String;" (:public :static :final) (dex-const-string "http.auth.target-scope"))
  (:field "PROXY_AUTH_STATE" "~String;" (:public :static :final) (dex-const-string "http.auth.proxy-scope"))
  (:field "AUTH_SCHEME_PREF" "~String;" (:public :static :final) (dex-const-string "http.auth.scheme-pref"))
  (:field "USER_TOKEN" "~String;" (:public :static :final) (dex-const-string "http.user-token")))
(java-class "~URLEncodedUtils;"
  (:super "~Object;" :access (:public) :source t)
  (:field "CONTENT_TYPE" "~String;" (:public :static :final)
    (dex-const-string "application/x-www-form-urlencoded"))
  (:super-init "()V" ())
  (:method "format" "(~List;~String;)~String;" (parameters encoding) (:public :static)
    (let ((charset (if (dex-if-nez encoding) encoding (dex-const-string "ISO-8859-1"))))
      (let ((result (java-new "~StringBuilder;" "()V")))
        (dex-try
          (java-for-each (p "~List;" parameters :as "~NameValuePair;")
            (when (dex-if-gtz (dex-invoke-virtual result "~StringBuilder;" "length" "()I"))
              (dex-invoke-virtual result "~StringBuilder;" "append" "(C)~StringBuilder;" 38))
            (dex-invoke-virtual result "~StringBuilder;" "append" "(~String;)~StringBuilder;"
              (dex-invoke-static "~URLEncoder;" "encode" "(~String;~String;)~String;"
                (dex-invoke-interface p "~NameValuePair;" "getName" "()~String;") charset))
            (when (dex-if-nez (dex-invoke-interface p "~NameValuePair;" "getValue" "()~String;"))
              (dex-invoke-virtual
                (dex-invoke-virtual result "~StringBuilder;" "append" "(C)~StringBuilder;" 61)
                "~StringBuilder;" "append" "(~String;)~StringBuilder;"
                (dex-invoke-static "~URLEncoder;" "encode" "(~String;~String;)~String;"
                  (dex-invoke-interface p "~NameValuePair;" "getValue" "()~String;") charset))))
          (:catch ("Ljava/io/UnsupportedEncodingException;") e
            (dex-throw (java-new "~IllegalArgumentException;" "(~Throwable;)V" e))))
        (java-return (dex-invoke-virtual result "~StringBuilder;" "toString" "()~String;")))))
  (:method "parse" "(~URI;~String;)~List;" (uri encoding) (:public :static)
    (let ((result (java-new "~ArrayList;" "()V")))
      (let ((query (dex-invoke-virtual uri "~URI;" "getRawQuery" "()~String;")))
        (when (or (dex-if-eqz query) (dex-if-nez (dex-invoke-virtual query "~String;" "isEmpty" "()Z")))
          (java-return result))
        (let ((charset (if (dex-if-nez encoding) encoding (dex-const-string "ISO-8859-1"))))
          (dex-try
            (java-for-each (part "[~String;" (dex-invoke-virtual query "~String;" "split"
                                               "(~String;)[~String;" (dex-const-string "&")))
              (let ((eq (dex-invoke-virtual part "~String;" "indexOf" "(I)I" 61)))
                (let ((name (dex-invoke-static "~URLDecoder;" "decode" "(~String;~String;)~String;"
                              (if (dex-if-gez eq)
                                (dex-invoke-virtual part "~String;" "substring" "(II)~String;" 0 eq)
                                part) charset)))
                  (let ((value (if (dex-if-gez eq)
                                 (dex-invoke-static "~URLDecoder;" "decode" "(~String;~String;)~String;"
                                   (dex-invoke-virtual part "~String;" "substring" "(I)~String;"
                                     (dex-add-int eq 1)) charset)
                                 0)))
                    (dex-invoke-interface result "~List;" "add" "(~Object;)Z"
                      (java-new "~BasicNameValuePair;" "(~String;~String;)V" name value))))))
            (:catch ("Ljava/io/UnsupportedEncodingException;") e
              (dex-throw (java-new "~IllegalArgumentException;" "(~Throwable;)V" e))))
          (java-return result))))))
(java-class "~ClientConnectionManager;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getSchemeRegistry" "()~SchemeRegistry;" () (:public :abstract))
  (:method "closeIdleConnections" "(J~TimeUnit;)V" (idletime tunit) (:public :abstract))
  (:method "closeExpiredConnections" "()V" () (:public :abstract))
  (:method "shutdown" "()V" () (:public :abstract)))
(java-class "Lorg/apache/http/conn/ConnectTimeoutException;"
  (:super "Ljava/io/InterruptedIOException;" :access (:public) :source t)
  (:super-init "()V" ())
  (:super-init "(~String;)V" (message)))
(java-class "~EofSensorInputStream;"
  (:super "Ljava/io/FilterInputStream;" :access (:public) :source t)
  (:super-init "(~InputStream;)V" (in))
  (:method "releaseConnection" "()V" () (:public) (dex-invoke-virtual this :self "close" "()V"))
  (:method "abortConnection" "()V" () (:public) (dex-invoke-virtual this :self "close" "()V")))
(java-class "~ConnManagerParams;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "TIMEOUT" "~String;" (:public :static :final) (dex-const-string "http.conn-manager.timeout"))
  (:field "MAX_CONNECTIONS_PER_ROUTE" "~String;" (:public :static :final)
    (dex-const-string "http.conn-manager.max-per-route"))
  (:field "MAX_TOTAL_CONNECTIONS" "~String;" (:public :static :final)
    (dex-const-string "http.conn-manager.max-total"))
  (:const "DEFAULT_MAX_TOTAL_CONNECTIONS" 20)
  (:super-init "()V" () (:private :constructor))
  (:method "getTimeout" "(~HttpParams;)J" (params) (:public :static)
    (java-return (dex-invoke-interface params "~HttpParams;" "getLongParameter" "(~String;J)J"
                   (java-sget "TIMEOUT") (dex-int-to-long 0))))
  (:method "setTimeout" "(~HttpParams;J)V" (params timeout) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setLongParameter" "(~String;J)~HttpParams;"
      (java-sget "TIMEOUT") timeout))
  (:method "setMaxConnectionsPerRoute" "(~HttpParams;~ConnPerRoute;)V" (params conn-per-route)
      (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setParameter" "(~String;~Object;)~HttpParams;"
      (java-sget "MAX_CONNECTIONS_PER_ROUTE") conn-per-route))
  (:method "getMaxConnectionsPerRoute" "(~HttpParams;)~ConnPerRoute;" (params) (:public :static)
    :form
    (let ((c 0))
      (block method
        (java-return (if (java-instance c "~ConnPerRoute;"
                           (dex-invoke-interface params "~HttpParams;" "getParameter" "(~String;)~Object;"
                             (java-sget "MAX_CONNECTIONS_PER_ROUTE")))
                       c
                       (java-new "~ConnPerRouteBean;" "()V"))))))
  (:method "setMaxTotalConnections" "(~HttpParams;I)V" (params max-total-connections) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setIntParameter" "(~String;I)~HttpParams;"
      (java-sget "MAX_TOTAL_CONNECTIONS") max-total-connections))
  (:method "getMaxTotalConnections" "(~HttpParams;)I" (params) (:public :static)
    (java-return (dex-invoke-interface params "~HttpParams;" "getIntParameter" "(~String;I)I"
                   (java-sget "MAX_TOTAL_CONNECTIONS") (java-sget "DEFAULT_MAX_TOTAL_CONNECTIONS")))))
(java-class "~ConnPerRoute;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getMaxForRoute" "(~Object;)I" (route) (:public :abstract)))
(java-class "~ConnPerRouteBean;"
  (:super "~Object;" :interfaces ("~ConnPerRoute;") :access (:public :final) :source t)
  (:const "DEFAULT_MAX_CONNECTIONS_PER_ROUTE" 2)
  (:field "defaultMax" "I" (:private))
  (:method "<init>" "(I)V" (default-max) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-self "setDefaultMaxPerRoute" this default-max))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(I)V" (java-sget "DEFAULT_MAX_CONNECTIONS_PER_ROUTE")))
  (:get "getDefaultMax" "defaultMax")
  (:method "setDefaultMaxPerRoute" "(I)V" (max) (:public)
    (when (dex-if-lt max 1)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "The maximum must be greater than 0."))))
    (java-set-field "defaultMax" max))
  (:method "getMaxForRoute" "(~Object;)I" (route) (:public) (java-return (java-field "defaultMax"))))
(java-class "~HostNameResolver;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "resolve" "(~String;)~InetAddress;" (hostname) (:public :abstract)))
(java-class "~LayeredSocketFactory;"
  (:super "~Object;" :interfaces ("~SocketFactory;") :access (:public :abstract :interface) :source t)
  (:method "createSocket" "(~Socket;~String;IZ)~Socket;" (socket host port auto-close) (:public :abstract)))
(java-class "~PlainSocketFactory;"
  (:super "~Object;" :interfaces ("~SocketFactory;") :access (:public :final) :source t)
  (:field "DEFAULT_FACTORY" "~PlainSocketFactory;" (:private :static :final))
  (:super-init "()V" ())
  (:method "getSocketFactory" "()~PlainSocketFactory;" () (:public :static)
    (java-return (dex-sget-object :self "DEFAULT_FACTORY" :self)))
  (:method "createSocket" "()~Socket;" () (:public) (java-return (java-new "~Socket;" "()V")))
  (:method "connectSocket" "(~Socket;~String;I~InetAddress;I~HttpParams;)~Socket;"
      (sock host port local-address local-port params) (:public)
    (when (dex-if-eqz sock) (setq sock (java-self "createSocket" this)))
    (when (or (dex-if-nez local-address) (dex-if-gtz local-port))
      (dex-invoke-virtual sock "~Socket;" "bind" "(~SocketAddress;)V"
        (java-new "~InetSocketAddress;" "(~InetAddress;I)V" local-address
          (dex-invoke-static "~Math;" "max" "(II)I" local-port 0))))
    (dex-invoke-virtual sock "~Socket;" "connect" "(~SocketAddress;I)V"
      (java-new "~InetSocketAddress;" "(~String;I)V" host port)
      (if (dex-if-nez params)
        (dex-invoke-static "~HttpConnectionParams;" "getConnectionTimeout" "(~HttpParams;)I" params)
        0))
    (java-return sock))
  (:method "isSecure" "(~Socket;)Z" (sock) (:public) (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "DEFAULT_FACTORY" :self (java-new :self "()V"))))
(java-class "~Scheme;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "name" "~String;" (:private :final))
  (:field "socketFactory" "~SocketFactory;" (:private :final))
  (:field "defaultPort" "I" (:private :final))
  (:field "layered" "Z" (:private :final))
  (:method "<init>" "(~String;~SocketFactory;I)V" (name factory port) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz name)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Scheme name may not be null"))))
    (when (dex-if-eqz factory)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Socket factory may not be null"))))
    (when (or (dex-if-lez port) (dex-if-gt port 65535))
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (java-string "Port is invalid: " ("I" port)))))
    (java-set-field "name" (dex-invoke-virtual name "~String;" "toLowerCase" "(~Locale;)~String;"
                             (dex-sget-object "~Locale;" "ENGLISH" "~Locale;")))
    (java-set-field "socketFactory" factory)
    (java-set-field "defaultPort" port)
    (java-set-field "layered" (b2i (dex-if-nez (dex-instance-of factory "~LayeredSocketFactory;")))))
  (:get "getDefaultPort" "defaultPort")
  (:get "getSocketFactory" "socketFactory")
  (:get "getName" "name")
  (:get "isLayered" "layered")
  (:method "resolvePort" "(I)I" (port) (:public)
    (java-return (if (dex-if-lez port) (java-field "defaultPort") port)))
  (:method "toString" "()~String;" () (:public)
    (java-return (java-string ("~String;" (java-field "name")) ("C" 58) ("I" (java-field "defaultPort"))))))
(java-class "~SchemeRegistry;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "registeredSchemes" "~LinkedHashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "registeredSchemes" (java-new "~LinkedHashMap;" "()V")))
  (:method "getScheme" "(~String;)~Scheme;" (name) (:public :synchronized)
    (let ((s (java-self "get" this name)))
      (when (dex-if-eqz s)
        (dex-throw (java-new "~IllegalStateException;" "(~String;)V"
                     (java-string "Scheme '" ("~String;" name) "' not registered."))))
      (java-return s)))
  (:method "getScheme" "(~HttpHost;)~Scheme;" (host) (:public :synchronized)
    (java-return (dex-invoke-virtual this :self "getScheme" "(~String;)~Scheme;"
                   (dex-invoke-virtual host "~HttpHost;" "getSchemeName" "()~String;"))))
  (:method "get" "(~String;)~Scheme;" (name) (:public :synchronized)
    (java-return (dex-check-cast "~Scheme;"
                   (dex-invoke-virtual (java-field "registeredSchemes") "~LinkedHashMap;" "get"
                     "(~Object;)~Object;" name))))
  (:method "register" "(~Scheme;)~Scheme;" (sch) (:public :synchronized)
    (java-return (dex-check-cast "~Scheme;"
                   (dex-invoke-virtual (java-field "registeredSchemes") "~LinkedHashMap;" "put"
                     "(~Object;~Object;)~Object;" (dex-invoke-virtual sch "~Scheme;" "getName" "()~String;")
                     sch))))
  (:method "unregister" "(~String;)~Scheme;" (name) (:public :synchronized)
    (java-return (dex-check-cast "~Scheme;"
                   (dex-invoke-virtual (java-field "registeredSchemes") "~LinkedHashMap;" "remove"
                     "(~Object;)~Object;" name))))
  (:method "getSchemeNames" "()~List;" () (:public :synchronized)
    (java-return (java-new "~ArrayList;" "(~Collection;)V"
                   (dex-invoke-virtual (java-field "registeredSchemes") "~LinkedHashMap;" "keySet" "()~Set;")))))
(java-class "~SocketFactory;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "createSocket" "()~Socket;" () (:public :abstract))
  (:method "connectSocket" "(~Socket;~String;I~InetAddress;I~HttpParams;)~Socket;"
      (sock host port local-address local-port params) (:public :abstract))
  (:method "isSecure" "(~Socket;)Z" (sock) (:public :abstract)))
(java-class "~AbstractVerifier;"
  (:super "~Object;" :interfaces ("~X509HostnameVerifier;") :access (:public :abstract) :source t)
  (:super-init "()V" ())
  (:method "verify" "(~String;~SSLSocket;)V" (host ssl) (:public :final)
    (when (dex-if-eqz host)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(~String;)V"
                   (dex-const-string "host to verify is null"))))
    (let ((session (dex-invoke-virtual ssl "~SSLSocket;" "getSession" "()~SSLSession;")))
      (let ((certs (dex-invoke-interface session "~SSLSession;" "getPeerCertificates" "()[~Certificate;")))
        (dex-invoke-virtual this :self "verify" "(~String;~X509Certificate;)V" host
          (dex-check-cast "~X509Certificate;" (dex-aget-object certs 0))))))
  (:method "verify" "(~String;~SSLSession;)Z" (host session) (:public :final)
    (dex-try
      (progn
        (dex-invoke-virtual this :self "verify" "(~String;~X509Certificate;)V" host
          (dex-check-cast "~X509Certificate;"
            (dex-aget-object
              (dex-invoke-interface session "~SSLSession;" "getPeerCertificates" "()[~Certificate;") 0)))
        (java-return 1))
      (:catch ("~SSLException;") e (java-return 0))))
  (:method "verify" "(~String;~X509Certificate;)V" (host cert) (:public :final)
    :form
    (let ((s 0))
      (block method
        (let ((alts (java-new "~ArrayList;" "()V")))
          (dex-try
            (when (dex-if-nez (dex-invoke-virtual cert "~X509Certificate;" "getSubjectAlternativeNames"
                                "()~Collection;"))
              (java-for-each (alt "~Collection;"
                               (dex-invoke-virtual cert "~X509Certificate;" "getSubjectAlternativeNames"
                                 "()~Collection;") :as "~List;")
                (when (and
                        (dex-if-ge (dex-invoke-interface alt "~List;" "size" "()I") 2)
                        (java-instance s "~String;" (dex-invoke-interface alt "~List;" "get" "(I)~Object;" 1)))
                  (dex-invoke-virtual alts "~ArrayList;" "add" "(~Object;)Z" s))))
            (:catch ("Ljava/security/cert/CertificateParsingException;") e))
          (let ((cn 0))
            (java-for-each (part "[~String;" (dex-invoke-virtual
                                               (dex-invoke-virtual
                                                 (dex-invoke-virtual cert "~X509Certificate;"
                                                   "getSubjectX500Principal" "()~X500Principal;")
                                                 "~X500Principal;" "getName" "()~String;") "~String;" "split"
                                               "(~String;)[~String;" (dex-const-string ",")))
              (when (dex-if-nez (dex-invoke-virtual (dex-invoke-virtual part "~String;" "trim" "()~String;")
                                  "~String;" "startsWith" "(~String;)Z" (dex-const-string "CN=")))
                (setq cn (dex-invoke-virtual (dex-invoke-virtual part "~String;" "trim" "()~String;")
                           "~String;" "substring" "(I)~String;" 3))))
            (dex-invoke-virtual this :self "verify" "(~String;[~String;[~String;)V" host
              (if (dex-if-nez cn) (java-array "[~String;" cn) 0)
              (dex-check-cast "[~String;"
                (dex-invoke-virtual alts "~ArrayList;" "toArray" "([~Object;)[~Object;"
                  (dex-new-array "[~String;" 0)))))))))
  (:method "verify" "(~String;[~String;[~String;Z)V" (host cns subject-alts strict-with-sub-domains)
      (:public :final)
    (let ((names (java-new "~ArrayList;" "()V")))
      (when (and
              (and (dex-if-nez cns) (dex-if-gtz (dex-array-length cns)))
              (dex-if-nez (dex-aget-object cns 0)))
        (dex-invoke-virtual names "~ArrayList;" "add" "(~Object;)Z" (dex-aget-object cns 0)))
      (when (dex-if-nez subject-alts)
        (dex-invoke-static "Ljava/util/Collections;" "addAll" "(~Collection;[~Object;)Z" names subject-alts))
      (let ((h (dex-invoke-virtual (dex-invoke-virtual host "~String;" "trim" "()~String;") "~String;"
                 "toLowerCase" "(~Locale;)~String;" (dex-sget-object "~Locale;" "ENGLISH" "~Locale;"))))
        (java-for-each (name "~ArrayList;" names :as "~String;" :by dex-invoke-virtual)
          (let ((n (dex-invoke-virtual name "~String;" "toLowerCase" "(~Locale;)~String;"
                     (dex-sget-object "~Locale;" "ENGLISH" "~Locale;"))))
            (when (dex-if-nez (dex-invoke-virtual n "~String;" "equals" "(~Object;)Z" h)) (java-return))
            (when (and
                    (and
                      (dex-if-nez (dex-invoke-virtual n "~String;" "startsWith" "(~String;)Z"
                                    (dex-const-string "*.")))
                      (dex-if-nez (dex-invoke-virtual h "~String;" "endsWith" "(~String;)Z"
                                    (dex-invoke-virtual n "~String;" "substring" "(I)~String;" 1))))
                    (or
                      (not (dex-if-nez strict-with-sub-domains))
                      (dex-if-eq (dex-invoke-virtual h "~String;" "indexOf" "(I)I" 46)
                        (dex-add-int
                          (dex-sub-int (dex-invoke-virtual h "~String;" "length" "()I")
                            (dex-invoke-virtual n "~String;" "length" "()I")) 1))))
              (java-return))))
        (dex-throw (java-new "~SSLException;" "(~String;)V"
                     (java-string "hostname in certificate didn't match: <" ("~String;" host) "> != "
                       ("~Object;" names))))))))
(java-class "~AllowAllHostnameVerifier;"
  (:super "~AbstractVerifier;" :access (:public) :source t)
  (:super-init "()V" ())
  (:method "verify" "(~String;[~String;[~String;)V" (host cns subject-alts) (:public :final))
  (:method "toString" "()~String;" () (:public :final) (java-return (dex-const-string "ALLOW_ALL"))))
(java-class "~BrowserCompatHostnameVerifier;"
  (:super "~AbstractVerifier;" :access (:public) :source t)
  (:super-init "()V" ())
  (:method "verify" "(~String;[~String;[~String;)V" (host cns subject-alts) (:public :final)
    (dex-invoke-virtual this :self "verify" "(~String;[~String;[~String;Z)V" host cns subject-alts 0))
  (:method "toString" "()~String;" () (:public :final) (java-return (dex-const-string "BROWSER_COMPATIBLE"))))
(java-class "~SSLSocketFactory;"
  (:super "~Object;" :interfaces ("~LayeredSocketFactory;") :access (:public) :source t)
  (:field "TLS" "~String;" (:public :static :final) (dex-const-string "TLS"))
  (:field "SSL" "~String;" (:public :static :final) (dex-const-string "SSL"))
  (:field "SSLV2" "~String;" (:public :static :final) (dex-const-string "SSLv2"))
  (:fields "~X509HostnameVerifier;" (:public :static :final) "ALLOW_ALL_HOSTNAME_VERIFIER"
    "BROWSER_COMPATIBLE_HOSTNAME_VERIFIER" "STRICT_HOSTNAME_VERIFIER")
  (:field "DEFAULT_FACTORY" "~SSLSocketFactory;" (:private :static :final))
  (:field "socketfactory" "Ljavax/net/ssl/SSLSocketFactory;" (:private :final))
  (:field "hostnameVerifier" "~X509HostnameVerifier;" (:private))
  (:method "getSocketFactory" "()~SSLSocketFactory;" () (:public :static)
    (java-return (dex-sget-object :self "DEFAULT_FACTORY" :self)))
  (:method "<init>" "(~String;~KeyStore;~String;~KeyStore;~SecureRandom;~HostNameResolver;)V"
      (algorithm keystore keystore-password truststore random name-resolver) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "hostnameVerifier" (java-sget "BROWSER_COMPATIBLE_HOSTNAME_VERIFIER"))
    (let ((context (dex-invoke-static "~SSLContext;" "getInstance" "(~String;)~SSLContext;"
                     (if (dex-if-nez algorithm) algorithm (java-sget "TLS")))))
      (let ((keys 0))
        (when (dex-if-nez keystore)
          (let ((kmf (dex-invoke-static "~KeyManagerFactory;" "getInstance" "(~String;)~KeyManagerFactory;"
                       (dex-invoke-static "~KeyManagerFactory;" "getDefaultAlgorithm" "()~String;"))))
            (dex-invoke-virtual kmf "~KeyManagerFactory;" "init" "(~KeyStore;[C)V" keystore
              (if (dex-if-nez keystore-password)
                (dex-invoke-virtual keystore-password "~String;" "toCharArray" "()[C")
                0))
            (setq keys (dex-invoke-virtual kmf "~KeyManagerFactory;" "getKeyManagers" "()[~KeyManager;"))))
        (let ((trust 0))
          (when (dex-if-nez truststore)
            (let ((tmf (dex-invoke-static "~TrustManagerFactory;" "getInstance"
                         "(~String;)~TrustManagerFactory;"
                         (dex-invoke-static "~TrustManagerFactory;" "getDefaultAlgorithm" "()~String;"))))
              (dex-invoke-virtual tmf "~TrustManagerFactory;" "init" "(~KeyStore;)V" truststore)
              (setq trust (dex-invoke-virtual tmf "~TrustManagerFactory;" "getTrustManagers"
                            "()[~TrustManager;"))))
          (dex-invoke-virtual context "~SSLContext;" "init" "([~KeyManager;[~TrustManager;~SecureRandom;)V"
            keys trust random)
          (java-set-field "socketfactory"
            (dex-invoke-virtual context "~SSLContext;" "getSocketFactory" "()Ljavax/net/ssl/SSLSocketFactory;"))))))
  (:method "<init>" "(~KeyStore;~String;~KeyStore;)V" (keystore keystore-password truststore)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(~String;~KeyStore;~String;~KeyStore;~SecureRandom;~HostNameResolver;)V" (java-sget "TLS") keystore
      keystore-password truststore 0 0))
  (:method "<init>" "(~KeyStore;~String;)V" (keystore keystore-password) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(~String;~KeyStore;~String;~KeyStore;~SecureRandom;~HostNameResolver;)V" (java-sget "TLS") keystore
      keystore-password 0 0 0))
  (:method "<init>" "(~KeyStore;)V" (truststore) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(~String;~KeyStore;~String;~KeyStore;~SecureRandom;~HostNameResolver;)V" (java-sget "TLS") 0 0
      truststore 0 0))
  (:method "<init>" "(Ljavax/net/ssl/SSLSocketFactory;)V" (socketfactory) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "hostnameVerifier" (java-sget "BROWSER_COMPATIBLE_HOSTNAME_VERIFIER"))
    (java-set-field "socketfactory" socketfactory))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "hostnameVerifier" (java-sget "BROWSER_COMPATIBLE_HOSTNAME_VERIFIER"))
    (java-set-field "socketfactory"
      (dex-check-cast "Ljavax/net/ssl/SSLSocketFactory;"
        (dex-invoke-static "Ljavax/net/ssl/SSLSocketFactory;" "getDefault" "()Ljavax/net/SocketFactory;"))))
  (:delegate "createSocket" "()~Socket;" () "socketfactory")
  (:method "connectSocket" "(~Socket;~String;I~InetAddress;I~HttpParams;)~Socket;"
      (sock host port local-address local-port params) (:public)
    (let ((ssl (dex-check-cast "~SSLSocket;"
                 (if (dex-if-nez sock) sock (dex-invoke-virtual this :self "createSocket" "()~Socket;")))))
      (when (or (dex-if-nez local-address) (dex-if-gtz local-port))
        (dex-invoke-virtual ssl "~SSLSocket;" "bind" "(~SocketAddress;)V"
          (java-new "~InetSocketAddress;" "(~InetAddress;I)V" local-address
            (dex-invoke-static "~Math;" "max" "(II)I" local-port 0))))
      (dex-invoke-virtual ssl "~SSLSocket;" "connect" "(~SocketAddress;I)V"
        (java-new "~InetSocketAddress;" "(~String;I)V" host port)
        (if (dex-if-nez params)
          (dex-invoke-static "~HttpConnectionParams;" "getConnectionTimeout" "(~HttpParams;)I" params)
          0))
      (when (dex-if-nez params)
        (dex-invoke-virtual ssl "~SSLSocket;" "setSoTimeout" "(I)V"
          (dex-invoke-static "~HttpConnectionParams;" "getSoTimeout" "(~HttpParams;)I" params)))
      (dex-invoke-interface (java-field "hostnameVerifier") "~X509HostnameVerifier;" "verify"
        "(~String;~SSLSocket;)V" host ssl)
      (java-return ssl)))
  (:method "isSecure" "(~Socket;)Z" (sock) (:public)
    (when (dex-if-eqz sock)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Socket may not be null."))))
    (java-return (b2i (and
                        (dex-if-nez (dex-instance-of sock "~SSLSocket;"))
                        (not (dex-if-nez (dex-invoke-virtual sock "~Socket;" "isClosed" "()Z")))))))
  (:method "createSocket" "(~Socket;~String;IZ)~Socket;" (socket host port auto-close) (:public)
    (let ((ssl (dex-check-cast "~SSLSocket;"
                 (dex-invoke-virtual (java-field "socketfactory") "Ljavax/net/ssl/SSLSocketFactory;"
                   "createSocket" "(~Socket;~String;IZ)~Socket;" socket host port auto-close))))
      (dex-invoke-interface (java-field "hostnameVerifier") "~X509HostnameVerifier;" "verify"
        "(~String;~SSLSocket;)V" host ssl)
      (java-return ssl)))
  (:method "setHostnameVerifier" "(~X509HostnameVerifier;)V" (hostname-verifier) (:public)
    (when (dex-if-eqz hostname-verifier)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Hostname verifier may not be null"))))
    (java-set-field "hostnameVerifier" hostname-verifier))
  (:get "getHostnameVerifier" "hostnameVerifier")
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "ALLOW_ALL_HOSTNAME_VERIFIER" (java-new "~AllowAllHostnameVerifier;" "()V"))
    (java-sput "BROWSER_COMPATIBLE_HOSTNAME_VERIFIER" (java-new "~BrowserCompatHostnameVerifier;" "()V"))
    (java-sput "STRICT_HOSTNAME_VERIFIER" (java-new "~StrictHostnameVerifier;" "()V"))
    (dex-sput-object :self "DEFAULT_FACTORY" :self (java-new :self "()V"))))
(java-class "~StrictHostnameVerifier;"
  (:super "~AbstractVerifier;" :access (:public) :source t)
  (:super-init "()V" ())
  (:method "verify" "(~String;[~String;[~String;)V" (host cns subject-alts) (:public :final)
    (dex-invoke-virtual this :self "verify" "(~String;[~String;[~String;Z)V" host cns subject-alts 1))
  (:method "toString" "()~String;" () (:public :final) (java-return (dex-const-string "STRICT"))))
(java-class "~X509HostnameVerifier;"
  (:super "~Object;" :interfaces ("~HostnameVerifier;") :access (:public :abstract :interface) :source t)
  (:method "verify" "(~String;~SSLSocket;)V" (host ssl) (:public :abstract))
  (:method "verify" "(~String;~X509Certificate;)V" (host cert) (:public :abstract))
  (:method "verify" "(~String;[~String;[~String;)V" (host cns subject-alts) (:public :abstract)))
(java-class "~Cookie;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getName" "()~String;" () (:public :abstract))
  (:method "getValue" "()~String;" () (:public :abstract))
  (:method "getComment" "()~String;" () (:public :abstract))
  (:method "getCommentURL" "()~String;" () (:public :abstract))
  (:method "getExpiryDate" "()~Date;" () (:public :abstract))
  (:method "isPersistent" "()Z" () (:public :abstract))
  (:method "getDomain" "()~String;" () (:public :abstract))
  (:method "getPath" "()~String;" () (:public :abstract))
  (:method "getPorts" "()[I" () (:public :abstract))
  (:method "isSecure" "()Z" () (:public :abstract))
  (:method "getVersion" "()I" () (:public :abstract))
  (:method "isExpired" "(~Date;)Z" (date) (:public :abstract)))
(java-class "~CookieOrigin;"
  (:super "~Object;" :access (:public :final) :source t)
  (:fields "~String;" (:private :final) "host" "path")
  (:field "port" "I" (:private :final))
  (:field "secure" "Z" (:private :final))
  (:method "<init>" "(~String;I~String;Z)V" (host port path secure) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz host)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Host of origin may not be null"))))
    (when (dex-if-eqz path)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Path of origin may not be null"))))
    (when (dex-if-ltz port)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (java-string "Invalid port: " ("I" port)))))
    (java-set-field "host" (dex-invoke-virtual host "~String;" "toLowerCase" "(~Locale;)~String;"
                             (dex-sget-object "~Locale;" "ENGLISH" "~Locale;")))
    (java-set-field "port" port)
    (java-set-field "path" (if (dex-if-nez (dex-invoke-virtual
                                             (dex-invoke-virtual path "~String;" "trim" "()~String;")
                                             "~String;" "isEmpty" "()Z"))
                             (dex-const-string "/")
                             path))
    (java-set-field "secure" secure))
  (:get "getHost" "host")
  (:get "getPath" "path")
  (:get "getPort" "port")
  (:get "isSecure" "secure"))
(java-class "~CookieSpec;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getVersion" "()I" () (:public :abstract))
  (:method "parse" "(~Header;~CookieOrigin;)~List;" (header origin) (:public :abstract))
  (:method "validate" "(~Cookie;~CookieOrigin;)V" (cookie origin) (:public :abstract))
  (:method "match" "(~Cookie;~CookieOrigin;)Z" (cookie origin) (:public :abstract))
  (:method "formatCookies" "(~List;)~List;" (cookies) (:public :abstract))
  (:method "getVersionHeader" "()~Header;" () (:public :abstract)))
(java-class "~CookieSpecFactory;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "newInstance" "(~HttpParams;)~CookieSpec;" (params) (:public :abstract)))
(java-class "~CookieSpecRegistry;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "registeredSpecs" "~LinkedHashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "registeredSpecs" (java-new "~LinkedHashMap;" "()V")))
  (:method "register" "(~String;~CookieSpecFactory;)V" (name factory) (:public :synchronized)
    (when (dex-if-eqz name)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Name may not be null"))))
    (when (dex-if-eqz factory)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Cookie spec factory may not be null"))))
    (dex-check-cast "~CookieSpecFactory;"
      (dex-invoke-virtual (java-field "registeredSpecs") "~LinkedHashMap;" "put" "(~Object;~Object;)~Object;"
        (dex-invoke-virtual name "~String;" "toLowerCase" "(~Locale;)~String;"
          (dex-sget-object "~Locale;" "ENGLISH" "~Locale;")) factory)))
  (:method "unregister" "(~String;)V" (id) (:public :synchronized)
    (dex-check-cast "~CookieSpecFactory;"
      (dex-invoke-virtual (java-field "registeredSpecs") "~LinkedHashMap;" "remove" "(~Object;)~Object;"
        (dex-invoke-virtual id "~String;" "toLowerCase" "(~Locale;)~String;"
          (dex-sget-object "~Locale;" "ENGLISH" "~Locale;")))))
  (:method "getCookieSpec" "(~String;~HttpParams;)~CookieSpec;" (name params) (:public :synchronized)
    (let ((factory (dex-check-cast "~CookieSpecFactory;"
                     (dex-invoke-virtual (java-field "registeredSpecs") "~LinkedHashMap;" "get"
                       "(~Object;)~Object;" (dex-invoke-virtual name "~String;" "toLowerCase"
                                              "(~Locale;)~String;" (dex-sget-object "~Locale;" "ENGLISH"
                                                                     "~Locale;"))))))
      (when (dex-if-eqz factory)
        (dex-throw (java-new "~IllegalStateException;" "(~String;)V"
                     (java-string "Unsupported cookie spec: " ("~String;" name)))))
      (java-return (dex-invoke-interface factory "~CookieSpecFactory;" "newInstance"
                     "(~HttpParams;)~CookieSpec;" params))))
  (:method "getCookieSpec" "(~String;)~CookieSpec;" (name) (:public :synchronized)
    (java-return (dex-invoke-virtual this :self "getCookieSpec" "(~String;~HttpParams;)~CookieSpec;" name 0)))
  (:method "getSpecNames" "()~List;" () (:public :synchronized)
    (java-return (java-new "~ArrayList;" "(~Collection;)V"
                   (dex-invoke-virtual (java-field "registeredSpecs") "~LinkedHashMap;" "keySet" "()~Set;")))))
(java-class "~MalformedCookieException;"
  (:super "~ProtocolException;" :access (:public) :source t)
  (:super-init "()V" ())
  (:super-init "(~String;)V" (message))
  (:super-init "(~String;~Throwable;)V" (message cause)))
(java-class "~SetCookie;"
  (:super "~Object;" :interfaces ("~Cookie;") :access (:public :abstract :interface) :source t)
  (:method "setValue" "(~String;)V" (value) (:public :abstract))
  (:method "setComment" "(~String;)V" (comment) (:public :abstract))
  (:method "setExpiryDate" "(~Date;)V" (expiry-date) (:public :abstract))
  (:method "setDomain" "(~String;)V" (domain) (:public :abstract))
  (:method "setPath" "(~String;)V" (path) (:public :abstract))
  (:method "setSecure" "(Z)V" (secure) (:public :abstract))
  (:method "setVersion" "(I)V" (version) (:public :abstract)))
(java-class "~AbstractHttpEntity;"
  (:super "~Object;" :interfaces ("~HttpEntity;") :access (:public :abstract) :source t)
  (:fields "~Header;" (:protected) "contentType" "contentEncoding")
  (:field "chunked" "Z" (:protected))
  (:super-init "()V" () (:protected :constructor))
  (:get "getContentType" "contentType")
  (:get "getContentEncoding" "contentEncoding")
  (:get "isChunked" "chunked")
  (:set "setContentType" "contentType" content-type)
  (:method "setContentType" "(~String;)V" (ct-string) (:public)
    (java-set-field "contentType"
      (if (dex-if-nez ct-string)
        (java-new "~BasicHeader;" "(~String;~String;)V" (dex-const-string "Content-Type") ct-string)
        0)))
  (:set "setContentEncoding" "contentEncoding" content-encoding)
  (:method "setContentEncoding" "(~String;)V" (ce-string) (:public)
    (java-set-field "contentEncoding"
      (if (dex-if-nez ce-string)
        (java-new "~BasicHeader;" "(~String;~String;)V" (dex-const-string "Content-Encoding") ce-string)
        0)))
  (:set "setChunked" "chunked" b)
  (:method "consumeContent" "()V" () (:public)
    (when (dex-if-nez (dex-invoke-virtual this :self "isStreaming" "()Z"))
      (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(~String;)V"
                   (dex-const-string "streaming entity does not implement consumeContent()"))))))
(java-class "~BasicHttpEntity;"
  (:super "~AbstractHttpEntity;" :access (:public) :source t)
  (:field "content" "~InputStream;" (:private))
  (:field "contentObtained" "Z" (:private))
  (:field "length" "J" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~AbstractHttpEntity;" "<init>" "()V")
    (java-set-field "length" (dex-int-to-long -1)))
  (:get "getContentLength" "length")
  (:method "getContent" "()~InputStream;" () (:public)
    (when (dex-if-eqz (java-field "content"))
      (dex-throw (java-new "~IllegalStateException;" "(~String;)V"
                   (dex-const-string "Content has not been provided"))))
    (when (dex-if-nez (java-field "contentObtained"))
      (dex-throw (java-new "~IllegalStateException;" "(~String;)V"
                   (dex-const-string "Content has been consumed"))))
    (java-set-field "contentObtained" 1)
    (java-return (java-field "content")))
  (:method "isRepeatable" "()Z" () (:public) (java-return 0))
  (:set "setContentLength" "length" len)
  (:method "setContent" "(~InputStream;)V" (instream) (:public)
    (java-set-field "content" instream)
    (java-set-field "contentObtained" 0))
  (:method "writeTo" "(~OutputStream;)V" (outstream) (:public)
    (dex-try-with ((in (java-self "getContent" this)))
      (dex-invoke-virtual in "~InputStream;" "transferTo" "(~OutputStream;)J" outstream)))
  (:method "isStreaming" "()Z" () (:public)
    (java-return (b2i (and
                        (not (dex-if-nez (java-field "contentObtained")))
                        (dex-if-nez (java-field "content"))))))
  (:method "consumeContent" "()V" () (:public)
    (when (dex-if-nez (java-field "content"))
      (dex-invoke-virtual (java-field "content") "~InputStream;" "close" "()V"))))
(java-class "~ByteArrayEntity;"
  (:super "~AbstractHttpEntity;" :interfaces ("~Cloneable;") :access (:public) :source t)
  (:field "content" "[B" (:protected :final))
  (:method "<init>" "([B)V" (b) (:public :constructor)
    (dex-invoke-direct this "~AbstractHttpEntity;" "<init>" "()V")
    (when (dex-if-eqz b)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Source byte array may not be null"))))
    (java-set-field "content" b))
  (:method "isRepeatable" "()Z" () (:public) (java-return 1))
  (:method "getContentLength" "()J" () (:public)
    (java-return (dex-int-to-long (dex-array-length (java-field "content")))))
  (:method "getContent" "()~InputStream;" () (:public)
    (java-return (java-new "Ljava/io/ByteArrayInputStream;" "([B)V" (java-field "content"))))
  (:method "writeTo" "(~OutputStream;)V" (outstream) (:public)
    (dex-invoke-virtual outstream "~OutputStream;" "write" "([B)V" (java-field "content")))
  (:method "isStreaming" "()Z" () (:public) (java-return 0))
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~AbstractHttpEntity;" "clone" "()~Object;"))))
(java-class "~HttpEntityWrapper;"
  (:super "~Object;" :interfaces ("~HttpEntity;") :access (:public) :source t)
  (:field "wrappedEntity" "~HttpEntity;" (:protected))
  (:method "<init>" "(~HttpEntity;)V" (wrapped) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz wrapped)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "wrapped entity must not be null"))))
    (java-set-field "wrappedEntity" wrapped))
  (:delegate-i "isRepeatable" "()Z" () "wrappedEntity")
  (:delegate-i "isChunked" "()Z" () "wrappedEntity")
  (:delegate-i "getContentLength" "()J" () "wrappedEntity")
  (:delegate-i "getContentType" "()~Header;" () "wrappedEntity")
  (:delegate-i "getContentEncoding" "()~Header;" () "wrappedEntity")
  (:delegate-i "getContent" "()~InputStream;" () "wrappedEntity")
  (:delegate-i "writeTo" "(~OutputStream;)V" (outstream) "wrappedEntity")
  (:delegate-i "isStreaming" "()Z" () "wrappedEntity")
  (:delegate-i "consumeContent" "()V" () "wrappedEntity")
  (:method "finalize" "()V" () (:protected) (dex-invoke-super this "~Object;" "finalize" "()V")))
(java-class "~InputStreamEntity;"
  (:super "~AbstractHttpEntity;" :access (:public) :source t)
  (:field "content" "~InputStream;" (:private :final))
  (:field "length" "J" (:private :final))
  (:field "consumed" "Z" (:private))
  (:method "<init>" "(~InputStream;J)V" (instream length) (:public :constructor)
    (dex-invoke-direct this "~AbstractHttpEntity;" "<init>" "()V")
    (when (dex-if-eqz instream)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Source input stream may not be null"))))
    (java-set-field "content" instream)
    (java-set-field "length" length))
  (:method "isRepeatable" "()Z" () (:public) (java-return 0))
  (:get "getContentLength" "length")
  (:get "getContent" "content")
  (:method "writeTo" "(~OutputStream;)V" (outstream) (:public)
    (let ((buffer (dex-new-array "[B" 4096)))
      (let ((remaining (java-field "length")))
        (let ((n 0))
          (java-loop ((and
                        (or
                          (dex-if-ltz (dex-cmp-long (java-field "length") (dex-int-to-long 0)))
                          (dex-if-gtz (dex-cmp-long remaining (dex-int-to-long 0))))
                        (dex-if-ne
                          (setq n (dex-invoke-virtual (java-field "content") "~InputStream;" "read" "([BII)I"
                                    buffer 0 (if (dex-if-ltz (dex-cmp-long (java-field "length")
                                                               (dex-int-to-long 0)))
                                               (dex-array-length buffer)
                                               (dex-long-to-int (dex-invoke-static "~Math;" "min" "(JJ)J"
                                                                  (dex-int-to-long (dex-array-length buffer))
                                                                  remaining))))) -1)))
            (dex-invoke-virtual outstream "~OutputStream;" "write" "([BII)V" buffer 0 n)
            (setq remaining (dex-sub-long remaining (dex-int-to-long n))))
          (java-set-field "consumed" 1)))))
  (:method "isStreaming" "()Z" () (:public) (java-return (b2i (not (dex-if-nez (java-field "consumed"))))))
  (:method "consumeContent" "()V" () (:public)
    (java-set-field "consumed" 1)
    (dex-invoke-virtual (java-field "content") "~InputStream;" "close" "()V")))
(java-class "~StringEntity;"
  (:super "~AbstractHttpEntity;" :interfaces ("~Cloneable;") :access (:public) :source t)
  (:field "content" "[B" (:protected :final))
  (:method "<init>" "(~String;~String;)V" (s charset) (:public :constructor)
    (dex-invoke-direct this "~AbstractHttpEntity;" "<init>" "()V")
    (when (dex-if-eqz s)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Source string may not be null"))))
    (when (dex-if-eqz charset) (setq charset (dex-const-string "ISO-8859-1")))
    (java-set-field "content" (dex-invoke-virtual s "~String;" "getBytes" "(~String;)[B" charset))
    (dex-invoke-virtual this :self "setContentType" "(~String;)V"
      (java-string "text/plain; charset=" ("~String;" charset))))
  (:method "<init>" "(~String;)V" (s) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~String;~String;)V" s 0))
  (:method "isRepeatable" "()Z" () (:public) (java-return 1))
  (:method "getContentLength" "()J" () (:public)
    (java-return (dex-int-to-long (dex-array-length (java-field "content")))))
  (:method "getContent" "()~InputStream;" () (:public)
    (java-return (java-new "Ljava/io/ByteArrayInputStream;" "([B)V" (java-field "content"))))
  (:method "writeTo" "(~OutputStream;)V" (outstream) (:public)
    (dex-invoke-virtual outstream "~OutputStream;" "write" "([B)V" (java-field "content")))
  (:method "isStreaming" "()Z" () (:public) (java-return 0))
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~AbstractHttpEntity;" "clone" "()~Object;"))))
(java-class "~AbstractHttpClient;"
  (:super "~Object;" :interfaces ("~HttpClient;") :access (:public :abstract) :source t)
  (:field "defaultParams" "~HttpParams;" (:private))
  (:field "connManager" "~ClientConnectionManager;" (:private))
  (:fields "~ArrayList;" (:private :final) "requestInterceptors" "responseInterceptors")
  (:field "retryHandler" "~HttpRequestRetryHandler;" (:private))
  (:field "redirectHandler" "~RedirectHandler;" (:private))
  (:field "credsProvider" "~CredentialsProvider;" (:private))
  (:field "cookieStore" "~CookieStore;" (:private))
  (:field "supportedCookieSpecs" "~CookieSpecRegistry;" (:private))
  (:method "<init>" "(~ClientConnectionManager;~HttpParams;)V" (conman params) (:protected :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "requestInterceptors" (java-new "~ArrayList;" "()V"))
    (java-set-field "responseInterceptors" (java-new "~ArrayList;" "()V"))
    (java-set-field "defaultParams" params)
    (java-set-field "connManager" conman))
  (:method "createHttpParams" "()~HttpParams;" () (:protected :abstract))
  (:method "createClientConnectionManager" "()~ClientConnectionManager;" () (:protected :abstract))
  (:method "getParams" "()~HttpParams;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "defaultParams"))
      (java-set-field "defaultParams" (java-self "createHttpParams" this)))
    (java-return (java-field "defaultParams")))
  (:set "setParams" "defaultParams" params (:public :synchronized))
  (:method "getConnectionManager" "()~ClientConnectionManager;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "connManager"))
      (java-set-field "connManager" (java-self "createClientConnectionManager" this)))
    (java-return (java-field "connManager")))
  (:method "getCookieSpecs" "()~CookieSpecRegistry;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "supportedCookieSpecs"))
      (progn
        (java-set-field "supportedCookieSpecs" (java-new "~CookieSpecRegistry;" "()V"))
        (dex-invoke-virtual (java-field "supportedCookieSpecs") "~CookieSpecRegistry;" "register"
          "(~String;~CookieSpecFactory;)V" (dex-const-string "compatibility")
          (dex-invoke-custom "~CookieSpecFactory;" "newInstance" "(~HttpParams;)~CookieSpec;"
            (:invoke-static :self "lambda$getCookieSpecs$0" "(~HttpParams;)~CookieSpec;")))
        (dex-invoke-virtual (java-field "supportedCookieSpecs") "~CookieSpecRegistry;" "register"
          "(~String;~CookieSpecFactory;)V" (dex-const-string "best-match")
          (dex-invoke-custom "~CookieSpecFactory;" "newInstance" "(~HttpParams;)~CookieSpec;"
            (:invoke-static :self "lambda$getCookieSpecs$1" "(~HttpParams;)~CookieSpec;")))))
    (java-return (java-field "supportedCookieSpecs")))
  (:set "setCookieSpecs" "supportedCookieSpecs" cookie-spec-registry (:public :synchronized))
  (:method "getCookieStore" "()~CookieStore;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "cookieStore"))
      (java-set-field "cookieStore" (java-new "~BasicCookieStore;" "()V")))
    (java-return (java-field "cookieStore")))
  (:set "setCookieStore" "cookieStore" cookie-store (:public :synchronized))
  (:method "getCredentialsProvider" "()~CredentialsProvider;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "credsProvider"))
      (java-set-field "credsProvider" (java-new "~BasicCredentialsProvider;" "()V")))
    (java-return (java-field "credsProvider")))
  (:set "setCredentialsProvider" "credsProvider" creds-provider (:public :synchronized))
  (:method "getHttpRequestRetryHandler" "()~HttpRequestRetryHandler;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "retryHandler"))
      (java-set-field "retryHandler" (java-new "~DefaultHttpRequestRetryHandler;" "()V")))
    (java-return (java-field "retryHandler")))
  (:set "setHttpRequestRetryHandler" "retryHandler" retry-handler (:public :synchronized))
  (:method "getRedirectHandler" "()~RedirectHandler;" () (:public :final :synchronized)
    (when (dex-if-eqz (java-field "redirectHandler"))
      (java-set-field "redirectHandler" (java-new "~DefaultRedirectHandler;" "()V")))
    (java-return (java-field "redirectHandler")))
  (:set "setRedirectHandler" "redirectHandler" redirect-handler (:public :synchronized))
  (:method "addRequestInterceptor" "(~HttpRequestInterceptor;)V" (itcp) (:public :synchronized)
    (when (dex-if-nez itcp)
      (dex-invoke-virtual (java-field "requestInterceptors") "~ArrayList;" "add" "(~Object;)Z" itcp)))
  (:method "addRequestInterceptor" "(~HttpRequestInterceptor;I)V" (itcp index) (:public :synchronized)
    (when (dex-if-nez itcp)
      (dex-invoke-virtual (java-field "requestInterceptors") "~ArrayList;" "add" "(I~Object;)V" index itcp)))
  (:method "addResponseInterceptor" "(~HttpResponseInterceptor;)V" (itcp) (:public :synchronized)
    (when (dex-if-nez itcp)
      (dex-invoke-virtual (java-field "responseInterceptors") "~ArrayList;" "add" "(~Object;)Z" itcp)))
  (:method "addResponseInterceptor" "(~HttpResponseInterceptor;I)V" (itcp index) (:public :synchronized)
    (when (dex-if-nez itcp)
      (dex-invoke-virtual (java-field "responseInterceptors") "~ArrayList;" "add" "(I~Object;)V" index itcp)))
  (:method "clearRequestInterceptors" "()V" () (:public :synchronized)
    (dex-invoke-virtual (java-field "requestInterceptors") "~ArrayList;" "clear" "()V"))
  (:method "clearResponseInterceptors" "()V" () (:public :synchronized)
    (dex-invoke-virtual (java-field "responseInterceptors") "~ArrayList;" "clear" "()V"))
  (:method "getRequestInterceptorCount" "()I" () (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "requestInterceptors") "~ArrayList;" "size" "()I")))
  (:method "getResponseInterceptorCount" "()I" () (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "responseInterceptors") "~ArrayList;" "size" "()I")))
  (:method "execute" "(~HttpUriRequest;)~HttpResponse;" (request) (:public :final)
    (java-return (dex-invoke-virtual this :self "execute" "(~HttpUriRequest;~HttpContext;)~HttpResponse;"
                   request 0)))
  (:method "execute" "(~HttpHost;~HttpRequest;)~HttpResponse;" (target request) (:public :final)
    (java-return (dex-invoke-virtual this :self "execute"
                   "(~HttpHost;~HttpRequest;~HttpContext;)~HttpResponse;" target request 0)))
  (:method "execute" "(~HttpHost;~HttpRequest;~HttpContext;)~HttpResponse;" (target request context)
      (:public :final)
    :form
    (let ((r 0) (b 0))
      (block method
        (when (java-instance r "~HttpUriRequest;" request)
          (progn
            (when (and
                    (and
                      (and
                        (dex-if-nez target)
                        (dex-if-nez (dex-invoke-interface r "~HttpUriRequest;" "getURI" "()~URI;")))
                      (not (dex-if-nez (dex-invoke-virtual
                                         (dex-invoke-interface r "~HttpUriRequest;" "getURI" "()~URI;")
                                         "~URI;" "isAbsolute" "()Z"))))
                    (java-instance b "~HttpRequestBase;" r))
              (dex-invoke-virtual b "~HttpRequestBase;" "setURI" "(~URI;)V"
                (dex-invoke-virtual
                  (dex-invoke-static "~URI;" "create" "(~String;)~URI;"
                    (dex-invoke-virtual target "~HttpHost;" "toURI" "()~String;")) "~URI;" "resolve"
                  "(~URI;)~URI;" (dex-invoke-interface r "~HttpUriRequest;" "getURI" "()~URI;"))))
            (java-return (dex-invoke-virtual this :self "execute"
                           "(~HttpUriRequest;~HttpContext;)~HttpResponse;" r context))))
        (dex-throw (java-new "~ClientProtocolException;" "(~String;)V"
                     (dex-const-string "Only requests with a URI are supported"))))))
  (:method "execute" "(~HttpUriRequest;~ResponseHandler;)~Object;" (request response-handler) (:public)
    (java-return (dex-invoke-virtual this :self "execute"
                   "(~HttpUriRequest;~ResponseHandler;~HttpContext;)~Object;" request response-handler 0)))
  (:method "execute" "(~HttpUriRequest;~ResponseHandler;~HttpContext;)~Object;"
      (request response-handler context) (:public)
    (let ((response (dex-invoke-virtual this :self "execute" "(~HttpUriRequest;~HttpContext;)~HttpResponse;"
                      request context)))
      (dex-try
        (java-return (dex-invoke-interface response-handler "~ResponseHandler;" "handleResponse"
                       "(~HttpResponse;)~Object;" response))
        (:finally
          (let ((entity (dex-invoke-interface response "~HttpResponse;" "getEntity" "()~HttpEntity;")))
            (when (dex-if-nez entity) (dex-invoke-interface entity "~HttpEntity;" "consumeContent" "()V")))))))
  (:method "execute" "(~HttpUriRequest;~HttpContext;)~HttpResponse;" (request context) (:public :final)
    (when (dex-if-eqz request)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Request must not be null."))))
    (let ((ctx (if (dex-if-nez context) context (java-new "~BasicHttpContext;" "()V"))))
      (dex-invoke-interface ctx "~HttpContext;" "setAttribute" "(~String;~Object;)V"
        (dex-const-string "http.request") request)
      (dex-invoke-interface ctx "~HttpContext;" "setAttribute" "(~String;~Object;)V"
        (dex-const-string "http.cookie-store") (java-self "getCookieStore" this))
      (dex-invoke-interface ctx "~HttpContext;" "setAttribute" "(~String;~Object;)V"
        (dex-const-string "http.auth.credentials-provider") (java-self "getCredentialsProvider" this))
      (let ((request-itcps 0))
        (let ((response-itcps 0))
          (let ((%monitor-1 this))
            (dex-monitor-enter %monitor-1)
            (unwind-protect
              (progn
                (setq request-itcps (java-new "~ArrayList;" "(~Collection;)V"
                                      (java-field "requestInterceptors")))
                (setq response-itcps (java-new "~ArrayList;" "(~Collection;)V"
                                       (java-field "responseInterceptors"))))
              (dex-monitor-exit %monitor-1)))
          (dex-try
            (java-for-each (i "~List;" request-itcps :as "~HttpRequestInterceptor;")
              (dex-invoke-interface i "~HttpRequestInterceptor;" "process" "(~HttpRequest;~HttpContext;)V"
                request ctx))
            (:catch ("~HttpException;") e
              (dex-throw (java-new "~ClientProtocolException;" "(~Throwable;)V" e))))
          (let* ((attempt 1))
            (block break-5
              (loop
                (block continue-6
                  (progn
                    (when (dex-if-nez (dex-invoke-interface request "~HttpUriRequest;" "isAborted" "()Z"))
                      (dex-throw (java-new "~IOException;" "(~String;)V"
                                   (dex-const-string "Request already aborted"))))
                    (dex-try
                      (let ((response (java-self "send" this request ctx)))
                        (dex-invoke-interface ctx "~HttpContext;" "setAttribute" "(~String;~Object;)V"
                          (dex-const-string "http.response") response)
                        (dex-try
                          (java-for-each (i-2 "~List;" response-itcps :as "~HttpResponseInterceptor;")
                            (dex-invoke-interface i-2 "~HttpResponseInterceptor;" "process"
                              "(~HttpResponse;~HttpContext;)V" response ctx))
                          (:catch ("~HttpException;") e-2
                            (dex-throw (java-new "~ClientProtocolException;" "(~Throwable;)V" e-2))))
                        (java-return response))
                      (:catch ("~IOException;") e-3
                        (when (or
                                (dex-if-nez (dex-invoke-interface request "~HttpUriRequest;" "isAborted" "()Z"))
                                (not (dex-if-nez (dex-invoke-interface
                                                   (java-self "getHttpRequestRetryHandler" this)
                                                   "~HttpRequestRetryHandler;" "retryRequest"
                                                   "(~IOException;I~HttpContext;)Z" e-3 attempt ctx))))
                          (dex-throw e-3))))))
                (setq attempt (dex-add-int attempt 1)))))))))
  (:method "send" "(~HttpUriRequest;~HttpContext;)~HttpResponse;" (request ctx) (:private)
    :form
    (let ((https 0) (f 0) (enclosing 0))
      (block method
        (let ((uri (dex-invoke-interface request "~HttpUriRequest;" "getURI" "()~URI;")))
          (when (or (dex-if-eqz uri) (not (dex-if-nez (dex-invoke-virtual uri "~URI;" "isAbsolute" "()Z"))))
            (dex-throw (java-new "~ClientProtocolException;" "(~String;)V"
                         (java-string "URI does not specify a valid host name: " ("~Object;" uri)))))
          (let ((params (dex-invoke-interface request "~HttpUriRequest;" "getParams" "()~HttpParams;")))
            (let ((client (java-self "getParams" this)))
              (let ((connection (dex-check-cast "~HttpURLConnection;"
                                  (dex-invoke-virtual (dex-invoke-virtual uri "~URI;" "toURL" "()~URL;")
                                    "~URL;" "openConnection" "()Ljava/net/URLConnection;"))))
                (dex-invoke-virtual connection "~HttpURLConnection;" "setRequestMethod" "(~String;)V"
                  (dex-invoke-interface request "~HttpUriRequest;" "getMethod" "()~String;"))
                (let ((connect (dex-invoke-static "~HttpConnectionParams;" "getConnectionTimeout"
                                 "(~HttpParams;)I" params)))
                  (let ((read (dex-invoke-static "~HttpConnectionParams;" "getSoTimeout" "(~HttpParams;)I"
                                params)))
                    (dex-invoke-virtual connection "~HttpURLConnection;" "setConnectTimeout" "(I)V"
                      (if (dex-if-gtz connect)
                        connect
                        (dex-invoke-static "~HttpConnectionParams;" "getConnectionTimeout" "(~HttpParams;)I"
                          client)))
                    (dex-invoke-virtual connection "~HttpURLConnection;" "setReadTimeout" "(I)V"
                      (if (dex-if-gtz read)
                        read
                        (dex-invoke-static "~HttpConnectionParams;" "getSoTimeout" "(~HttpParams;)I" client)))
                    (dex-invoke-virtual connection "~HttpURLConnection;" "setInstanceFollowRedirects" "(Z)V"
                      (dex-invoke-interface params "~HttpParams;" "getBooleanParameter" "(~String;Z)Z"
                        (dex-const-string "http.protocol.handle-redirects")
                        (dex-invoke-interface client "~HttpParams;" "getBooleanParameter" "(~String;Z)Z"
                          (dex-const-string "http.protocol.handle-redirects") 1)))
                    (dex-invoke-virtual connection "~HttpURLConnection;" "setUseCaches" "(Z)V" 0)
                    (when (java-instance https "~HttpsURLConnection;" connection)
                      (let ((schemes (if (dex-if-nez (java-self "getConnectionManager" this))
                                       (dex-invoke-interface (java-self "getConnectionManager" this)
                                         "~ClientConnectionManager;" "getSchemeRegistry" "()~SchemeRegistry;")
                                       0)))
                        (let ((scheme (if (dex-if-nez schemes)
                                        (dex-invoke-virtual schemes "~SchemeRegistry;" "get"
                                          "(~String;)~Scheme;" (dex-const-string "https"))
                                        0)))
                          (when (and
                                  (and
                                    (dex-if-nez scheme)
                                    (java-instance f "~SSLSocketFactory;"
                                      (dex-invoke-virtual scheme "~Scheme;" "getSocketFactory"
                                        "()~SocketFactory;")))
                                  (dex-if-eq
                                    (dex-invoke-virtual f "~SSLSocketFactory;" "getHostnameVerifier"
                                      "()~X509HostnameVerifier;")
                                    (dex-sget-object "~SSLSocketFactory;" "ALLOW_ALL_HOSTNAME_VERIFIER"
                                      "~X509HostnameVerifier;")))
                            (dex-invoke-virtual https "~HttpsURLConnection;" "setHostnameVerifier"
                              "(~HostnameVerifier;)V"
                              (dex-invoke-custom "~HostnameVerifier;" "verify" "(~String;~SSLSession;)Z"
                                (:invoke-static :self "lambda$send$2" "(~String;~SSLSession;)Z")))))))
                    (let ((agent (dex-invoke-static "~HttpProtocolParams;" "getUserAgent"
                                   "(~HttpParams;)~String;" params)))
                      (when (dex-if-eqz agent)
                        (setq agent (dex-invoke-static "~HttpProtocolParams;" "getUserAgent"
                                      "(~HttpParams;)~String;" client)))
                      (when (dex-if-nez agent)
                        (dex-invoke-virtual connection "~HttpURLConnection;" "setRequestProperty"
                          "(~String;~String;)V" (dex-const-string "User-Agent") agent))
                      (java-for-each (h "[~Header;" (dex-invoke-interface request "~HttpUriRequest;"
                                                      "getAllHeaders" "()[~Header;"))
                        (dex-invoke-virtual connection "~HttpURLConnection;" "addRequestProperty"
                          "(~String;~String;)V" (dex-invoke-interface h "~Header;" "getName" "()~String;")
                          (dex-invoke-interface h "~Header;" "getValue" "()~String;")))
                      (let ((origin (java-new "~CookieOrigin;" "(~String;I~String;Z)V"
                                      (if (dex-if-nez (dex-invoke-virtual uri "~URI;" "getHost" "()~String;"))
                                        (dex-invoke-virtual uri "~URI;" "getHost" "()~String;")
                                        (dex-const-string ""))
                                      (dex-invoke-static "~Math;" "max" "(II)I"
                                        (dex-invoke-virtual uri "~URI;" "getPort" "()I") 0)
                                      (if (and
                                            (dex-if-nez (dex-invoke-virtual uri "~URI;" "getPath" "()~String;"))
                                            (not (dex-if-nez (dex-invoke-virtual
                                                               (dex-invoke-virtual uri "~URI;" "getPath"
                                                                 "()~String;") "~String;" "isEmpty" "()Z"))))
                                        (dex-invoke-virtual uri "~URI;" "getPath" "()~String;")
                                        (dex-const-string "/"))
                                      (dex-invoke-virtual (dex-const-string "https") "~String;"
                                        "equalsIgnoreCase" "(~String;)Z"
                                        (dex-invoke-virtual uri "~URI;" "getScheme" "()~String;")))))
                        (let ((spec (java-new "~BrowserCompatSpec;" "()V")))
                          (when (not (dex-if-nez (dex-invoke-interface request "~HttpUriRequest;"
                                                   "containsHeader" "(~String;)Z" (dex-const-string "Cookie"))))
                            (let ((matched (java-new "~ArrayList;" "()V")))
                              (let ((now (java-new "~Date;" "()V")))
                                (java-for-each (c "~List;"
                                                 (dex-invoke-interface (java-self "getCookieStore" this)
                                                   "~CookieStore;" "getCookies" "()~List;") :as "~Cookie;")
                                  (when (and
                                          (not (dex-if-nez (dex-invoke-interface c "~Cookie;" "isExpired"
                                                             "(~Date;)Z" now)))
                                          (dex-if-nez (dex-invoke-interface spec "~CookieSpec;" "match"
                                                        "(~Cookie;~CookieOrigin;)Z" c origin)))
                                    (dex-invoke-virtual matched "~ArrayList;" "add" "(~Object;)Z" c)))
                                (when (not (dex-if-nez (dex-invoke-virtual matched "~ArrayList;" "isEmpty"
                                                         "()Z")))
                                  (java-for-each (h-2 "~List;"
                                                   (dex-invoke-interface spec "~CookieSpec;" "formatCookies"
                                                     "(~List;)~List;" matched) :as "~Header;")
                                    (dex-invoke-virtual connection "~HttpURLConnection;" "addRequestProperty"
                                      "(~String;~String;)V"
                                      (dex-invoke-interface h-2 "~Header;" "getName" "()~String;")
                                      (dex-invoke-interface h-2 "~Header;" "getValue" "()~String;")))))))
                          (when (and
                                  (java-instance enclosing "~HttpEntityEnclosingRequest;" request)
                                  (dex-if-nez (dex-invoke-interface enclosing "~HttpEntityEnclosingRequest;"
                                                "getEntity" "()~HttpEntity;")))
                            (let ((entity (dex-invoke-interface enclosing "~HttpEntityEnclosingRequest;"
                                            "getEntity" "()~HttpEntity;")))
                              (dex-invoke-virtual connection "~HttpURLConnection;" "setDoOutput" "(Z)V" 1)
                              (when (and
                                      (dex-if-nez (dex-invoke-interface entity "~HttpEntity;" "getContentType"
                                                    "()~Header;"))
                                      (not (dex-if-nez (dex-invoke-interface request "~HttpUriRequest;"
                                                         "containsHeader" "(~String;)Z"
                                                         (dex-const-string "Content-Type")))))
                                (dex-invoke-virtual connection "~HttpURLConnection;" "setRequestProperty"
                                  "(~String;~String;)V" (dex-const-string "Content-Type")
                                  (dex-invoke-interface
                                    (dex-invoke-interface entity "~HttpEntity;" "getContentType" "()~Header;")
                                    "~Header;" "getValue" "()~String;")))
                              (when (and
                                      (dex-if-nez (dex-invoke-interface entity "~HttpEntity;"
                                                    "getContentEncoding" "()~Header;"))
                                      (not (dex-if-nez (dex-invoke-interface request "~HttpUriRequest;"
                                                         "containsHeader" "(~String;)Z"
                                                         (dex-const-string "Content-Encoding")))))
                                (dex-invoke-virtual connection "~HttpURLConnection;" "setRequestProperty"
                                  "(~String;~String;)V" (dex-const-string "Content-Encoding")
                                  (dex-invoke-interface
                                    (dex-invoke-interface entity "~HttpEntity;" "getContentEncoding"
                                      "()~Header;") "~Header;" "getValue" "()~String;")))
                              (let ((length (dex-invoke-interface entity "~HttpEntity;" "getContentLength"
                                              "()J")))
                                (if (dex-if-gez (dex-cmp-long length (dex-int-to-long 0)))
                                  (dex-invoke-virtual connection "~HttpURLConnection;"
                                    "setFixedLengthStreamingMode" "(J)V" length)
                                  (dex-invoke-virtual connection "~HttpURLConnection;"
                                    "setChunkedStreamingMode" "(I)V" 0))
                                (dex-try-with ((out (dex-invoke-virtual connection "~HttpURLConnection;"
                                                      "getOutputStream" "()~OutputStream;")))
                                  (dex-invoke-interface entity "~HttpEntity;" "writeTo" "(~OutputStream;)V"
                                    out)))))
                          (let ((code (dex-invoke-virtual connection "~HttpURLConnection;" "getResponseCode"
                                        "()I")))
                            (when (dex-if-ltz code)
                              (dex-throw (java-new "~NoHttpResponseException;" "(~String;)V"
                                           (dex-const-string "The target server failed to respond"))))
                            (let ((response (java-new "~BasicHttpResponse;" "(~ProtocolVersion;I~String;)V"
                                              (dex-sget-object "~HttpVersion;" "HTTP_1_1" "~HttpVersion;")
                                              code (dex-invoke-virtual connection "~HttpURLConnection;"
                                                     "getResponseMessage" "()~String;"))))
                              (java-for-each (e "~Set;"
                                               (dex-invoke-interface
                                                 (dex-invoke-virtual connection "~HttpURLConnection;"
                                                   "getHeaderFields" "()~Map;") "~Map;" "entrySet" "()~Set;")
                                               :as "~Map$Entry;")
                                (when (dex-if-eqz (dex-check-cast "~String;"
                                                    (dex-invoke-interface e "~Map$Entry;" "getKey"
                                                      "()~Object;")))
                                  (return-from continue))
                                (java-for-each (v "~List;"
                                                 (dex-check-cast "~List;" (dex-invoke-interface e
                                                                            "~Map$Entry;" "getValue"
                                                                            "()~Object;")) :as "~String;")
                                  (let ((h-3 (java-new "~BasicHeader;" "(~String;~String;)V"
                                               (dex-check-cast "~String;"
                                                 (dex-invoke-interface e "~Map$Entry;" "getKey" "()~Object;"))
                                               v)))
                                    (dex-invoke-virtual response "~BasicHttpResponse;" "addHeader"
                                      "(~Header;)V" h-3)
                                    (when (dex-if-nez (dex-invoke-virtual
                                                        (dex-check-cast "~String;"
                                                          (dex-invoke-interface e "~Map$Entry;" "getKey"
                                                            "()~Object;")) "~String;" "equalsIgnoreCase"
                                                        "(~String;)Z" (dex-const-string "Set-Cookie")))
                                      (dex-try
                                        (java-for-each (c-2 "~List;"
                                                         (dex-invoke-interface spec "~CookieSpec;" "parse"
                                                           "(~Header;~CookieOrigin;)~List;" h-3 origin)
                                                         :as "~Cookie;")
                                          (dex-invoke-interface (java-self "getCookieStore" this)
                                            "~CookieStore;" "addCookie" "(~Cookie;)V" c-2))
                                        (:catch ("~MalformedCookieException;") ex))))))
                              (let ((body (if (dex-if-ge code 400)
                                            (dex-invoke-virtual connection "~HttpURLConnection;"
                                              "getErrorStream" "()~InputStream;")
                                            (dex-invoke-virtual connection "~HttpURLConnection;"
                                              "getInputStream" "()~InputStream;"))))
                                (when (and
                                        (dex-if-nez body)
                                        (not (dex-if-nez (dex-invoke-virtual (dex-const-string "HEAD")
                                                           "~String;" "equals" "(~Object;)Z"
                                                           (dex-invoke-interface request "~HttpUriRequest;"
                                                             "getMethod" "()~String;")))))
                                  (let ((entity-2 (java-new "~BasicHttpEntity;" "()V")))
                                    (dex-invoke-virtual entity-2 "~BasicHttpEntity;" "setContent"
                                      "(~InputStream;)V" (java-new "~EofSensorInputStream;" "(~InputStream;)V"
                                                           body))
                                    (dex-invoke-virtual entity-2 "~BasicHttpEntity;" "setContentLength" "(J)V"
                                      (dex-invoke-virtual connection "~HttpURLConnection;"
                                        "getContentLengthLong" "()J"))
                                    (when (dex-if-nez (dex-invoke-virtual connection "~HttpURLConnection;"
                                                        "getContentType" "()~String;"))
                                      (dex-invoke-virtual entity-2 "~BasicHttpEntity;" "setContentType"
                                        "(~String;)V" (dex-invoke-virtual connection "~HttpURLConnection;"
                                                        "getContentType" "()~String;")))
                                    (when (dex-if-nez (dex-invoke-virtual connection "~HttpURLConnection;"
                                                        "getContentEncoding" "()~String;"))
                                      (dex-invoke-virtual entity-2 "~BasicHttpEntity;" "setContentEncoding"
                                        "(~String;)V" (dex-invoke-virtual connection "~HttpURLConnection;"
                                                        "getContentEncoding" "()~String;")))
                                    (dex-invoke-virtual response "~BasicHttpResponse;" "setEntity"
                                      "(~HttpEntity;)V" entity-2)))
                                (java-return response))))))))))))))))
  (:method "lambda$getCookieSpecs$0" "(~HttpParams;)~CookieSpec;" (p) (:private :static :synthetic)
    (java-return (java-new "~BrowserCompatSpec;" "()V")))
  (:method "lambda$getCookieSpecs$1" "(~HttpParams;)~CookieSpec;" (p) (:private :static :synthetic)
    (java-return (java-new "~BrowserCompatSpec;" "()V")))
  (:method "lambda$send$2" "(~String;~SSLSession;)Z" (host session) (:private :static :synthetic)
    (java-return 1)))
(java-class "~BasicCookieStore;"
  (:super "~Object;" :interfaces ("~CookieStore;") :access (:public) :source t)
  (:field "cookies" "~ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "cookies" (java-new "~ArrayList;" "()V")))
  (:method "addCookie" "(~Cookie;)V" (cookie) (:public :synchronized)
    (when (dex-if-eqz cookie) (java-return))
    (dex-invoke-virtual (java-field "cookies") "~ArrayList;" "removeIf" "(~Predicate;)Z"
      (dex-invoke-custom "~Predicate;" "test" "(~Object;)Z"
        (:invoke-static :self "lambda$addCookie$0" "(~Cookie;~Cookie;)Z") cookie))
    (when (not (dex-if-nez (dex-invoke-interface cookie "~Cookie;" "isExpired" "(~Date;)Z"
                             (java-new "~Date;" "()V"))))
      (dex-invoke-virtual (java-field "cookies") "~ArrayList;" "add" "(~Object;)Z" cookie)))
  (:method "addCookies" "([~Cookie;)V" (cookies) (:public :synchronized)
    (java-for-each (c "[~Cookie;" cookies) (java-self "addCookie" this c)))
  (:method "getCookies" "()~List;" () (:public :synchronized)
    (java-return (java-new "~ArrayList;" "(~Collection;)V" (java-field "cookies"))))
  (:method "clearExpired" "(~Date;)Z" (date) (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "cookies") "~ArrayList;" "removeIf" "(~Predicate;)Z"
                   (dex-invoke-custom "~Predicate;" "test" "(~Object;)Z"
                     (:invoke-static :self "lambda$clearExpired$1" "(~Date;~Cookie;)Z") date))))
  (:delegate "clear" "()V" () "cookies" (:public :synchronized))
  (:method "lambda$addCookie$0" "(~Cookie;~Cookie;)Z" (cookie c) (:private :static :synthetic)
    (java-return (b2i (and
                        (and
                          (dex-if-nez (dex-invoke-virtual
                                        (dex-invoke-interface c "~Cookie;" "getName" "()~String;") "~String;"
                                        "equals" "(~Object;)Z" (dex-invoke-interface cookie "~Cookie;"
                                                                 "getName" "()~String;")))
                          (dex-if-nez (dex-invoke-static "~Objects;" "equals" "(~Object;~Object;)Z"
                                        (dex-invoke-interface c "~Cookie;" "getDomain" "()~String;")
                                        (dex-invoke-interface cookie "~Cookie;" "getDomain" "()~String;"))))
                        (dex-if-nez (dex-invoke-static "~Objects;" "equals" "(~Object;~Object;)Z"
                                      (dex-invoke-interface c "~Cookie;" "getPath" "()~String;")
                                      (dex-invoke-interface cookie "~Cookie;" "getPath" "()~String;")))))))
  (:method "lambda$clearExpired$1" "(~Date;~Cookie;)Z" (date c) (:private :static :synthetic)
    (java-return (dex-invoke-interface c "~Cookie;" "isExpired" "(~Date;)Z" date))))
(java-class "~BasicCredentialsProvider;"
  (:super "~Object;" :interfaces ("~CredentialsProvider;") :access (:public) :source t)
  (:field "credMap" "~HashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "credMap" (java-new "~HashMap;" "()V")))
  (:method "setCredentials" "(~AuthScope;~Credentials;)V" (authscope credentials) (:public :synchronized)
    (when (dex-if-eqz authscope)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Authentication scope may not be null"))))
    (dex-check-cast "~Credentials;"
      (dex-invoke-virtual (java-field "credMap") "~HashMap;" "put" "(~Object;~Object;)~Object;" authscope
        credentials)))
  (:method "getCredentials" "(~AuthScope;)~Credentials;" (authscope) (:public :synchronized)
    (let ((best (dex-check-cast "~Credentials;"
                  (dex-invoke-virtual (java-field "credMap") "~HashMap;" "get" "(~Object;)~Object;" authscope))))
      (let ((best-match -1))
        (when (dex-if-eqz best)
          (java-for-each (e "~Set;"
                           (dex-invoke-virtual (java-field "credMap") "~HashMap;" "entrySet" "()~Set;")
                           :as "~Map$Entry;")
            (let ((m (dex-invoke-virtual authscope "~AuthScope;" "match" "(~AuthScope;)I"
                       (dex-check-cast "~AuthScope;"
                         (dex-invoke-interface e "~Map$Entry;" "getKey" "()~Object;")))))
              (when (dex-if-gt m best-match)
                (progn
                  (setq best-match m)
                  (setq best (dex-check-cast "~Credentials;"
                               (dex-invoke-interface e "~Map$Entry;" "getValue" "()~Object;"))))))))
        (java-return best))))
  (:delegate "clear" "()V" () "credMap" (:public :synchronized)))
(java-class "~DefaultHttpClient;"
  (:super "~AbstractHttpClient;" :access (:public) :source t)
  (:super-init "(~ClientConnectionManager;~HttpParams;)V" (conman params))
  (:method "<init>" "(~HttpParams;)V" (params) (:public :constructor)
    (dex-invoke-direct this "~AbstractHttpClient;" "<init>" "(~ClientConnectionManager;~HttpParams;)V" 0
      params))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~AbstractHttpClient;" "<init>" "(~ClientConnectionManager;~HttpParams;)V" 0 0))
  (:method "createHttpParams" "()~HttpParams;" () (:protected)
    (let ((params (java-new "~BasicHttpParams;" "()V")))
      (dex-invoke-static "~HttpProtocolParams;" "setVersion" "(~HttpParams;~ProtocolVersion;)V" params
        (dex-sget-object "~HttpVersion;" "HTTP_1_1" "~HttpVersion;"))
      (dex-invoke-static "~HttpProtocolParams;" "setContentCharset" "(~HttpParams;~String;)V" params
        (dex-const-string "ISO-8859-1"))
      (dex-invoke-static "~HttpProtocolParams;" "setUserAgent" "(~HttpParams;~String;)V" params
        (dex-const-string "Apache-HttpClient/UNAVAILABLE (java 1.4)"))
      (dex-invoke-static "~HttpConnectionParams;" "setTcpNoDelay" "(~HttpParams;Z)V" params 1)
      (dex-invoke-static "~HttpConnectionParams;" "setSocketBufferSize" "(~HttpParams;I)V" params 8192)
      (java-return params)))
  (:method "createClientConnectionManager" "()~ClientConnectionManager;" () (:protected)
    (let ((registry (java-new "~SchemeRegistry;" "()V")))
      (dex-invoke-virtual registry "~SchemeRegistry;" "register" "(~Scheme;)~Scheme;"
        (java-new "~Scheme;" "(~String;~SocketFactory;I)V" (dex-const-string "http")
          (dex-invoke-static "~PlainSocketFactory;" "getSocketFactory" "()~PlainSocketFactory;") 80))
      (dex-invoke-virtual registry "~SchemeRegistry;" "register" "(~Scheme;)~Scheme;"
        (java-new "~Scheme;" "(~String;~SocketFactory;I)V" (dex-const-string "https")
          (dex-invoke-static "~SSLSocketFactory;" "getSocketFactory" "()~SSLSocketFactory;") 443))
      (java-return (java-new "~SingleClientConnManager;" "(~HttpParams;~SchemeRegistry;)V"
                     (dex-invoke-virtual this :self "getParams" "()~HttpParams;") registry)))))
(java-class "~DefaultHttpRequestRetryHandler;"
  (:super "~Object;" :interfaces ("~HttpRequestRetryHandler;") :access (:public) :source t)
  (:field "retryCount" "I" (:private :final))
  (:field "requestSentRetryEnabled" "Z" (:private :final))
  (:method "<init>" "(IZ)V" (retry-count request-sent-retry-enabled) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "retryCount" retry-count)
    (java-set-field "requestSentRetryEnabled" request-sent-retry-enabled))
  (:method "<init>" "()V" () (:public :constructor) (dex-invoke-direct this :self "<init>" "(IZ)V" 3 0))
  (:method "retryRequest" "(~IOException;I~HttpContext;)Z" (exception execution-count context) (:public)
    (when (dex-if-gt execution-count (java-field "retryCount")) (java-return 0))
    (when (or
            (or
              (dex-if-nez (dex-instance-of exception "Ljava/io/InterruptedIOException;"))
              (dex-if-nez (dex-instance-of exception "Ljava/net/UnknownHostException;")))
            (dex-if-nez (dex-instance-of exception "~SSLException;")))
      (java-return 0))
    (java-return (b2i (or
                        (dex-if-nez (dex-instance-of exception "~NoHttpResponseException;"))
                        (dex-if-nez (java-field "requestSentRetryEnabled"))))))
  (:get "isRequestSentRetryEnabled" "requestSentRetryEnabled")
  (:get "getRetryCount" "retryCount"))
(java-class "~DefaultRedirectHandler;"
  (:super "~Object;" :interfaces ("~RedirectHandler;") :access (:public) :source t)
  (:super-init "()V" ())
  (:method "isRedirectRequested" "(~HttpResponse;~HttpContext;)Z" (response context) (:public)
    (when (dex-if-eqz response)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "HTTP response may not be null"))))
    (let ((code (dex-invoke-interface
                  (dex-invoke-interface response "~HttpResponse;" "getStatusLine" "()~StatusLine;")
                  "~StatusLine;" "getStatusCode" "()I")))
      (java-return (b2i (or
                          (or (or (dex-if-eq code 301) (dex-if-eq code 302)) (dex-if-eq code 303))
                          (dex-if-eq code 307))))))
  (:method "getLocationURI" "(~HttpResponse;~HttpContext;)~URI;" (response context) (:public)
    :form
    (let ((r 0))
      (block method
        (let ((location (dex-invoke-interface response "~HttpResponse;" "getFirstHeader" "(~String;)~Header;"
                          (dex-const-string "location"))))
          (when (dex-if-eqz location)
            (dex-throw (java-new "~ProtocolException;" "(~String;)V"
                         (java-string "Received redirect response "
                           ("~Object;" (dex-invoke-interface response "~HttpResponse;" "getStatusLine"
                                         "()~StatusLine;")) " but no location header"))))
          (dex-try
            (let ((uri (java-new "~URI;" "(~String;)V"
                         (dex-invoke-interface location "~Header;" "getValue" "()~String;"))))
              (let ((request (if (dex-if-nez context)
                               (dex-invoke-interface context "~HttpContext;" "getAttribute"
                                 "(~String;)~Object;" (dex-const-string "http.request"))
                               0)))
                (when (and
                        (and
                          (not (dex-if-nez (dex-invoke-virtual uri "~URI;" "isAbsolute" "()Z")))
                          (java-instance r "~HttpUriRequest;" request))
                        (dex-if-nez (dex-invoke-interface r "~HttpUriRequest;" "getURI" "()~URI;")))
                  (setq uri (dex-invoke-virtual (dex-invoke-interface r "~HttpUriRequest;" "getURI" "()~URI;")
                              "~URI;" "resolve" "(~URI;)~URI;" uri)))
                (java-return uri)))
            (:catch ("Ljava/net/URISyntaxException;") e
              (dex-throw (java-new "~ProtocolException;" "(~String;~Throwable;)V"
                           (java-string "Invalid redirect URI: "
                             ("~String;" (dex-invoke-interface location "~Header;" "getValue" "()~String;")))
                           e)))))))))
(java-class "~SingleClientConnManager;"
  (:super "~Object;" :interfaces ("~ClientConnectionManager;") :access (:public) :source t)
  (:field "schemeRegistry" "~SchemeRegistry;" (:protected :final))
  (:method "<init>" "(~HttpParams;~SchemeRegistry;)V" (params schreg) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "schemeRegistry" schreg))
  (:get "getSchemeRegistry" "schemeRegistry")
  (:method "closeIdleConnections" "(J~TimeUnit;)V" (idletime tunit) (:public))
  (:method "closeExpiredConnections" "()V" () (:public))
  (:method "shutdown" "()V" () (:public)))
(java-class "~ThreadSafeClientConnManager;"
  (:super "~Object;" :interfaces ("~ClientConnectionManager;") :access (:public) :source t)
  (:field "schemeRegistry" "~SchemeRegistry;" (:protected :final))
  (:method "<init>" "(~HttpParams;~SchemeRegistry;)V" (params schreg) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz params)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "HTTP parameters may not be null"))))
    (java-set-field "schemeRegistry" schreg))
  (:get "getSchemeRegistry" "schemeRegistry")
  (:method "closeIdleConnections" "(J~TimeUnit;)V" (idletime tunit) (:public))
  (:method "closeExpiredConnections" "()V" () (:public))
  (:method "shutdown" "()V" () (:public))
  (:method "getConnectionsInPool" "()I" () (:public) (java-return 0)))
(java-class "~BasicClientCookie;"
  (:super "~Object;" :interfaces ("~SetCookie;" "~Cloneable;" "~Serializable;") :access (:public) :source t)
  (:field "name" "~String;" (:private :final))
  (:field "attribs" "~HashMap;" (:private :final))
  (:fields "~String;" (:private) "value" "cookieComment" "cookieDomain" "cookiePath")
  (:field "cookieExpiryDate" "~Date;" (:private))
  (:field "isSecure" "Z" (:private))
  (:field "cookieVersion" "I" (:private))
  (:method "<init>" "(~String;~String;)V" (name value) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "attribs" (java-new "~HashMap;" "()V"))
    (when (dex-if-eqz name)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Name may not be null"))))
    (java-set-field "name" name)
    (java-set-field "value" value))
  (:get "getName" "name")
  (:get "getValue" "value")
  (:set "setValue" "value" value)
  (:get "getComment" "cookieComment")
  (:set "setComment" "cookieComment" comment)
  (:method "getCommentURL" "()~String;" () (:public) (java-return 0))
  (:get "getExpiryDate" "cookieExpiryDate")
  (:set "setExpiryDate" "cookieExpiryDate" expiry-date)
  (:method "isPersistent" "()Z" () (:public) (java-return (b2i (dex-if-nez (java-field "cookieExpiryDate")))))
  (:get "getDomain" "cookieDomain")
  (:method "setDomain" "(~String;)V" (domain) (:public)
    (java-set-field "cookieDomain"
      (if (dex-if-nez domain)
        (dex-invoke-virtual domain "~String;" "toLowerCase" "(~Locale;)~String;"
          (dex-sget-object "~Locale;" "ENGLISH" "~Locale;"))
        0)))
  (:get "getPath" "cookiePath")
  (:set "setPath" "cookiePath" path)
  (:get "isSecure" "isSecure")
  (:set "setSecure" "isSecure" secure)
  (:method "getPorts" "()[I" () (:public) (java-return 0))
  (:get "getVersion" "cookieVersion")
  (:set "setVersion" "cookieVersion" version)
  (:method "isExpired" "(~Date;)Z" (date) (:public)
    (when (dex-if-eqz date)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Date may not be null"))))
    (java-return (b2i (and
                        (dex-if-nez (java-field "cookieExpiryDate"))
                        (dex-if-lez (dex-cmp-long
                                      (dex-invoke-virtual (java-field "cookieExpiryDate") "~Date;" "getTime"
                                        "()J") (dex-invoke-virtual date "~Date;" "getTime" "()J")))))))
  (:method "setAttribute" "(~String;~String;)V" (name value) (:public)
    (dex-check-cast "~String;"
      (dex-invoke-virtual (java-field "attribs") "~HashMap;" "put" "(~Object;~Object;)~Object;" name value)))
  (:method "getAttribute" "(~String;)~String;" (name) (:public)
    (java-return (dex-check-cast "~String;"
                   (dex-invoke-virtual (java-field "attribs") "~HashMap;" "get" "(~Object;)~Object;" name))))
  (:method "containsAttribute" "(~String;)Z" (name) (:public)
    (java-return (b2i (dex-if-nez (dex-check-cast "~String;"
                                    (dex-invoke-virtual (java-field "attribs") "~HashMap;" "get"
                                      "(~Object;)~Object;" name))))))
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~Object;" "clone" "()~Object;")))
  (:method "toString" "()~String;" () (:public)
    (java-return (java-string "[version: " ("I" (java-field "cookieVersion")) "][name: "
                   ("~String;" (java-field "name")) "][value: " ("~String;" (java-field "value")) "]"))))
(java-class "~BrowserCompatSpec;"
  (:super "~Object;" :interfaces ("~CookieSpec;") :access (:public) :source t)
  (:method "<init>" "([~String;)V" (datepatterns) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V"))
  (:super-init "()V" ())
  (:method "getVersion" "()I" () (:public) (java-return 0))
  (:method "parse" "(~Header;~CookieOrigin;)~List;" (header origin) (:public)
    (when (or (dex-if-eqz header) (dex-if-eqz origin))
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Header and origin may not be null"))))
    (let ((out (java-new "~ArrayList;" "()V")))
      (let ((value (dex-invoke-interface header "~Header;" "getValue" "()~String;")))
        (when (dex-if-eqz value) (java-return out))
        (let ((parts (dex-invoke-virtual value "~String;" "split" "(~String;)[~String;" (dex-const-string ";"))))
          (let ((eq (dex-invoke-virtual (dex-aget-object parts 0) "~String;" "indexOf" "(I)I" 61)))
            (when (dex-if-lez eq)
              (dex-throw (java-new "~MalformedCookieException;" "(~String;)V"
                           (dex-const-string "Cookie name may not be empty"))))
            (let ((cookie (java-new "~BasicClientCookie;" "(~String;~String;)V"
                            (dex-invoke-virtual
                              (dex-invoke-virtual (dex-aget-object parts 0) "~String;" "substring"
                                "(II)~String;" 0 eq) "~String;" "trim" "()~String;")
                            (dex-invoke-virtual
                              (dex-invoke-virtual (dex-aget-object parts 0) "~String;" "substring"
                                "(I)~String;" (dex-add-int eq 1)) "~String;" "trim" "()~String;"))))
              (let ((path (dex-invoke-virtual origin "~CookieOrigin;" "getPath" "()~String;")))
                (let ((slash (dex-invoke-virtual path "~String;" "lastIndexOf" "(I)I" 47)))
                  (dex-invoke-virtual cookie "~BasicClientCookie;" "setPath" "(~String;)V"
                    (if (dex-if-gtz slash)
                      (dex-invoke-virtual path "~String;" "substring" "(II)~String;" 0 slash)
                      (dex-const-string "/")))
                  (dex-invoke-virtual cookie "~BasicClientCookie;" "setDomain" "(~String;)V"
                    (dex-invoke-virtual origin "~CookieOrigin;" "getHost" "()~String;"))
                  (let* ((i 1))
                    (java-loop ((dex-if-lt i (dex-array-length parts)) (setq i (dex-add-int i 1)))
                      (let ((p (dex-invoke-virtual (dex-aget-object parts i) "~String;" "trim" "()~String;")))
                        (let ((e (dex-invoke-virtual p "~String;" "indexOf" "(I)I" 61)))
                          (let ((name (dex-invoke-virtual
                                        (dex-invoke-virtual
                                          (if (dex-if-gez e)
                                            (dex-invoke-virtual p "~String;" "substring" "(II)~String;" 0 e)
                                            p) "~String;" "trim" "()~String;") "~String;" "toLowerCase"
                                        "(~Locale;)~String;" (dex-sget-object "~Locale;" "ENGLISH" "~Locale;"))))
                            (let ((v (if (dex-if-gez e)
                                       (dex-invoke-virtual
                                         (dex-invoke-virtual p "~String;" "substring" "(I)~String;"
                                           (dex-add-int e 1)) "~String;" "trim" "()~String;")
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
                                            (not (dex-if-nez (dex-invoke-virtual v "~String;" "isEmpty" "()Z"))))
                                      (dex-invoke-virtual cookie "~BasicClientCookie;" "setDomain"
                                        "(~String;)V" v))
                                    (return-from break-3)
                                    case-6
                                    (when (and
                                            (dex-if-nez v)
                                            (not (dex-if-nez (dex-invoke-virtual v "~String;" "isEmpty" "()Z"))))
                                      (dex-invoke-virtual cookie "~BasicClientCookie;" "setPath" "(~String;)V"
                                        v))
                                    (return-from break-3)
                                    case-7
                                    (dex-invoke-virtual cookie "~BasicClientCookie;" "setSecure" "(Z)V" 1)
                                    (return-from break-3)
                                    case-8
                                    (dex-invoke-virtual cookie "~BasicClientCookie;" "setComment"
                                      "(~String;)V" v)
                                    (return-from break-3)
                                    case-9
                                    (dex-try
                                      (dex-invoke-virtual cookie "~BasicClientCookie;" "setExpiryDate"
                                        "(~Date;)V" (java-new "~Date;" "(J)V"
                                                      (dex-add-long
                                                        (dex-invoke-static "~System;" "currentTimeMillis"
                                                          "()J") (dex-mul-long
                                                                   (dex-invoke-static "~Long;" "parseLong"
                                                                     "(~String;)J" v) (dex-int-to-long 1000)))))
                                      (:catch ("Ljava/lang/NumberFormatException;") ex))
                                    (return-from break-3)
                                    case-10
                                    (dex-try
                                      (when (dex-if-nez v)
                                        (dex-invoke-virtual cookie "~BasicClientCookie;" "setExpiryDate"
                                          "(~Date;)V" (dex-invoke-static "~DateUtils;" "parseDate"
                                                        "(~String;)~Date;" v)))
                                      (:catch ("~DateParseException;") ex-2))
                                    (return-from break-3)
                                    case-11
                                    (dex-try
                                      (dex-invoke-virtual cookie "~BasicClientCookie;" "setVersion" "(I)V"
                                        (dex-invoke-static "~Integer;" "parseInt" "(~String;)I" v))
                                      (:catch ("Ljava/lang/NumberFormatException;") ex-3))
                                    (return-from break-3)
                                    case-12
                                    (return-from break-3))))
                              (dex-invoke-virtual cookie "~BasicClientCookie;" "setAttribute"
                                "(~String;~String;)V" name v)))))))
                  (dex-invoke-interface out "~List;" "add" "(~Object;)Z" cookie)
                  (java-return out)))))))))
  (:method "validate" "(~Cookie;~CookieOrigin;)V" (cookie origin) (:public)
    (when (or (dex-if-eqz cookie) (dex-if-eqz origin))
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Cookie and origin may not be null")))))
  (:method "match" "(~Cookie;~CookieOrigin;)Z" (cookie origin) (:public)
    (let ((domain (dex-invoke-interface cookie "~Cookie;" "getDomain" "()~String;")))
      (let ((host (dex-invoke-virtual origin "~CookieOrigin;" "getHost" "()~String;")))
        (when (dex-if-nez domain)
          (let ((d (if (dex-if-nez (dex-invoke-virtual domain "~String;" "startsWith" "(~String;)Z"
                                     (dex-const-string ".")))
                     (dex-invoke-virtual domain "~String;" "substring" "(I)~String;" 1)
                     domain)))
            (when (and
                    (not (dex-if-nez (dex-invoke-virtual host "~String;" "equals" "(~Object;)Z" d)))
                    (not (dex-if-nez (dex-invoke-virtual host "~String;" "endsWith" "(~String;)Z"
                                       (java-string "." ("~String;" d))))))
              (java-return 0))))
        (let ((path (if (dex-if-nez (dex-invoke-interface cookie "~Cookie;" "getPath" "()~String;"))
                      (dex-invoke-interface cookie "~Cookie;" "getPath" "()~String;")
                      (dex-const-string "/"))))
          (when (not (dex-if-nez (dex-invoke-virtual
                                   (dex-invoke-virtual origin "~CookieOrigin;" "getPath" "()~String;")
                                   "~String;" "startsWith" "(~String;)Z" path)))
            (java-return 0))
          (java-return (b2i (or
                              (not (dex-if-nez (dex-invoke-interface cookie "~Cookie;" "isSecure" "()Z")))
                              (dex-if-nez (dex-invoke-virtual origin "~CookieOrigin;" "isSecure" "()Z")))))))))
  (:method "formatCookies" "(~List;)~List;" (cookies) (:public)
    (let ((b (java-new "~StringBuilder;" "()V")))
      (java-for-each (c "~List;" cookies :as "~Cookie;")
        (when (dex-if-gtz (dex-invoke-virtual b "~StringBuilder;" "length" "()I"))
          (dex-invoke-virtual b "~StringBuilder;" "append" "(~String;)~StringBuilder;" (dex-const-string "; ")))
        (dex-invoke-virtual
          (dex-invoke-virtual
            (dex-invoke-virtual b "~StringBuilder;" "append" "(~String;)~StringBuilder;"
              (dex-invoke-interface c "~Cookie;" "getName" "()~String;")) "~StringBuilder;" "append"
            "(C)~StringBuilder;" 61) "~StringBuilder;" "append" "(~String;)~StringBuilder;"
          (if (dex-if-nez (dex-invoke-interface c "~Cookie;" "getValue" "()~String;"))
            (dex-invoke-interface c "~Cookie;" "getValue" "()~String;")
            (dex-const-string ""))))
      (let ((out (java-new "~ArrayList;" "()V")))
        (dex-invoke-interface out "~List;" "add" "(~Object;)Z"
          (java-new "~BasicHeader;" "(~String;~String;)V" (dex-const-string "Cookie")
            (dex-invoke-virtual b "~StringBuilder;" "toString" "()~String;")))
        (java-return out))))
  (:method "getVersionHeader" "()~Header;" () (:public) (java-return 0))
  (:method "toString" "()~String;" () (:public) (java-return (dex-const-string "compatibility"))))
(java-class "~DateParseException;"
  (:super "~Exception;" :access (:public) :source t)
  (:super-init "()V" ())
  (:super-init "(~String;)V" (message)))
(java-class "~DateUtils;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "PATTERN_RFC1123" "~String;" (:public :static :final)
    (dex-const-string "EEE, dd MMM yyyy HH:mm:ss zzz"))
  (:field "PATTERN_RFC1036" "~String;" (:public :static :final)
    (dex-const-string "EEEE, dd-MMM-yy HH:mm:ss zzz"))
  (:field "PATTERN_ASCTIME" "~String;" (:public :static :final) (dex-const-string "EEE MMM d HH:mm:ss yyyy"))
  (:field "GMT" "~TimeZone;" (:public :static :final))
  (:field "DEFAULT_PATTERNS" "[~String;" (:private :static :final))
  (:super-init "()V" () (:private :constructor))
  (:method "parseDate" "(~String;)~Date;" (date-value) (:public :static)
    (java-return (dex-invoke-static :self "parseDate" "(~String;[~String;~Date;)~Date;" date-value 0 0)))
  (:method "parseDate" "(~String;[~String;)~Date;" (date-value date-formats) (:public :static)
    (java-return (dex-invoke-static :self "parseDate" "(~String;[~String;~Date;)~Date;" date-value
                   date-formats 0)))
  (:method "parseDate" "(~String;[~String;~Date;)~Date;" (date-value date-formats start-date)
      (:public :static)
    (when (dex-if-eqz date-value)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V" (dex-const-string "dateValue is null"))))
    (let ((v date-value))
      (when (and
              (and
                (dex-if-gt (dex-invoke-virtual v "~String;" "length" "()I") 1)
                (dex-if-nez (dex-invoke-virtual v "~String;" "startsWith" "(~String;)Z" (dex-const-string "'"))))
              (dex-if-nez (dex-invoke-virtual v "~String;" "endsWith" "(~String;)Z" (dex-const-string "'"))))
        (setq v (dex-invoke-virtual v "~String;" "substring" "(II)~String;" 1
                  (dex-sub-int (dex-invoke-virtual v "~String;" "length" "()I") 1))))
      (java-for-each (pattern "[~String;" (if (dex-if-nez date-formats)
                                            date-formats
                                            (java-sget "DEFAULT_PATTERNS")))
        (let ((format (java-new "~SimpleDateFormat;" "(~String;~Locale;)V" pattern
                        (dex-sget-object "~Locale;" "US" "~Locale;"))))
          (dex-invoke-virtual format "~SimpleDateFormat;" "setTimeZone" "(~TimeZone;)V" (java-sget "GMT"))
          (dex-try
            (java-return (dex-invoke-virtual format "~SimpleDateFormat;" "parse" "(~String;)~Date;" v))
            (:catch ("Ljava/text/ParseException;") e))))
      (dex-throw (java-new "~DateParseException;" "(~String;)V"
                   (java-string "Unable to parse the date " ("~String;" date-value))))))
  (:method "formatDate" "(~Date;)~String;" (date) (:public :static)
    (java-return (dex-invoke-static :self "formatDate" "(~Date;~String;)~String;" date
                   (java-sget "PATTERN_RFC1123"))))
  (:method "formatDate" "(~Date;~String;)~String;" (date pattern) (:public :static)
    (let ((format (java-new "~SimpleDateFormat;" "(~String;~Locale;)V" pattern
                    (dex-sget-object "~Locale;" "US" "~Locale;"))))
      (dex-invoke-virtual format "~SimpleDateFormat;" "setTimeZone" "(~TimeZone;)V" (java-sget "GMT"))
      (java-return (dex-invoke-virtual format "~SimpleDateFormat;" "format" "(~Date;)~String;" date))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "GMT" (dex-invoke-static "~TimeZone;" "getTimeZone" "(~String;)~TimeZone;"
                       (dex-const-string "GMT")))
    (java-sput "DEFAULT_PATTERNS"
      (java-array "[~String;" (java-sget "PATTERN_RFC1036") (java-sget "PATTERN_RFC1123")
        (java-sget "PATTERN_ASCTIME")))))
(java-class "~AbstractHttpMessage;"
  (:super "~Object;" :interfaces ("~HttpMessage;") :access (:public :abstract) :source t)
  (:field "headergroup" "~ArrayList;" (:protected :final))
  (:field "params" "~HttpParams;" (:protected))
  (:method "<init>" "(~HttpParams;)V" (params) (:protected :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "headergroup" (java-new "~ArrayList;" "()V"))
    (java-set-field "params" params))
  (:method "<init>" "()V" () (:protected :constructor)
    (dex-invoke-direct this :self "<init>" "(~HttpParams;)V" 0))
  (:method "containsHeader" "(~String;)Z" (name) (:public)
    (java-return (b2i (dex-if-nez (java-self "getFirstHeader" this name)))))
  (:method "getHeaders" "(~String;)[~Header;" (name) (:public)
    (let ((out (java-new "~ArrayList;" "()V")))
      (java-for-each (h "~ArrayList;" (java-field "headergroup") :as "~Header;" :by dex-invoke-virtual)
        (when (dex-if-nez (dex-invoke-virtual (dex-invoke-interface h "~Header;" "getName" "()~String;")
                            "~String;" "equalsIgnoreCase" "(~String;)Z" name))
          (dex-invoke-virtual out "~ArrayList;" "add" "(~Object;)Z" h)))
      (java-return (dex-check-cast "[~Header;"
                     (dex-invoke-virtual out "~ArrayList;" "toArray" "([~Object;)[~Object;"
                       (dex-new-array "[~Header;" 0))))))
  (:method "getFirstHeader" "(~String;)~Header;" (name) (:public)
    (java-for-each (h "~ArrayList;" (java-field "headergroup") :as "~Header;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-virtual (dex-invoke-interface h "~Header;" "getName" "()~String;")
                          "~String;" "equalsIgnoreCase" "(~String;)Z" name))
        (java-return h)))
    (java-return 0))
  (:method "getLastHeader" "(~String;)~Header;" (name) (:public)
    (let* ((i (dex-sub-int (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "size" "()I") 1)))
      (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
        (when (dex-if-nez (dex-invoke-virtual
                            (dex-invoke-interface
                              (dex-check-cast "~Header;"
                                (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "get"
                                  "(I)~Object;" i)) "~Header;" "getName" "()~String;") "~String;"
                            "equalsIgnoreCase" "(~String;)Z" name))
          (java-return (dex-check-cast "~Header;"
                         (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "get" "(I)~Object;" i))))))
    (java-return 0))
  (:method "getAllHeaders" "()[~Header;" () (:public)
    (java-return (dex-check-cast "[~Header;"
                   (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "toArray"
                     "([~Object;)[~Object;" (dex-new-array "[~Header;" 0)))))
  (:method "addHeader" "(~Header;)V" (header) (:public)
    (when (dex-if-nez header)
      (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "add" "(~Object;)Z" header)))
  (:method "addHeader" "(~String;~String;)V" (name value) (:public)
    (dex-invoke-virtual this :self "addHeader" "(~Header;)V"
      (java-new "~BasicHeader;" "(~String;~String;)V" name value)))
  (:method "setHeader" "(~Header;)V" (header) (:public)
    (when (dex-if-eqz header) (java-return))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "size" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (dex-if-nez (dex-invoke-virtual
                            (dex-invoke-interface
                              (dex-check-cast "~Header;"
                                (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "get"
                                  "(I)~Object;" i)) "~Header;" "getName" "()~String;") "~String;"
                            "equalsIgnoreCase" "(~String;)Z"
                            (dex-invoke-interface header "~Header;" "getName" "()~String;")))
          (progn
            (dex-check-cast "~Header;"
              (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "set" "(I~Object;)~Object;" i
                header))
            (java-return)))))
    (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "add" "(~Object;)Z" header))
  (:method "setHeader" "(~String;~String;)V" (name value) (:public)
    (dex-invoke-virtual this :self "setHeader" "(~Header;)V"
      (java-new "~BasicHeader;" "(~String;~String;)V" name value)))
  (:method "setHeaders" "([~Header;)V" (headers) (:public)
    (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "clear" "()V")
    (when (dex-if-nez headers)
      (java-for-each (h "[~Header;" headers)
        (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "add" "(~Object;)Z" h))))
  (:method "removeHeader" "(~Header;)V" (header) (:public)
    (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "remove" "(~Object;)Z" header))
  (:method "removeHeaders" "(~String;)V" (name) (:public)
    (dex-invoke-virtual (java-field "headergroup") "~ArrayList;" "removeIf" "(~Predicate;)Z"
      (dex-invoke-custom "~Predicate;" "test" "(~Object;)Z"
        (:invoke-static :self "lambda$removeHeaders$0" "(~String;~Header;)Z") name)))
  (:method "headerIterator" "()~HeaderIterator;" () (:public)
    (java-return (java-static "iterator" (java-self "getAllHeaders" this))))
  (:method "headerIterator" "(~String;)~HeaderIterator;" (name) (:public)
    (java-return (java-static "iterator" (java-self "getHeaders" this name))))
  (:method "iterator" "([~Header;)~HeaderIterator;" (headers) (:private :static)
    (let ((it (dex-invoke-interface (dex-invoke-static "~Arrays;" "asList" "([~Object;)~List;" headers)
                "~List;" "iterator" "()~Iterator;")))
      (java-return (java-new "~AbstractHttpMessage$1;" "(~Iterator;)V" it))))
  (:method "getParams" "()~HttpParams;" () (:public)
    (when (dex-if-eqz (java-field "params")) (java-set-field "params" (java-new "~BasicHttpParams;" "()V")))
    (java-return (java-field "params")))
  (:method "setParams" "(~HttpParams;)V" (params) (:public)
    (when (dex-if-eqz params)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "HTTP parameters may not be null"))))
    (java-set-field "params" params))
  (:method "lambda$removeHeaders$0" "(~String;~Header;)Z" (name h) (:private :static :synthetic)
    (java-return (dex-invoke-virtual (dex-invoke-interface h "~Header;" "getName" "()~String;") "~String;"
                   "equalsIgnoreCase" "(~String;)Z" name))))
(java-class "~AbstractHttpMessage$1;"
  (:super "~Object;" :interfaces ("~HeaderIterator;") :source t)
  (:field "val$it" "~Iterator;" (:final :synthetic))
  (:method "<init>" "(~Iterator;)V" (it) (:constructor)
    (java-set-field "val$it" it)
    (dex-invoke-direct this "~Object;" "<init>" "()V"))
  (:delegate-i "hasNext" "()Z" () "val$it")
  (:method "nextHeader" "()~Header;" () (:public)
    (java-return (dex-check-cast "~Header;"
                   (dex-invoke-interface (java-field "val$it") "~Iterator;" "next" "()~Object;"))))
  (:method "next" "()~Object;" () (:public)
    (java-return (dex-check-cast "~Header;"
                   (dex-invoke-interface (java-field "val$it") "~Iterator;" "next" "()~Object;")))))
(java-class "~BasicHeader;"
  (:super "~Object;" :interfaces ("~Header;" "~Cloneable;") :access (:public) :source t)
  (:fields "~String;" (:private :final) "name" "value")
  (:method "<init>" "(~String;~String;)V" (name value) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz name)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Name may not be null"))))
    (java-set-field "name" name)
    (java-set-field "value" value))
  (:get "getName" "name")
  (:get "getValue" "value")
  (:method "getElements" "()[~HeaderElement;" () (:public)
    (java-return (dex-invoke-static "~BasicHeaderElement;" "parse" "(~String;)[~HeaderElement;"
                   (java-field "value"))))
  (:method "toString" "()~String;" () (:public)
    (java-return (java-string ("~String;" (java-field "name")) ": "
                   ("~String;" (if (dex-if-nez (java-field "value"))
                                 (java-field "value")
                                 (dex-const-string ""))))))
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~Object;" "clone" "()~Object;"))))
(java-class "~BasicHeaderElement;"
  (:super "~Object;" :interfaces ("~HeaderElement;" "~Cloneable;") :access (:public) :source t)
  (:fields "~String;" (:private :final) "name" "value")
  (:field "parameters" "[~NameValuePair;" (:private :final))
  (:method "<init>" "(~String;~String;[~NameValuePair;)V" (name value parameters) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz name)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Name may not be null"))))
    (java-set-field "name" name)
    (java-set-field "value" value)
    (java-set-field "parameters" (if (dex-if-nez parameters) parameters (dex-new-array "[~NameValuePair;" 0))))
  (:method "<init>" "(~String;~String;)V" (name value) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~String;~String;[~NameValuePair;)V" name value 0))
  (:method "parse" "(~String;)[~HeaderElement;" (value) (:static)
    (when (dex-if-eqz value) (java-return (dex-new-array "[~HeaderElement;" 0)))
    (let ((out (java-new "~ArrayList;" "()V")))
      (java-for-each (element "[~String;" (dex-invoke-virtual value "~String;" "split" "(~String;)[~String;"
                                            (dex-const-string ",")))
        (let ((parts (dex-invoke-virtual element "~String;" "split" "(~String;)[~String;"
                       (dex-const-string ";"))))
          (let ((head (java-static "pair" (dex-aget-object parts 0))))
            (when (dex-if-eqz head) (return-from continue))
            (let ((params (java-new "~ArrayList;" "()V")))
              (let* ((i 1))
                (java-loop ((dex-if-lt i (dex-array-length parts)) (setq i (dex-add-int i 1)))
                  (let ((p (java-static "pair" (dex-aget-object parts i))))
                    (when (dex-if-nez p) (dex-invoke-virtual params "~ArrayList;" "add" "(~Object;)Z" p)))))
              (dex-invoke-virtual out "~ArrayList;" "add" "(~Object;)Z"
                (java-new :self "(~String;~String;[~NameValuePair;)V"
                  (dex-invoke-interface head "~NameValuePair;" "getName" "()~String;")
                  (dex-invoke-interface head "~NameValuePair;" "getValue" "()~String;")
                  (dex-check-cast "[~NameValuePair;"
                    (dex-invoke-virtual params "~ArrayList;" "toArray" "([~Object;)[~Object;"
                      (dex-new-array "[~NameValuePair;" 0)))))))))
      (java-return (dex-check-cast "[~HeaderElement;"
                     (dex-invoke-virtual out "~ArrayList;" "toArray" "([~Object;)[~Object;"
                       (dex-new-array "[~HeaderElement;" 0))))))
  (:method "pair" "(~String;)~NameValuePair;" (text) (:private :static)
    (let ((t% (dex-invoke-virtual text "~String;" "trim" "()~String;")))
      (when (dex-if-nez (dex-invoke-virtual t% "~String;" "isEmpty" "()Z")) (java-return 0))
      (let ((eq (dex-invoke-virtual t% "~String;" "indexOf" "(I)I" 61)))
        (when (dex-if-ltz eq) (java-return (java-new "~BasicNameValuePair;" "(~String;~String;)V" t% 0)))
        (let ((v (dex-invoke-virtual
                   (dex-invoke-virtual t% "~String;" "substring" "(I)~String;" (dex-add-int eq 1)) "~String;"
                   "trim" "()~String;")))
          (when (and
                  (and
                    (dex-if-ge (dex-invoke-virtual v "~String;" "length" "()I") 2)
                    (dex-if-nez (dex-invoke-virtual v "~String;" "startsWith" "(~String;)Z"
                                  (dex-const-string "\""))))
                  (dex-if-nez (dex-invoke-virtual v "~String;" "endsWith" "(~String;)Z"
                                (dex-const-string "\""))))
            (setq v (dex-invoke-virtual v "~String;" "substring" "(II)~String;" 1
                      (dex-sub-int (dex-invoke-virtual v "~String;" "length" "()I") 1))))
          (java-return (java-new "~BasicNameValuePair;" "(~String;~String;)V"
                         (dex-invoke-virtual
                           (dex-invoke-virtual t% "~String;" "substring" "(II)~String;" 0 eq) "~String;"
                           "trim" "()~String;") v))))))
  (:get "getName" "name")
  (:get "getValue" "value")
  (:method "getParameters" "()[~NameValuePair;" () (:public)
    (java-return (dex-check-cast "[~NameValuePair;"
                   (dex-invoke-virtual (java-field "parameters") "[~NameValuePair;" "clone" "()~Object;"))))
  (:method "getParameterCount" "()I" () (:public) (java-return (dex-array-length (java-field "parameters"))))
  (:method "getParameter" "(I)~NameValuePair;" (index) (:public)
    (java-return (dex-aget-object (java-field "parameters") index)))
  (:method "getParameterByName" "(~String;)~NameValuePair;" (n) (:public)
    (java-for-each (p "[~NameValuePair;" (java-field "parameters"))
      (when (dex-if-nez (dex-invoke-virtual (dex-invoke-interface p "~NameValuePair;" "getName" "()~String;")
                          "~String;" "equalsIgnoreCase" "(~String;)Z" n))
        (java-return p)))
    (java-return 0))
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~Object;" "clone" "()~Object;"))))
(java-class "~BasicHttpResponse;"
  (:super "~AbstractHttpMessage;" :interfaces ("~HttpResponse;") :access (:public) :source t)
  (:field "statusline" "~StatusLine;" (:private))
  (:field "entity" "~HttpEntity;" (:private))
  (:field "locale" "~Locale;" (:private))
  (:method "<init>" "(~StatusLine;)V" (statusline) (:public :constructor)
    (dex-invoke-direct this "~AbstractHttpMessage;" "<init>" "()V")
    (java-set-field "locale" (dex-invoke-static "~Locale;" "getDefault" "()~Locale;"))
    (when (dex-if-eqz statusline)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Status line may not be null."))))
    (java-set-field "statusline" statusline))
  (:method "<init>" "(~ProtocolVersion;I~String;)V" (ver code reason) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~StatusLine;)V"
      (java-new "~BasicStatusLine;" "(~ProtocolVersion;I~String;)V" ver code reason)))
  (:delegate-i "getProtocolVersion" "()~ProtocolVersion;" () "statusline")
  (:get "getStatusLine" "statusline")
  (:method "setStatusLine" "(~StatusLine;)V" (statusline) (:public)
    (when (dex-if-eqz statusline)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Status line may not be null"))))
    (java-set-field "statusline" statusline))
  (:method "setStatusLine" "(~ProtocolVersion;I)V" (ver code) (:public)
    (java-set-field "statusline" (java-new "~BasicStatusLine;" "(~ProtocolVersion;I~String;)V" ver code 0)))
  (:method "setStatusLine" "(~ProtocolVersion;I~String;)V" (ver code reason) (:public)
    (java-set-field "statusline"
      (java-new "~BasicStatusLine;" "(~ProtocolVersion;I~String;)V" ver code reason)))
  (:method "setStatusCode" "(I)V" (code) (:public)
    (java-set-field "statusline"
      (java-new "~BasicStatusLine;" "(~ProtocolVersion;I~String;)V"
        (dex-invoke-interface (java-field "statusline") "~StatusLine;" "getProtocolVersion"
          "()~ProtocolVersion;") code 0)))
  (:method "setReasonPhrase" "(~String;)V" (reason) (:public)
    (java-set-field "statusline"
      (java-new "~BasicStatusLine;" "(~ProtocolVersion;I~String;)V"
        (dex-invoke-interface (java-field "statusline") "~StatusLine;" "getProtocolVersion"
          "()~ProtocolVersion;")
        (dex-invoke-interface (java-field "statusline") "~StatusLine;" "getStatusCode" "()I") reason)))
  (:get "getEntity" "entity")
  (:set "setEntity" "entity" entity)
  (:get "getLocale" "locale")
  (:set "setLocale" "locale" loc))
(java-class "~BasicNameValuePair;"
  (:super "~Object;" :interfaces ("~NameValuePair;" "~Cloneable;") :access (:public) :source t)
  (:fields "~String;" (:private :final) "name" "value")
  (:method "<init>" "(~String;~String;)V" (name value) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz name)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Name may not be null"))))
    (java-set-field "name" name)
    (java-set-field "value" value))
  (:get "getName" "name")
  (:get "getValue" "value")
  (:method "toString" "()~String;" () (:public)
    (java-return (if (dex-if-eqz (java-field "value"))
                   (java-field "name")
                   (java-string ("~String;" (java-field "name")) "=" ("~String;" (java-field "value"))))))
  (:method "equals" "(~Object;)Z" (o) (:public)
    :form
    (let ((p 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance p :self o)
                              (dex-if-nez (dex-invoke-virtual (java-field "name") "~String;" "equals"
                                            "(~Object;)Z" (dex-iget-object p :self "name" "~String;"))))
                            (dex-if-nez (dex-invoke-static "~Objects;" "equals" "(~Object;~Object;)Z"
                                          (java-field "value") (dex-iget-object p :self "value" "~String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-mul-int (dex-invoke-virtual (java-field "name") "~String;" "hashCode" "()I") 31)
                   (dex-invoke-static "~Objects;" "hashCode" "(~Object;)I" (java-field "value")))))
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~Object;" "clone" "()~Object;"))))
(java-class "~BasicRequestLine;"
  (:super "~Object;" :interfaces ("~RequestLine;" "~Cloneable;") :access (:public) :source t)
  (:field "protoversion" "~ProtocolVersion;" (:private :final))
  (:fields "~String;" (:private :final) "method" "uri")
  (:method "<init>" "(~String;~String;~ProtocolVersion;)V" (method uri version) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "method" method)
    (java-set-field "uri" uri)
    (java-set-field "protoversion" version))
  (:get "getMethod" "method")
  (:get "getProtocolVersion" "protoversion")
  (:get "getUri" "uri")
  (:method "toString" "()~String;" () (:public)
    (java-return (java-string ("~String;" (java-field "method")) " " ("~String;" (java-field "uri")) " "
                   ("~Object;" (java-field "protoversion")))))
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~Object;" "clone" "()~Object;"))))
(java-class "~BasicStatusLine;"
  (:super "~Object;" :interfaces ("~StatusLine;" "~Cloneable;") :access (:public) :source t)
  (:field "protoVersion" "~ProtocolVersion;" (:private :final))
  (:field "statusCode" "I" (:private :final))
  (:field "reasonPhrase" "~String;" (:private :final))
  (:method "<init>" "(~ProtocolVersion;I~String;)V" (version status-code reason-phrase) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-eqz version)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Protocol version may not be null."))))
    (when (dex-if-ltz status-code)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Status code may not be negative."))))
    (java-set-field "protoVersion" version)
    (java-set-field "statusCode" status-code)
    (java-set-field "reasonPhrase" reason-phrase))
  (:get "getStatusCode" "statusCode")
  (:get "getProtocolVersion" "protoVersion")
  (:get "getReasonPhrase" "reasonPhrase")
  (:method "toString" "()~String;" () (:public)
    (java-return (java-string ("~Object;" (java-field "protoVersion")) " " ("I" (java-field "statusCode"))
                   ("~String;" (if (dex-if-nez (java-field "reasonPhrase"))
                                 (java-string " " ("~String;" (java-field "reasonPhrase")))
                                 (dex-const-string ""))))))
  (:method "clone" "()~Object;" () (:public)
    (java-return (dex-invoke-super this "~Object;" "clone" "()~Object;"))))
(java-class "~AbstractHttpParams;"
  (:super "~Object;" :interfaces ("~HttpParams;") :access (:public :abstract) :source t)
  (:super-init "()V" () (:protected :constructor))
  (:method "getLongParameter" "(~String;J)J" (name d) (:public)
    :form
    (let ((n 0))
      (block method
        (java-return (if (java-instance n "~Number;"
                           (dex-invoke-virtual this :self "getParameter" "(~String;)~Object;" name))
                       (dex-invoke-virtual n "~Number;" "longValue" "()J")
                       d)))))
  (:method "setLongParameter" "(~String;J)~HttpParams;" (name value) (:public)
    (java-return (dex-invoke-virtual this :self "setParameter" "(~String;~Object;)~HttpParams;" name
                   (dex-invoke-static "~Long;" "valueOf" "(J)~Long;" value))))
  (:method "getIntParameter" "(~String;I)I" (name d) (:public)
    :form
    (let ((n 0))
      (block method
        (java-return (if (java-instance n "~Number;"
                           (dex-invoke-virtual this :self "getParameter" "(~String;)~Object;" name))
                       (dex-invoke-virtual n "~Number;" "intValue" "()I")
                       d)))))
  (:method "setIntParameter" "(~String;I)~HttpParams;" (name value) (:public)
    (java-return (dex-invoke-virtual this :self "setParameter" "(~String;~Object;)~HttpParams;" name
                   (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" value))))
  (:method "getDoubleParameter" "(~String;D)D" (name d) (:public)
    :form
    (let ((n 0))
      (block method
        (java-return (if (java-instance n "~Number;"
                           (dex-invoke-virtual this :self "getParameter" "(~String;)~Object;" name))
                       (dex-invoke-virtual n "~Number;" "doubleValue" "()D")
                       d)))))
  (:method "setDoubleParameter" "(~String;D)~HttpParams;" (name value) (:public)
    (java-return (dex-invoke-virtual this :self "setParameter" "(~String;~Object;)~HttpParams;" name
                   (dex-invoke-static "~Double;" "valueOf" "(D)~Double;" value))))
  (:method "getBooleanParameter" "(~String;Z)Z" (name d) (:public)
    :form
    (let ((b 0))
      (block method
        (java-return (if (java-instance b "~Boolean;"
                           (dex-invoke-virtual this :self "getParameter" "(~String;)~Object;" name))
                       (dex-invoke-virtual b "~Boolean;" "booleanValue" "()Z")
                       d)))))
  (:method "setBooleanParameter" "(~String;Z)~HttpParams;" (name value) (:public)
    (java-return (dex-invoke-virtual this :self "setParameter" "(~String;~Object;)~HttpParams;" name
                   (dex-invoke-static "~Boolean;" "valueOf" "(Z)~Boolean;" value))))
  (:method "isParameterTrue" "(~String;)Z" (name) (:public)
    (java-return (java-self "getBooleanParameter" this name 0)))
  (:method "isParameterFalse" "(~String;)Z" (name) (:public)
    (java-return (b2i (not (dex-if-nez (java-self "getBooleanParameter" this name 0)))))))
(java-class "~BasicHttpParams;"
  (:super "~AbstractHttpParams;" :interfaces ("~Serializable;" "~Cloneable;") :access (:public :final)
    :source t)
  (:field "parameters" "~HashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~AbstractHttpParams;" "<init>" "()V")
    (java-set-field "parameters" (java-new "~HashMap;" "()V")))
  (:method "getParameter" "(~String;)~Object;" (name) (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "parameters") "~HashMap;" "get" "(~Object;)~Object;" name)))
  (:method "setParameter" "(~String;~Object;)~HttpParams;" (name value) (:public :synchronized)
    (if (dex-if-nez value)
      (dex-invoke-virtual (java-field "parameters") "~HashMap;" "put" "(~Object;~Object;)~Object;" name value)
      (dex-invoke-virtual (java-field "parameters") "~HashMap;" "remove" "(~Object;)~Object;" name))
    (java-return this))
  (:method "removeParameter" "(~String;)Z" (name) (:public :synchronized)
    (java-return (b2i (dex-if-nez (dex-invoke-virtual (java-field "parameters") "~HashMap;" "remove"
                                    "(~Object;)~Object;" name)))))
  (:method "setParameters" "([~String;~Object;)V" (names value) (:public :synchronized)
    (java-for-each (n "[~String;" names) (java-self "setParameter" this n value)))
  (:method "isParameterSet" "(~String;)Z" (name) (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "parameters") "~HashMap;" "containsKey" "(~Object;)Z" name)))
  (:method "isParameterSetLocally" "(~String;)Z" (name) (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "parameters") "~HashMap;" "containsKey" "(~Object;)Z" name)))
  (:delegate "clear" "()V" () "parameters" (:public :synchronized))
  (:method "copy" "()~HttpParams;" () (:public :synchronized)
    (let ((c (java-new :self "()V")))
      (dex-invoke-virtual (dex-iget-object c :self "parameters" "~HashMap;") "~HashMap;" "putAll" "(~Map;)V"
        (java-field "parameters"))
      (java-return c)))
  (:method "clone" "()~Object;" () (:public) (java-return (java-self "copy" this))))
(java-class "~CoreConnectionPNames;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:field "SO_TIMEOUT" "~String;" (:public :static :final) (dex-const-string "http.socket.timeout"))
  (:field "TCP_NODELAY" "~String;" (:public :static :final) (dex-const-string "http.tcp.nodelay"))
  (:field "SOCKET_BUFFER_SIZE" "~String;" (:public :static :final)
    (dex-const-string "http.socket.buffer-size"))
  (:field "SO_LINGER" "~String;" (:public :static :final) (dex-const-string "http.socket.linger"))
  (:field "CONNECTION_TIMEOUT" "~String;" (:public :static :final)
    (dex-const-string "http.connection.timeout"))
  (:field "STALE_CONNECTION_CHECK" "~String;" (:public :static :final)
    (dex-const-string "http.connection.stalecheck")))
(java-class "~CoreProtocolPNames;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:field "PROTOCOL_VERSION" "~String;" (:public :static :final) (dex-const-string "http.protocol.version"))
  (:field "HTTP_ELEMENT_CHARSET" "~String;" (:public :static :final)
    (dex-const-string "http.protocol.element-charset"))
  (:field "HTTP_CONTENT_CHARSET" "~String;" (:public :static :final)
    (dex-const-string "http.protocol.content-charset"))
  (:field "USER_AGENT" "~String;" (:public :static :final) (dex-const-string "http.useragent"))
  (:field "ORIGIN_SERVER" "~String;" (:public :static :final) (dex-const-string "http.origin-server"))
  (:field "STRICT_TRANSFER_ENCODING" "~String;" (:public :static :final)
    (dex-const-string "http.protocol.strict-transfer-encoding"))
  (:field "USE_EXPECT_CONTINUE" "~String;" (:public :static :final)
    (dex-const-string "http.protocol.expect-continue"))
  (:field "WAIT_FOR_CONTINUE" "~String;" (:public :static :final)
    (dex-const-string "http.protocol.wait-for-continue")))
(java-class "~HttpConnectionParams;"
  (:super "~Object;" :interfaces ("~CoreConnectionPNames;") :access (:public :final) :source t)
  (:super-init "()V" () (:private :constructor))
  (:method "getSoTimeout" "(~HttpParams;)I" (params) (:public :static)
    (java-return (dex-invoke-interface params "~HttpParams;" "getIntParameter" "(~String;I)I"
                   (dex-sget-object "~CoreConnectionPNames;" "SO_TIMEOUT" "~String;") 0)))
  (:method "setSoTimeout" "(~HttpParams;I)V" (params timeout) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setIntParameter" "(~String;I)~HttpParams;"
      (dex-sget-object "~CoreConnectionPNames;" "SO_TIMEOUT" "~String;") timeout))
  (:method "getTcpNoDelay" "(~HttpParams;)Z" (params) (:public :static)
    (java-return (dex-invoke-interface params "~HttpParams;" "getBooleanParameter" "(~String;Z)Z"
                   (dex-sget-object "~CoreConnectionPNames;" "TCP_NODELAY" "~String;") 1)))
  (:method "setTcpNoDelay" "(~HttpParams;Z)V" (params value) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setBooleanParameter" "(~String;Z)~HttpParams;"
      (dex-sget-object "~CoreConnectionPNames;" "TCP_NODELAY" "~String;") value))
  (:method "getSocketBufferSize" "(~HttpParams;)I" (params) (:public :static)
    (java-return (dex-invoke-interface params "~HttpParams;" "getIntParameter" "(~String;I)I"
                   (dex-sget-object "~CoreConnectionPNames;" "SOCKET_BUFFER_SIZE" "~String;") -1)))
  (:method "setSocketBufferSize" "(~HttpParams;I)V" (params size) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setIntParameter" "(~String;I)~HttpParams;"
      (dex-sget-object "~CoreConnectionPNames;" "SOCKET_BUFFER_SIZE" "~String;") size))
  (:method "getLinger" "(~HttpParams;)I" (params) (:public :static)
    (java-return (dex-invoke-interface params "~HttpParams;" "getIntParameter" "(~String;I)I"
                   (dex-sget-object "~CoreConnectionPNames;" "SO_LINGER" "~String;") -1)))
  (:method "setLinger" "(~HttpParams;I)V" (params value) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setIntParameter" "(~String;I)~HttpParams;"
      (dex-sget-object "~CoreConnectionPNames;" "SO_LINGER" "~String;") value))
  (:method "getConnectionTimeout" "(~HttpParams;)I" (params) (:public :static)
    (java-return (dex-invoke-interface params "~HttpParams;" "getIntParameter" "(~String;I)I"
                   (dex-sget-object "~CoreConnectionPNames;" "CONNECTION_TIMEOUT" "~String;") 0)))
  (:method "setConnectionTimeout" "(~HttpParams;I)V" (params timeout) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setIntParameter" "(~String;I)~HttpParams;"
      (dex-sget-object "~CoreConnectionPNames;" "CONNECTION_TIMEOUT" "~String;") timeout))
  (:method "isStaleCheckingEnabled" "(~HttpParams;)Z" (params) (:public :static)
    (java-return (dex-invoke-interface params "~HttpParams;" "getBooleanParameter" "(~String;Z)Z"
                   (dex-sget-object "~CoreConnectionPNames;" "STALE_CONNECTION_CHECK" "~String;") 1)))
  (:method "setStaleCheckingEnabled" "(~HttpParams;Z)V" (params value) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setBooleanParameter" "(~String;Z)~HttpParams;"
      (dex-sget-object "~CoreConnectionPNames;" "STALE_CONNECTION_CHECK" "~String;") value)))
(java-class "~HttpParams;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "getParameter" "(~String;)~Object;" (name) (:public :abstract))
  (:method "setParameter" "(~String;~Object;)~HttpParams;" (name value) (:public :abstract))
  (:method "copy" "()~HttpParams;" () (:public :abstract))
  (:method "removeParameter" "(~String;)Z" (name) (:public :abstract))
  (:method "getLongParameter" "(~String;J)J" (name default-value) (:public :abstract))
  (:method "setLongParameter" "(~String;J)~HttpParams;" (name value) (:public :abstract))
  (:method "getIntParameter" "(~String;I)I" (name default-value) (:public :abstract))
  (:method "setIntParameter" "(~String;I)~HttpParams;" (name value) (:public :abstract))
  (:method "getDoubleParameter" "(~String;D)D" (name default-value) (:public :abstract))
  (:method "setDoubleParameter" "(~String;D)~HttpParams;" (name value) (:public :abstract))
  (:method "getBooleanParameter" "(~String;Z)Z" (name default-value) (:public :abstract))
  (:method "setBooleanParameter" "(~String;Z)~HttpParams;" (name value) (:public :abstract))
  (:method "isParameterTrue" "(~String;)Z" (name) (:public :abstract))
  (:method "isParameterFalse" "(~String;)Z" (name) (:public :abstract)))
(java-class "~HttpProtocolParams;"
  (:super "~Object;" :interfaces ("~CoreProtocolPNames;") :access (:public :final) :source t)
  (:super-init "()V" () (:private :constructor))
  (:method "getHttpElementCharset" "(~HttpParams;)~String;" (params) (:public :static)
    :form
    (let ((s 0))
      (block method
        (java-return (if (java-instance s "~String;"
                           (dex-invoke-interface params "~HttpParams;" "getParameter" "(~String;)~Object;"
                             (dex-sget-object "~CoreProtocolPNames;" "HTTP_ELEMENT_CHARSET" "~String;")))
                       s
                       (dex-const-string "US-ASCII"))))))
  (:method "setHttpElementCharset" "(~HttpParams;~String;)V" (params charset) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setParameter" "(~String;~Object;)~HttpParams;"
      (dex-sget-object "~CoreProtocolPNames;" "HTTP_ELEMENT_CHARSET" "~String;") charset))
  (:method "getContentCharset" "(~HttpParams;)~String;" (params) (:public :static)
    :form
    (let ((s 0))
      (block method
        (java-return (if (java-instance s "~String;"
                           (dex-invoke-interface params "~HttpParams;" "getParameter" "(~String;)~Object;"
                             (dex-sget-object "~CoreProtocolPNames;" "HTTP_CONTENT_CHARSET" "~String;")))
                       s
                       (dex-const-string "ISO-8859-1"))))))
  (:method "setContentCharset" "(~HttpParams;~String;)V" (params charset) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setParameter" "(~String;~Object;)~HttpParams;"
      (dex-sget-object "~CoreProtocolPNames;" "HTTP_CONTENT_CHARSET" "~String;") charset))
  (:method "getVersion" "(~HttpParams;)~ProtocolVersion;" (params) (:public :static)
    :form
    (let ((v 0))
      (block method
        (java-return (if (java-instance v "~ProtocolVersion;"
                           (dex-invoke-interface params "~HttpParams;" "getParameter" "(~String;)~Object;"
                             (dex-sget-object "~CoreProtocolPNames;" "PROTOCOL_VERSION" "~String;")))
                       v
                       (dex-sget-object "~HttpVersion;" "HTTP_1_1" "~HttpVersion;"))))))
  (:method "setVersion" "(~HttpParams;~ProtocolVersion;)V" (params version) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setParameter" "(~String;~Object;)~HttpParams;"
      (dex-sget-object "~CoreProtocolPNames;" "PROTOCOL_VERSION" "~String;") version))
  (:method "getUserAgent" "(~HttpParams;)~String;" (params) (:public :static)
    (java-return (dex-check-cast "~String;"
                   (dex-invoke-interface params "~HttpParams;" "getParameter" "(~String;)~Object;"
                     (dex-sget-object "~CoreProtocolPNames;" "USER_AGENT" "~String;")))))
  (:method "setUserAgent" "(~HttpParams;~String;)V" (params useragent) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setParameter" "(~String;~Object;)~HttpParams;"
      (dex-sget-object "~CoreProtocolPNames;" "USER_AGENT" "~String;") useragent))
  (:method "useExpectContinue" "(~HttpParams;)Z" (params) (:public :static)
    (java-return (dex-invoke-interface params "~HttpParams;" "getBooleanParameter" "(~String;Z)Z"
                   (dex-sget-object "~CoreProtocolPNames;" "USE_EXPECT_CONTINUE" "~String;") 0)))
  (:method "setUseExpectContinue" "(~HttpParams;Z)V" (params b) (:public :static)
    (dex-invoke-interface params "~HttpParams;" "setBooleanParameter" "(~String;Z)~HttpParams;"
      (dex-sget-object "~CoreProtocolPNames;" "USE_EXPECT_CONTINUE" "~String;") b)))
(java-class "~BasicHttpContext;"
  (:super "~Object;" :interfaces ("~HttpContext;") :access (:public) :source t)
  (:field "parentContext" "~HttpContext;" (:private :final))
  (:field "map" "~HashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~HttpContext;)V" 0))
  (:method "<init>" "(~HttpContext;)V" (parent-context) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "map" (java-new "~HashMap;" "()V"))
    (java-set-field "parentContext" parent-context))
  (:method "getAttribute" "(~String;)~Object;" (id) (:public)
    (when (dex-if-eqz id)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V" (dex-const-string "Id may not be null"))))
    (let ((o (dex-invoke-virtual (java-field "map") "~HashMap;" "get" "(~Object;)~Object;" id)))
      (java-return (if (and (dex-if-eqz o) (dex-if-nez (java-field "parentContext")))
                     (dex-invoke-interface (java-field "parentContext") "~HttpContext;" "getAttribute"
                       "(~String;)~Object;" id)
                     o))))
  (:method "setAttribute" "(~String;~Object;)V" (id obj) (:public)
    (when (dex-if-eqz id)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V" (dex-const-string "Id may not be null"))))
    (dex-invoke-virtual (java-field "map") "~HashMap;" "put" "(~Object;~Object;)~Object;" id obj))
  (:method "removeAttribute" "(~String;)~Object;" (id) (:public)
    (java-return (dex-invoke-virtual (java-field "map") "~HashMap;" "remove" "(~Object;)~Object;" id))))
(java-class "~ExecutionContext;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:field "HTTP_CONNECTION" "~String;" (:public :static :final) (dex-const-string "http.connection"))
  (:field "HTTP_REQUEST" "~String;" (:public :static :final) (dex-const-string "http.request"))
  (:field "HTTP_RESPONSE" "~String;" (:public :static :final) (dex-const-string "http.response"))
  (:field "HTTP_TARGET_HOST" "~String;" (:public :static :final) (dex-const-string "http.target_host"))
  (:field "HTTP_PROXY_HOST" "~String;" (:public :static :final) (dex-const-string "http.proxy_host"))
  (:field "HTTP_REQ_SENT" "~String;" (:public :static :final) (dex-const-string "http.request_sent")))
(java-class "~HTTP;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "UTF_8" "~String;" (:public :static :final) (dex-const-string "UTF-8"))
  (:field "UTF_16" "~String;" (:public :static :final) (dex-const-string "UTF-16"))
  (:field "US_ASCII" "~String;" (:public :static :final) (dex-const-string "US-ASCII"))
  (:field "ASCII" "~String;" (:public :static :final) (dex-const-string "ASCII"))
  (:field "ISO_8859_1" "~String;" (:public :static :final) (dex-const-string "ISO-8859-1"))
  (:field "DEFAULT_CONTENT_CHARSET" "~String;" (:public :static :final) (dex-const-string "ISO-8859-1"))
  (:field "DEFAULT_PROTOCOL_CHARSET" "~String;" (:public :static :final) (dex-const-string "US-ASCII"))
  (:field "OCTET_STREAM_TYPE" "~String;" (:public :static :final)
    (dex-const-string "application/octet-stream"))
  (:field "PLAIN_TEXT_TYPE" "~String;" (:public :static :final) (dex-const-string "text/plain"))
  (:field "CHARSET_PARAM" "~String;" (:public :static :final) (dex-const-string "; charset="))
  (:field "DEFAULT_CONTENT_TYPE" "~String;" (:public :static :final)
    (dex-const-string "application/octet-stream"))
  (:field "TRANSFER_ENCODING" "~String;" (:public :static :final) (dex-const-string "Transfer-Encoding"))
  (:field "CONTENT_LEN" "~String;" (:public :static :final) (dex-const-string "Content-Length"))
  (:field "CONTENT_TYPE" "~String;" (:public :static :final) (dex-const-string "Content-Type"))
  (:field "CONTENT_ENCODING" "~String;" (:public :static :final) (dex-const-string "Content-Encoding"))
  (:field "EXPECT_DIRECTIVE" "~String;" (:public :static :final) (dex-const-string "Expect"))
  (:field "CONN_DIRECTIVE" "~String;" (:public :static :final) (dex-const-string "Connection"))
  (:field "TARGET_HOST" "~String;" (:public :static :final) (dex-const-string "Host"))
  (:field "USER_AGENT" "~String;" (:public :static :final) (dex-const-string "User-Agent"))
  (:field "DATE_HEADER" "~String;" (:public :static :final) (dex-const-string "Date"))
  (:field "SERVER_HEADER" "~String;" (:public :static :final) (dex-const-string "Server"))
  (:field "CHUNK_CODING" "~String;" (:public :static :final) (dex-const-string "chunked"))
  (:field "IDENTITY_CODING" "~String;" (:public :static :final) (dex-const-string "identity"))
  (:field "CONN_CLOSE" "~String;" (:public :static :final) (dex-const-string "Close"))
  (:field "CONN_KEEP_ALIVE" "~String;" (:public :static :final) (dex-const-string "Keep-Alive"))
  (:field "EXPECT_CONTINUE" "~String;" (:public :static :final) (dex-const-string "100-continue"))
  (:super-init "()V" () (:private :constructor)))
(java-class "~HttpContext;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:field "RESERVED_PREFIX" "~String;" (:public :static :final) (dex-const-string "http."))
  (:method "getAttribute" "(~String;)~Object;" (id) (:public :abstract))
  (:method "setAttribute" "(~String;~Object;)V" (id obj) (:public :abstract))
  (:method "removeAttribute" "(~String;)~Object;" (id) (:public :abstract)))
(java-class "~SyncBasicHttpContext;"
  (:super "~BasicHttpContext;" :access (:public) :source t)
  (:super-init "(~HttpContext;)V" (parent-context))
  (:method "getAttribute" "(~String;)~Object;" (id) (:public :synchronized)
    (java-return (dex-invoke-super this "~BasicHttpContext;" "getAttribute" "(~String;)~Object;" id)))
  (:method "setAttribute" "(~String;~Object;)V" (id obj) (:public :synchronized)
    (dex-invoke-super this "~BasicHttpContext;" "setAttribute" "(~String;~Object;)V" id obj))
  (:method "removeAttribute" "(~String;)~Object;" (id) (:public :synchronized)
    (java-return (dex-invoke-super this "~BasicHttpContext;" "removeAttribute" "(~String;)~Object;" id))))
(java-class "~ByteArrayBuffer;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "buffer" "[B" (:private))
  (:field "len" "I" (:private))
  (:method "<init>" "(I)V" (capacity) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (dex-if-ltz capacity)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "Buffer capacity may not be negative"))))
    (java-set-field "buffer" (dex-new-array "[B" capacity)))
  (:method "expand" "(I)V" (newlen) (:private)
    (when (dex-if-gt newlen (dex-array-length (java-field "buffer")))
      (java-set-field "buffer" (dex-invoke-static "~Arrays;" "copyOf" "([BI)[B" (java-field "buffer")
                                 (dex-invoke-static "~Math;" "max" "(II)I"
                                   (dex-shl-int (dex-array-length (java-field "buffer")) 1) newlen)))))
  (:method "append" "([BII)V" (b off length) (:public)
    (when (dex-if-eqz b) (java-return))
    (when (or
            (or (dex-if-ltz off) (dex-if-ltz length))
            (dex-if-gt (dex-add-int off length) (dex-array-length b)))
      (dex-throw (java-new "Ljava/lang/IndexOutOfBoundsException;" "()V")))
    (java-self "expand" this (dex-add-int (java-field "len") length))
    (dex-invoke-static "~System;" "arraycopy" "(~Object;I~Object;II)V" b off (java-field "buffer")
      (java-field "len") length)
    (java-set-field "len" (dex-add-int (java-field "len") length)))
  (:method "append" "(I)V" (b) (:public)
    (java-self "expand" this (dex-add-int (java-field "len") 1))
    (let* ((%array-1 (java-field "buffer"))
           (%index-2 (let* ((%old-3 (java-field "len")) (%new-4 (dex-add-int %old-3 1)))
                       (java-set-field "len" %new-4)
                       %old-3)))
      (dex-aput-byte %array-1 %index-2 (dex-int-to-byte b))))
  (:method "clear" "()V" () (:public) (java-set-field "len" 0))
  (:method "toByteArray" "()[B" () (:public)
    (java-return (dex-invoke-static "~Arrays;" "copyOf" "([BI)[B" (java-field "buffer") (java-field "len"))))
  (:method "byteAt" "(I)I" (i) (:public) (java-return (dex-aget-byte (java-field "buffer") i)))
  (:method "capacity" "()I" () (:public) (java-return (dex-array-length (java-field "buffer"))))
  (:get "length" "len")
  (:get "buffer" "buffer")
  (:set "setLength" "len" len)
  (:method "isEmpty" "()Z" () (:public) (java-return (b2i (dex-if-eqz (java-field "len")))))
  (:method "isFull" "()Z" () (:public)
    (java-return (b2i (dex-if-eq (java-field "len") (dex-array-length (java-field "buffer")))))))
(java-class "~EntityUtils;"
  (:super "~Object;" :access (:public :final) :source t)
  (:super-init "()V" () (:private :constructor))
  (:method "toByteArray" "(~HttpEntity;)[B" (entity) (:public :static)
    (when (dex-if-eqz entity)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "HTTP entity may not be null"))))
    (dex-try-with ((in (dex-invoke-interface entity "~HttpEntity;" "getContent" "()~InputStream;")))
      (progn
        (when (dex-if-eqz in) (java-return (dex-new-array "[B" 0)))
        (let ((out (java-new "Ljava/io/ByteArrayOutputStream;" "()V")))
          (dex-invoke-virtual in "~InputStream;" "transferTo" "(~OutputStream;)J" out)
          (java-return (dex-invoke-virtual out "Ljava/io/ByteArrayOutputStream;" "toByteArray" "()[B"))))))
  (:method "getContentCharSet" "(~HttpEntity;)~String;" (entity) (:public :static)
    (when (or
            (dex-if-eqz entity)
            (dex-if-eqz (dex-invoke-interface entity "~HttpEntity;" "getContentType" "()~Header;")))
      (java-return 0))
    (java-for-each (e "[~HeaderElement;" (dex-invoke-interface
                                           (dex-invoke-interface entity "~HttpEntity;" "getContentType"
                                             "()~Header;") "~Header;" "getElements" "()[~HeaderElement;"))
      (let ((p (dex-invoke-interface e "~HeaderElement;" "getParameterByName" "(~String;)~NameValuePair;"
                 (dex-const-string "charset"))))
        (when (dex-if-nez p) (java-return (dex-invoke-interface p "~NameValuePair;" "getValue" "()~String;")))))
    (java-return 0))
  (:method "toString" "(~HttpEntity;~String;)~String;" (entity default-charset) (:public :static)
    (let ((charset (java-static "getContentCharSet" entity)))
      (java-return (java-new "~String;" "([B~String;)V" (java-static "toByteArray" entity)
                     (if (dex-if-nez charset)
                       charset
                       (if (dex-if-nez default-charset) default-charset (dex-const-string "ISO-8859-1")))))))
  (:method "toString" "(~HttpEntity;)~String;" (entity) (:public :static)
    (java-return (dex-invoke-static :self "toString" "(~HttpEntity;~String;)~String;" entity 0))))
