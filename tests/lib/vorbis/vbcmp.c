// SPDX-License-Identifier: GPL-3.0-or-later
// vbcmp: libvorbis as the reference of the Vorbis decoder's tests ([LIBVORBIS]).
//   vbcmp FILE.ogg OURS MAX RMS
// OURS holds the decoder's samples of every link of FILE.ogg: 32-bit floats of this host, interleaved in the
// stream's channel order. The count of samples must be the reference's, each difference at most MAX and their
// root mean square at most RMS; each is relative to the loudest sample around it where that is past full scale.
// vbcmp -s16 PCM OURS [CHANNELS]: 16-bit samples against a reference file of them (FFmpeg's FATE references,
// which its own decoder made): each at most 1 apart, as FATE's oneoff compares them. With CHANNELS 6 the
// reference is in WAV's channel order. A reference longer than ours is allowed by EXTRA samples.
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifndef VBCMP_NO_REFERENCE
#include <ogg/ogg.h>
#include <vorbis/codec.h>
#endif

#ifndef VBCMP_NO_REFERENCE
struct cmp {
	FILE *ours;
	long n, first, unbounded;
	double peak[256];	// of each channel: the loudest sample of the chunk before this one
	int failed;
	double limit, worst, sum;
};

static int compare(struct cmp *m, float **pcm, long got, int channels)
{
	// The transform spreads a block's rounding over all its samples, so a difference is relative to the loudest
	// sample of its channel in this chunk and the one before (and at least to full scale).
	// A chunk that reaches past 1e30, near the end of the float's range, is not compared but counted: which sums
	// overflow there depends on the order of the transform's additions.
	double scale[256];
	for (int c = 0; c < channels; c++) {
		double here = 0;
		for (long i = 0; i < got; i++) {
			double v = fabs(pcm[c][i]);
			if (!(v <= here))
				here = isnan(v) ? INFINITY : v;
		}
		scale[c] = fmax(1.0, fmax(here, m->peak[c]));
		m->peak[c] = here;
	}
	for (long i = 0; i < got; i++)
		for (int c = 0; c < channels; c++) {
			float x;
			if (fread(&x, 4, 1, m->ours) != 1) {
				printf("ours ends after %ld values; the reference has more\n", m->n);
				m->failed = 1;
				return 1;
			}
			double y = pcm[c][i];
			if (!(scale[c] < 1e30)) {
				m->unbounded++;
				m->n++;
				continue;
			}
			double d = fabs(x - y) / scale[c];
			if (!(d <= m->limit) && m->first < 0) {
				m->first = m->n;
				printf("first at value %ld (sample %ld, channel %d): ours %.9g, reference %.9g; ",
				       m->n, m->n / channels, c, (double)x, y);
			}
			if (!(d <= m->worst))
				m->worst = isnan(d) ? INFINITY : d;
			m->sum += d * d;
			m->n++;
		}
	return 0;
}

