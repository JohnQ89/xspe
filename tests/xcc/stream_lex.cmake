# SPDX-License-Identifier: GPL-3.0-or-later
# Regression test for chunked streaming lexing in tools/xcc/src/pp.lisp (#3008):
# generate a >100 KiB C source exceeding +lex-chunk-cap+ tokens (65536) with
# #define, #include, __LINE__ checks, and function-like macro lookahead across
# chunk boundaries, compile with xcc -E and xcc -o, and run the result.
if(NOT XCC OR NOT OUT)
    message(FATAL_ERROR "stream_lex.cmake: -DXCC and -DOUT are required")
endif()

file(MAKE_DIRECTORY "${OUT}")
set(hdr "${OUT}/mid.h")
set(src "${OUT}/big.c")
set(pp_out "${OUT}/big.i")
set(bin "${OUT}/big.bin")

file(WRITE "${hdr}"
"#define MID_VAL 19\n"
"static int mid_fn(int x) { return x + MID_VAL; }\n")

# Build >15000 lines (~120000+ tokens, crossing multiple 64K-token chunks).
# Every 500th line tests function-like macro lookahead split across a newline,
# ensuring a chunk refill between the macro identifier and '(' never clobbers
# the identifier token.
set(body
"#include <stdio.h>\n"
"#define ADD2(a, b) ((a) + (b))\n"
"#define INC(x) ((x) + 1)\n"
"static int big_sum(void) {\n"
"    int s = 0;\n")

set(chunk_block "")
foreach(i RANGE 1 200)
    string(APPEND chunk_block "    s += ADD2(1, 2) - 3;\n")
endforeach()

set(nblocks 75)
foreach(b RANGE 1 ${nblocks})
    string(APPEND body "${chunk_block}")
    if(b EQUAL 35)
        string(APPEND body "    s += ADD2\n    (10, 13);\n")
    elseif(b EQUAL 55)
        string(APPEND body "    s += INC\n    (mid_fn(0));\n")
    endif()
endforeach()

# Put #include near the middle by writing a top-level include before big_sum
set(full_src
"#include <stdio.h>\n"
"#define ADD2(a, b) ((a) + (b))\n"
"#define INC(x) ((x) + 1)\n")
# Add 7000 lines of static consts before #include to force #include inside a streamed chunk
set(decl_block "")
foreach(i RANGE 1 100)
    string(APPEND decl_block "static const int _pad_val_a = 1; static const int _pad_val_b = 2;\n")
endforeach()
# Use unique names via a macro + __LINE__ so __LINE__ across chunk boundaries is also verified!
string(CONCAT full_src
    "#include <stdio.h>\n"
    "#define CAT2(a, b) a##b\n"
    "#define CAT(a, b) CAT2(a, b)\n"
    "#define ADD2(a, b) ((a) + (b))\n"
    "#define INC(x) ((x) + 1)\n"
    "#define PAD_LINE static const int CAT(_p_, __LINE__) = 1 + 2 + 3 + 4 + 5;\n")

set(pad100 "")
foreach(i RANGE 1 100)
    string(APPEND pad100 "PAD_LINE\n")
endforeach()
foreach(b RANGE 1 40)
    string(APPEND full_src "${pad100}")
endforeach()
string(APPEND full_src "#include \"mid.h\"\n")
string(APPEND full_src
"static int big_sum(void) {\n"
"    int s = 0;\n")
foreach(b RANGE 1 60)
    string(APPEND full_src "${chunk_block}")
    if(b EQUAL 25)
        string(APPEND full_src "    s += ADD2\n    (10, 13);\n")
    elseif(b EQUAL 45)
        string(APPEND full_src "    s += INC\n    (mid_fn(0));\n")
    endif()
endforeach()
string(APPEND full_src
"    return s;\n"
"}\n"
"int main(void) {\n"
"    int v = big_sum();\n"
"    int ln = __LINE__;\n"
"    printf(\"v=%d ln=%d\\n\", v, ln);\n"
"    return (v == 43 && ln > 15000) ? 0 : 1;\n"
"}\n")

file(WRITE "${src}" "${full_src}")

execute_process(
    COMMAND "${XCC}" -E -I "${OUT}" -o "${pp_out}" "${src}"
    RESULT_VARIABLE rc
    OUTPUT_VARIABLE out_pp
    ERROR_VARIABLE err_pp)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -E failed (${rc}):\n${out_pp}\n${err_pp}")
endif()

execute_process(
    COMMAND "${XCC}" -I "${OUT}" -o "${bin}" "${src}"
    RESULT_VARIABLE rc
    OUTPUT_VARIABLE out_cc
    ERROR_VARIABLE err_cc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -o failed (${rc}):\n${out_cc}\n${err_cc}")
endif()

execute_process(
    COMMAND "${bin}"
    RESULT_VARIABLE rc
    OUTPUT_VARIABLE out_run
    ERROR_VARIABLE err_run)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "stream_lex binary exited ${rc}:\n${out_run}\n${err_run}")
endif()
if(NOT out_run MATCHES "^v=43 ln=[0-9]+\n$")
    message(FATAL_ERROR "unexpected stream_lex output: '${out_run}'")
endif()
