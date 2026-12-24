;;;; android-provider.lisp - Java classes of android-provider, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("android/content/" "ContentProvider" "ContentResolver" "ContentValues" "Context")
  ("android/database/" "Cursor")
  ("android/graphics/" "Bitmap" "BitmapFactory" "BitmapFactory$Options" "Point")
  ("android/net/" "Uri" "Uri$Builder")
  ("android/os/" "Bundle" "CancellationSignal" "ParcelFileDescriptor" "Parcelable")
  ("android/provider/" "BaseColumns" "ContactsContract" "DocumentsContract" "DocumentsContract$Document"
    "MediaStore" "MediaStore$Audio" "MediaStore$Images" "MediaStore$MediaColumns" "MediaStore$Video"
    "Settings" "Settings$Table")
  ("android/util/" "Log")
  ("java/io/" "FileNotFoundException" "InputStream")
  ("java/lang/" "Double" "Float" "NumberFormatException" "Object" "String" "Throwable"
    "UnsupportedOperationException")
  ("java/util/" "HashMap" "List" "Set"))
(java-class "~BaseColumns;"
  (:super "~Object;" :access (:public :abstract :interface) :source t)
  (:field "_ID" "~String;" (:public :static :final) (dex-const-string "_id"))
  (:field "_COUNT" "~String;" (:public :static :final) (dex-const-string "_count")))
(java-class "~ContactsContract;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "AUTHORITY" "~String;" (:public :static :final) (dex-const-string "com.android.contacts"))
  (:field "AUTHORITY_URI" "~Uri;" (:public :static :final))
  (:super-init "()V" () (:private :constructor))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "AUTHORITY_URI"
      (dex-invoke-static "~Uri;" "parse" "(~String;)~Uri;" (dex-const-string "content://com.android.contacts")))))
(java-class "Landroid/provider/ContactsContract$Contacts;"
  (:super "~Object;" :interfaces ("~BaseColumns;") :access (:public :static) :source t
    :outer "~ContactsContract;")
  (:fields "~Uri;" (:public :static :final) "CONTENT_URI" "CONTENT_LOOKUP_URI" "CONTENT_FILTER_URI")
  (:field "CONTENT_TYPE" "~String;" (:public :static :final)
    (dex-const-string "vnd.android.cursor.dir/contact"))
  (:field "CONTENT_ITEM_TYPE" "~String;" (:public :static :final)
    (dex-const-string "vnd.android.cursor.item/contact"))
  (:field "DISPLAY_NAME" "~String;" (:public :static :final) (dex-const-string "display_name"))
  (:field "LOOKUP_KEY" "~String;" (:public :static :final) (dex-const-string "lookup"))
  (:field "PHOTO_ID" "~String;" (:public :static :final) (dex-const-string "photo_id"))
  (:field "PHOTO_URI" "~String;" (:public :static :final) (dex-const-string "photo_uri"))
  (:field "PHOTO_THUMBNAIL_URI" "~String;" (:public :static :final) (dex-const-string "photo_thumb_uri"))
  (:field "HAS_PHONE_NUMBER" "~String;" (:public :static :final) (dex-const-string "has_phone_number"))
  (:super-init "()V" () (:private :constructor))
  (:method "lookupContact" "(~ContentResolver;~Uri;)~Uri;" (resolver lookup-uri) (:public :static)
    (java-return 0))
  (:method "openContactPhotoInputStream" "(~ContentResolver;~Uri;Z)~InputStream;"
      (cr contact-uri prefer-highres) (:public :static)
    (java-return 0))
  (:method "openContactPhotoInputStream" "(~ContentResolver;~Uri;)~InputStream;" (cr contact-uri)
      (:public :static)
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "CONTENT_URI" (dex-invoke-static "~Uri;" "withAppendedPath" "(~Uri;~String;)~Uri;"
                               (dex-sget-object "~ContactsContract;" "AUTHORITY_URI" "~Uri;")
                               (dex-const-string "contacts")))
    (java-sput "CONTENT_LOOKUP_URI"
      (dex-invoke-static "~Uri;" "withAppendedPath" "(~Uri;~String;)~Uri;" (java-sget "CONTENT_URI")
        (dex-const-string "lookup")))
    (java-sput "CONTENT_FILTER_URI"
      (dex-invoke-static "~Uri;" "withAppendedPath" "(~Uri;~String;)~Uri;" (java-sget "CONTENT_URI")
        (dex-const-string "filter")))))
