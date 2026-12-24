# TODO

## Network

- Drop the empty-label check in `src/sandbox/srt.js` once srt refuses hosts like `evil.com..` and `.` itself: [srt #937](https://github.com/anthropics/sandbox-runtime/pull/937). Still in 0.0.84
- Drop `NODE_USE_ENV_PROXY` from the node preset once srt sets it in its default mode on macOS: [srt #960](https://github.com/anthropics/sandbox-runtime/issues/960). Node's `fetch` ignores `HTTPS_PROXY` without it

## Git

- Drop the git preset's `shell` line and `GIT_CONFIG_VALUE_1`, and lower `GIT_CONFIG_COUNT` to 1, once srt keeps its proxy login out of credential helpers: [srt #891](https://github.com/anthropics/sandbox-runtime/pull/891). Keep `GIT_HTTP_PROXY_AUTHMETHOD=basic` in the pre-commit preset unless srt sets it too, since pre-commit's `no_git_env()` drops `GIT_CONFIG_PARAMETERS`, and cloning hook repos then fails with `Proxy CONNECT aborted`

## Filesystem

- Drop `.claude/settings.json` and `.claude/settings.local.json` from the `agent-files` preset only if srt denies them in `--add-dir` folders too: [srt #961](https://github.com/anthropics/sandbox-runtime/issues/961) asks for them in its mandatory deny paths, which cover only the current folder

## Bugs

- Drop `flushBeforeDestroy` in `src/sandbox/srt.js` once srt fixes issues #606 and #756 (PRs #377, #612, #781 open): its HTTP proxy ends a tunnel with `upstream.on('close', () => socket.destroy())`, which drops the bytes still queued for the client when the origin closes right after the body. Still in 0.0.84. Blackwall delays that `destroy()` through Node's `net.server.socket` diagnostics channel meanwhile; the `Connection: close` test in `open-network.bats` passes without it once srt is fixed. Its local-server repro is worth adding to #606
