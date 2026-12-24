/* SPDX-License-Identifier: GPL-3.0-or-later */
/* A program whose .bss puts the pages after its image past an AArch64 b's 128 MiB from its code (tests/xcc/exec.cmake):
 * the ways in to its functions lie there (tools/cbcaot/ways.h), and the runtime writes one for order, whose address
 * qsort is given, before it starts the program. ctil's image is six times as large. */
#include <stdio.h>
#include <stdlib.h>

static unsigned char far[160 << 20];

static int order(const void *a, const void *b) { return *(const int *)a - *(const int *)b; }

int
main(void)
{
	int v[4] = {3, 1, 2, 0};

	far[sizeof far - 1] = 7;
	qsort(v, 4, sizeof v[0], order);
	printf("farbss: %d%d%d%d %d\n", v[0], v[1], v[2], v[3], far[sizeof far - 1]);
	return 0;
}
