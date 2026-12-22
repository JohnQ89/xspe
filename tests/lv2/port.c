/* port.c - the PS3's sound (tools/ctil/resolute/lv2/audlv2.c) against a port played here: refused, not as asked for,
 * moving by hand, looked at after more than a turn, and standing still for good, which must not hold the run. The
 * back end is included after the functions here that stand for cellAudio's.
 * SPDX-License-Identifier: GPL-3.0-or-later */
#include "check.h"

static float memory[16 * 512];
static uint64_t index;
static int32_t init_answer;
static uint32_t blocks_given = 16, started;

static int32_t cellAudioInit(void) { return init_answer; }

static int32_t cellAudioPortOpen(uint32_t param, uint32_t port)
{
	const uint64_t *w = (const uint64_t *)(uintptr_t)param;
	const float *level = (const float *)(uintptr_t)(param + 24);
	CHECK(w[0] == 2 && w[1] == 16 && w[2] == 0x1000, w[1]);
	CHECK(*level == 1.0f, 0);
	*(uint32_t *)(uintptr_t)port = 5;
	return 0;
}

static int32_t cellAudioGetPortConfig(uint32_t port, uint32_t config)
{
	uint32_t *w = (uint32_t *)(uintptr_t)config;
	CHECK(port == 5, port);
	memset(w, 0, 32);
	w[0] = (uint32_t)(uintptr_t)&index;
	w[3] = 2;
	w[5] = blocks_given;
	w[7] = (uint32_t)(uintptr_t)memory;
	return 0;
}

static int32_t cellAudioPortStart(uint32_t port)
{
	CHECK(port == 5, port);
	started++;
	return 0;
}

#include "../../tools/ctil/resolute/lv2/audlv2.c"

/* a period of VALUE -> the frames given back */
static uint64_t give(int32_t value)
{
	uint32_t i;
	CTIL_N(host_audio_begin)(0, 256);
	for (i = 0; i < 256; i++)
		CTIL_N(host_audio_store)(i, value, value);
	return CTIL_N(host_audio_commit)(0, 256, 0);
}

static int32_t at(uint32_t k) { return (int32_t)(memory[(k % 16) * 512] * 32768.0f); }

void CTIL_N(main)(void)
{
	uint64_t r, start;
	uint32_t i;
	init_answer = (int32_t)0x80310702;
	CHECK(CTIL_N(host_audio_open)(0, 48000) == 0, 1);
	init_answer = 0;
	blocks_given = 8;
	CHECK(CTIL_N(host_audio_open)(0, 48000) == 0, 1);
	CHECK(started == 0, started);
	blocks_given = 16;
	index = 14;
	CHECK(CTIL_N(host_audio_open)(0, 48000) == 1, 0);
	/* the system is at 14: the first periods go to 0, 1 ..., none given back, eight of them the ring */
	for (i = 0; i < 8; i++) {
		r = give(100 + (int32_t)i);
		CHECK(r == 0, r);
		CHECK(at(i) == 100 + (int32_t)i, at(i));
	}
	index = 0;
	r = CTIL_N(host_audio_played)();
	CHECK(r == 0, r);       /* it is playing the first */
	index = 3;
	r = CTIL_N(host_audio_played)();
	CHECK(r == 3 * 256, r);
	CHECK(at(2) == 0 && at(3) == 103, at(2)); /* what is played is cleared, what is being played is not */
	r = give(108);
	CHECK(r == 3 * 256 && at(8) == 108, at(8));
	/* 100 ms with no look: a turn and near three blocks more, which the address shows as three */
	start = lv2_usec();
	while (lv2_usec() - start < 100000)
		LV2_SC(sys_timer_usleep, 1000);
	index = 6;
	r = CTIL_N(host_audio_played)();
	CHECK(r == 9 * 256, r);
	/* late: on, two blocks further */
	r = give(200);
	CHECK(r == 9 * 256 && at(8) == 200, at(8));
	/* it stands still for good: the wait ends, and everything counts as given back */
	start = lv2_usec();
	r = CTIL_N(host_audio_wait)(10 * 256);
	CHECK(r == 10 * 256, r);
	CHECK(lv2_usec() - start < 400000, lv2_usec() - start);
	CHECK(CTIL_N(host_audio_info)(6) == 0, 1);
	r = give(300);
	CHECK(r == 11 * 256, r);
	check_end("port");
}
