;;;; rspunit.lisp - the N64's RSP declared as a unit (core/unit.lisp) for the tests of the SPU's writer, which have no machine:
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;; its two devices with what a read and a write of each word is, and none of what they do. The machine's own is src/sys/n64/rspunit.lisp.

(in-package :isa.mips)

(defdevice rsp-sp :size #x20)
(defdevreg rsp-sp mem-addr #x00 :keep #x1FF8)
(defdevreg rsp-sp dram-addr #x04 :keep #xFFFFF8)
(defdevreg rsp-sp rd-len #x08 :access :ro)            ; a write starts a DMA
(defdevreg rsp-sp wr-len #x0C :access :ro)
(defdevreg rsp-sp status #x10 :access :ro)
(defdevreg rsp-sp dma-full #x14 :access :ro)
(defdevreg rsp-sp dma-busy #x18 :access :ro)
(defdevreg rsp-sp semaphore #x1C :access :ro :slot t :read (let ((was (devreg rsp-sp semaphore))) (setf (devreg rsp-sp semaphore) 1) was) :read-acts t)
(defdevice rsp-dp :size #x20)
(defdevreg rsp-dp start #x00 :access :ro)
(defdevreg rsp-dp end #x04 :access :ro)
(defdevreg rsp-dp current #x08 :access :ro)
(defdevreg rsp-dp status #x0C :access :ro)
(defdevreg rsp-dp clock #x10 :access :ro :read 0 :moves t)
(defdevreg rsp-dp bufbusy #x14 :access :ro)
(defdevreg rsp-dp pipebusy #x18 :access :ro)
(defdevreg rsp-dp tmem #x1C :access :ro)

(defparameter *rsp-insns* 0)
(defunit rsp
  :isa rsp :cpu (make-mips) :step rsp-step
  :code (+rsp-imem+ #x1000 :read)
  :memory ((+rsp-dmem+ #x1000 :read :write))
  :registers ((rsp-cop0-read rsp-cop0-write) (0 rsp-sp) (8 rsp-dp))
  :ran *rsp-insns*
  :pages (#x04010000 #x04800000)
  :lost (error "a job did not come back"))
