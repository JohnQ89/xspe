/* SPDX-License-Identifier: GPL-3.0-or-later */
/*
 * proc.c: POSIX's calls of a process ([POSIX]) through the bitcode's sys
 * calls 14 to 32 (src/isa/cbc/sys.lisp, <xcc/sys.h>): fork, exec and wait, pipes
 * and descriptors, poll, signals and their sets, alarm, the parent's death
 * (Linux's prctl), the processors, stat and the names of a directory.
 * What the sys calls cannot do is refused with an errno, and said on stderr
 * one time (tools/xcc/README.md, B3 to B9).
 */
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <ftw.h>
#include <poll.h>
#include <signal.h>
#include <stdarg.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <sys/prctl.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <sys/time.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#include <xcc/sys.h>
#include "sysnum.h"

/* a sys call's answer as POSIX gives it: -1 with errno set for a negative one */
static long long
proc_ret(long long r)
{
	if (r < 0) {
		errno = (int)-r;
		return -1;
	}
	return r;
}

/* what the library cannot do, on stderr one time for each NAME's slot */
static void
proc_say(int *said, const char *what)
{
	if (!*said) {
		*said = 1;
		fputs(what, stderr);
	}
}

/* ---- fork, with pthread_atfork's handlers (pthread.c) ---- */

#define ATFORK_MAX 16
static struct {
	void (*prepare[ATFORK_MAX])(void), (*parent[ATFORK_MAX])(void), (*child[ATFORK_MAX])(void);
	int n;
} g_atfork;

/* the handlers of pthread_atfork: prepare in the reverse order, parent and
 * child in the order given ([POSIX] pthread_atfork) -> 0, or ENOMEM past
 * ATFORK_MAX */
int
__xcc_atfork(void (*prepare)(void), void (*parent)(void), void (*child)(void))
{
	if (g_atfork.n == ATFORK_MAX)
		return ENOMEM;
	g_atfork.prepare[g_atfork.n] = prepare;
	g_atfork.parent[g_atfork.n] = parent;
	g_atfork.child[g_atfork.n] = child;
	g_atfork.n++;
	return 0;
}

/* the streams are flushed first, so that the child does not write again
 * what the parent's buffers held */
pid_t
fork(void)
{
	long long r;
	int i;

	for (i = g_atfork.n - 1; i >= 0; i--)
		if (g_atfork.prepare[i])
			g_atfork.prepare[i]();
	fflush(NULL);
	r = proc_ret(__xcc_sys(XCC_SYS_FORK, 0, 0, 0, 0, 0, 0));
	for (i = 0; i < g_atfork.n; i++) {
		void (*f)(void) = r == 0 ? g_atfork.child[i] : g_atfork.parent[i];

		if (f)
			f();
	}
	return (pid_t)r;
}

/* the options: WNOHANG only; another is EINVAL */
pid_t
waitpid(pid_t p, int *s, int o)
{
	if (o & ~WNOHANG) {
		errno = EINVAL;
		return -1;
	}
	return (pid_t)proc_ret(__xcc_sys(XCC_SYS_WAIT, p, (long long)(uintptr_t)s, o, 0, 0, 0));
}

pid_t wait(int *s) { return waitpid(-1, s, 0); }

int
pipe(int fd[2])
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_PIPE, (long long)(uintptr_t)fd, 0, 0, 0, 0, 0));
}

int dup(int fd) { return (int)proc_ret(__xcc_sys(XCC_SYS_DUP, fd, 0, 0, 0, 0, 0)); }
int dup2(int a, int b) { return (int)proc_ret(__xcc_sys(XCC_SYS_DUP2, a, b, 0, 0, 0, 0)); }
int kill(pid_t p, int s) { return (int)proc_ret(__xcc_sys(XCC_SYS_KILL, p, s, 0, 0, 0, 0)); }
int raise(int s) { return kill(getpid(), s); }
pid_t getppid(void) { return (pid_t)__xcc_sys(XCC_SYS_GETPPID, 0, 0, 0, 0, 0, 0); }
unsigned alarm(unsigned s) { return (unsigned)__xcc_sys(XCC_SYS_ALARM, s, 0, 0, 0, 0, 0); }

