{ osConfig, ... }:
{
  programs.direnv = {
    enable = true;
    enableZshIntegration = !(osConfig.programs.direnv.enable && osConfig.programs.direnv.enableZshIntegration);
  };
}
