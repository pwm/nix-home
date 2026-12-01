# Install the upstream terminal client for Herdr Core. Update with bump-herdr rodeo.
{ pkgs }:
let
  pin = builtins.fromJSON (builtins.readFile ./rodeo.json);
  host = pkgs.stdenv.hostPlatform;
  target = "${host.parsed.cpu.name}-${if host.isDarwin then "apple-darwin" else "unknown-linux-musl"}";
  release = "https://github.com/lukeed/rodeo/releases/download/v${pin.version}";
  licenseFile = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/lukeed/rodeo/v${pin.version}/license";
    sha256 = pin.licenseSha256;
  };
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "rodeo";
  inherit (pin) version;
  src = pkgs.fetchurl {
    url = "${release}/rodeo-${target}.tar.gz";
    sha256 = pin.sha256.${target};
  };
  sourceRoot = ".";
  # The Linux binary is static. Preserve the Mach-O signature on macOS.
  dontFixup = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 rodeo "$out/bin/rodeo"
    install -Dm644 ${licenseFile} "$out/share/licenses/rodeo/LICENSE"
    runHook postInstall
  '';
  doInstallCheck = pkgs.stdenv.buildPlatform.canExecute host;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/rodeo" --version)" = "rodeo $version"
    runHook postInstallCheck
  '';
  meta = {
    description = "Keyboard-driven terminal client for Herdr Core";
    homepage = "https://github.com/lukeed/rodeo";
    license = pkgs.lib.licenses.mit;
    mainProgram = "rodeo";
    platforms = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
    sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
  };
}
