;;;; android-system.lisp - Java classes of android-system, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/system/ErrnoException;"
  (:super "Ljava/lang/Exception;" :access (:public :final) :source "android/system/ErrnoException.java")
  (:field "errno" "I" (:public :final))
  (:field "functionName" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;I)V" (function-name errno) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Exception;" "<init>" "(Ljava/lang/String;)V"
      (java-string ("Ljava/lang/String;" function-name) " failed: " ("I" errno)))
    (java-set-field "functionName" "Ljava/lang/String;" function-name)
    (java-set-field "errno" "I" errno))
  (:method "<init>" "(Ljava/lang/String;ILjava/lang/Throwable;)V" (function-name errno cause)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;I)V" function-name errno)
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause)))
(java-class "Landroid/system/Os;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/system/Os.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "stat" "(Ljava/lang/String;)Landroid/system/StructStat;" (path) (:public :static)
    (java-return (dex-invoke-static :self "stat" "(Ljava/nio/file/Path;Z)Landroid/system/StructStat;"
                   (dex-invoke-static "Ljava/nio/file/Paths;" "get"
                     "(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;" path
                     (java-array "[Ljava/lang/String;")) 1)))
  (:method "lstat" "(Ljava/lang/String;)Landroid/system/StructStat;" (path) (:public :static)
    (java-return (dex-invoke-static :self "stat" "(Ljava/nio/file/Path;Z)Landroid/system/StructStat;"
                   (dex-invoke-static "Ljava/nio/file/Paths;" "get"
                     "(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;" path
                     (java-array "[Ljava/lang/String;")) 0)))
  (:method "dup" "(Ljava/io/FileDescriptor;)Ljava/io/FileDescriptor;" (old-fd) (:public :static)
    (let ((fd (dex-invoke-static "Lsnx/android/os/Fds;" "dup" "(I)I"
                (dex-invoke-static "Lsnx/android/os/Fds;" "of" "(Ljava/io/FileDescriptor;)I" old-fd))))
      (when (dex-if-ltz fd)
        (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;I)V"
                     (dex-const-string "dup") (dex-neg-int fd))))
      (java-return (dex-invoke-static "Lsnx/android/os/Fds;" "wrap" "(I)Ljava/io/FileDescriptor;" fd))))
  (:method "lseek" "(Ljava/io/FileDescriptor;JI)J" (fd offset whence) (:public :static)
    (dex-try
      (let ((ch (dex-invoke-virtual (java-new "Ljava/io/FileInputStream;" "(Ljava/io/FileDescriptor;)V" fd)
                  "Ljava/io/FileInputStream;" "getChannel" "()Ljava/nio/channels/FileChannel;")))
        (let ((to (if (dex-if-eq whence (dex-sget "Landroid/system/OsConstants;" "SEEK_SET" "I"))
                    offset
                    (if (dex-if-eq whence (dex-sget "Landroid/system/OsConstants;" "SEEK_CUR" "I"))
                      (dex-add-long (dex-invoke-virtual ch "Ljava/nio/channels/FileChannel;" "position" "()J")
                        offset)
                      (dex-add-long (dex-invoke-virtual ch "Ljava/nio/channels/FileChannel;" "size" "()J")
                        offset)))))
          (dex-invoke-virtual ch "Ljava/nio/channels/FileChannel;" "position"
            "(J)Ljava/nio/channels/FileChannel;" to)
          (java-return to)))
      (:catch ("Ljava/io/IOException;") e
        (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;I)V"
                     (dex-const-string "lseek") (dex-sget "Landroid/system/OsConstants;" "EINVAL" "I"))))))
  (:method "fstat" "(Ljava/io/FileDescriptor;)Landroid/system/StructStat;" (fd) (:public :static)
    (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;I)V" (dex-const-string "fstat")
                 (dex-sget "Landroid/system/OsConstants;" "ENOSYS" "I"))))
  (:method "stat" "(Ljava/nio/file/Path;Z)Landroid/system/StructStat;" (p follow) (:private :static)
    (let ((o (if (dex-if-nez follow)
               (dex-new-array "[Ljava/nio/file/LinkOption;" 0)
               (java-array "[Ljava/nio/file/LinkOption;"
                 (dex-sget-object "Ljava/nio/file/LinkOption;" "NOFOLLOW_LINKS" "Ljava/nio/file/LinkOption;")))))
      (when (not (dex-if-nez (dex-invoke-static "Ljava/nio/file/Files;" "exists"
                               "(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z" p o)))
        (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;I)V"
                     (dex-const-string "stat") (dex-sget "Landroid/system/OsConstants;" "ENOENT" "I"))))
      (dex-try
        (let ((size (if (dex-if-nez (dex-invoke-static "Ljava/nio/file/Files;" "isDirectory"
                                      "(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z" p o))
                      (dex-int-to-long 4096)
                      (dex-invoke-static "Ljava/nio/file/Files;" "size" "(Ljava/nio/file/Path;)J" p))))
          (let ((mtime (dex-div-long
                         (dex-invoke-virtual
                           (dex-invoke-static "Ljava/nio/file/Files;" "getLastModifiedTime"
                             "(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Ljava/nio/file/attribute/FileTime;"
                             p o) "Ljava/nio/file/attribute/FileTime;" "toMillis" "()J")
                         (dex-int-to-long 1000))))
            (let ((mode (dex-or-int
                          (if (and
                                (dex-if-nez (dex-invoke-static "Ljava/nio/file/Files;" "isSymbolicLink"
                                              "(Ljava/nio/file/Path;)Z" p))
                                (not (dex-if-nez follow)))
                            (dex-sget "Landroid/system/OsConstants;" "S_IFLNK" "I")
                            (if (dex-if-nez (dex-invoke-static "Ljava/nio/file/Files;" "isDirectory"
                                              "(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z" p o))
                              (dex-sget "Landroid/system/OsConstants;" "S_IFDIR" "I")
                              (dex-sget "Landroid/system/OsConstants;" "S_IFREG" "I"))) 384)))
              (java-return (java-new "Landroid/system/StructStat;" "(JJIJIIJJJJJJJ)V" (dex-int-to-long 0)
                             (dex-int-to-long 0) mode (dex-int-to-long 1)
                             (dex-invoke-static "Landroid/os/Process;" "myUid" "()I")
                             (dex-invoke-static "Landroid/os/Process;" "myUid" "()I") (dex-int-to-long 0) size
                             mtime mtime mtime (dex-int-to-long 4096)
                             (dex-div-long (dex-add-long size (dex-int-to-long 511)) (dex-int-to-long 512)))))))
        (:catch ("Ljava/io/IOException;") e
          (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;ILjava/lang/Throwable;)V"
                       (dex-const-string "stat") (dex-sget "Landroid/system/OsConstants;" "EIO" "I") e))))))
  (:method "remove" "(Ljava/lang/String;)V" (path) (:public :static)
    (when (not (dex-if-nez (dex-invoke-virtual (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" path)
                             "Ljava/io/File;" "delete" "()Z")))
      (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;I)V"
                   (dex-const-string "remove") (dex-sget "Landroid/system/OsConstants;" "ENOENT" "I")))))
  (:method "rename" "(Ljava/lang/String;Ljava/lang/String;)V" (old-path new-path) (:public :static)
    (when (not (dex-if-nez (dex-invoke-virtual (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" old-path)
                             "Ljava/io/File;" "renameTo" "(Ljava/io/File;)Z"
                             (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" new-path))))
      (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;I)V"
                   (dex-const-string "rename") (dex-sget "Landroid/system/OsConstants;" "EIO" "I")))))
  (:method "mkdir" "(Ljava/lang/String;I)V" (path mode) (:public :static)
    (when (not (dex-if-nez (dex-invoke-virtual (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" path)
                             "Ljava/io/File;" "mkdir" "()Z")))
      (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;I)V"
                   (dex-const-string "mkdir") (dex-sget "Landroid/system/OsConstants;" "EEXIST" "I")))))
  (:method "symlink" "(Ljava/lang/String;Ljava/lang/String;)V" (old-path new-path) (:public :static)
    (dex-try
      (dex-invoke-static "Ljava/nio/file/Files;" "createSymbolicLink"
        "(Ljava/nio/file/Path;Ljava/nio/file/Path;[Ljava/nio/file/attribute/FileAttribute;)Ljava/nio/file/Path;"
        (dex-invoke-static "Ljava/nio/file/Paths;" "get"
          "(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;" new-path
          (java-array "[Ljava/lang/String;"))
        (dex-invoke-static "Ljava/nio/file/Paths;" "get"
          "(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;" old-path
          (java-array "[Ljava/lang/String;")) (java-array "[Ljava/nio/file/attribute/FileAttribute;"))
      (:catch ("Ljava/io/IOException;") e
        (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;ILjava/lang/Throwable;)V"
                     (dex-const-string "symlink") (dex-sget "Landroid/system/OsConstants;" "EIO" "I") e)))))
  (:method "readlink" "(Ljava/lang/String;)Ljava/lang/String;" (path) (:public :static)
    (dex-try
      (java-return (dex-invoke-interface
                     (dex-invoke-static "Ljava/nio/file/Files;" "readSymbolicLink"
                       "(Ljava/nio/file/Path;)Ljava/nio/file/Path;"
                       (dex-invoke-static "Ljava/nio/file/Paths;" "get"
                         "(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;" path
                         (java-array "[Ljava/lang/String;"))) "Ljava/nio/file/Path;" "toString"
                     "()Ljava/lang/String;"))
      (:catch ("Ljava/io/IOException;") e
        (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;ILjava/lang/Throwable;)V"
                     (dex-const-string "readlink") (dex-sget "Landroid/system/OsConstants;" "EINVAL" "I") e)))))
  (:method "access" "(Ljava/lang/String;I)Z" (path mode) (:public :static)
    (let ((f (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" path)))
      (when (not (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "exists" "()Z")))
        (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;I)V"
                     (dex-const-string "access") (dex-sget "Landroid/system/OsConstants;" "ENOENT" "I"))))
      (java-return 1)))
  (:method "chmod" "(Ljava/lang/String;I)V" (path mode) (:public :static))
  (:method "sysconf" "(I)J" (name) (:public :static)
    (when (dex-if-eq name (dex-sget "Landroid/system/OsConstants;" "_SC_PAGESIZE" "I"))
      (java-return (dex-int-to-long 4096)))
    (when (dex-if-eq name (dex-sget "Landroid/system/OsConstants;" "_SC_CLK_TCK" "I"))
      (java-return (dex-int-to-long 100)))
    (when (or
            (dex-if-eq name (dex-sget "Landroid/system/OsConstants;" "_SC_NPROCESSORS_CONF" "I"))
            (dex-if-eq name (dex-sget "Landroid/system/OsConstants;" "_SC_NPROCESSORS_ONLN" "I")))
      (java-return (dex-int-to-long (dex-invoke-virtual
                                      (dex-invoke-static "Ljava/lang/Runtime;" "getRuntime"
                                        "()Ljava/lang/Runtime;") "Ljava/lang/Runtime;" "availableProcessors"
                                      "()I"))))
    (java-return (dex-int-to-long -1)))
  (:method "getpid" "()I" () (:public :static)
    (java-return (dex-invoke-static "Landroid/os/Process;" "myPid" "()I")))
  (:method "gettid" "()I" () (:public :static)
    (java-return (dex-invoke-static "Landroid/os/Process;" "myTid" "()I")))
  (:method "getuid" "()I" () (:public :static)
    (java-return (dex-invoke-static "Landroid/os/Process;" "myUid" "()I")))
  (:method "getenv" "(Ljava/lang/String;)Ljava/lang/String;" (name) (:public :static)
    (java-return (dex-invoke-static "Ljava/lang/System;" "getenv" "(Ljava/lang/String;)Ljava/lang/String;"
                   name)))
  (:method "setenv" "(Ljava/lang/String;Ljava/lang/String;Z)V" (name value overwrite) (:public :static))
  (:method "fsync" "(Ljava/io/FileDescriptor;)V" (fd) (:public :static)
    (dex-try
      (dex-invoke-virtual fd "Ljava/io/FileDescriptor;" "sync" "()V")
      (:catch ("Ljava/io/SyncFailedException;") e
        (dex-throw (java-new "Landroid/system/ErrnoException;" "(Ljava/lang/String;ILjava/lang/Throwable;)V"
                     (dex-const-string "fsync") (dex-sget "Landroid/system/OsConstants;" "EIO" "I") e)))))
  (:method "close" "(Ljava/io/FileDescriptor;)V" (fd) (:public :static)))
