
## Sync

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdPipelineBarrier2 | image 1024 rgba8 color-attachment<->shader-read, sync2 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 720 ns | 0.0 ns | 173 ns |
| vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->transfer-src, sync1 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 720 ns | 0.0 ns | 165 ns |
| vkCmdPipelineBarrier | image 1024 rgba8 undefined->color-attachment (discard), sync1 |  | 729 ns (N=4096) | 728 ns..730 ns | 1320 ns | 729 ns | 708 ns |
| vkCmdPipelineBarrier2 | memory transfer->fragment, sync2 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 1000 ns | 0.0 ns | 93 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | reset, transfer->transfer, sync2 |  | 281 ns (N=4096) | 265 ns..291 ns | 280 ns | 278 ns | 30 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait, transfer->transfer, sync2 |  | 1430 ns (N=4096) | 1427 ns..1442 ns | 1680 ns | 1430 ns | 156 ns |
| vkCmdPipelineBarrier2 | 8 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.3 ns (N=4096) | 0.3 ns..0.3 ns | 1080 ns | 0.0 ns | 188 ns |
| vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->general, sync1 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 640 ns | 0.0 ns | 167 ns |
| vkCmdPipelineBarrier2 | 1 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 1080 ns | 0.0 ns | 85 ns |
| vkCmdPipelineBarrier | image 1024 d32 depth-attachment<->shader-read, sync1 |  | 0.2 ns (N=4096) | 0.1 ns..0.2 ns | 640 ns | 0.0 ns | 186 ns |
| vkCmdPipelineBarrier2 | image 1024 rgba8 undefined->color-attachment (discard), sync2 |  | 728 ns (N=4096) | 728 ns..732 ns | 840 ns | 729 ns | 661 ns |
| vkCmdSetEvent/vkCmdWaitEvents | set, transfer->transfer, sync1 |  | 266 ns (N=4096) | 266 ns..266 ns | 280 ns | 266 ns | 35 ns |
| vkCmdPipelineBarrier2 | 1 image barriers 1024 rgba8 color-attachment<->shader-read in one call, sync2 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 440 ns | 0.1 ns | 157 ns |
| vkCmdSetEvent/vkCmdWaitEvents | reset, transfer->transfer, sync1 |  | 268 ns (N=4096) | 265 ns..291 ns | 280 ns | 266 ns | 27 ns |
| vkCmdPipelineBarrier | memory color-attachment->fragment, sync1 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 1080 ns | 0.0 ns | 133 ns |
| vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->general, sync2 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 640 ns | 0.0 ns | 128 ns |
| vkCmdPipelineBarrier2 | 2 image barriers 1024 rgba8 color-attachment<->shader-read in one call, sync2 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 720 ns | 0.0 ns | 223 ns |
| vkCmdPipelineBarrier | buffer 256B transfer->transfer, sync1 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 800 ns | 0.1 ns | 128 ns |
| vkCmdPipelineBarrier2 | 4 image barriers 1024 rgba8 color-attachment<->shader-read in one call, sync2 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 720 ns | 0.0 ns | 354 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait+reset, transfer->transfer, sync2 |  | 1558 ns (N=4096) | 1551 ns..1563 ns | 3280 ns | 1558 ns | 181 ns |
| vkCmdPipelineBarrier | buffer 64MiB transfer->transfer, sync1 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 840 ns | 0.0 ns | 128 ns |
| vkCmdPipelineBarrier2 | 4 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 1080 ns | 0.0 ns | 122 ns |
| vkCmdPipelineBarrier | memory all->all, sync1 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 800 ns | 0.1 ns | 160 ns |
| vkCmdPipelineBarrier2 | image 1024 d32 depth-attachment<->shader-read, sync2 |  | 0.2 ns (N=4096) | 0.1 ns..0.2 ns | 640 ns | 0.0 ns | 146 ns |
| vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->transfer-src, sync2 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 720 ns | 0.0 ns | 129 ns |
| vkCmdPipelineBarrier2 | buffer 64MiB transfer->transfer, sync2 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 1120 ns | 0.0 ns | 95 ns |
| vkCmdPipelineBarrier | execution only all->all, sync1 |  | 0.2 ns (N=4096) | 0.1 ns..0.2 ns | 640 ns | 0.0 ns | 129 ns |
| vkCmdPipelineBarrier | memory compute->compute (same stage), sync1 |  | 0.1 ns (N=4096) | 0.1 ns..0.1 ns | 360 ns | 0.0 ns | 133 ns |
| vkCmdPipelineBarrier2 | 16 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 1080 ns | 0.0 ns | 299 ns |
| vkCmdPipelineBarrier2 | execution only all->all, sync2 |  | 0.1 ns (N=4096) | 0.1 ns..0.2 ns | 400 ns | 0.0 ns | 90 ns |
| vkCmdPipelineBarrier2 | memory compute->indirect+vertex-input, sync2 |  | 0.1 ns (N=4096) | 0.1 ns..0.1 ns | 440 ns | 0.0 ns | 94 ns |
| vkCmdPipelineBarrier2 | memory color-attachment->fragment, sync2 |  | 0.2 ns (N=4096) | 0.2 ns..0.3 ns | 800 ns | 0.1 ns | 91 ns |
| vkCmdPipelineBarrier2 | 2 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 800 ns | 0.1 ns | 96 ns |
| vkCmdPipelineBarrier | buffer 64MiB transfer->compute, sync1 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 720 ns | 0.1 ns | 131 ns |
| vkCmdPipelineBarrier2 | memory transfer->transfer (same stage), sync2 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 1080 ns | 0.0 ns | 91 ns |
| vkCmdPipelineBarrier | memory transfer->fragment, sync1 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 720 ns | 0.1 ns | 132 ns |
| vkCmdSetEvent/vkCmdWaitEvents | set+wait+reset, transfer->transfer, sync1 |  | 1558 ns (N=4096) | 1546 ns..1566 ns | 2800 ns | 1558 ns | 294 ns |
| vkCmdPipelineBarrier2 | buffer 256B transfer->transfer, sync2 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 1080 ns | 0.0 ns | 95 ns |
| vkCmdPipelineBarrier2 | memory compute->compute (same stage), sync2 |  | 0.1 ns (N=4096) | 0.1 ns..0.1 ns | 320 ns | 0.0 ns | 91 ns |
| vkCmdSetEvent/vkCmdWaitEvents | set+wait, transfer->transfer, sync1 |  | 1457 ns (N=4096) | 1444 ns..1462 ns | 1720 ns | 1461 ns | 270 ns |
| vkCmdPipelineBarrier | memory transfer->transfer (same stage), sync1 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 800 ns | 0.0 ns | 129 ns |
| vkCmdPipelineBarrier2 | buffer 64MiB transfer->compute, sync2 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 1000 ns | 0.0 ns | 94 ns |
| vkCmdPipelineBarrier | image 1024 rgba8 color-attachment<->shader-read, sync1 |  | 0.2 ns (N=4096) | 0.2 ns..0.2 ns | 680 ns | 0.0 ns | 212 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | set, transfer->transfer, sync2 |  | 276 ns (N=4096) | 265 ns..291 ns | 280 ns | 273 ns | 34 ns |
| vkCmdPipelineBarrier2 | memory all->all, sync2 |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 840 ns | 0.1 ns | 122 ns |
| vkCmdPipelineBarrier | memory compute->indirect+vertex-input, sync1 |  | 0.1 ns (N=4096) | 0.1 ns..0.1 ns | 280 ns | 0.0 ns | 130 ns |

