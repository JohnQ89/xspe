;;;; android-drm.lisp - Java classes of android-drm, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/drm/DrmManagerClient;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/AutoCloseable;") :access (:public)
    :source "android/drm/DrmManagerClient.java")
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "close" "()V" () (:public))
  (:method "release" "()V" () (:public)))
