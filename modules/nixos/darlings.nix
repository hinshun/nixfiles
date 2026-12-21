{ lib, ... }:
{
  boot = {
    # source: https://grahamc.com/blog/erase-your-darlings
    initrd.systemd.services.rollback-root = {
      description = "Rollback ZFS root to blank snapshot";
      wantedBy = [ "initrd.target" ];
      after = [ "zfs-import-rpool.service" ];
      before = [ "sysroot.mount" ];
      unitConfig.DefaultDependencies = "no";
      serviceConfig.Type = "oneshot";
      script = ''
        zfs rollback -r rpool/local/root@blank
      '';
    };

    # source: https://grahamc.com/blog/nixos-on-zfs
    kernelParams = [ "elevator=none" ];
  };

  environment.etc."NetworkManager/system-connections" = {
    source = "/persist/etc/NetworkManager/system-connections/";
  };

  systemd.tmpfiles.rules = [
    "L /var/lib/docker - - - - /persist/var/lib/docker"

    # systemd records when each Persistent= timer last fired as a stamp file
    # under /var/lib/systemd/timers.  That path is on the root dataset, which
    # is rolled back to @blank above, so every boot systemd finds no stamps,
    # concludes each timer missed its window, and fires all of them at startup.
    #
    # The visible symptom was ZFS snapshots labelled "monthly" carrying a boot
    # timestamp rather than one per month, burning the 12-snapshot monthly
    # retention in about three weeks.  fstrim, fwupd-refresh, zfs-scrub and
    # zpool-trim were running every boot for the same reason.
    "d /persist/var/lib/systemd 0755 root root - -"
    "d /persist/var/lib/systemd/timers 0755 root root - -"
    "L+ /var/lib/systemd/timers - - - - /persist/var/lib/systemd/timers"
  ];

  fileSystems = {
    "/var/lib/bluetooth" = {
      device = "/persist/var/lib/bluetooth";
      fsType = "none";
      options = [
        "bind"
        "noauto"
        "x-systemd.automount"
      ];
      noCheck = true;
    };    

    # Ensure SSH keys are available for agenix to decrypt during stage-2-init.
    "/persist".neededForBoot = true;
  };

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
    };
    hostKeys = [
      {
        path = "/persist/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
    ];
  };
}
