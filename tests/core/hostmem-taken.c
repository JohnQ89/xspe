/* hostmem-taken.c - a page of the host where the plan puts the line AREAS, mapped before guest memory is: the kit says which
   line has no room and stops (tests/CMakeLists.txt, lower_hostmem_taken) */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include "hostmap.h"

__attribute__((constructor)) static void take(void)
{
	void *at = (void *)(uintptr_t)(CTIL_MEM_BASE + 0x50000000u);
	if (mmap(at, 4096, PROT_READ, MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0) != at) {
		perror("hostmem-taken.c");
		exit(2);
	}
}
