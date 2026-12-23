/* SPDX-License-Identifier: GPL-3.0-or-later
   tests/pathtest.c: port.h's path syntax, as POSIX and as Windows and MS-DOS read it, on any system: the root of
   each path and its split into the folder and the last name (front.c's resolve_src_path, default_src_for; sync.c's
   url_local); and prog.h's search of a program, among the files of a table. make check runs it. */
#include "../port.h"
#include "../prog.h"

#include <stdio.h>
#include <string.h>

static const struct {
	int dos;
	const char *path;
	size_t root;
	const char *parent, *name;
} cases[] = {
	{0, "src", 0, "", "src"},
	{0, "sub/dir", 0, "sub", "dir"},
	{0, "sub/dir/", 0, "sub", "dir"},
	{0, "sub//dir//", 0, "sub", "dir"},
	{0, "/dir", 1, "/", "dir"},
	{0, "/a/b", 1, "/a", "b"},
	{0, "/", 1, "/", ""},
	{0, "./x", 0, ".", "x"},
	{0, "sub\\dir", 0, "", "sub\\dir"},
	{0, "C:\\dir", 0, "", "C:\\dir"},
	{0, "C:/dir", 0, "C:", "dir"},
	{1, "src", 0, "", "src"},
	{1, "sub\\dir", 0, "sub", "dir"},
	{1, "sub\\dir\\", 0, "sub", "dir"},
	{1, "sub/dir", 0, "sub", "dir"},
	{1, "a\\b/c", 0, "a\\b", "c"},
	{1, "C:\\dir", 3, "C:\\", "dir"},
	{1, "C:\\a\\b", 3, "C:\\a", "b"},
	{1, "C:/dir", 3, "C:/", "dir"},
	{1, "c:dir", 2, "c:", "dir"},
	{1, "C:\\", 3, "C:\\", ""},
	{1, "\\dir", 1, "\\", "dir"},
	{1, "/dir", 1, "/", "dir"},
	{1, ".\\x", 0, ".", "x"},
	{1, "git@host:org/repo", 0, "git@host:org", "repo"},
	{1, "1:x", 0, "", "1:x"},
};

/* the programs of a system, and what is found there: NAME on LIST, or with no NAME the xcc for the program SELF */
static const char *const *files;

static int in_files(const char *path)
{
	for (const char *const *f = files; *f; f++)
		if (!strcmp(*f, path))
			return 1;
	return 0;
}

static const char *const unix_files[] = {"/usr/bin/cc", "/opt/x/xspe", "/opt/x/xcc", "/usr/bin/xcc", "/app/lib/libxcc.so", NULL};
static const char *const win_files[] = {"C:/Program Files/LLVM/bin/clang.exe", "C:/x/xspe.exe", "C:/x/xcc.exe", "D:/xcc.exe",
					"E:/t/cc", "E:/t/bin/cc.exe", NULL};
#define WINPATH "C:\\Windows\\system32;C:\\Program Files\\LLVM\\bin\\;;E:/t/bin"
static const struct {
	int dos;
	const char *name, *self, *list, *want;
} progs[] = {
	{0, "cc", NULL, "/bin:/usr/bin", "/usr/bin/cc"},
	{0, "cc", NULL, "/bin", ""},
	{0, "cc", NULL, NULL, ""},
	{0, "/usr/bin/cc", NULL, "/bin", "/usr/bin/cc"},
	{0, NULL, "/opt/x/xspe", "/usr/bin", "/opt/x/xcc"},
	{0, NULL, "/home/a/xspe", "/bin:/usr/bin", "/usr/bin/xcc"},
	{0, NULL, "/app/lib/libxspe_cli.so", "/bin", "/app/lib/libxcc.so"},
	{1, "clang", NULL, WINPATH, "C:/Program Files/LLVM/bin/clang.exe"},
	{1, "clang.exe", NULL, WINPATH, "C:/Program Files/LLVM/bin/clang.exe"},
	{1, "cc", NULL, WINPATH, "E:/t/bin/cc.exe"},
	{1, "cc", NULL, "E:\\t", "E:/t/cc"},
	{1, "gcc", NULL, WINPATH, ""},
	{1, "C:\\Program Files\\LLVM\\bin\\clang", NULL, "", "C:/Program Files/LLVM/bin/clang.exe"},
	{1, NULL, "C:\\x\\xspe.exe", WINPATH, "C:/x/xcc.exe"},
	{1, NULL, "C:/x/xspe.exe", WINPATH, "C:/x/xcc.exe"},
	{1, NULL, "D:\\xspe.exe", WINPATH, "D:/xcc.exe"},
	{1, NULL, "C:/y/xspe.exe", WINPATH ";C:\\x", "C:/x/xcc.exe"},
	{1, NULL, "C:/y/xspe.exe", WINPATH, ""},
};

static int prog_cases(void)
{
	int bad = 0;
	size_t n = sizeof progs / sizeof progs[0];
	for (size_t i = 0; i < n; i++) {
		char out[128];
		files = progs[i].dos ? win_files : unix_files;
		int r = progs[i].name ? prog_find(progs[i].name, progs[i].list, progs[i].dos, in_files, out, sizeof out)
				      : prog_xcc(progs[i].self, progs[i].list, progs[i].dos, in_files, out, sizeof out);
		if (strcmp(out, progs[i].want) || r != (progs[i].want[0] != 0)) {
			printf("FAIL %s %s \"%s\": found \"%s\", want \"%s\"\n", progs[i].dos ? "dos" : "posix",
			       progs[i].name ? "program" : "xcc for", progs[i].name ? progs[i].name : progs[i].self, out,
			       progs[i].want);
			bad++;
		}
	}
	if (!bad)
		printf("prog: %zu programs found, or not, as on POSIX and on Windows\n", n);
	return bad;
}

int main(void)
{
	int bad = prog_cases();
	size_t n = sizeof cases / sizeof cases[0];
	for (size_t i = 0; i < n; i++) {
		const char *p = cases[i].path;
		size_t parent, name, end = path_split(p, cases[i].dos, &parent, &name);
		size_t root = path_root(p, cases[i].dos);
		char gp[64], gn[64];
		snprintf(gp, sizeof gp, "%.*s", (int)parent, p);
		snprintf(gn, sizeof gn, "%.*s", (int)(end - name), p + name);
		if (root != cases[i].root || strcmp(gp, cases[i].parent) || strcmp(gn, cases[i].name)) {
			printf("FAIL %s \"%s\": root %zu folder \"%s\" name \"%s\", want root %zu folder \"%s\" name \"%s\"\n",
			       cases[i].dos ? "dos" : "posix", p, root, gp, gn, cases[i].root, cases[i].parent, cases[i].name);
			bad++;
		}
	}
	if (bad)
		return 1;
	printf("path: %zu cases split as POSIX and as Windows read them\n", n);
	return 0;
}
