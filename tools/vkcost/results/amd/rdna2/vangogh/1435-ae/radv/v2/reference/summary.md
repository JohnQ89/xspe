
## Sync

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdPipelineBarrier2 | image 1024 rgba8 color-attachment<->shader-read, sync2 |  | 0.3 ns (N=4096) | 0.3 ns..0.3 ns | 1080 ns | 0.0 ns | 248 ns |
| vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->transfer-src, sync1 |  | 0.2 ns (N=4096) | 0.2 ns..0.3 ns | 960 ns | 0.0 ns | 211 ns |
| vkCmdPipelineBarrier | image 1024 rgba8 undefined->color-attachment (discard), sync1 |  | 1750 ns (N=4096) | 1748 ns..1751 ns | 2880 ns | 1752 ns | 863 ns |
| vkCmdPipelineBarrier2 | memory transfer->fragment, sync2 |  | 0.4 ns (N=4096) | 0.4 ns..0.5 ns | 1840 ns | -0.0 ns | 120 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | reset, transfer->transfer, sync2 |  | 244 ns (N=4096) | 242 ns..244 ns | 240 ns | 244 ns | 43 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait, transfer->transfer, sync2 |  | 2493 ns (N=4096) | 2491 ns..2661 ns | 2120 ns | 2495 ns | 323 ns |
| vkCmdPipelineBarrier2 | 8 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.4 ns (N=4096) | 0.4 ns..0.6 ns | 1640 ns | 0.0 ns | 294 ns |
| vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->general, sync1 |  | 0.2 ns (N=4096) | 0.2 ns..0.3 ns | 1240 ns | 0.0 ns | 209 ns |
| vkCmdPipelineBarrier2 | 1 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.4 ns (N=4096) | 0.4 ns..0.4 ns | 1560 ns | 0.0 ns | 125 ns |
| vkCmdPipelineBarrier | image 1024 d32 depth-attachment<->shader-read, sync1 |  | 0.3 ns (N=4096) | 0.3 ns..0.3 ns | 1120 ns | 0.0 ns | 220 ns |
| vkCmdPipelineBarrier2 | image 1024 rgba8 undefined->color-attachment (discard), sync2 |  | 1750 ns (N=4096) | 1748 ns..1751 ns | 3160 ns | 1751 ns | 838 ns |
| vkCmdSetEvent/vkCmdWaitEvents | set, transfer->transfer, sync1 |  | 244 ns (N=4096) | 243 ns..244 ns | 200 ns | 244 ns | 60 ns |
| vkCmdPipelineBarrier2 | 1 image barriers 1024 rgba8 color-attachment<->shader-read in one call, sync2 |  | 0.3 ns (N=4096) | 0.3 ns..0.3 ns | 840 ns | 0.0 ns | 246 ns |
| vkCmdSetEvent/vkCmdWaitEvents | reset, transfer->transfer, sync1 |  | 244 ns (N=4096) | 242 ns..244 ns | 240 ns | 244 ns | 49 ns |
| vkCmdPipelineBarrier | memory color-attachment->fragment, sync1 |  | 0.5 ns (N=4096) | 0.4 ns..0.5 ns | 1800 ns | 0.0 ns | 133 ns |
| vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->general, sync2 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 800 ns | 0.1 ns | 188 ns |
| vkCmdPipelineBarrier2 | 2 image barriers 1024 rgba8 color-attachment<->shader-read in one call, sync2 |  | 0.3 ns (N=4096) | 0.3 ns..0.6 ns | 1120 ns | 0.0 ns | 370 ns |
| vkCmdPipelineBarrier | buffer 256B transfer->transfer, sync1 |  | 0.4 ns (N=4096) | 0.4 ns..0.4 ns | 1560 ns | 0.0 ns | 146 ns |
| vkCmdPipelineBarrier2 | 4 image barriers 1024 rgba8 color-attachment<->shader-read in one call, sync2 |  | 0.5 ns (N=4096) | 0.5 ns..0.6 ns | 1080 ns | 0.3 ns | 605 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait+reset, transfer->transfer, sync2 |  | 2728 ns (N=4096) | 2716 ns..2736 ns | 3560 ns | 2726 ns | 376 ns |
| vkCmdPipelineBarrier | buffer 64MiB transfer->transfer, sync1 |  | 0.4 ns (N=4096) | 0.4 ns..0.4 ns | 1400 ns | 0.0 ns | 142 ns |
| vkCmdPipelineBarrier2 | 4 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.4 ns (N=4096) | 0.4 ns..0.4 ns | 1760 ns | 0.0 ns | 199 ns |
| vkCmdPipelineBarrier | memory all->all, sync1 |  | 0.4 ns (N=4096) | 0.4 ns..0.5 ns | 1480 ns | 0.1 ns | 177 ns |
| vkCmdPipelineBarrier2 | image 1024 d32 depth-attachment<->shader-read, sync2 |  | 0.3 ns (N=4096) | 0.3 ns..0.3 ns | 1040 ns | 0.0 ns | 209 ns |
| vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->transfer-src, sync2 |  | 0.2 ns (N=4096) | 0.2 ns..0.3 ns | 960 ns | 0.0 ns | 188 ns |
| vkCmdPipelineBarrier2 | buffer 64MiB transfer->transfer, sync2 |  | 0.4 ns (N=4096) | 0.4 ns..0.4 ns | 1640 ns | 0.0 ns | 121 ns |
| vkCmdPipelineBarrier | execution only all->all, sync1 |  | 0.0 ns (N=4096) | 0.0 ns..0.0 ns | 80 ns | 0.0 ns | 143 ns |
| vkCmdPipelineBarrier | memory compute->compute (same stage), sync1 |  | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 145 ns |
| vkCmdPipelineBarrier2 | 16 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.7 ns (N=4096) | 0.7 ns..0.7 ns | 1600 ns | 0.4 ns | 468 ns |
| vkCmdPipelineBarrier2 | execution only all->all, sync2 |  | 0.0 ns (N=4096) | 0.0 ns..0.0 ns | 40 ns | 0.0 ns | 132 ns |
| vkCmdPipelineBarrier2 | memory compute->indirect+vertex-input, sync2 |  | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 120 ns |
| vkCmdPipelineBarrier2 | memory color-attachment->fragment, sync2 |  | 0.5 ns (N=4096) | 0.4 ns..0.5 ns | 1500 ns | 0.1 ns | 124 ns |
| vkCmdPipelineBarrier2 | 2 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.4 ns (N=4096) | 0.4 ns..0.4 ns | 1320 ns | 0.1 ns | 151 ns |
| vkCmdPipelineBarrier | buffer 64MiB transfer->compute, sync1 |  | 0.5 ns (N=4096) | 0.4 ns..0.5 ns | 1340 ns | 0.1 ns | 141 ns |
| vkCmdPipelineBarrier2 | memory transfer->transfer (same stage), sync2 |  | 0.4 ns (N=4096) | 0.3 ns..0.4 ns | 1200 ns | 0.1 ns | 127 ns |
| vkCmdPipelineBarrier | memory transfer->fragment, sync1 |  | 0.5 ns (N=4096) | 0.4 ns..0.5 ns | 1840 ns | 0.0 ns | 137 ns |
| vkCmdSetEvent/vkCmdWaitEvents | set+wait+reset, transfer->transfer, sync1 |  | 2498 ns (N=4096) | 2494 ns..2670 ns | 3360 ns | 2501 ns | 539 ns |
| vkCmdPipelineBarrier2 | buffer 256B transfer->transfer, sync2 |  | 0.4 ns (N=4096) | 0.4 ns..0.4 ns | 1720 ns | 0.0 ns | 120 ns |
| vkCmdPipelineBarrier2 | memory compute->compute (same stage), sync2 |  | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 123 ns |
| vkCmdSetEvent/vkCmdWaitEvents | set+wait, transfer->transfer, sync1 |  | 2626 ns (N=4096) | 2484 ns..2664 ns | 2200 ns | 2680 ns | 513 ns |
| vkCmdPipelineBarrier | memory transfer->transfer (same stage), sync1 |  | 0.4 ns (N=4096) | 0.4 ns..0.4 ns | 1700 ns | 0.0 ns | 142 ns |
| vkCmdPipelineBarrier2 | buffer 64MiB transfer->compute, sync2 |  | 0.4 ns (N=4096) | 0.4 ns..0.5 ns | 1880 ns | -0.0 ns | 121 ns |
| vkCmdPipelineBarrier | image 1024 rgba8 color-attachment<->shader-read, sync1 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 1040 ns | 0.0 ns | 278 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | set, transfer->transfer, sync2 |  | 244 ns (N=4096) | 240 ns..244 ns | 240 ns | 244 ns | 54 ns |
| vkCmdPipelineBarrier2 | memory all->all, sync2 |  | 0.5 ns (N=4096) | 0.4 ns..0.5 ns | 1900 ns | 0.0 ns | 156 ns |
| vkCmdPipelineBarrier | memory compute->indirect+vertex-input, sync1 |  | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 140 ns |

