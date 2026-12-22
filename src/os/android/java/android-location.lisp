;;;; android-location.lisp - Java classes of android-location, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/location/GnssMeasurementsEvent;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/location/GnssMeasurementsEvent.java")
  (:method "<init>" "()V" () (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/location/GnssMeasurementsEvent$Callback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract)
    :source "android/location/GnssMeasurementsEvent.java" :outer "Landroid/location/GnssMeasurementsEvent;")
  (:field "STATUS_NOT_SUPPORTED" "I" (:public :static :final) 0)
  (:field "STATUS_READY" "I" (:public :static :final) 1)
  (:field "STATUS_LOCATION_DISABLED" "I" (:public :static :final) 2)
  (:field "STATUS_NOT_ALLOWED" "I" (:public :static :final) 3)
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onGnssMeasurementsReceived" "(Landroid/location/GnssMeasurementsEvent;)V" (event-args) (:public))
  (:method "onStatusChanged" "(I)V" (status) (:public)))
(java-class "Landroid/location/GnssStatus;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/location/GnssStatus.java")
  (:field "CONSTELLATION_UNKNOWN" "I" (:public :static :final) 0)
  (:field "CONSTELLATION_GPS" "I" (:public :static :final) 1)
  (:field "CONSTELLATION_SBAS" "I" (:public :static :final) 2)
  (:field "CONSTELLATION_GLONASS" "I" (:public :static :final) 3)
  (:field "CONSTELLATION_QZSS" "I" (:public :static :final) 4)
  (:field "CONSTELLATION_BEIDOU" "I" (:public :static :final) 5)
  (:field "CONSTELLATION_GALILEO" "I" (:public :static :final) 6)
  (:field "CONSTELLATION_IRNSS" "I" (:public :static :final) 7)
  (:field "HAS_EPHEMERIS" "I" (:private :static :final) 1)
  (:field "HAS_ALMANAC" "I" (:private :static :final) 2)
  (:field "USED_IN_FIX" "I" (:private :static :final) 4)
  (:field "HAS_CARRIER" "I" (:private :static :final) 8)
  (:field "HAS_BASEBAND" "I" (:private :static :final) 16)
  (:field "count" "I" (:private :final))
  (:field "svidAndFlags" "[I" (:private :final))
  (:field "cn0" "[F" (:private :final))
  (:field "elevations" "[F" (:private :final))
  (:field "azimuths" "[F" (:private :final))
  (:field "carrierFrequencies" "[F" (:private :final))
  (:field "basebandCn0" "[F" (:private :final))
  (:method "<init>" "(I[I[F[F[F[F[F)V"
      (count svid-and-flags cn0 elevations azimuths carrier-frequencies baseband-cn0) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "count" "I" count)
    (java-set-field "svidAndFlags" "[I" svid-and-flags)
    (java-set-field "cn0" "[F" cn0)
    (java-set-field "elevations" "[F" elevations)
    (java-set-field "azimuths" "[F" azimuths)
    (java-set-field "carrierFrequencies" "[F" carrier-frequencies)
    (java-set-field "basebandCn0" "[F" baseband-cn0))
  (:method "getSatelliteCount" "()I" () (:public) (java-return (java-field "count" "I")))
  (:method "getConstellationType" "(I)I" (satellite-index) (:public)
    (java-return (dex-and-int (dex-shr-int (dex-aget (java-field "svidAndFlags" "[I") satellite-index) 8) 15)))
  (:method "getSvid" "(I)I" (satellite-index) (:public)
    (java-return (dex-ushr-int (dex-aget (java-field "svidAndFlags" "[I") satellite-index) 12)))
  (:method "getCn0DbHz" "(I)F" (satellite-index) (:public)
    (java-return (dex-aget (java-field "cn0" "[F") satellite-index)))
  (:method "getElevationDegrees" "(I)F" (satellite-index) (:public)
    (java-return (dex-aget (java-field "elevations" "[F") satellite-index)))
  (:method "getAzimuthDegrees" "(I)F" (satellite-index) (:public)
    (java-return (dex-aget (java-field "azimuths" "[F") satellite-index)))
  (:method "hasEphemerisData" "(I)Z" (satellite-index) (:public)
    (java-return (b2i (dex-if-nez (dex-and-int (dex-aget (java-field "svidAndFlags" "[I") satellite-index)
                                    (dex-sget :self "HAS_EPHEMERIS" "I"))))))
  (:method "hasAlmanacData" "(I)Z" (satellite-index) (:public)
    (java-return (b2i (dex-if-nez (dex-and-int (dex-aget (java-field "svidAndFlags" "[I") satellite-index)
                                    (dex-sget :self "HAS_ALMANAC" "I"))))))
  (:method "usedInFix" "(I)Z" (satellite-index) (:public)
    (java-return (b2i (dex-if-nez (dex-and-int (dex-aget (java-field "svidAndFlags" "[I") satellite-index)
                                    (dex-sget :self "USED_IN_FIX" "I"))))))
  (:method "hasCarrierFrequencyHz" "(I)Z" (satellite-index) (:public)
    (java-return (b2i (dex-if-nez (dex-and-int (dex-aget (java-field "svidAndFlags" "[I") satellite-index)
                                    (dex-sget :self "HAS_CARRIER" "I"))))))
  (:method "getCarrierFrequencyHz" "(I)F" (satellite-index) (:public)
    (java-return (dex-aget (java-field "carrierFrequencies" "[F") satellite-index)))
  (:method "hasBasebandCn0DbHz" "(I)Z" (satellite-index) (:public)
    (java-return (b2i (dex-if-nez (dex-and-int (dex-aget (java-field "svidAndFlags" "[I") satellite-index)
                                    (dex-sget :self "HAS_BASEBAND" "I"))))))
  (:method "getBasebandCn0DbHz" "(I)F" (satellite-index) (:public)
    (java-return (dex-aget (java-field "basebandCn0" "[F") satellite-index)))
  (:method "equals" "(Ljava/lang/Object;)Z" (o) (:public)
    :form
    (let ((g 0))
      (block method
        (java-return (b2i (and
                            (and
                              (and
                                (and
                                  (and
                                    (and
                                      (and
                                        (java-instance g :self o)
                                        (dex-if-eq (dex-iget g :self "count" "I") (java-field "count" "I")))
                                      (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals" "([I[I)Z"
                                                    (dex-iget-object g :self "svidAndFlags" "[I")
                                                    (java-field "svidAndFlags" "[I"))))
                                    (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals" "([F[F)Z"
                                                  (dex-iget-object g :self "cn0" "[F") (java-field "cn0" "[F"))))
                                  (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals" "([F[F)Z"
                                                (dex-iget-object g :self "elevations" "[F")
                                                (java-field "elevations" "[F"))))
                                (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals" "([F[F)Z"
                                              (dex-iget-object g :self "azimuths" "[F")
                                              (java-field "azimuths" "[F"))))
                              (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals" "([F[F)Z"
                                            (dex-iget-object g :self "carrierFrequencies" "[F")
                                            (java-field "carrierFrequencies" "[F"))))
                            (dex-if-nez (dex-invoke-static "Ljava/util/Arrays;" "equals" "([F[F)Z"
                                          (dex-iget-object g :self "basebandCn0" "[F")
                                          (java-field "basebandCn0" "[F")))))))))
  (:method "hashCode" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-add-int
                     (dex-mul-int 31 (dex-invoke-static "Ljava/util/Arrays;" "hashCode" "([I)I"
                                       (java-field "svidAndFlags" "[I")))
                     (dex-invoke-static "Ljava/util/Arrays;" "hashCode" "([F)I" (java-field "cn0" "[F")))
                   (dex-mul-int 7 (java-field "count" "I"))))))
(java-class "Landroid/location/GnssStatus$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/location/GnssStatus.java"
    :outer "Landroid/location/GnssStatus;")
  (:field "svidAndFlags" "[I" (:private))
  (:field "cn0" "[F" (:private))
  (:field "elevations" "[F" (:private))
  (:field "azimuths" "[F" (:private))
  (:field "carrier" "[F" (:private))
  (:field "baseband" "[F" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "svidAndFlags" "[I" (dex-new-array "[I" 0))
    (java-set-field "cn0" "[F" (dex-new-array "[F" 0))
    (java-set-field "elevations" "[F" (dex-new-array "[F" 0))
    (java-set-field "azimuths" "[F" (dex-new-array "[F" 0))
    (java-set-field "carrier" "[F" (dex-new-array "[F" 0))
    (java-set-field "baseband" "[F" (dex-new-array "[F" 0)))
  (:method "addSatellite" "(IIFFFZZZZFZF)Landroid/location/GnssStatus$Builder;"
      (constellation-type svid cn0-db-hz elevation azimuth has-ephemeris has-almanac used-in-fix
        has-carrier-frequency carrier-frequency has-baseband-cn0-db-hz baseband-cn0-db-hz) (:public)
    (let ((n (dex-array-length (java-field "svidAndFlags" "[I"))))
      (java-set-field "svidAndFlags" "[I"
        (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([II)[I" (java-field "svidAndFlags" "[I")
          (dex-add-int n 1)))
      (let* ((%array-1 (java-field "svidAndFlags" "[I")) (%index-2 n))
        (dex-aput %array-1 %index-2
          (dex-or-int
            (dex-or-int
              (dex-or-int
                (dex-or-int
                  (dex-or-int
                    (dex-or-int (dex-shl-int svid 12) (dex-shl-int (dex-and-int constellation-type 15) 8))
                    (if (dex-if-nez has-ephemeris)
                      (dex-sget "Landroid/location/GnssStatus;" "HAS_EPHEMERIS" "I")
                      0)) (if (dex-if-nez has-almanac)
                            (dex-sget "Landroid/location/GnssStatus;" "HAS_ALMANAC" "I")
                            0)) (if (dex-if-nez used-in-fix)
                                  (dex-sget "Landroid/location/GnssStatus;" "USED_IN_FIX" "I")
                                  0))
              (if (dex-if-nez has-carrier-frequency)
                (dex-sget "Landroid/location/GnssStatus;" "HAS_CARRIER" "I")
                0)) (if (dex-if-nez has-baseband-cn0-db-hz)
                      (dex-sget "Landroid/location/GnssStatus;" "HAS_BASEBAND" "I")
                      0))))
      (java-set-field "cn0" "[F"
        (dex-invoke-static :self "append" "([FF)[F" (java-field "cn0" "[F") cn0-db-hz))
      (java-set-field "elevations" "[F"
        (dex-invoke-static :self "append" "([FF)[F" (java-field "elevations" "[F") elevation))
      (java-set-field "azimuths" "[F"
        (dex-invoke-static :self "append" "([FF)[F" (java-field "azimuths" "[F") azimuth))
      (java-set-field "carrier" "[F"
        (dex-invoke-static :self "append" "([FF)[F" (java-field "carrier" "[F") carrier-frequency))
      (java-set-field "baseband" "[F"
        (dex-invoke-static :self "append" "([FF)[F" (java-field "baseband" "[F") baseband-cn0-db-hz))
      (java-return this)))
  (:method "append" "([FF)[F" (a v) (:private :static)
    (let ((b (dex-invoke-static "Ljava/util/Arrays;" "copyOf" "([FI)[F" a (dex-add-int (dex-array-length a) 1))))
      (let* ((%array-1 b) (%index-2 (dex-array-length a))) (dex-aput %array-1 %index-2 v))
      (java-return b)))
  (:method "clearSatellites" "()Landroid/location/GnssStatus$Builder;" () (:public)
    (java-set-field "svidAndFlags" "[I" (dex-new-array "[I" 0))
    (java-set-field "cn0" "[F"
      (let ((%value-4 (let ((%value-3 (let ((%value-2 (let ((%value-1 (dex-new-array "[F" 0)))
                                                        (java-set-field "baseband" "[F" %value-1)
                                                        %value-1)))
                                        (java-set-field "carrier" "[F" %value-2)
                                        %value-2)))
                        (java-set-field "azimuths" "[F" %value-3)
                        %value-3)))
        (java-set-field "elevations" "[F" %value-4)
        %value-4))
    (java-return this))
  (:method "build" "()Landroid/location/GnssStatus;" () (:public)
    (java-return (java-new "Landroid/location/GnssStatus;" "(I[I[F[F[F[F[F)V"
                   (dex-array-length (java-field "svidAndFlags" "[I")) (java-field "svidAndFlags" "[I")
                   (java-field "cn0" "[F") (java-field "elevations" "[F") (java-field "azimuths" "[F")
                   (java-field "carrier" "[F") (java-field "baseband" "[F")))))
(java-class "Landroid/location/GnssStatus$Callback;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract) :source "android/location/GnssStatus.java"
    :outer "Landroid/location/GnssStatus;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "onStarted" "()V" () (:public))
  (:method "onStopped" "()V" () (:public))
  (:method "onFirstFix" "(I)V" (ttff-millis) (:public))
  (:method "onSatelliteStatusChanged" "(Landroid/location/GnssStatus;)V" (status) (:public)))
(java-class "Landroid/location/GpsSatellite;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/location/GpsSatellite.java")
  (:field "valid" "Z")
  (:field "hasEphemeris" "Z")
  (:field "hasAlmanac" "Z")
  (:field "usedInFix" "Z")
  (:field "prn" "I")
  (:field "snr" "F")
  (:field "elevation" "F")
  (:field "azimuth" "F")
  (:method "<init>" "(I)V" (prn) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "prn" "I" prn))
  (:method "getPrn" "()I" () (:public) (java-return (java-field "prn" "I")))
  (:method "getSnr" "()F" () (:public) (java-return (java-field "snr" "F")))
  (:method "getElevation" "()F" () (:public) (java-return (java-field "elevation" "F")))
  (:method "getAzimuth" "()F" () (:public) (java-return (java-field "azimuth" "F")))
  (:method "hasEphemeris" "()Z" () (:public) (java-return (java-field "hasEphemeris" "Z")))
  (:method "hasAlmanac" "()Z" () (:public) (java-return (java-field "hasAlmanac" "Z")))
  (:method "usedInFix" "()Z" () (:public) (java-return (java-field "usedInFix" "Z"))))
