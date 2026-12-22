;;;; none.lisp - no GPU: a kit whose presenter's API has no driver behind it (XSPE_WITH_VULKAN=OFF, XSPE_WITH_METAL=OFF).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Its binary runs with --no-gpu, or goes on with nothing shown: opening the presenter fails. Every other call of the
;;;; interface does nothing and answers that there is none of what it was asked for: a status is -1, it failed; a
;;;; handle, a size, a count, a feature or a flag is 0. A DEFHOST added to the presenter has its answer by the same rule.

(in-package :core)

(defhost-bodies ("HOST-VK" "HOST-MTL") :signed -1 :unsigned 0)