// The reference: libogg's pages and libvorbis's synthesis, packet by packet, a link at a time. A packet that is
// not audio is not counted in the packets' sequence, as VORBIS-DECODE does not count it: libvorbis would take
// the hole for a lost page. (libvorbisfile is not used: it positions a stream by a seek of its own.)
static int reference(FILE *in, struct cmp *m)
{
	ogg_sync_state sync;
	ogg_stream_state stream;
	ogg_page page;
	ogg_packet packet;
	vorbis_info info;
	vorbis_comment comment;
	vorbis_dsp_state dsp;
	vorbis_block block;
	int headers = 0, following = 0;
	long sequence = 0;
	ogg_sync_init(&sync);
	for (;;) {
		while (ogg_sync_pageout(&sync, &page) != 1) {
			char *buffer = ogg_sync_buffer(&sync, 65536);
			size_t got = fread(buffer, 1, 65536, in);
			if (!got)
				return 0;
			ogg_sync_wrote(&sync, (long)got);
		}
		if (ogg_page_bos(&page)) {
			if (headers == 3) {
				vorbis_block_clear(&block);
				vorbis_dsp_clear(&dsp);
			}
			if (following) {
				ogg_stream_clear(&stream);
				vorbis_comment_clear(&comment);
				vorbis_info_clear(&info);
			}
			ogg_stream_init(&stream, ogg_page_serialno(&page));
			vorbis_info_init(&info);
			vorbis_comment_init(&comment);
			headers = 0;
			following = 1;
		}
		if (!following || ogg_stream_pagein(&stream, &page))
			continue;
		int got;
		while ((got = ogg_stream_packetout(&stream, &packet)) != 0) {
			if (got < 0)
				continue;
			if (headers < 3) {
				if (vorbis_synthesis_headerin(&info, &comment, &packet)) {
					puts("the reference refuses a header");
					return 1;
				}
				if (++headers == 3) {
					vorbis_synthesis_init(&dsp, &info);
					vorbis_block_init(&dsp, &block);
					sequence = 3;
				}
				continue;
			}
			packet.packetno = sequence;
			if (vorbis_synthesis(&block, &packet))
				continue;
			sequence++;
			vorbis_synthesis_blockin(&dsp, &block);
			float **pcm;
			int n;
			while ((n = vorbis_synthesis_pcmout(&dsp, &pcm)) > 0) {
				if (compare(m, pcm, n, info.channels))
					return 1;
				vorbis_synthesis_read(&dsp, n);
			}
		}
	}
}

static int s16(const char *ref, const char *ours, int channels, long extra)
{
	// Vorbis's order FL C FR RL RR LFE, to WAV's FL FR C LFE RL RR
	static const int wav[6] = {0, 2, 1, 5, 3, 4};
	FILE *a = fopen(ref, "rb"), *b = fopen(ours, "rb");
	if (!a || !b) {
		puts("cannot open a file");
		return 2;
	}
	long n = 0, worst = 0;
	short r[6], o[6];
	int step = channels == 6 ? 6 : 1;
	while (fread(o, 2, step, b) == (size_t)step) {
		if (fread(r, 2, step, a) != (size_t)step) {
			puts("the reference is shorter");
			return 1;
		}
		for (int i = 0; i < step; i++) {
			long d = labs((long)r[i] - o[step == 6 ? wav[i] : i]);
			if (d > worst)
				worst = d;
		}
		n += step;
	}
	long more = 0;
	while (fread(r, 2, 1, a) == 1)
		more++;
	printf("%ld values, %ld more in the reference, worst difference %ld\n", n, more, worst);
	return worst > 1 || more != extra || n == 0;
}

#endif

int main(int argc, char **argv)
{
	if (argc >= 4 && !strcmp(argv[1], "-s16"))
		return s16(argv[2], argv[3], argc > 4 ? atoi(argv[4]) : 0, argc > 5 ? atol(argv[5]) : 0);
#ifdef VBCMP_NO_REFERENCE
	puts("built without libvorbis");
	return 2;
#else
	if (argc != 5) {
		puts("usage: vbcmp FILE.ogg OURS MAX RMS");
		return 2;
	}
	FILE *in = fopen(argv[1], "rb"), *f = fopen(argv[2], "rb");
	if (!in || !f) {
		puts("cannot open a file");
		return 2;
	}
	struct cmp c = {.first = -1, .limit = atof(argv[3]), .ours = f};
	if (reference(in, &c))
		return c.failed ? 1 : 3;
	long n = c.n;
	double worst = c.worst, sum = c.sum;
	float x;
	long more = 0;
	while (fread(&x, 4, 1, f) == 1)
		more++;
	double rms = n ? sqrt(sum / n) : 0;
	printf("%ld values, %ld more in ours, max %.3g rms %.3g, %ld near overflow\n", n, more, worst, rms, c.unbounded);
	return more != 0 || !(worst <= atof(argv[3])) || !(rms <= atof(argv[4]));
#endif
}
