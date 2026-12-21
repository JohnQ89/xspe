# SPDX-License-Identifier: GPL-3.0-or-later
# Compile and run vk_pipeline_cache.c against the live Vulkan resolute and real blobcache.h.
# Checks: (1) open/close with no pipelines writes no cache file, (2) creating graphics + compute
# pipelines persists a valid VkPipelineCache blob to kit-fs/shader-cache, (3) warm reopen succeeds,
# (4) corrupt on-disk cache file recovers cleanly and rewrites a valid Vulkan pipeline cache header.
cmake_minimum_required(VERSION 3.28)
include(${CMAKE_CURRENT_LIST_DIR}/../prefix.cmake)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})
if(WIN32)
    set(plat_inc -I${RT}/unix -I${RT}/win32)
    set(plat_src ${RT}/win32/win32.c)
    set(plat_libs ${VKLIB} -lpthread)
    set(test_bin ${OUT}/vk_pipeline_cache.exe)
else()
    set(plat_inc -I${RT}/unix)
    set(plat_src ${RT}/unix/unix.c ${RT}/unix/media.c ${RT}/unix/oss.c)
    set(plat_libs ${VKLIB} -lm -pthread)
    set(test_bin ${OUT}/vk_pipeline_cache)
endif()

set(flags -std=c99 -ffp-contract=off -O2 -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-function ${cc_prefix})

execute_process(COMMAND ${CC} ${flags} -I${RT}/common ${plat_inc} -I${RT}/vulkan -I${VKINC}
        ${T}/vk_pipeline_cache.c ${plat_src} ${RT}/vulkan/vulkan.c ${RT}/vulkan/present.c
        ${plat_libs} -o ${test_bin}
    ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "compiling vk_pipeline_cache failed: ${err}")
endif()

# 1. Open/close with no pipelines must not create any cache blob.
file(WRITE "${OUT}/mode.txt" "empty\n")
execute_process(COMMAND ${test_bin} WORKING_DIRECTORY ${OUT}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
message("${out}${err}")
if(out MATCHES "SKIP: ")
    return()
endif()
if(NOT rc EQUAL 0 OR NOT out MATCHES "vk_pipeline_cache empty ok")
    message(FATAL_ERROR "vk_pipeline_cache empty failed (${rc}): ${out} ${err}")
endif()
file(GLOB bins "${OUT}/kit-fs/shader-cache/*.bin")
if(bins)
    message(FATAL_ERROR "expected no cache file after empty open/close, found: ${bins}")
endif()

# 2. Cold open + graphics & compute pipelines persists a valid XSBC + VkPipelineCacheHeaderVersionOne blob.
file(WRITE "${OUT}/mode.txt" "cold\n")
execute_process(COMMAND ${test_bin} WORKING_DIRECTORY ${OUT}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
message("${out}${err}")
if(NOT rc EQUAL 0 OR NOT out MATCHES "vk_pipeline_cache cold ok")
    message(FATAL_ERROR "vk_pipeline_cache cold failed (${rc}): ${out} ${err}")
endif()
file(GLOB bins "${OUT}/kit-fs/shader-cache/*.bin")
list(LENGTH bins nbins)
if(NOT nbins EQUAL 1)
    message(FATAL_ERROR "expected 1 persisted pipeline cache blob, found ${nbins}: ${bins}")
endif()
list(GET bins 0 cache_file)
file(SIZE "${cache_file}" cold_size)
if(cold_size LESS 56)
    message(FATAL_ERROR "persisted cache file too small (${cold_size} bytes): ${cache_file}")
endif()
# Verify XSBC magic (bytes 0..3 = "XSBC") and Vulkan headerVersion == 1 (payload bytes 4..7 = 01000000)
file(READ "${cache_file}" hdr_hex OFFSET 0 LIMIT 32 HEX)
if(NOT hdr_hex MATCHES "^5853424301000000")
    message(FATAL_ERROR "unexpected XSBC header in ${cache_file}: ${hdr_hex}")
endif()
string(SUBSTRING "${hdr_hex}" 56 8 vk_ver_hex)
if(NOT vk_ver_hex STREQUAL "01000000")
    message(FATAL_ERROR "expected VK_PIPELINE_CACHE_HEADER_VERSION_ONE (01000000), got ${vk_ver_hex}")
endif()

# 3. Warm reopen using the persisted blob succeeds cleanly.
file(WRITE "${OUT}/mode.txt" "warm\n")
execute_process(COMMAND ${test_bin} WORKING_DIRECTORY ${OUT}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
message("${out}${err}")
if(NOT rc EQUAL 0 OR NOT out MATCHES "vk_pipeline_cache warm ok")
    message(FATAL_ERROR "vk_pipeline_cache warm failed (${rc}): ${out} ${err}")
endif()

# 4. Corrupt the on-disk cache blob (bad CRC / garbage payload) and verify clean recovery and rewrite.
file(WRITE "${cache_file}" "CORRUPT_PIPELINE_CACHE_BYTES_0123456789")
file(WRITE "${OUT}/mode.txt" "recover\n")
execute_process(COMMAND ${test_bin} WORKING_DIRECTORY ${OUT}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
message("${out}${err}")
if(NOT rc EQUAL 0 OR NOT out MATCHES "vk_pipeline_cache recover ok")
    message(FATAL_ERROR "vk_pipeline_cache recover failed (${rc}): ${out} ${err}")
endif()
file(READ "${cache_file}" rec_hex OFFSET 0 LIMIT 32 HEX)
if(NOT rec_hex MATCHES "^5853424301000000")
    message(FATAL_ERROR "cache file not cleanly rewritten after corruption: ${rec_hex}")
endif()
string(SUBSTRING "${rec_hex}" 56 8 rec_vk_ver)
if(NOT rec_vk_ver STREQUAL "01000000")
    message(FATAL_ERROR "rewritten cache missing VK_PIPELINE_CACHE_HEADER_VERSION_ONE: ${rec_vk_ver}")
endif()

# 5. Valid XSBC checksum with an invalid Vulkan pipeline cache header recovers cleanly and rewrites valid header.
get_filename_component(cache_stem "${cache_file}" NAME_WE)
file(WRITE "${OUT}/badkey.txt" "${cache_stem}\n")
file(WRITE "${OUT}/mode.txt" "badhdr\n")
execute_process(COMMAND ${test_bin} WORKING_DIRECTORY ${OUT}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
message("${out}${err}")
if(NOT rc EQUAL 0 OR NOT out MATCHES "vk_pipeline_cache badhdr ok")
    message(FATAL_ERROR "vk_pipeline_cache badhdr failed (${rc}): ${out} ${err}")
endif()
file(READ "${cache_file}" bh_hex OFFSET 0 LIMIT 32 HEX)
if(NOT bh_hex MATCHES "^5853424301000000")
    message(FATAL_ERROR "cache file not cleanly rewritten after bad Vulkan header: ${bh_hex}")
endif()
string(SUBSTRING "${bh_hex}" 56 8 bh_vk_ver)
if(NOT bh_vk_ver STREQUAL "01000000")
    message(FATAL_ERROR "rewritten cache after bad Vulkan header missing version 1: ${bh_vk_ver}")
endif()
