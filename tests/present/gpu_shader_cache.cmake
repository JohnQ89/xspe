# SPDX-License-Identifier: GPL-3.0-or-later
# gpu.cmake runs a presenter with no shader an earlier run kept in its folder (xspe_drop_shader_cache,
# ../caches.cmake), and leaves the rest of the kit's folder alone. The program it runs here is this script again
# (-DCOUNT=ON), which says what it finds in its working directory. No device is needed.
# cmake -DOUT=dir -P gpu_shader_cache.cmake
cmake_minimum_required(VERSION 3.28)
if(COUNT)
    file(GLOB kept "kit-fs/shader-cache/*.bin")
    file(GLOB saves "kit-fs/saves/*")
    list(LENGTH kept n)
    list(LENGTH saves s)
    execute_process(COMMAND ${CMAKE_COMMAND} -E echo "shaders kept ${n}, saves ${s}")
    return()
endif()
file(REMOVE_RECURSE ${OUT})
file(WRITE ${OUT}/kit-fs/shader-cache/3703ad47db9a479f_e09be8dc4a6bc0cd.bin "an earlier translator's")
file(WRITE ${OUT}/kit-fs/saves/game "kept")
file(WRITE ${OUT}/want.out "shaders kept 0, saves 1\n")
execute_process(COMMAND ${CMAKE_COMMAND} -DRUN_ONLY=ON -DBIN=${CMAKE_COMMAND}
        "-DARGS=-DCOUNT=ON;-P;${CMAKE_CURRENT_LIST_FILE}" -DEXPECTED=${OUT}/want.out -DOUT=${OUT}
        -P ${CMAKE_CURRENT_LIST_DIR}/gpu.cmake
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "gpu.cmake left an earlier run's shaders for the presenter (${rc}):\n${out}${err}")
endif()
