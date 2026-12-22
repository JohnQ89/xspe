;;;; android-os.lisp - Java classes of android-os, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/os/AsyncTask;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/os/AsyncTask.java")
  (:field "THREAD_POOL_EXECUTOR" "Ljava/util/concurrent/Executor;" (:public :static :final))
  (:field "SERIAL_EXECUTOR" "Ljava/util/concurrent/Executor;" (:public :static :final))
  (:field "main" "Landroid/os/Handler;" (:private :static :final))
  (:field "status" "Landroid/os/AsyncTask$Status;" (:private :volatile))
  (:field "cancelled" "Ljava/util/concurrent/atomic/AtomicBoolean;" (:private :final))
  (:field "future" "Ljava/util/concurrent/FutureTask;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "status" "Landroid/os/AsyncTask$Status;"
      (dex-sget-object "Landroid/os/AsyncTask$Status;" "PENDING" "Landroid/os/AsyncTask$Status;"))
    (java-set-field "cancelled" "Ljava/util/concurrent/atomic/AtomicBoolean;"
      (java-new "Ljava/util/concurrent/atomic/AtomicBoolean;" "()V")))
  (:method "doInBackground" "([Ljava/lang/Object;)Ljava/lang/Object;" (params) (:protected :abstract :varargs))
  (:method "onPreExecute" "()V" () (:protected))
  (:method "onPostExecute" "(Ljava/lang/Object;)V" (result) (:protected))
  (:method "onProgressUpdate" "([Ljava/lang/Object;)V" (values) (:protected :varargs))
  (:method "onCancelled" "(Ljava/lang/Object;)V" (result) (:protected)
    (dex-invoke-virtual this :self "onCancelled" "()V"))
  (:method "onCancelled" "()V" () (:protected))
  (:method "getStatus" "()Landroid/os/AsyncTask$Status;" () (:public :final)
    (java-return (java-field "status" "Landroid/os/AsyncTask$Status;")))
  (:method "isCancelled" "()Z" () (:public :final)
    (java-return (dex-invoke-virtual (java-field "cancelled" "Ljava/util/concurrent/atomic/AtomicBoolean;")
                   "Ljava/util/concurrent/atomic/AtomicBoolean;" "get" "()Z")))
  (:method "cancel" "(Z)Z" (may-interrupt-if-running) (:public :final)
    (dex-invoke-virtual (java-field "cancelled" "Ljava/util/concurrent/atomic/AtomicBoolean;")
      "Ljava/util/concurrent/atomic/AtomicBoolean;" "set" "(Z)V" 1)
    (java-return (b2i (and
                        (dex-if-nez (java-field "future" "Ljava/util/concurrent/FutureTask;"))
                        (dex-if-nez (dex-invoke-virtual
                                      (java-field "future" "Ljava/util/concurrent/FutureTask;")
                                      "Ljava/util/concurrent/FutureTask;" "cancel" "(Z)Z"
                                      may-interrupt-if-running))))))
  (:method "get" "()Ljava/lang/Object;" () (:public :final)
    (java-return (dex-invoke-virtual (java-field "future" "Ljava/util/concurrent/FutureTask;")
                   "Ljava/util/concurrent/FutureTask;" "get" "()Ljava/lang/Object;")))
  (:method "get" "(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;" (timeout unit) (:public :final)
    (java-return (dex-invoke-virtual (java-field "future" "Ljava/util/concurrent/FutureTask;")
                   "Ljava/util/concurrent/FutureTask;" "get"
                   "(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;" timeout unit)))
  (:method "execute" "([Ljava/lang/Object;)Landroid/os/AsyncTask;" (params) (:public :final :varargs)
    (java-return (dex-invoke-virtual this :self "executeOnExecutor"
                   "(Ljava/util/concurrent/Executor;[Ljava/lang/Object;)Landroid/os/AsyncTask;"
                   (dex-sget-object :self "SERIAL_EXECUTOR" "Ljava/util/concurrent/Executor;") params)))
  (:method "executeOnExecutor" "(Ljava/util/concurrent/Executor;[Ljava/lang/Object;)Landroid/os/AsyncTask;"
      (exec params) (:public :final :varargs)
    (when (dex-if-ne (java-field "status" "Landroid/os/AsyncTask$Status;")
            (dex-sget-object "Landroid/os/AsyncTask$Status;" "PENDING" "Landroid/os/AsyncTask$Status;"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (if (dex-if-eq (java-field "status" "Landroid/os/AsyncTask$Status;")
                         (dex-sget-object "Landroid/os/AsyncTask$Status;" "RUNNING"
                           "Landroid/os/AsyncTask$Status;"))
                     (dex-const-string "Cannot execute task: the task is already running.")
                     (dex-const-string
                       "Cannot execute task: the task has already been executed (a task can be executed only once)")))))
    (java-set-field "status" "Landroid/os/AsyncTask$Status;"
      (dex-sget-object "Landroid/os/AsyncTask$Status;" "RUNNING" "Landroid/os/AsyncTask$Status;"))
    (dex-invoke-virtual this :self "onPreExecute" "()V")
    (java-set-field "future" "Ljava/util/concurrent/FutureTask;"
      (java-new "Landroid/os/AsyncTask$1;" "(Landroid/os/AsyncTask;Ljava/util/concurrent/Callable;)V" this
        (dex-invoke-custom "Ljava/util/concurrent/Callable;" "call" "()Ljava/lang/Object;"
          (:invoke-direct :self "lambda$executeOnExecutor$0" "([Ljava/lang/Object;)Ljava/lang/Object;") this
          params)))
    (dex-invoke-interface exec "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (java-field "future" "Ljava/util/concurrent/FutureTask;"))
    (java-return this))
  (:method "execute" "(Ljava/lang/Runnable;)V" (runnable) (:public :static)
    (dex-invoke-interface (dex-sget-object :self "SERIAL_EXECUTOR" "Ljava/util/concurrent/Executor;")
      "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V" runnable))
  (:method "publishProgress" "([Ljava/lang/Object;)V" (values) (:protected :final :varargs)
    (when (not (dex-if-nez (dex-invoke-virtual this :self "isCancelled" "()Z")))
      (dex-invoke-virtual (dex-sget-object :self "main" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-direct :self "lambda$publishProgress$1" "([Ljava/lang/Object;)V") this values))))
  (:method "finish" "(Ljava/lang/Object;)V" (result) (:private)
    (if (dex-if-nez (dex-invoke-virtual this :self "isCancelled" "()Z"))
      (dex-invoke-virtual this :self "onCancelled" "(Ljava/lang/Object;)V" result)
      (dex-invoke-virtual this :self "onPostExecute" "(Ljava/lang/Object;)V" result))
    (java-set-field "status" "Landroid/os/AsyncTask$Status;"
      (dex-sget-object "Landroid/os/AsyncTask$Status;" "FINISHED" "Landroid/os/AsyncTask$Status;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "THREAD_POOL_EXECUTOR" "Ljava/util/concurrent/Executor;"
      (dex-invoke-static "Ljava/util/concurrent/Executors;" "newCachedThreadPool"
        "(Ljava/util/concurrent/ThreadFactory;)Ljava/util/concurrent/ExecutorService;"
        (dex-invoke-custom "Ljava/util/concurrent/ThreadFactory;" "newThread"
          "(Ljava/lang/Runnable;)Ljava/lang/Thread;"
          (:invoke-static :self "lambda$static$2" "(Ljava/lang/Runnable;)Ljava/lang/Thread;"))))
    (dex-sput-object :self "SERIAL_EXECUTOR" "Ljava/util/concurrent/Executor;"
      (dex-invoke-static "Ljava/util/concurrent/Executors;" "newSingleThreadExecutor"
        "(Ljava/util/concurrent/ThreadFactory;)Ljava/util/concurrent/ExecutorService;"
        (dex-invoke-custom "Ljava/util/concurrent/ThreadFactory;" "newThread"
          "(Ljava/lang/Runnable;)Ljava/lang/Thread;"
          (:invoke-static :self "lambda$static$3" "(Ljava/lang/Runnable;)Ljava/lang/Thread;"))))
    (dex-sput-object :self "main" "Landroid/os/Handler;"
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
  (:method "lambda$executeOnExecutor$0" "([Ljava/lang/Object;)Ljava/lang/Object;" (params)
      (:private :synthetic)
    (java-return (dex-invoke-virtual this :self "doInBackground" "([Ljava/lang/Object;)Ljava/lang/Object;"
                   params)))
  (:method "lambda$publishProgress$1" "([Ljava/lang/Object;)V" (values) (:private :synthetic)
    (dex-invoke-virtual this :self "onProgressUpdate" "([Ljava/lang/Object;)V" values))
  (:method "lambda$static$2" "(Ljava/lang/Runnable;)Ljava/lang/Thread;" (r) (:private :static :synthetic)
    (let ((t% (java-new "Ljava/lang/Thread;" "(Ljava/lang/Runnable;Ljava/lang/String;)V" r
                (dex-const-string "AsyncTask"))))
      (dex-invoke-virtual t% "Ljava/lang/Thread;" "setDaemon" "(Z)V" 1)
      (java-return t%)))
  (:method "lambda$static$3" "(Ljava/lang/Runnable;)Ljava/lang/Thread;" (r) (:private :static :synthetic)
    (let ((t% (java-new "Ljava/lang/Thread;" "(Ljava/lang/Runnable;Ljava/lang/String;)V" r
                (dex-const-string "AsyncTask #1"))))
      (dex-invoke-virtual t% "Ljava/lang/Thread;" "setDaemon" "(Z)V" 1)
      (java-return t%))))
(java-class "Landroid/os/AsyncTask$Status;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/os/AsyncTask.java"
    :outer "Landroid/os/AsyncTask;")
  (:field "PENDING" "Landroid/os/AsyncTask$Status;" (:public :static :final :enum))
  (:field "RUNNING" "Landroid/os/AsyncTask$Status;" (:public :static :final :enum))
  (:field "FINISHED" "Landroid/os/AsyncTask$Status;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/os/AsyncTask$Status;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/os/AsyncTask$Status;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/os/AsyncTask$Status;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/os/AsyncTask$Status;")
        "[Landroid/os/AsyncTask$Status;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/os/AsyncTask$Status;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "PENDING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "PENDING") 0))
    (dex-sput-object :self "RUNNING"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "RUNNING") 1))
    (dex-sput-object :self "FINISHED"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "FINISHED") 2))
    (let ((%values (dex-new-array "[Landroid/os/AsyncTask$Status;" 3)))
      (dex-aput-object %values 0 (dex-sget-object :self "PENDING" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "RUNNING" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "FINISHED" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/os/AsyncTask$Status;" %values))))
(java-class "Landroid/os/AsyncTask$1;"
  (:super "Ljava/util/concurrent/FutureTask;" :source "android/os/AsyncTask.java")
  (:field "this$0" "Landroid/os/AsyncTask;" (:final :synthetic))
  (:method "<init>" "(Landroid/os/AsyncTask;Ljava/util/concurrent/Callable;)V" (%outer arg0) (:constructor)
    (java-set-field "this$0" "Landroid/os/AsyncTask;" %outer)
    (dex-invoke-direct this "Ljava/util/concurrent/FutureTask;" "<init>" "(Ljava/util/concurrent/Callable;)V"
      arg0))
  (:method "done" "()V" () (:protected)
    (let ((result 0))
      (dex-try
        (setq result (dex-invoke-virtual this :self "get" "()Ljava/lang/Object;"))
        (:catch ("Ljava/lang/Exception;") ignored))
      (let ((r result))
        (dex-invoke-virtual (dex-sget-object "Landroid/os/AsyncTask;" "main" "Landroid/os/Handler;")
          "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-direct :self "lambda$done$0" "(Ljava/lang/Object;)V") this r)))))
  (:method "lambda$done$0" "(Ljava/lang/Object;)V" (r) (:private :synthetic)
    (dex-invoke-direct (java-field "this$0" "Landroid/os/AsyncTask;") "Landroid/os/AsyncTask;" "finish"
      "(Ljava/lang/Object;)V" r)))
(java-class "Landroid/os/BadParcelableException;"
  (:super "Landroid/util/AndroidRuntimeException;" :access (:public)
    :source "android/os/BadParcelableException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidRuntimeException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidRuntimeException;" "<init>" "(Ljava/lang/String;)V" message))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (message cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidRuntimeException;" "<init>" "(Ljava/lang/String;)V" message)
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause))
  (:method "<init>" "(Ljava/lang/Exception;)V" (cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidRuntimeException;" "<init>" "(Ljava/lang/String;)V"
      (if (dex-if-nez cause)
        (dex-invoke-virtual cause "Ljava/lang/Exception;" "toString" "()Ljava/lang/String;")
        0))
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause)))
(java-class "Landroid/os/BaseBundle;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/BaseBundle.java")
  (:field "map" "Ljava/util/LinkedHashMap;" (:final))
  (:field "classLoader" "Ljava/lang/ClassLoader;")
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "map" "Ljava/util/LinkedHashMap;" (java-new "Ljava/util/LinkedHashMap;" "()V")))
  (:method "<init>" "(I)V" (capacity) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "map" "Ljava/util/LinkedHashMap;"
      (java-new "Ljava/util/LinkedHashMap;" "(I)V"
        (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" capacity 1))))
  (:method "<init>" "(Landroid/os/BaseBundle;)V" (b) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "map" "Ljava/util/LinkedHashMap;"
      (java-new "Ljava/util/LinkedHashMap;" "(Ljava/util/Map;)V"
        (dex-iget-object b :self "map" "Ljava/util/LinkedHashMap;")))
    (java-set-field "classLoader" "Ljava/lang/ClassLoader;"
      (dex-iget-object b :self "classLoader" "Ljava/lang/ClassLoader;")))
  (:method "size" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                   "Ljava/util/LinkedHashMap;" "size" "()I")))
  (:method "isEmpty" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                   "Ljava/util/LinkedHashMap;" "isEmpty" "()Z")))
  (:method "clear" "()V" () (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "clear"
      "()V"))
  (:method "containsKey" "(Ljava/lang/String;)Z" (key) (:public)
    (java-return (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                   "Ljava/util/LinkedHashMap;" "containsKey" "(Ljava/lang/Object;)Z" key)))
  (:method "get" "(Ljava/lang/String;)Ljava/lang/Object;" (key) (:public)
    (java-return (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                   "Ljava/util/LinkedHashMap;" "get" "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
  (:method "remove" "(Ljava/lang/String;)V" (key) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "remove"
      "(Ljava/lang/Object;)Ljava/lang/Object;" key))
  (:method "keySet" "()Ljava/util/Set;" () (:public)
    (java-return (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;")
                   "Ljava/util/LinkedHashMap;" "keySet" "()Ljava/util/Set;")))
  (:method "putAll" "(Landroid/os/PersistableBundle;)V" (bundle) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "putAll"
      "(Ljava/util/Map;)V" (dex-iget-object bundle :self "map" "Ljava/util/LinkedHashMap;")))
  (:method "typed" "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" (key type) ()
    (let ((o (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;"
               "get" "(Ljava/lang/Object;)Ljava/lang/Object;" key)))
      (java-return (if (dex-if-nez (dex-invoke-virtual type "Ljava/lang/Class;" "isInstance"
                                     "(Ljava/lang/Object;)Z" o))
                     o
                     0))))
  (:method "putBoolean" "(Ljava/lang/String;Z)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" value)))
  (:method "putByte" "(Ljava/lang/String;B)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Byte;" "valueOf" "(B)Ljava/lang/Byte;" value)))
  (:method "putChar" "(Ljava/lang/String;C)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Character;" "valueOf" "(C)Ljava/lang/Character;" value)))
  (:method "putShort" "(Ljava/lang/String;S)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Short;" "valueOf" "(S)Ljava/lang/Short;" value)))
  (:method "putInt" "(Ljava/lang/String;I)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value)))
  (:method "putLong" "(Ljava/lang/String;J)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value)))
  (:method "putFloat" "(Ljava/lang/String;F)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;" value)))
  (:method "putDouble" "(Ljava/lang/String;D)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key
      (dex-invoke-static "Ljava/lang/Double;" "valueOf" "(D)Ljava/lang/Double;" value)))
  (:method "putString" "(Ljava/lang/String;Ljava/lang/String;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putCharSequence" "(Ljava/lang/String;Ljava/lang/CharSequence;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putBooleanArray" "(Ljava/lang/String;[Z)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putIntArray" "(Ljava/lang/String;[I)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putLongArray" "(Ljava/lang/String;[J)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putDoubleArray" "(Ljava/lang/String;[D)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putStringArray" "(Ljava/lang/String;[Ljava/lang/String;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putSerializable" "(Ljava/lang/String;Ljava/io/Serializable;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putIntegerArrayList" "(Ljava/lang/String;Ljava/util/ArrayList;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putStringArrayList" "(Ljava/lang/String;Ljava/util/ArrayList;)V" (key value) (:public)
    (dex-invoke-virtual (java-field "map" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;" "put"
      "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "getBoolean" "(Ljava/lang/String;)Z" (key) (:public)
    (java-return (dex-invoke-virtual this :self "getBoolean" "(Ljava/lang/String;Z)Z" key 0)))
  (:method "getBoolean" "(Ljava/lang/String;Z)Z" (key def) (:public)
    (let ((v (dex-check-cast "Ljava/lang/Boolean;"
               (dex-invoke-virtual this :self "typed"
                 "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                 (dex-const-class "Ljava/lang/Boolean;")))))
      (java-return (if (dex-if-nez v) (dex-invoke-virtual v "Ljava/lang/Boolean;" "booleanValue" "()Z") def))))
  (:method "getByte" "(Ljava/lang/String;)B" (key) (:public)
    (java-return (dex-invoke-virtual
                   (dex-invoke-virtual this :self "getByte" "(Ljava/lang/String;B)Ljava/lang/Byte;" key
                     (dex-int-to-byte 0)) "Ljava/lang/Byte;" "byteValue" "()B")))
  (:method "getByte" "(Ljava/lang/String;B)Ljava/lang/Byte;" (key def) (:public)
    (let ((v (dex-check-cast "Ljava/lang/Byte;"
               (dex-invoke-virtual this :self "typed"
                 "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                 (dex-const-class "Ljava/lang/Byte;")))))
      (java-return (dex-invoke-static "Ljava/lang/Byte;" "valueOf" "(B)Ljava/lang/Byte;"
                     (if (dex-if-nez v) (dex-invoke-virtual v "Ljava/lang/Byte;" "byteValue" "()B") def)))))
  (:method "getChar" "(Ljava/lang/String;)C" (key) (:public)
    (java-return (dex-invoke-virtual this :self "getChar" "(Ljava/lang/String;C)C" key (dex-int-to-char 0))))
  (:method "getChar" "(Ljava/lang/String;C)C" (key def) (:public)
    (let ((v (dex-check-cast "Ljava/lang/Character;"
               (dex-invoke-virtual this :self "typed"
                 "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                 (dex-const-class "Ljava/lang/Character;")))))
      (java-return (if (dex-if-nez v) (dex-invoke-virtual v "Ljava/lang/Character;" "charValue" "()C") def))))
  (:method "getShort" "(Ljava/lang/String;)S" (key) (:public)
    (java-return (dex-invoke-virtual this :self "getShort" "(Ljava/lang/String;S)S" key (dex-int-to-short 0))))
  (:method "getShort" "(Ljava/lang/String;S)S" (key def) (:public)
    (let ((v (dex-check-cast "Ljava/lang/Short;"
               (dex-invoke-virtual this :self "typed"
                 "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                 (dex-const-class "Ljava/lang/Short;")))))
      (java-return (if (dex-if-nez v) (dex-invoke-virtual v "Ljava/lang/Short;" "shortValue" "()S") def))))
  (:method "getInt" "(Ljava/lang/String;)I" (key) (:public)
    (java-return (dex-invoke-virtual this :self "getInt" "(Ljava/lang/String;I)I" key 0)))
  (:method "getInt" "(Ljava/lang/String;I)I" (key def) (:public)
    (let ((v (dex-check-cast "Ljava/lang/Integer;"
               (dex-invoke-virtual this :self "typed"
                 "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                 (dex-const-class "Ljava/lang/Integer;")))))
      (java-return (if (dex-if-nez v) (dex-invoke-virtual v "Ljava/lang/Integer;" "intValue" "()I") def))))
  (:method "getLong" "(Ljava/lang/String;)J" (key) (:public)
    (java-return (dex-invoke-virtual this :self "getLong" "(Ljava/lang/String;J)J" key (dex-int-to-long 0))))
  (:method "getLong" "(Ljava/lang/String;J)J" (key def) (:public)
    (let ((v (dex-check-cast "Ljava/lang/Long;"
               (dex-invoke-virtual this :self "typed"
                 "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                 (dex-const-class "Ljava/lang/Long;")))))
      (java-return (if (dex-if-nez v) (dex-invoke-virtual v "Ljava/lang/Long;" "longValue" "()J") def))))
  (:method "getFloat" "(Ljava/lang/String;)F" (key) (:public)
    (java-return (dex-invoke-virtual this :self "getFloat" "(Ljava/lang/String;F)F" key (dex-int-to-float 0))))
  (:method "getFloat" "(Ljava/lang/String;F)F" (key def) (:public)
    (let ((v (dex-check-cast "Ljava/lang/Float;"
               (dex-invoke-virtual this :self "typed"
                 "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                 (dex-const-class "Ljava/lang/Float;")))))
      (java-return (if (dex-if-nez v) (dex-invoke-virtual v "Ljava/lang/Float;" "floatValue" "()F") def))))
  (:method "getDouble" "(Ljava/lang/String;)D" (key) (:public)
    (java-return (dex-invoke-virtual this :self "getDouble" "(Ljava/lang/String;D)D" key (dex-int-to-double 0))))
  (:method "getDouble" "(Ljava/lang/String;D)D" (key def) (:public)
    (let ((v (dex-check-cast "Ljava/lang/Double;"
               (dex-invoke-virtual this :self "typed"
                 "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                 (dex-const-class "Ljava/lang/Double;")))))
      (java-return (if (dex-if-nez v) (dex-invoke-virtual v "Ljava/lang/Double;" "doubleValue" "()D") def))))
  (:method "getString" "(Ljava/lang/String;)Ljava/lang/String;" (key) (:public)
    (java-return (dex-check-cast "Ljava/lang/String;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Ljava/lang/String;")))))
  (:method "getString" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (key def) (:public)
    (let ((v (dex-invoke-virtual this :self "getString" "(Ljava/lang/String;)Ljava/lang/String;" key)))
      (java-return (if (dex-if-nez v) v def))))
  (:method "getCharSequence" "(Ljava/lang/String;)Ljava/lang/CharSequence;" (key) (:public)
    (java-return (dex-check-cast "Ljava/lang/CharSequence;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Ljava/lang/CharSequence;")))))
  (:method "getCharSequence" "(Ljava/lang/String;Ljava/lang/CharSequence;)Ljava/lang/CharSequence;" (key def)
      (:public)
    (let ((v (dex-invoke-virtual this :self "getCharSequence" "(Ljava/lang/String;)Ljava/lang/CharSequence;"
               key)))
      (java-return (if (dex-if-nez v) v def))))
  (:method "getBooleanArray" "(Ljava/lang/String;)[Z" (key) (:public)
    (java-return (dex-check-cast "[Z" (dex-invoke-virtual this :self "typed"
                                        "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                                        (dex-const-class "[Z")))))
  (:method "getIntArray" "(Ljava/lang/String;)[I" (key) (:public)
    (java-return (dex-check-cast "[I" (dex-invoke-virtual this :self "typed"
                                        "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                                        (dex-const-class "[I")))))
  (:method "getLongArray" "(Ljava/lang/String;)[J" (key) (:public)
    (java-return (dex-check-cast "[J" (dex-invoke-virtual this :self "typed"
                                        "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                                        (dex-const-class "[J")))))
  (:method "getDoubleArray" "(Ljava/lang/String;)[D" (key) (:public)
    (java-return (dex-check-cast "[D" (dex-invoke-virtual this :self "typed"
                                        "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                                        (dex-const-class "[D")))))
  (:method "getStringArray" "(Ljava/lang/String;)[Ljava/lang/String;" (key) (:public)
    (java-return (dex-check-cast "[Ljava/lang/String;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "[Ljava/lang/String;")))))
  (:method "getSerializable" "(Ljava/lang/String;)Ljava/io/Serializable;" (key) (:public)
    (java-return (dex-check-cast "Ljava/io/Serializable;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Ljava/io/Serializable;")))))
  (:method "getSerializable" "(Ljava/lang/String;Ljava/lang/Class;)Ljava/io/Serializable;" (key clazz)
      (:public)
    (java-return (dex-check-cast "Ljava/io/Serializable;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key clazz))))
  (:method "getIntegerArrayList" "(Ljava/lang/String;)Ljava/util/ArrayList;" (key) (:public)
    (java-return (dex-check-cast "Ljava/util/ArrayList;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Ljava/util/ArrayList;")))))
  (:method "getStringArrayList" "(Ljava/lang/String;)Ljava/util/ArrayList;" (key) (:public)
    (java-return (dex-check-cast "Ljava/util/ArrayList;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Ljava/util/ArrayList;")))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string
                   ("Ljava/lang/String;" (dex-invoke-virtual
                                           (dex-invoke-virtual this :self "getClass" "()Ljava/lang/Class;")
                                           "Ljava/lang/Class;" "getSimpleName" "()Ljava/lang/String;"))
                   ("Ljava/lang/Object;" (java-field "map" "Ljava/util/LinkedHashMap;"))))))
(java-class "Landroid/os/BatteryManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/BatteryManager.java")
  (:field "EXTRA_STATUS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "status"))
  (:field "EXTRA_HEALTH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "health"))
  (:field "EXTRA_PRESENT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "present"))
  (:field "EXTRA_LEVEL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "level"))
  (:field "EXTRA_SCALE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "scale"))
  (:field "EXTRA_ICON_SMALL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "icon-small"))
  (:field "EXTRA_PLUGGED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "plugged"))
  (:field "EXTRA_VOLTAGE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "voltage"))
  (:field "EXTRA_TEMPERATURE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "temperature"))
  (:field "EXTRA_TECHNOLOGY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "technology"))
  (:field "EXTRA_BATTERY_LOW" "Ljava/lang/String;" (:public :static :final) (dex-const-string "battery_low"))
  (:field "EXTRA_CYCLE_COUNT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.os.extra.CYCLE_COUNT"))
  (:field "BATTERY_STATUS_UNKNOWN" "I" (:public :static :final) 1)
  (:field "BATTERY_STATUS_CHARGING" "I" (:public :static :final) 2)
  (:field "BATTERY_STATUS_DISCHARGING" "I" (:public :static :final) 3)
  (:field "BATTERY_STATUS_NOT_CHARGING" "I" (:public :static :final) 4)
  (:field "BATTERY_STATUS_FULL" "I" (:public :static :final) 5)
  (:field "BATTERY_HEALTH_UNKNOWN" "I" (:public :static :final) 1)
  (:field "BATTERY_HEALTH_GOOD" "I" (:public :static :final) 2)
  (:field "BATTERY_HEALTH_OVERHEAT" "I" (:public :static :final) 3)
  (:field "BATTERY_HEALTH_DEAD" "I" (:public :static :final) 4)
  (:field "BATTERY_HEALTH_OVER_VOLTAGE" "I" (:public :static :final) 5)
  (:field "BATTERY_HEALTH_UNSPECIFIED_FAILURE" "I" (:public :static :final) 6)
  (:field "BATTERY_HEALTH_COLD" "I" (:public :static :final) 7)
  (:field "BATTERY_PLUGGED_AC" "I" (:public :static :final) 1)
  (:field "BATTERY_PLUGGED_USB" "I" (:public :static :final) 2)
  (:field "BATTERY_PLUGGED_WIRELESS" "I" (:public :static :final) 4)
  (:field "BATTERY_PLUGGED_DOCK" "I" (:public :static :final) 8)
  (:field "BATTERY_PROPERTY_CHARGE_COUNTER" "I" (:public :static :final) 1)
  (:field "BATTERY_PROPERTY_CURRENT_NOW" "I" (:public :static :final) 2)
  (:field "BATTERY_PROPERTY_CURRENT_AVERAGE" "I" (:public :static :final) 3)
  (:field "BATTERY_PROPERTY_CAPACITY" "I" (:public :static :final) 4)
  (:field "BATTERY_PROPERTY_ENERGY_COUNTER" "I" (:public :static :final) 5)
  (:field "BATTERY_PROPERTY_STATUS" "I" (:public :static :final) 6)
  (:field "ACTION_CHARGING" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.os.action.CHARGING"))
  (:field "ACTION_DISCHARGING" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.os.action.DISCHARGING"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isCharging" "()Z" () (:public) (java-return 1))
  (:method "getIntProperty" "(I)I" (id) (:public)
    (java-return (block switch-1
                   (let ((%switch-2 id))
                     (tagbody
                       (dex-sparse-switch %switch-2 ((4) case-3) ((6) case-4) (:default case-5))
                       case-3
                       (return-from switch-1 100)
                       case-4
                       (return-from switch-1 (dex-sget :self "BATTERY_STATUS_FULL" "I"))
                       case-5
                       (return-from switch-1 (dex-sget "Ljava/lang/Integer;" "MIN_VALUE" "I")))))))
  (:method "getLongProperty" "(I)J" (id) (:public)
    (java-return (dex-sget-wide "Ljava/lang/Long;" "MIN_VALUE" "J")))
  (:method "computeChargeTimeRemaining" "()J" () (:public) (java-return (dex-int-to-long 0))))
(java-class "Landroid/os/Binder;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/IBinder;") :access (:public)
    :source "android/os/Binder.java")
  (:field "owner" "Landroid/os/IInterface;" (:private))
  (:field "descriptor" "Ljava/lang/String;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (descriptor) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "descriptor" "Ljava/lang/String;" descriptor))
  (:method "getCallingPid" "()I" () (:public :static :final)
    (java-return (dex-invoke-static "Landroid/os/Process;" "myPid" "()I")))
  (:method "getCallingUid" "()I" () (:public :static :final)
    (java-return (dex-invoke-static "Landroid/os/Process;" "myUid" "()I")))
  (:method "getCallingUserHandle" "()Landroid/os/UserHandle;" () (:public :static :final)
    (java-return (dex-sget-object "Landroid/os/UserHandle;" "OWNER" "Landroid/os/UserHandle;")))
  (:method "clearCallingIdentity" "()J" () (:public :static :final) (java-return (dex-int-to-long 0)))
  (:method "restoreCallingIdentity" "(J)V" (token) (:public :static :final))
  (:method "flushPendingCommands" "()V" () (:public :static :final))
  (:method "isProxy" "(Landroid/os/IInterface;)Z" (iface) (:public :static :final) (java-return 0))
  (:method "attachInterface" "(Landroid/os/IInterface;Ljava/lang/String;)V" (owner descriptor) (:public)
    (java-set-field "owner" "Landroid/os/IInterface;" owner)
    (java-set-field "descriptor" "Ljava/lang/String;" descriptor))
  (:method "getInterfaceDescriptor" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "descriptor" "Ljava/lang/String;")))
  (:method "pingBinder" "()Z" () (:public) (java-return 1))
  (:method "isBinderAlive" "()Z" () (:public) (java-return 1))
  (:method "queryLocalInterface" "(Ljava/lang/String;)Landroid/os/IInterface;" (descriptor) (:public)
    (java-return (if (and
                       (dex-if-nez (java-field "descriptor" "Ljava/lang/String;"))
                       (dex-if-nez (dex-invoke-virtual (java-field "descriptor" "Ljava/lang/String;")
                                     "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" descriptor)))
                   (java-field "owner" "Landroid/os/IInterface;")
                   0)))
  (:method "dump" "(Ljava/io/FileDescriptor;[Ljava/lang/String;)V" (fd args) (:public))
  (:method "dumpAsync" "(Ljava/io/FileDescriptor;[Ljava/lang/String;)V" (fd args) (:public))
  (:method "onTransact" "(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z" (code data reply flags) (:protected)
    (when (dex-if-eq code (dex-sget "Landroid/os/IBinder;" "INTERFACE_TRANSACTION" "I"))
      (progn
        (dex-invoke-virtual reply "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
          (dex-invoke-virtual this :self "getInterfaceDescriptor" "()Ljava/lang/String;"))
        (java-return 1)))
    (java-return 0))
  (:method "transact" "(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z" (code data reply flags) (:public :final)
    (when (dex-if-nez data) (dex-invoke-virtual data "Landroid/os/Parcel;" "setDataPosition" "(I)V" 0))
    (let ((r (dex-invoke-virtual this :self "onTransact" "(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z" code
               data reply flags)))
      (when (dex-if-nez reply) (dex-invoke-virtual reply "Landroid/os/Parcel;" "setDataPosition" "(I)V" 0))
      (java-return r)))
  (:method "linkToDeath" "(Landroid/os/IBinder$DeathRecipient;I)V" (recipient flags) (:public))
  (:method "unlinkToDeath" "(Landroid/os/IBinder$DeathRecipient;I)Z" (recipient flags) (:public)
    (java-return 1)))
(java-class "Landroid/os/Build;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/Build.java")
  (:field "UNKNOWN" "Ljava/lang/String;" (:public :static :final) (dex-const-string "unknown"))
  (:field "ID" "Ljava/lang/String;" (:public :static :final) (dex-const-string "BP2A.250605.031"))
  (:field "DISPLAY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "ScarletNX"))
  (:field "PRODUCT" "Ljava/lang/String;" (:public :static :final) (dex-const-string "scarletnx"))
  (:field "DEVICE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "scarletnx"))
  (:field "BOARD" "Ljava/lang/String;" (:public :static :final) (dex-const-string "scarletnx"))
  (:field "CPU_ABI" "Ljava/lang/String;" (:public :static :final) (dex-const-string "arm64-v8a"))
  (:field "CPU_ABI2" "Ljava/lang/String;" (:public :static :final) (dex-const-string ""))
  (:field "MANUFACTURER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "ScarletNX"))
  (:field "BRAND" "Ljava/lang/String;" (:public :static :final) (dex-const-string "scarletnx"))
  (:field "MODEL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "ScarletNX"))
  (:field "SOC_MANUFACTURER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "unknown"))
  (:field "SOC_MODEL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "unknown"))
  (:field "BOOTLOADER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "unknown"))
  (:field "RADIO" "Ljava/lang/String;" (:public :static :final) (dex-const-string "unknown"))
  (:field "HARDWARE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "scarletnx"))
  (:field "SKU" "Ljava/lang/String;" (:public :static :final) (dex-const-string "unknown"))
  (:field "ODM_SKU" "Ljava/lang/String;" (:public :static :final) (dex-const-string "unknown"))
  (:field "IS_EMULATOR" "Z" (:public :static :final) 0)
  (:field "SERIAL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "unknown"))
  (:field "SUPPORTED_ABIS" "[Ljava/lang/String;" (:public :static :final))
  (:field "SUPPORTED_32_BIT_ABIS" "[Ljava/lang/String;" (:public :static :final))
  (:field "SUPPORTED_64_BIT_ABIS" "[Ljava/lang/String;" (:public :static :final))
  (:field "TYPE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "user"))
  (:field "TAGS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "release-keys"))
  (:field "FINGERPRINT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "scarletnx/scarletnx/scarletnx:16/BP2A.250605.031/1:user/release-keys"))
  (:field "TIME" "J" (:public :static :final) 0)
  (:field "USER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "scarletnx"))
  (:field "HOST" "Ljava/lang/String;" (:public :static :final) (dex-const-string "scarletnx"))
  (:field "IS_DEBUGGABLE" "Z" (:public :static :final) 0)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getSerial" "()Ljava/lang/String;" () (:public :static)
    (java-return (dex-sget-object :self "UNKNOWN" "Ljava/lang/String;")))
  (:method "getRadioVersion" "()Ljava/lang/String;" () (:public :static) (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "SUPPORTED_ABIS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "arm64-v8a")))
    (dex-sput-object :self "SUPPORTED_32_BIT_ABIS" "[Ljava/lang/String;" (java-array "[Ljava/lang/String;"))
    (dex-sput-object :self "SUPPORTED_64_BIT_ABIS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "arm64-v8a")))))
(java-class "Landroid/os/Build$VERSION;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/os/Build.java"
    :outer "Landroid/os/Build;")
  (:field "INCREMENTAL" "Ljava/lang/String;" (:public :static :final) (dex-const-string "1"))
  (:field "RELEASE" "Ljava/lang/String;" (:public :static :final) (dex-const-string "16"))
  (:field "RELEASE_OR_CODENAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "16"))
  (:field "RELEASE_OR_PREVIEW_DISPLAY" "Ljava/lang/String;" (:public :static :final) (dex-const-string "16"))
  (:field "BASE_OS" "Ljava/lang/String;" (:public :static :final) (dex-const-string ""))
  (:field "SECURITY_PATCH" "Ljava/lang/String;" (:public :static :final) (dex-const-string "2025-06-05"))
  (:field "MEDIA_PERFORMANCE_CLASS" "I" (:public :static :final) 0)
  (:field "SDK" "Ljava/lang/String;" (:public :static :final) (dex-const-string "36"))
  (:field "SDK_INT" "I" (:public :static :final) 36)
  (:field "SDK_INT_FULL" "I" (:public :static :final) 3600000)
  (:field "PREVIEW_SDK_INT" "I" (:public :static :final) 0)
  (:field "CODENAME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "REL"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/os/Build$VERSION_CODES;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/os/Build.java"
    :outer "Landroid/os/Build;")
  (:field "CUR_DEVELOPMENT" "I" (:public :static :final) 10000)
  (:field "BASE" "I" (:public :static :final) 1)
  (:field "BASE_1_1" "I" (:public :static :final) 2)
  (:field "CUPCAKE" "I" (:public :static :final) 3)
  (:field "DONUT" "I" (:public :static :final) 4)
  (:field "ECLAIR" "I" (:public :static :final) 5)
  (:field "ECLAIR_0_1" "I" (:public :static :final) 6)
  (:field "ECLAIR_MR1" "I" (:public :static :final) 7)
  (:field "FROYO" "I" (:public :static :final) 8)
  (:field "GINGERBREAD" "I" (:public :static :final) 9)
  (:field "GINGERBREAD_MR1" "I" (:public :static :final) 10)
  (:field "HONEYCOMB" "I" (:public :static :final) 11)
  (:field "HONEYCOMB_MR1" "I" (:public :static :final) 12)
  (:field "HONEYCOMB_MR2" "I" (:public :static :final) 13)
  (:field "ICE_CREAM_SANDWICH" "I" (:public :static :final) 14)
  (:field "ICE_CREAM_SANDWICH_MR1" "I" (:public :static :final) 15)
  (:field "JELLY_BEAN" "I" (:public :static :final) 16)
  (:field "JELLY_BEAN_MR1" "I" (:public :static :final) 17)
  (:field "JELLY_BEAN_MR2" "I" (:public :static :final) 18)
  (:field "KITKAT" "I" (:public :static :final) 19)
  (:field "KITKAT_WATCH" "I" (:public :static :final) 20)
  (:field "LOLLIPOP" "I" (:public :static :final) 21)
  (:field "LOLLIPOP_MR1" "I" (:public :static :final) 22)
  (:field "M" "I" (:public :static :final) 23)
  (:field "N" "I" (:public :static :final) 24)
  (:field "N_MR1" "I" (:public :static :final) 25)
  (:field "O" "I" (:public :static :final) 26)
  (:field "O_MR1" "I" (:public :static :final) 27)
  (:field "P" "I" (:public :static :final) 28)
  (:field "Q" "I" (:public :static :final) 29)
  (:field "R" "I" (:public :static :final) 30)
  (:field "S" "I" (:public :static :final) 31)
  (:field "S_V2" "I" (:public :static :final) 32)
  (:field "TIRAMISU" "I" (:public :static :final) 33)
  (:field "UPSIDE_DOWN_CAKE" "I" (:public :static :final) 34)
  (:field "VANILLA_ICE_CREAM" "I" (:public :static :final) 35)
  (:field "BAKLAVA" "I" (:public :static :final) 36)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/os/Build$VERSION_CODES_FULL;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/os/Build.java"
    :outer "Landroid/os/Build;")
  (:field "BAKLAVA" "I" (:public :static :final) 3600000)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/os/Build$Partition;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/os/Build.java"
    :outer "Landroid/os/Build;")
  (:field "PARTITION_NAME_SYSTEM" "Ljava/lang/String;" (:public :static :final) (dex-const-string "system"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/os/Bundle;"
  (:super "Landroid/os/BaseBundle;" :interfaces ("Ljava/lang/Cloneable;" "Landroid/os/Parcelable;")
    :access (:public :final) :source "android/os/Bundle.java")
  (:field "EMPTY" "Landroid/os/Bundle;" (:public :static :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/os/BaseBundle;" "<init>" "()V"))
  (:method "<init>" "(I)V" (capacity) (:public :constructor)
    (dex-invoke-direct this "Landroid/os/BaseBundle;" "<init>" "(I)V" capacity))
  (:method "<init>" "(Landroid/os/Bundle;)V" (b) (:public :constructor)
    (dex-invoke-direct this "Landroid/os/BaseBundle;" "<init>" "(Landroid/os/BaseBundle;)V" b))
  (:method "<init>" "(Landroid/os/PersistableBundle;)V" (b) (:public :constructor)
    (dex-invoke-direct this "Landroid/os/BaseBundle;" "<init>" "(Landroid/os/BaseBundle;)V" b))
  (:method "<init>" "(Ljava/lang/ClassLoader;)V" (loader) (:public :constructor)
    (dex-invoke-direct this "Landroid/os/BaseBundle;" "<init>" "()V")
    (dex-iput-object this "Landroid/os/BaseBundle;" "classLoader" "Ljava/lang/ClassLoader;" loader))
  (:method "forPair" "(Ljava/lang/String;Ljava/lang/String;)Landroid/os/Bundle;" (key value) (:public :static)
    (let ((b (java-new :self "(I)V" 1)))
      (dex-invoke-virtual b :self "putString" "(Ljava/lang/String;Ljava/lang/String;)V" key value)
      (java-return b)))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (java-new :self "(Landroid/os/Bundle;)V" this)))
  (:method "deepCopy" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-new :self "(Landroid/os/Bundle;)V" this)))
  (:method "setClassLoader" "(Ljava/lang/ClassLoader;)V" (loader) (:public)
    (dex-iput-object this "Landroid/os/BaseBundle;" "classLoader" "Ljava/lang/ClassLoader;" loader))
  (:method "getClassLoader" "()Ljava/lang/ClassLoader;" () (:public)
    (java-return (dex-iget-object this "Landroid/os/BaseBundle;" "classLoader" "Ljava/lang/ClassLoader;")))
  (:method "hasFileDescriptors" "()Z" () (:public) (java-return 0))
  (:method "putAll" "(Landroid/os/Bundle;)V" (bundle) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "putAll" "(Ljava/util/Map;)V"
      (dex-iget-object bundle "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")))
  (:method "putBundle" "(Ljava/lang/String;Landroid/os/Bundle;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putBinder" "(Ljava/lang/String;Landroid/os/IBinder;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putParcelable" "(Ljava/lang/String;Landroid/os/Parcelable;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putParcelableArray" "(Ljava/lang/String;[Landroid/os/Parcelable;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putParcelableArrayList" "(Ljava/lang/String;Ljava/util/ArrayList;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putSparseParcelableArray" "(Ljava/lang/String;Landroid/util/SparseArray;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putSize" "(Ljava/lang/String;Landroid/util/Size;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putSizeF" "(Ljava/lang/String;Landroid/util/SizeF;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putByteArray" "(Ljava/lang/String;[B)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putShortArray" "(Ljava/lang/String;[S)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putCharArray" "(Ljava/lang/String;[C)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putFloatArray" "(Ljava/lang/String;[F)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putCharSequenceArray" "(Ljava/lang/String;[Ljava/lang/CharSequence;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "putCharSequenceArrayList" "(Ljava/lang/String;Ljava/util/ArrayList;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "getBundle" "(Ljava/lang/String;)Landroid/os/Bundle;" (key) (:public)
    (java-return (dex-check-cast
                   :self (dex-invoke-virtual this :self "typed"
                           "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                           (dex-const-class :self)))))
  (:method "getBinder" "(Ljava/lang/String;)Landroid/os/IBinder;" (key) (:public)
    (java-return (dex-check-cast "Landroid/os/IBinder;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Landroid/os/IBinder;")))))
  (:method "getParcelable" "(Ljava/lang/String;)Landroid/os/Parcelable;" (key) (:public)
    (java-return (dex-check-cast "Landroid/os/Parcelable;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Landroid/os/Parcelable;")))))
  (:method "getParcelable" "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" (key clazz) (:public)
    (java-return (dex-invoke-virtual this :self "typed"
                   "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key clazz)))
  (:method "getParcelableArray" "(Ljava/lang/String;)[Landroid/os/Parcelable;" (key) (:public)
    (java-return (dex-check-cast "[Landroid/os/Parcelable;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "[Landroid/os/Parcelable;")))))
  (:method "getParcelableArray" "(Ljava/lang/String;Ljava/lang/Class;)[Ljava/lang/Object;" (key clazz)
      (:public)
    (let ((a (dex-invoke-virtual this :self "getParcelableArray"
               "(Ljava/lang/String;)[Landroid/os/Parcelable;" key)))
      (when (dex-if-eqz a) (java-return 0))
      (let ((out (dex-check-cast "[Ljava/lang/Object;"
                   (dex-invoke-static "Ljava/lang/reflect/Array;" "newInstance"
                     "(Ljava/lang/Class;I)Ljava/lang/Object;" clazz (dex-array-length a)))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length a)) (setq i (dex-add-int i 1)))
            (let* ((%array-3 out) (%index-4 i))
              (dex-aput-object %array-3 %index-4
                (dex-invoke-virtual clazz "Ljava/lang/Class;" "cast" "(Ljava/lang/Object;)Ljava/lang/Object;"
                  (dex-aget-object a i))))))
        (java-return out))))
  (:method "getParcelableArrayList" "(Ljava/lang/String;)Ljava/util/ArrayList;" (key) (:public)
    (java-return (dex-check-cast "Ljava/util/ArrayList;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Ljava/util/ArrayList;")))))
  (:method "getParcelableArrayList" "(Ljava/lang/String;Ljava/lang/Class;)Ljava/util/ArrayList;" (key clazz)
      (:public)
    (java-return (dex-check-cast "Ljava/util/ArrayList;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Ljava/util/ArrayList;")))))
  (:method "getSparseParcelableArray" "(Ljava/lang/String;)Landroid/util/SparseArray;" (key) (:public)
    (java-return (dex-check-cast "Landroid/util/SparseArray;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Landroid/util/SparseArray;")))))
  (:method "getSparseParcelableArray" "(Ljava/lang/String;Ljava/lang/Class;)Landroid/util/SparseArray;"
      (key clazz) (:public)
    (java-return (dex-check-cast "Landroid/util/SparseArray;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Landroid/util/SparseArray;")))))
  (:method "getSize" "(Ljava/lang/String;)Landroid/util/Size;" (key) (:public)
    (java-return (dex-check-cast "Landroid/util/Size;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Landroid/util/Size;")))))
  (:method "getSizeF" "(Ljava/lang/String;)Landroid/util/SizeF;" (key) (:public)
    (java-return (dex-check-cast "Landroid/util/SizeF;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Landroid/util/SizeF;")))))
  (:method "getByteArray" "(Ljava/lang/String;)[B" (key) (:public)
    (java-return (dex-check-cast "[B" (dex-invoke-virtual this :self "typed"
                                        "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                                        (dex-const-class "[B")))))
  (:method "getShortArray" "(Ljava/lang/String;)[S" (key) (:public)
    (java-return (dex-check-cast "[S" (dex-invoke-virtual this :self "typed"
                                        "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                                        (dex-const-class "[S")))))
  (:method "getCharArray" "(Ljava/lang/String;)[C" (key) (:public)
    (java-return (dex-check-cast "[C" (dex-invoke-virtual this :self "typed"
                                        "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                                        (dex-const-class "[C")))))
  (:method "getFloatArray" "(Ljava/lang/String;)[F" (key) (:public)
    (java-return (dex-check-cast "[F" (dex-invoke-virtual this :self "typed"
                                        "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                                        (dex-const-class "[F")))))
  (:method "getCharSequenceArray" "(Ljava/lang/String;)[Ljava/lang/CharSequence;" (key) (:public)
    (java-return (dex-check-cast "[Ljava/lang/CharSequence;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "[Ljava/lang/CharSequence;")))))
  (:method "getCharSequenceArrayList" "(Ljava/lang/String;)Ljava/util/ArrayList;" (key) (:public)
    (java-return (dex-check-cast "Ljava/util/ArrayList;"
                   (dex-invoke-virtual this :self "typed"
                     "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                     (dex-const-class "Ljava/util/ArrayList;")))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeBundle" "(Landroid/os/Bundle;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "EMPTY" :self (java-new :self "()V"))
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/Bundle$1;" "()V"))))
(java-class "Landroid/os/Bundle$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/Bundle.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/Bundle;" (in) (:public)
    (java-return (dex-invoke-virtual in "Landroid/os/Parcel;" "readBundle" "()Landroid/os/Bundle;")))
  (:method "newArray" "(I)[Landroid/os/Bundle;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/Bundle;" size))))
(java-class "Landroid/os/CancellationSignal;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/CancellationSignal.java")
  (:field "canceled" "Z" (:private))
  (:field "listener" "Landroid/os/CancellationSignal$OnCancelListener;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isCanceled" "()Z" () (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect (java-return (java-field "canceled" "Z")) (dex-monitor-exit %monitor-1))))
  (:method "throwIfCanceled" "()V" () (:public)
    (when (dex-if-nez (dex-invoke-virtual this :self "isCanceled" "()Z"))
      (dex-throw (java-new "Landroid/os/OperationCanceledException;" "()V"))))
  (:method "cancel" "()V" () (:public)
    (let ((l 0))
      (let ((%monitor-1 this))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (progn
            (when (dex-if-nez (java-field "canceled" "Z")) (java-return))
            (java-set-field "canceled" "Z" 1)
            (setq l (java-field "listener" "Landroid/os/CancellationSignal$OnCancelListener;")))
          (dex-monitor-exit %monitor-1)))
      (when (dex-if-nez l)
        (dex-invoke-interface l "Landroid/os/CancellationSignal$OnCancelListener;" "onCancel" "()V"))))
  (:method "setOnCancelListener" "(Landroid/os/CancellationSignal$OnCancelListener;)V" (l) (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-eq (java-field "listener" "Landroid/os/CancellationSignal$OnCancelListener;") l)
            (java-return))
          (java-set-field "listener" "Landroid/os/CancellationSignal$OnCancelListener;" l)
          (when (or (not (dex-if-nez (java-field "canceled" "Z"))) (dex-if-eqz l)) (java-return)))
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-interface l "Landroid/os/CancellationSignal$OnCancelListener;" "onCancel" "()V")))
(java-class "Landroid/os/CancellationSignal$OnCancelListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/os/CancellationSignal.java" :outer "Landroid/os/CancellationSignal;")
  (:method "onCancel" "()V" () (:public :abstract)))
(java-class "Landroid/os/CombinedVibration;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :abstract)
    :source "android/os/CombinedVibration.java")
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createParallel" "(Landroid/os/VibrationEffect;)Landroid/os/CombinedVibration;" (effect)
      (:public :static)
    (when (dex-if-eqz effect)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "effect must not be null"))))
    (java-return (java-new "Landroid/os/CombinedVibration$Mono;" "(Landroid/os/VibrationEffect;)V" effect)))
  (:method "startParallel" "()Landroid/os/CombinedVibration$ParallelCombination;" () (:public :static)
    (java-return (java-new "Landroid/os/CombinedVibration$ParallelCombination;" "()V")))
  (:method "getDuration" "()J" () (:public) (java-return (dex-int-to-long -1)))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/CombinedVibration$1;" "()V"))))
(java-class "Landroid/os/CombinedVibration$Mono;"
  (:super "Landroid/os/CombinedVibration;" :access (:private :static :final)
    :source "android/os/CombinedVibration.java" :outer "Landroid/os/CombinedVibration;")
  (:field "effect" "Landroid/os/VibrationEffect;" (:final))
  (:method "<init>" "(Landroid/os/VibrationEffect;)V" (effect) (:constructor)
    (dex-invoke-direct this "Landroid/os/CombinedVibration;" "<init>" "()V")
    (java-set-field "effect" "Landroid/os/VibrationEffect;" effect)))
(java-class "Landroid/os/CombinedVibration$Stereo;"
  (:super "Landroid/os/CombinedVibration;" :access (:private :static :final)
    :source "android/os/CombinedVibration.java" :outer "Landroid/os/CombinedVibration;")
  (:field "effects" "Landroid/util/SparseArray;" (:final))
  (:method "<init>" "(Landroid/util/SparseArray;)V" (effects) (:constructor)
    (dex-invoke-direct this "Landroid/os/CombinedVibration;" "<init>" "()V")
    (java-set-field "effects" "Landroid/util/SparseArray;" effects)))
(java-class "Landroid/os/CombinedVibration$ParallelCombination;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/os/CombinedVibration.java"
    :outer "Landroid/os/CombinedVibration;")
  (:field "effects" "Landroid/util/SparseArray;" (:private :final))
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "effects" "Landroid/util/SparseArray;" (java-new "Landroid/util/SparseArray;" "()V")))
  (:method "addVibrator" "(ILandroid/os/VibrationEffect;)Landroid/os/CombinedVibration$ParallelCombination;"
      (vibrator-id effect) (:public)
    (dex-invoke-virtual (java-field "effects" "Landroid/util/SparseArray;") "Landroid/util/SparseArray;" "put"
      "(ILjava/lang/Object;)V" vibrator-id effect)
    (java-return this))
  (:method "combine" "()Landroid/os/CombinedVibration;" () (:public)
    (when (dex-if-eqz (dex-invoke-virtual (java-field "effects" "Landroid/util/SparseArray;")
                        "Landroid/util/SparseArray;" "size" "()I"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Combination must have at least one element to combine."))))
    (java-return (java-new "Landroid/os/CombinedVibration$Stereo;" "(Landroid/util/SparseArray;)V"
                   (dex-invoke-virtual (java-field "effects" "Landroid/util/SparseArray;")
                     "Landroid/util/SparseArray;" "clone" "()Landroid/util/SparseArray;")))))
(java-class "Landroid/os/CombinedVibration$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/CombinedVibration.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/CombinedVibration;" (in) (:public)
    (java-return (dex-check-cast "Landroid/os/CombinedVibration;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/os/CombinedVibration;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/CombinedVibration;" size))))
(java-class "Landroid/os/ConditionVariable;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/ConditionVariable.java")
  (:field "condition" "Z" (:private :volatile))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Z)V" (state) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "condition" "Z" state))
  (:method "open" "()V" () (:public :synchronized)
    (let ((old (java-field "condition" "Z")))
      (java-set-field "condition" "Z" 1)
      (when (not (dex-if-nez old)) (dex-invoke-virtual this :self "notifyAll" "()V"))))
  (:method "close" "()V" () (:public :synchronized) (java-set-field "condition" "Z" 0))
  (:method "block" "()V" () (:public :synchronized)
    (java-loop ((not (dex-if-nez (java-field "condition" "Z"))))
      (dex-try (dex-invoke-virtual this :self "wait" "()V") (:catch ("Ljava/lang/InterruptedException;") e))))
  (:method "block" "(J)Z" (timeout-ms) (:public :synchronized)
    (when (dex-if-eqz (dex-cmp-long timeout-ms (dex-int-to-long 0)))
      (progn (dex-invoke-virtual this :self "block" "()V") (java-return 1)))
    (let ((end (dex-add-long (dex-invoke-static "Landroid/os/SystemClock;" "elapsedRealtime" "()J") timeout-ms)))
      (java-loop ((not (dex-if-nez (java-field "condition" "Z"))))
        (let ((left (dex-sub-long end (dex-invoke-static "Landroid/os/SystemClock;" "elapsedRealtime" "()J"))))
          (when (dex-if-lez (dex-cmp-long left (dex-int-to-long 0))) (return-from break))
          (dex-try
            (dex-invoke-virtual this :self "wait" "(J)V" left)
            (:catch ("Ljava/lang/InterruptedException;") e))))
      (java-return (java-field "condition" "Z")))))
(java-class "Landroid/os/CountDownTimer;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/os/CountDownTimer.java")
  (:field "millisInFuture" "J" (:private :final))
  (:field "countdownInterval" "J" (:private :final))
  (:field "stopTime" "J" (:private))
  (:field "cancelled" "Z" (:private))
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:field "step" "Ljava/lang/Runnable;" (:private :final))
  (:method "<init>" "(JJ)V" (millis-in-future count-down-interval) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handler" "Landroid/os/Handler;" (java-new "Landroid/os/Handler;" "()V"))
    (java-set-field "step" "Ljava/lang/Runnable;"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-virtual :self "step" "()V") this))
    (java-set-field "millisInFuture" "J" millis-in-future)
    (java-set-field "countdownInterval" "J" count-down-interval))
  (:method "cancel" "()V" () (:public :final :synchronized)
    (java-set-field "cancelled" "Z" 1)
    (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "removeCallbacks"
      "(Ljava/lang/Runnable;)V" (java-field "step" "Ljava/lang/Runnable;")))
  (:method "start" "()Landroid/os/CountDownTimer;" () (:public :final :synchronized)
    (java-set-field "cancelled" "Z" 0)
    (when (dex-if-lez (dex-cmp-long (java-field "millisInFuture" "J") (dex-int-to-long 0)))
      (progn (dex-invoke-virtual this :self "onFinish" "()V") (java-return this)))
    (java-set-field "stopTime" "J"
      (dex-add-long (dex-invoke-static "Landroid/os/SystemClock;" "elapsedRealtime" "()J")
        (java-field "millisInFuture" "J")))
    (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
      "(Ljava/lang/Runnable;)Z" (java-field "step" "Ljava/lang/Runnable;"))
    (java-return this))
  (:method "onTick" "(J)V" (millis-until-finished) (:public :abstract))
  (:method "onFinish" "()V" () (:public :abstract))
  (:method "step" "()V" () (:private :synchronized)
    (when (dex-if-nez (java-field "cancelled" "Z")) (java-return))
    (let ((left (dex-sub-long (java-field "stopTime" "J")
                  (dex-invoke-static "Landroid/os/SystemClock;" "elapsedRealtime" "()J"))))
      (when (dex-if-lez (dex-cmp-long left (dex-int-to-long 0)))
        (progn (dex-invoke-virtual this :self "onFinish" "()V") (java-return)))
      (let ((start (dex-invoke-static "Landroid/os/SystemClock;" "elapsedRealtime" "()J")))
        (dex-invoke-virtual this :self "onTick" "(J)V" left)
        (let ((spent (dex-sub-long (dex-invoke-static "Landroid/os/SystemClock;" "elapsedRealtime" "()J")
                       start)))
          (let ((delay 0))
            (if (dex-if-ltz (dex-cmp-long left (java-field "countdownInterval" "J")))
              (setq delay (dex-invoke-static "Ljava/lang/Math;" "max" "(JJ)J" (dex-sub-long left spent)
                            (dex-int-to-long 0)))
              (progn
                (setq delay (dex-sub-long (java-field "countdownInterval" "J") spent))
                (java-loop ((dex-if-ltz (dex-cmp-long delay (dex-int-to-long 0))))
                  (setq delay (dex-add-long delay (java-field "countdownInterval" "J"))))))
            (when (not (dex-if-nez (java-field "cancelled" "Z")))
              (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;"
                "postDelayed" "(Ljava/lang/Runnable;J)Z" (java-field "step" "Ljava/lang/Runnable;") delay))))))))
(java-class "Landroid/os/DeadObjectException;"
  (:super "Landroid/os/RemoteException;" :access (:public) :source "android/os/DeadObjectException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/os/RemoteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Landroid/os/RemoteException;" "<init>" "(Ljava/lang/String;)V" message)))
(java-class "Landroid/os/Debug;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/Debug.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isDebuggerConnected" "()Z" () (:public :static) (java-return 0))
  (:method "waitingForDebugger" "()Z" () (:public :static) (java-return 0))
  (:method "waitForDebugger" "()V" () (:public :static))
  (:method "getMemoryInfo" "(Landroid/os/Debug$MemoryInfo;)V" (info) (:public :static)
    (let ((r (dex-invoke-static "Ljava/lang/Runtime;" "getRuntime" "()Ljava/lang/Runtime;")))
      (dex-iput info "Landroid/os/Debug$MemoryInfo;" "dalvikPss" "I"
        (let ((%value-1 (dex-long-to-int (dex-shr-long
                                           (dex-sub-long
                                             (dex-invoke-virtual r "Ljava/lang/Runtime;" "totalMemory" "()J")
                                             (dex-invoke-virtual r "Ljava/lang/Runtime;" "freeMemory" "()J"))
                                           10))))
          (dex-iput info "Landroid/os/Debug$MemoryInfo;" "dalvikPrivateDirty" "I" %value-1)
          %value-1))))
  (:method "getPss" "()J" () (:public :static)
    (let ((r (dex-invoke-static "Ljava/lang/Runtime;" "getRuntime" "()Ljava/lang/Runtime;")))
      (java-return (dex-shr-long
                     (dex-sub-long (dex-invoke-virtual r "Ljava/lang/Runtime;" "totalMemory" "()J")
                       (dex-invoke-virtual r "Ljava/lang/Runtime;" "freeMemory" "()J")) 10))))
  (:method "getNativeHeapSize" "()J" () (:public :static) (java-return (dex-int-to-long 0)))
  (:method "getNativeHeapAllocatedSize" "()J" () (:public :static) (java-return (dex-int-to-long 0)))
  (:method "getNativeHeapFreeSize" "()J" () (:public :static) (java-return (dex-int-to-long 0)))
  (:method "dumpHprofData" "(Ljava/lang/String;)V" (file-name) (:public :static)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "snx: no heap dumps"))))
  (:method "threadCpuTimeNanos" "()J" () (:public :static)
    (java-return (dex-invoke-interface
                   (dex-invoke-static "Ljava/lang/management/ManagementFactory;" "getThreadMXBean"
                     "()Ljava/lang/management/ThreadMXBean;") "Ljava/lang/management/ThreadMXBean;"
                   "getCurrentThreadCpuTime" "()J")))
  (:method "startMethodTracing" "()V" () (:public :static))
  (:method "startMethodTracing" "(Ljava/lang/String;)V" (trace-path) (:public :static))
  (:method "stopMethodTracing" "()V" () (:public :static)))
(java-class "Landroid/os/Debug$MemoryInfo;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/os/Debug.java"
    :outer "Landroid/os/Debug;")
  (:field "dalvikPss" "I" (:public))
  (:field "dalvikPrivateDirty" "I" (:public))
  (:field "dalvikSharedDirty" "I" (:public))
  (:field "nativePss" "I" (:public))
  (:field "nativePrivateDirty" "I" (:public))
  (:field "nativeSharedDirty" "I" (:public))
  (:field "otherPss" "I" (:public))
  (:field "otherPrivateDirty" "I" (:public))
  (:field "otherSharedDirty" "I" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getTotalPss" "()I" () (:public)
    (java-return (dex-add-int (dex-add-int (java-field "dalvikPss" "I") (java-field "nativePss" "I"))
                   (java-field "otherPss" "I"))))
  (:method "getTotalPrivateDirty" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-add-int (java-field "dalvikPrivateDirty" "I") (java-field "nativePrivateDirty" "I"))
                   (java-field "otherPrivateDirty" "I"))))
  (:method "getTotalSharedDirty" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-add-int (java-field "dalvikSharedDirty" "I") (java-field "nativeSharedDirty" "I"))
                   (java-field "otherSharedDirty" "I"))))
  (:method "getTotalPrivateClean" "()I" () (:public) (java-return 0))
  (:method "getTotalSharedClean" "()I" () (:public) (java-return 0))
  (:method "getTotalSwappablePss" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getTotalPss" "()I")))
  (:method "getMemoryStat" "(Ljava/lang/String;)Ljava/lang/String;" (stat-name) (:public) (java-return 0))
  (:method "getMemoryStats" "()Ljava/util/Map;" () (:public)
    (java-return (java-new "Ljava/util/HashMap;" "()V"))))
(java-class "Landroid/os/DropBoxManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/DropBoxManager.java")
  (:field "ACTION_DROPBOX_ENTRY_ADDED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.intent.action.DROPBOX_ENTRY_ADDED"))
  (:field "EXTRA_TAG" "Ljava/lang/String;" (:public :static :final) (dex-const-string "tag"))
  (:field "EXTRA_TIME" "Ljava/lang/String;" (:public :static :final) (dex-const-string "time"))
  (:field "EXTRA_DROPPED_COUNT" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.os.extra.DROPPED_COUNT"))
  (:field "IS_EMPTY" "I" (:public :static :final) 1)
  (:field "IS_TEXT" "I" (:public :static :final) 2)
  (:field "IS_GZIPPED" "I" (:public :static :final) 4)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "addText" "(Ljava/lang/String;Ljava/lang/String;)V" (tag data) (:public))
  (:method "addData" "(Ljava/lang/String;[BI)V" (tag data flags) (:public))
  (:method "addFile" "(Ljava/lang/String;Ljava/io/File;I)V" (tag file flags) (:public))
  (:method "isTagEnabled" "(Ljava/lang/String;)Z" (tag) (:public) (java-return 0)))
(java-class "Landroid/os/Environment;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/Environment.java")
  (:field "MEDIA_MOUNTED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "mounted"))
  (:field "MEDIA_REMOVED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "removed"))
  (:field "MEDIA_UNKNOWN" "Ljava/lang/String;" (:public :static :final) (dex-const-string "unknown"))
  (:field "DIRECTORY_MUSIC" "Ljava/lang/String;" (:public :static))
  (:field "DIRECTORY_PICTURES" "Ljava/lang/String;" (:public :static))
  (:field "DIRECTORY_MOVIES" "Ljava/lang/String;" (:public :static))
  (:field "DIRECTORY_DOWNLOADS" "Ljava/lang/String;" (:public :static))
  (:field "DIRECTORY_DCIM" "Ljava/lang/String;" (:public :static))
  (:field "DIRECTORY_DOCUMENTS" "Ljava/lang/String;" (:public :static))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "root" "(Ljava/lang/String;)Ljava/io/File;" (name) (:static)
    (let ((f (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
               (dex-invoke-static "Lsnx/android/Main;" "dataRoot" "()Ljava/io/File;") name)))
      (dex-invoke-virtual f "Ljava/io/File;" "mkdirs" "()Z")
      (java-return f)))
  (:method "getRootDirectory" "()Ljava/io/File;" () (:public :static)
    (java-return (dex-invoke-static :self "root" "(Ljava/lang/String;)Ljava/io/File;"
                   (dex-const-string "system"))))
  (:method "getDataDirectory" "()Ljava/io/File;" () (:public :static)
    (java-return (dex-invoke-static :self "root" "(Ljava/lang/String;)Ljava/io/File;"
                   (dex-const-string "data"))))
  (:method "getDownloadCacheDirectory" "()Ljava/io/File;" () (:public :static)
    (java-return (dex-invoke-static :self "root" "(Ljava/lang/String;)Ljava/io/File;"
                   (dex-const-string "cache"))))
  (:method "getExternalStorageDirectory" "()Ljava/io/File;" () (:public :static)
    (java-return (dex-invoke-static :self "root" "(Ljava/lang/String;)Ljava/io/File;"
                   (dex-const-string "sdcard"))))
  (:method "getExternalStoragePublicDirectory" "(Ljava/lang/String;)Ljava/io/File;" (type) (:public :static)
    (java-return (java-new "Ljava/io/File;" "(Ljava/io/File;Ljava/lang/String;)V"
                   (dex-invoke-static :self "getExternalStorageDirectory" "()Ljava/io/File;") type)))
  (:method "getExternalStorageState" "()Ljava/lang/String;" () (:public :static)
    (java-return (dex-sget-object :self "MEDIA_MOUNTED" "Ljava/lang/String;")))
  (:method "getExternalStorageState" "(Ljava/io/File;)Ljava/lang/String;" (path) (:public :static)
    (java-return (dex-sget-object :self "MEDIA_MOUNTED" "Ljava/lang/String;")))
  (:method "getStorageState" "(Ljava/io/File;)Ljava/lang/String;" (path) (:public :static)
    (java-return (dex-invoke-static :self "getExternalStorageState" "(Ljava/io/File;)Ljava/lang/String;" path)))
  (:method "isExternalStorageRemovable" "()Z" () (:public :static) (java-return 0))
  (:method "isExternalStorageEmulated" "()Z" () (:public :static) (java-return 1))
  (:method "isExternalStorageManager" "()Z" () (:public :static)
    (java-return (dex-invoke-virtual
                   (dex-iget-object
                     (dex-invoke-static "Lsnx/android/app/Package;" "get" "()Lsnx/android/app/Package;")
                     "Lsnx/android/app/Package;" "permissions" "Ljava/util/ArrayList;")
                   "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z"
                   (dex-const-string "android.permission.MANAGE_EXTERNAL_STORAGE"))))
  (:method "isExternalStorageManager" "(Ljava/io/File;)Z" (path) (:public :static)
    (java-return (dex-invoke-static :self "isExternalStorageManager" "()Z")))
  (:method "isExternalStorageLegacy" "()Z" () (:public :static) (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "DIRECTORY_MUSIC" "Ljava/lang/String;" (dex-const-string "Music"))
    (dex-sput-object :self "DIRECTORY_PICTURES" "Ljava/lang/String;" (dex-const-string "Pictures"))
    (dex-sput-object :self "DIRECTORY_MOVIES" "Ljava/lang/String;" (dex-const-string "Movies"))
    (dex-sput-object :self "DIRECTORY_DOWNLOADS" "Ljava/lang/String;" (dex-const-string "Download"))
    (dex-sput-object :self "DIRECTORY_DCIM" "Ljava/lang/String;" (dex-const-string "DCIM"))
    (dex-sput-object :self "DIRECTORY_DOCUMENTS" "Ljava/lang/String;" (dex-const-string "Documents"))))
(java-class "Landroid/os/FileObserver;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/os/FileObserver.java")
  (:field "ACCESS" "I" (:public :static :final) 1)
  (:field "MODIFY" "I" (:public :static :final) 2)
  (:field "ATTRIB" "I" (:public :static :final) 4)
  (:field "CLOSE_WRITE" "I" (:public :static :final) 8)
  (:field "CLOSE_NOWRITE" "I" (:public :static :final) 16)
  (:field "OPEN" "I" (:public :static :final) 32)
  (:field "MOVED_FROM" "I" (:public :static :final) 64)
  (:field "MOVED_TO" "I" (:public :static :final) 128)
  (:field "CREATE" "I" (:public :static :final) 256)
  (:field "DELETE" "I" (:public :static :final) 512)
  (:field "DELETE_SELF" "I" (:public :static :final) 1024)
  (:field "MOVE_SELF" "I" (:public :static :final) 2048)
  (:field "ALL_EVENTS" "I" (:public :static :final) 4095)
  (:field "file" "Ljava/io/File;" (:private :final))
  (:field "mask" "I" (:private :final))
  (:field "watcher" "Ljava/nio/file/WatchService;" (:private))
  (:method "<init>" "(Ljava/lang/String;)V" (path) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/io/File;I)V"
      (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" path) (dex-sget :self "ALL_EVENTS" "I")))
  (:method "<init>" "(Ljava/lang/String;I)V" (path mask) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/io/File;I)V"
      (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" path) mask))
  (:method "<init>" "(Ljava/io/File;)V" (file) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/io/File;I)V" file (dex-sget :self "ALL_EVENTS" "I")))
  (:method "<init>" "(Ljava/io/File;I)V" (file mask) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "file" "Ljava/io/File;" file)
    (java-set-field "mask" "I" mask))
  (:method "onEvent" "(ILjava/lang/String;)V" (event path) (:public :abstract))
  (:method "startWatching" "()V" () (:public :synchronized)
    (when (dex-if-nez (java-field "watcher" "Ljava/nio/file/WatchService;")) (java-return))
    (let ((dir (dex-invoke-virtual (java-field "file" "Ljava/io/File;") "Ljava/io/File;" "isDirectory" "()Z")))
      (let ((folder (dex-invoke-virtual
                      (if (dex-if-nez dir)
                        (java-field "file" "Ljava/io/File;")
                        (dex-invoke-virtual
                          (dex-invoke-virtual (java-field "file" "Ljava/io/File;") "Ljava/io/File;"
                            "getAbsoluteFile" "()Ljava/io/File;") "Ljava/io/File;" "getParentFile"
                          "()Ljava/io/File;")) "Ljava/io/File;" "toPath" "()Ljava/nio/file/Path;")))
        (dex-try
          (let ((w (dex-invoke-virtual
                     (dex-invoke-static "Ljava/nio/file/FileSystems;" "getDefault"
                       "()Ljava/nio/file/FileSystem;") "Ljava/nio/file/FileSystem;" "newWatchService"
                     "()Ljava/nio/file/WatchService;")))
            (dex-invoke-interface folder "Ljava/nio/file/Path;" "register"
              "(Ljava/nio/file/WatchService;[Ljava/nio/file/WatchEvent$Kind;)Ljava/nio/file/WatchKey;" w
              (java-array "[Ljava/nio/file/WatchEvent$Kind;"
                (dex-sget-object "Ljava/nio/file/StandardWatchEventKinds;" "ENTRY_CREATE"
                  "Ljava/nio/file/WatchEvent$Kind;")
                (dex-sget-object "Ljava/nio/file/StandardWatchEventKinds;" "ENTRY_DELETE"
                  "Ljava/nio/file/WatchEvent$Kind;")
                (dex-sget-object "Ljava/nio/file/StandardWatchEventKinds;" "ENTRY_MODIFY"
                  "Ljava/nio/file/WatchEvent$Kind;")))
            (java-set-field "watcher" "Ljava/nio/file/WatchService;" w)
            (let ((t% (java-new "Ljava/lang/Thread;" "(Ljava/lang/Runnable;Ljava/lang/String;)V"
                        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                          (:invoke-direct :self "lambda$startWatching$0" "(Ljava/nio/file/WatchService;Z)V")
                          this w dir) (dex-const-string "FileObserver"))))
              (dex-invoke-virtual t% "Ljava/lang/Thread;" "setDaemon" "(Z)V" 1)
              (dex-invoke-virtual t% "Ljava/lang/Thread;" "start" "()V")))
          (:catch ("Ljava/io/IOException;") e (java-set-field "watcher" "Ljava/nio/file/WatchService;" 0))))))
  (:method "stopWatching" "()V" () (:public :synchronized)
    (when (dex-if-eqz (java-field "watcher" "Ljava/nio/file/WatchService;")) (java-return))
    (dex-try
      (dex-invoke-interface (java-field "watcher" "Ljava/nio/file/WatchService;")
        "Ljava/nio/file/WatchService;" "close" "()V")
      (:catch ("Ljava/io/IOException;") e))
    (java-set-field "watcher" "Ljava/nio/file/WatchService;" 0))
  (:method "run" "(Ljava/nio/file/WatchService;Z)V" (w dir) (:private)
    :form
    (let ((p 0))
      (block method
        (dex-try
          (java-loop (t)
            (let ((key (dex-invoke-interface w "Ljava/nio/file/WatchService;" "take"
                         "()Ljava/nio/file/WatchKey;")))
              (java-for-each (e "Ljava/util/List;"
                               (dex-invoke-interface key "Ljava/nio/file/WatchKey;" "pollEvents"
                                 "()Ljava/util/List;") :as "Ljava/nio/file/WatchEvent;")
                (when (not (java-instance p "Ljava/nio/file/Path;"
                             (dex-invoke-interface e "Ljava/nio/file/WatchEvent;" "context"
                               "()Ljava/lang/Object;")))
                  (return-from continue))
                (let ((event (if (dex-if-eq
                                   (dex-invoke-interface e "Ljava/nio/file/WatchEvent;" "kind"
                                     "()Ljava/nio/file/WatchEvent$Kind;")
                                   (dex-sget-object "Ljava/nio/file/StandardWatchEventKinds;" "ENTRY_CREATE"
                                     "Ljava/nio/file/WatchEvent$Kind;"))
                               (dex-sget :self "CREATE" "I")
                               (if (dex-if-eq
                                     (dex-invoke-interface e "Ljava/nio/file/WatchEvent;" "kind"
                                       "()Ljava/nio/file/WatchEvent$Kind;")
                                     (dex-sget-object "Ljava/nio/file/StandardWatchEventKinds;" "ENTRY_DELETE"
                                       "Ljava/nio/file/WatchEvent$Kind;"))
                                 (dex-sget :self "DELETE" "I")
                                 (dex-sget :self "MODIFY" "I")))))
                  (let ((name (dex-invoke-interface p "Ljava/nio/file/Path;" "toString" "()Ljava/lang/String;")))
                    (when (not (dex-if-nez dir))
                      (progn
                        (when (not (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "equals"
                                                 "(Ljava/lang/Object;)Z"
                                                 (dex-invoke-virtual (java-field "file" "Ljava/io/File;")
                                                   "Ljava/io/File;" "getName" "()Ljava/lang/String;"))))
                          (return-from continue))
                        (when (dex-if-eq event (dex-sget :self "DELETE" "I"))
                          (setq event (dex-sget :self "DELETE_SELF" "I")))
                        (setq name 0)))
                    (when (dex-if-nez (dex-and-int event (java-field "mask" "I")))
                      (dex-invoke-virtual this :self "onEvent" "(ILjava/lang/String;)V" event name)))))
              (when (not (dex-if-nez (dex-invoke-interface key "Ljava/nio/file/WatchKey;" "reset" "()Z")))
                (return-from break))))
          (:catch ("Ljava/lang/InterruptedException;" "Ljava/nio/file/ClosedWatchServiceException;") e-2)))))
  (:method "lambda$startWatching$0" "(Ljava/nio/file/WatchService;Z)V" (w dir) (:private :synthetic)
    (dex-invoke-direct this :self "run" "(Ljava/nio/file/WatchService;Z)V" w dir)))
(java-class "Landroid/os/FileUtils;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/FileUtils.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "copy" "(Ljava/io/InputStream;Ljava/io/OutputStream;)J" (in out) (:public :static)
    (java-return (dex-invoke-virtual in "Ljava/io/InputStream;" "transferTo" "(Ljava/io/OutputStream;)J" out)))
  (:method "copy"
      "(Ljava/io/InputStream;Ljava/io/OutputStream;Landroid/os/CancellationSignal;Ljava/util/concurrent/Executor;Landroid/os/FileUtils$ProgressListener;)J"
      (in out signal executor listener) (:public :static)
    (let ((buffer (dex-new-array "[B" 8192)))
      (let ((total (dex-int-to-long 0)))
        (let ((n 0))
          (java-loop ((dex-if-ne
                        (setq n (dex-invoke-virtual in "Ljava/io/InputStream;" "read" "([B)I" buffer)) -1))
            (when (dex-if-nez signal)
              (dex-invoke-virtual signal "Landroid/os/CancellationSignal;" "throwIfCanceled" "()V"))
            (dex-invoke-virtual out "Ljava/io/OutputStream;" "write" "([BII)V" buffer 0 n)
            (setq total (dex-add-long total (dex-int-to-long n)))
            (when (and (dex-if-nez listener) (dex-if-nez executor))
              (let ((progress total))
                (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute"
                  "(Ljava/lang/Runnable;)V"
                  (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                    (:invoke-static :self "lambda$copy$0" "(Landroid/os/FileUtils$ProgressListener;J)V")
                    listener progress)))))
          (java-return total)))))
  (:method "closeQuietly" "(Ljava/lang/AutoCloseable;)V" (closeable) (:public :static)
    (when (dex-if-eqz closeable) (java-return))
    (dex-try
      (dex-invoke-interface closeable "Ljava/lang/AutoCloseable;" "close" "()V")
      (:catch ("Ljava/lang/RuntimeException;") e (dex-throw e))
      (:catch ("Ljava/lang/Exception;") e-2)))
  (:method "lambda$copy$0" "(Landroid/os/FileUtils$ProgressListener;J)V" (listener progress)
      (:private :static :synthetic)
    (dex-invoke-interface listener "Landroid/os/FileUtils$ProgressListener;" "onProgress" "(J)V" progress)))
(java-class "Landroid/os/FileUtils$ProgressListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/os/FileUtils.java" :outer "Landroid/os/FileUtils;")
  (:method "onProgress" "(J)V" (progress) (:public :abstract)))
(java-class "Landroid/os/Handler;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/Handler.java")
  (:field "looper" "Landroid/os/Looper;" (:final))
  (:field "queue" "Landroid/os/MessageQueue;" (:final))
  (:field "callback" "Landroid/os/Handler$Callback;" (:final))
  (:field "asynchronous" "Z" (:final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/os/Handler$Callback;Z)V" 0 0))
  (:method "<init>" "(Landroid/os/Handler$Callback;)V" (callback) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/os/Handler$Callback;Z)V" callback 0))
  (:method "<init>" "(Landroid/os/Looper;)V" (looper) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/os/Looper;Landroid/os/Handler$Callback;Z)V" looper 0 0))
  (:method "<init>" "(Landroid/os/Looper;Landroid/os/Handler$Callback;)V" (looper callback)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/os/Looper;Landroid/os/Handler$Callback;Z)V" looper
      callback 0))
  (:method "<init>" "(Z)V" (async) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/os/Handler$Callback;Z)V" 0 async))
  (:method "<init>" "(Landroid/os/Handler$Callback;Z)V" (callback async) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "looper" "Landroid/os/Looper;"
      (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;"))
    (when (dex-if-eqz (java-field "looper" "Landroid/os/Looper;"))
      (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                   (java-string "Can't create handler inside thread "
                     ("Ljava/lang/Object;" (dex-invoke-static "Ljava/lang/Thread;" "currentThread"
                                             "()Ljava/lang/Thread;")) " that has not called Looper.prepare()"))))
    (java-set-field "queue" "Landroid/os/MessageQueue;"
      (dex-iget-object (java-field "looper" "Landroid/os/Looper;") "Landroid/os/Looper;" "queue"
        "Landroid/os/MessageQueue;"))
    (java-set-field "callback" "Landroid/os/Handler$Callback;" callback)
    (java-set-field "asynchronous" "Z" async))
  (:method "<init>" "(Landroid/os/Looper;Landroid/os/Handler$Callback;Z)V" (looper callback async)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "looper" "Landroid/os/Looper;" looper)
    (java-set-field "queue" "Landroid/os/MessageQueue;"
      (dex-iget-object looper "Landroid/os/Looper;" "queue" "Landroid/os/MessageQueue;"))
    (java-set-field "callback" "Landroid/os/Handler$Callback;" callback)
    (java-set-field "asynchronous" "Z" async))
  (:method "createAsync" "(Landroid/os/Looper;)Landroid/os/Handler;" (looper) (:public :static)
    (when (dex-if-eqz looper)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "looper must not be null"))))
    (java-return (java-new :self "(Landroid/os/Looper;Landroid/os/Handler$Callback;Z)V" looper 0 1)))
  (:method "createAsync" "(Landroid/os/Looper;Landroid/os/Handler$Callback;)Landroid/os/Handler;"
      (looper callback) (:public :static)
    (java-return (java-new :self "(Landroid/os/Looper;Landroid/os/Handler$Callback;Z)V" looper callback 1)))
  (:method "getMain" "()Landroid/os/Handler;" () (:public :static)
    (java-return (java-new :self "(Landroid/os/Looper;)V"
                   (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
  (:method "mainIfNull" "(Landroid/os/Handler;)Landroid/os/Handler;" (handler) (:public :static)
    (java-return (if (dex-if-eqz handler)
                   (dex-invoke-static :self "getMain" "()Landroid/os/Handler;")
                   handler)))
  (:method "handleMessage" "(Landroid/os/Message;)V" (msg) (:public))
  (:method "dispatchMessage" "(Landroid/os/Message;)V" (msg) (:public)
    (if (dex-if-nez (dex-iget-object msg "Landroid/os/Message;" "callback" "Ljava/lang/Runnable;"))
      (dex-invoke-interface (dex-iget-object msg "Landroid/os/Message;" "callback" "Ljava/lang/Runnable;")
        "Ljava/lang/Runnable;" "run" "()V")
      (progn
        (when (and
                (dex-if-nez (java-field "callback" "Landroid/os/Handler$Callback;"))
                (dex-if-nez (dex-invoke-interface (java-field "callback" "Landroid/os/Handler$Callback;")
                              "Landroid/os/Handler$Callback;" "handleMessage" "(Landroid/os/Message;)Z" msg)))
          (java-return))
        (dex-invoke-virtual this :self "handleMessage" "(Landroid/os/Message;)V" msg))))
  (:method "getMessageName" "(Landroid/os/Message;)Ljava/lang/String;" (message) (:public)
    (java-return (if (dex-if-nez (dex-iget-object message "Landroid/os/Message;" "callback"
                                   "Ljava/lang/Runnable;"))
                   (dex-invoke-virtual
                     (dex-invoke-interface
                       (dex-iget-object message "Landroid/os/Message;" "callback" "Ljava/lang/Runnable;")
                       "Ljava/lang/Runnable;" "getClass" "()Ljava/lang/Class;") "Ljava/lang/Class;" "getName"
                     "()Ljava/lang/String;")
                   (java-string "0x" ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;"
                                                             "toHexString" "(I)Ljava/lang/String;"
                                                             (dex-iget message "Landroid/os/Message;" "what"
                                                               "I")))))))
  (:method "obtainMessage" "()Landroid/os/Message;" () (:public :final)
    (java-return (dex-invoke-static "Landroid/os/Message;" "obtain"
                   "(Landroid/os/Handler;)Landroid/os/Message;" this)))
  (:method "obtainMessage" "(I)Landroid/os/Message;" (what) (:public :final)
    (java-return (dex-invoke-static "Landroid/os/Message;" "obtain"
                   "(Landroid/os/Handler;I)Landroid/os/Message;" this what)))
  (:method "obtainMessage" "(ILjava/lang/Object;)Landroid/os/Message;" (what obj) (:public :final)
    (java-return (dex-invoke-static "Landroid/os/Message;" "obtain"
                   "(Landroid/os/Handler;ILjava/lang/Object;)Landroid/os/Message;" this what obj)))
  (:method "obtainMessage" "(III)Landroid/os/Message;" (what arg1 arg2) (:public :final)
    (java-return (dex-invoke-static "Landroid/os/Message;" "obtain"
                   "(Landroid/os/Handler;III)Landroid/os/Message;" this what arg1 arg2)))
  (:method "obtainMessage" "(IIILjava/lang/Object;)Landroid/os/Message;" (what arg1 arg2 obj) (:public :final)
    (java-return (dex-invoke-static "Landroid/os/Message;" "obtain"
                   "(Landroid/os/Handler;IIILjava/lang/Object;)Landroid/os/Message;" this what arg1 arg2 obj)))
  (:method "runnable" "(Ljava/lang/Runnable;)Landroid/os/Message;" (r) (:private :static)
    (let ((m (dex-invoke-static "Landroid/os/Message;" "obtain" "()Landroid/os/Message;")))
      (dex-iput-object m "Landroid/os/Message;" "callback" "Ljava/lang/Runnable;" r)
      (java-return m)))
  (:method "runnable" "(Ljava/lang/Runnable;Ljava/lang/Object;)Landroid/os/Message;" (r token)
      (:private :static)
    (let ((m (dex-invoke-static :self "runnable" "(Ljava/lang/Runnable;)Landroid/os/Message;" r)))
      (dex-iput-object m "Landroid/os/Message;" "obj" "Ljava/lang/Object;" token)
      (java-return m)))
  (:method "post" "(Ljava/lang/Runnable;)Z" (r) (:public :final)
    (java-return (dex-invoke-virtual this :self "sendMessageDelayed" "(Landroid/os/Message;J)Z"
                   (dex-invoke-static :self "runnable" "(Ljava/lang/Runnable;)Landroid/os/Message;" r)
                   (dex-int-to-long 0))))
  (:method "postAtTime" "(Ljava/lang/Runnable;J)Z" (r uptime-millis) (:public :final)
    (java-return (dex-invoke-virtual this :self "sendMessageAtTime" "(Landroid/os/Message;J)Z"
                   (dex-invoke-static :self "runnable" "(Ljava/lang/Runnable;)Landroid/os/Message;" r)
                   uptime-millis)))
  (:method "postAtTime" "(Ljava/lang/Runnable;Ljava/lang/Object;J)Z" (r token uptime-millis) (:public :final)
    (java-return (dex-invoke-virtual this :self "sendMessageAtTime" "(Landroid/os/Message;J)Z"
                   (dex-invoke-static :self "runnable"
                     "(Ljava/lang/Runnable;Ljava/lang/Object;)Landroid/os/Message;" r token) uptime-millis)))
  (:method "postDelayed" "(Ljava/lang/Runnable;J)Z" (r delay-millis) (:public :final)
    (java-return (dex-invoke-virtual this :self "sendMessageDelayed" "(Landroid/os/Message;J)Z"
                   (dex-invoke-static :self "runnable" "(Ljava/lang/Runnable;)Landroid/os/Message;" r)
                   delay-millis)))
  (:method "postDelayed" "(Ljava/lang/Runnable;Ljava/lang/Object;J)Z" (r token delay-millis) (:public :final)
    (java-return (dex-invoke-virtual this :self "sendMessageDelayed" "(Landroid/os/Message;J)Z"
                   (dex-invoke-static :self "runnable"
                     "(Ljava/lang/Runnable;Ljava/lang/Object;)Landroid/os/Message;" r token) delay-millis)))
  (:method "postAtFrontOfQueue" "(Ljava/lang/Runnable;)Z" (r) (:public :final)
    (java-return (dex-invoke-virtual this :self "sendMessageAtFrontOfQueue" "(Landroid/os/Message;)Z"
                   (dex-invoke-static :self "runnable" "(Ljava/lang/Runnable;)Landroid/os/Message;" r))))
  (:method "runWithScissors" "(Ljava/lang/Runnable;J)Z" (r timeout) (:public :final)
    (when (dex-if-eq (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")
            (java-field "looper" "Landroid/os/Looper;"))
      (progn (dex-invoke-interface r "Ljava/lang/Runnable;" "run" "()V") (java-return 1)))
    (let ((done (java-array "[Z" 0)))
      (dex-invoke-virtual this :self "post" "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-static :self "lambda$runWithScissors$0" "(Ljava/lang/Runnable;[Z)V") r done))
      (let ((%monitor-1 done))
        (dex-monitor-enter %monitor-1)
        (unwind-protect
          (let ((end (dex-add-long (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J") timeout)))
            (java-loop ((not (dex-if-nez (dex-aget-boolean done 0))))
              (let ((wait (if (dex-if-gtz (dex-cmp-long timeout (dex-int-to-long 0)))
                            (dex-sub-long end (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis"
                                                "()J"))
                            (dex-int-to-long 0))))
                (when (and
                        (dex-if-gtz (dex-cmp-long timeout (dex-int-to-long 0)))
                        (dex-if-lez (dex-cmp-long wait (dex-int-to-long 0))))
                  (java-return 0))
                (dex-try
                  (dex-invoke-virtual done "[Z" "wait" "(J)V"
                    (dex-invoke-static "Ljava/lang/Math;" "max" "(JJ)J" wait (dex-int-to-long 0)))
                  (:catch ("Ljava/lang/InterruptedException;") e)))))
          (dex-monitor-exit %monitor-1)))
      (java-return 1)))
  (:method "removeCallbacks" "(Ljava/lang/Runnable;)V" (r) (:public :final)
    (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;") "Landroid/os/MessageQueue;"
      "removeMessages" "(Landroid/os/Handler;Ljava/lang/Runnable;Ljava/lang/Object;)V" this r 0))
  (:method "removeCallbacks" "(Ljava/lang/Runnable;Ljava/lang/Object;)V" (r token) (:public :final)
    (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;") "Landroid/os/MessageQueue;"
      "removeMessages" "(Landroid/os/Handler;Ljava/lang/Runnable;Ljava/lang/Object;)V" this r token))
  (:method "sendMessage" "(Landroid/os/Message;)Z" (msg) (:public :final)
    (java-return (dex-invoke-virtual this :self "sendMessageDelayed" "(Landroid/os/Message;J)Z" msg
                   (dex-int-to-long 0))))
  (:method "sendEmptyMessage" "(I)Z" (what) (:public :final)
    (java-return (dex-invoke-virtual this :self "sendEmptyMessageDelayed" "(IJ)Z" what (dex-int-to-long 0))))
  (:method "sendEmptyMessageDelayed" "(IJ)Z" (what delay-millis) (:public :final)
    (let ((m (dex-invoke-static "Landroid/os/Message;" "obtain" "()Landroid/os/Message;")))
      (dex-iput m "Landroid/os/Message;" "what" "I" what)
      (java-return (dex-invoke-virtual this :self "sendMessageDelayed" "(Landroid/os/Message;J)Z" m
                     delay-millis))))
  (:method "sendEmptyMessageAtTime" "(IJ)Z" (what uptime-millis) (:public :final)
    (let ((m (dex-invoke-static "Landroid/os/Message;" "obtain" "()Landroid/os/Message;")))
      (dex-iput m "Landroid/os/Message;" "what" "I" what)
      (java-return (dex-invoke-virtual this :self "sendMessageAtTime" "(Landroid/os/Message;J)Z" m
                     uptime-millis))))
  (:method "sendMessageDelayed" "(Landroid/os/Message;J)Z" (msg delay-millis) (:public :final)
    (when (dex-if-ltz (dex-cmp-long delay-millis (dex-int-to-long 0)))
      (setq delay-millis (dex-int-to-long 0)))
    (java-return (dex-invoke-virtual this :self "sendMessageAtTime" "(Landroid/os/Message;J)Z" msg
                   (dex-add-long (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")
                     delay-millis))))
  (:method "sendMessageAtTime" "(Landroid/os/Message;J)Z" (msg uptime-millis) (:public)
    (dex-iput-object msg "Landroid/os/Message;" "target" :self this)
    (when (dex-if-nez (java-field "asynchronous" "Z"))
      (dex-iput-boolean msg "Landroid/os/Message;" "asynchronous" "Z" 1))
    (java-return (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;")
                   "Landroid/os/MessageQueue;" "enqueueMessage" "(Landroid/os/Message;J)Z" msg uptime-millis)))
  (:method "sendMessageAtFrontOfQueue" "(Landroid/os/Message;)Z" (msg) (:public :final)
    (dex-iput-object msg "Landroid/os/Message;" "target" :self this)
    (when (dex-if-nez (java-field "asynchronous" "Z"))
      (dex-iput-boolean msg "Landroid/os/Message;" "asynchronous" "Z" 1))
    (java-return (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;")
                   "Landroid/os/MessageQueue;" "enqueueMessage" "(Landroid/os/Message;J)Z" msg
                   (dex-int-to-long 0))))
  (:method "removeMessages" "(I)V" (what) (:public :final)
    (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;") "Landroid/os/MessageQueue;"
      "removeMessages" "(Landroid/os/Handler;ILjava/lang/Object;)V" this what 0))
  (:method "removeMessages" "(ILjava/lang/Object;)V" (what object) (:public :final)
    (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;") "Landroid/os/MessageQueue;"
      "removeMessages" "(Landroid/os/Handler;ILjava/lang/Object;)V" this what object))
  (:method "removeCallbacksAndMessages" "(Ljava/lang/Object;)V" (token) (:public :final)
    (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;") "Landroid/os/MessageQueue;"
      "removeCallbacksAndMessages" "(Landroid/os/Handler;Ljava/lang/Object;)V" this token))
  (:method "hasMessages" "(I)Z" (what) (:public :final)
    (java-return (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;")
                   "Landroid/os/MessageQueue;" "hasMessages" "(Landroid/os/Handler;ILjava/lang/Object;)Z" this
                   what 0)))
  (:method "hasMessages" "(ILjava/lang/Object;)Z" (what object) (:public :final)
    (java-return (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;")
                   "Landroid/os/MessageQueue;" "hasMessages" "(Landroid/os/Handler;ILjava/lang/Object;)Z" this
                   what object)))
  (:method "hasCallbacks" "(Ljava/lang/Runnable;)Z" (r) (:public :final)
    (java-return (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;")
                   "Landroid/os/MessageQueue;" "hasMessages"
                   "(Landroid/os/Handler;Ljava/lang/Runnable;Ljava/lang/Object;)Z" this r 0)))
  (:method "hasMessagesOrCallbacks" "()Z" () (:public :final)
    (java-return (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;")
                   "Landroid/os/MessageQueue;" "hasMessages" "(Landroid/os/Handler;)Z" this)))
  (:method "getLooper" "()Landroid/os/Looper;" () (:public :final)
    (java-return (java-field "looper" "Landroid/os/Looper;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "Handler ("
                   ("Ljava/lang/String;" (dex-invoke-virtual
                                           (dex-invoke-virtual this :self "getClass" "()Ljava/lang/Class;")
                                           "Ljava/lang/Class;" "getName" "()Ljava/lang/String;")) ") {"
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                           "(I)Ljava/lang/String;"
                                           (dex-invoke-static "Ljava/lang/System;" "identityHashCode"
                                             "(Ljava/lang/Object;)I" this))) "}")))
  (:method "lambda$runWithScissors$0" "(Ljava/lang/Runnable;[Z)V" (r done) (:private :static :synthetic)
    (dex-try
      (dex-invoke-interface r "Ljava/lang/Runnable;" "run" "()V")
      (:finally
        (let ((%monitor-1 done))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (progn
              (let* ((%array-2 done) (%index-3 0)) (dex-aput-boolean %array-2 %index-3 1))
              (dex-invoke-virtual done "[Z" "notifyAll" "()V"))
            (dex-monitor-exit %monitor-1)))))))
(java-class "Landroid/os/Handler$Callback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/os/Handler.java" :outer "Landroid/os/Handler;")
  (:method "handleMessage" "(Landroid/os/Message;)Z" (msg) (:public :abstract)))
(java-class "Landroid/os/HandlerThread;"
  (:super "Ljava/lang/Thread;" :access (:public) :source "android/os/HandlerThread.java")
  (:field "priority" "I")
  (:field "looper" "Landroid/os/Looper;")
  (:field "handler" "Landroid/os/Handler;" (:private))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;I)V" name
      (dex-sget "Landroid/os/Process;" "THREAD_PRIORITY_DEFAULT" "I")))
  (:method "<init>" "(Ljava/lang/String;I)V" (name priority) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Thread;" "<init>" "(Ljava/lang/String;)V" name)
    (java-set-field "priority" "I" priority)
    (dex-invoke-virtual this :self "setDaemon" "(Z)V" 1))
  (:method "onLooperPrepared" "()V" () (:protected))
  (:method "run" "()V" () (:public)
    (dex-invoke-static "Landroid/os/Looper;" "prepare" "()V")
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "looper" "Landroid/os/Looper;"
            (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;"))
          (dex-invoke-virtual this :self "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-virtual this :self "onLooperPrepared" "()V")
    (dex-invoke-static "Landroid/os/Looper;" "loop" "()V"))
  (:method "getLooper" "()Landroid/os/Looper;" () (:public)
    (when (not (dex-if-nez (dex-invoke-virtual this :self "isAlive" "()Z"))) (java-return 0))
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-loop ((and
                      (dex-if-nez (dex-invoke-virtual this :self "isAlive" "()Z"))
                      (dex-if-eqz (java-field "looper" "Landroid/os/Looper;"))))
          (dex-try
            (dex-invoke-virtual this :self "wait" "()V")
            (:catch ("Ljava/lang/InterruptedException;") e)))
        (dex-monitor-exit %monitor-1)))
    (java-return (java-field "looper" "Landroid/os/Looper;")))
  (:method "getThreadHandler" "()Landroid/os/Handler;" () (:public)
    (when (dex-if-eqz (java-field "handler" "Landroid/os/Handler;"))
      (java-set-field "handler" "Landroid/os/Handler;"
        (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
          (dex-invoke-virtual this :self "getLooper" "()Landroid/os/Looper;"))))
    (java-return (java-field "handler" "Landroid/os/Handler;")))
  (:method "quit" "()Z" () (:public)
    (let ((l (dex-invoke-virtual this :self "getLooper" "()Landroid/os/Looper;")))
      (when (dex-if-eqz l) (java-return 0))
      (dex-invoke-virtual l "Landroid/os/Looper;" "quit" "()V")
      (java-return 1)))
  (:method "quitSafely" "()Z" () (:public)
    (let ((l (dex-invoke-virtual this :self "getLooper" "()Landroid/os/Looper;")))
      (when (dex-if-eqz l) (java-return 0))
      (dex-invoke-virtual l "Landroid/os/Looper;" "quitSafely" "()V")
      (java-return 1)))
  (:method "getThreadId" "()I" () (:public)
    (java-return (dex-long-to-int (dex-invoke-virtual this :self "threadId" "()J")))))
(java-class "Landroid/os/IBinder;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/os/IBinder.java")
  (:field "FIRST_CALL_TRANSACTION" "I" (:public :static :final) 1)
  (:field "LAST_CALL_TRANSACTION" "I" (:public :static :final) 16777215)
  (:field "PING_TRANSACTION" "I" (:public :static :final) 1599098439)
  (:field "DUMP_TRANSACTION" "I" (:public :static :final) 1598311760)
  (:field "INTERFACE_TRANSACTION" "I" (:public :static :final) 1598968902)
  (:field "FLAG_ONEWAY" "I" (:public :static :final) 1)
  (:method "getInterfaceDescriptor" "()Ljava/lang/String;" () (:public :abstract))
  (:method "pingBinder" "()Z" () (:public :abstract))
  (:method "isBinderAlive" "()Z" () (:public :abstract))
  (:method "queryLocalInterface" "(Ljava/lang/String;)Landroid/os/IInterface;" (descriptor)
      (:public :abstract))
  (:method "dump" "(Ljava/io/FileDescriptor;[Ljava/lang/String;)V" (fd args) (:public :abstract))
  (:method "dumpAsync" "(Ljava/io/FileDescriptor;[Ljava/lang/String;)V" (fd args) (:public :abstract))
  (:method "transact" "(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z" (code data reply flags)
      (:public :abstract))
  (:method "linkToDeath" "(Landroid/os/IBinder$DeathRecipient;I)V" (recipient flags) (:public :abstract))
  (:method "unlinkToDeath" "(Landroid/os/IBinder$DeathRecipient;I)Z" (recipient flags) (:public :abstract)))
(java-class "Landroid/os/IBinder$DeathRecipient;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/os/IBinder.java" :outer "Landroid/os/IBinder;")
  (:method "binderDied" "()V" () (:public :abstract))
  (:method "binderDied" "(Landroid/os/IBinder;)V" (who) (:public)
    (dex-invoke-interface this :self "binderDied" "()V")))
(java-class "Landroid/os/IInterface;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/os/IInterface.java")
  (:method "asBinder" "()Landroid/os/IBinder;" () (:public :abstract)))
(java-class "Landroid/os/LocaleList;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/os/LocaleList.java")
  (:field "EMPTY" "Landroid/os/LocaleList;" (:private :static :final))
  (:field "list" "[Ljava/util/Locale;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "([Ljava/util/Locale;)V" (list) (:public :varargs :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "list" "[Ljava/util/Locale;"
      (dex-check-cast "[Ljava/util/Locale;"
        (dex-invoke-virtual list "[Ljava/util/Locale;" "clone" "()Ljava/lang/Object;"))))
  (:method "getEmptyLocaleList" "()Landroid/os/LocaleList;" () (:public :static)
    (java-return (dex-sget-object :self "EMPTY" :self)))
  (:method "getDefault" "()Landroid/os/LocaleList;" () (:public :static)
    (java-return (java-new :self "([Ljava/util/Locale;)V"
                   (java-array "[Ljava/util/Locale;"
                     (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;")))))
  (:method "getAdjustedDefault" "()Landroid/os/LocaleList;" () (:public :static)
    (java-return (dex-invoke-static :self "getDefault" "()Landroid/os/LocaleList;")))
  (:method "setDefault" "(Landroid/os/LocaleList;)V" (locales) (:public :static)
    (when (dex-if-gtz (dex-invoke-virtual locales :self "size" "()I"))
      (dex-invoke-static "Ljava/util/Locale;" "setDefault" "(Ljava/util/Locale;)V"
        (dex-invoke-virtual locales :self "get" "(I)Ljava/util/Locale;" 0))))
  (:method "forLanguageTags" "(Ljava/lang/String;)Landroid/os/LocaleList;" (tags) (:public :static)
    (when (or (dex-if-eqz tags) (dex-if-nez (dex-invoke-virtual tags "Ljava/lang/String;" "isEmpty" "()Z")))
      (java-return (dex-sget-object :self "EMPTY" :self)))
    (let ((parts (dex-invoke-virtual tags "Ljava/lang/String;" "split"
                   "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string ","))))
      (let ((l (dex-new-array "[Ljava/util/Locale;" (dex-array-length parts))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length parts)) (setq i (dex-add-int i 1)))
            (let* ((%array-3 l) (%index-4 i))
              (dex-aput-object %array-3 %index-4
                (dex-invoke-static "Ljava/util/Locale;" "forLanguageTag"
                  "(Ljava/lang/String;)Ljava/util/Locale;" (dex-aget-object parts i))))))
        (java-return (java-new :self "([Ljava/util/Locale;)V" l)))))
  (:method "get" "(I)Ljava/util/Locale;" (index) (:public)
    (java-return (if (and
                       (dex-if-gez index)
                       (dex-if-lt index (dex-array-length (java-field "list" "[Ljava/util/Locale;"))))
                   (dex-aget-object (java-field "list" "[Ljava/util/Locale;") index)
                   0)))
  (:method "isEmpty" "()Z" () (:public)
    (java-return (b2i (dex-if-eqz (dex-array-length (java-field "list" "[Ljava/util/Locale;"))))))
  (:method "size" "()I" () (:public)
    (java-return (dex-array-length (java-field "list" "[Ljava/util/Locale;"))))
  (:method "indexOf" "(Ljava/util/Locale;)I" (locale) (:public)
    (java-return (dex-invoke-interface
                   (dex-invoke-static "Ljava/util/Arrays;" "asList" "([Ljava/lang/Object;)Ljava/util/List;"
                     (java-field "list" "[Ljava/util/Locale;")) "Ljava/util/List;" "indexOf"
                   "(Ljava/lang/Object;)I" locale)))
  (:method "matchesLanguageAndScript" "(Ljava/util/Locale;Ljava/util/Locale;)Z" (supported desired)
      (:public :static)
    (when (dex-if-nez (dex-invoke-virtual supported "Ljava/util/Locale;" "equals" "(Ljava/lang/Object;)Z"
                        desired))
      (java-return 1))
    (when (not (dex-if-nez (dex-invoke-virtual
                             (dex-invoke-virtual supported "Ljava/util/Locale;" "getLanguage"
                               "()Ljava/lang/String;") "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                             (dex-invoke-virtual desired "Ljava/util/Locale;" "getLanguage"
                               "()Ljava/lang/String;"))))
      (java-return 0))
    (when (or
            (dex-if-nez (dex-invoke-static :self "isPseudo" "(Ljava/util/Locale;)Z" supported))
            (dex-if-nez (dex-invoke-static :self "isPseudo" "(Ljava/util/Locale;)Z" desired)))
      (java-return 0))
    (java-return (dex-invoke-virtual
                   (dex-invoke-static :self "script" "(Ljava/util/Locale;)Ljava/lang/String;" supported)
                   "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                   (dex-invoke-static :self "script" "(Ljava/util/Locale;)Ljava/lang/String;" desired))))
  (:method "isPseudo" "(Ljava/util/Locale;)Z" (l) (:private :static)
    (let ((c (dex-invoke-virtual l "Ljava/util/Locale;" "getCountry" "()Ljava/lang/String;")))
      (java-return (b2i (or
                          (dex-if-nez (dex-invoke-virtual c "Ljava/lang/String;" "equals"
                                        "(Ljava/lang/Object;)Z" (dex-const-string "XA")))
                          (dex-if-nez (dex-invoke-virtual c "Ljava/lang/String;" "equals"
                                        "(Ljava/lang/Object;)Z" (dex-const-string "XB"))))))))
  (:method "script" "(Ljava/util/Locale;)Ljava/lang/String;" (l) (:private :static)
    (when (not (dex-if-nez (dex-invoke-virtual
                             (dex-invoke-virtual l "Ljava/util/Locale;" "getScript" "()Ljava/lang/String;")
                             "Ljava/lang/String;" "isEmpty" "()Z")))
      (java-return (dex-invoke-virtual l "Ljava/util/Locale;" "getScript" "()Ljava/lang/String;")))
    (let ((c (dex-invoke-virtual l "Ljava/util/Locale;" "getCountry" "()Ljava/lang/String;")))
      (java-return (block switch-1
                     (let ((%switch-2 (dex-invoke-virtual l "Ljava/util/Locale;" "getLanguage"
                                        "()Ljava/lang/String;")))
                       (tagbody
                         (dex-string-switch %switch-2 (("zh") case-3) (("sr") case-4) (("pa") case-5)
                           (("uz") case-6) (:default case-7))
                         case-3
                         (return-from switch-1 (if (or
                                                     (or
                                                       (dex-if-nez (dex-invoke-virtual c "Ljava/lang/String;"
                                                                     "equals" "(Ljava/lang/Object;)Z"
                                                                     (dex-const-string "TW")))
                                                       (dex-if-nez (dex-invoke-virtual c "Ljava/lang/String;"
                                                                     "equals" "(Ljava/lang/Object;)Z"
                                                                     (dex-const-string "HK"))))
                                                     (dex-if-nez (dex-invoke-virtual c "Ljava/lang/String;"
                                                                   "equals" "(Ljava/lang/Object;)Z"
                                                                   (dex-const-string "MO"))))
                                                 (dex-const-string "Hant")
                                                 (dex-const-string "Hans")))
                         case-4
                         (return-from switch-1 (dex-const-string "Cyrl"))
                         case-5
                         (return-from switch-1 (if (dex-if-nez (dex-invoke-virtual c "Ljava/lang/String;"
                                                                 "equals" "(Ljava/lang/Object;)Z"
                                                                 (dex-const-string "PK")))
                                                 (dex-const-string "Arab")
                                                 (dex-const-string "Guru")))
                         case-6
                         (return-from switch-1 (if (dex-if-nez (dex-invoke-virtual c "Ljava/lang/String;"
                                                                 "equals" "(Ljava/lang/Object;)Z"
                                                                 (dex-const-string "AF")))
                                                 (dex-const-string "Arab")
                                                 (dex-const-string "Latn")))
                         case-7
                         (return-from switch-1 (dex-const-string ""))))))))
  (:method "getFirstMatch" "([Ljava/lang/String;)Ljava/util/Locale;" (supported) (:public)
    (java-return (if (dex-if-gtz (dex-array-length (java-field "list" "[Ljava/util/Locale;")))
                   (dex-aget-object (java-field "list" "[Ljava/util/Locale;") 0)
                   0)))
  (:method "toLanguageTags" "()Ljava/lang/String;" () (:public)
    (let ((b (java-new "Ljava/lang/StringBuilder;" "()V")))
      (java-for-each (l "[Ljava/util/Locale;" (java-field "list" "[Ljava/util/Locale;"))
        (dex-invoke-virtual
          (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "append"
            "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
            (if (dex-if-gtz (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "length" "()I"))
              (dex-const-string ",")
              (dex-const-string ""))) "Ljava/lang/StringBuilder;" "append"
          "(Ljava/lang/String;)Ljava/lang/StringBuilder;"
          (dex-invoke-virtual l "Ljava/util/Locale;" "toLanguageTag" "()Ljava/lang/String;")))
      (java-return (dex-invoke-virtual b "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;"))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((l 0))
      (block method
        (java-return (b2i (and
                            (java-instance l :self o)
                            (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals"
                                          "([Ljava/lang/Object;[Ljava/lang/Object;)Z"
                                          (java-field "list" "[Ljava/util/Locale;")
                                          (dex-iget-object l :self "list" "[Ljava/util/Locale;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Arrays;" "hashCode" "([Ljava/lang/Object;)I"
                   (java-field "list" "[Ljava/util/Locale;"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Arrays;" "toString" "([Ljava/lang/Object;)Ljava/lang/String;"
                   (java-field "list" "[Ljava/util/Locale;"))))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (dex-invoke-virtual this :self "toLanguageTags" "()Ljava/lang/String;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "EMPTY"
      :self (java-new :self "([Ljava/util/Locale;)V" (java-array "[Ljava/util/Locale;")))
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/LocaleList$1;" "()V"))))
(java-class "Landroid/os/LocaleList$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/LocaleList.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/LocaleList;" (in) (:public)
    (java-return (dex-invoke-static "Landroid/os/LocaleList;" "forLanguageTags"
                   "(Ljava/lang/String;)Landroid/os/LocaleList;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;"))))
  (:method "newArray" "(I)[Landroid/os/LocaleList;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/LocaleList;" size))))
(java-class "Landroid/os/Looper;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/Looper.java")
  (:field "threadLocal" "Ljava/lang/ThreadLocal;" (:static :final))
  (:field "mainLooper" "Landroid/os/Looper;" (:private :static))
  (:field "queue" "Landroid/os/MessageQueue;" (:final))
  (:field "thread" "Ljava/lang/Thread;" (:final))
  (:field "logging" "Landroid/util/Printer;" (:private))
  (:method "<init>" "(Z)V" (quit-allowed) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "queue" "Landroid/os/MessageQueue;"
      (java-new "Landroid/os/MessageQueue;" "(Z)V" quit-allowed))
    (java-set-field "thread" "Ljava/lang/Thread;"
      (dex-invoke-static "Ljava/lang/Thread;" "currentThread" "()Ljava/lang/Thread;")))
  (:method "prepare" "()V" () (:public :static) (dex-invoke-static :self "prepare" "(Z)V" 1))
  (:method "prepare" "(Z)V" (quit-allowed) (:private :static)
    (when (dex-if-nez (dex-check-cast
                        :self (dex-invoke-virtual
                                (dex-sget-object :self "threadLocal" "Ljava/lang/ThreadLocal;")
                                "Ljava/lang/ThreadLocal;" "get" "()Ljava/lang/Object;")))
      (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Only one Looper may be created per thread"))))
    (dex-invoke-virtual (dex-sget-object :self "threadLocal" "Ljava/lang/ThreadLocal;")
      "Ljava/lang/ThreadLocal;" "set" "(Ljava/lang/Object;)V" (java-new :self "(Z)V" quit-allowed)))
  (:method "prepareMainLooper" "()V" () (:public :static)
    (dex-invoke-static :self "prepare" "(Z)V" 0)
    (let ((%monitor-1 (dex-const-class :self)))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-nez (dex-sget-object :self "mainLooper" :self))
            (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                         (dex-const-string "The main Looper has already been prepared."))))
          (dex-sput-object :self "mainLooper"
            :self (dex-invoke-static :self "myLooper" "()Landroid/os/Looper;")))
        (dex-monitor-exit %monitor-1))))
  (:method "getMainLooper" "()Landroid/os/Looper;" () (:public :static)
    (let ((%monitor-1 (dex-const-class :self)))
      (dex-monitor-enter %monitor-1)
      (unwind-protect (java-return (dex-sget-object :self "mainLooper" :self)) (dex-monitor-exit %monitor-1))))
  (:method "loop" "()V" () (:public :static)
    (let ((me (dex-invoke-static :self "myLooper" "()Landroid/os/Looper;")))
      (when (dex-if-eqz me)
        (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                     (dex-const-string "No Looper; Looper.prepare() wasn't called on this thread."))))
      (block break-1
        (loop
          (block continue-2
            (when (not (dex-if-nez (dex-invoke-static :self "loopOnce" "(Landroid/os/Looper;)Z" me)))
              (java-return)))))))
  (:method "loopOnce" "(Landroid/os/Looper;)Z" (me) (:public :static)
    (let ((msg (dex-invoke-virtual (dex-iget-object me :self "queue" "Landroid/os/MessageQueue;")
                 "Landroid/os/MessageQueue;" "next" "()Landroid/os/Message;")))
      (when (dex-if-eqz msg) (java-return 0))
      (let ((log (dex-iget-object me :self "logging" "Landroid/util/Printer;")))
        (when (dex-if-nez log)
          (dex-invoke-interface log "Landroid/util/Printer;" "println" "(Ljava/lang/String;)V"
            (java-string ">>>>> Dispatching to "
              ("Ljava/lang/Object;" (dex-iget-object msg "Landroid/os/Message;" "target"
                                      "Landroid/os/Handler;")) " "
              ("Ljava/lang/Object;" (dex-iget-object msg "Landroid/os/Message;" "callback"
                                      "Ljava/lang/Runnable;")) ": "
              ("I" (dex-iget msg "Landroid/os/Message;" "what" "I")))))
        (dex-invoke-virtual (dex-iget-object msg "Landroid/os/Message;" "target" "Landroid/os/Handler;")
          "Landroid/os/Handler;" "dispatchMessage" "(Landroid/os/Message;)V" msg)
        (when (dex-if-nez log)
          (dex-invoke-interface log "Landroid/util/Printer;" "println" "(Ljava/lang/String;)V"
            (java-string "<<<<< Finished to "
              ("Ljava/lang/Object;" (dex-iget-object msg "Landroid/os/Message;" "target"
                                      "Landroid/os/Handler;")) " "
              ("Ljava/lang/Object;" (dex-iget-object msg "Landroid/os/Message;" "callback"
                                      "Ljava/lang/Runnable;")))))
        (java-return 1))))
  (:method "myLooper" "()Landroid/os/Looper;" () (:public :static)
    (java-return (dex-check-cast
                   :self (dex-invoke-virtual (dex-sget-object :self "threadLocal" "Ljava/lang/ThreadLocal;")
                           "Ljava/lang/ThreadLocal;" "get" "()Ljava/lang/Object;"))))
  (:method "myQueue" "()Landroid/os/MessageQueue;" () (:public :static)
    (java-return (dex-iget-object (dex-invoke-static :self "myLooper" "()Landroid/os/Looper;") :self "queue"
                   "Landroid/os/MessageQueue;")))
  (:method "isCurrentThread" "()Z" () (:public)
    (java-return (b2i (dex-if-eq
                        (dex-invoke-static "Ljava/lang/Thread;" "currentThread" "()Ljava/lang/Thread;")
                        (java-field "thread" "Ljava/lang/Thread;")))))
  (:method "setMessageLogging" "(Landroid/util/Printer;)V" (printer) (:public)
    (java-set-field "logging" "Landroid/util/Printer;" printer))
  (:method "quit" "()V" () (:public)
    (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;") "Landroid/os/MessageQueue;" "quit"
      "(Z)V" 0))
  (:method "quitSafely" "()V" () (:public)
    (dex-invoke-virtual (java-field "queue" "Landroid/os/MessageQueue;") "Landroid/os/MessageQueue;" "quit"
      "(Z)V" 1))
  (:method "getThread" "()Ljava/lang/Thread;" () (:public)
    (java-return (java-field "thread" "Ljava/lang/Thread;")))
  (:method "getQueue" "()Landroid/os/MessageQueue;" () (:public)
    (java-return (java-field "queue" "Landroid/os/MessageQueue;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "Looper ("
                   ("Ljava/lang/String;" (dex-invoke-virtual (java-field "thread" "Ljava/lang/Thread;")
                                           "Ljava/lang/Thread;" "getName" "()Ljava/lang/String;")) ", tid "
                   ("J" (dex-invoke-virtual (java-field "thread" "Ljava/lang/Thread;") "Ljava/lang/Thread;"
                          "threadId" "()J")) ") {"
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/lang/Integer;" "toHexString"
                                           "(I)Ljava/lang/String;"
                                           (dex-invoke-static "Ljava/lang/System;" "identityHashCode"
                                             "(Ljava/lang/Object;)I" this))) "}")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "threadLocal" "Ljava/lang/ThreadLocal;" (java-new "Ljava/lang/ThreadLocal;" "()V"))))
(java-class "Landroid/os/Message;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/os/Message.java")
  (:field "what" "I" (:public))
  (:field "arg1" "I" (:public))
  (:field "arg2" "I" (:public))
  (:field "obj" "Ljava/lang/Object;" (:public))
  (:field "replyTo" "Landroid/os/Messenger;" (:public))
  (:field "sendingUid" "I" (:public))
  (:field "when" "J")
  (:field "data" "Landroid/os/Bundle;")
  (:field "target" "Landroid/os/Handler;")
  (:field "callback" "Ljava/lang/Runnable;")
  (:field "next" "Landroid/os/Message;")
  (:field "asynchronous" "Z")
  (:field "inUse" "Z")
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "sendingUid" "I" -1))
  (:method "obtain" "()Landroid/os/Message;" () (:public :static) (java-return (java-new :self "()V")))
  (:method "obtain" "(Landroid/os/Message;)Landroid/os/Message;" (orig) (:public :static)
    (let ((m (dex-invoke-static :self "obtain" "()Landroid/os/Message;")))
      (dex-iput m :self "what" "I" (dex-iget orig :self "what" "I"))
      (dex-iput m :self "arg1" "I" (dex-iget orig :self "arg1" "I"))
      (dex-iput m :self "arg2" "I" (dex-iget orig :self "arg2" "I"))
      (dex-iput-object m :self "obj" "Ljava/lang/Object;"
        (dex-iget-object orig :self "obj" "Ljava/lang/Object;"))
      (dex-iput-object m :self "replyTo" "Landroid/os/Messenger;"
        (dex-iget-object orig :self "replyTo" "Landroid/os/Messenger;"))
      (dex-iput m :self "sendingUid" "I" (dex-iget orig :self "sendingUid" "I"))
      (when (dex-if-nez (dex-iget-object orig :self "data" "Landroid/os/Bundle;"))
        (dex-iput-object m :self "data" "Landroid/os/Bundle;"
          (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V"
            (dex-iget-object orig :self "data" "Landroid/os/Bundle;"))))
      (dex-iput-object m :self "target" "Landroid/os/Handler;"
        (dex-iget-object orig :self "target" "Landroid/os/Handler;"))
      (dex-iput-object m :self "callback" "Ljava/lang/Runnable;"
        (dex-iget-object orig :self "callback" "Ljava/lang/Runnable;"))
      (java-return m)))
  (:method "obtain" "(Landroid/os/Handler;)Landroid/os/Message;" (h) (:public :static)
    (let ((m (dex-invoke-static :self "obtain" "()Landroid/os/Message;")))
      (dex-iput-object m :self "target" "Landroid/os/Handler;" h)
      (java-return m)))
  (:method "obtain" "(Landroid/os/Handler;Ljava/lang/Runnable;)Landroid/os/Message;" (h callback)
      (:public :static)
    (let ((m (dex-invoke-static :self "obtain" "(Landroid/os/Handler;)Landroid/os/Message;" h)))
      (dex-iput-object m :self "callback" "Ljava/lang/Runnable;" callback)
      (java-return m)))
  (:method "obtain" "(Landroid/os/Handler;I)Landroid/os/Message;" (h what) (:public :static)
    (let ((m (dex-invoke-static :self "obtain" "(Landroid/os/Handler;)Landroid/os/Message;" h)))
      (dex-iput m :self "what" "I" what)
      (java-return m)))
  (:method "obtain" "(Landroid/os/Handler;ILjava/lang/Object;)Landroid/os/Message;" (h what obj)
      (:public :static)
    (let ((m (dex-invoke-static :self "obtain" "(Landroid/os/Handler;I)Landroid/os/Message;" h what)))
      (dex-iput-object m :self "obj" "Ljava/lang/Object;" obj)
      (java-return m)))
  (:method "obtain" "(Landroid/os/Handler;III)Landroid/os/Message;" (h what arg1 arg2) (:public :static)
    (let ((m (dex-invoke-static :self "obtain" "(Landroid/os/Handler;I)Landroid/os/Message;" h what)))
      (dex-iput m :self "arg1" "I" arg1)
      (dex-iput m :self "arg2" "I" arg2)
      (java-return m)))
  (:method "obtain" "(Landroid/os/Handler;IIILjava/lang/Object;)Landroid/os/Message;" (h what arg1 arg2 obj)
      (:public :static)
    (let ((m (dex-invoke-static :self "obtain" "(Landroid/os/Handler;III)Landroid/os/Message;" h what arg1
               arg2)))
      (dex-iput-object m :self "obj" "Ljava/lang/Object;" obj)
      (java-return m)))
  (:method "recycle" "()V" () (:public))
  (:method "getWhen" "()J" () (:public) (java-return (java-field "when" "J")))
  (:method "setTarget" "(Landroid/os/Handler;)V" (target) (:public)
    (java-set-field "target" "Landroid/os/Handler;" target))
  (:method "getTarget" "()Landroid/os/Handler;" () (:public)
    (java-return (java-field "target" "Landroid/os/Handler;")))
  (:method "getCallback" "()Ljava/lang/Runnable;" () (:public)
    (java-return (java-field "callback" "Ljava/lang/Runnable;")))
  (:method "getData" "()Landroid/os/Bundle;" () (:public)
    (when (dex-if-eqz (java-field "data" "Landroid/os/Bundle;"))
      (java-set-field "data" "Landroid/os/Bundle;" (java-new "Landroid/os/Bundle;" "()V")))
    (java-return (java-field "data" "Landroid/os/Bundle;")))
  (:method "peekData" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "data" "Landroid/os/Bundle;")))
  (:method "setData" "(Landroid/os/Bundle;)V" (data) (:public)
    (java-set-field "data" "Landroid/os/Bundle;" data))
  (:method "sendToTarget" "()V" () (:public)
    (dex-invoke-virtual (java-field "target" "Landroid/os/Handler;") "Landroid/os/Handler;" "sendMessage"
      "(Landroid/os/Message;)Z" this))
  (:method "isAsynchronous" "()Z" () (:public) (java-return (java-field "asynchronous" "Z")))
  (:method "setAsynchronous" "(Z)V" (async) (:public) (java-set-field "asynchronous" "Z" async))
  (:method "copyFrom" "(Landroid/os/Message;)V" (o) (:public)
    (java-set-field "what" "I" (dex-iget o :self "what" "I"))
    (java-set-field "arg1" "I" (dex-iget o :self "arg1" "I"))
    (java-set-field "arg2" "I" (dex-iget o :self "arg2" "I"))
    (java-set-field "obj" "Ljava/lang/Object;" (dex-iget-object o :self "obj" "Ljava/lang/Object;"))
    (java-set-field "replyTo" "Landroid/os/Messenger;"
      (dex-iget-object o :self "replyTo" "Landroid/os/Messenger;"))
    (java-set-field "sendingUid" "I" (dex-iget o :self "sendingUid" "I"))
    (java-set-field "data" "Landroid/os/Bundle;"
      (if (dex-if-nez (dex-iget-object o :self "data" "Landroid/os/Bundle;"))
        (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V"
          (dex-iget-object o :self "data" "Landroid/os/Bundle;"))
        0)))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "what" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "arg1" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "arg2" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeBundle" "(Landroid/os/Bundle;)V"
      (java-field "data" "Landroid/os/Bundle;")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "{ when="
                   ("J" (dex-sub-long (java-field "when" "J")
                          (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J"))) "ms what="
                   ("I" (java-field "what" "I")) " target="
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "target" "Landroid/os/Handler;"))
                                           (dex-invoke-virtual
                                             (dex-invoke-virtual (java-field "target" "Landroid/os/Handler;")
                                               "Landroid/os/Handler;" "getClass" "()Ljava/lang/Class;")
                                             "Ljava/lang/Class;" "getName" "()Ljava/lang/String;")
                                           0))
                   ("Ljava/lang/String;" (if (dex-if-nez (java-field "callback" "Ljava/lang/Runnable;"))
                                           (java-string " callback="
                                             ("Ljava/lang/Object;" (java-field "callback"
                                                                     "Ljava/lang/Runnable;")))
                                           (dex-const-string ""))) " }")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/Message$1;" "()V"))))
(java-class "Landroid/os/Message$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/Message.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/Message;" (in) (:public)
    (let ((m (dex-invoke-static "Landroid/os/Message;" "obtain" "()Landroid/os/Message;")))
      (dex-iput m "Landroid/os/Message;" "what" "I"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I"))
      (dex-iput m "Landroid/os/Message;" "arg1" "I"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I"))
      (dex-iput m "Landroid/os/Message;" "arg2" "I"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I"))
      (dex-iput-object m "Landroid/os/Message;" "data" "Landroid/os/Bundle;"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readBundle"
          "(Ljava/lang/ClassLoader;)Landroid/os/Bundle;" 0))
      (java-return m)))
  (:method "newArray" "(I)[Landroid/os/Message;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/Message;" size))))
(java-class "Landroid/os/MessageQueue;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/MessageQueue.java")
  (:field "MONITOR" "Landroid/os/MessageQueue$Waiter;" (:static :final))
  (:field "quitAllowed" "Z" (:private :final))
  (:field "messages" "Landroid/os/Message;" (:private))
  (:field "quitting" "Z" (:private))
  (:field "nextBarrierToken" "I" (:private))
  (:field "idleHandlers" "Ljava/util/ArrayList;" (:private :final))
  (:field "waiter" "Landroid/os/MessageQueue$Waiter;" (:private))
  (:field "blocked" "Z" (:private))
  (:method "<init>" "(Z)V" (quit-allowed) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "idleHandlers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "waiter" "Landroid/os/MessageQueue$Waiter;"
      (dex-sget-object :self "MONITOR" "Landroid/os/MessageQueue$Waiter;"))
    (java-set-field "quitAllowed" "Z" quit-allowed))
  (:method "setWaiter" "(Landroid/os/MessageQueue$Waiter;)V" (w) (:public :synchronized)
    (java-set-field "waiter" "Landroid/os/MessageQueue$Waiter;"
      (if (dex-if-nez w) w (dex-sget-object :self "MONITOR" "Landroid/os/MessageQueue$Waiter;"))))
  (:method "isIdle" "()Z" () (:public :synchronized)
    (java-return (b2i (or
                        (dex-if-eqz (java-field "messages" "Landroid/os/Message;"))
                        (dex-if-ltz (dex-cmp-long
                                      (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")
                                      (dex-iget-wide (java-field "messages" "Landroid/os/Message;")
                                        "Landroid/os/Message;" "when" "J")))))))
  (:method "addIdleHandler" "(Landroid/os/MessageQueue$IdleHandler;)V" (handler) (:public)
    (when (dex-if-eqz handler)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Can't add a null IdleHandler"))))
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "idleHandlers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
          "(Ljava/lang/Object;)Z" handler)
        (dex-monitor-exit %monitor-1))))
  (:method "removeIdleHandler" "(Landroid/os/MessageQueue$IdleHandler;)V" (handler) (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-virtual (java-field "idleHandlers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
          "remove" "(Ljava/lang/Object;)Z" handler)
        (dex-monitor-exit %monitor-1))))
  (:method "addOnFileDescriptorEventListener"
      "(Ljava/io/FileDescriptor;ILandroid/os/MessageQueue$OnFileDescriptorEventListener;)V"
      (fd events listener) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "snx: MessageQueue file descriptor events"))))
  (:method "removeOnFileDescriptorEventListener" "(Ljava/io/FileDescriptor;)V" (fd) (:public))
  (:method "next" "()Landroid/os/Message;" () ()
    (let ((pending-idle -1))
      (let ((timeout (dex-int-to-long 0)))
        (block break-1
          (loop
            (block continue-2
              (let ((idle 0))
                (let ((%monitor-3 this))
                  (dex-monitor-enter %monitor-3)
                  (unwind-protect
                    (progn
                      (when (and
                              (dex-if-nez (dex-cmp-long timeout (dex-int-to-long 0)))
                              (not (dex-if-nez (java-field "quitting" "Z"))))
                        (progn
                          (java-set-field "blocked" "Z" 1)
                          (dex-try
                            (dex-invoke-interface (java-field "waiter" "Landroid/os/MessageQueue$Waiter;")
                              "Landroid/os/MessageQueue$Waiter;" "await" "(Landroid/os/MessageQueue;J)V" this
                              timeout)
                            (:catch ("Ljava/lang/InterruptedException;") e)
                            (:finally (java-set-field "blocked" "Z" 0)))))
                      (when (dex-if-nez (java-field "quitting" "Z")) (java-return 0))
                      (let ((now (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")))
                        (let ((prev 0))
                          (let ((msg (java-field "messages" "Landroid/os/Message;")))
                            (when (and
                                    (dex-if-nez msg)
                                    (dex-if-eqz (dex-iget-object msg "Landroid/os/Message;" "target"
                                                  "Landroid/os/Handler;")))
                              (block break-4
                                (loop
                                  (block continue-5
                                    (progn
                                      (setq prev msg)
                                      (setq msg (dex-iget-object msg "Landroid/os/Message;" "next"
                                                  "Landroid/os/Message;"))))
                                  (unless (and
                                            (dex-if-nez msg)
                                            (not (dex-if-nez (dex-iget-boolean msg "Landroid/os/Message;"
                                                               "asynchronous" "Z"))))
                                    (return-from break-4)))))
                            (when (and
                                    (dex-if-nez msg)
                                    (dex-if-gez (dex-cmp-long now (dex-iget-wide msg "Landroid/os/Message;"
                                                                    "when" "J"))))
                              (progn
                                (if (dex-if-nez prev)
                                  (dex-iput-object prev "Landroid/os/Message;" "next" "Landroid/os/Message;"
                                    (dex-iget-object msg "Landroid/os/Message;" "next" "Landroid/os/Message;"))
                                  (java-set-field "messages" "Landroid/os/Message;"
                                    (dex-iget-object msg "Landroid/os/Message;" "next" "Landroid/os/Message;")))
                                (dex-iput-object msg "Landroid/os/Message;" "next" "Landroid/os/Message;" 0)
                                (dex-iput-boolean msg "Landroid/os/Message;" "inUse" "Z" 1)
                                (java-return msg)))
                            (setq timeout (if (dex-if-nez msg)
                                            (dex-sub-long
                                              (dex-iget-wide msg "Landroid/os/Message;" "when" "J") now)
                                            (dex-int-to-long -1)))
                            (when (and
                                    (dex-if-ltz pending-idle)
                                    (or
                                      (dex-if-eqz (java-field "messages" "Landroid/os/Message;"))
                                      (dex-if-ltz (dex-cmp-long now (dex-iget-wide
                                                                      (java-field "messages"
                                                                        "Landroid/os/Message;")
                                                                      "Landroid/os/Message;" "when" "J")))))
                              (setq pending-idle (dex-invoke-virtual
                                                   (java-field "idleHandlers" "Ljava/util/ArrayList;")
                                                   "Ljava/util/ArrayList;" "size" "()I")))
                            (when (dex-if-lez pending-idle) (return-from continue-2))
                            (setq idle (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                                         (java-field "idleHandlers" "Ljava/util/ArrayList;")))))))
                    (dex-monitor-exit %monitor-3)))
                (java-for-each (h "Ljava/util/ArrayList;" idle :as "Landroid/os/MessageQueue$IdleHandler;"
                                 :by dex-invoke-virtual)
                  (let ((keep 0))
                    (dex-try
                      (setq keep (dex-invoke-interface h "Landroid/os/MessageQueue$IdleHandler;" "queueIdle"
                                   "()Z"))
                      (:catch ("Ljava/lang/Throwable;") t%
                        (dex-invoke-static "Landroid/util/Log;" "wtf"
                          "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I"
                          (dex-const-string "MessageQueue") (dex-const-string "IdleHandler threw exception")
                          t%)
                        (setq keep 0)))
                    (when (not (dex-if-nez keep))
                      (let ((%monitor-8 this))
                        (dex-monitor-enter %monitor-8)
                        (unwind-protect
                          (dex-invoke-virtual (java-field "idleHandlers" "Ljava/util/ArrayList;")
                            "Ljava/util/ArrayList;" "remove" "(Ljava/lang/Object;)Z" h)
                          (dex-monitor-exit %monitor-8))))))
                (setq pending-idle 0)
                (setq timeout (dex-int-to-long 0)))))))))
  (:method "quit" "(Z)V" (safe) ()
    (when (not (dex-if-nez (java-field "quitAllowed" "Z")))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Main thread not allowed to quit."))))
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-nez (java-field "quitting" "Z")) (java-return))
          (java-set-field "quitting" "Z" 1)
          (if (dex-if-nez safe)
            (let ((now (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")))
              (let ((p (java-field "messages" "Landroid/os/Message;")))
                (let ((prev 0))
                  (java-loop ((and
                                (dex-if-nez p)
                                (dex-if-lez (dex-cmp-long (dex-iget-wide p "Landroid/os/Message;" "when" "J")
                                              now))))
                    (setq prev p)
                    (setq p (dex-iget-object p "Landroid/os/Message;" "next" "Landroid/os/Message;")))
                  (if (dex-if-nez prev)
                    (dex-iput-object prev "Landroid/os/Message;" "next" "Landroid/os/Message;" 0)
                    (java-set-field "messages" "Landroid/os/Message;" 0)))))
            (java-set-field "messages" "Landroid/os/Message;" 0))
          (dex-invoke-interface (java-field "waiter" "Landroid/os/MessageQueue$Waiter;")
            "Landroid/os/MessageQueue$Waiter;" "wake" "(Landroid/os/MessageQueue;)V" this))
        (dex-monitor-exit %monitor-1))))
  (:method "postSyncBarrier" "()I" () (:public)
    (java-return (dex-invoke-direct this :self "postSyncBarrier" "(J)I"
                   (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J"))))
  (:method "postSyncBarrier" "(J)I" (when) (:private)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let ((token (let* ((%old-2 (java-field "nextBarrierToken" "I")) (%new-3 (dex-add-int %old-2 1)))
                       (java-set-field "nextBarrierToken" "I" %new-3)
                       %old-2)))
          (let ((msg (dex-invoke-static "Landroid/os/Message;" "obtain" "()Landroid/os/Message;")))
            (dex-iput-boolean msg "Landroid/os/Message;" "inUse" "Z" 1)
            (dex-iput-wide msg "Landroid/os/Message;" "when" "J" when)
            (dex-iput msg "Landroid/os/Message;" "arg1" "I" token)
            (let ((prev 0))
              (let ((p (java-field "messages" "Landroid/os/Message;")))
                (when (dex-if-nez (dex-cmp-long when (dex-int-to-long 0)))
                  (java-loop ((and
                                (dex-if-nez p)
                                (dex-if-lez (dex-cmp-long (dex-iget-wide p "Landroid/os/Message;" "when" "J")
                                              when))))
                    (setq prev p)
                    (setq p (dex-iget-object p "Landroid/os/Message;" "next" "Landroid/os/Message;"))))
                (dex-iput-object msg "Landroid/os/Message;" "next" "Landroid/os/Message;" p)
                (if (dex-if-nez prev)
                  (dex-iput-object prev "Landroid/os/Message;" "next" "Landroid/os/Message;" msg)
                  (java-set-field "messages" "Landroid/os/Message;" msg))
                (java-return token)))))
        (dex-monitor-exit %monitor-1))))
  (:method "removeSyncBarrier" "(I)V" (token) (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let ((prev 0))
          (let ((p (java-field "messages" "Landroid/os/Message;")))
            (java-loop ((and
                          (dex-if-nez p)
                          (or
                            (dex-if-nez (dex-iget-object p "Landroid/os/Message;" "target"
                                          "Landroid/os/Handler;"))
                            (dex-if-ne (dex-iget p "Landroid/os/Message;" "arg1" "I") token))))
              (setq prev p)
              (setq p (dex-iget-object p "Landroid/os/Message;" "next" "Landroid/os/Message;")))
            (when (dex-if-eqz p)
              (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                           (dex-const-string
                             "The specified message queue synchronization barrier token has not been posted or has already been removed."))))
            (if (dex-if-nez prev)
              (dex-iput-object prev "Landroid/os/Message;" "next" "Landroid/os/Message;"
                (dex-iget-object p "Landroid/os/Message;" "next" "Landroid/os/Message;"))
              (java-set-field "messages" "Landroid/os/Message;"
                (dex-iget-object p "Landroid/os/Message;" "next" "Landroid/os/Message;")))
            (dex-invoke-interface (java-field "waiter" "Landroid/os/MessageQueue$Waiter;")
              "Landroid/os/MessageQueue$Waiter;" "wake" "(Landroid/os/MessageQueue;)V" this)))
        (dex-monitor-exit %monitor-1))))
  (:method "enqueueMessage" "(Landroid/os/Message;J)Z" (msg when) ()
    (when (dex-if-eqz (dex-iget-object msg "Landroid/os/Message;" "target" "Landroid/os/Handler;"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Message must have a target."))))
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-nez (java-field "quitting" "Z"))
            (progn
              (dex-invoke-static "Landroid/util/Log;" "w" "(Ljava/lang/String;Ljava/lang/String;)I"
                (dex-const-string "MessageQueue")
                (java-string
                  ("Ljava/lang/Object;" (dex-iget-object msg "Landroid/os/Message;" "target"
                                          "Landroid/os/Handler;"))
                  " sending message to a Handler on a dead thread"))
              (java-return 0)))
          (dex-iput-boolean msg "Landroid/os/Message;" "inUse" "Z" 1)
          (dex-iput-wide msg "Landroid/os/Message;" "when" "J" when)
          (let ((p (java-field "messages" "Landroid/os/Message;")))
            (let ((prev 0))
              (if (or
                    (or (dex-if-eqz p) (dex-if-eqz (dex-cmp-long when (dex-int-to-long 0))))
                    (dex-if-ltz (dex-cmp-long when (dex-iget-wide p "Landroid/os/Message;" "when" "J"))))
                (progn
                  (dex-iput-object msg "Landroid/os/Message;" "next" "Landroid/os/Message;" p)
                  (java-set-field "messages" "Landroid/os/Message;" msg))
                (progn
                  (java-loop ((and
                                (dex-if-nez p)
                                (dex-if-lez (dex-cmp-long (dex-iget-wide p "Landroid/os/Message;" "when" "J")
                                              when))))
                    (setq prev p)
                    (setq p (dex-iget-object p "Landroid/os/Message;" "next" "Landroid/os/Message;")))
                  (dex-iput-object msg "Landroid/os/Message;" "next" "Landroid/os/Message;" p)
                  (dex-iput-object prev "Landroid/os/Message;" "next" "Landroid/os/Message;" msg)))
              (dex-invoke-interface (java-field "waiter" "Landroid/os/MessageQueue$Waiter;")
                "Landroid/os/MessageQueue$Waiter;" "wake" "(Landroid/os/MessageQueue;)V" this))))
        (dex-monitor-exit %monitor-1)))
    (java-return 1))
  (:method "hasMessages" "(Landroid/os/Handler;ILjava/lang/Object;)Z" (h what object) ()
    (when (dex-if-eqz h) (java-return 0))
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (let* ((p (java-field "messages" "Landroid/os/Message;")))
            (java-loop ((dex-if-nez p)
                        (setq p (dex-iget-object p "Landroid/os/Message;" "next" "Landroid/os/Message;")))
              (when (and
                      (and
                        (dex-if-eq (dex-iget-object p "Landroid/os/Message;" "target" "Landroid/os/Handler;")
                          h)
                        (dex-if-eq (dex-iget p "Landroid/os/Message;" "what" "I") what))
                      (or
                        (dex-if-eqz object)
                        (dex-if-eq (dex-iget-object p "Landroid/os/Message;" "obj" "Ljava/lang/Object;")
                          object)))
                (java-return 1))))
          (java-return 0))
        (dex-monitor-exit %monitor-1))))
  (:method "hasMessages" "(Landroid/os/Handler;Ljava/lang/Runnable;Ljava/lang/Object;)Z" (h r object) ()
    (when (dex-if-eqz h) (java-return 0))
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (let* ((p (java-field "messages" "Landroid/os/Message;")))
            (java-loop ((dex-if-nez p)
                        (setq p (dex-iget-object p "Landroid/os/Message;" "next" "Landroid/os/Message;")))
              (when (and
                      (and
                        (dex-if-eq (dex-iget-object p "Landroid/os/Message;" "target" "Landroid/os/Handler;")
                          h)
                        (dex-if-eq
                          (dex-iget-object p "Landroid/os/Message;" "callback" "Ljava/lang/Runnable;") r))
                      (or
                        (dex-if-eqz object)
                        (dex-if-eq (dex-iget-object p "Landroid/os/Message;" "obj" "Ljava/lang/Object;")
                          object)))
                (java-return 1))))
          (java-return 0))
        (dex-monitor-exit %monitor-1))))
  (:method "hasMessages" "(Landroid/os/Handler;)Z" (h) ()
    (when (dex-if-eqz h) (java-return 0))
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (let* ((p (java-field "messages" "Landroid/os/Message;")))
            (java-loop ((dex-if-nez p)
                        (setq p (dex-iget-object p "Landroid/os/Message;" "next" "Landroid/os/Message;")))
              (when (dex-if-eq (dex-iget-object p "Landroid/os/Message;" "target" "Landroid/os/Handler;") h)
                (java-return 1))))
          (java-return 0))
        (dex-monitor-exit %monitor-1))))
  (:method "removeMatching" "(Landroid/os/MessageQueue$Match;)V" (match) ()
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let ((prev 0))
          (let ((p (java-field "messages" "Landroid/os/Message;")))
            (java-loop ((dex-if-nez p))
              (let ((n (dex-iget-object p "Landroid/os/Message;" "next" "Landroid/os/Message;")))
                (if (and
                      (dex-if-nez (dex-iget-object p "Landroid/os/Message;" "target" "Landroid/os/Handler;"))
                      (dex-if-nez (dex-invoke-interface match "Landroid/os/MessageQueue$Match;" "test"
                                    "(Landroid/os/Message;)Z" p)))
                  (if (dex-if-nez prev)
                    (dex-iput-object prev "Landroid/os/Message;" "next" "Landroid/os/Message;" n)
                    (java-set-field "messages" "Landroid/os/Message;" n))
                  (setq prev p))
                (setq p n)))))
        (dex-monitor-exit %monitor-1))))
  (:method "removeMessages" "(Landroid/os/Handler;ILjava/lang/Object;)V" (h what object) ()
    (when (dex-if-nez h)
      (dex-invoke-virtual this :self "removeMatching" "(Landroid/os/MessageQueue$Match;)V"
        (dex-invoke-custom "Landroid/os/MessageQueue$Match;" "test" "(Landroid/os/Message;)Z"
          (:invoke-static :self "lambda$removeMessages$0"
            "(Landroid/os/Handler;ILjava/lang/Object;Landroid/os/Message;)Z") h what object))))
  (:method "removeMessages" "(Landroid/os/Handler;Ljava/lang/Runnable;Ljava/lang/Object;)V" (h r object) ()
    (when (and (dex-if-nez h) (dex-if-nez r))
      (dex-invoke-virtual this :self "removeMatching" "(Landroid/os/MessageQueue$Match;)V"
        (dex-invoke-custom "Landroid/os/MessageQueue$Match;" "test" "(Landroid/os/Message;)Z"
          (:invoke-static :self "lambda$removeMessages$1"
            "(Landroid/os/Handler;Ljava/lang/Runnable;Ljava/lang/Object;Landroid/os/Message;)Z") h r object))))
  (:method "removeCallbacksAndMessages" "(Landroid/os/Handler;Ljava/lang/Object;)V" (h object) ()
    (when (dex-if-nez h)
      (dex-invoke-virtual this :self "removeMatching" "(Landroid/os/MessageQueue$Match;)V"
        (dex-invoke-custom "Landroid/os/MessageQueue$Match;" "test" "(Landroid/os/Message;)Z"
          (:invoke-static :self "lambda$removeCallbacksAndMessages$2"
            "(Landroid/os/Handler;Ljava/lang/Object;Landroid/os/Message;)Z") h object))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "MONITOR" "Landroid/os/MessageQueue$Waiter;"
      (java-new "Landroid/os/MessageQueue$1;" "()V")))
  (:method "lambda$removeMessages$0" "(Landroid/os/Handler;ILjava/lang/Object;Landroid/os/Message;)Z"
      (h what object p) (:private :static :synthetic)
    (java-return (b2i (and
                        (and
                          (dex-if-eq
                            (dex-iget-object p "Landroid/os/Message;" "target" "Landroid/os/Handler;") h)
                          (dex-if-eq (dex-iget p "Landroid/os/Message;" "what" "I") what))
                        (or
                          (dex-if-eqz object)
                          (dex-if-eq (dex-iget-object p "Landroid/os/Message;" "obj" "Ljava/lang/Object;")
                            object))))))
  (:method "lambda$removeMessages$1"
      "(Landroid/os/Handler;Ljava/lang/Runnable;Ljava/lang/Object;Landroid/os/Message;)Z" (h r object p)
      (:private :static :synthetic)
    (java-return (b2i (and
                        (and
                          (dex-if-eq
                            (dex-iget-object p "Landroid/os/Message;" "target" "Landroid/os/Handler;") h)
                          (dex-if-eq
                            (dex-iget-object p "Landroid/os/Message;" "callback" "Ljava/lang/Runnable;") r))
                        (or
                          (dex-if-eqz object)
                          (dex-if-eq (dex-iget-object p "Landroid/os/Message;" "obj" "Ljava/lang/Object;")
                            object))))))
  (:method "lambda$removeCallbacksAndMessages$2"
      "(Landroid/os/Handler;Ljava/lang/Object;Landroid/os/Message;)Z" (h object p)
      (:private :static :synthetic)
    (java-return (b2i (and
                        (dex-if-eq (dex-iget-object p "Landroid/os/Message;" "target" "Landroid/os/Handler;")
                          h)
                        (or
                          (dex-if-eqz object)
                          (dex-if-eq (dex-iget-object p "Landroid/os/Message;" "obj" "Ljava/lang/Object;")
                            object)))))))
(java-class "Landroid/os/MessageQueue$Waiter;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/os/MessageQueue.java" :outer "Landroid/os/MessageQueue;")
  (:method "await" "(Landroid/os/MessageQueue;J)V" (queue timeout) (:public :abstract))
  (:method "wake" "(Landroid/os/MessageQueue;)V" (queue) (:public :abstract)))
(java-class "Landroid/os/MessageQueue$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/MessageQueue$Waiter;")
    :source "android/os/MessageQueue.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "await" "(Landroid/os/MessageQueue;J)V" (queue timeout) (:public)
    (if (dex-if-ltz (dex-cmp-long timeout (dex-int-to-long 0)))
      (dex-invoke-virtual queue "Landroid/os/MessageQueue;" "wait" "()V")
      (when (dex-if-gtz (dex-cmp-long timeout (dex-int-to-long 0)))
        (dex-invoke-virtual queue "Landroid/os/MessageQueue;" "wait" "(J)V" timeout))))
  (:method "wake" "(Landroid/os/MessageQueue;)V" (queue) (:public)
    (dex-invoke-virtual queue "Landroid/os/MessageQueue;" "notifyAll" "()V")))
(java-class "Landroid/os/MessageQueue$IdleHandler;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/os/MessageQueue.java" :outer "Landroid/os/MessageQueue;")
  (:method "queueIdle" "()Z" () (:public :abstract)))
(java-class "Landroid/os/MessageQueue$OnFileDescriptorEventListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/os/MessageQueue.java" :outer "Landroid/os/MessageQueue;")
  (:field "EVENT_INPUT" "I" (:public :static :final) 1)
  (:field "EVENT_OUTPUT" "I" (:public :static :final) 2)
  (:field "EVENT_ERROR" "I" (:public :static :final) 4)
  (:method "onFileDescriptorEvents" "(Ljava/io/FileDescriptor;I)I" (fd events) (:public :abstract)))
(java-class "Landroid/os/MessageQueue$Match;"
  (:super "Ljava/lang/Object;" :access (:static :abstract :interface) :source "android/os/MessageQueue.java"
    :outer "Landroid/os/MessageQueue;")
  (:method "test" "(Landroid/os/Message;)Z" (m) (:public :abstract)))
(java-class "Landroid/os/Messenger;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/os/Messenger.java")
  (:field "DESCRIPTOR" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "android.os.IMessenger"))
  (:field "SEND" "I" (:private :static :final) 1)
  (:field "binder" "Landroid/os/IBinder;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/os/Handler;)V" (target) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "binder" "Landroid/os/IBinder;"
      (java-new "Landroid/os/Messenger$MessengerBinder;" "(Landroid/os/Handler;)V" target)))
  (:method "<init>" "(Landroid/os/IBinder;)V" (target) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "binder" "Landroid/os/IBinder;" target))
  (:method "send" "(Landroid/os/Message;)V" (message) (:public)
    :form
    (let ((mb 0))
      (block method
        (when (java-instance mb "Landroid/os/Messenger$MessengerBinder;"
                (java-field "binder" "Landroid/os/IBinder;"))
          (progn
            (dex-invoke-virtual
              (dex-iget-object mb "Landroid/os/Messenger$MessengerBinder;" "target" "Landroid/os/Handler;")
              "Landroid/os/Handler;" "sendMessage" "(Landroid/os/Message;)Z" message)
            (java-return)))
        (let ((data (dex-invoke-static "Landroid/os/Parcel;" "obtain" "()Landroid/os/Parcel;")))
          (dex-invoke-virtual data "Landroid/os/Parcel;" "writeInterfaceToken" "(Ljava/lang/String;)V"
            (dex-sget-object :self "DESCRIPTOR" "Ljava/lang/String;"))
          (dex-invoke-virtual data "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" message)
          (dex-invoke-interface (java-field "binder" "Landroid/os/IBinder;") "Landroid/os/IBinder;" "transact"
            "(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z" (dex-sget :self "SEND" "I") data 0
            (dex-sget "Landroid/os/IBinder;" "FLAG_ONEWAY" "I"))))))
  (:method "getBinder" "()Landroid/os/IBinder;" () (:public)
    (java-return (java-field "binder" "Landroid/os/IBinder;")))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((m 0))
      (block method
        (java-return (b2i (and
                            (java-instance m :self o)
                            (dex-if-nez (dex-invoke-interface
                                          (dex-iget-object m :self "binder" "Landroid/os/IBinder;")
                                          "Landroid/os/IBinder;" "equals" "(Ljava/lang/Object;)Z"
                                          (java-field "binder" "Landroid/os/IBinder;")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "binder" "Landroid/os/IBinder;") "Landroid/os/IBinder;"
                   "hashCode" "()I")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeStrongBinder" "(Landroid/os/IBinder;)V"
      (java-field "binder" "Landroid/os/IBinder;")))
  (:method "writeMessengerOrNullToParcel" "(Landroid/os/Messenger;Landroid/os/Parcel;)V" (messenger out)
      (:public :static)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeStrongBinder" "(Landroid/os/IBinder;)V"
      (if (dex-if-nez messenger) (dex-iget-object messenger :self "binder" "Landroid/os/IBinder;") 0)))
  (:method "readMessengerOrNullFromParcel" "(Landroid/os/Parcel;)Landroid/os/Messenger;" (in)
      (:public :static)
    (let ((b (dex-invoke-virtual in "Landroid/os/Parcel;" "readStrongBinder" "()Landroid/os/IBinder;")))
      (java-return (if (dex-if-nez b) (java-new :self "(Landroid/os/IBinder;)V" b) 0))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/Messenger$1;" "()V"))))
(java-class "Landroid/os/Messenger$MessengerBinder;"
  (:super "Landroid/os/Binder;" :access (:private :static :final) :source "android/os/Messenger.java"
    :outer "Landroid/os/Messenger;")
  (:field "target" "Landroid/os/Handler;" (:final))
  (:method "<init>" "(Landroid/os/Handler;)V" (target) (:constructor)
    (dex-invoke-direct this "Landroid/os/Binder;" "<init>" "(Ljava/lang/String;)V"
      (dex-sget-object "Landroid/os/Messenger;" "DESCRIPTOR" "Ljava/lang/String;"))
    (java-set-field "target" "Landroid/os/Handler;" target))
  (:method "onTransact" "(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z" (code data reply flags) (:protected)
    (when (dex-if-ne code (dex-sget "Landroid/os/Messenger;" "SEND" "I"))
      (java-return (dex-invoke-super this "Landroid/os/Binder;" "onTransact"
                     "(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z" code data reply flags)))
    (dex-invoke-virtual data "Landroid/os/Parcel;" "enforceInterface" "(Ljava/lang/String;)V"
      (dex-sget-object "Landroid/os/Messenger;" "DESCRIPTOR" "Ljava/lang/String;"))
    (dex-invoke-virtual (java-field "target" "Landroid/os/Handler;") "Landroid/os/Handler;" "sendMessage"
      "(Landroid/os/Message;)Z"
      (dex-check-cast "Landroid/os/Message;"
        (dex-invoke-virtual data "Landroid/os/Parcel;" "readValue"
          "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0)))
    (java-return 1)))
(java-class "Landroid/os/Messenger$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/Messenger.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/Messenger;" (in) (:public)
    (let ((b (dex-invoke-virtual in "Landroid/os/Parcel;" "readStrongBinder" "()Landroid/os/IBinder;")))
      (java-return (if (dex-if-nez b) (java-new "Landroid/os/Messenger;" "(Landroid/os/IBinder;)V" b) 0))))
  (:method "newArray" "(I)[Landroid/os/Messenger;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/Messenger;" size))))
(java-class "Landroid/os/NetworkOnMainThreadException;"
  (:super "Landroid/util/AndroidRuntimeException;" :access (:public)
    :source "android/os/NetworkOnMainThreadException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidRuntimeException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidRuntimeException;" "<init>" "(Ljava/lang/String;)V" message))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (message cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidRuntimeException;" "<init>" "(Ljava/lang/String;)V" message)
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause))
  (:method "<init>" "(Ljava/lang/Exception;)V" (cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidRuntimeException;" "<init>" "(Ljava/lang/String;)V"
      (if (dex-if-nez cause)
        (dex-invoke-virtual cause "Ljava/lang/Exception;" "toString" "()Ljava/lang/String;")
        0))
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause)))
(java-class "Landroid/os/OperationCanceledException;"
  (:super "Ljava/lang/RuntimeException;" :access (:public)
    :source "android/os/OperationCanceledException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Ljava/lang/String;)V" 0))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "(Ljava/lang/String;)V"
      (if (dex-if-nez message) message (dex-const-string "The operation has been canceled.")))))
(java-class "Landroid/os/OutcomeReceiver;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/os/OutcomeReceiver.java")
  (:method "onResult" "(Ljava/lang/Object;)V" (result) (:public :abstract))
  (:method "onError" "(Ljava/lang/Throwable;)V" (error) (:public)))
(java-class "Landroid/os/Parcel;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/Parcel.java")
  (:field "data" "Ljava/nio/ByteBuffer;" (:private))
  (:field "size" "I" (:private))
  (:field "objects" "Ljava/util/ArrayList;" (:private :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "data" "Ljava/nio/ByteBuffer;"
      (dex-invoke-virtual
        (dex-invoke-static "Ljava/nio/ByteBuffer;" "allocate" "(I)Ljava/nio/ByteBuffer;" 256)
        "Ljava/nio/ByteBuffer;" "order" "(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;"
        (dex-sget-object "Ljava/nio/ByteOrder;" "LITTLE_ENDIAN" "Ljava/nio/ByteOrder;")))
    (java-set-field "objects" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "obtain" "()Landroid/os/Parcel;" () (:public :static) (java-return (java-new :self "()V")))
  (:method "obtain" "(Landroid/os/IBinder;)Landroid/os/Parcel;" (binder) (:public :static)
    (java-return (java-new :self "()V")))
  (:method "recycle" "()V" () (:public))
  (:method "dataSize" "()I" () (:public) (java-return (java-field "size" "I")))
  (:method "dataAvail" "()I" () (:public)
    (java-return (dex-sub-int (java-field "size" "I")
                   (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                     "position" "()I"))))
  (:method "dataPosition" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                   "position" "()I")))
  (:method "dataCapacity" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                   "capacity" "()I")))
  (:method "setDataSize" "(I)V" (n) (:public)
    (dex-invoke-direct this :self "ensure" "(I)V" n)
    (java-set-field "size" "I" n)
    (when (dex-if-gt
            (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
              "()I") n)
      (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
        "(I)Ljava/nio/ByteBuffer;" n)))
  (:method "setDataPosition" "(I)V" (pos) (:public)
    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
      "(I)Ljava/nio/ByteBuffer;"
      (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" pos
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "capacity"
          "()I"))))
  (:method "setDataCapacity" "(I)V" (n) (:public) (dex-invoke-direct this :self "ensure" "(I)V" n))
  (:method "hasFileDescriptors" "()Z" () (:public) (java-return 0))
  (:method "marshall" "()[B" () (:public)
    (let ((out (dex-new-array "[B" (java-field "size" "I"))))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "array" "()[B")
        0 out 0 (java-field "size" "I"))
      (java-return out)))
  (:method "unmarshall" "([BII)V" (bytes offset length) (:public)
    (java-set-field "data" "Ljava/nio/ByteBuffer;"
      (dex-invoke-virtual
        (dex-invoke-static "Ljava/nio/ByteBuffer;" "allocate" "(I)Ljava/nio/ByteBuffer;"
          (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" length 16)) "Ljava/nio/ByteBuffer;" "order"
        "(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;"
        (dex-sget-object "Ljava/nio/ByteOrder;" "LITTLE_ENDIAN" "Ljava/nio/ByteOrder;")))
    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "put"
      "([BII)Ljava/nio/ByteBuffer;" bytes offset length)
    (java-set-field "size" "I" length)
    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
      "(I)Ljava/nio/ByteBuffer;" 0))
  (:method "appendFrom" "(Landroid/os/Parcel;II)V" (parcel offset length) (:public)
    (dex-invoke-direct this :self "ensure" "(I)V"
      (dex-add-int
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
          "()I") length))
    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "put"
      "([BII)Ljava/nio/ByteBuffer;"
      (dex-invoke-virtual (dex-iget-object parcel :self "data" "Ljava/nio/ByteBuffer;")
        "Ljava/nio/ByteBuffer;" "array" "()[B") offset length)
    (dex-invoke-direct this :self "grow" "()V"))
  (:method "ensure" "(I)V" (need) (:private)
    (when (dex-if-le need (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;")
                            "Ljava/nio/ByteBuffer;" "capacity" "()I"))
      (java-return))
    (let ((bigger (dex-invoke-virtual
                    (dex-invoke-static "Ljava/nio/ByteBuffer;" "allocate" "(I)Ljava/nio/ByteBuffer;"
                      (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" need
                        (dex-mul-int
                          (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;")
                            "Ljava/nio/ByteBuffer;" "capacity" "()I") 2))) "Ljava/nio/ByteBuffer;" "order"
                    "(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;"
                    (dex-sget-object "Ljava/nio/ByteOrder;" "LITTLE_ENDIAN" "Ljava/nio/ByteOrder;"))))
      (let ((pos (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                   "position" "()I")))
        (dex-invoke-virtual bigger "Ljava/nio/ByteBuffer;" "put" "([BII)Ljava/nio/ByteBuffer;"
          (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "array"
            "()[B") 0 (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" (java-field "size" "I") pos))
        (dex-invoke-virtual bigger "Ljava/nio/ByteBuffer;" "position" "(I)Ljava/nio/ByteBuffer;" pos)
        (java-set-field "data" "Ljava/nio/ByteBuffer;" bigger))))
  (:method "grow" "()V" () (:private)
    (when (dex-if-gt
            (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
              "()I") (java-field "size" "I"))
      (java-set-field "size" "I"
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
          "()I"))))
  (:method "pad" "()V" () (:private)
    (java-loop ((dex-if-nez (dex-and-int
                              (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;")
                                "Ljava/nio/ByteBuffer;" "position" "()I") 3)))
      (dex-invoke-direct this :self "ensure" "(I)V"
        (dex-add-int
          (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
            "()I") 1))
      (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "put"
        "(B)Ljava/nio/ByteBuffer;" (dex-int-to-byte 0)))
    (dex-invoke-direct this :self "grow" "()V"))
  (:method "writeInterfaceToken" "(Ljava/lang/String;)V" (name) (:public)
    (dex-invoke-virtual this :self "writeInt" "(I)V" 0)
    (dex-invoke-virtual this :self "writeString" "(Ljava/lang/String;)V" name))
  (:method "enforceInterface" "(Ljava/lang/String;)V" (name) (:public)
    (dex-invoke-virtual this :self "readInt" "()I")
    (let ((token (dex-invoke-virtual this :self "readString" "()Ljava/lang/String;")))
      (when (and
              (dex-if-nez name)
              (not (dex-if-nez (dex-invoke-virtual name "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                 token))))
        (dex-throw (java-new "Ljava/lang/SecurityException;" "(Ljava/lang/String;)V"
                     (dex-const-string "Binder invocation to an incorrect interface"))))))
  (:method "writeNoException" "()V" () (:public) (dex-invoke-virtual this :self "writeInt" "(I)V" 0))
  (:method "readException" "()V" () (:public)
    (let ((code (dex-invoke-virtual this :self "readInt" "()I")))
      (when (dex-if-nez code)
        (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                     (java-string "snx: Parcel exception " ("I" code) ": "
                       ("Ljava/lang/String;" (dex-invoke-virtual this :self "readString"
                                               "()Ljava/lang/String;"))))))))
  (:method "writeByte" "(B)V" (v) (:public) (dex-invoke-virtual this :self "writeInt" "(I)V" v))
  (:method "writeBoolean" "(Z)V" (v) (:public)
    (dex-invoke-virtual this :self "writeInt" "(I)V" (if (dex-if-nez v) 1 0)))
  (:method "writeInt" "(I)V" (v) (:public)
    (dex-invoke-direct this :self "ensure" "(I)V"
      (dex-add-int
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
          "()I") 4))
    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "putInt"
      "(I)Ljava/nio/ByteBuffer;" v)
    (dex-invoke-direct this :self "grow" "()V"))
  (:method "writeLong" "(J)V" (v) (:public)
    (dex-invoke-direct this :self "ensure" "(I)V"
      (dex-add-int
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
          "()I") 8))
    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "putLong"
      "(J)Ljava/nio/ByteBuffer;" v)
    (dex-invoke-direct this :self "grow" "()V"))
  (:method "writeFloat" "(F)V" (v) (:public)
    (dex-invoke-direct this :self "ensure" "(I)V"
      (dex-add-int
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
          "()I") 4))
    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "putFloat"
      "(F)Ljava/nio/ByteBuffer;" v)
    (dex-invoke-direct this :self "grow" "()V"))
  (:method "writeDouble" "(D)V" (v) (:public)
    (dex-invoke-direct this :self "ensure" "(I)V"
      (dex-add-int
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
          "()I") 8))
    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "putDouble"
      "(D)Ljava/nio/ByteBuffer;" v)
    (dex-invoke-direct this :self "grow" "()V"))
  (:method "writeString" "(Ljava/lang/String;)V" (s) (:public)
    (when (dex-if-eqz s) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V"
      (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I"))
    (dex-invoke-direct this :self "ensure" "(I)V"
      (dex-add-int
        (dex-add-int
          (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
            "()I") (dex-mul-int 2 (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I"))) 2))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual s "Ljava/lang/String;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "putChar"
          "(C)Ljava/nio/ByteBuffer;" (dex-invoke-virtual s "Ljava/lang/String;" "charAt" "(I)C" i))))
    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "putChar"
      "(C)Ljava/nio/ByteBuffer;" (dex-int-to-char 0))
    (dex-invoke-direct this :self "pad" "()V"))
  (:method "writeString8" "(Ljava/lang/String;)V" (s) (:public)
    (dex-invoke-virtual this :self "writeString" "(Ljava/lang/String;)V" s))
  (:method "writeString16" "(Ljava/lang/String;)V" (s) (:public)
    (dex-invoke-virtual this :self "writeString" "(Ljava/lang/String;)V" s))
  (:method "writeCharSequence" "(Ljava/lang/CharSequence;)V" (s) (:public)
    (dex-invoke-virtual this :self "writeString" "(Ljava/lang/String;)V"
      (if (dex-if-nez s)
        (dex-invoke-interface s "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")
        0)))
  (:method "writeByteArray" "([B)V" (b) (:public)
    (dex-invoke-virtual this :self "writeByteArray" "([BII)V" b 0 (if (dex-if-nez b) (dex-array-length b) 0)))
  (:method "writeByteArray" "([BII)V" (b offset len) (:public)
    (when (dex-if-eqz b) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V" len)
    (dex-invoke-direct this :self "ensure" "(I)V"
      (dex-add-int
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "position"
          "()I") len))
    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "put"
      "([BII)Ljava/nio/ByteBuffer;" b offset len)
    (dex-invoke-direct this :self "pad" "()V"))
  (:method "writeBlob" "([B)V" (b) (:public) (dex-invoke-virtual this :self "writeByteArray" "([B)V" b))
  (:method "writeIntArray" "([I)V" (a) (:public)
    (when (dex-if-eqz a) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V" (dex-array-length a))
    (java-for-each (v "[I" a) (dex-invoke-virtual this :self "writeInt" "(I)V" v)))
  (:method "writeLongArray" "([J)V" (a) (:public)
    (when (dex-if-eqz a) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V" (dex-array-length a))
    (java-for-each (v "[J" a) (dex-invoke-virtual this :self "writeLong" "(J)V" v)))
  (:method "writeFloatArray" "([F)V" (a) (:public)
    (when (dex-if-eqz a) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V" (dex-array-length a))
    (java-for-each (v "[F" a) (dex-invoke-virtual this :self "writeFloat" "(F)V" v)))
  (:method "writeStringArray" "([Ljava/lang/String;)V" (a) (:public)
    (when (dex-if-eqz a) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V" (dex-array-length a))
    (java-for-each (v "[Ljava/lang/String;" a)
      (dex-invoke-virtual this :self "writeString" "(Ljava/lang/String;)V" v)))
  (:method "writeStringList" "(Ljava/util/List;)V" (list) (:public)
    (when (dex-if-eqz list) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V"
      (dex-invoke-interface list "Ljava/util/List;" "size" "()I"))
    (java-for-each (v "Ljava/util/List;" list :as "Ljava/lang/String;")
      (dex-invoke-virtual this :self "writeString" "(Ljava/lang/String;)V" v)))
  (:method "writeObject" "(Ljava/lang/Object;)V" (o) (:private)
    (when (dex-if-eqz o) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual (java-field "objects" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" o)
    (dex-invoke-virtual this :self "writeInt" "(I)V"
      (dex-sub-int
        (dex-invoke-virtual (java-field "objects" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size"
          "()I") 1)))
  (:method "readObject" "()Ljava/lang/Object;" () (:private)
    (let ((i (dex-invoke-virtual this :self "readInt" "()I")))
      (java-return (if (and
                         (dex-if-gez i)
                         (dex-if-lt i (dex-invoke-virtual (java-field "objects" "Ljava/util/ArrayList;")
                                        "Ljava/util/ArrayList;" "size" "()I")))
                     (dex-invoke-virtual (java-field "objects" "Ljava/util/ArrayList;")
                       "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i)
                     0))))
  (:method "writeStrongBinder" "(Landroid/os/IBinder;)V" (b) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V" b))
  (:method "writeStrongInterface" "(Landroid/os/IInterface;)V" (i) (:public)
    (dex-invoke-virtual this :self "writeStrongBinder" "(Landroid/os/IBinder;)V"
      (if (dex-if-nez i)
        (dex-invoke-interface i "Landroid/os/IInterface;" "asBinder" "()Landroid/os/IBinder;")
        0)))
  (:method "writeBundle" "(Landroid/os/Bundle;)V" (b) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V"
      (if (dex-if-nez b) (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V" b) 0)))
  (:method "writePersistableBundle" "(Landroid/os/PersistableBundle;)V" (b) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V"
      (if (dex-if-nez b) (java-new "Landroid/os/PersistableBundle;" "(Landroid/os/PersistableBundle;)V" b) 0)))
  (:method "writeSerializable" "(Ljava/io/Serializable;)V" (s) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V" s))
  (:method "writeMap" "(Ljava/util/Map;)V" (m) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V"
      (if (dex-if-nez m) (java-new "Ljava/util/HashMap;" "(Ljava/util/Map;)V" m) 0)))
  (:method "writeList" "(Ljava/util/List;)V" (l) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V"
      (if (dex-if-nez l) (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V" l) 0)))
  (:method "writeValue" "(Ljava/lang/Object;)V" (v) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V" v))
  (:method "writeSparseArray" "(Landroid/util/SparseArray;)V" (a) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V"
      (if (dex-if-nez a)
        (dex-invoke-virtual a "Landroid/util/SparseArray;" "clone" "()Landroid/util/SparseArray;")
        0)))
  (:method "writeTypedObject" "(Landroid/os/Parcelable;I)V" (p flags) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V" p))
  (:method "writeParcelable" "(Landroid/os/Parcelable;I)V" (p flags) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V" p))
  (:method "writeTypedList" "(Ljava/util/List;)V" (l) (:public)
    (dex-invoke-virtual this :self "writeList" "(Ljava/util/List;)V" l))
  (:method "writeTypedArray" "([Landroid/os/Parcelable;I)V" (a flags) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V" a))
  (:method "writeParcelableArray" "([Landroid/os/Parcelable;I)V" (a flags) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V" a))
  (:method "writeFileDescriptor" "(Ljava/io/FileDescriptor;)V" (fd) (:public)
    (dex-invoke-direct this :self "writeObject" "(Ljava/lang/Object;)V" fd))
  (:method "readByte" "()B" () (:public)
    (java-return (dex-int-to-byte (dex-invoke-virtual this :self "readInt" "()I"))))
  (:method "readBoolean" "()Z" () (:public)
    (java-return (b2i (dex-if-nez (dex-invoke-virtual this :self "readInt" "()I")))))
  (:method "readInt" "()I" () (:public)
    (java-return (if (dex-if-ge (dex-invoke-virtual this :self "dataAvail" "()I") 4)
                   (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                     "getInt" "()I")
                   0)))
  (:method "readLong" "()J" () (:public)
    (java-return (if (dex-if-ge (dex-invoke-virtual this :self "dataAvail" "()I") 8)
                   (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                     "getLong" "()J")
                   (dex-int-to-long 0))))
  (:method "readFloat" "()F" () (:public)
    (java-return (if (dex-if-ge (dex-invoke-virtual this :self "dataAvail" "()I") 4)
                   (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                     "getFloat" "()F")
                   (dex-int-to-float 0))))
  (:method "readDouble" "()D" () (:public)
    (java-return (if (dex-if-ge (dex-invoke-virtual this :self "dataAvail" "()I") 8)
                   (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                     "getDouble" "()D")
                   (dex-int-to-double 0))))
  (:method "readString" "()Ljava/lang/String;" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (or
              (dex-if-ltz n)
              (dex-if-gt n (dex-div-int (dex-invoke-virtual this :self "dataAvail" "()I") 2)))
        (java-return 0))
      (let ((c (dex-new-array "[C" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (let* ((%array-3 c) (%index-4 i))
              (dex-aput-char %array-3 %index-4
                (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;"
                  "getChar" "()C")))))
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "getChar"
          "()C")
        (java-loop ((and
                      (dex-if-nez (dex-and-int
                                    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;")
                                      "Ljava/nio/ByteBuffer;" "position" "()I") 3))
                      (dex-if-lt
                        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;")
                          "Ljava/nio/ByteBuffer;" "position" "()I") (java-field "size" "I"))))
          (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "get" "()B"))
        (java-return (java-new "Ljava/lang/String;" "([C)V" c)))))
  (:method "readString8" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual this :self "readString" "()Ljava/lang/String;")))
  (:method "readString16" "()Ljava/lang/String;" () (:public)
    (java-return (dex-invoke-virtual this :self "readString" "()Ljava/lang/String;")))
  (:method "readCharSequence" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual this :self "readString" "()Ljava/lang/String;")))
  (:method "createByteArray" "()[B" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (or (dex-if-ltz n) (dex-if-gt n (dex-invoke-virtual this :self "dataAvail" "()I")))
        (java-return 0))
      (let ((b (dex-new-array "[B" n)))
        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "get"
          "([B)Ljava/nio/ByteBuffer;" b)
        (java-loop ((and
                      (dex-if-nez (dex-and-int
                                    (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;")
                                      "Ljava/nio/ByteBuffer;" "position" "()I") 3))
                      (dex-if-lt
                        (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;")
                          "Ljava/nio/ByteBuffer;" "position" "()I") (java-field "size" "I"))))
          (dex-invoke-virtual (java-field "data" "Ljava/nio/ByteBuffer;") "Ljava/nio/ByteBuffer;" "get" "()B"))
        (java-return b))))
  (:method "readByteArray" "([B)V" (dest) (:public)
    (let ((b (dex-invoke-virtual this :self "createByteArray" "()[B")))
      (when (or (dex-if-eqz b) (dex-if-ne (dex-array-length b) (dex-array-length dest)))
        (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                     (dex-const-string "bad array lengths"))))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V" b 0
        dest 0 (dex-array-length b))))
  (:method "readBlob" "()[B" () (:public)
    (java-return (dex-invoke-virtual this :self "createByteArray" "()[B")))
  (:method "createIntArray" "()[I" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (dex-if-ltz n) (java-return 0))
      (let ((a (dex-new-array "[I" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (let* ((%array-3 a) (%index-4 i))
              (dex-aput %array-3 %index-4 (dex-invoke-virtual this :self "readInt" "()I")))))
        (java-return a))))
  (:method "createLongArray" "()[J" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (dex-if-ltz n) (java-return 0))
      (let ((a (dex-new-array "[J" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (let* ((%array-3 a) (%index-4 i))
              (dex-aput-wide %array-3 %index-4 (dex-invoke-virtual this :self "readLong" "()J")))))
        (java-return a))))
  (:method "createFloatArray" "()[F" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (dex-if-ltz n) (java-return 0))
      (let ((a (dex-new-array "[F" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (let* ((%array-3 a) (%index-4 i))
              (dex-aput %array-3 %index-4 (dex-invoke-virtual this :self "readFloat" "()F")))))
        (java-return a))))
  (:method "readStringArray" "([Ljava/lang/String;)V" (val) (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (dex-if-ne n (dex-array-length val))
        (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                     (dex-const-string "bad array lengths"))))
      (let* ((i 0))
        (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
          (let* ((%array-3 val) (%index-4 i))
            (dex-aput-object %array-3 %index-4
              (dex-invoke-virtual this :self "readString" "()Ljava/lang/String;")))))))
  (:method "createStringArray" "()[Ljava/lang/String;" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (dex-if-ltz n) (java-return 0))
      (let ((a (dex-new-array "[Ljava/lang/String;" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (let* ((%array-3 a) (%index-4 i))
              (dex-aput-object %array-3 %index-4
                (dex-invoke-virtual this :self "readString" "()Ljava/lang/String;")))))
        (java-return a))))
  (:method "createStringArrayList" "()Ljava/util/ArrayList;" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (dex-if-ltz n) (java-return 0))
      (let ((a (java-new "Ljava/util/ArrayList;" "(I)V" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (dex-invoke-virtual a "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
              (dex-invoke-virtual this :self "readString" "()Ljava/lang/String;"))))
        (java-return a))))
  (:method "readStringList" "(Ljava/util/List;)V" (list) (:public)
    (dex-invoke-interface list "Ljava/util/List;" "clear" "()V")
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (let* ((i 0))
        (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
          (dex-invoke-interface list "Ljava/util/List;" "add" "(Ljava/lang/Object;)Z"
            (dex-invoke-virtual this :self "readString" "()Ljava/lang/String;"))))))
  (:method "readStrongBinder" "()Landroid/os/IBinder;" () (:public)
    (java-return (dex-check-cast "Landroid/os/IBinder;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readBundle" "()Landroid/os/Bundle;" () (:public)
    (java-return (dex-check-cast "Landroid/os/Bundle;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readBundle" "(Ljava/lang/ClassLoader;)Landroid/os/Bundle;" (loader) (:public)
    (java-return (dex-invoke-virtual this :self "readBundle" "()Landroid/os/Bundle;")))
  (:method "readPersistableBundle" "()Landroid/os/PersistableBundle;" () (:public)
    (java-return (dex-check-cast "Landroid/os/PersistableBundle;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readPersistableBundle" "(Ljava/lang/ClassLoader;)Landroid/os/PersistableBundle;" (loader)
      (:public)
    (java-return (dex-invoke-virtual this :self "readPersistableBundle" "()Landroid/os/PersistableBundle;")))
  (:method "readSerializable" "()Ljava/io/Serializable;" () (:public)
    (java-return (dex-check-cast "Ljava/io/Serializable;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readValue" "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" (loader) (:public)
    (java-return (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;")))
  (:method "readParcelable" "(Ljava/lang/ClassLoader;)Landroid/os/Parcelable;" (loader) (:public)
    (java-return (dex-check-cast "Landroid/os/Parcelable;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readParcelable" "(Ljava/lang/ClassLoader;Ljava/lang/Class;)Ljava/lang/Object;" (loader clazz)
      (:public)
    (java-return (dex-invoke-virtual clazz "Ljava/lang/Class;" "cast" "(Ljava/lang/Object;)Ljava/lang/Object;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readTypedObject" "(Landroid/os/Parcelable$Creator;)Ljava/lang/Object;" (c) (:public)
    (java-return (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;")))
  (:method "createTypedArrayList" "(Landroid/os/Parcelable$Creator;)Ljava/util/ArrayList;" (c) (:public)
    (java-return (dex-check-cast "Ljava/util/ArrayList;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readMap" "(Ljava/util/Map;Ljava/lang/ClassLoader;)V" (out-val loader) (:public)
    (let ((m (dex-check-cast "Ljava/util/Map;"
               (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
      (when (dex-if-nez m) (dex-invoke-interface out-val "Ljava/util/Map;" "putAll" "(Ljava/util/Map;)V" m))))
  (:method "readList" "(Ljava/util/List;Ljava/lang/ClassLoader;)V" (out-val loader) (:public)
    (let ((l (dex-check-cast "Ljava/util/List;"
               (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
      (when (dex-if-nez l)
        (dex-invoke-interface out-val "Ljava/util/List;" "addAll" "(Ljava/util/Collection;)Z" l))))
  (:method "readArrayList" "(Ljava/lang/ClassLoader;)Ljava/util/ArrayList;" (loader) (:public)
    (java-return (dex-check-cast "Ljava/util/ArrayList;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readParcelableArray" "(Ljava/lang/ClassLoader;)[Landroid/os/Parcelable;" (loader) (:public)
    (java-return (dex-check-cast "[Landroid/os/Parcelable;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readFileDescriptor" "()Landroid/os/ParcelFileDescriptor;" () (:public)
    (java-return (dex-check-cast "Landroid/os/ParcelFileDescriptor;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readRawFileDescriptor" "()Ljava/io/FileDescriptor;" () (:public)
    (java-return (dex-check-cast "Ljava/io/FileDescriptor;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "writeBooleanArray" "([Z)V" (a) (:public)
    (when (dex-if-eqz a) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V" (dex-array-length a))
    (java-for-each (v "[Z" a) (dex-invoke-virtual this :self "writeInt" "(I)V" (if (dex-if-nez v) 1 0))))
  (:method "writeCharArray" "([C)V" (a) (:public)
    (when (dex-if-eqz a) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V" (dex-array-length a))
    (java-for-each (v "[C" a) (dex-invoke-virtual this :self "writeInt" "(I)V" v)))
  (:method "writeDoubleArray" "([D)V" (a) (:public)
    (when (dex-if-eqz a) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V" (dex-array-length a))
    (java-for-each (v "[D" a) (dex-invoke-virtual this :self "writeDouble" "(D)V" v)))
  (:method "writeBinderArray" "([Landroid/os/IBinder;)V" (a) (:public)
    (when (dex-if-eqz a) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V" (dex-array-length a))
    (java-for-each (v "[Landroid/os/IBinder;" a)
      (dex-invoke-virtual this :self "writeStrongBinder" "(Landroid/os/IBinder;)V" v)))
  (:method "writeBinderList" "(Ljava/util/List;)V" (l) (:public)
    (when (dex-if-eqz l) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V" (dex-invoke-interface l "Ljava/util/List;" "size" "()I"))
    (java-for-each (v "Ljava/util/List;" l :as "Landroid/os/IBinder;")
      (dex-invoke-virtual this :self "writeStrongBinder" "(Landroid/os/IBinder;)V" v)))
  (:method "writeSparseBooleanArray" "(Landroid/util/SparseBooleanArray;)V" (a) (:public)
    (when (dex-if-eqz a) (progn (dex-invoke-virtual this :self "writeInt" "(I)V" -1) (java-return)))
    (dex-invoke-virtual this :self "writeInt" "(I)V"
      (dex-invoke-virtual a "Landroid/util/SparseBooleanArray;" "size" "()I"))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual a "Landroid/util/SparseBooleanArray;" "size" "()I"))
                  (setq i (dex-add-int i 1)))
        (dex-invoke-virtual this :self "writeInt" "(I)V"
          (dex-invoke-virtual a "Landroid/util/SparseBooleanArray;" "keyAt" "(I)I" i))
        (dex-invoke-virtual this :self "writeByte" "(B)V"
          (dex-int-to-byte (if (dex-if-nez (dex-invoke-virtual a "Landroid/util/SparseBooleanArray;" "valueAt"
                                             "(I)Z" i))
                             1
                             0))))))
  (:method "createBooleanArray" "()[Z" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (or
              (dex-if-ltz n)
              (dex-if-gt n (dex-div-int (dex-invoke-virtual this :self "dataAvail" "()I") 4)))
        (java-return 0))
      (let ((a (dex-new-array "[Z" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (let* ((%array-3 a) (%index-4 i))
              (dex-aput-boolean %array-3 %index-4
                (b2i (dex-if-nez (dex-invoke-virtual this :self "readInt" "()I")))))))
        (java-return a))))
  (:method "createCharArray" "()[C" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (or
              (dex-if-ltz n)
              (dex-if-gt n (dex-div-int (dex-invoke-virtual this :self "dataAvail" "()I") 4)))
        (java-return 0))
      (let ((a (dex-new-array "[C" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (let* ((%array-3 a) (%index-4 i))
              (dex-aput-char %array-3 %index-4
                (dex-int-to-char (dex-invoke-virtual this :self "readInt" "()I"))))))
        (java-return a))))
  (:method "createDoubleArray" "()[D" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (or
              (dex-if-ltz n)
              (dex-if-gt n (dex-div-int (dex-invoke-virtual this :self "dataAvail" "()I") 8)))
        (java-return 0))
      (let ((a (dex-new-array "[D" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (let* ((%array-3 a) (%index-4 i))
              (dex-aput-wide %array-3 %index-4 (dex-invoke-virtual this :self "readDouble" "()D")))))
        (java-return a))))
  (:method "createBinderArray" "()[Landroid/os/IBinder;" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (or
              (dex-if-ltz n)
              (dex-if-gt n (dex-div-int (dex-invoke-virtual this :self "dataAvail" "()I") 4)))
        (java-return 0))
      (let ((a (dex-new-array "[Landroid/os/IBinder;" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (let* ((%array-3 a) (%index-4 i))
              (dex-aput-object %array-3 %index-4
                (dex-invoke-virtual this :self "readStrongBinder" "()Landroid/os/IBinder;")))))
        (java-return a))))
  (:method "createBinderArrayList" "()Ljava/util/ArrayList;" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (or
              (dex-if-ltz n)
              (dex-if-gt n (dex-div-int (dex-invoke-virtual this :self "dataAvail" "()I") 4)))
        (java-return 0))
      (let ((l (java-new "Ljava/util/ArrayList;" "(I)V" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (dex-invoke-virtual l "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
              (dex-invoke-virtual this :self "readStrongBinder" "()Landroid/os/IBinder;"))))
        (java-return l))))
  (:method "readSparseBooleanArray" "()Landroid/util/SparseBooleanArray;" () (:public)
    (let ((n (dex-invoke-virtual this :self "readInt" "()I")))
      (when (or
              (dex-if-ltz n)
              (dex-if-gt n (dex-div-int (dex-invoke-virtual this :self "dataAvail" "()I") 8)))
        (java-return 0))
      (let ((a (java-new "Landroid/util/SparseBooleanArray;" "(I)V" n)))
        (let* ((i 0))
          (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
            (let ((key (dex-invoke-virtual this :self "readInt" "()I")))
              (dex-invoke-virtual a "Landroid/util/SparseBooleanArray;" "append" "(IZ)V" key
                (b2i (dex-if-eq (dex-invoke-virtual this :self "readByte" "()B") 1))))))
        (java-return a))))
  (:method "readLongArray" "([J)V" (dest) (:public)
    (let ((a (dex-invoke-virtual this :self "createLongArray" "()[J")))
      (when (or (dex-if-eqz a) (dex-if-ne (dex-array-length a) (dex-array-length dest)))
        (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                     (dex-const-string "bad array lengths"))))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V" a 0
        dest 0 (dex-array-length a))))
  (:method "readIntArray" "([I)V" (dest) (:public)
    (let ((a (dex-invoke-virtual this :self "createIntArray" "()[I")))
      (when (or (dex-if-eqz a) (dex-if-ne (dex-array-length a) (dex-array-length dest)))
        (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                     (dex-const-string "bad array lengths"))))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V" a 0
        dest 0 (dex-array-length a))))
  (:method "readArray" "(Ljava/lang/ClassLoader;)[Ljava/lang/Object;" (loader) (:public)
    :form
    (let ((a 0) (l 0))
      (block method
        (let ((o (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;")))
          (java-return (if (java-instance a "[Ljava/lang/Object;" o)
                         (dex-check-cast "[Ljava/lang/Object;"
                           (dex-invoke-virtual a "[Ljava/lang/Object;" "clone" "()Ljava/lang/Object;"))
                         (if (java-instance l "Ljava/util/List;" o)
                           (dex-invoke-interface l "Ljava/util/List;" "toArray" "()[Ljava/lang/Object;")
                           0)))))))
  (:method "readArray" "(Ljava/lang/ClassLoader;Ljava/lang/Class;)[Ljava/lang/Object;" (loader clazz)
      (:public)
    (let ((a (dex-invoke-virtual this :self "readArray" "(Ljava/lang/ClassLoader;)[Ljava/lang/Object;" loader)))
      (when (dex-if-eqz a) (java-return 0))
      (let ((out (dex-check-cast "[Ljava/lang/Object;"
                   (dex-invoke-static "Ljava/lang/reflect/Array;" "newInstance"
                     "(Ljava/lang/Class;I)Ljava/lang/Object;" clazz (dex-array-length a)))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length a)) (setq i (dex-add-int i 1)))
            (let* ((%array-3 out) (%index-4 i))
              (dex-aput-object %array-3 %index-4
                (dex-invoke-virtual clazz "Ljava/lang/Class;" "cast" "(Ljava/lang/Object;)Ljava/lang/Object;"
                  (dex-aget-object a i))))))
        (java-return out))))
  (:method "readArrayList" "(Ljava/lang/ClassLoader;Ljava/lang/Class;)Ljava/util/ArrayList;" (loader clazz)
      (:public)
    (let ((l (dex-check-cast "Ljava/util/List;"
               (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
      (java-return (if (dex-if-nez l) (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V" l) 0))))
  (:method "readHashMap" "(Ljava/lang/ClassLoader;)Ljava/util/HashMap;" (loader) (:public)
    (let ((m (dex-check-cast "Ljava/util/Map;"
               (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
      (java-return (if (dex-if-nez m) (java-new "Ljava/util/HashMap;" "(Ljava/util/Map;)V" m) 0))))
  (:method "readHashMap" "(Ljava/lang/ClassLoader;Ljava/lang/Class;Ljava/lang/Class;)Ljava/util/HashMap;"
      (loader clazz-key clazz-value) (:public)
    (let ((m (dex-check-cast "Ljava/util/Map;"
               (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
      (java-return (if (dex-if-nez m) (java-new "Ljava/util/HashMap;" "(Ljava/util/Map;)V" m) 0))))
  (:method "readList" "(Ljava/util/List;Ljava/lang/ClassLoader;Ljava/lang/Class;)V" (out-val loader clazz)
      (:public)
    (let ((l (dex-check-cast "Ljava/util/List;"
               (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
      (when (dex-if-nez l)
        (dex-invoke-interface out-val "Ljava/util/List;" "addAll" "(Ljava/util/Collection;)Z" l))))
  (:method "readMap" "(Ljava/util/Map;Ljava/lang/ClassLoader;Ljava/lang/Class;Ljava/lang/Class;)V"
      (out-val loader clazz-key clazz-value) (:public)
    (let ((m (dex-check-cast "Ljava/util/Map;"
               (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
      (when (dex-if-nez m) (dex-invoke-interface out-val "Ljava/util/Map;" "putAll" "(Ljava/util/Map;)V" m))))
  (:method "readParcelableArray" "(Ljava/lang/ClassLoader;Ljava/lang/Class;)[Ljava/lang/Object;"
      (loader clazz) (:public)
    (let ((a (dex-check-cast "[Ljava/lang/Object;"
               (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
      (when (dex-if-eqz a) (java-return 0))
      (let ((out (dex-check-cast "[Ljava/lang/Object;"
                   (dex-invoke-static "Ljava/lang/reflect/Array;" "newInstance"
                     "(Ljava/lang/Class;I)Ljava/lang/Object;" clazz (dex-array-length a)))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length a)) (setq i (dex-add-int i 1)))
            (let* ((%array-3 out) (%index-4 i))
              (dex-aput-object %array-3 %index-4
                (dex-invoke-virtual clazz "Ljava/lang/Class;" "cast" "(Ljava/lang/Object;)Ljava/lang/Object;"
                  (dex-aget-object a i))))))
        (java-return out))))
  (:method "createTypedArray" "(Landroid/os/Parcelable$Creator;)[Ljava/lang/Object;" (c) (:public)
    (let ((a (dex-check-cast "[Ljava/lang/Object;"
               (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
      (when (dex-if-eqz a) (java-return 0))
      (let ((out (dex-invoke-interface c "Landroid/os/Parcelable$Creator;" "newArray" "(I)[Ljava/lang/Object;"
                   (dex-array-length a))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length a)) (setq i (dex-add-int i 1)))
            (let* ((%array-3 out) (%index-4 i)) (dex-aput-object %array-3 %index-4 (dex-aget-object a i)))))
        (java-return out))))
  (:method "readTypedArray" "([Ljava/lang/Object;Landroid/os/Parcelable$Creator;)V" (val c) (:public)
    (let ((a (dex-invoke-virtual this :self "createTypedArray"
               "(Landroid/os/Parcelable$Creator;)[Ljava/lang/Object;" c)))
      (when (or (dex-if-eqz a) (dex-if-ne (dex-array-length a) (dex-array-length val)))
        (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                     (dex-const-string "bad array lengths"))))
      (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V" a 0 val
        0 (dex-array-length a))))
  (:method "readTypedList" "(Ljava/util/List;Landroid/os/Parcelable$Creator;)V" (list c) (:public)
    (let ((l (dex-check-cast "Ljava/util/List;"
               (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
      (dex-invoke-interface list "Ljava/util/List;" "clear" "()V")
      (when (dex-if-nez l)
        (dex-invoke-interface list "Ljava/util/List;" "addAll" "(Ljava/util/Collection;)Z" l))))
  (:method "readParcelableList" "(Ljava/util/List;Ljava/lang/ClassLoader;)Ljava/util/List;" (list cl)
      (:public)
    (dex-invoke-virtual this :self "readTypedList" "(Ljava/util/List;Landroid/os/Parcelable$Creator;)V" list 0)
    (java-return list))
  (:method "readParcelableList" "(Ljava/util/List;Ljava/lang/ClassLoader;Ljava/lang/Class;)Ljava/util/List;"
      (list cl clazz) (:public)
    (dex-invoke-virtual this :self "readTypedList" "(Ljava/util/List;Landroid/os/Parcelable$Creator;)V" list 0)
    (java-return list))
  (:method "readSerializable" "(Ljava/lang/ClassLoader;Ljava/lang/Class;)Ljava/lang/Object;" (loader clazz)
      (:public)
    (java-return (dex-invoke-virtual clazz "Ljava/lang/Class;" "cast" "(Ljava/lang/Object;)Ljava/lang/Object;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readSparseArray" "(Ljava/lang/ClassLoader;)Landroid/util/SparseArray;" (loader) (:public)
    (java-return (dex-check-cast "Landroid/util/SparseArray;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readSparseArray" "(Ljava/lang/ClassLoader;Ljava/lang/Class;)Landroid/util/SparseArray;"
      (loader clazz) (:public)
    (java-return (dex-check-cast "Landroid/util/SparseArray;"
                   (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;"))))
  (:method "readParcelableCreator" "(Ljava/lang/ClassLoader;)Landroid/os/Parcelable$Creator;" (loader)
      (:public)
    (java-return (dex-invoke-virtual this :self "readParcelableCreator"
                   "(Ljava/lang/ClassLoader;Ljava/lang/Class;)Landroid/os/Parcelable$Creator;" loader
                   (dex-const-class "Ljava/lang/Object;"))))
  (:method "readParcelableCreator" "(Ljava/lang/ClassLoader;Ljava/lang/Class;)Landroid/os/Parcelable$Creator;"
      (loader clazz) (:public)
    (let ((o (dex-invoke-direct this :self "readObject" "()Ljava/lang/Object;")))
      (when (dex-if-eqz o) (java-return 0))
      (let ((value (dex-invoke-virtual clazz "Ljava/lang/Class;" "cast"
                     "(Ljava/lang/Object;)Ljava/lang/Object;" o)))
        (let ((real (dex-invoke-static :self "creator" "(Ljava/lang/Class;)Landroid/os/Parcelable$Creator;"
                      (dex-invoke-virtual o "Ljava/lang/Object;" "getClass" "()Ljava/lang/Class;"))))
          (java-return (java-new "Landroid/os/Parcel$1;"
                         "(Landroid/os/Parcel;Ljava/lang/Object;Landroid/os/Parcelable$Creator;Ljava/lang/Object;)V"
                         this value real o))))))
  (:method "creator" "(Ljava/lang/Class;)Landroid/os/Parcelable$Creator;" (c) (:public :static)
    (dex-try
      (let ((f (dex-invoke-virtual c "Ljava/lang/Class;" "getField"
                 "(Ljava/lang/String;)Ljava/lang/reflect/Field;" (dex-const-string "CREATOR"))))
        (when (not (dex-if-nez (dex-invoke-static "Ljava/lang/reflect/Modifier;" "isStatic" "(I)Z"
                                 (dex-invoke-virtual f "Ljava/lang/reflect/Field;" "getModifiers" "()I"))))
          (java-return 0))
        (java-return (dex-check-cast "Landroid/os/Parcelable$Creator;"
                       (dex-invoke-virtual f "Ljava/lang/reflect/Field;" "get"
                         "(Ljava/lang/Object;)Ljava/lang/Object;" 0))))
      (:catch ("Ljava/lang/ReflectiveOperationException;") e (java-return 0))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "Parcel{" ("I" (java-field "size" "I")) " bytes, "
                   ("I" (dex-invoke-virtual (java-field "objects" "Ljava/util/ArrayList;")
                          "Ljava/util/ArrayList;" "size" "()I")) " objects}"))))
(java-class "Landroid/os/Parcel$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/Parcel.java")
  (:field "this$0" "Landroid/os/Parcel;" (:final :synthetic))
  (:field "val$value" "Ljava/lang/Object;" (:final :synthetic))
  (:field "val$real" "Landroid/os/Parcelable$Creator;" (:final :synthetic))
  (:field "val$o" "Ljava/lang/Object;" (:final :synthetic))
  (:method "<init>"
      "(Landroid/os/Parcel;Ljava/lang/Object;Landroid/os/Parcelable$Creator;Ljava/lang/Object;)V"
      (%outer value real o) (:constructor)
    (java-set-field "this$0" "Landroid/os/Parcel;" %outer)
    (java-set-field "val$value" "Ljava/lang/Object;" value)
    (java-set-field "val$real" "Landroid/os/Parcelable$Creator;" real)
    (java-set-field "val$o" "Ljava/lang/Object;" o)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Ljava/lang/Object;" (in) (:public)
    (java-return (java-field "val$value" "Ljava/lang/Object;")))
  (:method "newArray" "(I)[Ljava/lang/Object;" (size) (:public)
    (java-return (if (dex-if-nez (java-field "val$real" "Landroid/os/Parcelable$Creator;"))
                   (dex-invoke-interface (java-field "val$real" "Landroid/os/Parcelable$Creator;")
                     "Landroid/os/Parcelable$Creator;" "newArray" "(I)[Ljava/lang/Object;" size)
                   (dex-check-cast "[Ljava/lang/Object;"
                     (dex-invoke-static "Ljava/lang/reflect/Array;" "newInstance"
                       "(Ljava/lang/Class;I)Ljava/lang/Object;"
                       (dex-invoke-virtual (java-field "val$o" "Ljava/lang/Object;") "Ljava/lang/Object;"
                         "getClass" "()Ljava/lang/Class;") size))))))
(java-class "Landroid/os/ParcelFileDescriptor;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;" "Ljava/io/Closeable;") :access (:public)
    :source "android/os/ParcelFileDescriptor.java")
  (:field "MODE_READ_ONLY" "I" (:public :static :final) 268435456)
  (:field "MODE_WRITE_ONLY" "I" (:public :static :final) 536870912)
  (:field "MODE_READ_WRITE" "I" (:public :static :final) 805306368)
  (:field "MODE_CREATE" "I" (:public :static :final) 134217728)
  (:field "MODE_TRUNCATE" "I" (:public :static :final) 67108864)
  (:field "MODE_APPEND" "I" (:public :static :final) 33554432)
  (:field "file" "Ljava/io/RandomAccessFile;" (:private :final))
  (:field "descriptor" "Ljava/io/FileDescriptor;" (:private :final))
  (:field "closed" "Z" (:private))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/io/RandomAccessFile;)V" (file) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "file" "Ljava/io/RandomAccessFile;" file)
    (let ((d 0))
      (dex-try
        (setq d (dex-invoke-virtual file "Ljava/io/RandomAccessFile;" "getFD" "()Ljava/io/FileDescriptor;"))
        (:catch ("Ljava/io/IOException;") e
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/Throwable;)V" e))))
      (java-set-field "descriptor" "Ljava/io/FileDescriptor;" d)))
  (:method "<init>" "(Ljava/io/FileDescriptor;)V" (descriptor) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "file" "Ljava/io/RandomAccessFile;" 0)
    (java-set-field "descriptor" "Ljava/io/FileDescriptor;" descriptor))
  (:method "open" "(Ljava/io/File;I)Landroid/os/ParcelFileDescriptor;" (f mode) (:public :static)
    (let ((write (b2i (dex-if-nez (dex-and-int mode (dex-sget :self "MODE_WRITE_ONLY" "I"))))))
      (when (and
              (not (dex-if-nez write))
              (not (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "exists" "()Z"))))
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                     (dex-invoke-virtual f "Ljava/io/File;" "getPath" "()Ljava/lang/String;"))))
      (when (and
              (dex-if-eqz (dex-and-int mode (dex-sget :self "MODE_CREATE" "I")))
              (not (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "exists" "()Z"))))
        (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                     (dex-invoke-virtual f "Ljava/io/File;" "getPath" "()Ljava/lang/String;"))))
      (let ((r (java-new "Ljava/io/RandomAccessFile;" "(Ljava/io/File;Ljava/lang/String;)V" f
                 (if (dex-if-nez write) (dex-const-string "rw") (dex-const-string "r")))))
        (dex-try
          (progn
            (when (dex-if-nez (dex-and-int mode (dex-sget :self "MODE_TRUNCATE" "I")))
              (dex-invoke-virtual r "Ljava/io/RandomAccessFile;" "setLength" "(J)V" (dex-int-to-long 0)))
            (when (dex-if-nez (dex-and-int mode (dex-sget :self "MODE_APPEND" "I")))
              (dex-invoke-virtual r "Ljava/io/RandomAccessFile;" "seek" "(J)V"
                (dex-invoke-virtual r "Ljava/io/RandomAccessFile;" "length" "()J"))))
          (:catch ("Ljava/io/IOException;") e
            (dex-throw (java-new "Ljava/io/FileNotFoundException;" "(Ljava/lang/String;)V"
                         (dex-invoke-virtual e "Ljava/io/IOException;" "getMessage" "()Ljava/lang/String;")))))
        (java-return (java-new :self "(Ljava/io/RandomAccessFile;)V" r)))))
  (:method "parseMode" "(Ljava/lang/String;)I" (mode) (:public :static)
    (block break-1
      (let ((%switch-2 mode))
        (tagbody
          (dex-string-switch %switch-2 (("r") case-3) (("w") case-4) (("wt") case-5) (("wa") case-6)
            (("rw") case-7) (("rwt") case-8) (:default case-9))
          case-3
          (java-return (dex-sget :self "MODE_READ_ONLY" "I"))
          case-4
          case-5
          (java-return (dex-or-int
                         (dex-or-int (dex-sget :self "MODE_WRITE_ONLY" "I") (dex-sget :self "MODE_CREATE" "I"))
                         (dex-sget :self "MODE_TRUNCATE" "I")))
          case-6
          (java-return (dex-or-int
                         (dex-or-int (dex-sget :self "MODE_WRITE_ONLY" "I") (dex-sget :self "MODE_CREATE" "I"))
                         (dex-sget :self "MODE_APPEND" "I")))
          case-7
          (java-return (dex-or-int (dex-sget :self "MODE_READ_WRITE" "I") (dex-sget :self "MODE_CREATE" "I")))
          case-8
          (java-return (dex-or-int
                         (dex-or-int (dex-sget :self "MODE_READ_WRITE" "I") (dex-sget :self "MODE_CREATE" "I"))
                         (dex-sget :self "MODE_TRUNCATE" "I")))
          case-9
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (java-string "Bad mode '" ("Ljava/lang/String;" mode) "'")))))))
  (:method "getFileDescriptor" "()Ljava/io/FileDescriptor;" () (:public)
    (java-return (java-field "descriptor" "Ljava/io/FileDescriptor;")))
  (:method "getFd" "()I" () (:public)
    (when (dex-if-nez (java-field "closed" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Already closed"))))
    (java-return (dex-invoke-static "Lsnx/android/os/Fds;" "of" "(Ljava/io/FileDescriptor;)I"
                   (java-field "descriptor" "Ljava/io/FileDescriptor;"))))
  (:method "getStatSize" "()J" () (:public)
    (when (dex-if-nez (java-field "file" "Ljava/io/RandomAccessFile;"))
      (dex-try
        (java-return (dex-invoke-virtual (java-field "file" "Ljava/io/RandomAccessFile;")
                       "Ljava/io/RandomAccessFile;" "length" "()J"))
        (:catch ("Ljava/io/IOException;") e (java-return (dex-int-to-long -1)))))
    (java-return (dex-invoke-static "Lsnx/android/os/Fds;" "size" "(I)J"
                   (dex-invoke-static "Lsnx/android/os/Fds;" "of" "(Ljava/io/FileDescriptor;)I"
                     (java-field "descriptor" "Ljava/io/FileDescriptor;")))))
  (:method "file" "()Ljava/io/RandomAccessFile;" () (:public)
    (java-return (java-field "file" "Ljava/io/RandomAccessFile;")))
  (:method "close" "()V" () (:public)
    (when (dex-if-nez (java-field "closed" "Z")) (java-return))
    (java-set-field "closed" "Z" 1)
    (if (dex-if-nez (java-field "file" "Ljava/io/RandomAccessFile;"))
      (dex-invoke-virtual (java-field "file" "Ljava/io/RandomAccessFile;") "Ljava/io/RandomAccessFile;"
        "close" "()V")
      (dex-invoke-virtual
        (java-new "Ljava/io/FileInputStream;" "(Ljava/io/FileDescriptor;)V"
          (java-field "descriptor" "Ljava/io/FileDescriptor;")) "Ljava/io/FileInputStream;" "close" "()V")))
  (:method "detachFd" "()I" () (:public)
    (when (dex-if-nez (java-field "closed" "Z"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Already closed"))))
    (let ((fd (dex-invoke-static "Lsnx/android/os/Fds;" "dup" "(I)I"
                (dex-invoke-virtual this :self "getFd" "()I"))))
      (when (dex-if-ltz fd)
        (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                     (java-string "snx: cannot duplicate descriptor "
                       ("I" (dex-invoke-virtual this :self "getFd" "()I")) ": errno " ("I" (dex-neg-int fd))))))
      (dex-try (dex-invoke-virtual this :self "close" "()V") (:catch ("Ljava/io/IOException;") e))
      (java-return fd)))
  (:method "fromFd" "(I)Landroid/os/ParcelFileDescriptor;" (fd) (:public :static)
    (let ((d (dex-invoke-static "Lsnx/android/os/Fds;" "dup" "(I)I" fd)))
      (when (dex-if-ltz d)
        (dex-throw (java-new "Ljava/io/IOException;" "(Ljava/lang/String;)V"
                     (java-string "snx: cannot duplicate descriptor " ("I" fd) ": errno "
                       ("I" (dex-neg-int d))))))
      (java-return (java-new :self "(Ljava/io/FileDescriptor;)V"
                     (dex-invoke-static "Lsnx/android/os/Fds;" "wrap" "(I)Ljava/io/FileDescriptor;" d)))))
  (:method "adoptFd" "(I)Landroid/os/ParcelFileDescriptor;" (fd) (:public :static)
    (java-return (java-new :self "(Ljava/io/FileDescriptor;)V"
                   (dex-invoke-static "Lsnx/android/os/Fds;" "wrap" "(I)Ljava/io/FileDescriptor;" fd))))
  (:method "dup" "(Ljava/io/FileDescriptor;)Landroid/os/ParcelFileDescriptor;" (orig) (:public :static)
    (java-return (dex-invoke-static :self "fromFd" "(I)Landroid/os/ParcelFileDescriptor;"
                   (dex-invoke-static "Lsnx/android/os/Fds;" "of" "(Ljava/io/FileDescriptor;)I" orig))))
  (:method "dup" "()Landroid/os/ParcelFileDescriptor;" () (:public)
    (java-return (dex-invoke-static :self "fromFd" "(I)Landroid/os/ParcelFileDescriptor;"
                   (dex-invoke-virtual this :self "getFd" "()I"))))
  (:method "fromDatagramSocket" "(Ljava/net/DatagramSocket;)Landroid/os/ParcelFileDescriptor;"
      (datagram-socket) (:public :static)
    (java-return 0))
  (:method "describeContents" "()I" () (:public)
    (java-return (dex-sget "Landroid/os/Parcelable;" "CONTENTS_FILE_DESCRIPTOR" "I")))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/ParcelFileDescriptor$1;" "()V"))))
(java-class "Landroid/os/ParcelFileDescriptor$AutoCloseInputStream;"
  (:super "Ljava/io/FileInputStream;" :access (:public :static) :source "android/os/ParcelFileDescriptor.java"
    :outer "Landroid/os/ParcelFileDescriptor;")
  (:field "pfd" "Landroid/os/ParcelFileDescriptor;" (:private :final))
  (:method "<init>" "(Landroid/os/ParcelFileDescriptor;)V" (pfd) (:public :constructor)
    (dex-invoke-direct this "Ljava/io/FileInputStream;" "<init>" "(Ljava/io/FileDescriptor;)V"
      (dex-invoke-virtual pfd "Landroid/os/ParcelFileDescriptor;" "getFileDescriptor"
        "()Ljava/io/FileDescriptor;"))
    (java-set-field "pfd" "Landroid/os/ParcelFileDescriptor;" pfd))
  (:method "close" "()V" () (:public)
    (dex-try
      (dex-invoke-super this "Ljava/io/FileInputStream;" "close" "()V")
      (:finally
        (dex-invoke-virtual (java-field "pfd" "Landroid/os/ParcelFileDescriptor;")
          "Landroid/os/ParcelFileDescriptor;" "close" "()V")))))
(java-class "Landroid/os/ParcelFileDescriptor$AutoCloseOutputStream;"
  (:super "Ljava/io/FileOutputStream;" :access (:public :static)
    :source "android/os/ParcelFileDescriptor.java" :outer "Landroid/os/ParcelFileDescriptor;")
  (:field "pfd" "Landroid/os/ParcelFileDescriptor;" (:private :final))
  (:method "<init>" "(Landroid/os/ParcelFileDescriptor;)V" (pfd) (:public :constructor)
    (dex-invoke-direct this "Ljava/io/FileOutputStream;" "<init>" "(Ljava/io/FileDescriptor;)V"
      (dex-invoke-virtual pfd "Landroid/os/ParcelFileDescriptor;" "getFileDescriptor"
        "()Ljava/io/FileDescriptor;"))
    (java-set-field "pfd" "Landroid/os/ParcelFileDescriptor;" pfd))
  (:method "close" "()V" () (:public)
    (dex-try
      (dex-invoke-super this "Ljava/io/FileOutputStream;" "close" "()V")
      (:finally
        (dex-invoke-virtual (java-field "pfd" "Landroid/os/ParcelFileDescriptor;")
          "Landroid/os/ParcelFileDescriptor;" "close" "()V")))))
(java-class "Landroid/os/ParcelFileDescriptor$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/ParcelFileDescriptor.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/ParcelFileDescriptor;" (in) (:public)
    (java-return (dex-invoke-virtual in "Landroid/os/Parcel;" "readFileDescriptor"
                   "()Landroid/os/ParcelFileDescriptor;")))
  (:method "newArray" "(I)[Landroid/os/ParcelFileDescriptor;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/ParcelFileDescriptor;" size))))
(java-class "Landroid/os/Parcelable;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/os/Parcelable.java")
  (:field "PARCELABLE_WRITE_RETURN_VALUE" "I" (:public :static :final) 1)
  (:field "CONTENTS_FILE_DESCRIPTOR" "I" (:public :static :final) 1)
  (:method "describeContents" "()I" () (:public :abstract))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public :abstract)))
(java-class "Landroid/os/Parcelable$Creator;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/os/Parcelable.java" :outer "Landroid/os/Parcelable;")
  (:method "createFromParcel" "(Landroid/os/Parcel;)Ljava/lang/Object;" (source) (:public :abstract))
  (:method "newArray" "(I)[Ljava/lang/Object;" (size) (:public :abstract)))
(java-class "Landroid/os/Parcelable$ClassLoaderCreator;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :access (:public :static :abstract :interface) :source "android/os/Parcelable.java"
    :outer "Landroid/os/Parcelable;")
  (:method "createFromParcel" "(Landroid/os/Parcel;Ljava/lang/ClassLoader;)Ljava/lang/Object;" (source loader)
      (:public :abstract)))
(java-class "Landroid/os/PersistableBundle;"
  (:super "Landroid/os/BaseBundle;" :interfaces ("Ljava/lang/Cloneable;" "Landroid/os/Parcelable;")
    :access (:public :final) :source "android/os/PersistableBundle.java")
  (:field "EMPTY" "Landroid/os/PersistableBundle;" (:public :static :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/os/BaseBundle;" "<init>" "()V"))
  (:method "<init>" "(I)V" (capacity) (:public :constructor)
    (dex-invoke-direct this "Landroid/os/BaseBundle;" "<init>" "(I)V" capacity))
  (:method "<init>" "(Landroid/os/PersistableBundle;)V" (b) (:public :constructor)
    (dex-invoke-direct this "Landroid/os/BaseBundle;" "<init>" "(Landroid/os/BaseBundle;)V" b))
  (:method "putPersistableBundle" "(Ljava/lang/String;Landroid/os/PersistableBundle;)V" (key value) (:public)
    (dex-invoke-virtual (dex-iget-object this "Landroid/os/BaseBundle;" "map" "Ljava/util/LinkedHashMap;")
      "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key value))
  (:method "getPersistableBundle" "(Ljava/lang/String;)Landroid/os/PersistableBundle;" (key) (:public)
    (java-return (dex-check-cast
                   :self (dex-invoke-virtual this :self "typed"
                           "(Ljava/lang/String;Ljava/lang/Class;)Ljava/lang/Object;" key
                           (dex-const-class :self)))))
  (:method "clone" "()Ljava/lang/Object;" () (:public)
    (java-return (java-new :self "(Landroid/os/PersistableBundle;)V" this)))
  (:method "deepCopy" "()Landroid/os/PersistableBundle;" () (:public)
    (java-return (java-new :self "(Landroid/os/PersistableBundle;)V" this)))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "EMPTY" :self (java-new :self "()V"))
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/PersistableBundle$1;" "()V"))))
(java-class "Landroid/os/PersistableBundle$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/PersistableBundle.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/PersistableBundle;" (in) (:public)
    (java-return (dex-check-cast "Landroid/os/PersistableBundle;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/os/PersistableBundle;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/PersistableBundle;" size))))
(java-class "Landroid/os/PowerManager;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/PowerManager.java")
  (:field "PARTIAL_WAKE_LOCK" "I" (:public :static :final) 1)
  (:field "SCREEN_DIM_WAKE_LOCK" "I" (:public :static :final) 6)
  (:field "SCREEN_BRIGHT_WAKE_LOCK" "I" (:public :static :final) 10)
  (:field "FULL_WAKE_LOCK" "I" (:public :static :final) 26)
  (:field "ACQUIRE_CAUSES_WAKEUP" "I" (:public :static :final) 268435456)
  (:field "ON_AFTER_RELEASE" "I" (:public :static :final) 536870912)
  (:field "THERMAL_STATUS_NONE" "I" (:public :static :final) 0)
  (:field "ACTION_POWER_SAVE_MODE_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.os.action.POWER_SAVE_MODE_CHANGED"))
  (:field "ACTION_DEVICE_IDLE_MODE_CHANGED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.os.action.DEVICE_IDLE_MODE_CHANGED"))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "newWakeLock" "(ILjava/lang/String;)Landroid/os/PowerManager$WakeLock;" (level-and-flags tag)
      (:public)
    (java-return (java-new "Landroid/os/PowerManager$WakeLock;"
                   "(Landroid/os/PowerManager;Ljava/lang/String;)V" this tag)))
  (:method "isScreenOn" "()Z" () (:public) (java-return 1))
  (:method "isInteractive" "()Z" () (:public) (java-return 1))
  (:method "isPowerSaveMode" "()Z" () (:public) (java-return 0))
  (:method "isDeviceIdleMode" "()Z" () (:public) (java-return 0))
  (:method "isLowPowerStandbyEnabled" "()Z" () (:public) (java-return 0))
  (:method "isIgnoringBatteryOptimizations" "(Ljava/lang/String;)Z" (package-name) (:public) (java-return 1))
  (:method "isSustainedPerformanceModeSupported" "()Z" () (:public) (java-return 0))
  (:method "getCurrentThermalStatus" "()I" () (:public)
    (java-return (dex-sget :self "THERMAL_STATUS_NONE" "I")))
  (:method "getThermalHeadroom" "(I)F" (forecast-seconds) (:public)
    (java-return (dex-sget "Ljava/lang/Float;" "NaN" "F")))
  (:method "addThermalStatusListener" "(Landroid/os/PowerManager$OnThermalStatusChangedListener;)V" (listener)
      (:public)
    (dex-invoke-virtual this :self "addThermalStatusListener"
      "(Ljava/util/concurrent/Executor;Landroid/os/PowerManager$OnThermalStatusChangedListener;)V"
      (dex-invoke-custom "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
        (:invoke-virtual "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z")
        (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
          (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))) listener))
  (:method "addThermalStatusListener"
      "(Ljava/util/concurrent/Executor;Landroid/os/PowerManager$OnThermalStatusChangedListener;)V"
      (executor listener) (:public)
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$addThermalStatusListener$0"
          "(Landroid/os/PowerManager$OnThermalStatusChangedListener;)V") listener)))
  (:method "removeThermalStatusListener" "(Landroid/os/PowerManager$OnThermalStatusChangedListener;)V"
      (listener) (:public))
  (:method "lambda$addThermalStatusListener$0" "(Landroid/os/PowerManager$OnThermalStatusChangedListener;)V"
      (listener) (:private :static :synthetic)
    (dex-invoke-interface listener "Landroid/os/PowerManager$OnThermalStatusChangedListener;"
      "onThermalStatusChanged" "(I)V" (dex-sget :self "THERMAL_STATUS_NONE" "I"))))
(java-class "Landroid/os/PowerManager$WakeLock;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/PowerManager.java"
    :outer "Landroid/os/PowerManager;")
  (:field "this$0" "Landroid/os/PowerManager;" (:final :synthetic))
  (:field "count" "I" (:private))
  (:field "refCounted" "Z" (:private))
  (:field "tag" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Landroid/os/PowerManager;Ljava/lang/String;)V" (%outer tag) (:constructor)
    (java-set-field "this$0" "Landroid/os/PowerManager;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "refCounted" "Z" 1)
    (java-set-field "tag" "Ljava/lang/String;" tag))
  (:method "setReferenceCounted" "(Z)V" (value) (:public) (java-set-field "refCounted" "Z" value))
  (:method "acquire" "()V" () (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-set-field "count" "I"
          (if (dex-if-nez (java-field "refCounted" "Z")) (dex-add-int (java-field "count" "I") 1) 1))
        (dex-monitor-exit %monitor-1))))
  (:method "acquire" "(J)V" (timeout) (:public) (dex-invoke-virtual this :self "acquire" "()V"))
  (:method "release" "()V" () (:public) (dex-invoke-virtual this :self "release" "(I)V" 0))
  (:method "release" "(I)V" (flags) (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (when (dex-if-gtz (java-field "count" "I"))
          (java-set-field "count" "I"
            (if (dex-if-nez (java-field "refCounted" "Z")) (dex-sub-int (java-field "count" "I") 1) 0)))
        (dex-monitor-exit %monitor-1))))
  (:method "isHeld" "()Z" () (:public)
    (let ((%monitor-1 this))
      (dex-monitor-enter %monitor-1)
      (unwind-protect (java-return (b2i (dex-if-gtz (java-field "count" "I")))) (dex-monitor-exit %monitor-1))))
  (:method "setWorkSource" "(Landroid/os/WorkSource;)V" (ws) (:public))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "WakeLock{" ("Ljava/lang/String;" (java-field "tag" "Ljava/lang/String;"))
                   " held=" ("Z" (dex-invoke-virtual this :self "isHeld" "()Z")) "}"))))
(java-class "Landroid/os/PowerManager$OnThermalStatusChangedListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/os/PowerManager.java" :outer "Landroid/os/PowerManager;")
  (:method "onThermalStatusChanged" "(I)V" (status) (:public :abstract)))
(java-class "Landroid/os/Process;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/Process.java")
  (:field "FIRST_APPLICATION_UID" "I" (:public :static :final) 10000)
  (:field "SYSTEM_UID" "I" (:public :static :final) 1000)
  (:field "ROOT_UID" "I" (:public :static :final) 0)
  (:field "SHELL_UID" "I" (:public :static :final) 2000)
  (:field "PHONE_UID" "I" (:public :static :final) 1001)
  (:field "BLUETOOTH_UID" "I" (:public :static :final) 1002)
  (:field "INVALID_UID" "I" (:public :static :final) -1)
  (:field "SIGNAL_QUIT" "I" (:public :static :final) 3)
  (:field "SIGNAL_KILL" "I" (:public :static :final) 9)
  (:field "SIGNAL_USR1" "I" (:public :static :final) 10)
  (:field "THREAD_PRIORITY_DEFAULT" "I" (:public :static :final) 0)
  (:field "THREAD_PRIORITY_LOWEST" "I" (:public :static :final) 19)
  (:field "THREAD_PRIORITY_BACKGROUND" "I" (:public :static :final) 10)
  (:field "THREAD_PRIORITY_FOREGROUND" "I" (:public :static :final) -2)
  (:field "THREAD_PRIORITY_DISPLAY" "I" (:public :static :final) -4)
  (:field "THREAD_PRIORITY_URGENT_DISPLAY" "I" (:public :static :final) -8)
  (:field "THREAD_PRIORITY_VIDEO" "I" (:public :static :final) -10)
  (:field "THREAD_PRIORITY_AUDIO" "I" (:public :static :final) -16)
  (:field "THREAD_PRIORITY_URGENT_AUDIO" "I" (:public :static :final) -19)
  (:field "THREAD_PRIORITY_MORE_FAVORABLE" "I" (:public :static :final) -1)
  (:field "THREAD_PRIORITY_LESS_FAVORABLE" "I" (:public :static :final) 1)
  (:field "APP_UID" "I" (:public :static :final) 10123)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "myPid" "()I" () (:public :static)
    (java-return (dex-long-to-int (dex-invoke-interface
                                    (dex-invoke-static "Ljava/lang/ProcessHandle;" "current"
                                      "()Ljava/lang/ProcessHandle;") "Ljava/lang/ProcessHandle;" "pid" "()J"))))
  (:method "myTid" "()I" () (:public :static)
    (java-return (dex-long-to-int (dex-invoke-virtual
                                    (dex-invoke-static "Ljava/lang/Thread;" "currentThread"
                                      "()Ljava/lang/Thread;") "Ljava/lang/Thread;" "threadId" "()J"))))
  (:method "myUid" "()I" () (:public :static) (java-return (dex-sget :self "APP_UID" "I")))
  (:method "myUserHandle" "()Landroid/os/UserHandle;" () (:public :static)
    (java-return (dex-invoke-static "Landroid/os/UserHandle;" "of" "(I)Landroid/os/UserHandle;" 0)))
  (:method "isApplicationUid" "(I)Z" (uid) (:public :static)
    (java-return (b2i (dex-if-ge (dex-rem-int uid 100000) (dex-sget :self "FIRST_APPLICATION_UID" "I")))))
  (:method "isIsolated" "()Z" () (:public :static) (java-return 0))
  (:method "isSdkSandbox" "()Z" () (:public :static) (java-return 0))
  (:method "is64Bit" "()Z" () (:public :static) (java-return 1))
  (:method "getStartElapsedRealtime" "()J" () (:public :static) (java-return (dex-int-to-long 0)))
  (:method "getStartUptimeMillis" "()J" () (:public :static) (java-return (dex-int-to-long 0)))
  (:method "getStartRequestedElapsedRealtime" "()J" () (:public :static) (java-return (dex-int-to-long 0)))
  (:method "getStartRequestedUptimeMillis" "()J" () (:public :static) (java-return (dex-int-to-long 0)))
  (:method "myProcessName" "()Ljava/lang/String;" () (:public :static)
    (java-return (dex-invoke-static "Lsnx/android/Main;" "processName" "()Ljava/lang/String;")))
  (:method "setThreadPriority" "(II)V" (tid priority) (:public :static))
  (:method "setThreadPriority" "(I)V" (priority) (:public :static))
  (:method "getThreadPriority" "(I)I" (tid) (:public :static)
    (java-return (dex-sget :self "THREAD_PRIORITY_DEFAULT" "I")))
  (:method "killProcess" "(I)V" (pid) (:public :static)
    (when (dex-if-eq pid (dex-invoke-static :self "myPid" "()I"))
      (dex-invoke-static "Ljava/lang/System;" "exit" "(I)V" 0)))
  (:method "sendSignal" "(II)V" (pid signal) (:public :static)
    (when (and
            (dex-if-eq pid (dex-invoke-static :self "myPid" "()I"))
            (dex-if-eq signal (dex-sget :self "SIGNAL_KILL" "I")))
      (dex-invoke-virtual (dex-invoke-static "Ljava/lang/Runtime;" "getRuntime" "()Ljava/lang/Runtime;")
        "Ljava/lang/Runtime;" "halt" "(I)V" 137)))
  (:method "getElapsedCpuTime" "()J" () (:public :static)
    (java-return (dex-invoke-static "Landroid/os/SystemClock;" "uptimeMillis" "()J")))
  (:method "getUidForName" "(Ljava/lang/String;)I" (name) (:public :static) (java-return -1))
  (:method "getGidForName" "(Ljava/lang/String;)I" (name) (:public :static) (java-return -1)))
(java-class "Landroid/os/RemoteCallbackList;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/RemoteCallbackList.java")
  (:field "callbacks" "Ljava/util/LinkedHashMap;" (:private :final))
  (:field "active" "Ljava/util/ArrayList;" (:private))
  (:field "killed" "Z" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "callbacks" "Ljava/util/LinkedHashMap;" (java-new "Ljava/util/LinkedHashMap;" "()V")))
  (:method "register" "(Landroid/os/IInterface;)Z" (callback) (:public)
    (java-return (dex-invoke-virtual this :self "register" "(Landroid/os/IInterface;Ljava/lang/Object;)Z"
                   callback 0)))
  (:method "register" "(Landroid/os/IInterface;Ljava/lang/Object;)Z" (callback cookie) (:public)
    (let ((%monitor-1 (java-field "callbacks" "Ljava/util/LinkedHashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-nez (java-field "killed" "Z")) (java-return 0))
          (dex-check-cast "[Ljava/lang/Object;"
            (dex-invoke-virtual (java-field "callbacks" "Ljava/util/LinkedHashMap;")
              "Ljava/util/LinkedHashMap;" "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
              (dex-invoke-interface callback "Landroid/os/IInterface;" "asBinder" "()Landroid/os/IBinder;")
              (java-array "[Ljava/lang/Object;" callback cookie)))
          (java-return 1))
        (dex-monitor-exit %monitor-1))))
  (:method "unregister" "(Landroid/os/IInterface;)Z" (callback) (:public)
    (let ((%monitor-1 (java-field "callbacks" "Ljava/util/LinkedHashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (b2i (dex-if-nez (dex-check-cast "[Ljava/lang/Object;"
                                        (dex-invoke-virtual
                                          (java-field "callbacks" "Ljava/util/LinkedHashMap;")
                                          "Ljava/util/LinkedHashMap;" "remove"
                                          "(Ljava/lang/Object;)Ljava/lang/Object;"
                                          (dex-invoke-interface callback "Landroid/os/IInterface;" "asBinder"
                                            "()Landroid/os/IBinder;"))))))
        (dex-monitor-exit %monitor-1))))
  (:method "kill" "()V" () (:public)
    (let ((%monitor-1 (java-field "callbacks" "Ljava/util/LinkedHashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (dex-invoke-virtual (java-field "callbacks" "Ljava/util/LinkedHashMap;") "Ljava/util/LinkedHashMap;"
            "clear" "()V")
          (java-set-field "killed" "Z" 1))
        (dex-monitor-exit %monitor-1))))
  (:method "onCallbackDied" "(Landroid/os/IInterface;)V" (callback) (:public))
  (:method "onCallbackDied" "(Landroid/os/IInterface;Ljava/lang/Object;)V" (callback cookie) (:public)
    (dex-invoke-virtual this :self "onCallbackDied" "(Landroid/os/IInterface;)V" callback))
  (:method "beginBroadcast" "()I" () (:public)
    (let ((%monitor-1 (java-field "callbacks" "Ljava/util/LinkedHashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-nez (java-field "active" "Ljava/util/ArrayList;"))
            (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                         (dex-const-string "beginBroadcast() called while already in a broadcast"))))
          (java-set-field "active" "Ljava/util/ArrayList;"
            (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
              (dex-invoke-virtual (java-field "callbacks" "Ljava/util/LinkedHashMap;")
                "Ljava/util/LinkedHashMap;" "values" "()Ljava/util/Collection;")))
          (java-return (dex-invoke-virtual (java-field "active" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "size" "()I")))
        (dex-monitor-exit %monitor-1))))
  (:method "getBroadcastItem" "(I)Landroid/os/IInterface;" (index) (:public)
    (java-return (dex-check-cast "Landroid/os/IInterface;"
                   (dex-aget-object
                     (dex-check-cast "[Ljava/lang/Object;"
                       (dex-invoke-virtual (java-field "active" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" index)) 0))))
  (:method "getBroadcastCookie" "(I)Ljava/lang/Object;" (index) (:public)
    (java-return (dex-aget-object
                   (dex-check-cast "[Ljava/lang/Object;"
                     (dex-invoke-virtual (java-field "active" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                       "get" "(I)Ljava/lang/Object;" index)) 1)))
  (:method "finishBroadcast" "()V" () (:public)
    (let ((%monitor-1 (java-field "callbacks" "Ljava/util/LinkedHashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect (java-set-field "active" "Ljava/util/ArrayList;" 0) (dex-monitor-exit %monitor-1))))
  (:method "getRegisteredCallbackCount" "()I" () (:public)
    (let ((%monitor-1 (java-field "callbacks" "Ljava/util/LinkedHashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-invoke-virtual (java-field "callbacks" "Ljava/util/LinkedHashMap;")
                       "Ljava/util/LinkedHashMap;" "size" "()I"))
        (dex-monitor-exit %monitor-1))))
  (:method "getRegisteredCallbackItem" "(I)Landroid/os/IInterface;" (index) (:public)
    (let ((%monitor-1 (java-field "callbacks" "Ljava/util/LinkedHashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (let ((i 0))
          (java-for-each (e "Ljava/util/Set;"
                           (dex-invoke-virtual (java-field "callbacks" "Ljava/util/LinkedHashMap;")
                             "Ljava/util/LinkedHashMap;" "entrySet" "()Ljava/util/Set;")
                           :as "Ljava/util/Map$Entry;")
            (when (dex-if-eq (let* ((%old-4 i) (%new-5 (dex-add-int %old-4 1))) (setq i %new-5) %old-4) index)
              (java-return (dex-check-cast "Landroid/os/IInterface;"
                             (dex-aget-object
                               (dex-check-cast "[Ljava/lang/Object;"
                                 (dex-invoke-interface e "Ljava/util/Map$Entry;" "getValue"
                                   "()Ljava/lang/Object;")) 0)))))
          (java-return 0))
        (dex-monitor-exit %monitor-1)))))
(java-class "Landroid/os/RemoteException;"
  (:super "Landroid/util/AndroidException;" :access (:public) :source "android/os/RemoteException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Landroid/util/AndroidException;" "<init>" "(Ljava/lang/String;)V" message))
  (:method "rethrowAsRuntimeException" "()Ljava/lang/RuntimeException;" () (:public)
    (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/Throwable;)V" this)))
  (:method "rethrowFromSystemServer" "()Ljava/lang/RuntimeException;" () (:public)
    (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/Throwable;)V" this))))
(java-class "Landroid/os/ResultReceiver;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/os/ResultReceiver.java")
  (:field "handler" "Landroid/os/Handler;" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/os/Handler;)V" (handler) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handler" "Landroid/os/Handler;" handler))
  (:method "send" "(ILandroid/os/Bundle;)V" (result-code result-data) (:public)
    (if (dex-if-nez (java-field "handler" "Landroid/os/Handler;"))
      (dex-invoke-virtual (java-field "handler" "Landroid/os/Handler;") "Landroid/os/Handler;" "post"
        "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
          (:invoke-direct :self "lambda$send$0" "(ILandroid/os/Bundle;)V") this result-code result-data))
      (dex-invoke-virtual this :self "onReceiveResult" "(ILandroid/os/Bundle;)V" result-code result-data)))
  (:method "onReceiveResult" "(ILandroid/os/Bundle;)V" (result-code result-data) (:protected))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/ResultReceiver$1;" "()V")))
  (:method "lambda$send$0" "(ILandroid/os/Bundle;)V" (result-code result-data) (:private :synthetic)
    (dex-invoke-virtual this :self "onReceiveResult" "(ILandroid/os/Bundle;)V" result-code result-data)))
(java-class "Landroid/os/ResultReceiver$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/ResultReceiver.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/ResultReceiver;" (in) (:public)
    (java-return (dex-check-cast "Landroid/os/ResultReceiver;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/os/ResultReceiver;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/ResultReceiver;" size))))
(java-class "Landroid/os/StatFs;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/StatFs.java")
  (:field "BLOCK" "J" (:private :static :final) 4096)
  (:field "file" "Ljava/io/File;" (:private))
  (:method "<init>" "(Ljava/lang/String;)V" (path) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (dex-invoke-virtual this :self "restat" "(Ljava/lang/String;)V" path))
  (:method "restat" "(Ljava/lang/String;)V" (path) (:public)
    (let ((f (java-new "Ljava/io/File;" "(Ljava/lang/String;)V" path)))
      (when (not (dex-if-nez (dex-invoke-virtual f "Ljava/io/File;" "exists" "()Z")))
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (java-string "Invalid path: " ("Ljava/lang/String;" path)))))
      (java-set-field "file" "Ljava/io/File;" f)))
  (:method "getBlockSizeLong" "()J" () (:public) (java-return (dex-sget-wide :self "BLOCK" "J")))
  (:method "getBlockCountLong" "()J" () (:public)
    (java-return (dex-div-long
                   (dex-invoke-virtual (java-field "file" "Ljava/io/File;") "Ljava/io/File;" "getTotalSpace"
                     "()J") (dex-sget-wide :self "BLOCK" "J"))))
  (:method "getFreeBlocksLong" "()J" () (:public)
    (java-return (dex-div-long
                   (dex-invoke-virtual (java-field "file" "Ljava/io/File;") "Ljava/io/File;" "getFreeSpace"
                     "()J") (dex-sget-wide :self "BLOCK" "J"))))
  (:method "getAvailableBlocksLong" "()J" () (:public)
    (java-return (dex-div-long
                   (dex-invoke-virtual (java-field "file" "Ljava/io/File;") "Ljava/io/File;" "getUsableSpace"
                     "()J") (dex-sget-wide :self "BLOCK" "J"))))
  (:method "getFreeBytes" "()J" () (:public)
    (java-return (dex-invoke-virtual (java-field "file" "Ljava/io/File;") "Ljava/io/File;" "getFreeSpace"
                   "()J")))
  (:method "getAvailableBytes" "()J" () (:public)
    (java-return (dex-invoke-virtual (java-field "file" "Ljava/io/File;") "Ljava/io/File;" "getUsableSpace"
                   "()J")))
  (:method "getTotalBytes" "()J" () (:public)
    (java-return (dex-invoke-virtual (java-field "file" "Ljava/io/File;") "Ljava/io/File;" "getTotalSpace"
                   "()J")))
  (:method "getBlockSize" "()I" () (:public)
    (java-return (dex-long-to-int (dex-sget-wide :self "BLOCK" "J"))))
  (:method "getBlockCount" "()I" () (:public)
    (java-return (dex-long-to-int (dex-invoke-static "Ljava/lang/Math;" "min" "(JJ)J"
                                    (dex-int-to-long (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
                                    (dex-invoke-virtual this :self "getBlockCountLong" "()J")))))
  (:method "getFreeBlocks" "()I" () (:public)
    (java-return (dex-long-to-int (dex-invoke-static "Ljava/lang/Math;" "min" "(JJ)J"
                                    (dex-int-to-long (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
                                    (dex-invoke-virtual this :self "getFreeBlocksLong" "()J")))))
  (:method "getAvailableBlocks" "()I" () (:public)
    (java-return (dex-long-to-int (dex-invoke-static "Ljava/lang/Math;" "min" "(JJ)J"
                                    (dex-int-to-long (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
                                    (dex-invoke-virtual this :self "getAvailableBlocksLong" "()J"))))))
(java-class "Landroid/os/StrictMode;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/StrictMode.java")
  (:field "threadPolicy" "Ljava/lang/ThreadLocal;" (:private :static :final))
  (:field "vmPolicy" "Landroid/os/StrictMode$VmPolicy;" (:private :static))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "setThreadPolicy" "(Landroid/os/StrictMode$ThreadPolicy;)V" (policy) (:public :static)
    (dex-invoke-virtual (dex-sget-object :self "threadPolicy" "Ljava/lang/ThreadLocal;")
      "Ljava/lang/ThreadLocal;" "set" "(Ljava/lang/Object;)V" policy))
  (:method "getThreadPolicy" "()Landroid/os/StrictMode$ThreadPolicy;" () (:public :static)
    (java-return (dex-check-cast "Landroid/os/StrictMode$ThreadPolicy;"
                   (dex-invoke-virtual (dex-sget-object :self "threadPolicy" "Ljava/lang/ThreadLocal;")
                     "Ljava/lang/ThreadLocal;" "get" "()Ljava/lang/Object;"))))
  (:method "allowThreadDiskWrites" "()Landroid/os/StrictMode$ThreadPolicy;" () (:public :static)
    (java-return (dex-check-cast "Landroid/os/StrictMode$ThreadPolicy;"
                   (dex-invoke-virtual (dex-sget-object :self "threadPolicy" "Ljava/lang/ThreadLocal;")
                     "Ljava/lang/ThreadLocal;" "get" "()Ljava/lang/Object;"))))
  (:method "allowThreadDiskReads" "()Landroid/os/StrictMode$ThreadPolicy;" () (:public :static)
    (java-return (dex-check-cast "Landroid/os/StrictMode$ThreadPolicy;"
                   (dex-invoke-virtual (dex-sget-object :self "threadPolicy" "Ljava/lang/ThreadLocal;")
                     "Ljava/lang/ThreadLocal;" "get" "()Ljava/lang/Object;"))))
  (:method "setVmPolicy" "(Landroid/os/StrictMode$VmPolicy;)V" (policy) (:public :static)
    (dex-sput-object :self "vmPolicy" "Landroid/os/StrictMode$VmPolicy;" policy))
  (:method "getVmPolicy" "()Landroid/os/StrictMode$VmPolicy;" () (:public :static)
    (java-return (dex-sget-object :self "vmPolicy" "Landroid/os/StrictMode$VmPolicy;")))
  (:method "enableDefaults" "()V" () (:public :static))
  (:method "noteSlowCall" "(Ljava/lang/String;)V" (name) (:public :static))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "threadPolicy" "Ljava/lang/ThreadLocal;"
      (dex-invoke-static "Ljava/lang/ThreadLocal;" "withInitial"
        "(Ljava/util/function/Supplier;)Ljava/lang/ThreadLocal;"
        (dex-invoke-custom "Ljava/util/function/Supplier;" "get" "()Ljava/lang/Object;"
          (:invoke-static :self "lambda$static$0" "()Landroid/os/StrictMode$ThreadPolicy;"))))
    (dex-sput-object :self "vmPolicy" "Landroid/os/StrictMode$VmPolicy;"
      (dex-sget-object "Landroid/os/StrictMode$VmPolicy;" "LAX" "Landroid/os/StrictMode$VmPolicy;")))
  (:method "lambda$static$0" "()Landroid/os/StrictMode$ThreadPolicy;" () (:private :static :synthetic)
    (java-return (dex-sget-object "Landroid/os/StrictMode$ThreadPolicy;" "LAX"
                   "Landroid/os/StrictMode$ThreadPolicy;"))))
(java-class "Landroid/os/StrictMode$ThreadPolicy;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/os/StrictMode.java"
    :outer "Landroid/os/StrictMode;")
  (:field "LAX" "Landroid/os/StrictMode$ThreadPolicy;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "LAX" :self (java-new :self "()V"))))
(java-class "Landroid/os/StrictMode$ThreadPolicy$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/os/StrictMode.java"
    :outer "Landroid/os/StrictMode$ThreadPolicy;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Landroid/os/StrictMode$ThreadPolicy;)V" (policy) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "detectAll" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public) (java-return this))
  (:method "permitAll" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public) (java-return this))
  (:method "detectNetwork" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public) (java-return this))
  (:method "permitNetwork" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public) (java-return this))
  (:method "detectDiskReads" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public) (java-return this))
  (:method "permitDiskReads" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public) (java-return this))
  (:method "detectDiskWrites" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public)
    (java-return this))
  (:method "permitDiskWrites" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public)
    (java-return this))
  (:method "detectCustomSlowCalls" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public)
    (java-return this))
  (:method "permitCustomSlowCalls" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public)
    (java-return this))
  (:method "detectResourceMismatches" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public)
    (java-return this))
  (:method "detectUnbufferedIo" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public)
    (java-return this))
  (:method "permitUnbufferedIo" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public)
    (java-return this))
  (:method "penaltyLog" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public) (java-return this))
  (:method "penaltyDeath" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public) (java-return this))
  (:method "penaltyDialog" "()Landroid/os/StrictMode$ThreadPolicy$Builder;" () (:public) (java-return this))
  (:method "build" "()Landroid/os/StrictMode$ThreadPolicy;" () (:public)
    (java-return (java-new "Landroid/os/StrictMode$ThreadPolicy;" "()V"))))
(java-class "Landroid/os/StrictMode$VmPolicy;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/os/StrictMode.java"
    :outer "Landroid/os/StrictMode;")
  (:field "LAX" "Landroid/os/StrictMode$VmPolicy;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "LAX" :self (java-new :self "()V"))))
(java-class "Landroid/os/StrictMode$VmPolicy$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/os/StrictMode.java"
    :outer "Landroid/os/StrictMode$VmPolicy;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "<init>" "(Landroid/os/StrictMode$VmPolicy;)V" (policy) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "detectAll" "()Landroid/os/StrictMode$VmPolicy$Builder;" () (:public) (java-return this))
  (:method "detectLeakedClosableObjects" "()Landroid/os/StrictMode$VmPolicy$Builder;" () (:public)
    (java-return this))
  (:method "permitUnsafeIntentLaunch" "()Landroid/os/StrictMode$VmPolicy$Builder;" () (:public)
    (java-return this))
  (:method "penaltyLog" "()Landroid/os/StrictMode$VmPolicy$Builder;" () (:public) (java-return this))
  (:method "penaltyDeath" "()Landroid/os/StrictMode$VmPolicy$Builder;" () (:public) (java-return this))
  (:method "build" "()Landroid/os/StrictMode$VmPolicy;" () (:public)
    (java-return (java-new "Landroid/os/StrictMode$VmPolicy;" "()V"))))
(java-class "Landroid/os/SystemClock;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/SystemClock.java")
  (:field "START" "J" (:private :static :final))
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "uptimeMillis" "()J" () (:public :static)
    (java-return (dex-div-long
                   (dex-sub-long (dex-invoke-static "Ljava/lang/System;" "nanoTime" "()J")
                     (dex-sget-wide :self "START" "J")) (dex-int-to-long 1000000))))
  (:method "uptimeNanos" "()J" () (:public :static)
    (java-return (dex-sub-long (dex-invoke-static "Ljava/lang/System;" "nanoTime" "()J")
                   (dex-sget-wide :self "START" "J"))))
  (:method "elapsedRealtime" "()J" () (:public :static)
    (java-return (dex-invoke-static :self "uptimeMillis" "()J")))
  (:method "elapsedRealtimeNanos" "()J" () (:public :static)
    (java-return (dex-invoke-static :self "uptimeNanos" "()J")))
  (:method "currentThreadTimeMillis" "()J" () (:public :static)
    (java-return (dex-invoke-static :self "uptimeMillis" "()J")))
  (:method "currentThreadTimeMicro" "()J" () (:public :static)
    (java-return (dex-div-long (dex-invoke-static :self "uptimeNanos" "()J") (dex-int-to-long 1000))))
  (:method "currentTimeMicro" "()J" () (:public :static)
    (java-return (dex-mul-long (dex-invoke-static "Ljava/lang/System;" "currentTimeMillis" "()J")
                   (dex-int-to-long 1000))))
  (:method "setCurrentTimeMillis" "(J)Z" (millis) (:public :static) (java-return 0))
  (:method "currentNetworkTimeClock" "()Ljava/time/Clock;" () (:public :static)
    (java-return (dex-invoke-static "Ljava/time/Clock;" "systemUTC" "()Ljava/time/Clock;")))
  (:method "currentGnssTimeClock" "()Ljava/time/Clock;" () (:public :static)
    (java-return (dex-invoke-static "Ljava/time/Clock;" "systemUTC" "()Ljava/time/Clock;")))
  (:method "sleep" "(J)V" (ms) (:public :static)
    (let ((end (dex-add-long (dex-invoke-static :self "uptimeMillis" "()J") ms)))
      (let ((interrupted 0))
        (java-loop ((dex-if-gtz (dex-cmp-long ms (dex-int-to-long 0))))
          (dex-try
            (dex-invoke-static "Ljava/lang/Thread;" "sleep" "(J)V" ms)
            (:catch ("Ljava/lang/InterruptedException;") e (setq interrupted 1)))
          (setq ms (dex-sub-long end (dex-invoke-static :self "uptimeMillis" "()J"))))
        (when (dex-if-nez interrupted)
          (dex-invoke-virtual (dex-invoke-static "Ljava/lang/Thread;" "currentThread" "()Ljava/lang/Thread;")
            "Ljava/lang/Thread;" "interrupt" "()V")))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-wide :self "START" "J"
      (dex-sub-long (dex-invoke-static "Ljava/lang/System;" "nanoTime" "()J") 60000000000))))
(java-class "Landroid/os/SystemProperties;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/SystemProperties.java")
  (:field "values" "Ljava/util/HashMap;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "get" "(Ljava/lang/String;)Ljava/lang/String;" (key) (:public :static)
    (java-return (dex-invoke-static :self "get" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" key
                   (dex-const-string ""))))
  (:method "get" "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;" (key def) (:public :static)
    (let ((%monitor-1 (dex-sget-object :self "values" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-check-cast "Ljava/lang/String;"
                       (dex-invoke-virtual (dex-sget-object :self "values" "Ljava/util/HashMap;")
                         "Ljava/util/HashMap;" "getOrDefault"
                         "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key def)))
        (dex-monitor-exit %monitor-1))))
  (:method "getInt" "(Ljava/lang/String;I)I" (key def) (:public :static)
    (dex-try
      (java-return (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I"
                     (dex-invoke-static :self "get" "(Ljava/lang/String;)Ljava/lang/String;" key)))
      (:catch ("Ljava/lang/NumberFormatException;") e (java-return def))))
  (:method "getLong" "(Ljava/lang/String;J)J" (key def) (:public :static)
    (dex-try
      (java-return (dex-invoke-static "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;)J"
                     (dex-invoke-static :self "get" "(Ljava/lang/String;)Ljava/lang/String;" key)))
      (:catch ("Ljava/lang/NumberFormatException;") e (java-return def))))
  (:method "getBoolean" "(Ljava/lang/String;Z)Z" (key def) (:public :static)
    (let ((v (dex-invoke-static :self "get" "(Ljava/lang/String;)Ljava/lang/String;" key)))
      (when (or
              (or
                (or
                  (or
                    (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                  (dex-const-string "1")))
                    (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                  (dex-const-string "y"))))
                  (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                (dex-const-string "yes"))))
                (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                              (dex-const-string "on"))))
              (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                            (dex-const-string "true"))))
        (java-return 1))
      (when (or
              (or
                (or
                  (or
                    (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                  (dex-const-string "0")))
                    (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                  (dex-const-string "n"))))
                  (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                (dex-const-string "no"))))
                (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                              (dex-const-string "off"))))
              (dex-if-nez (dex-invoke-virtual v "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                            (dex-const-string "false"))))
        (java-return 0))
      (java-return def)))
  (:method "set" "(Ljava/lang/String;Ljava/lang/String;)V" (key val) (:public :static)
    (let ((%monitor-1 (dex-sget-object :self "values" "Ljava/util/HashMap;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-check-cast "Ljava/lang/String;"
          (dex-invoke-virtual (dex-sget-object :self "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
            "put" "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" key val))
        (dex-monitor-exit %monitor-1))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "values" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "ro.build.version.sdk")
        (dex-const-string "36")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-const-string "ro.build.version.release") (dex-const-string "16")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "ro.product.cpu.abi")
        (dex-const-string "arm64-v8a")))
    (dex-check-cast "Ljava/lang/String;"
      (dex-invoke-virtual (dex-sget-object :self "values" "Ljava/util/HashMap;") "Ljava/util/HashMap;" "put"
        "(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;" (dex-const-string "ro.debuggable")
        (dex-const-string "0")))))
(java-class "Landroid/os/Trace;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/os/Trace.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isEnabled" "()Z" () (:public :static) (java-return 0))
  (:method "beginSection" "(Ljava/lang/String;)V" (name) (:public :static))
  (:method "endSection" "()V" () (:public :static))
  (:method "beginAsyncSection" "(Ljava/lang/String;I)V" (name cookie) (:public :static))
  (:method "endAsyncSection" "(Ljava/lang/String;I)V" (name cookie) (:public :static))
  (:method "setCounter" "(Ljava/lang/String;J)V" (name value) (:public :static))
  (:method "isTagEnabled" "(J)Z" (tag) (:public :static) (java-return 0))
  (:method "traceBegin" "(JLjava/lang/String;)V" (tag name) (:public :static))
  (:method "traceEnd" "(J)V" (tag) (:public :static))
  (:method "asyncTraceBegin" "(JLjava/lang/String;I)V" (tag name cookie) (:public :static))
  (:method "asyncTraceEnd" "(JLjava/lang/String;I)V" (tag name cookie) (:public :static))
  (:method "traceCounter" "(JLjava/lang/String;I)V" (tag name value) (:public :static)))
(java-class "Landroid/os/TransactionTooLargeException;"
  (:super "Landroid/os/RemoteException;" :access (:public)
    :source "android/os/TransactionTooLargeException.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/os/RemoteException;" "<init>" "()V"))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Landroid/os/RemoteException;" "<init>" "(Ljava/lang/String;)V" message))
  (:method "<init>" "(Ljava/lang/String;Ljava/lang/Throwable;)V" (message cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/os/RemoteException;" "<init>" "(Ljava/lang/String;)V" message)
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause))
  (:method "<init>" "(Ljava/lang/Exception;)V" (cause) (:public :constructor)
    (dex-invoke-direct this "Landroid/os/RemoteException;" "<init>" "(Ljava/lang/String;)V"
      (if (dex-if-nez cause)
        (dex-invoke-virtual cause "Ljava/lang/Exception;" "toString" "()Ljava/lang/String;")
        0))
    (dex-invoke-virtual this :self "initCause" "(Ljava/lang/Throwable;)Ljava/lang/Throwable;" cause)))
(java-class "Landroid/os/UserHandle;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/os/UserHandle.java")
  (:field "OWNER" "Landroid/os/UserHandle;" (:public :static :final))
  (:field "SYSTEM" "Landroid/os/UserHandle;" (:public :static :final))
  (:field "ALL" "Landroid/os/UserHandle;" (:public :static :final))
  (:field "CURRENT" "Landroid/os/UserHandle;" (:public :static :final))
  (:field "PER_USER_RANGE" "I" (:public :static :final) 100000)
  (:field "handle" "I" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(I)V" (h) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handle" "I" h))
  (:method "of" "(I)Landroid/os/UserHandle;" (user-id) (:public :static)
    (java-return (if (dex-if-eqz user-id)
                   (dex-sget-object :self "OWNER" :self)
                   (java-new :self "(I)V" user-id))))
  (:method "getUserHandleForUid" "(I)Landroid/os/UserHandle;" (uid) (:public :static)
    (java-return (dex-invoke-static :self "of" "(I)Landroid/os/UserHandle;"
                   (dex-div-int uid (dex-sget :self "PER_USER_RANGE" "I")))))
  (:method "getUserId" "(I)I" (uid) (:public :static)
    (java-return (dex-div-int uid (dex-sget :self "PER_USER_RANGE" "I"))))
  (:method "myUserId" "()I" () (:public :static) (java-return 0))
  (:method "getIdentifier" "()I" () (:public) (java-return (java-field "handle" "I")))
  (:method "isSystem" "()Z" () (:public) (java-return (b2i (dex-if-eqz (java-field "handle" "I")))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((u 0))
      (block method
        (java-return (b2i (and
                            (java-instance u :self o)
                            (dex-if-eq (dex-iget u :self "handle" "I") (java-field "handle" "I"))))))))
  (:method "hashCode" "()I" () (:public) (java-return (java-field "handle" "I")))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "UserHandle{" ("I" (java-field "handle" "I")) "}")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "handle" "I")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "OWNER" :self (java-new :self "(I)V" 0))
    (dex-sput-object :self "SYSTEM" :self (dex-sget-object :self "OWNER" :self))
    (dex-sput-object :self "ALL" :self (java-new :self "(I)V" -1))
    (dex-sput-object :self "CURRENT" :self (java-new :self "(I)V" -2))
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/UserHandle$1;" "()V"))))
(java-class "Landroid/os/UserHandle$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/UserHandle.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/UserHandle;" (in) (:public)
    (java-return (dex-invoke-static "Landroid/os/UserHandle;" "of" "(I)Landroid/os/UserHandle;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I"))))
  (:method "newArray" "(I)[Landroid/os/UserHandle;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/UserHandle;" size))))
(java-class "Landroid/os/UserManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/UserManager.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "isUserUnlocked" "()Z" () (:public) (java-return 1))
  (:method "isUserUnlocked" "(Landroid/os/UserHandle;)Z" (user) (:public) (java-return 1))
  (:method "isDemoUser" "()Z" () (:public) (java-return 0))
  (:method "isManagedProfile" "()Z" () (:public) (java-return 0))
  (:method "isSystemUser" "()Z" () (:public) (java-return 1))
  (:method "isUserAGoat" "()Z" () (:public) (java-return 0))
  (:method "isUserRunning" "(Landroid/os/UserHandle;)Z" (user) (:public) (java-return 1))
  (:method "getUserForSerialNumber" "(J)Landroid/os/UserHandle;" (serial) (:public)
    (java-return (dex-sget-object "Landroid/os/UserHandle;" "OWNER" "Landroid/os/UserHandle;")))
  (:method "getSerialNumberForUser" "(Landroid/os/UserHandle;)J" (user) (:public)
    (java-return (dex-int-to-long 0)))
  (:method "getUserProfiles" "()Ljava/util/List;" () (:public)
    (java-return (dex-invoke-static "Ljava/util/List;" "of" "(Ljava/lang/Object;)Ljava/util/List;"
                   (dex-sget-object "Landroid/os/UserHandle;" "OWNER" "Landroid/os/UserHandle;"))))
  (:method "getUserRestrictions" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-new "Landroid/os/Bundle;" "()V")))
  (:method "getApplicationRestrictions" "(Ljava/lang/String;)Landroid/os/Bundle;" (package-name) (:public)
    (java-return (java-new "Landroid/os/Bundle;" "()V")))
  (:method "hasUserRestriction" "(Ljava/lang/String;)Z" (key) (:public) (java-return 0))
  (:method "supportsMultipleUsers" "()Z" () (:public :static) (java-return 0)))
(java-class "Landroid/os/VibrationEffect;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :abstract)
    :source "android/os/VibrationEffect.java")
  (:field "DEFAULT_AMPLITUDE" "I" (:public :static :final) -1)
  (:field "EFFECT_CLICK" "I" (:public :static :final) 0)
  (:field "EFFECT_DOUBLE_CLICK" "I" (:public :static :final) 1)
  (:field "EFFECT_TICK" "I" (:public :static :final) 2)
  (:field "EFFECT_HEAVY_CLICK" "I" (:public :static :final) 5)
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createOneShot" "(JI)Landroid/os/VibrationEffect;" (milliseconds amplitude) (:public :static)
    (when (dex-if-lez (dex-cmp-long milliseconds (dex-int-to-long 0)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Timing must be greater than zero."))))
    (dex-invoke-static :self "checkAmplitude" "(I)V" amplitude)
    (java-return (java-new "Landroid/os/VibrationEffect$Waveform;" "([J[II)V" (java-array "[J" milliseconds)
                   (java-array "[I" amplitude) -1)))
  (:method "createWaveform" "([JI)Landroid/os/VibrationEffect;" (timings repeat) (:public :static)
    (let ((amplitudes (dex-new-array "[I" (dex-array-length timings))))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-array-length amplitudes)) (setq i (dex-add-int i 1)))
          (let* ((%array-3 amplitudes) (%index-4 i))
            (dex-aput %array-3 %index-4
              (if (dex-if-eqz (dex-rem-int i 2)) 0 (dex-sget :self "DEFAULT_AMPLITUDE" "I"))))))
      (java-return (dex-invoke-static :self "createWaveform" "([J[II)Landroid/os/VibrationEffect;" timings
                     amplitudes repeat))))
  (:method "createWaveform" "([J[II)Landroid/os/VibrationEffect;" (timings amplitudes repeat)
      (:public :static)
    (when (or
            (dex-if-eqz (dex-array-length timings))
            (dex-if-ne (dex-array-length timings) (dex-array-length amplitudes)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Timing and amplitude arrays must be of equal length and not empty."))))
    (when (or (dex-if-lt repeat -1) (dex-if-ge repeat (dex-array-length timings)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Repeat index must be within the bounds of the timings array."))))
    (java-for-each (t% "[J" timings)
      (when (dex-if-ltz (dex-cmp-long t% (dex-int-to-long 0)))
        (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                     (dex-const-string "Timings must all be non-negative.")))))
    (java-for-each (a "[I" amplitudes)
      (when (dex-if-nez a) (dex-invoke-static :self "checkAmplitude" "(I)V" a)))
    (java-return (java-new "Landroid/os/VibrationEffect$Waveform;" "([J[II)V"
                   (dex-check-cast "[J" (dex-invoke-virtual timings "[J" "clone" "()Ljava/lang/Object;"))
                   (dex-check-cast "[I" (dex-invoke-virtual amplitudes "[I" "clone" "()Ljava/lang/Object;"))
                   repeat)))
  (:method "createPredefined" "(I)Landroid/os/VibrationEffect;" (effect-id) (:public :static)
    (java-return (java-new "Landroid/os/VibrationEffect$Predefined;" "(I)V" effect-id)))
  (:method "checkAmplitude" "(I)V" (amplitude) (:private :static)
    (when (and
            (dex-if-ne amplitude (dex-sget :self "DEFAULT_AMPLITUDE" "I"))
            (or (dex-if-lt amplitude 1) (dex-if-gt amplitude 255)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string
                     "Amplitude must either be DEFAULT_AMPLITUDE, or between 1 and 255 inclusive.")))))
  (:method "getDuration" "()J" () (:public :abstract))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/VibrationEffect$1;" "()V"))))
(java-class "Landroid/os/VibrationEffect$Waveform;"
  (:super "Landroid/os/VibrationEffect;" :access (:private :static :final)
    :source "android/os/VibrationEffect.java" :outer "Landroid/os/VibrationEffect;")
  (:field "timings" "[J" (:final))
  (:field "amplitudes" "[I" (:final))
  (:field "repeat" "I" (:final))
  (:method "<init>" "([J[II)V" (timings amplitudes repeat) (:constructor)
    (dex-invoke-direct this "Landroid/os/VibrationEffect;" "<init>" "()V")
    (java-set-field "timings" "[J" timings)
    (java-set-field "amplitudes" "[I" amplitudes)
    (java-set-field "repeat" "I" repeat))
  (:method "getDuration" "()J" () (:public)
    (when (dex-if-gez (java-field "repeat" "I"))
      (java-return (dex-sget-wide "Ljava/lang/Long;" "MAX_VALUE" "J")))
    (let ((total (dex-int-to-long 0)))
      (java-for-each (t% "[J" (java-field "timings" "[J")) (setq total (dex-add-long total t%)))
      (java-return total))))
(java-class "Landroid/os/VibrationEffect$Predefined;"
  (:super "Landroid/os/VibrationEffect;" :access (:private :static :final)
    :source "android/os/VibrationEffect.java" :outer "Landroid/os/VibrationEffect;")
  (:field "id" "I" (:final))
  (:method "<init>" "(I)V" (id) (:constructor)
    (dex-invoke-direct this "Landroid/os/VibrationEffect;" "<init>" "()V")
    (java-set-field "id" "I" id))
  (:method "getDuration" "()J" () (:public) (java-return (dex-int-to-long -1))))
(java-class "Landroid/os/VibrationEffect$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/VibrationEffect.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/VibrationEffect;" (in) (:public)
    (java-return (dex-check-cast "Landroid/os/VibrationEffect;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/os/VibrationEffect;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/VibrationEffect;" size))))
(java-class "Landroid/os/Vibrator;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/os/Vibrator.java")
  (:field "VIBRATION_EFFECT_SUPPORT_UNKNOWN" "I" (:public :static :final) 0)
  (:field "VIBRATION_EFFECT_SUPPORT_YES" "I" (:public :static :final) 1)
  (:field "VIBRATION_EFFECT_SUPPORT_NO" "I" (:public :static :final) 2)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "hasVibrator" "()Z" () (:public) (java-return 0))
  (:method "hasAmplitudeControl" "()Z" () (:public) (java-return 0))
  (:method "getId" "()I" () (:public) (java-return -1))
  (:method "vibrate" "(J)V" (milliseconds) (:public))
  (:method "vibrate" "([JI)V" (pattern repeat) (:public))
  (:method "vibrate" "(Landroid/os/VibrationEffect;)V" (vibe) (:public))
  (:method "cancel" "()V" () (:public))
  (:method "getResonantFrequency" "()F" () (:public) (java-return (dex-sget "Ljava/lang/Float;" "NaN" "F")))
  (:method "getQFactor" "()F" () (:public) (java-return (dex-sget "Ljava/lang/Float;" "NaN" "F")))
  (:method "areAllEffectsSupported" "([I)I" (effect-ids) (:public :varargs)
    (java-return (dex-sget :self "VIBRATION_EFFECT_SUPPORT_NO" "I")))
  (:method "areAllPrimitivesSupported" "([I)Z" (primitive-ids) (:public :varargs) (java-return 0)))
(java-class "Landroid/os/VibratorManager;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/os/VibratorManager.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getVibratorIds" "()[I" () (:public :abstract))
  (:method "getVibrator" "(I)Landroid/os/Vibrator;" (vibrator-id) (:public :abstract))
  (:method "getDefaultVibrator" "()Landroid/os/Vibrator;" () (:public :abstract))
  (:method "cancel" "()V" () (:public :abstract))
  (:method "vibrate" "(Landroid/os/CombinedVibration;)V" (effect) (:public :final))
  (:method "none" "(Landroid/os/Vibrator;)Landroid/os/VibratorManager;" (default-vibrator) (:public :static)
    (java-return (java-new "Landroid/os/VibratorManager$1;" "(Landroid/os/Vibrator;)V" default-vibrator))))
(java-class "Landroid/os/VibratorManager$1;"
  (:super "Landroid/os/VibratorManager;" :source "android/os/VibratorManager.java")
  (:field "val$defaultVibrator" "Landroid/os/Vibrator;" (:final :synthetic))
  (:method "<init>" "(Landroid/os/Vibrator;)V" (default-vibrator) (:constructor)
    (java-set-field "val$defaultVibrator" "Landroid/os/Vibrator;" default-vibrator)
    (dex-invoke-direct this "Landroid/os/VibratorManager;" "<init>" "()V"))
  (:method "getVibratorIds" "()[I" () (:public) (java-return (dex-new-array "[I" 0)))
  (:method "getVibrator" "(I)Landroid/os/Vibrator;" (vibrator-id) (:public)
    (java-return (java-field "val$defaultVibrator" "Landroid/os/Vibrator;")))
  (:method "getDefaultVibrator" "()Landroid/os/Vibrator;" () (:public)
    (java-return (java-field "val$defaultVibrator" "Landroid/os/Vibrator;")))
  (:method "cancel" "()V" () (:public)))
(java-class "Landroid/os/WorkSource;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/os/WorkSource.java")
  (:field "uids" "[I" (:private))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "uids" "[I" (dex-new-array "[I" 0)))
  (:method "<init>" "(Landroid/os/WorkSource;)V" (orig) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "uids" "[I" (dex-new-array "[I" 0))
    (when (dex-if-nez orig)
      (java-set-field "uids" "[I"
        (dex-check-cast "[I" (dex-invoke-virtual (dex-iget-object orig :self "uids" "[I") "[I" "clone"
                               "()Ljava/lang/Object;")))))
  (:method "size" "()I" () (:public) (java-return (dex-array-length (java-field "uids" "[I"))))
  (:method "clear" "()V" () (:public) (java-set-field "uids" "[I" (dex-new-array "[I" 0)))
  (:method "isEmpty" "()Z" () (:public)
    (java-return (b2i (dex-if-eqz (dex-array-length (java-field "uids" "[I"))))))
  (:method "add" "(Landroid/os/WorkSource;)Z" (other) (:public)
    (let ((changed 0))
      (java-for-each (u "[I" (dex-iget-object other :self "uids" "[I"))
        (setq changed (dex-or-int changed (dex-invoke-direct this :self "addUid" "(I)Z" u))))
      (java-return changed)))
  (:method "addUid" "(I)Z" (uid) (:private)
    (when (dex-if-gez (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([II)I" (java-field "uids" "[I")
                        uid))
      (java-return 0))
    (java-set-field "uids" "[I"
      (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "uids" "[I")
        (dex-add-int (dex-array-length (java-field "uids" "[I")) 1)))
    (let* ((%array-1 (java-field "uids" "[I"))
           (%index-2 (dex-sub-int (dex-array-length (java-field "uids" "[I")) 1)))
      (dex-aput %array-1 %index-2 uid))
    (dex-invoke-static "Ljava/util/Arrays;" "sort" "([I)V" (java-field "uids" "[I"))
    (java-return 1))
  (:method "remove" "(Landroid/os/WorkSource;)Z" (other) (:public)
    (let ((kept (dex-invoke-interface
                  (dex-invoke-interface
                    (dex-invoke-static "Ljava/util/Arrays;" "stream" "([I)Ljava/util/stream/IntStream;"
                      (java-field "uids" "[I")) "Ljava/util/stream/IntStream;" "filter"
                    "(Ljava/util/function/IntPredicate;)Ljava/util/stream/IntStream;"
                    (dex-invoke-custom "Ljava/util/function/IntPredicate;" "test" "(I)Z"
                      (:invoke-static :self "lambda$remove$0" "(Landroid/os/WorkSource;I)Z") other))
                  "Ljava/util/stream/IntStream;" "toArray" "()[I")))
      (let ((changed (b2i (dex-if-ne (dex-array-length kept) (dex-array-length (java-field "uids" "[I"))))))
        (java-set-field "uids" "[I" kept)
        (java-return changed))))
  (:method "set" "(Landroid/os/WorkSource;)V" (other) (:public)
    (java-set-field "uids" "[I"
      (if (dex-if-nez other)
        (dex-check-cast "[I" (dex-invoke-virtual (dex-iget-object other :self "uids" "[I") "[I" "clone"
                               "()Ljava/lang/Object;"))
        (dex-new-array "[I" 0))))
  (:method "diff" "(Landroid/os/WorkSource;)Z" (other) (:public)
    (java-return (b2i (not (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals" "([I[I)Z"
                                         (java-field "uids" "[I") (dex-iget-object other :self "uids" "[I")))))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((w 0))
      (block method
        (java-return (b2i (and
                            (java-instance w :self o)
                            (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals" "([I[I)Z"
                                          (java-field "uids" "[I") (dex-iget-object w :self "uids" "[I")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/util/Arrays;" "hashCode" "([I)I" (java-field "uids" "[I"))))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "WorkSource{"
                   ("Ljava/lang/String;" (dex-invoke-static "Ljava/util/Arrays;" "toString"
                                           "([I)Ljava/lang/String;" (java-field "uids" "[I"))) "}")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeIntArray" "([I)V" (java-field "uids" "[I")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/WorkSource$1;" "()V")))
  (:method "lambda$remove$0" "(Landroid/os/WorkSource;I)Z" (other u) (:private :static :synthetic)
    (java-return (b2i (dex-if-ltz (dex-invoke-static "Ljava/util/Arrays;" "binarySearch" "([II)I"
                                    (dex-iget-object other :self "uids" "[I") u))))))
(java-class "Landroid/os/WorkSource$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/WorkSource.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/WorkSource;" (in) (:public)
    (let ((w (java-new "Landroid/os/WorkSource;" "()V")))
      (let ((u (dex-invoke-virtual in "Landroid/os/Parcel;" "createIntArray" "()[I")))
        (when (dex-if-nez u) (dex-iput-object w "Landroid/os/WorkSource;" "uids" "[I" u))
        (java-return w))))
  (:method "newArray" "(I)[Landroid/os/WorkSource;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/WorkSource;" size))))
(java-class "Landroid/os/ext/SdkExtensions;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/ext/SdkExtensions.java")
  (:field "AD_SERVICES" "I" (:public :static :final) 1000000)
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getExtensionVersion" "(I)I" (extension) (:public :static)
    (when (dex-if-lt extension 30)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "not a valid extension: " ("I" extension)))))
    (java-return 0))
  (:method "getAllExtensionVersions" "()Ljava/util/Map;" () (:public :static)
    (java-return (dex-invoke-static "Ljava/util/Collections;" "emptyMap" "()Ljava/util/Map;"))))
(java-class "Landroid/os/storage/StorageManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/os/storage/StorageManager.java")
  (:field "UUID_DEFAULT" "Ljava/util/UUID;" (:public :static :final))
  (:field "ACTION_MANAGE_STORAGE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.os.storage.action.MANAGE_STORAGE"))
  (:field "PRIMARY" "Landroid/os/storage/StorageVolume;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getPrimaryStorageVolume" "()Landroid/os/storage/StorageVolume;" () (:public)
    (java-return (dex-sget-object :self "PRIMARY" "Landroid/os/storage/StorageVolume;")))
  (:method "getStorageVolumes" "()Ljava/util/List;" () (:public)
    (let ((l (java-new "Ljava/util/ArrayList;" "()V")))
      (dex-invoke-interface l "Ljava/util/List;" "add" "(Ljava/lang/Object;)Z"
        (dex-sget-object :self "PRIMARY" "Landroid/os/storage/StorageVolume;"))
      (java-return l)))
  (:method "getStorageVolume" "(Ljava/io/File;)Landroid/os/storage/StorageVolume;" (file) (:public)
    (java-return (dex-sget-object :self "PRIMARY" "Landroid/os/storage/StorageVolume;")))
  (:method "getStorageVolume" "(Landroid/net/Uri;)Landroid/os/storage/StorageVolume;" (uri) (:public)
    (when (not (dex-if-nez (dex-invoke-virtual (dex-const-string "media") "Ljava/lang/String;" "equals"
                             "(Ljava/lang/Object;)Z"
                             (dex-invoke-virtual uri "Landroid/net/Uri;" "getAuthority" "()Ljava/lang/String;"))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Unknown volume for " ("Ljava/lang/Object;" uri)))))
    (java-return (dex-sget-object :self "PRIMARY" "Landroid/os/storage/StorageVolume;")))
  (:method "getUuidForPath" "(Ljava/io/File;)Ljava/util/UUID;" (path) (:public)
    (java-return (dex-sget-object :self "UUID_DEFAULT" "Ljava/util/UUID;")))
  (:method "getAllocatableBytes" "(Ljava/util/UUID;)J" (storage-uuid) (:public)
    (java-return (dex-invoke-virtual
                   (dex-invoke-static "Landroid/os/Environment;" "getDataDirectory" "()Ljava/io/File;")
                   "Ljava/io/File;" "getUsableSpace" "()J")))
  (:method "allocateBytes" "(Ljava/util/UUID;J)V" (storage-uuid bytes) (:public))
  (:method "getCacheQuotaBytes" "(Ljava/util/UUID;)J" (storage-uuid) (:public)
    (java-return (dex-mul-long (dex-mul-long 64 (dex-int-to-long 1024)) (dex-int-to-long 1024))))
  (:method "isEncrypted" "(Ljava/io/File;)Z" (file) (:public) (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "UUID_DEFAULT" "Ljava/util/UUID;"
      (dex-invoke-static "Ljava/util/UUID;" "fromString" "(Ljava/lang/String;)Ljava/util/UUID;"
        (dex-const-string "41217664-9172-527a-b3d5-edabb50a7d69")))
    (dex-sput-object :self "PRIMARY" "Landroid/os/storage/StorageVolume;"
      (java-new "Landroid/os/storage/StorageVolume;" "()V"))))
(java-class "Landroid/os/storage/StorageVolume;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/os/storage/StorageVolume.java")
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getDirectory" "()Ljava/io/File;" () (:public)
    (java-return (dex-invoke-static "Landroid/os/Environment;" "getExternalStorageDirectory"
                   "()Ljava/io/File;")))
  (:method "getDescription" "(Landroid/content/Context;)Ljava/lang/String;" (context) (:public)
    (java-return (dex-const-string "Internal shared storage")))
  (:method "isPrimary" "()Z" () (:public) (java-return 1))
  (:method "isRemovable" "()Z" () (:public) (java-return 0))
  (:method "isEmulated" "()Z" () (:public) (java-return 1))
  (:method "getUuid" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getMediaStoreVolumeName" "()Ljava/lang/String;" () (:public)
    (java-return (dex-const-string "external_primary")))
  (:method "getState" "()Ljava/lang/String;" () (:public)
    (java-return (dex-sget-object "Landroid/os/Environment;" "MEDIA_MOUNTED" "Ljava/lang/String;")))
  (:method "createOpenDocumentTreeIntent" "()Landroid/content/Intent;" () (:public)
    (java-return (java-new "Landroid/content/Intent;" "(Ljava/lang/String;)V"
                   (dex-const-string "android.intent.action.OPEN_DOCUMENT_TREE"))))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    (java-return (b2i (dex-if-nez (dex-instance-of o :self)))))
  (:method "hashCode" "()I" () (:public) (java-return 1))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/os/storage/StorageVolume$1;" "()V"))))
(java-class "Landroid/os/storage/StorageVolume$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/os/storage/StorageVolume.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/os/storage/StorageVolume;" (in) (:public)
    (java-return (java-new "Landroid/os/storage/StorageVolume;" "()V")))
  (:method "newArray" "(I)[Landroid/os/storage/StorageVolume;" (size) (:public)
    (java-return (dex-new-array "[Landroid/os/storage/StorageVolume;" size))))
(java-class "Landroid/os/AsyncTask$1;" (:foreign 1) (:todo "get" "()Ljava/lang/Object;" () ()))
