# SPDX-License-Identifier: GPL-3.0-or-later
# What VOICE-FACTS (src/core/soundchip.lisp) reads off the voices of seven chips, against the chips themselves.
set(xspe_facts_saved_lisp ${XSPE_LISP})
set(xspe_facts_saved_model ${XSPE_SN76489_MODEL})
set(XSPE_LISP)
set(XSPE_SN76489_MODEL sn76489)
foreach(c sn76489 ay8910 tiasound pokey namcowsg ym2151 msm6295)
    include(${PROJECT_SOURCE_DIR}/src/dev/audio/${c}/files.cmake)
endforeach()
xspe_eval_test(dev_voice_facts ${XSPE_CORE} ${XSPE_LISP} ${CMAKE_CURRENT_LIST_DIR}/facts.lisp)
set(XSPE_LISP ${xspe_facts_saved_lisp})
set(XSPE_SN76489_MODEL ${xspe_facts_saved_model})
