/* tinyalsa.c - the unix resolute's raw ALSA audio device (XSPE_AUDIO_HOST=tinyalsa: rooted Android, and Linux without
 * alsa-lib): a hw PCM through the kernel's ioctls alone, as tinyalsa does it [TINYALSA] [LINUX-ASOUND-H]
 * (docs/audio.md, "Hosts"; docs/android.md, "Audio").
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * The PCM is /dev/snd/pcmC<card>D<device>p (KIT_AUDIO_DEV: that path, or hw:<card>,<device>; default card 0, device
 * 0). Its hardware parameters: mmap'd interleaved access, the ring's format, 2 channels, the rate, a period near the
 * ring's (HW_REFINE, then the least the PCM takes at or above it) and the periods asked; where the PCM says it can
 * (SNDRV_PCM_INFO_NO_PERIOD_WAKEUP), no interrupt a period (tinyalsa's PCM_NOIRQ): the device runs on its DMA, and
 * the position is read when the writer asks for it, not woken each period.
 *
 * The copies: none. The PCM's buffer (SNDRV_PCM_MMAP_OFFSET_DATA of its descriptor) is mapped over the ring's pages
 * in guest memory (MAP_SHARED | MAP_FIXED), as alsa.c and oss.c map theirs: the mixer writes the DMA buffer, and a
 * period committed is the application pointer moved, a store into the mapped control page. Where the buffer is not
 * whole pages, it is mapped elsewhere and each period copied in once.
 *
 * The position: the status and control pages mapped (SNDRV_PCM_MMAP_OFFSET_STATUS, _CONTROL); a look is one HWSYNC
 * ioctl (the DMA's place now, not the last interrupt's) and a load. Where the kernel does not map them (a 32-bit
 * process on a 64-bit kernel, some architectures), SYNC_PTR does both in one ioctl.
 *
 * Blocking: a full ring waits. With interrupts, in poll() for a period free; with NOIRQ, asleep for the frames still
 * to go (a period at most). An xrun (the machine slower than the device: the state XRUN) is PREPARE, and START again
 * with the frames the writer still has; the pointers keep their place in the buffer, so the ring stays aligned.
 *
 * Built only with XSPE_AUDIO_HOST=tinyalsa (CTIL_AUDIO_TINYALSA).
 */
#define _GNU_SOURCE
#include "tinyalsa.h"

#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>

#if defined(__has_include)
#if __has_include(<sound/asound.h>)
#define TNA_HAVE_ASOUND_H 1
#endif
#endif
#ifdef TNA_HAVE_ASOUND_H
#include <sound/asound.h>
#else
#include "tnauapi.h"  /* an NDK before r16: no uapi sound headers */
#endif

static const unsigned tna_pfmt[4] = { SNDRV_PCM_FORMAT_S16_LE, SNDRV_PCM_FORMAT_S16_BE, SNDRV_PCM_FORMAT_S8,
				      SNDRV_PCM_FORMAT_U8 };
static const char *const tna_fmt_name[4] = { "s16le", "s16be", "s8", "u8" };

#define ST(o) ((volatile struct snd_pcm_mmap_status *)(o)->status)
#define CT(o) ((volatile struct snd_pcm_mmap_control *)(o)->control)
#define SY(o) ((struct snd_pcm_sync_ptr *)(o)->sync)

static int tna_fail(struct tna_out *o, const char *what)
{
	snprintf(o->why, sizeof o->why, "%s: %s", what, strerror(errno));
	return -1;
}

static uint64_t tna_now_us(void)
{
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (uint64_t)ts.tv_sec * 1000000u + (uint64_t)ts.tv_nsec / 1000u;
}

/* ---- the hardware parameters' masks and intervals (asound.h's layout, as alsa-lib's pcm_params) ---- */

static struct snd_mask *tna_mask(struct snd_pcm_hw_params *p, int n)
{
	return &p->masks[n - SNDRV_PCM_HW_PARAM_FIRST_MASK];
}

