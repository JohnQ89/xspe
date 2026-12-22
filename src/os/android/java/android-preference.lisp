;;;; android-preference.lisp - Java classes of android-preference, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/preference/PreferenceManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/preference/PreferenceManager.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getDefaultSharedPreferencesName" "(Landroid/content/Context;)Ljava/lang/String;" (context)
      (:public :static)
    (java-return (java-string
                   ("Ljava/lang/String;" (dex-invoke-virtual context "Landroid/content/Context;"
                                           "getPackageName" "()Ljava/lang/String;")) "_preferences")))
  (:method "getDefaultSharedPreferences" "(Landroid/content/Context;)Landroid/content/SharedPreferences;"
      (context) (:public :static)
    (java-return (dex-invoke-virtual context "Landroid/content/Context;" "getSharedPreferences"
                   "(Ljava/lang/String;I)Landroid/content/SharedPreferences;"
                   (dex-invoke-static :self "getDefaultSharedPreferencesName"
                     "(Landroid/content/Context;)Ljava/lang/String;" context)
                   (dex-sget "Landroid/content/Context;" "MODE_PRIVATE" "I")))))
