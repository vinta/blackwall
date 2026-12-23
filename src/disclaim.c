// Runs argv[1] in place of itself, as its own "responsible process" instead of the terminal app's.
// Little Snitch and macOS privacy permissions go by the responsible process
#include <dlfcn.h>
#include <spawn.h>
#include <stdio.h>
#include <unistd.h>

extern char **environ;

int main(int argc, char **argv) {
  if (argc < 2) return 2;

  // Private API, so look it up at runtime: linked directly, a macOS that drops it would stop every launch
  int (*setdisclaim)(posix_spawnattr_t *, int) = dlsym(RTLD_DEFAULT, "responsibility_spawnattrs_setdisclaim");
  posix_spawnattr_t attr;
  if (setdisclaim && posix_spawnattr_init(&attr) == 0 && posix_spawnattr_setflags(&attr, POSIX_SPAWN_SETEXEC) == 0 && setdisclaim(&attr, 1) == 0) {
    posix_spawn(NULL, argv[1], NULL, &attr, argv + 1, environ);
  }

  // Reached only when the above failed
  execv(argv[1], argv + 1);
  perror(argv[1]);
  return 127;
}
