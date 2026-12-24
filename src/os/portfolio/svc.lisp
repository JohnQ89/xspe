;;;; svc.lisp - Portfolio's calls, each declared once: its number, name, result and arguments.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; (defsvc-decl NUMBER lisp-name "Name" :ret TYPE :args ((name TYPE) ...)) is
;;;; src/os/svcdef.lisp's form. A NUMBER below #xF00000 is the call's software
;;;; interrupt: the folio's number in bits 16-23 and the function in bits 0-15
;;;; ([3DOKIT], [3DOSWI]). A call by a folio's vector table has (PF-VECTOR FOLIO
;;;; OFFSET): OFFSET is the negative byte offset from the folio's base ([3DOKIT]),
;;;; and the number is one that Portfolio's trap stubs use (dispatch.lisp).
;;;; TYPE is u32, s32 or void. An argument is a register or stack word by its
;;;; place. :SIGNATURE :UNKNOWN says that no source used here gives the
;;;; arguments: the call has a name, so it is refused by name, and it cannot be
;;;; made. Two signatures share a number (SendMsg and SendSmallMsg, ReplyMsg and
;;;; ReplySmallMsg, LockItem and LockSemaphore): the first name is declared.
;;;;
;;;; A name is here when [3DOKIT] or [3DOSWI] gives it, those that [3DOSWI] calls
;;;; defunct too, and arguments when one of them gives them. Two vectors have a
;;;; name of this layer's own, as no table names them: "Startup" (Kernel -120) and
;;;; "exit" (Kernel -148), after what [3DOKIT] says that they do. The vectors of
;;;; the Compression and JString folios are not here: no program can find those
;;;; folios (FindItem refuses them by name).
;;;;
;;;; A guest's call reads a declaration through dispatch.lisp (DEFPF); a kit that
;;;; runs on Portfolio can make the same calls from the same table, later.

(in-package :os.portfolio)

