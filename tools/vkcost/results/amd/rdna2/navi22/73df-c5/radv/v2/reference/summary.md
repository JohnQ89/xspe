
## Sync

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdPipelineBarrier2 | image 1024 rgba8 color-attachment<->shader-read, sync2 |  | 0.3 ns (N=4096) | 0.3 ns..0.9 ns | 1080 ns | 0.1 ns | 84 ns |
| vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->transfer-src, sync1 |  | 0.3 ns (N=4096) | 0.2 ns..0.4 ns | 600 ns | 0.1 ns | 79 ns |
| vkCmdPipelineBarrier | image 1024 rgba8 undefined->color-attachment (discard), sync1 |  | 1125 ns (N=4096) | 1019 ns..1186 ns | 4680 ns | 994 ns | 384 ns |
| vkCmdPipelineBarrier2 | memory transfer->fragment, sync2 |  | 0.5 ns (N=4096) | 0.4 ns..0.6 ns | 1440 ns | 0.1 ns | 49 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | reset, transfer->transfer, sync2 |  | 566 ns (N=4096) | 565 ns..581 ns | 480 ns | 560 ns | 23 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait, transfer->transfer, sync2 |  | 1949 ns (N=4096) | 1949 ns..1957 ns | 2080 ns | 1949 ns | 104 ns |
| vkCmdPipelineBarrier2 | 8 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.9 ns (N=4096) | 0.9 ns..0.9 ns | 1520 ns | 0.0 ns | 135 ns |
| vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->general, sync1 |  | 0.5 ns (N=4096) | 0.3 ns..0.6 ns | 720 ns | 0.0 ns | 79 ns |
| vkCmdPipelineBarrier2 | 1 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.3 ns (N=4096) | 0.3 ns..0.4 ns | 1040 ns | 0.1 ns | 47 ns |
| vkCmdPipelineBarrier | image 1024 d32 depth-attachment<->shader-read, sync1 |  | 0.9 ns (N=4096) | 0.9 ns..0.9 ns | 1280 ns | 0.1 ns | 83 ns |
| vkCmdPipelineBarrier2 | image 1024 rgba8 undefined->color-attachment (discard), sync2 |  | 1223 ns (N=4096) | 1096 ns..1300 ns | 2440 ns | 1237 ns | 382 ns |
| vkCmdSetEvent/vkCmdWaitEvents | set, transfer->transfer, sync1 |  | 566 ns (N=4096) | 565 ns..580 ns | 480 ns | 565 ns | 28 ns |
| vkCmdPipelineBarrier2 | 1 image barriers 1024 rgba8 color-attachment<->shader-read in one call, sync2 |  | 0.9 ns (N=4096) | 0.6 ns..0.9 ns | 1220 ns | 0.1 ns | 82 ns |
| vkCmdSetEvent/vkCmdWaitEvents | reset, transfer->transfer, sync1 |  | 566 ns (N=4096) | 565 ns..580 ns | 640 ns | 554 ns | 23 ns |
| vkCmdPipelineBarrier | memory color-attachment->fragment, sync1 |  | 1.0 ns (N=4096) | 0.6 ns..1.0 ns | 1720 ns | 0.0 ns | 59 ns |
| vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->general, sync2 |  | 0.5 ns (N=4096) | 0.2 ns..0.6 ns | 600 ns | 0.0 ns | 66 ns |
| vkCmdPipelineBarrier2 | 2 image barriers 1024 rgba8 color-attachment<->shader-read in one call, sync2 |  | 0.9 ns (N=4096) | 0.9 ns..0.9 ns | 3600 ns | 0.0 ns | 133 ns |
| vkCmdPipelineBarrier | buffer 256B transfer->transfer, sync1 |  | 0.9 ns (N=4096) | 0.9 ns..0.9 ns | 2040 ns | 0.0 ns | 59 ns |
| vkCmdPipelineBarrier2 | 4 image barriers 1024 rgba8 color-attachment<->shader-read in one call, sync2 |  | 0.9 ns (N=4096) | 0.3 ns..0.9 ns | 1000 ns | 0.6 ns | 235 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait+reset, transfer->transfer, sync2 |  | 2301 ns (N=4096) | 2284 ns..2321 ns | 8880 ns | 2296 ns | 124 ns |
| vkCmdPipelineBarrier | buffer 64MiB transfer->transfer, sync1 |  | 0.8 ns (N=4096) | 0.6 ns..0.9 ns | 1440 ns | 0.0 ns | 59 ns |
| vkCmdPipelineBarrier2 | 4 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.9 ns (N=4096) | 0.9 ns..0.9 ns | 3600 ns | 0.0 ns | 85 ns |
| vkCmdPipelineBarrier | memory all->all, sync1 |  | 0.3 ns (N=4096) | 0.3 ns..0.4 ns | 1160 ns | 0.1 ns | 81 ns |
| vkCmdPipelineBarrier2 | image 1024 d32 depth-attachment<->shader-read, sync2 |  | 0.4 ns (N=4096) | 0.3 ns..0.9 ns | 1280 ns | 0.1 ns | 70 ns |
| vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->transfer-src, sync2 |  | 0.6 ns (N=4096) | 0.3 ns..0.6 ns | 760 ns | 0.0 ns | 66 ns |
| vkCmdPipelineBarrier2 | buffer 64MiB transfer->transfer, sync2 |  | 0.6 ns (N=4096) | 0.5 ns..0.8 ns | 1760 ns | 0.1 ns | 48 ns |
| vkCmdPipelineBarrier | execution only all->all, sync1 |  | 0.1 ns (N=4096) | 0.1 ns..0.1 ns | 220 ns | 0.0 ns | 59 ns |
| vkCmdPipelineBarrier | memory compute->compute (same stage), sync1 |  | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -200 ns | - | 59 ns |
| vkCmdPipelineBarrier2 | 16 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.9 ns (N=4096) | 0.7 ns..0.9 ns | 1320 ns | 0.5 ns | 241 ns |
| vkCmdPipelineBarrier2 | execution only all->all, sync2 |  | 0.0 ns (N=4096) | 0.0 ns..0.0 ns | 40 ns | 0.0 ns | 48 ns |
| vkCmdPipelineBarrier2 | memory compute->indirect+vertex-input, sync2 |  | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 47 ns |
| vkCmdPipelineBarrier2 | memory color-attachment->fragment, sync2 |  | 0.5 ns (N=4096) | 0.3 ns..0.7 ns | 1160 ns | 0.0 ns | 47 ns |
| vkCmdPipelineBarrier2 | 2 buffer barriers 256B transfer->transfer in one call, sync2 |  | 0.4 ns (N=4096) | 0.3 ns..0.6 ns | 1080 ns | 0.0 ns | 59 ns |
| vkCmdPipelineBarrier | buffer 64MiB transfer->compute, sync1 |  | 1.0 ns (N=4096) | 1.0 ns..1.0 ns | 2560 ns | 0.0 ns | 59 ns |
| vkCmdPipelineBarrier2 | memory transfer->transfer (same stage), sync2 |  | 0.3 ns (N=4096) | 0.3 ns..0.3 ns | 1080 ns | 0.0 ns | 48 ns |
| vkCmdPipelineBarrier | memory transfer->fragment, sync1 |  | 0.4 ns (N=4096) | 0.3 ns..0.4 ns | 1160 ns | 0.0 ns | 60 ns |
| vkCmdSetEvent/vkCmdWaitEvents | set+wait+reset, transfer->transfer, sync1 |  | 2303 ns (N=4096) | 2283 ns..2321 ns | 3520 ns | 2303 ns | 189 ns |
| vkCmdPipelineBarrier2 | buffer 256B transfer->transfer, sync2 |  | 0.3 ns (N=4096) | 0.3 ns..0.3 ns | 1080 ns | 0.0 ns | 48 ns |
| vkCmdPipelineBarrier2 | memory compute->compute (same stage), sync2 |  | -0.1 ns (N=4096) | -0.1 ns..-0.0 ns | -160 ns | - | 47 ns |
| vkCmdSetEvent/vkCmdWaitEvents | set+wait, transfer->transfer, sync1 |  | 1949 ns (N=4096) | 1949 ns..1957 ns | 2040 ns | 1949 ns | 168 ns |
| vkCmdPipelineBarrier | memory transfer->transfer (same stage), sync1 |  | 0.9 ns (N=4096) | 0.9 ns..0.9 ns | 1120 ns | 0.0 ns | 60 ns |
| vkCmdPipelineBarrier2 | buffer 64MiB transfer->compute, sync2 |  | 1.0 ns (N=4096) | 1.0 ns..1.0 ns | 3020 ns | 0.0 ns | 49 ns |
| vkCmdPipelineBarrier | image 1024 rgba8 color-attachment<->shader-read, sync1 |  | 0.8 ns (N=4096) | 0.5 ns..0.9 ns | 1280 ns | 0.1 ns | 97 ns |
| vkCmdSetEvent2/vkCmdWaitEvents2 | set, transfer->transfer, sync2 |  | 565 ns (N=4096) | 565 ns..571 ns | 520 ns | 561 ns | 26 ns |
| vkCmdPipelineBarrier2 | memory all->all, sync2 |  | 0.9 ns (N=4096) | 0.4 ns..1.0 ns | 1280 ns | 0.0 ns | 70 ns |
| vkCmdPipelineBarrier | memory compute->indirect+vertex-input, sync1 |  | -0.0 ns (N=4096) | -0.1 ns..-0.0 ns | -280 ns | - | 58 ns |

