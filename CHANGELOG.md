# Changelog

## v0.8.0 / 2026-12-25

### Breaking Changes

- `blackwall --generate-signed-node` also compiles `~/.blackwall/disclaim`, which makes `node-blackwall` its own app to macOS. Little Snitch shows `node-blackwall` in every terminal, so a rule like `Terminal via node-blackwall` no longer matches and you need one for `node-blackwall`. Privacy permissions you gave your terminal, like Full Disk Access, no longer reach sandboxed commands. Nothing changes until you run the command again, and deleting `~/.blackwall/disclaim` undoes it

### Changes

- `system-trust` preset, on by default. Apple's `curl`, `git`, and `/usr/bin/python3` no longer fail certificate checks for sites whose root is missing from `/etc/ssl/cert.pem`, since their fallback to the system trust store can reach its Mach service now
- A long `TMPDIR` no longer crashes the launch with `listen EINVAL`. The sandboxed command's `TMPDIR` is unchanged
- With blackwall's stdout piped, the sandboxed command's stdout stays blocking, so a large write no longer fails with `EAGAIN` when the reader lags, and ansible starts
- A response no longer loses its end when the server closes the connection right after it. Python's `urllib` and Claude Code's WebFetch hit this often
- Sandboxed commands can't write `.codex/config.toml` in the current or an `--add-dir` folder. An unsandboxed `codex` starts the MCP servers it lists once you trust the project. If you set `overrideDefaults.presets`, this needs `agent-files`
- Upgrades srt to 0.0.84. Its changes are for Windows or for options blackwall doesn't set, so nothing changes on macOS

## v0.7.0 / 2026-11-15

### Breaking Changes

- `BLACKWALL_USE_SELF_SIGNED_NODE` is no longer read. Blackwall runs in its ad-hoc-signed node copy whenever `~/.blackwall/node-blackwall` exists, so run `blackwall --generate-signed-node` once to create it, and delete it to turn it off. If you ever launched with the variable, the copy already exists and blackwall keeps running in it, even after you removed the variable. Run the command again if you upgraded Node since then
- Linux is no longer supported, so blackwall refuses to run on any OS but macOS. On Ubuntu 25.04 and later, it couldn't start anyway. `srt.enableWeakerNestedSandbox`, which only worked on Linux, is a config error now, so remove it from your config

### Changes

- `homebrew` preset, on by default. `brew --prefix <formula>` and `brew --cellar <formula>` work in the sandbox, so `$(brew --prefix ansible)` in a Makefile no longer expands to an empty string
- Upgrades srt to 0.0.81. Every change in that release is on Windows, so nothing changes on macOS
- `blackwall --no-config` ignores `~/.blackwall/config.json`, `.blackwall/config.json`, and both `.env` files for one run, so a third-party tool gets the defaults only, not the hosts and paths your config adds. An untrusted project config is skipped instead of refused

## v0.6.0 / 2026-10-28

### Breaking Changes

- A link inside a folder srt itself can write, `/tmp/claude`, `~/.npm/_logs`, or `~/.claude/debug`, no longer expands a read grant on the next launch. Same rule as a link inside the current folder, so list the target in `allowRead` too

### Changes

- `clipboard` preset, off by default. On macOS, lets `claude` read an image you copied when you paste it. The pasteboard service can't split read from write, so every sandboxed command can also read what you copy and replace what you paste next
- `screenshots` preset, off by default. Reads your screenshot folder, so a screenshot you copy in Finder and paste as its path reaches `claude`
- git no longer saves srt's proxy login through your credential helpers, so the `fatal: failed to store: -60008` lines after every network git command are gone
- A folder named with `*`, `?`, `[`, or `]`, like `app/[slug]`, as the current or an `--add-dir` folder no longer matches its siblings, and one named `**` no longer grants its parent. The grant is the folder itself
- `.` as a hostname is refused under `"*"` and `--allow-internet`. It used to reach your machine's loopback services past the `local-network` preset
- A FIFO or a folder left at the profile's plugin record no longer hangs or breaks every later `blackwall claude` launch. It's replaced, like a planted link
- `blackwall --print-config` lists the current folder, `--add-dir` folders, and the cache as `{"path": ..., "literal": true}` in `allowRead` and `allowWrite`, and shows `network.allowMachLookup`, the macOS services presets open. `--print-env` prints a preset's shell lines under its env vars

