{ lib, homeModules, osConfig, ... }:
let
  isWSL = osConfig.wsl.enable or false;
in
{
  imports = [ homeModules.development ] ++ lib.optional (!isWSL) homeModules.desktop;

  # The NixOS Home Manager module supplies the account name and home directory.
  home.stateVersion = "22.11";

  # Only Framework has the scratch dataset for regenerable output.
  home.sessionVariables = lib.mkIf (!isWSL) {
    CARGO_TARGET_DIR = "/scratch/hinshun/cargo";
    XDG_CACHE_HOME = "/scratch/hinshun/cache";
  };

  programs.home-manager.enable = true;
  programs.git.settings.user = {
    name = "Edgar Lee";
    email = "edgarhinshunlee@gmail.com";
  };

  systemd.user.startServices = "sd-switch";
}