## Copies

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdCopyBufferToImage | buffer->image rgba8 1024x1024 (4MiB), src host-visible |  | 151.6 us (N=1024) | 151.2 us..152.2 us | 155.9 us | 151.5 us | 3695 ns |
| vkCmdCopyBuffer | buffer->buffer 16KiB, src host-visible |  | 151 ns (N=4096) | 151 ns..152 ns | 560 ns | 153 ns | 500 ns |
| vkCmdCopyBuffer | buffer->buffer 4MiB, src host-visible |  | 96.6 us (N=1024) | 96.6 us..97.2 us | 92.1 us | 96.6 us | 645 ns |
| vkCmdCopyBuffer | buffer->buffer 64B, src device-local |  | 132 ns (N=4096) | 132 ns..132 ns | -80 ns | 132 ns | 88 ns |
| vkCmdCopyBuffer | buffer->buffer 64B, src host-visible |  | 132 ns (N=4096) | 132 ns..132 ns | -80 ns | 133 ns | 87 ns |
| vkCmdCopyBuffer | buffer->buffer 4MiB, src device-local |  | 96.7 us (N=1024) | 96.6 us..97.3 us | 91.3 us | 96.6 us | 653 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 256x256 (256KiB), src host-visible |  | 5161 ns (N=4096) | 5141 ns..5178 ns | 8720 ns | 5183 ns | 3639 ns |
| vkCmdCopyBuffer | buffer->buffer 256KiB, src host-visible |  | 2567 ns (N=4096) | 2564 ns..2571 ns | 11.1 us | 2566 ns | 545 ns |
| vkCmdCopyBuffer | buffer->buffer 16KiB, src device-local |  | 151 ns (N=4096) | 150 ns..152 ns | 520 ns | 153 ns | 500 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4096x4096 (64MiB), src device-local |  | 2.13 ms (N=64) | 2.12 ms..2.14 ms | 2.15 ms | 2.13 ms | 5717 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 16x16 (1KiB), src device-local |  | 441 ns (N=4096) | 427 ns..454 ns | 2240 ns | 470 ns | 3649 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 16x16 (1KiB), src host-visible |  | 440 ns (N=4096) | 429 ns..454 ns | 2240 ns | 469 ns | 3650 ns |
| vkCmdCopyBuffer | buffer->buffer 256KiB, src device-local |  | 2562 ns (N=4096) | 2558 ns..2564 ns | 3240 ns | 2563 ns | 513 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 1024x1024 (4MiB), src device-local |  | 151.7 us (N=1024) | 151.1 us..152.2 us | 155.8 us | 151.6 us | 3731 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4096x4096 (64MiB), src host-visible |  | 2.13 ms (N=64) | 2.12 ms..2.14 ms | 2.14 ms | 2.13 ms | 5712 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 64x64 (16KiB), src device-local |  | 471 ns (N=4096) | 458 ns..483 ns | 2480 ns | 498 ns | 3674 ns |
| vkCmdCopyBuffer | buffer->buffer 64MiB, src host-visible |  | 1.55 ms (N=64) | 1.55 ms..1.56 ms | 1.54 ms | 1.55 ms | 769 ns |
| vkCmdCopyBuffer | buffer->buffer 1KiB, src host-visible |  | 159 ns (N=4096) | 159 ns..159 ns | -80 ns | 160 ns | 87 ns |
| vkCmdCopyBuffer | buffer->buffer 1KiB, src device-local |  | 154 ns (N=4096) | 132 ns..159 ns | -80 ns | 161 ns | 87 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4x4 (64B), src host-visible |  | 439 ns (N=4096) | 427 ns..452 ns | 2180 ns | 467 ns | 3659 ns |
| vkCmdCopyBuffer | buffer->buffer 64MiB, src device-local |  | 1.55 ms (N=64) | 1.54 ms..1.56 ms | 1.80 ms | 1.55 ms | 770 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 256x256 (256KiB), src device-local |  | 5160 ns (N=4096) | 5138 ns..5180 ns | 8860 ns | 5185 ns | 3626 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 64x64 (16KiB), src host-visible |  | 476 ns (N=4096) | 463 ns..493 ns | 2600 ns | 502 ns | 3658 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4x4 (64B), src device-local |  | 437 ns (N=4096) | 424 ns..454 ns | 1880 ns | 465 ns | 3632 ns |

