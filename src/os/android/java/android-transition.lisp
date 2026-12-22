;;;; android-transition.lisp - Java classes of android-transition, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/transition/AutoTransition;"
  (:super "Landroid/transition/TransitionSet;" :access (:public)
    :source "android/transition/AutoTransition.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/TransitionSet;" "<init>" "()V")
    (dex-invoke-direct this :self "init" "()V"))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/TransitionSet;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (dex-invoke-direct this :self "init" "()V"))
  (:method "init" "()V" () (:private)
    (dex-invoke-virtual this :self "setOrdering" "(I)Landroid/transition/TransitionSet;"
      (dex-sget "Landroid/transition/TransitionSet;" "ORDERING_SEQUENTIAL" "I"))
    (dex-invoke-virtual
      (dex-invoke-virtual
        (dex-invoke-virtual this :self "addTransition"
          "(Landroid/transition/Transition;)Landroid/transition/TransitionSet;"
          (java-new "Landroid/transition/Fade;" "(I)V" (dex-sget "Landroid/transition/Fade;" "OUT" "I")))
        "Landroid/transition/TransitionSet;" "addTransition"
        "(Landroid/transition/Transition;)Landroid/transition/TransitionSet;"
        (java-new "Landroid/transition/ChangeBounds;" "()V")) "Landroid/transition/TransitionSet;"
      "addTransition" "(Landroid/transition/Transition;)Landroid/transition/TransitionSet;"
      (java-new "Landroid/transition/Fade;" "(I)V" (dex-sget "Landroid/transition/Fade;" "IN" "I")))))
(java-class "Landroid/transition/ChangeBounds;"
  (:super "Landroid/transition/Transition;" :access (:public) :source "android/transition/ChangeBounds.java")
  (:field "resizeClip" "Z" (:private))
  (:field "reparent" "Z" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Transition;" "<init>" "()V"))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Transition;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs))
  (:method "setResizeClip" "(Z)V" (resize-clip) (:public) (java-set-field "resizeClip" "Z" resize-clip))
  (:method "getResizeClip" "()Z" () (:public) (java-return (java-field "resizeClip" "Z")))
  (:method "setReparent" "(Z)V" (reparent) (:public) (java-set-field "reparent" "Z" reparent))
  (:method "getTransitionProperties" "()[Ljava/lang/String;" () (:public)
    (java-return (java-array "[Ljava/lang/String;" (dex-const-string "android:changeBounds:bounds")
                   (dex-const-string "android:changeBounds:clip")
                   (dex-const-string "android:changeBounds:parent")
                   (dex-const-string "android:changeBounds:windowX")
                   (dex-const-string "android:changeBounds:windowY")))))
(java-class "Landroid/transition/Fade;"
  (:super "Landroid/transition/Visibility;" :access (:public) :source "android/transition/Fade.java")
  (:field "IN" "I" (:public :static :final) 1)
  (:field "OUT" "I" (:public :static :final) 2)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Visibility;" "<init>" "()V"))
  (:method "<init>" "(I)V" (fading-mode) (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Visibility;" "<init>" "()V")
    (dex-invoke-virtual this :self "setMode" "(I)V" fading-mode))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Visibility;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)))
