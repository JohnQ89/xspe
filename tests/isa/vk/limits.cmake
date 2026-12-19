# SPDX-License-Identifier: GPL-3.0-or-later
# The build's Vulkan limits, through ctil only (no ECL).
#
#   cmake -DCTIL=... -DPREFIX=... -DCC="cc;flags" -DRT=<resolute dir> -DGEN=<build>/gen -DT=<this dir>
#         -DOUT=<dir> -DLISP="core;vk files" -DPART=load|fold|device|spec [-DSPEC=gen/limits.lisp
#         -DVKDEVICE=cmake/vkdevice.cmake -DAPI=1.3] -P limits.cmake
#
# load    the tables load in ctil --eval and every name has a value of its kind (limits.lisp)
# fold    vk-limit & co. lowered to C are constants: no table, no call in the C, and the
#         program, ctil --eval and vklimits.h (limitsh.c) print the same values (limfold.lisp)
# device  the device's values meet the spec's requirements (limdev.lisp)
# spec    the spec's values at Vulkan 1.3 from a spec-mode vklimits.lisp (limspec.lisp,
#         against -DEXPECTED=tests/golden/vk_limits_spec.out; -DACCEPT=ON writes it)
cmake_minimum_required(VERSION 3.28)
# ctil's options from the test (-DCTIL_OPTS=@<file>, tests/CMakeLists.txt): ctil reads no environment variable
if(CTIL_OPTS)
    list(APPEND CTIL ${CTIL_OPTS})
endif()
include(${CMAKE_CURRENT_LIST_DIR}/../../caches.cmake)
include(${CMAKE_CURRENT_LIST_DIR}/../../prefix.cmake)
include(${CMAKE_CURRENT_LIST_DIR}/../../goldcmp.cmake)
file(MAKE_DIRECTORY ${OUT})

function(ctil_eval out)
    execute_process(COMMAND ${CTIL} --eval ${ctil_cache_args} ${ARGN} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "ctil --eval failed (${rc}): ${e}")
    endif()
    set(${out} "${o}" PARENT_SCOPE)
endfunction()

function(require_ok text name)
    message("${text}")
    if(text MATCHES "FAIL" OR NOT text MATCHES "${name} ok")
        message(FATAL_ERROR "${name} failed")
    endif()
endfunction()

if(PART STREQUAL "load")
    ctil_eval(o ${LISP} ${T}/limits.lisp)
    require_ok("${o}" vk_limits)
elseif(PART STREQUAL "device")
    ctil_eval(o ${LISP} ${T}/limdev.lisp)
    require_ok("${o}" vk_limits_device)
elseif(PART STREQUAL "fold")
    ctil_eval(want ${LISP} ${T}/limfold.lisp ${T}/limrun.lisp)
    execute_process(COMMAND ${CTIL} --emit ${OUT}/limfold.c ${ctil_cache_args} -R ${host_res} ${ctil_prefix} ${LISP} ${T}/limfold.lisp
        ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "ctil --emit failed: ${e}")
    endif()
    # nothing of the tables reaches the C: no hash table, entry or lookup
    file(READ ${OUT}/limfold.c c)
    foreach(trace vk_limit vkl_ vk_spec_requirement vk_device)
        string(TOLOWER "${c}" lc)
        if(lc MATCHES "${trace}")
            message(FATAL_ERROR "${OUT}/limfold.c mentions '${trace}': a limit is not a constant")
        endif()
    endforeach()
    xspe_cc_build(${OUT}/limfold${host_exe}
        FLAGS -std=c99 -ffp-contract=off -O2 -Wall -Wextra -Werror -Wno-unused-variable -Wno-unused-label
            -Wno-unused-parameter -Wno-unused-function -Wno-unused-but-set-variable ${cc_prefix} ${host_inc}
        SOURCES ${OUT}/limfold.c ${host_src}
        LINK ${host_libs})
    execute_process(COMMAND ${OUT}/limfold${host_exe} OUTPUT_VARIABLE got RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0 OR NOT got STREQUAL want)
        message(FATAL_ERROR "the lowered program (${rc}):\n${got}\nctil --eval:\n${want}")
    endif()
    xspe_cc_build(${OUT}/limitsh${host_exe}
        FLAGS -std=c99 -ffp-contract=off -Wall -Wextra -Werror "-DVKL(x)=${prefix_env}_VK_##x" -I${GEN}
        SOURCES ${T}/limitsh.c)
    execute_process(COMMAND ${OUT}/limitsh${host_exe} OUTPUT_VARIABLE goth RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0 OR NOT goth STREQUAL want)
        message(FATAL_ERROR "vklimits.h (${rc}):\n${goth}\nctil --eval:\n${want}")
    endif()
    message("${want}")