/* struct pollfd is the sys call's entry: 8 bytes, the descriptor, the
 * events asked, the events that came */
int
poll(struct pollfd *f, nfds_t n, int t)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_POLL, (long long)(uintptr_t)f, (long long)n, t, 0, 0, 0));
}

/* Linux's prctl: PR_SET_PDEATHSIG only; another option is EINVAL */
int
prctl(int o, unsigned long a, unsigned long b, unsigned long c, unsigned long d)
{
	(void)b, (void)c, (void)d;
	if (o != PR_SET_PDEATHSIG) {
		errno = EINVAL;
		return -1;
	}
	return (int)proc_ret(__xcc_sys(XCC_SYS_PARENT_DEATH, (long long)a, 0, 0, 0, 0, 0));
}

/* _SC_NPROCESSORS_ONLN and _SC_PAGESIZE; another name is EINVAL */
long
sysconf(int n)
{
	if (n == _SC_NPROCESSORS_ONLN)
		return (long)__xcc_sys(XCC_SYS_CPUS, 0, 0, 0, 0, 0, 0);
	if (n == _SC_PAGESIZE)
		return (long)__xcc_sys(XCC_SYS_PAGESIZE, 0, 0, 0, 0, 0, 0);
	errno = EINVAL;
	return -1;
}

/* the program at P in place of this one, with this process's environment:
 * returns only on failure ([POSIX] exec). execvp takes P as it is when it
 * has a '/', else each directory of PATH in turn */
int
execv(const char *p, char *const a[])
{
	fflush(NULL);
	return (int)proc_ret(__xcc_sys(XCC_SYS_EXEC, (long long)(uintptr_t)p, (long long)(uintptr_t)a, 0, 0, 0, 0));
}

int
execvp(const char *f, char *const a[])
{
	const char *path, *e;
	char full[4096];
	int err = ENOENT;
	size_t n, m;

	if (strchr(f, '/') != NULL)
		return execv(f, a);
	path = getenv("PATH");
	if (path == NULL)
		path = "/usr/bin:/bin";
	m = strlen(f);
	for (;;) {
		e = strchr(path, ':');
		n = e ? (size_t)(e - path) : strlen(path);
		if (n + m + 2 <= sizeof full) {
			memcpy(full, n ? path : ".", n ? n : 1);
			full[n ? n : 1] = '/';
			memcpy(full + (n ? n : 1) + 1, f, m + 1);
			execv(full, a);
			if (errno != ENOENT)
				err = errno;
		}
		if (e == NULL)
			break;
		path = e + 1;
	}
	errno = err;
	return -1;
}

/* ---- files and directories ---- */

mode_t umask(mode_t m) { return (mode_t)__xcc_sys(XCC_SYS_UMASK, m, 0, 0, 0, 0, 0); }

/* the working directory's path into B, N bytes with its ending zero: B, or NULL with errno (ERANGE where it does
 * not fit, EINVAL for no room at all). POSIX leaves a null B open; glibc's allocation for it is not done here */
char *
getcwd(char *b, size_t n)
{
	if (b == NULL || n == 0) {
		errno = EINVAL;
		return NULL;
	}
	return proc_ret(__xcc_sys(XCC_SYS_GETCWD, (long long)(uintptr_t)b, (long long)n, 0, 0, 0, 0)) < 0 ? NULL : b;
}

int
chmod(const char *p, mode_t m)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_CHMOD, (long long)(uintptr_t)p, m, 0, 0, 0, 0));
}

int
stat(const char *restrict p, struct stat *restrict b)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_STAT, (long long)(uintptr_t)p, (long long)(uintptr_t)b, 0, 0, 0, 0));
}

/* futimens: NULL sets to now (sys touch), explicit times go through sys utimensat with path 0 */
int
futimens(int fd, const struct timespec t[2])
{
	if (t == NULL)
		return (int)proc_ret(__xcc_sys(XCC_SYS_TOUCH, fd, 0, 0, 0, 0, 0));
	return (int)proc_ret(__xcc_sys(XCC_SYS_UTIMENSAT, fd, 0, (long long)(uintptr_t)t, 0, 0, 0));
}

