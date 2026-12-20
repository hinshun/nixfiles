{
  wsl.enable = true;
  wsl.defaultUser = "nixos";

  programs.git.enable = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "26.11";
}
