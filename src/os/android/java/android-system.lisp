;;;; android-system.lisp - Java classes of android-system, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("android/os/" "Process")
  ("android/system/" "ErrnoException" "Os" "OsConstants" "StructStat" "StructTimespec")
  ("java/io/" "File" "FileDescriptor" "IOException")
  ("java/lang/" "Exception" "Object" "Runtime" "String" "System" "Throwable")
  ("java/nio/channels/" "FileChannel")
  ("java/nio/file/" "Files" "LinkOption" "Path" "Paths")
  ("java/nio/file/attribute/" "FileAttribute" "FileTime")
  ("snx/android/os/" "Fds"))
(java-class "~ErrnoException;"
  (:super "~Exception;" :access (:public :final) :source t)
  (:field "errno" "I" (:public :final))
  (:field "functionName" "~String;" (:private :final))
  (:method "<init>" "(~String;I)V" (function-name errno) (:public :constructor)
    (dex-invoke-direct this "~Exception;" "<init>" "(~String;)V"
      (java-string ("~String;" function-name) " failed: " ("I" errno)))
    (java-set-field "functionName" function-name)
    (java-set-field "errno" errno))
  (:method "<init>" "(~String;I~Throwable;)V" (function-name errno cause) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(~String;I)V" function-name errno)
    (dex-invoke-virtual this :self "initCause" "(~Throwable;)~Throwable;" cause)))
