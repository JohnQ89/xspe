;;;; dalvik.lisp - Java classes of dalvik, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Ldalvik/system/BaseDexClassLoader;"
  (:super "Ljava/lang/ClassLoader;" :access (:public) :source "dalvik/system/BaseDexClassLoader.java")
  (:field "dexPath" "Ljava/lang/String;" (:private :final))
  (:field "librarySearchPath" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;Ljava/io/File;Ljava/lang/String;Ljava/lang/ClassLoader;)V"
      (dex-path optimized-directory library-search-path parent) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/ClassLoader;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V" parent 0 dex-path
      library-search-path))
  (:method "<init>" "(Ljava/lang/String;Ljava/io/File;Ljava/lang/String;Ljava/lang/ClassLoader;Z)V"
      (dex-path optimized-directory library-search-path parent is-trusted) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Ljava/lang/ClassLoader;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V" parent 0 dex-path
      library-search-path))
  (:method "<init>" "(Ljava/lang/ClassLoader;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"
      (parent name dex-path library-search-path) (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/ClassLoader;" "<init>" "(Ljava/lang/String;Ljava/lang/ClassLoader;)V"
      name parent)
    (java-set-field "dexPath" "Ljava/lang/String;" dex-path)
    (java-set-field "librarySearchPath" "Ljava/lang/String;" library-search-path))
  (:method "findLibrary" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:public)
    (when (dex-if-eqz (java-field "librarySearchPath" "Ljava/lang/String;")) (java-return 0))
    (java-for-each (dir "[Ljava/lang/String;"
                     (dex-invoke-virtual (java-field "librarySearchPath" "Ljava/lang/String;")
                       "Ljava/lang/String;" "split" "(Ljava/lang/String;)[Ljava/lang/String;"
                       (dex-sget-object "Ljava/io/File;" "pathSeparator" "Ljava/lang/String;")))
      (let ((file (java-new "Ljava/io/File;" "(Ljava/lang/String;Ljava/lang/String;)V" dir
                    (dex-invoke-static "Ljava/lang/System;" "mapLibraryName"
                      "(Ljava/lang/String;)Ljava/lang/String;" name))))
        (when (and
                (not (dex-if-nez (dex-invoke-virtual dir "Ljava/lang/String;" "isEmpty" "()Z")))
                (dex-if-nez (dex-invoke-virtual file "Ljava/io/File;" "isFile" "()Z")))
          (java-return (dex-invoke-virtual file "Ljava/io/File;" "getPath" "()Ljava/lang/String;")))))
    (java-return 0))
  (:method "getLdLibraryPath" "()Ljava/lang/String;" () (:public)
    (java-return (if (dex-if-nez (java-field "librarySearchPath" "Ljava/lang/String;"))
                   (java-field "librarySearchPath" "Ljava/lang/String;")
                   (dex-const-string ""))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string
                   ("Ljava/lang/String;" (dex-invoke-virtual
                                           (dex-invoke-virtual this :self "getClass" "()Ljava/lang/Class;")
                                           "Ljava/lang/Class;" "getName" "()Ljava/lang/String;"))
                   "[DexPathList[[zip file \""
                   ("Ljava/lang/String;" (java-field "dexPath" "Ljava/lang/String;"))
                   "\"],nativeLibraryDirectories=["
                   ("Ljava/lang/String;" (dex-invoke-virtual this :self "getLdLibraryPath"
                                           "()Ljava/lang/String;")) "]]]"))))
(java-class "Ldalvik/system/DelegateLastClassLoader;"
  (:super "Ldalvik/system/PathClassLoader;" :access (:public :final)
    :source "dalvik/system/DelegateLastClassLoader.java")
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/ClassLoader;)V" (dex-path parent) (:public :constructor)
    (dex-invoke-direct this "Ldalvik/system/PathClassLoader;" "<init>"
      "(Ljava/lang/String;Ljava/lang/ClassLoader;)V" dex-path parent))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/ClassLoader;)V"
      (dex-path library-search-path parent) (:public :constructor)
    (dex-invoke-direct this "Ldalvik/system/PathClassLoader;" "<init>"
      "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/ClassLoader;)V" dex-path library-search-path parent))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/ClassLoader;Z)V"
      (dex-path library-search-path parent delegate-resource-loading) (:public :constructor)
    (dex-invoke-direct this "Ldalvik/system/PathClassLoader;" "<init>"
      "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/ClassLoader;)V" dex-path library-search-path parent)))
(java-class "Ldalvik/system/DexFile;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "dalvik/system/DexFile.java")
  (:field "fileName" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/io/File;)V" (file) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;)V"
      (dex-invoke-virtual file "Ljava/io/File;" "getPath" "()Ljava/lang/String;")))
  (:method "<init>" "(Ljava/lang/String;)V" (file-name) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (not (dex-if-nez (dex-invoke-virtual (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" file-name)
                             "Ljava/io/File;" "isFile" "()Z")))
      (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                   (java-string "No such file: " ("Ljava/lang/String;" file-name)))))
    (java-set-field "fileName" "Ljava/lang/String;" file-name))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "fileName" "Ljava/lang/String;")))
  (:method "entries" "()Ljava/util/Enumeration;" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Collections;" "emptyEnumeration" "()Ljava/util/Enumeration;")))
  (:method "loadClass" "(Ljava/lang/String;Ljava/lang/ClassLoader;)Ljava/lang/Class;" (name loader) (:public)
    (java-return 0))
  (:method "close" "()V" () (:public))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "fileName" "Ljava/lang/String;"))))
