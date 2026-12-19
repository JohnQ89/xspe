/* SPDX-License-Identifier: GPL-3.0-or-later */
/* Built-in POSIX/Linux header surface for resolute compilation (tools/xcc/src/ppdata.lisp):
 * verifies ABI struct sizes, constants, function prototypes, and builtin declarations used by
 * tools/ctil/resolute/unix/{unix,media,net,oss,evdev}.c without requiring system /usr/include. */
#include <arpa/inet.h>
#include <cpuid.h>
#include <errno.h>
#include <fcntl.h>
#include <ftw.h>
#include <ifaddrs.h>
#include <immintrin.h>
#include <linux/udmabuf.h>
#include <net/if.h>
#include <netdb.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <pthread.h>
#include <sched.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/auxv.h>
#include <sys/epoll.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <sys/prctl.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <unistd.h>

_Static_assert(sizeof(struct FTW) == 8, "struct FTW size");
_Static_assert(sizeof(cpu_set_t) == 128, "cpu_set_t size");
_Static_assert(sizeof(fd_set) == 128, "fd_set size");
_Static_assert(sizeof(struct addrinfo) == 48, "struct addrinfo size");
_Static_assert(sizeof(struct sockaddr) == 16, "struct sockaddr size");
_Static_assert(sizeof(struct sockaddr_storage) == 128, "struct sockaddr_storage size");
_Static_assert(sizeof(struct sockaddr_in) == 16, "struct sockaddr_in size");
_Static_assert(sizeof(struct sockaddr_in6) == 28, "struct sockaddr_in6 size");
_Static_assert(sizeof(struct ip_mreq) == 8, "struct ip_mreq size");
_Static_assert(sizeof(struct ifaddrs) == 56, "struct ifaddrs size");
_Static_assert(sizeof(struct udmabuf_create) == 24, "struct udmabuf_create size");
_Static_assert(FIONREAD == 0x541b, "FIONREAD");
_Static_assert(AT_FDCWD == -100, "AT_FDCWD");
_Static_assert(ENFILE == 23, "ENFILE");
_Static_assert(EAI_AGAIN == -3, "EAI_AGAIN");
_Static_assert(PR_SET_TIMERSLACK == 29, "PR_SET_TIMERSLACK");
_Static_assert(MAP_FIXED == 0x10, "MAP_FIXED");
_Static_assert(SYS_sched_setaffinity == 203, "SYS_sched_setaffinity");
_Static_assert(SYS_memfd_create == 319, "SYS_memfd_create");

static int ftw_cb(const char *p, const struct stat *st, int t, struct FTW *f)
{
	(void)p;
	return (S_ISFIFO(st->st_mode) || S_ISLNK(st->st_mode) || S_ISCHR(st->st_mode) ||
		S_ISBLK(st->st_mode) || S_ISSOCK(st->st_mode))
		? f->level + t
		: 0;
}

static void key_dtor(void *p) { (void)p; }