## v0.5.0 / 2026-10-21

### Breaking Changes

- A symlinked read grant no longer expands to its target when the link, or a link on the way to it, sits where the sandbox can write. That includes a link inside the current or an `--add-dir` folder, so list its target in `allowRead` too
- The write denies from blackwall and its presets, like `.blackwall`, `.git/hooks`, `.git/config`, and `.claude/settings.json`, apply at any depth under the current and `--add-dir` folders, not only at the top. A sandboxed command can't plant hooks in a nested repo or settings in a sub-project anymore. On Linux, they cover only what exists at launch, up to three folders deep

### Changes

- `blackwall claude` refreshes the profile's plugin record from the host's on every launch, so sandboxed sessions follow the plugin versions installed outside. Before, they stayed on the versions from the first launch, and a plugin silently disappeared once its old version left the host's plugin cache
- A project's `.blackwall/.env` reaches only the sandboxed command, never the shell blackwall starts it from, so a `PATH` or `LD_PRELOAD` there can't run code outside the sandbox. A key that isn't a valid variable name, like `A;B`, is a config error
- Blackwall refuses to launch when a profile folder, like `~/.claude-blackwall`, or `~/.cache-blackwall` is a symlink, which a sandboxed command could plant so the next launch deletes or grants what it points to
- Ctrl+C no longer shuts srt's network proxy down while the command keeps running, so a command that handles the interrupt itself keeps its network
- `blackwall --allow-internet` lets the command reach every public host for one run, like `"*"` in `network.allowedHosts`. Loopback, private ranges, and `localhost` stay denied
- `blackwall --completion zsh` prints a zsh completion script. It completes blackwall's flags, then hands off to the command's own completion, so `blackwall claude --<TAB>` shows claude's flags. See the README for setup
- `blackwall --help` and `-h` show the usage
- An unknown option, like a mistyped `--verison`, is refused with `unknown option` instead of running as the command in the sandbox. To run a program whose name starts with `-`, put `--` before it
- Under `"*"`, `blackwall --print-network-access` lists `*` as the allowed host plus only the listed hosts that reach past a deny, like `localhost:8000`, and groups every address srt refuses, even for an allowed name, under `denied hosts`: the `deniedHosts` ranges as `private network`, the ranges behind each class, like `127.0.0.0/8` under `loopback`, and this machine's addresses

## v0.4.0 / 2026-10-17

### Breaking Changes

