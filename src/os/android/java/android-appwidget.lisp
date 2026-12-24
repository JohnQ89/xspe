;;;; android-appwidget.lisp - Java classes of android-appwidget, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("android/appwidget/" "AppWidgetManager")
  ("android/content/" "ComponentName" "Context" "Intent")
  ("android/os/" "Bundle")
  ("android/widget/" "RemoteViews")
  ("java/lang/" "Object" "String"))
(java-class "~AppWidgetManager;"
  (:super "~Object;" :access (:public) :source t)
  (:field "ACTION_APPWIDGET_UPDATE" "~String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_UPDATE"))
  (:field "ACTION_APPWIDGET_DELETED" "~String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_DELETED"))
  (:field "ACTION_APPWIDGET_DISABLED" "~String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_DISABLED"))
  (:field "ACTION_APPWIDGET_ENABLED" "~String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_ENABLED"))
  (:field "ACTION_APPWIDGET_OPTIONS_CHANGED" "~String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_UPDATE_OPTIONS"))
  (:field "ACTION_APPWIDGET_RESTORED" "~String;" (:public :static :final)
    (dex-const-string "android.appwidget.action.APPWIDGET_RESTORED"))
  (:field "EXTRA_APPWIDGET_OPTIONS" "~String;" (:public :static :final) (dex-const-string "appWidgetOptions"))
  (:field "EXTRA_APPWIDGET_OLD_IDS" "~String;" (:public :static :final) (dex-const-string "appWidgetOldIds"))
  (:field "EXTRA_APPWIDGET_PROVIDER" "~String;" (:public :static :final)
    (dex-const-string "appWidgetProvider"))
  (:field "EXTRA_APPWIDGET_ID" "~String;" (:public :static :final) (dex-const-string "appWidgetId"))
  (:field "EXTRA_APPWIDGET_IDS" "~String;" (:public :static :final) (dex-const-string "appWidgetIds"))
  (:const "INVALID_APPWIDGET_ID" 0)
  (:field "INSTANCE" "~AppWidgetManager;" (:private :static :final))
  (:super-init "()V" () (:private :constructor))
  (:method "getInstance" "(~Context;)~AppWidgetManager;" (context) (:public :static)
    (java-return (dex-sget-object :self "INSTANCE" :self)))
  (:method "getAppWidgetIds" "(~ComponentName;)[I" (provider) (:public) (java-return (dex-new-array "[I" 0)))
  (:method "getAppWidgetOptions" "(I)~Bundle;" (app-widget-id) (:public)
    (java-return (java-new "~Bundle;" "()V")))
  (:method "updateAppWidgetOptions" "(I~Bundle;)V" (app-widget-id options) (:public))
  (:method "isRequestPinAppWidgetSupported" "()Z" () (:public) (java-return 0))
  (:method "requestPinAppWidget" "(~ComponentName;~Bundle;Landroid/app/PendingIntent;)Z"
      (provider extras success-callback) (:public)
    (java-return 0))
  (:method "notifyAppWidgetViewDataChanged" "(II)V" (app-widget-id view-id) (:public))
  (:method "notifyAppWidgetViewDataChanged" "([II)V" (app-widget-ids view-id) (:public))
  (:method "updateAppWidget" "([I~RemoteViews;)V" (app-widget-ids views) (:public))
  (:method "updateAppWidget" "(I~RemoteViews;)V" (app-widget-id views) (:public))
  (:method "updateAppWidget" "(~ComponentName;~RemoteViews;)V" (provider views) (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INSTANCE" :self (java-new :self "()V"))))
(java-class "Landroid/appwidget/AppWidgetProvider;"
  (:super "Landroid/content/BroadcastReceiver;" :access (:public) :source t)
  (:super-init "()V" ())
  (:method "onReceive" "(~Context;~Intent;)V" (context intent) (:public)
    (let ((action (dex-invoke-virtual intent "~Intent;" "getAction" "()~String;")))
      (let ((extras (dex-invoke-virtual intent "~Intent;" "getExtras" "()~Bundle;")))
        (let ((manager (dex-invoke-static "~AppWidgetManager;" "getInstance" "(~Context;)~AppWidgetManager;"
                         context)))
          (if (dex-if-nez (dex-invoke-virtual
                            (dex-sget-object "~AppWidgetManager;" "ACTION_APPWIDGET_UPDATE" "~String;")
                            "~String;" "equals" "(~Object;)Z" action))
            (let ((ids (if (dex-if-nez extras)
                         (dex-invoke-virtual extras "~Bundle;" "getIntArray" "(~String;)[I"
                           (dex-sget-object "~AppWidgetManager;" "EXTRA_APPWIDGET_IDS" "~String;"))
                         0)))
              (when (and (dex-if-nez ids) (dex-if-gtz (dex-array-length ids)))
                (java-self "onUpdate" this context manager ids)))
            (if (dex-if-nez (dex-invoke-virtual
                              (dex-sget-object "~AppWidgetManager;" "ACTION_APPWIDGET_DELETED" "~String;")
                              "~String;" "equals" "(~Object;)Z" action))
              (when (and
                      (dex-if-nez extras)
                      (dex-if-nez (dex-invoke-virtual extras "~Bundle;" "containsKey" "(~String;)Z"
                                    (dex-sget-object "~AppWidgetManager;" "EXTRA_APPWIDGET_ID" "~String;"))))
                (java-self "onDeleted" this context
                  (java-array "[I" (dex-invoke-virtual extras "~Bundle;" "getInt" "(~String;)I"
                                     (dex-sget-object "~AppWidgetManager;" "EXTRA_APPWIDGET_ID" "~String;")))))
              (if (dex-if-nez (dex-invoke-virtual
                                (dex-sget-object "~AppWidgetManager;" "ACTION_APPWIDGET_OPTIONS_CHANGED"
                                  "~String;") "~String;" "equals" "(~Object;)Z" action))
                (when (and
                        (and
                          (dex-if-nez extras)
                          (dex-if-nez (dex-invoke-virtual extras "~Bundle;" "containsKey" "(~String;)Z"
                                        (dex-sget-object "~AppWidgetManager;" "EXTRA_APPWIDGET_ID" "~String;"))))
                        (dex-if-nez (dex-invoke-virtual extras "~Bundle;" "containsKey" "(~String;)Z"
                                      (dex-sget-object "~AppWidgetManager;" "EXTRA_APPWIDGET_OPTIONS"
                                        "~String;"))))
                  (java-self "onAppWidgetOptionsChanged" this context manager
                    (dex-invoke-virtual extras "~Bundle;" "getInt" "(~String;)I"
                      (dex-sget-object "~AppWidgetManager;" "EXTRA_APPWIDGET_ID" "~String;"))
                    (dex-invoke-virtual extras "~Bundle;" "getBundle" "(~String;)~Bundle;"
                      (dex-sget-object "~AppWidgetManager;" "EXTRA_APPWIDGET_OPTIONS" "~String;"))))
                (if (dex-if-nez (dex-invoke-virtual
                                  (dex-sget-object "~AppWidgetManager;" "ACTION_APPWIDGET_ENABLED" "~String;")
                                  "~String;" "equals" "(~Object;)Z" action))
                  (java-self "onEnabled" this context)
                  (if (dex-if-nez (dex-invoke-virtual
                                    (dex-sget-object "~AppWidgetManager;" "ACTION_APPWIDGET_DISABLED"
                                      "~String;") "~String;" "equals" "(~Object;)Z" action))
                    (java-self "onDisabled" this context)
                    (when (and
                            (dex-if-nez (dex-invoke-virtual
                                          (dex-sget-object "~AppWidgetManager;" "ACTION_APPWIDGET_RESTORED"
                                            "~String;") "~String;" "equals" "(~Object;)Z" action))
                            (dex-if-nez extras))
                      (let ((old-ids (dex-invoke-virtual extras "~Bundle;" "getIntArray" "(~String;)[I"
                                       (dex-sget-object "~AppWidgetManager;" "EXTRA_APPWIDGET_OLD_IDS"
                                         "~String;"))))
                        (let ((new-ids (dex-invoke-virtual extras "~Bundle;" "getIntArray" "(~String;)[I"
                                         (dex-sget-object "~AppWidgetManager;" "EXTRA_APPWIDGET_IDS"
                                           "~String;"))))
                          (when (and (dex-if-nez old-ids) (dex-if-gtz (dex-array-length old-ids)))
                            (progn
                              (java-self "onRestored" this context old-ids new-ids)
                              (java-self "onUpdate" this context manager new-ids)))))))))))))))
  (:method "onUpdate" "(~Context;~AppWidgetManager;[I)V" (context app-widget-manager app-widget-ids) (:public))
  (:method "onAppWidgetOptionsChanged" "(~Context;~AppWidgetManager;I~Bundle;)V"
      (context app-widget-manager app-widget-id new-options) (:public))
  (:method "onDeleted" "(~Context;[I)V" (context app-widget-ids) (:public))
  (:method "onEnabled" "(~Context;)V" (context) (:public))
  (:method "onDisabled" "(~Context;)V" (context) (:public))
  (:method "onRestored" "(~Context;[I[I)V" (context old-widget-ids new-widget-ids) (:public)))
