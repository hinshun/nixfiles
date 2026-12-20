{ inputs, ... }:
{
  nixosHosts.framework = ./framework/configuration.nix;
  nixosHosts.minimal = ./minimal/configuration.nix;

  # Keep WSL on its installed release independently of the shared unstable package set.
  flake.nixosConfigurations.wsl = inputs.nixpkgs-wsl.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      inputs.nixos-wsl.nixosModules.wsl
      ./wsl/configuration.nix
    ];
  };
}
