;;;; android-security.lisp - Java classes of android-security, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/security/NetworkSecurityPolicy;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/security/NetworkSecurityPolicy.java")
  (:field "INSTANCE" "Landroid/security/NetworkSecurityPolicy;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/security/NetworkSecurityPolicy;" () (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "isCleartextTrafficPermitted" "()Z" () (:public)
    (let ((app (dex-iget-object
                 (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                 "Lsnx/android/app/Package;" "application" "Landroid/content/pm/ApplicationInfo;")))
      (java-return (b2i (or
                          (dex-if-nez (dex-and-int
                                        (dex-iget app "Landroid/content/pm/ApplicationInfo;" "flags" "I")
                                        (dex-sget "Landroid/content/pm/ApplicationInfo;"
                                          "FLAG_USES_CLEARTEXT_TRAFFIC" "I")))
                          (dex-if-lt
                            (dex-iget app "Landroid/content/pm/ApplicationInfo;" "targetSdkVersion" "I") 28))))))
  (:method "isCleartextTrafficPermitted" "(Ljava/lang/String;)Z" (hostname) (:public)
    (java-return (dex-invoke-virtual this :self "isCleartextTrafficPermitted" "()Z")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
(java-class "Landroid/security/keystore/KeyGenParameterSpec;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/security/spec/AlgorithmParameterSpec;")
    :access (:public :final) :source "android/security/keystore/KeyGenParameterSpec.java")
  (:field "alias" "Ljava/lang/String;" (:private :final))
  (:field "purposes" "I" (:private :final))
  (:field "keySize" "I" (:private :final))
  (:field "authValiditySeconds" "I" (:private :final))
  (:field "blockModes" "[Ljava/lang/String;" (:private :final))
  (:field "encryptionPaddings" "[Ljava/lang/String;" (:private :final))
  (:field "authRequired" "Z" (:private :final))
  (:field "strongBox" "Z" (:private :final))
  (:field "subject" "Ljavax/security/auth/x500/X500Principal;" (:private :final))
  (:field "serial" "Ljava/math/BigInteger;" (:private :final))
  (:field "notBefore" "Ljava/util/Date;" (:private :final))
  (:field "notAfter" "Ljava/util/Date;" (:private :final))
  (:method "<init>" "(Landroid/security/keystore/KeyGenParameterSpec$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "alias" "Ljava/lang/String;"
      (dex-iget-object b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "alias"
        "Ljava/lang/String;"))
    (java-set-field "purposes" "I"
      (dex-iget b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "purposes" "I"))
    (java-set-field "keySize" "I"
      (dex-iget b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "keySize" "I"))
    (java-set-field "authValiditySeconds" "I"
      (dex-iget b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "authValiditySeconds" "I"))
    (java-set-field "blockModes" "[Ljava/lang/String;"
      (dex-check-cast "[Ljava/lang/String;"
        (dex-invoke-virtual
          (dex-iget-object b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "blockModes"
            "[Ljava/lang/String;") "[Ljava/lang/String;" "clone" "()Ljava/lang/Object;")))
    (java-set-field "encryptionPaddings" "[Ljava/lang/String;"
      (dex-check-cast "[Ljava/lang/String;"
        (dex-invoke-virtual
          (dex-iget-object b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "encryptionPaddings"
            "[Ljava/lang/String;") "[Ljava/lang/String;" "clone" "()Ljava/lang/Object;")))
    (java-set-field "authRequired" "Z"
      (dex-iget-boolean b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "authRequired" "Z"))
    (java-set-field "strongBox" "Z"
      (dex-iget-boolean b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "strongBox" "Z"))
    (java-set-field "subject" "Ljavax/security/auth/x500/X500Principal;"
      (dex-iget-object b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "subject"
        "Ljavax/security/auth/x500/X500Principal;"))
    (java-set-field "serial" "Ljava/math/BigInteger;"
      (dex-iget-object b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "serial"
        "Ljava/math/BigInteger;"))
    (java-set-field "notBefore" "Ljava/util/Date;"
      (dex-iget-object b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "notBefore"
        "Ljava/util/Date;"))
    (java-set-field "notAfter" "Ljava/util/Date;"
      (dex-iget-object b "Landroid/security/keystore/KeyGenParameterSpec$Builder;" "notAfter"
        "Ljava/util/Date;")))
  (:method "getKeystoreAlias" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "alias" "Ljava/lang/String;")))
  (:method "getPurposes" "()I" () (:public) (java-return (java-field "purposes" "I")))
  (:method "getKeySize" "()I" () (:public) (java-return (java-field "keySize" "I")))
  (:method "getBlockModes" "()[Ljava/lang/String;" () (:public)
    (java-return (dex-check-cast "[Ljava/lang/String;"
                   (dex-invoke-virtual (java-field "blockModes" "[Ljava/lang/String;") "[Ljava/lang/String;"
                     "clone" "()Ljava/lang/Object;"))))
  (:method "getEncryptionPaddings" "()[Ljava/lang/String;" () (:public)
    (java-return (dex-check-cast "[Ljava/lang/String;"
                   (dex-invoke-virtual (java-field "encryptionPaddings" "[Ljava/lang/String;")
                     "[Ljava/lang/String;" "clone" "()Ljava/lang/Object;"))))
  (:method "isUserAuthenticationRequired" "()Z" () (:public) (java-return (java-field "authRequired" "Z")))
  (:method "getUserAuthenticationValidityDurationSeconds" "()I" () (:public)
    (java-return (java-field "authValiditySeconds" "I")))
  (:method "isStrongBoxBacked" "()Z" () (:public) (java-return (java-field "strongBox" "Z")))
  (:method "getCertificateSubject" "()Ljavax/security/auth/x500/X500Principal;" () (:public)
    (java-return (java-field "subject" "Ljavax/security/auth/x500/X500Principal;")))
  (:method "getCertificateSerialNumber" "()Ljava/math/BigInteger;" () (:public)
    (java-return (java-field "serial" "Ljava/math/BigInteger;")))
  (:method "getCertificateNotBefore" "()Ljava/util/Date;" () (:public)
    (java-return (java-field "notBefore" "Ljava/util/Date;")))
  (:method "getCertificateNotAfter" "()Ljava/util/Date;" () (:public)
    (java-return (java-field "notAfter" "Ljava/util/Date;"))))
