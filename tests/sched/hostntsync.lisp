;; the build model of a test on host threads with weak-locks and build-time :sync-ntsync
;; (cmake/switch.cmake XSPE_SYNC_HOST=ntsync alongside futex)
(in-package :core)

(defmodel build :family build :role :build :machine :test :mode :hle
  :features (:hle :threads-host :a64-cas :ppc-cas :spu-cas :weak-locks :sync-ntsync))
