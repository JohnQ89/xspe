/* vk_pipeline_cache.c - persistent VkPipelineCache seeding, saving, and corrupt-blob recovery test.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#if !defined(_WIN32) && !defined(_POSIX_C_SOURCE)
#define _POSIX_C_SOURCE 200809L
#endif

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <vulkan/vulkan.h>

#include "ctilrt.h"
#include "vulkan.h"
#include "unix.h"
#include "pipeline_record.h"

extern VkPipelineCache CTIL_N(vk_pipeline_cache);

/* the save states' table unix.c's host_state_save/_load read: none here */
const struct ctil_state_var CTIL_N(state)[] = { { NULL, NULL, 0 } };

#define CHECK(cond) do { \
	if (!(cond)) { \
		fprintf(stderr, "FAIL %s:%d: %s\n", __FILE__, __LINE__, #cond); \
		exit(1); \
	} \
} while (0)

/* Valid SPIR-V 1.0 vertex shader (gl_Position = vec4(0, 0, 0, 1)). */
static const uint32_t min_vs_spv[] = {
	0x07230203u, 0x00010000u, 0x0008000bu, 0x00000015u, 0x00000000u, 0x00020011u, 0x00000001u, 0x0006000bu,
	0x00000001u, 0x4c534c47u, 0x6474732eu, 0x3035342eu, 0x00000000u, 0x0003000eu, 0x00000000u, 0x00000001u,
	0x0006000fu, 0x00000000u, 0x00000004u, 0x6e69616du, 0x00000000u, 0x0000000du, 0x00030003u, 0x00000002u,
	0x000001c2u, 0x00040005u, 0x00000004u, 0x6e69616du, 0x00000000u, 0x00060005u, 0x0000000bu, 0x505f6c67u,
	0x65567265u, 0x78657472u, 0x00000000u, 0x00060006u, 0x0000000bu, 0x00000000u, 0x505f6c67u, 0x7469736fu,
	0x006e6f69u, 0x00070006u, 0x0000000bu, 0x00000001u, 0x505f6c67u, 0x746e696fu, 0x657a6953u, 0x00000000u,
	0x00070006u, 0x0000000bu, 0x00000002u, 0x435f6c67u, 0x4470696cu, 0x61747369u, 0x0065636eu, 0x00070006u,
	0x0000000bu, 0x00000003u, 0x435f6c67u, 0x446c6c75u, 0x61747369u, 0x0065636eu, 0x00030005u, 0x0000000du,
	0x00000000u, 0x00030047u, 0x0000000bu, 0x00000002u, 0x00050048u, 0x0000000bu, 0x00000000u, 0x0000000bu,
	0x00000000u, 0x00050048u, 0x0000000bu, 0x00000001u, 0x0000000bu, 0x00000001u, 0x00050048u, 0x0000000bu,
	0x00000002u, 0x0000000bu, 0x00000003u, 0x00050048u, 0x0000000bu, 0x00000003u, 0x0000000bu, 0x00000004u,
	0x00020013u, 0x00000002u, 0x00030021u, 0x00000003u, 0x00000002u, 0x00030016u, 0x00000006u, 0x00000020u,
	0x00040017u, 0x00000007u, 0x00000006u, 0x00000004u, 0x00040015u, 0x00000008u, 0x00000020u, 0x00000000u,
	0x0004002bu, 0x00000008u, 0x00000009u, 0x00000001u, 0x0004001cu, 0x0000000au, 0x00000006u, 0x00000009u,
	0x0006001eu, 0x0000000bu, 0x00000007u, 0x00000006u, 0x0000000au, 0x0000000au, 0x00040020u, 0x0000000cu,
	0x00000003u, 0x0000000bu, 0x0004003bu, 0x0000000cu, 0x0000000du, 0x00000003u, 0x00040015u, 0x0000000eu,
	0x00000020u, 0x00000001u, 0x0004002bu, 0x0000000eu, 0x0000000fu, 0x00000000u, 0x0004002bu, 0x00000006u,
	0x00000010u, 0x00000000u, 0x0004002bu, 0x00000006u, 0x00000011u, 0x3f800000u, 0x0007002cu, 0x00000007u,
	0x00000012u, 0x00000010u, 0x00000010u, 0x00000010u, 0x00000011u, 0x00040020u, 0x00000013u, 0x00000003u,
	0x00000007u, 0x00050036u, 0x00000002u, 0x00000004u, 0x00000000u, 0x00000003u, 0x000200f8u, 0x00000005u,
	0x00050041u, 0x00000013u, 0x00000014u, 0x0000000du, 0x0000000fu, 0x0003003eu, 0x00000014u, 0x00000012u,
	0x000100fdu, 0x00010038u
};

