;;;; snx.lisp - Java classes of snx, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Lsnx/android/Apk;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/Apk.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:todo "path" "()Ljava/lang/String;" () (:public :static :native))
  (:todo "splitPaths" "()[Ljava/lang/String;" () (:public :static :native))
  (:todo "splitNames" "()[Ljava/lang/String;" () (:public :static :native))
  (:todo "libraryDir" "()Ljava/lang/String;" () (:public :static :native))
  (:method "read" "(Ljava/lang/String;)[B" (name) (:public :static :synchronized)
    (java-return (dex-invoke-static :self "nativeRead" "(Ljava/lang/String;)[B" name)))
  (:method "list" "()[Ljava/lang/String;" () (:public :static :synchronized)
    (java-return (dex-invoke-static :self "nativeList" "()[Ljava/lang/String;")))
  (:method "readFrom" "(ILjava/lang/String;)[B" (apk name) (:public :static :synchronized)
    (java-return (dex-invoke-static :self "nativeReadFrom" "(ILjava/lang/String;)[B" apk name)))
  (:method "stored" "(Ljava/lang/String;)Z" (name) (:public :static :synchronized)
    (java-return (dex-invoke-static :self "nativeStored" "(Ljava/lang/String;)Z" name)))
  (:todo "nativeRead" "(Ljava/lang/String;)[B" (name) (:private :static :native))
  (:todo "nativeReadFrom" "(ILjava/lang/String;)[B" (apk name) (:private :static :native))
  (:todo "nativeStored" "(Ljava/lang/String;)Z" (name) (:private :static :native))
  (:todo "nativeList" "()[Ljava/lang/String;" () (:private :static :native)))
(java-class "Lsnx/android/Device;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/Device.java")
  (:field "metrics" "Landroid/util/DisplayMetrics;" (:private :static :final))
  (:field "configuration" "Landroid/content/res/Configuration;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "set" "(IIIZ)V" (width height dpi night) (:public :static :synchronized)
    (let* ((%object-1 (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")))
      (dex-iput %object-1 "Landroid/util/DisplayMetrics;" "widthPixels" "I" width))
    (let* ((%object-2 (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")))
      (dex-iput %object-2 "Landroid/util/DisplayMetrics;" "heightPixels" "I" height))
    (let* ((%object-3 (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")))
      (dex-iput %object-3 "Landroid/util/DisplayMetrics;" "densityDpi" "I" dpi))
    (let* ((%object-4 (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")))
      (dex-iput %object-4 "Landroid/util/DisplayMetrics;" "density" "F"
        (dex-div-float (dex-int-to-float dpi) (dex-const-float #x43200000))))
    (let* ((%object-5 (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")))
      (dex-iput %object-5 "Landroid/util/DisplayMetrics;" "scaledDensity" "F"
        (dex-iget (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")
          "Landroid/util/DisplayMetrics;" "density" "F")))
    (let* ((%object-6 (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")))
      (dex-iput %object-6 "Landroid/util/DisplayMetrics;" "xdpi" "F"
        (let* ((%object-7 (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")))
          (let ((%value-8 (dex-int-to-float dpi)))
            (dex-iput %object-7 "Landroid/util/DisplayMetrics;" "ydpi" "F" %value-8)
            %value-8))))
    (dex-sput "Landroid/util/DisplayMetrics;" "DENSITY_DEVICE_STABLE" "I" dpi)
    (let ((c (dex-sget-object :self "configuration" "Landroid/content/res/Configuration;")))
      (dex-invoke-virtual c "Landroid/content/res/Configuration;" "setToDefaults" "()V")
      (dex-iput c "Landroid/content/res/Configuration;" "fontScale" "F" (dex-int-to-float 1))
      (dex-invoke-virtual c "Landroid/content/res/Configuration;" "setLocale" "(Ljava/util/Locale;)V"
        (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;"))
      (dex-iput c "Landroid/content/res/Configuration;" "densityDpi" "I" dpi)
      (dex-iput c "Landroid/content/res/Configuration;" "screenWidthDp" "I"
        (dex-float-to-int (dex-div-float (dex-int-to-float width)
                            (dex-iget (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")
                              "Landroid/util/DisplayMetrics;" "density" "F"))))
      (dex-iput c "Landroid/content/res/Configuration;" "screenHeightDp" "I"
        (dex-float-to-int (dex-div-float (dex-int-to-float height)
                            (dex-iget (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")
                              "Landroid/util/DisplayMetrics;" "density" "F"))))
      (dex-iput c "Landroid/content/res/Configuration;" "smallestScreenWidthDp" "I"
        (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
          (dex-iget c "Landroid/content/res/Configuration;" "screenWidthDp" "I")
          (dex-iget c "Landroid/content/res/Configuration;" "screenHeightDp" "I")))
      (dex-iput c "Landroid/content/res/Configuration;" "orientation" "I"
        (if (dex-if-ge height width)
          (dex-sget "Landroid/content/res/Configuration;" "ORIENTATION_PORTRAIT" "I")
          (dex-sget "Landroid/content/res/Configuration;" "ORIENTATION_LANDSCAPE" "I")))
      (let ((size (if (dex-if-ge
                        (dex-iget c "Landroid/content/res/Configuration;" "smallestScreenWidthDp" "I") 720)
                    (dex-sget "Landroid/content/res/Configuration;" "SCREENLAYOUT_SIZE_XLARGE" "I")
                    (if (dex-if-ge
                          (dex-iget c "Landroid/content/res/Configuration;" "smallestScreenWidthDp" "I") 600)
                      (dex-sget "Landroid/content/res/Configuration;" "SCREENLAYOUT_SIZE_LARGE" "I")
                      (dex-sget "Landroid/content/res/Configuration;" "SCREENLAYOUT_SIZE_NORMAL" "I")))))
        (let ((tall (b2i (dex-if-gt
                           (dex-mul-int
                             (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                               (dex-iget c "Landroid/content/res/Configuration;" "screenWidthDp" "I")
                               (dex-iget c "Landroid/content/res/Configuration;" "screenHeightDp" "I")) 3)
                           (dex-mul-int
                             (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                               (dex-iget c "Landroid/content/res/Configuration;" "screenWidthDp" "I")
                               (dex-iget c "Landroid/content/res/Configuration;" "screenHeightDp" "I")) 5)))))
          (dex-iput c "Landroid/content/res/Configuration;" "screenLayout" "I"
            (dex-or-int
              (dex-or-int
                (dex-or-int size (if (dex-if-nez tall)
                                   (dex-sget "Landroid/content/res/Configuration;" "SCREENLAYOUT_LONG_YES" "I")
                                   (dex-sget "Landroid/content/res/Configuration;" "SCREENLAYOUT_LONG_NO" "I")))
                (dex-sget "Landroid/content/res/Configuration;" "SCREENLAYOUT_LAYOUTDIR_LTR" "I"))
              (dex-sget "Landroid/content/res/Configuration;" "SCREENLAYOUT_ROUND_NO" "I")))
          (dex-iput c "Landroid/content/res/Configuration;" "uiMode" "I"
            (dex-or-int (dex-sget "Landroid/content/res/Configuration;" "UI_MODE_TYPE_NORMAL" "I")
              (if (dex-if-nez night)
                (dex-sget "Landroid/content/res/Configuration;" "UI_MODE_NIGHT_YES" "I")
                (dex-sget "Landroid/content/res/Configuration;" "UI_MODE_NIGHT_NO" "I"))))
          (dex-iput c "Landroid/content/res/Configuration;" "touchscreen" "I"
            (dex-sget "Landroid/content/res/Configuration;" "TOUCHSCREEN_FINGER" "I"))
          (dex-iput c "Landroid/content/res/Configuration;" "keyboard" "I"
            (dex-sget "Landroid/content/res/Configuration;" "KEYBOARD_QWERTY" "I"))
          (dex-iput c "Landroid/content/res/Configuration;" "keyboardHidden" "I"
            (dex-sget "Landroid/content/res/Configuration;" "KEYBOARDHIDDEN_NO" "I"))
          (dex-iput c "Landroid/content/res/Configuration;" "hardKeyboardHidden" "I"
            (dex-sget "Landroid/content/res/Configuration;" "HARDKEYBOARDHIDDEN_NO" "I"))
          (dex-iput c "Landroid/content/res/Configuration;" "navigation" "I"
            (dex-sget "Landroid/content/res/Configuration;" "NAVIGATION_NONAV" "I"))
          (dex-iput c "Landroid/content/res/Configuration;" "navigationHidden" "I"
            (dex-sget "Landroid/content/res/Configuration;" "NAVIGATIONHIDDEN_YES" "I"))
          (dex-iput c "Landroid/content/res/Configuration;" "fontWeightAdjustment" "I" 0)
          (dex-iput c "Landroid/content/res/Configuration;" "seq" "I" 1)))))
  (:method "resize" "(II)V" (width height) (:public :static)
    (let ((changed 0))
      (let ((m 0))
        (let ((%monitor-1 (dex-const-class :self)))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (progn
              (when (or
                      (or (dex-if-lez width) (dex-if-lez height))
                      (and
                        (dex-if-eq width (dex-iget
                                           (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")
                                           "Landroid/util/DisplayMetrics;" "widthPixels" "I"))
                        (dex-if-eq height (dex-iget
                                            (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")
                                            "Landroid/util/DisplayMetrics;" "heightPixels" "I"))))
                (java-return))
              (dex-invoke-static :self "set" "(IIIZ)V" width height
                (dex-iget (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")
                  "Landroid/util/DisplayMetrics;" "densityDpi" "I")
                (b2i (dex-if-eq
                       (dex-and-int
                         (dex-iget
                           (dex-sget-object :self "configuration" "Landroid/content/res/Configuration;")
                           "Landroid/content/res/Configuration;" "uiMode" "I")
                         (dex-sget "Landroid/content/res/Configuration;" "UI_MODE_NIGHT_MASK" "I"))
                       (dex-sget "Landroid/content/res/Configuration;" "UI_MODE_NIGHT_YES" "I"))))
              (setq changed (java-new "Landroid/content/res/Configuration;"
                              "(Landroid/content/res/Configuration;)V"
                              (dex-sget-object :self "configuration" "Landroid/content/res/Configuration;")))
              (setq m (dex-invoke-static :self "metrics" "()Landroid/util/DisplayMetrics;")))
            (dex-monitor-exit %monitor-1)))
        (dex-invoke-static "Landroid/content/res/Resources;" "deviceChanged"
          "(Landroid/content/res/Configuration;Landroid/util/DisplayMetrics;)V" changed m)
        (dex-invoke-static "Lsnx/android/app/Activities;" "configurationChanged"
          "(Landroid/content/res/Configuration;)V" changed))))
  (:method "rotate" "(I)V" (requested) (:public :static)
    (let ((landscape (b2i (or
                            (or (or (dex-if-eqz requested) (dex-if-eq requested 6)) (dex-if-eq requested 8))
                            (dex-if-eq requested 11)))))
      (let ((portrait (b2i (or
                             (or (or (dex-if-eq requested 1) (dex-if-eq requested 7)) (dex-if-eq requested 9))
                             (dex-if-eq requested 12)))))
        (let ((w 0))
          (let ((h 0))
            (let ((%monitor-1 (dex-const-class :self)))
              (dex-monitor-enter %monitor-1)
              (unwind-protect
                (progn
                  (setq w (dex-iget (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")
                            "Landroid/util/DisplayMetrics;" "widthPixels" "I"))
                  (setq h (dex-iget (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;")
                            "Landroid/util/DisplayMetrics;" "heightPixels" "I")))
                (dex-monitor-exit %monitor-1)))
            (when (or
                    (and (dex-if-nez landscape) (dex-if-gt h w))
                    (and (dex-if-nez portrait) (dex-if-gt w h)))
              (dex-invoke-static "Lsnx/android/ui/Window;" "rotate" "(II)V" h w)))))))
  (:method "metrics" "()Landroid/util/DisplayMetrics;" () (:public :static :synchronized)
    (let ((m (java-new "Landroid/util/DisplayMetrics;" "()V")))
      (dex-invoke-virtual m "Landroid/util/DisplayMetrics;" "setTo" "(Landroid/util/DisplayMetrics;)V"
        (dex-sget-object :self "metrics" "Landroid/util/DisplayMetrics;"))
      (java-return m)))
  (:method "configuration" "()Landroid/content/res/Configuration;" () (:public :static :synchronized)
    (java-return (java-new "Landroid/content/res/Configuration;" "(Landroid/content/res/Configuration;)V"
                   (dex-sget-object :self "configuration" "Landroid/content/res/Configuration;"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "metrics" "Landroid/util/DisplayMetrics;"
      (java-new "Landroid/util/DisplayMetrics;" "()V"))
    (dex-sput-object :self "configuration" "Landroid/content/res/Configuration;"
      (java-new "Landroid/content/res/Configuration;" "()V"))
    (let ((dpi (dex-invoke-virtual
                 (dex-invoke-static "Ljava/lang/Integer;" "getInteger"
                   "(Ljava/lang/String;I)Ljava/lang/Integer;" (dex-const-string "snx.android.dpi") 240)
                 "Ljava/lang/Integer;" "intValue" "()I")))
      (let ((width (dex-invoke-virtual
                     (dex-invoke-static "Ljava/lang/Integer;" "getInteger"
                       "(Ljava/lang/String;I)Ljava/lang/Integer;" (dex-const-string "snx.android.width") 600)
                     "Ljava/lang/Integer;" "intValue" "()I")))
        (let ((height (dex-invoke-virtual
                        (dex-invoke-static "Ljava/lang/Integer;" "getInteger"
                          "(Ljava/lang/String;I)Ljava/lang/Integer;" (dex-const-string "snx.android.height")
                          1066) "Ljava/lang/Integer;" "intValue" "()I")))
          (let ((night (dex-invoke-static "Ljava/lang/Boolean;" "getBoolean" "(Ljava/lang/String;)Z"
                         (dex-const-string "snx.android.night"))))
            (dex-invoke-static :self "set" "(IIIZ)V" width height dpi night)))))))
(java-class "Lsnx/android/Main;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/Main.java")
  (:field "status" "I" (:private :static))
  (:field "ending" "Z" (:private :static :volatile))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "processName" "()Ljava/lang/String;" () (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                   "Lsnx/android/app/Package;" "name" "()Ljava/lang/String;")))
  (:method "dataRoot" "()Ljava/io/File;" () (:public :static)
    (let ((named (dex-invoke-static "Ljava/lang/System;" "getProperty"
                   "(Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "snx.android.data"))))
      (let ((root (if (dex-if-nez named)
                    (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" named)
                    (java-new "Ljava/io/File;" "(Ljava/lang/String;Ljava/lang/String;)V"
                      (dex-invoke-static "Ljava/lang/System;" "getProperty"
                        "(Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "user.home"))
                      (java-string ".local/share/scarletnx/android/data/"
                        ("Ljava/lang/String;" (dex-invoke-virtual
                                                (dex-invoke-static "Lsnx/android/app/Package;" "get"
                                                  "()Lsnx/android/app/Package;") "Lsnx/android/app/Package;"
                                                "name" "()Ljava/lang/String;")))))))
        (dex-invoke-virtual root "Ljava/io/File;" "mkdirs" "()Z")
        (java-return root))))
  (:method "className" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (pkg name) (:public :static)
    (when (dex-if-eqz name) (java-return 0))
    (when (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                        (dex-const-string ".")))
      (java-return (java-string ("Ljava/lang/String;" pkg) ("Ljava/lang/String;" name))))
    (java-return (if (dex-if-ltz (dex-invoke-virtual name "Ljava/lang/String;" "indexOf" "(I)I" 46))
                   (java-string ("Ljava/lang/String;" pkg) "." ("Ljava/lang/String;" name))
                   name)))
  (:method "exit" "(I)V" (code) (:public :static)
    (dex-sput :self "status" "I" code)
    (dex-sput-boolean :self "ending" "Z" 1)
    (dex-invoke-virtual
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
      "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-static :self "lambda$exit$0" "()V"))))
  (:method "loop" "()V" () (:public :static)
    (let ((main (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")))
      (when (or
              (dex-if-eqz main)
              (dex-if-ne main (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "snx: Main.loop on "
                       ("Ljava/lang/Object;" (dex-invoke-static "Ljava/lang/Thread;" "currentThread"
                                               "()Ljava/lang/Thread;")) ", not the main thread"))))
      (java-loop ((and
                    (not (dex-if-nez (dex-sget-boolean :self "ending" "Z")))
                    (dex-if-nez (dex-invoke-static "Landroid/os/Looper;" "loopOnce" "(Landroid/os/Looper;)Z"
                                  main)))))))
  (:method "status" "()I" () (:public :static) (java-return (dex-sget :self "status" "I")))
  (:method "main" "([Ljava/lang/String;)V" (args) (:public :static)
    (let ((runtime (dex-invoke-custom "Ljava/lang/Thread$UncaughtExceptionHandler;" "uncaughtException"
                     "(Ljava/lang/Thread;Ljava/lang/Throwable;)V"
                     (:invoke-static :self "lambda$main$1" "(Ljava/lang/Thread;Ljava/lang/Throwable;)V"))))
      (dex-invoke-static "Ljava/lang/Thread;" "setDefaultUncaughtExceptionHandler"
        "(Ljava/lang/Thread$UncaughtExceptionHandler;)V" runtime)
      (dex-try
        (dex-invoke-static :self "boot" "()V")
        (:catch ("Ljava/lang/Throwable;") e
          (let ((handler (dex-invoke-static "Ljava/lang/Thread;" "getDefaultUncaughtExceptionHandler"
                           "()Ljava/lang/Thread$UncaughtExceptionHandler;")))
            (when (dex-if-ne handler runtime)
              (dex-invoke-static :self "fatal" "(Ljava/lang/Thread;Ljava/lang/Throwable;)V"
                (dex-invoke-static "Ljava/lang/Thread;" "currentThread" "()Ljava/lang/Thread;") e))
            (dex-invoke-interface handler "Ljava/lang/Thread$UncaughtExceptionHandler;" "uncaughtException"
              "(Ljava/lang/Thread;Ljava/lang/Throwable;)V"
              (dex-invoke-static "Ljava/lang/Thread;" "currentThread" "()Ljava/lang/Thread;") e))))
      (dex-invoke-static "Ljava/lang/System;" "exit" "(I)V" (dex-sget :self "status" "I"))))
  (:method "fatal" "(Ljava/lang/Thread;Ljava/lang/Throwable;)V" (thread e) (:private :static)
    (dex-invoke-static "Landroid/util/Log;" "e" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
      (dex-const-string "AndroidRuntime")
      (java-string "FATAL EXCEPTION: "
        ("Ljava/lang/String;" (dex-invoke-virtual thread "Ljava/lang/Thread;" "getName" "()Ljava/lang/String;")))
      e))
  (:method "properties" "()V" () (:private :static)
    (dex-invoke-static "Ljava/lang/System;" "setProperty"
      "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "java.runtime.name")
      (dex-const-string "Android Runtime"))
    (dex-invoke-static "Ljava/lang/System;" "setProperty"
      "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "java.vm.name")
      (dex-const-string "Dalvik"))
    (dex-invoke-static "Ljava/lang/System;" "setProperty"
      "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "java.vm.version")
      (dex-const-string "2.1.0"))
    (dex-invoke-static "Ljava/lang/System;" "setProperty"
      "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "java.vendor")
      (dex-const-string "The Android Project"))
    (dex-invoke-static "Ljava/lang/System;" "setProperty"
      "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "java.vm.vendor")
      (dex-const-string "The Android Project"))
    (dex-invoke-static "Ljava/lang/System;" "setProperty"
      "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "os.name")
      (dex-const-string "Linux"))
    (let ((dir (dex-invoke-static "Lsnx/android/Apk;" "libraryDir" "()Ljava/lang/String;")))
      (dex-invoke-static "Ljava/lang/System;" "setProperty"
        "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "os.arch")
        (if (and
              (dex-if-nez dir)
              (dex-if-nez (dex-invoke-virtual
                            (dex-invoke-virtual (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" dir)
                              "Ljava/io/File;" "getName" "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                            "(Ljava/lang/Object;)Z" (dex-const-string "arm"))))
          (dex-const-string "armv8l")
          (dex-const-string "aarch64")))))
  (:method "boot" "()V" () (:private :static)
    (dex-invoke-static :self "properties" "()V")
    (dex-invoke-static "Lsnx/android/Network;" "install" "()V")
    (dex-invoke-static "Landroid/os/Looper;" "prepareMainLooper" "()V")
    (let ((res (dex-invoke-static "Landroid/content/res/Resources;" "getSystem"
                 "()Landroid/content/res/Resources;")))
      (let ((pkg (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")))
        (dex-invoke-virtual pkg "Lsnx/android/app/Package;" "read" "(Landroid/content/res/Resources;)V" res)
        (let ((launcher (dex-invoke-virtual pkg "Lsnx/android/app/Package;" "launcher" "()Ljava/lang/String;")))
          (dex-invoke-static "Landroid/util/Log;" "i" "(Ljava/lang/String;Ljava/lang/String;)I"
            (dex-const-string "snx")
            (java-string "package "
              ("Ljava/lang/String;" (dex-invoke-virtual pkg "Lsnx/android/app/Package;" "name"
                                      "()Ljava/lang/String;")) ", application "
              ("Ljava/lang/String;" (dex-iget-object
                                      (dex-iget-object pkg "Lsnx/android/app/Package;" "application"
                                        "Landroid/content/pm/ApplicationInfo;")
                                      "Landroid/content/pm/ApplicationInfo;" "className" "Ljava/lang/String;"))
              ", launcher " ("Ljava/lang/String;" launcher)))
          (let ((loader (java-new "Lsnx/dalvik/AppClassLoader;" "(Ljava/lang/ClassLoader;)V"
                          (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getClassLoader"
                            "()Ljava/lang/ClassLoader;"))))
            (let ((factory (dex-sget-object "Landroid/app/AppComponentFactory;" "DEFAULT"
                             "Landroid/app/AppComponentFactory;")))
              (when (dex-if-nez (dex-iget-object
                                  (dex-iget-object pkg "Lsnx/android/app/Package;" "application"
                                    "Landroid/content/pm/ApplicationInfo;")
                                  "Landroid/content/pm/ApplicationInfo;" "appComponentFactory"
                                  "Ljava/lang/String;"))
                (setq factory (dex-check-cast "Landroid/app/AppComponentFactory;"
                                (dex-invoke-virtual
                                  (dex-invoke-virtual
                                    (dex-invoke-static "Ljava/lang/Class;" "forName"
                                      "(Ljava/lang/String;ZLjava/lang/ClassLoader;)Ljava/lang/Class;"
                                      (dex-iget-object
                                        (dex-iget-object pkg "Lsnx/android/app/Package;" "application"
                                          "Landroid/content/pm/ApplicationInfo;")
                                        "Landroid/content/pm/ApplicationInfo;" "appComponentFactory"
                                        "Ljava/lang/String;") 1 loader) "Ljava/lang/Class;"
                                    "getDeclaredConstructor"
                                    "([Ljava/lang/Class;)Ljava/lang/reflect/Constructor;"
                                    (java-array "[Ljava/lang/Class;")) "Ljava/lang/reflect/Constructor;"
                                  "newInstance" "([Ljava/lang/Object;)Ljava/lang/Object;"
                                  (java-array "[Ljava/lang/Object;")))))
              (setq loader (dex-invoke-virtual factory "Landroid/app/AppComponentFactory;"
                             "instantiateClassLoader"
                             "(Ljava/lang/ClassLoader;Landroid/content/pm/ApplicationInfo;)Ljava/lang/ClassLoader;"
                             loader (dex-iget-object pkg "Lsnx/android/app/Package;" "application"
                                      "Landroid/content/pm/ApplicationInfo;")))
              (dex-invoke-static "Lsnx/android/app/App;" "set"
                "(Ljava/lang/ClassLoader;Landroid/app/AppComponentFactory;Landroid/content/res/Resources;)V"
                loader factory res)
              (let ((app-class (if (dex-if-nez (dex-iget-object
                                                 (dex-iget-object pkg "Lsnx/android/app/Package;"
                                                   "application" "Landroid/content/pm/ApplicationInfo;")
                                                 "Landroid/content/pm/ApplicationInfo;" "className"
                                                 "Ljava/lang/String;"))
                                 (dex-iget-object
                                   (dex-iget-object pkg "Lsnx/android/app/Package;" "application"
                                     "Landroid/content/pm/ApplicationInfo;")
                                   "Landroid/content/pm/ApplicationInfo;" "className" "Ljava/lang/String;")
                                 (dex-const-string "android.app.Application"))))
                (let ((application (dex-invoke-virtual factory "Landroid/app/AppComponentFactory;"
                                     "instantiateApplication"
                                     "(Ljava/lang/ClassLoader;Ljava/lang/String;)Landroid/app/Application;"
                                     loader app-class)))
                  (let ((base (java-new "Lsnx/android/app/ContextImpl;" "(Landroid/content/res/Resources;Z)V"
                                res 0)))
                    (dex-invoke-virtual base "Lsnx/android/app/ContextImpl;" "setTheme" "(I)V"
                      (dex-iget
                        (dex-iget-object pkg "Lsnx/android/app/Package;" "application"
                          "Landroid/content/pm/ApplicationInfo;") "Landroid/content/pm/ApplicationInfo;"
                        "theme" "I"))
                    (dex-invoke-virtual application "Landroid/app/Application;" "attachContext"
                      "(Landroid/content/Context;)V" base)
                    (dex-invoke-virtual base "Lsnx/android/app/ContextImpl;" "setOuter"
                      "(Landroid/content/Context;)V" application)
                    (dex-invoke-static "Lsnx/android/app/App;" "setApplication" "(Landroid/app/Application;)V"
                      application)
                    (dex-invoke-static "Lsnx/android/app/Providers;" "install" "()V")
                    (dex-invoke-virtual application "Landroid/app/Application;" "onCreate" "()V")
                    (when (dex-if-eqz launcher)
                      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                                   (dex-const-string "the manifest has no launcher activity"))))
                    (dex-invoke-static "Lsnx/android/app/Activities;" "launchMain" "(Ljava/lang/String;)V"
                      launcher)
                    (dex-invoke-static :self "loop" "()V"))))))))))
  (:method "lambda$exit$0" "()V" () (:private :static :synthetic))
  (:method "lambda$main$1" "(Ljava/lang/Thread;Ljava/lang/Throwable;)V" (thread e)
      (:private :static :synthetic)
    (dex-invoke-static :self "fatal" "(Ljava/lang/Thread;Ljava/lang/Throwable;)V" thread e)
    (dex-invoke-virtual (dex-invoke-static "Ljava/lang/Runtime;" "getRuntime" "()Ljava/lang/Runtime;")
      "Ljava/lang/Runtime;" "halt" "(I)V" 1)))
(java-class "Lsnx/android/Network;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/Network.java")
  (:field "online" "Z" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "online" "()Z" () (:public :static) (java-return (dex-sget-boolean :self "online" "Z")))
  (:method "install" "()V" () (:static)
    (when (dex-if-nez (dex-sget-boolean :self "online" "Z")) (java-return))
    (dex-invoke-static "Ljava/net/ProxySelector;" "setDefault" "(Ljava/net/ProxySelector;)V"
      (java-new "Lsnx/android/Network$1;" "()V")))
  (:method "local" "(Ljava/lang/String;)Z" (host) (:public :static)
    (let ((h (if (and
                   (dex-if-nez (dex-invoke-virtual host "Ljava/lang/String;" "startsWith"
                                 "(Ljava/lang/String;)Z" (dex-const-string "[")))
                   (dex-if-nez (dex-invoke-virtual host "Ljava/lang/String;" "endsWith"
                                 "(Ljava/lang/String;)Z" (dex-const-string "]"))))
               (dex-invoke-virtual host "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 1
                 (dex-sub-int (dex-invoke-virtual host "Ljava/lang/String;" "length" "()I") 1))
               host)))
      (java-return (b2i (or
                          (or
                            (or
                              (dex-if-nez (dex-invoke-virtual h "Ljava/lang/String;" "equalsIgnoreCase"
                                            "(Ljava/lang/String;)Z" (dex-const-string "localhost")))
                              (dex-if-nez (dex-invoke-virtual h "Ljava/lang/String;" "startsWith"
                                            "(Ljava/lang/String;)Z" (dex-const-string "127."))))
                            (dex-if-nez (dex-invoke-virtual h "Ljava/lang/String;" "equals"
                                          "(Ljava/lang/Object;)Z" (dex-const-string "::1"))))
                          (dex-if-nez (dex-invoke-virtual h "Ljava/lang/String;" "equals"
                                        "(Ljava/lang/Object;)Z" (dex-const-string "0:0:0:0:0:0:0:1"))))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-boolean :self "online" "Z"
      (dex-invoke-virtual (dex-const-string "1") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
        (dex-invoke-static "Ljava/lang/System;" "getProperty"
          "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "snx.android.network")
          (dex-const-string "0"))))))
(java-class "Lsnx/android/Network$1;"
  (:super "Ljava/net/ProxySelector;" :source "snx/android/Network.java")
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Ljava/net/ProxySelector;" "<init>" "()V"))
  (:method "select" "(Ljava/net/URI;)Ljava/util/List;" (uri) (:public)
    (let ((host (dex-invoke-virtual uri "Ljava/net/URI;" "getHost" "()Ljava/lang/String;")))
      (when (and
              (dex-if-nez host)
              (dex-if-nez (dex-invoke-static "Lsnx/android/Network;" "local" "(Ljava/lang/String;)Z" host)))
        (java-return (dex-invoke-static "Ljava/util/List;" "of" "(Ljava/lang/Object;)Ljava/util/List;"
                       (dex-sget-object "Ljava/net/Proxy;" "NO_PROXY" "Ljava/net/Proxy;"))))
      (java-return (dex-invoke-static "Ljava/util/List;" "of" "(Ljava/lang/Object;)Ljava/util/List;"
                     (java-new "Ljava/net/Proxy;" "(Ljava/net/Proxy$Type;Ljava/net/SocketAddress;)V"
                       (dex-sget-object "Ljava/net/Proxy$Type;" "SOCKS" "Ljava/net/Proxy$Type;")
                       (java-new "Ljava/net/InetSocketAddress;" "(Ljava/net/InetAddress;I)V"
                         (dex-invoke-static "Ljava/net/InetAddress;" "getLoopbackAddress"
                           "()Ljava/net/InetAddress;") 9))))))
  (:method "connectFailed" "(Ljava/net/URI;Ljava/net/SocketAddress;Ljava/io/IOException;)V" (uri sa ioe)
      (:public)))
(java-class "Lsnx/android/app/Activities;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/app/Activities.java")
  (:field "stack" "Ljava/util/ArrayList;" (:private :static :final))
  (:field "relaunchPending" "Ljava/util/Set;" (:private :static :final))
  (:field "main" "Landroid/os/Handler;" (:private :static :final))
  (:field "PICKERS" "Ljava/util/Set;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "top" "()Lsnx/android/app/Activities$Record;" () (:private :static)
    (java-return (if (dex-if-nez (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                                   "Ljava/util/ArrayList;" "isEmpty" "()Z"))
                   0
                   (dex-check-cast "Lsnx/android/app/Activities$Record;"
                     (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                       "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;"
                       (dex-sub-int
                         (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "size" "()I") 1))))))
  (:method "record" "(Landroid/app/Activity;)Lsnx/android/app/Activities$Record;" (a) (:private :static)
    (java-for-each (r "Ljava/util/ArrayList;" (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                     :as "Lsnx/android/app/Activities$Record;" :by dex-invoke-virtual)
      (when (dex-if-eq
              (dex-invoke-virtual r "Lsnx/android/app/Activities$Record;" "activity"
                "()Landroid/app/Activity;") a)
        (java-return r)))
    (java-return 0))
  (:method "resolve" "(Landroid/content/Intent;)Landroid/content/pm/ActivityInfo;" (intent) (:private :static)
    (let ((c (dex-invoke-virtual intent "Landroid/content/Intent;" "getComponent"
               "()Landroid/content/ComponentName;")))
      (when (dex-if-nez c)
        (java-return (dex-invoke-virtual
                       (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                       "Lsnx/android/app/Package;" "activity"
                       "(Ljava/lang/String;)Landroid/content/pm/ActivityInfo;"
                       (dex-invoke-virtual c "Landroid/content/ComponentName;" "getClassName"
                         "()Ljava/lang/String;"))))
      (let ((r (dex-invoke-virtual
                 (dex-invoke-static "Lsnx/android/app/PackageManagerImpl;" "get"
                   "()Lsnx/android/app/PackageManagerImpl;") "Lsnx/android/app/PackageManagerImpl;"
                 "resolveActivity" "(Landroid/content/Intent;I)Landroid/content/pm/ResolveInfo;" intent 0)))
        (java-return (if (dex-if-nez r)
                       (dex-iget-object r "Landroid/content/pm/ResolveInfo;" "activityInfo"
                         "Landroid/content/pm/ActivityInfo;")
                       0)))))
  (:method "pick" "(Landroid/content/Intent;)Landroid/content/Intent;" (request) (:private :static)
    (let ((path (dex-invoke-static "Ljava/lang/System;" "getProperty" "(Ljava/lang/String;)Ljava/lang/String;"
                  (dex-const-string "snx.android.pick"))))
      (when (or
              (or
                (dex-if-eqz path)
                (dex-if-nez (dex-invoke-virtual path "Ljava/lang/String;" "isEmpty" "()Z")))
              (dex-if-nez (dex-invoke-virtual
                            (dex-sget-object "Landroid/content/Intent;" "ACTION_CREATE_DOCUMENT"
                              "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                            (dex-invoke-virtual request "Landroid/content/Intent;" "getAction"
                              "()Ljava/lang/String;"))))
        (java-return 0))
      (let ((f (dex-invoke-virtual (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" path) "Ljava/io/File;"
                 "getAbsoluteFile" "()Ljava/io/File;")))
        (when (not (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "exists" "()Z"))) (java-return 0))
        (let ((authority (dex-sget-object "Lsnx/android/provider/ExternalStorageProvider;" "AUTHORITY"
                           "Ljava/lang/String;")))
          (let ((uri 0))
            (let ((tree (dex-invoke-virtual
                          (dex-sget-object "Landroid/content/Intent;" "ACTION_OPEN_DOCUMENT_TREE"
                            "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                          (dex-invoke-virtual request "Landroid/content/Intent;" "getAction"
                            "()Ljava/lang/String;"))))
              (when (and
                      (not (dex-if-nez tree))
                      (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "isDirectory" "()Z")))
                (java-return 0))
              (let ((folder (dex-invoke-static "Lsnx/android/provider/ExternalStorageProvider;" "shared"
                              "(Ljava/io/File;)Ljava/io/File;"
                              (if (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "isDirectory" "()Z"))
                                f
                                (dex-invoke-virtual f "Ljava/io/File;" "getParentFile" "()Ljava/io/File;")))))
                (when (dex-if-eqz folder) (java-return 0))
                (if (dex-if-nez tree)
                  (setq uri (dex-invoke-static "Landroid/provider/DocumentsContract;" "buildTreeDocumentUri"
                              "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;" authority
                              (dex-invoke-static "Lsnx/android/provider/ExternalStorageProvider;" "documentId"
                                "(Ljava/io/File;)Ljava/lang/String;" folder)))
                  (setq uri (dex-invoke-static "Landroid/provider/DocumentsContract;" "buildDocumentUri"
                              "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;" authority
                              (dex-invoke-static "Lsnx/android/provider/ExternalStorageProvider;" "documentId"
                                "(Ljava/io/File;)Ljava/lang/String;"
                                (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V" folder
                                  (dex-invoke-virtual f "Ljava/io/File;" "getName" "()Ljava/lang/String;"))))))
                (java-return (dex-invoke-virtual
                               (dex-invoke-virtual (java-new "Landroid/content/Intent;" "()V")
                                 "Landroid/content/Intent;" "setData"
                                 "(Landroid/net/Uri;)Landroid/content/Intent;" uri) "Landroid/content/Intent;"
                               "addFlags" "(I)Landroid/content/Intent;"
                               (dex-or-int
                                 (dex-or-int
                                   (dex-sget "Landroid/content/Intent;" "FLAG_GRANT_READ_URI_PERMISSION" "I")
                                   (dex-sget "Landroid/content/Intent;" "FLAG_GRANT_WRITE_URI_PERMISSION" "I"))
                                 (dex-sget "Landroid/content/Intent;" "FLAG_GRANT_PERSISTABLE_URI_PERMISSION"
                                   "I")))))))))))
  (:method "start" "(Landroid/app/Activity;Landroid/content/Intent;ILandroid/os/Bundle;)V"
      (caller intent request-code options) (:public :static)
    (let ((info (dex-invoke-static :self "resolve"
                  "(Landroid/content/Intent;)Landroid/content/pm/ActivityInfo;" intent)))
      (when (and
              (dex-if-eqz info)
              (dex-if-nez (dex-invoke-interface (dex-sget-object :self "PICKERS" "Ljava/util/Set;")
                            "Ljava/util/Set;" "contains" "(Ljava/lang/Object;)Z"
                            (dex-invoke-virtual intent "Landroid/content/Intent;" "getAction"
                              "()Ljava/lang/String;"))))
        (let ((result (dex-invoke-static :self "pick" "(Landroid/content/Intent;)Landroid/content/Intent;"
                        intent)))
          (when (and (dex-if-nez caller) (dex-if-gez request-code))
            (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;"
              "post" "(Ljava/lang/Runnable;)Z"
              (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                (:invoke-static :self "lambda$start$0" "(Landroid/app/Activity;ILandroid/content/Intent;)V")
                caller request-code result)))
          (java-return)))
      (when (and
              (and
                (dex-if-eqz info)
                (dex-if-nez (dex-invoke-virtual intent "Landroid/content/Intent;" "getAction"
                              "()Ljava/lang/String;")))
              (or
                (dex-if-nez (dex-invoke-virtual
                              (dex-invoke-virtual intent "Landroid/content/Intent;" "getAction"
                                "()Ljava/lang/String;") "Ljava/lang/String;" "startsWith"
                              "(Ljava/lang/String;)Z" (dex-const-string "android.settings.")))
                (dex-if-nez (dex-invoke-virtual
                              (dex-invoke-virtual intent "Landroid/content/Intent;" "getAction"
                                "()Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                              (dex-sget-object "Landroid/app/role/RoleManager;" "ACTION_REQUEST_ROLE"
                                "Ljava/lang/String;")))))
        (progn
          (when (and (dex-if-nez caller) (dex-if-gez request-code))
            (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;"
              "post" "(Ljava/lang/Runnable;)Z"
              (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                (:invoke-static :self "lambda$start$1" "(Landroid/app/Activity;I)V") caller request-code)))
          (java-return)))
      (when (dex-if-eqz info)
        (dex-throw (java-new "Landroid/content/ActivityNotFoundException;" "(Ljava/lang/String;)V"
                     (java-string "No Activity found to handle " ("Ljava/lang/Object;" intent)))))
      (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-static :self "lambda$start$2"
            "(Landroid/content/pm/ActivityInfo;Landroid/content/Intent;Landroid/app/Activity;I)V") info intent
          caller request-code))))
  (:method "launchMain" "(Ljava/lang/String;)V" (class-name) (:public :static)
    (let ((info (dex-invoke-virtual
                  (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                  "Lsnx/android/app/Package;" "activity"
                  "(Ljava/lang/String;)Landroid/content/pm/ActivityInfo;" class-name)))
      (when (dex-if-eqz info)
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "the manifest has no activity " ("Ljava/lang/String;" class-name)))))
      (let ((intent (dex-invoke-virtual
                      (dex-invoke-virtual
                        (dex-invoke-virtual
                          (java-new "Landroid/content/Intent;" "(Ljava/lang/String;)V"
                            (dex-sget-object "Landroid/content/Intent;" "ACTION_MAIN" "Ljava/lang/String;"))
                          "Landroid/content/Intent;" "addCategory"
                          "(Ljava/lang/String;)Landroid/content/Intent;"
                          (dex-sget-object "Landroid/content/Intent;" "CATEGORY_LAUNCHER" "Ljava/lang/String;"))
                        "Landroid/content/Intent;" "setClassName"
                        "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;"
                        (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "packageName"
                          "Ljava/lang/String;")
                        (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name"
                          "Ljava/lang/String;")) "Landroid/content/Intent;" "addFlags"
                      "(I)Landroid/content/Intent;"
                      (dex-sget "Landroid/content/Intent;" "FLAG_ACTIVITY_NEW_TASK" "I"))))
        (dex-invoke-static :self "launch"
          "(Landroid/content/pm/ActivityInfo;Landroid/content/Intent;Landroid/app/Activity;ILandroid/os/Bundle;Ljava/lang/Object;Z)V"
          info intent 0 -1 0 0 0))))
  (:method "launch"
      "(Landroid/content/pm/ActivityInfo;Landroid/content/Intent;Landroid/app/Activity;ILandroid/os/Bundle;Ljava/lang/Object;Z)V"
      (info intent caller request-code saved last-non-config relaunch) (:private :static)
    (let ((class-name (if (dex-if-nez (dex-iget-object info "Landroid/content/pm/ActivityInfo;"
                                        "targetActivity" "Ljava/lang/String;"))
                        (dex-iget-object info "Landroid/content/pm/ActivityInfo;" "targetActivity"
                          "Ljava/lang/String;")
                        (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name"
                          "Ljava/lang/String;"))))
      (dex-invoke-static "Lsnx/android/Device;" "rotate" "(I)V"
        (dex-iget info "Landroid/content/pm/ActivityInfo;" "screenOrientation" "I"))
      (let ((activity 0))
        (dex-try
          (setq activity (dex-invoke-virtual
                           (dex-invoke-static "Lsnx/android/app/App;" "factory"
                             "()Landroid/app/AppComponentFactory;") "Landroid/app/AppComponentFactory;"
                           "instantiateActivity"
                           "(Ljava/lang/ClassLoader;Ljava/lang/String;Landroid/content/Intent;)Landroid/app/Activity;"
                           (dex-invoke-static "Lsnx/android/app/App;" "classLoader"
                             "()Ljava/lang/ClassLoader;") class-name intent))
          (:catch ("Ljava/lang/ReflectiveOperationException;") e
            (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                         (java-string "Unable to instantiate activity " ("Ljava/lang/String;" class-name)) e))))
        (let ((previous (if (dex-if-nez relaunch)
                          0
                          (dex-invoke-static :self "top" "()Lsnx/android/app/Activities$Record;"))))
          (when (and
                  (dex-if-nez previous)
                  (not (dex-if-nez (dex-invoke-virtual
                                     (dex-invoke-virtual previous "Lsnx/android/app/Activities$Record;"
                                       "activity" "()Landroid/app/Activity;") "Landroid/app/Activity;"
                                     "isFinishing" "()Z"))))
            (dex-invoke-virtual
              (dex-invoke-virtual previous "Lsnx/android/app/Activities$Record;" "activity"
                "()Landroid/app/Activity;") "Landroid/app/Activity;" "performPause" "()V"))
          (let ((base (dex-invoke-static "Lsnx/android/app/App;" "context" "(I)Lsnx/android/app/ContextImpl;"
                        (dex-invoke-virtual info "Landroid/content/pm/ActivityInfo;" "getThemeResource" "()I"))))
            (dex-invoke-virtual activity "Landroid/app/Activity;" "attach"
              "(Landroid/content/Context;Landroid/app/Application;Landroid/content/Intent;Landroid/content/pm/ActivityInfo;Landroid/view/WindowManager;Ljava/lang/Object;)V"
              base (dex-invoke-static "Lsnx/android/app/App;" "application" "()Landroid/app/Application;")
              intent info
              (java-new "Lsnx/android/app/WindowManagerImpl;" "(Landroid/content/Context;)V" activity)
              last-non-config)
            (dex-invoke-virtual base "Lsnx/android/app/ContextImpl;" "setOuter" "(Landroid/content/Context;)V"
              activity)
            (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
              "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
              (java-new "Lsnx/android/app/Activities$Record;"
                "(Landroid/app/Activity;Landroid/app/Activity;I)V" activity caller request-code))
            (dex-invoke-virtual activity "Landroid/app/Activity;" "performCreate" "(Landroid/os/Bundle;)V"
              saved)
            (dex-invoke-virtual activity "Landroid/app/Activity;" "performStart" "()V")
            (when (dex-if-nez saved)
              (dex-invoke-virtual activity "Landroid/app/Activity;" "performRestoreInstanceState"
                "(Landroid/os/Bundle;)V" saved))
            (dex-invoke-virtual activity "Landroid/app/Activity;" "performPostCreate" "(Landroid/os/Bundle;)V"
              saved)
            (dex-invoke-virtual activity "Landroid/app/Activity;" "performResume" "()V")
            (dex-invoke-virtual activity "Landroid/app/Activity;" "makeVisible" "()V")
            (when (and
                    (dex-if-nez previous)
                    (not (dex-if-nez (dex-invoke-virtual
                                       (dex-invoke-virtual previous "Lsnx/android/app/Activities$Record;"
                                         "activity" "()Landroid/app/Activity;") "Landroid/app/Activity;"
                                       "isFinishing" "()Z"))))
              (progn
                (dex-invoke-virtual
                  (dex-invoke-virtual previous "Lsnx/android/app/Activities$Record;" "activity"
                    "()Landroid/app/Activity;") "Landroid/app/Activity;" "performSaveInstanceState"
                  "(Landroid/os/Bundle;)V" (java-new "Landroid/os/Bundle;" "()V"))
                (dex-invoke-virtual
                  (dex-invoke-virtual previous "Lsnx/android/app/Activities$Record;" "activity"
                    "()Landroid/app/Activity;") "Landroid/app/Activity;" "performStop" "()V"))))))))
  (:method "finish" "(Landroid/app/Activity;)V" (activity) (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$finish$3" "(Landroid/app/Activity;)V") activity)))
  (:method "finishAll" "()V" () (:public :static)
    (let* ((i (dex-sub-int
                (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                  "Ljava/util/ArrayList;" "size" "()I") 1)))
      (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
        (dex-invoke-virtual
          (dex-invoke-virtual
            (dex-check-cast "Lsnx/android/app/Activities$Record;"
              (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
            "Lsnx/android/app/Activities$Record;" "activity" "()Landroid/app/Activity;")
          "Landroid/app/Activity;" "finish" "()V"))))
  (:method "remove" "(Landroid/app/Activity;)V" (activity) (:private :static)
    (let ((r (dex-invoke-static :self "record" "(Landroid/app/Activity;)Lsnx/android/app/Activities$Record;"
               activity)))
      (when (dex-if-eqz r) (java-return))
      (let ((was-top (b2i (dex-if-eq r (dex-invoke-static :self "top" "()Lsnx/android/app/Activities$Record;")))))
        (when (dex-if-nez was-top)
          (dex-invoke-virtual activity "Landroid/app/Activity;" "performPause" "()V"))
        (dex-invoke-virtual activity "Landroid/app/Activity;" "performStop" "()V")
        (dex-invoke-virtual activity "Landroid/app/Activity;" "performDestroy" "()V")
        (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "remove" "(Ljava/lang/Object;)Z" r)
        (let ((next (dex-invoke-static :self "top" "()Lsnx/android/app/Activities$Record;")))
          (when (dex-if-eqz next)
            (progn (dex-invoke-static "Lsnx/android/Main;" "exit" "(I)V" 0) (java-return)))
          (when (and
                  (dex-if-eq
                    (dex-invoke-virtual r "Lsnx/android/app/Activities$Record;" "caller"
                      "()Landroid/app/Activity;")
                    (dex-invoke-virtual next "Lsnx/android/app/Activities$Record;" "activity"
                      "()Landroid/app/Activity;"))
                  (dex-if-gez (dex-invoke-virtual r "Lsnx/android/app/Activities$Record;" "requestCode" "()I")))
            (dex-invoke-virtual
              (dex-invoke-virtual next "Lsnx/android/app/Activities$Record;" "activity"
                "()Landroid/app/Activity;") "Landroid/app/Activity;" "performActivityResult"
              "(IILandroid/content/Intent;)V"
              (dex-invoke-virtual r "Lsnx/android/app/Activities$Record;" "requestCode" "()I")
              (dex-invoke-virtual activity "Landroid/app/Activity;" "resultCode" "()I")
              (dex-invoke-virtual activity "Landroid/app/Activity;" "resultData" "()Landroid/content/Intent;")))
          (when (dex-if-nez was-top)
            (if (dex-if-nez (dex-invoke-interface (dex-sget-object :self "relaunchPending" "Ljava/util/Set;")
                              "Ljava/util/Set;" "remove" "(Ljava/lang/Object;)Z"
                              (dex-invoke-virtual next "Lsnx/android/app/Activities$Record;" "activity"
                                "()Landroid/app/Activity;")))
              (dex-invoke-static :self "recreate" "(Landroid/app/Activity;)V"
                (dex-invoke-virtual next "Lsnx/android/app/Activities$Record;" "activity"
                  "()Landroid/app/Activity;"))
              (progn
                (dex-invoke-virtual
                  (dex-invoke-virtual next "Lsnx/android/app/Activities$Record;" "activity"
                    "()Landroid/app/Activity;") "Landroid/app/Activity;" "performStart" "()V")
                (dex-invoke-virtual
                  (dex-invoke-virtual next "Lsnx/android/app/Activities$Record;" "activity"
                    "()Landroid/app/Activity;") "Landroid/app/Activity;" "performResume" "()V"))))))))
  (:method "configurationChanged" "(Landroid/content/res/Configuration;)V" (config) (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$configurationChanged$4" "(Landroid/content/res/Configuration;)V") config)))
  (:method "recreate" "(Landroid/app/Activity;)V" (activity) (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$recreate$5" "(Landroid/app/Activity;)V") activity)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "stack" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-sput-object :self "relaunchPending" "Ljava/util/Set;"
      (dex-invoke-static "Ljava/util/Collections;" "newSetFromMap" "(Ljava/util/Map;)Ljava/util/Set;"
        (java-new "Ljava/util/IdentityHashMap;" "()V")))
    (dex-sput-object :self "main" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))
    (dex-sput-object :self "PICKERS" "Ljava/util/Set;"
      (dex-invoke-static "Ljava/util/Set;" "of"
        "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Set;"
        (dex-sget-object "Landroid/content/Intent;" "ACTION_OPEN_DOCUMENT" "Ljava/lang/String;")
        (dex-sget-object "Landroid/content/Intent;" "ACTION_OPEN_DOCUMENT_TREE" "Ljava/lang/String;")
        (dex-sget-object "Landroid/content/Intent;" "ACTION_CREATE_DOCUMENT" "Ljava/lang/String;")
        (dex-sget-object "Landroid/content/Intent;" "ACTION_GET_CONTENT" "Ljava/lang/String;")
        (dex-sget-object "Landroid/content/Intent;" "ACTION_PICK" "Ljava/lang/String;"))))
  (:method "lambda$start$0" "(Landroid/app/Activity;ILandroid/content/Intent;)V" (caller request-code result)
      (:private :static :synthetic)
    (dex-invoke-virtual caller "Landroid/app/Activity;" "performActivityResult"
      "(IILandroid/content/Intent;)V" request-code
      (if (dex-if-nez result)
        (dex-sget "Landroid/app/Activity;" "RESULT_OK" "I")
        (dex-sget "Landroid/app/Activity;" "RESULT_CANCELED" "I")) result))
  (:method "lambda$start$1" "(Landroid/app/Activity;I)V" (caller request-code) (:private :static :synthetic)
    (dex-invoke-virtual caller "Landroid/app/Activity;" "performActivityResult"
      "(IILandroid/content/Intent;)V" request-code (dex-sget "Landroid/app/Activity;" "RESULT_CANCELED" "I") 0))
  (:method "lambda$start$2"
      "(Landroid/content/pm/ActivityInfo;Landroid/content/Intent;Landroid/app/Activity;I)V"
      (info intent caller request-code) (:private :static :synthetic)
    (dex-invoke-static :self "launch"
      "(Landroid/content/pm/ActivityInfo;Landroid/content/Intent;Landroid/app/Activity;ILandroid/os/Bundle;Ljava/lang/Object;Z)V"
      info intent caller request-code 0 0 0))
  (:method "lambda$finish$3" "(Landroid/app/Activity;)V" (activity) (:private :static :synthetic)
    (dex-invoke-static :self "remove" "(Landroid/app/Activity;)V" activity))
  (:method "lambda$configurationChanged$4" "(Landroid/content/res/Configuration;)V" (config)
      (:private :static :synthetic)
    (let ((app (dex-invoke-static "Lsnx/android/app/App;" "application" "()Landroid/app/Application;")))
      (when (dex-if-nez app)
        (dex-invoke-virtual app "Landroid/app/Application;" "onConfigurationChanged"
          "(Landroid/content/res/Configuration;)V"
          (java-new "Landroid/content/res/Configuration;" "(Landroid/content/res/Configuration;)V" config)))
      (java-for-each (r "Ljava/util/ArrayList;"
                       (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                         (dex-sget-object :self "stack" "Ljava/util/ArrayList;"))
                       :as "Lsnx/android/app/Activities$Record;" :by dex-invoke-virtual)
        (let ((a (dex-invoke-virtual r "Lsnx/android/app/Activities$Record;" "activity"
                   "()Landroid/app/Activity;")))
          (when (dex-if-nez (dex-invoke-virtual a "Landroid/app/Activity;" "isFinishing" "()Z"))
            (return-from continue))
          (let ((old (dex-invoke-virtual a "Landroid/app/Activity;" "appliedConfiguration"
                       "()Landroid/content/res/Configuration;")))
            (let ((diff (dex-invoke-virtual old "Landroid/content/res/Configuration;" "diff"
                          "(Landroid/content/res/Configuration;)I" config)))
              (when (dex-if-eqz diff) (return-from continue))
              (if (dex-if-eqz (dex-and-int diff (dex-not-int (dex-iget
                                                               (dex-invoke-virtual a "Landroid/app/Activity;"
                                                                 "activityInfo"
                                                                 "()Landroid/content/pm/ActivityInfo;")
                                                               "Landroid/content/pm/ActivityInfo;"
                                                               "configChanges" "I"))))
                (progn
                  (dex-invoke-virtual a "Landroid/app/Activity;" "applyConfiguration"
                    "(Landroid/content/res/Configuration;)V" config)
                  (dex-invoke-virtual a "Landroid/app/Activity;" "onConfigurationChanged"
                    "(Landroid/content/res/Configuration;)V"
                    (java-new "Landroid/content/res/Configuration;" "(Landroid/content/res/Configuration;)V"
                      config))
                  (let ((decor (dex-invoke-virtual
                                 (dex-invoke-virtual a "Landroid/app/Activity;" "getWindow"
                                   "()Landroid/view/Window;") "Landroid/view/Window;" "peekDecorView"
                                 "()Landroid/view/View;")))
                    (when (dex-if-nez decor)
                      (dex-invoke-virtual decor "Landroid/view/View;" "dispatchConfigurationChanged"
                        "(Landroid/content/res/Configuration;)V"
                        (java-new "Landroid/content/res/Configuration;"
                          "(Landroid/content/res/Configuration;)V" config)))))
                (if (dex-if-eq r (dex-invoke-static :self "top" "()Lsnx/android/app/Activities$Record;"))
                  (progn
                    (dex-invoke-virtual a "Landroid/app/Activity;" "applyConfiguration"
                      "(Landroid/content/res/Configuration;)V" config)
                    (dex-invoke-static :self "recreate" "(Landroid/app/Activity;)V" a))
                  (dex-invoke-interface (dex-sget-object :self "relaunchPending" "Ljava/util/Set;")
                    "Ljava/util/Set;" "add" "(Ljava/lang/Object;)Z" a)))))))))
  (:method "lambda$recreate$5" "(Landroid/app/Activity;)V" (activity) (:private :static :synthetic)
    (let ((r (dex-invoke-static :self "record" "(Landroid/app/Activity;)Lsnx/android/app/Activities$Record;"
               activity)))
      (when (dex-if-eqz r) (java-return))
      (dex-invoke-interface (dex-sget-object :self "relaunchPending" "Ljava/util/Set;") "Ljava/util/Set;"
        "remove" "(Ljava/lang/Object;)Z" activity)
      (dex-invoke-virtual activity "Landroid/app/Activity;" "setChangingConfigurations" "(Z)V" 1)
      (let ((state (java-new "Landroid/os/Bundle;" "()V")))
        (if (not (dex-if-nez (dex-invoke-virtual activity "Landroid/app/Activity;" "stoppedState" "()Z")))
          (progn
            (when (dex-if-nez (dex-invoke-virtual activity "Landroid/app/Activity;" "isResumed" "()Z"))
              (dex-invoke-virtual activity "Landroid/app/Activity;" "performPause" "()V"))
            (dex-invoke-virtual activity "Landroid/app/Activity;" "performSaveInstanceState"
              "(Landroid/os/Bundle;)V" state)
            (dex-invoke-virtual activity "Landroid/app/Activity;" "performStop" "()V"))
          (dex-invoke-virtual activity "Landroid/app/Activity;" "performSaveInstanceState"
            "(Landroid/os/Bundle;)V" state))
        (let ((retained (dex-invoke-virtual activity "Landroid/app/Activity;"
                          "onRetainNonConfigurationInstance" "()Ljava/lang/Object;")))
          (dex-invoke-virtual activity "Landroid/app/Activity;" "performDestroy" "()V")
          (let ((index (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "indexOf" "(Ljava/lang/Object;)I" r)))
            (dex-check-cast "Lsnx/android/app/Activities$Record;"
              (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                "Ljava/util/ArrayList;" "remove" "(I)Ljava/lang/Object;" index))
            (dex-invoke-static :self "launch"
              "(Landroid/content/pm/ActivityInfo;Landroid/content/Intent;Landroid/app/Activity;ILandroid/os/Bundle;Ljava/lang/Object;Z)V"
              (dex-invoke-virtual
                (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                "Lsnx/android/app/Package;" "activity" "(Ljava/lang/String;)Landroid/content/pm/ActivityInfo;"
                (dex-invoke-virtual
                  (dex-invoke-virtual activity "Landroid/app/Activity;" "getComponentName"
                    "()Landroid/content/ComponentName;") "Landroid/content/ComponentName;" "getClassName"
                  "()Ljava/lang/String;"))
              (dex-invoke-virtual activity "Landroid/app/Activity;" "getIntent" "()Landroid/content/Intent;")
              (dex-invoke-virtual r "Lsnx/android/app/Activities$Record;" "caller" "()Landroid/app/Activity;")
              (dex-invoke-virtual r "Lsnx/android/app/Activities$Record;" "requestCode" "()I") state retained
              1)
            (let ((made (dex-check-cast "Lsnx/android/app/Activities$Record;"
                          (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                            "Ljava/util/ArrayList;" "remove" "(I)Ljava/lang/Object;"
                            (dex-sub-int
                              (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                                "Ljava/util/ArrayList;" "size" "()I") 1)))))
              (dex-invoke-virtual (dex-sget-object :self "stack" "Ljava/util/ArrayList;")
                "Ljava/util/ArrayList;" "add" "(ILjava/lang/Object;)V" index made))))))))
(java-class "Lsnx/android/app/Activities$Record;"
  (:super "Ljava/lang/Record;" :access (:private :static :final) :source "snx/android/app/Activities.java"
    :outer "Lsnx/android/app/Activities;")
  (:field "activity" "Landroid/app/Activity;" (:private :final))
  (:field "caller" "Landroid/app/Activity;" (:private :final))
  (:field "requestCode" "I" (:private :final))
  (:method "<init>" "(Landroid/app/Activity;Landroid/app/Activity;I)V" (activity caller request-code)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Record;" "<init>" "()V")))
(java-class "Lsnx/android/app/App;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/app/App.java")
  (:field "loader" "Ljava/lang/ClassLoader;" (:private :static))
  (:field "factory" "Landroid/app/AppComponentFactory;" (:private :static))
  (:field "resources" "Landroid/content/res/Resources;" (:private :static))
  (:field "application" "Landroid/app/Application;" (:private :static))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "set" "(Ljava/lang/ClassLoader;Landroid/app/AppComponentFactory;Landroid/content/res/Resources;)V"
      (l f r) (:public :static)
    (dex-sput-object :self "loader" "Ljava/lang/ClassLoader;" l)
    (dex-sput-object :self "factory" "Landroid/app/AppComponentFactory;" f)
    (dex-sput-object :self "resources" "Landroid/content/res/Resources;" r))
  (:method "setApplication" "(Landroid/app/Application;)V" (a) (:public :static)
    (dex-sput-object :self "application" "Landroid/app/Application;" a))
  (:method "classLoader" "()Ljava/lang/ClassLoader;" () (:public :static)
    (java-return (dex-sget-object :self "loader" "Ljava/lang/ClassLoader;")))
  (:method "factory" "()Landroid/app/AppComponentFactory;" () (:public :static)
    (java-return (dex-sget-object :self "factory" "Landroid/app/AppComponentFactory;")))
  (:method "resources" "()Landroid/content/res/Resources;" () (:public :static)
    (java-return (dex-sget-object :self "resources" "Landroid/content/res/Resources;")))
  (:method "application" "()Landroid/app/Application;" () (:public :static)
    (java-return (dex-sget-object :self "application" "Landroid/app/Application;")))
  (:method "context" "(I)Lsnx/android/app/ContextImpl;" (theme) (:static)
    (let ((c (java-new "Lsnx/android/app/ContextImpl;" "(Landroid/content/res/Resources;Z)V"
               (dex-sget-object :self "resources" "Landroid/content/res/Resources;") 0)))
      (when (dex-if-nez theme) (dex-invoke-virtual c "Lsnx/android/app/ContextImpl;" "setTheme" "(I)V" theme))
      (java-return c)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "factory" "Landroid/app/AppComponentFactory;"
      (dex-sget-object "Landroid/app/AppComponentFactory;" "DEFAULT" "Landroid/app/AppComponentFactory;"))))
(java-class "Lsnx/android/app/Broadcasts;"
  (:super "Ljava/lang/Object;" :access (:final) :source "snx/android/app/Broadcasts.java")
  (:field "registered" "Ljava/util/ArrayList;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "register"
      "(Landroid/content/Context;Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Landroid/os/Handler;)Landroid/content/Intent;"
      (context receiver filter scheduler) (:static)
    (when (dex-if-eqz receiver)
      (java-return (dex-invoke-static :self "sticky"
                     "(Landroid/content/IntentFilter;)Landroid/content/Intent;" filter)))
    (let ((h (if (dex-if-nez scheduler)
               scheduler
               (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                 (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))))
      (let ((%monitor-1 (dex-sget-object :self "registered" "Ljava/util/ArrayList;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (dex-invoke-virtual (dex-sget-object :self "registered" "Ljava/util/ArrayList;")
            "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
            (java-new "Lsnx/android/app/Broadcasts$Registered;"
              "(Landroid/content/Context;Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Landroid/os/Handler;)V"
              context receiver filter h))
          (dex-monitor-exit %monitor-1)))
      (java-return (dex-invoke-static :self "sticky"
                     "(Landroid/content/IntentFilter;)Landroid/content/Intent;" filter))))
  (:method "sticky" "(Landroid/content/IntentFilter;)Landroid/content/Intent;" (filter) (:static)
    (when (not (dex-if-nez (dex-invoke-virtual filter "Landroid/content/IntentFilter;" "hasAction"
                             "(Ljava/lang/String;)Z"
                             (dex-sget-object "Landroid/content/Intent;" "ACTION_BATTERY_CHANGED"
                               "Ljava/lang/String;"))))
      (java-return 0))
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual
                           (dex-invoke-virtual
                             (java-new "Landroid/content/Intent;" "(Ljava/lang/String;)V"
                               (dex-sget-object "Landroid/content/Intent;" "ACTION_BATTERY_CHANGED"
                                 "Ljava/lang/String;")) "Landroid/content/Intent;" "putExtra"
                             "(Ljava/lang/String;I)Landroid/content/Intent;" (dex-const-string "level") 100)
                           "Landroid/content/Intent;" "putExtra"
                           "(Ljava/lang/String;I)Landroid/content/Intent;" (dex-const-string "scale") 100)
                         "Landroid/content/Intent;" "putExtra" "(Ljava/lang/String;I)Landroid/content/Intent;"
                         (dex-const-string "status") 5) "Landroid/content/Intent;" "putExtra"
                       "(Ljava/lang/String;I)Landroid/content/Intent;" (dex-const-string "plugged") 1)
                     "Landroid/content/Intent;" "putExtra" "(Ljava/lang/String;Z)Landroid/content/Intent;"
                     (dex-const-string "present") 1) "Landroid/content/Intent;" "putExtra"
                   "(Ljava/lang/String;I)Landroid/content/Intent;" (dex-const-string "health") 2)))
  (:method "unregister" "(Landroid/content/BroadcastReceiver;)V" (receiver) (:static)
    (let ((%monitor-1 (dex-sget-object :self "registered" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (when (not (dex-if-nez (dex-invoke-virtual
                                 (dex-sget-object :self "registered" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "removeIf" "(Ljava/util/function/Predicate;)Z"
                                 (dex-invoke-custom "Ljava/util/function/Predicate;" "test"
                                   "(Ljava/lang/Object;)Z"
                                   (:invoke-static :self "lambda$unregister$0"
                                     "(Landroid/content/BroadcastReceiver;Lsnx/android/app/Broadcasts$Registered;)Z")
                                   receiver))))
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (java-string "Receiver not registered: " ("Ljava/lang/Object;" receiver)))))
        (dex-monitor-exit %monitor-1))))
  (:method "matches" "(Landroid/content/IntentFilter;Landroid/content/Intent;)Z" (f intent) (:private :static)
    (when (not (dex-if-nez (dex-invoke-virtual f "Landroid/content/IntentFilter;" "matchAction"
                             "(Ljava/lang/String;)Z"
                             (dex-invoke-virtual intent "Landroid/content/Intent;" "getAction"
                               "()Ljava/lang/String;"))))
      (java-return 0))
    (when (dex-if-nez (dex-invoke-virtual intent "Landroid/content/Intent;" "getCategories"
                        "()Ljava/util/Set;"))
      (java-for-each (c "Ljava/util/Set;"
                       (dex-invoke-virtual intent "Landroid/content/Intent;" "getCategories"
                         "()Ljava/util/Set;") :as "Ljava/lang/String;")
        (when (not (dex-if-nez (dex-invoke-virtual f "Landroid/content/IntentFilter;" "hasCategory"
                                 "(Ljava/lang/String;)Z" c)))
          (java-return 0))))
    (java-return 1))
  (:method "send" "(Landroid/content/Intent;)V" (intent) (:static)
    (let ((targets (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((%monitor-1 (dex-sget-object :self "registered" "Ljava/util/ArrayList;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (java-for-each (r "Ljava/util/ArrayList;"
                           (dex-sget-object :self "registered" "Ljava/util/ArrayList;")
                           :as "Lsnx/android/app/Broadcasts$Registered;" :by dex-invoke-virtual)
            (when (and
                    (dex-if-eqz (dex-invoke-virtual intent "Landroid/content/Intent;" "getComponent"
                                  "()Landroid/content/ComponentName;"))
                    (dex-if-nez (dex-invoke-static :self "matches"
                                  "(Landroid/content/IntentFilter;Landroid/content/Intent;)Z"
                                  (dex-invoke-virtual r "Lsnx/android/app/Broadcasts$Registered;" "filter"
                                    "()Landroid/content/IntentFilter;") intent)))
              (dex-invoke-virtual targets "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" r)))
          (dex-monitor-exit %monitor-1)))
      (java-for-each (r-2 "Ljava/util/ArrayList;" targets :as "Lsnx/android/app/Broadcasts$Registered;"
                       :by dex-invoke-virtual)
        (dex-invoke-virtual
          (dex-invoke-virtual r-2 "Lsnx/android/app/Broadcasts$Registered;" "handler" "()Landroid/os/Handler;")
          "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-static :self "lambda$send$1"
              "(Lsnx/android/app/Broadcasts$Registered;Landroid/content/Intent;)V") r-2 intent)))
      (let ((main (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                    (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
        (java-for-each (ri "Ljava/util/List;"
                         (dex-invoke-virtual
                           (dex-invoke-static "Lsnx/android/app/PackageManagerImpl;" "get"
                             "()Lsnx/android/app/PackageManagerImpl;") "Lsnx/android/app/PackageManagerImpl;"
                           "queryBroadcastReceivers" "(Landroid/content/Intent;I)Ljava/util/List;" intent 0)
                         :as "Landroid/content/pm/ResolveInfo;")
          (let ((info (dex-iget-object ri "Landroid/content/pm/ResolveInfo;" "activityInfo"
                        "Landroid/content/pm/ActivityInfo;")))
            (dex-invoke-virtual main "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
              (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                (:invoke-static :self "lambda$send$2"
                  "(Landroid/content/pm/ActivityInfo;Landroid/content/Intent;)V") info intent)))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "registered" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "lambda$unregister$0"
      "(Landroid/content/BroadcastReceiver;Lsnx/android/app/Broadcasts$Registered;)Z" (receiver r)
      (:private :static :synthetic)
    (java-return (b2i (dex-if-eq
                        (dex-invoke-virtual r "Lsnx/android/app/Broadcasts$Registered;" "receiver"
                          "()Landroid/content/BroadcastReceiver;") receiver))))
  (:method "lambda$send$1" "(Lsnx/android/app/Broadcasts$Registered;Landroid/content/Intent;)V" (r intent)
      (:private :static :synthetic)
    (dex-invoke-virtual
      (dex-invoke-virtual r "Lsnx/android/app/Broadcasts$Registered;" "receiver"
        "()Landroid/content/BroadcastReceiver;") "Landroid/content/BroadcastReceiver;" "onReceive"
      "(Landroid/content/Context;Landroid/content/Intent;)V"
      (dex-invoke-virtual r "Lsnx/android/app/Broadcasts$Registered;" "context" "()Landroid/content/Context;")
      intent))
  (:method "lambda$send$2" "(Landroid/content/pm/ActivityInfo;Landroid/content/Intent;)V" (info intent)
      (:private :static :synthetic)
    (let ((receiver 0))
      (dex-try
        (setq receiver (dex-invoke-virtual
                         (dex-invoke-static "Lsnx/android/app/App;" "factory"
                           "()Landroid/app/AppComponentFactory;") "Landroid/app/AppComponentFactory;"
                         "instantiateReceiver"
                         "(Ljava/lang/ClassLoader;Ljava/lang/String;Landroid/content/Intent;)Landroid/content/BroadcastReceiver;"
                         (dex-invoke-static "Lsnx/android/app/App;" "classLoader" "()Ljava/lang/ClassLoader;")
                         (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name"
                           "Ljava/lang/String;") intent))
        (:catch ("Ljava/lang/ReflectiveOperationException;") e
          (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                       (java-string "Unable to instantiate receiver "
                         ("Ljava/lang/String;" (dex-iget-object info "Landroid/content/pm/PackageItemInfo;"
                                                 "name" "Ljava/lang/String;"))) e))))
      (dex-invoke-virtual receiver "Landroid/content/BroadcastReceiver;" "setPendingResult"
        "(Landroid/content/BroadcastReceiver$PendingResult;)V"
        (java-new "Landroid/content/BroadcastReceiver$PendingResult;" "()V"))
      (dex-invoke-virtual receiver "Landroid/content/BroadcastReceiver;" "onReceive"
        "(Landroid/content/Context;Landroid/content/Intent;)V"
        (dex-invoke-static "Lsnx/android/app/App;" "application" "()Landroid/app/Application;") intent))))
(java-class "Lsnx/android/app/Broadcasts$Registered;"
  (:super "Ljava/lang/Record;" :access (:private :static :final) :source "snx/android/app/Broadcasts.java"
    :outer "Lsnx/android/app/Broadcasts;")
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "receiver" "Landroid/content/BroadcastReceiver;" (:private :final))
  (:field "filter" "Landroid/content/IntentFilter;" (:private :final))
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:method "<init>"
      "(Landroid/content/Context;Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Landroid/os/Handler;)V"
      (context receiver filter handler) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Record;" "<init>" "()V")))
(java-class "Lsnx/android/app/ContentResolverImpl;"
  (:super "Landroid/content/ContentResolver;" :access (:final)
    :source "snx/android/app/ContentResolverImpl.java")
  (:field "instance" "Lsnx/android/app/ContentResolverImpl;" (:private :static))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Landroid/content/ContentResolver;" "<init>" "(Landroid/content/Context;)V"
      (dex-invoke-static "Lsnx/android/app/App;" "application" "()Landroid/app/Application;")))
  (:method "get" "()Lsnx/android/app/ContentResolverImpl;" () (:static :synchronized)
    (when (dex-if-eqz (dex-sget-object :self "instance" :self))
      (dex-sput-object :self "instance" :self (java-new :self "()V")))
    (java-return (dex-sget-object :self "instance" :self)))
  (:method "provider" "(Ljava/lang/String;)Landroid/content/ContentProvider;" (authority) (:protected)
    (java-return (dex-invoke-static "Lsnx/android/app/Providers;" "get"
                   "(Ljava/lang/String;)Landroid/content/ContentProvider;" authority))))
(java-class "Lsnx/android/app/ContextImpl;"
  (:super "Landroid/content/Context;" :access (:public :final) :source "snx/android/app/ContextImpl.java")
  (:field "preferences" "Ljava/util/HashMap;" (:private :static :final))
  (:field "resources" "Landroid/content/res/Resources;" (:private :final))
  (:field "deviceProtected" "Z" (:private :final))
  (:field "outer" "Landroid/content/Context;" (:private))
  (:field "themeResource" "I" (:private))
  (:field "theme" "Landroid/content/res/Resources$Theme;" (:private))
  (:field "services" "Ljava/util/HashMap;" (:private :final))
  (:field "display" "Landroid/view/Display;" (:private))
  (:method "<init>" "(Landroid/content/res/Resources;Z)V" (resources device-protected) (:public :constructor)
    (dex-invoke-direct this "Landroid/content/Context;" "<init>" "()V")
    (java-set-field "services" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "display" "Landroid/view/Display;"
      (dex-sget-object "Landroid/view/Display;" "DEFAULT" "Landroid/view/Display;"))
    (java-set-field "resources" "Landroid/content/res/Resources;" resources)
    (java-set-field "deviceProtected" "Z" device-protected))
  (:method "setOuter" "(Landroid/content/Context;)V" (outer) (:public)
    (java-set-field "outer" "Landroid/content/Context;" outer))
  (:method "outer" "()Landroid/content/Context;" () ()
    (java-return (if (dex-if-nez (java-field "outer" "Landroid/content/Context;"))
                   (java-field "outer" "Landroid/content/Context;")
                   this)))
  (:method "getAssets" "()Landroid/content/res/AssetManager;" () (:public)
    (java-return (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getAssets" "()Landroid/content/res/AssetManager;")))
  (:method "getResources" "()Landroid/content/res/Resources;" () (:public)
    (java-return (java-field "resources" "Landroid/content/res/Resources;")))
  (:method "getPackageManager" "()Landroid/content/pm/PackageManager;" () (:public)
    (java-return (dex-invoke-static "Lsnx/android/app/PackageManagerImpl;" "get"
                   "()Lsnx/android/app/PackageManagerImpl;")))
  (:method "getContentResolver" "()Landroid/content/ContentResolver;" () (:public)
    (java-return (dex-invoke-static "Lsnx/android/app/ContentResolverImpl;" "get"
                   "()Lsnx/android/app/ContentResolverImpl;")))
  (:method "getMainLooper" "()Landroid/os/Looper;" () (:public)
    (java-return (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))
  (:method "getApplicationContext" "()Landroid/content/Context;" () (:public)
    (java-return (dex-invoke-static "Lsnx/android/app/App;" "application" "()Landroid/app/Application;")))
  (:method "setTheme" "(I)V" (resid) (:public)
    (when (and
            (dex-if-eq (java-field "themeResource" "I") resid)
            (dex-if-nez (java-field "theme" "Landroid/content/res/Resources$Theme;")))
      (java-return))
    (java-set-field "themeResource" "I" resid)
    (java-set-field "theme" "Landroid/content/res/Resources$Theme;" 0))
  (:method "getTheme" "()Landroid/content/res/Resources$Theme;" () (:public)
    (when (dex-if-eqz (java-field "theme" "Landroid/content/res/Resources$Theme;"))
      (progn
        (java-set-field "theme" "Landroid/content/res/Resources$Theme;"
          (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
            "Landroid/content/res/Resources;" "newTheme" "()Landroid/content/res/Resources$Theme;"))
        (when (dex-if-nez (java-field "themeResource" "I"))
          (dex-invoke-virtual (java-field "theme" "Landroid/content/res/Resources$Theme;")
            "Landroid/content/res/Resources$Theme;" "applyStyle" "(IZ)V" (java-field "themeResource" "I") 1))))
    (java-return (java-field "theme" "Landroid/content/res/Resources$Theme;")))
  (:method "getClassLoader" "()Ljava/lang/ClassLoader;" () (:public)
    (java-return (dex-invoke-static "Lsnx/android/app/App;" "classLoader" "()Ljava/lang/ClassLoader;")))
  (:method "getPackageName" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual
                   (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                   "Lsnx/android/app/Package;" "name" "()Ljava/lang/String;")))
  (:method "getApplicationInfo" "()Landroid/content/pm/ApplicationInfo;" () (:public)
    (java-return (dex-iget-object
                   (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                   "Lsnx/android/app/Package;" "application" "Landroid/content/pm/ApplicationInfo;")))
  (:method "getPackageResourcePath" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Lsnx/android/Apk;" "path" "()Ljava/lang/String;")))
  (:method "getPackageCodePath" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Lsnx/android/Apk;" "path" "()Ljava/lang/String;")))
  (:method "dir" "(Ljava/io/File;)Ljava/io/File;" (d) (:private :static)
    (dex-invoke-virtual d "Ljava/io/File;" "mkdirs" "()Z")
    (java-return d))
  (:method "checkName" "(Ljava/lang/String;)V" (name) (:private :static)
    (when (or
            (dex-if-gez (dex-invoke-virtual name "Ljava/lang/String;" "indexOf" "(I)I"
                          (dex-sget-char "Ljava/io/File;" "separatorChar" "C")))
            (dex-if-gez (dex-invoke-virtual name "Ljava/lang/String;" "indexOf" "(I)I" 47)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "File " ("Ljava/lang/String;" name) " contains a path separator")))))
  (:method "getDataDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                   (if (dex-if-nez (java-field "deviceProtected" "Z"))
                     (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                       (dex-invoke-static "Lsnx/android/Main;" "dataRoot" "()Ljava/io/File;")
                       (dex-const-string "de"))
                     (dex-invoke-static "Lsnx/android/Main;" "dataRoot" "()Ljava/io/File;")))))
  (:method "getFilesDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                   (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                     (dex-invoke-virtual this :self "getDataDir" "()Ljava/io/File;")
                     (dex-const-string "files")))))
  (:method "getNoBackupFilesDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                   (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                     (dex-invoke-virtual this :self "getDataDir" "()Ljava/io/File;")
                     (dex-const-string "no_backup")))))
  (:method "getCacheDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                   (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                     (dex-invoke-virtual this :self "getDataDir" "()Ljava/io/File;")
                     (dex-const-string "cache")))))
  (:method "getCodeCacheDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                   (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                     (dex-invoke-virtual this :self "getDataDir" "()Ljava/io/File;")
                     (dex-const-string "code_cache")))))
  (:method "external" "()Ljava/io/File;" () (:private)
    (java-return (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                   (dex-invoke-static "Lsnx/android/Main;" "dataRoot" "()Ljava/io/File;")
                   (dex-const-string "external"))))
  (:method "getExternalFilesDir" "(Ljava/lang/String;)Ljava/io/File;" (type) (:public)
    (java-return (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                   (if (dex-if-nez type)
                     (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                       (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                         (dex-invoke-direct this :self "external" "()Ljava/io/File;")
                         (dex-const-string "files")) type)
                     (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                       (dex-invoke-direct this :self "external" "()Ljava/io/File;") (dex-const-string "files"))))))
  (:method "getExternalFilesDirs" "(Ljava/lang/String;)[Ljava/io/File;" (type) (:public)
    (java-return (java-array "[Ljava/io/File;"
                   (dex-invoke-virtual this :self "getExternalFilesDir" "(Ljava/lang/String;)Ljava/io/File;"
                     type))))
  (:method "getObbDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                   (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                     (dex-invoke-direct this :self "external" "()Ljava/io/File;") (dex-const-string "obb")))))
  (:method "getObbDirs" "()[Ljava/io/File;" () (:public)
    (java-return (java-array "[Ljava/io/File;" (dex-invoke-virtual this :self "getObbDir" "()Ljava/io/File;"))))
  (:method "getExternalCacheDir" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                   (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                     (dex-invoke-direct this :self "external" "()Ljava/io/File;") (dex-const-string "cache")))))
  (:method "getExternalCacheDirs" "()[Ljava/io/File;" () (:public)
    (java-return (java-array "[Ljava/io/File;"
                   (dex-invoke-virtual this :self "getExternalCacheDir" "()Ljava/io/File;"))))
  (:method "getExternalMediaDirs" "()[Ljava/io/File;" () (:public)
    (java-return (java-array "[Ljava/io/File;"
                   (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                     (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                       (dex-invoke-direct this :self "external" "()Ljava/io/File;") (dex-const-string "media"))))))
  (:method "getFileStreamPath" "(Ljava/lang/String;)Ljava/io/File;" (name) (:public)
    (dex-invoke-static :self "checkName" "(Ljava/lang/String;)V" name)
    (java-return (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                   (dex-invoke-virtual this :self "getFilesDir" "()Ljava/io/File;") name)))
  (:method "openFileInput" "(Ljava/lang/String;)Ljava/io/FileInputStream;" (name) (:public)
    (java-return (java-new "Ljava/io/FileInputStream;" "(Ljava/io/File;)V"
                   (dex-invoke-virtual this :self "getFileStreamPath" "(Ljava/lang/String;)Ljava/io/File;"
                     name))))
  (:method "openFileOutput" "(Ljava/lang/String;I)Ljava/io/FileOutputStream;" (name mode) (:public)
    (java-return (java-new "Ljava/io/FileOutputStream;" "(Ljava/io/File;Z)V"
                   (dex-invoke-virtual this :self "getFileStreamPath" "(Ljava/lang/String;)Ljava/io/File;"
                     name) (b2i (dex-if-nez (dex-and-int mode (dex-sget "Landroid/content/Context;"
                                                                "MODE_APPEND" "I")))))))
  (:method "deleteFile" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getFileStreamPath" "(Ljava/lang/String;)Ljava/io/File;"
                     name) "Ljava/io/File;" "delete" "()Z")))
  (:method "fileList" "()[Ljava/lang/String;" () (:public)
    (let ((l (dex-invoke-virtual (dex-invoke-virtual this :self "getFilesDir" "()Ljava/io/File;")
               "Ljava/io/File;" "list" "()[Ljava/lang/String;")))
      (java-return (if (dex-if-nez l) l (dex-new-array "[Ljava/lang/String;" 0)))))
  (:method "getDir" "(Ljava/lang/String;I)Ljava/io/File;" (name mode) (:public)
    (dex-invoke-static :self "checkName" "(Ljava/lang/String;)V" name)
    (java-return (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                   (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                     (dex-invoke-virtual this :self "getDataDir" "()Ljava/io/File;")
                     (java-string "app_" ("Ljava/lang/String;" name))))))
  (:method "preferencesFile" "(Ljava/lang/String;)Ljava/io/File;" (name) (:private)
    (dex-invoke-static :self "checkName" "(Ljava/lang/String;)V" name)
    (java-return (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                   (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                     (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                       (dex-invoke-virtual this :self "getDataDir" "()Ljava/io/File;")
                       (dex-const-string "shared_prefs"))) (java-string ("Ljava/lang/String;" name) ".xml"))))
  (:method "getSharedPreferences" "(Ljava/lang/String;I)Landroid/content/SharedPreferences;" (name mode)
      (:public)
    (let ((f (dex-invoke-direct this :self "preferencesFile" "(Ljava/lang/String;)Ljava/io/File;"
               (if (dex-if-eqz name) (dex-const-string "null") name))))
      (let ((%monitor-1 (dex-sget-object :self "preferences" "Ljava/util/HashMap;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (java-return (dex-check-cast "Lsnx/android/app/SharedPreferencesImpl;"
                         (dex-invoke-virtual (dex-sget-object :self "preferences" "Ljava/util/HashMap;")
                           "Ljava/util/HashMap;" "computeIfAbsent"
                           "(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;"
                           (dex-invoke-virtual f "Ljava/io/File;" "getPath" "()Ljava/lang/String;")
                           (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                             "(Ljava/lang/Object;)Ljava/lang/Object;"
                             (:invoke-static :self "lambda$getSharedPreferences$0"
                               "(Ljava/io/File;Ljava/lang/String;)Lsnx/android/app/SharedPreferencesImpl;") f))))
          (dex-monitor-exit %monitor-1)))))
  (:method "moveSharedPreferencesFrom" "(Landroid/content/Context;Ljava/lang/String;)Z" (source-context name)
      (:public)
    (let ((from (dex-invoke-direct
                  (dex-check-cast
                    :self (dex-invoke-static :self "base"
                            "(Landroid/content/Context;)Landroid/content/Context;" source-context))
                  :self "preferencesFile" "(Ljava/lang/String;)Ljava/io/File;" name)))
      (let ((to (dex-invoke-direct this :self "preferencesFile" "(Ljava/lang/String;)Ljava/io/File;" name)))
        (let ((%monitor-1 (dex-sget-object :self "preferences" "Ljava/util/HashMap;")))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (progn
              (dex-check-cast "Lsnx/android/app/SharedPreferencesImpl;"
                (dex-invoke-virtual (dex-sget-object :self "preferences" "Ljava/util/HashMap;")
                  "Ljava/util/HashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;"
                  (dex-invoke-virtual from "Ljava/io/File;" "getPath" "()Ljava/lang/String;")))
              (dex-check-cast "Lsnx/android/app/SharedPreferencesImpl;"
                (dex-invoke-virtual (dex-sget-object :self "preferences" "Ljava/util/HashMap;")
                  "Ljava/util/HashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;"
                  (dex-invoke-virtual to "Ljava/io/File;" "getPath" "()Ljava/lang/String;"))))
            (dex-monitor-exit %monitor-1)))
        (java-return (b2i (or
                            (not (dex-if-nez (dex-invoke-virtual from "Ljava/io/File;" "exists" "()Z")))
                            (dex-if-nez (dex-invoke-virtual from "Ljava/io/File;" "renameTo"
                                          "(Ljava/io/File;)Z" to))))))))
  (:method "deleteSharedPreferences" "(Ljava/lang/String;)Z" (name) (:public)
    (let ((f (dex-invoke-direct this :self "preferencesFile" "(Ljava/lang/String;)Ljava/io/File;" name)))
      (let ((%monitor-1 (dex-sget-object :self "preferences" "Ljava/util/HashMap;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (dex-check-cast "Lsnx/android/app/SharedPreferencesImpl;"
            (dex-invoke-virtual (dex-sget-object :self "preferences" "Ljava/util/HashMap;")
              "Ljava/util/HashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;"
              (dex-invoke-virtual f "Ljava/io/File;" "getPath" "()Ljava/lang/String;")))
          (dex-monitor-exit %monitor-1)))
      (java-return (b2i (or
                          (not (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "exists" "()Z")))
                          (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "delete" "()Z")))))))
  (:method "base" "(Landroid/content/Context;)Landroid/content/Context;" (c) (:private :static)
    :form
    (let ((w 0))
      (block method
        (java-loop ((java-instance w "Landroid/content/ContextWrapper;" c))
          (setq c (dex-invoke-virtual w "Landroid/content/ContextWrapper;" "getBaseContext"
                    "()Landroid/content/Context;")))
        (java-return c))))
  (:method "getDatabasePath" "(Ljava/lang/String;)Ljava/io/File;" (name) (:public)
    (when (dex-if-eq (dex-invoke-virtual name "Ljava/lang/String;" "charAt" "(I)C" 0)
            (dex-sget-char "Ljava/io/File;" "separatorChar" "C"))
      (java-return (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" name)))
    (dex-invoke-static :self "checkName" "(Ljava/lang/String;)V" name)
    (java-return (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                   (dex-invoke-static :self "dir" "(Ljava/io/File;)Ljava/io/File;"
                     (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                       (dex-invoke-virtual this :self "getDataDir" "()Ljava/io/File;")
                       (dex-const-string "databases"))) name)))
  (:method "openOrCreateDatabase"
      "(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;"
      (name mode factory) (:public)
    (java-return (dex-invoke-virtual this :self "openOrCreateDatabase"
                   "(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;Landroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
                   name mode factory 0)))
  (:method "openOrCreateDatabase"
      "(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;Landroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
      (name mode factory error-handler) (:public)
    (let ((flags (dex-sget "Landroid/database/sqlite/SQLiteDatabase;" "CREATE_IF_NECESSARY" "I")))
      (when (dex-if-nez (dex-and-int mode (dex-sget "Landroid/content/Context;"
                                            "MODE_ENABLE_WRITE_AHEAD_LOGGING" "I")))
        (setq flags (dex-or-int flags (dex-sget "Landroid/database/sqlite/SQLiteDatabase;"
                                        "ENABLE_WRITE_AHEAD_LOGGING" "I"))))
      (java-return (dex-invoke-static "Landroid/database/sqlite/SQLiteDatabase;" "openDatabase"
                     "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;ILandroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
                     (dex-invoke-virtual
                       (dex-invoke-virtual this :self "getDatabasePath" "(Ljava/lang/String;)Ljava/io/File;"
                         name) "Ljava/io/File;" "getPath" "()Ljava/lang/String;") factory flags error-handler))))
  (:method "moveDatabaseFrom" "(Landroid/content/Context;Ljava/lang/String;)Z" (source-context name) (:public)
    (let ((from (dex-invoke-virtual source-context "Landroid/content/Context;" "getDatabasePath"
                  "(Ljava/lang/String;)Ljava/io/File;" name)))
      (java-return (b2i (or
                          (not (dex-if-nez (dex-invoke-virtual from "Ljava/io/File;" "exists" "()Z")))
                          (dex-if-nez (dex-invoke-virtual from "Ljava/io/File;" "renameTo" "(Ljava/io/File;)Z"
                                        (dex-invoke-virtual this :self "getDatabasePath"
                                          "(Ljava/lang/String;)Ljava/io/File;" name))))))))
  (:method "deleteDatabase" "(Ljava/lang/String;)Z" (name) (:public)
    (java-return (dex-invoke-static "Landroid/database/sqlite/SQLiteDatabase;" "deleteDatabase"
                   "(Ljava/io/File;)Z" (dex-invoke-virtual this :self "getDatabasePath"
                                         "(Ljava/lang/String;)Ljava/io/File;" name))))
  (:method "databaseList" "()[Ljava/lang/String;" () (:public)
    (let ((l (dex-invoke-virtual
               (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                 (dex-invoke-virtual this :self "getDataDir" "()Ljava/io/File;")
                 (dex-const-string "databases")) "Ljava/io/File;" "list" "()[Ljava/lang/String;")))
      (java-return (if (dex-if-nez l) l (dex-new-array "[Ljava/lang/String;" 0)))))
  (:method "startActivity" "(Landroid/content/Intent;)V" (intent) (:public)
    (dex-invoke-virtual this :self "startActivity" "(Landroid/content/Intent;Landroid/os/Bundle;)V" intent 0))
  (:method "startActivity" "(Landroid/content/Intent;Landroid/os/Bundle;)V" (intent options) (:public)
    (dex-invoke-static "Lsnx/android/app/Activities;" "start"
      "(Landroid/app/Activity;Landroid/content/Intent;ILandroid/os/Bundle;)V" 0 intent -1 options))
  (:method "startActivities" "([Landroid/content/Intent;)V" (intents) (:public)
    (java-for-each (i "[Landroid/content/Intent;" intents)
      (dex-invoke-virtual this :self "startActivity" "(Landroid/content/Intent;)V" i)))
  (:method "startActivities" "([Landroid/content/Intent;Landroid/os/Bundle;)V" (intents options) (:public)
    (java-for-each (i "[Landroid/content/Intent;" intents)
      (dex-invoke-virtual this :self "startActivity" "(Landroid/content/Intent;Landroid/os/Bundle;)V" i
        options)))
  (:method "startIntentSender" "(Landroid/content/IntentSender;Landroid/content/Intent;III)V"
      (intent fill-in-intent flags-mask flags-values extra-flags) (:public)
    (dex-throw (java-new "Landroid/content/IntentSender$SendIntentException;" "(Ljava/lang/String;)V"
                 (dex-const-string "snx: no intent senders"))))
  (:method "sendBroadcast" "(Landroid/content/Intent;)V" (intent) (:public)
    (dex-invoke-static "Lsnx/android/app/Broadcasts;" "send" "(Landroid/content/Intent;)V" intent))
  (:method "sendBroadcast" "(Landroid/content/Intent;Ljava/lang/String;)V" (intent receiver-permission)
      (:public)
    (dex-invoke-static "Lsnx/android/app/Broadcasts;" "send" "(Landroid/content/Intent;)V" intent))
  (:method "sendOrderedBroadcast" "(Landroid/content/Intent;Ljava/lang/String;)V" (intent receiver-permission)
      (:public)
    (dex-invoke-static "Lsnx/android/app/Broadcasts;" "send" "(Landroid/content/Intent;)V" intent))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;)Landroid/content/Intent;"
      (receiver filter) (:public)
    (java-return (dex-invoke-virtual this :self "registerReceiver"
                   "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;"
                   receiver filter 0 0 0)))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;"
      (receiver filter flags) (:public)
    (java-return (dex-invoke-virtual this :self "registerReceiver"
                   "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;"
                   receiver filter 0 0 flags)))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;)Landroid/content/Intent;"
      (receiver filter broadcast-permission scheduler) (:public)
    (java-return (dex-invoke-virtual this :self "registerReceiver"
                   "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;"
                   receiver filter broadcast-permission scheduler 0)))
  (:method "registerReceiver"
      "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;"
      (receiver filter broadcast-permission scheduler flags) (:public)
    (java-return (dex-invoke-static "Lsnx/android/app/Broadcasts;" "register"
                   "(Landroid/content/Context;Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Landroid/os/Handler;)Landroid/content/Intent;"
                   (dex-invoke-virtual this :self "outer" "()Landroid/content/Context;") receiver filter
                   scheduler)))
  (:method "unregisterReceiver" "(Landroid/content/BroadcastReceiver;)V" (receiver) (:public)
    (dex-invoke-static "Lsnx/android/app/Broadcasts;" "unregister" "(Landroid/content/BroadcastReceiver;)V"
      receiver))
  (:method "startService" "(Landroid/content/Intent;)Landroid/content/ComponentName;" (service) (:public)
    (java-return (dex-invoke-static "Lsnx/android/app/Services;" "start"
                   "(Landroid/content/Intent;)Landroid/content/ComponentName;" service)))
  (:method "startForegroundService" "(Landroid/content/Intent;)Landroid/content/ComponentName;" (service)
      (:public)
    (java-return (dex-invoke-static "Lsnx/android/app/Services;" "start"
                   "(Landroid/content/Intent;)Landroid/content/ComponentName;" service)))
  (:method "stopService" "(Landroid/content/Intent;)Z" (service) (:public)
    (java-return (dex-invoke-static "Lsnx/android/app/Services;" "stop" "(Landroid/content/Intent;)Z" service)))
  (:method "bindService" "(Landroid/content/Intent;Landroid/content/ServiceConnection;I)Z"
      (service conn flags) (:public)
    (java-return (dex-invoke-static "Lsnx/android/app/Services;" "bind"
                   "(Landroid/content/Intent;Landroid/content/ServiceConnection;I)Z" service conn flags)))
  (:method "unbindService" "(Landroid/content/ServiceConnection;)V" (conn) (:public)
    (dex-invoke-static "Lsnx/android/app/Services;" "unbind" "(Landroid/content/ServiceConnection;)V" conn))
  (:method "getSystemService" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public)
    (when (dex-if-eqz name) (java-return 0))
    (let ((%monitor-1 (java-field "services" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let ((s (dex-invoke-virtual (java-field "services" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                   "(Ljava/lang/Object;)Ljava/lang/Object;" name)))
          (when (and
                  (dex-if-eqz s)
                  (dex-if-nez (setq s (dex-invoke-static "Lsnx/android/app/SystemServices;" "make"
                                        "(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/Object;"
                                        (dex-invoke-virtual this :self "outer" "()Landroid/content/Context;")
                                        name))))
            (dex-invoke-virtual (java-field "services" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
              "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name s))
          (java-return s))
        (dex-monitor-exit %monitor-1))))
  (:method "getSystemServiceName" "(Ljava/lang/Class;)Ljava/lang/String;" (service-class) (:public)
    (java-return (dex-invoke-static "Lsnx/android/app/SystemServices;" "name"
                   "(Ljava/lang/Class;)Ljava/lang/String;" service-class)))
  (:method "checkPermission" "(Ljava/lang/String;II)I" (permission pid uid) (:public)
    (java-return (dex-invoke-virtual this :self "checkSelfPermission" "(Ljava/lang/String;)I" permission)))
  (:method "checkCallingOrSelfPermission" "(Ljava/lang/String;)I" (permission) (:public)
    (java-return (dex-invoke-virtual this :self "checkSelfPermission" "(Ljava/lang/String;)I" permission)))
  (:method "checkSelfPermission" "(Ljava/lang/String;)I" (permission) (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual
                                   (dex-iget-object
                                     (dex-invoke-static "Lsnx/android/app/Package;" "get"
                                       "()Lsnx/android/app/Package;") "Lsnx/android/app/Package;"
                                     "permissions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "contains"
                                   "(Ljava/lang/Object;)Z" permission))
                   (dex-sget "Landroid/content/pm/PackageManager;" "PERMISSION_GRANTED" "I")
                   (dex-sget "Landroid/content/pm/PackageManager;" "PERMISSION_DENIED" "I"))))
  (:method "checkCallingPermission" "(Ljava/lang/String;)I" (permission) (:public)
    (java-return (dex-invoke-virtual this :self "checkSelfPermission" "(Ljava/lang/String;)I" permission)))
  (:method "enforceCallingOrSelfPermission" "(Ljava/lang/String;Ljava/lang/String;)V" (permission message)
      (:public)
    (when (dex-if-ne (dex-invoke-virtual this :self "checkSelfPermission" "(Ljava/lang/String;)I" permission)
            (dex-sget "Landroid/content/pm/PackageManager;" "PERMISSION_GRANTED" "I"))
      (dex-throw (java-new "Ljava/lang/SecurityException;" "(Ljava/lang/String;)V" message))))
  (:method "checkUriPermission" "(Landroid/net/Uri;III)I" (uri pid uid mode-flags) (:public)
    (java-return (dex-sget "Landroid/content/pm/PackageManager;" "PERMISSION_GRANTED" "I")))
  (:method "grantUriPermission" "(Ljava/lang/String;Landroid/net/Uri;I)V" (to-package uri mode-flags)
      (:public))
  (:method "revokeUriPermission" "(Landroid/net/Uri;I)V" (uri mode-flags) (:public))
  (:method "createPackageContext" "(Ljava/lang/String;I)Landroid/content/Context;" (package-name flags)
      (:public)
    (when (not (dex-if-nez (dex-invoke-virtual package-name "Ljava/lang/String;" "equals"
                             "(Ljava/lang/Object;)Z"
                             (dex-invoke-virtual this :self "getPackageName" "()Ljava/lang/String;"))))
      (dex-throw (java-new "Landroid/content/pm/PackageManager$NameNotFoundException;" "(Ljava/lang/String;)V"
                   package-name)))
    (java-return (java-new :self "(Landroid/content/res/Resources;Z)V"
                   (java-field "resources" "Landroid/content/res/Resources;")
                   (java-field "deviceProtected" "Z"))))
  (:method "createConfigurationContext" "(Landroid/content/res/Configuration;)Landroid/content/Context;"
      (override-configuration) (:public)
    (let ((c (java-new "Landroid/content/res/Configuration;" "(Landroid/content/res/Configuration;)V"
               (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                 "Landroid/content/res/Resources;" "getConfiguration" "()Landroid/content/res/Configuration;"))))
      (dex-invoke-virtual c "Landroid/content/res/Configuration;" "updateFrom"
        "(Landroid/content/res/Configuration;)I" override-configuration)
      (let ((context (java-new :self "(Landroid/content/res/Resources;Z)V"
                       (java-new "Landroid/content/res/Resources;"
                         "(Landroid/content/res/AssetManager;Landroid/util/DisplayMetrics;Landroid/content/res/Configuration;)V"
                         (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                           "Landroid/content/res/Resources;" "getAssets"
                           "()Landroid/content/res/AssetManager;")
                         (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                           "Landroid/content/res/Resources;" "getDisplayMetrics"
                           "()Landroid/util/DisplayMetrics;") c) (java-field "deviceProtected" "Z"))))
        (dex-iput context :self "themeResource" "I" (java-field "themeResource" "I"))
        (java-return context))))
  (:method "createDisplayContext" "(Landroid/view/Display;)Landroid/content/Context;" (display) (:public)
    (when (dex-if-eqz display)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "display must not be null"))))
    (let ((m (java-new "Landroid/util/DisplayMetrics;" "()V")))
      (dex-invoke-virtual display "Landroid/view/Display;" "getMetrics" "(Landroid/util/DisplayMetrics;)V" m)
      (let ((context (java-new :self "(Landroid/content/res/Resources;Z)V"
                       (java-new "Landroid/content/res/Resources;"
                         "(Landroid/content/res/AssetManager;Landroid/util/DisplayMetrics;Landroid/content/res/Configuration;)V"
                         (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                           "Landroid/content/res/Resources;" "getAssets"
                           "()Landroid/content/res/AssetManager;") m
                         (dex-invoke-virtual (java-field "resources" "Landroid/content/res/Resources;")
                           "Landroid/content/res/Resources;" "getConfiguration"
                           "()Landroid/content/res/Configuration;")) (java-field "deviceProtected" "Z"))))
        (dex-iput context :self "themeResource" "I" (java-field "themeResource" "I"))
        (dex-iput-object context :self "display" "Landroid/view/Display;" display)
        (java-return context))))
  (:method "getDisplay" "()Landroid/view/Display;" () (:public)
    (java-return (java-field "display" "Landroid/view/Display;")))
  (:method "createDeviceProtectedStorageContext" "()Landroid/content/Context;" () (:public)
    (java-return (java-new :self "(Landroid/content/res/Resources;Z)V"
                   (java-field "resources" "Landroid/content/res/Resources;") 1)))
  (:method "isDeviceProtectedStorage" "()Z" () (:public) (java-return (java-field "deviceProtected" "Z")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "preferences" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "lambda$getSharedPreferences$0"
      "(Ljava/io/File;Ljava/lang/String;)Lsnx/android/app/SharedPreferencesImpl;" (f k)
      (:private :static :synthetic)
    (java-return (java-new "Lsnx/android/app/SharedPreferencesImpl;" "(Ljava/io/File;)V" f))))
(java-class "Lsnx/android/app/Package;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/app/Package.java")
  (:field "ANDROID" "Ljava/lang/String;" (:static :final)
    (dex-const-string "http://schemas.android.com/apk/res/android"))
  (:field "info" "Landroid/content/pm/PackageInfo;" (:public :final))
  (:field "application" "Landroid/content/pm/ApplicationInfo;" (:public :final))
  (:field "activities" "Ljava/util/ArrayList;" (:public :final))
  (:field "receivers" "Ljava/util/ArrayList;" (:public :final))
  (:field "services" "Ljava/util/ArrayList;" (:public :final))
  (:field "providers" "Ljava/util/ArrayList;" (:public :final))
  (:field "actions" "Ljava/util/HashMap;" (:public :final))
  (:field "categories" "Ljava/util/HashMap;" (:public :final))
  (:field "permissions" "Ljava/util/ArrayList;" (:public :final))
  (:field "enabledStates" "Ljava/util/HashMap;" (:public :final))
  (:field "current" "Lsnx/android/app/Package;" (:private :static))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "info" "Landroid/content/pm/PackageInfo;"
      (java-new "Landroid/content/pm/PackageInfo;" "()V"))
    (java-set-field "application" "Landroid/content/pm/ApplicationInfo;"
      (java-new "Landroid/content/pm/ApplicationInfo;" "()V"))
    (java-set-field "activities" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "receivers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "services" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "providers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "actions" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "categories" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "permissions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "enabledStates" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "get" "()Lsnx/android/app/Package;" () (:public :static :synchronized)
    (when (dex-if-eqz (dex-sget-object :self "current" :self))
      (dex-sput-object :self "current" :self (java-new :self "()V")))
    (java-return (dex-sget-object :self "current" :self)))
  (:method "name" "()Ljava/lang/String;" () (:public)
    (java-return (dex-iget-object (java-field "info" "Landroid/content/pm/PackageInfo;")
                   "Landroid/content/pm/PackageInfo;" "packageName" "Ljava/lang/String;")))
  (:method "read" "(Landroid/content/res/Resources;)V" (res) (:public)
    (let ((data (dex-invoke-static "Lsnx/android/Apk;" "read" "(Ljava/lang/String;)[B"
                  (dex-const-string "AndroidManifest.xml"))))
      (when (dex-if-eqz data)
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (dex-const-string "the APK has no AndroidManifest.xml"))))
      (dex-try-with ((block (java-new "Landroid/content/res/XmlBlock;" "([B)V" data))
                     (p (dex-invoke-virtual block "Landroid/content/res/XmlBlock;" "newParser"
                          "()Landroid/content/res/XmlResourceParser;")))
        (let ((component 0))
          (let ((filter-actions 0))
            (let ((filter-categories 0))
              (let* ((e (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "next" "()I")))
                (java-loop ((dex-if-ne e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I"))
                            (setq e (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "next"
                                      "()I")))
                  (when (dex-if-eq e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))
                    (let ((tag (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getName"
                                 "()Ljava/lang/String;")))
                      (when (or
                              (or
                                (or
                                  (or
                                    (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals"
                                                  "(Ljava/lang/Object;)Z" (dex-const-string "activity")))
                                    (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals"
                                                  "(Ljava/lang/Object;)Z" (dex-const-string "activity-alias"))))
                                  (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals"
                                                "(Ljava/lang/Object;)Z" (dex-const-string "service"))))
                                (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals"
                                              "(Ljava/lang/Object;)Z" (dex-const-string "receiver"))))
                              (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals"
                                            "(Ljava/lang/Object;)Z" (dex-const-string "provider"))))
                        (setq component 0))
                      (return-from continue)))
                  (when (dex-if-ne e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                    (return-from continue))
                  (block break-3
                    (let ((%switch-4 (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                       "getName" "()Ljava/lang/String;")))
                      (tagbody
                        (dex-string-switch %switch-4 (("manifest") case-5) (("uses-sdk") case-12)
                          (("uses-permission") case-15) (("application") case-16)
                          (("activity" "activity-alias") case-26) (("receiver") case-27) (("service") case-28)
                          (("provider") case-29) (("intent-filter") case-30) (("action") case-31)
                          (("category") case-32) (("meta-data") case-33) (:default case-34))
                        case-5
                        (let* ((%object-6 (java-field "info" "Landroid/content/pm/PackageInfo;")))
                          (dex-iput-object %object-6 "Landroid/content/pm/PackageInfo;" "packageName"
                            "Ljava/lang/String;" (dex-invoke-interface p
                                                   "Landroid/content/res/XmlResourceParser;"
                                                   "getAttributeValue"
                                                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                                   0 (dex-const-string "package"))))
                        (let* ((%object-7 (java-field "info" "Landroid/content/pm/PackageInfo;")))
                          (dex-iput %object-7 "Landroid/content/pm/PackageInfo;" "versionCode" "I"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "versionCode") 0)))
                        (dex-invoke-virtual (java-field "info" "Landroid/content/pm/PackageInfo;")
                          "Landroid/content/pm/PackageInfo;" "setLongVersionCode" "(J)V"
                          (dex-int-to-long (dex-iget (java-field "info" "Landroid/content/pm/PackageInfo;")
                                             "Landroid/content/pm/PackageInfo;" "versionCode" "I")))
                        (let* ((%object-8 (java-field "info" "Landroid/content/pm/PackageInfo;")))
                          (dex-iput-object %object-8 "Landroid/content/pm/PackageInfo;" "versionName"
                            "Ljava/lang/String;" (dex-invoke-interface p
                                                   "Landroid/content/res/XmlResourceParser;"
                                                   "getAttributeValue"
                                                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                                   (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                                   (dex-const-string "versionName"))))
                        (let* ((%object-9 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput-object %object-9 "Landroid/content/pm/PackageItemInfo;" "packageName"
                            "Ljava/lang/String;" (dex-iget-object
                                                   (java-field "info" "Landroid/content/pm/PackageInfo;")
                                                   "Landroid/content/pm/PackageInfo;" "packageName"
                                                   "Ljava/lang/String;")))
                        (let* ((%object-10 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput-object %object-10 "Landroid/content/pm/ApplicationInfo;" "processName"
                            "Ljava/lang/String;" (dex-iget-object
                                                   (java-field "info" "Landroid/content/pm/PackageInfo;")
                                                   "Landroid/content/pm/PackageInfo;" "packageName"
                                                   "Ljava/lang/String;")))
                        (let* ((%object-11 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput %object-11 "Landroid/content/pm/ApplicationInfo;" "compileSdkVersion" "I"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "compileSdkVersion") 0)))
                        (return-from break-3)
                        case-12
                        (let* ((%object-13 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput %object-13 "Landroid/content/pm/ApplicationInfo;" "minSdkVersion" "I"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "minSdkVersion") 1)))
                        (let* ((%object-14 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput %object-14 "Landroid/content/pm/ApplicationInfo;" "targetSdkVersion" "I"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "targetSdkVersion")
                              (dex-iget (java-field "application" "Landroid/content/pm/ApplicationInfo;")
                                "Landroid/content/pm/ApplicationInfo;" "minSdkVersion" "I"))))
                        (return-from break-3)
                        case-15
                        (dex-invoke-virtual (java-field "permissions" "Ljava/util/ArrayList;")
                          "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                          (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                            "getAttributeValue" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                            (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "name")))
                        (return-from break-3)
                        case-16
                        (let* ((%object-17 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput-object %object-17 "Landroid/content/pm/ApplicationInfo;" "className"
                            "Ljava/lang/String;" (dex-invoke-direct this :self "className"
                                                   "(Ljava/lang/String;)Ljava/lang/String;"
                                                   (dex-invoke-interface p
                                                     "Landroid/content/res/XmlResourceParser;"
                                                     "getAttributeValue"
                                                     "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                                     (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                                     (dex-const-string "name")))))
                        (let* ((%object-18 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput-object %object-18 "Landroid/content/pm/PackageItemInfo;" "name"
                            "Ljava/lang/String;" (dex-iget-object
                                                   (java-field "application"
                                                     "Landroid/content/pm/ApplicationInfo;")
                                                   "Landroid/content/pm/ApplicationInfo;" "className"
                                                   "Ljava/lang/String;")))
                        (let* ((%object-19 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput %object-19 "Landroid/content/pm/ApplicationInfo;" "theme" "I"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeResourceValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "theme") 0)))
                        (let* ((%object-20 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput %object-20 "Landroid/content/pm/PackageItemInfo;" "icon" "I"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeResourceValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "icon")
                              0)))
                        (dex-invoke-direct this :self "label"
                          "(Landroid/content/res/XmlResourceParser;Landroid/content/pm/PackageItemInfo;Landroid/content/res/Resources;)V"
                          p (java-field "application" "Landroid/content/pm/ApplicationInfo;") res)
                        (let* ((%object-21 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput-object %object-21 "Landroid/content/pm/ApplicationInfo;"
                            "appComponentFactory" "Ljava/lang/String;"
                            (dex-invoke-direct this :self "className" "(Ljava/lang/String;)Ljava/lang/String;"
                              (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                "getAttributeValue" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                (dex-const-string "appComponentFactory")))))
                        (when (dex-if-nez (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                            "getAttributeBooleanValue"
                                            "(Ljava/lang/String;Ljava/lang/String;Z)Z"
                                            (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                            (dex-const-string "debuggable") 0))
                          (let* ((%object-22 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                            (dex-iput %object-22 "Landroid/content/pm/ApplicationInfo;" "flags" "I"
                              (dex-or-int
                                (dex-iget %object-22 "Landroid/content/pm/ApplicationInfo;" "flags" "I")
                                (dex-sget "Landroid/content/pm/ApplicationInfo;" "FLAG_DEBUGGABLE" "I")))))
                        (when (dex-if-nez (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                            "getAttributeBooleanValue"
                                            "(Ljava/lang/String;Ljava/lang/String;Z)Z"
                                            (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                            (dex-const-string "allowBackup") 1))
                          (let* ((%object-23 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                            (dex-iput %object-23 "Landroid/content/pm/ApplicationInfo;" "flags" "I"
                              (dex-or-int
                                (dex-iget %object-23 "Landroid/content/pm/ApplicationInfo;" "flags" "I")
                                (dex-sget "Landroid/content/pm/ApplicationInfo;" "FLAG_ALLOW_BACKUP" "I")))))
                        (when (dex-if-nez (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                            "getAttributeBooleanValue"
                                            "(Ljava/lang/String;Ljava/lang/String;Z)Z"
                                            (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                            (dex-const-string "largeHeap") 0))
                          (let* ((%object-24 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                            (dex-iput %object-24 "Landroid/content/pm/ApplicationInfo;" "flags" "I"
                              (dex-or-int
                                (dex-iget %object-24 "Landroid/content/pm/ApplicationInfo;" "flags" "I")
                                (dex-sget "Landroid/content/pm/ApplicationInfo;" "FLAG_LARGE_HEAP" "I")))))
                        (let* ((%object-25 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                          (dex-iput-boolean %object-25 "Landroid/content/pm/ApplicationInfo;" "enabled" "Z"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeBooleanValue" "(Ljava/lang/String;Ljava/lang/String;Z)Z"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "enabled") 1)))
                        (return-from break-3)
                        case-26
                        (let ((a (java-new "Landroid/content/pm/ActivityInfo;" "()V")))
                          (dex-invoke-direct this :self "component"
                            "(Landroid/content/res/XmlResourceParser;Landroid/content/pm/ComponentInfo;Landroid/content/res/Resources;)V"
                            p a res)
                          (when (dex-if-nez (dex-invoke-virtual
                                              (dex-invoke-interface p
                                                "Landroid/content/res/XmlResourceParser;" "getName"
                                                "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                              "(Ljava/lang/Object;)Z" (dex-const-string "activity-alias")))
                            (dex-iput-object a "Landroid/content/pm/ActivityInfo;" "targetActivity"
                              "Ljava/lang/String;" (dex-invoke-direct this :self "className"
                                                     "(Ljava/lang/String;)Ljava/lang/String;"
                                                     (dex-invoke-interface p
                                                       "Landroid/content/res/XmlResourceParser;"
                                                       "getAttributeValue"
                                                       "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                                       (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                                       (dex-const-string "targetActivity")))))
                          (dex-iput a "Landroid/content/pm/ActivityInfo;" "theme" "I"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeResourceValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "theme") 0))
                          (dex-iput a "Landroid/content/pm/ActivityInfo;" "launchMode" "I"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "launchMode") 0))
                          (dex-iput a "Landroid/content/pm/ActivityInfo;" "screenOrientation" "I"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "screenOrientation") -1))
                          (let ((parent (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                          "getAttributeValue"
                                          "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                          (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                          (dex-const-string "parentActivityName"))))
                            (when (dex-if-nez parent)
                              (dex-iput-object a "Landroid/content/pm/ActivityInfo;" "parentActivityName"
                                "Ljava/lang/String;" (dex-invoke-direct this :self "className"
                                                       "(Ljava/lang/String;)Ljava/lang/String;" parent)))
                            (dex-iput a "Landroid/content/pm/ActivityInfo;" "configChanges" "I"
                              (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                                (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                (dex-const-string "configChanges") 0))
                            (dex-iput a "Landroid/content/pm/ActivityInfo;" "softInputMode" "I"
                              (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                                (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                (dex-const-string "windowSoftInputMode") 0))
                            (dex-invoke-virtual (java-field "activities" "Ljava/util/ArrayList;")
                              "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" a)
                            (setq component a)))
                        (return-from break-3)
                        case-27
                        (let ((r (java-new "Landroid/content/pm/ActivityInfo;" "()V")))
                          (dex-invoke-direct this :self "component"
                            "(Landroid/content/res/XmlResourceParser;Landroid/content/pm/ComponentInfo;Landroid/content/res/Resources;)V"
                            p r res)
                          (dex-invoke-virtual (java-field "receivers" "Ljava/util/ArrayList;")
                            "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" r)
                          (setq component r))
                        (return-from break-3)
                        case-28
                        (let ((s (java-new "Landroid/content/pm/ServiceInfo;" "()V")))
                          (dex-invoke-direct this :self "component"
                            "(Landroid/content/res/XmlResourceParser;Landroid/content/pm/ComponentInfo;Landroid/content/res/Resources;)V"
                            p s res)
                          (dex-iput-object s "Landroid/content/pm/ServiceInfo;" "permission"
                            "Ljava/lang/String;" (dex-invoke-interface p
                                                   "Landroid/content/res/XmlResourceParser;"
                                                   "getAttributeValue"
                                                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                                   (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                                   (dex-const-string "permission")))
                          (dex-invoke-virtual (java-field "services" "Ljava/util/ArrayList;")
                            "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" s)
                          (setq component s))
                        (return-from break-3)
                        case-29
                        (let ((pr (java-new "Landroid/content/pm/ProviderInfo;" "()V")))
                          (dex-invoke-direct this :self "component"
                            "(Landroid/content/res/XmlResourceParser;Landroid/content/pm/ComponentInfo;Landroid/content/res/Resources;)V"
                            p pr res)
                          (dex-iput-object pr "Landroid/content/pm/ProviderInfo;" "authority"
                            "Ljava/lang/String;" (dex-invoke-interface p
                                                   "Landroid/content/res/XmlResourceParser;"
                                                   "getAttributeValue"
                                                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                                   (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                                   (dex-const-string "authorities")))
                          (dex-iput-object pr "Landroid/content/pm/ProviderInfo;" "readPermission"
                            "Ljava/lang/String;" (dex-invoke-interface p
                                                   "Landroid/content/res/XmlResourceParser;"
                                                   "getAttributeValue"
                                                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                                   (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                                   (dex-const-string "readPermission")))
                          (dex-iput-object pr "Landroid/content/pm/ProviderInfo;" "writePermission"
                            "Ljava/lang/String;" (dex-invoke-interface p
                                                   "Landroid/content/res/XmlResourceParser;"
                                                   "getAttributeValue"
                                                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                                   (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                                   (dex-const-string "writePermission")))
                          (dex-iput-boolean pr "Landroid/content/pm/ProviderInfo;" "grantUriPermissions" "Z"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeBooleanValue" "(Ljava/lang/String;Ljava/lang/String;Z)Z"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "grantUriPermissions") 0))
                          (dex-iput-boolean pr "Landroid/content/pm/ProviderInfo;" "multiprocess" "Z"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeBooleanValue" "(Ljava/lang/String;Ljava/lang/String;Z)Z"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "multiprocess") 0))
                          (dex-iput pr "Landroid/content/pm/ProviderInfo;" "initOrder" "I"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                              (dex-const-string "initOrder") 0))
                          (dex-invoke-virtual (java-field "providers" "Ljava/util/ArrayList;")
                            "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" pr)
                          (setq component pr))
                        (return-from break-3)
                        case-30
                        (setq filter-actions (if (dex-if-nez component)
                                               (dex-check-cast "Ljava/util/ArrayList;"
                                                 (dex-invoke-virtual
                                                   (java-field "actions" "Ljava/util/HashMap;")
                                                   "Ljava/util/HashMap;" "computeIfAbsent"
                                                   "(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;"
                                                   (dex-iget-object component
                                                     "Landroid/content/pm/PackageItemInfo;" "name"
                                                     "Ljava/lang/String;")
                                                   (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                                                     "(Ljava/lang/Object;)Ljava/lang/Object;"
                                                     (:invoke-static :self "lambda$read$0"
                                                       "(Ljava/lang/String;)Ljava/util/ArrayList;"))))
                                               0))
                        (setq filter-categories (if (dex-if-nez component)
                                                  (dex-check-cast "Ljava/util/ArrayList;"
                                                    (dex-invoke-virtual
                                                      (java-field "categories" "Ljava/util/HashMap;")
                                                      "Ljava/util/HashMap;" "computeIfAbsent"
                                                      "(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;"
                                                      (dex-iget-object component
                                                        "Landroid/content/pm/PackageItemInfo;" "name"
                                                        "Ljava/lang/String;")
                                                      (dex-invoke-custom "Ljava/util/function/Function;"
                                                        "apply" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                                        (:invoke-static :self "lambda$read$1"
                                                          "(Ljava/lang/String;)Ljava/util/ArrayList;"))))
                                                  0))
                        (return-from break-3)
                        case-31
                        (when (dex-if-nez filter-actions)
                          (dex-invoke-virtual filter-actions "Ljava/util/ArrayList;" "add"
                            "(Ljava/lang/Object;)Z"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeValue" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "name"))))
                        (return-from break-3)
                        case-32
                        (when (dex-if-nez filter-categories)
                          (dex-invoke-virtual filter-categories "Ljava/util/ArrayList;" "add"
                            "(Ljava/lang/Object;)Z"
                            (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                              "getAttributeValue" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                              (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "name"))))
                        (return-from break-3)
                        case-33
                        (dex-invoke-direct this :self "metaData"
                          "(Landroid/content/res/XmlResourceParser;Landroid/content/pm/PackageItemInfo;Landroid/content/res/Resources;)V"
                          p
                          (if (dex-if-nez component)
                            component
                            (java-field "application" "Landroid/content/pm/ApplicationInfo;")) res)
                        (return-from break-3)
                        case-34
                        (return-from break-3))))))))))
      (let* ((%object-35 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
        (dex-iput-object %object-35 "Landroid/content/pm/ApplicationInfo;" "sourceDir" "Ljava/lang/String;"
          (let* ((%object-36 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
            (let ((%value-37 (dex-invoke-static "Lsnx/android/Apk;" "path" "()Ljava/lang/String;")))
              (dex-iput-object %object-36 "Landroid/content/pm/ApplicationInfo;" "publicSourceDir"
                "Ljava/lang/String;" %value-37)
              %value-37))))
      (let ((root (dex-invoke-virtual (dex-invoke-static "Lsnx/android/Main;" "dataRoot" "()Ljava/io/File;")
                    "Ljava/io/File;" "getPath" "()Ljava/lang/String;")))
        (let* ((%object-38 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
          (dex-iput-object %object-38 "Landroid/content/pm/ApplicationInfo;" "dataDir" "Ljava/lang/String;"
            root))
        (let* ((%object-39 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
          (dex-iput-object %object-39 "Landroid/content/pm/ApplicationInfo;" "deviceProtectedDataDir"
            "Ljava/lang/String;" (java-string ("Ljava/lang/String;" root) "/de")))
        (let* ((%object-40 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
          (dex-iput-object %object-40 "Landroid/content/pm/ApplicationInfo;" "nativeLibraryDir"
            "Ljava/lang/String;" (dex-invoke-static "Lsnx/android/Apk;" "libraryDir" "()Ljava/lang/String;")))
        (let ((splits (dex-invoke-static "Lsnx/android/Apk;" "splitPaths" "()[Ljava/lang/String;")))
          (when (dex-if-gtz (dex-array-length splits))
            (progn
              (let* ((%object-41 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                (dex-iput-object %object-41 "Landroid/content/pm/ApplicationInfo;" "splitSourceDirs"
                  "[Ljava/lang/String;" (let* ((%object-42 (java-field "application"
                                                             "Landroid/content/pm/ApplicationInfo;")))
                                          (let ((%value-43 splits))
                                            (dex-iput-object %object-42 "Landroid/content/pm/ApplicationInfo;"
                                              "splitPublicSourceDirs" "[Ljava/lang/String;" %value-43)
                                            %value-43))))
              (let* ((%object-44 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
                (dex-iput-object %object-44 "Landroid/content/pm/ApplicationInfo;" "splitNames"
                  "[Ljava/lang/String;" (dex-invoke-static "Lsnx/android/Apk;" "splitNames"
                                          "()[Ljava/lang/String;")))
              (let* ((%object-45 (java-field "info" "Landroid/content/pm/PackageInfo;")))
                (dex-iput-object %object-45 "Landroid/content/pm/PackageInfo;" "splitNames"
                  "[Ljava/lang/String;" (dex-iget-object
                                          (java-field "application" "Landroid/content/pm/ApplicationInfo;")
                                          "Landroid/content/pm/ApplicationInfo;" "splitNames"
                                          "[Ljava/lang/String;")))))
          (let* ((%object-46 (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
            (dex-iput %object-46 "Landroid/content/pm/ApplicationInfo;" "uid" "I"
              (dex-invoke-static "Landroid/os/Process;" "myUid" "()I")))
          (let* ((%object-47 (java-field "info" "Landroid/content/pm/PackageInfo;")))
            (dex-iput-object %object-47 "Landroid/content/pm/PackageInfo;" "applicationInfo"
              "Landroid/content/pm/ApplicationInfo;"
              (java-field "application" "Landroid/content/pm/ApplicationInfo;")))
          (let* ((%object-48 (java-field "info" "Landroid/content/pm/PackageInfo;")))
            (dex-iput-object %object-48 "Landroid/content/pm/PackageInfo;" "activities"
              "[Landroid/content/pm/ActivityInfo;"
              (dex-check-cast "[Landroid/content/pm/ActivityInfo;"
                (dex-invoke-virtual (java-field "activities" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                  (dex-new-array "[Landroid/content/pm/ActivityInfo;" 0)))))
          (let* ((%object-49 (java-field "info" "Landroid/content/pm/PackageInfo;")))
            (dex-iput-object %object-49 "Landroid/content/pm/PackageInfo;" "receivers"
              "[Landroid/content/pm/ActivityInfo;"
              (dex-check-cast "[Landroid/content/pm/ActivityInfo;"
                (dex-invoke-virtual (java-field "receivers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                  (dex-new-array "[Landroid/content/pm/ActivityInfo;" 0)))))
          (let* ((%object-50 (java-field "info" "Landroid/content/pm/PackageInfo;")))
            (dex-iput-object %object-50 "Landroid/content/pm/PackageInfo;" "services"
              "[Landroid/content/pm/ServiceInfo;"
              (dex-check-cast "[Landroid/content/pm/ServiceInfo;"
                (dex-invoke-virtual (java-field "services" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                  (dex-new-array "[Landroid/content/pm/ServiceInfo;" 0)))))
          (let* ((%object-51 (java-field "info" "Landroid/content/pm/PackageInfo;")))
            (dex-iput-object %object-51 "Landroid/content/pm/PackageInfo;" "providers"
              "[Landroid/content/pm/ProviderInfo;"
              (dex-check-cast "[Landroid/content/pm/ProviderInfo;"
                (dex-invoke-virtual (java-field "providers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                  (dex-new-array "[Landroid/content/pm/ProviderInfo;" 0)))))
          (let* ((%object-52 (java-field "info" "Landroid/content/pm/PackageInfo;")))
            (dex-iput-object %object-52 "Landroid/content/pm/PackageInfo;" "requestedPermissions"
              "[Ljava/lang/String;" (dex-check-cast "[Ljava/lang/String;"
                                      (dex-invoke-virtual (java-field "permissions" "Ljava/util/ArrayList;")
                                        "Ljava/util/ArrayList;" "toArray"
                                        "([Ljava/lang/Object;)[Ljava/lang/Object;"
                                        (dex-new-array "[Ljava/lang/String;" 0)))))
          (let* ((%object-53 (java-field "info" "Landroid/content/pm/PackageInfo;")))
            (dex-iput-wide %object-53 "Landroid/content/pm/PackageInfo;" "firstInstallTime" "J"
              (let* ((%object-54 (java-field "info" "Landroid/content/pm/PackageInfo;")))
                (let ((%value-55 (dex-invoke-virtual
                                   (java-new "Ljava/io/File;" "(Ljava/lang/String;)V"
                                     (dex-invoke-static "Lsnx/android/Apk;" "path" "()Ljava/lang/String;"))
                                   "Ljava/io/File;" "lastModified" "()J")))
                  (dex-iput-wide %object-54 "Landroid/content/pm/PackageInfo;" "lastUpdateTime" "J" %value-55)
                  %value-55))))
          (let* ((%object-56 (java-field "info" "Landroid/content/pm/PackageInfo;")))
            (dex-iput-object %object-56 "Landroid/content/pm/PackageInfo;" "signatures"
              "[Landroid/content/pm/Signature;"
              (java-array "[Landroid/content/pm/Signature;"
                (java-new "Landroid/content/pm/Signature;" "(Ljava/lang/String;)V"
                  (dex-const-string "5ca71e7a")))))
          (let* ((%object-57 (java-field "info" "Landroid/content/pm/PackageInfo;")))
            (dex-iput-object %object-57 "Landroid/content/pm/PackageInfo;" "signingInfo"
              "Landroid/content/pm/SigningInfo;"
              (java-new "Landroid/content/pm/SigningInfo;" "([Landroid/content/pm/Signature;)V"
                (dex-iget-object (java-field "info" "Landroid/content/pm/PackageInfo;")
                  "Landroid/content/pm/PackageInfo;" "signatures" "[Landroid/content/pm/Signature;"))))))))
  (:method "className" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:private)
    (java-return (dex-invoke-static "Lsnx/android/Main;" "className"
                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                   (dex-iget-object (java-field "info" "Landroid/content/pm/PackageInfo;")
                     "Landroid/content/pm/PackageInfo;" "packageName" "Ljava/lang/String;") name)))
  (:method "label"
      "(Landroid/content/res/XmlResourceParser;Landroid/content/pm/PackageItemInfo;Landroid/content/res/Resources;)V"
      (p item res) (:private)
    (let ((label-res (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                       "getAttributeResourceValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                       (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "label") 0)))
      (if (dex-if-nez label-res)
        (dex-iput item "Landroid/content/pm/PackageItemInfo;" "labelRes" "I" label-res)
        (dex-iput-object item "Landroid/content/pm/PackageItemInfo;" "nonLocalizedLabel"
          "Ljava/lang/CharSequence;"
          (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeValue"
            "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
            (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "label"))))))
  (:method "component"
      "(Landroid/content/res/XmlResourceParser;Landroid/content/pm/ComponentInfo;Landroid/content/res/Resources;)V"
      (p c res) (:private)
    (dex-iput-object c "Landroid/content/pm/PackageItemInfo;" "packageName" "Ljava/lang/String;"
      (dex-iget-object (java-field "info" "Landroid/content/pm/PackageInfo;")
        "Landroid/content/pm/PackageInfo;" "packageName" "Ljava/lang/String;"))
    (dex-iput-object c "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;"
      (dex-invoke-direct this :self "className" "(Ljava/lang/String;)Ljava/lang/String;"
        (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeValue"
          "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
          (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "name"))))
    (dex-iput-object c "Landroid/content/pm/ComponentInfo;" "applicationInfo"
      "Landroid/content/pm/ApplicationInfo;" (java-field "application" "Landroid/content/pm/ApplicationInfo;"))
    (dex-iput-object c "Landroid/content/pm/ComponentInfo;" "processName" "Ljava/lang/String;"
      (dex-iget-object (java-field "application" "Landroid/content/pm/ApplicationInfo;")
        "Landroid/content/pm/ApplicationInfo;" "processName" "Ljava/lang/String;"))
    (dex-iput-boolean c "Landroid/content/pm/ComponentInfo;" "exported" "Z"
      (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeBooleanValue"
        "(Ljava/lang/String;Ljava/lang/String;Z)Z" (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
        (dex-const-string "exported") 0))
    (dex-iput-boolean c "Landroid/content/pm/ComponentInfo;" "enabled" "Z"
      (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeBooleanValue"
        "(Ljava/lang/String;Ljava/lang/String;Z)Z" (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
        (dex-const-string "enabled") 1))
    (dex-iput-boolean c "Landroid/content/pm/ComponentInfo;" "directBootAware" "Z"
      (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeBooleanValue"
        "(Ljava/lang/String;Ljava/lang/String;Z)Z" (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
        (dex-const-string "directBootAware") 0))
    (dex-iput c "Landroid/content/pm/PackageItemInfo;" "icon" "I"
      (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeResourceValue"
        "(Ljava/lang/String;Ljava/lang/String;I)I" (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
        (dex-const-string "icon") 0))
    (dex-invoke-direct this :self "label"
      "(Landroid/content/res/XmlResourceParser;Landroid/content/pm/PackageItemInfo;Landroid/content/res/Resources;)V"
      p c res))
  (:method "metaData"
      "(Landroid/content/res/XmlResourceParser;Landroid/content/pm/PackageItemInfo;Landroid/content/res/Resources;)V"
      (p item res) (:private)
    (let ((name (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeValue"
                  "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                  (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "name"))))
      (when (dex-if-eqz name) (java-return))
      (when (dex-if-eqz (dex-iget-object item "Landroid/content/pm/PackageItemInfo;" "metaData"
                          "Landroid/os/Bundle;"))
        (dex-iput-object item "Landroid/content/pm/PackageItemInfo;" "metaData" "Landroid/os/Bundle;"
          (java-new "Landroid/os/Bundle;" "()V")))
      (let ((resource (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                        "getAttributeResourceValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                        (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "resource") 0)))
        (when (dex-if-nez resource)
          (progn
            (dex-invoke-virtual
              (dex-iget-object item "Landroid/content/pm/PackageItemInfo;" "metaData" "Landroid/os/Bundle;")
              "Landroid/os/Bundle;" "putInt" "(Ljava/lang/String;I)V" name resource)
            (java-return)))
        (let ((i -1))
          (let* ((k 0))
            (java-loop ((dex-if-lt k (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                       "getAttributeCount" "()I"))
                        (setq k (dex-add-int k 1)))
              (when (dex-if-eq
                      (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                        "getAttributeNameResource" "(I)I" k) 16842788)
                (setq i k))))
          (when (dex-if-ltz i) (java-return))
          (let ((bp (dex-check-cast "Landroid/content/res/XmlBlock$Parser;" p)))
            (let ((type (dex-invoke-virtual bp "Landroid/content/res/XmlBlock$Parser;" "getAttributeDataType"
                          "(I)I" i)))
              (let ((data (dex-invoke-virtual bp "Landroid/content/res/XmlBlock$Parser;" "getAttributeData"
                            "(I)I" i)))
                (when (and
                        (dex-if-eq type (dex-sget "Landroid/util/TypedValue;" "TYPE_REFERENCE" "I"))
                        (dex-if-nez data))
                  (let ((v (java-new "Landroid/util/TypedValue;" "()V")))
                    (dex-try
                      (progn
                        (dex-invoke-virtual res "Landroid/content/res/Resources;" "getValue"
                          "(ILandroid/util/TypedValue;Z)V" data v 1)
                        (setq type (dex-iget v "Landroid/util/TypedValue;" "type" "I"))
                        (setq data (dex-iget v "Landroid/util/TypedValue;" "data" "I"))
                        (when (dex-if-eq type (dex-sget "Landroid/util/TypedValue;" "TYPE_STRING" "I"))
                          (progn
                            (dex-invoke-virtual
                              (dex-iget-object item "Landroid/content/pm/PackageItemInfo;" "metaData"
                                "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putString"
                              "(Ljava/lang/String;Ljava/lang/String;)V" name
                              (dex-invoke-static "Ljava/lang/String;" "valueOf"
                                "(Ljava/lang/Object;)Ljava/lang/String;"
                                (dex-iget-object v "Landroid/util/TypedValue;" "string"
                                  "Ljava/lang/CharSequence;")))
                            (java-return))))
                      (:catch ("Landroid/content/res/Resources$NotFoundException;") e
                        (dex-invoke-virtual
                          (dex-iget-object item "Landroid/content/pm/PackageItemInfo;" "metaData"
                            "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putInt" "(Ljava/lang/String;I)V"
                          name data)
                        (java-return)))))
                (if (dex-if-eq type (dex-sget "Landroid/util/TypedValue;" "TYPE_INT_BOOLEAN" "I"))
                  (dex-invoke-virtual
                    (dex-iget-object item "Landroid/content/pm/PackageItemInfo;" "metaData"
                      "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putBoolean" "(Ljava/lang/String;Z)V" name
                    (b2i (dex-if-nez data)))
                  (if (dex-if-eq type (dex-sget "Landroid/util/TypedValue;" "TYPE_FLOAT" "I"))
                    (dex-invoke-virtual
                      (dex-iget-object item "Landroid/content/pm/PackageItemInfo;" "metaData"
                        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putFloat" "(Ljava/lang/String;F)V" name
                      (dex-invoke-static "Ljava/lang/Float;" "intBitsToFloat" "(I)F" data))
                    (if (and
                          (dex-if-ge type (dex-sget "Landroid/util/TypedValue;" "TYPE_FIRST_INT" "I"))
                          (dex-if-le type (dex-sget "Landroid/util/TypedValue;" "TYPE_LAST_INT" "I")))
                      (dex-invoke-virtual
                        (dex-iget-object item "Landroid/content/pm/PackageItemInfo;" "metaData"
                          "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putInt" "(Ljava/lang/String;I)V" name
                        data)
                      (dex-invoke-virtual
                        (dex-iget-object item "Landroid/content/pm/PackageItemInfo;" "metaData"
                          "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putString"
                        "(Ljava/lang/String;Ljava/lang/String;)V" name
                        (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeValue"
                          "(I)Ljava/lang/String;" i))))))))))))
  (:method "activity" "(Ljava/lang/String;)Landroid/content/pm/ActivityInfo;" (class-name) (:public)
    (java-for-each (a "Ljava/util/ArrayList;" (java-field "activities" "Ljava/util/ArrayList;")
                     :as "Landroid/content/pm/ActivityInfo;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-virtual
                          (dex-iget-object a "Landroid/content/pm/PackageItemInfo;" "name"
                            "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                          class-name))
        (java-return a)))
    (java-return 0))
  (:method "service" "(Ljava/lang/String;)Landroid/content/pm/ServiceInfo;" (class-name) (:public)
    (java-for-each (s "Ljava/util/ArrayList;" (java-field "services" "Ljava/util/ArrayList;")
                     :as "Landroid/content/pm/ServiceInfo;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-virtual
                          (dex-iget-object s "Landroid/content/pm/PackageItemInfo;" "name"
                            "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                          class-name))
        (java-return s)))
    (java-return 0))
  (:method "receiver" "(Ljava/lang/String;)Landroid/content/pm/ActivityInfo;" (class-name) (:public)
    (java-for-each (r "Ljava/util/ArrayList;" (java-field "receivers" "Ljava/util/ArrayList;")
                     :as "Landroid/content/pm/ActivityInfo;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-virtual
                          (dex-iget-object r "Landroid/content/pm/PackageItemInfo;" "name"
                            "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                          class-name))
        (java-return r)))
    (java-return 0))
  (:method "provider" "(Ljava/lang/String;)Landroid/content/pm/ProviderInfo;" (authority) (:public)
    (java-for-each (p "Ljava/util/ArrayList;" (java-field "providers" "Ljava/util/ArrayList;")
                     :as "Landroid/content/pm/ProviderInfo;" :by dex-invoke-virtual)
      (when (dex-if-eqz (dex-iget-object p "Landroid/content/pm/ProviderInfo;" "authority"
                          "Ljava/lang/String;"))
        (return-from continue))
      (java-for-each (a "[Ljava/lang/String;" (dex-invoke-virtual
                                                (dex-iget-object p "Landroid/content/pm/ProviderInfo;"
                                                  "authority" "Ljava/lang/String;") "Ljava/lang/String;"
                                                "split" "(Ljava/lang/String;)[Ljava/lang/String;"
                                                (dex-const-string ";")))
        (when (dex-if-nez (dex-invoke-virtual a "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                            authority))
          (java-return p))))
    (java-return 0))
  (:method "providerByClass" "(Ljava/lang/String;)Landroid/content/pm/ProviderInfo;" (class-name) (:public)
    (java-for-each (p "Ljava/util/ArrayList;" (java-field "providers" "Ljava/util/ArrayList;")
                     :as "Landroid/content/pm/ProviderInfo;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-virtual
                          (dex-iget-object p "Landroid/content/pm/PackageItemInfo;" "name"
                            "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                          class-name))
        (java-return p)))
    (java-return 0))
  (:method "launcher" "()Ljava/lang/String;" () (:public)
    (java-for-each (a "Ljava/util/ArrayList;" (java-field "activities" "Ljava/util/ArrayList;")
                     :as "Landroid/content/pm/ActivityInfo;" :by dex-invoke-virtual)
      (let ((act (dex-check-cast "Ljava/util/ArrayList;"
                   (dex-invoke-virtual (java-field "actions" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                     "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                     (dex-iget-object a "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;")))))
        (let ((cat (dex-check-cast "Ljava/util/ArrayList;"
                     (dex-invoke-virtual (java-field "categories" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                       "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                       (dex-iget-object a "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;")))))
          (when (and
                  (and
                    (and
                      (dex-if-nez act)
                      (dex-if-nez (dex-invoke-virtual act "Ljava/util/ArrayList;" "contains"
                                    "(Ljava/lang/Object;)Z" (dex-const-string "android.intent.action.MAIN"))))
                    (dex-if-nez cat))
                  (dex-if-nez (dex-invoke-virtual cat "Ljava/util/ArrayList;" "contains"
                                "(Ljava/lang/Object;)Z" (dex-const-string "android.intent.category.LAUNCHER"))))
            (java-return (if (dex-if-nez (dex-iget-object a "Landroid/content/pm/ActivityInfo;"
                                           "targetActivity" "Ljava/lang/String;"))
                           (dex-iget-object a "Landroid/content/pm/ActivityInfo;" "targetActivity"
                             "Ljava/lang/String;")
                           (dex-iget-object a "Landroid/content/pm/PackageItemInfo;" "name"
                             "Ljava/lang/String;")))))))
    (java-return 0))
  (:method "enabledState" "(Landroid/content/ComponentName;)I" (c) (:public :synchronized)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Integer;"
                     (dex-invoke-virtual (java-field "enabledStates" "Ljava/util/HashMap;")
                       "Ljava/util/HashMap;" "getOrDefault"
                       "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                       (dex-invoke-virtual c "Landroid/content/ComponentName;" "getClassName"
                         "()Ljava/lang/String;")
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 0)))
                   "Ljava/lang/Integer;" "intValue" "()I")))
  (:method "setEnabledState" "(Landroid/content/ComponentName;I)V" (c state) (:public :synchronized)
    (dex-check-cast "Ljava/lang/Integer;"
      (dex-invoke-virtual (java-field "enabledStates" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-virtual c "Landroid/content/ComponentName;" "getClassName" "()Ljava/lang/String;")
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" state))))
  (:method "lambda$read$0" "(Ljava/lang/String;)Ljava/util/ArrayList;" (k) (:private :static :synthetic)
    (java-return (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "lambda$read$1" "(Ljava/lang/String;)Ljava/util/ArrayList;" (k) (:private :static :synthetic)
    (java-return (java-new "Ljava/util/ArrayList;" "()V"))))
(java-class "Lsnx/android/app/PackageManagerImpl;"
  (:super "Landroid/content/pm/PackageManager;" :access (:public :final)
    :source "snx/android/app/PackageManagerImpl.java")
  (:field "instance" "Lsnx/android/app/PackageManagerImpl;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Landroid/content/pm/PackageManager;" "<init>" "()V"))
  (:method "get" "()Lsnx/android/app/PackageManagerImpl;" () (:public :static)
    (java-return (dex-sget-object :self "instance" :self)))
  (:method "pkg" "()Lsnx/android/app/Package;" () (:private :static)
    (java-return (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")))
  (:method "check" "(Ljava/lang/String;)V" (package-name) (:private :static)
    (when (not (dex-if-nez (dex-invoke-virtual
                             (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                               "Lsnx/android/app/Package;" "name" "()Ljava/lang/String;") "Ljava/lang/String;"
                             "equals" "(Ljava/lang/Object;)Z" package-name)))
      (dex-throw (java-new "Landroid/content/pm/PackageManager$NameNotFoundException;" "(Ljava/lang/String;)V"
                   package-name))))
  (:method "check"
      "(Landroid/content/pm/ComponentInfo;Landroid/content/ComponentName;)Landroid/content/pm/ComponentInfo;"
      (info c) (:private :static)
    (when (dex-if-eqz info)
      (dex-throw (java-new "Landroid/content/pm/PackageManager$NameNotFoundException;" "(Ljava/lang/String;)V"
                   (dex-invoke-virtual c "Landroid/content/ComponentName;" "flattenToString"
                     "()Ljava/lang/String;"))))
    (java-return info))
  (:method "enabled" "(Landroid/content/pm/ComponentInfo;)Z" (c) (:private)
    (let ((state (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                   "Lsnx/android/app/Package;" "enabledState" "(Landroid/content/ComponentName;)I"
                   (java-new "Landroid/content/ComponentName;" "(Ljava/lang/String;Ljava/lang/String;)V"
                     (dex-iget-object c "Landroid/content/pm/PackageItemInfo;" "packageName"
                       "Ljava/lang/String;")
                     (dex-iget-object c "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;")))))
      (java-return (if (dex-if-eq state (dex-sget "Landroid/content/pm/PackageManager;"
                                          "COMPONENT_ENABLED_STATE_DEFAULT" "I"))
                     (dex-iget-boolean c "Landroid/content/pm/ComponentInfo;" "enabled" "Z")
                     (b2i (dex-if-eq state (dex-sget "Landroid/content/pm/PackageManager;"
                                             "COMPONENT_ENABLED_STATE_ENABLED" "I")))))))
  (:method "getPackageInfo" "(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;" (package-name flags)
      (:public)
    (dex-invoke-static :self "check" "(Ljava/lang/String;)V" package-name)
    (java-return (dex-iget-object (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                   "Lsnx/android/app/Package;" "info" "Landroid/content/pm/PackageInfo;")))
  (:method "getApplicationInfo" "(Ljava/lang/String;I)Landroid/content/pm/ApplicationInfo;"
      (package-name flags) (:public)
    (dex-invoke-static :self "check" "(Ljava/lang/String;)V" package-name)
    (java-return (dex-iget-object (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                   "Lsnx/android/app/Package;" "application" "Landroid/content/pm/ApplicationInfo;")))
  (:method "getActivityInfo" "(Landroid/content/ComponentName;I)Landroid/content/pm/ActivityInfo;" (c flags)
      (:public)
    (java-return (dex-check-cast "Landroid/content/pm/ActivityInfo;"
                   (dex-invoke-static :self "check"
                     "(Landroid/content/pm/ComponentInfo;Landroid/content/ComponentName;)Landroid/content/pm/ComponentInfo;"
                     (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                       "Lsnx/android/app/Package;" "activity"
                       "(Ljava/lang/String;)Landroid/content/pm/ActivityInfo;"
                       (dex-invoke-virtual c "Landroid/content/ComponentName;" "getClassName"
                         "()Ljava/lang/String;")) c))))
  (:method "getReceiverInfo" "(Landroid/content/ComponentName;I)Landroid/content/pm/ActivityInfo;" (c flags)
      (:public)
    (java-return (dex-check-cast "Landroid/content/pm/ActivityInfo;"
                   (dex-invoke-static :self "check"
                     "(Landroid/content/pm/ComponentInfo;Landroid/content/ComponentName;)Landroid/content/pm/ComponentInfo;"
                     (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                       "Lsnx/android/app/Package;" "receiver"
                       "(Ljava/lang/String;)Landroid/content/pm/ActivityInfo;"
                       (dex-invoke-virtual c "Landroid/content/ComponentName;" "getClassName"
                         "()Ljava/lang/String;")) c))))
  (:method "getServiceInfo" "(Landroid/content/ComponentName;I)Landroid/content/pm/ServiceInfo;" (c flags)
      (:public)
    (java-return (dex-check-cast "Landroid/content/pm/ServiceInfo;"
                   (dex-invoke-static :self "check"
                     "(Landroid/content/pm/ComponentInfo;Landroid/content/ComponentName;)Landroid/content/pm/ComponentInfo;"
                     (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                       "Lsnx/android/app/Package;" "service"
                       "(Ljava/lang/String;)Landroid/content/pm/ServiceInfo;"
                       (dex-invoke-virtual c "Landroid/content/ComponentName;" "getClassName"
                         "()Ljava/lang/String;")) c))))
  (:method "getProviderInfo" "(Landroid/content/ComponentName;I)Landroid/content/pm/ProviderInfo;" (c flags)
      (:public)
    (java-return (dex-check-cast "Landroid/content/pm/ProviderInfo;"
                   (dex-invoke-static :self "check"
                     "(Landroid/content/pm/ComponentInfo;Landroid/content/ComponentName;)Landroid/content/pm/ComponentInfo;"
                     (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                       "Lsnx/android/app/Package;" "providerByClass"
                       "(Ljava/lang/String;)Landroid/content/pm/ProviderInfo;"
                       (dex-invoke-virtual c "Landroid/content/ComponentName;" "getClassName"
                         "()Ljava/lang/String;")) c))))
  (:method "resolveContentProvider" "(Ljava/lang/String;I)Landroid/content/pm/ProviderInfo;" (authority flags)
      (:public)
    (java-return (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                   "Lsnx/android/app/Package;" "provider"
                   "(Ljava/lang/String;)Landroid/content/pm/ProviderInfo;" authority)))
  (:method "getInstalledPackages" "(I)Ljava/util/List;" (flags) (:public)
    (java-return (dex-invoke-static "Ljava/util/Collections;" "singletonList"
                   "(Ljava/lang/Object;)Ljava/util/List;"
                   (dex-iget-object (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                     "Lsnx/android/app/Package;" "info" "Landroid/content/pm/PackageInfo;"))))
  (:method "getInstalledApplications" "(I)Ljava/util/List;" (flags) (:public)
    (java-return (dex-invoke-static "Ljava/util/Collections;" "singletonList"
                   "(Ljava/lang/Object;)Ljava/util/List;"
                   (dex-iget-object (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                     "Lsnx/android/app/Package;" "application" "Landroid/content/pm/ApplicationInfo;"))))
  (:method "matches" "(Landroid/content/pm/ComponentInfo;Landroid/content/Intent;)Z" (c intent) (:private)
    (let ((explicit (dex-invoke-virtual intent "Landroid/content/Intent;" "getComponent"
                      "()Landroid/content/ComponentName;")))
      (when (dex-if-nez explicit)
        (java-return (dex-invoke-virtual
                       (dex-invoke-virtual explicit "Landroid/content/ComponentName;" "getClassName"
                         "()Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                       (dex-iget-object c "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;"))))
      (when (and
              (dex-if-nez (dex-invoke-virtual intent "Landroid/content/Intent;" "getPackage"
                            "()Ljava/lang/String;"))
              (not (dex-if-nez (dex-invoke-virtual
                                 (dex-invoke-virtual intent "Landroid/content/Intent;" "getPackage"
                                   "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                 "(Ljava/lang/Object;)Z"
                                 (dex-invoke-virtual
                                   (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                                   "Lsnx/android/app/Package;" "name" "()Ljava/lang/String;")))))
        (java-return 0))
      (let ((actions (dex-check-cast "Ljava/util/ArrayList;"
                       (dex-invoke-virtual
                         (dex-iget-object (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                           "Lsnx/android/app/Package;" "actions" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                         "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                         (dex-iget-object c "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;")))))
        (let ((categories (dex-check-cast "Ljava/util/ArrayList;"
                            (dex-invoke-virtual
                              (dex-iget-object (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                                "Lsnx/android/app/Package;" "categories" "Ljava/util/HashMap;")
                              "Ljava/util/HashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                              (dex-iget-object c "Landroid/content/pm/PackageItemInfo;" "name"
                                "Ljava/lang/String;")))))
          (when (or
                  (or
                    (dex-if-eqz actions)
                    (dex-if-eqz (dex-invoke-virtual intent "Landroid/content/Intent;" "getAction"
                                  "()Ljava/lang/String;")))
                  (not (dex-if-nez (dex-invoke-interface actions "Ljava/util/List;" "contains"
                                     "(Ljava/lang/Object;)Z"
                                     (dex-invoke-virtual intent "Landroid/content/Intent;" "getAction"
                                       "()Ljava/lang/String;")))))
            (java-return 0))
          (when (dex-if-nez (dex-invoke-virtual intent "Landroid/content/Intent;" "getCategories"
                              "()Ljava/util/Set;"))
            (java-for-each (category "Ljava/util/Set;"
                             (dex-invoke-virtual intent "Landroid/content/Intent;" "getCategories"
                               "()Ljava/util/Set;") :as "Ljava/lang/String;")
              (when (or
                      (dex-if-eqz categories)
                      (not (dex-if-nez (dex-invoke-interface categories "Ljava/util/List;" "contains"
                                         "(Ljava/lang/Object;)Z" category))))
                (java-return 0))))
          (java-return 1)))))
  (:method "query"
      "(Ljava/util/List;Landroid/content/Intent;ILjava/util/function/BiConsumer;)Ljava/util/List;"
      (components intent flags set) (:private)
    (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
      (java-for-each (c "Ljava/util/List;" components :as "Landroid/content/pm/ComponentInfo;")
        (when (or
                (not (dex-if-nez (dex-invoke-direct this :self "matches"
                                   "(Landroid/content/pm/ComponentInfo;Landroid/content/Intent;)Z" c intent)))
                (and
                  (dex-if-eqz (dex-and-int flags (dex-sget "Landroid/content/pm/PackageManager;"
                                                   "MATCH_DISABLED_COMPONENTS" "I")))
                  (not (dex-if-nez (dex-invoke-direct this :self "enabled"
                                     "(Landroid/content/pm/ComponentInfo;)Z" c)))))
          (return-from continue))
        (let ((r (java-new "Landroid/content/pm/ResolveInfo;" "()V")))
          (dex-invoke-interface set "Ljava/util/function/BiConsumer;" "accept"
            "(Ljava/lang/Object;Ljava/lang/Object;)V" r c)
          (dex-iput-object r "Landroid/content/pm/ResolveInfo;" "resolvePackageName" "Ljava/lang/String;"
            (dex-iget-object c "Landroid/content/pm/PackageItemInfo;" "packageName" "Ljava/lang/String;"))
          (dex-iput-boolean r "Landroid/content/pm/ResolveInfo;" "isDefault" "Z" 1)
          (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" r)))
      (java-return out)))
  (:method "queryIntentActivities" "(Landroid/content/Intent;I)Ljava/util/List;" (intent flags) (:public)
    (java-return (dex-invoke-direct this :self "query"
                   "(Ljava/util/List;Landroid/content/Intent;ILjava/util/function/BiConsumer;)Ljava/util/List;"
                   (dex-iget-object (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                     "Lsnx/android/app/Package;" "activities" "Ljava/util/ArrayList;") intent flags
                   (dex-invoke-custom "Ljava/util/function/BiConsumer;" "accept"
                     "(Ljava/lang/Object;Ljava/lang/Object;)V"
                     (:invoke-static :self "lambda$queryIntentActivities$0"
                       "(Landroid/content/pm/ResolveInfo;Landroid/content/pm/ActivityInfo;)V")))))
  (:method "queryIntentServices" "(Landroid/content/Intent;I)Ljava/util/List;" (intent flags) (:public)
    (java-return (dex-invoke-direct this :self "query"
                   "(Ljava/util/List;Landroid/content/Intent;ILjava/util/function/BiConsumer;)Ljava/util/List;"
                   (dex-iget-object (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                     "Lsnx/android/app/Package;" "services" "Ljava/util/ArrayList;") intent flags
                   (dex-invoke-custom "Ljava/util/function/BiConsumer;" "accept"
                     "(Ljava/lang/Object;Ljava/lang/Object;)V"
                     (:invoke-static :self "lambda$queryIntentServices$1"
                       "(Landroid/content/pm/ResolveInfo;Landroid/content/pm/ServiceInfo;)V")))))
  (:method "queryBroadcastReceivers" "(Landroid/content/Intent;I)Ljava/util/List;" (intent flags) (:public)
    (java-return (dex-invoke-direct this :self "query"
                   "(Ljava/util/List;Landroid/content/Intent;ILjava/util/function/BiConsumer;)Ljava/util/List;"
                   (dex-iget-object (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                     "Lsnx/android/app/Package;" "receivers" "Ljava/util/ArrayList;") intent flags
                   (dex-invoke-custom "Ljava/util/function/BiConsumer;" "accept"
                     "(Ljava/lang/Object;Ljava/lang/Object;)V"
                     (:invoke-static :self "lambda$queryBroadcastReceivers$2"
                       "(Landroid/content/pm/ResolveInfo;Landroid/content/pm/ActivityInfo;)V")))))
  (:method "queryIntentContentProviders" "(Landroid/content/Intent;I)Ljava/util/List;" (intent flags)
      (:public)
    (java-return (dex-invoke-direct this :self "query"
                   "(Ljava/util/List;Landroid/content/Intent;ILjava/util/function/BiConsumer;)Ljava/util/List;"
                   (dex-iget-object (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                     "Lsnx/android/app/Package;" "providers" "Ljava/util/ArrayList;") intent flags
                   (dex-invoke-custom "Ljava/util/function/BiConsumer;" "accept"
                     "(Ljava/lang/Object;Ljava/lang/Object;)V"
                     (:invoke-static :self "lambda$queryIntentContentProviders$3"
                       "(Landroid/content/pm/ResolveInfo;Landroid/content/pm/ProviderInfo;)V")))))
  (:method "resolveActivity" "(Landroid/content/Intent;I)Landroid/content/pm/ResolveInfo;" (intent flags)
      (:public)
    (let ((l (dex-invoke-virtual this :self "queryIntentActivities"
               "(Landroid/content/Intent;I)Ljava/util/List;" intent flags)))
      (java-return (if (dex-if-nez (dex-invoke-interface l "Ljava/util/List;" "isEmpty" "()Z"))
                     0
                     (dex-check-cast "Landroid/content/pm/ResolveInfo;"
                       (dex-invoke-interface l "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0))))))
  (:method "resolveService" "(Landroid/content/Intent;I)Landroid/content/pm/ResolveInfo;" (intent flags)
      (:public)
    (let ((l (dex-invoke-virtual this :self "queryIntentServices"
               "(Landroid/content/Intent;I)Ljava/util/List;" intent flags)))
      (java-return (if (dex-if-nez (dex-invoke-interface l "Ljava/util/List;" "isEmpty" "()Z"))
                     0
                     (dex-check-cast "Landroid/content/pm/ResolveInfo;"
                       (dex-invoke-interface l "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0))))))
  (:method "getLaunchIntentForPackage" "(Ljava/lang/String;)Landroid/content/Intent;" (package-name) (:public)
    (let ((launcher (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                      "Lsnx/android/app/Package;" "launcher" "()Ljava/lang/String;")))
      (when (or
              (dex-if-eqz launcher)
              (not (dex-if-nez (dex-invoke-virtual package-name "Ljava/lang/String;" "equals"
                                 "(Ljava/lang/Object;)Z"
                                 (dex-invoke-virtual
                                   (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                                   "Lsnx/android/app/Package;" "name" "()Ljava/lang/String;")))))
        (java-return 0))
      (java-return (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (java-new "Landroid/content/Intent;" "(Ljava/lang/String;)V"
                           (dex-sget-object "Landroid/content/Intent;" "ACTION_MAIN" "Ljava/lang/String;"))
                         "Landroid/content/Intent;" "addCategory"
                         "(Ljava/lang/String;)Landroid/content/Intent;"
                         (dex-sget-object "Landroid/content/Intent;" "CATEGORY_LAUNCHER" "Ljava/lang/String;"))
                       "Landroid/content/Intent;" "setClassName"
                       "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;" package-name launcher)
                     "Landroid/content/Intent;" "addFlags" "(I)Landroid/content/Intent;"
                     (dex-sget "Landroid/content/Intent;" "FLAG_ACTIVITY_NEW_TASK" "I")))))
  (:method "checkPermission" "(Ljava/lang/String;Ljava/lang/String;)I" (perm-name package-name) (:public)
    (java-return (if (and
                       (dex-if-nez (dex-invoke-virtual
                                     (dex-invoke-virtual
                                       (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                                       "Lsnx/android/app/Package;" "name" "()Ljava/lang/String;")
                                     "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" package-name))
                       (dex-if-nez (dex-invoke-virtual
                                     (dex-iget-object
                                       (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                                       "Lsnx/android/app/Package;" "permissions" "Ljava/util/ArrayList;")
                                     "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" perm-name)))
                   (dex-sget "Landroid/content/pm/PackageManager;" "PERMISSION_GRANTED" "I")
                   (dex-sget "Landroid/content/pm/PackageManager;" "PERMISSION_DENIED" "I"))))
  (:method "hasSystemFeature" "(Ljava/lang/String;)Z" (feature-name) (:public)
    (java-return (block switch-1
                   (let ((%switch-2 feature-name))
                     (tagbody
                       (dex-string-switch %switch-2
                         (("android.hardware.touchscreen" "android.hardware.touchscreen.multitouch"
                            "android.hardware.screen.portrait" "android.hardware.screen.landscape"
                            "android.software.app_widgets" "android.hardware.faketouch"
                            "android.hardware.vulkan.level" "android.hardware.vulkan.version"
                            "android.hardware.wifi")
                          case-3) (:default case-4))
                       case-3
                       (return-from switch-1 1)
                       case-4
                       (return-from switch-1 0))))))
  (:method "setComponentEnabledSetting" "(Landroid/content/ComponentName;II)V"
      (component-name new-state flags) (:public :synchronized)
    (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
      "Lsnx/android/app/Package;" "setEnabledState" "(Landroid/content/ComponentName;I)V" component-name
      new-state))
  (:method "getComponentEnabledSetting" "(Landroid/content/ComponentName;)I" (component-name)
      (:public :synchronized)
    (java-return (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                   "Lsnx/android/app/Package;" "enabledState" "(Landroid/content/ComponentName;)I"
                   component-name)))
  (:method "setApplicationEnabledSetting" "(Ljava/lang/String;II)V" (package-name new-state flags) (:public))
  (:method "getApplicationEnabledSetting" "(Ljava/lang/String;)I" (package-name) (:public)
    (java-return (dex-sget "Landroid/content/pm/PackageManager;" "COMPONENT_ENABLED_STATE_DEFAULT" "I")))
  (:method "getInstallerPackageName" "(Ljava/lang/String;)Ljava/lang/String;" (package-name) (:public)
    (java-return 0))
  (:method "getApplicationLabel" "(Landroid/content/pm/ApplicationInfo;)Ljava/lang/CharSequence;" (info)
      (:public)
    (java-return (dex-invoke-virtual info "Landroid/content/pm/ApplicationInfo;" "loadLabel"
                   "(Landroid/content/pm/PackageManager;)Ljava/lang/CharSequence;" this)))
  (:method "getApplicationIcon" "(Landroid/content/pm/ApplicationInfo;)Landroid/graphics/drawable/Drawable;"
      (info) (:public)
    (java-return (java-new "Landroid/graphics/drawable/ColorDrawable;" "(I)V" 0)))
  (:method "getApplicationIcon" "(Ljava/lang/String;)Landroid/graphics/drawable/Drawable;" (package-name)
      (:public)
    (dex-invoke-static :self "check" "(Ljava/lang/String;)V" package-name)
    (java-return (java-new "Landroid/graphics/drawable/ColorDrawable;" "(I)V" 0)))
  (:method "getText" "(Ljava/lang/String;ILandroid/content/pm/ApplicationInfo;)Ljava/lang/CharSequence;"
      (package-name resid app-info) (:public)
    (dex-try
      (java-return (dex-invoke-virtual
                     (dex-invoke-static "Lsnx/android/app/App;" "resources"
                       "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;" "getText"
                     "(I)Ljava/lang/CharSequence;" resid))
      (:catch ("Landroid/content/res/Resources$NotFoundException;") e (java-return 0))))
  (:method "getResourcesForApplication"
      "(Landroid/content/pm/ApplicationInfo;)Landroid/content/res/Resources;" (app) (:public)
    (dex-invoke-static :self "check" "(Ljava/lang/String;)V"
      (dex-iget-object app "Landroid/content/pm/PackageItemInfo;" "packageName" "Ljava/lang/String;"))
    (java-return (dex-invoke-static "Lsnx/android/app/App;" "resources" "()Landroid/content/res/Resources;")))
  (:method "getResourcesForApplication" "(Ljava/lang/String;)Landroid/content/res/Resources;" (package-name)
      (:public)
    (dex-invoke-static :self "check" "(Ljava/lang/String;)V" package-name)
    (java-return (dex-invoke-static "Lsnx/android/app/App;" "resources" "()Landroid/content/res/Resources;")))
  (:method "getPackagesForUid" "(I)[Ljava/lang/String;" (uid) (:public)
    (java-return (if (dex-if-eq uid (dex-invoke-static "Landroid/os/Process;" "myUid" "()I"))
                   (java-array "[Ljava/lang/String;"
                     (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                       "Lsnx/android/app/Package;" "name" "()Ljava/lang/String;"))
                   0)))
  (:method "getNameForUid" "(I)Ljava/lang/String;" (uid) (:public)
    (java-return (if (dex-if-eq uid (dex-invoke-static "Landroid/os/Process;" "myUid" "()I"))
                   (dex-invoke-virtual (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                     "Lsnx/android/app/Package;" "name" "()Ljava/lang/String;")
                   0)))
  (:method "getPackageUid" "(Ljava/lang/String;I)I" (package-name flags) (:public)
    (dex-invoke-static :self "check" "(Ljava/lang/String;)V" package-name)
    (java-return (dex-invoke-static "Landroid/os/Process;" "myUid" "()I")))
  (:method "isSafeMode" "()Z" () (:public) (java-return 0))
  (:method "getPermissionInfo" "(Ljava/lang/String;I)Landroid/content/pm/PermissionInfo;" (perm-name flags)
      (:public)
    (let ((p (java-new "Landroid/content/pm/PermissionInfo;" "()V")))
      (dex-iput-object p "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;" perm-name)
      (dex-iput-object p "Landroid/content/pm/PackageItemInfo;" "packageName" "Ljava/lang/String;"
        (dex-const-string "android"))
      (java-return p)))
  (:method "checkSignatures" "(Ljava/lang/String;Ljava/lang/String;)I" (package-name1 package-name2) (:public)
    (java-return (if (and
                       (dex-if-nez (dex-invoke-virtual package-name1 "Ljava/lang/String;" "equals"
                                     "(Ljava/lang/Object;)Z" package-name2))
                       (dex-if-nez (dex-invoke-virtual package-name1 "Ljava/lang/String;" "equals"
                                     "(Ljava/lang/Object;)Z"
                                     (dex-invoke-virtual
                                       (dex-invoke-static :self "pkg" "()Lsnx/android/app/Package;")
                                       "Lsnx/android/app/Package;" "name" "()Ljava/lang/String;"))))
                   (dex-sget "Landroid/content/pm/PackageManager;" "SIGNATURE_MATCH" "I")
                   (dex-sget "Landroid/content/pm/PackageManager;" "SIGNATURE_UNKNOWN_PACKAGE" "I"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "instance" :self (java-new :self "()V")))
  (:method "lambda$queryIntentActivities$0"
      "(Landroid/content/pm/ResolveInfo;Landroid/content/pm/ActivityInfo;)V" (r c)
      (:private :static :synthetic)
    (let ((%value-1 c))
      (dex-iput-object r "Landroid/content/pm/ResolveInfo;" "activityInfo" "Landroid/content/pm/ActivityInfo;"
        %value-1)
      %value-1))
  (:method "lambda$queryIntentServices$1"
      "(Landroid/content/pm/ResolveInfo;Landroid/content/pm/ServiceInfo;)V" (r c)
      (:private :static :synthetic)
    (let ((%value-1 c))
      (dex-iput-object r "Landroid/content/pm/ResolveInfo;" "serviceInfo" "Landroid/content/pm/ServiceInfo;"
        %value-1)
      %value-1))
  (:method "lambda$queryBroadcastReceivers$2"
      "(Landroid/content/pm/ResolveInfo;Landroid/content/pm/ActivityInfo;)V" (r c)
      (:private :static :synthetic)
    (let ((%value-1 c))
      (dex-iput-object r "Landroid/content/pm/ResolveInfo;" "activityInfo" "Landroid/content/pm/ActivityInfo;"
        %value-1)
      %value-1))
  (:method "lambda$queryIntentContentProviders$3"
      "(Landroid/content/pm/ResolveInfo;Landroid/content/pm/ProviderInfo;)V" (r c)
      (:private :static :synthetic)
    (let ((%value-1 c))
      (dex-iput-object r "Landroid/content/pm/ResolveInfo;" "providerInfo" "Landroid/content/pm/ProviderInfo;"
        %value-1)
      %value-1)))
(java-class "Lsnx/android/app/Providers;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/app/Providers.java")
  (:field "byAuthority" "Ljava/util/HashMap;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "install" "()V" () (:public :static)
    (let ((providers (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                       (dex-iget-object
                         (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                         "Lsnx/android/app/Package;" "providers" "Ljava/util/ArrayList;"))))
      (dex-invoke-virtual providers "Ljava/util/ArrayList;" "sort" "(Ljava/util/Comparator;)V"
        (dex-invoke-custom "Ljava/util/Comparator;" "compare" "(Ljava/lang/Object;Ljava/lang/Object;)I"
          (:invoke-static :self "lambda$install$0"
            "(Landroid/content/pm/ProviderInfo;Landroid/content/pm/ProviderInfo;)I")))
      (java-for-each (info "Ljava/util/ArrayList;" providers :as "Landroid/content/pm/ProviderInfo;"
                       :by dex-invoke-virtual)
        (when (and
                (not (dex-if-nez (dex-iget-boolean info "Landroid/content/pm/ComponentInfo;" "enabled" "Z")))
                (dex-if-ne
                  (dex-invoke-virtual
                    (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                    "Lsnx/android/app/Package;" "enabledState" "(Landroid/content/ComponentName;)I"
                    (java-new "Landroid/content/ComponentName;" "(Ljava/lang/String;Ljava/lang/String;)V"
                      (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "packageName"
                        "Ljava/lang/String;")
                      (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;")))
                  1))
          (return-from continue))
        (let ((p 0))
          (dex-try
            (setq p (dex-invoke-virtual
                      (dex-invoke-static "Lsnx/android/app/App;" "factory"
                        "()Landroid/app/AppComponentFactory;") "Landroid/app/AppComponentFactory;"
                      "instantiateProvider"
                      "(Ljava/lang/ClassLoader;Ljava/lang/String;)Landroid/content/ContentProvider;"
                      (dex-invoke-static "Lsnx/android/app/App;" "classLoader" "()Ljava/lang/ClassLoader;")
                      (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;")))
            (:catch ("Ljava/lang/ReflectiveOperationException;") e
              (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                           (java-string "Unable to get provider "
                             ("Ljava/lang/String;" (dex-iget-object info
                                                     "Landroid/content/pm/PackageItemInfo;" "name"
                                                     "Ljava/lang/String;"))) e))))
          (let ((%monitor-3 (dex-sget-object :self "byAuthority" "Ljava/util/HashMap;")))
            (dex-monitor-enter %monitor-3)
            (unwind-protect
              (when (dex-if-nez (dex-iget-object info "Landroid/content/pm/ProviderInfo;" "authority"
                                  "Ljava/lang/String;"))
                (java-for-each (a "[Ljava/lang/String;" (dex-invoke-virtual
                                                          (dex-iget-object info
                                                            "Landroid/content/pm/ProviderInfo;" "authority"
                                                            "Ljava/lang/String;") "Ljava/lang/String;" "split"
                                                          "(Ljava/lang/String;)[Ljava/lang/String;"
                                                          (dex-const-string ";")))
                  (dex-check-cast "Landroid/content/ContentProvider;"
                    (dex-invoke-virtual (dex-sget-object :self "byAuthority" "Ljava/util/HashMap;")
                      "Ljava/util/HashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" a
                      p))))
              (dex-monitor-exit %monitor-3)))
          (dex-invoke-virtual p "Landroid/content/ContentProvider;" "attachInfo"
            "(Landroid/content/Context;Landroid/content/pm/ProviderInfo;)V"
            (dex-invoke-static "Lsnx/android/app/App;" "application" "()Landroid/app/Application;") info)))))
  (:method "system" "(Ljava/lang/String;)Landroid/content/ContentProvider;" (authority) (:private :static)
    (when (not (dex-if-nez (dex-invoke-virtual
                             (dex-sget-object "Lsnx/android/provider/ExternalStorageProvider;" "AUTHORITY"
                               "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                             authority)))
      (java-return 0))
    (let ((info (java-new "Landroid/content/pm/ProviderInfo;" "()V")))
      (dex-iput-object info "Landroid/content/pm/ProviderInfo;" "authority" "Ljava/lang/String;" authority)
      (dex-iput-object info "Landroid/content/pm/PackageItemInfo;" "packageName" "Ljava/lang/String;"
        (dex-const-string "com.android.externalstorage"))
      (dex-iput-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;"
        (dex-invoke-virtual (dex-const-class "Lsnx/android/provider/ExternalStorageProvider;")
          "Ljava/lang/Class;" "getName" "()Ljava/lang/String;"))
      (dex-iput-boolean info "Landroid/content/pm/ComponentInfo;" "exported" "Z" 1)
      (dex-iput-boolean info "Landroid/content/pm/ProviderInfo;" "grantUriPermissions" "Z" 1)
      (let ((p (java-new "Lsnx/android/provider/ExternalStorageProvider;" "()V")))
        (dex-invoke-virtual p "Landroid/content/ContentProvider;" "attachInfo"
          "(Landroid/content/Context;Landroid/content/pm/ProviderInfo;)V"
          (dex-invoke-static "Lsnx/android/app/App;" "application" "()Landroid/app/Application;") info)
        (dex-check-cast "Landroid/content/ContentProvider;"
          (dex-invoke-virtual (dex-sget-object :self "byAuthority" "Ljava/util/HashMap;")
            "Ljava/util/HashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" authority p))
        (java-return p))))
  (:method "get" "(Ljava/lang/String;)Landroid/content/ContentProvider;" (authority) (:static)
    (let ((%monitor-1 (dex-sget-object :self "byAuthority" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let ((p (dex-check-cast "Landroid/content/ContentProvider;"
                   (dex-invoke-virtual (dex-sget-object :self "byAuthority" "Ljava/util/HashMap;")
                     "Ljava/util/HashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" authority))))
          (java-return (if (dex-if-nez p)
                         p
                         (dex-invoke-static :self "system"
                           "(Ljava/lang/String;)Landroid/content/ContentProvider;" authority))))
        (dex-monitor-exit %monitor-1))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "byAuthority" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "lambda$install$0" "(Landroid/content/pm/ProviderInfo;Landroid/content/pm/ProviderInfo;)I" (a b)
      (:private :static :synthetic)
    (java-return (dex-invoke-static "Ljava/lang/Integer;" "compare" "(II)I"
                   (dex-iget b "Landroid/content/pm/ProviderInfo;" "initOrder" "I")
                   (dex-iget a "Landroid/content/pm/ProviderInfo;" "initOrder" "I")))))
(java-class "Lsnx/android/app/Services;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/app/Services.java")
  (:field "running" "Ljava/util/HashMap;" (:private :static :final))
  (:field "connections" "Ljava/util/IdentityHashMap;" (:private :static :final))
  (:field "main" "Landroid/os/Handler;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "resolve" "(Landroid/content/Intent;)Landroid/content/pm/ServiceInfo;" (intent) (:private :static)
    (let ((c (dex-invoke-virtual intent "Landroid/content/Intent;" "getComponent"
               "()Landroid/content/ComponentName;")))
      (when (dex-if-nez c)
        (java-return (dex-invoke-virtual
                       (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                       "Lsnx/android/app/Package;" "service"
                       "(Ljava/lang/String;)Landroid/content/pm/ServiceInfo;"
                       (dex-invoke-virtual c "Landroid/content/ComponentName;" "getClassName"
                         "()Ljava/lang/String;"))))
      (let ((r (dex-invoke-virtual
                 (dex-invoke-static "Lsnx/android/app/PackageManagerImpl;" "get"
                   "()Lsnx/android/app/PackageManagerImpl;") "Lsnx/android/app/PackageManagerImpl;"
                 "resolveService" "(Landroid/content/Intent;I)Landroid/content/pm/ResolveInfo;" intent 0)))
        (java-return (if (dex-if-nez r)
                       (dex-iget-object r "Landroid/content/pm/ResolveInfo;" "serviceInfo"
                         "Landroid/content/pm/ServiceInfo;")
                       0)))))
  (:method "create"
      "(Landroid/content/pm/ServiceInfo;Landroid/content/Intent;)Lsnx/android/app/Services$Running;"
      (info intent) (:private :static :synchronized)
    (let ((r (dex-check-cast "Lsnx/android/app/Services$Running;"
               (dex-invoke-virtual (dex-sget-object :self "running" "Ljava/util/HashMap;")
                 "Ljava/util/HashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                 (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;")))))
      (when (dex-if-nez r) (java-return r))
      (let ((s 0))
        (dex-try
          (setq s (dex-invoke-virtual
                    (dex-invoke-static "Lsnx/android/app/App;" "factory" "()Landroid/app/AppComponentFactory;")
                    "Landroid/app/AppComponentFactory;" "instantiateService"
                    "(Ljava/lang/ClassLoader;Ljava/lang/String;Landroid/content/Intent;)Landroid/app/Service;"
                    (dex-invoke-static "Lsnx/android/app/App;" "classLoader" "()Ljava/lang/ClassLoader;")
                    (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;")
                    intent))
          (:catch ("Ljava/lang/ReflectiveOperationException;") e
            (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                         (java-string "Unable to instantiate service "
                           ("Ljava/lang/String;" (dex-iget-object info "Landroid/content/pm/PackageItemInfo;"
                                                   "name" "Ljava/lang/String;"))) e))))
        (let ((base (dex-invoke-static "Lsnx/android/app/App;" "context" "(I)Lsnx/android/app/ContextImpl;" 0)))
          (dex-invoke-virtual s "Landroid/app/Service;" "attachService"
            "(Landroid/content/Context;Landroid/app/Application;)V" base
            (dex-invoke-static "Lsnx/android/app/App;" "application" "()Landroid/app/Application;"))
          (dex-invoke-virtual base "Lsnx/android/app/ContextImpl;" "setOuter" "(Landroid/content/Context;)V" s)
          (setq r (java-new "Lsnx/android/app/Services$Running;"
                    "(Landroid/app/Service;Landroid/content/pm/ServiceInfo;)V" s info))
          (dex-check-cast "Lsnx/android/app/Services$Running;"
            (dex-invoke-virtual (dex-sget-object :self "running" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
              "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
              (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;") r))
          (dex-invoke-virtual s "Landroid/app/Service;" "onCreate" "()V")
          (java-return r)))))
  (:method "get" "(Landroid/content/ComponentName;)Landroid/app/Service;" (c) (:public :static)
    (let ((info (dex-invoke-virtual
                  (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                  "Lsnx/android/app/Package;" "service" "(Ljava/lang/String;)Landroid/content/pm/ServiceInfo;"
                  (dex-invoke-virtual c "Landroid/content/ComponentName;" "getClassName"
                    "()Ljava/lang/String;"))))
      (java-return (if (dex-if-nez info)
                     (dex-iget-object
                       (dex-invoke-static :self "create"
                         "(Landroid/content/pm/ServiceInfo;Landroid/content/Intent;)Lsnx/android/app/Services$Running;"
                         info (dex-invoke-virtual (java-new "Landroid/content/Intent;" "()V")
                                "Landroid/content/Intent;" "setComponent"
                                "(Landroid/content/ComponentName;)Landroid/content/Intent;" c))
                       "Lsnx/android/app/Services$Running;" "service" "Landroid/app/Service;")
                     0))))
  (:method "start" "(Landroid/content/Intent;)Landroid/content/ComponentName;" (intent) (:static)
    (let ((info (dex-invoke-static :self "resolve"
                  "(Landroid/content/Intent;)Landroid/content/pm/ServiceInfo;" intent)))
      (when (dex-if-eqz info) (java-return 0))
      (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-static :self "lambda$start$0" "(Landroid/content/pm/ServiceInfo;Landroid/content/Intent;)V")
          info intent))
      (java-return (java-new "Landroid/content/ComponentName;" "(Ljava/lang/String;Ljava/lang/String;)V"
                     (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "packageName"
                       "Ljava/lang/String;")
                     (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;")))))
  (:method "stop" "(Landroid/content/Intent;)Z" (intent) (:static)
    (let ((info (dex-invoke-static :self "resolve"
                  "(Landroid/content/Intent;)Landroid/content/pm/ServiceInfo;" intent)))
      (let ((r 0))
        (let ((%monitor-1 (dex-const-class :self)))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (setq r (if (dex-if-nez info)
                      (dex-check-cast "Lsnx/android/app/Services$Running;"
                        (dex-invoke-virtual (dex-sget-object :self "running" "Ljava/util/HashMap;")
                          "Ljava/util/HashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                          (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name"
                            "Ljava/lang/String;")))
                      0))
            (dex-monitor-exit %monitor-1)))
        (when (dex-if-eqz r) (java-return 0))
        (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;"
          "post" "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-static :self "lambda$stop$1" "(Lsnx/android/app/Services$Running;)V") r))
        (java-return 1))))
  (:method "stop" "(Landroid/app/Service;)V" (service) (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$stop$2" "(Landroid/app/Service;)V") service)))
  (:method "stop" "(Lsnx/android/app/Services$Running;)V" (r) (:private :static)
    (dex-iput-boolean r "Lsnx/android/app/Services$Running;" "started" "Z" 0)
    (when (not (dex-if-nez (dex-invoke-virtual
                             (dex-iget-object r "Lsnx/android/app/Services$Running;" "connections"
                               "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "isEmpty" "()Z")))
      (java-return))
    (let ((%monitor-1 (dex-const-class :self)))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-check-cast "Lsnx/android/app/Services$Running;"
          (dex-invoke-virtual (dex-sget-object :self "running" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
            "remove" "(Ljava/lang/Object;)Ljava/lang/Object;"
            (dex-iget-object
              (dex-iget-object r "Lsnx/android/app/Services$Running;" "info"
                "Landroid/content/pm/ServiceInfo;") "Landroid/content/pm/PackageItemInfo;" "name"
              "Ljava/lang/String;")))
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-virtual
      (dex-iget-object r "Lsnx/android/app/Services$Running;" "service" "Landroid/app/Service;")
      "Landroid/app/Service;" "onDestroy" "()V"))
  (:method "bind" "(Landroid/content/Intent;Landroid/content/ServiceConnection;I)Z" (intent conn flags)
      (:static)
    (let ((info (dex-invoke-static :self "resolve"
                  "(Landroid/content/Intent;)Landroid/content/pm/ServiceInfo;" intent)))
      (when (dex-if-eqz info) (java-return 0))
      (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-static :self "lambda$bind$3"
            "(Landroid/content/pm/ServiceInfo;Landroid/content/Intent;Landroid/content/ServiceConnection;)V")
          info intent conn))
      (java-return 1)))
  (:method "unbind" "(Landroid/content/ServiceConnection;)V" (conn) (:static)
    (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$unbind$4" "(Landroid/content/ServiceConnection;)V") conn)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "running" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (dex-sput-object :self "connections" "Ljava/util/IdentityHashMap;"
      (java-new "Ljava/util/IdentityHashMap;" "()V"))
    (dex-sput-object :self "main" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
  (:method "lambda$start$0" "(Landroid/content/pm/ServiceInfo;Landroid/content/Intent;)V" (info intent)
      (:private :static :synthetic)
    (let ((r (dex-invoke-static :self "create"
               "(Landroid/content/pm/ServiceInfo;Landroid/content/Intent;)Lsnx/android/app/Services$Running;"
               info intent)))
      (dex-iput-boolean r "Lsnx/android/app/Services$Running;" "started" "Z" 1)
      (dex-invoke-virtual
        (dex-iget-object r "Lsnx/android/app/Services$Running;" "service" "Landroid/app/Service;")
        "Landroid/app/Service;" "onStartCommand" "(Landroid/content/Intent;II)I" intent 0
        (let* ((%old-1 (dex-iget r "Lsnx/android/app/Services$Running;" "startId" "I"))
               (%new-2 (dex-add-int %old-1 1)))
          (dex-iput r "Lsnx/android/app/Services$Running;" "startId" "I" %new-2)
          %new-2))))
  (:method "lambda$stop$1" "(Lsnx/android/app/Services$Running;)V" (r) (:private :static :synthetic)
    (dex-invoke-static :self "stop" "(Lsnx/android/app/Services$Running;)V" r))
  (:method "lambda$stop$2" "(Landroid/app/Service;)V" (service) (:private :static :synthetic)
    (let ((r 0))
      (let ((%monitor-1 (dex-const-class :self)))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (progn
            (setq r 0)
            (java-for-each (x "Ljava/util/Collection;"
                             (dex-invoke-virtual (dex-sget-object :self "running" "Ljava/util/HashMap;")
                               "Ljava/util/HashMap;" "values" "()Ljava/util/Collection;")
                             :as "Lsnx/android/app/Services$Running;")
              (when (dex-if-eq
                      (dex-iget-object x "Lsnx/android/app/Services$Running;" "service"
                        "Landroid/app/Service;") service)
                (setq r x))))
          (dex-monitor-exit %monitor-1)))
      (when (dex-if-nez r) (dex-invoke-static :self "stop" "(Lsnx/android/app/Services$Running;)V" r))))
  (:method "lambda$bind$3"
      "(Landroid/content/pm/ServiceInfo;Landroid/content/Intent;Landroid/content/ServiceConnection;)V"
      (info intent conn) (:private :static :synthetic)
    (let ((r (dex-invoke-static :self "create"
               "(Landroid/content/pm/ServiceInfo;Landroid/content/Intent;)Lsnx/android/app/Services$Running;"
               info intent)))
      (when (not (dex-if-nez (dex-iget-boolean r "Lsnx/android/app/Services$Running;" "bound" "Z")))
        (progn
          (dex-iput-object r "Lsnx/android/app/Services$Running;" "binder" "Landroid/os/IBinder;"
            (dex-invoke-virtual
              (dex-iget-object r "Lsnx/android/app/Services$Running;" "service" "Landroid/app/Service;")
              "Landroid/app/Service;" "onBind" "(Landroid/content/Intent;)Landroid/os/IBinder;" intent))
          (dex-iput-boolean r "Lsnx/android/app/Services$Running;" "bound" "Z" 1)))
      (dex-invoke-virtual
        (dex-iget-object r "Lsnx/android/app/Services$Running;" "connections" "Ljava/util/ArrayList;")
        "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" conn)
      (let ((%monitor-1 (dex-const-class :self)))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (dex-check-cast "Lsnx/android/app/Services$Running;"
            (dex-invoke-virtual (dex-sget-object :self "connections" "Ljava/util/IdentityHashMap;")
              "Ljava/util/IdentityHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
              conn r))
          (dex-monitor-exit %monitor-1)))
      (if (dex-if-nez (dex-iget-object r "Lsnx/android/app/Services$Running;" "binder" "Landroid/os/IBinder;"))
        (dex-invoke-interface conn "Landroid/content/ServiceConnection;" "onServiceConnected"
          "(Landroid/content/ComponentName;Landroid/os/IBinder;)V"
          (java-new "Landroid/content/ComponentName;" "(Ljava/lang/String;Ljava/lang/String;)V"
            (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "packageName" "Ljava/lang/String;")
            (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;"))
          (dex-iget-object r "Lsnx/android/app/Services$Running;" "binder" "Landroid/os/IBinder;"))
        (dex-invoke-interface conn "Landroid/content/ServiceConnection;" "onNullBinding"
          "(Landroid/content/ComponentName;)V"
          (java-new "Landroid/content/ComponentName;" "(Ljava/lang/String;Ljava/lang/String;)V"
            (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "packageName" "Ljava/lang/String;")
            (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;"))))))
  (:method "lambda$unbind$4" "(Landroid/content/ServiceConnection;)V" (conn) (:private :static :synthetic)
    (let ((r 0))
      (let ((%monitor-1 (dex-const-class :self)))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (setq r (dex-check-cast "Lsnx/android/app/Services$Running;"
                    (dex-invoke-virtual (dex-sget-object :self "connections" "Ljava/util/IdentityHashMap;")
                      "Ljava/util/IdentityHashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" conn)))
          (dex-monitor-exit %monitor-1)))
      (when (dex-if-eqz r) (java-return))
      (dex-invoke-virtual
        (dex-iget-object r "Lsnx/android/app/Services$Running;" "connections" "Ljava/util/ArrayList;")
        "Ljava/util/ArrayList;" "remove" "(Ljava/lang/Object;)Z" conn)
      (when (dex-if-nez (dex-invoke-virtual
                          (dex-iget-object r "Lsnx/android/app/Services$Running;" "connections"
                            "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "isEmpty" "()Z"))
        (progn
          (dex-invoke-virtual
            (dex-iget-object r "Lsnx/android/app/Services$Running;" "service" "Landroid/app/Service;")
            "Landroid/app/Service;" "onUnbind" "(Landroid/content/Intent;)Z"
            (dex-invoke-virtual (java-new "Landroid/content/Intent;" "()V") "Landroid/content/Intent;"
              "setComponent" "(Landroid/content/ComponentName;)Landroid/content/Intent;"
              (java-new "Landroid/content/ComponentName;" "(Ljava/lang/String;Ljava/lang/String;)V"
                (dex-iget-object
                  (dex-iget-object r "Lsnx/android/app/Services$Running;" "info"
                    "Landroid/content/pm/ServiceInfo;") "Landroid/content/pm/PackageItemInfo;" "packageName"
                  "Ljava/lang/String;")
                (dex-iget-object
                  (dex-iget-object r "Lsnx/android/app/Services$Running;" "info"
                    "Landroid/content/pm/ServiceInfo;") "Landroid/content/pm/PackageItemInfo;" "name"
                  "Ljava/lang/String;"))))
          (dex-iput-boolean r "Lsnx/android/app/Services$Running;" "bound" "Z" 0)
          (when (not (dex-if-nez (dex-iget-boolean r "Lsnx/android/app/Services$Running;" "started" "Z")))
            (dex-invoke-static :self "stop" "(Lsnx/android/app/Services$Running;)V" r)))))))
(java-class "Lsnx/android/app/Services$Running;"
  (:super "Ljava/lang/Object;" :access (:private :static :final) :source "snx/android/app/Services.java"
    :outer "Lsnx/android/app/Services;")
  (:field "service" "Landroid/app/Service;" (:final))
  (:field "info" "Landroid/content/pm/ServiceInfo;" (:final))
  (:field "started" "Z")
  (:field "startId" "I")
  (:field "binder" "Landroid/os/IBinder;")
  (:field "bound" "Z")
  (:field "connections" "Ljava/util/ArrayList;" (:final))
  (:method "<init>" "(Landroid/app/Service;Landroid/content/pm/ServiceInfo;)V" (service info) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "connections" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "service" "Landroid/app/Service;" service)
    (java-set-field "info" "Landroid/content/pm/ServiceInfo;" info)))
(java-class "Lsnx/android/app/SharedPreferencesImpl;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/content/SharedPreferences;") :access (:final)
    :source "snx/android/app/SharedPreferencesImpl.java")
  (:field "writer" "Ljava/util/concurrent/Executor;" (:private :static :final))
  (:field "NULL" "Ljava/lang/Object;" (:private :static :final))
  (:field "file" "Ljava/io/File;" (:private :final))
  (:field "map" "Ljava/util/HashMap;" (:private :final))
  (:field "listeners" "Ljava/util/WeakHashMap;" (:private :final))
  (:field "generation" "J" (:private))
  (:field "written" "J" (:private))
  (:method "<init>" "(Ljava/io/File;)V" (file) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "map" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "listeners" "Ljava/util/WeakHashMap;" (java-new "Ljava/util/WeakHashMap;" "()V"))
    (java-set-field "file" "Ljava/io/File;" file)
    (when (dex-if-nez (dex-invoke-virtual file "Ljava/io/File;" "exists" "()Z"))
      (dex-try
        (dex-invoke-direct this :self "read" "()V")
        (:catch ("Ljava/lang/Exception;") e
          (dex-invoke-static "Landroid/util/Log;" "w" "(Ljava/lang/String;Ljava/lang/String;)I"
            (dex-const-string "SharedPreferences")
            (java-string "cannot read " ("Ljava/lang/Object;" file) ": " ("Ljava/lang/Object;" e)))))))
  (:method "read" "()V" () (:private)
    :form
    (let ((e 0) (se 0))
      (block method
        (let ((factory (dex-invoke-static "Ljavax/xml/parsers/DocumentBuilderFactory;" "newInstance"
                         "()Ljavax/xml/parsers/DocumentBuilderFactory;")))
          (dex-invoke-virtual factory "Ljavax/xml/parsers/DocumentBuilderFactory;" "setExpandEntityReferences"
            "(Z)V" 0)
          (let ((root (dex-invoke-interface
                        (dex-invoke-virtual
                          (dex-invoke-virtual factory "Ljavax/xml/parsers/DocumentBuilderFactory;"
                            "newDocumentBuilder" "()Ljavax/xml/parsers/DocumentBuilder;")
                          "Ljavax/xml/parsers/DocumentBuilder;" "parse"
                          "(Ljava/io/File;)Lorg/w3c/dom/Document;" (java-field "file" "Ljava/io/File;"))
                        "Lorg/w3c/dom/Document;" "getDocumentElement" "()Lorg/w3c/dom/Element;")))
            (let* ((n (dex-invoke-interface root "Lorg/w3c/dom/Element;" "getFirstChild"
                        "()Lorg/w3c/dom/Node;")))
              (java-loop ((dex-if-nez n)
                          (setq n (dex-invoke-interface n "Lorg/w3c/dom/Node;" "getNextSibling"
                                    "()Lorg/w3c/dom/Node;")))
                (when (not (java-instance e "Lorg/w3c/dom/Element;" n)) (return-from continue))
                (let ((name (dex-invoke-interface e "Lorg/w3c/dom/Element;" "getAttribute"
                              "(Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "name"))))
                  (let ((value (dex-invoke-interface e "Lorg/w3c/dom/Element;" "getAttribute"
                                 "(Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "value"))))
                    (block break-3
                      (let ((%switch-4 (dex-invoke-interface e "Lorg/w3c/dom/Element;" "getTagName"
                                         "()Ljava/lang/String;")))
                        (tagbody
                          (dex-string-switch %switch-4 (("string") case-5) (("int") case-6) (("long") case-7)
                            (("float") case-8) (("boolean") case-9) (("set") case-10) (:default case-13))
                          case-5
                          (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                            "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
                            (dex-invoke-interface e "Lorg/w3c/dom/Element;" "getTextContent"
                              "()Ljava/lang/String;"))
                          (return-from break-3)
                          case-6
                          (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                            "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
                            (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                              (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                                value)))
                          (return-from break-3)
                          case-7
                          (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                            "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
                            (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                              (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;)J" value)))
                          (return-from break-3)
                          case-8
                          (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                            "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
                            (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;"
                              (dex-invoke-static "Ljava/lang/Float;" "parseFloat" "(Ljava/lang/String;)F"
                                value)))
                          (return-from break-3)
                          case-9
                          (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                            "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name
                            (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;"
                              (dex-invoke-static "Ljava/lang/Boolean;" "parseBoolean" "(Ljava/lang/String;)Z"
                                value)))
                          (return-from break-3)
                          case-10
                          (let ((set (java-new "Ljava/util/HashSet;" "()V")))
                            (let* ((s (dex-invoke-interface e "Lorg/w3c/dom/Element;" "getFirstChild"
                                        "()Lorg/w3c/dom/Node;")))
                              (java-loop ((dex-if-nez s)
                                          (setq s (dex-invoke-interface s "Lorg/w3c/dom/Node;"
                                                    "getNextSibling" "()Lorg/w3c/dom/Node;")))
                                (when (and
                                        (java-instance se "Lorg/w3c/dom/Element;" s)
                                        (dex-if-nez (dex-invoke-virtual
                                                      (dex-invoke-interface se "Lorg/w3c/dom/Element;"
                                                        "getTagName" "()Ljava/lang/String;")
                                                      "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                                      (dex-const-string "string"))))
                                  (dex-invoke-virtual set "Ljava/util/HashSet;" "add" "(Ljava/lang/Object;)Z"
                                    (dex-invoke-interface se "Lorg/w3c/dom/Element;" "getTextContent"
                                      "()Ljava/lang/String;")))))
                            (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                              "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name set))
                          (return-from break-3)
                          case-13
                          (return-from break-3)))))))))))))
  (:method "escape" "(Ljava/io/Writer;Ljava/lang/String;)V" (w s) (:private :static)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (let ((c (dex-invoke-virtual s "Ljava/lang/String;" "charAt" "(I)C" i)))
          (block break-3
            (let ((%switch-4 c))
              (tagbody
                (dex-sparse-switch %switch-4 ((38) case-5) ((60) case-6) ((62) case-7) ((34) case-8)
                  (:default case-9))
                case-5
                (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                  (dex-const-string "&amp;"))
                (return-from break-3)
                case-6
                (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                  (dex-const-string "&lt;"))
                (return-from break-3)
                case-7
                (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                  (dex-const-string "&gt;"))
                (return-from break-3)
                case-8
                (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                  (dex-const-string "&quot;"))
                (return-from break-3)
                case-9
                (if (and (and (dex-if-lt c 32) (dex-if-ne c 10)) (dex-if-ne c 9))
                  (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                    (java-string "&#" ("I" c) ";"))
                  (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(I)V" c))
                (return-from break-3))))))))
  (:method "write" "(Ljava/util/Map;J)V" (values generation) (:private)
    :form
    (let ((s 0) (set 0))
      (block method
        (let ((%monitor-1 (java-field "file" "Ljava/io/File;")))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (progn
              (when (dex-if-lez (dex-cmp-long generation (java-field "written" "J"))) (java-return))
              (let ((tmp (java-new "Ljava/io/File;" "(Ljava/lang/String;)V"
                           (java-string
                             ("Ljava/lang/String;" (dex-invoke-virtual (java-field "file" "Ljava/io/File;")
                                                     "Ljava/io/File;" "getPath" "()Ljava/lang/String;"))
                             ".tmp"))))
                (dex-try-with ((w (java-new "Ljava/io/OutputStreamWriter;"
                                    "(Ljava/io/OutputStream;Ljava/nio/charset/Charset;)V"
                                    (java-new "Ljava/io/FileOutputStream;" "(Ljava/io/File;)V" tmp)
                                    (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8"
                                      "Ljava/nio/charset/Charset;"))))
                  (progn
                    (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                      (dex-const-string (dex-utf16 60 63 120 109 108 32 118 101 114 115 105 111 110 61 39 49
                                          46 48 39 32 101 110 99 111 100 105 110 103 61 39 117 116 102 45 56
                                          39 32 115 116 97 110 100 97 108 111 110 101 61 39 121 101 115 39 32
                                          63 62 10 60 109 97 112 62 10)))
                    (java-for-each (e "Ljava/util/Set;"
                                     (dex-invoke-interface values "Ljava/util/Map;" "entrySet"
                                       "()Ljava/util/Set;") :as "Ljava/util/Map$Entry;")
                      (let ((v (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue"
                                 "()Ljava/lang/Object;")))
                        (let ((tag (if (dex-if-nez (dex-instance-of v "Ljava/lang/String;"))
                                     (dex-const-string "string")
                                     (if (dex-if-nez (dex-instance-of v "Ljava/lang/Integer;"))
                                       (dex-const-string "int")
                                       (if (dex-if-nez (dex-instance-of v "Ljava/lang/Long;"))
                                         (dex-const-string "long")
                                         (if (dex-if-nez (dex-instance-of v "Ljava/lang/Float;"))
                                           (dex-const-string "float")
                                           (if (dex-if-nez (dex-instance-of v "Ljava/lang/Boolean;"))
                                             (dex-const-string "boolean")
                                             (dex-const-string "set"))))))))
                          (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                            (java-string "    <" ("Ljava/lang/String;" tag) " name=\""))
                          (dex-invoke-static :self "escape" "(Ljava/io/Writer;Ljava/lang/String;)V" w
                            (dex-check-cast "Ljava/lang/String;"
                              (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;")))
                          (if (java-instance s "Ljava/lang/String;" v)
                            (progn
                              (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                                (dex-const-string "\">"))
                              (dex-invoke-static :self "escape" "(Ljava/io/Writer;Ljava/lang/String;)V" w s)
                              (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                                (dex-const-string (dex-utf16 60 47 115 116 114 105 110 103 62 10))))
                            (if (java-instance set "Ljava/util/Set;" v)
                              (progn
                                (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                                  (dex-const-string (dex-utf16 34 62 10)))
                                (java-for-each (s-2 "Ljava/util/Set;" set)
                                  (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                                    (dex-const-string "        <string>"))
                                  (dex-invoke-static :self "escape" "(Ljava/io/Writer;Ljava/lang/String;)V" w
                                    (dex-invoke-static "Ljava/lang/String;" "valueOf"
                                      "(Ljava/lang/Object;)Ljava/lang/String;" s-2))
                                  (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                                    (dex-const-string (dex-utf16 60 47 115 116 114 105 110 103 62 10))))
                                (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                                  (dex-const-string (dex-utf16 32 32 32 32 60 47 115 101 116 62 10))))
                              (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                                (java-string "\" value=\"" ("Ljava/lang/Object;" v)
                                  ("Ljava/lang/String;" (dex-const-string (dex-utf16 34 32 47 62 10))))))))))
                    (dex-invoke-virtual w "Ljava/io/Writer;" "write" "(Ljava/lang/String;)V"
                      (dex-const-string (dex-utf16 60 47 109 97 112 62 10))))
                  (:catch ("Ljava/io/IOException;") e-2
                    (dex-invoke-static "Landroid/util/Log;" "w" "(Ljava/lang/String;Ljava/lang/String;)I"
                      (dex-const-string "SharedPreferences")
                      (java-string "cannot write " ("Ljava/lang/Object;" (java-field "file" "Ljava/io/File;"))
                        ": " ("Ljava/lang/Object;" e-2)))
                    (java-return)))
                (when (dex-if-nez (dex-invoke-virtual tmp "Ljava/io/File;" "renameTo" "(Ljava/io/File;)Z"
                                    (java-field "file" "Ljava/io/File;")))
                  (java-set-field "written" "J" generation))))
            (dex-monitor-exit %monitor-1))))))
  (:method "getAll" "()Ljava/util/Map;" () (:public :synchronized)
    (java-return (java-new "Ljava/util/HashMap;" "(Ljava/util/Map;)V" (java-field "map" "Ljava/util/HashMap;"))))
  (:method "getString" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (key def-value)
      (:public :synchronized)
    (let ((v (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
      (java-return (if (dex-if-nez v) (dex-check-cast "Ljava/lang/String;" v) def-value))))
  (:method "getStringSet" "(Ljava/lang/String;Ljava/util/Set;)Ljava/util/Set;" (key def-values)
      (:public :synchronized)
    (let ((v (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
      (java-return (if (dex-if-nez v) (dex-check-cast "Ljava/util/Set;" v) def-values))))
  (:method "getInt" "(Ljava/lang/String;I)I" (key def-value) (:public :synchronized)
    (let ((v (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
      (java-return (if (dex-if-nez v)
                     (dex-invoke-virtual (dex-check-cast "Ljava/lang/Integer;" v) "Ljava/lang/Integer;"
                       "intValue" "()I")
                     def-value))))
  (:method "getLong" "(Ljava/lang/String;J)J" (key def-value) (:public :synchronized)
    (let ((v (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
      (java-return (if (dex-if-nez v)
                     (dex-invoke-virtual (dex-check-cast "Ljava/lang/Long;" v) "Ljava/lang/Long;" "longValue"
                       "()J")
                     def-value))))
  (:method "getFloat" "(Ljava/lang/String;F)F" (key def-value) (:public :synchronized)
    (let ((v (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
      (java-return (if (dex-if-nez v)
                     (dex-invoke-virtual (dex-check-cast "Ljava/lang/Float;" v) "Ljava/lang/Float;"
                       "floatValue" "()F")
                     def-value))))
  (:method "getBoolean" "(Ljava/lang/String;Z)Z" (key def-value) (:public :synchronized)
    (let ((v (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
               "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
      (java-return (if (dex-if-nez v)
                     (dex-invoke-virtual (dex-check-cast "Ljava/lang/Boolean;" v) "Ljava/lang/Boolean;"
                       "booleanValue" "()Z")
                     def-value))))
  (:method "contains" "(Ljava/lang/String;)Z" (key) (:public :synchronized)
    (java-return (dex-invoke-virtual (java-field "map" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                   "containsKey" "(Ljava/lang/Object;)Z" key)))
  (:method "edit" "()Landroid/content/SharedPreferences$Editor;" () (:public)
    (java-return (java-new "Lsnx/android/app/SharedPreferencesImpl$EditorImpl;"
                   "(Lsnx/android/app/SharedPreferencesImpl;)V" this)))
  (:method "registerOnSharedPreferenceChangeListener"
      "(Landroid/content/SharedPreferences$OnSharedPreferenceChangeListener;)V" (listener)
      (:public :synchronized)
    (dex-invoke-virtual (java-field "listeners" "Ljava/util/WeakHashMap;") "Ljava/util/WeakHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" listener
      (dex-sget-object :self "NULL" "Ljava/lang/Object;")))
  (:method "unregisterOnSharedPreferenceChangeListener"
      "(Landroid/content/SharedPreferences$OnSharedPreferenceChangeListener;)V" (listener)
      (:public :synchronized)
    (dex-invoke-virtual (java-field "listeners" "Ljava/util/WeakHashMap;") "Ljava/util/WeakHashMap;" "remove"
      "(Ljava/lang/Object;)Ljava/lang/Object;" listener))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "writer" "Ljava/util/concurrent/Executor;"
      (dex-invoke-static "Ljava/util/concurrent/Executors;" "newSingleThreadExecutor"
        "(Ljava/util/concurrent/ThreadFactory;)Ljava/util/concurrent/ExecutorService;"
        (dex-invoke-custom "Ljava/util/concurrent/ThreadFactory;" "newThread"
          "(Ljava/lang/Runnable;)Ljava/lang/Thread;"
          (:invoke-static :self "lambda$static$0" "(Ljava/lang/Runnable;)Ljava/lang/Thread;"))))
    (dex-sput-object :self "NULL" "Ljava/lang/Object;" (java-new "Ljava/lang/Object;" "()V")))
  (:method "lambda$static$0" "(Ljava/lang/Runnable;)Ljava/lang/Thread;" (r) (:private :static :synthetic)
    (let ((t% (java-new "Ljava/lang/Thread;" "(Ljava/lang/Runnable;Ljava/lang/String;)V" r
                (dex-const-string "SharedPreferences"))))
      (dex-invoke-virtual t% "Ljava/lang/Thread;" "setDaemon" "(Z)V" 1)
      (java-return t%))))
(java-class "Lsnx/android/app/SharedPreferencesImpl$Commit;"
  (:super "Ljava/lang/Record;" :access (:private :static :final)
    :source "snx/android/app/SharedPreferencesImpl.java" :outer "Lsnx/android/app/SharedPreferencesImpl;")
  (:field "values" "Ljava/util/HashMap;" (:private :final))
  (:field "generation" "J" (:private :final))
  (:field "keys" "Ljava/util/ArrayList;" (:private :final))
  (:field "listeners" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "(Ljava/util/HashMap;JLjava/util/ArrayList;Ljava/util/ArrayList;)V"
      (values generation keys listeners) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Record;" "<init>" "()V")))
(java-class "Lsnx/android/app/SharedPreferencesImpl$EditorImpl;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/content/SharedPreferences$Editor;")
    :access (:private :final) :source "snx/android/app/SharedPreferencesImpl.java"
    :outer "Lsnx/android/app/SharedPreferencesImpl;")
  (:field "this$0" "Lsnx/android/app/SharedPreferencesImpl;" (:final :synthetic))
  (:field "changes" "Ljava/util/HashMap;" (:private :final))
  (:field "clear" "Z" (:private))
  (:method "<init>" "(Lsnx/android/app/SharedPreferencesImpl;)V" (%outer) (:private :constructor)
    (java-set-field "this$0" "Lsnx/android/app/SharedPreferencesImpl;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "changes" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "putString" "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;"
      (key value) (:public :synchronized)
    (dex-invoke-virtual (java-field "changes" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (if (dex-if-nez value)
        value
        (dex-sget-object "Lsnx/android/app/SharedPreferencesImpl;" "NULL" "Ljava/lang/Object;")))
    (java-return this))
  (:method "putStringSet" "(Ljava/lang/String;Ljava/util/Set;)Landroid/content/SharedPreferences$Editor;"
      (key values) (:public :synchronized)
    (dex-invoke-virtual (java-field "changes" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (if (dex-if-nez values)
        (dex-invoke-static "Ljava/util/Collections;" "unmodifiableSet" "(Ljava/util/Set;)Ljava/util/Set;"
          (java-new "Ljava/util/HashSet;" "(Ljava/util/Collection;)V" values))
        (dex-sget-object "Lsnx/android/app/SharedPreferencesImpl;" "NULL" "Ljava/lang/Object;")))
    (java-return this))
  (:method "putInt" "(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;" (key value)
      (:public :synchronized)
    (dex-invoke-virtual (java-field "changes" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value))
    (java-return this))
  (:method "putLong" "(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;" (key value)
      (:public :synchronized)
    (dex-invoke-virtual (java-field "changes" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value))
    (java-return this))
  (:method "putFloat" "(Ljava/lang/String;F)Landroid/content/SharedPreferences$Editor;" (key value)
      (:public :synchronized)
    (dex-invoke-virtual (java-field "changes" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;" value))
    (java-return this))
  (:method "putBoolean" "(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;" (key value)
      (:public :synchronized)
    (dex-invoke-virtual (java-field "changes" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" value))
    (java-return this))
  (:method "remove" "(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;" (key)
      (:public :synchronized)
    (dex-invoke-virtual (java-field "changes" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-sget-object "Lsnx/android/app/SharedPreferencesImpl;" "NULL" "Ljava/lang/Object;"))
    (java-return this))
  (:method "clear" "()Landroid/content/SharedPreferences$Editor;" () (:public :synchronized)
    (java-set-field "clear" "Z" 1)
    (java-return this))
  (:method "commitToMemory" "()Lsnx/android/app/SharedPreferencesImpl$Commit;" () (:private)
    (let ((keys (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((notify 0))
        (let ((copy 0))
          (let ((g 0))
            (let ((%monitor-1 (java-field "this$0" "Lsnx/android/app/SharedPreferencesImpl;")))
              (dex-monitor-enter %monitor-1)
              (unwind-protect
                (progn
                  (let ((%monitor-2 this))
                    (dex-monitor-enter %monitor-2)
                    (unwind-protect
                      (progn
                        (when (and
                                (dex-if-nez (java-field "clear" "Z"))
                                (not (dex-if-nez (dex-invoke-virtual
                                                   (dex-iget-object
                                                     (java-field "this$0"
                                                       "Lsnx/android/app/SharedPreferencesImpl;")
                                                     "Lsnx/android/app/SharedPreferencesImpl;" "map"
                                                     "Ljava/util/HashMap;") "Ljava/util/HashMap;" "isEmpty"
                                                   "()Z"))))
                          (dex-invoke-virtual
                            (dex-iget-object (java-field "this$0" "Lsnx/android/app/SharedPreferencesImpl;")
                              "Lsnx/android/app/SharedPreferencesImpl;" "map" "Ljava/util/HashMap;")
                            "Ljava/util/HashMap;" "clear" "()V"))
                        (java-for-each (e "Ljava/util/Set;"
                                         (dex-invoke-virtual (java-field "changes" "Ljava/util/HashMap;")
                                           "Ljava/util/HashMap;" "entrySet" "()Ljava/util/Set;")
                                         :as "Ljava/util/Map$Entry;")
                          (let ((v (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue"
                                     "()Ljava/lang/Object;")))
                            (when (dex-if-nez (if (dex-if-eq v (dex-sget-object
                                                                 "Lsnx/android/app/SharedPreferencesImpl;"
                                                                 "NULL" "Ljava/lang/Object;"))
                                                (b2i (dex-if-nez (dex-invoke-virtual
                                                                   (dex-iget-object
                                                                     (java-field "this$0"
                                                                       "Lsnx/android/app/SharedPreferencesImpl;")
                                                                     "Lsnx/android/app/SharedPreferencesImpl;"
                                                                     "map" "Ljava/util/HashMap;")
                                                                   "Ljava/util/HashMap;" "remove"
                                                                   "(Ljava/lang/Object;)Ljava/lang/Object;"
                                                                   (dex-check-cast "Ljava/lang/String;"
                                                                     (dex-invoke-interface e
                                                                       "Ljava/util/Map$Entry;" "getKey"
                                                                       "()Ljava/lang/Object;")))))
                                                (b2i (not (dex-if-nez (dex-invoke-virtual v
                                                                        "Ljava/lang/Object;" "equals"
                                                                        "(Ljava/lang/Object;)Z"
                                                                        (dex-invoke-virtual
                                                                          (dex-iget-object
                                                                            (java-field "this$0"
                                                                              "Lsnx/android/app/SharedPreferencesImpl;")
                                                                            "Lsnx/android/app/SharedPreferencesImpl;"
                                                                            "map" "Ljava/util/HashMap;")
                                                                          "Ljava/util/HashMap;" "put"
                                                                          "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                                                                          (dex-check-cast "Ljava/lang/String;"
                                                                            (dex-invoke-interface e
                                                                              "Ljava/util/Map$Entry;" "getKey"
                                                                              "()Ljava/lang/Object;")) v)))))))
                              (dex-invoke-virtual keys "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                                (dex-check-cast "Ljava/lang/String;"
                                  (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey"
                                    "()Ljava/lang/Object;"))))))
                        (dex-invoke-virtual (java-field "changes" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                          "clear" "()V")
                        (java-set-field "clear" "Z" 0))
                      (dex-monitor-exit %monitor-2)))
                  (setq copy (java-new "Ljava/util/HashMap;" "(Ljava/util/Map;)V"
                               (dex-iget-object
                                 (java-field "this$0" "Lsnx/android/app/SharedPreferencesImpl;")
                                 "Lsnx/android/app/SharedPreferencesImpl;" "map" "Ljava/util/HashMap;")))
                  (setq g (let* ((%object-6 (java-field "this$0" "Lsnx/android/app/SharedPreferencesImpl;")))
                            (let* ((%old-7 (dex-iget-wide %object-6 "Lsnx/android/app/SharedPreferencesImpl;"
                                             "generation" "J"))
                                   (%new-8 (dex-add-long %old-7 1)))
                              (dex-iput-wide %object-6 "Lsnx/android/app/SharedPreferencesImpl;" "generation"
                                "J" %new-8)
                              %new-8)))
                  (setq notify (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                                 (dex-invoke-virtual
                                   (dex-iget-object
                                     (java-field "this$0" "Lsnx/android/app/SharedPreferencesImpl;")
                                     "Lsnx/android/app/SharedPreferencesImpl;" "listeners"
                                     "Ljava/util/WeakHashMap;") "Ljava/util/WeakHashMap;" "keySet"
                                   "()Ljava/util/Set;"))))
                (dex-monitor-exit %monitor-1)))
            (java-return (java-new "Lsnx/android/app/SharedPreferencesImpl$Commit;"
                           "(Ljava/util/HashMap;JLjava/util/ArrayList;Ljava/util/ArrayList;)V" copy g keys
                           notify)))))))
  (:method "notifyListeners" "(Lsnx/android/app/SharedPreferencesImpl$Commit;)V" (m) (:private)
    (let ((keys (dex-invoke-virtual m "Lsnx/android/app/SharedPreferencesImpl$Commit;" "keys"
                  "()Ljava/util/ArrayList;")))
      (let ((notify (dex-invoke-virtual m "Lsnx/android/app/SharedPreferencesImpl$Commit;" "listeners"
                      "()Ljava/util/ArrayList;")))
        (when (or
                (dex-if-nez (dex-invoke-virtual keys "Ljava/util/ArrayList;" "isEmpty" "()Z"))
                (dex-if-nez (dex-invoke-virtual notify "Ljava/util/ArrayList;" "isEmpty" "()Z")))
          (java-return))
        (let ((r (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                   (:invoke-static :self "lambda$notifyListeners$0"
                     "(Ljava/util/ArrayList;Ljava/util/ArrayList;)V") keys notify)))
          (if (dex-if-eq (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")
                (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
            (dex-invoke-interface r "Ljava/lang/Runnable;" "run" "()V")
            (dex-invoke-virtual
              (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
              "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z" r))))))
  (:method "commit" "()Z" () (:public)
    (let ((m (dex-invoke-direct this :self "commitToMemory" "()Lsnx/android/app/SharedPreferencesImpl$Commit;")))
      (dex-invoke-direct (java-field "this$0" "Lsnx/android/app/SharedPreferencesImpl;")
        "Lsnx/android/app/SharedPreferencesImpl;" "write" "(Ljava/util/Map;J)V"
        (dex-invoke-virtual m "Lsnx/android/app/SharedPreferencesImpl$Commit;" "values"
          "()Ljava/util/HashMap;")
        (dex-invoke-virtual m "Lsnx/android/app/SharedPreferencesImpl$Commit;" "generation" "()J"))
      (dex-invoke-direct this :self "notifyListeners" "(Lsnx/android/app/SharedPreferencesImpl$Commit;)V" m)
      (java-return 1)))
  (:method "apply" "()V" () (:public)
    (let ((m (dex-invoke-direct this :self "commitToMemory" "()Lsnx/android/app/SharedPreferencesImpl$Commit;")))
      (dex-invoke-interface
        (dex-sget-object "Lsnx/android/app/SharedPreferencesImpl;" "writer" "Ljava/util/concurrent/Executor;")
        "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-direct :self "lambda$apply$1" "(Lsnx/android/app/SharedPreferencesImpl$Commit;)V") this m))
      (dex-invoke-direct this :self "notifyListeners" "(Lsnx/android/app/SharedPreferencesImpl$Commit;)V" m)))
  (:method "lambda$notifyListeners$0" "(Ljava/util/ArrayList;Ljava/util/ArrayList;)V" (keys notify)
      (:private :static :synthetic)
    (java-for-each (k "Ljava/util/ArrayList;" keys :as "Ljava/lang/String;" :by dex-invoke-virtual)
      (java-for-each (l "Ljava/util/ArrayList;" notify
                       :as "Landroid/content/SharedPreferences$OnSharedPreferenceChangeListener;"
                       :by dex-invoke-virtual)
        (dex-invoke-interface l "Landroid/content/SharedPreferences$OnSharedPreferenceChangeListener;"
          "onSharedPreferenceChanged" "(Landroid/content/SharedPreferences;Ljava/lang/String;)V"
          (java-field "this$0" "Lsnx/android/app/SharedPreferencesImpl;") k))))
  (:method "lambda$apply$1" "(Lsnx/android/app/SharedPreferencesImpl$Commit;)V" (m) (:private :synthetic)
    (dex-invoke-direct (java-field "this$0" "Lsnx/android/app/SharedPreferencesImpl;")
      "Lsnx/android/app/SharedPreferencesImpl;" "write" "(Ljava/util/Map;J)V"
      (dex-invoke-virtual m "Lsnx/android/app/SharedPreferencesImpl$Commit;" "values" "()Ljava/util/HashMap;")
      (dex-invoke-virtual m "Lsnx/android/app/SharedPreferencesImpl$Commit;" "generation" "()J"))))
(java-class "Lsnx/android/app/SystemServices;"
  (:super "Ljava/lang/Object;" :access (:final) :source "snx/android/app/SystemServices.java")
  (:field "services" "Ljava/util/Map;" (:private :static :final))
  (:field "clipboardManager" "Landroid/content/ClipboardManager;" (:private :static))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "clipboard" "()Landroid/content/ClipboardManager;" () (:private :static :synchronized)
    (when (dex-if-eqz (dex-sget-object :self "clipboardManager" "Landroid/content/ClipboardManager;"))
      (dex-sput-object :self "clipboardManager" "Landroid/content/ClipboardManager;"
        (java-new "Landroid/content/ClipboardManager;" "()V")))
    (java-return (dex-sget-object :self "clipboardManager" "Landroid/content/ClipboardManager;")))
  (:method "make" "(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/Object;" (context name) (:static)
    (let ((e (dex-check-cast "Lsnx/android/app/SystemServices$Entry;"
               (dex-invoke-interface (dex-sget-object :self "services" "Ljava/util/Map;") "Ljava/util/Map;"
                 "get" "(Ljava/lang/Object;)Ljava/lang/Object;" name))))
      (java-return (if (dex-if-nez e)
                     (dex-invoke-interface
                       (dex-invoke-virtual e "Lsnx/android/app/SystemServices$Entry;" "make"
                         "()Ljava/util/function/Function;") "Ljava/util/function/Function;" "apply"
                       "(Ljava/lang/Object;)Ljava/lang/Object;" context)
                     0))))
  (:method "name" "(Ljava/lang/Class;)Ljava/lang/String;" (type) (:static)
    (java-for-each (e "Ljava/util/Set;"
                     (dex-invoke-interface (dex-sget-object :self "services" "Ljava/util/Map;")
                       "Ljava/util/Map;" "entrySet" "()Ljava/util/Set;") :as "Ljava/util/Map$Entry;")
      (when (dex-if-eq
              (dex-invoke-virtual
                (dex-check-cast "Lsnx/android/app/SystemServices$Entry;"
                  (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue" "()Ljava/lang/Object;"))
                "Lsnx/android/app/SystemServices$Entry;" "type" "()Ljava/lang/Class;") type)
        (java-return (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;")))))
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "services" "Ljava/util/Map;"
      (dex-invoke-static "Ljava/util/Map;" "ofEntries" "([Ljava/util/Map$Entry;)Ljava/util/Map;"
        (java-array "[Ljava/util/Map$Entry;"
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "WINDOW_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/view/WindowManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:new-instance "Lsnx/android/app/WindowManagerImpl;" "<init>" "(Landroid/content/Context;)V"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "LAYOUT_INFLATER_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/view/LayoutInflater;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static "Landroid/view/LayoutInflater;" "create"
                  "(Landroid/content/Context;)Landroid/view/LayoutInflater;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "ACTIVITY_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/ActivityManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$0" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "ALARM_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/AlarmManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$1" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "NOTIFICATION_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/NotificationManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$2" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "APP_OPS_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/AppOpsManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$3" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "KEYGUARD_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/KeyguardManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$4" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "UI_MODE_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/UiModeManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$5" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "CONNECTIVITY_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/net/ConnectivityManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$6" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "CLIPBOARD_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/content/ClipboardManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$7" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "INPUT_METHOD_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/view/inputmethod/InputMethodManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$8" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "ACCESSIBILITY_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/view/accessibility/AccessibilityManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$9" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "AUTOFILL_MANAGER_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/view/autofill/AutofillManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$10" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "CONTENT_CAPTURE_MANAGER_SERVICE"
              "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/view/contentcapture/ContentCaptureManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$11" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "POWER_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/os/PowerManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$12" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "SHORTCUT_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/content/pm/ShortcutManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$13" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "SENSOR_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/hardware/SensorManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$14" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "TELEPHONY_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/telephony/TelephonyManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$15" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "USER_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V" (dex-const-class "Landroid/os/UserManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$16" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "JOB_SCHEDULER_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/job/JobScheduler;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$17" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "AUDIO_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/media/AudioManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$18" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "LOCATION_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/location/LocationManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$19" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "BATTERY_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/os/BatteryManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$20" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "DISPLAY_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/hardware/display/DisplayManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$21" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "INPUT_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/hardware/input/InputManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$22" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "WIFI_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/net/wifi/WifiManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$23" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "NSD_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/net/nsd/NsdManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$24" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "MEDIA_SESSION_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/media/session/MediaSessionManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$25" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "STORAGE_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/os/storage/StorageManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$26" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "BIOMETRIC_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/hardware/biometrics/BiometricManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$27" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "FINGERPRINT_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/hardware/fingerprint/FingerprintManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$28" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "CAMERA_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/hardware/camera2/CameraManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$29" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "USB_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/hardware/usb/UsbManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$30" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "CONSUMER_IR_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/hardware/ConsumerIrManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$31" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "MEDIA_PROJECTION_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/media/projection/MediaProjectionManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$32" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "TV_INPUT_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/media/tv/TvInputManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$33" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "RESTRICTIONS_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/content/RestrictionsManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$34" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "LAUNCHER_APPS_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/content/pm/LauncherApps;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$35" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "DROPBOX_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/os/DropBoxManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$36" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "DOWNLOAD_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/DownloadManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$37" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "LOCALE_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/LocaleManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$38" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "SEARCH_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/SearchManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$39" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "DEVICE_POLICY_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/admin/DevicePolicyManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$40" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "USAGE_STATS_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/usage/UsageStatsManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$41" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "ROLE_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/role/RoleManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$42" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "CREDENTIAL_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/credentials/CredentialManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$43" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "PRINT_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/print/PrintManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$44" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "VIBRATOR_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V" (dex-const-class "Landroid/os/Vibrator;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$45" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "VIBRATOR_MANAGER_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/os/VibratorManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static :self "lambda$static$46" "(Landroid/content/Context;)Ljava/lang/Object;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "WALLPAPER_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/app/WallpaperManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:invoke-static "Landroid/app/WallpaperManager;" "getInstance"
                  "(Landroid/content/Context;)Landroid/app/WallpaperManager;"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "CAPTIONING_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/view/accessibility/CaptioningManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:new-instance "Landroid/view/accessibility/CaptioningManager;" "<init>"
                  "(Landroid/content/Context;)V"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "TEXT_CLASSIFICATION_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/view/textclassifier/TextClassificationManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:new-instance "Landroid/view/textclassifier/TextClassificationManager;" "<init>"
                  "(Landroid/content/Context;)V"))))
          (dex-invoke-static "Ljava/util/Map;" "entry"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map$Entry;"
            (dex-sget-object "Landroid/content/Context;" "TEXT_SERVICES_MANAGER_SERVICE" "Ljava/lang/String;")
            (java-new "Lsnx/android/app/SystemServices$Entry;"
              "(Ljava/lang/Class;Ljava/util/function/Function;)V"
              (dex-const-class "Landroid/view/textservice/TextServicesManager;")
              (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                "(Ljava/lang/Object;)Ljava/lang/Object;"
                (:new-instance "Landroid/view/textservice/TextServicesManager;" "<init>"
                  "(Landroid/content/Context;)V"))))))))
  (:method "lambda$static$0" "(Landroid/content/Context;)Ljava/lang/Object;" (c) (:private :static :synthetic)
    (java-return (java-new "Landroid/app/ActivityManager;" "()V")))
  (:method "lambda$static$1" "(Landroid/content/Context;)Ljava/lang/Object;" (c) (:private :static :synthetic)
    (java-return (java-new "Landroid/app/AlarmManager;" "()V")))
  (:method "lambda$static$2" "(Landroid/content/Context;)Ljava/lang/Object;" (c) (:private :static :synthetic)
    (java-return (java-new "Landroid/app/NotificationManager;" "()V")))
  (:method "lambda$static$3" "(Landroid/content/Context;)Ljava/lang/Object;" (c) (:private :static :synthetic)
    (java-return (java-new "Landroid/app/AppOpsManager;" "()V")))
  (:method "lambda$static$4" "(Landroid/content/Context;)Ljava/lang/Object;" (c) (:private :static :synthetic)
    (java-return (java-new "Landroid/app/KeyguardManager;" "()V")))
  (:method "lambda$static$5" "(Landroid/content/Context;)Ljava/lang/Object;" (c) (:private :static :synthetic)
    (java-return (java-new "Landroid/app/UiModeManager;" "()V")))
  (:method "lambda$static$6" "(Landroid/content/Context;)Ljava/lang/Object;" (c) (:private :static :synthetic)
    (java-return (java-new "Landroid/net/ConnectivityManager;" "()V")))
  (:method "lambda$static$7" "(Landroid/content/Context;)Ljava/lang/Object;" (c) (:private :static :synthetic)
    (java-return (dex-invoke-static :self "clipboard" "()Landroid/content/ClipboardManager;")))
  (:method "lambda$static$8" "(Landroid/content/Context;)Ljava/lang/Object;" (c) (:private :static :synthetic)
    (java-return (java-new "Landroid/view/inputmethod/InputMethodManager;" "()V")))
  (:method "lambda$static$9" "(Landroid/content/Context;)Ljava/lang/Object;" (c) (:private :static :synthetic)
    (java-return (java-new "Landroid/view/accessibility/AccessibilityManager;" "()V")))
  (:method "lambda$static$10" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/view/autofill/AutofillManager;" "()V")))
  (:method "lambda$static$11" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return 0))
  (:method "lambda$static$12" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/os/PowerManager;" "()V")))
  (:method "lambda$static$13" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/content/pm/ShortcutManager;" "()V")))
  (:method "lambda$static$14" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/hardware/SensorManager;" "()V")))
  (:method "lambda$static$15" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/telephony/TelephonyManager;" "()V")))
  (:method "lambda$static$16" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/os/UserManager;" "()V")))
  (:method "lambda$static$17" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/app/job/JobScheduler$Local;" "(Landroid/content/Context;)V" c)))
  (:method "lambda$static$18" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/media/AudioManager;" "()V")))
  (:method "lambda$static$19" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/location/LocationManager;" "()V")))
  (:method "lambda$static$20" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/os/BatteryManager;" "()V")))
  (:method "lambda$static$21" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/hardware/display/DisplayManager;" "()V")))
  (:method "lambda$static$22" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/hardware/input/InputManager;" "()V")))
  (:method "lambda$static$23" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/net/wifi/WifiManager;" "()V")))
  (:method "lambda$static$24" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/net/nsd/NsdManager;" "()V")))
  (:method "lambda$static$25" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/media/session/MediaSessionManager;" "()V")))
  (:method "lambda$static$26" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/os/storage/StorageManager;" "()V")))
  (:method "lambda$static$27" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/hardware/biometrics/BiometricManager;" "()V")))
  (:method "lambda$static$28" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/hardware/fingerprint/FingerprintManager;" "()V")))
  (:method "lambda$static$29" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/hardware/camera2/CameraManager;" "()V")))
  (:method "lambda$static$30" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/hardware/usb/UsbManager;" "()V")))
  (:method "lambda$static$31" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/hardware/ConsumerIrManager;" "()V")))
  (:method "lambda$static$32" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/media/projection/MediaProjectionManager;" "()V")))
  (:method "lambda$static$33" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/media/tv/TvInputManager;" "()V")))
  (:method "lambda$static$34" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/content/RestrictionsManager;" "()V")))
  (:method "lambda$static$35" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/content/pm/LauncherApps;" "()V")))
  (:method "lambda$static$36" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/os/DropBoxManager;" "()V")))
  (:method "lambda$static$37" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/app/DownloadManager;" "()V")))
  (:method "lambda$static$38" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/app/LocaleManager;" "()V")))
  (:method "lambda$static$39" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/app/SearchManager;" "()V")))
  (:method "lambda$static$40" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/app/admin/DevicePolicyManager;" "()V")))
  (:method "lambda$static$41" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/app/usage/UsageStatsManager;" "()V")))
  (:method "lambda$static$42" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/app/role/RoleManager;" "()V")))
  (:method "lambda$static$43" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/credentials/CredentialManager;" "()V")))
  (:method "lambda$static$44" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/print/PrintManager;" "()V")))
  (:method "lambda$static$45" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (java-new "Lsnx/android/app/SystemServices$1;" "()V")))
  (:method "lambda$static$46" "(Landroid/content/Context;)Ljava/lang/Object;" (c)
      (:private :static :synthetic)
    (java-return (dex-invoke-static "Landroid/os/VibratorManager;" "none"
                   "(Landroid/os/Vibrator;)Landroid/os/VibratorManager;"
                   (dex-check-cast "Landroid/os/Vibrator;"
                     (dex-invoke-virtual c "Landroid/content/Context;" "getSystemService"
                       "(Ljava/lang/String;)Ljava/lang/Object;"
                       (dex-sget-object "Landroid/content/Context;" "VIBRATOR_SERVICE" "Ljava/lang/String;")))))))
(java-class "Lsnx/android/app/SystemServices$Entry;"
  (:super "Ljava/lang/Record;" :access (:private :static :final) :source "snx/android/app/SystemServices.java"
    :outer "Lsnx/android/app/SystemServices;")
  (:field "type" "Ljava/lang/Class;" (:private :final))
  (:field "make" "Ljava/util/function/Function;" (:private :final))
  (:method "<init>" "(Ljava/lang/Class;Ljava/util/function/Function;)V" (type make) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Record;" "<init>" "()V")))
(java-class "Lsnx/android/app/SystemServices$1;"
  (:super "Landroid/os/Vibrator;" :source "snx/android/app/SystemServices.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Landroid/os/Vibrator;" "<init>" "()V")))
(java-class "Lsnx/android/app/WindowManagerImpl;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/view/WindowManager;") :access (:final)
    :source "snx/android/app/WindowManagerImpl.java")
  (:field "roots" "Ljava/util/IdentityHashMap;" (:private :static :final))
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "context" "Landroid/content/Context;" context))
  (:method "display" "()Landroid/view/Display;" () (:private)
    (let ((d 0))
      (dex-try
        (setq d (if (dex-if-nez (java-field "context" "Landroid/content/Context;"))
                  (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                    "Landroid/content/Context;" "getDisplay" "()Landroid/view/Display;")
                  0))
        (:catch ("Ljava/lang/RuntimeException;") e))
      (java-return (if (dex-if-nez d)
                     d
                     (dex-sget-object "Landroid/view/Display;" "DEFAULT" "Landroid/view/Display;")))))
  (:method "getDefaultDisplay" "()Landroid/view/Display;" () (:public)
    (java-return (dex-invoke-direct this :self "display" "()Landroid/view/Display;")))
  (:method "addView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" (view params) (:public)
    :form
    (let ((lp 0))
      (block method
        (when (not (java-instance lp "Landroid/view/WindowManager$LayoutParams;" params))
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (dex-const-string "Params must be WindowManager.LayoutParams"))))
        (let ((%monitor-1 (dex-sget-object :self "roots" "Ljava/util/IdentityHashMap;")))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (progn
              (when (dex-if-nez (dex-invoke-virtual
                                  (dex-sget-object :self "roots" "Ljava/util/IdentityHashMap;")
                                  "Ljava/util/IdentityHashMap;" "containsKey" "(Ljava/lang/Object;)Z" view))
                (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                             (java-string "View " ("Ljava/lang/Object;" view)
                               " has already been added to the window manager."))))
              (dex-invoke-virtual view "Landroid/view/View;" "setLayoutParams"
                "(Landroid/view/ViewGroup$LayoutParams;)V" lp)
              (let ((display (dex-invoke-direct this :self "display" "()Landroid/view/Display;")))
                (when (not (dex-if-nez (dex-invoke-virtual display "Landroid/view/Display;" "isValid" "()Z")))
                  (dex-throw (java-new "Landroid/view/WindowManager$InvalidDisplayException;"
                               "(Ljava/lang/String;)V"
                               (java-string "Unable to add window: the display "
                                 ("Ljava/lang/Object;" display) " was removed"))))
                (let ((root (java-new "Landroid/view/ViewRootImpl;" "(Landroid/content/Context;)V"
                              (if (dex-if-nez (dex-invoke-virtual view "Landroid/view/View;" "getContext"
                                                "()Landroid/content/Context;"))
                                (dex-invoke-virtual view "Landroid/view/View;" "getContext"
                                  "()Landroid/content/Context;")
                                (java-field "context" "Landroid/content/Context;")))))
                  (dex-invoke-virtual root "Landroid/view/ViewRootImpl;" "setDisplay"
                    "(Landroid/view/Display;)V" display)
                  (dex-check-cast "Landroid/view/ViewRootImpl;"
                    (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/IdentityHashMap;")
                      "Ljava/util/IdentityHashMap;" "put"
                      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" view root))
                  (dex-invoke-virtual root "Landroid/view/ViewRootImpl;" "setView"
                    "(Landroid/view/View;Landroid/view/WindowManager$LayoutParams;Landroid/window/OnBackInvokedDispatcher;)V"
                    view lp 0))))
            (dex-monitor-exit %monitor-1))))))
  (:method "updateViewLayout" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" (view params)
      (:public)
    (dex-invoke-virtual view "Landroid/view/View;" "setLayoutParams"
      "(Landroid/view/ViewGroup$LayoutParams;)V" params)
    (dex-invoke-virtual view "Landroid/view/View;" "requestLayout" "()V"))
  (:method "removeView" "(Landroid/view/View;)V" (view) (:public)
    (dex-invoke-virtual this :self "removeViewImmediate" "(Landroid/view/View;)V" view))
  (:method "removeViewImmediate" "(Landroid/view/View;)V" (view) (:public)
    (let ((root 0))
      (let ((%monitor-1 (dex-sget-object :self "roots" "Ljava/util/IdentityHashMap;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (setq root (dex-check-cast "Landroid/view/ViewRootImpl;"
                       (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/IdentityHashMap;")
                         "Ljava/util/IdentityHashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" view)))
          (dex-monitor-exit %monitor-1)))
      (when (dex-if-eqz root)
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "View=" ("Ljava/lang/Object;" view) " not attached to window manager"))))
      (dex-invoke-virtual root "Landroid/view/ViewRootImpl;" "die" "()V")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "roots" "Ljava/util/IdentityHashMap;"
      (java-new "Ljava/util/IdentityHashMap;" "()V"))))
(java-class "Lsnx/android/db/SQLite;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/db/SQLite.java")
  (:field "OPEN_READONLY" "I" (:public :static :final) 1)
  (:field "OPEN_READWRITE" "I" (:public :static :final) 2)
  (:field "OPEN_CREATE" "I" (:public :static :final) 4)
  (:field "ROW" "I" (:public :static :final) 100)
  (:field "DONE" "I" (:public :static :final) 101)
  (:field "INTEGER" "I" (:public :static :final) 1)
  (:field "FLOAT" "I" (:public :static :final) 2)
  (:field "TEXT" "I" (:public :static :final) 3)
  (:field "BLOB" "I" (:public :static :final) 4)
  (:field "NULL" "I" (:public :static :final) 5)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:todo "open" "(Ljava/lang/String;I)J" (path flags) (:public :static :native))
  (:todo "close" "(J)V" (db) (:public :static :native))
  (:todo "prepare" "(JLjava/lang/String;)J" (db sql) (:public :static :native))
  (:todo "finalizeStatement" "(J)V" (statement) (:public :static :native))
  (:todo "reset" "(J)V" (statement) (:public :static :native))
  (:todo "clearBindings" "(J)V" (statement) (:public :static :native))
  (:todo "parameterCount" "(J)I" (statement) (:public :static :native))
  (:todo "bindNull" "(JI)V" (statement index) (:public :static :native))
  (:todo "bindLong" "(JIJ)V" (statement index value) (:public :static :native))
  (:todo "bindDouble" "(JID)V" (statement index value) (:public :static :native))
  (:todo "bindString" "(JILjava/lang/String;)V" (statement index value) (:public :static :native))
  (:todo "bindBlob" "(JI[B)V" (statement index value) (:public :static :native))
  (:todo "step" "(J)I" (statement) (:public :static :native))
  (:todo "columnCount" "(J)I" (statement) (:public :static :native))
  (:todo "columnName" "(JI)Ljava/lang/String;" (statement index) (:public :static :native))
  (:todo "columnType" "(JI)I" (statement index) (:public :static :native))
  (:todo "columnLong" "(JI)J" (statement index) (:public :static :native))
  (:todo "columnDouble" "(JI)D" (statement index) (:public :static :native))
  (:todo "columnString" "(JI)Ljava/lang/String;" (statement index) (:public :static :native))
  (:todo "columnBlob" "(JI)[B" (statement index) (:public :static :native))
  (:todo "changes" "(J)I" (db) (:public :static :native))
  (:todo "lastInsertRowId" "(J)J" (db) (:public :static :native))
  (:todo "readOnly" "(J)Z" (statement) (:public :static :native)))
(java-class "Lsnx/android/hwui/DisplayList;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/hwui/DisplayList.java")
  (:field "SAVE" "B" (:public :static :final) 1)
  (:field "RESTORE" "B" (:public :static :final) 2)
  (:field "TRANSLATE" "B" (:public :static :final) 4)
  (:field "SCALE" "B" (:public :static :final) 5)
  (:field "ROTATE" "B" (:public :static :final) 6)
  (:field "CONCAT" "B" (:public :static :final) 7)
  (:field "SET_MATRIX" "B" (:public :static :final) 8)
  (:field "CLIP_RECT" "B" (:public :static :final) 10)
  (:field "CLIP_PATH" "B" (:public :static :final) 11)
  (:field "DRAW_COLOR" "B" (:public :static :final) 12)
  (:field "DRAW_PAINT" "B" (:public :static :final) 13)
  (:field "DRAW_RECT" "B" (:public :static :final) 14)
  (:field "DRAW_RRECT" "B" (:public :static :final) 15)
  (:field "DRAW_OVAL" "B" (:public :static :final) 16)
  (:field "DRAW_CIRCLE" "B" (:public :static :final) 17)
  (:field "DRAW_ARC" "B" (:public :static :final) 18)
  (:field "DRAW_LINES" "B" (:public :static :final) 19)
  (:field "DRAW_POINTS" "B" (:public :static :final) 20)
  (:field "DRAW_PATH" "B" (:public :static :final) 21)
  (:field "DRAW_GLYPHS" "B" (:public :static :final) 22)
  (:field "DRAW_BITMAP" "B" (:public :static :final) 23)
  (:field "SAVE_LAYER" "B" (:public :static :final) 25)
  (:field "DRAW_DRRECT" "B" (:public :static :final) 26)
  (:field "NODE_BEGIN" "B" (:public :static :final) 30)
  (:field "NODE_END" "B" (:public :static :final) 31)
  (:field "segments" "Ljava/util/ArrayList;" (:final))
  (:field "children" "Ljava/util/ArrayList;" (:final))
  (:field "bitmaps" "Ljava/util/ArrayList;" (:final))
  (:field "current" "Lsnx/android/hwui/DisplayList$Writer;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "segments" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "children" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "bitmaps" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "current" "Lsnx/android/hwui/DisplayList$Writer;"
      (java-new "Lsnx/android/hwui/DisplayList$Writer;" "()V")))
  (:method "writer" "()Lsnx/android/hwui/DisplayList$Writer;" () (:public)
    (java-return (java-field "current" "Lsnx/android/hwui/DisplayList$Writer;")))
  (:method "isEmpty" "()Z" () (:public)
    (java-return (b2i (and
                        (and
                          (dex-if-nez (dex-invoke-virtual (java-field "segments" "Ljava/util/ArrayList;")
                                        "Ljava/util/ArrayList;" "isEmpty" "()Z"))
                          (dex-if-eqz (dex-invoke-virtual
                                        (java-field "current" "Lsnx/android/hwui/DisplayList$Writer;")
                                        "Lsnx/android/hwui/DisplayList$Writer;" "size" "()I")))
                        (dex-if-nez (dex-invoke-virtual (java-field "children" "Ljava/util/ArrayList;")
                                      "Ljava/util/ArrayList;" "isEmpty" "()Z"))))))
  (:method "clear" "()V" () (:public)
    (dex-invoke-virtual (java-field "segments" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V")
    (dex-invoke-virtual (java-field "children" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V")
    (dex-invoke-virtual (java-field "bitmaps" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V")
    (dex-invoke-virtual (java-field "current" "Lsnx/android/hwui/DisplayList$Writer;")
      "Lsnx/android/hwui/DisplayList$Writer;" "reset" "()V"))
  (:method "addChild" "(Landroid/graphics/RenderNode;)V" (node) (:public)
    (dex-invoke-virtual (java-field "segments" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-virtual (java-field "current" "Lsnx/android/hwui/DisplayList$Writer;")
        "Lsnx/android/hwui/DisplayList$Writer;" "toArray" "()[B"))
    (dex-invoke-virtual (java-field "current" "Lsnx/android/hwui/DisplayList$Writer;")
      "Lsnx/android/hwui/DisplayList$Writer;" "reset" "()V")
    (dex-invoke-virtual (java-field "children" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" node))
  (:method "addChildList" "(Lsnx/android/hwui/DisplayList;)V" (list) (:public)
    (dex-invoke-virtual (java-field "segments" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-virtual (java-field "current" "Lsnx/android/hwui/DisplayList$Writer;")
        "Lsnx/android/hwui/DisplayList$Writer;" "toArray" "()[B"))
    (dex-invoke-virtual (java-field "current" "Lsnx/android/hwui/DisplayList$Writer;")
      "Lsnx/android/hwui/DisplayList$Writer;" "reset" "()V")
    (dex-invoke-virtual (java-field "children" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-static "Landroid/graphics/RenderNode;" "ofList"
        "(Lsnx/android/hwui/DisplayList;)Landroid/graphics/RenderNode;" list)))
  (:method "addBitmap" "(Landroid/graphics/Bitmap;)V" (b) (:public)
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "bitmaps" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" b)))
      (dex-invoke-virtual (java-field "bitmaps" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" b)))
  (:method "finish" "()V" () (:public)
    (dex-invoke-virtual (java-field "segments" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-virtual (java-field "current" "Lsnx/android/hwui/DisplayList$Writer;")
        "Lsnx/android/hwui/DisplayList$Writer;" "toArray" "()[B"))
    (dex-invoke-virtual (java-field "current" "Lsnx/android/hwui/DisplayList$Writer;")
      "Lsnx/android/hwui/DisplayList$Writer;" "reset" "()V"))
  (:method "segmentCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "segments" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "segment" "(I)[B" (i) (:public)
    (java-return (dex-check-cast "[B" (dex-invoke-virtual (java-field "segments" "Ljava/util/ArrayList;")
                                        "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))
  (:method "childCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "children" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "child" "(I)Landroid/graphics/RenderNode;" (i) (:public)
    (java-return (dex-check-cast "Landroid/graphics/RenderNode;"
                   (dex-invoke-virtual (java-field "children" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                     "get" "(I)Ljava/lang/Object;" i))))
  (:method "bitmaps" "()Ljava/util/List;" () (:public)
    (java-return (java-field "bitmaps" "Ljava/util/ArrayList;"))))
(java-class "Lsnx/android/hwui/DisplayList$Writer;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "snx/android/hwui/DisplayList.java"
    :outer "Lsnx/android/hwui/DisplayList;")
  (:field "data" "[B" (:private))
  (:field "size" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "data" "[B" (dex-new-array "[B" 256)))
  (:method "size" "()I" () (:public) (java-return (java-field "size" "I")))
  (:method "reset" "()V" () (:public) (java-set-field "size" "I" 0))
  (:method "array" "()[B" () (:public) (java-return (java-field "data" "[B")))
  (:method "toArray" "()[B" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([BI)[B" (java-field "data" "[B")
                   (java-field "size" "I"))))
  (:method "need" "(I)V" (n) (:private)
    (when (dex-if-gt (dex-add-int (java-field "size" "I") n) (dex-array-length (java-field "data" "[B")))
      (java-set-field "data" "[B"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([BI)[B" (java-field "data" "[B")
          (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
            (dex-mul-int (dex-array-length (java-field "data" "[B")) 2)
            (dex-add-int (java-field "size" "I") n))))))
  (:method "u8" "(I)V" (v) (:public)
    (dex-invoke-direct this :self "need" "(I)V" 1)
    (let* ((%array-1 (java-field "data" "[B"))
           (%index-2 (let* ((%old-3 (java-field "size" "I")) (%new-4 (dex-add-int %old-3 1)))
                       (java-set-field "size" "I" %new-4)
                       %old-3)))
      (dex-aput-byte %array-1 %index-2 (dex-int-to-byte v))))
  (:method "i32" "(I)V" (v) (:public)
    (dex-invoke-direct this :self "need" "(I)V" 4)
    (let* ((%array-1 (java-field "data" "[B"))
           (%index-2 (let* ((%old-3 (java-field "size" "I")) (%new-4 (dex-add-int %old-3 1)))
                       (java-set-field "size" "I" %new-4)
                       %old-3)))
      (dex-aput-byte %array-1 %index-2 (dex-int-to-byte v)))
    (let* ((%array-5 (java-field "data" "[B"))
           (%index-6 (let* ((%old-7 (java-field "size" "I")) (%new-8 (dex-add-int %old-7 1)))
                       (java-set-field "size" "I" %new-8)
                       %old-7)))
      (dex-aput-byte %array-5 %index-6 (dex-int-to-byte (dex-shr-int v 8))))
    (let* ((%array-9 (java-field "data" "[B"))
           (%index-10 (let* ((%old-11 (java-field "size" "I")) (%new-12 (dex-add-int %old-11 1)))
                        (java-set-field "size" "I" %new-12)
                        %old-11)))
      (dex-aput-byte %array-9 %index-10 (dex-int-to-byte (dex-shr-int v 16))))
    (let* ((%array-13 (java-field "data" "[B"))
           (%index-14 (let* ((%old-15 (java-field "size" "I")) (%new-16 (dex-add-int %old-15 1)))
                        (java-set-field "size" "I" %new-16)
                        %old-15)))
      (dex-aput-byte %array-13 %index-14 (dex-int-to-byte (dex-shr-int v 24)))))
  (:method "f32" "(F)V" (v) (:public)
    (dex-invoke-virtual this :self "i32" "(I)V"
      (dex-invoke-static "Ljava/lang/Float;" "floatToRawIntBits" "(F)I" v)))
  (:method "u16" "(I)V" (v) (:public)
    (dex-invoke-direct this :self "need" "(I)V" 2)
    (let* ((%array-1 (java-field "data" "[B"))
           (%index-2 (let* ((%old-3 (java-field "size" "I")) (%new-4 (dex-add-int %old-3 1)))
                       (java-set-field "size" "I" %new-4)
                       %old-3)))
      (dex-aput-byte %array-1 %index-2 (dex-int-to-byte v)))
    (let* ((%array-5 (java-field "data" "[B"))
           (%index-6 (let* ((%old-7 (java-field "size" "I")) (%new-8 (dex-add-int %old-7 1)))
                       (java-set-field "size" "I" %new-8)
                       %old-7)))
      (dex-aput-byte %array-5 %index-6 (dex-int-to-byte (dex-shr-int v 8)))))
  (:method "bytes" "([BII)V" (b off n) (:public)
    (dex-invoke-direct this :self "need" "(I)V" n)
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V" b off
      (java-field "data" "[B") (java-field "size" "I") n)
    (java-set-field "size" "I" (dex-add-int (java-field "size" "I") n)))
  (:method "pad4" "()V" () (:public)
    (java-loop ((dex-if-nez (dex-and-int (java-field "size" "I") 3)))
      (dex-invoke-virtual this :self "u8" "(I)V" 0))))
(java-class "Lsnx/android/hwui/Image;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/hwui/Image.java")
  (:field "PNG" "I" (:public :static :final) 1)
  (:field "JPEG" "I" (:public :static :final) 2)
  (:field "WEBP" "I" (:public :static :final) 3)
  (:field "GIF" "I" (:public :static :final) 4)
  (:field "BMP" "I" (:public :static :final) 5)
  (:field "MIME_TYPES" "[Ljava/lang/String;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "mimeType" "(I)Ljava/lang/String;" (format) (:public :static)
    (java-return (if (and
                       (dex-if-gtz format)
                       (dex-if-lt format (dex-array-length (dex-sget-object :self "MIME_TYPES"
                                                             "[Ljava/lang/String;"))))
                   (dex-aget-object (dex-sget-object :self "MIME_TYPES" "[Ljava/lang/String;") format)
                   0)))
  (:todo "decode" "([BIIIF[I)[I" (data offset length sample scale info) (:public :static :native))
  (:todo "encode" "([IIIIIZ)[B" (pixels width height format quality alpha) (:public :static :native))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "MIME_TYPES" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" 0 (dex-const-string "image/png") (dex-const-string "image/jpeg")
        (dex-const-string "image/webp") (dex-const-string "image/gif") (dex-const-string "image/bmp")))))
(java-class "Lsnx/android/hwui/Pdf;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/hwui/Pdf.java")
  (:field "KAPPA" "F" (:private :static :final) (dex-const-float #x3F0D6289))
  (:field "pages" "Ljava/util/List;" (:private :final))
  (:field "fonts" "Ljava/util/Map;" (:private :final))
  (:field "images" "Ljava/util/List;" (:private :final))
  (:field "imageOf" "Ljava/util/Map;" (:private :final))
  (:field "alphas" "Ljava/util/TreeMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "pages" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "fonts" "Ljava/util/Map;" (java-new "Ljava/util/LinkedHashMap;" "()V"))
    (java-set-field "images" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "imageOf" "Ljava/util/Map;" (java-new "Ljava/util/LinkedHashMap;" "()V"))
    (java-set-field "alphas" "Ljava/util/TreeMap;" (java-new "Ljava/util/TreeMap;" "()V")))
  (:method "addPage" "(Lsnx/android/hwui/DisplayList;II)V" (list width height) (:public)
    (let ((out (java-new "Lsnx/android/hwui/Pdf$Writer;" "(Lsnx/android/hwui/Pdf;I)V" this height)))
      (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "finish" "()V")
      (dex-invoke-virtual out "Lsnx/android/hwui/Pdf$Writer;" "list" "(Lsnx/android/hwui/DisplayList;)V" list)
      (dex-invoke-interface (java-field "pages" "Ljava/util/List;") "Ljava/util/List;" "add"
        "(Ljava/lang/Object;)Z"
        (java-new "Lsnx/android/hwui/Pdf$Page;" "([BII)V"
          (dex-invoke-virtual out "Lsnx/android/hwui/Pdf$Writer;" "content" "()[B") width height))))
  (:method "pageCount" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "pages" "Ljava/util/List;") "Ljava/util/List;" "size" "()I")))
  (:method "paint" "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" (b) (:private :static)
    (let ((p (java-new "Lsnx/android/hwui/Pdf$Paint;" "()V")))
      (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "color" "I"
        (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I"))
      (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "style" "I"
        (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B"))
      (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "cap" "I"
        (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B"))
      (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "join" "I"
        (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B"))
      (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")
      (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "width" "F"
        (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F"))
      (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "miter" "F"
        (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F"))
      (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "blend" "I"
        (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B"))
      (let ((shader (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")))
        (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "filter" "I"
          (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B"))
        (let ((dashes (dex-and-int (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B") 255)))
          (when (dex-if-nez shader)
            (progn
              (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")
              (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")
              (let ((colors (dex-and-int (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getShort" "()S") 65535)))
                (dex-invoke-static :self "floats" "(Ljava/nio/ByteBuffer;I)[F" b (dex-add-int 6 9))
                (let ((r (dex-int-to-long 0)))
                  (let ((g (dex-int-to-long 0)))
                    (let ((bl (dex-int-to-long 0)))
                      (let ((a (dex-int-to-long 0)))
                        (let* ((i 0))
                          (java-loop ((dex-if-lt i colors) (setq i (dex-add-int i 1)))
                            (let ((c (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))
                              (setq a (dex-add-long a (dex-int-to-long (dex-ushr-int c 24))))
                              (setq r (dex-add-long r (dex-int-to-long (dex-and-int (dex-shr-int c 16) 255))))
                              (setq g (dex-add-long g (dex-int-to-long (dex-and-int (dex-shr-int c 8) 255))))
                              (setq bl (dex-add-long bl (dex-int-to-long (dex-and-int c 255)))))))
                        (let ((positions (b2i (dex-if-nez (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get"
                                                            "()B")))))
                          (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")
                          (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")
                          (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")
                          (when (dex-if-nez positions)
                            (dex-invoke-static :self "floats" "(Ljava/nio/ByteBuffer;I)[F" b colors))
                          (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")
                          (when (dex-if-gtz colors)
                            (let ((alpha (dex-div-int
                                           (dex-mul-int
                                             (dex-long-to-int (dex-div-long a (dex-int-to-long colors)))
                                             (dex-ushr-int
                                               (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "color" "I") 24))
                                           255)))
                              (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "color" "I"
                                (dex-or-int
                                  (dex-or-int
                                    (dex-or-int (dex-shl-int alpha 24)
                                      (dex-shl-int (dex-long-to-int (dex-div-long r (dex-int-to-long colors)))
                                        16)) (dex-shl-int
                                               (dex-long-to-int (dex-div-long g (dex-int-to-long colors))) 8))
                                  (dex-long-to-int (dex-div-long bl (dex-int-to-long colors)))))))))))))))
          (if (dex-if-eq (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "filter" "I") 1)
            (progn
              (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "filterColor" "I"
                (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I"))
              (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "filterBlend" "I"
                (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B"))
              (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")
              (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")
              (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B"))
            (when (dex-if-eq (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "filter" "I") 2)
              (dex-invoke-static :self "floats" "(Ljava/nio/ByteBuffer;I)[F" b 20)))
          (when (dex-if-gtz dashes)
            (progn
              (dex-iput p "Lsnx/android/hwui/Pdf$Paint;" "phase" "F"
                (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F"))
              (dex-iput-object p "Lsnx/android/hwui/Pdf$Paint;" "dash" "[F"
                (dex-invoke-static :self "floats" "(Ljava/nio/ByteBuffer;I)[F" b dashes))))
          (java-return p)))))
  (:method "n" "(F)Ljava/lang/String;" (v) (:private :static)
    (when (and
            (dex-if-eqz (dex-cmpl-float v (dex-long-to-float (dex-float-to-long v))))
            (dex-if-ltz (dex-cmpg-double
                          (dex-float-to-double (dex-invoke-static "Ljava/lang/Math;" "abs" "(F)F" v))
                          (dex-const-double #x41CDCD6500000000))))
      (java-return (dex-invoke-static "Ljava/lang/Long;" "toString" "(J)Ljava/lang/String;"
                     (dex-float-to-long v))))
    (let ((t% (dex-invoke-static "Ljava/lang/String;" "format"
                "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;") (dex-const-string "%.4f")
                (java-array "[Ljava/lang/Object;"
                  (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;" v)))))
      (setq t% (dex-invoke-virtual t% "Ljava/lang/String;" "replaceAll"
                 "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "0+$")
                 (dex-const-string "")))
      (java-return (if (dex-if-nez (dex-invoke-virtual t% "Ljava/lang/String;" "endsWith"
                                     "(Ljava/lang/String;)Z" (dex-const-string ".")))
                     (dex-invoke-virtual t% "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0
                       (dex-sub-int (dex-invoke-virtual t% "Ljava/lang/String;" "length" "()I") 1))
                     t%))))
  (:method "rgb" "(I)Ljava/lang/String;" (color) (:private :static)
    (java-return (java-string
                   ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                           (dex-div-float
                                             (dex-int-to-float (dex-and-int (dex-shr-int color 16) 255))
                                             (dex-const-float #x437F0000)))) " "
                   ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                           (dex-div-float
                                             (dex-int-to-float (dex-and-int (dex-shr-int color 8) 255))
                                             (dex-const-float #x437F0000)))) " "
                   ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                           (dex-div-float (dex-int-to-float (dex-and-int color 255))
                                             (dex-const-float #x437F0000)))))))
  (:method "rect" "(FFFF)Ljava/lang/String;" (l t% r b) (:private :static)
    (java-return (java-string ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" l))
                   " " ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" t%)) " "
                   ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                           (dex-sub-float r l))) " "
                   ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                           (dex-sub-float b t%)))
                   ("Ljava/lang/String;" (dex-const-string (dex-utf16 32 114 101 10))))))
  (:method "roundRect" "(FFFFFF)Ljava/lang/String;" (l t% r b rx ry) (:private :static)
    (setq rx (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F"
               (dex-invoke-static "Ljava/lang/Math;" "abs" "(F)F" rx)
               (dex-div-float (dex-sub-float r l) (dex-int-to-float 2))))
    (setq ry (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F"
               (dex-invoke-static "Ljava/lang/Math;" "abs" "(F)F" ry)
               (dex-div-float (dex-sub-float b t%) (dex-int-to-float 2))))
    (when (or
            (dex-if-lez (dex-cmpg-float rx (dex-int-to-float 0)))
            (dex-if-lez (dex-cmpg-float ry (dex-int-to-float 0))))
      (java-return (dex-invoke-static :self "rect" "(FFFF)Ljava/lang/String;" l t% r b)))
    (let ((kx (dex-mul-float rx (dex-sget :self "KAPPA" "F"))))
      (let ((ky (dex-mul-float ry (dex-sget :self "KAPPA" "F"))))
        (java-return (java-string
                       ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                               (dex-add-float l rx))) " "
                       ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" t%))
                       ("Ljava/lang/String;" (dex-const-string (dex-utf16 32 109 10)))
                       ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                               (dex-sub-float r rx))) " "
                       ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" t%))
                       ("Ljava/lang/String;" (dex-const-string (dex-utf16 32 108 10)))
                       ("Ljava/lang/String;" (dex-invoke-static :self "curve" "(FFFFFF)Ljava/lang/String;"
                                               (dex-add-float (dex-sub-float r rx) kx) t% r
                                               (dex-sub-float (dex-add-float t% ry) ky) r
                                               (dex-add-float t% ry)))
                       ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" r)) " "
                       ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                               (dex-sub-float b ry)))
                       ("Ljava/lang/String;" (dex-const-string (dex-utf16 32 108 10)))
                       ("Ljava/lang/String;" (dex-invoke-static :self "curve" "(FFFFFF)Ljava/lang/String;" r
                                               (dex-add-float (dex-sub-float b ry) ky)
                                               (dex-add-float (dex-sub-float r rx) kx) b (dex-sub-float r rx)
                                               b))
                       ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                               (dex-add-float l rx))) " "
                       ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" b))
                       ("Ljava/lang/String;" (dex-const-string (dex-utf16 32 108 10)))
                       ("Ljava/lang/String;" (dex-invoke-static :self "curve" "(FFFFFF)Ljava/lang/String;"
                                               (dex-sub-float (dex-add-float l rx) kx) b l
                                               (dex-add-float (dex-sub-float b ry) ky) l (dex-sub-float b ry)))
                       ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" l)) " "
                       ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                               (dex-add-float t% ry)))
                       ("Ljava/lang/String;" (dex-const-string (dex-utf16 32 108 10)))
                       ("Ljava/lang/String;" (dex-invoke-static :self "curve" "(FFFFFF)Ljava/lang/String;" l
                                               (dex-sub-float (dex-add-float t% ry) ky)
                                               (dex-sub-float (dex-add-float l rx) kx) t% (dex-add-float l rx)
                                               t%))
                       ("Ljava/lang/String;" (dex-const-string (dex-utf16 104 10))))))))
  (:method "oval" "(FFFF)Ljava/lang/String;" (l t% r b) (:private :static)
    (java-return (dex-invoke-static :self "roundRect" "(FFFFFF)Ljava/lang/String;" l t% r b
                   (dex-div-float (dex-sub-float r l) (dex-int-to-float 2))
                   (dex-div-float (dex-sub-float b t%) (dex-int-to-float 2)))))
  (:method "curve" "(FFFFFF)Ljava/lang/String;" (x1 y1 x2 y2 x3 y3) (:private :static)
    (java-return (java-string ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" x1))
                   " " ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" y1)) " "
                   ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" x2)) " "
                   ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" y2)) " "
                   ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" x3)) " "
                   ("Ljava/lang/String;" (dex-invoke-static :self "n" "(F)Ljava/lang/String;" y3))
                   ("Ljava/lang/String;" (dex-const-string (dex-utf16 32 99 10))))))
  (:method "arc" "(FFFFFFZZ)Ljava/lang/String;" (l t% r b start sweep center closed) (:private :static)
    (let ((cx (dex-div-float (dex-add-float l r) (dex-int-to-float 2))))
      (let ((cy (dex-div-float (dex-add-float t% b) (dex-int-to-float 2))))
        (let ((rx (dex-div-float (dex-sub-float r l) (dex-int-to-float 2))))
          (let ((ry (dex-div-float (dex-sub-float b t%) (dex-int-to-float 2))))
            (setq sweep (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-int-to-float -360)
                          (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F" (dex-int-to-float 360) sweep)))
            (let ((parts (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 1
                           (dex-double-to-int (dex-invoke-static "Ljava/lang/Math;" "ceil" "(D)D"
                                                (dex-float-to-double (dex-div-float
                                                                       (dex-invoke-static "Ljava/lang/Math;"
                                                                         "abs" "(F)F" sweep) (dex-int-to-float
                                                                                               90))))))))
              (let ((step (dex-div-double
                            (dex-invoke-static "Ljava/lang/Math;" "toRadians" "(D)D"
                              (dex-float-to-double sweep)) (dex-int-to-double parts))))
                (let ((a (dex-invoke-static "Ljava/lang/Math;" "toRadians" "(D)D" (dex-float-to-double start))))
                  (let ((k (dex-mul-double
                             (dex-div-double (dex-const-double #x4010000000000000) (dex-int-to-double 3))
                             (dex-invoke-static "Ljava/lang/Math;" "tan" "(D)D"
                               (dex-div-double step (dex-int-to-double 4))))))
                    (let ((s (java-new "Ljava/lang/StringBuilder;" "()V")))
                      (let ((x0 (dex-add-float cx (dex-mul-float rx (dex-double-to-float (dex-invoke-static
                                                                                           "Ljava/lang/Math;"
                                                                                           "cos" "(D)D" a))))))
                        (let ((y0 (dex-add-float cy (dex-mul-float ry (dex-double-to-float (dex-invoke-static
                                                                                             "Ljava/lang/Math;"
                                                                                             "sin" "(D)D" a))))))
                          (when (dex-if-nez center)
                            (dex-invoke-virtual
                              (dex-invoke-virtual
                                (dex-invoke-virtual
                                  (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                    (dex-invoke-static :self "n" "(F)Ljava/lang/String;" cx))
                                  "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 32)
                                "Ljava/lang/StringBuilder;" "append"
                                "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                (dex-invoke-static :self "n" "(F)Ljava/lang/String;" cy))
                              "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-const-string (dex-utf16 32 109 10))))
                          (dex-invoke-virtual
                            (dex-invoke-virtual
                              (dex-invoke-virtual
                                (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                  (dex-invoke-static :self "n" "(F)Ljava/lang/String;" x0))
                                "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 32)
                              "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-invoke-static :self "n" "(F)Ljava/lang/String;" y0))
                            "Ljava/lang/StringBuilder;" "append"
                            "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                            (if (dex-if-nez center)
                              (dex-const-string (dex-utf16 32 108 10))
                              (dex-const-string (dex-utf16 32 109 10))))
                          (let* ((i 0))
                            (java-loop ((dex-if-lt i parts)
                                        (setq i (dex-add-int i 1))
                                        (setq a (dex-add-double a step)))
                              (let ((c0 (dex-invoke-static "Ljava/lang/Math;" "cos" "(D)D" a)))
                                (let ((s0 (dex-invoke-static "Ljava/lang/Math;" "sin" "(D)D" a)))
                                  (let ((c1 (dex-invoke-static "Ljava/lang/Math;" "cos" "(D)D"
                                              (dex-add-double a step))))
                                    (let ((s1 (dex-invoke-static "Ljava/lang/Math;" "sin" "(D)D"
                                                (dex-add-double a step))))
                                      (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                                        "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                        (dex-invoke-static :self "curve" "(FFFFFF)Ljava/lang/String;"
                                          (dex-add-float cx (dex-mul-float rx (dex-double-to-float (dex-sub-double
                                                                                                     c0 (dex-mul-double
                                                                                                          k s0)))))
                                          (dex-add-float cy (dex-mul-float ry (dex-double-to-float (dex-add-double
                                                                                                     s0 (dex-mul-double
                                                                                                          k c0)))))
                                          (dex-add-float cx (dex-mul-float rx (dex-double-to-float (dex-add-double
                                                                                                     c1 (dex-mul-double
                                                                                                          k s1)))))
                                          (dex-add-float cy (dex-mul-float ry (dex-double-to-float (dex-sub-double
                                                                                                     s1 (dex-mul-double
                                                                                                          k c1)))))
                                          (dex-add-float cx (dex-mul-float rx (dex-double-to-float c1)))
                                          (dex-add-float cy (dex-mul-float ry (dex-double-to-float s1)))))))))))
                          (when (dex-if-nez closed)
                            (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-const-string (dex-utf16 104 10))))
                          (java-return (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "toString"
                                         "()Ljava/lang/String;"))))))))))))))
  (:method "path" "(Ljava/nio/ByteBuffer;)Ljava/lang/String;" (b) (:private :static)
    (let ((verbs (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))
      (let ((count (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))
        (let ((v (dex-new-array "[B" verbs)))
          (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "([B)Ljava/nio/ByteBuffer;" v)
          (let ((p (dex-invoke-static :self "floats" "(Ljava/nio/ByteBuffer;I)[F" b count)))
            (let ((s (java-new "Ljava/lang/StringBuilder;" "()V")))
              (let ((at 0))
                (let ((last-x (dex-int-to-float 0)))
                  (let ((last-y (dex-int-to-float 0)))
                    (java-for-each (verb "[B" v)
                      (block break-3
                        (let ((%switch-4 verb))
                          (tagbody
                            (dex-sparse-switch %switch-4 ((0) case-5) ((1) case-10) ((2) case-15)
                              ((3) case-24) ((4) case-25) (:default case-26))
                            case-5
                            (dex-invoke-virtual
                              (dex-invoke-virtual
                                (dex-invoke-virtual
                                  (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                    (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                      (setq last-x (dex-aget p (let* ((%old-8 at)
                                                                      (%new-9 (dex-add-int %old-8 1)))
                                                                 (setq at %new-9)
                                                                 %old-8))))) "Ljava/lang/StringBuilder;"
                                  "append" "(C)Ljava/lang/StringBuilder;" 32) "Ljava/lang/StringBuilder;"
                                "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                  (setq last-y (dex-aget p (let* ((%old-6 at) (%new-7 (dex-add-int %old-6 1)))
                                                             (setq at %new-7)
                                                             %old-6))))) "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-const-string (dex-utf16 32 109 10)))
                            (return-from break-3)
                            case-10
                            (dex-invoke-virtual
                              (dex-invoke-virtual
                                (dex-invoke-virtual
                                  (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                    (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                      (setq last-x (dex-aget p (let* ((%old-13 at)
                                                                      (%new-14 (dex-add-int %old-13 1)))
                                                                 (setq at %new-14)
                                                                 %old-13))))) "Ljava/lang/StringBuilder;"
                                  "append" "(C)Ljava/lang/StringBuilder;" 32) "Ljava/lang/StringBuilder;"
                                "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                  (setq last-y (dex-aget p (let* ((%old-11 at)
                                                                  (%new-12 (dex-add-int %old-11 1)))
                                                             (setq at %new-12)
                                                             %old-11))))) "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-const-string (dex-utf16 32 108 10)))
                            (return-from break-3)
                            case-15
                            (let ((qx (dex-aget p (let* ((%old-16 at) (%new-17 (dex-add-int %old-16 1)))
                                                    (setq at %new-17)
                                                    %old-16))))
                              (let ((qy (dex-aget p (let* ((%old-18 at) (%new-19 (dex-add-int %old-18 1)))
                                                      (setq at %new-19)
                                                      %old-18))))
                                (let ((x (dex-aget p (let* ((%old-20 at) (%new-21 (dex-add-int %old-20 1)))
                                                       (setq at %new-21)
                                                       %old-20))))
                                  (let ((y (dex-aget p (let* ((%old-22 at) (%new-23 (dex-add-int %old-22 1)))
                                                         (setq at %new-23)
                                                         %old-22))))
                                    (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                      (dex-invoke-static :self "curve" "(FFFFFF)Ljava/lang/String;"
                                        (dex-add-float last-x (dex-mul-float
                                                                (dex-div-float (dex-const-float #x40000000)
                                                                  (dex-int-to-float 3))
                                                                (dex-sub-float qx last-x)))
                                        (dex-add-float last-y (dex-mul-float
                                                                (dex-div-float (dex-const-float #x40000000)
                                                                  (dex-int-to-float 3))
                                                                (dex-sub-float qy last-y)))
                                        (dex-add-float x (dex-mul-float
                                                           (dex-div-float (dex-const-float #x40000000)
                                                             (dex-int-to-float 3)) (dex-sub-float qx x)))
                                        (dex-add-float y (dex-mul-float
                                                           (dex-div-float (dex-const-float #x40000000)
                                                             (dex-int-to-float 3)) (dex-sub-float qy y))) x y))
                                    (setq last-x x)
                                    (setq last-y y)))))
                            (return-from break-3)
                            case-24
                            (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-invoke-static :self "curve" "(FFFFFF)Ljava/lang/String;" (dex-aget p at)
                                (dex-aget p (dex-add-int at 1)) (dex-aget p (dex-add-int at 2))
                                (dex-aget p (dex-add-int at 3)) (setq last-x (dex-aget p (dex-add-int at 4)))
                                (setq last-y (dex-aget p (dex-add-int at 5)))))
                            (setq at (dex-add-int at 6))
                            (return-from break-3)
                            case-25
                            (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-const-string (dex-utf16 104 10)))
                            (return-from break-3)
                            case-26
                            (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                                         (java-string "snx: PdfDocument: path verb " ("I" verb))))
                            (return-from break-3)))))
                    (java-return (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "toString"
                                   "()Ljava/lang/String;")))))))))))
  (:method "pathBytes" "(Landroid/graphics/Path;)[B" (path) (:private :static)
    (let ((w (java-new "Lsnx/android/hwui/DisplayList$Writer;" "()V")))
      (dex-invoke-virtual w "Lsnx/android/hwui/DisplayList$Writer;" "u8" "(I)V"
        (dex-invoke-virtual
          (dex-invoke-virtual path "Landroid/graphics/Path;" "getFillType"
            "()Landroid/graphics/Path$FillType;") "Landroid/graphics/Path$FillType;" "ordinal" "()I"))
      (dex-invoke-virtual w "Lsnx/android/hwui/DisplayList$Writer;" "i32" "(I)V"
        (dex-invoke-virtual path "Landroid/graphics/Path;" "verbCount" "()I"))
      (dex-invoke-virtual w "Lsnx/android/hwui/DisplayList$Writer;" "i32" "(I)V"
        (dex-invoke-virtual path "Landroid/graphics/Path;" "pointCount" "()I"))
      (dex-invoke-virtual w "Lsnx/android/hwui/DisplayList$Writer;" "bytes" "([BII)V"
        (dex-invoke-virtual path "Landroid/graphics/Path;" "verbs" "()[B") 0
        (dex-invoke-virtual path "Landroid/graphics/Path;" "verbCount" "()I"))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-virtual path "Landroid/graphics/Path;" "pointCount" "()I"))
                    (setq i (dex-add-int i 1)))
          (dex-invoke-virtual w "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
            (dex-aget (dex-invoke-virtual path "Landroid/graphics/Path;" "points" "()[F") i))))
      (java-return (dex-invoke-virtual w "Lsnx/android/hwui/DisplayList$Writer;" "toArray" "()[B"))))
  (:method "floats" "(Ljava/nio/ByteBuffer;I)[F" (b count) (:private :static)
    (let ((f (dex-new-array "[F" count)))
      (let* ((i 0))
        (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
          (let* ((%array-3 f) (%index-4 i))
            (dex-aput %array-3 %index-4 (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))))
      (java-return f)))
  (:method "values" "(Landroid/graphics/Matrix;)[F" (m) (:private :static)
    (let ((v (dex-new-array "[F" 9)))
      (dex-invoke-virtual m "Landroid/graphics/Matrix;" "getValues" "([F)V" v)
      (java-return v)))
  (:method "identity" "()[F" () (:private :static)
    (java-return (java-array "[F" (dex-int-to-float 1) (dex-int-to-float 0) (dex-int-to-float 0)
                   (dex-int-to-float 1) (dex-int-to-float 0) (dex-int-to-float 0))))
  (:method "fromAndroid" "([F)[F" (v) (:private :static)
    (java-return (java-array "[F" (dex-aget v 0) (dex-aget v 3) (dex-aget v 1) (dex-aget v 4) (dex-aget v 2)
                   (dex-aget v 5))))
  (:method "multiply" "([F[F)[F" (m n) (:private :static)
    (java-return (java-array "[F"
                   (dex-add-float (dex-mul-float (dex-aget m 0) (dex-aget n 0))
                     (dex-mul-float (dex-aget m 1) (dex-aget n 2)))
                   (dex-add-float (dex-mul-float (dex-aget m 0) (dex-aget n 1))
                     (dex-mul-float (dex-aget m 1) (dex-aget n 3)))
                   (dex-add-float (dex-mul-float (dex-aget m 2) (dex-aget n 0))
                     (dex-mul-float (dex-aget m 3) (dex-aget n 2)))
                   (dex-add-float (dex-mul-float (dex-aget m 2) (dex-aget n 1))
                     (dex-mul-float (dex-aget m 3) (dex-aget n 3)))
                   (dex-add-float
                     (dex-add-float (dex-mul-float (dex-aget m 4) (dex-aget n 0))
                       (dex-mul-float (dex-aget m 5) (dex-aget n 2))) (dex-aget n 4))
                   (dex-add-float
                     (dex-add-float (dex-mul-float (dex-aget m 4) (dex-aget n 1))
                       (dex-mul-float (dex-aget m 5) (dex-aget n 3))) (dex-aget n 5)))))
  (:method "invert" "([F)[F" (m) (:private :static)
    (let ((det (dex-sub-float (dex-mul-float (dex-aget m 0) (dex-aget m 3))
                 (dex-mul-float (dex-aget m 1) (dex-aget m 2)))))
      (when (dex-if-eqz (dex-cmpl-float det (dex-int-to-float 0)))
        (java-return (dex-invoke-static :self "identity" "()[F")))
      (java-return (java-array "[F" (dex-div-float (dex-aget m 3) det)
                     (dex-div-float (dex-neg-float (dex-aget m 1)) det)
                     (dex-div-float (dex-neg-float (dex-aget m 2)) det) (dex-div-float (dex-aget m 0) det)
                     (dex-div-float
                       (dex-sub-float (dex-mul-float (dex-aget m 2) (dex-aget m 5))
                         (dex-mul-float (dex-aget m 3) (dex-aget m 4))) det)
                     (dex-div-float
                       (dex-sub-float (dex-mul-float (dex-aget m 1) (dex-aget m 4))
                         (dex-mul-float (dex-aget m 0) (dex-aget m 5))) det)))))
  (:method "image" "([IIII)Lsnx/android/hwui/Pdf$Image;" (pixels width height tint) (:private :static)
    (let ((rgb (dex-new-array "[B" (dex-mul-int (dex-mul-int width height) 3))))
      (let ((alpha (dex-new-array "[B" (dex-mul-int width height))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-mul-int width height)) (setq i (dex-add-int i 1)))
            (let ((c (if (dex-if-nez tint) tint (dex-aget pixels i))))
              (let* ((%array-3 rgb) (%index-4 (dex-mul-int 3 i)))
                (dex-aput-byte %array-3 %index-4 (dex-int-to-byte (dex-shr-int c 16))))
              (let* ((%array-5 rgb) (%index-6 (dex-add-int (dex-mul-int 3 i) 1)))
                (dex-aput-byte %array-5 %index-6 (dex-int-to-byte (dex-shr-int c 8))))
              (let* ((%array-7 rgb) (%index-8 (dex-add-int (dex-mul-int 3 i) 2)))
                (dex-aput-byte %array-7 %index-8 (dex-int-to-byte c)))
              (let* ((%array-9 alpha) (%index-10 i))
                (dex-aput-byte %array-9 %index-10 (dex-int-to-byte (dex-ushr-int (dex-aget pixels i) 24)))))))
        (java-return (java-new "Lsnx/android/hwui/Pdf$Image;" "(II[B[B)V" width height rgb alpha)))))
  (:method "writeTo" "(Ljava/io/OutputStream;)V" (out) (:public)
    (let ((o (java-new "Lsnx/android/hwui/Pdf$Objects;" "()V")))
      (let ((catalog (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "reserve" "()I")))
        (let ((pages-ref (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "reserve" "()I")))
          (let ((font-refs (dex-new-array "[I" (dex-invoke-interface (java-field "fonts" "Ljava/util/Map;")
                                                 "Ljava/util/Map;" "size" "()I"))))
            (let* ((i 0))
              (java-loop ((dex-if-lt i (dex-array-length font-refs)) (setq i (dex-add-int i 1)))
                (let* ((%array-3 font-refs) (%index-4 i))
                  (dex-aput %array-3 %index-4
                    (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "reserve" "()I")))))
            (let ((image-refs (dex-new-array "[I" (dex-invoke-interface
                                                    (java-field "images" "Ljava/util/List;")
                                                    "Ljava/util/List;" "size" "()I"))))
              (let* ((i-2 0))
                (java-loop ((dex-if-lt i-2 (dex-array-length image-refs)) (setq i-2 (dex-add-int i-2 1)))
                  (let* ((%array-8 image-refs) (%index-9 i-2))
                    (dex-aput %array-8 %index-9
                      (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "reserve" "()I")))))
              (let ((resources (java-new "Ljava/lang/StringBuilder;" "(Ljava/lang/String;)V"
                                 (dex-const-string "<< /ProcSet [/PDF /Text /ImageB /ImageC]"))))
                (when (not (dex-if-nez (dex-invoke-interface (java-field "fonts" "Ljava/util/Map;")
                                         "Ljava/util/Map;" "isEmpty" "()Z")))
                  (progn
                    (dex-invoke-virtual resources "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " /Font <<"))
                    (let* ((i-3 0))
                      (java-loop ((dex-if-lt i-3 (dex-array-length font-refs)) (setq i-3 (dex-add-int i-3 1)))
                        (dex-invoke-virtual
                          (dex-invoke-virtual
                            (dex-invoke-virtual
                              (dex-invoke-virtual
                                (dex-invoke-virtual resources "Ljava/lang/StringBuilder;" "append"
                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " /F"))
                                "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
                                (dex-add-int i-3 1)) "Ljava/lang/StringBuilder;" "append"
                              "(C)Ljava/lang/StringBuilder;" 32) "Ljava/lang/StringBuilder;" "append"
                            "(I)Ljava/lang/StringBuilder;" (dex-aget font-refs i-3))
                          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                          (dex-const-string " 0 R"))))
                    (dex-invoke-virtual resources "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " >>"))))
                (when (not (dex-if-nez (dex-invoke-interface (java-field "images" "Ljava/util/List;")
                                         "Ljava/util/List;" "isEmpty" "()Z")))
                  (progn
                    (dex-invoke-virtual resources "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " /XObject <<"))
                    (let* ((i-4 0))
                      (java-loop ((dex-if-lt i-4 (dex-array-length image-refs))
                                  (setq i-4 (dex-add-int i-4 1)))
                        (dex-invoke-virtual
                          (dex-invoke-virtual
                            (dex-invoke-virtual
                              (dex-invoke-virtual
                                (dex-invoke-virtual resources "Ljava/lang/StringBuilder;" "append"
                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " /Im"))
                                "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
                                (dex-add-int i-4 1)) "Ljava/lang/StringBuilder;" "append"
                              "(C)Ljava/lang/StringBuilder;" 32) "Ljava/lang/StringBuilder;" "append"
                            "(I)Ljava/lang/StringBuilder;" (dex-aget image-refs i-4))
                          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                          (dex-const-string " 0 R"))))
                    (dex-invoke-virtual resources "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " >>"))))
                (when (not (dex-if-nez (dex-invoke-virtual (java-field "alphas" "Ljava/util/TreeMap;")
                                         "Ljava/util/TreeMap;" "isEmpty" "()Z")))
                  (progn
                    (dex-invoke-virtual resources "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " /ExtGState <<"))
                    (java-for-each (e "Ljava/util/Set;"
                                     (dex-invoke-virtual (java-field "alphas" "Ljava/util/TreeMap;")
                                       "Ljava/util/TreeMap;" "entrySet" "()Ljava/util/Set;")
                                     :as "Ljava/util/Map$Entry;")
                      (let ((a (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                                 (dex-div-float
                                   (dex-int-to-float (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                                       (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" 255
                                                         (dex-invoke-virtual
                                                           (dex-check-cast "Ljava/lang/Integer;"
                                                             (dex-invoke-interface e "Ljava/util/Map$Entry;"
                                                               "getKey" "()Ljava/lang/Object;"))
                                                           "Ljava/lang/Integer;" "intValue" "()I"))))
                                   (dex-const-float #x437F0000)))))
                        (dex-invoke-virtual
                          (dex-invoke-virtual
                            (dex-invoke-virtual
                              (dex-invoke-virtual
                                (dex-invoke-virtual
                                  (dex-invoke-virtual
                                    (dex-invoke-virtual
                                      (dex-invoke-virtual
                                        (dex-invoke-virtual resources "Ljava/lang/StringBuilder;" "append"
                                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                          (dex-const-string " /GS")) "Ljava/lang/StringBuilder;" "append"
                                        "(Ljava/lang/Object;)Ljava/lang/StringBuilder;"
                                        (dex-check-cast "Ljava/lang/Integer;"
                                          (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue"
                                            "()Ljava/lang/Object;"))) "Ljava/lang/StringBuilder;" "append"
                                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                      (dex-const-string " << /ca ")) "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;" a)
                                  "Ljava/lang/StringBuilder;" "append"
                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " >> /GS"))
                                "Ljava/lang/StringBuilder;" "append"
                                "(Ljava/lang/Object;)Ljava/lang/StringBuilder;"
                                (dex-check-cast "Ljava/lang/Integer;"
                                  (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue"
                                    "()Ljava/lang/Object;"))) "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "s << /CA "))
                            "Ljava/lang/StringBuilder;" "append"
                            "(Ljava/lang/String;)Ljava/lang/StringBuilder;" a) "Ljava/lang/StringBuilder;"
                          "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " >>"))))
                    (dex-invoke-virtual resources "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " >>"))))
                (dex-invoke-virtual resources "Ljava/lang/StringBuilder;" "append"
                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " >>"))
                (let ((kids (java-new "Ljava/lang/StringBuilder;" "()V")))
                  (java-for-each (p "Ljava/util/List;" (java-field "pages" "Ljava/util/List;")
                                   :as "Lsnx/android/hwui/Pdf$Page;")
                    (let ((content (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "stream"
                                     "(Ljava/lang/String;[B)I" (dex-const-string "")
                                     (dex-iget-object p "Lsnx/android/hwui/Pdf$Page;" "content" "[B"))))
                      (let ((page (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "add"
                                    "(Ljava/lang/String;)I"
                                    (java-string "<< /Type /Page /Parent " ("I" pages-ref)
                                      " 0 R /MediaBox [0 0 "
                                      ("I" (dex-iget p "Lsnx/android/hwui/Pdf$Page;" "width" "I")) " "
                                      ("I" (dex-iget p "Lsnx/android/hwui/Pdf$Page;" "height" "I"))
                                      "] /Resources " ("Ljava/lang/Object;" resources) " /Contents "
                                      ("I" content) " 0 R >>"))))
                        (dex-invoke-virtual
                          (dex-invoke-virtual kids "Ljava/lang/StringBuilder;" "append"
                            "(I)Ljava/lang/StringBuilder;" page) "Ljava/lang/StringBuilder;" "append"
                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " 0 R ")))))
                  (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "set" "(ILjava/lang/String;)V"
                    catalog (java-string "<< /Type /Catalog /Pages " ("I" pages-ref) " 0 R >>"))
                  (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "set" "(ILjava/lang/String;)V"
                    pages-ref (java-string "<< /Type /Pages /Kids [" ("Ljava/lang/Object;" kids) "] /Count "
                                ("I" (dex-invoke-interface (java-field "pages" "Ljava/util/List;")
                                       "Ljava/util/List;" "size" "()I")) " >>"))
                  (let ((i-5 0))
                    (java-for-each (f "Ljava/util/Collection;"
                                     (dex-invoke-interface (java-field "fonts" "Ljava/util/Map;")
                                       "Ljava/util/Map;" "values" "()Ljava/util/Collection;")
                                     :as "Lsnx/android/hwui/Pdf$Font;")
                      (dex-invoke-static :self "font"
                        "(Lsnx/android/hwui/Pdf$Objects;ILsnx/android/hwui/Pdf$Font;)V" o
                        (dex-aget font-refs (let* ((%old-25 i-5) (%new-26 (dex-add-int %old-25 1)))
                                              (setq i-5 %new-26)
                                              %old-25)) f))
                    (progn
                      (setq i-5 0)
                      (java-loop ((dex-if-lt i-5 (dex-invoke-interface
                                                   (java-field "images" "Ljava/util/List;") "Ljava/util/List;"
                                                   "size" "()I"))
                                  (setq i-5 (dex-add-int i-5 1)))
                        (let ((im (dex-check-cast "Lsnx/android/hwui/Pdf$Image;"
                                    (dex-invoke-interface (java-field "images" "Ljava/util/List;")
                                      "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" i-5))))
                          (let ((mask (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "stream"
                                        "(Ljava/lang/String;[B)I"
                                        (java-string "/Type /XObject /Subtype /Image /Width "
                                          ("I" (dex-iget im "Lsnx/android/hwui/Pdf$Image;" "width" "I"))
                                          " /Height "
                                          ("I" (dex-iget im "Lsnx/android/hwui/Pdf$Image;" "height" "I"))
                                          " /ColorSpace /DeviceGray /BitsPerComponent 8")
                                        (dex-iget-object im "Lsnx/android/hwui/Pdf$Image;" "alpha" "[B"))))
                            (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "setStream"
                              "(ILjava/lang/String;[B)V" (dex-aget image-refs i-5)
                              (java-string "/Type /XObject /Subtype /Image /Width "
                                ("I" (dex-iget im "Lsnx/android/hwui/Pdf$Image;" "width" "I")) " /Height "
                                ("I" (dex-iget im "Lsnx/android/hwui/Pdf$Image;" "height" "I"))
                                " /ColorSpace /DeviceRGB /BitsPerComponent 8 /SMask " ("I" mask) " 0 R")
                              (dex-iget-object im "Lsnx/android/hwui/Pdf$Image;" "rgb" "[B"))))))
                    (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "writeTo"
                      "(Ljava/io/OutputStream;I)V" out catalog))))))))))
  (:method "font" "(Lsnx/android/hwui/Pdf$Objects;ILsnx/android/hwui/Pdf$Font;)V" (o ref f) (:private :static)
    (let ((file (dex-invoke-static "Ljava/nio/file/Files;" "readAllBytes" "(Ljava/nio/file/Path;)[B"
                  (dex-invoke-static "Ljava/nio/file/Path;" "of"
                    "(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;"
                    (dex-iget-object f "Lsnx/android/hwui/Pdf$Font;" "path" "Ljava/lang/String;")
                    (java-array "[Ljava/lang/String;")))))
      (let ((tt (java-new "Lsnx/android/hwui/TrueType;" "([BI)V" file
                  (dex-iget f "Lsnx/android/hwui/Pdf$Font;" "index" "I"))))
        (let ((subset (dex-invoke-virtual tt "Lsnx/android/hwui/TrueType;" "subset" "(Ljava/util/BitSet;)[B"
                        (dex-iget-object f "Lsnx/android/hwui/Pdf$Font;" "glyphs" "Ljava/util/BitSet;"))))
          (let ((scale (dex-div-float (dex-const-float #x447A0000)
                         (dex-int-to-float (dex-iget tt "Lsnx/android/hwui/TrueType;" "unitsPerEm" "I")))))
            (let ((font-file (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "stream"
                               "(Ljava/lang/String;[B)I"
                               (java-string "/Length1 " ("I" (dex-array-length subset))) subset)))
              (let ((name (java-string "SNXAAA+" ("Ljava/lang/String;" (dex-invoke-virtual tt
                                                                         "Lsnx/android/hwui/TrueType;" "name"
                                                                         "()Ljava/lang/String;")))))
                (let ((descriptor (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "add"
                                    "(Ljava/lang/String;)I"
                                    (java-string "<< /Type /FontDescriptor /FontName /"
                                      ("Ljava/lang/String;" name) " /Flags 4 /FontBBox ["
                                      ("Ljava/lang/String;" (dex-invoke-static :self "n"
                                                              "(F)Ljava/lang/String;"
                                                              (dex-mul-float
                                                                (dex-int-to-float (dex-iget tt
                                                                                    "Lsnx/android/hwui/TrueType;"
                                                                                    "xMin" "I")) scale))) " "
                                      ("Ljava/lang/String;" (dex-invoke-static :self "n"
                                                              "(F)Ljava/lang/String;"
                                                              (dex-mul-float
                                                                (dex-int-to-float (dex-iget tt
                                                                                    "Lsnx/android/hwui/TrueType;"
                                                                                    "yMin" "I")) scale))) " "
                                      ("Ljava/lang/String;" (dex-invoke-static :self "n"
                                                              "(F)Ljava/lang/String;"
                                                              (dex-mul-float
                                                                (dex-int-to-float (dex-iget tt
                                                                                    "Lsnx/android/hwui/TrueType;"
                                                                                    "xMax" "I")) scale))) " "
                                      ("Ljava/lang/String;" (dex-invoke-static :self "n"
                                                              "(F)Ljava/lang/String;"
                                                              (dex-mul-float
                                                                (dex-int-to-float (dex-iget tt
                                                                                    "Lsnx/android/hwui/TrueType;"
                                                                                    "yMax" "I")) scale)))
                                      "] /ItalicAngle 0 /Ascent "
                                      ("Ljava/lang/String;" (dex-invoke-static :self "n"
                                                              "(F)Ljava/lang/String;"
                                                              (dex-mul-float
                                                                (dex-int-to-float (dex-iget tt
                                                                                    "Lsnx/android/hwui/TrueType;"
                                                                                    "ascent" "I")) scale)))
                                      " /Descent "
                                      ("Ljava/lang/String;" (dex-invoke-static :self "n"
                                                              "(F)Ljava/lang/String;"
                                                              (dex-mul-float
                                                                (dex-int-to-float (dex-iget tt
                                                                                    "Lsnx/android/hwui/TrueType;"
                                                                                    "descent" "I")) scale)))
                                      " /CapHeight "
                                      ("Ljava/lang/String;" (dex-invoke-static :self "n"
                                                              "(F)Ljava/lang/String;"
                                                              (dex-mul-float
                                                                (dex-int-to-float (dex-iget tt
                                                                                    "Lsnx/android/hwui/TrueType;"
                                                                                    "ascent" "I")) scale)))
                                      " /StemV 80 /FontFile2 " ("I" font-file) " 0 R >>"))))
                  (let ((widths (java-new "Ljava/lang/StringBuilder;" "()V")))
                    (let* ((g (dex-invoke-virtual
                                (dex-iget-object f "Lsnx/android/hwui/Pdf$Font;" "glyphs" "Ljava/util/BitSet;")
                                "Ljava/util/BitSet;" "nextSetBit" "(I)I" 0)))
                      (java-loop ((dex-if-gez g)
                                  (setq g (dex-invoke-virtual
                                            (dex-iget-object f "Lsnx/android/hwui/Pdf$Font;" "glyphs"
                                              "Ljava/util/BitSet;") "Ljava/util/BitSet;" "nextSetBit" "(I)I"
                                            (dex-add-int g 1))))
                        (dex-invoke-virtual
                          (dex-invoke-virtual
                            (dex-invoke-virtual
                              (dex-invoke-virtual widths "Ljava/lang/StringBuilder;" "append"
                                "(I)Ljava/lang/StringBuilder;" g) "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " ["))
                            "Ljava/lang/StringBuilder;" "append"
                            "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                            (dex-invoke-static :self "n" "(F)Ljava/lang/String;"
                              (dex-mul-float
                                (dex-int-to-float (dex-invoke-virtual tt "Lsnx/android/hwui/TrueType;"
                                                    "advance" "(I)I" g)) scale))) "Ljava/lang/StringBuilder;"
                          "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "] "))))
                    (let ((cid (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "add"
                                 "(Ljava/lang/String;)I"
                                 (java-string "<< /Type /Font /Subtype /CIDFontType2 /BaseFont /"
                                   ("Ljava/lang/String;" name)
                                   " /CIDSystemInfo << /Registry (Adobe) /Ordering (Identity) /Supplement 0 >> /FontDescriptor "
                                   ("I" descriptor) " 0 R /CIDToGIDMap /Identity /W ["
                                   ("Ljava/lang/Object;" widths) "] >>"))))
                      (let ((to-unicode (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "stream"
                                          "(Ljava/lang/String;[B)I" (dex-const-string "")
                                          (dex-invoke-virtual
                                            (dex-invoke-virtual tt "Lsnx/android/hwui/TrueType;" "toUnicode"
                                              "(Ljava/util/BitSet;)Ljava/lang/String;"
                                              (dex-iget-object f "Lsnx/android/hwui/Pdf$Font;" "glyphs"
                                                "Ljava/util/BitSet;")) "Ljava/lang/String;" "getBytes"
                                            "(Ljava/nio/charset/Charset;)[B"
                                            (dex-sget-object "Ljava/nio/charset/StandardCharsets;"
                                              "ISO_8859_1" "Ljava/nio/charset/Charset;")))))
                        (dex-invoke-virtual o "Lsnx/android/hwui/Pdf$Objects;" "set" "(ILjava/lang/String;)V"
                          ref (java-string "<< /Type /Font /Subtype /Type0 /BaseFont /"
                                ("Ljava/lang/String;" name) " /Encoding /Identity-H /DescendantFonts ["
                                ("I" cid) " 0 R] /ToUnicode " ("I" to-unicode) " 0 R >>"))))))))))))))
(java-class "Lsnx/android/hwui/Pdf$Page;"
  (:super "Ljava/lang/Record;" :access (:private :static :final) :source "snx/android/hwui/Pdf.java"
    :outer "Lsnx/android/hwui/Pdf;")
  (:field "content" "[B" (:private :final))
  (:field "width" "I" (:private :final))
  (:field "height" "I" (:private :final))
  (:method "<init>" "([BII)V" (content width height) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Record;" "<init>" "()V")))
(java-class "Lsnx/android/hwui/Pdf$Font;"
  (:super "Ljava/lang/Object;" :access (:private :static :final) :source "snx/android/hwui/Pdf.java"
    :outer "Lsnx/android/hwui/Pdf;")
  (:field "path" "Ljava/lang/String;" (:final))
  (:field "index" "I" (:final))
  (:field "glyphs" "Ljava/util/BitSet;" (:final))
  (:method "<init>" "(Ljava/lang/String;I)V" (path index) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "glyphs" "Ljava/util/BitSet;" (java-new "Ljava/util/BitSet;" "()V"))
    (java-set-field "path" "Ljava/lang/String;" path)
    (java-set-field "index" "I" index)))
(java-class "Lsnx/android/hwui/Pdf$Image;"
  (:super "Ljava/lang/Record;" :access (:private :static :final) :source "snx/android/hwui/Pdf.java"
    :outer "Lsnx/android/hwui/Pdf;")
  (:field "width" "I" (:private :final))
  (:field "height" "I" (:private :final))
  (:field "rgb" "[B" (:private :final))
  (:field "alpha" "[B" (:private :final))
  (:method "<init>" "(II[B[B)V" (width height rgb alpha) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Record;" "<init>" "()V")))
(java-class "Lsnx/android/hwui/Pdf$Writer;"
  (:super "Ljava/lang/Object;" :access (:private :final) :source "snx/android/hwui/Pdf.java"
    :outer "Lsnx/android/hwui/Pdf;")
  (:field "this$0" "Lsnx/android/hwui/Pdf;" (:final :synthetic))
  (:field "s" "Ljava/lang/StringBuilder;" (:private :final))
  (:field "alphaStack" "Ljava/util/ArrayList;" (:private :final))
  (:field "matrices" "Ljava/util/ArrayList;" (:private :final))
  (:field "alpha" "F" (:private))
  (:field "matrix" "[F" (:private))
  (:field "floor" "I" (:private))
  (:field "bitmaps" "Ljava/util/Map;" (:private :final))
  (:method "<init>" "(Lsnx/android/hwui/Pdf;I)V" (%outer height) (:constructor)
    (java-set-field "this$0" "Lsnx/android/hwui/Pdf;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "s" "Ljava/lang/StringBuilder;" (java-new "Ljava/lang/StringBuilder;" "()V"))
    (java-set-field "alphaStack" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "matrices" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "alpha" "F" (dex-int-to-float 1))
    (java-set-field "matrix" "[F" (dex-invoke-static "Lsnx/android/hwui/Pdf;" "identity" "()[F"))
    (java-set-field "bitmaps" "Ljava/util/Map;" (java-new "Ljava/util/HashMap;" "()V"))
    (dex-invoke-virtual
      (dex-invoke-virtual
        (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "1 0 0 -1 0 "))
        "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;" height)
      "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
      (dex-const-string (dex-utf16 32 99 109 10))))
  (:method "content" "()[B" () ()
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;")
                     "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;") "Ljava/lang/String;"
                   "getBytes" "(Ljava/nio/charset/Charset;)[B"
                   (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "ISO_8859_1"
                     "Ljava/nio/charset/Charset;"))))
  (:method "list" "(Lsnx/android/hwui/DisplayList;)V" (list) ()
    (java-for-each (b "Ljava/util/List;"
                     (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "bitmaps" "()Ljava/util/List;")
                     :as "Landroid/graphics/Bitmap;")
      (dex-check-cast "Landroid/graphics/Bitmap;"
        (dex-invoke-interface (java-field "bitmaps" "Ljava/util/Map;") "Ljava/util/Map;" "put"
          "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
          (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
            (dex-invoke-virtual b "Landroid/graphics/Bitmap;" "id" "()I")) b)))
    (let ((outer (java-field "floor" "I")))
      (java-set-field "floor" "I"
        (dex-invoke-virtual (java-field "alphaStack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size"
          "()I"))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "segmentCount"
                                   "()I"))
                    (setq i (dex-add-int i 1)))
          (dex-invoke-direct this :self "ops" "([B)V"
            (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "segment" "(I)[B" i))
          (when (dex-if-lt i (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "childCount" "()I"))
            (dex-invoke-direct this :self "node" "(Landroid/graphics/RenderNode;)V"
              (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "child"
                "(I)Landroid/graphics/RenderNode;" i)))))
      (java-loop ((dex-if-gt
                    (dex-invoke-virtual (java-field "alphaStack" "Ljava/util/ArrayList;")
                      "Ljava/util/ArrayList;" "size" "()I") (java-field "floor" "I")))
        (dex-invoke-direct this :self "pop" "()V"))
      (java-set-field "floor" "I" outer)))
  (:method "node" "(Landroid/graphics/RenderNode;)V" (n) (:private)
    (let ((list (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "displayList"
                  "()Lsnx/android/hwui/DisplayList;")))
      (when (or
              (dex-if-eqz list)
              (dex-if-lez (dex-cmpg-float
                            (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getAlpha" "()F")
                            (dex-int-to-float 0))))
        (java-return))
      (dex-invoke-direct this :self "push" "()V")
      (let ((m (java-new "Landroid/graphics/Matrix;" "()V")))
        (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "transformInParent"
          "(Landroid/graphics/Matrix;)V" m)
        (dex-invoke-direct this :self "cm" "([F)V"
          (dex-invoke-static "Lsnx/android/hwui/Pdf;" "fromAndroid" "([F)[F"
            (dex-invoke-static "Lsnx/android/hwui/Pdf;" "values" "(Landroid/graphics/Matrix;)[F" m)))
        (java-set-field "matrix" "[F" (dex-invoke-static "Lsnx/android/hwui/Pdf;" "identity" "()[F"))
        (java-set-field "alpha" "F"
          (dex-mul-float (java-field "alpha" "F")
            (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getAlpha" "()F")))
        (when (dex-if-nez (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getClipToBounds" "()Z"))
          (dex-invoke-direct this :self "clip" "(Ljava/lang/String;Z)V"
            (dex-invoke-static "Lsnx/android/hwui/Pdf;" "rect" "(FFFF)Ljava/lang/String;" (dex-int-to-float 0)
              (dex-int-to-float 0)
              (dex-int-to-float (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getWidth" "()I"))
              (dex-int-to-float (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getHeight" "()I"))) 0))
        (let ((o (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "outline"
                   "()Landroid/graphics/Outline;")))
          (if (and
                (dex-if-nez (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getClipToOutline" "()Z"))
                (dex-if-eq (dex-iget o "Landroid/graphics/Outline;" "mMode" "I")
                  (dex-sget "Landroid/graphics/Outline;" "MODE_ROUND_RECT" "I")))
            (let ((r (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-int-to-float 0)
                       (dex-iget o "Landroid/graphics/Outline;" "mRadius" "F"))))
              (dex-invoke-direct this :self "clip" "(Ljava/lang/String;Z)V"
                (dex-invoke-static "Lsnx/android/hwui/Pdf;" "roundRect" "(FFFFFF)Ljava/lang/String;"
                  (dex-int-to-float (dex-iget
                                      (dex-iget-object o "Landroid/graphics/Outline;" "mRect"
                                        "Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "left" "I"))
                  (dex-int-to-float (dex-iget
                                      (dex-iget-object o "Landroid/graphics/Outline;" "mRect"
                                        "Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "top" "I"))
                  (dex-int-to-float (dex-iget
                                      (dex-iget-object o "Landroid/graphics/Outline;" "mRect"
                                        "Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "right" "I"))
                  (dex-int-to-float (dex-iget
                                      (dex-iget-object o "Landroid/graphics/Outline;" "mRect"
                                        "Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "bottom" "I")) r
                  r) 0))
            (when (and
                    (and
                      (dex-if-nez (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getClipToOutline"
                                    "()Z"))
                      (dex-if-eq (dex-iget o "Landroid/graphics/Outline;" "mMode" "I")
                        (dex-sget "Landroid/graphics/Outline;" "MODE_PATH" "I")))
                    (dex-if-nez (dex-iget-object o "Landroid/graphics/Outline;" "mPath"
                                  "Landroid/graphics/Path;")))
              (let ((b (dex-invoke-virtual
                         (dex-invoke-static "Ljava/nio/ByteBuffer;" "wrap" "([B)Ljava/nio/ByteBuffer;"
                           (dex-invoke-static "Lsnx/android/hwui/Pdf;" "pathBytes"
                             "(Landroid/graphics/Path;)[B"
                             (dex-iget-object o "Landroid/graphics/Outline;" "mPath" "Landroid/graphics/Path;")))
                         "Ljava/nio/ByteBuffer;" "order" "(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;"
                         (dex-sget-object "Ljava/nio/ByteOrder;" "LITTLE_ENDIAN" "Ljava/nio/ByteOrder;"))))
                (let ((fill (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")))
                  (dex-invoke-direct this :self "clip" "(Ljava/lang/String;Z)V"
                    (dex-invoke-static "Lsnx/android/hwui/Pdf;" "path"
                      "(Ljava/nio/ByteBuffer;)Ljava/lang/String;" b)
                    (b2i (or (dex-if-eq fill 1) (dex-if-eq fill 3))))))))
          (when (dex-if-nez (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "hasClipRect" "()Z"))
            (dex-invoke-direct this :self "clip" "(Ljava/lang/String;Z)V"
              (dex-invoke-static "Lsnx/android/hwui/Pdf;" "rect" "(FFFF)Ljava/lang/String;"
                (dex-int-to-float (dex-iget
                                    (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "clipRect"
                                      "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "left" "I"))
                (dex-int-to-float (dex-iget
                                    (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "clipRect"
                                      "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "top" "I"))
                (dex-int-to-float (dex-iget
                                    (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "clipRect"
                                      "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "right" "I"))
                (dex-int-to-float (dex-iget
                                    (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "clipRect"
                                      "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "bottom" "I"))) 0))
          (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "finish" "()V")
          (dex-invoke-virtual this :self "list" "(Lsnx/android/hwui/DisplayList;)V" list)
          (dex-invoke-direct this :self "pop" "()V")))))
  (:method "push" "()V" () (:private)
    (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string (dex-utf16 113 10)))
    (dex-invoke-virtual (java-field "alphaStack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;" (java-field "alpha" "F")))
    (dex-invoke-virtual (java-field "matrices" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" (java-field "matrix" "[F")))
  (:method "pop" "()V" () (:private)
    (when (dex-if-nez (dex-invoke-virtual (java-field "alphaStack" "Ljava/util/ArrayList;")
                        "Ljava/util/ArrayList;" "isEmpty" "()Z"))
      (java-return))
    (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string (dex-utf16 81 10)))
    (java-set-field "alpha" "F"
      (dex-invoke-virtual
        (dex-check-cast "Ljava/lang/Float;"
          (dex-invoke-virtual (java-field "alphaStack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
            "remove" "(I)Ljava/lang/Object;"
            (dex-sub-int
              (dex-invoke-virtual (java-field "alphaStack" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                "size" "()I") 1))) "Ljava/lang/Float;" "floatValue" "()F"))
    (java-set-field "matrix" "[F"
      (dex-check-cast "[F" (dex-invoke-virtual (java-field "matrices" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "remove" "(I)Ljava/lang/Object;"
                             (dex-sub-int
                               (dex-invoke-virtual (java-field "matrices" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "size" "()I") 1)))))
  (:method "ops" "([B)V" (bytes) (:private)
    (let ((b (dex-invoke-virtual
               (dex-invoke-static "Ljava/nio/ByteBuffer;" "wrap" "([B)Ljava/nio/ByteBuffer;" bytes)
               "Ljava/nio/ByteBuffer;" "order" "(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;"
               (dex-sget-object "Ljava/nio/ByteOrder;" "LITTLE_ENDIAN" "Ljava/nio/ByteOrder;"))))
      (java-loop ((dex-if-nez (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "hasRemaining" "()Z")))
        (let ((op (dex-and-int (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B") 255)))
          (block break-3
            (let ((%switch-4 op))
              (tagbody
                (dex-sparse-switch %switch-4 ((1) case-5) ((2) case-6) ((4) case-7) ((5) case-8) ((6) case-9)
                  ((7) case-10) ((8) case-11) ((10) case-12) ((11) case-13) ((12) case-14) ((13) case-15)
                  ((14) case-16) ((15) case-17) ((16) case-18) ((17) case-19) ((18) case-20) ((19) case-21)
                  ((20) case-24) ((21) case-27) ((22) case-28) ((23) case-29) ((25) case-30)
                  (:default case-31))
                case-5
                (dex-invoke-direct this :self "push" "()V")
                (return-from break-3)
                case-6
                (when (dex-if-gt
                        (dex-invoke-virtual (java-field "alphaStack" "Ljava/util/ArrayList;")
                          "Ljava/util/ArrayList;" "size" "()I") (java-field "floor" "I"))
                  (dex-invoke-direct this :self "pop" "()V"))
                (return-from break-3)
                case-7
                (dex-invoke-direct this :self "transform" "([F)V"
                  (java-array "[F" (dex-int-to-float 1) (dex-int-to-float 0) (dex-int-to-float 0)
                    (dex-int-to-float 1) (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                    (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                (return-from break-3)
                case-8
                (let ((sx (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                  (let ((sy (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                    (dex-invoke-direct this :self "transform" "([F)V"
                      (java-array "[F" sx (dex-int-to-float 0) (dex-int-to-float 0) sy (dex-int-to-float 0)
                        (dex-int-to-float 0)))))
                (return-from break-3)
                case-9
                (let ((r (dex-invoke-static "Ljava/lang/Math;" "toRadians" "(D)D"
                           (dex-float-to-double (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))))
                  (let ((c (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "cos" "(D)D" r))))
                    (let ((sn (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "sin" "(D)D" r))))
                      (dex-invoke-direct this :self "transform" "([F)V"
                        (java-array "[F" c sn (dex-neg-float sn) c (dex-int-to-float 0) (dex-int-to-float 0))))))
                (return-from break-3)
                case-10
                (dex-invoke-direct this :self "transform" "([F)V"
                  (dex-invoke-static "Lsnx/android/hwui/Pdf;" "fromAndroid" "([F)[F"
                    (dex-invoke-static "Lsnx/android/hwui/Pdf;" "floats" "(Ljava/nio/ByteBuffer;I)[F" b 9)))
                (return-from break-3)
                case-11
                (let ((to (dex-invoke-static "Lsnx/android/hwui/Pdf;" "fromAndroid" "([F)[F"
                            (dex-invoke-static "Lsnx/android/hwui/Pdf;" "floats" "(Ljava/nio/ByteBuffer;I)[F"
                              b 9))))
                  (dex-invoke-direct this :self "cm" "([F)V"
                    (dex-invoke-static "Lsnx/android/hwui/Pdf;" "multiply" "([F[F)[F" to
                      (dex-invoke-static "Lsnx/android/hwui/Pdf;" "invert" "([F)[F" (java-field "matrix" "[F"))))
                  (java-set-field "matrix" "[F" to))
                (return-from break-3)
                case-12
                (let ((l (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                  (let ((t% (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                    (let ((r-2 (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                      (let ((bt (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                        (when (dex-if-eqz (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B"))
                          (dex-invoke-direct this :self "clip" "(Ljava/lang/String;Z)V"
                            (dex-invoke-static "Lsnx/android/hwui/Pdf;" "rect" "(FFFF)Ljava/lang/String;" l t%
                              r-2 bt) 0))))))
                (return-from break-3)
                case-13
                (let ((fill (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")))
                  (let ((p (dex-invoke-static "Lsnx/android/hwui/Pdf;" "path"
                             "(Ljava/nio/ByteBuffer;)Ljava/lang/String;" b)))
                    (when (dex-if-eqz (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B"))
                      (dex-invoke-direct this :self "clip" "(Ljava/lang/String;Z)V"
                        (if (dex-if-ge fill 2)
                          (dex-invoke-direct this :self "inverse" "(Ljava/lang/String;)Ljava/lang/String;" p)
                          p) (b2i (or (dex-if-eq fill 1) (dex-if-ge fill 2)))))))
                (return-from break-3)
                case-14
                (let ((color (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))
                  (let ((blend (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")))
                    (when (and (dex-if-nez blend) (dex-if-nez (dex-ushr-int color 24)))
                      (dex-invoke-direct this :self "fill" "(ILjava/lang/String;Z)V" color
                        (dex-invoke-direct this :self "everything" "()Ljava/lang/String;") 0))))
                (return-from break-3)
                case-15
                (dex-invoke-direct this :self "draw" "(Ljava/lang/String;ZLsnx/android/hwui/Pdf$Paint;Z)V"
                  (dex-invoke-direct this :self "everything" "()Ljava/lang/String;") 0
                  (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                    "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b) 0)
                (return-from break-3)
                case-16
                (let ((r-3 (dex-invoke-static "Lsnx/android/hwui/Pdf;" "rect" "(FFFF)Ljava/lang/String;"
                             (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                             (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                             (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                             (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F"))))
                  (dex-invoke-direct this :self "draw" "(Ljava/lang/String;ZLsnx/android/hwui/Pdf$Paint;Z)V"
                    r-3 0
                    (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                      "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b) 1))
                (return-from break-3)
                case-17
                (let ((r-4 (dex-invoke-static "Lsnx/android/hwui/Pdf;" "roundRect"
                             "(FFFFFF)Ljava/lang/String;"
                             (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                             (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                             (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                             (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                             (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                             (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F"))))
                  (dex-invoke-direct this :self "draw" "(Ljava/lang/String;ZLsnx/android/hwui/Pdf$Paint;Z)V"
                    r-4 0
                    (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                      "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b) 1))
                (return-from break-3)
                case-18
                (let ((o (dex-invoke-static "Lsnx/android/hwui/Pdf;" "oval" "(FFFF)Ljava/lang/String;"
                           (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                           (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                           (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")
                           (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F"))))
                  (dex-invoke-direct this :self "draw" "(Ljava/lang/String;ZLsnx/android/hwui/Pdf$Paint;Z)V" o
                    0
                    (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                      "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b) 1))
                (return-from break-3)
                case-19
                (let ((cx (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                  (let ((cy (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                    (let ((r-5 (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                      (dex-invoke-direct this :self "draw"
                        "(Ljava/lang/String;ZLsnx/android/hwui/Pdf$Paint;Z)V"
                        (dex-invoke-static "Lsnx/android/hwui/Pdf;" "oval" "(FFFF)Ljava/lang/String;"
                          (dex-sub-float cx r-5) (dex-sub-float cy r-5) (dex-add-float cx r-5)
                          (dex-add-float cy r-5)) 0
                        (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                          "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b) 1))))
                (return-from break-3)
                case-20
                (let ((l-2 (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                  (let ((t%-2 (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                    (let ((r-6 (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                      (let ((bt-2 (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                        (let ((start (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                          (let ((sweep (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                            (let ((center (b2i (dex-if-nez (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get"
                                                             "()B")))))
                              (let ((p-2 (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                                           "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b)))
                                (dex-invoke-direct this :self "draw"
                                  "(Ljava/lang/String;ZLsnx/android/hwui/Pdf$Paint;Z)V"
                                  (dex-invoke-static "Lsnx/android/hwui/Pdf;" "arc"
                                    "(FFFFFFZZ)Ljava/lang/String;" l-2 t%-2 r-6 bt-2 start sweep center
                                    (b2i (or
                                           (dex-if-ne
                                             (dex-iget p-2 "Lsnx/android/hwui/Pdf$Paint;" "style" "I") 1)
                                           (dex-if-nez center)))) 0 p-2 1)))))))))
                (return-from break-3)
                case-21
                (let ((count (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))
                  (let ((v (dex-invoke-static "Lsnx/android/hwui/Pdf;" "floats" "(Ljava/nio/ByteBuffer;I)[F" b
                             count)))
                    (let ((lines (java-new "Ljava/lang/StringBuilder;" "()V")))
                      (let* ((i 0))
                        (java-loop ((dex-if-lt (dex-add-int i 3) count) (setq i (dex-add-int i 4)))
                          (dex-invoke-virtual
                            (dex-invoke-virtual
                              (dex-invoke-virtual
                                (dex-invoke-virtual
                                  (dex-invoke-virtual
                                    (dex-invoke-virtual
                                      (dex-invoke-virtual
                                        (dex-invoke-virtual lines "Ljava/lang/StringBuilder;" "append"
                                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                          (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n"
                                            "(F)Ljava/lang/String;" (dex-aget v i)))
                                        "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 32)
                                      "Ljava/lang/StringBuilder;" "append"
                                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                      (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n" "(F)Ljava/lang/String;"
                                        (dex-aget v (dex-add-int i 1)))) "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " m "))
                                  "Ljava/lang/StringBuilder;" "append"
                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                  (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n" "(F)Ljava/lang/String;"
                                    (dex-aget v (dex-add-int i 2)))) "Ljava/lang/StringBuilder;" "append"
                                "(C)Ljava/lang/StringBuilder;" 32) "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n" "(F)Ljava/lang/String;"
                                (dex-aget v (dex-add-int i 3)))) "Ljava/lang/StringBuilder;" "append"
                            "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                            (dex-const-string (dex-utf16 32 108 10)))))
                      (let ((p-3 (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                                   "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b)))
                        (dex-iput p-3 "Lsnx/android/hwui/Pdf$Paint;" "style" "I" 1)
                        (dex-invoke-direct this :self "draw"
                          "(Ljava/lang/String;ZLsnx/android/hwui/Pdf$Paint;Z)V"
                          (dex-invoke-virtual lines "Ljava/lang/StringBuilder;" "toString"
                            "()Ljava/lang/String;") 0 p-3 1)))))
                (return-from break-3)
                case-24
                (let ((count-2 (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))
                  (let ((v-2 (dex-invoke-static "Lsnx/android/hwui/Pdf;" "floats" "(Ljava/nio/ByteBuffer;I)[F"
                               b count-2)))
                    (let ((p-4 (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                                 "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b)))
                      (let ((half (dex-div-float
                                    (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F"
                                      (dex-iget p-4 "Lsnx/android/hwui/Pdf$Paint;" "width" "F")
                                      (dex-int-to-float 1)) (dex-int-to-float 2))))
                        (let ((dots (java-new "Ljava/lang/StringBuilder;" "()V")))
                          (let* ((i-2 0))
                            (java-loop ((dex-if-lt (dex-add-int i-2 1) count-2)
                                        (setq i-2 (dex-add-int i-2 2)))
                              (let ((x (dex-aget v-2 i-2)))
                                (let ((y (dex-aget v-2 (dex-add-int i-2 1))))
                                  (dex-invoke-virtual dots "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                    (if (dex-if-eq (dex-iget p-4 "Lsnx/android/hwui/Pdf$Paint;" "cap" "I") 1)
                                      (dex-invoke-static "Lsnx/android/hwui/Pdf;" "oval"
                                        "(FFFF)Ljava/lang/String;" (dex-sub-float x half)
                                        (dex-sub-float y half) (dex-add-float x half) (dex-add-float y half))
                                      (dex-invoke-static "Lsnx/android/hwui/Pdf;" "rect"
                                        "(FFFF)Ljava/lang/String;" (dex-sub-float x half)
                                        (dex-sub-float y half) (dex-add-float x half) (dex-add-float y half))))))))
                          (dex-iput p-4 "Lsnx/android/hwui/Pdf$Paint;" "style" "I" 0)
                          (dex-invoke-direct this :self "draw"
                            "(Ljava/lang/String;ZLsnx/android/hwui/Pdf$Paint;Z)V"
                            (dex-invoke-virtual dots "Ljava/lang/StringBuilder;" "toString"
                              "()Ljava/lang/String;") 0 p-4 0))))))
                (return-from break-3)
                case-27
                (let ((fill-2 (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")))
                  (let ((p-5 (dex-invoke-static "Lsnx/android/hwui/Pdf;" "path"
                               "(Ljava/nio/ByteBuffer;)Ljava/lang/String;" b)))
                    (dex-invoke-direct this :self "draw" "(Ljava/lang/String;ZLsnx/android/hwui/Pdf$Paint;Z)V"
                      (if (dex-if-ge fill-2 2)
                        (dex-invoke-direct this :self "inverse" "(Ljava/lang/String;)Ljava/lang/String;" p-5)
                        p-5) (b2i (or (dex-if-eq fill-2 1) (dex-if-ge fill-2 2)))
                      (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                        "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b) 1)))
                (return-from break-3)
                case-28
                (dex-invoke-direct this :self "glyphs" "(Ljava/nio/ByteBuffer;)V" b)
                (return-from break-3)
                case-29
                (dex-invoke-direct this :self "bitmap" "(Ljava/nio/ByteBuffer;)V" b)
                (return-from break-3)
                case-30
                (dex-invoke-static "Lsnx/android/hwui/Pdf;" "floats" "(Ljava/nio/ByteBuffer;I)[F" b 4)
                (let ((layer-alpha (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))
                  (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")
                  (dex-invoke-direct this :self "push" "()V")
                  (java-set-field "alpha" "F"
                    (dex-mul-float (java-field "alpha" "F")
                      (dex-div-float (dex-int-to-float layer-alpha) (dex-const-float #x437F0000)))))
                (return-from break-3)
                case-31
                (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                             (java-string "snx: PdfDocument: display list operation " ("I" op) " at byte "
                               ("I" (dex-sub-int
                                      (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "position" "()I") 1)))))
                (return-from break-3))))))))
  (:method "transform" "([F)V" (m) (:private)
    (dex-invoke-direct this :self "cm" "([F)V" m)
    (java-set-field "matrix" "[F"
      (dex-invoke-static "Lsnx/android/hwui/Pdf;" "multiply" "([F[F)[F" m (java-field "matrix" "[F"))))
  (:method "cm" "([F)V" (m) (:private)
    (java-for-each (v "[F" m)
      (dex-invoke-virtual
        (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
          (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n" "(F)Ljava/lang/String;" v))
        "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 32))
    (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string (dex-utf16 99 109 10))))
  (:method "clip" "(Ljava/lang/String;Z)V" (path even-odd) (:private)
    (dex-invoke-virtual
      (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;" "append"
        "(Ljava/lang/String;)Ljava/lang/StringBuilder;" path) "Ljava/lang/StringBuilder;" "append"
      "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
      (if (dex-if-nez even-odd)
        (dex-const-string (dex-utf16 87 42 32 110 10))
        (dex-const-string (dex-utf16 87 32 110 10)))))
  (:method "everything" "()Ljava/lang/String;" () (:private)
    (java-return (dex-const-string (dex-utf16 45 49 48 48 48 48 48 32 45 49 48 48 48 48 48 32 50 48 48 48 48
                                     48 32 50 48 48 48 48 48 32 114 101 10))))
  (:method "inverse" "(Ljava/lang/String;)Ljava/lang/String;" (path) (:private)
    (java-return (java-string
                   ("Ljava/lang/String;" (dex-invoke-direct this :self "everything" "()Ljava/lang/String;"))
                   ("Ljava/lang/String;" path))))
  (:method "fill" "(ILjava/lang/String;Z)V" (color path even-odd) (:private)
    (dex-invoke-direct this :self "state" "(II)V" (dex-ushr-int color 24) 255)
    (dex-invoke-virtual
      (dex-invoke-virtual
        (dex-invoke-virtual
          (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
            "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
            (dex-invoke-static "Lsnx/android/hwui/Pdf;" "rgb" "(I)Ljava/lang/String;" color))
          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
          (dex-const-string (dex-utf16 32 114 103 10))) "Ljava/lang/StringBuilder;" "append"
        "(Ljava/lang/String;)Ljava/lang/StringBuilder;" path) "Ljava/lang/StringBuilder;" "append"
      "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
      (if (dex-if-nez even-odd)
        (dex-const-string (dex-utf16 102 42 10))
        (dex-const-string (dex-utf16 102 10)))))
  (:method "draw" "(Ljava/lang/String;ZLsnx/android/hwui/Pdf$Paint;Z)V" (path even-odd p shape) (:private)
    (let ((a (dex-ushr-int (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "color" "I") 24)))
      (when (or (dex-if-eqz a) (dex-if-eqz (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "blend" "I")))
        (java-return))
      (let ((c (dex-invoke-static "Lsnx/android/hwui/Pdf;" "rgb" "(I)Ljava/lang/String;"
                 (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "color" "I"))))
        (let ((fill (b2i (dex-if-ne (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "style" "I") 1))))
          (let ((stroke (b2i (dex-if-nez (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "style" "I")))))
            (dex-invoke-direct this :self "state" "(II)V" (if (dex-if-nez fill) a 255)
              (if (dex-if-nez stroke) a 255))
            (when (dex-if-nez stroke)
              (progn
                (dex-invoke-virtual
                  (dex-invoke-virtual
                    (dex-invoke-virtual
                      (dex-invoke-virtual
                        (dex-invoke-virtual
                          (dex-invoke-virtual
                            (dex-invoke-virtual
                              (dex-invoke-virtual
                                (dex-invoke-virtual
                                  (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;")
                                    "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;" c)
                                  "Ljava/lang/StringBuilder;" "append"
                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " RG "))
                                "Ljava/lang/StringBuilder;" "append"
                                "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n" "(F)Ljava/lang/String;"
                                  (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "width" "F")))
                              "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " w "))
                            "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
                            (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "cap" "I")) "Ljava/lang/StringBuilder;"
                          "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " J "))
                        "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
                        (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "join" "I")) "Ljava/lang/StringBuilder;"
                      "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " j "))
                    "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                    (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n" "(F)Ljava/lang/String;"
                      (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-int-to-float 1)
                        (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "miter" "F")))) "Ljava/lang/StringBuilder;"
                  "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " M "))
                (if (dex-if-nez (dex-iget-object p "Lsnx/android/hwui/Pdf$Paint;" "dash" "[F"))
                  (progn
                    (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;")
                      "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 91)
                    (java-for-each (d "[F" (dex-iget-object p "Lsnx/android/hwui/Pdf$Paint;" "dash" "[F"))
                      (dex-invoke-virtual
                        (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;")
                          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                          (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n" "(F)Ljava/lang/String;" d))
                        "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 32))
                    (dex-invoke-virtual
                      (dex-invoke-virtual
                        (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;")
                          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                          (dex-const-string "] ")) "Ljava/lang/StringBuilder;" "append"
                        "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                        (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n" "(F)Ljava/lang/String;"
                          (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "phase" "F")))
                      "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                      (dex-const-string " d")))
                  (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
                    "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "[] 0 d")))
                (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
                  "append" "(C)Ljava/lang/StringBuilder;" 10)))
            (when (dex-if-nez fill)
              (dex-invoke-virtual
                (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
                  "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" c) "Ljava/lang/StringBuilder;"
                "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                (dex-const-string (dex-utf16 32 114 103 10))))
            (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
              "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" path)
            (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
              "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
              (if (and (dex-if-nez fill) (dex-if-nez stroke))
                (if (dex-if-nez even-odd)
                  (dex-const-string (dex-utf16 66 42 10))
                  (dex-const-string (dex-utf16 66 10)))
                (if (dex-if-nez fill)
                  (if (dex-if-nez even-odd)
                    (dex-const-string (dex-utf16 102 42 10))
                    (dex-const-string (dex-utf16 102 10)))
                  (dex-const-string (dex-utf16 83 10))))))))))
  (:method "state" "(II)V" (fill-alpha stroke-alpha) (:private)
    (let ((f (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
               (dex-mul-float (dex-int-to-float fill-alpha) (java-field "alpha" "F")))))
      (let ((k (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                 (dex-mul-float (dex-int-to-float stroke-alpha) (java-field "alpha" "F")))))
        (dex-invoke-virtual
          (dex-invoke-virtual
            (dex-invoke-virtual
              (dex-invoke-virtual
                (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;") "Ljava/lang/StringBuilder;"
                  "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "/GS"))
                "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
                (dex-invoke-direct this :self "gs" "(I)I" f)) "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " gs /GS"))
            "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
            (dex-invoke-direct this :self "gs" "(I)I" k)) "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string (dex-utf16 115 32 103 115 10))))))
  (:method "gs" "(I)I" (a) (:private)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Integer;"
                     (dex-invoke-virtual
                       (dex-iget-object (java-field "this$0" "Lsnx/android/hwui/Pdf;")
                         "Lsnx/android/hwui/Pdf;" "alphas" "Ljava/util/TreeMap;") "Ljava/util/TreeMap;"
                       "computeIfAbsent" "(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;"
                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" a)
                       (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                         "(Ljava/lang/Object;)Ljava/lang/Object;"
                         (:invoke-direct :self "lambda$gs$0" "(Ljava/lang/Integer;)Ljava/lang/Integer;") this)))
                   "Ljava/lang/Integer;" "intValue" "()I")))
  (:method "glyphs" "(Ljava/nio/ByteBuffer;)V" (b) (:private)
    (let ((font (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))
      (let ((size (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
        (let ((scale-x (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
          (let ((skew (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
            (let ((bold (b2i (dex-if-nez (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "get" "()B")))))
              (let ((count (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))
                (let ((ids (dex-new-array "[I" count)))
                  (let* ((i 0))
                    (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
                      (let* ((%array-3 ids) (%index-4 i))
                        (dex-aput %array-3 %index-4
                          (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))))
                  (let ((pos (dex-invoke-static "Lsnx/android/hwui/Pdf;" "floats" "(Ljava/nio/ByteBuffer;I)[F"
                               b (dex-mul-int 2 count))))
                    (let ((p (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                               "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b)))
                      (when (or
                              (dex-if-eqz (dex-ushr-int
                                            (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "color" "I") 24))
                              (dex-if-eqz count))
                        (java-return))
                      (let ((f (dex-check-cast "Lsnx/android/hwui/Pdf$Font;"
                                 (dex-invoke-interface
                                   (dex-iget-object (java-field "this$0" "Lsnx/android/hwui/Pdf;")
                                     "Lsnx/android/hwui/Pdf;" "fonts" "Ljava/util/Map;") "Ljava/util/Map;"
                                   "computeIfAbsent"
                                   "(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;"
                                   (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                                     font) (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                                             "(Ljava/lang/Object;)Ljava/lang/Object;"
                                             (:invoke-static :self "lambda$glyphs$1"
                                               "(Ljava/lang/Integer;)Lsnx/android/hwui/Pdf$Font;"))))))
                        (let ((number (dex-add-int 1 (dex-invoke-virtual
                                                       (java-new "Ljava/util/ArrayList;"
                                                         "(Ljava/util/Collection;)V"
                                                         (dex-invoke-interface
                                                           (dex-iget-object
                                                             (java-field "this$0" "Lsnx/android/hwui/Pdf;")
                                                             "Lsnx/android/hwui/Pdf;" "fonts"
                                                             "Ljava/util/Map;") "Ljava/util/Map;" "keySet"
                                                           "()Ljava/util/Set;")) "Ljava/util/ArrayList;"
                                                       "indexOf" "(Ljava/lang/Object;)I"
                                                       (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                                         "(I)Ljava/lang/Integer;" font)))))
                          (dex-invoke-direct this :self "state" "(II)V"
                            (dex-ushr-int (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "color" "I") 24)
                            (dex-ushr-int (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "color" "I") 24))
                          (let ((c (dex-invoke-static "Lsnx/android/hwui/Pdf;" "rgb" "(I)Ljava/lang/String;"
                                     (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "color" "I"))))
                            (dex-invoke-virtual
                              (dex-invoke-virtual
                                (dex-invoke-virtual
                                  (dex-invoke-virtual
                                    (dex-invoke-virtual
                                      (dex-invoke-virtual
                                        (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;")
                                          "Ljava/lang/StringBuilder;" "append"
                                          "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                          (dex-const-string (dex-utf16 66 84 10 47 70)))
                                        "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
                                        number) "Ljava/lang/StringBuilder;" "append"
                                      "(C)Ljava/lang/StringBuilder;" 32) "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                    (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n" "(F)Ljava/lang/String;"
                                      size)) "Ljava/lang/StringBuilder;" "append"
                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " Tf "))
                                "Ljava/lang/StringBuilder;" "append"
                                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" c) "Ljava/lang/StringBuilder;"
                              "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-const-string " rg "))
                            (if (dex-if-nez bold)
                              (dex-invoke-virtual
                                (dex-invoke-virtual
                                  (dex-invoke-virtual
                                    (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;")
                                      "Ljava/lang/StringBuilder;" "append"
                                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;" c)
                                    "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " RG "))
                                  "Ljava/lang/StringBuilder;" "append"
                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                  (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n" "(F)Ljava/lang/String;"
                                    (dex-div-float size (dex-int-to-float 24)))) "Ljava/lang/StringBuilder;"
                                "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                (dex-const-string (dex-utf16 32 119 32 50 32 84 114 10)))
                              (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;")
                                "Ljava/lang/StringBuilder;" "append"
                                "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                (dex-const-string (dex-utf16 48 32 84 114 10))))
                            (let* ((i-2 0))
                              (java-loop ((dex-if-lt i-2 count) (setq i-2 (dex-add-int i-2 1)))
                                (dex-invoke-virtual
                                  (dex-iget-object f "Lsnx/android/hwui/Pdf$Font;" "glyphs"
                                    "Ljava/util/BitSet;") "Ljava/util/BitSet;" "set" "(I)V" (dex-aget ids i-2))
                                (dex-invoke-virtual
                                  (dex-invoke-virtual
                                    (dex-invoke-virtual
                                      (dex-invoke-virtual
                                        (dex-invoke-virtual
                                          (dex-invoke-virtual
                                            (dex-invoke-virtual
                                              (dex-invoke-virtual
                                                (dex-invoke-virtual
                                                  (dex-invoke-virtual
                                                    (java-field "s" "Ljava/lang/StringBuilder;")
                                                    "Ljava/lang/StringBuilder;" "append"
                                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                                    (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n"
                                                      "(F)Ljava/lang/String;" scale-x))
                                                  "Ljava/lang/StringBuilder;" "append"
                                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                                  (dex-const-string " 0 ")) "Ljava/lang/StringBuilder;"
                                                "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                                (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n"
                                                  "(F)Ljava/lang/String;" (dex-neg-float skew)))
                                              "Ljava/lang/StringBuilder;" "append"
                                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                              (dex-const-string " -1 ")) "Ljava/lang/StringBuilder;" "append"
                                            "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                            (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n"
                                              "(F)Ljava/lang/String;" (dex-aget pos (dex-mul-int 2 i-2))))
                                          "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                                          32) "Ljava/lang/StringBuilder;" "append"
                                        "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                        (dex-invoke-static "Lsnx/android/hwui/Pdf;" "n"
                                          "(F)Ljava/lang/String;"
                                          (dex-aget pos (dex-add-int (dex-mul-int 2 i-2) 1))))
                                      "Ljava/lang/StringBuilder;" "append"
                                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                      (dex-const-string " Tm <")) "Ljava/lang/StringBuilder;" "append"
                                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                    (dex-invoke-static "Ljava/lang/String;" "format"
                                      "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                                      (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")
                                      (dex-const-string "%04x")
                                      (java-array "[Ljava/lang/Object;"
                                        (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                          "(I)Ljava/lang/Integer;" (dex-aget ids i-2)))))
                                  "Ljava/lang/StringBuilder;" "append"
                                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                  (dex-const-string (dex-utf16 62 32 84 106 10)))))
                            (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;")
                              "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-const-string (dex-utf16 69 84 10))))))))))))))))
  (:method "bitmap" "(Ljava/nio/ByteBuffer;)V" (b) (:private)
    (let ((id (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getInt" "()I")))
      (let ((sl (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
        (let ((st (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
          (let ((sr (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
            (let ((sb (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
              (let ((dl (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                (let ((dt (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                  (let ((dr (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                    (let ((db (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "getFloat" "()F")))
                      (let ((p (dex-invoke-static "Lsnx/android/hwui/Pdf;" "paint"
                                 "(Ljava/nio/ByteBuffer;)Lsnx/android/hwui/Pdf$Paint;" b)))
                        (let ((bm (dex-check-cast "Landroid/graphics/Bitmap;"
                                    (dex-invoke-interface (java-field "bitmaps" "Ljava/util/Map;")
                                      "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                      (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                        "(I)Ljava/lang/Integer;" id)))))
                          (when (or
                                  (or (dex-if-eqz bm) (dex-if-lez (dex-cmpg-float sr sl)))
                                  (dex-if-lez (dex-cmpg-float sb st)))
                            (java-return))
                          (let ((pixels (dex-invoke-virtual bm "Landroid/graphics/Bitmap;" "pixels" "()[I")))
                            (when (dex-if-eqz pixels)
                              (progn
                                (when (dex-if-nez (dex-invoke-virtual bm "Landroid/graphics/Bitmap;"
                                                    "drawingOrNull" "()Lsnx/android/hwui/DisplayList;"))
                                  (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;"
                                               "(Ljava/lang/String;)V"
                                               (java-string "snx: PdfDocument: bitmap " ("I" id) " ("
                                                 ("I" (dex-invoke-virtual bm "Landroid/graphics/Bitmap;"
                                                        "getWidth" "()I")) "x"
                                                 ("I" (dex-invoke-virtual bm "Landroid/graphics/Bitmap;"
                                                        "getHeight" "()I"))
                                                 ") was drawn by a canvas, whose pixels only the GPU has"))))
                                (java-return)))
                            (let ((tint (if (and
                                              (dex-if-eq
                                                (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "filter" "I") 1)
                                              (or
                                                (dex-if-eq
                                                  (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "filterBlend" "I")
                                                  5)
                                                (dex-if-eq
                                                  (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "filterBlend" "I")
                                                  9)))
                                          (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "filterColor" "I")
                                          0)))
                              (let ((image (dex-invoke-virtual
                                             (dex-check-cast "Ljava/lang/Integer;"
                                               (dex-invoke-interface
                                                 (dex-iget-object
                                                   (java-field "this$0" "Lsnx/android/hwui/Pdf;")
                                                   "Lsnx/android/hwui/Pdf;" "imageOf" "Ljava/util/Map;")
                                                 "Ljava/util/Map;" "computeIfAbsent"
                                                 "(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;"
                                                 (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                                   "(I)Ljava/lang/Integer;"
                                                   (dex-add-int (dex-mul-int 31 id) tint))
                                                 (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                                                   "(Ljava/lang/Object;)Ljava/lang/Object;"
                                                   (:invoke-direct :self "lambda$bitmap$2"
                                                     "([ILandroid/graphics/Bitmap;ILjava/lang/Integer;)Ljava/lang/Integer;")
                                                   this pixels bm tint))) "Ljava/lang/Integer;" "intValue"
                                             "()I")))
                                (let ((sx (dex-div-float (dex-sub-float dr dl) (dex-sub-float sr sl))))
                                  (let ((sy (dex-div-float (dex-sub-float db dt) (dex-sub-float sb st))))
                                    (dex-invoke-direct this :self "push" "()V")
                                    (dex-invoke-direct this :self "clip" "(Ljava/lang/String;Z)V"
                                      (dex-invoke-static "Lsnx/android/hwui/Pdf;" "rect"
                                        "(FFFF)Ljava/lang/String;" dl dt dr db) 0)
                                    (dex-invoke-direct this :self "state" "(II)V"
                                      (dex-div-int
                                        (dex-mul-int (if (dex-if-nez tint) (dex-ushr-int tint 24) 255)
                                          (dex-ushr-int
                                            (dex-iget p "Lsnx/android/hwui/Pdf$Paint;" "color" "I") 24)) 255)
                                      255)
                                    (let ((w (dex-mul-float
                                               (dex-int-to-float (dex-invoke-virtual bm
                                                                   "Landroid/graphics/Bitmap;" "getWidth"
                                                                   "()I")) sx)))
                                      (let ((h (dex-mul-float
                                                 (dex-int-to-float (dex-invoke-virtual bm
                                                                     "Landroid/graphics/Bitmap;" "getHeight"
                                                                     "()I")) sy)))
                                        (dex-invoke-direct this :self "cm" "([F)V"
                                          (java-array "[F" w (dex-int-to-float 0) (dex-int-to-float 0)
                                            (dex-neg-float h) (dex-sub-float dl (dex-mul-float sl sx))
                                            (dex-add-float (dex-sub-float dt (dex-mul-float st sy)) h)))
                                        (dex-invoke-virtual
                                          (dex-invoke-virtual
                                            (dex-invoke-virtual (java-field "s" "Ljava/lang/StringBuilder;")
                                              "Ljava/lang/StringBuilder;" "append"
                                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                              (dex-const-string "/Im")) "Ljava/lang/StringBuilder;" "append"
                                            "(I)Ljava/lang/StringBuilder;" image) "Ljava/lang/StringBuilder;"
                                          "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                                          (dex-const-string (dex-utf16 32 68 111 10)))
                                        (dex-invoke-direct this :self "pop" "()V"))))))))))))))))))))
  (:method "lambda$gs$0" "(Ljava/lang/Integer;)Ljava/lang/Integer;" (x) (:private :synthetic)
    (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                   (dex-add-int
                     (dex-invoke-virtual
                       (dex-iget-object (java-field "this$0" "Lsnx/android/hwui/Pdf;")
                         "Lsnx/android/hwui/Pdf;" "alphas" "Ljava/util/TreeMap;") "Ljava/util/TreeMap;" "size"
                       "()I") 1))))
  (:method "lambda$glyphs$1" "(Ljava/lang/Integer;)Lsnx/android/hwui/Pdf$Font;" (h)
      (:private :static :synthetic)
    (let ((file (dex-invoke-static "Lsnx/android/hwui/Text;" "file" "(I)[Ljava/lang/Object;"
                  (dex-invoke-virtual h "Ljava/lang/Integer;" "intValue" "()I"))))
      (when (dex-if-eqz file)
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "snx: PdfDocument: font " ("Ljava/lang/Object;" h) " has no file"))))
      (java-return (java-new "Lsnx/android/hwui/Pdf$Font;" "(Ljava/lang/String;I)V"
                     (dex-check-cast "Ljava/lang/String;" (dex-aget-object file 0))
                     (dex-invoke-virtual (dex-check-cast "Ljava/lang/Integer;" (dex-aget-object file 1))
                       "Ljava/lang/Integer;" "intValue" "()I")))))
  (:method "lambda$bitmap$2" "([ILandroid/graphics/Bitmap;ILjava/lang/Integer;)Ljava/lang/Integer;"
      (pixels bm tint k) (:private :synthetic)
    (dex-invoke-interface
      (dex-iget-object (java-field "this$0" "Lsnx/android/hwui/Pdf;") "Lsnx/android/hwui/Pdf;" "images"
        "Ljava/util/List;") "Ljava/util/List;" "add" "(Ljava/lang/Object;)Z"
      (dex-invoke-static "Lsnx/android/hwui/Pdf;" "image" "([IIII)Lsnx/android/hwui/Pdf$Image;" pixels
        (dex-invoke-virtual bm "Landroid/graphics/Bitmap;" "getWidth" "()I")
        (dex-invoke-virtual bm "Landroid/graphics/Bitmap;" "getHeight" "()I") tint))
    (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                   (dex-invoke-interface
                     (dex-iget-object (java-field "this$0" "Lsnx/android/hwui/Pdf;") "Lsnx/android/hwui/Pdf;"
                       "images" "Ljava/util/List;") "Ljava/util/List;" "size" "()I")))))
(java-class "Lsnx/android/hwui/Pdf$Paint;"
  (:super "Ljava/lang/Object;" :access (:private :static :final) :source "snx/android/hwui/Pdf.java"
    :outer "Lsnx/android/hwui/Pdf;")
  (:field "color" "I")
  (:field "style" "I")
  (:field "cap" "I")
  (:field "join" "I")
  (:field "blend" "I")
  (:field "filter" "I")
  (:field "filterColor" "I")
  (:field "filterBlend" "I")
  (:field "width" "F")
  (:field "miter" "F")
  (:field "phase" "F")
  (:field "dash" "[F")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Lsnx/android/hwui/Pdf$Objects;"
  (:super "Ljava/lang/Object;" :access (:private :static :final) :source "snx/android/hwui/Pdf.java"
    :outer "Lsnx/android/hwui/Pdf;")
  (:field "bodies" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "bodies" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "reserve" "()I" () ()
    (dex-invoke-virtual (java-field "bodies" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" 0)
    (java-return (dex-invoke-virtual (java-field "bodies" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "set" "(ILjava/lang/String;)V" (ref body) ()
    (dex-check-cast "[B" (dex-invoke-virtual (java-field "bodies" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "set" "(ILjava/lang/Object;)Ljava/lang/Object;"
                           (dex-sub-int ref 1) (dex-invoke-virtual body "Ljava/lang/String;" "getBytes"
                                                 "(Ljava/nio/charset/Charset;)[B"
                                                 (dex-sget-object "Ljava/nio/charset/StandardCharsets;"
                                                   "ISO_8859_1" "Ljava/nio/charset/Charset;")))))
  (:method "add" "(Ljava/lang/String;)I" (body) ()
    (let ((ref (dex-invoke-virtual this :self "reserve" "()I")))
      (dex-invoke-virtual this :self "set" "(ILjava/lang/String;)V" ref body)
      (java-return ref)))
  (:method "stream" "(Ljava/lang/String;[B)I" (dictionary data) ()
    (let ((ref (dex-invoke-virtual this :self "reserve" "()I")))
      (dex-invoke-virtual this :self "setStream" "(ILjava/lang/String;[B)V" ref dictionary data)
      (java-return ref)))
  (:method "setStream" "(ILjava/lang/String;[B)V" (ref dictionary data) ()
    (let ((d (java-new "Ljava/util/zip/Deflater;" "(I)V"
               (dex-sget "Ljava/util/zip/Deflater;" "BEST_COMPRESSION" "I"))))
      (dex-invoke-virtual d "Ljava/util/zip/Deflater;" "setInput" "([B)V" data)
      (dex-invoke-virtual d "Ljava/util/zip/Deflater;" "finish" "()V")
      (let ((z (java-new "Ljava/io/ByteArrayOutputStream;" "()V")))
        (let ((buf (dex-new-array "[B" 65536)))
          (java-loop ((not (dex-if-nez (dex-invoke-virtual d "Ljava/util/zip/Deflater;" "finished" "()Z"))))
            (dex-invoke-virtual z "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V" buf 0
              (dex-invoke-virtual d "Ljava/util/zip/Deflater;" "deflate" "([B)I" buf)))
          (dex-invoke-virtual d "Ljava/util/zip/Deflater;" "end" "()V")
          (let ((body (java-new "Ljava/io/ByteArrayOutputStream;" "()V")))
            (let ((head (dex-invoke-virtual
                          (java-string "<< " ("Ljava/lang/String;" dictionary)
                            " /Filter /FlateDecode /Length "
                            ("I" (dex-invoke-virtual z "Ljava/io/ByteArrayOutputStream;" "size" "()I"))
                            ("Ljava/lang/String;" (dex-const-string (dex-utf16 32 62 62 10 115 116 114 101 97
                                                                      109 10)))) "Ljava/lang/String;"
                          "getBytes" "(Ljava/nio/charset/Charset;)[B"
                          (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "ISO_8859_1"
                            "Ljava/nio/charset/Charset;"))))
              (dex-invoke-virtual body "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V" head 0
                (dex-array-length head))
              (dex-invoke-virtual body "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V"
                (dex-invoke-virtual z "Ljava/io/ByteArrayOutputStream;" "toByteArray" "()[B") 0
                (dex-invoke-virtual z "Ljava/io/ByteArrayOutputStream;" "size" "()I"))
              (let ((tail (dex-invoke-virtual
                            (dex-const-string (dex-utf16 10 101 110 100 115 116 114 101 97 109))
                            "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
                            (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "ISO_8859_1"
                              "Ljava/nio/charset/Charset;"))))
                (dex-invoke-virtual body "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V" tail 0
                  (dex-array-length tail))
                (dex-check-cast "[B" (dex-invoke-virtual (java-field "bodies" "Ljava/util/ArrayList;")
                                       "Ljava/util/ArrayList;" "set" "(ILjava/lang/Object;)Ljava/lang/Object;"
                                       (dex-sub-int ref 1) (dex-invoke-virtual body
                                                             "Ljava/io/ByteArrayOutputStream;" "toByteArray"
                                                             "()[B"))))))))))
  (:method "writeTo" "(Ljava/io/OutputStream;I)V" (out root) ()
    (let ((f (java-new "Ljava/io/ByteArrayOutputStream;" "()V")))
      (let ((header (dex-invoke-virtual
                      (dex-const-string (dex-utf16 37 80 68 70 45 49 46 52 10 37 226 227 207 211 10))
                      "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
                      (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "ISO_8859_1"
                        "Ljava/nio/charset/Charset;"))))
        (dex-invoke-virtual f "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V" header 0
          (dex-array-length header))
        (let ((offsets (dex-new-array "[J" (dex-invoke-virtual (java-field "bodies" "Ljava/util/ArrayList;")
                                             "Ljava/util/ArrayList;" "size" "()I"))))
          (let* ((i 0))
            (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "bodies" "Ljava/util/ArrayList;")
                                       "Ljava/util/ArrayList;" "size" "()I"))
                        (setq i (dex-add-int i 1)))
              (let* ((%array-3 offsets) (%index-4 i))
                (dex-aput-wide %array-3 %index-4
                  (dex-int-to-long (dex-invoke-virtual f "Ljava/io/ByteArrayOutputStream;" "size" "()I"))))
              (let ((head (dex-invoke-virtual
                            (java-string ("I" (dex-add-int i 1))
                              ("Ljava/lang/String;" (dex-const-string (dex-utf16 32 48 32 111 98 106 10))))
                            "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
                            (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "ISO_8859_1"
                              "Ljava/nio/charset/Charset;"))))
                (dex-invoke-virtual f "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V" head 0
                  (dex-array-length head))
                (dex-invoke-virtual f "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V"
                  (dex-check-cast "[B" (dex-invoke-virtual (java-field "bodies" "Ljava/util/ArrayList;")
                                         "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)) 0
                  (dex-array-length (dex-check-cast "[B" (dex-invoke-virtual
                                                           (java-field "bodies" "Ljava/util/ArrayList;")
                                                           "Ljava/util/ArrayList;" "get"
                                                           "(I)Ljava/lang/Object;" i))))
                (let ((end (dex-invoke-virtual (dex-const-string (dex-utf16 10 101 110 100 111 98 106 10))
                             "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
                             (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "ISO_8859_1"
                               "Ljava/nio/charset/Charset;"))))
                  (dex-invoke-virtual f "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V" end 0
                    (dex-array-length end))))))
          (let ((xref (dex-int-to-long (dex-invoke-virtual f "Ljava/io/ByteArrayOutputStream;" "size" "()I"))))
            (let ((t% (dex-invoke-virtual
                        (dex-invoke-virtual
                          (java-new "Ljava/lang/StringBuilder;" "(Ljava/lang/String;)V"
                            (dex-const-string (dex-utf16 120 114 101 102 10 48 32)))
                          "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
                          (dex-add-int
                            (dex-invoke-virtual (java-field "bodies" "Ljava/util/ArrayList;")
                              "Ljava/util/ArrayList;" "size" "()I") 1)) "Ljava/lang/StringBuilder;" "append"
                        "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                        (dex-const-string (dex-utf16 10 48 48 48 48 48 48 48 48 48 48 32 54 53 53 51 53 32 102
                                            32 10)))))
              (java-for-each (off "[J" offsets)
                (dex-invoke-virtual t% "Ljava/lang/StringBuilder;" "append"
                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                  (dex-invoke-static "Ljava/lang/String;" "format"
                    "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                    (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")
                    (dex-const-string (dex-utf16 37 48 49 48 100 32 48 48 48 48 48 32 110 32 10))
                    (java-array "[Ljava/lang/Object;"
                      (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" off)))))
              (dex-invoke-virtual
                (dex-invoke-virtual
                  (dex-invoke-virtual
                    (dex-invoke-virtual
                      (dex-invoke-virtual
                        (dex-invoke-virtual
                          (dex-invoke-virtual t% "Ljava/lang/StringBuilder;" "append"
                            "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                            (dex-const-string (dex-utf16 116 114 97 105 108 101 114 10 60 60 32 47 83 105 122
                                                101 32))) "Ljava/lang/StringBuilder;" "append"
                          "(I)Ljava/lang/StringBuilder;"
                          (dex-add-int
                            (dex-invoke-virtual (java-field "bodies" "Ljava/util/ArrayList;")
                              "Ljava/util/ArrayList;" "size" "()I") 1)) "Ljava/lang/StringBuilder;" "append"
                        "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " /Root "))
                      "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;" root)
                    "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                    (dex-const-string (dex-utf16 32 48 32 82 32 62 62 10 115 116 97 114 116 120 114 101 102 10)))
                  "Ljava/lang/StringBuilder;" "append" "(J)Ljava/lang/StringBuilder;" xref)
                "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                (dex-const-string (dex-utf16 10 37 37 69 79 70 10)))
              (let ((tail (dex-invoke-virtual
                            (dex-invoke-virtual t% "Ljava/lang/StringBuilder;" "toString"
                              "()Ljava/lang/String;") "Ljava/lang/String;" "getBytes"
                            "(Ljava/nio/charset/Charset;)[B"
                            (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "ISO_8859_1"
                              "Ljava/nio/charset/Charset;"))))
                (dex-invoke-virtual f "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V" tail 0
                  (dex-array-length tail))
                (dex-invoke-virtual f "Ljava/io/ByteArrayOutputStream;" "writeTo" "(Ljava/io/OutputStream;)V"
                  out)))))))))
(java-class "Lsnx/android/hwui/Text;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/hwui/Text.java")
  (:field "FILES" "Ljava/util/HashMap;" (:private :static :final))
  (:field "defaultFont" "I" (:private :static))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "loadFont" "(Ljava/lang/String;I)I" (path index) (:public :static :synchronized)
    (let ((font (dex-invoke-static :self "nativeLoadFont" "(Ljava/lang/String;I)I" path index)))
      (when (dex-if-nez font)
        (dex-check-cast "[Ljava/lang/Object;"
          (dex-invoke-virtual (dex-sget-object :self "FILES" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
            "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
            (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" font)
            (java-array "[Ljava/lang/Object;" path
              (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" index)))))
      (java-return font)))
  (:todo "nativeLoadFont" "(Ljava/lang/String;I)I" (path index) (:private :static :native))
  (:method "file" "(I)[Ljava/lang/Object;" (font) (:public :static :synchronized)
    (java-return (dex-check-cast "[Ljava/lang/Object;"
                   (dex-invoke-virtual (dex-sget-object :self "FILES" "Ljava/util/HashMap;")
                     "Ljava/util/HashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" font)))))
  (:todo "metrics" "(IF[F)V" (font size out) (:public :static :native))
  (:todo "shape" "(IFFF[CIIIIZ[I[F[F[F)I"
    (font size scale-x letter-spacing text start count context-start context-end rtl glyphs positions advances
      total) (:public :static :native))
  (:todo "hasGlyph" "(II)Z" (font code-point) (:public :static :native))
  (:todo "bounds" "(IF[I[FI[F)V" (font size glyphs positions count out) (:public :static :native))
  (:method "defaultFont" "()I" () (:public :static :synchronized)
    (when (dex-if-eqz (dex-sget :self "defaultFont" "I"))
      (let ((dir (dex-invoke-static "Ljava/lang/System;" "getProperty"
                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                   (dex-const-string "snx.android.fonts") (dex-const-string "android-fonts"))))
        (dex-sput :self "defaultFont" "I"
          (dex-invoke-static :self "loadFont" "(Ljava/lang/String;I)I"
            (dex-invoke-virtual
              (java-new "Ljava/io/File;" "(Ljava/lang/String;Ljava/lang/String;)V" dir
                (dex-const-string "NotoSansJP-Subset.ttf")) "Ljava/io/File;" "getPath" "()Ljava/lang/String;")
            0))
        (when (dex-if-eqz (dex-sget :self "defaultFont" "I"))
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                       (java-string "snx: no font in " ("Ljava/lang/String;" dir)))))))
    (java-return (dex-sget :self "defaultFont" "I")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "FILES" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))))
(java-class "Lsnx/android/hwui/TrueType;"
  (:super "Ljava/lang/Object;" :access (:final) :source "snx/android/hwui/TrueType.java")
  (:field "font" "Ljava/nio/ByteBuffer;" (:private :final))
  (:field "tables" "Ljava/util/Map;" (:private :final))
  (:field "unitsPerEm" "I" (:final))
  (:field "xMin" "I" (:final))
  (:field "yMin" "I" (:final))
  (:field "xMax" "I" (:final))
  (:field "yMax" "I" (:final))
  (:field "ascent" "I" (:final))
  (:field "descent" "I" (:final))
  (:field "glyphCount" "I" (:private :final))
  (:field "metricCount" "I" (:private :final))
  (:field "longOffsets" "Z" (:private :final))
  (:method "<init>" "([BI)V" (file index) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "tables" "Ljava/util/Map;" (java-new "Ljava/util/TreeMap;" "()V"))
    (java-set-field "font" "Ljava/nio/ByteBuffer;"
      (dex-invoke-static "Ljava/nio/ByteBuffer;" "wrap" "([B)Ljava/nio/ByteBuffer;" file))
    (let ((directory 0))
      (when (dex-if-eq
              (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "getInt"
                "(I)I" 0) 1953784678)
        (progn
          (when (or
                  (dex-if-ltz index)
                  (dex-if-ge index (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                     "Ljava/nio/ByteBuffer;" "getInt" "(I)I" 8)))
            (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                         (java-string "snx: the font collection has "
                           ("I" (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                  "Ljava/nio/ByteBuffer;" "getInt" "(I)I" 8)) " faces, not " ("I" index)))))
          (setq directory (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                            "Ljava/nio/ByteBuffer;" "getInt" "(I)I" (dex-add-int 12 (dex-mul-int 4 index))))))
      (let ((version (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                       "getInt" "(I)I" directory)))
        (when (and (dex-if-ne version 65536) (dex-if-ne version 1953658213))
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (dex-invoke-static "Ljava/lang/String;" "format"
                         "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                         (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")
                         (dex-const-string
                           "snx: a PDF carries TrueType outlines; this font's version is 0x%08x (0x4f54544f is CFF)")
                         (java-array "[Ljava/lang/Object;"
                           (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" version))))))
        (let ((count (dex-and-int
                       (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                         "getShort" "(I)S" (dex-add-int directory 4)) 65535)))
          (let* ((i 0))
            (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
              (let ((at (dex-add-int (dex-add-int directory 12) (dex-mul-int 16 i))))
                (let ((tag (dex-new-array "[B" 4)))
                  (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                    "get" "(I[B)Ljava/nio/ByteBuffer;" at tag)
                  (dex-check-cast "[I" (dex-invoke-interface (java-field "tables" "Ljava/util/Map;")
                                         "Ljava/util/Map;" "put"
                                         "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                                         (java-new "Ljava/lang/String;" "([BLjava/nio/charset/Charset;)V" tag
                                           (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "ISO_8859_1"
                                             "Ljava/nio/charset/Charset;"))
                                         (java-array "[I"
                                           (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                             "Ljava/nio/ByteBuffer;" "getInt" "(I)I" (dex-add-int at 8))
                                           (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                             "Ljava/nio/ByteBuffer;" "getInt" "(I)I" (dex-add-int at 12)))))))))
          (java-for-each (need "[Ljava/lang/String;"
                           (java-array "[Ljava/lang/String;" (dex-const-string "head")
                             (dex-const-string "hhea") (dex-const-string "hmtx") (dex-const-string "maxp")
                             (dex-const-string "loca") (dex-const-string "glyf")))
            (when (not (dex-if-nez (dex-invoke-interface (java-field "tables" "Ljava/util/Map;")
                                     "Ljava/util/Map;" "containsKey" "(Ljava/lang/Object;)Z" need)))
              (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                           (java-string "snx: the font has no " ("Ljava/lang/String;" need) " table")))))
          (let ((head (dex-aget
                        (dex-check-cast "[I" (dex-invoke-interface (java-field "tables" "Ljava/util/Map;")
                                               "Ljava/util/Map;" "get"
                                               "(Ljava/lang/Object;)Ljava/lang/Object;"
                                               (dex-const-string "head"))) 0)))
            (java-set-field "unitsPerEm" "I"
              (dex-and-int
                (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                  "getShort" "(I)S" (dex-add-int head 18)) 65535))
            (java-set-field "xMin" "I"
              (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                "getShort" "(I)S" (dex-add-int head 36)))
            (java-set-field "yMin" "I"
              (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                "getShort" "(I)S" (dex-add-int head 38)))
            (java-set-field "xMax" "I"
              (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                "getShort" "(I)S" (dex-add-int head 40)))
            (java-set-field "yMax" "I"
              (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                "getShort" "(I)S" (dex-add-int head 42)))
            (java-set-field "longOffsets" "Z"
              (b2i (dex-if-nez (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                 "Ljava/nio/ByteBuffer;" "getShort" "(I)S" (dex-add-int head 50)))))
            (let ((hhea (dex-aget
                          (dex-check-cast "[I" (dex-invoke-interface (java-field "tables" "Ljava/util/Map;")
                                                 "Ljava/util/Map;" "get"
                                                 "(Ljava/lang/Object;)Ljava/lang/Object;"
                                                 (dex-const-string "hhea"))) 0)))
              (java-set-field "ascent" "I"
                (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                  "getShort" "(I)S" (dex-add-int hhea 4)))
              (java-set-field "descent" "I"
                (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                  "getShort" "(I)S" (dex-add-int hhea 6)))
              (java-set-field "metricCount" "I"
                (dex-and-int
                  (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                    "getShort" "(I)S" (dex-add-int hhea 34)) 65535))
              (java-set-field "glyphCount" "I"
                (dex-and-int
                  (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                    "getShort" "(I)S" (dex-add-int
                                        (dex-aget
                                          (dex-check-cast "[I" (dex-invoke-interface
                                                                 (java-field "tables" "Ljava/util/Map;")
                                                                 "Ljava/util/Map;" "get"
                                                                 "(Ljava/lang/Object;)Ljava/lang/Object;"
                                                                 (dex-const-string "maxp"))) 0) 4)) 65535))))))))
  (:method "advance" "(I)I" (glyph) ()
    (let ((hmtx (dex-aget
                  (dex-check-cast "[I" (dex-invoke-interface (java-field "tables" "Ljava/util/Map;")
                                         "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                         (dex-const-string "hmtx"))) 0)))
      (java-return (dex-and-int
                     (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                       "getShort" "(I)S" (dex-add-int hmtx (dex-mul-int 4 (dex-invoke-static
                                                                            "Ljava/lang/Math;" "min" "(II)I"
                                                                            glyph (dex-sub-int
                                                                                    (java-field "metricCount"
                                                                                      "I") 1))))) 65535))))
  (:method "name" "()Ljava/lang/String;" () ()
    (let ((t% (dex-check-cast "[I" (dex-invoke-interface (java-field "tables" "Ljava/util/Map;")
                                     "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                     (dex-const-string "name")))))
      (when (dex-if-nez t%)
        (let ((count (dex-and-int
                       (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                         "getShort" "(I)S" (dex-add-int (dex-aget t% 0) 2)) 65535)))
          (let ((strings (dex-add-int (dex-aget t% 0)
                           (dex-and-int
                             (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                               "Ljava/nio/ByteBuffer;" "getShort" "(I)S" (dex-add-int (dex-aget t% 0) 4))
                             65535))))
            (let* ((i 0))
              (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
                (let ((r (dex-add-int (dex-add-int (dex-aget t% 0) 6) (dex-mul-int 12 i))))
                  (let ((platform (dex-and-int
                                    (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                      "Ljava/nio/ByteBuffer;" "getShort" "(I)S" r) 65535)))
                    (let ((id (dex-and-int
                                (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                  "Ljava/nio/ByteBuffer;" "getShort" "(I)S" (dex-add-int r 6)) 65535)))
                      (let ((length (dex-and-int
                                      (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                        "Ljava/nio/ByteBuffer;" "getShort" "(I)S" (dex-add-int r 8)) 65535)))
                        (let ((offset (dex-and-int
                                        (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                          "Ljava/nio/ByteBuffer;" "getShort" "(I)S" (dex-add-int r 10)) 65535)))
                          (when (dex-if-ne id 6) (return-from continue))
                          (let ((raw (dex-new-array "[B" length)))
                            (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                              "Ljava/nio/ByteBuffer;" "get" "(I[B)Ljava/nio/ByteBuffer;"
                              (dex-add-int strings offset) raw)
                            (let ((s (java-new "Ljava/lang/String;" "([BLjava/nio/charset/Charset;)V" raw
                                       (if (dex-if-eq platform 1)
                                         (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "ISO_8859_1"
                                           "Ljava/nio/charset/Charset;")
                                         (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_16BE"
                                           "Ljava/nio/charset/Charset;")))))
                              (let ((clean (dex-invoke-virtual s "Ljava/lang/String;" "replaceAll"
                                             "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                             (dex-const-string "[^A-Za-z0-9-]") (dex-const-string ""))))
                                (when (not (dex-if-nez (dex-invoke-virtual clean "Ljava/lang/String;"
                                                         "isEmpty" "()Z")))
                                  (java-return clean)))))))))))))))
      (java-return (dex-const-string "Font"))))
  (:method "glyphStart" "(I)I" (glyph) (:private)
    (let ((loca (dex-aget
                  (dex-check-cast "[I" (dex-invoke-interface (java-field "tables" "Ljava/util/Map;")
                                         "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                         (dex-const-string "loca"))) 0)))
      (java-return (if (dex-if-nez (java-field "longOffsets" "Z"))
                     (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                       "getInt" "(I)I" (dex-add-int loca (dex-mul-int 4 glyph)))
                     (dex-mul-int 2 (dex-and-int
                                      (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                        "Ljava/nio/ByteBuffer;" "getShort" "(I)S"
                                        (dex-add-int loca (dex-mul-int 2 glyph))) 65535))))))
  (:method "subset" "(Ljava/util/BitSet;)[B" (used) ()
    (let ((keep (dex-check-cast "Ljava/util/BitSet;"
                  (dex-invoke-virtual used "Ljava/util/BitSet;" "clone" "()Ljava/lang/Object;"))))
      (dex-invoke-virtual keep "Ljava/util/BitSet;" "set" "(I)V" 0)
      (let ((glyf (dex-aget
                    (dex-check-cast "[I" (dex-invoke-interface (java-field "tables" "Ljava/util/Map;")
                                           "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                           (dex-const-string "glyf"))) 0)))
        (let* ((grew 1))
          (java-loop ((dex-if-nez grew))
            (setq grew 0)
            (let* ((g (dex-invoke-virtual keep "Ljava/util/BitSet;" "nextSetBit" "(I)I" 0)))
              (java-loop ((and (dex-if-gez g) (dex-if-lt g (java-field "glyphCount" "I")))
                          (setq g (dex-invoke-virtual keep "Ljava/util/BitSet;" "nextSetBit" "(I)I"
                                    (dex-add-int g 1))))
                (let ((start (dex-invoke-direct this :self "glyphStart" "(I)I" g)))
                  (let ((end (dex-invoke-direct this :self "glyphStart" "(I)I" (dex-add-int g 1))))
                    (when (or
                            (dex-if-lt (dex-sub-int end start) 10)
                            (dex-if-gez (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                          "Ljava/nio/ByteBuffer;" "getShort" "(I)S" (dex-add-int glyf start))))
                      (return-from continue))
                    (let ((at (dex-add-int (dex-add-int glyf start) 10)))
                      (let* ((flags 32))
                        (java-loop ((dex-if-nez (dex-and-int flags 32)))
                          (setq flags (dex-and-int
                                        (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                          "Ljava/nio/ByteBuffer;" "getShort" "(I)S" at) 65535))
                          (let ((component (dex-and-int
                                             (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                               "Ljava/nio/ByteBuffer;" "getShort" "(I)S" (dex-add-int at 2))
                                             65535)))
                            (when (not (dex-if-nez (dex-invoke-virtual keep "Ljava/util/BitSet;" "get" "(I)Z"
                                                     component)))
                              (progn
                                (dex-invoke-virtual keep "Ljava/util/BitSet;" "set" "(I)V" component)
                                (setq grew 1)))
                            (setq at (dex-add-int at (dex-add-int 4 (if (dex-if-nez (dex-and-int flags 1))
                                                                      4
                                                                      2))))
                            (if (dex-if-nez (dex-and-int flags 8))
                              (setq at (dex-add-int at 2))
                              (if (dex-if-nez (dex-and-int flags 64))
                                (setq at (dex-add-int at 4))
                                (when (dex-if-nez (dex-and-int flags 128)) (setq at (dex-add-int at 8)))))))))))))))
        (let ((glyphs (java-new "Ljava/io/ByteArrayOutputStream;" "()V")))
          (let ((loca (dex-invoke-static "Ljava/nio/ByteBuffer;" "allocate" "(I)Ljava/nio/ByteBuffer;"
                        (dex-mul-int 4 (dex-add-int (java-field "glyphCount" "I") 1)))))
            (let* ((g-2 0))
              (java-loop ((dex-if-lt g-2 (java-field "glyphCount" "I")) (setq g-2 (dex-add-int g-2 1)))
                (dex-invoke-virtual loca "Ljava/nio/ByteBuffer;" "putInt" "(I)Ljava/nio/ByteBuffer;"
                  (dex-invoke-virtual glyphs "Ljava/io/ByteArrayOutputStream;" "size" "()I"))
                (when (not (dex-if-nez (dex-invoke-virtual keep "Ljava/util/BitSet;" "get" "(I)Z" g-2)))
                  (return-from continue))
                (let ((start-2 (dex-invoke-direct this :self "glyphStart" "(I)I" g-2)))
                  (let ((end-2 (dex-invoke-direct this :self "glyphStart" "(I)I" (dex-add-int g-2 1))))
                    (let ((data (dex-new-array "[B" (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                                      (dex-sub-int end-2 start-2)))))
                      (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                        "get" "(I[B)Ljava/nio/ByteBuffer;" (dex-add-int glyf start-2) data)
                      (dex-invoke-virtual glyphs "Ljava/io/ByteArrayOutputStream;" "write" "([BII)V" data 0
                        (dex-array-length data))
                      (java-loop ((dex-if-nez (dex-and-int
                                                (dex-invoke-virtual glyphs "Ljava/io/ByteArrayOutputStream;"
                                                  "size" "()I") 3)))
                        (dex-invoke-virtual glyphs "Ljava/io/ByteArrayOutputStream;" "write" "(I)V" 0)))))))
            (dex-invoke-virtual loca "Ljava/nio/ByteBuffer;" "putInt" "(I)Ljava/nio/ByteBuffer;"
              (dex-invoke-virtual glyphs "Ljava/io/ByteArrayOutputStream;" "size" "()I"))
            (let ((out (java-new "Ljava/util/TreeMap;" "()V")))
              (java-for-each (tag "[Ljava/lang/String;"
                               (java-array "[Ljava/lang/String;" (dex-const-string "head")
                                 (dex-const-string "hhea") (dex-const-string "hmtx") (dex-const-string "maxp")
                                 (dex-const-string "cvt ") (dex-const-string "fpgm") (dex-const-string "prep")))
                (let ((t% (dex-check-cast "[I" (dex-invoke-interface (java-field "tables" "Ljava/util/Map;")
                                                 "Ljava/util/Map;" "get"
                                                 "(Ljava/lang/Object;)Ljava/lang/Object;" tag))))
                  (when (dex-if-eqz t%) (return-from continue))
                  (let ((data-2 (dex-new-array "[B" (dex-aget t% 1))))
                    (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                      "get" "(I[B)Ljava/nio/ByteBuffer;" (dex-aget t% 0) data-2)
                    (dex-check-cast "[B" (dex-invoke-interface out "Ljava/util/Map;" "put"
                                           "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" tag
                                           data-2)))))
              (dex-invoke-virtual
                (dex-invoke-virtual
                  (dex-invoke-static "Ljava/nio/ByteBuffer;" "wrap" "([B)Ljava/nio/ByteBuffer;"
                    (dex-check-cast "[B" (dex-invoke-interface out "Ljava/util/Map;" "get"
                                           "(Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "head"))))
                  "Ljava/nio/ByteBuffer;" "putShort" "(IS)Ljava/nio/ByteBuffer;" 50 (dex-int-to-short 1))
                "Ljava/nio/ByteBuffer;" "putInt" "(II)Ljava/nio/ByteBuffer;" 8 0)
              (dex-check-cast "[B" (dex-invoke-interface out "Ljava/util/Map;" "put"
                                     "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                                     (dex-const-string "loca")
                                     (dex-invoke-virtual loca "Ljava/nio/ByteBuffer;" "array" "()[B")))
              (dex-check-cast "[B" (dex-invoke-interface out "Ljava/util/Map;" "put"
                                     "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                                     (dex-const-string "glyf")
                                     (dex-invoke-virtual glyphs "Ljava/io/ByteArrayOutputStream;"
                                       "toByteArray" "()[B")))
              (java-return (dex-invoke-static :self "sfnt" "(Ljava/util/Map;)[B" out))))))))
  (:method "sfnt" "(Ljava/util/Map;)[B" (tables) (:private :static)
    (let ((count (dex-invoke-interface tables "Ljava/util/Map;" "size" "()I")))
      (let ((log (dex-sub-int 31 (dex-invoke-static "Ljava/lang/Integer;" "numberOfLeadingZeros" "(I)I" count))))
        (let ((size (dex-add-int 12 (dex-mul-int 16 count))))
          (java-for-each (t% "Ljava/util/Collection;"
                           (dex-invoke-interface tables "Ljava/util/Map;" "values" "()Ljava/util/Collection;")
                           :as "[B")
            (setq size (dex-add-int size (dex-and-int (dex-add-int (dex-array-length t%) 3) (dex-not-int 3)))))
          (let ((f (dex-invoke-static "Ljava/nio/ByteBuffer;" "allocate" "(I)Ljava/nio/ByteBuffer;" size)))
            (dex-invoke-virtual
              (dex-invoke-virtual
                (dex-invoke-virtual
                  (dex-invoke-virtual
                    (dex-invoke-virtual f "Ljava/nio/ByteBuffer;" "putInt" "(I)Ljava/nio/ByteBuffer;" 65536)
                    "Ljava/nio/ByteBuffer;" "putShort" "(S)Ljava/nio/ByteBuffer;" (dex-int-to-short count))
                  "Ljava/nio/ByteBuffer;" "putShort" "(S)Ljava/nio/ByteBuffer;"
                  (dex-int-to-short (dex-shl-int 16 log))) "Ljava/nio/ByteBuffer;" "putShort"
                "(S)Ljava/nio/ByteBuffer;" (dex-int-to-short log)) "Ljava/nio/ByteBuffer;" "putShort"
              "(S)Ljava/nio/ByteBuffer;"
              (dex-int-to-short (dex-sub-int (dex-mul-int 16 count) (dex-shl-int 16 log))))
            (let ((offset (dex-add-int 12 (dex-mul-int 16 count))))
              (let ((at 12))
                (let ((head 0))
                  (java-for-each (e "Ljava/util/Set;"
                                   (dex-invoke-interface tables "Ljava/util/Map;" "entrySet"
                                     "()Ljava/util/Set;") :as "Ljava/util/Map$Entry;")
                    (let ((t%-2 (dex-check-cast "[B" (dex-invoke-interface e "Ljava/util/Map$Entry;"
                                                       "getValue" "()Ljava/lang/Object;"))))
                      (when (dex-if-nez (dex-invoke-virtual
                                          (dex-check-cast "Ljava/lang/String;"
                                            (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey"
                                              "()Ljava/lang/Object;")) "Ljava/lang/String;" "equals"
                                          "(Ljava/lang/Object;)Z" (dex-const-string "head")))
                        (setq head offset))
                      (dex-invoke-virtual f "Ljava/nio/ByteBuffer;" "put" "(I[B)Ljava/nio/ByteBuffer;" at
                        (dex-invoke-virtual
                          (dex-check-cast "Ljava/lang/String;"
                            (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;"))
                          "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
                          (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "ISO_8859_1"
                            "Ljava/nio/charset/Charset;")))
                      (dex-invoke-virtual
                        (dex-invoke-virtual
                          (dex-invoke-virtual f "Ljava/nio/ByteBuffer;" "putInt" "(II)Ljava/nio/ByteBuffer;"
                            (dex-add-int at 4) (dex-invoke-static :self "checksum" "([B)I" t%-2))
                          "Ljava/nio/ByteBuffer;" "putInt" "(II)Ljava/nio/ByteBuffer;" (dex-add-int at 8)
                          offset) "Ljava/nio/ByteBuffer;" "putInt" "(II)Ljava/nio/ByteBuffer;"
                        (dex-add-int at 12) (dex-array-length t%-2))
                      (dex-invoke-virtual f "Ljava/nio/ByteBuffer;" "put" "(I[B)Ljava/nio/ByteBuffer;" offset
                        t%-2)
                      (setq offset (dex-add-int offset (dex-and-int (dex-add-int (dex-array-length t%-2) 3)
                                                         (dex-not-int 3))))
                      (setq at (dex-add-int at 16))))
                  (let ((file (dex-invoke-virtual f "Ljava/nio/ByteBuffer;" "array" "()[B")))
                    (dex-invoke-virtual f "Ljava/nio/ByteBuffer;" "putInt" "(II)Ljava/nio/ByteBuffer;"
                      (dex-add-int head 8) (dex-sub-int -1313820742 (dex-invoke-static :self "checksum"
                                                                      "([B)I" file)))
                    (java-return file))))))))))
  (:method "checksum" "([B)I" (data) (:private :static)
    (let ((sum 0))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-array-length data)) (setq i (dex-add-int i 4)))
          (let ((word 0))
            (let* ((k 0))
              (java-loop ((dex-if-lt k 4) (setq k (dex-add-int k 1)))
                (setq word (dex-or-int (dex-shl-int word 8)
                             (if (dex-if-lt (dex-add-int i k) (dex-array-length data))
                               (dex-and-int (dex-aget-byte data (dex-add-int i k)) 255)
                               0)))))
            (setq sum (dex-add-int sum word)))))
      (java-return sum)))
  (:method "codePoints" "()Ljava/util/Map;" () (:private)
    (let ((of (java-new "Ljava/util/TreeMap;" "()V")))
      (let ((t% (dex-check-cast "[I" (dex-invoke-interface (java-field "tables" "Ljava/util/Map;")
                                       "Ljava/util/Map;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;"
                                       (dex-const-string "cmap")))))
        (when (dex-if-eqz t%) (java-return of))
        (let ((count (dex-and-int
                       (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                         "getShort" "(I)S" (dex-add-int (dex-aget t% 0) 2)) 65535)))
          (let ((best -1))
            (let ((best-format 0))
              (let* ((i 0))
                (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
                  (let ((r (dex-add-int (dex-add-int (dex-aget t% 0) 4) (dex-mul-int 8 i))))
                    (let ((platform (dex-and-int
                                      (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                        "Ljava/nio/ByteBuffer;" "getShort" "(I)S" r) 65535)))
                      (let ((encoding (dex-and-int
                                        (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                          "Ljava/nio/ByteBuffer;" "getShort" "(I)S" (dex-add-int r 2)) 65535)))
                        (let ((sub (dex-add-int (dex-aget t% 0)
                                     (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                       "Ljava/nio/ByteBuffer;" "getInt" "(I)I" (dex-add-int r 4)))))
                          (let ((format (dex-and-int
                                          (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                            "Ljava/nio/ByteBuffer;" "getShort" "(I)S" sub) 65535)))
                            (let ((unicode (b2i (or
                                                  (dex-if-eqz platform)
                                                  (and
                                                    (dex-if-eq platform 3)
                                                    (or (dex-if-eq encoding 1) (dex-if-eq encoding 10)))))))
                              (when (and
                                      (dex-if-nez unicode)
                                      (or
                                        (dex-if-eq format 12)
                                        (and (dex-if-eq format 4) (dex-if-ne best-format 12))))
                                (progn (setq best sub) (setq best-format format)))))))))))
              (when (dex-if-ltz best) (java-return of))
              (if (dex-if-eq best-format 12)
                (let ((groups (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                "Ljava/nio/ByteBuffer;" "getInt" "(I)I" (dex-add-int best 12))))
                  (let* ((i-2 0))
                    (java-loop ((dex-if-lt i-2 groups) (setq i-2 (dex-add-int i-2 1)))
                      (let ((g (dex-add-int (dex-add-int best 16) (dex-mul-int 12 i-2))))
                        (let ((first (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                       "Ljava/nio/ByteBuffer;" "getInt" "(I)I" g)))
                          (let ((last (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                        "Ljava/nio/ByteBuffer;" "getInt" "(I)I" (dex-add-int g 4))))
                            (let ((glyph (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                           "Ljava/nio/ByteBuffer;" "getInt" "(I)I" (dex-add-int g 8))))
                              (let* ((c first))
                                (java-loop ((and (dex-if-le c last) (dex-if-lt (dex-sub-int c first) 1114112))
                                            (setq c (dex-add-int c 1)))
                                  (dex-check-cast "Ljava/lang/Integer;"
                                    (dex-invoke-interface of "Ljava/util/Map;" "putIfAbsent"
                                      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                                      (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                        "(I)Ljava/lang/Integer;" (dex-sub-int (dex-add-int glyph c) first))
                                      (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                        "(I)Ljava/lang/Integer;" c))))))))))))
                (let ((segments (dex-div-int
                                  (dex-and-int
                                    (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                      "Ljava/nio/ByteBuffer;" "getShort" "(I)S" (dex-add-int best 6)) 65535) 2)))
                  (let ((ends (dex-add-int best 14)))
                    (let ((starts (dex-add-int (dex-add-int ends (dex-mul-int 2 segments)) 2)))
                      (let ((deltas (dex-add-int starts (dex-mul-int 2 segments))))
                        (let ((offsets (dex-add-int deltas (dex-mul-int 2 segments))))
                          (let* ((i-3 0))
                            (java-loop ((dex-if-lt i-3 segments) (setq i-3 (dex-add-int i-3 1)))
                              (let ((end (dex-and-int
                                           (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                             "Ljava/nio/ByteBuffer;" "getShort" "(I)S"
                                             (dex-add-int ends (dex-mul-int 2 i-3))) 65535)))
                                (let ((start (dex-and-int
                                               (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                                 "Ljava/nio/ByteBuffer;" "getShort" "(I)S"
                                                 (dex-add-int starts (dex-mul-int 2 i-3))) 65535)))
                                  (let ((delta (dex-invoke-virtual (java-field "font" "Ljava/nio/ByteBuffer;")
                                                 "Ljava/nio/ByteBuffer;" "getShort" "(I)S"
                                                 (dex-add-int deltas (dex-mul-int 2 i-3)))))
                                    (let ((offset (dex-and-int
                                                    (dex-invoke-virtual
                                                      (java-field "font" "Ljava/nio/ByteBuffer;")
                                                      "Ljava/nio/ByteBuffer;" "getShort" "(I)S"
                                                      (dex-add-int offsets (dex-mul-int 2 i-3))) 65535)))
                                      (let* ((c-2 start))
                                        (java-loop ((and (dex-if-le c-2 end) (dex-if-ne c-2 65535))
                                                    (setq c-2 (dex-add-int c-2 1)))
                                          (let ((glyph-2 0))
                                            (if (dex-if-eqz offset)
                                              (setq glyph-2 (dex-and-int (dex-add-int c-2 delta) 65535))
                                              (progn
                                                (setq glyph-2 (dex-and-int
                                                                (dex-invoke-virtual
                                                                  (java-field "font" "Ljava/nio/ByteBuffer;")
                                                                  "Ljava/nio/ByteBuffer;" "getShort" "(I)S"
                                                                  (dex-add-int
                                                                    (dex-add-int
                                                                      (dex-add-int offsets (dex-mul-int 2 i-3))
                                                                      offset) (dex-mul-int 2 (dex-sub-int c-2
                                                                                               start)))) 65535))
                                                (when (dex-if-nez glyph-2)
                                                  (setq glyph-2 (dex-and-int (dex-add-int glyph-2 delta) 65535)))))
                                            (when (dex-if-nez glyph-2)
                                              (dex-check-cast "Ljava/lang/Integer;"
                                                (dex-invoke-interface of "Ljava/util/Map;" "putIfAbsent"
                                                  "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                                                  (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                                    "(I)Ljava/lang/Integer;" glyph-2)
                                                  (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                                    "(I)Ljava/lang/Integer;" c-2)))))))))))))))))))
              (java-return of)))))))
  (:method "toUnicode" "(Ljava/util/BitSet;)Ljava/lang/String;" (used) ()
    (let ((of (dex-invoke-direct this :self "codePoints" "()Ljava/util/Map;")))
      (let ((s (java-new "Ljava/lang/StringBuilder;" "(Ljava/lang/String;)V"
                 (dex-const-string (dex-utf16 47 67 73 68 73 110 105 116 32 47 80 114 111 99 83 101 116 32 102
                                     105 110 100 114 101 115 111 117 114 99 101 32 98 101 103 105 110 10 49 50
                                     32 100 105 99 116 32 98 101 103 105 110 10 98 101 103 105 110 99 109 97
                                     112 10 47 67 73 68 83 121 115 116 101 109 73 110 102 111 32 60 60 32 47
                                     82 101 103 105 115 116 114 121 32 40 65 100 111 98 101 41 32 47 79 114
                                     100 101 114 105 110 103 32 40 85 67 83 41 32 47 83 117 112 112 108 101
                                     109 101 110 116 32 48 32 62 62 32 100 101 102 10 47 67 77 97 112 78 97
                                     109 101 32 47 65 100 111 98 101 45 73 100 101 110 116 105 116 121 45 85
                                     67 83 32 100 101 102 10 47 67 77 97 112 84 121 112 101 32 50 32 100 101
                                     102 10 49 32 98 101 103 105 110 99 111 100 101 115 112 97 99 101 114 97
                                     110 103 101 10 60 48 48 48 48 62 32 60 102 102 102 102 62 10 101 110 100
                                     99 111 100 101 115 112 97 99 101 114 97 110 103 101 10)))))
        (let ((chars (java-new "Ljava/lang/StringBuilder;" "()V")))
          (let ((n 0))
            (let* ((g (dex-invoke-virtual used "Ljava/util/BitSet;" "nextSetBit" "(I)I" 0)))
              (java-loop ((dex-if-gez g)
                          (setq g (dex-invoke-virtual used "Ljava/util/BitSet;" "nextSetBit" "(I)I"
                                    (dex-add-int g 1))))
                (let ((c (dex-check-cast "Ljava/lang/Integer;"
                           (dex-invoke-interface of "Ljava/util/Map;" "get"
                             "(Ljava/lang/Object;)Ljava/lang/Object;"
                             (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" g)))))
                  (when (dex-if-eqz c) (return-from continue))
                  (let ((hex (java-new "Ljava/lang/StringBuilder;" "()V")))
                    (java-for-each (u "[C" (dex-invoke-static "Ljava/lang/Character;" "toChars" "(I)[C"
                                             (dex-invoke-virtual c "Ljava/lang/Integer;" "intValue" "()I")))
                      (dex-invoke-virtual hex "Ljava/lang/StringBuilder;" "append"
                        "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                        (dex-invoke-static "Ljava/lang/String;" "format"
                          "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                          (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")
                          (dex-const-string "%04x")
                          (java-array "[Ljava/lang/Object;"
                            (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" u)))))
                    (dex-invoke-virtual chars "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                      (dex-invoke-static "Ljava/lang/String;" "format"
                        "(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;"
                        (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;")
                        (dex-const-string (dex-utf16 60 37 48 52 120 62 32 60 37 115 62 10))
                        (java-array "[Ljava/lang/Object;"
                          (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" g) hex)))
                    (when (dex-if-eq (setq n (dex-add-int n 1)) 100)
                      (progn
                        (dex-invoke-virtual
                          (dex-invoke-virtual
                            (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                              (dex-const-string (dex-utf16 49 48 48 32 98 101 103 105 110 98 102 99 104 97 114
                                                  10))) "Ljava/lang/StringBuilder;" "append"
                            "(Ljava/lang/CharSequence;)Ljava/lang/StringBuilder;" chars)
                          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                          (dex-const-string (dex-utf16 101 110 100 98 102 99 104 97 114 10)))
                        (dex-invoke-virtual chars "Ljava/lang/StringBuilder;" "setLength" "(I)V" 0)
                        (setq n 0)))))))
            (when (dex-if-gtz n)
              (dex-invoke-virtual
                (dex-invoke-virtual
                  (dex-invoke-virtual
                    (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append" "(I)Ljava/lang/StringBuilder;"
                      n) "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                    (dex-const-string (dex-utf16 32 98 101 103 105 110 98 102 99 104 97 114 10)))
                  "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/CharSequence;)Ljava/lang/StringBuilder;"
                  chars) "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                (dex-const-string (dex-utf16 101 110 100 98 102 99 104 97 114 10))))
            (java-return (dex-invoke-virtual
                           (dex-invoke-virtual s "Ljava/lang/StringBuilder;" "append"
                             "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                             (dex-const-string (dex-utf16 101 110 100 99 109 97 112 10 67 77 97 112 78 97 109
                                                 101 32 99 117 114 114 101 110 116 100 105 99 116 32 47 67 77
                                                 97 112 32 100 101 102 105 110 101 114 101 115 111 117 114 99
                                                 101 32 112 111 112 10 101 110 100 10 101 110 100 10)))
                           "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))))))
(java-class "Lsnx/android/media/Audio;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/media/Audio.java")
  (:field "PAUSE" "I" (:public :static :final) 0)
  (:field "RESUME" "I" (:public :static :final) 1)
  (:field "STOP" "I" (:public :static :final) 2)
  (:field "VOLUME" "I" (:public :static :final) 3)
  (:field "LOOPS" "I" (:public :static :final) 4)
  (:field "RATE" "I" (:public :static :final) 5)
  (:field "SEEK" "I" (:public :static :final) 6)
  (:field "watched" "Ljava/util/Map;" (:private :static :final))
  (:field "watcher" "Ljava/lang/Thread;" (:private :static))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:todo "nativeLoad" "([B)J" (data) (:public :static :native))
  (:todo "nativeUnload" "(J)V" (sound) (:public :static :native))
  (:todo "nativePlay" "(JFFIF)I" (sound left right loops rate) (:public :static :native))
  (:todo "nativeOpen" "([B[J)I" (data duration) (:public :static :native))
  (:todo "nativeSet" "(IIDD)V" (voice what x y) (:public :static :native))
  (:todo "nativePosition" "(I[Z)J" (voice completed) (:public :static :native))
  (:method "set" "(IIDD)V" (voice what x y) (:public :static)
    (when (dex-if-nez voice) (dex-invoke-static :self "nativeSet" "(IIDD)V" voice what x y)))
  (:method "set" "(II)V" (voice what) (:public :static)
    (dex-invoke-static :self "set" "(IIDD)V" voice what (dex-int-to-double 0) (dex-int-to-double 0)))
  (:method "volume" "(F)F" (v) (:public :static)
    (java-return (if (dex-if-ltz (dex-cmpg-float v (dex-int-to-float 0)))
                   (dex-int-to-float 0)
                   (if (dex-if-gtz (dex-cmpl-float v (dex-int-to-float 1))) (dex-int-to-float 1) v))))
  (:method "read" "(Ljava/io/InputStream;)[B" (in) (:public :static)
    (dex-try-with ((s in)) (java-return (dex-invoke-virtual s "Ljava/io/InputStream;" "readAllBytes" "()[B"))))
  (:method "read" "(Ljava/lang/String;)[B" (path) (:public :static)
    (java-return (dex-invoke-static "Ljava/nio/file/Files;" "readAllBytes" "(Ljava/nio/file/Path;)[B"
                   (dex-invoke-static "Ljava/nio/file/Path;" "of"
                     "(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;" path
                     (java-array "[Ljava/lang/String;")))))
  (:method "read" "(Landroid/content/Context;I)[B" (context res-id) (:public :static)
    (java-return (dex-invoke-static :self "read" "(Ljava/io/InputStream;)[B"
                   (dex-invoke-virtual
                     (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
                       "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;"
                     "openRawResource" "(I)Ljava/io/InputStream;" res-id))))
  (:method "read" "(Ljava/io/FileDescriptor;JJ)[B" (fd offset length) (:public :static)
    (let ((channel (dex-invoke-virtual (java-new "Ljava/io/FileInputStream;" "(Ljava/io/FileDescriptor;)V" fd)
                     "Ljava/io/FileInputStream;" "getChannel" "()Ljava/nio/channels/FileChannel;")))
      (let ((end (dex-invoke-virtual channel "Ljava/nio/channels/FileChannel;" "size" "()J")))
        (let ((n (if (or
                       (or
                         (dex-if-ltz (dex-cmp-long length (dex-int-to-long 0)))
                         (dex-if-gtz (dex-cmp-long (dex-add-long offset length) end)))
                       (dex-if-ltz (dex-cmp-long (dex-add-long offset length) (dex-int-to-long 0))))
                   (dex-sub-long end offset)
                   length)))
          (when (or
                  (dex-if-ltz (dex-cmp-long n (dex-int-to-long 0)))
                  (dex-if-gtz (dex-cmp-long n (dex-int-to-long (dex-sub-int
                                                                 (dex-sget "Ljava/lang/Integer;" "MAX_VALUE"
                                                                   "I") 8)))))
            (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                         (dex-const-string "bad source range"))))
          (let ((b (dex-invoke-static "Ljava/nio/ByteBuffer;" "allocate" "(I)Ljava/nio/ByteBuffer;"
                     (dex-long-to-int n))))
            (java-loop ((and
                          (dex-if-nez (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "hasRemaining" "()Z"))
                          (dex-if-gtz (dex-invoke-virtual channel "Ljava/nio/channels/FileChannel;" "read"
                                        "(Ljava/nio/ByteBuffer;J)I" b
                                        (dex-add-long offset (dex-int-to-long (dex-invoke-virtual b
                                                                                "Ljava/nio/ByteBuffer;"
                                                                                "position" "()I"))))))))
            (java-return (dex-invoke-virtual b "Ljava/nio/ByteBuffer;" "array" "()[B")))))))
  (:method "read" "(Landroid/content/Context;Landroid/net/Uri;)[B" (context uri) (:public :static)
    (let ((scheme (dex-invoke-virtual uri "Landroid/net/Uri;" "getScheme" "()Ljava/lang/String;")))
      (when (or
              (dex-if-eqz scheme)
              (dex-if-nez (dex-invoke-virtual (dex-const-string "file") "Ljava/lang/String;" "equals"
                            "(Ljava/lang/Object;)Z" scheme)))
        (java-return (dex-invoke-static :self "read" "(Ljava/lang/String;)[B"
                       (dex-invoke-virtual uri "Landroid/net/Uri;" "getPath" "()Ljava/lang/String;"))))
      (when (dex-if-nez (dex-invoke-virtual (dex-const-string "android.resource") "Ljava/lang/String;"
                          "equals" "(Ljava/lang/Object;)Z" scheme))
        (let ((parts (dex-invoke-virtual uri "Landroid/net/Uri;" "getPathSegments" "()Ljava/util/List;")))
          (let ((pkg (dex-invoke-virtual uri "Landroid/net/Uri;" "getAuthority" "()Ljava/lang/String;")))
            (let ((id 0))
              (if (dex-if-eq (dex-invoke-interface parts "Ljava/util/List;" "size" "()I") 1)
                (dex-try
                  (setq id (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                             (dex-check-cast "Ljava/lang/String;"
                               (dex-invoke-interface parts "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0))))
                  (:catch ("Ljava/lang/NumberFormatException;") e (setq id 0)))
                (when (dex-if-eq (dex-invoke-interface parts "Ljava/util/List;" "size" "()I") 2)
                  (setq id (dex-invoke-virtual
                             (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
                               "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;"
                             "getIdentifier" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I"
                             (dex-check-cast "Ljava/lang/String;"
                               (dex-invoke-interface parts "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 1))
                             (dex-check-cast "Ljava/lang/String;"
                               (dex-invoke-interface parts "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0))
                             pkg))))
              (when (dex-if-eqz id)
                (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                             (java-string "no resource for " ("Ljava/lang/Object;" uri)))))
              (java-return (dex-invoke-static :self "read" "(Landroid/content/Context;I)[B" context id))))))
      (java-return (dex-invoke-static :self "read" "(Ljava/io/InputStream;)[B"
                     (dex-invoke-virtual
                       (dex-invoke-virtual context "Landroid/content/Context;" "getContentResolver"
                         "()Landroid/content/ContentResolver;") "Landroid/content/ContentResolver;"
                       "openInputStream" "(Landroid/net/Uri;)Ljava/io/InputStream;" uri)))))
  (:method "watch" "(ILjava/lang/Runnable;)V" (voice on-end) (:public :static :synchronized)
    (when (dex-if-eqz voice) (java-return))
    (dex-check-cast "Ljava/lang/Runnable;"
      (dex-invoke-interface (dex-sget-object :self "watched" "Ljava/util/Map;") "Ljava/util/Map;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" voice) on-end))
    (when (dex-if-eqz (dex-sget-object :self "watcher" "Ljava/lang/Thread;"))
      (progn
        (dex-sput-object :self "watcher" "Ljava/lang/Thread;"
          (java-new "Ljava/lang/Thread;" "(Ljava/lang/Runnable;Ljava/lang/String;)V"
            (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-static :self "watchLoop" "()V"))
            (dex-const-string "snx-audio")))
        (dex-invoke-virtual (dex-sget-object :self "watcher" "Ljava/lang/Thread;") "Ljava/lang/Thread;"
          "setDaemon" "(Z)V" 1)
        (dex-invoke-virtual (dex-sget-object :self "watcher" "Ljava/lang/Thread;") "Ljava/lang/Thread;"
          "start" "()V"))))
  (:method "unwatch" "(I)V" (voice) (:public :static :synchronized)
    (dex-check-cast "Ljava/lang/Runnable;"
      (dex-invoke-interface (dex-sget-object :self "watched" "Ljava/util/Map;") "Ljava/util/Map;" "remove"
        "(Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" voice))))
  (:method "watchLoop" "()V" () (:private :static)
    (let ((completed (dex-new-array "[Z" 1)))
      (java-loop (t)
        (let ((now 0))
          (let ((%monitor-3 (dex-const-class :self)))
            (dex-monitor-enter %monitor-3)
            (unwind-protect
              (setq now (java-new "Ljava/util/HashMap;" "(Ljava/util/Map;)V"
                          (dex-sget-object :self "watched" "Ljava/util/Map;")))
              (dex-monitor-exit %monitor-3)))
          (java-for-each (e "Ljava/util/Set;"
                           (dex-invoke-interface now "Ljava/util/Map;" "entrySet" "()Ljava/util/Set;")
                           :as "Ljava/util/Map$Entry;")
            (let* ((%array-6 completed) (%index-7 0)) (dex-aput-boolean %array-6 %index-7 0))
            (let ((position (dex-invoke-static :self "nativePosition" "(I[Z)J"
                              (dex-invoke-virtual
                                (dex-check-cast "Ljava/lang/Integer;"
                                  (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey"
                                    "()Ljava/lang/Object;")) "Ljava/lang/Integer;" "intValue" "()I") completed)))
              (when (dex-if-nez (dex-aget-boolean completed 0))
                (dex-invoke-interface
                  (dex-check-cast "Ljava/lang/Runnable;"
                    (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue" "()Ljava/lang/Object;"))
                  "Ljava/lang/Runnable;" "run" "()V"))
              (when (dex-if-ltz (dex-cmp-long position (dex-int-to-long 0)))
                (dex-invoke-static :self "unwatch" "(I)V"
                  (dex-invoke-virtual
                    (dex-check-cast "Ljava/lang/Integer;"
                      (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey" "()Ljava/lang/Object;"))
                    "Ljava/lang/Integer;" "intValue" "()I")))))
          (dex-try
            (dex-invoke-static "Ljava/lang/Thread;" "sleep" "(J)V" (dex-int-to-long 20))
            (:catch ("Ljava/lang/InterruptedException;") e-2 (java-return)))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "watched" "Ljava/util/Map;" (java-new "Ljava/util/HashMap;" "()V"))))
(java-class "Lsnx/android/nativebridge/NativeBridge;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/nativebridge/NativeBridge.java")
  (:field "loaded" "Ljava/util/HashSet;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "load" "(Ljava/lang/String;)V" (path) (:public :static :synchronized)
    (when (dex-if-nez (dex-invoke-virtual (dex-sget-object :self "loaded" "Ljava/util/HashSet;")
                        "Ljava/util/HashSet;" "contains" "(Ljava/lang/Object;)Z" path))
      (java-return))
    (let ((error (dex-invoke-static :self "nativeLoad" "(Ljava/lang/String;)Ljava/lang/String;" path)))
      (when (dex-if-nez error)
        (dex-throw (java-new "Ljava/lang/UnsatisfiedLinkError;" "(Ljava/lang/String;)V" error)))
      (dex-invoke-virtual (dex-sget-object :self "loaded" "Ljava/util/HashSet;") "Ljava/util/HashSet;" "add"
        "(Ljava/lang/Object;)Z" path)))
  (:todo "isSystemLibrary" "(Ljava/lang/String;)Z" (name) (:public :static :native))
  (:method "nativeLoad" "(Ljava/lang/String;)Ljava/lang/String;" (path) (:private :static)
    (java-return (dex-invoke-static :self "nativeLoad"
                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" path
                   (dex-invoke-static "Lsnx/android/Apk;" "libraryDir" "()Ljava/lang/String;"))))
  (:todo "nativeLoad" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (path library-dir)
    (:private :static :native))
  (:todo "invokeJ" "(Ljava/lang/String;Ljava/lang/Object;[J[Ljava/lang/Object;)J" (key self prims refs)
    (:public :static :native))
  (:todo "invokeL" "(Ljava/lang/String;Ljava/lang/Object;[J[Ljava/lang/Object;)Ljava/lang/Object;"
    (key self prims refs) (:public :static :native))
  (:todo "invokeV" "(Ljava/lang/String;Ljava/lang/Object;[J[Ljava/lang/Object;)V" (key self prims refs)
    (:public :static :native))
  (:todo "allocateGuest" "(I[J)Ljava/nio/ByteBuffer;" (capacity address) (:public :static :native))
  (:todo "freeGuest" "(J)V" (address) (:public :static :native))
  (:todo "activityCreate" "(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J"
    (activity function internal-path external-path sdk) (:public :static :native))
  (:todo "activityCall" "(JIJ)V" (activity callback argument) (:public :static :native))
  (:todo "inputQueueNew" "()J" () (:public :static :native))
  (:todo "inputQueueMotion" "(JIIIIIIIJJFF[I[I[F)V"
    (queue device source action flags meta buttons edges down-nanos event-nanos x-precision y-precision ids
      tools axes) (:public :static :native))
  (:todo "inputQueueKey" "(JIIIIIIIIJJ)V"
    (queue device source action flags key-code scan-code meta repeat down-nanos event-nanos)
    (:public :static :native))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "loaded" "Ljava/util/HashSet;" (java-new "Ljava/util/HashSet;" "()V"))))
(java-class "Lsnx/android/net/OfflineResolver;"
  (:super "Ljava/net/spi/InetAddressResolverProvider;" :access (:public :final)
    :source "snx/android/net/OfflineResolver.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/net/spi/InetAddressResolverProvider;" "<init>" "()V"))
  (:method "get"
      "(Ljava/net/spi/InetAddressResolverProvider$Configuration;)Ljava/net/spi/InetAddressResolver;"
      (configuration) (:public)
    (let ((builtin (dex-invoke-interface configuration
                     "Ljava/net/spi/InetAddressResolverProvider$Configuration;" "builtinResolver"
                     "()Ljava/net/spi/InetAddressResolver;")))
      (let ((online (dex-invoke-static "Lsnx/android/Network;" "online" "()Z")))
        (java-return (java-new "Lsnx/android/net/OfflineResolver$1;"
                       "(Lsnx/android/net/OfflineResolver;ZLjava/net/spi/InetAddressResolver;)V" this online
                       builtin)))))
  (:method "name" "()Ljava/lang/String;" () (:public) (java-return (dex-const-string "scarletnx-offline")))
  (:method "hosts"
      "(Ljava/lang/String;Ljava/net/spi/InetAddressResolver$LookupPolicy;)Ljava/util/stream/Stream;"
      (host policy) (:static)
    (let ((v4 (dex-invoke-virtual host "Ljava/lang/String;" "equalsIgnoreCase" "(Ljava/lang/String;)Z"
                (dex-const-string "localhost"))))
      (when (and
              (not (dex-if-nez v4))
              (not (dex-if-nez (dex-invoke-virtual host "Ljava/lang/String;" "equalsIgnoreCase"
                                 "(Ljava/lang/String;)Z" (dex-const-string "ip6-localhost")))))
        (java-return 0))
      (let ((family (if (dex-if-nez v4)
                      (dex-sget "Ljava/net/spi/InetAddressResolver$LookupPolicy;" "IPV4" "I")
                      (dex-sget "Ljava/net/spi/InetAddressResolver$LookupPolicy;" "IPV6" "I"))))
        (when (dex-if-eqz (dex-and-int
                            (dex-invoke-virtual policy "Ljava/net/spi/InetAddressResolver$LookupPolicy;"
                              "characteristics" "()I") family))
          (dex-throw (java-new "Ljava/net/UnknownHostException;" "(Ljava/lang/String;)V"
                       (java-string ("Ljava/lang/String;" host)
                         ": Android's /etc/hosts gives it no address of the family asked"))))
        (let ((address (if (dex-if-nez v4)
                         (java-array "[B" 127 0 0 1)
                         (java-array "[B" 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 1))))
          (java-return (dex-invoke-static "Ljava/util/stream/Stream;" "of"
                         "(Ljava/lang/Object;)Ljava/util/stream/Stream;"
                         (dex-invoke-static "Ljava/net/InetAddress;" "getByAddress"
                           "(Ljava/lang/String;[B)Ljava/net/InetAddress;" host address))))))))
(java-class "Lsnx/android/net/OfflineResolver$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/net/spi/InetAddressResolver;")
    :source "snx/android/net/OfflineResolver.java")
  (:field "this$0" "Lsnx/android/net/OfflineResolver;" (:final :synthetic))
  (:field "val$online" "Z" (:final :synthetic))
  (:field "val$builtin" "Ljava/net/spi/InetAddressResolver;" (:final :synthetic))
  (:method "<init>" "(Lsnx/android/net/OfflineResolver;ZLjava/net/spi/InetAddressResolver;)V"
      (%outer online builtin) (:constructor)
    (java-set-field "this$0" "Lsnx/android/net/OfflineResolver;" %outer)
    (java-set-field "val$online" "Z" online)
    (java-set-field "val$builtin" "Ljava/net/spi/InetAddressResolver;" builtin)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "lookupByName"
      "(Ljava/lang/String;Ljava/net/spi/InetAddressResolver$LookupPolicy;)Ljava/util/stream/Stream;"
      (host policy) (:public)
    (let ((device (dex-invoke-static "Lsnx/android/net/OfflineResolver;" "hosts"
                    "(Ljava/lang/String;Ljava/net/spi/InetAddressResolver$LookupPolicy;)Ljava/util/stream/Stream;"
                    host policy)))
      (when (dex-if-nez device) (java-return device))
      (when (dex-if-nez (java-field "val$online" "Z"))
        (java-return (dex-invoke-interface (java-field "val$builtin" "Ljava/net/spi/InetAddressResolver;")
                       "Ljava/net/spi/InetAddressResolver;" "lookupByName"
                       "(Ljava/lang/String;Ljava/net/spi/InetAddressResolver$LookupPolicy;)Ljava/util/stream/Stream;"
                       host policy)))
      (when (dex-if-nez (dex-invoke-static "Lsnx/android/Network;" "local" "(Ljava/lang/String;)Z" host))
        (java-return (dex-invoke-interface (java-field "val$builtin" "Ljava/net/spi/InetAddressResolver;")
                       "Ljava/net/spi/InetAddressResolver;" "lookupByName"
                       "(Ljava/lang/String;Ljava/net/spi/InetAddressResolver$LookupPolicy;)Ljava/util/stream/Stream;"
                       host policy)))
      (dex-throw (java-new "Ljava/net/UnknownHostException;" "(Ljava/lang/String;)V"
                   (java-string ("Ljava/lang/String;" host)
                     ": the network is off (ScarletNX's Network setting)")))))
  (:method "lookupByAddress" "([B)Ljava/lang/String;" (addr) (:public)
    (when (dex-if-nez (java-field "val$online" "Z"))
      (java-return (dex-invoke-interface (java-field "val$builtin" "Ljava/net/spi/InetAddressResolver;")
                     "Ljava/net/spi/InetAddressResolver;" "lookupByAddress" "([B)Ljava/lang/String;" addr)))
    (dex-throw (java-new "Ljava/net/UnknownHostException;" "(Ljava/lang/String;)V"
                 (dex-const-string "the network is off (ScarletNX's Network setting)")))))
(java-class "Lsnx/android/opengl/Egl10;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljavax/microedition/khronos/egl/EGL11;") :access (:public :final)
    :source "snx/android/opengl/Egl10.java")
  (:field "objects" "Ljava/util/HashMap;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "object" "(JLjava/util/function/LongFunction;)Ljava/lang/Object;" (h make)
      (:private :static :synchronized)
    (when (dex-if-eqz (dex-cmp-long h (dex-int-to-long 0))) (java-return 0))
    (java-return (dex-invoke-virtual (dex-sget-object :self "objects" "Ljava/util/HashMap;")
                   "Ljava/util/HashMap;" "computeIfAbsent"
                   "(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;"
                   (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" h)
                   (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                     "(Ljava/lang/Object;)Ljava/lang/Object;"
                     (:invoke-static :self "lambda$object$0"
                       "(Ljava/util/function/LongFunction;Ljava/lang/Long;)Ljava/lang/Object;") make))))
  (:method "forget" "(J)V" (h) (:private :static :synchronized)
    (dex-invoke-virtual (dex-sget-object :self "objects" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "remove"
      "(Ljava/lang/Object;)Ljava/lang/Object;"
      (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" h)))
  (:method "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" (d) (:private :static)
    :form
    (let ((x 0))
      (block method
        (java-return (if (java-instance x "Lsnx/android/opengl/Egl10$Display;" d)
                       (dex-iget-wide x "Lsnx/android/opengl/Egl10$Display;" "h" "J")
                       (dex-int-to-long 0))))))
  (:method "h" "(Ljavax/microedition/khronos/egl/EGLConfig;)J" (c) (:private :static)
    :form
    (let ((x 0))
      (block method
        (java-return (if (java-instance x "Lsnx/android/opengl/Egl10$Config;" c)
                       (dex-iget-wide x "Lsnx/android/opengl/Egl10$Config;" "h" "J")
                       (dex-int-to-long 0))))))
  (:method "h" "(Ljavax/microedition/khronos/egl/EGLSurface;)J" (s) (:private :static)
    :form
    (let ((x 0))
      (block method
        (java-return (if (java-instance x "Lsnx/android/opengl/Egl10$Surface;" s)
                       (dex-iget-wide x "Lsnx/android/opengl/Egl10$Surface;" "h" "J")
                       (dex-int-to-long 0))))))
  (:method "h" "(Ljavax/microedition/khronos/egl/EGLContext;)J" (c) (:private :static)
    :form
    (let ((x 0))
      (block method
        (java-return (if (java-instance x "Lsnx/android/opengl/Egl10$Context;" c)
                       (dex-iget-wide x "Lsnx/android/opengl/Egl10$Context;" "h" "J")
                       (dex-int-to-long 0))))))
  (:method "eglGetDisplay" "(Ljava/lang/Object;)Ljavax/microedition/khronos/egl/EGLDisplay;" (native_display)
      (:public)
    (java-return (dex-check-cast "Lsnx/android/opengl/Egl10$Display;"
                   (dex-invoke-static :self "object" "(JLjava/util/function/LongFunction;)Ljava/lang/Object;"
                     (dex-invoke-static :self "nativeDisplay" "()J")
                     (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                       (:new-instance "Lsnx/android/opengl/Egl10$Display;" "<init>" "(J)V"))))))
  (:method "eglInitialize" "(Ljavax/microedition/khronos/egl/EGLDisplay;[I)Z" (display major_minor) (:public)
    (java-return (dex-invoke-static :self "nativeInitialize" "(J[I)Z"
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display)
                   major_minor)))
  (:method "eglTerminate" "(Ljavax/microedition/khronos/egl/EGLDisplay;)Z" (display) (:public)
    (java-return (dex-invoke-static :self "nativeTerminate" "(J)Z"
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display))))
  (:method "eglQueryString" "(Ljavax/microedition/khronos/egl/EGLDisplay;I)Ljava/lang/String;" (display name)
      (:public)
    (java-return (dex-invoke-static :self "nativeQueryString" "(JI)Ljava/lang/String;"
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display) name)))
  (:method "eglGetError" "()I" () (:public) (java-return (dex-invoke-static :self "nativeError" "()I")))
  (:method "eglChooseConfig"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;[I[Ljavax/microedition/khronos/egl/EGLConfig;I[I)Z"
      (display attrib_list configs config_size num_config) (:public)
    (when (or
            (dex-if-eqz num_config)
            (and (dex-if-nez configs) (dex-if-lt (dex-array-length configs) config_size)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "()V")))
    (let ((found (dex-new-array "[J" (if (dex-if-nez configs) config_size 0))))
      (let ((n (dex-invoke-static :self "nativeChooseConfig" "(J[I[J)I"
                 (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display)
                 attrib_list (if (dex-if-nez configs) found 0))))
        (when (dex-if-ltz n) (java-return 0))
        (let* ((%array-1 num_config) (%index-2 0)) (dex-aput %array-1 %index-2 n))
        (let* ((i 0))
          (java-loop ((and
                        (dex-if-nez configs)
                        (dex-if-lt i (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" n config_size)))
                      (setq i (dex-add-int i 1)))
            (let* ((%array-5 configs) (%index-6 i))
              (dex-aput-object %array-5 %index-6
                (dex-check-cast "Lsnx/android/opengl/Egl10$Config;"
                  (dex-invoke-static :self "object" "(JLjava/util/function/LongFunction;)Ljava/lang/Object;"
                    (dex-aget-wide found i)
                    (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                      (:new-instance "Lsnx/android/opengl/Egl10$Config;" "<init>" "(J)V"))))))))
        (java-return 1))))
  (:method "eglGetConfigs"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;[Ljavax/microedition/khronos/egl/EGLConfig;I[I)Z"
      (display configs config_size num_config) (:public)
    (java-return (dex-invoke-virtual this :self "eglChooseConfig"
                   "(Ljavax/microedition/khronos/egl/EGLDisplay;[I[Ljavax/microedition/khronos/egl/EGLConfig;I[I)Z"
                   display
                   (java-array "[I" (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_NONE" "I"))
                   configs config_size num_config)))
  (:method "eglGetConfigAttrib"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;I[I)Z"
      (display config attribute value) (:public)
    (java-return (dex-invoke-static :self "nativeConfigAttrib" "(JJI[I)Z"
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display)
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLConfig;)J" config)
                   attribute value)))
  (:method "eglCreateContext"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;Ljavax/microedition/khronos/egl/EGLContext;[I)Ljavax/microedition/khronos/egl/EGLContext;"
      (display config share_context attrib_list) (:public)
    (java-return (dex-check-cast "Lsnx/android/opengl/Egl10$Context;"
                   (dex-invoke-static :self "object" "(JLjava/util/function/LongFunction;)Ljava/lang/Object;"
                     (dex-invoke-static :self "nativeCreateContext" "(JJJ[I)J"
                       (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display)
                       (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLConfig;)J" config)
                       (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLContext;)J"
                         share_context) attrib_list)
                     (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                       (:new-instance "Lsnx/android/opengl/Egl10$Context;" "<init>" "(J)V"))))))
  (:method "eglDestroyContext"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLContext;)Z"
      (display context) (:public)
    (let ((c (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLContext;)J" context)))
      (let ((ok (dex-invoke-static :self "nativeDestroyContext" "(JJ)Z"
                  (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display) c)))
        (when (dex-if-nez ok) (dex-invoke-static :self "forget" "(J)V" c))
        (java-return ok))))
  (:method "eglQueryContext"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLContext;I[I)Z"
      (display context attribute value) (:public)
    (java-return (dex-invoke-static :self "nativeQueryContext" "(JJI[I)Z"
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display)
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLContext;)J" context)
                   attribute value)))
  (:method "eglCreateWindowSurface"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;Ljava/lang/Object;[I)Ljavax/microedition/khronos/egl/EGLSurface;"
      (display config native_window attrib_list) (:public)
    :form
    (let ((holder 0) (surface 0) (view 0))
      (block method
        (let ((s 0))
          (if (java-instance holder "Landroid/view/SurfaceHolder;" native_window)
            (setq s (dex-invoke-interface holder "Landroid/view/SurfaceHolder;" "getSurface"
                      "()Landroid/view/Surface;"))
            (if (java-instance surface "Landroid/view/Surface;" native_window)
              (setq s surface)
              (when (java-instance view "Landroid/view/SurfaceView;" native_window)
                (setq s (dex-invoke-interface
                          (dex-invoke-virtual view "Landroid/view/SurfaceView;" "getHolder"
                            "()Landroid/view/SurfaceHolder;") "Landroid/view/SurfaceHolder;" "getSurface"
                          "()Landroid/view/Surface;")))))
          (when (or
                  (dex-if-eqz s)
                  (not (dex-if-nez (dex-invoke-virtual s "Landroid/view/Surface;" "isWindow" "()Z"))))
            (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                         (dex-const-string
                           "Make sure the SurfaceView or associated SurfaceHolder has a valid Surface"))))
          (java-return (dex-check-cast "Lsnx/android/opengl/Egl10$Surface;"
                         (dex-invoke-static :self "object"
                           "(JLjava/util/function/LongFunction;)Ljava/lang/Object;"
                           (dex-invoke-static :self "nativeCreateWindowSurface" "(JJII[I)J"
                             (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J"
                               display)
                             (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLConfig;)J"
                               config) (dex-invoke-virtual s "Landroid/view/Surface;" "width" "()I")
                             (dex-invoke-virtual s "Landroid/view/Surface;" "height" "()I") attrib_list)
                           (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply"
                             "(J)Ljava/lang/Object;"
                             (:new-instance "Lsnx/android/opengl/Egl10$Surface;" "<init>" "(J)V")))))))))
  (:method "eglCreatePbufferSurface"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;[I)Ljavax/microedition/khronos/egl/EGLSurface;"
      (display config attrib_list) (:public)
    (java-return (dex-check-cast "Lsnx/android/opengl/Egl10$Surface;"
                   (dex-invoke-static :self "object" "(JLjava/util/function/LongFunction;)Ljava/lang/Object;"
                     (dex-invoke-static :self "nativeCreatePbufferSurface" "(JJ[I)J"
                       (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display)
                       (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLConfig;)J" config)
                       attrib_list) (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply"
                                      "(J)Ljava/lang/Object;"
                                      (:new-instance "Lsnx/android/opengl/Egl10$Surface;" "<init>" "(J)V"))))))
  (:method "eglCreatePixmapSurface"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;Ljava/lang/Object;[I)Ljavax/microedition/khronos/egl/EGLSurface;"
      (display config native_pixmap attrib_list) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "eglCreatePixmapSurface"))))
  (:method "eglDestroySurface"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)Z"
      (display surface) (:public)
    (let ((s (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLSurface;)J" surface)))
      (let ((ok (dex-invoke-static :self "nativeDestroySurface" "(JJ)Z"
                  (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display) s)))
        (when (dex-if-nez ok) (dex-invoke-static :self "forget" "(J)V" s))
        (java-return ok))))
  (:method "eglQuerySurface"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;I[I)Z"
      (display surface attribute value) (:public)
    (java-return (dex-invoke-static :self "nativeQuerySurface" "(JJI[I)Z"
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display)
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLSurface;)J" surface)
                   attribute value)))
  (:method "eglMakeCurrent"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;Ljavax/microedition/khronos/egl/EGLSurface;Ljavax/microedition/khronos/egl/EGLContext;)Z"
      (display draw read context) (:public)
    (java-return (dex-invoke-static :self "nativeMakeCurrent" "(JJJJ)Z"
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display)
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLSurface;)J" draw)
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLSurface;)J" read)
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLContext;)J" context))))
  (:method "eglGetCurrentContext" "()Ljavax/microedition/khronos/egl/EGLContext;" () (:public)
    (java-return (dex-check-cast "Lsnx/android/opengl/Egl10$Context;"
                   (dex-invoke-static :self "object" "(JLjava/util/function/LongFunction;)Ljava/lang/Object;"
                     (dex-invoke-static :self "nativeCurrent" "(I)J" 0)
                     (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                       (:new-instance "Lsnx/android/opengl/Egl10$Context;" "<init>" "(J)V"))))))
  (:method "eglGetCurrentDisplay" "()Ljavax/microedition/khronos/egl/EGLDisplay;" () (:public)
    (java-return (dex-check-cast "Lsnx/android/opengl/Egl10$Display;"
                   (dex-invoke-static :self "object" "(JLjava/util/function/LongFunction;)Ljava/lang/Object;"
                     (dex-invoke-static :self "nativeCurrent" "(I)J" 1)
                     (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                       (:new-instance "Lsnx/android/opengl/Egl10$Display;" "<init>" "(J)V"))))))
  (:method "eglGetCurrentSurface" "(I)Ljavax/microedition/khronos/egl/EGLSurface;" (readdraw) (:public)
    (java-return (dex-check-cast "Lsnx/android/opengl/Egl10$Surface;"
                   (dex-invoke-static :self "object" "(JLjava/util/function/LongFunction;)Ljava/lang/Object;"
                     (dex-invoke-static :self "nativeCurrent" "(I)J"
                       (if (dex-if-eq readdraw (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_READ"
                                                 "I"))
                         3
                         2)) (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply"
                               "(J)Ljava/lang/Object;"
                               (:new-instance "Lsnx/android/opengl/Egl10$Surface;" "<init>" "(J)V"))))))
  (:method "eglSwapBuffers"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)Z"
      (display surface) (:public)
    (java-return (dex-invoke-static :self "nativeSwapBuffers" "(JJ)Z"
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLDisplay;)J" display)
                   (dex-invoke-static :self "h" "(Ljavax/microedition/khronos/egl/EGLSurface;)J" surface))))
  (:method "eglCopyBuffers"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;Ljava/lang/Object;)Z"
      (display surface native_pixmap) (:public)
    (java-return 0))
  (:method "eglWaitGL" "()Z" () (:public) (java-return 1))
  (:method "eglWaitNative" "(ILjava/lang/Object;)Z" (engine bind-target) (:public) (java-return 1))
  (:todo "nativeDisplay" "()J" () (:public :static :native))
  (:todo "nativeInitialize" "(J[I)Z" (display version) (:public :static :native))
  (:todo "nativeTerminate" "(J)Z" (display) (:public :static :native))
  (:todo "nativeQueryString" "(JI)Ljava/lang/String;" (display name) (:public :static :native))
  (:todo "nativeError" "()I" () (:public :static :native))
  (:todo "nativeChooseConfig" "(J[I[J)I" (display attributes out) (:public :static :native))
  (:todo "nativeConfigAttrib" "(JJI[I)Z" (display config attribute value) (:public :static :native))
  (:todo "nativeCreateContext" "(JJJ[I)J" (display config share attributes) (:public :static :native))
  (:todo "nativeDestroyContext" "(JJ)Z" (display context) (:public :static :native))
  (:todo "nativeQueryContext" "(JJI[I)Z" (display context attribute value) (:public :static :native))
  (:todo "nativeCreateWindowSurface" "(JJII[I)J" (display config width height attributes)
    (:public :static :native))
  (:todo "nativeCreatePbufferSurface" "(JJ[I)J" (display config attributes) (:public :static :native))
  (:todo "nativeDestroySurface" "(JJ)Z" (display surface) (:public :static :native))
  (:todo "nativeQuerySurface" "(JJI[I)Z" (display surface attribute value) (:public :static :native))
  (:todo "nativeMakeCurrent" "(JJJJ)Z" (display draw read context) (:public :static :native))
  (:todo "nativeCurrent" "(I)J" (which) (:public :static :native))
  (:todo "nativeSwapBuffers" "(JJ)Z" (display surface) (:public :static :native))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "objects" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "lambda$object$0" "(Ljava/util/function/LongFunction;Ljava/lang/Long;)Ljava/lang/Object;" (make k)
      (:private :static :synthetic)
    (java-return (dex-invoke-interface make "Ljava/util/function/LongFunction;" "apply"
                   "(J)Ljava/lang/Object;" (dex-invoke-virtual k "Ljava/lang/Long;" "longValue" "()J")))))
(java-class "Lsnx/android/opengl/Egl10$Display;"
  (:super "Ljavax/microedition/khronos/egl/EGLDisplay;" :access (:private :static :final)
    :source "snx/android/opengl/Egl10.java" :outer "Lsnx/android/opengl/Egl10;")
  (:field "h" "J" (:final))
  (:method "<init>" "(J)V" (h) (:constructor)
    (dex-invoke-direct this "Ljavax/microedition/khronos/egl/EGLDisplay;" "<init>" "()V")
    (java-set-field "h" "J" h)))
(java-class "Lsnx/android/opengl/Egl10$Config;"
  (:super "Ljavax/microedition/khronos/egl/EGLConfig;" :access (:private :static :final)
    :source "snx/android/opengl/Egl10.java" :outer "Lsnx/android/opengl/Egl10;")
  (:field "h" "J" (:final))
  (:method "<init>" "(J)V" (h) (:constructor)
    (dex-invoke-direct this "Ljavax/microedition/khronos/egl/EGLConfig;" "<init>" "()V")
    (java-set-field "h" "J" h)))
(java-class "Lsnx/android/opengl/Egl10$Surface;"
  (:super "Ljavax/microedition/khronos/egl/EGLSurface;" :access (:private :static :final)
    :source "snx/android/opengl/Egl10.java" :outer "Lsnx/android/opengl/Egl10;")
  (:field "h" "J" (:final))
  (:method "<init>" "(J)V" (h) (:constructor)
    (dex-invoke-direct this "Ljavax/microedition/khronos/egl/EGLSurface;" "<init>" "()V")
    (java-set-field "h" "J" h)))
(java-class "Lsnx/android/opengl/Egl10$Context;"
  (:super "Ljavax/microedition/khronos/egl/EGLContext;" :access (:private :static :final)
    :source "snx/android/opengl/Egl10.java" :outer "Lsnx/android/opengl/Egl10;")
  (:field "h" "J" (:final))
  (:method "<init>" "(J)V" (h) (:constructor)
    (dex-invoke-direct this "Ljavax/microedition/khronos/egl/EGLContext;" "<init>" "()V")
    (java-set-field "h" "J" h))
  (:method "getGL" "()Ljavax/microedition/khronos/opengles/GL;" () (:public)
    (java-return (dex-sget-object "Lsnx/android/opengl/Gl;" "INSTANCE" "Lsnx/android/opengl/Gl;"))))
(java-class "Lsnx/android/opengl/Gl;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljavax/microedition/khronos/opengles/GL11;") :access (:final)
    :source "snx/android/opengl/Gl.java")
  (:field "INSTANCE" "Lsnx/android/opengl/Gl;" (:static :final))
  (:field "NO_INTS" "[J" (:private :static :final))
  (:field "NO_FLOATS" "[F" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:todo "nativeCall" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/lang/Object;I)J"
    (name params ints floats pointer byte-offset) (:private :static :native))
  (:todo "nativeGetString" "(I)Ljava/lang/String;" (name) (:private :static :native))
  (:method "call" "(Ljava/lang/String;Ljava/lang/String;[J[F)J" (name params ints floats) (:private :static)
    (java-return (dex-invoke-static :self "nativeCall"
                   "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/lang/Object;I)J" name params ints floats 0
                   0)))
  (:method "ints" "(Ljava/lang/String;[J)J" (name ints) (:private :static :varargs)
    (java-return (dex-invoke-static :self "call" "(Ljava/lang/String;Ljava/lang/String;[J[F)J" name
                   (dex-invoke-virtual (dex-const-string "iiiiiiiii") "Ljava/lang/String;" "substring"
                     "(II)Ljava/lang/String;" 0 (dex-array-length ints)) ints
                   (dex-sget-object :self "NO_FLOATS" "[F"))))
  (:method "floats" "(Ljava/lang/String;[F)V" (name floats) (:private :static :varargs)
    (dex-invoke-static :self "call" "(Ljava/lang/String;Ljava/lang/String;[J[F)J" name
      (dex-invoke-virtual (dex-const-string "ffffff") "Ljava/lang/String;" "substring"
        "(II)Ljava/lang/String;" 0 (dex-array-length floats)) (dex-sget-object :self "NO_INTS" "[J") floats))
  (:method "shift" "(Ljava/nio/Buffer;)I" (b) (:private :static)
    (when (dex-if-nez (dex-instance-of b "Ljava/nio/ByteBuffer;")) (java-return 0))
    (when (or
            (dex-if-nez (dex-instance-of b "Ljava/nio/ShortBuffer;"))
            (dex-if-nez (dex-instance-of b "Ljava/nio/CharBuffer;")))
      (java-return 1))
    (when (or
            (dex-if-nez (dex-instance-of b "Ljava/nio/LongBuffer;"))
            (dex-if-nez (dex-instance-of b "Ljava/nio/DoubleBuffer;")))
      (java-return 3))
    (java-return 2))
  (:method "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J" (name params ints floats b)
      (:private :static)
    (when (dex-if-eqz b)
      (java-return (dex-invoke-static :self "nativeCall"
                     "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/lang/Object;I)J" name params ints floats
                     0 0)))
    (let ((base (if (dex-if-nez (dex-invoke-virtual b "Ljava/nio/Buffer;" "isDirect" "()Z"))
                  b
                  (if (dex-if-nez (dex-invoke-virtual b "Ljava/nio/Buffer;" "hasArray" "()Z"))
                    (dex-invoke-virtual b "Ljava/nio/Buffer;" "array" "()Ljava/lang/Object;")
                    0))))
      (when (dex-if-eqz base)
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (dex-const-string "a buffer must be direct or have an array"))))
      (let ((offset (dex-shl-int
                      (dex-add-int
                        (if (dex-if-nez (dex-invoke-virtual b "Ljava/nio/Buffer;" "isDirect" "()Z"))
                          0
                          (dex-invoke-virtual b "Ljava/nio/Buffer;" "arrayOffset" "()I"))
                        (dex-invoke-virtual b "Ljava/nio/Buffer;" "position" "()I"))
                      (dex-invoke-static :self "shift" "(Ljava/nio/Buffer;)I" b))))
        (java-return (dex-invoke-static :self "nativeCall"
                       "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/lang/Object;I)J" name params ints
                       floats base offset)))))
  (:method "array" "(Ljava/lang/String;Ljava/lang/String;[JLjava/lang/Object;I)J"
      (name params ints array byte-offset) (:private :static)
    (when (dex-if-eqz array)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "the array must not be null"))))
    (java-return (dex-invoke-static :self "nativeCall"
                   "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/lang/Object;I)J" name params ints
                   (dex-sget-object :self "NO_FLOATS" "[F") array byte-offset)))
  (:method "glActiveTexture" "(I)V" (texture) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glActiveTexture")
      (java-array "[J" (dex-int-to-long texture))))
  (:method "glAlphaFunc" "(IF)V" (func ref) (:public)
    (dex-invoke-static :self "call" "(Ljava/lang/String;Ljava/lang/String;[J[F)J"
      (dex-const-string "glAlphaFunc") (dex-const-string "if") (java-array "[J" (dex-int-to-long func))
      (java-array "[F" ref)))
  (:method "glBindTexture" "(II)V" (target texture) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glBindTexture")
      (java-array "[J" (dex-int-to-long target) (dex-int-to-long texture))))
  (:method "glBlendFunc" "(II)V" (sfactor dfactor) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glBlendFunc")
      (java-array "[J" (dex-int-to-long sfactor) (dex-int-to-long dfactor))))
  (:method "glClear" "(I)V" (mask) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glClear")
      (java-array "[J" (dex-int-to-long mask))))
  (:method "glClearColor" "(FFFF)V" (r g b a) (:public)
    (dex-invoke-static :self "floats" "(Ljava/lang/String;[F)V" (dex-const-string "glClearColor")
      (java-array "[F" r g b a)))
  (:method "glClientActiveTexture" "(I)V" (texture) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glClientActiveTexture")
      (java-array "[J" (dex-int-to-long texture))))
  (:method "glColor4f" "(FFFF)V" (r g b a) (:public)
    (dex-invoke-static :self "floats" "(Ljava/lang/String;[F)V" (dex-const-string "glColor4f")
      (java-array "[F" r g b a)))
  (:method "glColor4x" "(IIII)V" (r g b a) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glColor4x")
      (java-array "[J" (dex-int-to-long r) (dex-int-to-long g) (dex-int-to-long b) (dex-int-to-long a))))
  (:method "glColor4ub" "(BBBB)V" (r g b a) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glColor4ub")
      (java-array "[J" (dex-int-to-long (dex-and-int r 255)) (dex-int-to-long (dex-and-int g 255))
        (dex-int-to-long (dex-and-int b 255)) (dex-int-to-long (dex-and-int a 255)))))
  (:method "glColorMask" "(ZZZZ)V" (r g b a) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glColorMask")
      (java-array "[J" (dex-int-to-long (if (dex-if-nez r) 1 0)) (dex-int-to-long (if (dex-if-nez g) 1 0))
        (dex-int-to-long (if (dex-if-nez b) 1 0)) (dex-int-to-long (if (dex-if-nez a) 1 0)))))
  (:method "glColorPointer" "(IIILjava/nio/Buffer;)V" (size type stride pointer) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glColorPointer") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long size) (dex-int-to-long type) (dex-int-to-long stride))
      (dex-sget-object :self "NO_FLOATS" "[F") pointer))
  (:method "glCullFace" "(I)V" (mode) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glCullFace")
      (java-array "[J" (dex-int-to-long mode))))
  (:method "glDeleteTextures" "(I[II)V" (n textures offset) (:public)
    (dex-invoke-static :self "array" "(Ljava/lang/String;Ljava/lang/String;[JLjava/lang/Object;I)J"
      (dex-const-string "glDeleteTextures") (dex-const-string "ip") (java-array "[J" (dex-int-to-long n))
      textures (dex-mul-int offset 4)))
  (:method "glDeleteTextures" "(ILjava/nio/IntBuffer;)V" (n textures) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glDeleteTextures") (dex-const-string "ip") (java-array "[J" (dex-int-to-long n))
      (dex-sget-object :self "NO_FLOATS" "[F") textures))
  (:method "glDepthFunc" "(I)V" (func) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glDepthFunc")
      (java-array "[J" (dex-int-to-long func))))
  (:method "glDepthMask" "(Z)V" (flag) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glDepthMask")
      (java-array "[J" (dex-int-to-long (if (dex-if-nez flag) 1 0)))))
  (:method "glDisable" "(I)V" (cap) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glDisable")
      (java-array "[J" (dex-int-to-long cap))))
  (:method "glDisableClientState" "(I)V" (array) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glDisableClientState")
      (java-array "[J" (dex-int-to-long array))))
  (:method "glDrawArrays" "(III)V" (mode first count) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glDrawArrays")
      (java-array "[J" (dex-int-to-long mode) (dex-int-to-long first) (dex-int-to-long count))))
  (:method "glDrawElements" "(IIILjava/nio/Buffer;)V" (mode count type indices) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glDrawElements") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long mode) (dex-int-to-long count) (dex-int-to-long type))
      (dex-sget-object :self "NO_FLOATS" "[F") indices))
  (:method "glEnable" "(I)V" (cap) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glEnable")
      (java-array "[J" (dex-int-to-long cap))))
  (:method "glEnableClientState" "(I)V" (array) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glEnableClientState")
      (java-array "[J" (dex-int-to-long array))))
  (:method "glFinish" "()V" () (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glFinish") (java-array "[J")))
  (:method "glFlush" "()V" () (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glFlush") (java-array "[J")))
  (:method "glFrontFace" "(I)V" (mode) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glFrontFace")
      (java-array "[J" (dex-int-to-long mode))))
  (:method "glGenTextures" "(I[II)V" (n textures offset) (:public)
    (dex-invoke-static :self "array" "(Ljava/lang/String;Ljava/lang/String;[JLjava/lang/Object;I)J"
      (dex-const-string "glGenTextures") (dex-const-string "ip") (java-array "[J" (dex-int-to-long n))
      textures (dex-mul-int offset 4)))
  (:method "glGenTextures" "(ILjava/nio/IntBuffer;)V" (n textures) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glGenTextures") (dex-const-string "ip") (java-array "[J" (dex-int-to-long n))
      (dex-sget-object :self "NO_FLOATS" "[F") textures))
  (:method "glGetError" "()I" () (:public)
    (java-return (dex-long-to-int (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J"
                                    (dex-const-string "glGetError") (java-array "[J")))))
  (:method "glGetIntegerv" "(I[II)V" (pname params offset) (:public)
    (dex-invoke-static :self "array" "(Ljava/lang/String;Ljava/lang/String;[JLjava/lang/Object;I)J"
      (dex-const-string "glGetIntegerv") (dex-const-string "ip") (java-array "[J" (dex-int-to-long pname))
      params (dex-mul-int offset 4)))
  (:method "glGetIntegerv" "(ILjava/nio/IntBuffer;)V" (pname params) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glGetIntegerv") (dex-const-string "ip") (java-array "[J" (dex-int-to-long pname))
      (dex-sget-object :self "NO_FLOATS" "[F") params))
  (:method "glGetString" "(I)Ljava/lang/String;" (name) (:public)
    (java-return (dex-invoke-static :self "nativeGetString" "(I)Ljava/lang/String;" name)))
  (:method "glHint" "(II)V" (target mode) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glHint")
      (java-array "[J" (dex-int-to-long target) (dex-int-to-long mode))))
  (:method "glLoadIdentity" "()V" () (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glLoadIdentity")
      (java-array "[J")))
  (:method "glLoadMatrixf" "([FI)V" (m offset) (:public)
    (dex-invoke-static :self "array" "(Ljava/lang/String;Ljava/lang/String;[JLjava/lang/Object;I)J"
      (dex-const-string "glLoadMatrixf") (dex-const-string "p") (dex-sget-object :self "NO_INTS" "[J") m
      (dex-mul-int offset 4)))
  (:method "glLoadMatrixf" "(Ljava/nio/FloatBuffer;)V" (m) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glLoadMatrixf") (dex-const-string "p") (dex-sget-object :self "NO_INTS" "[J")
      (dex-sget-object :self "NO_FLOATS" "[F") m))
  (:method "glMatrixMode" "(I)V" (mode) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glMatrixMode")
      (java-array "[J" (dex-int-to-long mode))))
  (:method "glMultMatrixf" "([FI)V" (m offset) (:public)
    (dex-invoke-static :self "array" "(Ljava/lang/String;Ljava/lang/String;[JLjava/lang/Object;I)J"
      (dex-const-string "glMultMatrixf") (dex-const-string "p") (dex-sget-object :self "NO_INTS" "[J") m
      (dex-mul-int offset 4)))
  (:method "glMultMatrixf" "(Ljava/nio/FloatBuffer;)V" (m) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glMultMatrixf") (dex-const-string "p") (dex-sget-object :self "NO_INTS" "[J")
      (dex-sget-object :self "NO_FLOATS" "[F") m))
  (:method "glOrthof" "(FFFFFF)V" (l r b t% n f) (:public)
    (dex-invoke-static :self "floats" "(Ljava/lang/String;[F)V" (dex-const-string "glOrthof")
      (java-array "[F" l r b t% n f)))
  (:method "glOrthox" "(IIIIII)V" (l r b t% n f) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glOrthox")
      (java-array "[J" (dex-int-to-long l) (dex-int-to-long r) (dex-int-to-long b) (dex-int-to-long t%)
        (dex-int-to-long n) (dex-int-to-long f))))
  (:method "glPixelStorei" "(II)V" (pname param) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glPixelStorei")
      (java-array "[J" (dex-int-to-long pname) (dex-int-to-long param))))
  (:method "glPopMatrix" "()V" () (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glPopMatrix")
      (java-array "[J")))
  (:method "glPushMatrix" "()V" () (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glPushMatrix")
      (java-array "[J")))
  (:method "glReadPixels" "(IIIIIILjava/nio/Buffer;)V" (x y width height format type pixels) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glReadPixels") (dex-const-string "iiiiiip")
      (java-array "[J" (dex-int-to-long x) (dex-int-to-long y) (dex-int-to-long width)
        (dex-int-to-long height) (dex-int-to-long format) (dex-int-to-long type))
      (dex-sget-object :self "NO_FLOATS" "[F") pixels))
  (:method "glRotatef" "(FFFF)V" (angle x y z) (:public)
    (dex-invoke-static :self "floats" "(Ljava/lang/String;[F)V" (dex-const-string "glRotatef")
      (java-array "[F" angle x y z)))
  (:method "glScalef" "(FFF)V" (x y z) (:public)
    (dex-invoke-static :self "floats" "(Ljava/lang/String;[F)V" (dex-const-string "glScalef")
      (java-array "[F" x y z)))
  (:method "glScissor" "(IIII)V" (x y width height) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glScissor")
      (java-array "[J" (dex-int-to-long x) (dex-int-to-long y) (dex-int-to-long width)
        (dex-int-to-long height))))
  (:method "glShadeModel" "(I)V" (mode) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glShadeModel")
      (java-array "[J" (dex-int-to-long mode))))
  (:method "glTexCoordPointer" "(IIILjava/nio/Buffer;)V" (size type stride pointer) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glTexCoordPointer") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long size) (dex-int-to-long type) (dex-int-to-long stride))
      (dex-sget-object :self "NO_FLOATS" "[F") pointer))
  (:method "glTexEnvf" "(IIF)V" (target pname param) (:public)
    (dex-invoke-static :self "call" "(Ljava/lang/String;Ljava/lang/String;[J[F)J"
      (dex-const-string "glTexEnvf") (dex-const-string "iif")
      (java-array "[J" (dex-int-to-long target) (dex-int-to-long pname)) (java-array "[F" param)))
  (:method "glTexEnvi" "(III)V" (target pname param) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glTexEnvi")
      (java-array "[J" (dex-int-to-long target) (dex-int-to-long pname) (dex-int-to-long param))))
  (:method "glTexImage2D" "(IIIIIIIILjava/nio/Buffer;)V"
      (target level internalformat width height border format type pixels) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glTexImage2D") (dex-const-string "iiiiiiiip")
      (java-array "[J" (dex-int-to-long target) (dex-int-to-long level) (dex-int-to-long internalformat)
        (dex-int-to-long width) (dex-int-to-long height) (dex-int-to-long border) (dex-int-to-long format)
        (dex-int-to-long type)) (dex-sget-object :self "NO_FLOATS" "[F") pixels))
  (:method "glTexParameterf" "(IIF)V" (target pname param) (:public)
    (dex-invoke-static :self "call" "(Ljava/lang/String;Ljava/lang/String;[J[F)J"
      (dex-const-string "glTexParameterf") (dex-const-string "iif")
      (java-array "[J" (dex-int-to-long target) (dex-int-to-long pname)) (java-array "[F" param)))
  (:method "glTexParameteri" "(III)V" (target pname param) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glTexParameteri")
      (java-array "[J" (dex-int-to-long target) (dex-int-to-long pname) (dex-int-to-long param))))
  (:method "glTexParameteriv" "(II[II)V" (target pname params offset) (:public)
    (dex-invoke-static :self "array" "(Ljava/lang/String;Ljava/lang/String;[JLjava/lang/Object;I)J"
      (dex-const-string "glTexParameteriv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long target) (dex-int-to-long pname)) params (dex-mul-int offset 4)))
  (:method "glTexSubImage2D" "(IIIIIIIILjava/nio/Buffer;)V"
      (target level xoffset yoffset width height format type pixels) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glTexSubImage2D") (dex-const-string "iiiiiiiip")
      (java-array "[J" (dex-int-to-long target) (dex-int-to-long level) (dex-int-to-long xoffset)
        (dex-int-to-long yoffset) (dex-int-to-long width) (dex-int-to-long height) (dex-int-to-long format)
        (dex-int-to-long type)) (dex-sget-object :self "NO_FLOATS" "[F") pixels))
  (:method "glTranslatef" "(FFF)V" (x y z) (:public)
    (dex-invoke-static :self "floats" "(Ljava/lang/String;[F)V" (dex-const-string "glTranslatef")
      (java-array "[F" x y z)))
  (:method "glVertexPointer" "(IIILjava/nio/Buffer;)V" (size type stride pointer) (:public)
    (dex-invoke-static :self "buffer" "(Ljava/lang/String;Ljava/lang/String;[J[FLjava/nio/Buffer;)J"
      (dex-const-string "glVertexPointer") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long size) (dex-int-to-long type) (dex-int-to-long stride))
      (dex-sget-object :self "NO_FLOATS" "[F") pointer))
  (:method "glViewport" "(IIII)V" (x y width height) (:public)
    (dex-invoke-static :self "ints" "(Ljava/lang/String;[J)J" (dex-const-string "glViewport")
      (java-array "[J" (dex-int-to-long x) (dex-int-to-long y) (dex-int-to-long width)
        (dex-int-to-long height))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))
    (dex-sput-object :self "NO_INTS" "[J" (java-array "[J"))
    (dex-sput-object :self "NO_FLOATS" "[F" (java-array "[F"))))
(java-class "Lsnx/android/opengl/Gles;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/opengl/Gles.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:todo "call" "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
    (name kinds ints floats objects offsets) (:public :static :native))
  (:todo "string" "(I)Ljava/lang/String;" (name) (:public :static :native))
  (:method "shift" "(Ljava/nio/Buffer;)I" (b) (:private :static)
    (when (dex-if-nez (dex-instance-of b "Ljava/nio/ByteBuffer;")) (java-return 0))
    (when (or
            (dex-if-nez (dex-instance-of b "Ljava/nio/ShortBuffer;"))
            (dex-if-nez (dex-instance-of b "Ljava/nio/CharBuffer;")))
      (java-return 1))
    (when (or
            (dex-if-nez (dex-instance-of b "Ljava/nio/LongBuffer;"))
            (dex-if-nez (dex-instance-of b "Ljava/nio/DoubleBuffer;")))
      (java-return 3))
    (java-return 2))
  (:method "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" (b) (:public :static)
    (when (dex-if-eqz b) (java-return 0))
    (when (dex-if-nez (dex-invoke-virtual b "Ljava/nio/Buffer;" "isDirect" "()Z")) (java-return b))
    (when (dex-if-nez (dex-invoke-virtual b "Ljava/nio/Buffer;" "hasArray" "()Z"))
      (java-return (dex-invoke-virtual b "Ljava/nio/Buffer;" "array" "()Ljava/lang/Object;")))
    (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                 (dex-const-string "a buffer must be direct or have an array"))))
  (:method "offset" "(Ljava/nio/Buffer;)I" (b) (:public :static)
    (java-return (if (dex-if-eqz b)
                   0
                   (dex-shl-int
                     (dex-add-int
                       (if (dex-if-nez (dex-invoke-virtual b "Ljava/nio/Buffer;" "isDirect" "()Z"))
                         0
                         (dex-invoke-virtual b "Ljava/nio/Buffer;" "arrayOffset" "()I"))
                       (dex-invoke-virtual b "Ljava/nio/Buffer;" "position" "()I"))
                     (dex-invoke-static :self "shift" "(Ljava/nio/Buffer;)I" b)))))
  (:method "checkArray" "(Ljava/lang/Object;I)V" (array offset) (:public :static)
    (when (dex-if-eqz array)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "the array must not be null"))))
    (when (dex-if-ltz offset)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "offset < 0"))))))
(java-class "Lsnx/android/os/Fds;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/os/Fds.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:todo "of" "(Ljava/io/FileDescriptor;)I" (fd) (:public :static :native))
  (:todo "wrap" "(I)Ljava/io/FileDescriptor;" (fd) (:public :static :native))
  (:todo "dup" "(I)I" (fd) (:public :static :native))
  (:todo "close" "(I)I" (fd) (:public :static :native))
  (:todo "size" "(I)J" (fd) (:public :static :native)))
(java-class "Lsnx/android/provider/ExternalStorageProvider;"
  (:super "Landroid/provider/DocumentsProvider;" :access (:public :final)
    :source "snx/android/provider/ExternalStorageProvider.java")
  (:field "AUTHORITY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "com.android.externalstorage.documents"))
  (:field "ROOT" "Ljava/lang/String;" (:private :static :final) (dex-const-string "primary"))
  (:field "DOCUMENT_COLUMNS" "[Ljava/lang/String;" (:private :static :final))
  (:field "ROOT_COLUMNS" "[Ljava/lang/String;" (:private :static :final))
  (:field "FILE_FLAGS" "I" (:private :static :final) 6)
  (:field "DIR_FLAGS" "I" (:private :static :final) 12)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/provider/DocumentsProvider;" "<init>" "()V"))
  (:method "root" "()Ljava/io/File;" () (:private :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-static "Landroid/os/Environment;" "getExternalStorageDirectory"
                     "()Ljava/io/File;") "Ljava/io/File;" "getAbsoluteFile" "()Ljava/io/File;")))
  (:method "documentId" "(Ljava/io/File;)Ljava/lang/String;" (file) (:public :static)
    (let ((path (dex-invoke-virtual file "Ljava/io/File;" "getAbsolutePath" "()Ljava/lang/String;")))
      (let ((root (dex-invoke-virtual (dex-invoke-static :self "root" "()Ljava/io/File;") "Ljava/io/File;"
                    "getPath" "()Ljava/lang/String;")))
        (when (dex-if-nez (dex-invoke-virtual path "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" root))
          (java-return (java-string ("Ljava/lang/String;" (dex-sget-object :self "ROOT" "Ljava/lang/String;"))
                         ":")))
        (when (not (dex-if-nez (dex-invoke-virtual path "Ljava/lang/String;" "startsWith"
                                 "(Ljava/lang/String;)Z" (java-string ("Ljava/lang/String;" root) "/"))))
          (java-return 0))
        (java-return (java-string ("Ljava/lang/String;" (dex-sget-object :self "ROOT" "Ljava/lang/String;"))
                       ":" ("Ljava/lang/String;" (dex-invoke-virtual path "Ljava/lang/String;" "substring"
                                                   "(I)Ljava/lang/String;"
                                                   (dex-add-int
                                                     (dex-invoke-virtual root "Ljava/lang/String;" "length"
                                                       "()I") 1))))))))
  (:method "shared" "(Ljava/io/File;)Ljava/io/File;" (file) (:public :static)
    (let ((f (dex-invoke-virtual file "Ljava/io/File;" "getAbsoluteFile" "()Ljava/io/File;")))
      (when (dex-if-nez (dex-invoke-static :self "documentId" "(Ljava/io/File;)Ljava/lang/String;" f))
        (java-return f))
      (let ((top (dex-invoke-static :self "root" "()Ljava/io/File;")))
        (dex-invoke-virtual top "Ljava/io/File;" "mkdirs" "()Z")
        (let* ((i 0))
          (java-loop ((dex-if-lt i 100) (setq i (dex-add-int i 1)))
            (let ((link (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V" top
                          (if (dex-if-eqz i)
                            (dex-invoke-virtual f "Ljava/io/File;" "getName" "()Ljava/lang/String;")
                            (java-string
                              ("Ljava/lang/String;" (dex-invoke-virtual f "Ljava/io/File;" "getName"
                                                      "()Ljava/lang/String;")) " (" ("I" i) ")")))))
              (let ((lp (dex-invoke-virtual link "Ljava/io/File;" "toPath" "()Ljava/nio/file/Path;")))
                (dex-try
                  (progn
                    (when (dex-if-nez (dex-invoke-static "Ljava/nio/file/Files;" "isSymbolicLink"
                                        "(Ljava/nio/file/Path;)Z" lp))
                      (progn
                        (when (dex-if-nez (dex-invoke-interface
                                            (dex-invoke-static "Ljava/nio/file/Files;" "readSymbolicLink"
                                              "(Ljava/nio/file/Path;)Ljava/nio/file/Path;" lp)
                                            "Ljava/nio/file/Path;" "equals" "(Ljava/lang/Object;)Z"
                                            (dex-invoke-virtual f "Ljava/io/File;" "toPath"
                                              "()Ljava/nio/file/Path;")))
                          (java-return link))
                        (return-from continue)))
                    (when (dex-if-nez (dex-invoke-virtual link "Ljava/io/File;" "exists" "()Z"))
                      (return-from continue))
                    (dex-invoke-static "Ljava/nio/file/Files;" "createSymbolicLink"
                      "(Ljava/nio/file/Path;Ljava/nio/file/Path;[Ljava/nio/file/attribute/FileAttribute;)Ljava/nio/file/Path;"
                      lp (dex-invoke-virtual f "Ljava/io/File;" "toPath" "()Ljava/nio/file/Path;")
                      (java-array "[Ljava/nio/file/attribute/FileAttribute;"))
                    (java-return link))
                  (:catch ("Ljava/io/IOException;") e (java-return 0)))))))
        (java-return 0))))
  (:method "fileOf" "(Ljava/lang/String;)Ljava/io/File;" (document-id) (:private :static)
    (let ((colon (if (dex-if-nez document-id)
                   (dex-invoke-virtual document-id "Ljava/lang/String;" "indexOf" "(I)I" 58)
                   -1)))
      (when (or
              (dex-if-ltz colon)
              (not (dex-if-nez (dex-invoke-virtual (dex-sget-object :self "ROOT" "Ljava/lang/String;")
                                 "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                 (dex-invoke-virtual document-id "Ljava/lang/String;" "substring"
                                   "(II)Ljava/lang/String;" 0 colon)))))
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                     (java-string "No root for " ("Ljava/lang/String;" document-id)))))
      (let ((rel (dex-invoke-virtual document-id "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                   (dex-add-int colon 1))))
        (java-return (if (dex-if-nez (dex-invoke-virtual rel "Ljava/lang/String;" "isEmpty" "()Z"))
                       (dex-invoke-static :self "root" "()Ljava/io/File;")
                       (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                         (dex-invoke-static :self "root" "()Ljava/io/File;") rel))))))
  (:method "onCreate" "()Z" () (:public) (java-return 1))
  (:method "queryRoots" "([Ljava/lang/String;)Landroid/database/Cursor;" (projection) (:public)
    (let ((c (java-new "Landroid/database/MatrixCursor;" "([Ljava/lang/String;)V"
               (if (dex-if-nez projection)
                 projection
                 (dex-sget-object :self "ROOT_COLUMNS" "[Ljava/lang/String;")))))
      (let ((root (dex-invoke-static :self "root" "()Ljava/io/File;")))
        (dex-invoke-virtual
          (dex-invoke-virtual
            (dex-invoke-virtual
              (dex-invoke-virtual
                (dex-invoke-virtual
                  (dex-invoke-virtual c "Landroid/database/MatrixCursor;" "newRow"
                    "()Landroid/database/MatrixCursor$RowBuilder;")
                  "Landroid/database/MatrixCursor$RowBuilder;" "add"
                  "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
                  (dex-const-string "root_id") (dex-sget-object :self "ROOT" "Ljava/lang/String;"))
                "Landroid/database/MatrixCursor$RowBuilder;" "add"
                "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
                (dex-const-string "flags")
                (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                  (dex-or-int (dex-or-int 1 2) 16))) "Landroid/database/MatrixCursor$RowBuilder;" "add"
              "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
              (dex-const-string "title") (dex-const-string "Internal storage"))
            "Landroid/database/MatrixCursor$RowBuilder;" "add"
            "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
            (dex-const-string "document_id")
            (dex-invoke-static :self "documentId" "(Ljava/io/File;)Ljava/lang/String;" root))
          "Landroid/database/MatrixCursor$RowBuilder;" "add"
          "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
          (dex-const-string "available_bytes")
          (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
            (dex-invoke-virtual root "Ljava/io/File;" "getUsableSpace" "()J")))
        (java-return c))))
  (:method "row" "(Landroid/database/MatrixCursor;Ljava/io/File;)V" (c f) (:private :static)
    (let ((dir (dex-invoke-virtual f "Ljava/io/File;" "isDirectory" "()Z")))
      (dex-invoke-virtual
        (dex-invoke-virtual
          (dex-invoke-virtual
            (dex-invoke-virtual
              (dex-invoke-virtual
                (dex-invoke-virtual
                  (dex-invoke-virtual c "Landroid/database/MatrixCursor;" "newRow"
                    "()Landroid/database/MatrixCursor$RowBuilder;")
                  "Landroid/database/MatrixCursor$RowBuilder;" "add"
                  "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
                  (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_DOCUMENT_ID"
                    "Ljava/lang/String;")
                  (dex-invoke-static :self "documentId" "(Ljava/io/File;)Ljava/lang/String;" f))
                "Landroid/database/MatrixCursor$RowBuilder;" "add"
                "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
                (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_MIME_TYPE"
                  "Ljava/lang/String;")
                (if (dex-if-nez dir)
                  (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "MIME_TYPE_DIR"
                    "Ljava/lang/String;")
                  (dex-invoke-static :self "mimeType" "(Ljava/lang/String;)Ljava/lang/String;"
                    (dex-invoke-virtual f "Ljava/io/File;" "getName" "()Ljava/lang/String;"))))
              "Landroid/database/MatrixCursor$RowBuilder;" "add"
              "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
              (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_DISPLAY_NAME"
                "Ljava/lang/String;")
              (if (dex-if-nez (dex-invoke-virtual
                                (dex-invoke-virtual f "Ljava/io/File;" "getName" "()Ljava/lang/String;")
                                "Ljava/lang/String;" "isEmpty" "()Z"))
                (dex-const-string "/")
                (dex-invoke-virtual f "Ljava/io/File;" "getName" "()Ljava/lang/String;")))
            "Landroid/database/MatrixCursor$RowBuilder;" "add"
            "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
            (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_LAST_MODIFIED"
              "Ljava/lang/String;")
            (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
              (dex-invoke-virtual f "Ljava/io/File;" "lastModified" "()J")))
          "Landroid/database/MatrixCursor$RowBuilder;" "add"
          "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
          (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_FLAGS" "Ljava/lang/String;")
          (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
            (if (dex-if-nez dir) (dex-sget :self "DIR_FLAGS" "I") (dex-sget :self "FILE_FLAGS" "I"))))
        "Landroid/database/MatrixCursor$RowBuilder;" "add"
        "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
        (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_SIZE" "Ljava/lang/String;")
        (if (dex-if-nez dir)
          0
          (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
            (dex-invoke-virtual f "Ljava/io/File;" "length" "()J"))))))
  (:method "mimeType" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:private :static)
    (let ((dot (dex-invoke-virtual name "Ljava/lang/String;" "lastIndexOf" "(I)I" 46)))
      (let ((type (if (dex-if-gez dot)
                    (dex-invoke-virtual
                      (dex-invoke-static "Landroid/webkit/MimeTypeMap;" "getSingleton"
                        "()Landroid/webkit/MimeTypeMap;") "Landroid/webkit/MimeTypeMap;"
                      "getMimeTypeFromExtension" "(Ljava/lang/String;)Ljava/lang/String;"
                      (dex-invoke-virtual
                        (dex-invoke-virtual name "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                          (dex-add-int dot 1)) "Ljava/lang/String;" "toLowerCase" "()Ljava/lang/String;"))
                    0)))
        (java-return (if (dex-if-nez type) type (dex-const-string "application/octet-stream"))))))
  (:method "queryDocument" "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;"
      (document-id projection) (:public)
    (let ((f (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;" document-id)))
      (when (not (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "exists" "()Z")))
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                     (java-string "Missing file for " ("Ljava/lang/String;" document-id) " at "
                       ("Ljava/lang/Object;" f)))))
      (let ((c (java-new "Landroid/database/MatrixCursor;" "([Ljava/lang/String;)V"
                 (if (dex-if-nez projection)
                   projection
                   (dex-sget-object :self "DOCUMENT_COLUMNS" "[Ljava/lang/String;")))))
        (dex-invoke-static :self "row" "(Landroid/database/MatrixCursor;Ljava/io/File;)V" c f)
        (java-return c))))
  (:method "queryChildDocuments"
      "(Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (parent-document-id projection sort-order) (:public)
    (let ((dir (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;" parent-document-id)))
      (when (not (dex-if-nez (dex-invoke-virtual dir "Ljava/io/File;" "isDirectory" "()Z")))
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                     (java-string "Not a directory: " ("Ljava/lang/String;" parent-document-id)))))
      (let ((c (java-new "Landroid/database/MatrixCursor;" "([Ljava/lang/String;)V"
                 (if (dex-if-nez projection)
                   projection
                   (dex-sget-object :self "DOCUMENT_COLUMNS" "[Ljava/lang/String;")))))
        (let ((files (dex-invoke-virtual dir "Ljava/io/File;" "listFiles" "()[Ljava/io/File;")))
          (when (dex-if-nez files)
            (progn
              (dex-invoke-static "Ljava/util/Arrays;" "sort" "([Ljava/lang/Object;)V" files)
              (java-for-each (f "[Ljava/io/File;" files)
                (dex-invoke-static :self "row" "(Landroid/database/MatrixCursor;Ljava/io/File;)V" c f))))
          (java-return c)))))
  (:method "isChildDocument" "(Ljava/lang/String;Ljava/lang/String;)Z" (parent-document-id document-id)
      (:public)
    (dex-try
      (let ((parent (dex-invoke-virtual
                      (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;"
                        parent-document-id) "Ljava/io/File;" "getPath" "()Ljava/lang/String;")))
        (let ((child (dex-invoke-virtual
                       (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;" document-id)
                       "Ljava/io/File;" "getPath" "()Ljava/lang/String;")))
          (java-return (dex-invoke-virtual child "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                         (if (dex-if-nez (dex-invoke-virtual parent "Ljava/lang/String;" "endsWith"
                                           "(Ljava/lang/String;)Z" (dex-const-string "/")))
                           parent
                           (java-string ("Ljava/lang/String;" parent) "/"))))))
      (:catch ("Ljava/io/FileNotFoundException;") e (java-return 0))))
  (:method "openDocument"
      "(Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/os/ParcelFileDescriptor;"
      (document-id mode signal) (:public)
    (java-return (dex-invoke-static "Landroid/os/ParcelFileDescriptor;" "open"
                   "(Ljava/io/File;I)Landroid/os/ParcelFileDescriptor;"
                   (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;" document-id)
                   (dex-invoke-static "Landroid/os/ParcelFileDescriptor;" "parseMode" "(Ljava/lang/String;)I"
                     mode))))
  (:method "createDocument" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
      (parent-document-id mime-type display-name) (:public)
    (let ((f (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
               (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;" parent-document-id)
               display-name)))
      (let ((made 0))
        (dex-try
          (setq made (if (dex-if-nez (dex-invoke-virtual
                                       (dex-sget-object "Landroid/provider/DocumentsContract$Document;"
                                         "MIME_TYPE_DIR" "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                       "(Ljava/lang/Object;)Z" mime-type))
                       (dex-invoke-virtual f "Ljava/io/File;" "mkdir" "()Z")
                       (dex-invoke-virtual f "Ljava/io/File;" "createNewFile" "()Z")))
          (:catch ("Ljava/io/IOException;") e
            (dex-throw (java-new "Ljava/lang/IllegalStateException;"
                         "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                         (java-string "Failed to create " ("Ljava/lang/Object;" f)) e))))
        (when (not (dex-if-nez made))
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                       (java-string "Failed to create " ("Ljava/lang/Object;" f)))))
        (java-return (dex-invoke-static :self "documentId" "(Ljava/io/File;)Ljava/lang/String;" f)))))
  (:method "deleteDocument" "(Ljava/lang/String;)V" (document-id) (:public)
    (let ((f (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;" document-id)))
      (when (not (dex-if-nez (dex-invoke-static :self "delete" "(Ljava/io/File;)Z" f)))
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Failed to delete " ("Ljava/lang/Object;" f)))))))
  (:method "delete" "(Ljava/io/File;)Z" (f) (:private :static)
    (let ((children (if (dex-if-nez (dex-invoke-static "Ljava/nio/file/Files;" "isSymbolicLink"
                                      "(Ljava/nio/file/Path;)Z"
                                      (dex-invoke-virtual f "Ljava/io/File;" "toPath" "()Ljava/nio/file/Path;")))
                      0
                      (dex-invoke-virtual f "Ljava/io/File;" "listFiles" "()[Ljava/io/File;"))))
      (when (dex-if-nez children)
        (java-for-each (c "[Ljava/io/File;" children)
          (dex-invoke-static :self "delete" "(Ljava/io/File;)Z" c)))
      (java-return (dex-invoke-virtual f "Ljava/io/File;" "delete" "()Z"))))
  (:method "copyDocument" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
      (source-document-id target-parent-document-id) (:public)
    (let ((from (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;" source-document-id)))
      (let ((to (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                  (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;"
                    target-parent-document-id)
                  (dex-invoke-virtual from "Ljava/io/File;" "getName" "()Ljava/lang/String;"))))
        (dex-try
          (dex-invoke-static "Ljava/nio/file/Files;" "copy"
            "(Ljava/nio/file/Path;Ljava/nio/file/Path;[Ljava/nio/file/CopyOption;)Ljava/nio/file/Path;"
            (dex-invoke-virtual from "Ljava/io/File;" "toPath" "()Ljava/nio/file/Path;")
            (dex-invoke-virtual to "Ljava/io/File;" "toPath" "()Ljava/nio/file/Path;")
            (java-array "[Ljava/nio/file/CopyOption;"))
          (:catch ("Ljava/io/IOException;") e
            (dex-throw (java-new "Ljava/lang/IllegalStateException;"
                         "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                         (java-string "Failed to copy " ("Ljava/lang/Object;" from)) e))))
        (java-return (dex-invoke-static :self "documentId" "(Ljava/io/File;)Ljava/lang/String;" to)))))
  (:method "moveDocument" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
      (source-document-id source-parent-document-id target-parent-document-id) (:public)
    (let ((from (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;" source-document-id)))
      (let ((to (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                  (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;"
                    target-parent-document-id)
                  (dex-invoke-virtual from "Ljava/io/File;" "getName" "()Ljava/lang/String;"))))
        (when (not (dex-if-nez (dex-invoke-virtual from "Ljava/io/File;" "renameTo" "(Ljava/io/File;)Z" to)))
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                       (java-string "Failed to move " ("Ljava/lang/Object;" from)))))
        (java-return (dex-invoke-static :self "documentId" "(Ljava/io/File;)Ljava/lang/String;" to)))))
  (:method "removeDocument" "(Ljava/lang/String;Ljava/lang/String;)V" (document-id parent-document-id)
      (:public)
    (dex-invoke-virtual this :self "deleteDocument" "(Ljava/lang/String;)V" document-id))
  (:method "renameDocument" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
      (document-id display-name) (:public)
    (let ((f (dex-invoke-static :self "fileOf" "(Ljava/lang/String;)Ljava/io/File;" document-id)))
      (let ((to (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                  (dex-invoke-virtual f "Ljava/io/File;" "getParentFile" "()Ljava/io/File;") display-name)))
        (when (not (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "renameTo" "(Ljava/io/File;)Z" to)))
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                       (java-string "Failed to rename " ("Ljava/lang/Object;" f)))))
        (java-return (dex-invoke-static :self "documentId" "(Ljava/io/File;)Ljava/lang/String;" to)))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "DOCUMENT_COLUMNS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;"
        (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_DOCUMENT_ID"
          "Ljava/lang/String;")
        (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_MIME_TYPE"
          "Ljava/lang/String;")
        (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_DISPLAY_NAME"
          "Ljava/lang/String;")
        (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_LAST_MODIFIED"
          "Ljava/lang/String;")
        (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_FLAGS" "Ljava/lang/String;")
        (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_SIZE" "Ljava/lang/String;")))
    (dex-sput-object :self "ROOT_COLUMNS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "root_id") (dex-const-string "flags")
        (dex-const-string "title") (dex-const-string "document_id") (dex-const-string "available_bytes")))))
(java-class "Lsnx/android/ui/Frame;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/ui/Frame.java")
  (:field "w" "Lsnx/android/hwui/DisplayList$Writer;" (:private :final))
  (:field "bitmaps" "Ljava/util/ArrayList;" (:private :final))
  (:field "drawings" "Ljava/util/ArrayList;" (:private :final))
  (:field "uploads" "Ljava/util/ArrayList;" (:private :final))
  (:field "nodes" "I" (:private))
  (:field "width" "I" (:public :final))
  (:field "height" "I" (:public :final))
  (:method "<init>" "(II)V" (width height) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "w" "Lsnx/android/hwui/DisplayList$Writer;"
      (java-new "Lsnx/android/hwui/DisplayList$Writer;" "()V"))
    (java-set-field "bitmaps" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "drawings" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "uploads" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "width" "I" width)
    (java-set-field "height" "I" height))
  (:method "flatten" "(Landroid/graphics/RenderNode;II)Lsnx/android/ui/Frame;" (root width height)
      (:public :static)
    (let ((f (java-new :self "(II)V" width height)))
      (dex-invoke-direct f :self "node" "(Landroid/graphics/RenderNode;)V" root)
      (java-return f)))
  (:method "flatten" "(Ljava/util/List;II)Lsnx/android/ui/Frame;" (roots width height) (:public :static)
    (let ((f (java-new :self "(II)V" width height)))
      (java-for-each (root "Ljava/util/List;" roots :as "Landroid/graphics/RenderNode;")
        (dex-invoke-direct f :self "node" "(Landroid/graphics/RenderNode;)V" root))
      (java-return f)))
  (:method "size" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                   "Lsnx/android/hwui/DisplayList$Writer;" "size" "()I")))
  (:method "nodes" "()I" () (:public) (java-return (java-field "nodes" "I")))
  (:method "bytes" "()[B" () (:public)
    (java-return (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                   "Lsnx/android/hwui/DisplayList$Writer;" "array" "()[B")))
  (:method "bitmaps" "()Ljava/util/List;" () (:public)
    (java-return (java-field "bitmaps" "Ljava/util/ArrayList;")))
  (:method "node" "(Landroid/graphics/RenderNode;)V" (n) (:private)
    (let ((list (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "displayList"
                  "()Lsnx/android/hwui/DisplayList;")))
      (when (or
              (dex-if-eqz list)
              (dex-if-lez (dex-cmpg-float
                            (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getAlpha" "()F")
                            (dex-int-to-float 0))))
        (java-return))
      (java-set-field "nodes" "I" (dex-add-int (java-field "nodes" "I") 1))
      (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
        "Lsnx/android/hwui/DisplayList$Writer;" "u8" "(I)V"
        (dex-sget-byte "Lsnx/android/hwui/DisplayList;" "NODE_BEGIN" "B"))
      (let ((m (java-new "Landroid/graphics/Matrix;" "()V")))
        (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "transformInParent"
          "(Landroid/graphics/Matrix;)V" m)
        (java-for-each (v "[F" (dex-invoke-virtual m "Landroid/graphics/Matrix;" "values" "()[F"))
          (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
            "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V" v))
        (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
          "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
          (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getAlpha" "()F"))
        (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
          "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
          (dex-int-to-float (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getWidth" "()I")))
        (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
          "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
          (dex-int-to-float (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getHeight" "()I")))
        (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
          "Lsnx/android/hwui/DisplayList$Writer;" "u8" "(I)V"
          (if (dex-if-nez (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getClipToBounds" "()Z")) 1 0))
        (let ((o (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "outline"
                   "()Landroid/graphics/Outline;")))
          (if (and
                (dex-if-nez (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getClipToOutline" "()Z"))
                (dex-if-eq (dex-iget o "Landroid/graphics/Outline;" "mMode" "I")
                  (dex-sget "Landroid/graphics/Outline;" "MODE_ROUND_RECT" "I")))
            (progn
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "u8" "(I)V" 1)
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
                (dex-int-to-float (dex-iget
                                    (dex-iget-object o "Landroid/graphics/Outline;" "mRect"
                                      "Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "left" "I")))
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
                (dex-int-to-float (dex-iget
                                    (dex-iget-object o "Landroid/graphics/Outline;" "mRect"
                                      "Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "top" "I")))
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
                (dex-int-to-float (dex-iget
                                    (dex-iget-object o "Landroid/graphics/Outline;" "mRect"
                                      "Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "right" "I")))
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
                (dex-int-to-float (dex-iget
                                    (dex-iget-object o "Landroid/graphics/Outline;" "mRect"
                                      "Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "bottom" "I")))
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
                (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-int-to-float 0)
                  (dex-iget o "Landroid/graphics/Outline;" "mRadius" "F"))))
            (if (and
                  (and
                    (dex-if-nez (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "getClipToOutline" "()Z"))
                    (dex-if-eq (dex-iget o "Landroid/graphics/Outline;" "mMode" "I")
                      (dex-sget "Landroid/graphics/Outline;" "MODE_PATH" "I")))
                  (dex-if-nez (dex-iget-object o "Landroid/graphics/Outline;" "mPath"
                                "Landroid/graphics/Path;")))
              (progn
                (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                  "Lsnx/android/hwui/DisplayList$Writer;" "u8" "(I)V" 2)
                (dex-invoke-direct this :self "path" "(Landroid/graphics/Path;)V"
                  (dex-iget-object o "Landroid/graphics/Outline;" "mPath" "Landroid/graphics/Path;")))
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "u8" "(I)V" 0)))
          (if (dex-if-nez (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "hasClipRect" "()Z"))
            (progn
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "u8" "(I)V" 1)
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
                (dex-int-to-float (dex-iget
                                    (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "clipRect"
                                      "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "left" "I")))
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
                (dex-int-to-float (dex-iget
                                    (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "clipRect"
                                      "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "top" "I")))
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
                (dex-int-to-float (dex-iget
                                    (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "clipRect"
                                      "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "right" "I")))
              (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
                (dex-int-to-float (dex-iget
                                    (dex-invoke-virtual n "Landroid/graphics/RenderNode;" "clipRect"
                                      "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "bottom" "I"))))
            (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
              "Lsnx/android/hwui/DisplayList$Writer;" "u8" "(I)V" 0))
          (java-for-each (b "Ljava/util/List;"
                           (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "bitmaps"
                             "()Ljava/util/List;") :as "Landroid/graphics/Bitmap;")
            (dex-invoke-direct this :self "bitmap" "(Landroid/graphics/Bitmap;)V" b))
          (let ((segments (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "segmentCount" "()I")))
            (let* ((i 0))
              (java-loop ((dex-if-lt i segments) (setq i (dex-add-int i 1)))
                (let ((s (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "segment" "(I)[B" i)))
                  (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
                    "Lsnx/android/hwui/DisplayList$Writer;" "bytes" "([BII)V" s 0 (dex-array-length s))
                  (when (dex-if-lt i (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "childCount"
                                       "()I"))
                    (dex-invoke-direct this :self "node" "(Landroid/graphics/RenderNode;)V"
                      (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "child"
                        "(I)Landroid/graphics/RenderNode;" i))))))
            (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
              "Lsnx/android/hwui/DisplayList$Writer;" "u8" "(I)V"
              (dex-sget-byte "Lsnx/android/hwui/DisplayList;" "NODE_END" "B")))))))
  (:method "bitmap" "(Landroid/graphics/Bitmap;)V" (b) (:private)
    (when (dex-if-nez (dex-invoke-virtual (java-field "bitmaps" "Ljava/util/ArrayList;")
                        "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" b))
      (java-return))
    (let ((d (dex-invoke-virtual b "Landroid/graphics/Bitmap;" "drawingOrNull"
               "()Lsnx/android/hwui/DisplayList;")))
      (let ((ops 0))
        (when (and
                (dex-if-nez d)
                (not (dex-if-nez (dex-invoke-virtual d "Lsnx/android/hwui/DisplayList;" "isEmpty" "()Z"))))
          (progn
            (dex-invoke-virtual d "Lsnx/android/hwui/DisplayList;" "finish" "()V")
            (java-for-each (inner "Ljava/util/List;"
                             (dex-invoke-virtual d "Lsnx/android/hwui/DisplayList;" "bitmaps"
                               "()Ljava/util/List;") :as "Landroid/graphics/Bitmap;")
              (dex-invoke-direct this :self "bitmap" "(Landroid/graphics/Bitmap;)V" inner))
            (let ((f (java-new :self "(II)V"
                       (dex-invoke-virtual b "Landroid/graphics/Bitmap;" "getWidth" "()I")
                       (dex-invoke-virtual b "Landroid/graphics/Bitmap;" "getHeight" "()I"))))
              (dex-invoke-direct f :self "list" "(Lsnx/android/hwui/DisplayList;)V" d)
              (let* ((i 0))
                (java-loop ((dex-if-lt i (dex-invoke-virtual
                                           (dex-iget-object f :self "bitmaps" "Ljava/util/ArrayList;")
                                           "Ljava/util/ArrayList;" "size" "()I"))
                            (setq i (dex-add-int i 1)))
                  (when (dex-if-nez (dex-invoke-virtual (java-field "bitmaps" "Ljava/util/ArrayList;")
                                      "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z"
                                      (dex-check-cast "Landroid/graphics/Bitmap;"
                                        (dex-invoke-virtual
                                          (dex-iget-object f :self "bitmaps" "Ljava/util/ArrayList;")
                                          "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))
                    (return-from continue))
                  (dex-invoke-virtual (java-field "bitmaps" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "add" "(Ljava/lang/Object;)Z"
                    (dex-check-cast "Landroid/graphics/Bitmap;"
                      (dex-invoke-virtual (dex-iget-object f :self "bitmaps" "Ljava/util/ArrayList;")
                        "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)))
                  (dex-invoke-virtual (java-field "drawings" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "add" "(Ljava/lang/Object;)Z"
                    (dex-check-cast "[B" (dex-invoke-virtual
                                           (dex-iget-object f :self "drawings" "Ljava/util/ArrayList;")
                                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)))
                  (dex-invoke-virtual (java-field "uploads" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "add" "(Ljava/lang/Object;)Z"
                    (dex-check-cast "[I" (dex-invoke-virtual
                                           (dex-iget-object f :self "uploads" "Ljava/util/ArrayList;")
                                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)))))
              (setq ops (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([BI)[B"
                          (dex-invoke-virtual
                            (dex-iget-object f :self "w" "Lsnx/android/hwui/DisplayList$Writer;")
                            "Lsnx/android/hwui/DisplayList$Writer;" "array" "()[B")
                          (dex-invoke-virtual
                            (dex-iget-object f :self "w" "Lsnx/android/hwui/DisplayList$Writer;")
                            "Lsnx/android/hwui/DisplayList$Writer;" "size" "()I")))
              (dex-invoke-virtual d "Lsnx/android/hwui/DisplayList;" "clear" "()V"))))
        (dex-invoke-virtual (java-field "bitmaps" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
          "(Ljava/lang/Object;)Z" b)
        (dex-invoke-virtual (java-field "drawings" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
          "(Ljava/lang/Object;)Z" ops)
        (dex-invoke-virtual (java-field "uploads" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
          "(Ljava/lang/Object;)Z" (dex-invoke-virtual b "Landroid/graphics/Bitmap;" "takePixels" "()[I")))))
  (:method "list" "(Lsnx/android/hwui/DisplayList;)V" (list) (:private)
    (java-for-each (b "Ljava/util/List;"
                     (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "bitmaps" "()Ljava/util/List;")
                     :as "Landroid/graphics/Bitmap;")
      (dex-invoke-direct this :self "bitmap" "(Landroid/graphics/Bitmap;)V" b))
    (let ((segments (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "segmentCount" "()I")))
      (let* ((i 0))
        (java-loop ((dex-if-lt i segments) (setq i (dex-add-int i 1)))
          (let ((s (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "segment" "(I)[B" i)))
            (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
              "Lsnx/android/hwui/DisplayList$Writer;" "bytes" "([BII)V" s 0 (dex-array-length s))
            (when (dex-if-lt i (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "childCount" "()I"))
              (dex-invoke-direct this :self "node" "(Landroid/graphics/RenderNode;)V"
                (dex-invoke-virtual list "Lsnx/android/hwui/DisplayList;" "child"
                  "(I)Landroid/graphics/RenderNode;" i))))))))
  (:method "drawings" "()Ljava/util/List;" () (:public)
    (java-return (java-field "drawings" "Ljava/util/ArrayList;")))
  (:method "uploads" "()Ljava/util/List;" () (:public)
    (java-return (java-field "uploads" "Ljava/util/ArrayList;")))
  (:method "path" "(Landroid/graphics/Path;)V" (p) (:private)
    (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
      "Lsnx/android/hwui/DisplayList$Writer;" "u8" "(I)V"
      (dex-invoke-virtual
        (dex-invoke-virtual p "Landroid/graphics/Path;" "getFillType" "()Landroid/graphics/Path$FillType;")
        "Landroid/graphics/Path$FillType;" "ordinal" "()I"))
    (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
      "Lsnx/android/hwui/DisplayList$Writer;" "i32" "(I)V"
      (dex-invoke-virtual p "Landroid/graphics/Path;" "verbCount" "()I"))
    (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
      "Lsnx/android/hwui/DisplayList$Writer;" "i32" "(I)V"
      (dex-invoke-virtual p "Landroid/graphics/Path;" "pointCount" "()I"))
    (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
      "Lsnx/android/hwui/DisplayList$Writer;" "bytes" "([BII)V"
      (dex-invoke-virtual p "Landroid/graphics/Path;" "verbs" "()[B") 0
      (dex-invoke-virtual p "Landroid/graphics/Path;" "verbCount" "()I"))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual p "Landroid/graphics/Path;" "pointCount" "()I"))
                  (setq i (dex-add-int i 1)))
        (dex-invoke-virtual (java-field "w" "Lsnx/android/hwui/DisplayList$Writer;")
          "Lsnx/android/hwui/DisplayList$Writer;" "f32" "(F)V"
          (dex-aget (dex-invoke-virtual p "Landroid/graphics/Path;" "points" "()[F") i))))))
(java-class "Lsnx/android/ui/Host;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/ui/Host.java")
  (:field "roots" "Ljava/util/ArrayList;" (:private :static :final))
  (:field "nodes" "Ljava/util/HashMap;" (:private :static :final))
  (:field "frames" "J" (:private :static))
  (:field "TRACE" "Z" (:private :static :final))
  (:field "touched" "Landroid/view/ViewRootImpl;" (:private :static))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "attach" "(Landroid/view/ViewRootImpl;)V" (root) (:public :static :synchronized)
    (let ((at (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                "Ljava/util/ArrayList;" "size" "()I")))
      (let ((a (dex-invoke-virtual root "Landroid/view/ViewRootImpl;" "getWindowAttributes"
                 "()Landroid/view/WindowManager$LayoutParams;")))
        (when (and
                (and
                  (dex-if-nez a)
                  (dex-if-eq (dex-iget a "Landroid/view/WindowManager$LayoutParams;" "type" "I")
                    (dex-sget "Landroid/view/WindowManager$LayoutParams;" "TYPE_BASE_APPLICATION" "I")))
                (dex-if-nez (dex-iget-object a "Landroid/view/WindowManager$LayoutParams;" "token"
                              "Landroid/os/IBinder;")))
          (let* ((i 0))
            (java-loop ((and
                          (dex-if-lt i (dex-invoke-virtual
                                         (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                                         "Ljava/util/ArrayList;" "size" "()I"))
                          (dex-if-eq at (dex-invoke-virtual
                                          (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                                          "Ljava/util/ArrayList;" "size" "()I")))
                        (setq i (dex-add-int i 1)))
              (let ((b (dex-invoke-virtual
                         (dex-check-cast "Landroid/view/ViewRootImpl;"
                           (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
                         "Landroid/view/ViewRootImpl;" "getWindowAttributes"
                         "()Landroid/view/WindowManager$LayoutParams;")))
                (when (and
                        (dex-if-nez b)
                        (dex-if-eq
                          (dex-iget-object b "Landroid/view/WindowManager$LayoutParams;" "token"
                            "Landroid/os/IBinder;")
                          (dex-iget-object a "Landroid/view/WindowManager$LayoutParams;" "token"
                            "Landroid/os/IBinder;")))
                  (setq at i))))))
        (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "add" "(ILjava/lang/Object;)V" at root)
        (when (dex-if-nez (dex-sget-boolean :self "TRACE" "Z"))
          (dex-invoke-static "Landroid/util/Log;" "d" "(Ljava/lang/String;Ljava/lang/String;)I"
            (dex-const-string "snx")
            (java-string "window " ("Ljava/lang/Object;" root) " attached, "
              ("I" (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                     "Ljava/util/ArrayList;" "size" "()I")) " now"))))))
  (:method "detach" "(Landroid/view/ViewRootImpl;)V" (root) (:public :static)
    (let ((drew 0))
      (let ((%monitor-1 (dex-const-class :self)))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (progn
            (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
              "Ljava/util/ArrayList;" "remove" "(Ljava/lang/Object;)Z" root)
            (setq drew (b2i (dex-if-nez (dex-check-cast "Landroid/graphics/RenderNode;"
                                          (dex-invoke-virtual
                                            (dex-sget-object :self "nodes" "Ljava/util/HashMap;")
                                            "Ljava/util/HashMap;" "remove"
                                            "(Ljava/lang/Object;)Ljava/lang/Object;" root)))))
            (when (dex-if-nez (dex-sget-boolean :self "TRACE" "Z"))
              (dex-invoke-static "Landroid/util/Log;" "d" "(Ljava/lang/String;Ljava/lang/String;)I"
                (dex-const-string "snx")
                (java-string "window " ("Ljava/lang/Object;" root) " detached, "
                  ("I" (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "size" "()I")) " left"))))
          (dex-monitor-exit %monitor-1)))
      (when (dex-if-nez drew) (dex-invoke-static :self "present" "()V"))))
  (:method "resize" "(II)V" (width height) (:public :static)
    (when (dex-if-ne (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")
            (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
      (progn
        (dex-invoke-virtual
          (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
            (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
          "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-static :self "lambda$resize$0" "(II)V") width height))
        (java-return)))
    (let ((all 0))
      (let ((%monitor-1 (dex-const-class :self)))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (setq all (dex-check-cast "[Landroid/view/ViewRootImpl;"
                      (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                        "Ljava/util/ArrayList;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                        (dex-new-array "[Landroid/view/ViewRootImpl;" 0))))
          (dex-monitor-exit %monitor-1)))
      (java-for-each (r "[Landroid/view/ViewRootImpl;" all)
        (dex-invoke-virtual r "Landroid/view/ViewRootImpl;" "resize" "(II)V" width height))))
  (:method "touchTarget" "(FFILjava/util/List;)Landroid/view/ViewRootImpl;" (x y action outside)
      (:public :static)
    (let ((%monitor-1 (dex-const-class :self)))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (and
                  (and
                    (dex-if-ne action (dex-sget "Landroid/view/MotionEvent;" "ACTION_DOWN" "I"))
                    (dex-if-nez (dex-sget-object :self "touched" "Landroid/view/ViewRootImpl;")))
                  (dex-if-nez (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                                "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z"
                                (dex-sget-object :self "touched" "Landroid/view/ViewRootImpl;"))))
            (java-return (dex-sget-object :self "touched" "Landroid/view/ViewRootImpl;")))
          (dex-sput-object :self "touched" "Landroid/view/ViewRootImpl;" 0)
          (let* ((i (dex-sub-int
                      (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                        "Ljava/util/ArrayList;" "size" "()I") 1)))
            (java-loop ((and
                          (dex-if-gez i)
                          (dex-if-eqz (dex-sget-object :self "touched" "Landroid/view/ViewRootImpl;")))
                        (setq i (dex-sub-int i 1)))
              (let ((r (dex-check-cast "Landroid/view/ViewRootImpl;"
                         (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))
                (let ((flags (dex-invoke-virtual r "Landroid/view/ViewRootImpl;" "windowFlags" "()I")))
                  (let ((takes (b2i (dex-if-eqz (dex-and-int flags (dex-sget
                                                                     "Landroid/view/WindowManager$LayoutParams;"
                                                                     "FLAG_NOT_TOUCHABLE" "I"))))))
                    (let ((modal (b2i (dex-if-eqz (dex-and-int flags (dex-or-int
                                                                       (dex-sget
                                                                         "Landroid/view/WindowManager$LayoutParams;"
                                                                         "FLAG_NOT_FOCUSABLE" "I")
                                                                       (dex-sget
                                                                         "Landroid/view/WindowManager$LayoutParams;"
                                                                         "FLAG_NOT_TOUCH_MODAL" "I")))))))
                      (if (and
                            (dex-if-nez takes)
                            (or
                              (dex-if-nez (dex-invoke-virtual r "Landroid/view/ViewRootImpl;" "frameContains"
                                            "(FF)Z" x y))
                              (dex-if-nez modal)))
                        (dex-sput-object :self "touched" "Landroid/view/ViewRootImpl;" r)
                        (when (and
                                (dex-if-eq action (dex-sget "Landroid/view/MotionEvent;" "ACTION_DOWN" "I"))
                                (dex-if-nez (dex-and-int flags (dex-sget
                                                                 "Landroid/view/WindowManager$LayoutParams;"
                                                                 "FLAG_WATCH_OUTSIDE_TOUCH" "I"))))
                          (dex-invoke-interface outside "Ljava/util/List;" "add" "(Ljava/lang/Object;)Z" r)))))))))
          (java-return (dex-sget-object :self "touched" "Landroid/view/ViewRootImpl;")))
        (dex-monitor-exit %monitor-1))))
  (:method "keyTarget" "()Landroid/view/ViewRootImpl;" () (:public :static :synchronized)
    (let* ((i (dex-sub-int
                (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                  "Ljava/util/ArrayList;" "size" "()I") 1)))
      (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
        (when (dex-if-eqz (dex-and-int
                            (dex-invoke-virtual
                              (dex-check-cast "Landroid/view/ViewRootImpl;"
                                (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                                  "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
                              "Landroid/view/ViewRootImpl;" "windowFlags" "()I")
                            (dex-sget "Landroid/view/WindowManager$LayoutParams;" "FLAG_NOT_FOCUSABLE" "I")))
          (java-return (dex-check-cast "Landroid/view/ViewRootImpl;"
                         (dex-invoke-virtual (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))))
    (java-return 0))
  (:method "touch" "(Landroid/view/MotionEvent;)V" (e) (:static)
    (let ((outside (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((root (dex-invoke-static :self "touchTarget" "(FFILjava/util/List;)Landroid/view/ViewRootImpl;"
                    (dex-invoke-virtual e "Landroid/view/MotionEvent;" "getX" "()F")
                    (dex-invoke-virtual e "Landroid/view/MotionEvent;" "getY" "()F")
                    (dex-invoke-virtual e "Landroid/view/MotionEvent;" "getActionMasked" "()I") outside)))
        (java-for-each (r "Ljava/util/ArrayList;" outside :as "Landroid/view/ViewRootImpl;"
                         :by dex-invoke-virtual)
          (let ((o (dex-invoke-static "Landroid/view/MotionEvent;" "obtain"
                     "(Landroid/view/MotionEvent;)Landroid/view/MotionEvent;" e)))
            (dex-invoke-virtual o "Landroid/view/MotionEvent;" "setAction" "(I)V"
              (dex-sget "Landroid/view/MotionEvent;" "ACTION_OUTSIDE" "I"))
            (dex-invoke-virtual r "Landroid/view/ViewRootImpl;" "dispatchInputEvent"
              "(Landroid/view/InputEvent;)Z" o)))
        (when (dex-if-nez root)
          (dex-invoke-virtual root "Landroid/view/ViewRootImpl;" "dispatchInputEvent"
            "(Landroid/view/InputEvent;)Z" e)))))
  (:method "frames" "()J" () (:public :static) (java-return (dex-sget-wide :self "frames" "J")))
  (:method "draw" "(Landroid/view/ViewRootImpl;Landroid/graphics/RenderNode;)V" (root node) (:public :static)
    (let ((%monitor-1 (dex-const-class :self)))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-check-cast "Landroid/graphics/RenderNode;"
          (dex-invoke-virtual (dex-sget-object :self "nodes" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
            "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" root node))
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-static :self "present" "()V"))
  (:method "refresh" "()V" () (:static) (dex-invoke-static :self "present" "()V"))
  (:method "present" "()V" () (:private :static)
    (let ((frame 0))
      (let ((%monitor-1 (dex-const-class :self)))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (let ((list (java-new "Ljava/util/ArrayList;" "()V")))
            (let ((width 0))
              (let ((height 0))
                (java-for-each (r "Ljava/util/ArrayList;"
                                 (dex-sget-object :self "roots" "Ljava/util/ArrayList;")
                                 :as "Landroid/view/ViewRootImpl;" :by dex-invoke-virtual)
                  (let ((n (dex-check-cast "Landroid/graphics/RenderNode;"
                             (dex-invoke-virtual (dex-sget-object :self "nodes" "Ljava/util/HashMap;")
                               "Ljava/util/HashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" r))))
                    (when (dex-if-eqz n) (return-from continue))
                    (dex-invoke-virtual list "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" n)
                    (setq width (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" width
                                  (dex-invoke-virtual r "Landroid/view/ViewRootImpl;" "width" "()I")))
                    (setq height (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" height
                                   (dex-invoke-virtual r "Landroid/view/ViewRootImpl;" "height" "()I")))))
                (when (dex-if-nez (dex-invoke-virtual list "Ljava/util/ArrayList;" "isEmpty" "()Z"))
                  (java-return))
                (setq frame (dex-invoke-static "Lsnx/android/ui/Frame;" "flatten"
                              "(Ljava/util/List;II)Lsnx/android/ui/Frame;" list width height))
                (dex-sput-wide :self "frames" "J" (dex-add-long (dex-sget-wide :self "frames" "J") 1)))))
          (dex-monitor-exit %monitor-1)))
      (when (dex-if-nez (dex-sget-boolean :self "TRACE" "Z"))
        (dex-invoke-static "Landroid/util/Log;" "d" "(Ljava/lang/String;Ljava/lang/String;)I"
          (dex-const-string "snx")
          (java-string "frame " ("J" (dex-sget-wide :self "frames" "J")) ": "
            ("I" (dex-invoke-virtual frame "Lsnx/android/ui/Frame;" "size" "()I")) " bytes, "
            ("I" (dex-invoke-virtual frame "Lsnx/android/ui/Frame;" "nodes" "()I")) " nodes")))
      (dex-invoke-static "Lsnx/android/ui/Window;" "present" "(Lsnx/android/ui/Frame;)V" frame)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "roots" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-sput-object :self "nodes" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (dex-sput-boolean :self "TRACE" "Z"
      (dex-invoke-static "Ljava/lang/Boolean;" "getBoolean" "(Ljava/lang/String;)Z"
        (dex-const-string "snx.android.trace_frames"))))
  (:method "lambda$resize$0" "(II)V" (width height) (:private :static :synthetic)
    (dex-invoke-static :self "resize" "(II)V" width height)))
(java-class "Lsnx/android/ui/Window;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/android/ui/Window.java")
  (:field "open" "Z" (:private :static))
  (:field "failed" "Z" (:private :static))
  (:field "headless" "Z" (:private :static :final))
  (:field "events" "[F" (:private :static :final))
  (:field "downTime" "J" (:private :static))
  (:field "POLL_MS" "I" (:private :static :final) 4)
  (:field "tapFrames" "[J" (:private :static :final))
  (:field "tapPoints" "[[F" (:private :static :final))
  (:field "frames" "J" (:private :static))
  (:field "keyFrames" "[J" (:private :static :final))
  (:field "keyPace" "I" (:private :static :final))
  (:field "keyTexts" "[Ljava/lang/String;" (:private :static :final))
  (:field "appFrames" "Z" (:private :static :volatile))
  (:field "lastPresent" "J" (:private :static :volatile))
  (:field "refreshing" "Ljava/util/concurrent/atomic/AtomicBoolean;" (:private :static :final))
  (:todo "nativeAppPresents" "()J" () (:private :static :native))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "present" "(Lsnx/android/ui/Frame;)V" (frame) (:static :synchronized)
    (when (or
            (dex-if-nez (dex-sget-boolean :self "headless" "Z"))
            (dex-if-nez (dex-sget-boolean :self "failed" "Z")))
      (java-return))
    (dex-try
      (progn
        (when (not (dex-if-nez (dex-sget-boolean :self "open" "Z")))
          (progn
            (dex-sput-boolean :self "open" "Z"
              (dex-invoke-static :self "nativeOpen" "(IILjava/lang/String;)Z"
                (dex-iget frame "Lsnx/android/ui/Frame;" "width" "I")
                (dex-iget frame "Lsnx/android/ui/Frame;" "height" "I")
                (dex-invoke-static "Lsnx/android/Main;" "processName" "()Ljava/lang/String;")))
            (when (not (dex-if-nez (dex-sget-boolean :self "open" "Z")))
              (progn
                (dex-sput-boolean :self "failed" "Z" 1)
                (dex-invoke-static "Landroid/util/Log;" "w" "(Ljava/lang/String;Ljava/lang/String;)I"
                  (dex-const-string "snx") (dex-const-string "no Vulkan renderer: running headless"))
                (java-return)))
            (when (dex-if-nez (dex-invoke-static :self "nativeHasWindow" "()Z"))
              (dex-invoke-virtual
                (dex-invoke-virtual
                  (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")
                  "Landroid/os/Looper;" "getQueue" "()Landroid/os/MessageQueue;") "Landroid/os/MessageQueue;"
                "setWaiter" "(Landroid/os/MessageQueue$Waiter;)V"
                (java-new "Lsnx/android/ui/Window$Pump;" "()V")))))
        (let ((bitmaps (dex-invoke-virtual frame "Lsnx/android/ui/Frame;" "bitmaps" "()Ljava/util/List;")))
          (let ((n (dex-invoke-interface bitmaps "Ljava/util/List;" "size" "()I")))
            (let ((info (dex-new-array "[I" (dex-mul-int 3 n))))
              (let* ((i 0))
                (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
                  (let ((b (dex-check-cast "Landroid/graphics/Bitmap;"
                             (dex-invoke-interface bitmaps "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" i))))
                    (let* ((%array-3 info) (%index-4 (dex-mul-int 3 i)))
                      (dex-aput %array-3 %index-4
                        (dex-invoke-virtual b "Landroid/graphics/Bitmap;" "id" "()I")))
                    (let* ((%array-5 info) (%index-6 (dex-add-int (dex-mul-int 3 i) 1)))
                      (dex-aput %array-5 %index-6
                        (dex-invoke-virtual b "Landroid/graphics/Bitmap;" "getWidth" "()I")))
                    (let* ((%array-7 info) (%index-8 (dex-add-int (dex-mul-int 3 i) 2)))
                      (dex-aput %array-7 %index-8
                        (dex-invoke-virtual b "Landroid/graphics/Bitmap;" "getHeight" "()I"))))))
              (dex-invoke-static :self "nativePresent" "(II[BI[I[[I[[B[I)V"
                (dex-iget frame "Lsnx/android/ui/Frame;" "width" "I")
                (dex-iget frame "Lsnx/android/ui/Frame;" "height" "I")
                (dex-invoke-virtual frame "Lsnx/android/ui/Frame;" "bytes" "()[B")
                (dex-invoke-virtual frame "Lsnx/android/ui/Frame;" "size" "()I") info
                (dex-check-cast "[[I" (dex-invoke-interface
                                        (dex-invoke-virtual frame "Lsnx/android/ui/Frame;" "uploads"
                                          "()Ljava/util/List;") "Ljava/util/List;" "toArray"
                                        "([Ljava/lang/Object;)[Ljava/lang/Object;" (dex-new-array "[[I" 0)))
                (dex-check-cast "[[B" (dex-invoke-interface
                                        (dex-invoke-virtual frame "Lsnx/android/ui/Frame;" "drawings"
                                          "()Ljava/util/List;") "Ljava/util/List;" "toArray"
                                        "([Ljava/lang/Object;)[Ljava/lang/Object;" (dex-new-array "[[B" 0)))
                (dex-invoke-static "Landroid/graphics/Bitmap;" "takeFreed" "()[I"))
              (dex-sput-wide :self "lastPresent" "J"
                (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J"))
              (when (not (dex-if-nez (dex-sget-boolean :self "appFrames" "Z")))
                (progn
                  (dex-invoke-static :self "script" "(J)V"
                    (let* ((%old-10 (dex-sget-wide :self "frames" "J")) (%new-11 (dex-add-long %old-10 1)))
                      (dex-sput-wide :self "frames" "J" %new-11)
                      %new-11))
                  (dex-invoke-static :self "scriptKeys" "(J)V" (dex-sget-wide :self "frames" "J"))))))))
      (:catch ("Ljava/lang/UnsatisfiedLinkError;") e
        (dex-sput-boolean :self "failed" "Z" 1)
        (dex-invoke-static "Landroid/util/Log;" "w" "(Ljava/lang/String;Ljava/lang/String;)I"
          (dex-const-string "snx") (dex-const-string "no renderer in this runtime: running headless")))))
  (:method "rotate" "(II)V" (width height) (:public :static)
    (let ((%monitor-1 (dex-const-class :self)))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (when (dex-if-nez (dex-sget-boolean :self "open" "Z"))
          (dex-invoke-static :self "nativeResize" "(II)V" width height))
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-static "Lsnx/android/Device;" "resize" "(II)V" width height)
    (dex-invoke-static "Lsnx/android/ui/Host;" "resize" "(II)V" width height))
  (:method "script" "(J)V" (frame) (:private :static)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length (dex-sget-object :self "tapFrames" "[J")))
                  (setq i (dex-add-int i 1)))
        (let ((action (if (dex-if-eqz (dex-cmp-long frame (dex-aget-wide
                                                            (dex-sget-object :self "tapFrames" "[J") i)))
                        (dex-sget "Landroid/view/MotionEvent;" "ACTION_DOWN" "I")
                        (if (dex-if-eqz (dex-cmp-long frame (dex-add-long
                                                              (dex-aget-wide
                                                                (dex-sget-object :self "tapFrames" "[J") i)
                                                              (dex-int-to-long 3))))
                          (dex-sget "Landroid/view/MotionEvent;" "ACTION_UP" "I")
                          -1))))
          (when (dex-if-ltz action) (return-from continue))
          (let ((x (dex-aget (dex-aget-object (dex-sget-object :self "tapPoints" "[[F") i) 0)))
            (let ((y (dex-aget (dex-aget-object (dex-sget-object :self "tapPoints" "[[F") i) 1)))
              (dex-invoke-virtual
                (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                  (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
                "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
                (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                  (:invoke-static :self "lambda$script$0" "(IFF)V") action x y))))))))
  (:method "keyOf" "(C)[I" (c) (:static)
    (when (dex-if-eq c 10)
      (java-return (java-array "[I" (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_ENTER" "I") 0)))
    (java-for-each (meta "[I" (java-array "[I" 0 (dex-sget "Landroid/view/KeyEvent;" "META_SHIFT_ON" "I")))
      (let* ((code 1))
        (java-loop ((dex-if-lt code 300) (setq code (dex-add-int code 1)))
          (when (dex-if-eq
                  (dex-invoke-virtual
                    (java-new "Landroid/view/KeyEvent;" "(JJIIII)V" (dex-int-to-long 0) (dex-int-to-long 0)
                      (dex-sget "Landroid/view/KeyEvent;" "ACTION_DOWN" "I") code 0 meta)
                    "Landroid/view/KeyEvent;" "getUnicodeChar" "()I") c)
            (java-return (java-array "[I" code meta))))))
    (java-return 0))
  (:method "scriptKeys" "(J)V" (frame) (:private :static)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length (dex-sget-object :self "keyFrames" "[J")))
                  (setq i (dex-add-int i 1)))
        (let ((k (dex-sub-long frame (dex-aget-wide (dex-sget-object :self "keyFrames" "[J") i))))
          (when (or
                  (or
                    (dex-if-ltz (dex-cmp-long k (dex-int-to-long 0)))
                    (dex-if-nez (dex-cmp-long
                                  (dex-rem-long k (dex-int-to-long (dex-sget :self "keyPace" "I")))
                                  (dex-int-to-long 0))))
                  (dex-if-gez (dex-cmp-long (dex-div-long k (dex-int-to-long (dex-sget :self "keyPace" "I")))
                                (dex-int-to-long (dex-invoke-virtual
                                                   (dex-aget-object
                                                     (dex-sget-object :self "keyTexts" "[Ljava/lang/String;")
                                                     i) "Ljava/lang/String;" "length" "()I")))))
            (return-from continue))
          (let ((c (dex-invoke-virtual
                     (dex-aget-object (dex-sget-object :self "keyTexts" "[Ljava/lang/String;") i)
                     "Ljava/lang/String;" "charAt" "(I)C"
                     (dex-long-to-int (dex-div-long k (dex-int-to-long (dex-sget :self "keyPace" "I")))))))
            (dex-invoke-virtual
              (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
              "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
              (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                (:invoke-static :self "lambda$scriptKeys$1" "(C)V") c)))))))
  (:method "poll" "()V" () (:static)
    (let ((n (dex-invoke-static :self "nativePoll" "([F)I" (dex-sget-object :self "events" "[F"))))
      (let* ((i 0))
        (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
          (let ((o (dex-mul-int 8 i)))
            (let ((kind (dex-float-to-int (dex-aget (dex-sget-object :self "events" "[F") o))))
              (let ((action (dex-float-to-int (dex-aget (dex-sget-object :self "events" "[F")
                                                (dex-add-int o 1)))))
                (let ((root (dex-invoke-static "Lsnx/android/ui/Host;" "keyTarget"
                              "()Landroid/view/ViewRootImpl;")))
                  (let ((now (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")))
                    (block break-3
                      (let ((%switch-4 kind))
                        (tagbody
                          (dex-sparse-switch %switch-4 ((1) case-5) ((2) case-6) ((3) case-7) ((4) case-8)
                            (:default case-9))
                          case-5
                          (let ((a (if (dex-if-eqz action)
                                     (dex-sget "Landroid/view/MotionEvent;" "ACTION_DOWN" "I")
                                     (if (dex-if-eq action 1)
                                       (dex-sget "Landroid/view/MotionEvent;" "ACTION_UP" "I")
                                       (dex-sget "Landroid/view/MotionEvent;" "ACTION_MOVE" "I")))))
                            (when (dex-if-eq a (dex-sget "Landroid/view/MotionEvent;" "ACTION_DOWN" "I"))
                              (dex-sput-wide :self "downTime" "J" now))
                            (let ((e (dex-invoke-static "Landroid/view/MotionEvent;" "obtain"
                                       "(JJIFFI)Landroid/view/MotionEvent;"
                                       (dex-sget-wide :self "downTime" "J") now a
                                       (dex-aget (dex-sget-object :self "events" "[F") (dex-add-int o 2))
                                       (dex-aget (dex-sget-object :self "events" "[F") (dex-add-int o 3)) 0)))
                              (dex-invoke-virtual e "Landroid/view/MotionEvent;" "setSource" "(I)V"
                                (dex-sget "Landroid/view/InputDevice;" "SOURCE_TOUCHSCREEN" "I"))
                              (dex-invoke-static "Lsnx/android/ui/Host;" "touch"
                                "(Landroid/view/MotionEvent;)V" e)))
                          (return-from break-3)
                          case-6
                          (when (or (dex-if-eqz root) (dex-if-gt action 1)) (return-from break-3))
                          (let ((code (dex-invoke-static :self "keyCode" "(I)I"
                                        (dex-float-to-int (dex-aget (dex-sget-object :self "events" "[F")
                                                            (dex-add-int o 4))))))
                            (when (dex-if-eq code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_UNKNOWN" "I"))
                              (return-from break-3))
                            (let ((meta (dex-invoke-static :self "meta" "(I)I"
                                          (dex-float-to-int (dex-aget (dex-sget-object :self "events" "[F")
                                                              (dex-add-int o 5))))))
                              (dex-invoke-virtual root "Landroid/view/ViewRootImpl;" "dispatchInputEvent"
                                "(Landroid/view/InputEvent;)Z"
                                (java-new "Landroid/view/KeyEvent;" "(JJIIII)V" now now
                                  (if (dex-if-eqz action)
                                    (dex-sget "Landroid/view/KeyEvent;" "ACTION_DOWN" "I")
                                    (dex-sget "Landroid/view/KeyEvent;" "ACTION_UP" "I")) code 0 meta))))
                          (return-from break-3)
                          case-7
                          (let ((w (dex-float-to-int (dex-aget (dex-sget-object :self "events" "[F")
                                                       (dex-add-int o 2)))))
                            (let ((h (dex-float-to-int (dex-aget (dex-sget-object :self "events" "[F")
                                                         (dex-add-int o 3)))))
                              (dex-invoke-static "Lsnx/android/Device;" "resize" "(II)V" w h)
                              (dex-invoke-static "Lsnx/android/ui/Host;" "resize" "(II)V" w h)))
                          (return-from break-3)
                          case-8
                          (dex-invoke-static "Lsnx/android/app/Activities;" "finishAll" "()V")
                          (return-from break-3)
                          case-9
                          (return-from break-3)))))))))))))
  (:method "keyCode" "(I)I" (sdl) (:static)
    (when (and (dex-if-ge sdl 97) (dex-if-le sdl 122))
      (java-return (dex-add-int (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_A" "I") (dex-sub-int sdl 97))))
    (when (and (dex-if-ge sdl 48) (dex-if-le sdl 57))
      (java-return (dex-add-int (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_0" "I") (dex-sub-int sdl 48))))
    (java-return (block switch-1
                   (let ((%switch-2 sdl))
                     (tagbody
                       (dex-sparse-switch %switch-2 ((13) case-3) ((8) case-4) ((127) case-5) ((9) case-6)
                         ((27) case-7) ((32) case-8) ((45) case-9) ((61) case-10) ((91) case-11)
                         ((93) case-12) ((92) case-13) ((59) case-14) ((39) case-15) ((44) case-16)
                         ((46) case-17) ((47) case-18) ((96) case-19) ((1073741903) case-20)
                         ((1073741904) case-21) ((1073741905) case-22) ((1073741906) case-23)
                         ((1073741898) case-24) ((1073741901) case-25) ((1073741899) case-26)
                         ((1073741902) case-27) ((1073742049 1073742053) case-28)
                         ((1073742048 1073742052) case-29) (:default case-30))
                       case-3
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_ENTER" "I"))
                       case-4
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_DEL" "I"))
                       case-5
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_FORWARD_DEL" "I"))
                       case-6
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_TAB" "I"))
                       case-7
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_ESCAPE" "I"))
                       case-8
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_SPACE" "I"))
                       case-9
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_MINUS" "I"))
                       case-10
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_EQUALS" "I"))
                       case-11
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_LEFT_BRACKET" "I"))
                       case-12
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_RIGHT_BRACKET" "I"))
                       case-13
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_BACKSLASH" "I"))
                       case-14
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_SEMICOLON" "I"))
                       case-15
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_APOSTROPHE" "I"))
                       case-16
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_COMMA" "I"))
                       case-17
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_PERIOD" "I"))
                       case-18
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_SLASH" "I"))
                       case-19
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_GRAVE" "I"))
                       case-20
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_DPAD_RIGHT" "I"))
                       case-21
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_DPAD_LEFT" "I"))
                       case-22
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_DPAD_DOWN" "I"))
                       case-23
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_DPAD_UP" "I"))
                       case-24
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_MOVE_HOME" "I"))
                       case-25
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_MOVE_END" "I"))
                       case-26
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_PAGE_UP" "I"))
                       case-27
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_PAGE_DOWN" "I"))
                       case-28
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_SHIFT_LEFT" "I"))
                       case-29
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_CTRL_LEFT" "I"))
                       case-30
                       (return-from switch-1 (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_UNKNOWN" "I")))))))
  (:method "meta" "(I)I" (mod) (:static)
    (let ((m 0))
      (when (dex-if-nez (dex-and-int mod 3))
        (setq m (dex-or-int m (dex-sget "Landroid/view/KeyEvent;" "META_SHIFT_ON" "I"))))
      (when (dex-if-nez (dex-and-int mod 192))
        (setq m (dex-or-int m (dex-sget "Landroid/view/KeyEvent;" "META_CTRL_ON" "I"))))
      (when (dex-if-nez (dex-and-int mod 768))
        (setq m (dex-or-int m (dex-sget "Landroid/view/KeyEvent;" "META_ALT_ON" "I"))))
      (when (dex-if-nez (dex-and-int mod 8192))
        (setq m (dex-or-int m (dex-sget "Landroid/view/KeyEvent;" "META_CAPS_LOCK_ON" "I"))))
      (java-return m)))
  (:todo "nativeOpen" "(IILjava/lang/String;)Z" (width height title) (:private :static :native))
  (:todo "nativeHasWindow" "()Z" () (:private :static :native))
  (:todo "nativeResize" "(II)V" (width height) (:private :static :native))
  (:todo "nativePresent" "(II[BI[I[[I[[B[I)V" (width height list size info pixels drawings freed)
    (:private :static :native))
  (:todo "nativePoll" "([F)I" (events) (:private :static :native))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-boolean :self "headless" "Z"
      (dex-invoke-static "Ljava/lang/Boolean;" "getBoolean" "(Ljava/lang/String;)Z"
        (dex-const-string "snx.android.headless")))
    (dex-sput-object :self "events" "[F" (dex-new-array "[F" (dex-mul-int 8 64)))
    (dex-sput :self "keyPace" "I"
      (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 1
        (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
          (dex-invoke-static "Ljava/lang/System;" "getProperty"
            "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
            (dex-const-string "snx.android.key_frames") (dex-const-string "4")))))
    (dex-sput-object :self "refreshing" "Ljava/util/concurrent/atomic/AtomicBoolean;"
      (java-new "Ljava/util/concurrent/atomic/AtomicBoolean;" "()V"))
    (let ((keys (dex-invoke-static "Ljava/lang/System;" "getProperty" "(Ljava/lang/String;)Ljava/lang/String;"
                  (dex-const-string "snx.android.type"))))
      (let ((parts (if (and
                         (dex-if-nez keys)
                         (not (dex-if-nez (dex-invoke-virtual keys "Ljava/lang/String;" "isEmpty" "()Z"))))
                     (dex-invoke-virtual keys "Ljava/lang/String;" "split"
                       "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string "\\|"))
                     (dex-new-array "[Ljava/lang/String;" 0))))
        (dex-sput-object :self "keyFrames" "[J" (dex-new-array "[J" (dex-array-length parts)))
        (dex-sput-object :self "keyTexts" "[Ljava/lang/String;"
          (dex-new-array "[Ljava/lang/String;" (dex-array-length parts)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length parts)) (setq i (dex-add-int i 1)))
            (let ((colon (dex-invoke-virtual (dex-aget-object parts i) "Ljava/lang/String;" "indexOf" "(I)I"
                           58)))
              (let* ((%array-3 (dex-sget-object :self "keyFrames" "[J")) (%index-4 i))
                (dex-aput-wide %array-3 %index-4
                  (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;)J"
                    (dex-invoke-virtual (dex-aget-object parts i) "Ljava/lang/String;" "substring"
                      "(II)Ljava/lang/String;" 0 colon))))
              (let* ((%array-5 (dex-sget-object :self "keyTexts" "[Ljava/lang/String;")) (%index-6 i))
                (dex-aput-object %array-5 %index-6
                  (dex-invoke-virtual
                    (dex-invoke-virtual (dex-aget-object parts i) "Ljava/lang/String;" "substring"
                      "(I)Ljava/lang/String;" (dex-add-int colon 1)) "Ljava/lang/String;" "replace"
                    "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;"
                    (dex-const-string "\\n") (dex-const-string (dex-utf16 10))))))))))
    (let ((script (dex-invoke-static "Ljava/lang/System;" "getProperty"
                    "(Ljava/lang/String;)Ljava/lang/String;" (dex-const-string "snx.android.taps"))))
      (let ((items (if (and
                         (dex-if-nez script)
                         (not (dex-if-nez (dex-invoke-virtual script "Ljava/lang/String;" "isBlank" "()Z"))))
                     (dex-invoke-virtual
                       (dex-invoke-virtual script "Ljava/lang/String;" "trim" "()Ljava/lang/String;")
                       "Ljava/lang/String;" "split" "(Ljava/lang/String;)[Ljava/lang/String;"
                       (dex-const-string "\\s+"))
                     (dex-new-array "[Ljava/lang/String;" 0))))
        (dex-sput-object :self "tapFrames" "[J" (dex-new-array "[J" (dex-array-length items)))
        (dex-sput-object :self "tapPoints" "[[F" (dex-new-array "[[F" (dex-array-length items)))
        (let* ((i-2 0))
          (java-loop ((dex-if-lt i-2 (dex-array-length items)) (setq i-2 (dex-add-int i-2 1)))
            (let ((fx (dex-invoke-virtual (dex-aget-object items i-2) "Ljava/lang/String;" "split"
                        "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string ":"))))
              (let ((xy (dex-invoke-virtual (dex-aget-object fx 1) "Ljava/lang/String;" "split"
                          "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string ","))))
                (let* ((%array-10 (dex-sget-object :self "tapFrames" "[J")) (%index-11 i-2))
                  (dex-aput-wide %array-10 %index-11
                    (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;)J"
                      (dex-aget-object fx 0))))
                (let* ((%array-12 (dex-sget-object :self "tapPoints" "[[F")) (%index-13 i-2))
                  (dex-aput-object %array-12 %index-13
                    (java-array "[F"
                      (dex-invoke-static "Ljava/lang/Float;" "parseFloat" "(Ljava/lang/String;)F"
                        (dex-aget-object xy 0))
                      (dex-invoke-static "Ljava/lang/Float;" "parseFloat" "(Ljava/lang/String;)F"
                        (dex-aget-object xy 1)))))))))))
    (when (or
            (dex-if-gtz (dex-array-length (dex-sget-object :self "tapFrames" "[J")))
            (dex-if-gtz (dex-array-length (dex-sget-object :self "keyFrames" "[J"))))
      (let ((follower (java-new "Ljava/lang/Thread;" "(Ljava/lang/Runnable;Ljava/lang/String;)V"
                        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                          (:invoke-static :self "lambda$static$2" "()V")) (dex-const-string "snx-script"))))
        (dex-invoke-virtual follower "Ljava/lang/Thread;" "setDaemon" "(Z)V" 1)
        (dex-invoke-virtual follower "Ljava/lang/Thread;" "start" "()V")))
    (let ((end (dex-int-to-long 0)))
      (java-for-each (f "[J" (dex-sget-object :self "tapFrames" "[J"))
        (setq end (dex-invoke-static "Ljava/lang/Math;" "max" "(JJ)J" end (dex-add-long f (dex-int-to-long 3)))))
      (let* ((i-3 0))
        (java-loop ((dex-if-lt i-3 (dex-array-length (dex-sget-object :self "keyFrames" "[J")))
                    (setq i-3 (dex-add-int i-3 1)))
          (setq end (dex-invoke-static "Ljava/lang/Math;" "max" "(JJ)J" end
                      (dex-add-long (dex-aget-wide (dex-sget-object :self "keyFrames" "[J") i-3)
                        (dex-mul-long
                          (dex-mul-long 2 (dex-int-to-long (dex-add-int
                                                             (dex-invoke-virtual
                                                               (dex-aget-object
                                                                 (dex-sget-object :self "keyTexts"
                                                                   "[Ljava/lang/String;") i-3)
                                                               "Ljava/lang/String;" "length" "()I") 1)))
                          (dex-int-to-long (dex-sget :self "keyPace" "I"))))))))
      (let ((shots (dex-invoke-static "Ljava/lang/System;" "getProperty"
                     "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                     (dex-const-string "snx.android.shot_frames") (dex-const-string ""))))
        (java-for-each (f-2 "[Ljava/lang/String;"
                         (dex-invoke-virtual shots "Ljava/lang/String;" "split"
                           "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string ",")))
          (dex-try
            (setq end (dex-invoke-static "Ljava/lang/Math;" "max" "(JJ)J" end
                        (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;)J"
                          (dex-invoke-virtual f-2 "Ljava/lang/String;" "trim" "()Ljava/lang/String;"))))
            (:catch ("Ljava/lang/NumberFormatException;") e)))
        (let ((last end))
          (when (and
                  (dex-if-gtz (dex-cmp-long last (dex-int-to-long 0)))
                  (not (dex-if-nez (dex-sget-boolean :self "headless" "Z"))))
            (let ((refresher (java-new "Ljava/lang/Thread;" "(Ljava/lang/Runnable;Ljava/lang/String;)V"
                               (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                                 (:invoke-static :self "lambda$static$3" "(J)V") last)
                               (dex-const-string "snx-refresh"))))
              (dex-invoke-virtual refresher "Ljava/lang/Thread;" "setDaemon" "(Z)V" 1)
              (dex-invoke-virtual refresher "Ljava/lang/Thread;" "start" "()V")))))))
  (:method "lambda$script$0" "(IFF)V" (action x y) (:private :static :synthetic)
    (let ((now (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")))
      (when (dex-if-eq action (dex-sget "Landroid/view/MotionEvent;" "ACTION_DOWN" "I"))
        (dex-sput-wide :self "downTime" "J" now))
      (let ((e (dex-invoke-static "Landroid/view/MotionEvent;" "obtain" "(JJIFFI)Landroid/view/MotionEvent;"
                 (dex-sget-wide :self "downTime" "J") now action x y 0)))
        (dex-invoke-virtual e "Landroid/view/MotionEvent;" "setSource" "(I)V"
          (dex-sget "Landroid/view/InputDevice;" "SOURCE_TOUCHSCREEN" "I"))
        (dex-invoke-static "Lsnx/android/ui/Host;" "touch" "(Landroid/view/MotionEvent;)V" e))))
  (:method "lambda$scriptKeys$1" "(C)V" (c) (:private :static :synthetic)
    (let ((key (dex-invoke-static :self "keyOf" "(C)[I" c)))
      (let ((root (dex-invoke-static "Lsnx/android/ui/Host;" "keyTarget" "()Landroid/view/ViewRootImpl;")))
        (when (or (dex-if-eqz key) (dex-if-eqz root)) (java-return))
        (let ((now (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")))
          (dex-invoke-virtual root "Landroid/view/ViewRootImpl;" "dispatchInputEvent"
            "(Landroid/view/InputEvent;)Z"
            (java-new "Landroid/view/KeyEvent;" "(JJIIII)V" now now
              (dex-sget "Landroid/view/KeyEvent;" "ACTION_DOWN" "I") (dex-aget key 0) 0 (dex-aget key 1)))
          (dex-invoke-virtual root "Landroid/view/ViewRootImpl;" "dispatchInputEvent"
            "(Landroid/view/InputEvent;)Z"
            (java-new "Landroid/view/KeyEvent;" "(JJIIII)V" now now
              (dex-sget "Landroid/view/KeyEvent;" "ACTION_UP" "I") (dex-aget key 0) 0 (dex-aget key 1)))))))
  (:method "lambda$static$2" "()V" () (:private :static :synthetic)
    (let ((seen (dex-int-to-long 0)))
      (dex-try
        (java-loop (t)
          (let ((n 0))
            (dex-try
              (setq n (dex-invoke-static :self "nativeAppPresents" "()J"))
              (:catch ("Ljava/lang/UnsatisfiedLinkError;") e (setq n (dex-int-to-long 0))))
            (java-loop ((dex-if-ltz (dex-cmp-long seen n)))
              (dex-sput-boolean :self "appFrames" "Z" 1)
              (dex-invoke-static :self "script" "(J)V" (setq seen (dex-add-long seen 1)))
              (dex-invoke-static :self "scriptKeys" "(J)V" seen))
            (dex-invoke-static "Ljava/lang/Thread;" "sleep" "(J)V" (dex-int-to-long 2))))
        (:catch ("Ljava/lang/InterruptedException;") e-2))))
  (:method "lambda$static$4" "()V" () (:private :static :synthetic)
    (dex-invoke-virtual (dex-sget-object :self "refreshing" "Ljava/util/concurrent/atomic/AtomicBoolean;")
      "Ljava/util/concurrent/atomic/AtomicBoolean;" "set" "(Z)V" 0)
    (when (dex-if-gez (dex-cmp-long
                        (dex-sub-long (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")
                          (dex-sget-wide :self "lastPresent" "J")) (dex-int-to-long 16)))
      (dex-invoke-static "Lsnx/android/ui/Host;" "refresh" "()V")))
  (:method "lambda$static$3" "(J)V" (last) (:private :static :synthetic)
    (dex-try
      (java-loop ((dex-if-ltz (dex-cmp-long (dex-sget-wide :self "frames" "J") last)))
        (dex-invoke-static "Ljava/lang/Thread;" "sleep" "(J)V" (dex-int-to-long 16))
        (when (or
                (or
                  (or
                    (dex-if-nez (dex-sget-boolean :self "appFrames" "Z"))
                    (not (dex-if-nez (dex-sget-boolean :self "open" "Z"))))
                  (dex-if-ltz (dex-cmp-long
                                (dex-sub-long
                                  (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")
                                  (dex-sget-wide :self "lastPresent" "J")) (dex-int-to-long 16))))
                (not (dex-if-nez (dex-invoke-virtual
                                   (dex-sget-object :self "refreshing"
                                     "Ljava/util/concurrent/atomic/AtomicBoolean;")
                                   "Ljava/util/concurrent/atomic/AtomicBoolean;" "compareAndSet" "(ZZ)Z" 0 1))))
          (return-from continue))
        (dex-invoke-virtual
          (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
            (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
          "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-static :self "lambda$static$4" "()V"))))
      (:catch ("Ljava/lang/InterruptedException;") e))))
(java-class "Lsnx/android/ui/Window$Pump;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/MessageQueue$Waiter;")
    :access (:private :static :final) :source "snx/android/ui/Window.java" :outer "Lsnx/android/ui/Window;")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "await" "(Landroid/os/MessageQueue;J)V" (queue timeout) (:public)
    (let ((step (if (or
                      (dex-if-ltz (dex-cmp-long timeout (dex-int-to-long 0)))
                      (dex-if-gtz (dex-cmp-long timeout (dex-int-to-long (dex-sget "Lsnx/android/ui/Window;"
                                                                           "POLL_MS" "I")))))
                  (dex-int-to-long (dex-sget "Lsnx/android/ui/Window;" "POLL_MS" "I"))
                  timeout)))
      (when (dex-if-gtz (dex-cmp-long step (dex-int-to-long 0)))
        (dex-invoke-virtual queue "Landroid/os/MessageQueue;" "wait" "(J)V" step))
      (dex-invoke-static "Lsnx/android/ui/Window;" "poll" "()V")))
  (:method "wake" "(Landroid/os/MessageQueue;)V" (queue) (:public)
    (dex-invoke-virtual queue "Landroid/os/MessageQueue;" "notifyAll" "()V")))
(java-class "Lsnx/dalvik/AppClassLoader;"
  (:super "Ldalvik/system/PathClassLoader;" :access (:public :final) :source "snx/dalvik/AppClassLoader.java")
  (:field "apks" "Ljava/util/List;" (:private :static))
  (:method "<init>" "(Ljava/lang/ClassLoader;)V" (parent) (:public :constructor)
    (dex-invoke-direct this "Ldalvik/system/PathClassLoader;" "<init>"
      "(Ljava/lang/ClassLoader;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V" parent
      (dex-const-string "app") 0 0))
  (:method "findLibrary" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:public)
    (let ((file (java-new "Ljava/io/File;" "(Ljava/lang/String;Ljava/lang/String;)V"
                  (dex-invoke-static "Lsnx/android/Apk;" "libraryDir" "()Ljava/lang/String;")
                  (dex-invoke-static "Ljava/lang/System;" "mapLibraryName"
                    "(Ljava/lang/String;)Ljava/lang/String;" name))))
      (java-return (if (dex-if-nez (dex-invoke-virtual file "Ljava/io/File;" "isFile" "()Z"))
                     (dex-invoke-virtual file "Ljava/io/File;" "getPath" "()Ljava/lang/String;")
                     0))))
  (:method "getLdLibraryPath" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Lsnx/android/Apk;" "libraryDir" "()Ljava/lang/String;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "dalvik.system.PathClassLoader[DexPathList[[zip file \""
                   ("Ljava/lang/String;" (dex-invoke-static "Lsnx/android/Apk;" "path" "()Ljava/lang/String;"))
                   "\"],nativeLibraryDirectories=["
                   ("Ljava/lang/String;" (dex-invoke-static "Lsnx/android/Apk;" "libraryDir"
                                           "()Ljava/lang/String;")) "]]]")))
  (:method "apks" "()Ljava/util/List;" () (:private :static :synchronized)
    (when (dex-if-eqz (dex-sget-object :self "apks" "Ljava/util/List;"))
      (progn
        (dex-sput-object :self "apks" "Ljava/util/List;" (java-new "Ljava/util/ArrayList;" "()V"))
        (let ((paths (java-new "Ljava/util/ArrayList;" "()V")))
          (dex-invoke-interface paths "Ljava/util/List;" "add" "(Ljava/lang/Object;)Z"
            (dex-invoke-static "Lsnx/android/Apk;" "path" "()Ljava/lang/String;"))
          (let ((splits (dex-invoke-static "Lsnx/android/Apk;" "splitPaths" "()[Ljava/lang/String;")))
            (when (dex-if-nez splits)
              (dex-invoke-static "Ljava/util/Collections;" "addAll"
                "(Ljava/util/Collection;[Ljava/lang/Object;)Z" paths splits))
            (java-for-each (path "Ljava/util/List;" paths :as "Ljava/lang/String;")
              (dex-try
                (when (dex-if-nez path)
                  (dex-invoke-interface (dex-sget-object :self "apks" "Ljava/util/List;") "Ljava/util/List;"
                    "add" "(Ljava/lang/Object;)Z"
                    (java-new "Ljava/util/zip/ZipFile;" "(Ljava/lang/String;)V" path)))
                (:catch ("Ljava/io/IOException;") e
                  (dex-invoke-static "Landroid/util/Log;" "w" "(Ljava/lang/String;Ljava/lang/String;)I"
                    (dex-const-string "snx")
                    (java-string "the APK " ("Ljava/lang/String;" path) " is not readable for its resources: "
                      ("Ljava/lang/Object;" e))))))))))
    (java-return (dex-sget-object :self "apks" "Ljava/util/List;")))
  (:method "url" "(Ljava/util/zip/ZipFile;Ljava/lang/String;)Ljava/net/URL;" (apk name) (:private :static)
    (dex-try
      (java-return (dex-invoke-virtual
                     (java-new "Ljava/net/URI;" "(Ljava/lang/String;)V"
                       (java-string "jar:"
                         ("Ljava/lang/Object;" (dex-invoke-virtual
                                                 (java-new "Ljava/io/File;" "(Ljava/lang/String;)V"
                                                   (dex-invoke-virtual apk "Ljava/util/zip/ZipFile;" "getName"
                                                     "()Ljava/lang/String;")) "Ljava/io/File;" "toURI"
                                                 "()Ljava/net/URI;")) "!/" ("Ljava/lang/String;" name)))
                     "Ljava/net/URI;" "toURL" "()Ljava/net/URL;"))
      (:catch ("Ljava/net/URISyntaxException;" "Ljava/net/MalformedURLException;") e (java-return 0))))
  (:method "findResource" "(Ljava/lang/String;)Ljava/net/URL;" (name) (:protected)
    (java-for-each (apk "Ljava/util/List;" (dex-invoke-static :self "apks" "()Ljava/util/List;")
                     :as "Ljava/util/zip/ZipFile;")
      (let ((e (dex-invoke-virtual apk "Ljava/util/zip/ZipFile;" "getEntry"
                 "(Ljava/lang/String;)Ljava/util/zip/ZipEntry;" name)))
        (when (and
                (dex-if-nez e)
                (not (dex-if-nez (dex-invoke-virtual e "Ljava/util/zip/ZipEntry;" "isDirectory" "()Z"))))
          (java-return (dex-invoke-static :self "url"
                         "(Ljava/util/zip/ZipFile;Ljava/lang/String;)Ljava/net/URL;" apk name)))))
    (java-return 0))
  (:method "findResources" "(Ljava/lang/String;)Ljava/util/Enumeration;" (name) (:protected)
    (let ((found (java-new "Ljava/util/ArrayList;" "()V")))
      (java-for-each (apk "Ljava/util/List;" (dex-invoke-static :self "apks" "()Ljava/util/List;")
                       :as "Ljava/util/zip/ZipFile;")
        (let ((e (dex-invoke-virtual apk "Ljava/util/zip/ZipFile;" "getEntry"
                   "(Ljava/lang/String;)Ljava/util/zip/ZipEntry;" name)))
          (let ((u (if (and
                         (dex-if-nez e)
                         (not (dex-if-nez (dex-invoke-virtual e "Ljava/util/zip/ZipEntry;" "isDirectory" "()Z"))))
                     (dex-invoke-static :self "url"
                       "(Ljava/util/zip/ZipFile;Ljava/lang/String;)Ljava/net/URL;" apk name)
                     0)))
            (when (dex-if-nez u)
              (dex-invoke-interface found "Ljava/util/List;" "add" "(Ljava/lang/Object;)Z" u)))))
      (java-return (dex-invoke-static "Ljava/util/Collections;" "enumeration"
                     "(Ljava/util/Collection;)Ljava/util/Enumeration;" found))))
  (:method "findClass" "(Ljava/lang/String;)Ljava/lang/Class;" (name) (:protected)
    (let ((bytes (dex-invoke-static :self "translate" "(Ljava/lang/String;)[B" name)))
      (when (dex-if-eqz bytes)
        (dex-throw (java-new "Ljava/lang/ClassNotFoundException;" "(Ljava/lang/String;)V" name)))
      (java-return (dex-invoke-virtual this :self "defineClass" "(Ljava/lang/String;[BII)Ljava/lang/Class;"
                     name bytes 0 (dex-array-length bytes)))))
  (:todo "translate" "(Ljava/lang/String;)[B" (name) (:private :static :native))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-invoke-static "Ljava/lang/ClassLoader;" "registerAsParallelCapable" "()Z")))
(java-class "Lsnx/dalvik/Digits;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/dalvik/Digits.java")
  (:field "DOUBLE" "Ljava/lang/invoke/MethodHandle;" (:private :static :final))
  (:field "FLOAT" "Ljava/lang/invoke/MethodHandle;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "toString" "(D)Ljava/lang/String;" (d) (:public :static)
    (dex-try
      (java-return (dex-check-cast "Ljava/lang/String;"
                     (dex-invoke-virtual (dex-sget-object :self "DOUBLE" "Ljava/lang/invoke/MethodHandle;")
                       "Ljava/lang/invoke/MethodHandle;" "invokeExact"
                       "([Ljava/lang/Object;)Ljava/lang/Object;"
                       (java-array "[Ljava/lang/Object;"
                         (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;" d)))))
      (:catch ("Ljava/lang/Throwable;") t%
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                     (java-string "FloatingDecimal.toJavaFormatString(" ("D" d) ") threw "
                       ("Ljava/lang/Object;" t%)) t%)))))
  (:method "toString" "(F)Ljava/lang/String;" (f) (:public :static)
    (dex-try
      (java-return (dex-check-cast "Ljava/lang/String;"
                     (dex-invoke-virtual (dex-sget-object :self "FLOAT" "Ljava/lang/invoke/MethodHandle;")
                       "Ljava/lang/invoke/MethodHandle;" "invokeExact"
                       "([Ljava/lang/Object;)Ljava/lang/Object;"
                       (java-array "[Ljava/lang/Object;"
                         (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;" f)))))
      (:catch ("Ljava/lang/Throwable;") t%
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                     (java-string "FloatingDecimal.toJavaFormatString(" ("F" f) "f) threw "
                       ("Ljava/lang/Object;" t%)) t%)))))
  (:method "toString" "(Ljava/lang/Double;)Ljava/lang/String;" (d) (:public :static)
    (when (dex-if-eqz d)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "java.lang.String java.lang.Double.toString()"))))
    (java-return (dex-invoke-static :self "toString" "(D)Ljava/lang/String;"
                   (dex-invoke-virtual d "Ljava/lang/Double;" "doubleValue" "()D"))))
  (:method "toString" "(Ljava/lang/Float;)Ljava/lang/String;" (f) (:public :static)
    (when (dex-if-eqz f)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "java.lang.String java.lang.Float.toString()"))))
    (java-return (dex-invoke-static :self "toString" "(F)Ljava/lang/String;"
                   (dex-invoke-virtual f "Ljava/lang/Float;" "floatValue" "()F"))))
  (:method "valueOf" "(Ljava/lang/Object;)Ljava/lang/String;" (o) (:public :static)
    :form
    (let ((d 0) (f 0))
      (block method
        (when (java-instance d "Ljava/lang/Double;" o)
          (java-return (dex-invoke-static :self "toString" "(D)Ljava/lang/String;"
                         (dex-invoke-virtual d "Ljava/lang/Double;" "doubleValue" "()D"))))
        (when (java-instance f "Ljava/lang/Float;" o)
          (java-return (dex-invoke-static :self "toString" "(F)Ljava/lang/String;"
                         (dex-invoke-virtual f "Ljava/lang/Float;" "floatValue" "()F"))))
        (java-return (dex-invoke-static "Ljava/lang/String;" "valueOf"
                       "(Ljava/lang/Object;)Ljava/lang/String;" o)))))
  (:method "append" "(Ljava/lang/StringBuilder;D)Ljava/lang/StringBuilder;" (b d) (:public :static)
    (when (dex-if-eqz b)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "java.lang.StringBuilder java.lang.StringBuilder.append(double)"))))
    (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                   "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                   (dex-invoke-static :self "toString" "(D)Ljava/lang/String;" d))))
  (:method "append" "(Ljava/lang/StringBuilder;F)Ljava/lang/StringBuilder;" (b f) (:public :static)
    (when (dex-if-eqz b)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "java.lang.StringBuilder java.lang.StringBuilder.append(float)"))))
    (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
                   "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                   (dex-invoke-static :self "toString" "(F)Ljava/lang/String;" f))))
  (:method "append" "(Ljava/lang/StringBuffer;D)Ljava/lang/StringBuffer;" (b d) (:public :static)
    (when (dex-if-eqz b)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "java.lang.StringBuffer java.lang.StringBuffer.append(double)"))))
    (java-return (dex-invoke-virtual b "Ljava/lang/StringBuffer;" "append"
                   "(Ljava/lang/String;)Ljava/lang/StringBuffer;"
                   (dex-invoke-static :self "toString" "(D)Ljava/lang/String;" d))))
  (:method "append" "(Ljava/lang/StringBuffer;F)Ljava/lang/StringBuffer;" (b f) (:public :static)
    (when (dex-if-eqz b)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "java.lang.StringBuffer java.lang.StringBuffer.append(float)"))))
    (java-return (dex-invoke-virtual b "Ljava/lang/StringBuffer;" "append"
                   "(Ljava/lang/String;)Ljava/lang/StringBuffer;"
                   (dex-invoke-static :self "toString" "(F)Ljava/lang/String;" f))))
  (:method "insert" "(Ljava/lang/StringBuilder;ID)Ljava/lang/StringBuilder;" (b offset d) (:public :static)
    (when (dex-if-eqz b)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "java.lang.StringBuilder java.lang.StringBuilder.insert(int, double)"))))
    (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "insert"
                   "(ILjava/lang/String;)Ljava/lang/StringBuilder;" offset
                   (dex-invoke-static :self "toString" "(D)Ljava/lang/String;" d))))
  (:method "insert" "(Ljava/lang/StringBuilder;IF)Ljava/lang/StringBuilder;" (b offset f) (:public :static)
    (when (dex-if-eqz b)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "java.lang.StringBuilder java.lang.StringBuilder.insert(int, float)"))))
    (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "insert"
                   "(ILjava/lang/String;)Ljava/lang/StringBuilder;" offset
                   (dex-invoke-static :self "toString" "(F)Ljava/lang/String;" f))))
  (:method "insert" "(Ljava/lang/StringBuffer;ID)Ljava/lang/StringBuffer;" (b offset d) (:public :static)
    (when (dex-if-eqz b)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "java.lang.StringBuffer java.lang.StringBuffer.insert(int, double)"))))
    (java-return (dex-invoke-virtual b "Ljava/lang/StringBuffer;" "insert"
                   "(ILjava/lang/String;)Ljava/lang/StringBuffer;" offset
                   (dex-invoke-static :self "toString" "(D)Ljava/lang/String;" d))))
  (:method "insert" "(Ljava/lang/StringBuffer;IF)Ljava/lang/StringBuffer;" (b offset f) (:public :static)
    (when (dex-if-eqz b)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "java.lang.StringBuffer java.lang.StringBuffer.insert(int, float)"))))
    (java-return (dex-invoke-virtual b "Ljava/lang/StringBuffer;" "insert"
                   "(ILjava/lang/String;)Ljava/lang/StringBuffer;" offset
                   (dex-invoke-static :self "toString" "(F)Ljava/lang/String;" f))))
  (:method "print" "(Ljava/io/PrintStream;D)V" (s d) (:public :static)
    (when (dex-if-eqz s)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "void java.io.PrintStream.print(double)"))))
    (dex-invoke-virtual s "Ljava/io/PrintStream;" "print" "(Ljava/lang/String;)V"
      (dex-invoke-static :self "toString" "(D)Ljava/lang/String;" d)))
  (:method "print" "(Ljava/io/PrintStream;F)V" (s f) (:public :static)
    (when (dex-if-eqz s)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "void java.io.PrintStream.print(float)"))))
    (dex-invoke-virtual s "Ljava/io/PrintStream;" "print" "(Ljava/lang/String;)V"
      (dex-invoke-static :self "toString" "(F)Ljava/lang/String;" f)))
  (:method "println" "(Ljava/io/PrintStream;D)V" (s d) (:public :static)
    (when (dex-if-eqz s)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "void java.io.PrintStream.println(double)"))))
    (dex-invoke-virtual s "Ljava/io/PrintStream;" "println" "(Ljava/lang/String;)V"
      (dex-invoke-static :self "toString" "(D)Ljava/lang/String;" d)))
  (:method "println" "(Ljava/io/PrintStream;F)V" (s f) (:public :static)
    (when (dex-if-eqz s)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "void java.io.PrintStream.println(float)"))))
    (dex-invoke-virtual s "Ljava/io/PrintStream;" "println" "(Ljava/lang/String;)V"
      (dex-invoke-static :self "toString" "(F)Ljava/lang/String;" f)))
  (:method "print" "(Ljava/io/PrintWriter;D)V" (w d) (:public :static)
    (when (dex-if-eqz w)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "void java.io.PrintWriter.print(double)"))))
    (dex-invoke-virtual w "Ljava/io/PrintWriter;" "print" "(Ljava/lang/String;)V"
      (dex-invoke-static :self "toString" "(D)Ljava/lang/String;" d)))
  (:method "print" "(Ljava/io/PrintWriter;F)V" (w f) (:public :static)
    (when (dex-if-eqz w)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "void java.io.PrintWriter.print(float)"))))
    (dex-invoke-virtual w "Ljava/io/PrintWriter;" "print" "(Ljava/lang/String;)V"
      (dex-invoke-static :self "toString" "(F)Ljava/lang/String;" f)))
  (:method "println" "(Ljava/io/PrintWriter;D)V" (w d) (:public :static)
    (when (dex-if-eqz w)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "void java.io.PrintWriter.println(double)"))))
    (dex-invoke-virtual w "Ljava/io/PrintWriter;" "println" "(Ljava/lang/String;)V"
      (dex-invoke-static :self "toString" "(D)Ljava/lang/String;" d)))
  (:method "println" "(Ljava/io/PrintWriter;F)V" (w f) (:public :static)
    (when (dex-if-eqz w)
      (dex-throw (dex-invoke-static :self "nullReceiver"
                   "(Ljava/lang/String;)Ljava/lang/NullPointerException;"
                   (dex-const-string "void java.io.PrintWriter.println(float)"))))
    (dex-invoke-virtual w "Ljava/io/PrintWriter;" "println" "(Ljava/lang/String;)V"
      (dex-invoke-static :self "toString" "(F)Ljava/lang/String;" f)))
  (:method "nullReceiver" "(Ljava/lang/String;)Ljava/lang/NullPointerException;" (method) (:private :static)
    (java-return (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (java-string "Attempt to invoke virtual method '" ("Ljava/lang/String;" method)
                     "' on a null object reference"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-try
      (let ((c (dex-invoke-static "Ljava/lang/Class;" "forName" "(Ljava/lang/String;)Ljava/lang/Class;"
                 (dex-const-string "jdk.internal.math.FloatingDecimal"))))
        (let ((lookup (dex-invoke-static "Ljava/lang/invoke/MethodHandles;" "lookup"
                        "()Ljava/lang/invoke/MethodHandles$Lookup;")))
          (dex-sput-object :self "DOUBLE" "Ljava/lang/invoke/MethodHandle;"
            (dex-invoke-virtual lookup "Ljava/lang/invoke/MethodHandles$Lookup;" "findStatic"
              "(Ljava/lang/Class;Ljava/lang/String;Ljava/lang/invoke/MethodType;)Ljava/lang/invoke/MethodHandle;"
              c (dex-const-string "toJavaFormatString")
              (dex-invoke-static "Ljava/lang/invoke/MethodType;" "methodType"
                "(Ljava/lang/Class;Ljava/lang/Class;)Ljava/lang/invoke/MethodType;"
                (dex-const-class "Ljava/lang/String;") (dex-const-class "D"))))
          (dex-sput-object :self "FLOAT" "Ljava/lang/invoke/MethodHandle;"
            (dex-invoke-virtual lookup "Ljava/lang/invoke/MethodHandles$Lookup;" "findStatic"
              "(Ljava/lang/Class;Ljava/lang/String;Ljava/lang/invoke/MethodType;)Ljava/lang/invoke/MethodHandle;"
              c (dex-const-string "toJavaFormatString")
              (dex-invoke-static "Ljava/lang/invoke/MethodType;" "methodType"
                "(Ljava/lang/Class;Ljava/lang/Class;)Ljava/lang/invoke/MethodType;"
                (dex-const-class "Ljava/lang/String;") (dex-const-class "F"))))))
      (:catch ("Ljava/lang/ReflectiveOperationException;") e
        (dex-throw (java-new "Ljava/lang/ExceptionInInitializerError;" "(Ljava/lang/Throwable;)V"
                     (java-new "Ljava/lang/IllegalStateException;"
                       "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                       (java-string
                         "ART's digits of a double are jdk.internal.math.FloatingDecimal.toJavaFormatString's, which this JDK ("
                         ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/System;" "getProperty"
                                                 "(Ljava/lang/String;)Ljava/lang/String;"
                                                 (dex-const-string "java.version")))
                         ") does not give the framework: " ("Ljava/lang/Object;" e)) e)))))))
(java-class "Lsnx/dalvik/Runtime;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "snx/dalvik/Runtime.java")
  (:field "cleaner" "Ljava/lang/ref/Cleaner;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "loadLibrary" "(Ljava/lang/String;)V" (name) (:public :static)
    (when (dex-if-eqz name)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "libName == null"))))
    (let ((file (java-new "Ljava/io/File;" "(Ljava/lang/String;Ljava/lang/String;)V"
                  (dex-invoke-static "Lsnx/android/Apk;" "libraryDir" "()Ljava/lang/String;")
                  (java-string "lib" ("Ljava/lang/String;" name) ".so"))))
      (when (and
              (not (dex-if-nez (dex-invoke-virtual file "Ljava/io/File;" "isFile" "()Z")))
              (dex-if-nez (dex-invoke-static "Lsnx/android/nativebridge/NativeBridge;" "isSystemLibrary"
                            "(Ljava/lang/String;)Z" (java-string "lib" ("Ljava/lang/String;" name) ".so"))))
        (java-return))
      (when (not (dex-if-nez (dex-invoke-virtual file "Ljava/io/File;" "isFile" "()Z")))
        (dex-throw (java-new "Ljava/lang/UnsatisfiedLinkError;" "(Ljava/lang/String;)V"
                     (java-string "dlopen failed: library \"lib" ("Ljava/lang/String;" name) ".so\" not found"))))
      (dex-invoke-static :self "load" "(Ljava/lang/String;)V"
        (dex-invoke-virtual file "Ljava/io/File;" "getPath" "()Ljava/lang/String;"))))
  (:method "load" "(Ljava/lang/String;)V" (path) (:public :static)
    (when (dex-if-eqz path)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "filename == null"))))
    (dex-invoke-static "Lsnx/android/nativebridge/NativeBridge;" "load" "(Ljava/lang/String;)V" path))
  (:method "runtimeLoadLibrary" "(Ljava/lang/Runtime;Ljava/lang/String;)V" (runtime name) (:public :static)
    (dex-invoke-static :self "loadLibrary" "(Ljava/lang/String;)V" name))
  (:method "cloneObject" "(Ljava/lang/Object;)Ljava/lang/Object;" (o) (:public :static)
    :form
    (let ((a 0) (a-2 0) (a-3 0) (a-4 0) (a-5 0) (a-6 0) (a-7 0) (a-8 0) (a-9 0) (c 0) (r 0))
      (block method
        (when (dex-if-eqz o)
          (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                       (dex-const-string
                         "Attempt to invoke virtual method 'Object.clone()' on a null object reference"))))
        (when (java-instance a "[Ljava/lang/Object;" o)
          (java-return (dex-check-cast "[Ljava/lang/Object;"
                         (dex-invoke-virtual a "[Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
        (when (java-instance a-2 "[I" o)
          (java-return (dex-check-cast "[I" (dex-invoke-virtual a-2 "[I" "clone" "()Ljava/lang/Object;"))))
        (when (java-instance a-3 "[B" o)
          (java-return (dex-check-cast "[B" (dex-invoke-virtual a-3 "[B" "clone" "()Ljava/lang/Object;"))))
        (when (java-instance a-4 "[C" o)
          (java-return (dex-check-cast "[C" (dex-invoke-virtual a-4 "[C" "clone" "()Ljava/lang/Object;"))))
        (when (java-instance a-5 "[J" o)
          (java-return (dex-check-cast "[J" (dex-invoke-virtual a-5 "[J" "clone" "()Ljava/lang/Object;"))))
        (when (java-instance a-6 "[F" o)
          (java-return (dex-check-cast "[F" (dex-invoke-virtual a-6 "[F" "clone" "()Ljava/lang/Object;"))))
        (when (java-instance a-7 "[D" o)
          (java-return (dex-check-cast "[D" (dex-invoke-virtual a-7 "[D" "clone" "()Ljava/lang/Object;"))))
        (when (java-instance a-8 "[S" o)
          (java-return (dex-check-cast "[S" (dex-invoke-virtual a-8 "[S" "clone" "()Ljava/lang/Object;"))))
        (when (java-instance a-9 "[Z" o)
          (java-return (dex-check-cast "[Z" (dex-invoke-virtual a-9 "[Z" "clone" "()Ljava/lang/Object;"))))
        (dex-try
          (java-return (dex-invoke-virtual
                         (dex-invoke-virtual
                           (dex-invoke-virtual o "Ljava/lang/Object;" "getClass" "()Ljava/lang/Class;")
                           "Ljava/lang/Class;" "getMethod"
                           "(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;"
                           (dex-const-string "clone") (java-array "[Ljava/lang/Class;"))
                         "Ljava/lang/reflect/Method;" "invoke"
                         "(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;" o
                         (java-array "[Ljava/lang/Object;")))
          (:catch ("Ljava/lang/NoSuchMethodException;" "Ljava/lang/IllegalAccessException;") e
            (dex-throw (java-new "Ljava/lang/CloneNotSupportedException;" "(Ljava/lang/String;)V"
                         (dex-invoke-virtual
                           (dex-invoke-virtual o "Ljava/lang/Object;" "getClass" "()Ljava/lang/Class;")
                           "Ljava/lang/Class;" "getName" "()Ljava/lang/String;"))))
          (:catch ("Ljava/lang/reflect/InvocationTargetException;") e-2
            (when (java-instance c "Ljava/lang/CloneNotSupportedException;"
                    (dex-invoke-virtual e-2 "Ljava/lang/reflect/InvocationTargetException;" "getCause"
                      "()Ljava/lang/Throwable;"))
              (dex-throw c))
            (when (java-instance r "Ljava/lang/RuntimeException;"
                    (dex-invoke-virtual e-2 "Ljava/lang/reflect/InvocationTargetException;" "getCause"
                      "()Ljava/lang/Throwable;"))
              (dex-throw r))
            (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/Throwable;)V"
                         (dex-invoke-virtual e-2 "Ljava/lang/reflect/InvocationTargetException;" "getCause"
                           "()Ljava/lang/Throwable;"))))))))
  (:method "allocateDirect" "(I)Ljava/nio/ByteBuffer;" (capacity) (:public :static)
    (when (dex-if-ltz capacity)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "capacity < 0: (" ("I" capacity) " < 0)"))))
    (let ((address (dex-new-array "[J" 1)))
      (let ((b (dex-invoke-static "Lsnx/android/nativebridge/NativeBridge;" "allocateGuest"
                 "(I[J)Ljava/nio/ByteBuffer;" capacity address)))
        (when (dex-if-eqz b)
          (java-return (dex-invoke-static "Ljava/nio/ByteBuffer;" "allocateDirect" "(I)Ljava/nio/ByteBuffer;"
                         capacity)))
        (let ((a (dex-aget-wide address 0)))
          (dex-invoke-virtual (dex-sget-object :self "cleaner" "Ljava/lang/ref/Cleaner;")
            "Ljava/lang/ref/Cleaner;" "register"
            "(Ljava/lang/Object;Ljava/lang/Runnable;)Ljava/lang/ref/Cleaner$Cleanable;" b
            (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
              (:invoke-static :self "lambda$allocateDirect$0" "(J)V") a))
          (java-return b)))))
  (:method "runtimeLoad" "(Ljava/lang/Runtime;Ljava/lang/String;)V" (runtime path) (:public :static)
    (dex-invoke-static :self "load" "(Ljava/lang/String;)V" path))
  (:method "fillArrayData" "(Ljava/lang/Object;ILjava/lang/String;I)V" (array offset data width)
      (:public :static)
    :form
    (let ((a 0) (a-2 0) (a-3 0) (a-4 0) (a-5 0) (a-6 0) (a-7 0) (a-8 0))
      (block method
        (when (dex-if-eqz array)
          (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                       (dex-const-string "fill-array-data on a null array"))))
        (let ((count (dex-div-int (dex-invoke-virtual data "Ljava/lang/String;" "length" "()I") width)))
          (let* ((i 0))
            (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
              (let ((value (dex-int-to-long 0)))
                (let* ((b (dex-sub-int width 1)))
                  (java-loop ((dex-if-gez b) (setq b (dex-sub-int b 1)))
                    (setq value (dex-or-long (dex-shl-long value 8)
                                  (dex-int-to-long (dex-and-int
                                                     (dex-invoke-virtual data "Ljava/lang/String;" "charAt"
                                                       "(I)C" (dex-add-int (dex-mul-int i width) b)) 255))))))
                (let ((at (dex-add-int (dex-div-int offset width) i)))
                  (if (java-instance a "[I" array)
                    (let* ((%array-6 a) (%index-7 at)) (dex-aput %array-6 %index-7 (dex-long-to-int value)))
                    (if (java-instance a-2 "[J" array)
                      (let* ((%array-8 a-2) (%index-9 at)) (dex-aput-wide %array-8 %index-9 value))
                      (if (java-instance a-3 "[F" array)
                        (let* ((%array-10 a-3) (%index-11 at))
                          (dex-aput %array-10 %index-11
                            (dex-invoke-static "Ljava/lang/Float;" "intBitsToFloat" "(I)F"
                              (dex-long-to-int value))))
                        (if (java-instance a-4 "[D" array)
                          (let* ((%array-12 a-4) (%index-13 at))
                            (dex-aput-wide %array-12 %index-13
                              (dex-invoke-static "Ljava/lang/Double;" "longBitsToDouble" "(J)D" value)))
                          (if (java-instance a-5 "[S" array)
                            (let* ((%array-14 a-5) (%index-15 at))
                              (dex-aput-short %array-14 %index-15 (dex-int-to-short (dex-long-to-int value))))
                            (if (java-instance a-6 "[C" array)
                              (let* ((%array-16 a-6) (%index-17 at))
                                (dex-aput-char %array-16 %index-17 (dex-int-to-char (dex-long-to-int value))))
                              (if (java-instance a-7 "[B" array)
                                (let* ((%array-18 a-7) (%index-19 at))
                                  (dex-aput-byte %array-18 %index-19 (dex-int-to-byte (dex-long-to-int value))))
                                (if (java-instance a-8 "[Z" array)
                                  (let* ((%array-20 a-8) (%index-21 at))
                                    (dex-aput-boolean %array-20 %index-21
                                      (b2i (dex-if-nez (dex-cmp-long value (dex-int-to-long 0))))))
                                  (dex-throw (java-new "Ljava/lang/IllegalArgumentException;"
                                               "(Ljava/lang/String;)V"
                                               (java-string "fill-array-data on a "
                                                 ("Ljava/lang/String;" (dex-invoke-virtual
                                                                         (dex-invoke-virtual array
                                                                           "Ljava/lang/Object;" "getClass"
                                                                           "()Ljava/lang/Class;")
                                                                         "Ljava/lang/Class;" "getName"
                                                                         "()Ljava/lang/String;")))))))))))))))))))))
  (:method "forName" "(Ljava/lang/String;)Ljava/lang/Class;" (name) (:public :static)
    (java-return (dex-invoke-static "Ljava/lang/Class;" "forName"
                   "(Ljava/lang/String;ZLjava/lang/ClassLoader;)Ljava/lang/Class;" name 1
                   (dex-invoke-static "Lsnx/android/app/App;" "classLoader" "()Ljava/lang/ClassLoader;"))))
  (:method "signature" "(Ljava/lang/reflect/Executable;)Ljava/lang/String;" (e) (:public :static)
    :form
    (let ((m 0))
      (block method
        (let ((b (java-new "Ljava/lang/StringBuilder;" "(Ljava/lang/String;)V" (dex-const-string "("))))
          (java-for-each (p "[Ljava/lang/Class;" (dex-invoke-virtual e "Ljava/lang/reflect/Executable;"
                                                   "getParameterTypes" "()[Ljava/lang/Class;"))
            (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
              "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
              (dex-invoke-virtual p "Ljava/lang/Class;" "descriptorString" "()Ljava/lang/String;")))
          (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 41)
          (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
            (if (java-instance m "Ljava/lang/reflect/Method;" e)
              (dex-invoke-virtual
                (dex-invoke-virtual m "Ljava/lang/reflect/Method;" "getReturnType" "()Ljava/lang/Class;")
                "Ljava/lang/Class;" "descriptorString" "()Ljava/lang/String;")
              (dex-const-string "V")))
          (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "cleaner" "Ljava/lang/ref/Cleaner;"
      (dex-invoke-static "Ljava/lang/ref/Cleaner;" "create" "()Ljava/lang/ref/Cleaner;")))
  (:method "lambda$allocateDirect$0" "(J)V" (a) (:private :static :synthetic)
    (dex-invoke-static "Lsnx/android/nativebridge/NativeBridge;" "freeGuest" "(J)V" a)))
