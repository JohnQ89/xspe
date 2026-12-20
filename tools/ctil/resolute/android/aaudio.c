/* aaudio.c - the android audio host (XSPE_AUDIO_HOST=aaudio, an app from Android 8.0, API 26): the audio state's ring
 * played by an AAudio stream [AAUDIO] (docs/android.md, "Audio").
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * The stream: output, 2 channels of PCM_I16 at the ring's rate, PERFORMANCE_MODE_LOW_LATENCY and SHARING_MODE_EXCLUSIVE.
 * From Android 8.1 (API 27) AAudio takes its MMAP path for such a stream where the audio HAL has it: the stream's
 * buffer is the DSP's own, mapped into this process, with no mixer and no interrupt of AudioFlinger between (the
 * MMAP NOIRQ mode) [AAUDIO]. An exclusive stream granted is that path; a shared one goes through AudioFlinger's
 * fast mixer, and describe says which. Its buffer is set to two bursts, the least that does not glitch [AAUDIO].
 *
 * The copies: the ring is read where it is by the stream's data callback, and its frames written once into the
 * buffer the callback is given (the MMAP buffer itself on that path). AAudio's public API gives no address of the
 * MMAP buffer, so this one write is the least there is; the mixer's store into the period the callback asks for is
 * the pcmhost branch's store mode (docs/audio.md), not taken here yet.
 *
 * Pacing: the callback counts the bytes it took (played); a full ring waits on a futex the callback wakes, with a
 * period's time as its limit, so the writer runs again within one callback of room. An underrun (fewer frames than
 * AAudio asked) is silence and counted.
 *
 * Built only with XSPE_AUDIO_HOST=aaudio (CTIL_AUDIO_AAUDIO); links libaaudio.
 */
#define _GNU_SOURCE
#include "aaudio.h"

#include <aaudio/AAudio.h>
#include <errno.h>
#include <linux/futex.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/syscall.h>
#include <time.h>
#include <unistd.h>

#define STREAM(o) ((AAudioStream *)(o)->stream)

static uint64_t aao_now_us(void)
{
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (uint64_t)ts.tv_sec * 1000000u + (uint64_t)ts.tv_nsec / 1000u;
}

/* the futex word the callback bumps when it took bytes: its low 32 bits of played */
static uint32_t *aao_word(struct aao_out *o)
{
	return (uint32_t *)&o->played;  /* little-endian: the low half of the count */
}

/* AAudio's callback thread: no lock, no allocation; one futex wake when the writer waits */
static aaudio_data_callback_result_t aao_data(AAudioStream *s, void *u, void *data, int32_t n)
{
	struct aao_out *o = u;
	uint64_t c, p, have;
	uint32_t take, at, first;
	uint8_t *out = data;
	(void)s;
	c = atomic_load_explicit(&o->committed, memory_order_acquire);
	p = atomic_load_explicit(&o->played, memory_order_relaxed);
	have = o->ring ? (c - p) / o->bpf : 0;
	take = have < (uint64_t)n ? (uint32_t)have : (uint32_t)n;
	at = o->bytes ? (uint32_t)(p % o->bytes) : 0;
	first = take * o->bpf;
	if (first > o->bytes - at)
		first = o->bytes - at;
	if (take) {
		memcpy(out, o->ring + at, first);
		memcpy(out + first, o->ring, take * o->bpf - first);
	}
	if (take < (uint32_t)n) {
		memset(out + take * o->bpf, 0, (size_t)((uint32_t)n - take) * o->bpf);
		if (o->started)
			atomic_fetch_add_explicit(&o->underruns, 1, memory_order_relaxed);
	}
	if (take) {
		atomic_store_explicit(&o->played, p + (uint64_t)take * o->bpf, memory_order_release);
		syscall(__NR_futex, aao_word(o), FUTEX_WAKE_PRIVATE, 1, NULL, NULL, 0);
	}
	return AAUDIO_CALLBACK_RESULT_CONTINUE;
}

static void aao_error(AAudioStream *s, void *u, aaudio_result_t e)
{
	struct aao_out *o = u;
	(void)s, (void)e;
	atomic_store(&o->lost, 1);
	syscall(__NR_futex, aao_word(o), FUTEX_WAKE_PRIVATE, 1, NULL, NULL, 0);
}

static int aao_fail(struct aao_out *o, const char *what, aaudio_result_t r)
{
	snprintf(o->why, sizeof o->why, "%s: %s", what, AAudio_convertResultToText(r));
	return -1;
}

