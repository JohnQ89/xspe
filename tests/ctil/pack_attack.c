/* pack_attack.c - the searches' pack (tools/btil/src/pack.c) with every system call of one writer attacked.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 *   pack_attack DIR    in DIR, an empty folder
 *
 * A writer is killed before each of its system calls, killed in the middle of it, or the call fails; then a healthy writer
 * and a healthy reader look. Then single bits of each file are flipped, and each file is cut. What must hold: no wrong
 * answer; the pack is never emptied; an attacked call costs one entry at most. (From the reading of #4401.) */
#define _GNU_SOURCE
#define _FILE_OFFSET_BITS 64
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>
ssize_t t_pread(int f, void *p, size_t n, off_t o);
ssize_t t_pwrite(int f, const void *p, size_t n, off_t o);
int t_ftruncate(int f, off_t n);
int t_open(const char *p, int fl, int m);
int t_remove(const char *p);
#define pread t_pread
#define pwrite t_pwrite
#define ftruncate t_ftruncate
#define open t_open
#define remove t_remove
#define fsync(f) (0) /* no power cut here, and thousands of writers */
#define FIRST_PLACES 64u
#include "pack.c"
#undef pread
#undef pwrite
#undef ftruncate
#undef open
#undef remove
static const char *mib;
const char *ctil_setting(const char *n) { return strcmp(n, "search-cache-max") ? NULL : mib; }
enum { KILL, HALF, NOSPC1, NOSPC, EIO1, OPEN1, OPENS, MODES };
static const char *modes[] = {"killed before", "killed half way", "ENOSPC once", "ENOSPC from here", "EIO on a read, once", "open fails once", "opens fail from here"};
static struct { long n; char op[4000]; int res[4096]; } *sh;
static int armed, mode; static long at;
static int hit(char op)
{
	long k;
	if (!armed) return 0;
	k = sh->n++;
	if (k < 4000) sh->op[k] = op;
	if (mode == KILL && k == at) _exit(9);
	return mode == NOSPC || mode == OPENS ? k >= at : k == at;
}
ssize_t t_pread(int f, void *p, size_t n, off_t o) { if (hit('r') && mode == EIO1) { errno = EIO; return -1; } return pread(f, p, n, o); }
ssize_t t_pwrite(int f, const void *p, size_t n, off_t o)
{
	if (hit('w')) {
		if (mode == HALF) { (void)!pwrite(f, p, n / 2, o); _exit(9); }
		if (mode == NOSPC || mode == NOSPC1) { errno = ENOSPC; return -1; }
	}
	return pwrite(f, p, n, o);
}
int t_ftruncate(int f, off_t n) { if (hit('t') && (mode == NOSPC || mode == NOSPC1)) { errno = ENOSPC; return -1; } return ftruncate(f, n); }
int t_open(const char *p, int fl, int m) { if (hit('o') && (mode == OPEN1 || mode == OPENS)) { errno = EMFILE; return -1; } return open(p, fl, m); }
int t_remove(const char *p) { hit('x'); return remove(p); }

static unsigned mix(unsigned x) { x ^= x >> 16; x *= 0x7FEB352Du; x ^= x >> 15; x *= 0x846CA68Bu; return x ^ x >> 16; }
static unsigned size_max;
static size_t body(unsigned k, unsigned char *p) { size_t n = mix(k) % size_max, i; for (i = 0; i < n; i++) p[i] = (unsigned char)mix(k + (unsigned)i / 8); return n; }
static unsigned char buf[1 << 20];
static int put(const char *d, unsigned k) { char s[32]; sprintf(s, "%08x.lisp", k); return pack_put(d, s, buf, body(k, buf)); }
static int get(const char *d, unsigned k)
{
	char s[32]; size_t n = 0, w; unsigned char *p; sprintf(s, "%08x.lisp", k);
	if (!(p = pack_get(d, s, &n))) return 0;
	w = body(k, buf);
	if (n != w || memcmp(p, buf, n)) { printf("WRONG ANSWER for %u\n", k); fflush(stdout); _exit(7); }
	free(p); return 1;
}
static void rd(const char *d) /* only the names a pack has, in a folder of this program */
{ static const char *x[] = {"lock","P1.pack","P2.pack","P3.pack","I1.idx","I2.idx","I3.idx","I4.idx"}; char f[700]; unsigned i;
  for (i = 0; i < 8; i++) { snprintf(f, sizeof f, "%s/pack/%s", d, x[i]); unlink(f); } snprintf(f, sizeof f, "%s/pack", d); rmdir(f); rmdir(d); }
