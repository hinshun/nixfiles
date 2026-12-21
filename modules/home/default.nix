{ lib, inputs, ... }:
let
  inputModules = {
    noctalia = inputs.noctalia.homeModules.default;
  };

in {
  flake.homeModules = lib.mkMerge [
    (lib.readModules ./.)
    inputModules
  ];
}
