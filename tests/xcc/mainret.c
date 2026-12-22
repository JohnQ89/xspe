/* SPDX-License-Identifier: GPL-3.0-or-later */
/* main that ends without a return gives 0 (mainret.cmake; the run fails on any other status) */
int main(void) { int i; for (i = 0; i < 3; i++) ; }
