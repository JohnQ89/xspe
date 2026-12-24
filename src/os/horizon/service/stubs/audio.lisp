;;;; audio.lisp - the IPC declarations of audio's interfaces that have no body here yet.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Imported once from the user's all_ipc.json ([ALLIPC]) and Switch-Ghidra-Guides' IPC dumps
;;;; ([SWGHIDRA]); edited here from then on (README.md in this folder).

(in-package :os.horizon.service)

(defipc-interface "nn::audio::IUserClientSession" :fallback "stub_ok") ; ounceOnly
(defipc-interface "nn::audio::detail::IAudioDebugManager" :fallback "stub_ok")
(defipc-interface "nn::audio::detail::IAudioInManagerForApplet" :services ("audin:a") :fallback "stub_ok")
(defipc-interface "nn::audio::detail::IAudioOutManagerForApplet" :fallback "stub_ok")
(defipc-interface "nn::audio::detail::IAudioOutManagerForDebugger" :fallback "stub_ok")
(defipc-interface "nn::audio::detail::IAudioRendererManagerForApplet" :services ("audren:a") :fallback "stub_ok")
(defipc-interface "nn::audio::detail::IAudioSnoopManager" :fallback "stub_ok")
(defipc-interface "nn::audio::detail::IAudioSystemManagerForApplet" :services ("aud:a") :fallback "stub_ok")
(defipc-interface "nn::audio::detail::IAudioSystemManagerForDebugger" :services ("aud:d") :fallback "stub_ok")
(defipc-interface "nn::audio::detail::ICodecController" :fallback "stub_ok")
(defipc-interface "nn::audio::detail::IFinalOutputRecorder" :fallback "stub_ok")
(defipc-interface "nn::audio::detail::IFinalOutputRecorderManager" :services ("audrec:u") :fallback "stub_ok")
(defipc-interface "nn::audio::detail::IFinalOutputRecorderManagerForApplet" :services ("audrec:a") :fallback "stub_ok")
(defipc-interface "nn::audio::detail::ISpatialDownmixOutputModeManager" :fallback "stub_ok")
(defipc-interface "nn::audio::devmgr::IUserSession" :fallback "stub_ok")
(defipc-interface "nn::audio::devmgr::IUserSessionManager" :services ("auddmg:u") :fallback "stub_ok") ; ounceOnly
(defipc-interface "nn::audio::sysmix::IExternalStreamSession" :fallback "stub_ok")
(defipc-interface "nn::audio::sysmix::IUserSession" :fallback "stub_ok")
(defipc-interface "nn::audio::sysmix::IUserSessionManager" :services ("audsmx:u") :fallback "stub_ok") ; ounceOnly

(defipc-command "nn::audio::IUserClientSession" 0 "Cmd0"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::IUserClientSession" 1 "Cmd1"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::IUserClientSession" 2 "Cmd2"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::IUserClientSession" 3 "Cmd3"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioDebugManager" 0 "ProfilerStart"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioDebugManager" 1 "ProfilerStop"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioDebugManager" 2 "CpuProfilerStart"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioDebugManager" 3 "CpuProfilerStop"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioInManagerForApplet" 0 "RequestSuspend"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioInManagerForApplet" 1 "RequestResume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioInManagerForApplet" 2 "GetProcessMasterVolume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioInManagerForApplet" 3 "SetProcessMasterVolume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioOutManagerForApplet" 0 "RequestSuspend"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioOutManagerForApplet" 1 "RequestResume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioOutManagerForApplet" 2 "GetProcessMasterVolume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioOutManagerForApplet" 3 "SetProcessMasterVolume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioOutManagerForApplet" 4 "GetProcessRecordVolume"
  :unserved t :nosig t :firmware "4.0.0+")

(defipc-command "nn::audio::detail::IAudioOutManagerForApplet" 5 "SetProcessRecordVolume"
  :unserved t :nosig t :firmware "4.0.0+")

