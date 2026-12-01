{ pkgs, desktop }:
with pkgs; [
  _1password-cli
  awscli2
  bash
  bat
  bun
  cachix
  claude-code
  codex
  csvlens
  curl
  delta
  difftastic
  direnv
  dust
  duckdb
  eza
  fastgron
  fd
  # File search MCP server (dmtrKovalenko/fff). Register it once with:
  #   claude mcp add -s user fff -- ~/.nix-profile/bin/fff-mcp --no-update-check
  # ~/.claude.json holds that registration and cannot be managed here, as
  # Claude Code rewrites it at runtime. NB nixpkgs `fff` is an unrelated project.
  fff-mcp
  ffmpeg
  fish
  fontconfig
  fzf
  fzy
  gh
  git
  glow
  gnupg
  graph-easy
  graphviz
  herdr
  herdr-core
  # Zellij's Alt+= / Alt+- for herdr, see hm/programs/herdr/config.toml
  (import ../../pkgs/herdr-resize.nix { inherit pkgs; })
  # Alt+Shift+Up / Alt+Shift+Down move the active herdr workspace
  (import ../../pkgs/herdr-move-workspace.nix { inherit pkgs; })
  htop
  # neofetch was removed from nixpkgs, hyfetch's neowofetch is its maintained fork
  hyfetch
  hyperfine
  imagemagick
  inetutils
  innoextract
  irssi
  jdk
  jq
  librsvg
  litellm
  lua
  lftp
  mdcat
  miller
  nil
  nix-diff
  nix-prefetch-git
  nix-tree
  omp
  openssl
  otel-cli
  qemu
  p7zip
  pandoc
  pstree
  pwgen
  # macOS's /usr/bin/python3 is 3.9; devserver/migrate/codex.sh needs tomllib (3.11+)
  python3
  qpdf
  restish
  ripgrep
  rodeo
  (writeShellScriptBin "rodeo-resize" ''
    exec ${python3}/bin/python3 ${../../libexec/rodeo-resize.py} ${herdr-core}/bin/hc "$@"
  '')
  scc
  sd
  shellcheck
  socat
  sops
  termshark
  tesseract
  tig
  tldr
  tokei
  tree
  wget
  yq-go
  zellij
  zenith
] ++ lib.optionals stdenv.hostPlatform.isDarwin [
  # Herdr's silent desktop banners, with click-to-activate for Alacritty.
  terminal-notifier
  # Linux keeps the distribution's ssh: it matches /etc/ssh/ssh_config (nixpkgs'
  # openssh warns on every connection about Ubuntu's GSSAPIAuthentication) and
  # gets the distribution's security updates
  openssh
] ++ lib.optionals stdenv.hostPlatform.isLinux [
  # macOS's pbcopy for a headless server: OSC 52 asks the local terminal,
  # through ssh and zellij, to put stdin on its clipboard
  (writeShellScriptBin "pbcopy" ''
    printf '\e]52;c;%s\a' "$(${coreutils}/bin/base64 -w0)" > /dev/tty
  '')
] ++ lib.optionals desktop [
  fira-code
  fira-code-symbols
  inkscape
  sqlitebrowser
  vscode
  warp-terminal
]
