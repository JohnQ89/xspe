;;;; android-provider.lisp - Java classes of android-provider, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/provider/BaseColumns;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/provider/BaseColumns.java")
  (:field "_ID" "Ljava/lang/String;" (:public :static :final) (dex-const-string "_id"))
  (:field "_COUNT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "_count")))
(java-class "Landroid/provider/ContactsContract;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/provider/ContactsContract.java")
  (:field "AUTHORITY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "com.android.contacts"))
  (:field "AUTHORITY_URI" "Landroid/net/Uri;" (:public :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "AUTHORITY_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-const-string "content://com.android.contacts")))))
(java-class "Landroid/provider/ContactsContract$Contacts;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/provider/BaseColumns;") :access (:public :static)
    :source "android/provider/ContactsContract.java" :outer "Landroid/provider/ContactsContract;")
  (:field "CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "CONTENT_LOOKUP_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "CONTENT_FILTER_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "CONTENT_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "vnd.android.cursor.dir/contact"))
  (:field "CONTENT_ITEM_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "vnd.android.cursor.item/contact"))
  (:field "DISPLAY_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "display_name"))
  (:field "LOOKUP_KEY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "lookup"))
  (:field "PHOTO_ID" "Ljava/lang/String;" (:public :static :final) (dex-const-string "photo_id"))
  (:field "PHOTO_URI" "Ljava/lang/String;" (:public :static :final) (dex-const-string "photo_uri"))
  (:field "PHOTO_THUMBNAIL_URI" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "photo_thumb_uri"))
  (:field "HAS_PHONE_NUMBER" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "has_phone_number"))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "lookupContact" "(Landroid/content/ContentResolver;Landroid/net/Uri;)Landroid/net/Uri;"
      (resolver lookup-uri) (:public :static)
    (java-return 0))
  (:method "openContactPhotoInputStream"
      "(Landroid/content/ContentResolver;Landroid/net/Uri;Z)Ljava/io/InputStream;"
      (cr contact-uri prefer-highres) (:public :static)
    (java-return 0))
  (:method "openContactPhotoInputStream"
      "(Landroid/content/ContentResolver;Landroid/net/Uri;)Ljava/io/InputStream;" (cr contact-uri)
      (:public :static)
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "withAppendedPath"
        "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/ContactsContract;" "AUTHORITY_URI" "Landroid/net/Uri;")
        (dex-const-string "contacts")))
    (dex-sput-object :self "CONTENT_LOOKUP_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "withAppendedPath"
        "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object :self "CONTENT_URI" "Landroid/net/Uri;") (dex-const-string "lookup")))
    (dex-sput-object :self "CONTENT_FILTER_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "withAppendedPath"
        "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object :self "CONTENT_URI" "Landroid/net/Uri;") (dex-const-string "filter")))))
(java-class "Landroid/provider/DocumentsContract;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/provider/DocumentsContract.java")
  (:field "EXTRA_INITIAL_URI" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.provider.extra.INITIAL_URI"))
  (:field "METHOD_CREATE_DOCUMENT" "Ljava/lang/String;" (:static :final)
    (dex-const-string "android:createDocument"))
  (:field "METHOD_RENAME_DOCUMENT" "Ljava/lang/String;" (:static :final)
    (dex-const-string "android:renameDocument"))
  (:field "METHOD_DELETE_DOCUMENT" "Ljava/lang/String;" (:static :final)
    (dex-const-string "android:deleteDocument"))
  (:field "METHOD_COPY_DOCUMENT" "Ljava/lang/String;" (:static :final)
    (dex-const-string "android:copyDocument"))
  (:field "METHOD_MOVE_DOCUMENT" "Ljava/lang/String;" (:static :final)
    (dex-const-string "android:moveDocument"))
  (:field "METHOD_REMOVE_DOCUMENT" "Ljava/lang/String;" (:static :final)
    (dex-const-string "android:removeDocument"))
  (:field "METHOD_IS_CHILD_DOCUMENT" "Ljava/lang/String;" (:static :final)
    (dex-const-string "android:isChildDocument"))
  (:field "EXTRA_URI" "Ljava/lang/String;" (:static :final) (dex-const-string "uri"))
  (:field "EXTRA_PARENT_URI" "Ljava/lang/String;" (:static :final) (dex-const-string "parentUri"))
  (:field "EXTRA_TARGET_URI" "Ljava/lang/String;" (:static :final)
    (dex-const-string "android.content.extra.TARGET_URI"))
  (:field "EXTRA_RESULT" "Ljava/lang/String;" (:static :final) (dex-const-string "result"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isDocumentUri" "(Landroid/content/Context;Landroid/net/Uri;)Z" (context uri) (:public :static)
    (java-return (b2i (and
                        (and
                          (dex-if-nez uri)
                          (dex-if-ge
                            (dex-invoke-interface
                              (dex-invoke-virtual uri "Landroid/net/Uri;" "getPathSegments"
                                "()Ljava/util/List;") "Ljava/util/List;" "size" "()I") 2))
                        (dex-if-nez (dex-invoke-virtual (dex-const-string "document") "Ljava/lang/String;"
                                      "equals" "(Ljava/lang/Object;)Z"
                                      (dex-check-cast "Ljava/lang/String;"
                                        (dex-invoke-interface
                                          (dex-invoke-virtual uri "Landroid/net/Uri;" "getPathSegments"
                                            "()Ljava/util/List;") "Ljava/util/List;" "get"
                                          "(I)Ljava/lang/Object;" 0))))))))
  (:method "isTreeUri" "(Landroid/net/Uri;)Z" (uri) (:public :static)
    (java-return (b2i (and
                        (and
                          (dex-if-nez uri)
                          (dex-if-ge
                            (dex-invoke-interface
                              (dex-invoke-virtual uri "Landroid/net/Uri;" "getPathSegments"
                                "()Ljava/util/List;") "Ljava/util/List;" "size" "()I") 2))
                        (dex-if-nez (dex-invoke-virtual (dex-const-string "tree") "Ljava/lang/String;"
                                      "equals" "(Ljava/lang/Object;)Z"
                                      (dex-check-cast "Ljava/lang/String;"
                                        (dex-invoke-interface
                                          (dex-invoke-virtual uri "Landroid/net/Uri;" "getPathSegments"
                                            "()Ljava/util/List;") "Ljava/util/List;" "get"
                                          "(I)Ljava/lang/Object;" 0))))))))
  (:method "getDocumentId" "(Landroid/net/Uri;)Ljava/lang/String;" (document-uri) (:public :static)
    (let ((p (dex-invoke-virtual document-uri "Landroid/net/Uri;" "getPathSegments" "()Ljava/util/List;")))
      (when (and
              (dex-if-ge (dex-invoke-interface p "Ljava/util/List;" "size" "()I") 2)
              (dex-if-nez (dex-invoke-virtual (dex-const-string "document") "Ljava/lang/String;" "equals"
                            "(Ljava/lang/Object;)Z"
                            (dex-check-cast "Ljava/lang/String;"
                              (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0)))))
        (java-return (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 1))))
      (when (and
              (and
                (dex-if-ge (dex-invoke-interface p "Ljava/util/List;" "size" "()I") 4)
                (dex-if-nez (dex-invoke-virtual (dex-const-string "tree") "Ljava/lang/String;" "equals"
                              "(Ljava/lang/Object;)Z"
                              (dex-check-cast "Ljava/lang/String;"
                                (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0)))))
              (dex-if-nez (dex-invoke-virtual (dex-const-string "document") "Ljava/lang/String;" "equals"
                            "(Ljava/lang/Object;)Z"
                            (dex-check-cast "Ljava/lang/String;"
                              (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 2)))))
        (java-return (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 3))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Invalid URI: " ("Ljava/lang/Object;" document-uri))))))
  (:method "getTreeDocumentId" "(Landroid/net/Uri;)Ljava/lang/String;" (document-uri) (:public :static)
    (let ((p (dex-invoke-virtual document-uri "Landroid/net/Uri;" "getPathSegments" "()Ljava/util/List;")))
      (java-return (if (dex-if-ge (dex-invoke-interface p "Ljava/util/List;" "size" "()I") 2)
                     (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 1))
                     0))))
  (:method "buildRootUri" "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;" (authority root-id)
      (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual (java-new "Landroid/net/Uri$Builder;" "()V")
                           "Landroid/net/Uri$Builder;" "scheme"
                           "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "content"))
                         "Landroid/net/Uri$Builder;" "authority"
                         "(Ljava/lang/String;)Landroid/net/Uri$Builder;" authority)
                       "Landroid/net/Uri$Builder;" "appendPath"
                       "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "root"))
                     "Landroid/net/Uri$Builder;" "appendPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                     root-id) "Landroid/net/Uri$Builder;" "build" "()Landroid/net/Uri;")))
  (:method "buildDocumentUri" "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;"
      (authority document-id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual (java-new "Landroid/net/Uri$Builder;" "()V")
                           "Landroid/net/Uri$Builder;" "scheme"
                           "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "content"))
                         "Landroid/net/Uri$Builder;" "authority"
                         "(Ljava/lang/String;)Landroid/net/Uri$Builder;" authority)
                       "Landroid/net/Uri$Builder;" "appendPath"
                       "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "document"))
                     "Landroid/net/Uri$Builder;" "appendPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                     document-id) "Landroid/net/Uri$Builder;" "build" "()Landroid/net/Uri;")))
  (:method "buildDocumentUriUsingTree" "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;"
      (tree-uri document-id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual
                           (dex-invoke-virtual
                             (dex-invoke-virtual (java-new "Landroid/net/Uri$Builder;" "()V")
                               "Landroid/net/Uri$Builder;" "scheme"
                               "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "content"))
                             "Landroid/net/Uri$Builder;" "authority"
                             "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                             (dex-invoke-virtual tree-uri "Landroid/net/Uri;" "getAuthority"
                               "()Ljava/lang/String;")) "Landroid/net/Uri$Builder;" "appendPath"
                           "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "tree"))
                         "Landroid/net/Uri$Builder;" "appendPath"
                         "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                         (dex-invoke-static :self "getTreeDocumentId" "(Landroid/net/Uri;)Ljava/lang/String;"
                           tree-uri)) "Landroid/net/Uri$Builder;" "appendPath"
                       "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "document"))
                     "Landroid/net/Uri$Builder;" "appendPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                     document-id) "Landroid/net/Uri$Builder;" "build" "()Landroid/net/Uri;")))
  (:method "buildChildDocumentsUriUsingTree" "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;"
      (tree-uri parent-document-id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual
                           (dex-invoke-virtual
                             (dex-invoke-virtual
                               (dex-invoke-virtual (java-new "Landroid/net/Uri$Builder;" "()V")
                                 "Landroid/net/Uri$Builder;" "scheme"
                                 "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "content"))
                               "Landroid/net/Uri$Builder;" "authority"
                               "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                               (dex-invoke-virtual tree-uri "Landroid/net/Uri;" "getAuthority"
                                 "()Ljava/lang/String;")) "Landroid/net/Uri$Builder;" "appendPath"
                             "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "tree"))
                           "Landroid/net/Uri$Builder;" "appendPath"
                           "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                           (dex-invoke-static :self "getTreeDocumentId"
                             "(Landroid/net/Uri;)Ljava/lang/String;" tree-uri)) "Landroid/net/Uri$Builder;"
                         "appendPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                         (dex-const-string "document")) "Landroid/net/Uri$Builder;" "appendPath"
                       "(Ljava/lang/String;)Landroid/net/Uri$Builder;" parent-document-id)
                     "Landroid/net/Uri$Builder;" "appendPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                     (dex-const-string "children")) "Landroid/net/Uri$Builder;" "build" "()Landroid/net/Uri;")))
  (:method "buildChildDocumentsUri" "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;"
      (authority parent-document-id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual
                           (dex-invoke-virtual (java-new "Landroid/net/Uri$Builder;" "()V")
                             "Landroid/net/Uri$Builder;" "scheme"
                             "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "content"))
                           "Landroid/net/Uri$Builder;" "authority"
                           "(Ljava/lang/String;)Landroid/net/Uri$Builder;" authority)
                         "Landroid/net/Uri$Builder;" "appendPath"
                         "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "document"))
                       "Landroid/net/Uri$Builder;" "appendPath"
                       "(Ljava/lang/String;)Landroid/net/Uri$Builder;" parent-document-id)
                     "Landroid/net/Uri$Builder;" "appendPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                     (dex-const-string "children")) "Landroid/net/Uri$Builder;" "build" "()Landroid/net/Uri;")))
  (:method "buildTreeDocumentUri" "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;"
      (authority document-id) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual (java-new "Landroid/net/Uri$Builder;" "()V")
                           "Landroid/net/Uri$Builder;" "scheme"
                           "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "content"))
                         "Landroid/net/Uri$Builder;" "authority"
                         "(Ljava/lang/String;)Landroid/net/Uri$Builder;" authority)
                       "Landroid/net/Uri$Builder;" "appendPath"
                       "(Ljava/lang/String;)Landroid/net/Uri$Builder;" (dex-const-string "tree"))
                     "Landroid/net/Uri$Builder;" "appendPath" "(Ljava/lang/String;)Landroid/net/Uri$Builder;"
                     document-id) "Landroid/net/Uri$Builder;" "build" "()Landroid/net/Uri;")))
  (:method "call"
      "(Landroid/content/ContentResolver;Landroid/net/Uri;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
      (content uri method in) (:private :static)
    (dex-try
      (java-return (dex-invoke-virtual content "Landroid/content/ContentResolver;" "call"
                     "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
                     (dex-invoke-virtual uri "Landroid/net/Uri;" "getAuthority" "()Ljava/lang/String;") method
                     0 in))
      (:catch ("Ljava/lang/IllegalArgumentException;" "Ljava/lang/UnsupportedOperationException;"
                "Ljava/lang/IllegalStateException;") e
        (dex-invoke-static "Landroid/util/Log;" "w"
          "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
          (dex-const-string "DocumentsContract")
          (java-string "Failed " ("Ljava/lang/String;" method) " on " ("Ljava/lang/Object;" uri)) e)
        (java-return 0))))
  (:method "uriOf" "(Landroid/os/Bundle;)Landroid/net/Uri;" (out) (:private :static)
    (java-return (if (dex-if-nez out)
                   (dex-check-cast "Landroid/net/Uri;"
                     (dex-invoke-virtual out "Landroid/os/Bundle;" "getParcelable"
                       "(Ljava/lang/String;)Landroid/os/Parcelable;"
                       (dex-sget-object :self "EXTRA_URI" "Ljava/lang/String;")))
                   0)))
  (:method "createDocument"
      "(Landroid/content/ContentResolver;Landroid/net/Uri;Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;"
      (content parent-document-uri mime-type display-name) (:public :static)
    (let ((in (java-new "Landroid/os/Bundle;" "()V")))
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object :self "EXTRA_URI" "Ljava/lang/String;") parent-document-uri)
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putString" "(Ljava/lang/String;Ljava/lang/String;)V"
        (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_MIME_TYPE"
          "Ljava/lang/String;") mime-type)
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putString" "(Ljava/lang/String;Ljava/lang/String;)V"
        (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_DISPLAY_NAME"
          "Ljava/lang/String;") display-name)
      (java-return (dex-invoke-static :self "uriOf" "(Landroid/os/Bundle;)Landroid/net/Uri;"
                     (dex-invoke-static :self "call"
                       "(Landroid/content/ContentResolver;Landroid/net/Uri;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
                       content parent-document-uri
                       (dex-sget-object :self "METHOD_CREATE_DOCUMENT" "Ljava/lang/String;") in)))))
  (:method "renameDocument"
      "(Landroid/content/ContentResolver;Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;"
      (content document-uri display-name) (:public :static)
    (let ((in (java-new "Landroid/os/Bundle;" "()V")))
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object :self "EXTRA_URI" "Ljava/lang/String;") document-uri)
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putString" "(Ljava/lang/String;Ljava/lang/String;)V"
        (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_DISPLAY_NAME"
          "Ljava/lang/String;") display-name)
      (let ((out (dex-invoke-static :self "call"
                   "(Landroid/content/ContentResolver;Landroid/net/Uri;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
                   content document-uri (dex-sget-object :self "METHOD_RENAME_DOCUMENT" "Ljava/lang/String;")
                   in)))
        (when (dex-if-eqz out) (java-return 0))
        (let ((renamed (dex-invoke-static :self "uriOf" "(Landroid/os/Bundle;)Landroid/net/Uri;" out)))
          (java-return (if (dex-if-nez renamed) renamed document-uri))))))
  (:method "deleteDocument" "(Landroid/content/ContentResolver;Landroid/net/Uri;)Z" (content document-uri)
      (:public :static)
    (let ((in (java-new "Landroid/os/Bundle;" "()V")))
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object :self "EXTRA_URI" "Ljava/lang/String;") document-uri)
      (java-return (b2i (dex-if-nez (dex-invoke-static :self "call"
                                      "(Landroid/content/ContentResolver;Landroid/net/Uri;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
                                      content document-uri
                                      (dex-sget-object :self "METHOD_DELETE_DOCUMENT" "Ljava/lang/String;") in))))))
  (:method "removeDocument" "(Landroid/content/ContentResolver;Landroid/net/Uri;Landroid/net/Uri;)Z"
      (content document-uri parent-document-uri) (:public :static)
    (let ((in (java-new "Landroid/os/Bundle;" "()V")))
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object :self "EXTRA_URI" "Ljava/lang/String;") document-uri)
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object :self "EXTRA_PARENT_URI" "Ljava/lang/String;") parent-document-uri)
      (java-return (b2i (dex-if-nez (dex-invoke-static :self "call"
                                      "(Landroid/content/ContentResolver;Landroid/net/Uri;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
                                      content document-uri
                                      (dex-sget-object :self "METHOD_REMOVE_DOCUMENT" "Ljava/lang/String;") in))))))
  (:method "copyDocument"
      "(Landroid/content/ContentResolver;Landroid/net/Uri;Landroid/net/Uri;)Landroid/net/Uri;"
      (content source-document-uri target-parent-document-uri) (:public :static)
    (let ((in (java-new "Landroid/os/Bundle;" "()V")))
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object :self "EXTRA_URI" "Ljava/lang/String;") source-document-uri)
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object :self "EXTRA_TARGET_URI" "Ljava/lang/String;") target-parent-document-uri)
      (java-return (dex-invoke-static :self "uriOf" "(Landroid/os/Bundle;)Landroid/net/Uri;"
                     (dex-invoke-static :self "call"
                       "(Landroid/content/ContentResolver;Landroid/net/Uri;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
                       content source-document-uri
                       (dex-sget-object :self "METHOD_COPY_DOCUMENT" "Ljava/lang/String;") in)))))
  (:method "moveDocument"
      "(Landroid/content/ContentResolver;Landroid/net/Uri;Landroid/net/Uri;Landroid/net/Uri;)Landroid/net/Uri;"
      (content source-document-uri source-parent-document-uri target-parent-document-uri) (:public :static)
    (let ((in (java-new "Landroid/os/Bundle;" "()V")))
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object :self "EXTRA_URI" "Ljava/lang/String;") source-document-uri)
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object :self "EXTRA_PARENT_URI" "Ljava/lang/String;") source-parent-document-uri)
      (dex-invoke-virtual in "Landroid/os/Bundle;" "putParcelable"
        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
        (dex-sget-object :self "EXTRA_TARGET_URI" "Ljava/lang/String;") target-parent-document-uri)
      (java-return (dex-invoke-static :self "uriOf" "(Landroid/os/Bundle;)Landroid/net/Uri;"
                     (dex-invoke-static :self "call"
                       "(Landroid/content/ContentResolver;Landroid/net/Uri;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
                       content source-document-uri
                       (dex-sget-object :self "METHOD_MOVE_DOCUMENT" "Ljava/lang/String;") in)))))
  (:method "buildDocumentUriMaybeUsingTree" "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;"
      (base document-id) (:static)
    (java-return (if (dex-if-nez (dex-invoke-static :self "isTreeUri" "(Landroid/net/Uri;)Z" base))
                   (dex-invoke-static :self "buildDocumentUriUsingTree"
                     "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;" base document-id)
                   (dex-invoke-static :self "buildDocumentUri"
                     "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;"
                     (dex-invoke-virtual base "Landroid/net/Uri;" "getAuthority" "()Ljava/lang/String;")
                     document-id)))))