## Copies

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdCopyBufferToImage | buffer->image rgba8 1024x1024 (4MiB), src host-visible |  | 83.1 us (N=1024) | 82.6 us..83.4 us | 192.9 us | 83.2 us | 1853 ns |
| vkCmdCopyBuffer | buffer->buffer 16KiB, src host-visible |  | 149 ns (N=4096) | 149 ns..149 ns | 1600 ns | 149 ns | 421 ns |
| vkCmdCopyBuffer | buffer->buffer 4MiB, src host-visible |  | 180.2 us (N=1024) | 180.1 us..180.3 us | 178.7 us | 180.2 us | 430 ns |
| vkCmdCopyBuffer | buffer->buffer 64B, src device-local |  | 149 ns (N=4096) | 149 ns..149 ns | 360 ns | 149 ns | 417 ns |
| vkCmdCopyBuffer | buffer->buffer 64B, src host-visible |  | 148 ns (N=4096) | 148 ns..149 ns | 1000 ns | 149 ns | 419 ns |
| vkCmdCopyBuffer | buffer->buffer 4MiB, src device-local |  | 6516 ns (N=4096) | 6506 ns..6529 ns | 8100 ns | 6520 ns | 421 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 256x256 (256KiB), src host-visible |  | 549 ns (N=4096) | 548 ns..551 ns | 13.9 us | 546 ns | 1849 ns |
| vkCmdCopyBuffer | buffer->buffer 256KiB, src host-visible |  | 264 ns (N=4096) | 264 ns..266 ns | 10.7 us | 262 ns | 417 ns |
| vkCmdCopyBuffer | buffer->buffer 16KiB, src device-local |  | 149 ns (N=4096) | 149 ns..149 ns | 360 ns | 149 ns | 421 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4096x4096 (64MiB), src device-local |  | 392.2 us (N=256) | 391.8 us..392.6 us | 681.8 us | 392.5 us | 1892 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 16x16 (1KiB), src device-local |  | 371 ns (N=4096) | 370 ns..371 ns | 3200 ns | 371 ns | 1858 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 16x16 (1KiB), src host-visible |  | 371 ns (N=4096) | 370 ns..371 ns | 3900 ns | 371 ns | 1838 ns |
| vkCmdCopyBuffer | buffer->buffer 256KiB, src device-local |  | 261 ns (N=4096) | 261 ns..262 ns | 440 ns | 278 ns | 418 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 1024x1024 (4MiB), src device-local |  | 5998 ns (N=4096) | 5986 ns..6012 ns | 17.6 us | 5999 ns | 1856 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4096x4096 (64MiB), src host-visible |  | 3.07 ms (N=64) | 3.06 ms..3.07 ms | 3.08 ms | 3.06 ms | 2126 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 64x64 (16KiB), src device-local |  | 372 ns (N=4096) | 371 ns..373 ns | 3240 ns | 372 ns | 1847 ns |
| vkCmdCopyBuffer | buffer->buffer 64MiB, src host-visible |  | 2.88 ms (N=64) | 2.88 ms..2.88 ms | 2.90 ms | 2.88 ms | 446 ns |
| vkCmdCopyBuffer | buffer->buffer 1KiB, src host-visible |  | 149 ns (N=4096) | 149 ns..149 ns | 1080 ns | 149 ns | 419 ns |
| vkCmdCopyBuffer | buffer->buffer 1KiB, src device-local |  | 149 ns (N=4096) | 148 ns..149 ns | 280 ns | 157 ns | 419 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4x4 (64B), src host-visible |  | 368 ns (N=4096) | 367 ns..368 ns | 3400 ns | 367 ns | 1849 ns |
| vkCmdCopyBuffer | buffer->buffer 64MiB, src device-local |  | 244.2 us (N=1024) | 244.1 us..244.4 us | 613.6 us | 244.0 us | 432 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 256x256 (256KiB), src device-local |  | 546 ns (N=4096) | 546 ns..547 ns | 2240 ns | 546 ns | 1854 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 64x64 (16KiB), src host-visible |  | 372 ns (N=4096) | 372 ns..373 ns | 4400 ns | 372 ns | 1849 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4x4 (64B), src device-local |  | 367 ns (N=4096) | 367 ns..368 ns | 2420 ns | 367 ns | 1855 ns |

