/* rename.c - a file that takes another's name on LV2 (host_fs_rename): moved, onto a file that is there, from every name a
 * save can be written under, and what is refused. Built twice: on LV2 as this kernel answers, which replaces a file, and
 * on one that refuses to (refuse.h), where the power also goes after each step: the old file or the new one is there, whole.
 * SPDX-License-Identifier: GPL-3.0-or-later */
#include "check.h"

#define NAME 0x02000000u /* guest addresses: a path, a second one, bytes */
#define NAME2 0x02001000u
#define BUF 0x02010000u

#ifdef LV2_RENAME_REFUSED
int32_t cut_after = -1;
uint32_t refused;
#endif

static int32_t open_(const char *path, uint32_t flags) { return CTIL_N(host_fs_open)(NAME, guest_put(NAME, path), flags); }
static int64_t stat_(const char *path) { return CTIL_N(host_fs_stat)(NAME, guest_put(NAME, path)); }
static int32_t rename_(const char *from, const char *to)
{
	uint32_t n = guest_put(NAME, from);
	return CTIL_N(host_fs_rename)(NAME, n, NAME2, guest_put(NAME2, to));
}

static void write_(const char *path, const char *text)
{
	int32_t h = open_(path, 01101), r;
	int64_t n;
	CHECK(h >= 0, h);
	n = CTIL_N(host_fs_write)((uint32_t)h, BUF, guest_put(BUF, text));
	CHECK(n == (int64_t)strlen(text), n);
	r = CTIL_N(host_fs_close)((uint32_t)h);
	CHECK(r == 0, r);
}

/* PATH holds TEXT and no more */
static int holds(const char *path, const char *text)
{
	int32_t h = open_(path, 0);
	char got[64] = { 0 };
	int64_t n;
	if (h < 0)
		return 0;
	CTIL_N(host_mem_zero)(BUF, 64);
	n = CTIL_N(host_fs_read)((uint32_t)h, BUF, 64);
	CTIL_N(host_mem_get)((uint8_t *)got, BUF, 63);
	CTIL_N(host_fs_close)((uint32_t)h);
	return n == (int64_t)strlen(text) && !strcmp(got, text);
}

#define IS(call, want)                                                                                                 \
	do {                                                                                                           \
		int64_t got_ = (call);                                                                                 \
		CHECK(got_ == (want), got_);                                                                           \
	} while (0)

#ifdef LV2_RENAME_REFUSED
/* a save written as FROM and renamed SAVE, the power gone after 0, 1, 2... steps of the rename until all are done */
static void cuts(const char *from)
{
	uint32_t old = 0, new = 0;
	int32_t k, r;
	for (k = 0; k < 16; k++) {
		write_("/s/save", "the old one");
		write_(from, "the new one, longer");
		cut_after = k;
		r = rename_(from, "/s/save");
		cut_after = -1;
		if (r == 0) {
			CHECK(holds("/s/save", "the new one, longer"), k);
			break;
		}
		if (holds("/s/save", "the old one"))
			old++;
		else if (holds("/s/save", "the new one, longer"))
			new++;
		else
			CHECK(!"a whole save", k);
	}
	CHECK(k < 16, k);
	/* the cut before the old file goes, and the one after it, were both among them */
	CHECK(old > 0, old);
	CHECK(new > 0, new);
}
#endif

void CTIL_N(main)(void)
{
	IS(CTIL_N(host_fs_mkdir)(NAME, guest_put(NAME, "/s")), 0);
	/* a name nobody has */
	write_("/s/a", "one");
	IS(rename_("/s/a", "/s/b"), 0);
	CHECK(holds("/s/b", "one"), 0);
	IS(stat_("/s/a"), -1);
	/* nothing to rename: what is there stays */
	IS(rename_("/s/none", "/s/b"), -1);
	IS(rename_("/s/none", "/s/none2"), -1);
	CHECK(holds("/s/b", "one"), 0);
	/* in the place of a file that is there, by any name of the new one */
	write_("/s/tmp", "the second");
	IS(rename_("/s/tmp", "/s/b"), 0);
	CHECK(holds("/s/b", "the second"), 0);
	IS(stat_("/s/tmp"), -1);
	write_("/s/b.new", "the third");
	IS(rename_("/s/b.new", "/s/b"), 0);
	CHECK(holds("/s/b", "the third"), 0);
	IS(stat_("/s/b.new"), -1);
	write_("/s/b.part", "4");
	IS(rename_("/s/b.part", "/s/b"), 0);
	CHECK(holds("/s/b", "4"), 0);
	IS(stat_("/s/b.part"), -1);
	IS(rename_("/s/b", "/s/b"), 0);
	CHECK(holds("/s/b", "4"), 0);
	/* a file that has gone is not found again by an older <name>.new */
	write_("/s/b.new", "older");
	IS(rename_("/s/b", "/s/c"), 0);
	CHECK(holds("/s/c", "4"), 0);
	IS(open_("/s/b", 0), -1);
	/* folders: one moves with what it holds, and none takes a file's place or gives its own */
	IS(CTIL_N(host_fs_mkdir)(NAME, guest_put(NAME, "/s/d")), 0);
	write_("/s/d/in", "inside");
	IS(rename_("/s/d", "/s/e"), 0);
	CHECK(holds("/s/e/in", "inside"), 0);
	IS(rename_("/s/c", "/s/e"), -3);
	IS(rename_("/s/e", "/s/c"), -8);
	IS(CTIL_N(host_fs_mkdir)(NAME, guest_put(NAME, "/s/f")), 0);
	IS(rename_("/s/f", "/s/e"), -9);
	CHECK(holds("/s/c", "4") && holds("/s/e/in", "inside"), 0);
	IS(rename_("/s/c", "/../out"), -7); /* a path that climbs out of the root */
#ifdef LV2_RENAME_REFUSED
	CHECK(refused > 0, refused);
	cuts("/s/save.tmp");
	cuts("/s/save.new");
	check_end("rename, refused");
#else
	check_end("rename");
#endif
}
