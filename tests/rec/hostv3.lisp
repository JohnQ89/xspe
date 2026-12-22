;;;; hostv3.lisp - a build CPU of x86-64-v3 (AVX2, no AVX-512), for tests of what a host without AVX-512 is given.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded in the place of the build's own (gen/hostcpu.lisp). The features are the level's, from [X86PSABI].

(in-package :isa.x86)

(defmodel host :family x86 :isa x86 :role :host :vendor "test" :cpu-family 6 :cpu-model 0
  :march "x86-64-v3" :source "tests/rec/hostv3.lisp"
  :features (:sse :sse2 :sse3 :ssse3 :sse4-1 :sse4-2 :popcnt :sahf :xsave :avx :avx2 :bmi1 :bmi2 :f16c :fma :lzcnt
             :movbe))
