---
title: Working on nix-home
date: 2026-10-19
---

# Working on nix-home

These instructions apply to agents working in this repository.

## Overview

This is a Nix-based home environment configuration using [home-manager](https://nix-community.github.io/home-manager/). Package versions are pinned using [niv](https://github.com/nmattia/niv).

## Commands

Apply configuration changes:
```
hm switch
```

Update pinned packages:
```
niv update nixpkgs
niv update home-manager
hm switch
```

Update VS Code extensions (keeps existing catalogue entries, adds installed
extensions and updates pins for both platforms in `hm/programs/vscode/extensions.json`):
```
vscode-update-extensions
```
Run from the connected editor's terminal, or pass `--code PATH` to its CLI.

Bump codex to the latest upstream release (rewrites `pkgs/codex.nix`, then run `hm switch`):
```
bump-codex
```
The `hm switch` after a codex bump builds codex from source. It takes about
17 minutes on the Mac, longer than an agent's 10 minute command timeout, and Nix
starts a stopped build again from zero. Run it detached in the background with
its output in a log file, and wait for it to finish.

Bump Claude Code to the latest upstream release (replaces `pkgs/claude-code-manifest.zst.json`, then run `hm switch`):
```
bump-claude
```

Update Antigravity CLI (`agy`) independently. Run `bump-agy` for the latest
Google release or pass a version. Review `pkgs/antigravity-cli.json`, then
run `hm switch`.
```
bump-agy
```

Bump OMP to the latest upstream release (rewrites the version and checksums in `pkgs/omp.nix` from GitHub's asset digests, then run `hm switch`):
```
bump-omp
```

Update the Herdr Core or Rodeo upstream release independently. Each command
accepts an optional stable version. Review the pin and run `hm switch`.

```
bump-herdr core
bump-herdr rodeo
```

Start, check or stop the LiteLLM gateway that OMP's GLM model uses
(`127.0.0.1:4000`, in a detached Screen session; `status` exits 0 only when it
is healthy):
```
litellm-ctl start
litellm-ctl status
litellm-ctl stop
```
The Z.ai key is read from `~/.config/litellm/env` (mode 600), outside the
repository. Never put it in the repository.

Switch the local engine that serves Inkling 2 Mini to OMP on the Mac (one at a
time; `use` waits until the model is ready and refuses to stop a busy engine
unless `FORCE=1`), then run `omp` (llama) or `omp-omlx` (oMLX). Qwen4-35B-A3B
runs only on llama; stop Inkling first, then run `omp-qwen4`:
```
llm-engine use llama
llm-engine use omlx
llm-engine use llama qwen4-35b-a3b
llm-engine status
llm-engine stop
```
Never run llama-server and oMLX with a model loaded at the same time, and do
not raise the oMLX context above 65536 without measuring its memory first
(see `~/work/local-llm/docs/inkling-2-mini.md`).

Format code:
```
treefmt
```

Check both platform configurations without building or activating:
```
NIXPKGS_ALLOW_UNFREE=1 nix-instantiate --eval --strict --json checks.nix
```

Build the current native Home Manager generation without activating:
```
bin/hm-run home-manager build
```

Run the offline checks for the `pml-dev` launcher and its file and port helpers.
```
tests/pml-dev-check.sh
```

Check remote VS Code extension registration and the catalogue updater:
```
python3 tests/vscode-remote-check.py
tests/vscode-update-extensions-check.sh
```
The registry check accepts `--code-server PATH` to exercise the installed
server's real scanner in temporary directories, without touching a live editor.

Check the dev server playbook offline (the migration scripts run against local folders, ssh and the agent CLIs are stubbed):
```
tests/devserver-check.sh
```

## Architecture

- `default.nix` - Entry point; imports pinned nixpkgs via niv, applies overlays (VSCode, coding agents), and passes config to `hm/`
- `hm/default.nix` - Home-manager module root; enables fonts for desktop profiles and imports home, nix, programs, and xdg submodules
- `hm/programs/` - Individual program configurations (alacritty, fish, git, neovim, vscode, etc.)
- `hm/programs/vscode/extensions.json` and `extensions.nix` - One extension catalogue and platform selection for desktop and Remote SSH; native variants share a version and have per-platform hashes
- `hm/programs/vscode-remote.nix` - Headless extension links and activation; `vscode/remote-extensions.py` preserves unrelated entries in the writable remote registry
- `hm/programs/rodeo.nix` and `rodeo/config.toml` - Rodeo's config (keys, sidebar; no notifications, the Herdr Mac app sends them), built from the TOML file, and each machine's Core config (`~/.config/herdr-core/config.toml`), whose `shell` makes new panes start that machine's Nix Fish (a path in Rodeo's config would go to every machine Rodeo shows); the Herdr TUI is retired, so nix-home installs no `herdr` package, config or agent integrations
- `hm/programs/alacritty-privacy.nix` - Mac desktop activation that warns, in the switch output and as a banner, when the Alacritty build changes, because macOS ties the Files & Folders (Dropbox) permission to one exact binary; it records the build in `~/.local/state/nix-home/alacritty-build` and stays silent on the first switch
- `hm/home/packages.nix` - List of packages to install
- `pkgs/antigravity-cli.nix` - Installs Google's `agy` binary from `pkgs/antigravity-cli.json`, updated by `bin/bump-agy`. The wrapper defaults to ADC and disables self-updates. Credentials stay outside Home Manager.
- `pkgs/claude-code.nix` - Installs Claude Code from the upstream release manifest `pkgs/claude-code-manifest.zst.json` by overriding the nixpkgs derivation (see readme.md, "Coding agents")
- `pkgs/codex.nix` - Builds codex from the upstream GitHub release tag by overriding the nixpkgs derivation (see readme.md, "Coding agents")
- `nix/sources.nix` - Niv-generated file for pinned dependencies (do not edit manually)
- `nix/sources.json` - Niv-managed pins (edited via `niv` commands)
- `bin/hm-run` - Wrapper that sets NIX_PATH from niv sources before running home-manager
- `pkgs/omp.nix` - Pinned official macOS/Linux binaries, with Linux-only ELF fixups; `bin/bump-omp` updates the pin
- `hm/programs/omp/models.yml` - OMP's provider registry, deployed to `~/.omp/agent/models.yml`: `litellm` (GLM-5.4 and GLM-5.3 through the LiteLLM gateway, each also listed in `hm/programs/litellm/config.yaml`; restart the gateway after a change), `llama` (the local llama.cpp server of `~/work/local-llm`; its `contextWindow` must match that model's `CTX` there) and `omlx` (the same model on oMLX; its API key is read from `~/.omlx/settings.json` at request time, never stored here; `contextWindow` 65536 must match `max_context_window` in `~/.omlx/model_settings.json`)
- `bin/llm-engine` - Mac switch between the two local engines (llama-server through `~/work/local-llm/llama`, oMLX through `omlx`): `status`, `use llama [MODEL]`, `use omlx`, `stop`; passes oMLX's key to curl on stdin, never on a command line. The Fish aliases `omp-omlx` and `omp-qwen4` (`hm/programs/fish.nix`, Darwin only) run OMP with `~/.omp/agent/config-omlx.yml` and `~/.omp/agent/config-qwen4.yml`
- `bin/litellm-start` - Runs the LiteLLM gateway in the foreground with `hm/programs/litellm/config.yaml` (deployed to `~/.config/litellm/config.yaml`); needs `ZAI_API_KEY` in the environment
- `bin/litellm-ctl` - Runs `litellm-start` in the detached Screen session `litellm` (start, stop, status); passes only `ZAI_API_KEY` (and `ZAI_API_BASE`, if set) from `~/.config/litellm/env` (`LITELLM_KEY_FILE`), through the environment, never on a command line; logs to `~/.local/state/litellm/litellm.log`. The dev server uses `devserver/user/litellm-session.sh` instead
- `hm/programs/herdr-app/` - The Herdr Mac app's `keys.json`, `settings.json` (telemetry off) and `AGENTS.local.md`, linked into `~/.config/herdr-app/` on the Mac desktop only (the app writes the rest of that folder); `layouts/main-banners.json`, a clone of the app's `main` layout (0.1.20, never updated by the app) whose `toast` is the `toast-macos` mod built from `toast-macos.js`, which draws the shipped corner note and, while Herdr is not frontmost, sends a macOS banner through terminal-notifier's store path, and whose Agents list is the `agents-with-ids` mod (`agents-with-ids.js`, a one-file copy of the agents part of the app's `sheet-side` mod from 0.1.21, with each terminal's Herdr ID in its row); plus `move-space.js` and `resize-pane.js`, which `hm/xdg/default.nix` installs as the one-shot mods `move-space-up`/`move-space-down` (Alt+Shift+Up/Down; the app's `space.move` takes only a position) and `pane-grow`/`pane-shrink` (Alt+= and Alt+-; they run `rodeo-resize` on the space's machine, as the app gives mods no pane positions); `keys.json` is the app's defaults plus the Rodeo config's prefix-free keys, and `AGENTS.local.md` lists the Rodeo keys without an app command
- `libexec/rodeo-resize.py` - Zellij-style grow and shrink of the focused Rodeo pane in the shared Core layout, installed as `rodeo-resize` and bound to Alt+= and Alt+- in `hm/programs/rodeo/config.toml`; `tests/rodeo-resize-check.py` holds its checks
- `libexec/rodeo-move-workspace.py` - Moves Rodeo's focused workspace one place up or down by swapping it with its neighbour in the shared Core layout (Rodeo has no action for this), installed as `rodeo-move-workspace` and bound to Alt+Shift+Up and Alt+Shift+Down in `hm/programs/rodeo/config.toml`; `tests/rodeo-move-workspace-check.py` holds its checks
- `checks.nix` - Home Manager evaluation checks for Mac desktop, Linux headless and home/profile overrides
- `bin/hm-install` - Initial setup script requiring `-n <git_name> -e <git_email>`, with optional `--headless`; uses the actual home and checkout paths
- `bin/pml-dev` - Mac helper for the remote PML workstation through the `pml-dev` SSH alias (another server through `DEVSERVER_HOST`). `rodeo` runs Rodeo on the server over SSH, a fallback for the Mac's own `rodeo`, whose sidebar already shows pml-dev through the Mac Core's saved machine. The helper also forwards a loopback port, copies files, and uploads a screenshot (the newest, one chosen with `--pick` in fzf, or a given file) to `~/shots` and puts its server path on the clipboard for an agent prompt. `tests/pml-dev-check.sh` holds its offline controls.
- `bin/pml-db` - Mac helper that serves the remote PML PostgreSQL at `127.0.0.1:15432` through the `pml-db` SSH host alias (socat, one ssh session per connection)
- `bin/pml-dash` - Mac helper that runs `~/pml-load/publish.sh` then `~/pml-load/browse.sh` on `pml-dev`, forwarding remote `127.0.0.1:8766` to the same local port
- `devserver/` - Generic playbook for setting up a new Linux server for work with coding agents and moving the work of the checkouts in `PROJECTS` there (server and account setup, clones, MCP registration functions, Git, Claude Code, Codex and OMP migration); it names no project, and each project keeps its own steps in its own repository (PML: `scripts/devserver/`); `devserver/README.md` gives the order, `tests/devserver-check.sh` its offline controls, with the stand-in agent commands of `tests/agent-stubs.sh`

## Configuration Flow

External config (user, git name/email, optional homeDirectory and desktop) is passed via `ext_config` in `~/.config/home-manager/home.nix`, which imports this repo and merges with defaults in `default.nix`. macOS defaults to desktop and `/Users/<user>`; Linux defaults to headless and `/home/<user>`. Keep shared agent package definitions and pins in one place. Mutable agent settings and credentials stay outside Home Manager. Validate both profiles when changing shared modules; native Linux builds and runtime checks still need a Linux machine.
