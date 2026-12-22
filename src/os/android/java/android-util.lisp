;;;; android-util.lisp - Java classes of android-util, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/util/AndroidException;"
  (:super "Ljava/lang/Exception;" :access (:public) :source "android/util/AndroidException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;)V" name))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (name cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" name
      cause))
  (:method "<init>" "(Ljava/lang/Exception;)V" (cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/Throwable;)V" cause)))
(java-class "Landroid/util/AndroidRuntimeException;"
  (:super "Ljava/lang/RuntimeException;" :access (:public) :source "android/util/AndroidRuntimeException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "(Ljava/lang/String;)V" name))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (name cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" name cause))
  (:method "<init>" "(Ljava/lang/Exception;)V" (cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "(Ljava/lang/Throwable;)V" cause)))
(java-class "Landroid/util/AtomicFile;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/util/AtomicFile.java")
  (:field "baseName" "Ljava/io/File;" (:private :final))
  (:field "newName" "Ljava/io/File;" (:private :final))
  (:field "legacyBackupName" "Ljava/io/File;" (:private :final))
  (:method "<init>" "(Ljava/io/File;)V" (base-name) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "baseName" "Ljava/io/File;" base-name)
    (java-set-field "newName" "Ljava/io/File;"
      (java-new "Ljava/io/File;" "(Ljava/lang/String;)V"
        (java-string
          ("Ljava/lang/String;" (dex-invoke-virtual base-name "Ljava/io/File;" "getPath"
                                  "()Ljava/lang/String;")) ".new")))
    (java-set-field "legacyBackupName" "Ljava/io/File;"
      (java-new "Ljava/io/File;" "(Ljava/lang/String;)V"
        (java-string
          ("Ljava/lang/String;" (dex-invoke-virtual base-name "Ljava/io/File;" "getPath"
                                  "()Ljava/lang/String;")) ".bak"))))
  (:method "getBaseFile" "()Ljava/io/File;" () (:public)
    (java-return (java-field "baseName" "Ljava/io/File;")))
  (:method "delete" "()V" () (:public)
    (dex-invoke-virtual (java-field "baseName" "Ljava/io/File;") "Ljava/io/File;" "delete" "()Z")
    (dex-invoke-virtual (java-field "newName" "Ljava/io/File;") "Ljava/io/File;" "delete" "()Z")
    (dex-invoke-virtual (java-field "legacyBackupName" "Ljava/io/File;") "Ljava/io/File;" "delete" "()Z"))
  (:method "exists" "()Z" () (:public)
    (java-return (b2i (or
                        (dex-if-nez (dex-invoke-virtual (java-field "baseName" "Ljava/io/File;")
                                      "Ljava/io/File;" "exists" "()Z"))
                        (dex-if-nez (dex-invoke-virtual (java-field "legacyBackupName" "Ljava/io/File;")
                                      "Ljava/io/File;" "exists" "()Z"))))))
  (:method "startWrite" "()Ljava/io/FileOutputStream;" () (:public)
    (when (dex-if-nez (dex-invoke-virtual (java-field "legacyBackupName" "Ljava/io/File;") "Ljava/io/File;"
                        "exists" "()Z"))
      (dex-invoke-virtual (java-field "legacyBackupName" "Ljava/io/File;") "Ljava/io/File;" "renameTo"
        "(Ljava/io/File;)Z" (java-field "baseName" "Ljava/io/File;")))
    (dex-try
      (java-return (java-new "Ljava/io/FileOutputStream;" "(Ljava/io/File;)V"
                     (java-field "newName" "Ljava/io/File;")))
      (:catch ("Ljava/io/FileNotFoundException;") e
        (let ((parent (dex-invoke-virtual (java-field "newName" "Ljava/io/File;") "Ljava/io/File;"
                        "getParentFile" "()Ljava/io/File;")))
          (when (or
                  (dex-if-eqz parent)
                  (not (dex-if-nez (dex-invoke-virtual parent "Ljava/io/File;" "mkdirs" "()Z"))))
            (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                         (java-string "Failed to create directory for "
                           ("Ljava/lang/Object;" (java-field "newName" "Ljava/io/File;"))))))
          (java-return (java-new "Ljava/io/FileOutputStream;" "(Ljava/io/File;)V"
                         (java-field "newName" "Ljava/io/File;")))))))
  (:method "finishWrite" "(Ljava/io/FileOutputStream;)V" (str) (:public)
    (when (dex-if-eqz str) (java-return))
    (dex-try
      (dex-invoke-virtual
        (dex-invoke-virtual str "Ljava/io/FileOutputStream;" "getFD" "()Ljava/io/FileDescriptor;")
        "Ljava/io/FileDescriptor;" "sync" "()V")
      (:catch ("Ljava/io/IOException;") e))
    (dex-try
      (dex-invoke-virtual str "Ljava/io/FileOutputStream;" "close" "()V")
      (:catch ("Ljava/io/IOException;") e-2))
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "newName" "Ljava/io/File;") "Ljava/io/File;"
                             "renameTo" "(Ljava/io/File;)Z" (java-field "baseName" "Ljava/io/File;"))))
      (progn
        (dex-invoke-virtual (java-field "baseName" "Ljava/io/File;") "Ljava/io/File;" "delete" "()Z")
        (dex-invoke-virtual (java-field "newName" "Ljava/io/File;") "Ljava/io/File;" "renameTo"
          "(Ljava/io/File;)Z" (java-field "baseName" "Ljava/io/File;")))))
  (:method "failWrite" "(Ljava/io/FileOutputStream;)V" (str) (:public)
    (when (dex-if-eqz str) (java-return))
    (dex-try
      (dex-invoke-virtual str "Ljava/io/FileOutputStream;" "close" "()V")
      (:catch ("Ljava/io/IOException;") e))
    (dex-invoke-virtual (java-field "newName" "Ljava/io/File;") "Ljava/io/File;" "delete" "()Z"))
  (:method "openRead" "()Ljava/io/FileInputStream;" () (:public)
    (when (dex-if-nez (dex-invoke-virtual (java-field "legacyBackupName" "Ljava/io/File;") "Ljava/io/File;"
                        "exists" "()Z"))
      (dex-invoke-virtual (java-field "legacyBackupName" "Ljava/io/File;") "Ljava/io/File;" "renameTo"
        "(Ljava/io/File;)Z" (java-field "baseName" "Ljava/io/File;")))
    (when (and
            (dex-if-nez (dex-invoke-virtual (java-field "newName" "Ljava/io/File;") "Ljava/io/File;" "exists"
                          "()Z"))
            (dex-if-nez (dex-invoke-virtual (java-field "baseName" "Ljava/io/File;") "Ljava/io/File;" "exists"
                          "()Z")))
      (dex-invoke-virtual (java-field "newName" "Ljava/io/File;") "Ljava/io/File;" "delete" "()Z"))
    (java-return (java-new "Ljava/io/FileInputStream;" "(Ljava/io/File;)V"
                   (java-field "baseName" "Ljava/io/File;"))))
  (:method "getLastModifiedTime" "()J" () (:public)
    (java-return (dex-invoke-virtual (java-field "baseName" "Ljava/io/File;") "Ljava/io/File;" "lastModified"
                   "()J")))
  (:method "readFully" "()[B" () (:public)
    (dex-try-with ((in (dex-invoke-virtual this :self "openRead" "()Ljava/io/FileInputStream;")))
      (java-return (dex-invoke-virtual in "Ljava/io/FileInputStream;" "readAllBytes" "()[B"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "AtomicFile[" ("Ljava/lang/Object;" (java-field "baseName" "Ljava/io/File;"))
                   "]"))))
