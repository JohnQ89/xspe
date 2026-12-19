/* app.c - the android resolute's app (XSPE_ANDROID_ROOTED=OFF): the kit as a NativeActivity's library [NDK-NA]
 * (docs/android.md, "App").
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * ANativeActivity_onCreate keeps the activity, sets its callbacks and starts the kit's main on a thread of its own,
 * with the arguments of the intent's string extra "args" (split at spaces; adb shell am start -n
 * <package>/android.app.NativeActivity --es args '--headless ...'), or none. No android_native_app_glue: its pipe and
 * looper hop are a copy and a wake-up between each callback and the kit; here a callback is a store into app.h's
 * struct, and the kit's pump loads it.
 *
 * What blocks, and on what (docs/android.md, "Blocking points"): onNativeWindowDestroyed waits for the window back
 * end to let the window go (a futex, a second at most); onDestroy waits for nothing, the kit's thread is told and
 * the process ends with it (the activity's exit is the kit's exit: ANativeActivity_finish from the kit's thread).
 *
 * Built only in an app build (cmake/kit.cmake); links libandroid and liblog.
 */
#define _GNU_SOURCE
#include "app.h"
#include "state.h"

#include <android/configuration.h>
#include <android/log.h>
#include <android/native_activity.h>
#include <errno.h>
#include <jni.h>
#include <linux/futex.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/syscall.h>
#include <time.h>
#include <unistd.h>

struct ctil_android_app ctil_android_app;

int main(int argc, char **argv);

static char *app_args;
static char *app_argv[64];

static void app_bump(void)
{
	atomic_fetch_add_explicit(&ctil_android_app.serial, 1, memory_order_release);
}

void ctil_android_app_window_released(void)
{
	atomic_store_explicit(&ctil_android_app.window_done, 1, memory_order_release);
	syscall(__NR_futex, &ctil_android_app.window_done, FUTEX_WAKE_PRIVATE, 1, NULL, NULL, 0);
}

static void on_window_created(ANativeActivity *a, ANativeWindow *w)
{
	(void)a;
	atomic_store_explicit(&ctil_android_app.window, w, memory_order_release);
	app_bump();
}

static void on_window_destroyed(ANativeActivity *a, ANativeWindow *w)
{
	struct timespec limit = { 1, 0 };
	(void)a, (void)w;
	atomic_store_explicit(&ctil_android_app.window_done, 0, memory_order_relaxed);
	atomic_store_explicit(&ctil_android_app.window, NULL, memory_order_release);
	app_bump();
	/* the surface goes when this returns: the kit's last frame on it must be done (one futex wait) */
	if (atomic_load(&ctil_android_app.window_user) && !atomic_load(&ctil_android_app.window_done))
		syscall(__NR_futex, &ctil_android_app.window_done, FUTEX_WAIT_PRIVATE, 0, &limit, NULL, 0);
}

static void on_queue_created(ANativeActivity *a, AInputQueue *q)
{
	(void)a;
	atomic_store_explicit(&ctil_android_app.queue, q, memory_order_release);
	app_bump();
}

static void on_queue_destroyed(ANativeActivity *a, AInputQueue *q)
{
	(void)a, (void)q;
	atomic_store_explicit(&ctil_android_app.queue, NULL, memory_order_release);
	app_bump();
}

static void on_focus(ANativeActivity *a, int focused)
{
	(void)a;
	atomic_store(&ctil_android_app.focused, focused != 0);
	app_bump();
}

static void on_resume(ANativeActivity *a)
{
	(void)a;
	atomic_store(&ctil_android_app.resumed, 1);
	app_bump();
}

static void on_pause(ANativeActivity *a)
{
	(void)a;
	atomic_store(&ctil_android_app.resumed, 0);
	app_bump();
}

static void on_destroy(ANativeActivity *a)
{
	(void)a;
	atomic_store(&ctil_android_app.destroyed, 1);
	app_bump();
}