elseif(PART STREQUAL "spec")
    # a spec-mode vklimits.lisp in place of the build's
    execute_process(COMMAND ${CMAKE_COMMAND} -DMODE=spec -DSPEC=${SPEC} -DAPI=${API} -DPREFIX=${PREFIX}
            -DOUT=${OUT}/spec -P ${VKDEVICE} RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "vkdevice.cmake MODE=spec failed")
    endif()
    set(lisp)
    foreach(f ${LISP})
        if(f MATCHES "/vklimits\\.lisp$")
            set(f ${OUT}/spec/vklimits.lisp)
        elseif(f MATCHES "/gpumodel\\.lisp$")
            # the build GPU's cost model, which the spec's device is not
            continue()
        endif()
        list(APPEND lisp ${f})
    endforeach()
    ctil_eval(o ${lisp} ${T}/limspec.lisp)
    golden_check("${o}" ${EXPECTED})
    # A conforming Vulkan 1.4 device lacking optional Vulkan 1.2 features (such as
    # samplerFilterMinmax on Maxwell 1st-gen GPUs) must be accepted in MODE=device
    # with KIT_VK_FEATURE_SAMPLER_FILTER_MINMAX=0 instead of falling back to spec.
    file(MAKE_DIRECTORY ${OUT}/opt12)
    file(WRITE ${OUT}/opt12/dev.json
"{
  \"profiles\": { \"VP_TEST_opt12\": { \"label\": \"Mock Vulkan 1.4 without optional 1.2 features\" } },
  \"capabilities\": {
    \"cap0\": {
      \"features\": {
        \"VkPhysicalDeviceFeatures\": { \"robustBufferAccess\": true },
        \"VkPhysicalDeviceVulkan11Features\": { \"multiview\": true },
        \"VkPhysicalDeviceVulkan12Features\": {
          \"samplerMirrorClampToEdge\": false,
          \"drawIndirectCount\": false,
          \"descriptorIndexing\": false,
          \"samplerFilterMinmax\": false,
          \"imagelessFramebuffer\": true,
          \"uniformBufferStandardLayout\": true,
          \"shaderSubgroupExtendedTypes\": true,
          \"separateDepthStencilLayouts\": true,
          \"hostQueryReset\": true,
          \"timelineSemaphore\": true,
          \"bufferDeviceAddress\": true,
          \"vulkanMemoryModel\": true,
          \"vulkanMemoryModelDeviceScope\": true,
          \"shaderOutputViewportIndex\": false,
          \"shaderOutputLayer\": false,
          \"subgroupBroadcastDynamicId\": true
        },
        \"VkPhysicalDeviceVulkan13Features\": {
          \"robustImageAccess\": true,
          \"inlineUniformBlock\": true,
          \"pipelineCreationCacheControl\": true,
          \"shaderDemoteToHelperInvocation\": true,
          \"shaderTerminateInvocation\": true,
          \"subgroupSizeControl\": true,
          \"computeFullSubgroups\": true,
          \"synchronization2\": true,
          \"shaderZeroInitializeWorkgroupMemory\": true,
          \"dynamicRendering\": true,
          \"shaderIntegerDotProduct\": true,
          \"maintenance4\": true
        }
      },
      \"properties\": {
        \"VkPhysicalDeviceProperties\": {
          \"apiVersion\": 4211000,
          \"driverVersion\": 1,
          \"vendorID\": 4318,
          \"deviceID\": 4929,
          \"deviceName\": \"Mock GM108\",
          \"limits\": {
            \"maxImageDimension1D\": 16384, \"maxImageDimension2D\": 16384, \"maxImageDimension3D\": 2048,
            \"maxImageDimensionCube\": 16384, \"maxImageArrayLayers\": 2048, \"maxTexelBufferElements\": 134217728,
            \"maxUniformBufferRange\": 65536, \"maxStorageBufferRange\": 134217728, \"maxPushConstantsSize\": 256,
            \"maxMemoryAllocationCount\": 4096, \"maxSamplerAllocationCount\": 4000, \"bufferImageGranularity\": 1024,
            \"sparseAddressSpaceSize\": 0, \"maxBoundDescriptorSets\": 8, \"maxPerStageDescriptorSamplers\": 16,
            \"maxPerStageDescriptorUniformBuffers\": 15, \"maxPerStageDescriptorStorageBuffers\": 8,
            \"maxPerStageDescriptorSampledImages\": 16, \"maxPerStageDescriptorStorageImages\": 8,
            \"maxPerStageDescriptorInputAttachments\": 8, \"maxPerStageResources\": 200,
            \"maxDescriptorSetSamplers\": 96, \"maxDescriptorSetUniformBuffers\": 90,
            \"maxDescriptorSetUniformBuffersDynamic\": 8, \"maxDescriptorSetStorageBuffers\": 24,
            \"maxDescriptorSetStorageBuffersDynamic\": 4, \"maxDescriptorSetSampledImages\": 96,
            \"maxDescriptorSetStorageImages\": 24, \"maxDescriptorSetInputAttachments\": 8,
            \"maxVertexInputAttributes\": 16, \"maxVertexInputBindings\": 16, \"maxVertexInputAttributeOffset\": 2047,
            \"maxVertexInputBindingStride\": 2048, \"maxVertexOutputComponents\": 64,
            \"maxTessellationGenerationLevel\": 0, \"maxTessellationPatchSize\": 0,
            \"maxTessellationControlPerVertexInputComponents\": 0, \"maxTessellationControlPerVertexOutputComponents\": 0,
            \"maxTessellationControlPerPatchOutputComponents\": 0, \"maxTessellationControlTotalOutputComponents\": 0,
            \"maxTessellationEvaluationInputComponents\": 0, \"maxTessellationEvaluationOutputComponents\": 0,
            \"maxGeometryShaderInvocations\": 0, \"maxGeometryInputComponents\": 0,
            \"maxGeometryOutputComponents\": 0, \"maxGeometryOutputVertices\": 0,
            \"maxGeometryTotalOutputComponents\": 0, \"maxFragmentInputComponents\": 64,
            \"maxFragmentOutputAttachments\": 4, \"maxFragmentDualSrcAttachments\": 0,
            \"maxFragmentCombinedOutputResources\": 8,
            \"maxComputeSharedMemorySize\": 32768, \"maxComputeWorkGroupCount\": [65535, 65535, 65535],
            \"maxComputeWorkGroupInvocations\": 1024, \"maxComputeWorkGroupSize\": [1024, 1024, 64],
            \"subPixelPrecisionBits\": 8, \"subTexelPrecisionBits\": 8, \"mipmapPrecisionBits\": 8,
            \"maxDrawIndexedIndexValue\": 4294967295, \"maxDrawIndirectCount\": 1, \"maxSamplerLodBias\": 2.0,
            \"maxSamplerAnisotropy\": 16.0, \"maxViewports\": 16, \"maxViewportDimensions\": [16384, 16384],
            \"viewportBoundsRange\": [-32768.0, 32767.0], \"viewportSubPixelBits\": 8, \"minMemoryMapAlignment\": 64,
            \"minTexelBufferOffsetAlignment\": 64, \"minUniformBufferOffsetAlignment\": 64,
            \"minStorageBufferOffsetAlignment\": 64, \"minTexelOffset\": -8, \"maxTexelOffset\": 7,
            \"minTexelGatherOffset\": -8, \"maxTexelGatherOffset\": 7, \"minInterpolationOffset\": 0.0,
            \"maxInterpolationOffset\": 0.0, \"subPixelInterpolationOffsetBits\": 0,
            \"maxFramebufferWidth\": 16384, \"maxFramebufferHeight\": 16384, \"maxFramebufferLayers\": 2048,
            \"framebufferColorSampleCounts\": [\"VK_SAMPLE_COUNT_1_BIT\", \"VK_SAMPLE_COUNT_4_BIT\"],
            \"framebufferDepthSampleCounts\": [\"VK_SAMPLE_COUNT_1_BIT\", \"VK_SAMPLE_COUNT_4_BIT\"],
            \"framebufferStencilSampleCounts\": [\"VK_SAMPLE_COUNT_1_BIT\", \"VK_SAMPLE_COUNT_4_BIT\"],
            \"framebufferNoAttachmentsSampleCounts\": [\"VK_SAMPLE_COUNT_1_BIT\", \"VK_SAMPLE_COUNT_4_BIT\"],
            \"maxColorAttachments\": 8,
            \"sampledImageColorSampleCounts\": [\"VK_SAMPLE_COUNT_1_BIT\", \"VK_SAMPLE_COUNT_4_BIT\"],
            \"sampledImageIntegerSampleCounts\": [\"VK_SAMPLE_COUNT_1_BIT\", \"VK_SAMPLE_COUNT_4_BIT\"],
            \"sampledImageDepthSampleCounts\": [\"VK_SAMPLE_COUNT_1_BIT\", \"VK_SAMPLE_COUNT_4_BIT\"],
            \"sampledImageStencilSampleCounts\": [\"VK_SAMPLE_COUNT_1_BIT\", \"VK_SAMPLE_COUNT_4_BIT\"],
            \"storageImageSampleCounts\": [\"VK_SAMPLE_COUNT_1_BIT\"],
            \"maxSampleMaskWords\": 1, \"maxClipDistances\": 8, \"maxCullDistances\": 8,
            \"maxCombinedClipAndCullDistances\": 8, \"discreteQueuePriorities\": 2,
            \"pointSizeRange\": [1.0, 64.0], \"lineWidthRange\": [1.0, 64.0],
            \"pointSizeGranularity\": 0.125, \"lineWidthGranularity\": 0.125, \"nonCoherentAtomSize\": 64
          }
        },
        \"VkPhysicalDeviceVulkan11Properties\": {
          \"subgroupSize\": 32,
          \"subgroupSupportedStages\": [\"VK_SHADER_STAGE_COMPUTE_BIT\", \"VK_SHADER_STAGE_FRAGMENT_BIT\"],
          \"subgroupSupportedOperations\": [\"VK_SUBGROUP_FEATURE_BASIC_BIT\"],
          \"maxMultiviewViewCount\": 6, \"maxMultiviewInstanceIndex\": 134217727,
          \"maxPerSetDescriptors\": 1024, \"maxMemoryAllocationSize\": 1073741824
        },
        \"VkPhysicalDeviceVulkan12Properties\": {
          \"shaderSignedZeroInfNanPreserveFloat16\": false, \"shaderSignedZeroInfNanPreserveFloat32\": false,
          \"shaderSignedZeroInfNanPreserveFloat64\": false, \"shaderDenormPreserveFloat16\": false,
          \"shaderDenormPreserveFloat32\": false, \"shaderDenormPreserveFloat64\": false,
          \"shaderDenormFlushToZeroFloat16\": false, \"shaderDenormFlushToZeroFloat32\": false,
          \"shaderDenormFlushToZeroFloat64\": false, \"shaderRoundingModeRTEFloat16\": false,
          \"shaderRoundingModeRTEFloat32\": false, \"shaderRoundingModeRTEFloat64\": false,
          \"shaderRoundingModeRTZFloat16\": false, \"shaderRoundingModeRTZFloat32\": false,
          \"shaderRoundingModeRTZFloat64\": false, \"maxUpdateAfterBindDescriptorsInAllPools\": 0,
          \"shaderUniformBufferArrayNonUniformIndexingNative\": false,
          \"shaderSampledImageArrayNonUniformIndexingNative\": false,
          \"shaderStorageBufferArrayNonUniformIndexingNative\": false,
          \"shaderStorageImageArrayNonUniformIndexingNative\": false,
          \"shaderInputAttachmentArrayNonUniformIndexingNative\": false,
          \"robustBufferAccessUpdateAfterBind\": false, \"quadDivergentImplicitLod\": false,
          \"maxPerStageDescriptorUpdateAfterBindSamplers\": 0, \"maxPerStageDescriptorUpdateAfterBindUniformBuffers\": 0,
          \"maxPerStageDescriptorUpdateAfterBindStorageBuffers\": 0, \"maxPerStageDescriptorUpdateAfterBindSampledImages\": 0,
          \"maxPerStageDescriptorUpdateAfterBindStorageImages\": 0, \"maxPerStageDescriptorUpdateAfterBindInputAttachments\": 0,
          \"maxPerStageUpdateAfterBindResources\": 0, \"maxDescriptorSetUpdateAfterBindSamplers\": 0,
          \"maxDescriptorSetUpdateAfterBindUniformBuffers\": 0, \"maxDescriptorSetUpdateAfterBindUniformBuffersDynamic\": 0,
          \"maxDescriptorSetUpdateAfterBindStorageBuffers\": 0, \"maxDescriptorSetUpdateAfterBindStorageBuffersDynamic\": 0,
          \"maxDescriptorSetUpdateAfterBindSampledImages\": 0, \"maxDescriptorSetUpdateAfterBindStorageImages\": 0,
          \"maxDescriptorSetUpdateAfterBindInputAttachments\": 0,
          \"supportedDepthResolveModes\": [], \"supportedStencilResolveModes\": [],
          \"independentResolveNone\": false, \"independentResolve\": false,
          \"filterMinmaxSingleComponentFormats\": false, \"filterMinmaxImageComponentMapping\": false,
          \"maxTimelineSemaphoreValueDifference\": 2147483647,
          \"framebufferIntegerColorSampleCounts\": [\"VK_SAMPLE_COUNT_1_BIT\"]
        },
        \"VkPhysicalDeviceVulkan13Properties\": {
          \"maxComputeWorkgroupSubgroups\": 0, \"requiredSubgroupSizeStages\": [],
          \"maxInlineUniformBlockSize\": 256, \"maxPerStageDescriptorInlineUniformBlocks\": 4,
          \"maxPerStageDescriptorUpdateAfterBindInlineUniformBlocks\": 4,
          \"maxDescriptorSetInlineUniformBlocks\": 4,
          \"maxDescriptorSetUpdateAfterBindInlineUniformBlocks\": 4,
          \"maxInlineUniformTotalSize\": 256,
          \"integerDotProduct8BitUnsignedAccelerated\": false, \"integerDotProduct8BitSignedAccelerated\": false,
          \"integerDotProduct8BitMixedSignednessAccelerated\": false,
          \"integerDotProduct4x8BitPackedUnsignedAccelerated\": false, \"integerDotProduct4x8BitPackedSignedAccelerated\": false,
          \"integerDotProduct4x8BitPackedMixedSignednessAccelerated\": false,
          \"integerDotProduct16BitUnsignedAccelerated\": false, \"integerDotProduct16BitSignedAccelerated\": false,
          \"integerDotProduct16BitMixedSignednessAccelerated\": false,
          \"integerDotProduct32BitUnsignedAccelerated\": false, \"integerDotProduct32BitSignedAccelerated\": false,
          \"integerDotProduct32BitMixedSignednessAccelerated\": false,
          \"integerDotProduct64BitUnsignedAccelerated\": false, \"integerDotProduct64BitSignedAccelerated\": false,
          \"integerDotProduct64BitMixedSignednessAccelerated\": false,
          \"integerDotProductAccumulatingSaturating8BitUnsignedAccelerated\": false,
          \"integerDotProductAccumulatingSaturating8BitSignedAccelerated\": false,
          \"integerDotProductAccumulatingSaturating8BitMixedSignednessAccelerated\": false,
          \"integerDotProductAccumulatingSaturating4x8BitPackedUnsignedAccelerated\": false,
          \"integerDotProductAccumulatingSaturating4x8BitPackedSignedAccelerated\": false,
          \"integerDotProductAccumulatingSaturating4x8BitPackedMixedSignednessAccelerated\": false,
          \"integerDotProductAccumulatingSaturating16BitUnsignedAccelerated\": false,
          \"integerDotProductAccumulatingSaturating16BitSignedAccelerated\": false,
          \"integerDotProductAccumulatingSaturating16BitMixedSignednessAccelerated\": false,
          \"integerDotProductAccumulatingSaturating32BitUnsignedAccelerated\": false,
          \"integerDotProductAccumulatingSaturating32BitSignedAccelerated\": false,
          \"integerDotProductAccumulatingSaturating32BitMixedSignednessAccelerated\": false,
          \"integerDotProductAccumulatingSaturating64BitUnsignedAccelerated\": false,
          \"integerDotProductAccumulatingSaturating64BitSignedAccelerated\": false,
          \"integerDotProductAccumulatingSaturating64BitMixedSignednessAccelerated\": false,
          \"maxBufferSize\": 1073741824
        }
      }
    }
  }
}
")
    execute_process(COMMAND ${CMAKE_COMMAND} -DMODE=device -DSPEC=${SPEC} -DAPI=${API} -DPREFIX=${PREFIX}
            -DJSON=${OUT}/opt12/dev.json -DOUT=${OUT}/opt12 -P ${VKDEVICE}
            OUTPUT_VARIABLE d_out ERROR_VARIABLE d_err RESULT_VARIABLE d_rc)
    if(NOT d_rc EQUAL 0)
        message(FATAL_ERROR "vkdevice.cmake MODE=device rejected optional-1.2 device (${d_rc}): ${d_out}${d_err}")
    endif()
    file(READ ${OUT}/opt12/vklimits.h opt12_h)
    string(TOUPPER "${PREFIX}_VK_" opt12_cpre)
    if(NOT opt12_h MATCHES "#define ${opt12_cpre}FEATURE_SAMPLER_FILTER_MINMAX 0")
        message(FATAL_ERROR "vkdevice.cmake did not emit ${opt12_cpre}FEATURE_SAMPLER_FILTER_MINMAX 0")
    endif()
    if(NOT opt12_h MATCHES "#define ${opt12_cpre}FEATURE_SAMPLER_MIRROR_CLAMP_TO_EDGE 0")
        message(FATAL_ERROR "vkdevice.cmake did not emit ${opt12_cpre}FEATURE_SAMPLER_MIRROR_CLAMP_TO_EDGE 0")
    endif()
    file(READ ${OUT}/opt12/vklimits.lisp opt12_lisp)
    if(opt12_lisp MATCHES "\\(vk-device sampler-filter-minmax t\\)")
        message(FATAL_ERROR "vkdevice.cmake unexpectedly enabled sampler-filter-minmax")
    endif()
    if(opt12_lisp MATCHES "\\(vk-device sampler-mirror-clamp-to-edge t\\)")
        message(FATAL_ERROR "vkdevice.cmake unexpectedly enabled sampler-mirror-clamp-to-edge")
    endif()
else()
    message(FATAL_ERROR "PART=${PART}: load, fold, device or spec")
endif()
