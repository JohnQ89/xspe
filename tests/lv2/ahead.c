/* ahead.c - the PS3's sound in a build with no wait (XSPE_AUDIO_PACE=free), given in blocks by a machine that runs ahead
 * of the port: what the ring has no room for is dropped, and nothing that is still to be played is written over. The
 * port is played here (fakeport.h).
 * SPDX-License-Identifier: GPL-3.0-or-later */
#define CTIL_AUDIO_PACE_FREE
#include "fakeport.h"

#define BLOCK 0x02000000u /* a guest address: 256 stereo frames of floats */

/* a period whose samples are all VALUE */
static void period(int32_t value)
{
	float x = (float)value / 32768.0f;
	uint32_t i, u;
	memcpy(&u, &x, sizeof u);
	for (i = 0; i < 512; i++)
		CTIL_N(host_mem_write32)(BLOCK + 4 * i, u);
	CTIL_N(host_audio_block)(0, BLOCK, 2, 0x3F800000u);
	CTIL_N(host_audio_period)(0);
}

void CTIL_N(main)(void)
{
	int32_t k;
	uint64_t r;
	/* the system stands at its block 0, so the ring is 2 to 9: twenty periods, more than the whole circle */
	for (k = 1; k <= 20; k++)
		period(k);
	for (k = 1; k <= 8; k++)
		CHECK(at((uint32_t)k + 1) == k, at((uint32_t)k + 1));
	CHECK(at(0) == 0 && at(1) == 0 && at(10) == 0 && at(15) == 0, at(10));
	CHECK(dropped == 12, dropped);
	/* it moves to 4: two are played, two more fit, each its own samples and nothing of those dropped */
	index = 4;
	r = CTIL_N(host_audio_played)();
	CHECK(r == 2 * 256, r);
	for (k = 21; k <= 23; k++)
		period(k);
	CHECK(at(10) == 21 && at(11) == 22 && at(12) == 0, at(10));
	CHECK(at(4) == 3 && at(9) == 8, at(4));
	CHECK(dropped == 13, dropped);
	check_end("ahead");
}
