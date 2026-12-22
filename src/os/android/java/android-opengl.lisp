;;;; android-opengl.lisp - Java classes of android-opengl, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/opengl/EGL14;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/opengl/EGL14.java")
  (:field "EGL_SUCCESS" "I" (:public :static :final) 12288)
  (:field "EGL_NOT_INITIALIZED" "I" (:public :static :final) 12289)
  (:field "EGL_BAD_ACCESS" "I" (:public :static :final) 12290)
  (:field "EGL_BAD_ALLOC" "I" (:public :static :final) 12291)
  (:field "EGL_BAD_ATTRIBUTE" "I" (:public :static :final) 12292)
  (:field "EGL_BAD_CONFIG" "I" (:public :static :final) 12293)
  (:field "EGL_BAD_CONTEXT" "I" (:public :static :final) 12294)
  (:field "EGL_BAD_CURRENT_SURFACE" "I" (:public :static :final) 12295)
  (:field "EGL_BAD_DISPLAY" "I" (:public :static :final) 12296)
  (:field "EGL_BAD_MATCH" "I" (:public :static :final) 12297)
  (:field "EGL_BAD_NATIVE_PIXMAP" "I" (:public :static :final) 12298)
  (:field "EGL_BAD_NATIVE_WINDOW" "I" (:public :static :final) 12299)
  (:field "EGL_BAD_PARAMETER" "I" (:public :static :final) 12300)
  (:field "EGL_BAD_SURFACE" "I" (:public :static :final) 12301)
  (:field "EGL_BUFFER_SIZE" "I" (:public :static :final) 12320)
  (:field "EGL_ALPHA_SIZE" "I" (:public :static :final) 12321)
  (:field "EGL_BLUE_SIZE" "I" (:public :static :final) 12322)
  (:field "EGL_GREEN_SIZE" "I" (:public :static :final) 12323)
  (:field "EGL_RED_SIZE" "I" (:public :static :final) 12324)
  (:field "EGL_DEPTH_SIZE" "I" (:public :static :final) 12325)
  (:field "EGL_STENCIL_SIZE" "I" (:public :static :final) 12326)
  (:field "EGL_CONFIG_CAVEAT" "I" (:public :static :final) 12327)
  (:field "EGL_CONFIG_ID" "I" (:public :static :final) 12328)
  (:field "EGL_LEVEL" "I" (:public :static :final) 12329)
  (:field "EGL_MAX_PBUFFER_HEIGHT" "I" (:public :static :final) 12330)
  (:field "EGL_MAX_PBUFFER_PIXELS" "I" (:public :static :final) 12331)
  (:field "EGL_MAX_PBUFFER_WIDTH" "I" (:public :static :final) 12332)
  (:field "EGL_NATIVE_RENDERABLE" "I" (:public :static :final) 12333)
  (:field "EGL_NATIVE_VISUAL_ID" "I" (:public :static :final) 12334)
  (:field "EGL_NATIVE_VISUAL_TYPE" "I" (:public :static :final) 12335)
  (:field "EGL_SAMPLES" "I" (:public :static :final) 12337)
  (:field "EGL_SAMPLE_BUFFERS" "I" (:public :static :final) 12338)
  (:field "EGL_SURFACE_TYPE" "I" (:public :static :final) 12339)
  (:field "EGL_TRANSPARENT_TYPE" "I" (:public :static :final) 12340)
  (:field "EGL_TRANSPARENT_BLUE_VALUE" "I" (:public :static :final) 12341)
  (:field "EGL_TRANSPARENT_GREEN_VALUE" "I" (:public :static :final) 12342)
  (:field "EGL_TRANSPARENT_RED_VALUE" "I" (:public :static :final) 12343)
  (:field "EGL_NONE" "I" (:public :static :final) 12344)
  (:field "EGL_LUMINANCE_SIZE" "I" (:public :static :final) 12349)
  (:field "EGL_ALPHA_MASK_SIZE" "I" (:public :static :final) 12350)
  (:field "EGL_COLOR_BUFFER_TYPE" "I" (:public :static :final) 12351)
  (:field "EGL_RENDERABLE_TYPE" "I" (:public :static :final) 12352)
  (:field "EGL_SLOW_CONFIG" "I" (:public :static :final) 12368)
  (:field "EGL_NON_CONFORMANT_CONFIG" "I" (:public :static :final) 12369)
  (:field "EGL_TRANSPARENT_RGB" "I" (:public :static :final) 12370)
  (:field "EGL_RGB_BUFFER" "I" (:public :static :final) 12430)
  (:field "EGL_LUMINANCE_BUFFER" "I" (:public :static :final) 12431)
  (:field "EGL_VENDOR" "I" (:public :static :final) 12371)
  (:field "EGL_VERSION" "I" (:public :static :final) 12372)
  (:field "EGL_EXTENSIONS" "I" (:public :static :final) 12373)
  (:field "EGL_HEIGHT" "I" (:public :static :final) 12374)
  (:field "EGL_WIDTH" "I" (:public :static :final) 12375)
  (:field "EGL_LARGEST_PBUFFER" "I" (:public :static :final) 12376)
  (:field "EGL_RENDER_BUFFER" "I" (:public :static :final) 12422)
  (:field "EGL_COLORSPACE" "I" (:public :static :final) 12423)
  (:field "EGL_ALPHA_FORMAT" "I" (:public :static :final) 12424)
  (:field "EGL_HORIZONTAL_RESOLUTION" "I" (:public :static :final) 12432)
  (:field "EGL_VERTICAL_RESOLUTION" "I" (:public :static :final) 12433)
  (:field "EGL_PIXEL_ASPECT_RATIO" "I" (:public :static :final) 12434)
  (:field "EGL_SINGLE_BUFFER" "I" (:public :static :final) 12421)
  (:field "EGL_CORE_NATIVE_ENGINE" "I" (:public :static :final) 12379)
  (:field "EGL_DRAW" "I" (:public :static :final) 12377)
  (:field "EGL_READ" "I" (:public :static :final) 12378)
  (:field "EGL_DONT_CARE" "I" (:public :static :final) -1)
  (:field "EGL_PBUFFER_BIT" "I" (:public :static :final) 1)
  (:field "EGL_PIXMAP_BIT" "I" (:public :static :final) 2)
  (:field "EGL_WINDOW_BIT" "I" (:public :static :final) 4)
  (:field "EGL_FALSE" "I" (:public :static :final) 0)
  (:field "EGL_TRUE" "I" (:public :static :final) 1)
  (:field "EGL_DEFAULT_DISPLAY" "I" (:public :static :final) 0)
  (:field "EGL_CONTEXT_LOST" "I" (:public :static :final) 12302)
  (:field "EGL_BIND_TO_TEXTURE_RGB" "I" (:public :static :final) 12345)
  (:field "EGL_BIND_TO_TEXTURE_RGBA" "I" (:public :static :final) 12346)
  (:field "EGL_MIN_SWAP_INTERVAL" "I" (:public :static :final) 12347)
  (:field "EGL_MAX_SWAP_INTERVAL" "I" (:public :static :final) 12348)
  (:field "EGL_MATCH_NATIVE_PIXMAP" "I" (:public :static :final) 12353)
  (:field "EGL_CONFORMANT" "I" (:public :static :final) 12354)
  (:field "EGL_CLIENT_APIS" "I" (:public :static :final) 12429)
  (:field "EGL_TEXTURE_FORMAT" "I" (:public :static :final) 12416)
  (:field "EGL_TEXTURE_TARGET" "I" (:public :static :final) 12417)
  (:field "EGL_MIPMAP_TEXTURE" "I" (:public :static :final) 12418)
  (:field "EGL_MIPMAP_LEVEL" "I" (:public :static :final) 12419)
  (:field "EGL_BACK_BUFFER" "I" (:public :static :final) 12420)
  (:field "EGL_VG_COLORSPACE" "I" (:public :static :final) 12423)
  (:field "EGL_VG_ALPHA_FORMAT" "I" (:public :static :final) 12424)
  (:field "EGL_SWAP_BEHAVIOR" "I" (:public :static :final) 12435)
  (:field "EGL_MULTISAMPLE_RESOLVE" "I" (:public :static :final) 12441)
  (:field "EGL_CONTEXT_CLIENT_TYPE" "I" (:public :static :final) 12439)
  (:field "EGL_CONTEXT_CLIENT_VERSION" "I" (:public :static :final) 12440)
  (:field "EGL_NO_TEXTURE" "I" (:public :static :final) 12380)
  (:field "EGL_TEXTURE_RGB" "I" (:public :static :final) 12381)
  (:field "EGL_TEXTURE_RGBA" "I" (:public :static :final) 12382)
  (:field "EGL_TEXTURE_2D" "I" (:public :static :final) 12383)
  (:field "EGL_VG_COLORSPACE_sRGB" "I" (:public :static :final) 12425)
  (:field "EGL_VG_COLORSPACE_LINEAR" "I" (:public :static :final) 12426)
  (:field "EGL_VG_ALPHA_FORMAT_NONPRE" "I" (:public :static :final) 12427)
  (:field "EGL_VG_ALPHA_FORMAT_PRE" "I" (:public :static :final) 12428)
  (:field "EGL_DISPLAY_SCALING" "I" (:public :static :final) 10000)
  (:field "EGL_BUFFER_PRESERVED" "I" (:public :static :final) 12436)
  (:field "EGL_BUFFER_DESTROYED" "I" (:public :static :final) 12437)
  (:field "EGL_OPENVG_IMAGE" "I" (:public :static :final) 12438)
  (:field "EGL_MULTISAMPLE_RESOLVE_DEFAULT" "I" (:public :static :final) 12442)
  (:field "EGL_MULTISAMPLE_RESOLVE_BOX" "I" (:public :static :final) 12443)
  (:field "EGL_OPENGL_ES_API" "I" (:public :static :final) 12448)
  (:field "EGL_OPENVG_API" "I" (:public :static :final) 12449)
  (:field "EGL_OPENGL_API" "I" (:public :static :final) 12450)
  (:field "EGL_VG_COLORSPACE_LINEAR_BIT" "I" (:public :static :final) 32)
  (:field "EGL_VG_ALPHA_FORMAT_PRE_BIT" "I" (:public :static :final) 64)
  (:field "EGL_MULTISAMPLE_RESOLVE_BOX_BIT" "I" (:public :static :final) 512)
  (:field "EGL_SWAP_BEHAVIOR_PRESERVED_BIT" "I" (:public :static :final) 1024)
  (:field "EGL_OPENGL_ES_BIT" "I" (:public :static :final) 1)
  (:field "EGL_OPENVG_BIT" "I" (:public :static :final) 2)
  (:field "EGL_OPENGL_ES2_BIT" "I" (:public :static :final) 4)
  (:field "EGL_OPENGL_BIT" "I" (:public :static :final) 8)
  (:field "EGL_UNKNOWN" "I" (:public :static :final) -1)
  (:field "EGL_NO_DISPLAY" "Landroid/opengl/EGLDisplay;" (:public :static :final))
  (:field "EGL_NO_CONTEXT" "Landroid/opengl/EGLContext;" (:public :static :final))
  (:field "EGL_NO_SURFACE" "Landroid/opengl/EGLSurface;" (:public :static :final))
  (:field "objects" "Ljava/util/HashMap;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "object"
      "(JLjava/util/function/LongFunction;Landroid/opengl/EGLObjectHandle;)Landroid/opengl/EGLObjectHandle;"
      (h make none) (:private :static :synchronized)
    (when (dex-if-eqz (dex-cmp-long h (dex-int-to-long 0))) (java-return none))
    (java-return (dex-check-cast "Landroid/opengl/EGLObjectHandle;"
                   (dex-invoke-virtual (dex-sget-object :self "objects" "Ljava/util/HashMap;")
                     "Ljava/util/HashMap;" "computeIfAbsent"
                     "(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;"
                     (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" h)
                     (dex-invoke-custom "Ljava/util/function/Function;" "apply"
                       "(Ljava/lang/Object;)Ljava/lang/Object;"
                       (:invoke-interface "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;")
                       make)))))
  (:method "forget" "(J)V" (h) (:private :static :synchronized)
    (dex-check-cast "Landroid/opengl/EGLObjectHandle;"
      (dex-invoke-virtual (dex-sget-object :self "objects" "Ljava/util/HashMap;") "Ljava/util/HashMap;"
        "remove" "(Ljava/lang/Object;)Ljava/lang/Object;"
        (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" h))))
  (:method "h" "(Landroid/opengl/EGLObjectHandle;)J" (o) (:private :static)
    (java-return (if (dex-if-nez o)
                   (dex-invoke-virtual o "Landroid/opengl/EGLObjectHandle;" "getNativeHandle" "()J")
                   (dex-int-to-long 0))))
  (:method "window" "([II)[I" (array offset) (:private :static)
    (when (dex-if-eqz array) (java-return 0))
    (when (or (dex-if-ltz offset) (dex-if-gt offset (dex-array-length array)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "offset < 0 || offset > length"))))
    (java-return (if (dex-if-eqz offset)
                   array
                   (dex-invoke-static "Ljava/util/Arrays;" "copyOfRange" "([III)[I" array offset
                     (dex-array-length array)))))
  (:method "eglGetError" "()I" () (:public :static)
    (java-return (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeError" "()I")))
  (:method "eglGetDisplay" "(I)Landroid/opengl/EGLDisplay;" (display_id) (:public :static)
    (java-return (dex-check-cast "Landroid/opengl/EGLDisplay;"
                   (dex-invoke-static :self "object"
                     "(JLjava/util/function/LongFunction;Landroid/opengl/EGLObjectHandle;)Landroid/opengl/EGLObjectHandle;"
                     (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeDisplay" "()J")
                     (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                       (:new-instance "Landroid/opengl/EGLDisplay;" "<init>" "(J)V"))
                     (dex-sget-object :self "EGL_NO_DISPLAY" "Landroid/opengl/EGLDisplay;")))))
  (:method "eglGetDisplay" "(J)Landroid/opengl/EGLDisplay;" (display_id) (:public :static)
    (java-return (dex-invoke-static :self "eglGetDisplay" "(I)Landroid/opengl/EGLDisplay;"
                   (dex-long-to-int display_id))))
  (:method "eglInitialize" "(Landroid/opengl/EGLDisplay;[II[II)Z" (dpy major major-offset minor minor-offset)
      (:public :static)
    (let ((version (dex-new-array "[I" 2)))
      (when (not (dex-if-nez (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeInitialize" "(J[I)Z"
                               (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy) version)))
        (java-return 0))
      (when (dex-if-nez major)
        (let* ((%array-1 major) (%index-2 major-offset)) (dex-aput %array-1 %index-2 (dex-aget version 0))))
      (when (dex-if-nez minor)
        (let* ((%array-3 minor) (%index-4 minor-offset)) (dex-aput %array-3 %index-4 (dex-aget version 1))))
      (java-return 1)))
  (:method "eglTerminate" "(Landroid/opengl/EGLDisplay;)Z" (dpy) (:public :static)
    (java-return (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeTerminate" "(J)Z"
                   (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy))))
  (:method "eglQueryString" "(Landroid/opengl/EGLDisplay;I)Ljava/lang/String;" (dpy name) (:public :static)
    (java-return (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeQueryString" "(JI)Ljava/lang/String;"
                   (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy) name)))
  (:method "eglGetConfigs" "(Landroid/opengl/EGLDisplay;[Landroid/opengl/EGLConfig;II[II)Z"
      (dpy configs configs-offset config_size num_config num_config-offset) (:public :static)
    (java-return (dex-invoke-static :self "eglChooseConfig"
                   "(Landroid/opengl/EGLDisplay;[II[Landroid/opengl/EGLConfig;II[II)Z" dpy
                   (java-array "[I" (dex-sget :self "EGL_NONE" "I")) 0 configs configs-offset config_size
                   num_config num_config-offset)))
  (:method "eglChooseConfig" "(Landroid/opengl/EGLDisplay;[II[Landroid/opengl/EGLConfig;II[II)Z"
      (dpy attrib_list attrib_list-offset configs configs-offset config_size num_config num_config-offset)
      (:public :static)
    (when (or
            (dex-if-eqz num_config)
            (and
              (dex-if-nez configs)
              (dex-if-lt (dex-sub-int (dex-array-length configs) configs-offset) config_size)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "()V")))
    (let ((found (dex-new-array "[J" (if (dex-if-nez configs) config_size 0))))
      (let ((n (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeChooseConfig" "(J[I[J)I"
                 (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                 (dex-invoke-static :self "window" "([II)[I" attrib_list attrib_list-offset)
                 (if (dex-if-nez configs) found 0))))
        (when (dex-if-ltz n) (java-return 0))
        (let* ((%array-1 num_config) (%index-2 num_config-offset))
          (dex-aput %array-1 %index-2
            (if (dex-if-nez configs) (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" n config_size) n)))
        (let* ((i 0))
          (java-loop ((and
                        (dex-if-nez configs)
                        (dex-if-lt i (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" n config_size)))
                      (setq i (dex-add-int i 1)))
            (let* ((%array-5 configs) (%index-6 (dex-add-int configs-offset i)))
              (dex-aput-object %array-5 %index-6
                (dex-check-cast "Landroid/opengl/EGLConfig;"
                  (dex-invoke-static :self "object"
                    "(JLjava/util/function/LongFunction;Landroid/opengl/EGLObjectHandle;)Landroid/opengl/EGLObjectHandle;"
                    (dex-aget-wide found i)
                    (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                      (:new-instance "Landroid/opengl/EGLConfig;" "<init>" "(J)V")) 0))))))
        (java-return 1))))
  (:method "eglGetConfigAttrib" "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLConfig;I[II)Z"
      (dpy config attribute value offset) (:public :static)
    (let ((v (dex-new-array "[I" 1)))
      (when (not (dex-if-nez (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeConfigAttrib" "(JJI[I)Z"
                               (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                               (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" config)
                               attribute v)))
        (java-return 0))
      (let* ((%array-1 value) (%index-2 offset)) (dex-aput %array-1 %index-2 (dex-aget v 0)))
      (java-return 1)))
  (:method "eglCreateWindowSurface"
      "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLConfig;Ljava/lang/Object;[II)Landroid/opengl/EGLSurface;"
      (dpy config win attrib_list offset) (:public :static)
    :form
    (let ((holder 0) (surface 0) (view 0))
      (block method
        (let ((s 0))
          (if (java-instance holder "Landroid/view/SurfaceHolder;" win)
            (setq s (dex-invoke-interface holder "Landroid/view/SurfaceHolder;" "getSurface"
                      "()Landroid/view/Surface;"))
            (if (java-instance surface "Landroid/view/Surface;" win)
              (setq s surface)
              (when (java-instance view "Landroid/view/SurfaceView;" win)
                (setq s (dex-invoke-interface
                          (dex-invoke-virtual view "Landroid/view/SurfaceView;" "getHolder"
                            "()Landroid/view/SurfaceHolder;") "Landroid/view/SurfaceHolder;" "getSurface"
                          "()Landroid/view/Surface;")))))
          (when (or
                  (dex-if-eqz s)
                  (not (dex-if-nez (dex-invoke-virtual s "Landroid/view/Surface;" "isWindow" "()Z"))))
            (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                         (dex-const-string
                           "Make sure the SurfaceView or associated SurfaceHolder has a valid Surface"))))
          (java-return (dex-check-cast "Landroid/opengl/EGLSurface;"
                         (dex-invoke-static :self "object"
                           "(JLjava/util/function/LongFunction;Landroid/opengl/EGLObjectHandle;)Landroid/opengl/EGLObjectHandle;"
                           (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeCreateWindowSurface"
                             "(JJII[I)J"
                             (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                             (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" config)
                             (dex-invoke-virtual s "Landroid/view/Surface;" "width" "()I")
                             (dex-invoke-virtual s "Landroid/view/Surface;" "height" "()I")
                             (dex-invoke-static :self "window" "([II)[I" attrib_list offset))
                           (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply"
                             "(J)Ljava/lang/Object;"
                             (:new-instance "Landroid/opengl/EGLSurface;" "<init>" "(J)V"))
                           (dex-sget-object :self "EGL_NO_SURFACE" "Landroid/opengl/EGLSurface;"))))))))
  (:method "eglCreatePbufferSurface"
      "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLConfig;[II)Landroid/opengl/EGLSurface;"
      (dpy config attrib_list offset) (:public :static)
    (java-return (dex-check-cast "Landroid/opengl/EGLSurface;"
                   (dex-invoke-static :self "object"
                     "(JLjava/util/function/LongFunction;Landroid/opengl/EGLObjectHandle;)Landroid/opengl/EGLObjectHandle;"
                     (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeCreatePbufferSurface" "(JJ[I)J"
                       (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                       (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" config)
                       (dex-invoke-static :self "window" "([II)[I" attrib_list offset))
                     (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                       (:new-instance "Landroid/opengl/EGLSurface;" "<init>" "(J)V"))
                     (dex-sget-object :self "EGL_NO_SURFACE" "Landroid/opengl/EGLSurface;")))))
  (:method "eglCreatePixmapSurface"
      "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLConfig;I[II)Landroid/opengl/EGLSurface;"
      (dpy config pixmap attrib_list offset) (:public :static)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "eglCreatePixmapSurface"))))
  (:method "eglDestroySurface" "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLSurface;)Z" (dpy surface)
      (:public :static)
    (let ((ok (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeDestroySurface" "(JJ)Z"
                (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" surface))))
      (when (dex-if-nez ok)
        (dex-invoke-static :self "forget" "(J)V"
          (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" surface)))
      (java-return ok)))
  (:method "eglQuerySurface" "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLSurface;I[II)Z"
      (dpy surface attribute value offset) (:public :static)
    (let ((v (dex-new-array "[I" 1)))
      (when (not (dex-if-nez (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeQuerySurface" "(JJI[I)Z"
                               (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                               (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" surface)
                               attribute v)))
        (java-return 0))
      (let* ((%array-1 value) (%index-2 offset)) (dex-aput %array-1 %index-2 (dex-aget v 0)))
      (java-return 1)))
  (:method "eglCreateContext"
      "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLConfig;Landroid/opengl/EGLContext;[II)Landroid/opengl/EGLContext;"
      (dpy config share_context attrib_list offset) (:public :static)
    (java-return (dex-check-cast "Landroid/opengl/EGLContext;"
                   (dex-invoke-static :self "object"
                     "(JLjava/util/function/LongFunction;Landroid/opengl/EGLObjectHandle;)Landroid/opengl/EGLObjectHandle;"
                     (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeCreateContext" "(JJJ[I)J"
                       (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                       (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" config)
                       (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" share_context)
                       (dex-invoke-static :self "window" "([II)[I" attrib_list offset))
                     (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                       (:new-instance "Landroid/opengl/EGLContext;" "<init>" "(J)V"))
                     (dex-sget-object :self "EGL_NO_CONTEXT" "Landroid/opengl/EGLContext;")))))
  (:method "eglDestroyContext" "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLContext;)Z" (dpy ctx)
      (:public :static)
    (let ((ok (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeDestroyContext" "(JJ)Z"
                (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" ctx))))
      (when (dex-if-nez ok)
        (dex-invoke-static :self "forget" "(J)V"
          (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" ctx)))
      (java-return ok)))
  (:method "eglQueryContext" "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLContext;I[II)Z"
      (dpy ctx attribute value offset) (:public :static)
    (let ((v (dex-new-array "[I" 1)))
      (when (not (dex-if-nez (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeQueryContext" "(JJI[I)Z"
                               (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                               (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" ctx)
                               attribute v)))
        (java-return 0))
      (let* ((%array-1 value) (%index-2 offset)) (dex-aput %array-1 %index-2 (dex-aget v 0)))
      (java-return 1)))
  (:method "eglMakeCurrent"
      "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLSurface;Landroid/opengl/EGLSurface;Landroid/opengl/EGLContext;)Z"
      (dpy draw read ctx) (:public :static)
    (java-return (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeMakeCurrent" "(JJJJ)Z"
                   (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                   (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" draw)
                   (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" read)
                   (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" ctx))))
  (:method "eglGetCurrentContext" "()Landroid/opengl/EGLContext;" () (:public :static)
    (java-return (dex-check-cast "Landroid/opengl/EGLContext;"
                   (dex-invoke-static :self "object"
                     "(JLjava/util/function/LongFunction;Landroid/opengl/EGLObjectHandle;)Landroid/opengl/EGLObjectHandle;"
                     (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeCurrent" "(I)J" 0)
                     (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                       (:new-instance "Landroid/opengl/EGLContext;" "<init>" "(J)V"))
                     (dex-sget-object :self "EGL_NO_CONTEXT" "Landroid/opengl/EGLContext;")))))
  (:method "eglGetCurrentDisplay" "()Landroid/opengl/EGLDisplay;" () (:public :static)
    (java-return (dex-check-cast "Landroid/opengl/EGLDisplay;"
                   (dex-invoke-static :self "object"
                     "(JLjava/util/function/LongFunction;Landroid/opengl/EGLObjectHandle;)Landroid/opengl/EGLObjectHandle;"
                     (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeCurrent" "(I)J" 1)
                     (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                       (:new-instance "Landroid/opengl/EGLDisplay;" "<init>" "(J)V"))
                     (dex-sget-object :self "EGL_NO_DISPLAY" "Landroid/opengl/EGLDisplay;")))))
  (:method "eglGetCurrentSurface" "(I)Landroid/opengl/EGLSurface;" (readdraw) (:public :static)
    (java-return (dex-check-cast "Landroid/opengl/EGLSurface;"
                   (dex-invoke-static :self "object"
                     "(JLjava/util/function/LongFunction;Landroid/opengl/EGLObjectHandle;)Landroid/opengl/EGLObjectHandle;"
                     (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeCurrent" "(I)J"
                       (if (dex-if-eq readdraw (dex-sget :self "EGL_READ" "I")) 3 2))
                     (dex-invoke-custom "Ljava/util/function/LongFunction;" "apply" "(J)Ljava/lang/Object;"
                       (:new-instance "Landroid/opengl/EGLSurface;" "<init>" "(J)V"))
                     (dex-sget-object :self "EGL_NO_SURFACE" "Landroid/opengl/EGLSurface;")))))
  (:method "eglSwapBuffers" "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLSurface;)Z" (dpy surface)
      (:public :static)
    (java-return (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeSwapBuffers" "(JJ)Z"
                   (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" dpy)
                   (dex-invoke-static :self "h" "(Landroid/opengl/EGLObjectHandle;)J" surface))))
  (:method "eglBindAPI" "(I)Z" (api) (:public :static)
    (java-return (b2i (dex-if-eq api (dex-sget :self "EGL_OPENGL_ES_API" "I")))))
  (:method "eglQueryAPI" "()I" () (:public :static) (java-return (dex-sget :self "EGL_OPENGL_ES_API" "I")))
  (:method "eglReleaseThread" "()Z" () (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeMakeCurrent" "(JJJJ)Z"
      (dex-invoke-static "Lsnx/android/opengl/Egl10;" "nativeCurrent" "(I)J" 1) (dex-int-to-long 0)
      (dex-int-to-long 0) (dex-int-to-long 0))
    (java-return 1))
  (:method "eglSwapInterval" "(Landroid/opengl/EGLDisplay;I)Z" (dpy interval) (:public :static)
    (java-return 1))
  (:method "eglWaitClient" "()Z" () (:public :static) (java-return 1))
  (:method "eglWaitGL" "()Z" () (:public :static) (java-return 1))
  (:method "eglWaitNative" "(I)Z" (engine) (:public :static) (java-return 1))
  (:method "eglSurfaceAttrib" "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLSurface;II)Z"
      (dpy surface attribute value) (:public :static)
    (java-return 1))
  (:method "eglBindTexImage" "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLSurface;I)Z" (dpy surface buffer)
      (:public :static)
    (java-return 0))
  (:method "eglReleaseTexImage" "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLSurface;I)Z"
      (dpy surface buffer) (:public :static)
    (java-return 0))
  (:method "eglCopyBuffers" "(Landroid/opengl/EGLDisplay;Landroid/opengl/EGLSurface;I)Z" (dpy surface target)
      (:public :static)
    (java-return 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "EGL_NO_DISPLAY" "Landroid/opengl/EGLDisplay;"
      (java-new "Landroid/opengl/EGLDisplay;" "(J)V" (dex-int-to-long 0)))
    (dex-sput-object :self "EGL_NO_CONTEXT" "Landroid/opengl/EGLContext;"
      (java-new "Landroid/opengl/EGLContext;" "(J)V" (dex-int-to-long 0)))
    (dex-sput-object :self "EGL_NO_SURFACE" "Landroid/opengl/EGLSurface;"
      (java-new "Landroid/opengl/EGLSurface;" "(J)V" (dex-int-to-long 0)))
    (dex-sput-object :self "objects" "Ljava/util/HashMap;" (java-new "Ljava/util/HashMap;" "()V"))))
(java-class "Landroid/opengl/EGLConfig;"
  (:super "Landroid/opengl/EGLObjectHandle;" :access (:public) :source "android/opengl/EGLConfig.java")
  (:method "<init>" "(J)V" (handle) (:constructor)
    (dex-invoke-direct this "Landroid/opengl/EGLObjectHandle;" "<init>" "(J)V" handle))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((e 0))
      (block method
        (java-return (b2i (and
                            (java-instance e :self o)
                            (dex-if-eqz (dex-cmp-long (dex-invoke-virtual e :self "getNativeHandle" "()J")
                                          (dex-invoke-virtual this :self "getNativeHandle" "()J"))))))))))
(java-class "Landroid/opengl/EGLContext;"
  (:super "Landroid/opengl/EGLObjectHandle;" :access (:public) :source "android/opengl/EGLContext.java")
  (:method "<init>" "(J)V" (handle) (:constructor)
    (dex-invoke-direct this "Landroid/opengl/EGLObjectHandle;" "<init>" "(J)V" handle))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((e 0))
      (block method
        (java-return (b2i (and
                            (java-instance e :self o)
                            (dex-if-eqz (dex-cmp-long (dex-invoke-virtual e :self "getNativeHandle" "()J")
                                          (dex-invoke-virtual this :self "getNativeHandle" "()J"))))))))))
(java-class "Landroid/opengl/EGLDisplay;"
  (:super "Landroid/opengl/EGLObjectHandle;" :access (:public) :source "android/opengl/EGLDisplay.java")
  (:method "<init>" "(J)V" (handle) (:constructor)
    (dex-invoke-direct this "Landroid/opengl/EGLObjectHandle;" "<init>" "(J)V" handle))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((e 0))
      (block method
        (java-return (b2i (and
                            (java-instance e :self o)
                            (dex-if-eqz (dex-cmp-long (dex-invoke-virtual e :self "getNativeHandle" "()J")
                                          (dex-invoke-virtual this :self "getNativeHandle" "()J"))))))))))
(java-class "Landroid/opengl/EGLObjectHandle;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/opengl/EGLObjectHandle.java")
  (:field "handle" "J" (:private :final))
  (:method "<init>" "(J)V" (handle) (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handle" "J" handle))
  (:method "<init>" "(I)V" (handle) (:protected :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "handle" "J" (dex-int-to-long handle)))
  (:method "getHandle" "()I" () (:public) (java-return (dex-long-to-int (java-field "handle" "J"))))
  (:method "getNativeHandle" "()J" () (:public) (java-return (java-field "handle" "J")))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/lang/Long;" "hashCode" "(J)I" (java-field "handle" "J")))))
(java-class "Landroid/opengl/EGLSurface;"
  (:super "Landroid/opengl/EGLObjectHandle;" :access (:public) :source "android/opengl/EGLSurface.java")
  (:method "<init>" "(J)V" (handle) (:constructor)
    (dex-invoke-direct this "Landroid/opengl/EGLObjectHandle;" "<init>" "(J)V" handle))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((e 0))
      (block method
        (java-return (b2i (and
                            (java-instance e :self o)
                            (dex-if-eqz (dex-cmp-long (dex-invoke-virtual e :self "getNativeHandle" "()J")
                                          (dex-invoke-virtual this :self "getNativeHandle" "()J"))))))))))
(java-class "Landroid/opengl/GLES20;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/opengl/GLES20.java")
  (:field "NO_INTS" "[J" (:private :static :final))
  (:field "NO_FLOATS" "[F" (:private :static :final))
  (:field "GL_GLES_PROTOTYPES" "I" (:public :static :final) 1)
  (:field "GL_DEPTH_BUFFER_BIT" "I" (:public :static :final) 256)
  (:field "GL_STENCIL_BUFFER_BIT" "I" (:public :static :final) 1024)
  (:field "GL_COLOR_BUFFER_BIT" "I" (:public :static :final) 16384)
  (:field "GL_FALSE" "I" (:public :static :final) 0)
  (:field "GL_TRUE" "I" (:public :static :final) 1)
  (:field "GL_POINTS" "I" (:public :static :final) 0)
  (:field "GL_LINES" "I" (:public :static :final) 1)
  (:field "GL_LINE_LOOP" "I" (:public :static :final) 2)
  (:field "GL_LINE_STRIP" "I" (:public :static :final) 3)
  (:field "GL_TRIANGLES" "I" (:public :static :final) 4)
  (:field "GL_TRIANGLE_STRIP" "I" (:public :static :final) 5)
  (:field "GL_TRIANGLE_FAN" "I" (:public :static :final) 6)
  (:field "GL_ZERO" "I" (:public :static :final) 0)
  (:field "GL_ONE" "I" (:public :static :final) 1)
  (:field "GL_SRC_COLOR" "I" (:public :static :final) 768)
  (:field "GL_ONE_MINUS_SRC_COLOR" "I" (:public :static :final) 769)
  (:field "GL_SRC_ALPHA" "I" (:public :static :final) 770)
  (:field "GL_ONE_MINUS_SRC_ALPHA" "I" (:public :static :final) 771)
  (:field "GL_DST_ALPHA" "I" (:public :static :final) 772)
  (:field "GL_ONE_MINUS_DST_ALPHA" "I" (:public :static :final) 773)
  (:field "GL_DST_COLOR" "I" (:public :static :final) 774)
  (:field "GL_ONE_MINUS_DST_COLOR" "I" (:public :static :final) 775)
  (:field "GL_SRC_ALPHA_SATURATE" "I" (:public :static :final) 776)
  (:field "GL_FUNC_ADD" "I" (:public :static :final) 32774)
  (:field "GL_BLEND_EQUATION" "I" (:public :static :final) 32777)
  (:field "GL_BLEND_EQUATION_RGB" "I" (:public :static :final) 32777)
  (:field "GL_BLEND_EQUATION_ALPHA" "I" (:public :static :final) 34877)
  (:field "GL_FUNC_SUBTRACT" "I" (:public :static :final) 32778)
  (:field "GL_FUNC_REVERSE_SUBTRACT" "I" (:public :static :final) 32779)
  (:field "GL_BLEND_DST_RGB" "I" (:public :static :final) 32968)
  (:field "GL_BLEND_SRC_RGB" "I" (:public :static :final) 32969)
  (:field "GL_BLEND_DST_ALPHA" "I" (:public :static :final) 32970)
  (:field "GL_BLEND_SRC_ALPHA" "I" (:public :static :final) 32971)
  (:field "GL_CONSTANT_COLOR" "I" (:public :static :final) 32769)
  (:field "GL_ONE_MINUS_CONSTANT_COLOR" "I" (:public :static :final) 32770)
  (:field "GL_CONSTANT_ALPHA" "I" (:public :static :final) 32771)
  (:field "GL_ONE_MINUS_CONSTANT_ALPHA" "I" (:public :static :final) 32772)
  (:field "GL_BLEND_COLOR" "I" (:public :static :final) 32773)
  (:field "GL_ARRAY_BUFFER" "I" (:public :static :final) 34962)
  (:field "GL_ELEMENT_ARRAY_BUFFER" "I" (:public :static :final) 34963)
  (:field "GL_ARRAY_BUFFER_BINDING" "I" (:public :static :final) 34964)
  (:field "GL_ELEMENT_ARRAY_BUFFER_BINDING" "I" (:public :static :final) 34965)
  (:field "GL_STREAM_DRAW" "I" (:public :static :final) 35040)
  (:field "GL_STATIC_DRAW" "I" (:public :static :final) 35044)
  (:field "GL_DYNAMIC_DRAW" "I" (:public :static :final) 35048)
  (:field "GL_BUFFER_SIZE" "I" (:public :static :final) 34660)
  (:field "GL_BUFFER_USAGE" "I" (:public :static :final) 34661)
  (:field "GL_CURRENT_VERTEX_ATTRIB" "I" (:public :static :final) 34342)
  (:field "GL_FRONT" "I" (:public :static :final) 1028)
  (:field "GL_BACK" "I" (:public :static :final) 1029)
  (:field "GL_FRONT_AND_BACK" "I" (:public :static :final) 1032)
  (:field "GL_TEXTURE_2D" "I" (:public :static :final) 3553)
  (:field "GL_CULL_FACE" "I" (:public :static :final) 2884)
  (:field "GL_BLEND" "I" (:public :static :final) 3042)
  (:field "GL_DITHER" "I" (:public :static :final) 3024)
  (:field "GL_STENCIL_TEST" "I" (:public :static :final) 2960)
  (:field "GL_DEPTH_TEST" "I" (:public :static :final) 2929)
  (:field "GL_SCISSOR_TEST" "I" (:public :static :final) 3089)
  (:field "GL_POLYGON_OFFSET_FILL" "I" (:public :static :final) 32823)
  (:field "GL_SAMPLE_ALPHA_TO_COVERAGE" "I" (:public :static :final) 32926)
  (:field "GL_SAMPLE_COVERAGE" "I" (:public :static :final) 32928)
  (:field "GL_NO_ERROR" "I" (:public :static :final) 0)
  (:field "GL_INVALID_ENUM" "I" (:public :static :final) 1280)
  (:field "GL_INVALID_VALUE" "I" (:public :static :final) 1281)
  (:field "GL_INVALID_OPERATION" "I" (:public :static :final) 1282)
  (:field "GL_OUT_OF_MEMORY" "I" (:public :static :final) 1285)
  (:field "GL_CW" "I" (:public :static :final) 2304)
  (:field "GL_CCW" "I" (:public :static :final) 2305)
  (:field "GL_LINE_WIDTH" "I" (:public :static :final) 2849)
  (:field "GL_ALIASED_POINT_SIZE_RANGE" "I" (:public :static :final) 33901)
  (:field "GL_ALIASED_LINE_WIDTH_RANGE" "I" (:public :static :final) 33902)
  (:field "GL_CULL_FACE_MODE" "I" (:public :static :final) 2885)
  (:field "GL_FRONT_FACE" "I" (:public :static :final) 2886)
  (:field "GL_DEPTH_RANGE" "I" (:public :static :final) 2928)
  (:field "GL_DEPTH_WRITEMASK" "I" (:public :static :final) 2930)
  (:field "GL_DEPTH_CLEAR_VALUE" "I" (:public :static :final) 2931)
  (:field "GL_DEPTH_FUNC" "I" (:public :static :final) 2932)
  (:field "GL_STENCIL_CLEAR_VALUE" "I" (:public :static :final) 2961)
  (:field "GL_STENCIL_FUNC" "I" (:public :static :final) 2962)
  (:field "GL_STENCIL_FAIL" "I" (:public :static :final) 2964)
  (:field "GL_STENCIL_PASS_DEPTH_FAIL" "I" (:public :static :final) 2965)
  (:field "GL_STENCIL_PASS_DEPTH_PASS" "I" (:public :static :final) 2966)
  (:field "GL_STENCIL_REF" "I" (:public :static :final) 2967)
  (:field "GL_STENCIL_VALUE_MASK" "I" (:public :static :final) 2963)
  (:field "GL_STENCIL_WRITEMASK" "I" (:public :static :final) 2968)
  (:field "GL_STENCIL_BACK_FUNC" "I" (:public :static :final) 34816)
  (:field "GL_STENCIL_BACK_FAIL" "I" (:public :static :final) 34817)
  (:field "GL_STENCIL_BACK_PASS_DEPTH_FAIL" "I" (:public :static :final) 34818)
  (:field "GL_STENCIL_BACK_PASS_DEPTH_PASS" "I" (:public :static :final) 34819)
  (:field "GL_STENCIL_BACK_REF" "I" (:public :static :final) 36003)
  (:field "GL_STENCIL_BACK_VALUE_MASK" "I" (:public :static :final) 36004)
  (:field "GL_STENCIL_BACK_WRITEMASK" "I" (:public :static :final) 36005)
  (:field "GL_VIEWPORT" "I" (:public :static :final) 2978)
  (:field "GL_SCISSOR_BOX" "I" (:public :static :final) 3088)
  (:field "GL_COLOR_CLEAR_VALUE" "I" (:public :static :final) 3106)
  (:field "GL_COLOR_WRITEMASK" "I" (:public :static :final) 3107)
  (:field "GL_UNPACK_ALIGNMENT" "I" (:public :static :final) 3317)
  (:field "GL_PACK_ALIGNMENT" "I" (:public :static :final) 3333)
  (:field "GL_MAX_TEXTURE_SIZE" "I" (:public :static :final) 3379)
  (:field "GL_MAX_VIEWPORT_DIMS" "I" (:public :static :final) 3386)
  (:field "GL_SUBPIXEL_BITS" "I" (:public :static :final) 3408)
  (:field "GL_RED_BITS" "I" (:public :static :final) 3410)
  (:field "GL_GREEN_BITS" "I" (:public :static :final) 3411)
  (:field "GL_BLUE_BITS" "I" (:public :static :final) 3412)
  (:field "GL_ALPHA_BITS" "I" (:public :static :final) 3413)
  (:field "GL_DEPTH_BITS" "I" (:public :static :final) 3414)
  (:field "GL_STENCIL_BITS" "I" (:public :static :final) 3415)
  (:field "GL_POLYGON_OFFSET_UNITS" "I" (:public :static :final) 10752)
  (:field "GL_POLYGON_OFFSET_FACTOR" "I" (:public :static :final) 32824)
  (:field "GL_TEXTURE_BINDING_2D" "I" (:public :static :final) 32873)
  (:field "GL_SAMPLE_BUFFERS" "I" (:public :static :final) 32936)
  (:field "GL_SAMPLES" "I" (:public :static :final) 32937)
  (:field "GL_SAMPLE_COVERAGE_VALUE" "I" (:public :static :final) 32938)
  (:field "GL_SAMPLE_COVERAGE_INVERT" "I" (:public :static :final) 32939)
  (:field "GL_NUM_COMPRESSED_TEXTURE_FORMATS" "I" (:public :static :final) 34466)
  (:field "GL_COMPRESSED_TEXTURE_FORMATS" "I" (:public :static :final) 34467)
  (:field "GL_DONT_CARE" "I" (:public :static :final) 4352)
  (:field "GL_FASTEST" "I" (:public :static :final) 4353)
  (:field "GL_NICEST" "I" (:public :static :final) 4354)
  (:field "GL_GENERATE_MIPMAP_HINT" "I" (:public :static :final) 33170)
  (:field "GL_BYTE" "I" (:public :static :final) 5120)
  (:field "GL_UNSIGNED_BYTE" "I" (:public :static :final) 5121)
  (:field "GL_SHORT" "I" (:public :static :final) 5122)
  (:field "GL_UNSIGNED_SHORT" "I" (:public :static :final) 5123)
  (:field "GL_INT" "I" (:public :static :final) 5124)
  (:field "GL_UNSIGNED_INT" "I" (:public :static :final) 5125)
  (:field "GL_FLOAT" "I" (:public :static :final) 5126)
  (:field "GL_FIXED" "I" (:public :static :final) 5132)
  (:field "GL_DEPTH_COMPONENT" "I" (:public :static :final) 6402)
  (:field "GL_ALPHA" "I" (:public :static :final) 6406)
  (:field "GL_RGB" "I" (:public :static :final) 6407)
  (:field "GL_RGBA" "I" (:public :static :final) 6408)
  (:field "GL_LUMINANCE" "I" (:public :static :final) 6409)
  (:field "GL_LUMINANCE_ALPHA" "I" (:public :static :final) 6410)
  (:field "GL_UNSIGNED_SHORT_4_4_4_4" "I" (:public :static :final) 32819)
  (:field "GL_UNSIGNED_SHORT_5_5_5_1" "I" (:public :static :final) 32820)
  (:field "GL_UNSIGNED_SHORT_5_6_5" "I" (:public :static :final) 33635)
  (:field "GL_FRAGMENT_SHADER" "I" (:public :static :final) 35632)
  (:field "GL_VERTEX_SHADER" "I" (:public :static :final) 35633)
  (:field "GL_MAX_VERTEX_ATTRIBS" "I" (:public :static :final) 34921)
  (:field "GL_MAX_VERTEX_UNIFORM_VECTORS" "I" (:public :static :final) 36347)
  (:field "GL_MAX_VARYING_VECTORS" "I" (:public :static :final) 36348)
  (:field "GL_MAX_COMBINED_TEXTURE_IMAGE_UNITS" "I" (:public :static :final) 35661)
  (:field "GL_MAX_VERTEX_TEXTURE_IMAGE_UNITS" "I" (:public :static :final) 35660)
  (:field "GL_MAX_TEXTURE_IMAGE_UNITS" "I" (:public :static :final) 34930)
  (:field "GL_MAX_FRAGMENT_UNIFORM_VECTORS" "I" (:public :static :final) 36349)
  (:field "GL_SHADER_TYPE" "I" (:public :static :final) 35663)
  (:field "GL_DELETE_STATUS" "I" (:public :static :final) 35712)
  (:field "GL_LINK_STATUS" "I" (:public :static :final) 35714)
  (:field "GL_VALIDATE_STATUS" "I" (:public :static :final) 35715)
  (:field "GL_ATTACHED_SHADERS" "I" (:public :static :final) 35717)
  (:field "GL_ACTIVE_UNIFORMS" "I" (:public :static :final) 35718)
  (:field "GL_ACTIVE_UNIFORM_MAX_LENGTH" "I" (:public :static :final) 35719)
  (:field "GL_ACTIVE_ATTRIBUTES" "I" (:public :static :final) 35721)
  (:field "GL_ACTIVE_ATTRIBUTE_MAX_LENGTH" "I" (:public :static :final) 35722)
  (:field "GL_SHADING_LANGUAGE_VERSION" "I" (:public :static :final) 35724)
  (:field "GL_CURRENT_PROGRAM" "I" (:public :static :final) 35725)
  (:field "GL_NEVER" "I" (:public :static :final) 512)
  (:field "GL_LESS" "I" (:public :static :final) 513)
  (:field "GL_EQUAL" "I" (:public :static :final) 514)
  (:field "GL_LEQUAL" "I" (:public :static :final) 515)
  (:field "GL_GREATER" "I" (:public :static :final) 516)
  (:field "GL_NOTEQUAL" "I" (:public :static :final) 517)
  (:field "GL_GEQUAL" "I" (:public :static :final) 518)
  (:field "GL_ALWAYS" "I" (:public :static :final) 519)
  (:field "GL_KEEP" "I" (:public :static :final) 7680)
  (:field "GL_REPLACE" "I" (:public :static :final) 7681)
  (:field "GL_INCR" "I" (:public :static :final) 7682)
  (:field "GL_DECR" "I" (:public :static :final) 7683)
  (:field "GL_INVERT" "I" (:public :static :final) 5386)
  (:field "GL_INCR_WRAP" "I" (:public :static :final) 34055)
  (:field "GL_DECR_WRAP" "I" (:public :static :final) 34056)
  (:field "GL_VENDOR" "I" (:public :static :final) 7936)
  (:field "GL_RENDERER" "I" (:public :static :final) 7937)
  (:field "GL_VERSION" "I" (:public :static :final) 7938)
  (:field "GL_EXTENSIONS" "I" (:public :static :final) 7939)
  (:field "GL_NEAREST" "I" (:public :static :final) 9728)
  (:field "GL_LINEAR" "I" (:public :static :final) 9729)
  (:field "GL_NEAREST_MIPMAP_NEAREST" "I" (:public :static :final) 9984)
  (:field "GL_LINEAR_MIPMAP_NEAREST" "I" (:public :static :final) 9985)
  (:field "GL_NEAREST_MIPMAP_LINEAR" "I" (:public :static :final) 9986)
  (:field "GL_LINEAR_MIPMAP_LINEAR" "I" (:public :static :final) 9987)
  (:field "GL_TEXTURE_MAG_FILTER" "I" (:public :static :final) 10240)
  (:field "GL_TEXTURE_MIN_FILTER" "I" (:public :static :final) 10241)
  (:field "GL_TEXTURE_WRAP_S" "I" (:public :static :final) 10242)
  (:field "GL_TEXTURE_WRAP_T" "I" (:public :static :final) 10243)
  (:field "GL_TEXTURE" "I" (:public :static :final) 5890)
  (:field "GL_TEXTURE_CUBE_MAP" "I" (:public :static :final) 34067)
  (:field "GL_TEXTURE_BINDING_CUBE_MAP" "I" (:public :static :final) 34068)
  (:field "GL_TEXTURE_CUBE_MAP_POSITIVE_X" "I" (:public :static :final) 34069)
  (:field "GL_TEXTURE_CUBE_MAP_NEGATIVE_X" "I" (:public :static :final) 34070)
  (:field "GL_TEXTURE_CUBE_MAP_POSITIVE_Y" "I" (:public :static :final) 34071)
  (:field "GL_TEXTURE_CUBE_MAP_NEGATIVE_Y" "I" (:public :static :final) 34072)
  (:field "GL_TEXTURE_CUBE_MAP_POSITIVE_Z" "I" (:public :static :final) 34073)
  (:field "GL_TEXTURE_CUBE_MAP_NEGATIVE_Z" "I" (:public :static :final) 34074)
  (:field "GL_MAX_CUBE_MAP_TEXTURE_SIZE" "I" (:public :static :final) 34076)
  (:field "GL_TEXTURE0" "I" (:public :static :final) 33984)
  (:field "GL_TEXTURE1" "I" (:public :static :final) 33985)
  (:field "GL_TEXTURE2" "I" (:public :static :final) 33986)
  (:field "GL_TEXTURE3" "I" (:public :static :final) 33987)
  (:field "GL_TEXTURE4" "I" (:public :static :final) 33988)
  (:field "GL_TEXTURE5" "I" (:public :static :final) 33989)
  (:field "GL_TEXTURE6" "I" (:public :static :final) 33990)
  (:field "GL_TEXTURE7" "I" (:public :static :final) 33991)
  (:field "GL_TEXTURE8" "I" (:public :static :final) 33992)
  (:field "GL_TEXTURE9" "I" (:public :static :final) 33993)
  (:field "GL_TEXTURE10" "I" (:public :static :final) 33994)
  (:field "GL_TEXTURE11" "I" (:public :static :final) 33995)
  (:field "GL_TEXTURE12" "I" (:public :static :final) 33996)
  (:field "GL_TEXTURE13" "I" (:public :static :final) 33997)
  (:field "GL_TEXTURE14" "I" (:public :static :final) 33998)
  (:field "GL_TEXTURE15" "I" (:public :static :final) 33999)
  (:field "GL_TEXTURE16" "I" (:public :static :final) 34000)
  (:field "GL_TEXTURE17" "I" (:public :static :final) 34001)
  (:field "GL_TEXTURE18" "I" (:public :static :final) 34002)
  (:field "GL_TEXTURE19" "I" (:public :static :final) 34003)
  (:field "GL_TEXTURE20" "I" (:public :static :final) 34004)
  (:field "GL_TEXTURE21" "I" (:public :static :final) 34005)
  (:field "GL_TEXTURE22" "I" (:public :static :final) 34006)
  (:field "GL_TEXTURE23" "I" (:public :static :final) 34007)
  (:field "GL_TEXTURE24" "I" (:public :static :final) 34008)
  (:field "GL_TEXTURE25" "I" (:public :static :final) 34009)
  (:field "GL_TEXTURE26" "I" (:public :static :final) 34010)
  (:field "GL_TEXTURE27" "I" (:public :static :final) 34011)
  (:field "GL_TEXTURE28" "I" (:public :static :final) 34012)
  (:field "GL_TEXTURE29" "I" (:public :static :final) 34013)
  (:field "GL_TEXTURE30" "I" (:public :static :final) 34014)
  (:field "GL_TEXTURE31" "I" (:public :static :final) 34015)
  (:field "GL_ACTIVE_TEXTURE" "I" (:public :static :final) 34016)
  (:field "GL_REPEAT" "I" (:public :static :final) 10497)
  (:field "GL_CLAMP_TO_EDGE" "I" (:public :static :final) 33071)
  (:field "GL_MIRRORED_REPEAT" "I" (:public :static :final) 33648)
  (:field "GL_FLOAT_VEC2" "I" (:public :static :final) 35664)
  (:field "GL_FLOAT_VEC3" "I" (:public :static :final) 35665)
  (:field "GL_FLOAT_VEC4" "I" (:public :static :final) 35666)
  (:field "GL_INT_VEC2" "I" (:public :static :final) 35667)
  (:field "GL_INT_VEC3" "I" (:public :static :final) 35668)
  (:field "GL_INT_VEC4" "I" (:public :static :final) 35669)
  (:field "GL_BOOL" "I" (:public :static :final) 35670)
  (:field "GL_BOOL_VEC2" "I" (:public :static :final) 35671)
  (:field "GL_BOOL_VEC3" "I" (:public :static :final) 35672)
  (:field "GL_BOOL_VEC4" "I" (:public :static :final) 35673)
  (:field "GL_FLOAT_MAT2" "I" (:public :static :final) 35674)
  (:field "GL_FLOAT_MAT3" "I" (:public :static :final) 35675)
  (:field "GL_FLOAT_MAT4" "I" (:public :static :final) 35676)
  (:field "GL_SAMPLER_2D" "I" (:public :static :final) 35678)
  (:field "GL_SAMPLER_CUBE" "I" (:public :static :final) 35680)
  (:field "GL_VERTEX_ATTRIB_ARRAY_ENABLED" "I" (:public :static :final) 34338)
  (:field "GL_VERTEX_ATTRIB_ARRAY_SIZE" "I" (:public :static :final) 34339)
  (:field "GL_VERTEX_ATTRIB_ARRAY_STRIDE" "I" (:public :static :final) 34340)
  (:field "GL_VERTEX_ATTRIB_ARRAY_TYPE" "I" (:public :static :final) 34341)
  (:field "GL_VERTEX_ATTRIB_ARRAY_NORMALIZED" "I" (:public :static :final) 34922)
  (:field "GL_VERTEX_ATTRIB_ARRAY_POINTER" "I" (:public :static :final) 34373)
  (:field "GL_VERTEX_ATTRIB_ARRAY_BUFFER_BINDING" "I" (:public :static :final) 34975)
  (:field "GL_IMPLEMENTATION_COLOR_READ_TYPE" "I" (:public :static :final) 35738)
  (:field "GL_IMPLEMENTATION_COLOR_READ_FORMAT" "I" (:public :static :final) 35739)
  (:field "GL_COMPILE_STATUS" "I" (:public :static :final) 35713)
  (:field "GL_INFO_LOG_LENGTH" "I" (:public :static :final) 35716)
  (:field "GL_SHADER_SOURCE_LENGTH" "I" (:public :static :final) 35720)
  (:field "GL_SHADER_COMPILER" "I" (:public :static :final) 36346)
  (:field "GL_SHADER_BINARY_FORMATS" "I" (:public :static :final) 36344)
  (:field "GL_NUM_SHADER_BINARY_FORMATS" "I" (:public :static :final) 36345)
  (:field "GL_LOW_FLOAT" "I" (:public :static :final) 36336)
  (:field "GL_MEDIUM_FLOAT" "I" (:public :static :final) 36337)
  (:field "GL_HIGH_FLOAT" "I" (:public :static :final) 36338)
  (:field "GL_LOW_INT" "I" (:public :static :final) 36339)
  (:field "GL_MEDIUM_INT" "I" (:public :static :final) 36340)
  (:field "GL_HIGH_INT" "I" (:public :static :final) 36341)
  (:field "GL_FRAMEBUFFER" "I" (:public :static :final) 36160)
  (:field "GL_RENDERBUFFER" "I" (:public :static :final) 36161)
  (:field "GL_RGBA4" "I" (:public :static :final) 32854)
  (:field "GL_RGB5_A1" "I" (:public :static :final) 32855)
  (:field "GL_RGB565" "I" (:public :static :final) 36194)
  (:field "GL_DEPTH_COMPONENT16" "I" (:public :static :final) 33189)
  (:field "GL_STENCIL_INDEX8" "I" (:public :static :final) 36168)
  (:field "GL_RENDERBUFFER_WIDTH" "I" (:public :static :final) 36162)
  (:field "GL_RENDERBUFFER_HEIGHT" "I" (:public :static :final) 36163)
  (:field "GL_RENDERBUFFER_INTERNAL_FORMAT" "I" (:public :static :final) 36164)
  (:field "GL_RENDERBUFFER_RED_SIZE" "I" (:public :static :final) 36176)
  (:field "GL_RENDERBUFFER_GREEN_SIZE" "I" (:public :static :final) 36177)
  (:field "GL_RENDERBUFFER_BLUE_SIZE" "I" (:public :static :final) 36178)
  (:field "GL_RENDERBUFFER_ALPHA_SIZE" "I" (:public :static :final) 36179)
  (:field "GL_RENDERBUFFER_DEPTH_SIZE" "I" (:public :static :final) 36180)
  (:field "GL_RENDERBUFFER_STENCIL_SIZE" "I" (:public :static :final) 36181)
  (:field "GL_FRAMEBUFFER_ATTACHMENT_OBJECT_TYPE" "I" (:public :static :final) 36048)
  (:field "GL_FRAMEBUFFER_ATTACHMENT_OBJECT_NAME" "I" (:public :static :final) 36049)
  (:field "GL_FRAMEBUFFER_ATTACHMENT_TEXTURE_LEVEL" "I" (:public :static :final) 36050)
  (:field "GL_FRAMEBUFFER_ATTACHMENT_TEXTURE_CUBE_MAP_FACE" "I" (:public :static :final) 36051)
  (:field "GL_COLOR_ATTACHMENT0" "I" (:public :static :final) 36064)
  (:field "GL_DEPTH_ATTACHMENT" "I" (:public :static :final) 36096)
  (:field "GL_STENCIL_ATTACHMENT" "I" (:public :static :final) 36128)
  (:field "GL_NONE" "I" (:public :static :final) 0)
  (:field "GL_FRAMEBUFFER_COMPLETE" "I" (:public :static :final) 36053)
  (:field "GL_FRAMEBUFFER_INCOMPLETE_ATTACHMENT" "I" (:public :static :final) 36054)
  (:field "GL_FRAMEBUFFER_INCOMPLETE_MISSING_ATTACHMENT" "I" (:public :static :final) 36055)
  (:field "GL_FRAMEBUFFER_INCOMPLETE_DIMENSIONS" "I" (:public :static :final) 36057)
  (:field "GL_FRAMEBUFFER_UNSUPPORTED" "I" (:public :static :final) 36061)
  (:field "GL_FRAMEBUFFER_BINDING" "I" (:public :static :final) 36006)
  (:field "GL_RENDERBUFFER_BINDING" "I" (:public :static :final) 36007)
  (:field "GL_MAX_RENDERBUFFER_SIZE" "I" (:public :static :final) 34024)
  (:field "GL_INVALID_FRAMEBUFFER_OPERATION" "I" (:public :static :final) 1286)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "glShaderSource" "(ILjava/lang/String;)V" (shader string) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glShaderSource")
      (dex-const-string "iiSi")
      (java-array "[J" (dex-int-to-long shader) (dex-int-to-long 1) (dex-int-to-long 0))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" string) (java-array "[I" 0)))
  (:method "glGetString" "(I)Ljava/lang/String;" (name) (:public :static)
    (java-return (dex-invoke-static "Lsnx/android/opengl/Gles;" "string" "(I)Ljava/lang/String;" name)))
  (:method "glGetShaderInfoLog" "(I)Ljava/lang/String;" (shader) (:public :static)
    (java-return (dex-invoke-static :self "infoLog"
                   "(Ljava/lang/String;Ljava/lang/String;I)Ljava/lang/String;"
                   (dex-const-string "glGetShaderiv") (dex-const-string "glGetShaderInfoLog") shader)))
  (:method "glGetProgramInfoLog" "(I)Ljava/lang/String;" (program) (:public :static)
    (java-return (dex-invoke-static :self "infoLog"
                   "(Ljava/lang/String;Ljava/lang/String;I)Ljava/lang/String;"
                   (dex-const-string "glGetProgramiv") (dex-const-string "glGetProgramInfoLog") program)))
  (:method "infoLog" "(Ljava/lang/String;Ljava/lang/String;I)Ljava/lang/String;" (query get object)
      (:private :static)
    (let ((length (dex-new-array "[I" 1)))
      (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
        "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" query (dex-const-string "iip")
        (java-array "[J" (dex-int-to-long object) (dex-int-to-long (dex-sget :self "GL_INFO_LOG_LENGTH" "I")))
        (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" length) (java-array "[I" 0))
      (when (dex-if-lez (dex-aget length 0)) (java-return (dex-const-string "")))
      (let ((text (dex-new-array "[B" (dex-aget length 0))))
        (let ((written (dex-new-array "[I" 1)))
          (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
            "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" get (dex-const-string "iipp")
            (java-array "[J" (dex-int-to-long object) (dex-int-to-long (dex-aget length 0)))
            (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" written text)
            (java-array "[I" 0 0))
          (let ((n (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                     (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" (dex-aget written 0)
                       (dex-array-length text)))))
            (java-return (java-new "Ljava/lang/String;" "([BIILjava/nio/charset/Charset;)V" text 0 n
                           (dex-sget-object "Ljava/nio/charset/StandardCharsets;" "UTF_8"
                             "Ljava/nio/charset/Charset;"))))))))
  (:method "glActiveTexture" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glActiveTexture")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glAttachShader" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glAttachShader")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glBindAttribLocation" "(IILjava/lang/String;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glBindAttribLocation") (dex-const-string "iis")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;" a2) (java-array "[I" 0)))
  (:method "glBindBuffer" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glBindBuffer")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glBindFramebuffer" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glBindFramebuffer") (dex-const-string "ii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glBindRenderbuffer" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glBindRenderbuffer") (dex-const-string "ii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glBindTexture" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glBindTexture")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glBlendColor" "(FFFF)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glBlendColor")
      (dex-const-string "ffff") (dex-sget-object :self "NO_INTS" "[J") (java-array "[F" a0 a1 a2 a3) 0 0))
  (:method "glBlendEquation" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glBlendEquation")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glBlendEquationSeparate" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glBlendEquationSeparate") (dex-const-string "ii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glBlendFunc" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glBlendFunc")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glBlendFuncSeparate" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glBlendFuncSeparate") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glBufferData" "(IILjava/nio/Buffer;I)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glBufferData")
      (dex-const-string "iipi")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a3))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glBufferSubData" "(IIILjava/nio/Buffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glBufferSubData")
      (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a3))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a3))))
  (:method "glCheckFramebufferStatus" "(I)I" (a0) (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                    "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                    (dex-const-string "glCheckFramebufferStatus") (dex-const-string "i")
                                    (java-array "[J" (dex-int-to-long a0))
                                    (dex-sget-object :self "NO_FLOATS" "[F") 0 0))))
  (:method "glClear" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glClear")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glClearColor" "(FFFF)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glClearColor")
      (dex-const-string "ffff") (dex-sget-object :self "NO_INTS" "[J") (java-array "[F" a0 a1 a2 a3) 0 0))
  (:method "glClearDepthf" "(F)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glClearDepthf")
      (dex-const-string "f") (dex-sget-object :self "NO_INTS" "[J") (java-array "[F" a0) 0 0))
  (:method "glClearStencil" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glClearStencil")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glColorMask" "(ZZZZ)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glColorMask")
      (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long (if (dex-if-nez a0) 1 0)) (dex-int-to-long (if (dex-if-nez a1) 1 0))
        (dex-int-to-long (if (dex-if-nez a2) 1 0)) (dex-int-to-long (if (dex-if-nez a3) 1 0)))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glCompileShader" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glCompileShader")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glCompressedTexImage2D" "(IIIIIIILjava/nio/Buffer;)V" (a0 a1 a2 a3 a4 a5 a6 a7) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glCompressedTexImage2D") (dex-const-string "iiiiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a7))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a7))))
  (:method "glCompressedTexSubImage2D" "(IIIIIIIILjava/nio/Buffer;)V" (a0 a1 a2 a3 a4 a5 a6 a7 a8)
      (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glCompressedTexSubImage2D") (dex-const-string "iiiiiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6) (dex-int-to-long a7))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a8))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a8))))
  (:method "glCopyTexImage2D" "(IIIIIIII)V" (a0 a1 a2 a3 a4 a5 a6 a7) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glCopyTexImage2D")
      (dex-const-string "iiiiiiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6) (dex-int-to-long a7))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glCopyTexSubImage2D" "(IIIIIIII)V" (a0 a1 a2 a3 a4 a5 a6 a7) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glCopyTexSubImage2D") (dex-const-string "iiiiiiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6) (dex-int-to-long a7))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glCreateProgram" "()I" () (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                    "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                    (dex-const-string "glCreateProgram") (dex-const-string "")
                                    (dex-sget-object :self "NO_INTS" "[J")
                                    (dex-sget-object :self "NO_FLOATS" "[F") 0 0))))
  (:method "glCreateShader" "(I)I" (a0) (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                    "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                    (dex-const-string "glCreateShader") (dex-const-string "i")
                                    (java-array "[J" (dex-int-to-long a0))
                                    (dex-sget-object :self "NO_FLOATS" "[F") 0 0))))
  (:method "glCullFace" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glCullFace")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glDeleteBuffers" "(ILjava/nio/IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDeleteBuffers")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glDeleteBuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a1 a2)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDeleteBuffers")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glDeleteFramebuffers" "(ILjava/nio/IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glDeleteFramebuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glDeleteFramebuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a1 a2)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glDeleteFramebuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a1)
      (java-array "[I" (dex-shl-int a2 2))))
  (:method "glDeleteProgram" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDeleteProgram")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glDeleteRenderbuffers" "(ILjava/nio/IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glDeleteRenderbuffers") (dex-const-string "ip")
      (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glDeleteRenderbuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a1 a2)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glDeleteRenderbuffers") (dex-const-string "ip")
      (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glDeleteShader" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDeleteShader")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glDeleteTextures" "(ILjava/nio/IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDeleteTextures")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glDeleteTextures" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a1 a2)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDeleteTextures")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glDepthFunc" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDepthFunc")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glDepthMask" "(Z)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDepthMask")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long (if (dex-if-nez a0) 1 0)))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glDepthRangef" "(FF)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDepthRangef")
      (dex-const-string "ff") (dex-sget-object :self "NO_INTS" "[J") (java-array "[F" a0 a1) 0 0))
  (:method "glDetachShader" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDetachShader")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glDisable" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDisable")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glDisableVertexAttribArray" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glDisableVertexAttribArray") (dex-const-string "i")
      (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glDrawArrays" "(III)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDrawArrays")
      (dex-const-string "iii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glDrawElements" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDrawElements")
      (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glDrawElements" "(IIILjava/nio/Buffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glDrawElements")
      (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a3))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a3))))
  (:method "glEnable" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glEnable")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glEnableVertexAttribArray" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glEnableVertexAttribArray") (dex-const-string "i")
      (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glFinish" "()V" () (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glFinish")
      (dex-const-string "") (dex-sget-object :self "NO_INTS" "[J") (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glFlush" "()V" () (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glFlush")
      (dex-const-string "") (dex-sget-object :self "NO_INTS" "[J") (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glFramebufferRenderbuffer" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glFramebufferRenderbuffer") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glFramebufferTexture2D" "(IIIII)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glFramebufferTexture2D") (dex-const-string "iiiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4)) (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glFrontFace" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glFrontFace")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glGenBuffers" "(ILjava/nio/IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGenBuffers")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glGenBuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a1 a2)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGenBuffers")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glGenFramebuffers" "(ILjava/nio/IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGenFramebuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glGenFramebuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a1 a2)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGenFramebuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a1)
      (java-array "[I" (dex-shl-int a2 2))))
  (:method "glGenRenderbuffers" "(ILjava/nio/IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGenRenderbuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glGenRenderbuffers" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a1 a2)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGenRenderbuffers") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a1)
      (java-array "[I" (dex-shl-int a2 2))))
  (:method "glGenTextures" "(ILjava/nio/IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGenTextures")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glGenTextures" "(I[II)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a1 a2)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGenTextures")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;" a1) (java-array "[I" (dex-shl-int a2 2))))
  (:method "glGenerateMipmap" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGenerateMipmap")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glGetActiveAttrib" "(III[II[II[II[BI)V" (a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 a10) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a3 a4)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a5 a6)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a7 a8)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a9 a10)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetActiveAttrib") (dex-const-string "iiipppp")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a3 a5 a7 a9)
      (java-array "[I" (dex-shl-int a4 2) (dex-shl-int a6 2) (dex-shl-int a8 2) a10)))
  (:method "glGetActiveUniform" "(III[II[II[II[BI)V" (a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 a10) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a3 a4)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a5 a6)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a7 a8)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a9 a10)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetActiveUniform") (dex-const-string "iiipppp")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a3 a5 a7 a9)
      (java-array "[I" (dex-shl-int a4 2) (dex-shl-int a6 2) (dex-shl-int a8 2) a10)))
  (:method "glGetAttachedShaders" "(IILjava/nio/IntBuffer;Ljava/nio/IntBuffer;)V" (a0 a1 a2 a3)
      (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetAttachedShaders") (dex-const-string "iipp")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2)
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a3))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2)
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a3))))
  (:method "glGetAttribLocation" "(ILjava/lang/String;)I" (a0 a1) (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                    "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                    (dex-const-string "glGetAttribLocation") (dex-const-string "is")
                                    (java-array "[J" (dex-int-to-long a0))
                                    (dex-sget-object :self "NO_FLOATS" "[F")
                                    (java-array "[Ljava/lang/Object;" a1) (java-array "[I" 0)))))
  (:method "glGetBooleanv" "(ILjava/nio/IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGetBooleanv")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glGetBufferParameteriv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetBufferParameteriv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glGetError" "()I" () (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                    "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                    (dex-const-string "glGetError") (dex-const-string "")
                                    (dex-sget-object :self "NO_INTS" "[J")
                                    (dex-sget-object :self "NO_FLOATS" "[F") 0 0))))
  (:method "glGetFloatv" "(ILjava/nio/FloatBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGetFloatv")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glGetFramebufferAttachmentParameteriv" "(IIILjava/nio/IntBuffer;)V" (a0 a1 a2 a3)
      (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetFramebufferAttachmentParameteriv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a3))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a3))))
  (:method "glGetIntegerv" "(ILjava/nio/IntBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGetIntegerv")
      (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glGetProgramiv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGetProgramiv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glGetRenderbufferParameteriv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetRenderbufferParameteriv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glGetShaderPrecisionFormat" "(IILjava/nio/IntBuffer;Ljava/nio/IntBuffer;)V" (a0 a1 a2 a3)
      (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetShaderPrecisionFormat") (dex-const-string "iipp")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2)
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a3))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2)
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a3))))
  (:method "glGetShaderiv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGetShaderiv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glGetTexParameterfv" "(IILjava/nio/FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetTexParameterfv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glGetTexParameteriv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetTexParameteriv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glGetUniformLocation" "(ILjava/lang/String;)I" (a0 a1) (:public :static)
    (java-return (dex-long-to-int (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                    "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                    (dex-const-string "glGetUniformLocation") (dex-const-string "is")
                                    (java-array "[J" (dex-int-to-long a0))
                                    (dex-sget-object :self "NO_FLOATS" "[F")
                                    (java-array "[Ljava/lang/Object;" a1) (java-array "[I" 0)))))
  (:method "glGetUniformfv" "(IILjava/nio/FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGetUniformfv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glGetUniformiv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glGetUniformiv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glGetVertexAttribfv" "(IILjava/nio/FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetVertexAttribfv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glGetVertexAttribiv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glGetVertexAttribiv") (dex-const-string "iip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glHint" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glHint")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glIsBuffer" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                      (dex-const-string "glIsBuffer") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0))
                                      (dex-sget-object :self "NO_FLOATS" "[F") 0 0) (dex-int-to-long 0))))))
  (:method "glIsEnabled" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                      (dex-const-string "glIsEnabled") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0))
                                      (dex-sget-object :self "NO_FLOATS" "[F") 0 0) (dex-int-to-long 0))))))
  (:method "glIsFramebuffer" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                      (dex-const-string "glIsFramebuffer") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0))
                                      (dex-sget-object :self "NO_FLOATS" "[F") 0 0) (dex-int-to-long 0))))))
  (:method "glIsProgram" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                      (dex-const-string "glIsProgram") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0))
                                      (dex-sget-object :self "NO_FLOATS" "[F") 0 0) (dex-int-to-long 0))))))
  (:method "glIsRenderbuffer" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                      (dex-const-string "glIsRenderbuffer") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0))
                                      (dex-sget-object :self "NO_FLOATS" "[F") 0 0) (dex-int-to-long 0))))))
  (:method "glIsShader" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                      (dex-const-string "glIsShader") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0))
                                      (dex-sget-object :self "NO_FLOATS" "[F") 0 0) (dex-int-to-long 0))))))
  (:method "glIsTexture" "(I)Z" (a0) (:public :static)
    (java-return (b2i (dex-if-nez (dex-cmp-long
                                    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
                                      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
                                      (dex-const-string "glIsTexture") (dex-const-string "i")
                                      (java-array "[J" (dex-int-to-long a0))
                                      (dex-sget-object :self "NO_FLOATS" "[F") 0 0) (dex-int-to-long 0))))))
  (:method "glLineWidth" "(F)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glLineWidth")
      (dex-const-string "f") (dex-sget-object :self "NO_INTS" "[J") (java-array "[F" a0) 0 0))
  (:method "glLinkProgram" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glLinkProgram")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glPixelStorei" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glPixelStorei")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glPolygonOffset" "(FF)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glPolygonOffset")
      (dex-const-string "ff") (dex-sget-object :self "NO_INTS" "[J") (java-array "[F" a0 a1) 0 0))
  (:method "glReadPixels" "(IIIIIILjava/nio/Buffer;)V" (a0 a1 a2 a3 a4 a5 a6) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glReadPixels")
      (dex-const-string "iiiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5)) (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a6))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a6))))
  (:method "glReleaseShaderCompiler" "()V" () (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glReleaseShaderCompiler") (dex-const-string "")
      (dex-sget-object :self "NO_INTS" "[J") (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glRenderbufferStorage" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glRenderbufferStorage") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glSampleCoverage" "(FZ)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glSampleCoverage")
      (dex-const-string "fi") (java-array "[J" (dex-int-to-long (if (dex-if-nez a1) 1 0)))
      (java-array "[F" a0) 0 0))
  (:method "glScissor" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glScissor")
      (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glShaderBinary" "(ILjava/nio/IntBuffer;ILjava/nio/Buffer;I)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glShaderBinary")
      (dex-const-string "ipipi")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a2) (dex-int-to-long a4))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1)
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a3))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1)
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a3))))
  (:method "glStencilFunc" "(III)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glStencilFunc")
      (dex-const-string "iii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glStencilFuncSeparate" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glStencilFuncSeparate") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glStencilMask" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glStencilMask")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glStencilMaskSeparate" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glStencilMaskSeparate") (dex-const-string "ii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1)) (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glStencilOp" "(III)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glStencilOp")
      (dex-const-string "iii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glStencilOpSeparate" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glStencilOpSeparate") (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glTexImage2D" "(IIIIIIIILjava/nio/Buffer;)V" (a0 a1 a2 a3 a4 a5 a6 a7 a8) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glTexImage2D")
      (dex-const-string "iiiiiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6) (dex-int-to-long a7))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a8))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a8))))
  (:method "glTexParameterf" "(IIF)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glTexParameterf")
      (dex-const-string "iif") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (java-array "[F" a2) 0 0))
  (:method "glTexParameterfv" "(IILjava/nio/FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glTexParameterfv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glTexParameteri" "(III)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glTexParameteri")
      (dex-const-string "iii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glTexParameteriv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glTexParameteriv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glTexSubImage2D" "(IIIIIIIILjava/nio/Buffer;)V" (a0 a1 a2 a3 a4 a5 a6 a7 a8) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glTexSubImage2D")
      (dex-const-string "iiiiiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4) (dex-int-to-long a5) (dex-int-to-long a6) (dex-int-to-long a7))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a8))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a8))))
  (:method "glUniform1f" "(IF)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform1f")
      (dex-const-string "if") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1) 0 0))
  (:method "glUniform1fv" "(IILjava/nio/FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform1fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glUniform1fv" "(II[FI)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a2 a3)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform1fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a2)
      (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform1i" "(II)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform1i")
      (dex-const-string "ii") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glUniform1iv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform1iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glUniform1iv" "(II[II)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a2 a3)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform1iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a2)
      (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform2f" "(IFF)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform2f")
      (dex-const-string "iff") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1 a2) 0 0))
  (:method "glUniform2fv" "(IILjava/nio/FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform2fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glUniform2fv" "(II[FI)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a2 a3)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform2fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a2)
      (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform2i" "(III)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform2i")
      (dex-const-string "iii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glUniform2iv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform2iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glUniform2iv" "(II[II)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a2 a3)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform2iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a2)
      (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform3f" "(IFFF)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform3f")
      (dex-const-string "ifff") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1 a2 a3) 0 0))
  (:method "glUniform3fv" "(IILjava/nio/FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform3fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glUniform3fv" "(II[FI)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a2 a3)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform3fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a2)
      (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform3i" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform3i")
      (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glUniform3iv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform3iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glUniform3iv" "(II[II)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a2 a3)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform3iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a2)
      (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform4f" "(IFFFF)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform4f")
      (dex-const-string "iffff") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1 a2 a3 a4) 0 0))
  (:method "glUniform4fv" "(IILjava/nio/FloatBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform4fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glUniform4fv" "(II[FI)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a2 a3)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform4fv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a2)
      (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniform4i" "(IIIII)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform4i")
      (dex-const-string "iiiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3)
        (dex-int-to-long a4)) (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glUniform4iv" "(IILjava/nio/IntBuffer;)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform4iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a2))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a2))))
  (:method "glUniform4iv" "(II[II)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a2 a3)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUniform4iv")
      (dex-const-string "iip") (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a2)
      (java-array "[I" (dex-shl-int a3 2))))
  (:method "glUniformMatrix2fv" "(IIZLjava/nio/FloatBuffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glUniformMatrix2fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a3))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a3))))
  (:method "glUniformMatrix2fv" "(IIZ[FI)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a3 a4)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glUniformMatrix2fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a3)
      (java-array "[I" (dex-shl-int a4 2))))
  (:method "glUniformMatrix3fv" "(IIZLjava/nio/FloatBuffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glUniformMatrix3fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a3))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a3))))
  (:method "glUniformMatrix3fv" "(IIZ[FI)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a3 a4)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glUniformMatrix3fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a3)
      (java-array "[I" (dex-shl-int a4 2))))
  (:method "glUniformMatrix4fv" "(IIZLjava/nio/FloatBuffer;)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glUniformMatrix4fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a3))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a3))))
  (:method "glUniformMatrix4fv" "(IIZ[FI)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "checkArray" "(Ljava/lang/Object;I)V" a3 a4)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glUniformMatrix4fv") (dex-const-string "iiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long (if (dex-if-nez a2) 1 0)))
      (dex-sget-object :self "NO_FLOATS" "[F") (java-array "[Ljava/lang/Object;" a3)
      (java-array "[I" (dex-shl-int a4 2))))
  (:method "glUseProgram" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glUseProgram")
      (dex-const-string "i") (java-array "[J" (dex-int-to-long a0)) (dex-sget-object :self "NO_FLOATS" "[F") 0
      0))
  (:method "glValidateProgram" "(I)V" (a0) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glValidateProgram") (dex-const-string "i") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glVertexAttrib1f" "(IF)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glVertexAttrib1f")
      (dex-const-string "if") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1) 0 0))
  (:method "glVertexAttrib1fv" "(ILjava/nio/FloatBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glVertexAttrib1fv") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glVertexAttrib2f" "(IFF)V" (a0 a1 a2) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glVertexAttrib2f")
      (dex-const-string "iff") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1 a2) 0 0))
  (:method "glVertexAttrib2fv" "(ILjava/nio/FloatBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glVertexAttrib2fv") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glVertexAttrib3f" "(IFFF)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glVertexAttrib3f")
      (dex-const-string "ifff") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1 a2 a3) 0 0))
  (:method "glVertexAttrib3fv" "(ILjava/nio/FloatBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glVertexAttrib3fv") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glVertexAttrib4f" "(IFFFF)V" (a0 a1 a2 a3 a4) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glVertexAttrib4f")
      (dex-const-string "iffff") (java-array "[J" (dex-int-to-long a0)) (java-array "[F" a1 a2 a3 a4) 0 0))
  (:method "glVertexAttrib4fv" "(ILjava/nio/FloatBuffer;)V" (a0 a1) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glVertexAttrib4fv") (dex-const-string "ip") (java-array "[J" (dex-int-to-long a0))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a1))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a1))))
  (:method "glVertexAttribPointer" "(IIIZII)V" (a0 a1 a2 a3 a4 a5) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glVertexAttribPointer") (dex-const-string "iiiiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)
        (dex-int-to-long (if (dex-if-nez a3) 1 0)) (dex-int-to-long a4) (dex-int-to-long a5))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "glVertexAttribPointer" "(IIIZILjava/nio/Buffer;)V" (a0 a1 a2 a3 a4 a5) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J"
      (dex-const-string "glVertexAttribPointer") (dex-const-string "iiiiip")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2)
        (dex-int-to-long (if (dex-if-nez a3) 1 0)) (dex-int-to-long a4))
      (dex-sget-object :self "NO_FLOATS" "[F")
      (java-array "[Ljava/lang/Object;"
        (dex-invoke-static "Lsnx/android/opengl/Gles;" "base" "(Ljava/nio/Buffer;)Ljava/lang/Object;" a5))
      (java-array "[I" (dex-invoke-static "Lsnx/android/opengl/Gles;" "offset" "(Ljava/nio/Buffer;)I" a5))))
  (:method "glViewport" "(IIII)V" (a0 a1 a2 a3) (:public :static)
    (dex-invoke-static "Lsnx/android/opengl/Gles;" "call"
      "(Ljava/lang/String;Ljava/lang/String;[J[F[Ljava/lang/Object;[I)J" (dex-const-string "glViewport")
      (dex-const-string "iiii")
      (java-array "[J" (dex-int-to-long a0) (dex-int-to-long a1) (dex-int-to-long a2) (dex-int-to-long a3))
      (dex-sget-object :self "NO_FLOATS" "[F") 0 0))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "NO_INTS" "[J" (java-array "[J"))
    (dex-sput-object :self "NO_FLOATS" "[F" (java-array "[F"))))
