/* state.c - where an app keeps its state: the two folders that the system gives the activity (state.h).
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * The activity gets its files folders (NativeActivity.java: getFilesDir, getExternalFilesDir); a files folder's cache
 * folder is the "cache" beside it (ContextImpl.java, Environment.java) [AOSP-APPDIRS]. Plain POSIX, no Android
 * header: tests/android/state.c runs it on the building system.
 */
#define _GNU_SOURCE
#include "state.h"

#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static const char *st_internal, *st_external;

void state_set_android(const char *internal_files, const char *external_files)
{
	st_internal = internal_files && internal_files[0] == '/' ? internal_files : NULL;
	st_external = external_files && external_files[0] == '/' ? external_files : NULL;
}

int state_base(enum state_kind kind, char *out, size_t size)
{
	/* what is large or read by adb is external, where there is one; what is small or private internal */
	const char *files = kind == ST_CONFIG || kind == ST_RUNTIME || !st_external ? st_internal : st_external;
	int n;

	if (!files) {
		errno = ENOENT;
		return -1;
	}
	if (kind == ST_CACHE || kind == ST_RUNTIME)
		n = snprintf(out, size, "%.*s/cache", (int)(strrchr(files, '/') - files), files);
	else
		n = snprintf(out, size, "%s", files);
	if (n < 0 || (size_t)n >= size) {
		errno = ENAMETOOLONG;
		return -1;
	}
	return 0;
}

int state_enter_android(void)
{
	const char *tmp = getenv("TMPDIR");
	char dir[4096];
	int r = 0;

	if (!st_external && st_internal)
		fprintf(stderr, "xspe: the system gives no external files folder: the kit's files go to the internal one, %s\n",
			st_internal);
	dir[0] = 0;
	if (state_base(ST_DATA, dir, sizeof dir) != 0 || chdir(dir) != 0) {
		fprintf(stderr, "xspe: the app's data folder \"%s\" cannot be the working folder: %s; it stays what it was\n",
			dir, strerror(errno));
		r = -1;
	}
	if (tmp && *tmp)
		return r;
	dir[0] = 0;
	if (state_base(ST_RUNTIME, dir, sizeof dir) != 0 || (mkdir(dir, 0700) != 0 && errno != EEXIST)
	    || setenv("TMPDIR", dir, 1) != 0) {
		fprintf(stderr, "xspe: the app's cache folder \"%s\" cannot be TMPDIR: %s; it stays unset\n",
			dir, strerror(errno));
		r = -1;
	}
	return r;
}