(java-class "Landroid/util/AttributeSet;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/util/AttributeSet.java")
  (:method "getAttributeCount" "()I" () (:public :abstract))
  (:method "getAttributeNamespace" "(I)Ljava/lang/String;" (index) (:public) (java-return 0))
  (:method "getAttributeName" "(I)Ljava/lang/String;" (index) (:public :abstract))
  (:method "getAttributeValue" "(I)Ljava/lang/String;" (index) (:public :abstract))
  (:method "getAttributeValue" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (namespace name)
      (:public :abstract))
  (:method "getPositionDescription" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getAttributeNameResource" "(I)I" (index) (:public :abstract))
  (:method "getAttributeListValue" "(Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;I)I"
      (namespace attribute options default-value) (:public :abstract))
  (:method "getAttributeBooleanValue" "(Ljava/lang/String;Ljava/lang/String;Z)Z"
      (namespace attribute default-value) (:public :abstract))
  (:method "getAttributeResourceValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
      (namespace attribute default-value) (:public :abstract))
  (:method "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
      (namespace attribute default-value) (:public :abstract))
  (:method "getAttributeUnsignedIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
      (namespace attribute default-value) (:public :abstract))
  (:method "getAttributeFloatValue" "(Ljava/lang/String;Ljava/lang/String;F)F"
      (namespace attribute default-value) (:public :abstract))
  (:method "getAttributeListValue" "(I[Ljava/lang/String;I)I" (index options default-value)
      (:public :abstract))
  (:method "getAttributeBooleanValue" "(IZ)Z" (index default-value) (:public :abstract))
  (:method "getAttributeResourceValue" "(II)I" (index default-value) (:public :abstract))
  (:method "getAttributeIntValue" "(II)I" (index default-value) (:public :abstract))
  (:method "getAttributeUnsignedIntValue" "(II)I" (index default-value) (:public :abstract))
  (:method "getAttributeFloatValue" "(IF)F" (index default-value) (:public :abstract))
  (:method "getIdAttribute" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getClassAttribute" "()Ljava/lang/String;" () (:public :abstract))
  (:method "getIdAttributeResourceValue" "(I)I" (default-value) (:public :abstract))
  (:method "getStyleAttribute" "()I" () (:public :abstract)))
(java-class "Landroid/util/Base64;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/util/Base64.java")
  (:field "DEFAULT" "I" (:public :static :final) 0)
  (:field "NO_PADDING" "I" (:public :static :final) 1)
  (:field "NO_WRAP" "I" (:public :static :final) 2)
  (:field "CRLF" "I" (:public :static :final) 4)
  (:field "URL_SAFE" "I" (:public :static :final) 8)
  (:field "NO_CLOSE" "I" (:public :static :final) 16)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "decode" "(Ljava/lang/String;I)[B" (str flags) (:public :static)
    (java-return (dex-invoke-static :self "decode" "([BI)[B"
                   (dex-invoke-virtual str "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
                     (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "US_ASCII"
                       "Ljava/nio/charset/Charset;")) flags)))
  (:method "decode" "([BI)[B" (input flags) (:public :static)
    (java-return (dex-invoke-static :self "decode" "([BIII)[B" input 0 (dex-array-length input) flags)))
  (:method "decode" "([BIII)[B" (input offset len flags) (:public :static)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "(I)V" len)))
      (let* ((i offset))
        (java-loop ((dex-if-lt i (dex-add-int offset len)) (setq i (dex-add-int i 1)))
          (let ((c (dex-int-to-char (dex-and-int (dex-aget-byte input i) 255))))
            (when (or (or (or (dex-if-eq c 10) (dex-if-eq c 13)) (dex-if-eq c 32)) (dex-if-eq c 9))
              (return-from continue))
            (when (dex-if-nez (dex-and-int flags (dex-sget :self "URL_SAFE" "I")))
              (setq c (if (dex-if-eq c 45) 43 (if (dex-if-eq c 95) 47 c))))
            (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" c))))
      (java-loop ((dex-if-nez (dex-rem-int (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "length" "()I") 4)))
        (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 61))
      (dex-try
        (java-return (dex-invoke-virtual
                       (dex-invoke-static "Ljava/util/Base64;" "getDecoder" "()Ljava/util/Base64$Decoder;")
                       "Ljava/util/Base64$Decoder;" "decode" "(Ljava/lang/String;)[B"
                       (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))
        (:catch ("Ljava/lang/IllegalArgumentException;") e
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;"
                       "(Ljava/lang/String;Ljava/lang/Throwable;)V" (dex-const-string "bad base-64") e))))))
  (:method "encodeToString" "([BI)Ljava/lang/String;" (input flags) (:public :static)
    (java-return (dex-invoke-static :self "encodeToString" "([BIII)Ljava/lang/String;" input 0
                   (dex-array-length input) flags)))
  (:method "encodeToString" "([BIII)Ljava/lang/String;" (input offset len flags) (:public :static)
    (java-return (java-new "Ljava/lang/String;" "([BLjava/nio/charset/Charset;)V"
                   (dex-invoke-static :self "encode" "([BIII)[B" input offset len flags)
                   (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "US_ASCII"
                     "Ljava/nio/charset/Charset;"))))
  (:method "encode" "([BI)[B" (input flags) (:public :static)
    (java-return (dex-invoke-static :self "encode" "([BIII)[B" input 0 (dex-array-length input) flags)))
  (:method "encode" "([BIII)[B" (input offset len flags) (:public :static)
    (let ((part (dex-invoke-static "Ljava/util/Arrays;" "copyOfRange" "([BII)[B" input offset
                  (dex-add-int offset len))))
      (let ((e (if (dex-if-nez (dex-and-int flags (dex-sget :self "URL_SAFE" "I")))
                 (dex-invoke-static "Ljava/util/Base64;" "getUrlEncoder" "()Ljava/util/Base64$Encoder;")
                 (dex-invoke-static "Ljava/util/Base64;" "getEncoder" "()Ljava/util/Base64$Encoder;"))))
        (when (dex-if-nez (dex-and-int flags (dex-sget :self "NO_PADDING" "I")))
          (setq e (dex-invoke-virtual e "Ljava/util/Base64$Encoder;" "withoutPadding"
                    "()Ljava/util/Base64$Encoder;")))
        (let ((s (dex-invoke-virtual e "Ljava/util/Base64$Encoder;" "encodeToString" "([B)Ljava/lang/String;"
                   part)))
          (when (dex-if-eqz (dex-and-int flags (dex-sget :self "NO_WRAP" "I")))
            (let ((nl (if (dex-if-nez (dex-and-int flags (dex-sget :self "CRLF" "I")))
                        (dex-const-string (dex-utf16 13 10))
                        (dex-const-string (dex-utf16 10)))))
              (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
                (let* ((i 0))
                  (java-loop ((dex-if-lt i (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I"))
                              (setq i (dex-add-int i 76)))
                    (dex-invoke-virtual
                      (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                        "(Ljava/lang/CharSequence;II)Ljava/lang/StringBuilder;" s i
                        (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                          (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I") (dex-add-int i 76)))
                      "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" nl)))
                (setq s (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))))
          (java-return (dex-invoke-virtual s "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
                         (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "US_ASCII"
                           "Ljava/nio/charset/Charset;"))))))))
(java-class "Landroid/util/Base64OutputStream;"
  (:super "Ljava/io/FilterOutputStream;" :access (:public) :source "android/util/Base64OutputStream.java")
  (:field "flags" "I" (:private :final))
  (:field "pending" "Ljava/io/ByteArrayOutputStream;" (:private :final))
  (:field "closed" "Z" (:private))
  (:method "<init>" "(Ljava/io/OutputStream;I)V" (out flags) (:public :constructor)
    (dex-invoke-direct this "Ljava/io/FilterOutputStream;" "<init>" "(Ljava/io/OutputStream;)V" out)
    (java-set-field "pending" "Ljava/io/ByteArrayOutputStream;"
      (java-new "Ljava/io/ByteArrayOutputStream;" "()V"))
    (java-set-field "flags" "I" flags))
  (:method "write" "(I)V" (b) (:public)
    (dex-invoke-virtual (java-field "pending" "Ljava/io/ByteArrayOutputStream;")
      "Ljava/io/ByteArrayOutputStream;" "write" "(I)V" b))
  (:method "write" "([BII)V" (b off len) (:public)
    (dex-invoke-virtual (java-field "pending" "Ljava/io/ByteArrayOutputStream;")
      "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V" b off len))
  (:method "close" "()V" () (:public)
    (when (dex-if-nez (java-field "closed" "Z")) (java-return))
    (java-set-field "closed" "Z" 1)
    (dex-invoke-virtual (dex-iget-object this "Ljava/io/FilterOutputStream;" "out" "Ljava/io/OutputStream;")
      "Ljava/io/OutputStream;" "write" "([B)V"
      (dex-invoke-static "Landroid/util/Base64;" "encode" "([BI)[B"
        (dex-invoke-virtual (java-field "pending" "Ljava/io/ByteArrayOutputStream;")
          "Ljava/io/ByteArrayOutputStream;" "toByteArray" "()[B") (java-field "flags" "I")))
    (if (dex-if-nez (dex-and-int (java-field "flags" "I") (dex-sget "Landroid/util/Base64;" "NO_CLOSE" "I")))
      (dex-invoke-virtual (dex-iget-object this "Ljava/io/FilterOutputStream;" "out" "Ljava/io/OutputStream;")
        "Ljava/io/OutputStream;" "flush" "()V")
      (dex-invoke-virtual (dex-iget-object this "Ljava/io/FilterOutputStream;" "out" "Ljava/io/OutputStream;")
        "Ljava/io/OutputStream;" "close" "()V"))))
(java-class "Landroid/util/DisplayMetrics;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/util/DisplayMetrics.java")
  (:field "DENSITY_LOW" "I" (:public :static :final) 120)
  (:field "DENSITY_MEDIUM" "I" (:public :static :final) 160)
  (:field "DENSITY_TV" "I" (:public :static :final) 213)
  (:field "DENSITY_HIGH" "I" (:public :static :final) 240)
  (:field "DENSITY_XHIGH" "I" (:public :static :final) 320)
  (:field "DENSITY_400" "I" (:public :static :final) 400)
  (:field "DENSITY_XXHIGH" "I" (:public :static :final) 480)
  (:field "DENSITY_XXXHIGH" "I" (:public :static :final) 640)
  (:field "DENSITY_DEFAULT" "I" (:public :static :final) 160)
  (:field "DENSITY_DEFAULT_SCALE" "F" (:public :static :final) (dex-const-float #x3BCCCCCD))
  (:field "DENSITY_DEVICE_STABLE" "I" (:public :static))
  (:field "widthPixels" "I" (:public))
  (:field "heightPixels" "I" (:public))
  (:field "density" "F" (:public))
  (:field "densityDpi" "I" (:public))
  (:field "scaledDensity" "F" (:public))
  (:field "xdpi" "F" (:public))
  (:field "ydpi" "F" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setTo" "(Landroid/util/DisplayMetrics;)V" (o) (:public)
    (when (dex-if-eq this o) (java-return))
    (java-set-field "widthPixels" "I" (dex-iget o :self "widthPixels" "I"))
    (java-set-field "heightPixels" "I" (dex-iget o :self "heightPixels" "I"))
    (java-set-field "density" "F" (dex-iget o :self "density" "F"))
    (java-set-field "densityDpi" "I" (dex-iget o :self "densityDpi" "I"))
    (java-set-field "scaledDensity" "F" (dex-iget o :self "scaledDensity" "F"))
    (java-set-field "xdpi" "F" (dex-iget o :self "xdpi" "F"))
    (java-set-field "ydpi" "F" (dex-iget o :self "ydpi" "F")))
  (:method "setToDefaults" "()V" () (:public)
    (java-set-field "widthPixels" "I" 0)
    (java-set-field "heightPixels" "I" 0)
    (java-set-field "density" "F"
      (dex-div-float (dex-int-to-float (dex-sget :self "DENSITY_DEVICE_STABLE" "I"))
        (dex-int-to-float (dex-sget :self "DENSITY_DEFAULT" "I"))))
    (java-set-field "densityDpi" "I" (dex-sget :self "DENSITY_DEVICE_STABLE" "I"))
    (java-set-field "scaledDensity" "F" (java-field "density" "F"))
    (java-set-field "xdpi" "F" (dex-int-to-float (dex-sget :self "DENSITY_DEVICE_STABLE" "I")))
    (java-set-field "ydpi" "F" (dex-int-to-float (dex-sget :self "DENSITY_DEVICE_STABLE" "I"))))
  (:method "equals" "(Landroid/util/DisplayMetrics;)Z" (o) (:public)
    (java-return (b2i (and
                        (and
                          (and
                            (and
                              (and
                                (and
                                  (and
                                    (dex-if-nez o)
                                    (dex-if-eq (java-field "widthPixels" "I")
                                      (dex-iget o :self "widthPixels" "I")))
                                  (dex-if-eq (java-field "heightPixels" "I")
                                    (dex-iget o :self "heightPixels" "I")))
                                (dex-if-eqz (dex-cmpl-float (java-field "density" "F")
                                              (dex-iget o :self "density" "F"))))
                              (dex-if-eq (java-field "densityDpi" "I") (dex-iget o :self "densityDpi" "I")))
                            (dex-if-eqz (dex-cmpl-float (java-field "scaledDensity" "F")
                                          (dex-iget o :self "scaledDensity" "F"))))
                          (dex-if-eqz (dex-cmpl-float (java-field "xdpi" "F") (dex-iget o :self "xdpi" "F"))))
                        (dex-if-eqz (dex-cmpl-float (java-field "ydpi" "F") (dex-iget o :self "ydpi" "F")))))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((d 0))
      (block method
        (java-return (b2i (and
                            (java-instance d :self o)
                            (dex-if-nez (dex-invoke-virtual this :self "equals"
                                          "(Landroid/util/DisplayMetrics;)Z" d))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-mul-int (dex-mul-int (java-field "widthPixels" "I") (java-field "heightPixels" "I"))
                   (java-field "densityDpi" "I"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "DisplayMetrics{density=" ("F" (java-field "density" "F")) ", width="
                   ("I" (java-field "widthPixels" "I")) ", height=" ("I" (java-field "heightPixels" "I"))
                   ", scaledDensity=" ("F" (java-field "scaledDensity" "F")) ", xdpi="
                   ("F" (java-field "xdpi" "F")) ", ydpi=" ("F" (java-field "ydpi" "F")) "}")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput :self "DENSITY_DEVICE_STABLE" "I" (dex-sget :self "DENSITY_XHIGH" "I"))))
(java-class "Landroid/util/EventLog;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/util/EventLog.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "writeEvent" "(II)I" (tag value) (:public :static) (java-return 0))
  (:method "writeEvent" "(IJ)I" (tag value) (:public :static) (java-return 0))
  (:method "writeEvent" "(IF)I" (tag value) (:public :static) (java-return 0))
  (:method "writeEvent" "(ILjava/lang/String;)I" (tag str) (:public :static) (java-return 0))
  (:method "writeEvent" "(I[Ljava/lang/Object;)I" (tag list) (:public :static :varargs) (java-return 0))
  (:method "getTagName" "(I)Ljava/lang/String;" (tag) (:public :static) (java-return 0))
  (:method "getTagCode" "(Ljava/lang/String;)I" (name) (:public :static) (java-return -1)))
(java-class "Landroid/util/Half;"
  (:super "Ljava/lang/Number;" :interfaces ("Ljava/lang/Comparable;") :access (:public :final)
    :source "android/util/Half.java")
  (:field "SIZE" "I" (:public :static :final) 16)
  (:field "EPSILON" "S" (:public :static :final) 5120)
  (:field "LOWEST_VALUE" "S" (:public :static :final) -1025)
  (:field "MAX_VALUE" "S" (:public :static :final) 31743)
  (:field "MIN_NORMAL" "S" (:public :static :final) 1024)
  (:field "MIN_VALUE" "S" (:public :static :final) 1)
  (:field "NaN" "S" (:public :static :final) 32256)
  (:field "NEGATIVE_INFINITY" "S" (:public :static :final) -1024)
  (:field "NEGATIVE_ZERO" "S" (:public :static :final) -32768)
  (:field "POSITIVE_INFINITY" "S" (:public :static :final) 31744)
  (:field "POSITIVE_ZERO" "S" (:public :static :final) 0)
  (:field "MAX_EXPONENT" "I" (:public :static :final) 15)
  (:field "MIN_EXPONENT" "I" (:public :static :final) -14)
  (:field "value" "S" (:private :final))
  (:method "<init>" "(S)V" (value) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Number;" "<init>" "()V")
    (java-set-field "value" "S" value))
  (:method "<init>" "(F)V" (value) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Number;" "<init>" "()V")
    (java-set-field "value" "S" (dex-invoke-static :self "toHalf" "(F)S" value)))
  (:method "<init>" "(D)V" (value) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Number;" "<init>" "()V")
    (java-set-field "value" "S" (dex-invoke-static :self "toHalf" "(F)S" (dex-double-to-float value))))
  (:method "<init>" "(Ljava/lang/String;)V" (s) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Number;" "<init>" "()V")
    (java-set-field "value" "S"
      (dex-invoke-static :self "toHalf" "(F)S"
        (dex-invoke-static "Ljava/lang/Float;" "parseFloat" "(Ljava/lang/String;)F" s))))
  (:method "valueOf" "(S)Landroid/util/Half;" (h) (:public :static) (java-return (java-new :self "(S)V" h)))
  (:method "valueOf" "(F)Landroid/util/Half;" (f) (:public :static) (java-return (java-new :self "(F)V" f)))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/util/Half;" (s) (:public :static)
    (java-return (java-new :self "(Ljava/lang/String;)V" s)))
  (:method "halfValue" "()S" () (:public) (java-return (java-field "value" "S")))
  (:method "byteValue" "()B" () (:public)
    (java-return (dex-int-to-byte (dex-float-to-int (dex-invoke-static :self "toFloat" "(S)F"
                                                      (java-field "value" "S"))))))
  (:method "shortValue" "()S" () (:public)
    (java-return (dex-int-to-short (dex-float-to-int (dex-invoke-static :self "toFloat" "(S)F"
                                                       (java-field "value" "S"))))))
  (:method "intValue" "()I" () (:public)
    (java-return (dex-float-to-int (dex-invoke-static :self "toFloat" "(S)F" (java-field "value" "S")))))
  (:method "longValue" "()J" () (:public)
    (java-return (dex-float-to-long (dex-invoke-static :self "toFloat" "(S)F" (java-field "value" "S")))))
  (:method "floatValue" "()F" () (:public)
    (java-return (dex-invoke-static :self "toFloat" "(S)F" (java-field "value" "S"))))
  (:method "doubleValue" "()D" () (:public)
    (java-return (dex-float-to-double (dex-invoke-static :self "toFloat" "(S)F" (java-field "value" "S")))))
  (:method "isNaN" "()Z" () (:public)
    (java-return (dex-invoke-static :self "isNaN" "(S)Z" (java-field "value" "S"))))
  (:method "isNaN" "(S)Z" (h) (:public :static) (java-return (b2i (dex-if-gt (dex-and-int h 32767) 31744))))
  (:method "isInfinite" "(S)Z" (h) (:public :static)
    (java-return (b2i (dex-if-eq (dex-and-int h 32767) 31744))))
  (:method "halfToIntBits" "(S)I" (h) (:public :static)
    (java-return (if (dex-if-nez (dex-invoke-static :self "isNaN" "(S)Z" h))
                   (dex-sget-short :self "NaN" "S")
                   (dex-and-int h 65535))))
  (:method "halfToRawIntBits" "(S)I" (h) (:public :static) (java-return (dex-and-int h 65535)))
  (:method "intBitsToHalf" "(I)S" (bits) (:public :static) (java-return (dex-int-to-short bits)))
  (:method "toFloat" "(S)F" (h) (:public :static)
    (let ((bits (dex-and-int h 65535)))
      (let ((sign (dex-shl-int (dex-and-int bits 32768) 16)))
        (let ((exp (dex-and-int (dex-ushr-int bits 10) 31)))
          (let ((mant (dex-and-int bits 1023)))
            (when (dex-if-eqz exp)
              (let ((f (dex-invoke-static "Ljava/lang/Math;" "scalb" "(FI)F" (dex-int-to-float mant) -24)))
                (java-return (if (dex-if-nez sign) (dex-neg-float f) f))))
            (when (dex-if-eq exp 31)
              (java-return (dex-invoke-static "Ljava/lang/Float;" "intBitsToFloat" "(I)F"
                             (dex-or-int (dex-or-int sign 2139095040) (dex-shl-int mant 13)))))
            (java-return (dex-invoke-static "Ljava/lang/Float;" "intBitsToFloat" "(I)F"
                           (dex-or-int (dex-or-int sign (dex-shl-int (dex-add-int exp 112) 23))
                             (dex-shl-int mant 13)))))))))
  (:method "toHalf" "(F)S" (f) (:public :static)
    (let ((bits (dex-invoke-static "Ljava/lang/Float;" "floatToRawIntBits" "(F)I" f)))
      (let ((sign (dex-and-int (dex-ushr-int bits 16) 32768)))
        (let ((exp (dex-and-int (dex-ushr-int bits 23) 255)))
          (let ((mant (dex-and-int bits 8388607)))
            (when (dex-if-eq exp 255)
              (java-return (dex-int-to-short (dex-or-int (dex-or-int sign 31744) (if (dex-if-nez mant) 512 0)))))
            (let ((e (dex-sub-int exp 112)))
              (when (dex-if-ge e 31) (java-return (dex-int-to-short (dex-or-int sign 31744))))
              (when (dex-if-lez e)
                (progn
                  (when (dex-if-lt e -10) (java-return (dex-int-to-short sign)))
                  (setq mant (dex-or-int mant 8388608))
                  (let ((shift (dex-sub-int 14 e)))
                    (let ((half (dex-shr-int mant shift)))
                      (let ((rem (dex-and-int mant (dex-sub-int (dex-shl-int 1 shift) 1))))
                        (let ((mid (dex-shl-int 1 (dex-sub-int shift 1))))
                          (when (or
                                  (dex-if-gt rem mid)
                                  (and (dex-if-eq rem mid) (dex-if-nez (dex-and-int half 1))))
                            (setq half (dex-add-int half 1)))
                          (java-return (dex-int-to-short (dex-or-int sign half)))))))))
              (let ((half-2 (dex-or-int (dex-shl-int e 10) (dex-shr-int mant 13))))
                (let ((rem-2 (dex-and-int mant 8191)))
                  (when (or
                          (dex-if-gt rem-2 4096)
                          (and (dex-if-eq rem-2 4096) (dex-if-nez (dex-and-int half-2 1))))
                    (setq half-2 (dex-add-int half-2 1)))
                  (java-return (dex-int-to-short (dex-or-int sign half-2)))))))))))
  (:method "toString" "(S)Ljava/lang/String;" (h) (:public :static)
    (java-return (dex-invoke-static "Lsnx/dalvik/Digits;" "toString" "(F)Ljava/lang/String;"
                   (dex-invoke-static :self "toFloat" "(S)F" h))))
  (:method "compare" "(SS)I" (x y) (:public :static)
    (java-return (dex-invoke-static "Ljava/lang/Float;" "compare" "(FF)I"
                   (dex-invoke-static :self "toFloat" "(S)F" x) (dex-invoke-static :self "toFloat" "(S)F" y))))
  (:method "compareTo" "(Landroid/util/Half;)I" (h) (:public)
    (java-return (dex-invoke-static :self "compare" "(SS)I" (java-field "value" "S")
                   (dex-iget-short h :self "value" "S"))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((h 0))
      (block method
        (java-return (b2i (and
                            (java-instance h :self o)
                            (dex-if-eq
                              (dex-invoke-static :self "halfToIntBits" "(S)I"
                                (dex-iget-short h :self "value" "S"))
                              (dex-invoke-static :self "halfToIntBits" "(S)I" (java-field "value" "S")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static :self "halfToIntBits" "(S)I" (java-field "value" "S"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static :self "toString" "(S)Ljava/lang/String;" (java-field "value" "S")))))
(java-class "Landroid/util/JsonReader;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/io/Closeable;") :access (:public :final)
    :source "android/util/JsonReader.java")
  (:field "in" "Ljava/io/Reader;" (:private :final))
  (:field "stack" "Ljava/util/ArrayList;" (:private :final))
  (:field "lenient" "Z" (:private))
  (:field "lookahead" "I" (:private))
  (:field "token" "Landroid/util/JsonToken;" (:private))
  (:field "value" "Ljava/lang/String;" (:private))
  (:method "<init>" "(Ljava/io/Reader;)V" (in) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "stack" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "lookahead" "I" -2)
    (when (dex-if-eqz in)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "in == null"))))
    (java-set-field "in" "Ljava/io/Reader;" in)
    (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-sget-object "Landroid/util/JsonReader$Scope;" "EMPTY_DOCUMENT" "Landroid/util/JsonReader$Scope;")))
  (:method "setLenient" "(Z)V" (lenient) (:public) (java-set-field "lenient" "Z" lenient))
  (:method "isLenient" "()Z" () (:public) (java-return (java-field "lenient" "Z")))
  (:method "read" "()I" () (:private)
    (when (dex-if-ne (java-field "lookahead" "I") -2)
      (let ((c (java-field "lookahead" "I"))) (java-set-field "lookahead" "I" -2) (java-return c)))
    (java-return (dex-invoke-virtual (java-field "in" "Ljava/io/Reader;") "Ljava/io/Reader;" "read" "()I")))
  (:method "unread" "(I)V" (c) (:private) (java-set-field "lookahead" "I" c))
  (:method "nextNonWhitespace" "()I" () (:private)
    (let* ((c 0))
      (java-loop ((dex-if-ne (setq c (dex-invoke-direct this :self "read" "()I")) -1))
        (when (or (or (or (dex-if-eq c 32) (dex-if-eq c 10)) (dex-if-eq c 13)) (dex-if-eq c 9))
          (return-from continue))
        (when (and (dex-if-eq c 47) (dex-if-nez (java-field "lenient" "Z")))
          (let ((n (dex-invoke-direct this :self "read" "()I")))
            (when (dex-if-eq n 42)
              (progn (dex-invoke-direct this :self "skipComment" "()V") (return-from continue)))
            (when (dex-if-eq n 47)
              (progn (dex-invoke-direct this :self "skipLine" "()V") (return-from continue)))
            (dex-invoke-direct this :self "unread" "(I)V" n)))
        (when (and (dex-if-eq c 35) (dex-if-nez (java-field "lenient" "Z")))
          (progn (dex-invoke-direct this :self "skipLine" "()V") (return-from continue)))
        (java-return c)))
    (java-return -1))
  (:method "skipLine" "()V" () (:private)
    (let* ((c 0))
      (java-loop ((and (dex-if-ne (setq c (dex-invoke-direct this :self "read" "()I")) -1) (dex-if-ne c 10))))))
  (:method "skipComment" "()V" () (:private)
    (let* ((c 0) (prev 0))
      (java-loop ((dex-if-ne (setq c (dex-invoke-direct this :self "read" "()I")) -1) (setq prev c))
        (when (and (dex-if-eq prev 42) (dex-if-eq c 47)) (java-return))))
    (dex-throw (dex-invoke-direct this :self "syntaxError" "(Ljava/lang/String;)Ljava/io/IOException;"
                 (dex-const-string "Unterminated comment"))))
  (:method "top" "()Landroid/util/JsonReader$Scope;" () (:private)
    (java-return (dex-check-cast "Landroid/util/JsonReader$Scope;"
                   (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                     "get" "(I)Ljava/lang/Object;"
                     (dex-sub-int
                       (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "size" "()I") 1)))))
  (:method "replaceTop" "(Landroid/util/JsonReader$Scope;)V" (s) (:private)
    (dex-check-cast "Landroid/util/JsonReader$Scope;"
      (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "set"
        "(ILjava/lang/Object;)Ljava/lang/Object;"
        (dex-sub-int
          (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size"
            "()I") 1) s)))
  (:method "syntaxError" "(Ljava/lang/String;)Ljava/io/IOException;" (message) (:private)
    (java-return (java-new "Landroid/util/MalformedJsonException;" "(Ljava/lang/String;)V" message)))
  (:method "peek" "()Landroid/util/JsonToken;" () (:public)
    (when (dex-if-nez (java-field "token" "Landroid/util/JsonToken;"))
      (java-return (java-field "token" "Landroid/util/JsonToken;")))
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual
                         (dex-invoke-direct this :self "top" "()Landroid/util/JsonReader$Scope;")
                         "Landroid/util/JsonReader$Scope;" "ordinal" "()I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((5) case-3) ((0) case-4) ((1) case-6) ((2 4) case-8) ((3) case-11)
            ((6) case-12) (:default case-14))
          case-3
          (dex-invoke-direct this :self "replaceTop" "(Landroid/util/JsonReader$Scope;)V"
            (dex-sget-object "Landroid/util/JsonReader$Scope;" "NONEMPTY_DOCUMENT"
              "Landroid/util/JsonReader$Scope;"))
          (let ((first (dex-invoke-direct this :self "nextValue" "()Landroid/util/JsonToken;")))
            (when (and
                    (and
                      (not (dex-if-nez (java-field "lenient" "Z")))
                      (dex-if-ne first (dex-sget-object "Landroid/util/JsonToken;" "BEGIN_ARRAY"
                                         "Landroid/util/JsonToken;")))
                    (dex-if-ne first (dex-sget-object "Landroid/util/JsonToken;" "BEGIN_OBJECT"
                                       "Landroid/util/JsonToken;")))
              (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                           (dex-const-string "Expected JSON document to start with '[' or '{'"))))
            (java-return first))
          (return-from break-1)
          case-4
          (dex-invoke-direct this :self "replaceTop" "(Landroid/util/JsonReader$Scope;)V"
            (dex-sget-object "Landroid/util/JsonReader$Scope;" "NONEMPTY_ARRAY"
              "Landroid/util/JsonReader$Scope;"))
          (let ((c (dex-invoke-direct this :self "nextNonWhitespace" "()I")))
            (when (dex-if-eq c 93)
              (progn
                (dex-check-cast "Landroid/util/JsonReader$Scope;"
                  (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "remove" "(I)Ljava/lang/Object;"
                    (dex-sub-int
                      (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                        "size" "()I") 1)))
                (java-return (let ((%value-5 (dex-sget-object "Landroid/util/JsonToken;" "END_ARRAY"
                                               "Landroid/util/JsonToken;")))
                               (java-set-field "token" "Landroid/util/JsonToken;" %value-5)
                               %value-5))))
            (dex-invoke-direct this :self "unread" "(I)V" c)
            (java-return (dex-invoke-direct this :self "nextValue" "()Landroid/util/JsonToken;")))
          (return-from break-1)
          case-6
          (let ((c-2 (dex-invoke-direct this :self "nextNonWhitespace" "()I")))
            (when (dex-if-eq c-2 93)
              (progn
                (dex-check-cast "Landroid/util/JsonReader$Scope;"
                  (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "remove" "(I)Ljava/lang/Object;"
                    (dex-sub-int
                      (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                        "size" "()I") 1)))
                (java-return (let ((%value-7 (dex-sget-object "Landroid/util/JsonToken;" "END_ARRAY"
                                               "Landroid/util/JsonToken;")))
                               (java-set-field "token" "Landroid/util/JsonToken;" %value-7)
                               %value-7))))
            (when (and
                    (dex-if-ne c-2 44)
                    (not (and (dex-if-nez (java-field "lenient" "Z")) (dex-if-eq c-2 59))))
              (dex-throw (dex-invoke-direct this :self "syntaxError"
                           "(Ljava/lang/String;)Ljava/io/IOException;" (dex-const-string "Unterminated array"))))
            (java-return (dex-invoke-direct this :self "nextValue" "()Landroid/util/JsonToken;")))
          (return-from break-1)
          case-8
          (let ((c-3 (dex-invoke-direct this :self "nextNonWhitespace" "()I")))
            (when (dex-if-eq c-3 125)
              (progn
                (dex-check-cast "Landroid/util/JsonReader$Scope;"
                  (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "remove" "(I)Ljava/lang/Object;"
                    (dex-sub-int
                      (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                        "size" "()I") 1)))
                (java-return (let ((%value-9 (dex-sget-object "Landroid/util/JsonToken;" "END_OBJECT"
                                               "Landroid/util/JsonToken;")))
                               (java-set-field "token" "Landroid/util/JsonToken;" %value-9)
                               %value-9))))
            (when (dex-if-eq (dex-invoke-direct this :self "top" "()Landroid/util/JsonReader$Scope;")
                    (dex-sget-object "Landroid/util/JsonReader$Scope;" "NONEMPTY_OBJECT"
                      "Landroid/util/JsonReader$Scope;"))
              (progn
                (when (and
                        (dex-if-ne c-3 44)
                        (not (and (dex-if-nez (java-field "lenient" "Z")) (dex-if-eq c-3 59))))
                  (dex-throw (dex-invoke-direct this :self "syntaxError"
                               "(Ljava/lang/String;)Ljava/io/IOException;"
                               (dex-const-string "Unterminated object"))))
                (setq c-3 (dex-invoke-direct this :self "nextNonWhitespace" "()I"))))
            (dex-invoke-direct this :self "replaceTop" "(Landroid/util/JsonReader$Scope;)V"
              (dex-sget-object "Landroid/util/JsonReader$Scope;" "DANGLING_NAME"
                "Landroid/util/JsonReader$Scope;"))
            (if (or (dex-if-eq c-3 34) (and (dex-if-nez (java-field "lenient" "Z")) (dex-if-eq c-3 39)))
              (java-set-field "value" "Ljava/lang/String;"
                (dex-invoke-direct this :self "readString" "(C)Ljava/lang/String;" (dex-int-to-char c-3)))
              (if (dex-if-nez (java-field "lenient" "Z"))
                (progn
                  (dex-invoke-direct this :self "unread" "(I)V" c-3)
                  (java-set-field "value" "Ljava/lang/String;"
                    (dex-invoke-direct this :self "readLiteral" "()Ljava/lang/String;")))
                (dex-throw (dex-invoke-direct this :self "syntaxError"
                             "(Ljava/lang/String;)Ljava/io/IOException;" (dex-const-string "Expected name")))))
            (java-return (let ((%value-10 (dex-sget-object "Landroid/util/JsonToken;" "NAME"
                                            "Landroid/util/JsonToken;")))
                           (java-set-field "token" "Landroid/util/JsonToken;" %value-10)
                           %value-10)))
          (return-from break-1)
          case-11
          (let ((c-4 (dex-invoke-direct this :self "nextNonWhitespace" "()I")))
            (if (and (dex-if-eq c-4 61) (dex-if-nez (java-field "lenient" "Z")))
              (let ((n (dex-invoke-direct this :self "read" "()I")))
                (when (dex-if-ne n 62) (dex-invoke-direct this :self "unread" "(I)V" n)))
              (when (dex-if-ne c-4 58)
                (dex-throw (dex-invoke-direct this :self "syntaxError"
                             "(Ljava/lang/String;)Ljava/io/IOException;" (dex-const-string "Expected ':'")))))
            (dex-invoke-direct this :self "replaceTop" "(Landroid/util/JsonReader$Scope;)V"
              (dex-sget-object "Landroid/util/JsonReader$Scope;" "NONEMPTY_OBJECT"
                "Landroid/util/JsonReader$Scope;"))
            (java-return (dex-invoke-direct this :self "nextValue" "()Landroid/util/JsonToken;")))
          (return-from break-1)
          case-12
          (let ((c-5 (dex-invoke-direct this :self "nextNonWhitespace" "()I")))
            (when (dex-if-eq c-5 -1)
              (java-return (let ((%value-13 (dex-sget-object "Landroid/util/JsonToken;" "END_DOCUMENT"
                                              "Landroid/util/JsonToken;")))
                             (java-set-field "token" "Landroid/util/JsonToken;" %value-13)
                             %value-13)))
            (when (not (dex-if-nez (java-field "lenient" "Z")))
              (dex-throw (dex-invoke-direct this :self "syntaxError"
                           "(Ljava/lang/String;)Ljava/io/IOException;" (dex-const-string "Expected EOF"))))
            (dex-invoke-direct this :self "unread" "(I)V" c-5)
            (java-return (dex-invoke-direct this :self "nextValue" "()Landroid/util/JsonToken;")))
          (return-from break-1)
          case-14
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                       (dex-const-string "JsonReader is closed")))
          (return-from break-1)))))
  (:method "nextValue" "()Landroid/util/JsonToken;" () (:private)
    (let ((c (dex-invoke-direct this :self "nextNonWhitespace" "()I")))
      (block break-1
        (let ((%switch-2 c))
          (tagbody
            (dex-sparse-switch %switch-2 ((-1) case-3) ((123) case-4) ((91) case-6) ((39) case-8)
              ((34) case-9) (:default case-11))
            case-3
            (dex-throw (java-new "Ljava/io/EOFException;" "(Ljava/lang/String;)V"
                         (dex-const-string "End of input")))
            case-4
            (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
              "(Ljava/lang/Object;)Z"
              (dex-sget-object "Landroid/util/JsonReader$Scope;" "EMPTY_OBJECT"
                "Landroid/util/JsonReader$Scope;"))
            (java-return (let ((%value-5 (dex-sget-object "Landroid/util/JsonToken;" "BEGIN_OBJECT"
                                           "Landroid/util/JsonToken;")))
                           (java-set-field "token" "Landroid/util/JsonToken;" %value-5)
                           %value-5))
            case-6
            (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
              "(Ljava/lang/Object;)Z"
              (dex-sget-object "Landroid/util/JsonReader$Scope;" "EMPTY_ARRAY"
                "Landroid/util/JsonReader$Scope;"))
            (java-return (let ((%value-7 (dex-sget-object "Landroid/util/JsonToken;" "BEGIN_ARRAY"
                                           "Landroid/util/JsonToken;")))
                           (java-set-field "token" "Landroid/util/JsonToken;" %value-7)
                           %value-7))
            case-8
            (when (not (dex-if-nez (java-field "lenient" "Z")))
              (dex-throw (dex-invoke-direct this :self "syntaxError"
                           "(Ljava/lang/String;)Ljava/io/IOException;" (dex-const-string "Unexpected '"))))
            case-9
            (java-set-field "value" "Ljava/lang/String;"
              (dex-invoke-direct this :self "readString" "(C)Ljava/lang/String;" (dex-int-to-char c)))
            (java-return (let ((%value-10 (dex-sget-object "Landroid/util/JsonToken;" "STRING"
                                            "Landroid/util/JsonToken;")))
                           (java-set-field "token" "Landroid/util/JsonToken;" %value-10)
                           %value-10))
            case-11
            (dex-invoke-direct this :self "unread" "(I)V" c)
            (java-set-field "value" "Ljava/lang/String;"
              (dex-invoke-direct this :self "readLiteral" "()Ljava/lang/String;"))
            (when (dex-if-nez (dex-invoke-virtual (java-field "value" "Ljava/lang/String;")
                                "Ljava/lang/String;" "isEmpty" "()Z"))
              (dex-throw (dex-invoke-direct this :self "syntaxError"
                           "(Ljava/lang/String;)Ljava/io/IOException;"
                           (dex-const-string "Expected literal value"))))
            (when (dex-if-nez (dex-invoke-virtual (java-field "value" "Ljava/lang/String;")
                                "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                (dex-const-string "null")))
              (java-return (let ((%value-12 (dex-sget-object "Landroid/util/JsonToken;" "NULL"
                                              "Landroid/util/JsonToken;")))
                             (java-set-field "token" "Landroid/util/JsonToken;" %value-12)
                             %value-12)))
            (when (or
                    (dex-if-nez (dex-invoke-virtual (java-field "value" "Ljava/lang/String;")
                                  "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                  (dex-const-string "true")))
                    (dex-if-nez (dex-invoke-virtual (java-field "value" "Ljava/lang/String;")
                                  "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                  (dex-const-string "false"))))
              (java-return (let ((%value-13 (dex-sget-object "Landroid/util/JsonToken;" "BOOLEAN"
                                              "Landroid/util/JsonToken;")))
                             (java-set-field "token" "Landroid/util/JsonToken;" %value-13)
                             %value-13)))
            (dex-try
              (progn
                (dex-invoke-static "Ljava/lang/Double;" "parseDouble" "(Ljava/lang/String;)D"
                  (java-field "value" "Ljava/lang/String;"))
                (java-return (let ((%value-14 (dex-sget-object "Landroid/util/JsonToken;" "NUMBER"
                                                "Landroid/util/JsonToken;")))
                               (java-set-field "token" "Landroid/util/JsonToken;" %value-14)
                               %value-14)))
              (:catch ("Ljava/lang/NumberFormatException;") e
                (when (not (dex-if-nez (java-field "lenient" "Z")))
                  (dex-throw (dex-invoke-direct this :self "syntaxError"
                               "(Ljava/lang/String;)Ljava/io/IOException;"
                               (java-string "Unexpected value "
                                 ("Ljava/lang/String;" (java-field "value" "Ljava/lang/String;"))))))
                (java-return (let ((%value-15 (dex-sget-object "Landroid/util/JsonToken;" "STRING"
                                                "Landroid/util/JsonToken;")))
                               (java-set-field "token" "Landroid/util/JsonToken;" %value-15)
                               %value-15)))))))))
  (:method "readString" "(C)Ljava/lang/String;" (quote) (:private)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (let* ((c 0))
        (java-loop ((dex-if-ne (setq c (dex-invoke-direct this :self "read" "()I")) -1))
          (when (dex-if-eq c quote)
            (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))
          (if (dex-if-eq c 92)
            (let ((e (dex-invoke-direct this :self "read" "()I")))
              (block break-3
                (let ((%switch-4 e))
                  (tagbody
                    (dex-sparse-switch %switch-4 ((117) case-5) ((116) case-11) ((98) case-12) ((110) case-13)
                      ((114) case-14) ((102) case-15) ((-1) case-16) (:default case-17))
                    case-5
                    (let ((hex (dex-new-array "[C" 4)))
                      (let* ((i 0))
                        (java-loop ((dex-if-lt i 4) (setq i (dex-add-int i 1)))
                          (let* ((%array-8 hex) (%index-9 i))
                            (dex-aput-char %array-8 %index-9
                              (dex-int-to-char (dex-invoke-direct this :self "read" "()I"))))))
                      (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                        "(C)Ljava/lang/StringBuilder;"
                        (dex-int-to-char (dex-invoke-static "Ljava/lang/Integer;" "parseInt"
                                           "(Ljava/lang/String;I)I"
                                           (java-new "Ljava/lang/String;" "([C)V" hex) 16))))
                    (return-from break-3)
                    case-11
                    (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                      9)
                    (return-from break-3)
                    case-12
                    (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                      8)
                    (return-from break-3)
                    case-13
                    (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                      10)
                    (return-from break-3)
                    case-14
                    (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                      13)
                    (return-from break-3)
                    case-15
                    (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                      12)
                    (return-from break-3)
                    case-16
                    (dex-throw (dex-invoke-direct this :self "syntaxError"
                                 "(Ljava/lang/String;)Ljava/io/IOException;"
                                 (dex-const-string "Unterminated escape sequence")))
                    (return-from break-3)
                    case-17
                    (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                      (dex-int-to-char e))
                    (return-from break-3)))))
            (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
              (dex-int-to-char c)))))
      (dex-throw (dex-invoke-direct this :self "syntaxError" "(Ljava/lang/String;)Ljava/io/IOException;"
                   (dex-const-string "Unterminated string")))))
  (:method "readLiteral" "()Ljava/lang/String;" () (:private)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (let* ((c 0))
        (java-loop ((dex-if-ne (setq c (dex-invoke-direct this :self "read" "()I")) -1))
          (when (dex-if-gez (dex-invoke-virtual
                              (dex-const-string (dex-utf16 123 125 91 93 58 44 32 9 12 13 10 59 35 61 92 47 39
                                                  34)) "Ljava/lang/String;" "indexOf" "(I)I" c))
            (progn (dex-invoke-direct this :self "unread" "(I)V" c) (return-from break)))
          (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
            (dex-int-to-char c))))
      (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
  (:method "expect" "(Landroid/util/JsonToken;)V" (t%) (:private)
    (when (dex-if-ne (dex-invoke-virtual this :self "peek" "()Landroid/util/JsonToken;") t%)
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "Expected " ("Ljava/lang/Object;" t%) " but was "
                     ("Ljava/lang/Object;" (dex-invoke-virtual this :self "peek" "()Landroid/util/JsonToken;"))))))
    (java-set-field "token" "Landroid/util/JsonToken;" 0))
  (:method "beginArray" "()V" () (:public)
    (dex-invoke-direct this :self "expect" "(Landroid/util/JsonToken;)V"
      (dex-sget-object "Landroid/util/JsonToken;" "BEGIN_ARRAY" "Landroid/util/JsonToken;")))
  (:method "endArray" "()V" () (:public)
    (dex-invoke-direct this :self "expect" "(Landroid/util/JsonToken;)V"
      (dex-sget-object "Landroid/util/JsonToken;" "END_ARRAY" "Landroid/util/JsonToken;")))
  (:method "beginObject" "()V" () (:public)
    (dex-invoke-direct this :self "expect" "(Landroid/util/JsonToken;)V"
      (dex-sget-object "Landroid/util/JsonToken;" "BEGIN_OBJECT" "Landroid/util/JsonToken;")))
  (:method "endObject" "()V" () (:public)
    (dex-invoke-direct this :self "expect" "(Landroid/util/JsonToken;)V"
      (dex-sget-object "Landroid/util/JsonToken;" "END_OBJECT" "Landroid/util/JsonToken;")))
  (:method "hasNext" "()Z" () (:public)
    (let ((t% (dex-invoke-virtual this :self "peek" "()Landroid/util/JsonToken;")))
      (java-return (b2i (and
                          (dex-if-ne t% (dex-sget-object "Landroid/util/JsonToken;" "END_OBJECT"
                                          "Landroid/util/JsonToken;"))
                          (dex-if-ne t% (dex-sget-object "Landroid/util/JsonToken;" "END_ARRAY"
                                          "Landroid/util/JsonToken;")))))))
  (:method "nextName" "()Ljava/lang/String;" () (:public)
    (dex-invoke-direct this :self "expect" "(Landroid/util/JsonToken;)V"
      (dex-sget-object "Landroid/util/JsonToken;" "NAME" "Landroid/util/JsonToken;"))
    (java-return (java-field "value" "Ljava/lang/String;")))
  (:method "nextString" "()Ljava/lang/String;" () (:public)
    (let ((t% (dex-invoke-virtual this :self "peek" "()Landroid/util/JsonToken;")))
      (when (and
              (dex-if-ne t% (dex-sget-object "Landroid/util/JsonToken;" "STRING" "Landroid/util/JsonToken;"))
              (dex-if-ne t% (dex-sget-object "Landroid/util/JsonToken;" "NUMBER" "Landroid/util/JsonToken;")))
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Expected a string but was " ("Ljava/lang/Object;" t%)))))
      (java-set-field "token" "Landroid/util/JsonToken;" 0)
      (java-return (java-field "value" "Ljava/lang/String;"))))
  (:method "nextBoolean" "()Z" () (:public)
    (dex-invoke-direct this :self "expect" "(Landroid/util/JsonToken;)V"
      (dex-sget-object "Landroid/util/JsonToken;" "BOOLEAN" "Landroid/util/JsonToken;"))
    (java-return (dex-invoke-virtual (java-field "value" "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                   "(Ljava/lang/Object;)Z" (dex-const-string "true"))))
  (:method "nextNull" "()V" () (:public)
    (dex-invoke-direct this :self "expect" "(Landroid/util/JsonToken;)V"
      (dex-sget-object "Landroid/util/JsonToken;" "NULL" "Landroid/util/JsonToken;")))
  (:method "nextDouble" "()D" () (:public)
    (let ((t% (dex-invoke-virtual this :self "peek" "()Landroid/util/JsonToken;")))
      (when (and
              (dex-if-ne t% (dex-sget-object "Landroid/util/JsonToken;" "STRING" "Landroid/util/JsonToken;"))
              (dex-if-ne t% (dex-sget-object "Landroid/util/JsonToken;" "NUMBER" "Landroid/util/JsonToken;")))
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Expected a double but was " ("Ljava/lang/Object;" t%)))))
      (let ((d (dex-invoke-static "Ljava/lang/Double;" "parseDouble" "(Ljava/lang/String;)D"
                 (java-field "value" "Ljava/lang/String;"))))
        (java-set-field "token" "Landroid/util/JsonToken;" 0)
        (java-return d))))
  (:method "nextLong" "()J" () (:public)
    (let ((t% (dex-invoke-virtual this :self "peek" "()Landroid/util/JsonToken;")))
      (when (and
              (dex-if-ne t% (dex-sget-object "Landroid/util/JsonToken;" "STRING" "Landroid/util/JsonToken;"))
              (dex-if-ne t% (dex-sget-object "Landroid/util/JsonToken;" "NUMBER" "Landroid/util/JsonToken;")))
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Expected a long but was " ("Ljava/lang/Object;" t%)))))
      (let ((l 0))
        (dex-try
          (setq l (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;)J"
                    (java-field "value" "Ljava/lang/String;")))
          (:catch ("Ljava/lang/NumberFormatException;") e
            (let ((d (dex-invoke-static "Ljava/lang/Double;" "parseDouble" "(Ljava/lang/String;)D"
                       (java-field "value" "Ljava/lang/String;"))))
              (setq l (dex-double-to-long d))
              (when (dex-if-nez (dex-cmpl-double (dex-long-to-double l) d))
                (dex-throw (java-new "Ljava/lang/NumberFormatException;" "(Ljava/lang/String;)V"
                             (java-field "value" "Ljava/lang/String;")))))))
        (java-set-field "token" "Landroid/util/JsonToken;" 0)
        (java-return l))))
  (:method "nextInt" "()I" () (:public)
    (let ((l (dex-invoke-virtual this :self "nextLong" "()J")))
      (when (dex-if-nez (dex-cmp-long (dex-int-to-long (dex-long-to-int l)) l))
        (dex-throw (java-new "Ljava/lang/NumberFormatException;" "(Ljava/lang/String;)V"
                     (java-field "value" "Ljava/lang/String;"))))
      (java-return (dex-long-to-int l))))
  (:method "skipValue" "()V" () (:public)
    (let ((depth 0))
      (block break-1
        (loop
          (block continue-2
            (let ((t% (dex-invoke-virtual this :self "peek" "()Landroid/util/JsonToken;")))
              (java-set-field "token" "Landroid/util/JsonToken;" 0)
              (if (or
                    (dex-if-eq t% (dex-sget-object "Landroid/util/JsonToken;" "BEGIN_ARRAY"
                                    "Landroid/util/JsonToken;"))
                    (dex-if-eq t% (dex-sget-object "Landroid/util/JsonToken;" "BEGIN_OBJECT"
                                    "Landroid/util/JsonToken;")))
                (setq depth (dex-add-int depth 1))
                (when (or
                        (dex-if-eq t% (dex-sget-object "Landroid/util/JsonToken;" "END_ARRAY"
                                        "Landroid/util/JsonToken;"))
                        (dex-if-eq t% (dex-sget-object "Landroid/util/JsonToken;" "END_OBJECT"
                                        "Landroid/util/JsonToken;")))
                  (setq depth (dex-sub-int depth 1))))))
          (unless (dex-if-gtz depth) (return-from break-1))))))
  (:method "close" "()V" () (:public)
    (java-set-field "token" "Landroid/util/JsonToken;" 0)
    (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V")
    (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-sget-object "Landroid/util/JsonReader$Scope;" "CLOSED" "Landroid/util/JsonReader$Scope;"))
    (dex-invoke-virtual (java-field "in" "Ljava/io/Reader;") "Ljava/io/Reader;" "close" "()V")))
(java-class "Landroid/util/JsonReader$Scope;"
  (:super "Ljava/lang/Enum;" :access (:private :static :final :enum) :source "android/util/JsonReader.java"
    :outer "Landroid/util/JsonReader;")
  (:field "EMPTY_ARRAY" "Landroid/util/JsonReader$Scope;" (:public :static :final :enum))
  (:field "NONEMPTY_ARRAY" "Landroid/util/JsonReader$Scope;" (:public :static :final :enum))
  (:field "EMPTY_OBJECT" "Landroid/util/JsonReader$Scope;" (:public :static :final :enum))
  (:field "DANGLING_NAME" "Landroid/util/JsonReader$Scope;" (:public :static :final :enum))
  (:field "NONEMPTY_OBJECT" "Landroid/util/JsonReader$Scope;" (:public :static :final :enum))
  (:field "EMPTY_DOCUMENT" "Landroid/util/JsonReader$Scope;" (:public :static :final :enum))
  (:field "NONEMPTY_DOCUMENT" "Landroid/util/JsonReader$Scope;" (:public :static :final :enum))
  (:field "CLOSED" "Landroid/util/JsonReader$Scope;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/util/JsonReader$Scope;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/util/JsonReader$Scope;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/util/JsonReader$Scope;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/util/JsonReader$Scope;")
        "[Landroid/util/JsonReader$Scope;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/util/JsonReader$Scope;" (name) (:public :static)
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
    (dex-sput-object :self "DANGLING_NAME"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "DANGLING_NAME") 3))
    (dex-sput-object :self "NONEMPTY_OBJECT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NONEMPTY_OBJECT") 4))
    (dex-sput-object :self "EMPTY_DOCUMENT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "EMPTY_DOCUMENT") 5))
    (dex-sput-object :self "NONEMPTY_DOCUMENT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NONEMPTY_DOCUMENT") 6))
    (dex-sput-object :self "CLOSED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CLOSED") 7))
    (let ((%values (dex-new-array "[Landroid/util/JsonReader$Scope;" 8)))
      (dex-aput-object %values 0 (dex-sget-object :self "EMPTY_ARRAY" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "NONEMPTY_ARRAY" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "EMPTY_OBJECT" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "DANGLING_NAME" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "NONEMPTY_OBJECT" :self))
      (dex-aput-object %values 5 (dex-sget-object :self "EMPTY_DOCUMENT" :self))
      (dex-aput-object %values 6 (dex-sget-object :self "NONEMPTY_DOCUMENT" :self))
      (dex-aput-object %values 7 (dex-sget-object :self "CLOSED" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/util/JsonReader$Scope;" %values))))
(java-class "Landroid/util/JsonToken;"
  (:super "Ljava/lang/Enum;" :access (:public :final :enum) :source "android/util/JsonToken.java")
  (:field "BEGIN_ARRAY" "Landroid/util/JsonToken;" (:public :static :final :enum))
  (:field "END_ARRAY" "Landroid/util/JsonToken;" (:public :static :final :enum))
  (:field "BEGIN_OBJECT" "Landroid/util/JsonToken;" (:public :static :final :enum))
  (:field "END_OBJECT" "Landroid/util/JsonToken;" (:public :static :final :enum))
  (:field "NAME" "Landroid/util/JsonToken;" (:public :static :final :enum))
  (:field "STRING" "Landroid/util/JsonToken;" (:public :static :final :enum))
  (:field "NUMBER" "Landroid/util/JsonToken;" (:public :static :final :enum))
  (:field "BOOLEAN" "Landroid/util/JsonToken;" (:public :static :final :enum))
  (:field "NULL" "Landroid/util/JsonToken;" (:public :static :final :enum))
  (:field "END_DOCUMENT" "Landroid/util/JsonToken;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/util/JsonToken;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/util/JsonToken;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/util/JsonToken;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/util/JsonToken;")
        "[Landroid/util/JsonToken;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/util/JsonToken;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "BEGIN_ARRAY"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "BEGIN_ARRAY") 0))
    (dex-sput-object :self "END_ARRAY"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "END_ARRAY") 1))
    (dex-sput-object :self "BEGIN_OBJECT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "BEGIN_OBJECT") 2))
    (dex-sput-object :self "END_OBJECT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "END_OBJECT") 3))
    (dex-sput-object :self "NAME" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NAME") 4))
    (dex-sput-object :self "STRING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "STRING") 5))
    (dex-sput-object :self "NUMBER"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NUMBER") 6))
    (dex-sput-object :self "BOOLEAN"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "BOOLEAN") 7))
    (dex-sput-object :self "NULL" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NULL") 8))
    (dex-sput-object :self "END_DOCUMENT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "END_DOCUMENT") 9))
    (let ((%values (dex-new-array "[Landroid/util/JsonToken;" 10)))
      (dex-aput-object %values 0 (dex-sget-object :self "BEGIN_ARRAY" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "END_ARRAY" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "BEGIN_OBJECT" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "END_OBJECT" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "NAME" :self))
      (dex-aput-object %values 5 (dex-sget-object :self "STRING" :self))
      (dex-aput-object %values 6 (dex-sget-object :self "NUMBER" :self))
      (dex-aput-object %values 7 (dex-sget-object :self "BOOLEAN" :self))
      (dex-aput-object %values 8 (dex-sget-object :self "NULL" :self))
      (dex-aput-object %values 9 (dex-sget-object :self "END_DOCUMENT" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/util/JsonToken;" %values))))
(java-class "Landroid/util/JsonWriter;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/io/Closeable;") :access (:public :final)
    :source "android/util/JsonWriter.java")
  (:field "out" "Ljava/io/Writer;" (:private :final))
  (:field "stack" "Ljava/util/ArrayList;" (:private :final))
  (:field "indent" "Ljava/lang/String;" (:private))
  (:field "separator" "Ljava/lang/String;" (:private))
  (:field "lenient" "Z" (:private))
  (:method "<init>" "(Ljava/io/Writer;)V" (out) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "stack" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "separator" "Ljava/lang/String;" (dex-const-string ":"))
    (when (dex-if-eqz out)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "out == null"))))
    (java-set-field "out" "Ljava/io/Writer;" out)
    (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-sget-object "Landroid/util/JsonWriter$Scope;" "EMPTY_DOCUMENT" "Landroid/util/JsonWriter$Scope;")))
  (:method "setIndent" "(Ljava/lang/String;)V" (indent) (:public)
    (java-set-field "indent" "Ljava/lang/String;"
      (if (dex-if-nez (dex-invoke-virtual indent "Ljava/lang/String;" "isEmpty" "()Z")) 0 indent))
    (java-set-field "separator" "Ljava/lang/String;"
      (if (dex-if-nez (dex-invoke-virtual indent "Ljava/lang/String;" "isEmpty" "()Z"))
        (dex-const-string ":")
        (dex-const-string ": "))))
  (:method "setLenient" "(Z)V" (lenient) (:public) (java-set-field "lenient" "Z" lenient))
  (:method "isLenient" "()Z" () (:public) (java-return (java-field "lenient" "Z")))
  (:method "beginArray" "()Landroid/util/JsonWriter;" () (:public)
    (java-return (dex-invoke-direct this :self "open"
                   "(Landroid/util/JsonWriter$Scope;Ljava/lang/String;)Landroid/util/JsonWriter;"
                   (dex-sget-object "Landroid/util/JsonWriter$Scope;" "EMPTY_ARRAY"
                     "Landroid/util/JsonWriter$Scope;") (dex-const-string "["))))
  (:method "endArray" "()Landroid/util/JsonWriter;" () (:public)
    (java-return (dex-invoke-direct this :self "close"
                   "(Landroid/util/JsonWriter$Scope;Landroid/util/JsonWriter$Scope;Ljava/lang/String;)Landroid/util/JsonWriter;"
                   (dex-sget-object "Landroid/util/JsonWriter$Scope;" "EMPTY_ARRAY"
                     "Landroid/util/JsonWriter$Scope;")
                   (dex-sget-object "Landroid/util/JsonWriter$Scope;" "NONEMPTY_ARRAY"
                     "Landroid/util/JsonWriter$Scope;") (dex-const-string "]"))))
  (:method "beginObject" "()Landroid/util/JsonWriter;" () (:public)
    (java-return (dex-invoke-direct this :self "open"
                   "(Landroid/util/JsonWriter$Scope;Ljava/lang/String;)Landroid/util/JsonWriter;"
                   (dex-sget-object "Landroid/util/JsonWriter$Scope;" "EMPTY_OBJECT"
                     "Landroid/util/JsonWriter$Scope;") (dex-const-string "{"))))
  (:method "endObject" "()Landroid/util/JsonWriter;" () (:public)
    (java-return (dex-invoke-direct this :self "close"
                   "(Landroid/util/JsonWriter$Scope;Landroid/util/JsonWriter$Scope;Ljava/lang/String;)Landroid/util/JsonWriter;"
                   (dex-sget-object "Landroid/util/JsonWriter$Scope;" "EMPTY_OBJECT"
                     "Landroid/util/JsonWriter$Scope;")
                   (dex-sget-object "Landroid/util/JsonWriter$Scope;" "NONEMPTY_OBJECT"
                     "Landroid/util/JsonWriter$Scope;") (dex-const-string "}"))))
  (:method "open" "(Landroid/util/JsonWriter$Scope;Ljava/lang/String;)Landroid/util/JsonWriter;"
      (empty bracket) (:private)
    (dex-invoke-direct this :self "beforeValue" "(Z)V" 1)
    (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" empty)
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" bracket)
    (java-return this))
  (:method "close"
      "(Landroid/util/JsonWriter$Scope;Landroid/util/JsonWriter$Scope;Ljava/lang/String;)Landroid/util/JsonWriter;"
      (empty nonempty bracket) (:private)
    (let ((context (dex-invoke-direct this :self "peek" "()Landroid/util/JsonWriter$Scope;")))
      (when (and (dex-if-ne context nonempty) (dex-if-ne context empty))
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Nesting problem: "
                       ("Ljava/lang/Object;" (java-field "stack" "Ljava/util/ArrayList;"))))))
      (dex-check-cast "Landroid/util/JsonWriter$Scope;"
        (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
          "(I)Ljava/lang/Object;"
          (dex-sub-int
            (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size"
              "()I") 1)))
      (when (dex-if-eq context nonempty) (dex-invoke-direct this :self "newline" "()V"))
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
        "(Ljava/lang/String;)V" bracket)
      (java-return this)))
  (:method "peek" "()Landroid/util/JsonWriter$Scope;" () (:private)
    (when (dex-if-nez (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                        "isEmpty" "()Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "JsonWriter is closed."))))
    (java-return (dex-check-cast "Landroid/util/JsonWriter$Scope;"
                   (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                     "get" "(I)Ljava/lang/Object;"
                     (dex-sub-int
                       (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "size" "()I") 1)))))
  (:method "replaceTop" "(Landroid/util/JsonWriter$Scope;)V" (s) (:private)
    (dex-check-cast "Landroid/util/JsonWriter$Scope;"
      (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "set"
        "(ILjava/lang/Object;)Ljava/lang/Object;"
        (dex-sub-int
          (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size"
            "()I") 1) s)))
  (:method "name" "(Ljava/lang/String;)Landroid/util/JsonWriter;" (name) (:public)
    (when (dex-if-eqz name)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "name == null"))))
    (let ((context (dex-invoke-direct this :self "peek" "()Landroid/util/JsonWriter$Scope;")))
      (if (dex-if-eq context (dex-sget-object "Landroid/util/JsonWriter$Scope;" "NONEMPTY_OBJECT"
                               "Landroid/util/JsonWriter$Scope;"))
        (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 44)
        (when (dex-if-ne context (dex-sget-object "Landroid/util/JsonWriter$Scope;" "EMPTY_OBJECT"
                                   "Landroid/util/JsonWriter$Scope;"))
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                       (java-string "Nesting problem: "
                         ("Ljava/lang/Object;" (java-field "stack" "Ljava/util/ArrayList;")))))))
      (dex-invoke-direct this :self "newline" "()V")
      (dex-invoke-direct this :self "replaceTop" "(Landroid/util/JsonWriter$Scope;)V"
        (dex-sget-object "Landroid/util/JsonWriter$Scope;" "DANGLING_NAME" "Landroid/util/JsonWriter$Scope;"))
      (dex-invoke-direct this :self "string" "(Ljava/lang/String;)V" name)
      (java-return this)))
  (:method "value" "(Ljava/lang/String;)Landroid/util/JsonWriter;" (value) (:public)
    (when (dex-if-eqz value)
      (java-return (dex-invoke-virtual this :self "nullValue" "()Landroid/util/JsonWriter;")))
    (dex-invoke-direct this :self "beforeValue" "(Z)V" 0)
    (dex-invoke-direct this :self "string" "(Ljava/lang/String;)V" value)
    (java-return this))
  (:method "nullValue" "()Landroid/util/JsonWriter;" () (:public)
    (dex-invoke-direct this :self "beforeValue" "(Z)V" 0)
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" (dex-const-string "null"))
    (java-return this))
  (:method "value" "(Z)Landroid/util/JsonWriter;" (value) (:public)
    (dex-invoke-direct this :self "beforeValue" "(Z)V" 0)
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" (if (dex-if-nez value) (dex-const-string "true") (dex-const-string "false")))
    (java-return this))
  (:method "value" "(D)Landroid/util/JsonWriter;" (value) (:public)
    (when (and
            (not (dex-if-nez (java-field "lenient" "Z")))
            (or
              (dex-if-nez (dex-invoke-static "Ljava/lang/Double;" "isNaN" "(D)Z" value))
              (dex-if-nez (dex-invoke-static "Ljava/lang/Double;" "isInfinite" "(D)Z" value))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Numeric values must be finite, but was " ("D" value)))))
    (dex-invoke-direct this :self "beforeValue" "(Z)V" 0)
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "append"
      "(Ljava/lang/CharSequence;)Ljava/io/Writer;"
      (dex-invoke-static "Lsnx/dalvik/Digits;" "toString" "(D)Ljava/lang/String;" value))
    (java-return this))
  (:method "value" "(J)Landroid/util/JsonWriter;" (value) (:public)
    (dex-invoke-direct this :self "beforeValue" "(Z)V" 0)
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" (dex-invoke-static "Ljava/lang/Long;" "toString" "(J)Ljava/lang/String;" value))
    (java-return this))
  (:method "value" "(Ljava/lang/Number;)Landroid/util/JsonWriter;" (value) (:public)
    (when (dex-if-eqz value)
      (java-return (dex-invoke-virtual this :self "nullValue" "()Landroid/util/JsonWriter;")))
    (let ((string (dex-invoke-static "Lsnx/dalvik/Digits;" "valueOf" "(Ljava/lang/Object;)Ljava/lang/String;"
                    value)))
      (when (and
              (not (dex-if-nez (java-field "lenient" "Z")))
              (or
                (or
                  (dex-if-nez (dex-invoke-virtual string "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                (dex-const-string "-Infinity")))
                  (dex-if-nez (dex-invoke-virtual string "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                (dex-const-string "Infinity"))))
                (dex-if-nez (dex-invoke-virtual string "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                              (dex-const-string "NaN")))))
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "Numeric values must be finite, but was " ("Ljava/lang/Object;" value)))))
      (dex-invoke-direct this :self "beforeValue" "(Z)V" 0)
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "append"
        "(Ljava/lang/CharSequence;)Ljava/io/Writer;" string)
      (java-return this)))
  (:method "flush" "()V" () (:public)
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "flush" "()V"))
  (:method "close" "()V" () (:public)
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "close" "()V")
    (when (dex-if-ne (dex-invoke-direct this :self "peek" "()Landroid/util/JsonWriter$Scope;")
            (dex-sget-object "Landroid/util/JsonWriter$Scope;" "NONEMPTY_DOCUMENT"
              "Landroid/util/JsonWriter$Scope;"))
      (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Incomplete document"))))
    (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V"))
  (:method "string" "(Ljava/lang/String;)V" (value) (:private)
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 34)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual value "Ljava/lang/String;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (let ((c (dex-invoke-virtual value "Ljava/lang/String;" "charAt" "(I)C" i)))
          (block break-3
            (let ((%switch-4 c))
              (tagbody
                (dex-sparse-switch %switch-4 ((34) case-5) ((92) case-6) ((9) case-7) ((8) case-8)
                  ((10) case-9) ((13) case-10) ((12) case-11) ((8232) case-12) ((8233) case-13)
                  (:default case-14))
                case-5
                case-6
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 92)
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" c)
                (return-from break-3)
                case-7
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                  "(Ljava/lang/String;)V" (dex-const-string "\\t"))
                (return-from break-3)
                case-8
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                  "(Ljava/lang/String;)V" (dex-const-string "\\b"))
                (return-from break-3)
                case-9
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                  "(Ljava/lang/String;)V" (dex-const-string "\\n"))
                (return-from break-3)
                case-10
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                  "(Ljava/lang/String;)V" (dex-const-string "\\r"))
                (return-from break-3)
                case-11
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                  "(Ljava/lang/String;)V" (dex-const-string "\\f"))
                (return-from break-3)
                case-12
                case-13
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                  "(Ljava/lang/String;)V"
                  (dex-invoke-static "Ljava/lang/String;" "format"
                    "(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;" (dex-const-string "\\u%04x")
                    (java-array "[Ljava/lang/Object;"
                      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" c))))
                (return-from break-3)
                case-14
                (if (dex-if-le c 31)
                  (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                    "(Ljava/lang/String;)V"
                    (dex-invoke-static "Ljava/lang/String;" "format"
                      "(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;" (dex-const-string "\\u%04x")
                      (java-array "[Ljava/lang/Object;"
                        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" c))))
                  (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V"
                    c))))))))
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 34))
  (:method "newline" "()V" () (:private)
    (when (dex-if-eqz (java-field "indent" "Ljava/lang/String;")) (java-return))
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" (dex-const-string (dex-utf16 10)))
    (let* ((i 1))
      (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "stack" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "size" "()I"))
                  (setq i (dex-add-int i 1)))
        (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
          "(Ljava/lang/String;)V" (java-field "indent" "Ljava/lang/String;")))))
  (:method "beforeValue" "(Z)V" (root) (:private)
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual
                         (dex-invoke-direct this :self "peek" "()Landroid/util/JsonWriter$Scope;")
                         "Landroid/util/JsonWriter$Scope;" "ordinal" "()I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((5) case-3) ((0) case-4) ((1) case-5) ((3) case-6) ((6) case-7)
            (:default case-8))
          case-3
          (when (and (not (dex-if-nez (java-field "lenient" "Z"))) (not (dex-if-nez root)))
            (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                         (dex-const-string "JSON must start with an array or an object."))))
          (dex-invoke-direct this :self "replaceTop" "(Landroid/util/JsonWriter$Scope;)V"
            (dex-sget-object "Landroid/util/JsonWriter$Scope;" "NONEMPTY_DOCUMENT"
              "Landroid/util/JsonWriter$Scope;"))
          (return-from break-1)
          case-4
          (dex-invoke-direct this :self "replaceTop" "(Landroid/util/JsonWriter$Scope;)V"
            (dex-sget-object "Landroid/util/JsonWriter$Scope;" "NONEMPTY_ARRAY"
              "Landroid/util/JsonWriter$Scope;"))
          (dex-invoke-direct this :self "newline" "()V")
          (return-from break-1)
          case-5
          (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "append"
            "(C)Ljava/io/Writer;" 44)
          (dex-invoke-direct this :self "newline" "()V")
          (return-from break-1)
          case-6
          (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "append"
            "(Ljava/lang/CharSequence;)Ljava/io/Writer;" (java-field "separator" "Ljava/lang/String;"))
          (dex-invoke-direct this :self "replaceTop" "(Landroid/util/JsonWriter$Scope;)V"
            (dex-sget-object "Landroid/util/JsonWriter$Scope;" "NONEMPTY_OBJECT"
              "Landroid/util/JsonWriter$Scope;"))
          (return-from break-1)
          case-7
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                       (dex-const-string "JSON must have only one top-level value.")))
          (return-from break-1)
          case-8
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                       (java-string "Nesting problem: "
                         ("Ljava/lang/Object;" (java-field "stack" "Ljava/util/ArrayList;")))))
          (return-from break-1))))))