(java-class "Landroid/transition/Scene;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/transition/Scene.java")
  (:field "sceneRoot" "Landroid/view/ViewGroup;" (:private :final))
  (:field "layoutId" "I" (:private))
  (:field "context" "Landroid/content/Context;" (:private))
  (:field "layout" "Landroid/view/View;" (:private))
  (:field "enterAction" "Ljava/lang/Runnable;" (:private))
  (:field "exitAction" "Ljava/lang/Runnable;" (:private))
  (:field "scenes" "Ljava/util/WeakHashMap;" (:private :static :final))
  (:method "<init>" "(Landroid/view/ViewGroup;)V" (scene-root) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "sceneRoot" "Landroid/view/ViewGroup;" scene-root))
  (:method "<init>" "(Landroid/view/ViewGroup;Landroid/view/View;)V" (scene-root layout)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "sceneRoot" "Landroid/view/ViewGroup;" scene-root)
    (java-set-field "layout" "Landroid/view/View;" layout))
  (:method "<init>" "(Landroid/view/ViewGroup;Landroid/view/ViewGroup;)V" (scene-root layout)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/view/ViewGroup;Landroid/view/View;)V" scene-root layout))
  (:method "<init>" "(Landroid/view/ViewGroup;ILandroid/content/Context;)V" (scene-root layout-id context)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "sceneRoot" "Landroid/view/ViewGroup;" scene-root)
    (java-set-field "layoutId" "I" layout-id)
    (java-set-field "context" "Landroid/content/Context;" context))
  (:method "getSceneForLayout"
      "(Landroid/view/ViewGroup;ILandroid/content/Context;)Landroid/transition/Scene;"
      (scene-root layout-id context) (:public :static)
    (let ((list (dex-check-cast "Landroid/util/SparseArray;"
                  (dex-invoke-virtual (dex-sget-object :self "scenes" "Ljava/util/WeakHashMap;")
                    "Ljava/util/WeakHashMap;" "computeIfAbsent"
                    "(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;" scene-root
                    (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                      "(Ljava/lang/Object;)Ljava/lang/Object;"
                      (:invoke-static :self "lambda$getSceneForLayout$0"
                        "(Landroid/view/ViewGroup;)Landroid/util/SparseArray;"))))))
      (let ((scene (dex-check-cast
                     :self (dex-invoke-virtual list "Landroid/util/SparseArray;" "get" "(I)Ljava/lang/Object;"
                             layout-id))))
        (when (dex-if-eqz scene)
          (progn
            (setq scene (java-new :self "(Landroid/view/ViewGroup;ILandroid/content/Context;)V" scene-root
                          layout-id context))
            (dex-invoke-virtual list "Landroid/util/SparseArray;" "put" "(ILjava/lang/Object;)V" layout-id
              scene)))
        (java-return scene))))
  (:method "getSceneRoot" "()Landroid/view/ViewGroup;" () (:public)
    (java-return (java-field "sceneRoot" "Landroid/view/ViewGroup;")))
  (:method "enter" "()V" () (:public)
    (when (or
            (dex-if-gtz (java-field "layoutId" "I"))
            (dex-if-nez (java-field "layout" "Landroid/view/View;")))
      (progn
        (dex-invoke-virtual (java-field "sceneRoot" "Landroid/view/ViewGroup;") "Landroid/view/ViewGroup;"
          "removeAllViews" "()V")
        (if (dex-if-gtz (java-field "layoutId" "I"))
          (dex-invoke-virtual
            (dex-invoke-static "Landroid/view/LayoutInflater;" "from"
              "(Landroid/content/Context;)Landroid/view/LayoutInflater;"
              (java-field "context" "Landroid/content/Context;")) "Landroid/view/LayoutInflater;" "inflate"
            "(ILandroid/view/ViewGroup;)Landroid/view/View;" (java-field "layoutId" "I")
            (java-field "sceneRoot" "Landroid/view/ViewGroup;"))
          (dex-invoke-virtual (java-field "sceneRoot" "Landroid/view/ViewGroup;") "Landroid/view/ViewGroup;"
            "addView" "(Landroid/view/View;)V" (java-field "layout" "Landroid/view/View;")))))
    (when (dex-if-nez (java-field "enterAction" "Ljava/lang/Runnable;"))
      (dex-invoke-interface (java-field "enterAction" "Ljava/lang/Runnable;") "Ljava/lang/Runnable;" "run"
        "()V")))
  (:method "exit" "()V" () (:public)
    (when (dex-if-nez (java-field "exitAction" "Ljava/lang/Runnable;"))
      (dex-invoke-interface (java-field "exitAction" "Ljava/lang/Runnable;") "Ljava/lang/Runnable;" "run"
        "()V")))
  (:method "setEnterAction" "(Ljava/lang/Runnable;)V" (action) (:public)
    (java-set-field "enterAction" "Ljava/lang/Runnable;" action))
  (:method "setExitAction" "(Ljava/lang/Runnable;)V" (action) (:public)
    (java-set-field "exitAction" "Ljava/lang/Runnable;" action))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "scenes" "Ljava/util/WeakHashMap;" (java-new "Ljava/util/WeakHashMap;" "()V")))
  (:method "lambda$getSceneForLayout$0" "(Landroid/view/ViewGroup;)Landroid/util/SparseArray;" (r)
      (:private :static :synthetic)
    (java-return (java-new "Landroid/util/SparseArray;" "()V"))))
