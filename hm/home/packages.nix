{ pkgs, desktop }:
with pkgs; [
  _1password-cli
  antigravity-cli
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
  google-cloud-sdk
  graph-easy
  graphviz
  herdr-core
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
  # -I keeps the script's folder, /nix/store itself, out of the import path:
  # Python would list its tens of thousands of entries on every key press.
  (writeShellScriptBin "rodeo-resize" ''
    exec ${python3}/bin/python3 -I ${../../libexec/rodeo-resize.py} ${herdr-core}/bin/hc "$@"
  '')
  (writeShellScriptBin "rodeo-move-workspace" ''
    exec ${python3}/bin/python3 -I ${../../libexec/rodeo-move-workspace.py} ${herdr-core}/bin/hc "$@"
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
  # Herdr Mac app banners: the toast-macos mod (hm/xdg) uses its store path.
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
  # VS Code's font
  fira-code
  fira-code-symbols
  # Alacritty's font; the Herdr Mac app ships its own copy
  jetbrains-mono
  inkscape
  sqlitebrowser
  vscode
]
