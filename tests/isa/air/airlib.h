/* SPDX-License-Identifier: GPL-3.0-or-later */
/* airlib.h - load an emitted MTLB metallib bytes into a Metal library. */
#ifndef AIRLIB_H
#define AIRLIB_H
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <stdio.h>

static id<MTLLibrary> load_lib(id<MTLDevice> dev, NSString *path) {
    NSError *err = nil;
    NSData *data = [NSData dataWithContentsOfFile:path];
    if (!data) {
        fprintf(stderr, "missing file: %s\n", path.UTF8String);
        return nil;
    }
    dispatch_data_t d = dispatch_data_create(data.bytes, data.length, NULL, DISPATCH_DATA_DESTRUCTOR_DEFAULT);
    id<MTLLibrary> lib = [dev newLibraryWithData:d error:&err];
    dispatch_release(d);
    if (!lib) {
        fprintf(stderr, "newLibraryWithData failed for %s: %s\n",
                path.UTF8String, err.localizedDescription.UTF8String);
        return nil;
    }
    return lib;
}
#endif