(java-class "~DocumentsContract;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "EXTRA_INITIAL_URI" "~String;" (:public :static :final)
    (dex-const-string "android.provider.extra.INITIAL_URI"))
  (:field "METHOD_CREATE_DOCUMENT" "~String;" (:static :final) (dex-const-string "android:createDocument"))
  (:field "METHOD_RENAME_DOCUMENT" "~String;" (:static :final) (dex-const-string "android:renameDocument"))
  (:field "METHOD_DELETE_DOCUMENT" "~String;" (:static :final) (dex-const-string "android:deleteDocument"))
  (:field "METHOD_COPY_DOCUMENT" "~String;" (:static :final) (dex-const-string "android:copyDocument"))
  (:field "METHOD_MOVE_DOCUMENT" "~String;" (:static :final) (dex-const-string "android:moveDocument"))
  (:field "METHOD_REMOVE_DOCUMENT" "~String;" (:static :final) (dex-const-string "android:removeDocument"))
  (:field "METHOD_IS_CHILD_DOCUMENT" "~String;" (:static :final) (dex-const-string "android:isChildDocument"))
  (:field "EXTRA_URI" "~String;" (:static :final) (dex-const-string "uri"))
  (:field "EXTRA_PARENT_URI" "~String;" (:static :final) (dex-const-string "parentUri"))
  (:field "EXTRA_TARGET_URI" "~String;" (:static :final) (dex-const-string "android.content.extra.TARGET_URI"))
  (:field "EXTRA_RESULT" "~String;" (:static :final) (dex-const-string "result"))
  (:super-init "()V" ())
  (:method "isDocumentUri" "(~Context;~Uri;)Z" (context uri) (:public :static)
    (java-return (b2i (and
                        (and
                          (dex-if-nez uri)
                          (dex-if-ge
                            (dex-invoke-interface
                              (dex-invoke-virtual uri "~Uri;" "getPathSegments" "()~List;") "~List;" "size"
                              "()I") 2))
                        (dex-if-nez (dex-invoke-virtual (dex-const-string "document") "~String;" "equals"
                                      "(~Object;)Z" (dex-check-cast "~String;"
                                                      (dex-invoke-interface
                                                        (dex-invoke-virtual uri "~Uri;" "getPathSegments"
                                                          "()~List;") "~List;" "get" "(I)~Object;" 0))))))))
  (:method "isTreeUri" "(~Uri;)Z" (uri) (:public :static)
    (java-return (b2i (and
                        (and
                          (dex-if-nez uri)
                          (dex-if-ge
                            (dex-invoke-interface
                              (dex-invoke-virtual uri "~Uri;" "getPathSegments" "()~List;") "~List;" "size"
                              "()I") 2))
                        (dex-if-nez (dex-invoke-virtual (dex-const-string "tree") "~String;" "equals"
                                      "(~Object;)Z" (dex-check-cast "~String;"
                                                      (dex-invoke-interface
                                                        (dex-invoke-virtual uri "~Uri;" "getPathSegments"
                                                          "()~List;") "~List;" "get" "(I)~Object;" 0))))))))
  (:method "getDocumentId" "(~Uri;)~String;" (document-uri) (:public :static)
    (let ((p (dex-invoke-virtual document-uri "~Uri;" "getPathSegments" "()~List;")))
      (when (and
              (dex-if-ge (dex-invoke-interface p "~List;" "size" "()I") 2)
              (dex-if-nez (dex-invoke-virtual (dex-const-string "document") "~String;" "equals" "(~Object;)Z"
                            (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 0)))))
        (java-return (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 1))))
      (when (and
              (and
                (dex-if-ge (dex-invoke-interface p "~List;" "size" "()I") 4)
                (dex-if-nez (dex-invoke-virtual (dex-const-string "tree") "~String;" "equals" "(~Object;)Z"
                              (dex-check-cast "~String;"
                                (dex-invoke-interface p "~List;" "get" "(I)~Object;" 0)))))
              (dex-if-nez (dex-invoke-virtual (dex-const-string "document") "~String;" "equals" "(~Object;)Z"
                            (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 2)))))
        (java-return (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 3))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(~String;)V"
                   (java-string "Invalid URI: " ("~Object;" document-uri))))))
  (:method "getTreeDocumentId" "(~Uri;)~String;" (document-uri) (:public :static)
    (let ((p (dex-invoke-virtual document-uri "~Uri;" "getPathSegments" "()~List;")))
      (java-return (if (dex-if-ge (dex-invoke-interface p "~List;" "size" "()I") 2)
                     (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 1))
                     0))))
  (:method "buildRootUri" "(~String;~String;)~Uri;" (authority root-id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual (java-new "~Uri$Builder;" "()V") "~Uri$Builder;" "scheme"
                           "(~String;)~Uri$Builder;" (dex-const-string "content")) "~Uri$Builder;" "authority"
                         "(~String;)~Uri$Builder;" authority) "~Uri$Builder;" "appendPath"
                       "(~String;)~Uri$Builder;" (dex-const-string "root")) "~Uri$Builder;" "appendPath"
                     "(~String;)~Uri$Builder;" root-id) "~Uri$Builder;" "build" "()~Uri;")))
  (:method "buildDocumentUri" "(~String;~String;)~Uri;" (authority document-id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual (java-new "~Uri$Builder;" "()V") "~Uri$Builder;" "scheme"
                           "(~String;)~Uri$Builder;" (dex-const-string "content")) "~Uri$Builder;" "authority"
                         "(~String;)~Uri$Builder;" authority) "~Uri$Builder;" "appendPath"
                       "(~String;)~Uri$Builder;" (dex-const-string "document")) "~Uri$Builder;" "appendPath"
                     "(~String;)~Uri$Builder;" document-id) "~Uri$Builder;" "build" "()~Uri;")))
  (:method "buildDocumentUriUsingTree" "(~Uri;~String;)~Uri;" (tree-uri document-id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual
                           (dex-invoke-virtual
                             (dex-invoke-virtual (java-new "~Uri$Builder;" "()V") "~Uri$Builder;" "scheme"
                               "(~String;)~Uri$Builder;" (dex-const-string "content")) "~Uri$Builder;"
                             "authority" "(~String;)~Uri$Builder;"
                             (dex-invoke-virtual tree-uri "~Uri;" "getAuthority" "()~String;"))
                           "~Uri$Builder;" "appendPath" "(~String;)~Uri$Builder;" (dex-const-string "tree"))
                         "~Uri$Builder;" "appendPath" "(~String;)~Uri$Builder;"
                         (java-static "getTreeDocumentId" tree-uri)) "~Uri$Builder;" "appendPath"
                       "(~String;)~Uri$Builder;" (dex-const-string "document")) "~Uri$Builder;" "appendPath"
                     "(~String;)~Uri$Builder;" document-id) "~Uri$Builder;" "build" "()~Uri;")))
  (:method "buildChildDocumentsUriUsingTree" "(~Uri;~String;)~Uri;" (tree-uri parent-document-id)
      (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual
                           (dex-invoke-virtual
                             (dex-invoke-virtual
                               (dex-invoke-virtual (java-new "~Uri$Builder;" "()V") "~Uri$Builder;" "scheme"
                                 "(~String;)~Uri$Builder;" (dex-const-string "content")) "~Uri$Builder;"
                               "authority" "(~String;)~Uri$Builder;"
                               (dex-invoke-virtual tree-uri "~Uri;" "getAuthority" "()~String;"))
                             "~Uri$Builder;" "appendPath" "(~String;)~Uri$Builder;" (dex-const-string "tree"))
                           "~Uri$Builder;" "appendPath" "(~String;)~Uri$Builder;"
                           (java-static "getTreeDocumentId" tree-uri)) "~Uri$Builder;" "appendPath"
                         "(~String;)~Uri$Builder;" (dex-const-string "document")) "~Uri$Builder;" "appendPath"
                       "(~String;)~Uri$Builder;" parent-document-id) "~Uri$Builder;" "appendPath"
                     "(~String;)~Uri$Builder;" (dex-const-string "children")) "~Uri$Builder;" "build"
                   "()~Uri;")))
  (:method "buildChildDocumentsUri" "(~String;~String;)~Uri;" (authority parent-document-id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual
                           (dex-invoke-virtual (java-new "~Uri$Builder;" "()V") "~Uri$Builder;" "scheme"
                             "(~String;)~Uri$Builder;" (dex-const-string "content")) "~Uri$Builder;"
                           "authority" "(~String;)~Uri$Builder;" authority) "~Uri$Builder;" "appendPath"
                         "(~String;)~Uri$Builder;" (dex-const-string "document")) "~Uri$Builder;" "appendPath"
                       "(~String;)~Uri$Builder;" parent-document-id) "~Uri$Builder;" "appendPath"
                     "(~String;)~Uri$Builder;" (dex-const-string "children")) "~Uri$Builder;" "build"
                   "()~Uri;")))
  (:method "buildTreeDocumentUri" "(~String;~String;)~Uri;" (authority document-id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual (java-new "~Uri$Builder;" "()V") "~Uri$Builder;" "scheme"
                           "(~String;)~Uri$Builder;" (dex-const-string "content")) "~Uri$Builder;" "authority"
                         "(~String;)~Uri$Builder;" authority) "~Uri$Builder;" "appendPath"
                       "(~String;)~Uri$Builder;" (dex-const-string "tree")) "~Uri$Builder;" "appendPath"
                     "(~String;)~Uri$Builder;" document-id) "~Uri$Builder;" "build" "()~Uri;")))
  (:method "call" "(~ContentResolver;~Uri;~String;~Bundle;)~Bundle;" (content uri method in)
      (:private :static)
    (dex-try
      (java-return (dex-invoke-virtual content "~ContentResolver;" "call"
                     "(~String;~String;~String;~Bundle;)~Bundle;"
                     (dex-invoke-virtual uri "~Uri;" "getAuthority" "()~String;") method 0 in))
      (:catch ("Ljava/lang/IllegalArgumentException;" "~UnsupportedOperationException;"
                "Ljava/lang/IllegalStateException;") e
        (dex-invoke-static "~Log;" "w" "(~String;~String;~Throwable;)I" (dex-const-string "DocumentsContract")
          (java-string "Failed " ("~String;" method) " on " ("~Object;" uri)) e)
        (java-return 0))))
  (:method "uriOf" "(~Bundle;)~Uri;" (out) (:private :static)
    (java-return (if (dex-if-nez out)
                   (dex-check-cast "~Uri;" (dex-invoke-virtual out "~Bundle;" "getParcelable"
                                             "(~String;)~Parcelable;" (java-sget "EXTRA_URI")))
                   0)))
  (:method "createDocument" "(~ContentResolver;~Uri;~String;~String;)~Uri;"
      (content parent-document-uri mime-type display-name) (:public :static)
    (let ((in (java-new "~Bundle;" "()V")))
      (dex-invoke-virtual in "~Bundle;" "putParcelable" "(~String;~Parcelable;)V" (java-sget "EXTRA_URI")
        parent-document-uri)
      (dex-invoke-virtual in "~Bundle;" "putString" "(~String;~String;)V"
        (dex-sget-object "~DocumentsContract$Document;" "COLUMN_MIME_TYPE" "~String;") mime-type)
      (dex-invoke-virtual in "~Bundle;" "putString" "(~String;~String;)V"
        (dex-sget-object "~DocumentsContract$Document;" "COLUMN_DISPLAY_NAME" "~String;") display-name)
      (java-return (java-static "uriOf" (java-static "call" content parent-document-uri
                                          (java-sget "METHOD_CREATE_DOCUMENT") in)))))
  (:method "renameDocument" "(~ContentResolver;~Uri;~String;)~Uri;" (content document-uri display-name)
      (:public :static)
    (let ((in (java-new "~Bundle;" "()V")))
      (dex-invoke-virtual in "~Bundle;" "putParcelable" "(~String;~Parcelable;)V" (java-sget "EXTRA_URI")
        document-uri)
      (dex-invoke-virtual in "~Bundle;" "putString" "(~String;~String;)V"
        (dex-sget-object "~DocumentsContract$Document;" "COLUMN_DISPLAY_NAME" "~String;") display-name)
      (let ((out (java-static "call" content document-uri (java-sget "METHOD_RENAME_DOCUMENT") in)))
        (when (dex-if-eqz out) (java-return 0))
        (let ((renamed (java-static "uriOf" out)))
          (java-return (if (dex-if-nez renamed) renamed document-uri))))))
  (:method "deleteDocument" "(~ContentResolver;~Uri;)Z" (content document-uri) (:public :static)
    (let ((in (java-new "~Bundle;" "()V")))
      (dex-invoke-virtual in "~Bundle;" "putParcelable" "(~String;~Parcelable;)V" (java-sget "EXTRA_URI")
        document-uri)
      (java-return (b2i (dex-if-nez (java-static "call" content document-uri
                                      (java-sget "METHOD_DELETE_DOCUMENT") in))))))
  (:method "removeDocument" "(~ContentResolver;~Uri;~Uri;)Z" (content document-uri parent-document-uri)
      (:public :static)
    (let ((in (java-new "~Bundle;" "()V")))
      (dex-invoke-virtual in "~Bundle;" "putParcelable" "(~String;~Parcelable;)V" (java-sget "EXTRA_URI")
        document-uri)
      (dex-invoke-virtual in "~Bundle;" "putParcelable" "(~String;~Parcelable;)V"
        (java-sget "EXTRA_PARENT_URI") parent-document-uri)
      (java-return (b2i (dex-if-nez (java-static "call" content document-uri
                                      (java-sget "METHOD_REMOVE_DOCUMENT") in))))))
  (:method "copyDocument" "(~ContentResolver;~Uri;~Uri;)~Uri;"
      (content source-document-uri target-parent-document-uri) (:public :static)
    (let ((in (java-new "~Bundle;" "()V")))
      (dex-invoke-virtual in "~Bundle;" "putParcelable" "(~String;~Parcelable;)V" (java-sget "EXTRA_URI")
        source-document-uri)
      (dex-invoke-virtual in "~Bundle;" "putParcelable" "(~String;~Parcelable;)V"
        (java-sget "EXTRA_TARGET_URI") target-parent-document-uri)
      (java-return (java-static "uriOf" (java-static "call" content source-document-uri
                                          (java-sget "METHOD_COPY_DOCUMENT") in)))))
  (:method "moveDocument" "(~ContentResolver;~Uri;~Uri;~Uri;)~Uri;"
      (content source-document-uri source-parent-document-uri target-parent-document-uri) (:public :static)
    (let ((in (java-new "~Bundle;" "()V")))
      (dex-invoke-virtual in "~Bundle;" "putParcelable" "(~String;~Parcelable;)V" (java-sget "EXTRA_URI")
        source-document-uri)
      (dex-invoke-virtual in "~Bundle;" "putParcelable" "(~String;~Parcelable;)V"
        (java-sget "EXTRA_PARENT_URI") source-parent-document-uri)
      (dex-invoke-virtual in "~Bundle;" "putParcelable" "(~String;~Parcelable;)V"
        (java-sget "EXTRA_TARGET_URI") target-parent-document-uri)
      (java-return (java-static "uriOf" (java-static "call" content source-document-uri
                                          (java-sget "METHOD_MOVE_DOCUMENT") in)))))
  (:method "buildDocumentUriMaybeUsingTree" "(~Uri;~String;)~Uri;" (base document-id) (:static)
    (java-return (if (dex-if-nez (java-static "isTreeUri" base))
                   (java-static "buildDocumentUriUsingTree" base document-id)
                   (java-static "buildDocumentUri"
                     (dex-invoke-virtual base "~Uri;" "getAuthority" "()~String;") document-id)))))
