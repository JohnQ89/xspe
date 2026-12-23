/* pack.c - the kept plan searches in one file instead of one file each (docs/ctil.md, "The searches' pack").
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * DIR/pack holds:
 *
 *   lock         the lock of whoever writes, and which files are the current ones: "ctil pack 1", their two numbers
 *   P<n>.pack    the entries, one after another in the order they were kept: a head, the name, the bytes, zeros up
 *                to 16. Nothing in it is changed, so a reader needs no lock
 *   I<n>.idx     where each entry is: a table of 16-byte places, open addressing by the name's hash. A place also
 *                has the hour of its last use
 *
 * A read is one read of 512 bytes of the table and one of the entry, whole: the head, the name and a sum over
 * both say whether it is the one asked for, so a place that is half written or points nowhere is a miss.
 * Everything goes by position in the file, no mapping: a pack may be larger than a 32-bit host's memory.
 *
 * A writer holds the lock, or keeps its entry as a single file when it does not get it soon. It puts the entry at the end, then its place, then how far the table covers the pack.
 * If one ends in between, the next one finds the entries that the table does not cover, takes the whole ones and
 * cuts a half one off, and says so.
 *
 * The pack is what counts, the table is only made from it. One that is missing, damaged, or covers more than there
 * is (a power cut) is made again from the pack, and nothing is taken off the pack before every byte of the rest was
 * read. What cannot be read, opened or written is no damage: the pack is left as it is, and named.
 *
 * Past the limit (--set search-cache-max=MIB) the entries used last are written into a new pack, in the order of
 * their use, up to three quarters of it. The old files are removed: whoever has them open reads on in them.
 */
#define _FILE_OFFSET_BITS 64 /* a pack may pass 2 GiB on a 32-bit host */
#define _POSIX_C_SOURCE 200809L /* pread, pwrite, ftruncate, fcntl's locks */
#ifdef __APPLE__
#define _DARWIN_C_SOURCE
#endif
#include "lisp.h"

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#if defined(__xspe_cc__) || defined(__MSDOS__)
/* no pack: xcc's fcntl.h has no locks, MS-DOS has none */
#elif defined(_WIN32)
#define PACK_WIN32
#include <windows.h>
#elif defined(__unix__) || defined(__APPLE__) || defined(__HAIKU__)
#define PACK_POSIX
#include <errno.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>
#endif

#if !defined(PACK_WIN32) && !defined(PACK_POSIX)

unsigned char *pack_get(const char *dir, const char *name, size_t *n)
{
	(void)dir, (void)name, (void)n;
	return NULL;
}
int pack_put(const char *dir, const char *name, const void *p, size_t n)
{
	(void)dir, (void)name, (void)p, (void)n;
	return 0;
}
void pack_each(const char *dir, void (*f)(void *, const char *, size_t, size_t), void *u)
{
	(void)dir, (void)f, (void)u;
}

#else

#define PACK_MARK 0x314B5043u /* "CPK1" as this host's bytes: another byte order's pack is another file kind */
#define REC_MARK 0x31434552u  /* "REC1" */
#define CLUSTER 32u           /* places read at once: 512 bytes */
#ifndef FIRST_PLACES
#define FIRST_PLACES (1u << 14)
#endif

typedef struct { /* the lock file, whole */
	char what[16];
	uint32_t mark, pack, table, sum;
} pk_lockfile;

typedef struct {
	uint32_t mark, places;    /* a power of two */
	uint64_t covered;         /* the pack's bytes that the table knows */
	uint32_t count, replaced; /* 1: another table has taken this one's place */
	uint64_t spare;
} pk_table; /* 32 bytes, at the table's start; the places follow it */

typedef struct {
	uint64_t key; /* the hash's low 48 bits, then the hour of the last use in 16 */
	uint64_t at;  /* the entry's place in the pack in 40 bits, then its length in 24, both in 16 bytes; 0: none */
} pk_place;

typedef struct {
	uint32_t mark, name_n;
	uint64_t n, hash, sum;
} pk_rec; /* 32 bytes */

typedef char pk_sizes[sizeof(pk_table) == 32 && sizeof(pk_place) == 16 && sizeof(pk_rec) == 32 ? 1 : -1];

/* ---- files by position ---- */