- Requires Node.js 22.21.0 or later, the first 22.x with `NODE_USE_ENV_PROXY`, so the `node` preset's proxy fix holds everywhere blackwall runs
- `network.allowedHosts` and `network.deniedHosts` replace `network.allowedDomains` and `network.deniedDomains`. There are no aliases: the old keys are config errors, so rename them in your configs
- An entry is a name, like `example.com` or `*.example.com`, or an IP literal. `deniedHosts` also takes a range, like `10.0.0.0/8`. A name in `allowedHosts` or `deniedHosts` can take a port, and so can an IP literal in `allowedHosts`, e.g. `127.0.0.1:8000`. A name in `deniedHosts` is refused under `"*"`. An IP literal or a range in `deniedHosts` is refused as a literal, and also when an allowed name resolves into it
- A denied name no longer beats an allowed one: an `allowedHosts` entry wins over a `deniedHosts` name, so to deny a host a preset allows, drop the preset. A range wins, though: a `deniedHosts` range is overridden only by that IP itself in `allowedHosts`
- `"*"` in `network.allowedHosts` no longer reaches your machine or private ranges. It used to let a command that skipped `NO_PROXY` reach them through srt's proxy. Now an IP literal in loopback, unspecified, link-local, multicast, broadcast, cloud metadata, your machine's own addresses, or a `deniedHosts` range is refused. Public IP literals like `1.1.1.1` still connect
- `local-network` is a preset in the default list now. It denies `localhost` and `*.localhost` by name under `"*"`. To reach a local server, add its name or IP literal with the port to `network.allowedHosts`, e.g. `localhost:8000`. If you set `overrideDefaults.presets`, add `local-network`, or `localhost` by name opens again under `"*"`
- `private-network` is a preset in the default list now. A host that resolves into RFC 1918, CGNAT, or IPv6 ULA ranges is refused. To reach a LAN host, add its IP and port to `network.allowedHosts`, e.g. `192.168.1.10:8080`. If you set `overrideDefaults.presets`, add `private-network`, or private ranges stay open
- `agent-files` is a preset in the default list now. Sandboxed commands can't write `.claude/settings.json`, `.claude/settings.local.json`, `.claude/hooks`, `.mcp.json`, `.claude/commands`, or `.claude/agents` in the current or an `--add-dir` folder. An unsandboxed `claude` in the same folder runs what they hold, the hooks and apiKeyHelper in settings even before you trust the folder, and the MCP servers, commands, and subagents in the rest, so a sandboxed command could plant commands that run on the host. srt denies the last three in the current folder only, so the preset adds them for `--add-dir` folders. A sandboxed `claude` can't save project permission rules to `.claude/settings.local.json` either. If you set `overrideDefaults.presets`, add `agent-files`, or those writes open again
- The `.git/hooks` and `.git/config` write denies in `--add-dir` folders move to the `git` preset. If you set `overrideDefaults.presets`, add `git`, or those writes open again
- The sandbox cache moves from `~/.cache/blackwall` to `~/.cache-blackwall`, so `uv`, `npm`, and `pre-commit` start with empty caches, pre-commit clones its hook repos again, and `gh` starts with an empty config. Delete `~/.cache/blackwall`, nothing reads it anymore. Don't move it: pre-commit stores absolute paths to its hook repos, so a moved cache fails every hook with `InvalidManifestError` until you run `pre-commit clean`
- The ad-hoc-signed node copy is `~/.blackwall/node-blackwall`, shown as `node-blackwall` in Little Snitch. Delete `~/.blackwall/blackwall_node`, nothing reads it anymore
- srt settings, `allowPty`, `enableWeakerNetworkIsolation`, and `enableWeakerNestedSandbox`, move to a top-level `srt` object. Each key you set replaces its default, the project's winning over the user's. `overrideDefaults.allowPty` and the others are config errors now, so move them to `srt`
- `blackwall codex` no longer copies `rules` from `~/.codex`, so rules you save in a sandboxed Codex last across launches instead of being replaced by the host's. Put sandbox-specific rules in `~/.codex-blackwall/rules/`
- On Linux, sandboxed commands can't create user namespaces, so Chromium, Electron, Playwright, rootless podman, and nested bubblewrap fail with `unshare failed: Operation not permitted`. Run those tools outside blackwall, since the srt switch that lifts the block also stops `denyWrite` from holding

### Changes