(java-class "~DocumentsContract$Document;"
  (:super "~Object;" :access (:public :static :final) :source t :outer "~DocumentsContract;")
  (:field "COLUMN_DOCUMENT_ID" "~String;" (:public :static :final) (dex-const-string "document_id"))
  (:field "COLUMN_MIME_TYPE" "~String;" (:public :static :final) (dex-const-string "mime_type"))
  (:field "COLUMN_DISPLAY_NAME" "~String;" (:public :static :final) (dex-const-string "_display_name"))
  (:field "COLUMN_LAST_MODIFIED" "~String;" (:public :static :final) (dex-const-string "last_modified"))
  (:field "COLUMN_FLAGS" "~String;" (:public :static :final) (dex-const-string "flags"))
  (:field "COLUMN_SIZE" "~String;" (:public :static :final) (dex-const-string "_size"))
  (:field "MIME_TYPE_DIR" "~String;" (:public :static :final)
    (dex-const-string "vnd.android.document/directory"))
  (:super-init "()V" ()))
(java-class "Landroid/provider/DocumentsProvider;"
  (:super "~ContentProvider;" :access (:public :abstract) :source t)
  (:super-init "()V" ())
  (:method "queryRoots" "([~String;)~Cursor;" (projection) (:public :abstract))
  (:method "queryDocument" "(~String;[~String;)~Cursor;" (document-id projection) (:public :abstract))
  (:method "queryChildDocuments" "(~String;[~String;~String;)~Cursor;"
      (parent-document-id projection sort-order) (:public :abstract))
  (:method "queryChildDocuments" "(~String;[~String;~Bundle;)~Cursor;"
      (parent-document-id projection query-args) (:public)
    (java-return (dex-invoke-virtual this :self "queryChildDocuments" "(~String;[~String;~String;)~Cursor;"
                   parent-document-id projection
                   (if (dex-if-nez query-args)
                     (dex-invoke-virtual query-args "~Bundle;" "getString" "(~String;)~String;"
                       (dex-const-string "android:query-arg-sql-sort-order"))
                     0))))
  (:method "openDocument" "(~String;~String;~CancellationSignal;)~ParcelFileDescriptor;"
      (document-id mode signal) (:public :abstract))
  (:method "queryRecentDocuments" "(~String;[~String;)~Cursor;" (root-id projection) (:public)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Recent not supported"))))
  (:method "querySearchDocuments" "(~String;~String;[~String;)~Cursor;" (root-id query projection) (:public)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Search not supported"))))
  (:method "isChildDocument" "(~String;~String;)Z" (parent-document-id document-id) (:public) (java-return 0))
  (:method "createDocument" "(~String;~String;~String;)~String;" (parent-document-id mime-type display-name)
      (:public)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Create not supported"))))
  (:method "renameDocument" "(~String;~String;)~String;" (document-id display-name) (:public)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Rename not supported"))))
  (:method "deleteDocument" "(~String;)V" (document-id) (:public)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Delete not supported"))))
  (:method "copyDocument" "(~String;~String;)~String;" (source-document-id target-parent-document-id)
      (:public)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Copy not supported"))))
  (:method "moveDocument" "(~String;~String;~String;)~String;"
      (source-document-id source-parent-document-id target-parent-document-id) (:public)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Move not supported"))))
  (:method "removeDocument" "(~String;~String;)V" (document-id parent-document-id) (:public)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Remove not supported"))))
  (:method "openDocumentThumbnail"
      "(~String;~Point;~CancellationSignal;)Landroid/content/res/AssetFileDescriptor;"
      (document-id size-hint signal) (:public)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Thumbnails not supported"))))
  (:method "getDocumentType" "(~String;)~String;" (document-id) (:public)
    (dex-try-with ((c (java-self "queryDocument" this document-id 0)))
      (when (and (dex-if-nez c) (dex-if-nez (dex-invoke-interface c "~Cursor;" "moveToFirst" "()Z")))
        (let ((i (dex-invoke-interface c "~Cursor;" "getColumnIndex" "(~String;)I"
                   (dex-sget-object "~DocumentsContract$Document;" "COLUMN_MIME_TYPE" "~String;"))))
          (java-return (if (dex-if-gez i) (dex-invoke-interface c "~Cursor;" "getString" "(I)~String;" i) 0)))))
    (java-return 0))
  (:method "documentOf" "(~Uri;)~String;" (uri) (:private :static)
    (let ((p (dex-invoke-virtual uri "~Uri;" "getPathSegments" "()~List;")))
      (when (and
              (dex-if-ge (dex-invoke-interface p "~List;" "size" "()I") 2)
              (dex-if-nez (dex-invoke-virtual (dex-const-string "document") "~String;" "equals" "(~Object;)Z"
                            (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 0)))))
        (java-return (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 1))))
      (when (and
              (and
                (dex-if-ge (dex-invoke-interface p "~List;" "size" "()I") 4)
                (dex-if-nez (dex-invoke-virtual (dex-const-string "tree") "~String;" "equals" "(~Object;)Z"
                              (dex-check-cast "~String;"
                                (dex-invoke-interface p "~List;" "get" "(I)~Object;" 0)))))
              (dex-if-nez (dex-invoke-virtual (dex-const-string "document") "~String;" "equals" "(~Object;)Z"
                            (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 2)))))
        (java-return (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 3))))
      (when (and
              (dex-if-eq (dex-invoke-interface p "~List;" "size" "()I") 2)
              (dex-if-nez (dex-invoke-virtual (dex-const-string "tree") "~String;" "equals" "(~Object;)Z"
                            (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 0)))))
        (java-return (dex-check-cast "~String;" (dex-invoke-interface p "~List;" "get" "(I)~Object;" 1))))
      (java-return 0)))
  (:method "children" "(~Uri;)Z" (uri) (:private :static)
    (let ((p (dex-invoke-virtual uri "~Uri;" "getPathSegments" "()~List;")))
      (java-return (b2i (and
                          (not (dex-if-nez (dex-invoke-interface p "~List;" "isEmpty" "()Z")))
                          (dex-if-nez (dex-invoke-virtual (dex-const-string "children") "~String;" "equals"
                                        "(~Object;)Z" (dex-check-cast "~String;"
                                                        (dex-invoke-interface p "~List;" "get" "(I)~Object;"
                                                          (dex-sub-int
                                                            (dex-invoke-interface p "~List;" "size" "()I") 1))))))))))
  (:method "query" "(~Uri;[~String;~String;[~String;~String;)~Cursor;"
      (uri projection selection selection-args sort-order) (:public :final)
    (dex-try
      (let ((p (dex-invoke-virtual uri "~Uri;" "getPathSegments" "()~List;")))
        (when (and
                (dex-if-eq (dex-invoke-interface p "~List;" "size" "()I") 1)
                (dex-if-nez (dex-invoke-virtual (dex-const-string "root") "~String;" "equals" "(~Object;)Z"
                              (dex-check-cast "~String;"
                                (dex-invoke-interface p "~List;" "get" "(I)~Object;" 0)))))
          (java-return (java-self "queryRoots" this projection)))
        (let ((document (java-static "documentOf" uri)))
          (when (dex-if-eqz document)
            (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                         (java-string "Unsupported Uri " ("~Object;" uri)))))
          (java-return (if (dex-if-nez (java-static "children" uri))
                         (dex-invoke-virtual this :self "queryChildDocuments"
                           "(~String;[~String;~String;)~Cursor;" document projection sort-order)
                         (java-self "queryDocument" this document projection)))))
      (:catch ("~FileNotFoundException;") e
        (dex-invoke-static "~Log;" "w" "(~String;~String;~Throwable;)I" (dex-const-string "DocumentsProvider")
          (dex-const-string "Failed during query") e)
        (java-return 0))))
  (:method "getType" "(~Uri;)~String;" (uri) (:public :final)
    (let ((document (java-static "documentOf" uri)))
      (when (or (dex-if-eqz document) (dex-if-nez (java-static "children" uri))) (java-return 0))
      (dex-try
        (java-return (java-self "getDocumentType" this document))
        (:catch ("~FileNotFoundException;") e (java-return 0)))))
  (:method "call" "(~String;~String;~Bundle;)~Bundle;" (method arg extras) (:public)
    (when (or
            (dex-if-eqz method)
            (not (dex-if-nez (dex-invoke-virtual method "~String;" "startsWith" "(~String;)Z"
                               (dex-const-string "android:")))))
      (java-return (dex-invoke-super this "~ContentProvider;" "call" "(~String;~String;~Bundle;)~Bundle;"
                     method arg extras)))
    (dex-try
      (let ((uri (if (dex-if-nez extras)
                   (dex-check-cast "~Uri;" (dex-invoke-virtual extras "~Bundle;" "getParcelable"
                                             "(~String;)~Parcelable;"
                                             (dex-sget-object "~DocumentsContract;" "EXTRA_URI" "~String;")))
                   0)))
        (let ((id (if (dex-if-nez uri) (java-static "documentOf" uri) 0)))
          (let ((out (java-new "~Bundle;" "()V")))
            (block break-1
              (let ((%switch-2 method))
                (tagbody
                  (dex-string-switch %switch-2 (("android:createDocument") case-3)
                    (("android:renameDocument") case-4) (("android:deleteDocument") case-5)
                    (("android:removeDocument") case-6) (("android:copyDocument") case-7)
                    (("android:moveDocument") case-8) (:default case-9))
                  case-3
                  (let ((made (java-self "createDocument" this id
                                (dex-invoke-virtual extras "~Bundle;" "getString" "(~String;)~String;"
                                  (dex-sget-object "~DocumentsContract$Document;" "COLUMN_MIME_TYPE"
                                    "~String;")) (dex-invoke-virtual extras "~Bundle;" "getString"
                                                   "(~String;)~String;" (dex-sget-object
                                                                          "~DocumentsContract$Document;"
                                                                          "COLUMN_DISPLAY_NAME" "~String;")))))
                    (when (dex-if-eqz made) (java-return 0))
                    (dex-invoke-virtual out "~Bundle;" "putParcelable" "(~String;~Parcelable;)V"
                      (dex-sget-object "~DocumentsContract;" "EXTRA_URI" "~String;")
                      (dex-invoke-static "~DocumentsContract;" "buildDocumentUriMaybeUsingTree"
                        "(~Uri;~String;)~Uri;" uri made)))
                  (return-from break-1)
                  case-4
                  (let ((renamed (java-self "renameDocument" this id
                                   (dex-invoke-virtual extras "~Bundle;" "getString" "(~String;)~String;"
                                     (dex-sget-object "~DocumentsContract$Document;" "COLUMN_DISPLAY_NAME"
                                       "~String;")))))
                    (when (dex-if-nez renamed)
                      (dex-invoke-virtual out "~Bundle;" "putParcelable" "(~String;~Parcelable;)V"
                        (dex-sget-object "~DocumentsContract;" "EXTRA_URI" "~String;")
                        (dex-invoke-static "~DocumentsContract;" "buildDocumentUriMaybeUsingTree"
                          "(~Uri;~String;)~Uri;" uri renamed))))
                  (return-from break-1)
                  case-5
                  (java-self "deleteDocument" this id)
                  (return-from break-1)
                  case-6
                  (let ((parent (dex-check-cast "~Uri;" (dex-invoke-virtual extras "~Bundle;" "getParcelable"
                                                          "(~String;)~Parcelable;"
                                                          (dex-sget-object "~DocumentsContract;"
                                                            "EXTRA_PARENT_URI" "~String;")))))
                    (java-self "removeDocument" this id (java-static "documentOf" parent)))
                  (return-from break-1)
                  case-7
                  (let ((target (dex-check-cast "~Uri;" (dex-invoke-virtual extras "~Bundle;" "getParcelable"
                                                          "(~String;)~Parcelable;"
                                                          (dex-sget-object "~DocumentsContract;"
                                                            "EXTRA_TARGET_URI" "~String;")))))
                    (let ((copied (java-self "copyDocument" this id (java-static "documentOf" target))))
                      (when (dex-if-nez copied)
                        (dex-invoke-virtual out "~Bundle;" "putParcelable" "(~String;~Parcelable;)V"
                          (dex-sget-object "~DocumentsContract;" "EXTRA_URI" "~String;")
                          (dex-invoke-static "~DocumentsContract;" "buildDocumentUriMaybeUsingTree"
                            "(~Uri;~String;)~Uri;" target copied)))))
                  (return-from break-1)
                  case-8
                  (let ((parent-2 (dex-check-cast "~Uri;" (dex-invoke-virtual extras "~Bundle;"
                                                            "getParcelable" "(~String;)~Parcelable;"
                                                            (dex-sget-object "~DocumentsContract;"
                                                              "EXTRA_PARENT_URI" "~String;")))))
                    (let ((target-2 (dex-check-cast "~Uri;" (dex-invoke-virtual extras "~Bundle;"
                                                              "getParcelable" "(~String;)~Parcelable;"
                                                              (dex-sget-object "~DocumentsContract;"
                                                                "EXTRA_TARGET_URI" "~String;")))))
                      (let ((moved (java-self "moveDocument" this id (java-static "documentOf" parent-2)
                                     (java-static "documentOf" target-2))))
                        (when (dex-if-nez moved)
                          (dex-invoke-virtual out "~Bundle;" "putParcelable" "(~String;~Parcelable;)V"
                            (dex-sget-object "~DocumentsContract;" "EXTRA_URI" "~String;")
                            (dex-invoke-static "~DocumentsContract;" "buildDocumentUriMaybeUsingTree"
                              "(~Uri;~String;)~Uri;" target-2 moved))))))
                  (return-from break-1)
                  case-9
                  (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                               (java-string "Method not supported " ("~String;" method))))
                  (return-from break-1))))
            (java-return out))))
      (:catch ("~FileNotFoundException;") e
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(~String;~Throwable;)V"
                     (java-string "Failed call " ("~String;" method)) e)))))
  (:method "insert" "(~Uri;~ContentValues;)~Uri;" (uri values) (:public :final)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Insert not supported"))))
  (:method "delete" "(~Uri;~String;[~String;)I" (uri selection selection-args) (:public :final)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Delete not supported"))))
  (:method "update" "(~Uri;~ContentValues;~String;[~String;)I" (uri values selection selection-args)
      (:public :final)
    (dex-throw (java-new "~UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "Update not supported"))))
  (:method "openFile" "(~Uri;~String;)~ParcelFileDescriptor;" (uri mode) (:public :final)
    (java-return (dex-invoke-virtual this :self "openFile"
                   "(~Uri;~String;~CancellationSignal;)~ParcelFileDescriptor;" uri mode 0)))
  (:method "openFile" "(~Uri;~String;~CancellationSignal;)~ParcelFileDescriptor;" (uri mode signal)
      (:public :final)
    (let ((document (java-static "documentOf" uri)))
      (when (dex-if-eqz document)
        (dex-throw (java-new "~FileNotFoundException;" "(~String;)V"
                     (java-string "No document in " ("~Object;" uri)))))
      (java-return (java-self "openDocument" this document mode signal)))))
(java-class "~MediaStore;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "AUTHORITY" "~String;" (:public :static :final) (dex-const-string "media"))
  (:field "AUTHORITY_URI" "~Uri;" (:public :static :final))
  (:field "VOLUME_INTERNAL" "~String;" (:public :static :final) (dex-const-string "internal"))
  (:field "VOLUME_EXTERNAL" "~String;" (:public :static :final) (dex-const-string "external"))
  (:field "VOLUME_EXTERNAL_PRIMARY" "~String;" (:public :static :final) (dex-const-string "external_primary"))
  (:field "ACTION_IMAGE_CAPTURE" "~String;" (:public :static :final)
    (dex-const-string "android.media.action.IMAGE_CAPTURE"))
  (:field "ACTION_VIDEO_CAPTURE" "~String;" (:public :static :final)
    (dex-const-string "android.media.action.VIDEO_CAPTURE"))
  (:field "ACTION_PICK_IMAGES" "~String;" (:public :static :final)
    (dex-const-string "android.provider.action.PICK_IMAGES"))
  (:field "EXTRA_OUTPUT" "~String;" (:public :static :final) (dex-const-string "output"))
  (:field "EXTRA_PICK_IMAGES_MAX" "~String;" (:public :static :final)
    (dex-const-string "android.provider.extra.PICK_IMAGES_MAX"))
  (:super-init "()V" () (:private :constructor))
  (:method "getExternalVolumeNames" "(~Context;)~Set;" (context) (:public :static)
    (java-return (dex-invoke-static "~Set;" "of" "(~Object;)~Set;" (java-sget "VOLUME_EXTERNAL_PRIMARY"))))
  (:method "getPickImagesMaxLimit" "()I" () (:public :static) (java-return 100))
  (:method "setIncludePending" "(~Uri;)~Uri;" (uri) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual (dex-invoke-virtual uri "~Uri;" "buildUpon" "()~Uri$Builder;")
                     "~Uri$Builder;" "appendQueryParameter" "(~String;~String;)~Uri$Builder;"
                     (dex-const-string "includePending") (dex-const-string "1")) "~Uri$Builder;" "build"
                   "()~Uri;")))
  (:method "uri" "(~String;~String;)~Uri;" (volume path) (:private :static)
    (java-return (dex-invoke-static "~Uri;" "parse" "(~String;)~Uri;"
                   (java-string "content://media/" ("~String;" volume) "/" ("~String;" path)))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "AUTHORITY_URI"
      (dex-invoke-static "~Uri;" "parse" "(~String;)~Uri;" (dex-const-string "content://media")))))
(java-class "~MediaStore$MediaColumns;"
  (:super "~Object;" :interfaces ("~BaseColumns;") :access (:public :static :abstract :interface) :source t
    :outer "~MediaStore;")
  (:field "DATA" "~String;" (:public :static :final) (dex-const-string "_data"))
  (:field "SIZE" "~String;" (:public :static :final) (dex-const-string "_size"))
  (:field "DISPLAY_NAME" "~String;" (:public :static :final) (dex-const-string "_display_name"))
  (:field "TITLE" "~String;" (:public :static :final) (dex-const-string "title"))
  (:field "DATE_ADDED" "~String;" (:public :static :final) (dex-const-string "date_added"))
  (:field "DATE_MODIFIED" "~String;" (:public :static :final) (dex-const-string "date_modified"))
  (:field "MIME_TYPE" "~String;" (:public :static :final) (dex-const-string "mime_type"))
  (:field "WIDTH" "~String;" (:public :static :final) (dex-const-string "width"))
  (:field "HEIGHT" "~String;" (:public :static :final) (dex-const-string "height"))
  (:field "RELATIVE_PATH" "~String;" (:public :static :final) (dex-const-string "relative_path"))
  (:field "IS_PENDING" "~String;" (:public :static :final) (dex-const-string "is_pending"))
  (:field "DURATION" "~String;" (:public :static :final) (dex-const-string "duration")))
(java-class "Landroid/provider/MediaStore$Files;"
  (:super "~Object;" :access (:public :static :final) :source t :outer "~MediaStore;")
  (:super-init "()V" ())
  (:method "getContentUri" "(~String;)~Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "~MediaStore;" "uri" "(~String;~String;)~Uri;" volume-name
                   (dex-const-string "file")))))