(java-class "Landroid/opengl/GLSurfaceView;"
  (:super "Landroid/view/SurfaceView;" :interfaces ("Landroid/view/SurfaceHolder$Callback2;")
    :access (:public) :source "android/opengl/GLSurfaceView.java")
  (:field "RENDERMODE_WHEN_DIRTY" "I" (:public :static :final) 0)
  (:field "RENDERMODE_CONTINUOUSLY" "I" (:public :static :final) 1)
  (:field "DEBUG_CHECK_GL_ERROR" "I" (:public :static :final) 1)
  (:field "DEBUG_LOG_GL_CALLS" "I" (:public :static :final) 2)
  (:field "EGL_CONTEXT_CLIENT_VERSION" "I" (:private :static :final) 12440)
  (:field "EGL_OPENGL_ES2_BIT" "I" (:private :static :final) 4)
  (:field "EGL_OPENGL_ES3_BIT_KHR" "I" (:private :static :final) 64)
  (:field "lock" "Ljava/lang/Object;" (:private :final))
  (:field "events" "Ljava/util/ArrayList;" (:private :final))
  (:field "renderer" "Landroid/opengl/GLSurfaceView$Renderer;" (:private))
  (:field "configChooser" "Landroid/opengl/GLSurfaceView$EGLConfigChooser;" (:private))
  (:field "contextFactory" "Landroid/opengl/GLSurfaceView$EGLContextFactory;" (:private))
  (:field "surfaceFactory" "Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;" (:private))
  (:field "wrapper" "Landroid/opengl/GLSurfaceView$GLWrapper;" (:private))
  (:field "thread" "Landroid/opengl/GLSurfaceView$GLThread;" (:private))
  (:field "clientVersion" "I" (:private))
  (:field "debugFlags" "I" (:private))
  (:field "renderMode" "I" (:private))
  (:field "width" "I" (:private))
  (:field "height" "I" (:private))
  (:field "preserveContext" "Z" (:private))
  (:field "hasSurface" "Z" (:private))
  (:field "paused" "Z" (:private))
  (:field "sizeChanged" "Z" (:private))
  (:field "renderRequested" "Z" (:private))
  (:field "exiting" "Z" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/SurfaceView;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "lock" "Ljava/lang/Object;" (java-new "Ljava/lang/Object;" "()V"))
    (java-set-field "events" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "renderMode" "I" (dex-sget :self "RENDERMODE_CONTINUOUSLY" "I"))
    (java-set-field "sizeChanged" "Z" 1)
    (java-set-field "renderRequested" "Z" 1)
    (dex-invoke-interface (dex-invoke-virtual this :self "getHolder" "()Landroid/view/SurfaceHolder;")
      "Landroid/view/SurfaceHolder;" "addCallback" "(Landroid/view/SurfaceHolder$Callback;)V" this))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/SurfaceView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "lock" "Ljava/lang/Object;" (java-new "Ljava/lang/Object;" "()V"))
    (java-set-field "events" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "renderMode" "I" (dex-sget :self "RENDERMODE_CONTINUOUSLY" "I"))
    (java-set-field "sizeChanged" "Z" 1)
    (java-set-field "renderRequested" "Z" 1)
    (dex-invoke-interface (dex-invoke-virtual this :self "getHolder" "()Landroid/view/SurfaceHolder;")
      "Landroid/view/SurfaceHolder;" "addCallback" "(Landroid/view/SurfaceHolder$Callback;)V" this))
  (:method "checkRenderThreadState" "()V" () (:private)
    (when (dex-if-nez (java-field "thread" "Landroid/opengl/GLSurfaceView$GLThread;"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "setRenderer has already been called for this instance.")))))
  (:method "setGLWrapper" "(Landroid/opengl/GLSurfaceView$GLWrapper;)V" (gl-wrapper) (:public)
    (java-set-field "wrapper" "Landroid/opengl/GLSurfaceView$GLWrapper;" gl-wrapper))
  (:method "setDebugFlags" "(I)V" (debug-flags) (:public) (java-set-field "debugFlags" "I" debug-flags))
  (:method "getDebugFlags" "()I" () (:public) (java-return (java-field "debugFlags" "I")))
  (:method "setPreserveEGLContextOnPause" "(Z)V" (preserve-on-pause) (:public)
    (java-set-field "preserveContext" "Z" preserve-on-pause))
  (:method "getPreserveEGLContextOnPause" "()Z" () (:public) (java-return (java-field "preserveContext" "Z")))
  (:method "setRenderer" "(Landroid/opengl/GLSurfaceView$Renderer;)V" (renderer) (:public)
    (dex-invoke-direct this :self "checkRenderThreadState" "()V")
    (when (dex-if-eqz (java-field "configChooser" "Landroid/opengl/GLSurfaceView$EGLConfigChooser;"))
      (java-set-field "configChooser" "Landroid/opengl/GLSurfaceView$EGLConfigChooser;"
        (java-new "Landroid/opengl/GLSurfaceView$ComponentSizeChooser;"
          "(Landroid/opengl/GLSurfaceView;IIIIII)V" this 8 8 8 0 16 0)))
    (when (dex-if-eqz (java-field "contextFactory" "Landroid/opengl/GLSurfaceView$EGLContextFactory;"))
      (java-set-field "contextFactory" "Landroid/opengl/GLSurfaceView$EGLContextFactory;"
        (java-new "Landroid/opengl/GLSurfaceView$DefaultContextFactory;" "(Landroid/opengl/GLSurfaceView;)V"
          this)))
    (when (dex-if-eqz (java-field "surfaceFactory" "Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;"))
      (java-set-field "surfaceFactory" "Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;"
        (java-new "Landroid/opengl/GLSurfaceView$DefaultWindowSurfaceFactory;" "()V")))
    (java-set-field "renderer" "Landroid/opengl/GLSurfaceView$Renderer;" renderer)
    (java-set-field "thread" "Landroid/opengl/GLSurfaceView$GLThread;"
      (java-new "Landroid/opengl/GLSurfaceView$GLThread;" "(Landroid/opengl/GLSurfaceView;)V" this))
    (dex-invoke-virtual (java-field "thread" "Landroid/opengl/GLSurfaceView$GLThread;")
      "Landroid/opengl/GLSurfaceView$GLThread;" "start" "()V"))
  (:method "setEGLContextFactory" "(Landroid/opengl/GLSurfaceView$EGLContextFactory;)V" (factory) (:public)
    (dex-invoke-direct this :self "checkRenderThreadState" "()V")
    (java-set-field "contextFactory" "Landroid/opengl/GLSurfaceView$EGLContextFactory;" factory))
  (:method "setEGLWindowSurfaceFactory" "(Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;)V" (factory)
      (:public)
    (dex-invoke-direct this :self "checkRenderThreadState" "()V")
    (java-set-field "surfaceFactory" "Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;" factory))
  (:method "setEGLConfigChooser" "(Landroid/opengl/GLSurfaceView$EGLConfigChooser;)V" (config-chooser)
      (:public)
    (dex-invoke-direct this :self "checkRenderThreadState" "()V")
    (java-set-field "configChooser" "Landroid/opengl/GLSurfaceView$EGLConfigChooser;" config-chooser))
  (:method "setEGLConfigChooser" "(Z)V" (need-depth) (:public)
    (dex-invoke-virtual this :self "setEGLConfigChooser" "(Landroid/opengl/GLSurfaceView$EGLConfigChooser;)V"
      (java-new "Landroid/opengl/GLSurfaceView$ComponentSizeChooser;"
        "(Landroid/opengl/GLSurfaceView;IIIIII)V" this 8 8 8 0 (if (dex-if-nez need-depth) 16 0) 0)))
  (:method "setEGLConfigChooser" "(IIIIII)V"
      (red-size green-size blue-size alpha-size depth-size stencil-size) (:public)
    (dex-invoke-virtual this :self "setEGLConfigChooser" "(Landroid/opengl/GLSurfaceView$EGLConfigChooser;)V"
      (java-new "Landroid/opengl/GLSurfaceView$ComponentSizeChooser;"
        "(Landroid/opengl/GLSurfaceView;IIIIII)V" this red-size green-size blue-size alpha-size depth-size
        stencil-size)))
  (:method "setEGLContextClientVersion" "(I)V" (version) (:public)
    (dex-invoke-direct this :self "checkRenderThreadState" "()V")
    (java-set-field "clientVersion" "I" version))
  (:method "setRenderMode" "(I)V" (render-mode) (:public)
    (when (and
            (dex-if-ne render-mode (dex-sget :self "RENDERMODE_WHEN_DIRTY" "I"))
            (dex-if-ne render-mode (dex-sget :self "RENDERMODE_CONTINUOUSLY" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "renderMode"))))
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "renderMode" "I" render-mode)
          (dex-invoke-virtual (java-field "lock" "Ljava/lang/Object;") "Ljava/lang/Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "getRenderMode" "()I" () (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect (java-return (java-field "renderMode" "I")) (dex-monitor-exit %monitor-1))))
  (:method "requestRender" "()V" () (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "renderRequested" "Z" 1)
          (dex-invoke-virtual (java-field "lock" "Ljava/lang/Object;") "Ljava/lang/Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "queueEvent" "(Ljava/lang/Runnable;)V" (r) (:public)
    (when (dex-if-eqz r)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "r must not be null"))))
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (dex-invoke-virtual (java-field "events" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
            "(Ljava/lang/Object;)Z" r)
          (dex-invoke-virtual (java-field "lock" "Ljava/lang/Object;") "Ljava/lang/Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "onPause" "()V" () (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "paused" "Z" 1)
          (dex-invoke-virtual (java-field "lock" "Ljava/lang/Object;") "Ljava/lang/Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "onResume" "()V" () (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "paused" "Z" 0)
          (java-set-field "renderRequested" "Z" 1)
          (dex-invoke-virtual (java-field "lock" "Ljava/lang/Object;") "Ljava/lang/Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "surfaceCreated" "(Landroid/view/SurfaceHolder;)V" (holder) (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "hasSurface" "Z" 1)
          (dex-invoke-virtual (java-field "lock" "Ljava/lang/Object;") "Ljava/lang/Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "surfaceDestroyed" "(Landroid/view/SurfaceHolder;)V" (holder) (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "hasSurface" "Z" 0)
          (dex-invoke-virtual (java-field "lock" "Ljava/lang/Object;") "Ljava/lang/Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "surfaceChanged" "(Landroid/view/SurfaceHolder;III)V" (holder format w h) (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (java-set-field "width" "I" w)
          (java-set-field "height" "I" h)
          (java-set-field "sizeChanged" "Z" 1)
          (java-set-field "renderRequested" "Z" 1)
          (dex-invoke-virtual (java-field "lock" "Ljava/lang/Object;") "Ljava/lang/Object;" "notifyAll" "()V"))
        (dex-monitor-exit %monitor-1))))
  (:method "surfaceRedrawNeeded" "(Landroid/view/SurfaceHolder;)V" (holder) (:public)
    (dex-invoke-virtual this :self "requestRender" "()V"))
  (:method "onDetachedFromWindow" "()V" () (:protected)
    (dex-invoke-super this "Landroid/view/SurfaceView;" "onDetachedFromWindow" "()V")))
(java-class "Landroid/opengl/GLSurfaceView$Renderer;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/opengl/GLSurfaceView.java" :outer "Landroid/opengl/GLSurfaceView;")
  (:method "onSurfaceCreated"
      "(Ljavax/microedition/khronos/opengles/GL10;Ljavax/microedition/khronos/egl/EGLConfig;)V" (gl config)
      (:public :abstract))
  (:method "onSurfaceChanged" "(Ljavax/microedition/khronos/opengles/GL10;II)V" (gl width height)
      (:public :abstract))
  (:method "onDrawFrame" "(Ljavax/microedition/khronos/opengles/GL10;)V" (gl) (:public :abstract)))