/* Valid SPIR-V 1.0 fragment shader (location 0 out vec4 = vec4(1, 0, 0, 1)). */
static const uint32_t min_fs_spv[] = {
	0x07230203u, 0x00010000u, 0x0008000bu, 0x0000000du, 0x00000000u, 0x00020011u, 0x00000001u, 0x0006000bu,
	0x00000001u, 0x4c534c47u, 0x6474732eu, 0x3035342eu, 0x00000000u, 0x0003000eu, 0x00000000u, 0x00000001u,
	0x0006000fu, 0x00000004u, 0x00000004u, 0x6e69616du, 0x00000000u, 0x00000009u, 0x00030010u, 0x00000004u,
	0x00000007u, 0x00030003u, 0x00000002u, 0x000001c2u, 0x00040005u, 0x00000004u, 0x6e69616du, 0x00000000u,
	0x00030005u, 0x00000009u, 0x00000063u, 0x00040047u, 0x00000009u, 0x0000001eu, 0x00000000u, 0x00020013u,
	0x00000002u, 0x00030021u, 0x00000003u, 0x00000002u, 0x00030016u, 0x00000006u, 0x00000020u, 0x00040017u,
	0x00000007u, 0x00000006u, 0x00000004u, 0x00040020u, 0x00000008u, 0x00000003u, 0x00000007u, 0x0004003bu,
	0x00000008u, 0x00000009u, 0x00000003u, 0x0004002bu, 0x00000006u, 0x0000000au, 0x3f800000u, 0x0004002bu,
	0x00000006u, 0x0000000bu, 0x00000000u, 0x0007002cu, 0x00000007u, 0x0000000cu, 0x0000000au, 0x0000000bu,
	0x0000000bu, 0x0000000au, 0x00050036u, 0x00000002u, 0x00000004u, 0x00000000u, 0x00000003u, 0x000200f8u,
	0x00000005u, 0x0003003eu, 0x00000009u, 0x0000000cu, 0x000100fdu, 0x00010038u
};

/* Valid SPIR-V 1.0 minimal compute shader (local_size 1,1,1, empty main). */
static const uint32_t min_cs_spv[] = {
	0x07230203u, 0x00010000u, 0x0008000bu, 0x00000006u, 0x00000000u,
	0x00020011u, 0x00000001u,
	0x0003000eu, 0x00000000u, 0x00000001u,
	0x0005000fu, 0x00000005u, 0x00000004u, 0x6e69616du, 0x00000000u,
	0x00060010u, 0x00000004u, 0x00000011u, 0x00000001u, 0x00000001u, 0x00000001u,
	0x00020013u, 0x00000002u,
	0x00030021u, 0x00000003u, 0x00000002u,
	0x00050036u, 0x00000002u, 0x00000004u, 0x00000000u, 0x00000003u,
	0x000200f8u, 0x00000005u,
	0x000100fdu,
	0x00010038u
};

static VkPipelineCache g_seen_cache;

static VkResult VKAPI_CALL spy_make(VkDevice dev, VkPipelineCache cache, uint32_t count,
	const VkGraphicsPipelineCreateInfo *infos, const VkAllocationCallbacks *alloc, VkPipeline *out)
{
	g_seen_cache = cache;
	return vkCreateGraphicsPipelines(dev, cache, count, infos, alloc, out);
}