static struct snd_interval *tna_iv(struct snd_pcm_hw_params *p, int n)
{
	return &p->intervals[n - SNDRV_PCM_HW_PARAM_FIRST_INTERVAL];
}

static void tna_any(struct snd_pcm_hw_params *p)
{
	int n;
	memset(p, 0, sizeof *p);
	for (n = SNDRV_PCM_HW_PARAM_FIRST_MASK; n <= SNDRV_PCM_HW_PARAM_LAST_MASK; n++)
		memset(tna_mask(p, n)->bits, 0xff, sizeof tna_mask(p, n)->bits);
	for (n = SNDRV_PCM_HW_PARAM_FIRST_INTERVAL; n <= SNDRV_PCM_HW_PARAM_LAST_INTERVAL; n++) {
		tna_iv(p, n)->min = 0;
		tna_iv(p, n)->max = ~0u;
	}
	p->rmask = ~0u;
	p->info = ~0u;
}

static void tna_set_mask(struct snd_pcm_hw_params *p, int n, unsigned bit)
{
	struct snd_mask *m = tna_mask(p, n);
	memset(m->bits, 0, sizeof m->bits);
	m->bits[bit >> 5] = 1u << (bit & 31);
}

static void tna_set_iv(struct snd_pcm_hw_params *p, int n, unsigned lo, unsigned hi)
{
	struct snd_interval *i = tna_iv(p, n);
	/* openmin, openmax, integer and empty are the first four bits of the third word: integer alone is set. Not by
	   their names, as xcc lowers no bit-field yet */
	const unsigned one = 1, lsb_first = *(const unsigned char *)&one, flags = lsb_first ? 1u << 2 : 1u << 29;
	i->min = lo;
	i->max = hi;
	memcpy((char *)i + 2 * sizeof(unsigned), &flags, sizeof flags);
}

