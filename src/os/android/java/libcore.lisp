;;;; libcore.lisp - Java classes of libcore, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Llibcore/io/Memory;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "libcore/io/Memory.java")
  (:field "U" "Lsun/misc/Unsafe;" (:private :static :final))
  (:field "BIG" "Z" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "peekByte" "(J)B" (address) (:public :static)
    (java-return (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;"
                   "getByte" "(J)B" address)))
  (:method "pokeByte" "(JB)V" (address value) (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;" "putByte" "(JB)V"
      address value))
  (:method "peekShort" "(JZ)S" (address swap) (:public :static)
    (let ((v (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;"
               "getShort" "(J)S" address)))
      (java-return (if (dex-if-nez swap) (dex-invoke-static "Ljava/lang/Short;" "reverseBytes" "(S)S" v) v))))
  (:method "peekInt" "(JZ)I" (address swap) (:public :static)
    (let ((v (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;" "getInt"
               "(J)I" address)))
      (java-return (if (dex-if-nez swap) (dex-invoke-static "Ljava/lang/Integer;" "reverseBytes" "(I)I" v) v))))
  (:method "peekLong" "(JZ)J" (address swap) (:public :static)
    (let ((v (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;" "getLong"
               "(J)J" address)))
      (java-return (if (dex-if-nez swap) (dex-invoke-static "Ljava/lang/Long;" "reverseBytes" "(J)J" v) v))))
  (:method "pokeShort" "(JSZ)V" (address value swap) (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;" "putShort" "(JS)V"
      address (if (dex-if-nez swap) (dex-invoke-static "Ljava/lang/Short;" "reverseBytes" "(S)S" value) value)))
  (:method "pokeInt" "(JIZ)V" (address value swap) (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;" "putInt" "(JI)V"
      address (if (dex-if-nez swap)
                (dex-invoke-static "Ljava/lang/Integer;" "reverseBytes" "(I)I" value)
                value)))
  (:method "pokeLong" "(JJZ)V" (address value swap) (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;" "putLong" "(JJ)V"
      address (if (dex-if-nez swap) (dex-invoke-static "Ljava/lang/Long;" "reverseBytes" "(J)J" value) value)))
  (:method "peekByteArray" "(J[BII)V" (address dst offset count) (:public :static)
    (let* ((i 0))
      (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
        (let* ((%array-3 dst) (%index-4 (dex-add-int offset i)))
          (dex-aput-byte %array-3 %index-4
            (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;" "getByte"
              "(J)B" (dex-add-long address (dex-int-to-long i))))))))
  (:method "pokeByteArray" "(J[BII)V" (address src offset count) (:public :static)
    (let* ((i 0))
      (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
        (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;" "putByte"
          "(JB)V" (dex-add-long address (dex-int-to-long i)) (dex-aget-byte src (dex-add-int offset i))))))
  (:method "swapped" "(Ljava/nio/ByteOrder;)Z" (order) (:private :static)
    (java-return (b2i (dex-if-ne
                        (b2i (dex-if-eq order (dex-sget-object "Ljava/nio/ByteOrder;" "BIG_ENDIAN"
                                                "Ljava/nio/ByteOrder;"))) (dex-sget-boolean :self "BIG" "Z")))))
  (:method "peekShort" "([BILjava/nio/ByteOrder;)S" (src offset order) (:public :static)
    (java-return (if (dex-if-eq order (dex-sget-object "Ljava/nio/ByteOrder;" "BIG_ENDIAN"
                                        "Ljava/nio/ByteOrder;"))
                   (dex-int-to-short (dex-or-int (dex-shl-int (dex-aget-byte src offset) 8)
                                       (dex-and-int (dex-aget-byte src (dex-add-int offset 1)) 255)))
                   (dex-int-to-short (dex-or-int (dex-shl-int (dex-aget-byte src (dex-add-int offset 1)) 8)
                                       (dex-and-int (dex-aget-byte src offset) 255))))))
  (:method "peekInt" "([BILjava/nio/ByteOrder;)I" (src offset order) (:public :static)
    (let ((v 0))
      (let* ((i 0))
        (java-loop ((dex-if-lt i 4) (setq i (dex-add-int i 1)))
          (setq v (dex-or-int v (dex-shl-int
                                  (dex-and-int
                                    (dex-aget-byte src (dex-add-int offset (if (dex-if-eq order (dex-sget-object
                                                                                                  "Ljava/nio/ByteOrder;"
                                                                                                  "BIG_ENDIAN"
                                                                                                  "Ljava/nio/ByteOrder;"))
                                                                             (dex-sub-int 3 i)
                                                                             i))) 255) (dex-mul-int 8 i))))))
      (java-return v)))
  (:method "peekLong" "([BILjava/nio/ByteOrder;)J" (src offset order) (:public :static)
    (let ((v (dex-int-to-long 0)))
      (let* ((i 0))
        (java-loop ((dex-if-lt i 8) (setq i (dex-add-int i 1)))
          (setq v (dex-or-long v (dex-shl-long
                                   (dex-and-long
                                     (dex-int-to-long (dex-aget-byte src (dex-add-int offset (if (dex-if-eq
                                                                                                   order (dex-sget-object
                                                                                                           "Ljava/nio/ByteOrder;"
                                                                                                           "BIG_ENDIAN"
                                                                                                           "Ljava/nio/ByteOrder;"))
                                                                                               (dex-sub-int 7
                                                                                                 i)
                                                                                               i)))) 255)
                                   (dex-mul-int 8 i))))))
      (java-return v)))
  (:method "pokeShort" "([BISLjava/nio/ByteOrder;)V" (dst offset value order) (:public :static)
    (let* ((i 0))
      (java-loop ((dex-if-lt i 2) (setq i (dex-add-int i 1)))
        (let* ((%array-3 dst)
               (%index-4 (dex-add-int offset (if (dex-if-eq order (dex-sget-object "Ljava/nio/ByteOrder;"
                                                                    "BIG_ENDIAN" "Ljava/nio/ByteOrder;"))
                                               (dex-sub-int 1 i)
                                               i))))
          (dex-aput-byte %array-3 %index-4 (dex-int-to-byte (dex-shr-int value (dex-mul-int 8 i))))))))
  (:method "pokeInt" "([BIILjava/nio/ByteOrder;)V" (dst offset value order) (:public :static)
    (let* ((i 0))
      (java-loop ((dex-if-lt i 4) (setq i (dex-add-int i 1)))
        (let* ((%array-3 dst)
               (%index-4 (dex-add-int offset (if (dex-if-eq order (dex-sget-object "Ljava/nio/ByteOrder;"
                                                                    "BIG_ENDIAN" "Ljava/nio/ByteOrder;"))
                                               (dex-sub-int 3 i)
                                               i))))
          (dex-aput-byte %array-3 %index-4 (dex-int-to-byte (dex-shr-int value (dex-mul-int 8 i))))))))
  (:method "pokeLong" "([BIJLjava/nio/ByteOrder;)V" (dst offset value order) (:public :static)
    (let* ((i 0))
      (java-loop ((dex-if-lt i 8) (setq i (dex-add-int i 1)))
        (let* ((%array-3 dst)
               (%index-4 (dex-add-int offset (if (dex-if-eq order (dex-sget-object "Ljava/nio/ByteOrder;"
                                                                    "BIG_ENDIAN" "Ljava/nio/ByteOrder;"))
                                               (dex-sub-int 7 i)
                                               i))))
          (dex-aput-byte %array-3 %index-4
            (dex-int-to-byte (dex-long-to-int (dex-shr-long value (dex-mul-int 8 i)))))))))
  (:method "memmove" "(Ljava/lang/Object;ILjava/lang/Object;IJ)V"
      (dst-object dst-offset src-object src-offset byte-count) (:public :static)
    (let ((db (dex-int-to-long (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;")
                                 "Lsun/misc/Unsafe;" "arrayBaseOffset" "(Ljava/lang/Class;)I"
                                 (dex-invoke-virtual dst-object "Ljava/lang/Object;" "getClass"
                                   "()Ljava/lang/Class;")))))
      (let ((sb (dex-int-to-long (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;")
                                   "Lsun/misc/Unsafe;" "arrayBaseOffset" "(Ljava/lang/Class;)I"
                                   (dex-invoke-virtual src-object "Ljava/lang/Object;" "getClass"
                                     "()Ljava/lang/Class;")))))
        (dex-invoke-virtual (dex-sget-object :self "U" "Lsun/misc/Unsafe;") "Lsun/misc/Unsafe;" "copyMemory"
          "(Ljava/lang/Object;JLjava/lang/Object;JJ)V" src-object
          (dex-add-long sb (dex-int-to-long src-offset)) dst-object
          (dex-add-long db (dex-int-to-long dst-offset)) byte-count))))
  (:method "unused" "(Ljava/nio/ByteOrder;)Z" (order) (:private :static)
    (java-return (dex-invoke-static :self "swapped" "(Ljava/nio/ByteOrder;)Z" order)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-boolean :self "BIG" "Z"
      (b2i (dex-if-eq (dex-invoke-static "Ljava/nio/ByteOrder;" "nativeOrder" "()Ljava/nio/ByteOrder;")
             (dex-sget-object "Ljava/nio/ByteOrder;" "BIG_ENDIAN" "Ljava/nio/ByteOrder;"))))
    (dex-try
      (let ((f (dex-invoke-virtual (dex-const-class "Lsun/misc/Unsafe;") "Ljava/lang/Class;"
                 "getDeclaredField" "(Ljava/lang/String;)Ljava/lang/reflect/Field;"
                 (dex-const-string "theUnsafe"))))
        (dex-invoke-virtual f "Ljava/lang/reflect/Field;" "setAccessible" "(Z)V" 1)
        (dex-sput-object :self "U" "Lsun/misc/Unsafe;"
          (dex-check-cast "Lsun/misc/Unsafe;"
            (dex-invoke-virtual f "Ljava/lang/reflect/Field;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" 0))))
      (:catch ("Ljava/lang/ReflectiveOperationException;") e
        (dex-throw (java-new "Ljava/lang/ExceptionInInitializerError;" "(Ljava/lang/Throwable;)V" e))))))