## Clears and blits

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdClearColorImage | color rgba16f 1024x1024 |  | 8449 ns (N=4096) | 8349 ns..8483 ns | 14.8 us | 8376 ns | 1796 ns |
| vkCmdClearColorImage | color rgba8 256x256 |  | 340 ns (N=4096) | 340 ns..340 ns | 1280 ns | 340 ns | 1782 ns |
| vkCmdBlitImage | rgba8 1024->512 (scaled), nearest |  | 2677 ns (N=4096) | 2670 ns..2690 ns | 7700 ns | 2678 ns | 1961 ns |
| vkCmdBlitImage | rgba32f 1024->512 (scaled), linear |  | 10.9 us (N=4096) | 10.8 us..10.9 us | 32.8 us | 10.8 us | 1967 ns |
| vkCmdBlitImage | rgba8 1024->512 (scaled), linear |  | 2681 ns (N=4096) | 2672 ns..2693 ns | 7100 ns | 2681 ns | 1963 ns |
| vkCmdClearColorImage | color rgba8 4096x4096 |  | 72.0 us (N=1024) | 71.6 us..72.8 us | 110.0 us | 71.6 us | 1774 ns |
| vkCmdBlitImage | rgba8->rgba16f 1024->1024 (format conversion), linear |  | 9889 ns (N=4096) | 9856 ns..9910 ns | 16.7 us | 9883 ns | 1962 ns |
| vkCmdClearColorImage | color rgba8 1024x1024 |  | 4604 ns (N=4096) | 4516 ns..4675 ns | 5480 ns | 4684 ns | 1788 ns |
| vkCmdClearAttachments | depth d32, full 1024x1024, in pass |  | 1674 ns (N=4096) | 1673 ns..1674 ns | 2080 ns | 1673 ns | 785 ns |
| vkCmdClearDepthStencilImage | depth d32 1024x1024 |  | 219 ns (N=4096) | 219 ns..219 ns | 200 ns | 219 ns | 859 ns |
| vkCmdClearAttachments | color rgba8, full 1024x1024, in pass |  | 2053 ns (N=4096) | 2050 ns..2065 ns | 2800 ns | 2054 ns | 1561 ns |
| vkCmdClearColorImage | color rgba32f 1024x1024 |  | 17.5 us (N=4096) | 17.4 us..17.8 us | 33.4 us | 17.4 us | 1799 ns |
| vkCmdBlitImage | rgba32f 1024->1024 (unscaled), linear |  | 25.2 us (N=4096) | 25.2 us..25.3 us | 46.3 us | 25.2 us | 1980 ns |
| vkCmdBlitImage | rgba16f 1024->1024 (unscaled), linear |  | 12.8 us (N=4096) | 12.8 us..12.8 us | 28.5 us | 12.8 us | 1968 ns |
| vkCmdBlitImage | rgba16f 1024->512 (scaled), linear |  | 5236 ns (N=4096) | 5218 ns..5272 ns | 17.2 us | 5212 ns | 1959 ns |
| vkCmdClearAttachments | color rgba8, 64x64 rect, in pass |  | 238 ns (N=4096) | 238 ns..238 ns | 1840 ns | 238 ns | 915 ns |
| vkCmdBlitImage | rgba8 1024->1024 (unscaled), linear |  | 6270 ns (N=4096) | 6256 ns..6283 ns | 17.3 us | 6275 ns | 1964 ns |