## Copies

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdCopyBufferToImage | buffer->image rgba8 1024x1024 (4MiB), src host-visible |  | 156.4 us (N=1024) | 156.4 us..156.5 us | 168.4 us | 156.4 us | 1783 ns |
| vkCmdCopyBuffer | buffer->buffer 16KiB, src host-visible |  | 298 ns (N=4096) | 254 ns..422 ns | -160 ns | 185 ns | 41 ns |
| vkCmdCopyBuffer | buffer->buffer 4MiB, src host-visible |  | 145.2 us (N=1024) | 145.1 us..145.5 us | -120 ns | 145.6 us | 42 ns |
| vkCmdCopyBuffer | buffer->buffer 64B, src device-local |  | 107 ns (N=4096) | 102 ns..109 ns | -60 ns | 110 ns | 41 ns |
| vkCmdCopyBuffer | buffer->buffer 64B, src host-visible |  | 152 ns (N=4096) | 138 ns..161 ns | -60 ns | 150 ns | 41 ns |
| vkCmdCopyBuffer | buffer->buffer 4MiB, src device-local |  | 8543 ns (N=4096) | 8531 ns..8561 ns | 8140 ns | 8545 ns | 266 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 256x256 (256KiB), src host-visible |  | 2160 ns (N=4096) | 2145 ns..2171 ns | 12.2 us | 2163 ns | 1842 ns |
| vkCmdCopyBuffer | buffer->buffer 256KiB, src host-visible |  | 3223 ns (N=4096) | 3219 ns..3229 ns | -80 ns | 3227 ns | 41 ns |
| vkCmdCopyBuffer | buffer->buffer 16KiB, src device-local |  | 109 ns (N=4096) | 109 ns..109 ns | 440 ns | 109 ns | 262 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4096x4096 (64MiB), src device-local |  | 381.2 us (N=256) | 380.2 us..381.9 us | 382.8 us | 381.3 us | 1817 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 16x16 (1KiB), src device-local |  | 735 ns (N=4096) | 734 ns..740 ns | 1680 ns | 735 ns | 1834 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 16x16 (1KiB), src host-visible |  | 735 ns (N=4096) | 734 ns..740 ns | 2400 ns | 734 ns | 1832 ns |
| vkCmdCopyBuffer | buffer->buffer 256KiB, src device-local |  | 372 ns (N=4096) | 304 ns..401 ns | 560 ns | 407 ns | 267 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 1024x1024 (4MiB), src device-local |  | 8361 ns (N=4096) | 8341 ns..8377 ns | 17.1 us | 8344 ns | 1837 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4096x4096 (64MiB), src host-visible |  | 2.50 ms (N=64) | 2.50 ms..2.50 ms | 2.51 ms | 2.50 ms | 2267 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 64x64 (16KiB), src device-local |  | 751 ns (N=4096) | 750 ns..752 ns | 2000 ns | 750 ns | 1821 ns |
| vkCmdCopyBuffer | buffer->buffer 64MiB, src host-visible |  | 2.29 ms (N=64) | 2.29 ms..2.30 ms | -80 ns | 2.33 ms | 60 ns |
| vkCmdCopyBuffer | buffer->buffer 1KiB, src host-visible |  | 188 ns (N=4096) | 154 ns..277 ns | -200 ns | 132 ns | 41 ns |
| vkCmdCopyBuffer | buffer->buffer 1KiB, src device-local |  | 72 ns (N=4096) | 68 ns..75 ns | -40 ns | 73 ns | 41 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4x4 (64B), src host-visible |  | 724 ns (N=4096) | 723 ns..729 ns | 2080 ns | 723 ns | 1840 ns |
| vkCmdCopyBuffer | buffer->buffer 64MiB, src device-local |  | 405.9 us (N=256) | 405.7 us..406.1 us | 403.2 us | 405.9 us | 284 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 256x256 (256KiB), src device-local |  | 2153 ns (N=4096) | 2132 ns..2168 ns | 1760 ns | 2156 ns | 1841 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 64x64 (16KiB), src host-visible |  | 751 ns (N=4096) | 750 ns..756 ns | 3600 ns | 750 ns | 1834 ns |
| vkCmdCopyBufferToImage | buffer->image rgba8 4x4 (64B), src device-local |  | 724 ns (N=4096) | 723 ns..729 ns | 1200 ns | 723 ns | 1843 ns |

