| metric | command | group | A | per category | points | worst residual |
|---|---|---|---|---|---|---|
| gpu | vkCmdClearColorImage | color | 1515 ± 101 | bytes: 0.01074 ± 0.000122 | 5 | 3% |
| cpu_record | vkCmdClearColorImage | color | 3529 ± 44.7 | bytes: 1.438e-05 ± 1.69e-06 | 5 | 3% |
| gpu | vkCmdBindDescriptorSets | alone | -0.02 ± 1.8e-17 | sets: 0 ± 6.58e-18 | 4 | 0% |
| cpu_record | vkCmdBindDescriptorSets | alone | 19.45 ± 0.0874 | sets: 10.93 ± 0.0404 | 4 | 0% |
| gpu | vkCmdDraw | trivial, blend on, depth on | 32.98 ± 13.6 | vertices: 0.1827 ± 0.0404; pixels: 0.09633 ± 0.0248 | 8 | 64% |
| cpu_record | vkCmdDraw | trivial, blend on, depth on | 78.08 ± 7.7 | vertices: 4.97e-05 ± 1.65e-05; pixels: 4.658e-05 ± 2.2e-05 | 8 | 18% |
| gpu | vkCmdDraw | medium, blend off, depth on | 35.75 ± 17.2 | vertices: 0.1815 ± 0.0476; pixels: 0.1261 ± 0.0399 | 8 | 63% |
| cpu_record | vkCmdDraw | medium, blend off, depth on | 78.79 ± 7.15 | vertices: 4.733e-05 ± 1.52e-05; pixels: 4.942e-05 ± 2.07e-05 | 8 | 18% |
| gpu | vkCmdBindDescriptorSets | compute, 1 set, alternate, +dispatch(1) [trivial] | 31.93 ± 0.49 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | compute, 1 set, alternate, +dispatch(1) [trivial] | 127.2 ± 8.78 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 1024 rgba8 color-attachment<->shader-read, sync2 | 0.28 ± 0.0129 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 1024 rgba8 color-attachment<->shader-read, sync2 | 248.2 ± 0.86 | | 1 | |
| gpu | vkCmdBeginRenderPass+End | dontcare/store | 49.47 | color attachments: 62.98 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | dontcare/store | 466.6 | color attachments: 270.2 | 2 | 0% |
| gpu | vkCmdCopyBufferToImage | rgba8, src host-visible | 336.9 ± 104 | bytes: 0.02121 ± 0.00537 | 6 | 44% |
| cpu_record | vkCmdCopyBufferToImage | rgba8, src host-visible | 3634 ± 17.7 | bytes: 3.082e-05 ± 9.51e-07 | 6 | 2% |
| gpu | vkCmdDrawIndirect | 1px | 36.01 ± 3.57 | draws: 51.69 ± 1.3 | 4 | 4% |
| cpu_record | vkCmdDrawIndirect | 1px | 92.62 ± 10.4 | draws: 0.7779 ± 0.405 | 4 | 22% |
| gpu | vkCmdDraw | trivial, blend off, depth on | 35.61 ± 18.5 | vertices: 0.1844 ± 0.0513; pixels: 0.05226 ± 0.0191 | 8 | 68% |
| cpu_record | vkCmdDraw | trivial, blend off, depth on | 77.94 ± 7.57 | vertices: 4.969e-05 ± 1.62e-05; pixels: 4.644e-05 ± 2.17e-05 | 8 | 19% |
| gpu | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->transfer-src, sync1 | 0.25 ± 0.0301 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->transfer-src, sync1 | 210.8 ± 4.75 | | 1 | |
| gpu | vkCmdDraw | heavy, blend off, depth on | 35.95 ± 12.4 | vertices: 0.1727 ± 0.0351; pixels: 2.309 ± 0.434 | 8 | 60% |
| cpu_record | vkCmdDraw | heavy, blend off, depth on | 76.46 ± 16.6 | vertices: 5.46e-05 ± 4.14e-05; pixels: 0.0002829 ± 8.76e-05 | 8 | 50% |
| gpu | vkCmdBeginRendering+End | clear/dontcare | -243.7 ± 114 | color attachments: 2.697e+04 ± 68.2 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | clear/dontcare | 598.5 ± 18.7 | color attachments: 2318 ± 10.4 | 4 | 0% |
| gpu | vkCmdDispatch | heavy | 69.33 ± 0.982 | groups of 64: 117.9 ± 0.337 | 4 | 1% |
| cpu_record | vkCmdDispatch | heavy | 71.26 ± 8.62 | groups of 64: 0.00612 ± 0.00212 | 4 | 19% |
| gpu | vkCmdBeginRendering+End | only depth d32 1024, load/store | 311.3 ± 14.2 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | only depth d32 1024, load/store | 373.8 ± 7.52 | | 1 | |
| gpu | vkCmdCopyBuffer | src host-visible | 99.12 ± 52.9 | bytes: 0.008665 ± 0.00389 | 6 | 62% |
| cpu_record | vkCmdCopyBuffer | src host-visible | 102.9 ± 42.2 | bytes: 1.064e-05 ± 8e-06 | 6 | 81% |
| gpu | vkCmdPipelineBarrier | image 1024 rgba8 undefined->color-attachment (discard), sync1 | 1750 ± 1.54 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 1024 rgba8 undefined->color-attachment (discard), sync1 | 863.2 ± 21.1 | | 1 | |
| gpu | vkCmdDraw | heavy, blend on, depth off | 32.4 ± 11.1 | vertices: 0.1728 ± 0.0347; pixels: 2.367 ± 0.438 | 8 | 59% |
| cpu_record | vkCmdDraw | heavy, blend on, depth off | 77.96 ± 17.8 | vertices: 5.265e-05 ± 4.35e-05; pixels: 0.0002778 ± 9.23e-05 | 8 | 51% |
| gpu | vkCmdBeginRenderPass+End | clear/dontcare | -306.9 | color attachments: 2.694e+04 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | clear/dontcare | 816.3 | color attachments: 2501 | 2 | 0% |
| gpu | vkCmdPipelineBarrier2 | memory transfer->fragment, sync2 | 0.43 ± 0.0258 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory transfer->fragment, sync2 | 120.1 ± 4.45 | | 1 | |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | reset, transfer->transfer, sync2 | 244.2 ± 14.7 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | reset, transfer->transfer, sync2 | 43.4 ± 1.92 | | 1 | |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait, transfer->transfer, sync2 | 2493 ± 139 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait, transfer->transfer, sync2 | 323.3 ± 7.72 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer barriers | 0.3544 ± 0.0462 | buffer barriers: 0.01438 ± 0.00735 | 5 | 20% |
| cpu_record | vkCmdPipelineBarrier2 | buffer barriers | 103.8 ± 1.87 | buffer barriers: 23.27 ± 0.452 | 5 | 2% |
| gpu | vkCmdDraw | trivial, blend off, depth off | 30.62 ± 13.9 | vertices: 0.1853 ± 0.0445; pixels: 0.05074 ± 0.0153 | 8 | 67% |
| cpu_record | vkCmdDraw | trivial, blend off, depth off | 78.15 ± 7.65 | vertices: 4.969e-05 ± 1.64e-05; pixels: 4.693e-05 ± 2.19e-05 | 8 | 18% |
| gpu | pair copy+copy | one call, two regions | 45.48 ± 86.1 | bytes: 0.01069 ± 0.00705 | 4 | 82% |
| cpu_record | pair copy+copy | one call, two regions | 157.8 ± 101 | bytes: 0.0001191 ± 0.000105 | 4 | 82% |
| gpu | vkCmdBindDescriptorSets | +draw | 36.16 ± 0.0958 | sets: -0.07185 ± 0.0349 | 4 | 0% |
| cpu_record | vkCmdBindDescriptorSets | +draw | 111.7 ± 2.17 | sets: 9.559 ± 0.842 | 4 | 1% |
| gpu | vkCmdBeginRendering+End | load/store | 175.4 ± 79.5 | color attachments: 20.63 ± 31.6 | 4 | 24% |
| cpu_record | vkCmdBeginRendering+End | load/store | 277.4 ± 21.9 | color attachments: 138.1 ± 9.95 | 4 | 4% |
| gpu | vkCmdBeginRendering+End | dontcare/dontcare | 180.1 ± 81.5 | color attachments: 19.37 ± 32.3 | 4 | 25% |
| cpu_record | vkCmdBeginRendering+End | dontcare/dontcare | 269.6 ± 30 | color attachments: 140.5 ± 13.7 | 4 | 6% |
| gpu | vkCmdCopyBuffer | src device-local | 98.36 ± 52 | bytes: 0.008668 ± 0.00386 | 6 | 62% |
| cpu_record | vkCmdCopyBuffer | src device-local | 103.6 ± 42.1 | bytes: 1.064e-05 ± 7.97e-06 | 6 | 79% |
| gpu | vkCmdSetDepthCompareOp | alternate values, +draw(3, 1px) [trivial dynamic] | 36.03 ± 0.0774 | | 1 | |
| cpu_record | vkCmdSetDepthCompareOp | alternate values, +draw(3, 1px) [trivial dynamic] | 151.8 ± 1.76 | | 1 | |
| gpu | vkCmdDraw | medium, blend on, depth on | 35.76 ± 15.2 | vertices: 0.1817 ± 0.0419; pixels: 0.1251 ± 0.0334 | 8 | 62% |
| cpu_record | vkCmdDraw | medium, blend on, depth on | 77.12 ± 7.58 | vertices: 4.88e-05 ± 1.65e-05; pixels: 5.71e-05 ± 2.25e-05 | 8 | 21% |
| gpu | pair barrier+copy | copy 256KiB; barrier transfer->transfer | 8113 ± 23.7 | | 1 | |
| cpu_record | pair barrier+copy | copy 256KiB; barrier transfer->transfer | 745.9 ± 11.9 | | 1 | |
| gpu | vkCmdSetColorWriteMaskEXT | alternate values [trivial dynamic] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetColorWriteMaskEXT | alternate values [trivial dynamic] | 14.33 ± 0.0043 | | 1 | |
| gpu | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->general, sync1 | 0.24 ± 0.0301 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->general, sync1 | 209.4 ± 7.01 | | 1 | |
| gpu | vkCmdDraw | trivial, blend on, depth off | 31.65 ± 13 | vertices: 0.1828 ± 0.0405; pixels: 0.09623 ± 0.0248 | 8 | 64% |
| cpu_record | vkCmdDraw | trivial, blend on, depth off | 77.24 ± 8.1 | vertices: 5.177e-05 ± 1.77e-05; pixels: 5.156e-05 ± 2.35e-05 | 8 | 19% |
| gpu | vkCmdDraw | medium, blend on, depth off | 35.82 ± 14.1 | vertices: 0.1818 ± 0.0389; pixels: 0.1203 ± 0.0294 | 8 | 62% |
| cpu_record | vkCmdDraw | medium, blend on, depth off | 78.14 ± 7.07 | vertices: 4.761e-05 ± 1.52e-05; pixels: 5.46e-05 ± 2.08e-05 | 8 | 17% |
| gpu | vkCmdDraw | heavy, blend off, depth off | 35.8 ± 12.2 | vertices: 0.1726 ± 0.0346; pixels: 2.367 ± 0.437 | 8 | 59% |
| cpu_record | vkCmdDraw | heavy, blend off, depth off | 77.96 ± 17.7 | vertices: 5.183e-05 ± 4.3e-05; pixels: 0.0002803 ± 9.19e-05 | 8 | 51% |
| gpu | vkCmdBeginRenderPass+End | load/store | 49.7 | color attachments: 62.93 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | load/store | 464.9 | color attachments: 270.7 | 2 | 0% |
| gpu | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial] | 35.8 ± 2.5 | | 1 | |
| cpu_record | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial] | 66.83 ± 0.473 | | 1 | |
| gpu | vkCmdPushConstants | alone | -0.02 ± 3.62e-18 | bytes: 0 ± 5.03e-20 | 4 | 0% |
| cpu_record | vkCmdPushConstants | alone | 16.76 ± 0.269 | bytes: 0.03902 ± 0.00423 | 4 | 3% |
| gpu | vkCmdSetDepthBias | alternate values, +draw(3, 1px) [trivial dynamic] | 218 ± 1.53 | | 1 | |
| cpu_record | vkCmdSetDepthBias | alternate values, +draw(3, 1px) [trivial dynamic] | 115.1 ± 2.74 | | 1 | |
| gpu | vkCmdBlitImage | rgba8, nearest | 6.239e+04 ± 6.1 | | 1 | |
| cpu_record | vkCmdBlitImage | rgba8, nearest | 3903 ± 15.5 | | 1 | |
| gpu | vkCmdBeginRendering+End | load/dontcare | 179.8 ± 82.1 | color attachments: 19.4 ± 32.5 | 4 | 25% |
| cpu_record | vkCmdBeginRendering+End | load/dontcare | 274.3 ± 31.9 | color attachments: 138.5 ± 14.5 | 4 | 6% |
| gpu | vkCmdBindVertexBuffers | 1 binding, alternate buffers, +draw(3, 1px) [trivial] | 35.74 ± 0.34 | | 1 | |
| cpu_record | vkCmdBindVertexBuffers | 1 binding, alternate buffers, +draw(3, 1px) [trivial] | 119.1 ± 4.39 | | 1 | |
| gpu | vkCmdBeginRenderPass+End | clear/store | -269 | color attachments: 2.69e+04 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | clear/store | 841.4 | color attachments: 2492 | 2 | 0% |
| gpu | pair clear+draw | pass(load) + draw [trivial] | 2.134e+04 ± 113 | | 1 | |
| cpu_record | pair clear+draw | pass(load) + draw [trivial] | 1114 ± 6.68 | | 1 | |
| gpu | vkCmdPipelineBarrier | image 1024 d32 depth-attachment<->shader-read, sync1 | 0.3 ± 0.0086 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 1024 d32 depth-attachment<->shader-read, sync1 | 220.3 ± 4.78 | | 1 | |
| gpu | vkCmdSetDepthTestEnable | alternate values [trivial dynamic] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetDepthTestEnable | alternate values [trivial dynamic] | 6.93 ± 0.0043 | | 1 | |
| gpu | pair barrier+copy | copy 4KiB; barrier transfer->transfer | 2616 ± 209 | | 1 | |
| cpu_record | pair barrier+copy | copy 4KiB; barrier transfer->transfer | 734.1 ± 20.4 | | 1 | |
| gpu | pair barrier+barrier | copy 256KiB; one barrier with both (merged) | 8326 ± 51.3 | | 1 | |
| cpu_record | pair barrier+barrier | copy 256KiB; one barrier with both (merged) | 780.8 ± 10.3 | | 1 | |
| gpu | vkCmdDraw | heavy, blend on, depth on | 35.97 ± 12.4 | vertices: 0.1726 ± 0.0351; pixels: 2.31 ± 0.434 | 8 | 60% |
| cpu_record | vkCmdDraw | heavy, blend on, depth on | 77.4 ± 17.3 | vertices: 5.462e-05 ± 4.3e-05; pixels: 0.0002806 ± 9.06e-05 | 8 | 50% |
| gpu | pair copy+copy | two calls, disjoint | 45.47 ± 86.1 | bytes: 0.0107 ± 0.00706 | 4 | 82% |
| cpu_record | pair copy+copy | two calls, disjoint | 212.9 ± 127 | bytes: 0.0001253 ± 0.000111 | 4 | 78% |
| gpu | vkCmdPipelineBarrier2 | image 1024 rgba8 undefined->color-attachment (discard), sync2 | 1750 ± 10 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 1024 rgba8 undefined->color-attachment (discard), sync2 | 837.6 ± 6.81 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | set, transfer->transfer, sync1 | 244.1 ± 15.5 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | set, transfer->transfer, sync1 | 60.2 ± 0.228 | | 1 | |
| gpu | vkCmdSetDepthWriteEnable | alternate values [trivial dynamic] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetDepthWriteEnable | alternate values [trivial dynamic] | 6.93 ± 0.0043 | | 1 | |
| gpu | vkCmdDrawIndirect | half the target | -11.44 ± 12 | draws: 2.096e+04 ± 6.21 | 4 | 0% |
| cpu_record | vkCmdDrawIndirect | half the target | 128.5 ± 0.167 | draws: 5.549 ± 0.0122 | 4 | 0% |
| gpu | vkCmdDispatch | trivial | 28.7 ± 0.949 | groups of 64: 2.91 ± 0.0535 | 4 | 3% |
| cpu_record | vkCmdDispatch | trivial | 66.35 ± 6.17 | groups of 64: 0.0012 ± 0.000902 | 4 | 19% |
| gpu | vkCmdSetScissor | alternate values [trivial dynamic] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetScissor | alternate values [trivial dynamic] | 16.31 ± 0.0086 | | 1 | |
| gpu | reorder copies | copy A 4KiB; barrier; copy B 4KiB; barrier | 5965 ± 127 | | 1 | |
| cpu_record | reorder copies | copy A 4KiB; barrier; copy B 4KiB; barrier | 1575 ± 20.5 | | 1 | |
| gpu | vkCmdSetColorBlendEnableEXT | alternate values [trivial dynamic] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetColorBlendEnableEXT | alternate values [trivial dynamic] | 12.85 ± 0.0043 | | 1 | |
| gpu | vkCmdBlitImage | rgba32f, linear | 1.986e+05 | dst pixels: 0.1794 | 2 | 0% |
| cpu_record | vkCmdBlitImage | rgba32f, linear | 3569 | dst pixels: 0.00121 | 2 | 0% |
| gpu | vkCmdDraw | medium, blend off, depth off | 35.9 ± 16.3 | vertices: 0.1817 ± 0.0449; pixels: 0.1258 ± 0.0368 | 8 | 62% |
| cpu_record | vkCmdDraw | medium, blend off, depth off | 79.35 ± 7.01 | vertices: 4.699e-05 ± 1.49e-05; pixels: 5.215e-05 ± 2.04e-05 | 8 | 16% |
| gpu | vkCmdBindVertexBuffers | 1 binding, alternate buffers [trivial] | -0.02 ± 0 | | 1 | |
| cpu_record | vkCmdBindVertexBuffers | 1 binding, alternate buffers [trivial] | 30.15 ± 0.043 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image barriers | 0.1846 ± 0.0608 | image barriers: 0.07511 ± 0.0296 | 3 | 12% |
| cpu_record | vkCmdPipelineBarrier2 | image barriers | 126.8 ± 3.45 | image barriers: 120.2 ± 1.88 | 3 | 1% |
| gpu | pair dispatch+barrier | dispatch 1 groups of 64; barrier compute->compute [medium] | 1115 ± 49.8 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 1 groups of 64; barrier compute->compute [medium] | 301.5 ± 2.2 | | 1 | |
| gpu | pair clear+draw | pass(load op clear), no draw [trivial] | 2.652e+04 ± 19.1 | | 1 | |
| cpu_record | pair clear+draw | pass(load op clear), no draw [trivial] | 3121 ± 16.7 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch state depth off<->on, +draw(3, 1px) [trivial] | 625.3 ± 5.85 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state depth off<->on, +draw(3, 1px) [trivial] | 1080 ± 17.4 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | reset, transfer->transfer, sync1 | 244.2 ± 23.4 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | reset, transfer->transfer, sync1 | 49.11 ± 0.0559 | | 1 | |
| gpu | vkCmdBlitImage | rgba8, linear | 5.113e+04 | dst pixels: 0.04295 | 2 | 0% |
| cpu_record | vkCmdBlitImage | rgba8, linear | 3890 | dst pixels: 3.452e-05 | 2 | 0% |
| gpu | vkCmdBeginRendering+End | dontcare/store | 178.6 ± 78.4 | color attachments: 19.87 ± 31.1 | 4 | 24% |
| cpu_record | vkCmdBeginRendering+End | dontcare/store | 276.4 ± 29.4 | color attachments: 138 ± 13.4 | 4 | 6% |
| gpu | vkCmdBeginRenderPass+End | load/dontcare | 49.33 | color attachments: 63.23 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | load/dontcare | 463.6 | color attachments: 268.8 | 2 | 0% |
| gpu | vkCmdPipelineBarrier | memory color-attachment->fragment, sync1 | 0.46 ± 0.0129 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory color-attachment->fragment, sync1 | 132.5 ± 3.36 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->general, sync2 | 0.29 ± 0.0301 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->general, sync2 | 187.9 ± 6.6 | | 1 | |
| gpu | vkCmdDispatch | medium | 28.92 ± 4.05 | groups of 64: 3.451 ± 0.265 | 4 | 13% |
| cpu_record | vkCmdDispatch | medium | 67.17 ± 5.76 | groups of 64: 0.001109 ± 0.000831 | 4 | 18% |
| gpu | vkCmdCopyBufferToImage | rgba8, src device-local | 334.3 ± 105 | bytes: 0.02112 ± 0.00543 | 6 | 44% |
| cpu_record | vkCmdCopyBufferToImage | rgba8, src device-local | 3636 ± 12.6 | bytes: 3.093e-05 ± 6.81e-07 | 6 | 1% |
| gpu | reorder copies | copy A 4MiB; copy B 4MiB; barrier | 1.939e+05 ± 77.3 | | 1 | |
| cpu_record | reorder copies | copy A 4MiB; copy B 4MiB; barrier | 1420 ± 20.8 | | 1 | |
| gpu | reorder copies | copy A 256KiB; copy B 256KiB; barrier | 1.147e+04 ± 15.2 | | 1 | |
| cpu_record | reorder copies | copy A 256KiB; copy B 256KiB; barrier | 1258 ± 16 | | 1 | |
| gpu | vkCmdSetFrontFace | alternate values [trivial dynamic] | -0.02 ± 0 | | 1 | |
| cpu_record | vkCmdSetFrontFace | alternate values [trivial dynamic] | 6.93 ± 0 | | 1 | |
| gpu | vkCmdBeginRendering+End | clear/store | -274.2 ± 114 | color attachments: 2.698e+04 ± 68.3 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | clear/store | 586.8 ± 8.87 | color attachments: 2329 ± 4.95 | 4 | 0% |
| gpu | vkCmdSetDepthCompareOp | alternate values [trivial dynamic] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetDepthCompareOp | alternate values [trivial dynamic] | 7.42 ± 0.0043 | | 1 | |
| gpu | vkCmdDrawIndexed | 3 vertices, 1px [trivial, blend off, depth off] | 10.56 ± 0.696 | | 1 | |
| cpu_record | vkCmdDrawIndexed | 3 vertices, 1px [trivial, blend off, depth off] | 67.13 ± 1.59 | | 1 | |
| gpu | pair dispatch+barrier | dispatch 16 groups of 64; barrier compute->compute [medium] | 1120 ± 86.5 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 16 groups of 64; barrier compute->compute [medium] | 299.8 ± 12.1 | | 1 | |
| gpu | pair barrier+barrier | copy 64B; barrier t->t; barrier color->fragment (two calls) | 2643 ± 73.8 | | 1 | |
| cpu_record | pair barrier+barrier | copy 64B; barrier t->t; barrier color->fragment (two calls) | 550.1 ± 8.96 | | 1 | |
| gpu | vkCmdDrawIndexedIndirect | 1px | 2.397 ± 6.48 | draws: 54.97 ± 3.31 | 4 | 9% |
| cpu_record | vkCmdDrawIndexedIndirect | 1px | 84.37 ± 9.5 | draws: 0.6654 ± 0.364 | 4 | 22% |
| gpu | pair barrier+barrier | copy 64B; one barrier with both (merged) | 2596 ± 108 | | 1 | |
| cpu_record | pair barrier+barrier | copy 64B; one barrier with both (merged) | 471.9 ± 4.07 | | 1 | |
| gpu | vkCmdPipelineBarrier | buffer 256B transfer->transfer, sync1 | 0.41 ± 0.0258 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | buffer 256B transfer->transfer, sync1 | 146.5 ± 5.56 | | 1 | |
| gpu | vkCmdBeginRenderPass+End | dontcare/dontcare | 49.69 | color attachments: 62.89 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | dontcare/dontcare | 458.1 | color attachments: 273.7 | 2 | 0% |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait+reset, transfer->transfer, sync2 | 2728 ± 104 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait+reset, transfer->transfer, sync2 | 375.8 ± 6.77 | | 1 | |
| gpu | reorder copies | copy A 4KiB; copy B 4KiB; barrier | 3233 ± 296 | | 1 | |
| cpu_record | reorder copies | copy A 4KiB; copy B 4KiB; barrier | 1308 ± 35.8 | | 1 | |
| gpu | vkCmdPipelineBarrier | buffer 64MiB transfer->transfer, sync1 | 0.41 ± 0.0172 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | buffer 64MiB transfer->transfer, sync1 | 142.1 ± 7.22 | | 1 | |
| gpu | vkCmdBindPipeline | compute, switch trivial<->medium, +dispatch(1) [trivial|medium] | 84.05 ± 0.4 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, switch trivial<->medium, +dispatch(1) [trivial|medium] | 151.9 ± 6.03 | | 1 | |
| gpu | vkCmdBlitImage | rgba8->rgba16f, linear | 1.599e+05 ± 174 | | 1 | |
| cpu_record | vkCmdBlitImage | rgba8->rgba16f, linear | 3969 ± 31 | | 1 | |
| gpu | vkCmdSetDepthTestEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 217 ± 1.14 | | 1 | |
| cpu_record | vkCmdSetDepthTestEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 152.7 ± 3.71 | | 1 | |
| gpu | vkCmdDrawIndexedIndirect | half the target | -33 ± 122 | draws: 2.102e+04 ± 62.8 | 4 | 0% |
| cpu_record | vkCmdDrawIndexedIndirect | half the target | 114.2 ± 0.754 | draws: 5.62 ± 0.0583 | 4 | 1% |
| gpu | vkCmdBindPipeline | graphics, switch state blend off<->on [trivial] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state blend off<->on [trivial] | 263.6 ± 9.06 | | 1 | |
| gpu | reorder copies | copy A 4MiB; barrier; copy B 4MiB; barrier | 1.933e+05 ± 80.8 | | 1 | |
| cpu_record | reorder copies | copy A 4MiB; barrier; copy B 4MiB; barrier | 1661 ± 21 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory all->all, sync1 | 0.44 ± 0.0215 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory all->all, sync1 | 177.1 ± 2.17 | | 1 | |
| gpu | vkCmdDispatchIndirect | 64 groups of 64 [trivial] | 222.3 ± 9.95 | | 1 | |
| cpu_record | vkCmdDispatchIndirect | 64 groups of 64 [trivial] | 61.64 ± 2.65 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch state depth off<->on [trivial] | -0.02 ± 0 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state depth off<->on [trivial] | 252.1 ± 7.12 | | 1 | |
| gpu | vkCmdSetBlendConstants | alternate values [trivial dynamic] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetBlendConstants | alternate values [trivial dynamic] | 15.32 ± 0.0043 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 1024 d32 depth-attachment<->shader-read, sync2 | 0.28 ± 0.0172 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 1024 d32 depth-attachment<->shader-read, sync2 | 208.7 ± 6.64 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, same pipeline again, +draw(3, 1px) [trivial] | 36.07 ± 0.086 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, same pipeline again, +draw(3, 1px) [trivial] | 263.6 ± 2.79 | | 1 | |
| gpu | vkCmdClearAttachments | depth, in pass | 1.072e+04 ± 15.7 | | 1 | |
| cpu_record | vkCmdClearAttachments | depth, in pass | 1442 ± 18.3 | | 1 | |
| gpu | vkCmdBindPipeline | compute, same pipeline again, +dispatch(1) [trivial] | 31.57 ± 0.58 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, same pipeline again, +dispatch(1) [trivial] | 100.4 ± 1.61 | | 1 | |
| gpu | pair barrier+barrier | copy 256KiB; barrier t->t; barrier color->fragment (two calls) | 8327 ± 7.06 | | 1 | |
| cpu_record | pair barrier+barrier | copy 256KiB; barrier t->t; barrier color->fragment (two calls) | 893.4 ± 10.6 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->transfer-src, sync2 | 0.25 ± 0.0344 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->transfer-src, sync2 | 188.4 ± 4.09 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer 64MiB transfer->transfer, sync2 | 0.4 ± 0.0258 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | buffer 64MiB transfer->transfer, sync2 | 120.7 ± 5.43 | | 1 | |
| gpu | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate, +draw(3, 1px) [trivial] | 35.96 ± 0.482 | | 1 | |
| cpu_record | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate, +draw(3, 1px) [trivial] | 133.2 ± 1.3 | | 1 | |
| gpu | vkCmdPipelineBarrier | execution only all->all, sync1 | 0.02 ± 0 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | execution only all->all, sync1 | 143.4 ± 6.11 | | 1 | |
| gpu | vkCmdPushConstants | +draw | 44.01 ± 0.169 | bytes: -0.002853 ± 0.00203 | 3 | 0% |
| cpu_record | vkCmdPushConstants | +draw | 160.3 ± 1.14 | bytes: 0.04348 ± 0.0139 | 3 | 1% |
| gpu | vkCmdClearDepthStencilImage | depth d32 1024x1024 | 525.9 ± 0.598 | | 1 | |
| cpu_record | vkCmdClearDepthStencilImage | depth d32 1024x1024 | 1278 ± 18 | | 1 | |
| gpu | vkCmdSetViewport | alternate values [trivial dynamic] | -0.02 ± 0 | | 1 | |
| cpu_record | vkCmdSetViewport | alternate values [trivial dynamic] | 24.98 ± 0.426 | | 1 | |
| gpu | pair clear+draw | pass(dontcare) + draw [trivial] | 2.131e+04 ± 118 | | 1 | |
| cpu_record | pair clear+draw | pass(dontcare) + draw [trivial] | 1124 ± 15.7 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, load/store | 192.2 ± 46.8 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, load/store | 616.3 ± 29.6 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory compute->compute (same stage), sync1 | -0 ± 0.0086 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory compute->compute (same stage), sync1 | 145.2 ± 6.11 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, same pipeline again [trivial] | -0.02 ± 0 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, same pipeline again [trivial] | 115 ± 0.808 | | 1 | |
| gpu | vkCmdSetCullMode | alternate values [trivial dynamic] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetCullMode | alternate values [trivial dynamic] | 6.93 ± 0 | | 1 | |
| gpu | pair barrier+barrier | copy 4KiB; one barrier with both (merged) | 2873 ± 236 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4KiB; one barrier with both (merged) | 786.9 ± 15.5 | | 1 | |
| gpu | vkCmdDispatch | 1 group, alone (the +dispatch baseline) [trivial] | 31.36 ± 2.27 | | 1 | |
| cpu_record | vkCmdDispatch | 1 group, alone (the +dispatch baseline) [trivial] | 63.37 ± 2.3 | | 1 | |
| gpu | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets [trivial] | -0.02 ± 0 | | 1 | |
| cpu_record | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets [trivial] | 23.73 ± 0.0086 | | 1 | |
| gpu | vkCmdClearAttachments | color, in pass | 277.4 | pixels: 0.02524 | 2 | 0% |
| cpu_record | vkCmdClearAttachments | color, in pass | 1760 | pixels: 0.0005976 | 2 | 0% |
| gpu | pair clear+draw | pass(load op clear) + draw [trivial] | 5.085e+04 ± 87.3 | | 1 | |
| cpu_record | pair clear+draw | pass(load op clear) + draw [trivial] | 3911 ± 39.9 | | 1 | |
| gpu | reorder copies | copy A 64B; copy B 64B; barrier | 2476 ± 204 | | 1 | |
| cpu_record | reorder copies | copy A 64B; copy B 64B; barrier | 500.9 ± 21.7 | | 1 | |
| gpu | vkCmdBindIndexBuffer | uint32, alternate offsets, +draw(3, 1px) [trivial] | 35.72 ± 1.16 | | 1 | |
| cpu_record | vkCmdBindIndexBuffer | uint32, alternate offsets, +draw(3, 1px) [trivial] | 82.53 ± 0.628 | | 1 | |
| gpu | vkCmdDrawIndexed | 98304 vertices, half the target [trivial, blend off, depth off] | 1.06e+05 ± 3.3e+03 | | 1 | |
| cpu_record | vkCmdDrawIndexed | 98304 vertices, half the target [trivial, blend off, depth off] | 116.9 ± 9.13 | | 1 | |
| gpu | pair clear+draw | clear-image + barriers + pass(load) + draw [trivial] | 5.172e+04 ± 47.3 | | 1 | |
| cpu_record | pair clear+draw | clear-image + barriers + pass(load) + draw [trivial] | 5232 ± 18.8 | | 1 | |
| gpu | vkCmdSetStencilReference | alternate values, +draw(3, 1px) [trivial dynamic] | 33.67 ± 1.92 | | 1 | |
| cpu_record | vkCmdSetStencilReference | alternate values, +draw(3, 1px) [trivial dynamic] | 74.28 ± 0.486 | | 1 | |
| gpu | vkCmdBeginRendering+End | only depth d32 1024, clear/store | 2280 ± 27.3 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | only depth d32 1024, clear/store | 1349 ± 17.4 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | execution only all->all, sync2 | 0.02 ± 0 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | execution only all->all, sync2 | 132.5 ± 4.66 | | 1 | |
| gpu | pair dispatch+barrier | dispatch 64 groups of 64; barrier compute->compute [medium] | 1423 ± 111 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 64 groups of 64; barrier compute->compute [medium] | 306.4 ± 8.75 | | 1 | |
| gpu | vkCmdBindPipeline | compute, switch trivial<->medium [trivial|medium] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, switch trivial<->medium [trivial|medium] | 23.48 ± 0.318 | | 1 | |
| gpu | vkCmdSetColorBlendEnableEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 378.1 ± 5.31 | | 1 | |
| cpu_record | vkCmdSetColorBlendEnableEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 535.2 ± 2.54 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory compute->indirect+vertex-input, sync2 | 0 ± 0.0086 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory compute->indirect+vertex-input, sync2 | 119.9 ± 3.5 | | 1 | |
| gpu | vkCmdSetColorWriteMaskEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 223.9 ± 1.17 | | 1 | |
| cpu_record | vkCmdSetColorWriteMaskEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 611.2 ± 22.1 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory color-attachment->fragment, sync2 | 0.46 ± 0.0129 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory color-attachment->fragment, sync2 | 123.6 ± 4.9 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch state blend off<->on, +draw(3, 1px) [trivial] | 643.1 ± 3.9 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state blend off<->on, +draw(3, 1px) [trivial] | 1115 ± 19.4 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth, clear/store, +draw(3, half the target) | 5.361e+04 ± 53.7 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth, clear/store, +draw(3, half the target) | 4715 ± 34.7 | | 1 | |
| gpu | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets, +draw(3, 1px) [trivial] | 36.02 ± 0.215 | | 1 | |
| cpu_record | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets, +draw(3, 1px) [trivial] | 165.2 ± 5.96 | | 1 | |
| gpu | pair clear+draw | pass(load) + vkCmdClearAttachments + draw [trivial] | 5.082e+04 ± 14.3 | | 1 | |
| cpu_record | pair clear+draw | pass(load) + vkCmdClearAttachments + draw [trivial] | 3913 ± 25.7 | | 1 | |
| gpu | vkCmdSetDepthWriteEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 35.62 ± 0.327 | | 1 | |
| cpu_record | vkCmdSetDepthWriteEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 152.4 ± 2.11 | | 1 | |
| gpu | vkCmdPipelineBarrier | buffer 64MiB transfer->compute, sync1 | 0.46 ± 0.0258 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | buffer 64MiB transfer->compute, sync1 | 141.2 ± 5.41 | | 1 | |
| gpu | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets [trivial] | -0.02 ± 0 | | 1 | |
| cpu_record | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets [trivial] | 69.7 ± 1.13 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory transfer->transfer (same stage), sync2 | 0.37 ± 0.0387 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory transfer->transfer (same stage), sync2 | 127.5 ± 3.61 | | 1 | |
| gpu | vkCmdBlitImage | rgba16f, linear | 9.978e+04 | dst pixels: 0.08926 | 2 | 0% |
| cpu_record | vkCmdBlitImage | rgba16f, linear | 3924 | dst pixels: 6.48e-05 | 2 | 0% |
| gpu | pair barrier+barrier | copy 4MiB; barrier t->t; barrier color->fragment (two calls) | 9.651e+04 ± 100 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4MiB; barrier t->t; barrier color->fragment (two calls) | 1099 ± 35.2 | | 1 | |
| gpu | vkCmdBindIndexBuffer | uint32, alternate offsets [trivial] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdBindIndexBuffer | uint32, alternate offsets [trivial] | 13.84 ± 0.0043 | | 1 | |
| gpu | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate [trivial] | -0.02 ± 0 | | 1 | |
| cpu_record | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate [trivial] | 20.01 ± 0.0258 | | 1 | |
| gpu | pair dispatch+barrier | dispatch 1024 groups of 64; barrier compute->compute [medium] | 7813 ± 831 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 1024 groups of 64; barrier compute->compute [medium] | 321.7 ± 8.22 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory transfer->fragment, sync1 | 0.45 ± 0.0258 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory transfer->fragment, sync1 | 137 ± 5.85 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | set+wait+reset, transfer->transfer, sync1 | 2498 ± 103 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | set+wait+reset, transfer->transfer, sync1 | 538.5 ± 5.88 | | 1 | |
| gpu | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial dynamic] | 35.83 ± 1.92 | | 1 | |
| cpu_record | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial dynamic] | 66.24 ± 3.56 | | 1 | |
| gpu | pair barrier+barrier | idle: barrier t->t; barrier color->fragment (two calls) | 0.44 ± 0.0301 | | 1 | |
| cpu_record | pair barrier+barrier | idle: barrier t->t; barrier color->fragment (two calls) | 243.8 ± 7.76 | | 1 | |
| gpu | vkCmdSetBlendConstants | alternate values, +draw(3, 1px) [trivial dynamic] | 217.3 ± 0.778 | | 1 | |
| cpu_record | vkCmdSetBlendConstants | alternate values, +draw(3, 1px) [trivial dynamic] | 105.8 ± 3.54 | | 1 | |
| gpu | pair barrier+copy | copy 64B; barrier transfer->transfer | 2371 ± 107 | | 1 | |
| cpu_record | pair barrier+copy | copy 64B; barrier transfer->transfer | 420.4 ± 8.62 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer 256B transfer->transfer, sync2 | 0.41 ± 0.0258 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | buffer 256B transfer->transfer, sync2 | 120.4 ± 4.76 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory compute->compute (same stage), sync2 | 0 ± 0.0043 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory compute->compute (same stage), sync2 | 122.9 ± 6.27 | | 1 | |
| gpu | reorder copies | copy A 256KiB; barrier; copy B 256KiB; barrier | 1.618e+04 ± 634 | | 1 | |
| cpu_record | reorder copies | copy A 256KiB; barrier; copy B 256KiB; barrier | 1501 ± 13.9 | | 1 | |
| gpu | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets, +draw(3, 1px) [trivial] | 36.04 ± 0.228 | | 1 | |
| cpu_record | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets, +draw(3, 1px) [trivial] | 136.1 ± 0.778 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | set+wait, transfer->transfer, sync1 | 2626 ± 107 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | set+wait, transfer->transfer, sync1 | 512.5 ± 10.8 | | 1 | |
| gpu | vkCmdSetDepthBias | alternate values [trivial dynamic] | -0.02 ± 0.0086 | | 1 | |
| cpu_record | vkCmdSetDepthBias | alternate values [trivial dynamic] | 12.36 ± 0 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory transfer->transfer (same stage), sync1 | 0.39 ± 0.0301 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory transfer->transfer (same stage), sync1 | 142.3 ± 4.85 | | 1 | |
| gpu | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets, +draw(3, 1px) [trivial] | 51.49 ± 0.314 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets, +draw(3, 1px) [trivial] | 149.2 ± 1.8 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer 64MiB transfer->compute, sync2 | 0.44 ± 0.0215 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | buffer 64MiB transfer->compute, sync2 | 121 ± 4.1 | | 1 | |
| gpu | pair barrier+copy | copy 4MiB; barrier transfer->transfer | 9.638e+04 ± 53.2 | | 1 | |
| cpu_record | pair barrier+copy | copy 4MiB; barrier transfer->transfer | 932.8 ± 20.9 | | 1 | |
| gpu | pair barrier+barrier | copy 4MiB; one barrier with both (merged) | 9.657e+04 ± 89.1 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4MiB; one barrier with both (merged) | 967.7 ± 87.3 | | 1 | |
| gpu | vkCmdSetStencilReference | alternate values [trivial dynamic] | -0.02 ± 0 | | 1 | |
| cpu_record | vkCmdSetStencilReference | alternate values [trivial dynamic] | 7.67 ± 0.0043 | | 1 | |
| gpu | pair barrier+barrier | idle: one barrier with both (merged) | 0.48 ± 0.0301 | | 1 | |
| cpu_record | pair barrier+barrier | idle: one barrier with both (merged) | 151 ± 3.77 | | 1 | |
| gpu | reorder copies | copy A 64B; barrier; copy B 64B; barrier | 4977 ± 254 | | 1 | |
| cpu_record | reorder copies | copy A 64B; barrier; copy B 64B; barrier | 828.7 ± 8.49 | | 1 | |
| gpu | pair barrier+barrier | copy 4KiB; barrier t->t; barrier color->fragment (two calls) | 2815 ± 214 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4KiB; barrier t->t; barrier color->fragment (two calls) | 854.4 ± 28.1 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, clear/store | 2.888e+04 ± 15.5 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, clear/store | 3928 ± 11 | | 1 | |
| gpu | vkCmdSetScissor | alternate values, +draw(3, 1px) [trivial dynamic] | 217 ± 0.292 | | 1 | |
| cpu_record | vkCmdSetScissor | alternate values, +draw(3, 1px) [trivial dynamic] | 134.1 ± 0.576 | | 1 | |
| gpu | vkCmdBindDescriptorSets | compute, 1 set, alternate [trivial] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | compute, 1 set, alternate [trivial] | 30.32 ± 0.112 | | 1 | |
| gpu | vkCmdSetViewport | alternate values, +draw(3, 1px) [trivial dynamic] | 194 ± 1.19 | | 1 | |
| cpu_record | vkCmdSetViewport | alternate values, +draw(3, 1px) [trivial dynamic] | 282.5 ± 1.87 | | 1 | |
| gpu | vkCmdBindPipeline | compute, same pipeline again [trivial] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, same pipeline again [trivial] | 11.37 ± 0 | | 1 | |
| gpu | vkCmdPipelineBarrier | image 1024 rgba8 color-attachment<->shader-read, sync1 | 0.28 ± 0.0086 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 1024 rgba8 color-attachment<->shader-read, sync1 | 277.9 ± 1.9 | | 1 | |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | set, transfer->transfer, sync2 | 244 ± 8.81 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | set, transfer->transfer, sync2 | 53.56 ± 0.086 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth, dontcare/store, +draw(3, half the target) | 2.112e+04 ± 114 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth, dontcare/store, +draw(3, half the target) | 1141 ± 19.4 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch shaders trivial<->medium, +draw(3, 1px) [trivial|medium] | 638.2 ± 4.77 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch shaders trivial<->medium, +draw(3, 1px) [trivial|medium] | 1025 ± 8.69 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch shaders trivial<->medium [trivial|medium] | -0.02 ± 0.0043 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch shaders trivial<->medium [trivial|medium] | 261.7 ± 6.23 | | 1 | |
| gpu | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets [trivial] | -0.02 ± 0 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets [trivial] | 43.72 ± 0.138 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory all->all, sync2 | 0.46 ± 0.0172 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory all->all, sync2 | 155.6 ± 1.07 | | 1 | |
| gpu | vkCmdSetCullMode | alternate values, +draw(3, 1px) [trivial dynamic] | 184.2 ± 0.572 | | 1 | |
| cpu_record | vkCmdSetCullMode | alternate values, +draw(3, 1px) [trivial dynamic] | 129.8 ± 3.97 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory compute->indirect+vertex-input, sync1 | 0.01 ± 0.0129 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory compute->indirect+vertex-input, sync1 | 140.1 ± 6.84 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth, load/store, +draw(3, half the target) | 2.114e+04 ± 116 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth, load/store, +draw(3, half the target) | 1128 ± 16.7 | | 1 | |
| gpu | vkCmdSetFrontFace | alternate values, +draw(3, 1px) [trivial dynamic] | 184.3 ± 0.856 | | 1 | |
| cpu_record | vkCmdSetFrontFace | alternate values, +draw(3, 1px) [trivial dynamic] | 132.8 ± 5.12 | | 1 | |
| cpu | vkQueueSubmit | empty | 1.846e+04 ± 568 | command buffers: 3577 ± 87 | 7 | 5% |
| cpu | vkQueueSubmit | fill64 | 1.869e+04 ± 609 | command buffers: 3582 ± 92.7 | 7 | 5% |
| cpu | vkQueueSubmit2 | empty | 1.815e+04 ± 455 | command buffers: 3631 ± 70.8 | 7 | 4% |
| cpu | vkQueueSubmit2 | fill64 | 1.864e+04 ± 486 | command buffers: 3610 ± 74.5 | 7 | 4% |
| cpu | vkQueueSubmit2 | 1 command buffer empty, timeline signal | 2.302e+04 ± 340 | | 1 | |
| cpu | vkWaitForFences | signaled fence | 5190 ± 26.7 | | 1 | |
| cpu | vkGetFenceStatus | signaled fence | 2223 ± 15.2 | | 1 | |
| cpu | vkResetFences | unsignaled fence | 1838 ± 8.03 | | 1 | |
| cpu | vkGetSemaphoreCounterValue | timeline | 1936 ± 9.85 | | 1 | |
| cpu | vkWaitSemaphores | value reached | 4750 ± 38.6 | | 1 | |
| cpu | vkSignalSemaphore | host signal | 2308 ± 21.1 | | 1 | |
| cpu | vkWaitForFences | submit+wait round trip | 6.093e+04 ± 1.5e+03 | | 1 | |
| cpu | vkWaitSemaphores | submit+wait round trip | 6.962e+04 ± 2.02e+03 | | 1 | |
| cpu | vkQueueWaitIdle | submit+wait round trip | 6.921e+04 ± 1.39e+03 | | 1 | |
