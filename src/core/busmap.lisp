;;;; busmap.lisp - a machine's memory map, declared once (DEFBUSMAP): the bus functions of an ISA (bus.lisp) made from it.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;;   (defbusmap PREFIX STATE &key order sizes addr-mask default devices)
;;;;     DEVICES: ((NAME BASE SIZE :read RFN :write WFN [:share S]) ...)
;;;;     (RFN offset bytes) -> the value (up to 64 bits), (WFN offset bytes value) -> nil
;;;;     and the RAM the map names among them, (NAME BASE SIZE :ram t): the
;;;;     flat memory, no device call (the DSPs' VTCM).
;;;;     ADDR-MASK (default DEFBUS's :addr-mask, if any) masks the address before
;;;;     decode; DEFAULT (:read RFN :write WFN) handles addresses outside all
;;;;     devices and :ram instead of falling back to the flat memory.
;;;;
;;;; How an access reaches a device, and the window compared in place, are bus.lisp's. This file is no plan
;;;; search's: a machine that has a map loads XSPE_CORE_BUSMAP before it (src/files.cmake).

(in-package :core)

(defmacro defbusmap (prefix state &key (order :be) (sizes '(8 16 32 64)) addr-mask default devices)
  "a machine's map, declared once: DEVICES ((name base size :read rfn :write wfn [:share s]) ...) over
   the flat memory, and the RAM among them, (name base size :ram t): the flat memory, named. Optional
   ADDR-MASK masks the bus address before decode (defaulting to DEFBUS's :addr-mask, if any). Optional
   DEFAULT (:read rfn :write wfn) handles addresses outside all devices and :ram instead of falling
   back to the flat memory. The bus functions of PREFIX (DEFBUS) are defined again by the build's
   mechanism for STATE's ISA on its host (BUS-MMIO-MECHANISM): :call, a compare a device in every
   access"
  (dolist (d devices)
    (unless (if (bus-ram-p d)
                (not (or (getf (cdddr d) :read) (getf (cdddr d) :write)))
                (and (getf (cdddr d) :read) (getf (cdddr d) :write)))
      (error "DEFBUSMAP ~S: ~S is a device with :read and :write, or RAM (:ram t) with neither" prefix d)))
  (when (zerop (count-if-not #'bus-ram-p devices))
    (error "DEFBUSMAP ~S: :devices needs at least one non-RAM device" prefix))
  (when addr-mask
    (unless (and (integerp addr-mask) (plusp addr-mask) (<= addr-mask #xFFFFFFFF))
      (error "DEFBUSMAP ~S: :addr-mask ~S must be an integer in 1..#xFFFFFFFF" prefix addr-mask)))
  (when default
    (unless (and (listp default) (getf default :read) (getf default :write))
      (error "DEFBUSMAP ~S: :default ~S needs :read and :write" prefix default)))
  (let* ((share (reduce #'+ devices :key (lambda (d) (getf (cdddr d) :share 0))))
         (mech (bus-mmio-mechanism state :share share :ndevices (count-if-not #'bus-ram-p devices)))
         (flat (getf (find-mem state) :busflat))
         (mask (or addr-mask (getf flat :addr-mask)))
         (flat-spec (if (and mask (eql mask (getf flat :addr-mask)))
                        (let ((copy (copy-list flat))) (remf copy :addr-mask) copy)
                        flat))
         (av (if mask 'ma 'a)))
    (unless (eq mech :call)
      (error "DEFBUSMAP ~S: the ~S mechanism has no host side yet (src/core/bus.lisp)" prefix mech))
    (when (intersection sizes (getf flat :lanes))
      (error "DEFBUSMAP ~S: no map under the writes' data lanes ~S (DEFBUS :lanes)" prefix (getf flat :lanes)))
    (flet ((wrap-mask (body)
             (if mask
                 `(let ((ma (logand a ,mask)))
                    (declare (type u32 ma))
                    ,body)
                 body)))
      `(progn
         (eval-when (:compile-toplevel :load-toplevel :execute)
           (setf (getf (gethash ',state *mems*) :busmap)
                 '(:prefix ,prefix :mechanism ,mech :devices ,devices
                   ,@(when mask `(:addr-mask ,mask))
                   ,@(when default `(:default ,default)))))
         ,@(loop for n in sizes
                 collect `(defun ,(bus-fn prefix "READ" n) (a)
                            (declare (type u32 a))
                            ,(wrap-mask
                              (bus-dispatch-form devices av n
                                                 `(with-isa (,state) ,(bus-flat-form flat-spec n av order))
                                                 nil nil default mask))))
         ,@(loop for n in sizes
                 collect `(defun ,(bus-fn prefix "WRITE" n) (a v)
                            (declare (type u32 a) (type ,(bus-size-type n) v))
                            ,(wrap-mask
                              (bus-dispatch-form devices av n
                                                 `(with-isa (,state) ,(bus-flat-form flat-spec n av order 'v))
                                                 t 'v default mask))
                            nil))))))
