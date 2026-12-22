/* blocks.c - the PS3's sound (tools/ctil/resolute/lv2/audlv2.c), driven as the machines drive it that give their sound
 * in blocks (src/lib/hosts.lisp, host-audio-block): two ports in each period, a stereo one and one of one channel at
 * half its level, whose sum is a ramp on the left and nothing on the right; a period with no block; one that is too
 * loud on both sides. What the console played is held to a hash (core.cmake).
 * SPDX-License-Identifier: GPL-3.0-or-later */
#include "check.h"

#define STEREO 0x02000000u /* guest addresses: 256 frames of floats each */
#define MONO 0x02001000u

static uint32_t bits(float f)
{
	uint32_t u;
	memcpy(&u, &f, sizeof u);
	return u;
}

void CTIL_N(main)(void)
{
	uint32_t p, i, n = 0;
	uint64_t start, usec;
	start = lv2_usec();
	for (p = 0; p < 40; p++) {
		for (i = 0; i < 256; i++) {
			float x = (float)++n / 32768.0f;
			CTIL_N(host_mem_write32)(STEREO + 8 * i, bits(x));
			CTIL_N(host_mem_write32)(STEREO + 8 * i + 4, bits(-x));
			CTIL_N(host_mem_write32)(MONO + 4 * i, bits(2 * x));
		}
		CTIL_N(host_audio_block)(0, STEREO, 2, bits(1.0f));
		CTIL_N(host_audio_block)(1, MONO, 1, bits(0.5f));
		CTIL_N(host_audio_period)(p);
	}
	/* the port sets the pace: 40 periods less the ring's 8, of 5333 us each */
	usec = lv2_usec() - start;
	CHECK(usec > 160000 && usec < 200000, usec);
	CTIL_N(host_audio_period)(p++);
	for (i = 0; i < 256; i++) {
		CTIL_N(host_mem_write32)(STEREO + 8 * i, bits(3.0f));
		CTIL_N(host_mem_write32)(STEREO + 8 * i + 4, bits(-3.0f));
	}
	CTIL_N(host_audio_block)(0, STEREO, 2, bits(1.0f));
	CTIL_N(host_audio_period)(p++);
	CTIL_N(host_audio_wait)(p * 256u);
	CHECK(CTIL_N(host_audio_played)() == p * 256u, p);
	CTIL_N(host_sleep_usec)(20000);
	check_end("blocks");
}