(defipc-command "nn::audio::detail::IAudioOutManagerForDebugger" 0 "RequestSuspend"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioOutManagerForDebugger" 1 "RequestResume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioRendererManagerForApplet" 0 "RequestSuspend"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioRendererManagerForApplet" 1 "RequestResume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioRendererManagerForApplet" 2 "GetProcessMasterVolume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioRendererManagerForApplet" 3 "SetProcessMasterVolume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioRendererManagerForApplet" 4 "RegisterAppletResourceUserId"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioRendererManagerForApplet" 5 "UnregisterAppletResourceUserId"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IAudioRendererManagerForApplet" 6 "GetProcessRecordVolume"
  :unserved t :nosig t :firmware "4.0.0+")

(defipc-command "nn::audio::detail::IAudioRendererManagerForApplet" 7 "SetProcessRecordVolume"
  :unserved t :nosig t :firmware "4.0.0+")

(defipc-command "nn::audio::detail::IAudioSnoopManager" 6 "GetDspUsage"
  :unserved t :nosig t :firmware "6.0.0-16.1.0")

(defipc-command "nn::audio::detail::IAudioSystemManagerForApplet" 10 "GetAppletStateSummaries"
  :unserved t :nosig t :firmware "18.0.0-19.0.1")

(defipc-command "nn::audio::detail::ICodecController" 0 "Initialize"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 1 "Finalize"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 2 "Sleep"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 3 "Wake"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 4 "SetVolume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 5 "GetVolumeMax"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 6 "GetVolumeMin"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 7 "SetActiveTarget"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 8 "GetActiveTarget"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 9 "BindHeadphoneMicJackInterrupt"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 10 "IsHeadphoneMicJackInserted"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 11 "ClearHeadphoneMicJackInterrupt"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ICodecController" 12 "IsRequested"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IFinalOutputRecorderManagerForApplet" 0 "RequestSuspend"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::IFinalOutputRecorderManagerForApplet" 1 "RequestResume"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::detail::ISpatialDownmixOutputModeManager" 0 "Cmd0"
  :unserved t :nosig t :firmware "0.0.0+")

;; UNVERIFIED: the names of nn::audio::devmgr's and nn::audio::sysmix's commands, as Liz gave them on 2026-12-24;
;; IUserSession's 500 is a guess. A command that still says CmdN has no name that we know
(defipc-command "nn::audio::devmgr::IUserSession" 0 "ListVirtualOutputDevices"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 100 "GetDefaultVirtualOutputDevice"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 200 "Cmd200"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 300 "IsVirtualOutputDeviceStreamFormatSupported"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 401 "GetVirtualOutputDeviceProperties"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 500 "AcquireVirtualOutputDeviceStateEvent"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 600 "Cmd600"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 700 "AttachStream"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 800 "DetachStream"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 900 "Cmd900"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 1000 "Cmd1000"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 1500 "Cmd1500"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 1550 "Cmd1550"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 1600 "Cmd1600"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 2000 "Cmd2000"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 2100 "Cmd2100"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 2200 "Cmd2200"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSession" 2301 "Cmd2301"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::devmgr::IUserSessionManager" 0 "OpenUserSession"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 0 "OpenStream"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 1 "CloseStream"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 2 "GetStreamState"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 3 "GetStreamGain"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 4 "SetStreamGain"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 5 "AcquireStreamStateChangeEvent"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 6 "ReleaseStreamStateChangeEvent"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 7 "AcquireStreamDataEvent"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 8 "ReleaseStreamDataEvent"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 9 "ClockStream"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 10 "PrimeStream"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 11 "PurgeStream"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IExternalStreamSession" 12 "RenameStream"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IUserSession" 1 "CreateStream"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IUserSession" 2 "EngageStreams"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IUserSession" 3 "DisengageStreams"
  :unserved t :nosig t :firmware "0.0.0+")

(defipc-command "nn::audio::sysmix::IUserSessionManager" 0 "OpenUserSession"
  :unserved t :nosig t :firmware "0.0.0+")
