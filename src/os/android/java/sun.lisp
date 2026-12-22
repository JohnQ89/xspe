;;;; sun.lisp - Java classes of sun, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Lsun/misc/Unsafe;"
  (:foreign 1)
  (:todo "arrayBaseOffset" "(Ljava/lang/Class;)I" (a0) ())
  (:todo "copyMemory" "(Ljava/lang/Object;JLjava/lang/Object;JJ)V" (a0 a1 a2 a3 a4) ())
  (:todo "getByte" "(J)B" (a0) ())
  (:todo "getInt" "(J)I" (a0) ())
  (:todo "getLong" "(J)J" (a0) ())
  (:todo "getShort" "(J)S" (a0) ())
  (:todo "putByte" "(JB)V" (a0 a1) ())
  (:todo "putInt" "(JI)V" (a0 a1) ())
  (:todo "putLong" "(JJ)V" (a0 a1) ())
  (:todo "putShort" "(JS)V" (a0 a1) ()))