(java-class "Landroid/provider/DocumentsContract$Document;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/provider/DocumentsContract.java" :outer "Landroid/provider/DocumentsContract;")
  (:field "COLUMN_DOCUMENT_ID" "Ljava/lang/String;" (:public :static :final) (dex-const-string "document_id"))
  (:field "COLUMN_MIME_TYPE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "mime_type"))
  (:field "COLUMN_DISPLAY_NAME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "_display_name"))
  (:field "COLUMN_LAST_MODIFIED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "last_modified"))
  (:field "COLUMN_FLAGS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "flags"))
  (:field "COLUMN_SIZE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "_size"))
  (:field "MIME_TYPE_DIR" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "vnd.android.document/directory"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/provider/DocumentsProvider;"
  (:super "Landroid/content/ContentProvider;" :access (:public :abstract)
    :source "android/provider/DocumentsProvider.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/content/ContentProvider;" "<init>" "()V"))
  (:method "queryRoots" "([Ljava/lang/String;)Landroid/database/Cursor;" (projection) (:public :abstract))
  (:method "queryDocument" "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;"
      (document-id projection) (:public :abstract))
  (:method "queryChildDocuments"
      "(Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (parent-document-id projection sort-order) (:public :abstract))
  (:method "queryChildDocuments"
      "(Ljava/lang/String;[Ljava/lang/String;Landroid/os/Bundle;)Landroid/database/Cursor;"
      (parent-document-id projection query-args) (:public)
    (java-return (dex-invoke-virtual this :self "queryChildDocuments"
                   "(Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
                   parent-document-id projection
                   (if (dex-if-nez query-args)
                     (dex-invoke-virtual query-args "Landroid/os/Bundle;" "getString"
                       "(Ljava/lang/String;)Ljava/lang/String;"
                       (dex-const-string "android:query-arg-sql-sort-order"))
                     0))))
  (:method "openDocument"
      "(Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/os/ParcelFileDescriptor;"
      (document-id mode signal) (:public :abstract))
  (:method "queryRecentDocuments" "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;"
      (root-id projection) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Recent not supported"))))
  (:method "querySearchDocuments"
      "(Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;"
      (root-id query projection) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Search not supported"))))
  (:method "isChildDocument" "(Ljava/lang/String;Ljava/lang/String;)Z" (parent-document-id document-id)
      (:public)
    (java-return 0))
  (:method "createDocument" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
      (parent-document-id mime-type display-name) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Create not supported"))))
  (:method "renameDocument" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
      (document-id display-name) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Rename not supported"))))
  (:method "deleteDocument" "(Ljava/lang/String;)V" (document-id) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Delete not supported"))))
  (:method "copyDocument" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
      (source-document-id target-parent-document-id) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Copy not supported"))))
  (:method "moveDocument" "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
      (source-document-id source-parent-document-id target-parent-document-id) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Move not supported"))))
  (:method "removeDocument" "(Ljava/lang/String;Ljava/lang/String;)V" (document-id parent-document-id)
      (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Remove not supported"))))
  (:method "openDocumentThumbnail"
      "(Ljava/lang/String;Landroid/graphics/Point;Landroid/os/CancellationSignal;)Landroid/content/res/AssetFileDescriptor;"
      (document-id size-hint signal) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Thumbnails not supported"))))
  (:method "getDocumentType" "(Ljava/lang/String;)Ljava/lang/String;" (document-id) (:public)
    (dex-try-with ((c (dex-invoke-virtual this :self "queryDocument"
                        "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;" document-id 0)))
      (when (and
              (dex-if-nez c)
              (dex-if-nez (dex-invoke-interface c "Landroid/database/Cursor;" "moveToFirst" "()Z")))
        (let ((i (dex-invoke-interface c "Landroid/database/Cursor;" "getColumnIndex" "(Ljava/lang/String;)I"
                   (dex-sget-object "Landroid/provider/DocumentsContract$Document;" "COLUMN_MIME_TYPE"
                     "Ljava/lang/String;"))))
          (java-return (if (dex-if-gez i)
                         (dex-invoke-interface c "Landroid/database/Cursor;" "getString"
                           "(I)Ljava/lang/String;" i)
                         0)))))
    (java-return 0))
  (:method "documentOf" "(Landroid/net/Uri;)Ljava/lang/String;" (uri) (:private :static)
    (let ((p (dex-invoke-virtual uri "Landroid/net/Uri;" "getPathSegments" "()Ljava/util/List;")))
      (when (and
              (dex-if-ge (dex-invoke-interface p "Ljava/util/List;" "size" "()I") 2)
              (dex-if-nez (dex-invoke-virtual (dex-const-string "document") "Ljava/lang/String;" "equals"
                            "(Ljava/lang/Object;)Z"
                            (dex-check-cast "Ljava/lang/String;"
                              (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0)))))
        (java-return (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 1))))
      (when (and
              (and
                (dex-if-ge (dex-invoke-interface p "Ljava/util/List;" "size" "()I") 4)
                (dex-if-nez (dex-invoke-virtual (dex-const-string "tree") "Ljava/lang/String;" "equals"
                              "(Ljava/lang/Object;)Z"
                              (dex-check-cast "Ljava/lang/String;"
                                (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0)))))
              (dex-if-nez (dex-invoke-virtual (dex-const-string "document") "Ljava/lang/String;" "equals"
                            "(Ljava/lang/Object;)Z"
                            (dex-check-cast "Ljava/lang/String;"
                              (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 2)))))
        (java-return (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 3))))
      (when (and
              (dex-if-eq (dex-invoke-interface p "Ljava/util/List;" "size" "()I") 2)
              (dex-if-nez (dex-invoke-virtual (dex-const-string "tree") "Ljava/lang/String;" "equals"
                            "(Ljava/lang/Object;)Z"
                            (dex-check-cast "Ljava/lang/String;"
                              (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0)))))
        (java-return (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 1))))
      (java-return 0)))
  (:method "children" "(Landroid/net/Uri;)Z" (uri) (:private :static)
    (let ((p (dex-invoke-virtual uri "Landroid/net/Uri;" "getPathSegments" "()Ljava/util/List;")))
      (java-return (b2i (and
                          (not (dex-if-nez (dex-invoke-interface p "Ljava/util/List;" "isEmpty" "()Z")))
                          (dex-if-nez (dex-invoke-virtual (dex-const-string "children") "Ljava/lang/String;"
                                        "equals" "(Ljava/lang/Object;)Z"
                                        (dex-check-cast "Ljava/lang/String;"
                                          (dex-invoke-interface p "Ljava/util/List;" "get"
                                            "(I)Ljava/lang/Object;"
                                            (dex-sub-int
                                              (dex-invoke-interface p "Ljava/util/List;" "size" "()I") 1))))))))))
  (:method "query"
      "(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
      (uri projection selection selection-args sort-order) (:public :final)
    (dex-try
      (let ((p (dex-invoke-virtual uri "Landroid/net/Uri;" "getPathSegments" "()Ljava/util/List;")))
        (when (and
                (dex-if-eq (dex-invoke-interface p "Ljava/util/List;" "size" "()I") 1)
                (dex-if-nez (dex-invoke-virtual (dex-const-string "root") "Ljava/lang/String;" "equals"
                              "(Ljava/lang/Object;)Z"
                              (dex-check-cast "Ljava/lang/String;"
                                (dex-invoke-interface p "Ljava/util/List;" "get" "(I)Ljava/lang/Object;" 0)))))
          (java-return (dex-invoke-virtual this :self "queryRoots"
                         "([Ljava/lang/String;)Landroid/database/Cursor;" projection)))
        (let ((document (dex-invoke-static :self "documentOf" "(Landroid/net/Uri;)Ljava/lang/String;" uri)))
          (when (dex-if-eqz document)
            (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                         (java-string "Unsupported Uri " ("Ljava/lang/Object;" uri)))))
          (java-return (if (dex-if-nez (dex-invoke-static :self "children" "(Landroid/net/Uri;)Z" uri))
                         (dex-invoke-virtual this :self "queryChildDocuments"
                           "(Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;"
                           document projection sort-order)
                         (dex-invoke-virtual this :self "queryDocument"
                           "(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;" document
                           projection)))))
      (:catch ("Ljava/io/FileNotFoundException;") e
        (dex-invoke-static "Landroid/util/Log;" "w"
          "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
          (dex-const-string "DocumentsProvider") (dex-const-string "Failed during query") e)
        (java-return 0))))
  (:method "getType" "(Landroid/net/Uri;)Ljava/lang/String;" (uri) (:public :final)
    (let ((document (dex-invoke-static :self "documentOf" "(Landroid/net/Uri;)Ljava/lang/String;" uri)))
      (when (or
              (dex-if-eqz document)
              (dex-if-nez (dex-invoke-static :self "children" "(Landroid/net/Uri;)Z" uri)))
        (java-return 0))
      (dex-try
        (java-return (dex-invoke-virtual this :self "getDocumentType" "(Ljava/lang/String;)Ljava/lang/String;"
                       document))
        (:catch ("Ljava/io/FileNotFoundException;") e (java-return 0)))))
  (:method "call" "(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;"
      (method arg extras) (:public)
    (when (or
            (dex-if-eqz method)
            (not (dex-if-nez (dex-invoke-virtual method "Ljava/lang/String;" "startsWith"
                               "(Ljava/lang/String;)Z" (dex-const-string "android:")))))
      (java-return (dex-invoke-super this "Landroid/content/ContentProvider;" "call"
                     "(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;" method arg
                     extras)))
    (dex-try
      (let ((uri (if (dex-if-nez extras)
                   (dex-check-cast "Landroid/net/Uri;"
                     (dex-invoke-virtual extras "Landroid/os/Bundle;" "getParcelable"
                       "(Ljava/lang/String;)Landroid/os/Parcelable;"
                       (dex-sget-object "Landroid/provider/DocumentsContract;" "EXTRA_URI"
                         "Ljava/lang/String;")))
                   0)))
        (let ((id (if (dex-if-nez uri)
                    (dex-invoke-static :self "documentOf" "(Landroid/net/Uri;)Ljava/lang/String;" uri)
                    0)))
          (let ((out (java-new "Landroid/os/Bundle;" "()V")))
            (block break-1
              (let ((%switch-2 method))
                (tagbody
                  (dex-string-switch %switch-2 (("android:createDocument") case-3)
                    (("android:renameDocument") case-4) (("android:deleteDocument") case-5)
                    (("android:removeDocument") case-6) (("android:copyDocument") case-7)
                    (("android:moveDocument") case-8) (:default case-9))
                  case-3
                  (let ((made (dex-invoke-virtual this :self "createDocument"
                                "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                id
                                (dex-invoke-virtual extras "Landroid/os/Bundle;" "getString"
                                  "(Ljava/lang/String;)Ljava/lang/String;"
                                  (dex-sget-object "Landroid/provider/DocumentsContract$Document;"
                                    "COLUMN_MIME_TYPE" "Ljava/lang/String;"))
                                (dex-invoke-virtual extras "Landroid/os/Bundle;" "getString"
                                  "(Ljava/lang/String;)Ljava/lang/String;"
                                  (dex-sget-object "Landroid/provider/DocumentsContract$Document;"
                                    "COLUMN_DISPLAY_NAME" "Ljava/lang/String;")))))
                    (when (dex-if-eqz made) (java-return 0))
                    (dex-invoke-virtual out "Landroid/os/Bundle;" "putParcelable"
                      "(Ljava/lang/String;Landroid/os/Parcelable;)V"
                      (dex-sget-object "Landroid/provider/DocumentsContract;" "EXTRA_URI" "Ljava/lang/String;")
                      (dex-invoke-static "Landroid/provider/DocumentsContract;"
                        "buildDocumentUriMaybeUsingTree"
                        "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;" uri made)))
                  (return-from break-1)
                  case-4
                  (let ((renamed (dex-invoke-virtual this :self "renameDocument"
                                   "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" id
                                   (dex-invoke-virtual extras "Landroid/os/Bundle;" "getString"
                                     "(Ljava/lang/String;)Ljava/lang/String;"
                                     (dex-sget-object "Landroid/provider/DocumentsContract$Document;"
                                       "COLUMN_DISPLAY_NAME" "Ljava/lang/String;")))))
                    (when (dex-if-nez renamed)
                      (dex-invoke-virtual out "Landroid/os/Bundle;" "putParcelable"
                        "(Ljava/lang/String;Landroid/os/Parcelable;)V"
                        (dex-sget-object "Landroid/provider/DocumentsContract;" "EXTRA_URI"
                          "Ljava/lang/String;")
                        (dex-invoke-static "Landroid/provider/DocumentsContract;"
                          "buildDocumentUriMaybeUsingTree"
                          "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;" uri renamed))))
                  (return-from break-1)
                  case-5
                  (dex-invoke-virtual this :self "deleteDocument" "(Ljava/lang/String;)V" id)
                  (return-from break-1)
                  case-6
                  (let ((parent (dex-check-cast "Landroid/net/Uri;"
                                  (dex-invoke-virtual extras "Landroid/os/Bundle;" "getParcelable"
                                    "(Ljava/lang/String;)Landroid/os/Parcelable;"
                                    (dex-sget-object "Landroid/provider/DocumentsContract;" "EXTRA_PARENT_URI"
                                      "Ljava/lang/String;")))))
                    (dex-invoke-virtual this :self "removeDocument" "(Ljava/lang/String;Ljava/lang/String;)V"
                      id (dex-invoke-static :self "documentOf" "(Landroid/net/Uri;)Ljava/lang/String;" parent)))
                  (return-from break-1)
                  case-7
                  (let ((target (dex-check-cast "Landroid/net/Uri;"
                                  (dex-invoke-virtual extras "Landroid/os/Bundle;" "getParcelable"
                                    "(Ljava/lang/String;)Landroid/os/Parcelable;"
                                    (dex-sget-object "Landroid/provider/DocumentsContract;" "EXTRA_TARGET_URI"
                                      "Ljava/lang/String;")))))
                    (let ((copied (dex-invoke-virtual this :self "copyDocument"
                                    "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" id
                                    (dex-invoke-static :self "documentOf"
                                      "(Landroid/net/Uri;)Ljava/lang/String;" target))))
                      (when (dex-if-nez copied)
                        (dex-invoke-virtual out "Landroid/os/Bundle;" "putParcelable"
                          "(Ljava/lang/String;Landroid/os/Parcelable;)V"
                          (dex-sget-object "Landroid/provider/DocumentsContract;" "EXTRA_URI"
                            "Ljava/lang/String;")
                          (dex-invoke-static "Landroid/provider/DocumentsContract;"
                            "buildDocumentUriMaybeUsingTree"
                            "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;" target copied)))))
                  (return-from break-1)
                  case-8
                  (let ((parent-2 (dex-check-cast "Landroid/net/Uri;"
                                    (dex-invoke-virtual extras "Landroid/os/Bundle;" "getParcelable"
                                      "(Ljava/lang/String;)Landroid/os/Parcelable;"
                                      (dex-sget-object "Landroid/provider/DocumentsContract;"
                                        "EXTRA_PARENT_URI" "Ljava/lang/String;")))))
                    (let ((target-2 (dex-check-cast "Landroid/net/Uri;"
                                      (dex-invoke-virtual extras "Landroid/os/Bundle;" "getParcelable"
                                        "(Ljava/lang/String;)Landroid/os/Parcelable;"
                                        (dex-sget-object "Landroid/provider/DocumentsContract;"
                                          "EXTRA_TARGET_URI" "Ljava/lang/String;")))))
                      (let ((moved (dex-invoke-virtual this :self "moveDocument"
                                     "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                                     id
                                     (dex-invoke-static :self "documentOf"
                                       "(Landroid/net/Uri;)Ljava/lang/String;" parent-2)
                                     (dex-invoke-static :self "documentOf"
                                       "(Landroid/net/Uri;)Ljava/lang/String;" target-2))))
                        (when (dex-if-nez moved)
                          (dex-invoke-virtual out "Landroid/os/Bundle;" "putParcelable"
                            "(Ljava/lang/String;Landroid/os/Parcelable;)V"
                            (dex-sget-object "Landroid/provider/DocumentsContract;" "EXTRA_URI"
                              "Ljava/lang/String;")
                            (dex-invoke-static "Landroid/provider/DocumentsContract;"
                              "buildDocumentUriMaybeUsingTree"
                              "(Landroid/net/Uri;Ljava/lang/String;)Landroid/net/Uri;" target-2 moved))))))
                  (return-from break-1)
                  case-9
                  (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                               (java-string "Method not supported " ("Ljava/lang/String;" method))))
                  (return-from break-1))))
            (java-return out))))
      (:catch ("Ljava/io/FileNotFoundException;") e
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                     (java-string "Failed call " ("Ljava/lang/String;" method)) e)))))
  (:method "insert" "(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;" (uri values)
      (:public :final)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Insert not supported"))))
  (:method "delete" "(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I" (uri selection selection-args)
      (:public :final)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Delete not supported"))))
  (:method "update" "(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I"
      (uri values selection selection-args) (:public :final)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "Update not supported"))))
  (:method "openFile" "(Landroid/net/Uri;Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;" (uri mode)
      (:public :final)
    (java-return (dex-invoke-virtual this :self "openFile"
                   "(Landroid/net/Uri;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/os/ParcelFileDescriptor;"
                   uri mode 0)))
  (:method "openFile"
      "(Landroid/net/Uri;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/os/ParcelFileDescriptor;"
      (uri mode signal) (:public :final)
    (let ((document (dex-invoke-static :self "documentOf" "(Landroid/net/Uri;)Ljava/lang/String;" uri)))
      (when (dex-if-eqz document)
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                     (java-string "No document in " ("Ljava/lang/Object;" uri)))))
      (java-return (dex-invoke-virtual this :self "openDocument"
                     "(Ljava/lang/String;Ljava/lang/String;Landroid/os/CancellationSignal;)Landroid/os/ParcelFileDescriptor;"
                     document mode signal)))))
(java-class "Landroid/provider/MediaStore;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/provider/MediaStore.java")
  (:field "AUTHORITY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "media"))
  (:field "AUTHORITY_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "VOLUME_INTERNAL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "internal"))
  (:field "VOLUME_EXTERNAL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "external"))
  (:field "VOLUME_EXTERNAL_PRIMARY" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "external_primary"))
  (:field "ACTION_IMAGE_CAPTURE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.action.IMAGE_CAPTURE"))
  (:field "ACTION_VIDEO_CAPTURE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.media.action.VIDEO_CAPTURE"))
  (:field "ACTION_PICK_IMAGES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.provider.action.PICK_IMAGES"))
  (:field "EXTRA_OUTPUT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "output"))
  (:field "EXTRA_PICK_IMAGES_MAX" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.provider.extra.PICK_IMAGES_MAX"))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getExternalVolumeNames" "(Landroid/content/Context;)Ljava/util/Set;" (context) (:public :static)
    (java-return (dex-invoke-static "Ljava/util/Set;" "of" "(Ljava/lang/Object;)Ljava/util/Set;"
                   (dex-sget-object :self "VOLUME_EXTERNAL_PRIMARY" "Ljava/lang/String;"))))
  (:method "getPickImagesMaxLimit" "()I" () (:public :static) (java-return 100))
  (:method "setIncludePending" "(Landroid/net/Uri;)Landroid/net/Uri;" (uri) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual uri "Landroid/net/Uri;" "buildUpon" "()Landroid/net/Uri$Builder;")
                     "Landroid/net/Uri$Builder;" "appendQueryParameter"
                     "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri$Builder;"
                     (dex-const-string "includePending") (dex-const-string "1")) "Landroid/net/Uri$Builder;"
                   "build" "()Landroid/net/Uri;")))
  (:method "uri" "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;" (volume path) (:private :static)
    (java-return (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
                   (java-string "content://media/" ("Ljava/lang/String;" volume) "/"
                     ("Ljava/lang/String;" path)))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "AUTHORITY_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-const-string "content://media")))))
(java-class "Landroid/provider/MediaStore$MediaColumns;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/provider/BaseColumns;")
    :access (:public :static :abstract :interface) :source "android/provider/MediaStore.java"
    :outer "Landroid/provider/MediaStore;")
  (:field "DATA" "Ljava/lang/String;" (:public :static :final) (dex-const-string "_data"))
  (:field "SIZE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "_size"))
  (:field "DISPLAY_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "_display_name"))
  (:field "TITLE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "title"))
  (:field "DATE_ADDED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "date_added"))
  (:field "DATE_MODIFIED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "date_modified"))
  (:field "MIME_TYPE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "mime_type"))
  (:field "WIDTH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "width"))
  (:field "HEIGHT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "height"))
  (:field "RELATIVE_PATH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "relative_path"))
  (:field "IS_PENDING" "Ljava/lang/String;" (:public :static :final) (dex-const-string "is_pending"))
  (:field "DURATION" "Ljava/lang/String;" (:public :static :final) (dex-const-string "duration")))
(java-class "Landroid/provider/MediaStore$Files;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/provider/MediaStore.java"
    :outer "Landroid/provider/MediaStore;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/MediaStore;" "uri"
                   "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;" volume-name
                   (dex-const-string "file")))))
(java-class "Landroid/provider/MediaStore$Audio;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/provider/MediaStore.java"
    :outer "Landroid/provider/MediaStore;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/provider/MediaStore$Audio$Media;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/provider/MediaStore$MediaColumns;")
    :access (:public :static :final) :source "android/provider/MediaStore.java"
    :outer "Landroid/provider/MediaStore$Audio;")
  (:field "INTERNAL_CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "EXTERNAL_CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/MediaStore;" "uri"
                   "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;" volume-name
                   (dex-const-string "audio/media"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INTERNAL_CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static :self "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/MediaStore;" "VOLUME_INTERNAL" "Ljava/lang/String;")))
    (dex-sput-object :self "EXTERNAL_CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static :self "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/MediaStore;" "VOLUME_EXTERNAL" "Ljava/lang/String;")))))
(java-class "Landroid/provider/MediaStore$Images;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/provider/MediaStore.java"
    :outer "Landroid/provider/MediaStore;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/provider/MediaStore$Images$Media;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/provider/MediaStore$MediaColumns;")
    :access (:public :static :final) :source "android/provider/MediaStore.java"
    :outer "Landroid/provider/MediaStore$Images;")
  (:field "INTERNAL_CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "EXTERNAL_CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "CONTENT_TYPE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "vnd.android.cursor.dir/image"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/MediaStore;" "uri"
                   "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;" volume-name
                   (dex-const-string "images/media"))))
  (:method "getBitmap" "(Landroid/content/ContentResolver;Landroid/net/Uri;)Landroid/graphics/Bitmap;"
      (cr url) (:public :static)
    (dex-try-with ((in (dex-invoke-virtual cr "Landroid/content/ContentResolver;" "openInputStream"
                         "(Landroid/net/Uri;)Ljava/io/InputStream;" url)))
      (java-return (dex-invoke-static "Landroid/graphics/BitmapFactory;" "decodeStream"
                     "(Ljava/io/InputStream;)Landroid/graphics/Bitmap;" in))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INTERNAL_CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static :self "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/MediaStore;" "VOLUME_INTERNAL" "Ljava/lang/String;")))
    (dex-sput-object :self "EXTERNAL_CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static :self "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/MediaStore;" "VOLUME_EXTERNAL" "Ljava/lang/String;")))))
(java-class "Landroid/provider/MediaStore$Images$Thumbnails;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/provider/BaseColumns;") :access (:public :static)
    :source "android/provider/MediaStore.java" :outer "Landroid/provider/MediaStore$Images;")
  (:field "MINI_KIND" "I" (:public :static :final) 1)
  (:field "FULL_SCREEN_KIND" "I" (:public :static :final) 2)
  (:field "MICRO_KIND" "I" (:public :static :final) 3)
  (:field "INTERNAL_CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "EXTERNAL_CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/MediaStore;" "uri"
                   "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;" volume-name
                   (dex-const-string "images/thumbnails"))))
  (:method "getThumbnail"
      "(Landroid/content/ContentResolver;JILandroid/graphics/BitmapFactory$Options;)Landroid/graphics/Bitmap;"
      (cr orig-id kind options) (:public :static)
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INTERNAL_CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static :self "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/MediaStore;" "VOLUME_INTERNAL" "Ljava/lang/String;")))
    (dex-sput-object :self "EXTERNAL_CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static :self "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/MediaStore;" "VOLUME_EXTERNAL" "Ljava/lang/String;")))))
(java-class "Landroid/provider/MediaStore$Video;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/provider/MediaStore.java"
    :outer "Landroid/provider/MediaStore;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/provider/MediaStore$Video$Media;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/provider/MediaStore$MediaColumns;")
    :access (:public :static :final) :source "android/provider/MediaStore.java"
    :outer "Landroid/provider/MediaStore$Video;")
  (:field "INTERNAL_CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "EXTERNAL_CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/MediaStore;" "uri"
                   "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;" volume-name
                   (dex-const-string "video/media"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INTERNAL_CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static :self "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/MediaStore;" "VOLUME_INTERNAL" "Ljava/lang/String;")))
    (dex-sput-object :self "EXTERNAL_CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static :self "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/MediaStore;" "VOLUME_EXTERNAL" "Ljava/lang/String;")))))
(java-class "Landroid/provider/MediaStore$Video$Thumbnails;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/provider/BaseColumns;") :access (:public :static)
    :source "android/provider/MediaStore.java" :outer "Landroid/provider/MediaStore$Video;")
  (:field "MINI_KIND" "I" (:public :static :final) 1)
  (:field "FULL_SCREEN_KIND" "I" (:public :static :final) 2)
  (:field "MICRO_KIND" "I" (:public :static :final) 3)
  (:field "INTERNAL_CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "EXTERNAL_CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;" (volume-name) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/MediaStore;" "uri"
                   "(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;" volume-name
                   (dex-const-string "video/thumbnails"))))
  (:method "getThumbnail"
      "(Landroid/content/ContentResolver;JILandroid/graphics/BitmapFactory$Options;)Landroid/graphics/Bitmap;"
      (cr orig-id kind options) (:public :static)
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "INTERNAL_CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static :self "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/MediaStore;" "VOLUME_INTERNAL" "Ljava/lang/String;")))
    (dex-sput-object :self "EXTERNAL_CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static :self "getContentUri" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-sget-object "Landroid/provider/MediaStore;" "VOLUME_EXTERNAL" "Ljava/lang/String;")))))
(java-class "Landroid/provider/Settings;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/provider/Settings.java")
  (:field "ACTION_SETTINGS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.settings.SETTINGS"))
  (:field "ACTION_APPLICATION_DETAILS_SETTINGS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.settings.APPLICATION_DETAILS_SETTINGS"))
  (:field "ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION"))
  (:field "GLOBAL" "Landroid/provider/Settings$Table;" (:static :final))
  (:field "SECURE" "Landroid/provider/Settings$Table;" (:static :final))
  (:field "SYSTEM" "Landroid/provider/Settings$Table;" (:static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "string" "(Landroid/provider/Settings$Table;Ljava/lang/String;)Ljava/lang/String;" (t% name)
      (:static)
    (java-return (dex-invoke-virtual t% "Landroid/provider/Settings$Table;" "get"
                   "(Ljava/lang/String;)Ljava/lang/String;" name)))
  (:method "integer" "(Landroid/provider/Settings$Table;Ljava/lang/String;I)I" (t% name def) (:static)
    (dex-try
      (let ((v (dex-invoke-virtual t% "Landroid/provider/Settings$Table;" "get"
                 "(Ljava/lang/String;)Ljava/lang/String;" name)))
        (java-return (if (dex-if-nez v)
                       (dex-double-to-int (dex-invoke-static "Ljava/lang/Double;" "parseDouble"
                                            "(Ljava/lang/String;)D" v))
                       def)))
      (:catch ("Ljava/lang/NumberFormatException;") e (java-return def))))
  (:method "longValue" "(Landroid/provider/Settings$Table;Ljava/lang/String;J)J" (t% name def) (:static)
    (dex-try
      (let ((v (dex-invoke-virtual t% "Landroid/provider/Settings$Table;" "get"
                 "(Ljava/lang/String;)Ljava/lang/String;" name)))
        (java-return (if (dex-if-nez v)
                       (dex-double-to-long (dex-invoke-static "Ljava/lang/Double;" "parseDouble"
                                             "(Ljava/lang/String;)D" v))
                       def)))
      (:catch ("Ljava/lang/NumberFormatException;") e (java-return def))))
  (:method "floatValue" "(Landroid/provider/Settings$Table;Ljava/lang/String;F)F" (t% name def) (:static)
    (dex-try
      (let ((v (dex-invoke-virtual t% "Landroid/provider/Settings$Table;" "get"
                 "(Ljava/lang/String;)Ljava/lang/String;" name)))
        (java-return (if (dex-if-nez v)
                       (dex-invoke-static "Ljava/lang/Float;" "parseFloat" "(Ljava/lang/String;)F" v)
                       def)))
      (:catch ("Ljava/lang/NumberFormatException;") e (java-return def))))
  (:method "need" "(Landroid/provider/Settings$Table;Ljava/lang/String;)Ljava/lang/String;" (t% name)
      (:static)
    (let ((v (dex-invoke-virtual t% "Landroid/provider/Settings$Table;" "get"
               "(Ljava/lang/String;)Ljava/lang/String;" name)))
      (when (dex-if-eqz v)
        (dex-throw (java-new "Landroid/provider/Settings$SettingNotFoundException;" "(Ljava/lang/String;)V"
                     name)))
      (java-return v)))
  (:method "canDrawOverlays" "(Landroid/content/Context;)Z" (context) (:public :static) (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "GLOBAL" "Landroid/provider/Settings$Table;"
      (java-new "Landroid/provider/Settings$Table;" "(Ljava/lang/String;)V" (dex-const-string "global")))
    (dex-sput-object :self "SECURE" "Landroid/provider/Settings$Table;"
      (java-new "Landroid/provider/Settings$Table;" "(Ljava/lang/String;)V" (dex-const-string "secure")))
    (dex-sput-object :self "SYSTEM" "Landroid/provider/Settings$Table;"
      (java-new "Landroid/provider/Settings$Table;" "(Ljava/lang/String;)V" (dex-const-string "system")))
    (dex-invoke-virtual (dex-sget-object :self "GLOBAL" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "animator_duration_scale") (dex-const-string "1.0"))
    (dex-invoke-virtual (dex-sget-object :self "GLOBAL" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "transition_animation_scale") (dex-const-string "1.0"))
    (dex-invoke-virtual (dex-sget-object :self "GLOBAL" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "window_animation_scale") (dex-const-string "1.0"))
    (dex-invoke-virtual (dex-sget-object :self "GLOBAL" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "auto_time") (dex-const-string "1"))
    (dex-invoke-virtual (dex-sget-object :self "GLOBAL" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "airplane_mode_on") (dex-const-string "0"))
    (dex-invoke-virtual (dex-sget-object :self "GLOBAL" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "development_settings_enabled") (dex-const-string "0"))
    (dex-invoke-virtual (dex-sget-object :self "GLOBAL" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "adb_enabled") (dex-const-string "0"))
    (dex-invoke-virtual (dex-sget-object :self "GLOBAL" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "device_provisioned") (dex-const-string "1"))
    (dex-invoke-virtual (dex-sget-object :self "SECURE" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "android_id") (dex-const-string "5ca71e7a5ca71e7a"))
    (dex-invoke-virtual (dex-sget-object :self "SECURE" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "accessibility_enabled") (dex-const-string "0"))
    (dex-invoke-virtual (dex-sget-object :self "SECURE" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "enabled_accessibility_services") (dex-const-string ""))
    (dex-invoke-virtual (dex-sget-object :self "SECURE" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "default_input_method") (dex-const-string ""))
    (dex-invoke-virtual (dex-sget-object :self "SYSTEM" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "font_scale") (dex-const-string "1.0"))
    (dex-invoke-virtual (dex-sget-object :self "SYSTEM" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "haptic_feedback_enabled") (dex-const-string "1"))
    (dex-invoke-virtual (dex-sget-object :self "SYSTEM" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "time_12_24") (dex-const-string "24"))
    (dex-invoke-virtual (dex-sget-object :self "SYSTEM" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V"
      (dex-const-string "screen_brightness") (dex-const-string "128"))))
(java-class "Landroid/provider/Settings$SettingNotFoundException;"
  (:super "Landroid/util/AndroidException;" :access (:public :static) :source "android/provider/Settings.java"
    :outer "Landroid/provider/Settings;")
  (:method "<init>" "(Ljava/lang/String;)V" (msg) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V" msg)))
(java-class "Landroid/provider/Settings$Table;"
  (:super "Ljava/lang/Object;" :access (:static) :source "android/provider/Settings.java"
    :outer "Landroid/provider/Settings;")
  (:field "authority" "Ljava/lang/String;" (:final))
  (:field "values" "Ljava/util/HashMap;" (:final))
  (:method "<init>" "(Ljava/lang/String;)V" (authority) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "values" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (java-set-field "authority" "Ljava/lang/String;" authority))
  (:method "get" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:synchronized)
    (java-return (dex-check-cast "Ljava/lang/String;"
                   (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "get"
                     "(Ljava/lang/Object;)Ljava/lang/Object;" name))))
  (:method "put" "(Ljava/lang/String;Ljava/lang/String;)V" (name value) (:synchronized)
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (java-field "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" name value)))
  (:method "uri" "(Ljava/lang/String;)Landroid/net/Uri;" (name) ()
    (java-return (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
                   (java-string "content://settings/"
                     ("Ljava/lang/String;" (java-field "authority" "Ljava/lang/String;")) "/"
                     ("Ljava/lang/String;" name))))))
(java-class "Landroid/provider/Settings$Global;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/provider/Settings.java"
    :outer "Landroid/provider/Settings;")
  (:field "ANIMATOR_DURATION_SCALE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "animator_duration_scale"))
  (:field "TRANSITION_ANIMATION_SCALE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "transition_animation_scale"))
  (:field "WINDOW_ANIMATION_SCALE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "window_animation_scale"))
  (:field "AUTO_TIME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "auto_time"))
  (:field "AIRPLANE_MODE_ON" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "airplane_mode_on"))
  (:field "DEVELOPMENT_SETTINGS_ENABLED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "development_settings_enabled"))
  (:field "ADB_ENABLED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "adb_enabled"))
  (:field "DEVICE_PROVISIONED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "device_provisioned"))
  (:field "DEVICE_NAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "device_name"))
  (:field "CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getUriFor" "(Ljava/lang/String;)Landroid/net/Uri;" (name) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-sget-object "Landroid/provider/Settings;" "GLOBAL" "Landroid/provider/Settings$Table;")
                   "Landroid/provider/Settings$Table;" "uri" "(Ljava/lang/String;)Landroid/net/Uri;" name)))
  (:method "getString" "(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;"
      (resolver name) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "string"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;)Ljava/lang/String;"
                   (dex-sget-object "Landroid/provider/Settings;" "GLOBAL" "Landroid/provider/Settings$Table;")
                   name)))
  (:method "putString" "(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z"
      (resolver name value) (:public :static)
    (dex-invoke-virtual
      (dex-sget-object "Landroid/provider/Settings;" "GLOBAL" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V" name value)
    (java-return 1))
  (:method "getInt" "(Landroid/content/ContentResolver;Ljava/lang/String;I)I" (cr name def) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "integer"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;I)I"
                   (dex-sget-object "Landroid/provider/Settings;" "GLOBAL" "Landroid/provider/Settings$Table;")
                   name def)))
  (:method "getInt" "(Landroid/content/ContentResolver;Ljava/lang/String;)I" (cr name) (:public :static)
    (java-return (dex-double-to-int (dex-invoke-static "Ljava/lang/Double;" "parseDouble"
                                      "(Ljava/lang/String;)D"
                                      (dex-invoke-static "Landroid/provider/Settings;" "need"
                                        "(Landroid/provider/Settings$Table;Ljava/lang/String;)Ljava/lang/String;"
                                        (dex-sget-object "Landroid/provider/Settings;" "GLOBAL"
                                          "Landroid/provider/Settings$Table;") name)))))
  (:method "getLong" "(Landroid/content/ContentResolver;Ljava/lang/String;J)J" (cr name def) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "longValue"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;J)J"
                   (dex-sget-object "Landroid/provider/Settings;" "GLOBAL" "Landroid/provider/Settings$Table;")
                   name def)))
  (:method "getFloat" "(Landroid/content/ContentResolver;Ljava/lang/String;F)F" (cr name def)
      (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "floatValue"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;F)F"
                   (dex-sget-object "Landroid/provider/Settings;" "GLOBAL" "Landroid/provider/Settings$Table;")
                   name def)))
  (:method "getFloat" "(Landroid/content/ContentResolver;Ljava/lang/String;)F" (cr name) (:public :static)
    (java-return (dex-invoke-static "Ljava/lang/Float;" "parseFloat" "(Ljava/lang/String;)F"
                   (dex-invoke-static "Landroid/provider/Settings;" "need"
                     "(Landroid/provider/Settings$Table;Ljava/lang/String;)Ljava/lang/String;"
                     (dex-sget-object "Landroid/provider/Settings;" "GLOBAL"
                       "Landroid/provider/Settings$Table;") name))))
  (:method "putInt" "(Landroid/content/ContentResolver;Ljava/lang/String;I)Z" (cr name value)
      (:public :static)
    (dex-invoke-virtual
      (dex-sget-object "Landroid/provider/Settings;" "GLOBAL" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V" name
      (dex-invoke-static "Ljava/lang/Integer;" "toString" "(I)Ljava/lang/String;" value))
    (java-return 1))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-const-string "content://settings/global")))))
