{ pkgs, homeModules, ... }:
{
  imports = with homeModules; [
    containers
    direnv
    gaming
    helix
    nix-snapshotter
    starship
    streaming
    wayland
    zsh
  ];

  home = {
    username = "hinshun";
    homeDirectory = "/home/hinshun";
    stateVersion = "22.11";

    # Keep regenerable output off the snapshotted /home dataset -- see
    # modules/nixos/scratch.nix for why this matters.
    #
    # CARGO_TARGET_DIR moves build output out of every project's ./target,
    # so paths like ./target/release/foo no longer resolve to a fresh build.
    sessionVariables = {
      CARGO_TARGET_DIR = "/scratch/hinshun/cargo";
      XDG_CACHE_HOME = "/scratch/hinshun/cache";
    };
  };

  home.containers = {
    enable = true;
    type = "rootless";
  };

  programs.home-manager.enable = true;

  programs.google-chrome = {
    enable = true;
  };

  programs.firefox = {
    enable = true;
    profiles.hinshun = {
      settings = {
        "dom.security.https_only_mode" = true;
      };
    };
  };

  programs.git = {
    enable = true;
    userName = "Edgar Lee";
    userEmail = "edgarhinshunlee@gmail.com";
  };

  programs.claude-code = {
    enable = true;
  };

  programs.codex = {
    enable = true;
  };

  programs.ghostty = {
    enable = true;
    systemd.enable = true;
    enableZshIntegration = true;
  };

  # Perform systemd service updates automatically, will eventually become the
  # new default.
  systemd.user.startServices = "sd-switch";

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    age
    asciinema
    asciinema-agg
    awscli2
    cargo
    discord
    gcc
    gh
    git-lfs
    go
    hcloud
    nix-output-monitor
    npins
    obsidian
    opentofu
    pass
    quickshell
    remmina
    rustc
    uv
    vlc
    weechat
    zoom-us
  ];
}
