;;;; compute.lisp - a compute dispatch on the raw host: an ir3 program over a storage buffer, through KGSL with no driver.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The stream is the one Mesa's turnip sends on the a830 for vkCmdDispatch (its CS state, the bindless descriptor
;;;; set, CP_EXEC_CS), read from turnip's own capture on the POCO F8 Pro (tests/isa/adreno/bringup/tucomp.c,
;;;; FD_RD_DUMP, Mesa's cffdump). Every register by its name in the database (gen/regs.lisp), every value by its
;;;; field. Where it differs from turnip's: no preamble (EARLYPREAMBLE off: the program is whole, it loads no
;;;; constants) and no driver-params UBO (a program here reads only the IDs the hardware gives).
;;;;
;;;;   (adreno-buffer-descriptor m off addr bytes)   the 64-byte storage-buffer descriptor (A8XX_TEX_MEMOBJ, turnip's
;;;;                                                 DESC_BUFFER: 16-bit elements) of BYTES at ADDR, written at
;;;;                                                 byte OFF of map M: 1, or 0 and why
;;;;   (adreno-compute-dispatch k at scratch program instructions descriptors groups regs stack consts n)
;;;;                                                 the commands from the command buffer's dword AT: the CS state
;;;;                                                 for PROGRAM (INSTRUCTIONS of ir3 at that address, REGS full
;;;;                                                 registers, a branch stack of STACK), the bindless descriptor
;;;;                                                 set 0 at DESCRIPTORS, the first N words of CONSTS as the
;;;;                                                 constants c[0] on, GROUPS workgroups of 64 on X, the caches
;;;;                                                 cleaned after -> the dword after them, or 0 and why
;;;;
;;;; The program's registers, as turnip lays them: the workgroup's ID in r48.x, the invocation's local ID in r0.x;
;;;; one full register (r0) in its footprint. An a8xx only: an a6xx's CS state is other registers, refused, said.

(in-package :isa.adreno)

