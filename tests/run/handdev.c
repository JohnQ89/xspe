/* handdev.c - an input back end for run_hand: a hand on every device of the host, never twice the same.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * Linked as a kit links its own (CTIL_INPUT_EXTERN, tools/ctil/resolute/hid/hid.h). Each answer comes from the
 * host's clock and the process, as a person's typing falls on other moments of each run: buttons and sticks, a
 * second gamepad plugged in and out, keys down, key events, a pointer.
 */
#include <stdint.h>
#include <time.h>
#include <unistd.h>

#include "../../tools/ctil/resolute/hid/hid.h"

static unsigned char down[CTIL_HID_KEYS];

static uint32_t chance(void)
{
	static uint64_t x;
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	x = (x ^ (uint64_t)ts.tv_nsec ^ (uint64_t)getpid() << 32) * 0x9E3779B97F4A7C15u;
	x ^= x >> 29;
	return (uint32_t)(x >> 16);
}

void CTIL_N(hidb_pump)(void)
{
	down[4 + chance() % 100] ^= 1;
}

int CTIL_N(hidb_pad)(uint32_t slot, uint32_t *buttons, int16_t axis[6])
{
	int i;
	*buttons = chance() & 0xFFFF;
	for (i = 0; i < 6; i++)
		axis[i] = (int16_t)(chance() & 0x7FFF);
	return slot == 0 || (slot == 1 && chance() & 1) ? 0 : -1;
}

const unsigned char *CTIL_N(hidb_keys)(void)
{
	return down;
}

int CTIL_N(hidb_key_event)(uint32_t *event)
{
	*event = 1u << 16 | (4 + chance() % 100);
	return chance() & 1 ? 0 : -1;
}

int CTIL_N(hidb_pointer)(uint32_t panel, uint32_t *x, uint32_t *y)
{
	(void)panel;
	*x = chance() & 0xFFFF;
	*y = chance() & 0xFFFF;
	return chance() & 1 ? 0 : -1;
}

uint64_t CTIL_N(hidb_now)(void)
{
	return CTIL_N(hid_clock_ns)();
}

uint64_t CTIL_N(hidb_stamp)(uint32_t slot)
{
	(void)slot;
	return CTIL_N(hid_clock_ns)();
}