(java-class "Landroid/util/JsonWriter$Scope;"
  (:super "Ljava/lang/Enum;" :access (:private :static :final :enum) :source "android/util/JsonWriter.java"
    :outer "Landroid/util/JsonWriter;")
  (:field "EMPTY_ARRAY" "Landroid/util/JsonWriter$Scope;" (:public :static :final :enum))
  (:field "NONEMPTY_ARRAY" "Landroid/util/JsonWriter$Scope;" (:public :static :final :enum))
  (:field "EMPTY_OBJECT" "Landroid/util/JsonWriter$Scope;" (:public :static :final :enum))
  (:field "DANGLING_NAME" "Landroid/util/JsonWriter$Scope;" (:public :static :final :enum))
  (:field "NONEMPTY_OBJECT" "Landroid/util/JsonWriter$Scope;" (:public :static :final :enum))
  (:field "EMPTY_DOCUMENT" "Landroid/util/JsonWriter$Scope;" (:public :static :final :enum))
  (:field "NONEMPTY_DOCUMENT" "Landroid/util/JsonWriter$Scope;" (:public :static :final :enum))
  (:field "CLOSED" "Landroid/util/JsonWriter$Scope;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/util/JsonWriter$Scope;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/util/JsonWriter$Scope;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/util/JsonWriter$Scope;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/util/JsonWriter$Scope;")
        "[Landroid/util/JsonWriter$Scope;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/util/JsonWriter$Scope;" (name) (:public :static)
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
    (dex-sput-object :self "DANGLING_NAME"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "DANGLING_NAME") 3))
    (dex-sput-object :self "NONEMPTY_OBJECT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NONEMPTY_OBJECT") 4))
    (dex-sput-object :self "EMPTY_DOCUMENT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "EMPTY_DOCUMENT") 5))
    (dex-sput-object :self "NONEMPTY_DOCUMENT"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NONEMPTY_DOCUMENT") 6))
    (dex-sput-object :self "CLOSED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CLOSED") 7))
    (let ((%values (dex-new-array "[Landroid/util/JsonWriter$Scope;" 8)))
      (dex-aput-object %values 0 (dex-sget-object :self "EMPTY_ARRAY" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "NONEMPTY_ARRAY" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "EMPTY_OBJECT" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "DANGLING_NAME" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "NONEMPTY_OBJECT" :self))
      (dex-aput-object %values 5 (dex-sget-object :self "EMPTY_DOCUMENT" :self))
      (dex-aput-object %values 6 (dex-sget-object :self "NONEMPTY_DOCUMENT" :self))
      (dex-aput-object %values 7 (dex-sget-object :self "CLOSED" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/util/JsonWriter$Scope;" %values))))
(java-class "Landroid/util/Log;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/util/Log.java")
  (:field "VERBOSE" "I" (:public :static :final) 2)
  (:field "DEBUG" "I" (:public :static :final) 3)
  (:field "INFO" "I" (:public :static :final) 4)
  (:field "WARN" "I" (:public :static :final) 5)
  (:field "ERROR" "I" (:public :static :final) 6)
  (:field "ASSERT" "I" (:public :static :final) 7)
  (:field "LETTERS" "Ljava/lang/String;" (:private :static :final) (dex-const-string "??VDIWEA"))
  (:field "LEVEL" "I" (:private :static :final))
  (:field "LOGGABLE" "I" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isLoggable" "(Ljava/lang/String;I)Z" (tag level) (:public :static)
    (java-return (b2i (dex-if-ge level (dex-sget :self "LOGGABLE" "I")))))
  (:method "println" "(ILjava/lang/String;Ljava/lang/String;)I" (priority tag msg) (:public :static)
    (when (dex-if-lt priority (dex-sget :self "LEVEL" "I")) (java-return 0))
    (let ((line (java-string
                  ("C" (dex-invoke-virtual (dex-sget-object :self "LETTERS" "Ljava/lang/String;")
                         "Ljava/lang/String;" "charAt" "(I)C"
                         (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                           (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" priority 7)))) "/"
                  ("Ljava/lang/String;" tag) ": " ("Ljava/lang/String;" msg))))
      (dex-invoke-virtual (dex-sget-object "Ljava/lang/System;" "err" "Ljava/io/PrintStream;")
        "Ljava/io/PrintStream;" "println" "(Ljava/lang/String;)V" line)
      (java-return (dex-invoke-virtual line "Ljava/lang/String;" "length" "()I"))))
  (:method "log" "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (priority tag msg tr)
      (:private :static)
    (java-return (dex-invoke-static :self "println" "(ILjava/lang/String;Ljava/lang/String;)I" priority tag
                   (if (dex-if-eqz tr)
                     msg
                     (java-string ("Ljava/lang/String;" msg) ("C" 10)
                       ("Ljava/lang/String;" (dex-invoke-static :self "getStackTraceString"
                                               "(Ljava/lang/Throwable;)Ljava/lang/String;" tr)))))))
  (:method "v" "(Ljava/lang/String;Ljava/lang/String;)I" (tag msg) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
                   (dex-sget :self "VERBOSE" "I") tag msg 0)))
  (:method "v" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (tag msg tr) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
                   (dex-sget :self "VERBOSE" "I") tag msg tr)))
  (:method "d" "(Ljava/lang/String;Ljava/lang/String;)I" (tag msg) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
                   (dex-sget :self "DEBUG" "I") tag msg 0)))
  (:method "d" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (tag msg tr) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
                   (dex-sget :self "DEBUG" "I") tag msg tr)))
  (:method "i" "(Ljava/lang/String;Ljava/lang/String;)I" (tag msg) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (dex-sget :self "INFO" "I")
                   tag msg 0)))
  (:method "i" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (tag msg tr) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (dex-sget :self "INFO" "I")
                   tag msg tr)))
  (:method "w" "(Ljava/lang/String;Ljava/lang/String;)I" (tag msg) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (dex-sget :self "WARN" "I")
                   tag msg 0)))
  (:method "w" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (tag msg tr) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (dex-sget :self "WARN" "I")
                   tag msg tr)))
  (:method "w" "(Ljava/lang/String;Ljava/lang/Throwable;)I" (tag tr) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (dex-sget :self "WARN" "I")
                   tag (dex-const-string "") tr)))
  (:method "e" "(Ljava/lang/String;Ljava/lang/String;)I" (tag msg) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
                   (dex-sget :self "ERROR" "I") tag msg 0)))
  (:method "e" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (tag msg tr) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
                   (dex-sget :self "ERROR" "I") tag msg tr)))
  (:method "wtf" "(Ljava/lang/String;Ljava/lang/String;)I" (tag msg) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
                   (dex-sget :self "ASSERT" "I") tag msg 0)))
  (:method "wtf" "(Ljava/lang/String;Ljava/lang/Throwable;)I" (tag tr) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
                   (dex-sget :self "ASSERT" "I") tag
                   (dex-invoke-static "Ljava/lang/String;" "valueOf" "(Ljava/lang/Object;)Ljava/lang/String;"
                     tr) tr)))
  (:method "wtf" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (tag msg tr) (:public :static)
    (java-return (dex-invoke-static :self "log"
                   "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
                   (dex-sget :self "ASSERT" "I") tag msg tr)))
  (:method "getStackTraceString" "(Ljava/lang/Throwable;)Ljava/lang/String;" (tr) (:public :static)
    (when (dex-if-eqz tr) (java-return (dex-const-string "")))
    (let ((sw (java-new "Ljava/io/StringWriter;" "()V")))
      (dex-invoke-virtual tr "Ljava/lang/Throwable;" "printStackTrace" "(Ljava/io/PrintWriter;)V"
        (java-new "Ljava/io/PrintWriter;" "(Ljava/io/Writer;)V" sw))
      (java-return (dex-invoke-virtual sw "Ljava/io/StringWriter;" "toString" "()Ljava/lang/String;"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (let ((l (dex-invoke-static "Ljava/lang/System;" "getProperty" "(Ljava/lang/String;)Ljava/lang/String;"
               (dex-const-string "snx.android.log_level"))))
      (let ((level (dex-sget :self "DEBUG" "I")))
        (let ((loggable (dex-sget :self "INFO" "I")))
          (when (and
                  (and
                    (dex-if-nez l)
                    (dex-if-eq (dex-invoke-virtual l "Ljava/lang/String;" "length" "()I") 1))
                  (dex-if-ge
                    (dex-invoke-virtual (dex-sget-object :self "LETTERS" "Ljava/lang/String;")
                      "Ljava/lang/String;" "indexOf" "(I)I"
                      (dex-invoke-virtual l "Ljava/lang/String;" "charAt" "(I)C" 0))
                    (dex-sget :self "VERBOSE" "I")))
            (setq level (setq loggable (dex-invoke-virtual
                                         (dex-sget-object :self "LETTERS" "Ljava/lang/String;")
                                         "Ljava/lang/String;" "indexOf" "(I)I"
                                         (dex-invoke-virtual l "Ljava/lang/String;" "charAt" "(I)C" 0)))))
          (dex-sput :self "LEVEL" "I" level)
          (dex-sput :self "LOGGABLE" "I" loggable))))))
(java-class "Landroid/util/LongSparseArray;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public)
    :source "android/util/LongSparseArray.java")
  (:field "keys" "[J" (:private))
  (:field "values" "[Ljava/lang/Object;" (:private))
  (:field "size" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keys" "[J" (dex-new-array "[J" 10))
    (java-set-field "values" "[Ljava/lang/Object;" (dex-new-array "[Ljava/lang/Object;" 10)))
  (:method "<init>" "(I)V" (capacity) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keys" "[J" (dex-new-array "[J" 10))
    (java-set-field "values" "[Ljava/lang/Object;" (dex-new-array "[Ljava/lang/Object;" 10))
    (java-set-field "keys" "[J"
      (dex-new-array "[J" (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" capacity 1)))
    (java-set-field "values" "[Ljava/lang/Object;"
      (dex-new-array "[Ljava/lang/Object;" (dex-array-length (java-field "keys" "[J")))))
  (:method "get" "(J)Ljava/lang/Object;" (key) (:public)
    (java-return (dex-invoke-virtual this :self "get" "(JLjava/lang/Object;)Ljava/lang/Object;" key 0)))
  (:method "get" "(JLjava/lang/Object;)Ljava/lang/Object;" (key def) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([JIIJ)I" (java-field "keys" "[J") 0
               (java-field "size" "I") key)))
      (java-return (if (dex-if-gez i) (dex-aget-object (java-field "values" "[Ljava/lang/Object;") i) def))))
  (:method "delete" "(J)V" (key) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([JIIJ)I" (java-field "keys" "[J") 0
               (java-field "size" "I") key)))
      (when (dex-if-gez i) (dex-invoke-virtual this :self "removeAt" "(I)V" i))))
  (:method "remove" "(J)V" (key) (:public) (dex-invoke-virtual this :self "delete" "(J)V" key))
  (:method "removeAt" "(I)V" (index) (:public)
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (java-field "keys" "[J") (dex-add-int index 1) (java-field "keys" "[J") index
      (dex-sub-int (dex-sub-int (java-field "size" "I") index) 1))
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (java-field "values" "[Ljava/lang/Object;") (dex-add-int index 1)
      (java-field "values" "[Ljava/lang/Object;") index
      (dex-sub-int (dex-sub-int (java-field "size" "I") index) 1))
    (let* ((%array-1 (java-field "values" "[Ljava/lang/Object;"))
           (%index-2 (let* ((%old-3 (java-field "size" "I")) (%new-4 (dex-sub-int %old-3 1)))
                       (java-set-field "size" "I" %new-4)
                       %new-4)))
      (dex-aput-object %array-1 %index-2 0)))
  (:method "put" "(JLjava/lang/Object;)V" (key value) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([JIIJ)I" (java-field "keys" "[J") 0
               (java-field "size" "I") key)))
      (when (dex-if-gez i)
        (progn
          (let* ((%array-1 (java-field "values" "[Ljava/lang/Object;")) (%index-2 i))
            (dex-aput-object %array-1 %index-2 value))
          (java-return)))
      (setq i (dex-not-int i))
      (when (dex-if-eq (java-field "size" "I") (dex-array-length (java-field "keys" "[J")))
        (progn
          (java-set-field "keys" "[J"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([JI)[J" (java-field "keys" "[J")
              (dex-mul-int (java-field "size" "I") 2)))
          (java-set-field "values" "[Ljava/lang/Object;"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([Ljava/lang/Object;I)[Ljava/lang/Object;"
              (java-field "values" "[Ljava/lang/Object;") (dex-mul-int (java-field "size" "I") 2)))))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (java-field "keys" "[J") i (java-field "keys" "[J") (dex-add-int i 1)
        (dex-sub-int (java-field "size" "I") i))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (java-field "values" "[Ljava/lang/Object;") i (java-field "values" "[Ljava/lang/Object;")
        (dex-add-int i 1) (dex-sub-int (java-field "size" "I") i))
      (let* ((%array-3 (java-field "keys" "[J")) (%index-4 i)) (dex-aput-wide %array-3 %index-4 key))
      (let* ((%array-5 (java-field "values" "[Ljava/lang/Object;")) (%index-6 i))
        (dex-aput-object %array-5 %index-6 value))
      (java-set-field "size" "I" (dex-add-int (java-field "size" "I") 1))))
  (:method "size" "()I" () (:public) (java-return (java-field "size" "I")))
  (:method "keyAt" "(I)J" (index) (:public) (java-return (dex-aget-wide (java-field "keys" "[J") index)))
  (:method "valueAt" "(I)Ljava/lang/Object;" (index) (:public)
    (java-return (dex-aget-object (java-field "values" "[Ljava/lang/Object;") index)))
  (:method "setValueAt" "(ILjava/lang/Object;)V" (index value) (:public)
    (let* ((%array-1 (java-field "values" "[Ljava/lang/Object;")) (%index-2 index))
      (dex-aput-object %array-1 %index-2 value)))
  (:method "indexOfValue" "(Ljava/lang/Object;)I" (value) (:public)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (java-field "size" "I")) (setq i (dex-add-int i 1)))
        (when (dex-if-eq (dex-aget-object (java-field "values" "[Ljava/lang/Object;") i) value)
          (java-return i))))
    (java-return -1))
  (:method "indexOfKey" "(J)I" (key) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([JIIJ)I" (java-field "keys" "[J") 0
               (java-field "size" "I") key)))
      (java-return (if (dex-if-gez i) i -1))))
  (:method "clear" "()V" () (:public)
    (dex-invoke-static "Ljava/util/Arrays;" "fill" "([Ljava/lang/Object;IILjava/lang/Object;)V"
      (java-field "values" "[Ljava/lang/Object;") 0 (java-field "size" "I") 0)
    (java-set-field "size" "I" 0))
  (:method "append" "(JLjava/lang/Object;)V" (key value) (:public)
    (dex-invoke-virtual this :self "put" "(JLjava/lang/Object;)V" key value)))
