# Keep the TUI's nixpkgs integration assets, completions and platform fixes.
{ pkgs, pin ? builtins.fromJSON (builtins.readFile ./herdr.json) }:
let
  inherit (pin) version;
  src = pkgs.fetchFromGitHub {
    owner = "herdrdev";
    repo = "herdr";
    tag = "v${version}";
    hash = pin.source;
  };
in
assert pkgs.lib.assertMsg (pkgs.lib.versionAtLeast version pkgs.herdr.version)
  "The nixpkgs Herdr TUI is newer than the upstream pin. Run bump-herdr tui.";
pkgs.herdr.overrideAttrs (old: {
  inherit version src;
  cargoHash = pin.cargo;
  cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
    inherit (old) pname;
    inherit version src;
    sourceRoot = old.sourceRoot or null;
    hash = pin.cargo;
  };
  zigDeps = pkgs.zig_0_16.fetchDeps {
    inherit (old) pname;
    inherit version;
    src = "${src}/vendor/libghostty-vt";
    fetchAll = true;
    hash = pin.zig;
  };
})