(java-class "Landroid/security/keystore/KeyGenParameterSpec$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/security/keystore/KeyGenParameterSpec.java"
    :outer "Landroid/security/keystore/KeyGenParameterSpec;")
  (:field "alias" "Ljava/lang/String;" (:private :final))
  (:field "purposes" "I" (:private :final))
  (:field "keySize" "I" (:private))
  (:field "authValiditySeconds" "I" (:private))
  (:field "blockModes" "[Ljava/lang/String;" (:private))
  (:field "encryptionPaddings" "[Ljava/lang/String;" (:private))
  (:field "authRequired" "Z" (:private))
  (:field "strongBox" "Z" (:private))
  (:field "subject" "Ljavax/security/auth/x500/X500Principal;" (:private))
  (:field "serial" "Ljava/math/BigInteger;" (:private))
  (:field "notBefore" "Ljava/util/Date;" (:private))
  (:field "notAfter" "Ljava/util/Date;" (:private))
  (:method "<init>" "(Ljava/lang/String;I)V" (keystore-alias purposes) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keySize" "I" -1)
    (java-set-field "blockModes" "[Ljava/lang/String;" (dex-new-array "[Ljava/lang/String;" 0))
    (java-set-field "encryptionPaddings" "[Ljava/lang/String;" (dex-new-array "[Ljava/lang/String;" 0))
    (java-set-field "subject" "Ljavax/security/auth/x500/X500Principal;"
      (java-new "Ljavax/security/auth/x500/X500Principal;" "(Ljava/lang/String;)V"
        (dex-const-string "CN=fake")))
    (java-set-field "serial" "Ljava/math/BigInteger;"
      (dex-sget-object "Ljava/math/BigInteger;" "ONE" "Ljava/math/BigInteger;"))
    (java-set-field "notBefore" "Ljava/util/Date;" (java-new "Ljava/util/Date;" "(J)V" (dex-int-to-long 0)))
    (java-set-field "notAfter" "Ljava/util/Date;" (java-new "Ljava/util/Date;" "(J)V" 2461449600000))
    (when (dex-if-eqz keystore-alias)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "keystoreAlias == null"))))
    (when (dex-if-nez (dex-invoke-virtual keystore-alias "Ljava/lang/String;" "isEmpty" "()Z"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "keystoreAlias must not be empty"))))
    (java-set-field "alias" "Ljava/lang/String;" keystore-alias)
    (java-set-field "purposes" "I" purposes))
  (:method "setKeySize" "(I)Landroid/security/keystore/KeyGenParameterSpec$Builder;" (key-size) (:public)
    (java-set-field "keySize" "I" key-size)
    (java-return this))
  (:method "setBlockModes" "([Ljava/lang/String;)Landroid/security/keystore/KeyGenParameterSpec$Builder;"
      (block-modes) (:public :varargs)
    (java-set-field "blockModes" "[Ljava/lang/String;"
      (if (dex-if-nez block-modes)
        (dex-check-cast "[Ljava/lang/String;"
          (dex-invoke-virtual block-modes "[Ljava/lang/String;" "clone" "()Ljava/lang/Object;"))
        (dex-new-array "[Ljava/lang/String;" 0)))
    (java-return this))
  (:method "setEncryptionPaddings"
      "([Ljava/lang/String;)Landroid/security/keystore/KeyGenParameterSpec$Builder;" (paddings)
      (:public :varargs)
    (java-set-field "encryptionPaddings" "[Ljava/lang/String;"
      (if (dex-if-nez paddings)
        (dex-check-cast "[Ljava/lang/String;"
          (dex-invoke-virtual paddings "[Ljava/lang/String;" "clone" "()Ljava/lang/Object;"))
        (dex-new-array "[Ljava/lang/String;" 0)))
    (java-return this))
  (:method "setUserAuthenticationRequired" "(Z)Landroid/security/keystore/KeyGenParameterSpec$Builder;"
      (required) (:public)
    (java-set-field "authRequired" "Z" required)
    (java-return this))
  (:method "setUserAuthenticationValidityDurationSeconds"
      "(I)Landroid/security/keystore/KeyGenParameterSpec$Builder;" (seconds) (:public)
    (java-set-field "authValiditySeconds" "I" seconds)
    (java-return this))
  (:method "setIsStrongBoxBacked" "(Z)Landroid/security/keystore/KeyGenParameterSpec$Builder;"
      (is-strong-box-backed) (:public)
    (java-set-field "strongBox" "Z" is-strong-box-backed)
    (java-return this))
  (:method "setCertificateSubject"
      "(Ljavax/security/auth/x500/X500Principal;)Landroid/security/keystore/KeyGenParameterSpec$Builder;"
      (subject) (:public)
    (java-set-field "subject" "Ljavax/security/auth/x500/X500Principal;" subject)
    (java-return this))
  (:method "setCertificateSerialNumber"
      "(Ljava/math/BigInteger;)Landroid/security/keystore/KeyGenParameterSpec$Builder;" (serial-number)
      (:public)
    (java-set-field "serial" "Ljava/math/BigInteger;" serial-number)
    (java-return this))
  (:method "setCertificateNotBefore"
      "(Ljava/util/Date;)Landroid/security/keystore/KeyGenParameterSpec$Builder;" (date) (:public)
    (java-set-field "notBefore" "Ljava/util/Date;" date)
    (java-return this))
  (:method "setCertificateNotAfter"
      "(Ljava/util/Date;)Landroid/security/keystore/KeyGenParameterSpec$Builder;" (date) (:public)
    (java-set-field "notAfter" "Ljava/util/Date;" date)
    (java-return this))
  (:method "build" "()Landroid/security/keystore/KeyGenParameterSpec;" () (:public)
    (java-return (java-new "Landroid/security/keystore/KeyGenParameterSpec;"
                   "(Landroid/security/keystore/KeyGenParameterSpec$Builder;)V" this))))
