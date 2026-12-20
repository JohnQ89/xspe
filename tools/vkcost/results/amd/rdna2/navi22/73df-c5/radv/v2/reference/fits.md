| metric | command | group | A | per category | points | worst residual |
|---|---|---|---|---|---|---|
| gpu | vkCmdClearColorImage | color | 1624 ± 194 | bytes: 0.001404 ± 7.82e-05 | 5 | 12% |
| cpu_record | vkCmdClearColorImage | color | 1662 ± 29.9 | bytes: -9.656e-07 ± 9.35e-07 | 5 | 4% |
| gpu | vkCmdBindDescriptorSets | alone | -0.008966 ± 0.00597 | sets: -0.001379 ± 0.00244 | 4 | 41% |
| cpu_record | vkCmdBindDescriptorSets | alone | 12.22 ± 0.00415 | sets: 6.106 ± 0.00189 | 4 | 0% |
| gpu | vkCmdDraw | trivial, blend on, depth on | 53.66 ± 29.7 | vertices: 0.02966 ± 0.00943; pixels: 0.0171 ± 0.00506 | 8 | 80% |
| cpu_record | vkCmdDraw | trivial, blend on, depth on | 31.28 ± 1.2 | vertices: 7.126e-06 ± 2.03e-06; pixels: 5.283e-06 ± 3.07e-06 | 8 | 11% |
| gpu | vkCmdDraw | medium, blend off, depth on | 73.83 ± 29.6 | vertices: 0.03629 ± 0.0094; pixels: 0.01277 ± 0.0036 | 8 | 78% |
| cpu_record | vkCmdDraw | medium, blend off, depth on | 32.24 ± 0.33 | vertices: 3.359e-06 ± 5.15e-07; pixels: 1.644e-06 ± 8.25e-07 | 8 | 2% |
| gpu | vkCmdBindDescriptorSets | compute, 1 set, alternate, +dispatch(1) [trivial] | 11.71 ± 12.1 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | compute, 1 set, alternate, +dispatch(1) [trivial] | 53.14 ± 1.14 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 1024 rgba8 color-attachment<->shader-read, sync2 | 0.32 ± 0.271 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 1024 rgba8 color-attachment<->shader-read, sync2 | 84.22 ± 0.877 | | 1 | |
| gpu | vkCmdBeginRenderPass+End | dontcare/store | 87.24 | color attachments: 133.1 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | dontcare/store | 339.8 | color attachments: 123.7 | 2 | 0% |
| gpu | vkCmdCopyBufferToImage | rgba8, src host-visible | 662.3 ± 250 | bytes: 0.008433 ± 0.00464 | 6 | 77% |
| cpu_record | vkCmdCopyBufferToImage | rgba8, src host-visible | 1820 ± 16.8 | bytes: 6.555e-06 ± 7.38e-07 | 6 | 4% |
| gpu | vkCmdDrawIndirect | 1px | 25.99 ± 15.7 | draws: 21.55 ± 4.99 | 4 | 44% |
| cpu_record | vkCmdDrawIndirect | 1px | 40.94 ± 0.836 | draws: 0.01792 ± 0.0256 | 4 | 3% |
| gpu | vkCmdDraw | trivial, blend off, depth on | 19.24 ± 9.17 | vertices: 0.03884 ± 0.0105; pixels: 0.006979 ± 0.00231 | 8 | 78% |
| cpu_record | vkCmdDraw | trivial, blend off, depth on | 31.21 ± 1.51 | vertices: 6.656e-06 ± 2.51e-06; pixels: 4.83e-06 ± 3.82e-06 | 8 | 13% |
| gpu | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->transfer-src, sync1 | 0.27 ± 0.185 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->transfer-src, sync1 | 78.94 ± 0.0344 | | 1 | |
| gpu | vkCmdDraw | heavy, blend off, depth on | 15.13 ± 5.25 | vertices: 0.03623 ± 0.0077; pixels: 0.2927 ± 0.0567 | 8 | 56% |
| cpu_record | vkCmdDraw | heavy, blend off, depth on | 30.42 ± 4.02 | vertices: 1.06e-05 ± 7.73e-06; pixels: 2.659e-05 ± 1.19e-05 | 8 | 40% |
| gpu | vkCmdBeginRendering+End | clear/dontcare | 889 ± 23.8 | color attachments: 2611 ± 13 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | clear/dontcare | 479.5 ± 13 | color attachments: 1088 ± 6.98 | 4 | 1% |
| gpu | vkCmdDispatch | heavy | 37.98 ± 1.26 | groups of 64: 14.55 ± 0.202 | 4 | 3% |
| cpu_record | vkCmdDispatch | heavy | 27.7 ± 0.127 | groups of 64: 7.871e-05 ± 1.6e-05 | 4 | 1% |
| gpu | vkCmdBeginRendering+End | only depth d32 1024, load/store | 266.6 ± 73.2 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | only depth d32 1024, load/store | 193 ± 75.6 | | 1 | |
| gpu | vkCmdCopyBuffer | src host-visible | 145.1 ± 51.4 | bytes: 0.01454 ± 0.00439 | 6 | 58% |
| cpu_record | vkCmdCopyBuffer | src host-visible | 40.95 ± 0.0573 | bytes: 2.824e-07 ± 2.89e-09 | 6 | 1% |
| gpu | vkCmdPipelineBarrier | image 1024 rgba8 undefined->color-attachment (discard), sync1 | 1125 ± 177 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 1024 rgba8 undefined->color-attachment (discard), sync1 | 384.2 ± 11.5 | | 1 | |
| gpu | vkCmdDraw | heavy, blend on, depth off | 41.16 ± 12.2 | vertices: 0.03156 ± 0.00603; pixels: 0.309 ± 0.0499 | 8 | 56% |
| cpu_record | vkCmdDraw | heavy, blend on, depth off | 30.53 ± 4.26 | vertices: 1.052e-05 ± 8.18e-06; pixels: 2.719e-05 ± 1.27e-05 | 8 | 40% |
| gpu | vkCmdBeginRenderPass+End | clear/dontcare | 1806 | color attachments: 2484 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | clear/dontcare | 606.3 | color attachments: 1149 | 2 | 0% |
| gpu | vkCmdPipelineBarrier2 | memory transfer->fragment, sync2 | 0.47 ± 0.322 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory transfer->fragment, sync2 | 48.97 ± 0.236 | | 1 | |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | reset, transfer->transfer, sync2 | 565.7 ± 5.55 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | reset, transfer->transfer, sync2 | 23.38 ± 0.34 | | 1 | |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait, transfer->transfer, sync2 | 1949 ± 0.0688 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait, transfer->transfer, sync2 | 103.6 ± 0.288 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer barriers | 0.2994 ± 0.0872 | buffer barriers: 0.04877 ± 0.019 | 5 | 44% |
| cpu_record | vkCmdPipelineBarrier2 | buffer barriers | 33.75 ± 0.303 | buffer barriers: 12.81 ± 0.0865 | 5 | 1% |
| gpu | vkCmdDraw | trivial, blend off, depth off | 22.96 ± 10.5 | vertices: 0.03679 ± 0.00945; pixels: 0.006976 ± 0.00218 | 8 | 79% |
| cpu_record | vkCmdDraw | trivial, blend off, depth off | 30.99 ± 1.65 | vertices: 6.188e-06 ± 2.73e-06; pixels: 5.348e-06 ± 4.19e-06 | 8 | 15% |
| gpu | pair copy+copy | one call, two regions | 128 ± 25.5 | bytes: 0.001981 ± 0.000383 | 4 | 30% |
| cpu_record | pair copy+copy | one call, two regions | 69.62 ± 48.7 | bytes: 5.369e-05 ± 5e-05 | 4 | 86% |
| gpu | vkCmdBindDescriptorSets | +draw | 18.96 ± 12.2 | sets: 0.03714 ± 4.24 | 4 | 74% |
| cpu_record | vkCmdBindDescriptorSets | +draw | 56.92 ± 0.016 | sets: 6.175 ± 0.00631 | 4 | 0% |
| gpu | vkCmdBeginRendering+End | load/store | 87.27 ± 0.189 | color attachments: 133.1 ± 0.0979 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | load/store | 303.8 ± 19.8 | color attachments: 62.09 ± 8.18 | 4 | 5% |
| gpu | vkCmdBeginRendering+End | dontcare/dontcare | 87.32 ± 0.223 | color attachments: 133 ± 0.115 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | dontcare/dontcare | 301.4 ± 16.2 | color attachments: 61.61 ± 6.68 | 4 | 4% |
| gpu | vkCmdCopyBuffer | src device-local | 79.52 ± 23.4 | bytes: 0.001578 ± 0.000509 | 6 | 74% |
| cpu_record | vkCmdCopyBuffer | src device-local | 48.78 ± 20.1 | bytes: 3.73e-06 ± 2.98e-06 | 6 | 81% |
| gpu | vkCmdSetDepthCompareOp | alternate values, +draw(3, 1px) [trivial dynamic] | 71.66 ± 18.6 | | 1 | |
| cpu_record | vkCmdSetDepthCompareOp | alternate values, +draw(3, 1px) [trivial dynamic] | 60.75 ± 0.292 | | 1 | |
| gpu | vkCmdDraw | medium, blend on, depth on | 24.76 ± 10.4 | vertices: 0.03799 ± 0.00939; pixels: 0.01532 ± 0.00425 | 8 | 77% |
| cpu_record | vkCmdDraw | medium, blend on, depth on | 31.36 ± 1.33 | vertices: 6.034e-06 ± 2.19e-06; pixels: 4.768e-06 ± 3.37e-06 | 8 | 12% |
| gpu | pair barrier+copy | copy 256KiB; barrier transfer->transfer | 1628 ± 24.1 | | 1 | |
| cpu_record | pair barrier+copy | copy 256KiB; barrier transfer->transfer | 349.5 ± 12.7 | | 1 | |
| gpu | vkCmdSetColorWriteMaskEXT | alternate values [trivial dynamic] | -0.01 ± 0.0043 | | 1 | |
| cpu_record | vkCmdSetColorWriteMaskEXT | alternate values [trivial dynamic] | 7.26 ± 0.103 | | 1 | |
| gpu | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->general, sync1 | 0.46 ± 0.176 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 4096 rgba8 transfer-dst<->general, sync1 | 78.93 ± 0.086 | | 1 | |
| gpu | vkCmdDraw | trivial, blend on, depth off | 14.38 ± 6.17 | vertices: 0.03714 ± 0.0089; pixels: 0.01446 ± 0.00401 | 8 | 77% |
| cpu_record | vkCmdDraw | trivial, blend on, depth off | 31.2 ± 1.55 | vertices: 5.23e-06 ± 2.52e-06; pixels: 5.125e-06 ± 3.92e-06 | 8 | 14% |
| gpu | vkCmdDraw | medium, blend on, depth off | 35.29 ± 16.8 | vertices: 0.03069 ± 0.00837; pixels: 0.01603 ± 0.00442 | 8 | 80% |
| cpu_record | vkCmdDraw | medium, blend on, depth off | 31.3 ± 1.63 | vertices: 5.461e-06 ± 2.67e-06; pixels: 6.913e-06 ± 4.17e-06 | 8 | 14% |
| gpu | vkCmdDraw | heavy, blend off, depth off | 15.08 ± 4.53 | vertices: 0.03132 ± 0.00557; pixels: 0.3093 ± 0.0496 | 8 | 55% |
| cpu_record | vkCmdDraw | heavy, blend off, depth off | 31.38 ± 2.33 | vertices: 5.287e-06 ± 4.05e-06; pixels: 2.389e-05 ± 6.76e-06 | 8 | 20% |
| gpu | vkCmdBeginRenderPass+End | load/store | 87.15 | color attachments: 133.1 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | load/store | 340.2 | color attachments: 129.8 | 2 | 0% |
| gpu | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial] | 18.25 ± 24.9 | | 1 | |
| cpu_record | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial] | 32.26 ± 0.159 | | 1 | |
| gpu | vkCmdPushConstants | alone | -0.009707 ± 0.0071 | bytes: -5.678e-05 ± 0.000144 | 4 | 73% |
| cpu_record | vkCmdPushConstants | alone | 8.781 ± 0.00737 | bytes: 0.0002713 ± 0.000103 | 4 | 0% |
| gpu | vkCmdSetDepthBias | alternate values, +draw(3, 1px) [trivial dynamic] | 104 ± 61.3 | | 1 | |
| cpu_record | vkCmdSetDepthBias | alternate values, +draw(3, 1px) [trivial dynamic] | 51.53 ± 0.249 | | 1 | |
| gpu | vkCmdBlitImage | rgba8, nearest | 4377 ± 303 | | 1 | |
| cpu_record | vkCmdBlitImage | rgba8, nearest | 1953 ± 13.3 | | 1 | |
| gpu | vkCmdBeginRendering+End | load/dontcare | 87.34 ± 0.202 | color attachments: 133 ± 0.105 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | load/dontcare | 299.3 ± 28.4 | color attachments: 62.67 ± 11.7 | 4 | 7% |
| gpu | vkCmdBindVertexBuffers | 1 binding, alternate buffers, +draw(3, 1px) [trivial] | 19.72 ± 12.8 | | 1 | |
| cpu_record | vkCmdBindVertexBuffers | 1 binding, alternate buffers, +draw(3, 1px) [trivial] | 49.24 ± 0.718 | | 1 | |
| gpu | vkCmdBeginRenderPass+End | clear/store | 1240 | color attachments: 2687 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | clear/store | 611.5 | color attachments: 1145 | 2 | 0% |
| gpu | pair clear+draw | pass(load) + draw [trivial] | 3251 ± 81.1 | | 1 | |
| cpu_record | pair clear+draw | pass(load) + draw [trivial] | 592 ± 87.9 | | 1 | |
| gpu | vkCmdPipelineBarrier | image 1024 d32 depth-attachment<->shader-read, sync1 | 0.88 ± 0.232 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 1024 d32 depth-attachment<->shader-read, sync1 | 83.46 ± 1.83 | | 1 | |
| gpu | vkCmdSetDepthTestEnable | alternate values [trivial dynamic] | -0.04 ± 0.0172 | | 1 | |
| cpu_record | vkCmdSetDepthTestEnable | alternate values [trivial dynamic] | 3.82 ± 0.107 | | 1 | |
| gpu | pair barrier+copy | copy 4KiB; barrier transfer->transfer | 1199 ± 447 | | 1 | |
| cpu_record | pair barrier+copy | copy 4KiB; barrier transfer->transfer | 349.1 ± 12.4 | | 1 | |
| gpu | pair barrier+barrier | copy 256KiB; one barrier with both (merged) | 1771 ± 205 | | 1 | |
| cpu_record | pair barrier+barrier | copy 256KiB; one barrier with both (merged) | 369.3 ± 17.6 | | 1 | |
| gpu | vkCmdDraw | heavy, blend on, depth on | 74.82 ± 21.1 | vertices: 0.03394 ± 0.00676; pixels: 0.2977 ± 0.0502 | 8 | 56% |
| cpu_record | vkCmdDraw | heavy, blend on, depth on | 32.23 ± 0.224 | vertices: 1.116e-06 ± 3.76e-07; pixels: 2.826e-05 ± 6.71e-07 | 8 | 2% |
| gpu | pair copy+copy | two calls, disjoint | 119.3 ± 19.1 | bytes: 0.00223 ± 0.000349 | 4 | 18% |
| cpu_record | pair copy+copy | two calls, disjoint | 99.58 ± 63.3 | bytes: 5.419e-05 ± 5.1e-05 | 4 | 81% |
| gpu | vkCmdPipelineBarrier2 | image 1024 rgba8 undefined->color-attachment (discard), sync2 | 1223 ± 541 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 1024 rgba8 undefined->color-attachment (discard), sync2 | 382.1 ± 31.1 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | set, transfer->transfer, sync1 | 565.6 ± 9.83 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | set, transfer->transfer, sync1 | 27.84 ± 1.78 | | 1 | |
| gpu | vkCmdSetDepthWriteEnable | alternate values [trivial dynamic] | -0.01 ± 0.0129 | | 1 | |
| cpu_record | vkCmdSetDepthWriteEnable | alternate values [trivial dynamic] | 3.82 ± 0.49 | | 1 | |
| gpu | vkCmdDrawIndirect | half the target | -13.1 ± 11.1 | draws: 3220 ± 5.75 | 4 | 0% |
| cpu_record | vkCmdDrawIndirect | half the target | 41.63 ± 1.14 | draws: 0.1434 ± 0.0389 | 4 | 4% |
| gpu | vkCmdDispatch | trivial | 15.06 ± 6.9 | groups of 64: 0.6215 ± 0.191 | 4 | 65% |
| cpu_record | vkCmdDispatch | trivial | 27.68 ± 0.0724 | groups of 64: -2.098e-06 ± 8.81e-06 | 4 | 1% |
| gpu | vkCmdSetScissor | alternate values [trivial dynamic] | -0.02 ± 0.0129 | | 1 | |
| cpu_record | vkCmdSetScissor | alternate values [trivial dynamic] | 6.11 ± 0 | | 1 | |
| gpu | reorder copies | copy A 4KiB; barrier; copy B 4KiB; barrier | 2440 ± 542 | | 1 | |
| cpu_record | reorder copies | copy A 4KiB; barrier; copy B 4KiB; barrier | 746 ± 321 | | 1 | |
| gpu | vkCmdSetColorBlendEnableEXT | alternate values [trivial dynamic] | -0.01 ± 0 | | 1 | |
| cpu_record | vkCmdSetColorBlendEnableEXT | alternate values [trivial dynamic] | 6.11 ± 0 | | 1 | |
| gpu | vkCmdBlitImage | rgba32f, linear | 1.04e+04 | dst pixels: 0.02108 | 2 | 0% |
| cpu_record | vkCmdBlitImage | rgba32f, linear | 1844 | dst pixels: 0.000321 | 2 | 0% |
| gpu | vkCmdDraw | medium, blend off, depth off | 69.38 ± 28.7 | vertices: 0.03494 ± 0.00914; pixels: 0.0128 ± 0.00358 | 8 | 79% |
| cpu_record | vkCmdDraw | medium, blend off, depth off | 31.31 ± 1.25 | vertices: 5.636e-06 ± 2.05e-06; pixels: 4.74e-06 ± 3.17e-06 | 8 | 11% |
| gpu | vkCmdBindVertexBuffers | 1 binding, alternate buffers [trivial] | -0.01 ± 0.0129 | | 1 | |
| cpu_record | vkCmdBindVertexBuffers | 1 binding, alternate buffers [trivial] | 15.32 ± 0 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image barriers | 0.8839 ± 0.0353 | image barriers: 0.0009245 ± 0.0133 | 3 | 3% |
| cpu_record | vkCmdPipelineBarrier2 | image barriers | 31.6 ± 0.00548 | image barriers: 50.9 ± 0.00317 | 3 | 0% |
| gpu | pair dispatch+barrier | dispatch 1 groups of 64; barrier compute->compute [medium] | 669.2 ± 1.06 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 1 groups of 64; barrier compute->compute [medium] | 91.49 ± 0.516 | | 1 | |
| gpu | pair clear+draw | pass(load op clear), no draw [trivial] | 3817 ± 220 | | 1 | |
| cpu_record | pair clear+draw | pass(load op clear), no draw [trivial] | 1643 ± 28.9 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch state depth off<->on, +draw(3, 1px) [trivial] | 590.4 ± 0.267 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state depth off<->on, +draw(3, 1px) [trivial] | 381.7 ± 2.18 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | reset, transfer->transfer, sync1 | 565.7 ± 20.1 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | reset, transfer->transfer, sync1 | 22.91 ± 0.503 | | 1 | |
| gpu | vkCmdBlitImage | rgba8, linear | 2800 | dst pixels: 0.005771 | 2 | 0% |
| cpu_record | vkCmdBlitImage | rgba8, linear | 1561 | dst pixels: 0.001382 | 2 | 0% |
| gpu | vkCmdBeginRendering+End | dontcare/store | 87.31 ± 0.193 | color attachments: 133 ± 0.0998 | 4 | 0% |
| cpu_record | vkCmdBeginRendering+End | dontcare/store | 294.6 ± 19.6 | color attachments: 63.14 ± 8.14 | 4 | 5% |
| gpu | vkCmdBeginRenderPass+End | load/dontcare | 87.26 | color attachments: 133.1 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | load/dontcare | 342.6 | color attachments: 123.2 | 2 | 0% |
| gpu | vkCmdPipelineBarrier | memory color-attachment->fragment, sync1 | 1 ± 0.327 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory color-attachment->fragment, sync1 | 58.62 ± 0.0215 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->general, sync2 | 0.49 ± 0.176 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->general, sync2 | 65.92 ± 2.7 | | 1 | |
| gpu | vkCmdDispatch | medium | 31.38 ± 5.1 | groups of 64: 0.5441 ± 0.064 | 4 | 18% |
| cpu_record | vkCmdDispatch | medium | 27.53 ± 0.00325 | groups of 64: 1.56e-05 ± 3.98e-07 | 4 | 0% |
| gpu | vkCmdCopyBufferToImage | rgba8, src device-local | 747.3 ± 156 | bytes: 0.00239 ± 0.000684 | 6 | 58% |
| cpu_record | vkCmdCopyBufferToImage | rgba8, src device-local | 1835 ± 3.87 | bytes: -2.64e-07 ± 1.4e-07 | 6 | 1% |
| gpu | reorder copies | copy A 4MiB; copy B 4MiB; barrier | 1.925e+04 ± 5.23 | | 1 | |
| cpu_record | reorder copies | copy A 4MiB; copy B 4MiB; barrier | 615.3 ± 13.3 | | 1 | |
| gpu | reorder copies | copy A 256KiB; copy B 256KiB; barrier | 2343 ± 33.6 | | 1 | |
| cpu_record | reorder copies | copy A 256KiB; copy B 256KiB; barrier | 617.5 ± 13.7 | | 1 | |
| gpu | vkCmdSetFrontFace | alternate values [trivial dynamic] | -0.04 ± 0.0129 | | 1 | |
| cpu_record | vkCmdSetFrontFace | alternate values [trivial dynamic] | 3.82 ± 0.198 | | 1 | |
| gpu | vkCmdBeginRendering+End | clear/store | 1003 ± 33 | color attachments: 2486 ± 17.8 | 4 | 1% |
| cpu_record | vkCmdBeginRendering+End | clear/store | 461 ± 11.5 | color attachments: 1100 ± 6.17 | 4 | 0% |
| gpu | vkCmdSetDepthCompareOp | alternate values [trivial dynamic] | -0.01 ± 0.0129 | | 1 | |
| cpu_record | vkCmdSetDepthCompareOp | alternate values [trivial dynamic] | 3.82 ± 0.271 | | 1 | |
| gpu | vkCmdDrawIndexed | 3 vertices, 1px [trivial, blend off, depth off] | 21.65 ± 4.94 | | 1 | |
| cpu_record | vkCmdDrawIndexed | 3 vertices, 1px [trivial, blend off, depth off] | 31.77 ± 0.61 | | 1 | |
| gpu | pair dispatch+barrier | dispatch 16 groups of 64; barrier compute->compute [medium] | 701.1 ± 38.1 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 16 groups of 64; barrier compute->compute [medium] | 91.58 ± 0.877 | | 1 | |
| gpu | pair barrier+barrier | copy 64B; barrier t->t; barrier color->fragment (two calls) | 1403 ± 328 | | 1 | |
| cpu_record | pair barrier+barrier | copy 64B; barrier t->t; barrier color->fragment (two calls) | 180.4 ± 3.1 | | 1 | |
| gpu | vkCmdDrawIndexedIndirect | 1px | 3.185 ± 0.964 | draws: 22.61 ± 0.461 | 4 | 4% |
| cpu_record | vkCmdDrawIndexedIndirect | 1px | 39.81 ± 0.78 | draws: 0.02012 ± 0.024 | 4 | 3% |
| gpu | pair barrier+barrier | copy 64B; one barrier with both (merged) | 1404 ± 132 | | 1 | |
| cpu_record | pair barrier+barrier | copy 64B; one barrier with both (merged) | 149.1 ± 0.813 | | 1 | |
| gpu | vkCmdPipelineBarrier | buffer 256B transfer->transfer, sync1 | 0.89 ± 0.284 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | buffer 256B transfer->transfer, sync1 | 58.89 ± 0.112 | | 1 | |
| gpu | vkCmdBeginRenderPass+End | dontcare/dontcare | 87.3 | color attachments: 133 | 2 | 0% |
| cpu_record | vkCmdBeginRenderPass+End | dontcare/dontcare | 341.2 | color attachments: 124 | 2 | 0% |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait+reset, transfer->transfer, sync2 | 2301 ± 24.8 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | set+wait+reset, transfer->transfer, sync2 | 124.3 ± 0.456 | | 1 | |
| gpu | reorder copies | copy A 4KiB; copy B 4KiB; barrier | 1257 ± 636 | | 1 | |
| cpu_record | reorder copies | copy A 4KiB; copy B 4KiB; barrier | 610.7 ± 14.4 | | 1 | |
| gpu | vkCmdPipelineBarrier | buffer 64MiB transfer->transfer, sync1 | 0.83 ± 0.271 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | buffer 64MiB transfer->transfer, sync1 | 58.88 ± 1.44 | | 1 | |
| gpu | vkCmdBindPipeline | compute, switch trivial<->medium, +dispatch(1) [trivial|medium] | 99.52 ± 53.5 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, switch trivial<->medium, +dispatch(1) [trivial|medium] | 65.13 ± 0.159 | | 1 | |
| gpu | vkCmdBlitImage | rgba8->rgba16f, linear | 1.382e+04 ± 924 | | 1 | |
| cpu_record | vkCmdBlitImage | rgba8->rgba16f, linear | 1960 ± 765 | | 1 | |
| gpu | vkCmdSetDepthTestEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 232.3 ± 130 | | 1 | |
| cpu_record | vkCmdSetDepthTestEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 62.66 ± 1.43 | | 1 | |
| gpu | vkCmdDrawIndexedIndirect | half the target | -11.48 ± 30.6 | draws: 3234 ± 15.8 | 4 | 1% |
| cpu_record | vkCmdDrawIndexedIndirect | half the target | 41.64 ± 1.55 | draws: 0.0712 ± 0.0499 | 4 | 6% |
| gpu | vkCmdBindPipeline | graphics, switch state blend off<->on [trivial] | -0.02 ± 0.0129 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state blend off<->on [trivial] | 96.5 ± 0.0817 | | 1 | |
| gpu | reorder copies | copy A 4MiB; barrier; copy B 4MiB; barrier | 2.045e+04 ± 6 | | 1 | |
| cpu_record | reorder copies | copy A 4MiB; barrier; copy B 4MiB; barrier | 756.5 ± 30.8 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory all->all, sync1 | 0.33 ± 0.31 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory all->all, sync1 | 81.28 ± 7.16 | | 1 | |
| gpu | vkCmdDispatchIndirect | 64 groups of 64 [trivial] | 62.69 ± 52.5 | | 1 | |
| cpu_record | vkCmdDispatchIndirect | 64 groups of 64 [trivial] | 26.51 ± 0.254 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch state depth off<->on [trivial] | -0.02 ± 0.0129 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state depth off<->on [trivial] | 96.64 ± 6.56 | | 1 | |
| gpu | vkCmdSetBlendConstants | alternate values [trivial dynamic] | -0.01 ± 0.0086 | | 1 | |
| cpu_record | vkCmdSetBlendConstants | alternate values [trivial dynamic] | 6.1 ± 0.305 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 1024 d32 depth-attachment<->shader-read, sync2 | 0.42 ± 0.262 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 1024 d32 depth-attachment<->shader-read, sync2 | 70.41 ± 1.21 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, same pipeline again, +draw(3, 1px) [trivial] | 72.32 ± 23 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, same pipeline again, +draw(3, 1px) [trivial] | 116 ± 4.63 | | 1 | |
| gpu | vkCmdClearAttachments | depth, in pass | 1746 ± 81.7 | | 1 | |
| cpu_record | vkCmdClearAttachments | depth, in pass | 692.7 ± 45.3 | | 1 | |
| gpu | vkCmdBindPipeline | compute, same pipeline again, +dispatch(1) [trivial] | 35.87 ± 12.3 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, same pipeline again, +dispatch(1) [trivial] | 41 ± 2.76 | | 1 | |
| gpu | pair barrier+barrier | copy 256KiB; barrier t->t; barrier color->fragment (two calls) | 1724 ± 17.6 | | 1 | |
| cpu_record | pair barrier+barrier | copy 256KiB; barrier t->t; barrier color->fragment (two calls) | 400.3 ± 13.6 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->transfer-src, sync2 | 0.55 ± 0.181 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | image 4096 rgba8 transfer-dst<->transfer-src, sync2 | 65.96 ± 0.0645 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer 64MiB transfer->transfer, sync2 | 0.61 ± 0.254 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | buffer 64MiB transfer->transfer, sync2 | 48.39 ± 0.0086 | | 1 | |
| gpu | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate, +draw(3, 1px) [trivial] | 20.59 ± 24.5 | | 1 | |
| cpu_record | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate, +draw(3, 1px) [trivial] | 56.32 ± 4.16 | | 1 | |
| gpu | vkCmdPipelineBarrier | execution only all->all, sync1 | 0.06 ± 0 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | execution only all->all, sync1 | 58.62 ± 0.0344 | | 1 | |
| gpu | vkCmdPushConstants | +draw | 112.6 ± 25.5 | bytes: -0.7254 ± 0.207 | 3 | 25% |
| cpu_record | vkCmdPushConstants | +draw | 70.07 ± 0.119 | bytes: 0.007392 ± 0.00143 | 3 | 0% |
| gpu | vkCmdClearDepthStencilImage | depth d32 1024x1024 | 618 ± 1.81 | | 1 | |
| cpu_record | vkCmdClearDepthStencilImage | depth d32 1024x1024 | 527.4 ± 3.27 | | 1 | |
| gpu | vkCmdSetViewport | alternate values [trivial dynamic] | -0.01 ± 0.0172 | | 1 | |
| cpu_record | vkCmdSetViewport | alternate values [trivial dynamic] | 11.78 ± 0.0043 | | 1 | |
| gpu | pair clear+draw | pass(dontcare) + draw [trivial] | 3251 ± 26.3 | | 1 | |
| cpu_record | pair clear+draw | pass(dontcare) + draw [trivial] | 582.7 ± 92.7 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, load/store | 385.6 ± 1.75 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, load/store | 428.8 ± 11.1 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory compute->compute (same stage), sync1 | -0.02 ± 0.0344 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory compute->compute (same stage), sync1 | 58.53 ± 0.0989 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, same pipeline again [trivial] | -0.03 ± 0.0129 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, same pipeline again [trivial] | 51.31 ± 2.82 | | 1 | |
| gpu | vkCmdSetCullMode | alternate values [trivial dynamic] | -0.04 ± 0.0172 | | 1 | |
| cpu_record | vkCmdSetCullMode | alternate values [trivial dynamic] | 3.82 ± 0.245 | | 1 | |
| gpu | pair barrier+barrier | copy 4KiB; one barrier with both (merged) | 1297 ± 389 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4KiB; one barrier with both (merged) | 367.9 ± 28 | | 1 | |
| gpu | vkCmdDispatch | 1 group, alone (the +dispatch baseline) [trivial] | 8.39 ± 12.3 | | 1 | |
| cpu_record | vkCmdDispatch | 1 group, alone (the +dispatch baseline) [trivial] | 27.54 ± 0.0516 | | 1 | |
| gpu | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets [trivial] | -0.01 ± 0.0215 | | 1 | |
| cpu_record | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets [trivial] | 13.36 ± 0.0043 | | 1 | |
| gpu | vkCmdClearAttachments | color, in pass | 509.4 | pixels: 0.002348 | 2 | 0% |
| cpu_record | vkCmdClearAttachments | color, in pass | 828 | pixels: 0.0002589 | 2 | 0% |
| gpu | pair clear+draw | pass(load op clear) + draw [trivial] | 8090 ± 22.7 | | 1 | |
| cpu_record | pair clear+draw | pass(load op clear) + draw [trivial] | 1947 ± 75.4 | | 1 | |
| gpu | reorder copies | copy A 64B; copy B 64B; barrier | 1350 ± 253 | | 1 | |
| cpu_record | reorder copies | copy A 64B; copy B 64B; barrier | 173.9 ± 0.512 | | 1 | |
| gpu | vkCmdBindIndexBuffer | uint32, alternate offsets, +draw(3, 1px) [trivial] | 15.38 ± 24.9 | | 1 | |
| cpu_record | vkCmdBindIndexBuffer | uint32, alternate offsets, +draw(3, 1px) [trivial] | 38.69 ± 0.782 | | 1 | |
| gpu | vkCmdDrawIndexed | 98304 vertices, half the target [trivial, blend off, depth off] | 1.904e+04 ± 12.6 | | 1 | |
| cpu_record | vkCmdDrawIndexed | 98304 vertices, half the target [trivial, blend off, depth off] | 34.11 ± 1.58 | | 1 | |
| gpu | pair clear+draw | clear-image + barriers + pass(load) + draw [trivial] | 8222 ± 69.1 | | 1 | |
| cpu_record | pair clear+draw | clear-image + barriers + pass(load) + draw [trivial] | 2391 ± 132 | | 1 | |
| gpu | vkCmdSetStencilReference | alternate values, +draw(3, 1px) [trivial dynamic] | 14.53 ± 25 | | 1 | |
| cpu_record | vkCmdSetStencilReference | alternate values, +draw(3, 1px) [trivial dynamic] | 35.44 ± 0.619 | | 1 | |
| gpu | vkCmdBeginRendering+End | only depth d32 1024, clear/store | 1473 ± 290 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | only depth d32 1024, clear/store | 658.5 ± 76.6 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | execution only all->all, sync2 | 0.01 ± 0.0215 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | execution only all->all, sync2 | 47.55 ± 0.499 | | 1 | |
| gpu | pair dispatch+barrier | dispatch 64 groups of 64; barrier compute->compute [medium] | 643.6 ± 186 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 64 groups of 64; barrier compute->compute [medium] | 91.59 ± 0.709 | | 1 | |
| gpu | vkCmdBindPipeline | compute, switch trivial<->medium [trivial|medium] | -0.01 ± 0.0129 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, switch trivial<->medium [trivial|medium] | 13.54 ± 0.967 | | 1 | |
| gpu | vkCmdSetColorBlendEnableEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 390.7 ± 93 | | 1 | |
| cpu_record | vkCmdSetColorBlendEnableEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 169.3 ± 5.03 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory compute->indirect+vertex-input, sync2 | -0.02 ± 0.0344 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory compute->indirect+vertex-input, sync2 | 46.94 ± 2.07 | | 1 | |
| gpu | vkCmdSetColorWriteMaskEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 478.1 ± 141 | | 1 | |
| cpu_record | vkCmdSetColorWriteMaskEXT | alternate values, +draw(3, 1px) [trivial dynamic] | 201.2 ± 7.42 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory color-attachment->fragment, sync2 | 0.5 ± 0.327 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory color-attachment->fragment, sync2 | 47.49 ± 0.12 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch state blend off<->on, +draw(3, 1px) [trivial] | 626.1 ± 2.74 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch state blend off<->on, +draw(3, 1px) [trivial] | 389.6 ± 24.4 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth, clear/store, +draw(3, half the target) | 8815 ± 94.8 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth, clear/store, +draw(3, half the target) | 2384 ± 48.2 | | 1 | |
| gpu | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets, +draw(3, 1px) [trivial] | 33.87 ± 24.1 | | 1 | |
| cpu_record | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets, +draw(3, 1px) [trivial] | 85.16 ± 5.59 | | 1 | |
| gpu | pair clear+draw | pass(load) + vkCmdClearAttachments + draw [trivial] | 8128 ± 66.5 | | 1 | |
| cpu_record | pair clear+draw | pass(load) + vkCmdClearAttachments + draw [trivial] | 1973 ± 76.8 | | 1 | |
| gpu | vkCmdSetDepthWriteEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 22.25 ± 18.9 | | 1 | |
| cpu_record | vkCmdSetDepthWriteEnable | alternate values, +draw(3, 1px) [trivial dynamic] | 61.18 ± 0.688 | | 1 | |
| gpu | vkCmdPipelineBarrier | buffer 64MiB transfer->compute, sync1 | 1.04 ± 0.331 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | buffer 64MiB transfer->compute, sync1 | 59.38 ± 0.043 | | 1 | |
| gpu | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets [trivial] | -0.01 ± 0.0172 | | 1 | |
| cpu_record | vkCmdPushDescriptorSetKHR | 1 UBO, alternate offsets [trivial] | 37.63 ± 4 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory transfer->transfer (same stage), sync2 | 0.28 ± 0.275 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory transfer->transfer (same stage), sync2 | 48.4 ± 0.408 | | 1 | |
| gpu | vkCmdBlitImage | rgba16f, linear | 4792 | dst pixels: 0.01061 | 2 | 0% |
| cpu_record | vkCmdBlitImage | rgba16f, linear | 1941 | dst pixels: -7.312e-06 | 2 | 0% |
| gpu | pair barrier+barrier | copy 4MiB; barrier t->t; barrier color->fragment (two calls) | 1.034e+04 ± 7.48 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4MiB; barrier t->t; barrier color->fragment (two calls) | 400.6 ± 20.9 | | 1 | |
| gpu | vkCmdBindIndexBuffer | uint32, alternate offsets [trivial] | -0.01 ± 0.0129 | | 1 | |
| cpu_record | vkCmdBindIndexBuffer | uint32, alternate offsets [trivial] | 7.64 ± 0 | | 1 | |
| gpu | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate [trivial] | -0.01 ± 0.0215 | | 1 | |
| cpu_record | vkCmdSetDescriptorBufferOffsetsEXT | offsets only, alternate [trivial] | 11.45 ± 2.46 | | 1 | |
| gpu | pair dispatch+barrier | dispatch 1024 groups of 64; barrier compute->compute [medium] | 1434 ± 69 | | 1 | |
| cpu_record | pair dispatch+barrier | dispatch 1024 groups of 64; barrier compute->compute [medium] | 91.69 ± 1.29 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory transfer->fragment, sync1 | 0.38 ± 0.314 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory transfer->fragment, sync1 | 60.2 ± 0.125 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | set+wait+reset, transfer->transfer, sync1 | 2303 ± 12.1 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | set+wait+reset, transfer->transfer, sync1 | 189.3 ± 0.567 | | 1 | |
| gpu | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial dynamic] | 16.3 ± 12.2 | | 1 | |
| cpu_record | vkCmdDraw | 3 vertices, 1px, alone (the +draw baseline) [trivial dynamic] | 32.46 ± 0.138 | | 1 | |
| gpu | pair barrier+barrier | idle: barrier t->t; barrier color->fragment (two calls) | 0.37 ± 0.314 | | 1 | |
| cpu_record | pair barrier+barrier | idle: barrier t->t; barrier color->fragment (two calls) | 93.4 ± 0.0301 | | 1 | |
| gpu | vkCmdSetBlendConstants | alternate values, +draw(3, 1px) [trivial dynamic] | 204.2 ± 98.8 | | 1 | |
| cpu_record | vkCmdSetBlendConstants | alternate values, +draw(3, 1px) [trivial dynamic] | 44.52 ± 0.434 | | 1 | |
| gpu | pair barrier+copy | copy 64B; barrier transfer->transfer | 1283 ± 1.74 | | 1 | |
| cpu_record | pair barrier+copy | copy 64B; barrier transfer->transfer | 131.4 ± 0.254 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer 256B transfer->transfer, sync2 | 0.31 ± 0.284 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | buffer 256B transfer->transfer, sync2 | 48.39 ± 0.133 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory compute->compute (same stage), sync2 | -0.05 ± 0.0301 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory compute->compute (same stage), sync2 | 47.47 ± 0.138 | | 1 | |
| gpu | reorder copies | copy A 256KiB; barrier; copy B 256KiB; barrier | 3240 ± 26.6 | | 1 | |
| cpu_record | reorder copies | copy A 256KiB; barrier; copy B 256KiB; barrier | 733.5 ± 25.1 | | 1 | |
| gpu | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets, +draw(3, 1px) [trivial] | 66.08 ± 24.7 | | 1 | |
| cpu_record | vkCmdBindDescriptorBuffersEXT+Offsets | bind buffers + set offsets, +draw(3, 1px) [trivial] | 57.93 ± 5.66 | | 1 | |
| gpu | vkCmdSetEvent/vkCmdWaitEvents | set+wait, transfer->transfer, sync1 | 1949 ± 0.0301 | | 1 | |
| cpu_record | vkCmdSetEvent/vkCmdWaitEvents | set+wait, transfer->transfer, sync1 | 167.8 ± 0.4 | | 1 | |
| gpu | vkCmdSetDepthBias | alternate values [trivial dynamic] | -0.02 ± 0.0129 | | 1 | |
| cpu_record | vkCmdSetDepthBias | alternate values [trivial dynamic] | 6.88 ± 0.107 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory transfer->transfer (same stage), sync1 | 0.89 ± 0.288 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory transfer->transfer (same stage), sync1 | 59.58 ± 4.52 | | 1 | |
| gpu | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets, +draw(3, 1px) [trivial] | 31.7 ± 35 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets, +draw(3, 1px) [trivial] | 81.39 ± 0.331 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | buffer 64MiB transfer->compute, sync2 | 1.01 ± 0.331 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | buffer 64MiB transfer->compute, sync2 | 48.93 ± 0.0344 | | 1 | |
| gpu | pair barrier+copy | copy 4MiB; barrier transfer->transfer | 1.025e+04 ± 7.77 | | 1 | |
| cpu_record | pair barrier+copy | copy 4MiB; barrier transfer->transfer | 349.9 ± 12.5 | | 1 | |
| gpu | pair barrier+barrier | copy 4MiB; one barrier with both (merged) | 1.034e+04 ± 6.25 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4MiB; one barrier with both (merged) | 370.1 ± 13.1 | | 1 | |
| gpu | vkCmdSetStencilReference | alternate values [trivial dynamic] | -0.04 ± 0.0129 | | 1 | |
| cpu_record | vkCmdSetStencilReference | alternate values [trivial dynamic] | 4.2 ± 0 | | 1 | |
| gpu | pair barrier+barrier | idle: one barrier with both (merged) | 0.73 ± 0.305 | | 1 | |
| cpu_record | pair barrier+barrier | idle: one barrier with both (merged) | 63.66 ± 1.01 | | 1 | |
| gpu | reorder copies | copy A 64B; barrier; copy B 64B; barrier | 2571 ± 3.11 | | 1 | |
| cpu_record | reorder copies | copy A 64B; barrier; copy B 64B; barrier | 297.9 ± 27.1 | | 1 | |
| gpu | pair barrier+barrier | copy 4KiB; barrier t->t; barrier color->fragment (two calls) | 1295 ± 83.4 | | 1 | |
| cpu_record | pair barrier+barrier | copy 4KiB; barrier t->t; barrier color->fragment (two calls) | 400.8 ± 13.9 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, clear/store | 4657 ± 2.01e+03 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth d32 1024, clear/store | 2046 ± 795 | | 1 | |
| gpu | vkCmdSetScissor | alternate values, +draw(3, 1px) [trivial dynamic] | 214.2 ± 79.7 | | 1 | |
| cpu_record | vkCmdSetScissor | alternate values, +draw(3, 1px) [trivial dynamic] | 55.32 ± 0.933 | | 1 | |
| gpu | vkCmdBindDescriptorSets | compute, 1 set, alternate [trivial] | -0.02 ± 0.0129 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | compute, 1 set, alternate [trivial] | 17.94 ± 0.129 | | 1 | |
| gpu | vkCmdSetViewport | alternate values, +draw(3, 1px) [trivial dynamic] | 248.2 ± 84.7 | | 1 | |
| cpu_record | vkCmdSetViewport | alternate values, +draw(3, 1px) [trivial dynamic] | 96.68 ± 0.705 | | 1 | |
| gpu | vkCmdBindPipeline | compute, same pipeline again [trivial] | -0.04 ± 0.0172 | | 1 | |
| cpu_record | vkCmdBindPipeline | compute, same pipeline again [trivial] | 6.34 ± 0.0043 | | 1 | |
| gpu | vkCmdPipelineBarrier | image 1024 rgba8 color-attachment<->shader-read, sync1 | 0.78 ± 0.254 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | image 1024 rgba8 color-attachment<->shader-read, sync1 | 96.63 ± 0.0559 | | 1 | |
| gpu | vkCmdSetEvent2/vkCmdWaitEvents2 | set, transfer->transfer, sync2 | 564.8 ± 10.9 | | 1 | |
| cpu_record | vkCmdSetEvent2/vkCmdWaitEvents2 | set, transfer->transfer, sync2 | 25.97 ± 0.193 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth, dontcare/store, +draw(3, half the target) | 3227 ± 61.4 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth, dontcare/store, +draw(3, half the target) | 589.7 ± 31.4 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch shaders trivial<->medium, +draw(3, 1px) [trivial|medium] | 625 ± 2.7 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch shaders trivial<->medium, +draw(3, 1px) [trivial|medium] | 360.8 ± 18.5 | | 1 | |
| gpu | vkCmdBindPipeline | graphics, switch shaders trivial<->medium [trivial|medium] | -0.03 ± 0.0172 | | 1 | |
| cpu_record | vkCmdBindPipeline | graphics, switch shaders trivial<->medium [trivial|medium] | 96.64 ± 0.0473 | | 1 | |
| gpu | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets [trivial] | -0.04 ± 0.0129 | | 1 | |
| cpu_record | vkCmdBindDescriptorSets | 1 set, one dynamic UBO offset, alternate offsets [trivial] | 26.34 ± 0 | | 1 | |
| gpu | vkCmdPipelineBarrier2 | memory all->all, sync2 | 0.91 ± 0.318 | | 1 | |
| cpu_record | vkCmdPipelineBarrier2 | memory all->all, sync2 | 70.44 ± 1.96 | | 1 | |
| gpu | vkCmdSetCullMode | alternate values, +draw(3, 1px) [trivial dynamic] | 89.12 ± 79.6 | | 1 | |
| cpu_record | vkCmdSetCullMode | alternate values, +draw(3, 1px) [trivial dynamic] | 59.54 ± 0.456 | | 1 | |
| gpu | vkCmdPipelineBarrier | memory compute->indirect+vertex-input, sync1 | -0.04 ± 0.0387 | | 1 | |
| cpu_record | vkCmdPipelineBarrier | memory compute->indirect+vertex-input, sync1 | 58.19 ± 0.043 | | 1 | |
| gpu | vkCmdBeginRendering+End | 1 color rgba8 + depth, load/store, +draw(3, half the target) | 3246 ± 239 | | 1 | |
| cpu_record | vkCmdBeginRendering+End | 1 color rgba8 + depth, load/store, +draw(3, half the target) | 589.4 ± 27.2 | | 1 | |
| gpu | vkCmdSetFrontFace | alternate values, +draw(3, 1px) [trivial dynamic] | 102.1 ± 55.4 | | 1 | |
| cpu_record | vkCmdSetFrontFace | alternate values, +draw(3, 1px) [trivial dynamic] | 59.64 ± 0.249 | | 1 | |
| cpu | vkQueueSubmit | empty | 1.076e+04 ± 1.08e+03 | command buffers: 1027 ± 119 | 7 | 18% |
| cpu | vkQueueSubmit | fill64 | 1.17e+04 ± 158 | command buffers: 1074 ± 17.1 | 7 | 3% |
| cpu | vkQueueSubmit2 | empty | 1.053e+04 ± 546 | command buffers: 1110 ± 63 | 7 | 10% |
| cpu | vkQueueSubmit2 | fill64 | 9024 ± 1.87e+03 | command buffers: 1408 ± 263 | 7 | 36% |
| cpu | vkQueueSubmit2 | 1 command buffer empty, timeline signal | 8391 ± 2.3e+03 | | 1 | |
| cpu | vkWaitForFences | signaled fence | 1104 ± 33.4 | | 1 | |
| cpu | vkGetFenceStatus | signaled fence | 1057 ± 20.4 | | 1 | |
| cpu | vkResetFences | unsignaled fence | 916.2 ± 12.3 | | 1 | |
| cpu | vkGetSemaphoreCounterValue | timeline | 955 ± 23.8 | | 1 | |
| cpu | vkWaitSemaphores | value reached | 1175 ± 15.2 | | 1 | |
| cpu | vkSignalSemaphore | host signal | 1325 ± 38.3 | | 1 | |
| cpu | vkWaitForFences | submit+wait round trip | 6.242e+04 ± 3.78e+03 | | 1 | |
| cpu | vkWaitSemaphores | submit+wait round trip | 6.526e+04 ± 9.97e+05 | | 1 | |
| cpu | vkQueueWaitIdle | submit+wait round trip | 6.294e+04 ± 7.94e+03 | | 1 | |
