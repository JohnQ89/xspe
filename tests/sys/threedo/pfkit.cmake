# SPDX-License-Identifier: GPL-3.0-or-later
# The 3DO kit with --portfolio on our own programs and disc images (pfgen.py): what each
# prints, without the host's lines, and its exit status.
# cmake -DKIT=... -DPYTHON=... -DOUT=dir -DEXPECTED=f.out [-DACCEPT=ON] -P pfkit.cmake
cmake_minimum_required(VERSION 3.28)
include(${CMAKE_CURRENT_LIST_DIR}/../../goldcmp.cmake)
execute_process(COMMAND ${PYTHON} ${CMAKE_CURRENT_LIST_DIR}/pfgen.py ${OUT} COMMAND_ERROR_IS_FATAL ANY)
set(text "")
foreach(input pf.aif swi.aif vector.aif wait.aif gap.aif folio.aif pf.iso pf.bin nolaunch.iso cut.iso offset.iso flat.bin)
    execute_process(COMMAND ${KIT} --headless --no-gpu --deterministic --portfolio ${OUT}/${input}
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
    string(REGEX REPLACE "(present|run|gpu cost model): [^\n]*\n" "" out "${out}${err}")
    string(APPEND text "== ${input}\n${out}[exit ${rc}]\n")
endforeach()
golden_check("${text}" "${EXPECTED}")
