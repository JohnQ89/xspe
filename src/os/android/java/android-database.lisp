;;;; android-database.lisp - Java classes of android-database, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/database/AbstractCursor;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/database/Cursor;") :access (:public :abstract)
    :source "android/database/AbstractCursor.java")
  (:field "mPos" "I" (:protected))
  (:field "mClosed" "Z" (:protected))
  (:field "contentObservers" "Ljava/util/ArrayList;" (:private :final))
  (:field "dataSetObservers" "Ljava/util/ArrayList;" (:private :final))
  (:field "notifyUri" "Landroid/net/Uri;" (:private))
  (:field "extras" "Landroid/os/Bundle;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "mPos" "I" -1)
    (java-set-field "contentObservers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "dataSetObservers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "extras" "Landroid/os/Bundle;"
      (dex-sget-object "Landroid/os/Bundle;" "EMPTY" "Landroid/os/Bundle;")))
  (:method "getCount" "()I" () (:public :abstract))
  (:method "getColumnNames" "()[Ljava/lang/String;" () (:public :abstract))
  (:method "getString" "(I)Ljava/lang/String;" (column) (:public :abstract))
  (:method "getShort" "(I)S" (column) (:public :abstract))
  (:method "getInt" "(I)I" (column) (:public :abstract))
  (:method "getLong" "(I)J" (column) (:public :abstract))
  (:method "getFloat" "(I)F" (column) (:public :abstract))
  (:method "getDouble" "(I)D" (column) (:public :abstract))
  (:method "isNull" "(I)Z" (column) (:public :abstract))
  (:method "getType" "(I)I" (column) (:public)
    (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_STRING" "I")))
  (:method "getBlob" "(I)[B" (column) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "getBlob is not supported"))))
  (:method "onMove" "(II)Z" (old-position new-position) (:public) (java-return 1))
  (:method "getColumnCount" "()I" () (:public)
    (java-return (dex-array-length (dex-invoke-virtual this :self "getColumnNames" "()[Ljava/lang/String;"))))
  (:method "deactivate" "()V" () (:public))
  (:method "requery" "()Z" () (:public) (java-return 1))
  (:method "isClosed" "()Z" () (:public) (java-return (java-field "mClosed" "Z")))
  (:method "close" "()V" () (:public)
    (java-set-field "mClosed" "Z" 1)
    (dex-invoke-virtual (java-field "contentObservers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
      "clear" "()V"))
  (:method "copyStringToBuffer" "(ILandroid/database/CharArrayBuffer;)V" (column-index buffer) (:public)
    (let ((s (dex-invoke-virtual this :self "getString" "(I)Ljava/lang/String;" column-index)))
      (let ((c (if (dex-if-nez s)
                 (dex-invoke-virtual s "Ljava/lang/String;" "toCharArray" "()[C")
                 (dex-new-array "[C" 0))))
        (if (or
              (dex-if-eqz (dex-iget-object buffer "Landroid/database/CharArrayBuffer;" "data" "[C"))
              (dex-if-lt
                (dex-array-length (dex-iget-object buffer "Landroid/database/CharArrayBuffer;" "data" "[C"))
                (dex-array-length c)))
          (dex-iput-object buffer "Landroid/database/CharArrayBuffer;" "data" "[C" c)
          (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V" c 0
            (dex-iget-object buffer "Landroid/database/CharArrayBuffer;" "data" "[C") 0 (dex-array-length c)))
        (dex-iput buffer "Landroid/database/CharArrayBuffer;" "sizeCopied" "I" (dex-array-length c)))))
  (:method "getPosition" "()I" () (:public :final) (java-return (java-field "mPos" "I")))
  (:method "moveToPosition" "(I)Z" (position) (:public :final)
    (let ((count (dex-invoke-virtual this :self "getCount" "()I")))
      (when (dex-if-ge position count) (progn (java-set-field "mPos" "I" count) (java-return 0)))
      (when (dex-if-ltz position) (progn (java-set-field "mPos" "I" -1) (java-return 0)))
      (when (dex-if-eq position (java-field "mPos" "I")) (java-return 1))
      (let ((ok (dex-invoke-virtual this :self "onMove" "(II)Z" (java-field "mPos" "I") position)))
        (java-set-field "mPos" "I" (if (dex-if-nez ok) position -1))
        (java-return ok))))
  (:method "move" "(I)Z" (offset) (:public :final)
    (java-return (dex-invoke-virtual this :self "moveToPosition" "(I)Z"
                   (dex-add-int (java-field "mPos" "I") offset))))
  (:method "moveToFirst" "()Z" () (:public :final)
    (java-return (dex-invoke-virtual this :self "moveToPosition" "(I)Z" 0)))
  (:method "moveToLast" "()Z" () (:public :final)
    (java-return (dex-invoke-virtual this :self "moveToPosition" "(I)Z"
                   (dex-sub-int (dex-invoke-virtual this :self "getCount" "()I") 1))))
  (:method "moveToNext" "()Z" () (:public :final)
    (java-return (dex-invoke-virtual this :self "moveToPosition" "(I)Z"
                   (dex-add-int (java-field "mPos" "I") 1))))
  (:method "moveToPrevious" "()Z" () (:public :final)
    (java-return (dex-invoke-virtual this :self "moveToPosition" "(I)Z"
                   (dex-sub-int (java-field "mPos" "I") 1))))
  (:method "isFirst" "()Z" () (:public :final)
    (java-return (b2i (and
                        (dex-if-eqz (java-field "mPos" "I"))
                        (dex-if-nez (dex-invoke-virtual this :self "getCount" "()I"))))))
  (:method "isLast" "()Z" () (:public :final)
    (let ((c (dex-invoke-virtual this :self "getCount" "()I")))
      (java-return (b2i (and (dex-if-eq (java-field "mPos" "I") (dex-sub-int c 1)) (dex-if-nez c))))))
  (:method "isBeforeFirst" "()Z" () (:public :final)
    (java-return (b2i (or
                        (dex-if-eqz (dex-invoke-virtual this :self "getCount" "()I"))
                        (dex-if-eq (java-field "mPos" "I") -1)))))
  (:method "isAfterLast" "()Z" () (:public :final)
    (java-return (b2i (or
                        (dex-if-eqz (dex-invoke-virtual this :self "getCount" "()I"))
                        (dex-if-eq (java-field "mPos" "I") (dex-invoke-virtual this :self "getCount" "()I"))))))
  (:method "getColumnIndex" "(Ljava/lang/String;)I" (column-name) (:public)
    (let ((period (dex-invoke-virtual column-name "Ljava/lang/String;" "lastIndexOf" "(I)I" 46)))
      (when (dex-if-ne period -1)
        (setq column-name (dex-invoke-virtual column-name "Ljava/lang/String;" "substring"
                            "(I)Ljava/lang/String;" (dex-add-int period 1))))
      (let ((names (dex-invoke-virtual this :self "getColumnNames" "()[Ljava/lang/String;")))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length names)) (setq i (dex-add-int i 1)))
            (when (dex-if-nez (dex-invoke-virtual (dex-aget-object names i) "Ljava/lang/String;"
                                "equalsIgnoreCase" "(Ljava/lang/String;)Z" column-name))
              (java-return i))))
        (java-return -1))))
  (:method "getColumnIndexOrThrow" "(Ljava/lang/String;)I" (column-name) (:public)
    (let ((i (dex-invoke-virtual this :self "getColumnIndex" "(Ljava/lang/String;)I" column-name)))
      (when (dex-if-ltz i)
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "column '" ("Ljava/lang/String;" column-name)
                       "' does not exist. Available columns: "
                       ("Ljava/lang/String;" (dex-invoke-static "Ljava/util/Arrays;" "toString"
                                               "([Ljava/lang/Object;)Ljava/lang/String;"
                                               (dex-invoke-virtual this :self "getColumnNames"
                                                 "()[Ljava/lang/String;")))))))
      (java-return i)))
  (:method "getColumnName" "(I)Ljava/lang/String;" (column-index) (:public)
    (java-return (dex-aget-object (dex-invoke-virtual this :self "getColumnNames" "()[Ljava/lang/String;")
                   column-index)))
  (:method "registerContentObserver" "(Landroid/database/ContentObserver;)V" (observer) (:public)
    (dex-invoke-virtual (java-field "contentObservers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" observer))
  (:method "unregisterContentObserver" "(Landroid/database/ContentObserver;)V" (observer) (:public)
    (dex-invoke-virtual (java-field "contentObservers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
      "remove" "(Ljava/lang/Object;)Z" observer))
  (:method "registerDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public)
    (dex-invoke-virtual (java-field "dataSetObservers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" observer))
  (:method "unregisterDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public)
    (dex-invoke-virtual (java-field "dataSetObservers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
      "remove" "(Ljava/lang/Object;)Z" observer))
  (:method "onChange" "(Z)V" (self-change) (:protected)
    (java-for-each (o "Ljava/util/ArrayList;"
                     (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                       (java-field "contentObservers" "Ljava/util/ArrayList;"))
                     :as "Landroid/database/ContentObserver;" :by dex-invoke-virtual)
      (dex-invoke-virtual o "Landroid/database/ContentObserver;" "dispatchChange" "(ZLandroid/net/Uri;)V"
        self-change 0)))
  (:method "setNotificationUri" "(Landroid/content/ContentResolver;Landroid/net/Uri;)V" (cr notify-uri)
      (:public)
    (java-set-field "notifyUri" "Landroid/net/Uri;" notify-uri))
  (:method "getNotificationUri" "()Landroid/net/Uri;" () (:public)
    (java-return (java-field "notifyUri" "Landroid/net/Uri;")))
  (:method "getWantsAllOnMoveCalls" "()Z" () (:public) (java-return 0))
  (:method "setExtras" "(Landroid/os/Bundle;)V" (extras) (:public)
    (java-set-field "extras" "Landroid/os/Bundle;"
      (if (dex-if-nez extras) extras (dex-sget-object "Landroid/os/Bundle;" "EMPTY" "Landroid/os/Bundle;"))))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "respond" "(Landroid/os/Bundle;)Landroid/os/Bundle;" (extras) (:public)
    (java-return (dex-sget-object "Landroid/os/Bundle;" "EMPTY" "Landroid/os/Bundle;")))
  (:method "checkPosition" "()V" () (:protected)
    (when (or
            (dex-if-eq (java-field "mPos" "I") -1)
            (dex-if-eq (java-field "mPos" "I") (dex-invoke-virtual this :self "getCount" "()I")))
      (dex-throw (java-new "Landroid/database/CursorIndexOutOfBoundsException;" "(II)V"
                   (java-field "mPos" "I") (dex-invoke-virtual this :self "getCount" "()I"))))))
(java-class "Landroid/database/AbstractWindowedCursor;"
  (:super "Landroid/database/AbstractCursor;" :interfaces ("Landroid/database/CrossProcessCursor;")
    :access (:public :abstract) :source "android/database/AbstractWindowedCursor.java")
  (:field "mWindow" "Landroid/database/CursorWindow;" (:protected))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/AbstractCursor;" "<init>" "()V"))
  (:method "getCount" "()I" () (:public :abstract))
  (:method "getBlob" "(I)[B" (column-index) (:public)
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (java-return (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
                   "Landroid/database/CursorWindow;" "getBlob" "(II)[B"
                   (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I") column-index)))
  (:method "getString" "(I)Ljava/lang/String;" (column-index) (:public)
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (java-return (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
                   "Landroid/database/CursorWindow;" "getString" "(II)Ljava/lang/String;"
                   (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I") column-index)))
  (:method "copyStringToBuffer" "(ILandroid/database/CharArrayBuffer;)V" (column-index buffer) (:public)
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
      "Landroid/database/CursorWindow;" "copyStringToBuffer" "(IILandroid/database/CharArrayBuffer;)V"
      (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I") column-index buffer))
  (:method "getShort" "(I)S" (column-index) (:public)
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (java-return (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
                   "Landroid/database/CursorWindow;" "getShort" "(II)S"
                   (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I") column-index)))
  (:method "getInt" "(I)I" (column-index) (:public)
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (java-return (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
                   "Landroid/database/CursorWindow;" "getInt" "(II)I"
                   (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I") column-index)))
  (:method "getLong" "(I)J" (column-index) (:public)
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (java-return (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
                   "Landroid/database/CursorWindow;" "getLong" "(II)J"
                   (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I") column-index)))
  (:method "getFloat" "(I)F" (column-index) (:public)
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (java-return (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
                   "Landroid/database/CursorWindow;" "getFloat" "(II)F"
                   (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I") column-index)))
  (:method "getDouble" "(I)D" (column-index) (:public)
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (java-return (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
                   "Landroid/database/CursorWindow;" "getDouble" "(II)D"
                   (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I") column-index)))
  (:method "isNull" "(I)Z" (column-index) (:public)
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (java-return (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
                   "Landroid/database/CursorWindow;" "isNull" "(II)Z"
                   (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I") column-index)))
  (:method "getType" "(I)I" (column-index) (:public)
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (java-return (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
                   "Landroid/database/CursorWindow;" "getType" "(II)I"
                   (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I") column-index)))
  (:method "checkPosition" "()V" () (:protected)
    (dex-invoke-super this "Landroid/database/AbstractCursor;" "checkPosition" "()V")
    (when (dex-if-eqz (java-field "mWindow" "Landroid/database/CursorWindow;"))
      (dex-throw (java-new "Landroid/database/StaleDataException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Attempting to access a closed CursorWindow.")))))
  (:method "getWindow" "()Landroid/database/CursorWindow;" () (:public)
    (java-return (java-field "mWindow" "Landroid/database/CursorWindow;")))
  (:method "setWindow" "(Landroid/database/CursorWindow;)V" (window) (:public)
    (when (dex-if-eq window (java-field "mWindow" "Landroid/database/CursorWindow;")) (java-return))
    (when (dex-if-nez (java-field "mWindow" "Landroid/database/CursorWindow;"))
      (dex-invoke-virtual (java-field "mWindow" "Landroid/database/CursorWindow;")
        "Landroid/database/CursorWindow;" "close" "()V"))
    (java-set-field "mWindow" "Landroid/database/CursorWindow;" window))
  (:method "hasWindow" "()Z" () (:public)
    (java-return (b2i (dex-if-nez (java-field "mWindow" "Landroid/database/CursorWindow;")))))
  (:method "onMove" "(II)Z" (old-position new-position) (:public) (java-return 1))
  (:method "fillWindow" "(ILandroid/database/CursorWindow;)V" (position window) (:public)
    (when (or (dex-if-ltz position) (dex-if-ge position (dex-invoke-virtual this :self "getCount" "()I")))
      (java-return))
    (let ((old-pos (dex-invoke-virtual this :self "getPosition" "()I")))
      (let ((columns (dex-invoke-virtual this :self "getColumnCount" "()I")))
        (dex-invoke-virtual window "Landroid/database/CursorWindow;" "clear" "()V")
        (dex-invoke-virtual window "Landroid/database/CursorWindow;" "setStartPosition" "(I)V" position)
        (dex-invoke-virtual window "Landroid/database/CursorWindow;" "setNumColumns" "(I)Z" columns)
        (when (dex-if-nez (dex-invoke-virtual this :self "moveToPosition" "(I)Z" position))
          (block break-1
            (loop
              (block continue-2
                (progn
                  (when (not (dex-if-nez (dex-invoke-virtual window "Landroid/database/CursorWindow;"
                                           "allocRow" "()Z")))
                    (return-from break-1))
                  (let ((row (dex-invoke-virtual this :self "getPosition" "()I")))
                    (let ((ok 1))
                      (let* ((i 0))
                        (java-loop ((and (dex-if-lt i columns) (dex-if-nez ok)) (setq i (dex-add-int i 1)))
                          (block break-5
                            (let ((%switch-6 (dex-invoke-virtual this :self "getType" "(I)I" i)))
                              (tagbody
                                (dex-sparse-switch %switch-6 ((0) case-7) ((1) case-8) ((2) case-9)
                                  ((4) case-10) (:default case-11))
                                case-7
                                (setq ok (dex-invoke-virtual window "Landroid/database/CursorWindow;"
                                           "putNull" "(II)Z" row i))
                                (return-from break-5)
                                case-8
                                (setq ok (dex-invoke-virtual window "Landroid/database/CursorWindow;"
                                           "putLong" "(JII)Z"
                                           (dex-invoke-virtual this :self "getLong" "(I)J" i) row i))
                                (return-from break-5)
                                case-9
                                (setq ok (dex-invoke-virtual window "Landroid/database/CursorWindow;"
                                           "putDouble" "(DII)Z"
                                           (dex-invoke-virtual this :self "getDouble" "(I)D" i) row i))
                                (return-from break-5)
                                case-10
                                (let ((b (dex-invoke-virtual this :self "getBlob" "(I)[B" i)))
                                  (setq ok (if (dex-if-nez b)
                                             (dex-invoke-virtual window "Landroid/database/CursorWindow;"
                                               "putBlob" "([BII)Z" b row i)
                                             (dex-invoke-virtual window "Landroid/database/CursorWindow;"
                                               "putNull" "(II)Z" row i))))
                                (return-from break-5)
                                case-11
                                (let ((s (dex-invoke-virtual this :self "getString" "(I)Ljava/lang/String;" i)))
                                  (setq ok (if (dex-if-nez s)
                                             (dex-invoke-virtual window "Landroid/database/CursorWindow;"
                                               "putString" "(Ljava/lang/String;II)Z" s row i)
                                             (dex-invoke-virtual window "Landroid/database/CursorWindow;"
                                               "putNull" "(II)Z" row i))))
                                (return-from break-5))))))
                      (when (not (dex-if-nez ok))
                        (progn
                          (dex-invoke-virtual window "Landroid/database/CursorWindow;" "freeLastRow" "()V")
                          (return-from break-1)))))))
              (unless (dex-if-nez (dex-invoke-virtual this :self "moveToNext" "()Z")) (return-from break-1)))))
        (dex-invoke-virtual this :self "moveToPosition" "(I)Z" old-pos))))
  (:method "close" "()V" () (:public)
    (dex-invoke-super this "Landroid/database/AbstractCursor;" "close" "()V")
    (dex-invoke-virtual this :self "setWindow" "(Landroid/database/CursorWindow;)V" 0)))
(java-class "Landroid/database/CharArrayBuffer;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/database/CharArrayBuffer.java")
  (:field "data" "[C" (:public))
  (:field "sizeCopied" "I" (:public))
  (:method "<init>" "(I)V" (size) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "data" "[C" (dex-new-array "[C" size)))
  (:method "<init>" "([C)V" (buf) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "data" "[C" buf)))
(java-class "Landroid/database/ContentObserver;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/database/ContentObserver.java")
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:method "<init>" "(Landroid/os/Handler;)V" (handler) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handler" "Landroid/os/Handler;" handler))
  (:method "deliverSelfNotifications" "()Z" () (:public) (java-return 0))
  (:method "onChange" "(Z)V" (self-change) (:public))
  (:method "onChange" "(ZLandroid/net/Uri;)V" (self-change uri) (:public)
    (dex-invoke-virtual this :self "onChange" "(Z)V" self-change))
  (:method "onChange" "(ZLandroid/net/Uri;I)V" (self-change uri flags) (:public)
    (dex-invoke-virtual this :self "onChange" "(ZLandroid/net/Uri;)V" self-change uri))
  (:method "onChange" "(ZLjava/util/Collection;I)V" (self-change uris flags) (:public)
    (java-for-each (u "Ljava/util/Collection;" uris :as "Landroid/net/Uri;")
      (dex-invoke-virtual this :self "onChange" "(ZLandroid/net/Uri;I)V" self-change u flags)))
  (:method "dispatchChange" "(Z)V" (self-change) (:public :final)
    (dex-invoke-virtual this :self "dispatchChange" "(ZLandroid/net/Uri;)V" self-change 0))
  (:method "dispatchChange" "(ZLandroid/net/Uri;)V" (self-change uri) (:public :final)
    (dex-invoke-virtual this :self "dispatchChange" "(ZLandroid/net/Uri;I)V" self-change uri 0))
  (:method "dispatchChange" "(ZLandroid/net/Uri;I)V" (self-change uri flags) (:public :final)
    (if (dex-if-eqz (java-field "handler" "Landroid/os/Handler;"))
      (dex-invoke-virtual this :self "onChange" "(ZLandroid/net/Uri;I)V" self-change uri flags)
      (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-direct :self "lambda$dispatchChange$0" "(ZLandroid/net/Uri;I)V") this self-change uri flags))))
  (:method "lambda$dispatchChange$0" "(ZLandroid/net/Uri;I)V" (self-change uri flags) (:private :synthetic)
    (dex-invoke-virtual this :self "onChange" "(ZLandroid/net/Uri;I)V" self-change uri flags)))
(java-class "Landroid/database/CrossProcessCursor;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/database/Cursor;")
    :access (:public :abstract :interface) :source "android/database/CrossProcessCursor.java")
  (:method "getWindow" "()Landroid/database/CursorWindow;" () (:public :abstract))
  (:method "fillWindow" "(ILandroid/database/CursorWindow;)V" (position window) (:public :abstract))
  (:method "onMove" "(II)Z" (old-position new-position) (:public :abstract)))
(java-class "Landroid/database/Cursor;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/io/Closeable;") :access (:public :abstract :interface)
    :source "android/database/Cursor.java")
  (:field "FIELD_TYPE_NULL" "I" (:public :static :final) 0)
  (:field "FIELD_TYPE_INTEGER" "I" (:public :static :final) 1)
  (:field "FIELD_TYPE_FLOAT" "I" (:public :static :final) 2)
  (:field "FIELD_TYPE_STRING" "I" (:public :static :final) 3)
  (:field "FIELD_TYPE_BLOB" "I" (:public :static :final) 4)
  (:method "getCount" "()I" () (:public :abstract))
  (:method "getPosition" "()I" () (:public :abstract))
  (:method "move" "(I)Z" (offset) (:public :abstract))
  (:method "moveToPosition" "(I)Z" (position) (:public :abstract))
  (:method "moveToFirst" "()Z" () (:public :abstract))
  (:method "moveToLast" "()Z" () (:public :abstract))
  (:method "moveToNext" "()Z" () (:public :abstract))
  (:method "moveToPrevious" "()Z" () (:public :abstract))
  (:method "isFirst" "()Z" () (:public :abstract))
  (:method "isLast" "()Z" () (:public :abstract))
  (:method "isBeforeFirst" "()Z" () (:public :abstract))
  (:method "isAfterLast" "()Z" () (:public :abstract))
  (:method "getColumnIndex" "(Ljava/lang/String;)I" (column-name) (:public :abstract))
  (:method "getColumnIndexOrThrow" "(Ljava/lang/String;)I" (column-name) (:public :abstract))
  (:method "getColumnName" "(I)Ljava/lang/String;" (column-index) (:public :abstract))
  (:method "getColumnNames" "()[Ljava/lang/String;" () (:public :abstract))
  (:method "getColumnCount" "()I" () (:public :abstract))
  (:method "getBlob" "(I)[B" (column-index) (:public :abstract))
  (:method "getString" "(I)Ljava/lang/String;" (column-index) (:public :abstract))
  (:method "copyStringToBuffer" "(ILandroid/database/CharArrayBuffer;)V" (column-index buffer)
      (:public :abstract))
  (:method "getShort" "(I)S" (column-index) (:public :abstract))
  (:method "getInt" "(I)I" (column-index) (:public :abstract))
  (:method "getLong" "(I)J" (column-index) (:public :abstract))
  (:method "getFloat" "(I)F" (column-index) (:public :abstract))
  (:method "getDouble" "(I)D" (column-index) (:public :abstract))
  (:method "getType" "(I)I" (column-index) (:public :abstract))
  (:method "isNull" "(I)Z" (column-index) (:public :abstract))
  (:method "deactivate" "()V" () (:public :abstract))
  (:method "requery" "()Z" () (:public :abstract))
  (:method "close" "()V" () (:public :abstract))
  (:method "isClosed" "()Z" () (:public :abstract))
  (:method "registerContentObserver" "(Landroid/database/ContentObserver;)V" (observer) (:public :abstract))
  (:method "unregisterContentObserver" "(Landroid/database/ContentObserver;)V" (observer) (:public :abstract))
  (:method "registerDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public :abstract))
  (:method "unregisterDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public :abstract))
  (:method "setNotificationUri" "(Landroid/content/ContentResolver;Landroid/net/Uri;)V" (cr uri)
      (:public :abstract))
  (:method "setNotificationUris" "(Landroid/content/ContentResolver;Ljava/util/List;)V" (cr uris) (:public)
    (when (not (dex-if-nez (dex-invoke-interface uris "Ljava/util/List;" "isEmpty" "()Z")))
      (dex-invoke-interface this :self "setNotificationUri"
        "(Landroid/content/ContentResolver;Landroid/net/Uri;)V" cr
        (dex-check-cast "Landroid/net/Uri;"
          (dex-invoke-interface uris "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0)))))
  (:method "getNotificationUri" "()Landroid/net/Uri;" () (:public :abstract))
  (:method "getNotificationUris" "()Ljava/util/List;" () (:public)
    (let ((u (dex-invoke-interface this :self "getNotificationUri" "()Landroid/net/Uri;")))
      (java-return (if (dex-if-nez u)
                     (dex-invoke-static "Ljava/util/List;" "of" "(Ljava/lang/Object;)Ljava/util/List;" u)
                     0))))
  (:method "getWantsAllOnMoveCalls" "()Z" () (:public :abstract))
  (:method "setExtras" "(Landroid/os/Bundle;)V" (extras) (:public :abstract))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public :abstract))
  (:method "respond" "(Landroid/os/Bundle;)Landroid/os/Bundle;" (extras) (:public :abstract)))
(java-class "Landroid/database/CursorIndexOutOfBoundsException;"
  (:super "Ljava/lang/IndexOutOfBoundsException;" :access (:public)
    :source "android/database/CursorIndexOutOfBoundsException.java")
  (:method "<init>" "(II)V" (index size) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/IndexOutOfBoundsException;" "<init>" "(Ljava/lang/String;)V"
      (java-string "Index " ("I" index) " requested, with a size of " ("I" size))))
  (:method "<init>" "(Ljava/lang/String;)V" (desc) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/IndexOutOfBoundsException;" "<init>" "(Ljava/lang/String;)V" desc)))
(java-class "Landroid/database/CursorWindow;"
  (:super "Landroid/database/sqlite/SQLiteClosable;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/database/CursorWindow.java")
  (:field "DEFAULT_SIZE" "J" (:private :static :final) 2097152)
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "capacity" "J" (:private :final))
  (:field "used" "J" (:private))
  (:field "startPos" "I" (:private))
  (:field "numColumns" "I" (:private))
  (:field "rows" "Ljava/util/ArrayList;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;J)V" name
      (dex-sget-wide :self "DEFAULT_SIZE" "J")))
  (:method "<init>" "(Ljava/lang/String;J)V" (name window-size-bytes) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteClosable;" "<init>" "()V")
    (java-set-field "rows" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (when (dex-if-ltz (dex-cmp-long window-size-bytes (dex-int-to-long 0)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Window size cannot be less than 0"))))
    (java-set-field "name" "Ljava/lang/String;"
      (if (and
            (dex-if-nez name)
            (not (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "isEmpty" "()Z"))))
        name
        (dex-const-string "<unnamed>")))
    (java-set-field "capacity" "J" window-size-bytes))
  (:method "<init>" "(Z)V" (local-window) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;)V" 0))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "getStartPosition" "()I" () (:public) (java-return (java-field "startPos" "I")))
  (:method "setStartPosition" "(I)V" (pos) (:public) (java-set-field "startPos" "I" pos))
  (:method "getNumRows" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "clear" "()V" () (:public)
    (java-set-field "startPos" "I" 0)
    (java-set-field "numColumns" "I" 0)
    (java-set-field "used" "J" (dex-int-to-long 0))
    (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V"))
  (:method "setNumColumns" "(I)Z" (column-num) (:public)
    (when (and
            (not (dex-if-nez (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;")
                               "Ljava/util/ArrayList;" "isEmpty" "()Z")))
            (dex-if-ne column-num (java-field "numColumns" "I")))
      (java-return 0))
    (java-set-field "numColumns" "I" column-num)
    (java-return 1))
  (:method "allocRow" "()Z" () (:public)
    (let ((size (dex-mul-long 8 (dex-int-to-long (java-field "numColumns" "I")))))
      (when (dex-if-gtz (dex-cmp-long (dex-add-long (java-field "used" "J") size) (java-field "capacity" "J")))
        (java-return 0))
      (java-set-field "used" "J" (dex-add-long (java-field "used" "J") size))
      (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" (dex-new-array "[Ljava/lang/Object;" (java-field "numColumns" "I")))
      (java-return 1)))
  (:method "freeLastRow" "()V" () (:public)
    (when (dex-if-nez (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                        "isEmpty" "()Z"))
      (java-return))
    (let ((row (dex-check-cast "[Ljava/lang/Object;"
                 (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "remove" "(I)Ljava/lang/Object;"
                   (dex-sub-int
                     (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                       "size" "()I") 1)))))
      (java-set-field "used" "J"
        (dex-sub-long (java-field "used" "J") (dex-mul-long 8 (dex-int-to-long (java-field "numColumns" "I")))))
      (java-for-each (v "[Ljava/lang/Object;" row)
        (java-set-field "used" "J"
          (dex-sub-long (java-field "used" "J") (dex-invoke-static :self "sizeOf" "(Ljava/lang/Object;)J" v))))))
  (:method "sizeOf" "(Ljava/lang/Object;)J" (v) (:private :static)
    :form
    (let ((b 0) (s 0))
      (block method
        (when (java-instance b "[B" v) (java-return (dex-int-to-long (dex-array-length b))))
        (when (java-instance s "Ljava/lang/String;" v)
          (java-return (dex-add-long
                         (dex-mul-long 2 (dex-int-to-long (dex-invoke-virtual s "Ljava/lang/String;" "length"
                                                            "()I"))) (dex-int-to-long 1))))
        (java-return (dex-int-to-long 0)))))
  (:method "row" "(I)[Ljava/lang/Object;" (row) (:private)
    (let ((r (dex-sub-int row (java-field "startPos" "I"))))
      (when (or
              (dex-if-ltz r)
              (dex-if-ge r (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;")
                             "Ljava/util/ArrayList;" "size" "()I")))
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Couldn't read row " ("I" row) " from CursorWindow."))))
      (java-return (dex-check-cast "[Ljava/lang/Object;"
                     (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                       "get" "(I)Ljava/lang/Object;" r)))))
  (:method "value" "(II)Ljava/lang/Object;" (row column) (:private)
    (let ((r (dex-invoke-direct this :self "row" "(I)[Ljava/lang/Object;" row)))
      (when (or (dex-if-ltz column) (dex-if-ge column (dex-array-length r)))
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "Couldn't read row " ("I" row) ", col " ("I" column) " from CursorWindow."))))
      (java-return (dex-aget-object r column))))
  (:method "put" "(Ljava/lang/Object;II)Z" (v row column) (:private)
    (let ((r (dex-sub-int row (java-field "startPos" "I"))))
      (when (or
              (or
                (or
                  (dex-if-ltz r)
                  (dex-if-ge r (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "size" "()I")))
                (dex-if-ltz column))
              (dex-if-ge column (java-field "numColumns" "I")))
        (java-return 0))
      (let ((values (dex-check-cast "[Ljava/lang/Object;"
                      (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                        "get" "(I)Ljava/lang/Object;" r))))
        (let ((grow (dex-sub-long (dex-invoke-static :self "sizeOf" "(Ljava/lang/Object;)J" v)
                      (dex-invoke-static :self "sizeOf" "(Ljava/lang/Object;)J"
                        (dex-aget-object values column)))))
          (when (dex-if-gtz (dex-cmp-long (dex-add-long (java-field "used" "J") grow)
                              (java-field "capacity" "J")))
            (java-return 0))
          (java-set-field "used" "J" (dex-add-long (java-field "used" "J") grow))
          (let* ((%array-1 values) (%index-2 column)) (dex-aput-object %array-1 %index-2 v))
          (java-return 1)))))
  (:method "getType" "(II)I" (row column) (:public)
    (let ((v (dex-invoke-direct this :self "value" "(II)Ljava/lang/Object;" row column)))
      (when (dex-if-eqz v) (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_NULL" "I")))
      (when (dex-if-nez (dex-instance-of v "Ljava/lang/Long;"))
        (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_INTEGER" "I")))
      (when (dex-if-nez (dex-instance-of v "Ljava/lang/Double;"))
        (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_FLOAT" "I")))
      (when (dex-if-nez (dex-instance-of v "Ljava/lang/String;"))
        (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_STRING" "I")))
      (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_BLOB" "I"))))
  (:method "isNull" "(II)Z" (row column) (:public)
    (java-return (b2i (dex-if-eqz (dex-invoke-direct this :self "value" "(II)Ljava/lang/Object;" row column)))))
  (:method "getBlob" "(II)[B" (row column) (:public)
    :form
    (let ((s 0))
      (block method
        (let ((v (dex-invoke-direct this :self "value" "(II)Ljava/lang/Object;" row column)))
          (when (or (dex-if-eqz v) (dex-if-nez (dex-instance-of v "[B")))
            (java-return (dex-check-cast "[B" v)))
          (when (java-instance s "Ljava/lang/String;" v)
            (java-return (dex-invoke-virtual s "Ljava/lang/String;" "getBytes"
                           "(Ljava/nio/charset/Charset;)[B"
                           (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8"
                             "Ljava/nio/charset/Charset;"))))
          (dex-throw (java-new "Landroid/database/sqlite/SQLiteException;" "(Ljava/lang/String;)V"
                       (dex-const-string "INTEGER data in getBlob ")))))))
  (:method "getString" "(II)Ljava/lang/String;" (row column) (:public)
    (let ((v (dex-invoke-direct this :self "value" "(II)Ljava/lang/Object;" row column)))
      (when (or (dex-if-eqz v) (dex-if-nez (dex-instance-of v "Ljava/lang/String;")))
        (java-return (dex-check-cast "Ljava/lang/String;" v)))
      (when (or
              (dex-if-nez (dex-instance-of v "Ljava/lang/Long;"))
              (dex-if-nez (dex-instance-of v "Ljava/lang/Double;")))
        (java-return (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")))
      (dex-throw (java-new "Landroid/database/sqlite/SQLiteException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Unable to convert BLOB to string")))))
  (:method "copyStringToBuffer" "(IILandroid/database/CharArrayBuffer;)V" (row column buffer) (:public)
    (when (dex-if-eqz buffer)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "CharArrayBuffer should not be null"))))
    (let ((s (dex-invoke-virtual this :self "getString" "(II)Ljava/lang/String;" row column)))
      (let ((c (if (dex-if-nez s)
                 (dex-invoke-virtual s "Ljava/lang/String;" "toCharArray" "()[C")
                 (dex-new-array "[C" 0))))
        (if (or
              (dex-if-eqz (dex-iget-object buffer "Landroid/database/CharArrayBuffer;" "data" "[C"))
              (dex-if-lt
                (dex-array-length (dex-iget-object buffer "Landroid/database/CharArrayBuffer;" "data" "[C"))
                (dex-array-length c)))
          (dex-iput-object buffer "Landroid/database/CharArrayBuffer;" "data" "[C" c)
          (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V" c 0
            (dex-iget-object buffer "Landroid/database/CharArrayBuffer;" "data" "[C") 0 (dex-array-length c)))
        (dex-iput buffer "Landroid/database/CharArrayBuffer;" "sizeCopied" "I" (dex-array-length c)))))
  (:method "getLong" "(II)J" (row column) (:public)
    :form
    (let ((l 0) (d 0) (s 0))
      (block method
        (let ((v (dex-invoke-direct this :self "value" "(II)Ljava/lang/Object;" row column)))
          (when (dex-if-eqz v) (java-return (dex-int-to-long 0)))
          (when (java-instance l "Ljava/lang/Long;" v)
            (java-return (dex-invoke-virtual l "Ljava/lang/Long;" "longValue" "()J")))
          (when (java-instance d "Ljava/lang/Double;" v)
            (java-return (dex-invoke-virtual d "Ljava/lang/Double;" "longValue" "()J")))
          (when (java-instance s "Ljava/lang/String;" v)
            (dex-try
              (java-return (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;)J"
                             (dex-invoke-virtual s "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
              (:catch ("Ljava/lang/NumberFormatException;") e (java-return (dex-int-to-long 0)))))
          (dex-throw (java-new "Landroid/database/sqlite/SQLiteException;" "(Ljava/lang/String;)V"
                       (dex-const-string "Unable to convert BLOB to long")))))))
  (:method "getDouble" "(II)D" (row column) (:public)
    :form
    (let ((l 0) (d 0) (s 0))
      (block method
        (let ((v (dex-invoke-direct this :self "value" "(II)Ljava/lang/Object;" row column)))
          (when (dex-if-eqz v) (java-return (dex-int-to-double 0)))
          (when (java-instance l "Ljava/lang/Long;" v)
            (java-return (dex-long-to-double (dex-invoke-virtual l "Ljava/lang/Long;" "longValue" "()J"))))
          (when (java-instance d "Ljava/lang/Double;" v)
            (java-return (dex-invoke-virtual d "Ljava/lang/Double;" "doubleValue" "()D")))
          (when (java-instance s "Ljava/lang/String;" v)
            (dex-try
              (java-return (dex-invoke-static "Ljava/lang/Double;" "parseDouble" "(Ljava/lang/String;)D"
                             (dex-invoke-virtual s "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
              (:catch ("Ljava/lang/NumberFormatException;") e (java-return (dex-int-to-double 0)))))
          (dex-throw (java-new "Landroid/database/sqlite/SQLiteException;" "(Ljava/lang/String;)V"
                       (dex-const-string "Unable to convert BLOB to double")))))))
  (:method "getShort" "(II)S" (row column) (:public)
    (java-return (dex-int-to-short (dex-long-to-int (dex-invoke-virtual this :self "getLong" "(II)J" row
                                                      column)))))
  (:method "getInt" "(II)I" (row column) (:public)
    (java-return (dex-long-to-int (dex-invoke-virtual this :self "getLong" "(II)J" row column))))
  (:method "getFloat" "(II)F" (row column) (:public)
    (java-return (dex-double-to-float (dex-invoke-virtual this :self "getDouble" "(II)D" row column))))
  (:method "putBlob" "([BII)Z" (value row column) (:public)
    (java-return (dex-invoke-direct this :self "put" "(Ljava/lang/Object;II)Z"
                   (dex-check-cast "[B" (dex-invoke-virtual value "[B" "clone" "()Ljava/lang/Object;")) row
                   column)))
  (:method "putString" "(Ljava/lang/String;II)Z" (value row column) (:public)
    (java-return (dex-invoke-direct this :self "put" "(Ljava/lang/Object;II)Z" value row column)))
  (:method "putLong" "(JII)Z" (value row column) (:public)
    (java-return (dex-invoke-direct this :self "put" "(Ljava/lang/Object;II)Z"
                   (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value) row column)))
  (:method "putDouble" "(DII)Z" (value row column) (:public)
    (java-return (dex-invoke-direct this :self "put" "(Ljava/lang/Object;II)Z"
                   (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;" value) row column)))
  (:method "putNull" "(II)Z" (row column) (:public)
    (java-return (dex-invoke-direct this :self "put" "(Ljava/lang/Object;II)Z" 0 row column)))
  (:method "onAllReferencesReleased" "()V" () (:protected) (dex-invoke-virtual this :self "clear" "()V"))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string
                   ("Ljava/lang/String;" (dex-invoke-virtual this :self "getName" "()Ljava/lang/String;"))
                   " {"
                   ("I" (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;")
                          "Ljava/util/ArrayList;" "size" "()I")) " rows}")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual this :self "acquireReference" "()V")
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/database/CursorWindow$1;" "()V"))))
(java-class "Landroid/database/CursorWindow$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/database/CursorWindow.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/database/CursorWindow;" (in) (:public)
    (java-return (dex-check-cast "Landroid/database/CursorWindow;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/database/CursorWindow;" (size) (:public)
    (java-return (dex-new-array "[Landroid/database/CursorWindow;" size))))
(java-class "Landroid/database/CursorWrapper;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/database/Cursor;") :access (:public)
    :source "android/database/CursorWrapper.java")
  (:field "mCursor" "Landroid/database/Cursor;" (:protected :final))
  (:method "<init>" "(Landroid/database/Cursor;)V" (cursor) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "mCursor" "Landroid/database/Cursor;" cursor))
  (:method "getWrappedCursor" "()Landroid/database/Cursor;" () (:public)
    (java-return (java-field "mCursor" "Landroid/database/Cursor;")))
  (:method "close" "()V" () (:public)
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "close" "()V"))
  (:method "isClosed" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "isClosed" "()Z")))
  (:method "getCount" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getCount" "()I")))
  (:method "deactivate" "()V" () (:public)
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "deactivate" "()V"))
  (:method "moveToFirst" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "moveToFirst" "()Z")))
  (:method "getColumnCount" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getColumnCount" "()I")))
  (:method "getColumnIndex" "(Ljava/lang/String;)I" (column-name) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getColumnIndex" "(Ljava/lang/String;)I" column-name)))
  (:method "getColumnIndexOrThrow" "(Ljava/lang/String;)I" (column-name) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getColumnIndexOrThrow" "(Ljava/lang/String;)I" column-name)))
  (:method "getColumnName" "(I)Ljava/lang/String;" (column-index) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getColumnName" "(I)Ljava/lang/String;" column-index)))
  (:method "getColumnNames" "()[Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getColumnNames" "()[Ljava/lang/String;")))
  (:method "getDouble" "(I)D" (column-index) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getDouble" "(I)D" column-index)))
  (:method "setExtras" "(Landroid/os/Bundle;)V" (extras) (:public)
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "setExtras" "(Landroid/os/Bundle;)V" extras))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getExtras" "()Landroid/os/Bundle;")))
  (:method "getFloat" "(I)F" (column-index) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getFloat" "(I)F" column-index)))
  (:method "getInt" "(I)I" (column-index) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getInt" "(I)I" column-index)))
  (:method "getLong" "(I)J" (column-index) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getLong" "(I)J" column-index)))
  (:method "getShort" "(I)S" (column-index) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getShort" "(I)S" column-index)))
  (:method "getString" "(I)Ljava/lang/String;" (column-index) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getString" "(I)Ljava/lang/String;" column-index)))
  (:method "copyStringToBuffer" "(ILandroid/database/CharArrayBuffer;)V" (column-index buffer) (:public)
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "copyStringToBuffer" "(ILandroid/database/CharArrayBuffer;)V" column-index buffer))
  (:method "getBlob" "(I)[B" (column-index) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getBlob" "(I)[B" column-index)))
  (:method "getWantsAllOnMoveCalls" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getWantsAllOnMoveCalls" "()Z")))
  (:method "isAfterLast" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "isAfterLast" "()Z")))
  (:method "isBeforeFirst" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "isBeforeFirst" "()Z")))
  (:method "isFirst" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "isFirst" "()Z")))
  (:method "isLast" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "isLast" "()Z")))
  (:method "getType" "(I)I" (column-index) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getType" "(I)I" column-index)))
  (:method "isNull" "(I)Z" (column-index) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "isNull" "(I)Z" column-index)))
  (:method "moveToLast" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "moveToLast" "()Z")))
  (:method "move" "(I)Z" (offset) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "move" "(I)Z" offset)))
  (:method "moveToPosition" "(I)Z" (position) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "moveToPosition" "(I)Z" position)))
  (:method "moveToNext" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "moveToNext" "()Z")))
  (:method "getPosition" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getPosition" "()I")))
  (:method "moveToPrevious" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "moveToPrevious" "()Z")))
  (:method "registerContentObserver" "(Landroid/database/ContentObserver;)V" (observer) (:public)
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "registerContentObserver" "(Landroid/database/ContentObserver;)V" observer))
  (:method "registerDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public)
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "registerDataSetObserver" "(Landroid/database/DataSetObserver;)V" observer))
  (:method "requery" "()Z" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "requery" "()Z")))
  (:method "respond" "(Landroid/os/Bundle;)Landroid/os/Bundle;" (extras) (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "respond" "(Landroid/os/Bundle;)Landroid/os/Bundle;" extras)))
  (:method "setNotificationUri" "(Landroid/content/ContentResolver;Landroid/net/Uri;)V" (cr uri) (:public)
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "setNotificationUri" "(Landroid/content/ContentResolver;Landroid/net/Uri;)V" cr uri))
  (:method "setNotificationUris" "(Landroid/content/ContentResolver;Ljava/util/List;)V" (cr uris) (:public)
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "setNotificationUris" "(Landroid/content/ContentResolver;Ljava/util/List;)V" cr uris))
  (:method "getNotificationUri" "()Landroid/net/Uri;" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getNotificationUri" "()Landroid/net/Uri;")))
  (:method "getNotificationUris" "()Ljava/util/List;" () (:public)
    (java-return (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                   "Landroid/database/Cursor;" "getNotificationUris" "()Ljava/util/List;")))
  (:method "unregisterContentObserver" "(Landroid/database/ContentObserver;)V" (observer) (:public)
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "unregisterContentObserver" "(Landroid/database/ContentObserver;)V" observer))
  (:method "unregisterDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public)
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "unregisterDataSetObserver" "(Landroid/database/DataSetObserver;)V" observer)))
(java-class "Landroid/database/DataSetObservable;"
  (:super "Landroid/database/Observable;" :access (:public) :source "android/database/DataSetObservable.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/Observable;" "<init>" "()V"))
  (:method "notifyChanged" "()V" () (:public)
    (let ((%monitor-1 (dex-iget-object this "Landroid/database/Observable;" "mObservers"
                        "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let* ((i (dex-sub-int
                    (dex-invoke-virtual
                      (dex-iget-object this "Landroid/database/Observable;" "mObservers"
                        "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size" "()I") 1)))
          (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
            (dex-invoke-virtual
              (dex-check-cast "Landroid/database/DataSetObserver;"
                (dex-invoke-virtual
                  (dex-iget-object this "Landroid/database/Observable;" "mObservers" "Ljava/util/ArrayList;")
                  "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
              "Landroid/database/DataSetObserver;" "onChanged" "()V")))
        (dex-monitor-exit %monitor-1))))
  (:method "notifyInvalidated" "()V" () (:public)
    (let ((%monitor-1 (dex-iget-object this "Landroid/database/Observable;" "mObservers"
                        "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let* ((i (dex-sub-int
                    (dex-invoke-virtual
                      (dex-iget-object this "Landroid/database/Observable;" "mObservers"
                        "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size" "()I") 1)))
          (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
            (dex-invoke-virtual
              (dex-check-cast "Landroid/database/DataSetObserver;"
                (dex-invoke-virtual
                  (dex-iget-object this "Landroid/database/Observable;" "mObservers" "Ljava/util/ArrayList;")
                  "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
              "Landroid/database/DataSetObserver;" "onInvalidated" "()V")))
        (dex-monitor-exit %monitor-1)))))
(java-class "Landroid/database/DataSetObserver;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/database/DataSetObserver.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onChanged" "()V" () (:public))
  (:method "onInvalidated" "()V" () (:public)))
(java-class "Landroid/database/DatabaseErrorHandler;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/database/DatabaseErrorHandler.java")
  (:method "onCorruption" "(Landroid/database/sqlite/SQLiteDatabase;)V" (db-obj) (:public :abstract)))
(java-class "Landroid/database/DatabaseUtils;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/database/DatabaseUtils.java")
  (:field "STATEMENT_SELECT" "I" (:public :static :final) 1)
  (:field "STATEMENT_UPDATE" "I" (:public :static :final) 2)
  (:field "STATEMENT_ATTACH" "I" (:public :static :final) 3)
  (:field "STATEMENT_BEGIN" "I" (:public :static :final) 4)
  (:field "STATEMENT_COMMIT" "I" (:public :static :final) 5)
  (:field "STATEMENT_ABORT" "I" (:public :static :final) 6)
  (:field "STATEMENT_PRAGMA" "I" (:public :static :final) 7)
  (:field "STATEMENT_DDL" "I" (:public :static :final) 8)
  (:field "STATEMENT_UNPREPARED" "I" (:public :static :final) 9)
  (:field "STATEMENT_OTHER" "I" (:public :static :final) 99)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getSqlStatementType" "(Ljava/lang/String;)I" (sql) (:public :static)
    (let ((s (dex-invoke-virtual sql "Ljava/lang/String;" "trim" "()Ljava/lang/String;")))
      (when (dex-if-lt (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I") 3)
        (java-return (dex-sget :self "STATEMENT_OTHER" "I")))
      (let ((p (dex-invoke-virtual
                 (dex-invoke-virtual s "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0 3)
                 "Ljava/lang/String;" "toUpperCase" "(Ljava/util/Locale;)Ljava/lang/String;"
                 (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;"))))
        (block break-1
          (let ((%switch-2 p))
            (tagbody
              (dex-string-switch %switch-2 (("SEL") case-3) (("INS") case-4) (("UPD") case-5) (("REP") case-6)
                (("DEL") case-7) (("ATT") case-8) (("COM") case-9) (("END") case-10) (("ROL") case-11)
                (("BEG") case-12) (("PRA") case-13) (("CRE") case-14) (("DRO") case-15) (("ALT") case-16)
                (("ANA") case-17) (("DET") case-18) (:default case-19))
              case-3
              (java-return (dex-sget :self "STATEMENT_SELECT" "I"))
              case-4
              case-5
              case-6
              case-7
              (java-return (dex-sget :self "STATEMENT_UPDATE" "I"))
              case-8
              (java-return (dex-sget :self "STATEMENT_ATTACH" "I"))
              case-9
              case-10
              (java-return (dex-sget :self "STATEMENT_COMMIT" "I"))
              case-11
              (java-return (if (dex-if-nez (dex-invoke-virtual
                                             (dex-invoke-virtual s "Ljava/lang/String;" "toUpperCase"
                                               "(Ljava/util/Locale;)Ljava/lang/String;"
                                               (dex-sget-object "Ljava/util/Locale;" "ROOT"
                                                 "Ljava/util/Locale;")) "Ljava/lang/String;" "contains"
                                             "(Ljava/lang/CharSequence;)Z" (dex-const-string " TO ")))
                             (dex-sget :self "STATEMENT_OTHER" "I")
                             (dex-sget :self "STATEMENT_ABORT" "I")))
              case-12
              (java-return (dex-sget :self "STATEMENT_BEGIN" "I"))
              case-13
              (java-return (dex-sget :self "STATEMENT_PRAGMA" "I"))
              case-14
              case-15
              case-16
              (java-return (dex-sget :self "STATEMENT_DDL" "I"))
              case-17
              case-18
              (java-return (dex-sget :self "STATEMENT_UNPREPARED" "I"))
              case-19
              (java-return (dex-sget :self "STATEMENT_OTHER" "I"))))))))
  (:method "queryNumEntries" "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;)J" (db table)
      (:public :static)
    (java-return (dex-invoke-static :self "longForQuery"
                   "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/String;)J" db
                   (java-string "SELECT COUNT(*) FROM " ("Ljava/lang/String;" table)) 0)))
  (:method "longForQuery" "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/String;)J"
      (db query selection-args) (:public :static)
    (dex-try-with ((s (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;" "compileStatement"
                        "(Ljava/lang/String;)Landroid/database/sqlite/SQLiteStatement;" query)))
      (progn
        (when (dex-if-nez selection-args)
          (let* ((i 0))
            (java-loop ((dex-if-lt i (dex-array-length selection-args)) (setq i (dex-add-int i 1)))
              (dex-invoke-virtual s "Landroid/database/sqlite/SQLiteStatement;" "bindString"
                "(ILjava/lang/String;)V" (dex-add-int i 1) (dex-aget-object selection-args i)))))
        (java-return (dex-invoke-virtual s "Landroid/database/sqlite/SQLiteStatement;" "simpleQueryForLong"
                       "()J")))))
  (:method "stringForQuery"
      "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/String;)Ljava/lang/String;"
      (db query selection-args) (:public :static)
    (dex-try-with ((s (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;" "compileStatement"
                        "(Ljava/lang/String;)Landroid/database/sqlite/SQLiteStatement;" query)))
      (progn
        (when (dex-if-nez selection-args)
          (let* ((i 0))
            (java-loop ((dex-if-lt i (dex-array-length selection-args)) (setq i (dex-add-int i 1)))
              (dex-invoke-virtual s "Landroid/database/sqlite/SQLiteStatement;" "bindString"
                "(ILjava/lang/String;)V" (dex-add-int i 1) (dex-aget-object selection-args i)))))
        (java-return (dex-invoke-virtual s "Landroid/database/sqlite/SQLiteStatement;" "simpleQueryForString"
                       "()Ljava/lang/String;")))))
  (:method "appendEscapedSQLString" "(Ljava/lang/StringBuilder;Ljava/lang/String;)V" (sb sql-string)
      (:public :static)
    (dex-invoke-virtual
      (dex-invoke-virtual
        (dex-invoke-virtual sb "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 39)
        "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
        (dex-invoke-virtual sql-string "Ljava/lang/String;" "replace"
          "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;" (dex-const-string "'")
          (dex-const-string "''"))) "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 39))
  (:method "sqlEscapeString" "(Ljava/lang/String;)Ljava/lang/String;" (value) (:public :static)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (dex-invoke-static :self "appendEscapedSQLString" "(Ljava/lang/StringBuilder;Ljava/lang/String;)V" b
        value)
      (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
  (:method "cursorRowToContentValues" "(Landroid/database/Cursor;Landroid/content/ContentValues;)V"
      (cursor values) (:public :static)
    (let ((columns (dex-invoke-interface cursor "Landroid/database/Cursor;" "getColumnNames"
                     "()[Ljava/lang/String;")))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-array-length columns)) (setq i (dex-add-int i 1)))
          (dex-invoke-virtual values "Landroid/content/ContentValues;" "put"
            "(Ljava/lang/String;Ljava/lang/String;)V" (dex-aget-object columns i)
            (dex-invoke-interface cursor "Landroid/database/Cursor;" "getString" "(I)Ljava/lang/String;" i)))))))
(java-class "Landroid/database/DefaultDatabaseErrorHandler;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/database/DatabaseErrorHandler;")
    :access (:public :final) :source "android/database/DefaultDatabaseErrorHandler.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onCorruption" "(Landroid/database/sqlite/SQLiteDatabase;)V" (db-obj) (:public)
    (let ((path (dex-invoke-virtual db-obj "Landroid/database/sqlite/SQLiteDatabase;" "getPath"
                  "()Ljava/lang/String;")))
      (when (and
              (dex-if-nez path)
              (not (dex-if-nez (dex-invoke-virtual path "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                 (dex-const-string ":memory:")))))
        (dex-invoke-static "Landroid/database/sqlite/SQLiteDatabase;" "deleteDatabase" "(Ljava/io/File;)Z"
          (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" path))))))
(java-class "Landroid/database/MatrixCursor;"
  (:super "Landroid/database/AbstractCursor;" :access (:public) :source "android/database/MatrixCursor.java")
  (:field "columns" "[Ljava/lang/String;" (:private :final))
  (:field "rows" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "([Ljava/lang/String;)V" (column-names) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "([Ljava/lang/String;I)V" column-names 16))
  (:method "<init>" "([Ljava/lang/String;I)V" (column-names initial-capacity) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/AbstractCursor;" "<init>" "()V")
    (java-set-field "rows" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "columns" "[Ljava/lang/String;" column-names))
  (:method "newRow" "()Landroid/database/MatrixCursor$RowBuilder;" () (:public)
    (let ((r (dex-new-array "[Ljava/lang/Object;"
               (dex-array-length (java-field "columns" "[Ljava/lang/String;")))))
      (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
        "(Ljava/lang/Object;)Z" r)
      (java-return (java-new "Landroid/database/MatrixCursor$RowBuilder;"
                     "(Landroid/database/MatrixCursor;[Ljava/lang/Object;)V" this r))))
  (:method "addRow" "([Ljava/lang/Object;)V" (column-values) (:public)
    (when (dex-if-ne (dex-array-length column-values)
            (dex-array-length (java-field "columns" "[Ljava/lang/String;")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "columnNames.length = "
                     ("I" (dex-array-length (java-field "columns" "[Ljava/lang/String;")))
                     ", columnValues.length = " ("I" (dex-array-length column-values))))))
    (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-check-cast "[Ljava/lang/Object;"
        (dex-invoke-virtual column-values "[Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))))
  (:method "addRow" "(Ljava/lang/Iterable;)V" (column-values) (:public)
    (let ((v (java-new "Ljava/util/ArrayList;" "()V")))
      (java-for-each (o "Ljava/lang/Iterable;" column-values)
        (dex-invoke-virtual v "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" o))
      (dex-invoke-virtual this :self "addRow" "([Ljava/lang/Object;)V"
        (dex-invoke-virtual v "Ljava/util/ArrayList;" "toArray" "()[Ljava/lang/Object;"))))
  (:method "get" "(I)Ljava/lang/Object;" (column) (:private)
    (when (or
            (dex-if-ltz column)
            (dex-if-ge column (dex-array-length (java-field "columns" "[Ljava/lang/String;"))))
      (dex-throw (java-new "Landroid/database/CursorIndexOutOfBoundsException;" "(Ljava/lang/String;)V"
                   (java-string "Requested column: " ("I" column) ", # of columns: "
                     ("I" (dex-array-length (java-field "columns" "[Ljava/lang/String;")))))))
    (dex-invoke-virtual this :self "checkPosition" "()V")
    (java-return (dex-aget-object
                   (dex-check-cast "[Ljava/lang/Object;"
                     (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                       "get" "(I)Ljava/lang/Object;"
                       (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I"))) column)))
  (:method "getCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "rows" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "getColumnNames" "()[Ljava/lang/String;" () (:public)
    (java-return (java-field "columns" "[Ljava/lang/String;")))
  (:method "getString" "(I)Ljava/lang/String;" (column) (:public)
    (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
      (java-return (if (dex-if-nez v)
                     (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")
                     0))))
  (:method "getShort" "(I)S" (column) (:public)
    :form
    (let ((n 0))
      (block method
        (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
          (java-return (if (dex-if-eqz v)
                         0
                         (if (java-instance n "Ljava/lang/Number;" v)
                           (dex-invoke-virtual n "Ljava/lang/Number;" "shortValue" "()S")
                           (dex-invoke-static "Ljava/lang/Short;" "parseShort" "(Ljava/lang/String;)S"
                             (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")))))))))
  (:method "getInt" "(I)I" (column) (:public)
    :form
    (let ((n 0))
      (block method
        (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
          (java-return (if (dex-if-eqz v)
                         0
                         (if (java-instance n "Ljava/lang/Number;" v)
                           (dex-invoke-virtual n "Ljava/lang/Number;" "intValue" "()I")
                           (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                             (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")))))))))
  (:method "getLong" "(I)J" (column) (:public)
    :form
    (let ((n 0))
      (block method
        (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
          (java-return (if (dex-if-eqz v)
                         (dex-int-to-long 0)
                         (if (java-instance n "Ljava/lang/Number;" v)
                           (dex-invoke-virtual n "Ljava/lang/Number;" "longValue" "()J")
                           (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;)J"
                             (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")))))))))
  (:method "getFloat" "(I)F" (column) (:public)
    :form
    (let ((n 0))
      (block method
        (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
          (java-return (if (dex-if-eqz v)
                         (dex-int-to-float 0)
                         (if (java-instance n "Ljava/lang/Number;" v)
                           (dex-invoke-virtual n "Ljava/lang/Number;" "floatValue" "()F")
                           (dex-invoke-static "Ljava/lang/Float;" "parseFloat" "(Ljava/lang/String;)F"
                             (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")))))))))
  (:method "getDouble" "(I)D" (column) (:public)
    :form
    (let ((n 0))
      (block method
        (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
          (java-return (if (dex-if-eqz v)
                         (dex-int-to-double 0)
                         (if (java-instance n "Ljava/lang/Number;" v)
                           (dex-invoke-virtual n "Ljava/lang/Number;" "doubleValue" "()D")
                           (dex-invoke-static "Ljava/lang/Double;" "parseDouble" "(Ljava/lang/String;)D"
                             (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")))))))))
  (:method "getBlob" "(I)[B" (column) (:public)
    :form
    (let ((b 0))
      (block method
        (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
          (java-return (if (java-instance b "[B" v) b 0))))))
  (:method "getType" "(I)I" (column) (:public)
    (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
      (when (dex-if-eqz v) (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_NULL" "I")))
      (when (dex-if-nez (dex-instance-of v "[B"))
        (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_BLOB" "I")))
      (when (or
              (dex-if-nez (dex-instance-of v "Ljava/lang/Float;"))
              (dex-if-nez (dex-instance-of v "Ljava/lang/Double;")))
        (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_FLOAT" "I")))
      (when (dex-if-nez (dex-instance-of v "Ljava/lang/Number;"))
        (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_INTEGER" "I")))
      (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_STRING" "I"))))
  (:method "isNull" "(I)Z" (column) (:public)
    (java-return (b2i (dex-if-eqz (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column))))))
(java-class "Landroid/database/MatrixCursor$RowBuilder;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/database/MatrixCursor.java"
    :outer "Landroid/database/MatrixCursor;")
  (:field "this$0" "Landroid/database/MatrixCursor;" (:final :synthetic))
  (:field "row" "[Ljava/lang/Object;" (:private :final))
  (:field "index" "I" (:private))
  (:method "<init>" "(Landroid/database/MatrixCursor;[Ljava/lang/Object;)V" (%outer row) (:constructor)
    (java-set-field "this$0" "Landroid/database/MatrixCursor;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "row" "[Ljava/lang/Object;" row))
  (:method "add" "(Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;" (column-value) (:public)
    (let* ((%array-1 (java-field "row" "[Ljava/lang/Object;"))
           (%index-2 (let* ((%old-3 (java-field "index" "I")) (%new-4 (dex-add-int %old-3 1)))
                       (java-set-field "index" "I" %new-4)
                       %old-3)))
      (dex-aput-object %array-1 %index-2 column-value))
    (java-return this))
  (:method "add" "(Ljava/lang/String;Ljava/lang/Object;)Landroid/database/MatrixCursor$RowBuilder;"
      (column-name value) (:public)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length (dex-iget-object
                                                   (java-field "this$0" "Landroid/database/MatrixCursor;")
                                                   "Landroid/database/MatrixCursor;" "columns"
                                                   "[Ljava/lang/String;")))
                  (setq i (dex-add-int i 1)))
        (when (dex-if-nez (dex-invoke-virtual
                            (dex-aget-object
                              (dex-iget-object (java-field "this$0" "Landroid/database/MatrixCursor;")
                                "Landroid/database/MatrixCursor;" "columns" "[Ljava/lang/String;") i)
                            "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" column-name))
          (let* ((%array-3 (java-field "row" "[Ljava/lang/Object;")) (%index-4 i))
            (dex-aput-object %array-3 %index-4 value)))))
    (java-return this)))
(java-class "Landroid/database/Observable;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/database/Observable.java")
  (:field "mObservers" "Ljava/util/ArrayList;" (:protected :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "mObservers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "registerObserver" "(Ljava/lang/Object;)V" (observer) (:public)
    (when (dex-if-eqz observer)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "The observer is null."))))
    (let ((%monitor-1 (java-field "mObservers" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-nez (dex-invoke-virtual (java-field "mObservers" "Ljava/util/ArrayList;")
                              "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" observer))
            (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                         (java-string "Observer " ("Ljava/lang/Object;" observer) " is already registered."))))
          (dex-invoke-virtual (java-field "mObservers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
            "(Ljava/lang/Object;)Z" observer))
        (dex-monitor-exit %monitor-1))))
  (:method "unregisterObserver" "(Ljava/lang/Object;)V" (observer) (:public)
    (when (dex-if-eqz observer)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "The observer is null."))))
    (let ((%monitor-1 (java-field "mObservers" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let ((index (dex-invoke-virtual (java-field "mObservers" "Ljava/util/ArrayList;")
                       "Ljava/util/ArrayList;" "indexOf" "(Ljava/lang/Object;)I" observer)))
          (when (dex-if-eq index -1)
            (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                         (java-string "Observer " ("Ljava/lang/Object;" observer) " was not registered."))))
          (dex-invoke-virtual (java-field "mObservers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
            "remove" "(I)Ljava/lang/Object;" index))
        (dex-monitor-exit %monitor-1))))
  (:method "unregisterAll" "()V" () (:public)
    (let ((%monitor-1 (java-field "mObservers" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "mObservers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear"
          "()V")
        (dex-monitor-exit %monitor-1)))))
(java-class "Landroid/database/SQLException;"
  (:super "Ljava/lang/RuntimeException;" :access (:public) :source "android/database/SQLException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/StaleDataException;"
  (:super "Ljava/lang/RuntimeException;" :access (:public) :source "android/database/StaleDataException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (description) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "(Ljava/lang/String;)V" description)))
(java-class "Landroid/database/sqlite/SQLiteAbortException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteAbortException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteAccessPermException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteAccessPermException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteBindOrColumnIndexOutOfRangeException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteBindOrColumnIndexOutOfRangeException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteBlobTooBigException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteBlobTooBigException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteCantOpenDatabaseException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteCantOpenDatabaseException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteClosable;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/io/Closeable;") :access (:public :abstract)
    :source "android/database/sqlite/SQLiteClosable.java")
  (:field "references" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "references" "I" 1))
  (:method "onAllReferencesReleased" "()V" () (:protected :abstract))
  (:method "acquireReference" "()V" () (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-lez (java-field "references" "I"))
            (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                         (java-string "attempt to re-open an already-closed object: "
                           ("Ljava/lang/Object;" this)))))
          (java-set-field "references" "I" (dex-add-int (java-field "references" "I") 1)))
        (dex-monitor-exit %monitor-1))))
  (:method "releaseReference" "()V" () (:public)
    (let ((last 0))
      (let ((%monitor-1 this))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (setq last (b2i (dex-if-eqz (let* ((%old-2 (java-field "references" "I"))
                                             (%new-3 (dex-sub-int %old-2 1)))
                                        (java-set-field "references" "I" %new-3)
                                        %new-3))))
          (dex-monitor-exit %monitor-1)))
      (when (dex-if-nez last) (dex-invoke-virtual this :self "onAllReferencesReleased" "()V"))))
  (:method "releaseReferenceFromContainer" "()V" () (:public)
    (dex-invoke-virtual this :self "releaseReference" "()V"))
  (:method "close" "()V" () (:public) (dex-invoke-virtual this :self "releaseReference" "()V")))
(java-class "Landroid/database/sqlite/SQLiteConstraintException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteConstraintException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteCursor;"
  (:super "Landroid/database/AbstractCursor;" :access (:public)
    :source "android/database/sqlite/SQLiteCursor.java")
  (:field "query" "Landroid/database/sqlite/SQLiteQuery;" (:private :final))
  (:field "driver" "Landroid/database/sqlite/SQLiteCursorDriver;" (:private :final))
  (:field "columns" "[Ljava/lang/String;" (:private :final))
  (:field "rows" "Ljava/util/ArrayList;" (:private))
  (:method "<init>"
      "(Landroid/database/sqlite/SQLiteCursorDriver;Ljava/lang/String;Landroid/database/sqlite/SQLiteQuery;)V"
      (driver edit-table query) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/AbstractCursor;" "<init>" "()V")
    (java-set-field "driver" "Landroid/database/sqlite/SQLiteCursorDriver;" driver)
    (java-set-field "query" "Landroid/database/sqlite/SQLiteQuery;" query)
    (java-set-field "columns" "[Ljava/lang/String;"
      (dex-invoke-virtual query "Landroid/database/sqlite/SQLiteQuery;" "getColumnNames"
        "()[Ljava/lang/String;")))
  (:method "<init>"
      "(Landroid/database/sqlite/SQLiteDatabase;Landroid/database/sqlite/SQLiteCursorDriver;Ljava/lang/String;Landroid/database/sqlite/SQLiteQuery;)V"
      (db driver edit-table query) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/database/sqlite/SQLiteCursorDriver;Ljava/lang/String;Landroid/database/sqlite/SQLiteQuery;)V"
      driver edit-table query))
  (:method "rows" "()Ljava/util/ArrayList;" () (:private)
    (when (dex-if-eqz (java-field "rows" "Ljava/util/ArrayList;"))
      (java-set-field "rows" "Ljava/util/ArrayList;"
        (dex-check-cast "Ljava/util/ArrayList;"
          (dex-invoke-virtual
            (dex-iget-object (java-field "query" "Landroid/database/sqlite/SQLiteQuery;")
              "Landroid/database/sqlite/SQLiteProgram;" "database" "Landroid/database/sqlite/SQLiteDatabase;")
            "Landroid/database/sqlite/SQLiteDatabase;" "withStatement"
            "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
            (dex-iget-object (java-field "query" "Landroid/database/sqlite/SQLiteQuery;")
              "Landroid/database/sqlite/SQLiteProgram;" "sql" "Ljava/lang/String;")
            (dex-iget-object (java-field "query" "Landroid/database/sqlite/SQLiteQuery;")
              "Landroid/database/sqlite/SQLiteProgram;" "args" "[Ljava/lang/Object;")
            (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on" "(J)Ljava/lang/Object;"
              (:invoke-static :self "lambda$rows$0" "(J)Ljava/util/ArrayList;"))))))
    (java-return (java-field "rows" "Ljava/util/ArrayList;")))
  (:method "get" "(I)Ljava/lang/Object;" (column) (:private)
    (when (or
            (dex-if-ltz column)
            (dex-if-ge column (dex-array-length (java-field "columns" "[Ljava/lang/String;"))))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "Couldn't read row "
                     ("I" (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I")) ", col "
                     ("I" column) " from CursorWindow."))))
    (when (or
            (dex-if-ltz (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I"))
            (dex-if-ge (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I")
              (dex-invoke-virtual (dex-invoke-direct this :self "rows" "()Ljava/util/ArrayList;")
                "Ljava/util/ArrayList;" "size" "()I")))
      (dex-throw (java-new "Landroid/database/CursorIndexOutOfBoundsException;" "(II)V"
                   (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I")
                   (dex-invoke-virtual (dex-invoke-direct this :self "rows" "()Ljava/util/ArrayList;")
                     "Ljava/util/ArrayList;" "size" "()I"))))
    (java-return (dex-aget-object
                   (dex-check-cast "[Ljava/lang/Object;"
                     (dex-invoke-virtual (dex-invoke-direct this :self "rows" "()Ljava/util/ArrayList;")
                       "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;"
                       (dex-iget this "Landroid/database/AbstractCursor;" "mPos" "I"))) column)))
  (:method "getDatabase" "()Landroid/database/sqlite/SQLiteDatabase;" () (:public)
    (java-return (dex-iget-object (java-field "query" "Landroid/database/sqlite/SQLiteQuery;")
                   "Landroid/database/sqlite/SQLiteProgram;" "database"
                   "Landroid/database/sqlite/SQLiteDatabase;")))
  (:method "getCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (dex-invoke-direct this :self "rows" "()Ljava/util/ArrayList;")
                   "Ljava/util/ArrayList;" "size" "()I")))
  (:method "getColumnNames" "()[Ljava/lang/String;" () (:public)
    (java-return (java-field "columns" "[Ljava/lang/String;")))
  (:method "getString" "(I)Ljava/lang/String;" (column) (:public)
    :form
    (let ((b 0) (d 0))
      (block method
        (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
          (when (java-instance b "[B" v)
            (java-return (java-new "Ljava/lang/String;" "([BLjava/nio/charset/Charset;)V" b
                           (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8"
                             "Ljava/nio/charset/Charset;"))))
          (when (and
                  (and
                    (java-instance d "Ljava/lang/Double;" v)
                    (dex-if-eqz (dex-cmpl-double
                                  (dex-invoke-virtual d "Ljava/lang/Double;" "doubleValue" "()D")
                                  (dex-invoke-static "Ljava/lang/Math;" "rint" "(D)D"
                                    (dex-invoke-virtual d "Ljava/lang/Double;" "doubleValue" "()D")))))
                  (not (dex-if-nez (dex-invoke-static "Ljava/lang/Double;" "isInfinite" "(D)Z"
                                     (dex-invoke-virtual d "Ljava/lang/Double;" "doubleValue" "()D")))))
            (java-return (dex-invoke-static "Ljava/lang/Double;" "toString" "(D)Ljava/lang/String;"
                           (dex-invoke-virtual d "Ljava/lang/Double;" "doubleValue" "()D"))))
          (java-return (if (dex-if-nez v)
                         (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")
                         0))))))
  (:method "num" "(Ljava/lang/Object;)D" (v) (:private :static)
    :form
    (let ((n 0))
      (block method
        (when (dex-if-eqz v) (java-return (dex-int-to-double 0)))
        (when (java-instance n "Ljava/lang/Number;" v)
          (java-return (dex-invoke-virtual n "Ljava/lang/Number;" "doubleValue" "()D")))
        (dex-try
          (java-return (dex-invoke-static "Ljava/lang/Double;" "parseDouble" "(Ljava/lang/String;)D"
                         (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")))
          (:catch ("Ljava/lang/NumberFormatException;") e (java-return (dex-int-to-double 0)))))))
  (:method "getShort" "(I)S" (column) (:public)
    (java-return (dex-int-to-short (dex-long-to-int (dex-invoke-virtual this :self "getLong" "(I)J" column)))))
  (:method "getInt" "(I)I" (column) (:public)
    (java-return (dex-long-to-int (dex-invoke-virtual this :self "getLong" "(I)J" column))))
  (:method "getLong" "(I)J" (column) (:public)
    :form
    (let ((l 0))
      (block method
        (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
          (java-return (if (java-instance l "Ljava/lang/Long;" v)
                         (dex-invoke-virtual l "Ljava/lang/Long;" "longValue" "()J")
                         (dex-double-to-long (dex-invoke-static :self "num" "(Ljava/lang/Object;)D" v))))))))
  (:method "getFloat" "(I)F" (column) (:public)
    (java-return (dex-double-to-float (dex-invoke-static :self "num" "(Ljava/lang/Object;)D"
                                        (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))))
  (:method "getDouble" "(I)D" (column) (:public)
    (java-return (dex-invoke-static :self "num" "(Ljava/lang/Object;)D"
                   (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column))))
  (:method "getBlob" "(I)[B" (column) (:public)
    :form
    (let ((b 0))
      (block method
        (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
          (java-return (if (java-instance b "[B" v)
                         b
                         (if (dex-if-nez v)
                           (dex-invoke-virtual
                             (dex-invoke-virtual v "Ljava/lang/Object;" "toString" "()Ljava/lang/String;")
                             "Ljava/lang/String;" "getBytes" "(Ljava/nio/charset/Charset;)[B"
                             (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8"
                               "Ljava/nio/charset/Charset;"))
                           0)))))))
  (:method "getType" "(I)I" (column) (:public)
    (let ((v (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))
      (when (dex-if-eqz v) (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_NULL" "I")))
      (when (dex-if-nez (dex-instance-of v "Ljava/lang/Long;"))
        (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_INTEGER" "I")))
      (when (dex-if-nez (dex-instance-of v "Ljava/lang/Double;"))
        (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_FLOAT" "I")))
      (when (dex-if-nez (dex-instance-of v "[B"))
        (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_BLOB" "I")))
      (java-return (dex-sget "Landroid/database/Cursor;" "FIELD_TYPE_STRING" "I"))))
  (:method "isNull" "(I)Z" (column) (:public)
    (java-return (b2i (dex-if-eqz (dex-invoke-direct this :self "get" "(I)Ljava/lang/Object;" column)))))
  (:method "requery" "()Z" () (:public) (java-set-field "rows" "Ljava/util/ArrayList;" 0) (java-return 1))
  (:method "close" "()V" () (:public)
    (dex-invoke-super this "Landroid/database/AbstractCursor;" "close" "()V")
    (java-set-field "rows" "Ljava/util/ArrayList;" 0)
    (when (dex-if-nez (java-field "driver" "Landroid/database/sqlite/SQLiteCursorDriver;"))
      (dex-invoke-interface (java-field "driver" "Landroid/database/sqlite/SQLiteCursorDriver;")
        "Landroid/database/sqlite/SQLiteCursorDriver;" "cursorClosed" "()V")))
  (:method "setSelectionArguments" "([Ljava/lang/String;)V" (selection-args) (:public)
    (dex-invoke-virtual (java-field "query" "Landroid/database/sqlite/SQLiteQuery;")
      "Landroid/database/sqlite/SQLiteQuery;" "bindAllArgsAsStrings" "([Ljava/lang/String;)V" selection-args)
    (java-set-field "rows" "Ljava/util/ArrayList;" 0))
  (:method "setWindow" "(Ljava/lang/Object;)V" (window) (:public))
  (:method "setFillWindowForwardOnly" "(Z)V" (fill-window-forward-only) (:public))
  (:method "lambda$rows$0" "(J)Ljava/util/ArrayList;" (s) (:private :static :synthetic)
    (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((n (dex-invoke-static "Lsnx/android/db/SQLite;" "columnCount" "(J)I" s)))
        (java-loop ((dex-if-eq (dex-invoke-static "Lsnx/android/db/SQLite;" "step" "(J)I" s)
                      (dex-sget "Lsnx/android/db/SQLite;" "ROW" "I")))
          (let ((row (dex-new-array "[Ljava/lang/Object;" n)))
            (let* ((i 0))
              (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
                (block break-5
                  (let ((%switch-6 (dex-invoke-static "Lsnx/android/db/SQLite;" "columnType" "(JI)I" s i)))
                    (tagbody
                      (dex-sparse-switch %switch-6 ((1) case-7) ((2) case-10) ((3) case-13) ((4) case-16)
                        (:default case-19))
                      case-7
                      (let* ((%array-8 row) (%index-9 i))
                        (dex-aput-object %array-8 %index-9
                          (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                            (dex-invoke-static "Lsnx/android/db/SQLite;" "columnLong" "(JI)J" s i))))
                      (return-from break-5)
                      case-10
                      (let* ((%array-11 row) (%index-12 i))
                        (dex-aput-object %array-11 %index-12
                          (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;"
                            (dex-invoke-static "Lsnx/android/db/SQLite;" "columnDouble" "(JI)D" s i))))
                      (return-from break-5)
                      case-13
                      (let* ((%array-14 row) (%index-15 i))
                        (dex-aput-object %array-14 %index-15
                          (dex-invoke-static "Lsnx/android/db/SQLite;" "columnString" "(JI)Ljava/lang/String;"
                            s i)))
                      (return-from break-5)
                      case-16
                      (let* ((%array-17 row) (%index-18 i))
                        (dex-aput-object %array-17 %index-18
                          (dex-invoke-static "Lsnx/android/db/SQLite;" "columnBlob" "(JI)[B" s i)))
                      (return-from break-5)
                      case-19
                      (let* ((%array-20 row) (%index-21 i)) (dex-aput-object %array-20 %index-21 0))
                      (return-from break-5))))))
            (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" row)))
        (java-return out)))))
(java-class "Landroid/database/sqlite/SQLiteCursorDriver;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/database/sqlite/SQLiteCursorDriver.java")
  (:method "query"
      "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;[Ljava/lang/String;)Landroid/database/Cursor;"
      (factory bind-args) (:public :abstract))
  (:method "cursorDeactivated" "()V" () (:public :abstract))
  (:method "cursorRequeried" "(Landroid/database/Cursor;)V" (cursor) (:public :abstract))
  (:method "cursorClosed" "()V" () (:public :abstract))
  (:method "setBindArguments" "([Ljava/lang/String;)V" (bind-args) (:public :abstract)))
(java-class "Landroid/database/sqlite/SQLiteDatabase;"
  (:super "Landroid/database/sqlite/SQLiteClosable;" :access (:public :final)
    :source "android/database/sqlite/SQLiteDatabase.java")
  (:field "CONFLICT_ROLLBACK" "I" (:public :static :final) 1)
  (:field "CONFLICT_ABORT" "I" (:public :static :final) 2)
  (:field "CONFLICT_FAIL" "I" (:public :static :final) 3)
  (:field "CONFLICT_IGNORE" "I" (:public :static :final) 4)
  (:field "CONFLICT_REPLACE" "I" (:public :static :final) 5)
  (:field "CONFLICT_NONE" "I" (:public :static :final) 0)
  (:field "OPEN_READWRITE" "I" (:public :static :final) 0)
  (:field "OPEN_READONLY" "I" (:public :static :final) 1)
  (:field "NO_LOCALIZED_COLLATORS" "I" (:public :static :final) 16)
  (:field "CREATE_IF_NECESSARY" "I" (:public :static :final) 268435456)
  (:field "ENABLE_WRITE_AHEAD_LOGGING" "I" (:public :static :final) 536870912)
  (:field "MAX_SQL_CACHE_SIZE" "I" (:public :static :final) 100)
  (:field "SQLITE_MAX_LIKE_PATTERN_LENGTH" "I" (:public :static :final) 50000)
  (:field "JOURNAL_MODE_WAL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "WAL"))
  (:field "JOURNAL_MODE_DELETE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "DELETE"))
  (:field "SYNC_MODE_NORMAL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "NORMAL"))
  (:field "SYNC_MODE_FULL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "FULL"))
  (:field "CONFLICT" "[Ljava/lang/String;" (:private :static :final))
  (:field "path" "Ljava/lang/String;" (:private :final))
  (:field "flags" "I" (:private :final))
  (:field "errorHandler" "Landroid/database/DatabaseErrorHandler;" (:private :final))
  (:field "handle" "J" (:private))
  (:field "lock" "Ljava/util/concurrent/locks/ReentrantLock;" (:private :final))
  (:field "depth" "I" (:private))
  (:field "markedSuccessful" "Z" (:private))
  (:field "childFailed" "Z" (:private))
  (:field "listeners" "Ljava/util/ArrayList;" (:private :final))
  (:field "wal" "Z" (:private))
  (:method "<init>" "(Ljava/lang/String;ILandroid/database/DatabaseErrorHandler;)V" (path flags error-handler)
      (:private :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteClosable;" "<init>" "()V")
    (java-set-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;"
      (java-new "Ljava/util/concurrent/locks/ReentrantLock;" "(Z)V" 1))
    (java-set-field "listeners" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "path" "Ljava/lang/String;" path)
    (java-set-field "flags" "I" flags)
    (java-set-field "errorHandler" "Landroid/database/DatabaseErrorHandler;"
      (if (dex-if-nez error-handler)
        error-handler
        (java-new "Landroid/database/DefaultDatabaseErrorHandler;" "()V"))))
  (:method "open" "()V" () (:private)
    (let ((f (if (dex-if-nez (dex-and-int (java-field "flags" "I") (dex-sget :self "OPEN_READONLY" "I")))
               (dex-sget "Lsnx/android/db/SQLite;" "OPEN_READONLY" "I")
               (dex-sget "Lsnx/android/db/SQLite;" "OPEN_READWRITE" "I"))))
      (when (dex-if-nez (dex-and-int (java-field "flags" "I") (dex-sget :self "CREATE_IF_NECESSARY" "I")))
        (setq f (dex-or-int f (dex-sget "Lsnx/android/db/SQLite;" "OPEN_CREATE" "I"))))
      (when (not (dex-if-nez (dex-invoke-virtual (java-field "path" "Ljava/lang/String;") "Ljava/lang/String;"
                               "equals" "(Ljava/lang/Object;)Z" (dex-const-string ":memory:"))))
        (dex-invoke-virtual
          (dex-invoke-virtual
            (dex-invoke-virtual
              (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" (java-field "path" "Ljava/lang/String;"))
              "Ljava/io/File;" "getAbsoluteFile" "()Ljava/io/File;") "Ljava/io/File;" "getParentFile"
            "()Ljava/io/File;") "Ljava/io/File;" "mkdirs" "()Z"))
      (dex-try
        (java-set-field "handle" "J"
          (dex-invoke-static "Lsnx/android/db/SQLite;" "open" "(Ljava/lang/String;I)J"
            (java-field "path" "Ljava/lang/String;") f))
        (:catch ("Ljava/lang/RuntimeException;") e
          (dex-throw (java-new "Landroid/database/sqlite/SQLiteCantOpenDatabaseException;"
                       "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                       (java-string "Cannot open database '"
                         ("Ljava/lang/String;" (java-field "path" "Ljava/lang/String;")) "': "
                         ("Ljava/lang/String;" (dex-invoke-virtual e "Ljava/lang/RuntimeException;"
                                                 "getMessage" "()Ljava/lang/String;"))) e))))))
  (:method "handle" "()J" () ()
    (when (dex-if-eqz (dex-cmp-long (java-field "handle" "J") (dex-int-to-long 0)))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "attempt to re-open an already-closed object: SQLiteDatabase: "
                     ("Ljava/lang/String;" (java-field "path" "Ljava/lang/String;"))))))
    (java-return (java-field "handle" "J")))
  (:method "withStatement"
      "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
      (sql args use) ()
    :form
    (let ((b 0) (n 0) (b-2 0))
      (block method
        (dex-invoke-virtual (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
          "Ljava/util/concurrent/locks/ReentrantLock;" "lock" "()V")
        (dex-try
          (let ((s 0))
            (dex-try
              (setq s (dex-invoke-static "Lsnx/android/db/SQLite;" "prepare" "(JLjava/lang/String;)J"
                        (dex-invoke-virtual this :self "handle" "()J") sql))
              (:catch ("Ljava/lang/RuntimeException;") e
                (dex-throw (dex-invoke-static :self "translate"
                             "(Ljava/lang/RuntimeException;Ljava/lang/String;)Landroid/database/sqlite/SQLiteException;"
                             e sql))))
            (dex-try
              (progn
                (when (dex-if-nez args)
                  (let* ((i 0))
                    (java-loop ((dex-if-lt i (dex-array-length args)) (setq i (dex-add-int i 1)))
                      (let ((a (dex-aget-object args i)))
                        (if (dex-if-eqz a)
                          (dex-invoke-static "Lsnx/android/db/SQLite;" "bindNull" "(JI)V" s (dex-add-int i 1))
                          (if (java-instance b "[B" a)
                            (dex-invoke-static "Lsnx/android/db/SQLite;" "bindBlob" "(JI[B)V" s
                              (dex-add-int i 1) b)
                            (if (or
                                  (dex-if-nez (dex-instance-of a "Ljava/lang/Double;"))
                                  (dex-if-nez (dex-instance-of a "Ljava/lang/Float;")))
                              (dex-invoke-static "Lsnx/android/db/SQLite;" "bindDouble" "(JID)V" s
                                (dex-add-int i 1) (dex-invoke-virtual (dex-check-cast "Ljava/lang/Number;" a)
                                                    "Ljava/lang/Number;" "doubleValue" "()D"))
                              (if (java-instance n "Ljava/lang/Number;" a)
                                (dex-invoke-static "Lsnx/android/db/SQLite;" "bindLong" "(JIJ)V" s
                                  (dex-add-int i 1) (dex-invoke-virtual n "Ljava/lang/Number;" "longValue"
                                                      "()J"))
                                (if (java-instance b-2 "Ljava/lang/Boolean;" a)
                                  (dex-invoke-static "Lsnx/android/db/SQLite;" "bindLong" "(JIJ)V" s
                                    (dex-add-int i 1) (dex-int-to-long (if (dex-if-nez b-2) 1 0)))
                                  (dex-invoke-static "Lsnx/android/db/SQLite;" "bindString"
                                    "(JILjava/lang/String;)V" s (dex-add-int i 1)
                                    (dex-invoke-virtual a "Ljava/lang/Object;" "toString"
                                      "()Ljava/lang/String;")))))))))))
                (java-return (dex-invoke-interface use "Landroid/database/sqlite/SQLiteDatabase$Use;" "on"
                               "(J)Ljava/lang/Object;" s)))
              (:catch ("Landroid/database/sqlite/SQLiteException;") e-2 (dex-throw e-2))
              (:catch ("Ljava/lang/RuntimeException;") e-3
                (dex-throw (dex-invoke-static :self "translate"
                             "(Ljava/lang/RuntimeException;Ljava/lang/String;)Landroid/database/sqlite/SQLiteException;"
                             e-3 sql)))
              (:finally (dex-invoke-static "Lsnx/android/db/SQLite;" "finalizeStatement" "(J)V" s))))
          (:finally
            (dex-invoke-virtual (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
              "Ljava/util/concurrent/locks/ReentrantLock;" "unlock" "()V"))))))
  (:method "run"
      "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
      (sql args use) ()
    (java-return (dex-invoke-virtual this :self "withStatement"
                   "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
                   sql args (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on"
                              "(J)Ljava/lang/Object;"
                              (:invoke-static :self "lambda$run$0"
                                "(Landroid/database/sqlite/SQLiteDatabase$Use;J)Ljava/lang/Object;") use))))
  (:method "translate"
      "(Ljava/lang/RuntimeException;Ljava/lang/String;)Landroid/database/sqlite/SQLiteException;" (e sql)
      (:private :static)
    (let ((m (dex-invoke-static "Ljava/lang/String;" "valueOf" "(Ljava/lang/Object;)Ljava/lang/String;"
               (dex-invoke-virtual e "Ljava/lang/RuntimeException;" "getMessage" "()Ljava/lang/String;"))))
      (let ((msg (java-string ("Ljava/lang/String;" m) ", while compiling: " ("Ljava/lang/String;" sql))))
        (when (or
                (or
                  (dex-if-nez (dex-invoke-virtual m "Ljava/lang/String;" "contains"
                                "(Ljava/lang/CharSequence;)Z" (dex-const-string "constraint failed")))
                  (dex-if-nez (dex-invoke-virtual m "Ljava/lang/String;" "contains"
                                "(Ljava/lang/CharSequence;)Z" (dex-const-string "UNIQUE"))))
                (dex-if-nez (dex-invoke-virtual m "Ljava/lang/String;" "contains"
                              "(Ljava/lang/CharSequence;)Z" (dex-const-string "FOREIGN KEY"))))
          (java-return (java-new "Landroid/database/sqlite/SQLiteConstraintException;" "(Ljava/lang/String;)V"
                         msg)))
        (when (dex-if-nez (dex-invoke-virtual m "Ljava/lang/String;" "contains" "(Ljava/lang/CharSequence;)Z"
                            (dex-const-string "database is locked")))
          (java-return (java-new "Landroid/database/sqlite/SQLiteDatabaseLockedException;"
                         "(Ljava/lang/String;)V" msg)))
        (when (dex-if-nez (dex-invoke-virtual m "Ljava/lang/String;" "contains" "(Ljava/lang/CharSequence;)Z"
                            (dex-const-string "disk I/O")))
          (java-return (java-new "Landroid/database/sqlite/SQLiteDiskIOException;" "(Ljava/lang/String;)V" msg)))
        (when (or
                (dex-if-nez (dex-invoke-virtual m "Ljava/lang/String;" "contains"
                              "(Ljava/lang/CharSequence;)Z" (dex-const-string "malformed")))
                (dex-if-nez (dex-invoke-virtual m "Ljava/lang/String;" "contains"
                              "(Ljava/lang/CharSequence;)Z" (dex-const-string "not a database"))))
          (java-return (java-new "Landroid/database/sqlite/SQLiteDatabaseCorruptException;"
                         "(Ljava/lang/String;)V" msg)))
        (when (dex-if-nez (dex-invoke-virtual m "Ljava/lang/String;" "contains" "(Ljava/lang/CharSequence;)Z"
                            (dex-const-string "readonly")))
          (java-return (java-new "Landroid/database/sqlite/SQLiteReadOnlyDatabaseException;"
                         "(Ljava/lang/String;)V" msg)))
        (when (dex-if-nez (dex-invoke-virtual m "Ljava/lang/String;" "contains" "(Ljava/lang/CharSequence;)Z"
                            (dex-const-string "full")))
          (java-return (java-new "Landroid/database/sqlite/SQLiteFullException;" "(Ljava/lang/String;)V" msg)))
        (java-return (java-new "Landroid/database/sqlite/SQLiteException;"
                       "(Ljava/lang/String;Ljava/lang/Throwable;)V" msg e)))))
  (:method "openDatabase"
      "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;I)Landroid/database/sqlite/SQLiteDatabase;"
      (path factory flags) (:public :static)
    (java-return (dex-invoke-static :self "openDatabase"
                   "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;ILandroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
                   path factory flags 0)))
  (:method "openDatabase"
      "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;ILandroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
      (path factory flags error-handler) (:public :static)
    (let ((db (java-new :self "(Ljava/lang/String;ILandroid/database/DatabaseErrorHandler;)V" path flags
                error-handler)))
      (dex-invoke-direct db :self "open" "()V")
      (java-return db)))
  (:method "openDatabase"
      "(Ljava/io/File;Landroid/database/sqlite/SQLiteDatabase$OpenParams;)Landroid/database/sqlite/SQLiteDatabase;"
      (path open-params) (:public :static)
    (java-return (dex-invoke-static :self "openDatabase"
                   "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;ILandroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
                   (dex-invoke-virtual path "Ljava/io/File;" "getPath" "()Ljava/lang/String;") 0
                   (dex-or-int
                     (dex-iget open-params "Landroid/database/sqlite/SQLiteDatabase$OpenParams;" "openFlags"
                       "I") (dex-sget :self "CREATE_IF_NECESSARY" "I"))
                   (dex-iget-object open-params "Landroid/database/sqlite/SQLiteDatabase$OpenParams;"
                     "errorHandler" "Landroid/database/DatabaseErrorHandler;"))))
  (:method "openOrCreateDatabase"
      "(Ljava/io/File;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;"
      (file factory) (:public :static)
    (java-return (dex-invoke-static :self "openOrCreateDatabase"
                   "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;"
                   (dex-invoke-virtual file "Ljava/io/File;" "getPath" "()Ljava/lang/String;") factory)))
  (:method "openOrCreateDatabase"
      "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;"
      (path factory) (:public :static)
    (java-return (dex-invoke-static :self "openDatabase"
                   "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;I)Landroid/database/sqlite/SQLiteDatabase;"
                   path factory (dex-sget :self "CREATE_IF_NECESSARY" "I"))))
  (:method "openOrCreateDatabase"
      "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;Landroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
      (path factory error-handler) (:public :static)
    (java-return (dex-invoke-static :self "openDatabase"
                   "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;ILandroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
                   path factory (dex-sget :self "CREATE_IF_NECESSARY" "I") error-handler)))
  (:method "create"
      "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;"
      (factory) (:public :static)
    (java-return (dex-invoke-static :self "openDatabase"
                   "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;I)Landroid/database/sqlite/SQLiteDatabase;"
                   (dex-const-string ":memory:") factory (dex-sget :self "CREATE_IF_NECESSARY" "I"))))
  (:method "createInMemory"
      "(Landroid/database/sqlite/SQLiteDatabase$OpenParams;)Landroid/database/sqlite/SQLiteDatabase;"
      (open-params) (:public :static)
    (java-return (dex-invoke-static :self "openDatabase"
                   "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;I)Landroid/database/sqlite/SQLiteDatabase;"
                   (dex-const-string ":memory:") 0 (dex-sget :self "CREATE_IF_NECESSARY" "I"))))
  (:method "deleteDatabase" "(Ljava/io/File;)Z" (file) (:public :static)
    (let ((deleted (dex-invoke-virtual file "Ljava/io/File;" "delete" "()Z")))
      (java-for-each (suffix "[Ljava/lang/String;"
                       (java-array "[Ljava/lang/String;" (dex-const-string "-journal")
                         (dex-const-string "-shm") (dex-const-string "-wal")))
        (setq deleted (dex-or-int deleted (dex-invoke-virtual
                                            (java-new "Ljava/io/File;" "(Ljava/lang/String;)V"
                                              (java-string
                                                ("Ljava/lang/String;" (dex-invoke-virtual file
                                                                        "Ljava/io/File;" "getPath"
                                                                        "()Ljava/lang/String;"))
                                                ("Ljava/lang/String;" suffix))) "Ljava/io/File;" "delete"
                                            "()Z"))))
      (java-return deleted)))
  (:method "releaseMemory" "()I" () (:public :static) (java-return 0))
  (:method "getPath" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "path" "Ljava/lang/String;")))
  (:method "isOpen" "()Z" () (:public)
    (java-return (b2i (dex-if-nez (dex-cmp-long (java-field "handle" "J") (dex-int-to-long 0))))))
  (:method "isReadOnly" "()Z" () (:public)
    (java-return (b2i (dex-if-nez (dex-and-int (java-field "flags" "I") (dex-sget :self "OPEN_READONLY" "I"))))))
  (:method "isInMemoryDatabase" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "path" "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                   "(Ljava/lang/Object;)Z" (dex-const-string ":memory:"))))
  (:method "getVersion" "()I" () (:public)
    (java-return (dex-long-to-int (dex-invoke-direct this :self "longForQuery" "(Ljava/lang/String;)J"
                                    (dex-const-string "PRAGMA user_version;")))))
  (:method "setVersion" "(I)V" (version) (:public)
    (dex-invoke-virtual this :self "execSQL" "(Ljava/lang/String;)V"
      (java-string "PRAGMA user_version = " ("I" version))))
  (:method "getMaximumSize" "()J" () (:public)
    (java-return (dex-mul-long
                   (dex-invoke-direct this :self "longForQuery" "(Ljava/lang/String;)J"
                     (dex-const-string "PRAGMA max_page_count;"))
                   (dex-invoke-virtual this :self "getPageSize" "()J"))))
  (:method "setMaximumSize" "(J)J" (num-bytes) (:public)
    (java-return (dex-invoke-virtual this :self "getMaximumSize" "()J")))
  (:method "getPageSize" "()J" () (:public)
    (java-return (dex-invoke-direct this :self "longForQuery" "(Ljava/lang/String;)J"
                   (dex-const-string "PRAGMA page_size;"))))
  (:method "setPageSize" "(J)V" (num-bytes) (:public)
    (dex-invoke-virtual this :self "execSQL" "(Ljava/lang/String;)V"
      (java-string "PRAGMA page_size = " ("J" num-bytes))))
  (:method "needUpgrade" "(I)Z" (new-version) (:public)
    (java-return (b2i (dex-if-gt new-version (dex-invoke-virtual this :self "getVersion" "()I")))))
  (:method "setLocale" "(Ljava/util/Locale;)V" (locale) (:public))
  (:method "setMaxSqlCacheSize" "(I)V" (cache-size) (:public))
  (:method "setForeignKeyConstraintsEnabled" "(Z)V" (enable) (:public)
    (dex-invoke-virtual this :self "execSQL" "(Ljava/lang/String;)V"
      (java-string "PRAGMA foreign_keys = " ("I" (if (dex-if-nez enable) 1 0)))))
  (:method "enableWriteAheadLogging" "()Z" () (:public)
    (when (or
            (dex-if-nez (dex-invoke-virtual this :self "isInMemoryDatabase" "()Z"))
            (dex-if-nez (dex-invoke-virtual this :self "isReadOnly" "()Z")))
      (java-return 0))
    (dex-try-with ((c (dex-invoke-virtual this :self "rawQuery"
                        "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;"
                        (dex-const-string "PRAGMA journal_mode = WAL") 0)))
      (java-set-field "wal" "Z"
        (b2i (and
               (dex-if-nez (dex-invoke-interface c "Landroid/database/Cursor;" "moveToFirst" "()Z"))
               (dex-if-nez (dex-invoke-virtual (dex-const-string "wal") "Ljava/lang/String;"
                             "equalsIgnoreCase" "(Ljava/lang/String;)Z"
                             (dex-invoke-interface c "Landroid/database/Cursor;" "getString"
                               "(I)Ljava/lang/String;" 0)))))))
    (java-return (java-field "wal" "Z")))
  (:method "disableWriteAheadLogging" "()V" () (:public)
    (dex-try-with ((c (dex-invoke-virtual this :self "rawQuery"
                        "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;"
                        (dex-const-string "PRAGMA journal_mode = DELETE") 0)))
      (dex-invoke-interface c "Landroid/database/Cursor;" "moveToFirst" "()Z"))
    (java-set-field "wal" "Z" 0))
  (:method "isWriteAheadLoggingEnabled" "()Z" () (:public) (java-return (java-field "wal" "Z")))
  (:method "getAttachedDbs" "()Ljava/util/List;" () (:public)
    (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
      (dex-try-with ((c (dex-invoke-virtual this :self "rawQuery"
                          "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;"
                          (dex-const-string "PRAGMA database_list;") 0)))
        (java-loop ((dex-if-nez (dex-invoke-interface c "Landroid/database/Cursor;" "moveToNext" "()Z")))
          (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
            (java-new "Landroid/util/Pair;" "(Ljava/lang/Object;Ljava/lang/Object;)V"
              (dex-invoke-interface c "Landroid/database/Cursor;" "getString" "(I)Ljava/lang/String;" 1)
              (dex-invoke-interface c "Landroid/database/Cursor;" "getString" "(I)Ljava/lang/String;" 2)))))
      (java-return out)))
  (:method "isDatabaseIntegrityOk" "()Z" () (:public)
    (dex-try-with ((c (dex-invoke-virtual this :self "rawQuery"
                        "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;"
                        (dex-const-string "PRAGMA integrity_check(1);") 0)))
      (java-return (b2i (and
                          (dex-if-nez (dex-invoke-interface c "Landroid/database/Cursor;" "moveToFirst" "()Z"))
                          (dex-if-nez (dex-invoke-virtual (dex-const-string "ok") "Ljava/lang/String;"
                                        "equalsIgnoreCase" "(Ljava/lang/String;)Z"
                                        (dex-invoke-interface c "Landroid/database/Cursor;" "getString"
                                          "(I)Ljava/lang/String;" 0))))))))
  (:method "isDbLockedByCurrentThread" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
                   "Ljava/util/concurrent/locks/ReentrantLock;" "isHeldByCurrentThread" "()Z")))
  (:method "isDbLockedByOtherThreads" "()Z" () (:public)
    (java-return (b2i (and
                        (dex-if-nez (dex-invoke-virtual
                                      (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
                                      "Ljava/util/concurrent/locks/ReentrantLock;" "isLocked" "()Z"))
                        (not (dex-if-nez (dex-invoke-virtual
                                           (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
                                           "Ljava/util/concurrent/locks/ReentrantLock;"
                                           "isHeldByCurrentThread" "()Z")))))))
  (:method "longForQuery" "(Ljava/lang/String;)J" (sql) (:private)
    (java-return (dex-invoke-virtual
                   (java-new "Landroid/database/sqlite/SQLiteStatement;"
                     "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V" this
                     sql 0) "Landroid/database/sqlite/SQLiteStatement;" "simpleQueryForLong" "()J")))
  (:method "onAllReferencesReleased" "()V" () (:protected)
    (dex-invoke-virtual (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
      "Ljava/util/concurrent/locks/ReentrantLock;" "lock" "()V")
    (dex-try
      (progn
        (when (dex-if-nez (dex-cmp-long (java-field "handle" "J") (dex-int-to-long 0)))
          (dex-invoke-static "Lsnx/android/db/SQLite;" "close" "(J)V" (java-field "handle" "J")))
        (java-set-field "handle" "J" (dex-int-to-long 0)))
      (:finally
        (dex-invoke-virtual (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
          "Ljava/util/concurrent/locks/ReentrantLock;" "unlock" "()V"))))
  (:method "beginTransaction" "()V" () (:public)
    (dex-invoke-direct this :self "begin"
      "(Landroid/database/sqlite/SQLiteTransactionListener;Ljava/lang/String;)V" 0
      (dex-const-string "BEGIN EXCLUSIVE;")))
  (:method "beginTransactionNonExclusive" "()V" () (:public)
    (dex-invoke-direct this :self "begin"
      "(Landroid/database/sqlite/SQLiteTransactionListener;Ljava/lang/String;)V" 0
      (dex-const-string "BEGIN IMMEDIATE;")))
  (:method "beginTransactionReadOnly" "()V" () (:public)
    (dex-invoke-direct this :self "begin"
      "(Landroid/database/sqlite/SQLiteTransactionListener;Ljava/lang/String;)V" 0
      (dex-const-string "BEGIN DEFERRED;")))
  (:method "beginTransactionWithListener" "(Landroid/database/sqlite/SQLiteTransactionListener;)V" (listener)
      (:public)
    (dex-invoke-direct this :self "begin"
      "(Landroid/database/sqlite/SQLiteTransactionListener;Ljava/lang/String;)V" listener
      (dex-const-string "BEGIN EXCLUSIVE;")))
  (:method "beginTransactionWithListenerNonExclusive" "(Landroid/database/sqlite/SQLiteTransactionListener;)V"
      (listener) (:public)
    (dex-invoke-direct this :self "begin"
      "(Landroid/database/sqlite/SQLiteTransactionListener;Ljava/lang/String;)V" listener
      (dex-const-string "BEGIN IMMEDIATE;")))
  (:method "beginTransactionWithListenerReadOnly" "(Landroid/database/sqlite/SQLiteTransactionListener;)V"
      (listener) (:public)
    (dex-invoke-direct this :self "begin"
      "(Landroid/database/sqlite/SQLiteTransactionListener;Ljava/lang/String;)V" listener
      (dex-const-string "BEGIN DEFERRED;")))
  (:method "begin" "(Landroid/database/sqlite/SQLiteTransactionListener;Ljava/lang/String;)V" (listener sql)
      (:private)
    (dex-invoke-virtual (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
      "Ljava/util/concurrent/locks/ReentrantLock;" "lock" "()V")
    (let ((ok 0))
      (dex-try
        (progn
          (when (dex-if-eqz (java-field "depth" "I"))
            (progn
              (dex-invoke-virtual this :self "run"
                "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
                sql 0 (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on"
                        "(J)Ljava/lang/Object;"
                        (:invoke-static :self "lambda$begin$1" "(J)Ljava/lang/Object;")))
              (java-set-field "markedSuccessful" "Z" 0)
              (java-set-field "childFailed" "Z" 0)))
          (java-set-field "markedSuccessful" "Z" 0)
          (java-set-field "depth" "I" (dex-add-int (java-field "depth" "I") 1))
          (dex-invoke-virtual (java-field "listeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
            "(Ljava/lang/Object;)Z" listener)
          (when (dex-if-nez listener)
            (dex-invoke-interface listener "Landroid/database/sqlite/SQLiteTransactionListener;" "onBegin"
              "()V"))
          (setq ok 1))
        (:finally
          (when (not (dex-if-nez ok))
            (dex-invoke-virtual (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
              "Ljava/util/concurrent/locks/ReentrantLock;" "unlock" "()V"))))))
  (:method "setTransactionSuccessful" "()V" () (:public)
    (when (dex-if-eqz (java-field "depth" "I"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Cannot perform this operation because there is no current transaction."))))
    (when (dex-if-nez (java-field "markedSuccessful" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string
                     "Cannot perform this operation because the transaction has already been marked successful."))))
    (java-set-field "markedSuccessful" "Z" 1))
  (:method "endTransaction" "()V" () (:public)
    (when (or
            (dex-if-eqz (java-field "depth" "I"))
            (not (dex-if-nez (dex-invoke-virtual
                               (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
                               "Ljava/util/concurrent/locks/ReentrantLock;" "isHeldByCurrentThread" "()Z"))))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Cannot perform this operation because there is no current transaction."))))
    (dex-try
      (let ((listener (dex-check-cast "Landroid/database/sqlite/SQLiteTransactionListener;"
                        (dex-invoke-virtual (java-field "listeners" "Ljava/util/ArrayList;")
                          "Ljava/util/ArrayList;" "remove" "(I)Ljava/lang/Object;"
                          (dex-sub-int
                            (dex-invoke-virtual (java-field "listeners" "Ljava/util/ArrayList;")
                              "Ljava/util/ArrayList;" "size" "()I") 1)))))
        (let ((success (b2i (and
                              (dex-if-nez (java-field "markedSuccessful" "Z"))
                              (not (dex-if-nez (java-field "childFailed" "Z")))))))
          (when (dex-if-nez listener)
            (if (dex-if-nez success)
              (dex-invoke-interface listener "Landroid/database/sqlite/SQLiteTransactionListener;" "onCommit"
                "()V")
              (dex-invoke-interface listener "Landroid/database/sqlite/SQLiteTransactionListener;"
                "onRollback" "()V")))
          (when (not (dex-if-nez (java-field "markedSuccessful" "Z"))) (java-set-field "childFailed" "Z" 1))
          (java-set-field "markedSuccessful" "Z" 0)
          (if (dex-if-eqz (let* ((%old-1 (java-field "depth" "I")) (%new-2 (dex-sub-int %old-1 1)))
                            (java-set-field "depth" "I" %new-2)
                            %new-2))
            (dex-invoke-virtual this :self "run"
              "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
              (if (dex-if-nez success) (dex-const-string "COMMIT;") (dex-const-string "ROLLBACK;")) 0
              (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on" "(J)Ljava/lang/Object;"
                (:invoke-static :self "lambda$endTransaction$2" "(J)Ljava/lang/Object;")))
            (java-set-field "markedSuccessful" "Z" 0))))
      (:finally
        (dex-invoke-virtual (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
          "Ljava/util/concurrent/locks/ReentrantLock;" "unlock" "()V"))))
  (:method "inTransaction" "()Z" () (:public)
    (java-return (b2i (and
                        (dex-if-gtz (java-field "depth" "I"))
                        (dex-if-nez (dex-invoke-virtual
                                      (java-field "lock" "Ljava/util/concurrent/locks/ReentrantLock;")
                                      "Ljava/util/concurrent/locks/ReentrantLock;" "isHeldByCurrentThread"
                                      "()Z"))))))
  (:method "yieldIfContended" "()Z" () (:public) (java-return 0))
  (:method "yieldIfContendedSafely" "()Z" () (:public) (java-return 0))
  (:method "yieldIfContendedSafely" "(J)Z" (sleep-after-yield-delay) (:public) (java-return 0))
  (:method "compileStatement" "(Ljava/lang/String;)Landroid/database/sqlite/SQLiteStatement;" (sql) (:public)
    (java-return (java-new "Landroid/database/sqlite/SQLiteStatement;"
                   "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V" this sql
                   0)))
  (:method "execSQL" "(Ljava/lang/String;)V" (sql) (:public)
    (dex-invoke-virtual this :self "run"
      "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
      sql 0 (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on" "(J)Ljava/lang/Object;"
              (:invoke-static :self "lambda$execSQL$3" "(J)Ljava/lang/Object;"))))
  (:method "execSQL" "(Ljava/lang/String;[Ljava/lang/Object;)V" (sql bind-args) (:public)
    (dex-invoke-virtual this :self "run"
      "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
      sql bind-args (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on"
                      "(J)Ljava/lang/Object;"
                      (:invoke-static :self "lambda$execSQL$4" "(J)Ljava/lang/Object;"))))
  (:method "execPerConnectionSQL" "(Ljava/lang/String;[Ljava/lang/Object;)V" (sql bind-args) (:public)
    (dex-invoke-virtual this :self "execSQL" "(Ljava/lang/String;[Ljava/lang/Object;)V" sql bind-args))
  (:method "validateSql" "(Ljava/lang/String;Landroid/os/CancellationSignal;)V" (sql cancellation-signal)
      (:public)
    (dex-invoke-virtual this :self "withStatement"
      "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
      sql 0 (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on" "(J)Ljava/lang/Object;"
              (:invoke-static :self "lambda$validateSql$5" "(J)Ljava/lang/Object;"))))
  (:method "rawQuery" "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;" (sql selection-args)
      (:public)
    (java-return (dex-invoke-virtual this :self "rawQueryWithFactory"
                   "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
                   0 sql selection-args 0 0)))
  (:method "rawQuery"
      "(Ljava/lang/String;[Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
      (sql selection-args cancellation-signal) (:public)
    (java-return (dex-invoke-virtual this :self "rawQueryWithFactory"
                   "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
                   0 sql selection-args 0 cancellation-signal)))
  (:method "rawQueryWithFactory"
      "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (factory sql selection-args edit-table) (:public)
    (java-return (dex-invoke-virtual this :self "rawQueryWithFactory"
                   "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
                   factory sql selection-args edit-table 0)))
  (:method "rawQueryWithFactory"
      "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
      (factory sql selection-args edit-table cancellation-signal) (:public)
    (let ((query (java-new "Landroid/database/sqlite/SQLiteQuery;"
                   "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V" this sql
                   selection-args)))
      (let ((driver (java-new "Landroid/database/sqlite/SQLiteDatabase$1;"
                      "(Landroid/database/sqlite/SQLiteDatabase;)V" this)))
        (java-return (if (dex-if-nez factory)
                       (dex-invoke-interface factory "Landroid/database/sqlite/SQLiteDatabase$CursorFactory;"
                         "newCursor"
                         "(Landroid/database/sqlite/SQLiteDatabase;Landroid/database/sqlite/SQLiteCursorDriver;Ljava/lang/String;Landroid/database/sqlite/SQLiteQuery;)Landroid/database/Cursor;"
                         this driver edit-table query)
                       (java-new "Landroid/database/sqlite/SQLiteCursor;"
                         "(Landroid/database/sqlite/SQLiteCursorDriver;Ljava/lang/String;Landroid/database/sqlite/SQLiteQuery;)V"
                         driver edit-table query))))))
  (:method "query"
      "(ZLjava/lang/String;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (distinct table columns selection selection-args group-by having order-by limit) (:public)
    (java-return (dex-invoke-virtual this :self "rawQuery"
                   "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;"
                   (dex-invoke-static "Landroid/database/sqlite/SQLiteQueryBuilder;" "buildQueryString"
                     "(ZLjava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                     distinct table columns selection group-by having order-by limit) selection-args)))
  (:method "query"
      "(ZLjava/lang/String;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/database/Cursor;"
      (distinct table columns selection selection-args group-by having order-by limit cancellation-signal)
      (:public)
    (java-return (dex-invoke-virtual this :self "query"
                   "(ZLjava/lang/String;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
                   distinct table columns selection selection-args group-by having order-by limit)))
  (:method "queryWithFactory"
      "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;ZLjava/lang/String;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (cursor-factory distinct table columns selection selection-args group-by having order-by limit)
      (:public)
    (java-return (dex-invoke-virtual this :self "rawQueryWithFactory"
                   "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
                   cursor-factory
                   (dex-invoke-static "Landroid/database/sqlite/SQLiteQueryBuilder;" "buildQueryString"
                     "(ZLjava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                     distinct table columns selection group-by having order-by limit) selection-args table)))
  (:method "query"
      "(Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (table columns selection selection-args group-by having order-by) (:public)
    (java-return (dex-invoke-virtual this :self "query"
                   "(ZLjava/lang/String;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
                   0 table columns selection selection-args group-by having order-by 0)))
  (:method "query"
      "(Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (table columns selection selection-args group-by having order-by limit) (:public)
    (java-return (dex-invoke-virtual this :self "query"
                   "(ZLjava/lang/String;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
                   0 table columns selection selection-args group-by having order-by limit)))
  (:method "insert" "(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;)J"
      (table null-column-hack values) (:public)
    (dex-try
      (java-return (dex-invoke-virtual this :self "insertWithOnConflict"
                     "(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J" table
                     null-column-hack values (dex-sget :self "CONFLICT_NONE" "I")))
      (:catch ("Landroid/database/SQLException;") e (java-return (dex-int-to-long -1)))))
  (:method "insertOrThrow" "(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;)J"
      (table null-column-hack values) (:public)
    (java-return (dex-invoke-virtual this :self "insertWithOnConflict"
                   "(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J" table
                   null-column-hack values (dex-sget :self "CONFLICT_NONE" "I"))))
  (:method "replace" "(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;)J"
      (table null-column-hack initial-values) (:public)
    (dex-try
      (java-return (dex-invoke-virtual this :self "insertWithOnConflict"
                     "(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J" table
                     null-column-hack initial-values (dex-sget :self "CONFLICT_REPLACE" "I")))
      (:catch ("Landroid/database/SQLException;") e (java-return (dex-int-to-long -1)))))
  (:method "replaceOrThrow" "(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;)J"
      (table null-column-hack initial-values) (:public)
    (java-return (dex-invoke-virtual this :self "insertWithOnConflict"
                   "(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J" table
                   null-column-hack initial-values (dex-sget :self "CONFLICT_REPLACE" "I"))))
  (:method "insertWithOnConflict" "(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J"
      (table null-column-hack initial-values conflict-algorithm) (:public)
    (let ((sql (dex-invoke-virtual
                 (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (java-new "Ljava/lang/StringBuilder;" "(Ljava/lang/String;)V"
                         (dex-const-string "INSERT")) "Ljava/lang/StringBuilder;" "append"
                       "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                       (dex-aget-object (dex-sget-object :self "CONFLICT" "[Ljava/lang/String;")
                         conflict-algorithm)) "Ljava/lang/StringBuilder;" "append"
                     "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " INTO "))
                   "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" table)
                 "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 40)))
      (let ((size (if (dex-if-nez initial-values)
                    (dex-invoke-virtual initial-values "Landroid/content/ContentValues;" "size" "()I")
                    0)))
        (let ((args 0))
          (if (dex-if-gtz size)
            (progn
              (setq args (dex-new-array "[Ljava/lang/Object;" size))
              (let ((i 0))
                (java-for-each (col "Ljava/util/Set;"
                                 (dex-invoke-virtual initial-values "Landroid/content/ContentValues;" "keySet"
                                   "()Ljava/util/Set;") :as "Ljava/lang/String;")
                  (dex-invoke-virtual
                    (dex-invoke-virtual sql "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                      (if (dex-if-gtz i) (dex-const-string ",") (dex-const-string "")))
                    "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" col)
                  (let* ((%array-3 args)
                         (%index-4 (let* ((%old-5 i) (%new-6 (dex-add-int %old-5 1))) (setq i %new-6) %old-5)))
                    (dex-aput-object %array-3 %index-4
                      (dex-invoke-virtual initial-values "Landroid/content/ContentValues;" "get"
                        "(Ljava/lang/String;)Ljava/lang/Object;" col))))
                (dex-invoke-virtual
                  (dex-invoke-virtual sql "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;"
                    41) "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                  (dex-const-string " VALUES ("))
                (progn
                  (setq i 0)
                  (java-loop ((dex-if-lt i size) (setq i (dex-add-int i 1)))
                    (dex-invoke-virtual sql "Ljava/lang/StringBuilder;" "append"
                      "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                      (if (dex-if-gtz i) (dex-const-string ",?") (dex-const-string "?")))))))
            (dex-invoke-virtual
              (dex-invoke-virtual sql "Ljava/lang/StringBuilder;" "append"
                "(Ljava/lang/String;)Ljava/lang/StringBuilder;" null-column-hack) "Ljava/lang/StringBuilder;"
              "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string ") VALUES (NULL")))
          (dex-invoke-virtual sql "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 41)
          (java-return (dex-invoke-virtual
                         (java-new "Landroid/database/sqlite/SQLiteStatement;"
                           "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V"
                           this
                           (dex-invoke-virtual sql "Ljava/lang/StringBuilder;" "toString"
                             "()Ljava/lang/String;") args) "Landroid/database/sqlite/SQLiteStatement;"
                         "executeInsert" "()J"))))))
  (:method "delete" "(Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;)I"
      (table where-clause where-args) (:public)
    (java-return (dex-invoke-virtual
                   (java-new "Landroid/database/sqlite/SQLiteStatement;"
                     "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V" this
                     (java-string "DELETE FROM " ("Ljava/lang/String;" table)
                       ("Ljava/lang/String;" (if (and
                                                   (dex-if-nez where-clause)
                                                   (not (dex-if-nez (dex-invoke-virtual where-clause
                                                                      "Ljava/lang/String;" "isEmpty" "()Z"))))
                                               (java-string " WHERE " ("Ljava/lang/String;" where-clause))
                                               (dex-const-string "")))) where-args)
                   "Landroid/database/sqlite/SQLiteStatement;" "executeUpdateDelete" "()I")))
  (:method "update"
      "(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I"
      (table values where-clause where-args) (:public)
    (java-return (dex-invoke-virtual this :self "updateWithOnConflict"
                   "(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;I)I"
                   table values where-clause where-args (dex-sget :self "CONFLICT_NONE" "I"))))
  (:method "updateWithOnConflict"
      "(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;I)I"
      (table values where-clause where-args conflict-algorithm) (:public)
    (when (or
            (dex-if-eqz values)
            (dex-if-nez (dex-invoke-virtual values "Landroid/content/ContentValues;" "isEmpty" "()Z")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Empty values"))))
    (let ((sql (dex-invoke-virtual
                 (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (java-new "Ljava/lang/StringBuilder;" "(Ljava/lang/String;)V"
                         (dex-const-string "UPDATE")) "Ljava/lang/StringBuilder;" "append"
                       "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                       (dex-aget-object (dex-sget-object :self "CONFLICT" "[Ljava/lang/String;")
                         conflict-algorithm)) "Ljava/lang/StringBuilder;" "append"
                     "(C)Ljava/lang/StringBuilder;" 32) "Ljava/lang/StringBuilder;" "append"
                   "(Ljava/lang/String;)Ljava/lang/StringBuilder;" table) "Ljava/lang/StringBuilder;" "append"
                 "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " SET "))))
      (let ((set-values-size (dex-invoke-virtual values "Landroid/content/ContentValues;" "size" "()I")))
        (let ((bind-args-size (if (dex-if-eqz where-args)
                                set-values-size
                                (dex-add-int set-values-size (dex-array-length where-args)))))
          (let ((args (dex-new-array "[Ljava/lang/Object;" bind-args-size)))
            (let ((i 0))
              (java-for-each (col "Ljava/util/Set;"
                               (dex-invoke-virtual values "Landroid/content/ContentValues;" "keySet"
                                 "()Ljava/util/Set;") :as "Ljava/lang/String;")
                (dex-invoke-virtual
                  (dex-invoke-virtual sql "Ljava/lang/StringBuilder;" "append"
                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                    (if (dex-if-gtz i) (dex-const-string ",") (dex-const-string "")))
                  "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" col)
                (let* ((%array-3 args)
                       (%index-4 (let* ((%old-5 i) (%new-6 (dex-add-int %old-5 1))) (setq i %new-6) %old-5)))
                  (dex-aput-object %array-3 %index-4
                    (dex-invoke-virtual values "Landroid/content/ContentValues;" "get"
                      "(Ljava/lang/String;)Ljava/lang/Object;" col)))
                (dex-invoke-virtual sql "Ljava/lang/StringBuilder;" "append"
                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "=?")))
              (when (dex-if-nez where-args)
                (progn
                  (setq i set-values-size)
                  (java-loop ((dex-if-lt i bind-args-size) (setq i (dex-add-int i 1)))
                    (let* ((%array-10 args) (%index-11 i))
                      (dex-aput-object %array-10 %index-11
                        (dex-aget-object where-args (dex-sub-int i set-values-size)))))))
              (when (and
                      (dex-if-nez where-clause)
                      (not (dex-if-nez (dex-invoke-virtual where-clause "Ljava/lang/String;" "isEmpty" "()Z"))))
                (dex-invoke-virtual
                  (dex-invoke-virtual sql "Ljava/lang/StringBuilder;" "append"
                    "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " WHERE "))
                  "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                  where-clause))
              (java-return (dex-invoke-virtual
                             (java-new "Landroid/database/sqlite/SQLiteStatement;"
                               "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V"
                               this
                               (dex-invoke-virtual sql "Ljava/lang/StringBuilder;" "toString"
                                 "()Ljava/lang/String;") args) "Landroid/database/sqlite/SQLiteStatement;"
                             "executeUpdateDelete" "()I"))))))))
  (:method "findEditTable" "(Ljava/lang/String;)Ljava/lang/String;" (tables) (:public :static)
    (let ((spacepos (dex-invoke-virtual tables "Ljava/lang/String;" "indexOf" "(I)I" 32)))
      (let ((commapos (dex-invoke-virtual tables "Ljava/lang/String;" "indexOf" "(I)I" 44)))
        (when (and (dex-if-gtz spacepos) (or (dex-if-lt spacepos commapos) (dex-if-ltz commapos)))
          (java-return (dex-invoke-virtual tables "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0
                         spacepos)))
        (when (and (dex-if-gtz commapos) (or (dex-if-lt commapos spacepos) (dex-if-ltz spacepos)))
          (java-return (dex-invoke-virtual tables "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" 0
                         commapos)))
        (java-return tables))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "SQLiteDatabase: "
                   ("Ljava/lang/String;" (java-field "path" "Ljava/lang/String;")))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CONFLICT" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "") (dex-const-string " OR ROLLBACK ")
        (dex-const-string " OR ABORT ") (dex-const-string " OR FAIL ") (dex-const-string " OR IGNORE ")
        (dex-const-string " OR REPLACE "))))
  (:method "lambda$run$0" "(Landroid/database/sqlite/SQLiteDatabase$Use;J)Ljava/lang/Object;" (use s)
      (:private :static :synthetic)
    (java-loop ((dex-if-eq (dex-invoke-static "Lsnx/android/db/SQLite;" "step" "(J)I" s)
                  (dex-sget "Lsnx/android/db/SQLite;" "ROW" "I"))))
    (java-return (dex-invoke-interface use "Landroid/database/sqlite/SQLiteDatabase$Use;" "on"
                   "(J)Ljava/lang/Object;" s)))
  (:method "lambda$begin$1" "(J)Ljava/lang/Object;" (s) (:private :static :synthetic) (java-return 0))
  (:method "lambda$endTransaction$2" "(J)Ljava/lang/Object;" (s) (:private :static :synthetic)
    (java-return 0))
  (:method "lambda$execSQL$3" "(J)Ljava/lang/Object;" (s) (:private :static :synthetic) (java-return 0))
  (:method "lambda$execSQL$4" "(J)Ljava/lang/Object;" (s) (:private :static :synthetic) (java-return 0))
  (:method "lambda$validateSql$5" "(J)Ljava/lang/Object;" (s) (:private :static :synthetic) (java-return 0)))
(java-class "Landroid/database/sqlite/SQLiteDatabase$CursorFactory;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/database/sqlite/SQLiteDatabase.java" :outer "Landroid/database/sqlite/SQLiteDatabase;")
  (:method "newCursor"
      "(Landroid/database/sqlite/SQLiteDatabase;Landroid/database/sqlite/SQLiteCursorDriver;Ljava/lang/String;Landroid/database/sqlite/SQLiteQuery;)Landroid/database/Cursor;"
      (db master-query edit-table query) (:public :abstract)))
(java-class "Landroid/database/sqlite/SQLiteDatabase$Use;"
  (:super "Ljava/lang/Object;" :access (:static :abstract :interface)
    :source "android/database/sqlite/SQLiteDatabase.java" :outer "Landroid/database/sqlite/SQLiteDatabase;")
  (:method "on" "(J)Ljava/lang/Object;" (statement) (:public :abstract)))
(java-class "Landroid/database/sqlite/SQLiteDatabase$OpenParams;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/database/sqlite/SQLiteDatabase.java" :outer "Landroid/database/sqlite/SQLiteDatabase;")
  (:field "openFlags" "I" (:final))
  (:field "errorHandler" "Landroid/database/DatabaseErrorHandler;" (:final))
  (:method "<init>" "(Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;)V" (b)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "openFlags" "I"
      (dex-iget b "Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;" "flags" "I"))
    (java-set-field "errorHandler" "Landroid/database/DatabaseErrorHandler;"
      (dex-iget-object b "Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;" "errorHandler"
        "Landroid/database/DatabaseErrorHandler;")))
  (:method "getOpenFlags" "()I" () (:public) (java-return (java-field "openFlags" "I")))
  (:method "getErrorHandler" "()Landroid/database/DatabaseErrorHandler;" () (:public)
    (java-return (java-field "errorHandler" "Landroid/database/DatabaseErrorHandler;"))))
(java-class "Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/database/sqlite/SQLiteDatabase.java"
    :outer "Landroid/database/sqlite/SQLiteDatabase$OpenParams;")
  (:field "flags" "I" (:private))
  (:field "errorHandler" "Landroid/database/DatabaseErrorHandler;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Landroid/database/sqlite/SQLiteDatabase$OpenParams;)V" (params) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "flags" "I"
      (dex-iget params "Landroid/database/sqlite/SQLiteDatabase$OpenParams;" "openFlags" "I"))
    (java-set-field "errorHandler" "Landroid/database/DatabaseErrorHandler;"
      (dex-iget-object params "Landroid/database/sqlite/SQLiteDatabase$OpenParams;" "errorHandler"
        "Landroid/database/DatabaseErrorHandler;")))
  (:method "setOpenFlags" "(I)Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;" (open-flags)
      (:public)
    (java-set-field "flags" "I" open-flags)
    (java-return this))
  (:method "addOpenFlags" "(I)Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;" (open-flags)
      (:public)
    (java-set-field "flags" "I" (dex-or-int (java-field "flags" "I") open-flags))
    (java-return this))
  (:method "removeOpenFlags" "(I)Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;" (open-flags)
      (:public)
    (java-set-field "flags" "I" (dex-and-int (java-field "flags" "I") (dex-not-int open-flags)))
    (java-return this))
  (:method "setErrorHandler"
      "(Landroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;"
      (error-handler) (:public)
    (java-set-field "errorHandler" "Landroid/database/DatabaseErrorHandler;" error-handler)
    (java-return this))
  (:method "setCursorFactory"
      "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;"
      (cursor-factory) (:public)
    (java-return this))
  (:method "setLookasideConfig" "(II)Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;"
      (slot-size slot-count) (:public)
    (java-return this))
  (:method "setIdleConnectionTimeout" "(J)Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;"
      (idle-connection-timeout-ms) (:public)
    (java-return this))
  (:method "setJournalMode" "(Ljava/lang/String;)Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;"
      (journal-mode) (:public)
    (java-return this))
  (:method "setSynchronousMode"
      "(Ljava/lang/String;)Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;" (sync-mode) (:public)
    (java-return this))
  (:method "build" "()Landroid/database/sqlite/SQLiteDatabase$OpenParams;" () (:public)
    (java-return (java-new "Landroid/database/sqlite/SQLiteDatabase$OpenParams;"
                   "(Landroid/database/sqlite/SQLiteDatabase$OpenParams$Builder;)V" this))))
(java-class "Landroid/database/sqlite/SQLiteDatabase$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/database/sqlite/SQLiteCursorDriver;")
    :source "android/database/sqlite/SQLiteDatabase.java")
  (:field "this$0" "Landroid/database/sqlite/SQLiteDatabase;" (:final :synthetic))
  (:method "<init>" "(Landroid/database/sqlite/SQLiteDatabase;)V" (%outer) (:constructor)
    (java-set-field "this$0" "Landroid/database/sqlite/SQLiteDatabase;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "query"
      "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;[Ljava/lang/String;)Landroid/database/Cursor;"
      (f bind-args) (:public)
    (java-return 0))
  (:method "cursorDeactivated" "()V" () (:public))
  (:method "cursorRequeried" "(Landroid/database/Cursor;)V" (cursor) (:public))
  (:method "cursorClosed" "()V" () (:public))
  (:method "setBindArguments" "([Ljava/lang/String;)V" (bind-args) (:public)))
(java-class "Landroid/database/sqlite/SQLiteDatabaseCorruptException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteDatabaseCorruptException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteDatabaseLockedException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteDatabaseLockedException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteDatatypeMismatchException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteDatatypeMismatchException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteDiskIOException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteDiskIOException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteDoneException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteDoneException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteException;"
  (:super "Landroid/database/SQLException;" :access (:public)
    :source "android/database/sqlite/SQLiteException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/SQLException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/SQLException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/SQLException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteFullException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteFullException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteMisuseException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteMisuseException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteOpenHelper;"
  (:super "Ljava/lang/Object;" :interfaces ("Ljava/lang/AutoCloseable;") :access (:public :abstract)
    :source "android/database/sqlite/SQLiteOpenHelper.java")
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:field "version" "I" (:private :final))
  (:field "minimumSupportedVersion" "I" (:private :final))
  (:field "factory" "Landroid/database/sqlite/SQLiteDatabase$CursorFactory;" (:private :final))
  (:field "errorHandler" "Landroid/database/DatabaseErrorHandler;" (:private :final))
  (:field "database" "Landroid/database/sqlite/SQLiteDatabase;" (:private))
  (:field "initializing" "Z" (:private))
  (:field "wal" "Z" (:private))
  (:field "params" "Landroid/database/sqlite/SQLiteDatabase$OpenParams;" (:private))
  (:method "<init>"
      "(Landroid/content/Context;Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;I)V"
      (context name factory version) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/content/Context;Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;ILandroid/database/DatabaseErrorHandler;)V"
      context name factory version 0))
  (:method "<init>"
      "(Landroid/content/Context;Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;ILandroid/database/DatabaseErrorHandler;)V"
      (context name factory version error-handler) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/content/Context;Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;IILandroid/database/DatabaseErrorHandler;)V"
      context name factory version 0 error-handler))
  (:method "<init>"
      "(Landroid/content/Context;Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$OpenParams;)V"
      (context name version open-params) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/content/Context;Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;IILandroid/database/DatabaseErrorHandler;)V"
      context name 0 version 0
      (dex-invoke-virtual open-params "Landroid/database/sqlite/SQLiteDatabase$OpenParams;" "getErrorHandler"
        "()Landroid/database/DatabaseErrorHandler;"))
    (java-set-field "params" "Landroid/database/sqlite/SQLiteDatabase$OpenParams;" open-params))
  (:method "<init>"
      "(Landroid/content/Context;Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;IILandroid/database/DatabaseErrorHandler;)V"
      (context name factory version minimum-supported-version error-handler) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (when (dex-if-lt version 1)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Version must be >= 1, was " ("I" version)))))
    (java-set-field "context" "Landroid/content/Context;" context)
    (java-set-field "name" "Ljava/lang/String;" name)
    (java-set-field "factory" "Landroid/database/sqlite/SQLiteDatabase$CursorFactory;" factory)
    (java-set-field "version" "I" version)
    (java-set-field "minimumSupportedVersion" "I"
      (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0 minimum-supported-version))
    (java-set-field "errorHandler" "Landroid/database/DatabaseErrorHandler;" error-handler))
  (:method "getDatabaseName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "setWriteAheadLoggingEnabled" "(Z)V" (enabled) (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "wal" "Z" enabled)
          (when (and
                  (dex-if-nez (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;"))
                  (dex-if-nez (dex-invoke-virtual
                                (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;")
                                "Landroid/database/sqlite/SQLiteDatabase;" "isOpen" "()Z")))
            (if (dex-if-nez enabled)
              (dex-invoke-virtual (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;")
                "Landroid/database/sqlite/SQLiteDatabase;" "enableWriteAheadLogging" "()Z")
              (dex-invoke-virtual (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;")
                "Landroid/database/sqlite/SQLiteDatabase;" "disableWriteAheadLogging" "()V"))))
        (dex-monitor-exit %monitor-1))))
  (:method "setLookasideConfig" "(II)V" (slot-size slot-count) (:public))
  (:method "setOpenParams" "(Landroid/database/sqlite/SQLiteDatabase$OpenParams;)V" (open-params) (:public)
    (java-set-field "params" "Landroid/database/sqlite/SQLiteDatabase$OpenParams;" open-params))
  (:method "setIdleConnectionTimeout" "(J)V" (idle-connection-timeout-ms) (:public))
  (:method "getWritableDatabase" "()Landroid/database/sqlite/SQLiteDatabase;" () (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-invoke-direct this :self "getDatabaseLocked"
                       "(Z)Landroid/database/sqlite/SQLiteDatabase;" 1))
        (dex-monitor-exit %monitor-1))))
  (:method "getReadableDatabase" "()Landroid/database/sqlite/SQLiteDatabase;" () (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-invoke-direct this :self "getDatabaseLocked"
                       "(Z)Landroid/database/sqlite/SQLiteDatabase;" 0))
        (dex-monitor-exit %monitor-1))))
  (:method "getDatabaseLocked" "(Z)Landroid/database/sqlite/SQLiteDatabase;" (writable) (:private)
    (when (and
            (dex-if-nez (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;"))
            (dex-if-nez (dex-invoke-virtual (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;")
                          "Landroid/database/sqlite/SQLiteDatabase;" "isOpen" "()Z")))
      (java-return (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;")))
    (when (dex-if-nez (java-field "initializing" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "getDatabase called recursively"))))
    (let ((db 0))
      (dex-try
        (progn
          (java-set-field "initializing" "Z" 1)
          (if (dex-if-eqz (java-field "name" "Ljava/lang/String;"))
            (setq db (dex-invoke-static "Landroid/database/sqlite/SQLiteDatabase;" "create"
                       "(Landroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;"
                       0))
            (let ((path (dex-invoke-virtual
                          (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                            "Landroid/content/Context;" "getDatabasePath" "(Ljava/lang/String;)Ljava/io/File;"
                            (java-field "name" "Ljava/lang/String;")) "Ljava/io/File;" "getPath"
                          "()Ljava/lang/String;")))
              (setq db (dex-invoke-static "Landroid/database/sqlite/SQLiteDatabase;" "openDatabase"
                         "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;ILandroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
                         path (java-field "factory" "Landroid/database/sqlite/SQLiteDatabase$CursorFactory;")
                         (dex-sget "Landroid/database/sqlite/SQLiteDatabase;" "CREATE_IF_NECESSARY" "I")
                         (java-field "errorHandler" "Landroid/database/DatabaseErrorHandler;")))))
          (dex-invoke-virtual this :self "onConfigure" "(Landroid/database/sqlite/SQLiteDatabase;)V" db)
          (when (dex-if-nez (java-field "wal" "Z"))
            (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;" "enableWriteAheadLogging" "()Z"))
          (let ((current (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;" "getVersion" "()I")))
            (when (dex-if-ne current (java-field "version" "I"))
              (progn
                (when (and
                        (dex-if-gtz current)
                        (dex-if-lt current (java-field "minimumSupportedVersion" "I")))
                  (progn
                    (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;" "close" "()V")
                    (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                      "Landroid/content/Context;" "deleteDatabase" "(Ljava/lang/String;)Z"
                      (java-field "name" "Ljava/lang/String;"))
                    (setq db (dex-invoke-static "Landroid/database/sqlite/SQLiteDatabase;" "openDatabase"
                               "(Ljava/lang/String;Landroid/database/sqlite/SQLiteDatabase$CursorFactory;ILandroid/database/DatabaseErrorHandler;)Landroid/database/sqlite/SQLiteDatabase;"
                               (dex-invoke-virtual
                                 (dex-invoke-virtual (java-field "context" "Landroid/content/Context;")
                                   "Landroid/content/Context;" "getDatabasePath"
                                   "(Ljava/lang/String;)Ljava/io/File;"
                                   (java-field "name" "Ljava/lang/String;")) "Ljava/io/File;" "getPath"
                                 "()Ljava/lang/String;")
                               (java-field "factory" "Landroid/database/sqlite/SQLiteDatabase$CursorFactory;")
                               (dex-sget "Landroid/database/sqlite/SQLiteDatabase;" "CREATE_IF_NECESSARY" "I")
                               (java-field "errorHandler" "Landroid/database/DatabaseErrorHandler;")))
                    (dex-invoke-virtual this :self "onConfigure" "(Landroid/database/sqlite/SQLiteDatabase;)V"
                      db)
                    (setq current 0)))
                (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;" "beginTransaction" "()V")
                (dex-try
                  (progn
                    (if (dex-if-eqz current)
                      (dex-invoke-virtual this :self "onCreate" "(Landroid/database/sqlite/SQLiteDatabase;)V"
                        db)
                      (if (dex-if-gt current (java-field "version" "I"))
                        (dex-invoke-virtual this :self "onDowngrade"
                          "(Landroid/database/sqlite/SQLiteDatabase;II)V" db current
                          (java-field "version" "I"))
                        (dex-invoke-virtual this :self "onUpgrade"
                          "(Landroid/database/sqlite/SQLiteDatabase;II)V" db current
                          (java-field "version" "I"))))
                    (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;" "setVersion" "(I)V"
                      (java-field "version" "I"))
                    (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;"
                      "setTransactionSuccessful" "()V"))
                  (:finally
                    (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;" "endTransaction" "()V")))))
            (dex-invoke-virtual this :self "onOpen" "(Landroid/database/sqlite/SQLiteDatabase;)V" db)
            (java-set-field "database" "Landroid/database/sqlite/SQLiteDatabase;" db)
            (java-return db)))
        (:finally
          (java-set-field "initializing" "Z" 0)
          (when (and
                  (dex-if-nez db)
                  (dex-if-ne db (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;")))
            (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;" "close" "()V"))))))
  (:method "close" "()V" () (:public :synchronized)
    (when (dex-if-nez (java-field "initializing" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Closed during initialization"))))
    (when (and
            (dex-if-nez (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;"))
            (dex-if-nez (dex-invoke-virtual (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;")
                          "Landroid/database/sqlite/SQLiteDatabase;" "isOpen" "()Z")))
      (progn
        (dex-invoke-virtual (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;")
          "Landroid/database/sqlite/SQLiteDatabase;" "close" "()V")
        (java-set-field "database" "Landroid/database/sqlite/SQLiteDatabase;" 0))))
  (:method "onConfigure" "(Landroid/database/sqlite/SQLiteDatabase;)V" (db) (:public))
  (:method "onBeforeDelete" "(Landroid/database/sqlite/SQLiteDatabase;)V" (db) (:public))
  (:method "onCreate" "(Landroid/database/sqlite/SQLiteDatabase;)V" (db) (:public :abstract))
  (:method "onUpgrade" "(Landroid/database/sqlite/SQLiteDatabase;II)V" (db old-version new-version)
      (:public :abstract))
  (:method "onDowngrade" "(Landroid/database/sqlite/SQLiteDatabase;II)V" (db old-version new-version)
      (:public)
    (dex-throw (java-new "Landroid/database/sqlite/SQLiteException;" "(Ljava/lang/String;)V"
                 (java-string "Can't downgrade database from version " ("I" old-version) " to "
                   ("I" new-version)))))
  (:method "onOpen" "(Landroid/database/sqlite/SQLiteDatabase;)V" (db) (:public)))
(java-class "Landroid/database/sqlite/SQLiteOutOfMemoryException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteOutOfMemoryException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteProgram;"
  (:super "Landroid/database/sqlite/SQLiteClosable;" :access (:public :abstract)
    :source "android/database/sqlite/SQLiteProgram.java")
  (:field "database" "Landroid/database/sqlite/SQLiteDatabase;" (:final))
  (:field "sql" "Ljava/lang/String;" (:final))
  (:field "args" "[Ljava/lang/Object;" (:final))
  (:field "readOnly" "Z" (:final))
  (:field "columns" "[Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V"
      (db sql bind-args) (:constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteClosable;" "<init>" "()V")
    (java-set-field "database" "Landroid/database/sqlite/SQLiteDatabase;" db)
    (java-set-field "sql" "Ljava/lang/String;"
      (dex-invoke-virtual sql "Ljava/lang/String;" "trim" "()Ljava/lang/String;"))
    (let ((count (dex-new-array "[I" 1)))
      (let ((ro (dex-new-array "[Z" 1)))
        (let ((names (dex-new-array "[[Ljava/lang/String;" 1)))
          (dex-invoke-virtual db "Landroid/database/sqlite/SQLiteDatabase;" "withStatement"
            "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
            (java-field "sql" "Ljava/lang/String;") 0
            (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on" "(J)Ljava/lang/Object;"
              (:invoke-static :self "lambda$new$0" "([I[Z[[Ljava/lang/String;J)Ljava/lang/Object;") count ro
              names))
          (java-set-field "args" "[Ljava/lang/Object;"
            (dex-new-array "[Ljava/lang/Object;" (dex-aget count 0)))
          (java-set-field "readOnly" "Z" (dex-aget-boolean ro 0))
          (java-set-field "columns" "[Ljava/lang/String;" (dex-aget-object names 0))
          (when (dex-if-nez bind-args)
            (progn
              (when (dex-if-gt (dex-array-length bind-args)
                      (dex-array-length (java-field "args" "[Ljava/lang/Object;")))
                (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                             (java-string "Too many bind arguments.  " ("I" (dex-array-length bind-args))
                               " arguments were provided but the statement needs "
                               ("I" (dex-array-length (java-field "args" "[Ljava/lang/Object;")))
                               " arguments."))))
              (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
                bind-args 0 (java-field "args" "[Ljava/lang/Object;") 0 (dex-array-length bind-args))))))))
  (:method "getDatabase" "()Landroid/database/sqlite/SQLiteDatabase;" () (:final)
    (java-return (java-field "database" "Landroid/database/sqlite/SQLiteDatabase;")))
  (:method "getSql" "()Ljava/lang/String;" () (:final) (java-return (java-field "sql" "Ljava/lang/String;")))
  (:method "getColumnNames" "()[Ljava/lang/String;" () (:final)
    (java-return (java-field "columns" "[Ljava/lang/String;")))
  (:method "getUniqueId" "()I" () (:public :final) (java-return -1))
  (:method "bind" "(ILjava/lang/Object;)V" (index value) (:private)
    (when (or
            (dex-if-lt index 1)
            (dex-if-gt index (dex-array-length (java-field "args" "[Ljava/lang/Object;"))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Cannot bind argument at index " ("I" index)
                     " because the index is out of range.  The statement has "
                     ("I" (dex-array-length (java-field "args" "[Ljava/lang/Object;"))) " parameters."))))
    (let* ((%array-1 (java-field "args" "[Ljava/lang/Object;")) (%index-2 (dex-sub-int index 1)))
      (dex-aput-object %array-1 %index-2 value)))
  (:method "bindNull" "(I)V" (index) (:public)
    (dex-invoke-direct this :self "bind" "(ILjava/lang/Object;)V" index 0))
  (:method "bindLong" "(IJ)V" (index value) (:public)
    (dex-invoke-direct this :self "bind" "(ILjava/lang/Object;)V" index
      (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value)))
  (:method "bindDouble" "(ID)V" (index value) (:public)
    (dex-invoke-direct this :self "bind" "(ILjava/lang/Object;)V" index
      (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;" value)))
  (:method "bindString" "(ILjava/lang/String;)V" (index value) (:public)
    (when (dex-if-eqz value)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "the bind value at index " ("I" index) " is null"))))
    (dex-invoke-direct this :self "bind" "(ILjava/lang/Object;)V" index value))
  (:method "bindBlob" "(I[B)V" (index value) (:public)
    (when (dex-if-eqz value)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "the bind value at index " ("I" index) " is null"))))
    (dex-invoke-direct this :self "bind" "(ILjava/lang/Object;)V" index value))
  (:method "clearBindings" "()V" () (:public)
    (dex-invoke-static "Ljava/util/Arrays;" "fill" "([Ljava/lang/Object;Ljava/lang/Object;)V"
      (java-field "args" "[Ljava/lang/Object;") 0))
  (:method "bindAllArgsAsStrings" "([Ljava/lang/String;)V" (bind-args) (:public)
    (when (dex-if-nez bind-args)
      (let* ((i (dex-array-length bind-args)))
        (java-loop ((dex-if-nez i) (setq i (dex-sub-int i 1)))
          (dex-invoke-virtual this :self "bindString" "(ILjava/lang/String;)V" i
            (dex-aget-object bind-args (dex-sub-int i 1)))))))
  (:method "onAllReferencesReleased" "()V" () (:protected)
    (dex-invoke-virtual this :self "clearBindings" "()V"))
  (:method "lambda$new$0" "([I[Z[[Ljava/lang/String;J)Ljava/lang/Object;" (count ro names statement)
      (:private :static :synthetic)
    (let* ((%array-1 count) (%index-2 0))
      (dex-aput %array-1 %index-2
        (dex-invoke-static "Lsnx/android/db/SQLite;" "parameterCount" "(J)I" statement)))
    (let* ((%array-3 ro) (%index-4 0))
      (dex-aput-boolean %array-3 %index-4
        (dex-invoke-static "Lsnx/android/db/SQLite;" "readOnly" "(J)Z" statement)))
    (let ((n (dex-invoke-static "Lsnx/android/db/SQLite;" "columnCount" "(J)I" statement)))
      (let* ((%array-5 names) (%index-6 0))
        (dex-aput-object %array-5 %index-6 (dex-new-array "[Ljava/lang/String;" n)))
      (let* ((i 0))
        (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
          (let* ((%array-9 (dex-aget-object names 0)) (%index-10 i))
            (dex-aput-object %array-9 %index-10
              (dex-invoke-static "Lsnx/android/db/SQLite;" "columnName" "(JI)Ljava/lang/String;" statement i)))))
      (java-return 0))))
(java-class "Landroid/database/sqlite/SQLiteQuery;"
  (:super "Landroid/database/sqlite/SQLiteProgram;" :access (:public :final)
    :source "android/database/sqlite/SQLiteQuery.java")
  (:method "<init>" "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V"
      (db query args) (:constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteProgram;" "<init>"
      "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V" db query args))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "SQLiteQuery: "
                   ("Ljava/lang/String;" (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "sql"
                                           "Ljava/lang/String;"))))))
(java-class "Landroid/database/sqlite/SQLiteQueryBuilder;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/database/sqlite/SQLiteQueryBuilder.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "buildQueryString"
      "(ZLjava/lang/String;[Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
      (distinct tables columns where group-by having order-by limit) (:public :static)
    (when (and
            (and
              (or
                (dex-if-eqz group-by)
                (dex-if-nez (dex-invoke-virtual group-by "Ljava/lang/String;" "isEmpty" "()Z")))
              (dex-if-nez having))
            (not (dex-if-nez (dex-invoke-virtual having "Ljava/lang/String;" "isEmpty" "()Z"))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "HAVING clauses are only permitted when using a groupBy clause"))))
    (let ((q (dex-invoke-virtual (java-new "Ljava/lang/StringBuilder;" "(I)V" 120) "Ljava/lang/StringBuilder;"
               "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "SELECT "))))
      (when (dex-if-nez distinct)
        (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "DISTINCT ")))
      (if (and (dex-if-nez columns) (dex-if-nez (dex-array-length columns)))
        (progn
          (let* ((i 0))
            (java-loop ((dex-if-lt i (dex-array-length columns)) (setq i (dex-add-int i 1)))
              (dex-invoke-virtual
                (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "append"
                  "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                  (if (dex-if-gtz i) (dex-const-string ", ") (dex-const-string "")))
                "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
                (dex-aget-object columns i))))
          (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "append" "(C)Ljava/lang/StringBuilder;" 32))
        (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "* ")))
      (dex-invoke-virtual
        (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string "FROM "))
        "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" tables)
      (when (and
              (dex-if-nez where)
              (not (dex-if-nez (dex-invoke-virtual where "Ljava/lang/String;" "isEmpty" "()Z"))))
        (dex-invoke-virtual
          (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " WHERE "))
          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" where))
      (when (and
              (dex-if-nez group-by)
              (not (dex-if-nez (dex-invoke-virtual group-by "Ljava/lang/String;" "isEmpty" "()Z"))))
        (dex-invoke-virtual
          (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " GROUP BY "))
          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" group-by))
      (when (and
              (dex-if-nez having)
              (not (dex-if-nez (dex-invoke-virtual having "Ljava/lang/String;" "isEmpty" "()Z"))))
        (dex-invoke-virtual
          (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " HAVING "))
          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" having))
      (when (and
              (dex-if-nez order-by)
              (not (dex-if-nez (dex-invoke-virtual order-by "Ljava/lang/String;" "isEmpty" "()Z"))))
        (dex-invoke-virtual
          (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " ORDER BY "))
          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" order-by))
      (when (and
              (dex-if-nez limit)
              (not (dex-if-nez (dex-invoke-virtual limit "Ljava/lang/String;" "isEmpty" "()Z"))))
        (dex-invoke-virtual
          (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/String;)Ljava/lang/StringBuilder;" (dex-const-string " LIMIT "))
          "Ljava/lang/StringBuilder;" "append" "(Ljava/lang/String;)Ljava/lang/StringBuilder;" limit))
      (java-return (dex-invoke-virtual q "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))))
(java-class "Landroid/database/sqlite/SQLiteReadOnlyDatabaseException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteReadOnlyDatabaseException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteStatement;"
  (:super "Landroid/database/sqlite/SQLiteProgram;" :access (:public :final)
    :source "android/database/sqlite/SQLiteStatement.java")
  (:method "<init>" "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V"
      (db sql bind-args) (:constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteProgram;" "<init>"
      "(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;[Ljava/lang/Object;)V" db sql bind-args))
  (:method "execute" "()V" () (:public)
    (dex-invoke-virtual
      (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "database"
        "Landroid/database/sqlite/SQLiteDatabase;") "Landroid/database/sqlite/SQLiteDatabase;" "run"
      "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
      (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "sql" "Ljava/lang/String;")
      (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "args" "[Ljava/lang/Object;")
      (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on" "(J)Ljava/lang/Object;"
        (:invoke-static :self "lambda$execute$0" "(J)Ljava/lang/Object;"))))
  (:method "executeUpdateDelete" "()I" () (:public)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Integer;"
                     (dex-invoke-virtual
                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "database"
                         "Landroid/database/sqlite/SQLiteDatabase;")
                       "Landroid/database/sqlite/SQLiteDatabase;" "run"
                       "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "sql"
                         "Ljava/lang/String;")
                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "args"
                         "[Ljava/lang/Object;")
                       (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on"
                         "(J)Ljava/lang/Object;"
                         (:invoke-direct :self "lambda$executeUpdateDelete$1" "(J)Ljava/lang/Integer;") this)))
                   "Ljava/lang/Integer;" "intValue" "()I")))
  (:method "executeInsert" "()J" () (:public)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Long;"
                     (dex-invoke-virtual
                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "database"
                         "Landroid/database/sqlite/SQLiteDatabase;")
                       "Landroid/database/sqlite/SQLiteDatabase;" "run"
                       "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "sql"
                         "Ljava/lang/String;")
                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "args"
                         "[Ljava/lang/Object;")
                       (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on"
                         "(J)Ljava/lang/Object;"
                         (:invoke-direct :self "lambda$executeInsert$2" "(J)Ljava/lang/Long;") this)))
                   "Ljava/lang/Long;" "longValue" "()J")))
  (:method "simpleQueryForLong" "()J" () (:public)
    (java-return (dex-invoke-virtual
                   (dex-check-cast "Ljava/lang/Long;"
                     (dex-invoke-virtual
                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "database"
                         "Landroid/database/sqlite/SQLiteDatabase;")
                       "Landroid/database/sqlite/SQLiteDatabase;" "withStatement"
                       "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "sql"
                         "Ljava/lang/String;")
                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "args"
                         "[Ljava/lang/Object;")
                       (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on"
                         "(J)Ljava/lang/Object;"
                         (:invoke-static :self "lambda$simpleQueryForLong$3" "(J)Ljava/lang/Long;"))))
                   "Ljava/lang/Long;" "longValue" "()J")))
  (:method "simpleQueryForString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-check-cast "Ljava/lang/String;"
                   (dex-invoke-virtual
                     (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "database"
                       "Landroid/database/sqlite/SQLiteDatabase;") "Landroid/database/sqlite/SQLiteDatabase;"
                     "withStatement"
                     "(Ljava/lang/String;[Ljava/lang/Object;Landroid/database/sqlite/SQLiteDatabase$Use;)Ljava/lang/Object;"
                     (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "sql"
                       "Ljava/lang/String;")
                     (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "args"
                       "[Ljava/lang/Object;")
                     (dex-invoke-custom "Landroid/database/sqlite/SQLiteDatabase$Use;" "on"
                       "(J)Ljava/lang/Object;"
                       (:invoke-static :self "lambda$simpleQueryForString$4" "(J)Ljava/lang/String;"))))))
  (:method "simpleQueryForBlobFileDescriptor" "()Landroid/os/ParcelFileDescriptor;" () (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "snx: blob file descriptors"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "SQLiteProgram: "
                   ("Ljava/lang/String;" (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "sql"
                                           "Ljava/lang/String;")))))
  (:method "lambda$execute$0" "(J)Ljava/lang/Object;" (s) (:private :static :synthetic) (java-return 0))
  (:method "lambda$executeUpdateDelete$1" "(J)Ljava/lang/Integer;" (s) (:private :synthetic)
    (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                   (dex-invoke-static "Lsnx/android/db/SQLite;" "changes" "(J)I"
                     (dex-invoke-virtual
                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "database"
                         "Landroid/database/sqlite/SQLiteDatabase;")
                       "Landroid/database/sqlite/SQLiteDatabase;" "handle" "()J")))))
  (:method "lambda$executeInsert$2" "(J)Ljava/lang/Long;" (s) (:private :synthetic)
    (java-return (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                   (if (dex-if-gtz (dex-invoke-static "Lsnx/android/db/SQLite;" "changes" "(J)I"
                                     (dex-invoke-virtual
                                       (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;"
                                         "database" "Landroid/database/sqlite/SQLiteDatabase;")
                                       "Landroid/database/sqlite/SQLiteDatabase;" "handle" "()J")))
                     (dex-invoke-static "Lsnx/android/db/SQLite;" "lastInsertRowId" "(J)J"
                       (dex-invoke-virtual
                         (dex-iget-object this "Landroid/database/sqlite/SQLiteProgram;" "database"
                           "Landroid/database/sqlite/SQLiteDatabase;")
                         "Landroid/database/sqlite/SQLiteDatabase;" "handle" "()J"))
                     -1))))
  (:method "lambda$simpleQueryForLong$3" "(J)Ljava/lang/Long;" (s) (:private :static :synthetic)
    (when (dex-if-ne (dex-invoke-static "Lsnx/android/db/SQLite;" "step" "(J)I" s)
            (dex-sget "Lsnx/android/db/SQLite;" "ROW" "I"))
      (dex-throw (java-new "Landroid/database/sqlite/SQLiteDoneException;" "()V")))
    (java-return (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;"
                   (dex-invoke-static "Lsnx/android/db/SQLite;" "columnLong" "(JI)J" s 0))))
  (:method "lambda$simpleQueryForString$4" "(J)Ljava/lang/String;" (s) (:private :static :synthetic)
    (when (dex-if-ne (dex-invoke-static "Lsnx/android/db/SQLite;" "step" "(J)I" s)
            (dex-sget "Lsnx/android/db/SQLite;" "ROW" "I"))
      (dex-throw (java-new "Landroid/database/sqlite/SQLiteDoneException;" "()V")))
    (java-return (dex-invoke-static "Lsnx/android/db/SQLite;" "columnString" "(JI)Ljava/lang/String;" s 0))))
(java-class "Landroid/database/sqlite/SQLiteTableLockedException;"
  (:super "Landroid/database/sqlite/SQLiteException;" :access (:public)
    :source "android/database/sqlite/SQLiteTableLockedException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (error) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>" "(Ljava/lang/String;)V" error))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (error cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/database/sqlite/SQLiteException;" "<init>"
      "(Ljava/lang/String;Ljava/lang/Throwable;)V" error cause)))
(java-class "Landroid/database/sqlite/SQLiteTransactionListener;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/database/sqlite/SQLiteTransactionListener.java")
  (:method "onBegin" "()V" () (:public :abstract))
  (:method "onCommit" "()V" () (:public :abstract))
  (:method "onRollback" "()V" () (:public :abstract)))