## Binds and dynamic state (alone, and with a 3-vertex draw in one pixel)

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdBindDescriptorSets | 3 set(s), alternate two groups | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 31 ns |
| vkCmdBindDescriptorSets | compute, 1 set, alternate, +dispatch(1) | trivial | 22 ns (N=4096) | 14 ns..22 ns | 280 ns | 22 ns | 72 ns |
| vkCmdBindDescriptorSets | 4 set(s), alternate two groups, +draw(3, 1px) | trivial | 8.4 ns (N=4096) | 8.4 ns..8.4 ns | 1440 ns | 8.4 ns | 74 ns |
| vkCmdSetDepthCompareOp | alternate values, +draw(3, 1px) | trivial dynamic | 8.5 ns (N=4096) | 8.4 ns..8.5 ns | 1480 ns | 8.4 ns | 81 ns |
| vkCmdSetColorWriteMaskEXT | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 8.0 ns |
| vkCmdBindDescriptorSets | 2 set(s), alternate two groups, +draw(3, 1px) | trivial | 8.4 ns (N=4096) | 8.4 ns..8.4 ns | 1440 ns | 8.4 ns | 60 ns |
| vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) | trivial | 5.9 ns (N=4096) | 5.5 ns..7.1 ns | 920 ns | 6.1 ns | 23 ns |
| vkCmdPushConstants | 16 B | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 12 ns |
| vkCmdSetDepthBias | alternate values, +draw(3, 1px) | trivial dynamic | 145 ns (N=4096) | 145 ns..145 ns | 920 ns | 151 ns | 66 ns |
| vkCmdBindDescriptorSets | 3 set(s), alternate two groups, +draw(3, 1px) | trivial | 8.4 ns (N=4096) | 8.4 ns..8.5 ns | 1440 ns | 8.5 ns | 67 ns |
| vkCmdBindVertexBuffers | 1 binding, alternate buffers, +draw(3, 1px) | trivial | 6.2 ns (N=4096) | 5.5 ns..8.4 ns | 1080 ns | 6.4 ns | 42 ns |
| vkCmdSetDepthTestEnable | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 5.9 ns |
| vkCmdSetDepthWriteEnable | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 5.7 ns |
| vkCmdPushConstants | 4 B | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 12 ns |
| vkCmdSetScissor | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 11 ns |
| vkCmdSetColorBlendEnableEXT | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 7.4 ns |
| vkCmdBindVertexBuffers | 1 binding, alternate buffers | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 20 ns |
| vkCmdBindDescriptorSets | 4 set(s), alternate two groups | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 38 ns |
| vkCmdBindPipeline | graphics, switch state depth off<->on, +draw(3, 1px) | trivial | 448 ns (N=4096) | 448 ns..448 ns | 920 ns | 454 ns | 450 ns |
| vkCmdSetFrontFace | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 5.6 ns |
| vkCmdSetDepthCompareOp | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 5.7 ns |
| vkCmdPushConstants | 64 B | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 12 ns |
| vkCmdPushConstants | 128 B | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 19 ns |
| vkCmdBindPipeline | compute, switch trivial<->medium, +dispatch(1) | trivial|medium | 137 ns (N=4096) | 97 ns..146 ns | 280 ns | 147 ns | 102 ns |
| vkCmdSetDepthTestEnable | alternate values, +draw(3, 1px) | trivial dynamic | 145 ns (N=4096) | 145 ns..145 ns | 1440 ns | 144 ns | 88 ns |
| vkCmdBindPipeline | graphics, switch state blend off<->on | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 139 ns |
| vkCmdBindDescriptorSets | 1 set(s), alternate two groups | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 18 ns |
| vkCmdBindPipeline | graphics, switch state depth off<->on | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 136 ns |
| vkCmdSetBlendConstants | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 10 ns |
| vkCmdBindPipeline | graphics, same pipeline again, +draw(3, 1px) | trivial | 8.4 ns (N=4096) | 8.4 ns..8.5 ns | 1400 ns | 8.5 ns | 147 ns |
| vkCmdBindPipeline | compute, same pipeline again, +dispatch(1) | trivial | 20 ns (N=4096) | 20 ns..20 ns | 360 ns | 21 ns | 66 ns |
| vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate, +draw(3, 1px) | trivial | 8.4 ns (N=4096) | 8.4 ns..8.4 ns | 1080 ns | 8.4 ns | 45 ns |
| vkCmdPushConstants | 128 B, +draw(3, 1px) | trivial | 16 ns (N=4096) | 13 ns..20 ns | 920 ns | 17 ns | 69 ns |
| vkCmdSetViewport | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 18 ns |
| vkCmdBindPipeline | graphics, same pipeline again | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 62 ns |
| vkCmdSetCullMode | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 5.9 ns |
| vkCmdDispatch | 1 group, alone (the +dispatch baseline) | trivial | 9.9 ns (N=4096) | 7.7 ns..11 ns | 280 ns | 11 ns | 46 ns |
| vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 14 ns |
| vkCmdBindIndexBuffer | uint32, alternate offsets, +draw(3, 1px) | trivial | 7.2 ns (N=4096) | 6.0 ns..8.4 ns | 920 ns | 7.7 ns | 26 ns |
| vkCmdSetStencilReference | alternate values, +draw(3, 1px) | trivial dynamic | 8.4 ns (N=4096) | 7.7 ns..8.5 ns | 1460 ns | 8.4 ns | 25 ns |
| vkCmdBindPipeline | compute, switch trivial<->medium | trivial|medium | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 17 ns |
| vkCmdSetColorBlendEnableEXT | alternate values, +draw(3, 1px) | trivial dynamic | 151 ns (N=4096) | 151 ns..151 ns | 1000 ns | 150 ns | 233 ns |
| vkCmdSetColorWriteMaskEXT | alternate values, +draw(3, 1px) | trivial dynamic | 147 ns (N=4096) | 147 ns..147 ns | 1460 ns | 153 ns | 273 ns |
| vkCmdBindPipeline | graphics, switch state blend off<->on, +draw(3, 1px) | trivial | 478 ns (N=4096) | 477 ns..478 ns | 1440 ns | 477 ns | 504 ns |
| vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets, +draw(3, 1px) | trivial | 8.4 ns (N=4096) | 8.4 ns..8.5 ns | 1440 ns | 8.4 ns | 80 ns |
| vkCmdSetDepthWriteEnable | alternate values, +draw(3, 1px) | trivial dynamic | 7.9 ns (N=4096) | 5.5 ns..8.5 ns | 960 ns | 8.4 ns | 80 ns |
| vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 44 ns |
| vkCmdBindIndexBuffer | uint32, alternate offsets | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 6.0 ns |
| vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 9.5 ns |
| vkCmdPushConstants | 64 B, +draw(3, 1px) | trivial | 20 ns (N=4096) | 20 ns..20 ns | 1440 ns | 21 ns | 68 ns |
| vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) | trivial dynamic | 6.3 ns (N=4096) | 5.7 ns..7.9 ns | 920 ns | 6.6 ns | 21 ns |
| vkCmdBindDescriptorSets | 1 set(s), alternate two groups, +draw(3, 1px) | trivial | 6.8 ns (N=4096) | 5.5 ns..8.4 ns | 920 ns | 7.3 ns | 54 ns |
| vkCmdSetBlendConstants | alternate values, +draw(3, 1px) | trivial dynamic | 145 ns (N=4096) | 145 ns..145 ns | 1480 ns | 144 ns | 61 ns |
| vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets, +draw(3, 1px) | trivial | 8.4 ns (N=4096) | 8.4 ns..8.5 ns | 1440 ns | 8.4 ns | 54 ns |
| vkCmdSetDepthBias | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 12 ns |
| vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets, +draw(3, 1px) | trivial | 32 ns (N=4096) | 32 ns..32 ns | 1480 ns | 32 ns | 71 ns |
| vkCmdSetStencilReference | alternate values | trivial dynamic | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 5.8 ns |
| vkCmdPushConstants | 16 B, +draw(3, 1px) | trivial | 20 ns (N=4096) | 20 ns..20 ns | 1440 ns | 20 ns | 69 ns |
| vkCmdSetScissor | alternate values, +draw(3, 1px) | trivial dynamic | 145 ns (N=4096) | 145 ns..145 ns | 1480 ns | 144 ns | 73 ns |
| vkCmdBindDescriptorSets | compute, 1 set, alternate | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 18 ns |
| vkCmdSetViewport | alternate values, +draw(3, 1px) | trivial dynamic | 152 ns (N=4096) | 152 ns..152 ns | 1440 ns | 152 ns | 107 ns |
| vkCmdBindPipeline | compute, same pipeline again | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 8.8 ns |
| vkCmdBindPipeline | graphics, switch shaders trivial<->medium, +draw(3, 1px) | trivial|medium | 476 ns (N=4096) | 475 ns..476 ns | 920 ns | 476 ns | 455 ns |
| vkCmdBindPipeline | graphics, switch shaders trivial<->medium | trivial|medium | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 140 ns |
| vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 26 ns |
| vkCmdSetCullMode | alternate values, +draw(3, 1px) | trivial dynamic | 145 ns (N=4096) | 112 ns..145 ns | 960 ns | 144 ns | 80 ns |
| vkCmdSetFrontFace | alternate values, +draw(3, 1px) | trivial dynamic | 144 ns (N=4096) | 105 ns..145 ns | 920 ns | 144 ns | 78 ns |
| vkCmdBindDescriptorSets | 2 set(s), alternate two groups | trivial | 0.0 ns (N=4096) | -0.0 ns..0.0 ns | 0.0 ns | 0.0 ns | 24 ns |

