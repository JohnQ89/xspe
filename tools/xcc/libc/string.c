/* SPDX-License-Identifier: GPL-3.0-or-later */
/*
 * string.c: <string.h> ([C23] 7.26), xcc's C library. It is compiled into
 * the program with it (tools/xcc/libc/README.md): plain C, a byte at a time,
 * which the solver's plans make fast where it can.
 */
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include <strings.h>

void *
memcpy(void *restrict d, const void *restrict s, size_t n)
{
	unsigned char *dp = d;
	const unsigned char *sp = s;

	while (n--)
		*dp++ = *sp++;
	return d;
}

/* the bytes as they were before the copy, whichever way the two overlap */
void *
memmove(void *d, const void *s, size_t n)
{
	unsigned char *dp = d;
	const unsigned char *sp = s;

	if ((uintptr_t)dp - (uintptr_t)sp >= n) {
		while (n--)
			*dp++ = *sp++;
	} else {
		while (n--)
			dp[n] = sp[n];
	}
	return d;
}

void *
memset(void *d, int c, size_t n)
{
	unsigned char *dp = d;

	while (n--)
		*dp++ = (unsigned char)c;
	return d;
}

int
memcmp(const void *a, const void *b, size_t n)
{
	const unsigned char *ap = a, *bp = b;

	for (; n; n--, ap++, bp++)
		if (*ap != *bp)
			return *ap - *bp;
	return 0;
}

void *
memchr(const void *s, int c, size_t n)
{
	const unsigned char *sp = s;

	for (; n; n--, sp++)
		if (*sp == (unsigned char)c)
			return (void *)sp;
	return NULL;
}

void *
memmem(const void *h, size_t hn, const void *n, size_t nn)
{
	const unsigned char *hp = h;
	size_t i;

	if (nn == 0)
		return (void *)h;
	for (i = 0; i + nn <= hn; i++)
		if (hp[i] == *(const unsigned char *)n && memcmp(hp + i, n, nn) == 0)
			return (void *)(hp + i);
	return NULL;
}

size_t
strlen(const char *s)
{
	const char *p = s;

	while (*p)
		p++;
	return (size_t)(p - s);
}

size_t
strnlen(const char *s, size_t n)
{
	size_t i = 0;

	while (i < n && s[i])
		i++;
	return i;
}

/* as unsigned chars ([C23] 7.26.4) */
int
strcmp(const char *a, const char *b)
{
	const unsigned char *ap = (const unsigned char *)a, *bp = (const unsigned char *)b;

	while (*ap && *ap == *bp)
		ap++, bp++;
	return *ap - *bp;
}

int
strncmp(const char *a, const char *b, size_t n)
{
	const unsigned char *ap = (const unsigned char *)a, *bp = (const unsigned char *)b;

	for (; n; n--, ap++, bp++) {
		if (*ap != *bp)
			return *ap - *bp;
		if (*ap == 0)
			return 0;
	}
	return 0;
}

/* the "C" locale's collation is strcmp's */
int
strcoll(const char *a, const char *b)
{
	return strcmp(a, b);
}

char *
strcpy(char *restrict d, const char *restrict s)
{
	char *p = d;

	while ((*p++ = *s++) != 0)
		;
	return d;
}

/* n bytes: the string, then zeros */
char *
strncpy(char *restrict d, const char *restrict s, size_t n)
{
	size_t i = 0;

	for (; i < n && s[i]; i++)
		d[i] = s[i];
	for (; i < n; i++)
		d[i] = 0;
	return d;
}

char *
strcat(char *restrict d, const char *restrict s)
{
	strcpy(d + strlen(d), s);
	return d;
}

char *
strncat(char *restrict d, const char *restrict s, size_t n)
{
	char *p = d + strlen(d);

	while (n-- && *s)
		*p++ = *s++;
	*p = 0;
	return d;
}

/* the terminating zero is part of the string: strchr(s, 0) finds it */
char *
strchr(const char *s, int c)
{
	for (;; s++) {
		if (*s == (char)c)
			return (char *)s;
		if (*s == 0)
			return NULL;
	}
}

char *
strrchr(const char *s, int c)
{
	const char *last = NULL;

	for (;; s++) {
		if (*s == (char)c)
			last = s;
		if (*s == 0)
			return (char *)last;
	}
}

