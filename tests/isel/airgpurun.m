// SPDX-License-Identifier: GPL-3.0-or-later
// airgpurun: run the AIR differential cases (tests/isel/airgpu_selftest.lisp and
// guest AIR tests that print their cases and modules) on the Metal device and
// compare with the reference interpreter.
//
// airgpurun DIR reads DIR/cases: one line per case,
//   NAME INVOCATIONS COMPARE-MASK ABS REL
// and for each case DIR/NAME.metallib (a compute kernel cs_main from the
// translator's harness mode), NAME.u0 and NAME.u1 (the constant banks at
// buffer(16) and buffer(17)), NAME.in (buffer(0): 64 vec4s per invocation,
// inputs in slots 0..31) and NAME.want (the reference: 64 vec4s per
// invocation). NAME.skip, when there is one (64 words per invocation, bit c
// of word 32 + k: component c of slot 32 + k), names lanes to skip. In float
// mode, lanes the reference marks non-finite are counted too, never compared;
// in bit mode every word not in .skip is compared. A case that compares no
// lanes fails. Prints one line per case; exits 1 on a mismatch, 77 (SKIP)
// without a device.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../isa/air/airlib.h"

static void *slurp(const char *dir, const char *name, const char *ext, size_t *n)
{
	char path[1024];
	FILE *f;
	void *p;
	long len;
	snprintf(path, sizeof path, "%s/%s%s", dir, name, ext);
	f = fopen(path, "rb");
	if (!f) {
		fprintf(stderr, "airgpurun: cannot open %s\n", path);
		exit(2);
	}
	fseek(f, 0, SEEK_END);
	len = ftell(f);
	if (len < 0) {
		fprintf(stderr, "airgpurun: cannot size %s\n", path);
		fclose(f);
		exit(2);
	}
	fseek(f, 0, SEEK_SET);
	p = calloc(1, (size_t)len + 16);
	if (!p || fread(p, 1, (size_t)len, f) != (size_t)len) {
		fprintf(stderr, "airgpurun: cannot read %s\n", path);
		exit(2);
	}
	fclose(f);
	*n = (size_t)len;
	return p;
}

static void *slurp_optional(const char *dir, const char *name, const char *ext, size_t *n)
{
	char path[1024];
	FILE *f;
	snprintf(path, sizeof path, "%s/%s%s", dir, name, ext);
	f = fopen(path, "rb");
	if (!f) {
		*n = 0;
		return NULL;
	}
	fclose(f);
	return slurp(dir, name, ext, n);
}

static id<MTLBuffer> make_buffer(id<MTLDevice> dev, const void *bytes, size_t n)
{
	size_t alloc = n == 0 ? 16 : n;
	id<MTLBuffer> b = [dev newBufferWithLength:alloc options:MTLResourceStorageModeShared];
	if (!b)
		return nil;
	if (bytes && n > 0)
		memcpy(b.contents, bytes, n);
	return b;
}

