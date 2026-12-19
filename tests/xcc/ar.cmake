# SPDX-License-Identifier: GPL-3.0-or-later
# xcc --ar (A1, tools/xcc/README.md): create, append, replace, delete, list, extract and validate static archives
# in GNU ar(5) format (including >15-byte long names via "//" and odd-size padding), link them back with xcc,
# verify interop with system ar (when present), and build a CMake STATIC library with PATH=/nonexistent (no ar).
# cmake -DXCC=... -DSTUB=... -DSRC=... -DAR=... -DNINJA=... -DOUT=dir -P ar.cmake
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT}/in ${OUT}/ext ${OUT}/link)
set(bad)

# inputs: short even, short odd, long (>15 bytes) odd, replacement, extra
file(WRITE ${OUT}/in/even.txt "123456")
file(WRITE ${OUT}/in/odd.txt "abcde")
file(WRITE ${OUT}/in/very_long_member_name_one.o "long-one-odd!")
file(WRITE ${OUT}/in/very_long_member_name_two.o "long-two-even!")
file(WRITE ${OUT}/in/extra.txt "zzz")

set(arch ${OUT}/test.a)

# 1. qc: create with short + long + odd-length members
execute_process(COMMAND ${XCC} --ar qc ${arch}
        ${OUT}/in/even.txt ${OUT}/in/odd.txt ${OUT}/in/very_long_member_name_one.o
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc --ar qc (${rc}):\n${o}${e}\n")
endif()

# 2. t: list all members
execute_process(COMMAND ${XCC} --ar t ${arch} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
set(want_t "even.txt\nodd.txt\nvery_long_member_name_one.o\n")
if(NOT rc EQUAL 0 OR NOT o STREQUAL "${want_t}")
    string(APPEND bad "xcc --ar t (${rc}):\ngot:\n${o}${e}\nwant:\n${want_t}\n")
endif()

# 3. q: append long + short members
execute_process(COMMAND ${XCC} --ar q ${arch}
        ${OUT}/in/very_long_member_name_two.o ${OUT}/in/extra.txt
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc --ar q (${rc}):\n${o}${e}\n")
endif()
execute_process(COMMAND ${XCC} --ar t ${arch} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
set(want_q "even.txt\nodd.txt\nvery_long_member_name_one.o\nvery_long_member_name_two.o\nextra.txt\n")
if(NOT rc EQUAL 0 OR NOT o STREQUAL "${want_q}")
    string(APPEND bad "xcc --ar t after q (${rc}):\ngot:\n${o}${e}\nwant:\n${want_q}\n")
endif()

# 4. interop with system ar (if available): short and GNU "//" long names match exactly
if(AR AND EXISTS "${AR}")
    execute_process(COMMAND ${AR} t ${arch} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0 OR NOT o STREQUAL "${want_q}")
        string(APPEND bad "system ar t on xcc --ar archive (${rc}):\ngot:\n${o}${e}\nwant:\n${want_q}\n")
    endif()
endif()

# 5. r: replace odd.txt in place and insert a new file via @rsp
file(WRITE ${OUT}/in/odd.txt "UPDATED_ODD")
file(WRITE ${OUT}/in/from_rsp.txt "rsp-body")
file(WRITE ${OUT}/ar.rsp "${OUT}/in/odd.txt\n${OUT}/in/from_rsp.txt\n")
execute_process(COMMAND ${XCC} --ar -rcs ${arch} "@${OUT}/ar.rsp"
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc --ar -rcs @rsp (${rc}):\n${o}${e}\n")
endif()
execute_process(COMMAND ${XCC} --ar t ${arch} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
set(want_r "even.txt\nodd.txt\nvery_long_member_name_one.o\nvery_long_member_name_two.o\nextra.txt\nfrom_rsp.txt\n")
if(NOT rc EQUAL 0 OR NOT o STREQUAL "${want_r}")
    string(APPEND bad "xcc --ar t after r (${rc}):\ngot:\n${o}${e}\nwant:\n${want_r}\n")
endif()

# 6. d: delete extra.txt
execute_process(COMMAND ${XCC} --ar d ${arch} extra.txt
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc --ar d (${rc}):\n${o}${e}\n")
endif()
execute_process(COMMAND ${XCC} --ar t ${arch} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
set(want_d "even.txt\nodd.txt\nvery_long_member_name_one.o\nvery_long_member_name_two.o\nfrom_rsp.txt\n")
if(NOT rc EQUAL 0 OR NOT o STREQUAL "${want_d}")
    string(APPEND bad "xcc --ar t after d (${rc}):\ngot:\n${o}${e}\nwant:\n${want_d}\n")
endif()

# 7. s: validate archive (and reject non-archive)
execute_process(COMMAND ${XCC} --ar s ${arch} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc --ar s on valid archive (${rc}):\n${o}${e}\n")
endif()
execute_process(COMMAND ${XCC} --ar s ${OUT}/in/even.txt OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(rc EQUAL 0 OR NOT e MATCHES "not an archive")
    string(APPEND bad "xcc --ar s on non-archive should fail (${rc}):\n${o}${e}\n")
endif()

# 8. x: extract all members and compare byte-for-byte
execute_process(COMMAND ${XCC} --ar x ${arch} WORKING_DIRECTORY ${OUT}/ext
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc --ar x (${rc}):\n${o}${e}\n")
else()
    foreach(f even.txt odd.txt very_long_member_name_one.o very_long_member_name_two.o from_rsp.txt)
        execute_process(COMMAND ${CMAKE_COMMAND} -E compare_files ${OUT}/in/${f} ${OUT}/ext/${f}
            RESULT_VARIABLE same)
        if(NOT same EQUAL 0)
            string(APPEND bad "extracted ${f} differs from input\n")
        endif()
    endforeach()
endif()

# 9. round-trip with xcc -c -> xcc --ar rcs -> xcc link (-L/-l)
if(STUB AND NOT WIN32)
    file(WRITE ${OUT}/link/very_long_library_unit_name.c "int ar_helper(int x) { return x + 41; }\n")
    file(WRITE ${OUT}/link/main.c "int ar_helper(int x); int main(void) { return ar_helper(1); }\n")
    execute_process(COMMAND ${XCC} -c ${OUT}/link/very_long_library_unit_name.c
            -o ${OUT}/link/very_long_library_unit_name.c.o
        OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        string(APPEND bad "xcc -c library unit (${rc}):\n${o}${e}\n")
    endif()
    execute_process(COMMAND ${XCC} --ar rcs ${OUT}/link/libarhelp.a
            ${OUT}/link/very_long_library_unit_name.c.o
        OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        string(APPEND bad "xcc --ar rcs libarhelp.a (${rc}):\n${o}${e}\n")
    endif()
    execute_process(COMMAND ${XCC} --cbcaot ${STUB} -o ${OUT}/link/prog
            ${OUT}/link/main.c -L${OUT}/link -larhelp
        OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0 OR NOT EXISTS "${OUT}/link/prog")
        string(APPEND bad "xcc link against xcc --ar libarhelp.a (${rc}):\n${o}${e}\n")
    endif()
endif()

# 10. CMake configure + build of a STATIC library with PATH=/nonexistent (no system ar or ranlib)
if(NINJA AND NOT WIN32)
    set(cmk_src ${OUT}/cmk_src)
    set(cmk_bin ${OUT}/cmk_bin)
    file(MAKE_DIRECTORY ${cmk_src})
    file(WRITE ${cmk_src}/CMakeLists.txt [=[
cmake_minimum_required(VERSION 3.20)
project(arstatic C)
include(CheckCCompilerFlag)
check_c_compiler_flag(-ffp-contract=off ARSTATIC_FP_OK)
if(NOT ARSTATIC_FP_OK)
    message(FATAL_ERROR "check_c_compiler_flag failed without system ar")
endif()
add_library(arstatic STATIC unit_alpha.c very_long_static_library_unit_beta.c)
]=])
    file(WRITE ${cmk_src}/unit_alpha.c "int alpha(void) { return 3; }\n")
    file(WRITE ${cmk_src}/very_long_static_library_unit_beta.c "int beta(void) { return 4; }\n")
    execute_process(COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent
            ${CMAKE_COMMAND} -S ${cmk_src} -B ${cmk_bin} -G Ninja -DCMAKE_MAKE_PROGRAM=${NINJA}
            -DCMAKE_C_COMPILER=${XCC} -DCMAKE_PROJECT_INCLUDE_BEFORE=${SRC}/cmake/xccid.cmake
        OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        string(APPEND bad "CMake configure with PATH=/nonexistent failed (${rc}):\n${o}${e}\n")
    else()
        execute_process(COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent
                ${NINJA} -C ${cmk_bin} -v
            OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
        if(NOT rc EQUAL 0 OR NOT EXISTS "${cmk_bin}/libarstatic.a")
            string(APPEND bad "Ninja STATIC library build with PATH=/nonexistent failed (${rc}):\n${o}${e}\n")
        else()
            execute_process(COMMAND ${XCC} --ar t ${cmk_bin}/libarstatic.a
                OUTPUT_VARIABLE lo ERROR_VARIABLE le RESULT_VARIABLE lrc)
            if(NOT lrc EQUAL 0 OR NOT lo MATCHES "unit_alpha\\.c\\.o"
                    OR NOT lo MATCHES "very_long_static_library_unit_beta\\.c\\.o")
                string(APPEND bad "libarstatic.a contents unexpected (${lrc}):\n${lo}${le}\n")
            endif()
        endif()
    endif()
endif()

# 11. error handling: unknown flag, missing args, two ops
execute_process(COMMAND ${XCC} --ar OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 2)
    string(APPEND bad "xcc --ar with no args should exit 2 (got ${rc})\n")
endif()
execute_process(COMMAND ${XCC} --ar z ${arch} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 2 OR NOT e MATCHES "unknown option 'z'")
    string(APPEND bad "xcc --ar z should exit 2 with unknown option (${rc}):\n${o}${e}\n")
endif()
execute_process(COMMAND ${XCC} --ar qr ${arch} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 2 OR NOT e MATCHES "more than one operation")
    string(APPEND bad "xcc --ar qr should exit 2 with more than one operation (${rc}):\n${o}${e}\n")
endif()

if(bad)
    message(FATAL_ERROR "${bad}")
endif()
