;;;; android-window.lisp - Java classes of android-window, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("android/window/" "BackEvent" "OnBackInvokedCallback" "OnBackInvokedDispatcher")
  ("java/lang/" "Integer" "Object" "Runnable")
  ("java/util/" "ArrayList")
  ("java/util/function/" "Predicate"))
(java-class "~BackEvent;"
  (:super "~Object;" :access (:public :final) :source t)
  (:consts ("EDGE_LEFT" 0) ("EDGE_RIGHT" 1) ("EDGE_NONE" 2))
  (:fields "F" (:private :final) "x" "y" "progress")
  (:field "edge" "I" (:private :final))
  (:method "<init>" "(FFFI)V" (touch-x touch-y progress swipe-edge) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "x" touch-x)
    (java-set-field "y" touch-y)
    (java-set-field "progress" progress)
    (java-set-field "edge" swipe-edge))
  (:get "getTouchX" "x")
  (:get "getTouchY" "y")
  (:get "getProgress" "progress")
  (:get "getSwipeEdge" "edge"))
(java-class "Landroid/window/OnBackAnimationCallback;"
  (:super "~Object;" :interfaces ("~OnBackInvokedCallback;") :access (:public :abstract :interface) :source t)
  (:method "onBackStarted" "(~BackEvent;)V" (back-event) (:public))
  (:method "onBackProgressed" "(~BackEvent;)V" (back-event) (:public))
  (:method "onBackCancelled" "()V" () (:public)))
(java-class "~OnBackInvokedCallback;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:method "onBackInvoked" "()V" () (:public :abstract)))
(java-class "~OnBackInvokedDispatcher;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:consts ("PRIORITY_DEFAULT" 0) ("PRIORITY_OVERLAY" 1000000) ("PRIORITY_SYSTEM_NAVIGATION_OBSERVER" -2))
  (:method "registerOnBackInvokedCallback" "(I~OnBackInvokedCallback;)V" (priority callback)
      (:public :abstract))
  (:method "unregisterOnBackInvokedCallback" "(~OnBackInvokedCallback;)V" (callback) (:public :abstract)))
(java-class "Landroid/window/OnBackInvokedDispatcher$Default;"
  (:super "~Object;" :interfaces ("~OnBackInvokedDispatcher;") :access (:public :static :final) :source t
    :outer "~OnBackInvokedDispatcher;")
  (:field "callbacks" "~ArrayList;" (:private :final))
  (:field "fallback" "~Runnable;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "callbacks" (java-new "~ArrayList;" "()V")))
  (:set "setFallback" "fallback" fallback)
  (:method "registerOnBackInvokedCallback" "(I~OnBackInvokedCallback;)V" (priority callback)
      (:public :synchronized)
    (java-self "unregisterOnBackInvokedCallback" this callback)
    (dex-invoke-virtual (java-field "callbacks") "~ArrayList;" "add" "(~Object;)Z"
      (java-array "[~Object;" (dex-invoke-static "~Integer;" "valueOf" "(I)~Integer;" priority) callback)))
  (:method "unregisterOnBackInvokedCallback" "(~OnBackInvokedCallback;)V" (callback) (:public :synchronized)
    (dex-invoke-virtual (java-field "callbacks") "~ArrayList;" "removeIf" "(~Predicate;)Z"
      (dex-invoke-custom "~Predicate;" "test" "(~Object;)Z"
        (:invoke-static :self "lambda$unregisterOnBackInvokedCallback$0" "(~OnBackInvokedCallback;[~Object;)Z")
        callback)))
  (:method "invoke" "()Z" () (:public)
    (let ((top 0))
      (let ((best (dex-sget "~Integer;" "MIN_VALUE" "I")))
        (let ((%monitor-1 this))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (java-for-each (c "~ArrayList;" (java-field "callbacks") :as "[~Object;" :by dex-invoke-virtual)
              (when (and
                      (dex-if-ge
                        (dex-invoke-virtual (dex-check-cast "~Integer;" (dex-aget-object c 0)) "~Integer;"
                          "intValue" "()I") best)
                      (dex-if-gez (dex-invoke-virtual (dex-check-cast "~Integer;" (dex-aget-object c 0))
                                    "~Integer;" "intValue" "()I")))
                (progn
                  (setq best (dex-invoke-virtual (dex-check-cast "~Integer;" (dex-aget-object c 0))
                               "~Integer;" "intValue" "()I"))
                  (setq top (dex-check-cast "~OnBackInvokedCallback;" (dex-aget-object c 1))))))
            (dex-monitor-exit %monitor-1)))
        (when (dex-if-nez top)
          (progn (dex-invoke-interface top "~OnBackInvokedCallback;" "onBackInvoked" "()V") (java-return 1)))
        (when (dex-if-nez (java-field "fallback"))
          (progn (dex-invoke-interface (java-field "fallback") "~Runnable;" "run" "()V") (java-return 1)))
        (java-return 0))))
  (:method "lambda$unregisterOnBackInvokedCallback$0" "(~OnBackInvokedCallback;[~Object;)Z" (callback c)
      (:private :static :synthetic)
    (java-return (b2i (dex-if-eq (dex-aget-object c 1) callback)))))
