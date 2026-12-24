;;;; limits.lisp - Vulkan limits, features and extensions as build-time constants.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A build is made for one system (README, docs/design.md): its Vulkan
;;;; limits are facts of the build, never queried at run time.
;;;;
;;;;   (vk-limit max-push-constants-size)       ; -> 256 on a GT 1030, 128 by the 1.3 spec
;;;;   (vk-limit max-compute-work-group-size 2) ; -> one element of an array limit
;;;;   (vk-feature sampler-anisotropy)          ; -> t or nil
;;;;   (vk-extension "VK_KHR_push_descriptor")  ; -> t or nil
;;;;
;;;; Each is a macro: it expands to the value, so ctil folds it and a test of
;;;; it keeps only the live branch. The names are the registry's members in
;;;; Lisp spelling (maxPushConstantsSize -> max-push-constants-size); an
;;;; unknown name is an error at expansion.
;;;;
;;;; gen/limits.lisp (tools/isagen/vklimits.cmake, from Khronos's Vulkan-Profiles
;;;; VP_LUNARG_minimum_requirements and vk.xml) declares every name, its kind
;;;; and the spec's requirement per core version. The build then loads its
;;;; own <build>/gen/vklimits.lisp (cmake/vkdevice.cmake), which says where the
;;;; values come from (XSPE_VK_LIMITS):
;;;;
;;;; * :device - `vulkaninfo --json` of the build's GPU (XSPE_VK_GPU), already
;;;;   checked against the spec at configure time; a value the device does
;;;;   not report (an extension it lacks) is 0 / nil.
;;;; * :spec - the spec's requirement at the build's core version
;;;;   (XSPE_VK_API): the worst case any conforming device gives. Where the
;;;;   spec only requires a limit from a later version (maxPushDescriptors,
;;;;   1.4), that value: the guarantee wherever the limit exists at all. With
;;;;   no requirement, a :min limit is 0 (nil for a boolean) and any other nil;
;;;;   a feature is nil unless the version requires it; no extension is there.
;;;;
;;;; * :device with a :profile - a Khronos Vulkan profile (XSPE_VK_LIMITS=profile,
;;;;   src/isa/vk/profiles): a baseline, with no probe; the spec's value where
;;;;   the profile has none.
;;;; * :dynamic - (XSPE_VK_LIMITS=dynamic, docs/build-models.md): the constants
;;;;   are the spec's, as for :spec, so every plan holds on any conforming
;;;;   device; the run fills the C side's struct at device creation.
;;;;
;;;; The run-time forms ask the run's device in a dynamic build and are the
;;;; constants above in any other (so they cost nothing there):
;;;;
;;;;   (vk-feature-rt sampler-anisotropy)          ; t or nil, or (= (host-vk-feature 41) 1)
;;;;   (vk-extension-rt "VK_EXT_custom_border_color") ; t or nil, or (= (vk-on ...) 1)
;;;;   (vk-limit-rt max-sampler-anisotropy)        ; the value, or (bits-f32 (host-vk-limit-f32 97 0))
;;;;
;;;; Use them in run-time bodies only: in a macro's own code they are forms,
;;;; not values. A path a dynamic build may take must hold for the floor too.
;;;;
;;;; Kinds: :min (the spec's value is a minimum, a device has at least it),
;;;; :max (a maximum: alignments, where the spec's value is the safe one),
;;;; :range (lo hi), :subset (a bitmask; the integer of its bits).

(in-package :isa.vk)

(eval-when (:compile-toplevel :load-toplevel :execute)

  (defstruct (vk-limit-entry (:conc-name vkl-))
    name           ; max-push-constants-size
    kind           ; :min :max :range :subset, or :feature
    struct member  ; "VkPhysicalDeviceLimits" "maxPushConstantsSize"
    type           ; the C type: "uint32_t" "float" "VkDeviceSize" "VkShaderStageFlags"...
    (count 1)      ; elements of an array limit
    reqs           ; ("1.0" value "1.4" value ...): the spec's requirement from each version
    (device nil)   ; the device's value (vk-device)
    (device-p nil)
    (index 0))     ; its place among the limits, or among the features, of gen/limits.lisp

  (defvar *vk-limits* (make-hash-table :test 'eq) "name -> vk-limit-entry (limits and features)")
  (defvar *vk-limit-bits* nil "((\"VK_..._BIT\" . value) ...) of the :subset limits")
  (defvar *vk-limits-source* :spec "where the values come from: :spec, :device or :dynamic")
  (defvar *vk-limits-api* "1.3" "the core version the build targets (XSPE_VK_API)")
  (defvar *vk-limits-info* nil "the build's description (vk-limits-build)")
  (defvar *vk-device-extensions* nil "the device's extensions (:device builds)")

  (defun vk-api-number (version)
    "\"1.3\" -> 103"
    (let ((dot (position #\. version)))
      (+ (* 100 (parse-integer version :end dot))
         (parse-integer version :start (+ dot 1)
                                :end (position #\. version :start (+ dot 1))))))

  (defun vk-core-provider-p (name)
    "is NAME, what brought a registry entry in, a core version up to the build's (\"VK_COMPUTE_VERSION_1_1\")?
     NIL for a later version and for an extension: the build asks for neither"
    (let ((at (search "_VERSION_" name)))
      (and at (<= (vk-api-number (substitute #\. #\_ (subseq name (+ at 9)))) (vk-api-number *vk-limits-api*)))))

  (defun vk-limit-find (name)
    (or (gethash name *vk-limits*)
        (error "no Vulkan limit or feature ~S (src/isa/vk/gen/limits.lisp)" name)))

  (defun vk-spec-requirement (entry)
    "the spec's requirement for ENTRY at the build's version -> value, applies-p"
    (let ((api (vk-api-number *vk-limits-api*)) (val nil) (found nil) (first nil) (seen nil))
      (do ((r (vkl-reqs entry) (cddr r)))
          ((null r))
        (unless seen
          (setq first (cadr r) seen t))
        (when (<= (vk-api-number (car r)) api)
          (setq val (cadr r) found t)))
      (values (cond (found val)
                    ((eq (vkl-kind entry) :feature) nil)
                    (seen first)
                    ((and (eq (vkl-kind entry) :min) (not (string= (vkl-type entry) "VkBool32"))) 0)
                    ((eq (vkl-kind entry) :subset) 0)
                    (t nil))
              found)))

  (defun vk-limit-value (name &optional index)
    "the build's value of limit or feature NAME (element INDEX of an array)"
    (let* ((e (vk-limit-find name))
           (v (if (eq *vk-limits-source* :device)
                  (cond ((vkl-device-p e) (vkl-device e))
                        ((eq (vkl-kind e) :feature) nil)
                        ((string= (vkl-type e) "VkBool32") nil)
                        ((member (vkl-kind e) '(:min :subset)) (if (> (vkl-count e) 1) (make-list (vkl-count e) :initial-element 0) 0))
                        (t nil))
                  (values (vk-spec-requirement e)))))
      (cond ((null index) v)
            ((listp v) (nth index v))
            (t (error "~S is not an array limit" name)))))

  (defun vk-extension-p (name)
    (unless (and (stringp name) (> (length name) 3) (string= "VK_" name :end2 3))
      (error "not a Vulkan extension name: ~S" name))
    (and (eq *vk-limits-source* :device)
         (member name *vk-device-extensions* :test #'string=)
         t)))

;; gen/limits.lisp

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun vk-limit-next-index (name feature-p)
    "NAME's place among the limits (FEATURE-P nil) or the features of gen/limits.lisp, in its order:
     cmake/vkdynamic.cmake numbers them the same (the C side's offset tables)"
    (let ((old (gethash name *vk-limits*)) (n 0))
      (if old
          (vkl-index old)
          (progn
            (maphash (lambda (k e)
                       (declare (ignore k))
                       (when (eq (eq (vkl-kind e) :feature) feature-p)
                         (setq n (+ n 1))))
                     *vk-limits*)
            n)))))

(defmacro defvklimit (name kind struct member type count reqs)
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (setf (gethash ',name *vk-limits*)
           (make-vk-limit-entry :name ',name :kind ',kind :struct ,struct :member ,member
                                :type ,type :count ,count :reqs ',reqs
                                :index (vk-limit-next-index ',name nil)))
     ',name))

(defmacro defvkfeature (name struct member reqs)
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (setf (gethash ',name *vk-limits*)
           (make-vk-limit-entry :name ',name :kind :feature :struct ,struct :member ,member
                                :type "VkBool32" :reqs ',reqs
                                :index (vk-limit-next-index ',name t)))
     ',name))

(defmacro defvkbits (flagbits &rest bits)
  (declare (ignore flagbits))
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (dolist (b ',bits)
       (push (cons (car b) (cadr b)) *vk-limit-bits*))
     nil))

;; <build>/gen/vklimits.lisp

(defmacro vk-limits-build (&rest info &key source api &allow-other-keys)
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (setq *vk-limits-source* ,source *vk-limits-api* ,api *vk-limits-info* ',info)
     nil))

(defmacro vk-device (name value)
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (let ((e (vk-limit-find ',name)))
       (setf (vkl-device e) ',value (vkl-device-p e) t))
     nil))

(defmacro vk-device-extensions (&rest names)
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (setq *vk-device-extensions* ',names)
     nil))

;; the constants

(defmacro vk-limit (name &optional index)
  "the build's value of Vulkan limit NAME (element INDEX of an array limit), a constant"
  (when (eq (vkl-kind (vk-limit-find name)) :feature)
    (error "~S is a Vulkan feature, not a limit (vk-feature)" name))
  (let ((v (vk-limit-value name index)))
    (if (consp v) `',v v)))

(defmacro vk-feature (name)
  "t if the build's Vulkan device has feature NAME, a constant"
  (let ((e (vk-limit-find name)))
    (unless (eq (vkl-kind e) :feature)
      (error "~S is a Vulkan limit, not a feature (vk-limit)" name))
    (and (vk-limit-value name) t)))

(defmacro vk-extension (name)
  "t if the build's Vulkan device has extension NAME (\"VK_KHR_push_descriptor\"), a constant"
  (vk-extension-p name))

;; the run-time forms (the header): a dynamic build asks the run's device, any other has the constant

(defmacro vk-feature-rt (name)
  "t if the device has feature NAME: in a dynamic build the run's device (host-vk-feature), else the build's constant"
  (let ((e (vk-limit-find name)))
    (unless (eq (vkl-kind e) :feature)
      (error "~S is a Vulkan limit, not a feature (vk-limit-rt)" name))
    (if (eq *vk-limits-source* :dynamic)
        `(= (host-vk-feature ,(vkl-index e)) 1)
        (and (vk-limit-value name) t))))

(defmacro vk-extension-rt (name)
  "t if the device was made with extension NAME: in a dynamic build the run's answer (vk-on), else the build's constant"
  (if (eq *vk-limits-source* :dynamic)
      (progn (vk-extension-p name) `(= (vk-on ,name) 1))     ; NAME checked
      (vk-extension-p name)))

(defmacro vk-limit-rt (name &optional (index 0 index-p))
  "Vulkan limit NAME (element INDEX of an array limit): in a dynamic build the run's device's value
   (host-vk-limit-f32 or -u64), else the build's constant"
  (let ((e (vk-limit-find name)))
    (when (eq (vkl-kind e) :feature)
      (error "~S is a Vulkan feature, not a limit (vk-feature-rt)" name))
    (cond ((not (eq *vk-limits-source* :dynamic))
           (let ((v (vk-limit-value name (and index-p index)))) (if (consp v) `',v v)))
          ((and (> (vkl-count e) 1) (not index-p))
           (error "~S is an array limit: vk-limit-rt needs the element" name))
          ((string= (vkl-type e) "float") `(bits-f32 (host-vk-limit-f32 ,(vkl-index e) ,index)))
          (t `(host-vk-limit-u64 ,(vkl-index e) ,index)))))
