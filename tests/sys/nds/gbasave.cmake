# SPDX-License-Identifier: GPL-3.0-or-later
# nds_gba_save: gba.nds (gba9.s) run with --saves and the GBA cartridge gba.gba: its SRAM is in a new file, which the
# next run reads; what a longer file has past the chip stays in it; one of more than 1 MiB stops the run and
# stays. -DKIT= -DCARDS= -DFS=
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE ${FS})
file(MAKE_DIRECTORY ${FS})
set(sav ${FS}/nds/XSGB.gba.sav)
macro(play)
    execute_process(COMMAND ${KIT} --headless --no-gpu --deterministic --frames 10 --saves --fs-root ${FS}
        --gba-card ${CARDS}/gba.gba --peek 0x02300000 ${CARDS}/gba.nds
        RESULT_VARIABLE rc OUTPUT_VARIABLE said ERROR_VARIABLE err)
    string(APPEND said "${err}")
endmacro()
macro(expect_word what word)
    if(NOT rc EQUAL 0 OR NOT said MATCHES "peek 02300014 ${word}\n" OR NOT said MATCHES "peek 02300040 600D600D")
        message(FATAL_ERROR "${what}: exit ${rc}, not ${word}\n${said}")
    endif()
endmacro()

play()
expect_word("no file" FFFFFFFF)
file(SIZE ${sav} size)
if(NOT size EQUAL 32768)
    message(FATAL_ERROR "the new save file has ${size} bytes, not 32768")
endif()
play()
expect_word("its second run" BEEFA55A)

# 16 bytes past the chip's 32768: read, and there after the program's write
string(REPEAT "A" 32768 chip)
file(WRITE ${sav} "${chip}the rest, kept..")
play()
expect_word("a longer file" 41414141)
file(SIZE ${sav} size)
file(READ ${sav} rest OFFSET 32768)
if(NOT size EQUAL 32784 OR NOT rest STREQUAL "the rest, kept..")
    message(FATAL_ERROR "a longer file has ${size} bytes after the run, past the chip's: ${rest}\n${said}")
endif()
play()
expect_word("a longer file's second run" BEEFA55A)

string(REPEAT "A" 1048577 long)
file(WRITE ${sav} "${long}")
play()
file(READ ${sav} got)
if(rc EQUAL 0 OR NOT said MATCHES "has 1048577 bytes, more than" OR NOT got STREQUAL long)
    message(FATAL_ERROR "a file of more than 1 MiB: exit ${rc}\n${said}")
endif()
