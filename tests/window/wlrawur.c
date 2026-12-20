/* wlrawur.c - wayland_raw_iouring refusal check: a child whose io_uring_setup is refused with EPERM by a seccomp
 * filter (as kernel.io_uring_disabled or a container's filter does) must refuse cleanly, say so once naming
 * wayland_raw_iouring and io_uring_setup, and never fall back to another transport.
 * SPDX-License-Identifier: GPL-3.0-or-later */
#ifndef _DEFAULT_SOURCE
#define _DEFAULT_SOURCE 1
#endif
#include <errno.h>
#include <linux/audit.h>
#include <linux/filter.h>
#include <linux/seccomp.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/prctl.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <unistd.h>

#include "window.h"

/* frame_aimed stub for winwlraw.c (hostframe.h) */
uint64_t CTIL_N(frame_aimed)(void) { return 0; }

static int fails;

static void check(const char *what, int ok, const char *detail)
{
	if (ok) {
		printf("ok: %s\n", what);
	} else {
		printf("FAIL: %s (%s)\n", what, detail ? detail : "");
		fails++;
	}
}

static void test_refused(void)
{
#if defined(__x86_64__)
#define WLR_ARCH AUDIT_ARCH_X86_64
#elif defined(__aarch64__)
#define WLR_ARCH AUDIT_ARCH_AARCH64
#elif defined(__riscv) && __riscv_xlen == 64
#define WLR_ARCH AUDIT_ARCH_RISCV64
#endif
#ifdef WLR_ARCH
	struct sock_filter f[] = {
		BPF_STMT(BPF_LD | BPF_W | BPF_ABS, offsetof(struct seccomp_data, arch)),
		BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, WLR_ARCH, 1, 0),
		BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ALLOW),
		BPF_STMT(BPF_LD | BPF_W | BPF_ABS, offsetof(struct seccomp_data, nr)),
		BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, __NR_io_uring_setup, 0, 1),
		BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ERRNO | EPERM),
		BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ALLOW),
	};
	struct sock_fprog prog = { (unsigned short)(sizeof f / sizeof f[0]), f };
	int err[2], status = 0;
	char buf[1024];
	ssize_t n, got = 0;
	pid_t pid;
	const char *first;
	if (pipe(err) != 0) {
		check("refused: pipe", 0, strerror(errno));
		return;
	}
	pid = fork();
	if (pid == 0) {
		int a1, a2, o1;
		dup2(err[1], 2);
		close(err[0]);
		close(err[1]);
		setenv("WAYLAND_DISPLAY", "wayland-test-refuse", 1);
		if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) != 0 || prctl(PR_SET_SECCOMP, SECCOMP_MODE_FILTER, &prog) != 0) {
			fprintf(stderr, "seccomp: %s\n", strerror(errno));
			_exit(3);
		}
		a1 = CTIL_N(win_available)();
		a2 = CTIL_N(win_available)();
		o1 = CTIL_N(win_open)(0, 320, 240, 0);
		_exit(a1 == 0 && a2 == 0 && o1 < 0 && CTIL_N(win_native)(0, CTIL_WIN_NATIVE_FD) == NULL ? 0 : 2);
	}
	close(err[1]);
	while (got < (ssize_t)sizeof buf - 1 && (n = read(err[0], buf + got, sizeof buf - 1 - (size_t)got)) > 0)
		got += n;
	buf[got] = 0;
	close(err[0]);
	waitpid(pid, &status, 0);
	printf("refused: child stderr: %s", buf);
	check("refused: win_available 0, win_open < 0, native fd NULL",
	      WIFEXITED(status) && WEXITSTATUS(status) == 0,
	      WIFEXITED(status) ? (WEXITSTATUS(status) == 3 ? "seccomp refused" : "unexpected return") : "killed");
	first = strstr(buf, "XSPE_WINDOW_HOST is wayland_raw_iouring, and this host refuses io_uring_setup (-1, ");
	check("refused: names wayland_raw_iouring and io_uring_setup", first != NULL, buf);
	check("refused: said once across repeated calls",
	      first != NULL && strstr(first + 1, "XSPE_WINDOW_HOST") == NULL, buf);
	check("refused: no misleading 'no Wayland compositor' message",
	      strstr(buf, "no Wayland compositor") == NULL, buf);
#else
	printf("refused: skipped (no seccomp architecture for this CPU)\n");
#endif
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	test_refused();
	printf("wlrawur: %s\n", fails ? "FAILED" : "ok");
	return fails ? 1 : 0;
}
