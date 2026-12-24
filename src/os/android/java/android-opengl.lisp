;;;; android-opengl.lisp - Java classes of android-opengl, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; Made short by tools/dexpar/short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-imports
  ("android/content/" "Context")
  ("android/opengl/" "EGL14" "EGLDisplay" "EGLObjectHandle" "EGLSurface" "GLES20" "GLSurfaceView"
    "GLSurfaceView$ComponentSizeChooser" "GLSurfaceView$EGLConfigChooser" "GLSurfaceView$EGLContextFactory"
    "GLSurfaceView$EGLWindowSurfaceFactory" "GLSurfaceView$GLThread" "GLSurfaceView$GLWrapper"
    "GLSurfaceView$Renderer")
  ("android/util/" "AttributeSet")
  ("android/view/" "Surface" "SurfaceHolder" "SurfaceHolder$Callback" "SurfaceView")
  ("java/lang/" "IllegalArgumentException" "Long" "Math" "Object" "Runnable" "RuntimeException" "String"
    "Thread")
  ("java/nio/" "Buffer" "FloatBuffer" "IntBuffer")
  ("java/nio/charset/" "Charset")
  ("java/util/" "ArrayList" "Arrays" "HashMap")
  ("java/util/function/" "Function" "LongFunction")
  ("javax/microedition/khronos/egl/" "EGL" "EGL10" "EGLConfig" "EGLContext")
  ("javax/microedition/khronos/opengles/" "GL" "GL10")
  ("snx/android/opengl/" "Egl10" "Gles"))