- Upgrades srt to 0.0.80. On 0.0.78, a folder with `[` and `]` in its name, like `[wip] app`, voided every deny inside it, so a sandboxed command could write the project's `.git/hooks`, and on 0.0.79 a folder named like `[user-id]` kept the sandbox from starting. A refused connection's 403 status line now says why, e.g. `403 host is not on the allow list`, which `curl -sv` shows. On Linux an absent deny path that bubblewrap can't mount no longer blocks every command
- A host blackwall refuses under `"*"` says why in the 403 status line too, e.g. `403 host is on the deny list`, instead of `403 user denied`
- Warns when srt is installed where a sandboxed command can write it, e.g. by a project-local `npm install`, since the command could then replace the sandbox. Install blackwall globally instead. On Linux, srt's warnings about a missing seccomp helper or an outdated bubblewrap show too
- Config values are checked when each config file is read, so a bad range or name pattern is reported with the path of the file it's in. `allowedHosts` entries and `deniedHosts` ranges follow srt's rules; `deniedHosts` names follow blackwall's: `example.com` or `*.example.com` with an optional port, single-label wildcards like `*.localhost` included
- A relative `filesystem.denyRead` or `denyWrite` entry applies to the current folder and every `--add-dir` folder
- Sandboxed commands can't write `.blackwall` in `--add-dir` folders either, not only in the current folder, so they can't write a project config there for you to trust
- `blackwall --print-network-access` shows the effective network policy: allowed hosts, denied names and ranges, srt's built-in refused classes and this machine's own addresses, and whether other hosts are allowed. `--print-config` leaves the srt classes and this machine's addresses out
- zsh heredocs work in the sandbox. The `tmpdir` preset sets `TMPPREFIX` to `/tmp/claude/zsh` (`/private/tmp/claude/zsh` on macOS); zsh's default, `/tmp/zsh`, is write-denied, so heredocs failed with `can't create temp file for here document`
- The first run with `BLACKWALL_USE_SELF_SIGNED_NODE=1` no longer prints codesign's `replacing existing signature` message
- The blackwall skill can write a bug report for blackwall, and asks where to save it first

## v0.3.0 / 2026-10-11

### Breaking Changes

- The `npm` preset is now `node`, and also reads Node.js installed by fnm. Rename `npm` to `node` in your `presets`
- `git` and `pre-commit` are presets in the default list now. If you set `overrideDefaults.presets`, add `git`, or git refuses to start when it can't read your `~/.gitconfig`

### Changes

- Temp files go to `/tmp/claude` (`/private/tmp/claude` on macOS), the only part of `/tmp` a sandboxed command can write, and on macOS the only part it can read. The rest of `/tmp` holds scratch files that unsandboxed tools like Claude Code run later. On Linux the rest of `/tmp` stays readable, since srt's proxy sockets live there
- Reads only the `~/.local` folders tools need, not all of `~/.local/share` and `~/.local/state`: the `python` preset reads `~/.local/share/uv`, `blackwall claude` reads `~/.local/share/claude`, and the `github` preset reads `~/.local/share/gh/extensions`. Add other tools' folders, like mise's, to `allowRead` in your user config
- Sandboxed commands can't write to `~/.blackwall`, even under `--add-dir ~` or when run from inside it, so they can't forge trust for a project config or replace `blackwall_node`
- `UV_CACHE_DIR`, `NPM_CONFIG_CACHE`, and `GH_CONFIG_DIR` are set only with the `python`, `node`, and `github` presets, which now hold them
- `--print-config` includes the launch-time grants: `/tmp/claude`, srt's seccomp helper on Linux, and the `.git/hooks` and `.git/config` write denies in `--add-dir` folders
- `--print-env` labels every preset that sets env vars as `# preset <name>: <why>`
- The wasilibs cache that go-re2 hooks like betterleaks read moves from `mac` to `pre-commit`, and Linux's `~/.cache/com.github.wasilibs` is read too
- `~/.gitconfig`, `~/.gitignore_global`, and `~/.config/git/ignore` move from the default `allowRead` to the `git` preset, so dropping `git` from `presets` drops them too
- The `git` preset reads `~/.config/git/config` too. Git refuses to start when its config exists but can't be read, so every sandboxed `git` command failed for users who keep their config there
- Presets follow `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`, and `XDG_CACHE_HOME` when set, so git, uv, gh, and fnm find their files when you moved those folders. The `node` preset reads fnm's per-shell links under `XDG_RUNTIME_DIR` when it is set, where fnm puts them on most Linux desktops
- Sandboxed commands get `BLACKWALL_SANDBOX=1`, so scripts and agent skills can tell blackwall from Claude Code's own sandbox, which also sets `TMPDIR=/tmp/claude`
- `blackwall` inside a sandboxed command exits 2 with `can't run inside a sandbox`. It used to die with a stack trace on macOS
- The `node` preset sets `NODE_USE_ENV_PROXY=1`. Without it, Node's `fetch` and `http` skipped srt's proxy and failed with `ENOTFOUND` for every host, allowed ones too. Needs Node 22.21+
- An agent skill in `skills/blackwall`: teaches Claude Code and Codex to run, configure, and debug blackwall, and to read a denial from inside the sandbox. `blackwall claude` and `blackwall codex` copy it into their config folders on every launch; for agents outside the sandbox, install it with `npx skills add vinta/blackwall -g`
- Per-project env vars in `.blackwall/.env`, loaded only with a trusted `.blackwall/config.json`. They override `~/.blackwall/.env` and go only to the sandboxed command

