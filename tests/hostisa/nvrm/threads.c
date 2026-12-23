/* threads.c - concurrent threads on the nvrm resolute's arg block, errno and map table (#4235).
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * Four threads hammer host_nvrm_arg_*, host_nvrm_errno and host_nvrm_map/unmap at once:
 *   1. Each thread fills its 16 KiB argument block and sets a distinct last_errno; no other
 *      thread's writes or ioctl/open errors may overwrite them.
 *   2. Each thread repeatedly maps, writes, reads and unmaps its own private file in the shared
 *      maps[NVRM_MAPS] table; two threads must never take the same slot.
 */
#if !defined(__FreeBSD__)
#define _POSIX_C_SOURCE 200809L
#endif
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include "nvrm.h"
#include "unix.h"

static int traps;

void CTIL_N(trap)(const char *msg, const char *where)
{
    __atomic_fetch_add(&traps, 1, __ATOMIC_RELAXED);
    fprintf(stderr, "nvrm_threads: trap (%s): %s\n", where ? where : "?", msg ? msg : "?");
    abort();
}

void CTIL_N(host_write_host_string)(const char *s) { (void)s; }

#define NTHREADS 4u
#define ARG_ROUNDS 4000u
#define MAP_ROUNDS 2000u
#define MAP_BYTES 4096u

static int failed;
static pthread_barrier_t gate;

static void fail(const char *what, uint32_t tid, uint32_t round)
{
    if (!__atomic_exchange_n(&failed, 1, __ATOMIC_ACQ_REL))
        fprintf(stderr, "nvrm_threads: FAIL %s (thread %u round %u)\n", what, tid, round);
}

static int make_backing_fd(void)
{
    char tmpl[] = "/tmp/xspe-nvrm-thr-XXXXXX";
    int fd = mkstemp(tmpl);
    if (fd < 0)
        return -1;
    unlink(tmpl);
    if (ftruncate(fd, MAP_BYTES) != 0) {
        close(fd);
        return -1;
    }
    return fd;
}

static void *worker(void *arg_p)
{
    uint32_t tid = (uint32_t)(uintptr_t)arg_p;
    int fd = make_backing_fd();
    char label[32];
    if (fd < 0) {
        fail("mkstemp", tid, 0);
        pthread_barrier_wait(&gate);
        return NULL;
    }
    snprintf(label, sizeof label, "thread-%u-tag", tid);
    pthread_barrier_wait(&gate);

    /* Phase 1: argument block and last_errno isolation across threads. */
    for (uint32_t r = 0; r < ARG_ROUNDS && !__atomic_load_n(&failed, __ATOMIC_ACQUIRE); r++) {
        uint64_t tag = ((uint64_t)(tid + 1u) << 48) | ((uint64_t)r << 16) | 0x5A3Cu;
        int32_t want_err;
        CTIL_N(host_nvrm_arg_clear)();
        CTIL_N(host_nvrm_arg_set8)(0, (uint8_t)(tid + 0x20u));
        CTIL_N(host_nvrm_arg_set16)(8, (uint16_t)((tid << 12) | (r & 0x0FFFu)));
        CTIL_N(host_nvrm_arg_set32)(16, (uint32_t)((tid << 24) ^ r ^ 0x13579BDFu));
        CTIL_N(host_nvrm_arg_set64)(64, tag);
        CTIL_N(host_nvrm_arg_set64)(16376, ~tag);
        for (uint32_t i = 0; label[i]; i++)
            CTIL_N(host_nvrm_arg_set8)(128 + i, (uint8_t)label[i]);
        /* Even threads trigger ENOENT via open; odd threads trigger EBADF via ioctl(-1). */
        if ((tid & 1u) == 0) {
            CTIL_N(host_nvrm_open)("/dev/xspe-nonexistent-nvrm-", (int32_t)tid);
            want_err = ENOENT;
        } else {
            CTIL_N(host_nvrm_ioctl)(-1, 0);
            want_err = EBADF;
        }
        if (CTIL_N(host_nvrm_errno)() != want_err) {
            fail("last_errno", tid, r);
            break;
        }
        if (CTIL_N(host_nvrm_arg_get8)(0) != (uint8_t)(tid + 0x20u) ||
            CTIL_N(host_nvrm_arg_get16)(8) != (uint16_t)((tid << 12) | (r & 0x0FFFu)) ||
            CTIL_N(host_nvrm_arg_get32)(16) != (uint32_t)((tid << 24) ^ r ^ 0x13579BDFu) ||
            CTIL_N(host_nvrm_arg_get64)(64) != tag || CTIL_N(host_nvrm_arg_get64)(16376) != ~tag ||
            !CTIL_N(host_nvrm_arg_is)(128, label)) {
            fail("arg_block", tid, r);
            break;
        }
    }

    pthread_barrier_wait(&gate);

    /* Phase 2: concurrent map/unmap slot allocation in the shared maps[] table. */
    for (uint32_t r = 0; r < MAP_ROUNDS && !__atomic_load_n(&failed, __ATOMIC_ACQUIRE); r++) {
        uint32_t m1 = CTIL_N(host_nvrm_map)(fd, 0, MAP_BYTES);
        uint32_t m2 = CTIL_N(host_nvrm_map)(fd, 0, MAP_BYTES);
        uint64_t tag = ((uint64_t)(tid + 1u) << 40) | (uint64_t)r | 1u;
        if (m1 == 0 || m2 == 0 || m1 == m2) {
            fail("map_alloc", tid, r);
            if (m1)
                CTIL_N(host_nvrm_unmap)(m1);
            if (m2 && m2 != m1)
                CTIL_N(host_nvrm_unmap)(m2);
            break;
        }
        CTIL_N(host_nvrm_map_write64)(m1, 0, tag);
        CTIL_N(host_nvrm_arg_set64)(256, ~tag);
        CTIL_N(host_nvrm_map_write_arg)(m2, 64, 256, 8);
        if (CTIL_N(host_nvrm_map_read64)(m2, 0) != tag) {
            fail("map_read64", tid, r);
            CTIL_N(host_nvrm_unmap)(m1);
            CTIL_N(host_nvrm_unmap)(m2);
            break;
        }
        CTIL_N(host_nvrm_arg_set64)(264, 0);
        CTIL_N(host_nvrm_map_read_arg)(m1, 64, 264, 8);
        if (CTIL_N(host_nvrm_arg_get64)(264) != ~tag) {
            fail("map_read_arg", tid, r);
            CTIL_N(host_nvrm_unmap)(m1);
            CTIL_N(host_nvrm_unmap)(m2);
            break;
        }
        CTIL_N(host_nvrm_unmap)(m1);
        CTIL_N(host_nvrm_unmap)(m2);
    }

    close(fd);
    return NULL;
}

int main(void)
{
    pthread_t th[NTHREADS];
    pthread_barrier_init(&gate, NULL, NTHREADS);
    for (uint32_t i = 0; i < NTHREADS; i++) {
        if (pthread_create(&th[i], NULL, worker, (void *)(uintptr_t)i) != 0) {
            fprintf(stderr, "nvrm_threads: pthread_create failed\n");
            return 1;
        }
    }
    for (uint32_t i = 0; i < NTHREADS; i++)
        pthread_join(th[i], NULL);
    pthread_barrier_destroy(&gate);
    if (failed || traps) {
        fprintf(stderr, "nvrm_threads: failed=%d traps=%d\n", failed, traps);
        return 1;
    }
    return 0;
}
