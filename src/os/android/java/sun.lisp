;;;; sun.lisp - Java classes of sun, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports ("java/lang/" "Class" "Object"))
(java-class "Lsun/misc/Unsafe;"
  (:foreign 1)
  (:stub "arrayBaseOffset" "(~Class;)I")
  (:stub "copyMemory" "(~Object;J~Object;JJ)V")
  (:stub "getByte" "(J)B")
  (:stub "getInt" "(J)I")
  (:stub "getLong" "(J)J")
  (:stub "getShort" "(J)S")
  (:stub "putByte" "(JB)V")
  (:stub "putInt" "(JI)V")
  (:stub "putLong" "(JJ)V")
  (:stub "putShort" "(JS)V"))