## Rendering begin and end

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, dontcare/store, render pass object |  | 280 ns (N=4096) | 280 ns..280 ns | 400 ns | 280 ns | 731 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, clear/dontcare |  | 6810 ns (N=4096) | 6501 ns..6961 ns | 23.4 us | 7016 ns | 6402 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, clear/dontcare |  | 5346 ns (N=4096) | 5147 ns..5442 ns | 11.3 us | 5588 ns | 4937 ns |
| vkCmdBeginRendering+End | only depth d32 1024, load/store |  | 170 ns (N=4096) | 169 ns..170 ns | 320 ns | 170 ns | 204 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, clear/dontcare, render pass object |  | 6631 ns (N=4096) | 6342 ns..6911 ns | 23.4 us | 6824 ns | 6760 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, dontcare/store, render pass object |  | 110 ns (N=4096) | 110 ns..110 ns | 280 ns | 110 ns | 392 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, load/store |  | 110 ns (N=4096) | 110 ns..110 ns | 160 ns | 121 ns | 236 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, dontcare/dontcare |  | 166 ns (N=4096) | 166 ns..167 ns | 320 ns | 167 ns | 282 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, clear/dontcare |  | 2054 ns (N=4096) | 2049 ns..2066 ns | 2440 ns | 2055 ns | 1934 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, load/store, render pass object |  | 109 ns (N=4096) | 109 ns..109 ns | 200 ns | 110 ns | 389 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, load/dontcare |  | 280 ns (N=4096) | 280 ns..280 ns | 400 ns | 280 ns | 407 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, clear/store, render pass object |  | 6614 ns (N=4096) | 6302 ns..6895 ns | 8680 ns | 6802 ns | 6760 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, load/store |  | 280 ns (N=4096) | 279 ns..280 ns | 280 ns | 280 ns | 405 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, dontcare/store |  | 110 ns (N=4096) | 110 ns..110 ns | 200 ns | 110 ns | 233 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, load/dontcare, render pass object |  | 279 ns (N=4096) | 279 ns..280 ns | 400 ns | 279 ns | 730 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, load/store |  | 223 ns (N=4096) | 223 ns..223 ns | 240 ns | 238 ns | 329 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, clear/store |  | 7721 ns (N=4096) | 7495 ns..7875 ns | 27.2 us | 7921 ns | 6400 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, load/store, render pass object |  | 280 ns (N=4096) | 280 ns..280 ns | 240 ns | 280 ns | 730 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, load/dontcare, render pass object |  | 110 ns (N=4096) | 110 ns..110 ns | 200 ns | 110 ns | 393 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, dontcare/dontcare, render pass object |  | 280 ns (N=4096) | 280 ns..280 ns | 280 ns | 280 ns | 730 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, dontcare/store |  | 223 ns (N=4096) | 223 ns..224 ns | 240 ns | 237 ns | 328 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, load/store |  | 166 ns (N=4096) | 166 ns..167 ns | 320 ns | 166 ns | 286 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, load/dontcare |  | 166 ns (N=4096) | 166 ns..166 ns | 200 ns | 183 ns | 282 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, load/store |  | 215 ns (N=4096) | 215 ns..215 ns | 240 ns | 215 ns | 278 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, load/dontcare |  | 110 ns (N=4096) | 110 ns..110 ns | 280 ns | 110 ns | 236 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, clear/store |  | 5955 ns (N=4096) | 5171 ns..6050 ns | 6020 ns | 6281 ns | 4928 ns |
| vkCmdBeginRendering+End | only depth d32 1024, clear/store |  | 1767 ns (N=4096) | 1765 ns..1780 ns | 1920 ns | 1767 ns | 883 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, clear/store |  | 2053 ns (N=4096) | 2050 ns..2066 ns | 3520 ns | 2054 ns | 1939 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, dontcare/store |  | 280 ns (N=4096) | 280 ns..280 ns | 400 ns | 280 ns | 407 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, load/dontcare |  | 223 ns (N=4096) | 223 ns..224 ns | 360 ns | 223 ns | 327 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, clear/dontcare, render pass object |  | 2053 ns (N=4096) | 2050 ns..2065 ns | 3520 ns | 2054 ns | 2117 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, clear/dontcare |  | 3240 ns (N=4096) | 3230 ns..4267 ns | 4000 ns | 3240 ns | 3433 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth, clear/store, +draw(3, half the target) | trivial | 6589 ns (N=4096) | 6531 ns..6619 ns | 8000 ns | 6688 ns | 2993 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, dontcare/dontcare |  | 280 ns (N=4096) | 279 ns..280 ns | 400 ns | 280 ns | 406 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, dontcare/store |  | 166 ns (N=4096) | 166 ns..166 ns | 320 ns | 167 ns | 281 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, dontcare/dontcare, render pass object |  | 110 ns (N=4096) | 109 ns..110 ns | 200 ns | 110 ns | 392 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, dontcare/dontcare |  | 223 ns (N=4096) | 223 ns..223 ns | 360 ns | 223 ns | 328 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, clear/store |  | 3347 ns (N=4096) | 3128 ns..3925 ns | 4440 ns | 3428 ns | 3428 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, dontcare/dontcare |  | 110 ns (N=4096) | 110 ns..110 ns | 160 ns | 110 ns | 237 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, clear/store |  | 2477 ns (N=4096) | 2474 ns..2491 ns | 4720 ns | 2477 ns | 2569 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth, dontcare/store, +draw(3, half the target) | trivial | 1211 ns (N=4096) | 1210 ns..1220 ns | 2920 ns | 1206 ns | 631 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, clear/store, render pass object |  | 2052 ns (N=4096) | 2048 ns..2063 ns | 3000 ns | 2053 ns | 2124 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth, load/store, +draw(3, half the target) | trivial | 1250 ns (N=4096) | 1250 ns..1251 ns | 2960 ns | 1250 ns | 626 ns |

