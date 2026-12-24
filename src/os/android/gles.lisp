;;;; gles.lisp - Guest EGL 1.5 & OpenGL ES 3.2 (libEGL.so / libGLESv2.so / libGLESv3.so)
;;;; HLE forwarding to xspe's host presenter.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Exposes EGL 1.5 and OpenGL ES 3.2 entry points via guest AArch64 trap stubs at
;;;; +gles-thunk-base+ (hook IDs 256..335). Shares the RGBA8888 clear/triangle rasterizer
;;;; in vulkan.lisp and forwards eglSwapBuffers directly to ANDROID-FRAME -> xspe's host
;;;; presenter (present:present-picture on both XSPE_GPU=vk and XSPE_GPU=sw).

(in-package :os.android)

(defconstant +gles-hook-base+   256)
(defconstant +gles-thunk-count+ 80) ; hook IDs 256..335

;; EGL 1.5 constants
(defconstant +egl-false+        0)
(defconstant +egl-true+         1)
(defconstant +egl-success+      #x3000)
(defconstant +egl-bad-alloc+    #x3003)
(defconstant +egl-bad-surface+  #x300D)
(defconstant +egl-none+         #x3038)
(defconstant +egl-vendor+       #x3053)
(defconstant +egl-version+      #x3054)
(defconstant +egl-extensions+   #x3055)
(defconstant +egl-height+       #x3056)
(defconstant +egl-width+        #x3057)
(defconstant +egl-client-apis+  #x308D)

;; GLES 3.2 constants
(defconstant +gl-no-error+              0)
(defconstant +gl-invalid-enum+          #x0500)
(defconstant +gl-invalid-value+         #x0501)
(defconstant +gl-invalid-operation+     #x0502)
(defconstant +gl-triangles+             4)
(defconstant +gl-triangle-strip+        5)
(defconstant +gl-triangle-fan+          6)
(defconstant +gl-scissor-test+          #x0C11)
(defconstant +gl-depth-test+            #x0B71)
(defconstant +gl-blend+                 #x0BE2)
(defconstant +gl-cull-face+             #x0B44)
(defconstant +gl-viewport-enum+         #x0BA2)
(defconstant +gl-max-texture-size+      #x0D33)
(defconstant +gl-unsigned-byte+         #x1401)
(defconstant +gl-unsigned-short+        #x1403)
(defconstant +gl-unsigned-int+          #x1405)
(defconstant +gl-vendor+                #x1F00)
(defconstant +gl-renderer+              #x1F01)
(defconstant +gl-version+               #x1F02)
(defconstant +gl-extensions+            #x1F03)
(defconstant +gl-color-buffer-bit+      #x4000)
(defconstant +gl-major-version+         #x821B)
(defconstant +gl-minor-version+         #x821C)
(defconstant +gl-max-vertex-attribs+    #x8869)
(defconstant +gl-array-buffer+          #x8892)
(defconstant +gl-element-array-buffer+  #x8893)
(defconstant +gl-array-buffer-binding+  #x8894)
(defconstant +gl-elem-buffer-binding+   #x8895)
(defconstant +gl-fragment-shader+       #x8B30)
(defconstant +gl-vertex-shader+         #x8B31)
(defconstant +gl-shader-type+           #x8B4F)
(defconstant +gl-compile-status+        #x8B81)
(defconstant +gl-link-status+           #x8B82)
(defconstant +gl-info-log-length+       #x8B84)
(defconstant +gl-attached-shaders+      #x8B85)
(defconstant +gl-shading-lang-version+  #x8B8C)
(defconstant +gl-current-program+       #x8B8D)

;; EGL 1.5 hook IDs (256..270)
(define-ids 256 +egl-get-display+ +egl-initialize+ +egl-choose-config+ +egl-create-window-surf+
  +egl-create-pbuffer-surf+ +egl-create-context+ +egl-make-current+ +egl-swap-buffers+ +egl-get-proc-addr+
  +egl-query-string+ +egl-get-error+ +egl-destroy-surface+ +egl-destroy-context+ +egl-terminate+
  +egl-query-surface+)

;; GLES 3.2 hook IDs (271..311)
(define-ids 271 +gl-get-string+ +gl-get-integerv+ +gl-get-error+ +gl-viewport+ +gl-scissor+ +gl-enable+
  +gl-disable+ +gl-clear-color+ +gl-clear+ +gl-gen-buffers+ +gl-bind-buffer+ +gl-buffer-data+
  +gl-buffer-sub-data+ +gl-delete-buffers+ +gl-gen-vaos+ +gl-bind-vao+ +gl-delete-vaos+ +gl-create-shader+
  +gl-shader-source+ +gl-compile-shader+ +gl-get-shaderiv+ +gl-delete-shader+ +gl-create-program+
  +gl-attach-shader+ +gl-link-program+ +gl-get-programiv+ +gl-use-program+ +gl-delete-program+
  +gl-get-uniform-loc+ +gl-uniform-1i+ +gl-uniform-1f+ +gl-uniform-4f+ +gl-uniform-4fv+ +gl-vertex-attrib-ptr+
  +gl-enable-vertex-attrib+ +gl-disable-vertex-attrib+ +gl-draw-arrays+ +gl-draw-elements+ +gl-read-pixels+
  +gl-finish+ +gl-flush+)

;; Static guest string offsets inside +gles-str-base+ (0x00238000)
(defconstant +gstr-egl-vendor+    0)
(defconstant +gstr-egl-version+   32)
(defconstant +gstr-egl-exts+      64)
(defconstant +gstr-egl-apis+      192)
(defconstant +gstr-gl-vendor+     224)
(defconstant +gstr-gl-renderer+   256)
(defconstant +gstr-gl-version+    320)
(defconstant +gstr-gl-glsl+       384)
(defconstant +gstr-gl-exts+       448)

;; Object pool bounds (0 = unused, 1-based handles)
(defconstant +gles-max-surfs+    16)
(defconstant +gles-max-bufs+     64)
(defconstant +gles-max-vaos+     32)
(defconstant +gles-max-shaders+  64)
(defconstant +gles-max-progs+    32)
(defconstant +gles-max-attribs+  8)

(declaim (type u64 *gles-calls*)
         (type u32 *gles-draw-count* *gles-swap-count* *egl-last-err* *gl-last-err*
                   *egl-cur-surf* *egl-cur-ctx* *gl-clear-rgba* *gl-uniform-rgba*
                   *gl-has-uniform-col* *gl-caps* *gl-vp-x* *gl-vp-y* *gl-vp-w* *gl-vp-h*
                   *gl-sc-x* *gl-sc-y* *gl-sc-w* *gl-sc-h*
                   *gl-array-buf* *gl-elem-buf* *gl-cur-vao* *gl-cur-prog*
                   *gl-attrib-mask* *gles-strs-init*)
         (type (simple-array (unsigned-byte 8) (16)) *egl-surf-used*)
         (type (simple-array (unsigned-byte 64) (16)) *egl-surf-va*)
         (type (simple-array (unsigned-byte 8) (64)) *gl-buf-used* *gl-sh-used*)
         (type (simple-array (unsigned-byte 32) (64)) *gl-sh-type*)
         (type (simple-array (unsigned-byte 8) (32)) *gl-vao-used*)
         (type (simple-array (unsigned-byte 64) (8)) *gl-attr-ptr*))

(defparameter *gles-calls* 0)
(defparameter *gles-draw-count* 0)
(defparameter *gles-swap-count* 0)
(defparameter *egl-last-err* +egl-success+)
(defparameter *gl-last-err* +gl-no-error+)
(defparameter *egl-cur-surf* 0)
(defparameter *egl-cur-ctx* 0)
(defparameter *gl-clear-rgba* #xFF000000)
(defparameter *gl-uniform-rgba* #xFFFFFFFF)
(defparameter *gl-has-uniform-col* 0)
(defparameter *gl-caps* 0)
(defparameter *gl-vp-x* 0)
(defparameter *gl-vp-y* 0)
(defparameter *gl-vp-w* 64)
(defparameter *gl-vp-h* 48)
(defparameter *gl-sc-x* 0)
(defparameter *gl-sc-y* 0)
(defparameter *gl-sc-w* 64)
(defparameter *gl-sc-h* 48)
(defparameter *gl-array-buf* 0)
(defparameter *gl-elem-buf* 0)
(defparameter *gl-cur-vao* 0)
(defparameter *gl-cur-prog* 0)
(defparameter *gl-attrib-mask* 0)
(defparameter *gles-strs-init* 0)

(defparameter *egl-surf-used* (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
(define-tables (16 32) *egl-surf-w* *egl-surf-h*)
(defparameter *egl-surf-va* (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0))

(defparameter *gl-buf-used* (make-array 64 :element-type '(unsigned-byte 8) :initial-element 0))
(define-tables (64 64) *gl-buf-va* *gl-buf-sz*)

(defparameter *gl-vao-used* (make-array 32 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *gl-sh-used* (make-array 64 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *gl-sh-type* (make-array 64 :element-type '(unsigned-byte 32) :initial-element 0))
(define-tables (64 8) *gl-sh-src* *gl-sh-ok*)

(define-tables (32 8) *gl-prog-used* *gl-prog-att* *gl-prog-ok*)

(define-tables (8 32) *gl-attr-buf* *gl-attr-size* *gl-attr-stride*)
(defparameter *gl-attr-ptr* (make-array 8 :element-type '(unsigned-byte 64) :initial-element 0))

(defun gles-init-strings ()
  (write-cstr-literal (+ +gles-str-base+ +gstr-egl-vendor+) "xspe")
  (write-cstr-literal (+ +gles-str-base+ +gstr-egl-version+) "1.5")
  (write-cstr-literal (+ +gles-str-base+ +gstr-egl-exts+)
                      "EGL_KHR_create_context EGL_ANDROID_image_native_buffer")
  (write-cstr-literal (+ +gles-str-base+ +gstr-egl-apis+) "OpenGL_ES")
  (write-cstr-literal (+ +gles-str-base+ +gstr-gl-vendor+) "xspe")
  (write-cstr-literal (+ +gles-str-base+ +gstr-gl-renderer+) "xspe Android GLES 3.2")
  (write-cstr-literal (+ +gles-str-base+ +gstr-gl-version+) "OpenGL ES 3.2 xspe")
  (write-cstr-literal (+ +gles-str-base+ +gstr-gl-glsl+) "OpenGL ES GLSL ES 3.20")
  (write-cstr-literal (+ +gles-str-base+ +gstr-gl-exts+) "")
  (setq *gles-strs-init* 1)
  nil)

(defun gles-reset ()
  (setq *gles-calls* 0
        *gles-draw-count* 0
        *gles-swap-count* 0
        *egl-last-err* +egl-success+
        *gl-last-err* +gl-no-error+
        *egl-cur-surf* 0
        *egl-cur-ctx* 0
        *gl-clear-rgba* #xFF000000
        *gl-uniform-rgba* #xFFFFFFFF
        *gl-has-uniform-col* 0
        *gl-caps* 0
        *gl-vp-x* 0
        *gl-vp-y* 0
        *gl-vp-w* 64
        *gl-vp-h* 48
        *gl-sc-x* 0
        *gl-sc-y* 0
        *gl-sc-w* 64
        *gl-sc-h* 48
        *gl-array-buf* 0
        *gl-elem-buf* 0
        *gl-cur-vao* 0
        *gl-cur-prog* 0
        *gl-attrib-mask* 0
        *gles-strs-init* 0)
  (dotimes (i 16)
    (setf (aref *egl-surf-used* i) 0
          (aref *egl-surf-w* i) 0
          (aref *egl-surf-h* i) 0
          (aref *egl-surf-va* i) 0))
  (dotimes (i 64)
    (setf (aref *gl-buf-used* i) 0
          (aref *gl-buf-va* i) 0
          (aref *gl-buf-sz* i) 0
          (aref *gl-sh-used* i) 0
          (aref *gl-sh-type* i) 0
          (aref *gl-sh-src* i) 0
          (aref *gl-sh-ok* i) 0))
  (dotimes (i 32)
    (setf (aref *gl-vao-used* i) 0
          (aref *gl-prog-used* i) 0
          (aref *gl-prog-att* i) 0
          (aref *gl-prog-ok* i) 0))
  (dotimes (i 8)
    (setf (aref *gl-attr-buf* i) 0
          (aref *gl-attr-size* i) 0
          (aref *gl-attr-stride* i) 0
          (aref *gl-attr-ptr* i) 0))
  nil)

(defun gles-thunk-addr (hook-id)
  (declare (type u32 hook-id))
  (+ +gles-thunk-base+ (* (wrap 64 (- hook-id +gles-hook-base+)) 8)))

(define-name-lookup gles-lookup-name (:default 0)
    "Map a guest NUL-terminated EGL 1.5 / GLES 3.2 function name to hook ID (256..311) or 0."
  (+egl-get-display+ "eglGetDisplay") (+egl-initialize+ "eglInitialize")
  (+egl-choose-config+ "eglChooseConfig") (+egl-create-window-surf+ "eglCreateWindowSurface")
  (+egl-create-pbuffer-surf+ "eglCreatePbufferSurface") (+egl-create-context+ "eglCreateContext")
  (+egl-make-current+ "eglMakeCurrent") (+egl-swap-buffers+ "eglSwapBuffers")
  (+egl-get-proc-addr+ "eglGetProcAddress") (+egl-query-string+ "eglQueryString")
  (+egl-get-error+ "eglGetError") (+egl-destroy-surface+ "eglDestroySurface")
  (+egl-destroy-context+ "eglDestroyContext") (+egl-terminate+ "eglTerminate")
  (+egl-query-surface+ "eglQuerySurface") (+gl-get-string+ "glGetString") (+gl-get-integerv+ "glGetIntegerv")
  (+gl-get-error+ "glGetError") (+gl-viewport+ "glViewport") (+gl-scissor+ "glScissor")
  (+gl-enable+ "glEnable") (+gl-disable+ "glDisable") (+gl-clear-color+ "glClearColor") (+gl-clear+ "glClear")
  (+gl-gen-buffers+ "glGenBuffers") (+gl-bind-buffer+ "glBindBuffer") (+gl-buffer-data+ "glBufferData")
  (+gl-buffer-sub-data+ "glBufferSubData") (+gl-delete-buffers+ "glDeleteBuffers")
  (+gl-gen-vaos+ "glGenVertexArrays") (+gl-bind-vao+ "glBindVertexArray")
  (+gl-delete-vaos+ "glDeleteVertexArrays") (+gl-create-shader+ "glCreateShader")
  (+gl-shader-source+ "glShaderSource") (+gl-compile-shader+ "glCompileShader")
  (+gl-get-shaderiv+ "glGetShaderiv") (+gl-delete-shader+ "glDeleteShader")
  (+gl-create-program+ "glCreateProgram") (+gl-attach-shader+ "glAttachShader")
  (+gl-link-program+ "glLinkProgram") (+gl-get-programiv+ "glGetProgramiv") (+gl-use-program+ "glUseProgram")
  (+gl-delete-program+ "glDeleteProgram") (+gl-get-uniform-loc+ "glGetUniformLocation")
  (+gl-uniform-1i+ "glUniform1i") (+gl-uniform-1f+ "glUniform1f") (+gl-uniform-4f+ "glUniform4f")
  (+gl-uniform-4fv+ "glUniform4fv") (+gl-vertex-attrib-ptr+ "glVertexAttribPointer")
  (+gl-enable-vertex-attrib+ "glEnableVertexAttribArray")
  (+gl-disable-vertex-attrib+ "glDisableVertexAttribArray") (+gl-draw-arrays+ "glDrawArrays")
  (+gl-draw-elements+ "glDrawElements") (+gl-read-pixels+ "glReadPixels") (+gl-finish+ "glFinish")
  (+gl-flush+ "glFlush"))

;; ---- Surface helpers ----

(defun egl-alloc-surface (attrib-va)
  "Allocate an RGBA8888 EGL surface, reading optional EGL_WIDTH/EGL_HEIGHT from ATTRIB-VA."
  (declare (type u64 attrib-va))
  (let ((w 64) (h 48))
    (declare (type u32 w h))
    (when (/= attrib-va 0)
      (dotimes (i 32)
        (let ((k (wmem-read 32 (+ attrib-va (* i 8)))))
          (declare (type u32 k))
          (when (= k +egl-none+) (return))
          (let ((v (wmem-read 32 (+ attrib-va (* i 8) 4))))
            (declare (type u32 v))
            (cond ((and (= k +egl-width+) (> v 0) (<= v 2160)) (setq w v))
                  ((and (= k +egl-height+) (> v 0) (<= v 3840)) (setq h v)))))))
    (dotimes (s +gles-max-surfs+ 0)
      (when (= (aref *egl-surf-used* s) 0)
        (let ((va (android-malloc (* (wrap 64 w) h 4))))
          (declare (type u64 va))
          (when (= va 0)
            (setq *egl-last-err* +egl-bad-alloc+)
            (return 0))
          (dotimes (k (* w h)) (wmem-write 32 (+ va (* k 4)) #xFF000000))
          (setf (aref *egl-surf-used* s) 1
                (aref *egl-surf-w* s) w
                (aref *egl-surf-h* s) h
                (aref *egl-surf-va* s) va)
          (return (+ s 1)))))))

;; ---- Vertex attribute resolution & triangle emission ----

(defun gl-attrib-addr (attr-idx vert-idx)
  "Return guest VA of attribute ATTR-IDX for vertex VERT-IDX, or 0 if unavailable."
  (declare (type u32 attr-idx vert-idx))
  (let* ((buf (aref *gl-attr-buf* attr-idx))
         (sz (aref *gl-attr-size* attr-idx))
         (st (aref *gl-attr-stride* attr-idx))
         (ptr (aref *gl-attr-ptr* attr-idx))
         (step (if (> st 0) st (* (max 1 sz) 4))))
    (declare (type u32 buf sz st step) (type u64 ptr))
    (if (and (>= buf 1) (<= buf +gles-max-bufs+))
        (let ((bva (aref *gl-buf-va* (- buf 1))))
          (declare (type u64 bva))
          (if (= bva 0) 0 (+ bva ptr (* (wrap 64 vert-idx) step))))
        (if (= ptr 0) 0 (+ ptr (* (wrap 64 vert-idx) step))))))

(defun gl-vert-screen-x (va)
  (declare (type u64 va))
  (+ (wrap 64 *gl-vp-x*) (ash (* (+ (vk-f32-to-fix16 (wmem-read 32 va)) 65536) *gl-vp-w*) -17)))

(defun gl-vert-screen-y (va)
  "OpenGL ES NDC +Y is top of viewport -> screen Y increases downward."
  (declare (type u64 va))
  (+ (wrap 64 *gl-vp-y*) (ash (* (- 65536 (vk-f32-to-fix16 (wmem-read 32 (+ va 4)))) *gl-vp-h*) -17)))

(defun gl-vert-color (vert-idx)
  "Resolve vertex RGBA8888 color from attrib 1 (if enabled), uniform color, or white."
  (declare (type u32 vert-idx))
  (cond ((logtest *gl-attrib-mask* 2)
         (let ((cva (gl-attrib-addr 1 vert-idx)))
           (declare (type u64 cva))
           (if (= cva 0)
               #xFFFFFFFF
               (let* ((sz (aref *gl-attr-size* 1))
                      (r (vk-f32-to-u8 (wmem-read 32 cva)))
                      (g (vk-f32-to-u8 (wmem-read 32 (+ cva 4))))
                      (b (vk-f32-to-u8 (wmem-read 32 (+ cva 8))))
                      (a (if (>= sz 4) (vk-f32-to-u8 (wmem-read 32 (+ cva 12))) 255)))
                 (declare (type u32 sz) (type u8 r g b a))
                 (logior r (ash g 8) (ash b 16) (ash a 24))))))
        ((/= *gl-has-uniform-col* 0) *gl-uniform-rgba*)
        (t #xFFFFFFFF)))

(defun gl-emit-tri-indices (sva sw sh i0 i1 i2)
  (declare (type u64 sva) (type u32 sw sh i0 i1 i2))
  (let ((p0 (gl-attrib-addr 0 i0))
        (p1 (gl-attrib-addr 0 i1))
        (p2 (gl-attrib-addr 0 i2)))
    (declare (type u64 p0 p1 p2))
    (when (and (/= p0 0) (/= p1 0) (/= p2 0))
      (vk-raster-tri sva sw sh
                     (gl-vert-screen-x p0) (gl-vert-screen-y p0)
                     (gl-vert-screen-x p1) (gl-vert-screen-y p1)
                     (gl-vert-screen-x p2) (gl-vert-screen-y p2)
                     (gl-vert-color i0))))
  nil)

(defun gl-read-index (base type idx)
  (declare (type u64 base) (type u32 type idx))
  (cond ((= type +gl-unsigned-byte+)  (wmem-read 8 (+ base idx)))
        ((= type +gl-unsigned-short+) (wmem-read 16 (+ base (* idx 2))))
        (t                            (wmem-read 32 (+ base (* idx 4))))))

(defun gl-draw-common (mode first count indexed idx-type idx-ptr)
  (declare (type u32 mode first count indexed idx-type) (type u64 idx-ptr))
  (setq *gles-draw-count* (+ *gles-draw-count* 1))
  (when (or (< *egl-cur-surf* 1) (> *egl-cur-surf* +gles-max-surfs+) (< count 3))
    (return-from gl-draw-common nil))
  (let* ((s (- *egl-cur-surf* 1))
         (sva (aref *egl-surf-va* s))
         (sw (aref *egl-surf-w* s))
         (sh (aref *egl-surf-h* s)))
    (declare (type u32 s sw sh) (type u64 sva))
    (when (or (= sva 0) (= sw 0) (= sh 0)) (return-from gl-draw-common nil))
    ;; Procedural fallback if attrib 0 is not enabled
    (when (not (logtest *gl-attrib-mask* 1))
      (let ((col (if (/= *gl-has-uniform-col* 0) *gl-uniform-rgba* #xFF00FF00)))
        (declare (type u32 col))
        (vk-raster-tri sva sw sh
                       (ash sw -1) (ash sh -2)
                       (ash sw -2) (- sh (ash sh -2))
                       (- sw (ash sw -2)) (- sh (ash sh -2))
                       col))
      (return-from gl-draw-common nil))
    (let ((ibase idx-ptr))
      (declare (type u64 ibase))
      (when (and (/= indexed 0) (>= *gl-elem-buf* 1) (<= *gl-elem-buf* +gles-max-bufs+))
        (let ((ebva (aref *gl-buf-va* (- *gl-elem-buf* 1))))
          (declare (type u64 ebva))
          (when (/= ebva 0) (setq ibase (+ ebva idx-ptr)))))
      (cond
        ((= mode +gl-triangles+)
         (let ((ntris (min (floor count 3) 256)))
           (declare (type u32 ntris))
           (dotimes (ti ntris)
             (let* ((k (* ti 3))
                    (i0 (if (/= indexed 0) (gl-read-index ibase idx-type k) (+ first k)))
                    (i1 (if (/= indexed 0) (gl-read-index ibase idx-type (+ k 1)) (+ first k 1)))
                    (i2 (if (/= indexed 0) (gl-read-index ibase idx-type (+ k 2)) (+ first k 2))))
               (declare (type u32 k i0 i1 i2))
               (gl-emit-tri-indices sva sw sh i0 i1 i2)))))
        ((= mode +gl-triangle-strip+)
         (let ((ntris (min (- count 2) 256)))
           (declare (type u32 ntris))
           (dotimes (ti ntris)
             (let ((i0 (if (/= indexed 0) (gl-read-index ibase idx-type ti) (+ first ti)))
                   (i1 (if (/= indexed 0) (gl-read-index ibase idx-type (+ ti 1)) (+ first ti 1)))
                   (i2 (if (/= indexed 0) (gl-read-index ibase idx-type (+ ti 2)) (+ first ti 2))))
               (declare (type u32 i0 i1 i2))
               (gl-emit-tri-indices sva sw sh i0 i1 i2)))))
        ((= mode +gl-triangle-fan+)
         (let ((ntris (min (- count 2) 256))
               (i0 (if (/= indexed 0) (gl-read-index ibase idx-type 0) first)))
           (declare (type u32 ntris i0))
           (dotimes (ti ntris)
             (let ((i1 (if (/= indexed 0) (gl-read-index ibase idx-type (+ ti 1)) (+ first ti 1)))
                   (i2 (if (/= indexed 0) (gl-read-index ibase idx-type (+ ti 2)) (+ first ti 2))))
               (declare (type u32 i1 i2))
               (gl-emit-tri-indices sva sw sh i0 i1 i2))))))))
  nil)

;; ---- Main EGL 1.5 / GLES 3.2 HLE dispatcher ----

(defun android-gles-call (hook-id a0 a1 a2 a3 a4 a5 a6 f0 f1 f2 f3)
  "Dispatch a guest EGL 1.5 / GLES 3.2 HLE hook call (X0..X6, S0..S3) and return X0."
  (declare (type u32 hook-id f0 f1 f2 f3) (type u64 a0 a1 a2 a3 a4 a5 a6))
  (setq *gles-calls* (+ *gles-calls* 1))
  (when (= *gles-strs-init* 0) (gles-init-strings))
  (case hook-id
    ;; ---- EGL 1.5 ----
    (#.+egl-get-display+ 1)
    (#.+egl-initialize+
     (when (/= a1 0) (wmem-write 32 a1 1))
     (when (/= a2 0) (wmem-write 32 a2 5))
     +egl-true+)
    (#.+egl-choose-config+
     ;; eglChooseConfig(dpy=a0, attribs=a1, configs=a2, config_size=a3, num_config=a4)
     (when (and (/= a2 0) (>= a3 1)) (wmem-write 64 a2 1))
     (when (/= a4 0) (wmem-write 32 a4 1))
     +egl-true+)
    (#.+egl-create-window-surf+
     ;; eglCreateWindowSurface(dpy=a0, cfg=a1, win=a2, attrib_list=a3)
     (egl-alloc-surface a3))
    (#.+egl-create-pbuffer-surf+
     ;; eglCreatePbufferSurface(dpy=a0, cfg=a1, attrib_list=a2)
     (egl-alloc-surface a2))
    (#.+egl-create-context+ 1)
    (#.+egl-make-current+
     ;; eglMakeCurrent(dpy=a0, draw=a1, read=a2, ctx=a3)
     (setq *egl-cur-surf* (wrap 32 a1)
           *egl-cur-ctx* (wrap 32 a3))
     (when (and (>= *egl-cur-surf* 1) (<= *egl-cur-surf* +gles-max-surfs+))
       (let ((s (- *egl-cur-surf* 1)))
         (declare (type u32 s))
         (setq *gl-vp-x* 0 *gl-vp-y* 0
               *gl-vp-w* (aref *egl-surf-w* s)
               *gl-vp-h* (aref *egl-surf-h* s)
               *gl-sc-x* 0 *gl-sc-y* 0
               *gl-sc-w* (aref *egl-surf-w* s)
               *gl-sc-h* (aref *egl-surf-h* s))))
     +egl-true+)
    (#.+egl-swap-buffers+
     ;; eglSwapBuffers(dpy=a0, surface=a1) -> publish surface to host presenter
     (let ((sh (if (and (>= a1 1) (<= a1 +gles-max-surfs+)) (wrap 32 a1) *egl-cur-surf*)))
       (declare (type u32 sh))
       (when (or (< sh 1) (> sh +gles-max-surfs+) (= (aref *egl-surf-used* (- sh 1)) 0))
         (setq *egl-last-err* +egl-bad-surface+)
         (return-from android-gles-call +egl-false+))
       (let ((s (- sh 1)))
         (declare (type u32 s))
         (setq *fb-addr* (aref *egl-surf-va* s)
               *fb-w* (aref *egl-surf-w* s)
               *fb-h* (aref *egl-surf-h* s)
               *fb-stride* (aref *egl-surf-w* s)
               *fb-fmt* +fb-fmt-rgba8888+
               *fb-enabled* 1
               *gles-swap-count* (+ *gles-swap-count* 1)
               *present-count* (+ *present-count* 1)
               *frames* (+ *frames* 1)
               *frame-done* 1)
         (android-frame)
         +egl-true+)))
    (#.+egl-get-proc-addr+
     (if (= a0 0)
         0
         (let ((id (gles-lookup-name a0)))
           (declare (type u32 id))
           (if (= id 0) 0 (gles-thunk-addr id)))))
    (#.+egl-query-string+
     (let ((name (wrap 32 a1)))
       (declare (type u32 name))
       (cond ((= name +egl-vendor+)      (+ +gles-str-base+ +gstr-egl-vendor+))
             ((= name +egl-version+)     (+ +gles-str-base+ +gstr-egl-version+))
             ((= name +egl-extensions+)  (+ +gles-str-base+ +gstr-egl-exts+))
             ((= name +egl-client-apis+) (+ +gles-str-base+ +gstr-egl-apis+))
             (t 0))))
    (#.+egl-get-error+
     (let ((e *egl-last-err*))
       (declare (type u32 e))
       (setq *egl-last-err* +egl-success+)
       e))
    (#.+egl-destroy-surface+
     (when (and (>= a1 1) (<= a1 +gles-max-surfs+))
       (let ((s (wrap 32 (- a1 1))))
         (declare (type u32 s))
         (when (/= (aref *egl-surf-va* s) 0) (android-free (aref *egl-surf-va* s)))
         (setf (aref *egl-surf-used* s) 0 (aref *egl-surf-va* s) 0)))
     +egl-true+)
    ((#.+egl-destroy-context+ #.+egl-terminate+) +egl-true+)
    (#.+egl-query-surface+
     ;; eglQuerySurface(dpy=a0, surf=a1, attr=a2, value=a3)
     (when (and (>= a1 1) (<= a1 +gles-max-surfs+) (/= a3 0))
       (let ((s (wrap 32 (- a1 1)))
             (attr (wrap 32 a2)))
         (declare (type u32 s attr))
         (cond ((= attr +egl-width+)  (wmem-write 32 a3 (aref *egl-surf-w* s)))
               ((= attr +egl-height+) (wmem-write 32 a3 (aref *egl-surf-h* s))))))
     +egl-true+)

    ;; ---- GLES 3.2 ----
    (#.+gl-get-string+
     (let ((name (wrap 32 a0)))
       (declare (type u32 name))
       (cond ((= name +gl-vendor+)               (+ +gles-str-base+ +gstr-gl-vendor+))
             ((= name +gl-renderer+)             (+ +gles-str-base+ +gstr-gl-renderer+))
             ((= name +gl-version+)              (+ +gles-str-base+ +gstr-gl-version+))
             ((= name +gl-shading-lang-version+) (+ +gles-str-base+ +gstr-gl-glsl+))
             ((= name +gl-extensions+)           (+ +gles-str-base+ +gstr-gl-exts+))
             (t 0))))
    (#.+gl-get-integerv+
     (when (/= a1 0)
       (let ((pname (wrap 32 a0)))
         (declare (type u32 pname))
         (cond ((= pname +gl-major-version+)        (wmem-write 32 a1 3))
               ((= pname +gl-minor-version+)        (wmem-write 32 a1 2))
               ((= pname +gl-max-texture-size+)     (wmem-write 32 a1 4096))
               ((= pname +gl-max-vertex-attribs+)   (wmem-write 32 a1 16))
               ((= pname +gl-array-buffer-binding+) (wmem-write 32 a1 *gl-array-buf*))
               ((= pname +gl-elem-buffer-binding+)  (wmem-write 32 a1 *gl-elem-buf*))
               ((= pname +gl-current-program+)      (wmem-write 32 a1 *gl-cur-prog*))
               ((= pname +gl-viewport-enum+)
                (wmem-write 32 (+ a1 0) *gl-vp-x*)
                (wmem-write 32 (+ a1 4) *gl-vp-y*)
                (wmem-write 32 (+ a1 8) *gl-vp-w*)
                (wmem-write 32 (+ a1 12) *gl-vp-h*)))))
     0)
    (#.+gl-get-error+
     (let ((e *gl-last-err*))
       (declare (type u32 e))
       (setq *gl-last-err* +gl-no-error+)
       e))
    (#.+gl-viewport+
     (setq *gl-vp-x* (wrap 32 a0) *gl-vp-y* (wrap 32 a1)
           *gl-vp-w* (max 1 (min 2160 (wrap 32 a2)))
           *gl-vp-h* (max 1 (min 3840 (wrap 32 a3))))
     0)
    (#.+gl-scissor+
     (setq *gl-sc-x* (wrap 32 a0) *gl-sc-y* (wrap 32 a1)
           *gl-sc-w* (min 2160 (wrap 32 a2))
           *gl-sc-h* (min 3840 (wrap 32 a3)))
     0)
    (#.+gl-enable+
     (let ((cap (wrap 32 a0)))
       (declare (type u32 cap))
       (cond ((= cap +gl-scissor-test+) (setq *gl-caps* (logior *gl-caps* 1)))
             ((= cap +gl-depth-test+)   (setq *gl-caps* (logior *gl-caps* 2)))
             ((= cap +gl-blend+)        (setq *gl-caps* (logior *gl-caps* 4)))
             ((= cap +gl-cull-face+)    (setq *gl-caps* (logior *gl-caps* 8)))))
     0)
    (#.+gl-disable+
     (let ((cap (wrap 32 a0)))
       (declare (type u32 cap))
       (cond ((= cap +gl-scissor-test+) (setq *gl-caps* (logand *gl-caps* (lognot 1))))
             ((= cap +gl-depth-test+)   (setq *gl-caps* (logand *gl-caps* (lognot 2))))
             ((= cap +gl-blend+)        (setq *gl-caps* (logand *gl-caps* (lognot 4))))
             ((= cap +gl-cull-face+)    (setq *gl-caps* (logand *gl-caps* (lognot 8))))))
     0)
    (#.+gl-clear-color+
     (let ((r (vk-f32-to-u8 f0))
           (g (vk-f32-to-u8 f1))
           (b (vk-f32-to-u8 f2))
           (a (vk-f32-to-u8 f3)))
       (declare (type u8 r g b a))
       (setq *gl-clear-rgba* (logior r (ash g 8) (ash b 16) (ash a 24))))
     0)
    (#.+gl-clear+
     (when (and (logtest a0 +gl-color-buffer-bit+)
                (>= *egl-cur-surf* 1) (<= *egl-cur-surf* +gles-max-surfs+))
       (let* ((s (- *egl-cur-surf* 1))
              (sva (aref *egl-surf-va* s))
              (sw (aref *egl-surf-w* s))
              (sh (aref *egl-surf-h* s)))
         (declare (type u32 s sw sh) (type u64 sva))
         (when (/= sva 0)
           (if (logtest *gl-caps* 1)
               ;; OpenGL scissor y is from bottom-left -> top-down y0 = sh - (sc_y + sc_h)
               (let* ((ytop (if (> (+ *gl-sc-y* *gl-sc-h*) sh) 0 (- sh (+ *gl-sc-y* *gl-sc-h*))))
                      (rw (min *gl-sc-w* (if (> sw *gl-sc-x*) (- sw *gl-sc-x*) 0)))
                      (rh (min *gl-sc-h* (if (> sh ytop) (- sh ytop) 0))))
                 (declare (type u32 ytop rw rh))
                 (vk-clear-rect sva sw *gl-sc-x* ytop rw rh *gl-clear-rgba*))
               (vk-clear-rect sva sw 0 0 sw sh *gl-clear-rgba*)))))
     0)
    (#.+gl-gen-buffers+
     (when (/= a1 0)
       (let ((n (min (wrap 32 a0) +gles-max-bufs+)))
         (declare (type u32 n))
         (dotimes (k n)
           (let ((id 0))
             (declare (type u32 id))
             (dotimes (i +gles-max-bufs+)
               (when (= (aref *gl-buf-used* i) 0)
                 (setf (aref *gl-buf-used* i) 1 (aref *gl-buf-va* i) 0 (aref *gl-buf-sz* i) 0)
                 (setq id (+ i 1))
                 (return)))
             (wmem-write 32 (+ a1 (* k 4)) id)))))
     0)
    (#.+gl-bind-buffer+
     (let ((tgt (wrap 32 a0)) (buf (wrap 32 a1)))
       (declare (type u32 tgt buf))
       (cond ((= tgt +gl-array-buffer+)         (setq *gl-array-buf* buf))
             ((= tgt +gl-element-array-buffer+) (setq *gl-elem-buf* buf))))
     0)
    (#.+gl-buffer-data+
     ;; glBufferData(target=a0, size=a1, data=a2, usage=a3)
     (let* ((tgt (wrap 32 a0))
            (buf (if (= tgt +gl-element-array-buffer+) *gl-elem-buf* *gl-array-buf*))
            (sz (min a1 #x01000000)))
       (declare (type u32 tgt buf) (type u64 sz))
       (when (and (>= buf 1) (<= buf +gles-max-bufs+) (> sz 0))
         (let* ((idx (- buf 1))
                (va (android-malloc sz)))
           (declare (type u32 idx) (type u64 va))
           (when (/= va 0)
             (when (/= (aref *gl-buf-va* idx) 0) (android-free (aref *gl-buf-va* idx)))
             (setf (aref *gl-buf-va* idx) va (aref *gl-buf-sz* idx) sz)
             (when (/= a2 0)
               (dotimes (i (wrap 32 sz))
                 (wmem-write 8 (+ va i) (wmem-read 8 (+ a2 i)))))))))
     0)
    (#.+gl-buffer-sub-data+
     ;; glBufferSubData(target=a0, offset=a1, size=a2, data=a3)
     (let* ((tgt (wrap 32 a0))
            (buf (if (= tgt +gl-element-array-buffer+) *gl-elem-buf* *gl-array-buf*)))
       (declare (type u32 tgt buf))
       (when (and (>= buf 1) (<= buf +gles-max-bufs+) (/= a3 0))
         (let* ((idx (- buf 1))
                (va (aref *gl-buf-va* idx))
                (bsz (aref *gl-buf-sz* idx)))
           (declare (type u32 idx) (type u64 va bsz))
           (when (and (/= va 0) (<= (+ a1 a2) bsz))
             (dotimes (i (wrap 32 a2))
               (wmem-write 8 (+ va a1 i) (wmem-read 8 (+ a3 i))))))))
     0)
    (#.+gl-delete-buffers+
     (when (/= a1 0)
       (dotimes (k (min (wrap 32 a0) +gles-max-bufs+))
         (let ((id (wmem-read 32 (+ a1 (* k 4)))))
           (declare (type u32 id))
           (when (and (>= id 1) (<= id +gles-max-bufs+))
             (let ((idx (- id 1)))
               (declare (type u32 idx))
               (when (/= (aref *gl-buf-va* idx) 0) (android-free (aref *gl-buf-va* idx)))
               (setf (aref *gl-buf-used* idx) 0 (aref *gl-buf-va* idx) 0 (aref *gl-buf-sz* idx) 0))))))
     0)
    (#.+gl-gen-vaos+
     (when (/= a1 0)
       (dotimes (k (min (wrap 32 a0) +gles-max-vaos+))
         (let ((id 0))
           (declare (type u32 id))
           (dotimes (i +gles-max-vaos+)
             (when (= (aref *gl-vao-used* i) 0)
               (setf (aref *gl-vao-used* i) 1)
               (setq id (+ i 1))
               (return)))
           (wmem-write 32 (+ a1 (* k 4)) id))))
     0)
    (#.+gl-bind-vao+
     (setq *gl-cur-vao* (wrap 32 a0))
     0)
    (#.+gl-delete-vaos+
     (when (/= a1 0)
       (dotimes (k (min (wrap 32 a0) +gles-max-vaos+))
         (let ((id (wmem-read 32 (+ a1 (* k 4)))))
           (declare (type u32 id))
           (when (and (>= id 1) (<= id +gles-max-vaos+))
             (setf (aref *gl-vao-used* (- id 1)) 0)))))
     0)
    (#.+gl-create-shader+
     (dotimes (i +gles-max-shaders+ 0)
       (when (= (aref *gl-sh-used* i) 0)
         (setf (aref *gl-sh-used* i) 1
               (aref *gl-sh-type* i) (wrap 32 a0)
               (aref *gl-sh-src* i) 0
               (aref *gl-sh-ok* i) 0)
         (return (+ i 1)))))
    (#.+gl-shader-source+
     (when (and (>= a0 1) (<= a0 +gles-max-shaders+) (> a1 0) (/= a2 0))
       (setf (aref *gl-sh-src* (wrap 32 (- a0 1))) 1))
     0)
    (#.+gl-compile-shader+
     (when (and (>= a0 1) (<= a0 +gles-max-shaders+))
       (let ((idx (wrap 32 (- a0 1))))
         (declare (type u32 idx))
         (when (and (= (aref *gl-sh-used* idx) 1) (= (aref *gl-sh-src* idx) 1))
           (setf (aref *gl-sh-ok* idx) 1))))
     0)
    (#.+gl-get-shaderiv+
     (when (and (>= a0 1) (<= a0 +gles-max-shaders+) (/= a2 0))
       (let ((idx (wrap 32 (- a0 1)))
             (pname (wrap 32 a1)))
         (declare (type u32 idx pname))
         (cond ((= pname +gl-compile-status+)  (wmem-write 32 a2 (aref *gl-sh-ok* idx)))
               ((= pname +gl-shader-type+)     (wmem-write 32 a2 (aref *gl-sh-type* idx)))
               ((= pname +gl-info-log-length+) (wmem-write 32 a2 0)))))
     0)
    (#.+gl-delete-shader+
     (when (and (>= a0 1) (<= a0 +gles-max-shaders+))
       (setf (aref *gl-sh-used* (wrap 32 (- a0 1))) 0))
     0)
    (#.+gl-create-program+
     (dotimes (i +gles-max-progs+ 0)
       (when (= (aref *gl-prog-used* i) 0)
         (setf (aref *gl-prog-used* i) 1
               (aref *gl-prog-att* i) 0
               (aref *gl-prog-ok* i) 0)
         (return (+ i 1)))))
    (#.+gl-attach-shader+
     (when (and (>= a0 1) (<= a0 +gles-max-progs+))
       (let ((idx (wrap 32 (- a0 1))))
         (declare (type u32 idx))
         (setf (aref *gl-prog-att* idx) (wrap 8 (+ (aref *gl-prog-att* idx) 1)))))
     0)
    (#.+gl-link-program+
     (when (and (>= a0 1) (<= a0 +gles-max-progs+))
       (setf (aref *gl-prog-ok* (wrap 32 (- a0 1))) 1))
     0)
    (#.+gl-get-programiv+
     (when (and (>= a0 1) (<= a0 +gles-max-progs+) (/= a2 0))
       (let ((idx (wrap 32 (- a0 1)))
             (pname (wrap 32 a1)))
         (declare (type u32 idx pname))
         (cond ((= pname +gl-link-status+)      (wmem-write 32 a2 (aref *gl-prog-ok* idx)))
               ((= pname +gl-attached-shaders+) (wmem-write 32 a2 (aref *gl-prog-att* idx)))
               ((= pname +gl-info-log-length+)  (wmem-write 32 a2 0)))))
     0)
    (#.+gl-use-program+
     (setq *gl-cur-prog* (wrap 32 a0))
     0)
    (#.+gl-delete-program+
     (when (and (>= a0 1) (<= a0 +gles-max-progs+))
       (setf (aref *gl-prog-used* (wrap 32 (- a0 1))) 0))
     0)
    (#.+gl-get-uniform-loc+
     (if (or (< a0 1) (> a0 +gles-max-progs+) (= a1 0))
         #xFFFFFFFFFFFFFFFF
         (+ 1 (logand (wmem-fnv32-cstr a1) 15))))
    ((#.+gl-uniform-1i+ #.+gl-uniform-1f+) 0)
    (#.+gl-uniform-4f+
     (let ((r (vk-f32-to-u8 f0))
           (g (vk-f32-to-u8 f1))
           (b (vk-f32-to-u8 f2))
           (a (vk-f32-to-u8 f3)))
       (declare (type u8 r g b a))
       (setq *gl-uniform-rgba* (logior r (ash g 8) (ash b 16) (ash a 24))
             *gl-has-uniform-col* 1))
     0)
    (#.+gl-uniform-4fv+
     ;; glUniform4fv(loc=a0, count=a1, value=a2)
     (when (and (> a1 0) (/= a2 0))
       (setq *gl-uniform-rgba* (vk-pack-rgba a2)
             *gl-has-uniform-col* 1))
     0)
    (#.+gl-vertex-attrib-ptr+
     ;; glVertexAttribPointer(index=a0, size=a1, type=a2, norm=a3, stride=a4, pointer=a5)
     (when (< a0 +gles-max-attribs+)
       (let ((idx (wrap 32 a0)))
         (declare (type u32 idx))
         (setf (aref *gl-attr-buf* idx) *gl-array-buf*
               (aref *gl-attr-size* idx) (wrap 32 a1)
               (aref *gl-attr-stride* idx) (wrap 32 a4)
               (aref *gl-attr-ptr* idx) a5)))
     0)
    (#.+gl-enable-vertex-attrib+
     (when (< a0 +gles-max-attribs+)
       (setq *gl-attrib-mask* (logior *gl-attrib-mask* (ash 1 (wrap 32 a0)))))
     0)
    (#.+gl-disable-vertex-attrib+
     (when (< a0 +gles-max-attribs+)
       (setq *gl-attrib-mask* (logand *gl-attrib-mask* (lognot (ash 1 (wrap 32 a0))))))
     0)
    (#.+gl-draw-arrays+
     (gl-draw-common (wrap 32 a0) (wrap 32 a1) (wrap 32 a2) 0 0 0)
     0)
    (#.+gl-draw-elements+
     (gl-draw-common (wrap 32 a0) 0 (wrap 32 a1) 1 (wrap 32 a2) a3)
     0)
    (#.+gl-read-pixels+
     ;; glReadPixels(x=a0, y=a1, w=a2, h=a3, format=a4, type=a5, pixels=a6)
     ;; OpenGL ES bottom-left origin: GL row ry maps to top-down row (sh - 1 - (y + ry)).
     (when (and (>= *egl-cur-surf* 1) (<= *egl-cur-surf* +gles-max-surfs+) (/= a6 0))
       (let* ((s (- *egl-cur-surf* 1))
              (sva (aref *egl-surf-va* s))
              (sw (aref *egl-surf-w* s))
              (sh (aref *egl-surf-h* s))
              (rx (wrap 32 a0))
              (ry (wrap 32 a1))
              (rw (min (wrap 32 a2) sw))
              (rh (min (wrap 32 a3) sh)))
         (declare (type u32 s sw sh rx ry rw rh) (type u64 sva))
         (when (/= sva 0)
           (dotimes (row rh)
             (let ((gy (+ ry row)))
               (declare (type u32 gy))
               (when (< gy sh)
                 (let ((sy (- (- sh 1) gy)))
                   (declare (type u32 sy))
                   (dotimes (col rw)
                     (let ((gx (+ rx col)))
                       (declare (type u32 gx))
                       (when (< gx sw)
                         (let ((px (wmem-read 32 (+ sva (* (wrap 64 (+ (* sy sw) gx)) 4)))))
                           (declare (type u32 px))
                           (wmem-write 32 (+ a6 (* (wrap 64 (+ (* row rw) col)) 4)) px))))))))))))
     0)
    ((#.+gl-finish+ #.+gl-flush+) 0)
    (t 0)))
