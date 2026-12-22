/* probe.c - a program for a console: each thing the lv2 resolute does that no console is known to have answered, one
 * after the other, a refusal and all. What each gave is a line of the log (xspe.log) and of the screen: green where it
 * went, red where not, with the answer; the one being tried is there before it is tried, so that a hang names itself.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * It ends by itself, through liblv2, while the core's watching thread still waits for an event: that is the last thing
 * it asks. Whether the page fault event comes at all is trap.c's to ask (HOLE), since it ends the process.
 */
#include "probe.h"

LV2_PRX(int32_t, sys_ppu_thread_get_id, uint32_t id);
LV2_PRX(int32_t, sys_lwmutex_create, uint32_t mutex, uint32_t attributes);
LV2_PRX(int32_t, sys_lwmutex_lock, uint32_t mutex, uint64_t timeout);
LV2_PRX(int32_t, sys_lwmutex_unlock, uint32_t mutex);
LV2_PRX(int32_t, sys_lwmutex_destroy, uint32_t mutex);

/* ---- the things ---- */

static uint32_t free_kib(void)
{
	struct {
		uint32_t total, free;
	} info = { 0, 0 };
	LV2_CALL(0, "the memory that is free", sys_memory_get_user_memory_size, lv2_ptr(&info));
	return info.free >> 10;
}

static void area(uint32_t mib, const char *name)
{
	uint32_t at = 0;
	int64_t r;
	step(name);
	r = LV2_CALL(0, name, sys_mmapper_allocate_address, (uint64_t)mib * MIB, 0x40F, 0x10000000, lv2_ptr(&at));
	if (!r) {
		note(", AT MIB ", at / MIB, "");
		r = LV2_CALL(0, name, sys_mmapper_free_address, at);
	}
	done(r);
}

/* 32 MiB in pages of PAGE at an address of our choice (334), or where LV2 likes (337) */
static void map(uint32_t page, int search, const char *name)
{
	uint32_t at = 0, id = 0, gone = 0, where, before, during, i, bad = 0;
	int64_t r;
	step(name);
	before = free_kib();
	r = LV2_CALL(0, name, sys_mmapper_allocate_address, 0x10000000, page | 0xF, 0x10000000, lv2_ptr(&at));
	if (r) {
		done(r);
		return;
	}
	where = at + 0x08000000u;
	r = LV2_CALL(0, name, sys_mmapper_allocate_shared_memory, NO_KEY, 32 * MIB, page, lv2_ptr(&id));
	if (!r) {
		if (search)
			r = LV2_CALL(0, name, sys_mmapper_search_and_map, at, id, 0x40000, lv2_ptr(&where));
		else
			r = LV2_CALL(0, name, sys_mmapper_map_shared_memory, where, id, 0x40000);
		if (!r) {
			during = free_kib();
			for (i = 0; i < 32 * MIB; i += 65536)
				bad += *(volatile uint32_t *)(uintptr_t)(where + i) != 0;
			for (i = 0; i < 32 * MIB; i += 65536)
				*(volatile uint32_t *)(uintptr_t)(where + i) = i;
			for (i = 0; i < 32 * MIB; i += 65536)
				bad += *(volatile uint32_t *)(uintptr_t)(where + i) != i;
			note(", TOOK ", before - during, " KIB");
			if (bad)
				note(", WRONG WORDS ", bad, "");
			r = LV2_CALL(0, name, sys_mmapper_unmap_shared_memory, where, lv2_ptr(&gone));
		}
		LV2_CALL(0, name, sys_mmapper_free_shared_memory, id);
	}
	LV2_CALL(0, name, sys_mmapper_free_address, at);
	done(r ? r : bad ? WRONG : 0);
}

/* what a thread finds: its id by liblv2 (which keeps it in the thread's own storage), and a lightweight mutex */
static volatile struct {
	uint64_t id;
	int32_t id_answer, make, lock, unlock, end, ran;
} found;