int
utimensat(int dirfd, const char *p, const struct timespec t[2], int flags)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_UTIMENSAT, dirfd, (long long)(uintptr_t)p, (long long)(uintptr_t)t,
	    flags, 0, 0));
}

/* ---- B1: extended file and filesystem calls (sys 33..45) ---- */

ssize_t
pread(int fd, void *b, size_t n, off_t o)
{
	return (ssize_t)proc_ret(__xcc_sys(XCC_SYS_PREAD, fd, (long long)(uintptr_t)b, (long long)n, (long long)o,
	    0, 0));
}

ssize_t
pwrite(int fd, const void *b, size_t n, off_t o)
{
	return (ssize_t)proc_ret(__xcc_sys(XCC_SYS_PWRITE, fd, (long long)(uintptr_t)b, (long long)n, (long long)o,
	    0, 0));
}

int
fstat(int fd, struct stat *b)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_FSTAT, fd, (long long)(uintptr_t)b, 0, 0, 0, 0));
}

int
lstat(const char *restrict p, struct stat *restrict b)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_LSTAT, (long long)(uintptr_t)p, (long long)(uintptr_t)b, 0, 0, 0, 0));
}

int
ftruncate(int fd, off_t l)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_FTRUNCATE, fd, (long long)l, 0, 0, 0, 0));
}

int
fcntl(int fd, int c, ...)
{
	long arg = 0;

	if (c == F_DUPFD || c == F_SETFD || c == F_SETFL || c == F_DUPFD_CLOEXEC || c == F_ADD_SEALS) {
		va_list ap;

		va_start(ap, c);
		arg = va_arg(ap, long);
		va_end(ap);
	}
	return (int)proc_ret(__xcc_sys(XCC_SYS_FCNTL, fd, c, (long long)arg, 0, 0, 0));
}

int
mkdir(const char *p, mode_t m)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_MKDIR, (long long)(uintptr_t)p, m, 0, 0, 0, 0));
}

int
rmdir(const char *p)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_RMDIR, (long long)(uintptr_t)p, 0, 0, 0, 0, 0));
}

ssize_t
readlink(const char *restrict p, char *restrict b, size_t n)
{
	return (ssize_t)proc_ret(__xcc_sys(XCC_SYS_READLINK, (long long)(uintptr_t)p, (long long)(uintptr_t)b,
	    (long long)n, 0, 0, 0));
}

int
access(const char *p, int m)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_ACCESS, (long long)(uintptr_t)p, m, 0, 0, 0, 0));
}

long
pathconf(const char *p, int n)
{
	return (long)proc_ret(__xcc_sys(XCC_SYS_PATHCONF, (long long)(uintptr_t)p, n, 0, 0, 0, 0));
}

int fsync(int fd) { return (int)proc_ret(__xcc_sys(XCC_SYS_FSYNC, fd, 0, 0, 0, 0, 0)); }
int fdatasync(int fd) { return (int)proc_ret(__xcc_sys(XCC_SYS_FSYNC, fd, 1, 0, 0, 0, 0)); }

/* mkdtemp: replace trailing "XXXXXX" with a unique directory created via mkdir(0700) */
char *
mkdtemp(char *t)
{
	static const char alnum[] = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz";
	static uint64_t seq;
	size_t n = strlen(t);
	int tries, i;
	uint64_t seed;

	if (n < 6 || memcmp(t + n - 6, "XXXXXX", 6) != 0) {
		errno = EINVAL;
		return NULL;
	}
	seed = ((uint64_t)getpid() << 20) ^ (++seq * 6364136223846793005ULL) ^ (uintptr_t)t;
	for (tries = 0; tries < 256; tries++) {
		uint64_t v = seed + (uint64_t)tries * 2654435761ULL;

		for (i = 0; i < 6; i++) {
			t[n - 6 + (size_t)i] = alnum[v % 62];
			v /= 62;
		}
		if (mkdir(t, 0700) == 0)
			return t;
		if (errno != EEXIST)
			return NULL;
	}
	errno = EEXIST;
	return NULL;
}

/* nftw / ftw: recursive tree walk over opendir/readdir + stat/lstat ([POSIX] nftw) */
static int
nftw_base(const char *p)
{
	const char *s = strrchr(p, '/');

	return s ? (int)(s - p + 1) : 0;
}

