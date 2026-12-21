# A dataset for output that can always be rebuilt.
#
# /home is snapshotted every 15 minutes by services.zfs.autoSnapshot.  Build
# artifacts churn constantly, so each snapshot pins another copy of them: a
# 127G tree of cargo target/ directories left 413G of snapshots holding
# versions of files that no longer existed.  Deleting the files reclaims
# nothing on its own -- the space only comes back when every snapshot
# referencing them is destroyed.
#
# Anything under this mount opts out of that entirely, so `rm -rf` is
# immediate and the retention policy has nothing large to hold onto.
{ config, lib, ... }:

let
  cfg = config.scratch;

in {
  options.scratch = {
    enable = lib.mkEnableOption "unsnapshotted scratch dataset";

    device = lib.mkOption {
      type = lib.types.str;
      default = "rpool/local/scratch";
      description = ''
        ZFS dataset backing the scratch mount.  Must be declared in
        modules/nixos/disko-zfs-impermanence.nix with
        com.sun:auto-snapshot=false, or snapshots defeat the purpose.
      '';
    };

    mountPoint = lib.mkOption {
      type = lib.types.str;
      default = "/scratch";
      description = "Where to mount the scratch dataset.";
    };

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "hinshun" ];
      description = ''
        Users to give a private directory under {option}`scratch.mountPoint`.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    fileSystems.${cfg.mountPoint} = {
      device = cfg.device;
      fsType = "zfs";
    };

    # / is rolled back every boot, so the mount point itself is recreated from
    # nothing each time; the dataset's own contents survive independently.
    systemd.tmpfiles.rules =
      map (user: "d ${cfg.mountPoint}/${user} 0700 ${user} users - -") cfg.users;
  };
}