## Other draws and dispatches

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdDrawIndirect | drawCount 16, 3 vertices each, 1px | trivial, blend off, depth off | 236 ns (N=4096) | 235 ns..268 ns | 1120 ns | 227 ns | 28 ns |
| vkCmdDrawIndirect | drawCount 16, 3 vertices each, half the target | trivial, blend off, depth off | 19.1 us (N=4096) | 19.0 us..19.2 us | 25.1 us | 18.9 us | 30 ns |
| vkCmdDrawIndirect | drawCount 64, 3 vertices each, half the target | trivial, blend off, depth off | 76.0 us (N=1024) | 75.8 us..76.5 us | 126.5 us | 75.5 us | 32 ns |
| vkCmdDrawIndexed | 3 vertices, 1px | trivial, blend off, depth off | 12 ns (N=4096) | 12 ns..12 ns | 1460 ns | 12 ns | 23 ns |
| vkCmdDrawIndexedIndirect | drawCount 16, 3 vertices each, 1px | trivial, blend off, depth off | 257 ns (N=4096) | 257 ns..313 ns | 1840 ns | 245 ns | 27 ns |
| vkCmdDrawIndexedIndirect | drawCount 4, 3 vertices each, 1px | trivial, blend off, depth off | 121 ns (N=4096) | 104 ns..229 ns | 1000 ns | 127 ns | 27 ns |
| vkCmdDrawIndirect | drawCount 4, 3 vertices each, 1px | trivial, blend off, depth off | 266 ns (N=4096) | 265 ns..286 ns | 1580 ns | 268 ns | 28 ns |
| vkCmdDrawIndexedIndirect | drawCount 16, 3 vertices each, half the target | trivial, blend off, depth off | 19.1 us (N=4096) | 19.0 us..19.5 us | 33.2 us | 19.0 us | 27 ns |
| vkCmdDispatchIndirect | 64 groups of 64 | trivial | 71 ns (N=4096) | 71 ns..71 ns | 360 ns | 71 ns | 35 ns |
| vkCmdDrawIndirect | drawCount 1, 3 vertices each, 1px | trivial, blend off, depth off | 185 ns (N=4096) | 184 ns..185 ns | 920 ns | 187 ns | 26 ns |
| vkCmdDrawIndexedIndirect | drawCount 64, 3 vertices each, half the target | trivial, blend off, depth off | 75.4 us (N=1024) | 75.4 us..76.2 us | 125.8 us | 75.4 us | 30 ns |
| vkCmdDrawIndexed | 98304 vertices, half the target | trivial, blend off, depth off | 14.6 us (N=4096) | 14.3 us..15.0 us | 20.7 us | 14.4 us | 24 ns |
| vkCmdDrawIndirect | drawCount 1, 3 vertices each, half the target | trivial, blend off, depth off | 1200 ns (N=4096) | 1196 ns..1234 ns | 2760 ns | 1197 ns | 27 ns |
| vkCmdDrawIndexedIndirect | drawCount 1, 3 vertices each, half the target | trivial, blend off, depth off | 1247 ns (N=4096) | 1246 ns..1249 ns | 4120 ns | 1248 ns | 25 ns |
| vkCmdDrawIndexedIndirect | drawCount 64, 3 vertices each, 1px | trivial, blend off, depth off | 650 ns (N=4096) | 646 ns..654 ns | 1480 ns | 646 ns | 27 ns |
| vkCmdDrawIndexedIndirect | drawCount 4, 3 vertices each, half the target | trivial, blend off, depth off | 5001 ns (N=4096) | 4947 ns..5024 ns | 10.0 us | 4994 ns | 27 ns |
| vkCmdDrawIndirect | drawCount 64, 3 vertices each, 1px | trivial, blend off, depth off | 600 ns (N=4096) | 600 ns..600 ns | 2200 ns | 496 ns | 28 ns |
| vkCmdDrawIndexedIndirect | drawCount 1, 3 vertices each, 1px | trivial, blend off, depth off | 83 ns (N=4096) | 77 ns..90 ns | 920 ns | 88 ns | 25 ns |
| vkCmdDrawIndirect | drawCount 4, 3 vertices each, half the target | trivial, blend off, depth off | 4770 ns (N=4096) | 4753 ns..4772 ns | 6400 ns | 4767 ns | 29 ns |

## Compound: a draw with the pipeline it runs (GPU ns per draw, at the largest N)

| pipeline | 3 vertices, 1px (vertex-bound) | 3 vertices, half the 1024x1024 target | 3072 vertices, 1px (vertex-bound) | 3072 vertices, half the 1024x1024 target | 98304 vertices, 1px (vertex-bound) | 98304 vertices, half the 1024x1024 target | 1048575 vertices, 1px (vertex-bound) | 1048575 vertices, half the 1024x1024 target |
|---|---|---|---|---|---|---|---|---|
| trivial, blend off, depth off | 8.4 ns | 1219 ns | 103 ns | 2861 ns | 3164 ns | 14.6 us | 33.1 us | 50.4 us |
| trivial, blend off, depth on | 6.0 ns | 1921 ns | 160 ns | 2992 ns | 3282 ns | 14.4 us | 33.1 us | 50.5 us |
| trivial, blend on, depth off | 5.5 ns | 4282 ns | 103 ns | 5333 ns | 3130 ns | 14.3 us | 33.1 us | 50.4 us |
| trivial, blend on, depth on | 5.4 ns | 4425 ns | 98 ns | 5368 ns | 3246 ns | 14.4 us | 33.1 us | 50.7 us |
| medium, blend off, depth off | 8.4 ns | 4019 ns | 160 ns | 4748 ns | 3224 ns | 9281 ns | 33.1 us | 50.8 us |
| medium, blend off, depth on | 8.4 ns | 4044 ns | 102 ns | 4743 ns | 3204 ns | 11.7 us | 33.1 us | 52.1 us |
| medium, blend on, depth off | 8.4 ns | 4524 ns | 98 ns | 5146 ns | 3163 ns | 9136 ns | 33.1 us | 50.7 us |
| medium, blend on, depth on | 8.4 ns | 4542 ns | 160 ns | 5169 ns | 3130 ns | 9908 ns | 33.1 us | 51.1 us |
| heavy, blend off, depth off | 8.5 ns | 66.4 us | 103 ns | 73.0 us | 3186 ns | 112.1 us | 33.1 us | 218.7 us |
| heavy, blend off, depth on | 8.4 ns | 65.9 us | 161 ns | 73.3 us | 3152 ns | 112.3 us | 33.1 us | 218.5 us |
| heavy, blend on, depth off | 5.4 ns | 67.2 us | 104 ns | 72.3 us | 3163 ns | 110.6 us | 33.1 us | 216.2 us |
| heavy, blend on, depth on | 8.5 ns | 65.3 us | 161 ns | 72.4 us | 3224 ns | 110.8 us | 33.1 us | 216.7 us |
| **median** | 8.4 ns | 4475 ns | 104 ns | 5251 ns | 3175 ns | 14.4 us | 33.1 us | 50.9 us |

Median over every draw case: 4947 ns.

## Compound: a dispatch with its pipeline (GPU ns per dispatch)

| pipeline | 1 groups of 64 | 64 groups of 64 | 1024 groups of 64 | 16384 groups of 64 |
|---|---|---|---|---|
| trivial | 11 ns | 71 ns | 527 ns | 8521 ns |
| medium | 11 ns | 72 ns | 555 ns | 8505 ns |
| heavy | 13 ns | 518 ns | 7393 ns | 119.9 us |
| **median** | 11 ns | 72 ns | 555 ns | 8521 ns |