static int
nftw_walk(const char *path, int (*fn)(const char *, const struct stat *, int, struct FTW *), int level, int flags)
{
	struct stat sb;
	struct FTW info;
	int st_rc, tf, rc;

	info.base = nftw_base(path);
	info.level = level;
	st_rc = (flags & FTW_PHYS) ? lstat(path, &sb) : stat(path, &sb);
	if (st_rc != 0) {
		if (!(flags & FTW_PHYS) && lstat(path, &sb) == 0 && S_ISLNK(sb.st_mode))
			return fn(path, &sb, FTW_SLN, &info);
		memset(&sb, 0, sizeof sb);
		return fn(path, &sb, FTW_NS, &info);
	}
	if (S_ISLNK(sb.st_mode))
		return fn(path, &sb, FTW_SL, &info);
	if (!S_ISDIR(sb.st_mode))
		return fn(path, &sb, FTW_F, &info);
	{
		DIR *d = opendir(path);
		struct dirent *de;
		size_t plen = strlen(path);
		int need_slash = plen > 0 && path[plen - 1] != '/';

		if (d == NULL)
			return fn(path, &sb, FTW_DNR, &info);
		if (!(flags & FTW_DEPTH)) {
			rc = fn(path, &sb, FTW_D, &info);
			if (rc != 0) {
				closedir(d);
				return rc;
			}
		}
		while ((de = readdir(d)) != NULL) {
			size_t nlen;
			char *child;

			if (strcmp(de->d_name, ".") == 0 || strcmp(de->d_name, "..") == 0)
				continue;
			nlen = strlen(de->d_name);
			child = malloc(plen + (size_t)need_slash + nlen + 1);
			if (child == NULL) {
				closedir(d);
				errno = ENOMEM;
				return -1;
			}
			memcpy(child, path, plen);
			if (need_slash)
				child[plen] = '/';
			memcpy(child + plen + (size_t)need_slash, de->d_name, nlen + 1);
			rc = nftw_walk(child, fn, level + 1, flags);
			free(child);
			if (rc != 0) {
				closedir(d);
				return rc;
			}
		}
		closedir(d);
		tf = (flags & FTW_DEPTH) ? FTW_DP : FTW_D;
		if (flags & FTW_DEPTH)
			return fn(path, &sb, tf, &info);
	}
	return 0;
}

int
nftw(const char *p, int (*fn)(const char *, const struct stat *, int, struct FTW *), int n, int f)
{
	(void)n;
	return nftw_walk(p, fn, 0, f);
}

static int (*g_ftw_fn)(const char *, const struct stat *, int);

static int
ftw_tramp(const char *p, const struct stat *sb, int tf, struct FTW *info)
{
	(void)info;
	return g_ftw_fn(p, sb, tf);
}

int
ftw(const char *p, int (*fn)(const char *, const struct stat *, int), int n)
{
	g_ftw_fn = fn;
	return nftw(p, ftw_tramp, n, 0);
}

/* ---- B2: memory mapping calls (sys 46..50) ---- */

void *
mmap(void *a, size_t n, int p, int f, int fd, off_t o)
{
	long long r = __xcc_sys(XCC_SYS_MMAP_EX, (long long)(uintptr_t)a, (long long)n, p, f, fd, (long long)o);

	if (r < 0) {
		errno = (int)-r;
		return MAP_FAILED;
	}
	return (void *)(uintptr_t)r;
}

int
munmap(void *a, size_t n)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_MUNMAP_EX, (long long)(uintptr_t)a, (long long)n, 0, 0, 0, 0));
}

int
mprotect(void *a, size_t n, int p)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_MPROTECT, (long long)(uintptr_t)a, (long long)n, p, 0, 0, 0));
}

int
mincore(void *a, size_t n, unsigned char *v)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_MINCORE, (long long)(uintptr_t)a, (long long)n,
	    (long long)(uintptr_t)v, 0, 0, 0));
}

int
memfd_create(const char *name, unsigned int flags)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_MEMFD_CREATE, (long long)(uintptr_t)name, flags, 0, 0, 0, 0));
}

/* ---- B4: time and signal masks (sys 51..53) ---- */

