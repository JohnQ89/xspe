/* first.c - the smallest program for LV2 (tests/lv2/first.cmake): what start.c, lv2.ld and lv2sc.h promise a program.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * A line on the TTY, its arguments, memory and thread-local memory as C wants them at main, a function called through
 * its descriptor as LV2 would call it, one file written, status 3. Anything else is a line that says what and another
 * status.
 *
 * A console shows none of its lines, so it leaves a small file as it starts, one when first.txt is open and one before it
 * ends, each on the disk (sys_fs_fsync) before the program goes on: the last that is there is how far it came. All are in
 * the folder FIRST_DIR. It ends FIRST_WAIT_S seconds after it is through.
 */
#include "lv2sc.h"

/* sys_fs_open's flags (src/sys/ps3/lv2/fs.lisp): written alone, made when it is not there, emptied when it is */
#define FS_WRONLY 0000001
#define FS_CREAT 0000100
#define FS_TRUNC 0001000
/* where it writes: a console's program writes in its own folder */
#ifndef FIRST_DIR
#define FIRST_DIR "/dev_hdd0"
#endif
#ifndef FIRST_WAIT_S
#define FIRST_WAIT_S 20
#endif

static volatile int set = 0x12345678;
static volatile int zero[70000]; /* more than a page of LV2's: in memory alone, not in the file */
static volatile __thread int own_set = 7;
static volatile __thread int own_zero;

static uint32_t length(const char *s)
{
	uint32_t n = 0;

	while (s[n])
		n++;
	return n;
}

static void say(const char *s)
{
	uint32_t done = 0;

	LV2_SC(sys_tty_write, 0, lv2_ptr(s), length(s), lv2_ptr(&done));
}

static int fsync_refused; /* no console has said yet that LV2 takes sys_fs_fsync: the next file says so when not */

/* TEXT into the open file FD, on the disk, and the file closed -> 1 when it is */
static int put(uint32_t fd, const char *text)
{
	static const char refused[] = "(and sys_fs_fsync was refused)\n";
	uint64_t done = 0;
	int ok = LV2_SC(sys_fs_write, fd, lv2_ptr(text), length(text), lv2_ptr(&done)) == 0 && done == length(text);

	if (fsync_refused)
		LV2_SC(sys_fs_write, fd, lv2_ptr(refused), sizeof refused - 1, lv2_ptr(&done));
	if (LV2_SC(sys_fs_fsync, fd) != 0)
		fsync_refused = 1;
	return LV2_SC(sys_fs_close, fd) == 0 && ok;
}

static int open_file(const char *path, uint32_t *fd)
{
	return LV2_SC(sys_fs_open, lv2_ptr(path), FS_WRONLY | FS_CREAT | FS_TRUNC, lv2_ptr(fd), 0600, 0, 0) == 0;
}

/* the file PATH that says how far the program came */
static void stage(const char *path, const char *text)
{
	uint32_t fd = 0;

	if (!open_file(path, &fd) || !put(fd, text)) {
		say("first: not written: ");
		say(path);
		say("\n");
	}
}

/* called through its descriptor: it finds SET by the TOC the descriptor gave it */
__attribute__((used)) static int called(int x) { return x + set; }
LV2_OPD(called_opd, called);

/* a call as LV2's code makes one: the descriptor's code and TOC, nothing in r12 that says where the code is */
static int call_opd(const struct lv2_opd *opd, int x)
{
	register uint64_t a __asm__("r3") = (uint64_t)(int64_t)x;
	register uint64_t code __asm__("r11") = opd->code;
	register uint64_t toc __asm__("r10") = opd->toc;

	__asm__ __volatile__("mr 31, 2\n\tmr 2, %2\n\tli 12, 0\n\tmtctr %1\n\tbctrl\n\tmr 2, 31"
			     : "+r"(a), "+r"(code), "+r"(toc)
			     :
			     : "r0", "r4", "r5", "r6", "r7", "r8", "r9", "r12", "r31", "lr", "ctr", "xer", "cr0", "cr1",
			       "cr5", "cr6", "cr7", "memory");
	return (int)a;
}

int main(int argc, char **argv, char **envp)
{
	uint32_t fd = 0;
	int i;

	(void)envp;
	stage(FIRST_DIR "/first-1-started.txt", "started\n");
	say("first: started\n");
	for (i = 0; i < argc; i++) {
		say("first: argument ");
		say(argv[i]);
		say("\n");
	}
	if (set != 0x12345678 || zero[0] != 0 || zero[69999] != 0) {
		say("first: memory is not what the program says\n");
		return 10;
	}
	if (own_set != 7 || own_zero != 0) {
		say("first: thread-local memory is not what the program says\n");
		return 11;
	}
	if (call_opd(&called_opd, 1) != 0x12345679) {
		say("first: the descriptor's function answered something else\n");
		return 12;
	}
	if (!open_file(FIRST_DIR "/first.txt", &fd)) {
		say("first: the file does not open\n");
		return 13;
	}
	stage(FIRST_DIR "/first-2-opened.txt", "its checks are right, and first.txt is open\n");
	if (!put(fd, "written on LV2\n")) {
		say("first: the file is not written\n");
		return 14;
	}
#if FIRST_WAIT_S > 0
	LV2_SC(sys_timer_usleep, FIRST_WAIT_S * 1000000ull);
#endif
	stage(FIRST_DIR "/first-3-ends.txt", "ends with status 3\n");
	say("first: done\n");
	return 3;
}