(os:define-svc-table)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defconstant +pf-kernel+ 1)
  (defconstant +pf-graphics+ 2)
  (defconstant +pf-file+ 3)
  (defconstant +pf-audio+ 4)
  (defconstant +pf-math+ 5)
  ;; No source gives the International folio's number: this is this layer's own
  ;; key for its vectors, which no program can reach (boot.lisp makes no folio)
  (defconstant +pf-intl+ 15)

  (defun pf-vector (folio offset)
    "the number of the call at byte OFFSET (negative) of FOLIO's base"
    (logior #xF00000 (ash folio 16) (floor (- offset) 4))))

;;; ---- the ARM software interrupts that are no folio's

(defsvc-decl #x00010 get-env "GetEnv" :signature :unknown)
(defsvc-decl #x00011 exit-program "Exit" :ret void :args ((status s32)))
(defsvc-decl #x00101 debug "Debug" :ret void :args ())
;; [3DOKIT] has these two names at a number with no folio as well as at #x20017 and #x20027
(defsvc-decl #x02017 draw-screen-cels-no-folio "DrawScreenCels" :signature :unknown)
(defsvc-decl #x02027 draw-cels-no-folio "DrawCels" :signature :unknown)

;;; ---- the kernel folio's SWIs (folio 1)

(defsvc-decl #x10000 create-sized-item "CreateSizedItem" :ret s32 :args ((ctype s32) (tags u32) (size s32)))
(defsvc-decl #x10001 wait-signal "WaitSignal" :ret s32 :args ((sigs u32)))
(defsvc-decl #x10002 send-signal "SendSignal" :ret s32 :args ((task s32) (sigs u32)))
(defsvc-decl #x10003 delete-item "DeleteItem" :ret s32 :args ((item s32)))
(defsvc-decl #x10004 find-item "FindItem" :ret s32 :args ((ctype s32) (tags u32)))
(defsvc-decl #x10005 open-item "OpenItem" :ret s32 :args ((item s32) (args u32)))
(defsvc-decl #x10006 unlock-item "UnlockItem" :ret s32 :args ((item s32)))
(defsvc-decl #x10007 lock-item "LockItem" :ret s32 :args ((item s32) (flags u32)))
(defsvc-decl #x10008 close-item "CloseItem" :ret s32 :args ((item s32)))
(defsvc-decl #x10009 yield "Yield" :ret void :args ())
(defsvc-decl #x1000A set-item-pri "SetItemPri" :ret s32 :args ((item s32) (pri u32)))
(defsvc-decl #x1000D alloc-mem-blocks "AllocMemBlocks" :ret u32 :args ((size s32) (type u32)))
(defsvc-decl #x1000E kprintf "kprintf" :ret void :args ((fmt u32)))
(defsvc-decl #x1000F get-this-msg "GetThisMsg" :ret s32 :args ((msg s32)))
(defsvc-decl #x10010 send-msg "SendMsg" :ret s32 :args ((port s32) (msg s32) (data u32) (size s32)))
(defsvc-decl #x10011 read-hardware-random-number "ReadHardwareRandomNumber" :ret u32 :args ())
(defsvc-decl #x10012 reply-msg "ReplyMsg" :ret s32 :args ((msg s32) (result s32) (data u32) (size s32)))
(defsvc-decl #x10013 get-msg "GetMsg" :ret s32 :args ((port s32)))
(defsvc-decl #x10014 control-mem "ControlMem" :ret s32 :args ((p u32) (size s32) (cmd s32) (task s32)))
(defsvc-decl #x10015 alloc-signal "AllocSignal" :ret s32 :args ((sigs u32)))
(defsvc-decl #x10016 free-signal "FreeSignal" :ret s32 :args ((sigs u32)))
(defsvc-decl #x10017 set-function "SetFunction" :signature :unknown)
(defsvc-decl #x10018 send-io "SendIO" :ret s32 :args ((ior s32) (info u32)))
(defsvc-decl #x10019 abort-io "AbortIO" :ret s32 :args ((ior s32)))
;; a second number for SetItemPri, which [3DOSWI] itself wants confirmed
(defsvc-decl #x1001A set-item-pri-again "SetItemPri" :signature :unknown)
(defsvc-decl #x1001C set-item-owner "SetItemOwner" :ret s32 :args ((item s32) (owner s32)))
(defsvc-decl #x1001E may-get-char "MayGetChar" :ret s32 :args ())
(defsvc-decl #x10021 system-scavenge-mem "SystemScavengeMem" :ret s32 :args ())
(defsvc-decl #x10022 complete-io "CompleteIO" :signature :unknown)
(defsvc-decl #x10024 find-and-open-item "FindAndOpenItem" :ret s32 :args ((ctype s32) (tags u32)))
(defsvc-decl #x10025 do-io "DoIO" :ret s32 :args ((ior s32) (info u32)))
(defsvc-decl #x10026 sample-system-time "SampleSystemTime" :ret u32 :args ())
(defsvc-decl #x10027 set-exit-status "SetExitStatus" :ret s32 :args ((status s32)))
(defsvc-decl #x10028 wait-port "WaitPort" :ret s32 :args ((port s32) (msg s32)))
(defsvc-decl #x10029 wait-io "WaitIO" :ret s32 :args ((ior s32)))

;;; ---- the Graphics folio's SWIs (folio 2)

(defsvc-decl #x20000 grafinit-swi "grafinit" :signature :unknown)
(defsvc-decl #x20001 set-read-address-swi "SetReadAddress" :ret s32 :args ((bitmap s32) (buffer u32) (width s32)))
(defsvc-decl #x20002 reset-read-address-swi "ResetReadAddress" :ret s32 :args ((bitmap s32)))
(defsvc-decl #x20003 set-clip-origin-swi "SetClipOrigin" :ret s32 :args ((bitmap s32) (x s32) (y s32)))
(defsvc-decl #x20004 wait-for-line-swi "WaitForLine" :signature :unknown)
(defsvc-decl #x20005 enable-vavg-swi "EnableVAVG" :ret s32 :args ((screen s32)))
(defsvc-decl #x20006 disable-vavg-swi "DisableVAVG" :ret s32 :args ((screen s32)))
(defsvc-decl #x20007 enable-havg-swi "EnableHAVG" :ret s32 :args ((screen s32)))
(defsvc-decl #x20008 disable-havg-swi "DisableHAVG" :ret s32 :args ((screen s32)))
(defsvc-decl #x20009 set-screen-color-swi "SetScreenColor" :ret s32 :args ((screen s32) (entry u32)))
(defsvc-decl #x2000A reset-screen-colors-swi "ResetScreenColors" :ret s32 :args ((screen s32)))
(defsvc-decl #x2000B reset-system-graphics-swi "ResetSystemGraphics" :signature :unknown)
(defsvc-decl #x2000D set-screen-colors-swi "SetScreenColors" :ret s32 :args ((screen s32) (entries u32) (count s32)))
(defsvc-decl #x2000E reset-current-font-swi "swiSuperResetCurrentFont" :signature :unknown)
(defsvc-decl #x20011 add-screen-group-swi "AddScreenGroup" :ret s32 :args ((group s32) (tags u32)))
(defsvc-decl #x20012 remove-screen-group-swi "RemoveScreenGroup" :ret s32 :args ((group s32)))
(defsvc-decl #x20013 set-clip-width-swi "SetClipWidth" :ret s32 :args ((bitmap s32) (width s32)))
(defsvc-decl #x20014 set-clip-height-swi "SetClipHeight" :ret s32 :args ((bitmap s32) (height s32)))
(defsvc-decl #x20017 draw-screen-cels-swi "DrawScreenCels" :ret s32 :args ((screen s32) (ccb u32)))
(defsvc-decl #x20018 fill-ellipse-swi "FillEllipse" :signature :unknown)
(defsvc-decl #x20019 open-file-font-super-swi "swiSuperOpenFileFont" :signature :unknown)
(defsvc-decl #x2001A set-file-font-cache-size-swi "SetFileFontCacheSize" :signature :unknown)
(defsvc-decl #x2001B open-ram-font-super-swi "swiSuperOpenRAMFont" :signature :unknown)
(defsvc-decl #x2001C open-file-font-swi "OpenFileFont" :signature :unknown)
(defsvc-decl #x2001D draw-text16-swi "DrawText16" :ret s32 :args ((gc u32) (bitmap s32) (text u32)))
(defsvc-decl #x2001E close-font-super-swi "swiSuperCloseFont" :signature :unknown)
(defsvc-decl #x2001F draw-char-swi "DrawChar" :ret s32 :args ((gc u32) (bitmap s32) (char u32)))
(defsvc-decl #x20021 draw-to-swi "DrawTo" :ret s32 :args ((bitmap s32) (gc u32) (x s32) (y s32)))
(defsvc-decl #x20023 fill-rect-swi "FillRect" :ret s32 :args ((bitmap s32) (gc u32) (rect u32)))
(defsvc-decl #x20024 set-current-font-ccb-swi "SetCurrentFontCCB" :ret s32 :args ((ccb u32)))
(defsvc-decl #x20025 get-current-font-swi "GetCurrentFont" :ret u32 :args ())
(defsvc-decl #x20026 draw-text8-swi "DrawText8" :ret s32 :args ((gc u32) (bitmap s32) (text u32)))
(defsvc-decl #x20027 draw-cels-swi "DrawCels" :ret s32 :args ((bitmap s32) (ccb u32)))
(defsvc-decl #x20029 set-ce-control-swi "SetCEControl" :ret s32 :args ((bitmap s32) (word s32) (mask s32)))
(defsvc-decl #x2002A set-ce-watch-dog-swi "SetCEWatchDog" :ret s32 :args ((bitmap s32) (count s32)))
(defsvc-decl #x2002B copy-rect-swi "CopyRect" :signature :unknown)
(defsvc-decl #x2002C delete-screen-group-swi "DeleteScreenGroup" :signature :unknown)
(defsvc-decl #x2002D display-screen-swi "DisplayScreen" :ret s32 :args ((screen0 s32) (screen1 s32)))
(defsvc-decl #x2002E delete-vdl-swi "DeleteVDL" :signature :unknown)
(defsvc-decl #x2002F set-vdl-swi "SetVDL" :ret s32 :args ((screen s32) (vdl s32)))
(defsvc-decl #x20030 submit-vdl-swi "SubmitVDL" :ret s32 :args ((data u32) (length s32) (type s32)))
(defsvc-decl #x20032 real-create-screen-group "realCreateScreenGroup" :signature :unknown)
(defsvc-decl #x20033 modify-vdl-swi "ModifyVDL" :ret s32 :args ((vdl s32) (tags u32)))

;;; ---- the File folio's SWIs (folio 3)

(defsvc-decl #x30000 open-disk-file "OpenDiskFile" :ret s32 :args ((path u32)))
(defsvc-decl #x30001 close-disk-file "CloseDiskFile" :ret s32 :args ((file s32)))
(defsvc-decl #x30004 mount-file-system "MountFileSystem" :ret s32 :args ((device s32) (unit s32) (offset u32)))
(defsvc-decl #x30005 open-disk-file-in-dir "OpenDiskFileInDir" :ret s32 :args ((dir s32) (path u32)))
(defsvc-decl #x30006 mount-mac-file-system "MountMacFileSystem" :ret s32 :args ((path u32)))
(defsvc-decl #x30007 change-directory "ChangeDirectory" :ret s32 :args ((path u32)))
(defsvc-decl #x30008 get-directory "GetDirectory" :ret s32 :args ((buf u32) (length s32)))
(defsvc-decl #x30009 create-file "CreateFile" :ret s32 :args ((path u32)))
(defsvc-decl #x3000A delete-file "DeleteFile" :ret s32 :args ((path u32)))
(defsvc-decl #x3000B create-alias "CreateAlias" :ret s32 :args ((alias u32) (path u32)))
(defsvc-decl #x3000C load-overlay "LoadOverlay" :signature :unknown)
(defsvc-decl #x3000D dismount-file-system "DismountFileSystem" :ret s32 :args ((name u32)))

;;; ---- the Audio folio's SWIs (folio 4)

(defsvc-decl #x40000 tweak-knob "TweakKnob" :ret s32 :args ((knob s32) (value s32)))
(defsvc-decl #x40001 start-instrument "StartInstrument" :ret s32 :args ((ins s32) (tags u32)))
(defsvc-decl #x40002 release-instrument "ReleaseInstrument" :ret s32 :args ((ins s32) (tags u32)))
(defsvc-decl #x40003 stop-instrument "StopInstrument" :ret s32 :args ((ins s32) (tags u32)))
(defsvc-decl #x40004 tune-ins-template "TuneInsTemplate" :ret s32 :args ((ins s32) (tuning s32)))
(defsvc-decl #x40005 tune-instrument "TuneInstrument" :ret s32 :args ((ins s32) (tuning s32)))
(defsvc-decl #x40006 reserved-audio-swi1 "ReservedAudioSWI1" :signature :unknown)
(defsvc-decl #x40007 test-hack "TestHack" :signature :unknown)
(defsvc-decl #x40008 connect-instruments "ConnectInstruments" :ret s32 :args ((src s32) (src-name u32) (dst s32) (dst-name u32)))
(defsvc-decl #x40009 trace-audio "TraceAudio" :ret u32 :args ((mask s32)))
(defsvc-decl #x4000A alloc-amplitude "AllocAmplitude" :ret s32 :args ((amplitude s32)))
(defsvc-decl #x4000B free-amplitude "FreeAmplitude" :ret s32 :args ((amplitude s32)))
(defsvc-decl #x4000C disconnect-instruments "DisconnectInstruments" :ret s32 :args ((src s32) (src-name u32) (dst s32) (dst-name u32)))
(defsvc-decl #x4000D signal-at-time "SignalAtTime" :ret s32 :args ((cue s32) (time u32)))
(defsvc-decl #x4000F set-audio-rate "SetAudioRate" :ret s32 :args ((owner s32) (rate s32)))
(defsvc-decl #x40010 set-audio-duration "SetAudioDuration" :ret s32 :args ((owner s32) (frames u32)))
(defsvc-decl #x40011 tweak-raw-knob "TweakRawKnob" :ret s32 :args ((knob s32) (value s32)))
(defsvc-decl #x40012 start-attachment "StartAttachment" :ret s32 :args ((att s32) (tags u32)))
(defsvc-decl #x40013 release-attachment "ReleaseAttachment" :ret s32 :args ((att s32) (tags u32)))
(defsvc-decl #x40014 stop-attachment "StopAttachment" :ret s32 :args ((att s32) (tags u32)))
(defsvc-decl #x40015 link-attachments "LinkAttachments" :ret s32 :args ((a s32) (b s32)))
(defsvc-decl #x40016 monitor-attachment "MonitorAttachment" :ret s32 :args ((att s32) (cue s32) (at s32)))
(defsvc-decl #x40017 set-master-tuning "SetMasterTuning" :signature :unknown)
(defsvc-decl #x40018 abandon-instrument "AbandonInstrument" :ret s32 :args ((ins s32)))
(defsvc-decl #x40019 adopt-instrument "AdoptInstrument" :ret s32 :args ((template s32)))
(defsvc-decl #x4001A scavenge-instrument "ScavengeInstrument" :ret s32 :args ((template s32) (pri u32) (activity s32) (system s32)))
(defsvc-decl #x4001B set-audio-item-info "SetAudioItemInfo" :ret s32 :args ((item s32) (tags u32)))
(defsvc-decl #x4001C pause-instrument "PauseInstrument" :ret s32 :args ((ins s32)))
(defsvc-decl #x4001D resume-instrument "ResumeInstrument" :ret s32 :args ((ins s32)))
(defsvc-decl #x4001E where-attachment "WhereAttachment" :ret s32 :args ((att s32)))
(defsvc-decl #x4001F increment-global-index "IncrementGlobalIndex" :signature :unknown)
(defsvc-decl #x40020 bend-instrument-pitch "BendInstrumentPitch" :ret s32 :args ((ins s32) (bend s32)))
(defsvc-decl #x40021 abort-timer-cue "AbortTimerCue" :ret s32 :args ((cue s32)))
(defsvc-decl #x40022 enable-audio-input "EnableAudioInput" :ret s32 :args ((on s32) (tags u32)))
(defsvc-decl #x40024 read-probe "ReadProbe" :ret s32 :args ((probe s32) (value u32)))
(defsvc-decl #x40026 get-audio-frame-count "GetAudioFrameCount" :ret u32 :args ())
(defsvc-decl #x40027 get-audio-cycles-used "GetAudioCyclesUsed" :ret s32 :args ())

;;; ---- the Operamath folio's SWIs (folio 5): 16.16 vectors and matrices

(defsvc-decl #x50000 mul-vec3-mat33 "MulVec3Mat33_F16" :ret void :args ((dest u32) (vec u32) (mat u32)))
(defsvc-decl #x50001 mul-mat33-mat33 "MulMat33Mat33_F16" :ret void :args ((dest u32) (src1 u32) (src2 u32)))
(defsvc-decl #x50002 mul-many-vec3-mat33 "MulManyVec3Mat33_F16" :ret void :args ((dest u32) (src u32) (mat u32) (count s32)))
(defsvc-decl #x50003 mul-object-vec3-mat33 "MulObjectVec3Mat33_F16" :ret void :args ((objects u32) (offsets u32) (count s32)))
(defsvc-decl #x50004 mul-object-mat33 "MulObjectMat33_F16" :ret void :args ((objects u32) (offsets u32) (mat u32) (count s32)))
(defsvc-decl #x50005 mul-many-f16 "MulManyF16" :ret void :args ((dest u32) (src1 u32) (src2 u32) (count s32)))
(defsvc-decl #x50006 mul-scalar-f16 "MulScalarF16" :ret void :args ((dest u32) (src u32) (scalar s32) (count s32)))
(defsvc-decl #x50007 mul-vec4-mat44 "MulVec4Mat44_F16" :ret void :args ((dest u32) (vec u32) (mat u32)))
(defsvc-decl #x50008 mul-mat44-mat44 "MulMat44Mat44_F16" :ret void :args ((dest u32) (src1 u32) (src2 u32)))
(defsvc-decl #x50009 mul-many-vec4-mat44 "MulManyVec4Mat44_F16" :ret void :args ((dest u32) (src u32) (mat u32) (count s32)))
(defsvc-decl #x5000A mul-object-vec4-mat44 "MulObjectVec4Mat44_F16" :ret void :args ((objects u32) (offsets u32) (count s32)))
(defsvc-decl #x5000B mul-object-mat44 "MulObjectMat44_F16" :ret void :args ((objects u32) (offsets u32) (mat u32) (count s32)))
(defsvc-decl #x5000C dot3 "Dot3_F16" :ret s32 :args ((v1 u32) (v2 u32)))
(defsvc-decl #x5000D dot4 "Dot4_F16" :ret s32 :args ((v1 u32) (v2 u32)))
(defsvc-decl #x5000E cross3 "Cross3_F16" :ret void :args ((dest u32) (v1 u32) (v2 u32)))
(defsvc-decl #x5000F abs-vec3 "AbsVec3_F16" :ret s32 :args ((vec u32)))
(defsvc-decl #x50010 abs-vec4 "AbsVec4_F16" :ret s32 :args ((vec u32)))
(defsvc-decl #x50011 mul-vec3-mat33-div-z "MulVec3Mat33DivZ_F16" :ret void :args ((dest u32) (vec u32) (mat u32) (n s32)))
(defsvc-decl #x50012 mul-many-vec3-mat33-div-z "MulManyVec3Mat33DivZ_F16" :ret void :args ((params u32)))

;;; ---- the kernel folio's vectors: KernelBase at negative offsets

(defsvc-decl (pf-vector +pf-kernel+ -4) rem-head "RemHead"
  :ret u32 :args ((list u32)))
(defsvc-decl (pf-vector +pf-kernel+ -8) add-head "AddHead"
  :ret void :args ((list u32) (node u32)))
(defsvc-decl (pf-vector +pf-kernel+ -12) rem-tail "RemTail"
  :ret u32 :args ((list u32)))
(defsvc-decl (pf-vector +pf-kernel+ -16) add-tail "AddTail"
  :ret void :args ((list u32) (node u32)))
(defsvc-decl (pf-vector +pf-kernel+ -20) insert-node-from-tail "InsertNodeFromTail"
  :ret void :args ((list u32) (node u32)))
(defsvc-decl (pf-vector +pf-kernel+ -24) rem-node "RemNode"
  :ret void :args ((node u32)))
(defsvc-decl (pf-vector +pf-kernel+ -28) alloc-mem-from-mem-lists "AllocMemFromMemLists"
  :ret u32 :args ((lists u32) (size s32) (flags u32)))
(defsvc-decl (pf-vector +pf-kernel+ -32) free-mem-to-mem-lists "FreeMemToMemLists"
  :ret void :args ((lists u32) (p u32) (size s32)))
(defsvc-decl (pf-vector +pf-kernel+ -36) init-list "InitList"
  :ret void :args ((list u32) (name u32)))
(defsvc-decl (pf-vector +pf-kernel+ -40) find-named-node "FindNamedNode" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -44) scavenge-mem "ScavengeMem"
  :ret s32 :args ())
(defsvc-decl (pf-vector +pf-kernel+ -48) lookup-item "LookupItem"
  :ret u32 :args ((item s32)))
(defsvc-decl (pf-vector +pf-kernel+ -52) pf-memset "memset"
  :ret u32 :args ((p u32) (c s32) (n u32)))
(defsvc-decl (pf-vector +pf-kernel+ -56) pf-memcpy "memcpy"
  :ret u32 :args ((d u32) (s u32) (n u32)))
(defsvc-decl (pf-vector +pf-kernel+ -60) get-page-size "GetPageSize"
  :ret s32 :args ((flags u32)))
(defsvc-decl (pf-vector +pf-kernel+ -64) check-item "CheckItem"
  :ret u32 :args ((item s32) (subsys u32) (type u32)))
(defsvc-decl (pf-vector +pf-kernel+ -68) universal-insert-node "UniversalInsertNode" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -72) usec-to-ticks "USecToTicks" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -76) set-node-pri "SetNodePri" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -80) insert-node-from-head "InsertNodeFromHead" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -84) vfprintf "VFPRINTF" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -88) get-sys-err "GetSysErr" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -92) ticks-to-time-val "TicksToTimeVal" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -96) wait-port "WaitPort" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -100) find-mh "FindMH" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -104) alloc-mem-from-mem-list "AllocMemFromMemList" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -108) free-mem-to-mem-list "FreeMemToMemList" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -112) alloc-mem-list "AllocMemList" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -116) free-mem-list "FreeMemList" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -120) startup "Startup"
  :ret void :args ((argc u32) (argv u32)))
(defsvc-decl (pf-vector +pf-kernel+ -128) item-opened "ItemOpened"
  :ret s32 :args ((task s32) (item s32)))
(defsvc-decl (pf-vector +pf-kernel+ -148) exit-task "exit"
  :ret void :args ((status s32)))
(defsvc-decl (pf-vector +pf-kernel+ -152) find-image "FindImage" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -156) get-mem-alloc-alignment "GetMemAllocAlignment" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -160) get-mem-track-size "GetMemTrackSize" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -164) check-io "CheckIO" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -168) is-mem-readable "IsMemReadable" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -172) is-mem-writable "IsMemWritable" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -176) find-tag-arg "FindTagArg" :signature :unknown)
(defsvc-decl (pf-vector +pf-kernel+ -180) next-tag-arg "NextTagArg" :signature :unknown)

;;; ---- the Graphics folio's vectors

(defsvc-decl (pf-vector +pf-graphics+ -4) map-cel "MapCel" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -8) read-pixel "ReadPixel" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -12) read-clut-color "ReadCLUTColor" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -16) get-pixel-address "GetPixelAddress" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -20) write-pixel "WritePixel" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -36) draw-text16 "DrawText16" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -44) reset-current-font "ResetCurrentFont" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -48) create-screen-group "CreateScreenGroup" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -52) set-read-address "SetReadAddress" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -56) reset-read-address "ResetReadAddress" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -60) set-clip-origin "SetClipOrigin" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -64) enable-vavg "EnableVAVG" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -68) disable-vavg "DisableVAVG" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -72) enable-havg "EnableHAVG" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -76) disable-havg "DisableHAVG" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -80) set-screen-color "SetScreenColor" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -84) reset-screen-colors "ResetScreenColors" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -88) set-screen-colors "SetScreenColors" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -92) delete-screen-group "DeleteScreenGroup" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -96) set-fg-pen "SetFGPen" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -100) set-bg-pen "SetBGPen" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -104) add-screen-group "AddScreenGroup" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -108) remove-screen-group "RemoveScreenGroup" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -112) set-clip-width "SetClipWidth" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -116) set-clip-height "SetClipHeight" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -120) move-to "MoveTo" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -128) draw-char "DrawChar" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -132) draw-to "DrawTo" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -136) fill-rect "FillRect" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -140) set-current-font-ccb "SetCurrentFontCCB" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -144) get-current-font "GetCurrentFont" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -148) draw-text8 "DrawText8" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -152) set-ce-control "SetCEControl" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -160) display-screen "DisplayScreen" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -164) set-vdl "SetVDL" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -168) submit-vdl "SubmitVDL" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -172) draw-cels "DrawCels" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -176) draw-screen-cels "DrawScreenCels" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -180) set-ce-watch-dog "SetCEWatchDog" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -184) get-first-display-info "GetFirstDisplayInfo" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -188) modify-vdl "ModifyVDL" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -192) query-graphics "QueryGraphics" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -196) query-graphics-list "QueryGraphicsList" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -200) display-overlay "DisplayOverlay" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -204) set-vbl-attrs "SetVBLAttrs" :signature :unknown)
(defsvc-decl (pf-vector +pf-graphics+ -208) get-vbl-attrs "GetVBLAttrs" :signature :unknown)

;;; ---- the File folio's vectors

(defsvc-decl (pf-vector +pf-file+ -4) open-disk-stream "OpenDiskStream" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -8) read-disk-stream "ReadDiskStream" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -12) seek-disk-stream "SeekDiskStream" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -16) close-disk-stream "CloseDiskStream" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -20) load-program "LoadProgram" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -24) load-program-prio "LoadProgramPrio" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -28) open-directory-item "OpenDirectoryItem" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -32) open-directory-path "OpenDirectoryPath" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -36) read-directory "ReadDirectory" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -40) close-directory "CloseDirectory" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -44) load-code "LoadCode" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -48) unload-code "UnloadCode" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -52) execute-as-subroutine "ExecuteAsSubroutine" :signature :unknown)
(defsvc-decl (pf-vector +pf-file+ -56) execute-as-thread "ExecuteAsThread" :signature :unknown)

;;; ---- the Audio folio's vectors

(defsvc-decl (pf-vector +pf-audio+ -4) load-ins-template "LoadInsTemplate" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -8) alloc-instrument "AllocInstrument" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -12) load-sample "LoadSample" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -16) grab-knob "GrabKnob" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -20) sleep-audio-ticks "SleepAudioTicks" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -24) debug-sample "DebugSample" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -28) get-num-knobs "GetNumKnobs" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -32) get-knob-name "GetKnobName" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -36) get-audio-item-info "GetAudioItemInfo" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -40) load-instrument "LoadInstrument" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -44) unload-sample "UnloadSample" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -48) scan-sample "ScanSample" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -52) dsp-get-rsrc-alloc "DSPGetRsrcAlloc" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -56) make-sample "MakeSample" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -60) get-audio-rate "GetAudioRate" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -64) get-audio-duration "GetAudioDuration" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -68) sleep-until-time "SleepUntilTime" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -72) get-cue-signal "GetCueSignal" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -76) own-audio-clock "OwnAudioClock" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -80) disown-audio-clock "DisownAudioClock" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -84) dsp-get-ins-rsrc-used "DSPGetInsRsrcUsed" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -88) dsp-get-total-rsrc-used "DSPGetTotalRsrcUsed" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -92) unload-ins-template "UnloadInsTemplate" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -96) unload-instrument "UnloadInstrument" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -100) v-findaudiodevice "FINDAUDIODEVICE" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -104) define-ins-template "DefineInsTemplate" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -108) v-controlaudiodevice "CONTROLAUDIODEVICE" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -112) v-getnuminstruments "GETNUMINSTRUMENTS" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -116) v-getmastertuning "GETMASTERTUNING" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -120) create-tuning "CreateTuning" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -124) delete-tuning "DeleteTuning" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -128) attach-envelope "AttachEnvelope" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -132) detach-envelope "DetachEnvelope" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -136) create-envelope "CreateEnvelope" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -140) delete-envelope "DeleteEnvelope" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -144) attach-sample "AttachSample" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -148) detach-sample "DetachSample" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -152) load-sample-here "LoadSampleHere" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -156) create-delay-line "CreateDelayLine" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -160) delete-delay-line "DeleteDelayLine" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -164) define-sample-here "DefineSampleHere" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -168) get-audio-time "GetAudioTime" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -172) convert12-tet-f16 "Convert12TET_F16" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -176) create-sample "CreateSample" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -180) create-ins-template "CreateInsTemplate" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -184) get-audio-folio-info "GetAudioFolioInfo" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -188) create-instrument "CreateInstrument" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -192) delete-instrument "DeleteInstrument" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -196) create-probe "CreateProbe" :signature :unknown)
(defsvc-decl (pf-vector +pf-audio+ -200) delete-probe "DeleteProbe" :signature :unknown)

;;; ---- the Operamath folio's vectors: 16.16 scalars

(defsvc-decl (pf-vector +pf-math+ -4) mulu-f16 "MulUF16" :signature :unknown)
(defsvc-decl (pf-vector +pf-math+ -8) muls-f16 "MulSF16" :signature :unknown)
(defsvc-decl (pf-vector +pf-math+ -12) divu-f16 "DivUF16" :signature :unknown)
(defsvc-decl (pf-vector +pf-math+ -16) divremu-f16 "DivRemUF16" :signature :unknown)
(defsvc-decl (pf-vector +pf-math+ -20) divs-f16 "DivSF16" :signature :unknown)
(defsvc-decl (pf-vector +pf-math+ -24) divrems-f16 "DivRemSF16" :signature :unknown)
(defsvc-decl (pf-vector +pf-math+ -28) recipu-f16 "RecipUF16" :signature :unknown)
(defsvc-decl (pf-vector +pf-math+ -32) recips-f16 "RecipSF16" :signature :unknown)

;;; ---- the International folio's vectors

(defsvc-decl (pf-vector +pf-intl+ -4) intl-format-number "intlFormatNumber" :signature :unknown)
(defsvc-decl (pf-vector +pf-intl+ -12) intl-transliterate-string "intlTransliterateString" :signature :unknown)
(defsvc-decl (pf-vector +pf-intl+ -16) intl-compare-strings "intlCompareStrings" :signature :unknown)
(defsvc-decl (pf-vector +pf-intl+ -24) intl-get-char-attrs "intlGetCharAttrs" :signature :unknown)