## Clears and blits

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdClearColorImage | color rgba16f 1024x1024 |  | 13.2 us (N=4096) | 13.1 us..13.2 us | 20.6 us | 13.2 us | 1724 ns |
| vkCmdClearColorImage | color rgba8 256x256 |  | 2065 ns (N=4096) | 2044 ns..2079 ns | 1040 ns | 2066 ns | 1677 ns |
| vkCmdBlitImage | rgba8 1024->512 (scaled), nearest |  | 4377 ns (N=4096) | 4297 ns..4780 ns | 10.4 us | 4541 ns | 1953 ns |
| vkCmdBlitImage | rgba32f 1024->512 (scaled), linear |  | 15.9 us (N=4096) | 15.9 us..15.9 us | 24.1 us | 15.9 us | 1928 ns |
| vkCmdBlitImage | rgba8 1024->512 (scaled), linear |  | 4313 ns (N=4096) | 3933 ns..4628 ns | 10.1 us | 4357 ns | 1923 ns |
| vkCmdClearColorImage | color rgba8 4096x4096 |  | 105.6 us (N=1024) | 105.5 us..105.7 us | 144.3 us | 105.5 us | 1599 ns |
| vkCmdBlitImage | rgba8->rgba16f 1024->1024 (format conversion), linear |  | 13.8 us (N=4096) | 13.8 us..13.9 us | 22.4 us | 13.8 us | 1960 ns |
| vkCmdClearColorImage | color rgba8 1024x1024 |  | 6704 ns (N=4096) | 6694 ns..6725 ns | 11.7 us | 6684 ns | 1607 ns |
| vkCmdClearAttachments | depth d32, full 1024x1024, in pass |  | 1746 ns (N=4096) | 1741 ns..1749 ns | 4640 ns | 1737 ns | 693 ns |
| vkCmdClearDepthStencilImage | depth d32 1024x1024 |  | 618 ns (N=4096) | 617 ns..621 ns | 80 ns | 737 ns | 527 ns |
| vkCmdClearAttachments | color rgba8, full 1024x1024, in pass |  | 2971 ns (N=4096) | 2963 ns..2981 ns | 17.5 us | 2950 ns | 1100 ns |
| vkCmdClearColorImage | color rgba32f 1024x1024 |  | 26.2 us (N=4096) | 26.1 us..26.2 us | 30.9 us | 26.2 us | 1619 ns |
| vkCmdBlitImage | rgba32f 1024->1024 (unscaled), linear |  | 32.5 us (N=4096) | 32.5 us..33.2 us | 41.2 us | 32.5 us | 2181 ns |
| vkCmdBlitImage | rgba16f 1024->1024 (unscaled), linear |  | 15.9 us (N=4096) | 15.9 us..15.9 us | 21.4 us | 15.9 us | 1933 ns |
| vkCmdBlitImage | rgba16f 1024->512 (scaled), linear |  | 7574 ns (N=4096) | 7551 ns..7608 ns | 35.1 us | 7543 ns | 1939 ns |
| vkCmdClearAttachments | color rgba8, 64x64 rect, in pass |  | 519 ns (N=4096) | 519 ns..520 ns | 3520 ns | 518 ns | 829 ns |
| vkCmdBlitImage | rgba8 1024->1024 (unscaled), linear |  | 8851 ns (N=4096) | 8003 ns..11.7 us | 39.2 us | 9097 ns | 3010 ns |

