;;;; android-drm.lisp - Java classes of android-drm, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports ("android/content/" "Context") ("java/lang/" "Object"))
(java-class "Landroid/drm/DrmManagerClient;"
  (:super "~Object;" :interfaces ("Ljava/lang/AutoCloseable;") :access (:public) :source t)
  (:method "<init>" "(~Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V"))
  (:method "close" "()V" () (:public))
  (:method "release" "()V" () (:public)))
