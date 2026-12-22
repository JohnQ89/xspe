;;;; android-window.lisp - Java classes of android-window, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/window/BackEvent;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/window/BackEvent.java")
  (:field "EDGE_LEFT" "I" (:public :static :final) 0)
  (:field "EDGE_RIGHT" "I" (:public :static :final) 1)
  (:field "EDGE_NONE" "I" (:public :static :final) 2)
  (:field "x" "F" (:private :final))
  (:field "y" "F" (:private :final))
  (:field "progress" "F" (:private :final))
  (:field "edge" "I" (:private :final))
  (:method "<init>" "(FFFI)V" (touch-x touch-y progress swipe-edge) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "x" "F" touch-x)
    (java-set-field "y" "F" touch-y)
    (java-set-field "progress" "F" progress)
    (java-set-field "edge" "I" swipe-edge))
  (:method "getTouchX" "()F" () (:public) (java-return (java-field "x" "F")))
  (:method "getTouchY" "()F" () (:public) (java-return (java-field "y" "F")))
  (:method "getProgress" "()F" () (:public) (java-return (java-field "progress" "F")))
  (:method "getSwipeEdge" "()I" () (:public) (java-return (java-field "edge" "I"))))
(java-class "Landroid/window/OnBackAnimationCallback;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/window/OnBackInvokedCallback;")
    :access (:public :abstract :interface) :source "android/window/OnBackAnimationCallback.java")
  (:method "onBackStarted" "(Landroid/window/BackEvent;)V" (back-event) (:public))
  (:method "onBackProgressed" "(Landroid/window/BackEvent;)V" (back-event) (:public))
  (:method "onBackCancelled" "()V" () (:public)))
(java-class "Landroid/window/OnBackInvokedCallback;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/window/OnBackInvokedCallback.java")
  (:method "onBackInvoked" "()V" () (:public :abstract)))
(java-class "Landroid/window/OnBackInvokedDispatcher;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/window/OnBackInvokedDispatcher.java")
  (:field "PRIORITY_DEFAULT" "I" (:public :static :final) 0)
  (:field "PRIORITY_OVERLAY" "I" (:public :static :final) 1000000)
  (:field "PRIORITY_SYSTEM_NAVIGATION_OBSERVER" "I" (:public :static :final) -2)
  (:method "registerOnBackInvokedCallback" "(ILandroid/window/OnBackInvokedCallback;)V" (priority callback)
      (:public :abstract))
  (:method "unregisterOnBackInvokedCallback" "(Landroid/window/OnBackInvokedCallback;)V" (callback)
      (:public :abstract)))
(java-class "Landroid/window/OnBackInvokedDispatcher$Default;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/window/OnBackInvokedDispatcher;")
    :access (:public :static :final) :source "android/window/OnBackInvokedDispatcher.java"
    :outer "Landroid/window/OnBackInvokedDispatcher;")
  (:field "callbacks" "Ljava/util/ArrayList;" (:private :final))
  (:field "fallback" "Ljava/lang/Runnable;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "callbacks" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "setFallback" "(Ljava/lang/Runnable;)V" (fallback) (:public)
    (java-set-field "fallback" "Ljava/lang/Runnable;" fallback))
  (:method "registerOnBackInvokedCallback" "(ILandroid/window/OnBackInvokedCallback;)V" (priority callback)
      (:public :synchronized)
    (dex-invoke-virtual this :self "unregisterOnBackInvokedCallback"
      "(Landroid/window/OnBackInvokedCallback;)V" callback)
    (dex-invoke-virtual (java-field "callbacks" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" priority) callback)))
  (:method "unregisterOnBackInvokedCallback" "(Landroid/window/OnBackInvokedCallback;)V" (callback)
      (:public :synchronized)
    (dex-invoke-virtual (java-field "callbacks" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "removeIf"
      "(Ljava/util/function/Predicate;)Z"
      (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
        (:invoke-static :self "lambda$unregisterOnBackInvokedCallback$0"
          "(Landroid/window/OnBackInvokedCallback;[Ljava/lang/Object;)Z") callback)))
  (:method "invoke" "()Z" () (:public)
    (let ((top 0))
      (let ((best (dex-sget "Ljava/lang/Integer;" "MIN_VALUE" "I")))
        (let ((%monitor-1 this))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (java-for-each (c "Ljava/util/ArrayList;" (java-field "callbacks" "Ljava/util/ArrayList;")
                             :as "[Ljava/lang/Object;" :by dex-invoke-virtual)
              (when (and
                      (dex-if-ge
                        (dex-invoke-virtual (dex-check-cast "Ljava/lang/Integer;" (dex-aget-object c 0))
                          "Ljava/lang/Integer;" "intValue" "()I") best)
                      (dex-if-gez (dex-invoke-virtual
                                    (dex-check-cast "Ljava/lang/Integer;" (dex-aget-object c 0))
                                    "Ljava/lang/Integer;" "intValue" "()I")))
                (progn
                  (setq best (dex-invoke-virtual (dex-check-cast "Ljava/lang/Integer;" (dex-aget-object c 0))
                               "Ljava/lang/Integer;" "intValue" "()I"))
                  (setq top (dex-check-cast "Landroid/window/OnBackInvokedCallback;" (dex-aget-object c 1))))))
            (dex-monitor-exit %monitor-1)))
        (when (dex-if-nez top)
          (progn
            (dex-invoke-interface top "Landroid/window/OnBackInvokedCallback;" "onBackInvoked" "()V")
            (java-return 1)))
        (when (dex-if-nez (java-field "fallback" "Ljava/lang/Runnable;"))
          (progn
            (dex-invoke-interface (java-field "fallback" "Ljava/lang/Runnable;") "Ljava/lang/Runnable;" "run"
              "()V")
            (java-return 1)))
        (java-return 0))))
  (:method "lambda$unregisterOnBackInvokedCallback$0"
      "(Landroid/window/OnBackInvokedCallback;[Ljava/lang/Object;)Z" (callback c)
      (:private :static :synthetic)
    (java-return (b2i (dex-if-eq (dex-aget-object c 1) callback)))))