(java-class "Landroid/location/GpsStatus;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/location/GpsStatus.java")
  (:field "GPS_EVENT_STARTED" "I" (:public :static :final) 1)
  (:field "GPS_EVENT_STOPPED" "I" (:public :static :final) 2)
  (:field "GPS_EVENT_FIRST_FIX" "I" (:public :static :final) 3)
  (:field "GPS_EVENT_SATELLITE_STATUS" "I" (:public :static :final) 4)
  (:field "satellites" "Ljava/util/ArrayList;" (:private :final))
  (:field "timeToFirstFix" "I" (:private))
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "satellites" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "getTimeToFirstFix" "()I" () (:public) (java-return (java-field "timeToFirstFix" "I")))
  (:method "getSatellites" "()Ljava/lang/Iterable;" () (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                   (java-field "satellites" "Ljava/util/ArrayList;"))))
  (:method "getMaxSatellites" "()I" () (:public) (java-return 255)))
(java-class "Landroid/location/GpsStatus$Listener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/location/GpsStatus.java" :outer "Landroid/location/GpsStatus;")
  (:method "onGpsStatusChanged" "(I)V" (event) (:public :abstract)))
(java-class "Landroid/location/GpsStatus$NmeaListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/location/GpsStatus.java" :outer "Landroid/location/GpsStatus;")
  (:method "onNmeaReceived" "(JLjava/lang/String;)V" (timestamp nmea) (:public :abstract)))
