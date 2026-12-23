bats_require_minimum_version 1.5.0

setup() {
  load ../common

  # Each test edits the home, so each gets a fresh copy
  prepare signed-node
}

# A stub in place of the signed copy, so the tests skip codesign
plant_stub() {
  printf '#!/bin/sh\necho "node-blackwall $*"\n' >"$home/.blackwall/node-blackwall"
  chmod +x "$home/.blackwall/node-blackwall"
}

@test "plain node without the signed copy" {
  run -0 blackwall --version
  refute_output --partial node-blackwall
}

@test "the signed copy runs blackwall" {
  plant_stub

  run -0 blackwall --version
  assert_output --regexp "^node-blackwall .*/src/blackwall.js --version$"
  run -0 blackwall --no-config --version
  assert_output --partial node-blackwall
  run -0 blackwall --add-dir "$added" --version
  assert_output --partial node-blackwall
}

@test "--generate-signed-node after the command goes to the command" {
  run -0 blackwall --no-config -- echo --generate-signed-node
  assert_output -- --generate-signed-node
}

@test "--generate-signed-node replaces the copy from plain node" {
  plant_stub

  run -0 blackwall --generate-signed-node
  assert_line "blackwall: generated $home/.blackwall/node-blackwall"
  assert_line "blackwall: generated $home/.blackwall/disclaim"
  run -0 codesign -dv "$home/.blackwall/node-blackwall"
  assert_output --partial "Signature=adhoc"
  run -0 "$home/.blackwall/node-blackwall" --version
  assert_output "$(node --version)"
}

@test "the signed copy is its own responsible process" {
  run -0 blackwall --generate-signed-node
  # In place of the signed copy, prints whether macOS holds it or its launcher responsible
  cc -x c -o "$home/.blackwall/node-blackwall" - <<'C'
#include <stdio.h>
#include <unistd.h>
pid_t responsibility_get_pid_responsible_for_pid(pid_t);
int main(void) { puts(responsibility_get_pid_responsible_for_pid(getpid()) == getpid() ? "itself" : "launcher"); }
C

  run -0 blackwall --version
  assert_output itself

  rm "$home/.blackwall/disclaim"
  run -0 blackwall --version
  assert_output launcher
}

@test "--generate-signed-node without a C compiler still makes the signed copy" {
  mkdir "$work/bin"
  printf '#!/bin/sh\nexit 1\n' >"$work/bin/cc"
  chmod +x "$work/bin/cc"

  PATH=$work/bin:$PATH run -0 blackwall --generate-signed-node
  assert_line "blackwall: generated $home/.blackwall/node-blackwall"
  assert_line --partial "couldn't compile disclaim"
  run -0 blackwall --version
}
