---
title: nix-home
date: 2026-10-19
---

# nix-home

My home environment. Packages are pinned using [niv](https://github.com/nmattia/niv).

The same configuration supplies the terminal tools and coding agents on the
Mac and an Ubuntu server. macOS defaults to the desktop profile; Linux defaults
to headless. Both use the same agent definitions and version pins.

## Setup/Install

### macOS desktop

1. Install [Alacritty](https://alacritty.org/) on the host, which will be configured later from home-manager.

2. Install [Nix](https://nixos.org/):
```
xcode-select --install
curl -L https://nixos.org/nix/install > nix-install
chmod +x nix-install
./nix-install
nix --version
echo "trusted-users = root $USER" | sudo tee -a /etc/nix/nix.conf && sudo pkill nix-daemon
```

3. Install [home-manager](https://nix-community.github.io/home-manager/):
```
git clone git@github.com:pwm/nix-home.git ~/nix-home && cd ~/nix-home
bin/hm-install -n <git_name> -e <git_email>
bin/hm-run home-manager switch -b backup
```

### Ubuntu headless

Install [Nix using its Linux multi-user instructions](https://nixos.org/download/),
then open a shell with Nix on `PATH`. Run the following as your normal user:

```bash
git clone git@github.com:pwm/nix-home.git ~/nix-home
cd ~/nix-home
bin/hm-install -n "Your Name" -e "you@example.com" --headless
bin/hm-run home-manager build
bin/hm-run home-manager switch -b backup
```

`build` prepares the Home Manager generation without activating it. `switch`
applies it. The installer uses the actual home directory and checkout location,
and writes `~/.config/home-manager/home.nix`. It replaces that configuration
when rerun, so keep any manual additions before doing so.
Keep the working checkout at `~/nix-home`: the shared shell adds that directory's
`bin/` to `PATH` for commands such as `hm` and the package-update helpers.

The headless profile includes Antigravity CLI, Claude Code, Codex, OMP, Fish,
Zellij, Neovim, direnv, the CLI tools and VS Code's remote extensions.
It leaves out Alacritty, the VS Code desktop application, Zed, desktop fonts,
Inkscape and SQLite Browser. The oMLX shim and Mac clipboard helper remain
Mac-only. Agent login, mutable settings, MCP registration, conversations and
memories are separate from this package installation and stay outside the Nix
store.

Use `~/.nix-profile/bin/fish` to enter the configured shell. This repository's
Home Manager profile does not change the account's login shell, SSH access or
operating-system services. To set up a whole server for work with coding agents,
including those and the move of agent history, follow
[the dev server playbook](devserver/README.md). Each project keeps its own
steps in its own repository; PML's are in its `scripts/devserver/`.
For remote Zellij, attach to an explicit session, for example
`zellij attach -c pml`. Headless Fish sessions do not start Zellij automatically;
desktop sessions keep automatic startup. To use another multiplexer such as
Rodeo, `set -U zellij_autostart off` stops new terminals from starting Zellij,
and `set -U zellij_autostart on` starts it again. Neither needs `hm switch`.

Rodeo is the terminal client for Herdr Core, on the Mac and on the dev server.
On the Mac, run `rodeo`. Its sidebar shows the Mac's own Core workspaces and
those of every machine the Mac's Core knows, such as pml-dev, so one window
covers both. Agents on pml-dev then also get Mac banners, and Ctrl+V pastes a
Mac screenshot into them. Workspaces, tabs and splits are saved in each
machine's Core and appear in Herdr's native app too. Detach with `Ctrl+b` then
`d`. The agents keep running.

The Mac's Core keeps its machines in
`~/.local/state/herdr-core/default/machines.json`, outside Home Manager,
because Core writes that file. pml-dev was added there by the Herdr Mac app and
is reached through the `pml-dev` alias in `~/.ssh/config`. `hc machine ls`
lists the machines, and `hc machine add pml-dev` adds it again if it is
missing. As a fallback, `pml-dev rodeo` runs Rodeo on the server over SSH,
like `ssh -t pml-dev '~/.nix-profile/bin/rodeo'`.
Home Manager builds Rodeo's config from `hm/programs/rodeo/config.toml`, with
Zellij's Alt keys and the agent sidebar settings. New panes start the Nix Fish,
because the account's login shell is zsh on the Mac and bash on the server.
Each machine's Core config, `~/.config/herdr-core/config.toml`, gives its own
Fish path, so the Mac's Rodeo can also open panes and workspaces on pml-dev.
Reload key bindings in an open Rodeo window with `Ctrl+b` then `Shift+r`.
`Alt++` or `Alt+=` grows the focused pane and `Alt+-` shrinks it. On the Mac,
use the right Option key. Other clients see the new split sizes.
`Ctrl+N` opens directional resize mode. `Alt+Shift+Up` and `Alt+Shift+Down`
move the focused workspace one place up or down in the sidebar, and
`Alt+Shift+Left` and `Alt+Shift+Right` move the focused tab. Rodeo has no
action for moving a workspace, so `rodeo-move-workspace` changes the order in
Core's shared layout, which other Rodeo windows also show. Rodeo keeps a
repository's worktree workspaces together, so a workspace may not visibly move
past such a group. [Rodeo](https://github.com/lukeed/rodeo)

The native mobile app reaches the same Core terminals by name. The dev server
runs Herdr Core. Home Manager links `~/.local/bin/herdr-core`
for SSH commands whose PATH omits Nix. To start a new agent in Core, run
`hc run --bg --name my-agent -- codex` in its project directory on the server.
Core and Rodeo have their own upstream release pins. Run `bump-herdr core` or
`bump-herdr rodeo`, review the changed pin, then run `hm switch`. Each command
also accepts a release number. Rodeo uses its GitHub release binaries. Core
uses the checksums in Herdr's release manifest. nix-home no longer installs
the Herdr TUI (retired on 2026-12-01). [Herdr Core](https://herdr.dev/core/) · [Herdr mobile](https://herdr.dev/mobile/)

The Herdr Mac app is a manual install that updates itself. Its config folder is
`~/.config/herdr-app/`. Home Manager links only its `keys.json`,
`settings.json` and `AGENTS.local.md`, the `main-banners` layout and a few mods
from `hm/programs/herdr-app/`, with
Rodeo's Zellij Alt keys and the right Option key as Alt. Anonymous usage data
is off (`"telemetry": false`). The app's Settings screen and zoom keys cannot
save there. `Alt+Shift+Up` and `Alt+Shift+Down` move the shown workspace, and
`Alt+=` and `Alt+-` grow and shrink the focused pane, as in Rodeo, through small
one-shot app mods built from `move-space.js` and `resize-pane.js`. The pane
mods run `rodeo-resize`.
`AGENTS.local.md` lists the Rodeo keys that have no app command.

In the `main-banners` layout (below), each row of the app's Agents list ends
with the terminal's Herdr ID, such as `t1x`, so you can name one agent to
another (`hc send t1x "..."`). An agent on another machine shows the ID that its
own machine uses. The `agents-with-ids` mod
(`hm/programs/herdr-app/agents-with-ids.js`) is a copy of the app 0.1.21 list, so
app updates do not change it.

The Herdr Mac app owns agent notifications. Its `main` layout shows them only
as a note in the window's corner. So nix-home adds the `main-banners` layout, a
copy of `main` whose toast is the `toast-macos` mod
(`hm/programs/herdr-app/toast-macos.js`). The mod draws the same note. While
Herdr is not the frontmost app, it also sends a macOS banner through
`terminal-notifier`, which Mac profiles include. A click on the banner opens
Herdr and runs the note's action (for an agent: go to it). Sounds stay off.
Switch to the layout once:

```
herdr-app do layout.switch '{"name":"main-banners"}'
```

The app never updates a copied layout, so `main-banners` keeps the structure
of app 0.1.20's `main`; the mods it uses still update. To take a newer `main`,
clone it (`herdr-app do layout.clone '{"name":"main","as":"main-new"}'`), add
`"toast": "toast-macos"` at its root, set the `agents` block's `content` to
`{"mod": "agents-with-ids"}`, and use that file as
`hm/programs/herdr-app/layouts/main-banners.json`. Rodeo sends no
notifications (its default). Disable the agents' own notifications manually on
each machine, keeping their other settings:

- In `~/.claude/settings.json`, set the top-level `"preferredNotifChannel"` to
  `"notifications_disabled"`.
- In `~/.codex/config.toml`, set `notifications = false` in the existing `[tui]`
  table (add the table if absent).

Home Manager does not manage these notification preferences; `~/.codex-me`
stays separate. Restart or resume an already-running Codex to pick up its
notification setting.

On the Mac, an outer Alacritty shell disables bell-triggered Dock bouncing at
startup (terminal mode 1042). For an already
open window, run `printf '\033[?1042l'` in its local shell outside Rodeo or SSH.
A full terminal reset can restore bouncing; run the command again if needed.

macOS gives the Dropbox permission (Privacy & Security > Files & Folders) to
one exact Alacritty binary. A Nix rebuild makes a new binary, so after a restart
`~/Dropbox` can give "Operation not permitted". A script cannot give the
permission back, so `hm switch` warns and shows a banner when Alacritty changes.
Click the banner to open Files & Folders, then turn on Dropbox for the new
`alacritty` entry. macOS can show more than one `alacritty` entry; old entries
do no harm.

### Configuration options

`~/.config/home-manager/home.nix` imports this checkout with `ext_config`:

```nix
import /home/pwm/nix-home {
  ext_config = {
    user = "pwm";
    homeDirectory = "/home/pwm";
    desktop = false;
    git = {
      name = "Your Name";
      email = "you@example.com";
    };
  };
}
```

`homeDirectory` defaults to `/Users/<user>` on macOS and `/home/<user>` on Linux.
`desktop` defaults to true on macOS and false on Linux. `--headless` writes an
explicit false. The supported targets for this preparation are Apple Silicon
macOS and x86_64 Linux; the pinned agent packages may not support other targets.

## Check without activating

```bash
NIXPKGS_ALLOW_UNFREE=1 nix-instantiate --eval --strict --json checks.nix
bin/hm-run home-manager build
```

The first command checks the complete Home Manager configuration and package
derivations for both targets, a custom Linux home and an explicitly headless
Mac. It builds nothing. The second builds your native configuration without
switching to it. Linux packages still need to be built and exercised on Linux;
cross-platform evaluation on a Mac does not establish that they run.

## VS Code on the Mac and through Remote SSH

`hm/programs/vscode/extensions.json` is the shared extension catalogue. Each
extension has one version. Universal packages have one `sha256`; packages
with native variants have a `platforms` map with separate hashes for
`darwin-arm64` and `linux-x64`. Both profiles select from this same catalogue.
The Haskell extensions and `mkhl.direnv` are included on both machines.

- **Desktop:** Home Manager installs VS Code, its extensions, settings and
  keybindings as before.
- **Headless:** Home Manager installs the extension packages for Remote SSH
  without the desktop application. It owns links under
  `~/.vscode-server/extensions/.nix-home/` and updates the writable
  `extensions.json` registry. This also works before the first SSH connection;
  the VS Code client installs its own matching server when it connects.

Extensions installed manually remain available. For IDs in the catalogue,
`hm switch` selects the declared version. It does not delete manually
installed extension directories or their data. Removing a catalogue entry
removes Home Manager's registration and link. The activation preserves
unrelated registrations and their metadata, and refuses an unreadable or
malformed registry instead of replacing it. Avoid installing or uninstalling
extensions at the same time as `hm switch`.

Rollbacks between generations with this module restore the declared pins.
For a one-time rollback to a generation from before this module existed,
close the remote window, roll back, and move
`~/.vscode-server/extensions/extensions.json` outside the extensions directory
as a backup. Reconnecting rebuilds the registry from the retained manual
extension directories.

On the Mac, connect with the Remote SSH extension, for example:

```bash
code --remote ssh-remote+pml-dev /home/pwm/work/pml
```

Your desktop settings carry into that remote window. Remote-specific settings
remain editable in VS Code; Home Manager does not replace them with a copy of
the desktop settings. `direnv` loads the project's environment so language
servers match its compiler. For PML, the existing `haskell.manageHLS = PATH`
setting uses the HLS supplied by PML's Nix shell. Accept direnv's reload prompt
after its environment changes. A remote window already open during
`hm switch` may need **Developer: Reload Window** to load changed extensions;
the switch does not stop the server or your sessions.

The remote installation targets stable VS Code's default remote profile.
Custom server data directories and Insiders use different paths and are not
configured here.

Check the registry helper without changing your editor:

```bash
python3 tests/vscode-remote-check.py
```

Its optional `--code-server PATH` also tests a real VS Code Server scanner in
temporary directories. The native Home Manager build fetches and verifies the
selected extension artifacts; `checks.nix` checks both platform selections.

To update extensions, run `vscode-update-extensions` in either editor's
terminal. It considers both the existing catalogue and that editor's installed
extensions, so a smaller remote installation cannot erase desktop pins. Native
packages advance only to a version available for both supported platforms.
Use `vscode-update-extensions --code /path/to/code-server` from a plain SSH
shell. The selected CLI supplies the editor version used for compatibility
checks. Review the resulting catalogue, then apply it with `hm switch` on each
machine after syncing the repository.

## Change config

Do whatever change and then run

```
hm switch
```

## Update

```
niv update nixpkgs
niv update home-manager
hm switch
```

## Google Cloud and Gemini

Both profiles install `gcloud` from the pinned `google-cloud-sdk` package.
After `hm switch`, set up Application Default Credentials (ADC) on each
machine where you run the application. Replace `PROJECT_ID` with the Google
Cloud project ID.

```bash
gcloud config set project PROJECT_ID
gcloud auth application-default login
gcloud auth application-default set-quota-project PROJECT_ID
```

Over SSH, add `--no-launch-browser` to the login command. The project and
credentials stay in `~/.config/gcloud/`, outside Home Manager.

For Gemini through Vertex AI, the project needs `aiplatform.googleapis.com`
enabled. If you need to enable it yourself, sign in to the CLI separately
with `gcloud auth login`, then run
`gcloud services enable aiplatform.googleapis.com --project=PROJECT_ID`.

## Coding agents

Antigravity CLI, Claude Code and Codex each have their own upstream release
pin in `pkgs/`. Their build recipes share a nixpkgs `master` pin. To update
the recipes together, run the following commands.

```
niv update claude-code-nixpkgs-pin -b master
hm switch
```

### Antigravity CLI

To update `agy` on its own, run the following commands.

```bash
bump-agy
hm switch
```

`bump-agy` reads Google's [latest CLI version](https://storage.googleapis.com/antigravity-public/antigravity-cli/latest)
and release manifest. Pass a version such as `bump-agy 1.6.2` to select a
specific release. The command checks each platform's archive URL and SHA-512
checksum format before replacing `pkgs/antigravity-cli.json`. It also detects
new builds of the same version. Review the pin before switching.

`hm switch` downloads and verifies Google's binary for this machine.
`pkgs/antigravity-cli.nix` reuses the nixpkgs installer and version check.
The wrapper disables self-updates. Home Manager links the shared personal
instructions to `~/.gemini/AGENTS.md`. Settings and credentials stay outside
Home Manager.

After [setting up ADC](#google-cloud-and-gemini), run `agy` in the project
directory. Run `agy models` to list models without starting a conversation.
The Nix wrapper sets `AGY_ADC_AUTH=true` by default for this CLI only.
To turn it off for one run, use `env AGY_ADC_AUTH=false agy`.

### Claude Code from the upstream release manifest

nixpkgs `master` usually follows Claude Code within a day, but the pin only
moves when it is updated by hand, and each pin update also moves everything
else on it (which rebuilds codex). So `pkgs/claude-code.nix` takes the
claude-code derivation from the pin and swaps in a newer upstream release
manifest, `pkgs/claude-code-manifest.zst.json`. That is the same file nixpkgs
ships next to its own derivation. It carries the version and the checksum of
the prebuilt binary for each platform, so there are no hashes to work out and
no build, only a download.

To bump Claude Code to the latest upstream release:

```
bump-claude
hm switch
```

`bump-claude` (in `bin/`) looks up the latest version at
`https://downloads.claude.ai/claude-code-releases/latest`, downloads that
release's `manifest.zst.json`, checks that it names the expected version and
has a binary for each platform nixpkgs supports, and copies it over
`pkgs/claude-code-manifest.zst.json`. Pass a version to pick a specific
release instead, e.g. `bump-claude 2.1.281`. To do the same by hand, download
`https://downloads.claude.ai/claude-code-releases/<version>/manifest.zst.json`
over `pkgs/claude-code-manifest.zst.json`.

As with codex below, a pin update that moves nixpkgs past the manifest
version is caught at evaluation time: `hm switch` fails with a message that
says to run `bump-claude` (or to drop the override). `bump-claude` itself
refuses a version older than the pin's.

On macOS `pkgs/claude-code.nix` also edits the nixpkgs wrapper, so
`CLAUDE_CODE_CERT_STORE` defaults to `bundled,system`. The nixpkgs
wrapper defaults it to `system`, which drops Claude Code's bundled root
certificates. The macOS keychain does not hold Apple's built-in roots, so
Claude Code then cannot reach api.anthropic.com ("unable to get local issuer
certificate"), unless `NIX_SSL_CERT_FILE` is set. `bundled,system` gives back
the bundled roots and keeps the keychain for locally added CAs. A value
already set in the environment still wins. Linux uses the nixpkgs package as
it is.

It edits the wrapper rather than adding a second one. With two wrappers the
first one becomes a script in the middle, and the kernel drops argv[0] when it
runs a script, so Claude Code ran as `.claude-wrapped_`. herdr finds agents by
argv[0], so its agent panel did not show Claude Code sessions.

### codex from the upstream release tag

Even nixpkgs `master` is a few releases behind codex, and codex has several
releases per week. So `pkgs/codex.nix` takes the codex derivation from the
pin and swaps in the source of a newer upstream tag. Everything else (Rust
build, prebuilt `librusty_v8`, darwin `lld` workaround, `ripgrep` wrapper,
shell completions) is reused from nixpkgs. The cost is a local Rust build of
codex and its dependencies, which takes some minutes on the first build and
on each bump.

To bump codex to the latest upstream release:

```
bump-codex
hm switch
```

`bump-codex` (in `bin/`) looks up the latest release tag, checks the `v8`
crate version (see below), rewrites `version`, `srcHash` and `cargoHash` in
`pkgs/codex.nix`, and gets the two real hashes by building each fetch with a
fake hash and reading the `got:` value from the `hash mismatch` error. If
anything fails it restores `pkgs/codex.nix`. Pass a version to pick a specific
release instead, e.g. `bump-codex 0.153.4`. The `hm switch` afterwards is the
real (long) build.

To do the same by hand, in `pkgs/codex.nix`:

1. Set `version` to the new version (without the `rust-v` prefix).
2. Set `srcHash` and `cargoHash` to `pkgs.lib.fakeHash`.
3. Run `hm switch`. It fails with `hash mismatch` for the source. Copy the
   `got:` value into `srcHash`.
4. Run `hm switch` again. It fails with `hash mismatch` for
   `codex-<version>-vendor-staging`. Copy the `got:` value into `cargoHash`.
5. Run `hm switch` once more. This is the real build.

Two things can break a bump. Both are fixed by updating the pin
(`niv update claude-code-nixpkgs-pin -b master`) so that nixpkgs has the
newer version:

- The `v8` crate version in upstream `codex-rs/Cargo.lock` must match the
  `librusty_v8` version in the pin's `pkgs/by-name/co/codex/librusty_v8.nix`.
  `bump-codex` prints both and refuses to bump on a mismatch. To check by
  hand, the upstream side is
  `curl -sL https://raw.githubusercontent.com/openai/codex/rust-v<version>/codex-rs/Cargo.lock | grep -A1 'name = "v8"'`
  and the pin's local path is
  `nix-instantiate --eval --expr '(import ./nix/sources.nix).claude-code-nixpkgs-pin.outPath'`.
- The nixpkgs `postPatch` edits `lto = "thin"` and `codegen-units = 4` in the
  workspace `Cargo.toml` with `--replace-fail`, so it fails with a clear error
  if upstream changes those release profile settings.

The opposite case, a pin update that moves nixpkgs past the version in
`pkgs/codex.nix`, is caught at evaluation time: `hm switch` fails with a
message that says to run `bump-codex` (or to drop the override). Without
that check the override would silently hold codex back.

Why not just override `cargoHash`? Because `buildRustPackage` reads
`cargoHash` from the original package arguments and not from the final
attributes, so an overridden `cargoHash` does not change the vendored crates.
That is why `pkgs/codex.nix` overrides `cargoDeps` with its own
`fetchCargoVendor` call. It still sets `cargoHash` too, so the derivation is
identical to the one nixpkgs would build for that version.

### OMP from the upstream release binary

`pkgs/omp.nix` pins the official OMP release and checksums. It supports Apple
Silicon macOS and Linux x86_64 through the same package definition. The Linux
binary has its ELF interpreter and library paths fixed for Nix, with stripping
disabled to preserve the embedded Bun application. macOS keeps upstream signing
intact by skipping fixups. The install check runs `omp --version` on the build
platform and requires the pinned version.

To bump OMP to the latest upstream release:

```
bump-omp
hm switch
```

`bump-omp` (in `bin/`) looks up the latest release on GitHub and rewrites
`version` and the checksums in `pkgs/omp.nix`: the `hash` of each platform
binary the file lists, and the `sha256` of `LICENSE` (since 19.0.0 the
release no longer has `THIRD-PARTY-NOTICES.txt`). It takes them from the
SHA-256 digests that GitHub reports for the release assets, so it downloads
nothing. `hm switch` then downloads the binary and checks it against that
hash. If anything fails,
`bump-omp` restores `pkgs/omp.nix`. Pass a version to pick a specific release
instead, e.g. `bump-omp 18.5.1`. A release without digests stops the bump. Then
update `pkgs/omp.nix` by hand from that release's assets.

### OMP models: local Inkling 2 Mini or GLM-5.4

`hm/programs/omp/models.yml` (deployed to `~/.omp/agent/models.yml`) lists
three providers:

- `llama/inkling-2-mini` and `llama/qwen4-35b-a3b`: the local llama.cpp
  server of `~/work/local-llm`, at `http://127.0.0.1:11434/v1`. It serves one
  model at a time (`llm-engine use llama qwen4-35b-a3b` for Qwen4). Each
  `contextWindow` must match that model's `CTX` there (131072). Qwen4 accepts
  only the efforts `low`, `high` and `xhigh`.
- `omlx/Inkling-2-Mini-oQ4e-mtp`: the same model on oMLX (Apple MLX), at
  `http://127.0.0.1:12121/v1`. OMP reads oMLX's API key from
  `~/.omlx/settings.json` for each request. Its `contextWindow` is 65536, the
  same as `max_context_window` in `~/.omlx/model_settings.json`.
- `litellm/glm-5.4` and `litellm/glm-5.3`: Z.ai's GLM-5.4 and GLM-5.3
  through the local LiteLLM gateway, at `http://127.0.0.1:4000/v1`. Both have
  forced thinking with the efforts `low`, `high` and `max`, a 1M context and
  128K output. `hm/programs/litellm/config.yaml` maps each name to Z.ai. To add
  a new GLM model, copy both entries, run `hm switch`, then restart the
  gateway (`litellm-ctl stop`, `litellm-ctl start`): it reads its config only
  at start.

`~/.omp/agent/config.yml` sets the model of each role. OMP owns that file and
writes to it, so it is not in this repository. It is set up fully local: every
role, and the `security-reviewer` agent, uses `llama/inkling-2-mini`, at
`medium` thinking, except the quick roles `smol`, `commit` and `tiny` at `low`.
The GLM setup (every role on `litellm/glm-5.4` at `max`) is kept in
`~/.omp/agent/config-glm.yml`, and `--config` loads it on top for one run:

```
# Local on llama.cpp (the default): no LiteLLM needed
llm-engine use llama
omp

# Qwen4 on llama.cpp (stop Inkling first: llm-engine stop)
llm-engine use llama qwen4-35b-a3b
omp-qwen4           # omp --config ~/.omp/agent/config-qwen4.yml

# Local on oMLX
llm-engine use omlx
omp-omlx            # omp --config ~/.omp/agent/config-omlx.yml

# GLM
litellm-ctl start
omp --config ~/.omp/agent/config-glm.yml
```

`llm-engine` (in `bin/`, Mac) runs one local engine at a time, because two
large engines make the Mac swap. `use llama|omlx` stops the other engine,
starts the chosen one and waits until its model is ready; `status` shows which
one runs; `stop` stops both. It does not stop an engine that is answering a
request (an OMP session may be using it) unless `FORCE=1` is set.

Measured 2026-11-22 (see `~/work/local-llm/docs/inkling-2-mini.md`): with the
flash attention build that local-llm now uses for Inkling, llama.cpp takes
about 22% less time for an OMP session than before, and oMLX about 5-10% less
than that again. llama.cpp is faster at continuing a conversation and keeps
the 131072 context at a fixed ~40 GB; oMLX writes faster. oMLX's memory grows
with the conversation and
was measured only up to 51k tokens, so its context is 65536 (OMP compacts at
about 49k, keeping its default reserve of 16384 tokens) and
`~/.omlx/settings.json` caps it at 50 GB
(`memory_guard_tier: custom`). `~/.omp/agent/config-omlx.yml` is a copy of
`config.yml` with each role on `omlx/Inkling-2-Mini-oQ4e-mtp` at the same
thinking level; make it again after changing the roles in `config.yml`.
`~/.omp/agent/config-qwen4.yml` holds only the roles: each on
`llama/qwen4-35b-a3b` at `low`, like `config.yml`. Use `omp-qwen4`, not
plain `omp`, while Qwen4 runs: plain `omp` asks for Inkling, and Qwen4's
template refuses Inkling's efforts `minimal`, `medium` and `max`.

`litellm-ctl start|status|stop` (in `bin/`) runs the gateway in a detached
Screen session. It reads the Z.ai key from `~/.config/litellm/env` (mode 600,
outside every repository) and logs to `~/.local/state/litellm/litellm.log`.

Things to know:

- With `modelRoleStorage: global`, a role changed with `/model` can be saved
  to `config.yml`, also during a GLM or oMLX run.
- These files are outside this repository, so `config-glm.yml` and
  `config-omlx.yml` are the only copies of those setups.
- Local subagents use the same server: several at once share the GPU and its
  131072-token cache, and each one slows down.

### Personal and company Codex accounts

After `hm switch`, Fish provides two commands:

| Command | Codex home |
| --- | --- |
| `codex` | `~/.codex` |
| `codex-me` | `~/.codex-me` |

Sign in once for each account that is not signed in yet, choosing the matching
account or workspace in the browser. Run these one at a time:

```fish
codex login
codex-me login
```

Then use either command in a project directory. Both accept the usual Codex
arguments, for example `codex-me resume` or `codex login status`,
and can run in separate terminals at the same time. On a headless server,
use `login --device-auth` when enabled for your account.

The company account keeps Codex's default home, `~/.codex`. Its settings, MCP
servers, memories and session history stay where they were, and the dev server
playbook's MCP registration and session migration, which write to `~/.codex`,
reach it. Codex launched from another shell or application uses this home too.

`codex-me` uses a separate home, `~/.codex-me`, through `CODEX_HOME`. It
starts empty: nothing from `~/.codex` is copied into it, so set its model and
other settings in its own `config.toml`. It has its own logins, memories and
session history.

Both commands select file credential storage, as described in the official
OpenAI documentation for
[environment variables](https://learn.chatgpt.com/docs/config-file/environment-variables)
and [authentication](https://learn.chatgpt.com/docs/auth). Each command makes
its home private (mode `0700`); tokens in its `auth.json` stay outside Git and
the Nix store. Home Manager supplies the shared personal instructions in
`AGENTS.md`.

### fff-mcp

`fff-mcp` (the file search MCP server from
[dmtrKovalenko/fff](https://github.com/dmtrKovalenko/fff)) rides the same pin.
Nix installs the binary, but the MCP registration lives in `~/.claude.json`,
which Claude Code rewrites at runtime, so home-manager cannot manage it. After
the first `hm switch`, register it once by hand:

```
claude mcp add -s user fff -- ~/.nix-profile/bin/fff-mcp --no-update-check
claude mcp get fff
```

Do not install nixpkgs `fff`. That is an unrelated bash file manager by a
different author that happens to share the name.
