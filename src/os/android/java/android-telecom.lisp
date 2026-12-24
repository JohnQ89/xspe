;;;; android-telecom.lisp - Java classes of android-telecom, their methods' bodies in DEX constructs (tools/dexpar).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports ("java/lang/" "Object"))
(java-class "Landroid/telecom/TelecomManager;"
  (:super "~Object;" :access (:public) :source t)
  (:super-init "()V" () (:private :constructor)))
