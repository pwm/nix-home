# Rodeo, the terminal client for Herdr Core, and the Core setting it relies on.
# Rodeo's keys and sidebar settings are in rodeo/config.toml.
{ pkgs }:
{ config, ... }:
let
  toml = pkgs.formats.toml { };
in
{
  xdg.configFile."rodeo/config.toml".source =
    toml.generate "rodeo-config.toml" (builtins.fromTOML (builtins.readFile ./rodeo/config.toml));

  # New panes start the Nix Fish, not the account's login shell (zsh on the
  # Mac, bash on the server). Each machine's Core picks its own path, so the
  # Mac's Rodeo can open panes on the server too: a shell path in Rodeo's
  # config would go to every machine it shows. As Rodeo did, the Mac starts a
  # login shell. Core still runs command lines (`hc run 'a && b'`) with sh.
  xdg.configFile."herdr-core/config.toml".source = toml.generate "herdr-core-config.toml" {
    shell = [ "${config.home.homeDirectory}/.nix-profile/bin/fish" ]
      ++ pkgs.lib.optional pkgs.stdenv.hostPlatform.isDarwin "-l";
  };
}