static void in_thread(void *arg)
{
	static uint8_t mutex[24] __attribute__((aligned(8)));
	static struct {
		uint32_t protocol, recursive;
		char name[8];
	} attributes = { 2, 0x20, "probe" };
	uint64_t id = 0;
	(void)arg;
	found.id_answer = sys_ppu_thread_get_id(lv2_ptr(&id));
	found.id = id;
	found.make = sys_lwmutex_create(lv2_ptr(mutex), lv2_ptr(&attributes));
	found.lock = sys_lwmutex_lock(lv2_ptr(mutex), 1000000);
	found.unlock = sys_lwmutex_unlock(lv2_ptr(mutex));
	found.end = sys_lwmutex_destroy(lv2_ptr(mutex));
	found.ran = 1;
}

static void thread_found(int64_t r, uint64_t id)
{
	if (!r && !found.ran)
		r = WRONG;
	if (!r)
		r = found.make ? found.make : found.lock ? found.lock : found.unlock ? found.unlock : found.end;
	if (!r)
		r = found.id_answer;
	if (!r && found.id != id) {
		note(", ID ", found.id, "");
		r = WRONG;
	}
	done(r);
	memset((void *)&found, 0, sizeof found);
}

static void thread_liblv2(void)
{
	uint64_t id = 0;
	int64_t r;
	step("THREAD BY LIBLV2, MODULE CALLS");
	r = lv2_thread_start(&id, in_thread, NULL, 1000, 0x10000, "probe");
	thread_found(r ? r : lv2_thread_join(id), id);
}

__attribute__((used)) static void raw_enter(uint64_t arg)
{
	(void)arg;
	in_thread(NULL);
	LV2_SC(_sys_ppu_thread_exit, 0);
}
LV2_OPD(raw_opd, raw_enter);

static void thread_raw(void)
{
	struct {
		uint32_t entry, tls;
	} param = { lv2_ptr(&raw_opd), 0 };
	uint64_t id = 0;
	int64_t r;
	uint8_t *own;
	step("THREAD BY 52, WHICH NO KIT USES"); /* the core's are liblv2's, which fills the storage in */
	own = lv2_alloc(0x10000, &r);
	if (own) {
		param.tls = lv2_ptr(own) + 0x7030u;
		r = LV2_CALL(0, "a thread", _sys_ppu_thread_create, lv2_ptr(&id), lv2_ptr(&param), 0, 0, 1000, 0x10000,
			     1, lv2_ptr("probe raw"));
	}
	if (!r)
		r = LV2_CALL(0, "a thread", sys_ppu_thread_start, id);
	thread_found(r ? r : lv2_thread_join(id), id);
}

/* files in the folder DIR, by LV2's calls alone */
static char path_a[256], path_b[256];
static void paths(const char *dir)
{
	strcpy(path_a, dir);
	strcpy(path_a + strlen(path_a), "/probe.a");
	strcpy(path_b, dir);
	strcpy(path_b + strlen(path_b), "/probe.b");
}

static int64_t make(const char *path, int32_t *fd)
{
	return LV2_CALL(0, path, sys_fs_open, lv2_ptr(path), 01102, lv2_ptr(fd), 0666, 0, 0);
}

static int64_t put(int32_t fd, const char *text)
{
	uint64_t n = 0;
	int64_t r = LV2_CALL(0, text, sys_fs_write, fd, lv2_ptr(text), strlen(text), lv2_ptr(&n));
	return r ? r : n == strlen(text) ? 0 : WRONG;
}