/* the stream at RATE -> 0, or -1 with O->why */
static int aao_stream(struct aao_out *o, unsigned rate)
{
	AAudioStreamBuilder *b;
	AAudioStream *s;
	aaudio_result_t r;
	if ((r = AAudio_createStreamBuilder(&b)) != AAUDIO_OK)
		return aao_fail(o, "AAudio_createStreamBuilder", r);
	AAudioStreamBuilder_setDirection(b, AAUDIO_DIRECTION_OUTPUT);
	AAudioStreamBuilder_setFormat(b, AAUDIO_FORMAT_PCM_I16);
	AAudioStreamBuilder_setChannelCount(b, 2);
	AAudioStreamBuilder_setSampleRate(b, (int32_t)rate);
	AAudioStreamBuilder_setPerformanceMode(b, AAUDIO_PERFORMANCE_MODE_LOW_LATENCY);
	AAudioStreamBuilder_setSharingMode(b, AAUDIO_SHARING_MODE_EXCLUSIVE);
	AAudioStreamBuilder_setDataCallback(b, aao_data, o);
	AAudioStreamBuilder_setErrorCallback(b, aao_error, o);
	r = AAudioStreamBuilder_openStream(b, &s);
	AAudioStreamBuilder_delete(b);
	if (r != AAUDIO_OK)
		return aao_fail(o, "AAudioStreamBuilder_openStream", r);
	if (AAudioStream_getFormat(s) != AAUDIO_FORMAT_PCM_I16 || AAudioStream_getChannelCount(s) != 2) {
		snprintf(o->why, sizeof o->why, "the stream granted format %d with %d channels, not 16-bit stereo",
			 (int)AAudioStream_getFormat(s), (int)AAudioStream_getChannelCount(s));
		AAudioStream_close(s);
		return -1;
	}
	o->stream = s;
	o->rate = (unsigned)AAudioStream_getSampleRate(s);
	o->burst = (unsigned)AAudioStream_getFramesPerBurst(s);
	o->exclusive = AAudioStream_getSharingMode(s) == AAUDIO_SHARING_MODE_EXCLUSIVE;
	o->low_latency = AAudioStream_getPerformanceMode(s) == AAUDIO_PERFORMANCE_MODE_LOW_LATENCY;
	/* two bursts: the least that holds a burst while the next is written */
	r = AAudioStream_setBufferSizeInFrames(s, (int32_t)(2 * o->burst));
	o->buffer = r > 0 ? (unsigned)r : (unsigned)AAudioStream_getBufferSizeInFrames(s);
	return 0;
}

int aao_open(struct aao_out *o, const char *dev, unsigned fmt, unsigned rate, unsigned period, unsigned periods)
{
	(void)dev, (void)fmt;   /* AAudio's device is the route's; the ring is s16le, as AAudio's PCM_I16 */
	memset(o, 0, sizeof *o);
	o->fmt = AAO_FMT_S16LE;
	o->bpf = 4;
	o->channels = 2;
	if (aao_stream(o, rate ? rate : 48000) != 0)
		return -1;
	/* the ring's period: the stream's burst where it says one, else the period asked.
	   Low-latency Android bursts can be tiny (e.g. 192 frames = 4 ms), so ensure at least ~64 ms
	   of ring buffer to absorb shader-compile / frame-time jitter without underruns. */
	{
		unsigned pf = o->burst ? o->burst : period;
		unsigned min_frags = pf ? ((o->rate * 64u / 1000u) + pf - 1u) / pf : 2u;
		if (min_frags < 2u)
			min_frags = 2u;
		o->frag = pf * o->bpf;
		o->frags = periods < min_frags ? min_frags : periods;
		o->bytes = o->frag * o->frags;
	}
	return 0;
}

int aao_set_rate(struct aao_out *o, unsigned rate)
{
	unsigned frag = o->frag;
	if (rate == o->rate)
		return 0;
	AAudioStream_close(STREAM(o));
	o->stream = NULL;
	if (aao_stream(o, rate) != 0)
		return -1;
	o->frag = (o->burst ? o->burst : frag / o->bpf) * o->bpf;
	o->bytes = o->frag * o->frags;
	return o->frag != frag || o->rate != rate;
}

int aao_map(struct aao_out *o, void *at)
{
	if (!at) {
		o->own = calloc(1, o->bytes);
		if (!o->own) {
			snprintf(o->why, sizeof o->why, "no memory for the ring");
			return -1;
		}
		at = o->own;
	}
	o->ring = at;
	o->mapped = 1;
	return 0;
}

int aao_remap(struct aao_out *o, void *at)
{
	(void)o, (void)at;   /* the ring is guest memory, read where it is */
	return 0;
}

int aao_start(struct aao_out *o)
{
	aaudio_result_t r;
	if (!o->started && o->stream && o->ring && (r = AAudioStream_requestStart(STREAM(o))) != AAUDIO_OK)
		return aao_fail(o, "AAudioStream_requestStart", r);
	o->started = 1;
	return 0;
}