(java-class "~Os;"
  (:super "~Object;" :access (:public :final) :source t)
  (:super-init "()V" () (:private :constructor))
  (:method "stat" "(~String;)~StructStat;" (path) (:public :static)
    (java-return (dex-invoke-static :self "stat" "(~Path;Z)~StructStat;"
                   (dex-invoke-static "~Paths;" "get" "(~String;[~String;)~Path;" path
                     (java-array "[~String;")) 1)))
  (:method "lstat" "(~String;)~StructStat;" (path) (:public :static)
    (java-return (dex-invoke-static :self "stat" "(~Path;Z)~StructStat;"
                   (dex-invoke-static "~Paths;" "get" "(~String;[~String;)~Path;" path
                     (java-array "[~String;")) 0)))
  (:method "dup" "(~FileDescriptor;)~FileDescriptor;" (old-fd) (:public :static)
    (let ((fd (dex-invoke-static "~Fds;" "dup" "(I)I"
                (dex-invoke-static "~Fds;" "of" "(~FileDescriptor;)I" old-fd))))
      (when (dex-if-ltz fd)
        (dex-throw (java-new "~ErrnoException;" "(~String;I)V" (dex-const-string "dup") (dex-neg-int fd))))
      (java-return (dex-invoke-static "~Fds;" "wrap" "(I)~FileDescriptor;" fd))))
  (:method "lseek" "(~FileDescriptor;JI)J" (fd offset whence) (:public :static)
    (dex-try
      (let ((ch (dex-invoke-virtual (java-new "Ljava/io/FileInputStream;" "(~FileDescriptor;)V" fd)
                  "Ljava/io/FileInputStream;" "getChannel" "()~FileChannel;")))
        (let ((to (if (dex-if-eq whence (dex-sget "~OsConstants;" "SEEK_SET" "I"))
                    offset
                    (if (dex-if-eq whence (dex-sget "~OsConstants;" "SEEK_CUR" "I"))
                      (dex-add-long (dex-invoke-virtual ch "~FileChannel;" "position" "()J") offset)
                      (dex-add-long (dex-invoke-virtual ch "~FileChannel;" "size" "()J") offset)))))
          (dex-invoke-virtual ch "~FileChannel;" "position" "(J)~FileChannel;" to)
          (java-return to)))
      (:catch ("~IOException;") e
        (dex-throw (java-new "~ErrnoException;" "(~String;I)V" (dex-const-string "lseek")
                     (dex-sget "~OsConstants;" "EINVAL" "I"))))))
  (:method "fstat" "(~FileDescriptor;)~StructStat;" (fd) (:public :static)
    (dex-throw (java-new "~ErrnoException;" "(~String;I)V" (dex-const-string "fstat")
                 (dex-sget "~OsConstants;" "ENOSYS" "I"))))
  (:method "stat" "(~Path;Z)~StructStat;" (p follow) (:private :static)
    (let ((o (if (dex-if-nez follow)
               (dex-new-array "[~LinkOption;" 0)
               (java-array "[~LinkOption;" (dex-sget-object "~LinkOption;" "NOFOLLOW_LINKS" "~LinkOption;")))))
      (when (not (dex-if-nez (dex-invoke-static "~Files;" "exists" "(~Path;[~LinkOption;)Z" p o)))
        (dex-throw (java-new "~ErrnoException;" "(~String;I)V" (dex-const-string "stat")
                     (dex-sget "~OsConstants;" "ENOENT" "I"))))
      (dex-try
        (let ((size (if (dex-if-nez (dex-invoke-static "~Files;" "isDirectory" "(~Path;[~LinkOption;)Z" p o))
                      (dex-int-to-long 4096)
                      (dex-invoke-static "~Files;" "size" "(~Path;)J" p))))
          (let ((mtime (dex-div-long
                         (dex-invoke-virtual
                           (dex-invoke-static "~Files;" "getLastModifiedTime"
                             "(~Path;[~LinkOption;)~FileTime;" p o) "~FileTime;" "toMillis" "()J")
                         (dex-int-to-long 1000))))
            (let ((mode (dex-or-int
                          (if (and
                                (dex-if-nez (dex-invoke-static "~Files;" "isSymbolicLink" "(~Path;)Z" p))
                                (not (dex-if-nez follow)))
                            (dex-sget "~OsConstants;" "S_IFLNK" "I")
                            (if (dex-if-nez (dex-invoke-static "~Files;" "isDirectory"
                                              "(~Path;[~LinkOption;)Z" p o))
                              (dex-sget "~OsConstants;" "S_IFDIR" "I")
                              (dex-sget "~OsConstants;" "S_IFREG" "I"))) 384)))
              (java-return (java-new "~StructStat;" "(JJIJIIJJJJJJJ)V" (dex-int-to-long 0) (dex-int-to-long 0)
                             mode (dex-int-to-long 1) (dex-invoke-static "~Process;" "myUid" "()I")
                             (dex-invoke-static "~Process;" "myUid" "()I") (dex-int-to-long 0) size mtime
                             mtime mtime (dex-int-to-long 4096)
                             (dex-div-long (dex-add-long size (dex-int-to-long 511)) (dex-int-to-long 512)))))))
        (:catch ("~IOException;") e
          (dex-throw (java-new "~ErrnoException;" "(~String;I~Throwable;)V" (dex-const-string "stat")
                       (dex-sget "~OsConstants;" "EIO" "I") e))))))
  (:method "remove" "(~String;)V" (path) (:public :static)
    (when (not (dex-if-nez (dex-invoke-virtual (java-new "~File;" "(~String;)V" path) "~File;" "delete" "()Z")))
      (dex-throw (java-new "~ErrnoException;" "(~String;I)V" (dex-const-string "remove")
                   (dex-sget "~OsConstants;" "ENOENT" "I")))))
  (:method "rename" "(~String;~String;)V" (old-path new-path) (:public :static)
    (when (not (dex-if-nez (dex-invoke-virtual (java-new "~File;" "(~String;)V" old-path) "~File;" "renameTo"
                             "(~File;)Z" (java-new "~File;" "(~String;)V" new-path))))
      (dex-throw (java-new "~ErrnoException;" "(~String;I)V" (dex-const-string "rename")
                   (dex-sget "~OsConstants;" "EIO" "I")))))
  (:method "mkdir" "(~String;I)V" (path mode) (:public :static)
    (when (not (dex-if-nez (dex-invoke-virtual (java-new "~File;" "(~String;)V" path) "~File;" "mkdir" "()Z")))
      (dex-throw (java-new "~ErrnoException;" "(~String;I)V" (dex-const-string "mkdir")
                   (dex-sget "~OsConstants;" "EEXIST" "I")))))
  (:method "symlink" "(~String;~String;)V" (old-path new-path) (:public :static)
    (dex-try
      (dex-invoke-static "~Files;" "createSymbolicLink" "(~Path;~Path;[~FileAttribute;)~Path;"
        (dex-invoke-static "~Paths;" "get" "(~String;[~String;)~Path;" new-path (java-array "[~String;"))
        (dex-invoke-static "~Paths;" "get" "(~String;[~String;)~Path;" old-path (java-array "[~String;"))
        (java-array "[~FileAttribute;"))
      (:catch ("~IOException;") e
        (dex-throw (java-new "~ErrnoException;" "(~String;I~Throwable;)V" (dex-const-string "symlink")
                     (dex-sget "~OsConstants;" "EIO" "I") e)))))
  (:method "readlink" "(~String;)~String;" (path) (:public :static)
    (dex-try
      (java-return (dex-invoke-interface
                     (dex-invoke-static "~Files;" "readSymbolicLink" "(~Path;)~Path;"
                       (dex-invoke-static "~Paths;" "get" "(~String;[~String;)~Path;" path
                         (java-array "[~String;"))) "~Path;" "toString" "()~String;"))
      (:catch ("~IOException;") e
        (dex-throw (java-new "~ErrnoException;" "(~String;I~Throwable;)V" (dex-const-string "readlink")
                     (dex-sget "~OsConstants;" "EINVAL" "I") e)))))
  (:method "access" "(~String;I)Z" (path mode) (:public :static)
    (let ((f (java-new "~File;" "(~String;)V" path)))
      (when (not (dex-if-nez (dex-invoke-virtual f "~File;" "exists" "()Z")))
        (dex-throw (java-new "~ErrnoException;" "(~String;I)V" (dex-const-string "access")
                     (dex-sget "~OsConstants;" "ENOENT" "I"))))
      (java-return 1)))
  (:method "chmod" "(~String;I)V" (path mode) (:public :static))
  (:method "sysconf" "(I)J" (name) (:public :static)
    (when (dex-if-eq name (dex-sget "~OsConstants;" "_SC_PAGESIZE" "I")) (java-return (dex-int-to-long 4096)))
    (when (dex-if-eq name (dex-sget "~OsConstants;" "_SC_CLK_TCK" "I")) (java-return (dex-int-to-long 100)))
    (when (or
            (dex-if-eq name (dex-sget "~OsConstants;" "_SC_NPROCESSORS_CONF" "I"))
            (dex-if-eq name (dex-sget "~OsConstants;" "_SC_NPROCESSORS_ONLN" "I")))
      (java-return (dex-int-to-long (dex-invoke-virtual
                                      (dex-invoke-static "~Runtime;" "getRuntime" "()~Runtime;") "~Runtime;"
                                      "availableProcessors" "()I"))))
    (java-return (dex-int-to-long -1)))
  (:method "getpid" "()I" () (:public :static) (java-return (dex-invoke-static "~Process;" "myPid" "()I")))
  (:method "gettid" "()I" () (:public :static) (java-return (dex-invoke-static "~Process;" "myTid" "()I")))
  (:method "getuid" "()I" () (:public :static) (java-return (dex-invoke-static "~Process;" "myUid" "()I")))
  (:method "getenv" "(~String;)~String;" (name) (:public :static)
    (java-return (dex-invoke-static "~System;" "getenv" "(~String;)~String;" name)))
  (:method "setenv" "(~String;~String;Z)V" (name value overwrite) (:public :static))
  (:method "fsync" "(~FileDescriptor;)V" (fd) (:public :static)
    (dex-try
      (dex-invoke-virtual fd "~FileDescriptor;" "sync" "()V")
      (:catch ("Ljava/io/SyncFailedException;") e
        (dex-throw (java-new "~ErrnoException;" "(~String;I~Throwable;)V" (dex-const-string "fsync")
                     (dex-sget "~OsConstants;" "EIO" "I") e)))))
  (:method "close" "(~FileDescriptor;)V" (fd) (:public :static)))