Median over every dispatch case: 523 ns.

## Pairs, merges and reorders

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| pair copy+copy | copy 64B; copy 64B (one call, two regions) |  | 272 ns (N=4096) | 272 ns..272 ns | 680 ns | 272 ns | 495 ns |
| pair barrier+copy | copy 256KiB; barrier transfer->transfer |  | 1313 ns (N=4096) | 1286 ns..1321 ns | 1460 ns | 1431 ns | 594 ns |
| pair clear+draw | pass(load) + draw | trivial | 1247 ns (N=4096) | 1247 ns..1250 ns | 4020 ns | 1247 ns | 636 ns |
| pair barrier+copy | copy 4KiB; barrier transfer->transfer |  | 1074 ns (N=4096) | 1072 ns..1075 ns | 1140 ns | 1071 ns | 595 ns |
| pair barrier+barrier | copy 256KiB; one barrier with both (merged) |  | 1318 ns (N=4096) | 1316 ns..1326 ns | 1460 ns | 1318 ns | 613 ns |
| pair copy+copy | copy 4MiB; copy 4MiB (two calls, disjoint) |  | 13.0 us (N=4096) | 13.0 us..13.0 us | 21.2 us | 13.0 us | 879 ns |
| reorder copies | copy A 4KiB; barrier; copy B 4KiB; barrier |  | 2178 ns (N=4096) | 2177 ns..2179 ns | 2640 ns | 2171 ns | 1236 ns |
| pair dispatch+barrier | dispatch 1 groups of 64; barrier compute->compute | medium | 849 ns (N=4096) | 848 ns..857 ns | 1320 ns | 780 ns | 181 ns |
| pair clear+draw | pass(load op clear), no draw | trivial | 2052 ns (N=4096) | 2049 ns..2063 ns | 3600 ns | 2052 ns | 1984 ns |
| pair copy+copy | copy 256KiB; copy 256KiB (one call, two regions) |  | 525 ns (N=4096) | 523 ns..527 ns | 920 ns | 525 ns | 793 ns |
| pair copy+copy | copy 4KiB; copy 4KiB (two calls, disjoint) |  | 322 ns (N=4096) | 321 ns..323 ns | 360 ns | 323 ns | 874 ns |
| reorder copies | copy A 4MiB; copy B 4MiB; barrier |  | 13.3 us (N=4096) | 13.2 us..13.3 us | 24.2 us | 13.3 us | 1121 ns |
| reorder copies | copy A 256KiB; copy B 256KiB; barrier |  | 1932 ns (N=4096) | 1928 ns..1936 ns | 2160 ns | 1932 ns | 1110 ns |
| pair copy+copy | copy 256KiB; copy 256KiB (two calls, disjoint) |  | 524 ns (N=4096) | 522 ns..526 ns | 920 ns | 524 ns | 872 ns |
| pair dispatch+barrier | dispatch 16 groups of 64; barrier compute->compute | medium | 643 ns (N=4096) | 630 ns..645 ns | 1000 ns | 598 ns | 179 ns |
| pair barrier+barrier | copy 64B; barrier t->t; barrier color->fragment (two calls) |  | 1075 ns (N=4096) | 1073 ns..1078 ns | 1080 ns | 1074 ns | 692 ns |
| pair barrier+barrier | copy 64B; one barrier with both (merged) |  | 1076 ns (N=4096) | 1075 ns..1085 ns | 1480 ns | 1076 ns | 613 ns |
| reorder copies | copy A 4KiB; copy B 4KiB; barrier |  | 1246 ns (N=4096) | 1246 ns..1247 ns | 1520 ns | 1247 ns | 1104 ns |
| reorder copies | copy A 4MiB; barrier; copy B 4MiB; barrier |  | 14.4 us (N=4096) | 14.3 us..14.4 us | 29.8 us | 14.3 us | 1249 ns |
| pair barrier+barrier | copy 256KiB; barrier t->t; barrier color->fragment (two calls) |  | 1319 ns (N=4096) | 1316 ns..1326 ns | 1560 ns | 1320 ns | 692 ns |
| pair clear+draw | pass(dontcare) + draw | trivial | 1204 ns (N=4096) | 1200 ns..1209 ns | 4360 ns | 1206 ns | 634 ns |
| pair barrier+barrier | copy 4KiB; one barrier with both (merged) |  | 1075 ns (N=4096) | 1074 ns..1076 ns | 1520 ns | 1071 ns | 613 ns |
| pair clear+draw | pass(load op clear) + draw | trivial | 5178 ns (N=4096) | 5147 ns..5258 ns | 4640 ns | 5279 ns | 2413 ns |
| reorder copies | copy A 64B; copy B 64B; barrier |  | 1427 ns (N=4096) | 1426 ns..1441 ns | 1800 ns | 1426 ns | 719 ns |
| pair clear+draw | clear-image + barriers + pass(load) + draw | trivial | 5326 ns (N=4096) | 5322 ns..5339 ns | 5440 ns | 5325 ns | 3087 ns |
| pair copy+copy | copy 4MiB; copy 4MiB (one call, two regions) |  | 13.0 us (N=4096) | 13.0 us..13.0 us | 21.1 us | 13.0 us | 797 ns |
| pair dispatch+barrier | dispatch 64 groups of 64; barrier compute->compute | medium | 670 ns (N=4096) | 667 ns..671 ns | 1400 ns | 586 ns | 179 ns |
| pair clear+draw | pass(load) + vkCmdClearAttachments + draw | trivial | 5152 ns (N=4096) | 5004 ns..5260 ns | 6720 ns | 5242 ns | 2409 ns |
| pair barrier+barrier | copy 4MiB; barrier t->t; barrier color->fragment (two calls) |  | 7205 ns (N=4096) | 7186 ns..7223 ns | 17.4 us | 7203 ns | 698 ns |
| pair copy+copy | copy 64B; copy 64B (two calls, disjoint) |  | 272 ns (N=4096) | 272 ns..272 ns | 480 ns | 272 ns | 515 ns |
| pair dispatch+barrier | dispatch 1024 groups of 64; barrier compute->compute | medium | 1135 ns (N=4096) | 1135 ns..1135 ns | 2000 ns | 1135 ns | 182 ns |
| pair barrier+barrier | idle: barrier t->t; barrier color->fragment (two calls) |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 800 ns | 0.1 ns | 187 ns |
| pair barrier+copy | copy 64B; barrier transfer->transfer |  | 1070 ns (N=4096) | 1068 ns..1074 ns | 1440 ns | 1071 ns | 599 ns |
| reorder copies | copy A 256KiB; barrier; copy B 256KiB; barrier |  | 2631 ns (N=4096) | 2623 ns..2635 ns | 2840 ns | 2634 ns | 1239 ns |
| pair barrier+copy | copy 4MiB; barrier transfer->transfer |  | 7211 ns (N=4096) | 7190 ns..7230 ns | 18.1 us | 7211 ns | 602 ns |
| pair barrier+barrier | copy 4MiB; one barrier with both (merged) |  | 7188 ns (N=4096) | 7174 ns..7213 ns | 17.3 us | 7192 ns | 616 ns |
| pair barrier+barrier | idle: one barrier with both (merged) |  | 0.3 ns (N=4096) | 0.2 ns..0.3 ns | 1080 ns | 0.0 ns | 116 ns |
| reorder copies | copy A 64B; barrier; copy B 64B; barrier |  | 1808 ns (N=4096) | 1802 ns..1820 ns | 2840 ns | 1808 ns | 847 ns |
| pair barrier+barrier | copy 4KiB; barrier t->t; barrier color->fragment (two calls) |  | 1075 ns (N=4096) | 1074 ns..1076 ns | 1280 ns | 1070 ns | 691 ns |
| pair copy+copy | copy 4KiB; copy 4KiB (one call, two regions) |  | 185 ns (N=4096) | 185 ns..185 ns | 360 ns | 185 ns | 788 ns |

