# SPDX-License-Identifier: GPL-3.0-or-later
# The ACPI tools, made from src/lib/acpi through ctil with the unix resolute (README.md): acpidis (tables as their
# form, AML as ASL), acpiasm (tables from their form, a set for fw_cfg) and acpichk (the checks).
if(NOT XSPE_PLATFORM STREQUAL "unix" OR WIN32)
    return()
endif()
set(acpi_gen ${CMAKE_CURRENT_BINARY_DIR})
set(acpi_tool_lisp ${XSPE_CORE} ${PROJECT_SOURCE_DIR}/src/lib/package.lisp ${XSPE_CORE_ADDRSPACE} ${PROJECT_SOURCE_DIR}/src/lib/util.lisp
    ${PROJECT_SOURCE_DIR}/src/lib/hosts.lisp ${PROJECT_SOURCE_DIR}/src/run/package.lisp
    ${PROJECT_SOURCE_DIR}/src/run/hosts.lisp ${XSPE_ACPI} ${CMAKE_CURRENT_SOURCE_DIR}/args.lisp)
foreach(t acpidis acpiasm acpichk)
    add_custom_command(OUTPUT ${acpi_gen}/${t}.c
        COMMAND $<TARGET_FILE:ctil> --workers ${XSPE_CTIL_WORKERS} --emit ${acpi_gen}/${t}.c ${xspe_ctil_cache_args} --prefix ${XSPE_PREFIX}
            ${acpi_tool_lisp} ${CMAKE_CURRENT_SOURCE_DIR}/${t}.lisp
        DEPENDS ctil ${acpi_tool_lisp} ${CMAKE_CURRENT_SOURCE_DIR}/${t}.lisp
            ${PROJECT_SOURCE_DIR}/tools/ctil/lisp/prelude.lisp
        COMMENT "ctil: ${t} to C"
        VERBATIM)
    add_executable(${t} ${acpi_gen}/${t}.c ${xspe_rt}/unix/unix.c ${xspe_rt}/unix/media.c ${xspe_rt}/unix/oss.c)
    string(TOUPPER ${XSPE_PREFIX} env)
    target_compile_definitions(${t} PRIVATE CTIL_PREFIX=${XSPE_PREFIX} "CTIL_ENV_PREFIX=\"${env}_\"")
    target_include_directories(${t} PRIVATE ${xspe_rt}/common ${xspe_rt}/unix ${XSPE_GEN_DIR})
    target_compile_options(${t} PRIVATE ${XSPE_HOST_C_FLAGS})
    set_source_files_properties(${acpi_gen}/${t}.c PROPERTIES COMPILE_OPTIONS
        "-Wno-unused-variable;-Wno-unused-label;-Wno-unused-parameter;-Wno-unused-function;-Wno-unused-but-set-variable")
    find_package(Threads REQUIRED)
    target_link_libraries(${t} PRIVATE m Threads::Threads)
endforeach()