(java-class "~EGL14;"
  (:super "~Object;" :access (:public) :source t)
  (:consts ("EGL_SUCCESS" 12288) ("EGL_NOT_INITIALIZED" 12289) ("EGL_BAD_ACCESS" 12290)
    ("EGL_BAD_ALLOC" 12291) ("EGL_BAD_ATTRIBUTE" 12292) ("EGL_BAD_CONFIG" 12293) ("EGL_BAD_CONTEXT" 12294)
    ("EGL_BAD_CURRENT_SURFACE" 12295) ("EGL_BAD_DISPLAY" 12296) ("EGL_BAD_MATCH" 12297)
    ("EGL_BAD_NATIVE_PIXMAP" 12298) ("EGL_BAD_NATIVE_WINDOW" 12299) ("EGL_BAD_PARAMETER" 12300)
    ("EGL_BAD_SURFACE" 12301) ("EGL_BUFFER_SIZE" 12320) ("EGL_ALPHA_SIZE" 12321) ("EGL_BLUE_SIZE" 12322)
    ("EGL_GREEN_SIZE" 12323) ("EGL_RED_SIZE" 12324) ("EGL_DEPTH_SIZE" 12325) ("EGL_STENCIL_SIZE" 12326)
    ("EGL_CONFIG_CAVEAT" 12327) ("EGL_CONFIG_ID" 12328) ("EGL_LEVEL" 12329) ("EGL_MAX_PBUFFER_HEIGHT" 12330)
    ("EGL_MAX_PBUFFER_PIXELS" 12331) ("EGL_MAX_PBUFFER_WIDTH" 12332) ("EGL_NATIVE_RENDERABLE" 12333)
    ("EGL_NATIVE_VISUAL_ID" 12334) ("EGL_NATIVE_VISUAL_TYPE" 12335) ("EGL_SAMPLES" 12337)
    ("EGL_SAMPLE_BUFFERS" 12338) ("EGL_SURFACE_TYPE" 12339) ("EGL_TRANSPARENT_TYPE" 12340)
    ("EGL_TRANSPARENT_BLUE_VALUE" 12341) ("EGL_TRANSPARENT_GREEN_VALUE" 12342)
    ("EGL_TRANSPARENT_RED_VALUE" 12343) ("EGL_NONE" 12344) ("EGL_LUMINANCE_SIZE" 12349)
    ("EGL_ALPHA_MASK_SIZE" 12350) ("EGL_COLOR_BUFFER_TYPE" 12351) ("EGL_RENDERABLE_TYPE" 12352)
    ("EGL_SLOW_CONFIG" 12368) ("EGL_NON_CONFORMANT_CONFIG" 12369) ("EGL_TRANSPARENT_RGB" 12370)
    ("EGL_RGB_BUFFER" 12430) ("EGL_LUMINANCE_BUFFER" 12431) ("EGL_VENDOR" 12371) ("EGL_VERSION" 12372)
    ("EGL_EXTENSIONS" 12373) ("EGL_HEIGHT" 12374) ("EGL_WIDTH" 12375) ("EGL_LARGEST_PBUFFER" 12376)
    ("EGL_RENDER_BUFFER" 12422) ("EGL_COLORSPACE" 12423) ("EGL_ALPHA_FORMAT" 12424)
    ("EGL_HORIZONTAL_RESOLUTION" 12432) ("EGL_VERTICAL_RESOLUTION" 12433) ("EGL_PIXEL_ASPECT_RATIO" 12434)
    ("EGL_SINGLE_BUFFER" 12421) ("EGL_CORE_NATIVE_ENGINE" 12379) ("EGL_DRAW" 12377) ("EGL_READ" 12378)
    ("EGL_DONT_CARE" -1) ("EGL_PBUFFER_BIT" 1) ("EGL_PIXMAP_BIT" 2) ("EGL_WINDOW_BIT" 4) ("EGL_FALSE" 0)
    ("EGL_TRUE" 1) ("EGL_DEFAULT_DISPLAY" 0) ("EGL_CONTEXT_LOST" 12302) ("EGL_BIND_TO_TEXTURE_RGB" 12345)
    ("EGL_BIND_TO_TEXTURE_RGBA" 12346) ("EGL_MIN_SWAP_INTERVAL" 12347) ("EGL_MAX_SWAP_INTERVAL" 12348)
    ("EGL_MATCH_NATIVE_PIXMAP" 12353) ("EGL_CONFORMANT" 12354) ("EGL_CLIENT_APIS" 12429)
    ("EGL_TEXTURE_FORMAT" 12416) ("EGL_TEXTURE_TARGET" 12417) ("EGL_MIPMAP_TEXTURE" 12418)
    ("EGL_MIPMAP_LEVEL" 12419) ("EGL_BACK_BUFFER" 12420) ("EGL_VG_COLORSPACE" 12423)
    ("EGL_VG_ALPHA_FORMAT" 12424) ("EGL_SWAP_BEHAVIOR" 12435) ("EGL_MULTISAMPLE_RESOLVE" 12441)
    ("EGL_CONTEXT_CLIENT_TYPE" 12439) ("EGL_CONTEXT_CLIENT_VERSION" 12440) ("EGL_NO_TEXTURE" 12380)
    ("EGL_TEXTURE_RGB" 12381) ("EGL_TEXTURE_RGBA" 12382) ("EGL_TEXTURE_2D" 12383)
    ("EGL_VG_COLORSPACE_sRGB" 12425) ("EGL_VG_COLORSPACE_LINEAR" 12426) ("EGL_VG_ALPHA_FORMAT_NONPRE" 12427)
    ("EGL_VG_ALPHA_FORMAT_PRE" 12428) ("EGL_DISPLAY_SCALING" 10000) ("EGL_BUFFER_PRESERVED" 12436)
    ("EGL_BUFFER_DESTROYED" 12437) ("EGL_OPENVG_IMAGE" 12438) ("EGL_MULTISAMPLE_RESOLVE_DEFAULT" 12442)
    ("EGL_MULTISAMPLE_RESOLVE_BOX" 12443) ("EGL_OPENGL_ES_API" 12448) ("EGL_OPENVG_API" 12449)
    ("EGL_OPENGL_API" 12450) ("EGL_VG_COLORSPACE_LINEAR_BIT" 32) ("EGL_VG_ALPHA_FORMAT_PRE_BIT" 64)
    ("EGL_MULTISAMPLE_RESOLVE_BOX_BIT" 512) ("EGL_SWAP_BEHAVIOR_PRESERVED_BIT" 1024) ("EGL_OPENGL_ES_BIT" 1)
    ("EGL_OPENVG_BIT" 2) ("EGL_OPENGL_ES2_BIT" 4) ("EGL_OPENGL_BIT" 8) ("EGL_UNKNOWN" -1))
  (:field "EGL_NO_DISPLAY" "~EGLDisplay;" (:public :static :final))
  (:field "EGL_NO_CONTEXT" "Landroid/opengl/EGLContext;" (:public :static :final))
  (:field "EGL_NO_SURFACE" "~EGLSurface;" (:public :static :final))
  (:field "objects" "~HashMap;" (:private :static :final))
  (:super-init "()V" ())
  (:method "object" "(J~LongFunction;~EGLObjectHandle;)~EGLObjectHandle;" (h make none)
      (:private :static :synchronized)
    (when (dex-if-eqz (dex-cmp-long h (dex-int-to-long 0))) (java-return none))
    (java-return (dex-check-cast "~EGLObjectHandle;"
                   (dex-invoke-virtual (java-sget "objects") "~HashMap;" "computeIfAbsent"
                     "(~Object;~Function;)~Object;" (dex-invoke-static "~Long;" "valueOf" "(J)~Long;" h)
                     (dex-invoke-custom "~Function;" "apply" "(~Object;)~Object;"
                       (:invoke-interface "~LongFunction;" "apply" "(J)~Object;") make)))))
  (:method "forget" "(J)V" (h) (:private :static :synchronized)
    (dex-check-cast "~EGLObjectHandle;"
      (dex-invoke-virtual (java-sget "objects") "~HashMap;" "remove" "(~Object;)~Object;"
        (dex-invoke-static "~Long;" "valueOf" "(J)~Long;" h))))
  (:method "h" "(~EGLObjectHandle;)J" (o) (:private :static)
    (java-return (if (dex-if-nez o)
                   (dex-invoke-virtual o "~EGLObjectHandle;" "getNativeHandle" "()J")
                   (dex-int-to-long 0))))
  (:method "window" "([II)[I" (array offset) (:private :static)
    (when (dex-if-eqz array) (java-return 0))
    (when (or (dex-if-ltz offset) (dex-if-gt offset (dex-array-length array)))
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                   (dex-const-string "offset < 0 || offset > length"))))
    (java-return (if (dex-if-eqz offset)
                   array
                   (dex-invoke-static "~Arrays;" "copyOfRange" "([III)[I" array offset
                     (dex-array-length array)))))
  (:method "eglGetError" "()I" () (:public :static)
    (java-return (dex-invoke-static "~Egl10;" "nativeError" "()I")))
  (:method "eglGetDisplay" "(I)~EGLDisplay;" (display_id) (:public :static)
    (java-return (dex-check-cast "~EGLDisplay;"
                   (java-static "object" (dex-invoke-static "~Egl10;" "nativeDisplay" "()J")
                     (dex-invoke-custom "~LongFunction;" "apply" "(J)~Object;"
                       (:new-instance "~EGLDisplay;" "<init>" "(J)V")) (java-sget "EGL_NO_DISPLAY")))))
  (:method "eglGetDisplay" "(J)~EGLDisplay;" (display_id) (:public :static)
    (java-return (dex-invoke-static :self "eglGetDisplay" "(I)~EGLDisplay;" (dex-long-to-int display_id))))
  (:method "eglInitialize" "(~EGLDisplay;[II[II)Z" (dpy major major-offset minor minor-offset)
      (:public :static)
    (let ((version (dex-new-array "[I" 2)))
      (when (not (dex-if-nez (dex-invoke-static "~Egl10;" "nativeInitialize" "(J[I)Z" (java-static "h" dpy)
                               version)))
        (java-return 0))
      (when (dex-if-nez major)
        (let* ((%array-1 major) (%index-2 major-offset)) (dex-aput %array-1 %index-2 (dex-aget version 0))))
      (when (dex-if-nez minor)
        (let* ((%array-3 minor) (%index-4 minor-offset)) (dex-aput %array-3 %index-4 (dex-aget version 1))))
      (java-return 1)))
  (:method "eglTerminate" "(~EGLDisplay;)Z" (dpy) (:public :static)
    (java-return (dex-invoke-static "~Egl10;" "nativeTerminate" "(J)Z" (java-static "h" dpy))))
  (:method "eglQueryString" "(~EGLDisplay;I)~String;" (dpy name) (:public :static)
    (java-return (dex-invoke-static "~Egl10;" "nativeQueryString" "(JI)~String;" (java-static "h" dpy) name)))
  (:method "eglGetConfigs" "(~EGLDisplay;[Landroid/opengl/EGLConfig;II[II)Z"
      (dpy configs configs-offset config_size num_config num_config-offset) (:public :static)
    (java-return (java-static "eglChooseConfig" dpy (java-array "[I" (java-sget "EGL_NONE")) 0 configs
                   configs-offset config_size num_config num_config-offset)))
  (:method "eglChooseConfig" "(~EGLDisplay;[II[Landroid/opengl/EGLConfig;II[II)Z"
      (dpy attrib_list attrib_list-offset configs configs-offset config_size num_config num_config-offset)
      (:public :static)
    (when (or
            (dex-if-eqz num_config)
            (and
              (dex-if-nez configs)
              (dex-if-lt (dex-sub-int (dex-array-length configs) configs-offset) config_size)))
      (dex-throw (java-new "~IllegalArgumentException;" "()V")))
    (let ((found (dex-new-array "[J" (if (dex-if-nez configs) config_size 0))))
      (let ((n (dex-invoke-static "~Egl10;" "nativeChooseConfig" "(J[I[J)I" (java-static "h" dpy)
                 (java-static "window" attrib_list attrib_list-offset) (if (dex-if-nez configs) found 0))))
        (when (dex-if-ltz n) (java-return 0))
        (let* ((%array-1 num_config) (%index-2 num_config-offset))
          (dex-aput %array-1 %index-2
            (if (dex-if-nez configs) (dex-invoke-static "~Math;" "min" "(II)I" n config_size) n)))
        (let* ((i 0))
          (java-loop ((and
                        (dex-if-nez configs)
                        (dex-if-lt i (dex-invoke-static "~Math;" "min" "(II)I" n config_size)))
                      (setq i (dex-add-int i 1)))
            (let* ((%array-5 configs) (%index-6 (dex-add-int configs-offset i)))
              (dex-aput-object %array-5 %index-6
                (dex-check-cast "Landroid/opengl/EGLConfig;"
                  (java-static "object" (dex-aget-wide found i)
                    (dex-invoke-custom "~LongFunction;" "apply" "(J)~Object;"
                      (:new-instance "Landroid/opengl/EGLConfig;" "<init>" "(J)V")) 0))))))
        (java-return 1))))
  (:method "eglGetConfigAttrib" "(~EGLDisplay;Landroid/opengl/EGLConfig;I[II)Z"
      (dpy config attribute value offset) (:public :static)
    (let ((v (dex-new-array "[I" 1)))
      (when (not (dex-if-nez (dex-invoke-static "~Egl10;" "nativeConfigAttrib" "(JJI[I)Z"
                               (java-static "h" dpy) (java-static "h" config) attribute v)))
        (java-return 0))
      (let* ((%array-1 value) (%index-2 offset)) (dex-aput %array-1 %index-2 (dex-aget v 0)))
      (java-return 1)))
  (:method "eglCreateWindowSurface" "(~EGLDisplay;Landroid/opengl/EGLConfig;~Object;[II)~EGLSurface;"
      (dpy config win attrib_list offset) (:public :static)
    :form
    (let ((holder 0) (surface 0) (view 0))
      (block method
        (let ((s 0))
          (if (java-instance holder "~SurfaceHolder;" win)
            (setq s (dex-invoke-interface holder "~SurfaceHolder;" "getSurface" "()~Surface;"))
            (if (java-instance surface "~Surface;" win)
              (setq s surface)
              (when (java-instance view "~SurfaceView;" win)
                (setq s (dex-invoke-interface
                          (dex-invoke-virtual view "~SurfaceView;" "getHolder" "()~SurfaceHolder;")
                          "~SurfaceHolder;" "getSurface" "()~Surface;")))))
          (when (or (dex-if-eqz s) (not (dex-if-nez (dex-invoke-virtual s "~Surface;" "isWindow" "()Z"))))
            (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                         (dex-const-string
                           "Make sure the SurfaceView or associated SurfaceHolder has a valid Surface"))))
          (java-return (dex-check-cast "~EGLSurface;"
                         (java-static "object"
                           (dex-invoke-static "~Egl10;" "nativeCreateWindowSurface" "(JJII[I)J"
                             (java-static "h" dpy) (java-static "h" config)
                             (dex-invoke-virtual s "~Surface;" "width" "()I")
                             (dex-invoke-virtual s "~Surface;" "height" "()I")
                             (java-static "window" attrib_list offset))
                           (dex-invoke-custom "~LongFunction;" "apply" "(J)~Object;"
                             (:new-instance "~EGLSurface;" "<init>" "(J)V")) (java-sget "EGL_NO_SURFACE"))))))))
  (:method "eglCreatePbufferSurface" "(~EGLDisplay;Landroid/opengl/EGLConfig;[II)~EGLSurface;"
      (dpy config attrib_list offset) (:public :static)
    (java-return (dex-check-cast "~EGLSurface;"
                   (java-static "object"
                     (dex-invoke-static "~Egl10;" "nativeCreatePbufferSurface" "(JJ[I)J" (java-static "h" dpy)
                       (java-static "h" config) (java-static "window" attrib_list offset))
                     (dex-invoke-custom "~LongFunction;" "apply" "(J)~Object;"
                       (:new-instance "~EGLSurface;" "<init>" "(J)V")) (java-sget "EGL_NO_SURFACE")))))
  (:method "eglCreatePixmapSurface" "(~EGLDisplay;Landroid/opengl/EGLConfig;I[II)~EGLSurface;"
      (dpy config pixmap attrib_list offset) (:public :static)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(~String;)V"
                 (dex-const-string "eglCreatePixmapSurface"))))
  (:method "eglDestroySurface" "(~EGLDisplay;~EGLSurface;)Z" (dpy surface) (:public :static)
    (let ((ok (dex-invoke-static "~Egl10;" "nativeDestroySurface" "(JJ)Z" (java-static "h" dpy)
                (java-static "h" surface))))
      (when (dex-if-nez ok) (java-static "forget" (java-static "h" surface)))
      (java-return ok)))
  (:method "eglQuerySurface" "(~EGLDisplay;~EGLSurface;I[II)Z" (dpy surface attribute value offset)
      (:public :static)
    (let ((v (dex-new-array "[I" 1)))
      (when (not (dex-if-nez (dex-invoke-static "~Egl10;" "nativeQuerySurface" "(JJI[I)Z"
                               (java-static "h" dpy) (java-static "h" surface) attribute v)))
        (java-return 0))
      (let* ((%array-1 value) (%index-2 offset)) (dex-aput %array-1 %index-2 (dex-aget v 0)))
      (java-return 1)))
  (:method "eglCreateContext"
      "(~EGLDisplay;Landroid/opengl/EGLConfig;Landroid/opengl/EGLContext;[II)Landroid/opengl/EGLContext;"
      (dpy config share_context attrib_list offset) (:public :static)
    (java-return (dex-check-cast "Landroid/opengl/EGLContext;"
                   (java-static "object"
                     (dex-invoke-static "~Egl10;" "nativeCreateContext" "(JJJ[I)J" (java-static "h" dpy)
                       (java-static "h" config) (java-static "h" share_context)
                       (java-static "window" attrib_list offset))
                     (dex-invoke-custom "~LongFunction;" "apply" "(J)~Object;"
                       (:new-instance "Landroid/opengl/EGLContext;" "<init>" "(J)V"))
                     (java-sget "EGL_NO_CONTEXT")))))
  (:method "eglDestroyContext" "(~EGLDisplay;Landroid/opengl/EGLContext;)Z" (dpy ctx) (:public :static)
    (let ((ok (dex-invoke-static "~Egl10;" "nativeDestroyContext" "(JJ)Z" (java-static "h" dpy)
                (java-static "h" ctx))))
      (when (dex-if-nez ok) (java-static "forget" (java-static "h" ctx)))
      (java-return ok)))
  (:method "eglQueryContext" "(~EGLDisplay;Landroid/opengl/EGLContext;I[II)Z" (dpy ctx attribute value offset)
      (:public :static)
    (let ((v (dex-new-array "[I" 1)))
      (when (not (dex-if-nez (dex-invoke-static "~Egl10;" "nativeQueryContext" "(JJI[I)Z"
                               (java-static "h" dpy) (java-static "h" ctx) attribute v)))
        (java-return 0))
      (let* ((%array-1 value) (%index-2 offset)) (dex-aput %array-1 %index-2 (dex-aget v 0)))
      (java-return 1)))
  (:method "eglMakeCurrent" "(~EGLDisplay;~EGLSurface;~EGLSurface;Landroid/opengl/EGLContext;)Z"
      (dpy draw read ctx) (:public :static)
    (java-return (dex-invoke-static "~Egl10;" "nativeMakeCurrent" "(JJJJ)Z" (java-static "h" dpy)
                   (java-static "h" draw) (java-static "h" read) (java-static "h" ctx))))
  (:method "eglGetCurrentContext" "()Landroid/opengl/EGLContext;" () (:public :static)
    (java-return (dex-check-cast "Landroid/opengl/EGLContext;"
                   (java-static "object" (dex-invoke-static "~Egl10;" "nativeCurrent" "(I)J" 0)
                     (dex-invoke-custom "~LongFunction;" "apply" "(J)~Object;"
                       (:new-instance "Landroid/opengl/EGLContext;" "<init>" "(J)V"))
                     (java-sget "EGL_NO_CONTEXT")))))
  (:method "eglGetCurrentDisplay" "()~EGLDisplay;" () (:public :static)
    (java-return (dex-check-cast "~EGLDisplay;"
                   (java-static "object" (dex-invoke-static "~Egl10;" "nativeCurrent" "(I)J" 1)
                     (dex-invoke-custom "~LongFunction;" "apply" "(J)~Object;"
                       (:new-instance "~EGLDisplay;" "<init>" "(J)V")) (java-sget "EGL_NO_DISPLAY")))))
  (:method "eglGetCurrentSurface" "(I)~EGLSurface;" (readdraw) (:public :static)
    (java-return (dex-check-cast "~EGLSurface;"
                   (java-static "object"
                     (dex-invoke-static "~Egl10;" "nativeCurrent" "(I)J"
                       (if (dex-if-eq readdraw (java-sget "EGL_READ")) 3 2))
                     (dex-invoke-custom "~LongFunction;" "apply" "(J)~Object;"
                       (:new-instance "~EGLSurface;" "<init>" "(J)V")) (java-sget "EGL_NO_SURFACE")))))
  (:method "eglSwapBuffers" "(~EGLDisplay;~EGLSurface;)Z" (dpy surface) (:public :static)
    (java-return (dex-invoke-static "~Egl10;" "nativeSwapBuffers" "(JJ)Z" (java-static "h" dpy)
                   (java-static "h" surface))))
  (:method "eglBindAPI" "(I)Z" (api) (:public :static)
    (java-return (b2i (dex-if-eq api (java-sget "EGL_OPENGL_ES_API")))))
  (:method "eglQueryAPI" "()I" () (:public :static) (java-return (java-sget "EGL_OPENGL_ES_API")))
  (:method "eglReleaseThread" "()Z" () (:public :static)
    (dex-invoke-static "~Egl10;" "nativeMakeCurrent" "(JJJJ)Z"
      (dex-invoke-static "~Egl10;" "nativeCurrent" "(I)J" 1) (dex-int-to-long 0) (dex-int-to-long 0)
      (dex-int-to-long 0))
    (java-return 1))
  (:method "eglSwapInterval" "(~EGLDisplay;I)Z" (dpy interval) (:public :static) (java-return 1))
  (:method "eglWaitClient" "()Z" () (:public :static) (java-return 1))
  (:method "eglWaitGL" "()Z" () (:public :static) (java-return 1))
  (:method "eglWaitNative" "(I)Z" (engine) (:public :static) (java-return 1))
  (:method "eglSurfaceAttrib" "(~EGLDisplay;~EGLSurface;II)Z" (dpy surface attribute value) (:public :static)
    (java-return 1))
  (:method "eglBindTexImage" "(~EGLDisplay;~EGLSurface;I)Z" (dpy surface buffer) (:public :static)
    (java-return 0))
  (:method "eglReleaseTexImage" "(~EGLDisplay;~EGLSurface;I)Z" (dpy surface buffer) (:public :static)
    (java-return 0))
  (:method "eglCopyBuffers" "(~EGLDisplay;~EGLSurface;I)Z" (dpy surface target) (:public :static)
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "EGL_NO_DISPLAY" (java-new "~EGLDisplay;" "(J)V" (dex-int-to-long 0)))
    (java-sput "EGL_NO_CONTEXT" (java-new "Landroid/opengl/EGLContext;" "(J)V" (dex-int-to-long 0)))
    (java-sput "EGL_NO_SURFACE" (java-new "~EGLSurface;" "(J)V" (dex-int-to-long 0)))
    (java-sput "objects" (java-new "~HashMap;" "()V"))))
