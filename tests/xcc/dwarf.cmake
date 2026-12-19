# SPDX-License-Identifier: GPL-3.0-or-later
# End-to-end test of xcc -g + cbcaot DWARF v4 debug info (tools/cbcaot/dwarf.lisp, C4):
#   1. Direct link `xcc -g -o prog_g dwarf.c`: runs binary, verifies DWARF v4 via llvm-dwarfdump --verify
#      and --debug-line (dwarf.c, dwarf_helper.h, virtual_gen.c, dwarf_tail.c), and resolves exact
#      function names + file:line via llvm-symbolizer / addr2line.
#   2. Separate compile `xcc -g -c dwarf.c -o dwarf.o` + `xcc dwarf.o -o prog_sep`: verifies DWARF
#      metadata propagates cleanly through xcc's .o header and line markers.
#   3. No-debug control `xcc -o prog_nog dwarf.c`: verifies zero .debug_line section is emitted.
#   4. AArch64 shared library (`cbcaot_a64 --shared`) with -g: verifies DWARF v4 sections on AArch64.
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY "${OUT}")

get_filename_component(SRC_DIR "${SRC}" DIRECTORY)
set(want_out "dwarf: 48 34\n")

# 1. Direct link with -g
set(prog_g "${OUT}/prog_g")
execute_process(COMMAND "${XCC}" -g -I "${SRC_DIR}" -o "${prog_g}" "${SRC}"
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0 OR NOT e STREQUAL "")
    message(FATAL_ERROR "xcc -g -o failed (rc=${rc}):\n${o}${e}")
endif()
execute_process(COMMAND "${prog_g}" OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 30)
if(NOT rc EQUAL 0 OR NOT o STREQUAL want_out)
    message(FATAL_ERROR "prog_g returned rc=${rc}, stdout='${o}' (want '${want_out}'), stderr='${e}'")
endif()

# 2. Separate compile -g -c -> link
set(obj_g "${OUT}/dwarf.o")
set(prog_sep "${OUT}/prog_sep")
execute_process(COMMAND "${XCC}" -g -I "${SRC_DIR}" -c "${SRC}" -o "${obj_g}"
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0 OR NOT e STREQUAL "")
    message(FATAL_ERROR "xcc -g -c failed (rc=${rc}):\n${o}${e}")
endif()
execute_process(COMMAND "${XCC}" "${obj_g}" -o "${prog_sep}"
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0 OR NOT e STREQUAL "")
    message(FATAL_ERROR "xcc link of -g .o failed (rc=${rc}):\n${o}${e}")
endif()
execute_process(COMMAND "${prog_sep}" OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 30)
if(NOT rc EQUAL 0 OR NOT o STREQUAL want_out)
    message(FATAL_ERROR "prog_sep returned rc=${rc}, stdout='${o}' (want '${want_out}'), stderr='${e}'")
endif()

# 3. Control without -g: must have NO .debug_line section
set(prog_nog "${OUT}/prog_nog")
execute_process(COMMAND "${XCC}" -I "${SRC_DIR}" -o "${prog_nog}" "${SRC}"
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0 OR NOT e STREQUAL "")
    message(FATAL_ERROR "xcc (no -g) -o failed (rc=${rc}):\n${o}${e}")
endif()

find_program(LLVM_DWARFDUMP NAMES llvm-dwarfdump HINTS /usr/lib/llvm/23/bin /usr/lib/llvm/22/bin /usr/bin)
find_program(LLVM_SYMBOLIZER NAMES llvm-symbolizer HINTS /usr/lib/llvm/23/bin /usr/lib/llvm/22/bin /usr/bin)
find_program(READELF NAMES readelf llvm-readelf)
find_program(ADDR2LINE NAMES addr2line)