## Clears and blits

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdClearColorImage | color rgba16f 1024x1024 |  | 89.4 us (N=1024) | 88.9 us..91.8 us | 179.5 us | 89.4 us | 3689 ns |
| vkCmdClearColorImage | color rgba8 256x256 |  | 4338 ns (N=4096) | 4322 ns..4354 ns | 3840 ns | 4358 ns | 3586 ns |
| vkCmdBlitImage | rgba8 1024->512 (scaled), nearest |  | 62.4 us (N=4096) | 62.3 us..62.5 us | 58.6 us | 62.5 us | 3903 ns |
| vkCmdBlitImage | rgba32f 1024->512 (scaled), linear |  | 245.6 us (N=1024) | 245.1 us..246.1 us | 284.8 us | 245.9 us | 3886 ns |
| vkCmdBlitImage | rgba8 1024->512 (scaled), linear |  | 62.4 us (N=4096) | 62.3 us..62.5 us | 58.7 us | 62.5 us | 3899 ns |
| vkCmdClearColorImage | color rgba8 4096x4096 |  | 741.2 us (N=256) | 729.7 us..745.3 us | 1.07 ms | 744.7 us | 4530 ns |
| vkCmdBlitImage | rgba8->rgba16f 1024->1024 (format conversion), linear |  | 159.9 us (N=1024) | 159.1 us..160.2 us | 563.4 us | 159.8 us | 3969 ns |
| vkCmdClearColorImage | color rgba8 1024x1024 |  | 46.2 us (N=4096) | 45.7 us..46.8 us | 70.7 us | 46.3 us | 3585 ns |
| vkCmdClearAttachments | depth d32, full 1024x1024, in pass |  | 10.7 us (N=4096) | 10.7 us..10.8 us | 68.6 us | 10.3 us | 1442 ns |
| vkCmdClearDepthStencilImage | depth d32 1024x1024 |  | 526 ns (N=4096) | 525 ns..526 ns | 440 ns | 528 ns | 1278 ns |
| vkCmdClearAttachments | color rgba8, full 1024x1024, in pass |  | 26.7 us (N=4096) | 26.5 us..27.1 us | 68.3 us | 26.9 us | 2386 ns |
| vkCmdClearColorImage | color rgba32f 1024x1024 |  | 183.1 us (N=1024) | 180.6 us..183.8 us | 275.1 us | 183.9 us | 3656 ns |
| vkCmdBlitImage | rgba32f 1024->1024 (unscaled), linear |  | 386.7 us (N=256) | 385.8 us..390.2 us | 448.0 us | 387.1 us | 4837 ns |
| vkCmdBlitImage | rgba16f 1024->1024 (unscaled), linear |  | 193.4 us (N=1024) | 192.9 us..194.0 us | 192.0 us | 193.5 us | 3992 ns |
| vkCmdBlitImage | rgba16f 1024->512 (scaled), linear |  | 123.2 us (N=1024) | 122.8 us..124.0 us | 119.5 us | 123.3 us | 3941 ns |
| vkCmdClearAttachments | color rgba8, 64x64 rect, in pass |  | 381 ns (N=4096) | 365 ns..391 ns | 2040 ns | 408 ns | 1762 ns |
| vkCmdBlitImage | rgba8 1024->1024 (unscaled), linear |  | 96.2 us (N=1024) | 96.0 us..96.6 us | 125.7 us | 96.0 us | 3926 ns |