static int build_pipelines(void)
{
	uint64_t dev_u64 = CTIL_N(host_vkp_device)();
	uint64_t layout_u64 = CTIL_N(host_vkp_pipeline_layout)();
	VkShaderModule vs = VK_NULL_HANDLE, fs = VK_NULL_HANDLE, cs = VK_NULL_HANDLE;
	VkShaderModuleCreateInfo smi;
	VkPipelineShaderStageCreateInfo stages[2];
	VkPipelineVertexInputStateCreateInfo vi;
	VkPipelineInputAssemblyStateCreateInfo ia;
	VkPipelineViewportStateCreateInfo vp;
	VkPipelineRasterizationStateCreateInfo rs;
	VkPipelineMultisampleStateCreateInfo ms;
	VkPipelineDepthStencilStateCreateInfo ds;
	VkPipelineColorBlendAttachmentState att;
	VkPipelineColorBlendStateCreateInfo cb;
	VkDynamicState dyn[2];
	VkPipelineDynamicStateCreateInfo dy;
	VkFormat color_fmt = VK_FORMAT_R8G8B8A8_UNORM;
	VkPipelineRenderingCreateInfo ri;
	VkGraphicsPipelineCreateInfo gi;
	VkPipeline gpipe = VK_NULL_HANDLE;
	uint64_t cpipe;
	int32_t r;

	CHECK(dev_u64 != 0 && layout_u64 != 0);
	CHECK(CTIL_N(vk_pipeline_cache) != VK_NULL_HANDLE);

	memset(&smi, 0, sizeof smi);
	smi.sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO;
	smi.codeSize = sizeof min_vs_spv;
	smi.pCode = min_vs_spv;
	CHECK(CTIL_N(host_vk_create_shader_module)(dev_u64, (uint64_t)(uintptr_t)&smi, 0,
		(uint64_t)(uintptr_t)&vs) == VK_SUCCESS);

	smi.codeSize = sizeof min_fs_spv;
	smi.pCode = min_fs_spv;
	CHECK(CTIL_N(host_vk_create_shader_module)(dev_u64, (uint64_t)(uintptr_t)&smi, 0,
		(uint64_t)(uintptr_t)&fs) == VK_SUCCESS);

	smi.codeSize = sizeof min_cs_spv;
	smi.pCode = min_cs_spv;
	CHECK(CTIL_N(host_vk_create_shader_module)(dev_u64, (uint64_t)(uintptr_t)&smi, 0,
		(uint64_t)(uintptr_t)&cs) == VK_SUCCESS);

	memset(stages, 0, sizeof stages);
	stages[0].sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
	stages[0].stage = VK_SHADER_STAGE_VERTEX_BIT;
	stages[0].module = vs;
	stages[0].pName = "main";
	stages[1].sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
	stages[1].stage = VK_SHADER_STAGE_FRAGMENT_BIT;
	stages[1].module = fs;
	stages[1].pName = "main";

	memset(&vi, 0, sizeof vi);
	vi.sType = VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO;
	memset(&ia, 0, sizeof ia);
	ia.sType = VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO;
	ia.topology = VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST;
	memset(&vp, 0, sizeof vp);
	vp.sType = VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO;
	vp.viewportCount = 1;
	vp.scissorCount = 1;
	memset(&rs, 0, sizeof rs);
	rs.sType = VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO;
	rs.polygonMode = VK_POLYGON_MODE_FILL;
	rs.lineWidth = 1.0f;
	memset(&ms, 0, sizeof ms);
	ms.sType = VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO;
	ms.rasterizationSamples = VK_SAMPLE_COUNT_1_BIT;
	memset(&ds, 0, sizeof ds);
	ds.sType = VK_STRUCTURE_TYPE_PIPELINE_DEPTH_STENCIL_STATE_CREATE_INFO;
	memset(&att, 0, sizeof att);
	att.colorWriteMask = 0xf;
	memset(&cb, 0, sizeof cb);
	cb.sType = VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO;
	cb.attachmentCount = 1;
	cb.pAttachments = &att;
	dyn[0] = VK_DYNAMIC_STATE_VIEWPORT;
	dyn[1] = VK_DYNAMIC_STATE_SCISSOR;
	memset(&dy, 0, sizeof dy);
	dy.sType = VK_STRUCTURE_TYPE_PIPELINE_DYNAMIC_STATE_CREATE_INFO;
	dy.dynamicStateCount = 2;
	dy.pDynamicStates = dyn;
	memset(&ri, 0, sizeof ri);
	ri.sType = VK_STRUCTURE_TYPE_PIPELINE_RENDERING_CREATE_INFO;
	ri.colorAttachmentCount = 1;
	ri.pColorAttachmentFormats = &color_fmt;

	memset(&gi, 0, sizeof gi);
	gi.sType = VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO;
	gi.pNext = &ri;
	gi.stageCount = 2;
	gi.pStages = stages;
	gi.pVertexInputState = &vi;
	gi.pInputAssemblyState = &ia;
	gi.pViewportState = &vp;
	gi.pRasterizationState = &rs;
	gi.pMultisampleState = &ms;
	gi.pDepthStencilState = &ds;
	gi.pColorBlendState = &cb;
	gi.pDynamicState = &dy;
	gi.layout = (VkPipelineLayout)(uintptr_t)layout_u64;
	gi.basePipelineIndex = -1;

	g_seen_cache = VK_NULL_HANDLE;
	CTIL_N(vk_record_inner)(spy_make);
	r = CTIL_N(host_vk_create_graphics_pipelines)(dev_u64, 0, 1, (uint64_t)(uintptr_t)&gi, 0,
		(uint64_t)(uintptr_t)&gpipe);
	CTIL_N(vk_record_inner)(NULL);
	CHECK(r == VK_SUCCESS && gpipe != VK_NULL_HANDLE);
	CHECK(g_seen_cache == CTIL_N(vk_pipeline_cache));

	cpipe = CTIL_N(host_vkp_compute_pipeline)((uint64_t)(uintptr_t)cs);
	CHECK(cpipe != 0);

	CTIL_N(host_vk_destroy_pipeline)(dev_u64, cpipe, 0);
	CTIL_N(host_vk_destroy_pipeline)(dev_u64, (uint64_t)(uintptr_t)gpipe, 0);
	CTIL_N(host_vk_destroy_shader_module)(dev_u64, (uint64_t)(uintptr_t)cs, 0);
	CTIL_N(host_vk_destroy_shader_module)(dev_u64, (uint64_t)(uintptr_t)fs, 0);
	CTIL_N(host_vk_destroy_shader_module)(dev_u64, (uint64_t)(uintptr_t)vs, 0);
	return 0;
}

