/* pt_sparse_mt.c - launch N concurrent host threads calling pt_mt_worker(i)
 * for tests/core/pt_sparse_mt.lisp.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#include <stdint.h>

#ifdef _WIN32
#include <windows.h>
#include "win32.h"

void CTIL_N(pt_mt_worker)(uint32_t i);

static DWORD WINAPI pt_mt_run(LPVOID p)
{
	CTIL_N(pt_mt_worker)((uint32_t)(uintptr_t)p);
	return 0;
}

void CTIL_N(host_pt_mt_run)(uint32_t n)
{
	HANDLE th[8];
	uint32_t i;
	CTIL_CHECK(n <= 8, "more than 8 test threads", "CTIL_N(host_pt_mt_run)");
	for (i = 0; i < n; i++) {
		th[i] = CreateThread(NULL, 0, pt_mt_run, (LPVOID)(uintptr_t)i, 0, NULL);
		if (th[i] == NULL)
			CTIL_N(trap)("CreateThread failed", "CTIL_N(host_pt_mt_run)");
	}
	WaitForMultipleObjects(n, th, TRUE, INFINITE);
	for (i = 0; i < n; i++)
		CloseHandle(th[i]);
}
#else
#include <pthread.h>
#include "unix.h"

void CTIL_N(pt_mt_worker)(uint32_t i);

static void *pt_mt_run(void *p)
{
	CTIL_N(pt_mt_worker)((uint32_t)(uintptr_t)p);
	return 0;
}

void CTIL_N(host_pt_mt_run)(uint32_t n)
{
	pthread_t th[8];
	uint32_t i;
	CTIL_CHECK(n <= 8, "more than 8 test threads", "CTIL_N(host_pt_mt_run)");
	for (i = 0; i < n; i++)
		if (pthread_create(&th[i], 0, pt_mt_run, (void *)(uintptr_t)i) != 0)
			CTIL_N(trap)("pthread_create failed", "CTIL_N(host_pt_mt_run)");
	for (i = 0; i < n; i++)
		pthread_join(th[i], 0);
}
#endif