## v0.2.1 / 2026-10-08

### Arguments

- `blackwall --version` shows the version

## v0.2.0 / 2026-10-08

### Changes

- Requires Node.js 22.15.0 or later
- The network is an allowlist now: only the hosts in presets and adapters are allowed. `python`, `npm`, and `github` are on by default, `mac` and `linux` are added automatically, and `blackwall claude` and `blackwall codex` allow the hosts they need. Add `"*"` to `network.allowedDomains` to allow every host again
- Linux: reads `/usr/local`, `/lib64`, and `/usr/lib64`, and `enableWeakerNestedSandbox` can be set for Docker

### Adapters

- `blackwall claude` copies your `CLAUDE.md`, `rules`, `skills`, `agents`, `commands`, and `output-styles` from `~/.claude` on every launch, and loads your plugins from `~/.claude/plugins` read-only
- `blackwall codex` runs Codex with its own `~/.codex-blackwall` config folder, copies your `AGENTS.md`, `agents`, and `rules` from `~/.codex`, plus `skills` from `~/.agents` on every launch, and turns off Codex's own sandbox, which can't start inside blackwall's

### Arguments

- `blackwall --print-config` no longer lists the paths srt needs to run, like `/private/tmp`. srt still gets them
- `blackwall --print-file-access` shows what the sandbox can read and write
- `blackwall --print-env` shows the env vars blackwall adds for each command, with the workaround each one is for
- Per-project config in `.blackwall/config.json`, loaded only after `blackwall --trust`
- Removed `blackwall --print-default-config`

### Environment Variables

- Every `~/.blackwall/.env` key goes to every command, `CLAUDE_CODE_OAUTH_TOKEN` included, and `BLACKWALL_*` keys configure `blackwall` itself
- `BLACKWALL_USE_SELF_SIGNED_NODE=1` gives `blackwall` its own identity in firewall apps like Little Snitch

## v0.1.0 / 2026-10-01

- First release
- `blackwall <command>` runs any command in an [srt](https://github.com/anthropics/sandbox-runtime) sandbox, with every host allowed
- `blackwall claude` runs Claude Code with its own `~/.claude-blackwall` profile
- `uv`, `npm`, and `pre-commit` use their own caches, and `gh` its own config, in `~/.cache/blackwall`, so a sandboxed run never writes to your host caches
- Writes are limited to the current folder, `--add-dir` folders, `/private/tmp`, and `~/.cache/blackwall`
- Reads are blocked by default, except those folders and what dev tools need
- Tokens come from an optional `~/.blackwall/.env`: `GH_TOKEN` goes to every command, and `CLAUDE_CODE_OAUTH_TOKEN` only goes to `claude`
- Commits made in the sandbox aren't GPG-signed, since `~/.gnupg` is unreadable
- Customize the defaults in `~/.blackwall/config.json`, and check the result with `blackwall --print-config`