char *
strstr(const char *h, const char *n)
{
	size_t nn = strlen(n);

	for (; *h; h++)
		if (strncmp(h, n, nn) == 0)
			return (char *)h;
	return nn == 0 ? (char *)h : NULL;
}

size_t
strspn(const char *s, const char *a)
{
	size_t i = 0;

	while (s[i] && strchr(a, s[i]))
		i++;
	return i;
}

size_t
strcspn(const char *s, const char *r)
{
	size_t i = 0;

	while (s[i] && !strchr(r, s[i]))
		i++;
	return i;
}

char *
strpbrk(const char *s, const char *a)
{
	s += strcspn(s, a);
	return *s ? (char *)s : NULL;
}

char *
strtok_r(char *restrict s, const char *restrict d, char **restrict save)
{
	char *end;

	if (s == NULL)
		s = *save;
	s += strspn(s, d);
	if (*s == 0) {
		*save = s;
		return NULL;
	}
	end = s + strcspn(s, d);
	if (*end) {
		*end = 0;
		*save = end + 1;
	} else {
		*save = end;
	}
	return s;
}

char *
strtok(char *restrict s, const char *restrict d)
{
	static char *save;

	return strtok_r(s, d, &save);
}

/* glibc's texts for Linux's numbers, the ones every sys call answers in (src/isa/cbc/sys.lisp): 1 to 34 of
 * <asm-generic/errno-base.h>, then the file system's 35 to 40 and EOVERFLOW */
static const char *const errtext[] = {
	"Success", "Operation not permitted", "No such file or directory", "No such process",
	"Interrupted system call", "Input/output error", "No such device or address", "Argument list too long",
	"Exec format error", "Bad file descriptor", "No child processes", "Resource temporarily unavailable",
	"Cannot allocate memory", "Permission denied", "Bad address", "Block device required",
	"Device or resource busy", "File exists", "Invalid cross-device link", "No such device", "Not a directory",
	"Is a directory", "Invalid argument", "Too many open files in system", "Too many open files",
	"Inappropriate ioctl for device", "Text file busy", "File too large", "No space left on device",
	"Illegal seek", "Read-only file system", "Too many links", "Broken pipe", "Numerical argument out of domain",
	"Numerical result out of range", "Resource deadlock avoided", "File name too long", "No locks available",
	"Function not implemented", "Directory not empty", "Too many levels of symbolic links",
};

/* any other number as glibc says it, "Unknown error N", in a buffer the next call writes over */
char *
strerror(int e)
{
	static char unknown[32];
	char digits[12];
	unsigned u = e < 0 ? 0u - (unsigned)e : (unsigned)e;
	size_t n = 0, i;

	if (e >= 0 && (size_t)e < sizeof errtext / sizeof errtext[0])
		return (char *)errtext[e];
	if (e == 75)
		return (char *)"Value too large for defined data type";
	do
		digits[n++] = (char)('0' + u % 10);
	while ((u /= 10) != 0);
	memcpy(unknown, "Unknown error ", 14);
	i = 14;
	if (e < 0)
		unknown[i++] = '-';
	while (n)
		unknown[i++] = digits[--n];
	unknown[i] = 0;
	return unknown;
}

int
strcoll(const char *a, const char *b)
{
	return strcmp(a, b);
}

static int
ascii_lower(unsigned char c)
{
	return c >= 'A' && c <= 'Z' ? c - 'A' + 'a' : c;
}

int
strcasecmp(const char *a, const char *b)
{
	for (;; a++, b++) {
		int ca = ascii_lower((unsigned char)*a);
		int cb = ascii_lower((unsigned char)*b);

		if (ca != cb || ca == 0)
			return ca - cb;
	}
}

int
strncasecmp(const char *a, const char *b, size_t n)
{
	for (; n > 0; n--, a++, b++) {
		int ca = ascii_lower((unsigned char)*a);
		int cb = ascii_lower((unsigned char)*b);

		if (ca != cb || ca == 0)
			return ca - cb;
	}
	return 0;
}

char *
strcasestr(const char *h, const char *n)
{
	size_t nn = strlen(n);

	if (nn == 0)
		return (char *)h;
	for (; *h; h++)
		if (strncasecmp(h, n, nn) == 0)
			return (char *)h;
	return NULL;
}

int
ffs(int i)
{
	unsigned u = (unsigned)i;
	int bit = 1;

	if (u == 0)
		return 0;
	while ((u & 1u) == 0) {
		u >>= 1;
		bit++;
	}
	return bit;
}