if(READELF)
    execute_process(COMMAND "${READELF}" -S "${prog_nog}" OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(o MATCHES "\\.debug_line")
        message(FATAL_ERROR "prog_nog (compiled without -g) unexpectedly contains .debug_line:\n${o}")
    endif()
    execute_process(COMMAND "${READELF}" -S "${prog_g}" OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT o MATCHES "\\.debug_line" OR NOT o MATCHES "\\.debug_info" OR NOT o MATCHES "\\.debug_abbrev")
        message(FATAL_ERROR "prog_g missing DWARF sections:\n${o}")
    endif()
endif()

if(LLVM_DWARFDUMP)
    foreach(bin "${prog_g}" "${prog_sep}")
        execute_process(COMMAND "${LLVM_DWARFDUMP}" --verify "${bin}"
            OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
        if(NOT rc EQUAL 0)
            message(FATAL_ERROR "llvm-dwarfdump --verify failed on ${bin} (rc=${rc}):\n${o}${e}")
        endif()
        execute_process(COMMAND "${LLVM_DWARFDUMP}" --debug-line "${bin}"
            OUTPUT_VARIABLE dl ERROR_VARIABLE e RESULT_VARIABLE rc)
        if(NOT rc EQUAL 0)
            message(FATAL_ERROR "llvm-dwarfdump --debug-line failed on ${bin} (rc=${rc}):\n${dl}${e}")
        endif()
        if(NOT dl MATCHES "dwarf\\.c" OR NOT dl MATCHES "dwarf_helper\\.h"
           OR NOT dl MATCHES "virtual_gen\\.c" OR NOT dl MATCHES "dwarf_tail\\.c")
            message(FATAL_ERROR "missing expected source filenames in .debug_line of ${bin}:\n${dl}")
        endif()
    endforeach()
endif()

# Verify symbol + file:line resolution for multiple functions via llvm-symbolizer / addr2line
if(READELF AND (LLVM_SYMBOLIZER OR ADDR2LINE))
    execute_process(COMMAND "${READELF}" -sW "${prog_g}" OUTPUT_VARIABLE syms RESULT_VARIABLE rc)
    foreach(spec
            "sum_range=dwarf\\.c:(5|6|7|8|9|10|11|12|13|14|15)"
            "compute=dwarf\\.c:(18|19|20|21|22|23)"
            "helper_mul=dwarf_helper\\.h:(2|3|4|5|6)"
            "custom_mapped=virtual_gen\\.c:(500|501|502|503)"
            "main=dwarf_tail\\.c:(35|36|37|38|39|40)")
        string(REPLACE "=" ";" parts "${spec}")
        list(GET parts 0 fn)
        list(GET parts 1 want_re)
        string(REGEX MATCH "([0-9a-fA-F]+) +[0-9]+ +FUNC +GLOBAL +DEFAULT +[0-9]+ +${fn}(\n|$)" m "${syms}")
        if(NOT m)
            message(FATAL_ERROR "symbol ${fn} not found in ${prog_g} .symtab:\n${syms}")
        endif()
        set(addr "0x${CMAKE_MATCH_1}")
        if(LLVM_SYMBOLIZER)
            execute_process(COMMAND "${LLVM_SYMBOLIZER}" -e "${prog_g}" "${addr}"
                OUTPUT_VARIABLE symout ERROR_VARIABLE symerr RESULT_VARIABLE src_rc)
            if(NOT src_rc EQUAL 0 OR NOT symout MATCHES "${fn}" OR NOT symout MATCHES "${want_re}")
                message(FATAL_ERROR "llvm-symbolizer ${addr} (${fn}) mismatch (want ${want_re}):\n${symout}${symerr}")
            endif()
        endif()
        if(ADDR2LINE)
            execute_process(COMMAND "${ADDR2LINE}" -f -e "${prog_g}" "${addr}"
                OUTPUT_VARIABLE a2out ERROR_VARIABLE a2err RESULT_VARIABLE a2_rc)
            if(NOT a2_rc EQUAL 0 OR NOT a2out MATCHES "${fn}" OR NOT a2out MATCHES "${want_re}")
                message(FATAL_ERROR "addr2line ${addr} (${fn}) mismatch (want ${want_re}):\n${a2out}${a2err}")
            endif()
        endif()
    endforeach()
endif()

# 4. AArch64 shared library (--shared) DWARF v4 verification
if(CBCAOT_A64 AND REPO_SRC)
    file(GLOB libc_srcs "${REPO_SRC}/tools/xcc/libc/*.c")
    list(SORT libc_srcs)
    set(img_a64 "${OUT}/dwarf_a64.img")
    set(so_a64 "${OUT}/libdwarf_a64.so")
    execute_process(COMMAND "${XCC}" -g -t aarch64-aapcs -I "${SRC_DIR}" --native --exe "${img_a64}"
        "${SRC}" ${libc_srcs} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc -g -t aarch64-aapcs --native --exe failed (rc=${rc}):\n${o}${e}")
    endif()
    execute_process(COMMAND "${CBCAOT_A64}" --shared "${so_a64}" "${img_a64}"
        OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "cbcaot_a64 --shared with -g failed (rc=${rc}):\n${o}${e}")
    endif()
    if(LLVM_DWARFDUMP)
        execute_process(COMMAND "${LLVM_DWARFDUMP}" --verify "${so_a64}"
            OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
        if(NOT rc EQUAL 0)
            message(FATAL_ERROR "llvm-dwarfdump --verify failed on ${so_a64} (rc=${rc}):\n${o}${e}")
        endif()
        execute_process(COMMAND "${LLVM_DWARFDUMP}" --debug-line "${so_a64}"
            OUTPUT_VARIABLE dl ERROR_VARIABLE e RESULT_VARIABLE rc)
        if(NOT rc EQUAL 0 OR NOT dl MATCHES "dwarf\\.c" OR NOT dl MATCHES "virtual_gen\\.c")
            message(FATAL_ERROR "AArch64 .so missing expected .debug_line entries:\n${dl}${e}")
        endif()
    endif()
endif()
