/* Helper header for tests/xcc/dwarf.c (C4 DWARF .debug_line file switching test). */
static __attribute__((noinline)) int helper_mul(int x, int y)
{
    int p = x * y;
    int q = p + 3;
    return q;
}
