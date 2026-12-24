// Runs argv[1] in place of itself, as its own "responsible process" instead of the terminal app's.
// Little Snitch and macOS privacy permissions go by the responsible process
#include <dlfcn.h>
#include <errno.h>
#include <spawn.h>
#include <stdio.h>

extern char **environ;

int main(int argc, char **argv) {
  posix_spawnattr_t attr;
  posix_spawnattr_init(&attr);
  posix_spawnattr_setflags(&attr, POSIX_SPAWN_SETEXEC);

  // Private API, so look it up at runtime: linked directly, a macOS that drops it would stop every launch
  int (*setdisclaim)(posix_spawnattr_t *, int) = dlsym(RTLD_DEFAULT, "responsibility_spawnattrs_setdisclaim");
  if (setdisclaim) setdisclaim(&attr, 1);

  // Returns only on failure
  errno = posix_spawn(NULL, argv[1], NULL, &attr, argv + 1, environ);
  perror(argv[1]);
  return 127;
}