(java-class "Landroid/location/Location;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public)
    :source "android/location/Location.java")
  (:field "FORMAT_DEGREES" "I" (:public :static :final) 0)
  (:field "FORMAT_MINUTES" "I" (:public :static :final) 1)
  (:field "FORMAT_SECONDS" "I" (:public :static :final) 2)
  (:field "HAS_ALTITUDE" "I" (:private :static :final) 1)
  (:field "HAS_SPEED" "I" (:private :static :final) 2)
  (:field "HAS_BEARING" "I" (:private :static :final) 4)
  (:field "HAS_ACCURACY" "I" (:private :static :final) 8)
  (:field "HAS_VERTICAL_ACCURACY" "I" (:private :static :final) 16)
  (:field "HAS_SPEED_ACCURACY" "I" (:private :static :final) 32)
  (:field "HAS_BEARING_ACCURACY" "I" (:private :static :final) 64)
  (:field "HAS_MOCK" "I" (:private :static :final) 128)
  (:field "provider" "Ljava/lang/String;" (:private))
  (:field "time" "J" (:private))
  (:field "elapsedRealtimeNanos" "J" (:private))
  (:field "latitude" "D" (:private))
  (:field "longitude" "D" (:private))
  (:field "altitude" "D" (:private))
  (:field "speed" "F" (:private))
  (:field "bearing" "F" (:private))
  (:field "accuracy" "F" (:private))
  (:field "verticalAccuracy" "F" (:private))
  (:field "speedAccuracy" "F" (:private))
  (:field "bearingAccuracy" "F" (:private))
  (:field "fields" "I" (:private))
  (:field "extras" "Landroid/os/Bundle;" (:private))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;)V" (provider) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "provider" "Ljava/lang/String;" provider))
  (:method "<init>" "(Landroid/location/Location;)V" (l) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (dex-invoke-virtual this :self "set" "(Landroid/location/Location;)V" l))
  (:method "set" "(Landroid/location/Location;)V" (l) (:public)
    (java-set-field "provider" "Ljava/lang/String;" (dex-iget-object l :self "provider" "Ljava/lang/String;"))
    (java-set-field "time" "J" (dex-iget-wide l :self "time" "J"))
    (java-set-field "elapsedRealtimeNanos" "J" (dex-iget-wide l :self "elapsedRealtimeNanos" "J"))
    (java-set-field "latitude" "D" (dex-iget-wide l :self "latitude" "D"))
    (java-set-field "longitude" "D" (dex-iget-wide l :self "longitude" "D"))
    (java-set-field "altitude" "D" (dex-iget-wide l :self "altitude" "D"))
    (java-set-field "speed" "F" (dex-iget l :self "speed" "F"))
    (java-set-field "bearing" "F" (dex-iget l :self "bearing" "F"))
    (java-set-field "accuracy" "F" (dex-iget l :self "accuracy" "F"))
    (java-set-field "verticalAccuracy" "F" (dex-iget l :self "verticalAccuracy" "F"))
    (java-set-field "speedAccuracy" "F" (dex-iget l :self "speedAccuracy" "F"))
    (java-set-field "bearingAccuracy" "F" (dex-iget l :self "bearingAccuracy" "F"))
    (java-set-field "fields" "I" (dex-iget l :self "fields" "I"))
    (java-set-field "extras" "Landroid/os/Bundle;"
      (if (dex-if-nez (dex-iget-object l :self "extras" "Landroid/os/Bundle;"))
        (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V"
          (dex-iget-object l :self "extras" "Landroid/os/Bundle;"))
        0)))
  (:method "reset" "()V" () (:public)
    (dex-invoke-virtual this :self "set" "(Landroid/location/Location;)V"
      (java-new :self "(Ljava/lang/String;)V" 0)))
  (:method "has" "(I)Z" (f) (:private)
    (java-return (b2i (dex-if-nez (dex-and-int (java-field "fields" "I") f)))))
  (:method "put" "(IZ)V" (f on) (:private)
    (java-set-field "fields" "I"
      (if (dex-if-nez on)
        (dex-or-int (java-field "fields" "I") f)
        (dex-and-int (java-field "fields" "I") (dex-not-int f)))))
  (:method "getProvider" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "provider" "Ljava/lang/String;")))
  (:method "setProvider" "(Ljava/lang/String;)V" (provider) (:public)
    (java-set-field "provider" "Ljava/lang/String;" provider))
  (:method "getTime" "()J" () (:public) (java-return (java-field "time" "J")))
  (:method "setTime" "(J)V" (time) (:public) (java-set-field "time" "J" time))
  (:method "getElapsedRealtimeNanos" "()J" () (:public) (java-return (java-field "elapsedRealtimeNanos" "J")))
  (:method "setElapsedRealtimeNanos" "(J)V" (nanos) (:public)
    (java-set-field "elapsedRealtimeNanos" "J" nanos))
  (:method "getElapsedRealtimeMillis" "()J" () (:public)
    (java-return (dex-div-long (java-field "elapsedRealtimeNanos" "J") (dex-int-to-long 1000000))))
  (:method "getLatitude" "()D" () (:public) (java-return (java-field "latitude" "D")))
  (:method "setLatitude" "(D)V" (latitude) (:public) (java-set-field "latitude" "D" latitude))
  (:method "getLongitude" "()D" () (:public) (java-return (java-field "longitude" "D")))
  (:method "setLongitude" "(D)V" (longitude) (:public) (java-set-field "longitude" "D" longitude))
  (:method "hasAltitude" "()Z" () (:public)
    (java-return (dex-invoke-direct this :self "has" "(I)Z" (dex-sget :self "HAS_ALTITUDE" "I"))))
  (:method "getAltitude" "()D" () (:public) (java-return (java-field "altitude" "D")))
  (:method "setAltitude" "(D)V" (altitude) (:public)
    (java-set-field "altitude" "D" altitude)
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_ALTITUDE" "I") 1))
  (:method "removeAltitude" "()V" () (:public)
    (java-set-field "altitude" "D" (dex-int-to-double 0))
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_ALTITUDE" "I") 0))
  (:method "hasSpeed" "()Z" () (:public)
    (java-return (dex-invoke-direct this :self "has" "(I)Z" (dex-sget :self "HAS_SPEED" "I"))))
  (:method "getSpeed" "()F" () (:public) (java-return (java-field "speed" "F")))
  (:method "setSpeed" "(F)V" (speed) (:public)
    (java-set-field "speed" "F" speed)
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_SPEED" "I") 1))
  (:method "removeSpeed" "()V" () (:public)
    (java-set-field "speed" "F" (dex-int-to-float 0))
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_SPEED" "I") 0))
  (:method "hasBearing" "()Z" () (:public)
    (java-return (dex-invoke-direct this :self "has" "(I)Z" (dex-sget :self "HAS_BEARING" "I"))))
  (:method "getBearing" "()F" () (:public) (java-return (java-field "bearing" "F")))
  (:method "setBearing" "(F)V" (bearing) (:public)
    (let ((b (dex-rem-float bearing (dex-const-float #x43B40000))))
      (java-set-field "bearing" "F"
        (if (dex-if-ltz (dex-cmpg-float b (dex-int-to-float 0)))
          (dex-add-float b (dex-const-float #x43B40000))
          b))
      (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_BEARING" "I") 1)))
  (:method "removeBearing" "()V" () (:public)
    (java-set-field "bearing" "F" (dex-int-to-float 0))
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_BEARING" "I") 0))
  (:method "hasAccuracy" "()Z" () (:public)
    (java-return (dex-invoke-direct this :self "has" "(I)Z" (dex-sget :self "HAS_ACCURACY" "I"))))
  (:method "getAccuracy" "()F" () (:public) (java-return (java-field "accuracy" "F")))
  (:method "setAccuracy" "(F)V" (accuracy) (:public)
    (java-set-field "accuracy" "F" accuracy)
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_ACCURACY" "I") 1))
  (:method "removeAccuracy" "()V" () (:public)
    (java-set-field "accuracy" "F" (dex-int-to-float 0))
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_ACCURACY" "I") 0))
  (:method "hasVerticalAccuracy" "()Z" () (:public)
    (java-return (dex-invoke-direct this :self "has" "(I)Z" (dex-sget :self "HAS_VERTICAL_ACCURACY" "I"))))
  (:method "getVerticalAccuracyMeters" "()F" () (:public) (java-return (java-field "verticalAccuracy" "F")))
  (:method "setVerticalAccuracyMeters" "(F)V" (meters) (:public)
    (java-set-field "verticalAccuracy" "F" meters)
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_VERTICAL_ACCURACY" "I") 1))
  (:method "hasSpeedAccuracy" "()Z" () (:public)
    (java-return (dex-invoke-direct this :self "has" "(I)Z" (dex-sget :self "HAS_SPEED_ACCURACY" "I"))))
  (:method "getSpeedAccuracyMetersPerSecond" "()F" () (:public)
    (java-return (java-field "speedAccuracy" "F")))
  (:method "setSpeedAccuracyMetersPerSecond" "(F)V" (value) (:public)
    (java-set-field "speedAccuracy" "F" value)
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_SPEED_ACCURACY" "I") 1))
  (:method "hasBearingAccuracy" "()Z" () (:public)
    (java-return (dex-invoke-direct this :self "has" "(I)Z" (dex-sget :self "HAS_BEARING_ACCURACY" "I"))))
  (:method "getBearingAccuracyDegrees" "()F" () (:public) (java-return (java-field "bearingAccuracy" "F")))
  (:method "setBearingAccuracyDegrees" "(F)V" (degrees) (:public)
    (java-set-field "bearingAccuracy" "F" degrees)
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_BEARING_ACCURACY" "I") 1))
  (:method "isFromMockProvider" "()Z" () (:public)
    (java-return (dex-invoke-direct this :self "has" "(I)Z" (dex-sget :self "HAS_MOCK" "I"))))
  (:method "isMock" "()Z" () (:public)
    (java-return (dex-invoke-direct this :self "has" "(I)Z" (dex-sget :self "HAS_MOCK" "I"))))
  (:method "setMock" "(Z)V" (mock) (:public)
    (dex-invoke-direct this :self "put" "(IZ)V" (dex-sget :self "HAS_MOCK" "I") mock))
  (:method "getExtras" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "extras" "Landroid/os/Bundle;")))
  (:method "setExtras" "(Landroid/os/Bundle;)V" (extras) (:public)
    (java-set-field "extras" "Landroid/os/Bundle;"
      (if (dex-if-nez extras) (java-new "Landroid/os/Bundle;" "(Landroid/os/Bundle;)V" extras) 0)))
  (:method "toString" "()Ljava/lang/String;" () (:public)
    (java-return (java-string "Location[" ("Ljava/lang/String;" (java-field "provider" "Ljava/lang/String;"))
                   " " ("D" (java-field "latitude" "D")) "," ("D" (java-field "longitude" "D"))
                   ("Ljava/lang/String;" (if (dex-if-nez (dex-invoke-virtual this :self "hasAccuracy" "()Z"))
                                           (java-string " hAcc=" ("F" (java-field "accuracy" "F")))
                                           (dex-const-string ""))) "]")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "provider" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "fields" "I"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeLong" "(J)V" (java-field "time" "J"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeLong" "(J)V" (java-field "elapsedRealtimeNanos" "J"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeDouble" "(D)V" (java-field "latitude" "D"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeDouble" "(D)V" (java-field "longitude" "D"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeDouble" "(D)V" (java-field "altitude" "D"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeFloat" "(F)V" (java-field "speed" "F"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeFloat" "(F)V" (java-field "bearing" "F"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeFloat" "(F)V" (java-field "accuracy" "F"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeFloat" "(F)V" (java-field "verticalAccuracy" "F"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeFloat" "(F)V" (java-field "speedAccuracy" "F"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeFloat" "(F)V" (java-field "bearingAccuracy" "F"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeBundle" "(Landroid/os/Bundle;)V"
      (java-field "extras" "Landroid/os/Bundle;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/location/Location$1;" "()V"))))
(java-class "Landroid/location/Location$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/location/Location.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/location/Location;" (in) (:public)
    (let ((l (java-new "Landroid/location/Location;" "(Ljava/lang/String;)V"
               (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;"))))
      (dex-iput l "Landroid/location/Location;" "fields" "I"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I"))
      (dex-iput-wide l "Landroid/location/Location;" "time" "J"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readLong" "()J"))
      (dex-iput-wide l "Landroid/location/Location;" "elapsedRealtimeNanos" "J"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readLong" "()J"))
      (dex-iput-wide l "Landroid/location/Location;" "latitude" "D"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readDouble" "()D"))
      (dex-iput-wide l "Landroid/location/Location;" "longitude" "D"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readDouble" "()D"))
      (dex-iput-wide l "Landroid/location/Location;" "altitude" "D"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readDouble" "()D"))
      (dex-iput l "Landroid/location/Location;" "speed" "F"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readFloat" "()F"))
      (dex-iput l "Landroid/location/Location;" "bearing" "F"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readFloat" "()F"))
      (dex-iput l "Landroid/location/Location;" "accuracy" "F"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readFloat" "()F"))
      (dex-iput l "Landroid/location/Location;" "verticalAccuracy" "F"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readFloat" "()F"))
      (dex-iput l "Landroid/location/Location;" "speedAccuracy" "F"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readFloat" "()F"))
      (dex-iput l "Landroid/location/Location;" "bearingAccuracy" "F"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readFloat" "()F"))
      (dex-iput-object l "Landroid/location/Location;" "extras" "Landroid/os/Bundle;"
        (dex-invoke-virtual in "Landroid/os/Parcel;" "readBundle" "()Landroid/os/Bundle;"))
      (java-return l)))
  (:method "newArray" "(I)[Landroid/location/Location;" (size) (:public)
    (java-return (dex-new-array "[Landroid/location/Location;" size))))
(java-class "Landroid/location/LocationListener;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/location/LocationListener.java")
  (:method "onLocationChanged" "(Landroid/location/Location;)V" (location) (:public :abstract))
  (:method "onLocationChanged" "(Ljava/util/List;)V" (locations) (:public)
    (java-for-each (l "Ljava/util/List;" locations :as "Landroid/location/Location;")
      (dex-invoke-interface this :self "onLocationChanged" "(Landroid/location/Location;)V" l)))
  (:method "onFlushComplete" "(I)V" (request-code) (:public))
  (:method "onStatusChanged" "(Ljava/lang/String;ILandroid/os/Bundle;)V" (provider status extras) (:public))
  (:method "onProviderEnabled" "(Ljava/lang/String;)V" (provider) (:public))
  (:method "onProviderDisabled" "(Ljava/lang/String;)V" (provider) (:public)))
(java-class "Landroid/location/LocationManager;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/location/LocationManager.java")
  (:field "GPS_PROVIDER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "gps"))
  (:field "NETWORK_PROVIDER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "network"))
  (:field "PASSIVE_PROVIDER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "passive"))
  (:field "FUSED_PROVIDER" "Ljava/lang/String;" (:public :static :final) (dex-const-string "fused"))
  (:field "KEY_LOCATION_CHANGED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "location"))
  (:field "KEY_PROVIDER_ENABLED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "providerEnabled"))
  (:field "KEY_STATUS_CHANGED" "Ljava/lang/String;" (:public :static :final) (dex-const-string "status"))
  (:field "KEY_FLUSH_COMPLETE" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "flushComplete"))
  (:field "KEY_LOCATIONS" "Ljava/lang/String;" (:public :static :final) (dex-const-string "locations"))
  (:field "MODE_CHANGED_ACTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.location.MODE_CHANGED"))
  (:field "PROVIDERS_CHANGED_ACTION" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.location.PROVIDERS_CHANGED"))
  (:field "EXTRA_PROVIDER_NAME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.location.extra.PROVIDER_NAME"))
  (:field "EXTRA_PROVIDER_ENABLED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.location.extra.PROVIDER_ENABLED"))
  (:field "EXTRA_LOCATION_ENABLED" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "android.location.extra.LOCATION_ENABLED"))
  (:field "PROVIDERS" "Ljava/util/List;" (:private :static :final))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getAllProviders" "()Ljava/util/List;" () (:public)
    (java-return (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                   (dex-sget-object :self "PROVIDERS" "Ljava/util/List;"))))
  (:method "getProviders" "(Z)Ljava/util/List;" (enabled-only) (:public)
    (java-return (if (dex-if-nez enabled-only)
                   (java-new "Ljava/util/ArrayList;" "()V")
                   (dex-invoke-virtual this :self "getAllProviders" "()Ljava/util/List;"))))
  (:method "hasProvider" "(Ljava/lang/String;)Z" (provider) (:public)
    (java-return (dex-invoke-interface (dex-sget-object :self "PROVIDERS" "Ljava/util/List;")
                   "Ljava/util/List;" "contains" "(Ljava/lang/Object;)Z" provider)))
  (:method "getProvider" "(Ljava/lang/String;)Landroid/location/LocationProvider;" (name) (:public)
    (when (dex-if-eqz name)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "invalid null provider"))))
    (java-return (if (dex-if-nez (dex-invoke-virtual this :self "hasProvider" "(Ljava/lang/String;)Z" name))
                   (java-new "Landroid/location/LocationProvider;" "(Ljava/lang/String;)V" name)
                   0)))
  (:method "isLocationEnabled" "()Z" () (:public) (java-return 0))
  (:method "isProviderEnabled" "(Ljava/lang/String;)Z" (provider) (:public)
    (when (dex-if-eqz provider)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "invalid null provider"))))
    (java-return 0))
  (:method "getLastKnownLocation" "(Ljava/lang/String;)Landroid/location/Location;" (provider) (:public)
    (java-return 0))
  (:method "getCurrentLocation"
      "(Ljava/lang/String;Landroid/os/CancellationSignal;Ljava/util/concurrent/Executor;Ljava/util/function/Consumer;)V"
      (provider cancellation-signal executor consumer) (:public)
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$getCurrentLocation$0" "(Ljava/util/function/Consumer;)V") consumer)))
  (:method "requestLocationUpdates"
      "(Ljava/lang/String;JFLandroid/location/LocationListener;Landroid/os/Looper;)V"
      (provider min-time-ms min-distance-m listener looper) (:public)
    (when (dex-if-eqz provider)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "invalid null provider"))))
    (when (dex-if-eqz listener)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "invalid null listener"))))
    (dex-invoke-virtual
      (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
        (if (dex-if-nez looper)
          looper
          (if (dex-if-nez (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;"))
            (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")
            (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;"))))
      "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$requestLocationUpdates$1"
          "(Landroid/location/LocationListener;Ljava/lang/String;)V") listener provider)))
  (:method "requestLocationUpdates" "(Ljava/lang/String;JFLandroid/location/LocationListener;)V"
      (provider min-time-ms min-distance-m listener) (:public)
    (dex-invoke-virtual this :self "requestLocationUpdates"
      "(Ljava/lang/String;JFLandroid/location/LocationListener;Landroid/os/Looper;)V" provider min-time-ms
      min-distance-m listener 0))
  (:method "requestLocationUpdates"
      "(Ljava/lang/String;JFLjava/util/concurrent/Executor;Landroid/location/LocationListener;)V"
      (provider min-time-ms min-distance-m executor listener) (:public)
    (dex-invoke-virtual this :self "requestLocationUpdates"
      "(Ljava/lang/String;Landroid/location/LocationRequest;Ljava/util/concurrent/Executor;Landroid/location/LocationListener;)V"
      provider
      (dex-invoke-virtual
        (dex-invoke-virtual (java-new "Landroid/location/LocationRequest$Builder;" "(J)V" min-time-ms)
          "Landroid/location/LocationRequest$Builder;" "setMinUpdateDistanceMeters"
          "(F)Landroid/location/LocationRequest$Builder;" min-distance-m)
        "Landroid/location/LocationRequest$Builder;" "build" "()Landroid/location/LocationRequest;") executor
      listener))
  (:method "requestLocationUpdates"
      "(Ljava/lang/String;Landroid/location/LocationRequest;Ljava/util/concurrent/Executor;Landroid/location/LocationListener;)V"
      (provider location-request executor listener) (:public)
    (when (dex-if-eqz provider)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "invalid null provider"))))
    (when (dex-if-eqz listener)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "invalid null listener"))))
    (dex-invoke-interface executor "Ljava/util/concurrent/Executor;" "execute" "(Ljava/lang/Runnable;)V"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
        (:invoke-static :self "lambda$requestLocationUpdates$2"
          "(Landroid/location/LocationListener;Ljava/lang/String;)V") listener provider)))
  (:method "removeUpdates" "(Landroid/location/LocationListener;)V" (listener) (:public))
  (:method "getGnssHardwareModelName" "()Ljava/lang/String;" () (:public) (java-return 0))
  (:method "getGnssYearOfHardware" "()I" () (:public) (java-return 0))
  (:method "registerGnssStatusCallback" "(Landroid/location/GnssStatus$Callback;Landroid/os/Handler;)Z"
      (callback handler) (:public)
    (java-return 0))
  (:method "registerGnssStatusCallback"
      "(Ljava/util/concurrent/Executor;Landroid/location/GnssStatus$Callback;)Z" (executor callback) (:public)
    (java-return 0))
  (:method "unregisterGnssStatusCallback" "(Landroid/location/GnssStatus$Callback;)V" (callback) (:public))
  (:method "registerGnssMeasurementsCallback"
      "(Landroid/location/GnssMeasurementsEvent$Callback;Landroid/os/Handler;)Z" (callback handler) (:public)
    (java-return 0))
  (:method "registerGnssMeasurementsCallback"
      "(Ljava/util/concurrent/Executor;Landroid/location/GnssMeasurementsEvent$Callback;)Z"
      (executor callback) (:public)
    (java-return 0))
  (:method "unregisterGnssMeasurementsCallback" "(Landroid/location/GnssMeasurementsEvent$Callback;)V"
      (callback) (:public))
  (:method "addGpsStatusListener" "(Landroid/location/GpsStatus$Listener;)Z" (listener) (:public)
    (java-return 0))
  (:method "removeGpsStatusListener" "(Landroid/location/GpsStatus$Listener;)V" (listener) (:public))
  (:method "getGpsStatus" "(Landroid/location/GpsStatus;)Landroid/location/GpsStatus;" (status) (:public)
    (java-return (if (dex-if-nez status) status (java-new "Landroid/location/GpsStatus;" "()V"))))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "PROVIDERS" "Ljava/util/List;"
      (dex-invoke-static "Ljava/util/List;" "of"
        "(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/List;"
        (dex-sget-object :self "PASSIVE_PROVIDER" "Ljava/lang/String;")
        (dex-sget-object :self "GPS_PROVIDER" "Ljava/lang/String;")
        (dex-sget-object :self "NETWORK_PROVIDER" "Ljava/lang/String;")
        (dex-sget-object :self "FUSED_PROVIDER" "Ljava/lang/String;"))))
  (:method "lambda$getCurrentLocation$0" "(Ljava/util/function/Consumer;)V" (consumer)
      (:private :static :synthetic)
    (dex-invoke-interface consumer "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V" 0))
  (:method "lambda$requestLocationUpdates$1" "(Landroid/location/LocationListener;Ljava/lang/String;)V"
      (listener provider) (:private :static :synthetic)
    (dex-invoke-interface listener "Landroid/location/LocationListener;" "onProviderDisabled"
      "(Ljava/lang/String;)V" provider))
  (:method "lambda$requestLocationUpdates$2" "(Landroid/location/LocationListener;Ljava/lang/String;)V"
      (listener provider) (:private :static :synthetic)
    (dex-invoke-interface listener "Landroid/location/LocationListener;" "onProviderDisabled"
      "(Ljava/lang/String;)V" provider)))
(java-class "Landroid/location/LocationProvider;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/location/LocationProvider.java")
  (:field "OUT_OF_SERVICE" "I" (:public :static :final) 0)
  (:field "TEMPORARILY_UNAVAILABLE" "I" (:public :static :final) 1)
  (:field "AVAILABLE" "I" (:public :static :final) 2)
  (:field "name" "Ljava/lang/String;" (:private :final))
  (:method "<init>" "(Ljava/lang/String;)V" (name) (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "name" "Ljava/lang/String;" name))
  (:method "getName" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "name" "Ljava/lang/String;")))
  (:method "requiresNetwork" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "name" "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                   "(Ljava/lang/Object;)Z"
                   (dex-sget-object "Landroid/location/LocationManager;" "NETWORK_PROVIDER"
                     "Ljava/lang/String;"))))
  (:method "requiresSatellite" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "name" "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                   "(Ljava/lang/Object;)Z"
                   (dex-sget-object "Landroid/location/LocationManager;" "GPS_PROVIDER" "Ljava/lang/String;"))))
  (:method "requiresCell" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "name" "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                   "(Ljava/lang/Object;)Z"
                   (dex-sget-object "Landroid/location/LocationManager;" "NETWORK_PROVIDER"
                     "Ljava/lang/String;"))))
  (:method "hasMonetaryCost" "()Z" () (:public) (java-return 0))
  (:method "supportsAltitude" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "name" "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                   "(Ljava/lang/Object;)Z"
                   (dex-sget-object "Landroid/location/LocationManager;" "GPS_PROVIDER" "Ljava/lang/String;"))))
  (:method "supportsSpeed" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "name" "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                   "(Ljava/lang/Object;)Z"
                   (dex-sget-object "Landroid/location/LocationManager;" "GPS_PROVIDER" "Ljava/lang/String;"))))
  (:method "supportsBearing" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "name" "Ljava/lang/String;") "Ljava/lang/String;" "equals"
                   "(Ljava/lang/Object;)Z"
                   (dex-sget-object "Landroid/location/LocationManager;" "GPS_PROVIDER" "Ljava/lang/String;"))))
  (:method "getPowerRequirement" "()I" () (:public) (java-return 1))
  (:method "getAccuracy" "()I" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual (java-field "name" "Ljava/lang/String;")
                                   "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z"
                                   (dex-sget-object "Landroid/location/LocationManager;" "GPS_PROVIDER"
                                     "Ljava/lang/String;")))
                   1
                   2))))
