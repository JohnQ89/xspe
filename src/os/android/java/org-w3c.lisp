;;;; org-w3c.lisp - Java classes of org-w3c, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Lorg/w3c/dom/Document;"
  (:foreign 1)
  (:todo "getDocumentElement" "()Lorg/w3c/dom/Element;" () ()))
(java-class "Lorg/w3c/dom/Element;"
  (:foreign 1)
  (:todo "getAttribute" "(Ljava/lang/String;)Ljava/lang/String;" (a0) ())
  (:todo "getFirstChild" "()Lorg/w3c/dom/Node;" () ())
  (:todo "getTagName" "()Ljava/lang/String;" () ())
  (:todo "getTextContent" "()Ljava/lang/String;" () ()))
(java-class "Lorg/w3c/dom/Node;" (:foreign 1) (:todo "getNextSibling" "()Lorg/w3c/dom/Node;" () ()))