/* the PCM's parameters: FMT, RATE, a period near PERIOD frames, PERIODS -> 0, or -1 with O->why */
static int tna_params(struct tna_out *o, unsigned fmt, unsigned rate, unsigned period, unsigned periods)
{
	struct snd_pcm_hw_params p;
	struct snd_pcm_sw_params sw;
	unsigned long b;
	long page = sysconf(_SC_PAGESIZE);
	tna_any(&p);
	tna_set_mask(&p, SNDRV_PCM_HW_PARAM_ACCESS, SNDRV_PCM_ACCESS_MMAP_INTERLEAVED);
	tna_set_mask(&p, SNDRV_PCM_HW_PARAM_FORMAT, tna_pfmt[fmt]);
	tna_set_mask(&p, SNDRV_PCM_HW_PARAM_SUBFORMAT, SNDRV_PCM_SUBFORMAT_STD);
	tna_set_iv(&p, SNDRV_PCM_HW_PARAM_CHANNELS, 2, 2);
	tna_set_iv(&p, SNDRV_PCM_HW_PARAM_RATE, rate, rate);
	tna_set_iv(&p, SNDRV_PCM_HW_PARAM_PERIOD_SIZE, period, ~0u);
	tna_set_iv(&p, SNDRV_PCM_HW_PARAM_PERIODS, periods, ~0u);
	if (ioctl(o->fd, SNDRV_PCM_IOCTL_HW_REFINE, &p) < 0)
		return tna_fail(o, "HW_REFINE (the format, 2 channels, the rate, mmap'd interleaved access)");
	/* the least period and count at or above those asked */
	tna_set_iv(&p, SNDRV_PCM_HW_PARAM_PERIOD_SIZE, tna_iv(&p, SNDRV_PCM_HW_PARAM_PERIOD_SIZE)->min,
		   tna_iv(&p, SNDRV_PCM_HW_PARAM_PERIOD_SIZE)->min);
	tna_set_iv(&p, SNDRV_PCM_HW_PARAM_PERIODS, tna_iv(&p, SNDRV_PCM_HW_PARAM_PERIODS)->min,
		   tna_iv(&p, SNDRV_PCM_HW_PARAM_PERIODS)->min);
	o->noirq = (p.info & SNDRV_PCM_INFO_NO_PERIOD_WAKEUP) != 0;
	if (o->noirq)
		p.flags |= SNDRV_PCM_HW_PARAMS_NO_PERIOD_WAKEUP;
	p.rmask = ~0u;
	if (ioctl(o->fd, SNDRV_PCM_IOCTL_HW_PARAMS, &p) < 0)
		return tna_fail(o, "HW_PARAMS");
	o->fmt = fmt;
	o->rate = tna_iv(&p, SNDRV_PCM_HW_PARAM_RATE)->min;
	o->period = tna_iv(&p, SNDRV_PCM_HW_PARAM_PERIOD_SIZE)->min;
	o->buffer = tna_iv(&p, SNDRV_PCM_HW_PARAM_BUFFER_SIZE)->min;
	o->channels = 2;
	o->bpf = (fmt >= TNA_FMT_S8 ? 1 : 2) * 2;
	if (!o->period || o->buffer < 2 * o->period || o->buffer % o->period) {
		snprintf(o->why, sizeof o->why, "the PCM granted a buffer of %lu frames for periods of %lu", o->buffer,
			 o->period);
		return -1;
	}
	o->frag = (unsigned)o->period * o->bpf;
	o->frags = (unsigned)(o->buffer / o->period);
	o->bytes = o->frag * o->frags;
	(void)page;
	/* the pointers' wrap: the buffer doubled while it stays below LONG_MAX's half, as the kernel's own */
	for (b = o->buffer; b * 2 <= (unsigned long)(~0ul >> 1) - o->buffer; b *= 2)
		;
	o->boundary = b;
	memset(&sw, 0, sizeof sw);
	sw.tstamp_mode = SNDRV_PCM_TSTAMP_NONE;
	sw.period_step = 1;
	sw.avail_min = o->period;
	sw.start_threshold = o->buffer;  /* started by START when the ring is full, as alsa.c's */
	sw.stop_threshold = o->buffer;   /* an xrun stops it: recovered, counted, never played stale */
	sw.boundary = o->boundary;
	if (ioctl(o->fd, SNDRV_PCM_IOCTL_SW_PARAMS, &sw) < 0)
		return tna_fail(o, "SW_PARAMS");
	if (ioctl(o->fd, SNDRV_PCM_IOCTL_PREPARE) < 0)
		return tna_fail(o, "PREPARE");
	return 0;
}

/* the status and control pages; SYNC_PTR's block where they are not mapped */
static int tna_pages(struct tna_out *o)
{
	long page = sysconf(_SC_PAGESIZE);
	void *s = mmap(NULL, (size_t)page, PROT_READ, MAP_SHARED, o->fd, SNDRV_PCM_MMAP_OFFSET_STATUS);
	void *c = s == MAP_FAILED ? MAP_FAILED
				 : mmap(NULL, (size_t)page, PROT_READ | PROT_WRITE, MAP_SHARED, o->fd,
					SNDRV_PCM_MMAP_OFFSET_CONTROL);
	if (s != MAP_FAILED && c != MAP_FAILED) {
		o->status = s;
		o->control = c;
		o->status_mapped = 1;
		return 0;
	}
	if (s != MAP_FAILED)
		munmap(s, (size_t)page);
	o->sync = calloc(1, sizeof(struct snd_pcm_sync_ptr));
	if (!o->sync) {
		snprintf(o->why, sizeof o->why, "no memory for SYNC_PTR's block");
		return -1;
	}
	return 0;
}

