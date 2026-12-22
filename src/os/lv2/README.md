<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# `src/os/lv2`: LV2's calls

LV2 is the PS3's kernel (GameOS). xspe is on both sides of it: the PS3 machine answers its system calls for a guest
([src/sys/ps3/lv2](../../sys/ps3/lv2/README.md)), and a kit built with `XSPE_PLATFORM=lv2` makes them
([docs/ps3-host.md](../../../docs/ps3-host.md)). A call is declared here once, for both.

- `svc.lisp`: the calls, one `defsvc-decl` each: number, name, result and arguments. The form is that of
  [`src/os/svcdef.lisp`](../svcdef.lisp), which Horizon's table uses too.
- The bodies stay with the guest's kernel: `(deflv2 "sys_fs_read" body...)`.
- The kit's C has a header made from the same declarations. It refuses a call with another number of arguments.
- No guest ISA is needed: an argument's register follows from its place (r3 to r10).

A call that is not declared yet has its number and arguments in its `deflv2`, and the header has its number alone.