(java-class "Landroid/location/LocationRequest;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/location/LocationRequest.java")
  (:field "PASSIVE_INTERVAL" "J" (:public :static :final) 9223372036854775807)
  (:field "QUALITY_HIGH_ACCURACY" "I" (:public :static :final) 100)
  (:field "QUALITY_BALANCED_POWER_ACCURACY" "I" (:public :static :final) 102)
  (:field "QUALITY_LOW_POWER" "I" (:public :static :final) 104)
  (:field "interval" "J" (:private :final))
  (:field "minUpdateInterval" "J" (:private :final))
  (:field "duration" "J" (:private :final))
  (:field "maxUpdateDelay" "J" (:private :final))
  (:field "quality" "I" (:private :final))
  (:field "maxUpdates" "I" (:private :final))
  (:field "minUpdateDistance" "F" (:private :final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(JIJIJFJ)V"
      (interval quality duration max-updates min-update-interval min-update-distance max-update-delay)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "interval" "J" interval)
    (java-set-field "quality" "I" quality)
    (java-set-field "duration" "J" duration)
    (java-set-field "maxUpdates" "I" max-updates)
    (java-set-field "minUpdateInterval" "J" min-update-interval)
    (java-set-field "minUpdateDistance" "F" min-update-distance)
    (java-set-field "maxUpdateDelay" "J" max-update-delay))
  (:method "getIntervalMillis" "()J" () (:public) (java-return (java-field "interval" "J")))
  (:method "getQuality" "()I" () (:public) (java-return (java-field "quality" "I")))
  (:method "getDurationMillis" "()J" () (:public) (java-return (java-field "duration" "J")))
  (:method "getMaxUpdates" "()I" () (:public) (java-return (java-field "maxUpdates" "I")))
  (:method "getMinUpdateIntervalMillis" "()J" () (:public) (java-return (java-field "minUpdateInterval" "J")))
  (:method "getMinUpdateDistanceMeters" "()F" () (:public) (java-return (java-field "minUpdateDistance" "F")))
  (:method "getMaxUpdateDelayMillis" "()J" () (:public) (java-return (java-field "maxUpdateDelay" "J")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/location/LocationRequest$1;" "()V"))))
(java-class "Landroid/location/LocationRequest$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/location/LocationRequest.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/location/LocationRequest;" (in) (:public)
    (java-return (dex-check-cast "Landroid/location/LocationRequest;"
                   (dex-invoke-virtual in "Landroid/os/Parcel;" "readValue"
                     "(Ljava/lang/ClassLoader;)Ljava/lang/Object;" 0))))
  (:method "newArray" "(I)[Landroid/location/LocationRequest;" (size) (:public)
    (java-return (dex-new-array "[Landroid/location/LocationRequest;" size))))
(java-class "Landroid/location/LocationRequest$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/location/LocationRequest.java" :outer "Landroid/location/LocationRequest;")
  (:field "IMPLICIT_MIN_UPDATE_INTERVAL" "J" (:private :static :final) -1)
  (:field "interval" "J" (:private))
  (:field "quality" "I" (:private))
  (:field "duration" "J" (:private))
  (:field "maxUpdates" "I" (:private))
  (:field "minUpdateInterval" "J" (:private))
  (:field "minUpdateDistance" "F" (:private))
  (:field "maxUpdateDelay" "J" (:private))
  (:method "<init>" "(J)V" (interval-millis) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "quality" "I"
      (dex-sget "Landroid/location/LocationRequest;" "QUALITY_BALANCED_POWER_ACCURACY" "I"))
    (java-set-field "duration" "J" (dex-sget-wide "Ljava/lang/Long;" "MAX_VALUE" "J"))
    (java-set-field "maxUpdates" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "minUpdateInterval" "J" (dex-sget-wide :self "IMPLICIT_MIN_UPDATE_INTERVAL" "J"))
    (dex-invoke-virtual this :self "setIntervalMillis" "(J)Landroid/location/LocationRequest$Builder;"
      interval-millis))
  (:method "<init>" "(Landroid/location/LocationRequest;)V" (r) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "quality" "I"
      (dex-sget "Landroid/location/LocationRequest;" "QUALITY_BALANCED_POWER_ACCURACY" "I"))
    (java-set-field "duration" "J" (dex-sget-wide "Ljava/lang/Long;" "MAX_VALUE" "J"))
    (java-set-field "maxUpdates" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "minUpdateInterval" "J" (dex-sget-wide :self "IMPLICIT_MIN_UPDATE_INTERVAL" "J"))
    (java-set-field "interval" "J" (dex-iget-wide r "Landroid/location/LocationRequest;" "interval" "J"))
    (java-set-field "quality" "I" (dex-iget r "Landroid/location/LocationRequest;" "quality" "I"))
    (java-set-field "duration" "J" (dex-iget-wide r "Landroid/location/LocationRequest;" "duration" "J"))
    (java-set-field "maxUpdates" "I" (dex-iget r "Landroid/location/LocationRequest;" "maxUpdates" "I"))
    (java-set-field "minUpdateInterval" "J"
      (dex-iget-wide r "Landroid/location/LocationRequest;" "minUpdateInterval" "J"))
    (java-set-field "minUpdateDistance" "F"
      (dex-iget r "Landroid/location/LocationRequest;" "minUpdateDistance" "F"))
    (java-set-field "maxUpdateDelay" "J"
      (dex-iget-wide r "Landroid/location/LocationRequest;" "maxUpdateDelay" "J")))
  (:method "positive" "(JLjava/lang/String;)J" (v what) (:private :static)
    (when (dex-if-ltz (dex-cmp-long v (dex-int-to-long 0)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string ("Ljava/lang/String;" what) " must be greater than or equal to 0"))))
    (java-return v))
  (:method "setIntervalMillis" "(J)Landroid/location/LocationRequest$Builder;" (interval-millis) (:public)
    (java-set-field "interval" "J"
      (dex-invoke-static :self "positive" "(JLjava/lang/String;)J" interval-millis
        (dex-const-string "intervalMillis")))
    (java-return this))
  (:method "setQuality" "(I)Landroid/location/LocationRequest$Builder;" (quality) (:public)
    (when (and
            (and
              (dex-if-ne quality (dex-sget "Landroid/location/LocationRequest;" "QUALITY_HIGH_ACCURACY" "I"))
              (dex-if-ne quality (dex-sget "Landroid/location/LocationRequest;"
                                   "QUALITY_BALANCED_POWER_ACCURACY" "I")))
            (dex-if-ne quality (dex-sget "Landroid/location/LocationRequest;" "QUALITY_LOW_POWER" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "quality must be a defined QUALITY constant, not " ("I" quality)))))
    (java-set-field "quality" "I" quality)
    (java-return this))
  (:method "setDurationMillis" "(J)Landroid/location/LocationRequest$Builder;" (duration-millis) (:public)
    (when (dex-if-lez (dex-cmp-long duration-millis (dex-int-to-long 0)))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "durationMillis must be greater than 0"))))
    (java-set-field "duration" "J" duration-millis)
    (java-return this))
  (:method "setMaxUpdates" "(I)Landroid/location/LocationRequest$Builder;" (max-updates) (:public)
    (when (dex-if-lez max-updates)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "maxUpdates must be greater than 0"))))
    (java-set-field "maxUpdates" "I" max-updates)
    (java-return this))
  (:method "setMinUpdateIntervalMillis" "(J)Landroid/location/LocationRequest$Builder;"
      (min-update-interval-millis) (:public)
    (java-set-field "minUpdateInterval" "J"
      (dex-invoke-static :self "positive" "(JLjava/lang/String;)J" min-update-interval-millis
        (dex-const-string "minUpdateIntervalMillis")))
    (java-return this))
  (:method "clearMinUpdateIntervalMillis" "()Landroid/location/LocationRequest$Builder;" () (:public)
    (java-set-field "minUpdateInterval" "J" (dex-sget-wide :self "IMPLICIT_MIN_UPDATE_INTERVAL" "J"))
    (java-return this))
  (:method "setMinUpdateDistanceMeters" "(F)Landroid/location/LocationRequest$Builder;"
      (min-update-distance-meters) (:public)
    (when (not (dex-if-gez (dex-cmpl-float min-update-distance-meters (dex-int-to-float 0))))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "minUpdateDistanceMeters must be greater than or equal to 0"))))
    (java-set-field "minUpdateDistance" "F" min-update-distance-meters)
    (java-return this))
  (:method "setMaxUpdateDelayMillis" "(J)Landroid/location/LocationRequest$Builder;" (max-update-delay-millis)
      (:public)
    (java-set-field "maxUpdateDelay" "J"
      (dex-invoke-static :self "positive" "(JLjava/lang/String;)J" max-update-delay-millis
        (dex-const-string "maxUpdateDelayMillis")))
    (java-return this))
  (:method "build" "()Landroid/location/LocationRequest;" () (:public)
    (when (and
            (dex-if-eqz (dex-cmp-long (java-field "interval" "J")
                          (dex-sget-wide "Landroid/location/LocationRequest;" "PASSIVE_INTERVAL" "J")))
            (dex-if-eqz (dex-cmp-long (java-field "minUpdateInterval" "J")
                          (dex-sget-wide :self "IMPLICIT_MIN_UPDATE_INTERVAL" "J"))))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "passive location requests must have an explicit minimum update interval"))))
    (let ((min (if (dex-if-eqz (dex-cmp-long (java-field "minUpdateInterval" "J")
                                 (dex-sget-wide :self "IMPLICIT_MIN_UPDATE_INTERVAL" "J")))
                 (java-field "interval" "J")
                 (dex-invoke-static "Ljava/lang/Math;" "min" "(JJ)J" (java-field "minUpdateInterval" "J")
                   (java-field "interval" "J")))))
      (java-return (java-new "Landroid/location/LocationRequest;" "(JIJIJFJ)V" (java-field "interval" "J")
                     (java-field "quality" "I") (java-field "duration" "J") (java-field "maxUpdates" "I") min
                     (java-field "minUpdateDistance" "F") (java-field "maxUpdateDelay" "J"))))))