/* the device's place now: hw_ptr (wrapped at the boundary) and the state; the application pointer stored first */
static int tna_look(struct tna_out *o, unsigned long *hw)
{
	unsigned long appl = (unsigned long)(o->appl % o->boundary);
	if (o->status_mapped) {
		CT(o)->appl_ptr = appl;
		ioctl(o->fd, SNDRV_PCM_IOCTL_HWSYNC);
		*hw = ST(o)->hw_ptr;
		return ST(o)->state;
	}
	SY(o)->flags = SNDRV_PCM_SYNC_PTR_HWSYNC;
	SY(o)->c.control.appl_ptr = appl;
	SY(o)->c.control.avail_min = o->period;
	if (ioctl(o->fd, SNDRV_PCM_IOCTL_SYNC_PTR, SY(o)) < 0)
		return -1;
	*hw = SY(o)->s.status.hw_ptr;
	return SY(o)->s.status.state;
}

int tna_open(struct tna_out *o, const char *dev, unsigned fmt, unsigned rate, unsigned period, unsigned periods)
{
	unsigned card = 0, device = 0;
	int v = 0;
	memset(o, 0, sizeof *o);
	o->fd = -1;
	if (dev && *dev == '/')
		snprintf(o->path, sizeof o->path, "%s", dev);
	else {
		if (dev && *dev && sscanf(dev, "hw:%u,%u", &card, &device) < 1) {
			snprintf(o->why, sizeof o->why, "KIT_AUDIO_DEV=%s: a path, or hw:<card>,<device>", dev);
			return -1;
		}
		snprintf(o->path, sizeof o->path, "/dev/snd/pcmC%uD%up", card, device);
	}
	if (fmt > TNA_FMT_U8)
		fmt = TNA_FMT_S16LE;
	if ((o->fd = open(o->path, O_RDWR | O_CLOEXEC)) < 0)
		return tna_fail(o, o->path);
	if (ioctl(o->fd, SNDRV_PCM_IOCTL_PVERSION, &v) < 0 || v < SNDRV_PROTOCOL_VERSION(2, 0, 0)) {
		tna_fail(o, "PVERSION");
		goto fail;
	}
	if (tna_params(o, fmt, rate ? rate : 48000, period, periods < 2 ? 2 : periods) != 0 &&
	    /* a format the PCM refuses gives s16le, which the mixer then writes */
	    (fmt == TNA_FMT_S16LE || tna_params(o, TNA_FMT_S16LE, rate ? rate : 48000, period, periods < 2 ? 2 : periods) != 0))
		goto fail;
	if (tna_pages(o) != 0)
		goto fail;
	return 0;
fail: {
	char why[sizeof o->why];
	memcpy(why, o->why, sizeof why);
	tna_close(o);
	memcpy(o->why, why, sizeof why);
	return -1;
}
}

int tna_set_rate(struct tna_out *o, unsigned rate)
{
	unsigned frag = o->frag, frags = o->frags, was = o->rate;
	if (rate == o->rate)
		return 0;
	if (o->buf) {
		snprintf(o->why, sizeof o->why, "the rate after the buffer was mapped");
		return -1;
	}
	if (ioctl(o->fd, SNDRV_PCM_IOCTL_HW_FREE) < 0)
		return tna_fail(o, "HW_FREE");
	if (tna_params(o, o->fmt, rate, (unsigned)o->period, o->frags) != 0)
		return -1;
	return o->frag != frag || o->frags != frags || o->rate != was;
}

