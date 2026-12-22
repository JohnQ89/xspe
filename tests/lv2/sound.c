/* sound.c - the PS3's sound (tools/ctil/resolute/lv2/audlv2.c), driven as the mixer drives it (src/lib/audout.lisp):
 * 40 periods at the port's pace, 300 ms with nothing given, which is more than three turns of the port's circle, then
 * 10 periods more. A frame's left sample is its number from 1 on, its right one the same below zero, so what the
 * console played says what was lost, played twice or cut (sound.cmake).
 * SPDX-License-Identifier: GPL-3.0-or-later */
#include "check.h"
#include "lv2sc.h"

static uint32_t ring, period;
static uint64_t committed, given;
static int32_t sample;

static void periods(uint32_t n)
{
	while (n--) {
		uint32_t i;
		if (committed + period > given + ring)
			given = CTIL_N(host_audio_wait)(committed + period - ring);
		CHECK(committed + period <= given + ring, given);
		CTIL_N(host_audio_begin)((uint32_t)(committed % ring), period);
		for (i = 0; i < period; i++) {
			sample++;
			CTIL_N(host_audio_store)(i, sample, -sample);
		}
		committed += period;
		given = CTIL_N(host_audio_commit)(0, period, committed);
		CHECK(given <= committed, given);
	}
}

void CTIL_N(main)(void)
{
	uint64_t start, usec;
	ring = CTIL_N(host_audio_info)(1);
	period = CTIL_N(host_audio_info)(2);
	CHECK(period == 256 && ring == 2048, ring);
	CHECK(CTIL_N(host_audio_info)(0) == 48000, 0);
	CHECK(CTIL_N(host_audio_info)(6) == 0, 1);
	CHECK(CTIL_N(host_audio_open)(0, 48000) == 1, 0);
	CHECK(CTIL_N(host_audio_open)(0, 48000) == 1, 0);
	CHECK(CTIL_N(host_audio_info)(6) == 1, 0);
	start = lv2_usec();
	periods(40);
	/* the port sets the pace: 40 periods less the ring's 8, of 5333 us each */
	usec = lv2_usec() - start;
	CHECK(usec > 160000 && usec < 200000, usec);
	given = CTIL_N(host_audio_wait)(committed);
	CHECK(given == committed, given);
	LV2_SC(sys_timer_usleep, 300000);
	given = CTIL_N(host_audio_played)();
	CHECK(given == committed, given);
	periods(10);
	given = CTIL_N(host_audio_wait)(committed);
	CHECK(given == committed, given);
	LV2_SC(sys_timer_usleep, 20000);
	check_end("sound");
}
