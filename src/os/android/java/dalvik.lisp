;;;; dalvik.lisp - Java classes of dalvik, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("dalvik/system/" "BaseDexClassLoader" "DexFile" "PathClassLoader" "VMStack")
  ("java/io/" "File")
  ("java/lang/" "Class" "ClassLoader" "Object" "StackWalker" "StackWalker$Option" "String" "System")
  ("java/util/" "Enumeration" "Optional")
  ("java/util/function/" "Function")
  ("java/util/stream/" "Stream"))
(java-class "~BaseDexClassLoader;"
  (:super "~ClassLoader;" :access (:public) :source t)
  (:fields "~String;" (:private :final) "dexPath" "librarySearchPath")
  (:method "<init>" "(~String;~File;~String;~ClassLoader;)V"
      (dex-path optimized-directory library-search-path parent) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~ClassLoader;~String;~String;~String;)V" parent 0 dex-path
      library-search-path))
  (:method "<init>" "(~String;~File;~String;~ClassLoader;Z)V"
      (dex-path optimized-directory library-search-path parent is-trusted) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~ClassLoader;~String;~String;~String;)V" parent 0 dex-path
      library-search-path))
  (:method "<init>" "(~ClassLoader;~String;~String;~String;)V" (parent name dex-path library-search-path)
      (:protected :constructor)
    (dex-invoke-direct this "~ClassLoader;" "<init>" "(~String;~ClassLoader;)V" name parent)
    (java-set-field "dexPath" dex-path)
    (java-set-field "librarySearchPath" library-search-path))
  (:method "findLibrary" "(~String;)~String;" (name) (:public)
    (when (dex-if-eqz (java-field "librarySearchPath")) (java-return 0))
    (java-for-each (dir "[~String;" (dex-invoke-virtual (java-field "librarySearchPath") "~String;" "split"
                                      "(~String;)[~String;" (dex-sget-object "~File;" "pathSeparator"
                                                              "~String;")))
      (let ((file (java-new "~File;" "(~String;~String;)V" dir
                    (dex-invoke-static "~System;" "mapLibraryName" "(~String;)~String;" name))))
        (when (and
                (not (dex-if-nez (dex-invoke-virtual dir "~String;" "isEmpty" "()Z")))
                (dex-if-nez (dex-invoke-virtual file "~File;" "isFile" "()Z")))
          (java-return (dex-invoke-virtual file "~File;" "getPath" "()~String;")))))
    (java-return 0))
  (:method "getLdLibraryPath" "()~String;" () (:public)
    (java-return (if (dex-if-nez (java-field "librarySearchPath"))
                   (java-field "librarySearchPath")
                   (dex-const-string ""))))
  (:method "toString" "()~String;" () (:public)
    (java-return (java-string
                   ("~String;" (dex-invoke-virtual (dex-invoke-virtual this :self "getClass" "()~Class;")
                                 "~Class;" "getName" "()~String;")) "[DexPathList[[zip file \""
                   ("~String;" (java-field "dexPath")) "\"],nativeLibraryDirectories=["
                   ("~String;" (java-self "getLdLibraryPath" this)) "]]]"))))
(java-class "Ldalvik/system/DelegateLastClassLoader;"
  (:super "~PathClassLoader;" :access (:public :final) :source t)
  (:super-init "(~String;~ClassLoader;)V" (dex-path parent))
  (:super-init "(~String;~String;~ClassLoader;)V" (dex-path library-search-path parent))
  (:method "<init>" "(~String;~String;~ClassLoader;Z)V"
      (dex-path library-search-path parent delegate-resource-loading) (:public :constructor)
    (dex-invoke-direct this "~PathClassLoader;" "<init>" "(~String;~String;~ClassLoader;)V" dex-path
      library-search-path parent)))