int tna_map(struct tna_out *o, void *at)
{
	long page = sysconf(_SC_PAGESIZE);
	uint8_t s = o->fmt == TNA_FMT_U8 ? 0x80 : 0;
	if (at && o->bytes % (unsigned)page == 0) {
		if (mmap(at, o->bytes, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_FIXED, o->fd,
			 SNDRV_PCM_MMAP_OFFSET_DATA) != MAP_FAILED) {
			o->buf = at;
			o->mapped = 1;
			memset(o->buf, s, o->bytes);
			return 0;
		}
		tna_fail(o, "mmap of the PCM's buffer over the ring");
		mmap(at, o->bytes, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0);
		return -1;
	}
	if (at)
		snprintf(o->why, sizeof o->why, "the PCM's buffer, %u bytes, is not whole pages", o->bytes);
	/* the buffer where the kernel puts it: written by tna_write (one copy) */
	o->buf = mmap(NULL, o->bytes, PROT_READ | PROT_WRITE, MAP_SHARED, o->fd, SNDRV_PCM_MMAP_OFFSET_DATA);
	if (o->buf == MAP_FAILED) {
		o->buf = NULL;
		return tna_fail(o, "mmap of the PCM's buffer");
	}
	memset(o->buf, s, o->bytes);
	return at ? -1 : 0;
}

int tna_remap(struct tna_out *o, void *at)
{
	if (!o->mapped)
		return 0;
	if (mmap(at, o->bytes, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_FIXED, o->fd, SNDRV_PCM_MMAP_OFFSET_DATA) ==
	    MAP_FAILED) {
		tna_fail(o, "mmap of the PCM's buffer after the state load");
		mmap(at, o->bytes, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0);
		o->mapped = 0;
		o->stalled = 1;
		return -1;
	}
	return 0;
}

int tna_start(struct tna_out *o)
{
	unsigned long hw;
	if (o->started)
		return 0;
	tna_look(o, &hw);
	o->last_hw = hw;
	if (ioctl(o->fd, SNDRV_PCM_IOCTL_START) < 0)
		return tna_fail(o, "START");
	o->started = 1;
	return 0;
}

/* an xrun: PREPARE (the pointers kept in the buffer's place), the frames the writer still has handed again, START */
static void tna_recover(struct tna_out *o, uint64_t want_appl)
{
	unsigned long hw;
	o->underruns++;
	ioctl(o->fd, SNDRV_PCM_IOCTL_PREPARE);
	tna_look(o, &hw);
	o->last_hw = hw;
	if (want_appl > o->taken + o->buffer)
		want_appl = o->taken + o->buffer;
	o->appl = want_appl > o->taken ? want_appl : o->taken;
	o->started = 0;
	if (o->appl > o->taken && tna_start(o) != 0)
		o->stalled = 1;
}

uint64_t tna_taken(struct tna_out *o, uint64_t committed)
{
	int64_t ring = (int64_t)o->bytes, w = (int64_t)committed, at;
	uint64_t want;
	unsigned long hw;
	int st;
	if (o->fd < 0 || !o->buf)
		return committed;
	at = (int64_t)(o->taken * o->bpf) + o->shift;
	/* the writer's count moved without the device (a state load): whole rings */
	if (at > w)
		o->shift -= (at - w + ring - 1) / ring * ring;
	else if (at < w - ring)
		o->shift += (w - ring - at + ring - 1) / ring * ring;
	/* the frames committed are the device's: the application pointer moved, nothing copied */
	want = (uint64_t)((w - o->shift) / (int64_t)o->bpf);
	if (o->mapped && want > o->appl)
		o->appl = want > o->taken + o->buffer ? o->taken + o->buffer : want;
	st = tna_look(o, &hw);
	if (st < 0 || st == SNDRV_PCM_STATE_DISCONNECTED) {
		o->stalled = 1;
		snprintf(o->why, sizeof o->why, "the PCM went away");
	} else if (o->started) {
		o->taken += (hw + o->boundary - o->last_hw) % o->boundary;
		o->last_hw = hw;
		if (o->taken > o->appl)
			o->taken = o->appl;
		if (st == SNDRV_PCM_STATE_XRUN)
			tna_recover(o, want);
	}
	at = (int64_t)(o->taken * o->bpf) + o->shift;
	return at < 0 ? 0 : (uint64_t)at;
}