(java-class "Ldalvik/system/PathClassLoader;"
  (:super "Ldalvik/system/BaseDexClassLoader;" :access (:public) :source "dalvik/system/PathClassLoader.java")
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/ClassLoader;)V" (dex-path parent) (:public :constructor)
    (dex-invoke-direct this "Ldalvik/system/BaseDexClassLoader;" "<init>"
      "(Ljava/lang/String;Ljava/io/File;Ljava/lang/String;Ljava/lang/ClassLoader;)V" dex-path 0 0 parent))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/ClassLoader;)V"
      (dex-path library-search-path parent) (:public :constructor)
    (dex-invoke-direct this "Ldalvik/system/BaseDexClassLoader;" "<init>"
      "(Ljava/lang/String;Ljava/io/File;Ljava/lang/String;Ljava/lang/ClassLoader;)V" dex-path 0
      library-search-path parent))
  (:method "<init>" "(Ljava/lang/ClassLoader;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"
      (parent name dex-path library-search-path) (:protected :constructor)
    (dex-invoke-direct this "Ldalvik/system/BaseDexClassLoader;" "<init>"
      "(Ljava/lang/ClassLoader;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V" parent name dex-path
      library-search-path))
  (:method "loadClass" "(Ljava/lang/String;Z)Ljava/lang/Class;" (name resolve) (:public)
    (java-return (dex-invoke-super this "Ldalvik/system/BaseDexClassLoader;" "loadClass"
                   "(Ljava/lang/String;Z)Ljava/lang/Class;" name resolve))))
(java-class "Ldalvik/system/VMStack;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "dalvik/system/VMStack.java")
  (:field "walker" "Ljava/lang/StackWalker;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getStackClass2" "()Ljava/lang/Class;" () (:public :static)
    (java-return (dex-check-cast "Ljava/lang/Class;"
                   (dex-invoke-virtual (dex-sget-object :self "walker" "Ljava/lang/StackWalker;")
                     "Ljava/lang/StackWalker;" "walk" "(Ljava/util/function/Function;)Ljava/lang/Object;"
                     (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                       "(Ljava/lang/Object;)Ljava/lang/Object;"
                       (:invoke-static :self "lambda$getStackClass2$0"
                         "(Ljava/util/stream/Stream;)Ljava/lang/Class;"))))))
  (:method "getStackClass1" "()Ljava/lang/Class;" () (:public :static)
    (java-return (dex-check-cast "Ljava/lang/Class;"
                   (dex-invoke-virtual (dex-sget-object :self "walker" "Ljava/lang/StackWalker;")
                     "Ljava/lang/StackWalker;" "walk" "(Ljava/util/function/Function;)Ljava/lang/Object;"
                     (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                       "(Ljava/lang/Object;)Ljava/lang/Object;"
                       (:invoke-static :self "lambda$getStackClass1$1"
                         "(Ljava/util/stream/Stream;)Ljava/lang/Class;"))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "walker" "Ljava/lang/StackWalker;"
      (dex-invoke-static "Ljava/lang/StackWalker;" "getInstance"
        "(Ljava/lang/StackWalker$Option;)Ljava/lang/StackWalker;"
        (dex-sget-object "Ljava/lang/StackWalker$Option;" "RETAIN_CLASS_REFERENCE"
          "Ljava/lang/StackWalker$Option;"))))
  (:method "lambda$getStackClass2$0" "(Ljava/util/stream/Stream;)Ljava/lang/Class;" (s)
      (:private :static :synthetic)
    (java-return (dex-check-cast "Ljava/lang/Class;"
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-interface
                         (dex-invoke-interface s "Ljava/util/stream/Stream;" "skip"
                           "(J)Ljava/util/stream/Stream;" (dex-int-to-long 3)) "Ljava/util/stream/Stream;"
                         "findFirst" "()Ljava/util/Optional;") "Ljava/util/Optional;" "map"
                       "(Ljava/util/function/Function;)Ljava/util/Optional;"
                       (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                         "(Ljava/lang/Object;)Ljava/lang/Object;"
                         (:invoke-interface "Ljava/lang/StackWalker$StackFrame;" "getDeclaringClass"
                           "()Ljava/lang/Class;"))) "Ljava/util/Optional;" "orElse"
                     "(Ljava/lang/Object;)Ljava/lang/Object;" 0))))
  (:method "lambda$getStackClass1$1" "(Ljava/util/stream/Stream;)Ljava/lang/Class;" (s)
      (:private :static :synthetic)
    (java-return (dex-check-cast "Ljava/lang/Class;"
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-interface
                         (dex-invoke-interface s "Ljava/util/stream/Stream;" "skip"
                           "(J)Ljava/util/stream/Stream;" (dex-int-to-long 2)) "Ljava/util/stream/Stream;"
                         "findFirst" "()Ljava/util/Optional;") "Ljava/util/Optional;" "map"
                       "(Ljava/util/function/Function;)Ljava/util/Optional;"
                       (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                         "(Ljava/lang/Object;)Ljava/lang/Object;"
                         (:invoke-interface "Ljava/lang/StackWalker$StackFrame;" "getDeclaringClass"
                           "()Ljava/lang/Class;"))) "Ljava/util/Optional;" "orElse"
                     "(Ljava/lang/Object;)Ljava/lang/Object;" 0)))))
