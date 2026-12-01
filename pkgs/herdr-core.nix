# Install the official static Linux binary or the signed macOS app bundle.
{ pkgs }:
let
  pin = builtins.fromJSON (builtins.readFile ./herdr-core.json);
  host = pkgs.stdenv.hostPlatform;
  target = "${if host.isDarwin then "macos" else "linux"}-${host.parsed.cpu.name}";
in
assert pkgs.lib.assertMsg (pkgs.lib.versionAtLeast pin.version pkgs.herdr-core.version)
  "The nixpkgs Herdr Core is newer than the upstream pin. Run bump-herdr core.";
pkgs.stdenvNoCC.mkDerivation {
  pname = "herdr-core";
  inherit (pin) version;
  src = pkgs.fetchurl {
    url = "https://releases.herdr.dev/core/${pin.version}/herdr-core-${target}.tar.gz";
    sha256 = pin.sha256.${target};
  };
  sourceRoot = ".";
  dontFixup = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    if [ -d 'Herdr Core.app' ]; then
      mkdir -p "$out/Applications"
      cp -R 'Herdr Core.app' "$out/Applications/"
      ln -s '../Applications/Herdr Core.app/Contents/MacOS/herdr-core' "$out/bin/herdr-core"
    else
      install -m755 herdr-core "$out/bin/herdr-core"
    fi
    ln -s herdr-core "$out/bin/hc"
    install -Dm644 -t "$out/share/licenses/herdr-core" LICENSE THIRD-PARTY-NOTICES
    runHook postInstall
  '';
  doInstallCheck = pkgs.stdenv.buildPlatform.canExecute host;
  installCheckPhase = if host.isDarwin then ''
    # Launching the installed app can give its store directory protected macOS
    # metadata before Nix finishes registering the output. Test the same bytes
    # as a standalone executable in the build directory.
    test -x "$out/bin/hc"
    install -m755 "$out/bin/hc" "$TMPDIR/herdr-core-check"
    test "$("$TMPDIR/herdr-core-check" --version)" = "hc $version"
  '' else ''
    test "$("$out/bin/hc" --version)" = "hc $version"
  '';
  meta = {
    inherit (pkgs.herdr-core.meta) description homepage license;
    mainProgram = "hc";
    platforms = [ "aarch64-darwin" "x86_64-darwin" "aarch64-linux" "x86_64-linux" ];
    sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
  };
}