## Binds and dynamic state (alone, and with a 3-vertex draw in one pixel)

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdBindDescriptorSets | 3 set(s), alternate two groups | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 52 ns |
| vkCmdBindDescriptorSets | compute, 1 set, alternate, +dispatch(1) | trivial | 32 ns (N=4096) | 27 ns..32 ns | 320 ns | 34 ns | 127 ns |
| vkCmdBindDescriptorSets | 4 set(s), alternate two groups, +draw(3, 1px) | trivial | 36 ns (N=4096) | 36 ns..36 ns | 1460 ns | 36 ns | 152 ns |
| vkCmdSetDepthCompareOp | alternate values, +draw(3, 1px) | trivial dynamic | 36 ns (N=4096) | 36 ns..36 ns | 1500 ns | 36 ns | 152 ns |
| vkCmdSetColorWriteMaskEXT | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 14 ns |
| vkCmdBindDescriptorSets | 2 set(s), alternate two groups, +draw(3, 1px) | trivial | 36 ns (N=4096) | 36 ns..36 ns | 1480 ns | 36 ns | 130 ns |
| vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) | trivial | 36 ns (N=4096) | 36 ns..36 ns | 1440 ns | 36 ns | 67 ns |
| vkCmdPushConstants | 16 B | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 17 ns |
| vkCmdSetDepthBias | alternate values, +draw(3, 1px) | trivial dynamic | 218 ns (N=4096) | 217 ns..218 ns | 1280 ns | 219 ns | 115 ns |
| vkCmdBindDescriptorSets | 3 set(s), alternate two groups, +draw(3, 1px) | trivial | 36 ns (N=4096) | 36 ns..36 ns | 1520 ns | 36 ns | 139 ns |
| vkCmdBindVertexBuffers | 1 binding, alternate buffers, +draw(3, 1px) | trivial | 36 ns (N=4096) | 35 ns..36 ns | 1360 ns | 36 ns | 119 ns |
| vkCmdSetDepthTestEnable | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 6.9 ns |
| vkCmdSetDepthWriteEnable | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 6.9 ns |
| vkCmdPushConstants | 4 B | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 17 ns |
| vkCmdSetScissor | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 16 ns |
| vkCmdSetColorBlendEnableEXT | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 13 ns |
| vkCmdBindVertexBuffers | 1 binding, alternate buffers | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 30 ns |
| vkCmdBindDescriptorSets | 4 set(s), alternate two groups | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 63 ns |
| vkCmdBindPipeline | graphics, switch state depth off<->on, +draw(3, 1px) | trivial | 625 ns (N=4096) | 609 ns..639 ns | 1120 ns | 662 ns | 1080 ns |
| vkCmdSetFrontFace | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 6.9 ns |
| vkCmdSetDepthCompareOp | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 7.4 ns |
| vkCmdPushConstants | 64 B | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 20 ns |
| vkCmdPushConstants | 128 B | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 21 ns |
| vkCmdBindPipeline | compute, switch trivial<->medium, +dispatch(1) | trivial|medium | 84 ns (N=4096) | 74 ns..84 ns | 240 ns | 90 ns | 152 ns |
| vkCmdSetDepthTestEnable | alternate values, +draw(3, 1px) | trivial dynamic | 217 ns (N=4096) | 217 ns..217 ns | 1560 ns | 217 ns | 153 ns |
| vkCmdBindPipeline | graphics, switch state blend off<->on | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 264 ns |
| vkCmdBindDescriptorSets | 1 set(s), alternate two groups | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -60 ns | - | 30 ns |
| vkCmdBindPipeline | graphics, switch state depth off<->on | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 252 ns |
| vkCmdSetBlendConstants | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 15 ns |
| vkCmdBindPipeline | graphics, same pipeline again, +draw(3, 1px) | trivial | 36 ns (N=4096) | 36 ns..36 ns | 1480 ns | 36 ns | 264 ns |
| vkCmdBindPipeline | compute, same pipeline again, +dispatch(1) | trivial | 32 ns (N=4096) | 32 ns..32 ns | 240 ns | 32 ns | 100 ns |
| vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate, +draw(3, 1px) | trivial | 36 ns (N=4096) | 36 ns..36 ns | 1480 ns | 36 ns | 133 ns |
| vkCmdPushConstants | 128 B, +draw(3, 1px) | trivial | 44 ns (N=4096) | 40 ns..44 ns | 1000 ns | 47 ns | 165 ns |
| vkCmdSetViewport | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 25 ns |
| vkCmdBindPipeline | graphics, same pipeline again | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 115 ns |
| vkCmdSetCullMode | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 6.9 ns |
| vkCmdDispatch | 1 group, alone (the +dispatch baseline) | trivial | 31 ns (N=4096) | 31 ns..31 ns | 380 ns | 32 ns | 63 ns |
| vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 24 ns |
| vkCmdBindIndexBuffer | uint32, alternate offsets, +draw(3, 1px) | trivial | 36 ns (N=4096) | 32 ns..36 ns | 1040 ns | 36 ns | 83 ns |
| vkCmdSetStencilReference | alternate values, +draw(3, 1px) | trivial dynamic | 34 ns (N=4096) | 30 ns..36 ns | 1120 ns | 36 ns | 74 ns |
| vkCmdBindPipeline | compute, switch trivial<->medium | trivial|medium | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 23 ns |
| vkCmdSetColorBlendEnableEXT | alternate values, +draw(3, 1px) | trivial dynamic | 378 ns (N=4096) | 223 ns..407 ns | 1480 ns | 430 ns | 535 ns |
| vkCmdSetColorWriteMaskEXT | alternate values, +draw(3, 1px) | trivial dynamic | 224 ns (N=4096) | 223 ns..305 ns | 1480 ns | 225 ns | 611 ns |
| vkCmdBindPipeline | graphics, switch state blend off<->on, +draw(3, 1px) | trivial | 643 ns (N=4096) | 630 ns..657 ns | 1480 ns | 678 ns | 1115 ns |
| vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets, +draw(3, 1px) | trivial | 36 ns (N=4096) | 34 ns..36 ns | 1120 ns | 38 ns | 165 ns |
| vkCmdSetDepthWriteEnable | alternate values, +draw(3, 1px) | trivial dynamic | 36 ns (N=4096) | 32 ns..36 ns | 1120 ns | 38 ns | 152 ns |
| vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -40 ns | - | 70 ns |
| vkCmdBindIndexBuffer | uint32, alternate offsets | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 14 ns |
| vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 20 ns |
| vkCmdPushConstants | 64 B, +draw(3, 1px) | trivial | 44 ns (N=4096) | 44 ns..44 ns | 1480 ns | 44 ns | 164 ns |
| vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) | trivial dynamic | 36 ns (N=4096) | 36 ns..36 ns | 1480 ns | 36 ns | 66 ns |
| vkCmdBindDescriptorSets | 1 set(s), alternate two groups, +draw(3, 1px) | trivial | 36 ns (N=4096) | 36 ns..36 ns | 1480 ns | 36 ns | 122 ns |
| vkCmdSetBlendConstants | alternate values, +draw(3, 1px) | trivial dynamic | 217 ns (N=4096) | 217 ns..217 ns | 1520 ns | 218 ns | 106 ns |
| vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets, +draw(3, 1px) | trivial | 36 ns (N=4096) | 36 ns..36 ns | 1480 ns | 36 ns | 136 ns |
| vkCmdSetDepthBias | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 12 ns |
| vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets, +draw(3, 1px) | trivial | 51 ns (N=4096) | 45 ns..52 ns | 1040 ns | 55 ns | 149 ns |
| vkCmdSetStencilReference | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 7.7 ns |
| vkCmdPushConstants | 16 B, +draw(3, 1px) | trivial | 44 ns (N=4096) | 44 ns..44 ns | 1480 ns | 44 ns | 161 ns |
| vkCmdSetScissor | alternate values, +draw(3, 1px) | trivial dynamic | 217 ns (N=4096) | 217 ns..217 ns | 1480 ns | 217 ns | 134 ns |
| vkCmdBindDescriptorSets | compute, 1 set, alternate | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 30 ns |
| vkCmdSetViewport | alternate values, +draw(3, 1px) | trivial dynamic | 194 ns (N=4096) | 194 ns..378 ns | 1520 ns | 194 ns | 283 ns |
| vkCmdBindPipeline | compute, same pipeline again | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 11 ns |
| vkCmdBindPipeline | graphics, switch shaders trivial<->medium, +draw(3, 1px) | trivial|medium | 638 ns (N=4096) | 624 ns..654 ns | 1440 ns | 675 ns | 1025 ns |
| vkCmdBindPipeline | graphics, switch shaders trivial<->medium | trivial|medium | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 262 ns |
| vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 44 ns |
| vkCmdSetCullMode | alternate values, +draw(3, 1px) | trivial dynamic | 184 ns (N=4096) | 184 ns..184 ns | 1460 ns | 184 ns | 130 ns |
| vkCmdSetFrontFace | alternate values, +draw(3, 1px) | trivial dynamic | 184 ns (N=4096) | 169 ns..184 ns | 1040 ns | 195 ns | 133 ns |
| vkCmdBindDescriptorSets | 2 set(s), alternate two groups | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 41 ns |