int
nanosleep(const struct timespec *r, struct timespec *rem)
{
	return (int)proc_ret(__xcc_sys(XCC_SYS_NANOSLEEP, (long long)(uintptr_t)r, (long long)(uintptr_t)rem,
	    0, 0, 0, 0));
}

int sigprocmask(int how, const sigset_t *restrict set, sigset_t *restrict oldset);

int
sigprocmask(int how, const sigset_t *restrict set, sigset_t *restrict oldset)
{
	uint64_t in = 0, out = 0;
	long long r;

	if (set != NULL)
		in = (uint64_t)set->__val[0];
	r = proc_ret(__xcc_sys(XCC_SYS_SIGPROCMASK, how, set ? (long long)(uintptr_t)&in : 0,
	    oldset ? (long long)(uintptr_t)&out : 0, 0, 0, 0));
	if (r < 0)
		return -1;
	if (oldset != NULL) {
		memset(oldset, 0, sizeof *oldset);
		oldset->__val[0] = (unsigned long)out;
	}
	return 0;
}

/* ---- B5: device ioctl and portable syscall (sys 54..55) ---- */

int
ioctl(int fd, unsigned long req, ...)
{
	unsigned long arg = 0;

	if (_IOC_DIR(req) != _IOC_NONE || _IOC_SIZE(req) != 0 || req == FIONREAD || req == FIONBIO) {
		va_list ap;

		va_start(ap, req);
		arg = va_arg(ap, unsigned long);
		va_end(ap);
	}
	return (int)proc_ret(__xcc_sys(XCC_SYS_IOCTL, fd, (long long)req, (long long)arg, 0, 0, 0));
}

long
syscall(long nr, ...)
{
	long long a0 = 0, a1 = 0, a2 = 0, a3 = 0, a4 = 0;

	if (nr == SYS_memfd_create) {
		va_list ap;

		va_start(ap, nr);
		a0 = (long long)va_arg(ap, long);
		a1 = (long long)va_arg(ap, long);
		va_end(ap);
	} else if (nr == SYS_sched_setaffinity) {
		va_list ap;

		va_start(ap, nr);
		a0 = (long long)va_arg(ap, long);
		a1 = (long long)va_arg(ap, long);
		a2 = (long long)va_arg(ap, long);
		va_end(ap);
	} else if (nr == SYS_futex) {
		va_list ap;

		va_start(ap, nr);
		a0 = (long long)va_arg(ap, long);
		a1 = (long long)va_arg(ap, long);
		a2 = (long long)va_arg(ap, long);
		if ((a1 & 0x7f) == 0) /* FUTEX_WAIT */
			a3 = (long long)va_arg(ap, long);
		va_end(ap);
	}
	return (long)proc_ret(__xcc_sys(XCC_SYS_SYSCALL, (long long)nr, a0, a1, a2, a3, a4));
}

/* a directory: its names, all read at opendir (the sys call dir), given
 * one at a time; d_ino is 0 and d_type DT_UNKNOWN (0) */
struct __dirstream {
	char *names;
	size_t len, at;
	struct dirent ent;
};

DIR *
opendir(const char *p)
{
	DIR *d = calloc(1, sizeof *d);
	long long n, want = 4096;

	if (d == NULL)
		return NULL;
	for (;;) {
		d->names = malloc((size_t)want);
		if (d->names == NULL) {
			free(d);
			return NULL;
		}
		n = proc_ret(__xcc_sys(XCC_SYS_DIR, (long long)(uintptr_t)p, (long long)(uintptr_t)d->names, want, 0,
		    0, 0));
		if (n < 0) {
			free(d->names);
			free(d);
			return NULL;
		}
		if (n <= want)
			break;
		/* the names did not fit: once more with room for them, and for more that came since */
		free(d->names);
		want = n + n / 4 + 256;
	}
	d->len = (size_t)n;
	return d;
}

struct dirent *
readdir(DIR *d)
{
	size_t n;

	if (d->at >= d->len)
		return NULL;
	n = strlen(d->names + d->at);
	if (n >= sizeof d->ent.d_name)
		n = sizeof d->ent.d_name - 1;
	memcpy(d->ent.d_name, d->names + d->at, n);
	d->ent.d_name[n] = 0;
	d->at += strlen(d->names + d->at) + 1;
	return &d->ent;
}