(java-class "Landroid/opengl/GLSurfaceView$EGLConfigChooser;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/opengl/GLSurfaceView.java" :outer "Landroid/opengl/GLSurfaceView;")
  (:method "chooseConfig"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;)Ljavax/microedition/khronos/egl/EGLConfig;"
      (egl display) (:public :abstract)))
(java-class "Landroid/opengl/GLSurfaceView$EGLContextFactory;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/opengl/GLSurfaceView.java" :outer "Landroid/opengl/GLSurfaceView;")
  (:method "createContext"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;)Ljavax/microedition/khronos/egl/EGLContext;"
      (egl display egl-config) (:public :abstract))
  (:method "destroyContext"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLContext;)V"
      (egl display context) (:public :abstract)))
(java-class "Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/opengl/GLSurfaceView.java" :outer "Landroid/opengl/GLSurfaceView;")
  (:method "createWindowSurface"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;Ljava/lang/Object;)Ljavax/microedition/khronos/egl/EGLSurface;"
      (egl display config native-window) (:public :abstract))
  (:method "destroySurface"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)V"
      (egl display surface) (:public :abstract)))
(java-class "Landroid/opengl/GLSurfaceView$GLWrapper;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/opengl/GLSurfaceView.java" :outer "Landroid/opengl/GLSurfaceView;")
  (:method "wrap" "(Ljavax/microedition/khronos/opengles/GL;)Ljavax/microedition/khronos/opengles/GL;" (gl)
      (:public :abstract)))
