/* audlv2.h - HOST-AUDIO-STORE on a PS3 (src/lib/audout.lisp, XSPE_AUDIO_HOST=lv2_audio): the mixer's frame into the
 * block of cellAudio's port that audlv2.c began, two floats of -1 to 1, inline in the kit's C.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#ifndef CTIL_AUDLV2_H
#define CTIL_AUDLV2_H

#include <stdint.h>

#include "ctilrt.h"

/* the block being filled (never NULL: audlv2.c's own where the port has none for it) */
extern float *CTIL_N(lv2_block);

void CTIL_N(host_audio_begin)(uint32_t at, uint32_t frames);
static inline void CTIL_N(host_audio_store)(uint32_t i, int32_t l, int32_t r)
{
	float *p = CTIL_N(lv2_block) + 2u * i;
	p[0] = (float)l * (1.0f / 32768.0f);
	p[1] = (float)r * (1.0f / 32768.0f);
}

#endif
