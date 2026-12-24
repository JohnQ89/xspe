/* mathlv2.c - <math.h>'s series functions on the PS3 (../console/mathcon.h), with the PPU's square root.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * Compiled with -fno-builtin, as lv2rt.c is.
 */
double conm_fsqrt(double x);
double conm_fsqrt(double x)
{
	double r;
	__asm__("fsqrt %0, %1" : "=f"(r) : "f"(x));
	return r;
}
#include "mathcon.h"