(java-class "Landroid/transition/Slide;"
  (:super "Landroid/transition/Visibility;" :access (:public) :source "android/transition/Slide.java")
  (:field "slideEdge" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Visibility;" "<init>" "()V")
    (java-set-field "slideEdge" "I" (dex-sget "Landroid/view/Gravity;" "BOTTOM" "I")))
  (:method "<init>" "(I)V" (slide-edge) (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Visibility;" "<init>" "()V")
    (java-set-field "slideEdge" "I" (dex-sget "Landroid/view/Gravity;" "BOTTOM" "I"))
    (dex-invoke-virtual this :self "setSlideEdge" "(I)V" slide-edge))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Visibility;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "slideEdge" "I" (dex-sget "Landroid/view/Gravity;" "BOTTOM" "I")))
  (:method "setSlideEdge" "(I)V" (slide-edge) (:public)
    (block break-1
      (let ((%switch-2 slide-edge))
        (tagbody
          (dex-sparse-switch %switch-2 ((3 48 5 80 8388611 8388613) case-3) (:default case-4))
          case-3
          (java-set-field "slideEdge" "I" slide-edge)
          (return-from break-1)
          case-4
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (dex-const-string "Invalid slide direction")))
          (return-from break-1)))))
  (:method "getSlideEdge" "()I" () (:public) (java-return (java-field "slideEdge" "I"))))
