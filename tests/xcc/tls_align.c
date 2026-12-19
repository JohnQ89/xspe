/* SPDX-License-Identifier: GPL-3.0-or-later */
/* End-to-end xcc -o test for _Alignas / __attribute__((aligned(N))) on
 * initialized and zeroed __thread objects, plus __builtin___clear_cache. */
#include <stdint.h>
#include <stdio.h>

static __thread char tls_pad = 3;
_Alignas(32) static __thread int tls_init32 = 77;
static __thread uint64_t tls_zero64 __attribute__((aligned(64)));

#ifdef __xspe_cc__
void __builtin___clear_cache(void *begin, void *end);
#endif

int
main(void)
{
	char buf[16];

	__builtin___clear_cache(buf, buf + sizeof buf);
	if (tls_pad != 3)
		return 1;
	if ((uintptr_t)&tls_init32 % 32 != 0 || tls_init32 != 77)
		return 2;
	if ((uintptr_t)&tls_zero64 % 64 != 0 || tls_zero64 != 0)
		return 3;
	tls_init32 += 5;
	tls_zero64 = 99;
	if (tls_init32 != 82 || tls_zero64 != 99)
		return 4;
	puts("tls_align ok");
	return 0;
}