(java-class "~OsConstants;"
  (:super "~Object;" :access (:public :final) :source t)
  (:consts ("ENOENT" 2) ("EINTR" 4) ("EIO" 5) ("EBADF" 9) ("EAGAIN" 11) ("ENOMEM" 12) ("EACCES" 13)
    ("EEXIST" 17) ("ENOTDIR" 20) ("EISDIR" 21) ("EINVAL" 22) ("ENOSPC" 28) ("ESPIPE" 29) ("EROFS" 30)
    ("ENOSYS" 38) ("ENOTEMPTY" 39) ("O_RDONLY" 0) ("O_WRONLY" 1) ("O_RDWR" 2) ("O_CREAT" 64) ("O_EXCL" 128)
    ("O_TRUNC" 512) ("O_APPEND" 1024) ("SEEK_SET" 0) ("SEEK_CUR" 1) ("SEEK_END" 2) ("AF_UNSPEC" 0)
    ("AF_UNIX" 1) ("AF_INET" 2) ("AF_INET6" 10) ("S_IFMT" 61440) ("S_IFREG" 32768) ("S_IFDIR" 16384)
    ("S_IFLNK" 40960) ("S_IRWXU" 448) ("S_IRUSR" 256) ("S_IWUSR" 128) ("S_IXUSR" 64) ("F_OK" 0) ("R_OK" 4)
    ("W_OK" 2) ("X_OK" 1) ("_SC_PAGESIZE" 39) ("_SC_PAGE_SIZE" 39) ("_SC_CLK_TCK" 2)
    ("_SC_NPROCESSORS_CONF" 83) ("_SC_NPROCESSORS_ONLN" 84) ("PROT_READ" 1) ("PROT_WRITE" 2) ("PROT_EXEC" 4)
    ("MAP_SHARED" 1) ("MAP_PRIVATE" 2) ("SIGKILL" 9) ("SIGTERM" 15))
  (:super-init "()V" ())
  (:method "S_ISDIR" "(I)Z" (mode) (:public :static)
    (java-return (b2i (dex-if-eq (dex-and-int mode (java-sget "S_IFMT")) (java-sget "S_IFDIR")))))
  (:method "S_ISREG" "(I)Z" (mode) (:public :static)
    (java-return (b2i (dex-if-eq (dex-and-int mode (java-sget "S_IFMT")) (java-sget "S_IFREG")))))
  (:method "S_ISLNK" "(I)Z" (mode) (:public :static)
    (java-return (b2i (dex-if-eq (dex-and-int mode (java-sget "S_IFMT")) (java-sget "S_IFLNK")))))
  (:method "errnoName" "(I)~String;" (errno) (:public :static) (java-return (java-string "E" ("I" errno)))))