## Rendering begin and end

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, dontcare/store, render pass object |  | 301 ns (N=4096) | 301 ns..302 ns | -40 ns | 302 ns | 1548 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, clear/dontcare |  | 107.7 us (N=1024) | 106.0 us..108.9 us | 126.4 us | 108.4 us | 9855 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, clear/dontcare |  | 80.5 us (N=1024) | 79.2 us..81.5 us | 76.4 us | 80.8 us | 7538 ns |
| vkCmdBeginRendering+End | only depth d32 1024, load/store |  | 311 ns (N=4096) | 283 ns..325 ns | 40 ns | 373 ns | 374 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, clear/dontcare, render pass object |  | 107.5 us (N=1024) | 106.0 us..109.2 us | 102.1 us | 108.0 us | 10.8 us |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, dontcare/store, render pass object |  | 112 ns (N=4096) | 112 ns..113 ns | -80 ns | 114 ns | 737 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, load/store |  | 258 ns (N=4096) | 112 ns..275 ns | -80 ns | 311 ns | 409 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, dontcare/dontcare |  | 176 ns (N=4096) | 172 ns..195 ns | -80 ns | 178 ns | 583 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, clear/dontcare |  | 26.7 us (N=4096) | 26.5 us..27.0 us | 26.5 us | 26.8 us | 2912 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, load/store, render pass object |  | 113 ns (N=4096) | 112 ns..113 ns | -80 ns | 114 ns | 736 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, load/dontcare |  | 301 ns (N=4096) | 301 ns..301 ns | -40 ns | 301 ns | 829 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, clear/store, render pass object |  | 107.3 us (N=1024) | 105.9 us..108.7 us | 116.2 us | 107.9 us | 10.8 us |
| vkCmdBeginRendering+End | 4 color rgba8 1024, load/store |  | 301 ns (N=4096) | 301 ns..302 ns | -40 ns | 301 ns | 828 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, dontcare/store |  | 260 ns (N=4096) | 174 ns..290 ns | -80 ns | 316 ns | 406 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, load/dontcare, render pass object |  | 302 ns (N=4096) | 302 ns..362 ns | -40 ns | 303 ns | 1539 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, load/store |  | 236 ns (N=4096) | 236 ns..337 ns | -80 ns | 237 ns | 676 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, clear/store |  | 107.7 us (N=1024) | 106.0 us..108.8 us | 102.2 us | 108.4 us | 9906 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, load/store, render pass object |  | 301 ns (N=4096) | 301 ns..302 ns | -40 ns | 302 ns | 1548 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, load/dontcare, render pass object |  | 113 ns (N=4096) | 112 ns..113 ns | -80 ns | 114 ns | 732 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, dontcare/dontcare, render pass object |  | 301 ns (N=4096) | 301 ns..301 ns | -40 ns | 302 ns | 1553 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, dontcare/store |  | 236 ns (N=4096) | 236 ns..238 ns | -80 ns | 237 ns | 668 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, load/store |  | 174 ns (N=4096) | 172 ns..184 ns | -80 ns | 175 ns | 579 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, load/dontcare |  | 176 ns (N=4096) | 172 ns..177 ns | -80 ns | 177 ns | 589 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, load/store |  | 192 ns (N=4096) | 188 ns..206 ns | 80 ns | 194 ns | 616 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, load/dontcare |  | 265 ns (N=4096) | 113 ns..295 ns | -80 ns | 322 ns | 404 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, clear/store |  | 80.5 us (N=1024) | 79.2 us..81.5 us | 76.2 us | 80.8 us | 7581 ns |
| vkCmdBeginRendering+End | only depth d32 1024, clear/store |  | 2280 ns (N=4096) | 2269 ns..2294 ns | 3840 ns | 2317 ns | 1349 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, clear/store |  | 26.7 us (N=4096) | 26.5 us..27.0 us | 26.6 us | 26.8 us | 2917 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, dontcare/store |  | 301 ns (N=4096) | 301 ns..301 ns | -40 ns | 301 ns | 829 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, load/dontcare |  | 237 ns (N=4096) | 236 ns..332 ns | -80 ns | 237 ns | 665 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, clear/dontcare, render pass object |  | 26.6 us (N=4096) | 26.5 us..27.0 us | 23.8 us | 26.7 us | 3317 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, clear/dontcare |  | 53.8 us (N=4096) | 53.4 us..54.2 us | 50.5 us | 54.0 us | 5259 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth, clear/store, +draw(3, half the target) | trivial | 53.6 us (N=4096) | 53.4 us..54.2 us | 50.2 us | 53.0 us | 4715 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, dontcare/dontcare |  | 301 ns (N=4096) | 301 ns..302 ns | -40 ns | 302 ns | 838 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, dontcare/store |  | 176 ns (N=4096) | 172 ns..177 ns | -80 ns | 178 ns | 587 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, dontcare/dontcare, render pass object |  | 113 ns (N=4096) | 112 ns..113 ns | -80 ns | 115 ns | 732 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, dontcare/dontcare |  | 237 ns (N=4096) | 236 ns..333 ns | -80 ns | 237 ns | 663 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, clear/store |  | 53.8 us (N=4096) | 53.3 us..54.2 us | 61.9 us | 54.0 us | 5232 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, dontcare/dontcare |  | 265 ns (N=4096) | 113 ns..299 ns | -80 ns | 322 ns | 403 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, clear/store |  | 28.9 us (N=4096) | 28.8 us..29.2 us | 25.5 us | 28.9 us | 3928 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth, dontcare/store, +draw(3, half the target) | trivial | 21.1 us (N=4096) | 21.1 us..21.3 us | 35.2 us | 21.1 us | 1141 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, clear/store, render pass object |  | 26.6 us (N=4096) | 26.5 us..26.9 us | 23.4 us | 26.7 us | 3333 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth, load/store, +draw(3, half the target) | trivial | 21.1 us (N=4096) | 21.1 us..21.4 us | 23.8 us | 21.1 us | 1128 ns |

