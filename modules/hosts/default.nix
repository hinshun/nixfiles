let
  developmentHost = module: {
    imports = [ module ];
    services.tailscale.enable = true;
  };
in
{
  nixosHosts.framework = developmentHost ./framework/configuration.nix;
  nixosHosts.minimal = ./minimal/configuration.nix;
  nixosHosts.wsl = developmentHost ./wsl/configuration.nix;
}
