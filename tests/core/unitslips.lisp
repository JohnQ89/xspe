;;;; unitslips.lisp - what DEFUNIT refuses, a form a line (devregslips.cmake runs each).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(defunit u :isa toy :cpu *toy* :step toy-step :code (#x4000 #x100 :read) :memory ((#x5000 #x100 :read)) :ran *toy-ran*)
(defunit u :isa toys :cpu *toy* :step toy-step :code (#x4000 #x100 :read) :memory ((#x5000 #x100 :read)) :ran *toy-ran* :pages (#x10000 #x20000))
(defunit u :isa toy :cpu *toy* :step toy-step :code (#x4000 #x100 :read) :memory ((#x5000 #x100 :read)) :ran *toy-ran* :pages (#x18000 #x20000))
(defunit u :isa toy :cpu *toy* :step toy-step :code (#x4008 #x100 :read) :memory ((#x5000 #x100 :read)) :ran *toy-ran* :pages (#x10000 #x20000))
(defunit u :isa toy :cpu *toy* :step toy-step :code (#x4000 #x180 :read) :memory ((#x5000 #x100 :read)) :ran *toy-ran* :pages (#x10000 #x20000))
(defunit u :isa toy :cpu *toy* :step toy-step :code (#x4000 #x100 :new *toy-code-new*) :memory ((#x5000 #x100 :read)) :ran *toy-ran* :pages (#x10000 #x20000))
(defunit u :isa toy :cpu *toy* :step toy-step :code (#x4000 #x100 :read) :memory ((#x5000 #x100 :read :each)) :ran *toy-ran* :pages (#x10000 #x20000))
(defunit u :isa toy :cpu *toy* :step toy-step :code (#x4000 #x100 :read) :memory ((#x5000 #x100 :read)) :registers (toy-read (0 box)) :ran *toy-ran* :pages (#x10000 #x20000))
(defunit u :isa toy :cpu *toy* :step toy-step :code (#x4000 #x100 :read) :memory ((#x5000 #x100 :read)) :registers ((toy-read toy-write) (8 box) (0 bank)) :ran *toy-ran* :pages (#x10000 #x20000))
(unit-get 'nobody :isa)
