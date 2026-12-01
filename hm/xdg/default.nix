{ pkgs, config }:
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

    # recursive links only config.toml, herdr writes its logs and socket here
    herdr = {
      source = ../programs/herdr;
      recursive = true;
    };
  } // pkgs.lib.optionalAttrs (config.desktop && pkgs.stdenv.hostPlatform.isDarwin) {

    # The Herdr Mac app (a manual install, it updates itself) writes the other
    # files in its folder, so link only these three. AGENTS.local.md says why.
    "herdr-app/keys.json".source = ../programs/herdr-app/keys.json;
    "herdr-app/settings.json".source = ../programs/herdr-app/settings.json;
    "herdr-app/AGENTS.local.md".source = ../programs/herdr-app/AGENTS.local.md;
  };
}