## Other draws and dispatches

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdDrawIndirect | drawCount 16, 3 vertices each, 1px | trivial, blend off, depth off | 869 ns (N=4096) | 830 ns..870 ns | 1320 ns | 911 ns | 134 ns |
| vkCmdDrawIndirect | drawCount 16, 3 vertices each, half the target | trivial, blend off, depth off | 335.5 us (N=256) | 335.4 us..335.7 us | 532.1 us | 335.6 us | 217 ns |
| vkCmdDrawIndirect | drawCount 64, 3 vertices each, half the target | trivial, blend off, depth off | 1.34 ms (N=64) | 1.34 ms..1.34 ms | 1.36 ms | 1.34 ms | 484 ns |
| vkCmdDrawIndexed | 3 vertices, 1px | trivial, blend off, depth off | 11 ns (N=4096) | 11 ns..11 ns | 1480 ns | 10 ns | 67 ns |
| vkCmdDrawIndexedIndirect | drawCount 16, 3 vertices each, 1px | trivial, blend off, depth off | 926 ns (N=4096) | 924 ns..927 ns | 2080 ns | 927 ns | 121 ns |
| vkCmdDrawIndexedIndirect | drawCount 4, 3 vertices each, 1px | trivial, blend off, depth off | 241 ns (N=4096) | 214 ns..242 ns | 1160 ns | 243 ns | 83 ns |
| vkCmdDrawIndirect | drawCount 4, 3 vertices each, 1px | trivial, blend off, depth off | 233 ns (N=4096) | 233 ns..234 ns | 1720 ns | 232 ns | 91 ns |
| vkCmdDrawIndexedIndirect | drawCount 16, 3 vertices each, half the target | trivial, blend off, depth off | 335.3 us (N=256) | 335.1 us..335.6 us | 532.5 us | 335.2 us | 205 ns |
| vkCmdDispatchIndirect | 64 groups of 64 | trivial | 222 ns (N=4096) | 222 ns..224 ns | 600 ns | 221 ns | 62 ns |
| vkCmdDrawIndirect | drawCount 1, 3 vertices each, 1px | trivial, blend off, depth off | 89 ns (N=4096) | 78 ns..89 ns | 1120 ns | 93 ns | 88 ns |
| vkCmdDrawIndexedIndirect | drawCount 64, 3 vertices each, half the target | trivial, blend off, depth off | 1.35 ms (N=64) | 1.35 ms..1.35 ms | 2.09 ms | 1.35 ms | 472 ns |
| vkCmdDrawIndexed | 98304 vertices, half the target | trivial, blend off, depth off | 106.0 us (N=1024) | 105.7 us..107.0 us | 160.2 us | 106.0 us | 117 ns |
| vkCmdDrawIndirect | drawCount 1, 3 vertices each, half the target | trivial, blend off, depth off | 20.9 us (N=4096) | 20.9 us..21.0 us | 23.2 us | 20.9 us | 134 ns |
| vkCmdDrawIndexedIndirect | drawCount 1, 3 vertices each, half the target | trivial, blend off, depth off | 21.0 us (N=4096) | 21.0 us..21.1 us | 35.9 us | 21.0 us | 119 ns |
| vkCmdDrawIndexedIndirect | drawCount 64, 3 vertices each, 1px | trivial, blend off, depth off | 3229 ns (N=4096) | 2773 ns..3660 ns | 3840 ns | 3085 ns | 121 ns |
| vkCmdDrawIndexedIndirect | drawCount 4, 3 vertices each, half the target | trivial, blend off, depth off | 83.9 us (N=1024) | 83.8 us..83.9 us | 135.7 us | 83.9 us | 138 ns |
| vkCmdDrawIndirect | drawCount 64, 3 vertices each, 1px | trivial, blend off, depth off | 3423 ns (N=4096) | 3420 ns..3425 ns | 4600 ns | 3422 ns | 136 ns |
| vkCmdDrawIndexedIndirect | drawCount 1, 3 vertices each, 1px | trivial, blend off, depth off | 56 ns (N=4096) | 50 ns..61 ns | 1140 ns | 60 ns | 80 ns |
| vkCmdDrawIndirect | drawCount 4, 3 vertices each, half the target | trivial, blend off, depth off | 83.8 us (N=1024) | 83.8 us..83.9 us | 86.7 us | 83.8 us | 151 ns |

## Compound: a draw with the pipeline it runs (GPU ns per draw, at the largest N)

| pipeline | 3 vertices, 1px (vertex-bound) | 3 vertices, half the 1024x1024 target | 3072 vertices, 1px (vertex-bound) | 3072 vertices, half the 1024x1024 target | 98304 vertices, 1px (vertex-bound) | 98304 vertices, half the 1024x1024 target | 1048575 vertices, 1px (vertex-bound) | 1048575 vertices, half the 1024x1024 target |
|---|---|---|---|---|---|---|---|---|
| trivial, blend off, depth off | 31 ns | 20.9 us | 748 ns | 35.4 us | 15.3 us | 104.5 us | 163.5 us | 665.2 us |
| trivial, blend off, depth on | 36 ns | 21.0 us | 748 ns | 54.2 us | 15.3 us | 140.7 us | 163.6 us | 665.0 us |
| trivial, blend on, depth off | 32 ns | 41.9 us | 750 ns | 52.0 us | 15.3 us | 144.6 us | 163.6 us | 666.4 us |
| trivial, blend on, depth on | 33 ns | 41.9 us | 750 ns | 52.0 us | 15.3 us | 144.8 us | 163.5 us | 665.6 us |
| medium, blend off, depth off | 36 ns | 48.8 us | 748 ns | 101.2 us | 15.4 us | 185.8 us | 163.6 us | 666.2 us |
| medium, blend off, depth on | 36 ns | 48.8 us | 747 ns | 109.9 us | 15.3 us | 223.3 us | 163.6 us | 666.1 us |
| medium, blend on, depth off | 36 ns | 48.6 us | 750 ns | 77.0 us | 15.3 us | 135.0 us | 163.7 us | 671.2 us |
| medium, blend on, depth on | 36 ns | 49.5 us | 750 ns | 86.4 us | 15.3 us | 165.0 us | 163.7 us | 672.6 us |
| heavy, blend off, depth off | 36 ns | 1.00 ms | 774 ns | 1.12 ms | 15.5 us | 1.71 ms | 164.6 us | 3.45 ms |
| heavy, blend off, depth on | 36 ns | 1.00 ms | 774 ns | 1.06 ms | 15.5 us | 1.71 ms | 164.6 us | 3.45 ms |
| heavy, blend on, depth off | 33 ns | 1.00 ms | 775 ns | 1.12 ms | 15.5 us | 1.71 ms | 164.6 us | 3.44 ms |
| heavy, blend on, depth on | 36 ns | 1.00 ms | 775 ns | 1.06 ms | 15.5 us | 1.71 ms | 164.5 us | 3.45 ms |
| **median** | 36 ns | 48.8 us | 750 ns | 93.8 us | 15.3 us | 175.4 us | 163.7 us | 668.8 us |

Median over every draw case: 65.6 us.

## Compound: a dispatch with its pipeline (GPU ns per dispatch)

