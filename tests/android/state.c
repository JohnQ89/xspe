/* state.c - an app's folders (tools/ctil/resolute/android/state.c) on the building system: each kind's folder, the
 * system that gives no external one, the folders entered.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *   android_state FOLDER    FOLDER absolute, empty
 */
#define _GNU_SOURCE
#include "state.h"

#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int fails;

static void is(const char *what, const char *got, const char *want)
{
	if (strcmp(got, want) != 0) {
		printf("FAIL %s: \"%s\", not \"%s\"\n", what, got, want);
		fails++;
	}
}

static void ok(const char *what, int yes)
{
	if (!yes) {
		printf("FAIL %s\n", what);
		fails++;
	}
}

static const char *base(enum state_kind k)
{
	static char b[4096];
	return state_base(k, b, sizeof b) == 0 ? b : strerror(errno);
}

/* what state_enter_android says on stderr, into SAID; -> what it returns */
static int enter(const char *log, char *said, size_t size)
{
	int r, keep = dup(2);
	size_t n;
	FILE *f = freopen(log, "w", stderr);
	ok("a log of the test", f != NULL && keep >= 0);
	r = state_enter_android();
	fflush(stderr);
	dup2(keep, 2);
	close(keep);
	f = fopen(log, "r");
	n = f ? fread(said, 1, size - 1, f) : 0;
	said[n] = 0;
	if (f)
		fclose(f);
	return r;
}

static int count(const char *s, char c)
{
	int n = 0;
	for (; *s; s++)
		n += *s == c;
	return n;
}

int main(int argc, char **argv)
{
	char in[4096], ext[4096], want[4200], log[4200], cwd[4096], said[8192], small[8];
	struct stat st;

	if (argc != 2 || argv[1][0] != '/' || strlen(argv[1]) > 3000) {
		fprintf(stderr, "usage: android_state FOLDER (absolute)\n");
		return 2;
	}
	/* the folders as the system lays them out: <app>/files and <app>/cache, internal and external */
	snprintf(in, sizeof in, "%s/internal", argv[1]);
	ok("mkdir", mkdir(in, 0700) == 0);
	snprintf(in, sizeof in, "%s/internal/files", argv[1]);
	ok("mkdir", mkdir(in, 0700) == 0);
	snprintf(ext, sizeof ext, "%s/external", argv[1]);
	ok("mkdir", mkdir(ext, 0700) == 0);
	snprintf(ext, sizeof ext, "%s/external/files", argv[1]);
	ok("mkdir", mkdir(ext, 0700) == 0);
	snprintf(log, sizeof log, "%s/said", argv[1]);

	/* nothing given yet: no folder */
	is("before the setter", base(ST_DATA), strerror(ENOENT));

	state_set_android(in, ext);
	is("data", base(ST_DATA), ext);
	is("log", base(ST_LOG), ext);
	is("config", base(ST_CONFIG), in);
	snprintf(want, sizeof want, "%s/external/cache", argv[1]);
	is("cache", base(ST_CACHE), want);
	snprintf(want, sizeof want, "%s/internal/cache", argv[1]);
	is("runtime", base(ST_RUNTIME), want);
	ok("a name cut short is refused", state_base(ST_DATA, small, sizeof small) == -1 && errno == ENAMETOOLONG);

	/* entered, where the system set no TMPDIR: the working folder, and TMPDIR's folder made, the app's alone */
	unsetenv("TMPDIR");
	ok("enter", enter(log, said, sizeof said) == 0);
	is("enter says nothing", said, "");
	is("the working folder", getcwd(cwd, sizeof cwd) ? cwd : "", ext);
	is("TMPDIR", getenv("TMPDIR") ? getenv("TMPDIR") : "", want);
	ok("TMPDIR's folder", stat(want, &st) == 0 && S_ISDIR(st.st_mode) && (st.st_mode & 0777) == 0700);

	/* the system's own TMPDIR stays; no external folder: everything internal, said once */
	ok("setenv", setenv("TMPDIR", "/the/system's", 1) == 0);
	state_set_android(in, NULL);
	is("data, no external", base(ST_DATA), in);
	is("log, no external", base(ST_LOG), in);
	is("cache, no external", base(ST_CACHE), want);
	ok("enter, no external", enter(log, said, sizeof said) == 0);
	ok("one warning, naming the folder", count(said, '\n') == 1 && strstr(said, "no external files folder") && strstr(said, in));
	is("the working folder, no external", getcwd(cwd, sizeof cwd) ? cwd : "", in);
	is("the system's TMPDIR", getenv("TMPDIR"), "/the/system's");

	/* a folder that is not there: said with its name, the working folder as it was */
	snprintf(want, sizeof want, "%s/gone/files", argv[1]);
	state_set_android(in, want);
	ok("enter, a missing folder", enter(log, said, sizeof said) == -1);
	ok("the missing folder named", strstr(said, want) && strstr(said, strerror(ENOENT)));
	is("the working folder kept", getcwd(cwd, sizeof cwd) ? cwd : "", in);

	/* a path that is not absolute is none */
	state_set_android("files", "");
	is("not absolute", base(ST_DATA), strerror(ENOENT));

	printf("%s\n", fails ? "FAIL" : "PASS");
	return fails != 0;
}