int
closedir(DIR *d)
{
	free(d->names);
	free(d);
	return 0;
}

/* ---- signals ---- */

/* The handlers this program set: the sys call gives back the one before,
 * and sigaction asks without a change too. The sys call takes a handler's
 * address (a function of the image), 0 for SIG_DFL and 1 for SIG_IGN. A
 * handler runs on a state of its own, one at a time (tools/cbcaot/runtime.c):
 * there is no signal mask, so sa_mask is not kept, and SA_SIGINFO (a
 * handler of three arguments) is refused with ENOSYS */
static sighandler_t g_sig[32];
static int g_sig_flags[32];
static sigset_t g_sig_mask[32];

sighandler_t
signal(int s, sighandler_t h)
{
	long long r;

	if (s <= 0 || s >= 32) {
		errno = EINVAL;
		return SIG_ERR;
	}
	r = proc_ret(__xcc_sys(XCC_SYS_SIGNAL, s, (long long)(uintptr_t)h, 0, 0, 0, 0));
	if (r < 0)
		return SIG_ERR;
	g_sig[s] = h;
	g_sig_flags[s] = SA_RESTART;
	memset(&g_sig_mask[s], 0, sizeof g_sig_mask[s]);
	return (sighandler_t)(uintptr_t)r;
}

int
sigaction(int s, const struct sigaction *restrict a, struct sigaction *restrict o)
{
	sighandler_t was;
	int was_flags;
	sigset_t was_mask;

	if (s <= 0 || s >= 32) {
		errno = EINVAL;
		return -1;
	}
	was = g_sig[s];
	was_flags = g_sig_flags[s];
	was_mask = g_sig_mask[s];
	if (a != NULL) {
		uintptr_t fn = (a->sa_flags & SA_SIGINFO) ? (uintptr_t)a->sa_sigaction : (uintptr_t)a->sa_handler;
		long long r = proc_ret(__xcc_sys(XCC_SYS_SIGACTION_EX, s, (long long)fn, a->sa_flags,
		    (long long)(uint64_t)a->sa_mask.__val[0], 0, 0));

		if (r < 0)
			return -1;
		g_sig[s] = (sighandler_t)fn;
		g_sig_flags[s] = a->sa_flags;
		g_sig_mask[s] = a->sa_mask;
	}
	if (o != NULL) {
		memset(o, 0, sizeof *o);
		o->sa_handler = was;
		o->sa_flags = was_flags;
		o->sa_mask = was_mask;
	}
	return 0;
}

int sigemptyset(sigset_t *m) { memset(m, 0, sizeof *m); return 0; }
int sigfillset(sigset_t *m) { memset(m, 0xFF, sizeof *m); return 0; }

static int
sig_bit(int s, unsigned long *bit)
{
	if (s <= 0 || s > 1024) {
		errno = EINVAL;
		return 0;
	}
	*bit = 1UL << ((s - 1) % 64);
	return 1;
}

int
sigaddset(sigset_t *m, int s)
{
	unsigned long b;

	if (!sig_bit(s, &b))
		return -1;
	m->__val[(s - 1) / 64] |= b;
	return 0;
}

int
sigdelset(sigset_t *m, int s)
{
	unsigned long b;

	if (!sig_bit(s, &b))
		return -1;
	m->__val[(s - 1) / 64] &= ~b;
	return 0;
}

int
sigismember(const sigset_t *m, int s)
{
	unsigned long b;

	if (!sig_bit(s, &b))
		return -1;
	return (m->__val[(s - 1) / 64] & b) != 0;
}

/* no interval timer reaches the program: refused with ENOSYS */
int
setitimer(int w, const struct itimerval *restrict v, struct itimerval *restrict o)
{
	static int said;

	(void)w, (void)v, (void)o;
	proc_say(&said, "xcc libc: setitimer: no sys call gives an interval timer (tools/xcc/README.md, B10): "
	    "ENOSYS\n");
	errno = ENOSYS;
	return -1;
}

/* POSIX's _exit: the end with no handlers and no flush, as _Exit ([POSIX]) */
_Noreturn void _exit(int s) { _Exit(s); }
