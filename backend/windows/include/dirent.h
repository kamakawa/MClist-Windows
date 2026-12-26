// A parte de dirent.h usada em main.cpp (listar os arquivos de uma pasta), sobre as funções _findfirst do Windows.
#ifndef MCLICS_WIN_DIRENT_H_
#define MCLICS_WIN_DIRENT_H_
#include <io.h>
#include <stdlib.h>

#include <string>

struct dirent {
  char d_name[260];
};

struct DIR {
  intptr_t handle;
  struct _finddata_t data;
  struct dirent entry;
  bool pending;  // data ainda não foi devolvido por readdir
};

static inline DIR *opendir(const char *path) {
  DIR *dir = new DIR;
  dir->handle = _findfirst((std::string(path) + "/*").c_str(), &dir->data);
  if (dir->handle == -1) {
    delete dir;
    return NULL;
  }
  dir->pending = true;
  return dir;
}

static inline struct dirent *readdir(DIR *dir) {
  if (!dir->pending && _findnext(dir->handle, &dir->data) != 0) return NULL;
  dir->pending = false;
  strncpy(dir->entry.d_name, dir->data.name, sizeof(dir->entry.d_name) - 1);
  dir->entry.d_name[sizeof(dir->entry.d_name) - 1] = '\0';
  return &dir->entry;
}

static inline int closedir(DIR *dir) {
  int status = _findclose(dir->handle);
  delete dir;
  return status;
}
#endif
