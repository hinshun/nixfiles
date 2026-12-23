{ osConfig, pkgs, homeModules, ... }:
{
  imports = with homeModules; [
    direnv
    helix
    starship
    zsh
  ];


  programs.git.enable = true;
  programs.git.settings.credential."https://github.com".helper = [ "" "${pkgs.gh}/bin/gh auth git-credential" ];
  programs.claude-code.enable = true;
  programs.codex.enable = true;

  home.packages = with pkgs; [
    age
    asciinema
    asciinema-agg
    awscli2
    bat
    cargo
    gcc
    gh
    git-lfs
    go
    hcloud
    htop
    jq
    nix-output-monitor
    npins
    opentofu
    # Keep the password manager without its graphical passmenu on WSL.
    (if osConfig.wsl.enable or false then pass.override {
      x11Support = false;
      waylandSupport = false;
      dmenuSupport = false;
    } else pass)
    pi-coding-agent
    ripgrep
    rustc
    tree
    uv
    weechat
  ];
}
