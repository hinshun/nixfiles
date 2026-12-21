{
  nixosHosts.framework = ./framework/configuration.nix;
  nixosHosts.minimal = ./minimal/configuration.nix;
  nixosHosts.wsl = ./wsl/configuration.nix;
}
