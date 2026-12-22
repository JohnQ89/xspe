/* stateswap.h - tests/lower/stateswap.lisp's test-only host function, declared before the generated C (it is
 * force-included in every file compiled, so it includes nothing: unix.c sets its feature macros first) */
#define STATESWAP_TEST_CAT_(a, b) a##_##b
#define STATESWAP_TEST_CAT(a, b) STATESWAP_TEST_CAT_(a, b)
void STATESWAP_TEST_CAT(CTIL_PREFIX, host_test_stateswap)(void);