(java-class "~MediaStore$Audio;"
  (:super "~Object;" :access (:public :static :final) :source t :outer "~MediaStore;")
  (:super-init "()V" ()))
(java-class "Landroid/provider/MediaStore$Audio$Media;"
  (:super "~Object;" :interfaces ("~MediaStore$MediaColumns;") :access (:public :static :final) :source t
    :outer "~MediaStore$Audio;")
  (:fields "~Uri;" (:public :static :final) "INTERNAL_CONTENT_URI" "EXTERNAL_CONTENT_URI")
  (:super-init "()V" ())
  (:method "getContentUri" "(~String;)~Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "~MediaStore;" "uri" "(~String;~String;)~Uri;" volume-name
                   (dex-const-string "audio/media"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "INTERNAL_CONTENT_URI"
      (java-static "getContentUri" (dex-sget-object "~MediaStore;" "VOLUME_INTERNAL" "~String;")))
    (java-sput "EXTERNAL_CONTENT_URI"
      (java-static "getContentUri" (dex-sget-object "~MediaStore;" "VOLUME_EXTERNAL" "~String;")))))
(java-class "~MediaStore$Images;"
  (:super "~Object;" :access (:public :static :final) :source t :outer "~MediaStore;")
  (:super-init "()V" ()))
(java-class "Landroid/provider/MediaStore$Images$Media;"
  (:super "~Object;" :interfaces ("~MediaStore$MediaColumns;") :access (:public :static :final) :source t
    :outer "~MediaStore$Images;")
  (:fields "~Uri;" (:public :static :final) "INTERNAL_CONTENT_URI" "EXTERNAL_CONTENT_URI")
  (:field "CONTENT_TYPE" "~String;" (:public :static :final) (dex-const-string "vnd.android.cursor.dir/image"))
  (:super-init "()V" ())
  (:method "getContentUri" "(~String;)~Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "~MediaStore;" "uri" "(~String;~String;)~Uri;" volume-name
                   (dex-const-string "images/media"))))
  (:method "getBitmap" "(~ContentResolver;~Uri;)~Bitmap;" (cr url) (:public :static)
    (dex-try-with ((in (dex-invoke-virtual cr "~ContentResolver;" "openInputStream" "(~Uri;)~InputStream;" url)))
      (java-return (dex-invoke-static "~BitmapFactory;" "decodeStream" "(~InputStream;)~Bitmap;" in))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "INTERNAL_CONTENT_URI"
      (java-static "getContentUri" (dex-sget-object "~MediaStore;" "VOLUME_INTERNAL" "~String;")))
    (java-sput "EXTERNAL_CONTENT_URI"
      (java-static "getContentUri" (dex-sget-object "~MediaStore;" "VOLUME_EXTERNAL" "~String;")))))