(java-class "Landroid/opengl/GLSurfaceView$ComponentSizeChooser;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/opengl/GLSurfaceView$EGLConfigChooser;")
    :access (:private) :source "android/opengl/GLSurfaceView.java" :outer "Landroid/opengl/GLSurfaceView;")
  (:field "this$0" "Landroid/opengl/GLSurfaceView;" (:final :synthetic))
  (:field "red" "I" (:private :final))
  (:field "green" "I" (:private :final))
  (:field "blue" "I" (:private :final))
  (:field "alpha" "I" (:private :final))
  (:field "depth" "I" (:private :final))
  (:field "stencil" "I" (:private :final))
  (:method "<init>" "(Landroid/opengl/GLSurfaceView;IIIIII)V" (%outer red green blue alpha depth stencil)
      (:constructor)
    (java-set-field "this$0" "Landroid/opengl/GLSurfaceView;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "red" "I" red)
    (java-set-field "green" "I" green)
    (java-set-field "blue" "I" blue)
    (java-set-field "alpha" "I" alpha)
    (java-set-field "depth" "I" depth)
    (java-set-field "stencil" "I" stencil))
  (:method "chooseConfig"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;)Ljavax/microedition/khronos/egl/EGLConfig;"
      (egl display) (:public)
    (let ((spec (java-array "[I" (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_RED_SIZE" "I")
                  (java-field "red" "I")
                  (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_GREEN_SIZE" "I")
                  (java-field "green" "I")
                  (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_BLUE_SIZE" "I")
                  (java-field "blue" "I")
                  (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_ALPHA_SIZE" "I")
                  (java-field "alpha" "I")
                  (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_DEPTH_SIZE" "I")
                  (java-field "depth" "I")
                  (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_STENCIL_SIZE" "I")
                  (java-field "stencil" "I")
                  (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_RENDERABLE_TYPE" "I")
                  (if (dex-if-ge
                        (dex-iget (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                          "Landroid/opengl/GLSurfaceView;" "clientVersion" "I") 3)
                    (dex-sget "Landroid/opengl/GLSurfaceView;" "EGL_OPENGL_ES3_BIT_KHR" "I")
                    (if (dex-if-eq
                          (dex-iget (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                            "Landroid/opengl/GLSurfaceView;" "clientVersion" "I") 2)
                      (dex-sget "Landroid/opengl/GLSurfaceView;" "EGL_OPENGL_ES2_BIT" "I")
                      1)) (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_NONE" "I"))))
      (let ((count (dex-new-array "[I" 1)))
        (when (or
                (not (dex-if-nez (dex-invoke-interface egl "Ljavax/microedition/khronos/egl/EGL10;"
                                   "eglChooseConfig"
                                   "(Ljavax/microedition/khronos/egl/EGLDisplay;[I[Ljavax/microedition/khronos/egl/EGLConfig;I[I)Z"
                                   display spec 0 0 count)))
                (dex-if-lez (dex-aget count 0)))
          (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                       (dex-const-string "No configs match configSpec"))))
        (let ((configs (dex-new-array "[Ljavax/microedition/khronos/egl/EGLConfig;" (dex-aget count 0))))
          (dex-invoke-interface egl "Ljavax/microedition/khronos/egl/EGL10;" "eglChooseConfig"
            "(Ljavax/microedition/khronos/egl/EGLDisplay;[I[Ljavax/microedition/khronos/egl/EGLConfig;I[I)Z"
            display spec configs (dex-array-length configs) count)
          (java-for-each (config "[Ljavax/microedition/khronos/egl/EGLConfig;" configs)
            (when (or
                    (dex-if-lt
                      (dex-invoke-direct this :self "attribute"
                        "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;I)I"
                        egl display config (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_DEPTH_SIZE"
                                             "I")) (java-field "depth" "I"))
                    (dex-if-lt
                      (dex-invoke-direct this :self "attribute"
                        "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;I)I"
                        egl display config (dex-sget "Ljavax/microedition/khronos/egl/EGL10;"
                                             "EGL_STENCIL_SIZE" "I")) (java-field "stencil" "I")))
              (return-from continue))
            (when (and
                    (and
                      (and
                        (dex-if-eq
                          (dex-invoke-direct this :self "attribute"
                            "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;I)I"
                            egl display config (dex-sget "Ljavax/microedition/khronos/egl/EGL10;"
                                                 "EGL_RED_SIZE" "I")) (java-field "red" "I"))
                        (dex-if-eq
                          (dex-invoke-direct this :self "attribute"
                            "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;I)I"
                            egl display config (dex-sget "Ljavax/microedition/khronos/egl/EGL10;"
                                                 "EGL_GREEN_SIZE" "I")) (java-field "green" "I")))
                      (dex-if-eq
                        (dex-invoke-direct this :self "attribute"
                          "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;I)I"
                          egl display config (dex-sget "Ljavax/microedition/khronos/egl/EGL10;"
                                               "EGL_BLUE_SIZE" "I")) (java-field "blue" "I")))
                    (dex-if-eq
                      (dex-invoke-direct this :self "attribute"
                        "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;I)I"
                        egl display config (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_ALPHA_SIZE"
                                             "I")) (java-field "alpha" "I")))
              (java-return config)))
          (java-return (dex-aget-object configs 0))))))
  (:method "attribute"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;I)I"
      (egl display config name) (:private)
    (let ((value (dex-new-array "[I" 1)))
      (java-return (if (dex-if-nez (dex-invoke-interface egl "Ljavax/microedition/khronos/egl/EGL10;"
                                     "eglGetConfigAttrib"
                                     "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;I[I)Z"
                                     display config name value))
                     (dex-aget value 0)
                     0)))))
(java-class "Landroid/opengl/GLSurfaceView$DefaultContextFactory;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/opengl/GLSurfaceView$EGLContextFactory;")
    :access (:private) :source "android/opengl/GLSurfaceView.java" :outer "Landroid/opengl/GLSurfaceView;")
  (:field "this$0" "Landroid/opengl/GLSurfaceView;" (:final :synthetic))
  (:method "<init>" "(Landroid/opengl/GLSurfaceView;)V" (%outer) (:private :constructor)
    (java-set-field "this$0" "Landroid/opengl/GLSurfaceView;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createContext"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;)Ljavax/microedition/khronos/egl/EGLContext;"
      (egl display config) (:public)
    (let ((attributes (if (dex-if-nez (dex-iget (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                        "Landroid/opengl/GLSurfaceView;" "clientVersion" "I"))
                        (java-array "[I"
                          (dex-sget "Landroid/opengl/GLSurfaceView;" "EGL_CONTEXT_CLIENT_VERSION" "I")
                          (dex-iget (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                            "Landroid/opengl/GLSurfaceView;" "clientVersion" "I")
                          (dex-sget "Ljavax/microedition/khronos/egl/EGL10;" "EGL_NONE" "I"))
                        0)))
      (java-return (dex-invoke-interface egl "Ljavax/microedition/khronos/egl/EGL10;" "eglCreateContext"
                     "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;Ljavax/microedition/khronos/egl/EGLContext;[I)Ljavax/microedition/khronos/egl/EGLContext;"
                     display config
                     (dex-sget-object "Ljavax/microedition/khronos/egl/EGL10;" "EGL_NO_CONTEXT"
                       "Ljavax/microedition/khronos/egl/EGLContext;") attributes))))
  (:method "destroyContext"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLContext;)V"
      (egl display context) (:public)
    (dex-invoke-interface egl "Ljavax/microedition/khronos/egl/EGL10;" "eglDestroyContext"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLContext;)Z" display
      context)))
(java-class "Landroid/opengl/GLSurfaceView$DefaultWindowSurfaceFactory;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;")
    :access (:private :static) :source "android/opengl/GLSurfaceView.java"
    :outer "Landroid/opengl/GLSurfaceView;")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createWindowSurface"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;Ljava/lang/Object;)Ljavax/microedition/khronos/egl/EGLSurface;"
      (egl display config native-window) (:public)
    (java-return (dex-invoke-interface egl "Ljavax/microedition/khronos/egl/EGL10;" "eglCreateWindowSurface"
                   "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;Ljava/lang/Object;[I)Ljavax/microedition/khronos/egl/EGLSurface;"
                   display config native-window 0)))
  (:method "destroySurface"
      "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)V"
      (egl display surface) (:public)
    (dex-invoke-interface egl "Ljavax/microedition/khronos/egl/EGL10;" "eglDestroySurface"
      "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)Z" display
      surface)))
(java-class "Landroid/opengl/GLSurfaceView$GLThread;"
  (:super "Ljava/lang/Thread;" :access (:private) :source "android/opengl/GLSurfaceView.java"
    :outer "Landroid/opengl/GLSurfaceView;")
  (:field "this$0" "Landroid/opengl/GLSurfaceView;" (:final :synthetic))
  (:field "egl" "Ljavax/microedition/khronos/egl/EGL10;" (:private))
  (:field "display" "Ljavax/microedition/khronos/egl/EGLDisplay;" (:private))
  (:field "config" "Ljavax/microedition/khronos/egl/EGLConfig;" (:private))
  (:field "context" "Ljavax/microedition/khronos/egl/EGLContext;" (:private))
  (:field "surface" "Ljavax/microedition/khronos/egl/EGLSurface;" (:private))
  (:field "gl" "Ljavax/microedition/khronos/opengles/GL10;" (:private))
  (:method "<init>" "(Landroid/opengl/GLSurfaceView;)V" (%outer) (:constructor)
    (java-set-field "this$0" "Landroid/opengl/GLSurfaceView;" %outer)
    (dex-invoke-direct this "Ljava/lang/Thread;" "<init>" "(Ljava/lang/String;)V"
      (dex-const-string "GLThread")))
  (:method "run" "()V" () (:public)
    (dex-try
      (dex-invoke-direct this :self "loop" "()V")
      (:catch ("Ljava/lang/InterruptedException;") e)
      (:finally
        (dex-invoke-direct this :self "releaseSurface" "()V")
        (dex-invoke-direct this :self "releaseContext" "()V"))))
  (:method "releaseSurface" "()V" () (:private)
    (when (dex-if-nez (java-field "surface" "Ljavax/microedition/khronos/egl/EGLSurface;"))
      (progn
        (dex-invoke-interface (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
          "Ljavax/microedition/khronos/egl/EGL10;" "eglMakeCurrent"
          "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;Ljavax/microedition/khronos/egl/EGLSurface;Ljavax/microedition/khronos/egl/EGLContext;)Z"
          (java-field "display" "Ljavax/microedition/khronos/egl/EGLDisplay;")
          (dex-sget-object "Ljavax/microedition/khronos/egl/EGL10;" "EGL_NO_SURFACE"
            "Ljavax/microedition/khronos/egl/EGLSurface;")
          (dex-sget-object "Ljavax/microedition/khronos/egl/EGL10;" "EGL_NO_SURFACE"
            "Ljavax/microedition/khronos/egl/EGLSurface;")
          (dex-sget-object "Ljavax/microedition/khronos/egl/EGL10;" "EGL_NO_CONTEXT"
            "Ljavax/microedition/khronos/egl/EGLContext;"))
        (dex-invoke-interface
          (dex-iget-object (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
            "Landroid/opengl/GLSurfaceView;" "surfaceFactory"
            "Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;")
          "Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;" "destroySurface"
          "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)V"
          (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
          (java-field "display" "Ljavax/microedition/khronos/egl/EGLDisplay;")
          (java-field "surface" "Ljavax/microedition/khronos/egl/EGLSurface;"))
        (java-set-field "surface" "Ljavax/microedition/khronos/egl/EGLSurface;" 0))))
  (:method "releaseContext" "()V" () (:private)
    (when (dex-if-nez (java-field "context" "Ljavax/microedition/khronos/egl/EGLContext;"))
      (progn
        (dex-invoke-interface
          (dex-iget-object (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
            "Landroid/opengl/GLSurfaceView;" "contextFactory"
            "Landroid/opengl/GLSurfaceView$EGLContextFactory;")
          "Landroid/opengl/GLSurfaceView$EGLContextFactory;" "destroyContext"
          "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLContext;)V"
          (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
          (java-field "display" "Ljavax/microedition/khronos/egl/EGLDisplay;")
          (java-field "context" "Ljavax/microedition/khronos/egl/EGLContext;"))
        (java-set-field "context" "Ljavax/microedition/khronos/egl/EGLContext;" 0))))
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
                      (let ((%monitor-3 (dex-iget-object
                                          (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                          "Landroid/opengl/GLSurfaceView;" "lock" "Ljava/lang/Object;")))
                        (dex-monitor-enter %monitor-3)
                        (unwind-protect
                          (progn
                            (java-loop (t)
                              (when (dex-if-nez (dex-iget-boolean
                                                  (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                                  "Landroid/opengl/GLSurfaceView;" "exiting" "Z"))
                                (java-return))
                              (when (not (dex-if-nez (dex-invoke-virtual
                                                       (dex-iget-object
                                                         (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                                         "Landroid/opengl/GLSurfaceView;" "events"
                                                         "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                                                       "isEmpty" "()Z")))
                                (progn
                                  (setq event (dex-check-cast "Ljava/lang/Runnable;"
                                                (dex-invoke-virtual
                                                  (dex-iget-object
                                                    (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                                    "Landroid/opengl/GLSurfaceView;" "events"
                                                    "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
                                                  "(I)Ljava/lang/Object;" 0)))
                                  (return-from break)))
                              (let ((ready (b2i (and
                                                  (and
                                                    (and
                                                      (dex-if-nez (dex-iget-boolean
                                                                    (java-field "this$0"
                                                                      "Landroid/opengl/GLSurfaceView;")
                                                                    "Landroid/opengl/GLSurfaceView;"
                                                                    "hasSurface" "Z"))
                                                      (not (dex-if-nez (dex-iget-boolean
                                                                         (java-field "this$0"
                                                                           "Landroid/opengl/GLSurfaceView;")
                                                                         "Landroid/opengl/GLSurfaceView;"
                                                                         "paused" "Z"))))
                                                    (dex-if-gtz (dex-iget
                                                                  (java-field "this$0"
                                                                    "Landroid/opengl/GLSurfaceView;")
                                                                  "Landroid/opengl/GLSurfaceView;" "width" "I")))
                                                  (dex-if-gtz (dex-iget
                                                                (java-field "this$0"
                                                                  "Landroid/opengl/GLSurfaceView;")
                                                                "Landroid/opengl/GLSurfaceView;" "height" "I"))))))
                                (when (and
                                        (not (dex-if-nez ready))
                                        (dex-if-nez (java-field "surface"
                                                      "Ljavax/microedition/khronos/egl/EGLSurface;")))
                                  (dex-invoke-direct this :self "releaseSurface" "()V"))
                                (when (and
                                        (and
                                          (dex-if-nez (dex-iget-boolean
                                                        (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                                        "Landroid/opengl/GLSurfaceView;" "paused" "Z"))
                                          (not (dex-if-nez (dex-iget-boolean
                                                             (java-field "this$0"
                                                               "Landroid/opengl/GLSurfaceView;")
                                                             "Landroid/opengl/GLSurfaceView;"
                                                             "preserveContext" "Z"))))
                                        (dex-if-nez (java-field "context"
                                                      "Ljavax/microedition/khronos/egl/EGLContext;")))
                                  (progn
                                    (dex-invoke-direct this :self "releaseContext" "()V")
                                    (setq created-context 0)))
                                (when (and
                                        (dex-if-nez ready)
                                        (or
                                          (or
                                            (dex-if-eq
                                              (dex-iget (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                                "Landroid/opengl/GLSurfaceView;" "renderMode" "I")
                                              (dex-sget "Landroid/opengl/GLSurfaceView;"
                                                "RENDERMODE_CONTINUOUSLY" "I"))
                                            (dex-if-nez (dex-iget-boolean
                                                          (java-field "this$0"
                                                            "Landroid/opengl/GLSurfaceView;")
                                                          "Landroid/opengl/GLSurfaceView;" "renderRequested"
                                                          "Z")))
                                          (dex-if-nez (dex-iget-boolean
                                                        (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                                        "Landroid/opengl/GLSurfaceView;" "sizeChanged" "Z"))))
                                  (progn
                                    (setq draw 1)
                                    (setq changed (dex-iget-boolean
                                                    (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                                    "Landroid/opengl/GLSurfaceView;" "sizeChanged" "Z"))
                                    (let* ((%object-6 (java-field "this$0" "Landroid/opengl/GLSurfaceView;")))
                                      (dex-iput-boolean %object-6 "Landroid/opengl/GLSurfaceView;"
                                        "sizeChanged" "Z" 0))
                                    (let* ((%object-7 (java-field "this$0" "Landroid/opengl/GLSurfaceView;")))
                                      (dex-iput-boolean %object-7 "Landroid/opengl/GLSurfaceView;"
                                        "renderRequested" "Z" 0))
                                    (return-from break)))
                                (dex-invoke-virtual
                                  (dex-iget-object (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                    "Landroid/opengl/GLSurfaceView;" "lock" "Ljava/lang/Object;")
                                  "Ljava/lang/Object;" "wait" "()V")))
                            (setq w (dex-iget (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                      "Landroid/opengl/GLSurfaceView;" "width" "I"))
                            (setq h (dex-iget (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                      "Landroid/opengl/GLSurfaceView;" "height" "I")))
                          (dex-monitor-exit %monitor-3)))
                      (when (dex-if-nez event)
                        (progn
                          (dex-invoke-interface event "Ljava/lang/Runnable;" "run" "()V")
                          (return-from continue)))
                      (when (dex-if-eqz (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;"))
                        (progn
                          (java-set-field "egl" "Ljavax/microedition/khronos/egl/EGL10;"
                            (dex-check-cast "Ljavax/microedition/khronos/egl/EGL10;"
                              (dex-invoke-static "Ljavax/microedition/khronos/egl/EGLContext;" "getEGL"
                                "()Ljavax/microedition/khronos/egl/EGL;")))
                          (java-set-field "display" "Ljavax/microedition/khronos/egl/EGLDisplay;"
                            (dex-invoke-interface (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
                              "Ljavax/microedition/khronos/egl/EGL10;" "eglGetDisplay"
                              "(Ljava/lang/Object;)Ljavax/microedition/khronos/egl/EGLDisplay;"
                              (dex-sget-object "Ljavax/microedition/khronos/egl/EGL10;" "EGL_DEFAULT_DISPLAY"
                                "Ljava/lang/Object;")))
                          (when (not (dex-if-nez (dex-invoke-interface
                                                   (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
                                                   "Ljavax/microedition/khronos/egl/EGL10;" "eglInitialize"
                                                   "(Ljavax/microedition/khronos/egl/EGLDisplay;[I)Z"
                                                   (java-field "display"
                                                     "Ljavax/microedition/khronos/egl/EGLDisplay;")
                                                   (dex-new-array "[I" 2))))
                            (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                                         (dex-const-string "eglInitialize failed"))))
                          (java-set-field "config" "Ljavax/microedition/khronos/egl/EGLConfig;"
                            (dex-invoke-interface
                              (dex-iget-object (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                "Landroid/opengl/GLSurfaceView;" "configChooser"
                                "Landroid/opengl/GLSurfaceView$EGLConfigChooser;")
                              "Landroid/opengl/GLSurfaceView$EGLConfigChooser;" "chooseConfig"
                              "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;)Ljavax/microedition/khronos/egl/EGLConfig;"
                              (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
                              (java-field "display" "Ljavax/microedition/khronos/egl/EGLDisplay;")))))
                      (when (dex-if-eqz (java-field "context" "Ljavax/microedition/khronos/egl/EGLContext;"))
                        (progn
                          (java-set-field "context" "Ljavax/microedition/khronos/egl/EGLContext;"
                            (dex-invoke-interface
                              (dex-iget-object (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                "Landroid/opengl/GLSurfaceView;" "contextFactory"
                                "Landroid/opengl/GLSurfaceView$EGLContextFactory;")
                              "Landroid/opengl/GLSurfaceView$EGLContextFactory;" "createContext"
                              "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;)Ljavax/microedition/khronos/egl/EGLContext;"
                              (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
                              (java-field "display" "Ljavax/microedition/khronos/egl/EGLDisplay;")
                              (java-field "config" "Ljavax/microedition/khronos/egl/EGLConfig;")))
                          (when (dex-if-eqz (java-field "context"
                                              "Ljavax/microedition/khronos/egl/EGLContext;"))
                            (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                                         (java-string "createContext failed: "
                                           ("I" (dex-invoke-interface
                                                  (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
                                                  "Ljavax/microedition/khronos/egl/EGL10;" "eglGetError" "()I"))))))
                          (let ((g (dex-invoke-virtual
                                     (java-field "context" "Ljavax/microedition/khronos/egl/EGLContext;")
                                     "Ljavax/microedition/khronos/egl/EGLContext;" "getGL"
                                     "()Ljavax/microedition/khronos/opengles/GL;")))
                            (when (dex-if-nez (dex-iget-object
                                                (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                                "Landroid/opengl/GLSurfaceView;" "wrapper"
                                                "Landroid/opengl/GLSurfaceView$GLWrapper;"))
                              (setq g (dex-invoke-interface
                                        (dex-iget-object
                                          (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                          "Landroid/opengl/GLSurfaceView;" "wrapper"
                                          "Landroid/opengl/GLSurfaceView$GLWrapper;")
                                        "Landroid/opengl/GLSurfaceView$GLWrapper;" "wrap"
                                        "(Ljavax/microedition/khronos/opengles/GL;)Ljavax/microedition/khronos/opengles/GL;"
                                        g)))
                            (java-set-field "gl" "Ljavax/microedition/khronos/opengles/GL10;"
                              (if (java-instance gl10 "Ljavax/microedition/khronos/opengles/GL10;" g) gl10 0))
                            (setq created-context 1))))
                      (when (dex-if-eqz (java-field "surface" "Ljavax/microedition/khronos/egl/EGLSurface;"))
                        (progn
                          (java-set-field "surface" "Ljavax/microedition/khronos/egl/EGLSurface;"
                            (dex-invoke-interface
                              (dex-iget-object (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                "Landroid/opengl/GLSurfaceView;" "surfaceFactory"
                                "Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;")
                              "Landroid/opengl/GLSurfaceView$EGLWindowSurfaceFactory;" "createWindowSurface"
                              "(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLConfig;Ljava/lang/Object;)Ljavax/microedition/khronos/egl/EGLSurface;"
                              (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
                              (java-field "display" "Ljavax/microedition/khronos/egl/EGLDisplay;")
                              (java-field "config" "Ljavax/microedition/khronos/egl/EGLConfig;")
                              (dex-invoke-virtual (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                                "Landroid/opengl/GLSurfaceView;" "getHolder" "()Landroid/view/SurfaceHolder;")))
                          (when (dex-if-eqz (java-field "surface"
                                              "Ljavax/microedition/khronos/egl/EGLSurface;"))
                            (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                                         (java-string "createWindowSurface failed: "
                                           ("I" (dex-invoke-interface
                                                  (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
                                                  "Ljavax/microedition/khronos/egl/EGL10;" "eglGetError" "()I"))))))
                          (setq changed 1)))
                      (when (not (dex-if-nez (dex-invoke-interface
                                               (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
                                               "Ljavax/microedition/khronos/egl/EGL10;" "eglMakeCurrent"
                                               "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;Ljavax/microedition/khronos/egl/EGLSurface;Ljavax/microedition/khronos/egl/EGLContext;)Z"
                                               (java-field "display"
                                                 "Ljavax/microedition/khronos/egl/EGLDisplay;")
                                               (java-field "surface"
                                                 "Ljavax/microedition/khronos/egl/EGLSurface;")
                                               (java-field "surface"
                                                 "Ljavax/microedition/khronos/egl/EGLSurface;")
                                               (java-field "context"
                                                 "Ljavax/microedition/khronos/egl/EGLContext;"))))
                        (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                                     (java-string "eglMakeCurrent failed: "
                                       ("I" (dex-invoke-interface
                                              (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
                                              "Ljavax/microedition/khronos/egl/EGL10;" "eglGetError" "()I"))))))
                      (when (dex-if-nez created-context)
                        (progn
                          (dex-invoke-interface
                            (dex-iget-object (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                              "Landroid/opengl/GLSurfaceView;" "renderer"
                              "Landroid/opengl/GLSurfaceView$Renderer;")
                            "Landroid/opengl/GLSurfaceView$Renderer;" "onSurfaceCreated"
                            "(Ljavax/microedition/khronos/opengles/GL10;Ljavax/microedition/khronos/egl/EGLConfig;)V"
                            (java-field "gl" "Ljavax/microedition/khronos/opengles/GL10;")
                            (java-field "config" "Ljavax/microedition/khronos/egl/EGLConfig;"))
                          (setq created-context 0)
                          (setq changed 1)))
                      (when (dex-if-nez changed)
                        (dex-invoke-interface
                          (dex-iget-object (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                            "Landroid/opengl/GLSurfaceView;" "renderer"
                            "Landroid/opengl/GLSurfaceView$Renderer;")
                          "Landroid/opengl/GLSurfaceView$Renderer;" "onSurfaceChanged"
                          "(Ljavax/microedition/khronos/opengles/GL10;II)V"
                          (java-field "gl" "Ljavax/microedition/khronos/opengles/GL10;") w h))
                      (when (dex-if-nez draw)
                        (progn
                          (dex-invoke-interface
                            (dex-iget-object (java-field "this$0" "Landroid/opengl/GLSurfaceView;")
                              "Landroid/opengl/GLSurfaceView;" "renderer"
                              "Landroid/opengl/GLSurfaceView$Renderer;")
                            "Landroid/opengl/GLSurfaceView$Renderer;" "onDrawFrame"
                            "(Ljavax/microedition/khronos/opengles/GL10;)V"
                            (java-field "gl" "Ljavax/microedition/khronos/opengles/GL10;"))
                          (dex-invoke-interface (java-field "egl" "Ljavax/microedition/khronos/egl/EGL10;")
                            "Ljavax/microedition/khronos/egl/EGL10;" "eglSwapBuffers"
                            "(Ljavax/microedition/khronos/egl/EGLDisplay;Ljavax/microedition/khronos/egl/EGLSurface;)Z"
                            (java-field "display" "Ljavax/microedition/khronos/egl/EGLDisplay;")
                            (java-field "surface" "Ljavax/microedition/khronos/egl/EGLSurface;")))))))))))))))
