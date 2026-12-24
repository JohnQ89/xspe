<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# src/os/portfolio: Portfolio, the 3DO's operating system

Package `:os.portfolio` (`:cl :core :lib`). It names no ISA and no host. The guest is the 3DO's ARM60, big-endian
([3DOKIT]), and the board gives the registers ([src/os/README.md](../README.md)).

It describes what a program needs to load and start, a part of the kernel folio and a part of the File folio. It
refuses every other call by name and stops the program. No firmware is read or needed.

## Layout

| File | Contents |
| --- | --- |
| `svc.lisp` | every call, declared once with `defsvc-decl`: 313 software interrupts and folio vectors |
| `hooks.lisp` | what the board gives: registers, the entry, the trap, the halt, the disc |
| `mem.lisp` | big-endian memory, refusals, `List`, the allocator |
| `item.lisp` | `DEFPF`, errors, items, folios and their vector tables |
| `kernel.lisp` | the kernel folio's calls that are implemented |
| `opera.lisp` | the Opera filesystem |
| `file.lisp` | `OpenDiskFile`, `CloseDiskFile` |
| `aif.lisp` | the AIF loader and the 3DO binary header |
| `boot.lisp` | the folios and the task, then the program; `LaunchMe` from a disc |
| `dispatch.lisp` | a number to its `DEFPF`, else the refusal |

## Calls

A call has one number ([3DOKIT], [3DOSWI]):

- A software interrupt: the folio in bits 16 up, the function below. `SWI $1000E` is `kprintf`.
- A folio vector: a word below the folio's base, at a negative offset. `(pf-vector folio offset)` is its number.
  This layer puts a trap (`SWI` number, `MOV pc, lr`) behind each word.

The folios are Kernel (1), Graphics (2), File (3), audio (4) and Operamath (5). The International folio's vectors are
declared by name, but no source gives its number or the name that `FindItem` asks for, so no program can find it.

`defsvc-decl` states a call's name, arguments and result. A guest's call is answered from it, and the same
declaration can later make the call as a host. No host side is written yet. A call whose arguments no source used
here gives has `:signature :unknown` and cannot have a `DEFPF`.

## Implemented

- Items: `CreateSizedItem` (semaphores), `DeleteItem` (semaphores, files), `FindItem` (folios, semaphores),
  `OpenItem`, `FindAndOpenItem`, `CloseItem`, `LookupItem`, `CheckItem`, `ItemOpened`.
- `LockItem`, `UnlockItem`; `AllocSignal`, `FreeSignal`, `SendSignal` (to itself), `WaitSignal` (when the bits are
  there), `Yield`.
- `AllocMemFromMemLists`, `FreeMemToMemLists`, `GetPageSize`, `memset`, `memcpy`.
- `InitList`, `AddHead`, `AddTail`, `InsertNodeFromTail`, `RemHead`, `RemTail`, `RemNode`.
- `kprintf` (`%d %u %x %c %s %%`), the startup call (no command line), exit (`SWI $11` and the kernel's vector).
- `OpenDiskFile`, `CloseDiskFile`.

## Refused

Everything else, by name: tasks and threads, messages and ports, IO (`SendIO`, `DoIO`, devices), timers, file
reads, disk streams, and every call of the Graphics, Audio and Math folios. The International folio is not made. A
vector with no known name is refused with its offset. A refusal is also the answer to an unknown folio name, node type
or item tag, to a non-executable or 26-bit image, and to a wait that nothing can end.

An address that a program gives, or that it wrote into a list, a node or its stack pointer, is followed only inside DRAM
and VRAM. Outside them the call is refused by name and touches nothing more. So is a string that does not end
(127 bytes for a name or a path, 4096 for `kprintf`'s format and each `%s`), a list of more than 65536 nodes and a
directory of more than 4096 blocks.

## Composing from a machine

`set(XSPE_MACHINE_OS portfolio)`. The board defines `portfolio-arg`, `portfolio-set-result`, `portfolio-sp`,
`portfolio-enter`, `portfolio-write-trap`, `portfolio-halt` and `portfolio-disc-read` (`hooks.lisp`), calls `pf-boot`
over its memory, then `pf-load-program` or `pf-disc-open` and `pf-boot-disc`. Its software interrupts go to
`pf-call`. The 3DO does this with `--portfolio` ([src/sys/threedo](../../sys/threedo/README.md)).

## Gaps

- The allocator is not the kernel's. It keeps a table outside the guest, rounds to 16 bytes and takes DRAM first. A
  program's addresses and item numbers differ from a console's.
- The kernel structures hold only the fields that `item.lisp` and `boot.lisp` write.
- A disc boots `LaunchMe` from its root. The console's kernel, shell and boot scripts are not run.
- Calls take no guest time.
- Nothing was compared with a console or a commercial title.

## Sources

[3DOKIT], [3DOSWI], [3DOAIF] and [ARMAIF] ([docs/refs.md](../../../docs/refs.md)). Leaked Portfolio source is not
a source. The SDK headers that are marked confidential are not one either. [docs/refs.md](../../../docs/refs.md)
records that [3DOKIT] and [3DOSWI] themselves take facts from the SDK's headers.

What rests on what:

| Fact | Source |
| --- | --- |
| the software interrupts' numbers, names and arguments | [3DOSWI], and [3DOKIT] for most |
| the AIF header; the 3DO header's stack size, flags and name | [ARMAIF]; [3DOAIF] |
| the folios' names, the vectors' offsets and names, the offsets in a node, list, semaphore, task and KernelBase, the memory flags, the item tags, the error values, the 3DO header's node type | [3DOKIT] alone |
| the Opera filesystem | [3DOKIT] alone, from discs |
| the four groups below | [3DOKIT] alone, from its reading of the disassembled kernel |

One source, not seen on a console. A program can see each of these by making the call; what a console answers is asked
for in issue #4527:

- **Signals.** `AllocSignal` gives the highest free bit from 30 down; bits 0 to 7 are taken from the start, and they and
  bit 31 are refused. `WaitSignal` waits for bit 2 (abort) as well. `SendSignal` of a bit that is not allocated
  answers 0.
- **Items and semaphores.** `LockItem` answers `$D57B9117` to a flag other than `SEM_WAIT`. A semaphore that nobody
  holds has owner -1. `DeleteItem` by another than the owner is `NOTPRIV`, `UnlockItem` by another than the holder
  `NOTOWNER`. `ItemOpened` answers 0, `NOTFOUND` or, for a first argument that is no task, `BADITEM`.
- **Lists and memory.** `InsertNodeFromTail` puts a node behind those of its own priority. `RemNode` clears the node's
  next link, and leaves a node alone whose next link is 0. `memcpy` copies overlapping ranges right. `GetPageSize` is
  32768 for DRAM, 2048 for VRAM and 16384 for VRAM with the system's flag.
- **Start and end.** At the entry r5 is argc, r6 argv and r7 KernelBase. Kernel -120 is what a program's startup calls
  before `main`, and a 0 at the stack's top says that there is no command line. Kernel -148 ends the program.