#ifdef PACK_WIN32
typedef HANDLE pk_file;
#define PK_NONE INVALID_HANDLE_VALUE
static pk_file pk_open(const char *path, int make)
{
	return CreateFileA(path, GENERIC_READ | GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, NULL,
			   make ? OPEN_ALWAYS : OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
}
static void pk_close(pk_file f) { CloseHandle(f); }
static size_t pk_read(pk_file f, void *p, size_t n, uint64_t at)
{
	size_t got = 0;
	while (got < n) {
		OVERLAPPED o;
		DWORD r = 0, w = n - got > 0x40000000u ? 0x40000000u : (DWORD)(n - got);
		memset(&o, 0, sizeof o);
		o.Offset = (DWORD)(at + got);
		o.OffsetHigh = (DWORD)((at + got) >> 32);
		if (!ReadFile(f, (char *)p + got, w, &r, &o) || r == 0)
			break;
		got += r;
	}
	return got;
}
static int pk_write(pk_file f, const void *p, size_t n, uint64_t at)
{
	size_t put = 0;
	while (put < n) {
		OVERLAPPED o;
		DWORD r = 0, w = n - put > 0x40000000u ? 0x40000000u : (DWORD)(n - put);
		memset(&o, 0, sizeof o);
		o.Offset = (DWORD)(at + put);
		o.OffsetHigh = (DWORD)((at + put) >> 32);
		if (!WriteFile(f, (const char *)p + put, w, &r, &o) || r == 0)
			return 0;
		put += r;
	}
	return 1;
}
static uint64_t pk_size(pk_file f)
{
	LARGE_INTEGER s;
	return GetFileSizeEx(f, &s) ? (uint64_t)s.QuadPart : 0;
}
static int pk_cut(pk_file f, uint64_t n)
{
	LARGE_INTEGER s;
	s.QuadPart = (LONGLONG)n;
	return SetFilePointerEx(f, s, NULL, FILE_BEGIN) && SetEndOfFile(f);
}
/* a byte far past the end: Windows' locks keep others from reading what they cover */
static int pk_trylock(pk_file f)
{
	OVERLAPPED o;
	memset(&o, 0, sizeof o);
	o.OffsetHigh = 0x40000000u;
	if (LockFileEx(f, LOCKFILE_EXCLUSIVE_LOCK | LOCKFILE_FAIL_IMMEDIATELY, 0, 1, 0, &o))
		return 1;
	return GetLastError() == ERROR_LOCK_VIOLATION || GetLastError() == ERROR_IO_PENDING ? 0 : -1;
}
static int pk_missing(void) { return GetLastError() == ERROR_FILE_NOT_FOUND || GetLastError() == ERROR_PATH_NOT_FOUND; }
static void pk_sync(pk_file f) { FlushFileBuffers(f); }
static void pk_nap(void) { Sleep(1); }
static void pk_unlock(pk_file f)
{
	OVERLAPPED o;
	memset(&o, 0, sizeof o);
	o.OffsetHigh = 0x40000000u;
	UnlockFileEx(f, 0, 1, 0, &o);
}
static void pk_mkdir(const char *path) { CreateDirectoryA(path, NULL); }
#else
typedef int pk_file;
#define PK_NONE (-1)
static pk_file pk_open(const char *path, int make)
{
	return open(path, O_RDWR | O_CLOEXEC | (make ? O_CREAT : 0), 0666);
}
static void pk_close(pk_file f) { close(f); }
static size_t pk_read(pk_file f, void *p, size_t n, uint64_t at)
{
	size_t got = 0;
	while (got < n) {
		ssize_t r = pread(f, (char *)p + got, n - got, (off_t)(at + got));
		if (r < 0 && errno == EINTR)
			continue;
		if (r <= 0)
			break;
		got += (size_t)r;
	}
	return got;
}
static int pk_write(pk_file f, const void *p, size_t n, uint64_t at)
{
	size_t put = 0;
	while (put < n) {
		ssize_t r = pwrite(f, (const char *)p + put, n - put, (off_t)(at + put));
		if (r < 0 && errno == EINTR)
			continue;
		if (r <= 0)
			return 0;
		put += (size_t)r;
	}
	return 1;
}
static uint64_t pk_size(pk_file f)
{
	struct stat s;
	return fstat(f, &s) == 0 ? (uint64_t)s.st_size : 0;
}
static int pk_cut(pk_file f, uint64_t n) { return ftruncate(f, (off_t)n) == 0; }
/* fcntl's lock is the process's own: flock's would be shared with a worker forked after the file was opened */
static int pk_trylock(pk_file f)
{
	struct flock l;
	memset(&l, 0, sizeof l);
	l.l_type = F_WRLCK;
	l.l_whence = SEEK_SET;
	if (fcntl(f, F_SETLK, &l) == 0)
		return 1;
	return errno == EACCES || errno == EAGAIN || errno == EINTR ? 0 : -1;
}
static int pk_missing(void) { return errno == ENOENT; }
static void pk_sync(pk_file f) { (void)fsync(f); }
static void pk_nap(void)
{
	struct timespec t = {0, 1000000};
	nanosleep(&t, NULL);
}
static void pk_unlock(pk_file f)
{
	struct flock l;
	memset(&l, 0, sizeof l);
	l.l_type = F_UNLCK;
	l.l_whence = SEEK_SET;
	(void)fcntl(f, F_SETLK, &l);
}
static void pk_mkdir(const char *path) { (void)mkdir(path, 0777); }
#endif

/* the lock, within about two seconds: whoever has it may be stopped (SIGSTOP), or writing a pack anew for a while.
   -> 0: not in that time; -1: there are no locks here */
static int pk_lock(pk_file f)
{
	int i, got;
	for (i = 0; i < 2000; i++) {
		if ((got = pk_trylock(f)) != 0)
			return got;
		pk_nap();
	}
	return 0;
}

/* ---- the open pack ---- */

static struct {
	char *dir;      /* the folder it is of; NULL: none open */
	int bad;        /* it cannot be used: said once, and the caller goes on with single files */
	int hurt;       /* an entry with a wrong sum was met: said once */
	int full;       /* no room for a smaller pack: not tried again */
	pk_file lock, pack, table;
	uint32_t pack_n, table_n, places;
} pk;

static const char pk_what[16] = "ctil pack 1\n";

static uint64_t pk_hash(const void *p, size_t n)
{
	const unsigned char *b = p;
	uint64_t h = 0xCBF29CE484222325u;
	while (n--)
		h = (h ^ *b++) * 0x100000001B3u;
	h ^= h >> 32; /* FNV's low bits, which place the entry, get the high ones too */
	return h * 0x9E3779B97F4A7C15u >> 8;
}

/* a sum over the name and the bytes, 8 at a time: it finds a write that did not reach the disk, not malice */
static uint64_t pk_sum(uint64_t s, const void *p, size_t n)
{
	const unsigned char *b = p;
	uint64_t w;
	for (; n >= 8; n -= 8, b += 8) {
		memcpy(&w, b, 8);
		s = (s ^ w) * 0x9E3779B97F4A7C15u;
		s ^= s >> 29;
	}
	w = n;
	while (n--)
		w = w << 8 | b[n];
	s = (s ^ w) * 0x9E3779B97F4A7C15u;
	return s ^ s >> 32;
}

static uint32_t pk_hour(void)
{
	time_t t = time(NULL);
	uint64_t h = t > (time_t)1767225600 ? ((uint64_t)t - 1767225600u) / 3600 : 0; /* from 2026 on: 7 years in 16 bits */
	return h > 0xFFFF ? 0xFFFF : (uint32_t)h;
}

static uint32_t lock_sum(uint32_t pack, uint32_t table) { return (pack * 0x9E3779B1u ^ table) * 0x85EBCA77u ^ PACK_MARK; }

static char *pk_path(const char *dir, const char *kind, uint32_t n, const char *end)
{
	size_t room = strlen(dir) + 64;
	char *p = malloc(room);
	if (p)
		snprintf(p, room, kind[0] == 'l' ? "%s/pack/%s" : "%s/pack/%s%lu%s", dir, kind, (unsigned long)n, end);
	return p;
}

static pk_file pk_open_n(const char *dir, const char *kind, uint32_t n, const char *end, int make)
{
	char *p = pk_path(dir, kind, n, end);
	pk_file f = p ? pk_open(p, make) : PK_NONE;
	free(p);
	return f;
}

static void pk_remove(const char *dir, const char *kind, uint32_t n, const char *end)
{
	char *p = pk_path(dir, kind, n, end);
	if (p)
		remove(p);
	free(p);
}

static void pk_drop(void)
{
	if (pk.pack != PK_NONE)
		pk_close(pk.pack);
	if (pk.table != PK_NONE)
		pk_close(pk.table);
	pk.pack = pk.table = PK_NONE;
}

static int pk_fail(const char *why)
{
	if (!pk.bad)
		fprintf(stderr, "ctil: the searches' pack in %s/pack: %s; its entries are kept as single files\n", pk.dir, why);
	pk.bad = 1;
	pk_drop();
	return 0;
}

/* the current files, as the lock file names them. NONE: there is no pack yet, the lock file is empty. GOOD: both are
   open. TABLE: the pack is open, its table is missing or no whole table. GONE: the pack that is named is missing.
   BAD: they cannot be used, which is said */
enum { PK_BAD, PK_NEW, PK_GOOD, PK_TABLE, PK_GONE };
static int pk_load(void)
{
	pk_lockfile l;
	pk_table t;
	size_t n;
	pk_drop();
	if (pk_size(pk.lock) == 0)
		return PK_NEW;
	n = pk_read(pk.lock, &l, sizeof l, 0);
	if (n == sizeof l && (memcmp(l.what, pk_what, sizeof l.what) != 0 || l.mark != PACK_MARK))
		return pk_fail("it is of another version or another byte order (delete the folder to begin a new one)");
	if (n != sizeof l || l.sum != lock_sum(l.pack, l.table))
		return pk_fail("its lock file cannot be read, or is damaged (delete the folder to begin a new one)");
	pk.pack_n = l.pack;
	pk.table_n = l.table;
	pk.pack = pk_open_n(pk.dir, "P", l.pack, ".pack", 0);
	if (pk.pack == PK_NONE)
		return pk_missing() ? PK_GONE : pk_fail("the file of the entries cannot be opened");
	pk.table = pk_open_n(pk.dir, "I", l.table, ".idx", 0);
	if (pk.table == PK_NONE)
		return pk_missing() ? PK_TABLE : pk_fail("the table cannot be opened");
	n = pk_read(pk.table, &t, sizeof t, 0);
	if (n != sizeof t && pk_size(pk.table) >= sizeof t)
		return pk_fail("the table cannot be read");
	if (n != sizeof t || t.mark != PACK_MARK || t.places < CLUSTER || (t.places & (t.places - 1)) != 0 ||
	    pk_size(pk.table) != sizeof t + (uint64_t)t.places * sizeof(pk_place)) {
		pk_close(pk.table);
		pk.table = PK_NONE;
		return PK_TABLE;
	}
	pk.places = t.places;
#if defined(PACK_POSIX) && defined(POSIX_FADV_WILLNEED)
	(void)posix_fadvise(pk.table, 0, 0, POSIX_FADV_WILLNEED); /* read as one piece, not place by place */
#endif
	return PK_GOOD;
}

/* DIR's pack open (MAKE: made when there is none) -> usable? */
static int pk_use(const char *dir, int make)
{
	char *p;
	if (!pk.dir || strcmp(pk.dir, dir) != 0) {
		if (pk.dir) {
			pk_drop();
			if (pk.lock != PK_NONE)
				pk_close(pk.lock);
			free(pk.dir);
		}
		memset(&pk, 0, sizeof pk);
		pk.lock = pk.pack = pk.table = PK_NONE;
		pk.dir = malloc(strlen(dir) + 1);
		if (!pk.dir)
			return 0;
		strcpy(pk.dir, dir);
	}
	if (pk.bad)
		return 0;
	if (pk.lock == PK_NONE) {
		if (make && (p = malloc(strlen(dir) + 8)) != NULL) {
			sprintf(p, "%s/pack", dir);
			pk_mkdir(p);
			free(p);
		}
		pk.lock = pk_open_n(dir, "lock", 0, "", make);
		if (pk.lock == PK_NONE)
			return make ? pk_fail("cannot be opened") : 0;
	}
	if (pk.pack == PK_NONE || pk.table == PK_NONE)
		(void)pk_load();
	return !pk.bad;
}

/* ---- the table ---- */

static uint64_t place_at(uint32_t i) { return sizeof(pk_table) + (uint64_t)i * sizeof(pk_place); }

/* HASH's entries: SEEN with each place that may be the name's, until it answers -> the place's number + 1, 0: none.
   FREE_AT: the first free place (numbered so too) */
static uint32_t pk_find(pk_file table, uint32_t places, uint64_t hash, int (*seen)(void *, const pk_place *), void *u,
			uint32_t *free_at)
{
	pk_place c[CLUSTER];
	uint32_t i = (uint32_t)(hash & (places - 1)), left = places;
	if (free_at)
		*free_at = 0;
	while (left > 0) {
		uint32_t base = i & ~(CLUSTER - 1), k;
		if (pk_read(table, c, sizeof c, place_at(base)) != sizeof c)
			return 0;
		for (k = i - base; k < CLUSTER && left > 0; k++, left--) {
			if (c[k].at == 0) {
				if (free_at)
					*free_at = base + k + 1;
				return 0;
			}
			if (c[k].key >> 16 == (hash & 0xFFFFFFFFFFFFu) && seen(u, &c[k]))
				return base + k + 1;
		}
		i = (base + CLUSTER) & (places - 1);
	}
	return 0;
}

typedef struct {
	const char *name;
	size_t name_n, n;
	uint64_t hash;
	unsigned char *whole; /* the entry as it is in the pack */
	pk_place at;
} pk_ask;

/* is the entry at C whole, and the one asked for? Then it stays in WHOLE */
static int pk_is(void *u, const pk_place *c)
{
	pk_ask *a = u;
	size_t n = (size_t)(c->at & 0xFFFFFF) * 16;
	uint64_t at = (c->at >> 24) * 16;
	pk_rec r;
	unsigned char *p = n >= sizeof r ? malloc(n + 1) : NULL;
	if (!p)
		return 0;
	if (pk_read(pk.pack, p, n, at) == n) {
		memcpy(&r, p, sizeof r);
		if (r.mark == REC_MARK && r.hash == a->hash && r.name_n == a->name_n && sizeof r + r.name_n <= n &&
		    r.n <= n - sizeof r - r.name_n && memcmp(p + sizeof r, a->name, a->name_n) == 0) {
			if (pk_sum(r.hash, p + sizeof r, r.name_n + (size_t)r.n) == r.sum) {
				a->whole = p;
				a->n = (size_t)r.n;
				a->at = *c;
				return 1;
			}
			if (!pk.hurt)
				fprintf(stderr, "ctil: the searches' pack in %s/pack: %s is damaged there, as if it were not kept\n", pk.dir, a->name);
			pk.hurt = 1;
		}
	}
	free(p);
	return 0;
}

/* the entry's place written: its last use is now */
static int pk_mark(pk_file table, uint32_t place, uint64_t hash, uint64_t at, uint32_t hour)
{
	pk_place c;
	c.key = hash << 16 | hour;
	c.at = at;
	return pk_write(table, &c, sizeof c, place_at(place - 1));
}

unsigned char *pack_get(const char *dir, const char *name, size_t *n)
{
	pk_ask a;
	static const uint16_t pk_one = 1; /* where a 64-bit word has its low 16 bits */
	uint32_t i;
	uint16_t hour;
	int again;
	if (!pk_use(dir, 0) || pk.pack == PK_NONE || pk.table == PK_NONE)
		return NULL;
	memset(&a, 0, sizeof a);
	a.name = name;
	a.name_n = strlen(name);
	a.hash = pk_hash(name, a.name_n);
	for (again = 0;; again = 1) {
		pk_table t;
		i = pk_find(pk.table, pk.places, a.hash, pk_is, &a, NULL);
		if (i != 0)
			break;
		if (again || pk_read(pk.table, &t, sizeof t, 0) != sizeof t || !t.replaced || pk_load() != PK_GOOD)
			return NULL;
	}
	hour = (uint16_t)pk_hour();
	if ((uint16_t)a.at.key != hour) /* its two bytes alone: a writer may have put a newer entry in this place since */
		(void)pk_write(pk.table, &hour, sizeof hour, place_at(i - 1) + (*(const unsigned char *)&pk_one ? 0 : 6));
	memmove(a.whole, a.whole + sizeof(pk_rec) + a.name_n, a.n);
	a.whole[a.n] = 0;
	*n = a.n;
	return a.whole;
}

/* ---- writing, under the lock ---- */

/* a new table of PLACES places, numbered N, empty -> it, or PK_NONE */
static pk_file table_new(uint32_t n, uint32_t places)
{
	pk_file f;
	pk_table t;
	pk_remove(pk.dir, "I", n, ".idx");
	f = pk_open_n(pk.dir, "I", n, ".idx", 1);
	memset(&t, 0, sizeof t);
	t.mark = PACK_MARK;
	t.places = places;
	t.covered = 16;
	if (f != PK_NONE && !(pk_cut(f, 0) && pk_cut(f, place_at(places)) && pk_write(f, &t, sizeof t, 0))) {
		pk_close(f);
		f = PK_NONE;
	}
	return f;
}

static int lock_say(uint32_t pack, uint32_t table)
{
	pk_lockfile l;
	memset(&l, 0, sizeof l);
	memcpy(l.what, pk_what, sizeof l.what);
	l.mark = PACK_MARK;
	l.pack = pack;
	l.table = table;
	l.sum = lock_sum(pack, table);
	return pk_write(pk.lock, &l, sizeof l, 0);
}

static int never(void *u, const pk_place *c)
{
	(void)u, (void)c;
	return 0;
}

/* the current table is not the current one any more: whoever has it open looks at the lock file again */
static void table_replaced(pk_table *t)
{
	t->replaced = 1;
	(void)pk_write(pk.table, t, sizeof *t, 0);
}

/* a table twice as large, or more, with the same entries */
static int table_grow(pk_table *t, uint32_t places)
{
	pk_file f = table_new(pk.table_n + 1, places);
	pk_place c[CLUSTER];
	pk_table u = *t;
	uint32_t i, k, at;
	int ok = 1;
	if (f == PK_NONE)
		return 0;
	for (i = 0; ok && i < t->places; i += CLUSTER) {
		ok = pk_read(pk.table, c, sizeof c, place_at(i)) == sizeof c;
		for (k = 0; ok && k < CLUSTER; k++)
			if (c[k].at) {
				(void)pk_find(f, places, c[k].key >> 16, never, NULL, &at);
				ok = at && pk_write(f, &c[k], sizeof c[k], place_at(at - 1));
			}
	}
	u.places = places;
	if (!ok || !pk_write(f, &u, sizeof u, 0) || !lock_say(pk.pack_n, pk.table_n + 1)) {
		pk_close(f);
		return 0;
	}
	table_replaced(t);
	pk_remove(pk.dir, "I", pk.table_n, ".idx");
	pk_close(pk.table);
	pk.table = f;
	pk.table_n++;
	pk.places = places;
	*t = u;
	return 1;
}

/* the entry of N bytes at AT gets its place: a new one, or that of an older entry of the same name */
static int place_add(pk_table *t, const char *name, size_t name_n, uint64_t hash, uint64_t at, size_t n, uint32_t hour)
{
	pk_ask a;
	uint32_t i, free_at;
	memset(&a, 0, sizeof a);
	a.name = name;
	a.name_n = name_n;
	a.hash = hash;
	if (t->count >= t->places / 2 && !table_grow(t, t->places * 2))
		return 0;
	i = pk_find(pk.table, pk.places, hash, pk_is, &a, &free_at);
	free(a.whole);
	if (i == 0) {
		if (free_at == 0)
			return 0;
		i = free_at;
		t->count++;
	}
	return pk_mark(pk.table, i, hash, at / 16 << 24 | n / 16, hour);
}

/* the entries from FROM on that the table does not have yet: the whole ones get their place; past a broken one the
   next whole one is looked for. END: where the last whole one ends -> 0 when something could not be read or written:
   then nothing is known of the rest */
static int pack_scan(pk_table *t, uint64_t from, uint64_t size, uint64_t *end, uint32_t *found, uint64_t *broken)
{
	uint64_t at = from;
	unsigned char *p = NULL;
	size_t room = 0;
	int ok = 1;
	*end = from;
	while (at + sizeof(pk_rec) <= size) {
		pk_rec r;
		uint64_t n;
		if (!(ok = pk_read(pk.pack, &r, sizeof r, at) == sizeof r))
			break;
		n = r.mark == REC_MARK && r.name_n < 4096 && r.n < (uint64_t)0xFFFFFF * 16 - 8192
			? (sizeof r + r.name_n + r.n + 15) & ~(uint64_t)15 : 0;
		if (n && at + n <= size) {
			if (room < n) {
				free(p);
				p = malloc((size_t)n);
				room = p ? (size_t)n : 0;
			}
			if (!(ok = p && pk_read(pk.pack, p, (size_t)n, at) == n))
				break;
			if (pk_sum(r.hash, p + sizeof r, r.name_n + (size_t)r.n) == r.sum) {
				if (!(ok = place_add(t, (char *)p + sizeof r, r.name_n, r.hash, at, (size_t)n, pk_hour())))
					break;
				at += n;
				*end = at;
				(*found)++;
				continue;
			}
		}
		at += 16;
		*broken += 16;
	}
	free(p);
	return ok;
}

/* a new empty table, named by the lock file, in place of the current one, whatever that is */
static int table_again(pk_table *t)
{
	pk_file f = table_new(pk.table_n + 1, FIRST_PLACES);
	pk_table u;
	if (f == PK_NONE)
		return 0;
	if (pk_read(f, &u, sizeof u, 0) != sizeof u || !lock_say(pk.pack_n, pk.table_n + 1)) {
		pk_close(f);
		return 0; /* the lock file has its old bytes, or half of them, and the pack is whole */
	}
	if (pk.table != PK_NONE) {
		table_replaced(t);
		pk_close(pk.table);
	}
	pk_remove(pk.dir, "I", pk.table_n, ".idx");
	pk.table = f;
	pk.table_n++;
	pk.places = u.places;
	*t = u;
	return 1;
}

/* the pack and its table agree, whatever became of the last writer -> 0: they cannot be used, the pack is as it was */
static int pack_mend(pk_table *t)
{
	uint64_t size = pk_size(pk.pack), broken = 0, end;
	uint32_t found = 0;
	int again = pk.table == PK_NONE || t->covered > size || (t->covered == 16 && size > 16);
	if (!again && t->covered == size)
		return 1;
	if (again && !table_again(t)) /* an unfinished one too: it may have places that its count does not have */
		return 0;
	if (!pack_scan(t, t->covered, size, &end, &found, &broken))
		return 0;
	if (end < size && !pk_cut(pk.pack, end))
		return 0;
	t->covered = end;
	fprintf(stderr, "ctil: the searches' pack in %s/pack was not whole%s: %lu entries found again, %llu bytes left out\n", pk.dir,
		again ? ", its table is made again" : "", (unsigned long)found,
		(unsigned long long)(size - end > broken ? size - end : broken));
	return pk_write(pk.table, t, sizeof *t, 0);
}

typedef struct {
	uint64_t at;
	uint64_t hash;
	uint32_t hour;
} pk_kept;

/* the entry used last first; in one hour, the one kept last */
static int by_use(const void *a, const void *b)
{
	const pk_kept *x = a, *y = b;
	if (x->hour != y->hour)
		return x->hour > y->hour ? -1 : 1;
	return (x->at < y->at) - (x->at > y->at);
}

/* the other way round: the order in which they stand in the new pack, as a build asks for them */
static int by_age(const void *a, const void *b) { return by_use(b, a); }

/* the entries used last into a new pack, at most KEEP bytes of them */
static int pack_shrink(pk_table *t, uint64_t keep)
{
	pk_kept *e = malloc((size_t)t->places * sizeof *e);
	uint32_t n = 0, all, i, k, old = pk.pack_n, old_table = pk.table_n, free_at;
	uint64_t to = 16, from;
	unsigned char *p = NULL;
	size_t room = 0;
	pk_file np = PK_NONE, nt = PK_NONE;
	pk_table u;
	pk_place c[CLUSTER];
	static const char head[16] = "ctil searches 1";
	if (!e)
		return 0;
	for (i = 0; i < t->places; i += CLUSTER) {
		if (pk_read(pk.table, c, sizeof c, place_at(i)) != sizeof c)
			goto fail; /* what cannot be read is no reason to forget it */
		for (k = 0; k < CLUSTER; k++)
			if (c[k].at && n < t->places) {
				e[n].at = c[k].at;
				e[n].hash = c[k].key >> 16;
				e[n++].hour = (uint32_t)(c[k].key & 0xFFFF);
			}
	}
	qsort(e, n, sizeof *e, by_use);
	for (i = 0, from = to; i < n && from + (e[i].at & 0xFFFFFF) * 16 <= keep; i++)
		from += (e[i].at & 0xFFFFFF) * 16;
	all = n;
	n = i;
	qsort(e, n, sizeof *e, by_age);
	pk_remove(pk.dir, "P", old + 1, ".pack");
	np = pk_open_n(pk.dir, "P", old + 1, ".pack", 1);
	nt = table_new(old_table + 1, t->places);
	if (np == PK_NONE || nt == PK_NONE || !pk_write(np, head, sizeof head, 0))
		goto fail;
	memset(&u, 0, sizeof u);
	u.mark = PACK_MARK;
	u.places = t->places;
	for (i = 0; i < n; i++) {
		size_t len = (size_t)(e[i].at & 0xFFFFFF) * 16;
		if (room < len) {
			free(p);
			p = malloc(len);
			room = p ? len : 0;
		}
		if (!p || pk_read(pk.pack, p, len, (e[i].at >> 24) * 16) != len)
			goto fail;
		(void)pk_find(nt, u.places, e[i].hash, never, NULL, &free_at);
		if (!pk_write(np, p, len, to) || !free_at || !pk_mark(nt, free_at, e[i].hash, to / 16 << 24 | len / 16, e[i].hour))
			goto fail;
		to += len;
		u.count++;
	}
	u.covered = to;
	if (!pk_write(nt, &u, sizeof u, 0))
		goto fail;
	pk_sync(np); /* the lock file must not name them before their bytes are on the disk: the old ones go */
	pk_sync(nt);
	if (!lock_say(old + 1, old_table + 1))
		goto fail;
	table_replaced(t);
	pk_drop();
	pk.pack = np;
	pk.table = nt;
	pk.pack_n = old + 1;
	pk.table_n = old_table + 1;
	pk_remove(pk.dir, "P", old, ".pack");
	pk_remove(pk.dir, "I", old_table, ".idx");
	fprintf(stderr, "ctil: the searches' pack in %s/pack: %lu of %lu entries stay, the ones used last (%llu of %llu MiB)\n", pk.dir,
		(unsigned long)u.count, (unsigned long)all, (unsigned long long)(to >> 20), (unsigned long long)(t->covered >> 20));
	*t = u;
	free(p);
	free(e);
	return 1;
fail:
	if (np != PK_NONE)
		pk_close(np);
	if (nt != PK_NONE)
		pk_close(nt);
	pk_remove(pk.dir, "P", old + 1, ".pack");
	pk_remove(pk.dir, "I", old_table + 1, ".idx");
	free(p);
	free(e);
	return 0;
}

/* a pack without entries, numbered N or the next number that no file with entries has, and its table */
static int pack_new(uint32_t n, uint32_t table)
{
	static const char head[16] = "ctil searches 1";
	uint32_t last = n + 100;
	pk_drop();
	for (;; n++) {
		pk.pack = pk_open_n(pk.dir, "P", n, ".pack", 1);
		if (pk.pack == PK_NONE || n == last)
			return 0;
		if (pk_size(pk.pack) <= sizeof head)
			break;
		pk_close(pk.pack);
	}
	pk.table = table_new(table, FIRST_PLACES);
	pk.pack_n = n;
	pk.table_n = table;
	pk.places = FIRST_PLACES;
	return pk.table != PK_NONE && pk_write(pk.pack, head, sizeof head, 0) && lock_say(n, table);
}

/* under the lock: the current pack open and in order, one made when there is none -> its table's head in T, or 0 */
static int pack_ready(pk_table *t)
{
	pk_lockfile l;
	int is = PK_GOOD;
	/* another process may have made, grown or shrunk it since */
	if (pk.pack == PK_NONE || pk.table == PK_NONE || pk_read(pk.lock, &l, sizeof l, 0) != sizeof l || l.pack != pk.pack_n ||
	    l.table != pk.table_n)
		is = pk_load();
	if (is == PK_NEW) { /* or a power cut took the lock file's bytes, and the entries are there */
		pk.pack = pk_open_n(pk.dir, "P", 1, ".pack", 0);
		pk.pack_n = pk.table_n = 1;
		if (pk.pack == PK_NONE && !pk_missing())
			return pk_fail("the file of the entries cannot be opened");
		if (pk.pack != PK_NONE && pk_size(pk.pack) > 16)
			is = PK_TABLE;
	}
	if (is == PK_GONE)
		fprintf(stderr, "ctil: the searches' pack in %s/pack: P%lu.pack is missing, a new one begins\n", pk.dir, (unsigned long)pk.pack_n);
	if (is == PK_BAD || (is == PK_NEW && !pack_new(1, 1)) || (is == PK_GONE && !pack_new(pk.pack_n + 1, pk.table_n + 1)))
		return 0;
	memset(t, 0, sizeof *t);
	return (is == PK_TABLE || pk_read(pk.table, t, sizeof *t, 0) == sizeof *t) && pack_mend(t);
}

int pack_put(const char *dir, const char *name, const void *bytes, size_t n)
{
	size_t name_n = strlen(name), whole = (sizeof(pk_rec) + name_n + n + 15) & ~(size_t)15;
	const char *max = ctil_setting("search-cache-max");
	uint64_t limit = (uint64_t)(max ? strtoul(max, NULL, 10) : 0) << 20, at;
	unsigned char *p;
	pk_table t;
	pk_rec r;
	int ok = 0, locked;
	if (name_n >= 4096 || whole / 16 >= 0xFFFFFF || !pk_use(dir, 1))
		return 0;
	p = calloc(1, whole);
	if (!p)
		return 0;
	r.mark = REC_MARK;
	r.name_n = (uint32_t)name_n;
	r.n = n;
	r.hash = pk_hash(name, name_n);
	memcpy(p + sizeof r, name, name_n);
	memcpy(p + sizeof r + name_n, bytes, n);
	r.sum = pk_sum(r.hash, p + sizeof r, name_n + n);
	memcpy(p, &r, sizeof r);
	locked = pk_lock(pk.lock);
	if (locked <= 0) { /* this one as a file of its own; who finds it there puts it into the pack */
		free(p);
		return locked < 0 ? pk_fail("this file system has no locks") : 0;
	}
	if (pack_ready(&t)) {
		if (limit && t.covered + whole > limit && !pk.full && !pack_shrink(&t, limit / 4 * 3))
			pk.full = 1;
		at = t.covered;
		ok = pk_write(pk.pack, p, whole, at) && place_add(&t, name, name_n, r.hash, at, whole, pk_hour());
		if (ok) {
			t.covered = at + whole;
			ok = pk_write(pk.table, &t, sizeof t, 0);
		}
	}
	pk_unlock(pk.lock);
	free(p);
	if (!ok && !pk.bad)
		pk_fail("cannot be written");
	return ok;
}

void pack_each(const char *dir, void (*f)(void *, const char *, size_t, size_t), void *u)
{
	pk_place c[CLUSTER];
	uint32_t i, k;
	if (!pk_use(dir, 0) || pk.pack == PK_NONE || pk.table == PK_NONE)
		return;
	for (i = 0; i < pk.places && pk_read(pk.table, c, sizeof c, place_at(i)) == sizeof c; i += CLUSTER)
		for (k = 0; k < CLUSTER; k++) {
			pk_rec r;
			char *name;
			if (!c[k].at || pk_read(pk.pack, &r, sizeof r, (c[k].at >> 24) * 16) != sizeof r || r.mark != REC_MARK ||
			    r.name_n >= 4096 || (name = malloc(r.name_n + 1)) == NULL)
				continue;
			if (pk_read(pk.pack, name, r.name_n, (c[k].at >> 24) * 16 + sizeof r) == r.name_n) {
				name[r.name_n] = 0;
				f(u, name, r.name_n, (size_t)r.n);
			}
			free(name);
		}
}

#endif