(java-class "Landroid/util/LruCache;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/util/LruCache.java")
  (:field "map" "Ljava/util/LinkedHashMap;" (:private :final))
  (:field "size" "I" (:private))
  (:field "maxSize" "I" (:private))
  (:field "putCount" "I" (:private))
  (:field "createCount" "I" (:private))
  (:field "evictionCount" "I" (:private))
  (:field "hitCount" "I" (:private))
  (:field "missCount" "I" (:private))
  (:method "<init>" "(I)V" (max-size) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "map" "Ljava/util/LinkedHashMap;"
      (java-new "Ljava/util/LinkedHashMap;" "(IFZ)V" 0 (dex-const-float #x3F400000) 1))
    (when (dex-if-lez max-size)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "maxSize <= 0"))))
    (java-set-field "maxSize" "I" max-size))
  (:method "resize" "(I)V" (max-size) (:public)
    (when (dex-if-lez max-size)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "maxSize <= 0"))))
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect (java-set-field "maxSize" "I" max-size) (dex-monitor-exit %monitor-1)))
    (dex-invoke-virtual this :self "trimToSize" "(I)V" max-size))
  (:method "get" "(Ljava/lang/Object;)Ljava/lang/Object;" (key) (:public :final)
    (when (dex-if-eqz key)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "key == null"))))
    (let ((map-value 0))
      (let ((%monitor-1 this))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (progn
            (setq map-value (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                              "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" key))
            (when (dex-if-nez map-value)
              (progn
                (java-set-field "hitCount" "I" (dex-add-int (java-field "hitCount" "I") 1))
                (java-return map-value)))
            (java-set-field "missCount" "I" (dex-add-int (java-field "missCount" "I") 1)))
          (dex-monitor-exit %monitor-1)))
      (let ((created (dex-invoke-virtual this :self "create" "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
        (when (dex-if-eqz created) (java-return 0))
        (let ((%monitor-4 this))
          (dex-monitor-enter %monitor-4)
          (unwind-protect
            (progn
              (java-set-field "createCount" "I" (dex-add-int (java-field "createCount" "I") 1))
              (setq map-value (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                                "Ljava/util/LinkedHashMap;" "put"
                                "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key created))
              (if (dex-if-nez map-value)
                (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;"
                  "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key map-value)
                (java-set-field "size" "I"
                  (dex-add-int (java-field "size" "I")
                    (dex-invoke-direct this :self "safeSizeOf" "(Ljava/lang/Object;Ljava/lang/Object;)I" key
                      created)))))
            (dex-monitor-exit %monitor-4)))
        (when (dex-if-nez map-value)
          (progn
            (dex-invoke-virtual this :self "entryRemoved"
              "(ZLjava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)V" 0 key created map-value)
            (java-return map-value)))
        (dex-invoke-virtual this :self "trimToSize" "(I)V" (java-field "maxSize" "I"))
        (java-return created))))
  (:method "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (key value) (:public :final)
    (when (or (dex-if-eqz key) (dex-if-eqz value))
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "key == null || value == null"))))
    (let ((previous 0))
      (let ((%monitor-1 this))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (progn
            (java-set-field "putCount" "I" (dex-add-int (java-field "putCount" "I") 1))
            (java-set-field "size" "I"
              (dex-add-int (java-field "size" "I")
                (dex-invoke-direct this :self "safeSizeOf" "(Ljava/lang/Object;Ljava/lang/Object;)I" key value)))
            (setq previous (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                             "Ljava/util/LinkedHashMap;" "put"
                             "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
            (when (dex-if-nez previous)
              (java-set-field "size" "I"
                (dex-sub-int (java-field "size" "I")
                  (dex-invoke-direct this :self "safeSizeOf" "(Ljava/lang/Object;Ljava/lang/Object;)I" key
                    previous)))))
          (dex-monitor-exit %monitor-1)))
      (when (dex-if-nez previous)
        (dex-invoke-virtual this :self "entryRemoved"
          "(ZLjava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)V" 0 key previous value))
      (dex-invoke-virtual this :self "trimToSize" "(I)V" (java-field "maxSize" "I"))
      (java-return previous)))
  (:method "trimToSize" "(I)V" (max-size) (:public)
    (java-loop (t)
      (let ((key 0))
        (let ((value 0))
          (let ((%monitor-3 this))
            (dex-monitor-enter %monitor-3)
            (unwind-protect
              (progn
                (when (or
                        (dex-if-ltz (java-field "size" "I"))
                        (and
                          (dex-if-nez (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                                        "Ljava/util/LinkedHashMap;" "isEmpty" "()Z"))
                          (dex-if-nez (java-field "size" "I"))))
                  (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                               (java-string
                                 ("Ljava/lang/String;" (dex-invoke-virtual
                                                         (dex-invoke-virtual this :self "getClass"
                                                           "()Ljava/lang/Class;") "Ljava/lang/Class;"
                                                         "getName" "()Ljava/lang/String;"))
                                 ".sizeOf() is reporting inconsistent results!"))))
                (when (or
                        (dex-if-le (java-field "size" "I") max-size)
                        (dex-if-nez (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                                      "Ljava/util/LinkedHashMap;" "isEmpty" "()Z")))
                  (return-from break))
                (let ((eldest (dex-check-cast "Ljava/util/Map$Entry;"
                                (dex-invoke-interface
                                  (dex-invoke-interface
                                    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                                      "Ljava/util/LinkedHashMap;" "entrySet" "()Ljava/util/Set;")
                                    "Ljava/util/Set;" "iterator" "()Ljava/util/Iterator;")
                                  "Ljava/util/Iterator;" "next" "()Ljava/lang/Object;"))))
                  (setq key (dex-invoke-interface eldest "Ljava/util/Map$Entry;" "getKey"
                              "()Ljava/lang/Object;"))
                  (setq value (dex-invoke-interface eldest "Ljava/util/Map$Entry;" "getValue"
                                "()Ljava/lang/Object;"))
                  (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                    "Ljava/util/LinkedHashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" key)
                  (java-set-field "size" "I"
                    (dex-sub-int (java-field "size" "I")
                      (dex-invoke-direct this :self "safeSizeOf" "(Ljava/lang/Object;Ljava/lang/Object;)I" key
                        value)))
                  (java-set-field "evictionCount" "I" (dex-add-int (java-field "evictionCount" "I") 1))))
              (dex-monitor-exit %monitor-3)))
          (dex-invoke-virtual this :self "entryRemoved"
            "(ZLjava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)V" 1 key value 0)))))
  (:method "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" (key) (:public :final)
    (when (dex-if-eqz key)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "key == null"))))
    (let ((previous 0))
      (let ((%monitor-1 this))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (progn
            (setq previous (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                             "Ljava/util/LinkedHashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" key))
            (when (dex-if-nez previous)
              (java-set-field "size" "I"
                (dex-sub-int (java-field "size" "I")
                  (dex-invoke-direct this :self "safeSizeOf" "(Ljava/lang/Object;Ljava/lang/Object;)I" key
                    previous)))))
          (dex-monitor-exit %monitor-1)))
      (when (dex-if-nez previous)
        (dex-invoke-virtual this :self "entryRemoved"
          "(ZLjava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)V" 0 key previous 0))
      (java-return previous)))
  (:method "entryRemoved" "(ZLjava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)V"
      (evicted key old-value new-value) (:protected))
  (:method "create" "(Ljava/lang/Object;)Ljava/lang/Object;" (key) (:protected) (java-return 0))
  (:method "safeSizeOf" "(Ljava/lang/Object;Ljava/lang/Object;)I" (key value) (:private)
    (let ((result (dex-invoke-virtual this :self "sizeOf" "(Ljava/lang/Object;Ljava/lang/Object;)I" key value)))
      (when (dex-if-ltz result)
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Negative size: " ("Ljava/lang/Object;" key) "="
                       ("Ljava/lang/Object;" value)))))
      (java-return result)))
  (:method "sizeOf" "(Ljava/lang/Object;Ljava/lang/Object;)I" (key value) (:protected) (java-return 1))
  (:method "evictAll" "()V" () (:public :final) (dex-invoke-virtual this :self "trimToSize" "(I)V" -1))
  (:method "size" "()I" () (:public :final :synchronized) (java-return (java-field "size" "I")))
  (:method "maxSize" "()I" () (:public :final :synchronized) (java-return (java-field "maxSize" "I")))
  (:method "hitCount" "()I" () (:public :final :synchronized) (java-return (java-field "hitCount" "I")))
  (:method "missCount" "()I" () (:public :final :synchronized) (java-return (java-field "missCount" "I")))
  (:method "createCount" "()I" () (:public :final :synchronized) (java-return (java-field "createCount" "I")))
  (:method "putCount" "()I" () (:public :final :synchronized) (java-return (java-field "putCount" "I")))
  (:method "evictionCount" "()I" () (:public :final :synchronized)
    (java-return (java-field "evictionCount" "I")))
  (:method "snapshot" "()Ljava/util/Map;" () (:public :final :synchronized)
    (java-return (java-new "Ljava/util/LinkedHashMap;" "(Ljava/util/Map;)V"
                   (java-field "map" "Ljava/util/LinkedHashMap;"))))
  (:method "toString" "()Ljava/lang/String;" () (:public :final :synchronized)
    (let ((accesses (dex-add-int (java-field "hitCount" "I") (java-field "missCount" "I"))))
      (let ((hit-percent (if (dex-if-nez accesses)
                           (dex-div-int (dex-mul-int 100 (java-field "hitCount" "I")) accesses)
                           0)))
        (java-return (dex-invoke-static "Ljava/lang/String;" "format"
                       "(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                       (dex-const-string "LruCache[maxSize=%d,hits=%d,misses=%d,hitRate=%d%%]")
                       (java-array "[Ljava/lang/Object;"
                         (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                           (java-field "maxSize" "I"))
                         (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                           (java-field "hitCount" "I"))
                         (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                           (java-field "missCount" "I"))
                         (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                           hit-percent))))))))
(java-class "Landroid/util/MalformedJsonException;"
  (:super "Ljava/io/IOException;" :access (:public :final) :source "android/util/MalformedJsonException.java")
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Ljava/io/IOException;" "<init>" "(Ljava/lang/String;)V" message)))
(java-class "Landroid/util/Pair;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/util/Pair.java")
  (:field "first" "Ljava/lang/Object;" (:public :final))
  (:field "second" "Ljava/lang/Object;" (:public :final))
  (:method "<init>" "(Ljava/lang/Object;Ljava/lang/Object;)V" (first second) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "first" "Ljava/lang/Object;" first)
    (java-set-field "second" "Ljava/lang/Object;" second))
  (:method "create" "(Ljava/lang/Object;Ljava/lang/Object;)Landroid/util/Pair;" (a b) (:public :static)
    (java-return (java-new :self "(Ljava/lang/Object;Ljava/lang/Object;)V" a b)))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((p 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance p :self o)
                              (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                            "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                            (dex-iget-object p :self "first" "Ljava/lang/Object;")
                                            (java-field "first" "Ljava/lang/Object;"))))
                            (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                          "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                          (dex-iget-object p :self "second" "Ljava/lang/Object;")
                                          (java-field "second" "Ljava/lang/Object;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-xor-int
                   (dex-invoke-static "Ljava/util/Objects;" "hashCode" "(Ljava/lang/Object;)I"
                     (java-field "first" "Ljava/lang/Object;"))
                   (dex-invoke-static "Ljava/util/Objects;" "hashCode" "(Ljava/lang/Object;)I"
                     (java-field "second" "Ljava/lang/Object;")))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "Pair{" ("Ljava/lang/Object;" (java-field "first" "Ljava/lang/Object;")) " "
                   ("Ljava/lang/Object;" (java-field "second" "Ljava/lang/Object;")) "}"))))
