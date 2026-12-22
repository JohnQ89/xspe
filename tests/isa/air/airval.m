/* SPDX-License-Identifier: GPL-3.0-or-later */
/* airval.m - load the emitted MTLB modules and check their entry-point types. */
#import "airlib.h"
#include <stdio.h>
#include <string.h>

static int function_type(const char *name, MTLFunctionType *out) {
    if (strcmp(name, "vertex") == 0) { *out = MTLFunctionTypeVertex; return 1; }
    if (strcmp(name, "fragment") == 0) { *out = MTLFunctionTypeFragment; return 1; }
    if (strcmp(name, "kernel") == 0) { *out = MTLFunctionTypeKernel; return 1; }
    return 0;
}

int main(int argc, const char **argv) {
    if (argc < 3) {
        fprintf(stderr, "usage: air_val <out_dir> <module>=<function>=<type>...\n");
        return 2;
    }
    NSString *dir = [NSString stringWithUTF8String:argv[1]];
    id<MTLDevice> dev = MTLCreateSystemDefaultDevice();
    if (!dev) {
        printf("SKIP: no Metal device\n");
        return 77;
    }
    int ok = 1;
    int loaded = 0;
    for (int i = 2; i < argc; i++) {
        const char *spec = argv[i];
        const char *eq1 = strchr(spec, '=');
        const char *eq2 = eq1 ? strchr(eq1 + 1, '=') : NULL;
        if (!eq1 || !eq2 || eq1 == spec || eq2 == eq1 + 1 || eq2[1] == '\0' || strchr(eq2 + 1, '=')) {
            fprintf(stderr, "bad module spec: %s\n", spec);
            ok = 0;
            continue;
        }
        MTLFunctionType want = 0;
        if (!function_type(eq2 + 1, &want)) {
            fprintf(stderr, "bad function type in %s\n", spec);
            ok = 0;
            continue;
        }
        NSString *mod = [[NSString alloc] initWithBytes:spec length:(NSUInteger)(eq1 - spec)
                                                encoding:NSUTF8StringEncoding];
        NSString *fn = [[NSString alloc] initWithBytes:eq1 + 1 length:(NSUInteger)(eq2 - eq1 - 1)
                                               encoding:NSUTF8StringEncoding];
        NSString *path = [dir stringByAppendingPathComponent:[mod stringByAppendingString:@".metallib"]];
        id<MTLLibrary> lib = load_lib(dev, path);
        if (!lib) {
            [mod release]; [fn release];
            ok = 0;
            continue;
        }
        id<MTLFunction> f = [lib newFunctionWithName:fn];
        if (!f || f.functionType != want) {
            fprintf(stderr, "module %s: function %s missing or wrong type\n",
                    mod.UTF8String, fn.UTF8String);
            ok = 0;
        } else {
            loaded++;
        }
        [f release];
        [lib release];
        [mod release];
        [fn release];
    }
    [dev release];
    if (ok) {
        printf("air val ok: %d modules loaded\n", loaded);
        return 0;
    }
    return 1;
}