(java-class "~StructStat;"
  (:super "~Object;" :access (:public :final) :source t)
  (:fields "J" (:public :final) "st_dev" "st_ino" "st_nlink" "st_rdev" "st_size" "st_blksize" "st_blocks"
    "st_atime" "st_mtime" "st_ctime")
  (:fields "I" (:public :final) "st_mode" "st_uid" "st_gid")
  (:fields "~StructTimespec;" (:public :final) "st_atim" "st_mtim" "st_ctim")
  (:method "<init>" "(JJIJIIJJJJJJJ)V"
      (st_dev st_ino st_mode st_nlink st_uid st_gid st_rdev st_size st_atime st_mtime st_ctime st_blksize
        st_blocks) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "st_dev" st_dev)
    (java-set-field "st_ino" st_ino)
    (java-set-field "st_mode" st_mode)
    (java-set-field "st_nlink" st_nlink)
    (java-set-field "st_uid" st_uid)
    (java-set-field "st_gid" st_gid)
    (java-set-field "st_rdev" st_rdev)
    (java-set-field "st_size" st_size)
    (java-set-field "st_atime" st_atime)
    (java-set-field "st_mtime" st_mtime)
    (java-set-field "st_ctime" st_ctime)
    (java-set-field "st_blksize" st_blksize)
    (java-set-field "st_blocks" st_blocks)
    (java-set-field "st_atim" (java-new "~StructTimespec;" "(JJ)V" st_atime (dex-int-to-long 0)))
    (java-set-field "st_mtim" (java-new "~StructTimespec;" "(JJ)V" st_mtime (dex-int-to-long 0)))
    (java-set-field "st_ctim" (java-new "~StructTimespec;" "(JJ)V" st_ctime (dex-int-to-long 0)))))
(java-class "~StructTimespec;"
  (:super "~Object;" :access (:public :final) :source t)
  (:fields "J" (:public :final) "tv_sec" "tv_nsec")
  (:method "<init>" "(JJ)V" (tv_sec tv_nsec) (:public :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "tv_sec" tv_sec)
    (java-set-field "tv_nsec" tv_nsec)))