(java-class "Landroid/provider/MediaStore$Images$Thumbnails;"
  (:super "~Object;" :interfaces ("~BaseColumns;") :access (:public :static) :source t
    :outer "~MediaStore$Images;")
  (:consts ("MINI_KIND" 1) ("FULL_SCREEN_KIND" 2) ("MICRO_KIND" 3))
  (:fields "~Uri;" (:public :static :final) "INTERNAL_CONTENT_URI" "EXTERNAL_CONTENT_URI")
  (:super-init "()V" ())
  (:method "getContentUri" "(~String;)~Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "~MediaStore;" "uri" "(~String;~String;)~Uri;" volume-name
                   (dex-const-string "images/thumbnails"))))
  (:method "getThumbnail" "(~ContentResolver;JI~BitmapFactory$Options;)~Bitmap;" (cr orig-id kind options)
      (:public :static)
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "INTERNAL_CONTENT_URI"
      (java-static "getContentUri" (dex-sget-object "~MediaStore;" "VOLUME_INTERNAL" "~String;")))
    (java-sput "EXTERNAL_CONTENT_URI"
      (java-static "getContentUri" (dex-sget-object "~MediaStore;" "VOLUME_EXTERNAL" "~String;")))))
(java-class "~MediaStore$Video;"
  (:super "~Object;" :access (:public :static :final) :source t :outer "~MediaStore;")
  (:super-init "()V" ()))
