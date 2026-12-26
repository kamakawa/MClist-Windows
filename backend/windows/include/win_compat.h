// Adaptações para compilar o McLics com o compilador da Microsoft (MSVC), exigido pelo nvcc no Windows.
// O build-gpu.ps1 inclui este arquivo antes de cada fonte; assim os arquivos de src/ e include/ não mudam.
#ifndef MCLICS_WIN_COMPAT_H_
#define MCLICS_WIN_COMPAT_H_

#define _USE_MATH_DEFINES  // M_PI em math.h
#define _CRT_SECURE_NO_WARNINGS

#include <string.h>

static inline int strcasecmp(const char *a, const char *b) { return _stricmp(a, b); }
static inline int strncasecmp(const char *a, const char *b, size_t n) { return _strnicmp(a, b, n); }

#endif