static void mk_(const char *d) { rd(d); if (mkdir(d, 0777)) { perror(d); exit(3); } }
static void cp_(const char *d, const char *b)
{ static const char *x[] = {"lock","P1.pack","I1.idx","I2.idx"}; char f[700]; static char q[4 << 20]; unsigned i;
  mk_(d); snprintf(f, sizeof f, "%s/pack", d); mkdir(f, 0777);
  for (i = 0; i < 4; i++) { int h; ssize_t n; snprintf(f, sizeof f, "%s/pack/%s", b, x[i]); if ((h = open(f, O_RDONLY)) < 0) continue; n = read(h, q, sizeof q); close(h);
    snprintf(f, sizeof f, "%s/pack/%s", d, x[i]); h = open(f, O_WRONLY | O_CREAT, 0666); if (write(h, q, (size_t)n) != n) exit(3); close(h); } }
#define CHILD(x) do { pid_t p_ = fork(); int s_; if (!p_) { int q_ = open("/dev/null", O_WRONLY); dup2(q_, 2); x; _exit(0); } waitpid(p_, &s_, 0); if (WIFSIGNALED(s_) || WEXITSTATUS(s_) == 7) { printf("  child ended with %x\n", s_); wrong++; } } while (0)
static int wrong, broken;
static int alive(const char *d, unsigned n)
{
	CHILD(put(d, 900001)); /* a healthy writer mends */
	CHILD({ unsigned k; int c = 0; for (k = 0; k < n; k++) { sh->res[k] = get(d, k); c += sh->res[k]; } sh->res[4095] = c; });
	return sh->res[4095];
}
static void flip(const char *f, long off, int bit) { int h = open(f, O_RDWR); unsigned char c; if (pread(h, &c, 1, off) == 1) { c ^= (unsigned char)(1 << bit); (void)!pwrite(h, &c, 1, off); } close(h); }
static long len(const char *f) { struct stat s; return stat(f, &s) ? -1 : (long)s.st_size; }
static int emptied(const char *d, long was)
{ char f[700]; int i; for (i = 1; i < 4; i++) { snprintf(f, sizeof f, "%s/pack/P%d.pack", d, i); if (len(f) > was / 3) return 0; } return 1; }
int main(int argc, char **argv)
{
	static const char *names[] = {"plain put", "put that grows the table", "put after a half entry", "put after a pack cut short (table covers more)", "put that shrinks"};
	char base[500], run[500], f[600]; int s, m; const char *W = argv[1]; (void)argc;
	sh = mmap(NULL, sizeof *sh, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANONYMOUS, -1, 0);
	setvbuf(stdout, NULL, _IOLBF, 0);
	snprintf(base, sizeof base, "%s/base", W); snprintf(run, sizeof run, "%s/run", W);
	for (s = 0; s < 5; s++) {
		unsigned n = s == 1 ? 32 : s == 4 ? 60 : 25, k; int good; long calls;
		size_max = s == 4 ? 40000 : 900; mib = NULL;
		mk_(base);
		CHILD(for (k = 0; k < n; k++) put(base, k));
		snprintf(f, sizeof f, "%s/pack/P1.pack", base);
		if (s == 2) { int h = open(f, O_WRONLY | O_APPEND); (void)!write(h, "REC1\15\0\0\0\0\2\0\0\0\0\0\0half", 20); close(h); }
		if (s == 3) if (truncate(f, len(f) - 16)) return 3;
		if (s == 4) mib = "1";
		cp_(run, base); (void)0;
		mode = KILL; at = -1; sh->n = 0;
		CHILD({ armed = 1; put(run, 900000); });
		calls = sh->n; good = alive(run, n);
		printf("%s: %ld calls, %d of %u entries after an undisturbed one\n", names[s], calls, good, n);
		for (m = 0; m < MODES; m++) {
			int worst = good; long wk = -1, bad = 0, runs = 0, gone = 0; char wop = 0;
			for (at = 0; at < calls; at++) {
				int c; char op;
				cp_(run, base);
				mode = m; sh->n = 0;
				CHILD({ armed = 1; put(run, 900000); });
				op = sh->op[at]; mode = KILL; c = alive(run, n); runs++; gone += emptied(run, len(f));
				if (c < good - 1) bad++;
				if (c < worst) { worst = c; wk = at; wop = op; }
			}
			printf("  %-22s %4ld runs: %ld lose more than one entry; the pack emptied in %ld; worst %d of %d left%s", modes[m], runs, bad, gone, worst, good, wk < 0 ? "\n" : "");
				broken += bad != 0 || gone != 0;
			if (wk >= 0) printf(", at call %ld (%c)\n", wk, wop);
		}
	}
	/* one bit flipped, or the file cut, everywhere it matters */
	{ static const char *fs[] = {"lock", "I1.idx", "P1.pack"}; unsigned n = 25, k; int i; size_max = 900; mib = NULL;
	  mk_(base);
	  CHILD(for (k = 0; k < n; k++) put(base, k));
	  for (i = 0; i < 3; i++) { int what; for (what = 0; what < 2; what++) {
		long L, o, step, bad = 0, runs = 0, first = -1, gone = 0, P; char pf[600]; int worst = (int)n;
		snprintf(f, sizeof f, "%s/pack/%s", base, fs[i]); L = len(f); snprintf(pf, sizeof pf, "%s/pack/P1.pack", base); P = len(pf); step = what ? (i ? L / 150 + 1 : 1) : i == 0 ? 3 : i == 1 ? 3 : L * 8 / 400;
		for (o = 0; o < (what ? L : i == 1 ? 32 * 8 : L * 8); o += step) {
			int c; char g[600];
			cp_(run, base);
			snprintf(g, sizeof g, "%s/pack/%s", run, fs[i]);
			if (what) { if (truncate(g, o)) return 3; } else flip(g, o / 8, (int)(o % 8));
			c = alive(run, n); runs++; gone += emptied(run, what && i == 2 ? o : P);
			if (what && i == 2) { long e = 16; int have = 0; for (k = 0; k < n; k++) { e += (long)((32 + 13 + mix(k) % size_max + 15) & ~15u); have += e <= o; } c += (int)n - have; }
			if (c < worst) { worst = c; first = o; } if (c < (int)n - 1) bad++;
		}
		printf("%s, %s: %ld runs, %ld lose more than one entry; the pack emptied in %ld; worst %d of %u left at %s %ld\n", fs[i], what ? "cut" : "one bit flipped", runs, bad, gone, worst, n, what ? "byte" : "bit", first);
		broken += gone != 0 || (i > 0 && bad != 0); /* a damaged lock file: the pack is left alone, and named */
	  } } }
	/* the table gone, and one that cannot be written: one put, and every entry is there, or the pack is as it was */
	for (s = 0; s < 2; s++) {
		unsigned n = 25, k; long was, now; int c;
		size_max = 900; mib = NULL;
		mk_(run);
		CHILD(for (k = 0; k < n; k++) put(run, k));
		snprintf(f, sizeof f, "%s/pack/P1.pack", run); was = len(f);
		snprintf(base, sizeof base, "%s/pack/I1.idx", run);
		if (s == 0 ? unlink(base) : chmod(base, 0444)) return 3;
		c = alive(run, n); now = len(f);
		printf("the table %s: %d of %u entries, the pack has %ld bytes, %ld before\n", s ? "cannot be written" : "is gone", c, n, now, was);
		broken += s == 0 || geteuid() == 0 ? c != (int)n : now != was;
		chmod(base, 0644);
	}
	rd(run);
	printf("wrong answers or crashes: %d; rules broken: %d\n", wrong, broken);
	return wrong || broken;
}