uint64_t tna_wait(struct tna_out *o, uint64_t want, uint64_t committed, unsigned timeout_ms)
{
	uint64_t at, last, since = tna_now_us();
	if (o->fd < 0 || !o->buf)
		return committed;
	if (!o->started && tna_start(o) != 0) {
		o->stalled = 1;
		return committed;
	}
	at = last = tna_taken(o, committed);
	while (at < want && !o->stalled) {
		uint64_t period_us = (uint64_t)o->period * 1000000u / o->rate;
		if (o->noirq) {
			/* no interrupt will come: asleep for the frames still to go, a period at most */
			uint64_t us = (want - at) / o->bpf * 1000000u / o->rate;
			struct timespec ts;
			if (us > period_us)
				us = period_us;
			if (us < 100)
				us = 100;
			ts.tv_sec = (time_t)(us / 1000000u);
			ts.tv_nsec = (long)(us % 1000000u) * 1000;
			nanosleep(&ts, NULL);
		} else {
			struct pollfd p = { o->fd, POLLOUT, 0 };
			poll(&p, 1, (int)(2 * period_us / 1000u + 1));
		}
		at = tna_taken(o, committed);
		if (at != last) {
			last = at;
			since = tna_now_us();
		} else if ((tna_now_us() - since) / 1000u > timeout_ms) {
			o->stalled = 1;
			snprintf(o->why, sizeof o->why, "the PCM took nothing for %u ms", timeout_ms);
		}
	}
	return o->stalled ? committed : at;
}

int tna_write(struct tna_out *o, const void *p, size_t n)
{
	const uint8_t *b = p;
	if (!o->buf && tna_map(o, NULL) != 0)
		return -1;
	while (n > 0 && !o->stalled) {
		size_t at = (size_t)(o->appl * o->bpf % o->bytes);
		size_t room = (size_t)(o->taken + o->buffer - o->appl) * o->bpf;
		if (!room) {
			if (!o->started && tna_start(o) != 0)
				return -1;
			tna_wait(o, (o->taken + o->period) * o->bpf + (uint64_t)o->shift, o->appl * o->bpf + (uint64_t)o->shift,
				 4000);
			continue;
		}
		if (room > o->bytes - at)
			room = o->bytes - at;
		if (room > n)
			room = n;
		memcpy(o->buf + at, b, room);
		o->appl += room / o->bpf;
		b += room;
		n -= room;
	}
	return o->stalled ? -1 : 0;
}

int tna_delay(struct tna_out *o)
{
	return o->fd < 0 ? -1 : (int)((o->appl - o->taken) * o->bpf);
}

int tna_driver_underruns(struct tna_out *o)
{
	return (int)o->underruns;
}

void tna_describe(const struct tna_out *o, char *s, size_t n)
{
	snprintf(s, n, "%s: %s stereo at %u Hz, %u periods of %lu frames (%.2f ms each), %s, the position by %s, %s",
		 o->path, tna_fmt_name[o->fmt], o->rate, o->frags, o->period, 1000.0 * o->period / (o->rate ? o->rate : 1),
		 o->noirq ? "no interrupt a period (NOIRQ)" : "an interrupt a period",
		 o->status_mapped ? "HWSYNC and the mapped status page" : "SYNC_PTR",
		 o->mapped ? "the buffer mapped as the ring (no copy)" : "each period copied into the buffer");
}

void tna_close(struct tna_out *o)
{
	long page = sysconf(_SC_PAGESIZE);
	if (o->fd >= 0) {
		ioctl(o->fd, SNDRV_PCM_IOCTL_DROP);
		if (o->buf && !o->mapped)
			munmap(o->buf, o->bytes);
		if (o->status_mapped) {
			munmap(o->status, (size_t)page);
			munmap(o->control, (size_t)page);
		}
		close(o->fd);
	}
	free(o->sync);
	o->sync = NULL;
	o->status_mapped = 0;
	o->buf = NULL;
	o->fd = -1;
	o->mapped = 0;
}