static void files(const char *dir, const char *sync, const char *move, const char *onto, const char *names)
{
	struct {
		uint8_t type, len;
		char name[256];
	} e;
	int32_t fd = -1;
	uint32_t seen = 0, n = 0;
	uint64_t t;
	int64_t r;
	paths(dir);
	LV2_CALL(LV2_ENOENT, path_a, sys_fs_unlink, lv2_ptr(path_a));
	LV2_CALL(LV2_ENOENT, path_b, sys_fs_unlink, lv2_ptr(path_b));
	step(sync);
	r = make(path_a, &fd);
	if (!r) {
		r = put(fd, "one\n");
		t = lv2_usec();
		if (!r)
			r = LV2_CALL(0, path_a, sys_fs_fsync, fd);
		note(", US ", lv2_usec() - t, "");
		LV2_CALL(0, path_a, sys_fs_close, fd);
	}
	done(r);
	step(move);
	done(LV2_CALL(0, path_a, sys_fs_rename, lv2_ptr(path_a), lv2_ptr(path_b)));
	/* the core takes it that this is refused, and removes the old file first; if it goes, a save needs one step less */
	step(onto);
	r = make(path_a, &fd);
	if (!r) {
		LV2_CALL(0, path_a, sys_fs_close, fd);
		r = LV2_CALL(LV2_EEXIST, path_a, sys_fs_rename, lv2_ptr(path_a), lv2_ptr(path_b));
		if (r) {
			strcpy(more, ", REFUSED AS EXPECTED");
			r = (uint32_t)r == LV2_EEXIST ? 0 : r;
		} else
			strcpy(more, ", IT REPLACES");
	}
	done(r);
	step(names);
	r = LV2_CALL(0, dir, sys_fs_opendir, lv2_ptr(dir), lv2_ptr(&fd));
	if (!r) {
		for (;;) {
			uint64_t got = 0;
			r = LV2_CALL(0, dir, sys_fs_readdir, fd, lv2_ptr(&e), lv2_ptr(&got));
			if (r || !got || n == 1000)
				break;
			n++;
			seen += !strcmp(e.name, "probe.b");
		}
		LV2_CALL(0, dir, sys_fs_closedir, fd);
		note(", ENTRIES ", n, "");
		if (!r && seen != 1)
			r = WRONG;
	}
	done(r);
	LV2_CALL(LV2_ENOENT, path_a, sys_fs_unlink, lv2_ptr(path_a));
	LV2_CALL(LV2_ENOENT, path_b, sys_fs_unlink, lv2_ptr(path_b));
}

static void synced_lines(const char *dir)
{
	int32_t fd = -1;
	uint32_t i;
	uint64_t t;
	int64_t r;
	paths(dir);
	step("256 LINES, EACH SYNCED");
	r = make(path_a, &fd);
	if (!r) {
		t = lv2_usec();
		for (i = 0; i < 256 && !r; i++) {
			r = put(fd, "a line of a log, about as long as one is\n");
			if (!r)
				r = LV2_CALL(0, path_a, sys_fs_fsync, fd);
		}
		note(", MS ", (lv2_usec() - t) / 1000, "");
		LV2_CALL(0, path_a, sys_fs_close, fd);
		LV2_CALL(0, path_a, sys_fs_unlink, lv2_ptr(path_a));
	}
	done(r);
}

static void sleeps(void)
{
	uint32_t i;
	uint64_t t, most = 0;
	int64_t r = 0;
	step("SLEEP OF 1000 US, THE LONGEST OF 100");
	for (i = 0; i < 100 && !r; i++) {
		t = lv2_usec();
		r = LV2_CALL(0, "a sleep", sys_timer_usleep, 1000);
		t = lv2_usec() - t;
		if (t > most)
			most = t;
	}
	note(": ", most, "");
	done(r);
}

void CTIL_N(main)(void)
{
	static const char *const dir = "/dev_hdd0/tmp";
	struct {
		uint32_t mode, rest[12]; /* CellFsStat's 52 bytes */
	} st = { 0 };
	probe_begin("XSPE PROBE. GREEN: WENT. RED: REFUSED.");
	area(1024, "ADDRESSES, 1024 MIB");
	area(512, "ADDRESSES, 512 MIB");
	area(256, "ADDRESSES, 256 MIB");
	map(0x400, 0, "32 MIB BY 334, PAGES OF 1 MIB");
	map(0x200, 0, "32 MIB BY 334, PAGES OF 64 KIB");
	map(0x400, 1, "32 MIB BY 337, PAGES OF 1 MIB");
	thread_liblv2();
	thread_raw();
	LV2_CALL(LV2_EEXIST, dir, sys_fs_mkdir, lv2_ptr(dir), 0777);
	files(dir, "DISK: FSYNC", "DISK: RENAME", "DISK: RENAME ONTO A FILE", "DISK: FOLDER");
	synced_lines(dir);
	sleeps();
	if (LV2_SC(sys_fs_stat, lv2_ptr("/dev_usb000"), lv2_ptr(&st)) == 0)
		files("/dev_usb000", "USB: FSYNC", "USB: RENAME", "USB: RENAME ONTO A FILE", "USB: FOLDER");
	else
		lv2_puts("probe: no USB drive is there: its files are not tried\n");
	probe_end();
	/* the watching thread sleeps in sys_event_queue_receive now, as in every kit: the process has to end all the same */
	lv2_puts("probe: DONE\n");
	CTIL_N(host_exit_status)(0);
}
