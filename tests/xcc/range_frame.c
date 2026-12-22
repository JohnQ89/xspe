/* SPDX-License-Identifier: GPL-3.0-or-later */
/* one function with a frame over 32752 bytes, alone in its file: pass 1 runs twice (range.cmake) */
int f(const int *p, int n) { volatile char buf[40000]; int s = 0; for (unsigned i = 0; i < 32; i++) { if (i < 32) s += p[i]; else s += n * 77 + buf[i]; buf[i * 1000] = (char)s; } return s + buf[3000]; }