uint64_t aao_taken(struct aao_out *o, uint64_t committed)
{
	int64_t ring = (int64_t)o->bytes, w = (int64_t)committed, at;
	uint64_t played;
	if (!o->stream || !o->ring)
		return committed;
	played = atomic_load_explicit(&o->played, memory_order_acquire);
	at = (int64_t)played + o->shift;
	/* the writer's count moved without the host (a state load): whole rings, the callback's count kept */
	if (at > w)
		o->shift -= (at - w + ring - 1) / ring * ring;
	else if (at < w - ring)
		o->shift += (w - ring - at + ring - 1) / ring * ring;
	if (w - o->shift > (int64_t)played)
		atomic_store_explicit(&o->committed, (uint64_t)(w - o->shift), memory_order_release);
	if (atomic_load(&o->lost) && !o->stalled) {
		o->stalled = 1;
		snprintf(o->why, sizeof o->why, "the stream's device went away (the error callback)");
	}
	at = (int64_t)atomic_load_explicit(&o->played, memory_order_acquire) + o->shift;
	return at < 0 ? 0 : (uint64_t)at;
}

uint64_t aao_wait(struct aao_out *o, uint64_t want, uint64_t committed, unsigned timeout_ms)
{
	uint64_t at, last, since = aao_now_us();
	if (!o->stream || !o->ring)
		return committed;
	if (!o->started)
		aao_start(o);
	at = last = aao_taken(o, committed);
	while (at < want && !o->stalled) {
		/* asleep until the callback takes bytes, a period's time at most */
		uint32_t seen = *(volatile uint32_t *)aao_word(o);
		uint64_t us = (uint64_t)o->frag / o->bpf * 1000000u / o->rate;
		struct timespec ts = { (time_t)(us / 1000000u), (long)(us % 1000000u) * 1000 };
		at = aao_taken(o, committed);
		if (at >= want)
			break;
		syscall(__NR_futex, aao_word(o), FUTEX_WAIT_PRIVATE, seen, &ts, NULL, 0);
		at = aao_taken(o, committed);
		if (at != last) {
			last = at;
			since = aao_now_us();
		} else if ((aao_now_us() - since) / 1000u > timeout_ms) {
			o->stalled = 1;
			snprintf(o->why, sizeof o->why, "the stream took nothing for %u ms", timeout_ms);
		}
	}
	return o->stalled ? committed : at;
}

int aao_write(struct aao_out *o, const void *p, size_t n)
{
	const uint8_t *b = p;
	uint64_t c;
	if (!o->ring && aao_map(o, NULL) != 0)
		return -1;
	c = atomic_load_explicit(&o->committed, memory_order_relaxed);
	while (n > 0 && !o->stalled) {
		uint64_t played = atomic_load_explicit(&o->played, memory_order_acquire);
		size_t at = (size_t)(c % o->bytes), room = o->bytes - (size_t)(c - played);
		if (!room) {
			if (!o->started && aao_start(o) != 0)
				return -1;
			aao_wait(o, played + o->frag, c, 4000);
			continue;
		}
		if (room > o->bytes - at)
			room = o->bytes - at;
		if (room > n)
			room = n;
		memcpy(o->own + at, b, room);
		c += room;
		atomic_store_explicit(&o->committed, c, memory_order_release);
		b += room;
		n -= room;
	}
	return o->stalled ? -1 : 0;
}

int aao_delay(struct aao_out *o)
{
	int64_t pos = 0, ns = 0;
	if (!o->stream || AAudioStream_getTimestamp(STREAM(o), CLOCK_MONOTONIC, &pos, &ns) != AAUDIO_OK)
		return -1;
	/* the frames written into the stream less the frames the device has presented */
	pos = AAudioStream_getFramesWritten(STREAM(o)) - pos;
	return pos < 0 ? 0 : (int)(pos * (int64_t)o->bpf);
}

int aao_driver_underruns(struct aao_out *o)
{
	return o->stream ? (int)AAudioStream_getXRunCount(STREAM(o)) : -1;
}

void aao_describe(const struct aao_out *o, char *s, size_t n)
{
	snprintf(s, n, "an AAudio stream: s16le stereo at %u Hz, %s (%s), bursts of %u frames, a buffer of %u frames "
		 "(%.2f ms), the ring %u periods (%.1f ms), read in place by the data callback (one write into the "
		 "stream's buffer)", o->rate, o->exclusive ? "exclusive: the MMAP path" : "shared: AudioFlinger's mixer",
		 o->low_latency ? "low latency" : "not low latency", o->burst, o->buffer,
		 1000.0 * o->buffer / (o->rate ? o->rate : 1), o->frags,
		 1000.0 * (double)(o->bytes / o->bpf) / (o->rate ? o->rate : 1));
}

void aao_close(struct aao_out *o)
{
	if (o->stream) {
		AAudioStream_requestStop(STREAM(o));
		AAudioStream_close(STREAM(o));
	}
	o->stream = NULL;
	free(o->own);
	o->own = NULL;
	o->ring = NULL;
	o->mapped = 0;
}