int resolute_headers_check(int fd, const char *path, void *buf, size_t n)
{
	struct timespec ts[2] = {{0, UTIME_NOW}, {0, UTIME_OMIT}};
	struct timeval tv = {0, 0};
	struct stat st;
	struct sockaddr_in sin;
	struct sockaddr_in6 sin6;
	struct ip_mreq mreq;
	struct addrinfo hints, *res = NULL;
	struct ifaddrs *ifa = NULL;
	struct epoll_event ev;
	struct udmabuf_create udb;
	cpu_set_t cs;
	fd_set fds;
	pthread_key_t key;
	pthread_condattr_t ca;
	unsigned a, b, c, d;
	unsigned char vec[4];
	int r = 0;

	r += (int)pread(fd, buf, n, 0);
	r += (int)pwrite(fd, buf, n, 0);
	r += ftruncate(fd, 0);
	r += (int)pathconf(path, _PC_NAME_MAX);
	r += (int)readlink(path, (char *)buf, n);
	r += access(path, R_OK | W_OK | X_OK | F_OK);
	r += rmdir(path);
	r += lstat(path, &st);
	r += mkdir(path, 0755);
	r += utimensat(AT_FDCWD, path, ts, AT_SYMLINK_NOFOLLOW);
	r += fcntl(fd, F_SETFD, FD_CLOEXEC);
	r += fcntl(fd, F_ADD_SEALS, F_SEAL_SHRINK);
	r += ioctl(fd, FIONREAD, &r);
	r += (int)syscall(SYS_memfd_create, "x", MFD_CLOEXEC | MFD_ALLOW_SEALING);
	r += memfd_create("x", MFD_CLOEXEC);
	r += mincore(buf, n, vec);
	r += prctl(PR_SET_TIMERSLACK, 1, 0, 0, 0);
	r += (int)getauxval(AT_HWCAP) + (int)getauxval(AT_HWCAP2);

	r += nftw(path, ftw_cb, 16, FTW_DEPTH | FTW_PHYS);
	CPU_ZERO(&cs);
	CPU_SET(0, &cs);
	r += (int)CPU_ISSET(0, &cs);
	r += sched_setaffinity(0, sizeof(cs), &cs);
	r += sched_yield();

	FD_ZERO(&fds);
	FD_SET(fd, &fds);
	r += (int)FD_ISSET(fd, &fds);
	r += select(fd + 1, &fds, NULL, NULL, &tv);

	ev.events = EPOLLIN;
	ev.data.fd = fd;
	r += epoll_ctl(fd, EPOLL_CTL_ADD, fd, &ev);
	r += epoll_pwait2(fd, &ev, 1, &ts[0], NULL);

	udb.memfd = (uint32_t)fd;
	udb.flags = UDMABUF_FLAGS_CLOEXEC;
	udb.offset = 0;
	udb.size = 4096;
	r += ioctl(fd, UDMABUF_CREATE, &udb);

	pthread_key_create(&key, key_dtor);
	pthread_setspecific(key, buf);
	r += pthread_getspecific(key) != NULL;
	pthread_key_delete(key);
	pthread_condattr_init(&ca);
	pthread_condattr_setclock(&ca, CLOCK_MONOTONIC);
	pthread_condattr_destroy(&ca);

	memset(&sin, 0, sizeof(sin));
	sin.sin_family = AF_INET;
	sin.sin_port = htons(80);
	sin.sin_addr.s_addr = htonl(INADDR_ANY);
	memset(&sin6, 0, sizeof(sin6));
	sin6.sin6_family = AF_INET6;
	sin6.sin6_addr.s6_addr[15] = 1;
	mreq.imr_multiaddr = sin.sin_addr;
	mreq.imr_interface = sin.sin_addr;
	r += inet_pton(AF_INET, "127.0.0.1", &sin.sin_addr);
	r += setsockopt(fd, IPPROTO_IP, IP_ADD_MEMBERSHIP, &mreq, sizeof(mreq));
	r += setsockopt(fd, IPPROTO_TCP, TCP_NODELAY, &r, sizeof(r));
	memset(&hints, 0, sizeof(hints));
	hints.ai_family = AF_INET;
	hints.ai_socktype = SOCK_STREAM;
	if (getaddrinfo("localhost", NULL, &hints, &res) == 0)
		freeaddrinfo(res);
	if (getifaddrs(&ifa) == 0) {
		if (ifa && (ifa->ifa_flags & IFF_UP) && ifa->ifa_broadaddr)
			r += 1;
		freeifaddrs(ifa);
	}

	r += __get_cpuid(0, &a, &b, &c, &d);
	__cpuid_count(7, 0, a, b, c, d);
	r += (int)(a + b + c + d);

	/* libc & builtin prototypes */
	r += setenv("A", "1", 1) + unsetenv("A");
	r += strcasecmp("a", "A") + strncasecmp("ab", "AC", 1) + ffs(r);
	r += (int)strnlen(path, 8) + (strcasestr(path, "a") != NULL);
	perror(path);
	__builtin___clear_cache(buf, (char *)buf + n);
	if (r == -999999)
		__builtin_trap();
	if (r == -999998)
		__builtin_unreachable();
	return r;
}
