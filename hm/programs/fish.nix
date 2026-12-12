{ pkgs, desktop }:
{
  enable = true;

  # Appended to ~/.config/fish/config.fish
  interactiveShellInit = pkgs.lib.optionalString (desktop && pkgs.stdenv.hostPlatform.isDarwin) ''
    # Disable Alacritty's bell-triggered Dock bounce in the outer local terminal.
    # Set this before a multiplexer starts; Rodeo's desktop banners are separate.
    if set -q ALACRITTY_WINDOW_ID; and not set -q TMUX; and not set -q ZELLIJ; and not set -q SSH_CONNECTION
        printf '\033[?1042l'
    end
  '' + pkgs.lib.optionalString desktop ''
    # Start zellij in each new terminal, as Home Manager's fish integration
    # would, unless `set -U zellij_autostart off` (`on` starts it again)
    if test "$TERM" != dumb; and test "$zellij_autostart" != off
        eval (${pkgs.lib.getExe pkgs.zellij} setup --generate-auto-start fish | string collect)
    end

  '' + ''
    # Don't delete PATH from here !!! See notes in home.sessionPath
    # fish_add_path --move is idempotent: it moves existing entries to the front
    # instead of adding copies, so nested shells do not accumulate duplicates.
    fish_add_path --global --move --path $HOME/nix-home/bin $HOME/.local/bin $HOME/.docker/bin $HOME/.nix-profile/bin /nix/var/nix/profiles/default/bin

    # files with multiple functions need manual sourcing (fish by default likes 1 function per file)
    source $HOME/.config/fish/functions/zellij.fish

    # So that it fires upon opening a new tab
    zellij_tab_names
  '';

  shellAliases = {
    hm = "hm-run home-manager";
    h = "history | fzy";
    f = "fd | fzy";
    ll = "exa -la --git";
    cat = "bat -pp";
    rga = "rg -g '*.{art}'";
    rgb = "rg -g '*.{sh}'";
    rgh = "rg -g '*.{hs}'";
    rgj = "rg -g '*.{js,ts,tsx}'";
    rgjs = "rg -g '*.{json}'";
    rgn = "rg -g '*.{nix}'";
    rgs = "rg -g '*.{sql}'";
    rgt = "rg -g '*.{tf}'";
    gt = "git ls-tree -r --name-only HEAD 2>/dev/null | tree -C --fromfile";
    gf = "git commit -a --fixup=(git rev-parse HEAD | cut -c 1-8)";
    b = "git for-each-ref refs/heads --format='%(refname:short)' --sort='refname' | fzy --query \"$argv\" | xargs git checkout";
    bm = "git checkout master 2>/dev/null || git checkout main";
    bd = "git for-each-ref refs/heads --format='%(refname:short)' --sort='refname' | rg -v \"master|main\" | fzy --query \"$argv\" | xargs git branch -D";
    p = "git push origin (git branch --show-current)";
    pr = "gh pr create --fill";
    ppr = "p && pr";
    gfp = "gf && p";
    cdr = "set -q PRJ_ROOT; and cd $PRJ_ROOT; or cd .";
    ngrok = "op plugin run -- ngrok";
  } // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    s = "pbpaste | nc termbin.com 9999";
    # OMP on the oMLX engine (llm-engine use omlx first); plain omp uses llama.
    omp-omlx = "omp --config ~/.omp/agent/config-omlx.yml";
    # OMP on Qwen4 (llm-engine use llama qwen4-35b-a3b first).
    omp-qwen4 = "omp --config ~/.omp/agent/config-qwen4.yml";
  };
}