## Binds and dynamic state (alone, and with a 3-vertex draw in one pixel)

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdBindDescriptorSets | 3 set(s), alternate two groups | trivial | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 31 ns |
| vkCmdBindDescriptorSets | compute, 1 set, alternate, +dispatch(1) | trivial | 12 ns (N=4096) | 11 ns..12 ns | 280 ns | 13 ns | 53 ns |
| vkCmdBindDescriptorSets | 4 set(s), alternate two groups, +draw(3, 1px) | trivial | 18 ns (N=4096) | 15 ns..22 ns | 600 ns | 19 ns | 82 ns |
| vkCmdSetDepthCompareOp | alternate values, +draw(3, 1px) | trivial dynamic | 72 ns (N=4096) | 72 ns..72 ns | 1480 ns | 71 ns | 61 ns |
| vkCmdSetColorWriteMaskEXT | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 7.3 ns |
| vkCmdBindDescriptorSets | 2 set(s), alternate two groups, +draw(3, 1px) | trivial | 72 ns (N=4096) | 52 ns..72 ns | 1420 ns | 72 ns | 69 ns |
| vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) | trivial | 18 ns (N=4096) | 17 ns..19 ns | 600 ns | 19 ns | 32 ns |
| vkCmdPushConstants | 16 B | trivial | -0.0 ns (N=4096) | -0.1 ns..-0.0 ns | -40 ns | - | 8.8 ns |
| vkCmdSetDepthBias | alternate values, +draw(3, 1px) | trivial dynamic | 104 ns (N=4096) | 99 ns..106 ns | 600 ns | 107 ns | 52 ns |
| vkCmdBindDescriptorSets | 3 set(s), alternate two groups, +draw(3, 1px) | trivial | 20 ns (N=4096) | 17 ns..25 ns | 600 ns | 22 ns | 75 ns |
| vkCmdBindVertexBuffers | 1 binding, alternate buffers, +draw(3, 1px) | trivial | 20 ns (N=4096) | 17 ns..23 ns | 600 ns | 21 ns | 49 ns |
| vkCmdSetDepthTestEnable | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.1 ns..-0.0 ns | -160 ns | - | 3.8 ns |
| vkCmdSetDepthWriteEnable | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -40 ns | - | 3.8 ns |
| vkCmdPushConstants | 4 B | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -40 ns | - | 8.8 ns |
| vkCmdSetScissor | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 6.1 ns |
| vkCmdSetColorBlendEnableEXT | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 6.1 ns |
| vkCmdBindVertexBuffers | 1 binding, alternate buffers | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -40 ns | - | 15 ns |
| vkCmdBindDescriptorSets | 4 set(s), alternate two groups | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -40 ns | - | 37 ns |
| vkCmdBindPipeline | graphics, switch state depth off<->on, +draw(3, 1px) | trivial | 590 ns (N=4096) | 203 ns..591 ns | 600 ns | 742 ns | 382 ns |
| vkCmdSetFrontFace | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.1 ns..-0.0 ns | -120 ns | - | 3.8 ns |
| vkCmdSetDepthCompareOp | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 3.8 ns |
| vkCmdPushConstants | 64 B | trivial | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 8.8 ns |
| vkCmdPushConstants | 128 B | trivial | -0.0 ns (N=4096) | -0.1 ns..-0.0 ns | -160 ns | - | 8.8 ns |
| vkCmdBindPipeline | compute, switch trivial<->medium, +dispatch(1) | trivial|medium | 100 ns (N=4096) | 73 ns..126 ns | 160 ns | 112 ns | 65 ns |
| vkCmdSetDepthTestEnable | alternate values, +draw(3, 1px) | trivial dynamic | 232 ns (N=4096) | 186 ns..386 ns | 860 ns | 184 ns | 63 ns |
| vkCmdBindPipeline | graphics, switch state blend off<->on | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -40 ns | - | 96 ns |
| vkCmdBindDescriptorSets | 1 set(s), alternate two groups | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -40 ns | - | 18 ns |
| vkCmdBindPipeline | graphics, switch state depth off<->on | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -40 ns | - | 97 ns |
| vkCmdSetBlendConstants | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 6.1 ns |
| vkCmdBindPipeline | graphics, same pipeline again, +draw(3, 1px) | trivial | 72 ns (N=4096) | 33 ns..72 ns | 720 ns | 72 ns | 116 ns |
| vkCmdBindPipeline | compute, same pipeline again, +dispatch(1) | trivial | 36 ns (N=4096) | 36 ns..36 ns | 40 ns | 36 ns | 41 ns |
| vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate, +draw(3, 1px) | trivial | 21 ns (N=4096) | 17 ns..25 ns | 640 ns | 22 ns | 56 ns |
| vkCmdPushConstants | 128 B, +draw(3, 1px) | trivial | 19 ns (N=4096) | 17 ns..22 ns | 560 ns | 20 ns | 71 ns |
| vkCmdSetViewport | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 12 ns |
| vkCmdBindPipeline | graphics, same pipeline again | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 51 ns |
| vkCmdSetCullMode | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.1 ns..-0.0 ns | -120 ns | - | 3.8 ns |
| vkCmdDispatch | 1 group, alone (the +dispatch baseline) | trivial | 8.4 ns (N=4096) | 7.6 ns..11 ns | 260 ns | 8.7 ns | 28 ns |
| vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets | trivial | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 13 ns |
| vkCmdBindIndexBuffer | uint32, alternate offsets, +draw(3, 1px) | trivial | 15 ns (N=4096) | 14 ns..17 ns | 600 ns | 16 ns | 39 ns |
| vkCmdSetStencilReference | alternate values, +draw(3, 1px) | trivial dynamic | 15 ns (N=4096) | 14 ns..16 ns | 600 ns | 15 ns | 35 ns |
| vkCmdBindPipeline | compute, switch trivial<->medium | trivial|medium | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 14 ns |
| vkCmdSetColorBlendEnableEXT | alternate values, +draw(3, 1px) | trivial dynamic | 391 ns (N=4096) | 346 ns..453 ns | 640 ns | 357 ns | 169 ns |
| vkCmdSetColorWriteMaskEXT | alternate values, +draw(3, 1px) | trivial dynamic | 478 ns (N=4096) | 417 ns..484 ns | 2760 ns | 475 ns | 201 ns |
| vkCmdBindPipeline | graphics, switch state blend off<->on, +draw(3, 1px) | trivial | 626 ns (N=4096) | 626 ns..630 ns | 960 ns | 632 ns | 390 ns |
| vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets, +draw(3, 1px) | trivial | 34 ns (N=4096) | 23 ns..67 ns | 640 ns | 39 ns | 85 ns |
| vkCmdSetDepthWriteEnable | alternate values, +draw(3, 1px) | trivial dynamic | 22 ns (N=4096) | 16 ns..44 ns | 600 ns | 25 ns | 61 ns |
| vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -40 ns | - | 38 ns |
| vkCmdBindIndexBuffer | uint32, alternate offsets | trivial | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 7.6 ns |
| vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate | trivial | -0.0 ns (N=4096) | -0.0 ns..0.0 ns | -40 ns | - | 11 ns |
| vkCmdPushConstants | 64 B, +draw(3, 1px) | trivial | 88 ns (N=4096) | 87 ns..88 ns | 2720 ns | 88 ns | 71 ns |
| vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) | trivial dynamic | 16 ns (N=4096) | 15 ns..17 ns | 600 ns | 17 ns | 32 ns |
| vkCmdBindDescriptorSets | 1 set(s), alternate two groups, +draw(3, 1px) | trivial | 17 ns (N=4096) | 15 ns..20 ns | 600 ns | 18 ns | 63 ns |
| vkCmdSetBlendConstants | alternate values, +draw(3, 1px) | trivial dynamic | 204 ns (N=4096) | 166 ns..314 ns | 960 ns | 121 ns | 45 ns |
| vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets, +draw(3, 1px) | trivial | 66 ns (N=4096) | 46 ns..72 ns | 1240 ns | 72 ns | 58 ns |
| vkCmdSetDepthBias | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 6.9 ns |
| vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets, +draw(3, 1px) | trivial | 32 ns (N=4096) | 26 ns..39 ns | 800 ns | 34 ns | 81 ns |
| vkCmdSetStencilReference | alternate values | trivial dynamic | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 4.2 ns |
| vkCmdPushConstants | 16 B, +draw(3, 1px) | trivial | 88 ns (N=4096) | 88 ns..88 ns | 1320 ns | 88 ns | 70 ns |
| vkCmdSetScissor | alternate values, +draw(3, 1px) | trivial dynamic | 214 ns (N=4096) | 173 ns..316 ns | 1240 ns | 149 ns | 55 ns |
| vkCmdBindDescriptorSets | compute, 1 set, alternate | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -80 ns | - | 18 ns |
| vkCmdSetViewport | alternate values, +draw(3, 1px) | trivial dynamic | 248 ns (N=4096) | 207 ns..378 ns | 2780 ns | 188 ns | 97 ns |
| vkCmdBindPipeline | compute, same pipeline again | trivial | -0.0 ns (N=4096) | -0.1 ns..-0.0 ns | -160 ns | - | 6.3 ns |
| vkCmdBindPipeline | graphics, switch shaders trivial<->medium, +draw(3, 1px) | trivial|medium | 625 ns (N=4096) | 625 ns..629 ns | 680 ns | 716 ns | 361 ns |
| vkCmdBindPipeline | graphics, switch shaders trivial<->medium | trivial|medium | -0.0 ns (N=4096) | -0.1 ns..-0.0 ns | -40 ns | - | 97 ns |
| vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets | trivial | -0.0 ns (N=4096) | -0.1 ns..-0.0 ns | -160 ns | - | 26 ns |
| vkCmdSetCullMode | alternate values, +draw(3, 1px) | trivial dynamic | 89 ns (N=4096) | 82 ns..96 ns | 600 ns | 92 ns | 60 ns |
| vkCmdSetFrontFace | alternate values, +draw(3, 1px) | trivial dynamic | 102 ns (N=4096) | 92 ns..110 ns | 560 ns | 108 ns | 60 ns |
| vkCmdBindDescriptorSets | 2 set(s), alternate two groups | trivial | -0.0 ns (N=4096) | -0.0 ns..-0.0 ns | -40 ns | - | 24 ns |

