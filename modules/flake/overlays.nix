{ lib, inputs, ... }:
{
  perSystem = { pkgs, system, ... }: {
    _module.args.pkgs = import inputs.nixpkgs {
      inherit system;
      overlays = with inputs; [
        agenix.overlays.default
        nix-snapshotter.overlays.default
        mcman.overlays.default
        zerofs.overlays.default
      ] ++ [
        (self: super: {
          # Patch niri to populate tile_pos_in_workspace_view for scrolling
          # tiles. Needed by eyespy-niri to map gaze coordinates onto
          # specific tiles. Upstream only fills this field for floating tiles.
          niri = super.niri.overrideAttrs (old: {
            patches = (old.patches or []) ++ [
              ../../patches/niri/0001-ipc-populate-tile_pos_in_workspace_view-for-scrollin.patch
            ];
          });

          claude-code = super.claude-code.overrideAttrs (old: rec {
            version = "2.1.346";
            src = super.fetchurl {
              url = "https://storage.googleapis.com/claude-code-dist-86c565f3-f756-42ad-8dfa-d59b1c096819/claude-code-releases/${version}/linux-x64/claude";
              hash = "sha256-t2377RtzdRpUhbuNROoVMlhUkJrIIBCncUO2IQwiDQY=";
            };
          });
        })
        (self: super:
          let pkgsByName = (builtins.readDir ../pkgs);
          in lib.mapAttrs (name: _: pkgs.callPackage (../pkgs + "/${name}") {}) pkgsByName
        )
      ];
      config.allowUnfree = true;
    };

    packages.raspberry = pkgs.minecraft-raspberry-flavoured;
  };
}