## CPU time (no GPU timestamps)

| call | variant | n | median | p5..p95 |
|---|---|---|---|---|
| vkQueueSubmit | 1 command buffers empty | 1 | 11.6 us | 11.5 us..12.0 us |
| vkQueueSubmit | 2 command buffers empty | 2 | 12.3 us | 12.1 us..12.6 us |
| vkQueueSubmit | 4 command buffers empty | 4 | 12.8 us | 12.5 us..14.1 us |
| vkQueueSubmit | 8 command buffers empty | 8 | 15.2 us | 15.0 us..16.2 us |
| vkQueueSubmit | 16 command buffers empty | 16 | 20.6 us | 20.2 us..22.2 us |
| vkQueueSubmit | 32 command buffers empty | 32 | 31.5 us | 31.1 us..33.1 us |
| vkQueueSubmit | 64 command buffers empty | 64 | 56.8 us | 55.4 us..58.7 us |
| vkQueueSubmit | 1 command buffers fill64 | 1 | 11.8 us | 11.2 us..12.5 us |
| vkQueueSubmit | 2 command buffers fill64 | 2 | 12.6 us | 12.0 us..13.1 us |
| vkQueueSubmit | 4 command buffers fill64 | 4 | 13.2 us | 13.1 us..13.9 us |
| vkQueueSubmit | 8 command buffers fill64 | 8 | 15.9 us | 15.7 us..17.4 us |
| vkQueueSubmit | 16 command buffers fill64 | 16 | 21.2 us | 20.9 us..22.2 us |
| vkQueueSubmit | 32 command buffers fill64 | 32 | 32.4 us | 31.9 us..33.4 us |
| vkQueueSubmit | 64 command buffers fill64 | 64 | 56.8 us | 56.2 us..58.8 us |
| vkQueueSubmit2 | 1 command buffers empty | 1 | 10.6 us | 10.5 us..11.1 us |
| vkQueueSubmit2 | 2 command buffers empty | 2 | 11.5 us | 11.3 us..12.3 us |
| vkQueueSubmit2 | 4 command buffers empty | 4 | 13.4 us | 12.5 us..14.2 us |
| vkQueueSubmit2 | 8 command buffers empty | 8 | 15.3 us | 15.0 us..16.3 us |
| vkQueueSubmit2 | 16 command buffers empty | 16 | 20.3 us | 20.1 us..21.6 us |
| vkQueueSubmit2 | 32 command buffers empty | 32 | 32.2 us | 31.5 us..33.9 us |
| vkQueueSubmit2 | 64 command buffers empty | 64 | 56.2 us | 55.4 us..57.8 us |
| vkQueueSubmit2 | 1 command buffers fill64 | 1 | 12.2 us | 12.0 us..12.7 us |
| vkQueueSubmit2 | 2 command buffers fill64 | 2 | 12.9 us | 12.7 us..13.5 us |
| vkQueueSubmit2 | 4 command buffers fill64 | 4 | 14.1 us | 13.9 us..14.8 us |
| vkQueueSubmit2 | 8 command buffers fill64 | 8 | 16.8 us | 16.5 us..17.4 us |
| vkQueueSubmit2 | 16 command buffers fill64 | 16 | 21.9 us | 21.7 us..23.2 us |
| vkQueueSubmit2 | 32 command buffers fill64 | 32 | 33.1 us | 32.7 us..34.8 us |
| vkQueueSubmit2 | 64 command buffers fill64 | 64 | 57.4 us | 56.7 us..59.6 us |
| vkQueueSubmit2 | 1 command buffer empty, timeline signal | 1 | 12.0 us | 11.8 us..12.5 us |
| vkWaitForFences | signaled fence | 1 | 1243 ns | 1236 ns..1270 ns |
| vkGetFenceStatus | signaled fence | 1 | 1177 ns | 1169 ns..1190 ns |
| vkResetFences | unsignaled fence | 1 | 951 ns | 943 ns..966 ns |
| vkGetSemaphoreCounterValue | timeline | 1 | 1028 ns | 1022 ns..1033 ns |
| vkWaitSemaphores | value reached | 1 | 1314 ns | 1301 ns..1328 ns |
| vkSignalSemaphore | host signal | 1 | 1533 ns | 1503 ns..1822 ns |
| vkWaitForFences | submit+wait round trip | 1 | 36.6 us | 36.3 us..40.7 us |
| vkWaitSemaphores | submit+wait round trip | 1 | 38.1 us | 37.9 us..40.5 us |
| vkQueueWaitIdle | submit+wait round trip | 1 | 37.0 us | 36.9 us..37.4 us |
