;;;; sail.lisp - cellSail: the player's start, as far as RPCS3 has it, and the calls it has no body for.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; As RPCS3's Modules/cellSail.cpp and cellSail.h [RPCS3] have them (facts only): the adapters
;;;; keep their callbacks, cellSailPlayerInitialize2 tells the game's callback the player is
;;;; INITIALIZED, cellSailPlayerBoot tells it BOOT_TRANSITION, then that the boot call completed.
;;;; No stream is played: RPCS3 decodes none either, and the calls after the boot (descriptors,
;;;; streams, frames) have no body here (DEFHLE-TODO, named in the log when called).
;;;;
;;;; The player and the adapters are the game's opaque buffers: what the HLE keeps of them is
;;;; here, by address, not written into them. The game's callback f(pArg, event, arg0, arg1)
;;;; gets the event (major in the high word, minor in the low) by a tail call whose return
;;;; address is the calling function's own thunk, so its return re-enters that function, which
;;;; sends the next event or returns CELL_OK to the game. Which player and how many events it was
;;;; told are in the call's frame on its thread's stack (hle-frame-push), as cellSysutilCheckCallback
;;;; keeps what it delivers: two threads can each start a player.

(in-package :sys.ps3.lv2)

(defconstant cell_sail_error_invalid_arg #x80610701)
(defconstant cell_sail_error_invalid_state #x80610702)
(defconstant cell_sail_event_player_call_completed 2)
(defconstant cell_sail_event_player_state_changed 3)
(defconstant cell_sail_player_state_initialized 0)
(defconstant cell_sail_player_state_boot_transition 1)
(defconstant cell_sail_player_call_boot 1)

;; CellSailPlayerAttribute: preset, then the most audio and video streams
(define-guest-struct cell-sail-player-attribute (:pack 4)
  (preset s32) (max-audio-stream-num u32) (max-video-stream-num u32) (max-user-stream-num u32)
  (queue-depth u32))

(defconstant sail-max 4)                ; players, and adapters of each kind, known at a time
(declaim (type (simple-array (unsigned-byte 32) (4)) *sail-player* *sail-callback* *sail-arg*
               *sail-max-audio* *sail-max-video* *sail-sound* *sail-graphics*))
(defparameter *sail-player* (make-array 4 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *sail-callback* (make-array 4 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *sail-arg* (make-array 4 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *sail-max-audio* (make-array 4 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *sail-max-video* (make-array 4 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *sail-sound* (make-array 4 :element-type '(unsigned-byte 32) :initial-element 0))    ; initialized adapters
(defparameter *sail-graphics* (make-array 4 :element-type '(unsigned-byte 32) :initial-element 0))

(defun sail-reset ()
  (dotimes (i sail-max)
    (setf (aref *sail-player* i) 0 (aref *sail-callback* i) 0 (aref *sail-arg* i) 0 (aref *sail-max-audio* i) 0
          (aref *sail-max-video* i) 0 (aref *sail-sound* i) 0 (aref *sail-graphics* i) 0))
  nil)

(defun sail-find (table ea)
  "the slot of EA in TABLE, SAIL-MAX when it has none"
  (declare (type (simple-array (unsigned-byte 32) (4)) table) (type (unsigned-byte 32) ea))
  (dotimes (i sail-max sail-max)
    (when (and (/= ea 0) (= (aref table i) ea)) (return i))))

(defun sail-keep (table ea)
  "EA's slot in TABLE, a free one when it has none -> the slot, SAIL-MAX when the table is full"
  (declare (type (simple-array (unsigned-byte 32) (4)) table) (type (unsigned-byte 32) ea))
  (let ((s (sail-find table ea)))
    (when (= s sail-max)
      (dotimes (i sail-max) (when (and (= s sail-max) (= (aref table i) 0)) (setq s i)))
      (unless (= s sail-max) (setf (aref table s) ea)))
    s))

(defun sail-event (major minor)
  "a CellSailEvent passed by value: major in the high word"
  (declare (type (unsigned-byte 32) major minor))
  (logior (ash major 32) minor))

;; the words of the frame of a call that tells events: the player's slot, the events told
(defun sail-tell (cpu index slot told event arg0)
  "EVENT to the callback of player SLOT, by a tail call back to the thunk of HLE function INDEX, whose call has
   told TOLD events with it"
  (declare (type ppu cpu) (type (unsigned-byte 32) index slot told) (type (unsigned-byte 64) event arg0))
  (hle-frame-word-set cpu 0 slot)
  (hle-frame-word-set cpu 1 told)
  (hle-tail-call cpu (aref *sail-callback* slot) (hle-thunk-address index) (aref *sail-arg* slot) event arg0 0)
  nil)

(defun sail-done (cpu)
  "the call that told the events returns CELL_OK to the game"
  (declare (type ppu cpu))
  (hle-frame-return cpu)
  (setf (hle-gpr cpu 3) cell_ok)
  nil)

(defhle "cellSail" "cellSailMemAllocatorInitialize" ((self u32) (callbacks u32))
  (mem-write 32 self callbacks)                        ; CellSailMemAllocator: its callbacks, then pArg
  cell_ok)

(defhle "cellSail" "cellSailSoundAdapterInitialize" ((self u32) (callbacks u32) (arg u32))
  (cond ((/= (sail-find *sail-sound* self) sail-max) cell_sail_error_invalid_state)
        ((= (sail-keep *sail-sound* self) sail-max)
         (lib:say 0 "cellSail: cellSailSoundAdapterInitialize: " (udec sail-max)
                  " sound adapters are known already; it answers CELL_SAIL_ERROR_INVALID_STATE")
         cell_sail_error_invalid_state)
        (t cell_ok)))

(defhle "cellSail" "cellSailGraphicsAdapterInitialize" ((self u32) (callbacks u32) (arg u32))
  (cond ((/= (sail-find *sail-graphics* self) sail-max) cell_sail_error_invalid_state)
        ((= (sail-keep *sail-graphics* self) sail-max)
         (lib:say 0 "cellSail: cellSailGraphicsAdapterInitialize: " (udec sail-max)
                  " graphics adapters are known already; it answers CELL_SAIL_ERROR_INVALID_STATE")
         cell_sail_error_invalid_state)
        (t cell_ok)))

(defhle "cellSail" "cellSailGraphicsAdapterSetPreferredFormat" ((self u32) (format u32))
  cell_ok)                                             ; no frame is made: the format changes nothing yet

(defhle "cellSail" "cellSailPlayerInitialize2"
    ((self u32) (allocator u32) (callback u32) (callback-arg u32) (attribute u32) (resource u32))
  (:returns void)
  (if (= (ppu-npc cpu) (hle-thunk-address (hle-index "cellSail" "cellSailPlayerInitialize2")))
      (sail-done cpu)                                  ; the callback returned
      (let ((s (sail-keep *sail-player* self)))
        (if (= s sail-max)
            (progn
              (lib:say 0 "cellSail: cellSailPlayerInitialize2: " (udec sail-max)
                       " players are known already; it answers CELL_SAIL_ERROR_INVALID_STATE")
              (setf (ppu-npc cpu) (ppu-lr cpu) (hle-gpr cpu 3) cell_sail_error_invalid_state))
            (progn
              (setf (aref *sail-callback* s) callback (aref *sail-arg* s) callback-arg
                    (aref *sail-max-audio* s) (guest-ref cell-sail-player-attribute max-audio-stream-num attribute)
                    (aref *sail-max-video* s) (guest-ref cell-sail-player-attribute max-video-stream-num attribute))
              (hle-frame-push cpu)
              (sail-tell cpu (hle-index "cellSail" "cellSailPlayerInitialize2") s 1
                         (sail-event cell_sail_event_player_state_changed 0) cell_sail_player_state_initialized))))))

(defhle "cellSail" "cellSailPlayerSetSoundAdapter" ((self u32) (index u32) (adapter u32))
  (let ((s (sail-find *sail-player* self)))
    (cond ((= s sail-max) cell_sail_error_invalid_state)
          ((> index (aref *sail-max-audio* s)) cell_sail_error_invalid_arg)
          (t cell_ok))))

(defhle "cellSail" "cellSailPlayerSetGraphicsAdapter" ((self u32) (index u32) (adapter u32))
  (let ((s (sail-find *sail-player* self)))
    (cond ((= s sail-max) cell_sail_error_invalid_state)
          ((> index (aref *sail-max-video* s)) cell_sail_error_invalid_arg)
          (t cell_ok))))

(defhle "cellSail" "cellSailPlayerBoot" ((self u32) (user-param u64))
  (:returns void)
  (let ((index (hle-index "cellSail" "cellSailPlayerBoot")))
    (cond ((/= (ppu-npc cpu) (hle-thunk-address index))
           (let ((s (sail-find *sail-player* self)))
             (cond ((= s sail-max)
                    (setf (ppu-npc cpu) (ppu-lr cpu) (hle-gpr cpu 3) cell_sail_error_invalid_state))
                   (t (hle-frame-push cpu)
                      (sail-tell cpu index s 1 (sail-event cell_sail_event_player_state_changed 0)
                                 cell_sail_player_state_boot_transition)))))
          ;; the callback returned
          ((= (hle-frame-word cpu 1) 1)
           (sail-tell cpu index (wrap 32 (hle-frame-word cpu 0)) 2
                      (sail-event cell_sail_event_player_call_completed cell_sail_player_call_boot) 0))
          (t (sail-done cpu)))))

;; RPCS3 has these without a body, or not at all, as here
(defhle-todo "cellSail"
  "cellSailFutureInitialize" "cellSailFutureFinalize" "cellSailFutureReset" "cellSailFutureSet"
  "cellSailFutureGet" "cellSailFutureIsDone"
  "cellSailDescriptorCreateDatabase" "cellSailDescriptorDestroyDatabase" "cellSailDescriptorSetEs"
  "cellSailGraphicsAdapterGetFrame" "cellSailGraphicsAdapterUpdateAvSync"
  "cellSailPlayerFinalize" "cellSailPlayerOpenStream")

(defconstant cell_vdec_error_arg #x80610101)
(declaim (type (unsigned-byte 8) *vdec-query-said*))
(defparameter *vdec-query-said* 0)

(defhle "libvdec" "cellVdecQueryAttrEx" ((type u32) (attr u32))
  (declare (ignorable attr))
  (when (= *vdec-query-said* 0)
    (setq *vdec-query-said* 1)
    (lib:say 0 "vdec: cellVdecQueryAttrEx codec " (udec (if (= type 0) 0 (mem-read 32 type)))
             " refused (libvdec is not modelled)"))
  cell_vdec_error_arg)