(java-class "Landroid/provider/Settings$Secure;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/provider/Settings.java"
    :outer "Landroid/provider/Settings;")
  (:field "ANDROID_ID" "Ljava/lang/String;" (:public :static :final) (dex-const-string "android_id"))
  (:field "ACCESSIBILITY_ENABLED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "accessibility_enabled"))
  (:field "ENABLED_ACCESSIBILITY_SERVICES" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "enabled_accessibility_services"))
  (:field "DEFAULT_INPUT_METHOD" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "default_input_method"))
  (:field "LOCATION_MODE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "location_mode"))
  (:field "CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getUriFor" "(Ljava/lang/String;)Landroid/net/Uri;" (name) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-sget-object "Landroid/provider/Settings;" "SECURE" "Landroid/provider/Settings$Table;")
                   "Landroid/provider/Settings$Table;" "uri" "(Ljava/lang/String;)Landroid/net/Uri;" name)))
  (:method "getString" "(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;"
      (resolver name) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "string"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;)Ljava/lang/String;"
                   (dex-sget-object "Landroid/provider/Settings;" "SECURE" "Landroid/provider/Settings$Table;")
                   name)))
  (:method "putString" "(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z"
      (resolver name value) (:public :static)
    (dex-invoke-virtual
      (dex-sget-object "Landroid/provider/Settings;" "SECURE" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V" name value)
    (java-return 1))
  (:method "getInt" "(Landroid/content/ContentResolver;Ljava/lang/String;I)I" (cr name def) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "integer"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;I)I"
                   (dex-sget-object "Landroid/provider/Settings;" "SECURE" "Landroid/provider/Settings$Table;")
                   name def)))
  (:method "getInt" "(Landroid/content/ContentResolver;Ljava/lang/String;)I" (cr name) (:public :static)
    (java-return (dex-double-to-int (dex-invoke-static "Ljava/lang/Double;" "parseDouble"
                                      "(Ljava/lang/String;)D"
                                      (dex-invoke-static "Landroid/provider/Settings;" "need"
                                        "(Landroid/provider/Settings$Table;Ljava/lang/String;)Ljava/lang/String;"
                                        (dex-sget-object "Landroid/provider/Settings;" "SECURE"
                                          "Landroid/provider/Settings$Table;") name)))))
  (:method "getLong" "(Landroid/content/ContentResolver;Ljava/lang/String;J)J" (cr name def) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "longValue"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;J)J"
                   (dex-sget-object "Landroid/provider/Settings;" "SECURE" "Landroid/provider/Settings$Table;")
                   name def)))
  (:method "getFloat" "(Landroid/content/ContentResolver;Ljava/lang/String;F)F" (cr name def)
      (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "floatValue"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;F)F"
                   (dex-sget-object "Landroid/provider/Settings;" "SECURE" "Landroid/provider/Settings$Table;")
                   name def)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-const-string "content://settings/secure")))))
