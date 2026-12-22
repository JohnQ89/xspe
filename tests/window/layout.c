/* layout.c - the layout of a machine's two screens (window.c): the one that fits a display best, and the one asked for.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * window.c alone, no window system: the DS's screens on a wide and on a tall display, then each layout by its name
 * on the wide one, a name that is none (refused, the pick free again) and none asked. Prints each and "layout: PASS".
 */
#include <stdio.h>
#include <stdlib.h>
#include "window.h"

uint64_t CTIL_N(host_real_usec)(void) { return 1; }
void CTIL_N(trap)(const char *what, const char *where) { fprintf(stderr, "trap: %s %s\n", what, where); exit(1); }

static int fails;

static void want(const char *what, uint32_t dw, uint32_t dh, uint32_t kind, uint32_t scale, uint32_t w, uint32_t h)
{
	struct ctil_win_layout l;
	int ok;
	CTIL_N(win_layout_pick)(dw, dh, &l);
	ok = l.kind == kind && l.scale == scale && l.w == w && l.h == h && CTIL_N(win_layout_now)()->kind == kind;
	printf("%s: layout %u, scale %u, %ux%u%s\n", what, l.kind, l.scale, l.w, l.h, ok ? "" : " (wrong)");
	fails += !ok;
}

static void ask(const char *name, int r)
{
	int got = CTIL_N(win_layout_ask)(name);
	if (got != r) {
		printf("%s: answered %d, not %d\n", name ? name : "none", got, r);
		fails++;
	}
}

int main(void)
{
	want("a wide display", 1920, 1080, CTIL_LAYOUT_ROW, 3, 512, 192);
	want("a tall display", 1080, 1920, CTIL_LAYOUT_NATIVE, 4, 256, 384);
	ask("column", 0);
	want("column", 1920, 1080, CTIL_LAYOUT_COLUMN, 2, 256, 384);
	want("column, the display unknown", 0, 0, CTIL_LAYOUT_COLUMN, 0, 256, 384);
	ask("native", 0);
	want("native", 1920, 1080, CTIL_LAYOUT_NATIVE, 2, 256, 384);
	ask("row", 0);
	want("row, a tall display", 1080, 1920, CTIL_LAYOUT_ROW, 2, 512, 192);
	ask("rows", -1);
	want("after a name that is none", 1080, 1920, CTIL_LAYOUT_NATIVE, 4, 256, 384);
	ask("ro", -1);
	ask("", -1);
	ask(NULL, 0);
	want("none asked", 1920, 1080, CTIL_LAYOUT_ROW, 3, 512, 192);
	printf("layout: %s\n", fails ? "FAIL" : "PASS");
	return fails != 0;
}
