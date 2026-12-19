# The PS3's hardware under LV1 (lle)

`-DXSPE_MACHINE=ps3 -DXSPE_MODE=lle` builds the PS3 as full system emulation. The aim is the console's own
hypervisor (LV1), then petitboot from the flash, then a Linux disc (Red Ribbon). This is the user's choice of
2026-12-19: boot-direct at LV1.

The boot chain before LV1 runs in isolated SPUs with keys of each console, so no description runs it. The run
starts where that chain leaves LV1 (`boot.lisp`): `--lv1 FILE` names LV1 as an ELF (the firmware's `lv1.self`,
decrypted by the user). Its segments go to XDR at their physical addresses, and thread 0 starts at the system
reset vector (0x100) in hypervisor real mode.

| File | What it describes |
| --- | --- |
| `params.lisp` | the clocks (PPU 3.2 GHz, time base 79.8 MHz) and XDR's size |
| `mem.lisp` | the real map: XDR in the wide space; every other real address named once and counted |
| `cpu.lisp` | the PPU's two threads (model `cellhv`), the bus through translation, the run loop |
| `boot.lisp` | LV1's ELF placed in XDR, its entry checked |
| `main.lisp` | the entry: options, boot, run, summary |

Not described yet, in the order a run of LV1 asks for them: the Cell's units (IIC, the SPEs and their MFC, the
memory and I/O controllers, pervasive), the Southbridge (syscon, flash, storage, USB, Ethernet), the RSX. Each
real address that no unit answers is named in the log the first time it is used (`ps3: no unit at ...`).

Firmware, keys and discs stay on the user's machine (CLAUDE.md, "No game or firmware content").