| pipeline | 1 groups of 64 | 64 groups of 64 | 1024 groups of 64 | 16384 groups of 64 |
|---|---|---|---|---|
| trivial | 31 ns | 222 ns | 3011 ns | 46.5 us |
| medium | 32 ns | 287 ns | 3685 ns | 50.6 us |
| heavy | 187 ns | 7570 ns | 121.0 us | 1.94 ms |
| **median** | 32 ns | 287 ns | 3685 ns | 50.6 us |

Median over every dispatch case: 3348 ns.

## Pairs, merges and reorders

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| pair copy+copy | copy 64B; copy 64B (one call, two regions) |  | 265 ns (N=4096) | 264 ns..265 ns | -80 ns | 265 ns | 129 ns |
| pair barrier+copy | copy 256KiB; barrier transfer->transfer |  | 8113 ns (N=4096) | 8056 ns..8276 ns | 8560 ns | 8113 ns | 746 ns |
| pair clear+draw | pass(load) + draw | trivial | 21.3 us (N=4096) | 21.2 us..21.5 us | 36.1 us | 21.2 us | 1114 ns |
| pair barrier+copy | copy 4KiB; barrier transfer->transfer |  | 2616 ns (N=4096) | 2610 ns..3059 ns | 2620 ns | 2689 ns | 734 ns |
| pair barrier+barrier | copy 256KiB; one barrier with both (merged) |  | 8326 ns (N=4096) | 8272 ns..8491 ns | 8580 ns | 8319 ns | 781 ns |
| pair copy+copy | copy 4MiB; copy 4MiB (two calls, disjoint) |  | 193.7 us (N=1024) | 193.1 us..194.2 us | 244.2 us | 193.8 us | 1197 ns |
| reorder copies | copy A 4KiB; barrier; copy B 4KiB; barrier |  | 5965 ns (N=4096) | 5959 ns..5992 ns | 6360 ns | 5994 ns | 1575 ns |
| pair dispatch+barrier | dispatch 1 groups of 64; barrier compute->compute | medium | 1115 ns (N=4096) | 1104 ns..1325 ns | 1400 ns | 1114 ns | 302 ns |
| pair clear+draw | pass(load op clear), no draw | trivial | 26.5 us (N=4096) | 26.4 us..26.8 us | 23.8 us | 26.6 us | 3121 ns |
| pair copy+copy | copy 256KiB; copy 256KiB (one call, two regions) |  | 5769 ns (N=4096) | 5747 ns..6214 ns | 9520 ns | 5759 ns | 873 ns |
| pair copy+copy | copy 4KiB; copy 4KiB (two calls, disjoint) |  | 101 ns (N=4096) | 101 ns..101 ns | 440 ns | 103 ns | 985 ns |
| reorder copies | copy A 4MiB; copy B 4MiB; barrier |  | 193.9 us (N=1024) | 193.1 us..194.5 us | 194.6 us | 194.1 us | 1420 ns |
| reorder copies | copy A 256KiB; copy B 256KiB; barrier |  | 11.5 us (N=4096) | 11.5 us..11.7 us | 12.0 us | 11.3 us | 1258 ns |
| pair copy+copy | copy 256KiB; copy 256KiB (two calls, disjoint) |  | 5775 ns (N=4096) | 5745 ns..6244 ns | 7640 ns | 5775 ns | 966 ns |
| pair dispatch+barrier | dispatch 16 groups of 64; barrier compute->compute | medium | 1120 ns (N=4096) | 1118 ns..1308 ns | 1080 ns | 1155 ns | 300 ns |
| pair barrier+barrier | copy 64B; barrier t->t; barrier color->fragment (two calls) |  | 2643 ns (N=4096) | 2503 ns..2788 ns | 2400 ns | 2668 ns | 550 ns |
| pair barrier+barrier | copy 64B; one barrier with both (merged) |  | 2596 ns (N=4096) | 2415 ns..2811 ns | 2420 ns | 2640 ns | 472 ns |
| reorder copies | copy A 4KiB; copy B 4KiB; barrier |  | 3233 ns (N=4096) | 3227 ns..3236 ns | 3240 ns | 3233 ns | 1308 ns |
| reorder copies | copy A 4MiB; barrier; copy B 4MiB; barrier |  | 193.3 us (N=1024) | 192.5 us..194.1 us | 754.9 us | 193.5 us | 1661 ns |
| pair barrier+barrier | copy 256KiB; barrier t->t; barrier color->fragment (two calls) |  | 8327 ns (N=4096) | 8273 ns..8478 ns | 8720 ns | 8222 ns | 893 ns |
| pair clear+draw | pass(dontcare) + draw | trivial | 21.3 us (N=4096) | 21.2 us..21.5 us | 36.4 us | 18.4 us | 1124 ns |
| pair barrier+barrier | copy 4KiB; one barrier with both (merged) |  | 2873 ns (N=4096) | 2858 ns..3242 ns | 2880 ns | 2900 ns | 787 ns |
| pair clear+draw | pass(load op clear) + draw | trivial | 50.9 us (N=4096) | 50.6 us..51.2 us | 121.9 us | 51.0 us | 3911 ns |
| reorder copies | copy A 64B; copy B 64B; barrier |  | 2476 ns (N=4096) | 2346 ns..2579 ns | 2360 ns | 2521 ns | 501 ns |
| pair clear+draw | clear-image + barriers + pass(load) + draw | trivial | 51.7 us (N=4096) | 51.3 us..52.3 us | 65.2 us | 48.4 us | 5232 ns |
| pair copy+copy | copy 4MiB; copy 4MiB (one call, two regions) |  | 193.7 us (N=1024) | 193.1 us..194.4 us | 218.8 us | 193.8 us | 1092 ns |
| pair dispatch+barrier | dispatch 64 groups of 64; barrier compute->compute | medium | 1423 ns (N=4096) | 1420 ns..1467 ns | 1680 ns | 1421 ns | 306 ns |
| pair clear+draw | pass(load) + vkCmdClearAttachments + draw | trivial | 50.8 us (N=4096) | 50.6 us..51.2 us | 60.0 us | 49.4 us | 3913 ns |
| pair barrier+barrier | copy 4MiB; barrier t->t; barrier color->fragment (two calls) |  | 96.5 us (N=1024) | 96.3 us..97.2 us | 125.1 us | 96.5 us | 1099 ns |
| pair copy+copy | copy 64B; copy 64B (two calls, disjoint) |  | 265 ns (N=4096) | 257 ns..265 ns | -80 ns | 281 ns | 170 ns |
| pair dispatch+barrier | dispatch 1024 groups of 64; barrier compute->compute | medium | 7813 ns (N=4096) | 6359 ns..8275 ns | 8280 ns | 7513 ns | 322 ns |
| pair barrier+barrier | idle: barrier t->t; barrier color->fragment (two calls) |  | 0.4 ns (N=4096) | 0.4 ns..0.5 ns | 1560 ns | 0.1 ns | 244 ns |
| pair barrier+copy | copy 64B; barrier transfer->transfer |  | 2371 ns (N=4096) | 2221 ns..2498 ns | 2240 ns | 2420 ns | 420 ns |
| reorder copies | copy A 256KiB; barrier; copy B 256KiB; barrier |  | 16.2 us (N=4096) | 14.2 us..16.5 us | 16.6 us | 16.0 us | 1501 ns |
| pair barrier+copy | copy 4MiB; barrier transfer->transfer |  | 96.4 us (N=1024) | 96.2 us..97.1 us | 97.7 us | 96.3 us | 933 ns |
| pair barrier+barrier | copy 4MiB; one barrier with both (merged) |  | 96.6 us (N=1024) | 96.3 us..97.2 us | 97.7 us | 96.5 us | 968 ns |
| pair barrier+barrier | idle: one barrier with both (merged) |  | 0.5 ns (N=4096) | 0.5 ns..0.5 ns | 1920 ns | -0.0 ns | 151 ns |
| reorder copies | copy A 64B; barrier; copy B 64B; barrier |  | 4977 ns (N=4096) | 4934 ns..4998 ns | 4640 ns | 5022 ns | 829 ns |
| pair barrier+barrier | copy 4KiB; barrier t->t; barrier color->fragment (two calls) |  | 2815 ns (N=4096) | 2807 ns..2871 ns | 2800 ns | 2820 ns | 854 ns |
| pair copy+copy | copy 4KiB; copy 4KiB (one call, two regions) |  | 101 ns (N=4096) | 101 ns..101 ns | 440 ns | 103 ns | 870 ns |