(java-class "Landroid/opengl/EGLConfig;"
  (:super "~EGLObjectHandle;" :access (:public) :source t)
  (:super-init "(J)V" (handle) (:constructor))
  (:method "equals" "(~Object;)Z" (o) (:public)
    :form
    (let ((e 0))
      (block method
        (java-return (b2i (and
                            (java-instance e :self o)
                            (dex-if-eqz (dex-cmp-long (dex-invoke-virtual e :self "getNativeHandle" "()J")
                                          (dex-invoke-virtual this :self "getNativeHandle" "()J"))))))))))
(java-class "Landroid/opengl/EGLContext;"
  (:super "~EGLObjectHandle;" :access (:public) :source t)
  (:super-init "(J)V" (handle) (:constructor))
  (:method "equals" "(~Object;)Z" (o) (:public)
    :form
    (let ((e 0))
      (block method
        (java-return (b2i (and
                            (java-instance e :self o)
                            (dex-if-eqz (dex-cmp-long (dex-invoke-virtual e :self "getNativeHandle" "()J")
                                          (dex-invoke-virtual this :self "getNativeHandle" "()J"))))))))))
(java-class "~EGLDisplay;"
  (:super "~EGLObjectHandle;" :access (:public) :source t)
  (:super-init "(J)V" (handle) (:constructor))
  (:method "equals" "(~Object;)Z" (o) (:public)
    :form
    (let ((e 0))
      (block method
        (java-return (b2i (and
                            (java-instance e :self o)
                            (dex-if-eqz (dex-cmp-long (dex-invoke-virtual e :self "getNativeHandle" "()J")
                                          (dex-invoke-virtual this :self "getNativeHandle" "()J"))))))))))
(java-class "~EGLObjectHandle;"
  (:super "~Object;" :access (:public :abstract) :source t)
  (:field "handle" "J" (:private :final))
  (:method "<init>" "(J)V" (handle) (:protected :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "handle" handle))
  (:method "<init>" "(I)V" (handle) (:protected :constructor)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "handle" (dex-int-to-long handle)))
  (:method "getHandle" "()I" () (:public) (java-return (dex-long-to-int (java-field "handle"))))
  (:get "getNativeHandle" "handle")
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "~Long;" "hashCode" "(J)I" (java-field "handle")))))
(java-class "~EGLSurface;"
  (:super "~EGLObjectHandle;" :access (:public) :source t)
  (:super-init "(J)V" (handle) (:constructor))
  (:method "equals" "(~Object;)Z" (o) (:public)
    :form
    (let ((e 0))
      (block method
        (java-return (b2i (and
                            (java-instance e :self o)
                            (dex-if-eqz (dex-cmp-long (dex-invoke-virtual e :self "getNativeHandle" "()J")
                                          (dex-invoke-virtual this :self "getNativeHandle" "()J"))))))))))
