# The PS3's hardware under LV1 (lle)

`-DXSPE_MACHINE=ps3 -DXSPE_MODE=lle` builds the PS3 as full system emulation. The aim is the console's own
boot program (LV0), its hypervisor (LV1), then petitboot from the flash, then a Linux disc (Red Ribbon). This
is the user's choice (a) of 2026-12-19: boot-direct at LV0.

The first loader (lv0ldr) runs in an isolated SPU with each console's root key, so no description runs it.
The run starts where it leaves LV0 (`boot.lisp`, [CELLBOOT]): `--lv0 FILE` names LV0 as an ELF (the firmware's
`lv0`, decrypted by the user). Its segments go to XDR at their physical addresses, and thread 0 starts at the
system reset vector (0x100) in hypervisor real mode. LV0 builds LV1's parameter table from the hardware, then
starts lv1ldr in an isolated SPU: `--lv1 FILE` names LV1's ELF for that boundary.

The machine's modes are on its page ([../README.md](../README.md)). The lle build's own options:

<!-- options -->
| Option | Default | |
|---|---|---|
| `--lv0 FILE` | none: needed | LV0, the first PPU program, as an ELF (the firmware's `lv0`, decrypted) |
| `--lv1 FILE` | none: the run stops at lv1ldr | LV1, the hypervisor, as an ELF (the firmware's `lv1.self`, decrypted): what lv1ldr places when LV0 asks |
| `--flash FILE` | none: the image is built from `--ros` | the NOR flash's image: a 16 MiB dump of the console |
| `--ros FILE` | none | the CORE_OS package's decrypted payload, to build the flash's image when `--flash` is not given |
| `--hdd FILE` | none | the disk on the Southbridge's ATA controller 2, unit 0: its image, read-only, its writes in an overlay |
| `--hdd-rw` | off | the `--hdd` image is written in place, not its overlay |
| `--bd FILE` | none | the disc of the BD drive (an ATAPI DVD-ROM drive) on the Southbridge's ATA controller 1, unit 0: an ISO |
| `--keys FILE` | none: profiles stay encrypted | a keys file (`name = hex`), read in place: `spp_erk` and `spp_riv` decrypt the security profile for spp_verifier (`spp.lisp`) |
| `--otheros FILE` | none | an OtherOS Linux kernel image (`dtbImage.ps3.bin`, such as Petitboot): starts at 0x100 on xspe's LV1 hypercall layer (`lv1.lisp`), with `--bd` / `--hdd` and USB HID keyboard input (`usb.lisp`) |

| File | What it describes |
| --- | --- |
| `params.lisp` | the clocks (PPU 3.2 GHz, time base 79.8 MHz) and XDR's size |
| `sb.lisp` | the Southbridge's address windows (window 0 is the flash) and its serial port at 0x240_00FF_F300 |
| `sbpic.lisp` | the Southbridge's interrupt controller at 0x240_0000_8000, with Toshiba Spider's register layout ([LINUX37]) |
| `sbregs.lisp` | the Southbridge's registers no document describes: each keeps what is written, and each is named once |
| `ioc.lisp` | the IOC's inbound I/O address translation ([CBEHB] 7.3, 7.4): the IOST and IOPT walked, the devices' DMA |
| `gelic.lisp` | Gelic, the Ethernet, with Toshiba Spider's registers ([LINUX37]): its transmit descriptor chain; no network yet |
| `patac.lisp` | the Southbridge's two ATA controllers (SCC PATA, [LINUX37] pata_scc.c; their regions [PSDEVHV]): their registers, bus master DMA through the IOC, the drives (`--bd`, `--hdd`) |
| `encdec.lisp` | ENCDEC (Southbridge device 7, [PSDEVHV]; registers from LV1, unverified): its descriptor chains, moves through DMA port 12 or the Southbridge's own space, interrupt 5; no cipher yet |
| `rsx.lisp` | the RSX's BAR0 at 0x280_0000_0000: the endian switch and PMC.ID ([ENVYTOOLS]), a command port, the other registers kept |
| `rsxregs.lisp` | the names of the RSX registers LV1 uses, from [ENVYTOOLS] rnndb (NV40 family) |
| `sc.lisp` | syscon's mailbox at 0x240_0008_C000 ([PSDEVSC]) and the services LV0 asks for, one request at a time |
| `be.lisp` | the Cell's own MMIO registers outside the SPEs and the IIC: storage, lookup, access, reserved places ([CBEREG] 1.3) |
| `beregs.lisp` | the table of those registers from [CBEREG] 2, 4, 5, 7 to 11 (PPE privilege, IOC, MIC, TKM, EIB, BIC, pervasive), with the PS3's own values |
| `iic.lisp` | the internal interrupt controller ([CBEREG] 6, [CBEHB] 9.6): per-priority queues, IGP, CPL, IIC_IS, the threads' external interrupt |
| `spe.lisp` | the SPEs as the PPU sees them: LS, problem state (proxy DMA, mailboxes, run control), privilege areas 1 and 2, the MFC's interrupt packets |
| `isolate.lisp` | the isolation boundary: lv1ldr's work as LV0 sees it, LV1 placed from `--lv1` |
| `appldr.lisp` | appldr and the isolated modules it loads (sc_iso, spp_verifier) as LV1's ss_server2 sees them |
| `spp.lisp` | spp_verifier's decryption of the security profile in place, with `--keys` (spp_erk, spp_riv) |
| `flash.lisp` | the 16 MiB NOR flash at 0x240_1F00_0000 ([PSDEVFL]): its CFI and autoselect, the image from `--flash` or built from `--ros` |
| `mem.lisp` | the real map: XDR in the wide space; every other real address named once and counted |
| `lv1.lisp` | the LV1 hypervisor (`sc 1`) for `--otheros`: memory, HTAB/VAS, IRQ bitmaps/outlets, repository, VUART (`ps3av`, `sysmgr`), GPU/`ps3fb` iomap and blits, storage (`ps3rom` ATAPI, HDD, `PS3_NOTIFICATION_DEV_ID`) |
| `usb.lisp` | the PS3 Southbridge USB OHCI controller glued to `src/dev/usb/ohci` with the shared USB 1.1 HID Boot Keyboard (`src/dev/usb/core/hidkbd.lisp`) on port 0 |
| `cpu.lisp` | the PPU's two threads (model `cellhv`), the bus through translation, the run loop |
| `boot.lisp` | LV0's (and later LV1's) ELF placed in XDR, the entry checked |
| `main.lisp` | the entry: options, boot, run, summary |

Not described yet, in the order a run asks for them: the Southbridge at 0x240_0000_0000 (LV0's first accesses,
at 0x240_00FF_F000 and 0x240_0008_E000: syscon, flash, storage, USB, Ethernet), the RSX's own work (its FIFO, PGRAPH, the display), the devices (SATA, USB, Gelic, ENCDEC). Each
real address that no unit answers is named in the log the first time it is used (`ps3: no unit at ...`).

Firmware, keys and discs stay on the user's machine (CLAUDE.md, "No game or firmware content").
