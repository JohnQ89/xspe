;;;; android-preference.lisp - Java classes of android-preference, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports ("android/content/" "Context" "SharedPreferences") ("java/lang/" "Object" "String"))
(java-class "Landroid/preference/PreferenceManager;"
  (:super "~Object;" :access (:public) :source t)
  (:super-init "()V" () (:private :constructor))
  (:method "getDefaultSharedPreferencesName" "(~Context;)~String;" (context) (:public :static)
    (java-return (java-string
                   ("~String;" (dex-invoke-virtual context "~Context;" "getPackageName" "()~String;"))
                   "_preferences")))
  (:method "getDefaultSharedPreferences" "(~Context;)~SharedPreferences;" (context) (:public :static)
    (java-return (dex-invoke-virtual context "~Context;" "getSharedPreferences"
                   "(~String;I)~SharedPreferences;" (java-static "getDefaultSharedPreferencesName" context)
                   (dex-sget "~Context;" "MODE_PRIVATE" "I")))))