## Rendering begin and end

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, dontcare/store, render pass object |  | 619 ns (N=4096) | 619 ns..620 ns | -200 ns | 621 ns | 835 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, clear/dontcare |  | 11.3 us (N=4096) | 11.0 us..11.5 us | 15.7 us | 11.1 us | 4809 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, clear/dontcare |  | 8728 ns (N=4096) | 8456 ns..8970 ns | 7920 ns | 8654 ns | 3747 ns |
| vkCmdBeginRendering+End | only depth d32 1024, load/store |  | 267 ns (N=4096) | 266 ns..267 ns | 0.0 ns | 266 ns | 193 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, clear/dontcare, render pass object |  | 11.7 us (N=4096) | 11.6 us..12.0 us | 17.7 us | 12.0 us | 5203 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, dontcare/store, render pass object |  | 220 ns (N=4096) | 220 ns..220 ns | -40 ns | 221 ns | 464 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, load/store |  | 220 ns (N=4096) | 220 ns..220 ns | -40 ns | 221 ns | 357 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, dontcare/dontcare |  | 354 ns (N=4096) | 305 ns..354 ns | -40 ns | 421 ns | 443 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, clear/dontcare |  | 3494 ns (N=4096) | 3384 ns..3602 ns | 6040 ns | 3464 ns | 1563 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, load/store, render pass object |  | 220 ns (N=4096) | 220 ns..220 ns | -40 ns | 220 ns | 470 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, load/dontcare |  | 620 ns (N=4096) | 374 ns..620 ns | -40 ns | 748 ns | 545 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, clear/store, render pass object |  | 12.0 us (N=4096) | 11.5 us..12.3 us | 15.9 us | 11.9 us | 5191 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, load/store |  | 620 ns (N=4096) | 310 ns..624 ns | -40 ns | 749 ns | 544 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, dontcare/store |  | 220 ns (N=4096) | 220 ns..220 ns | -80 ns | 260 ns | 350 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, load/dontcare, render pass object |  | 620 ns (N=4096) | 619 ns..620 ns | -200 ns | 620 ns | 836 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, load/store |  | 486 ns (N=4096) | 230 ns..491 ns | -40 ns | 587 ns | 487 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, clear/store |  | 11.0 us (N=4096) | 10.7 us..11.2 us | 33.1 us | 11.2 us | 4883 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, load/store, render pass object |  | 620 ns (N=4096) | 619 ns..628 ns | -40 ns | 741 ns | 859 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, load/dontcare, render pass object |  | 220 ns (N=4096) | 218 ns..220 ns | -80 ns | 221 ns | 466 ns |
| vkCmdBeginRenderPass+End | 4 color rgba8 1024, dontcare/dontcare, render pass object |  | 619 ns (N=4096) | 619 ns..621 ns | -40 ns | 715 ns | 837 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, dontcare/store |  | 486 ns (N=4096) | 486 ns..487 ns | -40 ns | 486 ns | 477 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, load/store |  | 354 ns (N=4096) | 353 ns..354 ns | -40 ns | 354 ns | 450 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, load/dontcare |  | 353 ns (N=4096) | 311 ns..354 ns | -40 ns | 426 ns | 458 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, load/store |  | 386 ns (N=4096) | 176 ns..386 ns | 0.0 ns | 472 ns | 429 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, load/dontcare |  | 220 ns (N=4096) | 218 ns..220 ns | -200 ns | 220 ns | 351 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, clear/store |  | 8405 ns (N=4096) | 8266 ns..8533 ns | 24.7 us | 8709 ns | 3751 ns |
| vkCmdBeginRendering+End | only depth d32 1024, clear/store |  | 1473 ns (N=4096) | 1341 ns..1518 ns | 2480 ns | 1409 ns | 659 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, clear/store |  | 3490 ns (N=4096) | 3407 ns..3643 ns | 8280 ns | 3571 ns | 1564 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, dontcare/store |  | 619 ns (N=4096) | 619 ns..620 ns | -160 ns | 620 ns | 542 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, load/dontcare |  | 486 ns (N=4096) | 486 ns..491 ns | -80 ns | 486 ns | 474 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, clear/dontcare, render pass object |  | 4290 ns (N=4096) | 4140 ns..4679 ns | 15.1 us | 4245 ns | 1755 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, clear/dontcare |  | 6139 ns (N=4096) | 5917 ns..7512 ns | 43.8 us | 5918 ns | 2669 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth, clear/store, +draw(3, half the target) | trivial | 8815 ns (N=4096) | 8753 ns..8981 ns | 12.0 us | 8908 ns | 2384 ns |
| vkCmdBeginRendering+End | 4 color rgba8 1024, dontcare/dontcare |  | 620 ns (N=4096) | 619 ns..628 ns | -40 ns | 620 ns | 544 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, dontcare/store |  | 353 ns (N=4096) | 325 ns..358 ns | -40 ns | 428 ns | 443 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, dontcare/dontcare, render pass object |  | 220 ns (N=4096) | 146 ns..220 ns | -40 ns | 267 ns | 465 ns |
| vkCmdBeginRendering+End | 3 color rgba8 1024, dontcare/dontcare |  | 486 ns (N=4096) | 486 ns..491 ns | -200 ns | 487 ns | 480 ns |
| vkCmdBeginRendering+End | 2 color rgba8 1024, clear/store |  | 5981 ns (N=4096) | 5807 ns..6332 ns | 33.4 us | 6060 ns | 2652 ns |
| vkCmdBeginRendering+End | 1 color rgba8 1024, dontcare/dontcare |  | 220 ns (N=4096) | 115 ns..220 ns | -40 ns | 267 ns | 356 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, clear/store |  | 4657 ns (N=4096) | 4542 ns..4860 ns | 20.7 us | 4821 ns | 2046 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth, dontcare/store, +draw(3, half the target) | trivial | 3227 ns (N=4096) | 3201 ns..3233 ns | 5200 ns | 3211 ns | 590 ns |
| vkCmdBeginRenderPass+End | 1 color rgba8 1024, clear/store, render pass object |  | 3927 ns (N=4096) | 3889 ns..4186 ns | 17.5 us | 3992 ns | 1756 ns |
| vkCmdBeginRendering+End | 1 color rgba8 + depth, load/store, +draw(3, half the target) | trivial | 3246 ns (N=4096) | 3226 ns..3251 ns | 4720 ns | 3249 ns | 589 ns |