(java-class "Landroid/provider/MediaStore$Video$Media;"
  (:super "~Object;" :interfaces ("~MediaStore$MediaColumns;") :access (:public :static :final) :source t
    :outer "~MediaStore$Video;")
  (:fields "~Uri;" (:public :static :final) "INTERNAL_CONTENT_URI" "EXTERNAL_CONTENT_URI")
  (:super-init "()V" ())
  (:method "getContentUri" "(~String;)~Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "~MediaStore;" "uri" "(~String;~String;)~Uri;" volume-name
                   (dex-const-string "video/media"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "INTERNAL_CONTENT_URI"
      (java-static "getContentUri" (dex-sget-object "~MediaStore;" "VOLUME_INTERNAL" "~String;")))
    (java-sput "EXTERNAL_CONTENT_URI"
      (java-static "getContentUri" (dex-sget-object "~MediaStore;" "VOLUME_EXTERNAL" "~String;")))))
(java-class "Landroid/provider/MediaStore$Video$Thumbnails;"
  (:super "~Object;" :interfaces ("~BaseColumns;") :access (:public :static) :source t
    :outer "~MediaStore$Video;")
  (:consts ("MINI_KIND" 1) ("FULL_SCREEN_KIND" 2) ("MICRO_KIND" 3))
  (:fields "~Uri;" (:public :static :final) "INTERNAL_CONTENT_URI" "EXTERNAL_CONTENT_URI")
  (:super-init "()V" ())
  (:method "getContentUri" "(~String;)~Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "~MediaStore;" "uri" "(~String;~String;)~Uri;" volume-name
                   (dex-const-string "video/thumbnails"))))
  (:method "getThumbnail" "(~ContentResolver;JI~BitmapFactory$Options;)~Bitmap;" (cr orig-id kind options)
      (:public :static)
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "INTERNAL_CONTENT_URI"
      (java-static "getContentUri" (dex-sget-object "~MediaStore;" "VOLUME_INTERNAL" "~String;")))
    (java-sput "EXTERNAL_CONTENT_URI"
      (java-static "getContentUri" (dex-sget-object "~MediaStore;" "VOLUME_EXTERNAL" "~String;")))))
