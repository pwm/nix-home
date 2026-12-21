# Use the Google release pinned by bump-agy. Keep the nixpkgs install phase,
# Linux ELF fixups and the install check that runs agy --version.
{ pkgs }:
let
  pin = pkgs.lib.importJSON ./antigravity-cli.json;
  host = pkgs.stdenv.hostPlatform;
in
pkgs.antigravity-cli.overrideAttrs (prev: {
  inherit (pin) version;
  src = pkgs.fetchurl pin.platforms.${host.system};
  # The nixpkgs build ID and update script refer to its own release.
  passthru = { };

  # Keep the ADC default local to agy, even in an existing SSH session.
  nativeBuildInputs = prev.nativeBuildInputs ++ [ pkgs.makeWrapper ];
  postInstall = (prev.postInstall or "") + ''
    wrapProgram "$out/bin/agy" \
      --set-default AGY_ADC_AUTH true \
      --set AGY_CLI_DISABLE_AUTO_UPDATE true
  '';
})