/* the intent's string extra "args", through JNI on the UI thread: getIntent().getStringExtra("args") */
static void app_read_args(ANativeActivity *a)
{
	JNIEnv *env = a->env;
	jclass act = (*env)->GetObjectClass(env, a->clazz);
	jmethodID get_intent = (*env)->GetMethodID(env, act, "getIntent", "()Landroid/content/Intent;");
	jobject intent = get_intent ? (*env)->CallObjectMethod(env, a->clazz, get_intent) : NULL;
	jclass ic = intent ? (*env)->GetObjectClass(env, intent) : NULL;
	jmethodID get_extra = ic ? (*env)->GetMethodID(env, ic, "getStringExtra", "(Ljava/lang/String;)Ljava/lang/String;") : NULL;
	jstring key = (*env)->NewStringUTF(env, "args");
	jstring v = get_extra ? (jstring)(*env)->CallObjectMethod(env, intent, get_extra, key) : NULL;
	if ((*env)->ExceptionCheck(env))
		(*env)->ExceptionClear(env);
	if (v) {
		const char *s = (*env)->GetStringUTFChars(env, v, NULL);
		app_args = s ? strdup(s) : NULL;
		if (s)
			(*env)->ReleaseStringUTFChars(env, v, s);
	}
}

static void *app_main(void *u)
{
	int argc = 0;
	char *p, *save = NULL, dir[480], log[512];
	(void)u;
	app_argv[argc++] = "kit";
	for (p = app_args ? strtok_r(app_args, " ", &save) : NULL; p && argc < 63; p = strtok_r(NULL, " ", &save))
		app_argv[argc++] = p;
	app_argv[argc] = NULL;
	/* the kit's stdout and stderr (an app's go nowhere): kit.log in the log's folder, the external files, which adb
	   pull reads (state.c); then the kit's relative paths and temporary files into the app's folders */
	state_set_android(ctil_android_app.activity->internalDataPath, ctil_android_app.activity->externalDataPath);
	if (state_base(ST_LOG, dir, sizeof dir) == 0) {
		snprintf(log, sizeof log, "%s/kit.log", dir);
		if (freopen(log, "w", stderr)) {
			setvbuf(stderr, NULL, _IOLBF, 0);
			dup2(fileno(stderr), 1);
			__android_log_print(ANDROID_LOG_INFO, "xspe", "the kit's log: %s", log);
		} else
			__android_log_print(ANDROID_LOG_ERROR, "xspe", "the kit's log %s cannot be written: %s", log,
				strerror(errno));
	} else
		__android_log_print(ANDROID_LOG_ERROR, "xspe", "no folder for the kit's log: %s", strerror(errno));
	if (state_enter_android() != 0)
		__android_log_print(ANDROID_LOG_ERROR, "xspe", "the app's folders are not all in use: the kit's log says which");
	__android_log_print(ANDROID_LOG_INFO, "xspe", "the kit starts with %d arguments", argc - 1);
	argc = main(argc, app_argv);
	__android_log_print(ANDROID_LOG_INFO, "xspe", "the kit ended: %d", argc);
	ANativeActivity_finish(ctil_android_app.activity);
	return NULL;
}

__attribute__((visibility("default"))) void ANativeActivity_onCreate(ANativeActivity *a, void *saved, size_t n)
{
	pthread_t t;
	AConfiguration *c = AConfiguration_new();
	(void)saved, (void)n;
	ctil_android_app.activity = a;
	AConfiguration_fromAssetManager(c, a->assetManager);
	ctil_android_app.api = AConfiguration_getSdkVersion(c);
	AConfiguration_delete(c);
	a->callbacks->onNativeWindowCreated = on_window_created;
	a->callbacks->onNativeWindowDestroyed = on_window_destroyed;
	a->callbacks->onInputQueueCreated = on_queue_created;
	a->callbacks->onInputQueueDestroyed = on_queue_destroyed;
	a->callbacks->onWindowFocusChanged = on_focus;
	a->callbacks->onResume = on_resume;
	a->callbacks->onPause = on_pause;
	a->callbacks->onDestroy = on_destroy;
	app_read_args(a);
	if (pthread_create(&t, NULL, app_main, NULL) == 0)
		pthread_detach(t);
	else
		__android_log_print(ANDROID_LOG_ERROR, "xspe", "the kit's thread was not made");
}