(java-class "Landroid/system/OsConstants;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/system/OsConstants.java")
  (:field "ENOENT" "I" (:public :static :final) 2)
  (:field "EINTR" "I" (:public :static :final) 4)
  (:field "EIO" "I" (:public :static :final) 5)
  (:field "EBADF" "I" (:public :static :final) 9)
  (:field "EAGAIN" "I" (:public :static :final) 11)
  (:field "ENOMEM" "I" (:public :static :final) 12)
  (:field "EACCES" "I" (:public :static :final) 13)
  (:field "EEXIST" "I" (:public :static :final) 17)
  (:field "ENOTDIR" "I" (:public :static :final) 20)
  (:field "EISDIR" "I" (:public :static :final) 21)
  (:field "EINVAL" "I" (:public :static :final) 22)
  (:field "ENOSPC" "I" (:public :static :final) 28)
  (:field "ESPIPE" "I" (:public :static :final) 29)
  (:field "EROFS" "I" (:public :static :final) 30)
  (:field "ENOSYS" "I" (:public :static :final) 38)
  (:field "ENOTEMPTY" "I" (:public :static :final) 39)
  (:field "O_RDONLY" "I" (:public :static :final) 0)
  (:field "O_WRONLY" "I" (:public :static :final) 1)
  (:field "O_RDWR" "I" (:public :static :final) 2)
  (:field "O_CREAT" "I" (:public :static :final) 64)
  (:field "O_EXCL" "I" (:public :static :final) 128)
  (:field "O_TRUNC" "I" (:public :static :final) 512)
  (:field "O_APPEND" "I" (:public :static :final) 1024)
  (:field "SEEK_SET" "I" (:public :static :final) 0)
  (:field "SEEK_CUR" "I" (:public :static :final) 1)
  (:field "SEEK_END" "I" (:public :static :final) 2)
  (:field "AF_UNSPEC" "I" (:public :static :final) 0)
  (:field "AF_UNIX" "I" (:public :static :final) 1)
  (:field "AF_INET" "I" (:public :static :final) 2)
  (:field "AF_INET6" "I" (:public :static :final) 10)
  (:field "S_IFMT" "I" (:public :static :final) 61440)
  (:field "S_IFREG" "I" (:public :static :final) 32768)
  (:field "S_IFDIR" "I" (:public :static :final) 16384)
  (:field "S_IFLNK" "I" (:public :static :final) 40960)
  (:field "S_IRWXU" "I" (:public :static :final) 448)
  (:field "S_IRUSR" "I" (:public :static :final) 256)
  (:field "S_IWUSR" "I" (:public :static :final) 128)
  (:field "S_IXUSR" "I" (:public :static :final) 64)
  (:field "F_OK" "I" (:public :static :final) 0)
  (:field "R_OK" "I" (:public :static :final) 4)
  (:field "W_OK" "I" (:public :static :final) 2)
  (:field "X_OK" "I" (:public :static :final) 1)
  (:field "_SC_PAGESIZE" "I" (:public :static :final) 39)
  (:field "_SC_PAGE_SIZE" "I" (:public :static :final) 39)
  (:field "_SC_CLK_TCK" "I" (:public :static :final) 2)
  (:field "_SC_NPROCESSORS_CONF" "I" (:public :static :final) 83)
  (:field "_SC_NPROCESSORS_ONLN" "I" (:public :static :final) 84)
  (:field "PROT_READ" "I" (:public :static :final) 1)
  (:field "PROT_WRITE" "I" (:public :static :final) 2)
  (:field "PROT_EXEC" "I" (:public :static :final) 4)
  (:field "MAP_SHARED" "I" (:public :static :final) 1)
  (:field "MAP_PRIVATE" "I" (:public :static :final) 2)
  (:field "SIGKILL" "I" (:public :static :final) 9)
  (:field "SIGTERM" "I" (:public :static :final) 15)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "S_ISDIR" "(I)Z" (mode) (:public :static)
    (java-return (b2i (dex-if-eq (dex-and-int mode (dex-sget :self "S_IFMT" "I"))
                        (dex-sget :self "S_IFDIR" "I")))))
  (:method "S_ISREG" "(I)Z" (mode) (:public :static)
    (java-return (b2i (dex-if-eq (dex-and-int mode (dex-sget :self "S_IFMT" "I"))
                        (dex-sget :self "S_IFREG" "I")))))
  (:method "S_ISLNK" "(I)Z" (mode) (:public :static)
    (java-return (b2i (dex-if-eq (dex-and-int mode (dex-sget :self "S_IFMT" "I"))
                        (dex-sget :self "S_IFLNK" "I")))))
  (:method "errnoName" "(I)Ljava/lang/String;" (errno) (:public :static)
    (java-return (java-string "E" ("I" errno)))))
