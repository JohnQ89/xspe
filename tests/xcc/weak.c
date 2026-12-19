/* SPDX-License-Identifier: GPL-3.0-or-later */
/* weak.c: verify GNU __attribute__((weak)) (undefined weak function == NULL,
 * weak definition kept when not overridden, weak definition overridden by a
 * strong definition in weak_override.c) and getifaddrs/freeifaddrs. */
#include <ifaddrs.h>
#include <stdio.h>
#include <string.h>

__attribute__((weak)) void weak_missing(void);
__attribute__((weak)) int weak_default(void) { return 11; }
__attribute__((weak)) int weak_overridden(void) { return 22; }

int
main(void)
{
	struct ifaddrs *list = NULL, *cur;
	int seen_lo = 0;

	if (weak_missing != NULL) {
		fprintf(stderr, "weak_missing should be NULL\n");
		return 1;
	}
	if (weak_default() != 11) {
		fprintf(stderr, "weak_default got %d, want 11\n", weak_default());
		return 2;
	}
	if (weak_overridden() != 77) {
		fprintf(stderr, "weak_overridden got %d, want 77\n", weak_overridden());
		return 3;
	}
	if (getifaddrs(&list) == 0) {
		for (cur = list; cur != NULL; cur = cur->ifa_next) {
			if (cur->ifa_name && strcmp(cur->ifa_name, "lo") == 0)
				seen_lo = 1;
		}
		freeifaddrs(list);
	}
	printf("weak ok lo=%d\n", seen_lo);
	return 0;
}