static int run_case(NSString *dir, const char *name, uint32_t invocations, uint32_t mask,
	double abs_tol, double rel_tol, id<MTLDevice> dev, id<MTLCommandQueue> queue)
{
	size_t nu0 = 0, nu1 = 0, nin = 0, nwant = 0, nskip = 0, need_case = 0;
	void *u0 = slurp_optional(dir.UTF8String, name, ".u0", &nu0);
	void *u1 = slurp_optional(dir.UTF8String, name, ".u1", &nu1);
	void *in = slurp(dir.UTF8String, name, ".in", &nin);
	void *want = slurp(dir.UTF8String, name, ".want", &nwant);
	void *skip = slurp_optional(dir.UTF8String, name, ".skip", &nskip);
	id<MTLBuffer> bin = nil, bu0 = nil, bu1 = nil;
	id<MTLLibrary> lib = nil;
	id<MTLFunction> fn = nil;
	id<MTLComputePipelineState> pso = nil;
	MTLComputePipelineReflection *refl = nil;
	int use16 = 0, use17 = 0;
	id<MTLCommandBuffer> cb = nil;
	id<MTLComputeCommandEncoder> enc = nil;
	NSError *err = nil;
	uint32_t bad = 0, compared = 0, skipped_skip = 0, skipped_nonfinite = 0, g, k, c;
	const uint32_t *got, *wants, *skipw;
	int rc = 1;

	if (invocations == 0) {
		fprintf(stderr, "airgpurun: %s: no invocations\n", name);
		goto done;
	}
	need_case = (size_t)invocations * 64u * 16u;
	if (nin < need_case || nwant < need_case) {
		fprintf(stderr, "airgpurun: %s: %u invocations need %zu bytes in .in and .want (got %zu and %zu)\n",
			name, invocations, need_case, nin, nwant);
		goto done;
	}
	if (skip && nskip < (size_t)invocations * 64u * 4u) {
		fprintf(stderr, "airgpurun: %s: .skip has %zu bytes, %u invocations need %zu\n",
			name, nskip, invocations, (size_t)invocations * 64u * 4u);
		goto done;
	}
	lib = load_lib(dev, [dir stringByAppendingPathComponent:
		[NSString stringWithFormat:@"%s.metallib", name]]);
	if (!lib) {
		fprintf(stderr, "airgpurun: %s: cannot load metallib\n", name);
		goto done;
	}
	fn = [lib newFunctionWithName:@"cs_main"];
	if (!fn) {
		fprintf(stderr, "airgpurun: %s: no function cs_main\n", name);
		goto done;
	}
	pso = [dev newComputePipelineStateWithFunction:fn options:MTLPipelineOptionBindingInfo reflection:&refl error:&err];
	if (!pso) {
		fprintf(stderr, "airgpurun: %s: compute pipeline failed: %s\n", name,
			err ? err.localizedDescription.UTF8String : "no error");
		goto done;
	}
	{
		NSArray<id<MTLBinding>> *bs = refl ? refl.bindings : nil;
		for (id<MTLBinding> b in bs) {
			if (b.type == MTLBindingTypeBuffer && b.used) {
				if (b.index == 16) use16 = 1;
				if (b.index == 17) use17 = 1;
			}
		}
	}
	if (!refl && (u0 || u1)) {
		fprintf(stderr, "airgpurun: %s: constant-bank files present but pipeline reflection is nil\n", name);
		goto done;
	}
	if ((use16 && (!u0 || nu0 == 0)) || (use17 && (!u1 || nu1 == 0))) {
		int bank = (use16 && (!u0 || nu0 == 0)) ? 16 : 17;
		fprintf(stderr, "airgpurun: %s: kernel uses constant bank %d without its .%s file\n",
			name, bank, bank == 16 ? "u0" : "u1");
		goto done;
	}
	bin = make_buffer(dev, in, nin);
	bu0 = make_buffer(dev, u0, nu0);
	bu1 = make_buffer(dev, u1, nu1);
	if (!bin || !bu0 || !bu1) {
		fprintf(stderr, "airgpurun: %s: cannot allocate buffers\n", name);
		goto done;
	}
	cb = [queue commandBuffer];
	enc = [cb computeCommandEncoder];
	if (!cb || !enc) {
		fprintf(stderr, "airgpurun: %s: cannot make a compute encoder\n", name);
		goto done;
	}
	[enc setComputePipelineState:pso];
	[enc setBuffer:bin offset:0 atIndex:0];
	if (use16 && nu0 > 0)
		[enc setBuffer:bu0 offset:0 atIndex:16];
	if (use17 && nu1 > 0)
		[enc setBuffer:bu1 offset:0 atIndex:17];
	[enc dispatchThreadgroups:MTLSizeMake(1, 1, 1) threadsPerThreadgroup:MTLSizeMake(invocations, 1, 1)];
	[enc endEncoding];
	[cb commit];
	[cb waitUntilCompleted];
	if (cb.status != MTLCommandBufferStatusCompleted) {
		fprintf(stderr, "airgpurun: %s: command buffer failed: %s\n", name,
			cb.error ? cb.error.localizedDescription.UTF8String : "status error");
		goto done;
	} else if (cb.error) {
		fprintf(stderr, "airgpurun: %s: command buffer error: %s\n", name,
			cb.error.localizedDescription.UTF8String);
		goto done;
	}

	got = (const uint32_t *)bin.contents;
	wants = (const uint32_t *)want;
	skipw = (const uint32_t *)skip;
	for (g = 0; g < invocations && bad < 4; g++)
		for (k = 0; k < 32; k++) {
			if (!(mask & (1u << k)))
				continue;
			for (c = 0; c < 4; c++) {
				uint32_t at = (g * 64 + 32 + k) * 4 + c;
				float a, b;
				if (skip && (size_t)(g * 64 + 32 + k) < nskip / 4 &&
				    (skipw[g * 64 + 32 + k] >> c & 1u)) {
					skipped_skip++;
					continue;
				}
				if (at >= nwant / 4 || at >= nin / 4) {
					if (bad++ < 4)
						printf("%s: invocation %u slot %u.%c: missing reference word\n", name, g,
						       32 + k, "xyzw"[c]);
					continue;
				}
				memcpy(&a, &got[at], 4);
				memcpy(&b, &wants[at], 4);
				if (abs_tol < 0) {
					uint32_t wa, wb;
					memcpy(&wa, &got[at], 4);
					memcpy(&wb, &wants[at], 4);
					compared++;
					if (wa != wb && bad++ < 4)
						printf("%s: invocation %u word %u: got %08x, the interpreter %08x\n",
						       name, g, (32 + k) * 4 + c, wa, wb);
					continue;
				}
				/* a non-finite or huge reference is where IEEE arithmetic and the
				 * device's (0 * inf, NaN handling, the float environment's freedoms)
				 * may part: counted, not compared */
				if (!isfinite(b) || fabs((double)b) > 1e30) {
					skipped_nonfinite++;
					continue;
				}
				compared++;
				{
					int ok = isfinite(a) &&
						 fabs((double)a - (double)b) <= abs_tol + rel_tol * fabs((double)b);
					if (!ok && bad++ < 4)
						printf("%s: invocation %u slot %u.%c: got %.9g, the interpreter %.9g\n",
						       name, g, 32 + k, "xyzw"[c], (double)a, (double)b);
				}
			}
		}
	if (bad)
		rc = 1;
	else if (compared == 0) {
		fprintf(stderr, "airgpurun: %s: no lanes compared (%u from the .skip file, %u non-finite)\n",
			name, skipped_skip, skipped_nonfinite);
		rc = 1;
	} else {
		printf("%s: %u invocations agree", name, invocations);
		if (skipped_skip || skipped_nonfinite)
			printf(", %u lanes not compared (%u from the .skip file, %u non-finite "
			       "on the interpreter's path)\n",
			       skipped_skip + skipped_nonfinite, skipped_skip, skipped_nonfinite);
		else
			printf("\n");
		rc = 0;
	}

done:
	[bu1 release];
	[bu0 release];
	[bin release];
	[pso release];
	[fn release];
	[lib release];
	free(u0);
	free(u1);
	free(in);
	free(want);
	free(skip);
	return rc;
}

