;;;; android-animation.lisp - Java classes of android-animation, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/animation/Animator;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public :abstract)
    :source "android/animation/Animator.java")
  (:field "DURATION_INFINITE" "J" (:public :static :final) -1)
  (:field "listeners" "Ljava/util/ArrayList;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "start" "()V" () (:public))
  (:method "cancel" "()V" () (:public))
  (:method "end" "()V" () (:public))
  (:method "pause" "()V" () (:public))
  (:method "resume" "()V" () (:public))
  (:method "isPaused" "()Z" () (:public) (java-return 0))
  (:method "getStartDelay" "()J" () (:public :abstract))
  (:method "setStartDelay" "(J)V" (start-delay) (:public :abstract))
  (:method "setDuration" "(J)Landroid/animation/Animator;" (duration) (:public :abstract))
  (:method "getDuration" "()J" () (:public :abstract))
  (:method "getTotalDuration" "()J" () (:public)
    (java-return (dex-add-long (dex-invoke-virtual this :self "getStartDelay" "()J")
                   (dex-invoke-virtual this :self "getDuration" "()J"))))
  (:method "setInterpolator" "(Landroid/animation/TimeInterpolator;)V" (value) (:public :abstract))
  (:method "getInterpolator" "()Landroid/animation/TimeInterpolator;" () (:public) (java-return 0))
  (:method "isRunning" "()Z" () (:public :abstract))
  (:method "isStarted" "()Z" () (:public) (java-return (dex-invoke-virtual this :self "isRunning" "()Z")))
  (:method "addListener" "(Landroid/animation/Animator$AnimatorListener;)V" (listener) (:public)
    (when (dex-if-eqz (java-field "listeners" "Ljava/util/ArrayList;"))
      (java-set-field "listeners" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
    (dex-invoke-virtual (java-field "listeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" listener))
  (:method "removeListener" "(Landroid/animation/Animator$AnimatorListener;)V" (listener) (:public)
    (when (dex-if-nez (java-field "listeners" "Ljava/util/ArrayList;"))
      (dex-invoke-virtual (java-field "listeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
        "(Ljava/lang/Object;)Z" listener)))
  (:method "getListeners" "()Ljava/util/ArrayList;" () (:public)
    (java-return (java-field "listeners" "Ljava/util/ArrayList;")))
  (:method "addPauseListener" "(Landroid/animation/Animator$AnimatorPauseListener;)V" (listener) (:public))
  (:method "removePauseListener" "(Landroid/animation/Animator$AnimatorPauseListener;)V" (listener) (:public))
  (:method "removeAllListeners" "()V" () (:public) (java-set-field "listeners" "Ljava/util/ArrayList;" 0))
  (:method "setTarget" "(Ljava/lang/Object;)V" (target) (:public))
  (:method "setupStartValues" "()V" () (:public))
  (:method "setupEndValues" "()V" () (:public))
  (:method "clone" "()Landroid/animation/Animator;" () (:public)
    (dex-try
      (java-return (dex-check-cast
                     :self (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;")))
      (:catch ("Ljava/lang/CloneNotSupportedException;") e
        (dex-throw (java-new "Ljava/lang/AssertionError;" "(Ljava/lang/Object;)V" e))))))
(java-class "Landroid/animation/Animator$AnimatorListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/animation/Animator.java" :outer "Landroid/animation/Animator;")
  (:method "onAnimationStart" "(Landroid/animation/Animator;Z)V" (animation is-reverse) (:public)
    (dex-invoke-interface this :self "onAnimationStart" "(Landroid/animation/Animator;)V" animation))
  (:method "onAnimationEnd" "(Landroid/animation/Animator;Z)V" (animation is-reverse) (:public)
    (dex-invoke-interface this :self "onAnimationEnd" "(Landroid/animation/Animator;)V" animation))
  (:method "onAnimationStart" "(Landroid/animation/Animator;)V" (animation) (:public :abstract))
  (:method "onAnimationEnd" "(Landroid/animation/Animator;)V" (animation) (:public :abstract))
  (:method "onAnimationCancel" "(Landroid/animation/Animator;)V" (animation) (:public :abstract))
  (:method "onAnimationRepeat" "(Landroid/animation/Animator;)V" (animation) (:public :abstract)))
(java-class "Landroid/animation/Animator$AnimatorPauseListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/animation/Animator.java" :outer "Landroid/animation/Animator;")
  (:method "onAnimationPause" "(Landroid/animation/Animator;)V" (animation) (:public :abstract))
  (:method "onAnimationResume" "(Landroid/animation/Animator;)V" (animation) (:public :abstract)))
(java-class "Landroid/animation/AnimatorInflater;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/animation/AnimatorInflater.java")
  (:field "ANDROID" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "http://schemas.android.com/apk/res/android"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "loadAnimator" "(Landroid/content/Context;I)Landroid/animation/Animator;" (context id)
      (:public :static)
    :form
    (let ((n 0))
      (block method
        (dex-try-with ((p (dex-invoke-virtual
                            (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
                              "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;"
                            "getAnimation" "(I)Landroid/content/res/XmlResourceParser;" id)))
          (let ((e 0))
            (java-loop ((and
                          (dex-if-ne
                            (setq e (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "next"
                                      "()I")) (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                          (dex-if-ne e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I")))))
            (when (dex-if-ne e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
              (dex-throw (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                           (java-string "Animator resource ID #0x"
                             ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                                     "(I)Ljava/lang/String;" id))))))
            (java-return (dex-invoke-static :self "read"
                           "(Landroid/content/Context;Landroid/content/res/XmlResourceParser;)Landroid/animation/Animator;"
                           context p)))
          (:catch ("Ljava/lang/Exception;") ex
            (when (java-instance n "Landroid/content/res/Resources$NotFoundException;" ex) (dex-throw n))
            (let ((n-2 (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                         (java-string "Can't load animation resource ID #0x"
                           ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                                   "(I)Ljava/lang/String;" id))))))
              (dex-invoke-virtual n-2 "Landroid/content/res/Resources$NotFoundException;" "initCause"
                "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" ex)
              (dex-throw n-2)))))))
  (:method "loadStateListAnimator" "(Landroid/content/Context;I)Landroid/animation/StateListAnimator;"
      (context id) (:public :static)
    :form
    (let ((n 0))
      (block method
        (dex-try-with ((p (dex-invoke-virtual
                            (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
                              "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;"
                            "getAnimation" "(I)Landroid/content/res/XmlResourceParser;" id)))
          (let ((list (java-new "Landroid/animation/StateListAnimator;" "()V")))
            (let ((e 0))
              (java-loop ((dex-if-ne
                            (setq e (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "next"
                                      "()I")) (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I")))
                (when (or
                        (dex-if-ne e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                        (not (dex-if-nez (dex-invoke-virtual
                                           (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                             "getName" "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                           "(Ljava/lang/Object;)Z" (dex-const-string "item")))))
                  (return-from continue))
                (let ((states (java-new "Ljava/util/ArrayList;" "()V")))
                  (let* ((i 0))
                    (java-loop ((dex-if-lt i (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                               "getAttributeCount" "()I"))
                                (setq i (dex-add-int i 1)))
                      (let ((name (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                    "getAttributeNameResource" "(I)I" i)))
                        (when (or
                                (dex-if-eqz name)
                                (not (dex-if-nez (dex-invoke-virtual
                                                   (dex-invoke-static "Ljava/lang/String;" "valueOf"
                                                     "(Ljava/lang/Object;)Ljava/lang/String;"
                                                     (dex-invoke-interface p
                                                       "Landroid/content/res/XmlResourceParser;"
                                                       "getAttributeName" "(I)Ljava/lang/String;" i))
                                                   "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                                                   (dex-const-string "state_")))))
                          (return-from continue))
                        (dex-invoke-virtual states "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                          (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                            (if (dex-if-nez (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                              "getAttributeBooleanValue" "(IZ)Z" i 0))
                              name
                              (dex-neg-int name)))))))
                  (let ((depth (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getDepth"
                                 "()I")))
                    (let ((animator 0))
                      (java-loop ((and
                                    (dex-if-ne
                                      (setq e (dex-invoke-interface p
                                                "Landroid/content/res/XmlResourceParser;" "next" "()I"))
                                      (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I"))
                                    (or
                                      (dex-if-ne e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))
                                      (dex-if-gt
                                        (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                          "getDepth" "()I") depth))))
                        (when (and
                                (dex-if-eq e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                                (dex-if-eqz animator))
                          (setq animator (dex-invoke-static :self "read"
                                           "(Landroid/content/Context;Landroid/content/res/XmlResourceParser;)Landroid/animation/Animator;"
                                           context p))))
                      (when (dex-if-nez animator)
                        (dex-invoke-virtual list "Landroid/animation/StateListAnimator;" "addState"
                          "([ILandroid/animation/Animator;)V"
                          (dex-invoke-interface
                            (dex-invoke-interface
                              (dex-invoke-virtual states "Ljava/util/ArrayList;" "stream"
                                "()Ljava/util/stream/Stream;") "Ljava/util/stream/Stream;" "mapToInt"
                              "(Ljava/util/function/ToIntFunction;)Ljava/util/stream/IntStream;"
                              (dex-invoke-custom "Ljava/util/function/ToIntFunction;" "applyAsInt"
                                "(Ljava/lang/Object;)I"
                                (:invoke-virtual "Ljava/lang/Integer;" "intValue" "()I")))
                            "Ljava/util/stream/IntStream;" "toArray" "()[I") animator))))))
              (java-return list)))
          (:catch ("Ljava/lang/Exception;") ex
            (when (java-instance n "Landroid/content/res/Resources$NotFoundException;" ex) (dex-throw n))
            (let ((n-2 (java-new "Landroid/content/res/Resources$NotFoundException;" "(Ljava/lang/String;)V"
                         (java-string "Can't load state list animator resource ID #0x"
                           ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                                   "(I)Ljava/lang/String;" id))))))
              (dex-invoke-virtual n-2 "Landroid/content/res/Resources$NotFoundException;" "initCause"
                "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" ex)
              (dex-throw n-2)))))))
  (:method "read"
      "(Landroid/content/Context;Landroid/content/res/XmlResourceParser;)Landroid/animation/Animator;"
      (context p) (:private :static)
    :form
    (let ((s-2 0) (o 0))
      (block method
        (let ((tag (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getName"
                     "()Ljava/lang/String;")))
          (let ((depth (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getDepth" "()I")))
            (let ((children (java-new "Ljava/util/ArrayList;" "()V")))
              (let ((holders (java-new "Ljava/util/ArrayList;" "()V")))
                (let ((result 0))
                  (if (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals"
                                    "(Ljava/lang/Object;)Z" (dex-const-string "set")))
                    (let ((s (java-new "Landroid/animation/AnimatorSet;" "()V"))) (setq result s))
                    (let ((v (if (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals"
                                               "(Ljava/lang/Object;)Z" (dex-const-string "objectAnimator")))
                               (java-new "Landroid/animation/ObjectAnimator;" "()V")
                               (java-new "Landroid/animation/ValueAnimator;" "()V"))))
                      (dex-invoke-virtual v "Landroid/animation/ValueAnimator;" "setDuration"
                        "(J)Landroid/animation/ValueAnimator;"
                        (dex-int-to-long (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                           "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                                           (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                           (dex-const-string "duration") 300)))
                      (dex-invoke-virtual v "Landroid/animation/ValueAnimator;" "setStartDelay" "(J)V"
                        (dex-int-to-long (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                           "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                                           (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                           (dex-const-string "startOffset") 0)))
                      (dex-invoke-virtual v "Landroid/animation/ValueAnimator;" "setRepeatCount" "(I)V"
                        (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                          "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                          (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                          (dex-const-string "repeatCount") 0))
                      (dex-invoke-virtual v "Landroid/animation/ValueAnimator;" "setRepeatMode" "(I)V"
                        (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                          "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                          (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                          (dex-const-string "repeatMode")
                          (dex-sget "Landroid/animation/ValueAnimator;" "RESTART" "I")))
                      (let ((interpolator (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                            "getAttributeResourceValue"
                                            "(Ljava/lang/String;Ljava/lang/String;I)I"
                                            (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                            (dex-const-string "interpolator") 0)))
                        (when (dex-if-nez interpolator)
                          (dex-invoke-virtual v "Landroid/animation/ValueAnimator;" "setInterpolator"
                            "(Landroid/animation/TimeInterpolator;)V"
                            (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "loadInterpolator"
                              "(Landroid/content/Context;I)Landroid/view/animation/Interpolator;" context
                              interpolator)))
                        (let ((h (dex-invoke-static :self "holder"
                                   "(Landroid/content/res/XmlResourceParser;Ljava/lang/String;)Landroid/animation/PropertyValuesHolder;"
                                   p (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                       "getAttributeValue"
                                       "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                       (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                       (dex-const-string "propertyName")))))
                          (when (dex-if-nez h)
                            (dex-invoke-virtual holders "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                              h))
                          (setq result v)))))
                  (let ((e 0))
                    (java-loop ((and
                                  (dex-if-ne
                                    (setq e (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                              "next" "()I"))
                                    (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_DOCUMENT" "I"))
                                  (or
                                    (dex-if-ne e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "END_TAG" "I"))
                                    (dex-if-gt
                                      (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                        "getDepth" "()I") depth))))
                      (when (dex-if-ne e (dex-sget "Lorg/xmlpull/v1/XmlPullParser;" "START_TAG" "I"))
                        (return-from continue))
                      (if (dex-if-nez (dex-invoke-virtual
                                        (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                          "getName" "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                        "(Ljava/lang/Object;)Z" (dex-const-string "propertyValuesHolder")))
                        (let ((h-2 (dex-invoke-static :self "holder"
                                     "(Landroid/content/res/XmlResourceParser;Ljava/lang/String;)Landroid/animation/PropertyValuesHolder;"
                                     p (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                         "getAttributeValue"
                                         "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                         (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                         (dex-const-string "propertyName")))))
                          (when (dex-if-nez h-2)
                            (dex-invoke-virtual holders "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                              h-2)))
                        (when (dex-if-nez (dex-instance-of result "Landroid/animation/AnimatorSet;"))
                          (dex-invoke-virtual children "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                            (dex-invoke-static :self "read"
                              "(Landroid/content/Context;Landroid/content/res/XmlResourceParser;)Landroid/animation/Animator;"
                              context p)))))
                    (if (java-instance s-2 "Landroid/animation/AnimatorSet;" result)
                      (let ((items (dex-check-cast "[Landroid/animation/Animator;"
                                     (dex-invoke-virtual children "Ljava/util/ArrayList;" "toArray"
                                       "([Ljava/lang/Object;)[Ljava/lang/Object;"
                                       (dex-new-array "[Landroid/animation/Animator;" 0)))))
                        (if (dex-if-eq
                              (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;"
                                "getAttributeIntValue" "(Ljava/lang/String;Ljava/lang/String;I)I"
                                (dex-sget-object :self "ANDROID" "Ljava/lang/String;")
                                (dex-const-string "ordering") 0) 1)
                          (dex-invoke-virtual s-2 "Landroid/animation/AnimatorSet;" "playSequentially"
                            "([Landroid/animation/Animator;)V" items)
                          (dex-invoke-virtual s-2 "Landroid/animation/AnimatorSet;" "playTogether"
                            "([Landroid/animation/Animator;)V" items)))
                      (when (not (dex-if-nez (dex-invoke-virtual holders "Ljava/util/ArrayList;" "isEmpty"
                                               "()Z")))
                        (progn
                          (dex-invoke-virtual (dex-check-cast "Landroid/animation/ValueAnimator;" result)
                            "Landroid/animation/ValueAnimator;" "setValues"
                            "([Landroid/animation/PropertyValuesHolder;)V"
                            (dex-check-cast "[Landroid/animation/PropertyValuesHolder;"
                              (dex-invoke-virtual holders "Ljava/util/ArrayList;" "toArray"
                                "([Ljava/lang/Object;)[Ljava/lang/Object;"
                                (dex-new-array "[Landroid/animation/PropertyValuesHolder;" 0))))
                          (when (and
                                  (java-instance o "Landroid/animation/ObjectAnimator;" result)
                                  (dex-if-eqz (dex-invoke-virtual o "Landroid/animation/ObjectAnimator;"
                                                "getPropertyName" "()Ljava/lang/String;")))
                            (dex-invoke-virtual o "Landroid/animation/ObjectAnimator;" "setPropertyName"
                              "(Ljava/lang/String;)V"
                              (dex-invoke-virtual
                                (dex-check-cast "Landroid/animation/PropertyValuesHolder;"
                                  (dex-invoke-virtual holders "Ljava/util/ArrayList;" "get"
                                    "(I)Ljava/lang/Object;" 0)) "Landroid/animation/PropertyValuesHolder;"
                                "getPropertyName" "()Ljava/lang/String;"))))))
                    (java-return result))))))))))
  (:method "holder"
      "(Landroid/content/res/XmlResourceParser;Ljava/lang/String;)Landroid/animation/PropertyValuesHolder;"
      (p name) (:private :static)
    (let ((type (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeIntValue"
                  "(Ljava/lang/String;Ljava/lang/String;I)I"
                  (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "valueType") 0)))
      (let ((from (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeValue"
                    "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                    (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "valueFrom"))))
        (let ((to (dex-invoke-interface p "Landroid/content/res/XmlResourceParser;" "getAttributeValue"
                    "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                    (dex-sget-object :self "ANDROID" "Ljava/lang/String;") (dex-const-string "valueTo"))))
          (when (and (dex-if-eqz to) (dex-if-eqz from)) (java-return 0))
          (let ((color (b2i (or
                              (or
                                (dex-if-eq type 3)
                                (and
                                  (dex-if-nez to)
                                  (dex-if-nez (dex-invoke-virtual to "Ljava/lang/String;" "startsWith"
                                                "(Ljava/lang/String;)Z" (dex-const-string "#")))))
                              (and
                                (dex-if-nez from)
                                (dex-if-nez (dex-invoke-virtual from "Ljava/lang/String;" "startsWith"
                                              "(Ljava/lang/String;)Z" (dex-const-string "#"))))))))
            (setq name (if (dex-if-nez name) name (dex-const-string "")))
            (when (or (dex-if-nez color) (dex-if-eq type 1))
              (let ((v (if (and (dex-if-nez from) (dex-if-nez to))
                         (java-array "[I"
                           (dex-double-to-int (dex-invoke-static :self "number" "(Ljava/lang/String;Z)D" from
                                                color))
                           (dex-double-to-int (dex-invoke-static :self "number" "(Ljava/lang/String;Z)D" to
                                                color)))
                         (java-array "[I" (dex-double-to-int (dex-invoke-static :self "number"
                                                               "(Ljava/lang/String;Z)D"
                                                               (if (dex-if-nez to) to from) color))))))
                (let ((h (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofInt"
                           "(Ljava/lang/String;[I)Landroid/animation/PropertyValuesHolder;" name v)))
                  (when (dex-if-nez color)
                    (dex-invoke-virtual h "Landroid/animation/PropertyValuesHolder;" "setEvaluator"
                      "(Landroid/animation/TypeEvaluator;)V"
                      (dex-invoke-static "Landroid/animation/ArgbEvaluator;" "getInstance"
                        "()Landroid/animation/ArgbEvaluator;")))
                  (java-return h))))
            (let ((v-2 (if (and (dex-if-nez from) (dex-if-nez to))
                         (java-array "[F"
                           (dex-double-to-float (dex-invoke-static :self "number" "(Ljava/lang/String;Z)D"
                                                  from 0))
                           (dex-double-to-float (dex-invoke-static :self "number" "(Ljava/lang/String;Z)D" to
                                                  0)))
                         (java-array "[F" (dex-double-to-float (dex-invoke-static :self "number"
                                                                 "(Ljava/lang/String;Z)D"
                                                                 (if (dex-if-nez to) to from) 0))))))
              (java-return (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofFloat"
                             "(Ljava/lang/String;[F)Landroid/animation/PropertyValuesHolder;" name v-2))))))))
  (:method "number" "(Ljava/lang/String;Z)D" (s color) (:private :static)
    (dex-try
      (progn
        (when (dex-if-nez (dex-invoke-virtual s "Ljava/lang/String;" "startsWith" "(Ljava/lang/String;)Z"
                            (dex-const-string "#")))
          (let ((v (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;I)J"
                     (dex-invoke-virtual s "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" 1) 16)))
            (java-return (dex-int-to-double (dex-long-to-int (if (dex-if-le
                                                                   (dex-invoke-virtual s "Ljava/lang/String;"
                                                                     "length" "()I") 7)
                                                               (dex-or-long v 4278190080)
                                                               v))))))
        (let ((end 0))
          (java-loop ((and
                        (dex-if-lt end (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I"))
                        (dex-if-gez (dex-invoke-virtual (dex-const-string "+-.0123456789eE")
                                      "Ljava/lang/String;" "indexOf" "(I)I"
                                      (dex-invoke-virtual s "Ljava/lang/String;" "charAt" "(I)C" end)))))
            (setq end (dex-add-int end 1)))
          (let ((v-2 (dex-invoke-static "Ljava/lang/Double;" "parseDouble" "(Ljava/lang/String;)D"
                       (dex-invoke-virtual s "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0 end))))
            (let ((unit (dex-invoke-virtual s "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" end)))
              (when (or
                      (or
                        (dex-if-nez (dex-invoke-virtual unit "Ljava/lang/String;" "equals"
                                      "(Ljava/lang/Object;)Z" (dex-const-string "dip")))
                        (dex-if-nez (dex-invoke-virtual unit "Ljava/lang/String;" "equals"
                                      "(Ljava/lang/Object;)Z" (dex-const-string "dp"))))
                      (dex-if-nez (dex-invoke-virtual unit "Ljava/lang/String;" "equals"
                                    "(Ljava/lang/Object;)Z" (dex-const-string "sp"))))
                (setq v-2 (dex-mul-double v-2 (dex-float-to-double (dex-iget
                                                                     (dex-invoke-static "Lsnx/android/Device;"
                                                                       "metrics"
                                                                       "()Landroid/util/DisplayMetrics;")
                                                                     "Landroid/util/DisplayMetrics;" "density"
                                                                     "F")))))
              (java-return v-2)))))
      (:catch ("Ljava/lang/RuntimeException;") e (java-return (dex-int-to-double 0))))))
(java-class "Landroid/animation/AnimatorListenerAdapter;"
  (:super "Ljava/lang/Object;"
    :interfaces
    ("Landroid/animation/Animator$AnimatorListener;" "Landroid/animation/Animator$AnimatorPauseListener;")
    :access (:public :abstract) :source "android/animation/AnimatorListenerAdapter.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onAnimationCancel" "(Landroid/animation/Animator;)V" (animation) (:public))
  (:method "onAnimationEnd" "(Landroid/animation/Animator;)V" (animation) (:public))
  (:method "onAnimationRepeat" "(Landroid/animation/Animator;)V" (animation) (:public))
  (:method "onAnimationStart" "(Landroid/animation/Animator;)V" (animation) (:public))
  (:method "onAnimationPause" "(Landroid/animation/Animator;)V" (animation) (:public))
  (:method "onAnimationResume" "(Landroid/animation/Animator;)V" (animation) (:public)))
(java-class "Landroid/animation/AnimatorSet;"
  (:super "Landroid/animation/Animator;" :access (:public :final) :source "android/animation/AnimatorSet.java")
  (:field "nodes" "Ljava/util/ArrayList;" (:private))
  (:field "after" "Ljava/util/ArrayList;" (:private))
  (:field "done" "Ljava/util/ArrayList;" (:private))
  (:field "duration" "J" (:private))
  (:field "startDelay" "J" (:private))
  (:field "interpolator" "Landroid/animation/TimeInterpolator;" (:private))
  (:field "started" "Z" (:private))
  (:field "childListener" "Landroid/animation/AnimatorListenerAdapter;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/animation/Animator;" "<init>" "()V")
    (java-set-field "nodes" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "after" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "done" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "duration" "J" (dex-int-to-long -1))
    (java-set-field "childListener" "Landroid/animation/AnimatorListenerAdapter;"
      (java-new "Landroid/animation/AnimatorSet$1;" "(Landroid/animation/AnimatorSet;)V" this)))
  (:method "add" "(Landroid/animation/Animator;Landroid/animation/Animator;)V" (a dependency) (:private)
    (let ((i (dex-invoke-virtual (java-field "nodes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
               "indexOf" "(Ljava/lang/Object;)I" a)))
      (if (dex-if-ltz i)
        (progn
          (dex-invoke-virtual (java-field "nodes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
            "(Ljava/lang/Object;)Z" a)
          (dex-invoke-virtual (java-field "after" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
            "(Ljava/lang/Object;)Z" dependency))
        (when (dex-if-nez dependency)
          (dex-check-cast "Landroid/animation/Animator;"
            (dex-invoke-virtual (java-field "after" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "set"
              "(ILjava/lang/Object;)Ljava/lang/Object;" i dependency))))))
  (:method "play" "(Landroid/animation/Animator;)Landroid/animation/AnimatorSet$Builder;" (anim) (:public)
    (java-return (if (dex-if-nez anim)
                   (java-new "Landroid/animation/AnimatorSet$Builder;"
                     "(Landroid/animation/AnimatorSet;Landroid/animation/Animator;)V" this anim)
                   0)))
  (:method "playTogether" "([Landroid/animation/Animator;)V" (items) (:public :varargs)
    (java-for-each (a "[Landroid/animation/Animator;" items)
      (dex-invoke-direct this :self "add" "(Landroid/animation/Animator;Landroid/animation/Animator;)V" a 0)))
  (:method "playTogether" "(Ljava/util/Collection;)V" (items) (:public)
    (java-for-each (a "Ljava/util/Collection;" items :as "Landroid/animation/Animator;")
      (dex-invoke-direct this :self "add" "(Landroid/animation/Animator;Landroid/animation/Animator;)V" a 0)))
  (:method "playSequentially" "([Landroid/animation/Animator;)V" (items) (:public :varargs)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length items)) (setq i (dex-add-int i 1)))
        (dex-invoke-direct this :self "add" "(Landroid/animation/Animator;Landroid/animation/Animator;)V"
          (dex-aget-object items i) (if (dex-if-gtz i) (dex-aget-object items (dex-sub-int i 1)) 0)))))
  (:method "playSequentially" "(Ljava/util/List;)V" (items) (:public)
    (dex-invoke-virtual this :self "playSequentially" "([Landroid/animation/Animator;)V"
      (dex-check-cast "[Landroid/animation/Animator;"
        (dex-invoke-interface items "Ljava/util/List;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
          (dex-new-array "[Landroid/animation/Animator;" 0)))))
  (:method "getChildAnimations" "()Ljava/util/ArrayList;" () (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                   (java-field "nodes" "Ljava/util/ArrayList;"))))
  (:method "setDuration" "(J)Landroid/animation/AnimatorSet;" (duration) (:public)
    (when (dex-if-ltz (dex-cmp-long duration (dex-int-to-long 0)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "duration must be a value of zero or greater"))))
    (java-set-field "duration" "J" duration)
    (java-return this))
  (:method "getDuration" "()J" () (:public) (java-return (java-field "duration" "J")))
  (:method "getStartDelay" "()J" () (:public) (java-return (java-field "startDelay" "J")))
  (:method "setStartDelay" "(J)V" (start-delay) (:public) (java-set-field "startDelay" "J" start-delay))
  (:method "setInterpolator" "(Landroid/animation/TimeInterpolator;)V" (interpolator) (:public)
    (java-set-field "interpolator" "Landroid/animation/TimeInterpolator;" interpolator))
  (:method "getInterpolator" "()Landroid/animation/TimeInterpolator;" () (:public)
    (java-return (java-field "interpolator" "Landroid/animation/TimeInterpolator;")))
  (:method "setTarget" "(Ljava/lang/Object;)V" (target) (:public)
    (java-for-each (a "Ljava/util/ArrayList;" (java-field "nodes" "Ljava/util/ArrayList;")
                     :as "Landroid/animation/Animator;" :by dex-invoke-virtual)
      (dex-invoke-virtual a "Landroid/animation/Animator;" "setTarget" "(Ljava/lang/Object;)V" target)))
  (:method "isStarted" "()Z" () (:public) (java-return (java-field "started" "Z")))
  (:method "isRunning" "()Z" () (:public)
    (java-for-each (a "Ljava/util/ArrayList;" (java-field "nodes" "Ljava/util/ArrayList;")
                     :as "Landroid/animation/Animator;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-virtual a "Landroid/animation/Animator;" "isRunning" "()Z"))
        (java-return 1)))
    (java-return 0))
  (:method "start" "()V" () (:public)
    (when (dex-if-nez (java-field "started" "Z")) (java-return))
    (java-set-field "started" "Z" 1)
    (dex-invoke-virtual (java-field "done" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V")
    (java-for-each (a "Ljava/util/ArrayList;" (java-field "nodes" "Ljava/util/ArrayList;")
                     :as "Landroid/animation/Animator;" :by dex-invoke-virtual)
      (when (dex-if-gez (dex-cmp-long (java-field "duration" "J") (dex-int-to-long 0)))
        (dex-invoke-virtual a "Landroid/animation/Animator;" "setDuration" "(J)Landroid/animation/Animator;"
          (java-field "duration" "J")))
      (when (dex-if-nez (java-field "interpolator" "Landroid/animation/TimeInterpolator;"))
        (dex-invoke-virtual a "Landroid/animation/Animator;" "setInterpolator"
          "(Landroid/animation/TimeInterpolator;)V"
          (java-field "interpolator" "Landroid/animation/TimeInterpolator;")))
      (dex-invoke-virtual a "Landroid/animation/Animator;" "removeListener"
        "(Landroid/animation/Animator$AnimatorListener;)V"
        (java-field "childListener" "Landroid/animation/AnimatorListenerAdapter;"))
      (dex-invoke-virtual a "Landroid/animation/Animator;" "addListener"
        "(Landroid/animation/Animator$AnimatorListener;)V"
        (java-field "childListener" "Landroid/animation/AnimatorListenerAdapter;")))
    (when (dex-if-nez (dex-iget-object this "Landroid/animation/Animator;" "listeners" "Ljava/util/ArrayList;"))
      (java-for-each (l "Ljava/util/ArrayList;"
                       (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                         (dex-iget-object this "Landroid/animation/Animator;" "listeners"
                           "Ljava/util/ArrayList;")) :as "Landroid/animation/Animator$AnimatorListener;"
                       :by dex-invoke-virtual)
        (dex-invoke-interface l "Landroid/animation/Animator$AnimatorListener;" "onAnimationStart"
          "(Landroid/animation/Animator;)V" this)))
    (if (dex-if-gtz (dex-cmp-long (java-field "startDelay" "J") (dex-int-to-long 0)))
      (dex-invoke-virtual
        (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
          (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
        "Landroid/os/Handler;" "postDelayed" "(Ljava/lang/Runnable;J)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-virtual :self "startRoots" "()V") this)
        (java-field "startDelay" "J"))
      (dex-invoke-direct this :self "startRoots" "()V")))
  (:method "startRoots" "()V" () (:private)
    (when (not (dex-if-nez (java-field "started" "Z"))) (java-return))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "nodes" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "size" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (dex-if-eqz (dex-check-cast "Landroid/animation/Animator;"
                            (dex-invoke-virtual (java-field "after" "Ljava/util/ArrayList;")
                              "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)))
          (dex-invoke-virtual
            (dex-check-cast "Landroid/animation/Animator;"
              (dex-invoke-virtual (java-field "nodes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "get"
                "(I)Ljava/lang/Object;" i)) "Landroid/animation/Animator;" "start" "()V"))))
    (when (dex-if-nez (dex-invoke-virtual (java-field "nodes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                        "isEmpty" "()Z"))
      (dex-invoke-direct this :self "finish" "()V")))
  (:method "childEnded" "(Landroid/animation/Animator;)V" (a) (:private)
    (when (not (dex-if-nez (java-field "started" "Z"))) (java-return))
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "done" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" a)))
      (dex-invoke-virtual (java-field "done" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" a))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "nodes" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "size" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (and
                (dex-if-eq
                  (dex-check-cast "Landroid/animation/Animator;"
                    (dex-invoke-virtual (java-field "after" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                      "get" "(I)Ljava/lang/Object;" i)) a)
                (not (dex-if-nez (dex-invoke-virtual (java-field "done" "Ljava/util/ArrayList;")
                                   "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z"
                                   (dex-check-cast "Landroid/animation/Animator;"
                                     (dex-invoke-virtual (java-field "nodes" "Ljava/util/ArrayList;")
                                       "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))))))
          (dex-invoke-virtual
            (dex-check-cast "Landroid/animation/Animator;"
              (dex-invoke-virtual (java-field "nodes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "get"
                "(I)Ljava/lang/Object;" i)) "Landroid/animation/Animator;" "start" "()V"))))
    (when (dex-if-eq
            (dex-invoke-virtual (java-field "done" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size"
              "()I") (dex-invoke-virtual (java-field "nodes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                       "size" "()I"))
      (dex-invoke-direct this :self "finish" "()V")))
  (:method "finish" "()V" () (:private)
    (java-set-field "started" "Z" 0)
    (java-for-each (a "Ljava/util/ArrayList;" (java-field "nodes" "Ljava/util/ArrayList;")
                     :as "Landroid/animation/Animator;" :by dex-invoke-virtual)
      (dex-invoke-virtual a "Landroid/animation/Animator;" "removeListener"
        "(Landroid/animation/Animator$AnimatorListener;)V"
        (java-field "childListener" "Landroid/animation/AnimatorListenerAdapter;")))
    (when (dex-if-nez (dex-iget-object this "Landroid/animation/Animator;" "listeners" "Ljava/util/ArrayList;"))
      (java-for-each (l "Ljava/util/ArrayList;"
                       (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                         (dex-iget-object this "Landroid/animation/Animator;" "listeners"
                           "Ljava/util/ArrayList;")) :as "Landroid/animation/Animator$AnimatorListener;"
                       :by dex-invoke-virtual)
        (dex-invoke-interface l "Landroid/animation/Animator$AnimatorListener;" "onAnimationEnd"
          "(Landroid/animation/Animator;)V" this))))
  (:method "cancel" "()V" () (:public)
    (when (not (dex-if-nez (java-field "started" "Z"))) (java-return))
    (java-set-field "started" "Z" 0)
    (java-for-each (a "Ljava/util/ArrayList;" (java-field "nodes" "Ljava/util/ArrayList;")
                     :as "Landroid/animation/Animator;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-virtual a "Landroid/animation/Animator;" "isRunning" "()Z"))
        (dex-invoke-virtual a "Landroid/animation/Animator;" "cancel" "()V")))
    (java-for-each (a-2 "Ljava/util/ArrayList;" (java-field "nodes" "Ljava/util/ArrayList;")
                     :as "Landroid/animation/Animator;" :by dex-invoke-virtual)
      (dex-invoke-virtual a-2 "Landroid/animation/Animator;" "removeListener"
        "(Landroid/animation/Animator$AnimatorListener;)V"
        (java-field "childListener" "Landroid/animation/AnimatorListenerAdapter;")))
    (when (dex-if-nez (dex-iget-object this "Landroid/animation/Animator;" "listeners" "Ljava/util/ArrayList;"))
      (java-for-each (l "Ljava/util/ArrayList;"
                       (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                         (dex-iget-object this "Landroid/animation/Animator;" "listeners"
                           "Ljava/util/ArrayList;")) :as "Landroid/animation/Animator$AnimatorListener;"
                       :by dex-invoke-virtual)
        (dex-invoke-interface l "Landroid/animation/Animator$AnimatorListener;" "onAnimationCancel"
          "(Landroid/animation/Animator;)V" this)
        (dex-invoke-interface l "Landroid/animation/Animator$AnimatorListener;" "onAnimationEnd"
          "(Landroid/animation/Animator;)V" this))))
  (:method "end" "()V" () (:public)
    (when (not (dex-if-nez (java-field "started" "Z"))) (dex-invoke-virtual this :self "start" "()V"))
    (java-for-each (a "Ljava/util/ArrayList;"
                     (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                       (java-field "nodes" "Ljava/util/ArrayList;")) :as "Landroid/animation/Animator;"
                     :by dex-invoke-virtual)
      (when (not (dex-if-nez (java-field "started" "Z"))) (return-from break))
      (when (dex-if-nez (dex-invoke-virtual (java-field "done" "Ljava/util/ArrayList;")
                          "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" a))
        (return-from continue))
      (when (not (dex-if-nez (dex-invoke-virtual a "Landroid/animation/Animator;" "isRunning" "()Z")))
        (dex-invoke-virtual a "Landroid/animation/Animator;" "start" "()V"))
      (dex-invoke-virtual a "Landroid/animation/Animator;" "end" "()V")
      (when (not (dex-if-nez (dex-invoke-virtual (java-field "done" "Ljava/util/ArrayList;")
                               "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" a)))
        (dex-invoke-direct this :self "childEnded" "(Landroid/animation/Animator;)V" a))))
  (:method "clone" "()Landroid/animation/AnimatorSet;" () (:public)
    (let ((s (dex-check-cast
               :self (dex-invoke-super this "Landroid/animation/Animator;" "clone"
                       "()Landroid/animation/Animator;"))))
      (dex-iput-object s :self "nodes" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
      (dex-iput-object s :self "after" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
      (dex-iput-object s :self "done" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
      (dex-iput-boolean s :self "started" "Z" 0)
      (when (dex-if-nez (dex-iget-object this "Landroid/animation/Animator;" "listeners"
                          "Ljava/util/ArrayList;"))
        (dex-iput-object s "Landroid/animation/Animator;" "listeners" "Ljava/util/ArrayList;"
          (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
            (dex-iget-object this "Landroid/animation/Animator;" "listeners" "Ljava/util/ArrayList;"))))
      (dex-iput-object s :self "childListener" "Landroid/animation/AnimatorListenerAdapter;"
        (java-new "Landroid/animation/AnimatorSet$2;"
          "(Landroid/animation/AnimatorSet;Landroid/animation/AnimatorSet;)V" this s))
      (java-for-each (a "Ljava/util/ArrayList;" (java-field "nodes" "Ljava/util/ArrayList;")
                       :as "Landroid/animation/Animator;" :by dex-invoke-virtual)
        (let ((c (dex-invoke-virtual a "Landroid/animation/Animator;" "clone" "()Landroid/animation/Animator;")))
          (dex-invoke-virtual c "Landroid/animation/Animator;" "removeListener"
            "(Landroid/animation/Animator$AnimatorListener;)V"
            (java-field "childListener" "Landroid/animation/AnimatorListenerAdapter;"))
          (dex-invoke-virtual (dex-iget-object s :self "nodes" "Ljava/util/ArrayList;")
            "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" c)))
      (java-for-each (d "Ljava/util/ArrayList;" (java-field "after" "Ljava/util/ArrayList;")
                       :as "Landroid/animation/Animator;" :by dex-invoke-virtual)
        (dex-invoke-virtual (dex-iget-object s :self "after" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "add" "(Ljava/lang/Object;)Z"
          (if (dex-if-nez d)
            (dex-check-cast "Landroid/animation/Animator;"
              (dex-invoke-virtual (dex-iget-object s :self "nodes" "Ljava/util/ArrayList;")
                "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;"
                (dex-invoke-virtual (java-field "nodes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "indexOf" "(Ljava/lang/Object;)I" d)))
            0)))
      (java-return s))))
(java-class "Landroid/animation/AnimatorSet$1;"
  (:super "Landroid/animation/AnimatorListenerAdapter;" :source "android/animation/AnimatorSet.java")
  (:field "this$0" "Landroid/animation/AnimatorSet;" (:final :synthetic))
  (:method "<init>" "(Landroid/animation/AnimatorSet;)V" (%outer) (:constructor)
    (java-set-field "this$0" "Landroid/animation/AnimatorSet;" %outer)
    (dex-invoke-direct this "Landroid/animation/AnimatorListenerAdapter;" "<init>" "()V"))
  (:method "onAnimationEnd" "(Landroid/animation/Animator;)V" (animation) (:public)
    (dex-invoke-direct (java-field "this$0" "Landroid/animation/AnimatorSet;")
      "Landroid/animation/AnimatorSet;" "childEnded" "(Landroid/animation/Animator;)V" animation)))
(java-class "Landroid/animation/AnimatorSet$Builder;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/animation/AnimatorSet.java"
    :outer "Landroid/animation/AnimatorSet;")
  (:field "this$0" "Landroid/animation/AnimatorSet;" (:final :synthetic))
  (:field "anchor" "Landroid/animation/Animator;" (:private :final))
  (:method "<init>" "(Landroid/animation/AnimatorSet;Landroid/animation/Animator;)V" (%outer anchor)
      (:constructor)
    (java-set-field "this$0" "Landroid/animation/AnimatorSet;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "anchor" "Landroid/animation/Animator;" anchor)
    (dex-invoke-direct (java-field "this$0" "Landroid/animation/AnimatorSet;")
      "Landroid/animation/AnimatorSet;" "add" "(Landroid/animation/Animator;Landroid/animation/Animator;)V"
      anchor 0))
  (:method "with" "(Landroid/animation/Animator;)Landroid/animation/AnimatorSet$Builder;" (anim) (:public)
    (dex-invoke-direct (java-field "this$0" "Landroid/animation/AnimatorSet;")
      "Landroid/animation/AnimatorSet;" "add" "(Landroid/animation/Animator;Landroid/animation/Animator;)V"
      anim (dex-check-cast "Landroid/animation/Animator;"
             (dex-invoke-virtual
               (dex-iget-object (java-field "this$0" "Landroid/animation/AnimatorSet;")
                 "Landroid/animation/AnimatorSet;" "after" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
               "get" "(I)Ljava/lang/Object;"
               (dex-invoke-virtual
                 (dex-iget-object (java-field "this$0" "Landroid/animation/AnimatorSet;")
                   "Landroid/animation/AnimatorSet;" "nodes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                 "indexOf" "(Ljava/lang/Object;)I" (java-field "anchor" "Landroid/animation/Animator;")))))
    (java-return this))
  (:method "before" "(Landroid/animation/Animator;)Landroid/animation/AnimatorSet$Builder;" (anim) (:public)
    (dex-invoke-direct (java-field "this$0" "Landroid/animation/AnimatorSet;")
      "Landroid/animation/AnimatorSet;" "add" "(Landroid/animation/Animator;Landroid/animation/Animator;)V"
      anim (java-field "anchor" "Landroid/animation/Animator;"))
    (java-return this))
  (:method "after" "(Landroid/animation/Animator;)Landroid/animation/AnimatorSet$Builder;" (anim) (:public)
    (dex-invoke-direct (java-field "this$0" "Landroid/animation/AnimatorSet;")
      "Landroid/animation/AnimatorSet;" "add" "(Landroid/animation/Animator;Landroid/animation/Animator;)V"
      anim 0)
    (dex-check-cast "Landroid/animation/Animator;"
      (dex-invoke-virtual
        (dex-iget-object (java-field "this$0" "Landroid/animation/AnimatorSet;")
          "Landroid/animation/AnimatorSet;" "after" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "set"
        "(ILjava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-virtual
          (dex-iget-object (java-field "this$0" "Landroid/animation/AnimatorSet;")
            "Landroid/animation/AnimatorSet;" "nodes" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "indexOf" "(Ljava/lang/Object;)I" (java-field "anchor" "Landroid/animation/Animator;")) anim))
    (java-return this))
  (:method "after" "(J)Landroid/animation/AnimatorSet$Builder;" (delay) (:public)
    (let ((wait (dex-invoke-static "Landroid/animation/ValueAnimator;" "ofFloat"
                  "([F)Landroid/animation/ValueAnimator;"
                  (java-array "[F" (dex-int-to-float 0) (dex-int-to-float 1)))))
      (dex-invoke-virtual wait "Landroid/animation/ValueAnimator;" "setDuration"
        "(J)Landroid/animation/ValueAnimator;" delay)
      (java-return (dex-invoke-virtual this :self "after"
                     "(Landroid/animation/Animator;)Landroid/animation/AnimatorSet$Builder;" wait)))))
(java-class "Landroid/animation/AnimatorSet$2;"
  (:super "Landroid/animation/AnimatorListenerAdapter;" :source "android/animation/AnimatorSet.java")
  (:field "this$0" "Landroid/animation/AnimatorSet;" (:final :synthetic))
  (:field "val$s" "Landroid/animation/AnimatorSet;" (:final :synthetic))
  (:method "<init>" "(Landroid/animation/AnimatorSet;Landroid/animation/AnimatorSet;)V" (%outer s)
      (:constructor)
    (java-set-field "this$0" "Landroid/animation/AnimatorSet;" %outer)
    (java-set-field "val$s" "Landroid/animation/AnimatorSet;" s)
    (dex-invoke-direct this "Landroid/animation/AnimatorListenerAdapter;" "<init>" "()V"))
  (:method "onAnimationEnd" "(Landroid/animation/Animator;)V" (animation) (:public)
    (dex-invoke-direct (java-field "val$s" "Landroid/animation/AnimatorSet;")
      "Landroid/animation/AnimatorSet;" "childEnded" "(Landroid/animation/Animator;)V" animation)))
(java-class "Landroid/animation/ArgbEvaluator;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/animation/TypeEvaluator;") :access (:public)
    :source "android/animation/ArgbEvaluator.java")
  (:field "INSTANCE" "Landroid/animation/ArgbEvaluator;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "()Landroid/animation/ArgbEvaluator;" () (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "evaluate" "(FLjava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
      (fraction start-value end-value) (:public)
    (let ((a (dex-invoke-virtual (dex-check-cast "Ljava/lang/Integer;" start-value) "Ljava/lang/Integer;"
               "intValue" "()I")))
      (let ((b (dex-invoke-virtual (dex-check-cast "Ljava/lang/Integer;" end-value) "Ljava/lang/Integer;"
                 "intValue" "()I")))
        (let ((r 0))
          (let* ((shift 0))
            (java-loop ((dex-if-lt shift 32) (setq shift (dex-add-int shift 8)))
              (let ((x (dex-div-float (dex-int-to-float (dex-and-int (dex-ushr-int a shift) 255))
                         (dex-const-float #x437F0000))))
                (let ((y (dex-div-float (dex-int-to-float (dex-and-int (dex-ushr-int b shift) 255))
                           (dex-const-float #x437F0000))))
                  (let ((v 0))
                    (if (dex-if-eq shift 24)
                      (setq v (dex-add-float x (dex-mul-float fraction (dex-sub-float y x))))
                      (setq v (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "pow" "(DD)D"
                                                     (dex-add-double
                                                       (dex-invoke-static "Ljava/lang/Math;" "pow" "(DD)D"
                                                         (dex-float-to-double x)
                                                         (dex-const-double #x400199999999999A))
                                                       (dex-mul-double (dex-float-to-double fraction)
                                                         (dex-sub-double
                                                           (dex-invoke-static "Ljava/lang/Math;" "pow" "(DD)D"
                                                             (dex-float-to-double y)
                                                             (dex-const-double #x400199999999999A))
                                                           (dex-invoke-static "Ljava/lang/Math;" "pow" "(DD)D"
                                                             (dex-float-to-double x)
                                                             (dex-const-double #x400199999999999A)))))
                                                     (dex-div-double (dex-int-to-double 1)
                                                       (dex-const-double #x400199999999999A))))))
                    (setq r (dex-or-int r (dex-shl-int
                                            (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                                              (dex-mul-float
                                                (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F"
                                                  (dex-int-to-float 0) (dex-invoke-static "Ljava/lang/Math;"
                                                                         "min" "(FF)F" (dex-int-to-float 1) v))
                                                (dex-int-to-float 255))) shift))))))))
          (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" r))))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
(java-class "Landroid/animation/FloatEvaluator;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/animation/TypeEvaluator;") :access (:public)
    :source "android/animation/FloatEvaluator.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "evaluate" "(FLjava/lang/Number;Ljava/lang/Number;)Ljava/lang/Float;"
      (fraction start-value end-value) (:public)
    (let ((start (dex-invoke-virtual start-value "Ljava/lang/Number;" "floatValue" "()F")))
      (java-return (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;"
                     (dex-add-float start (dex-mul-float fraction (dex-sub-float
                                                                    (dex-invoke-virtual end-value
                                                                      "Ljava/lang/Number;" "floatValue" "()F")
                                                                    start))))))))
(java-class "Landroid/animation/IntEvaluator;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/animation/TypeEvaluator;") :access (:public)
    :source "android/animation/IntEvaluator.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "evaluate" "(FLjava/lang/Integer;Ljava/lang/Integer;)Ljava/lang/Integer;"
      (fraction start-value end-value) (:public)
    (let ((start (dex-invoke-virtual start-value "Ljava/lang/Integer;" "intValue" "()I")))
      (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                     (dex-float-to-int (dex-add-float (dex-int-to-float start)
                                         (dex-mul-float fraction (dex-int-to-float (dex-sub-int
                                                                                     (dex-invoke-virtual
                                                                                       end-value
                                                                                       "Ljava/lang/Integer;"
                                                                                       "intValue" "()I") start))))))))))
(java-class "Landroid/animation/Keyframe;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public :abstract)
    :source "android/animation/Keyframe.java")
  (:field "fraction" "F")
  (:field "type" "Ljava/lang/Class;")
  (:field "hasValue" "Z")
  (:field "interpolator" "Landroid/animation/TimeInterpolator;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "ofFloat" "(FF)Landroid/animation/Keyframe;" (fraction value) (:public :static)
    (java-return (java-new "Landroid/animation/Keyframe$Simple;" "(FLjava/lang/Class;Ljava/lang/Object;)V"
                   fraction (dex-const-class "F")
                   (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;" value))))
  (:method "ofFloat" "(F)Landroid/animation/Keyframe;" (fraction) (:public :static)
    (java-return (java-new "Landroid/animation/Keyframe$Simple;" "(FLjava/lang/Class;Ljava/lang/Object;)V"
                   fraction (dex-const-class "F") 0)))
  (:method "ofInt" "(FI)Landroid/animation/Keyframe;" (fraction value) (:public :static)
    (java-return (java-new "Landroid/animation/Keyframe$Simple;" "(FLjava/lang/Class;Ljava/lang/Object;)V"
                   fraction (dex-const-class "I")
                   (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value))))
  (:method "ofInt" "(F)Landroid/animation/Keyframe;" (fraction) (:public :static)
    (java-return (java-new "Landroid/animation/Keyframe$Simple;" "(FLjava/lang/Class;Ljava/lang/Object;)V"
                   fraction (dex-const-class "I") 0)))
  (:method "ofObject" "(FLjava/lang/Object;)Landroid/animation/Keyframe;" (fraction value) (:public :static)
    (java-return (java-new "Landroid/animation/Keyframe$Simple;" "(FLjava/lang/Class;Ljava/lang/Object;)V"
                   fraction (dex-const-class "Ljava/lang/Object;") value)))
  (:method "ofObject" "(F)Landroid/animation/Keyframe;" (fraction) (:public :static)
    (java-return (java-new "Landroid/animation/Keyframe$Simple;" "(FLjava/lang/Class;Ljava/lang/Object;)V"
                   fraction (dex-const-class "Ljava/lang/Object;") 0)))
  (:method "hasValue" "()Z" () (:public) (java-return (java-field "hasValue" "Z")))
  (:method "getValue" "()Ljava/lang/Object;" () (:public :abstract))
  (:method "setValue" "(Ljava/lang/Object;)V" (value) (:public :abstract))
  (:method "getFraction" "()F" () (:public) (java-return (java-field "fraction" "F")))
  (:method "setFraction" "(F)V" (fraction) (:public) (java-set-field "fraction" "F" fraction))
  (:method "getInterpolator" "()Landroid/animation/TimeInterpolator;" () (:public)
    (java-return (java-field "interpolator" "Landroid/animation/TimeInterpolator;")))
  (:method "setInterpolator" "(Landroid/animation/TimeInterpolator;)V" (interpolator) (:public)
    (java-set-field "interpolator" "Landroid/animation/TimeInterpolator;" interpolator))
  (:method "getType" "()Ljava/lang/Class;" () (:public) (java-return (java-field "type" "Ljava/lang/Class;")))
  (:method "clone" "()Landroid/animation/Keyframe;" () (:public :abstract)))
(java-class "Landroid/animation/Keyframe$Simple;"
  (:super "Landroid/animation/Keyframe;" :access (:private :static :final)
    :source "android/animation/Keyframe.java" :outer "Landroid/animation/Keyframe;")
  (:field "value" "Ljava/lang/Object;" (:private))
  (:method "<init>" "(FLjava/lang/Class;Ljava/lang/Object;)V" (fraction type value) (:constructor)
    (dex-invoke-direct this "Landroid/animation/Keyframe;" "<init>" "()V")
    (dex-iput this "Landroid/animation/Keyframe;" "fraction" "F" fraction)
    (dex-iput-object this "Landroid/animation/Keyframe;" "type" "Ljava/lang/Class;" type)
    (dex-invoke-virtual this :self "setValue" "(Ljava/lang/Object;)V" value)
    (dex-iput-boolean this "Landroid/animation/Keyframe;" "hasValue" "Z" (b2i (dex-if-nez value))))
  (:method "getValue" "()Ljava/lang/Object;" () (:public)
    (when (dex-if-nez (java-field "value" "Ljava/lang/Object;"))
      (java-return (java-field "value" "Ljava/lang/Object;")))
    (java-return (if (dex-if-eq
                       (dex-iget-object this "Landroid/animation/Keyframe;" "type" "Ljava/lang/Class;")
                       (dex-const-class "F"))
                   (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;"
                     (dex-const-float #x0))
                   (if (dex-if-eq
                         (dex-iget-object this "Landroid/animation/Keyframe;" "type" "Ljava/lang/Class;")
                         (dex-const-class "I"))
                     (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" 0)
                     0))))
  (:method "setValue" "(Ljava/lang/Object;)V" (value) (:public)
    :form
    (let ((n 0) (n-2 0))
      (block method
        (if (and
              (java-instance n "Ljava/lang/Number;" value)
              (dex-if-eq (dex-iget-object this "Landroid/animation/Keyframe;" "type" "Ljava/lang/Class;")
                (dex-const-class "F")))
          (setq value (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;"
                        (dex-invoke-virtual n "Ljava/lang/Number;" "floatValue" "()F")))
          (when (and
                  (java-instance n-2 "Ljava/lang/Number;" value)
                  (dex-if-eq (dex-iget-object this "Landroid/animation/Keyframe;" "type" "Ljava/lang/Class;")
                    (dex-const-class "I")))
            (setq value (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                          (dex-invoke-virtual n-2 "Ljava/lang/Number;" "intValue" "()I")))))
        (java-set-field "value" "Ljava/lang/Object;" value)
        (dex-iput-boolean this "Landroid/animation/Keyframe;" "hasValue" "Z" (b2i (dex-if-nez value))))))
  (:method "clone" "()Landroid/animation/Keyframe;" () (:public)
    (let ((k (java-new :self "(FLjava/lang/Class;Ljava/lang/Object;)V"
               (dex-iget this "Landroid/animation/Keyframe;" "fraction" "F")
               (dex-iget-object this "Landroid/animation/Keyframe;" "type" "Ljava/lang/Class;")
               (java-field "value" "Ljava/lang/Object;"))))
      (dex-invoke-virtual k :self "setInterpolator" "(Landroid/animation/TimeInterpolator;)V"
        (dex-invoke-virtual this :self "getInterpolator" "()Landroid/animation/TimeInterpolator;"))
      (java-return k))))
(java-class "Landroid/animation/LayoutTransition;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/animation/LayoutTransition.java")
  (:field "CHANGE_APPEARING" "I" (:public :static :final) 0)
  (:field "CHANGE_DISAPPEARING" "I" (:public :static :final) 1)
  (:field "APPEARING" "I" (:public :static :final) 2)
  (:field "DISAPPEARING" "I" (:public :static :final) 3)
  (:field "CHANGING" "I" (:public :static :final) 4)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "enableTransitionType" "(I)V" (transition-type) (:public))
  (:method "disableTransitionType" "(I)V" (transition-type) (:public))
  (:method "setDuration" "(J)V" (duration) (:public))
  (:method "setAnimateParentHierarchy" "(Z)V" (animate-parent-hierarchy) (:public))
  (:method "isChangingLayout" "()Z" () (:public) (java-return 0)))
(java-class "Landroid/animation/ObjectAnimator;"
  (:super "Landroid/animation/ValueAnimator;" :access (:public :final)
    :source "android/animation/ObjectAnimator.java")
  (:field "autoCancelled" "Ljava/util/Set;" (:private :static :final))
  (:field "target" "Ljava/lang/Object;" (:private))
  (:field "propertyName" "Ljava/lang/String;" (:private))
  (:field "autoCancel" "Z" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/animation/ValueAnimator;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/Object;Ljava/lang/String;)V" (target property-name) (:private :constructor)
    (dex-invoke-direct this "Landroid/animation/ValueAnimator;" "<init>" "()V")
    (java-set-field "target" "Ljava/lang/Object;" target)
    (java-set-field "propertyName" "Ljava/lang/String;" property-name))
  (:method "ofFloat" "(Ljava/lang/Object;Ljava/lang/String;[F)Landroid/animation/ObjectAnimator;"
      (target property-name values) (:public :static :varargs)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target property-name)))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofFloat"
            "(Ljava/lang/String;[F)Landroid/animation/PropertyValuesHolder;" property-name values)))
      (java-return a)))
  (:method "ofFloat" "(Ljava/lang/Object;Landroid/util/Property;[F)Landroid/animation/ObjectAnimator;"
      (target property values) (:public :static :varargs)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target
               (dex-invoke-virtual property "Landroid/util/Property;" "getName" "()Ljava/lang/String;"))))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofFloat"
            "(Landroid/util/Property;[F)Landroid/animation/PropertyValuesHolder;" property values)))
      (java-return a)))
  (:method "ofInt" "(Ljava/lang/Object;Ljava/lang/String;[I)Landroid/animation/ObjectAnimator;"
      (target property-name values) (:public :static :varargs)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target property-name)))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofInt"
            "(Ljava/lang/String;[I)Landroid/animation/PropertyValuesHolder;" property-name values)))
      (java-return a)))
  (:method "ofInt" "(Ljava/lang/Object;Landroid/util/Property;[I)Landroid/animation/ObjectAnimator;"
      (target property values) (:public :static :varargs)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target
               (dex-invoke-virtual property "Landroid/util/Property;" "getName" "()Ljava/lang/String;"))))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofInt"
            "(Landroid/util/Property;[I)Landroid/animation/PropertyValuesHolder;" property values)))
      (java-return a)))
  (:method "ofArgb" "(Ljava/lang/Object;Ljava/lang/String;[I)Landroid/animation/ObjectAnimator;"
      (target property-name values) (:public :static :varargs)
    (let ((a (dex-invoke-static :self "ofInt"
               "(Ljava/lang/Object;Ljava/lang/String;[I)Landroid/animation/ObjectAnimator;" target
               property-name values)))
      (dex-invoke-virtual a :self "setEvaluator" "(Landroid/animation/TypeEvaluator;)V"
        (dex-invoke-static "Landroid/animation/ArgbEvaluator;" "getInstance"
          "()Landroid/animation/ArgbEvaluator;"))
      (java-return a)))
  (:method "ofObject"
      "(Ljava/lang/Object;Ljava/lang/String;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/ObjectAnimator;"
      (target property-name evaluator values) (:public :static :varargs)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target property-name)))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofObject"
            "(Ljava/lang/String;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/PropertyValuesHolder;"
            property-name evaluator values)))
      (java-return a)))
  (:method "ofObject"
      "(Ljava/lang/Object;Landroid/util/Property;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/ObjectAnimator;"
      (target property evaluator values) (:public :static :varargs)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target
               (dex-invoke-virtual property "Landroid/util/Property;" "getName" "()Ljava/lang/String;"))))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofObject"
            "(Landroid/util/Property;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/PropertyValuesHolder;"
            property evaluator values)))
      (java-return a)))
  (:method "ofObject"
      "(Ljava/lang/Object;Landroid/util/Property;Landroid/animation/TypeConverter;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/ObjectAnimator;"
      (target property converter evaluator values) (:public :static :varargs)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target
               (dex-invoke-virtual property "Landroid/util/Property;" "getName" "()Ljava/lang/String;"))))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofObject"
            "(Landroid/util/Property;Landroid/animation/TypeConverter;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/PropertyValuesHolder;"
            property converter evaluator values)))
      (java-return a)))
  (:method "ofObject"
      "(Ljava/lang/Object;Ljava/lang/String;Landroid/animation/TypeConverter;Landroid/graphics/Path;)Landroid/animation/ObjectAnimator;"
      (target property-name converter path) (:public :static)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target property-name)))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofObject"
            "(Ljava/lang/String;Landroid/animation/TypeConverter;Landroid/graphics/Path;)Landroid/animation/PropertyValuesHolder;"
            property-name converter path)))
      (java-return a)))
  (:method "ofObject"
      "(Ljava/lang/Object;Landroid/util/Property;Landroid/animation/TypeConverter;Landroid/graphics/Path;)Landroid/animation/ObjectAnimator;"
      (target property converter path) (:public :static)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target
               (dex-invoke-virtual property "Landroid/util/Property;" "getName" "()Ljava/lang/String;"))))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofObject"
            "(Landroid/util/Property;Landroid/animation/TypeConverter;Landroid/graphics/Path;)Landroid/animation/PropertyValuesHolder;"
            property converter path)))
      (java-return a)))
  (:method "ofFloat"
      "(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/String;Landroid/graphics/Path;)Landroid/animation/ObjectAnimator;"
      (target x-property-name y-property-name path) (:public :static)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target 0)))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofPathAxis"
            "(Ljava/lang/String;Landroid/util/Property;Landroid/graphics/Path;I)Landroid/animation/PropertyValuesHolder;"
            x-property-name 0 path 0)
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofPathAxis"
            "(Ljava/lang/String;Landroid/util/Property;Landroid/graphics/Path;I)Landroid/animation/PropertyValuesHolder;"
            y-property-name 0 path 1)))
      (java-return a)))
  (:method "ofFloat"
      "(Ljava/lang/Object;Landroid/util/Property;Landroid/util/Property;Landroid/graphics/Path;)Landroid/animation/ObjectAnimator;"
      (target x-property y-property path) (:public :static)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target 0)))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofPathAxis"
            "(Ljava/lang/String;Landroid/util/Property;Landroid/graphics/Path;I)Landroid/animation/PropertyValuesHolder;"
            0 x-property path 0) (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofPathAxis"
                                   "(Ljava/lang/String;Landroid/util/Property;Landroid/graphics/Path;I)Landroid/animation/PropertyValuesHolder;"
                                   0 y-property path 1)))
      (java-return a)))
  (:method "ofPropertyValuesHolder"
      "(Ljava/lang/Object;[Landroid/animation/PropertyValuesHolder;)Landroid/animation/ObjectAnimator;"
      (target values) (:public :static :varargs)
    (let ((a (java-new :self "(Ljava/lang/Object;Ljava/lang/String;)V" target 0)))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V" values)
      (java-return a)))
  (:method "setPropertyName" "(Ljava/lang/String;)V" (property-name) (:public)
    (when (and
            (dex-if-nez (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                          "[Landroid/animation/PropertyValuesHolder;"))
            (dex-if-gtz (dex-array-length (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                                            "[Landroid/animation/PropertyValuesHolder;"))))
      (dex-invoke-virtual
        (dex-aget-object
          (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
            "[Landroid/animation/PropertyValuesHolder;") 0) "Landroid/animation/PropertyValuesHolder;"
        "setPropertyName" "(Ljava/lang/String;)V" property-name))
    (java-set-field "propertyName" "Ljava/lang/String;" property-name))
  (:method "setProperty" "(Landroid/util/Property;)V" (property) (:public)
    (when (and
            (dex-if-nez (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                          "[Landroid/animation/PropertyValuesHolder;"))
            (dex-if-gtz (dex-array-length (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                                            "[Landroid/animation/PropertyValuesHolder;"))))
      (dex-invoke-virtual
        (dex-aget-object
          (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
            "[Landroid/animation/PropertyValuesHolder;") 0) "Landroid/animation/PropertyValuesHolder;"
        "setProperty" "(Landroid/util/Property;)V" property))
    (java-set-field "propertyName" "Ljava/lang/String;"
      (dex-invoke-virtual property "Landroid/util/Property;" "getName" "()Ljava/lang/String;")))
  (:method "getPropertyName" "()Ljava/lang/String;" () (:public)
    (when (or
            (or
              (dex-if-nez (java-field "propertyName" "Ljava/lang/String;"))
              (dex-if-eqz (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                            "[Landroid/animation/PropertyValuesHolder;")))
            (dex-if-eqz (dex-array-length (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                                            "[Landroid/animation/PropertyValuesHolder;"))))
      (java-return (java-field "propertyName" "Ljava/lang/String;")))
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (java-for-each (h "[Landroid/animation/PropertyValuesHolder;"
                       (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                         "[Landroid/animation/PropertyValuesHolder;"))
        (dex-invoke-virtual
          (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
            (if (dex-if-eqz (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "length" "()I"))
              (dex-const-string "")
              (dex-const-string ","))) "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
          (dex-invoke-virtual h "Landroid/animation/PropertyValuesHolder;" "getPropertyName"
            "()Ljava/lang/String;")))
      (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
  (:method "setFloatValues" "([F)V" (v) (:public :varargs)
    (dex-invoke-super this "Landroid/animation/ValueAnimator;" "setFloatValues" "([F)V" v)
    (when (dex-if-nez (java-field "propertyName" "Ljava/lang/String;"))
      (dex-invoke-virtual
        (dex-aget-object
          (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
            "[Landroid/animation/PropertyValuesHolder;") 0) "Landroid/animation/PropertyValuesHolder;"
        "setPropertyName" "(Ljava/lang/String;)V" (java-field "propertyName" "Ljava/lang/String;"))))
  (:method "setIntValues" "([I)V" (v) (:public :varargs)
    (dex-invoke-super this "Landroid/animation/ValueAnimator;" "setIntValues" "([I)V" v)
    (when (dex-if-nez (java-field "propertyName" "Ljava/lang/String;"))
      (dex-invoke-virtual
        (dex-aget-object
          (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
            "[Landroid/animation/PropertyValuesHolder;") 0) "Landroid/animation/PropertyValuesHolder;"
        "setPropertyName" "(Ljava/lang/String;)V" (java-field "propertyName" "Ljava/lang/String;"))))
  (:method "setObjectValues" "([Ljava/lang/Object;)V" (v) (:public :varargs)
    (dex-invoke-super this "Landroid/animation/ValueAnimator;" "setObjectValues" "([Ljava/lang/Object;)V" v)
    (when (dex-if-nez (java-field "propertyName" "Ljava/lang/String;"))
      (dex-invoke-virtual
        (dex-aget-object
          (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
            "[Landroid/animation/PropertyValuesHolder;") 0) "Landroid/animation/PropertyValuesHolder;"
        "setPropertyName" "(Ljava/lang/String;)V" (java-field "propertyName" "Ljava/lang/String;"))))
  (:method "getTarget" "()Ljava/lang/Object;" () (:public)
    (java-return (java-field "target" "Ljava/lang/Object;")))
  (:method "setTarget" "(Ljava/lang/Object;)V" (target) (:public)
    (when (dex-if-ne (java-field "target" "Ljava/lang/Object;") target)
      (progn
        (when (dex-if-nez (dex-invoke-virtual this :self "isStarted" "()Z"))
          (dex-invoke-virtual this :self "cancel" "()V"))
        (java-set-field "target" "Ljava/lang/Object;" target))))
  (:method "setAutoCancel" "(Z)V" (cancel) (:public) (java-set-field "autoCancel" "Z" cancel))
  (:method "setDuration" "(J)Landroid/animation/ObjectAnimator;" (duration) (:public)
    (dex-invoke-super this "Landroid/animation/ValueAnimator;" "setDuration"
      "(J)Landroid/animation/ValueAnimator;" duration)
    (java-return this))
  (:method "setupStartValues" "()V" () (:public)
    (when (dex-if-nez (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                        "[Landroid/animation/PropertyValuesHolder;"))
      (java-for-each (h "[Landroid/animation/PropertyValuesHolder;"
                       (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                         "[Landroid/animation/PropertyValuesHolder;"))
        (dex-invoke-virtual h "Landroid/animation/PropertyValuesHolder;" "setupStart" "(Ljava/lang/Object;)V"
          (java-field "target" "Ljava/lang/Object;")))))
  (:method "start" "()V" () (:public)
    (when (dex-if-nez (java-field "autoCancel" "Z"))
      (progn
        (java-for-each (a "[Landroid/animation/ObjectAnimator;"
                         (dex-check-cast "[Landroid/animation/ObjectAnimator;"
                           (dex-invoke-interface (dex-sget-object :self "autoCancelled" "Ljava/util/Set;")
                             "Ljava/util/Set;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                             (dex-new-array "[Landroid/animation/ObjectAnimator;" 0))))
          (when (and
                  (and
                    (and (dex-if-ne a this) (dex-if-nez (dex-invoke-virtual a :self "isRunning" "()Z")))
                    (dex-if-eq (dex-iget-object a :self "target" "Ljava/lang/Object;")
                      (java-field "target" "Ljava/lang/Object;")))
                  (dex-if-nez (dex-invoke-static "Ljava/util/Objects;" "equals"
                                "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                                (dex-invoke-virtual a :self "getPropertyName" "()Ljava/lang/String;")
                                (dex-invoke-virtual this :self "getPropertyName" "()Ljava/lang/String;"))))
            (dex-invoke-virtual a :self "cancel" "()V")))
        (dex-invoke-interface (dex-sget-object :self "autoCancelled" "Ljava/util/Set;") "Ljava/util/Set;"
          "add" "(Ljava/lang/Object;)Z" this)))
    (dex-invoke-virtual this :self "setupStartValues" "()V")
    (dex-invoke-super this "Landroid/animation/ValueAnimator;" "start" "()V"))
  (:method "animateValue" "(F)V" (fraction) ()
    (when (or
            (dex-if-eqz (java-field "target" "Ljava/lang/Object;"))
            (dex-if-eqz (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                          "[Landroid/animation/PropertyValuesHolder;")))
      (java-return))
    (let ((t% (dex-invoke-interface
                (dex-invoke-virtual this :self "getInterpolator" "()Landroid/animation/TimeInterpolator;")
                "Landroid/animation/TimeInterpolator;" "getInterpolation" "(F)F" fraction)))
      (java-for-each (h "[Landroid/animation/PropertyValuesHolder;"
                       (dex-iget-object this "Landroid/animation/ValueAnimator;" "values"
                         "[Landroid/animation/PropertyValuesHolder;"))
        (dex-invoke-virtual h "Landroid/animation/PropertyValuesHolder;" "apply"
          "(Ljava/lang/Object;Ljava/lang/Object;)V" (java-field "target" "Ljava/lang/Object;")
          (dex-invoke-virtual h "Landroid/animation/PropertyValuesHolder;" "value" "(F)Ljava/lang/Object;" t%)))))
  (:method "clone" "()Landroid/animation/ObjectAnimator;" () (:public)
    (java-return (dex-check-cast
                   :self (dex-invoke-super this "Landroid/animation/ValueAnimator;" "clone"
                           "()Landroid/animation/ValueAnimator;"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "ObjectAnimator{"
                   ("Ljava/lang/String;" (dex-invoke-virtual this :self "getPropertyName"
                                           "()Ljava/lang/String;")) "}")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "autoCancelled" "Ljava/util/Set;"
      (dex-invoke-static "Ljava/util/Collections;" "newSetFromMap" "(Ljava/util/Map;)Ljava/util/Set;"
        (java-new "Ljava/util/WeakHashMap;" "()V")))))
(java-class "Landroid/animation/PointFEvaluator;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/animation/TypeEvaluator;") :access (:public)
    :source "android/animation/PointFEvaluator.java")
  (:field "reuse" "Landroid/graphics/PointF;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "reuse" "Landroid/graphics/PointF;" 0))
  (:method "<init>" "(Landroid/graphics/PointF;)V" (reuse) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "reuse" "Landroid/graphics/PointF;" reuse))
  (:method "evaluate" "(FLandroid/graphics/PointF;Landroid/graphics/PointF;)Landroid/graphics/PointF;"
      (fraction start-value end-value) (:public)
    (let ((x (dex-add-float (dex-iget start-value "Landroid/graphics/PointF;" "x" "F")
               (dex-mul-float fraction (dex-sub-float (dex-iget end-value "Landroid/graphics/PointF;" "x" "F")
                                         (dex-iget start-value "Landroid/graphics/PointF;" "x" "F"))))))
      (let ((y (dex-add-float (dex-iget start-value "Landroid/graphics/PointF;" "y" "F")
                 (dex-mul-float fraction (dex-sub-float
                                           (dex-iget end-value "Landroid/graphics/PointF;" "y" "F")
                                           (dex-iget start-value "Landroid/graphics/PointF;" "y" "F"))))))
        (when (dex-if-eqz (java-field "reuse" "Landroid/graphics/PointF;"))
          (java-return (java-new "Landroid/graphics/PointF;" "(FF)V" x y)))
        (dex-invoke-virtual (java-field "reuse" "Landroid/graphics/PointF;") "Landroid/graphics/PointF;" "set"
          "(FF)V" x y)
        (java-return (java-field "reuse" "Landroid/graphics/PointF;"))))))
(java-class "Landroid/animation/PropertyValuesHolder;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public)
    :source "android/animation/PropertyValuesHolder.java")
  (:field "propertyName" "Ljava/lang/String;" (:private))
  (:field "property" "Landroid/util/Property;" (:private))
  (:field "keyframes" "[Landroid/animation/Keyframe;" (:private))
  (:field "evaluator" "Landroid/animation/TypeEvaluator;" (:private))
  (:field "setter" "Ljava/lang/reflect/Method;" (:private))
  (:field "getter" "Ljava/lang/reflect/Method;" (:private))
  (:field "setterClass" "Ljava/lang/Class;" (:private))
  (:field "converter" "Landroid/animation/TypeConverter;" (:private))
  (:field "pathX" "[F" (:private))
  (:field "pathY" "[F" (:private))
  (:field "pathDistance" "[F" (:private))
  (:field "axis" "I" (:private))
  (:method "<init>" "(Ljava/lang/String;)V" (property-name) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keyframes" "[Landroid/animation/Keyframe;"
      (dex-new-array "[Landroid/animation/Keyframe;" 0))
    (java-set-field "axis" "I" -1)
    (java-set-field "propertyName" "Ljava/lang/String;" property-name))
  (:method "<init>" "(Landroid/util/Property;)V" (property) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "keyframes" "[Landroid/animation/Keyframe;"
      (dex-new-array "[Landroid/animation/Keyframe;" 0))
    (java-set-field "axis" "I" -1)
    (java-set-field "property" "Landroid/util/Property;" property)
    (when (dex-if-nez property)
      (java-set-field "propertyName" "Ljava/lang/String;"
        (dex-invoke-virtual property "Landroid/util/Property;" "getName" "()Ljava/lang/String;"))))
  (:method "ofFloat" "(Ljava/lang/String;[F)Landroid/animation/PropertyValuesHolder;" (property-name values)
      (:public :static :varargs)
    (let ((h (java-new :self "(Ljava/lang/String;)V" property-name)))
      (dex-invoke-virtual h :self "setFloatValues" "([F)V" values)
      (java-return h)))
  (:method "ofFloat" "(Landroid/util/Property;[F)Landroid/animation/PropertyValuesHolder;" (property values)
      (:public :static :varargs)
    (let ((h (java-new :self "(Landroid/util/Property;)V" property)))
      (dex-invoke-virtual h :self "setFloatValues" "([F)V" values)
      (java-return h)))
  (:method "ofInt" "(Ljava/lang/String;[I)Landroid/animation/PropertyValuesHolder;" (property-name values)
      (:public :static :varargs)
    (let ((h (java-new :self "(Ljava/lang/String;)V" property-name)))
      (dex-invoke-virtual h :self "setIntValues" "([I)V" values)
      (java-return h)))
  (:method "ofInt" "(Landroid/util/Property;[I)Landroid/animation/PropertyValuesHolder;" (property values)
      (:public :static :varargs)
    (let ((h (java-new :self "(Landroid/util/Property;)V" property)))
      (dex-invoke-virtual h :self "setIntValues" "([I)V" values)
      (java-return h)))
  (:method "ofObject"
      "(Ljava/lang/String;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/PropertyValuesHolder;"
      (property-name evaluator values) (:public :static :varargs)
    (let ((h (java-new :self "(Ljava/lang/String;)V" property-name)))
      (dex-invoke-virtual h :self "setObjectValues" "([Ljava/lang/Object;)V" values)
      (dex-invoke-virtual h :self "setEvaluator" "(Landroid/animation/TypeEvaluator;)V" evaluator)
      (java-return h)))
  (:method "ofObject"
      "(Landroid/util/Property;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/PropertyValuesHolder;"
      (property evaluator values) (:public :static :varargs)
    (let ((h (java-new :self "(Landroid/util/Property;)V" property)))
      (dex-invoke-virtual h :self "setObjectValues" "([Ljava/lang/Object;)V" values)
      (dex-invoke-virtual h :self "setEvaluator" "(Landroid/animation/TypeEvaluator;)V" evaluator)
      (java-return h)))
  (:method "ofObject"
      "(Landroid/util/Property;Landroid/animation/TypeConverter;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/PropertyValuesHolder;"
      (property converter evaluator values) (:public :static :varargs)
    (let ((h (dex-invoke-static :self "ofObject"
               "(Landroid/util/Property;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/PropertyValuesHolder;"
               property evaluator values)))
      (dex-invoke-virtual h :self "setConverter" "(Landroid/animation/TypeConverter;)V" converter)
      (java-return h)))
  (:method "ofObject"
      "(Ljava/lang/String;Landroid/animation/TypeConverter;Landroid/graphics/Path;)Landroid/animation/PropertyValuesHolder;"
      (property-name converter path) (:public :static)
    (let ((h (java-new :self "(Ljava/lang/String;)V" property-name)))
      (dex-invoke-direct h :self "setPath" "(Landroid/graphics/Path;I)V" path -1)
      (dex-invoke-virtual h :self "setConverter" "(Landroid/animation/TypeConverter;)V" converter)
      (java-return h)))
  (:method "ofObject"
      "(Landroid/util/Property;Landroid/animation/TypeConverter;Landroid/graphics/Path;)Landroid/animation/PropertyValuesHolder;"
      (property converter path) (:public :static)
    (let ((h (java-new :self "(Landroid/util/Property;)V" property)))
      (dex-invoke-direct h :self "setPath" "(Landroid/graphics/Path;I)V" path -1)
      (dex-invoke-virtual h :self "setConverter" "(Landroid/animation/TypeConverter;)V" converter)
      (java-return h)))
  (:method "ofPathAxis"
      "(Ljava/lang/String;Landroid/util/Property;Landroid/graphics/Path;I)Landroid/animation/PropertyValuesHolder;"
      (property-name property path axis) (:static)
    (let ((h (if (dex-if-nez property)
               (java-new :self "(Landroid/util/Property;)V" property)
               (java-new :self "(Ljava/lang/String;)V" property-name))))
      (dex-invoke-direct h :self "setPath" "(Landroid/graphics/Path;I)V" path axis)
      (java-return h)))
  (:method "ofKeyframe"
      "(Ljava/lang/String;[Landroid/animation/Keyframe;)Landroid/animation/PropertyValuesHolder;"
      (property-name values) (:public :static :varargs)
    (let ((h (java-new :self "(Ljava/lang/String;)V" property-name)))
      (dex-invoke-virtual h :self "setKeyframes" "([Landroid/animation/Keyframe;)V" values)
      (java-return h)))
  (:method "setFloatValues" "([F)V" (values) (:public :varargs)
    (dex-invoke-direct this :self "frames" "(ILjava/util/function/IntFunction;Landroid/animation/Keyframe;)V"
      (dex-array-length values)
      (dex-invoke-custom "Ljava/util/function/IntFunction;" "apply" "(I)Ljava/lang/Object;"
        (:invoke-static :self "lambda$setFloatValues$0" "([FI)Landroid/animation/Keyframe;") values)
      (dex-invoke-static "Landroid/animation/Keyframe;" "ofFloat" "(F)Landroid/animation/Keyframe;"
        (dex-int-to-float 0))))
  (:method "setIntValues" "([I)V" (values) (:public :varargs)
    (dex-invoke-direct this :self "frames" "(ILjava/util/function/IntFunction;Landroid/animation/Keyframe;)V"
      (dex-array-length values)
      (dex-invoke-custom "Ljava/util/function/IntFunction;" "apply" "(I)Ljava/lang/Object;"
        (:invoke-static :self "lambda$setIntValues$1" "([II)Landroid/animation/Keyframe;") values)
      (dex-invoke-static "Landroid/animation/Keyframe;" "ofInt" "(F)Landroid/animation/Keyframe;"
        (dex-int-to-float 0))))
  (:method "setObjectValues" "([Ljava/lang/Object;)V" (values) (:public :varargs)
    (dex-invoke-direct this :self "frames" "(ILjava/util/function/IntFunction;Landroid/animation/Keyframe;)V"
      (dex-array-length values)
      (dex-invoke-custom "Ljava/util/function/IntFunction;" "apply" "(I)Ljava/lang/Object;"
        (:invoke-static :self "lambda$setObjectValues$2" "([Ljava/lang/Object;I)Landroid/animation/Keyframe;")
        values) (dex-invoke-static "Landroid/animation/Keyframe;" "ofObject" "(F)Landroid/animation/Keyframe;"
                  (dex-int-to-float 0))))
  (:method "setKeyframes" "([Landroid/animation/Keyframe;)V" (values) (:public :varargs)
    (java-set-field "keyframes" "[Landroid/animation/Keyframe;"
      (dex-new-array "[Landroid/animation/Keyframe;" (dex-array-length values)))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length values)) (setq i (dex-add-int i 1)))
        (let* ((%array-3 (java-field "keyframes" "[Landroid/animation/Keyframe;")) (%index-4 i))
          (dex-aput-object %array-3 %index-4
            (dex-invoke-virtual (dex-aget-object values i) "Landroid/animation/Keyframe;" "clone"
              "()Landroid/animation/Keyframe;"))))))
  (:method "frames" "(ILjava/util/function/IntFunction;Landroid/animation/Keyframe;)V" (n make start)
      (:private)
    (java-set-field "keyframes" "[Landroid/animation/Keyframe;"
      (dex-new-array "[Landroid/animation/Keyframe;" (if (dex-if-eq n 1) 2 n)))
    (let* ((i 0))
      (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
        (let ((k (dex-check-cast "Landroid/animation/Keyframe;"
                   (dex-invoke-interface make "Ljava/util/function/IntFunction;" "apply"
                     "(I)Ljava/lang/Object;" i))))
          (dex-invoke-virtual k "Landroid/animation/Keyframe;" "setFraction" "(F)V"
            (if (dex-if-eq n 1)
              (dex-int-to-float 1)
              (dex-div-float (dex-int-to-float i) (dex-int-to-float (dex-sub-int n 1)))))
          (let* ((%array-3 (java-field "keyframes" "[Landroid/animation/Keyframe;"))
                 (%index-4 (dex-add-int
                             (dex-sub-int
                               (dex-array-length (java-field "keyframes" "[Landroid/animation/Keyframe;")) n)
                             i)))
            (dex-aput-object %array-3 %index-4 k)))))
    (when (dex-if-eq n 1)
      (let* ((%array-6 (java-field "keyframes" "[Landroid/animation/Keyframe;")) (%index-7 0))
        (dex-aput-object %array-6 %index-7 start))))
  (:method "setEvaluator" "(Landroid/animation/TypeEvaluator;)V" (evaluator) (:public)
    (java-set-field "evaluator" "Landroid/animation/TypeEvaluator;" evaluator))
  (:method "setConverter" "(Landroid/animation/TypeConverter;)V" (converter) (:public)
    (java-set-field "converter" "Landroid/animation/TypeConverter;" converter))
  (:method "setPath" "(Landroid/graphics/Path;I)V" (path axis) (:private)
    (java-set-field "axis" "I" axis)
    (let ((points (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((measure (java-new "Landroid/graphics/PathMeasure;" "(Landroid/graphics/Path;Z)V" path 0)))
        (let ((total (dex-int-to-float 0)))
          (let ((pos (dex-new-array "[F" 2)))
            (block break-1
              (loop
                (block continue-2
                  (let ((length (dex-invoke-virtual measure "Landroid/graphics/PathMeasure;" "getLength" "()F")))
                    (let ((steps (if (dex-if-gtz (dex-cmpl-float length (dex-int-to-float 0)))
                                   (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 1
                                     (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" 256
                                       (dex-double-to-int (dex-invoke-static "Ljava/lang/Math;" "ceil" "(D)D"
                                                            (dex-float-to-double (dex-div-float length (dex-int-to-float
                                                                                                         4)))))))
                                   0)))
                      (let* ((i 0))
                        (java-loop ((dex-if-le i steps) (setq i (dex-add-int i 1)))
                          (let ((d (dex-div-float (dex-mul-float length (dex-int-to-float i))
                                     (dex-int-to-float steps))))
                            (when (not (dex-if-nez (dex-invoke-virtual measure
                                                     "Landroid/graphics/PathMeasure;" "getPosTan" "(F[F[F)Z" d
                                                     pos 0)))
                              (return-from break))
                            (dex-invoke-virtual points "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                              (java-array "[F" (dex-aget pos 0) (dex-aget pos 1) (dex-add-float total d))))))
                      (setq total (dex-add-float total length)))))
                (unless (dex-if-nez (dex-invoke-virtual measure "Landroid/graphics/PathMeasure;" "nextContour"
                                      "()Z"))
                  (return-from break-1))))
            (let ((n (dex-invoke-virtual points "Ljava/util/ArrayList;" "size" "()I")))
              (java-set-field "pathX" "[F" (dex-new-array "[F" n))
              (java-set-field "pathY" "[F" (dex-new-array "[F" n))
              (java-set-field "pathDistance" "[F" (dex-new-array "[F" n))
              (let* ((i-2 0))
                (java-loop ((dex-if-lt i-2 n) (setq i-2 (dex-add-int i-2 1)))
                  (let* ((%array-8 (java-field "pathX" "[F")) (%index-9 i-2))
                    (dex-aput %array-8 %index-9
                      (dex-aget
                        (dex-check-cast "[F" (dex-invoke-virtual points "Ljava/util/ArrayList;" "get"
                                               "(I)Ljava/lang/Object;" i-2)) 0)))
                  (let* ((%array-10 (java-field "pathY" "[F")) (%index-11 i-2))
                    (dex-aput %array-10 %index-11
                      (dex-aget
                        (dex-check-cast "[F" (dex-invoke-virtual points "Ljava/util/ArrayList;" "get"
                                               "(I)Ljava/lang/Object;" i-2)) 1)))
                  (let* ((%array-12 (java-field "pathDistance" "[F")) (%index-13 i-2))
                    (dex-aput %array-12 %index-13
                      (dex-aget
                        (dex-check-cast "[F" (dex-invoke-virtual points "Ljava/util/ArrayList;" "get"
                                               "(I)Ljava/lang/Object;" i-2)) 2)))))
              (java-set-field "keyframes" "[Landroid/animation/Keyframe;"
                (dex-new-array "[Landroid/animation/Keyframe;" 0))))))))
  (:method "pathPoint" "(F)Landroid/graphics/PointF;" (t%) (:private)
    (let ((n (dex-array-length (java-field "pathDistance" "[F"))))
      (when (dex-if-eqz n) (java-return (java-new "Landroid/graphics/PointF;" "()V")))
      (let ((d (dex-mul-float
                 (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-int-to-float 0)
                   (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F" (dex-int-to-float 1) t%))
                 (dex-aget (java-field "pathDistance" "[F") (dex-sub-int n 1)))))
        (let ((i 1))
          (java-loop ((and
                        (dex-if-lt i (dex-sub-int n 1))
                        (dex-if-ltz (dex-cmpg-float (dex-aget (java-field "pathDistance" "[F") i) d))))
            (setq i (dex-add-int i 1)))
          (when (dex-if-eq n 1)
            (java-return (java-new "Landroid/graphics/PointF;" "(FF)V" (dex-aget (java-field "pathX" "[F") 0)
                           (dex-aget (java-field "pathY" "[F") 0))))
          (let ((span (dex-sub-float (dex-aget (java-field "pathDistance" "[F") i)
                        (dex-aget (java-field "pathDistance" "[F") (dex-sub-int i 1)))))
            (let ((f (if (dex-if-gtz (dex-cmpl-float span (dex-int-to-float 0)))
                       (dex-div-float
                         (dex-sub-float d (dex-aget (java-field "pathDistance" "[F") (dex-sub-int i 1))) span)
                       (dex-int-to-float 1))))
              (java-return (java-new "Landroid/graphics/PointF;" "(FF)V"
                             (dex-add-float (dex-aget (java-field "pathX" "[F") (dex-sub-int i 1))
                               (dex-mul-float f (dex-sub-float (dex-aget (java-field "pathX" "[F") i)
                                                  (dex-aget (java-field "pathX" "[F") (dex-sub-int i 1)))))
                             (dex-add-float (dex-aget (java-field "pathY" "[F") (dex-sub-int i 1))
                               (dex-mul-float f (dex-sub-float (dex-aget (java-field "pathY" "[F") i)
                                                  (dex-aget (java-field "pathY" "[F") (dex-sub-int i 1)))))))))))))
  (:method "setPropertyName" "(Ljava/lang/String;)V" (property-name) (:public)
    (java-set-field "propertyName" "Ljava/lang/String;" property-name)
    (java-set-field "setter" "Ljava/lang/reflect/Method;"
      (let ((%value-1 0)) (java-set-field "getter" "Ljava/lang/reflect/Method;" %value-1) %value-1)))
  (:method "getPropertyName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "propertyName" "Ljava/lang/String;")))
  (:method "setProperty" "(Landroid/util/Property;)V" (property) (:public)
    (java-set-field "property" "Landroid/util/Property;" property))
  (:method "value" "(F)Ljava/lang/Object;" (t%) ()
    :form
    (let ((p-2 0) (q 0) (p-3 0) (q-2 0))
      (block method
        (when (dex-if-nez (java-field "pathDistance" "[F"))
          (let ((p (dex-invoke-direct this :self "pathPoint" "(F)Landroid/graphics/PointF;" t%)))
            (java-return (if (dex-if-eqz (java-field "axis" "I"))
                           (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;"
                             (dex-iget p "Landroid/graphics/PointF;" "x" "F"))
                           (if (dex-if-eq (java-field "axis" "I") 1)
                             (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;"
                               (dex-iget p "Landroid/graphics/PointF;" "y" "F"))
                             p)))))
        (let ((k (java-field "keyframes" "[Landroid/animation/Keyframe;")))
          (when (dex-if-eqz (dex-array-length k)) (java-return 0))
          (when (dex-if-eq (dex-array-length k) 1)
            (java-return (dex-invoke-virtual (dex-aget-object k 0) "Landroid/animation/Keyframe;" "getValue"
                           "()Ljava/lang/Object;")))
          (let ((i 1))
            (java-loop ((and
                          (dex-if-lt i (dex-sub-int (dex-array-length k) 1))
                          (dex-if-gtz (dex-cmpl-float t% (dex-invoke-virtual (dex-aget-object k i)
                                                           "Landroid/animation/Keyframe;" "getFraction" "()F")))))
              (setq i (dex-add-int i 1)))
            (let ((a (dex-aget-object k (dex-sub-int i 1))))
              (let ((b (dex-aget-object k i)))
                (let ((span (dex-sub-float
                              (dex-invoke-virtual b "Landroid/animation/Keyframe;" "getFraction" "()F")
                              (dex-invoke-virtual a "Landroid/animation/Keyframe;" "getFraction" "()F"))))
                  (let ((f (if (dex-if-eqz (dex-cmpl-float span (dex-int-to-float 0)))
                             (dex-int-to-float 1)
                             (dex-div-float
                               (dex-sub-float t% (dex-invoke-virtual a "Landroid/animation/Keyframe;"
                                                   "getFraction" "()F")) span))))
                    (when (dex-if-nez (dex-invoke-virtual b "Landroid/animation/Keyframe;" "getInterpolator"
                                        "()Landroid/animation/TimeInterpolator;"))
                      (setq f (dex-invoke-interface
                                (dex-invoke-virtual b "Landroid/animation/Keyframe;" "getInterpolator"
                                  "()Landroid/animation/TimeInterpolator;")
                                "Landroid/animation/TimeInterpolator;" "getInterpolation" "(F)F" f)))
                    (let ((x (dex-invoke-virtual a "Landroid/animation/Keyframe;" "getValue"
                               "()Ljava/lang/Object;")))
                      (let ((y (dex-invoke-virtual b "Landroid/animation/Keyframe;" "getValue"
                                 "()Ljava/lang/Object;")))
                        (when (dex-if-nez (java-field "evaluator" "Landroid/animation/TypeEvaluator;"))
                          (java-return (dex-invoke-interface
                                         (java-field "evaluator" "Landroid/animation/TypeEvaluator;")
                                         "Landroid/animation/TypeEvaluator;" "evaluate"
                                         "(FLjava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" f x y)))
                        (when (and
                                (java-instance p-2 "Ljava/lang/Integer;" x)
                                (java-instance q "Ljava/lang/Integer;" y))
                          (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf"
                                         "(I)Ljava/lang/Integer;"
                                         (dex-float-to-int (dex-add-float
                                                             (dex-int-to-float (dex-invoke-virtual p-2
                                                                                 "Ljava/lang/Integer;"
                                                                                 "intValue" "()I"))
                                                             (dex-mul-float f (dex-int-to-float (dex-sub-int
                                                                                                  (dex-invoke-virtual
                                                                                                    q
                                                                                                    "Ljava/lang/Integer;"
                                                                                                    "intValue"
                                                                                                    "()I") (dex-invoke-virtual
                                                                                                             p-2
                                                                                                             "Ljava/lang/Integer;"
                                                                                                             "intValue"
                                                                                                             "()I")))))))))
                        (when (and
                                (java-instance p-3 "Ljava/lang/Number;" x)
                                (java-instance q-2 "Ljava/lang/Number;" y))
                          (java-return (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;"
                                         (dex-add-float
                                           (dex-invoke-virtual p-3 "Ljava/lang/Number;" "floatValue" "()F")
                                           (dex-mul-float f (dex-sub-float
                                                              (dex-invoke-virtual q-2 "Ljava/lang/Number;"
                                                                "floatValue" "()F") (dex-invoke-virtual p-3
                                                                                      "Ljava/lang/Number;"
                                                                                      "floatValue" "()F")))))))
                        (java-return (if (dex-if-ltz (dex-cmpg-float f (dex-int-to-float 1))) x y)))))))))))))
  (:method "setupStart" "(Ljava/lang/Object;)V" (target) ()
    (when (dex-if-eqz target) (java-return))
    (java-for-each (k "[Landroid/animation/Keyframe;" (java-field "keyframes" "[Landroid/animation/Keyframe;"))
      (when (dex-if-nez (dex-invoke-virtual k "Landroid/animation/Keyframe;" "hasValue" "()Z"))
        (return-from continue))
      (let ((v 0))
        (dex-try
          (if (dex-if-nez (java-field "property" "Landroid/util/Property;"))
            (setq v (dex-invoke-virtual (java-field "property" "Landroid/util/Property;")
                      "Landroid/util/Property;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" target))
            (progn
              (when (dex-if-eqz (java-field "getter" "Ljava/lang/reflect/Method;"))
                (java-set-field "getter" "Ljava/lang/reflect/Method;"
                  (dex-invoke-virtual
                    (dex-invoke-virtual target "Ljava/lang/Object;" "getClass" "()Ljava/lang/Class;")
                    "Ljava/lang/Class;" "getMethod"
                    "(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;"
                    (java-string "get" ("Ljava/lang/String;" (dex-invoke-static :self "capital"
                                                               "(Ljava/lang/String;)Ljava/lang/String;"
                                                               (java-field "propertyName" "Ljava/lang/String;"))))
                    (java-array "[Ljava/lang/Class;"))))
              (setq v (dex-invoke-virtual (java-field "getter" "Ljava/lang/reflect/Method;")
                        "Ljava/lang/reflect/Method;" "invoke"
                        "(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;" target
                        (java-array "[Ljava/lang/Object;")))))
          (:catch ("Ljava/lang/ReflectiveOperationException;" "Ljava/lang/RuntimeException;") e))
        (when (dex-if-nez v)
          (dex-invoke-virtual k "Landroid/animation/Keyframe;" "setValue" "(Ljava/lang/Object;)V" v)))))
  (:method "apply" "(Ljava/lang/Object;Ljava/lang/Object;)V" (target value) ()
    :form
    (let ((n 0) (n-2 0))
      (block method
        (when (or (dex-if-eqz target) (dex-if-eqz value)) (java-return))
        (when (dex-if-nez (java-field "converter" "Landroid/animation/TypeConverter;"))
          (setq value (dex-invoke-virtual (java-field "converter" "Landroid/animation/TypeConverter;")
                        "Landroid/animation/TypeConverter;" "convert" "(Ljava/lang/Object;)Ljava/lang/Object;"
                        value)))
        (when (dex-if-nez (java-field "property" "Landroid/util/Property;"))
          (progn
            (dex-invoke-virtual (java-field "property" "Landroid/util/Property;") "Landroid/util/Property;"
              "set" "(Ljava/lang/Object;Ljava/lang/Object;)V" target value)
            (java-return)))
        (dex-try
          (progn
            (when (or
                    (dex-if-eqz (java-field "setter" "Ljava/lang/reflect/Method;"))
                    (dex-if-ne (java-field "setterClass" "Ljava/lang/Class;")
                      (dex-invoke-virtual target "Ljava/lang/Object;" "getClass" "()Ljava/lang/Class;")))
              (progn
                (java-set-field "setter" "Ljava/lang/reflect/Method;" 0)
                (java-set-field "setterClass" "Ljava/lang/Class;"
                  (dex-invoke-virtual target "Ljava/lang/Object;" "getClass" "()Ljava/lang/Class;"))
                (let ((name (java-string "set" ("Ljava/lang/String;" (dex-invoke-static :self "capital"
                                                                       "(Ljava/lang/String;)Ljava/lang/String;"
                                                                       (java-field "propertyName"
                                                                         "Ljava/lang/String;"))))))
                  (java-for-each (m "[Ljava/lang/reflect/Method;"
                                   (dex-invoke-virtual (java-field "setterClass" "Ljava/lang/Class;")
                                     "Ljava/lang/Class;" "getMethods" "()[Ljava/lang/reflect/Method;"))
                    (when (or
                            (not (dex-if-nez (dex-invoke-virtual
                                               (dex-invoke-virtual m "Ljava/lang/reflect/Method;" "getName"
                                                 "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                                               "(Ljava/lang/Object;)Z" name)))
                            (dex-if-ne
                              (dex-invoke-virtual m "Ljava/lang/reflect/Method;" "getParameterCount" "()I") 1))
                      (return-from continue))
                    (let ((p (dex-aget-object
                               (dex-invoke-virtual m "Ljava/lang/reflect/Method;" "getParameterTypes"
                                 "()[Ljava/lang/Class;") 0)))
                      (when (or
                              (or
                                (dex-if-eqz (java-field "setter" "Ljava/lang/reflect/Method;"))
                                (and
                                  (dex-if-nez (dex-instance-of value "Ljava/lang/Float;"))
                                  (dex-if-eq p (dex-const-class "F"))))
                              (and
                                (dex-if-nez (dex-instance-of value "Ljava/lang/Integer;"))
                                (dex-if-eq p (dex-const-class "I"))))
                        (java-set-field "setter" "Ljava/lang/reflect/Method;" m))))
                  (when (dex-if-eqz (java-field "setter" "Ljava/lang/reflect/Method;")) (java-return)))))
            (let ((p-2 (dex-aget-object
                         (dex-invoke-virtual (java-field "setter" "Ljava/lang/reflect/Method;")
                           "Ljava/lang/reflect/Method;" "getParameterTypes" "()[Ljava/lang/Class;") 0)))
              (if (and (dex-if-eq p-2 (dex-const-class "F")) (java-instance n "Ljava/lang/Number;" value))
                (setq value (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;"
                              (dex-invoke-virtual n "Ljava/lang/Number;" "floatValue" "()F")))
                (when (and
                        (dex-if-eq p-2 (dex-const-class "I"))
                        (java-instance n-2 "Ljava/lang/Number;" value))
                  (setq value (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                                (dex-invoke-virtual n-2 "Ljava/lang/Number;" "intValue" "()I")))))
              (dex-invoke-virtual (java-field "setter" "Ljava/lang/reflect/Method;")
                "Ljava/lang/reflect/Method;" "invoke"
                "(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;" target
                (java-array "[Ljava/lang/Object;" value))))
          (:catch ("Ljava/lang/ReflectiveOperationException;" "Ljava/lang/RuntimeException;") e)))))
  (:method "capital" "(Ljava/lang/String;)Ljava/lang/String;" (s) (:private :static)
    (java-return (if (or
                       (dex-if-eqz s)
                       (dex-if-nez (dex-invoke-virtual s "Ljava/lang/String;" "isEmpty" "()Z")))
                   (dex-const-string "")
                   (java-string
                     ("C" (dex-invoke-static "Ljava/lang/Character;" "toUpperCase" "(C)C"
                            (dex-invoke-virtual s "Ljava/lang/String;" "charAt" "(I)C" 0)))
                     ("Ljava/lang/String;" (dex-invoke-virtual s "Ljava/lang/String;" "substring"
                                             "(I)Ljava/lang/String;" 1))))))
  (:method "clone" "()Landroid/animation/PropertyValuesHolder;" () (:public)
    (dex-try
      (let ((h (dex-check-cast
                 :self (dex-invoke-super this "Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
        (dex-invoke-virtual h :self "setKeyframes" "([Landroid/animation/Keyframe;)V"
          (java-field "keyframes" "[Landroid/animation/Keyframe;"))
        (java-return h))
      (:catch ("Ljava/lang/CloneNotSupportedException;") e
        (dex-throw (java-new "Ljava/lang/AssertionError;" "(Ljava/lang/Object;)V" e)))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string ("Ljava/lang/String;" (java-field "propertyName" "Ljava/lang/String;")) ": "
                   ("I" (dex-array-length (java-field "keyframes" "[Landroid/animation/Keyframe;")))
                   " keyframes")))
  (:method "lambda$setFloatValues$0" "([FI)Landroid/animation/Keyframe;" (values i)
      (:private :static :synthetic)
    (java-return (dex-invoke-static "Landroid/animation/Keyframe;" "ofFloat"
                   "(FF)Landroid/animation/Keyframe;" (dex-int-to-float 0) (dex-aget values i))))
  (:method "lambda$setIntValues$1" "([II)Landroid/animation/Keyframe;" (values i)
      (:private :static :synthetic)
    (java-return (dex-invoke-static "Landroid/animation/Keyframe;" "ofInt" "(FI)Landroid/animation/Keyframe;"
                   (dex-int-to-float 0) (dex-aget values i))))
  (:method "lambda$setObjectValues$2" "([Ljava/lang/Object;I)Landroid/animation/Keyframe;" (values i)
      (:private :static :synthetic)
    (java-return (dex-invoke-static "Landroid/animation/Keyframe;" "ofObject"
                   "(FLjava/lang/Object;)Landroid/animation/Keyframe;" (dex-int-to-float 0)
                   (dex-aget-object values i)))))
(java-class "Landroid/animation/RectEvaluator;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/animation/TypeEvaluator;") :access (:public)
    :source "android/animation/RectEvaluator.java")
  (:field "reuse" "Landroid/graphics/Rect;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "reuse" "Landroid/graphics/Rect;" 0))
  (:method "<init>" "(Landroid/graphics/Rect;)V" (reuse) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "reuse" "Landroid/graphics/Rect;" reuse))
  (:method "evaluate" "(FLandroid/graphics/Rect;Landroid/graphics/Rect;)Landroid/graphics/Rect;"
      (fraction start-value end-value) (:public)
    (let ((l (dex-add-int (dex-iget start-value "Landroid/graphics/Rect;" "left" "I")
               (dex-float-to-int (dex-mul-float
                                   (dex-int-to-float (dex-sub-int
                                                       (dex-iget end-value "Landroid/graphics/Rect;" "left"
                                                         "I") (dex-iget start-value "Landroid/graphics/Rect;"
                                                                "left" "I"))) fraction)))))
      (let ((t% (dex-add-int (dex-iget start-value "Landroid/graphics/Rect;" "top" "I")
                  (dex-float-to-int (dex-mul-float
                                      (dex-int-to-float (dex-sub-int
                                                          (dex-iget end-value "Landroid/graphics/Rect;" "top"
                                                            "I") (dex-iget start-value
                                                                   "Landroid/graphics/Rect;" "top" "I")))
                                      fraction)))))
        (let ((r (dex-add-int (dex-iget start-value "Landroid/graphics/Rect;" "right" "I")
                   (dex-float-to-int (dex-mul-float
                                       (dex-int-to-float (dex-sub-int
                                                           (dex-iget end-value "Landroid/graphics/Rect;"
                                                             "right" "I") (dex-iget start-value
                                                                            "Landroid/graphics/Rect;" "right"
                                                                            "I"))) fraction)))))
          (let ((b (dex-add-int (dex-iget start-value "Landroid/graphics/Rect;" "bottom" "I")
                     (dex-float-to-int (dex-mul-float
                                         (dex-int-to-float (dex-sub-int
                                                             (dex-iget end-value "Landroid/graphics/Rect;"
                                                               "bottom" "I") (dex-iget start-value
                                                                               "Landroid/graphics/Rect;"
                                                                               "bottom" "I"))) fraction)))))
            (when (dex-if-eqz (java-field "reuse" "Landroid/graphics/Rect;"))
              (java-return (java-new "Landroid/graphics/Rect;" "(IIII)V" l t% r b)))
            (dex-invoke-virtual (java-field "reuse" "Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "set"
              "(IIII)V" l t% r b)
            (java-return (java-field "reuse" "Landroid/graphics/Rect;"))))))))
(java-class "Landroid/animation/StateListAnimator;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/Cloneable;") :access (:public)
    :source "android/animation/StateListAnimator.java")
  (:field "specs" "Ljava/util/ArrayList;" (:private))
  (:field "animators" "Ljava/util/ArrayList;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "specs" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "animators" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "addState" "([ILandroid/animation/Animator;)V" (specs animator) (:public)
    (dex-invoke-virtual (java-field "specs" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" specs)
    (dex-invoke-virtual (java-field "animators" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" animator))
  (:method "jumpToCurrentState" "()V" () (:public)
    (java-for-each (a "Ljava/util/ArrayList;" (java-field "animators" "Ljava/util/ArrayList;")
                     :as "Landroid/animation/Animator;" :by dex-invoke-virtual)
      (when (dex-if-nez (dex-invoke-virtual a "Landroid/animation/Animator;" "isRunning" "()Z"))
        (dex-invoke-virtual a "Landroid/animation/Animator;" "end" "()V"))))
  (:method "clone" "()Landroid/animation/StateListAnimator;" () (:public)
    (let ((s (java-new :self "()V")))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "animators" "Ljava/util/ArrayList;")
                                   "Ljava/util/ArrayList;" "size" "()I"))
                    (setq i (dex-add-int i 1)))
          (dex-invoke-virtual s :self "addState" "([ILandroid/animation/Animator;)V"
            (dex-check-cast "[I" (dex-invoke-virtual (java-field "specs" "Ljava/util/ArrayList;")
                                   "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
            (dex-invoke-virtual
              (dex-check-cast "Landroid/animation/Animator;"
                (dex-invoke-virtual (java-field "animators" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "get" "(I)Ljava/lang/Object;" i)) "Landroid/animation/Animator;" "clone"
              "()Landroid/animation/Animator;"))))
      (java-return s))))
(java-class "Landroid/animation/TimeInterpolator;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/animation/TimeInterpolator.java")
  (:method "getInterpolation" "(F)F" (input) (:public :abstract)))
(java-class "Landroid/animation/TypeConverter;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/animation/TypeConverter.java")
  (:field "fromClass" "Ljava/lang/Class;" (:private :final))
  (:field "toClass" "Ljava/lang/Class;" (:private :final))
  (:method "<init>" "(Ljava/lang/Class;Ljava/lang/Class;)V" (from-class to-class) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "fromClass" "Ljava/lang/Class;" from-class)
    (java-set-field "toClass" "Ljava/lang/Class;" to-class))
  (:method "convert" "(Ljava/lang/Object;)Ljava/lang/Object;" (value) (:public :abstract))
  (:method "getTargetType" "()Ljava/lang/Class;" () ()
    (java-return (java-field "toClass" "Ljava/lang/Class;")))
  (:method "getSourceType" "()Ljava/lang/Class;" () ()
    (java-return (java-field "fromClass" "Ljava/lang/Class;"))))
(java-class "Landroid/animation/TypeEvaluator;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/animation/TypeEvaluator.java")
  (:method "evaluate" "(FLjava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
      (fraction start-value end-value) (:public :abstract)))
(java-class "Landroid/animation/ValueAnimator;"
  (:super "Landroid/animation/Animator;" :access (:public) :source "android/animation/ValueAnimator.java")
  (:field "RESTART" "I" (:public :static :final) 1)
  (:field "REVERSE" "I" (:public :static :final) 2)
  (:field "INFINITE" "I" (:public :static :final) -1)
  (:field "durationScale" "F" (:private :static))
  (:field "duration" "J" (:private))
  (:field "startDelay" "J" (:private))
  (:field "startTime" "J" (:private))
  (:field "values" "[Landroid/animation/PropertyValuesHolder;")
  (:field "interpolator" "Landroid/animation/TimeInterpolator;" (:private))
  (:field "fraction" "F" (:private))
  (:field "running" "Z" (:private))
  (:field "repeatCount" "I" (:private))
  (:field "repeatMode" "I" (:private))
  (:field "updateListeners" "Ljava/util/ArrayList;" (:private))
  (:field "frame" "Landroid/view/Choreographer$FrameCallback;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/animation/Animator;" "<init>" "()V")
    (java-set-field "duration" "J" (dex-int-to-long 300))
    (java-set-field "startTime" "J" (dex-int-to-long -1))
    (java-set-field "interpolator" "Landroid/animation/TimeInterpolator;"
      (dex-invoke-custom "Landroid/animation/TimeInterpolator;" "getInterpolation" "(F)F"
        (:invoke-static :self "lambda$new$0" "(F)F")))
    (java-set-field "repeatMode" "I" (dex-sget :self "RESTART" "I"))
    (java-set-field "updateListeners" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "frame" "Landroid/view/Choreographer$FrameCallback;"
      (dex-invoke-custom "Landroid/view/Choreographer$FrameCallback;" "doFrame" "(J)V"
        (:invoke-virtual :self "doFrame" "(J)V") this)))
  (:method "ofFloat" "([F)Landroid/animation/ValueAnimator;" (values) (:public :static :varargs)
    (let ((a (java-new :self "()V")))
      (dex-invoke-virtual a :self "setFloatValues" "([F)V" values)
      (java-return a)))
  (:method "ofInt" "([I)Landroid/animation/ValueAnimator;" (values) (:public :static :varargs)
    (let ((a (java-new :self "()V")))
      (dex-invoke-virtual a :self "setIntValues" "([I)V" values)
      (java-return a)))
  (:method "getDurationScale" "()F" () (:public :static) (java-return (dex-sget :self "durationScale" "F")))
  (:method "areAnimatorsEnabled" "()Z" () (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmpl-float (dex-sget :self "durationScale" "F") (dex-int-to-float 0))))))
  (:method "registerDurationScaleChangeListener"
      "(Landroid/animation/ValueAnimator$DurationScaleChangeListener;)Z" (listener) (:public :static)
    (java-return 1))
  (:method "unregisterDurationScaleChangeListener"
      "(Landroid/animation/ValueAnimator$DurationScaleChangeListener;)Z" (listener) (:public :static)
    (java-return 1))
  (:method "ofArgb" "([I)Landroid/animation/ValueAnimator;" (values) (:public :static :varargs)
    (let ((a (dex-invoke-static :self "ofInt" "([I)Landroid/animation/ValueAnimator;" values)))
      (dex-invoke-virtual a :self "setEvaluator" "(Landroid/animation/TypeEvaluator;)V"
        (dex-invoke-static "Landroid/animation/ArgbEvaluator;" "getInstance"
          "()Landroid/animation/ArgbEvaluator;"))
      (java-return a)))
  (:method "ofObject"
      "(Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/ValueAnimator;"
      (evaluator values) (:public :static :varargs)
    (let ((a (java-new :self "()V")))
      (dex-invoke-virtual a :self "setObjectValues" "([Ljava/lang/Object;)V" values)
      (dex-invoke-virtual a :self "setEvaluator" "(Landroid/animation/TypeEvaluator;)V" evaluator)
      (java-return a)))
  (:method "ofPropertyValuesHolder"
      "([Landroid/animation/PropertyValuesHolder;)Landroid/animation/ValueAnimator;" (values)
      (:public :static :varargs)
    (let ((a (java-new :self "()V")))
      (dex-invoke-virtual a :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V" values)
      (java-return a)))
  (:method "setFloatValues" "([F)V" (v) (:public :varargs)
    (if (or
          (dex-if-eqz (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))
          (dex-if-eqz (dex-array-length (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))))
      (dex-invoke-virtual this :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofFloat"
            "(Ljava/lang/String;[F)Landroid/animation/PropertyValuesHolder;" (dex-const-string "") v)))
      (dex-invoke-virtual
        (dex-aget-object (java-field "values" "[Landroid/animation/PropertyValuesHolder;") 0)
        "Landroid/animation/PropertyValuesHolder;" "setFloatValues" "([F)V" v)))
  (:method "setIntValues" "([I)V" (v) (:public :varargs)
    (if (or
          (dex-if-eqz (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))
          (dex-if-eqz (dex-array-length (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))))
      (dex-invoke-virtual this :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofInt"
            "(Ljava/lang/String;[I)Landroid/animation/PropertyValuesHolder;" (dex-const-string "") v)))
      (dex-invoke-virtual
        (dex-aget-object (java-field "values" "[Landroid/animation/PropertyValuesHolder;") 0)
        "Landroid/animation/PropertyValuesHolder;" "setIntValues" "([I)V" v)))
  (:method "setObjectValues" "([Ljava/lang/Object;)V" (v) (:public :varargs)
    (if (or
          (dex-if-eqz (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))
          (dex-if-eqz (dex-array-length (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))))
      (dex-invoke-virtual this :self "setValues" "([Landroid/animation/PropertyValuesHolder;)V"
        (java-array "[Landroid/animation/PropertyValuesHolder;"
          (dex-invoke-static "Landroid/animation/PropertyValuesHolder;" "ofObject"
            "(Ljava/lang/String;Landroid/animation/TypeEvaluator;[Ljava/lang/Object;)Landroid/animation/PropertyValuesHolder;"
            (dex-const-string "") 0 v)))
      (dex-invoke-virtual
        (dex-aget-object (java-field "values" "[Landroid/animation/PropertyValuesHolder;") 0)
        "Landroid/animation/PropertyValuesHolder;" "setObjectValues" "([Ljava/lang/Object;)V" v)))
  (:method "setValues" "([Landroid/animation/PropertyValuesHolder;)V" (values) (:public :varargs)
    (java-set-field "values" "[Landroid/animation/PropertyValuesHolder;" values))
  (:method "getValues" "()[Landroid/animation/PropertyValuesHolder;" () (:public)
    (java-return (java-field "values" "[Landroid/animation/PropertyValuesHolder;")))
  (:method "setEvaluator" "(Landroid/animation/TypeEvaluator;)V" (value) (:public)
    (when (and
            (and
              (dex-if-nez value)
              (dex-if-nez (java-field "values" "[Landroid/animation/PropertyValuesHolder;")))
            (dex-if-gtz (dex-array-length (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))))
      (dex-invoke-virtual
        (dex-aget-object (java-field "values" "[Landroid/animation/PropertyValuesHolder;") 0)
        "Landroid/animation/PropertyValuesHolder;" "setEvaluator" "(Landroid/animation/TypeEvaluator;)V" value)))
  (:method "setDuration" "(J)Landroid/animation/ValueAnimator;" (duration) (:public)
    (java-set-field "duration" "J" duration)
    (java-return this))
  (:method "getDuration" "()J" () (:public) (java-return (java-field "duration" "J")))
  (:method "getStartDelay" "()J" () (:public) (java-return (java-field "startDelay" "J")))
  (:method "setStartDelay" "(J)V" (start-delay) (:public) (java-set-field "startDelay" "J" start-delay))
  (:method "setInterpolator" "(Landroid/animation/TimeInterpolator;)V" (value) (:public)
    (java-set-field "interpolator" "Landroid/animation/TimeInterpolator;"
      (if (dex-if-nez value)
        value
        (dex-invoke-custom "Landroid/animation/TimeInterpolator;" "getInterpolation" "(F)F"
          (:invoke-static :self "lambda$setInterpolator$1" "(F)F")))))
  (:method "getInterpolator" "()Landroid/animation/TimeInterpolator;" () (:public)
    (java-return (java-field "interpolator" "Landroid/animation/TimeInterpolator;")))
  (:method "setRepeatCount" "(I)V" (value) (:public) (java-set-field "repeatCount" "I" value))
  (:method "getRepeatCount" "()I" () (:public) (java-return (java-field "repeatCount" "I")))
  (:method "setRepeatMode" "(I)V" (value) (:public) (java-set-field "repeatMode" "I" value))
  (:method "getRepeatMode" "()I" () (:public) (java-return (java-field "repeatMode" "I")))
  (:method "isRunning" "()Z" () (:public) (java-return (java-field "running" "Z")))
  (:method "addUpdateListener" "(Landroid/animation/ValueAnimator$AnimatorUpdateListener;)V" (listener)
      (:public)
    (dex-invoke-virtual (java-field "updateListeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" listener))
  (:method "removeUpdateListener" "(Landroid/animation/ValueAnimator$AnimatorUpdateListener;)V" (listener)
      (:public)
    (dex-invoke-virtual (java-field "updateListeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
      "remove" "(Ljava/lang/Object;)Z" listener))
  (:method "removeAllUpdateListeners" "()V" () (:public)
    (dex-invoke-virtual (java-field "updateListeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear"
      "()V"))
  (:method "getAnimatedFraction" "()F" () (:public) (java-return (java-field "fraction" "F")))
  (:method "getAnimatedValue" "()Ljava/lang/Object;" () (:public)
    (let ((t% (dex-invoke-interface (java-field "interpolator" "Landroid/animation/TimeInterpolator;")
                "Landroid/animation/TimeInterpolator;" "getInterpolation" "(F)F" (java-field "fraction" "F"))))
      (java-return (if (and
                         (dex-if-nez (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))
                         (dex-if-gtz (dex-array-length (java-field "values"
                                                         "[Landroid/animation/PropertyValuesHolder;"))))
                     (dex-invoke-virtual
                       (dex-aget-object (java-field "values" "[Landroid/animation/PropertyValuesHolder;") 0)
                       "Landroid/animation/PropertyValuesHolder;" "value" "(F)Ljava/lang/Object;" t%)
                     (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;" t%)))))
  (:method "getAnimatedValue" "(Ljava/lang/String;)Ljava/lang/Object;" (property-name) (:public)
    (let ((t% (dex-invoke-interface (java-field "interpolator" "Landroid/animation/TimeInterpolator;")
                "Landroid/animation/TimeInterpolator;" "getInterpolation" "(F)F" (java-field "fraction" "F"))))
      (when (dex-if-nez (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))
        (java-for-each (h "[Landroid/animation/PropertyValuesHolder;"
                         (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))
          (when (dex-if-nez (dex-invoke-virtual
                              (dex-invoke-virtual h "Landroid/animation/PropertyValuesHolder;"
                                "getPropertyName" "()Ljava/lang/String;") "Ljava/lang/String;" "equals"
                              "(Ljava/lang/Object;)Z" property-name))
            (java-return (dex-invoke-virtual h "Landroid/animation/PropertyValuesHolder;" "value"
                           "(F)Ljava/lang/Object;" t%)))))
      (java-return 0)))
  (:method "animateValue" "(F)V" (fraction) ())
  (:method "getCurrentPlayTime" "()J" () (:public)
    (java-return (if (dex-if-ltz (dex-cmp-long (java-field "startTime" "J") (dex-int-to-long 0)))
                   (dex-int-to-long 0)
                   (dex-sub-long (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")
                     (java-field "startTime" "J")))))
  (:method "setCurrentPlayTime" "(J)V" (play-time) (:public)
    (java-set-field "fraction" "F"
      (if (dex-if-eqz (dex-cmp-long (java-field "duration" "J") (dex-int-to-long 0)))
        (dex-int-to-float 1)
        (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F" (dex-int-to-float 1)
          (dex-div-float (dex-long-to-float play-time) (dex-long-to-float (java-field "duration" "J")))))))
  (:method "setCurrentFraction" "(F)V" (fraction) (:public) (java-set-field "fraction" "F" fraction))
  (:method "start" "()V" () (:public)
    (java-set-field "running" "Z" 1)
    (java-set-field "startTime" "J" (dex-int-to-long -1))
    (when (dex-if-nez (dex-iget-object this "Landroid/animation/Animator;" "listeners" "Ljava/util/ArrayList;"))
      (java-for-each (l "Ljava/util/ArrayList;"
                       (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                         (dex-iget-object this "Landroid/animation/Animator;" "listeners"
                           "Ljava/util/ArrayList;")) :as "Landroid/animation/Animator$AnimatorListener;"
                       :by dex-invoke-virtual)
        (dex-invoke-interface l "Landroid/animation/Animator$AnimatorListener;" "onAnimationStart"
          "(Landroid/animation/Animator;)V" this)))
    (dex-invoke-virtual
      (dex-invoke-static "Landroid/view/Choreographer;" "getInstance" "()Landroid/view/Choreographer;")
      "Landroid/view/Choreographer;" "postFrameCallback" "(Landroid/view/Choreographer$FrameCallback;)V"
      (java-field "frame" "Landroid/view/Choreographer$FrameCallback;")))
  (:method "doFrame" "(J)V" (frame-time-nanos) (:private)
    (when (not (dex-if-nez (java-field "running" "Z"))) (java-return))
    (let ((now (dex-div-long frame-time-nanos (dex-int-to-long 1000000))))
      (when (dex-if-ltz (dex-cmp-long (java-field "startTime" "J") (dex-int-to-long 0)))
        (java-set-field "startTime" "J" (dex-add-long now (java-field "startDelay" "J"))))
      (let ((scaled (dex-float-to-long (dex-mul-float (dex-long-to-float (java-field "duration" "J"))
                                         (dex-sget :self "durationScale" "F")))))
        (java-set-field "fraction" "F"
          (if (dex-if-lez (dex-cmp-long scaled (dex-int-to-long 0)))
            (dex-int-to-float 1)
            (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-int-to-float 0)
              (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F" (dex-int-to-float 1)
                (dex-div-float (dex-long-to-float (dex-sub-long now (java-field "startTime" "J")))
                  (dex-long-to-float scaled))))))
        (dex-invoke-virtual this :self "animateValue" "(F)V" (java-field "fraction" "F"))
        (java-for-each (l "Ljava/util/ArrayList;"
                         (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                           (java-field "updateListeners" "Ljava/util/ArrayList;"))
                         :as "Landroid/animation/ValueAnimator$AnimatorUpdateListener;" :by dex-invoke-virtual)
          (dex-invoke-interface l "Landroid/animation/ValueAnimator$AnimatorUpdateListener;"
            "onAnimationUpdate" "(Landroid/animation/ValueAnimator;)V" this))
        (if (dex-if-gez (dex-cmpl-float (java-field "fraction" "F") (dex-int-to-float 1)))
          (dex-invoke-virtual this :self "end" "()V")
          (dex-invoke-virtual
            (dex-invoke-static "Landroid/view/Choreographer;" "getInstance" "()Landroid/view/Choreographer;")
            "Landroid/view/Choreographer;" "postFrameCallback" "(Landroid/view/Choreographer$FrameCallback;)V"
            (java-field "frame" "Landroid/view/Choreographer$FrameCallback;"))))))
  (:method "cancel" "()V" () (:public)
    (when (not (dex-if-nez (java-field "running" "Z"))) (java-return))
    (java-set-field "running" "Z" 0)
    (when (dex-if-nez (dex-iget-object this "Landroid/animation/Animator;" "listeners" "Ljava/util/ArrayList;"))
      (java-for-each (l "Ljava/util/ArrayList;"
                       (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                         (dex-iget-object this "Landroid/animation/Animator;" "listeners"
                           "Ljava/util/ArrayList;")) :as "Landroid/animation/Animator$AnimatorListener;"
                       :by dex-invoke-virtual)
        (dex-invoke-interface l "Landroid/animation/Animator$AnimatorListener;" "onAnimationCancel"
          "(Landroid/animation/Animator;)V" this)
        (dex-invoke-interface l "Landroid/animation/Animator$AnimatorListener;" "onAnimationEnd"
          "(Landroid/animation/Animator;)V" this))))
  (:method "end" "()V" () (:public)
    (when (not (dex-if-nez (java-field "running" "Z"))) (java-return))
    (java-set-field "running" "Z" 0)
    (java-set-field "fraction" "F" (dex-int-to-float 1))
    (dex-invoke-virtual this :self "animateValue" "(F)V" (java-field "fraction" "F"))
    (java-for-each (l "Ljava/util/ArrayList;"
                     (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                       (java-field "updateListeners" "Ljava/util/ArrayList;"))
                     :as "Landroid/animation/ValueAnimator$AnimatorUpdateListener;" :by dex-invoke-virtual)
      (dex-invoke-interface l "Landroid/animation/ValueAnimator$AnimatorUpdateListener;" "onAnimationUpdate"
        "(Landroid/animation/ValueAnimator;)V" this))
    (when (dex-if-nez (dex-iget-object this "Landroid/animation/Animator;" "listeners" "Ljava/util/ArrayList;"))
      (java-for-each (l-2 "Ljava/util/ArrayList;"
                       (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                         (dex-iget-object this "Landroid/animation/Animator;" "listeners"
                           "Ljava/util/ArrayList;")) :as "Landroid/animation/Animator$AnimatorListener;"
                       :by dex-invoke-virtual)
        (dex-invoke-interface l-2 "Landroid/animation/Animator$AnimatorListener;" "onAnimationEnd"
          "(Landroid/animation/Animator;)V" this))))
  (:method "reverse" "()V" () (:public) (dex-invoke-virtual this :self "start" "()V"))
  (:method "clone" "()Landroid/animation/ValueAnimator;" () (:public)
    (let ((a (dex-check-cast
               :self (dex-invoke-super this "Landroid/animation/Animator;" "clone"
                       "()Landroid/animation/Animator;"))))
      (dex-iput-object a :self "updateListeners" "Ljava/util/ArrayList;"
        (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
          (java-field "updateListeners" "Ljava/util/ArrayList;")))
      (when (dex-if-nez (dex-iget-object this "Landroid/animation/Animator;" "listeners"
                          "Ljava/util/ArrayList;"))
        (dex-iput-object a "Landroid/animation/Animator;" "listeners" "Ljava/util/ArrayList;"
          (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
            (dex-iget-object this "Landroid/animation/Animator;" "listeners" "Ljava/util/ArrayList;"))))
      (dex-iput-object a :self "frame" "Landroid/view/Choreographer$FrameCallback;"
        (dex-invoke-custom "Landroid/view/Choreographer$FrameCallback;" "doFrame" "(J)V"
          (:invoke-virtual :self "doFrame" "(J)V") a))
      (dex-iput-boolean a :self "running" "Z" 0)
      (dex-iput-wide a :self "startTime" "J" (dex-int-to-long -1))
      (when (dex-if-nez (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))
        (progn
          (dex-iput-object a :self "values" "[Landroid/animation/PropertyValuesHolder;"
            (dex-new-array "[Landroid/animation/PropertyValuesHolder;"
              (dex-array-length (java-field "values" "[Landroid/animation/PropertyValuesHolder;"))))
          (let* ((i 0))
            (java-loop ((dex-if-lt i (dex-array-length (java-field "values"
                                                         "[Landroid/animation/PropertyValuesHolder;")))
                        (setq i (dex-add-int i 1)))
              (let* ((%array-3 (dex-iget-object a :self "values" "[Landroid/animation/PropertyValuesHolder;"))
                     (%index-4 i))
                (dex-aput-object %array-3 %index-4
                  (dex-invoke-virtual
                    (dex-aget-object (java-field "values" "[Landroid/animation/PropertyValuesHolder;") i)
                    "Landroid/animation/PropertyValuesHolder;" "clone"
                    "()Landroid/animation/PropertyValuesHolder;")))))))
      (java-return a)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput :self "durationScale" "F" (dex-int-to-float 1)))
  (:method "lambda$new$0" "(F)F" (t%) (:private :static :synthetic)
    (java-return (dex-add-float
                   (dex-double-to-float (dex-div-double
                                          (dex-invoke-static "Ljava/lang/Math;" "cos" "(D)D"
                                            (dex-mul-double
                                              (dex-float-to-double (dex-add-float t% (dex-int-to-float 1)))
                                              (dex-sget-wide "Ljava/lang/Math;" "PI" "D")))
                                          (dex-int-to-double 2))) (dex-const-float #x3F000000))))
  (:method "lambda$setInterpolator$1" "(F)F" (t%) (:private :static :synthetic) (java-return t%)))
(java-class "Landroid/animation/ValueAnimator$AnimatorUpdateListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/animation/ValueAnimator.java" :outer "Landroid/animation/ValueAnimator;")
  (:method "onAnimationUpdate" "(Landroid/animation/ValueAnimator;)V" (animation) (:public :abstract)))
(java-class "Landroid/animation/ValueAnimator$DurationScaleChangeListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/animation/ValueAnimator.java" :outer "Landroid/animation/ValueAnimator;")
  (:method "onChanged" "(F)V" (scale) (:public :abstract)))
