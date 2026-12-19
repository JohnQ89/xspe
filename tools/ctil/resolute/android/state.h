/* state.h - where an app keeps its state (state.c): the two folders that the system gives the activity.
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * Android's app-specific storage [AOSP-APPDIRS] (docs/android.md, "The app's folders"): no permission is asked for
 * it, and the system deletes it with the app. The paths are the system's and may change between two runs (the app
 * moved to another storage device): a file that outlives the run keeps relative names only.
 */
#ifndef XSPE_ANDROID_STATE_H
#define XSPE_ANDROID_STATE_H

#include <stddef.h>

enum state_kind { ST_DATA, ST_CONFIG, ST_CACHE, ST_LOG, ST_RUNTIME };

/* the activity's internalDataPath and externalDataPath, kept, not copied (they live as long as the activity); one
   that is NULL or not absolute counts as none. Before the first use of the two below */
void state_set_android(const char *internal_files, const char *external_files);

/* KIND's folder into OUT, not made here: 0, or -1 with errno (ENOENT: the system gave none; ENAMETOOLONG) */
int state_base(enum state_kind kind, char *out, size_t size);

/* the process into its folders: the working folder to ST_DATA's, TMPDIR to ST_RUNTIME's where the system set none.
   What fails is said on stderr, with the folder: 0, or -1 */
int state_enter_android(void);

#endif
