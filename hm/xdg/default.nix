{ pkgs, config }:
let
  # The Herdr Mac app's Alt+Shift+Up/Down mods (hm/programs/herdr-app/move-space.js).
  # Link single files: the app writes jsconfig.json and .d.ts files beside them.
  moveSpace = direction: step:
    let dir = "herdr-app/mods/move-space-${direction}";
    in {
      "${dir}/main.js".text = builtins.replaceStrings [ "const step = -1;" ] [ "const step = ${step};" ]
        (builtins.readFile ../programs/herdr-app/move-space.js);
      "${dir}/mod.json".text = builtins.toJSON {
        place = "none";
        title = "Move space ${direction}";
        overlay = { width = 1; height = 1; };
      };
    };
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
  } // moveSpace "up" "-1" // moveSpace "down" "1");
}