(java-class "~Settings;"
  (:super "~Object;" :access (:public :final) :source t)
  (:field "ACTION_SETTINGS" "~String;" (:public :static :final) (dex-const-string "android.settings.SETTINGS"))
  (:field "ACTION_APPLICATION_DETAILS_SETTINGS" "~String;" (:public :static :final)
    (dex-const-string "android.settings.APPLICATION_DETAILS_SETTINGS"))
  (:field "ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION" "~String;" (:public :static :final)
    (dex-const-string "android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION"))
  (:fields "~Settings$Table;" (:static :final) "GLOBAL" "SECURE" "SYSTEM")
  (:super-init "()V" ())
  (:method "string" "(~Settings$Table;~String;)~String;" (t% name) (:static)
    (java-return (dex-invoke-virtual t% "~Settings$Table;" "get" "(~String;)~String;" name)))
  (:method "integer" "(~Settings$Table;~String;I)I" (t% name def) (:static)
    (dex-try
      (let ((v (dex-invoke-virtual t% "~Settings$Table;" "get" "(~String;)~String;" name)))
        (java-return (if (dex-if-nez v)
                       (dex-double-to-int (dex-invoke-static "~Double;" "parseDouble" "(~String;)D" v))
                       def)))
      (:catch ("~NumberFormatException;") e (java-return def))))
  (:method "longValue" "(~Settings$Table;~String;J)J" (t% name def) (:static)
    (dex-try
      (let ((v (dex-invoke-virtual t% "~Settings$Table;" "get" "(~String;)~String;" name)))
        (java-return (if (dex-if-nez v)
                       (dex-double-to-long (dex-invoke-static "~Double;" "parseDouble" "(~String;)D" v))
                       def)))
      (:catch ("~NumberFormatException;") e (java-return def))))
  (:method "floatValue" "(~Settings$Table;~String;F)F" (t% name def) (:static)
    (dex-try
      (let ((v (dex-invoke-virtual t% "~Settings$Table;" "get" "(~String;)~String;" name)))
        (java-return (if (dex-if-nez v) (dex-invoke-static "~Float;" "parseFloat" "(~String;)F" v) def)))
      (:catch ("~NumberFormatException;") e (java-return def))))
  (:method "need" "(~Settings$Table;~String;)~String;" (t% name) (:static)
    (let ((v (dex-invoke-virtual t% "~Settings$Table;" "get" "(~String;)~String;" name)))
      (when (dex-if-eqz v)
        (dex-throw (java-new "Landroid/provider/Settings$SettingNotFoundException;" "(~String;)V" name)))
      (java-return v)))
  (:method "canDrawOverlays" "(~Context;)Z" (context) (:public :static) (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "GLOBAL" (java-new "~Settings$Table;" "(~String;)V" (dex-const-string "global")))
    (java-sput "SECURE" (java-new "~Settings$Table;" "(~String;)V" (dex-const-string "secure")))
    (java-sput "SYSTEM" (java-new "~Settings$Table;" "(~String;)V" (dex-const-string "system")))
    (dex-invoke-virtual (java-sget "GLOBAL") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "animator_duration_scale") (dex-const-string "1.0"))
    (dex-invoke-virtual (java-sget "GLOBAL") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "transition_animation_scale") (dex-const-string "1.0"))
    (dex-invoke-virtual (java-sget "GLOBAL") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "window_animation_scale") (dex-const-string "1.0"))
    (dex-invoke-virtual (java-sget "GLOBAL") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "auto_time") (dex-const-string "1"))
    (dex-invoke-virtual (java-sget "GLOBAL") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "airplane_mode_on") (dex-const-string "0"))
    (dex-invoke-virtual (java-sget "GLOBAL") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "development_settings_enabled") (dex-const-string "0"))
    (dex-invoke-virtual (java-sget "GLOBAL") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "adb_enabled") (dex-const-string "0"))
    (dex-invoke-virtual (java-sget "GLOBAL") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "device_provisioned") (dex-const-string "1"))
    (dex-invoke-virtual (java-sget "SECURE") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "android_id") (dex-const-string "5ca71e7a5ca71e7a"))
    (dex-invoke-virtual (java-sget "SECURE") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "accessibility_enabled") (dex-const-string "0"))
    (dex-invoke-virtual (java-sget "SECURE") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "enabled_accessibility_services") (dex-const-string ""))
    (dex-invoke-virtual (java-sget "SECURE") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "default_input_method") (dex-const-string ""))
    (dex-invoke-virtual (java-sget "SYSTEM") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "font_scale") (dex-const-string "1.0"))
    (dex-invoke-virtual (java-sget "SYSTEM") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "haptic_feedback_enabled") (dex-const-string "1"))
    (dex-invoke-virtual (java-sget "SYSTEM") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "time_12_24") (dex-const-string "24"))
    (dex-invoke-virtual (java-sget "SYSTEM") "~Settings$Table;" "put" "(~String;~String;)V"
      (dex-const-string "screen_brightness") (dex-const-string "128"))))
(java-class "Landroid/provider/Settings$SettingNotFoundException;"
  (:super "Landroid/util/AndroidException;" :access (:public :static) :source t :outer "~Settings;")
  (:super-init "(~String;)V" (msg)))
(java-class "~Settings$Table;"
  (:super "~Object;" :access (:static) :source t :outer "~Settings;")
  (:field "authority" "~String;" (:final))
  (:field "values" "~HashMap;" (:final))
  (:method "<init>" "(~String;)V" (authority) (:constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "values" (java-new "~HashMap;" "()V"))
    (java-set-field "authority" authority))
  (:method "get" "(~String;)~String;" (name) (:synchronized)
    (java-return (dex-check-cast "~String;"
                   (dex-invoke-virtual (java-field "values") "~HashMap;" "get" "(~Object;)~Object;" name))))
  (:method "put" "(~String;~String;)V" (name value) (:synchronized)
    (dex-check-cast "~String;"
      (dex-invoke-virtual (java-field "values") "~HashMap;" "put" "(~Object;~Object;)~Object;" name value)))
  (:method "uri" "(~String;)~Uri;" (name) ()
    (java-return (dex-invoke-static "~Uri;" "parse" "(~String;)~Uri;"
                   (java-string "content://settings/" ("~String;" (java-field "authority")) "/"
                     ("~String;" name))))))
(java-class "Landroid/provider/Settings$Global;"
  (:super "~Object;" :access (:public :static :final) :source t :outer "~Settings;")
  (:field "ANIMATOR_DURATION_SCALE" "~String;" (:public :static :final)
    (dex-const-string "animator_duration_scale"))
  (:field "TRANSITION_ANIMATION_SCALE" "~String;" (:public :static :final)
    (dex-const-string "transition_animation_scale"))
  (:field "WINDOW_ANIMATION_SCALE" "~String;" (:public :static :final)
    (dex-const-string "window_animation_scale"))
  (:field "AUTO_TIME" "~String;" (:public :static :final) (dex-const-string "auto_time"))
  (:field "AIRPLANE_MODE_ON" "~String;" (:public :static :final) (dex-const-string "airplane_mode_on"))
  (:field "DEVELOPMENT_SETTINGS_ENABLED" "~String;" (:public :static :final)
    (dex-const-string "development_settings_enabled"))
  (:field "ADB_ENABLED" "~String;" (:public :static :final) (dex-const-string "adb_enabled"))
  (:field "DEVICE_PROVISIONED" "~String;" (:public :static :final) (dex-const-string "device_provisioned"))
  (:field "DEVICE_NAME" "~String;" (:public :static :final) (dex-const-string "device_name"))
  (:field "CONTENT_URI" "~Uri;" (:public :static :final))
  (:super-init "()V" ())
  (:method "getUriFor" "(~String;)~Uri;" (name) (:public :static)
    (java-return (dex-invoke-virtual (dex-sget-object "~Settings;" "GLOBAL" "~Settings$Table;")
                   "~Settings$Table;" "uri" "(~String;)~Uri;" name)))
  (:method "getString" "(~ContentResolver;~String;)~String;" (resolver name) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "string" "(~Settings$Table;~String;)~String;"
                   (dex-sget-object "~Settings;" "GLOBAL" "~Settings$Table;") name)))
  (:method "putString" "(~ContentResolver;~String;~String;)Z" (resolver name value) (:public :static)
    (dex-invoke-virtual (dex-sget-object "~Settings;" "GLOBAL" "~Settings$Table;") "~Settings$Table;" "put"
      "(~String;~String;)V" name value)
    (java-return 1))
  (:method "getInt" "(~ContentResolver;~String;I)I" (cr name def) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "integer" "(~Settings$Table;~String;I)I"
                   (dex-sget-object "~Settings;" "GLOBAL" "~Settings$Table;") name def)))
  (:method "getInt" "(~ContentResolver;~String;)I" (cr name) (:public :static)
    (java-return (dex-double-to-int (dex-invoke-static "~Double;" "parseDouble" "(~String;)D"
                                      (dex-invoke-static "~Settings;" "need"
                                        "(~Settings$Table;~String;)~String;"
                                        (dex-sget-object "~Settings;" "GLOBAL" "~Settings$Table;") name)))))
  (:method "getLong" "(~ContentResolver;~String;J)J" (cr name def) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "longValue" "(~Settings$Table;~String;J)J"
                   (dex-sget-object "~Settings;" "GLOBAL" "~Settings$Table;") name def)))
  (:method "getFloat" "(~ContentResolver;~String;F)F" (cr name def) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "floatValue" "(~Settings$Table;~String;F)F"
                   (dex-sget-object "~Settings;" "GLOBAL" "~Settings$Table;") name def)))
  (:method "getFloat" "(~ContentResolver;~String;)F" (cr name) (:public :static)
    (java-return (dex-invoke-static "~Float;" "parseFloat" "(~String;)F"
                   (dex-invoke-static "~Settings;" "need" "(~Settings$Table;~String;)~String;"
                     (dex-sget-object "~Settings;" "GLOBAL" "~Settings$Table;") name))))
  (:method "putInt" "(~ContentResolver;~String;I)Z" (cr name value) (:public :static)
    (dex-invoke-virtual (dex-sget-object "~Settings;" "GLOBAL" "~Settings$Table;") "~Settings$Table;" "put"
      "(~String;~String;)V" name (dex-invoke-static "Ljava/lang/Integer;" "toString" "(I)~String;" value))
    (java-return 1))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "CONTENT_URI" (dex-invoke-static "~Uri;" "parse" "(~String;)~Uri;"
                               (dex-const-string "content://settings/global")))))