(java-class "~GLES20;"
  (:super "~Object;" :access (:public) :source t)
  (:field "NO_INTS" "[J" (:private :static :final))
  (:field "NO_FLOATS" "[F" (:private :static :final))
  (:consts ("GL_GLES_PROTOTYPES" 1) ("GL_DEPTH_BUFFER_BIT" 256) ("GL_STENCIL_BUFFER_BIT" 1024)
    ("GL_COLOR_BUFFER_BIT" 16384) ("GL_FALSE" 0) ("GL_TRUE" 1) ("GL_POINTS" 0) ("GL_LINES" 1)
    ("GL_LINE_LOOP" 2) ("GL_LINE_STRIP" 3) ("GL_TRIANGLES" 4) ("GL_TRIANGLE_STRIP" 5) ("GL_TRIANGLE_FAN" 6)
    ("GL_ZERO" 0) ("GL_ONE" 1) ("GL_SRC_COLOR" 768) ("GL_ONE_MINUS_SRC_COLOR" 769) ("GL_SRC_ALPHA" 770)
    ("GL_ONE_MINUS_SRC_ALPHA" 771) ("GL_DST_ALPHA" 772) ("GL_ONE_MINUS_DST_ALPHA" 773) ("GL_DST_COLOR" 774)
    ("GL_ONE_MINUS_DST_COLOR" 775) ("GL_SRC_ALPHA_SATURATE" 776) ("GL_FUNC_ADD" 32774)
    ("GL_BLEND_EQUATION" 32777) ("GL_BLEND_EQUATION_RGB" 32777) ("GL_BLEND_EQUATION_ALPHA" 34877)
    ("GL_FUNC_SUBTRACT" 32778) ("GL_FUNC_REVERSE_SUBTRACT" 32779) ("GL_BLEND_DST_RGB" 32968)
    ("GL_BLEND_SRC_RGB" 32969) ("GL_BLEND_DST_ALPHA" 32970) ("GL_BLEND_SRC_ALPHA" 32971)
    ("GL_CONSTANT_COLOR" 32769) ("GL_ONE_MINUS_CONSTANT_COLOR" 32770) ("GL_CONSTANT_ALPHA" 32771)
    ("GL_ONE_MINUS_CONSTANT_ALPHA" 32772) ("GL_BLEND_COLOR" 32773) ("GL_ARRAY_BUFFER" 34962)
    ("GL_ELEMENT_ARRAY_BUFFER" 34963) ("GL_ARRAY_BUFFER_BINDING" 34964)
    ("GL_ELEMENT_ARRAY_BUFFER_BINDING" 34965) ("GL_STREAM_DRAW" 35040) ("GL_STATIC_DRAW" 35044)
    ("GL_DYNAMIC_DRAW" 35048) ("GL_BUFFER_SIZE" 34660) ("GL_BUFFER_USAGE" 34661)
    ("GL_CURRENT_VERTEX_ATTRIB" 34342) ("GL_FRONT" 1028) ("GL_BACK" 1029) ("GL_FRONT_AND_BACK" 1032)
    ("GL_TEXTURE_2D" 3553) ("GL_CULL_FACE" 2884) ("GL_BLEND" 3042) ("GL_DITHER" 3024) ("GL_STENCIL_TEST" 2960)
    ("GL_DEPTH_TEST" 2929) ("GL_SCISSOR_TEST" 3089) ("GL_POLYGON_OFFSET_FILL" 32823)
    ("GL_SAMPLE_ALPHA_TO_COVERAGE" 32926) ("GL_SAMPLE_COVERAGE" 32928) ("GL_NO_ERROR" 0)
    ("GL_INVALID_ENUM" 1280) ("GL_INVALID_VALUE" 1281) ("GL_INVALID_OPERATION" 1282) ("GL_OUT_OF_MEMORY" 1285)
    ("GL_CW" 2304) ("GL_CCW" 2305) ("GL_LINE_WIDTH" 2849) ("GL_ALIASED_POINT_SIZE_RANGE" 33901)
    ("GL_ALIASED_LINE_WIDTH_RANGE" 33902) ("GL_CULL_FACE_MODE" 2885) ("GL_FRONT_FACE" 2886)
    ("GL_DEPTH_RANGE" 2928) ("GL_DEPTH_WRITEMASK" 2930) ("GL_DEPTH_CLEAR_VALUE" 2931) ("GL_DEPTH_FUNC" 2932)
    ("GL_STENCIL_CLEAR_VALUE" 2961) ("GL_STENCIL_FUNC" 2962) ("GL_STENCIL_FAIL" 2964)
    ("GL_STENCIL_PASS_DEPTH_FAIL" 2965) ("GL_STENCIL_PASS_DEPTH_PASS" 2966) ("GL_STENCIL_REF" 2967)
    ("GL_STENCIL_VALUE_MASK" 2963) ("GL_STENCIL_WRITEMASK" 2968) ("GL_STENCIL_BACK_FUNC" 34816)
    ("GL_STENCIL_BACK_FAIL" 34817) ("GL_STENCIL_BACK_PASS_DEPTH_FAIL" 34818)
    ("GL_STENCIL_BACK_PASS_DEPTH_PASS" 34819) ("GL_STENCIL_BACK_REF" 36003)
    ("GL_STENCIL_BACK_VALUE_MASK" 36004) ("GL_STENCIL_BACK_WRITEMASK" 36005) ("GL_VIEWPORT" 2978)
    ("GL_SCISSOR_BOX" 3088) ("GL_COLOR_CLEAR_VALUE" 3106) ("GL_COLOR_WRITEMASK" 3107)
    ("GL_UNPACK_ALIGNMENT" 3317) ("GL_PACK_ALIGNMENT" 3333) ("GL_MAX_TEXTURE_SIZE" 3379)
    ("GL_MAX_VIEWPORT_DIMS" 3386) ("GL_SUBPIXEL_BITS" 3408) ("GL_RED_BITS" 3410) ("GL_GREEN_BITS" 3411)
    ("GL_BLUE_BITS" 3412) ("GL_ALPHA_BITS" 3413) ("GL_DEPTH_BITS" 3414) ("GL_STENCIL_BITS" 3415)
    ("GL_POLYGON_OFFSET_UNITS" 10752) ("GL_POLYGON_OFFSET_FACTOR" 32824) ("GL_TEXTURE_BINDING_2D" 32873)
    ("GL_SAMPLE_BUFFERS" 32936) ("GL_SAMPLES" 32937) ("GL_SAMPLE_COVERAGE_VALUE" 32938)
    ("GL_SAMPLE_COVERAGE_INVERT" 32939) ("GL_NUM_COMPRESSED_TEXTURE_FORMATS" 34466)
    ("GL_COMPRESSED_TEXTURE_FORMATS" 34467) ("GL_DONT_CARE" 4352) ("GL_FASTEST" 4353) ("GL_NICEST" 4354)
    ("GL_GENERATE_MIPMAP_HINT" 33170) ("GL_BYTE" 5120) ("GL_UNSIGNED_BYTE" 5121) ("GL_SHORT" 5122)
    ("GL_UNSIGNED_SHORT" 5123) ("GL_INT" 5124) ("GL_UNSIGNED_INT" 5125) ("GL_FLOAT" 5126) ("GL_FIXED" 5132)
    ("GL_DEPTH_COMPONENT" 6402) ("GL_ALPHA" 6406) ("GL_RGB" 6407) ("GL_RGBA" 6408) ("GL_LUMINANCE" 6409)
    ("GL_LUMINANCE_ALPHA" 6410) ("GL_UNSIGNED_SHORT_4_4_4_4" 32819) ("GL_UNSIGNED_SHORT_5_5_5_1" 32820)
    ("GL_UNSIGNED_SHORT_5_6_5" 33635) ("GL_FRAGMENT_SHADER" 35632) ("GL_VERTEX_SHADER" 35633)
    ("GL_MAX_VERTEX_ATTRIBS" 34921) ("GL_MAX_VERTEX_UNIFORM_VECTORS" 36347) ("GL_MAX_VARYING_VECTORS" 36348)
    ("GL_MAX_COMBINED_TEXTURE_IMAGE_UNITS" 35661) ("GL_MAX_VERTEX_TEXTURE_IMAGE_UNITS" 35660)
    ("GL_MAX_TEXTURE_IMAGE_UNITS" 34930) ("GL_MAX_FRAGMENT_UNIFORM_VECTORS" 36349) ("GL_SHADER_TYPE" 35663)
    ("GL_DELETE_STATUS" 35712) ("GL_LINK_STATUS" 35714) ("GL_VALIDATE_STATUS" 35715)
    ("GL_ATTACHED_SHADERS" 35717) ("GL_ACTIVE_UNIFORMS" 35718) ("GL_ACTIVE_UNIFORM_MAX_LENGTH" 35719)
    ("GL_ACTIVE_ATTRIBUTES" 35721) ("GL_ACTIVE_ATTRIBUTE_MAX_LENGTH" 35722)
    ("GL_SHADING_LANGUAGE_VERSION" 35724) ("GL_CURRENT_PROGRAM" 35725) ("GL_NEVER" 512) ("GL_LESS" 513)
    ("GL_EQUAL" 514) ("GL_LEQUAL" 515) ("GL_GREATER" 516) ("GL_NOTEQUAL" 517) ("GL_GEQUAL" 518)
    ("GL_ALWAYS" 519) ("GL_KEEP" 7680) ("GL_REPLACE" 7681) ("GL_INCR" 7682) ("GL_DECR" 7683)
    ("GL_INVERT" 5386) ("GL_INCR_WRAP" 34055) ("GL_DECR_WRAP" 34056) ("GL_VENDOR" 7936) ("GL_RENDERER" 7937)
    ("GL_VERSION" 7938) ("GL_EXTENSIONS" 7939) ("GL_NEAREST" 9728) ("GL_LINEAR" 9729)
    ("GL_NEAREST_MIPMAP_NEAREST" 9984) ("GL_LINEAR_MIPMAP_NEAREST" 9985) ("GL_NEAREST_MIPMAP_LINEAR" 9986)
    ("GL_LINEAR_MIPMAP_LINEAR" 9987) ("GL_TEXTURE_MAG_FILTER" 10240) ("GL_TEXTURE_MIN_FILTER" 10241)
    ("GL_TEXTURE_WRAP_S" 10242) ("GL_TEXTURE_WRAP_T" 10243) ("GL_TEXTURE" 5890) ("GL_TEXTURE_CUBE_MAP" 34067)
    ("GL_TEXTURE_BINDING_CUBE_MAP" 34068) ("GL_TEXTURE_CUBE_MAP_POSITIVE_X" 34069)
    ("GL_TEXTURE_CUBE_MAP_NEGATIVE_X" 34070) ("GL_TEXTURE_CUBE_MAP_POSITIVE_Y" 34071)
    ("GL_TEXTURE_CUBE_MAP_NEGATIVE_Y" 34072) ("GL_TEXTURE_CUBE_MAP_POSITIVE_Z" 34073)
    ("GL_TEXTURE_CUBE_MAP_NEGATIVE_Z" 34074) ("GL_MAX_CUBE_MAP_TEXTURE_SIZE" 34076) ("GL_TEXTURE0" 33984)
    ("GL_TEXTURE1" 33985) ("GL_TEXTURE2" 33986) ("GL_TEXTURE3" 33987) ("GL_TEXTURE4" 33988)
    ("GL_TEXTURE5" 33989) ("GL_TEXTURE6" 33990) ("GL_TEXTURE7" 33991) ("GL_TEXTURE8" 33992)
    ("GL_TEXTURE9" 33993) ("GL_TEXTURE10" 33994) ("GL_TEXTURE11" 33995) ("GL_TEXTURE12" 33996)
    ("GL_TEXTURE13" 33997) ("GL_TEXTURE14" 33998) ("GL_TEXTURE15" 33999) ("GL_TEXTURE16" 34000)
    ("GL_TEXTURE17" 34001) ("GL_TEXTURE18" 34002) ("GL_TEXTURE19" 34003) ("GL_TEXTURE20" 34004)
    ("GL_TEXTURE21" 34005) ("GL_TEXTURE22" 34006) ("GL_TEXTURE23" 34007) ("GL_TEXTURE24" 34008)
    ("GL_TEXTURE25" 34009) ("GL_TEXTURE26" 34010) ("GL_TEXTURE27" 34011) ("GL_TEXTURE28" 34012)
    ("GL_TEXTURE29" 34013) ("GL_TEXTURE30" 34014) ("GL_TEXTURE31" 34015) ("GL_ACTIVE_TEXTURE" 34016)
    ("GL_REPEAT" 10497) ("GL_CLAMP_TO_EDGE" 33071) ("GL_MIRRORED_REPEAT" 33648) ("GL_FLOAT_VEC2" 35664)
    ("GL_FLOAT_VEC3" 35665) ("GL_FLOAT_VEC4" 35666) ("GL_INT_VEC2" 35667) ("GL_INT_VEC3" 35668)
    ("GL_INT_VEC4" 35669) ("GL_BOOL" 35670) ("GL_BOOL_VEC2" 35671) ("GL_BOOL_VEC3" 35672)
    ("GL_BOOL_VEC4" 35673) ("GL_FLOAT_MAT2" 35674) ("GL_FLOAT_MAT3" 35675) ("GL_FLOAT_MAT4" 35676)
    ("GL_SAMPLER_2D" 35678) ("GL_SAMPLER_CUBE" 35680) ("GL_VERTEX_ATTRIB_ARRAY_ENABLED" 34338)
    ("GL_VERTEX_ATTRIB_ARRAY_SIZE" 34339) ("GL_VERTEX_ATTRIB_ARRAY_STRIDE" 34340)
    ("GL_VERTEX_ATTRIB_ARRAY_TYPE" 34341) ("GL_VERTEX_ATTRIB_ARRAY_NORMALIZED" 34922)
    ("GL_VERTEX_ATTRIB_ARRAY_POINTER" 34373) ("GL_VERTEX_ATTRIB_ARRAY_BUFFER_BINDING" 34975)
    ("GL_IMPLEMENTATION_COLOR_READ_TYPE" 35738) ("GL_IMPLEMENTATION_COLOR_READ_FORMAT" 35739)
    ("GL_COMPILE_STATUS" 35713) ("GL_INFO_LOG_LENGTH" 35716) ("GL_SHADER_SOURCE_LENGTH" 35720)
    ("GL_SHADER_COMPILER" 36346) ("GL_SHADER_BINARY_FORMATS" 36344) ("GL_NUM_SHADER_BINARY_FORMATS" 36345)
    ("GL_LOW_FLOAT" 36336) ("GL_MEDIUM_FLOAT" 36337) ("GL_HIGH_FLOAT" 36338) ("GL_LOW_INT" 36339)
    ("GL_MEDIUM_INT" 36340) ("GL_HIGH_INT" 36341) ("GL_FRAMEBUFFER" 36160) ("GL_RENDERBUFFER" 36161)
    ("GL_RGBA4" 32854) ("GL_RGB5_A1" 32855) ("GL_RGB565" 36194) ("GL_DEPTH_COMPONENT16" 33189)
    ("GL_STENCIL_INDEX8" 36168) ("GL_RENDERBUFFER_WIDTH" 36162) ("GL_RENDERBUFFER_HEIGHT" 36163)
    ("GL_RENDERBUFFER_INTERNAL_FORMAT" 36164) ("GL_RENDERBUFFER_RED_SIZE" 36176)
    ("GL_RENDERBUFFER_GREEN_SIZE" 36177) ("GL_RENDERBUFFER_BLUE_SIZE" 36178)
    ("GL_RENDERBUFFER_ALPHA_SIZE" 36179) ("GL_RENDERBUFFER_DEPTH_SIZE" 36180)
    ("GL_RENDERBUFFER_STENCIL_SIZE" 36181) ("GL_FRAMEBUFFER_ATTACHMENT_OBJECT_TYPE" 36048)
    ("GL_FRAMEBUFFER_ATTACHMENT_OBJECT_NAME" 36049) ("GL_FRAMEBUFFER_ATTACHMENT_TEXTURE_LEVEL" 36050)
    ("GL_FRAMEBUFFER_ATTACHMENT_TEXTURE_CUBE_MAP_FACE" 36051) ("GL_COLOR_ATTACHMENT0" 36064)
    ("GL_DEPTH_ATTACHMENT" 36096) ("GL_STENCIL_ATTACHMENT" 36128) ("GL_NONE" 0)
    ("GL_FRAMEBUFFER_COMPLETE" 36053) ("GL_FRAMEBUFFER_INCOMPLETE_ATTACHMENT" 36054)
    ("GL_FRAMEBUFFER_INCOMPLETE_MISSING_ATTACHMENT" 36055) ("GL_FRAMEBUFFER_INCOMPLETE_DIMENSIONS" 36057)
    ("GL_FRAMEBUFFER_UNSUPPORTED" 36061) ("GL_FRAMEBUFFER_BINDING" 36006) ("GL_RENDERBUFFER_BINDING" 36007)
    ("GL_MAX_RENDERBUFFER_SIZE" 34024) ("GL_INVALID_FRAMEBUFFER_OPERATION" 1286))
  (:super-init "()V" ())
  (:method "glShaderSource" "(I~String;)V" (shader string) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glShaderSource") (dex-const-string "iiSi")
      (java-array "[J" (dex-int-to-long shader) (dex-int-to-long 1) (dex-int-to-long 0))
      (java-sget "NO_FLOATS") (java-array "[~Object;" string) (java-array "[I" 0)))
  (:method "glGetString" "(I)~String;" (name) (:public :static)
    (java-return (dex-invoke-static "~Gles;" "string" "(I)~String;" name)))
  (:method "glGetShaderInfoLog" "(I)~String;" (shader) (:public :static)
    (java-return (java-static "infoLog" (dex-const-string "glGetShaderiv")
                   (dex-const-string "glGetShaderInfoLog") shader)))
  (:method "glGetProgramInfoLog" "(I)~String;" (program) (:public :static)
    (java-return (java-static "infoLog" (dex-const-string "glGetProgramiv")
                   (dex-const-string "glGetProgramInfoLog") program)))
  (:method "infoLog" "(~String;~String;I)~String;" (query get object) (:private :static)
    (let ((length (dex-new-array "[I" 1)))
      (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" query (dex-const-string "iip")
        (java-array "[J" (dex-int-to-long object) (dex-int-to-long (java-sget "GL_INFO_LOG_LENGTH")))
        (java-sget "NO_FLOATS") (java-array "[~Object;" length) (java-array "[I" 0))
      (when (dex-if-lez (dex-aget length 0)) (java-return (dex-const-string "")))
      (let ((text (dex-new-array "[B" (dex-aget length 0))))
        (let ((written (dex-new-array "[I" 1)))
          (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" get
            (dex-const-string "iipp")
            (java-array "[J" (dex-int-to-long object) (dex-int-to-long (dex-aget length 0)))
            (java-sget "NO_FLOATS") (java-array "[~Object;" written text) (java-array "[I" 0 0))
          (let ((n (dex-invoke-static "~Math;" "max" "(II)I" 0
                     (dex-invoke-static "~Math;" "min" "(II)I" (dex-aget written 0) (dex-array-length text)))))
            (java-return (java-new "~String;" "([BII~Charset;)V" text 0 n
                           (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8" "~Charset;"))))))))
  (:method "glActiveTexture" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glActiveTexture") (dex-const-string "i") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glAttachShader" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glAttachShader") (dex-const-string "ii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS") 0 0))
  (:method "glBindAttribLocation" "(II~String;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glBindAttribLocation") (dex-const-string "iis")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" a2) (java-array "[I" 0)))
  (:method "glBindBuffer" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glBindBuffer")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glBindFramebuffer" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glBindFramebuffer") (dex-const-string "ii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS") 0 0))
  (:method "glBindRenderbuffer" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glBindRenderbuffer") (dex-const-string "ii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS") 0 0))
  (:method "glBindTexture" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glBindTexture")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glBlendColor" "(FFFF)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glBlendColor")
      (dex-const-string "ffff") (java-sget "NO_INTS") (java-array "[F" a0 a1 a2 a3) 0 0))
  (:method "glBlendEquation" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glBlendEquation") (dex-const-string "i") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glBlendEquationSeparate" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glBlendEquationSeparate") (dex-const-string "ii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS") 0 0))
  (:method "glBlendFunc" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glBlendFunc")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glBlendFuncSeparate" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glBlendFuncSeparate") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glBufferData" "(II~Buffer;I)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glBufferData")
      (dex-const-string "iipi")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a3)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glBufferSubData" "(III~Buffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glBufferSubData") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a3))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a3))))
  (:method "glCheckFramebufferStatus" "(I)I" (a0) (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                    (dex-const-string "glCheckFramebufferStatus") (dex-const-string "i")
                                    (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))))
  (:method "glClear" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glClear")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glClearColor" "(FFFF)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glClearColor")
      (dex-const-string "ffff") (java-sget "NO_INTS") (java-array "[F" a0 a1 a2 a3) 0 0))
  (:method "glClearDepthf" "(F)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glClearDepthf")
      (dex-const-string "f") (java-sget "NO_INTS") (java-array "[F" a0) 0 0))
  (:method "glClearStencil" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glClearStencil") (dex-const-string "i") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glColorMask" "(ZZZZ)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glColorMask")
      (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long (if (dex-if-nez a0) 1 0)) (dex-int-to-long (if (dex-if-nez a1) 1 0))
        (dex-int-to-long (if (dex-if-nez a2) 1 0)) (dex-int-to-long (if (dex-if-nez a3) 1 0)))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glCompileShader" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glCompileShader") (dex-const-string "i") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glCompressedTexImage2D" "(IIIIIII~Buffer;)V" (a0 a1 a2 a3 a4 a5 a6 a7) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glCompressedTexImage2D") (dex-const-string "iiiiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a7))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a7))))
  (:method "glCompressedTexSubImage2D" "(IIIIIIII~Buffer;)V" (a0 a1 a2 a3 a4 a5 a6 a7 a8) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glCompressedTexSubImage2D") (dex-const-string "iiiiiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6) (dex-int-to-long a7))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a8))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a8))))
  (:method "glCopyTexImage2D" "(IIIIIIII)V" (a0 a1 a2 a3 a4 a5 a6 a7) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glCopyTexImage2D") (dex-const-string "iiiiiiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6) (dex-int-to-long a7))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glCopyTexSubImage2D" "(IIIIIIII)V" (a0 a1 a2 a3 a4 a5 a6 a7) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glCopyTexSubImage2D") (dex-const-string "iiiiiiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6) (dex-int-to-long a7))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glCreateProgram" "()I" () (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                    (dex-const-string "glCreateProgram") (dex-const-string "")
                                    (java-sget "NO_INTS") (java-sget "NO_FLOATS") 0 0))))
  (:method "glCreateShader" "(I)I" (a0) (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                    (dex-const-string "glCreateShader") (dex-const-string "i")
                                    (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))))
  (:method "glCullFace" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glCullFace")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glDeleteBuffers" "(I~IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDeleteBuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glDeleteBuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a1 a2)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDeleteBuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glDeleteFramebuffers" "(I~IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDeleteFramebuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glDeleteFramebuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a1 a2)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDeleteFramebuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glDeleteProgram" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDeleteProgram") (dex-const-string "i") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glDeleteRenderbuffers" "(I~IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDeleteRenderbuffers") (dex-const-string "ip")
      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glDeleteRenderbuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a1 a2)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDeleteRenderbuffers") (dex-const-string "ip")
      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") (java-array "[~Object;" a1)
      (java-array "[I" (dex-shl-int a2 2))))
  (:method "glDeleteShader" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDeleteShader") (dex-const-string "i") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glDeleteTextures" "(I~IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDeleteTextures") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glDeleteTextures" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a1 a2)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDeleteTextures") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glDepthFunc" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glDepthFunc")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glDepthMask" "(Z)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glDepthMask")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long (if (dex-if-nez a0) 1 0)))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glDepthRangef" "(FF)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glDepthRangef")
      (dex-const-string "ff") (java-sget "NO_INTS") (java-array "[F" a0 a1) 0 0))
  (:method "glDetachShader" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDetachShader") (dex-const-string "ii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS") 0 0))
  (:method "glDisable" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glDisable")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glDisableVertexAttribArray" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDisableVertexAttribArray") (dex-const-string "i")
      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glDrawArrays" "(III)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glDrawArrays")
      (dex-const-string "iii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)) (java-sget "NO_FLOATS")
      0 0))
  (:method "glDrawElements" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDrawElements") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glDrawElements" "(III~Buffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glDrawElements") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a3))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a3))))
  (:method "glEnable" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glEnable")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glEnableVertexAttribArray" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glEnableVertexAttribArray") (dex-const-string "i")
      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glFinish" "()V" () (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glFinish")
      (dex-const-string "") (java-sget "NO_INTS") (java-sget "NO_FLOATS") 0 0))
  (:method "glFlush" "()V" () (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glFlush")
      (dex-const-string "") (java-sget "NO_INTS") (java-sget "NO_FLOATS") 0 0))
  (:method "glFramebufferRenderbuffer" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glFramebufferRenderbuffer") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glFramebufferTexture2D" "(IIIII)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glFramebufferTexture2D") (dex-const-string "iiiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4)) (java-sget "NO_FLOATS") 0 0))
  (:method "glFrontFace" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glFrontFace")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glGenBuffers" "(I~IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glGenBuffers")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glGenBuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a1 a2)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glGenBuffers")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glGenFramebuffers" "(I~IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGenFramebuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glGenFramebuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a1 a2)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGenFramebuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glGenRenderbuffers" "(I~IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGenRenderbuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glGenRenderbuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a1 a2)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGenRenderbuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glGenTextures" "(I~IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glGenTextures")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glGenTextures" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a1 a2)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glGenTextures")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glGenerateMipmap" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGenerateMipmap") (dex-const-string "i") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glGetActiveAttrib" "(III[II[II[II[BI)V" (a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 a10) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a3 a4)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a5 a6)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a7 a8)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a9 a10)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetActiveAttrib") (dex-const-string "iiipppp")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" a3 a5 a7 a9)
      (java-array "[I" (dex-shl-int a4 2) (dex-shl-int a6 2) (dex-shl-int a8 2) a10)))
  (:method "glGetActiveUniform" "(III[II[II[II[BI)V" (a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 a10) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a3 a4)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a5 a6)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a7 a8)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a9 a10)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetActiveUniform") (dex-const-string "iiipppp")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" a3 a5 a7 a9)
      (java-array "[I" (dex-shl-int a4 2) (dex-shl-int a6 2) (dex-shl-int a8 2) a10)))
  (:method "glGetAttachedShaders" "(II~IntBuffer;~IntBuffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetAttachedShaders") (dex-const-string "iipp")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2)
        (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a3))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2)
        (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a3))))
  (:method "glGetAttribLocation" "(I~String;)I" (a0 a1) (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                    (dex-const-string "glGetAttribLocation") (dex-const-string "is")
                                    (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS")
                                    (java-array "[~Object;" a1) (java-array "[I" 0)))))
  (:method "glGetBooleanv" "(I~IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glGetBooleanv")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glGetBufferParameteriv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetBufferParameteriv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glGetError" "()I" () (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                    (dex-const-string "glGetError") (dex-const-string "")
                                    (java-sget "NO_INTS") (java-sget "NO_FLOATS") 0 0))))
  (:method "glGetFloatv" "(I~FloatBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glGetFloatv")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glGetFramebufferAttachmentParameteriv" "(III~IntBuffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetFramebufferAttachmentParameteriv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a3))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a3))))
  (:method "glGetIntegerv" "(I~IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glGetIntegerv")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glGetProgramiv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetProgramiv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glGetRenderbufferParameteriv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetRenderbufferParameteriv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glGetShaderPrecisionFormat" "(II~IntBuffer;~IntBuffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetShaderPrecisionFormat") (dex-const-string "iipp")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2)
        (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a3))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2)
        (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a3))))
  (:method "glGetShaderiv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glGetShaderiv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glGetTexParameterfv" "(II~FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetTexParameterfv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glGetTexParameteriv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetTexParameteriv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glGetUniformLocation" "(I~String;)I" (a0 a1) (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                    (dex-const-string "glGetUniformLocation") (dex-const-string "is")
                                    (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS")
                                    (java-array "[~Object;" a1) (java-array "[I" 0)))))
  (:method "glGetUniformfv" "(II~FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetUniformfv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glGetUniformiv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetUniformiv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glGetVertexAttribfv" "(II~FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetVertexAttribfv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glGetVertexAttribiv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glGetVertexAttribiv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glHint" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glHint")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glIsBuffer" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                      (dex-const-string "glIsBuffer") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0)
                                    (dex-int-to-long 0))))))
  (:method "glIsEnabled" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                      (dex-const-string "glIsEnabled") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0)
                                    (dex-int-to-long 0))))))
  (:method "glIsFramebuffer" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                      (dex-const-string "glIsFramebuffer") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0)
                                    (dex-int-to-long 0))))))
  (:method "glIsProgram" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                      (dex-const-string "glIsProgram") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0)
                                    (dex-int-to-long 0))))))
  (:method "glIsRenderbuffer" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                      (dex-const-string "glIsRenderbuffer") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0)
                                    (dex-int-to-long 0))))))
  (:method "glIsShader" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                      (dex-const-string "glIsShader") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0)
                                    (dex-int-to-long 0))))))
  (:method "glIsTexture" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
                                      (dex-const-string "glIsTexture") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0)
                                    (dex-int-to-long 0))))))
  (:method "glLineWidth" "(F)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glLineWidth")
      (dex-const-string "f") (java-sget "NO_INTS") (java-array "[F" a0) 0 0))
  (:method "glLinkProgram" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glLinkProgram")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glPixelStorei" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glPixelStorei")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glPolygonOffset" "(FF)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glPolygonOffset") (dex-const-string "ff") (java-sget "NO_INTS")
      (java-array "[F" a0 a1) 0 0))
  (:method "glReadPixels" "(IIIIII~Buffer;)V" (a0 a1 a2 a3 a4 a5 a6) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glReadPixels")
      (dex-const-string "iiiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a6))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a6))))
  (:method "glReleaseShaderCompiler" "()V" () (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glReleaseShaderCompiler") (dex-const-string "") (java-sget "NO_INTS")
      (java-sget "NO_FLOATS") 0 0))
  (:method "glRenderbufferStorage" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glRenderbufferStorage") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glSampleCoverage" "(FZ)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glSampleCoverage") (dex-const-string "fi")
      (java-array "[J" (dex-int-to-long (if (dex-if-nez a1) 1 0))) (java-array "[F" a0) 0 0))
  (:method "glScissor" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glScissor")
      (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glShaderBinary" "(I~IntBuffer;I~Buffer;I)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glShaderBinary") (dex-const-string "ipipi")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a2) (dex-int-to-long a4)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1)
        (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a3))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1)
        (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a3))))
  (:method "glStencilFunc" "(III)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glStencilFunc")
      (dex-const-string "iii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)) (java-sget "NO_FLOATS")
      0 0))
  (:method "glStencilFuncSeparate" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glStencilFuncSeparate") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glStencilMask" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glStencilMask")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glStencilMaskSeparate" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glStencilMaskSeparate") (dex-const-string "ii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS") 0 0))
  (:method "glStencilOp" "(III)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glStencilOp")
      (dex-const-string "iii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)) (java-sget "NO_FLOATS")
      0 0))
  (:method "glStencilOpSeparate" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glStencilOpSeparate") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glTexImage2D" "(IIIIIIII~Buffer;)V" (a0 a1 a2 a3 a4 a5 a6 a7 a8) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glTexImage2D")
      (dex-const-string "iiiiiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6) (dex-int-to-long a7))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a8))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a8))))
  (:method "glTexParameterf" "(IIF)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glTexParameterf") (dex-const-string "iif")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-array "[F" a2) 0 0))
  (:method "glTexParameterfv" "(II~FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glTexParameterfv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glTexParameteri" "(III)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glTexParameteri") (dex-const-string "iii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)) (java-sget "NO_FLOATS")
      0 0))
  (:method "glTexParameteriv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glTexParameteriv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glTexSubImage2D" "(IIIIIIII~Buffer;)V" (a0 a1 a2 a3 a4 a5 a6 a7 a8) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glTexSubImage2D") (dex-const-string "iiiiiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6) (dex-int-to-long a7))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a8))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a8))))
  (:method "glUniform1f" "(IF)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform1f")
      (dex-const-string "if") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1) 0 0))
  (:method "glUniform1fv" "(II~FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform1fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glUniform1fv" "(II[FI)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a2 a3)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform1fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a2) (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform1i" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform1i")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glUniform1iv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform1iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glUniform1iv" "(II[II)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a2 a3)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform1iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a2) (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform2f" "(IFF)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform2f")
      (dex-const-string "iff") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1 a2) 0 0))
  (:method "glUniform2fv" "(II~FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform2fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glUniform2fv" "(II[FI)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a2 a3)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform2fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a2) (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform2i" "(III)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform2i")
      (dex-const-string "iii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)) (java-sget "NO_FLOATS")
      0 0))
  (:method "glUniform2iv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform2iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glUniform2iv" "(II[II)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a2 a3)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform2iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a2) (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform3f" "(IFFF)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform3f")
      (dex-const-string "ifff") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1 a2 a3) 0 0))
  (:method "glUniform3fv" "(II~FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform3fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glUniform3fv" "(II[FI)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a2 a3)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform3fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a2) (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform3i" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform3i")
      (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glUniform3iv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform3iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glUniform3iv" "(II[II)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a2 a3)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform3iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a2) (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform4f" "(IFFFF)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform4f")
      (dex-const-string "iffff") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1 a2 a3 a4) 0 0))
  (:method "glUniform4fv" "(II~FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform4fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glUniform4fv" "(II[FI)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a2 a3)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform4fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a2) (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform4i" "(IIIII)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform4i")
      (dex-const-string "iiiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4)) (java-sget "NO_FLOATS") 0 0))
  (:method "glUniform4iv" "(II~IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform4iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a2))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a2))))
  (:method "glUniform4iv" "(II[II)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a2 a3)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUniform4iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a2) (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniformMatrix2fv" "(IIZ~FloatBuffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glUniformMatrix2fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a3))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a3))))
  (:method "glUniformMatrix2fv" "(IIZ[FI)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a3 a4)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glUniformMatrix2fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a3) (java-array "[I" (dex-shl-int a4 2))))
  (:method "glUniformMatrix3fv" "(IIZ~FloatBuffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glUniformMatrix3fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a3))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a3))))
  (:method "glUniformMatrix3fv" "(IIZ[FI)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a3 a4)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glUniformMatrix3fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a3) (java-array "[I" (dex-shl-int a4 2))))
  (:method "glUniformMatrix4fv" "(IIZ~FloatBuffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glUniformMatrix4fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a3))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a3))))
  (:method "glUniformMatrix4fv" "(IIZ[FI)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "~Gles;" "checkArray" "(~Object;I)V" a3 a4)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glUniformMatrix4fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (java-sget "NO_FLOATS") (java-array "[~Object;" a3) (java-array "[I" (dex-shl-int a4 2))))
  (:method "glUseProgram" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glUseProgram")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (java-sget "NO_FLOATS") 0 0))
  (:method "glValidateProgram" "(I)V" (a0) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glValidateProgram") (dex-const-string "i") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glVertexAttrib1f" "(IF)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glVertexAttrib1f") (dex-const-string "if") (java-array "[J" (dex-int-to-long a0))
      (java-array "[F" a1) 0 0))
  (:method "glVertexAttrib1fv" "(I~FloatBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glVertexAttrib1fv") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glVertexAttrib2f" "(IFF)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glVertexAttrib2f") (dex-const-string "iff") (java-array "[J" (dex-int-to-long a0))
      (java-array "[F" a1 a2) 0 0))
  (:method "glVertexAttrib2fv" "(I~FloatBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glVertexAttrib2fv") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glVertexAttrib3f" "(IFFF)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glVertexAttrib3f") (dex-const-string "ifff") (java-array "[J" (dex-int-to-long a0))
      (java-array "[F" a1 a2 a3) 0 0))
  (:method "glVertexAttrib3fv" "(I~FloatBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glVertexAttrib3fv") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glVertexAttrib4f" "(IFFFF)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glVertexAttrib4f") (dex-const-string "iffff") (java-array "[J" (dex-int-to-long a0))
      (java-array "[F" a1 a2 a3 a4) 0 0))
  (:method "glVertexAttrib4fv" "(I~FloatBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glVertexAttrib4fv") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a1))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a1))))
  (:method "glVertexAttribPointer" "(IIIZII)V" (a0 a1 a2 a3 a4 a5) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glVertexAttribPointer") (dex-const-string "iiiiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)
        (dex-int-to-long (if (dex-if-nez a3) 1 0)) (dex-int-to-long a4) (dex-int-to-long a5))
      (java-sget "NO_FLOATS") 0 0))
  (:method "glVertexAttribPointer" "(IIIZI~Buffer;)V" (a0 a1 a2 a3 a4 a5) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J"
      (dex-const-string "glVertexAttribPointer") (dex-const-string "iiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)
        (dex-int-to-long (if (dex-if-nez a3) 1 0)) (dex-int-to-long a4)) (java-sget "NO_FLOATS")
      (java-array "[~Object;" (dex-invoke-static "~Gles;" "base" "(~Buffer;)~Object;" a5))
      (java-array "[I" (dex-invoke-static "~Gles;" "offset" "(~Buffer;)I" a5))))
  (:method "glViewport" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "~Gles;" "call" "(~String;~String;[J[F[~Object;[I)J" (dex-const-string "glViewport")
      (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (java-sget "NO_FLOATS") 0 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (java-sput "NO_INTS" (java-array "[J"))
    (java-sput "NO_FLOATS" (java-array "[F"))))
