;;;; org-w3c.lisp - Java classes of org-w3c, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports ("java/lang/" "String") ("org/w3c/dom/" "Document" "Element" "Node"))
(java-class "~Document;" (:foreign 1) (:stub "getDocumentElement" "()~Element;"))
(java-class "~Element;"
  (:foreign 1)
  (:stub "getAttribute" "(~String;)~String;")
  (:stub "getFirstChild" "()~Node;")
  (:stub "getTagName" "()~String;")
  (:stub "getTextContent" "()~String;"))
(java-class "~Node;" (:foreign 1) (:stub "getNextSibling" "()~Node;"))