## CPU time (no GPU timestamps)

| call | variant | n | median | p5..p95 |
|---|---|---|---|---|
| vkQueueSubmit | 1 command buffers empty | 1 | 22.8 us | 22.1 us..26.2 us |
| vkQueueSubmit | 2 command buffers empty | 2 | 25.7 us | 25.0 us..29.5 us |
| vkQueueSubmit | 4 command buffers empty | 4 | 32.2 us | 31.4 us..34.9 us |
| vkQueueSubmit | 8 command buffers empty | 8 | 45.2 us | 44.4 us..48.2 us |
| vkQueueSubmit | 16 command buffers empty | 16 | 74.5 us | 72.4 us..81.7 us |
| vkQueueSubmit | 32 command buffers empty | 32 | 132.8 us | 130.1 us..139.1 us |
| vkQueueSubmit | 64 command buffers empty | 64 | 259.9 us | 255.8 us..282.5 us |
| vkQueueSubmit | 1 command buffers fill64 | 1 | 23.2 us | 22.1 us..27.6 us |
| vkQueueSubmit | 2 command buffers fill64 | 2 | 25.9 us | 25.0 us..28.9 us |
| vkQueueSubmit | 4 command buffers fill64 | 4 | 32.1 us | 31.4 us..36.4 us |
| vkQueueSubmit | 8 command buffers fill64 | 8 | 45.7 us | 44.7 us..52.3 us |
| vkQueueSubmit | 16 command buffers fill64 | 16 | 74.4 us | 72.4 us..86.0 us |
| vkQueueSubmit | 32 command buffers fill64 | 32 | 133.7 us | 131.4 us..140.0 us |
| vkQueueSubmit | 64 command buffers fill64 | 64 | 260.6 us | 255.5 us..278.8 us |
| vkQueueSubmit2 | 1 command buffers empty | 1 | 22.4 us | 21.9 us..24.6 us |
| vkQueueSubmit2 | 2 command buffers empty | 2 | 25.4 us | 24.8 us..26.8 us |
| vkQueueSubmit2 | 4 command buffers empty | 4 | 32.0 us | 31.3 us..35.3 us |
| vkQueueSubmit2 | 8 command buffers empty | 8 | 46.0 us | 44.3 us..51.9 us |
| vkQueueSubmit2 | 16 command buffers empty | 16 | 75.7 us | 72.2 us..82.0 us |
| vkQueueSubmit2 | 32 command buffers empty | 32 | 132.8 us | 130.4 us..139.6 us |
| vkQueueSubmit2 | 64 command buffers empty | 64 | 261.4 us | 255.1 us..269.7 us |
| vkQueueSubmit2 | 1 command buffers fill64 | 1 | 22.6 us | 21.9 us..24.8 us |
| vkQueueSubmit2 | 2 command buffers fill64 | 2 | 25.3 us | 24.8 us..30.7 us |
| vkQueueSubmit2 | 4 command buffers fill64 | 4 | 34.1 us | 31.4 us..37.1 us |
| vkQueueSubmit2 | 8 command buffers fill64 | 8 | 45.8 us | 44.6 us..55.6 us |
| vkQueueSubmit2 | 16 command buffers fill64 | 16 | 76.1 us | 72.6 us..85.0 us |
| vkQueueSubmit2 | 32 command buffers fill64 | 32 | 132.2 us | 130.4 us..143.4 us |
| vkQueueSubmit2 | 64 command buffers fill64 | 64 | 257.8 us | 255.4 us..275.1 us |
| vkQueueSubmit2 | 1 command buffer empty, timeline signal | 1 | 23.0 us | 22.2 us..26.9 us |
| vkWaitForFences | signaled fence | 1 | 5190 ns | 5156 ns..5260 ns |
| vkGetFenceStatus | signaled fence | 1 | 2223 ns | 2213 ns..2266 ns |
| vkResetFences | unsignaled fence | 1 | 1838 ns | 1827 ns..1858 ns |
| vkGetSemaphoreCounterValue | timeline | 1 | 1936 ns | 1888 ns..1949 ns |
| vkWaitSemaphores | value reached | 1 | 4750 ns | 4475 ns..5065 ns |
| vkSignalSemaphore | host signal | 1 | 2308 ns | 2218 ns..2425 ns |
| vkWaitForFences | submit+wait round trip | 1 | 60.9 us | 59.2 us..67.6 us |
| vkWaitSemaphores | submit+wait round trip | 1 | 69.6 us | 66.2 us..79.2 us |
| vkQueueWaitIdle | submit+wait round trip | 1 | 69.2 us | 67.4 us..77.0 us |
