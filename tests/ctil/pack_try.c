/* pack_try.c - the searches' pack (tools/btil/src/pack.c) under many processes that write, read and die in the middle.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 *   pack_try DIR          the whole trial in DIR, an empty folder; prints what it found, ends with 1 on a wrong answer
 *
 * An entry's bytes follow from its name, so whoever reads one knows what must be there. A miss is no fault while
 * others write, shrink or were killed; other bytes than the name's are one. */
#define _POSIX_C_SOURCE 200809L
#include "lisp.h"

#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

static const char *max_mib = NULL;
const char *ctil_setting(const char *name) { return strcmp(name, "search-cache-max") == 0 ? max_mib : NULL; }

static unsigned mix(unsigned x)
{
	x ^= x >> 16;
	x *= 0x7FEB352Du;
	x ^= x >> 15;
	x *= 0x846CA68Bu;
	return x ^ x >> 16;
}

static size_t bytes_of(unsigned k, unsigned char *p)
{
	/* as the real ones: most under 1 KiB, a few of many KiB */
	size_t n = mix(k) % 100 < 80 ? mix(k + 1) % 1000 : mix(k) % 100 < 99 ? mix(k + 1) % 20000 : mix(k + 1) % 300000, i;
	for (i = 0; i < n; i++)
		p[i] = (unsigned char)(mix(k + (unsigned)(i / 64)) >> i % 25);
	return n;
}

static unsigned char want[300000];

/* -> 1 there and right, 0 not there; other bytes end the program */
static int look(const char *dir, unsigned k)
{
	char name[64];
	size_t n = 0, w;
	unsigned char *p;
	sprintf(name, "%08x%08x.lisp", mix(k), k);
	p = pack_get(dir, name, &n);
	if (!p)
		return 0;
	w = bytes_of(k, want);
	if (n != w || memcmp(p, want, n) != 0 || p[n] != 0) {
		printf("WRONG: %s has %lu bytes, %lu are its own\n", name, (unsigned long)n, (unsigned long)w);
		exit(1);
	}
	free(p);
	return 1;
}

static int keep(const char *dir, unsigned k)
{
	char name[64];
	size_t n = bytes_of(k, want);
	sprintf(name, "%08x%08x.lisp", mix(k), k);
	return pack_put(dir, name, want, n);
}

static void count(void *u, const char *name, size_t name_n, size_t n)
{
	(void)name, (void)name_n, (void)n;
	++*(unsigned *)u;
}

/* PROCS processes, EACH entries a process, every KILL-th process killed while it writes (0: none) -> the wrong ones */
static int round_of(const char *dir, int procs, unsigned each, int killed, unsigned base)
{
	pid_t c[64];
	int i, st, bad = 0;
	for (i = 0; i < procs; i++)
		if ((c[i] = fork()) == 0) {
			unsigned j, seed = (unsigned)i;
			for (j = 0; j < each; j++) {
				if (!keep(dir, base + (unsigned)i * each + j))
					_exit(3);
				(void)look(dir, base + mix(seed += 7) % ((unsigned)procs * each));
			}
			_exit(0);
		}
	for (i = 0; killed && i < procs; i += killed) {
		struct timespec t = {0, 3000000L * (i + 1)};
		nanosleep(&t, NULL);
		kill(c[i], SIGKILL);
	}
	for (i = 0; i < procs; i++) {
		waitpid(c[i], &st, 0);
		if (WIFEXITED(st) ? WEXITSTATUS(st) != 0 : !(killed && i % killed == 0)) {
			printf("process %d ended with %d\n", i, st);
			bad++;
		}
	}
	return bad;
}

int main(int argc, char **argv)
{
	const char *dir = argv[1];
	unsigned k, there, all = 0;
	int bad;
	if (argc != 2)
		return 2;
	setvbuf(stdout, NULL, _IOLBF, 0);
	if (look(dir, 1))
		return 1;
	/* 12 processes, 3000 entries each: the table grows twice, nothing may be missing */
	bad = round_of(dir, 12, 3000, 0, 0);
	for (k = there = 0; k < 36000; k++)
		there += (unsigned)look(dir, k);
	pack_each(dir, count, &all);
	printf("12 writers: %u of 36000 there, %u listed, %d processes failed\n", there, all, bad);
	if (there != 36000 || all != 36000 || bad)
		return 1;
	/* the same name again: the new bytes count, one place */
	if (!pack_put(dir, "again", "one", 3) || !pack_put(dir, "again", "three", 5))
		return 1;
	{
		size_t n = 0;
		unsigned char *p = pack_get(dir, "again", &n);
		printf("again: %s\n", p && n == 5 && memcmp(p, "three", 5) == 0 ? "the new bytes" : "WRONG");
		if (!p || n != 5)
			return 1;
	}
	/* every third one killed: what a living one kept is there, and no answer is wrong */
	bad = round_of(dir, 12, 2000, 3, 100000);
	for (k = there = 0; k < 24000; k++)
		if (k / 2000 % 3)
			there += (unsigned)look(dir, 100000 + k);
	(void)keep(dir, 200000);
	printf("a third killed: %u of 16000 of the others there, %d other processes failed\n", there, bad);
	if (there != 16000 || bad)
		return 1;
	/* a writer stopped while it holds the lock: another one gives up soon, readers do not notice, and all goes on after */
	{
		pid_t c = fork();
		struct timespec t = {0, 50000000L};
		unsigned held = 0, i;
		int st;
		if (c == 0)
			for (k = 0;; k++)
				(void)keep(dir, 400000 + k % 50);
		for (i = 0; i < 40 && !held; i++) { /* until it was stopped inside */
			nanosleep(&t, NULL);
			kill(c, SIGSTOP);
			if (!keep(dir, 500000))
				held = 1;
			else
				kill(c, SIGCONT);
		}
		there = (unsigned)look(dir, 5);
		kill(c, SIGCONT);
		kill(c, SIGKILL);
		waitpid(c, &st, 0);
		printf("a stopped writer: %s, a reader finds its entry: %u, and after it: %s\n", held ? "given up" : "never met",
		       there, keep(dir, 500001) && look(dir, 500001) ? "kept" : "NOT KEPT");
		if (!there || !look(dir, 500001))
			return 1;
	}
	/* a limit of 32 MiB: it shrinks again and again under the writers */
	max_mib = "32";
	bad = round_of(dir, 12, 1500, 0, 300000);
	for (k = there = 0; k < 18000; k++)
		there += (unsigned)look(dir, 300000 + k);
	printf("with a limit: %s, %d processes failed\n", there > 1000 ? "the newest are there" : "TOO FEW", bad);
	return there > 1000 && !bad ? 0 : 1;
}
