# TODO

## Network

- Drop the empty-label check in `src/sandbox/srt.js` once srt refuses hosts like `evil.com..` and `.` itself: [srt #937](https://github.com/anthropics/sandbox-runtime/pull/937). Still in 0.0.84
- Drop `NODE_USE_ENV_PROXY` from the node preset once srt sets it in its default mode on macOS: [srt #960](https://github.com/anthropics/sandbox-runtime/issues/960). Node's `fetch` ignores `HTTPS_PROXY` without it

## Git

- Drop the git preset's `shell` line and `GIT_CONFIG_VALUE_1`, and lower `GIT_CONFIG_COUNT` to 1, once srt keeps its proxy login out of credential helpers: [srt #891](https://github.com/anthropics/sandbox-runtime/pull/891). Keep `GIT_HTTP_PROXY_AUTHMETHOD=basic` in the pre-commit preset unless srt sets it too, since pre-commit's `no_git_env()` drops `GIT_CONFIG_PARAMETERS`, and cloning hook repos then fails with `Proxy CONNECT aborted`

## Config

- Should blackwall allow setting srt config in `config.json`? Today `srt` takes only the two keys in `default-config.json`, and both configs can set them. Exposing a key means listing it with its default in `default-config.json`, so it shows in `--print-config`; its tier decides which config may set it
  - Both configs, can't widen the sandbox: `ignoreViolations` (suppresses violation reports, not enforcement)
  - User config only, which needs a user-only tier the schema lacks: `network.allowUnixSockets` (`/var/run/docker.sock` is host access, per srt's README); `network.allowMachLookup` (presets can already set it; a config key would add XPC services for 1Password CLI, Playwright, the iOS Simulator; same class as the trustd hole); `network.allowLocalBinding` (dev servers that bind a port inside the sandbox); `javaAgentJarPath` (a binary srt executes, so from a repo the sandbox would be the repo's own code)
  - `git.safeDirectories` collides with the git preset's `GIT_CONFIG_COUNT`, see [#21](https://github.com/vinta/blackwall/issues/21). `credentials` is a feature of its own, see [#23](https://github.com/vinta/blackwall/issues/23)

## Filesystem

- Drop `.claude/settings.json` and `.claude/settings.local.json` from the `agent-files` preset only if srt denies them in `--add-dir` folders too: [srt #961](https://github.com/anthropics/sandbox-runtime/issues/961) asks for them in its mandatory deny paths, which cover only the current folder

## Bugs

- Drop `flushBeforeDestroy` in `src/sandbox/srt.js` once srt fixes issues #606 and #756 (PRs #377, #612, #781 open): its HTTP proxy ends a tunnel with `upstream.on('close', () => socket.destroy())`, which drops the bytes still queued for the client when the origin closes right after the body. Still in 0.0.84. Blackwall delays that `destroy()` through Node's `net.server.socket` diagnostics channel meanwhile; the `Connection: close` test in `open-network.bats` passes without it once srt is fixed. Its local-server repro is worth adding to #606