void CTIL_N(main)(void)
{
	int32_t r;
	char mode[32] = "cold";
	FILE *f = fopen("mode.txt", "rb");
	if (f) {
		if (fscanf(f, "%31s", mode) != 1)
			snprintf(mode, sizeof mode, "cold");
		fclose(f);
	}

	if (strcmp(mode, "badhdr") == 0) {
		unsigned long long hi = 0, lo = 0;
		FILE *kf = fopen("badkey.txt", "rb");
		if (kf) {
			if (fscanf(kf, "%llx_%llx", &hi, &lo) == 2) {
				uint8_t bad[64];
				memset(bad, 0xA5, sizeof bad);
				/* valid XSBC blobcache checksum, invalid Vulkan pipeline cache headerVersion */
				CHECK(CTIL_N(host_blobcache_put)((uint64_t)lo, (uint64_t)hi, bad, (uint32_t)sizeof bad) == 1);
			}
			fclose(kf);
		}
	}

	r = CTIL_N(host_vkp_open)(64, 64, 2);
	if (r < 0) {
		printf("SKIP: no Vulkan device (open=%d)\n", (int)r);
		return;
	}
	CHECK(CTIL_N(vk_pipeline_cache) != VK_NULL_HANDLE);
	if (strcmp(mode, "empty") != 0) {
		if (build_pipelines() != 0) {
			CTIL_N(host_vkp_close)();
			exit(1);
		}
	}
	CTIL_N(host_vkp_close)();
	CHECK(CTIL_N(vk_pipeline_cache) == VK_NULL_HANDLE);
	printf("vk_pipeline_cache %s ok\n", mode);
}