(java-class "Landroid/util/Patterns;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/util/Patterns.java")
  (:field "OCTET" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "(?:25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])"))
  (:field "IPV4" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string
      "(?:25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])(?:\\.(?:25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])){3}"))
  (:field "LABEL" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "[\\p{L}\\p{N}](?:[\\p{L}\\p{N}\\-]{0,61}[\\p{L}\\p{N}])?"))
  (:field "HOST" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "(?:[\\p{L}\\p{N}](?:[\\p{L}\\p{N}\\-]{0,61}[\\p{L}\\p{N}])?\\.)+[\\p{L}]{2,63}"))
  (:field "IP_ADDRESS" "Ljava/util/regex/Pattern;" (:public :static :final))
  (:field "DOMAIN_NAME" "Ljava/util/regex/Pattern;" (:public :static :final))
  (:field "EMAIL_ADDRESS" "Ljava/util/regex/Pattern;" (:public :static :final))
  (:field "WEB_URL" "Ljava/util/regex/Pattern;" (:public :static :final))
  (:field "PHONE" "Ljava/util/regex/Pattern;" (:public :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "IP_ADDRESS" "Ljava/util/regex/Pattern;"
      (dex-invoke-static "Ljava/util/regex/Pattern;" "compile" "(Ljava/lang/String;)Ljava/util/regex/Pattern;"
        (dex-sget-object :self "IPV4" "Ljava/lang/String;")))
    (dex-sput-object :self "DOMAIN_NAME" "Ljava/util/regex/Pattern;"
      (dex-invoke-static "Ljava/util/regex/Pattern;" "compile" "(Ljava/lang/String;)Ljava/util/regex/Pattern;"
        (java-string "(?:" ("Ljava/lang/String;" (dex-sget-object :self "HOST" "Ljava/lang/String;")) "|"
          ("Ljava/lang/String;" (dex-sget-object :self "IPV4" "Ljava/lang/String;")) ")")))
    (dex-sput-object :self "EMAIL_ADDRESS" "Ljava/util/regex/Pattern;"
      (dex-invoke-static "Ljava/util/regex/Pattern;" "compile" "(Ljava/lang/String;)Ljava/util/regex/Pattern;"
        (dex-const-string
          "[A-Za-z0-9+._%\\-]{1,256}@[A-Za-z0-9][A-Za-z0-9\\-]{0,64}(?:\\.[A-Za-z0-9][A-Za-z0-9\\-]{0,25})+")))
    (dex-sput-object :self "WEB_URL" "Ljava/util/regex/Pattern;"
      (dex-invoke-static "Ljava/util/regex/Pattern;" "compile" "(Ljava/lang/String;)Ljava/util/regex/Pattern;"
        (java-string "(?:(?i:https?|rtsp|ftp)://(?:[^\\s@/]{1,64}@)?)?(?:"
          ("Ljava/lang/String;" (dex-sget-object :self "HOST" "Ljava/lang/String;")) "|"
          ("Ljava/lang/String;" (dex-sget-object :self "IPV4" "Ljava/lang/String;"))
          ")(?::\\d{1,5})?(?:[/?#][^\\s]*)?(?=\\b|$|\\s)")))
    (dex-sput-object :self "PHONE" "Ljava/util/regex/Pattern;"
      (dex-invoke-static "Ljava/util/regex/Pattern;" "compile" "(Ljava/lang/String;)Ljava/util/regex/Pattern;"
        (dex-const-string "(?:\\+[0-9]+[\\- .]*)?(?:\\([0-9]+\\)[\\- .]*)?[0-9][0-9\\- .]{3,}[0-9]")))))
(java-class "Landroid/util/Printer;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/util/Printer.java")
  (:method "println" "(Ljava/lang/String;)V" (x) (:public :abstract)))
(java-class "Landroid/util/Property;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/util/Property.java")
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "type" "Ljava/lang/Class;" (:private :final))
  (:method "<init>" "(Ljava/lang/Class;Ljava/lang/String;)V" (type name) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-set-field "type" "Ljava/lang/Class;" type))
  (:method "isReadOnly" "()Z" () (:public) (java-return 0))
  (:method "set" "(Ljava/lang/Object;Ljava/lang/Object;)V" (object value) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (java-string "Property " ("Ljava/lang/String;" (java-field "name" "Ljava/lang/String;"))
                   " is read-only"))))
  (:method "get" "(Ljava/lang/Object;)Ljava/lang/Object;" (object) (:public :abstract))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "getType" "()Ljava/lang/Class;" () (:public) (java-return (java-field "type" "Ljava/lang/Class;")))
  (:method "of" "(Ljava/lang/Class;Ljava/lang/Class;Ljava/lang/String;)Landroid/util/Property;"
      (host-type value-type name) (:public :static)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "snx: Property.of")))))
(java-class "Landroid/util/Range;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/util/Range.java")
  (:field "lower" "Ljava/lang/Comparable;" (:private :final))
  (:field "upper" "Ljava/lang/Comparable;" (:private :final))
  (:method "<init>" "(Ljava/lang/Comparable;Ljava/lang/Comparable;)V" (lower upper) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "lower" "Ljava/lang/Comparable;"
      (dex-check-cast "Ljava/lang/Comparable;"
        (dex-invoke-static "Ljava/util/Objects;" "requireNonNull"
          "(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;" lower
          (dex-const-string "lower must not be null"))))
    (java-set-field "upper" "Ljava/lang/Comparable;"
      (dex-check-cast "Ljava/lang/Comparable;"
        (dex-invoke-static "Ljava/util/Objects;" "requireNonNull"
          "(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;" upper
          (dex-const-string "upper must not be null"))))
    (when (dex-if-gtz (dex-invoke-interface lower "Ljava/lang/Comparable;" "compareTo" "(Ljava/lang/Object;)I"
                        upper))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "lower must be less than or equal to upper")))))
  (:method "create" "(Ljava/lang/Comparable;Ljava/lang/Comparable;)Landroid/util/Range;" (lower upper)
      (:public :static)
    (java-return (java-new :self "(Ljava/lang/Comparable;Ljava/lang/Comparable;)V" lower upper)))
  (:method "getLower" "()Ljava/lang/Comparable;" () (:public)
    (java-return (java-field "lower" "Ljava/lang/Comparable;")))
  (:method "getUpper" "()Ljava/lang/Comparable;" () (:public)
    (java-return (java-field "upper" "Ljava/lang/Comparable;")))
  (:method "contains" "(Ljava/lang/Comparable;)Z" (value) (:public)
    (dex-check-cast "Ljava/lang/Comparable;"
      (dex-invoke-static "Ljava/util/Objects;" "requireNonNull"
        "(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;" value
        (dex-const-string "value must not be null")))
    (java-return (b2i (and
                        (dex-if-gez (dex-invoke-interface value "Ljava/lang/Comparable;" "compareTo"
                                      "(Ljava/lang/Object;)I" (java-field "lower" "Ljava/lang/Comparable;")))
                        (dex-if-lez (dex-invoke-interface value "Ljava/lang/Comparable;" "compareTo"
                                      "(Ljava/lang/Object;)I" (java-field "upper" "Ljava/lang/Comparable;")))))))
  (:method "contains" "(Landroid/util/Range;)Z" (range) (:public)
    (dex-check-cast
      :self (dex-invoke-static "Ljava/util/Objects;" "requireNonNull"
              "(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;" range
              (dex-const-string "value must not be null")))
    (java-return (b2i (and
                        (dex-if-gez (dex-invoke-interface
                                      (dex-iget-object range :self "lower" "Ljava/lang/Comparable;")
                                      "Ljava/lang/Comparable;" "compareTo" "(Ljava/lang/Object;)I"
                                      (java-field "lower" "Ljava/lang/Comparable;")))
                        (dex-if-lez (dex-invoke-interface
                                      (dex-iget-object range :self "upper" "Ljava/lang/Comparable;")
                                      "Ljava/lang/Comparable;" "compareTo" "(Ljava/lang/Object;)I"
                                      (java-field "upper" "Ljava/lang/Comparable;")))))))
  (:method "clamp" "(Ljava/lang/Comparable;)Ljava/lang/Comparable;" (value) (:public)
    (dex-check-cast "Ljava/lang/Comparable;"
      (dex-invoke-static "Ljava/util/Objects;" "requireNonNull"
        "(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;" value
        (dex-const-string "value must not be null")))
    (when (dex-if-ltz (dex-invoke-interface value "Ljava/lang/Comparable;" "compareTo" "(Ljava/lang/Object;)I"
                        (java-field "lower" "Ljava/lang/Comparable;")))
      (java-return (java-field "lower" "Ljava/lang/Comparable;")))
    (when (dex-if-gtz (dex-invoke-interface value "Ljava/lang/Comparable;" "compareTo" "(Ljava/lang/Object;)I"
                        (java-field "upper" "Ljava/lang/Comparable;")))
      (java-return (java-field "upper" "Ljava/lang/Comparable;")))
    (java-return value))
  (:method "intersect" "(Landroid/util/Range;)Landroid/util/Range;" (range) (:public)
    (dex-check-cast
      :self (dex-invoke-static "Ljava/util/Objects;" "requireNonNull"
              "(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;" range
              (dex-const-string "range must not be null")))
    (let ((cmp-lower (dex-invoke-interface (dex-iget-object range :self "lower" "Ljava/lang/Comparable;")
                       "Ljava/lang/Comparable;" "compareTo" "(Ljava/lang/Object;)I"
                       (java-field "lower" "Ljava/lang/Comparable;"))))
      (let ((cmp-upper (dex-invoke-interface (dex-iget-object range :self "upper" "Ljava/lang/Comparable;")
                         "Ljava/lang/Comparable;" "compareTo" "(Ljava/lang/Object;)I"
                         (java-field "upper" "Ljava/lang/Comparable;"))))
        (when (and (dex-if-lez cmp-lower) (dex-if-gez cmp-upper)) (java-return this))
        (when (and (dex-if-gez cmp-lower) (dex-if-lez cmp-upper)) (java-return range))
        (java-return (dex-invoke-static :self "create"
                       "(Ljava/lang/Comparable;Ljava/lang/Comparable;)Landroid/util/Range;"
                       (if (dex-if-lez cmp-lower)
                         (java-field "lower" "Ljava/lang/Comparable;")
                         (dex-iget-object range :self "lower" "Ljava/lang/Comparable;"))
                       (if (dex-if-gez cmp-upper)
                         (java-field "upper" "Ljava/lang/Comparable;")
                         (dex-iget-object range :self "upper" "Ljava/lang/Comparable;")))))))
  (:method "intersect" "(Ljava/lang/Comparable;Ljava/lang/Comparable;)Landroid/util/Range;" (lower upper)
      (:public)
    (java-return (dex-invoke-virtual this :self "intersect" "(Landroid/util/Range;)Landroid/util/Range;"
                   (dex-invoke-static :self "create"
                     "(Ljava/lang/Comparable;Ljava/lang/Comparable;)Landroid/util/Range;" lower upper))))
  (:method "extend" "(Landroid/util/Range;)Landroid/util/Range;" (range) (:public)
    (dex-check-cast
      :self (dex-invoke-static "Ljava/util/Objects;" "requireNonNull"
              "(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;" range
              (dex-const-string "range must not be null")))
    (let ((cmp-lower (dex-invoke-interface (dex-iget-object range :self "lower" "Ljava/lang/Comparable;")
                       "Ljava/lang/Comparable;" "compareTo" "(Ljava/lang/Object;)I"
                       (java-field "lower" "Ljava/lang/Comparable;"))))
      (let ((cmp-upper (dex-invoke-interface (dex-iget-object range :self "upper" "Ljava/lang/Comparable;")
                         "Ljava/lang/Comparable;" "compareTo" "(Ljava/lang/Object;)I"
                         (java-field "upper" "Ljava/lang/Comparable;"))))
        (when (and (dex-if-lez cmp-lower) (dex-if-gez cmp-upper)) (java-return range))
        (when (and (dex-if-gez cmp-lower) (dex-if-lez cmp-upper)) (java-return this))
        (java-return (dex-invoke-static :self "create"
                       "(Ljava/lang/Comparable;Ljava/lang/Comparable;)Landroid/util/Range;"
                       (if (dex-if-gez cmp-lower)
                         (java-field "lower" "Ljava/lang/Comparable;")
                         (dex-iget-object range :self "lower" "Ljava/lang/Comparable;"))
                       (if (dex-if-lez cmp-upper)
                         (java-field "upper" "Ljava/lang/Comparable;")
                         (dex-iget-object range :self "upper" "Ljava/lang/Comparable;")))))))
  (:method "extend" "(Ljava/lang/Comparable;Ljava/lang/Comparable;)Landroid/util/Range;" (lower upper)
      (:public)
    (java-return (dex-invoke-virtual this :self "extend" "(Landroid/util/Range;)Landroid/util/Range;"
                   (dex-invoke-static :self "create"
                     "(Ljava/lang/Comparable;Ljava/lang/Comparable;)Landroid/util/Range;" lower upper))))
  (:method "extend" "(Ljava/lang/Comparable;)Landroid/util/Range;" (value) (:public)
    (dex-check-cast "Ljava/lang/Comparable;"
      (dex-invoke-static "Ljava/util/Objects;" "requireNonNull"
        "(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;" value
        (dex-const-string "value must not be null")))
    (java-return (dex-invoke-virtual this :self "extend" "(Landroid/util/Range;)Landroid/util/Range;"
                   (dex-invoke-static :self "create"
                     "(Ljava/lang/Comparable;Ljava/lang/Comparable;)Landroid/util/Range;" value value))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((r 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance r :self o)
                              (dex-if-nez (dex-invoke-interface (java-field "lower" "Ljava/lang/Comparable;")
                                            "Ljava/lang/Comparable;" "equals" "(Ljava/lang/Object;)Z"
                                            (dex-iget-object r :self "lower" "Ljava/lang/Comparable;"))))
                            (dex-if-nez (dex-invoke-interface (java-field "upper" "Ljava/lang/Comparable;")
                                          "Ljava/lang/Comparable;" "equals" "(Ljava/lang/Object;)Z"
                                          (dex-iget-object r :self "upper" "Ljava/lang/Comparable;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "hash" "([Ljava/lang/Object;)I"
                   (java-array "[Ljava/lang/Object;" (java-field "lower" "Ljava/lang/Comparable;")
                     (java-field "upper" "Ljava/lang/Comparable;")))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "[" ("Ljava/lang/Object;" (java-field "lower" "Ljava/lang/Comparable;")) ", "
                   ("Ljava/lang/Object;" (java-field "upper" "Ljava/lang/Comparable;")) "]"))))
(java-class "Landroid/util/Rational;"
  (:super "Ljava/lang/Number;" :interfaces ("Ljava/lang/Comparable;") :access (:public :final)
    :source "android/util/Rational.java")
  (:field "numerator" "I" (:private :final))
  (:field "denominator" "I" (:private :final))
  (:method "<init>" "(II)V" (numerator denominator) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Number;" "<init>" "()V")
    (java-set-field "numerator" "I" numerator)
    (java-set-field "denominator" "I" denominator))
  (:method "getNumerator" "()I" () (:public) (java-return (java-field "numerator" "I")))
  (:method "getDenominator" "()I" () (:public) (java-return (java-field "denominator" "I")))
  (:method "doubleValue" "()D" () (:public)
    (java-return (dex-div-double (dex-int-to-double (java-field "numerator" "I"))
                   (dex-int-to-double (java-field "denominator" "I")))))
  (:method "floatValue" "()F" () (:public)
    (java-return (dex-div-float (dex-int-to-float (java-field "numerator" "I"))
                   (dex-int-to-float (java-field "denominator" "I")))))
  (:method "intValue" "()I" () (:public)
    (java-return (if (dex-if-eqz (java-field "denominator" "I"))
                   0
                   (dex-div-int (java-field "numerator" "I") (java-field "denominator" "I")))))
  (:method "longValue" "()J" () (:public)
    (java-return (dex-int-to-long (dex-invoke-virtual this :self "intValue" "()I"))))
  (:method "compareTo" "(Landroid/util/Rational;)I" (o) (:public)
    (java-return (dex-invoke-static "Ljava/lang/Double;" "compare" "(DD)I"
                   (dex-invoke-virtual this :self "doubleValue" "()D")
                   (dex-invoke-virtual o :self "doubleValue" "()D")))))
(java-class "Landroid/util/Size;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/util/Size.java")
  (:field "width" "I" (:private :final))
  (:field "height" "I" (:private :final))
  (:method "<init>" "(II)V" (width height) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "width" "I" width)
    (java-set-field "height" "I" height))
  (:method "getWidth" "()I" () (:public) (java-return (java-field "width" "I")))
  (:method "getHeight" "()I" () (:public) (java-return (java-field "height" "I")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((s 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance s :self o)
                              (dex-if-eq (dex-iget s :self "width" "I") (java-field "width" "I")))
                            (dex-if-eq (dex-iget s :self "height" "I") (java-field "height" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-xor-int (java-field "height" "I")
                   (dex-or-int (dex-shl-int (java-field "width" "I") 16)
                     (dex-ushr-int (java-field "width" "I") 16)))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("I" (java-field "width" "I")) "x" ("I" (java-field "height" "I")))))
  (:method "parseSize" "(Ljava/lang/String;)Landroid/util/Size;" (s) (:public :static)
    (let ((x (if (dex-if-gez (dex-invoke-virtual s "Ljava/lang/String;" "indexOf" "(I)I" 120))
               (dex-invoke-virtual s "Ljava/lang/String;" "indexOf" "(I)I" 120)
               (dex-invoke-virtual s "Ljava/lang/String;" "indexOf" "(I)I" 42))))
      (when (dex-if-ltz x)
        (dex-throw (java-new "Ljava/lang/NumberFormatException;" "(Ljava/lang/String;)V"
                     (java-string "Invalid Size: \"" ("Ljava/lang/String;" s) "\""))))
      (java-return (java-new :self "(II)V"
                     (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                       (dex-invoke-virtual s "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0 x))
                     (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                       (dex-invoke-virtual s "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                         (dex-add-int x 1))))))))
(java-class "Landroid/util/SizeF;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/util/SizeF.java")
  (:field "width" "F" (:private :final))
  (:field "height" "F" (:private :final))
  (:method "<init>" "(FF)V" (width height) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "width" "F" width)
    (java-set-field "height" "F" height))
  (:method "getWidth" "()F" () (:public) (java-return (java-field "width" "F")))
  (:method "getHeight" "()F" () (:public) (java-return (java-field "height" "F")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((s 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance s :self o)
                              (dex-if-eqz (dex-cmpl-float (dex-iget s :self "width" "F")
                                            (java-field "width" "F"))))
                            (dex-if-eqz (dex-cmpl-float (dex-iget s :self "height" "F")
                                          (java-field "height" "F")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-xor-int
                   (dex-invoke-static "Ljava/lang/Float;" "floatToIntBits" "(F)I" (java-field "width" "F"))
                   (dex-invoke-static "Ljava/lang/Float;" "floatToIntBits" "(F)I" (java-field "height" "F")))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("F" (java-field "width" "F")) "x" ("F" (java-field "height" "F"))))))
(java-class "Landroid/util/SparseArray;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public)
    :source "android/util/SparseArray.java")
  (:field "keys" "[I")
  (:field "values" "[Ljava/lang/Object;")
  (:field "size" "I")
  (:method "<init>" "()V" () (:public :constructor) (dex-invoke-direct this :self "<init>" "(I)V" 10))
  (:method "<init>" "(I)V" (capacity) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keys" "[I"
      (dex-new-array "[I" (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" capacity 1)))
    (java-set-field "values" "[Ljava/lang/Object;"
      (dex-new-array "[Ljava/lang/Object;" (dex-array-length (java-field "keys" "[I")))))
  (:method "clone" "()Landroid/util/SparseArray;" () (:public)
    (dex-try
      (let ((c (dex-check-cast
                 :self (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
        (dex-iput-object c :self "keys" "[I"
          (dex-check-cast "[I" (dex-invoke-virtual (java-field "keys" "[I") "[I" "clone"
                                 "()Ljava/lang/Object;")))
        (dex-iput-object c :self "values" "[Ljava/lang/Object;"
          (dex-check-cast "[Ljava/lang/Object;"
            (dex-invoke-virtual (java-field "values" "[Ljava/lang/Object;") "[Ljava/lang/Object;" "clone"
              "()Ljava/lang/Object;")))
        (java-return c))
      (:catch ("Ljava/lang/CloneNotSupportedException;") e
        (dex-throw (java-new "Ljava/lang/AssertionError;" "(Ljava/lang/Object;)V" e)))))
  (:method "contains" "(I)Z" (key) (:public)
    (java-return (b2i (dex-if-gez (dex-invoke-virtual this :self "indexOfKey" "(I)I" key)))))
  (:method "get" "(I)Ljava/lang/Object;" (key) (:public)
    (java-return (dex-invoke-virtual this :self "get" "(ILjava/lang/Object;)Ljava/lang/Object;" key 0)))
  (:method "get" "(ILjava/lang/Object;)Ljava/lang/Object;" (key def) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (java-return (if (dex-if-gez i) (dex-aget-object (java-field "values" "[Ljava/lang/Object;") i) def))))
  (:method "delete" "(I)V" (key) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (when (dex-if-gez i) (dex-invoke-virtual this :self "removeAt" "(I)V" i))))
  (:method "remove" "(I)V" (key) (:public) (dex-invoke-virtual this :self "delete" "(I)V" key))
  (:method "removeAt" "(I)V" (index) (:public)
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (java-field "keys" "[I") (dex-add-int index 1) (java-field "keys" "[I") index
      (dex-sub-int (dex-sub-int (java-field "size" "I") index) 1))
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (java-field "values" "[Ljava/lang/Object;") (dex-add-int index 1)
      (java-field "values" "[Ljava/lang/Object;") index
      (dex-sub-int (dex-sub-int (java-field "size" "I") index) 1))
    (let* ((%array-1 (java-field "values" "[Ljava/lang/Object;"))
           (%index-2 (let* ((%old-3 (java-field "size" "I")) (%new-4 (dex-sub-int %old-3 1)))
                       (java-set-field "size" "I" %new-4)
                       %new-4)))
      (dex-aput-object %array-1 %index-2 0)))
  (:method "removeAtRange" "(II)V" (index count) (:public)
    (let* ((i 0))
      (java-loop ((and (dex-if-lt i count) (dex-if-lt index (java-field "size" "I")))
                  (setq i (dex-add-int i 1)))
        (dex-invoke-virtual this :self "removeAt" "(I)V" index))))
  (:method "removeReturnOld" "(I)Ljava/lang/Object;" (key) (:public)
    (let ((old (dex-invoke-virtual this :self "get" "(I)Ljava/lang/Object;" key)))
      (dex-invoke-virtual this :self "delete" "(I)V" key)
      (java-return old)))
  (:method "set" "(ILjava/lang/Object;)V" (key value) (:public)
    (dex-invoke-virtual this :self "put" "(ILjava/lang/Object;)V" key value))
  (:method "put" "(ILjava/lang/Object;)V" (key value) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (when (dex-if-gez i)
        (progn
          (let* ((%array-1 (java-field "values" "[Ljava/lang/Object;")) (%index-2 i))
            (dex-aput-object %array-1 %index-2 value))
          (java-return)))
      (setq i (dex-not-int i))
      (when (dex-if-eq (java-field "size" "I") (dex-array-length (java-field "keys" "[I")))
        (progn
          (java-set-field "keys" "[I"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "keys" "[I")
              (dex-mul-int (java-field "size" "I") 2)))
          (java-set-field "values" "[Ljava/lang/Object;"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([Ljava/lang/Object;I)[Ljava/lang/Object;"
              (java-field "values" "[Ljava/lang/Object;") (dex-mul-int (java-field "size" "I") 2)))))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (java-field "keys" "[I") i (java-field "keys" "[I") (dex-add-int i 1)
        (dex-sub-int (java-field "size" "I") i))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (java-field "values" "[Ljava/lang/Object;") i (java-field "values" "[Ljava/lang/Object;")
        (dex-add-int i 1) (dex-sub-int (java-field "size" "I") i))
      (let* ((%array-3 (java-field "keys" "[I")) (%index-4 i)) (dex-aput %array-3 %index-4 key))
      (let* ((%array-5 (java-field "values" "[Ljava/lang/Object;")) (%index-6 i))
        (dex-aput-object %array-5 %index-6 value))
      (java-set-field "size" "I" (dex-add-int (java-field "size" "I") 1))))
  (:method "putAll" "(Landroid/util/SparseArray;)V" (other) (:public)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual other :self "size" "()I")) (setq i (dex-add-int i 1)))
        (dex-invoke-virtual this :self "put" "(ILjava/lang/Object;)V"
          (dex-invoke-virtual other :self "keyAt" "(I)I" i)
          (dex-invoke-virtual other :self "valueAt" "(I)Ljava/lang/Object;" i)))))
  (:method "size" "()I" () (:public) (java-return (java-field "size" "I")))
  (:method "keyAt" "(I)I" (index) (:public) (java-return (dex-aget (java-field "keys" "[I") index)))
  (:method "valueAt" "(I)Ljava/lang/Object;" (index) (:public)
    (java-return (dex-aget-object (java-field "values" "[Ljava/lang/Object;") index)))
  (:method "setValueAt" "(ILjava/lang/Object;)V" (index value) (:public)
    (let* ((%array-1 (java-field "values" "[Ljava/lang/Object;")) (%index-2 index))
      (dex-aput-object %array-1 %index-2 value)))
  (:method "indexOfKey" "(I)I" (key) (:public)
    (java-return (if (dex-if-gez (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I"
                                   (java-field "keys" "[I") 0 (java-field "size" "I") key))
                   (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I")
                     0 (java-field "size" "I") key)
                   -1)))
  (:method "indexOfValue" "(Ljava/lang/Object;)I" (value) (:public)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (java-field "size" "I")) (setq i (dex-add-int i 1)))
        (when (dex-if-eq (dex-aget-object (java-field "values" "[Ljava/lang/Object;") i) value)
          (java-return i))))
    (java-return -1))
  (:method "clear" "()V" () (:public)
    (dex-invoke-static "Ljava/util/Arrays;" "fill" "([Ljava/lang/Object;IILjava/lang/Object;)V"
      (java-field "values" "[Ljava/lang/Object;") 0 (java-field "size" "I") 0)
    (java-set-field "size" "I" 0))
  (:method "append" "(ILjava/lang/Object;)V" (key value) (:public)
    (dex-invoke-virtual this :self "put" "(ILjava/lang/Object;)V" key value))
  (:method "contentEquals" "(Landroid/util/SparseArray;)Z" (other) (:public)
    (when (or (dex-if-eqz other) (dex-if-ne (dex-iget other :self "size" "I") (java-field "size" "I")))
      (java-return 0))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (java-field "size" "I")) (setq i (dex-add-int i 1)))
        (when (or
                (dex-if-ne (dex-aget (java-field "keys" "[I") i)
                  (dex-aget (dex-iget-object other :self "keys" "[I") i))
                (not (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                   "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                   (dex-aget-object (java-field "values" "[Ljava/lang/Object;") i)
                                   (dex-aget-object
                                     (dex-iget-object other :self "values" "[Ljava/lang/Object;") i)))))
          (java-return 0))))
    (java-return 1))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "(Ljava/lang/String;)V" (dex-const-string "{"))))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (java-field "size" "I")) (setq i (dex-add-int i 1)))
          (dex-invoke-virtual
            (dex-invoke-virtual
              (dex-invoke-virtual
                (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                  (if (dex-if-gtz i) (dex-const-string ", ") (dex-const-string "")))
                "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
                (dex-aget (java-field "keys" "[I") i)) "Ljava/lang/StringBuilder;" "append"
              "(C)Ljava/lang/StringBuilder;" 61) "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/Object;)Ljava/lang/StringBuilder;"
            (dex-aget-object (java-field "values" "[Ljava/lang/Object;") i))))
      (java-return (dex-invoke-virtual
                     (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                       125) "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))))
(java-class "Landroid/util/SparseBooleanArray;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public)
    :source "android/util/SparseBooleanArray.java")
  (:field "keys" "[I" (:private))
  (:field "values" "[Z" (:private))
  (:field "size" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keys" "[I" (dex-new-array "[I" 10))
    (java-set-field "values" "[Z" (dex-new-array "[Z" 10)))
  (:method "<init>" "(I)V" (capacity) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keys" "[I" (dex-new-array "[I" 10))
    (java-set-field "values" "[Z" (dex-new-array "[Z" 10))
    (java-set-field "keys" "[I"
      (dex-new-array "[I" (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" capacity 1)))
    (java-set-field "values" "[Z" (dex-new-array "[Z" (dex-array-length (java-field "keys" "[I")))))
  (:method "clone" "()Landroid/util/SparseBooleanArray;" () (:public)
    (let ((c (java-new :self "()V")))
      (dex-iput-object c :self "keys" "[I"
        (dex-check-cast "[I" (dex-invoke-virtual (java-field "keys" "[I") "[I" "clone" "()Ljava/lang/Object;")))
      (dex-iput-object c :self "values" "[Z"
        (dex-check-cast "[Z" (dex-invoke-virtual (java-field "values" "[Z") "[Z" "clone"
                               "()Ljava/lang/Object;")))
      (dex-iput c :self "size" "I" (java-field "size" "I"))
      (java-return c)))
  (:method "get" "(I)Z" (key) (:public)
    (java-return (dex-invoke-virtual this :self "get" "(IZ)Z" key
                   (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;"
                     (dex-invoke-static :self "defaultValue" "()Z")))))
  (:method "defaultValue" "()Z" () (:private :static)
    (java-return (dex-sget-boolean "Landroid/util/SparseBooleanArray$booleanDefault;" "VALUE" "Z")))
  (:method "get" "(IZ)Z" (key def) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (java-return (if (dex-if-gez i) (dex-aget-boolean (java-field "values" "[Z") i) def))))
  (:method "delete" "(I)V" (key) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (when (dex-if-gez i) (dex-invoke-virtual this :self "removeAt" "(I)V" i))))
  (:method "removeAt" "(I)V" (index) (:public)
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (java-field "keys" "[I") (dex-add-int index 1) (java-field "keys" "[I") index
      (dex-sub-int (dex-sub-int (java-field "size" "I") index) 1))
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (java-field "values" "[Z") (dex-add-int index 1) (java-field "values" "[Z") index
      (dex-sub-int (dex-sub-int (java-field "size" "I") index) 1))
    (java-set-field "size" "I" (dex-sub-int (java-field "size" "I") 1)))
  (:method "put" "(IZ)V" (key value) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (when (dex-if-gez i)
        (progn
          (let* ((%array-1 (java-field "values" "[Z")) (%index-2 i))
            (dex-aput-boolean %array-1 %index-2 value))
          (java-return)))
      (setq i (dex-not-int i))
      (when (dex-if-eq (java-field "size" "I") (dex-array-length (java-field "keys" "[I")))
        (progn
          (java-set-field "keys" "[I"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "keys" "[I")
              (dex-mul-int (java-field "size" "I") 2)))
          (java-set-field "values" "[Z"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([ZI)[Z" (java-field "values" "[Z")
              (dex-mul-int (java-field "size" "I") 2)))))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (java-field "keys" "[I") i (java-field "keys" "[I") (dex-add-int i 1)
        (dex-sub-int (java-field "size" "I") i))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (java-field "values" "[Z") i (java-field "values" "[Z") (dex-add-int i 1)
        (dex-sub-int (java-field "size" "I") i))
      (let* ((%array-3 (java-field "keys" "[I")) (%index-4 i)) (dex-aput %array-3 %index-4 key))
      (let* ((%array-5 (java-field "values" "[Z")) (%index-6 i)) (dex-aput-boolean %array-5 %index-6 value))
      (java-set-field "size" "I" (dex-add-int (java-field "size" "I") 1))))
  (:method "size" "()I" () (:public) (java-return (java-field "size" "I")))
  (:method "keyAt" "(I)I" (index) (:public) (java-return (dex-aget (java-field "keys" "[I") index)))
  (:method "valueAt" "(I)Z" (index) (:public)
    (java-return (dex-aget-boolean (java-field "values" "[Z") index)))
  (:method "setValueAt" "(IZ)V" (index value) (:public)
    (let* ((%array-1 (java-field "values" "[Z")) (%index-2 index)) (dex-aput-boolean %array-1 %index-2 value)))
  (:method "indexOfKey" "(I)I" (key) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (java-return (if (dex-if-gez i) i -1))))
  (:method "indexOfValue" "(Z)I" (value) (:public)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (java-field "size" "I")) (setq i (dex-add-int i 1)))
        (when (dex-if-eq (dex-aget-boolean (java-field "values" "[Z") i) value) (java-return i))))
    (java-return -1))
  (:method "clear" "()V" () (:public) (java-set-field "size" "I" 0))
  (:method "append" "(IZ)V" (key value) (:public) (dex-invoke-virtual this :self "put" "(IZ)V" key value))
  (:method "copyKeys" "()[I" () (:public)
    (java-return (if (dex-if-eqz (java-field "size" "I"))
                   0
                   (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "keys" "[I")
                     (java-field "size" "I"))))))
