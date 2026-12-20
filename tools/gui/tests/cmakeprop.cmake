# SPDX-License-Identifier: GPL-3.0-or-later
# make check: get_cmake_property(VARIABLES|CACHE_VARIABLES|<global>) of the
# GUI's reader (cmk.c) against what cmake prints (cmakeprop.txt).
set(XSPE_PROP_A 1)
set(XSPE_PROP_B 2)
set(XSPE_PROP_GONE 3)
unset(XSPE_PROP_GONE)
set(XSPE_PROP_CACHE 4 CACHE STRING "test cache var" FORCE)

get_cmake_property(vars VARIABLES)
list(FILTER vars INCLUDE REGEX "^XSPE_PROP_")
message("vars [${vars}]")

get_cmake_property(cvars CACHE_VARIABLES)
list(FILTER cvars INCLUDE REGEX "^XSPE_PROP_")
message("cache [${cvars}]")

set_property(GLOBAL PROPERTY XSPE_PROP_G "hello;world")
get_cmake_property(gv XSPE_PROP_G)
get_cmake_property(mv XSPE_PROP_MISSING)
message("global [${gv}] missing [${mv}]")

function(inner_check)
    set(XSPE_PROP_INNER 9)
    unset(XSPE_PROP_A)
    get_cmake_property(ivars VARIABLES)
    list(FILTER ivars INCLUDE REGEX "^XSPE_PROP_")
    message("inner [${ivars}]")
endfunction()
inner_check()

get_cmake_property(after VARIABLES)
list(FILTER after INCLUDE REGEX "^XSPE_PROP_")
message("after [${after}]")

set(semi_list "\\;\\; comment;(defabi foo);a\\;b")
list(GET semi_list 0 semi0)
list(GET semi_list 2 semi2)
message("semi-get [${semi0}] [${semi2}]")
foreach(item IN LISTS semi_list)
    string(REGEX REPLACE ";.*$" "" stripped "${item}")
    message("semi-for [${item}] -> [${stripped}]")
endforeach()
