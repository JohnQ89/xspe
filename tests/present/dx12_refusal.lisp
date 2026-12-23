;;;; dx12_refusal.lisp - verify Direct3D 12 texture and render-target format refusal accounting.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :present)

(defun check (label got want)
  (if (equal got want)
      (format t "ok ~A~%" label)
      (error "FAIL ~A: got ~S, want ~S" label got want)))

(defun make-refusal-gfx (cfmt dfmt)
  (let ((g (make-gfx)))
    (setf (gfx-ref g pass width) 64
          (gfx-ref g pass height) 64
          (gfx-color-target-count g) (if (/= cfmt 0) 1 0)
          (gfx-ref g color-target 0 format) cfmt
          (gfx-ref g attachment 0 address) (if (/= cfmt 0) #x10000 0)
          (gfx-ref g blend 0 write-enable) 1
          (gfx-ref g blend 0 write-mask) #xF
          (gfx-ref g depth test) (if (/= dfmt 0) 1 0)
          (gfx-ref g depth-target format) dfmt
          (gfx-ref g depth-attachment address) (if (/= dfmt 0) #x20000 0))
    g))

(defun run-dx12-refusal-test ()
  ;; 1. Texture refusals and decoded formats on dgx-refusal
  (let ((dx *dx12gfx*))
    (present-dx12gfx-reset dx)
    (present-dx12gfx-texture-no-format dx #x1F2A0 0)
    (present-dx12gfx-texture-no-format dx #x1F2A0 0)
    (check "tex no-format said once, counted twice"
           (list (present-replay-no-format) (texrefusal-said (dgx-refusal dx)))
           '(2 1))
    (present-dx12gfx-texture-decoded dx #x1F2A1)
    (present-dx12gfx-texture-decoded dx #x1F2A1)
    (check "tex decoded said once, counted twice"
           (list (present-replay-tex-decoded) (present-replay-no-format)
                 (texrefusal-said (dgx-refusal dx)))
           '(2 2 2))
    ;; Fill remaining 6 slots (codes #x20001..#x20006) plus a 9th distinct code (#x20007)
    (dotimes (i 7)
      (present-dx12gfx-texture-no-format dx (+ #x20001 i) 0))
    (check "8-entry cap caps said at 8 while counting every refusal"
           (list (present-replay-no-format) (texrefusal-said (dgx-refusal dx)))
           '(9 8))
    (present-dx12gfx-reset dx)
    (check "dx12gfx reset clears refusal count, said, and decoded"
           (list (present-replay-no-format) (present-replay-tex-decoded)
                 (texrefusal-said (dgx-refusal dx)))
           '(0 0 0))
    (present-dx12gfx-texture-no-format dx #x1F2A0 0)
    (check "after reset, same format is reported again"
           (list (present-replay-no-format) (texrefusal-said (dgx-refusal dx)))
           '(1 1)))

  ;; 2. Render-target format refusals via present-pass-targets, present-target-of, and present-close
  (present-dx12-trace-reset t)
  (present-open 64 64 2)
  (let ((p *present*))
    (present-frame p)
    (let ((g-col1 (make-refusal-gfx #x1F2B0 0))
          (g-col2 (make-refusal-gfx #x1F2B0 0))
          (g-dep (make-refusal-gfx 0 #x1F2A0)))
      (multiple-value-bind (why1 img1) (present-pass-targets p g-col1)
        (check "first refused colour target returns why=2" (list why1 img1) '(2 0)))
      (multiple-value-bind (why2 img2) (present-pass-targets p g-col2)
        (check "repeat refused colour target returns why=2" (list why2 img2) '(2 0)))
      (multiple-value-bind (why3 img3) (present-pass-targets p g-dep)
        (check "refused depth target returns why=2" (list why3 img3) '(2 0)))
      (check "present-target-of refuses unsupported clear format"
             (present-target-of p #x30000 64 64 #x1F2C0 0 0 256 0 1)
             0)
      (check "pr-refusal counts 4 refusals and says 3 distinct formats"
             (list (texrefusal-count (pr-refusal p)) (texrefusal-said (pr-refusal p)))
             '(4 3)))
    (present-close)
    (present-reset p)
    (check "present-reset clears pr-refusal"
           (list (texrefusal-count (pr-refusal p)) (texrefusal-said (pr-refusal p)))
           '(0 0))))

(run-dx12-refusal-test)