(java-class "Landroid/util/SparseBooleanArray$booleanDefault;"
  (:super "Ljava/lang/Object;" :access (:private :static :final)
    :source "android/util/SparseBooleanArray.java" :outer "Landroid/util/SparseBooleanArray;")
  (:field "VALUE" "Z" (:static :final) 0)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/util/SparseIntArray;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public)
    :source "android/util/SparseIntArray.java")
  (:field "keys" "[I" (:private))
  (:field "values" "[I" (:private))
  (:field "size" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keys" "[I" (dex-new-array "[I" 10))
    (java-set-field "values" "[I" (dex-new-array "[I" 10)))
  (:method "<init>" "(I)V" (capacity) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keys" "[I" (dex-new-array "[I" 10))
    (java-set-field "values" "[I" (dex-new-array "[I" 10))
    (java-set-field "keys" "[I"
      (dex-new-array "[I" (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" capacity 1)))
    (java-set-field "values" "[I" (dex-new-array "[I" (dex-array-length (java-field "keys" "[I")))))
  (:method "clone" "()Landroid/util/SparseIntArray;" () (:public)
    (let ((c (java-new :self "()V")))
      (dex-iput-object c :self "keys" "[I"
        (dex-check-cast "[I" (dex-invoke-virtual (java-field "keys" "[I") "[I" "clone" "()Ljava/lang/Object;")))
      (dex-iput-object c :self "values" "[I"
        (dex-check-cast "[I" (dex-invoke-virtual (java-field "values" "[I") "[I" "clone"
                               "()Ljava/lang/Object;")))
      (dex-iput c :self "size" "I" (java-field "size" "I"))
      (java-return c)))
  (:method "get" "(I)I" (key) (:public)
    (java-return (dex-invoke-virtual this :self "get" "(II)I" key
                   (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                     (dex-invoke-static :self "defaultValue" "()I")))))
  (:method "defaultValue" "()I" () (:private :static)
    (java-return (dex-sget "Landroid/util/SparseIntArray$intDefault;" "VALUE" "I")))
  (:method "get" "(II)I" (key def) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (java-return (if (dex-if-gez i) (dex-aget (java-field "values" "[I") i) def))))
  (:method "delete" "(I)V" (key) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (when (dex-if-gez i) (dex-invoke-virtual this :self "removeAt" "(I)V" i))))
  (:method "removeAt" "(I)V" (index) (:public)
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (java-field "keys" "[I") (dex-add-int index 1) (java-field "keys" "[I") index
      (dex-sub-int (dex-sub-int (java-field "size" "I") index) 1))
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (java-field "values" "[I") (dex-add-int index 1) (java-field "values" "[I") index
      (dex-sub-int (dex-sub-int (java-field "size" "I") index) 1))
    (java-set-field "size" "I" (dex-sub-int (java-field "size" "I") 1)))
  (:method "put" "(II)V" (key value) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (when (dex-if-gez i)
        (progn
          (let* ((%array-1 (java-field "values" "[I")) (%index-2 i)) (dex-aput %array-1 %index-2 value))
          (java-return)))
      (setq i (dex-not-int i))
      (when (dex-if-eq (java-field "size" "I") (dex-array-length (java-field "keys" "[I")))
        (progn
          (java-set-field "keys" "[I"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "keys" "[I")
              (dex-mul-int (java-field "size" "I") 2)))
          (java-set-field "values" "[I"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "values" "[I")
              (dex-mul-int (java-field "size" "I") 2)))))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (java-field "keys" "[I") i (java-field "keys" "[I") (dex-add-int i 1)
        (dex-sub-int (java-field "size" "I") i))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (java-field "values" "[I") i (java-field "values" "[I") (dex-add-int i 1)
        (dex-sub-int (java-field "size" "I") i))
      (let* ((%array-3 (java-field "keys" "[I")) (%index-4 i)) (dex-aput %array-3 %index-4 key))
      (let* ((%array-5 (java-field "values" "[I")) (%index-6 i)) (dex-aput %array-5 %index-6 value))
      (java-set-field "size" "I" (dex-add-int (java-field "size" "I") 1))))
  (:method "size" "()I" () (:public) (java-return (java-field "size" "I")))
  (:method "keyAt" "(I)I" (index) (:public) (java-return (dex-aget (java-field "keys" "[I") index)))
  (:method "valueAt" "(I)I" (index) (:public) (java-return (dex-aget (java-field "values" "[I") index)))
  (:method "setValueAt" "(II)V" (index value) (:public)
    (let* ((%array-1 (java-field "values" "[I")) (%index-2 index)) (dex-aput %array-1 %index-2 value)))
  (:method "indexOfKey" "(I)I" (key) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (java-return (if (dex-if-gez i) i -1))))
  (:method "indexOfValue" "(I)I" (value) (:public)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (java-field "size" "I")) (setq i (dex-add-int i 1)))
        (when (dex-if-eq (dex-aget (java-field "values" "[I") i) value) (java-return i))))
    (java-return -1))
  (:method "clear" "()V" () (:public) (java-set-field "size" "I" 0))
  (:method "append" "(II)V" (key value) (:public) (dex-invoke-virtual this :self "put" "(II)V" key value))
  (:method "copyKeys" "()[I" () (:public)
    (java-return (if (dex-if-eqz (java-field "size" "I"))
                   0
                   (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "keys" "[I")
                     (java-field "size" "I"))))))
(java-class "Landroid/util/SparseIntArray$intDefault;"
  (:super "Ljava/lang/Object;" :access (:private :static :final) :source "android/util/SparseIntArray.java"
    :outer "Landroid/util/SparseIntArray;")
  (:field "VALUE" "I" (:static :final) 0)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/util/SparseLongArray;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public)
    :source "android/util/SparseLongArray.java")
  (:field "keys" "[I" (:private))
  (:field "values" "[J" (:private))
  (:field "size" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keys" "[I" (dex-new-array "[I" 10))
    (java-set-field "values" "[J" (dex-new-array "[J" 10)))
  (:method "<init>" "(I)V" (capacity) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keys" "[I" (dex-new-array "[I" 10))
    (java-set-field "values" "[J" (dex-new-array "[J" 10))
    (java-set-field "keys" "[I"
      (dex-new-array "[I" (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" capacity 1)))
    (java-set-field "values" "[J" (dex-new-array "[J" (dex-array-length (java-field "keys" "[I")))))
  (:method "clone" "()Landroid/util/SparseLongArray;" () (:public)
    (let ((c (java-new :self "()V")))
      (dex-iput-object c :self "keys" "[I"
        (dex-check-cast "[I" (dex-invoke-virtual (java-field "keys" "[I") "[I" "clone" "()Ljava/lang/Object;")))
      (dex-iput-object c :self "values" "[J"
        (dex-check-cast "[J" (dex-invoke-virtual (java-field "values" "[J") "[J" "clone"
                               "()Ljava/lang/Object;")))
      (dex-iput c :self "size" "I" (java-field "size" "I"))
      (java-return c)))
  (:method "get" "(I)J" (key) (:public)
    (java-return (dex-invoke-virtual this :self "get" "(IJ)J" key
                   (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                     (dex-invoke-static :self "defaultValue" "()J")))))
  (:method "defaultValue" "()J" () (:private :static)
    (java-return (dex-sget-wide "Landroid/util/SparseLongArray$longDefault;" "VALUE" "J")))
  (:method "get" "(IJ)J" (key def) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (java-return (if (dex-if-gez i) (dex-aget-wide (java-field "values" "[J") i) def))))
  (:method "delete" "(I)V" (key) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (when (dex-if-gez i) (dex-invoke-virtual this :self "removeAt" "(I)V" i))))
  (:method "removeAt" "(I)V" (index) (:public)
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (java-field "keys" "[I") (dex-add-int index 1) (java-field "keys" "[I") index
      (dex-sub-int (dex-sub-int (java-field "size" "I") index) 1))
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (java-field "values" "[J") (dex-add-int index 1) (java-field "values" "[J") index
      (dex-sub-int (dex-sub-int (java-field "size" "I") index) 1))
    (java-set-field "size" "I" (dex-sub-int (java-field "size" "I") 1)))
  (:method "put" "(IJ)V" (key value) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (when (dex-if-gez i)
        (progn
          (let* ((%array-1 (java-field "values" "[J")) (%index-2 i)) (dex-aput-wide %array-1 %index-2 value))
          (java-return)))
      (setq i (dex-not-int i))
      (when (dex-if-eq (java-field "size" "I") (dex-array-length (java-field "keys" "[I")))
        (progn
          (java-set-field "keys" "[I"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "keys" "[I")
              (dex-mul-int (java-field "size" "I") 2)))
          (java-set-field "values" "[J"
            (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([JI)[J" (java-field "values" "[J")
              (dex-mul-int (java-field "size" "I") 2)))))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (java-field "keys" "[I") i (java-field "keys" "[I") (dex-add-int i 1)
        (dex-sub-int (java-field "size" "I") i))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (java-field "values" "[J") i (java-field "values" "[J") (dex-add-int i 1)
        (dex-sub-int (java-field "size" "I") i))
      (let* ((%array-3 (java-field "keys" "[I")) (%index-4 i)) (dex-aput %array-3 %index-4 key))
      (let* ((%array-5 (java-field "values" "[J")) (%index-6 i)) (dex-aput-wide %array-5 %index-6 value))
      (java-set-field "size" "I" (dex-add-int (java-field "size" "I") 1))))
  (:method "size" "()I" () (:public) (java-return (java-field "size" "I")))
  (:method "keyAt" "(I)I" (index) (:public) (java-return (dex-aget (java-field "keys" "[I") index)))
  (:method "valueAt" "(I)J" (index) (:public) (java-return (dex-aget-wide (java-field "values" "[J") index)))
  (:method "setValueAt" "(IJ)V" (index value) (:public)
    (let* ((%array-1 (java-field "values" "[J")) (%index-2 index)) (dex-aput-wide %array-1 %index-2 value)))
  (:method "indexOfKey" "(I)I" (key) (:public)
    (let ((i (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (java-field "keys" "[I") 0
               (java-field "size" "I") key)))
      (java-return (if (dex-if-gez i) i -1))))
  (:method "indexOfValue" "(J)I" (value) (:public)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (java-field "size" "I")) (setq i (dex-add-int i 1)))
        (when (dex-if-eqz (dex-cmp-long (dex-aget-wide (java-field "values" "[J") i) value)) (java-return i))))
    (java-return -1))
  (:method "clear" "()V" () (:public) (java-set-field "size" "I" 0))
  (:method "append" "(IJ)V" (key value) (:public) (dex-invoke-virtual this :self "put" "(IJ)V" key value))
  (:method "copyKeys" "()[I" () (:public)
    (java-return (if (dex-if-eqz (java-field "size" "I"))
                   0
                   (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "keys" "[I")
                     (java-field "size" "I"))))))
