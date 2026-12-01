{ pkgs, config }:
let
  # One-shot Herdr Mac app mods: a key opens one with mod.open, it acts and
  # closes. Each source file in hm/programs/herdr-app/ makes two mods, the
  # second with one line changed. Link single files: the app writes
  # jsconfig.json and .d.ts files beside them.
  oneShotMod = name: source: from: to: {
    "herdr-app/mods/${name}/main.js".text =
      builtins.replaceStrings [ from ] [ to ] (builtins.readFile source);
    "herdr-app/mods/${name}/mod.json".text = builtins.toJSON {
      place = "none";
      title = name;
      overlay = { width = 1; height = 1; };
    };
  };
  moveSpace = ../programs/herdr-app/move-space.js;
  resizePane = ../programs/herdr-app/resize-pane.js;
  appMods =
    oneShotMod "move-space-up" moveSpace "" ""
    // oneShotMod "move-space-down" moveSpace "const step = -1;" "const step = 1;"
    // oneShotMod "pane-grow" resizePane "" ""
    // oneShotMod "pane-shrink" resizePane ''const mode = "grow";'' ''const mode = "shrink";'';
in
{
  enable = true;

  configFile = {
    "litellm/config.yaml".source = ../programs/litellm/config.yaml;

    "yt-dlp/config".source = ../programs/yt-dlp/config;

    "fish/functions" = {
      source = ../programs/fish/functions;
      recursive = true;
    };

    # When iterating on the config, it's easier to comment this out and just symlink it:
    # ln -s $HOME/nix-home/hm/programs/nvim/ nvim
    nvim = {
      source = ../programs/nvim;
      recursive = true;
    };

    zellij = {
      source = ../programs/zellij;
      recursive = true;
    };
  } // pkgs.lib.optionalAttrs (config.desktop && pkgs.stdenv.hostPlatform.isDarwin) ({

    # The Herdr Mac app (a manual install, it updates itself) writes the other
    # files in its folder, so link only these files. AGENTS.local.md says why.
    "herdr-app/keys.json".source = ../programs/herdr-app/keys.json;
    "herdr-app/settings.json".source = ../programs/herdr-app/settings.json;
    "herdr-app/AGENTS.local.md".source = ../programs/herdr-app/AGENTS.local.md;
  } // appMods);
}
