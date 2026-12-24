<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# Snapdragon aDSP (src/sys/adsp)

A build with `-DXSPE_MACHINE=adsp` runs an ELF32 Hexagon program on the
audio DSP of a Snapdragon, the first machine of the Hexagon guest
(src/isa/hexagon/README.md):

    kit.adsp.v68.lle [options] IMAGE

The cDSP machine (src/sys/cdsp) shares this machine's code: pkg.lisp (the
package) and main.lisp, with each machine's params.lisp (its facts).

## The SoC

The **QCS6490** (the SC7280 family, Qualcomm's RB3 Gen 2 board). It has
public information on both sides:

- Linux's device tree [DTS-QCS6490] (docs/refs.md): the aDSP's firmware
  region at 0x86100000, 0x2800000 bytes (`adsp_mem`, qcs6490-rb3gen2.dts;
  sc7280.dtsi has it at 0x86700000), its remoteproc ("qcom,sc7280-adsp-pas")
  at 0x03700000, its interrupts by SMP2P and the IPCC (LPASS). The cDSP's
  region is 0x88900000.
- QEMU [QEMUHEX] models the same SoC's **cDSP** (`qcs6490-cdsp`,
  hw/hexagon/qcs6490_cdsp.c and machine_cfg_qcs6490_cdsp.h.inc): a V68,
  six threads, the DDR from 0x80000000, CFGBASE 0x09980000, the L2VIC at
  0x0a390000, the QTimer at 0x0a3a1000, a JTLB of 128 entries, HVX of
  128 bytes, the image at 0xa1000000. QEMU has **no aDSP machine**: none of
  its hexagon boards (qcs6490-cdsp, sa8775p-cdsp, sa8797p-nsp0,
  sc8480xp-nsp0, sm8975-nsp) is an aDSP, and its pc-bios booters are for
  those boards.

What is ours and *unverified*: that the aDSP's core is a V68 as the
cDSP's (the build's model, `XSPE_HEXAGON_MODELS`, default v68); its thread
count, six (the cDSP's; params.lisp, kept so by the user's decision until
a source gives the aDSP's); that it has no HVX (the aDSPs commonly have
none); its L2VIC, QTimer and CFGBASE addresses, taken as the cDSP's (not
in the device tree, which gives the ARM's view).

<!-- modes -->
Modes: `lle` (the only one: no firmware is answered, the image runs on the modelled core).

<!-- options -->
| Option | Default | |
|---|---|---|
| `--regs` | off | at the end: R0-R31, the pc, SSR and ELR, in decimal |

## What runs

- Thread 0 from reset in system mode (src/isa/hexagon/sys.lisp: Monitor,
  SSR.EX, pc the image's entry, a TLB of 128 entries), every address plain
  memory but the devices'.
- The devices (dev.lisp), as QEMU 11.2.0-rc1 models the cDSP's
  ([QEMUHEX] hw/intc/hex-l2vic.c, hw/timer/qct-qtimer.c,
  hw/hexagon/hex-subsys.c): the L2VIC at 0x0a390000 (1024 interrupts,
  enable, type, status, pending, the four groups, soft interrupts; VID
  group n is CPU interrupt n + 2; VID and VID1 read it, ciad ends its
  active interrupt), the fast L2VIC at 0x099e0000, the QTimer's
  access-control frame at 0x0a3a0000 and its three timer frames at
  0x0a3a1000 (19.2 MHz, frame n on the L2VIC's input 2 + n; TIMERLO and
  TIMERHI read frame 0), ss-csr at 0x0a380000 (reads 0). They sit on the
  memory map (`XSPE_HEXAGON_BUS`, src/isa/hexagon/bus.lisp), declared once
  with core's `defbusmap` (src/core/busmap.lisp), which reaches them by a
  bus call (the build's mechanism for this guest on its host).
- The clock: a packet a nanosecond; the threads run in parallel, a round
  of turns advances the clock by the most packets one ran, and ends at
  the QTimer's next deadline. With every thread waiting, the clock goes to
  the deadline.
- Six threads (params.lisp; *unverified* for the aDSP, the cDSP's count):
  the others start at start() from their soft reset (SSR.EX, cause 0, pc
  EVB, MODECTL.E), as QEMU's cpu_helper.c and cpu.c do. They run in turn,
  100000 packets each; S0-S15 are each thread's, S16-S127 and the TLB the
  core's (they go with the turn: sys.lisp hex-share-globals). A thread's
  load-locked reservation ends with its turn. resume() takes waiting
  threads out of wait; stop() clears MODECTL.E, and when no thread is on
  the run ends with thread 0's R2 as its status (QEMU's
  hexagon_stop_thread).
- The image: each PT_LOAD segment at its physical address.
- Semihosting by trap0(#0), as QEMU's sources answer it (hexswi.c, the
  ARM-compatible numbers): SYS_WRITEC, SYS_WRITE0, SYS_WRITE to 1 and 2,
  SYS_EXIT_EXTENDED and Hexagon's EXCEPTION (0x18, status in r2) end the
  run with that status. Then the trap is delivered (pc EVB + 0x20), as in
  QEMU. With SSR.EX set, a trap0 is a double exception and no call.

Refused, said and stopped: other semihosting calls, nmi(), an
instruction the description refuses. The run ends when every thread that
is on waits or jumps to itself and no timer is armed.

`adsp_irq` and `cdsp_irq` run tests/sys/cdsp/irq.s (soft interrupts
through the L2VIC and the fast L2VIC, a level interrupt's soft write
ignored, the QTimer's registers, a timer waking a wait) and ask for the
output of QEMU's qcs6490-cdsp, tests/sys/cdsp/irq.out. The L2VIC's
interrupts go to the next thread that steps (QEMU picks one by priority);
a deadline set during a round fires at the round's end.

QEMU 11.2.0-rc1, built here ([QEMUHEX-RUN]), runs hello.s with `-M
qcs6490-cdsp -kernel hello.elf` (no `-semihosting` needed): the same two
lines and the exit status 3. The FreeBSD package 11.1.2 has only
V66G_1024 and `virt`, and no semihosting (a QEMU idiosyncrasy of that
package).

## Next

The guest's interrupts through VID (CCR.VV1-3, still refused); the
thread priorities of interrupt delivery; then QuRT-shaped images.

Tests: tests/sys/adsp/tests.cmake (`ctest -R adsp` in this build).