;; the CS state's fixed registers (a3xx_regid: register N's component C is 4 N + C)
(defconstant +acs-r48x+ #xc0)
(defconstant +acs-r63x+ #xfc)                    ; none: the ID is not given
(defconstant +acs-local+ 64)                     ; invocations a workgroup, on X
;; model-derived compute resource limits (defmodel: :cs-shared-mem-size, :fibers-per-sp, :wave-granularity)
(defconstant +acs-shared-mem-max+ (getf (find-model (adreno-model)) :cs-shared-mem-size 0))
(defconstant +acs-fibers-per-sp+ (getf (find-model (adreno-model)) :fibers-per-sp 0))
(defconstant +acs-wave-granularity+ (getf (find-model (adreno-model)) :wave-granularity 1))
(declaim (type (simple-array (unsigned-byte 32) (64)) *acs-no-consts*))
(defvar *acs-no-consts* (make-array 64 :element-type '(unsigned-byte 32) :initial-element 0) "a dispatch of none")

(defun adreno-cs-shared-valid-p (bytes)
  "1 when BYTES of compute shared memory fits within the model's :cs-shared-mem-size, else 0"
  (declare (type (unsigned-byte 32) bytes))
  (if (<= bytes +acs-shared-mem-max+) 1 0))

(defun adreno-cs-shared-size-units (bytes)
  "SP_CS_CNTL_1.SHARED_SIZE encoding (1 KiB units, min 1 when BYTES <= :cs-shared-mem-size), or 0 when over budget"
  (declare (type (unsigned-byte 32) bytes))
  (if (> bytes +acs-shared-mem-max+)
      0
      (max 1 (ash (+ bytes 1023) -10))))

(defun adreno-buffer-descriptor (m off addr bytes)
  "the storage-buffer descriptor of BYTES at ADDR at byte OFF of map M: 16 dwords -> 1, or 0 and why"
  (declare (type (unsigned-byte 32) m off bytes) (type (unsigned-byte 64) addr) (ignorable m off bytes addr))
  (if (/= +apr-chip+ 8)
      (progn (host-write-string "adreno: the storage-buffer descriptor is the a8xx's alone (A8XX_TEX_MEMOBJ): this ")
             (host-write-string "build's chip is A") (host-write-udec +apr-chip+) (host-write-string "XX") (host-newline)
             0)
      (progn (apr-chip-case (8 (adreno-buffer-descriptor-8 m off addr bytes))) 1)))

(defun adreno-buffer-descriptor-8 (m off addr bytes)
  "the a8xx's storage-buffer descriptor (adreno-buffer-descriptor)"
  (declare (type (unsigned-byte 32) m off bytes) (type (unsigned-byte 64) addr))
  (host-adreno-map-write32 m off (adreno-reg-value (:packet "A8XX_TEX_MEMOBJ" "0")
                                                   :instance_desc_base_lo (ldb (byte 32 0) addr)))
  (host-adreno-map-write32 m (+ off 4) (adreno-reg-value (:packet "A8XX_TEX_MEMOBJ" "1")
                                                         :instance_desc_base_hi (ldb (byte 17 32) addr)
                                                         :type "A6XX_TEX_BUFFER" :structsizetexels 1))
  ;; its elements 16 bits each, as turnip's
  (host-adreno-map-write32 m (+ off 8) (adreno-reg-value (:packet "A8XX_TEX_MEMOBJ" "2") :num_elements (ash bytes -1)))
  (host-adreno-map-write32 m (+ off 12) (adreno-reg-value (:packet "A8XX_TEX_MEMOBJ" "3")
                                                          :fmt "FMT6_16_UINT" :swap "WZYX" :swiz_x "A8XX_SWIZ_X"
                                                          :swiz_y "A8XX_SWIZ_Y" :swiz_z "A8XX_SWIZ_Z"
                                                          :swiz_w "A8XX_SWIZ_W"))
  (loop for i from 4 below 16 do (host-adreno-map-write32 m (+ off (* 4 i)) 0))
  nil)

(defun adreno-compute-dispatch (k at scratch program instructions descriptors groups regs stack consts n)
  "the commands of a dispatch of GROUPS workgroups of PROGRAM, from the command buffer's dword AT -> the dword after
   them, or 0 and why"
  (declare (type kmd k) (type (unsigned-byte 32) at instructions groups regs stack n)
           (type (simple-array (unsigned-byte 32) (64)) consts)
           (type (unsigned-byte 64) scratch program descriptors))
  (when (= (adr-program-placed "compute" program) 0) (return-from adreno-compute-dispatch 0))
  (if (/= +apr-chip+ 8)
      (progn (host-write-string "adreno: the compute dispatch describes the a8xx alone (the a830): this build's chip is A")
             (host-write-udec +apr-chip+) (host-write-string "XX") (host-newline) 0)
      (let ((m (aref (kmd-map k) 0)))
        (declare (type (unsigned-byte 32) m))
        (setq *apr-at* at)
        (apr-chip-case
         (8 (apr-caches m scratch)
            (apr-put m (adreno-pkt7 (adreno-op "CP_THREAD_CONTROL") 1))
            (apr-put m (adreno-reg-value (:packet "CP_THREAD_CONTROL" "0") :thread "CP_SET_THREAD_BR"
                                         :concurrent_bin_disable 1))
            (apr-reg m (adreno-reg "SP_UPDATE_CNTL") (adreno-reg-value "SP_UPDATE_CNTL" :cs_state 1))
            (apr-reg m (adreno-reg "SP_MODE_CNTL")
                     (adreno-reg-value "SP_MODE_CNTL" :constant_demotion_enable 1 :isammode "ISAMMODE_GL"))
            ;; CONSTLEN: the constants' vec4s, its field counting 4s (4 at least, as turnip's)
            (apr-reg m (adreno-reg "SP_CS_CONST_CONFIG")
                     (adreno-reg-value "SP_CS_CONST_CONFIG" :constlen (max 1 (ash (+ n 15) -4)) :enabled 1))
            (apr-reg m (adreno-reg "SP_CS_CONFIG")
                     (adreno-reg-value "SP_CS_CONFIG" :bindless_tex 1 :bindless_uav 1 :enabled 1))
            (apr-reg m (adreno-reg "SP_CS_CNTL_0")
                     (adreno-reg-value "SP_CS_CNTL_0" :threadsize "THREAD128" :mergedregs 1 :threadmode "MULTI"
                                       :fullregfootprint regs :branchstack stack))
            ;; the program's size in 16 instructions (128 bytes: Mesa's instr_align and instrlen)
            (apr-reg m (adreno-reg "SP_CS_INSTR_SIZE") (ash (+ instructions 15) -4))
            (apr-reg m (adreno-reg "SP_CS_PROGRAM_COUNTER_OFFSET") 0)
            (apr-put m (adreno-pkt4 (adreno-reg "SP_CS_BASE") 2))
            (apr-put m (ldb (byte 32 0) program))
            (apr-put m (ldb (byte 32 32) program))
            (apr-reg m (adreno-reg "SP_CS_PVT_MEM_PARAM") 0)
            (apr-put m (adreno-pkt4 (adreno-reg "SP_CS_PVT_MEM_BASE") 2))
            (apr-put m 0)
            (apr-put m 0)
            (apr-reg m (adreno-reg "SP_CS_PVT_MEM_SIZE") (adreno-reg-value "SP_CS_PVT_MEM_SIZE" :perwavememlayout 1))
            (apr-reg m (adreno-reg "SP_CS_PVT_MEM_STACK_OFFSET") 0)
            (apr-reg m (adreno-reg "SP_CS_VGS_CNTL") 0)
            (apr-reg m (adreno-reg "SP_CS_CNTL_1")
                     (adreno-reg-value "SP_CS_CNTL_1" :shared_size (adreno-cs-shared-size-units 1024)
                                       :constantrammode "CONSTLEN_128"))
            (apr-reg m (adreno-reg "SP_CS_WGE_CNTL")
                     (adreno-reg-value "SP_CS_WGE_CNTL" :linearlocalidregid +acs-r63x+ :threadsize "THREAD128"
                                       :workgrouprastorderzfirsten 1 :wgtilewidth 4 :wgtileheight #x11))
            (apr-reg m (adreno-reg "SP_PS_WAVE_CNTL") 0)
            ;; the IDs the program reads: the workgroup's in r48.x, the invocation's in r0.x
            (apr-reg m (adreno-reg "SP_CS_WIE_CNTL_0")
                     (adreno-reg-value "SP_CS_WIE_CNTL_0" :wgidconstid +acs-r48x+ :wgsizeconstid +acs-r63x+
                                       :wgoffsetconstid +acs-r63x+ :localidregid 0))
            (apr-reg m (adreno-reg "SP_CS_WIE_CNTL_1")
                     (adreno-reg-value "SP_CS_WIE_CNTL_1" :linearlocalidregid +acs-r63x+ :threadsize "THREAD128"
                                       :workitemrastorder "WORKITEMRASTORDER_TILED"))
            (apr-reg m (adreno-reg "SP_CS_HYSTERESIS") 0)
            ;; the constants, inline: c[0] on, a vec4 a unit
            (when (> n 0)
              (let ((units (ash (+ n 3) -2)))
                (declare (type (unsigned-byte 32) units))
                (apr-put m (adreno-pkt7 (adreno-op "CP_LOAD_STATE6_FRAG") (+ 3 (* 4 units))))
                (apr-put m (adreno-reg-value (:packet "CP_LOAD_STATE6" "0") :dst_off 0 :state_type "ST6_CONSTANTS"
                                             :state_src "SS6_DIRECT" :state_block "SB6_CS_SHADER" :num_unit units))
                (apr-put m 0)
                (apr-put m 0)
                (dotimes (i (* 4 units)) (apr-put m (if (< i n) (aref consts i) 0)))))
            ;; the bindless descriptor set 0: the storage buffer the program's stib names (base 0, UAV 0)
            (apr-put m (adreno-pkt4 (adreno-reg "SP_CS_BINDLESS_BASE" 0 "DESCRIPTOR") 2))
            (apr-put m (logior (ldb (byte 32 0) descriptors)
                               (adreno-reg-value ("SP_CS_BINDLESS_BASE" "DESCRIPTOR")
                                                 :desc_size "BINDLESS_DESCRIPTOR_64B")))
            (apr-put m (ldb (byte 32 32) descriptors))
            (apr-reg m (adreno-reg "SP_UPDATE_CNTL") 0)
            (apr-put m (adreno-pkt7 (adreno-op "CP_SET_MARKER") 1))
            (apr-put m (adreno-reg-value (:packet "CP_SET_MARKER" "0") :marker_mode "SET_RENDER_MODE"
                                         :mode "RM6_COMPUTE"))
            ;; the grid: GROUPS workgroups of 64 on X (a size's field holds it less one)
            (apr-put m (adreno-pkt4 (adreno-reg "SP_CS_NDRANGE_0") 7))
            (apr-put m (adreno-reg-value "SP_CS_NDRANGE_0" :kerneldim 3 :localsizex (- +acs-local+ 1)))
            (apr-put m (* groups +acs-local+))
            (apr-put m 0)
            (apr-put m 1)
            (apr-put m 0)
            (apr-put m 1)
            (apr-put m 0)
            (apr-reg m (adreno-reg "SP_CS_NDRANGE_7")
                     (adreno-reg-value "SP_CS_NDRANGE_7" :localsizex (- +acs-local+ 1)))
            (apr-put m (adreno-pkt7 (adreno-op "CP_EXEC_CS") 4))
            (apr-put m 0)
            (apr-put m groups)
            (apr-put m 1)
            (apr-put m 1)
            ;; the program's stores out of the caches before the CPU reads them
            (apr-caches m scratch)))
        *apr-at*)))