(java-class "~DexFile;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "fileName" "~String;" (:private :final))
  (:method "<init>" "(~File;)V" (file) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~String;)V"
      (dex-invoke-virtual file "~File;" "getPath" "()~String;")))
  (:method "<init>" "(~String;)V" (file-name) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (when (not (dex-if-nez (dex-invoke-virtual (java-new "~File;" "(~String;)V" file-name) "~File;" "isFile"
                             "()Z")))
      (dex-throw (java-new "Ljava/io/IOException;" "(~String;)V"
                   (java-string "No such file: " ("~String;" file-name)))))
    (java-set-field "fileName" file-name))
  (:get "getName" "fileName")
  (:method "entries" "()~Enumeration;" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Collections;" "emptyEnumeration" "()~Enumeration;")))
  (:method "loadClass" "(~String;~ClassLoader;)~Class;" (name loader) (:public) (java-return 0))
  (:method "close" "()V" () (:public))
  (:get "toString" "fileName"))
(java-class "~PathClassLoader;"
  (:super "~BaseDexClassLoader;" :access (:public) :source t)
  (:method "<init>" "(~String;~ClassLoader;)V" (dex-path parent) (:public :constructor)
    (dex-invoke-direct this "~BaseDexClassLoader;" "<init>" "(~String;~File;~String;~ClassLoader;)V" dex-path
      0 0 parent))
  (:method "<init>" "(~String;~String;~ClassLoader;)V" (dex-path library-search-path parent)
      (:public :constructor)
    (dex-invoke-direct this "~BaseDexClassLoader;" "<init>" "(~String;~File;~String;~ClassLoader;)V" dex-path
      0 library-search-path parent))
  (:super-init "(~ClassLoader;~String;~String;~String;)V" (parent name dex-path library-search-path)
    (:protected :constructor))
  (:method "loadClass" "(~String;Z)~Class;" (name resolve) (:public)
    (java-return (dex-invoke-super this "~BaseDexClassLoader;" "loadClass" "(~String;Z)~Class;" name resolve))))
(java-class "~VMStack;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "walker" "~StackWalker;" (:private :static :final))
  (:super-init "()V" () (:private :constructor))
  (:method "getStackClass2" "()~Class;" () (:public :static)
    (java-return (dex-check-cast "~Class;"
                   (dex-invoke-virtual (java-sget "walker") "~StackWalker;" "walk" "(~Function;)~Object;"
                     (dex-invoke-custom "~Function;" "apply" "(~Object;)~Object;"
                       (:invoke-static :self "lambda$getStackClass2$0" "(~Stream;)~Class;"))))))
  (:method "getStackClass1" "()~Class;" () (:public :static)
    (java-return (dex-check-cast "~Class;"
                   (dex-invoke-virtual (java-sget "walker") "~StackWalker;" "walk" "(~Function;)~Object;"
                     (dex-invoke-custom "~Function;" "apply" "(~Object;)~Object;"
                       (:invoke-static :self "lambda$getStackClass1$1" "(~Stream;)~Class;"))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "walker" (dex-invoke-static "~StackWalker;" "getInstance" "(~StackWalker$Option;)~StackWalker;"
                          (dex-sget-object "~StackWalker$Option;" "RETAIN_CLASS_REFERENCE"
                            "~StackWalker$Option;"))))
  (:method "lambda$getStackClass2$0" "(~Stream;)~Class;" (s) (:private :static :synthetic)
    (java-return (dex-check-cast "~Class;"
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-interface
                         (dex-invoke-interface s "~Stream;" "skip" "(J)~Stream;" (dex-int-to-long 3))
                         "~Stream;" "findFirst" "()~Optional;") "~Optional;" "map" "(~Function;)~Optional;"
                       (dex-invoke-custom "~Function;" "apply" "(~Object;)~Object;"
                         (:invoke-interface "Ljava/lang/StackWalker$StackFrame;" "getDeclaringClass"
                           "()~Class;"))) "~Optional;" "orElse" "(~Object;)~Object;" 0))))
  (:method "lambda$getStackClass1$1" "(~Stream;)~Class;" (s) (:private :static :synthetic)
    (java-return (dex-check-cast "~Class;"
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-interface
                         (dex-invoke-interface s "~Stream;" "skip" "(J)~Stream;" (dex-int-to-long 2))
                         "~Stream;" "findFirst" "()~Optional;") "~Optional;" "map" "(~Function;)~Optional;"
                       (dex-invoke-custom "~Function;" "apply" "(~Object;)~Object;"
                         (:invoke-interface "Ljava/lang/StackWalker$StackFrame;" "getDeclaringClass"
                           "()~Class;"))) "~Optional;" "orElse" "(~Object;)~Object;" 0)))))
