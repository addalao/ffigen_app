#pragma once

#ifdef __ANDROID__
#include <android/log.h>
#define Log(msg) __android_log_print(ANDROID_LOG_DEBUG, "flutter", (msg))
#define LogInt(msg) __android_log_print(ANDROID_LOG_DEBUG, "flutter", "%d", (msg))
#elif __APPLE__
#include <stdio.h>
#define Log(msg) printf("%s\n", (msg))
#define LogInt()
#else
#define Log()
#define LogInt()
#endif