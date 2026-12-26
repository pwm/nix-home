---
title: Herdr app on this Mac
date: 2026-12-01
---

# Herdr app on this Mac

Home Manager owns `keys.json`, `settings.json`, this file, the layout
`layouts/main-banners.json` and the mods `move-space-up`, `move-space-down`,
`pane-grow`, `pane-shrink`, `toast-macos` and `agents-with-ids`. They are
read-only links into the Nix store. Edit them in
`~/nix-home/hm/programs/herdr-app/`, then run `hm switch`. The Settings screen
and the zoom keys cannot save here.

`keys.json` holds the app's default keys plus the prefix-free keys of the Rodeo
config, `~/nix-home/hm/programs/rodeo/config.toml` (Zellij's Alt keys).
Because the file is edited, the app no longer adds new default keys to it on
upgrade. Add them by hand.

- `option_as_alt` is `"right"`, as in Alacritty: the right Option key is Alt,
  and the left one types the British layout's characters (`#` is left Option+3).
- `alt-left` and `alt-right` switch tabs, also in the `terminal` section, in
  place of the default word jumps.
- `cmd-f11` copies and `cmd-f12` pastes in a terminal, as in Alacritty
  (`hm/programs/alacritty/alacritty.toml`).
- The app has no prefix key, so Rodeo's `ctrl+b` keys are not here.

These Rodeo keys have no app command yet:

- `ctrl+n` (resize mode), `prefix+;` (last pane) and detach.

`alt-shift-up` and `alt-shift-down` move the shown space one place in the
sidebar, as in Rodeo. `space.move` takes only a position, so each key opens a
one-shot mod with `mod.open` (`mods/move-space-up/` and `mods/move-space-down/`),
which moves the space and closes itself. Both are built from
`~/nix-home/hm/programs/herdr-app/move-space.js`.

`alt-=` (also `alt-+`) and `alt--` grow and shrink the focused pane on every
side with a neighbour, as in Rodeo. `pane.resize` moves only one border and a
mod gets no pane positions, so the one-shot mods `pane-grow` and `pane-shrink`
(from `resize-pane.js`) run Rodeo's `rodeo-resize` on the space's machine,
which changes the split sizes in that machine's Core layout.

`settings.json` sets `telemetry` to `false`: the app sends no anonymous usage
data. It also sets the terminal font to JetBrains Mono at 16, as in Alacritty.
A running app did not apply these after `hm switch` replaced the link (keys
did); quit and reopen it (Cmd+Q) after changing them.

The shown layout is `main-banners`, a clone of the shipped `main` (from
0.1.20) whose root sets `"toast": "toast-macos"`. The `toast-macos` mod
(`~/nix-home/hm/programs/herdr-app/toast-macos.js`) draws the shipped corner
note and, while Herdr is not the frontmost app, also sends a macOS banner with
terminal-notifier; a click on it runs the note's action through `herdr-app do`.
The app never updates a clone: to take a newer `main`, clone it, add the
`toast` key, give the `agents` block the mod below, and replace the file in
nix-home.

The layout's `agents` block shows the `agents-with-ids` mod
(`~/nix-home/hm/programs/herdr-app/agents-with-ids.js`): the shipped Agents list
with each terminal's Herdr id (`t1x`) at the end of its row. The id is the one
its own machine uses, so `pml-dev/t1x` shows as `t1x`. A mod can load only its
own files, so this is a one-file copy of the agents part of `sheet-side` (from
0.1.21), and the app does not update it. The rest of the sidebar is still the
shipped `sheet-side`.