(java-class "Landroid/util/SparseLongArray$longDefault;"
  (:super "Ljava/lang/Object;" :access (:private :static :final) :source "android/util/SparseLongArray.java"
    :outer "Landroid/util/SparseLongArray;")
  (:field "VALUE" "J" (:static :final) 0)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/util/StateSet;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/util/StateSet.java")
  (:field "WILD_CARD" "[I" (:public :static :final))
  (:field "NOTHING" "[I" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isWildCard" "([I)Z" (state-set-or-spec) (:public :static)
    (java-return (b2i (or
                        (dex-if-eqz (dex-array-length state-set-or-spec))
                        (dex-if-eqz (dex-aget state-set-or-spec 0))))))
  (:method "stateSetMatches" "([I[I)Z" (spec state-set) (:public :static)
    (when (dex-if-eqz state-set)
      (java-return (b2i (or
                          (dex-if-eqz spec)
                          (dex-if-nez (dex-invoke-static :self "isWildCard" "([I)Z" spec))))))
    (java-for-each (s "[I" spec)
      (when (dex-if-eqz s) (java-return 1))
      (let ((must-match (b2i (dex-if-gtz s))))
        (let ((found 0))
          (let ((want (if (dex-if-nez must-match) s (dex-neg-int s))))
            (java-for-each (t% "[I" state-set)
              (when (dex-if-eqz t%) (return-from break))
              (when (dex-if-eq t% want) (progn (setq found 1) (return-from break))))
            (when (dex-if-ne found must-match) (java-return 0))))))
    (java-return 1))
  (:method "stateSetMatches" "([II)Z" (spec state) (:public :static)
    (java-for-each (s "[I" spec)
      (when (dex-if-eqz s) (java-return 1))
      (when (dex-if-nez (if (dex-if-gtz s) (b2i (dex-if-ne state s)) (b2i (dex-if-eq state (dex-neg-int s)))))
        (java-return 0)))
    (java-return 1))
  (:method "trimStateSet" "([II)[I" (states new-size) (:public :static)
    (when (dex-if-eq (dex-array-length states) new-size) (java-return states))
    (java-return (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" states new-size)))
  (:method "dump" "([I)Ljava/lang/String;" (states) (:public :static)
    (java-return (dex-invoke-static "Ljava/util/Arrays;" "toString" "([I)Ljava/lang/String;" states)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "WILD_CARD" "[I" (dex-new-array "[I" 0))
    (dex-sput-object :self "NOTHING" "[I" (java-array "[I" 0))))
(java-class "Landroid/util/TypedValue;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/util/TypedValue.java")
  (:field "TYPE_NULL" "I" (:public :static :final) 0)
  (:field "TYPE_REFERENCE" "I" (:public :static :final) 1)
  (:field "TYPE_ATTRIBUTE" "I" (:public :static :final) 2)
  (:field "TYPE_STRING" "I" (:public :static :final) 3)
  (:field "TYPE_FLOAT" "I" (:public :static :final) 4)
  (:field "TYPE_DIMENSION" "I" (:public :static :final) 5)
  (:field "TYPE_FRACTION" "I" (:public :static :final) 6)
  (:field "TYPE_FIRST_INT" "I" (:public :static :final) 16)
  (:field "TYPE_INT_DEC" "I" (:public :static :final) 16)
  (:field "TYPE_INT_HEX" "I" (:public :static :final) 17)
  (:field "TYPE_INT_BOOLEAN" "I" (:public :static :final) 18)
  (:field "TYPE_FIRST_COLOR_INT" "I" (:public :static :final) 28)
  (:field "TYPE_INT_COLOR_ARGB8" "I" (:public :static :final) 28)
  (:field "TYPE_INT_COLOR_RGB8" "I" (:public :static :final) 29)
  (:field "TYPE_INT_COLOR_ARGB4" "I" (:public :static :final) 30)
  (:field "TYPE_INT_COLOR_RGB4" "I" (:public :static :final) 31)
  (:field "TYPE_LAST_COLOR_INT" "I" (:public :static :final) 31)
  (:field "TYPE_LAST_INT" "I" (:public :static :final) 31)
  (:field "COMPLEX_UNIT_SHIFT" "I" (:public :static :final) 0)
  (:field "COMPLEX_UNIT_MASK" "I" (:public :static :final) 15)
  (:field "COMPLEX_UNIT_PX" "I" (:public :static :final) 0)
  (:field "COMPLEX_UNIT_DIP" "I" (:public :static :final) 1)
  (:field "COMPLEX_UNIT_SP" "I" (:public :static :final) 2)
  (:field "COMPLEX_UNIT_PT" "I" (:public :static :final) 3)
  (:field "COMPLEX_UNIT_IN" "I" (:public :static :final) 4)
  (:field "COMPLEX_UNIT_MM" "I" (:public :static :final) 5)
  (:field "COMPLEX_UNIT_FRACTION" "I" (:public :static :final) 0)
  (:field "COMPLEX_UNIT_FRACTION_PARENT" "I" (:public :static :final) 1)
  (:field "COMPLEX_RADIX_SHIFT" "I" (:public :static :final) 4)
  (:field "COMPLEX_RADIX_MASK" "I" (:public :static :final) 3)
  (:field "COMPLEX_RADIX_23p0" "I" (:public :static :final) 0)
  (:field "COMPLEX_RADIX_16p7" "I" (:public :static :final) 1)
  (:field "COMPLEX_RADIX_8p15" "I" (:public :static :final) 2)
  (:field "COMPLEX_RADIX_0p23" "I" (:public :static :final) 3)
  (:field "COMPLEX_MANTISSA_SHIFT" "I" (:public :static :final) 8)
  (:field "COMPLEX_MANTISSA_MASK" "I" (:public :static :final) 16777215)
  (:field "DATA_NULL_UNDEFINED" "I" (:public :static :final) 0)
  (:field "DATA_NULL_EMPTY" "I" (:public :static :final) 1)
  (:field "DENSITY_DEFAULT" "I" (:public :static :final) 0)
  (:field "DENSITY_NONE" "I" (:public :static :final) 65535)
  (:field "type" "I" (:public))
  (:field "string" "Ljava/lang/CharSequence;" (:public))
  (:field "data" "I" (:public))
  (:field "assetCookie" "I" (:public))
  (:field "resourceId" "I" (:public))
  (:field "sourceResourceId" "I" (:public))
  (:field "changingConfigurations" "I" (:public))
  (:field "density" "I" (:public))
  (:field "MANTISSA_MULT" "F" (:private :static :final) (dex-const-float #x3B800000))
  (:field "RADIX_MULTS" "[F" (:private :static :final))
  (:field "DIMENSION_UNITS" "[Ljava/lang/String;" (:private :static :final))
  (:field "FRACTION_UNITS" "[Ljava/lang/String;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "changingConfigurations" "I" -1))
  (:method "getFloat" "()F" () (:public :final)
    (java-return (dex-invoke-static "Ljava/lang/Float;" "intBitsToFloat" "(I)F" (java-field "data" "I"))))
  (:method "isColorType" "()Z" () (:public)
    (java-return (b2i (and
                        (dex-if-ge (java-field "type" "I") (dex-sget :self "TYPE_FIRST_COLOR_INT" "I"))
                        (dex-if-le (java-field "type" "I") (dex-sget :self "TYPE_LAST_COLOR_INT" "I"))))))
  (:method "complexToFloat" "(I)F" (complex) (:public :static)
    (java-return (dex-mul-float
                   (dex-int-to-float (dex-and-int complex (dex-shl-int
                                                            (dex-sget :self "COMPLEX_MANTISSA_MASK" "I")
                                                            (dex-sget :self "COMPLEX_MANTISSA_SHIFT" "I"))))
                   (dex-aget (dex-sget-object :self "RADIX_MULTS" "[F")
                     (dex-and-int (dex-shr-int complex (dex-sget :self "COMPLEX_RADIX_SHIFT" "I"))
                       (dex-sget :self "COMPLEX_RADIX_MASK" "I"))))))
  (:method "complexToDimension" "(ILandroid/util/DisplayMetrics;)F" (data metrics) (:public :static)
    (java-return (dex-invoke-static :self "applyDimension" "(IFLandroid/util/DisplayMetrics;)F"
                   (dex-and-int (dex-shr-int data (dex-sget :self "COMPLEX_UNIT_SHIFT" "I"))
                     (dex-sget :self "COMPLEX_UNIT_MASK" "I"))
                   (dex-invoke-static :self "complexToFloat" "(I)F" data) metrics)))
  (:method "complexToDimensionPixelOffset" "(ILandroid/util/DisplayMetrics;)I" (data metrics)
      (:public :static)
    (java-return (dex-float-to-int (dex-invoke-static :self "complexToDimension"
                                     "(ILandroid/util/DisplayMetrics;)F" data metrics))))
  (:method "complexToDimensionPixelSize" "(ILandroid/util/DisplayMetrics;)I" (data metrics) (:public :static)
    (let ((value (dex-invoke-static :self "complexToDimension" "(ILandroid/util/DisplayMetrics;)F" data
                   metrics)))
      (let ((res (dex-float-to-int (if (dex-if-gez (dex-cmpl-float value (dex-int-to-float 0)))
                                     (dex-add-float value (dex-const-float #x3F000000))
                                     (dex-sub-float value (dex-const-float #x3F000000))))))
        (when (dex-if-nez res) (java-return res))
        (when (dex-if-eqz (dex-cmpl-float value (dex-int-to-float 0))) (java-return 0))
        (java-return (if (dex-if-gtz (dex-cmpl-float value (dex-int-to-float 0))) 1 -1)))))
  (:method "complexToFraction" "(IFF)F" (data base pbase) (:public :static)
    (block break-1
      (let ((%switch-2 (dex-and-int (dex-shr-int data (dex-sget :self "COMPLEX_UNIT_SHIFT" "I"))
                         (dex-sget :self "COMPLEX_UNIT_MASK" "I"))))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((1) case-4) (:default case-5))
          case-3
          (java-return (dex-mul-float (dex-invoke-static :self "complexToFloat" "(I)F" data) base))
          case-4
          (java-return (dex-mul-float (dex-invoke-static :self "complexToFloat" "(I)F" data) pbase))
          case-5
          (java-return (dex-int-to-float 0))))))
  (:method "applyDimension" "(IFLandroid/util/DisplayMetrics;)F" (unit value metrics) (:public :static)
    (block break-1
      (let ((%switch-2 unit))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((1) case-4) ((2) case-5) ((3) case-6) ((4) case-7)
            ((5) case-8) (:default case-9))
          case-3
          (java-return value)
          case-4
          (java-return (dex-mul-float value (dex-iget metrics "Landroid/util/DisplayMetrics;" "density" "F")))
          case-5
          (java-return (dex-mul-float value (dex-iget metrics "Landroid/util/DisplayMetrics;" "scaledDensity"
                                              "F")))
          case-6
          (java-return (dex-mul-float
                         (dex-mul-float value (dex-iget metrics "Landroid/util/DisplayMetrics;" "xdpi" "F"))
                         (dex-div-float (dex-const-float #x3F800000) (dex-int-to-float 72))))
          case-7
          (java-return (dex-mul-float value (dex-iget metrics "Landroid/util/DisplayMetrics;" "xdpi" "F")))
          case-8
          (java-return (dex-mul-float
                         (dex-mul-float value (dex-iget metrics "Landroid/util/DisplayMetrics;" "xdpi" "F"))
                         (dex-div-float (dex-const-float #x3F800000) (dex-const-float #x41CB3333))))
          case-9
          (java-return (dex-int-to-float 0))))))
  (:method "deriveDimension" "(IFLandroid/util/DisplayMetrics;)F" (unit value metrics) (:public :static)
    (block break-1
      (let ((%switch-2 unit))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((1) case-4) ((2) case-5) ((3) case-6) ((4) case-7)
            ((5) case-8) (:default case-9))
          case-3
          (java-return value)
          case-4
          (java-return (if (dex-if-eqz (dex-cmpl-float
                                         (dex-iget metrics "Landroid/util/DisplayMetrics;" "density" "F")
                                         (dex-int-to-float 0)))
                         (dex-int-to-float 0)
                         (dex-div-float value (dex-iget metrics "Landroid/util/DisplayMetrics;" "density" "F"))))
          case-5
          (java-return (if (dex-if-eqz (dex-cmpl-float
                                         (dex-iget metrics "Landroid/util/DisplayMetrics;" "scaledDensity" "F")
                                         (dex-int-to-float 0)))
                         (dex-int-to-float 0)
                         (dex-div-float value (dex-iget metrics "Landroid/util/DisplayMetrics;"
                                                "scaledDensity" "F"))))
          case-6
          (java-return (if (dex-if-eqz (dex-cmpl-float
                                         (dex-iget metrics "Landroid/util/DisplayMetrics;" "xdpi" "F")
                                         (dex-int-to-float 0)))
                         (dex-int-to-float 0)
                         (dex-mul-float
                           (dex-div-float value (dex-iget metrics "Landroid/util/DisplayMetrics;" "xdpi" "F"))
                           (dex-int-to-float 72))))
          case-7
          (java-return (if (dex-if-eqz (dex-cmpl-float
                                         (dex-iget metrics "Landroid/util/DisplayMetrics;" "xdpi" "F")
                                         (dex-int-to-float 0)))
                         (dex-int-to-float 0)
                         (dex-div-float value (dex-iget metrics "Landroid/util/DisplayMetrics;" "xdpi" "F"))))
          case-8
          (java-return (if (dex-if-eqz (dex-cmpl-float
                                         (dex-iget metrics "Landroid/util/DisplayMetrics;" "xdpi" "F")
                                         (dex-int-to-float 0)))
                         (dex-int-to-float 0)
                         (dex-mul-float
                           (dex-div-float value (dex-iget metrics "Landroid/util/DisplayMetrics;" "xdpi" "F"))
                           (dex-const-float #x41CB3333))))
          case-9
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (java-string "Invalid unitToConvertTo " ("I" unit))))))))
  (:method "convertPixelsToDimension" "(IFLandroid/util/DisplayMetrics;)F" (unit pixels metrics)
      (:public :static)
    (java-return (dex-invoke-static :self "deriveDimension" "(IFLandroid/util/DisplayMetrics;)F" unit pixels
                   metrics)))
  (:method "convertDimensionToPixels" "(IFLandroid/util/DisplayMetrics;)F" (unit value metrics)
      (:public :static)
    (java-return (dex-invoke-static :self "applyDimension" "(IFLandroid/util/DisplayMetrics;)F" unit value
                   metrics)))
  (:method "getDimension" "(Landroid/util/DisplayMetrics;)F" (metrics) (:public)
    (java-return (dex-invoke-static :self "complexToDimension" "(ILandroid/util/DisplayMetrics;)F"
                   (java-field "data" "I") metrics)))
  (:method "getComplexUnit" "()I" () (:public)
    (java-return (dex-and-int (dex-shr-int (java-field "data" "I") (dex-sget :self "COMPLEX_UNIT_SHIFT" "I"))
                   (dex-sget :self "COMPLEX_UNIT_MASK" "I"))))
  (:method "getFraction" "(FF)F" (base pbase) (:public)
    (java-return (dex-invoke-static :self "complexToFraction" "(IFF)F" (java-field "data" "I") base pbase)))
  (:method "coerceToString" "()Ljava/lang/CharSequence;" () (:public :final)
    (java-return (if (dex-if-eq (java-field "type" "I") (dex-sget :self "TYPE_STRING" "I"))
                   (java-field "string" "Ljava/lang/CharSequence;")
                   (dex-invoke-static :self "coerceToString" "(II)Ljava/lang/String;" (java-field "type" "I")
                     (java-field "data" "I")))))
  (:method "coerceToString" "(II)Ljava/lang/String;" (type data) (:public :static :final)
    (block break-1
      (let ((%switch-2 type))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((1) case-4) ((2) case-5) ((4) case-6) ((5) case-7)
            ((6) case-8) ((17) case-9) ((18) case-10) (:default case-11))
          case-3
          (java-return 0)
          case-4
          (java-return (java-string "@" ("I" data)))
          case-5
          (java-return (java-string "?" ("I" data)))
          case-6
          (java-return (dex-invoke-static "Lsnx/dalvik/Digits;" "toString" "(F)Ljava/lang/String;"
                         (dex-invoke-static "Ljava/lang/Float;" "intBitsToFloat" "(I)F" data)))
          case-7
          (let ((unit (dex-and-int (dex-shr-int data (dex-sget :self "COMPLEX_UNIT_SHIFT" "I"))
                        (dex-sget :self "COMPLEX_UNIT_MASK" "I"))))
            (java-return (java-string
                           ("Ljava/lang/String;" (dex-invoke-static "Lsnx/dalvik/Digits;" "toString"
                                                   "(F)Ljava/lang/String;"
                                                   (dex-invoke-static :self "complexToFloat" "(I)F" data)))
                           ("Ljava/lang/String;" (if (dex-if-lt unit (dex-array-length (dex-sget-object
                                                                                         :self
                                                                                         "DIMENSION_UNITS"
                                                                                         "[Ljava/lang/String;")))
                                                   (dex-aget-object
                                                     (dex-sget-object :self "DIMENSION_UNITS"
                                                       "[Ljava/lang/String;") unit)
                                                   (dex-const-string ""))))))
          case-8
          (let ((unit-2 (dex-and-int (dex-shr-int data (dex-sget :self "COMPLEX_UNIT_SHIFT" "I"))
                          (dex-sget :self "COMPLEX_UNIT_MASK" "I"))))
            (java-return (java-string
                           ("Ljava/lang/String;" (dex-invoke-static "Lsnx/dalvik/Digits;" "toString"
                                                   "(F)Ljava/lang/String;"
                                                   (dex-mul-float
                                                     (dex-invoke-static :self "complexToFloat" "(I)F" data)
                                                     (dex-int-to-float 100))))
                           ("Ljava/lang/String;" (if (dex-if-lt unit-2 (dex-array-length (dex-sget-object
                                                                                           :self
                                                                                           "FRACTION_UNITS"
                                                                                           "[Ljava/lang/String;")))
                                                   (dex-aget-object
                                                     (dex-sget-object :self "FRACTION_UNITS"
                                                       "[Ljava/lang/String;") unit-2)
                                                   (dex-const-string ""))))))
          case-9
          (java-return (java-string "0x" ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;"
                                                                 "toHexString" "(I)Ljava/lang/String;" data))))
          case-10
          (java-return (if (dex-if-nez data) (dex-const-string "true") (dex-const-string "false")))
          case-11
          (when (and
                  (dex-if-ge type (dex-sget :self "TYPE_FIRST_COLOR_INT" "I"))
                  (dex-if-le type (dex-sget :self "TYPE_LAST_COLOR_INT" "I")))
            (java-return (java-string "#" ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/String;"
                                                                  "format"
                                                                  "(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                                                                  (dex-const-string "%08x")
                                                                  (java-array "[Ljava/lang/Object;"
                                                                    (dex-invoke-static "Ljava/lang/Integer;"
                                                                      "valueOf" "(I)Ljava/lang/Integer;" data)))))))
          (when (and
                  (dex-if-ge type (dex-sget :self "TYPE_FIRST_INT" "I"))
                  (dex-if-le type (dex-sget :self "TYPE_LAST_INT" "I")))
            (java-return (dex-invoke-static "Ljava/lang/Integer;" "toString" "(I)Ljava/lang/String;" data)))
          (java-return 0)))))
  (:method "setTo" "(Landroid/util/TypedValue;)V" (other) (:public)
    (java-set-field "type" "I" (dex-iget other :self "type" "I"))
    (java-set-field "string" "Ljava/lang/CharSequence;"
      (dex-iget-object other :self "string" "Ljava/lang/CharSequence;"))
    (java-set-field "data" "I" (dex-iget other :self "data" "I"))
    (java-set-field "assetCookie" "I" (dex-iget other :self "assetCookie" "I"))
    (java-set-field "resourceId" "I" (dex-iget other :self "resourceId" "I"))
    (java-set-field "sourceResourceId" "I" (dex-iget other :self "sourceResourceId" "I"))
    (java-set-field "changingConfigurations" "I" (dex-iget other :self "changingConfigurations" "I"))
    (java-set-field "density" "I" (dex-iget other :self "density" "I")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "TypedValue{t=0x"
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                           "(I)Ljava/lang/String;" (java-field "type" "I"))) "/d=0x"
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                           "(I)Ljava/lang/String;" (java-field "data" "I")))
                   ("Ljava/lang/String;" (if (dex-if-eq (java-field "type" "I")
                                               (dex-sget :self "TYPE_STRING" "I"))
                                           (java-string " \""
                                             ("Ljava/lang/CharSequence;"
                                               (java-field "string" "Ljava/lang/CharSequence;")) "\"")
                                           (dex-const-string "")))
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "assetCookie" "I"))
                                           (java-string " a=" ("I" (java-field "assetCookie" "I")))
                                           (dex-const-string "")))
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "resourceId" "I"))
                                           (java-string " r=0x" ("Ljava/lang/String;" (dex-invoke-static
                                                                                        "Ljava/lang/Integer;"
                                                                                        "toHexString"
                                                                                        "(I)Ljava/lang/String;"
                                                                                        (java-field
                                                                                          "resourceId" "I"))))
                                           (dex-const-string ""))) "}")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "RADIX_MULTS" "[F"
      (java-array "[F" (dex-mul-float (dex-const-float #x3F800000) (dex-sget :self "MANTISSA_MULT" "F"))
        (dex-mul-float (dex-div-float (dex-const-float #x3F800000) (dex-int-to-float (dex-shl-int 1 7)))
          (dex-sget :self "MANTISSA_MULT" "F"))
        (dex-mul-float (dex-div-float (dex-const-float #x3F800000) (dex-int-to-float (dex-shl-int 1 15)))
          (dex-sget :self "MANTISSA_MULT" "F"))
        (dex-mul-float (dex-div-float (dex-const-float #x3F800000) (dex-int-to-float (dex-shl-int 1 23)))
          (dex-sget :self "MANTISSA_MULT" "F"))))
    (dex-sput-object :self "DIMENSION_UNITS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "px") (dex-const-string "dip")
        (dex-const-string "sp") (dex-const-string "pt") (dex-const-string "in") (dex-const-string "mm")))
    (dex-sput-object :self "FRACTION_UNITS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "%") (dex-const-string "%p")))))
(java-class "Landroid/util/Xml;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/util/Xml.java")
  (:field "FEATURE_RELAXED" "Ljava/lang/String;" (:public :static))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "asAttributeSet" "(Lorg/xmlpull/v1/XmlPullParser;)Landroid/util/AttributeSet;" (parser)
      (:public :static)
    :form
    (let ((a 0))
      (block method
        (when (java-instance a "Landroid/util/AttributeSet;" parser) (java-return a))
        (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                     (dex-const-string "snx: Xml.asAttributeSet of a text XML parser"))))))
  (:method "newPullParser" "()Lorg/xmlpull/v1/XmlPullParser;" () (:public :static)
    (java-return (java-new "Landroid/util/Xml$TextParser;" "()V")))
  (:method "newSerializer" "()Lorg/xmlpull/v1/XmlSerializer;" () (:public :static)
    (java-return (java-new "Landroid/util/Xml$TextSerializer;" "()V")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "FEATURE_RELAXED" "Ljava/lang/String;"
      (dex-const-string "http://xmlpull.org/v1/doc/features.html#relaxed"))))
(java-class "Landroid/util/Xml$TextParser;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/xmlpull/v1/XmlPullParser;")
    :access (:private :static :final) :source "android/util/Xml.java" :outer "Landroid/util/Xml;")
  (:field "reader" "Ljavax/xml/stream/XMLStreamReader;" (:private))
  (:field "encoding" "Ljava/lang/String;" (:private))
  (:field "text" "Ljava/lang/String;" (:private))
  (:field "event" "I" (:private))
  (:field "depth" "I" (:private))
  (:field "namespaces" "Z" (:private))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "event" "I" (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_DOCUMENT" "I"))
    (java-set-field "namespaces" "Z" 1))
  (:method "setFeature" "(Ljava/lang/String;Z)V" (name state) (:public)
    (if (dex-if-nez (dex-invoke-virtual
                      (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "FEATURE_PROCESS_NAMESPACES"
                        "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" name))
      (progn
        (when (or
                (dex-if-ne (java-field "event" "I")
                  (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_DOCUMENT" "I"))
                (dex-if-nez (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")))
          (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                       (dex-const-string "namespace processing feature can only be changed before parsing"))))
        (java-set-field "namespaces" "Z" state))
      (when (and
              (dex-if-nez (dex-invoke-virtual
                            (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "FEATURE_VALIDATION"
                              "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" name))
              (dex-if-nez state))
        (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                     (java-string "unsupported feature: " ("Ljava/lang/String;" name)))))))
  (:method "getFeature" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual
                                   (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;"
                                     "FEATURE_PROCESS_NAMESPACES" "Ljava/lang/String;") "Ljava/lang/String;"
                                   "equals" "(Ljava/lang/Object;)Z" name))
                   (java-field "namespaces" "Z")
                   (dex-invoke-virtual
                     (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "FEATURE_PROCESS_DOCDECL"
                       "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" name))))
  (:method "setProperty" "(Ljava/lang/String;Ljava/lang/Object;)V" (name value) (:public)
    (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                 (java-string "unsupported property: " ("Ljava/lang/String;" name)))))
  (:method "getProperty" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public) (java-return 0))
  (:method "factory" "()Ljavax/xml/stream/XMLInputFactory;" () (:private)
    (let ((f (dex-invoke-static "Ljavax/xml/stream/XMLInputFactory;" "newFactory"
               "()Ljavax/xml/stream/XMLInputFactory;")))
      (dex-invoke-virtual f "Ljavax/xml/stream/XMLInputFactory;" "setProperty"
        "(Ljava/lang/String;Ljava/lang/Object;)V"
        (dex-sget-object "Ljavax/xml/stream/XMLInputFactory;" "IS_NAMESPACE_AWARE" "Ljava/lang/String;")
        (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;"
          (java-field "namespaces" "Z")))
      (dex-invoke-virtual f "Ljavax/xml/stream/XMLInputFactory;" "setProperty"
        "(Ljava/lang/String;Ljava/lang/Object;)V"
        (dex-sget-object "Ljavax/xml/stream/XMLInputFactory;" "IS_COALESCING" "Ljava/lang/String;")
        (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 1))
      (dex-invoke-virtual f "Ljavax/xml/stream/XMLInputFactory;" "setProperty"
        "(Ljava/lang/String;Ljava/lang/Object;)V"
        (dex-sget-object "Ljavax/xml/stream/XMLInputFactory;" "IS_SUPPORTING_EXTERNAL_ENTITIES"
          "Ljava/lang/String;") (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 0))
      (dex-invoke-virtual f "Ljavax/xml/stream/XMLInputFactory;" "setProperty"
        "(Ljava/lang/String;Ljava/lang/Object;)V"
        (dex-sget-object "Ljavax/xml/stream/XMLInputFactory;" "IS_REPLACING_ENTITY_REFERENCES"
          "Ljava/lang/String;") (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 1))
      (java-return f)))
  (:method "reset" "()V" () (:private)
    (java-set-field "event" "I" (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_DOCUMENT" "I"))
    (java-set-field "depth" "I" 0)
    (java-set-field "text" "Ljava/lang/String;" 0))
  (:method "setInput" "(Ljava/io/Reader;)V" (in) (:public)
    (dex-invoke-direct this :self "reset" "()V")
    (dex-try
      (progn
        (java-set-field "reader" "Ljavax/xml/stream/XMLStreamReader;"
          (if (dex-if-nez in)
            (dex-invoke-virtual
              (dex-invoke-direct this :self "factory" "()Ljavax/xml/stream/XMLInputFactory;")
              "Ljavax/xml/stream/XMLInputFactory;" "createXMLStreamReader"
              "(Ljava/io/Reader;)Ljavax/xml/stream/XMLStreamReader;" in)
            0))
        (java-set-field "encoding" "Ljava/lang/String;" 0))
      (:catch ("Ljavax/xml/stream/XMLStreamException;") e
        (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;"
                     "(Ljava/lang/String;Lorg/xmlpull/v1/XmlPullParser;Ljava/lang/Throwable;)V"
                     (dex-invoke-virtual e "Ljavax/xml/stream/XMLStreamException;" "getMessage"
                       "()Ljava/lang/String;") this e)))))
  (:method "setInput" "(Ljava/io/InputStream;Ljava/lang/String;)V" (in input-encoding) (:public)
    (when (dex-if-eqz in)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "input stream can not be null"))))
    (dex-invoke-direct this :self "reset" "()V")
    (dex-try
      (progn
        (java-set-field "reader" "Ljavax/xml/stream/XMLStreamReader;"
          (if (dex-if-nez input-encoding)
            (dex-invoke-virtual
              (dex-invoke-direct this :self "factory" "()Ljavax/xml/stream/XMLInputFactory;")
              "Ljavax/xml/stream/XMLInputFactory;" "createXMLStreamReader"
              "(Ljava/io/InputStream;Ljava/lang/String;)Ljavax/xml/stream/XMLStreamReader;" in input-encoding)
            (dex-invoke-virtual
              (dex-invoke-direct this :self "factory" "()Ljavax/xml/stream/XMLInputFactory;")
              "Ljavax/xml/stream/XMLInputFactory;" "createXMLStreamReader"
              "(Ljava/io/InputStream;)Ljavax/xml/stream/XMLStreamReader;" in)))
        (java-set-field "encoding" "Ljava/lang/String;"
          (if (dex-if-nez input-encoding)
            input-encoding
            (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
              "Ljavax/xml/stream/XMLStreamReader;" "getEncoding" "()Ljava/lang/String;"))))
      (:catch ("Ljavax/xml/stream/XMLStreamException;") e
        (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;"
                     "(Ljava/lang/String;Lorg/xmlpull/v1/XmlPullParser;Ljava/lang/Throwable;)V"
                     (dex-invoke-virtual e "Ljavax/xml/stream/XMLStreamException;" "getMessage"
                       "()Ljava/lang/String;") this e)))))
  (:method "getInputEncoding" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "encoding" "Ljava/lang/String;")))
  (:method "defineEntityReplacementText" "(Ljava/lang/String;Ljava/lang/String;)V"
      (entity-name replacement-text) (:public))
  (:method "onTag" "()Z" () (:private)
    (java-return (b2i (or
                        (dex-if-eq (java-field "event" "I")
                          (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                        (dex-if-eq (java-field "event" "I")
                          (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))))))
  (:method "getNamespaceCount" "(I)I" (d) (:public)
    (java-return (if (and
                       (dex-if-eq (java-field "event" "I")
                         (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                       (dex-if-eq d (java-field "depth" "I")))
                   (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                     "Ljavax/xml/stream/XMLStreamReader;" "getNamespaceCount" "()I")
                   0)))
  (:method "getNamespacePrefix" "(I)Ljava/lang/String;" (pos) (:public)
    (java-return (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                   "Ljavax/xml/stream/XMLStreamReader;" "getNamespacePrefix" "(I)Ljava/lang/String;" pos)))
  (:method "getNamespaceUri" "(I)Ljava/lang/String;" (pos) (:public)
    (java-return (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                   "Ljavax/xml/stream/XMLStreamReader;" "getNamespaceURI" "(I)Ljava/lang/String;" pos)))
  (:method "getNamespace" "(Ljava/lang/String;)Ljava/lang/String;" (prefix) (:public)
    (java-return (if (dex-if-nez (dex-invoke-direct this :self "onTag" "()Z"))
                   (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                     "Ljavax/xml/stream/XMLStreamReader;" "getNamespaceURI"
                     "(Ljava/lang/String;)Ljava/lang/String;" prefix)
                   0)))
  (:method "getDepth" "()I" () (:public) (java-return (java-field "depth" "I")))
  (:method "getLineNumber" "()I" () (:public)
    (java-return (if (dex-if-nez (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;"))
                   (dex-invoke-interface
                     (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                       "Ljavax/xml/stream/XMLStreamReader;" "getLocation" "()Ljavax/xml/stream/Location;")
                     "Ljavax/xml/stream/Location;" "getLineNumber" "()I")
                   -1)))
  (:method "getColumnNumber" "()I" () (:public)
    (java-return (if (dex-if-nez (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;"))
                   (dex-invoke-interface
                     (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                       "Ljavax/xml/stream/XMLStreamReader;" "getLocation" "()Ljavax/xml/stream/Location;")
                     "Ljavax/xml/stream/Location;" "getColumnNumber" "()I")
                   -1)))
  (:method "getPositionDescription" "()Ljava/lang/String;" () (:public)
    (java-return (java-string
                   ("Ljava/lang/String;" (dex-aget-object
                                           (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "TYPES"
                                             "[Ljava/lang/String;") (java-field "event" "I")))
                   ("Ljava/lang/String;" (if (dex-if-nez (dex-invoke-direct this :self "onTag" "()Z"))
                                           (java-string " <"
                                             ("Ljava/lang/String;" (dex-invoke-virtual this :self "getName"
                                                                     "()Ljava/lang/String;")) ">")
                                           (dex-const-string ""))) " @"
                   ("I" (dex-invoke-virtual this :self "getLineNumber" "()I")) ":"
                   ("I" (dex-invoke-virtual this :self "getColumnNumber" "()I")))))
  (:method "isWhitespace" "()Z" () (:public)
    (when (and
            (and
              (dex-if-ne (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "TEXT" "I"))
              (dex-if-ne (java-field "event" "I")
                (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "IGNORABLE_WHITESPACE" "I")))
            (dex-if-ne (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "CDSECT" "I")))
      (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                   (dex-const-string "no content available to check for whitespaces"))))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "text" "Ljava/lang/String;")
                                 "Ljava/lang/String;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (let ((c (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "charAt"
                   "(I)C" i)))
          (when (and (and (and (dex-if-ne c 32) (dex-if-ne c 9)) (dex-if-ne c 10)) (dex-if-ne c 13))
            (java-return 0)))))
    (java-return 1))
  (:method "getText" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-eq (java-field "event" "I")
                       (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "TEXT" "I"))
                   (java-field "text" "Ljava/lang/String;")
                   0)))
  (:method "getTextCharacters" "([I)[C" (holder) (:public)
    (when (dex-if-ne (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "TEXT" "I"))
      (progn
        (let* ((%array-1 holder) (%index-2 0)) (dex-aput %array-1 %index-2 -1))
        (let* ((%array-3 holder) (%index-4 1)) (dex-aput %array-3 %index-4 -1))
        (java-return 0)))
    (let* ((%array-5 holder) (%index-6 0)) (dex-aput %array-5 %index-6 0))
    (let* ((%array-7 holder) (%index-8 1))
      (dex-aput %array-7 %index-8
        (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;" "length" "()I")))
    (java-return (dex-invoke-virtual (java-field "text" "Ljava/lang/String;") "Ljava/lang/String;"
                   "toCharArray" "()[C")))
  (:method "getNamespace" "()Ljava/lang/String;" () (:public)
    (when (not (dex-if-nez (dex-invoke-direct this :self "onTag" "()Z"))) (java-return 0))
    (let ((ns (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                "Ljavax/xml/stream/XMLStreamReader;" "getNamespaceURI" "()Ljava/lang/String;")))
      (java-return (if (dex-if-nez ns)
                     ns
                     (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "NO_NAMESPACE" "Ljava/lang/String;")))))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (when (not (dex-if-nez (dex-invoke-direct this :self "onTag" "()Z"))) (java-return 0))
    (when (dex-if-nez (java-field "namespaces" "Z"))
      (java-return (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                     "Ljavax/xml/stream/XMLStreamReader;" "getLocalName" "()Ljava/lang/String;")))
    (let ((prefix (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                    "Ljavax/xml/stream/XMLStreamReader;" "getPrefix" "()Ljava/lang/String;")))
      (java-return (if (and
                         (dex-if-nez prefix)
                         (not (dex-if-nez (dex-invoke-virtual prefix "Ljava/lang/String;" "isEmpty" "()Z"))))
                     (java-string ("Ljava/lang/String;" prefix) ":"
                       ("Ljava/lang/String;" (dex-invoke-interface
                                               (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                                               "Ljavax/xml/stream/XMLStreamReader;" "getLocalName"
                                               "()Ljava/lang/String;")))
                     (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                       "Ljavax/xml/stream/XMLStreamReader;" "getLocalName" "()Ljava/lang/String;")))))
  (:method "getPrefix" "()Ljava/lang/String;" () (:public)
    (when (not (dex-if-nez (dex-invoke-direct this :self "onTag" "()Z"))) (java-return 0))
    (let ((p (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
               "Ljavax/xml/stream/XMLStreamReader;" "getPrefix" "()Ljava/lang/String;")))
      (java-return (if (and
                         (dex-if-nez p)
                         (not (dex-if-nez (dex-invoke-virtual p "Ljava/lang/String;" "isEmpty" "()Z"))))
                     p
                     0))))
  (:method "isEmptyElementTag" "()Z" () (:public)
    (when (dex-if-ne (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
      (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                   (dex-const-string "parser must be on START_TAG to check for empty element"))))
    (java-return 0))
  (:method "getAttributeCount" "()I" () (:public)
    (java-return (if (dex-if-eq (java-field "event" "I")
                       (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                   (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                     "Ljavax/xml/stream/XMLStreamReader;" "getAttributeCount" "()I")
                   -1)))
  (:method "getAttributeNamespace" "(I)Ljava/lang/String;" (index) (:public)
    (let ((ns (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                "Ljavax/xml/stream/XMLStreamReader;" "getAttributeNamespace" "(I)Ljava/lang/String;" index)))
      (java-return (if (dex-if-nez ns)
                     ns
                     (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "NO_NAMESPACE" "Ljava/lang/String;")))))
  (:method "getAttributeName" "(I)Ljava/lang/String;" (index) (:public)
    (java-return (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                   "Ljavax/xml/stream/XMLStreamReader;" "getAttributeLocalName" "(I)Ljava/lang/String;" index)))
  (:method "getAttributePrefix" "(I)Ljava/lang/String;" (index) (:public)
    (let ((p (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
               "Ljavax/xml/stream/XMLStreamReader;" "getAttributePrefix" "(I)Ljava/lang/String;" index)))
      (java-return (if (and
                         (dex-if-nez p)
                         (not (dex-if-nez (dex-invoke-virtual p "Ljava/lang/String;" "isEmpty" "()Z"))))
                     p
                     0))))
  (:method "getAttributeType" "(I)Ljava/lang/String;" (index) (:public)
    (java-return (dex-const-string "CDATA")))
  (:method "isAttributeDefault" "(I)Z" (index) (:public) (java-return 0))
  (:method "getAttributeValue" "(I)Ljava/lang/String;" (index) (:public)
    (java-return (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                   "Ljavax/xml/stream/XMLStreamReader;" "getAttributeValue" "(I)Ljava/lang/String;" index)))
  (:method "getAttributeValue" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (namespace name)
      (:public)
    (when (dex-if-ne (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
      (dex-throw (java-new "Ljava/lang/IndexOutOfBoundsException;" "(Ljava/lang/String;)V"
                   (dex-const-string "only START_TAG can have attributes"))))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-interface
                                 (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                                 "Ljavax/xml/stream/XMLStreamReader;" "getAttributeCount" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (not (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                 (dex-invoke-interface
                                   (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                                   "Ljavax/xml/stream/XMLStreamReader;" "getAttributeLocalName"
                                   "(I)Ljava/lang/String;" i))))
          (return-from continue))
        (when (or
                (dex-if-eqz namespace)
                (dex-if-nez (dex-invoke-virtual namespace "Ljava/lang/String;" "equals"
                              "(Ljava/lang/Object;)Z"
                              (dex-invoke-virtual this :self "getAttributeNamespace" "(I)Ljava/lang/String;" i))))
          (java-return (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                         "Ljavax/xml/stream/XMLStreamReader;" "getAttributeValue" "(I)Ljava/lang/String;" i)))))
    (java-return 0))
  (:method "getEventType" "()I" () (:public) (java-return (java-field "event" "I")))
  (:method "next" "()I" () (:public)
    (when (dex-if-eqz (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;"))
      (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                   (dex-const-string "setInput() must be called first."))))
    (when (dex-if-eq (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))
      (java-set-field "depth" "I" (dex-sub-int (java-field "depth" "I") 1)))
    (java-set-field "text" "Ljava/lang/String;" 0)
    (dex-try
      (java-loop (t)
        (when (not (dex-if-nez (dex-invoke-interface
                                 (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                                 "Ljavax/xml/stream/XMLStreamReader;" "hasNext" "()Z")))
          (java-return (let ((%value-4 (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I")))
                         (java-set-field "event" "I" %value-4)
                         %value-4)))
        (block break-5
          (let ((%switch-6 (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                             "Ljavax/xml/stream/XMLStreamReader;" "next" "()I")))
            (tagbody
              (dex-sparse-switch %switch-6 ((1) case-7) ((2) case-10) ((4 12 6) case-12) ((8) case-14)
                (:default case-16))
              case-7
              (java-set-field "depth" "I" (dex-add-int (java-field "depth" "I") 1))
              (java-return (let ((%value-9 (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I")))
                             (java-set-field "event" "I" %value-9)
                             %value-9))
              (return-from break-5)
              case-10
              (java-return (let ((%value-11 (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I")))
                             (java-set-field "event" "I" %value-11)
                             %value-11))
              (return-from break-5)
              case-12
              (java-set-field "text" "Ljava/lang/String;"
                (dex-invoke-interface (java-field "reader" "Ljavax/xml/stream/XMLStreamReader;")
                  "Ljavax/xml/stream/XMLStreamReader;" "getText" "()Ljava/lang/String;"))
              (java-return (let ((%value-13 (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "TEXT" "I")))
                             (java-set-field "event" "I" %value-13)
                             %value-13))
              (return-from break-5)
              case-14
              (java-return (let ((%value-15 (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I")))
                             (java-set-field "event" "I" %value-15)
                             %value-15))
              (return-from break-5)
              case-16
              (return-from break-5)))))
      (:catch ("Ljavax/xml/stream/XMLStreamException;") e
        (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;"
                     "(Ljava/lang/String;Lorg/xmlpull/v1/XmlPullParser;Ljava/lang/Throwable;)V"
                     (dex-invoke-virtual e "Ljavax/xml/stream/XMLStreamException;" "getMessage"
                       "()Ljava/lang/String;") this e)))))
  (:method "nextToken" "()I" () (:public) (java-return (dex-invoke-virtual this :self "next" "()I")))
  (:method "require" "(ILjava/lang/String;Ljava/lang/String;)V" (type namespace name) (:public)
    (when (or
            (or
              (dex-if-ne type (java-field "event" "I"))
              (and
                (dex-if-nez namespace)
                (not (dex-if-nez (dex-invoke-virtual namespace "Ljava/lang/String;" "equals"
                                   "(Ljava/lang/Object;)Z"
                                   (dex-invoke-virtual this :self "getNamespace" "()Ljava/lang/String;"))))))
            (and
              (dex-if-nez name)
              (not (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                 (dex-invoke-virtual this :self "getName" "()Ljava/lang/String;"))))))
      (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;" "(Ljava/lang/String;)V"
                   (java-string "expected "
                     ("Ljava/lang/String;" (dex-aget-object
                                             (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "TYPES"
                                               "[Ljava/lang/String;") type)) " "
                     ("Ljava/lang/String;" (dex-invoke-virtual this :self "getPositionDescription"
                                             "()Ljava/lang/String;")))))))
  (:method "nextText" "()Ljava/lang/String;" () (:public)
    (when (dex-if-ne (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
      (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;"
                   "(Ljava/lang/String;Lorg/xmlpull/v1/XmlPullParser;Ljava/lang/Throwable;)V"
                   (dex-const-string "parser must be on START_TAG to read next text") this 0)))
    (let ((e (dex-invoke-virtual this :self "next" "()I")))
      (when (dex-if-eq e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "TEXT" "I"))
        (let ((result (java-field "text" "Ljava/lang/String;")))
          (when (dex-if-ne (dex-invoke-virtual this :self "next" "()I")
                  (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))
            (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;"
                         "(Ljava/lang/String;Lorg/xmlpull/v1/XmlPullParser;Ljava/lang/Throwable;)V"
                         (java-string "TEXT must be immediately followed by END_TAG and not "
                           ("Ljava/lang/String;" (dex-aget-object
                                                   (dex-sget-object "Lorg/xmlpull/v1/XmlPullParser;" "TYPES"
                                                     "[Ljava/lang/String;") (java-field "event" "I")))) this 0)))
          (java-return result)))
      (when (dex-if-eq e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))
        (java-return (dex-const-string "")))
      (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;"
                   "(Ljava/lang/String;Lorg/xmlpull/v1/XmlPullParser;Ljava/lang/Throwable;)V"
                   (dex-const-string "parser must be on START_TAG or TEXT to read text") this 0))))
  (:method "nextTag" "()I" () (:public)
    (dex-invoke-virtual this :self "next" "()I")
    (when (and
            (dex-if-eq (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "TEXT" "I"))
            (dex-if-nez (dex-invoke-virtual this :self "isWhitespace" "()Z")))
      (dex-invoke-virtual this :self "next" "()I"))
    (when (and
            (dex-if-ne (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
            (dex-if-ne (java-field "event" "I") (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I")))
      (dex-throw (java-new "Lorg/xmlpull/v1/XmlPullParserException;"
                   "(Ljava/lang/String;Lorg/xmlpull/v1/XmlPullParser;Ljava/lang/Throwable;)V"
                   (dex-const-string "expected start or end tag") this 0)))
    (java-return (java-field "event" "I"))))
(java-class "Landroid/util/Xml$TextSerializer;"
  (:super "Ljava/lang/Object;" :interfaces ("Lorg/xmlpull/v1/XmlSerializer;")
    :access (:private :static :final) :source "android/util/Xml.java" :outer "Landroid/util/Xml;")
  (:field "INDENT" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "http://xmlpull.org/v1/doc/features.html#indent-output"))
  (:field "out" "Ljava/io/Writer;" (:private))
  (:field "indent" "Z" (:private))
  (:field "open" "Z" (:private))
  (:field "afterText" "Z" (:private))
  (:field "started" "Z" (:private))
  (:field "depth" "I" (:private))
  (:field "generated" "I" (:private))
  (:field "elements" "Ljava/util/ArrayList;" (:private :final))
  (:field "bindings" "Ljava/util/ArrayList;" (:private :final))
  (:field "pending" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "elements" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "bindings" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "pending" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "setFeature" "(Ljava/lang/String;Z)V" (name state) (:public)
    (when (not (dex-if-nez (dex-invoke-virtual (dex-sget-object :self "INDENT" "Ljava/lang/String;")
                             "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" name)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "unsupported feature: " ("Ljava/lang/String;" name)))))
    (java-set-field "indent" "Z" state))
  (:method "getFeature" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (b2i (and
                        (dex-if-nez (dex-invoke-virtual (dex-sget-object :self "INDENT" "Ljava/lang/String;")
                                      "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" name))
                        (dex-if-nez (java-field "indent" "Z"))))))
  (:method "setProperty" "(Ljava/lang/String;Ljava/lang/Object;)V" (name value) (:public)
    (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                 (java-string "unsupported property: " ("Ljava/lang/String;" name)))))
  (:method "getProperty" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public) (java-return 0))
  (:method "setOutput" "(Ljava/io/OutputStream;Ljava/lang/String;)V" (os encoding) (:public)
    (when (dex-if-eqz os)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "output stream can not be null"))))
    (dex-invoke-virtual this :self "setOutput" "(Ljava/io/Writer;)V"
      (java-new "Ljava/io/BufferedWriter;" "(Ljava/io/Writer;)V"
        (java-new "Ljava/io/OutputStreamWriter;" "(Ljava/io/OutputStream;Ljava/nio/charset/Charset;)V" os
          (dex-invoke-static "Ljava/nio/charset/Charset;" "forName"
            "(Ljava/lang/String;)Ljava/nio/charset/Charset;"
            (if (dex-if-nez encoding) encoding (dex-const-string "UTF-8")))))))
  (:method "setOutput" "(Ljava/io/Writer;)V" (writer) (:public)
    (java-set-field "out" "Ljava/io/Writer;" writer)
    (java-set-field "depth" "I" 0)
    (java-set-field "open" "Z"
      (let ((%value-2 (let ((%value-1 0)) (java-set-field "started" "Z" %value-1) %value-1)))
        (java-set-field "afterText" "Z" %value-2)
        %value-2))
    (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V")
    (dex-invoke-virtual (java-field "bindings" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V")
    (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V"))
  (:method "startDocument" "(Ljava/lang/String;Ljava/lang/Boolean;)V" (encoding standalone) (:public)
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V"
      (java-string "<?xml version='1.0' encoding='"
        ("Ljava/lang/String;" (if (dex-if-nez encoding) encoding (dex-const-string "UTF-8"))) "'"
        ("Ljava/lang/String;" (if (dex-if-nez standalone)
                                (java-string " standalone='"
                                  ("Ljava/lang/String;" (if (dex-if-nez standalone)
                                                          (dex-const-string "yes")
                                                          (dex-const-string "no"))) "'")
                                (dex-const-string ""))) " ?>"))
    (java-set-field "started" "Z" 1))
  (:method "endDocument" "()V" () (:public)
    (java-loop ((not (dex-if-nez (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;")
                                   "Ljava/util/ArrayList;" "isEmpty" "()Z"))))
      (let ((e (dex-check-cast "[Ljava/lang/String;"
                 (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "get" "(I)Ljava/lang/Object;"
                   (dex-sub-int
                     (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;")
                       "Ljava/util/ArrayList;" "size" "()I") 1)))))
        (dex-invoke-virtual this :self "endTag"
          "(Ljava/lang/String;Ljava/lang/String;)Lorg/xmlpull/v1/XmlSerializer;" (dex-aget-object e 0)
          (dex-aget-object e 1))))
    (dex-invoke-virtual this :self "flush" "()V"))
  (:method "setPrefix" "(Ljava/lang/String;Ljava/lang/String;)V" (prefix namespace) (:public)
    (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (java-array "[Ljava/lang/String;" (if (dex-if-nez prefix) prefix (dex-const-string "")) namespace)))
  (:method "find" "(Ljava/lang/String;)Ljava/lang/String;" (namespace) (:private)
    (let* ((i (dex-sub-int
                (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "size" "()I") 1)))
      (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
        (when (dex-if-nez (dex-invoke-virtual
                            (dex-aget-object
                              (dex-check-cast "[Ljava/lang/String;"
                                (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;")
                                  "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)) 1)
                            "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" namespace))
          (java-return (dex-aget-object
                         (dex-check-cast "[Ljava/lang/String;"
                           (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)) 0)))))
    (let* ((i-2 (dex-sub-int
                  (dex-invoke-virtual (java-field "bindings" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "size" "()I") 1)))
      (java-loop ((dex-if-gez i-2) (setq i-2 (dex-sub-int i-2 1)))
        (when (dex-if-nez (dex-invoke-virtual
                            (dex-aget-object
                              (dex-check-cast "[Ljava/lang/String;"
                                (dex-invoke-virtual (java-field "bindings" "Ljava/util/ArrayList;")
                                  "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i-2)) 1)
                            "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" namespace))
          (java-return (dex-aget-object
                         (dex-check-cast "[Ljava/lang/String;"
                           (dex-invoke-virtual (java-field "bindings" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i-2)) 0)))))
    (java-return 0))
  (:method "getPrefix" "(Ljava/lang/String;Z)Ljava/lang/String;" (namespace generate-prefix) (:public)
    (let ((p (dex-invoke-direct this :self "find" "(Ljava/lang/String;)Ljava/lang/String;" namespace)))
      (when (or (dex-if-nez p) (not (dex-if-nez generate-prefix))) (java-return p))
      (setq p (java-string "n" ("I" (let* ((%old-1 (java-field "generated" "I"))
                                           (%new-2 (dex-add-int %old-1 1)))
                                      (java-set-field "generated" "I" %new-2)
                                      %old-1))))
      (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" (java-array "[Ljava/lang/String;" p namespace))
      (java-return p)))
  (:method "getDepth" "()I" () (:public) (java-return (java-field "depth" "I")))
  (:method "getNamespace" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;")
                                   "Ljava/util/ArrayList;" "isEmpty" "()Z"))
                   0
                   (dex-aget-object
                     (dex-check-cast "[Ljava/lang/String;"
                       (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;"
                         (dex-sub-int
                           (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "size" "()I") 1))) 0))))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;")
                                   "Ljava/util/ArrayList;" "isEmpty" "()Z"))
                   0
                   (dex-aget-object
                     (dex-check-cast "[Ljava/lang/String;"
                       (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;"
                         (dex-sub-int
                           (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "size" "()I") 1))) 1))))
  (:method "qualify" "(Ljava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;" (namespace name attribute)
      (:private)
    (when (or
            (dex-if-eqz namespace)
            (dex-if-nez (dex-invoke-virtual namespace "Ljava/lang/String;" "isEmpty" "()Z")))
      (java-return name))
    (let ((p (dex-invoke-virtual this :self "getPrefix" "(Ljava/lang/String;Z)Ljava/lang/String;" namespace 1)))
      (when (and
              (dex-if-nez attribute)
              (dex-if-nez (dex-invoke-virtual p "Ljava/lang/String;" "isEmpty" "()Z")))
        (progn
          (setq p (java-string "n" ("I" (let* ((%old-1 (java-field "generated" "I"))
                                               (%new-2 (dex-add-int %old-1 1)))
                                          (java-set-field "generated" "I" %new-2)
                                          %old-1))))
          (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
            "(Ljava/lang/Object;)Z" (java-array "[Ljava/lang/String;" p namespace))))
      (java-return (if (dex-if-nez (dex-invoke-virtual p "Ljava/lang/String;" "isEmpty" "()Z"))
                     name
                     (java-string ("Ljava/lang/String;" p) ":" ("Ljava/lang/String;" name))))))
  (:method "writeBindings" "()V" () (:private)
    (java-for-each (b "Ljava/util/ArrayList;" (java-field "pending" "Ljava/util/ArrayList;")
                     :as "[Ljava/lang/String;" :by dex-invoke-virtual)
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
        "(Ljava/lang/String;)V"
        (java-string " xmlns"
          ("Ljava/lang/String;" (if (dex-if-nez (dex-invoke-virtual (dex-aget-object b 0) "Ljava/lang/String;"
                                                  "isEmpty" "()Z"))
                                  (dex-const-string "")
                                  (java-string ":" ("Ljava/lang/String;" (dex-aget-object b 0))))) "=\""))
      (dex-invoke-direct this :self "escape" "(Ljava/lang/String;Z)V" (dex-aget-object b 1) 1)
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 34)
      (dex-invoke-virtual (java-field "bindings" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z"
        (java-array "[Ljava/lang/String;" (dex-aget-object b 0) (dex-aget-object b 1)
          (dex-invoke-static "Ljava/lang/Integer;" "toString" "(I)Ljava/lang/String;" (java-field "depth" "I")))))
    (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V"))
  (:method "closeStart" "()V" () (:private)
    (when (dex-if-nez (java-field "open" "Z"))
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 62))
    (java-set-field "open" "Z" 0))
  (:method "newline" "()V" () (:private)
    (when (or
            (or (not (dex-if-nez (java-field "indent" "Z"))) (dex-if-nez (java-field "afterText" "Z")))
            (and (not (dex-if-nez (java-field "started" "Z"))) (dex-if-eqz (java-field "depth" "I"))))
      (java-return))
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 10)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (java-field "depth" "I")) (setq i (dex-add-int i 1)))
        (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
          "(Ljava/lang/String;)V" (dex-const-string "  ")))))
  (:method "startTag" "(Ljava/lang/String;Ljava/lang/String;)Lorg/xmlpull/v1/XmlSerializer;" (namespace name)
      (:public)
    (dex-invoke-direct this :self "closeStart" "()V")
    (dex-invoke-direct this :self "newline" "()V")
    (java-set-field "started" "Z" 1)
    (let ((q (dex-invoke-direct this :self "qualify"
               "(Ljava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;" namespace name 0)))
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 60)
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
        "(Ljava/lang/String;)V" q)
      (java-set-field "depth" "I" (dex-add-int (java-field "depth" "I") 1))
      (dex-invoke-direct this :self "writeBindings" "()V")
      (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" (java-array "[Ljava/lang/String;" namespace name q))
      (java-set-field "open" "Z" 1)
      (java-set-field "afterText" "Z" 0)
      (java-return this)))
  (:method "attribute"
      "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/xmlpull/v1/XmlSerializer;"
      (namespace name value) (:public)
    (when (not (dex-if-nez (java-field "open" "Z")))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "illegal position for attribute"))))
    (let ((q (dex-invoke-direct this :self "qualify"
               "(Ljava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;" namespace name 1)))
      (dex-invoke-direct this :self "writeBindings" "()V")
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 32)
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
        "(Ljava/lang/String;)V" q)
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
        "(Ljava/lang/String;)V" (dex-const-string "=\""))
      (dex-invoke-direct this :self "escape" "(Ljava/lang/String;Z)V" value 1)
      (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 34)
      (java-return this)))
  (:method "endTag" "(Ljava/lang/String;Ljava/lang/String;)Lorg/xmlpull/v1/XmlSerializer;" (namespace name)
      (:public)
    (when (dex-if-nez (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;")
                        "Ljava/util/ArrayList;" "isEmpty" "()Z"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "</" ("Ljava/lang/String;" name) "> does not close any element"))))
    (let ((e (dex-check-cast "[Ljava/lang/String;"
               (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                 "remove" "(I)Ljava/lang/Object;"
                 (dex-sub-int
                   (dex-invoke-virtual (java-field "elements" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                     "size" "()I") 1)))))
      (java-set-field "depth" "I" (dex-sub-int (java-field "depth" "I") 1))
      (if (dex-if-nez (java-field "open" "Z"))
        (progn
          (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
            "(Ljava/lang/String;)V" (dex-const-string " />"))
          (java-set-field "open" "Z" 0))
        (progn
          (dex-invoke-direct this :self "newline" "()V")
          (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
            "(Ljava/lang/String;)V" (dex-const-string "</"))
          (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
            "(Ljava/lang/String;)V" (dex-aget-object e 2))
          (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" 62)))
      (let ((d (java-field "depth" "I")))
        (dex-invoke-virtual (java-field "bindings" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "removeIf"
          "(Ljava/util/function/Predicate;)Z"
          (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
            (:invoke-static :self "lambda$endTag$0" "(I[Ljava/lang/String;)Z") d))
        (java-set-field "afterText" "Z" 0)
        (java-return this))))
  (:method "text" "(Ljava/lang/String;)Lorg/xmlpull/v1/XmlSerializer;" (text) (:public)
    (dex-invoke-direct this :self "closeStart" "()V")
    (dex-invoke-direct this :self "escape" "(Ljava/lang/String;Z)V" text 0)
    (java-set-field "afterText" "Z" 1)
    (java-return this))
  (:method "text" "([CII)Lorg/xmlpull/v1/XmlSerializer;" (buf start len) (:public)
    (java-return (dex-invoke-virtual this :self "text" "(Ljava/lang/String;)Lorg/xmlpull/v1/XmlSerializer;"
                   (java-new "Ljava/lang/String;" "([CII)V" buf start len))))
  (:method "cdsect" "(Ljava/lang/String;)V" (text) (:public)
    (dex-invoke-direct this :self "closeStart" "()V")
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" (java-string "<![CDATA[" ("Ljava/lang/String;" text) "]]>"))
    (java-set-field "afterText" "Z" 1))
  (:method "entityRef" "(Ljava/lang/String;)V" (text) (:public)
    (dex-invoke-direct this :self "closeStart" "()V")
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" (java-string "&" ("Ljava/lang/String;" text) ";"))
    (java-set-field "afterText" "Z" 1))
  (:method "processingInstruction" "(Ljava/lang/String;)V" (text) (:public)
    (dex-invoke-direct this :self "closeStart" "()V")
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" (java-string "<?" ("Ljava/lang/String;" text) "?>")))
  (:method "comment" "(Ljava/lang/String;)V" (text) (:public)
    (dex-invoke-direct this :self "closeStart" "()V")
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" (java-string "<!--" ("Ljava/lang/String;" text) "-->")))
  (:method "docdecl" "(Ljava/lang/String;)V" (text) (:public)
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" (java-string "<!DOCTYPE" ("Ljava/lang/String;" text) ">")))
  (:method "ignorableWhitespace" "(Ljava/lang/String;)V" (text) (:public)
    (dex-invoke-direct this :self "closeStart" "()V")
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
      "(Ljava/lang/String;)V" text))
  (:method "flush" "()V" () (:public)
    (dex-invoke-direct this :self "closeStart" "()V")
    (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "flush" "()V"))
  (:method "escape" "(Ljava/lang/String;Z)V" (s attribute) (:private)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (let ((c (dex-invoke-virtual s "Ljava/lang/String;" "charAt" "(I)C" i)))
          (block break-3
            (let ((%switch-4 c))
              (tagbody
                (dex-sparse-switch %switch-4 ((38) case-5) ((60) case-6) ((62) case-7) ((34) case-8)
                  ((10 13 9) case-9) (:default case-10))
                case-5
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                  "(Ljava/lang/String;)V" (dex-const-string "&amp;"))
                (return-from break-3)
                case-6
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                  "(Ljava/lang/String;)V" (dex-const-string "&lt;"))
                (return-from break-3)
                case-7
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                  "(Ljava/lang/String;)V" (dex-const-string "&gt;"))
                (return-from break-3)
                case-8
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                  "(Ljava/lang/String;)V"
                  (if (dex-if-nez attribute) (dex-const-string "&quot;") (dex-const-string "\"")))
                (return-from break-3)
                case-9
                (if (dex-if-nez attribute)
                  (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write"
                    "(Ljava/lang/String;)V" (java-string "&#" ("I" c) ";"))
                  (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V"
                    c))
                (return-from break-3)
                case-10
                (dex-invoke-virtual (java-field "out" "Ljava/io/Writer;") "Ljava/io/Writer;" "write" "(I)V" c)
                (return-from break-3))))))))
  (:method "lambda$endTag$0" "(I[Ljava/lang/String;)Z" (d b) (:private :static :synthetic)
    (java-return (b2i (dex-if-gt
                        (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                          (dex-aget-object b 2)) d)))))
