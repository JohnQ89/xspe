;;;; android-net.lisp - Java classes of android-net, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/net/ConnectivityManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/net/ConnectivityManager.java")
  (:field "TYPE_MOBILE" "I" (:public :static :final) 0)
  (:field "TYPE_WIFI" "I" (:public :static :final) 1)
  (:field "TYPE_ETHERNET" "I" (:public :static :final) 9)
  (:field "CONNECTIVITY_ACTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.net.conn.CONNECTIVITY_CHANGE"))
  (:field "RESTRICT_BACKGROUND_STATUS_DISABLED" "I" (:public :static :final) 1)
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handler" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
  (:method "online" "()Z" () (:private :static)
    (java-return (dex-invoke-static "Lsnx/android/Network;" "online" "()Z")))
  (:method "getActiveNetwork" "()Landroid/net/Network;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-static :self "online" "()Z"))
                   (dex-sget-object "Landroid/net/Network;" "HOST" "Landroid/net/Network;")
                   0)))
  (:method "getActiveNetworkInfo" "()Landroid/net/NetworkInfo;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-static :self "online" "()Z"))
                   (java-new "Landroid/net/NetworkInfo;" "()V")
                   0)))
  (:method "getNetworkInfo" "(Landroid/net/Network;)Landroid/net/NetworkInfo;" (network) (:public)
    (java-return (if (dex-if-nez (dex-invoke-static :self "online" "()Z"))
                   (java-new "Landroid/net/NetworkInfo;" "()V")
                   0)))
  (:method "getNetworkInfo" "(I)Landroid/net/NetworkInfo;" (network-type) (:public)
    (java-return (if (and
                       (dex-if-nez (dex-invoke-static :self "online" "()Z"))
                       (dex-if-eq network-type (dex-sget :self "TYPE_ETHERNET" "I")))
                   (java-new "Landroid/net/NetworkInfo;" "()V")
                   0)))
  (:method "getAllNetworkInfo" "()[Landroid/net/NetworkInfo;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-static :self "online" "()Z"))
                   (java-array "[Landroid/net/NetworkInfo;" (java-new "Landroid/net/NetworkInfo;" "()V"))
                   (dex-new-array "[Landroid/net/NetworkInfo;" 0))))
  (:method "getAllNetworks" "()[Landroid/net/Network;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-static :self "online" "()Z"))
                   (java-array "[Landroid/net/Network;"
                     (dex-sget-object "Landroid/net/Network;" "HOST" "Landroid/net/Network;"))
                   (dex-new-array "[Landroid/net/Network;" 0))))
  (:method "getNetworkCapabilities" "(Landroid/net/Network;)Landroid/net/NetworkCapabilities;" (network)
      (:public)
    (java-return (if (and (dex-if-nez (dex-invoke-static :self "online" "()Z")) (dex-if-nez network))
                   (java-new "Landroid/net/NetworkCapabilities;" "()V")
                   0)))
  (:method "getLinkProperties" "(Landroid/net/Network;)Landroid/net/LinkProperties;" (network) (:public)
    (java-return (if (and (dex-if-nez (dex-invoke-static :self "online" "()Z")) (dex-if-nez network))
                   (java-new "Landroid/net/LinkProperties;" "()V")
                   0)))
  (:method "reportNetworkConnectivity" "(Landroid/net/Network;Z)V" (network has-connectivity) (:public))
  (:method "isActiveNetworkMetered" "()Z" () (:public) (java-return 0))
  (:method "getRestrictBackgroundStatus" "()I" () (:public)
    (java-return (dex-sget :self "RESTRICT_BACKGROUND_STATUS_DISABLED" "I")))
  (:method "bindProcessToNetwork" "(Landroid/net/Network;)Z" (network) (:public) (java-return 1))
  (:method "getBoundNetworkForProcess" "()Landroid/net/Network;" () (:public) (java-return 0))
  (:method "available" "(Landroid/net/ConnectivityManager$NetworkCallback;)V" (cb) (:private)
    (when (not (dex-if-nez (dex-invoke-static :self "online" "()Z"))) (java-return))
    (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$available$0" "(Landroid/net/ConnectivityManager$NetworkCallback;)V") cb)))
  (:method "registerNetworkCallback"
      "(Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager$NetworkCallback;)V"
      (request network-callback) (:public)
    (dex-invoke-direct this :self "available" "(Landroid/net/ConnectivityManager$NetworkCallback;)V"
      network-callback))
  (:method "registerNetworkCallback"
      "(Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V"
      (request network-callback handler) (:public)
    (dex-invoke-direct this :self "available" "(Landroid/net/ConnectivityManager$NetworkCallback;)V"
      network-callback))
  (:method "registerDefaultNetworkCallback" "(Landroid/net/ConnectivityManager$NetworkCallback;)V"
      (network-callback) (:public)
    (dex-invoke-direct this :self "available" "(Landroid/net/ConnectivityManager$NetworkCallback;)V"
      network-callback))
  (:method "registerDefaultNetworkCallback"
      "(Landroid/net/ConnectivityManager$NetworkCallback;Landroid/os/Handler;)V" (network-callback handler)
      (:public)
    (dex-invoke-direct this :self "available" "(Landroid/net/ConnectivityManager$NetworkCallback;)V"
      network-callback))
  (:method "requestNetwork" "(Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager$NetworkCallback;)V"
      (request network-callback) (:public)
    (dex-invoke-direct this :self "available" "(Landroid/net/ConnectivityManager$NetworkCallback;)V"
      network-callback))
  (:method "unregisterNetworkCallback" "(Landroid/net/ConnectivityManager$NetworkCallback;)V"
      (network-callback) (:public))
  (:method "lambda$available$0" "(Landroid/net/ConnectivityManager$NetworkCallback;)V" (cb)
      (:private :static :synthetic)
    (dex-invoke-virtual cb "Landroid/net/ConnectivityManager$NetworkCallback;" "onAvailable"
      "(Landroid/net/Network;)V" (dex-sget-object "Landroid/net/Network;" "HOST" "Landroid/net/Network;"))
    (dex-invoke-virtual cb "Landroid/net/ConnectivityManager$NetworkCallback;" "onCapabilitiesChanged"
      "(Landroid/net/Network;Landroid/net/NetworkCapabilities;)V"
      (dex-sget-object "Landroid/net/Network;" "HOST" "Landroid/net/Network;")
      (java-new "Landroid/net/NetworkCapabilities;" "()V"))))
(java-class "Landroid/net/ConnectivityManager$NetworkCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/net/ConnectivityManager.java"
    :outer "Landroid/net/ConnectivityManager;")
  (:field "FLAG_INCLUDE_LOCATION_INFO" "I" (:public :static :final) 1)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(I)V" (flags) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onPreCheck" "(Landroid/net/Network;)V" (network) (:public))
  (:method "onAvailable" "(Landroid/net/Network;)V" (network) (:public))
  (:method "onLosing" "(Landroid/net/Network;I)V" (network max-ms-to-live) (:public))
  (:method "onLost" "(Landroid/net/Network;)V" (network) (:public))
  (:method "onUnavailable" "()V" () (:public))
  (:method "onCapabilitiesChanged" "(Landroid/net/Network;Landroid/net/NetworkCapabilities;)V"
      (network network-capabilities) (:public))
  (:method "onLinkPropertiesChanged" "(Landroid/net/Network;Landroid/net/LinkProperties;)V"
      (network link-properties) (:public))
  (:method "onBlockedStatusChanged" "(Landroid/net/Network;Z)V" (network blocked) (:public)))
(java-class "Landroid/net/DnsResolver;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/net/DnsResolver.java")
  (:field "CLASS_IN" "I" (:public :static :final) 1)
  (:field "TYPE_A" "I" (:public :static :final) 1)
  (:field "TYPE_AAAA" "I" (:public :static :final) 28)
  (:field "FLAG_EMPTY" "I" (:public :static :final) 0)
  (:field "FLAG_NO_RETRY" "I" (:public :static :final) 1)
  (:field "FLAG_NO_CACHE_STORE" "I" (:public :static :final) 2)
  (:field "FLAG_NO_CACHE_LOOKUP" "I" (:public :static :final) 4)
  (:field "ERROR_PARSE" "I" (:public :static :final) 0)
  (:field "ERROR_SYSTEM" "I" (:public :static :final) 1)
  (:field "INSTANCE" "Landroid/net/DnsResolver;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/net/DnsResolver;" () (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "query"
      "(Landroid/net/Network;Ljava/lang/String;ILjava/util/concurrent/Executor;Landroid/os/CancellationSignal;Landroid/net/DnsResolver$Callback;)V"
      (network domain flags executor cancellation-signal callback) (:public)
    (dex-invoke-static :self "lookup"
      "(Ljava/lang/String;ILjava/util/concurrent/Executor;Landroid/net/DnsResolver$Callback;)V" domain -1
      executor callback))
  (:method "query"
      "(Landroid/net/Network;Ljava/lang/String;IILjava/util/concurrent/Executor;Landroid/os/CancellationSignal;Landroid/net/DnsResolver$Callback;)V"
      (network domain ns-type flags executor cancellation-signal callback) (:public)
    (dex-invoke-static :self "lookup"
      "(Ljava/lang/String;ILjava/util/concurrent/Executor;Landroid/net/DnsResolver$Callback;)V" domain ns-type
      executor callback))
  (:method "lookup" "(Ljava/lang/String;ILjava/util/concurrent/Executor;Landroid/net/DnsResolver$Callback;)V"
      (domain type executor callback) (:private :static)
    (dex-invoke-virtual
      (java-new "Ljava/lang/Thread;" "(Ljava/lang/Runnable;Ljava/lang/String;)V"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-static :self "lambda$lookup$0"
            "(Ljava/lang/String;ILjava/util/concurrent/Executor;Landroid/net/DnsResolver$Callback;)V") domain
          type executor callback) (dex-const-string "DnsResolver")) "Ljava/lang/Thread;" "start" "()V"))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V")))
  (:method "lambda$static$1" "(Landroid/net/DnsResolver$Callback;Ljava/util/ArrayList;)V" (callback out)
      (:private :static :synthetic)
    (dex-invoke-interface callback "Landroid/net/DnsResolver$Callback;" "onAnswer" "(Ljava/lang/Object;I)V"
      out 0))
  (:method "lambda$static$2" "(Landroid/net/DnsResolver$Callback;Ljava/io/IOException;)V" (callback e)
      (:private :static :synthetic)
    (dex-invoke-interface callback "Landroid/net/DnsResolver$Callback;" "onError"
      "(Landroid/net/DnsResolver$DnsException;)V"
      (java-new "Landroid/net/DnsResolver$DnsException;" "(ILjava/lang/Throwable;)V"
        (dex-sget :self "ERROR_SYSTEM" "I") e)))
  (:method "lambda$lookup$0"
      "(Ljava/lang/String;ILjava/util/concurrent/Executor;Landroid/net/DnsResolver$Callback;)V"
      (domain type executor callback) (:private :static :synthetic)
    (dex-try
      (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
        (java-for-each (a "[Ljava/net/InetAddress;"
                         (dex-invoke-static "Ljava/net/InetAddress;" "getAllByName"
                           "(Ljava/lang/String;)[Ljava/net/InetAddress;" domain))
          (let ((v6 (b2i (dex-if-nez (dex-instance-of a "Ljava/net/Inet6Address;")))))
            (when (or
                    (dex-if-eq type -1)
                    (dex-if-eq (b2i (dex-if-eq type (dex-sget :self "TYPE_AAAA" "I"))) v6))
              (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" a))))
        (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-static :self "lambda$static$1"
              "(Landroid/net/DnsResolver$Callback;Ljava/util/ArrayList;)V") callback out)))
      (:catch ("Ljava/io/IOException;") e
        (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-static :self "lambda$static$2"
              "(Landroid/net/DnsResolver$Callback;Ljava/io/IOException;)V") callback e))))))
(java-class "Landroid/net/DnsResolver$Callback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/net/DnsResolver.java" :outer "Landroid/net/DnsResolver;")
  (:method "onAnswer" "(Ljava/lang/Object;I)V" (answer rcode) (:public :abstract))
  (:method "onError" "(Landroid/net/DnsResolver$DnsException;)V" (error) (:public :abstract)))
(java-class "Landroid/net/DnsResolver$DnsException;"
  (:super "Ljava/lang/Exception;" :access (:public :static) :source "android/net/DnsResolver.java"
    :outer "Landroid/net/DnsResolver;")
  (:field "code" "I" (:public :final))
  (:method "<init>" "(ILjava/lang/Throwable;)V" (code cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/Throwable;)V" cause)
    (java-set-field "code" "I" code)))