## Other draws and dispatches

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| vkCmdDrawIndirect | drawCount 16, 3 vertices each, 1px | trivial, blend off, depth off | 340 ns (N=4096) | 339 ns..340 ns | 880 ns | 339 ns | 42 ns |
| vkCmdDrawIndirect | drawCount 16, 3 vertices each, half the target | trivial, blend off, depth off | 51.5 us (N=4096) | 51.5 us..51.5 us | 83.5 us | 51.5 us | 46 ns |
| vkCmdDrawIndirect | drawCount 64, 3 vertices each, half the target | trivial, blend off, depth off | 205.7 us (N=1024) | 205.5 us..205.7 us | 206.1 us | 205.7 us | 50 ns |
| vkCmdDrawIndexed | 3 vertices, 1px | trivial, blend off, depth off | 22 ns (N=4096) | 22 ns..22 ns | 2280 ns | 21 ns | 32 ns |
| vkCmdDrawIndexedIndirect | drawCount 16, 3 vertices each, 1px | trivial, blend off, depth off | 360 ns (N=4096) | 360 ns..494 ns | 4760 ns | 305 ns | 41 ns |
| vkCmdDrawIndexedIndirect | drawCount 4, 3 vertices each, 1px | trivial, blend off, depth off | 97 ns (N=4096) | 94 ns..99 ns | 700 ns | 99 ns | 41 ns |
| vkCmdDrawIndirect | drawCount 4, 3 vertices each, 1px | trivial, blend off, depth off | 201 ns (N=4096) | 163 ns..299 ns | 1800 ns | 140 ns | 42 ns |
| vkCmdDrawIndexedIndirect | drawCount 16, 3 vertices each, half the target | trivial, blend off, depth off | 51.4 us (N=4096) | 51.4 us..51.4 us | 270.7 us | 51.4 us | 43 ns |
| vkCmdDispatchIndirect | 64 groups of 64 | trivial | 63 ns (N=4096) | 60 ns..65 ns | 440 ns | 64 ns | 27 ns |
| vkCmdDrawIndirect | drawCount 1, 3 vertices each, 1px | trivial, blend off, depth off | 44 ns (N=4096) | 41 ns..48 ns | 600 ns | 46 ns | 40 ns |
| vkCmdDrawIndexedIndirect | drawCount 64, 3 vertices each, half the target | trivial, blend off, depth off | 208.7 us (N=1024) | 208.5 us..208.7 us | 239.1 us | 208.7 us | 46 ns |
| vkCmdDrawIndexed | 98304 vertices, half the target | trivial, blend off, depth off | 19.0 us (N=4096) | 19.0 us..19.1 us | 28.0 us | 19.0 us | 34 ns |
| vkCmdDrawIndirect | drawCount 1, 3 vertices each, half the target | trivial, blend off, depth off | 3205 ns (N=4096) | 3201 ns..3210 ns | 4480 ns | 3210 ns | 40 ns |
| vkCmdDrawIndexedIndirect | drawCount 1, 3 vertices each, half the target | trivial, blend off, depth off | 3225 ns (N=4096) | 3216 ns..3259 ns | 21.6 us | 3222 ns | 39 ns |
| vkCmdDrawIndexedIndirect | drawCount 64, 3 vertices each, 1px | trivial, blend off, depth off | 1429 ns (N=4096) | 1427 ns..1437 ns | 1880 ns | 1430 ns | 41 ns |
| vkCmdDrawIndexedIndirect | drawCount 4, 3 vertices each, half the target | trivial, blend off, depth off | 12.9 us (N=4096) | 12.9 us..12.9 us | 71.4 us | 12.9 us | 44 ns |
| vkCmdDrawIndirect | drawCount 64, 3 vertices each, 1px | trivial, blend off, depth off | 1334 ns (N=4096) | 1331 ns..1341 ns | 8960 ns | 1334 ns | 42 ns |
| vkCmdDrawIndexedIndirect | drawCount 1, 3 vertices each, 1px | trivial, blend off, depth off | 26 ns (N=4096) | 24 ns..27 ns | 640 ns | 26 ns | 39 ns |
| vkCmdDrawIndirect | drawCount 4, 3 vertices each, half the target | trivial, blend off, depth off | 12.9 us (N=4096) | 12.9 us..12.9 us | 14.1 us | 12.9 us | 43 ns |

## Compound: a draw with the pipeline it runs (GPU ns per draw, at the largest N)

| pipeline | 3 vertices, 1px (vertex-bound) | 3 vertices, half the 1024x1024 target | 3072 vertices, 1px (vertex-bound) | 3072 vertices, half the 1024x1024 target | 98304 vertices, 1px (vertex-bound) | 98304 vertices, half the 1024x1024 target | 1048575 vertices, 1px (vertex-bound) | 1048575 vertices, half the 1024x1024 target |
|---|---|---|---|---|---|---|---|---|
| trivial, blend off, depth off | 23 ns | 3208 ns | 143 ns | 3945 ns | 3192 ns | 19.0 us | 34.1 us | 201.6 us |
| trivial, blend off, depth on | 19 ns | 3211 ns | 210 ns | 3952 ns | 3192 ns | 19.1 us | 34.1 us | 201.7 us |
| trivial, blend on, depth off | 14 ns | 6408 ns | 148 ns | 7902 ns | 3192 ns | 22.2 us | 34.1 us | 202.7 us |
| trivial, blend on, depth on | 72 ns | 8596 ns | 105 ns | 7921 ns | 3194 ns | 22.3 us | 34.1 us | 202.8 us |
| medium, blend off, depth off | 72 ns | 5698 ns | 166 ns | 7143 ns | 3192 ns | 20.4 us | 34.1 us | 202.5 us |
| medium, blend off, depth on | 72 ns | 5710 ns | 206 ns | 7109 ns | 3193 ns | 20.7 us | 34.1 us | 202.6 us |
| medium, blend on, depth off | 40 ns | 7175 ns | 100 ns | 8492 ns | 3192 ns | 19.7 us | 34.1 us | 203.6 us |
| medium, blend on, depth on | 24 ns | 6764 ns | 206 ns | 8470 ns | 3193 ns | 19.9 us | 34.1 us | 203.8 us |
| heavy, blend off, depth off | 15 ns | 135.5 us | 100 ns | 143.2 us | 3193 ns | 216.1 us | 34.1 us | 435.1 us |
| heavy, blend off, depth on | 15 ns | 127.7 us | 205 ns | 135.4 us | 3193 ns | 216.2 us | 34.1 us | 435.0 us |
| heavy, blend on, depth off | 43 ns | 135.3 us | 124 ns | 143.0 us | 3194 ns | 217.6 us | 34.1 us | 437.7 us |
| heavy, blend on, depth on | 72 ns | 132.1 us | 208 ns | 135.1 us | 3192 ns | 217.5 us | 34.1 us | 437.5 us |
| **median** | 32 ns | 6969 ns | 157 ns | 8195 ns | 3192 ns | 21.4 us | 34.1 us | 203.2 us |