int main(int argc, const char **argv)
{
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	id<MTLDevice> dev;
	id<MTLCommandQueue> queue;
	NSString *dir;
	char path[1024];
	FILE *f;
	char name[256];
	unsigned inv, mask;
	double a, r;
	int cases = 0, fails = 0;
	if (argc != 2) {
		fprintf(stderr, "usage: airgpurun DIR\n");
		[pool drain];
		return 2;
	}
	dev = MTLCreateSystemDefaultDevice();
	if (!dev) {
		printf("SKIP: no Metal device\n");
		[pool drain];
		return 77;
	}
	queue = [dev newCommandQueue];
	if (!queue) {
		printf("SKIP: no Metal command queue\n");
		[dev release];
		[pool drain];
		return 77;
	}
	dir = [NSString stringWithUTF8String:argv[1]];
	snprintf(path, sizeof path, "%s/cases", argv[1]);
	f = fopen(path, "r");
	if (!f) {
		fprintf(stderr, "airgpurun: no %s\n", path);
		[queue release];
		[dev release];
		[pool drain];
		return 2;
	}
	while (fscanf(f, "%255s %u %x %lf %lf", name, &inv, &mask, &a, &r) == 5) {
		int rc = run_case(dir, name, inv, mask, a, r, dev, queue);
		cases++;
		if (rc)
			fails++;
	}
	fclose(f);
	if (cases == 0) {
		fprintf(stderr, "airgpurun: no cases in %s\n", path);
		[queue release];
		[dev release];
		[pool drain];
		return 2;
	}
	printf("%d cases, %d differ\n", cases, fails);
	[queue release];
	[dev release];
	[pool drain];
	return fails ? 1 : 0;
}