(java-class "Landroid/provider/Settings$System;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/provider/Settings.java"
    :outer "Landroid/provider/Settings;")
  (:field "FONT_SCALE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "font_scale"))
  (:field "HAPTIC_FEEDBACK_ENABLED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "haptic_feedback_enabled"))
  (:field "TIME_12_24" "Ljava/lang/String;" (:public :static :final) (dex-const-string "time_12_24"))
  (:field "SCREEN_BRIGHTNESS" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "screen_brightness"))
  (:field "ACCELEROMETER_ROTATION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "accelerometer_rotation"))
  (:field "CONTENT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "RINGTONE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "ringtone"))
  (:field "NOTIFICATION_SOUND" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "notification_sound"))
  (:field "ALARM_ALERT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "alarm_alert"))
  (:field "DEFAULT_RINGTONE_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "DEFAULT_NOTIFICATION_URI" "Landroid/net/Uri;" (:public :static :final))
  (:field "DEFAULT_ALARM_ALERT_URI" "Landroid/net/Uri;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getUriFor" "(Ljava/lang/String;)Landroid/net/Uri;" (name) (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-sget-object "Landroid/provider/Settings;" "SYSTEM" "Landroid/provider/Settings$Table;")
                   "Landroid/provider/Settings$Table;" "uri" "(Ljava/lang/String;)Landroid/net/Uri;" name)))
  (:method "getString" "(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;"
      (resolver name) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "string"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;)Ljava/lang/String;"
                   (dex-sget-object "Landroid/provider/Settings;" "SYSTEM" "Landroid/provider/Settings$Table;")
                   name)))
  (:method "putString" "(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z"
      (resolver name value) (:public :static)
    (dex-invoke-virtual
      (dex-sget-object "Landroid/provider/Settings;" "SYSTEM" "Landroid/provider/Settings$Table;")
      "Landroid/provider/Settings$Table;" "put" "(Ljava/lang/String;Ljava/lang/String;)V" name value)
    (java-return 1))
  (:method "getInt" "(Landroid/content/ContentResolver;Ljava/lang/String;I)I" (cr name def) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "integer"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;I)I"
                   (dex-sget-object "Landroid/provider/Settings;" "SYSTEM" "Landroid/provider/Settings$Table;")
                   name def)))
  (:method "getInt" "(Landroid/content/ContentResolver;Ljava/lang/String;)I" (cr name) (:public :static)
    (java-return (dex-double-to-int (dex-invoke-static "Ljava/lang/Double;" "parseDouble"
                                      "(Ljava/lang/String;)D"
                                      (dex-invoke-static "Landroid/provider/Settings;" "need"
                                        "(Landroid/provider/Settings$Table;Ljava/lang/String;)Ljava/lang/String;"
                                        (dex-sget-object "Landroid/provider/Settings;" "SYSTEM"
                                          "Landroid/provider/Settings$Table;") name)))))
  (:method "getLong" "(Landroid/content/ContentResolver;Ljava/lang/String;J)J" (cr name def) (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "longValue"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;J)J"
                   (dex-sget-object "Landroid/provider/Settings;" "SYSTEM" "Landroid/provider/Settings$Table;")
                   name def)))
  (:method "getFloat" "(Landroid/content/ContentResolver;Ljava/lang/String;F)F" (cr name def)
      (:public :static)
    (java-return (dex-invoke-static "Landroid/provider/Settings;" "floatValue"
                   "(Landroid/provider/Settings$Table;Ljava/lang/String;F)F"
                   (dex-sget-object "Landroid/provider/Settings;" "SYSTEM" "Landroid/provider/Settings$Table;")
                   name def)))
  (:method "canWrite" "(Landroid/content/Context;)Z" (context) (:public :static) (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CONTENT_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-const-string "content://settings/system")))
    (dex-sput-object :self "DEFAULT_RINGTONE_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-const-string "content://settings/system/ringtone")))
    (dex-sput-object :self "DEFAULT_NOTIFICATION_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-const-string "content://settings/system/notification_sound")))
    (dex-sput-object :self "DEFAULT_ALARM_ALERT_URI" "Landroid/net/Uri;"
      (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;"
        (dex-const-string "content://settings/system/alarm_alert")))))
