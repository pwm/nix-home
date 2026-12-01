# Rodeo, the terminal client for Herdr Core. Its keys and sidebar settings are
# in rodeo/config.toml.
{ pkgs }:
{ config, lib, ... }:
{
  xdg.configFile."rodeo/config.toml".source =
    (pkgs.formats.toml { }).generate "rodeo-config.toml"
      (lib.recursiveUpdate (builtins.fromTOML (builtins.readFile ./rodeo/config.toml)) {
        # New panes start the Nix Fish, not the account's login shell (zsh on
        # the Mac, bash on the server). Rodeo sends this path to every machine
        # it shows, so open the server's panes with `pml-dev rodeo`.
        terminal.default_shell = "${config.home.homeDirectory}/.nix-profile/bin/fish";
      });
}
