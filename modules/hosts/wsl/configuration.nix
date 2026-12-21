{ config, inputs, pkgs, profiles, ... }:
{
  imports = [ inputs.nixos-wsl.nixosModules.wsl ];

  wsl.enable = true;
  wsl.defaultUser = "nixos";
  users.users.${config.wsl.defaultUser}.shell = pkgs.zsh;

  home-manager.users.${config.wsl.defaultUser} = profiles.hinshun;

  environment.systemPackages = with pkgs; [
    codex
    claude-code
    zellij
  ];

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.git.enable = true;
  programs.zsh.enable = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "26.11";
}
