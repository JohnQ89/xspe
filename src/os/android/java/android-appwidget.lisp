;;;; android-appwidget.lisp - Java classes of android-appwidget, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/appwidget/AppWidgetManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/appwidget/AppWidgetManager.java")
  (:field "ACTION_APPWIDGET_UPDATE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_UPDATE"))
  (:field "ACTION_APPWIDGET_DELETED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_DELETED"))
  (:field "ACTION_APPWIDGET_DISABLED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_DISABLED"))
  (:field "ACTION_APPWIDGET_ENABLED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_ENABLED"))
  (:field "ACTION_APPWIDGET_OPTIONS_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_UPDATE_OPTIONS"))
  (:field "ACTION_APPWIDGET_RESTORED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_RESTORED"))
  (:field "EXTRA_APPWIDGET_OPTIONS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "appWidgetOptions"))
  (:field "EXTRA_APPWIDGET_OLD_IDS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "appWidgetOldIds"))
  (:field "EXTRA_APPWIDGET_PROVIDER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "appWidgetProvider"))
  (:field "EXTRA_APPWIDGET_ID" "Ljava/lang/String;" (:public :static :final) (dex-const-string "appWidgetId"))
  (:field "EXTRA_APPWIDGET_IDS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "appWidgetIds"))
  (:field "INVALID_APPWIDGET_ID" "I" (:public :static :final) 0)
  (:field "INSTANCE" "Landroid/appwidget/AppWidgetManager;" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getInstance" "(Landroid/content/Context;)Landroid/appwidget/AppWidgetManager;" (context)
      (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "getAppWidgetIds" "(Landroid/content/ComponentName;)[I" (provider) (:public)
    (java-return (dex-new-array "[I" 0)))
  (:method "getAppWidgetOptions" "(I)Landroid/os/Bundle;" (app-widget-id) (:public)
    (java-return (java-new "Landroid/os/Bundle;" "()V")))
  (:method "updateAppWidgetOptions" "(ILandroid/os/Bundle;)V" (app-widget-id options) (:public))
  (:method "isRequestPinAppWidgetSupported" "()Z" () (:public) (java-return 0))
  (:method "requestPinAppWidget"
      "(Landroid/content/ComponentName;Landroid/os/Bundle;Landroid/app/PendingIntent;)Z"
      (provider extras success-callback) (:public)
    (java-return 0))
  (:method "notifyAppWidgetViewDataChanged" "(II)V" (app-widget-id view-id) (:public))
  (:method "notifyAppWidgetViewDataChanged" "([II)V" (app-widget-ids view-id) (:public))
  (:method "updateAppWidget" "([ILandroid/widget/RemoteViews;)V" (app-widget-ids views) (:public))
  (:method "updateAppWidget" "(ILandroid/widget/RemoteViews;)V" (app-widget-id views) (:public))
  (:method "updateAppWidget" "(Landroid/content/ComponentName;Landroid/widget/RemoteViews;)V" (provider views)
      (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
(java-class "Landroid/appwidget/AppWidgetProvider;"
  (:super "Landroid/content/BroadcastReceiver;" :access (:public)
    :source "android/appwidget/AppWidgetProvider.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/content/BroadcastReceiver;" "<init>" "()V"))
  (:method "onReceive" "(Landroid/content/Context;Landroid/content/Intent;)V" (context intent) (:public)
    (let ((action (dex-invoke-virtual intent "Landroid/content/Intent;" "getAction" "()Ljava/lang/String;")))
      (let ((extras (dex-invoke-virtual intent "Landroid/content/Intent;" "getExtras" "()Landroid/os/Bundle;")))
        (let ((manager (dex-invoke-static "Landroid/appwidget/AppWidgetManager;" "getInstance"
                         "(Landroid/content/Context;)Landroid/appwidget/AppWidgetManager;" context)))
          (if (dex-if-nez (dex-invoke-virtual
                            (dex-sget-object "Landroid/appwidget/AppWidgetManager;" "ACTION_APPWIDGET_UPDATE"
                              "Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                            action))
            (let ((ids (if (dex-if-nez extras)
                         (dex-invoke-virtual extras "Landroid/os/Bundle;" "getIntArray"
                           "(Ljava/lang/String;)[I"
                           (dex-sget-object "Landroid/appwidget/AppWidgetManager;" "EXTRA_APPWIDGET_IDS"
                             "Ljava/lang/String;"))
                         0)))
              (when (and (dex-if-nez ids) (dex-if-gtz (dex-array-length ids)))
                (dex-invoke-virtual this :self "onUpdate"
                  "(Landroid/content/Context;Landroid/appwidget/AppWidgetManager;[I)V" context manager ids)))
            (if (dex-if-nez (dex-invoke-virtual
                              (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                "ACTION_APPWIDGET_DELETED" "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                              "(Ljava/lang/Object;)Z" action))
              (when (and
                      (dex-if-nez extras)
                      (dex-if-nez (dex-invoke-virtual extras "Landroid/os/Bundle;" "containsKey"
                                    "(Ljava/lang/String;)Z"
                                    (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                      "EXTRA_APPWIDGET_ID" "Ljava/lang/String;"))))
                (dex-invoke-virtual this :self "onDeleted" "(Landroid/content/Context;[I)V" context
                  (java-array "[I" (dex-invoke-virtual extras "Landroid/os/Bundle;" "getInt"
                                     "(Ljava/lang/String;)I"
                                     (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                       "EXTRA_APPWIDGET_ID" "Ljava/lang/String;")))))
              (if (dex-if-nez (dex-invoke-virtual
                                (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                  "ACTION_APPWIDGET_OPTIONS_CHANGED" "Ljava/lang/String;")
                                "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" action))
                (when (and
                        (and
                          (dex-if-nez extras)
                          (dex-if-nez (dex-invoke-virtual extras "Landroid/os/Bundle;" "containsKey"
                                        "(Ljava/lang/String;)Z"
                                        (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                          "EXTRA_APPWIDGET_ID" "Ljava/lang/String;"))))
                        (dex-if-nez (dex-invoke-virtual extras "Landroid/os/Bundle;" "containsKey"
                                      "(Ljava/lang/String;)Z"
                                      (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                        "EXTRA_APPWIDGET_OPTIONS" "Ljava/lang/String;"))))
                  (dex-invoke-virtual this :self "onAppWidgetOptionsChanged"
                    "(Landroid/content/Context;Landroid/appwidget/AppWidgetManager;ILandroid/os/Bundle;)V"
                    context manager
                    (dex-invoke-virtual extras "Landroid/os/Bundle;" "getInt" "(Ljava/lang/String;)I"
                      (dex-sget-object "Landroid/appwidget/AppWidgetManager;" "EXTRA_APPWIDGET_ID"
                        "Ljava/lang/String;"))
                    (dex-invoke-virtual extras "Landroid/os/Bundle;" "getBundle"
                      "(Ljava/lang/String;)Landroid/os/Bundle;"
                      (dex-sget-object "Landroid/appwidget/AppWidgetManager;" "EXTRA_APPWIDGET_OPTIONS"
                        "Ljava/lang/String;"))))
                (if (dex-if-nez (dex-invoke-virtual
                                  (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                    "ACTION_APPWIDGET_ENABLED" "Ljava/lang/String;") "Ljava/lang/String;"
                                  "equals" "(Ljava/lang/Object;)Z" action))
                  (dex-invoke-virtual this :self "onEnabled" "(Landroid/content/Context;)V" context)
                  (if (dex-if-nez (dex-invoke-virtual
                                    (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                      "ACTION_APPWIDGET_DISABLED" "Ljava/lang/String;") "Ljava/lang/String;"
                                    "equals" "(Ljava/lang/Object;)Z" action))
                    (dex-invoke-virtual this :self "onDisabled" "(Landroid/content/Context;)V" context)
                    (when (and
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                            "ACTION_APPWIDGET_RESTORED" "Ljava/lang/String;")
                                          "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" action))
                            (dex-if-nez extras))
                      (let ((old-ids (dex-invoke-virtual extras "Landroid/os/Bundle;" "getIntArray"
                                       "(Ljava/lang/String;)[I"
                                       (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                         "EXTRA_APPWIDGET_OLD_IDS" "Ljava/lang/String;"))))
                        (let ((new-ids (dex-invoke-virtual extras "Landroid/os/Bundle;" "getIntArray"
                                         "(Ljava/lang/String;)[I"
                                         (dex-sget-object "Landroid/appwidget/AppWidgetManager;"
                                           "EXTRA_APPWIDGET_IDS" "Ljava/lang/String;"))))
                          (when (and (dex-if-nez old-ids) (dex-if-gtz (dex-array-length old-ids)))
                            (progn
                              (dex-invoke-virtual this :self "onRestored" "(Landroid/content/Context;[I[I)V"
                                context old-ids new-ids)
                              (dex-invoke-virtual this :self "onUpdate"
                                "(Landroid/content/Context;Landroid/appwidget/AppWidgetManager;[I)V" context
                                manager new-ids)))))))))))))))
  (:method "onUpdate" "(Landroid/content/Context;Landroid/appwidget/AppWidgetManager;[I)V"
      (context app-widget-manager app-widget-ids) (:public))
  (:method "onAppWidgetOptionsChanged"
      "(Landroid/content/Context;Landroid/appwidget/AppWidgetManager;ILandroid/os/Bundle;)V"
      (context app-widget-manager app-widget-id new-options) (:public))
  (:method "onDeleted" "(Landroid/content/Context;[I)V" (context app-widget-ids) (:public))
  (:method "onEnabled" "(Landroid/content/Context;)V" (context) (:public))
  (:method "onDisabled" "(Landroid/content/Context;)V" (context) (:public))
  (:method "onRestored" "(Landroid/content/Context;[I[I)V" (context old-widget-ids new-widget-ids) (:public)))
