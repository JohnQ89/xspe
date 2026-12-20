| metric | command | group | A | per category | points | worst residual |
|---|---|---|---|---|---|---|
| gpu | vkCmdClearColorImage | color | 66.38 ± 13.5 | bytes: 0.001045 ± 1.94e-05 | 5 | 5% |
| cpu_record | vkCmdClearColorImage | color | 1792 ± 5.43 | bytes: -2.238e-07 ± 1.73e-07 | 5 | 1% |
| gpu | vkCmdBindDescriptorSets | alone | 0 ± 0 | sets: 0 ± 0 | 4 | 0% |
| cpu_record | vkCmdBindDescriptorSets | alone | 11.22 ± 0.0508 | sets: 6.605 ± 0.0236 | 4 | 0% |
| gpu | vkCmdDraw | trivial, blend on, depth on | 5.272 ± 1.23 | vertices: 0.03389 ± 0.00392; pixels: 0.009798 ± 0.00144 | 8 | 42% |
| cpu_record | vkCmdDraw | trivial, blend on, depth on | 21.94 ± 0.0499 | vertices: 8.28e-07 ± 7.47e-08; pixels: 4.427e-07 ± 1.24e-07 | 8 | 1% |
| gpu | vkCmdDraw | medium, blend off, depth on | 8.242 ± 1.66 | vertices: 0.03412 ± 0.00344; pixels: 0.008749 ± 0.00112 | 8 | 32% |
| cpu_record | vkCmdDraw | medium, blend off, depth on | 21.88 ± 0.096 | vertices: 9.15e-07 ± 1.44e-07; pixels: 3.308e-07 ± 2.37e-07 | 8 | 1% |
| gpu | vkCmdBindDescriptorSets | compute, 1 set, alternate, +dispatch(1) [trivial] | 21.57 ± 2.58 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | compute, 1 set, alternate, +dispatch(1) [trivial] | 72.12 ± 0.856 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 1024 rgba8 color-attachment<->shader-read, sync2 | 0.18 ± 0 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 1024 rgba8 color-attachment<->shader-read, sync2 | 173.3 ± 1.43 | | 1 | |
| gpu | vkCmdBeginRenderPass+End | dontcare/store | 52.91 | color attachments: 56.79 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | dontcare/store | 278.8 | color attachments: 113.1 | 2 | 0% |
| gpu | vkCmdCopyBufferToImage | rgba8, src host-visible | 352.7 ± 149 | bytes: 0.001053 ± 0.00155 | 6 | 98% |
| cpu_record | vkCmdCopyBufferToImage | rgba8, src host-visible | 1844 ± 2.89 | bytes: 4.188e-06 ± 1.19e-07 | 6 | 0% |
| gpu | vkCmdDrawIndirect | 1px | 186.2 ± 30.5 | draws: 5.698 ± 1.92 | 4 | 22% |
| cpu_record | vkCmdDrawIndirect | 1px | 26.98 ± 0.481 | draws: 0.01538 ± 0.0148 | 4 | 3% |
| gpu | vkCmdDraw | trivial, blend off, depth on | 5.973 ± 2.01 | vertices: 0.03854 ± 0.00637; pixels: 0.004396 ± 0.00102 | 8 | 58% |
| cpu_record | vkCmdDraw | trivial, blend off, depth on | 21.76 ± 0.157 | vertices: 9.986e-07 ± 2.37e-07; pixels: 5.296e-07 ± 3.91e-07 | 8 | 2% |
| gpu | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->transfer-src, sync1 | 0.18 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->transfer-src, sync1 | 165.4 ± 6.33 | | 1 | |
| gpu | vkCmdDraw | heavy, blend off, depth on | 8.459 ± 2.51 | vertices: 0.03562 ± 0.00612; pixels: 0.1523 ± 0.025 | 8 | 46% |
| cpu_record | vkCmdDraw | heavy, blend off, depth on | 21.34 ± 0.724 | vertices: 2.598e-06 ± 1.16e-06; pixels: 5.001e-06 ± 1.86e-06 | 8 | 9% |
| gpu | vkCmdBeginRendering+End | clear/dontcare | 433.1 ± 264 | color attachments: 1553 ± 145 | 4 | 9% |
| cpu_record | vkCmdBeginRendering+End | clear/dontcare | 440.6 ± 8.6 | color attachments: 1495 ± 4.76 | 4 | 0% |
| gpu | vkCmdDispatch | heavy | 5.482 ± 0.765 | groups of 64: 7.479 ± 0.243 | 4 | 7% |
| cpu_record | vkCmdDispatch | heavy | 46.77 ± 0.305 | groups of 64: 1.2e-05 ± 3.72e-05 | 4 | 1% |
| gpu | vkCmdBeginRendering+End | only depth d32 1024, load/store | 169.6 ± 0.254 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | only depth d32 1024, load/store | 203.6 ± 2.61 | | 1 | |
| gpu | vkCmdCopyBuffer | src host-visible | 144.6 ± 61.5 | bytes: 0.0005001 ± 0.000754 | 6 | 99% |
| cpu_record | vkCmdCopyBuffer | src host-visible | 420.7 ± 1.88 | bytes: 3.91e-07 ± 7.17e-08 | 6 | 2% |
| gpu | vkCmdPipelineBarrier | image 1024 rgba8 undefined->color-attachment (discard), sync1 | 729 ± 1.48 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 1024 rgba8 undefined->color-attachment (discard), sync1 | 708.4 ± 5.95 | | 1 | |
| gpu | vkCmdDraw | heavy, blend on, depth off | 5.335 ± 1.41 | vertices: 0.03278 ± 0.00486; pixels: 0.1531 ± 0.0219 | 8 | 47% |
| cpu_record | vkCmdDraw | heavy, blend on, depth off | 22.21 ± 0.503 | vertices: 7.42e-07 ± 7.67e-07; pixels: 3.235e-06 ± 1.28e-06 | 8 | 8% |
| gpu | vkCmdBeginRenderPass+End | clear/dontcare | 527.6 | color attachments: 1526 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | clear/dontcare | 569.6 | color attachments: 1548 | 2 | 0% |
| gpu | vkCmdPipelineBarrier2 | memory transfer->fragment, sync2 | 0.24 ± 0.0086 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory transfer->fragment, sync2 | 92.62 ± 2.07 | | 1 | |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | reset, transfer->transfer, sync2 | 281.5 ± 10.8 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | reset, transfer->transfer, sync2 | 29.89 ± 1.74 | | 1 | |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait, transfer->transfer, sync2 | 1430 ± 19 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait, transfer->transfer, sync2 | 156.4 ± 1.38 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer barriers | 0.2619 ± 0.003 | buffer barriers: 0.0006458 ± 0.000368 | 5 | 2% |
| cpu_record | vkCmdPipelineBarrier2 | buffer barriers | 68.44 ± 1.98 | buffer barriers: 14.41 ± 0.469 | 5 | 3% |
| gpu | vkCmdDraw | trivial, blend off, depth off | 8.257 ± 3.32 | vertices: 0.03503 ± 0.00684; pixels: 0.002877 ± 0.00084 | 8 | 66% |
| cpu_record | vkCmdDraw | trivial, blend off, depth off | 21.71 ± 0.175 | vertices: 1.006e-06 ± 2.64e-07; pixels: 6.195e-07 ± 4.35e-07 | 8 | 2% |
| gpu | pair copy+copy | one call, two regions | 196.4 ± 61.6 | bytes: 0.0008889 ± 0.000353 | 4 | 41% |
| cpu_record | pair copy+copy | one call, two regions | 620.4 ± 103 | bytes: 2.224e-05 ± 2.9e-05 | 4 | 25% |
| gpu | vkCmdBindDescriptorSets | +draw | 6.65 ± 0.682 | sets: 0.5371 ± 0.263 | 4 | 8% |
| cpu_record | vkCmdBindDescriptorSets | +draw | 47.38 ± 0.288 | sets: 6.583 ± 0.115 | 4 | 0% |
| gpu | vkCmdBeginRendering+End | load/store | 53.13 ± 0.00671 | color attachments: 56.64 ± 0.00334 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | load/store | 180.3 ± 10.3 | color attachments: 53.33 ± 4.44 | 4 | 3% |
| gpu | vkCmdBeginRendering+End | dontcare/dontcare | 53.11 ± 0.0897 | color attachments: 56.66 ± 0.0447 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | dontcare/dontcare | 180.1 ± 12 | color attachments: 52.91 ± 5.16 | 4 | 3% |
| gpu | vkCmdCopyBuffer | src device-local | 131.2 ± 41.1 | bytes: 0.0009405 ± 0.00041 | 6 | 74% |
| cpu_record | vkCmdCopyBuffer | src device-local | 419.1 ± 0.699 | bytes: 1.954e-07 ± 2.61e-08 | 6 | 0% |
| gpu | vkCmdSetDepthCompareOp | alternate values, +draw(3, 1px) [trivial dynamic] | 8.46 ± 0.0215 | | 1 | |
| cpu_record | vkCmdSetDepthCompareOp | alternate values, +draw(3, 1px) [trivial dynamic] | 80.77 ± 5.14 | | 1 | |
| gpu | vkCmdDraw | medium, blend on, depth on | 8.438 ± 1.51 | vertices: 0.03641 ± 0.00336; pixels: 0.009458 ± 0.00111 | 8 | 25% |
| cpu_record | vkCmdDraw | medium, blend on, depth on | 21.85 ± 0.189 | vertices: 7.485e-07 ± 2.82e-07; pixels: 5.084e-07 ± 4.67e-07 | 8 | 2% |
| gpu | pair barrier+copy | copy 256KiB; barrier transfer->transfer | 1313 ± 8.9 | | 1 | |
| cpu_record | pair barrier+copy | copy 256KiB; barrier transfer->transfer | 594 ± 4.84 | | 1 | |
| gpu | vkCmdSetColorWriteMaskEXT | alternate values [trivial dynamic] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdSetColorWriteMaskEXT | alternate values [trivial dynamic] | 7.97 ± 0.0129 | | 1 | |
| gpu | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->general, sync1 | 0.18 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->general, sync1 | 167.2 ± 6.35 | | 1 | |
| gpu | vkCmdDraw | trivial, blend on, depth off | 5.367 ± 1.25 | vertices: 0.03412 ± 0.00395; pixels: 0.00956 ± 0.00142 | 8 | 42% |
| cpu_record | vkCmdDraw | trivial, blend on, depth off | 21.65 ± 0.17 | vertices: 8.947e-07 ± 2.56e-07; pixels: 8.601e-07 ± 4.25e-07 | 8 | 2% |
| gpu | vkCmdDraw | medium, blend on, depth off | 8.264 ± 1.11 | vertices: 0.03291 ± 0.00225; pixels: 0.009407 ± 0.000806 | 8 | 22% |
| cpu_record | vkCmdDraw | medium, blend on, depth off | 21.92 ± 0.0741 | vertices: 8.435e-07 ± 1.11e-07; pixels: 1.31e-07 ± 1.83e-07 | 8 | 1% |
| gpu | vkCmdDraw | heavy, blend off, depth off | 8.33 ± 2.25 | vertices: 0.03253 ± 0.00499; pixels: 0.153 ± 0.0224 | 8 | 48% |
| cpu_record | vkCmdDraw | heavy, blend off, depth off | 21.44 ± 0.725 | vertices: 2.694e-06 ± 1.17e-06; pixels: 5.346e-06 ± 1.88e-06 | 8 | 8% |
| gpu | vkCmdBeginRenderPass+End | load/store | 52.4 | color attachments: 56.86 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | load/store | 275.8 | color attachments: 113.6 | 2 | 0% |
| gpu | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial] | 5.93 ± 1.31 | | 1 | |
| cpu_record | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial] | 22.71 ± 1.16 | | 1 | |
| gpu | vkCmdPushConstants | alone | 0 ± 0 | bytes: 0 ± 0 | 4 | 0% |
| cpu_record | vkCmdPushConstants | alone | 10.76 ± 1.04 | bytes: 0.04912 ± 0.0186 | 4 | 13% |
| gpu | vkCmdSetDepthBias | alternate values, +draw(3, 1px) [trivial dynamic] | 145 ± 24.2 | | 1 | |
| cpu_record | vkCmdSetDepthBias | alternate values, +draw(3, 1px) [trivial dynamic] | 65.78 ± 0.907 | | 1 | |
| gpu | vkCmdBlitImage | rgba8, nearest | 2677 ± 7.18 | | 1 | |
| cpu_record | vkCmdBlitImage | rgba8, nearest | 1961 ± 6.78 | | 1 | |
| gpu | vkCmdBeginRendering+End | load/dontcare | 53.05 ± 0.136 | color attachments: 56.69 ± 0.0679 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | load/dontcare | 179.2 ± 12.7 | color attachments: 53.27 ± 5.46 | 4 | 4% |
| gpu | vkCmdBindVertexBuffers | 1 binding, alternate buffers, +draw(3, 1px) [trivial] | 6.2 ± 1.31 | | 1 | |
| cpu_record | vkCmdBindVertexBuffers | 1 binding, alternate buffers, +draw(3, 1px) [trivial] | 42.42 ± 1.56 | | 1 | |
| gpu | vkCmdBeginRenderPass+End | clear/store | 531.8 | color attachments: 1520 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | clear/store | 578.9 | color attachments: 1545 | 2 | 0% |
| gpu | pair clear+draw | pass(load) + draw [trivial] | 1247 ± 24.5 | | 1 | |
| cpu_record | pair clear+draw | pass(load) + draw [trivial] | 636.3 ± 4.56 | | 1 | |
| gpu | vkCmdPipelineBarrier | image 1024 d32 depth-attachment<->shader-read, sync1 | 0.16 ± 0 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 1024 d32 depth-attachment<->shader-read, sync1 | 186.1 ± 4.72 | | 1 | |
| gpu | vkCmdSetDepthTestEnable | alternate values [trivial dynamic] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdSetDepthTestEnable | alternate values [trivial dynamic] | 5.94 ± 0.215 | | 1 | |
| gpu | pair barrier+copy | copy 4KiB; barrier transfer->transfer | 1074 ± 7.82 | | 1 | |
| cpu_record | pair barrier+copy | copy 4KiB; barrier transfer->transfer | 595.1 ± 4.71 | | 1 | |
| gpu | pair barrier+barrier | copy 256KiB; one barrier with both (merged) | 1318 ± 0.202 | | 1 | |
| cpu_record | pair barrier+barrier | copy 256KiB; one barrier with both (merged) | 613 ± 4.69 | | 1 | |
| gpu | vkCmdDraw | heavy, blend on, depth on | 8.466 ± 2.49 | vertices: 0.03599 ± 0.00612; pixels: 0.1507 ± 0.0245 | 8 | 46% |
| cpu_record | vkCmdDraw | heavy, blend on, depth on | 21.45 ± 0.822 | vertices: 2.55e-06 ± 1.32e-06; pixels: 5.403e-06 ± 2.12e-06 | 8 | 8% |
| gpu | pair copy+copy | two calls, disjoint | 266.6 ± 83.9 | bytes: 0.000795 ± 0.000365 | 4 | 47% |
| cpu_record | pair copy+copy | two calls, disjoint | 656.7 ± 124 | bytes: 2.81e-05 ± 3.58e-05 | 4 | 27% |
| gpu | vkCmdPipelineBarrier2 | image 1024 rgba8 undefined->color-attachment (discard), sync2 | 728.4 ± 0.211 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 1024 rgba8 undefined->color-attachment (discard), sync2 | 661 ± 8.29 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | set, transfer->transfer, sync1 | 266 ± 11.1 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | set, transfer->transfer, sync1 | 35.31 ± 0.976 | | 1 | |
| gpu | vkCmdSetDepthWriteEnable | alternate values [trivial dynamic] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdSetDepthWriteEnable | alternate values [trivial dynamic] | 5.66 ± 0.138 | | 1 | |
| gpu | vkCmdDrawIndirect | half the target | 11.18 ± 2.42 | draws: 1189 ± 1.24 | 4 | 0% |
| cpu_record | vkCmdDrawIndirect | half the target | 28.06 ± 0.793 | draws: 0.0683 ± 0.0262 | 4 | 4% |
| gpu | vkCmdDispatch | trivial | 10.56 ± 2.76 | groups of 64: 0.5533 ± 0.0916 | 4 | 35% |
| cpu_record | vkCmdDispatch | trivial | 46.47 ± 0.396 | groups of 64: -1.087e-05 ± 4.81e-05 | 4 | 2% |
| gpu | vkCmdSetScissor | alternate values [trivial dynamic] | 0 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetScissor | alternate values [trivial dynamic] | 11.12 ± 0.426 | | 1 | |
| gpu | reorder copies | copy A 4KiB; barrier; copy B 4KiB; barrier | 2178 ± 14.9 | | 1 | |
| cpu_record | reorder copies | copy A 4KiB; barrier; copy B 4KiB; barrier | 1236 ± 6.53 | | 1 | |
| gpu | vkCmdSetColorBlendEnableEXT | alternate values [trivial dynamic] | 0 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetColorBlendEnableEXT | alternate values [trivial dynamic] | 7.43 ± 0.0043 | | 1 | |
| gpu | vkCmdBlitImage | rgba32f, linear | 6091 | dst pixels: 0.01825 | 2 | 0% |
| cpu_record | vkCmdBlitImage | rgba32f, linear | 1962 | dst pixels: 1.677e-05 | 2 | 0% |
| gpu | vkCmdDraw | medium, blend off, depth off | 8.443 ± 1.49 | vertices: 0.03689 ± 0.00334; pixels: 0.008453 ± 0.000986 | 8 | 24% |
| cpu_record | vkCmdDraw | medium, blend off, depth off | 22.09 ± 0.127 | vertices: 5.622e-07 ± 1.88e-07; pixels: 3.048e-07 ± 3.14e-07 | 8 | 2% |
| gpu | vkCmdBindVertexBuffers | 1 binding, alternate buffers [trivial] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindVertexBuffers | 1 binding, alternate buffers [trivial] | 19.52 ± 0.804 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image barriers | 0.18 ± 1.18e-16 | image barriers: 0 ± 4.45e-17 | 3 | 0% |
| cpu_record | vkCmdPipelineBarrier2 | image barriers | 90.71 ± 0.445 | image barriers: 65.96 ± 0.234 | 3 | 0% |
| gpu | pair dispatch+barrier | dispatch 1 groups of 64; barrier compute->compute [medium] | 849.4 ± 15.4 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 1 groups of 64; barrier compute->compute [medium] | 180.6 ± 4.49 | | 1 | |
| gpu | pair clear+draw | pass(load op clear), no draw [trivial] | 2052 ± 1.49 | | 1 | |
| cpu_record | pair clear+draw | pass(load op clear), no draw [trivial] | 1984 ± 4.93 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch state depth off<->on, +draw(3, 1px) [trivial] | 447.9 ± 0.628 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state depth off<->on, +draw(3, 1px) [trivial] | 450.3 ± 2.4 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | reset, transfer->transfer, sync1 | 268.3 ± 10.7 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | reset, transfer->transfer, sync1 | 26.96 ± 1.17 | | 1 | |
| gpu | vkCmdBlitImage | rgba8, linear | 1484 | dst pixels: 0.004564 | 2 | 0% |
| cpu_record | vkCmdBlitImage | rgba8, linear | 1963 | dst pixels: 1.322e-06 | 2 | 0% |
| gpu | vkCmdBeginRendering+End | dontcare/store | 52.78 ± 0.189 | color attachments: 56.78 ± 0.094 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | dontcare/store | 175.2 ± 11.6 | color attachments: 54.61 ± 5.01 | 4 | 3% |
| gpu | vkCmdBeginRenderPass+End | load/dontcare | 53.25 | color attachments: 56.52 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | load/dontcare | 280.3 | color attachments: 112.3 | 2 | 0% |
| gpu | vkCmdPipelineBarrier | memory color-attachment->fragment, sync1 | 0.26 ± 0.0086 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory color-attachment->fragment, sync1 | 133 ± 5.71 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->general, sync2 | 0.19 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->general, sync2 | 127.9 ± 1.45 | | 1 | |
| gpu | vkCmdDispatch | medium | 10.56 ± 2.73 | groups of 64: 0.5675 ± 0.0926 | 4 | 34% |
| cpu_record | vkCmdDispatch | medium | 45.71 ± 0.239 | groups of 64: 3.979e-05 ± 2.94e-05 | 4 | 1% |
| gpu | vkCmdCopyBufferToImage | rgba8, src device-local | 339.7 ± 84.6 | bytes: 0.001354 ± 0.000491 | 6 | 77% |
| cpu_record | vkCmdCopyBufferToImage | rgba8, src device-local | 1853 ± 1.82 | bytes: 5.832e-07 ± 6.73e-08 | 6 | 0% |
| gpu | reorder copies | copy A 4MiB; copy B 4MiB; barrier | 1.326e+04 ± 11.5 | | 1 | |
| cpu_record | reorder copies | copy A 4MiB; copy B 4MiB; barrier | 1121 ± 3.35 | | 1 | |
| gpu | reorder copies | copy A 256KiB; copy B 256KiB; barrier | 1932 ± 1.58 | | 1 | |
| cpu_record | reorder copies | copy A 256KiB; copy B 256KiB; barrier | 1110 ± 3.1 | | 1 | |
| gpu | vkCmdSetFrontFace | alternate values [trivial dynamic] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdSetFrontFace | alternate values [trivial dynamic] | 5.6 ± 1.96 | | 1 | |
| gpu | vkCmdBeginRendering+End | clear/store | 152.5 ± 379 | color attachments: 1809 ± 219 | 4 | 13% |
| cpu_record | vkCmdBeginRendering+End | clear/store | 448.7 ± 5.25 | color attachments: 1490 ± 2.9 | 4 | 0% |
| gpu | vkCmdSetDepthCompareOp | alternate values [trivial dynamic] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdSetDepthCompareOp | alternate values [trivial dynamic] | 5.69 ± 0.211 | | 1 | |
| gpu | vkCmdDrawIndexed | 3 vertices, 1px [trivial, blend off, depth off] | 12.39 ± 1.32 | | 1 | |
| cpu_record | vkCmdDrawIndexed | 3 vertices, 1px [trivial, blend off, depth off] | 23.42 ± 0.903 | | 1 | |
| gpu | pair dispatch+barrier | dispatch 16 groups of 64; barrier compute->compute [medium] | 643.4 ± 18.8 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 16 groups of 64; barrier compute->compute [medium] | 178.8 ± 2.95 | | 1 | |
| gpu | pair barrier+barrier | copy 64B; barrier t->t; barrier color->fragment (two calls) | 1075 ± 2.94 | | 1 | |
| cpu_record | pair barrier+barrier | copy 64B; barrier t->t; barrier color->fragment (two calls) | 691.6 ± 3.27 | | 1 | |
| gpu | vkCmdDrawIndexedIndirect | 1px | 77.19 ± 7.1 | draws: 9.659 ± 0.89 | 4 | 10% |
| cpu_record | vkCmdDrawIndexedIndirect | 1px | 25.97 ± 0.532 | draws: 0.01515 ± 0.0164 | 4 | 3% |
| gpu | pair barrier+barrier | copy 64B; one barrier with both (merged) | 1076 ± 3.35 | | 1 | |
| cpu_record | pair barrier+barrier | copy 64B; one barrier with both (merged) | 612.7 ± 5.19 | | 1 | |
| gpu | vkCmdPipelineBarrier | buffer 256B transfer->transfer, sync1 | 0.27 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | buffer 256B transfer->transfer, sync1 | 128.4 ± 6.57 | | 1 | |
| gpu | vkCmdBeginRenderPass+End | dontcare/dontcare | 52.74 | color attachments: 56.8 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | dontcare/dontcare | 279.2 | color attachments: 112.8 | 2 | 0% |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait+reset, transfer->transfer, sync2 | 1558 ± 31.6 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait+reset, transfer->transfer, sync2 | 180.7 ± 0.929 | | 1 | |
| gpu | reorder copies | copy A 4KiB; copy B 4KiB; barrier | 1246 ± 6.86 | | 1 | |
| cpu_record | reorder copies | copy A 4KiB; copy B 4KiB; barrier | 1104 ± 3.3 | | 1 | |
| gpu | vkCmdPipelineBarrier | buffer 64MiB transfer->transfer, sync1 | 0.27 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | buffer 64MiB transfer->transfer, sync1 | 127.8 ± 6.32 | | 1 | |
| gpu | vkCmdBindPipeline | compute, switch trivial<->medium, +dispatch(1) [trivial|medium] | 137.4 ± 22.2 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, switch trivial<->medium, +dispatch(1) [trivial|medium] | 101.7 ± 0.649 | | 1 | |
| gpu | vkCmdBlitImage | rgba8->rgba16f, linear | 9889 ± 11.2 | | 1 | |
| cpu_record | vkCmdBlitImage | rgba8->rgba16f, linear | 1962 ± 8.01 | | 1 | |
| gpu | vkCmdSetDepthTestEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 144.7 ± 15.1 | | 1 | |
| cpu_record | vkCmdSetDepthTestEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 87.62 ± 2.38 | | 1 | |
| gpu | vkCmdDrawIndexedIndirect | half the target | 58.97 ± 39.9 | draws: 1197 ± 20.1 | 4 | 3% |
| cpu_record | vkCmdDrawIndexedIndirect | half the target | 26 ± 0.465 | draws: 0.06318 ± 0.0154 | 4 | 3% |
| gpu | vkCmdBindPipeline | graphics, switch state blend off<->on [trivial] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state blend off<->on [trivial] | 138.9 ± 2.23 | | 1 | |
| gpu | reorder copies | copy A 4MiB; barrier; copy B 4MiB; barrier | 1.436e+04 ± 18.8 | | 1 | |
| cpu_record | reorder copies | copy A 4MiB; barrier; copy B 4MiB; barrier | 1249 ± 9.42 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory all->all, sync1 | 0.28 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory all->all, sync1 | 160.3 ± 6.41 | | 1 | |
| gpu | vkCmdDispatchIndirect | 64 groups of 64 [trivial] | 70.78 ± 11.6 | | 1 | |
| cpu_record | vkCmdDispatchIndirect | 64 groups of 64 [trivial] | 34.85 ± 0.705 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch state depth off<->on [trivial] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state depth off<->on [trivial] | 136.4 ± 3.55 | | 1 | |
| gpu | vkCmdSetBlendConstants | alternate values [trivial dynamic] | 0 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetBlendConstants | alternate values [trivial dynamic] | 10.38 ± 0 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 1024 d32 depth-attachment<->shader-read, sync2 | 0.16 ± 0 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 1024 d32 depth-attachment<->shader-read, sync2 | 146.3 ± 1.53 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, same pipeline again, +draw(3, 1px) [trivial] | 8.45 ± 0.0516 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, same pipeline again, +draw(3, 1px) [trivial] | 147.4 ± 3.89 | | 1 | |
| gpu | vkCmdClearAttachments | depth, in pass | 1674 ± 1.77 | | 1 | |
| cpu_record | vkCmdClearAttachments | depth, in pass | 784.6 ± 2.54 | | 1 | |
| gpu | vkCmdBindPipeline | compute, same pipeline again, +dispatch(1) [trivial] | 20.23 ± 1.4 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, same pipeline again, +dispatch(1) [trivial] | 65.81 ± 1.24 | | 1 | |
| gpu | pair barrier+barrier | copy 256KiB; barrier t->t; barrier color->fragment (two calls) | 1319 ± 1.36 | | 1 | |
| cpu_record | pair barrier+barrier | copy 256KiB; barrier t->t; barrier color->fragment (two calls) | 691.8 ± 3.5 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->transfer-src, sync2 | 0.18 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->transfer-src, sync2 | 128.7 ± 0.761 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer 64MiB transfer->transfer, sync2 | 0.27 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | buffer 64MiB transfer->transfer, sync2 | 95.25 ± 1.8 | | 1 | |
| gpu | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate, +draw(3, 1px) [trivial] | 8.44 ± 1.31 | | 1 | |
| cpu_record | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate, +draw(3, 1px) [trivial] | 44.89 ± 3.57 | | 1 | |
| gpu | vkCmdPipelineBarrier | execution only all->all, sync1 | 0.16 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | execution only all->all, sync1 | 128.8 ± 5.55 | | 1 | |
| gpu | vkCmdPushConstants | +draw | 21.89 ± 1.74 | bytes: -0.04559 ± 0.0186 | 3 | 7% |
| cpu_record | vkCmdPushConstants | +draw | 68.48 ± 0.136 | bytes: 0.0007596 ± 0.00164 | 3 | 0% |
| gpu | vkCmdClearDepthStencilImage | depth d32 1024x1024 | 218.8 ± 0.486 | | 1 | |
| cpu_record | vkCmdClearDepthStencilImage | depth d32 1024x1024 | 859.4 ± 5.92 | | 1 | |
| gpu | vkCmdSetViewport | alternate values [trivial dynamic] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdSetViewport | alternate values [trivial dynamic] | 18.28 ± 1.38 | | 1 | |
| gpu | pair clear+draw | pass(dontcare) + draw [trivial] | 1204 ± 26.4 | | 1 | |
| cpu_record | pair clear+draw | pass(dontcare) + draw [trivial] | 634.2 ± 2.47 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, load/store | 214.8 ± 0.567 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, load/store | 278.1 ± 3.96 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory compute->compute (same stage), sync1 | 0.08 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory compute->compute (same stage), sync1 | 133 ± 5.49 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, same pipeline again [trivial] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, same pipeline again [trivial] | 61.99 ± 2.55 | | 1 | |
| gpu | vkCmdSetCullMode | alternate values [trivial dynamic] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdSetCullMode | alternate values [trivial dynamic] | 5.94 ± 0.215 | | 1 | |
| gpu | pair barrier+barrier | copy 4KiB; one barrier with both (merged) | 1075 ± 2.76 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4KiB; one barrier with both (merged) | 613.1 ± 3.8 | | 1 | |
| gpu | vkCmdDispatch | 1 group, alone (the +dispatch baseline) [trivial] | 9.92 ± 1.29 | | 1 | |
| cpu_record | vkCmdDispatch | 1 group, alone (the +dispatch baseline) [trivial] | 46.36 ± 0.701 | | 1 | |
| gpu | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets [trivial] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets [trivial] | 14.33 ± 0.426 | | 1 | |
| gpu | vkCmdClearAttachments | color, in pass | 230.7 | pixels: 0.001738 | 2 | 0% |
| cpu_record | vkCmdClearAttachments | color, in pass | 912.9 | pixels: 0.000618 | 2 | 0% |
| gpu | pair clear+draw | pass(load op clear) + draw [trivial] | 5178 ± 13.6 | | 1 | |
| cpu_record | pair clear+draw | pass(load op clear) + draw [trivial] | 2413 ± 8.24 | | 1 | |
| gpu | reorder copies | copy A 64B; copy B 64B; barrier | 1427 ± 6.07 | | 1 | |
| cpu_record | reorder copies | copy A 64B; copy B 64B; barrier | 718.9 ± 2.05 | | 1 | |
| gpu | vkCmdBindIndexBuffer | uint32, alternate offsets, +draw(3, 1px) [trivial] | 7.19 ± 1.39 | | 1 | |
| cpu_record | vkCmdBindIndexBuffer | uint32, alternate offsets, +draw(3, 1px) [trivial] | 26.34 ± 1.49 | | 1 | |
| gpu | vkCmdDrawIndexed | 98304 vertices, half the target [trivial, blend off, depth off] | 1.461e+04 ± 145 | | 1 | |
| cpu_record | vkCmdDrawIndexed | 98304 vertices, half the target [trivial, blend off, depth off] | 23.69 ± 0.95 | | 1 | |
| gpu | pair clear+draw | clear-image + barriers + pass(load) + draw [trivial] | 5326 ± 1.96 | | 1 | |
| cpu_record | pair clear+draw | clear-image + barriers + pass(load) + draw [trivial] | 3087 ± 4.08 | | 1 | |
| gpu | vkCmdSetStencilReference | alternate values, +draw(3, 1px) [trivial dynamic] | 8.45 ± 1.43 | | 1 | |
| cpu_record | vkCmdSetStencilReference | alternate values, +draw(3, 1px) [trivial dynamic] | 24.64 ± 0.942 | | 1 | |
| gpu | vkCmdBeginRendering+End | only depth d32 1024, clear/store | 1767 ± 0.507 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | only depth d32 1024, clear/store | 882.5 ± 7.38 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | execution only all->all, sync2 | 0.12 ± 0.0215 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | execution only all->all, sync2 | 89.67 ± 2.23 | | 1 | |
| gpu | pair dispatch+barrier | dispatch 64 groups of 64; barrier compute->compute [medium] | 670.4 ± 44.9 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 64 groups of 64; barrier compute->compute [medium] | 179.4 ± 3.43 | | 1 | |
| gpu | vkCmdBindPipeline | compute, switch trivial<->medium [trivial|medium] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, switch trivial<->medium [trivial|medium] | 16.63 ± 4.11 | | 1 | |
| gpu | vkCmdSetColorBlendEnableEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 150.6 ± 0.211 | | 1 | |
| cpu_record | vkCmdSetColorBlendEnableEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 233.4 ± 2.45 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory compute->indirect+vertex-input, sync2 | 0.11 ± 0.0086 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory compute->indirect+vertex-input, sync2 | 93.85 ± 4.29 | | 1 | |
| gpu | vkCmdSetColorWriteMaskEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 147.1 ± 2.88 | | 1 | |
| cpu_record | vkCmdSetColorWriteMaskEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 273.5 ± 2.88 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory color-attachment->fragment, sync2 | 0.24 ± 0.0172 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory color-attachment->fragment, sync2 | 91.39 ± 4.24 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch state blend off<->on, +draw(3, 1px) [trivial] | 477.8 ± 0.0903 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state blend off<->on, +draw(3, 1px) [trivial] | 504 ± 3.19 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth, clear/store, +draw(3, half the target) | 6589 ± 7.91 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth, clear/store, +draw(3, half the target) | 2993 ± 8.93 | | 1 | |
| gpu | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets, +draw(3, 1px) [trivial] | 8.45 ± 0.752 | | 1 | |
| cpu_record | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets, +draw(3, 1px) [trivial] | 79.7 ± 1.71 | | 1 | |
| gpu | pair clear+draw | pass(load) + vkCmdClearAttachments + draw [trivial] | 5152 ± 17.2 | | 1 | |
| cpu_record | pair clear+draw | pass(load) + vkCmdClearAttachments + draw [trivial] | 2409 ± 8.49 | | 1 | |
| gpu | vkCmdSetDepthWriteEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 7.87 ± 0.714 | | 1 | |
| cpu_record | vkCmdSetDepthWriteEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 80.47 ± 1.99 | | 1 | |
| gpu | vkCmdPipelineBarrier | buffer 64MiB transfer->compute, sync1 | 0.24 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | buffer 64MiB transfer->compute, sync1 | 130.9 ± 6.34 | | 1 | |
| gpu | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets [trivial] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets [trivial] | 44.07 ± 0.421 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory transfer->transfer (same stage), sync2 | 0.26 ± 0.0172 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory transfer->transfer (same stage), sync2 | 90.89 ± 2.76 | | 1 | |
| gpu | vkCmdBlitImage | rgba16f, linear | 2717 | dst pixels: 0.009612 | 2 | 0% |
| cpu_record | vkCmdBlitImage | rgba16f, linear | 1956 | dst pixels: 1.138e-05 | 2 | 0% |
| gpu | pair barrier+barrier | copy 4MiB; barrier t->t; barrier color->fragment (two calls) | 7205 ± 24.1 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4MiB; barrier t->t; barrier color->fragment (two calls) | 697.7 ± 2.3 | | 1 | |
| gpu | vkCmdBindIndexBuffer | uint32, alternate offsets [trivial] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindIndexBuffer | uint32, alternate offsets [trivial] | 5.96 ± 1.37 | | 1 | |
| gpu | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate [trivial] | 0 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate [trivial] | 9.47 ± 0.181 | | 1 | |
| gpu | pair dispatch+barrier | dispatch 1024 groups of 64; barrier compute->compute [medium] | 1135 ± 25.5 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 1024 groups of 64; barrier compute->compute [medium] | 181.6 ± 3.93 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory transfer->fragment, sync1 | 0.25 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory transfer->fragment, sync1 | 132.2 ± 5.2 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | set+wait+reset, transfer->transfer, sync1 | 1558 ± 31.6 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | set+wait+reset, transfer->transfer, sync1 | 294.2 ± 5.43 | | 1 | |
| gpu | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial dynamic] | 6.32 ± 1.42 | | 1 | |
| cpu_record | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial dynamic] | 21.42 ± 0.512 | | 1 | |
| gpu | pair barrier+barrier | idle: barrier t->t; barrier color->fragment (two calls) | 0.27 ± 0.0043 | | 1 | |
| cpu_record | pair barrier+barrier | idle: barrier t->t; barrier color->fragment (two calls) | 187.1 ± 5.58 | | 1 | |
| gpu | vkCmdSetBlendConstants | alternate values, +draw(3, 1px) [trivial dynamic] | 144.9 ± 23.3 | | 1 | |
| cpu_record | vkCmdSetBlendConstants | alternate values, +draw(3, 1px) [trivial dynamic] | 61.03 ± 1.96 | | 1 | |
| gpu | pair barrier+copy | copy 64B; barrier transfer->transfer | 1070 ± 4.51 | | 1 | |
| cpu_record | pair barrier+copy | copy 64B; barrier transfer->transfer | 598.5 ± 5.21 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer 256B transfer->transfer, sync2 | 0.26 ± 0.0172 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | buffer 256B transfer->transfer, sync2 | 94.84 ± 1.57 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory compute->compute (same stage), sync2 | 0.09 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory compute->compute (same stage), sync2 | 91.38 ± 3.24 | | 1 | |
| gpu | reorder copies | copy A 256KiB; barrier; copy B 256KiB; barrier | 2631 ± 2.12 | | 1 | |
| cpu_record | reorder copies | copy A 256KiB; barrier; copy B 256KiB; barrier | 1239 ± 8.74 | | 1 | |
| gpu | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets, +draw(3, 1px) [trivial] | 8.45 ± 1.23 | | 1 | |
| cpu_record | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets, +draw(3, 1px) [trivial] | 54.29 ± 1.62 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | set+wait, transfer->transfer, sync1 | 1457 ± 19 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | set+wait, transfer->transfer, sync1 | 269.7 ± 4.88 | | 1 | |
| gpu | vkCmdSetDepthBias | alternate values [trivial dynamic] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdSetDepthBias | alternate values [trivial dynamic] | 12.1 ± 0 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory transfer->transfer (same stage), sync1 | 0.27 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory transfer->transfer (same stage), sync1 | 129.3 ± 5.2 | | 1 | |
| gpu | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets, +draw(3, 1px) [trivial] | 32.46 ± 3.59 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets, +draw(3, 1px) [trivial] | 70.64 ± 0.365 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer 64MiB transfer->compute, sync2 | 0.24 ± 0.0172 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | buffer 64MiB transfer->compute, sync2 | 94.35 ± 3.16 | | 1 | |
| gpu | pair barrier+copy | copy 4MiB; barrier transfer->transfer | 7211 ± 26.6 | | 1 | |
| cpu_record | pair barrier+copy | copy 4MiB; barrier transfer->transfer | 601.9 ± 3.68 | | 1 | |
| gpu | pair barrier+barrier | copy 4MiB; one barrier with both (merged) | 7188 ± 25.8 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4MiB; one barrier with both (merged) | 616 ± 3.27 | | 1 | |
| gpu | vkCmdSetStencilReference | alternate values [trivial dynamic] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdSetStencilReference | alternate values [trivial dynamic] | 5.76 ± 0.0774 | | 1 | |
| gpu | pair barrier+barrier | idle: one barrier with both (merged) | 0.27 ± 0.0043 | | 1 | |
| cpu_record | pair barrier+barrier | idle: one barrier with both (merged) | 116.3 ± 1.82 | | 1 | |
| gpu | reorder copies | copy A 64B; barrier; copy B 64B; barrier | 1808 ± 14.1 | | 1 | |
| cpu_record | reorder copies | copy A 64B; barrier; copy B 64B; barrier | 847.4 ± 3.48 | | 1 | |
| gpu | pair barrier+barrier | copy 4KiB; barrier t->t; barrier color->fragment (two calls) | 1075 ± 3.83 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4KiB; barrier t->t; barrier color->fragment (two calls) | 690.6 ± 4.05 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, clear/store | 2477 ± 2.41 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, clear/store | 2569 ± 7.79 | | 1 | |
| gpu | vkCmdSetScissor | alternate values, +draw(3, 1px) [trivial dynamic] | 144.8 ± 0.103 | | 1 | |
| cpu_record | vkCmdSetScissor | alternate values, +draw(3, 1px) [trivial dynamic] | 73.25 ± 2.64 | | 1 | |
| gpu | vkCmdBindDescriptorSets | compute, 1 set, alternate [trivial] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | compute, 1 set, alternate [trivial] | 17.68 ± 0.0387 | | 1 | |
| gpu | vkCmdSetViewport | alternate values, +draw(3, 1px) [trivial dynamic] | 152.2 ± 14.2 | | 1 | |
| cpu_record | vkCmdSetViewport | alternate values, +draw(3, 1px) [trivial dynamic] | 107.4 ± 1 | | 1 | |
| gpu | vkCmdBindPipeline | compute, same pipeline again [trivial] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, same pipeline again [trivial] | 8.75 ± 0.808 | | 1 | |
| gpu | vkCmdPipelineBarrier | image 1024 rgba8 color-attachment<->shader-read, sync1 | 0.18 ± 0 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 1024 rgba8 color-attachment<->shader-read, sync1 | 212.3 ± 3.07 | | 1 | |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | set, transfer->transfer, sync2 | 276.5 ± 10.6 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | set, transfer->transfer, sync2 | 34.34 ± 1.46 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth, dontcare/store, +draw(3, half the target) | 1211 ± 29.2 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth, dontcare/store, +draw(3, half the target) | 630.9 ± 4.93 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch shaders trivial<->medium, +draw(3, 1px) [trivial|medium] | 475.5 ± 0.258 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch shaders trivial<->medium, +draw(3, 1px) [trivial|medium] | 454.6 ± 3.8 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch shaders trivial<->medium [trivial|medium] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch shaders trivial<->medium [trivial|medium] | 140 ± 2.73 | | 1 | |
| gpu | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets [trivial] | 0 ± 0 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets [trivial] | 25.85 ± 0.563 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory all->all, sync2 | 0.28 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory all->all, sync2 | 122.2 ± 2.41 | | 1 | |
| gpu | vkCmdSetCullMode | alternate values, +draw(3, 1px) [trivial dynamic] | 144.6 ± 21.8 | | 1 | |
| cpu_record | vkCmdSetCullMode | alternate values, +draw(3, 1px) [trivial dynamic] | 80.28 ± 2.37 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory compute->indirect+vertex-input, sync1 | 0.11 ± 0 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory compute->indirect+vertex-input, sync1 | 130.4 ± 5.31 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth, load/store, +draw(3, half the target) | 1250 ± 30.8 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth, load/store, +draw(3, half the target) | 626.2 ± 0.593 | | 1 | |
| gpu | vkCmdSetFrontFace | alternate values, +draw(3, 1px) [trivial dynamic] | 144.1 ± 21.2 | | 1 | |
| cpu_record | vkCmdSetFrontFace | alternate values, +draw(3, 1px) [trivial dynamic] | 78.1 ± 2.03 | | 1 | |
| cpu | vkQueueSubmit | empty | 1.05e+04 ± 327 | command buffers: 672.2 ± 30.1 | 7 | 6% |
| cpu | vkQueueSubmit | fill64 | 1.081e+04 ± 231 | command buffers: 684.6 ± 21.1 | 7 | 4% |
| cpu | vkQueueSubmit2 | empty | 1.004e+04 ± 224 | command buffers: 695.1 ± 21.3 | 7 | 5% |
| cpu | vkQueueSubmit2 | fill64 | 1.136e+04 ± 149 | command buffers: 693.2 ± 13.4 | 7 | 3% |
| cpu | vkQueueSubmit2 | 1 command buffer empty, timeline signal | 1.195e+04 ± 631 | | 1 | |
| cpu | vkWaitForFences | signaled fence | 1243 ± 6.46 | | 1 | |
| cpu | vkGetFenceStatus | signaled fence | 1177 ± 8.4 | | 1 | |
| cpu | vkResetFences | unsignaled fence | 951.2 ± 3.4 | | 1 | |
| cpu | vkGetSemaphoreCounterValue | timeline | 1028 ± 7.24 | | 1 | |
| cpu | vkWaitSemaphores | value reached | 1314 ± 8.7 | | 1 | |
| cpu | vkSignalSemaphore | host signal | 1533 ± 16.2 | | 1 | |
| cpu | vkWaitForFences | submit+wait round trip | 3.66e+04 ± 2.38e+03 | | 1 | |
| cpu | vkWaitSemaphores | submit+wait round trip | 3.814e+04 ± 2.29e+03 | | 1 | |
| cpu | vkQueueWaitIdle | submit+wait round trip | 3.698e+04 ± 2.18e+03 | | 1 | |