(java-class "Landroid/transition/Transition;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public :abstract)
    :source "android/transition/Transition.java")
  (:field "duration" "J" (:private))
  (:field "startDelay" "J" (:private))
  (:field "interpolator" "Landroid/animation/TimeInterpolator;" (:private))
  (:field "name" "Ljava/lang/String;" (:private))
  (:field "targetIds" "Ljava/util/ArrayList;" (:private))
  (:field "targets" "Ljava/util/ArrayList;" (:private))
  (:field "targetNames" "Ljava/util/ArrayList;" (:private))
  (:field "targetTypes" "Ljava/util/ArrayList;" (:private))
  (:field "listeners" "Ljava/util/ArrayList;")
  (:field "epicenterCallback" "Landroid/transition/Transition$EpicenterCallback;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "duration" "J" (dex-int-to-long -1))
    (java-set-field "startDelay" "J" (dex-int-to-long -1))
    (java-set-field "name" "Ljava/lang/String;"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getClass" "()Ljava/lang/Class;") "Ljava/lang/Class;"
        "getName" "()Ljava/lang/String;"))
    (java-set-field "targetIds" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "targets" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "targetNames" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "targetTypes" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "listeners" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "duration" "J" (dex-int-to-long -1))
    (java-set-field "startDelay" "J" (dex-int-to-long -1))
    (java-set-field "name" "Ljava/lang/String;"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getClass" "()Ljava/lang/Class;") "Ljava/lang/Class;"
        "getName" "()Ljava/lang/String;"))
    (java-set-field "targetIds" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "targets" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "targetNames" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "targetTypes" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "listeners" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "setDuration" "(J)Landroid/transition/Transition;" (duration) (:public)
    (java-set-field "duration" "J" duration)
    (java-return this))
  (:method "getDuration" "()J" () (:public) (java-return (java-field "duration" "J")))
  (:method "setStartDelay" "(J)Landroid/transition/Transition;" (start-delay) (:public)
    (java-set-field "startDelay" "J" start-delay)
    (java-return this))
  (:method "getStartDelay" "()J" () (:public) (java-return (java-field "startDelay" "J")))
  (:method "setInterpolator" "(Landroid/animation/TimeInterpolator;)Landroid/transition/Transition;"
      (interpolator) (:public)
    (java-set-field "interpolator" "Landroid/animation/TimeInterpolator;" interpolator)
    (java-return this))
  (:method "getInterpolator" "()Landroid/animation/TimeInterpolator;" () (:public)
    (java-return (java-field "interpolator" "Landroid/animation/TimeInterpolator;")))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "getTransitionProperties" "()[Ljava/lang/String;" () (:public) (java-return 0))
  (:method "addTarget" "(I)Landroid/transition/Transition;" (target-id) (:public)
    (when (dex-if-nez target-id)
      (dex-invoke-virtual (java-field "targetIds" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z"
        (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" target-id)))
    (java-return this))
  (:method "addTarget" "(Ljava/lang/String;)Landroid/transition/Transition;" (target-name) (:public)
    (dex-invoke-virtual (java-field "targetNames" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" target-name)
    (java-return this))
  (:method "addTarget" "(Ljava/lang/Class;)Landroid/transition/Transition;" (target-type) (:public)
    (dex-invoke-virtual (java-field "targetTypes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" target-type)
    (java-return this))
  (:method "addTarget" "(Landroid/view/View;)Landroid/transition/Transition;" (target) (:public)
    (dex-invoke-virtual (java-field "targets" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" target)
    (java-return this))
  (:method "removeTarget" "(I)Landroid/transition/Transition;" (target-id) (:public)
    (dex-invoke-virtual (java-field "targetIds" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" target-id))
    (java-return this))
  (:method "removeTarget" "(Ljava/lang/String;)Landroid/transition/Transition;" (target-name) (:public)
    (dex-invoke-virtual (java-field "targetNames" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
      "(Ljava/lang/Object;)Z" target-name)
    (java-return this))
  (:method "removeTarget" "(Ljava/lang/Class;)Landroid/transition/Transition;" (target) (:public)
    (dex-invoke-virtual (java-field "targetTypes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
      "(Ljava/lang/Object;)Z" target)
    (java-return this))
  (:method "removeTarget" "(Landroid/view/View;)Landroid/transition/Transition;" (target) (:public)
    (dex-invoke-virtual (java-field "targets" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
      "(Ljava/lang/Object;)Z" target)
    (java-return this))
  (:method "excludeTarget" "(IZ)Landroid/transition/Transition;" (target-id exclude) (:public)
    (java-return this))
  (:method "excludeTarget" "(Ljava/lang/String;Z)Landroid/transition/Transition;" (target-name exclude)
      (:public)
    (java-return this))
  (:method "excludeTarget" "(Landroid/view/View;Z)Landroid/transition/Transition;" (target exclude) (:public)
    (java-return this))
  (:method "excludeTarget" "(Ljava/lang/Class;Z)Landroid/transition/Transition;" (type exclude) (:public)
    (java-return this))
  (:method "excludeChildren" "(IZ)Landroid/transition/Transition;" (target-id exclude) (:public)
    (java-return this))
  (:method "excludeChildren" "(Landroid/view/View;Z)Landroid/transition/Transition;" (target exclude)
      (:public)
    (java-return this))
  (:method "excludeChildren" "(Ljava/lang/Class;Z)Landroid/transition/Transition;" (type exclude) (:public)
    (java-return this))
  (:method "getTargetIds" "()Ljava/util/List;" () (:public)
    (java-return (java-field "targetIds" "Ljava/util/ArrayList;")))
  (:method "getTargets" "()Ljava/util/List;" () (:public)
    (java-return (java-field "targets" "Ljava/util/ArrayList;")))
  (:method "getTargetNames" "()Ljava/util/List;" () (:public)
    (java-return (java-field "targetNames" "Ljava/util/ArrayList;")))
  (:method "getTargetTypes" "()Ljava/util/List;" () (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                   (java-field "targetTypes" "Ljava/util/ArrayList;"))))
  (:method "addListener" "(Landroid/transition/Transition$TransitionListener;)Landroid/transition/Transition;"
      (listener) (:public)
    (dex-invoke-virtual (java-field "listeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" listener)
    (java-return this))
  (:method "removeListener"
      "(Landroid/transition/Transition$TransitionListener;)Landroid/transition/Transition;" (listener)
      (:public)
    (dex-invoke-virtual (java-field "listeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
      "(Ljava/lang/Object;)Z" listener)
    (java-return this))
  (:method "setEpicenterCallback" "(Landroid/transition/Transition$EpicenterCallback;)V" (epicenter-callback)
      (:public)
    (java-set-field "epicenterCallback" "Landroid/transition/Transition$EpicenterCallback;" epicenter-callback))
  (:method "getEpicenterCallback" "()Landroid/transition/Transition$EpicenterCallback;" () (:public)
    (java-return (java-field "epicenterCallback" "Landroid/transition/Transition$EpicenterCallback;")))
  (:method "getEpicenter" "()Landroid/graphics/Rect;" () (:public)
    (java-return (if (dex-if-nez (java-field "epicenterCallback"
                                   "Landroid/transition/Transition$EpicenterCallback;"))
                   (dex-invoke-virtual
                     (java-field "epicenterCallback" "Landroid/transition/Transition$EpicenterCallback;")
                     "Landroid/transition/Transition$EpicenterCallback;" "onGetEpicenter"
                     "(Landroid/transition/Transition;)Landroid/graphics/Rect;" this)
                   0)))
  (:method "runAtOnce" "()V" () ()
    (java-for-each (l "Ljava/util/ArrayList;"
                     (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                       (java-field "listeners" "Ljava/util/ArrayList;"))
                     :as "Landroid/transition/Transition$TransitionListener;" :by dex-invoke-virtual)
      (dex-invoke-interface l "Landroid/transition/Transition$TransitionListener;" "onTransitionStart"
        "(Landroid/transition/Transition;Z)V" this 0))
    (java-for-each (l-2 "Ljava/util/ArrayList;"
                     (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                       (java-field "listeners" "Ljava/util/ArrayList;"))
                     :as "Landroid/transition/Transition$TransitionListener;" :by dex-invoke-virtual)
      (dex-invoke-interface l-2 "Landroid/transition/Transition$TransitionListener;" "onTransitionEnd"
        "(Landroid/transition/Transition;Z)V" this 0)))
  (:method "clone" "()Landroid/transition/Transition;" () (:public)
    (dex-try
      (let ((t% (dex-check-cast
                  :self (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
        (dex-iput-object t% :self "targetIds" "Ljava/util/ArrayList;"
          (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
            (java-field "targetIds" "Ljava/util/ArrayList;")))
        (dex-iput-object t% :self "targets" "Ljava/util/ArrayList;"
          (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
            (java-field "targets" "Ljava/util/ArrayList;")))
        (dex-iput-object t% :self "targetNames" "Ljava/util/ArrayList;"
          (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
            (java-field "targetNames" "Ljava/util/ArrayList;")))
        (dex-iput-object t% :self "targetTypes" "Ljava/util/ArrayList;"
          (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
            (java-field "targetTypes" "Ljava/util/ArrayList;")))
        (dex-iput-object t% :self "listeners" "Ljava/util/ArrayList;"
          (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
            (java-field "listeners" "Ljava/util/ArrayList;")))
        (java-return t%))
      (:catch ("Ljava/lang/CloneNotSupportedException;") e
        (dex-throw (java-new "Ljava/lang/AssertionError;" "(Ljava/lang/Object;)V" e)))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string
                   ("Ljava/lang/String;" (dex-invoke-virtual
                                           (dex-invoke-virtual this :self "getClass" "()Ljava/lang/Class;")
                                           "Ljava/lang/Class;" "getSimpleName" "()Ljava/lang/String;")) "@"
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                           "(I)Ljava/lang/String;"
                                           (dex-invoke-virtual this :self "hashCode" "()I")))))))
(java-class "Landroid/transition/Transition$TransitionListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/transition/Transition.java" :outer "Landroid/transition/Transition;")
  (:method "onTransitionStart" "(Landroid/transition/Transition;)V" (transition) (:public :abstract))
  (:method "onTransitionEnd" "(Landroid/transition/Transition;)V" (transition) (:public :abstract))
  (:method "onTransitionCancel" "(Landroid/transition/Transition;)V" (transition) (:public :abstract))
  (:method "onTransitionPause" "(Landroid/transition/Transition;)V" (transition) (:public :abstract))
  (:method "onTransitionResume" "(Landroid/transition/Transition;)V" (transition) (:public :abstract))
  (:method "onTransitionStart" "(Landroid/transition/Transition;Z)V" (transition is-reverse) (:public)
    (dex-invoke-interface this :self "onTransitionStart" "(Landroid/transition/Transition;)V" transition))
  (:method "onTransitionEnd" "(Landroid/transition/Transition;Z)V" (transition is-reverse) (:public)
    (dex-invoke-interface this :self "onTransitionEnd" "(Landroid/transition/Transition;)V" transition)))
(java-class "Landroid/transition/Transition$EpicenterCallback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/transition/Transition.java" :outer "Landroid/transition/Transition;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onGetEpicenter" "(Landroid/transition/Transition;)Landroid/graphics/Rect;" (transition)
      (:public :abstract)))
(java-class "Landroid/transition/TransitionManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/transition/TransitionManager.java")
  (:field "transitions" "Ljava/util/HashMap;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "transitions" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "beginDelayedTransition" "(Landroid/view/ViewGroup;)V" (scene-root) (:public :static)
    (dex-invoke-static :self "beginDelayedTransition"
      "(Landroid/view/ViewGroup;Landroid/transition/Transition;)V" scene-root 0))
  (:method "beginDelayedTransition" "(Landroid/view/ViewGroup;Landroid/transition/Transition;)V"
      (scene-root transition) (:public :static)
    (when (or (dex-if-eqz transition) (dex-if-eqz scene-root)) (java-return))
    (let ((t% (dex-invoke-virtual transition "Landroid/transition/Transition;" "clone"
                "()Landroid/transition/Transition;")))
      (dex-invoke-virtual scene-root "Landroid/view/ViewGroup;" "post" "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-virtual "Landroid/transition/Transition;" "runAtOnce" "()V") t%))))
  (:method "endTransitions" "(Landroid/view/ViewGroup;)V" (scene-root) (:public :static))
  (:method "go" "(Landroid/transition/Scene;)V" (scene) (:public :static)
    (dex-invoke-static :self "go" "(Landroid/transition/Scene;Landroid/transition/Transition;)V" scene
      (java-new "Landroid/transition/AutoTransition;" "()V")))
  (:method "go" "(Landroid/transition/Scene;Landroid/transition/Transition;)V" (scene transition)
      (:public :static)
    (dex-invoke-virtual scene "Landroid/transition/Scene;" "enter" "()V")
    (when (dex-if-nez transition)
      (dex-invoke-virtual
        (dex-invoke-virtual scene "Landroid/transition/Scene;" "getSceneRoot" "()Landroid/view/ViewGroup;")
        "Landroid/view/ViewGroup;" "post" "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-virtual "Landroid/transition/Transition;" "runAtOnce" "()V")
          (dex-invoke-virtual transition "Landroid/transition/Transition;" "clone"
            "()Landroid/transition/Transition;")))))
  (:method "setTransition" "(Landroid/transition/Scene;Landroid/transition/Transition;)V" (scene transition)
      (:public)
    (dex-check-cast "Landroid/transition/Transition;"
      (dex-invoke-virtual (java-field "transitions" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" scene transition)))
  (:method "setTransition"
      "(Landroid/transition/Scene;Landroid/transition/Scene;Landroid/transition/Transition;)V"
      (from-scene to-scene transition) (:public)
    (dex-check-cast "Landroid/transition/Transition;"
      (dex-invoke-virtual (java-field "transitions" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" to-scene transition)))
  (:method "transitionTo" "(Landroid/transition/Scene;)V" (scene) (:public)
    (dex-invoke-static :self "go" "(Landroid/transition/Scene;Landroid/transition/Transition;)V" scene
      (dex-check-cast "Landroid/transition/Transition;"
        (dex-invoke-virtual (java-field "transitions" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
          "(Ljava/lang/Object;)Ljava/lang/Object;" scene)))))
(java-class "Landroid/transition/TransitionSet;"
  (:super "Landroid/transition/Transition;" :access (:public) :source "android/transition/TransitionSet.java")
  (:field "ORDERING_TOGETHER" "I" (:public :static :final) 0)
  (:field "ORDERING_SEQUENTIAL" "I" (:public :static :final) 1)
  (:field "transitions" "Ljava/util/ArrayList;" (:private))
  (:field "ordering" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Transition;" "<init>" "()V")
    (java-set-field "transitions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "ordering" "I" (dex-sget :self "ORDERING_TOGETHER" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Transition;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "transitions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "ordering" "I" (dex-sget :self "ORDERING_TOGETHER" "I")))
  (:method "setOrdering" "(I)Landroid/transition/TransitionSet;" (ordering) (:public)
    (when (and
            (dex-if-ne ordering (dex-sget :self "ORDERING_TOGETHER" "I"))
            (dex-if-ne ordering (dex-sget :self "ORDERING_SEQUENTIAL" "I")))
      (dex-throw (java-new "Landroid/util/AndroidRuntimeException;" "(Ljava/lang/String;)V"
                   (java-string "Invalid parameter for TransitionSet ordering: " ("I" ordering)))))
    (java-set-field "ordering" "I" ordering)
    (java-return this))
  (:method "getOrdering" "()I" () (:public) (java-return (java-field "ordering" "I")))
  (:method "addTransition" "(Landroid/transition/Transition;)Landroid/transition/TransitionSet;" (transition)
      (:public)
    (when (dex-if-nez transition)
      (progn
        (dex-invoke-virtual (java-field "transitions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
          "(Ljava/lang/Object;)Z" transition)
        (when (dex-if-gez (dex-cmp-long (dex-invoke-virtual this :self "getDuration" "()J")
                            (dex-int-to-long 0)))
          (dex-invoke-virtual transition "Landroid/transition/Transition;" "setDuration"
            "(J)Landroid/transition/Transition;" (dex-invoke-virtual this :self "getDuration" "()J")))
        (when (dex-if-nez (dex-invoke-virtual this :self "getInterpolator"
                            "()Landroid/animation/TimeInterpolator;"))
          (dex-invoke-virtual transition "Landroid/transition/Transition;" "setInterpolator"
            "(Landroid/animation/TimeInterpolator;)Landroid/transition/Transition;"
            (dex-invoke-virtual this :self "getInterpolator" "()Landroid/animation/TimeInterpolator;")))))
    (java-return this))
  (:method "removeTransition" "(Landroid/transition/Transition;)Landroid/transition/TransitionSet;"
      (transition) (:public)
    (dex-invoke-virtual (java-field "transitions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
      "(Ljava/lang/Object;)Z" transition)
    (java-return this))
  (:method "getTransitionCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "transitions" "Ljava/util/ArrayList;")
                   "Ljava/util/ArrayList;" "size" "()I")))
  (:method "getTransitionAt" "(I)Landroid/transition/Transition;" (index) (:public)
    (java-return (if (and
                       (dex-if-gez index)
                       (dex-if-lt index (dex-invoke-virtual (java-field "transitions" "Ljava/util/ArrayList;")
                                          "Ljava/util/ArrayList;" "size" "()I")))
                   (dex-check-cast "Landroid/transition/Transition;"
                     (dex-invoke-virtual (java-field "transitions" "Ljava/util/ArrayList;")
                       "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" index))
                   0)))
  (:method "setDuration" "(J)Landroid/transition/TransitionSet;" (duration) (:public)
    (dex-invoke-super this "Landroid/transition/Transition;" "setDuration"
      "(J)Landroid/transition/Transition;" duration)
    (when (dex-if-gez (dex-cmp-long duration (dex-int-to-long 0)))
      (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                       :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
        (dex-invoke-virtual t% "Landroid/transition/Transition;" "setDuration"
          "(J)Landroid/transition/Transition;" duration)))
    (java-return this))
  (:method "setStartDelay" "(J)Landroid/transition/TransitionSet;" (start-delay) (:public)
    (dex-invoke-super this "Landroid/transition/Transition;" "setStartDelay"
      "(J)Landroid/transition/Transition;" start-delay)
    (java-return this))
  (:method "setInterpolator" "(Landroid/animation/TimeInterpolator;)Landroid/transition/TransitionSet;"
      (interpolator) (:public)
    (dex-invoke-super this "Landroid/transition/Transition;" "setInterpolator"
      "(Landroid/animation/TimeInterpolator;)Landroid/transition/Transition;" interpolator)
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                     :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
      (dex-invoke-virtual t% "Landroid/transition/Transition;" "setInterpolator"
        "(Landroid/animation/TimeInterpolator;)Landroid/transition/Transition;" interpolator))
    (java-return this))
  (:method "addTarget" "(Landroid/view/View;)Landroid/transition/TransitionSet;" (target) (:public)
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                     :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
      (dex-invoke-virtual t% "Landroid/transition/Transition;" "addTarget"
        "(Landroid/view/View;)Landroid/transition/Transition;" target))
    (dex-invoke-super this "Landroid/transition/Transition;" "addTarget"
      "(Landroid/view/View;)Landroid/transition/Transition;" target)
    (java-return this))
  (:method "addTarget" "(I)Landroid/transition/TransitionSet;" (target-id) (:public)
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                     :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
      (dex-invoke-virtual t% "Landroid/transition/Transition;" "addTarget"
        "(I)Landroid/transition/Transition;" target-id))
    (dex-invoke-super this "Landroid/transition/Transition;" "addTarget" "(I)Landroid/transition/Transition;"
      target-id)
    (java-return this))
  (:method "addTarget" "(Ljava/lang/String;)Landroid/transition/TransitionSet;" (target-name) (:public)
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                     :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
      (dex-invoke-virtual t% "Landroid/transition/Transition;" "addTarget"
        "(Ljava/lang/String;)Landroid/transition/Transition;" target-name))
    (dex-invoke-super this "Landroid/transition/Transition;" "addTarget"
      "(Ljava/lang/String;)Landroid/transition/Transition;" target-name)
    (java-return this))
  (:method "addTarget" "(Ljava/lang/Class;)Landroid/transition/TransitionSet;" (target-type) (:public)
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                     :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
      (dex-invoke-virtual t% "Landroid/transition/Transition;" "addTarget"
        "(Ljava/lang/Class;)Landroid/transition/Transition;" target-type))
    (dex-invoke-super this "Landroid/transition/Transition;" "addTarget"
      "(Ljava/lang/Class;)Landroid/transition/Transition;" target-type)
    (java-return this))
  (:method "removeTarget" "(Landroid/view/View;)Landroid/transition/TransitionSet;" (target) (:public)
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                     :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
      (dex-invoke-virtual t% "Landroid/transition/Transition;" "removeTarget"
        "(Landroid/view/View;)Landroid/transition/Transition;" target))
    (dex-invoke-super this "Landroid/transition/Transition;" "removeTarget"
      "(Landroid/view/View;)Landroid/transition/Transition;" target)
    (java-return this))
  (:method "removeTarget" "(I)Landroid/transition/TransitionSet;" (target-id) (:public)
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                     :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
      (dex-invoke-virtual t% "Landroid/transition/Transition;" "removeTarget"
        "(I)Landroid/transition/Transition;" target-id))
    (dex-invoke-super this "Landroid/transition/Transition;" "removeTarget"
      "(I)Landroid/transition/Transition;" target-id)
    (java-return this))
  (:method "removeTarget" "(Ljava/lang/String;)Landroid/transition/TransitionSet;" (target-name) (:public)
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                     :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
      (dex-invoke-virtual t% "Landroid/transition/Transition;" "removeTarget"
        "(Ljava/lang/String;)Landroid/transition/Transition;" target-name))
    (dex-invoke-super this "Landroid/transition/Transition;" "removeTarget"
      "(Ljava/lang/String;)Landroid/transition/Transition;" target-name)
    (java-return this))
  (:method "removeTarget" "(Ljava/lang/Class;)Landroid/transition/TransitionSet;" (target) (:public)
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                     :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
      (dex-invoke-virtual t% "Landroid/transition/Transition;" "removeTarget"
        "(Ljava/lang/Class;)Landroid/transition/Transition;" target))
    (dex-invoke-super this "Landroid/transition/Transition;" "removeTarget"
      "(Ljava/lang/Class;)Landroid/transition/Transition;" target)
    (java-return this))
  (:method "addListener"
      "(Landroid/transition/Transition$TransitionListener;)Landroid/transition/TransitionSet;" (listener)
      (:public)
    (dex-invoke-super this "Landroid/transition/Transition;" "addListener"
      "(Landroid/transition/Transition$TransitionListener;)Landroid/transition/Transition;" listener)
    (java-return this))
  (:method "removeListener"
      "(Landroid/transition/Transition$TransitionListener;)Landroid/transition/TransitionSet;" (listener)
      (:public)
    (dex-invoke-super this "Landroid/transition/Transition;" "removeListener"
      "(Landroid/transition/Transition$TransitionListener;)Landroid/transition/Transition;" listener)
    (java-return this))
  (:method "runAtOnce" "()V" () ()
    (java-for-each (l "Ljava/util/ArrayList;"
                     (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                       (dex-iget-object this "Landroid/transition/Transition;" "listeners"
                         "Ljava/util/ArrayList;")) :as "Landroid/transition/Transition$TransitionListener;"
                     :by dex-invoke-virtual)
      (dex-invoke-interface l "Landroid/transition/Transition$TransitionListener;" "onTransitionStart"
        "(Landroid/transition/Transition;Z)V" this 0))
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                     :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
      (dex-invoke-virtual t% "Landroid/transition/Transition;" "runAtOnce" "()V"))
    (java-for-each (l-2 "Ljava/util/ArrayList;"
                     (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                       (dex-iget-object this "Landroid/transition/Transition;" "listeners"
                         "Ljava/util/ArrayList;")) :as "Landroid/transition/Transition$TransitionListener;"
                     :by dex-invoke-virtual)
      (dex-invoke-interface l-2 "Landroid/transition/Transition$TransitionListener;" "onTransitionEnd"
        "(Landroid/transition/Transition;Z)V" this 0)))
  (:method "clone" "()Landroid/transition/TransitionSet;" () (:public)
    (let ((s (dex-check-cast
               :self (dex-invoke-super this "Landroid/transition/Transition;" "clone"
                       "()Landroid/transition/Transition;"))))
      (dex-iput-object s :self "transitions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
      (java-for-each (t% "Ljava/util/ArrayList;" (java-field "transitions" "Ljava/util/ArrayList;")
                       :as "Landroid/transition/Transition;" :by dex-invoke-virtual)
        (dex-invoke-virtual (dex-iget-object s :self "transitions" "Ljava/util/ArrayList;")
          "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
          (dex-invoke-virtual t% "Landroid/transition/Transition;" "clone" "()Landroid/transition/Transition;")))
      (java-return s))))
(java-class "Landroid/transition/Visibility;"
  (:super "Landroid/transition/Transition;" :access (:public :abstract)
    :source "android/transition/Visibility.java")
  (:field "MODE_IN" "I" (:public :static :final) 1)
  (:field "MODE_OUT" "I" (:public :static :final) 2)
  (:field "mode" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Transition;" "<init>" "()V")
    (java-set-field "mode" "I" (dex-or-int (dex-sget :self "MODE_IN" "I") (dex-sget :self "MODE_OUT" "I"))))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/transition/Transition;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "mode" "I" (dex-or-int (dex-sget :self "MODE_IN" "I") (dex-sget :self "MODE_OUT" "I"))))
  (:method "setMode" "(I)V" (mode) (:public)
    (when (dex-if-nez (dex-and-int mode (dex-not-int (dex-or-int (dex-sget :self "MODE_IN" "I")
                                                       (dex-sget :self "MODE_OUT" "I")))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Only MODE_IN and MODE_OUT flags are allowed"))))
    (java-set-field "mode" "I" mode))
  (:method "getMode" "()I" () (:public) (java-return (java-field "mode" "I"))))
