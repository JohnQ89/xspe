;;;; bus_inline.lisp - host cost-model selection between window-only and full inline device decode (src/core/bus.lisp, src/core/mem.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defun bi-assert (cond fmt &rest args)
  (unless cond (apply #'error fmt args)))

(defun bi-mentions-p (form sym)
  "true when FORM contains SYM as a symbol anywhere inside it"
  (cond ((eq form sym) t)
        ((consp form) (or (bi-mentions-p (car form) sym) (bi-mentions-p (cdr form) sym)))
        (t nil)))

;;; ---- 1. Cost-model strategy selection across maps and real host CPU models ----

(defparameter *bi-one-dev*
  '((dev0 #x10000000 #x1000 :read dev0-r :write dev0-w)))

(defparameter *bi-one-dev-busy*
  '((dev0 #x10000000 #x1000 :read dev0-r :write dev0-w :share 5000)))

;; cDSP-shaped map: 5 devices + 1 in-window RAM hole (VTCM), tiny MMIO share (20 / 1M)
(defparameter *bi-cdsp-map*
  '((fastl2vic #x099e0000 #x10000 :read fl2-r :write fl2-w)
    (vtcm      #x09c00000 #x200000 :ram t)
    (ss-csr    #x0a380000 #x10000 :read csr-r :write csr-w)
    (l2vic     #x0a390000 #x1000  :read l2-r  :write l2-w  :share 10)
    (qtimer-ac #x0a3a0000 #x1000  :read qta-r :write qta-w)
    (qtimer    #x0a3a1000 #x3000  :read qt-r  :write qt-w  :share 10)))

;; 2-device map with moderate MMIO share (2,000 / 1M = 0.2%): host frontend capacity decides
(defparameter *bi-two-dev-mid*
  '((dev0 #x10000000 #x1000 :read dev0-r :write dev0-w :share 1000)
    (dev1 #x10001000 #x1000 :read dev1-r :write dev1-w :share 1000)))

;; 2-device map with high MMIO share (50,000 / 1M = 5%): inline pays on every host
(defparameter *bi-two-dev-hot*
  '((dev0 #x10000000 #x1000 :read dev0-r :write dev0-w :share 25000)
    (dev1 #x10001000 #x1000 :read dev1-r :write dev1-w :share 25000)))

;; 12-device map with moderate-high share (5,000 / 1M): large map stays window-only
(defparameter *bi-twelve-dev*
  (loop for i below 12
        collect (list (intern (format nil "DEV~D" i))
                      (+ #x20000000 (* i #x1000)) #x1000
                      :read (intern (format nil "DEV~D-R" i))
                      :write (intern (format nil "DEV~D-W" i))
                      :share (if (= i 0) 5000 0))))

;; 1. Single-device map always picks :inline regardless of share or host CPU model
(dolist (m '(generic-cpu core2 skl znver4 znver5))
  (multiple-value-bind (s0 w0 i0) (bus-decode-strategy *bi-one-dev* :model m)
    (bi-assert (and (eq s0 :inline) (= i0 w0))
               "1-dev zero-share on ~A: got ~S (win ~D inl ~D)" m s0 w0 i0))
  (multiple-value-bind (s1 w1 i1) (bus-decode-strategy *bi-one-dev-busy* :model m)
    (bi-assert (and (eq s1 :inline) (< i1 w1))
               "1-dev busy on ~A: got ~S (win ~D inl ~D)" m s1 w1 i1)))

;; 2. cDSP-shaped map (5 devices + VTCM RAM hole, share 20/1M) picks :window on every host
(dolist (m '(generic-cpu core2 skl znver4 znver5))
  (multiple-value-bind (s w i) (bus-decode-strategy *bi-cdsp-map* :model m)
    (bi-assert (and (eq s :window) (< w i))
               "cdsp map on ~A: expected :window, got ~S (win ~D inl ~D)" m s w i)))

;; 3. 2-device hot map (share 50,000/1M) picks :inline on every host (multi-device inline!)
(dolist (m '(generic-cpu core2 skl znver4 znver5))
  (multiple-value-bind (s w i) (bus-decode-strategy *bi-two-dev-hot* :model m)
    (bi-assert (and (eq s :inline) (< i w))
               "2-dev hot on ~A: expected :inline, got ~S (win ~D inl ~D)" m s w i)))

;; 4. Same 2-device moderate map (share 2,000/1M): host cost model breaks the choice
;;    znver4/znver5 (large decoded uop cache: 6912/6144 uops) -> :inline
;;    skl (1536-uop cache), core2 (96-ROB), generic-cpu       -> :window
(dolist (m '(znver4 znver5))
  (multiple-value-bind (s w i) (bus-decode-strategy *bi-two-dev-mid* :model m)
    (bi-assert (and (eq s :inline) (< i w))
               "2-dev mid on ~A: expected :inline, got ~S (win ~D inl ~D)" m s w i)))
(dolist (m '(generic-cpu core2 skl))
  (multiple-value-bind (s w i) (bus-decode-strategy *bi-two-dev-mid* :model m)
    (bi-assert (and (eq s :window) (< w i))
               "2-dev mid on ~A: expected :window, got ~S (win ~D inl ~D)" m s w i)))

;; 5. Scaling with device count on one host (znver5, share 5,000/1M):
;;    2 devices -> :inline, 12 devices -> :window
(let ((small-5k '((dev0 #x20000000 #x1000 :read dev0-r :write dev0-w :share 5000)
                  (dev1 #x20001000 #x1000 :read dev1-r :write dev1-w :share 0))))
  (bi-assert (eq (bus-decode-strategy small-5k :model 'znver5) :inline)
             "znver5 2-dev 5k must pick :inline")
  (bi-assert (eq (bus-decode-strategy *bi-twelve-dev* :model 'znver5) :window)
             "znver5 12-dev 5k must pick :window"))

;; 6. Synthetic custom cost models: call-heavy wide-frontend host vs tight-frontend host
(defcostmodel bi-host-dear-call :isa :generic :role :cpu :unit :cycle
  :doc "synthetic host with costly branches/calls and large uop cache"
  :props (:uop-cache-size 8192 :load-use-latency 2 :taken-branch-penalty 4 :macro-fusion t)
  :rows ((:alu    (:x 1 0.25 1 "" :m))
         (:branch (:x 4 4.0  1 "" :m))
         (:load   (:x 2 1.0  1 "" :m))
         (:store  (:x 2 1.0  1 "" :m))))

(defcostmodel bi-host-tight-fe :isa :generic :role :cpu :unit :cycle
  :doc "synthetic host with cheap calls and tiny decoded cache"
  :props (:uop-cache-size 256 :load-use-latency 6 :taken-branch-penalty 0 :macro-fusion nil)
  :rows ((:alu    (:x 1 0.5  1 "" :m))
         (:branch (:x 1 0.5  1 "" :m))
         (:load   (:x 6 0.5  1 "" :m))
         (:store  (:x 1 0.5  1 "" :m))))

(let ((map3 '((d0 #x30000000 #x1000 :read d0-r :write d0-w :share 500)
              (d1 #x30001000 #x1000 :read d1-r :write d1-w :share 500)
              (d2 #x30002000 #x1000 :read d2-r :write d2-w :share 0))))
  (bi-assert (eq (bus-decode-strategy map3 :model 'bi-host-dear-call) :inline)
             "dear-call host must inline 3-dev map")
  (bi-assert (eq (bus-decode-strategy map3 :model 'bi-host-tight-fe) :window)
             "tight-fe host must keep 3-dev map window-only"))

;;; ---- 2. Macroexpansion and runtime equivalence through DEFBUS + DEFBUSMAP ----

(defstruct (bi-cpu (:conc-name bic-)) (r0 0 :type u32))
(defisa bi-isa :width 32 :endian :little :state bi-cpu)
(defmem bi-cpu :order :le :addr-width 32)
(defbus bi-bus bi-cpu :order :le :addr-width 32 :sizes (8 16 32))

(declaim (type u32 *bi-d0* *bi-d1* *bi-d0-ops* *bi-d1-ops*))
(defparameter *bi-d0* 0)
(defparameter *bi-d1* 0)
(defparameter *bi-d0-ops* 0)
(defparameter *bi-d1-ops* 0)

(defun bi-d0-read (off bytes)
  (declare (type u32 off bytes) (ignore bytes))
  (incf *bi-d0-ops*)
  (wrap 32 (+ *bi-d0* off)))
(defun bi-d0-write (off bytes v)
  (declare (type u32 off bytes) (type u64 v) (ignore off bytes))
  (incf *bi-d0-ops*)
  (setq *bi-d0* (wrap 32 v))
  nil)

(defun bi-d1-read (off bytes)
  (declare (type u32 off bytes) (ignore bytes))
  (incf *bi-d1-ops*)
  (wrap 32 (+ *bi-d1* off)))
(defun bi-d1-write (off bytes v)
  (declare (type u32 off bytes) (type u64 v) (ignore off bytes))
  (incf *bi-d1-ops*)
  (setq *bi-d1* (wrap 32 v))
  nil)

;; 2 devices + 1 in-window RAM hole between them, moderate share (2,000 / 1M):
;; znver5 selects :inline, skl selects :window!
(defbusmap bi-bus bi-cpu :order :le :sizes (8 16 32)
  :devices ((d0   #x10000000 #x1000 :read bi-d0-read :write bi-d0-write :share 1000)
            (ram0 #x10002000 #x1000 :ram t)
            (d1   #x10004000 #x1000 :read bi-d1-read :write bi-d1-write :share 1000)))

;; Verify macroexpansion follows *COST-CPU* with zero fixed device-count limit
(let* ((m (find-mem 'bi-cpu))
       (exp-win (let ((*cost-cpu* 'skl))    (bus-access-form m nil 'bi-bus 32 'addr)))
       (exp-inl (let ((*cost-cpu* 'znver5)) (bus-access-form m nil 'bi-bus 32 'addr)))
       (wexp-win (let ((*cost-cpu* 'skl))    (bus-access-form m nil 'bi-bus 32 'addr 'val)))
       (wexp-inl (let ((*cost-cpu* 'znver5)) (bus-access-form m nil 'bi-bus 32 'addr 'val))))
  (bi-assert (and (bi-mentions-p exp-win 'bi-bus-read32)
                  (not (bi-mentions-p exp-win 'bi-d0-read))
                  (not (bi-mentions-p exp-win 'bi-d1-read)))
             "skl read expansion must call bi-bus-read32, not inline devices: ~S" exp-win)
  (bi-assert (and (not (bi-mentions-p exp-inl 'bi-bus-read32))
                  (bi-mentions-p exp-inl 'bi-d0-read)
                  (bi-mentions-p exp-inl 'bi-d1-read))
             "znver5 read expansion must inline bi-d0-read and bi-d1-read: ~S" exp-inl)
  (bi-assert (and (bi-mentions-p wexp-win 'bi-bus-write32)
                  (not (bi-mentions-p wexp-win 'bi-d0-write))
                  (not (bi-mentions-p wexp-win 'bi-d1-write)))
             "skl write expansion must call bi-bus-write32: ~S" wexp-win)
  (bi-assert (and (not (bi-mentions-p wexp-inl 'bi-bus-write32))
                  (bi-mentions-p wexp-inl 'bi-d0-write)
                  (bi-mentions-p wexp-inl 'bi-d1-write))
             "znver5 write expansion must inline bi-d0-write and bi-d1-write: ~S" wexp-inl)
  ;; #1261: with an in-window :ram hole, the outer window compare must be a nested short-circuit IF
  ;; rather than (and in-window (not in-ram)) so C compilers do not speculate the RAM-hole compare
  ;; on accesses outside the window
  (let* ((outer (third exp-win))
         (outer-cond (second outer))
         (inner (third outer)))
    (bi-assert (and (eq (car outer) 'if)
                    (consp outer-cond)
                    (eq (car outer-cond) '<)
                    (consp inner)
                    (eq (car inner) 'if))
               "in-window :ram hole must lower to nested short-circuit IFs, got ~S" outer)))

;; Verify runtime execution parity between :window and :inline expansions across all regions:
;; below window, dev0, gap in window, in-window RAM hole, dev1, above window
(defun bi-run-probe (rd wr)
  (setq *bi-d0* 0 *bi-d1* 0 *bi-d0-ops* 0 *bi-d1-ops* 0)
  (funcall wr #x00001000 #x11223344) ; RAM below window
  (funcall wr #x10000004 #xA0000000) ; dev0
  (funcall wr #x10001000 #x55667788) ; unmapped gap inside window -> flat RAM
  (funcall wr #x10002008 #x99AABBCC) ; in-window :ram hole -> flat RAM
  (funcall wr #x1000400C #xB0000000) ; dev1
  (funcall wr #x20000000 #xDEADBEEF) ; RAM above window
  (list (funcall rd #x00001000)
        (funcall rd #x10000004)
        (funcall rd #x10001000)
        (funcall rd #x10002008)
        (funcall rd #x1000400C)
        (funcall rd #x20000000)
        *bi-d0-ops* *bi-d1-ops*))

(let* ((m (find-mem 'bi-cpu))
       (rd-win (eval `(lambda (a) (with-isa (bi-cpu) ,(let ((*cost-cpu* 'skl)) (bus-access-form m nil 'bi-bus 32 'a))))))
       (wr-win (eval `(lambda (a v) (with-isa (bi-cpu) ,(let ((*cost-cpu* 'skl)) (bus-access-form m nil 'bi-bus 32 'a 'v))))))
       (rd-inl (eval `(lambda (a) (with-isa (bi-cpu) ,(let ((*cost-cpu* 'znver5)) (bus-access-form m nil 'bi-bus 32 'a))))))
       (wr-inl (eval `(lambda (a v) (with-isa (bi-cpu) ,(let ((*cost-cpu* 'znver5)) (bus-access-form m nil 'bi-bus 32 'a 'v))))))
       (res-win (bi-run-probe rd-win wr-win))
       (res-inl (bi-run-probe rd-inl wr-inl))
       (expect (list #x11223344 #xA0000004 #x55667788 #x99AABBCC #xB000000C #xDEADBEEF 2 2)))
  (bi-assert (equal res-win expect) "window probe mismatch: ~S vs ~S" res-win expect)
  (bi-assert (equal res-inl expect) "inline probe mismatch: ~S vs ~S" res-inl expect))

(format t "core_bus_inline: all checks passed~%")
(dolist (row (list (list "1-dev" *bi-one-dev*)
                   (list "cdsp-5dev-ram" *bi-cdsp-map*)
                   (list "2-dev-mid" *bi-two-dev-mid*)
                   (list "2-dev-hot" *bi-two-dev-hot*)
                   (list "12-dev-5k" *bi-twelve-dev*)))
  (format t "  ~A:" (first row))
  (dolist (m '(generic-cpu core2 skl znver4 znver5))
    (format t " ~(~A~)=~(~A~)" m (bus-decode-strategy (second row) :model m)))
  (terpri))