Median over every draw case: 7911 ns.

## Compound: a dispatch with its pipeline (GPU ns per dispatch)

| pipeline | 1 groups of 64 | 64 groups of 64 | 1024 groups of 64 | 16384 groups of 64 |
|---|---|---|---|---|
| trivial | 15 ns | 157 ns | 603 ns | 9502 ns |
| medium | 36 ns | 56 ns | 615 ns | 9689 ns |
| heavy | 53 ns | 944 ns | 15.2 us | 241.2 us |
| **median** | 36 ns | 157 ns | 615 ns | 9689 ns |

Median over every dispatch case: 609 ns.

## Pairs, merges and reorders

| command | variant | pipeline | GPU/cmd (N max) | p5..p95 | GPU at N=1 | slope | CPU record |
|---|---|---|---|---|---|---|---|
| pair copy+copy | copy 64B; copy 64B (one call, two regions) |  | 182 ns (N=4096) | 165 ns..191 ns | -40 ns | 135 ns | 59 ns |
| pair barrier+copy | copy 256KiB; barrier transfer->transfer |  | 1628 ns (N=4096) | 1624 ns..1636 ns | 4280 ns | 1623 ns | 350 ns |
| pair clear+draw | pass(load) + draw | trivial | 3251 ns (N=4096) | 3246 ns..3265 ns | 6040 ns | 3231 ns | 592 ns |
| pair barrier+copy | copy 4KiB; barrier transfer->transfer |  | 1199 ns (N=4096) | 1196 ns..1268 ns | 1760 ns | 1144 ns | 349 ns |
| pair barrier+barrier | copy 256KiB; one barrier with both (merged) |  | 1771 ns (N=4096) | 1767 ns..1778 ns | 2860 ns | 1721 ns | 369 ns |
| pair copy+copy | copy 4MiB; copy 4MiB (two calls, disjoint) |  | 17.1 us (N=4096) | 17.1 us..17.1 us | 20.4 us | 17.1 us | 529 ns |
| reorder copies | copy A 4KiB; barrier; copy B 4KiB; barrier |  | 2440 ns (N=4096) | 2433 ns..2448 ns | 3160 ns | 2444 ns | 746 ns |
| pair dispatch+barrier | dispatch 1 groups of 64; barrier compute->compute | medium | 669 ns (N=4096) | 665 ns..692 ns | 1000 ns | 631 ns | 91 ns |
| pair clear+draw | pass(load op clear), no draw | trivial | 3817 ns (N=4096) | 3672 ns..4012 ns | 7480 ns | 3930 ns | 1643 ns |
| pair copy+copy | copy 256KiB; copy 256KiB (one call, two regions) |  | 1176 ns (N=4096) | 944 ns..1323 ns | 2580 ns | 1175 ns | 497 ns |
| pair copy+copy | copy 4KiB; copy 4KiB (two calls, disjoint) |  | 120 ns (N=4096) | 120 ns..121 ns | 440 ns | 121 ns | 523 ns |
| reorder copies | copy A 4MiB; copy B 4MiB; barrier |  | 19.3 us (N=4096) | 19.2 us..19.3 us | 24.5 us | 19.2 us | 615 ns |
| reorder copies | copy A 256KiB; copy B 256KiB; barrier |  | 2343 ns (N=4096) | 2338 ns..2353 ns | 5460 ns | 2332 ns | 618 ns |
| pair copy+copy | copy 256KiB; copy 256KiB (two calls, disjoint) |  | 1570 ns (N=4096) | 1036 ns..1961 ns | 2580 ns | 1521 ns | 526 ns |
| pair dispatch+barrier | dispatch 16 groups of 64; barrier compute->compute | medium | 701 ns (N=4096) | 698 ns..709 ns | 1000 ns | 700 ns | 92 ns |
| pair barrier+barrier | copy 64B; barrier t->t; barrier color->fragment (two calls) |  | 1403 ns (N=4096) | 1399 ns..1413 ns | 1800 ns | 1402 ns | 180 ns |
| pair barrier+barrier | copy 64B; one barrier with both (merged) |  | 1404 ns (N=4096) | 1401 ns..1412 ns | 2480 ns | 1400 ns | 149 ns |
| reorder copies | copy A 4KiB; copy B 4KiB; barrier |  | 1257 ns (N=4096) | 1253 ns..1274 ns | 2040 ns | 1243 ns | 611 ns |
| reorder copies | copy A 4MiB; barrier; copy B 4MiB; barrier |  | 20.5 us (N=4096) | 20.4 us..20.5 us | 54.4 us | 20.4 us | 756 ns |
| pair barrier+barrier | copy 256KiB; barrier t->t; barrier color->fragment (two calls) |  | 1724 ns (N=4096) | 1717 ns..1730 ns | 4060 ns | 1712 ns | 400 ns |
| pair clear+draw | pass(dontcare) + draw | trivial | 3251 ns (N=4096) | 3247 ns..3255 ns | 7600 ns | 3253 ns | 583 ns |
| pair barrier+barrier | copy 4KiB; one barrier with both (merged) |  | 1297 ns (N=4096) | 1293 ns..1306 ns | 5880 ns | 1295 ns | 368 ns |
| pair clear+draw | pass(load op clear) + draw | trivial | 8090 ns (N=4096) | 8057 ns..8130 ns | 10.9 us | 8106 ns | 1947 ns |
| reorder copies | copy A 64B; copy B 64B; barrier |  | 1350 ns (N=4096) | 1342 ns..1358 ns | 2120 ns | 1351 ns | 174 ns |
| pair clear+draw | clear-image + barriers + pass(load) + draw | trivial | 8222 ns (N=4096) | 8188 ns..8348 ns | 22.2 us | 8282 ns | 2391 ns |
| pair copy+copy | copy 4MiB; copy 4MiB (one call, two regions) |  | 17.1 us (N=4096) | 17.1 us..17.1 us | 19.9 us | 17.1 us | 495 ns |
| pair dispatch+barrier | dispatch 64 groups of 64; barrier compute->compute | medium | 644 ns (N=4096) | 639 ns..750 ns | 2720 ns | 541 ns | 92 ns |
| pair clear+draw | pass(load) + vkCmdClearAttachments + draw | trivial | 8128 ns (N=4096) | 8080 ns..8184 ns | 14.8 us | 8158 ns | 1973 ns |
| pair barrier+barrier | copy 4MiB; barrier t->t; barrier color->fragment (two calls) |  | 10.3 us (N=4096) | 10.3 us..10.4 us | 16.5 us | 10.3 us | 401 ns |
| pair copy+copy | copy 64B; copy 64B (two calls, disjoint) |  | 141 ns (N=4096) | 134 ns..141 ns | -40 ns | 146 ns | 81 ns |
| pair dispatch+barrier | dispatch 1024 groups of 64; barrier compute->compute | medium | 1434 ns (N=4096) | 1430 ns..1437 ns | 6180 ns | 1415 ns | 92 ns |
| pair barrier+barrier | idle: barrier t->t; barrier color->fragment (two calls) |  | 0.4 ns (N=4096) | 0.3 ns..0.5 ns | 1160 ns | 0.1 ns | 93 ns |
| pair barrier+copy | copy 64B; barrier transfer->transfer |  | 1283 ns (N=4096) | 1278 ns..1291 ns | 1920 ns | 1256 ns | 131 ns |
| reorder copies | copy A 256KiB; barrier; copy B 256KiB; barrier |  | 3240 ns (N=4096) | 3224 ns..3248 ns | 6880 ns | 3229 ns | 734 ns |
| pair barrier+copy | copy 4MiB; barrier transfer->transfer |  | 10.2 us (N=4096) | 10.2 us..10.3 us | 18.3 us | 10.2 us | 350 ns |
| pair barrier+barrier | copy 4MiB; one barrier with both (merged) |  | 10.3 us (N=4096) | 10.3 us..10.4 us | 25.9 us | 10.3 us | 370 ns |
| pair barrier+barrier | idle: one barrier with both (merged) |  | 0.7 ns (N=4096) | 0.5 ns..1.0 ns | 1380 ns | 0.1 ns | 64 ns |
| reorder copies | copy A 64B; barrier; copy B 64B; barrier |  | 2571 ns (N=4096) | 2564 ns..2580 ns | 9260 ns | 2570 ns | 298 ns |
| pair barrier+barrier | copy 4KiB; barrier t->t; barrier color->fragment (two calls) |  | 1295 ns (N=4096) | 1290 ns..1304 ns | 1960 ns | 1294 ns | 401 ns |
| pair copy+copy | copy 4KiB; copy 4KiB (one call, two regions) |  | 120 ns (N=4096) | 120 ns..121 ns | 440 ns | 140 ns | 498 ns |