(java-class "Landroid/provider/Settings$Secure;"
  (:super "~Object;" :access (:public :static :final) :source t :outer "~Settings;")
  (:field "ANDROID_ID" "~String;" (:public :static :final) (dex-const-string "android_id"))
  (:field "ACCESSIBILITY_ENABLED" "~String;" (:public :static :final)
    (dex-const-string "accessibility_enabled"))
  (:field "ENABLED_ACCESSIBILITY_SERVICES" "~String;" (:public :static :final)
    (dex-const-string "enabled_accessibility_services"))
  (:field "DEFAULT_INPUT_METHOD" "~String;" (:public :static :final) (dex-const-string "default_input_method"))
  (:field "LOCATION_MODE" "~String;" (:public :static :final) (dex-const-string "location_mode"))
  (:field "CONTENT_URI" "~Uri;" (:public :static :final))
  (:super-init "()V" ())
  (:method "getUriFor" "(~String;)~Uri;" (name) (:public :static)
    (java-return (dex-invoke-virtual (dex-sget-object "~Settings;" "SECURE" "~Settings$Table;")
                   "~Settings$Table;" "uri" "(~String;)~Uri;" name)))
  (:method "getString" "(~ContentResolver;~String;)~String;" (resolver name) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "string" "(~Settings$Table;~String;)~String;"
                   (dex-sget-object "~Settings;" "SECURE" "~Settings$Table;") name)))
  (:method "putString" "(~ContentResolver;~String;~String;)Z" (resolver name value) (:public :static)
    (dex-invoke-virtual (dex-sget-object "~Settings;" "SECURE" "~Settings$Table;") "~Settings$Table;" "put"
      "(~String;~String;)V" name value)
    (java-return 1))
  (:method "getInt" "(~ContentResolver;~String;I)I" (cr name def) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "integer" "(~Settings$Table;~String;I)I"
                   (dex-sget-object "~Settings;" "SECURE" "~Settings$Table;") name def)))
  (:method "getInt" "(~ContentResolver;~String;)I" (cr name) (:public :static)
    (java-return (dex-double-to-int (dex-invoke-static "~Double;" "parseDouble" "(~String;)D"
                                      (dex-invoke-static "~Settings;" "need"
                                        "(~Settings$Table;~String;)~String;"
                                        (dex-sget-object "~Settings;" "SECURE" "~Settings$Table;") name)))))
  (:method "getLong" "(~ContentResolver;~String;J)J" (cr name def) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "longValue" "(~Settings$Table;~String;J)J"
                   (dex-sget-object "~Settings;" "SECURE" "~Settings$Table;") name def)))
  (:method "getFloat" "(~ContentResolver;~String;F)F" (cr name def) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "floatValue" "(~Settings$Table;~String;F)F"
                   (dex-sget-object "~Settings;" "SECURE" "~Settings$Table;") name def)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "CONTENT_URI" (dex-invoke-static "~Uri;" "parse" "(~String;)~Uri;"
                               (dex-const-string "content://settings/secure")))))
(java-class "Landroid/provider/Settings$System;"
  (:super "~Object;" :access (:public :static :final) :source t :outer "~Settings;")
  (:field "FONT_SCALE" "~String;" (:public :static :final) (dex-const-string "font_scale"))
  (:field "HAPTIC_FEEDBACK_ENABLED" "~String;" (:public :static :final)
    (dex-const-string "haptic_feedback_enabled"))
  (:field "TIME_12_24" "~String;" (:public :static :final) (dex-const-string "time_12_24"))
  (:field "SCREEN_BRIGHTNESS" "~String;" (:public :static :final) (dex-const-string "screen_brightness"))
  (:field "ACCELEROMETER_ROTATION" "~String;" (:public :static :final)
    (dex-const-string "accelerometer_rotation"))
  (:field "CONTENT_URI" "~Uri;" (:public :static :final))
  (:field "RINGTONE" "~String;" (:public :static :final) (dex-const-string "ringtone"))
  (:field "NOTIFICATION_SOUND" "~String;" (:public :static :final) (dex-const-string "notification_sound"))
  (:field "ALARM_ALERT" "~String;" (:public :static :final) (dex-const-string "alarm_alert"))
  (:fields "~Uri;" (:public :static :final) "DEFAULT_RINGTONE_URI" "DEFAULT_NOTIFICATION_URI"
    "DEFAULT_ALARM_ALERT_URI")
  (:super-init "()V" ())
  (:method "getUriFor" "(~String;)~Uri;" (name) (:public :static)
    (java-return (dex-invoke-virtual (dex-sget-object "~Settings;" "SYSTEM" "~Settings$Table;")
                   "~Settings$Table;" "uri" "(~String;)~Uri;" name)))
  (:method "getString" "(~ContentResolver;~String;)~String;" (resolver name) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "string" "(~Settings$Table;~String;)~String;"
                   (dex-sget-object "~Settings;" "SYSTEM" "~Settings$Table;") name)))
  (:method "putString" "(~ContentResolver;~String;~String;)Z" (resolver name value) (:public :static)
    (dex-invoke-virtual (dex-sget-object "~Settings;" "SYSTEM" "~Settings$Table;") "~Settings$Table;" "put"
      "(~String;~String;)V" name value)
    (java-return 1))
  (:method "getInt" "(~ContentResolver;~String;I)I" (cr name def) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "integer" "(~Settings$Table;~String;I)I"
                   (dex-sget-object "~Settings;" "SYSTEM" "~Settings$Table;") name def)))
  (:method "getInt" "(~ContentResolver;~String;)I" (cr name) (:public :static)
    (java-return (dex-double-to-int (dex-invoke-static "~Double;" "parseDouble" "(~String;)D"
                                      (dex-invoke-static "~Settings;" "need"
                                        "(~Settings$Table;~String;)~String;"
                                        (dex-sget-object "~Settings;" "SYSTEM" "~Settings$Table;") name)))))
  (:method "getLong" "(~ContentResolver;~String;J)J" (cr name def) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "longValue" "(~Settings$Table;~String;J)J"
                   (dex-sget-object "~Settings;" "SYSTEM" "~Settings$Table;") name def)))
  (:method "getFloat" "(~ContentResolver;~String;F)F" (cr name def) (:public :static)
    (java-return (dex-invoke-static "~Settings;" "floatValue" "(~Settings$Table;~String;F)F"
                   (dex-sget-object "~Settings;" "SYSTEM" "~Settings$Table;") name def)))
  (:method "canWrite" "(~Context;)Z" (context) (:public :static) (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "CONTENT_URI" (dex-invoke-static "~Uri;" "parse" "(~String;)~Uri;"
                               (dex-const-string "content://settings/system")))
    (java-sput "DEFAULT_RINGTONE_URI"
      (dex-invoke-static "~Uri;" "parse" "(~String;)~Uri;"
        (dex-const-string "content://settings/system/ringtone")))
    (java-sput "DEFAULT_NOTIFICATION_URI"
      (dex-invoke-static "~Uri;" "parse" "(~String;)~Uri;"
        (dex-const-string "content://settings/system/notification_sound")))
    (java-sput "DEFAULT_ALARM_ALERT_URI"
      (dex-invoke-static "~Uri;" "parse" "(~String;)~Uri;"
        (dex-const-string "content://settings/system/alarm_alert")))))
