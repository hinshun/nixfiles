{ pkgs, homeModules, ... }:
{
  imports = with homeModules; [
    gaming
    streaming
    wayland
  ];

  programs.google-chrome.enable = true;
  programs.firefox = {
    enable = true;
    profiles.hinshun.settings."dom.security.https_only_mode" = true;
  };

  programs.ghostty = {
    enable = true;
    systemd.enable = true;
    enableZshIntegration = true;
  };

  home.packages = with pkgs; [
    discord
    obsidian
    quickshell
    remmina
    vlc
    zoom-us
  ];
}
