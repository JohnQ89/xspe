# SPDX-License-Identifier: GPL-3.0-or-later
# The NVIDIA GPUs XSPE_GPU=nvrm drives, from the one table of them: src/hostisa/nvrm/rm.lisp's DEFNVRM-SM lines,
# (defnvrm-sm SM "CHIPS" ...), CHIPS a regular expression of src/isa/vk/gpus.lisp's chip names. The run time
# (nvrm-compute-class-for-sm) and the configure (cmake/gpuslots.cmake, through xspe_nvrm_sm_for) read the same rows.
# Read after cmake/costauto.cmake (xspe_gpu_table_read).

# OUT: the SM of PCI device VENDOR:DEVICE (decimal) that nvrm drives, or "" when it drives none; WHY: the reason
function(xspe_nvrm_sm_for out why vendor device src)
    xspe_gpu_table_read(${src})
    file(STRINGS ${src}/src/hostisa/nvrm/rm.lisp rows REGEX "^\\(defnvrm-sm [0-9]+ \"")
    set(sms "")
    foreach(r IN LISTS rows)
        if(r MATCHES "^\\(defnvrm-sm ([0-9]+) \"([^\"]+)\"")
            list(APPEND sms "SM${CMAKE_MATCH_1}")
        endif()
    endforeach()
    list(JOIN sms "/" sms)
    xspe_gpu_hex(hv ${vendor})
    xspe_gpu_hex(hd ${device})
    if(NOT DEFINED xspe_gpu_dev_${vendor}_${device}_chip)
        set(${out} "" PARENT_SCOPE)
        set(${why} "${hv}:${hd} is not in src/isa/vk/gpus.lisp, so its SM is not known (nvrm drives ${sms})"
            PARENT_SCOPE)
        return()
    endif()
    set(chip ${xspe_gpu_chip_${xspe_gpu_dev_${vendor}_${device}_chip}_name})
    foreach(r IN LISTS rows)
        if(r MATCHES "^\\(defnvrm-sm ([0-9]+) \"([^\"]+)\"")
            set(sm ${CMAKE_MATCH_1})
            if(chip MATCHES "^(${CMAKE_MATCH_2})$")
                set(${out} ${sm} PARENT_SCOPE)
                set(${why} "${hv}:${hd} -> chip ${chip} -> sm${sm}" PARENT_SCOPE)
                return()
            endif()
        endif()
    endforeach()
    set(${out} "" PARENT_SCOPE)
    set(${why} "${hv}:${hd} -> chip ${chip} (${xspe_gpu_chip_${xspe_gpu_dev_${vendor}_${device}_chip}_family}), \
not one of the SMs nvrm drives (${sms}, src/hostisa/nvrm/rm.lisp)" PARENT_SCOPE)
endfunction()
