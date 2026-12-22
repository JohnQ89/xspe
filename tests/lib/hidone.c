/* hidone.c - who holds which pad (hid.c, host_hid_sample): with CTIL_HID_ONE_PLAYER, a handheld's build, slot 0 is every
 * pad of the host together; without it each slot is its own pad. A back end of three slots stands for the host's.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#include "../../tools/ctil/resolute/hid/hid.h"

static struct { int on; uint32_t buttons; int16_t axis[6]; uint64_t stamp; } pad[3];

uint64_t CTIL_N(hid_clock_ns)(void) { return 1000; }
void CTIL_N(hidb_pump)(void) { }
uint64_t CTIL_N(hidb_now)(void) { return 1000; }
uint64_t CTIL_N(hidb_stamp)(uint32_t slot) { return slot < 3 ? pad[slot].stamp : 0; }

int CTIL_N(hidb_pad)(uint32_t slot, uint32_t *buttons, int16_t axis[6])
{
	*buttons = 0;
	memset(axis, 0, 6 * sizeof *axis);
	if (slot >= 3 || !pad[slot].on)
		return -1;
	*buttons = pad[slot].buttons;
	memcpy(axis, pad[slot].axis, sizeof pad[slot].axis);
	return 0;
}

const unsigned char *CTIL_N(hidb_keys)(void) { return NULL; }
int CTIL_N(hidb_key_event)(uint32_t *event) { return (void)event, -1; }
int CTIL_N(hidb_pointer)(uint32_t panel, uint32_t *x, uint32_t *y) { return (void)panel, (void)x, (void)y, -1; }

#include "../../tools/ctil/resolute/hid/hid.c"

#ifdef CTIL_HID_ONE_PLAYER
enum { ONE = 1 };
#else
enum { ONE = 0 };
#endif

static int failed;

/* SLOT read: whether there is a pad and its buttons, then its axes and stamp */
static void want(const char *what, uint32_t slot, int on, uint32_t buttons, int lx, int rx, int lt, uint64_t stamp)
{
	uint64_t s = CTIL_N(host_hid_sample)(slot);
	const struct ctil_hid_state *h = &CTIL_N(hid);
	if ((int)(s >> 32) != on || (uint32_t)s != buttons || h->axis[0][slot] != lx || h->axis[2][slot] != rx ||
	    h->axis[4][slot] != lt || h->stamp_ns[slot] != stamp) {
		printf("%s, slot %u: pad %d buttons %X lx %d rx %d lt %d stamp %u, wanted %d %X %d %d %d %u\n", what, slot,
		       (int)(s >> 32), (uint32_t)s, h->axis[0][slot], h->axis[2][slot], h->axis[4][slot],
		       (unsigned)h->stamp_ns[slot], on, buttons, lx, rx, lt, (unsigned)stamp);
		failed = 1;
	}
}

int main(void)
{
	want("no pad", 0, 0, 0, 0, 0, 0, 0);
	/* the only pad is not number 1 */
	pad[2].on = 1;
	pad[2].buttons = 0x10;
	pad[2].axis[0] = -30000;
	pad[2].stamp = 700;
	want("the third alone", 0, ONE, ONE ? 0x10 : 0, ONE ? -30000 : 0, 0, 0, ONE ? 700 : 0);
	want("the third alone", 2, 1, 0x10, -30000, 0, 0, 700);
	/* a worn pad lies there as number 1: nothing pressed, its stick a little off, its trigger too */
	pad[0].on = 1;
	pad[0].axis[0] = 900;
	pad[0].axis[4] = 50;
	pad[0].stamp = 100;
	want("a pad at rest before it", 0, 1, ONE ? 0x10 : 0, ONE ? -30000 : 900, 0, 50, ONE ? 700 : 100);
	/* both are held: the buttons together, the first moved stick, the trigger pressed further */
	pad[0].buttons = 0x1;
	pad[0].axis[0] = 20000;
	pad[2].axis[2] = 25000;
	pad[2].axis[4] = 9000;
	want("both held", 0, 1, ONE ? 0x11 : 0x1, 20000, ONE ? 25000 : 0, ONE ? 9000 : 50, ONE ? 700 : 100);
	/* the other slots stay what they are, and with the devices off nobody presses anything */
	want("the second", 1, 0, 0, 0, 0, 0, 0);
	CTIL_N(host_hid_devices)(0);
	want("devices off", 0, 1, 0, 0, 0, 0, 0);
	printf("%s: %s\n", ONE ? "one player" : "several players", failed ? "FAIL" : "PASS");
	return failed;
}
