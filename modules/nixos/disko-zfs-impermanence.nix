# Update devices to match your hardware.
# {
#  imports = [ ./disko-config.nix ];
#  disko.devices.disk.main.device = "/dev/sda";
# }
#
# This module only runs from the installer ISO: it formats the disk, then
# `nixos-install` deploys a toplevel whose mounts come from
# modules/hosts/framework/hardware-configuration.nix.  Nothing here is applied
# to a running system, so the pool name and dataset layout below must be kept
# in sync with that file by hand -- a mismatch is only discovered on reinstall,
# when the fresh pool has no dataset for the root filesystem to mount.
#
#   local/*  wiped every boot, or cheap to regenerate  -- never snapshotted
#   safe/*   irreplaceable state                       -- snapshotted
#
# zfstools' zfs-auto-snapshot only visits datasets carrying
# com.sun:auto-snapshot=true, so local/* would be skipped by omission; it is
# set explicitly to keep the intent legible.
{
  disko.devices = {
    disk = {
      main = {
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            zfs = {
              size = "100%";
              content = {
                type = "zfs";
                pool = "rpool";
              };
            };
          };
        };
      };
    };
    zpool = {
      rpool = {
        type = "zpool";
        rootFsOptions = {
          # https://wiki.archlinux.org/title/Install_Arch_Linux_on_ZFS
          acltype = "posixacl";
          atime = "off";
          compression = "zstd";
          mountpoint = "none";
          xattr = "sa";
        };
        options.ashift = "12";

        datasets = {
          "local" = {
            type = "zfs_fs";
            options.mountpoint = "none";
          };

          "local/nix" = {
            type = "zfs_fs";
            mountpoint = "/nix";
            options = {
              mountpoint = "legacy";
              "com.sun:auto-snapshot" = "false";
            };
          };

          "local/root" = {
            type = "zfs_fs";
            mountpoint = "/";
            options = {
              mountpoint = "legacy";
              "com.sun:auto-snapshot" = "false";
            };
            # Rolled back to on every boot -- see modules/nixos/darlings.nix.
            postCreateHook = ''
              zfs list -t snapshot -H -o name | grep -E '^rpool/local/root@blank$' \
                || zfs snapshot rpool/local/root@blank
            '';
          };

          # Build output and caches -- see modules/nixos/scratch.nix.
          "local/scratch" = {
            type = "zfs_fs";
            mountpoint = "/scratch";
            options = {
              mountpoint = "legacy";
              "com.sun:auto-snapshot" = "false";
            };
          };

          "safe" = {
            type = "zfs_fs";
            options.mountpoint = "none";
          };

          "safe/home" = {
            type = "zfs_fs";
            mountpoint = "/home";
            options = {
              mountpoint = "legacy";
              "com.sun:auto-snapshot" = "true";
            };
          };

          "safe/persist" = {
            type = "zfs_fs";
            mountpoint = "/persist";
            options = {
              mountpoint = "legacy";
              "com.sun:auto-snapshot" = "true";
            };
          };
        };
      };
    };
  };
}
