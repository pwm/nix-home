---
title: Herdr app on this Mac
date: 2026-12-01
---

# Herdr app on this Mac

Home Manager owns `keys.json`, `settings.json` and this file. They are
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
- The app has no prefix key, so Rodeo's `ctrl+b` keys are not here.

These Rodeo keys have no app command yet:

- `alt+=` and `alt+-` (grow or shrink the pane on all sides): drag a divider.
- `ctrl+n` (resize mode), `prefix+;` (last pane) and detach.

`alt-shift-up` and `alt-shift-down` move the shown space one place in the
sidebar, as in Rodeo. `space.move` takes only a position, so each key opens a
one-shot mod with `mod.open` (`mods/move-space-up/` and `mods/move-space-down/`),
which moves the space and closes itself. Both are built from
`~/nix-home/hm/programs/herdr-app/move-space.js`.

`settings.json` sets `telemetry` to `false`: the app sends no anonymous usage
data. It also sets the terminal font to JetBrains Mono at 16, as in Alacritty.
A running app did not apply these after `hm switch` replaced the link (keys
did); quit and reopen it (Cmd+Q) after changing them.
