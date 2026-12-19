;;;; Cross-bar frontend, loaded after the kit libraries.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(defpackage :gui.xmb
  (:use :cl :core :lib)
  (:export #:make-xmb #:xmb-init #:xmb-event #:xmb-frame #:with-xmb-window
           #:config-get #:config-put #:config-save #:folder-at
           #:ui-category #:ui-panel #:ui-row #:ui-folders #:ui-status
           #:ui-count #:ui-text #:ui-x #:ui-y #:ui-style #:ui-width #:ui-height))