## CPU time (no GPU timestamps)

| call | variant | n | median | p5..p95 |
|---|---|---|---|---|
| vkQueueSubmit | 1 command buffers empty | 1 | 13.5 us | 8559 ns..14.2 us |
| vkQueueSubmit | 2 command buffers empty | 2 | 14.5 us | 10.1 us..15.5 us |
| vkQueueSubmit | 4 command buffers empty | 4 | 13.2 us | 11.0 us..24.9 us |
| vkQueueSubmit | 8 command buffers empty | 8 | 16.2 us | 15.2 us..22.1 us |
| vkQueueSubmit | 16 command buffers empty | 16 | 28.0 us | 24.0 us..43.2 us |
| vkQueueSubmit | 32 command buffers empty | 32 | 45.2 us | 40.6 us..71.2 us |
| vkQueueSubmit | 64 command buffers empty | 64 | 82.7 us | 82.3 us..103.2 us |
| vkQueueSubmit | 1 command buffers fill64 | 1 | 12.7 us | 9268 ns..16.0 us |
| vkQueueSubmit | 2 command buffers fill64 | 2 | 14.1 us | 11.1 us..16.0 us |
| vkQueueSubmit | 4 command buffers fill64 | 4 | 16.1 us | 14.2 us..29.6 us |
| vkQueueSubmit | 8 command buffers fill64 | 8 | 20.1 us | 19.2 us..31.8 us |
| vkQueueSubmit | 16 command buffers fill64 | 16 | 28.3 us | 26.4 us..30.1 us |
| vkQueueSubmit | 32 command buffers fill64 | 32 | 45.5 us | 45.3 us..83.2 us |
| vkQueueSubmit | 64 command buffers fill64 | 64 | 82.6 us | 82.1 us..103.1 us |
| vkQueueSubmit2 | 1 command buffers empty | 1 | 12.9 us | 9389 ns..13.6 us |
| vkQueueSubmit2 | 2 command buffers empty | 2 | 12.5 us | 9471 ns..16.3 us |
| vkQueueSubmit2 | 4 command buffers empty | 4 | 14.3 us | 12.3 us..25.1 us |
| vkQueueSubmit2 | 8 command buffers empty | 8 | 18.4 us | 15.8 us..24.5 us |
| vkQueueSubmit2 | 16 command buffers empty | 16 | 27.7 us | 27.0 us..35.2 us |
| vkQueueSubmit2 | 32 command buffers empty | 32 | 45.0 us | 44.1 us..53.4 us |
| vkQueueSubmit2 | 64 command buffers empty | 64 | 88.7 us | 82.7 us..153.4 us |
| vkQueueSubmit2 | 1 command buffers fill64 | 1 | 11.1 us | 8711 ns..13.7 us |
| vkQueueSubmit2 | 2 command buffers fill64 | 2 | 9511 ns | 9000 ns..10.9 us |
| vkQueueSubmit2 | 4 command buffers fill64 | 4 | 16.2 us | 11.4 us..29.4 us |
| vkQueueSubmit2 | 8 command buffers fill64 | 8 | 29.9 us | 17.9 us..42.2 us |
| vkQueueSubmit2 | 16 command buffers fill64 | 16 | 49.5 us | 24.4 us..59.7 us |
| vkQueueSubmit2 | 32 command buffers fill64 | 32 | 50.8 us | 42.9 us..98.2 us |
| vkQueueSubmit2 | 64 command buffers fill64 | 64 | 83.8 us | 79.0 us..155.2 us |
| vkQueueSubmit2 | 1 command buffer empty, timeline signal | 1 | 8391 ns | 8116 ns..13.8 us |
| vkWaitForFences | signaled fence | 1 | 1104 ns | 1098 ns..1134 ns |
| vkGetFenceStatus | signaled fence | 1 | 1057 ns | 1053 ns..1075 ns |
| vkResetFences | unsignaled fence | 1 | 916 ns | 913 ns..920 ns |
| vkGetSemaphoreCounterValue | timeline | 1 | 955 ns | 950 ns..959 ns |
| vkWaitSemaphores | value reached | 1 | 1175 ns | 1168 ns..1179 ns |
| vkSignalSemaphore | host signal | 1 | 1325 ns | 1311 ns..1359 ns |
| vkWaitForFences | submit+wait round trip | 1 | 62.4 us | 62.2 us..168.0 us |
| vkWaitSemaphores | submit+wait round trip | 1 | 65.3 us | 63.3 us..71.3 us |
| vkQueueWaitIdle | submit+wait round trip | 1 | 62.9 us | 62.5 us..64.1 us |