(java-class "~GLSurfaceView;"
  (:super "~SurfaceView;" :interfaces ("Landroid/view/SurfaceHolder$Callback2;") :access (:public) :source t)
  (:consts ("RENDERMODE_WHEN_DIRTY" 0) ("RENDERMODE_CONTINUOUSLY" 1) ("DEBUG_CHECK_GL_ERROR" 1)
    ("DEBUG_LOG_GL_CALLS" 2))
  (:field "EGL_CONTEXT_CLIENT_VERSION" "I" (:private :static :final) 12440)
  (:field "EGL_OPENGL_ES2_BIT" "I" (:private :static :final) 4)
  (:field "EGL_OPENGL_ES3_BIT_KHR" "I" (:private :static :final) 64)
  (:field "lock" "~Object;" (:private :final))
  (:field "events" "~ArrayList;" (:private :final))
  (:field "renderer" "~GLSurfaceView$Renderer;" (:private))
  (:field "configChooser" "~GLSurfaceView$EGLConfigChooser;" (:private))
  (:field "contextFactory" "~GLSurfaceView$EGLContextFactory;" (:private))
  (:field "surfaceFactory" "~GLSurfaceView$EGLWindowSurfaceFactory;" (:private))
  (:field "wrapper" "~GLSurfaceView$GLWrapper;" (:private))
  (:field "thread" "~GLSurfaceView$GLThread;" (:private))
  (:fields "I" (:private) "clientVersion" "debugFlags" "renderMode" "width" "height")
  (:fields "Z" (:private) "preserveContext" "hasSurface" "paused" "sizeChanged" "renderRequested" "exiting")
  (:method "<init>" "(~Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "~SurfaceView;" "<init>" "(~Context;)V" context)
    (java-set-field "lock" (java-new "~Object;" "()V"))
    (java-set-field "events" (java-new "~ArrayList;" "()V"))
    (java-set-field "renderMode" (java-sget "RENDERMODE_CONTINUOUSLY"))
    (java-set-field "sizeChanged" 1)
    (java-set-field "renderRequested" 1)
    (dex-invoke-interface (dex-invoke-virtual this :self "getHolder" "()~SurfaceHolder;") "~SurfaceHolder;"
      "addCallback" "(~SurfaceHolder$Callback;)V" this))
  (:method "<init>" "(~Context;~AttributeSet;)V" (context attrs) (:public :constructor)
    (dex-invoke-direct this "~SurfaceView;" "<init>" "(~Context;~AttributeSet;)V" context attrs)
    (java-set-field "lock" (java-new "~Object;" "()V"))
    (java-set-field "events" (java-new "~ArrayList;" "()V"))
    (java-set-field "renderMode" (java-sget "RENDERMODE_CONTINUOUSLY"))
    (java-set-field "sizeChanged" 1)
    (java-set-field "renderRequested" 1)
    (dex-invoke-interface (dex-invoke-virtual this :self "getHolder" "()~SurfaceHolder;") "~SurfaceHolder;"
      "addCallback" "(~SurfaceHolder$Callback;)V" this))
  (:method "checkRenderThreadState" "()V" () (:private)
    (when (dex-if-nez (java-field "thread"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(~String;)V"
                   (dex-const-string "setRenderer has already been called for this instance.")))))
  (:set "setGLWrapper" "wrapper" gl-wrapper)
  (:set "setDebugFlags" "debugFlags" debug-flags)
  (:get "getDebugFlags" "debugFlags")
  (:set "setPreserveEGLContextOnPause" "preserveContext" preserve-on-pause)
  (:get "getPreserveEGLContextOnPause" "preserveContext")
  (:method "setRenderer" "(~GLSurfaceView$Renderer;)V" (renderer) (:public)
    (java-self "checkRenderThreadState" this)
    (when (dex-if-eqz (java-field "configChooser"))
      (java-set-field "configChooser"
        (java-new "~GLSurfaceView$ComponentSizeChooser;" "(~GLSurfaceView;IIIIII)V" this 8 8 8 0 16 0)))
    (when (dex-if-eqz (java-field "contextFactory"))
      (java-set-field "contextFactory"
        (java-new "Landroid/opengl/GLSurfaceView$DefaultContextFactory;" "(~GLSurfaceView;)V" this)))
    (when (dex-if-eqz (java-field "surfaceFactory"))
      (java-set-field "surfaceFactory"
        (java-new "Landroid/opengl/GLSurfaceView$DefaultWindowSurfaceFactory;" "()V")))
    (java-set-field "renderer" renderer)
    (java-set-field "thread" (java-new "~GLSurfaceView$GLThread;" "(~GLSurfaceView;)V" this))
    (dex-invoke-virtual (java-field "thread") "~GLSurfaceView$GLThread;" "start" "()V"))
  (:method "setEGLContextFactory" "(~GLSurfaceView$EGLContextFactory;)V" (factory) (:public)
    (java-self "checkRenderThreadState" this)
    (java-set-field "contextFactory" factory))
  (:method "setEGLWindowSurfaceFactory" "(~GLSurfaceView$EGLWindowSurfaceFactory;)V" (factory) (:public)
    (java-self "checkRenderThreadState" this)
    (java-set-field "surfaceFactory" factory))
  (:method "setEGLConfigChooser" "(~GLSurfaceView$EGLConfigChooser;)V" (config-chooser) (:public)
    (java-self "checkRenderThreadState" this)
    (java-set-field "configChooser" config-chooser))
  (:method "setEGLConfigChooser" "(Z)V" (need-depth) (:public)
    (dex-invoke-virtual this :self "setEGLConfigChooser" "(~GLSurfaceView$EGLConfigChooser;)V"
      (java-new "~GLSurfaceView$ComponentSizeChooser;" "(~GLSurfaceView;IIIIII)V" this 8 8 8 0
        (if (dex-if-nez need-depth) 16 0) 0)))
  (:method "setEGLConfigChooser" "(IIIIII)V"
      (red-size green-size blue-size alpha-size depth-size stencil-size) (:public)
    (dex-invoke-virtual this :self "setEGLConfigChooser" "(~GLSurfaceView$EGLConfigChooser;)V"
      (java-new "~GLSurfaceView$ComponentSizeChooser;" "(~GLSurfaceView;IIIIII)V" this red-size green-size
        blue-size alpha-size depth-size stencil-size)))
  (:method "setEGLContextClientVersion" "(I)V" (version) (:public)
    (java-self "checkRenderThreadState" this)
    (java-set-field "clientVersion" version))
  (:method "setRenderMode" "(I)V" (render-mode) (:public)
    (when (and
            (dex-if-ne render-mode (java-sget "RENDERMODE_WHEN_DIRTY"))
            (dex-if-ne render-mode (java-sget "RENDERMODE_CONTINUOUSLY")))
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V" (dex-const-string "renderMode"))))
    (let ((%monitor-1 (java-field "lock")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "renderMode" render-mode)
          (dex-invoke-virtual (java-field "lock") "~Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "getRenderMode" "()I" () (:public)
    (let ((%monitor-1 (java-field "lock")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect (java-return (java-field "renderMode")) (dex-monitor-exit %monitor-1))))
  (:method "requestRender" "()V" () (:public)
    (let ((%monitor-1 (java-field "lock")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "renderRequested" 1)
          (dex-invoke-virtual (java-field "lock") "~Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "queueEvent" "(~Runnable;)V" (r) (:public)
    (when (dex-if-eqz r)
      (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V" (dex-const-string "r must not be null"))))
    (let ((%monitor-1 (java-field "lock")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (dex-invoke-virtual (java-field "events") "~ArrayList;" "add" "(~Object;)Z" r)
          (dex-invoke-virtual (java-field "lock") "~Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "onPause" "()V" () (:public)
    (let ((%monitor-1 (java-field "lock")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "paused" 1)
          (dex-invoke-virtual (java-field "lock") "~Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "onResume" "()V" () (:public)
    (let ((%monitor-1 (java-field "lock")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "paused" 0)
          (java-set-field "renderRequested" 1)
          (dex-invoke-virtual (java-field "lock") "~Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "surfaceCreated" "(~SurfaceHolder;)V" (holder) (:public)
    (let ((%monitor-1 (java-field "lock")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "hasSurface" 1)
          (dex-invoke-virtual (java-field "lock") "~Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "surfaceDestroyed" "(~SurfaceHolder;)V" (holder) (:public)
    (let ((%monitor-1 (java-field "lock")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "hasSurface" 0)
          (dex-invoke-virtual (java-field "lock") "~Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "surfaceChanged" "(~SurfaceHolder;III)V" (holder format w h) (:public)
    (let ((%monitor-1 (java-field "lock")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "width" w)
          (java-set-field "height" h)
          (java-set-field "sizeChanged" 1)
          (java-set-field "renderRequested" 1)
          (dex-invoke-virtual (java-field "lock") "~Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "surfaceRedrawNeeded" "(~SurfaceHolder;)V" (holder) (:public) (java-self "requestRender" this))
  (:method "onDetachedFromWindow" "()V" () (:protected)
    (dex-invoke-super this "~SurfaceView;" "onDetachedFromWindow" "()V")))
(java-class "~GLSurfaceView$Renderer;"
  (:super "~Object;" :access (:public :static :abstract :interface) :source t :outer "~GLSurfaceView;")
  (:method "onSurfaceCreated" "(~GL10;~EGLConfig;)V" (gl config) (:public :abstract))
  (:method "onSurfaceChanged" "(~GL10;II)V" (gl width height) (:public :abstract))
  (:method "onDrawFrame" "(~GL10;)V" (gl) (:public :abstract)))
(java-class "~GLSurfaceView$EGLConfigChooser;"
  (:super "~Object;" :access (:public :static :abstract :interface) :source t :outer "~GLSurfaceView;")
  (:method "chooseConfig" "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;)~EGLConfig;" (egl display)
      (:public :abstract)))
(java-class "~GLSurfaceView$EGLContextFactory;"
  (:super "~Object;" :access (:public :static :abstract :interface) :source t :outer "~GLSurfaceView;")
  (:method "createContext" "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;~EGLConfig;)~EGLContext;"
      (egl display egl-config) (:public :abstract))
  (:method "destroyContext" "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;~EGLContext;)V"
      (egl display context) (:public :abstract)))
(java-class "~GLSurfaceView$EGLWindowSurfaceFactory;"
  (:super "~Object;" :access (:public :static :abstract :interface) :source t :outer "~GLSurfaceView;")
  (:method "createWindowSurface"
      "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;~EGLConfig;~Object;)Ljavax/microedition/khronos/egl/EGLSurface;"
      (egl display config native-window) (:public :abstract))
  (:method "destroySurface"
      "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)V"
      (egl display surface) (:public :abstract)))
(java-class "~GLSurfaceView$GLWrapper;"
  (:super "~Object;" :access (:public :static :abstract :interface) :source t :outer "~GLSurfaceView;")
  (:method "wrap" "(~GL;)~GL;" (gl) (:public :abstract)))
(java-class "~GLSurfaceView$ComponentSizeChooser;"
  (:super "~Object;" :interfaces ("~GLSurfaceView$EGLConfigChooser;") :access (:private) :source t
    :outer "~GLSurfaceView;")
  (:field "this$0" "~GLSurfaceView;" (:final :synthetic))
  (:fields "I" (:private :final) "red" "green" "blue" "alpha" "depth" "stencil")
  (:method "<init>" "(~GLSurfaceView;IIIIII)V" (%outer red green blue alpha depth stencil) (:constructor)
    (java-set-field "this$0" %outer)
    (dex-invoke-direct this "~Object;" "<init>" "()V")
    (java-set-field "red" red)
    (java-set-field "green" green)
    (java-set-field "blue" blue)
    (java-set-field "alpha" alpha)
    (java-set-field "depth" depth)
    (java-set-field "stencil" stencil))
  (:method "chooseConfig" "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;)~EGLConfig;" (egl display)
      (:public)
    (let ((spec (java-array "[I" (dex-sget "~EGL10;" "EGL_RED_SIZE" "I") (java-field "red")
                  (dex-sget "~EGL10;" "EGL_GREEN_SIZE" "I") (java-field "green")
                  (dex-sget "~EGL10;" "EGL_BLUE_SIZE" "I") (java-field "blue")
                  (dex-sget "~EGL10;" "EGL_ALPHA_SIZE" "I") (java-field "alpha")
                  (dex-sget "~EGL10;" "EGL_DEPTH_SIZE" "I") (java-field "depth")
                  (dex-sget "~EGL10;" "EGL_STENCIL_SIZE" "I") (java-field "stencil")
                  (dex-sget "~EGL10;" "EGL_RENDERABLE_TYPE" "I")
                  (if (dex-if-ge (dex-iget (java-field "this$0") "~GLSurfaceView;" "clientVersion" "I") 3)
                    (dex-sget "~GLSurfaceView;" "EGL_OPENGL_ES3_BIT_KHR" "I")
                    (if (dex-if-eq (dex-iget (java-field "this$0") "~GLSurfaceView;" "clientVersion" "I") 2)
                      (dex-sget "~GLSurfaceView;" "EGL_OPENGL_ES2_BIT" "I")
                      1)) (dex-sget "~EGL10;" "EGL_NONE" "I"))))
      (let ((count (dex-new-array "[I" 1)))
        (when (or
                (not (dex-if-nez (dex-invoke-interface egl "~EGL10;" "eglChooseConfig"
                                   "(Ljavax/microedition/khronos/egl/EGLDisplay;[I[~EGLConfig;I[I)Z" display
                                   spec 0 0 count)))
                (dex-if-lez (dex-aget count 0)))
          (dex-throw (java-new "~IllegalArgumentException;" "(~String;)V"
                       (dex-const-string "No configs match configSpec"))))
        (let ((configs (dex-new-array "[~EGLConfig;" (dex-aget count 0))))
          (dex-invoke-interface egl "~EGL10;" "eglChooseConfig"
            "(Ljavax/microedition/khronos/egl/EGLDisplay;[I[~EGLConfig;I[I)Z" display spec configs
            (dex-array-length configs) count)
          (java-for-each (config "[~EGLConfig;" configs)
            (when (or
                    (dex-if-lt
                      (java-self "attribute" this egl display config (dex-sget "~EGL10;" "EGL_DEPTH_SIZE" "I"))
                      (java-field "depth"))
                    (dex-if-lt
                      (java-self "attribute" this egl display config
                        (dex-sget "~EGL10;" "EGL_STENCIL_SIZE" "I")) (java-field "stencil")))
              (return-from continue))
            (when (and
                    (and
                      (and
                        (dex-if-eq
                          (java-self "attribute" this egl display config
                            (dex-sget "~EGL10;" "EGL_RED_SIZE" "I")) (java-field "red"))
                        (dex-if-eq
                          (java-self "attribute" this egl display config
                            (dex-sget "~EGL10;" "EGL_GREEN_SIZE" "I")) (java-field "green")))
                      (dex-if-eq
                        (java-self "attribute" this egl display config
                          (dex-sget "~EGL10;" "EGL_BLUE_SIZE" "I")) (java-field "blue")))
                    (dex-if-eq
                      (java-self "attribute" this egl display config (dex-sget "~EGL10;" "EGL_ALPHA_SIZE" "I"))
                      (java-field "alpha")))
              (java-return config)))
          (java-return (dex-aget-object configs 0))))))
  (:method "attribute" "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;~EGLConfig;I)I"
      (egl display config name) (:private)
    (let ((value (dex-new-array "[I" 1)))
      (java-return (if (dex-if-nez (dex-invoke-interface egl "~EGL10;" "eglGetConfigAttrib"
                                     "(Ljavax/microedition/khronos/egl/EGLDisplay;~EGLConfig;I[I)Z" display
                                     config name value))
                     (dex-aget value 0)
                     0)))))
(java-class "Landroid/opengl/GLSurfaceView$DefaultContextFactory;"
  (:super "~Object;" :interfaces ("~GLSurfaceView$EGLContextFactory;") :access (:private) :source t
    :outer "~GLSurfaceView;")
  (:field "this$0" "~GLSurfaceView;" (:final :synthetic))
  (:method "<init>" "(~GLSurfaceView;)V" (%outer) (:private :constructor)
    (java-set-field "this$0" %outer)
    (dex-invoke-direct this "~Object;" "<init>" "()V"))
  (:method "createContext" "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;~EGLConfig;)~EGLContext;"
      (egl display config) (:public)
    (let ((attributes (if (dex-if-nez (dex-iget (java-field "this$0") "~GLSurfaceView;" "clientVersion" "I"))
                        (java-array "[I" (dex-sget "~GLSurfaceView;" "EGL_CONTEXT_CLIENT_VERSION" "I")
                          (dex-iget (java-field "this$0") "~GLSurfaceView;" "clientVersion" "I")
                          (dex-sget "~EGL10;" "EGL_NONE" "I"))
                        0)))
      (java-return (dex-invoke-interface egl "~EGL10;" "eglCreateContext"
                     "(Ljavax/microedition/khronos/egl/EGLDisplay;~EGLConfig;~EGLContext;[I)~EGLContext;"
                     display config (dex-sget-object "~EGL10;" "EGL_NO_CONTEXT" "~EGLContext;") attributes))))
  (:method "destroyContext" "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;~EGLContext;)V"
      (egl display context) (:public)
    (dex-invoke-interface egl "~EGL10;" "eglDestroyContext"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;~EGLContext;)Z" display context)))
(java-class "Landroid/opengl/GLSurfaceView$DefaultWindowSurfaceFactory;"
  (:super "~Object;" :interfaces ("~GLSurfaceView$EGLWindowSurfaceFactory;") :access (:private :static)
    :source t :outer "~GLSurfaceView;")
  (:super-init "()V" () (:private :constructor))
  (:method "createWindowSurface"
      "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;~EGLConfig;~Object;)Ljavax/microedition/khronos/egl/EGLSurface;"
      (egl display config native-window) (:public)
    (java-return (dex-invoke-interface egl "~EGL10;" "eglCreateWindowSurface"
                   "(Ljavax/microedition/khronos/egl/EGLDisplay;~EGLConfig;~Object;[I)Ljavax/microedition/khronos/egl/EGLSurface;"
                   display config native-window 0)))
  (:method "destroySurface"
      "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)V"
      (egl display surface) (:public)
    (dex-invoke-interface egl "~EGL10;" "eglDestroySurface"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)Z" display
      surface)))
(java-class "~GLSurfaceView$GLThread;"
  (:super "~Thread;" :access (:private) :source t :outer "~GLSurfaceView;")
  (:field "this$0" "~GLSurfaceView;" (:final :synthetic))
  (:field "egl" "~EGL10;" (:private))
  (:field "display" "Ljavax/microedition/khronos/egl/EGLDisplay;" (:private))
  (:field "config" "~EGLConfig;" (:private))
  (:field "context" "~EGLContext;" (:private))
  (:field "surface" "Ljavax/microedition/khronos/egl/EGLSurface;" (:private))
  (:field "gl" "~GL10;" (:private))
  (:method "<init>" "(~GLSurfaceView;)V" (%outer) (:constructor)
    (java-set-field "this$0" %outer)
    (dex-invoke-direct this "~Thread;" "<init>" "(~String;)V" (dex-const-string "GLThread")))
  (:method "run" "()V" () (:public)
    (dex-try
      (java-self "loop" this)
      (:catch ("Ljava/lang/InterruptedException;") e)
      (:finally (java-self "releaseSurface" this) (java-self "releaseContext" this))))
  (:method "releaseSurface" "()V" () (:private)
    (when (dex-if-nez (java-field "surface"))
      (progn
        (dex-invoke-interface (java-field "egl") "~EGL10;" "eglMakeCurrent"
          "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;Ljavax/microedition/khronos/egl/EGLSurface;~EGLContext;)Z"
          (java-field "display")
          (dex-sget-object "~EGL10;" "EGL_NO_SURFACE" "Ljavax/microedition/khronos/egl/EGLSurface;")
          (dex-sget-object "~EGL10;" "EGL_NO_SURFACE" "Ljavax/microedition/khronos/egl/EGLSurface;")
          (dex-sget-object "~EGL10;" "EGL_NO_CONTEXT" "~EGLContext;"))
        (dex-invoke-interface
          (dex-iget-object (java-field "this$0") "~GLSurfaceView;" "surfaceFactory"
            "~GLSurfaceView$EGLWindowSurfaceFactory;") "~GLSurfaceView$EGLWindowSurfaceFactory;"
          "destroySurface"
          "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)V"
          (java-field "egl") (java-field "display") (java-field "surface"))
        (java-set-field "surface" 0))))
  (:method "releaseContext" "()V" () (:private)
    (when (dex-if-nez (java-field "context"))
      (progn
        (dex-invoke-interface
          (dex-iget-object (java-field "this$0") "~GLSurfaceView;" "contextFactory"
            "~GLSurfaceView$EGLContextFactory;") "~GLSurfaceView$EGLContextFactory;" "destroyContext"
          "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;~EGLContext;)V" (java-field "egl")
          (java-field "display") (java-field "context"))
        (java-set-field "context" 0))))
  (:method "loop" "()V" () (:private)
    :form
    (let ((gl10 0))
      (block method
        (let ((created-context 0))
          (java-loop (t)
            (let ((event 0))
              (let ((draw 0))
                (let ((changed 0))
                  (let ((w 0))
                    (let ((h 0))
                      (let ((%monitor-3 (dex-iget-object (java-field "this$0") "~GLSurfaceView;" "lock"
                                          "~Object;")))
                        (dex-monitor-enter %monitor-3)
                        (unwind-protect
                          (progn
                            (java-loop (t)
                              (when (dex-if-nez (dex-iget-boolean (java-field "this$0") "~GLSurfaceView;"
                                                  "exiting" "Z"))
                                (java-return))
                              (when (not (dex-if-nez (dex-invoke-virtual
                                                       (dex-iget-object (java-field "this$0")
                                                         "~GLSurfaceView;" "events" "~ArrayList;")
                                                       "~ArrayList;" "isEmpty" "()Z")))
                                (progn
                                  (setq event (dex-check-cast "~Runnable;"
                                                (dex-invoke-virtual
                                                  (dex-iget-object (java-field "this$0") "~GLSurfaceView;"
                                                    "events" "~ArrayList;") "~ArrayList;" "remove"
                                                  "(I)~Object;" 0)))
                                  (return-from break)))
                              (let ((ready (b2i (and
                                                  (and
                                                    (and
                                                      (dex-if-nez (dex-iget-boolean (java-field "this$0")
                                                                    "~GLSurfaceView;" "hasSurface" "Z"))
                                                      (not (dex-if-nez (dex-iget-boolean (java-field "this$0")
                                                                         "~GLSurfaceView;" "paused" "Z"))))
                                                    (dex-if-gtz (dex-iget (java-field "this$0")
                                                                  "~GLSurfaceView;" "width" "I")))
                                                  (dex-if-gtz (dex-iget (java-field "this$0")
                                                                "~GLSurfaceView;" "height" "I"))))))
                                (when (and (not (dex-if-nez ready)) (dex-if-nez (java-field "surface")))
                                  (java-self "releaseSurface" this))
                                (when (and
                                        (and
                                          (dex-if-nez (dex-iget-boolean (java-field "this$0")
                                                        "~GLSurfaceView;" "paused" "Z"))
                                          (not (dex-if-nez (dex-iget-boolean (java-field "this$0")
                                                             "~GLSurfaceView;" "preserveContext" "Z"))))
                                        (dex-if-nez (java-field "context")))
                                  (progn (java-self "releaseContext" this) (setq created-context 0)))
                                (when (and
                                        (dex-if-nez ready)
                                        (or
                                          (or
                                            (dex-if-eq
                                              (dex-iget (java-field "this$0") "~GLSurfaceView;" "renderMode"
                                                "I") (dex-sget "~GLSurfaceView;" "RENDERMODE_CONTINUOUSLY" "I"))
                                            (dex-if-nez (dex-iget-boolean (java-field "this$0")
                                                          "~GLSurfaceView;" "renderRequested" "Z")))
                                          (dex-if-nez (dex-iget-boolean (java-field "this$0")
                                                        "~GLSurfaceView;" "sizeChanged" "Z"))))
                                  (progn
                                    (setq draw 1)
                                    (setq changed (dex-iget-boolean (java-field "this$0") "~GLSurfaceView;"
                                                    "sizeChanged" "Z"))
                                    (let* ((%object-6 (java-field "this$0")))
                                      (dex-iput-boolean %object-6 "~GLSurfaceView;" "sizeChanged" "Z" 0))
                                    (let* ((%object-7 (java-field "this$0")))
                                      (dex-iput-boolean %object-7 "~GLSurfaceView;" "renderRequested" "Z" 0))
                                    (return-from break)))
                                (dex-invoke-virtual
                                  (dex-iget-object (java-field "this$0") "~GLSurfaceView;" "lock" "~Object;")
                                  "~Object;" "wait" "()V")))
                            (setq w (dex-iget (java-field "this$0") "~GLSurfaceView;" "width" "I"))
                            (setq h (dex-iget (java-field "this$0") "~GLSurfaceView;" "height" "I")))
                          (dex-monitor-exit %monitor-3)))
                      (when (dex-if-nez event)
                        (progn (dex-invoke-interface event "~Runnable;" "run" "()V") (return-from continue)))
                      (when (dex-if-eqz (java-field "egl"))
                        (progn
                          (java-set-field "egl" (dex-check-cast "~EGL10;"
                                                  (dex-invoke-static "~EGLContext;" "getEGL" "()~EGL;")))
                          (java-set-field "display"
                            (dex-invoke-interface (java-field "egl") "~EGL10;" "eglGetDisplay"
                              "(~Object;)Ljavax/microedition/khronos/egl/EGLDisplay;"
                              (dex-sget-object "~EGL10;" "EGL_DEFAULT_DISPLAY" "~Object;")))
                          (when (not (dex-if-nez (dex-invoke-interface (java-field "egl") "~EGL10;"
                                                   "eglInitialize"
                                                   "(Ljavax/microedition/khronos/egl/EGLDisplay;[I)Z"
                                                   (java-field "display") (dex-new-array "[I" 2))))
                            (dex-throw (java-new "~RuntimeException;" "(~String;)V"
                                         (dex-const-string "eglInitialize failed"))))
                          (java-set-field "config" (dex-invoke-interface
                                                     (dex-iget-object (java-field "this$0") "~GLSurfaceView;"
                                                       "configChooser" "~GLSurfaceView$EGLConfigChooser;")
                                                     "~GLSurfaceView$EGLConfigChooser;" "chooseConfig"
                                                     "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;)~EGLConfig;"
                                                     (java-field "egl") (java-field "display")))))
                      (when (dex-if-eqz (java-field "context"))
                        (progn
                          (java-set-field "context"
                            (dex-invoke-interface
                              (dex-iget-object (java-field "this$0") "~GLSurfaceView;" "contextFactory"
                                "~GLSurfaceView$EGLContextFactory;") "~GLSurfaceView$EGLContextFactory;"
                              "createContext"
                              "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;~EGLConfig;)~EGLContext;"
                              (java-field "egl") (java-field "display") (java-field "config")))
                          (when (dex-if-eqz (java-field "context"))
                            (dex-throw (java-new "~RuntimeException;" "(~String;)V"
                                         (java-string "createContext failed: "
                                           ("I" (dex-invoke-interface (java-field "egl") "~EGL10;"
                                                  "eglGetError" "()I"))))))
                          (let ((g (dex-invoke-virtual (java-field "context") "~EGLContext;" "getGL" "()~GL;")))
                            (when (dex-if-nez (dex-iget-object (java-field "this$0") "~GLSurfaceView;"
                                                "wrapper" "~GLSurfaceView$GLWrapper;"))
                              (setq g (dex-invoke-interface
                                        (dex-iget-object (java-field "this$0") "~GLSurfaceView;" "wrapper"
                                          "~GLSurfaceView$GLWrapper;") "~GLSurfaceView$GLWrapper;" "wrap"
                                        "(~GL;)~GL;" g)))
                            (java-set-field "gl" (if (java-instance gl10 "~GL10;" g) gl10 0))
                            (setq created-context 1))))
                      (when (dex-if-eqz (java-field "surface"))
                        (progn
                          (java-set-field "surface"
                            (dex-invoke-interface
                              (dex-iget-object (java-field "this$0") "~GLSurfaceView;" "surfaceFactory"
                                "~GLSurfaceView$EGLWindowSurfaceFactory;")
                              "~GLSurfaceView$EGLWindowSurfaceFactory;" "createWindowSurface"
                              "(~EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;~EGLConfig;~Object;)Ljavax/microedition/khronos/egl/EGLSurface;"
                              (java-field "egl") (java-field "display") (java-field "config")
                              (dex-invoke-virtual (java-field "this$0") "~GLSurfaceView;" "getHolder"
                                "()~SurfaceHolder;")))
                          (when (dex-if-eqz (java-field "surface"))
                            (dex-throw (java-new "~RuntimeException;" "(~String;)V"
                                         (java-string "createWindowSurface failed: "
                                           ("I" (dex-invoke-interface (java-field "egl") "~EGL10;"
                                                  "eglGetError" "()I"))))))
                          (setq changed 1)))
                      (when (not (dex-if-nez (dex-invoke-interface (java-field "egl") "~EGL10;"
                                               "eglMakeCurrent"
                                               "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;Ljavax/microedition/khronos/egl/EGLSurface;~EGLContext;)Z"
                                               (java-field "display") (java-field "surface")
                                               (java-field "surface") (java-field "context"))))
                        (dex-throw (java-new "~RuntimeException;" "(~String;)V"
                                     (java-string "eglMakeCurrent failed: "
                                       ("I" (dex-invoke-interface (java-field "egl") "~EGL10;" "eglGetError"
                                              "()I"))))))
                      (when (dex-if-nez created-context)
                        (progn
                          (dex-invoke-interface
                            (dex-iget-object (java-field "this$0") "~GLSurfaceView;" "renderer"
                              "~GLSurfaceView$Renderer;") "~GLSurfaceView$Renderer;" "onSurfaceCreated"
                            "(~GL10;~EGLConfig;)V" (java-field "gl") (java-field "config"))
                          (setq created-context 0)
                          (setq changed 1)))
                      (when (dex-if-nez changed)
                        (dex-invoke-interface
                          (dex-iget-object (java-field "this$0") "~GLSurfaceView;" "renderer"
                            "~GLSurfaceView$Renderer;") "~GLSurfaceView$Renderer;" "onSurfaceChanged"
                          "(~GL10;II)V" (java-field "gl") w h))
                      (when (dex-if-nez draw)
                        (progn
                          (dex-invoke-interface
                            (dex-iget-object (java-field "this$0") "~GLSurfaceView;" "renderer"
                              "~GLSurfaceView$Renderer;") "~GLSurfaceView$Renderer;" "onDrawFrame" "(~GL10;)V"
                            (java-field "gl"))
                          (dex-invoke-interface (java-field "egl") "~EGL10;" "eglSwapBuffers"
                            "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)Z"
                            (java-field "display") (java-field "surface")))))))))))))))
