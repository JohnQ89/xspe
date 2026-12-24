# SPDX-License-Identifier: GPL-3.0-or-later
# The streams of the Vorbis decoder's tests with real inputs (tests/lib/vorbis): Ogg Vorbis files of FFmpeg's FATE
# suite with some of its reference PCM ([FATE-VORBIS]). They are pinned in cpmfile.json and kept in the package
# cache; public test data, never in git. Off by default:
#   XSPE_VORBIS_STREAMS   the .ogg files fetched
#   XSPE_VORBIS_PCM       the pairs "<ogg>|<pcm>" of those with a reference
include_guard(GLOBAL)
option(XSPE_VORBIS_VECTORS "fetch FFmpeg's FATE Vorbis samples, and add the Vorbis decoder's tests on them (tests/lib/vorbis)" OFF)
set(XSPE_VORBIS_STREAMS "")
set(XSPE_VORBIS_PCM "")
if(XSPE_VORBIS_VECTORS)
    include(${CMAKE_CURRENT_LIST_DIR}/cpmfile.cmake)
    file(READ "${PROJECT_SOURCE_DIR}/cpmfile.json" xspe_vorbis_json)
    foreach(n 1.0-test_small 6 beta3-test_small beta4-test_small chain-test2_small lsp-test_small mono_small
            moog_small rc2-test2_small test-short2_small vorbis_chapter_extension_demo)
        xspe_cpm_file("${xspe_vorbis_json}" fate-vorbis-${n}-ogg xspe_vorbis_ogg "the Vorbis test of ${n}.ogg is not added")
        if(xspe_vorbis_ogg)
            list(APPEND XSPE_VORBIS_STREAMS ${xspe_vorbis_ogg})
            string(JSON ignored ERROR_VARIABLE no_pcm GET "${xspe_vorbis_json}" fate-vorbis-${n}-pcm)
            if(NOT no_pcm)
                xspe_cpm_file("${xspe_vorbis_json}" fate-vorbis-${n}-pcm xspe_vorbis_pcm "${n}.ogg has no reference PCM")
                if(xspe_vorbis_pcm)
                    list(APPEND XSPE_VORBIS_PCM "${xspe_vorbis_ogg}|${xspe_vorbis_pcm}")
                endif()
            endif()
        endif()
    endforeach()
endif()