(java-class "Landroid/net/InetAddresses;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/net/InetAddresses.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isNumericAddress" "(Ljava/lang/String;)Z" (address) (:public :static)
    (when (or
            (dex-if-eqz address)
            (dex-if-nez (dex-invoke-virtual address "Ljava/lang/String;" "isEmpty" "()Z")))
      (java-return 0))
    (when (dex-if-gez (dex-invoke-virtual address "Ljava/lang/String;" "indexOf" "(I)I" 58))
      (let ((a (if (and
                     (dex-if-nez (dex-invoke-virtual address "Ljava/lang/String;" "startsWith"
                                   "(Ljava/lang/String;)Z" (dex-const-string "[")))
                     (dex-if-nez (dex-invoke-virtual address "Ljava/lang/String;" "endsWith"
                                   "(Ljava/lang/String;)Z" (dex-const-string "]"))))
                 (dex-invoke-virtual address "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 1
                   (dex-sub-int (dex-invoke-virtual address "Ljava/lang/String;" "length" "()I") 1))
                 address)))
        (when (not (dex-if-nez (dex-invoke-virtual a "Ljava/lang/String;" "matches" "(Ljava/lang/String;)Z"
                                 (dex-const-string "[0-9A-Fa-f:.%a-zA-Z_]+"))))
          (java-return 0))
        (dex-try
          (java-return (b2i (dex-if-nez (dex-instance-of
                                          (dex-invoke-static "Ljava/net/InetAddress;" "getByName"
                                            "(Ljava/lang/String;)Ljava/net/InetAddress;" a)
                                          "Ljava/net/Inet6Address;"))))
          (:catch ("Ljava/net/UnknownHostException;") e (java-return 0)))))
    (let ((parts (dex-invoke-virtual address "Ljava/lang/String;" "split"
                   "(Ljava/lang/String;I)[Ljava/lang/String;" (dex-const-string "\\.") -1)))
      (when (dex-if-ne (dex-array-length parts) 4) (java-return 0))
      (java-for-each (p "[Ljava/lang/String;" parts)
        (when (or
                (or
                  (or
                    (dex-if-nez (dex-invoke-virtual p "Ljava/lang/String;" "isEmpty" "()Z"))
                    (dex-if-gt (dex-invoke-virtual p "Ljava/lang/String;" "length" "()I") 3))
                  (not (dex-if-nez (dex-invoke-interface
                                     (dex-invoke-virtual p "Ljava/lang/String;" "chars"
                                       "()Ljava/util/stream/IntStream;") "Ljava/util/stream/IntStream;"
                                     "allMatch" "(Ljava/util/function/IntPredicate;)Z"
                                     (dex-invoke-custom "Ljava/util/function/IntPredicate;" "test" "(I)Z"
                                       (:invoke-static "Ljava/lang/Character;" "isDigit" "(I)Z"))))))
                (dex-if-gt (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I" p) 255))
          (java-return 0)))
      (java-return 1)))
  (:method "parseNumericAddress" "(Ljava/lang/String;)Ljava/net/InetAddress;" (address) (:public :static)
    (when (not (dex-if-nez (dex-invoke-static :self "isNumericAddress" "(Ljava/lang/String;)Z" address)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Not a numeric address: " ("Ljava/lang/String;" address)))))
    (dex-try
      (let ((a (if (dex-if-nez (dex-invoke-virtual address "Ljava/lang/String;" "startsWith"
                                 "(Ljava/lang/String;)Z" (dex-const-string "[")))
                 (dex-invoke-virtual address "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 1
                   (dex-sub-int (dex-invoke-virtual address "Ljava/lang/String;" "length" "()I") 1))
                 address)))
        (java-return (dex-invoke-static "Ljava/net/InetAddress;" "getByName"
                       "(Ljava/lang/String;)Ljava/net/InetAddress;" a)))
      (:catch ("Ljava/net/UnknownHostException;") e
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;"
                     "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                     (java-string "Not a numeric address: " ("Ljava/lang/String;" address)) e))))))
(java-class "Landroid/net/LinkProperties;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/net/LinkProperties.java")
  (:field "dnsServers" "Ljava/util/List;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "dnsServers" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-try
      (java-for-each (line "Ljava/util/List;" (dex-invoke-static "Ljava/nio/file/Files;" "readAllLines"
                                                "(Ljava/nio/file/Path;)Ljava/util/List;"
                                                (dex-invoke-static "Ljava/nio/file/Path;" "of"
                                                  "(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;"
                                                  (dex-const-string "/etc/resolv.conf")
                                                  (java-array "[Ljava/lang/String;"))))
        (let ((f (dex-invoke-virtual
                   (dex-invoke-virtual line "Ljava/lang/String;" "trim" "()Ljava/lang/String;")
                   "Ljava/lang/String;" "split" "(Ljava/lang/String;)[Ljava/lang/String;"
                   (dex-const-string "\\s+"))))
          (when (and
                  (and
                    (dex-if-ge (dex-array-length f) 2)
                    (dex-if-nez (dex-invoke-virtual (dex-aget-object f 0) "Ljava/lang/String;" "equals"
                                  "(Ljava/lang/Object;)Z" (dex-const-string "nameserver"))))
                  (dex-if-nez (dex-invoke-virtual (dex-aget-object f 1) "Ljava/lang/String;" "matches"
                                "(Ljava/lang/String;)Z" (dex-const-string "[0-9a-fA-F.:]+"))))
            (dex-invoke-interface (java-field "dnsServers" "Ljava/util/List;") "Ljava/util/List;" "add"
              "(Ljava/lang/Object;)Z"
              (dex-invoke-static "Ljava/net/InetAddress;" "getByName"
                "(Ljava/lang/String;)Ljava/net/InetAddress;" (dex-aget-object f 1))))))
      (:catch ("Ljava/io/IOException;" "Ljava/lang/RuntimeException;") e)))
  (:method "getInterfaceName" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "eth0")))
  (:method "getDnsServers" "()Ljava/util/List;" () (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                   (java-field "dnsServers" "Ljava/util/List;"))))
  (:method "isPrivateDnsActive" "()Z" () (:public) (java-return 0))
  (:method "getPrivateDnsServerName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getDomains" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getMtu" "()I" () (:public) (java-return 0))
  (:method "getDhcpServerAddress" "()Ljava/net/Inet4Address;" () (:public) (java-return 0))
  (:method "isWakeOnLanSupported" "()Z" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/net/LinkProperties$1;" "()V"))))
(java-class "Landroid/net/LinkProperties$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/net/LinkProperties.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/net/LinkProperties;" (in) (:public)
    (java-return (dex-check-cast "Landroid/net/LinkProperties;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/net/LinkProperties;" (size) (:public)
    (java-return (dex-new-array "[Landroid/net/LinkProperties;" size))))
(java-class "Landroid/net/Network;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/net/Network.java")
  (:field "HOST" "Landroid/net/Network;" (:public :static :final))
  (:field "netId" "I" (:private :final))
  (:method "<init>" "(I)V" (net-id) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "netId" "I" net-id))
  (:method "getAllByName" "(Ljava/lang/String;)[Ljava/net/InetAddress;" (host) (:public)
    (java-return (dex-invoke-static "Ljava/net/InetAddress;" "getAllByName"
                   "(Ljava/lang/String;)[Ljava/net/InetAddress;" host)))
  (:method "getByName" "(Ljava/lang/String;)Ljava/net/InetAddress;" (host) (:public)
    (java-return (dex-invoke-static "Ljava/net/InetAddress;" "getByName"
                   "(Ljava/lang/String;)Ljava/net/InetAddress;" host)))
  (:method "openConnection" "(Ljava/net/URL;)Ljava/net/URLConnection;" (url) (:public)
    (java-return (dex-invoke-virtual url "Ljava/net/URL;" "openConnection" "()Ljava/net/URLConnection;")))
  (:method "getNetworkHandle" "()J" () (:public) (java-return (dex-int-to-long (java-field "netId" "I"))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((n 0))
      (block method
        (java-return (b2i (and
                            (java-instance n :self o)
                            (dex-if-eq (dex-iget n :self "netId" "I") (java-field "netId" "I"))))))))
  (:method "hashCode" "()I" () (:public) (java-return (java-field "netId" "I")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Ljava/lang/Integer;" "toString" "(I)Ljava/lang/String;"
                   (java-field "netId" "I"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "netId" "I")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "HOST" :self (java-new :self "(I)V" 100))))
(java-class "Landroid/net/NetworkCapabilities;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/net/NetworkCapabilities.java")
  (:field "NET_CAPABILITY_MMS" "I" (:public :static :final) 0)
  (:field "NET_CAPABILITY_NOT_METERED" "I" (:public :static :final) 11)
  (:field "NET_CAPABILITY_INTERNET" "I" (:public :static :final) 12)
  (:field "NET_CAPABILITY_NOT_RESTRICTED" "I" (:public :static :final) 13)
  (:field "NET_CAPABILITY_TRUSTED" "I" (:public :static :final) 14)
  (:field "NET_CAPABILITY_NOT_VPN" "I" (:public :static :final) 15)
  (:field "NET_CAPABILITY_VALIDATED" "I" (:public :static :final) 16)
  (:field "NET_CAPABILITY_CAPTIVE_PORTAL" "I" (:public :static :final) 17)
  (:field "NET_CAPABILITY_NOT_ROAMING" "I" (:public :static :final) 18)
  (:field "NET_CAPABILITY_FOREGROUND" "I" (:public :static :final) 19)
  (:field "NET_CAPABILITY_NOT_CONGESTED" "I" (:public :static :final) 20)
  (:field "NET_CAPABILITY_NOT_SUSPENDED" "I" (:public :static :final) 21)
  (:field "NET_CAPABILITY_TEMPORARILY_NOT_METERED" "I" (:public :static :final) 25)
  (:field "TRANSPORT_CELLULAR" "I" (:public :static :final) 0)
  (:field "TRANSPORT_WIFI" "I" (:public :static :final) 1)
  (:field "TRANSPORT_BLUETOOTH" "I" (:public :static :final) 2)
  (:field "TRANSPORT_ETHERNET" "I" (:public :static :final) 3)
  (:field "TRANSPORT_VPN" "I" (:public :static :final) 4)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Landroid/net/NetworkCapabilities;)V" (nc) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "hasCapability" "(I)Z" (capability) (:public)
    (java-return (b2i (or
                        (or
                          (or
                            (or
                              (or
                                (or
                                  (or
                                    (or
                                      (or
                                        (dex-if-eq capability (dex-sget :self "NET_CAPABILITY_INTERNET" "I"))
                                        (dex-if-eq capability (dex-sget :self "NET_CAPABILITY_VALIDATED" "I")))
                                      (dex-if-eq capability (dex-sget :self "NET_CAPABILITY_NOT_METERED" "I")))
                                    (dex-if-eq capability (dex-sget :self "NET_CAPABILITY_NOT_RESTRICTED" "I")))
                                  (dex-if-eq capability (dex-sget :self "NET_CAPABILITY_TRUSTED" "I")))
                                (dex-if-eq capability (dex-sget :self "NET_CAPABILITY_NOT_VPN" "I")))
                              (dex-if-eq capability (dex-sget :self "NET_CAPABILITY_NOT_ROAMING" "I")))
                            (dex-if-eq capability (dex-sget :self "NET_CAPABILITY_FOREGROUND" "I")))
                          (dex-if-eq capability (dex-sget :self "NET_CAPABILITY_NOT_CONGESTED" "I")))
                        (dex-if-eq capability (dex-sget :self "NET_CAPABILITY_NOT_SUSPENDED" "I"))))))
  (:method "hasTransport" "(I)Z" (transport-type) (:public)
    (java-return (b2i (dex-if-eq transport-type (dex-sget :self "TRANSPORT_ETHERNET" "I")))))
  (:method "getCapabilities" "()[I" () (:public)
    (java-return (java-array "[I" (dex-sget :self "NET_CAPABILITY_INTERNET" "I")
                   (dex-sget :self "NET_CAPABILITY_VALIDATED" "I")
                   (dex-sget :self "NET_CAPABILITY_NOT_METERED" "I"))))
  (:method "getTransportInfo" "()Landroid/net/TransportInfo;" () (:public) (java-return 0))
  (:method "getLinkDownstreamBandwidthKbps" "()I" () (:public) (java-return 1000000))
  (:method "getLinkUpstreamBandwidthKbps" "()I" () (:public) (java-return 1000000))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)))
(java-class "Landroid/net/NetworkInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/net/NetworkInfo.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isConnected" "()Z" () (:public) (java-return 1))
  (:method "isConnectedOrConnecting" "()Z" () (:public) (java-return 1))
  (:method "isAvailable" "()Z" () (:public) (java-return 1))
  (:method "isRoaming" "()Z" () (:public) (java-return 0))
  (:method "getType" "()I" () (:public)
    (java-return (dex-sget "Landroid/net/ConnectivityManager;" "TYPE_ETHERNET" "I")))
  (:method "getSubtype" "()I" () (:public) (java-return 0))
  (:method "getSubtypeName" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "")))
  (:method "getExtraInfo" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "isFailover" "()Z" () (:public) (java-return 0))
  (:method "getDetailedState" "()Landroid/net/NetworkInfo$DetailedState;" () (:public)
    (java-return (dex-sget-object "Landroid/net/NetworkInfo$DetailedState;" "CONNECTED"
                   "Landroid/net/NetworkInfo$DetailedState;")))
  (:method "getTypeName" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "ETHERNET")))
  (:method "getState" "()Landroid/net/NetworkInfo$State;" () (:public)
    (java-return (dex-sget-object "Landroid/net/NetworkInfo$State;" "CONNECTED"
                   "Landroid/net/NetworkInfo$State;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)))
(java-class "Landroid/net/NetworkInfo$State;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/net/NetworkInfo.java"
    :outer "Landroid/net/NetworkInfo;")
  (:field "CONNECTING" "Landroid/net/NetworkInfo$State;" (:public :static :final :enum))
  (:field "CONNECTED" "Landroid/net/NetworkInfo$State;" (:public :static :final :enum))
  (:field "SUSPENDED" "Landroid/net/NetworkInfo$State;" (:public :static :final :enum))
  (:field "DISCONNECTING" "Landroid/net/NetworkInfo$State;" (:public :static :final :enum))
  (:field "DISCONNECTED" "Landroid/net/NetworkInfo$State;" (:public :static :final :enum))
  (:field "UNKNOWN" "Landroid/net/NetworkInfo$State;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/net/NetworkInfo$State;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/net/NetworkInfo$State;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/net/NetworkInfo$State;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/net/NetworkInfo$State;")
        "[Landroid/net/NetworkInfo$State;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/net/NetworkInfo$State;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CONNECTING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CONNECTING") 0))
    (dex-sput-object :self "CONNECTED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CONNECTED") 1))
    (dex-sput-object :self "SUSPENDED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "SUSPENDED") 2))
    (dex-sput-object :self "DISCONNECTING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "DISCONNECTING") 3))
    (dex-sput-object :self "DISCONNECTED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "DISCONNECTED") 4))
    (dex-sput-object :self "UNKNOWN"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "UNKNOWN") 5))
    (let ((%values (dex-new-array "[Landroid/net/NetworkInfo$State;" 6)))
      (dex-aput-object %values 0 (dex-sget-object :self "CONNECTING" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "CONNECTED" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "SUSPENDED" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "DISCONNECTING" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "DISCONNECTED" :self))
      (dex-aput-object %values 5 (dex-sget-object :self "UNKNOWN" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/net/NetworkInfo$State;" %values))))
(java-class "Landroid/net/NetworkInfo$DetailedState;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/net/NetworkInfo.java"
    :outer "Landroid/net/NetworkInfo;")
  (:field "IDLE" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "SCANNING" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "CONNECTING" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "AUTHENTICATING" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "OBTAINING_IPADDR" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "CONNECTED" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "SUSPENDED" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "DISCONNECTING" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "DISCONNECTED" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "FAILED" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "BLOCKED" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "VERIFYING_POOR_LINK" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "CAPTIVE_PORTAL_CHECK" "Landroid/net/NetworkInfo$DetailedState;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/net/NetworkInfo$DetailedState;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/net/NetworkInfo$DetailedState;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/net/NetworkInfo$DetailedState;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/net/NetworkInfo$DetailedState;")
        "[Landroid/net/NetworkInfo$DetailedState;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/net/NetworkInfo$DetailedState;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "IDLE" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "IDLE") 0))
    (dex-sput-object :self "SCANNING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "SCANNING") 1))
    (dex-sput-object :self "CONNECTING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CONNECTING") 2))
    (dex-sput-object :self "AUTHENTICATING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "AUTHENTICATING") 3))
    (dex-sput-object :self "OBTAINING_IPADDR"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "OBTAINING_IPADDR") 4))
    (dex-sput-object :self "CONNECTED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CONNECTED") 5))
    (dex-sput-object :self "SUSPENDED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "SUSPENDED") 6))
    (dex-sput-object :self "DISCONNECTING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "DISCONNECTING") 7))
    (dex-sput-object :self "DISCONNECTED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "DISCONNECTED") 8))
    (dex-sput-object :self "FAILED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "FAILED") 9))
    (dex-sput-object :self "BLOCKED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "BLOCKED") 10))
    (dex-sput-object :self "VERIFYING_POOR_LINK"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "VERIFYING_POOR_LINK") 11))
    (dex-sput-object :self "CAPTIVE_PORTAL_CHECK"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CAPTIVE_PORTAL_CHECK") 12))
    (let ((%values (dex-new-array "[Landroid/net/NetworkInfo$DetailedState;" 13)))
      (dex-aput-object %values 0 (dex-sget-object :self "IDLE" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "SCANNING" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "CONNECTING" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "AUTHENTICATING" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "OBTAINING_IPADDR" :self))
      (dex-aput-object %values 5 (dex-sget-object :self "CONNECTED" :self))
      (dex-aput-object %values 6 (dex-sget-object :self "SUSPENDED" :self))
      (dex-aput-object %values 7 (dex-sget-object :self "DISCONNECTING" :self))
      (dex-aput-object %values 8 (dex-sget-object :self "DISCONNECTED" :self))
      (dex-aput-object %values 9 (dex-sget-object :self "FAILED" :self))
      (dex-aput-object %values 10 (dex-sget-object :self "BLOCKED" :self))
      (dex-aput-object %values 11 (dex-sget-object :self "VERIFYING_POOR_LINK" :self))
      (dex-aput-object %values 12 (dex-sget-object :self "CAPTIVE_PORTAL_CHECK" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/net/NetworkInfo$DetailedState;" %values))))
(java-class "Landroid/net/NetworkRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/net/NetworkRequest.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "hasCapability" "(I)Z" (capability) (:public) (java-return 1))
  (:method "hasTransport" "(I)Z" (transport-type) (:public) (java-return 0))
  (:method "getCapabilities" "()[I" () (:public) (java-return (dex-new-array "[I" 0)))
  (:method "getTransportTypes" "()[I" () (:public) (java-return (dex-new-array "[I" 0)))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)))
(java-class "Landroid/net/NetworkRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/net/NetworkRequest.java"
    :outer "Landroid/net/NetworkRequest;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "addCapability" "(I)Landroid/net/NetworkRequest$Builder;" (capability) (:public)
    (java-return this))
  (:method "removeCapability" "(I)Landroid/net/NetworkRequest$Builder;" (capability) (:public)
    (java-return this))
  (:method "addTransportType" "(I)Landroid/net/NetworkRequest$Builder;" (transport-type) (:public)
    (java-return this))
  (:method "removeTransportType" "(I)Landroid/net/NetworkRequest$Builder;" (transport-type) (:public)
    (java-return this))
  (:method "clearCapabilities" "()Landroid/net/NetworkRequest$Builder;" () (:public) (java-return this))
  (:method "setIncludeOtherUidNetworks" "(Z)Landroid/net/NetworkRequest$Builder;" (include) (:public)
    (java-return this))
  (:method "build" "()Landroid/net/NetworkRequest;" () (:public)
    (java-return (java-new "Landroid/net/NetworkRequest;" "()V"))))
(java-class "Landroid/net/TrafficStats;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/net/TrafficStats.java")
  (:field "UNSUPPORTED" "J" (:public :static :final) -1)
  (:field "tag" "Ljava/lang/ThreadLocal;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setThreadStatsTag" "(I)V" (t%) (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "tag" "Ljava/lang/ThreadLocal;") "Ljava/lang/ThreadLocal;"
      "set" "(Ljava/lang/Object;)V"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" t%)))
  (:method "getAndSetThreadStatsTag" "(I)I" (t%) (:public :static)
    (let ((old (dex-invoke-virtual
                 (dex-check-cast "Ljava/lang/Integer;"
                   (dex-invoke-virtual (dex-sget-object :self "tag" "Ljava/lang/ThreadLocal;")
                     "Ljava/lang/ThreadLocal;" "get" "()Ljava/lang/Object;")) "Ljava/lang/Integer;" "intValue"
                 "()I")))
      (dex-invoke-virtual (dex-sget-object :self "tag" "Ljava/lang/ThreadLocal;") "Ljava/lang/ThreadLocal;"
        "set" "(Ljava/lang/Object;)V"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" t%))
      (java-return old)))
  (:method "getThreadStatsTag" "()I" () (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Integer;"
                     (dex-invoke-virtual (dex-sget-object :self "tag" "Ljava/lang/ThreadLocal;")
                       "Ljava/lang/ThreadLocal;" "get" "()Ljava/lang/Object;")) "Ljava/lang/Integer;"
                   "intValue" "()I")))
  (:method "clearThreadStatsTag" "()V" () (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "tag" "Ljava/lang/ThreadLocal;") "Ljava/lang/ThreadLocal;"
      "set" "(Ljava/lang/Object;)V"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" -1)))
  (:method "tagSocket" "(Ljava/net/Socket;)V" (socket) (:public :static))
  (:method "untagSocket" "(Ljava/net/Socket;)V" (socket) (:public :static))
  (:method "tagDatagramSocket" "(Ljava/net/DatagramSocket;)V" (socket) (:public :static))
  (:method "untagDatagramSocket" "(Ljava/net/DatagramSocket;)V" (socket) (:public :static))
  (:method "incrementOperationCount" "(I)V" (operation-count) (:public :static))
  (:method "incrementOperationCount" "(II)V" (tag operation-count) (:public :static))
  (:method "getMobileRxBytes" "()J" () (:public :static)
    (java-return (dex-sget-wide :self "UNSUPPORTED" "J")))
  (:method "getMobileTxBytes" "()J" () (:public :static)
    (java-return (dex-sget-wide :self "UNSUPPORTED" "J")))
  (:method "getTotalRxBytes" "()J" () (:public :static) (java-return (dex-sget-wide :self "UNSUPPORTED" "J")))
  (:method "getTotalTxBytes" "()J" () (:public :static) (java-return (dex-sget-wide :self "UNSUPPORTED" "J")))
  (:method "getUidRxBytes" "(I)J" (uid) (:public :static)
    (java-return (dex-sget-wide :self "UNSUPPORTED" "J")))
  (:method "getUidTxBytes" "(I)J" (uid) (:public :static)
    (java-return (dex-sget-wide :self "UNSUPPORTED" "J")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "tag" "Ljava/lang/ThreadLocal;"
      (dex-invoke-static "Ljava/lang/ThreadLocal;" "withInitial"
        "(Ljava/util/function/Supplier;)Ljava/lang/ThreadLocal;"
        (dex-invoke-custom "Ljava/util/function/Supplier;" "get" "()Ljava/lang/Object;"
          (:invoke-static :self "lambda$static$0" "()Ljava/lang/Integer;")))))
  (:method "lambda$static$0" "()Ljava/lang/Integer;" () (:private :static :synthetic)
    (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" -1))))
(java-class "Landroid/net/TransportInfo;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/net/TransportInfo.java"))
(java-class "Landroid/net/Uri;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;" "Ljava/lang/Comparable;")
    :access (:public :abstract) :source "android/net/Uri.java")
  (:field "EMPTY" "Landroid/net/Uri;" (:public :static :final))
  (:field "HEX" "Ljava/lang/String;" (:private :static :final) (dex-const-string "0123456789ABCDEF"))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "parse" "(Ljava/lang/String;)Landroid/net/Uri;" (uri-string) (:public :static)
    (java-return (java-new "Landroid/net/Uri$StringUri;" "(Ljava/lang/String;)V" uri-string)))
  (:method "fromFile" "(Ljava/io/File;)Landroid/net/Uri;" (file) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual (java-new "Landroid/net/Uri$Builder;" "()V")
                         "Landroid/net/Uri$Builder;" "scheme" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                         (dex-const-string "file")) "Landroid/net/Uri$Builder;" "authority"
                       "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string ""))
                     "Landroid/net/Uri$Builder;" "path" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                     (dex-invoke-virtual file "Ljava/io/File;" "getAbsolutePath" "()Ljava/lang/String;"))
                   "Landroid/net/Uri$Builder;" "build" "()Landroid/net/Uri;")))
  (:method "fromParts" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;"
      (scheme ssp fragment) (:public :static)
    (java-return (java-new "Landroid/net/Uri$StringUri;" "(Ljava/lang/String;)V"
                   (java-string ("Ljava/lang/String;" scheme) ":"
                     ("Ljava/lang/String;" (dex-invoke-static :self "encode"
                                             "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" ssp
                                             (dex-const-string "/@:?")))
                     ("Ljava/lang/String;" (if (dex-if-nez fragment)
                                             (java-string "#" ("Ljava/lang/String;" (dex-invoke-static
                                                                                      :self "encode"
                                                                                      "(Ljava/lang/String;)Ljava/lang/String;"
                                                                                      fragment)))
                                             (dex-const-string "")))))))
  (:method "withAppendedPath" "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;" (base-uri path-segment)
      (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual base-uri :self "buildUpon" "()Landroid/net/Uri$Builder;")
                     "Landroid/net/Uri$Builder;" "appendEncodedPath"
                     "(Ljava/lang/String;)Landroid/net/Uri$Builder;" path-segment) "Landroid/net/Uri$Builder;"
                   "build" "()Landroid/net/Uri;")))
  (:method "isHierarchical" "()Z" () (:public :abstract))
  (:method "isOpaque" "()Z" () (:public)
    (java-return (b2i (not (dex-if-nez (dex-invoke-virtual this :self "isHierarchical" "()Z"))))))
  (:method "isRelative" "()Z" () (:public)
    (java-return (b2i (dex-if-eqz (dex-invoke-virtual this :self "getScheme" "()Ljava/lang/String;")))))
  (:method "isAbsolute" "()Z" () (:public)
    (java-return (b2i (not (dex-if-nez (dex-invoke-virtual this :self "isRelative" "()Z"))))))
  (:method "getScheme" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getSchemeSpecificPart" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getEncodedSchemeSpecificPart" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getAuthority" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getEncodedAuthority" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getUserInfo" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getEncodedUserInfo" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getHost" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getPort" "()I" () (:public :abstract))
  (:method "getPath" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getEncodedPath" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getQuery" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getEncodedQuery" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getFragment" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getEncodedFragment" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getPathSegments" "()Ljava/util/List;" () (:public :abstract))
  (:method "getLastPathSegment" "()Ljava/lang/String;" () (:public :abstract))
  (:method "buildUpon" "()Landroid/net/Uri$Builder;" () (:public :abstract))
  (:method "getQueryParameterNames" "()Ljava/util/Set;" () (:public)
    (let ((q (dex-invoke-virtual this :self "getEncodedQuery" "()Ljava/lang/String;")))
      (when (dex-if-eqz q)
        (java-return (dex-invoke-static "Ljava/util/Collections;" "emptySet" "()Ljava/util/Set;")))
      (let ((names (java-new "Ljava/util/LinkedHashSet;" "()V")))
        (java-for-each (part "[Ljava/lang/String;"
                         (dex-invoke-virtual q "Ljava/lang/String;" "split"
                           "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string "&")))
          (let ((eq (dex-invoke-virtual part "Ljava/lang/String;" "indexOf" "(I)I" 61)))
            (dex-invoke-virtual names "Ljava/util/LinkedHashSet;" "add" "(Ljava/lang/Object;)Z"
              (dex-invoke-static :self "decode" "(Ljava/lang/String;)Ljava/lang/String;"
                (if (dex-if-gez eq)
                  (dex-invoke-virtual part "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0 eq)
                  part)))))
        (java-return (dex-invoke-static "Ljava/util/Collections;" "unmodifiableSet"
                       "(Ljava/util/Set;)Ljava/util/Set;" names)))))
  (:method "getQueryParameters" "(Ljava/lang/String;)Ljava/util/List;" (key) (:public)
    (let ((q (dex-invoke-virtual this :self "getEncodedQuery" "()Ljava/lang/String;")))
      (when (dex-if-eqz q)
        (java-return (dex-invoke-static "Ljava/util/Collections;" "emptyList" "()Ljava/util/List;")))
      (let ((values (java-new "Ljava/util/ArrayList;" "()V")))
        (java-for-each (part "[Ljava/lang/String;"
                         (dex-invoke-virtual q "Ljava/lang/String;" "split"
                           "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string "&")))
          (let ((eq (dex-invoke-virtual part "Ljava/lang/String;" "indexOf" "(I)I" 61)))
            (when (dex-if-nez (dex-invoke-virtual
                                (dex-invoke-static :self "decode" "(Ljava/lang/String;)Ljava/lang/String;"
                                  (if (dex-if-gez eq)
                                    (dex-invoke-virtual part "Ljava/lang/String;" "substring"
                                      "(II)Ljava/lang/String;" 0 eq)
                                    part)) "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" key))
              (dex-invoke-virtual values "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                (if (dex-if-gez eq)
                  (dex-invoke-static :self "decode" "(Ljava/lang/String;)Ljava/lang/String;"
                    (dex-invoke-virtual
                      (dex-invoke-virtual part "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                        (dex-add-int eq 1)) "Ljava/lang/String;" "replace" "(CC)Ljava/lang/String;" 43 32))
                  (dex-const-string ""))))))
        (java-return values))))
  (:method "getQueryParameter" "(Ljava/lang/String;)Ljava/lang/String;" (key) (:public)
    (let ((v (dex-invoke-virtual this :self "getQueryParameters" "(Ljava/lang/String;)Ljava/util/List;" key)))
      (java-return (if (dex-if-nez (dex-invoke-interface v "Ljava/util/List;" "isEmpty" "()Z"))
                     0
                     (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-interface v "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0))))))
  (:method "getBooleanQueryParameter" "(Ljava/lang/String;Z)Z" (key default-value) (:public)
    (let ((v (dex-invoke-virtual this :self "getQueryParameter" "(Ljava/lang/String;)Ljava/lang/String;" key)))
      (when (dex-if-eqz v) (java-return default-value))
      (setq v (dex-invoke-virtual v "Ljava/lang/String;" "toLowerCase"
                "(Ljava/util/Locale;)Ljava/lang/String;"
                (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")))
      (java-return (b2i (and
                          (not (dex-if-nez (dex-invoke-virtual (dex-const-string "false") "Ljava/lang/String;"
                                             "equals" "(Ljava/lang/Object;)Z" v)))
                          (not (dex-if-nez (dex-invoke-virtual (dex-const-string "0") "Ljava/lang/String;"
                                             "equals" "(Ljava/lang/Object;)Z" v))))))))
  (:method "normalizeScheme" "()Landroid/net/Uri;" () (:public)
    (let ((s (dex-invoke-virtual this :self "getScheme" "()Ljava/lang/String;")))
      (java-return (if (or
                         (dex-if-eqz s)
                         (dex-if-nez (dex-invoke-virtual s "Ljava/lang/String;" "equals"
                                       "(Ljava/lang/Object;)Z"
                                       (dex-invoke-virtual s "Ljava/lang/String;" "toLowerCase"
                                         "(Ljava/util/Locale;)Ljava/lang/String;"
                                         (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")))))
                     this
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual this :self "buildUpon" "()Landroid/net/Uri$Builder;")
                         "Landroid/net/Uri$Builder;" "scheme" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                         (dex-invoke-virtual s "Ljava/lang/String;" "toLowerCase"
                           "(Ljava/util/Locale;)Ljava/lang/String;"
                           (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")))
                       "Landroid/net/Uri$Builder;" "build" "()Landroid/net/Uri;")))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((u 0))
      (block method
        (java-return (b2i (and
                            (java-instance u :self o)
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-invoke-virtual this :self "toString" "()Ljava/lang/String;")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                          (dex-invoke-virtual u :self "toString" "()Ljava/lang/String;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-virtual (dex-invoke-virtual this :self "toString" "()Ljava/lang/String;")
                   "Ljava/lang/String;" "hashCode" "()I")))
  (:method "compareTo" "(Landroid/net/Uri;)I" (other) (:public)
    (java-return (dex-invoke-virtual (dex-invoke-virtual this :self "toString" "()Ljava/lang/String;")
                   "Ljava/lang/String;" "compareTo" "(Ljava/lang/String;)I"
                   (dex-invoke-virtual other :self "toString" "()Ljava/lang/String;"))))
  (:method "toSafeString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual this :self "toString" "()Ljava/lang/String;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (dex-invoke-virtual this :self "toString" "()Ljava/lang/String;")))
  (:method "writeToParcel" "(Landroid/os/Parcel;Landroid/net/Uri;)V" (out uri) (:public :static)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (if (dex-if-nez uri) (dex-invoke-virtual uri :self "toString" "()Ljava/lang/String;") 0)))
  (:method "encode" "(Ljava/lang/String;)Ljava/lang/String;" (s) (:public :static)
    (java-return (dex-invoke-static :self "encode" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                   s 0)))
  (:method "encode" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (s allow) (:public :static)
    (when (dex-if-eqz s) (java-return 0))
    (let ((b 0))
      (let ((bytes (dex-invoke-virtual s "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
                     (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8"
                       "Ljava/nio/charset/Charset;"))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length bytes)) (setq i (dex-add-int i 1)))
            (let ((c (dex-and-int (dex-aget-byte bytes i) 255)))
              (let ((ok (b2i (and
                               (dex-if-lt c 128)
                               (or
                                 (or
                                   (dex-if-nez (dex-invoke-static "Ljava/lang/Character;" "isLetterOrDigit"
                                                 "(I)Z" c))
                                   (dex-if-gez (dex-invoke-virtual (dex-const-string "_-!.~'()*")
                                                 "Ljava/lang/String;" "indexOf" "(I)I" c)))
                                 (and
                                   (dex-if-nez allow)
                                   (dex-if-gez (dex-invoke-virtual allow "Ljava/lang/String;" "indexOf" "(I)I"
                                                 c))))))))
                (if (dex-if-nez ok)
                  (when (dex-if-nez b)
                    (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                      (dex-int-to-char c)))
                  (progn
                    (when (dex-if-eqz b)
                      (setq b (java-new "Ljava/lang/StringBuilder;" "(Ljava/lang/String;)V"
                                (java-new "Ljava/lang/String;" "([BIILjava/nio/charset/Charset;)V" bytes 0 i
                                  (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8"
                                    "Ljava/nio/charset/Charset;")))))
                    (dex-invoke-virtual
                      (dex-invoke-virtual
                        (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                          "(C)Ljava/lang/StringBuilder;" 37) "Ljava/lang/StringBuilder;" "append"
                        "(C)Ljava/lang/StringBuilder;"
                        (dex-invoke-virtual (dex-sget-object :self "HEX" "Ljava/lang/String;")
                          "Ljava/lang/String;" "charAt" "(I)C" (dex-shr-int c 4))) "Ljava/lang/StringBuilder;"
                      "append" "(C)Ljava/lang/StringBuilder;"
                      (dex-invoke-virtual (dex-sget-object :self "HEX" "Ljava/lang/String;")
                        "Ljava/lang/String;" "charAt" "(I)C" (dex-and-int c 15)))))))))
        (java-return (if (dex-if-nez b)
                       (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")
                       s)))))
  (:method "decode" "(Ljava/lang/String;)Ljava/lang/String;" (s) (:public :static)
    (when (dex-if-eqz s) (java-return 0))
    (when (dex-if-ltz (dex-invoke-virtual s "Ljava/lang/String;" "indexOf" "(I)I" 37)) (java-return s))
    (let ((out (java-new "Ljava/io/ByteArrayOutputStream;" "()V")))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I"))
                    (setq i (dex-add-int i 1)))
          (let ((c (dex-invoke-virtual s "Ljava/lang/String;" "charAt" "(I)C" i)))
            (when (and
                    (dex-if-eq c 37)
                    (dex-if-lt (dex-add-int i 2) (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I")))
              (let ((h (dex-invoke-static "Ljava/lang/Character;" "digit" "(CI)I"
                         (dex-invoke-virtual s "Ljava/lang/String;" "charAt" "(I)C" (dex-add-int i 1)) 16)))
                (let ((l (dex-invoke-static "Ljava/lang/Character;" "digit" "(CI)I"
                           (dex-invoke-virtual s "Ljava/lang/String;" "charAt" "(I)C" (dex-add-int i 2)) 16)))
                  (when (and (dex-if-gez h) (dex-if-gez l))
                    (progn
                      (dex-invoke-virtual out "Ljava/io/ByteArrayOutputStream;" "write" "(I)V"
                        (dex-or-int (dex-shl-int h 4) l))
                      (setq i (dex-add-int i 2))
                      (return-from continue))))))
            (let ((b (dex-invoke-virtual
                       (dex-invoke-static "Ljava/lang/String;" "valueOf" "(C)Ljava/lang/String;" c)
                       "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
                       (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8"
                         "Ljava/nio/charset/Charset;"))))
              (dex-invoke-virtual out "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V" b 0
                (dex-array-length b))))))
      (java-return (dex-invoke-virtual out "Ljava/io/ByteArrayOutputStream;" "toString"
                     "(Ljava/nio/charset/Charset;)Ljava/lang/String;"
                     (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8"
                       "Ljava/nio/charset/Charset;")))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "EMPTY"
      :self (java-new "Landroid/net/Uri$StringUri;" "(Ljava/lang/String;)V" (dex-const-string "")))
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;" (java-new "Landroid/net/Uri$1;" "()V"))))
(java-class "Landroid/net/Uri$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;") :source "android/net/Uri.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/net/Uri;" (in) (:public)
    (let ((s (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;")))
      (java-return (if (dex-if-nez s)
                     (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;" s)
                     0))))
  (:method "newArray" "(I)[Landroid/net/Uri;" (size) (:public)
    (java-return (dex-new-array "[Landroid/net/Uri;" size))))
(java-class "Landroid/net/Uri$StringUri;"
  (:super "Landroid/net/Uri;" :access (:private :static :final) :source "android/net/Uri.java"
    :outer "Landroid/net/Uri;")
  (:field "s" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;)V" (s) (:constructor)
    (dex-invoke-direct this "Landroid/net/Uri;" "<init>" "()V")
    (java-set-field "s" "Ljava/lang/String;" s))
  (:method "schemeEnd" "()I" () (:private)
    (let ((ssi (dex-invoke-virtual (java-field "s" "Ljava/lang/String;") "Ljava/lang/String;" "indexOf" "(I)I"
                 58)))
      (when (dex-if-ltz ssi) (java-return -1))
      (let* ((i 0))
        (java-loop ((dex-if-lt i ssi) (setq i (dex-add-int i 1)))
          (let ((c (dex-invoke-virtual (java-field "s" "Ljava/lang/String;") "Ljava/lang/String;" "charAt"
                     "(I)C" i)))
            (when (or (or (dex-if-eq c 47) (dex-if-eq c 63)) (dex-if-eq c 35)) (java-return -1)))))
      (java-return ssi)))
  (:method "fragmentStart" "()I" () (:private)
    (java-return (dex-invoke-virtual (java-field "s" "Ljava/lang/String;") "Ljava/lang/String;" "indexOf"
                   "(II)I" 35 (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                (dex-invoke-direct this :self "schemeEnd" "()I")))))
  (:method "getScheme" "()Ljava/lang/String;" () (:public)
    (let ((e (dex-invoke-direct this :self "schemeEnd" "()I")))
      (java-return (if (dex-if-ltz e)
                     0
                     (dex-invoke-virtual (java-field "s" "Ljava/lang/String;") "Ljava/lang/String;"
                       "substring" "(II)Ljava/lang/String;" 0 e)))))
  (:method "getEncodedSchemeSpecificPart" "()Ljava/lang/String;" () (:public)
    (let ((start (dex-add-int (dex-invoke-direct this :self "schemeEnd" "()I") 1)))
      (let ((f (dex-invoke-direct this :self "fragmentStart" "()I")))
        (java-return (if (dex-if-ltz f)
                       (dex-invoke-virtual (java-field "s" "Ljava/lang/String;") "Ljava/lang/String;"
                         "substring" "(I)Ljava/lang/String;" start)
                       (dex-invoke-virtual (java-field "s" "Ljava/lang/String;") "Ljava/lang/String;"
                         "substring" "(II)Ljava/lang/String;" start f))))))
  (:method "getSchemeSpecificPart" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Landroid/net/Uri;" "decode" "(Ljava/lang/String;)Ljava/lang/String;"
                   (dex-invoke-virtual this :self "getEncodedSchemeSpecificPart" "()Ljava/lang/String;"))))
  (:method "isHierarchical" "()Z" () (:public)
    (let ((e (dex-invoke-direct this :self "schemeEnd" "()I")))
      (when (dex-if-ltz e) (java-return 1))
      (java-return (b2i (and
                          (dex-if-gt
                            (dex-invoke-virtual (java-field "s" "Ljava/lang/String;") "Ljava/lang/String;"
                              "length" "()I") (dex-add-int e 1))
                          (dex-if-eq
                            (dex-invoke-virtual (java-field "s" "Ljava/lang/String;") "Ljava/lang/String;"
                              "charAt" "(I)C" (dex-add-int e 1)) 47))))))
  (:method "getEncodedAuthority" "()Ljava/lang/String;" () (:public)
    (let ((ssp (dex-invoke-virtual this :self "getEncodedSchemeSpecificPart" "()Ljava/lang/String;")))
      (when (not (dex-if-nez (dex-invoke-virtual ssp "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                               (dex-const-string "//"))))
        (java-return 0))
      (let ((end 2))
        (java-loop ((and
                      (dex-if-lt end (dex-invoke-virtual ssp "Ljava/lang/String;" "length" "()I"))
                      (dex-if-ltz (dex-invoke-virtual (dex-const-string "/?#") "Ljava/lang/String;" "indexOf"
                                    "(I)I" (dex-invoke-virtual ssp "Ljava/lang/String;" "charAt" "(I)C" end)))))
          (setq end (dex-add-int end 1)))
        (java-return (dex-invoke-virtual ssp "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 2 end)))))
  (:method "getAuthority" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Landroid/net/Uri;" "decode" "(Ljava/lang/String;)Ljava/lang/String;"
                   (dex-invoke-virtual this :self "getEncodedAuthority" "()Ljava/lang/String;"))))
  (:method "getEncodedUserInfo" "()Ljava/lang/String;" () (:public)
    (let ((a (dex-invoke-virtual this :self "getEncodedAuthority" "()Ljava/lang/String;")))
      (when (dex-if-eqz a) (java-return 0))
      (let ((at (dex-invoke-virtual a "Ljava/lang/String;" "lastIndexOf" "(I)I" 64)))
        (java-return (if (dex-if-ltz at)
                       0
                       (dex-invoke-virtual a "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0 at))))))
  (:method "getUserInfo" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Landroid/net/Uri;" "decode" "(Ljava/lang/String;)Ljava/lang/String;"
                   (dex-invoke-virtual this :self "getEncodedUserInfo" "()Ljava/lang/String;"))))
  (:method "getHost" "()Ljava/lang/String;" () (:public)
    (let ((a (dex-invoke-virtual this :self "getEncodedAuthority" "()Ljava/lang/String;")))
      (when (dex-if-eqz a) (java-return 0))
      (let ((at (dex-invoke-virtual a "Ljava/lang/String;" "lastIndexOf" "(I)I" 64)))
        (let ((colon (dex-invoke-virtual a "Ljava/lang/String;" "indexOf" "(II)I" 58 (dex-add-int at 1))))
          (java-return (dex-invoke-static "Landroid/net/Uri;" "decode"
                         "(Ljava/lang/String;)Ljava/lang/String;"
                         (if (dex-if-gez colon)
                           (dex-invoke-virtual a "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;"
                             (dex-add-int at 1) colon)
                           (dex-invoke-virtual a "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                             (dex-add-int at 1)))))))))
  (:method "getPort" "()I" () (:public)
    (let ((a (dex-invoke-virtual this :self "getEncodedAuthority" "()Ljava/lang/String;")))
      (when (dex-if-eqz a) (java-return -1))
      (let ((at (dex-invoke-virtual a "Ljava/lang/String;" "lastIndexOf" "(I)I" 64)))
        (let ((colon (dex-invoke-virtual a "Ljava/lang/String;" "indexOf" "(II)I" 58 (dex-add-int at 1))))
          (dex-try
            (java-return (if (dex-if-gez colon)
                           (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                             (dex-invoke-virtual a "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                               (dex-add-int colon 1)))
                           -1))
            (:catch ("Ljava/lang/NumberFormatException;") e (java-return -1)))))))
  (:method "getEncodedPath" "()Ljava/lang/String;" () (:public)
    (when (not (dex-if-nez (dex-invoke-virtual this :self "isHierarchical" "()Z"))) (java-return 0))
    (let ((ssp (dex-invoke-virtual this :self "getEncodedSchemeSpecificPart" "()Ljava/lang/String;")))
      (let ((start 0))
        (when (dex-if-nez (dex-invoke-virtual ssp "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                            (dex-const-string "//")))
          (progn
            (setq start 2)
            (java-loop ((and
                          (dex-if-lt start (dex-invoke-virtual ssp "Ljava/lang/String;" "length" "()I"))
                          (dex-if-ltz (dex-invoke-virtual (dex-const-string "/?#") "Ljava/lang/String;"
                                        "indexOf" "(I)I" (dex-invoke-virtual ssp "Ljava/lang/String;" "charAt"
                                                           "(I)C" start)))))
              (setq start (dex-add-int start 1)))))
        (let ((end (dex-invoke-virtual ssp "Ljava/lang/String;" "indexOf" "(II)I" 63 start)))
          (java-return (if (dex-if-ltz end)
                         (dex-invoke-virtual ssp "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                           start)
                         (dex-invoke-virtual ssp "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;"
                           start end)))))))
  (:method "getPath" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Landroid/net/Uri;" "decode" "(Ljava/lang/String;)Ljava/lang/String;"
                   (dex-invoke-virtual this :self "getEncodedPath" "()Ljava/lang/String;"))))
  (:method "getEncodedQuery" "()Ljava/lang/String;" () (:public)
    (when (not (dex-if-nez (dex-invoke-virtual this :self "isHierarchical" "()Z"))) (java-return 0))
    (let ((ssp (dex-invoke-virtual this :self "getEncodedSchemeSpecificPart" "()Ljava/lang/String;")))
      (let ((q (dex-invoke-virtual ssp "Ljava/lang/String;" "indexOf" "(I)I" 63)))
        (java-return (if (dex-if-ltz q)
                       0
                       (dex-invoke-virtual ssp "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                         (dex-add-int q 1)))))))
  (:method "getQuery" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Landroid/net/Uri;" "decode" "(Ljava/lang/String;)Ljava/lang/String;"
                   (dex-invoke-virtual this :self "getEncodedQuery" "()Ljava/lang/String;"))))
  (:method "getEncodedFragment" "()Ljava/lang/String;" () (:public)
    (let ((f (dex-invoke-direct this :self "fragmentStart" "()I")))
      (java-return (if (dex-if-ltz f)
                     0
                     (dex-invoke-virtual (java-field "s" "Ljava/lang/String;") "Ljava/lang/String;"
                       "substring" "(I)Ljava/lang/String;" (dex-add-int f 1))))))
  (:method "getFragment" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Landroid/net/Uri;" "decode" "(Ljava/lang/String;)Ljava/lang/String;"
                   (dex-invoke-virtual this :self "getEncodedFragment" "()Ljava/lang/String;"))))
  (:method "getPathSegments" "()Ljava/util/List;" () (:public)
    (let ((p (dex-invoke-virtual this :self "getEncodedPath" "()Ljava/lang/String;")))
      (when (dex-if-eqz p)
        (java-return (dex-invoke-static "Ljava/util/Collections;" "emptyList" "()Ljava/util/List;")))
      (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
        (java-for-each (seg "[Ljava/lang/String;"
                         (dex-invoke-virtual p "Ljava/lang/String;" "split"
                           "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string "/")))
          (when (not (dex-if-nez (dex-invoke-virtual seg "Ljava/lang/String;" "isEmpty" "()Z")))
            (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
              (dex-invoke-static "Landroid/net/Uri;" "decode" "(Ljava/lang/String;)Ljava/lang/String;" seg))))
        (java-return (dex-invoke-static "Ljava/util/Collections;" "unmodifiableList"
                       "(Ljava/util/List;)Ljava/util/List;" out)))))
  (:method "getLastPathSegment" "()Ljava/lang/String;" () (:public)
    (let ((seg (dex-invoke-virtual this :self "getPathSegments" "()Ljava/util/List;")))
      (java-return (if (dex-if-nez (dex-invoke-interface seg "Ljava/util/List;" "isEmpty" "()Z"))
                     0
                     (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-interface seg "Ljava/util/List;" "get" "(I)Ljava/lang/Object;"
                         (dex-sub-int (dex-invoke-interface seg "Ljava/util/List;" "size" "()I") 1)))))))
  (:method "buildUpon" "()Landroid/net/Uri$Builder;" () (:public)
    (let ((b (dex-invoke-virtual (java-new "Landroid/net/Uri$Builder;" "()V") "Landroid/net/Uri$Builder;"
               "scheme" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
               (dex-invoke-virtual this :self "getScheme" "()Ljava/lang/String;"))))
      (if (dex-if-nez (dex-invoke-virtual this :self "isHierarchical" "()Z"))
        (dex-invoke-virtual
          (dex-invoke-virtual
            (dex-invoke-virtual b "Landroid/net/Uri$Builder;" "encodedAuthority"
              "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
              (dex-invoke-virtual this :self "getEncodedAuthority" "()Ljava/lang/String;"))
            "Landroid/net/Uri$Builder;" "encodedPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
            (dex-invoke-virtual this :self "getEncodedPath" "()Ljava/lang/String;"))
          "Landroid/net/Uri$Builder;" "encodedQuery" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
          (dex-invoke-virtual this :self "getEncodedQuery" "()Ljava/lang/String;"))
        (dex-invoke-virtual b "Landroid/net/Uri$Builder;" "encodedOpaquePart"
          "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
          (dex-invoke-virtual this :self "getEncodedSchemeSpecificPart" "()Ljava/lang/String;")))
      (java-return (dex-invoke-virtual b "Landroid/net/Uri$Builder;" "encodedFragment"
                     "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                     (dex-invoke-virtual this :self "getEncodedFragment" "()Ljava/lang/String;")))))
  (:method "toString" "()Ljava/lang/String;" () (:public) (java-return (java-field "s" "Ljava/lang/String;"))))
(java-class "Landroid/net/Uri$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/net/Uri.java"
    :outer "Landroid/net/Uri;")
  (:field "scheme" "Ljava/lang/String;" (:private))
  (:field "authority" "Ljava/lang/String;" (:private))
  (:field "path" "Ljava/lang/String;" (:private))
  (:field "query" "Ljava/lang/String;" (:private))
  (:field "fragment" "Ljava/lang/String;" (:private))
  (:field "opaque" "Ljava/lang/String;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "scheme" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (scheme) (:public)
    (java-set-field "scheme" "Ljava/lang/String;" scheme)
    (java-return this))
  (:method "opaquePart" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (opaque-part) (:public)
    (java-set-field "opaque" "Ljava/lang/String;"
      (dex-invoke-static "Landroid/net/Uri;" "encode"
        "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" opaque-part (dex-const-string "/@:?=&")))
    (java-return this))
  (:method "encodedOpaquePart" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (opaque-part) (:public)
    (java-set-field "opaque" "Ljava/lang/String;" opaque-part)
    (java-return this))
  (:method "authority" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (authority) (:public)
    (java-set-field "authority" "Ljava/lang/String;"
      (dex-invoke-static "Landroid/net/Uri;" "encode"
        "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" authority (dex-const-string "@:")))
    (java-set-field "opaque" "Ljava/lang/String;" 0)
    (java-return this))
  (:method "encodedAuthority" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (authority) (:public)
    (java-set-field "authority" "Ljava/lang/String;" authority)
    (java-set-field "opaque" "Ljava/lang/String;" 0)
    (java-return this))
  (:method "path" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (path) (:public)
    (java-set-field "path" "Ljava/lang/String;"
      (dex-invoke-static "Landroid/net/Uri;" "encode"
        "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" path (dex-const-string "/")))
    (java-set-field "opaque" "Ljava/lang/String;" 0)
    (java-return this))
  (:method "encodedPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (path) (:public)
    (java-set-field "path" "Ljava/lang/String;" path)
    (java-set-field "opaque" "Ljava/lang/String;" 0)
    (java-return this))
  (:method "appendPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (new-segment) (:public)
    (java-return (dex-invoke-virtual this :self "appendEncodedPath"
                   "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                   (dex-invoke-static "Landroid/net/Uri;" "encode" "(Ljava/lang/String;)Ljava/lang/String;"
                     new-segment))))
  (:method "appendEncodedPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (new-segment) (:public)
    (java-set-field "opaque" "Ljava/lang/String;" 0)
    (if (or
          (dex-if-eqz (java-field "path" "Ljava/lang/String;"))
          (dex-if-nez (dex-invoke-virtual (java-field "path" "Ljava/lang/String;") "Ljava/lang/String;"
                        "isEmpty" "()Z")))
      (java-set-field "path" "Ljava/lang/String;"
        (if (dex-if-nez (dex-invoke-virtual new-segment "Ljava/lang/String;" "startsWith"
                          "(Ljava/lang/String;)Z" (dex-const-string "/")))
          new-segment
          (java-string "/" ("Ljava/lang/String;" new-segment))))
      (java-set-field "path" "Ljava/lang/String;"
        (if (dex-if-nez (dex-invoke-virtual (java-field "path" "Ljava/lang/String;") "Ljava/lang/String;"
                          "endsWith" "(Ljava/lang/String;)Z" (dex-const-string "/")))
          (java-string ("Ljava/lang/String;" (java-field "path" "Ljava/lang/String;"))
            ("Ljava/lang/String;" (if (dex-if-nez (dex-invoke-virtual new-segment "Ljava/lang/String;"
                                                    "startsWith" "(Ljava/lang/String;)Z"
                                                    (dex-const-string "/")))
                                    (dex-invoke-virtual new-segment "Ljava/lang/String;" "substring"
                                      "(I)Ljava/lang/String;" 1)
                                    new-segment)))
          (java-string ("Ljava/lang/String;" (java-field "path" "Ljava/lang/String;"))
            ("Ljava/lang/String;" (if (dex-if-nez (dex-invoke-virtual new-segment "Ljava/lang/String;"
                                                    "startsWith" "(Ljava/lang/String;)Z"
                                                    (dex-const-string "/")))
                                    new-segment
                                    (java-string "/" ("Ljava/lang/String;" new-segment))))))))
    (java-return this))
  (:method "query" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (query) (:public)
    (java-set-field "query" "Ljava/lang/String;"
      (dex-invoke-static "Landroid/net/Uri;" "encode"
        "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" query (dex-const-string "=&")))
    (java-return this))
  (:method "encodedQuery" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (query) (:public)
    (java-set-field "query" "Ljava/lang/String;" query)
    (java-return this))
  (:method "fragment" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (fragment) (:public)
    (java-set-field "fragment" "Ljava/lang/String;"
      (dex-invoke-static "Landroid/net/Uri;" "encode" "(Ljava/lang/String;)Ljava/lang/String;" fragment))
    (java-return this))
  (:method "encodedFragment" "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (fragment) (:public)
    (java-set-field "fragment" "Ljava/lang/String;" fragment)
    (java-return this))
  (:method "appendQueryParameter" "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri$Builder;"
      (key value) (:public)
    (let ((p (java-string
               ("Ljava/lang/String;" (dex-invoke-static "Landroid/net/Uri;" "encode"
                                       "(Ljava/lang/String;)Ljava/lang/String;" key)) "="
               ("Ljava/lang/String;" (dex-invoke-static "Landroid/net/Uri;" "encode"
                                       "(Ljava/lang/String;)Ljava/lang/String;" value)))))
      (java-set-field "query" "Ljava/lang/String;"
        (if (or
              (dex-if-eqz (java-field "query" "Ljava/lang/String;"))
              (dex-if-nez (dex-invoke-virtual (java-field "query" "Ljava/lang/String;") "Ljava/lang/String;"
                            "isEmpty" "()Z")))
          p
          (java-string ("Ljava/lang/String;" (java-field "query" "Ljava/lang/String;")) "&"
            ("Ljava/lang/String;" p))))
      (java-return this)))
  (:method "clearQuery" "()Landroid/net/Uri$Builder;" () (:public)
    (java-set-field "query" "Ljava/lang/String;" 0)
    (java-return this))
  (:method "build" "()Landroid/net/Uri;" () (:public)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (when (dex-if-nez (java-field "scheme" "Ljava/lang/String;"))
        (dex-invoke-virtual
          (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (java-field "scheme" "Ljava/lang/String;"))
          "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 58))
      (if (dex-if-nez (java-field "opaque" "Ljava/lang/String;"))
        (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (java-field "opaque" "Ljava/lang/String;"))
        (progn
          (when (dex-if-nez (java-field "authority" "Ljava/lang/String;"))
            (dex-invoke-virtual
              (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "//"))
              "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
              (java-field "authority" "Ljava/lang/String;")))
          (when (dex-if-nez (java-field "path" "Ljava/lang/String;"))
            (progn
              (when (and
                      (and
                        (dex-if-nez (java-field "authority" "Ljava/lang/String;"))
                        (not (dex-if-nez (dex-invoke-virtual (java-field "path" "Ljava/lang/String;")
                                           "Ljava/lang/String;" "isEmpty" "()Z"))))
                      (not (dex-if-nez (dex-invoke-virtual (java-field "path" "Ljava/lang/String;")
                                         "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                                         (dex-const-string "/")))))
                (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 47))
              (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (java-field "path" "Ljava/lang/String;"))))
          (when (dex-if-nez (java-field "query" "Ljava/lang/String;"))
            (dex-invoke-virtual
              (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 63)
              "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
              (java-field "query" "Ljava/lang/String;")))))
      (when (dex-if-nez (java-field "fragment" "Ljava/lang/String;"))
        (dex-invoke-virtual
          (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 35)
          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
          (java-field "fragment" "Ljava/lang/String;")))
      (java-return (java-new "Landroid/net/Uri$StringUri;" "(Ljava/lang/String;)V"
                     (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (dex-invoke-virtual this :self "build" "()Landroid/net/Uri;")
                   "Landroid/net/Uri;" "toString" "()Ljava/lang/String;"))))
(java-class "Landroid/net/VpnService;"
  (:super "Landroid/app/Service;" :access (:public) :source "android/net/VpnService.java")
  (:field "SERVICE_INTERFACE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.net.VpnService"))
  (:field "SERVICE_META_DATA_SUPPORTS_ALWAYS_ON" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.net.VpnService.SUPPORTS_ALWAYS_ON"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Service;" "<init>" "()V"))
  (:method "prepare" "(Landroid/content/Context;)Landroid/content/Intent;" (context) (:public :static)
    (java-return 0))
  (:method "protect" "(I)Z" (socket) (:public) (java-return 1))
  (:method "protect" "(Ljava/net/Socket;)Z" (socket) (:public) (java-return 1))
  (:method "protect" "(Ljava/net/DatagramSocket;)Z" (socket) (:public) (java-return 1))
  (:method "addAddress" "(Ljava/net/InetAddress;I)Z" (address prefix-length) (:public) (java-return 0))
  (:method "removeAddress" "(Ljava/net/InetAddress;I)Z" (address prefix-length) (:public) (java-return 0))
  (:method "setUnderlyingNetworks" "([Landroid/net/Network;)Z" (networks) (:public) (java-return 1))
  (:method "isAlwaysOn" "()Z" () (:public :final) (java-return 0))
  (:method "isLockdownEnabled" "()Z" () (:public :final) (java-return 0))
  (:method "onBind" "(Landroid/content/Intent;)Landroid/os/IBinder;" (intent) (:public) (java-return 0))
  (:method "onRevoke" "()V" () (:public) (dex-invoke-virtual this :self "stopSelf" "()V")))
(java-class "Landroid/net/VpnService$Builder;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/net/VpnService.java"
    :outer "Landroid/net/VpnService;")
  (:field "this$0" "Landroid/net/VpnService;" (:final :synthetic))
  (:field "session" "Ljava/lang/String;" (:private))
  (:field "mtu" "I" (:private))
  (:field "blocking" "Z" (:private))
  (:field "metered" "Z" (:private))
  (:field "addresses" "Ljava/util/ArrayList;" (:private :final))
  (:field "routes" "Ljava/util/ArrayList;" (:private :final))
  (:field "dns" "Ljava/util/ArrayList;" (:private :final))
  (:field "domains" "Ljava/util/ArrayList;" (:private :final))
  (:field "allowed" "Ljava/util/ArrayList;" (:private :final))
  (:field "disallowed" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "(Landroid/net/VpnService;)V" (%outer) (:public :constructor)
    (java-set-field "this$0" "Landroid/net/VpnService;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "mtu" "I" 1500)
    (java-set-field "metered" "Z" 1)
    (java-set-field "addresses" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "routes" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "dns" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "domains" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "allowed" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "disallowed" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "setSession" "(Ljava/lang/String;)Landroid/net/VpnService$Builder;" (session) (:public)
    (java-set-field "session" "Ljava/lang/String;" session)
    (java-return this))
  (:method "setConfigureIntent" "(Landroid/app/PendingIntent;)Landroid/net/VpnService$Builder;" (intent)
      (:public)
    (java-return this))
  (:method "setMtu" "(I)Landroid/net/VpnService$Builder;" (mtu) (:public)
    (when (dex-if-lez mtu)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Bad mtu"))))
    (java-set-field "mtu" "I" mtu)
    (java-return this))
  (:method "addAddress" "(Ljava/net/InetAddress;I)Landroid/net/VpnService$Builder;" (address prefix-length)
      (:public)
    (dex-invoke-virtual (java-field "addresses" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (java-string
        ("Ljava/lang/String;" (dex-invoke-virtual address "Ljava/net/InetAddress;" "getHostAddress"
                                "()Ljava/lang/String;")) "/" ("I" prefix-length)))
    (java-return this))
  (:method "addAddress" "(Ljava/lang/String;I)Landroid/net/VpnService$Builder;" (address prefix-length)
      (:public)
    (dex-invoke-virtual (java-field "addresses" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" (java-string ("Ljava/lang/String;" address) "/" ("I" prefix-length)))
    (java-return this))
  (:method "addRoute" "(Ljava/net/InetAddress;I)Landroid/net/VpnService$Builder;" (address prefix-length)
      (:public)
    (dex-invoke-virtual (java-field "routes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (java-string
        ("Ljava/lang/String;" (dex-invoke-virtual address "Ljava/net/InetAddress;" "getHostAddress"
                                "()Ljava/lang/String;")) "/" ("I" prefix-length)))
    (java-return this))
  (:method "addRoute" "(Ljava/lang/String;I)Landroid/net/VpnService$Builder;" (address prefix-length)
      (:public)
    (dex-invoke-virtual (java-field "routes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" (java-string ("Ljava/lang/String;" address) "/" ("I" prefix-length)))
    (java-return this))
  (:method "addDnsServer" "(Ljava/net/InetAddress;)Landroid/net/VpnService$Builder;" (address) (:public)
    (dex-invoke-virtual (java-field "dns" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-virtual address "Ljava/net/InetAddress;" "getHostAddress" "()Ljava/lang/String;"))
    (java-return this))
  (:method "addDnsServer" "(Ljava/lang/String;)Landroid/net/VpnService$Builder;" (address) (:public)
    (dex-invoke-virtual (java-field "dns" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" address)
    (java-return this))
  (:method "addSearchDomain" "(Ljava/lang/String;)Landroid/net/VpnService$Builder;" (domain) (:public)
    (dex-invoke-virtual (java-field "domains" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" domain)
    (java-return this))
  (:method "allowFamily" "(I)Landroid/net/VpnService$Builder;" (family) (:public) (java-return this))
  (:method "allowBypass" "()Landroid/net/VpnService$Builder;" () (:public) (java-return this))
  (:method "setBlocking" "(Z)Landroid/net/VpnService$Builder;" (blocking) (:public)
    (java-set-field "blocking" "Z" blocking)
    (java-return this))
  (:method "setUnderlyingNetworks" "([Landroid/net/Network;)Landroid/net/VpnService$Builder;" (networks)
      (:public)
    (java-return this))
  (:method "setMetered" "(Z)Landroid/net/VpnService$Builder;" (is-metered) (:public)
    (java-set-field "metered" "Z" is-metered)
    (java-return this))
  (:method "addAllowedApplication" "(Ljava/lang/String;)Landroid/net/VpnService$Builder;" (package-name)
      (:public)
    (dex-invoke-virtual (java-field "allowed" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" package-name)
    (java-return this))
  (:method "addDisallowedApplication" "(Ljava/lang/String;)Landroid/net/VpnService$Builder;" (package-name)
      (:public)
    (dex-invoke-virtual (java-field "disallowed" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" package-name)
    (java-return this))
  (:method "establish" "()Landroid/os/ParcelFileDescriptor;" () (:public) (java-return 0)))
(java-class "Landroid/net/http/HttpResponseCache;"
  (:super "Ljava/net/ResponseCache;" :interfaces ("Ljava/io/Closeable;") :access (:public :final)
    :source "android/net/http/HttpResponseCache.java")
  (:field "directory" "Ljava/io/File;" (:private :final))
  (:field "maxSize" "J" (:private :final))
  (:field "requestCount" "I" (:private))
  (:field "networkCount" "I" (:private))
  (:method "<init>" "(Ljava/io/File;J)V" (directory max-size) (:private :constructor)
    (dex-invoke-direct this "Ljava/net/ResponseCache;" "<init>" "()V")
    (java-set-field "directory" "Ljava/io/File;" directory)
    (java-set-field "maxSize" "J" max-size))
  (:method "getInstalled" "()Landroid/net/http/HttpResponseCache;" () (:public :static)
    :form
    (let ((c 0))
      (block method
        (java-return (if (java-instance c
                           :self (dex-invoke-static "Ljava/net/ResponseCache;" "getDefault"
                                   "()Ljava/net/ResponseCache;"))
                       c
                       0)))))
  (:method "install" "(Ljava/io/File;J)Landroid/net/http/HttpResponseCache;" (directory max-size)
      (:public :static :synchronized)
    (let ((installed (dex-invoke-static :self "getInstalled" "()Landroid/net/http/HttpResponseCache;")))
      (when (and
              (and
                (dex-if-nez installed)
                (dex-if-nez (dex-invoke-virtual (dex-iget-object installed :self "directory" "Ljava/io/File;")
                              "Ljava/io/File;" "equals" "(Ljava/lang/Object;)Z" directory)))
              (dex-if-eqz (dex-cmp-long (dex-iget-wide installed :self "maxSize" "J") max-size)))
        (java-return installed))
      (when (and
              (not (dex-if-nez (dex-invoke-virtual directory "Ljava/io/File;" "isDirectory" "()Z")))
              (not (dex-if-nez (dex-invoke-virtual directory "Ljava/io/File;" "mkdirs" "()Z"))))
        (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                     (java-string "cannot create " ("Ljava/lang/Object;" directory)))))
      (let ((cache (java-new :self "(Ljava/io/File;J)V" directory max-size)))
        (dex-invoke-static "Ljava/net/ResponseCache;" "setDefault" "(Ljava/net/ResponseCache;)V" cache)
        (java-return cache))))
  (:method "get" "(Ljava/net/URI;Ljava/lang/String;Ljava/util/Map;)Ljava/net/CacheResponse;"
      (uri request-method request-headers) (:public :synchronized)
    (java-set-field "requestCount" "I" (dex-add-int (java-field "requestCount" "I") 1))
    (java-set-field "networkCount" "I" (dex-add-int (java-field "networkCount" "I") 1))
    (java-return 0))
  (:method "put" "(Ljava/net/URI;Ljava/net/URLConnection;)Ljava/net/CacheRequest;" (uri url-connection)
      (:public)
    (java-return 0))
  (:method "size" "()J" () (:public) (java-return (dex-int-to-long 0)))
  (:method "maxSize" "()J" () (:public) (java-return (java-field "maxSize" "J")))
  (:method "flush" "()V" () (:public))
  (:method "getNetworkCount" "()I" () (:public :synchronized) (java-return (java-field "networkCount" "I")))
  (:method "getHitCount" "()I" () (:public) (java-return 0))
  (:method "getRequestCount" "()I" () (:public :synchronized) (java-return (java-field "requestCount" "I")))
  (:method "close" "()V" () (:public)
    (when (dex-if-eq (dex-invoke-static "Ljava/net/ResponseCache;" "getDefault" "()Ljava/net/ResponseCache;")
            this)
      (dex-invoke-static "Ljava/net/ResponseCache;" "setDefault" "(Ljava/net/ResponseCache;)V" 0)))
  (:method "delete" "()V" () (:public) (dex-invoke-virtual this :self "close" "()V")))
(java-class "Landroid/net/http/SslCertificate;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/net/http/SslCertificate.java")
  (:field "issuedTo" "Landroid/net/http/SslCertificate$DName;" (:private :final))
  (:field "issuedBy" "Landroid/net/http/SslCertificate$DName;" (:private :final))
  (:field "notBefore" "Ljava/util/Date;" (:private :final))
  (:field "notAfter" "Ljava/util/Date;" (:private :final))
  (:field "certificate" "Ljava/security/cert/X509Certificate;" (:private :final))
  (:method "<init>" "(Ljava/security/cert/X509Certificate;)V" (certificate) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "certificate" "Ljava/security/cert/X509Certificate;" certificate)
    (java-set-field "issuedTo" "Landroid/net/http/SslCertificate$DName;"
      (java-new "Landroid/net/http/SslCertificate$DName;"
        "(Landroid/net/http/SslCertificate;Ljava/lang/String;)V" this
        (dex-invoke-virtual
          (dex-invoke-virtual certificate "Ljava/security/cert/X509Certificate;" "getSubjectX500Principal"
            "()Ljavax/security/auth/x500/X500Principal;") "Ljavax/security/auth/x500/X500Principal;" "getName"
          "()Ljava/lang/String;")))
    (java-set-field "issuedBy" "Landroid/net/http/SslCertificate$DName;"
      (java-new "Landroid/net/http/SslCertificate$DName;"
        "(Landroid/net/http/SslCertificate;Ljava/lang/String;)V" this
        (dex-invoke-virtual
          (dex-invoke-virtual certificate "Ljava/security/cert/X509Certificate;" "getIssuerX500Principal"
            "()Ljavax/security/auth/x500/X500Principal;") "Ljavax/security/auth/x500/X500Principal;" "getName"
          "()Ljava/lang/String;")))
    (java-set-field "notBefore" "Ljava/util/Date;"
      (dex-invoke-virtual certificate "Ljava/security/cert/X509Certificate;" "getNotBefore"
        "()Ljava/util/Date;"))
    (java-set-field "notAfter" "Ljava/util/Date;"
      (dex-invoke-virtual certificate "Ljava/security/cert/X509Certificate;" "getNotAfter"
        "()Ljava/util/Date;")))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"
      (issued-to issued-by valid-not-before valid-not-after) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "certificate" "Ljava/security/cert/X509Certificate;" 0)
    (java-set-field "issuedTo" "Landroid/net/http/SslCertificate$DName;"
      (java-new "Landroid/net/http/SslCertificate$DName;"
        "(Landroid/net/http/SslCertificate;Ljava/lang/String;)V" this issued-to))
    (java-set-field "issuedBy" "Landroid/net/http/SslCertificate$DName;"
      (java-new "Landroid/net/http/SslCertificate$DName;"
        "(Landroid/net/http/SslCertificate;Ljava/lang/String;)V" this issued-by))
    (java-set-field "notBefore" "Ljava/util/Date;" 0)
    (java-set-field "notAfter" "Ljava/util/Date;" 0))
  (:method "getValidNotBeforeDate" "()Ljava/util/Date;" () (:public)
    (java-return (java-field "notBefore" "Ljava/util/Date;")))
  (:method "getValidNotAfterDate" "()Ljava/util/Date;" () (:public)
    (java-return (java-field "notAfter" "Ljava/util/Date;")))
  (:method "getIssuedTo" "()Landroid/net/http/SslCertificate$DName;" () (:public)
    (java-return (java-field "issuedTo" "Landroid/net/http/SslCertificate$DName;")))
  (:method "getIssuedBy" "()Landroid/net/http/SslCertificate$DName;" () (:public)
    (java-return (java-field "issuedBy" "Landroid/net/http/SslCertificate$DName;")))
  (:method "getX509Certificate" "()Ljava/security/cert/X509Certificate;" () (:public)
    (java-return (java-field "certificate" "Ljava/security/cert/X509Certificate;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "Issued to: "
                   ("Ljava/lang/String;" (dex-invoke-virtual
                                           (java-field "issuedTo" "Landroid/net/http/SslCertificate$DName;")
                                           "Landroid/net/http/SslCertificate$DName;" "getDName"
                                           "()Ljava/lang/String;"))
                   ("Ljava/lang/String;" (dex-const-string (dex-utf16 59 10 73 115 115 117 101 100 32 98 121
                                                             58 32)))
                   ("Ljava/lang/String;" (dex-invoke-virtual
                                           (java-field "issuedBy" "Landroid/net/http/SslCertificate$DName;")
                                           "Landroid/net/http/SslCertificate$DName;" "getDName"
                                           "()Ljava/lang/String;"))
                   ("Ljava/lang/String;" (dex-const-string (dex-utf16 59 10)))))))
(java-class "Landroid/net/http/SslCertificate$DName;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/net/http/SslCertificate.java"
    :outer "Landroid/net/http/SslCertificate;")
  (:field "this$0" "Landroid/net/http/SslCertificate;" (:final :synthetic))
  (:field "dn" "Ljava/lang/String;" (:private :final))
  (:field "cn" "Ljava/lang/String;" (:private :final))
  (:field "o" "Ljava/lang/String;" (:private :final))
  (:field "u" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Landroid/net/http/SslCertificate;Ljava/lang/String;)V" (%outer d-name)
      (:public :constructor)
    (java-set-field "this$0" "Landroid/net/http/SslCertificate;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "dn" "Ljava/lang/String;" (if (dex-if-nez d-name) d-name (dex-const-string "")))
    (let ((c (dex-const-string "")))
      (let ((org (dex-const-string "")))
        (let ((unit (dex-const-string "")))
          (java-for-each (part "[Ljava/lang/String;"
                           (dex-invoke-virtual (java-field "dn" "Ljava/lang/String;") "Ljava/lang/String;"
                             "split" "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string ",")))
            (let ((kv (dex-invoke-virtual
                        (dex-invoke-virtual part "Ljava/lang/String;" "trim" "()Ljava/lang/String;")
                        "Ljava/lang/String;" "split" "(Ljava/lang/String;I)[Ljava/lang/String;"
                        (dex-const-string "=") 2)))
              (when (dex-if-ne (dex-array-length kv) 2) (return-from continue))
              (block break-3
                (let ((%switch-4 (dex-invoke-virtual
                                   (dex-invoke-virtual (dex-aget-object kv 0) "Ljava/lang/String;" "trim"
                                     "()Ljava/lang/String;") "Ljava/lang/String;" "toUpperCase"
                                   "()Ljava/lang/String;")))
                  (tagbody
                    (dex-string-switch %switch-4 (("CN") case-5) (("O") case-6) (("OU") case-7)
                      (:default case-8))
                    case-5
                    (setq c (dex-invoke-virtual (dex-aget-object kv 1) "Ljava/lang/String;" "trim"
                              "()Ljava/lang/String;"))
                    (return-from break-3)
                    case-6
                    (setq org (dex-invoke-virtual (dex-aget-object kv 1) "Ljava/lang/String;" "trim"
                                "()Ljava/lang/String;"))
                    (return-from break-3)
                    case-7
                    (setq unit (dex-invoke-virtual (dex-aget-object kv 1) "Ljava/lang/String;" "trim"
                                 "()Ljava/lang/String;"))
                    (return-from break-3)
                    case-8
                    (return-from break-3))))))
          (java-set-field "cn" "Ljava/lang/String;" c)
          (java-set-field "o" "Ljava/lang/String;" org)
          (java-set-field "u" "Ljava/lang/String;" unit)))))
  (:method "getDName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "dn" "Ljava/lang/String;")))
  (:method "getCName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "cn" "Ljava/lang/String;")))
  (:method "getOName" "()Ljava/lang/String;" () (:public) (java-return (java-field "o" "Ljava/lang/String;")))
  (:method "getUName" "()Ljava/lang/String;" () (:public) (java-return (java-field "u" "Ljava/lang/String;"))))
(java-class "Landroid/net/http/SslError;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/net/http/SslError.java")
  (:field "SSL_NOTYETVALID" "I" (:public :static :final) 0)
  (:field "SSL_EXPIRED" "I" (:public :static :final) 1)
  (:field "SSL_IDMISMATCH" "I" (:public :static :final) 2)
  (:field "SSL_UNTRUSTED" "I" (:public :static :final) 3)
  (:field "SSL_DATE_INVALID" "I" (:public :static :final) 4)
  (:field "SSL_INVALID" "I" (:public :static :final) 5)
  (:field "error" "I" (:private :final))
  (:field "url" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(ILjava/security/cert/X509Certificate;Ljava/lang/String;)V" (error certificate url)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "error" "I" error)
    (java-set-field "url" "Ljava/lang/String;" url))
  (:method "getPrimaryError" "()I" () (:public) (java-return (java-field "error" "I")))
  (:method "getUrl" "()Ljava/lang/String;" () (:public) (java-return (java-field "url" "Ljava/lang/String;")))
  (:method "hasError" "(I)Z" (error) (:public) (java-return (b2i (dex-if-eq (java-field "error" "I") error)))))
(java-class "Landroid/net/http/X509TrustManagerExtensions;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/net/http/X509TrustManagerExtensions.java")
  (:field "tm" "Ljavax/net/ssl/X509TrustManager;" (:private :final))
  (:method "<init>" "(Ljavax/net/ssl/X509TrustManager;)V" (tm) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz tm)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "tm cannot be null"))))
    (java-set-field "tm" "Ljavax/net/ssl/X509TrustManager;" tm))
  (:method "checkServerTrusted"
      "([Ljava/security/cert/X509Certificate;Ljava/lang/String;Ljava/lang/String;)Ljava/util/List;"
      (chain auth-type host) (:public)
    (dex-invoke-interface (java-field "tm" "Ljavax/net/ssl/X509TrustManager;")
      "Ljavax/net/ssl/X509TrustManager;" "checkServerTrusted"
      "([Ljava/security/cert/X509Certificate;Ljava/lang/String;)V" chain auth-type)
    (java-return (dex-invoke-static "Ljava/util/Arrays;" "asList" "([Ljava/lang/Object;)Ljava/util/List;"
                   chain)))
  (:method "isUserAddedCertificate" "(Ljava/security/cert/X509Certificate;)Z" (cert) (:public)
    (java-return 0))
  (:method "isSameTrustConfiguration" "(Ljava/lang/String;Ljava/lang/String;)Z" (hostname1 hostname2)
      (:public)
    (java-return 1)))
(java-class "Landroid/net/nsd/NsdManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/net/nsd/NsdManager.java")
  (:field "PROTOCOL_DNS_SD" "I" (:public :static :final) 1)
  (:field "FAILURE_INTERNAL_ERROR" "I" (:public :static :final) 0)
  (:field "FAILURE_ALREADY_ACTIVE" "I" (:public :static :final) 3)
  (:field "FAILURE_MAX_LIMIT" "I" (:public :static :final) 4)
  (:field "FAILURE_OPERATION_NOT_RUNNING" "I" (:public :static :final) 5)
  (:field "FAILURE_BAD_PARAMETERS" "I" (:public :static :final) 6)
  (:field "ACTION_NSD_STATE_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.net.nsd.STATE_CHANGED"))
  (:field "EXTRA_NSD_STATE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "nsd_state"))
  (:field "NSD_STATE_DISABLED" "I" (:public :static :final) 1)
  (:field "NSD_STATE_ENABLED" "I" (:public :static :final) 2)
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handler" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
  (:method "registerService"
      "(Landroid/net/nsd/NsdServiceInfo;ILandroid/net/nsd/NsdManager$RegistrationListener;)V"
      (service-info protocol-type listener) (:public)
    (when (or
            (dex-if-eqz (dex-invoke-virtual service-info "Landroid/net/nsd/NsdServiceInfo;" "getServiceName"
                          "()Ljava/lang/String;"))
            (dex-if-nez (dex-invoke-virtual
                          (dex-invoke-virtual service-info "Landroid/net/nsd/NsdServiceInfo;" "getServiceName"
                            "()Ljava/lang/String;") "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Service name cannot be empty"))))
    (when (or
            (dex-if-eqz (dex-invoke-virtual service-info "Landroid/net/nsd/NsdServiceInfo;" "getServiceType"
                          "()Ljava/lang/String;"))
            (dex-if-nez (dex-invoke-virtual
                          (dex-invoke-virtual service-info "Landroid/net/nsd/NsdServiceInfo;" "getServiceType"
                            "()Ljava/lang/String;") "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Service type cannot be empty"))))
    (when (dex-if-lez (dex-invoke-virtual service-info "Landroid/net/nsd/NsdServiceInfo;" "getPort" "()I"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Invalid port number"))))
    (when (dex-if-ne protocol-type (dex-sget :self "PROTOCOL_DNS_SD" "I"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Unsupported protocol"))))
    (when (dex-if-eqz listener)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "listener cannot be null"))))
    (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$registerService$0"
          "(Landroid/net/nsd/NsdManager$RegistrationListener;Landroid/net/nsd/NsdServiceInfo;)V") listener
        service-info)))
  (:method "unregisterService" "(Landroid/net/nsd/NsdManager$RegistrationListener;)V" (listener) (:public)
    (when (dex-if-eqz listener)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "listener cannot be null"))))
    (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                 (dex-const-string "listener not registered"))))
  (:method "lambda$registerService$0"
      "(Landroid/net/nsd/NsdManager$RegistrationListener;Landroid/net/nsd/NsdServiceInfo;)V"
      (listener service-info) (:private :static :synthetic)
    (dex-invoke-interface listener "Landroid/net/nsd/NsdManager$RegistrationListener;" "onRegistrationFailed"
      "(Landroid/net/nsd/NsdServiceInfo;I)V" service-info (dex-sget :self "FAILURE_INTERNAL_ERROR" "I"))))
(java-class "Landroid/net/nsd/NsdManager$RegistrationListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/net/nsd/NsdManager.java" :outer "Landroid/net/nsd/NsdManager;")
  (:method "onRegistrationFailed" "(Landroid/net/nsd/NsdServiceInfo;I)V" (service-info error-code)
      (:public :abstract))
  (:method "onUnregistrationFailed" "(Landroid/net/nsd/NsdServiceInfo;I)V" (service-info error-code)
      (:public :abstract))
  (:method "onServiceRegistered" "(Landroid/net/nsd/NsdServiceInfo;)V" (service-info) (:public :abstract))
  (:method "onServiceUnregistered" "(Landroid/net/nsd/NsdServiceInfo;)V" (service-info) (:public :abstract)))
(java-class "Landroid/net/nsd/NsdServiceInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/net/nsd/NsdServiceInfo.java")
  (:field "serviceName" "Ljava/lang/String;" (:private))
  (:field "serviceType" "Ljava/lang/String;" (:private))
  (:field "host" "Ljava/net/InetAddress;" (:private))
  (:field "port" "I" (:private))
  (:field "attributes" "Ljava/util/HashMap;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "attributes" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "getServiceName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "serviceName" "Ljava/lang/String;")))
  (:method "setServiceName" "(Ljava/lang/String;)V" (s) (:public)
    (java-set-field "serviceName" "Ljava/lang/String;" s))
  (:method "getServiceType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "serviceType" "Ljava/lang/String;")))
  (:method "setServiceType" "(Ljava/lang/String;)V" (s) (:public)
    (java-set-field "serviceType" "Ljava/lang/String;" s))
  (:method "getHost" "()Ljava/net/InetAddress;" () (:public)
    (java-return (java-field "host" "Ljava/net/InetAddress;")))
  (:method "setHost" "(Ljava/net/InetAddress;)V" (s) (:public)
    (java-set-field "host" "Ljava/net/InetAddress;" s))
  (:method "getPort" "()I" () (:public) (java-return (java-field "port" "I")))
  (:method "setPort" "(I)V" (p) (:public) (java-set-field "port" "I" p))
  (:method "setAttribute" "(Ljava/lang/String;Ljava/lang/String;)V" (key value) (:public)
    (when (or
            (or (dex-if-eqz key) (dex-if-nez (dex-invoke-virtual key "Ljava/lang/String;" "isEmpty" "()Z")))
            (dex-if-nez (dex-invoke-virtual key "Ljava/lang/String;" "contains" "(Ljava/lang/CharSequence;)Z"
                          (dex-const-string "="))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Invalid attribute key " ("Ljava/lang/String;" key)))))
    (dex-check-cast "[B" (dex-invoke-virtual (java-field "attributes" "Ljava/util/HashMap;")
                           "Ljava/util/HashMap;" "put"
                           "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
                           (if (dex-if-nez value)
                             (dex-invoke-virtual value "Ljava/lang/String;" "getBytes"
                               "(Ljava/nio/charset/Charset;)[B"
                               (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8"
                                 "Ljava/nio/charset/Charset;"))
                             0))))
  (:method "removeAttribute" "(Ljava/lang/String;)V" (key) (:public)
    (dex-check-cast "[B" (dex-invoke-virtual (java-field "attributes" "Ljava/util/HashMap;")
                           "Ljava/util/HashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
  (:method "getAttributes" "()Ljava/util/Map;" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Collections;" "unmodifiableMap"
                   "(Ljava/util/Map;)Ljava/util/Map;" (java-field "attributes" "Ljava/util/HashMap;"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "name: " ("Ljava/lang/String;" (java-field "serviceName" "Ljava/lang/String;"))
                   ", type: " ("Ljava/lang/String;" (java-field "serviceType" "Ljava/lang/String;"))
                   ", host: " ("Ljava/lang/Object;" (java-field "host" "Ljava/net/InetAddress;")) ", port: "
                   ("I" (java-field "port" "I")))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/net/nsd/NsdServiceInfo$1;" "()V"))))
(java-class "Landroid/net/nsd/NsdServiceInfo$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/net/nsd/NsdServiceInfo.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/net/nsd/NsdServiceInfo;" (in) (:public)
    (java-return (dex-check-cast "Landroid/net/nsd/NsdServiceInfo;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/net/nsd/NsdServiceInfo;" (size) (:public)
    (java-return (dex-new-array "[Landroid/net/nsd/NsdServiceInfo;" size))))
(java-class "Landroid/net/ssl/SSLSockets;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/net/ssl/SSLSockets.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isSupportedSocket" "(Ljavax/net/ssl/SSLSocket;)Z" (socket) (:public :static)
    (java-return (b2i (dex-if-nez socket))))
  (:method "setUseSessionTickets" "(Ljavax/net/ssl/SSLSocket;Z)V" (socket use-session-tickets)
      (:public :static)
    (when (not (dex-if-nez (dex-invoke-static :self "isSupportedSocket" "(Ljavax/net/ssl/SSLSocket;)Z" socket)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Socket is not a supported socket."))))))
(java-class "Landroid/net/wifi/WifiInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/net/TransportInfo;" "Landroid/os/Parcelable;")
    :access (:public) :source "android/net/wifi/WifiInfo.java")
  (:field "LINK_SPEED_UNITS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "Mbps"))
  (:field "FREQUENCY_UNITS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "MHz"))
  (:field "LINK_SPEED_UNKNOWN" "I" (:public :static :final) -1)
  (:field "INVALID_RSSI" "I" (:static :final) -127)
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getSSID" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "<unknown ssid>")))
  (:method "getBSSID" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getRssi" "()I" () (:public) (java-return (dex-sget :self "INVALID_RSSI" "I")))
  (:method "getLinkSpeed" "()I" () (:public) (java-return (dex-sget :self "LINK_SPEED_UNKNOWN" "I")))
  (:method "getFrequency" "()I" () (:public) (java-return -1))
  (:method "getMacAddress" "()Ljava/lang/String;" () (:public)
    (java-return (dex-const-string "02:00:00:00:00:00")))
  (:method "getIpAddress" "()I" () (:public) (java-return 0))
  (:method "getNetworkId" "()I" () (:public) (java-return -1))
  (:method "getHiddenSSID" "()Z" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/net/wifi/WifiInfo$1;" "()V"))))
(java-class "Landroid/net/wifi/WifiInfo$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/net/wifi/WifiInfo.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/net/wifi/WifiInfo;" (in) (:public)
    (java-return (java-new "Landroid/net/wifi/WifiInfo;" "()V")))
  (:method "newArray" "(I)[Landroid/net/wifi/WifiInfo;" (size) (:public)
    (java-return (dex-new-array "[Landroid/net/wifi/WifiInfo;" size))))
(java-class "Landroid/net/wifi/WifiManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/net/wifi/WifiManager.java")
  (:field "WIFI_STATE_DISABLING" "I" (:public :static :final) 0)
  (:field "WIFI_STATE_DISABLED" "I" (:public :static :final) 1)
  (:field "WIFI_STATE_ENABLING" "I" (:public :static :final) 2)
  (:field "WIFI_STATE_ENABLED" "I" (:public :static :final) 3)
  (:field "WIFI_STATE_UNKNOWN" "I" (:public :static :final) 4)
  (:field "WIFI_STATE_CHANGED_ACTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.net.wifi.WIFI_STATE_CHANGED"))
  (:field "NETWORK_STATE_CHANGED_ACTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.net.wifi.STATE_CHANGE"))
  (:field "RSSI_CHANGED_ACTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.net.wifi.RSSI_CHANGED"))
  (:field "SCAN_RESULTS_AVAILABLE_ACTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.net.wifi.SCAN_RESULTS"))
  (:field "EXTRA_WIFI_STATE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "wifi_state"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isWifiEnabled" "()Z" () (:public) (java-return 0))
  (:method "getWifiState" "()I" () (:public) (java-return (dex-sget :self "WIFI_STATE_DISABLED" "I")))
  (:method "setWifiEnabled" "(Z)Z" (enabled) (:public) (java-return 0))
  (:method "getConnectionInfo" "()Landroid/net/wifi/WifiInfo;" () (:public)
    (java-return (java-new "Landroid/net/wifi/WifiInfo;" "()V")))
  (:method "startScan" "()Z" () (:public) (java-return 0))
  (:method "is5GHzBandSupported" "()Z" () (:public) (java-return 0))
  (:method "calculateSignalLevel" "(II)I" (rssi num-levels) (:public :static)
    (when (dex-if-le rssi -100) (java-return 0))
    (when (dex-if-ge rssi -55) (java-return (dex-sub-int num-levels 1)))
    (java-return (dex-float-to-int (dex-div-float
                                     (dex-mul-float (dex-int-to-float (dex-add-int rssi 100))
                                       (dex-int-to-float (dex-sub-int num-levels 1))) (dex-int-to-float 45))))))
(java-class "Landroid/net/wifi/p2p/WifiP2pManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/net/wifi/p2p/WifiP2pManager.java")
  (:field "WIFI_P2P_STATE_CHANGED_ACTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.net.wifi.p2p.STATE_CHANGED"))
  (:field "EXTRA_WIFI_STATE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "wifi_p2p_state"))
  (:field "WIFI_P2P_STATE_DISABLED" "I" (:public :static :final) 1)
  (:field "WIFI_P2P_STATE_ENABLED" "I" (:public :static :final) 2)
  (:field "ERROR" "I" (:public :static :final) 0)
  (:field "P2P_UNSUPPORTED" "I" (:public :static :final) 1)
  (:field "BUSY" "I" (:public :static :final) 2)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
