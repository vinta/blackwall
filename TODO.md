# TODO

## Network

- Upstream to srt: `canonicalizeHost` strips one trailing dot only, so `evil.com..` becomes `evil.com.` and misses a `deniedDomains` entry for `evil.com` while resolvers dial it as `evil.com`; and `.` becomes `""`, which `net.connect` dials as localhost and the resolved-address guard allows, over CONNECT, plain HTTP, and SOCKS5 alike, whenever an ask callback allows unknown hosts. `requireAsciiHost` would catch both but is on only in proxy-only mode and covers HTTP only. Blackwall's callback refuses both spellings (ac004ee) and passes `deniedDomains: []`, so only srt's own deny path, which Claude Code's sandbox uses, is affected. Still in 0.0.81 and on main
- Upstream to srt: set `NODE_USE_ENV_PROXY=1` next to `GRPC_PROXY` in `sandbox-utils.js`, since Node's `fetch` ignores `HTTPS_PROXY` without it; srt PR #738 added it for Windows only. The node preset sets it meanwhile (42110fd)

## Git

- Upstream the proxy-login fix to srt: `credential.http://localhost:<port>.helper=` next to `http.proxyAuthMethod=basic` in `GIT_CONFIG_PARAMETERS` (`sandbox-utils.js`), so other srt users stop persisting the proxy token, and `GIT_HTTP_PROXY_AUTHMETHOD=basic` as an env var beside it, since pre-commit's `no_git_env()` drops `GIT_CONFIG_PARAMETERS` and cloning hook repos then fails with `Proxy CONNECT aborted`. Blackwall's git preset handles the first locally through its `shell` line and the pre-commit preset the second

## Config

- Should blackwall allow setting srt config in `config.json`? Today `srt` takes only the two keys in `default-config.json`, and both configs can set them. Exposing a key means listing it with its default in `default-config.json`, so it shows in `--print-config`; its tier decides which config may set it
  - Both configs, can't widen the sandbox: `ignoreViolations` (suppresses violation reports, not enforcement)
  - User config only, which needs a user-only tier the schema lacks: `network.allowUnixSockets` (`/var/run/docker.sock` is host access, per srt's README); `network.allowMachLookup` (presets can already set it; a config key would add XPC services for 1Password CLI, Playwright, the iOS Simulator; same class as the trustd hole); `network.allowLocalBinding` (dev servers that bind a port inside the sandbox); `javaAgentJarPath` (a binary srt executes, so from a repo the sandbox would be the repo's own code)
  - Never: `allowAppleEvents` (srt's README: removes code-execution isolation, user-level only); `network.allowAllUnixSockets` (disables socket blocking); `network.httpProxyPort`, `network.socksProxyPort` (srt stops filtering, the external proxy must); `network.mitmProxy`, `network.tlsTerminate`, `network.filterRequest` (interception, and `filterRequest` is a function); `network.parentProxy` (already set through `HTTP_PROXY`, see Known Limitations in the README); srt's own `network` and `filesystem` lists, which blackwall builds; `windows`
  - `git.safeDirectories` collides with the git preset's `GIT_CONFIG_COUNT`, see [#21](https://github.com/vinta/blackwall/issues/21). `credentials` is a feature of its own, see [#23](https://github.com/vinta/blackwall/issues/23)

## Filesystem

- Upstream to srt: `getDangerousDirectories()` always denies writes to `.vscode`, `.idea`, `.claude/commands`, and `.claude/agents` but not `.claude/settings.json` (hooks, env, `apiKeyHelper`) or `.codex/hooks.json`, which a program executes with no model in between just the same. Ask for the settings and hook files only, since skills stay writable on purpose (see AGENTS.md). Blackwall's presets deny them meanwhile
- Upstream to srt, macOS: an `allowRead` carve-out inside a `denyRead` folder stays denied (`denyRead: ["secrets"]`, `allowRead: ["secrets/public"]`, then `secrets/public/key` fails), though srt's README says `allowRead` wins. Seen on 0.0.79; recheck on 0.0.81 before filing

## Launch

- Upstream to Claude Code: with `CLAUDE_CODE_PLUGIN_SEED_DIR`, a missing user-scope `installed_plugins.json` record is written with the marketplace HEAD version and an `installPath` nothing creates, and record sync only adds entries, so the version freezes and the loader falls back or hits `plugin-cache-miss` silently; managed-scope records heal. Blackwall merges the host record on each launch meanwhile (29b2570), relying on undocumented loader behavior

## Bugs

- Drop `flushBeforeDestroy` in `src/sandbox/srt.js` once srt fixes issues #606 and #756 (PRs #377, #612, #781 open): its HTTP proxy ends a tunnel with `upstream.on('close', () => socket.destroy())`, which drops the bytes still queued for the client when the origin closes right after the body. Still in 0.0.84. Blackwall delays that `destroy()` through Node's `net.server.socket` diagnostics channel meanwhile; the `Connection: close` test in `open-network.bats` passes without it once srt is fixed. Its local-server repro is worth adding to #606
