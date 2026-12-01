---
title: Herdr app on this Mac
date: 2026-12-01
---

# Herdr app on this Mac

Home Manager owns `keys.json`, `settings.json` and this file. They are
read-only links into the Nix store. Edit them in
`~/nix-home/hm/programs/herdr-app/`, then run `hm switch`. The Settings screen
and the zoom keys cannot save here.

`keys.json` holds the app's default keys plus the prefix-free keys of the Herdr
TUI config, `~/nix-home/hm/programs/herdr/config.toml` (Zellij's Alt keys).
Because the file is edited, the app no longer adds new default keys to it on
upgrade. Add them by hand.

- `option_as_alt` is `"right"`, as in Alacritty: the right Option key is Alt,
  and the left one types the British layout's characters (`#` is left Option+3).
- `alt-left` and `alt-right` switch tabs, also in the `terminal` section, in
  place of the default word jumps.
- The app has no prefix key, so the TUI's `ctrl+b` keys are not here.

These TUI keys have no app command yet:

- `alt+=` and `alt+-` (grow or shrink the pane on all sides): drag a divider.
- `alt+shift+up` and `alt+shift+down` (move the workspace): drag the space in
  the sidebar.
- `ctrl+n` (resize mode), `prefix+;` (last pane) and detach.