(java-class "Landroid/system/StructStat;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/system/StructStat.java")
  (:field "st_dev" "J" (:public :final))
  (:field "st_ino" "J" (:public :final))
  (:field "st_nlink" "J" (:public :final))
  (:field "st_rdev" "J" (:public :final))
  (:field "st_size" "J" (:public :final))
  (:field "st_blksize" "J" (:public :final))
  (:field "st_blocks" "J" (:public :final))
  (:field "st_atime" "J" (:public :final))
  (:field "st_mtime" "J" (:public :final))
  (:field "st_ctime" "J" (:public :final))
  (:field "st_mode" "I" (:public :final))
  (:field "st_uid" "I" (:public :final))
  (:field "st_gid" "I" (:public :final))
  (:field "st_atim" "Landroid/system/StructTimespec;" (:public :final))
  (:field "st_mtim" "Landroid/system/StructTimespec;" (:public :final))
  (:field "st_ctim" "Landroid/system/StructTimespec;" (:public :final))
  (:method "<init>" "(JJIJIIJJJJJJJ)V"
      (st_dev st_ino st_mode st_nlink st_uid st_gid st_rdev st_size st_atime st_mtime st_ctime st_blksize
        st_blocks) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "st_dev" "J" st_dev)
    (java-set-field "st_ino" "J" st_ino)
    (java-set-field "st_mode" "I" st_mode)
    (java-set-field "st_nlink" "J" st_nlink)
    (java-set-field "st_uid" "I" st_uid)
    (java-set-field "st_gid" "I" st_gid)
    (java-set-field "st_rdev" "J" st_rdev)
    (java-set-field "st_size" "J" st_size)
    (java-set-field "st_atime" "J" st_atime)
    (java-set-field "st_mtime" "J" st_mtime)
    (java-set-field "st_ctime" "J" st_ctime)
    (java-set-field "st_blksize" "J" st_blksize)
    (java-set-field "st_blocks" "J" st_blocks)
    (java-set-field "st_atim" "Landroid/system/StructTimespec;"
      (java-new "Landroid/system/StructTimespec;" "(JJ)V" st_atime (dex-int-to-long 0)))
    (java-set-field "st_mtim" "Landroid/system/StructTimespec;"
      (java-new "Landroid/system/StructTimespec;" "(JJ)V" st_mtime (dex-int-to-long 0)))
    (java-set-field "st_ctim" "Landroid/system/StructTimespec;"
      (java-new "Landroid/system/StructTimespec;" "(JJ)V" st_ctime (dex-int-to-long 0)))))
(java-class "Landroid/system/StructTimespec;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/system/StructTimespec.java")
  (:field "tv_sec" "J" (:public :final))
  (:field "tv_nsec" "J" (:public :final))
  (:method "<init>" "(JJ)V" (tv_sec tv_nsec) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "tv_sec" "J" tv_sec)
    (java-set-field "tv_nsec" "J" tv_nsec)))
