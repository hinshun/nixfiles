{ osConfig, pkgs, homeModules, ... }:
{
  imports = with homeModules; [
    containers
    direnv
    helix
    nix-snapshotter
    starship
    zsh
  ];

  home.containers = {
    enable = true;
    type = "rootless";
  };

  programs.git.enable = true;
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
    nix-output-monitor
    npins
    opentofu
    # Keep the password manager without its graphical passmenu on WSL.
    (if osConfig.wsl.enable or false then pass.override {
      x11Support = false;
      waylandSupport = false;
      dmenuSupport = false;
    } else pass)
    ripgrep
    rustc
    uv
    weechat
  ];
}
