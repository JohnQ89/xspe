;;;; android-app.lisp - Java classes of android-app, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/app/ActionBar;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/app/ActionBar.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "show" "()V" () (:public :abstract))
  (:method "hide" "()V" () (:public :abstract))
  (:method "isShowing" "()Z" () (:public :abstract))
  (:method "getDisplayOptions" "()I" () (:public :abstract))
  (:method "getThemedContext" "()Landroid/content/Context;" () (:public) (java-return 0))
  (:method "setHomeActionContentDescription" "(I)V" (res-id) (:public))
  (:method "setHomeAsUpIndicator" "(Landroid/graphics/drawable/Drawable;)V" (indicator) (:public)))
(java-class "Landroid/app/Activity;"
  (:super "Landroid/view/ContextThemeWrapper;"
    :interfaces
    ("Landroid/view/LayoutInflater$Factory2;" "Landroid/view/Window$Callback;"
      "Landroid/view/KeyEvent$Callback;" "Landroid/view/View$OnCreateContextMenuListener;"
      "Landroid/content/ComponentCallbacks2;") :access (:public) :source "android/app/Activity.java")
  (:field "RESULT_CANCELED" "I" (:public :static :final) 0)
  (:field "RESULT_OK" "I" (:public :static :final) -1)
  (:field "RESULT_FIRST_USER" "I" (:public :static :final) 1)
  (:field "DEFAULT_KEYS_DISABLE" "I" (:public :static :final) 0)
  (:field "DEFAULT_KEYS_DIALER" "I" (:public :static :final) 1)
  (:field "DEFAULT_KEYS_SHORTCUT" "I" (:public :static :final) 2)
  (:field "DEFAULT_KEYS_SEARCH_LOCAL" "I" (:public :static :final) 3)
  (:field "DEFAULT_KEYS_SEARCH_GLOBAL" "I" (:public :static :final) 4)
  (:field "OVERRIDE_TRANSITION_OPEN" "I" (:public :static :final) 0)
  (:field "OVERRIDE_TRANSITION_CLOSE" "I" (:public :static :final) 1)
  (:field "FOCUSED_STATE_SET" "[I" (:protected :static :final))
  (:field "application" "Landroid/app/Application;" (:private))
  (:field "intent" "Landroid/content/Intent;" (:private))
  (:field "info" "Landroid/content/pm/ActivityInfo;" (:private))
  (:field "applied" "Landroid/content/res/Configuration;" (:private :final))
  (:field "component" "Landroid/content/ComponentName;" (:private))
  (:field "window" "Landroid/view/Window;" (:private))
  (:field "windowManager" "Landroid/view/WindowManager;" (:private))
  (:field "title" "Ljava/lang/CharSequence;" (:private))
  (:field "called" "Z" (:private))
  (:field "finished" "Z" (:private))
  (:field "resumed" "Z" (:private))
  (:field "stopped" "Z" (:private))
  (:field "destroyed" "Z" (:private))
  (:field "changingConfigurations" "Z" (:private))
  (:field "visible" "Z" (:private))
  (:field "windowAdded" "Z" (:private))
  (:field "lastNonConfigurationInstance" "Ljava/lang/Object;" (:private))
  (:field "lifecycleCallbacks" "Ljava/util/ArrayList;" (:private :final))
  (:field "fragmentManager" "Landroid/app/FragmentManager;" (:private))
  (:field "resultCode" "I" (:private))
  (:field "requestedOrientation" "I" (:private))
  (:field "resultData" "Landroid/content/Intent;" (:private))
  (:field "parent" "Landroid/app/Activity;" (:private))
  (:field "mediaController" "Landroid/media/session/MediaController;" (:private))
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ContextThemeWrapper;" "<init>" "(Landroid/content/Context;I)V" 0 0)
    (java-set-field "applied" "Landroid/content/res/Configuration;"
      (dex-invoke-static "Lsnx/android/Device;" "configuration" "()Landroid/content/res/Configuration;"))
    (java-set-field "stopped" "Z" 1)
    (java-set-field "visible" "Z" 1)
    (java-set-field "lifecycleCallbacks" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "resultCode" "I" (dex-sget :self "RESULT_CANCELED" "I"))
    (java-set-field "requestedOrientation" "I"
      (dex-sget "Landroid/content/pm/ActivityInfo;" "SCREEN_ORIENTATION_UNSPECIFIED" "I"))
    (java-set-field "handler" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
  (:method "attach"
      "(Landroid/content/Context;Landroid/app/Application;Landroid/content/Intent;Landroid/content/pm/ActivityInfo;Landroid/view/WindowManager;Ljava/lang/Object;)V"
      (base app intent info wm last-non-config) (:public :final)
    (dex-invoke-virtual this :self "attachBaseContext" "(Landroid/content/Context;)V" base)
    (java-set-field "application" "Landroid/app/Application;" app)
    (java-set-field "intent" "Landroid/content/Intent;" intent)
    (java-set-field "info" "Landroid/content/pm/ActivityInfo;" info)
    (java-set-field "component" "Landroid/content/ComponentName;"
      (java-new "Landroid/content/ComponentName;" "(Ljava/lang/String;Ljava/lang/String;)V"
        (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "packageName" "Ljava/lang/String;")
        (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;")))
    (java-set-field "title" "Ljava/lang/CharSequence;"
      (dex-invoke-virtual info "Landroid/content/pm/ActivityInfo;" "loadLabel"
        "(Landroid/content/pm/PackageManager;)Ljava/lang/CharSequence;"
        (dex-invoke-virtual base "Landroid/content/Context;" "getPackageManager"
          "()Landroid/content/pm/PackageManager;")))
    (java-set-field "lastNonConfigurationInstance" "Ljava/lang/Object;" last-non-config)
    (java-set-field "window" "Landroid/view/Window;"
      (java-new "Landroid/view/Window;" "(Landroid/content/Context;)V" this))
    (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "setCallback"
      "(Landroid/view/Window$Callback;)V" this)
    (dex-invoke-virtual
      (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
        "getLayoutInflater" "()Landroid/view/LayoutInflater;") "Landroid/view/LayoutInflater;"
      "setPrivateFactory" "(Landroid/view/LayoutInflater$Factory2;)V" this)
    (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
      "setWindowManager" "(Landroid/view/WindowManager;Landroid/os/IBinder;Ljava/lang/String;)V" wm
      (java-new "Landroid/os/Binder;" "()V")
      (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "name" "Ljava/lang/String;"))
    (java-set-field "windowManager" "Landroid/view/WindowManager;" wm)
    (when (dex-if-nez (dex-iget info "Landroid/content/pm/ActivityInfo;" "softInputMode" "I"))
      (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
        "setSoftInputMode" "(I)V" (dex-iget info "Landroid/content/pm/ActivityInfo;" "softInputMode" "I")))
    (dex-invoke-virtual
      (dex-check-cast "Landroid/window/OnBackInvokedDispatcher$Default;"
        (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
          "getOnBackInvokedDispatcher" "()Landroid/window/OnBackInvokedDispatcher;"))
      "Landroid/window/OnBackInvokedDispatcher$Default;" "setFallback" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-virtual :self "onBackPressed" "()V") this))
    (java-set-field "fragmentManager" "Landroid/app/FragmentManager;"
      (java-new "Landroid/app/FragmentManager;" "(Landroid/app/Activity;)V" this))
    (let ((theme (dex-invoke-virtual info "Landroid/content/pm/ActivityInfo;" "getThemeResource" "()I")))
      (when (dex-if-nez theme) (dex-invoke-virtual this :self "setTheme" "(I)V" theme))))
  (:method "getIntent" "()Landroid/content/Intent;" () (:public)
    (java-return (java-field "intent" "Landroid/content/Intent;")))
  (:method "appliedConfiguration" "()Landroid/content/res/Configuration;" () (:public)
    (java-return (java-new "Landroid/content/res/Configuration;" "(Landroid/content/res/Configuration;)V"
                   (java-field "applied" "Landroid/content/res/Configuration;"))))
  (:method "applyConfiguration" "(Landroid/content/res/Configuration;)V" (config) (:public)
    (dex-invoke-virtual (java-field "applied" "Landroid/content/res/Configuration;")
      "Landroid/content/res/Configuration;" "setTo" "(Landroid/content/res/Configuration;)V" config))
  (:method "setIntent" "(Landroid/content/Intent;)V" (new-intent) (:public)
    (java-set-field "intent" "Landroid/content/Intent;" new-intent))
  (:method "getApplication" "()Landroid/app/Application;" () (:public :final)
    (java-return (java-field "application" "Landroid/app/Application;")))
  (:method "isChild" "()Z" () (:public :final) (java-return (b2i (dex-if-nez (java-field "parent" :self)))))
  (:method "getParent" "()Landroid/app/Activity;" () (:public :final)
    (java-return (java-field "parent" :self)))
  (:method "getWindowManager" "()Landroid/view/WindowManager;" () (:public)
    (java-return (java-field "windowManager" "Landroid/view/WindowManager;")))
  (:method "getWindow" "()Landroid/view/Window;" () (:public)
    (java-return (java-field "window" "Landroid/view/Window;")))
  (:method "requestWindowFeature" "(I)Z" (feature-id) (:public :final)
    (java-return (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
                   "Landroid/view/Window;" "requestFeature" "(I)Z" feature-id)))
  (:method "getOnBackInvokedDispatcher" "()Landroid/window/OnBackInvokedDispatcher;" () (:public)
    (java-return (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                   "getOnBackInvokedDispatcher" "()Landroid/window/OnBackInvokedDispatcher;")))
  (:method "getComponentName" "()Landroid/content/ComponentName;" () (:public)
    (java-return (java-field "component" "Landroid/content/ComponentName;")))
  (:method "getCallingActivity" "()Landroid/content/ComponentName;" () (:public) (java-return 0))
  (:method "getCallingPackage" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getReferrer" "()Landroid/net/Uri;" () (:public) (java-return 0))
  (:method "getTaskId" "()I" () (:public) (java-return 1))
  (:method "isTaskRoot" "()Z" () (:public) (java-return 1))
  (:method "moveTaskToBack" "(Z)Z" (non-root) (:public) (java-return 0))
  (:method "getCurrentFocus" "()Landroid/view/View;" () (:public)
    (java-return (if (dex-if-nez (java-field "window" "Landroid/view/Window;"))
                   (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                     "getCurrentFocus" "()Landroid/view/View;")
                   0)))
  (:method "getFragmentManager" "()Landroid/app/FragmentManager;" () (:public)
    (java-return (java-field "fragmentManager" "Landroid/app/FragmentManager;")))
  (:method "getActionBar" "()Landroid/app/ActionBar;" () (:public) (java-return 0))
  (:method "getMenuInflater" "()Landroid/view/MenuInflater;" () (:public)
    (java-return (java-new "Landroid/view/MenuInflater;" "(Landroid/content/Context;)V" this)))
  (:method "getLayoutInflater" "()Landroid/view/LayoutInflater;" () (:public)
    (java-return (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
                   "Landroid/view/Window;" "getLayoutInflater" "()Landroid/view/LayoutInflater;")))
  (:method "getTitle" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "title" "Ljava/lang/CharSequence;")))
  (:method "setTitle" "(Ljava/lang/CharSequence;)V" (title) (:public)
    (java-set-field "title" "Ljava/lang/CharSequence;" title)
    (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "setTitle"
      "(Ljava/lang/CharSequence;)V" title))
  (:method "setTitle" "(I)V" (title-id) (:public)
    (dex-invoke-virtual this :self "setTitle" "(Ljava/lang/CharSequence;)V"
      (dex-invoke-virtual this :self "getText" "(I)Ljava/lang/CharSequence;" title-id)))
  (:method "setTitleColor" "(I)V" (text-color) (:public))
  (:method "getTitleColor" "()I" () (:public :final) (java-return 0))
  (:method "isFinishing" "()Z" () (:public) (java-return (java-field "finished" "Z")))
  (:method "isDestroyed" "()Z" () (:public) (java-return (java-field "destroyed" "Z")))
  (:method "isChangingConfigurations" "()Z" () (:public)
    (java-return (java-field "changingConfigurations" "Z")))
  (:method "isInMultiWindowMode" "()Z" () (:public) (java-return 0))
  (:method "isInPictureInPictureMode" "()Z" () (:public) (java-return 0))
  (:method "enterPictureInPictureMode" "(Landroid/app/PictureInPictureParams;)Z" (params) (:public)
    (java-return 0))
  (:method "setPictureInPictureParams" "(Landroid/app/PictureInPictureParams;)V" (params) (:public))
  (:method "isVoiceInteraction" "()Z" () (:public) (java-return 0))
  (:method "isVoiceInteractionRoot" "()Z" () (:public) (java-return 0))
  (:method "isLaunchedFromBubble" "()Z" () (:public) (java-return 0))
  (:method "isActivityTransitionRunning" "()Z" () (:public) (java-return 0))
  (:method "getLastNonConfigurationInstance" "()Ljava/lang/Object;" () (:public)
    (java-return (java-field "lastNonConfigurationInstance" "Ljava/lang/Object;")))
  (:method "onRetainNonConfigurationInstance" "()Ljava/lang/Object;" () (:public) (java-return 0))
  (:method "runOnUiThread" "(Ljava/lang/Runnable;)V" (action) (:public :final)
    (if (dex-if-eq (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")
          (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
      (dex-invoke-interface action "Ljava/lang/Runnable;" "run" "()V")
      (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z" action)))
  (:method "setRequestedOrientation" "(I)V" (requested-orientation) (:public)
    (java-set-field "requestedOrientation" "I" requested-orientation)
    (dex-invoke-static "Lsnx/android/Device;" "rotate" "(I)V" requested-orientation))
  (:method "getRequestedOrientation" "()I" () (:public) (java-return (java-field "requestedOrientation" "I")))
  (:method "setVisible" "(Z)V" (visible) (:public) (java-set-field "visible" "Z" visible))
  (:method "setShowWhenLocked" "(Z)V" (show-when-locked) (:public))
  (:method "setTurnScreenOn" "(Z)V" (turn-screen-on) (:public))
  (:method "setInheritShowWhenLocked" "(Z)V" (inherit-show-when-locked) (:public))
  (:method "setTaskDescription" "(Landroid/app/ActivityManager$TaskDescription;)V" (task-description)
      (:public))
  (:method "setVolumeControlStream" "(I)V" (stream-type) (:public))
  (:method "setDefaultKeyMode" "(I)V" (mode) (:public))
  (:method "setFinishOnTouchOutside" "(Z)V" (finish) (:public))
  (:method "setLocusContext" "(Landroid/content/LocusId;Landroid/os/Bundle;)V" (locus-id bundle) (:public))
  (:method "setVrModeEnabled" "(ZLandroid/content/ComponentName;)V" (enabled requested-component) (:public))
  (:method "setMediaController" "(Landroid/media/session/MediaController;)V" (controller) (:public :final)
    (java-set-field "mediaController" "Landroid/media/session/MediaController;" controller))
  (:method "getMediaController" "()Landroid/media/session/MediaController;" () (:public :final)
    (java-return (java-field "mediaController" "Landroid/media/session/MediaController;")))
  (:method "requestDragAndDropPermissions" "(Landroid/view/DragEvent;)Landroid/view/DragAndDropPermissions;"
      (event) (:public)
    (java-return 0))
  (:method "getLocalClassName" "()Ljava/lang/String;" () (:public)
    (let ((pkg (dex-invoke-virtual this :self "getPackageName" "()Ljava/lang/String;")))
      (let ((cls (dex-invoke-virtual (java-field "component" "Landroid/content/ComponentName;")
                   "Landroid/content/ComponentName;" "getClassName" "()Ljava/lang/String;")))
        (java-return (if (and
                           (and
                             (dex-if-nez (dex-invoke-virtual cls "Ljava/lang/String;" "startsWith"
                                           "(Ljava/lang/String;)Z" pkg))
                             (dex-if-gt (dex-invoke-virtual cls "Ljava/lang/String;" "length" "()I")
                               (dex-invoke-virtual pkg "Ljava/lang/String;" "length" "()I")))
                           (dex-if-eq
                             (dex-invoke-virtual cls "Ljava/lang/String;" "charAt" "(I)C"
                               (dex-invoke-virtual pkg "Ljava/lang/String;" "length" "()I")) 46))
                       (dex-invoke-virtual cls "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                         (dex-add-int (dex-invoke-virtual pkg "Ljava/lang/String;" "length" "()I") 1))
                       cls)))))
  (:method "setRecentsScreenshotEnabled" "(Z)V" (enabled) (:public))
  (:method "setTranslucent" "(Z)V" (translucent) (:public))
  (:method "reportFullyDrawn" "()V" () (:public))
  (:method "overridePendingTransition" "(II)V" (enter-anim exit-anim) (:public))
  (:method "overridePendingTransition" "(III)V" (enter-anim exit-anim background-color) (:public))
  (:method "overrideActivityTransition" "(III)V" (override-type enter-anim exit-anim) (:public))
  (:method "overrideActivityTransition" "(IIII)V" (override-type enter-anim exit-anim background-color)
      (:public))
  (:method "clearOverrideActivityTransition" "(I)V" (override-type) (:public))
  (:method "postponeEnterTransition" "()V" () (:public))
  (:method "startPostponedEnterTransition" "()V" () (:public))
  (:method "setEnterSharedElementCallback" "(Landroid/app/SharedElementCallback;)V" (callback) (:public))
  (:method "setExitSharedElementCallback" "(Landroid/app/SharedElementCallback;)V" (callback) (:public))
  (:method "recreate" "()V" () (:public)
    (dex-invoke-static "Lsnx/android/app/Activities;" "recreate" "(Landroid/app/Activity;)V" this))
  (:method "registerActivityLifecycleCallbacks" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
      (callback) (:public)
    (let ((%monitor-1 (java-field "lifecycleCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "lifecycleCallbacks" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "add" "(Ljava/lang/Object;)Z" callback)
        (dex-monitor-exit %monitor-1))))
  (:method "unregisterActivityLifecycleCallbacks" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
      (callback) (:public)
    (let ((%monitor-1 (java-field "lifecycleCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "lifecycleCallbacks" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "remove" "(Ljava/lang/Object;)Z" callback)
        (dex-monitor-exit %monitor-1))))
  (:method "getSystemService" "(Ljava/lang/String;)Ljava/lang/Object;" (name) (:public)
    (when (dex-if-nez (dex-invoke-virtual
                        (dex-sget-object "Landroid/content/Context;" "WINDOW_SERVICE" "Ljava/lang/String;")
                        "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" name))
      (java-return (java-field "windowManager" "Landroid/view/WindowManager;")))
    (java-return (dex-invoke-super this "Landroid/view/ContextThemeWrapper;" "getSystemService"
                   "(Ljava/lang/String;)Ljava/lang/Object;" name)))
  (:method "findViewById" "(I)Landroid/view/View;" (id) (:public)
    (java-return (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
                   "Landroid/view/Window;" "findViewById" "(I)Landroid/view/View;" id)))
  (:method "requireViewById" "(I)Landroid/view/View;" (id) (:public :final)
    (let ((v (dex-invoke-virtual this :self "findViewById" "(I)Landroid/view/View;" id)))
      (when (dex-if-eqz v)
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (dex-const-string "ID does not reference a View inside this Activity"))))
      (java-return v)))
  (:method "setContentView" "(I)V" (layout-res-id) (:public)
    (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
      "Landroid/view/Window;" "setContentView" "(I)V" layout-res-id))
  (:method "getPreferences" "(I)Landroid/content/SharedPreferences;" (mode) (:public)
    (java-return (dex-invoke-virtual this :self "getSharedPreferences"
                   "(Ljava/lang/String;I)Landroid/content/SharedPreferences;"
                   (dex-invoke-virtual this :self "getLocalClassName" "()Ljava/lang/String;") mode)))
  (:method "setContentView" "(Landroid/view/View;)V" (view) (:public)
    (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
      "Landroid/view/Window;" "setContentView" "(Landroid/view/View;)V" view))
  (:method "setContentView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" (view params)
      (:public)
    (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
      "Landroid/view/Window;" "setContentView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
      view params))
  (:method "addContentView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" (view params)
      (:public)
    (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
      "Landroid/view/Window;" "addContentView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
      view params))
  (:method "callbacks" "()[Landroid/app/Application$ActivityLifecycleCallbacks;" () (:private)
    (let ((%monitor-1 (java-field "lifecycleCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-check-cast "[Landroid/app/Application$ActivityLifecycleCallbacks;"
                       (dex-invoke-virtual (java-field "lifecycleCallbacks" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                         (dex-new-array "[Landroid/app/Application$ActivityLifecycleCallbacks;" 0))))
        (dex-monitor-exit %monitor-1))))
  (:method "up" "(Landroid/app/Activity$Each;)V" (e) (:private)
    (when (dex-if-nez (java-field "application" "Landroid/app/Application;"))
      (java-for-each (c "[Landroid/app/Application$ActivityLifecycleCallbacks;"
                       (dex-invoke-virtual (java-field "application" "Landroid/app/Application;")
                         "Landroid/app/Application;" "activityCallbacks"
                         "()[Landroid/app/Application$ActivityLifecycleCallbacks;"))
        (dex-invoke-interface e "Landroid/app/Activity$Each;" "run"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" c)))
    (java-for-each (c-2 "[Landroid/app/Application$ActivityLifecycleCallbacks;"
                     (dex-invoke-direct this :self "callbacks"
                       "()[Landroid/app/Application$ActivityLifecycleCallbacks;"))
      (dex-invoke-interface e "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" c-2)))
  (:method "down" "(Landroid/app/Activity$Each;)V" (e) (:private)
    (let ((own (dex-invoke-direct this :self "callbacks"
                 "()[Landroid/app/Application$ActivityLifecycleCallbacks;")))
      (let* ((i (dex-sub-int (dex-array-length own) 1)))
        (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
          (dex-invoke-interface e "Landroid/app/Activity$Each;" "run"
            "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (dex-aget-object own i))))
      (when (dex-if-nez (java-field "application" "Landroid/app/Application;"))
        (let ((app (dex-invoke-virtual (java-field "application" "Landroid/app/Application;")
                     "Landroid/app/Application;" "activityCallbacks"
                     "()[Landroid/app/Application$ActivityLifecycleCallbacks;")))
          (let* ((i-2 (dex-sub-int (dex-array-length app) 1)))
            (java-loop ((dex-if-gez i-2) (setq i-2 (dex-sub-int i-2 1)))
              (dex-invoke-interface e "Landroid/app/Activity$Each;" "run"
                "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (dex-aget-object app i-2))))))))
  (:method "check" "(Ljava/lang/String;)V" (what) (:private)
    (when (not (dex-if-nez (java-field "called" "Z")))
      (dex-throw (java-new "Landroid/app/SuperNotCalledException;" "(Ljava/lang/String;)V"
                   (java-string "Activity "
                     ("Ljava/lang/String;" (dex-invoke-virtual
                                             (java-field "component" "Landroid/content/ComponentName;")
                                             "Landroid/content/ComponentName;" "toShortString"
                                             "()Ljava/lang/String;")) " did not call through to super."
                     ("Ljava/lang/String;" what) "()")))))
  (:method "performCreate" "(Landroid/os/Bundle;)V" (icicle) (:public :final)
    (dex-invoke-direct this :self "up" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performCreate$0"
          "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V") this icicle))
    (java-set-field "called" "Z" 0)
    (dex-invoke-virtual this :self "onCreate" "(Landroid/os/Bundle;)V" icicle)
    (dex-invoke-direct this :self "check" "(Ljava/lang/String;)V" (dex-const-string "onCreate"))
    (dex-invoke-virtual (java-field "fragmentManager" "Landroid/app/FragmentManager;")
      "Landroid/app/FragmentManager;" "dispatchCreate" "()V")
    (dex-invoke-direct this :self "up" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performCreate$1"
          "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V") this icicle)))
  (:method "performStart" "()V" () (:public :final)
    (dex-invoke-direct this :self "up" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performStart$2"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V") this))
    (java-set-field "called" "Z" 0)
    (dex-invoke-virtual this :self "onStart" "()V")
    (dex-invoke-direct this :self "check" "(Ljava/lang/String;)V" (dex-const-string "onStart"))
    (java-set-field "stopped" "Z" 0)
    (dex-invoke-virtual (java-field "fragmentManager" "Landroid/app/FragmentManager;")
      "Landroid/app/FragmentManager;" "dispatchStart" "()V")
    (dex-invoke-direct this :self "up" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performStart$3"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V") this)))
  (:method "performRestoreInstanceState" "(Landroid/os/Bundle;)V" (state) (:public :final)
    (dex-invoke-virtual this :self "onRestoreInstanceState" "(Landroid/os/Bundle;)V" state))
  (:method "performPostCreate" "(Landroid/os/Bundle;)V" (icicle) (:public :final)
    (java-set-field "called" "Z" 0)
    (dex-invoke-virtual this :self "onPostCreate" "(Landroid/os/Bundle;)V" icicle)
    (dex-invoke-direct this :self "check" "(Ljava/lang/String;)V" (dex-const-string "onPostCreate")))
  (:method "performResume" "()V" () (:public :final)
    (dex-invoke-direct this :self "up" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performResume$4"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V") this))
    (java-set-field "called" "Z" 0)
    (dex-invoke-virtual this :self "onResume" "()V")
    (dex-invoke-direct this :self "check" "(Ljava/lang/String;)V" (dex-const-string "onResume"))
    (java-set-field "resumed" "Z" 1)
    (dex-invoke-virtual (java-field "fragmentManager" "Landroid/app/FragmentManager;")
      "Landroid/app/FragmentManager;" "dispatchResume" "()V")
    (java-set-field "called" "Z" 0)
    (dex-invoke-virtual this :self "onPostResume" "()V")
    (dex-invoke-direct this :self "check" "(Ljava/lang/String;)V" (dex-const-string "onPostResume"))
    (dex-invoke-direct this :self "up" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performResume$5"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V") this)))
  (:method "makeVisible" "()V" () (:public :final)
    (when (or (dex-if-nez (java-field "windowAdded" "Z")) (not (dex-if-nez (java-field "visible" "Z"))))
      (java-return))
    (java-set-field "windowAdded" "Z" 1)
    (let* ((%object-1 (dex-invoke-virtual (java-field "window" "Landroid/view/Window;")
                        "Landroid/view/Window;" "getAttributes" "()Landroid/view/WindowManager$LayoutParams;")))
      (dex-iput %object-1 "Landroid/view/WindowManager$LayoutParams;" "type" "I"
        (dex-sget "Landroid/view/WindowManager$LayoutParams;" "TYPE_BASE_APPLICATION" "I")))
    (dex-invoke-interface (java-field "windowManager" "Landroid/view/WindowManager;")
      "Landroid/view/WindowManager;" "addView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
      (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "getDecorView"
        "()Landroid/view/View;")
      (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
        "getAttributes" "()Landroid/view/WindowManager$LayoutParams;")))
  (:method "performPause" "()V" () (:public :final)
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performPause$6"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V") this))
    (dex-invoke-virtual (java-field "fragmentManager" "Landroid/app/FragmentManager;")
      "Landroid/app/FragmentManager;" "dispatchPause" "()V")
    (java-set-field "called" "Z" 0)
    (dex-invoke-virtual this :self "onPause" "()V")
    (dex-invoke-direct this :self "check" "(Ljava/lang/String;)V" (dex-const-string "onPause"))
    (java-set-field "resumed" "Z" 0)
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performPause$7"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V") this)))
  (:method "performSaveInstanceState" "(Landroid/os/Bundle;)V" (out-state) (:public :final)
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performSaveInstanceState$8"
          "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V") this out-state))
    (dex-invoke-virtual this :self "onSaveInstanceState" "(Landroid/os/Bundle;)V" out-state)
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performSaveInstanceState$9"
          "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V") this out-state)))
  (:method "performStop" "()V" () (:public :final)
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performStop$10"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V") this))
    (dex-invoke-virtual (java-field "fragmentManager" "Landroid/app/FragmentManager;")
      "Landroid/app/FragmentManager;" "dispatchStop" "()V")
    (java-set-field "called" "Z" 0)
    (dex-invoke-virtual this :self "onStop" "()V")
    (dex-invoke-direct this :self "check" "(Ljava/lang/String;)V" (dex-const-string "onStop"))
    (java-set-field "stopped" "Z" 1)
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performStop$11"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V") this)))
  (:method "performDestroy" "()V" () (:public :final)
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performDestroy$12"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V") this))
    (java-set-field "destroyed" "Z" 1)
    (dex-invoke-virtual (java-field "fragmentManager" "Landroid/app/FragmentManager;")
      "Landroid/app/FragmentManager;" "dispatchDestroy" "()V")
    (java-set-field "called" "Z" 0)
    (dex-invoke-virtual this :self "onDestroy" "()V")
    (dex-invoke-direct this :self "check" "(Ljava/lang/String;)V" (dex-const-string "onDestroy"))
    (when (dex-if-nez (java-field "windowAdded" "Z"))
      (dex-invoke-interface (java-field "windowManager" "Landroid/view/WindowManager;")
        "Landroid/view/WindowManager;" "removeViewImmediate" "(Landroid/view/View;)V"
        (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
          "getDecorView" "()Landroid/view/View;")))
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$performDestroy$13"
          "(Landroid/app/Application$ActivityLifecycleCallbacks;)V") this)))
  (:method "performNewIntent" "(Landroid/content/Intent;)V" (intent) (:public :final)
    (dex-invoke-virtual this :self "onNewIntent" "(Landroid/content/Intent;)V" intent))
  (:method "performActivityResult" "(IILandroid/content/Intent;)V" (request-code result-code data)
      (:public :final)
    (dex-invoke-virtual this :self "onActivityResult" "(IILandroid/content/Intent;)V" request-code result-code
      data))
  (:method "setChangingConfigurations" "(Z)V" (changing) (:public :final)
    (java-set-field "changingConfigurations" "Z" changing))
  (:method "resultCode" "()I" () (:public :final) (java-return (java-field "resultCode" "I")))
  (:method "stoppedState" "()Z" () (:public :final) (java-return (java-field "stopped" "Z")))
  (:method "resultData" "()Landroid/content/Intent;" () (:public :final)
    (java-return (java-field "resultData" "Landroid/content/Intent;")))
  (:method "activityInfo" "()Landroid/content/pm/ActivityInfo;" () (:public :final)
    (java-return (java-field "info" "Landroid/content/pm/ActivityInfo;")))
  (:method "onCreate" "(Landroid/os/Bundle;)V" (saved-instance-state) (:protected)
    (when (dex-if-nez saved-instance-state)
      (let ((w (dex-invoke-virtual saved-instance-state "Landroid/os/Bundle;" "getBundle"
                 "(Ljava/lang/String;)Landroid/os/Bundle;" (dex-const-string "android:viewHierarchyState"))))
        (when (dex-if-nez w)
          (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
            "Landroid/view/Window;" "restoreHierarchyState" "(Landroid/os/Bundle;)V" w))))
    (dex-invoke-direct this :self "up" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$onCreate$14"
          "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V") this
        saved-instance-state))
    (java-set-field "called" "Z" 1))
  (:method "onCreate" "(Landroid/os/Bundle;Landroid/os/PersistableBundle;)V"
      (saved-instance-state persistent-state) (:public)
    (dex-invoke-virtual this :self "onCreate" "(Landroid/os/Bundle;)V" saved-instance-state))
  (:method "onRestoreInstanceState" "(Landroid/os/Bundle;)V" (saved-instance-state) (:protected))
  (:method "onRestoreInstanceState" "(Landroid/os/Bundle;Landroid/os/PersistableBundle;)V"
      (saved-instance-state persistent-state) (:public)
    (dex-invoke-virtual this :self "onRestoreInstanceState" "(Landroid/os/Bundle;)V" saved-instance-state))
  (:method "onPostCreate" "(Landroid/os/Bundle;)V" (saved-instance-state) (:protected)
    (java-set-field "called" "Z" 1))
  (:method "onPostCreate" "(Landroid/os/Bundle;Landroid/os/PersistableBundle;)V"
      (saved-instance-state persistent-state) (:public)
    (dex-invoke-virtual this :self "onPostCreate" "(Landroid/os/Bundle;)V" saved-instance-state))
  (:method "onStart" "()V" () (:protected)
    (dex-invoke-direct this :self "up" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$onStart$15" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V")
        this))
    (java-set-field "called" "Z" 1))
  (:method "onRestart" "()V" () (:protected) (java-set-field "called" "Z" 1))
  (:method "onStateNotSaved" "()V" () (:public))
  (:method "onResume" "()V" () (:protected)
    (dex-invoke-direct this :self "up" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$onResume$16" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V")
        this))
    (java-set-field "called" "Z" 1))
  (:method "onPostResume" "()V" () (:protected) (java-set-field "called" "Z" 1))
  (:method "onTopResumedActivityChanged" "(Z)V" (is-top-resumed-activity) (:public))
  (:method "onNewIntent" "(Landroid/content/Intent;)V" (intent) (:protected))
  (:method "onSaveInstanceState" "(Landroid/os/Bundle;)V" (out-state) (:protected)
    (dex-invoke-virtual out-state "Landroid/os/Bundle;" "putBundle" "(Ljava/lang/String;Landroid/os/Bundle;)V"
      (dex-const-string "android:viewHierarchyState")
      (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
        "Landroid/view/Window;" "saveHierarchyState" "()Landroid/os/Bundle;"))
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$onSaveInstanceState$17"
          "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V") this out-state)))
  (:method "onSaveInstanceState" "(Landroid/os/Bundle;Landroid/os/PersistableBundle;)V"
      (out-state out-persistent-state) (:public)
    (dex-invoke-virtual this :self "onSaveInstanceState" "(Landroid/os/Bundle;)V" out-state))
  (:method "onPause" "()V" () (:protected)
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$onPause$18" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V")
        this))
    (java-set-field "called" "Z" 1))
  (:method "onUserLeaveHint" "()V" () (:protected))
  (:method "onStop" "()V" () (:protected)
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$onStop$19" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V")
        this))
    (java-set-field "called" "Z" 1))
  (:method "onDestroy" "()V" () (:protected)
    (dex-invoke-direct this :self "down" "(Landroid/app/Activity$Each;)V"
      (dex-invoke-custom "Landroid/app/Activity$Each;" "run"
        "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
        (:invoke-direct :self "lambda$onDestroy$20" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V")
        this))
    (java-set-field "called" "Z" 1))
  (:method "onConfigurationChanged" "(Landroid/content/res/Configuration;)V" (new-config) (:public)
    (java-set-field "called" "Z" 1))
  (:method "onLowMemory" "()V" () (:public) (java-set-field "called" "Z" 1))
  (:method "onTrimMemory" "(I)V" (level) (:public) (java-set-field "called" "Z" 1))
  (:method "onMultiWindowModeChanged" "(ZLandroid/content/res/Configuration;)V"
      (is-in-multi-window-mode new-config) (:public)
    (dex-invoke-virtual this :self "onMultiWindowModeChanged" "(Z)V" is-in-multi-window-mode))
  (:method "onMultiWindowModeChanged" "(Z)V" (is-in-multi-window-mode) (:public))
  (:method "onPictureInPictureModeChanged" "(ZLandroid/content/res/Configuration;)V"
      (is-in-picture-in-picture-mode new-config) (:public)
    (dex-invoke-virtual this :self "onPictureInPictureModeChanged" "(Z)V" is-in-picture-in-picture-mode))
  (:method "onPictureInPictureModeChanged" "(Z)V" (is-in-picture-in-picture-mode) (:public))
  (:method "onPictureInPictureRequested" "()Z" () (:public) (java-return 0))
  (:method "onProvideAssistData" "(Landroid/os/Bundle;)V" (data) (:public))
  (:method "onEnterAnimationComplete" "()V" () (:public))
  (:method "onLocalVoiceInteractionStarted" "()V" () (:public))
  (:method "onLocalVoiceInteractionStopped" "()V" () (:public))
  (:method "finish" "()V" () (:public)
    (when (dex-if-nez (java-field "finished" "Z")) (java-return))
    (java-set-field "finished" "Z" 1)
    (dex-invoke-static "Lsnx/android/app/Activities;" "finish" "(Landroid/app/Activity;)V" this))
  (:method "finishAffinity" "()V" () (:public) (dex-invoke-virtual this :self "finish" "()V"))
  (:method "finishAfterTransition" "()V" () (:public) (dex-invoke-virtual this :self "finish" "()V"))
  (:method "finishAndRemoveTask" "()V" () (:public) (dex-invoke-virtual this :self "finish" "()V"))
  (:method "finishActivity" "(I)V" (request-code) (:public))
  (:method "setResult" "(I)V" (result-code) (:public :final) (java-set-field "resultCode" "I" result-code))
  (:method "setResult" "(ILandroid/content/Intent;)V" (result-code data) (:public :final)
    (java-set-field "resultCode" "I" result-code)
    (java-set-field "resultData" "Landroid/content/Intent;" data))
  (:method "onActivityResult" "(IILandroid/content/Intent;)V" (request-code result-code data) (:protected))
  (:method "onActivityReenter" "(ILandroid/content/Intent;)V" (result-code data) (:public))
  (:method "startActivity" "(Landroid/content/Intent;)V" (intent) (:public)
    (dex-invoke-virtual this :self "startActivity" "(Landroid/content/Intent;Landroid/os/Bundle;)V" intent 0))
  (:method "startActivity" "(Landroid/content/Intent;Landroid/os/Bundle;)V" (intent options) (:public)
    (dex-invoke-virtual this :self "startActivityForResult" "(Landroid/content/Intent;ILandroid/os/Bundle;)V"
      intent -1 options))
  (:method "startActivityForResult" "(Landroid/content/Intent;I)V" (intent request-code) (:public)
    (dex-invoke-virtual this :self "startActivityForResult" "(Landroid/content/Intent;ILandroid/os/Bundle;)V"
      intent request-code 0))
  (:method "startActivityForResult" "(Landroid/content/Intent;ILandroid/os/Bundle;)V"
      (intent request-code options) (:public)
    (dex-invoke-static "Lsnx/android/app/Activities;" "start"
      "(Landroid/app/Activity;Landroid/content/Intent;ILandroid/os/Bundle;)V" this intent request-code options))
  (:method "startActivityIfNeeded" "(Landroid/content/Intent;I)Z" (intent request-code) (:public)
    (dex-invoke-virtual this :self "startActivityForResult" "(Landroid/content/Intent;I)V" intent request-code)
    (java-return 1))
  (:method "startIntentSenderForResult"
      "(Landroid/content/IntentSender;ILandroid/content/Intent;IIILandroid/os/Bundle;)V"
      (intent request-code fill-in-intent flags-mask flags-values extra-flags options) (:public)
    (dex-throw (java-new "Landroid/content/IntentSender$SendIntentException;" "(Ljava/lang/String;)V"
                 (dex-const-string "snx: no intent senders"))))
  (:method "startIntentSenderForResult" "(Landroid/content/IntentSender;ILandroid/content/Intent;III)V"
      (intent request-code fill-in-intent flags-mask flags-values extra-flags) (:public)
    (dex-invoke-virtual this :self "startIntentSenderForResult"
      "(Landroid/content/IntentSender;ILandroid/content/Intent;IIILandroid/os/Bundle;)V" intent request-code
      fill-in-intent flags-mask flags-values extra-flags 0))
  (:method "requestPermissions" "([Ljava/lang/String;I)V" (permissions request-code) (:public :final)
    (let ((results (dex-new-array "[I" (dex-array-length permissions))))
      (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-direct :self "lambda$requestPermissions$21" "(I[Ljava/lang/String;[I)V") this request-code
          permissions results))))
  (:method "requestPermissions" "([Ljava/lang/String;II)V" (permissions request-code device-id)
      (:public :final)
    (dex-invoke-virtual this :self "requestPermissions" "([Ljava/lang/String;I)V" permissions request-code))
  (:method "onRequestPermissionsResult" "(I[Ljava/lang/String;[I)V" (request-code permissions grant-results)
      (:public))
  (:method "onRequestPermissionsResult" "(I[Ljava/lang/String;[II)V"
      (request-code permissions grant-results device-id) (:public)
    (dex-invoke-virtual this :self "onRequestPermissionsResult" "(I[Ljava/lang/String;[I)V" request-code
      permissions grant-results))
  (:method "shouldShowRequestPermissionRationale" "(Ljava/lang/String;)Z" (permission) (:public)
    (java-return 0))
  (:method "shouldShowRequestPermissionRationale" "(Ljava/lang/String;I)Z" (permission device-id) (:public)
    (java-return 0))
  (:method "onUserInteraction" "()V" () (:public))
  (:method "dispatchTouchEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (when (dex-if-eq (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getAction" "()I")
            (dex-sget "Landroid/view/MotionEvent;" "ACTION_DOWN" "I"))
      (dex-invoke-virtual this :self "onUserInteraction" "()V"))
    (when (dex-if-nez (dex-invoke-virtual
                        (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
                        "Landroid/view/Window;" "superDispatchTouchEvent" "(Landroid/view/MotionEvent;)Z" ev))
      (java-return 1))
    (java-return (dex-invoke-virtual this :self "onTouchEvent" "(Landroid/view/MotionEvent;)Z" ev)))
  (:method "dispatchKeyEvent" "(Landroid/view/KeyEvent;)Z" (event) (:public)
    (dex-invoke-virtual this :self "onUserInteraction" "()V")
    (when (dex-if-nez (dex-invoke-virtual
                        (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
                        "Landroid/view/Window;" "superDispatchKeyEvent" "(Landroid/view/KeyEvent;)Z" event))
      (java-return 1))
    (let ((decor (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
                   "Landroid/view/Window;" "getDecorView" "()Landroid/view/View;")))
      (java-return (dex-invoke-virtual event "Landroid/view/KeyEvent;" "dispatch"
                     "(Landroid/view/KeyEvent$Callback;Landroid/view/KeyEvent$DispatcherState;Ljava/lang/Object;)Z"
                     this
                     (if (dex-if-nez decor)
                       (dex-invoke-virtual decor "Landroid/view/View;" "getKeyDispatcherState"
                         "()Landroid/view/KeyEvent$DispatcherState;")
                       0) this))))
  (:method "dispatchKeyShortcutEvent" "(Landroid/view/KeyEvent;)Z" (event) (:public)
    (dex-invoke-virtual this :self "onUserInteraction" "()V")
    (java-return (b2i (or
                        (dex-if-nez (dex-invoke-virtual
                                      (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
                                      "Landroid/view/Window;" "superDispatchKeyShortcutEvent"
                                      "(Landroid/view/KeyEvent;)Z" event))
                        (dex-if-nez (dex-invoke-virtual this :self "onKeyShortcut"
                                      "(ILandroid/view/KeyEvent;)Z"
                                      (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getKeyCode" "()I")
                                      event))))))
  (:method "dispatchTrackballEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (java-return (dex-invoke-virtual this :self "onTrackballEvent" "(Landroid/view/MotionEvent;)Z" ev)))
  (:method "dispatchGenericMotionEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (dex-invoke-virtual this :self "onUserInteraction" "()V")
    (java-return (b2i (or
                        (dex-if-nez (dex-invoke-virtual
                                      (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
                                      "Landroid/view/Window;" "superDispatchGenericMotionEvent"
                                      "(Landroid/view/MotionEvent;)Z" ev))
                        (dex-if-nez (dex-invoke-virtual this :self "onGenericMotionEvent"
                                      "(Landroid/view/MotionEvent;)Z" ev))))))
  (:method "dispatchPopulateAccessibilityEvent" "(Landroid/view/accessibility/AccessibilityEvent;)Z" (event)
      (:public)
    (java-return 0))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (event) (:public) (java-return 0))
  (:method "onTrackballEvent" "(Landroid/view/MotionEvent;)Z" (event) (:public) (java-return 0))
  (:method "onGenericMotionEvent" "(Landroid/view/MotionEvent;)Z" (event) (:public) (java-return 0))
  (:method "onKeyShortcut" "(ILandroid/view/KeyEvent;)Z" (key-code event) (:public) (java-return 0))
  (:method "onKeyDown" "(ILandroid/view/KeyEvent;)Z" (key-code event) (:public)
    (when (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_BACK" "I"))
      (progn (dex-invoke-virtual event "Landroid/view/KeyEvent;" "startTracking" "()V") (java-return 1)))
    (java-return 0))
  (:method "onKeyLongPress" "(ILandroid/view/KeyEvent;)Z" (key-code event) (:public) (java-return 0))
  (:method "onKeyUp" "(ILandroid/view/KeyEvent;)Z" (key-code event) (:public)
    :form
    (let ((dd 0))
      (block method
        (when (and
                (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_BACK" "I"))
                (not (dex-if-nez (dex-invoke-virtual event "Landroid/view/KeyEvent;" "isCanceled" "()Z"))))
          (let ((d (dex-invoke-virtual this :self "getOnBackInvokedDispatcher"
                     "()Landroid/window/OnBackInvokedDispatcher;")))
            (if (java-instance dd "Landroid/window/OnBackInvokedDispatcher$Default;" d)
              (dex-invoke-virtual dd "Landroid/window/OnBackInvokedDispatcher$Default;" "invoke" "()Z")
              (dex-invoke-virtual this :self "onBackPressed" "()V"))
            (java-return 1)))
        (java-return 0))))
  (:method "onKeyMultiple" "(IILandroid/view/KeyEvent;)Z" (key-code repeat-count event) (:public)
    (java-return 0))
  (:method "onBackPressed" "()V" () (:public)
    (when (dex-if-nez (dex-invoke-virtual (java-field "fragmentManager" "Landroid/app/FragmentManager;")
                        "Landroid/app/FragmentManager;" "popBackStackImmediate" "()Z"))
      (java-return))
    (dex-invoke-virtual this :self "finishAfterTransition" "()V"))
  (:method "onNavigateUp" "()Z" () (:public) (dex-invoke-virtual this :self "finish" "()V") (java-return 1))
  (:method "getParentActivityIntent" "()Landroid/content/Intent;" () (:public)
    (let ((name (dex-iget-object (java-field "info" "Landroid/content/pm/ActivityInfo;")
                  "Landroid/content/pm/ActivityInfo;" "parentActivityName" "Ljava/lang/String;")))
      (java-return (if (dex-if-nez name)
                     (dex-invoke-virtual (java-new "Landroid/content/Intent;" "()V")
                       "Landroid/content/Intent;" "setClassName"
                       "(Landroid/content/Context;Ljava/lang/String;)Landroid/content/Intent;" this name)
                     0))))
  (:method "shouldUpRecreateTask" "(Landroid/content/Intent;)Z" (target-intent) (:public) (java-return 0))
  (:method "navigateUpTo" "(Landroid/content/Intent;)Z" (up-intent) (:public)
    (dex-invoke-virtual this :self "finish" "()V")
    (java-return 0))
  (:method "onSearchRequested" "()Z" () (:public) (java-return 0))
  (:method "onSearchRequested" "(Landroid/view/SearchEvent;)Z" (search-event) (:public) (java-return 0))
  (:method "onPointerCaptureChanged" "(Z)V" (has-capture) (:public))
  (:method "onCreatePanelView" "(I)Landroid/view/View;" (feature-id) (:public) (java-return 0))
  (:method "onCreatePanelMenu" "(ILandroid/view/Menu;)Z" (feature-id menu) (:public)
    (java-return (b2i (and
                        (dex-if-eq feature-id (dex-sget "Landroid/view/Window;" "FEATURE_OPTIONS_PANEL" "I"))
                        (dex-if-nez (dex-invoke-virtual this :self "onCreateOptionsMenu"
                                      "(Landroid/view/Menu;)Z" menu))))))
  (:method "onPreparePanel" "(ILandroid/view/View;Landroid/view/Menu;)Z" (feature-id view menu) (:public)
    (java-return (b2i (and
                        (dex-if-eq feature-id (dex-sget "Landroid/view/Window;" "FEATURE_OPTIONS_PANEL" "I"))
                        (dex-if-nez (dex-invoke-virtual this :self "onPrepareOptionsMenu"
                                      "(Landroid/view/Menu;)Z" menu))))))
  (:method "onMenuOpened" "(ILandroid/view/Menu;)Z" (feature-id menu) (:public) (java-return 1))
  (:method "onMenuItemSelected" "(ILandroid/view/MenuItem;)Z" (feature-id item) (:public)
    (java-return (b2i (and
                        (dex-if-eq feature-id (dex-sget "Landroid/view/Window;" "FEATURE_OPTIONS_PANEL" "I"))
                        (dex-if-nez (dex-invoke-virtual this :self "onOptionsItemSelected"
                                      "(Landroid/view/MenuItem;)Z" item))))))
  (:method "onPanelClosed" "(ILandroid/view/Menu;)V" (feature-id menu) (:public))
  (:method "onCreateOptionsMenu" "(Landroid/view/Menu;)Z" (menu) (:public) (java-return 1))
  (:method "onPrepareOptionsMenu" "(Landroid/view/Menu;)Z" (menu) (:public) (java-return 1))
  (:method "onOptionsItemSelected" "(Landroid/view/MenuItem;)Z" (item) (:public) (java-return 0))
  (:method "invalidateOptionsMenu" "()V" () (:public))
  (:method "openOptionsMenu" "()V" () (:public))
  (:method "closeOptionsMenu" "()V" () (:public))
  (:method "onWindowAttributesChanged" "(Landroid/view/WindowManager$LayoutParams;)V" (params) (:public))
  (:method "onContentChanged" "()V" () (:public))
  (:method "onWindowFocusChanged" "(Z)V" (has-focus) (:public))
  (:method "onAttachedToWindow" "()V" () (:public))
  (:method "onDetachedFromWindow" "()V" () (:public))
  (:method "onWindowStartingActionMode" "(Landroid/view/ActionMode$Callback;)Landroid/view/ActionMode;"
      (callback) (:public)
    (java-return 0))
  (:method "onWindowStartingActionMode" "(Landroid/view/ActionMode$Callback;I)Landroid/view/ActionMode;"
      (callback type) (:public)
    (java-return 0))
  (:method "onActionModeStarted" "(Landroid/view/ActionMode;)V" (mode) (:public))
  (:method "onActionModeFinished" "(Landroid/view/ActionMode;)V" (mode) (:public))
  (:method "startActionMode" "(Landroid/view/ActionMode$Callback;)Landroid/view/ActionMode;" (callback)
      (:public)
    (java-return 0))
  (:method "startActionMode" "(Landroid/view/ActionMode$Callback;I)Landroid/view/ActionMode;" (callback type)
      (:public)
    (java-return 0))
  (:method "onCreateContextMenu"
      "(Landroid/view/ContextMenu;Landroid/view/View;Landroid/view/ContextMenu$ContextMenuInfo;)V"
      (menu v menu-info) (:public))
  (:method "registerForContextMenu" "(Landroid/view/View;)V" (view) (:public))
  (:method "unregisterForContextMenu" "(Landroid/view/View;)V" (view) (:public))
  (:method "onCreateView"
      "(Ljava/lang/String;Landroid/content/Context;Landroid/util/AttributeSet;)Landroid/view/View;"
      (name context attrs) (:public)
    (java-return 0))
  (:method "onCreateView"
      "(Landroid/view/View;Ljava/lang/String;Landroid/content/Context;Landroid/util/AttributeSet;)Landroid/view/View;"
      (parent name context attrs) (:public)
    (java-return 0))
  (:method "onApplyThemeResource" "(Landroid/content/res/Resources$Theme;IZ)V" (theme resid first)
      (:protected)
    (dex-invoke-super this "Landroid/view/ContextThemeWrapper;" "onApplyThemeResource"
      "(Landroid/content/res/Resources$Theme;IZ)V" theme resid first))
  (:method "isResumed" "()Z" () (:public :final) (java-return (java-field "resumed" "Z")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "FOCUSED_STATE_SET" "[I" (java-array "[I" 16842908)))
  (:method "lambda$performCreate$0"
      "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V" (icicle c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPreCreated"
      "(Landroid/app/Activity;Landroid/os/Bundle;)V" this icicle))
  (:method "lambda$performCreate$1"
      "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V" (icicle c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPostCreated"
      "(Landroid/app/Activity;Landroid/os/Bundle;)V" this icicle))
  (:method "lambda$performStart$2" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPreStarted"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$performStart$3" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPostStarted"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$performResume$4" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPreResumed"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$performResume$5" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPostResumed"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$performPause$6" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPrePaused"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$performPause$7" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPostPaused"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$performSaveInstanceState$8"
      "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V" (out-state c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;"
      "onActivityPreSaveInstanceState" "(Landroid/app/Activity;Landroid/os/Bundle;)V" this out-state))
  (:method "lambda$performSaveInstanceState$9"
      "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V" (out-state c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;"
      "onActivityPostSaveInstanceState" "(Landroid/app/Activity;Landroid/os/Bundle;)V" this out-state))
  (:method "lambda$performStop$10" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPreStopped"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$performStop$11" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPostStopped"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$performDestroy$12" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPreDestroyed"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$performDestroy$13" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPostDestroyed"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$onCreate$14" "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V"
      (saved-instance-state c) (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityCreated"
      "(Landroid/app/Activity;Landroid/os/Bundle;)V" this saved-instance-state))
  (:method "lambda$onStart$15" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityStarted"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$onResume$16" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityResumed"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$onSaveInstanceState$17"
      "(Landroid/os/Bundle;Landroid/app/Application$ActivityLifecycleCallbacks;)V" (out-state c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;"
      "onActivitySaveInstanceState" "(Landroid/app/Activity;Landroid/os/Bundle;)V" this out-state))
  (:method "lambda$onPause$18" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityPaused"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$onStop$19" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityStopped"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$onDestroy$20" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c)
      (:private :synthetic)
    (dex-invoke-interface c "Landroid/app/Application$ActivityLifecycleCallbacks;" "onActivityDestroyed"
      "(Landroid/app/Activity;)V" this))
  (:method "lambda$requestPermissions$21" "(I[Ljava/lang/String;[I)V" (request-code permissions results)
      (:private :synthetic)
    (dex-invoke-virtual this :self "onRequestPermissionsResult" "(I[Ljava/lang/String;[I)V" request-code
      permissions results)))
(java-class "Landroid/app/Activity$Each;"
  (:super "Ljava/lang/Object;" :access (:private :static :abstract :interface)
    :source "android/app/Activity.java" :outer "Landroid/app/Activity;")
  (:method "run" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V" (c) (:public :abstract)))
(java-class "Landroid/app/ActivityManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/ActivityManager.java")
  (:field "RECENT_WITH_EXCLUDED" "I" (:public :static :final) 1)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getRunningAppProcesses" "()Ljava/util/List;" () (:public)
    (let ((i (java-new "Landroid/app/ActivityManager$RunningAppProcessInfo;"
               "(Ljava/lang/String;I[Ljava/lang/String;)V"
               (dex-invoke-static "Lsnx/android/Main;" "processName" "()Ljava/lang/String;")
               (dex-invoke-static "Landroid/os/Process;" "myPid" "()I")
               (java-array "[Ljava/lang/String;"
                 (dex-invoke-static "Lsnx/android/Main;" "processName" "()Ljava/lang/String;")))))
      (dex-iput i "Landroid/app/ActivityManager$RunningAppProcessInfo;" "uid" "I"
        (dex-invoke-static "Landroid/os/Process;" "myUid" "()I"))
      (java-return (dex-invoke-static "Ljava/util/Collections;" "singletonList"
                     "(Ljava/lang/Object;)Ljava/util/List;" i))))
  (:method "getMyMemoryState" "(Landroid/app/ActivityManager$RunningAppProcessInfo;)V" (out-state)
      (:public :static)
    (dex-iput-object out-state "Landroid/app/ActivityManager$RunningAppProcessInfo;" "processName"
      "Ljava/lang/String;" (dex-invoke-static "Lsnx/android/Main;" "processName" "()Ljava/lang/String;"))
    (dex-iput out-state "Landroid/app/ActivityManager$RunningAppProcessInfo;" "pid" "I"
      (dex-invoke-static "Landroid/os/Process;" "myPid" "()I"))
    (dex-iput out-state "Landroid/app/ActivityManager$RunningAppProcessInfo;" "importance" "I"
      (dex-sget "Landroid/app/ActivityManager$RunningAppProcessInfo;" "IMPORTANCE_FOREGROUND" "I")))
  (:method "getMemoryInfo" "(Landroid/app/ActivityManager$MemoryInfo;)V" (out-info) (:public)
    (let ((r (dex-invoke-static "Ljava/lang/Runtime;" "getRuntime" "()Ljava/lang/Runtime;")))
      (dex-iput-wide out-info "Landroid/app/ActivityManager$MemoryInfo;" "totalMem" "J" (dex-shl-long 8 30))
      (dex-iput-wide out-info "Landroid/app/ActivityManager$MemoryInfo;" "advertisedMem" "J"
        (dex-iget-wide out-info "Landroid/app/ActivityManager$MemoryInfo;" "totalMem" "J"))
      (dex-iput-wide out-info "Landroid/app/ActivityManager$MemoryInfo;" "availMem" "J" (dex-shl-long 4 30))
      (dex-iput-wide out-info "Landroid/app/ActivityManager$MemoryInfo;" "threshold" "J" (dex-shl-long 256 20))
      (dex-iput-boolean out-info "Landroid/app/ActivityManager$MemoryInfo;" "lowMemory" "Z" 0)))
  (:method "getMemoryClass" "()I" () (:public)
    (java-return (dex-long-to-int (dex-invoke-static "Ljava/lang/Math;" "min" "(JJ)J" (dex-int-to-long 512)
                                    (dex-shr-long
                                      (dex-invoke-virtual
                                        (dex-invoke-static "Ljava/lang/Runtime;" "getRuntime"
                                          "()Ljava/lang/Runtime;") "Ljava/lang/Runtime;" "maxMemory" "()J") 20)))))
  (:method "getLargeMemoryClass" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getMemoryClass" "()I")))
  (:method "isLowRamDevice" "()Z" () (:public) (java-return 0))
  (:method "isRunningInUserTestHarness" "()Z" () (:public :static) (java-return 0))
  (:method "isUserAMonkey" "()Z" () (:public :static) (java-return 0))
  (:method "isBackgroundRestricted" "()Z" () (:public) (java-return 0))
  (:method "clearApplicationUserData" "()Z" () (:public) (java-return 0))
  (:method "getHistoricalProcessExitReasons" "(Ljava/lang/String;II)Ljava/util/List;"
      (package-name pid max-num) (:public)
    (java-return (dex-invoke-static "Ljava/util/Collections;" "emptyList" "()Ljava/util/List;")))
  (:method "getAppTasks" "()Ljava/util/List;" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Collections;" "emptyList" "()Ljava/util/List;")))
  (:method "getProcessesInErrorState" "()Ljava/util/List;" () (:public) (java-return 0))
  (:method "getRunningTasks" "(I)Ljava/util/List;" (max-num) (:public)
    (let ((c (dex-invoke-static "Lsnx/android/app/App;" "application" "()Landroid/app/Application;")))
      (let ((launch (if (dex-if-nez c)
                      (dex-invoke-virtual
                        (dex-invoke-virtual c "Landroid/content/Context;" "getPackageManager"
                          "()Landroid/content/pm/PackageManager;") "Landroid/content/pm/PackageManager;"
                        "getLaunchIntentForPackage" "(Ljava/lang/String;)Landroid/content/Intent;"
                        (dex-invoke-virtual c "Landroid/content/Context;" "getPackageName"
                          "()Ljava/lang/String;"))
                      0)))
        (when (or (dex-if-lez max-num) (dex-if-eqz launch))
          (java-return (dex-invoke-static "Ljava/util/Collections;" "emptyList" "()Ljava/util/List;")))
        (let ((t% (java-new "Landroid/app/ActivityManager$RunningTaskInfo;" "()V")))
          (dex-iput t% "Landroid/app/ActivityManager$RunningTaskInfo;" "id" "I"
            (let ((%value-1 1))
              (dex-iput t% "Landroid/app/ActivityManager$RunningTaskInfo;" "taskId" "I" %value-1)
              %value-1))
          (dex-iput-object t% "Landroid/app/ActivityManager$RunningTaskInfo;" "baseIntent"
            "Landroid/content/Intent;" launch)
          (dex-iput-object t% "Landroid/app/ActivityManager$RunningTaskInfo;" "baseActivity"
            "Landroid/content/ComponentName;"
            (let ((%value-2 (dex-invoke-virtual launch "Landroid/content/Intent;" "getComponent"
                              "()Landroid/content/ComponentName;")))
              (dex-iput-object t% "Landroid/app/ActivityManager$RunningTaskInfo;" "topActivity"
                "Landroid/content/ComponentName;" %value-2)
              %value-2))
          (java-return (dex-invoke-static "Ljava/util/Collections;" "singletonList"
                         "(Ljava/lang/Object;)Ljava/util/List;" t%))))))
  (:method "isActivityStartAllowedOnDisplay" "(Landroid/content/Context;ILandroid/content/Intent;)Z"
      (context display-id intent) (:public)
    (java-return (b2i (dex-if-eq display-id (dex-sget "Landroid/view/Display;" "DEFAULT_DISPLAY" "I")))))
  (:method "moveTaskToFront" "(II)V" (task-id flags) (:public))
  (:method "moveTaskToFront" "(IILandroid/os/Bundle;)V" (task-id flags options) (:public))
  (:method "setProcessStateSummary" "([B)V" (state) (:public)
    (when (and (dex-if-nez state) (dex-if-gt (dex-array-length state) 128))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "State size is too large")))))
  (:method "getLauncherLargeIconDensity" "()I" () (:public)
    (java-return (dex-iget
                   (dex-invoke-static "Lsnx/android/Device;" "metrics" "()Landroid/util/DisplayMetrics;")
                   "Landroid/util/DisplayMetrics;" "densityDpi" "I")))
  (:method "getLauncherLargeIconSize" "()I" () (:public) (java-return 48)))
(java-class "Landroid/app/ActivityManager$RunningAppProcessInfo;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/ActivityManager.java"
    :outer "Landroid/app/ActivityManager;")
  (:field "IMPORTANCE_FOREGROUND" "I" (:public :static :final) 100)
  (:field "IMPORTANCE_VISIBLE" "I" (:public :static :final) 200)
  (:field "IMPORTANCE_SERVICE" "I" (:public :static :final) 300)
  (:field "IMPORTANCE_CACHED" "I" (:public :static :final) 400)
  (:field "IMPORTANCE_GONE" "I" (:public :static :final) 1000)
  (:field "processName" "Ljava/lang/String;" (:public))
  (:field "pid" "I" (:public))
  (:field "uid" "I" (:public))
  (:field "importance" "I" (:public))
  (:field "lastTrimLevel" "I" (:public))
  (:field "importanceReasonCode" "I" (:public))
  (:field "pkgList" "[Ljava/lang/String;" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "importance" "I" (dex-sget :self "IMPORTANCE_FOREGROUND" "I")))
  (:method "<init>" "(Ljava/lang/String;I[Ljava/lang/String;)V" (process-name pid pkg-list)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "importance" "I" (dex-sget :self "IMPORTANCE_FOREGROUND" "I"))
    (java-set-field "processName" "Ljava/lang/String;" process-name)
    (java-set-field "pid" "I" pid)
    (java-set-field "pkgList" "[Ljava/lang/String;" pkg-list)))
(java-class "Landroid/app/ActivityManager$MemoryInfo;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/ActivityManager.java"
    :outer "Landroid/app/ActivityManager;")
  (:field "advertisedMem" "J" (:public))
  (:field "availMem" "J" (:public))
  (:field "totalMem" "J" (:public))
  (:field "threshold" "J" (:public))
  (:field "lowMemory" "Z" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/app/ActivityManager$ProcessErrorStateInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static)
    :source "android/app/ActivityManager.java" :outer "Landroid/app/ActivityManager;")
  (:field "NO_ERROR" "I" (:public :static :final) 0)
  (:field "CRASHED" "I" (:public :static :final) 1)
  (:field "NOT_RESPONDING" "I" (:public :static :final) 2)
  (:field "condition" "I" (:public))
  (:field "pid" "I" (:public))
  (:field "uid" "I" (:public))
  (:field "processName" "Ljava/lang/String;" (:public))
  (:field "tag" "Ljava/lang/String;" (:public))
  (:field "shortMsg" "Ljava/lang/String;" (:public))
  (:field "longMsg" "Ljava/lang/String;" (:public))
  (:field "stackTrace" "Ljava/lang/String;" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/ActivityManager$RunningTaskInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static)
    :source "android/app/ActivityManager.java" :outer "Landroid/app/ActivityManager;")
  (:field "id" "I" (:public))
  (:field "taskId" "I" (:public))
  (:field "numActivities" "I" (:public))
  (:field "numRunning" "I" (:public))
  (:field "baseActivity" "Landroid/content/ComponentName;" (:public))
  (:field "topActivity" "Landroid/content/ComponentName;" (:public))
  (:field "baseIntent" "Landroid/content/Intent;" (:public))
  (:field "isRunning" "Z" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "numActivities" "I" 1)
    (java-set-field "numRunning" "I" 1)
    (java-set-field "isRunning" "Z" 1))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/ActivityManager$TaskDescription;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/ActivityManager.java"
    :outer "Landroid/app/ActivityManager;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (label) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/app/ActivityManager$TaskDescription$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/ActivityManager.java"
    :outer "Landroid/app/ActivityManager$TaskDescription;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setLabel" "(Ljava/lang/String;)Landroid/app/ActivityManager$TaskDescription$Builder;" (label)
      (:public)
    (java-return this))
  (:method "setPrimaryColor" "(I)Landroid/app/ActivityManager$TaskDescription$Builder;" (color) (:public)
    (java-return this))
  (:method "build" "()Landroid/app/ActivityManager$TaskDescription;" () (:public)
    (java-return (java-new "Landroid/app/ActivityManager$TaskDescription;" "()V"))))
(java-class "Landroid/app/ActivityOptions;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/ActivityOptions.java")
  (:field "MODE_BACKGROUND_ACTIVITY_START_SYSTEM_DEFINED" "I" (:public :static :final) 0)
  (:field "MODE_BACKGROUND_ACTIVITY_START_ALLOWED" "I" (:public :static :final) 1)
  (:field "MODE_BACKGROUND_ACTIVITY_START_DENIED" "I" (:public :static :final) 2)
  (:field "MODE_BACKGROUND_ACTIVITY_START_ALLOW_ALWAYS" "I" (:public :static :final) 3)
  (:field "KEY_LAUNCH_BOUNDS" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "android:activity.launchBounds"))
  (:field "KEY_LAUNCH_DISPLAY_ID" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "android.activity.launchDisplayId"))
  (:field "KEY_PENDING_INTENT_BACKGROUND_ACTIVITY_START_MODE" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "android.pendingIntent.backgroundActivityAllowed"))
  (:field "launchBounds" "Landroid/graphics/Rect;" (:private))
  (:field "launchDisplayId" "I" (:private))
  (:field "backgroundStartMode" "I" (:private))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "launchDisplayId" "I" -1)
    (java-set-field "backgroundStartMode" "I"
      (dex-sget :self "MODE_BACKGROUND_ACTIVITY_START_SYSTEM_DEFINED" "I")))
  (:method "makeBasic" "()Landroid/app/ActivityOptions;" () (:public :static)
    (java-return (java-new :self "()V")))
  (:method "makeCustomAnimation" "(Landroid/content/Context;II)Landroid/app/ActivityOptions;"
      (context enter-res-id exit-res-id) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "makeScaleUpAnimation" "(Landroid/view/View;IIII)Landroid/app/ActivityOptions;"
      (source start-x start-y width height) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "makeClipRevealAnimation" "(Landroid/view/View;IIII)Landroid/app/ActivityOptions;"
      (source start-x start-y width height) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "makeThumbnailScaleUpAnimation"
      "(Landroid/view/View;Landroid/graphics/Bitmap;II)Landroid/app/ActivityOptions;"
      (source thumbnail start-x start-y) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "makeSceneTransitionAnimation"
      "(Landroid/app/Activity;Landroid/view/View;Ljava/lang/String;)Landroid/app/ActivityOptions;"
      (activity shared-element shared-element-name) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "makeSceneTransitionAnimation"
      "(Landroid/app/Activity;[Landroid/util/Pair;)Landroid/app/ActivityOptions;" (activity shared-elements)
      (:public :static :varargs)
    (java-return (java-new :self "()V")))
  (:method "makeTaskLaunchBehind" "()Landroid/app/ActivityOptions;" () (:public :static)
    (java-return (java-new :self "()V")))
  (:method "getLaunchBounds" "()Landroid/graphics/Rect;" () (:public)
    (java-return (java-field "launchBounds" "Landroid/graphics/Rect;")))
  (:method "setLaunchBounds" "(Landroid/graphics/Rect;)Landroid/app/ActivityOptions;"
      (screen-space-pixel-rect) (:public)
    (java-set-field "launchBounds" "Landroid/graphics/Rect;"
      (if (dex-if-nez screen-space-pixel-rect)
        (java-new "Landroid/graphics/Rect;" "(Landroid/graphics/Rect;)V" screen-space-pixel-rect)
        0))
    (java-return this))
  (:method "getLaunchDisplayId" "()I" () (:public) (java-return (java-field "launchDisplayId" "I")))
  (:method "setLaunchDisplayId" "(I)Landroid/app/ActivityOptions;" (launch-display-id) (:public)
    (java-set-field "launchDisplayId" "I" launch-display-id)
    (java-return this))
  (:method "setPendingIntentBackgroundActivityStartMode" "(I)Landroid/app/ActivityOptions;" (state) (:public)
    (java-set-field "backgroundStartMode" "I" state)
    (java-return this))
  (:method "getPendingIntentBackgroundActivityStartMode" "()I" () (:public)
    (java-return (java-field "backgroundStartMode" "I")))
  (:method "requestUsageTimeReport" "(Landroid/app/PendingIntent;)V" (receiver) (:public))
  (:method "update" "(Landroid/app/ActivityOptions;)V" (other-options) (:public)
    (when (dex-if-nez (dex-iget-object other-options :self "launchBounds" "Landroid/graphics/Rect;"))
      (java-set-field "launchBounds" "Landroid/graphics/Rect;"
        (dex-iget-object other-options :self "launchBounds" "Landroid/graphics/Rect;")))
    (when (dex-if-ne (dex-iget other-options :self "launchDisplayId" "I") -1)
      (java-set-field "launchDisplayId" "I" (dex-iget other-options :self "launchDisplayId" "I")))
    (when (dex-if-ne (dex-iget other-options :self "backgroundStartMode" "I")
            (dex-sget :self "MODE_BACKGROUND_ACTIVITY_START_SYSTEM_DEFINED" "I"))
      (java-set-field "backgroundStartMode" "I" (dex-iget other-options :self "backgroundStartMode" "I"))))
  (:method "toBundle" "()Landroid/os/Bundle;" () (:public)
    (let ((b (java-new "Landroid/os/Bundle;" "()V")))
      (when (dex-if-nez (java-field "launchBounds" "Landroid/graphics/Rect;"))
        (dex-invoke-virtual b "Landroid/os/Bundle;" "putParcelable"
          "(Ljava/lang/String;Landroid/os/Parcelable;)V"
          (dex-sget-object :self "KEY_LAUNCH_BOUNDS" "Ljava/lang/String;")
          (java-field "launchBounds" "Landroid/graphics/Rect;")))
      (when (dex-if-ne (java-field "launchDisplayId" "I") -1)
        (dex-invoke-virtual b "Landroid/os/Bundle;" "putInt" "(Ljava/lang/String;I)V"
          (dex-sget-object :self "KEY_LAUNCH_DISPLAY_ID" "Ljava/lang/String;")
          (java-field "launchDisplayId" "I")))
      (when (dex-if-ne (java-field "backgroundStartMode" "I")
              (dex-sget :self "MODE_BACKGROUND_ACTIVITY_START_SYSTEM_DEFINED" "I"))
        (dex-invoke-virtual b "Landroid/os/Bundle;" "putInt" "(Ljava/lang/String;I)V"
          (dex-sget-object :self "KEY_PENDING_INTENT_BACKGROUND_ACTIVITY_START_MODE" "Ljava/lang/String;")
          (java-field "backgroundStartMode" "I")))
      (java-return b)))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "ActivityOptions(" ("I" (dex-invoke-virtual this :self "hashCode" "()I"))
                   "), launchBounds="
                   ("Ljava/lang/Object;" (java-field "launchBounds" "Landroid/graphics/Rect;"))
                   ", launchDisplayId=" ("I" (java-field "launchDisplayId" "I"))))))
(java-class "Landroid/app/AlarmManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/AlarmManager.java")
  (:field "RTC_WAKEUP" "I" (:public :static :final) 0)
  (:field "RTC" "I" (:public :static :final) 1)
  (:field "ELAPSED_REALTIME_WAKEUP" "I" (:public :static :final) 2)
  (:field "ELAPSED_REALTIME" "I" (:public :static :final) 3)
  (:field "INTERVAL_FIFTEEN_MINUTES" "J" (:public :static :final) 900000)
  (:field "INTERVAL_HALF_HOUR" "J" (:public :static :final) 1800000)
  (:field "INTERVAL_HOUR" "J" (:public :static :final) 3600000)
  (:field "INTERVAL_DAY" "J" (:public :static :final) 86400000)
  (:field "alarms" "Ljava/util/HashMap;" (:private :final))
  (:field "nextClock" "Landroid/app/AlarmManager$AlarmClockInfo;" (:private))
  (:field "nextClockOperation" "Landroid/app/PendingIntent;" (:private))
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "alarms" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "handler" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
  (:method "delay" "(IJ)J" (type trigger-at-millis) (:private)
    (let ((now (if (or
                     (dex-if-eq type (dex-sget :self "RTC" "I"))
                     (dex-if-eq type (dex-sget :self "RTC_WAKEUP" "I")))
                 (dex-invoke-static "Ljava/lang/System;" "currentTimeMillis" "()J")
                 (dex-invoke-static "Landroid/os/SystemClock;" "elapsedRealtime" "()J"))))
      (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(JJ)J" (dex-int-to-long 0)
                     (dex-sub-long trigger-at-millis now)))))
  (:method "set" "(IJLandroid/app/PendingIntent;)V" (type trigger-at-millis operation) (:public)
    (dex-invoke-virtual this :self "cancel" "(Landroid/app/PendingIntent;)V" operation)
    (let ((r (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
               (:invoke-direct :self "lambda$set$0" "(Landroid/app/PendingIntent;)V") this operation)))
      (let ((%monitor-1 (java-field "alarms" "Ljava/util/HashMap;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (dex-check-cast "Ljava/lang/Runnable;"
            (dex-invoke-virtual (java-field "alarms" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
              "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" operation r))
          (dex-monitor-exit %monitor-1)))
      (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "postDelayed"
        "(Ljava/lang/Runnable;J)Z" r (dex-invoke-direct this :self "delay" "(IJ)J" type trigger-at-millis))))
  (:method "setExact" "(IJLandroid/app/PendingIntent;)V" (type trigger-at-millis operation) (:public)
    (dex-invoke-virtual this :self "set" "(IJLandroid/app/PendingIntent;)V" type trigger-at-millis operation))
  (:method "setExactAndAllowWhileIdle" "(IJLandroid/app/PendingIntent;)V" (type trigger-at-millis operation)
      (:public)
    (dex-invoke-virtual this :self "set" "(IJLandroid/app/PendingIntent;)V" type trigger-at-millis operation))
  (:method "setAndAllowWhileIdle" "(IJLandroid/app/PendingIntent;)V" (type trigger-at-millis operation)
      (:public)
    (dex-invoke-virtual this :self "set" "(IJLandroid/app/PendingIntent;)V" type trigger-at-millis operation))
  (:method "setWindow" "(IJJLandroid/app/PendingIntent;)V"
      (type window-start-millis window-length-millis operation) (:public)
    (dex-invoke-virtual this :self "set" "(IJLandroid/app/PendingIntent;)V" type window-start-millis operation))
  (:method "setRepeating" "(IJJLandroid/app/PendingIntent;)V"
      (type trigger-at-millis interval-millis operation) (:public)
    (dex-invoke-virtual this :self "set" "(IJLandroid/app/PendingIntent;)V" type trigger-at-millis operation))
  (:method "setInexactRepeating" "(IJJLandroid/app/PendingIntent;)V"
      (type trigger-at-millis interval-millis operation) (:public)
    (dex-invoke-virtual this :self "set" "(IJLandroid/app/PendingIntent;)V" type trigger-at-millis operation))
  (:method "cancel" "(Landroid/app/PendingIntent;)V" (operation) (:public)
    (let ((r 0))
      (let ((%monitor-1 (java-field "alarms" "Ljava/util/HashMap;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (setq r (dex-check-cast "Ljava/lang/Runnable;"
                    (dex-invoke-virtual (java-field "alarms" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                      "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" operation)))
          (dex-monitor-exit %monitor-1)))
      (when (dex-if-nez r)
        (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;"
          "removeCallbacks" "(Ljava/lang/Runnable;)V" r))))
  (:method "canScheduleExactAlarms" "()Z" () (:public) (java-return 1))
  (:method "setAlarmClock" "(Landroid/app/AlarmManager$AlarmClockInfo;Landroid/app/PendingIntent;)V"
      (info operation) (:public)
    (dex-invoke-virtual this :self "set" "(IJLandroid/app/PendingIntent;)V" (dex-sget :self "RTC_WAKEUP" "I")
      (dex-invoke-virtual info "Landroid/app/AlarmManager$AlarmClockInfo;" "getTriggerTime" "()J") operation)
    (let ((%monitor-1 (java-field "alarms" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "nextClock" "Landroid/app/AlarmManager$AlarmClockInfo;" info)
          (java-set-field "nextClockOperation" "Landroid/app/PendingIntent;" operation))
        (dex-monitor-exit %monitor-1))))
  (:method "getNextAlarmClock" "()Landroid/app/AlarmManager$AlarmClockInfo;" () (:public)
    (let ((%monitor-1 (java-field "alarms" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (if (dex-if-nez (dex-invoke-virtual (java-field "alarms" "Ljava/util/HashMap;")
                                       "Ljava/util/HashMap;" "containsKey" "(Ljava/lang/Object;)Z"
                                       (java-field "nextClockOperation" "Landroid/app/PendingIntent;")))
                       (java-field "nextClock" "Landroid/app/AlarmManager$AlarmClockInfo;")
                       0))
        (dex-monitor-exit %monitor-1))))
  (:method "lambda$set$0" "(Landroid/app/PendingIntent;)V" (operation) (:private :synthetic)
    (let ((%monitor-1 (java-field "alarms" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-check-cast "Ljava/lang/Runnable;"
          (dex-invoke-virtual (java-field "alarms" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "remove"
            "(Ljava/lang/Object;)Ljava/lang/Object;" operation))
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-virtual operation "Landroid/app/PendingIntent;" "sendQuietly" "()V")))
(java-class "Landroid/app/AlarmManager$AlarmClockInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static :final)
    :source "android/app/AlarmManager.java" :outer "Landroid/app/AlarmManager;")
  (:field "triggerTime" "J" (:private :final))
  (:field "showIntent" "Landroid/app/PendingIntent;" (:private :final))
  (:method "<init>" "(JLandroid/app/PendingIntent;)V" (trigger-time show-intent) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "triggerTime" "J" trigger-time)
    (java-set-field "showIntent" "Landroid/app/PendingIntent;" show-intent))
  (:method "getTriggerTime" "()J" () (:public) (java-return (java-field "triggerTime" "J")))
  (:method "getShowIntent" "()Landroid/app/PendingIntent;" () (:public)
    (java-return (java-field "showIntent" "Landroid/app/PendingIntent;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/AlertDialog;"
  (:super "Landroid/app/Dialog;" :interfaces ("Landroid/content/DialogInterface;") :access (:public)
    :source "android/app/AlertDialog.java")
  (:field "title" "Ljava/lang/CharSequence;" (:private))
  (:field "message" "Ljava/lang/CharSequence;" (:private))
  (:field "view" "Landroid/view/View;" (:private))
  (:field "titleView" "Landroid/widget/TextView;" (:private))
  (:field "messageView" "Landroid/widget/TextView;" (:private))
  (:field "buttonText" "[Ljava/lang/CharSequence;" (:private :final))
  (:field "buttonListener" "[Landroid/content/DialogInterface$OnClickListener;" (:private :final))
  (:field "buttons" "[Landroid/widget/Button;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:protected :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;I)V" context 0))
  (:method "<init>" "(Landroid/content/Context;I)V" (context theme-res-id) (:protected :constructor)
    (dex-invoke-direct this "Landroid/app/Dialog;" "<init>" "(Landroid/content/Context;I)V" context
      theme-res-id)
    (java-set-field "buttonText" "[Ljava/lang/CharSequence;" (dex-new-array "[Ljava/lang/CharSequence;" 3))
    (java-set-field "buttonListener" "[Landroid/content/DialogInterface$OnClickListener;"
      (dex-new-array "[Landroid/content/DialogInterface$OnClickListener;" 3))
    (java-set-field "buttons" "[Landroid/widget/Button;" (dex-new-array "[Landroid/widget/Button;" 3)))
  (:method "<init>" "(Landroid/content/Context;ZLandroid/content/DialogInterface$OnCancelListener;)V"
      (context cancelable cancel-listener) (:protected :constructor)
    (dex-invoke-direct this "Landroid/app/Dialog;" "<init>"
      "(Landroid/content/Context;ZLandroid/content/DialogInterface$OnCancelListener;)V" context cancelable
      cancel-listener)
    (java-set-field "buttonText" "[Ljava/lang/CharSequence;" (dex-new-array "[Ljava/lang/CharSequence;" 3))
    (java-set-field "buttonListener" "[Landroid/content/DialogInterface$OnClickListener;"
      (dex-new-array "[Landroid/content/DialogInterface$OnClickListener;" 3))
    (java-set-field "buttons" "[Landroid/widget/Button;" (dex-new-array "[Landroid/widget/Button;" 3)))
  (:method "setTitle" "(Ljava/lang/CharSequence;)V" (title) (:public)
    (java-set-field "title" "Ljava/lang/CharSequence;" title)
    (dex-invoke-super this "Landroid/app/Dialog;" "setTitle" "(Ljava/lang/CharSequence;)V" title)
    (dex-invoke-static :self "display" "(Landroid/widget/TextView;Ljava/lang/CharSequence;)V"
      (java-field "titleView" "Landroid/widget/TextView;") title))
  (:method "setMessage" "(Ljava/lang/CharSequence;)V" (message) (:public)
    (java-set-field "message" "Ljava/lang/CharSequence;" message)
    (dex-invoke-static :self "display" "(Landroid/widget/TextView;Ljava/lang/CharSequence;)V"
      (java-field "messageView" "Landroid/widget/TextView;") message))
  (:method "setView" "(Landroid/view/View;)V" (view) (:public)
    (java-set-field "view" "Landroid/view/View;" view))
  (:method "setView" "(Landroid/view/View;IIII)V"
      (view view-spacing-left view-spacing-top view-spacing-right view-spacing-bottom) (:public)
    (when (dex-if-nez view)
      (dex-invoke-virtual view "Landroid/view/View;" "setPadding" "(IIII)V" view-spacing-left view-spacing-top
        view-spacing-right view-spacing-bottom))
    (java-set-field "view" "Landroid/view/View;" view))
  (:method "setButton" "(ILjava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)V"
      (which-button text listener) (:public)
    (let ((i (dex-invoke-static :self "slot" "(I)I" which-button)))
      (let* ((%array-1 (java-field "buttonText" "[Ljava/lang/CharSequence;")) (%index-2 i))
        (dex-aput-object %array-1 %index-2 text))
      (let* ((%array-3 (java-field "buttonListener" "[Landroid/content/DialogInterface$OnClickListener;"))
             (%index-4 i))
        (dex-aput-object %array-3 %index-4 listener))))
  (:method "getButton" "(I)Landroid/widget/Button;" (which-button) (:public)
    (java-return (dex-aget-object (java-field "buttons" "[Landroid/widget/Button;")
                   (dex-invoke-static :self "slot" "(I)I" which-button))))
  (:method "setIcon" "(I)V" (res-id) (:public))
  (:method "setIcon" "(Landroid/graphics/drawable/Drawable;)V" (icon) (:public))
  (:method "slot" "(I)I" (which) (:private :static) (java-return (dex-sub-int -1 which)))
  (:method "display" "(Landroid/widget/TextView;Ljava/lang/CharSequence;)V" (v text) (:private :static)
    (when (dex-if-eqz v) (java-return))
    (dex-invoke-virtual v "Landroid/widget/TextView;" "setText" "(Ljava/lang/CharSequence;)V" text)
    (dex-invoke-virtual v "Landroid/widget/TextView;" "setVisibility" "(I)V"
      (if (and
            (dex-if-nez text)
            (dex-if-gtz (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I")))
        (dex-sget "Landroid/view/View;" "VISIBLE" "I")
        (dex-sget "Landroid/view/View;" "GONE" "I"))))
  (:method "onCreate" "(Landroid/os/Bundle;)V" (saved-instance-state) (:protected)
    (dex-invoke-super this "Landroid/app/Dialog;" "onCreate" "(Landroid/os/Bundle;)V" saved-instance-state)
    (let ((c (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")))
      (let ((pad (dex-float-to-int (dex-mul-float (dex-int-to-float 24)
                                     (dex-iget
                                       (dex-invoke-virtual
                                         (dex-invoke-virtual c "Landroid/content/Context;" "getResources"
                                           "()Landroid/content/res/Resources;")
                                         "Landroid/content/res/Resources;" "getDisplayMetrics"
                                         "()Landroid/util/DisplayMetrics;") "Landroid/util/DisplayMetrics;"
                                       "density" "F")))))
        (let ((root (java-new "Landroid/widget/LinearLayout;" "(Landroid/content/Context;)V" c)))
          (dex-invoke-virtual root "Landroid/widget/LinearLayout;" "setOrientation" "(I)V"
            (dex-sget "Landroid/widget/LinearLayout;" "VERTICAL" "I"))
          (dex-invoke-virtual root "Landroid/widget/LinearLayout;" "setPadding" "(IIII)V" pad pad pad
            (dex-div-int pad 3))
          (java-set-field "titleView" "Landroid/widget/TextView;"
            (java-new "Landroid/widget/TextView;" "(Landroid/content/Context;)V" c))
          (dex-invoke-virtual (java-field "titleView" "Landroid/widget/TextView;") "Landroid/widget/TextView;"
            "setTextSize" "(F)V" (dex-int-to-float 20))
          (dex-invoke-static :self "display" "(Landroid/widget/TextView;Ljava/lang/CharSequence;)V"
            (java-field "titleView" "Landroid/widget/TextView;")
            (java-field "title" "Ljava/lang/CharSequence;"))
          (dex-invoke-virtual root "Landroid/widget/LinearLayout;" "addView" "(Landroid/view/View;)V"
            (java-field "titleView" "Landroid/widget/TextView;"))
          (java-set-field "messageView" "Landroid/widget/TextView;"
            (java-new "Landroid/widget/TextView;" "(Landroid/content/Context;)V" c))
          (dex-invoke-static :self "display" "(Landroid/widget/TextView;Ljava/lang/CharSequence;)V"
            (java-field "messageView" "Landroid/widget/TextView;")
            (java-field "message" "Ljava/lang/CharSequence;"))
          (dex-invoke-virtual root "Landroid/widget/LinearLayout;" "addView" "(Landroid/view/View;)V"
            (java-field "messageView" "Landroid/widget/TextView;"))
          (when (dex-if-nez (java-field "view" "Landroid/view/View;"))
            (dex-invoke-virtual root "Landroid/widget/LinearLayout;" "addView" "(Landroid/view/View;)V"
              (java-field "view" "Landroid/view/View;")))
          (let ((bar (java-new "Landroid/widget/LinearLayout;" "(Landroid/content/Context;)V" c)))
            (dex-invoke-virtual bar "Landroid/widget/LinearLayout;" "setOrientation" "(I)V"
              (dex-sget "Landroid/widget/LinearLayout;" "HORIZONTAL" "I"))
            (java-for-each (which "[I" (java-array "[I"
                                         (dex-sget "Landroid/content/DialogInterface;" "BUTTON_NEUTRAL" "I")
                                         (dex-sget "Landroid/content/DialogInterface;" "BUTTON_NEGATIVE" "I")
                                         (dex-sget "Landroid/content/DialogInterface;" "BUTTON_POSITIVE" "I")))
              (let ((i (dex-invoke-static :self "slot" "(I)I" which)))
                (when (dex-if-eqz (dex-aget-object (java-field "buttonText" "[Ljava/lang/CharSequence;") i))
                  (return-from continue))
                (let ((b (java-new "Landroid/widget/Button;" "(Landroid/content/Context;)V" c)))
                  (dex-invoke-virtual b "Landroid/widget/Button;" "setText" "(Ljava/lang/CharSequence;)V"
                    (dex-aget-object (java-field "buttonText" "[Ljava/lang/CharSequence;") i))
                  (dex-invoke-virtual b "Landroid/widget/Button;" "setOnClickListener"
                    "(Landroid/view/View$OnClickListener;)V"
                    (dex-invoke-custom "Landroid/view/View$OnClickListener;" "onClick"
                      "(Landroid/view/View;)V"
                      (:invoke-direct :self "lambda$onCreate$0" "(IILandroid/view/View;)V") this i which))
                  (let* ((%array-3 (java-field "buttons" "[Landroid/widget/Button;")) (%index-4 i))
                    (dex-aput-object %array-3 %index-4 b))
                  (dex-invoke-virtual bar "Landroid/widget/LinearLayout;" "addView" "(Landroid/view/View;)V" b))))
            (dex-invoke-virtual root "Landroid/widget/LinearLayout;" "addView" "(Landroid/view/View;)V" bar)
            (dex-invoke-virtual this :self "setContentView" "(Landroid/view/View;)V" root))))))
  (:method "lambda$onCreate$0" "(IILandroid/view/View;)V" (i which v) (:private :synthetic)
    (when (dex-if-nez (dex-aget-object
                        (java-field "buttonListener" "[Landroid/content/DialogInterface$OnClickListener;") i))
      (dex-invoke-interface
        (dex-aget-object (java-field "buttonListener" "[Landroid/content/DialogInterface$OnClickListener;") i)
        "Landroid/content/DialogInterface$OnClickListener;" "onClick" "(Landroid/content/DialogInterface;I)V"
        this which))
    (dex-invoke-virtual this :self "dismiss" "()V")))
(java-class "Landroid/app/AlertDialog$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/AlertDialog.java"
    :outer "Landroid/app/AlertDialog;")
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "themeResId" "I" (:private :final))
  (:field "title" "Ljava/lang/CharSequence;" (:private))
  (:field "message" "Ljava/lang/CharSequence;" (:private))
  (:field "view" "Landroid/view/View;" (:private))
  (:field "viewLayoutResId" "I" (:private))
  (:field "buttonText" "[Ljava/lang/CharSequence;" (:private :final))
  (:field "buttonListener" "[Landroid/content/DialogInterface$OnClickListener;" (:private :final))
  (:field "cancelable" "Z" (:private))
  (:field "onCancel" "Landroid/content/DialogInterface$OnCancelListener;" (:private))
  (:field "onDismiss" "Landroid/content/DialogInterface$OnDismissListener;" (:private))
  (:field "onKey" "Landroid/content/DialogInterface$OnKeyListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;I)V" context 0))
  (:method "<init>" "(Landroid/content/Context;I)V" (context theme-res-id) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "buttonText" "[Ljava/lang/CharSequence;" (dex-new-array "[Ljava/lang/CharSequence;" 3))
    (java-set-field "buttonListener" "[Landroid/content/DialogInterface$OnClickListener;"
      (dex-new-array "[Landroid/content/DialogInterface$OnClickListener;" 3))
    (java-set-field "cancelable" "Z" 1)
    (java-set-field "context" "Landroid/content/Context;" context)
    (java-set-field "themeResId" "I" theme-res-id))
  (:method "getContext" "()Landroid/content/Context;" () (:public)
    (java-return (java-field "context" "Landroid/content/Context;")))
  (:method "setTitle" "(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;" (title) (:public)
    (java-set-field "title" "Ljava/lang/CharSequence;" title)
    (java-return this))
  (:method "setTitle" "(I)Landroid/app/AlertDialog$Builder;" (title-id) (:public)
    (java-return (dex-invoke-virtual this :self "setTitle"
                   "(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;"
                   (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                     "Landroid/content/Context;" "getText" "(I)Ljava/lang/CharSequence;" title-id))))
  (:method "setMessage" "(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;" (message) (:public)
    (java-set-field "message" "Ljava/lang/CharSequence;" message)
    (java-return this))
  (:method "setMessage" "(I)Landroid/app/AlertDialog$Builder;" (message-id) (:public)
    (java-return (dex-invoke-virtual this :self "setMessage"
                   "(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;"
                   (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                     "Landroid/content/Context;" "getText" "(I)Ljava/lang/CharSequence;" message-id))))
  (:method "setIcon" "(I)Landroid/app/AlertDialog$Builder;" (icon-id) (:public) (java-return this))
  (:method "setIcon" "(Landroid/graphics/drawable/Drawable;)Landroid/app/AlertDialog$Builder;" (icon)
      (:public)
    (java-return this))
  (:method "button"
      "(ILjava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
      (which text listener) (:private)
    (let* ((%array-1 (java-field "buttonText" "[Ljava/lang/CharSequence;"))
           (%index-2 (dex-invoke-static "Landroid/app/AlertDialog;" "slot" "(I)I" which)))
      (dex-aput-object %array-1 %index-2 text))
    (let* ((%array-3 (java-field "buttonListener" "[Landroid/content/DialogInterface$OnClickListener;"))
           (%index-4 (dex-invoke-static "Landroid/app/AlertDialog;" "slot" "(I)I" which)))
      (dex-aput-object %array-3 %index-4 listener))
    (java-return this))
  (:method "setPositiveButton"
      "(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
      (text listener) (:public)
    (java-return (dex-invoke-direct this :self "button"
                   "(ILjava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
                   (dex-sget "Landroid/content/DialogInterface;" "BUTTON_POSITIVE" "I") text listener)))
  (:method "setPositiveButton"
      "(ILandroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
      (text-id listener) (:public)
    (java-return (dex-invoke-virtual this :self "setPositiveButton"
                   "(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
                   (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                     "Landroid/content/Context;" "getText" "(I)Ljava/lang/CharSequence;" text-id) listener)))
  (:method "setNegativeButton"
      "(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
      (text listener) (:public)
    (java-return (dex-invoke-direct this :self "button"
                   "(ILjava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
                   (dex-sget "Landroid/content/DialogInterface;" "BUTTON_NEGATIVE" "I") text listener)))
  (:method "setNegativeButton"
      "(ILandroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
      (text-id listener) (:public)
    (java-return (dex-invoke-virtual this :self "setNegativeButton"
                   "(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
                   (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                     "Landroid/content/Context;" "getText" "(I)Ljava/lang/CharSequence;" text-id) listener)))
  (:method "setNeutralButton"
      "(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
      (text listener) (:public)
    (java-return (dex-invoke-direct this :self "button"
                   "(ILjava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
                   (dex-sget "Landroid/content/DialogInterface;" "BUTTON_NEUTRAL" "I") text listener)))
  (:method "setNeutralButton"
      "(ILandroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
      (text-id listener) (:public)
    (java-return (dex-invoke-virtual this :self "setNeutralButton"
                   "(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;"
                   (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                     "Landroid/content/Context;" "getText" "(I)Ljava/lang/CharSequence;" text-id) listener)))
  (:method "setCancelable" "(Z)Landroid/app/AlertDialog$Builder;" (cancelable) (:public)
    (java-set-field "cancelable" "Z" cancelable)
    (java-return this))
  (:method "setOnCancelListener"
      "(Landroid/content/DialogInterface$OnCancelListener;)Landroid/app/AlertDialog$Builder;"
      (on-cancel-listener) (:public)
    (java-set-field "onCancel" "Landroid/content/DialogInterface$OnCancelListener;" on-cancel-listener)
    (java-return this))
  (:method "setOnDismissListener"
      "(Landroid/content/DialogInterface$OnDismissListener;)Landroid/app/AlertDialog$Builder;"
      (on-dismiss-listener) (:public)
    (java-set-field "onDismiss" "Landroid/content/DialogInterface$OnDismissListener;" on-dismiss-listener)
    (java-return this))
  (:method "setOnKeyListener"
      "(Landroid/content/DialogInterface$OnKeyListener;)Landroid/app/AlertDialog$Builder;" (on-key-listener)
      (:public)
    (java-set-field "onKey" "Landroid/content/DialogInterface$OnKeyListener;" on-key-listener)
    (java-return this))
  (:method "setView" "(Landroid/view/View;)Landroid/app/AlertDialog$Builder;" (view) (:public)
    (java-set-field "view" "Landroid/view/View;" view)
    (java-set-field "viewLayoutResId" "I" 0)
    (java-return this))
  (:method "setView" "(I)Landroid/app/AlertDialog$Builder;" (layout-res-id) (:public)
    (java-set-field "view" "Landroid/view/View;" 0)
    (java-set-field "viewLayoutResId" "I" layout-res-id)
    (java-return this))
  (:method "create" "()Landroid/app/AlertDialog;" () (:public)
    (let ((d (java-new "Landroid/app/AlertDialog;" "(Landroid/content/Context;I)V"
               (java-field "context" "Landroid/content/Context;") (java-field "themeResId" "I"))))
      (when (dex-if-nez (java-field "title" "Ljava/lang/CharSequence;"))
        (dex-invoke-virtual d "Landroid/app/AlertDialog;" "setTitle" "(Ljava/lang/CharSequence;)V"
          (java-field "title" "Ljava/lang/CharSequence;")))
      (dex-invoke-virtual d "Landroid/app/AlertDialog;" "setMessage" "(Ljava/lang/CharSequence;)V"
        (java-field "message" "Ljava/lang/CharSequence;"))
      (dex-invoke-virtual d "Landroid/app/AlertDialog;" "setView" "(Landroid/view/View;)V"
        (if (dex-if-nez (java-field "viewLayoutResId" "I"))
          (dex-invoke-virtual
            (dex-invoke-static "Landroid/view/LayoutInflater;" "from"
              "(Landroid/content/Context;)Landroid/view/LayoutInflater;"
              (dex-invoke-virtual d "Landroid/app/AlertDialog;" "getContext" "()Landroid/content/Context;"))
            "Landroid/view/LayoutInflater;" "inflate" "(ILandroid/view/ViewGroup;)Landroid/view/View;"
            (java-field "viewLayoutResId" "I") 0)
          (java-field "view" "Landroid/view/View;")))
      (let* ((i 0))
        (java-loop ((dex-if-lt i 3) (setq i (dex-add-int i 1)))
          (when (dex-if-nez (dex-aget-object (java-field "buttonText" "[Ljava/lang/CharSequence;") i))
            (dex-invoke-virtual d "Landroid/app/AlertDialog;" "setButton"
              "(ILjava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)V"
              (dex-sub-int -1 i) (dex-aget-object (java-field "buttonText" "[Ljava/lang/CharSequence;") i)
              (dex-aget-object
                (java-field "buttonListener" "[Landroid/content/DialogInterface$OnClickListener;") i)))))
      (dex-invoke-virtual d "Landroid/app/AlertDialog;" "setCancelable" "(Z)V" (java-field "cancelable" "Z"))
      (when (dex-if-nez (java-field "cancelable" "Z"))
        (dex-invoke-virtual d "Landroid/app/AlertDialog;" "setCanceledOnTouchOutside" "(Z)V" 1))
      (dex-invoke-virtual d "Landroid/app/AlertDialog;" "setOnCancelListener"
        "(Landroid/content/DialogInterface$OnCancelListener;)V"
        (java-field "onCancel" "Landroid/content/DialogInterface$OnCancelListener;"))
      (dex-invoke-virtual d "Landroid/app/AlertDialog;" "setOnDismissListener"
        "(Landroid/content/DialogInterface$OnDismissListener;)V"
        (java-field "onDismiss" "Landroid/content/DialogInterface$OnDismissListener;"))
      (dex-invoke-virtual d "Landroid/app/AlertDialog;" "setOnKeyListener"
        "(Landroid/content/DialogInterface$OnKeyListener;)V"
        (java-field "onKey" "Landroid/content/DialogInterface$OnKeyListener;"))
      (java-return d)))
  (:method "show" "()Landroid/app/AlertDialog;" () (:public)
    (let ((d (dex-invoke-virtual this :self "create" "()Landroid/app/AlertDialog;")))
      (dex-invoke-virtual d "Landroid/app/AlertDialog;" "show" "()V")
      (java-return d))))
(java-class "Landroid/app/AppComponentFactory;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/AppComponentFactory.java")
  (:field "DEFAULT" "Landroid/app/AppComponentFactory;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "make" "(Ljava/lang/ClassLoader;Ljava/lang/String;)Ljava/lang/Object;" (cl class-name)
      (:private :static)
    (dex-try
      (java-return (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-static "Ljava/lang/Class;" "forName"
                         "(Ljava/lang/String;ZLjava/lang/ClassLoader;)Ljava/lang/Class;" class-name 0 cl)
                       "Ljava/lang/Class;" "getDeclaredConstructor"
                       "([Ljava/lang/Class;)Ljava/lang/reflect/Constructor;" (java-array "[Ljava/lang/Class;"))
                     "Ljava/lang/reflect/Constructor;" "newInstance" "([Ljava/lang/Object;)Ljava/lang/Object;"
                     (java-array "[Ljava/lang/Object;")))
      (:catch ("Ljava/lang/reflect/InvocationTargetException;") e
        (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/Throwable;)V"
                     (dex-invoke-virtual e "Ljava/lang/reflect/InvocationTargetException;" "getCause"
                       "()Ljava/lang/Throwable;"))))
      (:catch ("Ljava/lang/NoSuchMethodException;") e-2
        (dex-throw (java-new "Ljava/lang/InstantiationException;" "(Ljava/lang/String;)V"
                     (java-string ("Ljava/lang/String;" class-name) " has no constructor without arguments"))))))
  (:method "instantiateClassLoader"
      "(Ljava/lang/ClassLoader;Landroid/content/pm/ApplicationInfo;)Ljava/lang/ClassLoader;" (cl a-info)
      (:public)
    (java-return cl))
  (:method "instantiateApplication" "(Ljava/lang/ClassLoader;Ljava/lang/String;)Landroid/app/Application;"
      (cl class-name) (:public)
    (java-return (dex-check-cast "Landroid/app/Application;"
                   (dex-invoke-static :self "make"
                     "(Ljava/lang/ClassLoader;Ljava/lang/String;)Ljava/lang/Object;" cl class-name))))
  (:method "instantiateActivity"
      "(Ljava/lang/ClassLoader;Ljava/lang/String;Landroid/content/Intent;)Landroid/app/Activity;"
      (cl class-name intent) (:public)
    (java-return (dex-check-cast "Landroid/app/Activity;"
                   (dex-invoke-static :self "make"
                     "(Ljava/lang/ClassLoader;Ljava/lang/String;)Ljava/lang/Object;" cl class-name))))
  (:method "instantiateReceiver"
      "(Ljava/lang/ClassLoader;Ljava/lang/String;Landroid/content/Intent;)Landroid/content/BroadcastReceiver;"
      (cl class-name intent) (:public)
    (java-return (dex-check-cast "Landroid/content/BroadcastReceiver;"
                   (dex-invoke-static :self "make"
                     "(Ljava/lang/ClassLoader;Ljava/lang/String;)Ljava/lang/Object;" cl class-name))))
  (:method "instantiateService"
      "(Ljava/lang/ClassLoader;Ljava/lang/String;Landroid/content/Intent;)Landroid/app/Service;"
      (cl class-name intent) (:public)
    (java-return (dex-check-cast "Landroid/app/Service;"
                   (dex-invoke-static :self "make"
                     "(Ljava/lang/ClassLoader;Ljava/lang/String;)Ljava/lang/Object;" cl class-name))))
  (:method "instantiateProvider"
      "(Ljava/lang/ClassLoader;Ljava/lang/String;)Landroid/content/ContentProvider;" (cl class-name) (:public)
    (java-return (dex-check-cast "Landroid/content/ContentProvider;"
                   (dex-invoke-static :self "make"
                     "(Ljava/lang/ClassLoader;Ljava/lang/String;)Ljava/lang/Object;" cl class-name))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "DEFAULT" :self (java-new :self "()V"))))
(java-class "Landroid/app/AppOpsManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/AppOpsManager.java")
  (:field "MODE_ALLOWED" "I" (:public :static :final) 0)
  (:field "MODE_IGNORED" "I" (:public :static :final) 1)
  (:field "MODE_ERRORED" "I" (:public :static :final) 2)
  (:field "MODE_DEFAULT" "I" (:public :static :final) 3)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "noteOp" "(Ljava/lang/String;ILjava/lang/String;)I" (op uid package-name) (:public)
    (java-return (dex-sget :self "MODE_ALLOWED" "I")))
  (:method "permissionToOp" "(Ljava/lang/String;)Ljava/lang/String;" (permission) (:public :static)
    (java-return 0))
  (:method "noteOpNoThrow" "(Ljava/lang/String;ILjava/lang/String;)I" (op uid package-name) (:public)
    (java-return (dex-sget :self "MODE_ALLOWED" "I")))
  (:method "noteProxyOp" "(Ljava/lang/String;Ljava/lang/String;)I" (op proxied-package-name) (:public)
    (java-return (dex-sget :self "MODE_ALLOWED" "I")))
  (:method "noteOpNoThrow" "(Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)I"
      (op uid package-name attribution-tag message) (:public)
    (java-return (dex-sget :self "MODE_ALLOWED" "I")))
  (:method "noteProxyOpNoThrow" "(Ljava/lang/String;Ljava/lang/String;)I" (op proxied-package-name) (:public)
    (java-return (dex-sget :self "MODE_ALLOWED" "I")))
  (:method "noteProxyOpNoThrow" "(Ljava/lang/String;Ljava/lang/String;I)I"
      (op proxied-package-name proxied-uid) (:public)
    (java-return (dex-sget :self "MODE_ALLOWED" "I")))
  (:method "unsafeCheckOpNoThrow" "(Ljava/lang/String;ILjava/lang/String;)I" (op uid package-name) (:public)
    (java-return (dex-sget :self "MODE_ALLOWED" "I")))
  (:method "checkOpNoThrow" "(Ljava/lang/String;ILjava/lang/String;)I" (op uid package-name) (:public)
    (java-return (dex-sget :self "MODE_ALLOWED" "I")))
  (:method "checkPackage" "(ILjava/lang/String;)V" (uid package-name) (:public)))
(java-class "Landroid/app/Application;"
  (:super "Landroid/content/ContextWrapper;" :interfaces ("Landroid/content/ComponentCallbacks2;")
    :access (:public) :source "android/app/Application.java")
  (:field "activityCallbacks" "Ljava/util/ArrayList;" (:private :final))
  (:field "componentCallbacks" "Ljava/util/ArrayList;" (:private :final))
  (:field "assistListeners" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/content/ContextWrapper;" "<init>" "(Landroid/content/Context;)V" 0)
    (java-set-field "activityCallbacks" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "componentCallbacks" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "assistListeners" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "attachContext" "(Landroid/content/Context;)V" (base) (:public :final)
    (dex-invoke-virtual this :self "attachBaseContext" "(Landroid/content/Context;)V" base))
  (:method "onCreate" "()V" () (:public))
  (:method "onTerminate" "()V" () (:public))
  (:method "onConfigurationChanged" "(Landroid/content/res/Configuration;)V" (new-config) (:public)
    (java-for-each (c "[Landroid/content/ComponentCallbacks;"
                     (dex-invoke-direct this :self "componentCallbacks"
                       "()[Landroid/content/ComponentCallbacks;"))
      (dex-invoke-interface c "Landroid/content/ComponentCallbacks;" "onConfigurationChanged"
        "(Landroid/content/res/Configuration;)V" new-config)))
  (:method "onLowMemory" "()V" () (:public)
    (java-for-each (c "[Landroid/content/ComponentCallbacks;"
                     (dex-invoke-direct this :self "componentCallbacks"
                       "()[Landroid/content/ComponentCallbacks;"))
      (dex-invoke-interface c "Landroid/content/ComponentCallbacks;" "onLowMemory" "()V")))
  (:method "onTrimMemory" "(I)V" (level) (:public)
    :form
    (let ((c2 0))
      (block method
        (java-for-each (c "[Landroid/content/ComponentCallbacks;"
                         (dex-invoke-direct this :self "componentCallbacks"
                           "()[Landroid/content/ComponentCallbacks;"))
          (when (java-instance c2 "Landroid/content/ComponentCallbacks2;" c)
            (dex-invoke-interface c2 "Landroid/content/ComponentCallbacks2;" "onTrimMemory" "(I)V" level))))))
  (:method "componentCallbacks" "()[Landroid/content/ComponentCallbacks;" () (:private)
    (let ((%monitor-1 (java-field "componentCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-check-cast "[Landroid/content/ComponentCallbacks;"
                       (dex-invoke-virtual (java-field "componentCallbacks" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                         (dex-new-array "[Landroid/content/ComponentCallbacks;" 0))))
        (dex-monitor-exit %monitor-1))))
  (:method "registerComponentCallbacks" "(Landroid/content/ComponentCallbacks;)V" (callback) (:public)
    (let ((%monitor-1 (java-field "componentCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "componentCallbacks" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "add" "(Ljava/lang/Object;)Z" callback)
        (dex-monitor-exit %monitor-1))))
  (:method "unregisterComponentCallbacks" "(Landroid/content/ComponentCallbacks;)V" (callback) (:public)
    (let ((%monitor-1 (java-field "componentCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "componentCallbacks" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "remove" "(Ljava/lang/Object;)Z" callback)
        (dex-monitor-exit %monitor-1))))
  (:method "registerActivityLifecycleCallbacks" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
      (callback) (:public)
    (let ((%monitor-1 (java-field "activityCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "activityCallbacks" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "add" "(Ljava/lang/Object;)Z" callback)
        (dex-monitor-exit %monitor-1))))
  (:method "unregisterActivityLifecycleCallbacks" "(Landroid/app/Application$ActivityLifecycleCallbacks;)V"
      (callback) (:public)
    (let ((%monitor-1 (java-field "activityCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "activityCallbacks" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "remove" "(Ljava/lang/Object;)Z" callback)
        (dex-monitor-exit %monitor-1))))
  (:method "registerOnProvideAssistDataListener" "(Landroid/app/Application$OnProvideAssistDataListener;)V"
      (callback) (:public)
    (let ((%monitor-1 (java-field "assistListeners" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "assistListeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "add" "(Ljava/lang/Object;)Z" callback)
        (dex-monitor-exit %monitor-1))))
  (:method "unregisterOnProvideAssistDataListener" "(Landroid/app/Application$OnProvideAssistDataListener;)V"
      (callback) (:public)
    (let ((%monitor-1 (java-field "assistListeners" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "assistListeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "remove" "(Ljava/lang/Object;)Z" callback)
        (dex-monitor-exit %monitor-1))))
  (:method "getProcessName" "()Ljava/lang/String;" () (:public :static)
    (java-return (dex-invoke-static "Lsnx/android/Main;" "processName" "()Ljava/lang/String;")))
  (:method "activityCallbacks" "()[Landroid/app/Application$ActivityLifecycleCallbacks;" () ()
    (let ((%monitor-1 (java-field "activityCallbacks" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-check-cast "[Landroid/app/Application$ActivityLifecycleCallbacks;"
                       (dex-invoke-virtual (java-field "activityCallbacks" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                         (dex-new-array "[Landroid/app/Application$ActivityLifecycleCallbacks;" 0))))
        (dex-monitor-exit %monitor-1)))))
(java-class "Landroid/app/Application$ActivityLifecycleCallbacks;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/app/Application.java" :outer "Landroid/app/Application;")
  (:method "onActivityPreCreated" "(Landroid/app/Activity;Landroid/os/Bundle;)V"
      (activity saved-instance-state) (:public))
  (:method "onActivityCreated" "(Landroid/app/Activity;Landroid/os/Bundle;)V" (activity saved-instance-state)
      (:public :abstract))
  (:method "onActivityPostCreated" "(Landroid/app/Activity;Landroid/os/Bundle;)V"
      (activity saved-instance-state) (:public))
  (:method "onActivityPreStarted" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "onActivityStarted" "(Landroid/app/Activity;)V" (activity) (:public :abstract))
  (:method "onActivityPostStarted" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "onActivityPreResumed" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "onActivityResumed" "(Landroid/app/Activity;)V" (activity) (:public :abstract))
  (:method "onActivityPostResumed" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "onActivityPrePaused" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "onActivityPaused" "(Landroid/app/Activity;)V" (activity) (:public :abstract))
  (:method "onActivityPostPaused" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "onActivityPreStopped" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "onActivityStopped" "(Landroid/app/Activity;)V" (activity) (:public :abstract))
  (:method "onActivityPostStopped" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "onActivityPreSaveInstanceState" "(Landroid/app/Activity;Landroid/os/Bundle;)V"
      (activity out-state) (:public))
  (:method "onActivitySaveInstanceState" "(Landroid/app/Activity;Landroid/os/Bundle;)V" (activity out-state)
      (:public :abstract))
  (:method "onActivityPostSaveInstanceState" "(Landroid/app/Activity;Landroid/os/Bundle;)V"
      (activity out-state) (:public))
  (:method "onActivityPreDestroyed" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "onActivityDestroyed" "(Landroid/app/Activity;)V" (activity) (:public :abstract))
  (:method "onActivityPostDestroyed" "(Landroid/app/Activity;)V" (activity) (:public)))
(java-class "Landroid/app/Application$OnProvideAssistDataListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/app/Application.java" :outer "Landroid/app/Application;")
  (:method "onProvideAssistData" "(Landroid/app/Activity;Landroid/os/Bundle;)V" (activity data)
      (:public :abstract)))
(java-class "Landroid/app/ApplicationErrorReport;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/app/ApplicationErrorReport.java")
  (:field "TYPE_NONE" "I" (:public :static :final) 0)
  (:field "TYPE_CRASH" "I" (:public :static :final) 1)
  (:field "TYPE_ANR" "I" (:public :static :final) 2)
  (:field "TYPE_BATTERY" "I" (:public :static :final) 3)
  (:field "TYPE_RUNNING_SERVICE" "I" (:public :static :final) 5)
  (:field "type" "I" (:public))
  (:field "packageName" "Ljava/lang/String;" (:public))
  (:field "installerPackageName" "Ljava/lang/String;" (:public))
  (:field "processName" "Ljava/lang/String;" (:public))
  (:field "time" "J" (:public))
  (:field "systemApp" "Z" (:public))
  (:field "crashInfo" "Landroid/app/ApplicationErrorReport$CrashInfo;" (:public))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getErrorReportReceiver"
      "(Landroid/content/Context;Ljava/lang/String;I)Landroid/content/ComponentName;"
      (context package-name app-flags) (:public :static)
    (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "type" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "packageName" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "installerPackageName" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "processName" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeLong" "(J)V" (java-field "time" "J"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V"
      (if (dex-if-nez (java-field "systemApp" "Z")) 1 0)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/app/ApplicationErrorReport$1;" "()V"))))
(java-class "Landroid/app/ApplicationErrorReport$CrashInfo;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/ApplicationErrorReport.java"
    :outer "Landroid/app/ApplicationErrorReport;")
  (:field "exceptionClassName" "Ljava/lang/String;" (:public))
  (:field "exceptionMessage" "Ljava/lang/String;" (:public))
  (:field "throwFileName" "Ljava/lang/String;" (:public))
  (:field "throwClassName" "Ljava/lang/String;" (:public))
  (:field "throwMethodName" "Ljava/lang/String;" (:public))
  (:field "stackTrace" "Ljava/lang/String;" (:public))
  (:field "throwLineNumber" "I" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/Throwable;)V" (tr) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (let ((sw (java-new "Ljava/io/StringWriter;" "()V")))
      (dex-invoke-virtual tr "Ljava/lang/Throwable;" "printStackTrace" "(Ljava/io/PrintWriter;)V"
        (java-new "Ljava/io/PrintWriter;" "(Ljava/io/Writer;)V" sw))
      (java-set-field "stackTrace" "Ljava/lang/String;"
        (dex-invoke-virtual sw "Ljava/io/StringWriter;" "toString" "()Ljava/lang/String;"))
      (let ((root tr))
        (java-loop ((dex-if-nez (dex-invoke-virtual root "Ljava/lang/Throwable;" "getCause"
                                  "()Ljava/lang/Throwable;")))
          (setq root (dex-invoke-virtual root "Ljava/lang/Throwable;" "getCause" "()Ljava/lang/Throwable;")))
        (java-set-field "exceptionClassName" "Ljava/lang/String;"
          (dex-invoke-virtual
            (dex-invoke-virtual root "Ljava/lang/Throwable;" "getClass" "()Ljava/lang/Class;")
            "Ljava/lang/Class;" "getName" "()Ljava/lang/String;"))
        (java-set-field "exceptionMessage" "Ljava/lang/String;"
          (dex-invoke-virtual root "Ljava/lang/Throwable;" "getMessage" "()Ljava/lang/String;"))
        (let ((trace (dex-invoke-virtual root "Ljava/lang/Throwable;" "getStackTrace"
                       "()[Ljava/lang/StackTraceElement;")))
          (when (dex-if-gtz (dex-array-length trace))
            (progn
              (java-set-field "throwFileName" "Ljava/lang/String;"
                (dex-invoke-virtual (dex-aget-object trace 0) "Ljava/lang/StackTraceElement;" "getFileName"
                  "()Ljava/lang/String;"))
              (java-set-field "throwClassName" "Ljava/lang/String;"
                (dex-invoke-virtual (dex-aget-object trace 0) "Ljava/lang/StackTraceElement;" "getClassName"
                  "()Ljava/lang/String;"))
              (java-set-field "throwMethodName" "Ljava/lang/String;"
                (dex-invoke-virtual (dex-aget-object trace 0) "Ljava/lang/StackTraceElement;" "getMethodName"
                  "()Ljava/lang/String;"))
              (java-set-field "throwLineNumber" "I"
                (dex-invoke-virtual (dex-aget-object trace 0) "Ljava/lang/StackTraceElement;" "getLineNumber"
                  "()I")))))))))
(java-class "Landroid/app/ApplicationErrorReport$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/app/ApplicationErrorReport.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/app/ApplicationErrorReport;" (in) (:public)
    (let ((r (java-new "Landroid/app/ApplicationErrorReport;" "()V")))
      (dex-iput r "Landroid/app/ApplicationErrorReport;" "type" "I"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I"))
      (dex-iput-object r "Landroid/app/ApplicationErrorReport;" "packageName" "Ljava/lang/String;"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;"))
      (dex-iput-object r "Landroid/app/ApplicationErrorReport;" "installerPackageName" "Ljava/lang/String;"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;"))
      (dex-iput-object r "Landroid/app/ApplicationErrorReport;" "processName" "Ljava/lang/String;"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;"))
      (dex-iput-wide r "Landroid/app/ApplicationErrorReport;" "time" "J"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readLong" "()J"))
      (dex-iput-boolean r "Landroid/app/ApplicationErrorReport;" "systemApp" "Z"
        (b2i (dex-if-nez (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I"))))
      (java-return r)))
  (:method "newArray" "(I)[Landroid/app/ApplicationErrorReport;" (size) (:public)
    (java-return (dex-new-array "[Landroid/app/ApplicationErrorReport;" size))))
(java-class "Landroid/app/ApplicationExitInfo;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/app/ApplicationExitInfo.java")
  (:field "REASON_UNKNOWN" "I" (:public :static :final) 0)
  (:field "REASON_EXIT_SELF" "I" (:public :static :final) 1)
  (:field "REASON_SIGNALED" "I" (:public :static :final) 2)
  (:field "REASON_LOW_MEMORY" "I" (:public :static :final) 3)
  (:field "REASON_CRASH" "I" (:public :static :final) 4)
  (:field "REASON_CRASH_NATIVE" "I" (:public :static :final) 5)
  (:field "REASON_ANR" "I" (:public :static :final) 6)
  (:field "REASON_USER_REQUESTED" "I" (:public :static :final) 10)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getReason" "()I" () (:public) (java-return (dex-sget :self "REASON_UNKNOWN" "I")))
  (:method "getTimestamp" "()J" () (:public) (java-return (dex-int-to-long 0)))
  (:method "getPid" "()I" () (:public) (java-return 0))
  (:method "getDescription" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getProcessName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getImportance" "()I" () (:public)
    (java-return (dex-sget "Landroid/app/ActivityManager$RunningAppProcessInfo;" "IMPORTANCE_GONE" "I")))
  (:method "getPss" "()J" () (:public) (java-return (dex-int-to-long 0)))
  (:method "getRss" "()J" () (:public) (java-return (dex-int-to-long 0)))
  (:method "getTraceInputStream" "()Ljava/io/InputStream;" () (:public) (java-return 0)))
(java-class "Landroid/app/Dialog;"
  (:super "Ljava/lang/Object;"
    :interfaces
    ("Landroid/content/DialogInterface;" "Landroid/view/Window$Callback;" "Landroid/view/KeyEvent$Callback;")
    :access (:public) :source "android/app/Dialog.java")
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "window" "Landroid/view/Window;" (:private :final))
  (:field "windowManager" "Landroid/view/WindowManager;" (:private :final))
  (:field "created" "Z" (:private))
  (:field "showing" "Z" (:private))
  (:field "cancelable" "Z" (:private))
  (:field "canceledOnTouchOutside" "Z" (:private))
  (:field "DISMISS" "I" (:private :static :final) 67)
  (:field "CANCEL" "I" (:private :static :final) 68)
  (:field "SHOW" "I" (:private :static :final) 69)
  (:field "listeners" "Landroid/os/Handler;" (:private :final))
  (:field "cancelMessage" "Landroid/os/Message;" (:private))
  (:field "showMessage" "Landroid/os/Message;" (:private))
  (:field "onKey" "Landroid/content/DialogInterface$OnKeyListener;" (:private))
  (:field "owner" "Landroid/app/Activity;" (:private))
  (:field "dismissMessage" "Landroid/os/Message;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;I)V" context 0))
  (:method "<init>" "(Landroid/content/Context;I)V" (context theme-res-id) (:public :constructor)
    :form
    (let ((activity 0) (w 0))
      (block method
        (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
        (java-set-field "cancelable" "Z" 1)
        (java-set-field "canceledOnTouchOutside" "Z" 1)
        (java-set-field "listeners" "Landroid/os/Handler;"
          (java-new "Landroid/app/Dialog$1;" "(Landroid/app/Dialog;Landroid/os/Looper;)V" this
            (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))
        (java-set-field "context" "Landroid/content/Context;"
          (if (dex-if-nez theme-res-id)
            (java-new "Landroid/view/ContextThemeWrapper;" "(Landroid/content/Context;I)V" context
              theme-res-id)
            context))
        (java-set-field "windowManager" "Landroid/view/WindowManager;"
          (dex-check-cast "Landroid/view/WindowManager;"
            (dex-invoke-virtual context "Landroid/content/Context;" "getSystemService"
              "(Ljava/lang/String;)Ljava/lang/Object;"
              (dex-sget-object "Landroid/content/Context;" "WINDOW_SERVICE" "Ljava/lang/String;"))))
        (java-set-field "window" "Landroid/view/Window;"
          (java-new "Landroid/view/Window;" "(Landroid/content/Context;)V"
            (java-field "context" "Landroid/content/Context;")))
        (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
          "setCallback" "(Landroid/view/Window$Callback;)V" this)
        (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
          "setWindowManager" "(Landroid/view/WindowManager;Landroid/os/IBinder;Ljava/lang/String;)V"
          (java-field "windowManager" "Landroid/view/WindowManager;") 0 0)
        (let ((a (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                   "getAttributes" "()Landroid/view/WindowManager$LayoutParams;")))
          (dex-iput a "Landroid/view/ViewGroup$LayoutParams;" "width" "I"
            (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "WRAP_CONTENT" "I"))
          (dex-iput a "Landroid/view/ViewGroup$LayoutParams;" "height" "I"
            (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "WRAP_CONTENT" "I"))
          (dex-iput a "Landroid/view/WindowManager$LayoutParams;" "type" "I"
            (dex-sget "Landroid/view/WindowManager$LayoutParams;" "TYPE_APPLICATION_ATTACHED_DIALOG" "I"))
          (let* ((c context))
            (java-loop ((and (dex-if-eqz (java-field "owner" "Landroid/app/Activity;")) (dex-if-nez c))
                        (setq c (if (java-instance w "Landroid/content/ContextWrapper;" c)
                                  (dex-invoke-virtual w "Landroid/content/ContextWrapper;" "getBaseContext"
                                    "()Landroid/content/Context;")
                                  0)))
              (when (java-instance activity "Landroid/app/Activity;" c)
                (java-set-field "owner" "Landroid/app/Activity;" activity))))
          (when (and
                  (dex-if-nez (java-field "owner" "Landroid/app/Activity;"))
                  (dex-if-nez (dex-invoke-virtual (java-field "owner" "Landroid/app/Activity;")
                                "Landroid/app/Activity;" "getWindow" "()Landroid/view/Window;")))
            (dex-iput-object a "Landroid/view/WindowManager$LayoutParams;" "token" "Landroid/os/IBinder;"
              (dex-iget-object
                (dex-invoke-virtual
                  (dex-invoke-virtual (java-field "owner" "Landroid/app/Activity;") "Landroid/app/Activity;"
                    "getWindow" "()Landroid/view/Window;") "Landroid/view/Window;" "getAttributes"
                  "()Landroid/view/WindowManager$LayoutParams;") "Landroid/view/WindowManager$LayoutParams;"
                "token" "Landroid/os/IBinder;")))
          (dex-invoke-virtual
            (dex-check-cast "Landroid/window/OnBackInvokedDispatcher$Default;"
              (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                "getOnBackInvokedDispatcher" "()Landroid/window/OnBackInvokedDispatcher;"))
            "Landroid/window/OnBackInvokedDispatcher$Default;" "setFallback" "(Ljava/lang/Runnable;)V"
            (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
              (:invoke-virtual :self "onBackPressed" "()V") this))))))
  (:method "<init>" "(Landroid/content/Context;ZLandroid/content/DialogInterface$OnCancelListener;)V"
      (context cancelable cancel-listener) (:protected :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "cancelable" "Z" cancelable)
    (dex-invoke-virtual this :self "setOnCancelListener"
      "(Landroid/content/DialogInterface$OnCancelListener;)V" cancel-listener))
  (:method "getContext" "()Landroid/content/Context;" () (:public :final)
    (java-return (java-field "context" "Landroid/content/Context;")))
  (:method "getOwnerActivity" "()Landroid/app/Activity;" () (:public :final)
    (java-return (java-field "owner" "Landroid/app/Activity;")))
  (:method "setOwnerActivity" "(Landroid/app/Activity;)V" (activity) (:public :final)
    (java-set-field "owner" "Landroid/app/Activity;" activity))
  (:method "getWindow" "()Landroid/view/Window;" () (:public)
    (java-return (java-field "window" "Landroid/view/Window;")))
  (:method "getLayoutInflater" "()Landroid/view/LayoutInflater;" () (:public)
    (java-return (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                   "getLayoutInflater" "()Landroid/view/LayoutInflater;")))
  (:method "getOnBackInvokedDispatcher" "()Landroid/window/OnBackInvokedDispatcher;" () (:public)
    (java-return (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                   "getOnBackInvokedDispatcher" "()Landroid/window/OnBackInvokedDispatcher;")))
  (:method "isShowing" "()Z" () (:public) (java-return (java-field "showing" "Z")))
  (:method "getCurrentFocus" "()Landroid/view/View;" () (:public)
    (java-return (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                   "getCurrentFocus" "()Landroid/view/View;")))
  (:method "findViewById" "(I)Landroid/view/View;" (id) (:public)
    (java-return (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                   "findViewById" "(I)Landroid/view/View;" id)))
  (:method "requireViewById" "(I)Landroid/view/View;" (id) (:public :final)
    (java-return (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                   "requireViewById" "(I)Landroid/view/View;" id)))
  (:method "setContentView" "(I)V" (layout-res-id) (:public)
    (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "setContentView"
      "(I)V" layout-res-id))
  (:method "setContentView" "(Landroid/view/View;)V" (view) (:public)
    (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "setContentView"
      "(Landroid/view/View;)V" view))
  (:method "setContentView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" (view params)
      (:public)
    (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "setContentView"
      "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" view params))
  (:method "addContentView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" (view params)
      (:public)
    (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "addContentView"
      "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" view params))
  (:method "setTitle" "(Ljava/lang/CharSequence;)V" (title) (:public)
    (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "setTitle"
      "(Ljava/lang/CharSequence;)V" title))
  (:method "setTitle" "(I)V" (title-id) (:public)
    (dex-invoke-virtual this :self "setTitle" "(Ljava/lang/CharSequence;)V"
      (dex-invoke-virtual (java-field "context" "Landroid/content/Context;") "Landroid/content/Context;"
        "getText" "(I)Ljava/lang/CharSequence;" title-id)))
  (:method "setCancelable" "(Z)V" (flag) (:public) (java-set-field "cancelable" "Z" flag))
  (:method "setCanceledOnTouchOutside" "(Z)V" (cancel) (:public)
    (java-set-field "canceledOnTouchOutside" "Z" cancel))
  (:method "setOnCancelListener" "(Landroid/content/DialogInterface$OnCancelListener;)V" (listener) (:public)
    (java-set-field "cancelMessage" "Landroid/os/Message;"
      (if (dex-if-nez listener)
        (dex-invoke-virtual (java-field "listeners" "Landroid/os/Handler;") "Landroid/os/Handler;"
          "obtainMessage" "(ILjava/lang/Object;)Landroid/os/Message;" (dex-sget :self "CANCEL" "I") listener)
        0)))
  (:method "setOnDismissListener" "(Landroid/content/DialogInterface$OnDismissListener;)V" (listener)
      (:public)
    (java-set-field "dismissMessage" "Landroid/os/Message;"
      (if (dex-if-nez listener)
        (dex-invoke-virtual (java-field "listeners" "Landroid/os/Handler;") "Landroid/os/Handler;"
          "obtainMessage" "(ILjava/lang/Object;)Landroid/os/Message;" (dex-sget :self "DISMISS" "I") listener)
        0)))
  (:method "setOnShowListener" "(Landroid/content/DialogInterface$OnShowListener;)V" (listener) (:public)
    (java-set-field "showMessage" "Landroid/os/Message;"
      (if (dex-if-nez listener)
        (dex-invoke-virtual (java-field "listeners" "Landroid/os/Handler;") "Landroid/os/Handler;"
          "obtainMessage" "(ILjava/lang/Object;)Landroid/os/Message;" (dex-sget :self "SHOW" "I") listener)
        0)))
  (:method "setCancelMessage" "(Landroid/os/Message;)V" (msg) (:public)
    (java-set-field "cancelMessage" "Landroid/os/Message;" msg))
  (:method "setOnKeyListener" "(Landroid/content/DialogInterface$OnKeyListener;)V" (listener) (:public)
    (java-set-field "onKey" "Landroid/content/DialogInterface$OnKeyListener;" listener))
  (:method "setDismissMessage" "(Landroid/os/Message;)V" (msg) (:public)
    (java-set-field "dismissMessage" "Landroid/os/Message;" msg))
  (:method "requestWindowFeature" "(I)Z" (feature-id) (:public :final)
    (java-return (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                   "requestFeature" "(I)Z" feature-id)))
  (:method "create" "()V" () (:public)
    (when (not (dex-if-nez (java-field "created" "Z")))
      (progn
        (java-set-field "created" "Z" 1)
        (dex-invoke-virtual this :self "onCreate" "(Landroid/os/Bundle;)V" 0))))
  (:method "onCreate" "(Landroid/os/Bundle;)V" (saved-instance-state) (:protected))
  (:method "onStart" "()V" () (:protected))
  (:method "onStop" "()V" () (:protected))
  (:method "onSaveInstanceState" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-new "Landroid/os/Bundle;" "()V")))
  (:method "onRestoreInstanceState" "(Landroid/os/Bundle;)V" (saved-instance-state) (:public))
  (:method "show" "()V" () (:public)
    (when (dex-if-nez (java-field "showing" "Z"))
      (progn
        (dex-invoke-virtual
          (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
            "getDecorView" "()Landroid/view/View;") "Landroid/view/View;" "setVisibility" "(I)V"
          (dex-sget "Landroid/view/View;" "VISIBLE" "I"))
        (java-return)))
    (dex-invoke-virtual this :self "create" "()V")
    (dex-invoke-virtual this :self "onStart" "()V")
    (dex-invoke-interface (java-field "windowManager" "Landroid/view/WindowManager;")
      "Landroid/view/WindowManager;" "addView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
      (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "getDecorView"
        "()Landroid/view/View;")
      (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
        "getAttributes" "()Landroid/view/WindowManager$LayoutParams;"))
    (java-set-field "showing" "Z" 1)
    (when (dex-if-nez (java-field "showMessage" "Landroid/os/Message;"))
      (dex-invoke-virtual
        (dex-invoke-static "Landroid/os/Message;" "obtain" "(Landroid/os/Message;)Landroid/os/Message;"
          (java-field "showMessage" "Landroid/os/Message;")) "Landroid/os/Message;" "sendToTarget" "()V")))
  (:method "hide" "()V" () (:public)
    (dex-invoke-virtual
      (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "getDecorView"
        "()Landroid/view/View;") "Landroid/view/View;" "setVisibility" "(I)V"
      (dex-sget "Landroid/view/View;" "GONE" "I")))
  (:method "dismiss" "()V" () (:public)
    (when (not (dex-if-nez (java-field "showing" "Z"))) (java-return))
    (dex-invoke-interface (java-field "windowManager" "Landroid/view/WindowManager;")
      "Landroid/view/WindowManager;" "removeViewImmediate" "(Landroid/view/View;)V"
      (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;" "getDecorView"
        "()Landroid/view/View;"))
    (java-set-field "showing" "Z" 0)
    (dex-invoke-virtual this :self "onStop" "()V")
    (when (dex-if-nez (java-field "dismissMessage" "Landroid/os/Message;"))
      (dex-invoke-virtual
        (dex-invoke-static "Landroid/os/Message;" "obtain" "(Landroid/os/Message;)Landroid/os/Message;"
          (java-field "dismissMessage" "Landroid/os/Message;")) "Landroid/os/Message;" "sendToTarget" "()V")))
  (:method "cancel" "()V" () (:public)
    (when (dex-if-nez (java-field "cancelMessage" "Landroid/os/Message;"))
      (dex-invoke-virtual
        (dex-invoke-static "Landroid/os/Message;" "obtain" "(Landroid/os/Message;)Landroid/os/Message;"
          (java-field "cancelMessage" "Landroid/os/Message;")) "Landroid/os/Message;" "sendToTarget" "()V"))
    (dex-invoke-virtual this :self "dismiss" "()V"))
  (:method "onBackPressed" "()V" () (:public)
    (when (dex-if-nez (java-field "cancelable" "Z")) (dex-invoke-virtual this :self "cancel" "()V")))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (event) (:public)
    (when (and
            (and
              (dex-if-nez (java-field "cancelable" "Z"))
              (dex-if-nez (java-field "canceledOnTouchOutside" "Z")))
            (dex-if-eq (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getAction" "()I")
              (dex-sget "Landroid/view/MotionEvent;" "ACTION_UP" "I")))
      (let ((d (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                 "getDecorView" "()Landroid/view/View;")))
        (when (or
                (or
                  (or
                    (dex-if-ltz (dex-cmpg-float
                                  (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getX" "()F")
                                  (dex-int-to-float 0)))
                    (dex-if-ltz (dex-cmpg-float
                                  (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getY" "()F")
                                  (dex-int-to-float 0))))
                  (dex-if-gez (dex-cmpl-float
                                (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getX" "()F")
                                (dex-int-to-float (dex-invoke-virtual d "Landroid/view/View;" "getWidth" "()I")))))
                (dex-if-gez (dex-cmpl-float
                              (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getY" "()F")
                              (dex-int-to-float (dex-invoke-virtual d "Landroid/view/View;" "getHeight" "()I")))))
          (progn (dex-invoke-virtual this :self "cancel" "()V") (java-return 1)))))
    (java-return 0))
  (:method "dispatchTouchEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (java-return (b2i (or
                        (dex-if-nez (dex-invoke-virtual (java-field "window" "Landroid/view/Window;")
                                      "Landroid/view/Window;" "superDispatchTouchEvent"
                                      "(Landroid/view/MotionEvent;)Z" ev))
                        (dex-if-nez (dex-invoke-virtual this :self "onTouchEvent"
                                      "(Landroid/view/MotionEvent;)Z" ev))))))
  (:method "dispatchKeyEvent" "(Landroid/view/KeyEvent;)Z" (event) (:public)
    (when (and
            (dex-if-nez (java-field "onKey" "Landroid/content/DialogInterface$OnKeyListener;"))
            (dex-if-nez (dex-invoke-interface
                          (java-field "onKey" "Landroid/content/DialogInterface$OnKeyListener;")
                          "Landroid/content/DialogInterface$OnKeyListener;" "onKey"
                          "(Landroid/content/DialogInterface;ILandroid/view/KeyEvent;)Z" this
                          (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getKeyCode" "()I") event)))
      (java-return 1))
    (when (dex-if-nez (dex-invoke-virtual (java-field "window" "Landroid/view/Window;")
                        "Landroid/view/Window;" "superDispatchKeyEvent" "(Landroid/view/KeyEvent;)Z" event))
      (java-return 1))
    (java-return (dex-invoke-virtual event "Landroid/view/KeyEvent;" "dispatch"
                   "(Landroid/view/KeyEvent$Callback;Landroid/view/KeyEvent$DispatcherState;Ljava/lang/Object;)Z"
                   this
                   (dex-invoke-virtual
                     (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                       "getDecorView" "()Landroid/view/View;") "Landroid/view/View;" "getKeyDispatcherState"
                     "()Landroid/view/KeyEvent$DispatcherState;") this)))
  (:method "dispatchKeyShortcutEvent" "(Landroid/view/KeyEvent;)Z" (event) (:public)
    (java-return (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                   "superDispatchKeyShortcutEvent" "(Landroid/view/KeyEvent;)Z" event)))
  (:method "dispatchTrackballEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public) (java-return 0))
  (:method "dispatchGenericMotionEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (java-return (dex-invoke-virtual (java-field "window" "Landroid/view/Window;") "Landroid/view/Window;"
                   "superDispatchGenericMotionEvent" "(Landroid/view/MotionEvent;)Z" ev)))
  (:method "dispatchPopulateAccessibilityEvent" "(Landroid/view/accessibility/AccessibilityEvent;)Z" (event)
      (:public)
    (java-return 0))
  (:method "onKeyDown" "(ILandroid/view/KeyEvent;)Z" (key-code event) (:public)
    (when (or
            (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_BACK" "I"))
            (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_ESCAPE" "I")))
      (progn (dex-invoke-virtual event "Landroid/view/KeyEvent;" "startTracking" "()V") (java-return 1)))
    (java-return 0))
  (:method "onKeyLongPress" "(ILandroid/view/KeyEvent;)Z" (key-code event) (:public) (java-return 0))
  (:method "onKeyUp" "(ILandroid/view/KeyEvent;)Z" (key-code event) (:public)
    (when (and
            (or
              (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_BACK" "I"))
              (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_ESCAPE" "I")))
            (not (dex-if-nez (dex-invoke-virtual event "Landroid/view/KeyEvent;" "isCanceled" "()Z"))))
      (progn
        (dex-invoke-virtual
          (dex-check-cast "Landroid/window/OnBackInvokedDispatcher$Default;"
            (dex-invoke-virtual this :self "getOnBackInvokedDispatcher"
              "()Landroid/window/OnBackInvokedDispatcher;"))
          "Landroid/window/OnBackInvokedDispatcher$Default;" "invoke" "()Z")
        (java-return 1)))
    (java-return 0))
  (:method "onKeyMultiple" "(IILandroid/view/KeyEvent;)Z" (key-code repeat-count event) (:public)
    (java-return 0))
  (:method "onCreatePanelView" "(I)Landroid/view/View;" (feature-id) (:public) (java-return 0))
  (:method "onCreatePanelMenu" "(ILandroid/view/Menu;)Z" (feature-id menu) (:public) (java-return 0))
  (:method "onPreparePanel" "(ILandroid/view/View;Landroid/view/Menu;)Z" (feature-id view menu) (:public)
    (java-return 0))
  (:method "onMenuOpened" "(ILandroid/view/Menu;)Z" (feature-id menu) (:public) (java-return 0))
  (:method "onMenuItemSelected" "(ILandroid/view/MenuItem;)Z" (feature-id item) (:public) (java-return 0))
  (:method "onWindowAttributesChanged" "(Landroid/view/WindowManager$LayoutParams;)V" (params) (:public))
  (:method "onContentChanged" "()V" () (:public))
  (:method "onWindowFocusChanged" "(Z)V" (has-focus) (:public))
  (:method "onAttachedToWindow" "()V" () (:public))
  (:method "onDetachedFromWindow" "()V" () (:public))
  (:method "onPanelClosed" "(ILandroid/view/Menu;)V" (feature-id menu) (:public))
  (:method "onSearchRequested" "()Z" () (:public) (java-return 0))
  (:method "onSearchRequested" "(Landroid/view/SearchEvent;)Z" (search-event) (:public) (java-return 0))
  (:method "onWindowStartingActionMode" "(Landroid/view/ActionMode$Callback;)Landroid/view/ActionMode;"
      (callback) (:public)
    (java-return 0))
  (:method "onWindowStartingActionMode" "(Landroid/view/ActionMode$Callback;I)Landroid/view/ActionMode;"
      (callback type) (:public)
    (java-return 0))
  (:method "onActionModeStarted" "(Landroid/view/ActionMode;)V" (mode) (:public))
  (:method "onActionModeFinished" "(Landroid/view/ActionMode;)V" (mode) (:public)))
(java-class "Landroid/app/Dialog$1;"
  (:super "Landroid/os/Handler;" :source "android/app/Dialog.java")
  (:field "this$0" "Landroid/app/Dialog;" (:final :synthetic))
  (:method "<init>" "(Landroid/app/Dialog;Landroid/os/Looper;)V" (%outer looper) (:constructor)
    (java-set-field "this$0" "Landroid/app/Dialog;" %outer)
    (dex-invoke-direct this "Landroid/os/Handler;" "<init>" "(Landroid/os/Looper;)V" looper))
  (:method "handleMessage" "(Landroid/os/Message;)V" (msg) (:public)
    (block break-1
      (let ((%switch-2 (dex-iget msg "Landroid/os/Message;" "what" "I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((67) case-3) ((68) case-4) ((69) case-5) (:default case-6))
          case-3
          (dex-invoke-interface
            (dex-check-cast "Landroid/content/DialogInterface$OnDismissListener;"
              (dex-iget-object msg "Landroid/os/Message;" "obj" "Ljava/lang/Object;"))
            "Landroid/content/DialogInterface$OnDismissListener;" "onDismiss"
            "(Landroid/content/DialogInterface;)V" (java-field "this$0" "Landroid/app/Dialog;"))
          (return-from break-1)
          case-4
          (dex-invoke-interface
            (dex-check-cast "Landroid/content/DialogInterface$OnCancelListener;"
              (dex-iget-object msg "Landroid/os/Message;" "obj" "Ljava/lang/Object;"))
            "Landroid/content/DialogInterface$OnCancelListener;" "onCancel"
            "(Landroid/content/DialogInterface;)V" (java-field "this$0" "Landroid/app/Dialog;"))
          (return-from break-1)
          case-5
          (dex-invoke-interface
            (dex-check-cast "Landroid/content/DialogInterface$OnShowListener;"
              (dex-iget-object msg "Landroid/os/Message;" "obj" "Ljava/lang/Object;"))
            "Landroid/content/DialogInterface$OnShowListener;" "onShow" "(Landroid/content/DialogInterface;)V"
            (java-field "this$0" "Landroid/app/Dialog;"))
          (return-from break-1)
          case-6
          (return-from break-1))))))
(java-class "Landroid/app/DialogFragment;"
  (:super "Landroid/app/Fragment;"
    :interfaces
    ("Landroid/content/DialogInterface$OnCancelListener;"
      "Landroid/content/DialogInterface$OnDismissListener;") :access (:public)
    :source "android/app/DialogFragment.java")
  (:field "STYLE_NORMAL" "I" (:public :static :final) 0)
  (:field "STYLE_NO_TITLE" "I" (:public :static :final) 1)
  (:field "STYLE_NO_FRAME" "I" (:public :static :final) 2)
  (:field "STYLE_NO_INPUT" "I" (:public :static :final) 3)
  (:field "theme" "I" (:private))
  (:field "cancelable" "Z" (:private))
  (:field "showsDialog" "Z" (:private))
  (:field "dismissed" "Z" (:private))
  (:field "destroyed" "Z" (:private))
  (:field "dialog" "Landroid/app/Dialog;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Fragment;" "<init>" "()V")
    (java-set-field "cancelable" "Z" 1)
    (java-set-field "showsDialog" "Z" 1)
    (java-set-field "dismissed" "Z" 1))
  (:method "setStyle" "(II)V" (style theme) (:public) (java-set-field "theme" "I" theme))
  (:method "getTheme" "()I" () (:public) (java-return (java-field "theme" "I")))
  (:method "setCancelable" "(Z)V" (cancelable) (:public)
    (java-set-field "cancelable" "Z" cancelable)
    (when (dex-if-nez (java-field "dialog" "Landroid/app/Dialog;"))
      (dex-invoke-virtual (java-field "dialog" "Landroid/app/Dialog;") "Landroid/app/Dialog;" "setCancelable"
        "(Z)V" cancelable)))
  (:method "isCancelable" "()Z" () (:public) (java-return (java-field "cancelable" "Z")))
  (:method "setShowsDialog" "(Z)V" (shows-dialog) (:public) (java-set-field "showsDialog" "Z" shows-dialog))
  (:method "getShowsDialog" "()Z" () (:public) (java-return (java-field "showsDialog" "Z")))
  (:method "getDialog" "()Landroid/app/Dialog;" () (:public)
    (java-return (java-field "dialog" "Landroid/app/Dialog;")))
  (:method "onCreateDialog" "(Landroid/os/Bundle;)Landroid/app/Dialog;" (saved-instance-state) (:public)
    (java-return (java-new "Landroid/app/Dialog;" "(Landroid/content/Context;I)V"
                   (dex-invoke-virtual this :self "getActivity" "()Landroid/app/Activity;")
                   (dex-invoke-virtual this :self "getTheme" "()I"))))
  (:method "show" "(Landroid/app/FragmentManager;Ljava/lang/String;)V" (manager tag) (:public)
    (java-set-field "dismissed" "Z" 0)
    (dex-invoke-virtual
      (dex-invoke-virtual
        (dex-invoke-virtual manager "Landroid/app/FragmentManager;" "beginTransaction"
          "()Landroid/app/FragmentTransaction;") "Landroid/app/FragmentTransaction;" "add"
        "(Landroid/app/Fragment;Ljava/lang/String;)Landroid/app/FragmentTransaction;" this tag)
      "Landroid/app/FragmentTransaction;" "commit" "()I"))
  (:method "show" "(Landroid/app/FragmentTransaction;Ljava/lang/String;)I" (transaction tag) (:public)
    (java-set-field "dismissed" "Z" 0)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual transaction "Landroid/app/FragmentTransaction;" "add"
                     "(Landroid/app/Fragment;Ljava/lang/String;)Landroid/app/FragmentTransaction;" this tag)
                   "Landroid/app/FragmentTransaction;" "commit" "()I")))
  (:method "dismiss" "()V" () (:public) (dex-invoke-direct this :self "dismissInternal" "()V"))
  (:method "dismissAllowingStateLoss" "()V" () (:public)
    (dex-invoke-direct this :self "dismissInternal" "()V"))
  (:method "dismissInternal" "()V" () (:private)
    (when (dex-if-nez (java-field "dismissed" "Z")) (java-return))
    (java-set-field "dismissed" "Z" 1)
    (when (dex-if-nez (java-field "dialog" "Landroid/app/Dialog;"))
      (dex-invoke-virtual (java-field "dialog" "Landroid/app/Dialog;") "Landroid/app/Dialog;" "dismiss" "()V"))
    (let ((m (dex-invoke-virtual this :self "getFragmentManager" "()Landroid/app/FragmentManager;")))
      (when (dex-if-nez m)
        (dex-invoke-virtual m "Landroid/app/FragmentManager;" "remove" "(Landroid/app/Fragment;)V" this))))
  (:method "onActivityCreated" "(Landroid/os/Bundle;)V" (saved-instance-state) (:public)
    (dex-invoke-super this "Landroid/app/Fragment;" "onActivityCreated" "(Landroid/os/Bundle;)V"
      saved-instance-state)
    (when (not (dex-if-nez (java-field "showsDialog" "Z"))) (java-return))
    (java-set-field "destroyed" "Z" 0)
    (java-set-field "dialog" "Landroid/app/Dialog;"
      (dex-invoke-virtual this :self "onCreateDialog" "(Landroid/os/Bundle;)Landroid/app/Dialog;"
        saved-instance-state))
    (let ((view (dex-invoke-virtual this :self "getView" "()Landroid/view/View;")))
      (when (dex-if-nez view)
        (dex-invoke-virtual (java-field "dialog" "Landroid/app/Dialog;") "Landroid/app/Dialog;"
          "setContentView" "(Landroid/view/View;)V" view))
      (dex-invoke-virtual (java-field "dialog" "Landroid/app/Dialog;") "Landroid/app/Dialog;"
        "setOwnerActivity" "(Landroid/app/Activity;)V"
        (dex-invoke-virtual this :self "getActivity" "()Landroid/app/Activity;"))
      (dex-invoke-virtual (java-field "dialog" "Landroid/app/Dialog;") "Landroid/app/Dialog;" "setCancelable"
        "(Z)V" (java-field "cancelable" "Z"))
      (dex-invoke-virtual (java-field "dialog" "Landroid/app/Dialog;") "Landroid/app/Dialog;"
        "setOnCancelListener" "(Landroid/content/DialogInterface$OnCancelListener;)V" this)
      (dex-invoke-virtual (java-field "dialog" "Landroid/app/Dialog;") "Landroid/app/Dialog;"
        "setOnDismissListener" "(Landroid/content/DialogInterface$OnDismissListener;)V" this)))
  (:method "onStart" "()V" () (:public)
    (dex-invoke-super this "Landroid/app/Fragment;" "onStart" "()V")
    (when (dex-if-nez (java-field "dialog" "Landroid/app/Dialog;"))
      (dex-invoke-virtual (java-field "dialog" "Landroid/app/Dialog;") "Landroid/app/Dialog;" "show" "()V")))
  (:method "onStop" "()V" () (:public)
    (dex-invoke-super this "Landroid/app/Fragment;" "onStop" "()V")
    (when (dex-if-nez (java-field "dialog" "Landroid/app/Dialog;"))
      (dex-invoke-virtual (java-field "dialog" "Landroid/app/Dialog;") "Landroid/app/Dialog;" "hide" "()V")))
  (:method "onCreate" "(Landroid/os/Bundle;)V" (saved-instance-state) (:public)
    (dex-invoke-super this "Landroid/app/Fragment;" "onCreate" "(Landroid/os/Bundle;)V" saved-instance-state))
  (:method "onDestroy" "()V" () (:public)
    (when (dex-if-nez (java-field "dialog" "Landroid/app/Dialog;"))
      (progn
        (java-set-field "destroyed" "Z" 1)
        (dex-invoke-virtual (java-field "dialog" "Landroid/app/Dialog;") "Landroid/app/Dialog;" "dismiss"
          "()V")
        (java-set-field "dialog" "Landroid/app/Dialog;" 0)))
    (dex-invoke-super this "Landroid/app/Fragment;" "onDestroy" "()V"))
  (:method "onDetach" "()V" () (:public)
    (dex-invoke-super this "Landroid/app/Fragment;" "onDetach" "()V")
    (java-set-field "dismissed" "Z" 1))
  (:method "onCancel" "(Landroid/content/DialogInterface;)V" (dialog) (:public))
  (:method "onDismiss" "(Landroid/content/DialogInterface;)V" (dialog) (:public)
    (when (not (dex-if-nez (java-field "destroyed" "Z")))
      (dex-invoke-direct this :self "dismissInternal" "()V"))))
(java-class "Landroid/app/DownloadManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/DownloadManager.java")
  (:field "COLUMN_ID" "Ljava/lang/String;" (:public :static :final) (dex-const-string "_id"))
  (:field "COLUMN_TITLE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "title"))
  (:field "COLUMN_DESCRIPTION" "Ljava/lang/String;" (:public :static :final) (dex-const-string "description"))
  (:field "COLUMN_URI" "Ljava/lang/String;" (:public :static :final) (dex-const-string "uri"))
  (:field "COLUMN_MEDIA_TYPE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "media_type"))
  (:field "COLUMN_TOTAL_SIZE_BYTES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "total_size"))
  (:field "COLUMN_LOCAL_URI" "Ljava/lang/String;" (:public :static :final) (dex-const-string "local_uri"))
  (:field "COLUMN_STATUS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "status"))
  (:field "COLUMN_REASON" "Ljava/lang/String;" (:public :static :final) (dex-const-string "reason"))
  (:field "COLUMN_BYTES_DOWNLOADED_SO_FAR" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "bytes_so_far"))
  (:field "COLUMN_LAST_MODIFIED_TIMESTAMP" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "last_modified_timestamp"))
  (:field "COLUMN_MEDIAPROVIDER_URI" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "mediaprovider_uri"))
  (:field "COLUMN_LOCAL_FILENAME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "local_filename"))
  (:field "STATUS_PENDING" "I" (:public :static :final) 1)
  (:field "STATUS_RUNNING" "I" (:public :static :final) 2)
  (:field "STATUS_PAUSED" "I" (:public :static :final) 4)
  (:field "STATUS_SUCCESSFUL" "I" (:public :static :final) 8)
  (:field "STATUS_FAILED" "I" (:public :static :final) 16)
  (:field "ERROR_UNKNOWN" "I" (:public :static :final) 1000)
  (:field "ERROR_FILE_ERROR" "I" (:public :static :final) 1001)
  (:field "ERROR_UNHANDLED_HTTP_CODE" "I" (:public :static :final) 1002)
  (:field "ERROR_HTTP_DATA_ERROR" "I" (:public :static :final) 1004)
  (:field "ERROR_TOO_MANY_REDIRECTS" "I" (:public :static :final) 1005)
  (:field "ERROR_INSUFFICIENT_SPACE" "I" (:public :static :final) 1006)
  (:field "ERROR_DEVICE_NOT_FOUND" "I" (:public :static :final) 1007)
  (:field "ERROR_CANNOT_RESUME" "I" (:public :static :final) 1008)
  (:field "ERROR_FILE_ALREADY_EXISTS" "I" (:public :static :final) 1009)
  (:field "PAUSED_WAITING_TO_RETRY" "I" (:public :static :final) 1)
  (:field "PAUSED_WAITING_FOR_NETWORK" "I" (:public :static :final) 2)
  (:field "PAUSED_QUEUED_FOR_WIFI" "I" (:public :static :final) 3)
  (:field "PAUSED_UNKNOWN" "I" (:public :static :final) 4)
  (:field "ACTION_DOWNLOAD_COMPLETE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.DOWNLOAD_COMPLETE"))
  (:field "ACTION_NOTIFICATION_CLICKED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.DOWNLOAD_NOTIFICATION_CLICKED"))
  (:field "ACTION_VIEW_DOWNLOADS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.VIEW_DOWNLOADS"))
  (:field "EXTRA_DOWNLOAD_ID" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "extra_download_id"))
  (:field "EXTRA_NOTIFICATION_CLICK_DOWNLOAD_IDS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "extra_click_download_ids"))
  (:field "INTENT_EXTRAS_SORT_BY_SIZE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.DownloadManager.extra_sortBySize"))
  (:field "COLUMNS" "[Ljava/lang/String;" (:private :static :final))
  (:field "downloads" "Ljava/util/LinkedHashMap;" (:private :static :final))
  (:field "nextId" "J" (:private :static))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "enqueue" "(Landroid/app/DownloadManager$Request;)J" (request) (:public)
    (let ((id 0))
      (let ((%monitor-1 (dex-sget-object :self "downloads" "Ljava/util/LinkedHashMap;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (progn
            (setq id (let* ((%old-2 (dex-sget-wide :self "nextId" "J")) (%new-3 (dex-add-long %old-2 1)))
                       (dex-sput-wide :self "nextId" "J" %new-3)
                       %old-2))
            (dex-check-cast "[Ljava/lang/Object;"
              (dex-invoke-virtual (dex-sget-object :self "downloads" "Ljava/util/LinkedHashMap;")
                "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" id)
                (java-array "[Ljava/lang/Object;"
                  (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" id)
                  (if (dex-if-nez (dex-iget-object request "Landroid/app/DownloadManager$Request;" "title"
                                    "Ljava/lang/CharSequence;"))
                    (dex-invoke-interface
                      (dex-iget-object request "Landroid/app/DownloadManager$Request;" "title"
                        "Ljava/lang/CharSequence;") "Ljava/lang/CharSequence;" "toString"
                      "()Ljava/lang/String;")
                    0)
                  (if (dex-if-nez (dex-iget-object request "Landroid/app/DownloadManager$Request;"
                                    "description" "Ljava/lang/CharSequence;"))
                    (dex-invoke-interface
                      (dex-iget-object request "Landroid/app/DownloadManager$Request;" "description"
                        "Ljava/lang/CharSequence;") "Ljava/lang/CharSequence;" "toString"
                      "()Ljava/lang/String;")
                    0)
                  (dex-invoke-virtual
                    (dex-iget-object request "Landroid/app/DownloadManager$Request;" "uri" "Landroid/net/Uri;")
                    "Landroid/net/Uri;" "toString" "()Ljava/lang/String;")
                  (dex-iget-object request "Landroid/app/DownloadManager$Request;" "mimeType"
                    "Ljava/lang/String;")
                  (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" -1) 0
                  (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                    (dex-sget :self "STATUS_FAILED" "I"))
                  (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                    (dex-sget :self "ERROR_UNKNOWN" "I"))
                  (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" 0)
                  (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                    (dex-invoke-static "Ljava/lang/System;" "currentTimeMillis" "()J")) 0))))
          (dex-monitor-exit %monitor-1)))
      (let ((app (dex-invoke-static "Lsnx/android/app/App;" "application" "()Landroid/app/Application;")))
        (when (dex-if-nez app)
          (let ((done (dex-invoke-virtual
                        (dex-invoke-virtual
                          (java-new "Landroid/content/Intent;" "(Ljava/lang/String;)V"
                            (dex-sget-object :self "ACTION_DOWNLOAD_COMPLETE" "Ljava/lang/String;"))
                          "Landroid/content/Intent;" "setPackage"
                          "(Ljava/lang/String;)Landroid/content/Intent;"
                          (dex-invoke-virtual app "Landroid/content/Context;" "getPackageName"
                            "()Ljava/lang/String;")) "Landroid/content/Intent;" "putExtra"
                        "(Ljava/lang/String;J)Landroid/content/Intent;"
                        (dex-sget-object :self "EXTRA_DOWNLOAD_ID" "Ljava/lang/String;") id)))
            (dex-invoke-virtual
              (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))
              "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
              (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                (:invoke-static :self "lambda$enqueue$0"
                  "(Landroid/content/Context;Landroid/content/Intent;)V") app done))))
        (java-return id))))
  (:method "remove" "([J)I" (ids) (:public :varargs)
    (let ((n 0))
      (let ((%monitor-1 (dex-sget-object :self "downloads" "Ljava/util/LinkedHashMap;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (java-for-each (id "[J" ids)
            (when (dex-if-nez (dex-check-cast "[Ljava/lang/Object;"
                                (dex-invoke-virtual
                                  (dex-sget-object :self "downloads" "Ljava/util/LinkedHashMap;")
                                  "Ljava/util/LinkedHashMap;" "remove"
                                  "(Ljava/lang/Object;)Ljava/lang/Object;"
                                  (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" id))))
              (setq n (dex-add-int n 1))))
          (dex-monitor-exit %monitor-1)))
      (java-return n)))
  (:method "query" "(Landroid/app/DownloadManager$Query;)Landroid/database/Cursor;" (query) (:public)
    (let ((c (java-new "Landroid/database/MatrixCursor;" "([Ljava/lang/String;)V"
               (dex-sget-object :self "COLUMNS" "[Ljava/lang/String;"))))
      (let ((%monitor-1 (dex-sget-object :self "downloads" "Ljava/util/LinkedHashMap;")))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (java-for-each (row "Ljava/util/Collection;"
                           (dex-invoke-virtual (dex-sget-object :self "downloads" "Ljava/util/LinkedHashMap;")
                             "Ljava/util/LinkedHashMap;" "values" "()Ljava/util/Collection;")
                           :as "[Ljava/lang/Object;")
            (when (dex-if-nez (dex-invoke-virtual query "Landroid/app/DownloadManager$Query;" "matches"
                                "([Ljava/lang/Object;)Z" row))
              (dex-invoke-virtual c "Landroid/database/MatrixCursor;" "addRow" "([Ljava/lang/Object;)V" row)))
          (dex-monitor-exit %monitor-1)))
      (java-return c)))
  (:method "getUriForDownloadedFile" "(J)Landroid/net/Uri;" (id) (:public) (java-return 0))
  (:method "getMimeTypeForDownloadedFile" "(J)Ljava/lang/String;" (id) (:public) (java-return 0))
  (:method "openDownloadedFile" "(J)Landroid/os/ParcelFileDescriptor;" (id) (:public)
    (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                 (java-string "No file found for download " ("J" id)))))
  (:method "getMaxBytesOverMobile" "(Landroid/content/Context;)Ljava/lang/Long;" (context) (:public :static)
    (java-return 0))
  (:method "getRecommendedMaxBytesOverMobile" "(Landroid/content/Context;)Ljava/lang/Long;" (context)
      (:public :static)
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "COLUMNS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-sget-object :self "COLUMN_ID" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_TITLE" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_DESCRIPTION" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_URI" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_MEDIA_TYPE" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_TOTAL_SIZE_BYTES" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_LOCAL_URI" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_STATUS" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_REASON" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_BYTES_DOWNLOADED_SO_FAR" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_LAST_MODIFIED_TIMESTAMP" "Ljava/lang/String;")
        (dex-sget-object :self "COLUMN_MEDIAPROVIDER_URI" "Ljava/lang/String;")))
    (dex-sput-object :self "downloads" "Ljava/util/LinkedHashMap;"
      (java-new "Ljava/util/LinkedHashMap;" "()V"))
    (dex-sput-wide :self "nextId" "J" (dex-int-to-long 1)))
  (:method "lambda$enqueue$0" "(Landroid/content/Context;Landroid/content/Intent;)V" (app done)
      (:private :static :synthetic)
    (dex-invoke-virtual app "Landroid/content/Context;" "sendBroadcast" "(Landroid/content/Intent;)V" done)))
(java-class "Landroid/app/DownloadManager$Request;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/DownloadManager.java"
    :outer "Landroid/app/DownloadManager;")
  (:field "NETWORK_MOBILE" "I" (:public :static :final) 1)
  (:field "NETWORK_WIFI" "I" (:public :static :final) 2)
  (:field "VISIBILITY_VISIBLE" "I" (:public :static :final) 0)
  (:field "VISIBILITY_VISIBLE_NOTIFY_COMPLETED" "I" (:public :static :final) 1)
  (:field "VISIBILITY_HIDDEN" "I" (:public :static :final) 2)
  (:field "VISIBILITY_VISIBLE_NOTIFY_ONLY_COMPLETION" "I" (:public :static :final) 3)
  (:field "uri" "Landroid/net/Uri;" (:private :final))
  (:field "title" "Ljava/lang/CharSequence;" (:private))
  (:field "description" "Ljava/lang/CharSequence;" (:private))
  (:field "mimeType" "Ljava/lang/String;" (:private))
  (:method "<init>" "(Landroid/net/Uri;)V" (uri) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-eqz uri) (dex-throw (java-new "Ljava/lang/NullPointerException;" "()V")))
    (let ((scheme (dex-invoke-virtual uri "Landroid/net/Uri;" "getScheme" "()Ljava/lang/String;")))
      (when (or
              (dex-if-eqz scheme)
              (not (or
                     (dex-if-nez (dex-invoke-virtual scheme "Ljava/lang/String;" "equals"
                                   "(Ljava/lang/Object;)Z" (dex-const-string "http")))
                     (dex-if-nez (dex-invoke-virtual scheme "Ljava/lang/String;" "equals"
                                   "(Ljava/lang/Object;)Z" (dex-const-string "https"))))))
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "Can only download HTTP/HTTPS URIs: " ("Ljava/lang/Object;" uri)))))
      (java-set-field "uri" "Landroid/net/Uri;" uri)))
  (:method "setTitle" "(Ljava/lang/CharSequence;)Landroid/app/DownloadManager$Request;" (title) (:public)
    (java-set-field "title" "Ljava/lang/CharSequence;" title)
    (java-return this))
  (:method "setDescription" "(Ljava/lang/CharSequence;)Landroid/app/DownloadManager$Request;" (description)
      (:public)
    (java-set-field "description" "Ljava/lang/CharSequence;" description)
    (java-return this))
  (:method "setMimeType" "(Ljava/lang/String;)Landroid/app/DownloadManager$Request;" (mime-type) (:public)
    (java-set-field "mimeType" "Ljava/lang/String;" mime-type)
    (java-return this))
  (:method "addRequestHeader" "(Ljava/lang/String;Ljava/lang/String;)Landroid/app/DownloadManager$Request;"
      (header value) (:public)
    (java-return this))
  (:method "setDestinationUri" "(Landroid/net/Uri;)Landroid/app/DownloadManager$Request;" (uri) (:public)
    (java-return this))
  (:method "setDestinationInExternalFilesDir"
      "(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Landroid/app/DownloadManager$Request;"
      (context dir-type sub-path) (:public)
    (java-return this))
  (:method "setDestinationInExternalPublicDir"
      "(Ljava/lang/String;Ljava/lang/String;)Landroid/app/DownloadManager$Request;" (dir-type sub-path)
      (:public)
    (java-return this))
  (:method "setNotificationVisibility" "(I)Landroid/app/DownloadManager$Request;" (visibility) (:public)
    (java-return this))
  (:method "setShowRunningNotification" "(Z)Landroid/app/DownloadManager$Request;" (show) (:public)
    (java-return this))
  (:method "setAllowedNetworkTypes" "(I)Landroid/app/DownloadManager$Request;" (flags) (:public)
    (java-return this))
  (:method "setAllowedOverMetered" "(Z)Landroid/app/DownloadManager$Request;" (allow) (:public)
    (java-return this))
  (:method "setAllowedOverRoaming" "(Z)Landroid/app/DownloadManager$Request;" (allowed) (:public)
    (java-return this))
  (:method "setRequiresCharging" "(Z)Landroid/app/DownloadManager$Request;" (requires-charging) (:public)
    (java-return this))
  (:method "setRequiresDeviceIdle" "(Z)Landroid/app/DownloadManager$Request;" (requires-device-idle) (:public)
    (java-return this))
  (:method "setVisibleInDownloadsUi" "(Z)Landroid/app/DownloadManager$Request;" (is-visible) (:public)
    (java-return this))
  (:method "allowScanningByMediaScanner" "()V" () (:public)))
(java-class "Landroid/app/DownloadManager$Query;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/DownloadManager.java"
    :outer "Landroid/app/DownloadManager;")
  (:field "ids" "[J" (:private))
  (:field "statusFlags" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setFilterById" "([J)Landroid/app/DownloadManager$Query;" (ids) (:public :varargs)
    (java-set-field "ids" "[J" ids)
    (java-return this))
  (:method "setFilterByStatus" "(I)Landroid/app/DownloadManager$Query;" (flags) (:public)
    (java-set-field "statusFlags" "I" flags)
    (java-return this))
  (:method "matches" "([Ljava/lang/Object;)Z" (row) ()
    (when (and
            (dex-if-nez (java-field "statusFlags" "I"))
            (dex-if-eqz (dex-and-int
                          (dex-invoke-virtual (dex-check-cast "Ljava/lang/Integer;" (dex-aget-object row 7))
                            "Ljava/lang/Integer;" "intValue" "()I") (java-field "statusFlags" "I"))))
      (java-return 0))
    (when (dex-if-eqz (java-field "ids" "[J")) (java-return 1))
    (java-for-each (id "[J" (java-field "ids" "[J"))
      (when (dex-if-eqz (dex-cmp-long id (dex-invoke-virtual
                                           (dex-check-cast "Ljava/lang/Long;" (dex-aget-object row 0))
                                           "Ljava/lang/Long;" "longValue" "()J")))
        (java-return 1)))
    (java-return 0)))
(java-class "Landroid/app/ForegroundServiceStartNotAllowedException;"
  (:super "Landroid/app/ServiceStartNotAllowedException;" :access (:public :final)
    :source "android/app/ForegroundServiceStartNotAllowedException.java")
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Landroid/app/ServiceStartNotAllowedException;" "<init>" "(Ljava/lang/String;)V"
      message)))
(java-class "Landroid/app/Fragment;"
  (:super "Ljava/lang/Object;"
    :interfaces ("Landroid/content/ComponentCallbacks2;" "Landroid/view/View$OnCreateContextMenuListener;")
    :access (:public) :source "android/app/Fragment.java")
  (:field "activity" "Landroid/app/Activity;")
  (:field "parent" "Landroid/app/Fragment;")
  (:field "tag" "Ljava/lang/String;")
  (:field "id" "I")
  (:field "state" "I")
  (:field "added" "Z" (:private))
  (:field "retain" "Z" (:private))
  (:field "userVisibleHint" "Z" (:private))
  (:field "arguments" "Landroid/os/Bundle;" (:private))
  (:field "view" "Landroid/view/View;" (:private))
  (:field "target" "Landroid/app/Fragment;" (:private))
  (:field "targetRequestCode" "I" (:private))
  (:field "children" "Landroid/app/FragmentManager;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "userVisibleHint" "Z" 1))
  (:method "getActivity" "()Landroid/app/Activity;" () (:public :final)
    (java-return (java-field "activity" "Landroid/app/Activity;")))
  (:method "getContext" "()Landroid/content/Context;" () (:public)
    (java-return (java-field "activity" "Landroid/app/Activity;")))
  (:method "host" "()Landroid/app/Activity;" () (:private)
    (when (dex-if-eqz (java-field "activity" "Landroid/app/Activity;"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "Fragment " ("Ljava/lang/Object;" this) " not attached to Activity"))))
    (java-return (java-field "activity" "Landroid/app/Activity;")))
  (:method "getResources" "()Landroid/content/res/Resources;" () (:public :final)
    (java-return (dex-invoke-virtual (dex-invoke-direct this :self "host" "()Landroid/app/Activity;")
                   "Landroid/app/Activity;" "getResources" "()Landroid/content/res/Resources;")))
  (:method "getText" "(I)Ljava/lang/CharSequence;" (res-id) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getText" "(I)Ljava/lang/CharSequence;" res-id)))
  (:method "getString" "(I)Ljava/lang/String;" (res-id) (:public :final)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                   "Landroid/content/res/Resources;" "getString" "(I)Ljava/lang/String;" res-id)))
  (:method "getTag" "()Ljava/lang/String;" () (:public :final)
    (java-return (java-field "tag" "Ljava/lang/String;")))
  (:method "getId" "()I" () (:public :final) (java-return (java-field "id" "I")))
  (:method "isAdded" "()Z" () (:public :final) (java-return (java-field "added" "Z")))
  (:method "isDetached" "()Z" () (:public :final)
    (java-return (b2i (not (dex-if-nez (java-field "added" "Z"))))))
  (:method "isRemoving" "()Z" () (:public :final) (java-return 0))
  (:method "isResumed" "()Z" () (:public :final) (java-return (b2i (dex-if-eq (java-field "state" "I") 3))))
  (:method "isHidden" "()Z" () (:public :final) (java-return 0))
  (:method "isInLayout" "()Z" () (:public :final) (java-return 0))
  (:method "isVisible" "()Z" () (:public :final)
    (java-return (b2i (and
                        (and
                          (and
                            (dex-if-nez (java-field "added" "Z"))
                            (dex-if-nez (java-field "view" "Landroid/view/View;")))
                          (dex-if-nez (dex-invoke-virtual (java-field "view" "Landroid/view/View;")
                                        "Landroid/view/View;" "isAttachedToWindow" "()Z")))
                        (dex-if-eq
                          (dex-invoke-virtual (java-field "view" "Landroid/view/View;") "Landroid/view/View;"
                            "getVisibility" "()I") (dex-sget "Landroid/view/View;" "VISIBLE" "I"))))))
  (:method "getFragmentManager" "()Landroid/app/FragmentManager;" () (:public :final)
    (java-return (if (dex-if-nez (java-field "parent" :self))
                   (dex-invoke-virtual (java-field "parent" :self) :self "getChildFragmentManager"
                     "()Landroid/app/FragmentManager;")
                   (if (dex-if-nez (java-field "activity" "Landroid/app/Activity;"))
                     (dex-invoke-virtual (java-field "activity" "Landroid/app/Activity;")
                       "Landroid/app/Activity;" "getFragmentManager" "()Landroid/app/FragmentManager;")
                     0))))
  (:method "getChildFragmentManager" "()Landroid/app/FragmentManager;" () (:public :final)
    (when (dex-if-eqz (java-field "children" "Landroid/app/FragmentManager;"))
      (progn
        (when (dex-if-eqz (java-field "activity" "Landroid/app/Activity;"))
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                       (java-string "Fragment " ("Ljava/lang/Object;" this) " has not been attached yet."))))
        (java-set-field "children" "Landroid/app/FragmentManager;"
          (java-new "Landroid/app/FragmentManager;" "(Landroid/app/Activity;Landroid/app/Fragment;)V"
            (java-field "activity" "Landroid/app/Activity;") this))
        (let* ((%object-1 (java-field "children" "Landroid/app/FragmentManager;")))
          (dex-iput %object-1 "Landroid/app/FragmentManager;" "state" "I" (java-field "state" "I")))))
    (java-return (java-field "children" "Landroid/app/FragmentManager;")))
  (:method "getParentFragment" "()Landroid/app/Fragment;" () (:public :final)
    (java-return (java-field "parent" :self)))
  (:method "setArguments" "(Landroid/os/Bundle;)V" (args) (:public)
    (java-set-field "arguments" "Landroid/os/Bundle;" args))
  (:method "getArguments" "()Landroid/os/Bundle;" () (:public :final)
    (java-return (java-field "arguments" "Landroid/os/Bundle;")))
  (:method "setRetainInstance" "(Z)V" (retain) (:public) (java-set-field "retain" "Z" retain))
  (:method "getRetainInstance" "()Z" () (:public :final) (java-return (java-field "retain" "Z")))
  (:method "setTargetFragment" "(Landroid/app/Fragment;I)V" (fragment request-code) (:public)
    (java-set-field "target" :self fragment)
    (java-set-field "targetRequestCode" "I" request-code))
  (:method "getTargetFragment" "()Landroid/app/Fragment;" () (:public :final)
    (java-return (java-field "target" :self)))
  (:method "getTargetRequestCode" "()I" () (:public :final)
    (java-return (java-field "targetRequestCode" "I")))
  (:method "setUserVisibleHint" "(Z)V" (is-visible-to-user) (:public)
    (java-set-field "userVisibleHint" "Z" is-visible-to-user))
  (:method "getUserVisibleHint" "()Z" () (:public) (java-return (java-field "userVisibleHint" "Z")))
  (:method "setHasOptionsMenu" "(Z)V" (has-menu) (:public))
  (:method "setMenuVisibility" "(Z)V" (menu-visible) (:public))
  (:method "getView" "()Landroid/view/View;" () (:public)
    (java-return (java-field "view" "Landroid/view/View;")))
  (:method "onAttach" "(Landroid/content/Context;)V" (context) (:public))
  (:method "onAttach" "(Landroid/app/Activity;)V" (activity) (:public))
  (:method "onCreate" "(Landroid/os/Bundle;)V" (saved-instance-state) (:public))
  (:method "onCreateView"
      "(Landroid/view/LayoutInflater;Landroid/view/ViewGroup;Landroid/os/Bundle;)Landroid/view/View;"
      (inflater container saved-instance-state) (:public)
    (java-return 0))
  (:method "onViewCreated" "(Landroid/view/View;Landroid/os/Bundle;)V" (view saved-instance-state) (:public))
  (:method "onActivityCreated" "(Landroid/os/Bundle;)V" (saved-instance-state) (:public))
  (:method "onStart" "()V" () (:public))
  (:method "onResume" "()V" () (:public))
  (:method "onPause" "()V" () (:public))
  (:method "onStop" "()V" () (:public))
  (:method "onDestroyView" "()V" () (:public))
  (:method "onDestroy" "()V" () (:public))
  (:method "onDetach" "()V" () (:public))
  (:method "onSaveInstanceState" "(Landroid/os/Bundle;)V" (out-state) (:public))
  (:method "onHiddenChanged" "(Z)V" (hidden) (:public))
  (:method "onConfigurationChanged" "(Landroid/content/res/Configuration;)V" (new-config) (:public))
  (:method "onLowMemory" "()V" () (:public))
  (:method "onTrimMemory" "(I)V" (level) (:public))
  (:method "onActivityResult" "(IILandroid/content/Intent;)V" (request-code result-code data) (:public))
  (:method "startActivity" "(Landroid/content/Intent;)V" (intent) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "host" "()Landroid/app/Activity;")
      "Landroid/app/Activity;" "startActivity" "(Landroid/content/Intent;)V" intent))
  (:method "startActivity" "(Landroid/content/Intent;Landroid/os/Bundle;)V" (intent options) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "host" "()Landroid/app/Activity;")
      "Landroid/app/Activity;" "startActivity" "(Landroid/content/Intent;Landroid/os/Bundle;)V" intent options))
  (:method "startActivityForResult" "(Landroid/content/Intent;I)V" (intent request-code) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "host" "()Landroid/app/Activity;")
      "Landroid/app/Activity;" "startActivityForResult" "(Landroid/content/Intent;I)V" intent request-code))
  (:method "startActivityForResult" "(Landroid/content/Intent;ILandroid/os/Bundle;)V"
      (intent request-code options) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "host" "()Landroid/app/Activity;")
      "Landroid/app/Activity;" "startActivityForResult" "(Landroid/content/Intent;ILandroid/os/Bundle;)V"
      intent request-code options))
  (:method "registerForContextMenu" "(Landroid/view/View;)V" (view) (:public)
    (dex-invoke-virtual view "Landroid/view/View;" "setOnCreateContextMenuListener"
      "(Landroid/view/View$OnCreateContextMenuListener;)V" this))
  (:method "unregisterForContextMenu" "(Landroid/view/View;)V" (view) (:public)
    (dex-invoke-virtual view "Landroid/view/View;" "setOnCreateContextMenuListener"
      "(Landroid/view/View$OnCreateContextMenuListener;)V" 0))
  (:method "onCreateContextMenu"
      "(Landroid/view/ContextMenu;Landroid/view/View;Landroid/view/ContextMenu$ContextMenuInfo;)V"
      (menu v menu-info) (:public)
    (dex-invoke-virtual (dex-invoke-direct this :self "host" "()Landroid/app/Activity;")
      "Landroid/app/Activity;" "onCreateContextMenu"
      "(Landroid/view/ContextMenu;Landroid/view/View;Landroid/view/ContextMenu$ContextMenuInfo;)V" menu v
      menu-info))
  (:method "dump" "(Ljava/lang/String;Ljava/io/FileDescriptor;Ljava/io/PrintWriter;[Ljava/lang/String;)V"
      (prefix fd writer args) (:public)
    (dex-invoke-virtual writer "Ljava/io/PrintWriter;" "print" "(Ljava/lang/String;)V" prefix)
    (dex-invoke-virtual writer "Ljava/io/PrintWriter;" "println" "(Ljava/lang/String;)V"
      (java-string
        ("Ljava/lang/String;" (dex-invoke-virtual
                                (dex-invoke-virtual this :self "getClass" "()Ljava/lang/Class;")
                                "Ljava/lang/Class;" "getName" "()Ljava/lang/String;")) " id="
        ("I" (java-field "id" "I")) " tag=" ("Ljava/lang/String;" (java-field "tag" "Ljava/lang/String;"))
        " state=" ("I" (java-field "state" "I")) " added=" ("Z" (java-field "added" "Z")) " view="
        ("Ljava/lang/Object;" (java-field "view" "Landroid/view/View;"))))
    (when (dex-if-nez (java-field "children" "Landroid/app/FragmentManager;"))
      (dex-invoke-virtual (java-field "children" "Landroid/app/FragmentManager;")
        "Landroid/app/FragmentManager;" "dump"
        "(Ljava/lang/String;Ljava/io/FileDescriptor;Ljava/io/PrintWriter;[Ljava/lang/String;)V"
        (java-string ("Ljava/lang/String;" prefix) "  ") fd writer args)))
  (:method "attach" "(Landroid/app/Activity;)V" (a) ()
    (java-set-field "activity" "Landroid/app/Activity;" a)
    (java-set-field "added" "Z" 1)
    (dex-invoke-virtual this :self "onAttach" "(Landroid/content/Context;)V" a)
    (dex-invoke-virtual this :self "onAttach" "(Landroid/app/Activity;)V" a)
    (dex-invoke-virtual this :self "onCreate" "(Landroid/os/Bundle;)V" 0)
    (java-set-field "view" "Landroid/view/View;"
      (dex-invoke-virtual this :self "onCreateView"
        "(Landroid/view/LayoutInflater;Landroid/view/ViewGroup;Landroid/os/Bundle;)Landroid/view/View;"
        (dex-invoke-virtual a "Landroid/app/Activity;" "getLayoutInflater" "()Landroid/view/LayoutInflater;")
        0 0))
    (when (dex-if-nez (java-field "view" "Landroid/view/View;"))
      (dex-invoke-virtual this :self "onViewCreated" "(Landroid/view/View;Landroid/os/Bundle;)V"
        (java-field "view" "Landroid/view/View;") 0)))
  (:method "performActivityCreated" "()V" () ()
    (java-set-field "state" "I" 1)
    (dex-invoke-virtual this :self "onActivityCreated" "(Landroid/os/Bundle;)V" 0)
    (when (dex-if-nez (java-field "children" "Landroid/app/FragmentManager;"))
      (dex-invoke-virtual (java-field "children" "Landroid/app/FragmentManager;")
        "Landroid/app/FragmentManager;" "dispatchCreate" "()V")))
  (:method "performStart" "()V" () ()
    (java-set-field "state" "I" 2)
    (dex-invoke-virtual this :self "onStart" "()V")
    (when (dex-if-nez (java-field "children" "Landroid/app/FragmentManager;"))
      (dex-invoke-virtual (java-field "children" "Landroid/app/FragmentManager;")
        "Landroid/app/FragmentManager;" "dispatchStart" "()V")))
  (:method "performResume" "()V" () ()
    (java-set-field "state" "I" 3)
    (dex-invoke-virtual this :self "onResume" "()V")
    (when (dex-if-nez (java-field "children" "Landroid/app/FragmentManager;"))
      (dex-invoke-virtual (java-field "children" "Landroid/app/FragmentManager;")
        "Landroid/app/FragmentManager;" "dispatchResume" "()V")))
  (:method "performPause" "()V" () ()
    (when (dex-if-nez (java-field "children" "Landroid/app/FragmentManager;"))
      (dex-invoke-virtual (java-field "children" "Landroid/app/FragmentManager;")
        "Landroid/app/FragmentManager;" "dispatchPause" "()V"))
    (java-set-field "state" "I" 2)
    (dex-invoke-virtual this :self "onPause" "()V"))
  (:method "performStop" "()V" () ()
    (when (dex-if-nez (java-field "children" "Landroid/app/FragmentManager;"))
      (dex-invoke-virtual (java-field "children" "Landroid/app/FragmentManager;")
        "Landroid/app/FragmentManager;" "dispatchStop" "()V"))
    (java-set-field "state" "I" 1)
    (dex-invoke-virtual this :self "onStop" "()V"))
  (:method "performDestroy" "()V" () ()
    (when (dex-if-nez (java-field "children" "Landroid/app/FragmentManager;"))
      (dex-invoke-virtual (java-field "children" "Landroid/app/FragmentManager;")
        "Landroid/app/FragmentManager;" "dispatchDestroy" "()V"))
    (when (dex-if-nez (java-field "view" "Landroid/view/View;"))
      (progn
        (dex-invoke-virtual this :self "onDestroyView" "()V")
        (java-set-field "view" "Landroid/view/View;" 0)))
    (dex-invoke-virtual this :self "onDestroy" "()V")
    (java-set-field "added" "Z" 0)
    (dex-invoke-virtual this :self "onDetach" "()V")))
(java-class "Landroid/app/FragmentManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/FragmentManager.java")
  (:field "activity" "Landroid/app/Activity;" (:private :final))
  (:field "parent" "Landroid/app/Fragment;" (:private :final))
  (:field "fragments" "Ljava/util/ArrayList;" (:private :final))
  (:field "pending" "Ljava/util/ArrayList;" (:private :final))
  (:field "state" "I")
  (:method "<init>" "(Landroid/app/Activity;)V" (activity) (:constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/app/Activity;Landroid/app/Fragment;)V" activity 0))
  (:method "<init>" "(Landroid/app/Activity;Landroid/app/Fragment;)V" (activity parent) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "fragments" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "pending" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "activity" "Landroid/app/Activity;" activity)
    (java-set-field "parent" "Landroid/app/Fragment;" parent))
  (:method "beginTransaction" "()Landroid/app/FragmentTransaction;" () (:public)
    (java-return (java-new "Landroid/app/FragmentTransaction;" "(Landroid/app/FragmentManager;)V" this)))
  (:method "enqueue" "(Landroid/app/FragmentTransaction;)V" (t%) ()
    (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" t%))
  (:method "executePendingTransactions" "()Z" () (:public)
    (let ((any (b2i (not (dex-if-nez (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;")
                                       "Ljava/util/ArrayList;" "isEmpty" "()Z"))))))
      (java-loop ((not (dex-if-nez (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;")
                                     "Ljava/util/ArrayList;" "isEmpty" "()Z"))))
        (java-for-each (f "Ljava/util/ArrayList;"
                         (dex-iget-object
                           (dex-check-cast "Landroid/app/FragmentTransaction;"
                             (dex-invoke-virtual (java-field "pending" "Ljava/util/ArrayList;")
                               "Ljava/util/ArrayList;" "remove" "(I)Ljava/lang/Object;" 0))
                           "Landroid/app/FragmentTransaction;" "added" "Ljava/util/ArrayList;")
                         :as "Landroid/app/Fragment;" :by dex-invoke-virtual)
          (dex-invoke-virtual (java-field "fragments" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
            "(Ljava/lang/Object;)Z" f)
          (dex-iput-object f "Landroid/app/Fragment;" "parent" "Landroid/app/Fragment;"
            (java-field "parent" "Landroid/app/Fragment;"))
          (dex-invoke-virtual f "Landroid/app/Fragment;" "attach" "(Landroid/app/Activity;)V"
            (java-field "activity" "Landroid/app/Activity;"))
          (when (dex-if-ge (java-field "state" "I") 1)
            (dex-invoke-virtual f "Landroid/app/Fragment;" "performActivityCreated" "()V"))
          (when (dex-if-ge (java-field "state" "I") 2)
            (dex-invoke-virtual f "Landroid/app/Fragment;" "performStart" "()V"))
          (when (dex-if-ge (java-field "state" "I") 3)
            (dex-invoke-virtual f "Landroid/app/Fragment;" "performResume" "()V"))))
      (java-return any)))
  (:method "remove" "(Landroid/app/Fragment;)V" (f) ()
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "fragments" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "remove" "(Ljava/lang/Object;)Z" f)))
      (java-return))
    (when (dex-if-ge (dex-iget f "Landroid/app/Fragment;" "state" "I") 3)
      (dex-invoke-virtual f "Landroid/app/Fragment;" "performPause" "()V"))
    (when (dex-if-ge (dex-iget f "Landroid/app/Fragment;" "state" "I") 2)
      (dex-invoke-virtual f "Landroid/app/Fragment;" "performStop" "()V"))
    (dex-invoke-virtual f "Landroid/app/Fragment;" "performDestroy" "()V"))
  (:method "findFragmentByTag" "(Ljava/lang/String;)Landroid/app/Fragment;" (tag) (:public)
    (java-for-each (f "Ljava/util/ArrayList;" (java-field "fragments" "Ljava/util/ArrayList;")
                     :as "Landroid/app/Fragment;" :by dex-invoke-virtual)
      (when (and
              (dex-if-nez tag)
              (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                            (dex-iget-object f "Landroid/app/Fragment;" "tag" "Ljava/lang/String;"))))
        (java-return f)))
    (java-for-each (t% "Ljava/util/ArrayList;" (java-field "pending" "Ljava/util/ArrayList;")
                     :as "Landroid/app/FragmentTransaction;" :by dex-invoke-virtual)
      (java-for-each (f-2 "Ljava/util/ArrayList;"
                       (dex-iget-object t% "Landroid/app/FragmentTransaction;" "added" "Ljava/util/ArrayList;")
                       :as "Landroid/app/Fragment;" :by dex-invoke-virtual)
        (when (and
                (dex-if-nez tag)
                (dex-if-nez (dex-invoke-virtual tag "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                              (dex-iget-object f-2 "Landroid/app/Fragment;" "tag" "Ljava/lang/String;"))))
          (java-return f-2))))
    (java-return 0))
  (:method "findFragmentById" "(I)Landroid/app/Fragment;" (id) (:public)
    (java-for-each (f "Ljava/util/ArrayList;" (java-field "fragments" "Ljava/util/ArrayList;")
                     :as "Landroid/app/Fragment;" :by dex-invoke-virtual)
      (when (and (dex-if-nez id) (dex-if-eq (dex-iget f "Landroid/app/Fragment;" "id" "I") id))
        (java-return f)))
    (java-return 0))
  (:method "putFragment" "(Landroid/os/Bundle;Ljava/lang/String;Landroid/app/Fragment;)V"
      (bundle key fragment) (:public)
    (let ((i (dex-invoke-virtual (java-field "fragments" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
               "indexOf" "(Ljava/lang/Object;)I" fragment)))
      (when (dex-if-ltz i)
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Fragment " ("Ljava/lang/Object;" fragment)
                       " is not currently in the FragmentManager"))))
      (dex-invoke-virtual bundle "Landroid/os/Bundle;" "putInt" "(Ljava/lang/String;I)V" key i)))
  (:method "getFragment" "(Landroid/os/Bundle;Ljava/lang/String;)Landroid/app/Fragment;" (bundle key)
      (:public)
    (let ((i (dex-invoke-virtual bundle "Landroid/os/Bundle;" "getInt" "(Ljava/lang/String;I)I" key -1)))
      (when (dex-if-eq i -1) (java-return 0))
      (when (dex-if-ge i (dex-invoke-virtual (java-field "fragments" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "size" "()I"))
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Fragment no longer exists for key " ("Ljava/lang/String;" key) ": index "
                       ("I" i)))))
      (java-return (dex-check-cast "Landroid/app/Fragment;"
                     (dex-invoke-virtual (java-field "fragments" "Ljava/util/ArrayList;")
                       "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)))))
  (:method "popBackStackImmediate" "()Z" () (:public) (java-return 0))
  (:method "popBackStack" "()V" () (:public))
  (:method "getBackStackEntryCount" "()I" () (:public) (java-return 0))
  (:method "isDestroyed" "()Z" () (:public) (java-return (b2i (dex-if-ltz (java-field "state" "I")))))
  (:method "dump" "(Ljava/lang/String;Ljava/io/FileDescriptor;Ljava/io/PrintWriter;[Ljava/lang/String;)V"
      (prefix fd writer args) (:public)
    (java-for-each (f "[Landroid/app/Fragment;"
                     (dex-invoke-direct this :self "list" "()[Landroid/app/Fragment;"))
      (dex-invoke-virtual f "Landroid/app/Fragment;" "dump"
        "(Ljava/lang/String;Ljava/io/FileDescriptor;Ljava/io/PrintWriter;[Ljava/lang/String;)V" prefix fd
        writer args)))
  (:method "dispatchCreate" "()V" () ()
    (dex-invoke-virtual this :self "executePendingTransactions" "()Z")
    (java-set-field "state" "I" 1)
    (java-for-each (f "[Landroid/app/Fragment;"
                     (dex-invoke-direct this :self "list" "()[Landroid/app/Fragment;"))
      (dex-invoke-virtual f "Landroid/app/Fragment;" "performActivityCreated" "()V")))
  (:method "dispatchStart" "()V" () ()
    (dex-invoke-virtual this :self "executePendingTransactions" "()Z")
    (java-set-field "state" "I" 2)
    (java-for-each (f "[Landroid/app/Fragment;"
                     (dex-invoke-direct this :self "list" "()[Landroid/app/Fragment;"))
      (dex-invoke-virtual f "Landroid/app/Fragment;" "performStart" "()V")))
  (:method "dispatchResume" "()V" () ()
    (dex-invoke-virtual this :self "executePendingTransactions" "()Z")
    (java-set-field "state" "I" 3)
    (java-for-each (f "[Landroid/app/Fragment;"
                     (dex-invoke-direct this :self "list" "()[Landroid/app/Fragment;"))
      (dex-invoke-virtual f "Landroid/app/Fragment;" "performResume" "()V")))
  (:method "dispatchPause" "()V" () ()
    (java-set-field "state" "I" 2)
    (java-for-each (f "[Landroid/app/Fragment;"
                     (dex-invoke-direct this :self "list" "()[Landroid/app/Fragment;"))
      (dex-invoke-virtual f "Landroid/app/Fragment;" "performPause" "()V")))
  (:method "dispatchStop" "()V" () ()
    (java-set-field "state" "I" 1)
    (java-for-each (f "[Landroid/app/Fragment;"
                     (dex-invoke-direct this :self "list" "()[Landroid/app/Fragment;"))
      (dex-invoke-virtual f "Landroid/app/Fragment;" "performStop" "()V")))
  (:method "dispatchDestroy" "()V" () ()
    (java-set-field "state" "I" -1)
    (java-for-each (f "[Landroid/app/Fragment;"
                     (dex-invoke-direct this :self "list" "()[Landroid/app/Fragment;"))
      (dex-invoke-virtual f "Landroid/app/Fragment;" "performDestroy" "()V")))
  (:method "list" "()[Landroid/app/Fragment;" () (:private)
    (java-return (dex-check-cast "[Landroid/app/Fragment;"
                   (dex-invoke-virtual (java-field "fragments" "Ljava/util/ArrayList;")
                     "Ljava/util/ArrayList;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                     (dex-new-array "[Landroid/app/Fragment;" 0))))))
(java-class "Landroid/app/FragmentTransaction;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/FragmentTransaction.java")
  (:field "manager" "Landroid/app/FragmentManager;" (:private :final))
  (:field "added" "Ljava/util/ArrayList;" (:final))
  (:method "<init>" "(Landroid/app/FragmentManager;)V" (manager) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "added" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "manager" "Landroid/app/FragmentManager;" manager))
  (:method "add" "(Landroid/app/Fragment;Ljava/lang/String;)Landroid/app/FragmentTransaction;" (fragment tag)
      (:public)
    (dex-iput-object fragment "Landroid/app/Fragment;" "tag" "Ljava/lang/String;" tag)
    (dex-invoke-virtual (java-field "added" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" fragment)
    (java-return this))
  (:method "add" "(ILandroid/app/Fragment;)Landroid/app/FragmentTransaction;" (container-view-id fragment)
      (:public)
    (java-return (dex-invoke-virtual this :self "add"
                   "(Landroid/app/Fragment;Ljava/lang/String;)Landroid/app/FragmentTransaction;" fragment 0)))
  (:method "add" "(ILandroid/app/Fragment;Ljava/lang/String;)Landroid/app/FragmentTransaction;"
      (container-view-id fragment tag) (:public)
    (java-return (dex-invoke-virtual this :self "add"
                   "(Landroid/app/Fragment;Ljava/lang/String;)Landroid/app/FragmentTransaction;" fragment tag)))
  (:method "remove" "(Landroid/app/Fragment;)Landroid/app/FragmentTransaction;" (fragment) (:public)
    (java-return this))
  (:method "replace" "(ILandroid/app/Fragment;)Landroid/app/FragmentTransaction;" (container-view-id fragment)
      (:public)
    (java-return (dex-invoke-virtual this :self "add"
                   "(Landroid/app/Fragment;Ljava/lang/String;)Landroid/app/FragmentTransaction;" fragment 0)))
  (:method "addToBackStack" "(Ljava/lang/String;)Landroid/app/FragmentTransaction;" (name) (:public)
    (java-return this))
  (:method "commit" "()I" () (:public)
    (dex-invoke-virtual (java-field "manager" "Landroid/app/FragmentManager;") "Landroid/app/FragmentManager;"
      "enqueue" "(Landroid/app/FragmentTransaction;)V" this)
    (java-return 0))
  (:method "commitAllowingStateLoss" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "commit" "()I")))
  (:method "commitNow" "()V" () (:public)
    (dex-invoke-virtual this :self "commit" "()I")
    (dex-invoke-virtual (java-field "manager" "Landroid/app/FragmentManager;") "Landroid/app/FragmentManager;"
      "executePendingTransactions" "()Z"))
  (:method "commitNowAllowingStateLoss" "()V" () (:public) (dex-invoke-virtual this :self "commitNow" "()V")))
(java-class "Landroid/app/IntentService;"
  (:super "Landroid/app/Service;" :access (:public :abstract) :source "android/app/IntentService.java")
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "redelivery" "Z" (:private))
  (:field "lastStartId" "I" (:private :volatile))
  (:field "thread" "Landroid/os/HandlerThread;" (:private))
  (:field "handler" "Landroid/os/Handler;" (:private))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Service;" "<init>" "()V")
    (java-set-field "name" "Ljava/lang/String;" name))
  (:method "setIntentRedelivery" "(Z)V" (enabled) (:public) (java-set-field "redelivery" "Z" enabled))
  (:method "onCreate" "()V" () (:public)
    (dex-invoke-super this "Landroid/app/Service;" "onCreate" "()V")
    (java-set-field "thread" "Landroid/os/HandlerThread;"
      (java-new "Landroid/os/HandlerThread;" "(Ljava/lang/String;)V"
        (java-string "IntentService[" ("Ljava/lang/String;" (java-field "name" "Ljava/lang/String;")) "]")))
    (dex-invoke-virtual (java-field "thread" "Landroid/os/HandlerThread;") "Landroid/os/HandlerThread;"
      "start" "()V")
    (java-set-field "handler" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;Landroid/os/Handler$Callback;)V"
        (dex-invoke-virtual (java-field "thread" "Landroid/os/HandlerThread;") "Landroid/os/HandlerThread;"
          "getLooper" "()Landroid/os/Looper;")
        (dex-invoke-custom "Landroid/os/Handler$Callback;" "handleMessage" "(Landroid/os/Message;)Z"
          (:invoke-direct :self "lambda$onCreate$0" "(Landroid/os/Message;)Z") this))))
  (:method "onStart" "(Landroid/content/Intent;I)V" (intent start-id) (:public)
    (let ((m (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;"
               "obtainMessage" "(ILjava/lang/Object;)Landroid/os/Message;" 0 intent)))
      (dex-iput m "Landroid/os/Message;" "arg1" "I"
        (let ((%value-1 start-id)) (java-set-field "lastStartId" "I" %value-1) %value-1))
      (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "sendMessage"
        "(Landroid/os/Message;)Z" m)))
  (:method "onStartCommand" "(Landroid/content/Intent;II)I" (intent flags start-id) (:public)
    (dex-invoke-virtual this :self "onStart" "(Landroid/content/Intent;I)V" intent start-id)
    (java-return (if (dex-if-nez (java-field "redelivery" "Z"))
                   (dex-sget "Landroid/app/Service;" "START_REDELIVER_INTENT" "I")
                   (dex-sget "Landroid/app/Service;" "START_NOT_STICKY" "I"))))
  (:method "onDestroy" "()V" () (:public)
    (dex-invoke-virtual (java-field "thread" "Landroid/os/HandlerThread;") "Landroid/os/HandlerThread;" "quit"
      "()Z"))
  (:method "onBind" "(Landroid/content/Intent;)Landroid/os/IBinder;" (intent) (:public) (java-return 0))
  (:method "onHandleIntent" "(Landroid/content/Intent;)V" (intent) (:protected :abstract))
  (:method "lambda$onCreate$0" "(Landroid/os/Message;)Z" (msg) (:private :synthetic)
    (dex-invoke-virtual this :self "onHandleIntent" "(Landroid/content/Intent;)V"
      (dex-check-cast "Landroid/content/Intent;"
        (dex-iget-object msg "Landroid/os/Message;" "obj" "Ljava/lang/Object;")))
    (when (dex-if-eq (dex-iget msg "Landroid/os/Message;" "arg1" "I") (java-field "lastStartId" "I"))
      (dex-invoke-virtual this :self "stopSelf" "(I)V" (dex-iget msg "Landroid/os/Message;" "arg1" "I")))
    (java-return 1)))
(java-class "Landroid/app/KeyguardManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/KeyguardManager.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isKeyguardLocked" "()Z" () (:public) (java-return 0))
  (:method "isKeyguardSecure" "()Z" () (:public) (java-return 0))
  (:method "isDeviceLocked" "()Z" () (:public) (java-return 0))
  (:method "isDeviceSecure" "()Z" () (:public) (java-return 0))
  (:method "inKeyguardRestrictedInputMode" "()Z" () (:public) (java-return 0)))
(java-class "Landroid/app/LocaleManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/LocaleManager.java")
  (:field "applicationLocales" "Landroid/os/LocaleList;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "applicationLocales" "Landroid/os/LocaleList;"
      (dex-invoke-static "Landroid/os/LocaleList;" "getEmptyLocaleList" "()Landroid/os/LocaleList;")))
  (:method "getSystemLocales" "()Landroid/os/LocaleList;" () (:public)
    (java-return (dex-invoke-static "Landroid/os/LocaleList;" "getDefault" "()Landroid/os/LocaleList;")))
  (:method "getApplicationLocales" "()Landroid/os/LocaleList;" () (:public)
    (java-return (java-field "applicationLocales" "Landroid/os/LocaleList;")))
  (:method "getApplicationLocales" "(Ljava/lang/String;)Landroid/os/LocaleList;" (app-package-name) (:public)
    (java-return (java-field "applicationLocales" "Landroid/os/LocaleList;")))
  (:method "setApplicationLocales" "(Landroid/os/LocaleList;)V" (locales) (:public)
    (java-set-field "applicationLocales" "Landroid/os/LocaleList;" locales)))
(java-class "Landroid/app/NativeActivity;"
  (:super "Landroid/app/Activity;"
    :interfaces
    ("Landroid/view/SurfaceHolder$Callback2;" "Landroid/view/ViewTreeObserver$OnGlobalLayoutListener;"
      "Landroid/view/InputQueue$Callback;") :access (:public) :source "android/app/NativeActivity.java")
  (:field "META_DATA_LIB_NAME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.lib_name"))
  (:field "META_DATA_FUNC_NAME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.func_name"))
  (:field "ON_START" "I" (:private :static :final) 0)
  (:field "ON_RESUME" "I" (:private :static :final) 1)
  (:field "ON_PAUSE" "I" (:private :static :final) 3)
  (:field "ON_STOP" "I" (:private :static :final) 4)
  (:field "ON_DESTROY" "I" (:private :static :final) 5)
  (:field "ON_WINDOW_FOCUS_CHANGED" "I" (:private :static :final) 6)
  (:field "ON_INPUT_QUEUE_CREATED" "I" (:private :static :final) 11)
  (:field "ON_INPUT_QUEUE_DESTROYED" "I" (:private :static :final) 12)
  (:field "ON_CONFIGURATION_CHANGED" "I" (:private :static :final) 14)
  (:field "ON_LOW_MEMORY" "I" (:private :static :final) 15)
  (:field "activity" "J" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Activity;" "<init>" "()V"))
  (:method "onCreate" "(Landroid/os/Bundle;)V" (saved-instance-state) (:protected)
    (dex-invoke-super this "Landroid/app/Activity;" "onCreate" "(Landroid/os/Bundle;)V" saved-instance-state)
    (let ((meta (dex-iget-object
                  (dex-invoke-virtual this :self "activityInfo" "()Landroid/content/pm/ActivityInfo;")
                  "Landroid/content/pm/PackageItemInfo;" "metaData" "Landroid/os/Bundle;")))
      (let ((lib (if (dex-if-nez meta)
                   (dex-invoke-virtual meta "Landroid/os/Bundle;" "getString"
                     "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                     (dex-sget-object :self "META_DATA_LIB_NAME" "Ljava/lang/String;")
                     (dex-const-string "main"))
                   (dex-const-string "main"))))
        (let ((func (if (dex-if-nez meta)
                      (dex-invoke-virtual meta "Landroid/os/Bundle;" "getString"
                        "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                        (dex-sget-object :self "META_DATA_FUNC_NAME" "Ljava/lang/String;")
                        (dex-const-string "ANativeActivity_onCreate"))
                      (dex-const-string "ANativeActivity_onCreate"))))
          (dex-invoke-static "Lsnx/dalvik/Runtime;" "loadLibrary" "(Ljava/lang/String;)V" lib)
          (let ((external (dex-invoke-virtual this :self "getExternalFilesDir"
                            "(Ljava/lang/String;)Ljava/io/File;" 0)))
            (java-set-field "activity" "J"
              (dex-invoke-static "Lsnx/android/nativebridge/NativeBridge;" "activityCreate"
                "(Ljava/lang/Object;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J" this func
                (dex-invoke-virtual (dex-invoke-virtual this :self "getFilesDir" "()Ljava/io/File;")
                  "Ljava/io/File;" "getPath" "()Ljava/lang/String;")
                (if (dex-if-nez external)
                  (dex-invoke-virtual external "Ljava/io/File;" "getPath" "()Ljava/lang/String;")
                  0) (dex-sget "Landroid/os/Build$VERSION;" "SDK_INT" "I")))
            (when (dex-if-eqz (dex-cmp-long (java-field "activity" "J") (dex-int-to-long 0)))
              (progn
                (dex-invoke-static "Landroid/util/Log;" "w" "(Ljava/lang/String;Ljava/lang/String;)I"
                  (dex-const-string "NativeActivity")
                  (java-string "ANativeActivity is not supported: lib" ("Ljava/lang/String;" lib)
                    ".so is loaded, its entry point does not run"))
                (java-return)))
            (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
              "Landroid/view/Window;" "takeInputQueue" "(Landroid/view/InputQueue$Callback;)V" this))))))
  (:method "call" "(IJ)V" (callback argument) (:private)
    (when (dex-if-nez (dex-cmp-long (java-field "activity" "J") (dex-int-to-long 0)))
      (dex-invoke-static "Lsnx/android/nativebridge/NativeBridge;" "activityCall" "(JIJ)V"
        (java-field "activity" "J") callback argument)))
  (:method "onStart" "()V" () (:protected)
    (dex-invoke-super this "Landroid/app/Activity;" "onStart" "()V")
    (dex-invoke-direct this :self "call" "(IJ)V" (dex-sget :self "ON_START" "I") (dex-int-to-long 0)))
  (:method "onResume" "()V" () (:protected)
    (dex-invoke-super this "Landroid/app/Activity;" "onResume" "()V")
    (dex-invoke-direct this :self "call" "(IJ)V" (dex-sget :self "ON_RESUME" "I") (dex-int-to-long 0)))
  (:method "onPause" "()V" () (:protected)
    (dex-invoke-direct this :self "call" "(IJ)V" (dex-sget :self "ON_PAUSE" "I") (dex-int-to-long 0))
    (dex-invoke-super this "Landroid/app/Activity;" "onPause" "()V"))
  (:method "onStop" "()V" () (:protected)
    (dex-invoke-direct this :self "call" "(IJ)V" (dex-sget :self "ON_STOP" "I") (dex-int-to-long 0))
    (dex-invoke-super this "Landroid/app/Activity;" "onStop" "()V"))
  (:method "onDestroy" "()V" () (:protected)
    (dex-invoke-virtual (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
      "Landroid/view/Window;" "takeInputQueue" "(Landroid/view/InputQueue$Callback;)V" 0)
    (dex-invoke-direct this :self "call" "(IJ)V" (dex-sget :self "ON_DESTROY" "I") (dex-int-to-long 0))
    (dex-invoke-super this "Landroid/app/Activity;" "onDestroy" "()V"))
  (:method "onWindowFocusChanged" "(Z)V" (has-focus) (:public)
    (dex-invoke-super this "Landroid/app/Activity;" "onWindowFocusChanged" "(Z)V" has-focus)
    (dex-invoke-direct this :self "call" "(IJ)V" (dex-sget :self "ON_WINDOW_FOCUS_CHANGED" "I")
      (dex-int-to-long (if (dex-if-nez has-focus) 1 0))))
  (:method "onConfigurationChanged" "(Landroid/content/res/Configuration;)V" (new-config) (:public)
    (dex-invoke-super this "Landroid/app/Activity;" "onConfigurationChanged"
      "(Landroid/content/res/Configuration;)V" new-config)
    (dex-invoke-direct this :self "call" "(IJ)V" (dex-sget :self "ON_CONFIGURATION_CHANGED" "I")
      (dex-int-to-long 0)))
  (:method "onLowMemory" "()V" () (:public)
    (dex-invoke-super this "Landroid/app/Activity;" "onLowMemory" "()V")
    (dex-invoke-direct this :self "call" "(IJ)V" (dex-sget :self "ON_LOW_MEMORY" "I") (dex-int-to-long 0)))
  (:method "onInputQueueCreated" "(Landroid/view/InputQueue;)V" (queue) (:public)
    (dex-invoke-direct this :self "call" "(IJ)V" (dex-sget :self "ON_INPUT_QUEUE_CREATED" "I")
      (dex-invoke-virtual queue "Landroid/view/InputQueue;" "handle" "()J")))
  (:method "onInputQueueDestroyed" "(Landroid/view/InputQueue;)V" (queue) (:public)
    (dex-invoke-direct this :self "call" "(IJ)V" (dex-sget :self "ON_INPUT_QUEUE_DESTROYED" "I")
      (dex-invoke-virtual queue "Landroid/view/InputQueue;" "handle" "()J")))
  (:method "surfaceCreated" "(Landroid/view/SurfaceHolder;)V" (holder) (:public))
  (:method "surfaceChanged" "(Landroid/view/SurfaceHolder;III)V" (holder format width height) (:public))
  (:method "surfaceRedrawNeeded" "(Landroid/view/SurfaceHolder;)V" (holder) (:public))
  (:method "surfaceDestroyed" "(Landroid/view/SurfaceHolder;)V" (holder) (:public))
  (:method "onGlobalLayout" "()V" () (:public)))
(java-class "Landroid/app/Notification;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/app/Notification.java")
  (:field "FLAG_SHOW_LIGHTS" "I" (:public :static :final) 1)
  (:field "FLAG_ONGOING_EVENT" "I" (:public :static :final) 2)
  (:field "FLAG_INSISTENT" "I" (:public :static :final) 4)
  (:field "FLAG_ONLY_ALERT_ONCE" "I" (:public :static :final) 8)
  (:field "FLAG_AUTO_CANCEL" "I" (:public :static :final) 16)
  (:field "FLAG_NO_CLEAR" "I" (:public :static :final) 32)
  (:field "FLAG_FOREGROUND_SERVICE" "I" (:public :static :final) 64)
  (:field "FLAG_HIGH_PRIORITY" "I" (:public :static :final) 128)
  (:field "FLAG_LOCAL_ONLY" "I" (:public :static :final) 256)
  (:field "FLAG_GROUP_SUMMARY" "I" (:public :static :final) 512)
  (:field "FLAG_BUBBLE" "I" (:public :static :final) 4096)
  (:field "DEFAULT_ALL" "I" (:public :static :final) -1)
  (:field "DEFAULT_SOUND" "I" (:public :static :final) 1)
  (:field "DEFAULT_VIBRATE" "I" (:public :static :final) 2)
  (:field "DEFAULT_LIGHTS" "I" (:public :static :final) 4)
  (:field "STREAM_DEFAULT" "I" (:public :static :final) -1)
  (:field "COLOR_DEFAULT" "I" (:public :static :final) 0)
  (:field "PRIORITY_MIN" "I" (:public :static :final) -2)
  (:field "PRIORITY_LOW" "I" (:public :static :final) -1)
  (:field "PRIORITY_DEFAULT" "I" (:public :static :final) 0)
  (:field "PRIORITY_HIGH" "I" (:public :static :final) 1)
  (:field "PRIORITY_MAX" "I" (:public :static :final) 2)
  (:field "VISIBILITY_SECRET" "I" (:public :static :final) -1)
  (:field "VISIBILITY_PRIVATE" "I" (:public :static :final) 0)
  (:field "VISIBILITY_PUBLIC" "I" (:public :static :final) 1)
  (:field "BADGE_ICON_NONE" "I" (:public :static :final) 0)
  (:field "BADGE_ICON_SMALL" "I" (:public :static :final) 1)
  (:field "BADGE_ICON_LARGE" "I" (:public :static :final) 2)
  (:field "GROUP_ALERT_ALL" "I" (:public :static :final) 0)
  (:field "GROUP_ALERT_SUMMARY" "I" (:public :static :final) 1)
  (:field "GROUP_ALERT_CHILDREN" "I" (:public :static :final) 2)
  (:field "FOREGROUND_SERVICE_DEFAULT" "I" (:public :static :final) 0)
  (:field "FOREGROUND_SERVICE_IMMEDIATE" "I" (:public :static :final) 1)
  (:field "FOREGROUND_SERVICE_DEFERRED" "I" (:public :static :final) 2)
  (:field "CATEGORY_PROGRESS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "progress"))
  (:field "CATEGORY_SERVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "service"))
  (:field "EXTRA_TITLE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.title"))
  (:field "EXTRA_TITLE_BIG" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.title.big"))
  (:field "EXTRA_TEXT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.text"))
  (:field "EXTRA_SUB_TEXT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.subText"))
  (:field "EXTRA_INFO_TEXT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.infoText"))
  (:field "EXTRA_SUMMARY_TEXT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.summaryText"))
  (:field "EXTRA_BIG_TEXT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.bigText"))
  (:field "EXTRA_TEXT_LINES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.textLines"))
  (:field "EXTRA_PROGRESS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.progress"))
  (:field "EXTRA_PROGRESS_MAX" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.progressMax"))
  (:field "EXTRA_PROGRESS_INDETERMINATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.progressIndeterminate"))
  (:field "EXTRA_SHOW_WHEN" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.showWhen"))
  (:field "EXTRA_SHOW_CHRONOMETER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.showChronometer"))
  (:field "EXTRA_COLORIZED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.colorized"))
  (:field "EXTRA_PEOPLE_LIST" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.people.list"))
  (:field "EXTRA_REMOTE_INPUT_HISTORY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.remoteInputHistory"))
  (:field "EXTRA_TEMPLATE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.template"))
  (:field "EXTRA_PICTURE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.picture"))
  (:field "EXTRA_PICTURE_ICON" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.pictureIcon"))
  (:field "EXTRA_PICTURE_CONTENT_DESCRIPTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.pictureContentDescription"))
  (:field "EXTRA_SHOW_BIG_PICTURE_WHEN_COLLAPSED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.showBigPictureWhenCollapsed"))
  (:field "EXTRA_LARGE_ICON_BIG" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.largeIcon.big"))
  (:field "EXTRA_MEDIA_SESSION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.mediaSession"))
  (:field "EXTRA_COMPACT_ACTIONS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.compactActions"))
  (:field "EXTRA_MESSAGES" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.messages"))
  (:field "EXTRA_HISTORIC_MESSAGES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.messages.historic"))
  (:field "EXTRA_CONVERSATION_TITLE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.conversationTitle"))
  (:field "EXTRA_IS_GROUP_CONVERSATION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.isGroupConversation"))
  (:field "EXTRA_MESSAGING_PERSON" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.messagingUser"))
  (:field "AUDIO_ATTRIBUTES_DEFAULT" "Landroid/media/AudioAttributes;" (:public :static :final))
  (:field "flags" "I" (:public))
  (:field "icon" "I" (:public))
  (:field "iconLevel" "I" (:public))
  (:field "number" "I" (:public))
  (:field "defaults" "I" (:public))
  (:field "color" "I" (:public))
  (:field "priority" "I" (:public))
  (:field "visibility" "I" (:public))
  (:field "audioStreamType" "I" (:public))
  (:field "ledARGB" "I" (:public))
  (:field "ledOnMS" "I" (:public))
  (:field "ledOffMS" "I" (:public))
  (:field "when" "J" (:public))
  (:field "vibrate" "[J" (:public))
  (:field "tickerText" "Ljava/lang/CharSequence;" (:public))
  (:field "category" "Ljava/lang/String;" (:public))
  (:field "contentIntent" "Landroid/app/PendingIntent;" (:public))
  (:field "deleteIntent" "Landroid/app/PendingIntent;" (:public))
  (:field "fullScreenIntent" "Landroid/app/PendingIntent;" (:public))
  (:field "contentView" "Landroid/widget/RemoteViews;" (:public))
  (:field "bigContentView" "Landroid/widget/RemoteViews;" (:public))
  (:field "headsUpContentView" "Landroid/widget/RemoteViews;" (:public))
  (:field "largeIcon" "Landroid/graphics/Bitmap;" (:public))
  (:field "sound" "Landroid/net/Uri;" (:public))
  (:field "audioAttributes" "Landroid/media/AudioAttributes;" (:public))
  (:field "publicVersion" "Landroid/app/Notification;" (:public))
  (:field "actions" "[Landroid/app/Notification$Action;" (:public))
  (:field "extras" "Landroid/os/Bundle;" (:public))
  (:field "channelId" "Ljava/lang/String;" (:private))
  (:field "group" "Ljava/lang/String;" (:private))
  (:field "sortKey" "Ljava/lang/String;" (:private))
  (:field "shortcutId" "Ljava/lang/String;" (:private))
  (:field "settingsText" "Ljava/lang/CharSequence;" (:private))
  (:field "locusId" "Landroid/content/LocusId;" (:private))
  (:field "bubbleMetadata" "Landroid/app/Notification$BubbleMetadata;" (:private))
  (:field "smallIcon" "Landroid/graphics/drawable/Icon;" (:private))
  (:field "timeoutAfter" "J" (:private))
  (:field "badgeIconType" "I" (:private))
  (:field "groupAlertBehavior" "I" (:private))
  (:field "allowSystemGeneratedContextualActions" "Z" (:private))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "color" "I" (dex-sget :self "COLOR_DEFAULT" "I"))
    (java-set-field "priority" "I" (dex-sget :self "PRIORITY_DEFAULT" "I"))
    (java-set-field "visibility" "I" (dex-sget :self "VISIBILITY_PRIVATE" "I"))
    (java-set-field "audioStreamType" "I" (dex-sget :self "STREAM_DEFAULT" "I"))
    (java-set-field "when" "J" (dex-invoke-static "Ljava/lang/System;" "currentTimeMillis" "()J"))
    (java-set-field "audioAttributes" "Landroid/media/AudioAttributes;"
      (dex-sget-object :self "AUDIO_ATTRIBUTES_DEFAULT" "Landroid/media/AudioAttributes;"))
    (java-set-field "extras" "Landroid/os/Bundle;" (java-new "Landroid/os/Bundle;" "()V"))
    (java-set-field "badgeIconType" "I" (dex-sget :self "BADGE_ICON_NONE" "I"))
    (java-set-field "groupAlertBehavior" "I" (dex-sget :self "GROUP_ALERT_ALL" "I"))
    (java-set-field "allowSystemGeneratedContextualActions" "Z" 1))
  (:method "getChannelId" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "channelId" "Ljava/lang/String;")))
  (:method "getGroup" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "group" "Ljava/lang/String;")))
  (:method "getSortKey" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "sortKey" "Ljava/lang/String;")))
  (:method "getShortcutId" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "shortcutId" "Ljava/lang/String;")))
  (:method "getSettingsText" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "settingsText" "Ljava/lang/CharSequence;")))
  (:method "getLocusId" "()Landroid/content/LocusId;" () (:public)
    (java-return (java-field "locusId" "Landroid/content/LocusId;")))
  (:method "getBubbleMetadata" "()Landroid/app/Notification$BubbleMetadata;" () (:public)
    (java-return (java-field "bubbleMetadata" "Landroid/app/Notification$BubbleMetadata;")))
  (:method "getSmallIcon" "()Landroid/graphics/drawable/Icon;" () (:public)
    (java-return (java-field "smallIcon" "Landroid/graphics/drawable/Icon;")))
  (:method "getTimeoutAfter" "()J" () (:public) (java-return (java-field "timeoutAfter" "J")))
  (:method "getBadgeIconType" "()I" () (:public) (java-return (java-field "badgeIconType" "I")))
  (:method "getGroupAlertBehavior" "()I" () (:public) (java-return (java-field "groupAlertBehavior" "I")))
  (:method "getAllowSystemGeneratedContextualActions" "()Z" () (:public)
    (java-return (java-field "allowSystemGeneratedContextualActions" "Z")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out f) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "AUDIO_ATTRIBUTES_DEFAULT" "Landroid/media/AudioAttributes;"
      (dex-invoke-virtual
        (dex-invoke-virtual
          (dex-invoke-virtual (java-new "Landroid/media/AudioAttributes$Builder;" "()V")
            "Landroid/media/AudioAttributes$Builder;" "setContentType"
            "(I)Landroid/media/AudioAttributes$Builder;" 4) "Landroid/media/AudioAttributes$Builder;"
          "setUsage" "(I)Landroid/media/AudioAttributes$Builder;" 5) "Landroid/media/AudioAttributes$Builder;"
        "build" "()Landroid/media/AudioAttributes;"))
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/app/Notification$1;" "()V"))))
(java-class "Landroid/app/Notification$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/app/Notification.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/app/Notification;" (in) (:public)
    (java-return (dex-check-cast "Landroid/app/Notification;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/app/Notification;" (size) (:public)
    (java-return (dex-new-array "[Landroid/app/Notification;" size))))
(java-class "Landroid/app/Notification$Action;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static)
    :source "android/app/Notification.java" :outer "Landroid/app/Notification;")
  (:field "SEMANTIC_ACTION_NONE" "I" (:public :static :final) 0)
  (:field "SEMANTIC_ACTION_REPLY" "I" (:public :static :final) 1)
  (:field "SEMANTIC_ACTION_MARK_AS_READ" "I" (:public :static :final) 2)
  (:field "SEMANTIC_ACTION_MARK_AS_UNREAD" "I" (:public :static :final) 3)
  (:field "SEMANTIC_ACTION_DELETE" "I" (:public :static :final) 4)
  (:field "SEMANTIC_ACTION_ARCHIVE" "I" (:public :static :final) 5)
  (:field "SEMANTIC_ACTION_MUTE" "I" (:public :static :final) 6)
  (:field "SEMANTIC_ACTION_UNMUTE" "I" (:public :static :final) 7)
  (:field "SEMANTIC_ACTION_THUMBS_UP" "I" (:public :static :final) 8)
  (:field "SEMANTIC_ACTION_THUMBS_DOWN" "I" (:public :static :final) 9)
  (:field "SEMANTIC_ACTION_CALL" "I" (:public :static :final) 10)
  (:field "icon" "I" (:public))
  (:field "title" "Ljava/lang/CharSequence;" (:public))
  (:field "actionIntent" "Landroid/app/PendingIntent;" (:public))
  (:field "iconObject" "Landroid/graphics/drawable/Icon;" (:private))
  (:field "extras" "Landroid/os/Bundle;" (:private))
  (:field "remoteInputs" "[Landroid/app/RemoteInput;" (:private))
  (:field "allowGeneratedReplies" "Z" (:private))
  (:field "contextual" "Z" (:private))
  (:field "authenticationRequired" "Z" (:private))
  (:field "semanticAction" "I" (:private))
  (:method "<init>" "(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)V" (icon title intent)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V"
      (if (dex-if-nez icon)
        (dex-invoke-static "Landroid/graphics/drawable/Icon;" "createWithResource"
          "(Ljava/lang/String;I)Landroid/graphics/drawable/Icon;" (dex-const-string "") icon)
        0) title intent)
    (java-set-field "icon" "I" icon))
  (:method "<init>" "(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V"
      (icon title intent) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "allowGeneratedReplies" "Z" 1)
    (java-set-field "iconObject" "Landroid/graphics/drawable/Icon;" icon)
    (java-set-field "title" "Ljava/lang/CharSequence;" title)
    (java-set-field "actionIntent" "Landroid/app/PendingIntent;" intent)
    (java-set-field "extras" "Landroid/os/Bundle;" (java-new "Landroid/os/Bundle;" "()V")))
  (:method "getIcon" "()Landroid/graphics/drawable/Icon;" () (:public)
    (java-return (java-field "iconObject" "Landroid/graphics/drawable/Icon;")))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "getRemoteInputs" "()[Landroid/app/RemoteInput;" () (:public)
    (java-return (java-field "remoteInputs" "[Landroid/app/RemoteInput;")))
  (:method "getAllowGeneratedReplies" "()Z" () (:public)
    (java-return (java-field "allowGeneratedReplies" "Z")))
  (:method "getSemanticAction" "()I" () (:public) (java-return (java-field "semanticAction" "I")))
  (:method "isContextual" "()Z" () (:public) (java-return (java-field "contextual" "Z")))
  (:method "isAuthenticationRequired" "()Z" () (:public)
    (java-return (java-field "authenticationRequired" "Z")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out f) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/Notification$Action$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification$Action;")
  (:field "icon" "Landroid/graphics/drawable/Icon;" (:private :final))
  (:field "title" "Ljava/lang/CharSequence;" (:private :final))
  (:field "intent" "Landroid/app/PendingIntent;" (:private :final))
  (:field "extras" "Landroid/os/Bundle;" (:private :final))
  (:field "remoteInputs" "Ljava/util/ArrayList;" (:private :final))
  (:field "allowGeneratedReplies" "Z" (:private))
  (:field "contextual" "Z" (:private))
  (:field "authenticationRequired" "Z" (:private))
  (:field "semanticAction" "I" (:private))
  (:method "<init>" "(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V"
      (icon title intent) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "extras" "Landroid/os/Bundle;" (java-new "Landroid/os/Bundle;" "()V"))
    (java-set-field "remoteInputs" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "allowGeneratedReplies" "Z" 1)
    (java-set-field "icon" "Landroid/graphics/drawable/Icon;" icon)
    (java-set-field "title" "Ljava/lang/CharSequence;" title)
    (java-set-field "intent" "Landroid/app/PendingIntent;" intent))
  (:method "<init>" "(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)V" (icon title intent)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V"
      (if (dex-if-nez icon)
        (dex-invoke-static "Landroid/graphics/drawable/Icon;" "createWithResource"
          "(Ljava/lang/String;I)Landroid/graphics/drawable/Icon;" (dex-const-string "") icon)
        0) title intent))
  (:method "<init>" "(Landroid/app/Notification$Action;)V" (action) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V"
      (dex-iget-object action "Landroid/app/Notification$Action;" "iconObject"
        "Landroid/graphics/drawable/Icon;")
      (dex-iget-object action "Landroid/app/Notification$Action;" "title" "Ljava/lang/CharSequence;")
      (dex-iget-object action "Landroid/app/Notification$Action;" "actionIntent" "Landroid/app/PendingIntent;"))
    (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putAll"
      "(Landroid/os/Bundle;)V"
      (dex-iget-object action "Landroid/app/Notification$Action;" "extras" "Landroid/os/Bundle;"))
    (when (dex-if-nez (dex-iget-object action "Landroid/app/Notification$Action;" "remoteInputs"
                        "[Landroid/app/RemoteInput;"))
      (java-for-each (r "[Landroid/app/RemoteInput;"
                       (dex-iget-object action "Landroid/app/Notification$Action;" "remoteInputs"
                         "[Landroid/app/RemoteInput;"))
        (dex-invoke-virtual (java-field "remoteInputs" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
          "(Ljava/lang/Object;)Z" r)))
    (java-set-field "allowGeneratedReplies" "Z"
      (dex-iget-boolean action "Landroid/app/Notification$Action;" "allowGeneratedReplies" "Z"))
    (java-set-field "semanticAction" "I"
      (dex-iget action "Landroid/app/Notification$Action;" "semanticAction" "I"))
    (java-set-field "contextual" "Z"
      (dex-iget-boolean action "Landroid/app/Notification$Action;" "contextual" "Z"))
    (java-set-field "authenticationRequired" "Z"
      (dex-iget-boolean action "Landroid/app/Notification$Action;" "authenticationRequired" "Z")))
  (:method "addExtras" "(Landroid/os/Bundle;)Landroid/app/Notification$Action$Builder;" (extras) (:public)
    (when (dex-if-nez extras)
      (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putAll"
        "(Landroid/os/Bundle;)V" extras))
    (java-return this))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "addRemoteInput" "(Landroid/app/RemoteInput;)Landroid/app/Notification$Action$Builder;"
      (remote-input) (:public)
    (dex-invoke-virtual (java-field "remoteInputs" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" remote-input)
    (java-return this))
  (:method "setAllowGeneratedReplies" "(Z)Landroid/app/Notification$Action$Builder;" (allow-generated-replies)
      (:public)
    (java-set-field "allowGeneratedReplies" "Z" allow-generated-replies)
    (java-return this))
  (:method "setSemanticAction" "(I)Landroid/app/Notification$Action$Builder;" (semantic-action) (:public)
    (java-set-field "semanticAction" "I" semantic-action)
    (java-return this))
  (:method "setContextual" "(Z)Landroid/app/Notification$Action$Builder;" (is-contextual) (:public)
    (java-set-field "contextual" "Z" is-contextual)
    (java-return this))
  (:method "setAuthenticationRequired" "(Z)Landroid/app/Notification$Action$Builder;"
      (authentication-required) (:public)
    (java-set-field "authenticationRequired" "Z" authentication-required)
    (java-return this))
  (:method "build" "()Landroid/app/Notification$Action;" () (:public)
    (let ((a (java-new "Landroid/app/Notification$Action;"
               "(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V"
               (java-field "icon" "Landroid/graphics/drawable/Icon;")
               (java-field "title" "Ljava/lang/CharSequence;")
               (java-field "intent" "Landroid/app/PendingIntent;"))))
      (when (and
              (dex-if-nez (java-field "icon" "Landroid/graphics/drawable/Icon;"))
              (dex-if-eq
                (dex-invoke-virtual (java-field "icon" "Landroid/graphics/drawable/Icon;")
                  "Landroid/graphics/drawable/Icon;" "getType" "()I")
                (dex-sget "Landroid/graphics/drawable/Icon;" "TYPE_RESOURCE" "I")))
        (dex-iput a "Landroid/app/Notification$Action;" "icon" "I"
          (dex-invoke-virtual (java-field "icon" "Landroid/graphics/drawable/Icon;")
            "Landroid/graphics/drawable/Icon;" "getResId" "()I")))
      (dex-invoke-virtual
        (dex-iget-object a "Landroid/app/Notification$Action;" "extras" "Landroid/os/Bundle;")
        "Landroid/os/Bundle;" "putAll" "(Landroid/os/Bundle;)V" (java-field "extras" "Landroid/os/Bundle;"))
      (dex-iput-object a "Landroid/app/Notification$Action;" "remoteInputs" "[Landroid/app/RemoteInput;"
        (if (dex-if-nez (dex-invoke-virtual (java-field "remoteInputs" "Ljava/util/ArrayList;")
                          "Ljava/util/ArrayList;" "isEmpty" "()Z"))
          0
          (dex-check-cast "[Landroid/app/RemoteInput;"
            (dex-invoke-virtual (java-field "remoteInputs" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
              "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
              (dex-new-array "[Landroid/app/RemoteInput;" 0)))))
      (dex-iput-boolean a "Landroid/app/Notification$Action;" "allowGeneratedReplies" "Z"
        (java-field "allowGeneratedReplies" "Z"))
      (dex-iput a "Landroid/app/Notification$Action;" "semanticAction" "I" (java-field "semanticAction" "I"))
      (dex-iput-boolean a "Landroid/app/Notification$Action;" "contextual" "Z" (java-field "contextual" "Z"))
      (dex-iput-boolean a "Landroid/app/Notification$Action;" "authenticationRequired" "Z"
        (java-field "authenticationRequired" "Z"))
      (java-return a))))
(java-class "Landroid/app/Notification$BubbleMetadata;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static :final)
    :source "android/app/Notification.java" :outer "Landroid/app/Notification;")
  (:field "intent" "Landroid/app/PendingIntent;" (:private))
  (:field "deleteIntent" "Landroid/app/PendingIntent;" (:private))
  (:field "icon" "Landroid/graphics/drawable/Icon;" (:private))
  (:field "shortcutId" "Ljava/lang/String;" (:private))
  (:field "desiredHeight" "I" (:private))
  (:field "desiredHeightResId" "I" (:private))
  (:field "autoExpand" "Z" (:private))
  (:field "suppressNotification" "Z" (:private))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getIntent" "()Landroid/app/PendingIntent;" () (:public)
    (java-return (java-field "intent" "Landroid/app/PendingIntent;")))
  (:method "getDeleteIntent" "()Landroid/app/PendingIntent;" () (:public)
    (java-return (java-field "deleteIntent" "Landroid/app/PendingIntent;")))
  (:method "getIcon" "()Landroid/graphics/drawable/Icon;" () (:public)
    (java-return (java-field "icon" "Landroid/graphics/drawable/Icon;")))
  (:method "getShortcutId" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "shortcutId" "Ljava/lang/String;")))
  (:method "getDesiredHeight" "()I" () (:public) (java-return (java-field "desiredHeight" "I")))
  (:method "getDesiredHeightResId" "()I" () (:public) (java-return (java-field "desiredHeightResId" "I")))
  (:method "getAutoExpandBubble" "()Z" () (:public) (java-return (java-field "autoExpand" "Z")))
  (:method "isNotificationSuppressed" "()Z" () (:public)
    (java-return (java-field "suppressNotification" "Z")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out f) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/Notification$BubbleMetadata$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification$BubbleMetadata;")
  (:field "m" "Landroid/app/Notification$BubbleMetadata;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "m" "Landroid/app/Notification$BubbleMetadata;"
      (java-new "Landroid/app/Notification$BubbleMetadata;" "()V")))
  (:method "<init>" "(Ljava/lang/String;)V" (shortcut-id) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "m" "Landroid/app/Notification$BubbleMetadata;"
      (java-new "Landroid/app/Notification$BubbleMetadata;" "()V"))
    (let* ((%object-1 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput-object %object-1 "Landroid/app/Notification$BubbleMetadata;" "shortcutId" "Ljava/lang/String;"
        shortcut-id)))
  (:method "<init>" "(Landroid/app/PendingIntent;Landroid/graphics/drawable/Icon;)V" (intent icon)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "m" "Landroid/app/Notification$BubbleMetadata;"
      (java-new "Landroid/app/Notification$BubbleMetadata;" "()V"))
    (let* ((%object-1 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput-object %object-1 "Landroid/app/Notification$BubbleMetadata;" "intent"
        "Landroid/app/PendingIntent;" intent))
    (let* ((%object-2 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput-object %object-2 "Landroid/app/Notification$BubbleMetadata;" "icon"
        "Landroid/graphics/drawable/Icon;" icon)))
  (:method "setIntent" "(Landroid/app/PendingIntent;)Landroid/app/Notification$BubbleMetadata$Builder;"
      (intent) (:public)
    (let* ((%object-1 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput-object %object-1 "Landroid/app/Notification$BubbleMetadata;" "intent"
        "Landroid/app/PendingIntent;" intent))
    (java-return this))
  (:method "setIcon" "(Landroid/graphics/drawable/Icon;)Landroid/app/Notification$BubbleMetadata$Builder;"
      (icon) (:public)
    (let* ((%object-1 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput-object %object-1 "Landroid/app/Notification$BubbleMetadata;" "icon"
        "Landroid/graphics/drawable/Icon;" icon))
    (java-return this))
  (:method "setDeleteIntent" "(Landroid/app/PendingIntent;)Landroid/app/Notification$BubbleMetadata$Builder;"
      (delete-intent) (:public)
    (let* ((%object-1 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput-object %object-1 "Landroid/app/Notification$BubbleMetadata;" "deleteIntent"
        "Landroid/app/PendingIntent;" delete-intent))
    (java-return this))
  (:method "setDesiredHeight" "(I)Landroid/app/Notification$BubbleMetadata$Builder;" (height) (:public)
    (let* ((%object-1 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput %object-1 "Landroid/app/Notification$BubbleMetadata;" "desiredHeight" "I"
        (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" height 0)))
    (let* ((%object-2 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput %object-2 "Landroid/app/Notification$BubbleMetadata;" "desiredHeightResId" "I" 0))
    (java-return this))
  (:method "setDesiredHeightResId" "(I)Landroid/app/Notification$BubbleMetadata$Builder;" (height-res-id)
      (:public)
    (let* ((%object-1 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput %object-1 "Landroid/app/Notification$BubbleMetadata;" "desiredHeightResId" "I" height-res-id))
    (let* ((%object-2 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput %object-2 "Landroid/app/Notification$BubbleMetadata;" "desiredHeight" "I" 0))
    (java-return this))
  (:method "setAutoExpandBubble" "(Z)Landroid/app/Notification$BubbleMetadata$Builder;" (should-expand)
      (:public)
    (let* ((%object-1 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput-boolean %object-1 "Landroid/app/Notification$BubbleMetadata;" "autoExpand" "Z" should-expand))
    (java-return this))
  (:method "setSuppressNotification" "(Z)Landroid/app/Notification$BubbleMetadata$Builder;"
      (should-suppress-notif) (:public)
    (let* ((%object-1 (java-field "m" "Landroid/app/Notification$BubbleMetadata;")))
      (dex-iput-boolean %object-1 "Landroid/app/Notification$BubbleMetadata;" "suppressNotification" "Z"
        should-suppress-notif))
    (java-return this))
  (:method "build" "()Landroid/app/Notification$BubbleMetadata;" () (:public)
    (let ((b (java-new "Landroid/app/Notification$BubbleMetadata;" "()V")))
      (dex-iput-object b "Landroid/app/Notification$BubbleMetadata;" "intent" "Landroid/app/PendingIntent;"
        (dex-iget-object (java-field "m" "Landroid/app/Notification$BubbleMetadata;")
          "Landroid/app/Notification$BubbleMetadata;" "intent" "Landroid/app/PendingIntent;"))
      (dex-iput-object b "Landroid/app/Notification$BubbleMetadata;" "deleteIntent"
        "Landroid/app/PendingIntent;"
        (dex-iget-object (java-field "m" "Landroid/app/Notification$BubbleMetadata;")
          "Landroid/app/Notification$BubbleMetadata;" "deleteIntent" "Landroid/app/PendingIntent;"))
      (dex-iput-object b "Landroid/app/Notification$BubbleMetadata;" "icon" "Landroid/graphics/drawable/Icon;"
        (dex-iget-object (java-field "m" "Landroid/app/Notification$BubbleMetadata;")
          "Landroid/app/Notification$BubbleMetadata;" "icon" "Landroid/graphics/drawable/Icon;"))
      (dex-iput-object b "Landroid/app/Notification$BubbleMetadata;" "shortcutId" "Ljava/lang/String;"
        (dex-iget-object (java-field "m" "Landroid/app/Notification$BubbleMetadata;")
          "Landroid/app/Notification$BubbleMetadata;" "shortcutId" "Ljava/lang/String;"))
      (dex-iput b "Landroid/app/Notification$BubbleMetadata;" "desiredHeight" "I"
        (dex-iget (java-field "m" "Landroid/app/Notification$BubbleMetadata;")
          "Landroid/app/Notification$BubbleMetadata;" "desiredHeight" "I"))
      (dex-iput b "Landroid/app/Notification$BubbleMetadata;" "desiredHeightResId" "I"
        (dex-iget (java-field "m" "Landroid/app/Notification$BubbleMetadata;")
          "Landroid/app/Notification$BubbleMetadata;" "desiredHeightResId" "I"))
      (dex-iput-boolean b "Landroid/app/Notification$BubbleMetadata;" "autoExpand" "Z"
        (dex-iget-boolean (java-field "m" "Landroid/app/Notification$BubbleMetadata;")
          "Landroid/app/Notification$BubbleMetadata;" "autoExpand" "Z"))
      (dex-iput-boolean b "Landroid/app/Notification$BubbleMetadata;" "suppressNotification" "Z"
        (dex-iget-boolean (java-field "m" "Landroid/app/Notification$BubbleMetadata;")
          "Landroid/app/Notification$BubbleMetadata;" "suppressNotification" "Z"))
      (java-return b))))
(java-class "Landroid/app/Notification$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification;")
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "n" "Landroid/app/Notification;" (:private :final))
  (:field "actions" "Ljava/util/ArrayList;" (:private :final))
  (:field "people" "Ljava/util/ArrayList;" (:private :final))
  (:field "style" "Landroid/app/Notification$Style;" (:private))
  (:method "<init>" "(Landroid/content/Context;Ljava/lang/String;)V" (context channel-id)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/app/Notification;)V" context
      (java-new "Landroid/app/Notification;" "()V"))
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "channelId" "Ljava/lang/String;" channel-id)))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Ljava/lang/String;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/app/Notification;)V" (context n)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "actions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "people" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "context" "Landroid/content/Context;" context)
    (java-set-field "n" "Landroid/app/Notification;" n)
    (when (dex-if-nez (dex-iget-object n "Landroid/app/Notification;" "actions"
                        "[Landroid/app/Notification$Action;"))
      (java-for-each (a "[Landroid/app/Notification$Action;"
                       (dex-iget-object n "Landroid/app/Notification;" "actions"
                         "[Landroid/app/Notification$Action;"))
        (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
          "(Ljava/lang/Object;)Z" a))))
  (:method "recoverBuilder"
      "(Landroid/content/Context;Landroid/app/Notification;)Landroid/app/Notification$Builder;" (context n)
      (:public :static)
    (java-return (java-new :self "(Landroid/content/Context;Landroid/app/Notification;)V" context n)))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;"
                   "extras" "Landroid/os/Bundle;")))
  (:method "setExtras" "(Landroid/os/Bundle;)Landroid/app/Notification$Builder;" (extras) (:public)
    (when (dex-if-nez extras)
      (dex-invoke-virtual
        (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
          "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putAll" "(Landroid/os/Bundle;)V" extras))
    (java-return this))
  (:method "addExtras" "(Landroid/os/Bundle;)Landroid/app/Notification$Builder;" (extras) (:public)
    (java-return (dex-invoke-virtual this :self "setExtras"
                   "(Landroid/os/Bundle;)Landroid/app/Notification$Builder;" extras)))
  (:method "setChannelId" "(Ljava/lang/String;)Landroid/app/Notification$Builder;" (channel-id) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "channelId" "Ljava/lang/String;" channel-id))
    (java-return this))
  (:method "setSmallIcon" "(I)Landroid/app/Notification$Builder;" (icon) (:public)
    (java-return (dex-invoke-virtual this :self "setSmallIcon"
                   "(Landroid/graphics/drawable/Icon;)Landroid/app/Notification$Builder;"
                   (if (dex-if-nez icon)
                     (dex-invoke-static "Landroid/graphics/drawable/Icon;" "createWithResource"
                       "(Landroid/content/Context;I)Landroid/graphics/drawable/Icon;"
                       (java-field "context" "Landroid/content/Context;") icon)
                     0))))
  (:method "setSmallIcon" "(II)Landroid/app/Notification$Builder;" (icon level) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-1 "Landroid/app/Notification;" "iconLevel" "I" level))
    (java-return (dex-invoke-virtual this :self "setSmallIcon" "(I)Landroid/app/Notification$Builder;" icon)))
  (:method "setSmallIcon" "(Landroid/graphics/drawable/Icon;)Landroid/app/Notification$Builder;" (icon)
      (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "smallIcon" "Landroid/graphics/drawable/Icon;"
        icon))
    (let* ((%object-2 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-2 "Landroid/app/Notification;" "icon" "I"
        (if (and
              (dex-if-nez icon)
              (dex-if-eq (dex-invoke-virtual icon "Landroid/graphics/drawable/Icon;" "getType" "()I")
                (dex-sget "Landroid/graphics/drawable/Icon;" "TYPE_RESOURCE" "I")))
          (dex-invoke-virtual icon "Landroid/graphics/drawable/Icon;" "getResId" "()I")
          0)))
    (java-return this))
  (:method "setLargeIcon" "(Landroid/graphics/Bitmap;)Landroid/app/Notification$Builder;" (b) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "largeIcon" "Landroid/graphics/Bitmap;" b))
    (java-return this))
  (:method "setLargeIcon" "(Landroid/graphics/drawable/Icon;)Landroid/app/Notification$Builder;" (icon)
      (:public)
    (java-return this))
  (:method "setContentTitle" "(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;" (title) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putCharSequence"
      "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_TITLE" "Ljava/lang/String;") title)
    (java-return this))
  (:method "setContentText" "(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;" (text) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putCharSequence"
      "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_TEXT" "Ljava/lang/String;") text)
    (java-return this))
  (:method "setSubText" "(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;" (text) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putCharSequence"
      "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_SUB_TEXT" "Ljava/lang/String;") text)
    (java-return this))
  (:method "setContentInfo" "(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;" (info) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putCharSequence"
      "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_INFO_TEXT" "Ljava/lang/String;") info)
    (java-return this))
  (:method "setSettingsText" "(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;" (text) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "settingsText" "Ljava/lang/CharSequence;" text))
    (java-return this))
  (:method "setTicker" "(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;" (ticker) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "tickerText" "Ljava/lang/CharSequence;" ticker))
    (java-return this))
  (:method "setTicker"
      "(Ljava/lang/CharSequence;Landroid/widget/RemoteViews;)Landroid/app/Notification$Builder;"
      (ticker-text views) (:public)
    (java-return (dex-invoke-virtual this :self "setTicker"
                   "(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;" ticker-text)))
  (:method "setOngoing" "(Z)Landroid/app/Notification$Builder;" (ongoing) (:public)
    (java-return (dex-invoke-direct this :self "flag" "(IZ)Landroid/app/Notification$Builder;"
                   (dex-sget "Landroid/app/Notification;" "FLAG_ONGOING_EVENT" "I") ongoing)))
  (:method "setAutoCancel" "(Z)Landroid/app/Notification$Builder;" (auto-cancel) (:public)
    (java-return (dex-invoke-direct this :self "flag" "(IZ)Landroid/app/Notification$Builder;"
                   (dex-sget "Landroid/app/Notification;" "FLAG_AUTO_CANCEL" "I") auto-cancel)))
  (:method "setOnlyAlertOnce" "(Z)Landroid/app/Notification$Builder;" (only-alert-once) (:public)
    (java-return (dex-invoke-direct this :self "flag" "(IZ)Landroid/app/Notification$Builder;"
                   (dex-sget "Landroid/app/Notification;" "FLAG_ONLY_ALERT_ONCE" "I") only-alert-once)))
  (:method "setLocalOnly" "(Z)Landroid/app/Notification$Builder;" (local-only) (:public)
    (java-return (dex-invoke-direct this :self "flag" "(IZ)Landroid/app/Notification$Builder;"
                   (dex-sget "Landroid/app/Notification;" "FLAG_LOCAL_ONLY" "I") local-only)))
  (:method "setGroupSummary" "(Z)Landroid/app/Notification$Builder;" (is-group-summary) (:public)
    (java-return (dex-invoke-direct this :self "flag" "(IZ)Landroid/app/Notification$Builder;"
                   (dex-sget "Landroid/app/Notification;" "FLAG_GROUP_SUMMARY" "I") is-group-summary)))
  (:method "flag" "(IZ)Landroid/app/Notification$Builder;" (mask value) (:private)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-1 "Landroid/app/Notification;" "flags" "I"
        (if (dex-if-nez value)
          (dex-or-int
            (dex-iget (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "flags" "I")
            mask)
          (dex-and-int
            (dex-iget (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "flags" "I")
            (dex-not-int mask)))))
    (java-return this))
  (:method "setContentIntent" "(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;" (intent)
      (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "contentIntent" "Landroid/app/PendingIntent;"
        intent))
    (java-return this))
  (:method "setDeleteIntent" "(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;" (intent)
      (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "deleteIntent" "Landroid/app/PendingIntent;"
        intent))
    (java-return this))
  (:method "setFullScreenIntent" "(Landroid/app/PendingIntent;Z)Landroid/app/Notification$Builder;"
      (intent high-priority) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "fullScreenIntent" "Landroid/app/PendingIntent;"
        intent))
    (java-return (dex-invoke-direct this :self "flag" "(IZ)Landroid/app/Notification$Builder;"
                   (dex-sget "Landroid/app/Notification;" "FLAG_HIGH_PRIORITY" "I") high-priority)))
  (:method "setProgress" "(IIZ)Landroid/app/Notification$Builder;" (max progress indeterminate) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putInt" "(Ljava/lang/String;I)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_PROGRESS" "Ljava/lang/String;") progress)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putInt" "(Ljava/lang/String;I)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_PROGRESS_MAX" "Ljava/lang/String;") max)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putBoolean" "(Ljava/lang/String;Z)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_PROGRESS_INDETERMINATE" "Ljava/lang/String;")
      indeterminate)
    (java-return this))
  (:method "setCategory" "(Ljava/lang/String;)Landroid/app/Notification$Builder;" (category) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "category" "Ljava/lang/String;" category))
    (java-return this))
  (:method "addAction"
      "(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;"
      (icon title intent) (:public)
    (java-return (dex-invoke-virtual this :self "addAction"
                   "(Landroid/app/Notification$Action;)Landroid/app/Notification$Builder;"
                   (java-new "Landroid/app/Notification$Action;"
                     "(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)V" icon title intent))))
  (:method "addAction" "(Landroid/app/Notification$Action;)Landroid/app/Notification$Builder;" (action)
      (:public)
    (when (dex-if-nez action)
      (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" action))
    (java-return this))
  (:method "addPerson" "(Landroid/app/Person;)Landroid/app/Notification$Builder;" (person) (:public)
    (when (dex-if-nez person)
      (dex-invoke-virtual (java-field "people" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" person))
    (java-return this))
  (:method "addPerson" "(Ljava/lang/String;)Landroid/app/Notification$Builder;" (uri) (:public)
    (java-return (dex-invoke-virtual this :self "addPerson"
                   "(Landroid/app/Person;)Landroid/app/Notification$Builder;"
                   (dex-invoke-virtual
                     (dex-invoke-virtual (java-new "Landroid/app/Person$Builder;" "()V")
                       "Landroid/app/Person$Builder;" "setUri"
                       "(Ljava/lang/String;)Landroid/app/Person$Builder;" uri) "Landroid/app/Person$Builder;"
                     "build" "()Landroid/app/Person;"))))
  (:method "setStyle" "(Landroid/app/Notification$Style;)Landroid/app/Notification$Builder;" (style) (:public)
    (when (dex-if-ne (java-field "style" "Landroid/app/Notification$Style;") style)
      (progn
        (java-set-field "style" "Landroid/app/Notification$Style;" style)
        (when (dex-if-nez style)
          (dex-invoke-virtual style "Landroid/app/Notification$Style;" "setBuilder"
            "(Landroid/app/Notification$Builder;)V" this))))
    (java-return this))
  (:method "setWhen" "(J)Landroid/app/Notification$Builder;" (when) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-wide %object-1 "Landroid/app/Notification;" "when" "J" when))
    (java-return this))
  (:method "setShowWhen" "(Z)Landroid/app/Notification$Builder;" (show) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putBoolean" "(Ljava/lang/String;Z)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_SHOW_WHEN" "Ljava/lang/String;") show)
    (java-return this))
  (:method "setUsesChronometer" "(Z)Landroid/app/Notification$Builder;" (b) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putBoolean" "(Ljava/lang/String;Z)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_SHOW_CHRONOMETER" "Ljava/lang/String;") b)
    (java-return this))
  (:method "setNumber" "(I)Landroid/app/Notification$Builder;" (number) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-1 "Landroid/app/Notification;" "number" "I" number))
    (java-return this))
  (:method "setColor" "(I)Landroid/app/Notification$Builder;" (argb) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-1 "Landroid/app/Notification;" "color" "I" argb))
    (java-return this))
  (:method "setColorized" "(Z)Landroid/app/Notification$Builder;" (colorize) (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putBoolean" "(Ljava/lang/String;Z)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_COLORIZED" "Ljava/lang/String;") colorize)
    (java-return this))
  (:method "setDefaults" "(I)Landroid/app/Notification$Builder;" (defaults) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-1 "Landroid/app/Notification;" "defaults" "I" defaults))
    (java-return this))
  (:method "setPriority" "(I)Landroid/app/Notification$Builder;" (pri) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-1 "Landroid/app/Notification;" "priority" "I" pri))
    (java-return this))
  (:method "setVisibility" "(I)Landroid/app/Notification$Builder;" (visibility) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-1 "Landroid/app/Notification;" "visibility" "I" visibility))
    (java-return this))
  (:method "setPublicVersion" "(Landroid/app/Notification;)Landroid/app/Notification$Builder;" (n) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "publicVersion" "Landroid/app/Notification;" n))
    (java-return this))
  (:method "setSound" "(Landroid/net/Uri;)Landroid/app/Notification$Builder;" (sound) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "sound" "Landroid/net/Uri;" sound))
    (let* ((%object-2 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-2 "Landroid/app/Notification;" "audioAttributes"
        "Landroid/media/AudioAttributes;"
        (dex-sget-object "Landroid/app/Notification;" "AUDIO_ATTRIBUTES_DEFAULT"
          "Landroid/media/AudioAttributes;")))
    (java-return this))
  (:method "setSound" "(Landroid/net/Uri;Landroid/media/AudioAttributes;)Landroid/app/Notification$Builder;"
      (sound audio-attributes) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "sound" "Landroid/net/Uri;" sound))
    (let* ((%object-2 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-2 "Landroid/app/Notification;" "audioAttributes"
        "Landroid/media/AudioAttributes;" audio-attributes))
    (java-return this))
  (:method "setVibrate" "([J)Landroid/app/Notification$Builder;" (pattern) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "vibrate" "[J" pattern))
    (java-return this))
  (:method "setLights" "(III)Landroid/app/Notification$Builder;" (argb on-ms off-ms) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-1 "Landroid/app/Notification;" "ledARGB" "I" argb))
    (let* ((%object-2 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-2 "Landroid/app/Notification;" "ledOnMS" "I" on-ms))
    (let* ((%object-3 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-3 "Landroid/app/Notification;" "ledOffMS" "I" off-ms))
    (java-return (dex-invoke-direct this :self "flag" "(IZ)Landroid/app/Notification$Builder;"
                   (dex-sget "Landroid/app/Notification;" "FLAG_SHOW_LIGHTS" "I")
                   (b2i (or (or (dex-if-nez argb) (dex-if-nez on-ms)) (dex-if-nez off-ms))))))
  (:method "setGroup" "(Ljava/lang/String;)Landroid/app/Notification$Builder;" (group-key) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "group" "Ljava/lang/String;" group-key))
    (java-return this))
  (:method "setGroupAlertBehavior" "(I)Landroid/app/Notification$Builder;" (group-alert-behavior) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-1 "Landroid/app/Notification;" "groupAlertBehavior" "I" group-alert-behavior))
    (java-return this))
  (:method "setSortKey" "(Ljava/lang/String;)Landroid/app/Notification$Builder;" (sort-key) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "sortKey" "Ljava/lang/String;" sort-key))
    (java-return this))
  (:method "setShortcutId" "(Ljava/lang/String;)Landroid/app/Notification$Builder;" (shortcut-id) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "shortcutId" "Ljava/lang/String;" shortcut-id))
    (java-return this))
  (:method "setLocusId" "(Landroid/content/LocusId;)Landroid/app/Notification$Builder;" (locus-id) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "locusId" "Landroid/content/LocusId;" locus-id))
    (java-return this))
  (:method "setBubbleMetadata" "(Landroid/app/Notification$BubbleMetadata;)Landroid/app/Notification$Builder;"
      (data) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "bubbleMetadata"
        "Landroid/app/Notification$BubbleMetadata;" data))
    (java-return this))
  (:method "setBadgeIconType" "(I)Landroid/app/Notification$Builder;" (icon) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput %object-1 "Landroid/app/Notification;" "badgeIconType" "I" icon))
    (java-return this))
  (:method "setTimeoutAfter" "(J)Landroid/app/Notification$Builder;" (duration-ms) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-wide %object-1 "Landroid/app/Notification;" "timeoutAfter" "J" duration-ms))
    (java-return this))
  (:method "setForegroundServiceBehavior" "(I)Landroid/app/Notification$Builder;" (behavior) (:public)
    (java-return this))
  (:method "setAllowSystemGeneratedContextualActions" "(Z)Landroid/app/Notification$Builder;" (allowed)
      (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-boolean %object-1 "Landroid/app/Notification;" "allowSystemGeneratedContextualActions" "Z"
        allowed))
    (java-return this))
  (:method "setRemoteInputHistory" "([Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;" (text)
      (:public)
    (dex-invoke-virtual
      (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
        "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putCharSequenceArray"
      "(Ljava/lang/String;[Ljava/lang/CharSequence;)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_REMOTE_INPUT_HISTORY" "Ljava/lang/String;") text)
    (java-return this))
  (:method "setContent" "(Landroid/widget/RemoteViews;)Landroid/app/Notification$Builder;" (views) (:public)
    (java-return (dex-invoke-virtual this :self "setCustomContentView"
                   "(Landroid/widget/RemoteViews;)Landroid/app/Notification$Builder;" views)))
  (:method "setCustomContentView" "(Landroid/widget/RemoteViews;)Landroid/app/Notification$Builder;"
      (content-view) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "contentView" "Landroid/widget/RemoteViews;"
        content-view))
    (java-return this))
  (:method "setCustomBigContentView" "(Landroid/widget/RemoteViews;)Landroid/app/Notification$Builder;"
      (content-view) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "bigContentView" "Landroid/widget/RemoteViews;"
        content-view))
    (java-return this))
  (:method "setCustomHeadsUpContentView" "(Landroid/widget/RemoteViews;)Landroid/app/Notification$Builder;"
      (content-view) (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "headsUpContentView"
        "Landroid/widget/RemoteViews;" content-view))
    (java-return this))
  (:method "createContentView" "()Landroid/widget/RemoteViews;" () (:public)
    (java-return (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;"
                   "contentView" "Landroid/widget/RemoteViews;")))
  (:method "createBigContentView" "()Landroid/widget/RemoteViews;" () (:public)
    (java-return (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;"
                   "bigContentView" "Landroid/widget/RemoteViews;")))
  (:method "createHeadsUpContentView" "()Landroid/widget/RemoteViews;" () (:public)
    (java-return (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;"
                   "headsUpContentView" "Landroid/widget/RemoteViews;")))
  (:method "build" "()Landroid/app/Notification;" () (:public)
    (let* ((%object-1 (java-field "n" "Landroid/app/Notification;")))
      (dex-iput-object %object-1 "Landroid/app/Notification;" "actions" "[Landroid/app/Notification$Action;"
        (if (dex-if-nez (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;")
                          "Ljava/util/ArrayList;" "isEmpty" "()Z"))
          0
          (dex-check-cast "[Landroid/app/Notification$Action;"
            (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
              "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
              (dex-new-array "[Landroid/app/Notification$Action;" 0))))))
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "people" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "isEmpty" "()Z")))
      (dex-invoke-virtual
        (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
          "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putParcelableArrayList"
        "(Ljava/lang/String;Ljava/util/ArrayList;)V"
        (dex-sget-object "Landroid/app/Notification;" "EXTRA_PEOPLE_LIST" "Ljava/lang/String;")
        (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
          (java-field "people" "Ljava/util/ArrayList;"))))
    (when (dex-if-nez (java-field "style" "Landroid/app/Notification$Style;"))
      (progn
        (dex-invoke-virtual
          (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
            "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putString" "(Ljava/lang/String;Ljava/lang/String;)V"
          (dex-sget-object "Landroid/app/Notification;" "EXTRA_TEMPLATE" "Ljava/lang/String;")
          (dex-invoke-virtual
            (dex-invoke-virtual (java-field "style" "Landroid/app/Notification$Style;")
              "Landroid/app/Notification$Style;" "getClass" "()Ljava/lang/Class;") "Ljava/lang/Class;"
            "getName" "()Ljava/lang/String;"))
        (dex-invoke-virtual (java-field "style" "Landroid/app/Notification$Style;")
          "Landroid/app/Notification$Style;" "addExtras" "(Landroid/os/Bundle;)V"
          (dex-iget-object (java-field "n" "Landroid/app/Notification;") "Landroid/app/Notification;" "extras"
            "Landroid/os/Bundle;"))))
    (java-return (java-field "n" "Landroid/app/Notification;")))
  (:method "getNotification" "()Landroid/app/Notification;" () (:public)
    (java-return (dex-invoke-virtual this :self "build" "()Landroid/app/Notification;"))))
(java-class "Landroid/app/Notification$Style;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification;")
  (:field "mBuilder" "Landroid/app/Notification$Builder;" (:protected))
  (:field "bigContentTitle" "Ljava/lang/CharSequence;" (:private))
  (:field "summaryText" "Ljava/lang/CharSequence;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "internalSetBigContentTitle" "(Ljava/lang/CharSequence;)V" (title) (:protected)
    (java-set-field "bigContentTitle" "Ljava/lang/CharSequence;" title))
  (:method "internalSetSummaryText" "(Ljava/lang/CharSequence;)V" (cs) (:protected)
    (java-set-field "summaryText" "Ljava/lang/CharSequence;" cs))
  (:method "setBuilder" "(Landroid/app/Notification$Builder;)V" (builder) (:public)
    (when (dex-if-ne (java-field "mBuilder" "Landroid/app/Notification$Builder;") builder)
      (progn
        (java-set-field "mBuilder" "Landroid/app/Notification$Builder;" builder)
        (when (dex-if-nez builder)
          (dex-invoke-virtual builder "Landroid/app/Notification$Builder;" "setStyle"
            "(Landroid/app/Notification$Style;)Landroid/app/Notification$Builder;" this)))))
  (:method "checkBuilder" "()V" () (:protected)
    (when (dex-if-eqz (java-field "mBuilder" "Landroid/app/Notification$Builder;"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Style requires a valid Builder object")))))
  (:method "build" "()Landroid/app/Notification;" () (:public)
    (dex-invoke-virtual this :self "checkBuilder" "()V")
    (java-return (dex-invoke-virtual (java-field "mBuilder" "Landroid/app/Notification$Builder;")
                   "Landroid/app/Notification$Builder;" "build" "()Landroid/app/Notification;")))
  (:method "addExtras" "(Landroid/os/Bundle;)V" (extras) ()
    (when (dex-if-nez (java-field "bigContentTitle" "Ljava/lang/CharSequence;"))
      (dex-invoke-virtual extras "Landroid/os/Bundle;" "putCharSequence"
        "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
        (dex-sget-object "Landroid/app/Notification;" "EXTRA_TITLE_BIG" "Ljava/lang/String;")
        (java-field "bigContentTitle" "Ljava/lang/CharSequence;")))
    (when (dex-if-nez (java-field "summaryText" "Ljava/lang/CharSequence;"))
      (dex-invoke-virtual extras "Landroid/os/Bundle;" "putCharSequence"
        "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
        (dex-sget-object "Landroid/app/Notification;" "EXTRA_SUMMARY_TEXT" "Ljava/lang/String;")
        (java-field "summaryText" "Ljava/lang/CharSequence;")))))
(java-class "Landroid/app/Notification$BigTextStyle;"
  (:super "Landroid/app/Notification$Style;" :access (:public :static) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification;")
  (:field "bigText" "Ljava/lang/CharSequence;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$Style;" "<init>" "()V"))
  (:method "<init>" "(Landroid/app/Notification$Builder;)V" (builder) (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$Style;" "<init>" "()V")
    (dex-invoke-virtual this :self "setBuilder" "(Landroid/app/Notification$Builder;)V" builder))
  (:method "setBigContentTitle" "(Ljava/lang/CharSequence;)Landroid/app/Notification$BigTextStyle;" (title)
      (:public)
    (dex-invoke-virtual this :self "internalSetBigContentTitle" "(Ljava/lang/CharSequence;)V" title)
    (java-return this))
  (:method "setSummaryText" "(Ljava/lang/CharSequence;)Landroid/app/Notification$BigTextStyle;" (cs) (:public)
    (dex-invoke-virtual this :self "internalSetSummaryText" "(Ljava/lang/CharSequence;)V" cs)
    (java-return this))
  (:method "bigText" "(Ljava/lang/CharSequence;)Landroid/app/Notification$BigTextStyle;" (cs) (:public)
    (java-set-field "bigText" "Ljava/lang/CharSequence;" cs)
    (java-return this))
  (:method "addExtras" "(Landroid/os/Bundle;)V" (extras) ()
    (dex-invoke-super this "Landroid/app/Notification$Style;" "addExtras" "(Landroid/os/Bundle;)V" extras)
    (dex-invoke-virtual extras "Landroid/os/Bundle;" "putCharSequence"
      "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_BIG_TEXT" "Ljava/lang/String;")
      (java-field "bigText" "Ljava/lang/CharSequence;"))))
(java-class "Landroid/app/Notification$BigPictureStyle;"
  (:super "Landroid/app/Notification$Style;" :access (:public :static) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification;")
  (:field "picture" "Landroid/graphics/drawable/Icon;" (:private))
  (:field "contentDescription" "Ljava/lang/CharSequence;" (:private))
  (:field "showWhenCollapsed" "Z" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$Style;" "<init>" "()V"))
  (:method "<init>" "(Landroid/app/Notification$Builder;)V" (builder) (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$Style;" "<init>" "()V")
    (dex-invoke-virtual this :self "setBuilder" "(Landroid/app/Notification$Builder;)V" builder))
  (:method "setBigContentTitle" "(Ljava/lang/CharSequence;)Landroid/app/Notification$BigPictureStyle;" (title)
      (:public)
    (dex-invoke-virtual this :self "internalSetBigContentTitle" "(Ljava/lang/CharSequence;)V" title)
    (java-return this))
  (:method "setSummaryText" "(Ljava/lang/CharSequence;)Landroid/app/Notification$BigPictureStyle;" (cs)
      (:public)
    (dex-invoke-virtual this :self "internalSetSummaryText" "(Ljava/lang/CharSequence;)V" cs)
    (java-return this))
  (:method "setContentDescription" "(Ljava/lang/CharSequence;)Landroid/app/Notification$BigPictureStyle;"
      (content-description) (:public)
    (java-set-field "contentDescription" "Ljava/lang/CharSequence;" content-description)
    (java-return this))
  (:method "bigPicture" "(Landroid/graphics/Bitmap;)Landroid/app/Notification$BigPictureStyle;" (b) (:public)
    (java-set-field "picture" "Landroid/graphics/drawable/Icon;"
      (if (dex-if-nez b)
        (dex-invoke-static "Landroid/graphics/drawable/Icon;" "createWithBitmap"
          "(Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;" b)
        0))
    (java-return this))
  (:method "bigPicture" "(Landroid/graphics/drawable/Icon;)Landroid/app/Notification$BigPictureStyle;" (icon)
      (:public)
    (java-set-field "picture" "Landroid/graphics/drawable/Icon;" icon)
    (java-return this))
  (:method "bigLargeIcon" "(Landroid/graphics/Bitmap;)Landroid/app/Notification$BigPictureStyle;" (b)
      (:public)
    (java-return this))
  (:method "bigLargeIcon" "(Landroid/graphics/drawable/Icon;)Landroid/app/Notification$BigPictureStyle;"
      (icon) (:public)
    (java-return this))
  (:method "showBigPictureWhenCollapsed" "(Z)Landroid/app/Notification$BigPictureStyle;" (show) (:public)
    (java-set-field "showWhenCollapsed" "Z" show)
    (java-return this))
  (:method "addExtras" "(Landroid/os/Bundle;)V" (extras) ()
    (dex-invoke-super this "Landroid/app/Notification$Style;" "addExtras" "(Landroid/os/Bundle;)V" extras)
    (dex-invoke-virtual extras "Landroid/os/Bundle;" "putParcelable"
      "(Ljava/lang/String;Landroid/os/Parcelable;)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_PICTURE_ICON" "Ljava/lang/String;")
      (java-field "picture" "Landroid/graphics/drawable/Icon;"))
    (dex-invoke-virtual extras "Landroid/os/Bundle;" "putCharSequence"
      "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_PICTURE_CONTENT_DESCRIPTION" "Ljava/lang/String;")
      (java-field "contentDescription" "Ljava/lang/CharSequence;"))
    (dex-invoke-virtual extras "Landroid/os/Bundle;" "putBoolean" "(Ljava/lang/String;Z)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_SHOW_BIG_PICTURE_WHEN_COLLAPSED"
        "Ljava/lang/String;") (java-field "showWhenCollapsed" "Z"))))
(java-class "Landroid/app/Notification$InboxStyle;"
  (:super "Landroid/app/Notification$Style;" :access (:public :static) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification;")
  (:field "lines" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$Style;" "<init>" "()V")
    (java-set-field "lines" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "<init>" "(Landroid/app/Notification$Builder;)V" (builder) (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$Style;" "<init>" "()V")
    (java-set-field "lines" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-invoke-virtual this :self "setBuilder" "(Landroid/app/Notification$Builder;)V" builder))
  (:method "setBigContentTitle" "(Ljava/lang/CharSequence;)Landroid/app/Notification$InboxStyle;" (title)
      (:public)
    (dex-invoke-virtual this :self "internalSetBigContentTitle" "(Ljava/lang/CharSequence;)V" title)
    (java-return this))
  (:method "setSummaryText" "(Ljava/lang/CharSequence;)Landroid/app/Notification$InboxStyle;" (cs) (:public)
    (dex-invoke-virtual this :self "internalSetSummaryText" "(Ljava/lang/CharSequence;)V" cs)
    (java-return this))
  (:method "addLine" "(Ljava/lang/CharSequence;)Landroid/app/Notification$InboxStyle;" (cs) (:public)
    (dex-invoke-virtual (java-field "lines" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" cs)
    (java-return this))
  (:method "addExtras" "(Landroid/os/Bundle;)V" (extras) ()
    (dex-invoke-super this "Landroid/app/Notification$Style;" "addExtras" "(Landroid/os/Bundle;)V" extras)
    (dex-invoke-virtual extras "Landroid/os/Bundle;" "putCharSequenceArray"
      "(Ljava/lang/String;[Ljava/lang/CharSequence;)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_TEXT_LINES" "Ljava/lang/String;")
      (dex-check-cast "[Ljava/lang/CharSequence;"
        (dex-invoke-virtual (java-field "lines" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "toArray"
          "([Ljava/lang/Object;)[Ljava/lang/Object;" (dex-new-array "[Ljava/lang/CharSequence;" 0))))))
(java-class "Landroid/app/Notification$MediaStyle;"
  (:super "Landroid/app/Notification$Style;" :access (:public :static) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification;")
  (:field "token" "Landroid/media/session/MediaSession$Token;" (:private))
  (:field "compactActions" "[I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$Style;" "<init>" "()V"))
  (:method "<init>" "(Landroid/app/Notification$Builder;)V" (builder) (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$Style;" "<init>" "()V")
    (dex-invoke-virtual this :self "setBuilder" "(Landroid/app/Notification$Builder;)V" builder))
  (:method "setMediaSession"
      "(Landroid/media/session/MediaSession$Token;)Landroid/app/Notification$MediaStyle;" (token) (:public)
    (java-set-field "token" "Landroid/media/session/MediaSession$Token;" token)
    (java-return this))
  (:method "setShowActionsInCompactView" "([I)Landroid/app/Notification$MediaStyle;" (actions)
      (:public :varargs)
    (java-set-field "compactActions" "[I" actions)
    (java-return this))
  (:method "addExtras" "(Landroid/os/Bundle;)V" (extras) ()
    (dex-invoke-super this "Landroid/app/Notification$Style;" "addExtras" "(Landroid/os/Bundle;)V" extras)
    (when (dex-if-nez (java-field "token" "Landroid/media/session/MediaSession$Token;"))
      (dex-invoke-virtual extras "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object "Landroid/app/Notification;" "EXTRA_MEDIA_SESSION" "Ljava/lang/String;")
        (java-field "token" "Landroid/media/session/MediaSession$Token;")))
    (when (dex-if-nez (java-field "compactActions" "[I"))
      (dex-invoke-virtual extras "Landroid/os/Bundle;" "putIntArray" "(Ljava/lang/String;[I)V"
        (dex-sget-object "Landroid/app/Notification;" "EXTRA_COMPACT_ACTIONS" "Ljava/lang/String;")
        (java-field "compactActions" "[I")))))
(java-class "Landroid/app/Notification$DecoratedCustomViewStyle;"
  (:super "Landroid/app/Notification$Style;" :access (:public :static) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$Style;" "<init>" "()V")))
(java-class "Landroid/app/Notification$DecoratedMediaCustomViewStyle;"
  (:super "Landroid/app/Notification$MediaStyle;" :access (:public :static)
    :source "android/app/Notification.java" :outer "Landroid/app/Notification;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$MediaStyle;" "<init>" "()V")))
(java-class "Landroid/app/Notification$MessagingStyle;"
  (:super "Landroid/app/Notification$Style;" :access (:public :static) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification;")
  (:field "MAXIMUM_RETAINED_MESSAGES" "I" (:public :static :final) 25)
  (:field "user" "Landroid/app/Person;" (:private :final))
  (:field "messages" "Ljava/util/ArrayList;" (:private :final))
  (:field "historicMessages" "Ljava/util/ArrayList;" (:private :final))
  (:field "conversationTitle" "Ljava/lang/CharSequence;" (:private))
  (:field "groupConversation" "Z" (:private))
  (:method "<init>" "(Ljava/lang/CharSequence;)V" (user-display-name) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/app/Person;)V"
      (dex-invoke-virtual
        (dex-invoke-virtual (java-new "Landroid/app/Person$Builder;" "()V") "Landroid/app/Person$Builder;"
          "setName" "(Ljava/lang/CharSequence;)Landroid/app/Person$Builder;" user-display-name)
        "Landroid/app/Person$Builder;" "build" "()Landroid/app/Person;")))
  (:method "<init>" "(Landroid/app/Person;)V" (user) (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Notification$Style;" "<init>" "()V")
    (java-set-field "messages" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "historicMessages" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "user" "Landroid/app/Person;" user))
  (:method "getUser" "()Landroid/app/Person;" () (:public)
    (java-return (java-field "user" "Landroid/app/Person;")))
  (:method "getUserDisplayName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (java-field "user" "Landroid/app/Person;") "Landroid/app/Person;"
                   "getName" "()Ljava/lang/CharSequence;")))
  (:method "setConversationTitle" "(Ljava/lang/CharSequence;)Landroid/app/Notification$MessagingStyle;"
      (conversation-title) (:public)
    (java-set-field "conversationTitle" "Ljava/lang/CharSequence;" conversation-title)
    (java-return this))
  (:method "getConversationTitle" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "conversationTitle" "Ljava/lang/CharSequence;")))
  (:method "setGroupConversation" "(Z)Landroid/app/Notification$MessagingStyle;" (is-group-conversation)
      (:public)
    (java-set-field "groupConversation" "Z" is-group-conversation)
    (java-return this))
  (:method "isGroupConversation" "()Z" () (:public) (java-return (java-field "groupConversation" "Z")))
  (:method "addMessage"
      "(Ljava/lang/CharSequence;JLandroid/app/Person;)Landroid/app/Notification$MessagingStyle;"
      (text timestamp sender) (:public)
    (java-return (dex-invoke-virtual this :self "addMessage"
                   "(Landroid/app/Notification$MessagingStyle$Message;)Landroid/app/Notification$MessagingStyle;"
                   (java-new "Landroid/app/Notification$MessagingStyle$Message;"
                     "(Ljava/lang/CharSequence;JLandroid/app/Person;)V" text timestamp sender))))
  (:method "addMessage"
      "(Landroid/app/Notification$MessagingStyle$Message;)Landroid/app/Notification$MessagingStyle;" (message)
      (:public)
    (java-return (dex-invoke-direct this :self "add"
                   "(Ljava/util/ArrayList;Landroid/app/Notification$MessagingStyle$Message;)Landroid/app/Notification$MessagingStyle;"
                   (java-field "messages" "Ljava/util/ArrayList;") message)))
  (:method "addHistoricMessage"
      "(Landroid/app/Notification$MessagingStyle$Message;)Landroid/app/Notification$MessagingStyle;" (message)
      (:public)
    (java-return (dex-invoke-direct this :self "add"
                   "(Ljava/util/ArrayList;Landroid/app/Notification$MessagingStyle$Message;)Landroid/app/Notification$MessagingStyle;"
                   (java-field "historicMessages" "Ljava/util/ArrayList;") message)))
  (:method "getMessages" "()Ljava/util/List;" () (:public)
    (java-return (java-field "messages" "Ljava/util/ArrayList;")))
  (:method "getHistoricMessages" "()Ljava/util/List;" () (:public)
    (java-return (java-field "historicMessages" "Ljava/util/ArrayList;")))
  (:method "add"
      "(Ljava/util/ArrayList;Landroid/app/Notification$MessagingStyle$Message;)Landroid/app/Notification$MessagingStyle;"
      (list m) (:private)
    (dex-invoke-virtual list "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" m)
    (when (dex-if-gt (dex-invoke-virtual list "Ljava/util/ArrayList;" "size" "()I")
            (dex-sget :self "MAXIMUM_RETAINED_MESSAGES" "I"))
      (dex-check-cast "Landroid/app/Notification$MessagingStyle$Message;"
        (dex-invoke-virtual list "Ljava/util/ArrayList;" "remove" "(I)Ljava/lang/Object;" 0)))
    (java-return this))
  (:method "addExtras" "(Landroid/os/Bundle;)V" (extras) ()
    (dex-invoke-super this "Landroid/app/Notification$Style;" "addExtras" "(Landroid/os/Bundle;)V" extras)
    (dex-invoke-virtual extras "Landroid/os/Bundle;" "putParcelable"
      "(Ljava/lang/String;Landroid/os/Parcelable;)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_MESSAGING_PERSON" "Ljava/lang/String;")
      (java-field "user" "Landroid/app/Person;"))
    (when (dex-if-nez (java-field "conversationTitle" "Ljava/lang/CharSequence;"))
      (dex-invoke-virtual extras "Landroid/os/Bundle;" "putCharSequence"
        "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
        (dex-sget-object "Landroid/app/Notification;" "EXTRA_CONVERSATION_TITLE" "Ljava/lang/String;")
        (java-field "conversationTitle" "Ljava/lang/CharSequence;")))
    (dex-invoke-virtual extras "Landroid/os/Bundle;" "putBoolean" "(Ljava/lang/String;Z)V"
      (dex-sget-object "Landroid/app/Notification;" "EXTRA_IS_GROUP_CONVERSATION" "Ljava/lang/String;")
      (java-field "groupConversation" "Z"))))
(java-class "Landroid/app/Notification$MessagingStyle$Message;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/app/Notification.java"
    :outer "Landroid/app/Notification$MessagingStyle;")
  (:field "text" "Ljava/lang/CharSequence;" (:private :final))
  (:field "timestamp" "J" (:private :final))
  (:field "sender" "Landroid/app/Person;" (:private :final))
  (:field "extras" "Landroid/os/Bundle;" (:private :final))
  (:field "dataMimeType" "Ljava/lang/String;" (:private))
  (:field "dataUri" "Landroid/net/Uri;" (:private))
  (:method "<init>" "(Ljava/lang/CharSequence;JLandroid/app/Person;)V" (text timestamp sender)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "extras" "Landroid/os/Bundle;" (java-new "Landroid/os/Bundle;" "()V"))
    (java-set-field "text" "Ljava/lang/CharSequence;" text)
    (java-set-field "timestamp" "J" timestamp)
    (java-set-field "sender" "Landroid/app/Person;" sender))
  (:method "<init>" "(Ljava/lang/CharSequence;JLjava/lang/CharSequence;)V" (text timestamp sender)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/CharSequence;JLandroid/app/Person;)V" text timestamp
      (if (dex-if-nez sender)
        (dex-invoke-virtual
          (dex-invoke-virtual (java-new "Landroid/app/Person$Builder;" "()V") "Landroid/app/Person$Builder;"
            "setName" "(Ljava/lang/CharSequence;)Landroid/app/Person$Builder;" sender)
          "Landroid/app/Person$Builder;" "build" "()Landroid/app/Person;")
        0)))
  (:method "setData" "(Ljava/lang/String;Landroid/net/Uri;)Landroid/app/Notification$MessagingStyle$Message;"
      (data-mime-type data-uri) (:public)
    (java-set-field "dataMimeType" "Ljava/lang/String;" data-mime-type)
    (java-set-field "dataUri" "Landroid/net/Uri;" data-uri)
    (java-return this))
  (:method "getText" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "text" "Ljava/lang/CharSequence;")))
  (:method "getTimestamp" "()J" () (:public) (java-return (java-field "timestamp" "J")))
  (:method "getSenderPerson" "()Landroid/app/Person;" () (:public)
    (java-return (java-field "sender" "Landroid/app/Person;")))
  (:method "getSender" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (if (dex-if-nez (java-field "sender" "Landroid/app/Person;"))
                   (dex-invoke-virtual (java-field "sender" "Landroid/app/Person;") "Landroid/app/Person;"
                     "getName" "()Ljava/lang/CharSequence;")
                   0)))
  (:method "getDataMimeType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "dataMimeType" "Ljava/lang/String;")))
  (:method "getDataUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "dataUri" "Landroid/net/Uri;")))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;"))))
(java-class "Landroid/app/NotificationChannel;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/app/NotificationChannel.java")
  (:field "DEFAULT_CHANNEL_ID" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "miscellaneous"))
  (:field "DEFAULT_SOUND" "Landroid/net/Uri;" (:private :static :final))
  (:field "id" "Ljava/lang/String;" (:private :final))
  (:field "name" "Ljava/lang/CharSequence;" (:private))
  (:field "description" "Ljava/lang/String;" (:private))
  (:field "group" "Ljava/lang/String;" (:private))
  (:field "parentId" "Ljava/lang/String;" (:private))
  (:field "conversationId" "Ljava/lang/String;" (:private))
  (:field "importance" "I" (:private))
  (:field "lightColor" "I" (:private))
  (:field "lockscreenVisibility" "I" (:private))
  (:field "showBadge" "Z" (:private))
  (:field "lights" "Z" (:private))
  (:field "vibration" "Z" (:private))
  (:field "vibrationPattern" "[J" (:private))
  (:field "sound" "Landroid/net/Uri;" (:private))
  (:field "audioAttributes" "Landroid/media/AudioAttributes;" (:private))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/CharSequence;I)V" (id name importance)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "lockscreenVisibility" "I"
      (dex-sget "Landroid/app/NotificationManager;" "VISIBILITY_NO_OVERRIDE" "I"))
    (java-set-field "showBadge" "Z" 1)
    (java-set-field "sound" "Landroid/net/Uri;" (dex-sget-object :self "DEFAULT_SOUND" "Landroid/net/Uri;"))
    (java-set-field "audioAttributes" "Landroid/media/AudioAttributes;"
      (dex-sget-object "Landroid/app/Notification;" "AUDIO_ATTRIBUTES_DEFAULT"
        "Landroid/media/AudioAttributes;"))
    (java-set-field "id" "Ljava/lang/String;" id)
    (java-set-field "name" "Ljava/lang/CharSequence;" name)
    (java-set-field "importance" "I" importance))
  (:method "getId" "()Ljava/lang/String;" () (:public) (java-return (java-field "id" "Ljava/lang/String;")))
  (:method "getName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "name" "Ljava/lang/CharSequence;")))
  (:method "setName" "(Ljava/lang/CharSequence;)V" (name) (:public)
    (java-set-field "name" "Ljava/lang/CharSequence;" name))
  (:method "getImportance" "()I" () (:public) (java-return (java-field "importance" "I")))
  (:method "setImportance" "(I)V" (importance) (:public) (java-set-field "importance" "I" importance))
  (:method "getDescription" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "description" "Ljava/lang/String;")))
  (:method "setDescription" "(Ljava/lang/String;)V" (description) (:public)
    (java-set-field "description" "Ljava/lang/String;" description))
  (:method "getGroup" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "group" "Ljava/lang/String;")))
  (:method "setGroup" "(Ljava/lang/String;)V" (group-id) (:public)
    (java-set-field "group" "Ljava/lang/String;" group-id))
  (:method "canShowBadge" "()Z" () (:public) (java-return (java-field "showBadge" "Z")))
  (:method "setShowBadge" "(Z)V" (show-badge) (:public) (java-set-field "showBadge" "Z" show-badge))
  (:method "canBubble" "()Z" () (:public) (java-return 0))
  (:method "setAllowBubbles" "(Z)V" (allow-bubbles) (:public))
  (:method "canBypassDnd" "()Z" () (:public) (java-return 0))
  (:method "setBypassDnd" "(Z)V" (bypass-dnd) (:public))
  (:method "enableLights" "(Z)V" (lights) (:public) (java-set-field "lights" "Z" lights))
  (:method "shouldShowLights" "()Z" () (:public) (java-return (java-field "lights" "Z")))
  (:method "setLightColor" "(I)V" (argb) (:public) (java-set-field "lightColor" "I" argb))
  (:method "getLightColor" "()I" () (:public) (java-return (java-field "lightColor" "I")))
  (:method "enableVibration" "(Z)V" (vibration) (:public) (java-set-field "vibration" "Z" vibration))
  (:method "shouldVibrate" "()Z" () (:public) (java-return (java-field "vibration" "Z")))
  (:method "setVibrationPattern" "([J)V" (vibration-pattern) (:public)
    (java-set-field "vibration" "Z"
      (b2i (and (dex-if-nez vibration-pattern) (dex-if-gtz (dex-array-length vibration-pattern)))))
    (java-set-field "vibrationPattern" "[J" vibration-pattern))
  (:method "getVibrationPattern" "()[J" () (:public) (java-return (java-field "vibrationPattern" "[J")))
  (:method "setSound" "(Landroid/net/Uri;Landroid/media/AudioAttributes;)V" (sound audio-attributes) (:public)
    (java-set-field "sound" "Landroid/net/Uri;" sound)
    (java-set-field "audioAttributes" "Landroid/media/AudioAttributes;" audio-attributes))
  (:method "getSound" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "sound" "Landroid/net/Uri;")))
  (:method "getAudioAttributes" "()Landroid/media/AudioAttributes;" () (:public)
    (java-return (java-field "audioAttributes" "Landroid/media/AudioAttributes;")))
  (:method "setLockscreenVisibility" "(I)V" (lockscreen-visibility) (:public)
    (java-set-field "lockscreenVisibility" "I" lockscreen-visibility))
  (:method "getLockscreenVisibility" "()I" () (:public) (java-return (java-field "lockscreenVisibility" "I")))
  (:method "setConversationId" "(Ljava/lang/String;Ljava/lang/String;)V" (parent-channel-id conversation-id)
      (:public)
    (java-set-field "parentId" "Ljava/lang/String;" parent-channel-id)
    (java-set-field "conversationId" "Ljava/lang/String;" conversation-id))
  (:method "getParentChannelId" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "parentId" "Ljava/lang/String;")))
  (:method "getConversationId" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "conversationId" "Ljava/lang/String;")))
  (:method "isImportantConversation" "()Z" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out f) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "DEFAULT_SOUND" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-const-string "content://settings/system/notification_sound")))))
(java-class "Landroid/app/NotificationChannelGroup;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/app/NotificationChannelGroup.java")
  (:field "id" "Ljava/lang/String;" (:private :final))
  (:field "name" "Ljava/lang/CharSequence;" (:private :final))
  (:field "description" "Ljava/lang/String;" (:private))
  (:field "channels" "Ljava/util/ArrayList;" (:final))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/CharSequence;)V" (id name) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "channels" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "id" "Ljava/lang/String;" id)
    (java-set-field "name" "Ljava/lang/CharSequence;" name))
  (:method "getId" "()Ljava/lang/String;" () (:public) (java-return (java-field "id" "Ljava/lang/String;")))
  (:method "getName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "name" "Ljava/lang/CharSequence;")))
  (:method "getDescription" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "description" "Ljava/lang/String;")))
  (:method "setDescription" "(Ljava/lang/String;)V" (description) (:public)
    (java-set-field "description" "Ljava/lang/String;" description))
  (:method "getChannels" "()Ljava/util/List;" () (:public)
    (java-return (java-field "channels" "Ljava/util/ArrayList;")))
  (:method "isBlocked" "()Z" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out f) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/NotificationManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/NotificationManager.java")
  (:field "IMPORTANCE_UNSPECIFIED" "I" (:public :static :final) -1000)
  (:field "IMPORTANCE_NONE" "I" (:public :static :final) 0)
  (:field "IMPORTANCE_MIN" "I" (:public :static :final) 1)
  (:field "IMPORTANCE_LOW" "I" (:public :static :final) 2)
  (:field "IMPORTANCE_DEFAULT" "I" (:public :static :final) 3)
  (:field "IMPORTANCE_HIGH" "I" (:public :static :final) 4)
  (:field "IMPORTANCE_MAX" "I" (:public :static :final) 5)
  (:field "VISIBILITY_NO_OVERRIDE" "I" (:public :static :final) -1000)
  (:field "channels" "Ljava/util/HashMap;" (:private :final))
  (:field "groups" "Ljava/util/HashMap;" (:private :final))
  (:field "delegate" "Ljava/lang/String;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "channels" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "groups" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V")))
  (:method "notify" "(ILandroid/app/Notification;)V" (id notification) (:public))
  (:method "notify" "(Ljava/lang/String;ILandroid/app/Notification;)V" (tag id notification) (:public))
  (:method "cancel" "(I)V" (id) (:public))
  (:method "cancel" "(Ljava/lang/String;I)V" (tag id) (:public))
  (:method "cancelAll" "()V" () (:public))
  (:method "createNotificationChannel" "(Landroid/app/NotificationChannel;)V" (channel) (:public)
    (let ((%monitor-1 (java-field "channels" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-check-cast "Landroid/app/NotificationChannel;"
          (dex-invoke-virtual (java-field "channels" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
            (dex-invoke-virtual channel "Landroid/app/NotificationChannel;" "getId" "()Ljava/lang/String;")
            channel))
        (dex-monitor-exit %monitor-1))))
  (:method "createNotificationChannels" "(Ljava/util/List;)V" (list) (:public)
    (java-for-each (c "Ljava/util/List;" list :as "Landroid/app/NotificationChannel;")
      (dex-invoke-virtual this :self "createNotificationChannel" "(Landroid/app/NotificationChannel;)V" c)))
  (:method "getNotificationChannel" "(Ljava/lang/String;)Landroid/app/NotificationChannel;" (channel-id)
      (:public)
    (let ((%monitor-1 (java-field "channels" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-check-cast "Landroid/app/NotificationChannel;"
                       (dex-invoke-virtual (java-field "channels" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                         "get" "(Ljava/lang/Object;)Ljava/lang/Object;" channel-id)))
        (dex-monitor-exit %monitor-1))))
  (:method "getNotificationChannel" "(Ljava/lang/String;Ljava/lang/String;)Landroid/app/NotificationChannel;"
      (channel-id conversation-id) (:public)
    (let ((%monitor-1 (java-field "channels" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-for-each (c "Ljava/util/Collection;"
                           (dex-invoke-virtual (java-field "channels" "Ljava/util/HashMap;")
                             "Ljava/util/HashMap;" "values" "()Ljava/util/Collection;")
                           :as "Landroid/app/NotificationChannel;")
            (when (and
                    (and
                      (dex-if-nez (dex-invoke-virtual channel-id "Ljava/lang/String;" "equals"
                                    "(Ljava/lang/Object;)Z"
                                    (dex-invoke-virtual c "Landroid/app/NotificationChannel;"
                                      "getParentChannelId" "()Ljava/lang/String;")))
                      (dex-if-nez conversation-id))
                    (dex-if-nez (dex-invoke-virtual conversation-id "Ljava/lang/String;" "equals"
                                  "(Ljava/lang/Object;)Z"
                                  (dex-invoke-virtual c "Landroid/app/NotificationChannel;"
                                    "getConversationId" "()Ljava/lang/String;"))))
              (java-return c)))
          (java-return (dex-check-cast "Landroid/app/NotificationChannel;"
                         (dex-invoke-virtual (java-field "channels" "Ljava/util/HashMap;")
                           "Ljava/util/HashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" channel-id))))
        (dex-monitor-exit %monitor-1))))
  (:method "getNotificationChannels" "()Ljava/util/List;" () (:public)
    (let ((%monitor-1 (java-field "channels" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                       (dex-invoke-virtual (java-field "channels" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                         "values" "()Ljava/util/Collection;")))
        (dex-monitor-exit %monitor-1))))
  (:method "deleteNotificationChannel" "(Ljava/lang/String;)V" (channel-id) (:public)
    (let ((%monitor-1 (java-field "channels" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-check-cast "Landroid/app/NotificationChannel;"
          (dex-invoke-virtual (java-field "channels" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "remove"
            "(Ljava/lang/Object;)Ljava/lang/Object;" channel-id))
        (dex-monitor-exit %monitor-1))))
  (:method "createNotificationChannelGroup" "(Landroid/app/NotificationChannelGroup;)V" (group) (:public)
    (let ((%monitor-1 (java-field "channels" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-check-cast "Landroid/app/NotificationChannelGroup;"
          (dex-invoke-virtual (java-field "groups" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
            "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
            (dex-invoke-virtual group "Landroid/app/NotificationChannelGroup;" "getId" "()Ljava/lang/String;")
            group))
        (dex-monitor-exit %monitor-1))))
  (:method "createNotificationChannelGroups" "(Ljava/util/List;)V" (list) (:public)
    (java-for-each (g "Ljava/util/List;" list :as "Landroid/app/NotificationChannelGroup;")
      (dex-invoke-virtual this :self "createNotificationChannelGroup"
        "(Landroid/app/NotificationChannelGroup;)V" g)))
  (:method "deleteNotificationChannelGroup" "(Ljava/lang/String;)V" (group-id) (:public)
    (let ((%monitor-1 (java-field "channels" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (dex-check-cast "Landroid/app/NotificationChannelGroup;"
            (dex-invoke-virtual (java-field "groups" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "remove"
              "(Ljava/lang/Object;)Ljava/lang/Object;" group-id))
          (dex-invoke-interface
            (dex-invoke-virtual (java-field "channels" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "values"
              "()Ljava/util/Collection;") "Ljava/util/Collection;" "removeIf"
            "(Ljava/util/function/Predicate;)Z"
            (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
              (:invoke-static :self "lambda$deleteNotificationChannelGroup$0"
                "(Ljava/lang/String;Landroid/app/NotificationChannel;)Z") group-id)))
        (dex-monitor-exit %monitor-1))))
  (:method "getNotificationChannelGroup" "(Ljava/lang/String;)Landroid/app/NotificationChannelGroup;"
      (channel-group-id) (:public)
    (let ((%monitor-1 (java-field "channels" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-invoke-direct this :self "filled"
                       "(Landroid/app/NotificationChannelGroup;)Landroid/app/NotificationChannelGroup;"
                       (dex-check-cast "Landroid/app/NotificationChannelGroup;"
                         (dex-invoke-virtual (java-field "groups" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                           "get" "(Ljava/lang/Object;)Ljava/lang/Object;" channel-group-id))))
        (dex-monitor-exit %monitor-1))))
  (:method "getNotificationChannelGroups" "()Ljava/util/List;" () (:public)
    (let ((%monitor-1 (java-field "channels" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let ((list (java-new "Ljava/util/ArrayList;" "()V")))
          (java-for-each (g "Ljava/util/Collection;"
                           (dex-invoke-virtual (java-field "groups" "Ljava/util/HashMap;")
                             "Ljava/util/HashMap;" "values" "()Ljava/util/Collection;")
                           :as "Landroid/app/NotificationChannelGroup;")
            (dex-invoke-virtual list "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
              (dex-invoke-direct this :self "filled"
                "(Landroid/app/NotificationChannelGroup;)Landroid/app/NotificationChannelGroup;" g)))
          (java-return list))
        (dex-monitor-exit %monitor-1))))
  (:method "filled" "(Landroid/app/NotificationChannelGroup;)Landroid/app/NotificationChannelGroup;" (g)
      (:private)
    (when (dex-if-eqz g) (java-return 0))
    (let ((copy (java-new "Landroid/app/NotificationChannelGroup;"
                  "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
                  (dex-invoke-virtual g "Landroid/app/NotificationChannelGroup;" "getId"
                    "()Ljava/lang/String;")
                  (dex-invoke-virtual g "Landroid/app/NotificationChannelGroup;" "getName"
                    "()Ljava/lang/CharSequence;"))))
      (dex-invoke-virtual copy "Landroid/app/NotificationChannelGroup;" "setDescription"
        "(Ljava/lang/String;)V"
        (dex-invoke-virtual g "Landroid/app/NotificationChannelGroup;" "getDescription" "()Ljava/lang/String;"))
      (java-for-each (c "Ljava/util/Collection;"
                       (dex-invoke-virtual (java-field "channels" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
                         "values" "()Ljava/util/Collection;") :as "Landroid/app/NotificationChannel;")
        (when (dex-if-nez (dex-invoke-virtual
                            (dex-invoke-virtual g "Landroid/app/NotificationChannelGroup;" "getId"
                              "()Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                            (dex-invoke-virtual c "Landroid/app/NotificationChannel;" "getGroup"
                              "()Ljava/lang/String;")))
          (dex-invoke-virtual
            (dex-iget-object copy "Landroid/app/NotificationChannelGroup;" "channels" "Ljava/util/ArrayList;")
            "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" c)))
      (java-return copy)))
  (:method "areNotificationsEnabled" "()Z" () (:public) (java-return 1))
  (:method "getImportance" "()I" () (:public) (java-return (dex-sget :self "IMPORTANCE_UNSPECIFIED" "I")))
  (:method "setNotificationDelegate" "(Ljava/lang/String;)V" (delegate) (:public)
    (java-set-field "delegate" "Ljava/lang/String;" delegate))
  (:method "getNotificationDelegate" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "delegate" "Ljava/lang/String;")))
  (:method "getActiveNotifications" "()[Landroid/service/notification/StatusBarNotification;" () (:public)
    (java-return (dex-new-array "[Landroid/service/notification/StatusBarNotification;" 0)))
  (:method "lambda$deleteNotificationChannelGroup$0" "(Ljava/lang/String;Landroid/app/NotificationChannel;)Z"
      (group-id c) (:private :static :synthetic)
    (java-return (dex-invoke-virtual group-id "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                   (dex-invoke-virtual c "Landroid/app/NotificationChannel;" "getGroup" "()Ljava/lang/String;")))))
(java-class "Landroid/app/PendingIntent;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/app/PendingIntent.java")
  (:field "FLAG_ONE_SHOT" "I" (:public :static :final) 1073741824)
  (:field "FLAG_NO_CREATE" "I" (:public :static :final) 536870912)
  (:field "FLAG_CANCEL_CURRENT" "I" (:public :static :final) 268435456)
  (:field "FLAG_UPDATE_CURRENT" "I" (:public :static :final) 134217728)
  (:field "FLAG_IMMUTABLE" "I" (:public :static :final) 67108864)
  (:field "FLAG_MUTABLE" "I" (:public :static :final) 33554432)
  (:field "FLAG_ALLOW_UNSAFE_IMPLICIT_INTENT" "I" (:public :static :final) 16777216)
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "intent" "Landroid/content/Intent;" (:private :final))
  (:field "kind" "I" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/content/Context;Landroid/content/Intent;I)V" (context intent kind)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "context" "Landroid/content/Context;" context)
    (java-set-field "intent" "Landroid/content/Intent;"
      (java-new "Landroid/content/Intent;" "(Landroid/content/Intent;)V" intent))
    (java-set-field "kind" "I" kind))
  (:method "getActivity" "(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;"
      (context request-code intent flags) (:public :static)
    (java-return (java-new :self "(Landroid/content/Context;Landroid/content/Intent;I)V" context intent 1)))
  (:method "getActivity"
      "(Landroid/content/Context;ILandroid/content/Intent;ILandroid/os/Bundle;)Landroid/app/PendingIntent;"
      (context request-code intent flags options) (:public :static)
    (java-return (java-new :self "(Landroid/content/Context;Landroid/content/Intent;I)V" context intent 1)))
  (:method "getActivities" "(Landroid/content/Context;I[Landroid/content/Intent;I)Landroid/app/PendingIntent;"
      (context request-code intents flags) (:public :static)
    (java-return (java-new :self "(Landroid/content/Context;Landroid/content/Intent;I)V" context
                   (dex-aget-object intents (dex-sub-int (dex-array-length intents) 1)) 1)))
  (:method "getActivities"
      "(Landroid/content/Context;I[Landroid/content/Intent;ILandroid/os/Bundle;)Landroid/app/PendingIntent;"
      (context request-code intents flags options) (:public :static)
    (java-return (dex-invoke-static :self "getActivities"
                   "(Landroid/content/Context;I[Landroid/content/Intent;I)Landroid/app/PendingIntent;" context
                   request-code intents flags)))
  (:method "getBroadcast" "(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;"
      (context request-code intent flags) (:public :static)
    (java-return (java-new :self "(Landroid/content/Context;Landroid/content/Intent;I)V" context intent 2)))
  (:method "getService" "(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;"
      (context request-code intent flags) (:public :static)
    (java-return (java-new :self "(Landroid/content/Context;Landroid/content/Intent;I)V" context intent 3)))
  (:method "getForegroundService"
      "(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;"
      (context request-code intent flags) (:public :static)
    (java-return (java-new :self "(Landroid/content/Context;Landroid/content/Intent;I)V" context intent 3)))
  (:method "send" "()V" () (:public) (dex-invoke-virtual this :self "sendQuietly" "()V"))
  (:method "send" "(I)V" (code) (:public) (dex-invoke-virtual this :self "sendQuietly" "()V"))
  (:method "send" "(Landroid/content/Context;ILandroid/content/Intent;)V" (context code intent) (:public)
    (dex-invoke-virtual this :self "sendQuietly" "()V"))
  (:method "sendQuietly" "()V" () ()
    (block break-1
      (let ((%switch-2 (java-field "kind" "I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((1) case-3) ((2) case-4) (:default case-5))
          case-3
          (dex-invoke-virtual (java-field "context" "Landroid/content/Context;") "Landroid/content/Context;"
            "startActivity" "(Landroid/content/Intent;)V"
            (dex-invoke-virtual
              (java-new "Landroid/content/Intent;" "(Landroid/content/Intent;)V"
                (java-field "intent" "Landroid/content/Intent;")) "Landroid/content/Intent;" "addFlags"
              "(I)Landroid/content/Intent;" (dex-sget "Landroid/content/Intent;" "FLAG_ACTIVITY_NEW_TASK" "I")))
          (return-from break-1)
          case-4
          (dex-invoke-virtual (java-field "context" "Landroid/content/Context;") "Landroid/content/Context;"
            "sendBroadcast" "(Landroid/content/Intent;)V" (java-field "intent" "Landroid/content/Intent;"))
          (return-from break-1)
          case-5
          (dex-invoke-virtual (java-field "context" "Landroid/content/Context;") "Landroid/content/Context;"
            "startService" "(Landroid/content/Intent;)Landroid/content/ComponentName;"
            (java-field "intent" "Landroid/content/Intent;"))
          (return-from break-1)))))
  (:method "cancel" "()V" () (:public))
  (:method "getCreatorPackage" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getPackageName" "()Ljava/lang/String;")))
  (:method "getTargetPackage" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                   "Landroid/content/Context;" "getPackageName" "()Ljava/lang/String;")))
  (:method "getCreatorUid" "()I" () (:public)
    (java-return (dex-invoke-static "Landroid/os/Process;" "myUid" "()I")))
  (:method "getIntentSender" "()Landroid/content/IntentSender;" () (:public)
    (java-return (java-new "Landroid/content/IntentSender;" "()V")))
  (:method "isImmutable" "()Z" () (:public) (java-return 1))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((p 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance p :self o)
                              (dex-if-eq (dex-iget p :self "kind" "I") (java-field "kind" "I")))
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-iget-object p :self "intent" "Landroid/content/Intent;")
                                          "Landroid/content/Intent;" "filterEquals"
                                          "(Landroid/content/Intent;)Z"
                                          (java-field "intent" "Landroid/content/Intent;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-mul-int
                     (dex-invoke-virtual (java-field "intent" "Landroid/content/Intent;")
                       "Landroid/content/Intent;" "filterHashCode" "()I") 4) (java-field "kind" "I"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "writePendingIntentOrNullToParcel" "(Landroid/app/PendingIntent;Landroid/os/Parcel;)V" (sender out)
      (:public :static)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" sender))
  (:method "readPendingIntentOrNullFromParcel" "(Landroid/os/Parcel;)Landroid/app/PendingIntent;" (in)
      (:public :static)
    (java-return (dex-check-cast
                   :self (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                           "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/app/PendingIntent$1;" "()V"))))
(java-class "Landroid/app/PendingIntent$CanceledException;"
  (:super "Landroid/util/AndroidException;" :access (:public :static) :source "android/app/PendingIntent.java"
    :outer "Landroid/app/PendingIntent;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V" name)))
(java-class "Landroid/app/PendingIntent$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/app/PendingIntent.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/app/PendingIntent;" (in) (:public)
    (java-return (dex-check-cast "Landroid/app/PendingIntent;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/app/PendingIntent;" (size) (:public)
    (java-return (dex-new-array "[Landroid/app/PendingIntent;" size))))
(java-class "Landroid/app/Person;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/app/Person.java")
  (:field "name" "Ljava/lang/CharSequence;" (:private :final))
  (:field "icon" "Landroid/graphics/drawable/Icon;" (:private :final))
  (:field "uri" "Ljava/lang/String;" (:private :final))
  (:field "key" "Ljava/lang/String;" (:private :final))
  (:field "bot" "Z" (:private :final))
  (:field "important" "Z" (:private :final))
  (:method "<init>" "(Landroid/app/Person$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "name" "Ljava/lang/CharSequence;"
      (dex-iget-object b "Landroid/app/Person$Builder;" "name" "Ljava/lang/CharSequence;"))
    (java-set-field "icon" "Landroid/graphics/drawable/Icon;"
      (dex-iget-object b "Landroid/app/Person$Builder;" "icon" "Landroid/graphics/drawable/Icon;"))
    (java-set-field "uri" "Ljava/lang/String;"
      (dex-iget-object b "Landroid/app/Person$Builder;" "uri" "Ljava/lang/String;"))
    (java-set-field "key" "Ljava/lang/String;"
      (dex-iget-object b "Landroid/app/Person$Builder;" "key" "Ljava/lang/String;"))
    (java-set-field "bot" "Z" (dex-iget-boolean b "Landroid/app/Person$Builder;" "bot" "Z"))
    (java-set-field "important" "Z" (dex-iget-boolean b "Landroid/app/Person$Builder;" "important" "Z")))
  (:method "toBuilder" "()Landroid/app/Person$Builder;" () (:public)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual
                           (dex-invoke-virtual (java-new "Landroid/app/Person$Builder;" "()V")
                             "Landroid/app/Person$Builder;" "setName"
                             "(Ljava/lang/CharSequence;)Landroid/app/Person$Builder;"
                             (java-field "name" "Ljava/lang/CharSequence;")) "Landroid/app/Person$Builder;"
                           "setIcon" "(Landroid/graphics/drawable/Icon;)Landroid/app/Person$Builder;"
                           (java-field "icon" "Landroid/graphics/drawable/Icon;"))
                         "Landroid/app/Person$Builder;" "setUri"
                         "(Ljava/lang/String;)Landroid/app/Person$Builder;"
                         (java-field "uri" "Ljava/lang/String;")) "Landroid/app/Person$Builder;" "setKey"
                       "(Ljava/lang/String;)Landroid/app/Person$Builder;"
                       (java-field "key" "Ljava/lang/String;")) "Landroid/app/Person$Builder;" "setBot"
                     "(Z)Landroid/app/Person$Builder;" (java-field "bot" "Z")) "Landroid/app/Person$Builder;"
                   "setImportant" "(Z)Landroid/app/Person$Builder;" (java-field "important" "Z"))))
  (:method "getName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "name" "Ljava/lang/CharSequence;")))
  (:method "getIcon" "()Landroid/graphics/drawable/Icon;" () (:public)
    (java-return (java-field "icon" "Landroid/graphics/drawable/Icon;")))
  (:method "getUri" "()Ljava/lang/String;" () (:public) (java-return (java-field "uri" "Ljava/lang/String;")))
  (:method "getKey" "()Ljava/lang/String;" () (:public) (java-return (java-field "key" "Ljava/lang/String;")))
  (:method "isBot" "()Z" () (:public) (java-return (java-field "bot" "Z")))
  (:method "isImportant" "()Z" () (:public) (java-return (java-field "important" "Z")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/Person$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/Person.java"
    :outer "Landroid/app/Person;")
  (:field "name" "Ljava/lang/CharSequence;" (:private))
  (:field "icon" "Landroid/graphics/drawable/Icon;" (:private))
  (:field "uri" "Ljava/lang/String;" (:private))
  (:field "key" "Ljava/lang/String;" (:private))
  (:field "bot" "Z" (:private))
  (:field "important" "Z" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setName" "(Ljava/lang/CharSequence;)Landroid/app/Person$Builder;" (name) (:public)
    (java-set-field "name" "Ljava/lang/CharSequence;" name)
    (java-return this))
  (:method "setIcon" "(Landroid/graphics/drawable/Icon;)Landroid/app/Person$Builder;" (icon) (:public)
    (java-set-field "icon" "Landroid/graphics/drawable/Icon;" icon)
    (java-return this))
  (:method "setUri" "(Ljava/lang/String;)Landroid/app/Person$Builder;" (uri) (:public)
    (java-set-field "uri" "Ljava/lang/String;" uri)
    (java-return this))
  (:method "setKey" "(Ljava/lang/String;)Landroid/app/Person$Builder;" (key) (:public)
    (java-set-field "key" "Ljava/lang/String;" key)
    (java-return this))
  (:method "setImportant" "(Z)Landroid/app/Person$Builder;" (important) (:public)
    (java-set-field "important" "Z" important)
    (java-return this))
  (:method "setBot" "(Z)Landroid/app/Person$Builder;" (bot) (:public)
    (java-set-field "bot" "Z" bot)
    (java-return this))
  (:method "build" "()Landroid/app/Person;" () (:public)
    (java-return (java-new "Landroid/app/Person;" "(Landroid/app/Person$Builder;)V" this))))
(java-class "Landroid/app/PictureInPictureParams;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/app/PictureInPictureParams.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/app/PictureInPictureParams$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/PictureInPictureParams.java"
    :outer "Landroid/app/PictureInPictureParams;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setAspectRatio" "(Landroid/util/Rational;)Landroid/app/PictureInPictureParams$Builder;"
      (aspect-ratio) (:public)
    (java-return this))
  (:method "setSourceRectHint" "(Landroid/graphics/Rect;)Landroid/app/PictureInPictureParams$Builder;"
      (launch-bounds) (:public)
    (java-return this))
  (:method "setAutoEnterEnabled" "(Z)Landroid/app/PictureInPictureParams$Builder;" (auto-enter-enabled)
      (:public)
    (java-return this))
  (:method "build" "()Landroid/app/PictureInPictureParams;" () (:public)
    (java-return (java-new "Landroid/app/PictureInPictureParams;" "()V"))))
(java-class "Landroid/app/Presentation;"
  (:super "Landroid/app/Dialog;" :access (:public) :source "android/app/Presentation.java")
  (:field "display" "Landroid/view/Display;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;Landroid/view/Display;)V" (outer-context display)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/view/Display;I)V" outer-context
      display 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/view/Display;I)V" (outer-context display theme)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Dialog;" "<init>" "(Landroid/content/Context;I)V"
      (dex-invoke-virtual outer-context "Landroid/content/Context;" "createDisplayContext"
        "(Landroid/view/Display;)Landroid/content/Context;" display) theme)
    (java-set-field "display" "Landroid/view/Display;" display)
    (let* ((%object-1 (dex-invoke-virtual
                        (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
                        "Landroid/view/Window;" "getAttributes" "()Landroid/view/WindowManager$LayoutParams;")))
      (dex-iput %object-1 "Landroid/view/ViewGroup$LayoutParams;" "width" "I"
        (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I")))
    (let* ((%object-2 (dex-invoke-virtual
                        (dex-invoke-virtual this :self "getWindow" "()Landroid/view/Window;")
                        "Landroid/view/Window;" "getAttributes" "()Landroid/view/WindowManager$LayoutParams;")))
      (dex-iput %object-2 "Landroid/view/ViewGroup$LayoutParams;" "height" "I"
        (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I"))))
  (:method "<init>" "(Landroid/content/Context;Landroid/view/Display;II)V" (outer-context display theme type)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/view/Display;I)V" outer-context
      display theme))
  (:method "getDisplay" "()Landroid/view/Display;" () (:public)
    (java-return (java-field "display" "Landroid/view/Display;")))
  (:method "getResources" "()Landroid/content/res/Resources;" () (:public)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
                   "Landroid/content/Context;" "getResources" "()Landroid/content/res/Resources;")))
  (:method "onDisplayRemoved" "()V" () (:public))
  (:method "onDisplayChanged" "()V" () (:public))
  (:method "show" "()V" () (:public)
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "display" "Landroid/view/Display;")
                             "Landroid/view/Display;" "isValid" "()Z")))
      (dex-throw (java-new "Landroid/view/WindowManager$InvalidDisplayException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Presentation's display is no longer valid"))))
    (dex-invoke-super this "Landroid/app/Dialog;" "show" "()V")))
(java-class "Landroid/app/ProgressDialog;"
  (:super "Landroid/app/AlertDialog;" :access (:public) :source "android/app/ProgressDialog.java")
  (:field "STYLE_SPINNER" "I" (:public :static :final) 0)
  (:field "STYLE_HORIZONTAL" "I" (:public :static :final) 1)
  (:field "progress" "I" (:private))
  (:field "secondaryProgress" "I" (:private))
  (:field "max" "I" (:private))
  (:field "indeterminate" "Z" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/app/AlertDialog;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "max" "I" 100))
  (:method "<init>" "(Landroid/content/Context;I)V" (context theme) (:public :constructor)
    (dex-invoke-direct this "Landroid/app/AlertDialog;" "<init>" "(Landroid/content/Context;I)V" context theme)
    (java-set-field "max" "I" 100))
  (:method "show"
      "(Landroid/content/Context;Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/app/ProgressDialog;"
      (context title message) (:public :static)
    (java-return (dex-invoke-static :self "show"
                   "(Landroid/content/Context;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Z)Landroid/app/ProgressDialog;"
                   context title message 0)))
  (:method "show"
      "(Landroid/content/Context;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Z)Landroid/app/ProgressDialog;"
      (context title message indeterminate) (:public :static)
    (java-return (dex-invoke-static :self "show"
                   "(Landroid/content/Context;Ljava/lang/CharSequence;Ljava/lang/CharSequence;ZZLandroid/content/DialogInterface$OnCancelListener;)Landroid/app/ProgressDialog;"
                   context title message indeterminate 0 0)))
  (:method "show"
      "(Landroid/content/Context;Ljava/lang/CharSequence;Ljava/lang/CharSequence;ZZ)Landroid/app/ProgressDialog;"
      (context title message indeterminate cancelable) (:public :static)
    (java-return (dex-invoke-static :self "show"
                   "(Landroid/content/Context;Ljava/lang/CharSequence;Ljava/lang/CharSequence;ZZLandroid/content/DialogInterface$OnCancelListener;)Landroid/app/ProgressDialog;"
                   context title message indeterminate cancelable 0)))
  (:method "show"
      "(Landroid/content/Context;Ljava/lang/CharSequence;Ljava/lang/CharSequence;ZZLandroid/content/DialogInterface$OnCancelListener;)Landroid/app/ProgressDialog;"
      (context title message indeterminate cancelable cancel-listener) (:public :static)
    (let ((d (java-new :self "(Landroid/content/Context;)V" context)))
      (dex-invoke-virtual d :self "setTitle" "(Ljava/lang/CharSequence;)V" title)
      (dex-invoke-virtual d :self "setMessage" "(Ljava/lang/CharSequence;)V" message)
      (dex-invoke-virtual d :self "setIndeterminate" "(Z)V" indeterminate)
      (dex-invoke-virtual d :self "setCancelable" "(Z)V" cancelable)
      (dex-invoke-virtual d :self "setOnCancelListener"
        "(Landroid/content/DialogInterface$OnCancelListener;)V" cancel-listener)
      (dex-invoke-virtual d :self "show" "()V")
      (java-return d)))
  (:method "setMessage" "(Ljava/lang/CharSequence;)V" (message) (:public)
    (dex-invoke-super this "Landroid/app/AlertDialog;" "setMessage" "(Ljava/lang/CharSequence;)V" message))
  (:method "setProgress" "(I)V" (value) (:public)
    (java-set-field "progress" "I"
      (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
        (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" (java-field "max" "I") value))))
  (:method "getProgress" "()I" () (:public) (java-return (java-field "progress" "I")))
  (:method "setSecondaryProgress" "(I)V" (secondary-progress) (:public)
    (java-set-field "secondaryProgress" "I" secondary-progress))
  (:method "getSecondaryProgress" "()I" () (:public) (java-return (java-field "secondaryProgress" "I")))
  (:method "setMax" "(I)V" (max) (:public) (java-set-field "max" "I" max))
  (:method "getMax" "()I" () (:public) (java-return (java-field "max" "I")))
  (:method "incrementProgressBy" "(I)V" (diff) (:public)
    (dex-invoke-virtual this :self "setProgress" "(I)V" (dex-add-int (java-field "progress" "I") diff)))
  (:method "incrementSecondaryProgressBy" "(I)V" (diff) (:public)
    (java-set-field "secondaryProgress" "I" (dex-add-int (java-field "secondaryProgress" "I") diff)))
  (:method "setIndeterminate" "(Z)V" (indeterminate) (:public)
    (java-set-field "indeterminate" "Z" indeterminate))
  (:method "isIndeterminate" "()Z" () (:public) (java-return (java-field "indeterminate" "Z")))
  (:method "setProgressStyle" "(I)V" (style) (:public))
  (:method "setProgressNumberFormat" "(Ljava/lang/String;)V" (format) (:public))
  (:method "setProgressPercentFormat" "(Ljava/text/NumberFormat;)V" (format) (:public))
  (:method "setProgressDrawable" "(Landroid/graphics/drawable/Drawable;)V" (d) (:public))
  (:method "setIndeterminateDrawable" "(Landroid/graphics/drawable/Drawable;)V" (d) (:public)))
(java-class "Landroid/app/RemoteAction;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/app/RemoteAction.java")
  (:field "icon" "Landroid/graphics/drawable/Icon;" (:private :final))
  (:field "title" "Ljava/lang/CharSequence;" (:private :final))
  (:field "contentDescription" "Ljava/lang/CharSequence;" (:private :final))
  (:field "actionIntent" "Landroid/app/PendingIntent;" (:private :final))
  (:field "enabled" "Z" (:private))
  (:field "showIcon" "Z" (:private))
  (:method "<init>"
      "(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V"
      (icon title content-description intent) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "enabled" "Z" 1)
    (java-set-field "showIcon" "Z" 1)
    (when (or
            (or (or (dex-if-eqz icon) (dex-if-eqz title)) (dex-if-eqz content-description))
            (dex-if-eqz intent))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Expected icon, title, content description and action callback"))))
    (java-set-field "icon" "Landroid/graphics/drawable/Icon;" icon)
    (java-set-field "title" "Ljava/lang/CharSequence;" title)
    (java-set-field "contentDescription" "Ljava/lang/CharSequence;" content-description)
    (java-set-field "actionIntent" "Landroid/app/PendingIntent;" intent))
  (:method "getIcon" "()Landroid/graphics/drawable/Icon;" () (:public)
    (java-return (java-field "icon" "Landroid/graphics/drawable/Icon;")))
  (:method "getTitle" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "title" "Ljava/lang/CharSequence;")))
  (:method "getContentDescription" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "contentDescription" "Ljava/lang/CharSequence;")))
  (:method "getActionIntent" "()Landroid/app/PendingIntent;" () (:public)
    (java-return (java-field "actionIntent" "Landroid/app/PendingIntent;")))
  (:method "setEnabled" "(Z)V" (enabled) (:public) (java-set-field "enabled" "Z" enabled))
  (:method "isEnabled" "()Z" () (:public) (java-return (java-field "enabled" "Z")))
  (:method "setShouldShowIcon" "(Z)V" (should-show-icon) (:public)
    (java-set-field "showIcon" "Z" should-show-icon))
  (:method "shouldShowIcon" "()Z" () (:public) (java-return (java-field "showIcon" "Z")))
  (:method "clone" "()Landroid/app/RemoteAction;" () (:public)
    (let ((a (java-new
               :self
               "(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V"
               (java-field "icon" "Landroid/graphics/drawable/Icon;")
               (java-field "title" "Ljava/lang/CharSequence;")
               (java-field "contentDescription" "Ljava/lang/CharSequence;")
               (java-field "actionIntent" "Landroid/app/PendingIntent;"))))
      (dex-iput-boolean a :self "enabled" "Z" (java-field "enabled" "Z"))
      (dex-iput-boolean a :self "showIcon" "Z" (java-field "showIcon" "Z"))
      (java-return a)))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/RemoteInput;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/app/RemoteInput.java")
  (:field "RESULTS_CLIP_LABEL" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.remoteinput.results"))
  (:field "EXTRA_RESULTS_DATA" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.remoteinput.resultsData"))
  (:field "SOURCE_FREE_FORM_INPUT" "I" (:public :static :final) 0)
  (:field "SOURCE_CHOICE" "I" (:public :static :final) 1)
  (:field "EDIT_CHOICES_BEFORE_SENDING_AUTO" "I" (:public :static :final) 0)
  (:field "EDIT_CHOICES_BEFORE_SENDING_DISABLED" "I" (:public :static :final) 1)
  (:field "EDIT_CHOICES_BEFORE_SENDING_ENABLED" "I" (:public :static :final) 2)
  (:field "EXTRA_DATA_TYPE_RESULTS_DATA" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "android.remoteinput.dataTypeResultsData"))
  (:field "EXTRA_RESULTS_SOURCE" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "android.remoteinput.resultsSource"))
  (:field "resultKey" "Ljava/lang/String;" (:private :final))
  (:field "label" "Ljava/lang/CharSequence;" (:private :final))
  (:field "choices" "[Ljava/lang/CharSequence;" (:private :final))
  (:field "allowFreeFormInput" "Z" (:private :final))
  (:field "editChoicesBeforeSending" "I" (:private :final))
  (:field "extras" "Landroid/os/Bundle;" (:private :final))
  (:field "allowedDataTypes" "Ljava/util/Set;" (:private :final))
  (:method "<init>" "(Landroid/app/RemoteInput$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "resultKey" "Ljava/lang/String;"
      (dex-iget-object b "Landroid/app/RemoteInput$Builder;" "resultKey" "Ljava/lang/String;"))
    (java-set-field "label" "Ljava/lang/CharSequence;"
      (dex-iget-object b "Landroid/app/RemoteInput$Builder;" "label" "Ljava/lang/CharSequence;"))
    (java-set-field "choices" "[Ljava/lang/CharSequence;"
      (dex-iget-object b "Landroid/app/RemoteInput$Builder;" "choices" "[Ljava/lang/CharSequence;"))
    (java-set-field "allowFreeFormInput" "Z"
      (dex-iget-boolean b "Landroid/app/RemoteInput$Builder;" "allowFreeFormInput" "Z"))
    (java-set-field "editChoicesBeforeSending" "I"
      (dex-iget b "Landroid/app/RemoteInput$Builder;" "editChoicesBeforeSending" "I"))
    (java-set-field "extras" "Landroid/os/Bundle;"
      (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V"
        (dex-iget-object b "Landroid/app/RemoteInput$Builder;" "extras" "Landroid/os/Bundle;")))
    (java-set-field "allowedDataTypes" "Ljava/util/Set;"
      (java-new "Ljava/util/HashSet;" "(Ljava/util/Collection;)V"
        (dex-iget-object b "Landroid/app/RemoteInput$Builder;" "allowedDataTypes" "Ljava/util/HashSet;"))))
  (:method "getResultKey" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "resultKey" "Ljava/lang/String;")))
  (:method "getLabel" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "label" "Ljava/lang/CharSequence;")))
  (:method "getChoices" "()[Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "choices" "[Ljava/lang/CharSequence;")))
  (:method "getAllowedDataTypes" "()Ljava/util/Set;" () (:public)
    (java-return (java-field "allowedDataTypes" "Ljava/util/Set;")))
  (:method "isDataOnly" "()Z" () (:public)
    (java-return (b2i (and
                        (and
                          (not (dex-if-nez (java-field "allowFreeFormInput" "Z")))
                          (or
                            (dex-if-eqz (java-field "choices" "[Ljava/lang/CharSequence;"))
                            (dex-if-eqz (dex-array-length (java-field "choices" "[Ljava/lang/CharSequence;")))))
                        (not (dex-if-nez (dex-invoke-interface
                                           (java-field "allowedDataTypes" "Ljava/util/Set;") "Ljava/util/Set;"
                                           "isEmpty" "()Z")))))))
  (:method "getAllowFreeFormInput" "()Z" () (:public) (java-return (java-field "allowFreeFormInput" "Z")))
  (:method "getEditChoicesBeforeSending" "()I" () (:public)
    (java-return (java-field "editChoicesBeforeSending" "I")))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "clipIntent" "(Landroid/content/Intent;)Landroid/content/Intent;" (intent) (:private :static)
    (let ((clip (dex-invoke-virtual intent "Landroid/content/Intent;" "getClipData"
                  "()Landroid/content/ClipData;")))
      (when (or
              (dex-if-eqz clip)
              (dex-if-eqz (dex-invoke-virtual clip "Landroid/content/ClipData;" "getItemCount" "()I")))
        (java-return 0))
      (let ((d (dex-invoke-virtual clip "Landroid/content/ClipData;" "getDescription"
                 "()Landroid/content/ClipDescription;")))
        (when (or
                (dex-if-eqz d)
                (not (dex-if-nez (dex-invoke-virtual
                                   (dex-sget-object :self "RESULTS_CLIP_LABEL" "Ljava/lang/String;")
                                   "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                   (dex-invoke-static "Ljava/lang/String;" "valueOf"
                                     "(Ljava/lang/Object;)Ljava/lang/String;"
                                     (dex-invoke-virtual d "Landroid/content/ClipDescription;" "getLabel"
                                       "()Ljava/lang/CharSequence;"))))))
          (java-return 0))
        (java-return (dex-invoke-virtual
                       (dex-invoke-virtual clip "Landroid/content/ClipData;" "getItemAt"
                         "(I)Landroid/content/ClipData$Item;" 0) "Landroid/content/ClipData$Item;" "getIntent"
                       "()Landroid/content/Intent;")))))
  (:method "ensureClipIntent" "(Landroid/content/Intent;)Landroid/content/Intent;" (intent) (:private :static)
    (let ((c (dex-invoke-static :self "clipIntent" "(Landroid/content/Intent;)Landroid/content/Intent;" intent)))
      (when (dex-if-eqz c)
        (progn
          (setq c (java-new "Landroid/content/Intent;" "()V"))
          (dex-invoke-virtual intent "Landroid/content/Intent;" "setClipData" "(Landroid/content/ClipData;)V"
            (dex-invoke-static "Landroid/content/ClipData;" "newIntent"
              "(Ljava/lang/CharSequence;Landroid/content/Intent;)Landroid/content/ClipData;"
              (dex-sget-object :self "RESULTS_CLIP_LABEL" "Ljava/lang/String;") c))))
      (java-return c)))
  (:method "getResultsFromIntent" "(Landroid/content/Intent;)Landroid/os/Bundle;" (intent) (:public :static)
    (let ((c (dex-invoke-static :self "clipIntent" "(Landroid/content/Intent;)Landroid/content/Intent;" intent)))
      (java-return (if (dex-if-nez c)
                     (dex-invoke-virtual c "Landroid/content/Intent;" "getBundleExtra"
                       "(Ljava/lang/String;)Landroid/os/Bundle;"
                       (dex-sget-object :self "EXTRA_RESULTS_DATA" "Ljava/lang/String;"))
                     0))))
  (:method "getDataResultsFromIntent" "(Landroid/content/Intent;Ljava/lang/String;)Ljava/util/Map;"
      (intent remote-input-result-key) (:public :static)
    (let ((c (dex-invoke-static :self "clipIntent" "(Landroid/content/Intent;)Landroid/content/Intent;" intent)))
      (when (or
              (dex-if-eqz c)
              (dex-if-eqz (dex-invoke-virtual c "Landroid/content/Intent;" "getExtras" "()Landroid/os/Bundle;")))
        (java-return 0))
      (let ((results (java-new "Ljava/util/HashMap;" "()V")))
        (java-for-each (key "Ljava/util/Set;"
                         (dex-invoke-virtual
                           (dex-invoke-virtual c "Landroid/content/Intent;" "getExtras"
                             "()Landroid/os/Bundle;") "Landroid/os/Bundle;" "keySet" "()Ljava/util/Set;")
                         :as "Ljava/lang/String;")
          (when (not (dex-if-nez (dex-invoke-virtual key "Ljava/lang/String;" "startsWith"
                                   "(Ljava/lang/String;)Z"
                                   (dex-sget-object :self "EXTRA_DATA_TYPE_RESULTS_DATA" "Ljava/lang/String;"))))
            (return-from continue))
          (let ((b (dex-invoke-virtual c "Landroid/content/Intent;" "getBundleExtra"
                     "(Ljava/lang/String;)Landroid/os/Bundle;" key)))
            (let ((uri (if (dex-if-nez b)
                         (dex-invoke-virtual b "Landroid/os/Bundle;" "getString"
                           "(Ljava/lang/String;)Ljava/lang/String;" remote-input-result-key)
                         0)))
              (when (dex-if-nez uri)
                (dex-check-cast "Landroid/net/Uri;"
                  (dex-invoke-virtual results "Ljava/util/HashMap;" "put"
                    "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
                    (dex-invoke-virtual key "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;"
                      (dex-invoke-virtual
                        (dex-sget-object :self "EXTRA_DATA_TYPE_RESULTS_DATA" "Ljava/lang/String;")
                        "Ljava/lang/String;" "length" "()I"))
                    (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;" uri)))))))
        (java-return (if (dex-if-nez (dex-invoke-virtual results "Ljava/util/HashMap;" "isEmpty" "()Z"))
                       0
                       results)))))
  (:method "addResultsToIntent" "([Landroid/app/RemoteInput;Landroid/content/Intent;Landroid/os/Bundle;)V"
      (remote-inputs intent results) (:public :static)
    :form
    (let ((cs 0))
      (block method
        (let ((c (dex-invoke-static :self "ensureClipIntent"
                   "(Landroid/content/Intent;)Landroid/content/Intent;" intent)))
          (let ((out (dex-invoke-virtual c "Landroid/content/Intent;" "getBundleExtra"
                       "(Ljava/lang/String;)Landroid/os/Bundle;"
                       (dex-sget-object :self "EXTRA_RESULTS_DATA" "Ljava/lang/String;"))))
            (when (dex-if-eqz out) (setq out (java-new "Landroid/os/Bundle;" "()V")))
            (java-for-each (r "[Landroid/app/RemoteInput;" remote-inputs)
              (let ((v (dex-invoke-virtual results "Landroid/os/Bundle;" "get"
                         "(Ljava/lang/String;)Ljava/lang/Object;"
                         (dex-invoke-virtual r :self "getResultKey" "()Ljava/lang/String;"))))
                (when (java-instance cs "Ljava/lang/CharSequence;" v)
                  (dex-invoke-virtual out "Landroid/os/Bundle;" "putCharSequence"
                    "(Ljava/lang/String;Ljava/lang/CharSequence;)V"
                    (dex-invoke-virtual r :self "getResultKey" "()Ljava/lang/String;") cs))))
            (dex-invoke-virtual c "Landroid/content/Intent;" "putExtra"
              "(Ljava/lang/String;Landroid/os/Bundle;)Landroid/content/Intent;"
              (dex-sget-object :self "EXTRA_RESULTS_DATA" "Ljava/lang/String;") out))))))
  (:method "addDataResultToIntent" "(Landroid/app/RemoteInput;Landroid/content/Intent;Ljava/util/Map;)V"
      (remote-input intent results) (:public :static)
    (let ((c (dex-invoke-static :self "ensureClipIntent" "(Landroid/content/Intent;)Landroid/content/Intent;"
               intent)))
      (java-for-each (e "Ljava/util/Set;"
                       (dex-invoke-interface results "Ljava/util/Map;" "entrySet" "()Ljava/util/Set;")
                       :as "Ljava/util/Map$Entry;")
        (let ((key (java-string
                     ("Ljava/lang/String;" (dex-sget-object :self "EXTRA_DATA_TYPE_RESULTS_DATA"
                                             "Ljava/lang/String;"))
                     ("Ljava/lang/String;" (dex-check-cast "Ljava/lang/String;"
                                             (dex-invoke-interface e "Ljava/util/Map$Entry;" "getKey"
                                               "()Ljava/lang/Object;"))))))
          (let ((b (dex-invoke-virtual c "Landroid/content/Intent;" "getBundleExtra"
                     "(Ljava/lang/String;)Landroid/os/Bundle;" key)))
            (when (dex-if-eqz b) (setq b (java-new "Landroid/os/Bundle;" "()V")))
            (dex-invoke-virtual b "Landroid/os/Bundle;" "putString" "(Ljava/lang/String;Ljava/lang/String;)V"
              (dex-invoke-virtual remote-input :self "getResultKey" "()Ljava/lang/String;")
              (dex-invoke-virtual
                (dex-check-cast "Landroid/net/Uri;"
                  (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue" "()Ljava/lang/Object;"))
                "Landroid/net/Uri;" "toString" "()Ljava/lang/String;"))
            (dex-invoke-virtual c "Landroid/content/Intent;" "putExtra"
              "(Ljava/lang/String;Landroid/os/Bundle;)Landroid/content/Intent;" key b))))))
  (:method "setResultsSource" "(Landroid/content/Intent;I)V" (intent source) (:public :static)
    (dex-invoke-virtual
      (dex-invoke-static :self "ensureClipIntent" "(Landroid/content/Intent;)Landroid/content/Intent;" intent)
      "Landroid/content/Intent;" "putExtra" "(Ljava/lang/String;I)Landroid/content/Intent;"
      (dex-sget-object :self "EXTRA_RESULTS_SOURCE" "Ljava/lang/String;") source))
  (:method "getResultsSource" "(Landroid/content/Intent;)I" (intent) (:public :static)
    (let ((c (dex-invoke-static :self "clipIntent" "(Landroid/content/Intent;)Landroid/content/Intent;" intent)))
      (java-return (if (dex-if-nez c)
                     (dex-invoke-virtual c "Landroid/content/Intent;" "getIntExtra" "(Ljava/lang/String;I)I"
                       (dex-sget-object :self "EXTRA_RESULTS_SOURCE" "Ljava/lang/String;")
                       (dex-sget :self "SOURCE_FREE_FORM_INPUT" "I"))
                     (dex-sget :self "SOURCE_FREE_FORM_INPUT" "I"))))))
(java-class "Landroid/app/RemoteInput$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/app/RemoteInput.java"
    :outer "Landroid/app/RemoteInput;")
  (:field "resultKey" "Ljava/lang/String;" (:private :final))
  (:field "extras" "Landroid/os/Bundle;" (:private :final))
  (:field "allowedDataTypes" "Ljava/util/HashSet;" (:private :final))
  (:field "label" "Ljava/lang/CharSequence;" (:private))
  (:field "choices" "[Ljava/lang/CharSequence;" (:private))
  (:field "allowFreeFormInput" "Z" (:private))
  (:field "editChoicesBeforeSending" "I" (:private))
  (:method "<init>" "(Ljava/lang/String;)V" (result-key) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "extras" "Landroid/os/Bundle;" (java-new "Landroid/os/Bundle;" "()V"))
    (java-set-field "allowedDataTypes" "Ljava/util/HashSet;" (java-new "Ljava/util/HashSet;" "()V"))
    (java-set-field "allowFreeFormInput" "Z" 1)
    (java-set-field "editChoicesBeforeSending" "I"
      (dex-sget "Landroid/app/RemoteInput;" "EDIT_CHOICES_BEFORE_SENDING_AUTO" "I"))
    (when (dex-if-eqz result-key)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Result key can't be null"))))
    (java-set-field "resultKey" "Ljava/lang/String;" result-key))
  (:method "setLabel" "(Ljava/lang/CharSequence;)Landroid/app/RemoteInput$Builder;" (label) (:public)
    (java-set-field "label" "Ljava/lang/CharSequence;" label)
    (java-return this))
  (:method "setChoices" "([Ljava/lang/CharSequence;)Landroid/app/RemoteInput$Builder;" (choices) (:public)
    (java-set-field "choices" "[Ljava/lang/CharSequence;"
      (if (dex-if-nez choices)
        (dex-check-cast "[Ljava/lang/CharSequence;"
          (dex-invoke-virtual choices "[Ljava/lang/CharSequence;" "clone" "()Ljava/lang/Object;"))
        0))
    (java-return this))
  (:method "setAllowDataType" "(Ljava/lang/String;Z)Landroid/app/RemoteInput$Builder;" (mime-type do-allow)
      (:public)
    (if (dex-if-nez do-allow)
      (dex-invoke-virtual (java-field "allowedDataTypes" "Ljava/util/HashSet;") "Ljava/util/HashSet;" "add"
        "(Ljava/lang/Object;)Z" mime-type)
      (dex-invoke-virtual (java-field "allowedDataTypes" "Ljava/util/HashSet;") "Ljava/util/HashSet;" "remove"
        "(Ljava/lang/Object;)Z" mime-type))
    (java-return this))
  (:method "setAllowFreeFormInput" "(Z)Landroid/app/RemoteInput$Builder;" (allow-free-form-text-input)
      (:public)
    (java-set-field "allowFreeFormInput" "Z" allow-free-form-text-input)
    (java-return this))
  (:method "setEditChoicesBeforeSending" "(I)Landroid/app/RemoteInput$Builder;" (edit-choices-before-sending)
      (:public)
    (java-set-field "editChoicesBeforeSending" "I" edit-choices-before-sending)
    (java-return this))
  (:method "addExtras" "(Landroid/os/Bundle;)Landroid/app/RemoteInput$Builder;" (extras) (:public)
    (when (dex-if-nez extras)
      (dex-invoke-virtual (java-field "extras" "Landroid/os/Bundle;") "Landroid/os/Bundle;" "putAll"
        "(Landroid/os/Bundle;)V" extras))
    (java-return this))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "build" "()Landroid/app/RemoteInput;" () (:public)
    (java-return (java-new "Landroid/app/RemoteInput;" "(Landroid/app/RemoteInput$Builder;)V" this))))
(java-class "Landroid/app/SearchManager;"
  (:super "Ljava/lang/Object;"
    :interfaces
    ("Landroid/content/DialogInterface$OnDismissListener;"
      "Landroid/content/DialogInterface$OnCancelListener;") :access (:public)
    :source "android/app/SearchManager.java")
  (:field "MENU_KEY" "C" (:public :static :final) 115)
  (:field "MENU_KEYCODE" "I" (:public :static :final) 47)
  (:field "FLAG_QUERY_REFINEMENT" "I" (:public :static :final) 1)
  (:field "QUERY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "query"))
  (:field "USER_QUERY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "user_query"))
  (:field "APP_DATA" "Ljava/lang/String;" (:public :static :final) (dex-const-string "app_data"))
  (:field "EXTRA_DATA_KEY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "intent_extra_data_key"))
  (:field "ACTION_KEY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "action_key"))
  (:field "ACTION_MSG" "Ljava/lang/String;" (:public :static :final) (dex-const-string "action_msg"))
  (:field "EXTRA_SELECT_QUERY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "select_query"))
  (:field "EXTRA_NEW_SEARCH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "new_search"))
  (:field "INTENT_ACTION_GLOBAL_SEARCH" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.search.action.GLOBAL_SEARCH"))
  (:field "SUGGEST_MIME_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "vnd.android.cursor.dir/vnd.android.search.suggest"))
  (:field "SHORTCUT_MIME_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "vnd.android.cursor.item/vnd.android.search.suggest"))
  (:field "SUGGEST_URI_PATH_QUERY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "search_suggest_query"))
  (:field "SUGGEST_URI_PATH_SHORTCUT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "search_suggest_shortcut"))
  (:field "SUGGEST_COLUMN_FORMAT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_format"))
  (:field "SUGGEST_COLUMN_TEXT_1" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_text_1"))
  (:field "SUGGEST_COLUMN_TEXT_2" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_text_2"))
  (:field "SUGGEST_COLUMN_TEXT_2_URL" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_text_2_url"))
  (:field "SUGGEST_COLUMN_ICON_1" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_icon_1"))
  (:field "SUGGEST_COLUMN_ICON_2" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_icon_2"))
  (:field "SUGGEST_COLUMN_INTENT_ACTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_intent_action"))
  (:field "SUGGEST_COLUMN_INTENT_DATA" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_intent_data"))
  (:field "SUGGEST_COLUMN_INTENT_EXTRA_DATA" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_intent_extra_data"))
  (:field "SUGGEST_COLUMN_INTENT_DATA_ID" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_intent_data_id"))
  (:field "SUGGEST_COLUMN_QUERY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_intent_query"))
  (:field "SUGGEST_COLUMN_SHORTCUT_ID" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_shortcut_id"))
  (:field "SUGGEST_COLUMN_SPINNER_WHILE_REFRESHING" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_spinner_while_refreshing"))
  (:field "SUGGEST_COLUMN_FLAGS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "suggest_flags"))
  (:field "SUGGEST_NEVER_MAKE_SHORTCUT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "_-1"))
  (:field "SUGGEST_PARAMETER_LIMIT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "limit"))
  (:field "onDismiss" "Landroid/app/SearchManager$OnDismissListener;" (:private))
  (:field "onCancel" "Landroid/app/SearchManager$OnCancelListener;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "startSearch" "(Ljava/lang/String;ZLandroid/content/ComponentName;Landroid/os/Bundle;Z)V"
      (initial-query select-initial-query launch-activity app-search-data global-search) (:public)
    (when (dex-if-nez (java-field "onDismiss" "Landroid/app/SearchManager$OnDismissListener;"))
      (dex-invoke-interface (java-field "onDismiss" "Landroid/app/SearchManager$OnDismissListener;")
        "Landroid/app/SearchManager$OnDismissListener;" "onDismiss" "()V")))
  (:method "triggerSearch" "(Ljava/lang/String;Landroid/content/ComponentName;Landroid/os/Bundle;)V"
      (query launch-activity app-search-data) (:public))
  (:method "stopSearch" "()V" () (:public))
  (:method "setOnDismissListener" "(Landroid/app/SearchManager$OnDismissListener;)V" (listener) (:public)
    (java-set-field "onDismiss" "Landroid/app/SearchManager$OnDismissListener;" listener))
  (:method "setOnCancelListener" "(Landroid/app/SearchManager$OnCancelListener;)V" (listener) (:public)
    (java-set-field "onCancel" "Landroid/app/SearchManager$OnCancelListener;" listener))
  (:method "onCancel" "(Landroid/content/DialogInterface;)V" (dialog) (:public)
    (when (dex-if-nez (java-field "onCancel" "Landroid/app/SearchManager$OnCancelListener;"))
      (dex-invoke-interface (java-field "onCancel" "Landroid/app/SearchManager$OnCancelListener;")
        "Landroid/app/SearchManager$OnCancelListener;" "onCancel" "()V")))
  (:method "onDismiss" "(Landroid/content/DialogInterface;)V" (dialog) (:public)
    (when (dex-if-nez (java-field "onDismiss" "Landroid/app/SearchManager$OnDismissListener;"))
      (dex-invoke-interface (java-field "onDismiss" "Landroid/app/SearchManager$OnDismissListener;")
        "Landroid/app/SearchManager$OnDismissListener;" "onDismiss" "()V")))
  (:method "getSearchableInfo" "(Landroid/content/ComponentName;)Landroid/app/SearchableInfo;"
      (component-name) (:public)
    (java-return 0))
  (:method "getSearchablesInGlobalSearch" "()Ljava/util/List;" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Collections;" "emptyList" "()Ljava/util/List;")))
  (:method "getGlobalSearchActivity" "()Landroid/content/ComponentName;" () (:public) (java-return 0))
  (:method "getAssistIntent" "(Z)Landroid/content/Intent;" (incl-context) (:public) (java-return 0)))
(java-class "Landroid/app/SearchManager$OnDismissListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/app/SearchManager.java" :outer "Landroid/app/SearchManager;")
  (:method "onDismiss" "()V" () (:public :abstract)))
(java-class "Landroid/app/SearchManager$OnCancelListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/app/SearchManager.java" :outer "Landroid/app/SearchManager;")
  (:method "onCancel" "()V" () (:public :abstract)))
(java-class "Landroid/app/SearchableInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/app/SearchableInfo.java")
  (:field "searchActivity" "Landroid/content/ComponentName;" (:private :final))
  (:method "<init>" "(Landroid/content/ComponentName;)V" (search-activity) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "searchActivity" "Landroid/content/ComponentName;" search-activity))
  (:method "getSearchActivity" "()Landroid/content/ComponentName;" () (:public)
    (java-return (java-field "searchActivity" "Landroid/content/ComponentName;")))
  (:method "getSuggestAuthority" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getSuggestPath" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getSuggestSelection" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getSuggestIntentAction" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getSuggestIntentData" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getSuggestThreshold" "()I" () (:public) (java-return 0))
  (:method "getHintId" "()I" () (:public) (java-return 0))
  (:method "getInputType" "()I" () (:public) (java-return 1))
  (:method "getImeOptions" "()I" () (:public) (java-return 3))
  (:method "getVoiceSearchEnabled" "()Z" () (:public) (java-return 0))
  (:method "getVoiceSearchLaunchWebSearch" "()Z" () (:public) (java-return 0))
  (:method "getVoiceSearchLaunchRecognizer" "()Z" () (:public) (java-return 0))
  (:method "getVoiceLanguageModeId" "()I" () (:public) (java-return 0))
  (:method "getVoicePromptTextId" "()I" () (:public) (java-return 0))
  (:method "getVoiceLanguageId" "()I" () (:public) (java-return 0))
  (:method "getVoiceMaxResults" "()I" () (:public) (java-return 0))
  (:method "shouldRewriteQueryFromData" "()Z" () (:public) (java-return 0))
  (:method "shouldRewriteQueryFromText" "()Z" () (:public) (java-return 0))
  (:method "shouldIncludeInGlobalSearch" "()Z" () (:public) (java-return 0))
  (:method "queryAfterZeroResults" "()Z" () (:public) (java-return 0))
  (:method "autoUrlDetect" "()Z" () (:public) (java-return 0))
  (:method "getSettingsDescriptionId" "()I" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/Service;"
  (:super "Landroid/content/ContextWrapper;" :interfaces ("Landroid/content/ComponentCallbacks2;")
    :access (:public :abstract) :source "android/app/Service.java")
  (:field "START_STICKY_COMPATIBILITY" "I" (:public :static :final) 0)
  (:field "START_STICKY" "I" (:public :static :final) 1)
  (:field "START_NOT_STICKY" "I" (:public :static :final) 2)
  (:field "START_REDELIVER_INTENT" "I" (:public :static :final) 3)
  (:field "START_CONTINUATION_MASK" "I" (:public :static :final) 15)
  (:field "START_FLAG_REDELIVERY" "I" (:public :static :final) 1)
  (:field "START_FLAG_RETRY" "I" (:public :static :final) 2)
  (:field "STOP_FOREGROUND_REMOVE" "I" (:public :static :final) 1)
  (:field "STOP_FOREGROUND_DETACH" "I" (:public :static :final) 2)
  (:field "STOP_FOREGROUND_LEGACY" "I" (:public :static :final) 0)
  (:field "application" "Landroid/app/Application;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/content/ContextWrapper;" "<init>" "(Landroid/content/Context;)V" 0))
  (:method "attachService" "(Landroid/content/Context;Landroid/app/Application;)V" (base app) (:public :final)
    (dex-invoke-virtual this :self "attachBaseContext" "(Landroid/content/Context;)V" base)
    (java-set-field "application" "Landroid/app/Application;" app))
  (:method "getApplication" "()Landroid/app/Application;" () (:public :final)
    (java-return (java-field "application" "Landroid/app/Application;")))
  (:method "onCreate" "()V" () (:public))
  (:method "onStart" "(Landroid/content/Intent;I)V" (intent start-id) (:public))
  (:method "onStartCommand" "(Landroid/content/Intent;II)I" (intent flags start-id) (:public)
    (dex-invoke-virtual this :self "onStart" "(Landroid/content/Intent;I)V" intent start-id)
    (java-return (dex-sget :self "START_STICKY" "I")))
  (:method "onDestroy" "()V" () (:public))
  (:method "onConfigurationChanged" "(Landroid/content/res/Configuration;)V" (new-config) (:public))
  (:method "onLowMemory" "()V" () (:public))
  (:method "onTrimMemory" "(I)V" (level) (:public))
  (:method "onBind" "(Landroid/content/Intent;)Landroid/os/IBinder;" (intent) (:public :abstract))
  (:method "onUnbind" "(Landroid/content/Intent;)Z" (intent) (:public) (java-return 0))
  (:method "onRebind" "(Landroid/content/Intent;)V" (intent) (:public))
  (:method "onTaskRemoved" "(Landroid/content/Intent;)V" (root-intent) (:public))
  (:method "onTimeout" "(I)V" (start-id) (:public))
  (:method "onTimeout" "(II)V" (start-id fgs-type) (:public))
  (:method "stopSelf" "()V" () (:public :final)
    (dex-invoke-static "Lsnx/android/app/Services;" "stop" "(Landroid/app/Service;)V" this))
  (:method "stopSelf" "(I)V" (start-id) (:public :final) (dex-invoke-virtual this :self "stopSelf" "()V"))
  (:method "stopSelfResult" "(I)Z" (start-id) (:public :final)
    (dex-invoke-virtual this :self "stopSelf" "()V")
    (java-return 1))
  (:method "startForeground" "(ILandroid/app/Notification;)V" (id notification) (:public :final))
  (:method "startForeground" "(ILandroid/app/Notification;I)V" (id notification foreground-service-type)
      (:public :final))
  (:method "stopForeground" "(Z)V" (remove-notification) (:public :final))
  (:method "stopForeground" "(I)V" (notification-behavior) (:public :final))
  (:method "getForegroundServiceType" "()I" () (:public :final) (java-return 0)))
(java-class "Landroid/app/ServiceStartNotAllowedException;"
  (:super "Ljava/lang/IllegalStateException;" :access (:public :abstract)
    :source "android/app/ServiceStartNotAllowedException.java")
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:constructor)
    (dex-invoke-direct this "Ljava/lang/IllegalStateException;" "<init>" "(Ljava/lang/String;)V" message)))
(java-class "Landroid/app/SharedElementCallback;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/app/SharedElementCallback.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onSharedElementsArrived"
      "(Ljava/util/List;Ljava/util/List;Landroid/app/SharedElementCallback$OnSharedElementsReadyListener;)V"
      (shared-element-names shared-elements listener) (:public)
    (dex-invoke-interface listener "Landroid/app/SharedElementCallback$OnSharedElementsReadyListener;"
      "onSharedElementsReady" "()V")))
(java-class "Landroid/app/SharedElementCallback$OnSharedElementsReadyListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/app/SharedElementCallback.java" :outer "Landroid/app/SharedElementCallback;")
  (:method "onSharedElementsReady" "()V" () (:public :abstract)))
(java-class "Landroid/app/SuperNotCalledException;"
  (:super "Landroid/util/AndroidRuntimeException;" :access (:public :final)
    :source "android/app/SuperNotCalledException.java")
  (:method "<init>" "(Ljava/lang/String;)V" (msg) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidRuntimeException;" "<init>" "(Ljava/lang/String;)V" msg)))
(java-class "Landroid/app/TaskStackBuilder;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/TaskStackBuilder.java")
  (:field "intents" "Ljava/util/ArrayList;" (:private :final))
  (:field "source" "Landroid/content/Context;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;)V" (source) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "intents" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "source" "Landroid/content/Context;" source))
  (:method "create" "(Landroid/content/Context;)Landroid/app/TaskStackBuilder;" (context) (:public :static)
    (java-return (java-new :self "(Landroid/content/Context;)V" context)))
  (:method "addNextIntent" "(Landroid/content/Intent;)Landroid/app/TaskStackBuilder;" (next-intent) (:public)
    (dex-invoke-virtual (java-field "intents" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" next-intent)
    (java-return this))
  (:method "addNextIntentWithParentStack" "(Landroid/content/Intent;)Landroid/app/TaskStackBuilder;"
      (next-intent) (:public)
    (let ((target (dex-invoke-virtual next-intent "Landroid/content/Intent;" "getComponent"
                    "()Landroid/content/ComponentName;")))
      (when (dex-if-eqz target)
        (setq target (dex-invoke-virtual next-intent "Landroid/content/Intent;" "resolveActivity"
                       "(Landroid/content/pm/PackageManager;)Landroid/content/ComponentName;"
                       (dex-invoke-virtual (java-field "source" "Landroid/content/Context;")
                         "Landroid/content/Context;" "getPackageManager"
                         "()Landroid/content/pm/PackageManager;"))))
      (when (dex-if-nez target)
        (dex-invoke-virtual this :self "addParentStack"
          "(Landroid/content/ComponentName;)Landroid/app/TaskStackBuilder;" target))
      (dex-invoke-virtual this :self "addNextIntent"
        "(Landroid/content/Intent;)Landroid/app/TaskStackBuilder;" next-intent)
      (java-return this)))
  (:method "addParentStack" "(Landroid/app/Activity;)Landroid/app/TaskStackBuilder;" (source-activity)
      (:public)
    (java-return (dex-invoke-virtual this :self "addParentStack"
                   "(Landroid/content/ComponentName;)Landroid/app/TaskStackBuilder;"
                   (dex-invoke-virtual source-activity "Landroid/app/Activity;" "getComponentName"
                     "()Landroid/content/ComponentName;"))))
  (:method "addParentStack" "(Ljava/lang/Class;)Landroid/app/TaskStackBuilder;" (source-activity-class)
      (:public)
    (java-return (dex-invoke-virtual this :self "addParentStack"
                   "(Landroid/content/ComponentName;)Landroid/app/TaskStackBuilder;"
                   (java-new "Landroid/content/ComponentName;" "(Landroid/content/Context;Ljava/lang/Class;)V"
                     (java-field "source" "Landroid/content/Context;") source-activity-class))))
  (:method "addParentStack" "(Landroid/content/ComponentName;)Landroid/app/TaskStackBuilder;"
      (source-activity-name) (:public)
    (let ((insert-at (dex-invoke-virtual (java-field "intents" "Ljava/util/ArrayList;")
                       "Ljava/util/ArrayList;" "size" "()I")))
      (let ((pm (dex-invoke-virtual (java-field "source" "Landroid/content/Context;")
                  "Landroid/content/Context;" "getPackageManager" "()Landroid/content/pm/PackageManager;")))
        (dex-try
          (let ((info (dex-invoke-virtual pm "Landroid/content/pm/PackageManager;" "getActivityInfo"
                        "(Landroid/content/ComponentName;I)Landroid/content/pm/ActivityInfo;"
                        source-activity-name 0)))
            (java-loop ((and
                          (dex-if-nez info)
                          (dex-if-nez (dex-iget-object info "Landroid/content/pm/ActivityInfo;"
                                        "parentActivityName" "Ljava/lang/String;"))))
              (let ((parent (java-new "Landroid/content/ComponentName;"
                              "(Ljava/lang/String;Ljava/lang/String;)V"
                              (dex-iget-object info "Landroid/content/pm/PackageItemInfo;" "packageName"
                                "Ljava/lang/String;")
                              (dex-iget-object info "Landroid/content/pm/ActivityInfo;" "parentActivityName"
                                "Ljava/lang/String;"))))
                (dex-invoke-virtual (java-field "intents" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "add" "(ILjava/lang/Object;)V" insert-at
                  (dex-invoke-virtual (java-new "Landroid/content/Intent;" "()V") "Landroid/content/Intent;"
                    "setComponent" "(Landroid/content/ComponentName;)Landroid/content/Intent;" parent))
                (setq info (dex-invoke-virtual pm "Landroid/content/pm/PackageManager;" "getActivityInfo"
                             "(Landroid/content/ComponentName;I)Landroid/content/pm/ActivityInfo;" parent 0)))))
          (:catch ("Landroid/content/pm/PackageManager$NameNotFoundException;") e
            (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/Throwable;)V" e))))
        (java-return this))))
  (:method "getIntentCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "intents" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "getIntent" "(I)Landroid/content/Intent;" (index) (:public)
    (java-return (dex-invoke-virtual this :self "editIntentAt" "(I)Landroid/content/Intent;" index)))
  (:method "editIntentAt" "(I)Landroid/content/Intent;" (index) (:public)
    (java-return (dex-check-cast "Landroid/content/Intent;"
                   (dex-invoke-virtual (java-field "intents" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                     "get" "(I)Ljava/lang/Object;" index))))
  (:method "getIntents" "()[Landroid/content/Intent;" () (:public)
    (let ((out (dex-new-array "[Landroid/content/Intent;"
                 (dex-invoke-virtual (java-field "intents" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I"))))
      (when (dex-if-eqz (dex-array-length out)) (java-return out))
      (let* ((%array-1 out) (%index-2 0))
        (dex-aput-object %array-1 %index-2
          (dex-invoke-virtual
            (java-new "Landroid/content/Intent;" "(Landroid/content/Intent;)V"
              (dex-check-cast "Landroid/content/Intent;"
                (dex-invoke-virtual (java-field "intents" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                  "get" "(I)Ljava/lang/Object;" 0))) "Landroid/content/Intent;" "addFlags"
            "(I)Landroid/content/Intent;"
            (dex-or-int
              (dex-or-int (dex-sget "Landroid/content/Intent;" "FLAG_ACTIVITY_NEW_TASK" "I")
                (dex-sget "Landroid/content/Intent;" "FLAG_ACTIVITY_CLEAR_TASK" "I"))
              (dex-sget "Landroid/content/Intent;" "FLAG_ACTIVITY_TASK_ON_HOME" "I")))))
      (let* ((i 1))
        (java-loop ((dex-if-lt i (dex-array-length out)) (setq i (dex-add-int i 1)))
          (let* ((%array-5 out) (%index-6 i))
            (dex-aput-object %array-5 %index-6
              (java-new "Landroid/content/Intent;" "(Landroid/content/Intent;)V"
                (dex-check-cast "Landroid/content/Intent;"
                  (dex-invoke-virtual (java-field "intents" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "get" "(I)Ljava/lang/Object;" i)))))))
      (java-return out)))
  (:method "startActivities" "()V" () (:public)
    (dex-invoke-virtual this :self "startActivities" "(Landroid/os/Bundle;)V" 0))
  (:method "startActivities" "(Landroid/os/Bundle;)V" (options) (:public)
    (when (dex-if-nez (dex-invoke-virtual (java-field "intents" "Ljava/util/ArrayList;")
                        "Ljava/util/ArrayList;" "isEmpty" "()Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "No intents added to TaskStackBuilder; cannot startActivities"))))
    (dex-invoke-virtual (java-field "source" "Landroid/content/Context;") "Landroid/content/Context;"
      "startActivities" "([Landroid/content/Intent;Landroid/os/Bundle;)V"
      (dex-invoke-virtual this :self "getIntents" "()[Landroid/content/Intent;") options))
  (:method "getPendingIntent" "(II)Landroid/app/PendingIntent;" (request-code flags) (:public)
    (java-return (dex-invoke-virtual this :self "getPendingIntent"
                   "(IILandroid/os/Bundle;)Landroid/app/PendingIntent;" request-code flags 0)))
  (:method "getPendingIntent" "(IILandroid/os/Bundle;)Landroid/app/PendingIntent;"
      (request-code flags options) (:public)
    (when (dex-if-nez (dex-invoke-virtual (java-field "intents" "Ljava/util/ArrayList;")
                        "Ljava/util/ArrayList;" "isEmpty" "()Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "No intents added to TaskStackBuilder; cannot getPendingIntent"))))
    (java-return (dex-invoke-static "Landroid/app/PendingIntent;" "getActivities"
                   "(Landroid/content/Context;I[Landroid/content/Intent;ILandroid/os/Bundle;)Landroid/app/PendingIntent;"
                   (java-field "source" "Landroid/content/Context;") request-code
                   (dex-invoke-virtual this :self "getIntents" "()[Landroid/content/Intent;") flags options))))
(java-class "Landroid/app/UiModeManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/UiModeManager.java")
  (:field "MODE_NIGHT_AUTO" "I" (:public :static :final) 0)
  (:field "MODE_NIGHT_NO" "I" (:public :static :final) 1)
  (:field "MODE_NIGHT_YES" "I" (:public :static :final) 2)
  (:field "MODE_NIGHT_CUSTOM" "I" (:public :static :final) 3)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getCurrentModeType" "()I" () (:public)
    (java-return (dex-sget "Landroid/content/res/Configuration;" "UI_MODE_TYPE_NORMAL" "I")))
  (:method "getNightMode" "()I" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual
                                   (dex-invoke-static "Lsnx/android/Device;" "configuration"
                                     "()Landroid/content/res/Configuration;")
                                   "Landroid/content/res/Configuration;" "isNightModeActive" "()Z"))
                   (dex-sget :self "MODE_NIGHT_YES" "I")
                   (dex-sget :self "MODE_NIGHT_NO" "I"))))
  (:method "setNightMode" "(I)V" (mode) (:public))
  (:method "setApplicationNightMode" "(I)V" (mode) (:public))
  (:method "getContrast" "()F" () (:public) (java-return (dex-int-to-float 0))))
(java-class "Landroid/app/WallpaperManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/WallpaperManager.java")
  (:field "FLAG_SYSTEM" "I" (:public :static :final) 1)
  (:field "FLAG_LOCK" "I" (:public :static :final) 2)
  (:field "ACTION_CHANGE_LIVE_WALLPAPER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.service.wallpaper.CHANGE_LIVE_WALLPAPER"))
  (:field "ACTION_LIVE_WALLPAPER_CHOOSER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.service.wallpaper.LIVE_WALLPAPER_CHOOSER"))
  (:field "EXTRA_LIVE_WALLPAPER_COMPONENT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.service.wallpaper.extra.LIVE_WALLPAPER_COMPONENT"))
  (:field "INSTANCE" "Landroid/app/WallpaperManager;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "(Landroid/content/Context;)Landroid/app/WallpaperManager;" (context)
      (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "isWallpaperSupported" "()Z" () (:public) (java-return 0))
  (:method "isSetWallpaperAllowed" "()Z" () (:public) (java-return 0))
  (:method "getDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public) (java-return 0))
  (:method "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" (which) (:public) (java-return 0))
  (:method "peekDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public) (java-return 0))
  (:method "getFastDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public) (java-return 0))
  (:method "peekFastDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public) (java-return 0))
  (:method "getBuiltInDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public) (java-return 0))
  (:method "getWallpaperId" "(I)I" (which) (:public) (java-return -1))
  (:method "getDesiredMinimumWidth" "()I" () (:public) (java-return 0))
  (:method "getDesiredMinimumHeight" "()I" () (:public) (java-return 0))
  (:method "suggestDesiredDimensions" "(II)V" (minimum-width minimum-height) (:public))
  (:method "setBitmap" "(Landroid/graphics/Bitmap;)V" (bitmap) (:public))
  (:method "setBitmap" "(Landroid/graphics/Bitmap;Landroid/graphics/Rect;ZI)I"
      (full-image visible-crop-hint allow-backup which) (:public)
    (java-return 0))
  (:method "setResource" "(I)V" (resid) (:public))
  (:method "setResource" "(II)I" (resid which) (:public) (java-return 0))
  (:method "setStream" "(Ljava/io/InputStream;)V" (bitmap-data) (:public))
  (:method "clear" "()V" () (:public))
  (:method "clear" "(I)V" (which) (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
(java-class "Landroid/app/admin/DevicePolicyManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/app/admin/DevicePolicyManager.java")
  (:field "ACTION_ADD_DEVICE_ADMIN" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.action.ADD_DEVICE_ADMIN"))
  (:field "ACTION_SET_NEW_PASSWORD" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.action.SET_NEW_PASSWORD"))
  (:field "ACTION_START_ENCRYPTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.action.START_ENCRYPTION"))
  (:field "EXTRA_DEVICE_ADMIN" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.extra.DEVICE_ADMIN"))
  (:field "EXTRA_ADD_EXPLANATION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.extra.ADD_EXPLANATION"))
  (:field "ENCRYPTION_STATUS_UNSUPPORTED" "I" (:public :static :final) 0)
  (:field "ENCRYPTION_STATUS_INACTIVE" "I" (:public :static :final) 1)
  (:field "ENCRYPTION_STATUS_ACTIVATING" "I" (:public :static :final) 2)
  (:field "ENCRYPTION_STATUS_ACTIVE" "I" (:public :static :final) 3)
  (:field "ENCRYPTION_STATUS_ACTIVE_DEFAULT_KEY" "I" (:public :static :final) 4)
  (:field "ENCRYPTION_STATUS_ACTIVE_PER_USER" "I" (:public :static :final) 5)
  (:field "PASSWORD_QUALITY_UNSPECIFIED" "I" (:public :static :final) 0)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isAdminActive" "(Landroid/content/ComponentName;)Z" (admin) (:public) (java-return 0))
  (:method "getActiveAdmins" "()Ljava/util/List;" () (:public) (java-return 0))
  (:method "isDeviceOwnerApp" "(Ljava/lang/String;)Z" (package-name) (:public) (java-return 0))
  (:method "isProfileOwnerApp" "(Ljava/lang/String;)Z" (package-name) (:public) (java-return 0))
  (:method "isDeviceManaged" "()Z" () (:public) (java-return 0))
  (:method "isLockTaskPermitted" "(Ljava/lang/String;)Z" (package-name) (:public) (java-return 0))
  (:method "getCameraDisabled" "(Landroid/content/ComponentName;)Z" (admin) (:public) (java-return 0))
  (:method "getScreenCaptureDisabled" "(Landroid/content/ComponentName;)Z" (admin) (:public) (java-return 0))
  (:method "getStorageEncryptionStatus" "()I" () (:public)
    (java-return (dex-sget :self "ENCRYPTION_STATUS_UNSUPPORTED" "I")))
  (:method "getPasswordQuality" "(Landroid/content/ComponentName;)I" (admin) (:public)
    (java-return (dex-sget :self "PASSWORD_QUALITY_UNSPECIFIED" "I")))
  (:method "isActivePasswordSufficient" "()Z" () (:public) (java-return 1))
  (:method "getKeyguardDisabledFeatures" "(Landroid/content/ComponentName;)I" (admin) (:public)
    (java-return 0))
  (:method "getApplicationRestrictions"
      "(Landroid/content/ComponentName;Ljava/lang/String;)Landroid/os/Bundle;" (admin package-name) (:public)
    (java-return (java-new "Landroid/os/Bundle;" "()V"))))
(java-class "Landroid/app/assist/AssistStructure;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/app/assist/AssistStructure.java")
  (:field "windows" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "windows" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "getWindowNodeCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "windows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "getWindowNodeAt" "(I)Landroid/app/assist/AssistStructure$WindowNode;" (index) (:public)
    (java-return (dex-check-cast "Landroid/app/assist/AssistStructure$WindowNode;"
                   (dex-invoke-virtual (java-field "windows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                     "get" "(I)Ljava/lang/Object;" index))))
  (:method "getActivityComponent" "()Landroid/content/ComponentName;" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/assist/AssistStructure$WindowNode;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/assist/AssistStructure.java"
    :outer "Landroid/app/assist/AssistStructure;")
  (:field "root" "Landroid/app/assist/AssistStructure$ViewNode;" (:private :final))
  (:field "title" "Ljava/lang/CharSequence;" (:private :final))
  (:method "<init>" "(Landroid/app/assist/AssistStructure$ViewNode;Ljava/lang/CharSequence;)V" (root title)
      (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "root" "Landroid/app/assist/AssistStructure$ViewNode;" root)
    (java-set-field "title" "Ljava/lang/CharSequence;" title))
  (:method "getRootViewNode" "()Landroid/app/assist/AssistStructure$ViewNode;" () (:public)
    (java-return (java-field "root" "Landroid/app/assist/AssistStructure$ViewNode;")))
  (:method "getTitle" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "title" "Ljava/lang/CharSequence;")))
  (:method "getLeft" "()I" () (:public) (java-return 0))
  (:method "getTop" "()I" () (:public) (java-return 0))
  (:method "getWidth" "()I" () (:public) (java-return 0))
  (:method "getHeight" "()I" () (:public) (java-return 0))
  (:method "getDisplayId" "()I" () (:public) (java-return 0)))
(java-class "Landroid/app/assist/AssistStructure$ViewNode;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/assist/AssistStructure.java"
    :outer "Landroid/app/assist/AssistStructure;")
  (:field "children" "Ljava/util/ArrayList;" (:final))
  (:field "autofillId" "Landroid/view/autofill/AutofillId;")
  (:field "autofillValue" "Landroid/view/autofill/AutofillValue;")
  (:field "autofillHints" "[Ljava/lang/String;")
  (:field "autofillOptions" "[Ljava/lang/CharSequence;")
  (:field "className" "Ljava/lang/String;")
  (:field "hint" "Ljava/lang/String;")
  (:field "idEntry" "Ljava/lang/String;")
  (:field "idPackage" "Ljava/lang/String;")
  (:field "webDomain" "Ljava/lang/String;")
  (:field "webScheme" "Ljava/lang/String;")
  (:field "text" "Ljava/lang/CharSequence;")
  (:field "contentDescription" "Ljava/lang/CharSequence;")
  (:field "inputType" "I")
  (:field "id" "I")
  (:field "visibility" "I")
  (:field "focused" "Z")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "children" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "id" "I" (dex-sget "Landroid/view/View;" "NO_ID" "I")))
  (:method "getId" "()I" () (:public) (java-return (java-field "id" "I")))
  (:method "getIdPackage" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "idPackage" "Ljava/lang/String;")))
  (:method "getIdType" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getIdEntry" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "idEntry" "Ljava/lang/String;")))
  (:method "getAutofillId" "()Landroid/view/autofill/AutofillId;" () (:public)
    (java-return (java-field "autofillId" "Landroid/view/autofill/AutofillId;")))
  (:method "getAutofillType" "()I" () (:public) (java-return 0))
  (:method "getAutofillHints" "()[Ljava/lang/String;" () (:public)
    (java-return (java-field "autofillHints" "[Ljava/lang/String;")))
  (:method "getAutofillValue" "()Landroid/view/autofill/AutofillValue;" () (:public)
    (java-return (java-field "autofillValue" "Landroid/view/autofill/AutofillValue;")))
  (:method "getAutofillOptions" "()[Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "autofillOptions" "[Ljava/lang/CharSequence;")))
  (:method "getInputType" "()I" () (:public) (java-return (java-field "inputType" "I")))
  (:method "getClassName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "className" "Ljava/lang/String;")))
  (:method "getHint" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "hint" "Ljava/lang/String;")))
  (:method "getText" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "text" "Ljava/lang/CharSequence;")))
  (:method "getContentDescription" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "contentDescription" "Ljava/lang/CharSequence;")))
  (:method "getWebDomain" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "webDomain" "Ljava/lang/String;")))
  (:method "getWebScheme" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "webScheme" "Ljava/lang/String;")))
  (:method "getHtmlInfo" "()Landroid/view/ViewStructure$HtmlInfo;" () (:public) (java-return 0))
  (:method "getVisibility" "()I" () (:public) (java-return (java-field "visibility" "I")))
  (:method "isFocused" "()Z" () (:public) (java-return (java-field "focused" "Z")))
  (:method "getChildCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "children" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "getChildAt" "(I)Landroid/app/assist/AssistStructure$ViewNode;" (index) (:public)
    (java-return (dex-check-cast
                   :self (dex-invoke-virtual (java-field "children" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" index)))))
(java-class "Landroid/app/job/JobInfo;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/app/job/JobInfo.java")
  (:field "NETWORK_TYPE_NONE" "I" (:public :static :final) 0)
  (:field "NETWORK_TYPE_ANY" "I" (:public :static :final) 1)
  (:field "NETWORK_TYPE_UNMETERED" "I" (:public :static :final) 2)
  (:field "NETWORK_TYPE_NOT_ROAMING" "I" (:public :static :final) 3)
  (:field "NETWORK_TYPE_CELLULAR" "I" (:public :static :final) 4)
  (:field "NETWORK_TYPE_METERED" "I" (:public :static :final) 4)
  (:field "BACKOFF_POLICY_LINEAR" "I" (:public :static :final) 0)
  (:field "BACKOFF_POLICY_EXPONENTIAL" "I" (:public :static :final) 1)
  (:field "PRIORITY_MIN" "I" (:public :static :final) 100)
  (:field "PRIORITY_LOW" "I" (:public :static :final) 200)
  (:field "PRIORITY_DEFAULT" "I" (:public :static :final) 300)
  (:field "PRIORITY_HIGH" "I" (:public :static :final) 400)
  (:field "PRIORITY_MAX" "I" (:public :static :final) 500)
  (:field "DEFAULT_INITIAL_BACKOFF_MILLIS" "J" (:public :static :final) 30000)
  (:field "MAX_BACKOFF_DELAY_MILLIS" "J" (:public :static :final) 18000000)
  (:field "id" "I" (:final))
  (:field "service" "Landroid/content/ComponentName;" (:final))
  (:field "extras" "Landroid/os/PersistableBundle;" (:final))
  (:field "minLatency" "J" (:final))
  (:field "overrideDeadline" "J" (:final))
  (:field "persisted" "Z" (:final))
  (:method "<init>" "(Landroid/app/job/JobInfo$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "id" "I" (dex-iget b "Landroid/app/job/JobInfo$Builder;" "id" "I"))
    (java-set-field "service" "Landroid/content/ComponentName;"
      (dex-iget-object b "Landroid/app/job/JobInfo$Builder;" "service" "Landroid/content/ComponentName;"))
    (java-set-field "extras" "Landroid/os/PersistableBundle;"
      (dex-iget-object b "Landroid/app/job/JobInfo$Builder;" "extras" "Landroid/os/PersistableBundle;"))
    (java-set-field "minLatency" "J" (dex-iget-wide b "Landroid/app/job/JobInfo$Builder;" "minLatency" "J"))
    (java-set-field "overrideDeadline" "J"
      (dex-iget-wide b "Landroid/app/job/JobInfo$Builder;" "overrideDeadline" "J"))
    (java-set-field "persisted" "Z" (dex-iget-boolean b "Landroid/app/job/JobInfo$Builder;" "persisted" "Z")))
  (:method "getId" "()I" () (:public) (java-return (java-field "id" "I")))
  (:method "getService" "()Landroid/content/ComponentName;" () (:public)
    (java-return (java-field "service" "Landroid/content/ComponentName;")))
  (:method "getExtras" "()Landroid/os/PersistableBundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/PersistableBundle;")))
  (:method "getMinLatencyMillis" "()J" () (:public) (java-return (java-field "minLatency" "J")))
  (:method "getMaxExecutionDelayMillis" "()J" () (:public) (java-return (java-field "overrideDeadline" "J")))
  (:method "isPersisted" "()Z" () (:public) (java-return (java-field "persisted" "Z")))
  (:method "isPeriodic" "()Z" () (:public) (java-return 0))
  (:method "getMinPeriodMillis" "()J" () (:public :static :final) (java-return (dex-int-to-long 900000)))
  (:method "getMinFlexMillis" "()J" () (:public :static :final) (java-return (dex-int-to-long 300000)))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/job/JobInfo$TriggerContentUri;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/app/job/JobInfo.java"
    :outer "Landroid/app/job/JobInfo;")
  (:field "FLAG_NOTIFY_FOR_DESCENDANTS" "I" (:public :static :final) 1)
  (:method "<init>" "(Landroid/net/Uri;I)V" (uri flags) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/app/job/JobInfo$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/app/job/JobInfo.java"
    :outer "Landroid/app/job/JobInfo;")
  (:field "id" "I" (:private :final))
  (:field "service" "Landroid/content/ComponentName;" (:private :final))
  (:field "extras" "Landroid/os/PersistableBundle;" (:private))
  (:field "minLatency" "J" (:private))
  (:field "overrideDeadline" "J" (:private))
  (:field "persisted" "Z" (:private))
  (:method "<init>" "(ILandroid/content/ComponentName;)V" (job-id job-service) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "extras" "Landroid/os/PersistableBundle;"
      (java-new "Landroid/os/PersistableBundle;" "()V"))
    (java-set-field "id" "I" job-id)
    (java-set-field "service" "Landroid/content/ComponentName;" job-service))
  (:method "setExtras" "(Landroid/os/PersistableBundle;)Landroid/app/job/JobInfo$Builder;" (extras) (:public)
    (java-set-field "extras" "Landroid/os/PersistableBundle;" extras)
    (java-return this))
  (:method "setTransientExtras" "(Landroid/os/Bundle;)Landroid/app/job/JobInfo$Builder;" (extras) (:public)
    (java-return this))
  (:method "setRequiredNetworkType" "(I)Landroid/app/job/JobInfo$Builder;" (network-type) (:public)
    (java-return this))
  (:method "setRequiredNetwork" "(Landroid/net/NetworkRequest;)Landroid/app/job/JobInfo$Builder;"
      (network-request) (:public)
    (java-return this))
  (:method "setRequiresCharging" "(Z)Landroid/app/job/JobInfo$Builder;" (requires-charging) (:public)
    (java-return this))
  (:method "setRequiresBatteryNotLow" "(Z)Landroid/app/job/JobInfo$Builder;" (battery-not-low) (:public)
    (java-return this))
  (:method "setRequiresDeviceIdle" "(Z)Landroid/app/job/JobInfo$Builder;" (requires-device-idle) (:public)
    (java-return this))
  (:method "setRequiresStorageNotLow" "(Z)Landroid/app/job/JobInfo$Builder;" (storage-not-low) (:public)
    (java-return this))
  (:method "addTriggerContentUri"
      "(Landroid/app/job/JobInfo$TriggerContentUri;)Landroid/app/job/JobInfo$Builder;" (uri) (:public)
    (java-return this))
  (:method "setTriggerContentUpdateDelay" "(J)Landroid/app/job/JobInfo$Builder;" (duration-ms) (:public)
    (java-return this))
  (:method "setTriggerContentMaxDelay" "(J)Landroid/app/job/JobInfo$Builder;" (duration-ms) (:public)
    (java-return this))
  (:method "setPeriodic" "(J)Landroid/app/job/JobInfo$Builder;" (interval-millis) (:public)
    (java-return this))
  (:method "setPeriodic" "(JJ)Landroid/app/job/JobInfo$Builder;" (interval-millis flex-millis) (:public)
    (java-return this))
  (:method "setMinimumLatency" "(J)Landroid/app/job/JobInfo$Builder;" (min-latency-millis) (:public)
    (java-set-field "minLatency" "J" min-latency-millis)
    (java-return this))
  (:method "setOverrideDeadline" "(J)Landroid/app/job/JobInfo$Builder;" (max-execution-delay-millis) (:public)
    (java-set-field "overrideDeadline" "J" max-execution-delay-millis)
    (java-return this))
  (:method "setBackoffCriteria" "(JI)Landroid/app/job/JobInfo$Builder;"
      (initial-backoff-millis backoff-policy) (:public)
    (java-return this))
  (:method "setExpedited" "(Z)Landroid/app/job/JobInfo$Builder;" (expedited) (:public) (java-return this))
  (:method "setImportantWhileForeground" "(Z)Landroid/app/job/JobInfo$Builder;" (important-while-foreground)
      (:public)
    (java-return this))
  (:method "setPrefetch" "(Z)Landroid/app/job/JobInfo$Builder;" (prefetch) (:public) (java-return this))
  (:method "setPersisted" "(Z)Landroid/app/job/JobInfo$Builder;" (is-persisted) (:public)
    (java-set-field "persisted" "Z" is-persisted)
    (java-return this))
  (:method "setPriority" "(I)Landroid/app/job/JobInfo$Builder;" (priority) (:public) (java-return this))
  (:method "setTraceTag" "(Ljava/lang/String;)Landroid/app/job/JobInfo$Builder;" (tag) (:public)
    (java-return this))
  (:method "build" "()Landroid/app/job/JobInfo;" () (:public)
    (java-return (java-new "Landroid/app/job/JobInfo;" "(Landroid/app/job/JobInfo$Builder;)V" this))))
(java-class "Landroid/app/job/JobParameters;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/app/job/JobParameters.java")
  (:field "STOP_REASON_UNDEFINED" "I" (:public :static :final) 0)
  (:field "STOP_REASON_CANCELLED_BY_APP" "I" (:public :static :final) 1)
  (:field "info" "Landroid/app/job/JobInfo;" (:private :final))
  (:method "<init>" "(Landroid/app/job/JobInfo;)V" (info) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "info" "Landroid/app/job/JobInfo;" info))
  (:method "getJobId" "()I" () (:public)
    (java-return (dex-iget (java-field "info" "Landroid/app/job/JobInfo;") "Landroid/app/job/JobInfo;" "id"
                   "I")))
  (:method "info" "()Landroid/app/job/JobInfo;" () ()
    (java-return (java-field "info" "Landroid/app/job/JobInfo;")))
  (:method "getExtras" "()Landroid/os/PersistableBundle;" () (:public)
    (java-return (dex-iget-object (java-field "info" "Landroid/app/job/JobInfo;") "Landroid/app/job/JobInfo;"
                   "extras" "Landroid/os/PersistableBundle;")))
  (:method "getTransientExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-new "Landroid/os/Bundle;" "()V")))
  (:method "getNetwork" "()Landroid/net/Network;" () (:public) (java-return 0))
  (:method "getTriggeredContentUris" "()[Landroid/net/Uri;" () (:public) (java-return 0))
  (:method "getTriggeredContentAuthorities" "()[Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getStopReason" "()I" () (:public) (java-return (dex-sget :self "STOP_REASON_UNDEFINED" "I")))
  (:method "isOverrideDeadlineExpired" "()Z" () (:public) (java-return 0))
  (:method "dequeueWork" "()Landroid/app/job/JobWorkItem;" () (:public) (java-return 0))
  (:method "completeWork" "(Landroid/app/job/JobWorkItem;)V" (work) (:public))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/job/JobScheduler;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/app/job/JobScheduler.java")
  (:field "RESULT_FAILURE" "I" (:public :static :final) 0)
  (:field "RESULT_SUCCESS" "I" (:public :static :final) 1)
  (:field "pending" "Ljava/util/ArrayList;" (:private :static :final))
  (:field "namespaces" "Ljava/util/IdentityHashMap;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "forNamespace" "(Ljava/lang/String;)Landroid/app/job/JobScheduler;" (namespace) (:public)
    (when (dex-if-eqz namespace)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "namespace cannot be null"))))
    (when (dex-if-nez (dex-invoke-virtual namespace "Ljava/lang/String;" "isEmpty" "()Z"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "namespace cannot be empty"))))
    (java-return this))
  (:method "getNamespace" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "schedule" "(Landroid/app/job/JobInfo;)I" (job) (:public :abstract))
  (:method "cancel" "(I)V" (job-id) (:public :abstract))
  (:method "cancelAll" "()V" () (:public :abstract))
  (:method "getAllPendingJobs" "()Ljava/util/List;" () (:public :abstract))
  (:method "getPendingJob" "(I)Landroid/app/job/JobInfo;" (job-id) (:public :abstract))
  (:method "enqueue" "(Landroid/app/job/JobInfo;Landroid/app/job/JobWorkItem;)I" (job work) (:public)
    (java-return (dex-invoke-virtual this :self "schedule" "(Landroid/app/job/JobInfo;)I" job)))
  (:method "finished" "(Landroid/app/job/JobParameters;)V" (params) (:static)
    (let ((%monitor-1 (dex-sget-object :self "pending" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (dex-invoke-virtual (dex-sget-object :self "pending" "Ljava/util/ArrayList;")
            "Ljava/util/ArrayList;" "removeIf" "(Ljava/util/function/Predicate;)Z"
            (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
              (:invoke-static :self "lambda$finished$0"
                "(Landroid/app/job/JobParameters;Landroid/app/job/JobInfo;)Z") params))
          (dex-check-cast "Ljava/lang/String;"
            (dex-invoke-virtual (dex-sget-object :self "namespaces" "Ljava/util/IdentityHashMap;")
              "Ljava/util/IdentityHashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;"
              (dex-invoke-virtual params "Landroid/app/job/JobParameters;" "info"
                "()Landroid/app/job/JobInfo;"))))
        (dex-monitor-exit %monitor-1))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "pending" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (dex-sput-object :self "namespaces" "Ljava/util/IdentityHashMap;"
      (java-new "Ljava/util/IdentityHashMap;" "()V")))
  (:method "lambda$finished$0" "(Landroid/app/job/JobParameters;Landroid/app/job/JobInfo;)Z" (params j)
      (:private :static :synthetic)
    (java-return (b2i (dex-if-eq j (dex-invoke-virtual params "Landroid/app/job/JobParameters;" "info"
                                     "()Landroid/app/job/JobInfo;"))))))
(java-class "Landroid/app/job/JobScheduler$Local;"
  (:super "Landroid/app/job/JobScheduler;" :access (:public :static :final)
    :source "android/app/job/JobScheduler.java" :outer "Landroid/app/job/JobScheduler;")
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "namespace" "Ljava/lang/String;" (:private :final))
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Ljava/lang/String;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Ljava/lang/String;)V" (context namespace)
      (:private :constructor)
    (dex-invoke-direct this "Landroid/app/job/JobScheduler;" "<init>" "()V")
    (java-set-field "handler" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))
    (java-set-field "context" "Landroid/content/Context;" context)
    (java-set-field "namespace" "Ljava/lang/String;" namespace))
  (:method "forNamespace" "(Ljava/lang/String;)Landroid/app/job/JobScheduler;" (namespace) (:public)
    (dex-invoke-super this "Landroid/app/job/JobScheduler;" "forNamespace"
      "(Ljava/lang/String;)Landroid/app/job/JobScheduler;" namespace)
    (java-return (java-new :self "(Landroid/content/Context;Ljava/lang/String;)V"
                   (java-field "context" "Landroid/content/Context;") namespace)))
  (:method "getNamespace" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "namespace" "Ljava/lang/String;")))
  (:method "mine" "(Landroid/app/job/JobInfo;)Z" (j) (:private)
    (java-return (dex-invoke-static "Ljava/util/Objects;" "equals" "(Ljava/lang/Object;Ljava/lang/Object;)Z"
                   (dex-check-cast "Ljava/lang/String;"
                     (dex-invoke-virtual
                       (dex-sget-object "Landroid/app/job/JobScheduler;" "namespaces"
                         "Ljava/util/IdentityHashMap;") "Ljava/util/IdentityHashMap;" "get"
                       "(Ljava/lang/Object;)Ljava/lang/Object;" j))
                   (java-field "namespace" "Ljava/lang/String;"))))
  (:method "schedule" "(Landroid/app/job/JobInfo;)I" (job) (:public)
    (dex-invoke-virtual this :self "cancel" "(I)V" (dex-iget job "Landroid/app/job/JobInfo;" "id" "I"))
    (let ((%monitor-1 (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (dex-invoke-virtual
            (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")
            "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" job)
          (dex-check-cast "Ljava/lang/String;"
            (dex-invoke-virtual
              (dex-sget-object "Landroid/app/job/JobScheduler;" "namespaces" "Ljava/util/IdentityHashMap;")
              "Ljava/util/IdentityHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
              job (java-field "namespace" "Ljava/lang/String;"))))
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "postDelayed"
      "(Ljava/lang/Runnable;J)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-direct :self "lambda$schedule$0" "(Landroid/app/job/JobInfo;)V") this job)
      (dex-iget-wide job "Landroid/app/job/JobInfo;" "minLatency" "J"))
    (java-return (dex-sget "Landroid/app/job/JobScheduler;" "RESULT_SUCCESS" "I")))
  (:method "run" "(Landroid/app/job/JobInfo;)V" (job) (:private)
    (let ((%monitor-1 (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (when (not (dex-if-nez (dex-invoke-virtual
                                 (dex-sget-object "Landroid/app/job/JobScheduler;" "pending"
                                   "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "contains"
                                 "(Ljava/lang/Object;)Z" job)))
          (java-return))
        (dex-monitor-exit %monitor-1)))
    (let ((service (dex-check-cast "Landroid/app/job/JobService;"
                     (dex-invoke-static "Lsnx/android/app/Services;" "get"
                       "(Landroid/content/ComponentName;)Landroid/app/Service;"
                       (dex-iget-object job "Landroid/app/job/JobInfo;" "service"
                         "Landroid/content/ComponentName;")))))
      (when (or
              (dex-if-eqz service)
              (not (dex-if-nez (dex-invoke-virtual service "Landroid/app/job/JobService;" "onStartJob"
                                 "(Landroid/app/job/JobParameters;)Z"
                                 (java-new "Landroid/app/job/JobParameters;" "(Landroid/app/job/JobInfo;)V"
                                   job)))))
        (dex-invoke-static "Landroid/app/job/JobScheduler;" "finished" "(Landroid/app/job/JobParameters;)V"
          (java-new "Landroid/app/job/JobParameters;" "(Landroid/app/job/JobInfo;)V" job)))))
  (:method "cancel" "(I)V" (job-id) (:public)
    (let ((%monitor-1 (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual
          (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")
          "Ljava/util/ArrayList;" "removeIf" "(Ljava/util/function/Predicate;)Z"
          (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
            (:invoke-direct :self "lambda$cancel$1" "(ILandroid/app/job/JobInfo;)Z") this job-id))
        (dex-monitor-exit %monitor-1))))
  (:method "cancelAll" "()V" () (:public)
    (let ((%monitor-1 (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual
          (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")
          "Ljava/util/ArrayList;" "removeIf" "(Ljava/util/function/Predicate;)Z"
          (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
            (:invoke-direct :self "lambda$cancelAll$2" "(Landroid/app/job/JobInfo;)Z") this))
        (dex-monitor-exit %monitor-1))))
  (:method "getAllPendingJobs" "()Ljava/util/List;" () (:public)
    (let ((%monitor-1 (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
          (java-for-each (j "Ljava/util/ArrayList;"
                           (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")
                           :as "Landroid/app/job/JobInfo;" :by dex-invoke-virtual)
            (when (dex-if-nez (dex-invoke-direct this :self "mine" "(Landroid/app/job/JobInfo;)Z" j))
              (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" j)))
          (java-return out))
        (dex-monitor-exit %monitor-1))))
  (:method "getPendingJob" "(I)Landroid/app/job/JobInfo;" (job-id) (:public)
    (let ((%monitor-1 (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-for-each (j "Ljava/util/ArrayList;"
                         (dex-sget-object "Landroid/app/job/JobScheduler;" "pending" "Ljava/util/ArrayList;")
                         :as "Landroid/app/job/JobInfo;" :by dex-invoke-virtual)
          (when (and
                  (dex-if-eq (dex-iget j "Landroid/app/job/JobInfo;" "id" "I") job-id)
                  (dex-if-nez (dex-invoke-direct this :self "mine" "(Landroid/app/job/JobInfo;)Z" j)))
            (java-return j)))
        (dex-monitor-exit %monitor-1)))
    (java-return 0))
  (:method "lambda$schedule$0" "(Landroid/app/job/JobInfo;)V" (job) (:private :synthetic)
    (dex-invoke-direct this :self "run" "(Landroid/app/job/JobInfo;)V" job))
  (:method "lambda$cancel$1" "(ILandroid/app/job/JobInfo;)Z" (job-id j) (:private :synthetic)
    (let ((gone (b2i (and
                       (dex-if-eq (dex-iget j "Landroid/app/job/JobInfo;" "id" "I") job-id)
                       (dex-if-nez (dex-invoke-direct this :self "mine" "(Landroid/app/job/JobInfo;)Z" j))))))
      (when (dex-if-nez gone)
        (dex-check-cast "Ljava/lang/String;"
          (dex-invoke-virtual
            (dex-sget-object "Landroid/app/job/JobScheduler;" "namespaces" "Ljava/util/IdentityHashMap;")
            "Ljava/util/IdentityHashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" j)))
      (java-return gone)))
  (:method "lambda$cancelAll$2" "(Landroid/app/job/JobInfo;)Z" (j) (:private :synthetic)
    (let ((gone (dex-invoke-direct this :self "mine" "(Landroid/app/job/JobInfo;)Z" j)))
      (when (dex-if-nez gone)
        (dex-check-cast "Ljava/lang/String;"
          (dex-invoke-virtual
            (dex-sget-object "Landroid/app/job/JobScheduler;" "namespaces" "Ljava/util/IdentityHashMap;")
            "Ljava/util/IdentityHashMap;" "remove" "(Ljava/lang/Object;)Ljava/lang/Object;" j)))
      (java-return gone))))
(java-class "Landroid/app/job/JobService;"
  (:super "Landroid/app/Service;" :access (:public :abstract) :source "android/app/job/JobService.java")
  (:field "PERMISSION_BIND" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.permission.BIND_JOB_SERVICE"))
  (:field "JOB_END_NOTIFICATION_POLICY_DETACH" "I" (:public :static :final) 0)
  (:field "JOB_END_NOTIFICATION_POLICY_REMOVE" "I" (:public :static :final) 1)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Service;" "<init>" "()V"))
  (:method "onBind" "(Landroid/content/Intent;)Landroid/os/IBinder;" (intent) (:public :final)
    (java-return 0))
  (:method "onStartJob" "(Landroid/app/job/JobParameters;)Z" (params) (:public :abstract))
  (:method "onStopJob" "(Landroid/app/job/JobParameters;)Z" (params) (:public :abstract))
  (:method "onNetworkChanged" "(Landroid/app/job/JobParameters;)V" (params) (:public))
  (:method "jobFinished" "(Landroid/app/job/JobParameters;Z)V" (params wants-reschedule) (:public :final)
    (dex-invoke-static "Landroid/app/job/JobScheduler;" "finished" "(Landroid/app/job/JobParameters;)V" params)))
(java-class "Landroid/app/job/JobServiceEngine;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/app/job/JobServiceEngine.java")
  (:field "binder" "Landroid/os/IBinder;" (:private :final))
  (:method "<init>" "(Landroid/app/Service;)V" (service) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "binder" "Landroid/os/IBinder;" (java-new "Landroid/os/Binder;" "()V"))
    (when (dex-if-eqz service)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "service")))))
  (:method "getBinder" "()Landroid/os/IBinder;" () (:public :final)
    (java-return (java-field "binder" "Landroid/os/IBinder;")))
  (:method "onStartJob" "(Landroid/app/job/JobParameters;)Z" (params) (:public :abstract))
  (:method "onStopJob" "(Landroid/app/job/JobParameters;)Z" (params) (:public :abstract))
  (:method "onNetworkChanged" "(Landroid/app/job/JobParameters;)V" (params) (:public))
  (:method "jobFinished" "(Landroid/app/job/JobParameters;Z)V" (params wants-reschedule) (:public)
    (when (dex-if-eqz params)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "params"))))
    (dex-invoke-static "Landroid/app/job/JobScheduler;" "finished" "(Landroid/app/job/JobParameters;)V" params)))
(java-class "Landroid/app/job/JobWorkItem;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/app/job/JobWorkItem.java")
  (:field "intent" "Landroid/content/Intent;" (:private :final))
  (:method "<init>" "(Landroid/content/Intent;)V" (intent) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "intent" "Landroid/content/Intent;" intent))
  (:method "getIntent" "()Landroid/content/Intent;" () (:public)
    (java-return (java-field "intent" "Landroid/content/Intent;"))))
(java-class "Landroid/app/role/RoleManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/app/role/RoleManager.java")
  (:field "ROLE_ASSISTANT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.role.ASSISTANT"))
  (:field "ROLE_BROWSER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.role.BROWSER"))
  (:field "ROLE_CALL_REDIRECTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.role.CALL_REDIRECTION"))
  (:field "ROLE_CALL_SCREENING" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.role.CALL_SCREENING"))
  (:field "ROLE_DIALER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.role.DIALER"))
  (:field "ROLE_EMERGENCY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.role.EMERGENCY"))
  (:field "ROLE_HOME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.app.role.HOME"))
  (:field "ROLE_SMS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android.app.role.SMS"))
  (:field "ROLE_NOTES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.role.NOTES"))
  (:field "ROLE_WALLET" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.role.WALLET"))
  (:field "ACTION_REQUEST_ROLE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.role.action.REQUEST_ROLE"))
  (:field "EXTRA_ROLE_NAME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.role.extra.ROLE_NAME"))
  (:field "ROLES" "Ljava/util/Set;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isRoleAvailable" "(Ljava/lang/String;)Z" (role-name) (:public)
    (java-return (dex-invoke-interface (dex-sget-object :self "ROLES" "Ljava/util/Set;") "Ljava/util/Set;"
                   "contains" "(Ljava/lang/Object;)Z" role-name)))
  (:method "isRoleHeld" "(Ljava/lang/String;)Z" (role-name) (:public) (java-return 0))
  (:method "createRequestRoleIntent" "(Ljava/lang/String;)Landroid/content/Intent;" (role-name) (:public)
    (when (or
            (dex-if-eqz role-name)
            (dex-if-nez (dex-invoke-virtual role-name "Ljava/lang/String;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "roleName cannot be null or empty"))))
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (java-new "Landroid/content/Intent;" "(Ljava/lang/String;)V"
                       (dex-sget-object :self "ACTION_REQUEST_ROLE" "Ljava/lang/String;"))
                     "Landroid/content/Intent;" "setPackage" "(Ljava/lang/String;)Landroid/content/Intent;"
                     (dex-const-string "com.android.permissioncontroller")) "Landroid/content/Intent;"
                   "putExtra" "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;"
                   (dex-sget-object :self "EXTRA_ROLE_NAME" "Ljava/lang/String;") role-name)))
  (:method "getRoleHolders" "(Ljava/lang/String;)Ljava/util/List;" (role-name) (:public)
    (java-return (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")))
  (:method "getRoleHoldersAsUser" "(Ljava/lang/String;Landroid/os/UserHandle;)Ljava/util/List;"
      (role-name user) (:public)
    (java-return (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;")))
  (:method "addRoleHolderAsUser"
      "(Ljava/lang/String;Ljava/lang/String;ILandroid/os/UserHandle;Ljava/util/concurrent/Executor;Ljava/util/function/Consumer;)V"
      (role-name package-name flags user executor callback) (:public)
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$addRoleHolderAsUser$0" "(Ljava/util/function/Consumer;)V") callback)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "ROLES" "Ljava/util/Set;"
      (dex-invoke-static "Ljava/util/Set;" "of"
        "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Set;"
        (dex-sget-object :self "ROLE_ASSISTANT" "Ljava/lang/String;")
        (dex-sget-object :self "ROLE_BROWSER" "Ljava/lang/String;")
        (dex-sget-object :self "ROLE_CALL_REDIRECTION" "Ljava/lang/String;")
        (dex-sget-object :self "ROLE_CALL_SCREENING" "Ljava/lang/String;")
        (dex-sget-object :self "ROLE_DIALER" "Ljava/lang/String;")
        (dex-sget-object :self "ROLE_EMERGENCY" "Ljava/lang/String;")
        (dex-sget-object :self "ROLE_HOME" "Ljava/lang/String;")
        (dex-sget-object :self "ROLE_SMS" "Ljava/lang/String;")
        (dex-sget-object :self "ROLE_NOTES" "Ljava/lang/String;")
        (dex-sget-object :self "ROLE_WALLET" "Ljava/lang/String;"))))
  (:method "lambda$addRoleHolderAsUser$0" "(Ljava/util/function/Consumer;)V" (callback)
      (:private :static :synthetic)
    (dex-invoke-interface callback "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
      (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" 0))))
(java-class "Landroid/app/slice/Slice;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/app/slice/Slice.java")
  (:field "HINT_TITLE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "title"))
  (:field "HINT_LIST" "Ljava/lang/String;" (:public :static :final) (dex-const-string "list"))
  (:field "HINT_LIST_ITEM" "Ljava/lang/String;" (:public :static :final) (dex-const-string "list_item"))
  (:field "HINT_LARGE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "large"))
  (:field "HINT_ACTIONS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "actions"))
  (:field "HINT_SELECTED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "selected"))
  (:field "HINT_NO_TINT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "no_tint"))
  (:field "HINT_SHORTCUT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "shortcut"))
  (:field "HINT_TOGGLE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "toggle"))
  (:field "HINT_HORIZONTAL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "horizontal"))
  (:field "HINT_PARTIAL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "partial"))
  (:field "HINT_SEE_MORE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "see_more"))
  (:field "HINT_KEYWORDS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "keywords"))
  (:field "HINT_ERROR" "Ljava/lang/String;" (:public :static :final) (dex-const-string "error"))
  (:field "HINT_TTL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "ttl"))
  (:field "HINT_LAST_UPDATED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "last_updated"))
  (:field "HINT_PERMISSION_REQUEST" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "permission_request"))
  (:field "HINT_SUMMARY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "summary"))
  (:field "SUBTYPE_COLOR" "Ljava/lang/String;" (:public :static :final) (dex-const-string "color"))
  (:field "SUBTYPE_CONTENT_DESCRIPTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "content_description"))
  (:field "SUBTYPE_MAX" "Ljava/lang/String;" (:public :static :final) (dex-const-string "max"))
  (:field "SUBTYPE_MESSAGE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "message"))
  (:field "SUBTYPE_SOURCE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "source"))
  (:field "SUBTYPE_TOGGLE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "toggle"))
  (:field "SUBTYPE_VALUE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "value"))
  (:field "SUBTYPE_LAYOUT_DIRECTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "layout_direction"))
  (:field "SUBTYPE_MILLIS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "millis"))
  (:field "SUBTYPE_RANGE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "range"))
  (:field "EXTRA_TOGGLE_STATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.slice.extra.TOGGLE_STATE"))
  (:field "EXTRA_RANGE_VALUE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.app.slice.extra.RANGE_VALUE"))
  (:field "uri" "Landroid/net/Uri;" (:private :final))
  (:field "spec" "Landroid/app/slice/SliceSpec;" (:private :final))
  (:field "hints" "Ljava/util/List;" (:private :final))
  (:field "items" "Ljava/util/List;" (:private :final))
  (:method "<init>" "(Landroid/app/slice/Slice$Builder;)V" (b) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "uri" "Landroid/net/Uri;"
      (dex-iget-object b "Landroid/app/slice/Slice$Builder;" "uri" "Landroid/net/Uri;"))
    (java-set-field "spec" "Landroid/app/slice/SliceSpec;"
      (dex-iget-object b "Landroid/app/slice/Slice$Builder;" "spec" "Landroid/app/slice/SliceSpec;"))
    (java-set-field "hints" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
        (dex-iget-object b "Landroid/app/slice/Slice$Builder;" "hints" "Ljava/util/ArrayList;")))
    (java-set-field "items" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;"
        (dex-iget-object b "Landroid/app/slice/Slice$Builder;" "items" "Ljava/util/ArrayList;"))))
  (:method "getUri" "()Landroid/net/Uri;" () (:public) (java-return (java-field "uri" "Landroid/net/Uri;")))
  (:method "getSpec" "()Landroid/app/slice/SliceSpec;" () (:public)
    (java-return (java-field "spec" "Landroid/app/slice/SliceSpec;")))
  (:method "getHints" "()Ljava/util/List;" () (:public) (java-return (java-field "hints" "Ljava/util/List;")))
  (:method "getItems" "()Ljava/util/List;" () (:public) (java-return (java-field "items" "Ljava/util/List;")))
  (:method "isCallerNeeded" "()Z" () (:public) (java-return 0))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/slice/Slice$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/app/slice/Slice.java"
    :outer "Landroid/app/slice/Slice;")
  (:field "uri" "Landroid/net/Uri;" (:private :final))
  (:field "spec" "Landroid/app/slice/SliceSpec;" (:private :final))
  (:field "hints" "Ljava/util/ArrayList;" (:private :final))
  (:field "items" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "(Landroid/net/Uri;Landroid/app/slice/SliceSpec;)V" (uri spec) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "hints" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "items" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "uri" "Landroid/net/Uri;" uri)
    (java-set-field "spec" "Landroid/app/slice/SliceSpec;" spec))
  (:method "<init>" "(Landroid/app/slice/Slice$Builder;)V" (parent) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/net/Uri;Landroid/app/slice/SliceSpec;)V"
      (dex-invoke-virtual
        (dex-invoke-virtual
          (dex-invoke-virtual
            (dex-invoke-virtual (dex-iget-object parent :self "uri" "Landroid/net/Uri;") "Landroid/net/Uri;"
              "buildUpon" "()Landroid/net/Uri$Builder;") "Landroid/net/Uri$Builder;" "appendPath"
            "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "_gen"))
          "Landroid/net/Uri$Builder;" "appendPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
          (dex-invoke-static "Ljava/lang/String;" "valueOf" "(I)Ljava/lang/String;"
            (dex-invoke-virtual (dex-iget-object parent :self "items" "Ljava/util/ArrayList;")
              "Ljava/util/ArrayList;" "size" "()I"))) "Landroid/net/Uri$Builder;" "build"
        "()Landroid/net/Uri;") (dex-iget-object parent :self "spec" "Landroid/app/slice/SliceSpec;")))
  (:method "setCallerNeeded" "(Z)Landroid/app/slice/Slice$Builder;" (caller-needed) (:public)
    (java-return this))
  (:method "addHints" "(Ljava/util/List;)Landroid/app/slice/Slice$Builder;" (hints) (:public)
    (dex-invoke-virtual (java-field "hints" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "addAll"
      "(Ljava/util/Collection;)Z" hints)
    (java-return this))
  (:method "add"
      "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
      (value slice format sub-type hints) (:private)
    (dex-invoke-virtual (java-field "items" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (java-new "Landroid/app/slice/SliceItem;"
        "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)V"
        value slice format sub-type hints))
    (java-return this))
  (:method "addSubSlice" "(Landroid/app/slice/Slice;Ljava/lang/String;)Landroid/app/slice/Slice$Builder;"
      (slice sub-type) (:public)
    (java-return (dex-invoke-direct this :self "add"
                   "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
                   0 slice
                   (dex-sget-object "Landroid/app/slice/SliceItem;" "FORMAT_SLICE" "Ljava/lang/String;")
                   sub-type (dex-invoke-virtual slice "Landroid/app/slice/Slice;" "getHints"
                              "()Ljava/util/List;"))))
  (:method "addAction"
      "(Landroid/app/PendingIntent;Landroid/app/slice/Slice;Ljava/lang/String;)Landroid/app/slice/Slice$Builder;"
      (action s sub-type) (:public)
    (java-return (dex-invoke-direct this :self "add"
                   "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
                   action s
                   (dex-sget-object "Landroid/app/slice/SliceItem;" "FORMAT_ACTION" "Ljava/lang/String;")
                   sub-type (if (dex-if-nez s)
                              (dex-invoke-virtual s "Landroid/app/slice/Slice;" "getHints"
                                "()Ljava/util/List;")
                              0))))
  (:method "addText"
      "(Ljava/lang/CharSequence;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
      (text sub-type hints) (:public)
    (java-return (dex-invoke-direct this :self "add"
                   "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
                   text 0 (dex-sget-object "Landroid/app/slice/SliceItem;" "FORMAT_TEXT" "Ljava/lang/String;")
                   sub-type hints)))
  (:method "addIcon"
      "(Landroid/graphics/drawable/Icon;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
      (icon sub-type hints) (:public)
    (java-return (dex-invoke-direct this :self "add"
                   "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
                   icon 0
                   (dex-sget-object "Landroid/app/slice/SliceItem;" "FORMAT_IMAGE" "Ljava/lang/String;")
                   sub-type hints)))
  (:method "addRemoteInput"
      "(Landroid/app/RemoteInput;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
      (remote-input sub-type hints) (:public)
    (java-return (dex-invoke-direct this :self "add"
                   "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
                   remote-input 0
                   (dex-sget-object "Landroid/app/slice/SliceItem;" "FORMAT_REMOTE_INPUT" "Ljava/lang/String;")
                   sub-type hints)))
  (:method "addInt" "(ILjava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
      (value sub-type hints) (:public)
    (java-return (dex-invoke-direct this :self "add"
                   "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
                   (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value) 0
                   (dex-sget-object "Landroid/app/slice/SliceItem;" "FORMAT_INT" "Ljava/lang/String;")
                   sub-type hints)))
  (:method "addLong" "(JLjava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
      (value sub-type hints) (:public)
    (java-return (dex-invoke-direct this :self "add"
                   "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
                   (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value) 0
                   (dex-sget-object "Landroid/app/slice/SliceItem;" "FORMAT_LONG" "Ljava/lang/String;")
                   sub-type hints)))
  (:method "addBundle"
      "(Landroid/os/Bundle;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
      (bundle sub-type hints) (:public)
    (java-return (dex-invoke-direct this :self "add"
                   "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)Landroid/app/slice/Slice$Builder;"
                   bundle 0
                   (dex-sget-object "Landroid/app/slice/SliceItem;" "FORMAT_BUNDLE" "Ljava/lang/String;")
                   sub-type hints)))
  (:method "build" "()Landroid/app/slice/Slice;" () (:public)
    (java-return (java-new "Landroid/app/slice/Slice;" "(Landroid/app/slice/Slice$Builder;)V" this))))
(java-class "Landroid/app/slice/SliceItem;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/app/slice/SliceItem.java")
  (:field "FORMAT_SLICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "slice"))
  (:field "FORMAT_TEXT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "text"))
  (:field "FORMAT_IMAGE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "image"))
  (:field "FORMAT_ACTION" "Ljava/lang/String;" (:public :static :final) (dex-const-string "action"))
  (:field "FORMAT_INT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "int"))
  (:field "FORMAT_LONG" "Ljava/lang/String;" (:public :static :final) (dex-const-string "long"))
  (:field "FORMAT_REMOTE_INPUT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "input"))
  (:field "FORMAT_BUNDLE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "bundle"))
  (:field "value" "Ljava/lang/Object;" (:private :final))
  (:field "slice" "Landroid/app/slice/Slice;" (:private :final))
  (:field "format" "Ljava/lang/String;" (:private :final))
  (:field "subType" "Ljava/lang/String;" (:private :final))
  (:field "hints" "Ljava/util/List;" (:private :final))
  (:method "<init>"
      "(Ljava/lang/Object;Landroid/app/slice/Slice;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;)V"
      (value slice format sub-type hints) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "value" "Ljava/lang/Object;" value)
    (java-set-field "slice" "Landroid/app/slice/Slice;" slice)
    (java-set-field "format" "Ljava/lang/String;" format)
    (java-set-field "subType" "Ljava/lang/String;" sub-type)
    (java-set-field "hints" "Ljava/util/List;"
      (if (dex-if-nez hints)
        (dex-invoke-static "Ljava/util/List;" "copyOf" "(Ljava/util/Collection;)Ljava/util/List;" hints)
        (dex-invoke-static "Ljava/util/List;" "of" "()Ljava/util/List;"))))
  (:method "getFormat" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "format" "Ljava/lang/String;")))
  (:method "getSubType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "subType" "Ljava/lang/String;")))
  (:method "getHints" "()Ljava/util/List;" () (:public) (java-return (java-field "hints" "Ljava/util/List;")))
  (:method "hasHint" "(Ljava/lang/String;)Z" (hint) (:public)
    (java-return (dex-invoke-interface (java-field "hints" "Ljava/util/List;") "Ljava/util/List;" "contains"
                   "(Ljava/lang/Object;)Z" hint)))
  (:method "getText" "()Ljava/lang/CharSequence;" () (:public)
    :form
    (let ((c 0))
      (block method
        (java-return (if (java-instance c "Ljava/lang/CharSequence;" (java-field "value" "Ljava/lang/Object;"))
                       c
                       0)))))
  (:method "getIcon" "()Landroid/graphics/drawable/Icon;" () (:public)
    :form
    (let ((i 0))
      (block method
        (java-return (if (java-instance i "Landroid/graphics/drawable/Icon;"
                           (java-field "value" "Ljava/lang/Object;"))
                       i
                       0)))))
  (:method "getAction" "()Landroid/app/PendingIntent;" () (:public)
    :form
    (let ((p 0))
      (block method
        (java-return (if (java-instance p "Landroid/app/PendingIntent;"
                           (java-field "value" "Ljava/lang/Object;"))
                       p
                       0)))))
  (:method "getBundle" "()Landroid/os/Bundle;" () (:public)
    :form
    (let ((b 0))
      (block method
        (java-return (if (java-instance b "Landroid/os/Bundle;" (java-field "value" "Ljava/lang/Object;"))
                       b
                       0)))))
  (:method "getRemoteInput" "()Landroid/app/RemoteInput;" () (:public)
    :form
    (let ((r 0))
      (block method
        (java-return (if (java-instance r "Landroid/app/RemoteInput;"
                           (java-field "value" "Ljava/lang/Object;"))
                       r
                       0)))))
  (:method "getInt" "()I" () (:public)
    :form
    (let ((i 0))
      (block method
        (java-return (if (java-instance i "Ljava/lang/Integer;" (java-field "value" "Ljava/lang/Object;"))
                       (dex-invoke-virtual i "Ljava/lang/Integer;" "intValue" "()I")
                       0)))))
  (:method "getLong" "()J" () (:public)
    :form
    (let ((l 0))
      (block method
        (java-return (if (java-instance l "Ljava/lang/Long;" (java-field "value" "Ljava/lang/Object;"))
                       (dex-invoke-virtual l "Ljava/lang/Long;" "longValue" "()J")
                       (dex-int-to-long 0))))))
  (:method "getSlice" "()Landroid/app/slice/Slice;" () (:public)
    (java-return (java-field "slice" "Landroid/app/slice/Slice;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/slice/SliceSpec;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/app/slice/SliceSpec.java")
  (:field "type" "Ljava/lang/String;" (:private :final))
  (:field "revision" "I" (:private :final))
  (:method "<init>" "(Ljava/lang/String;I)V" (type revision) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "type" "Ljava/lang/String;" type)
    (java-set-field "revision" "I" revision))
  (:method "getType" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "type" "Ljava/lang/String;")))
  (:method "getRevision" "()I" () (:public) (java-return (java-field "revision" "I")))
  (:method "canRender" "(Landroid/app/slice/SliceSpec;)Z" (candidate) (:public)
    (java-return (b2i (and
                        (dex-if-nez (dex-invoke-virtual (java-field "type" "Ljava/lang/String;")
                                      "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                      (dex-iget-object candidate :self "type" "Ljava/lang/String;")))
                        (dex-if-ge (java-field "revision" "I") (dex-iget candidate :self "revision" "I"))))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((s 0))
      (block method
        (java-return (b2i (and
                            (and
                              (java-instance s :self o)
                              (dex-if-nez (dex-invoke-virtual (java-field "type" "Ljava/lang/String;")
                                            "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                            (dex-iget-object s :self "type" "Ljava/lang/String;"))))
                            (dex-if-eq (java-field "revision" "I") (dex-iget s :self "revision" "I"))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-mul-int
                     (dex-invoke-virtual (java-field "type" "Ljava/lang/String;") "Ljava/lang/String;"
                       "hashCode" "()I") 31) (java-field "revision" "I"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "SliceSpec{" ("Ljava/lang/String;" (java-field "type" "Ljava/lang/String;")) ","
                   ("I" (java-field "revision" "I")) "}")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/app/usage/UsageStatsManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/app/usage/UsageStatsManager.java")
  (:field "INTERVAL_DAILY" "I" (:public :static :final) 0)
  (:field "INTERVAL_WEEKLY" "I" (:public :static :final) 1)
  (:field "INTERVAL_MONTHLY" "I" (:public :static :final) 2)
  (:field "INTERVAL_YEARLY" "I" (:public :static :final) 3)
  (:field "INTERVAL_BEST" "I" (:public :static :final) 4)
  (:field "STANDBY_BUCKET_ACTIVE" "I" (:public :static :final) 10)
  (:field "STANDBY_BUCKET_WORKING_SET" "I" (:public :static :final) 20)
  (:field "STANDBY_BUCKET_FREQUENT" "I" (:public :static :final) 30)
  (:field "STANDBY_BUCKET_RARE" "I" (:public :static :final) 40)
  (:field "STANDBY_BUCKET_RESTRICTED" "I" (:public :static :final) 45)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getAppStandbyBucket" "()I" () (:public)
    (java-return (dex-sget :self "STANDBY_BUCKET_ACTIVE" "I")))
  (:method "isAppInactive" "(Ljava/lang/String;)Z" (package-name) (:public) (java-return 0)))
