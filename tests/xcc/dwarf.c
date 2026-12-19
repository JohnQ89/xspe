/* Multi-function C program for C4 DWARF v4 debug info verification (tests/xcc/dwarf.cmake). */
#include <stdio.h>
#include "dwarf_helper.h"

int sum_range(int n)
{
    int acc = 0;
    int i;
    for (i = 1; i <= n; i++) {
        if ((i & 1) != 0)
            acc += i;
        else
            acc += i * 2;
    }
    return acc;
}

int compute(int a, int b)
{
    int s = sum_range(a);
    int m = helper_mul(b, 4);
    int r = s + m;
    return r;
}

#line 500 "virtual_gen.c"
int custom_mapped(int v)
{
    int t = v + 7;
    return t * 2;
}

#line 35 "dwarf_tail.c"
int main(void)
{
    int x = compute(5, 6);
    int y = custom_mapped(10);
    printf("dwarf: %d %d\n", x, y);
    return 0;
}
