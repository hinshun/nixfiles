{ pkgs, inputs, nixosModules, profiles, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./agenix.nix
    (import ./host.nix { user = "hinshun"; })
  ] ++ (with nixosModules; [
    darlings
    disko
    framework-11th-gen-intel
    modernNix
    # nixbuild
    scratch
    wayland
    # containerd
    # nix-snapshotter
    # buildkitd
  ]);

  home-manager.users = { inherit (profiles) hinshun; };

  nix = {
    settings = {
      trusted-users = [ "root" "hinshun" ];
    };

    # boot.loader.systemd-boot.configurationLimit only bounds the entries in
    # the boot menu, not the profile generations themselves, so nothing was
    # collecting them: 384 system generations had accumulated since 2022.
    #
    # This only reclaims generations.  Space held by `result` symlinks and
    # .direnv shell profiles stays live until those roots are removed by hand.
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };

    optimise.automatic = true;
  };

  users.groups.plugdev = {};
  services.udev.extraRules = ''
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", MODE="0660", GROUP="plugdev"
  '';

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot = {
    enable = true;
    # Limits number of stored generations.
    configurationLimit = 50;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  time.timeZone = "America/New_York";
  # time.timeZone = "Asia/Hong_Kong";

  networking = {
    hostId = "633815e9";
    hostName = "framework";
    enableIPv6 = false;
    networkmanager.enable = true;
    firewall = {
      trustedInterfaces = [ "tailscale0" ];
      allowedUDPPorts = [ 41641 ];
      allowedUDPPortRanges = [
        { from = 32768; to = 60999; }
      ];
    };
  };

  environment = {
    pathsToLink = [ "/libexec" ];

    systemPackages = with pkgs; [
      bat
      brightnessctl
      dnsutils
      fzf
      htop
      jq
      pamixer
      pinentry-curses
      psmisc
      python3
      ripgrep
      shadow
      tree
      xdg-utils
      xsel
      xxd
    ];
  };

  users.users.hinshun.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAID8A7CSL/pjWC4uV8EHGqelPEfE62PAi9I/x31yCmIoP hinshun@drv.world"
  ];

  programs.zsh.enable = true;
  # programs.ssh.startAgent = true;

  programs.steam.enable = true;

  hardware.bluetooth.enable = true;
  security.rtkit.enable = true;
  services.fwupd.enable = true;

  services.zfs = {
    autoScrub.enable = true;
    autoSnapshot.enable = true;
  };

  scratch = {
    enable = true;
    users = [ "hinshun" ];
  };

  services.fstrim.enable = true;
  services.tailscale.enable = true;
  services.pcscd.enable = true;
  services.fprintd.enable = true;
  programs.gnupg.agent = {
    enable = true;
  };

  services.xserver.xkb.options = "ctrl:nocaps";

  programs.niri.enable = true;

  virtualisation.docker.enable = true;

  # security.wrappers = {
  #   nerdctl = {
  #     setuid = true;
  #     owner = "root";
  #     group = "root";
  #     source = "${pkgs.nerdctl}/bin/nerdctl";
  #   };
  # };

  # virtualisation.containerd = {
  #   enable = true;
  #   nixSnapshotterIntegration = true;
  # };

  # services.nix-snapshotter = {
  #   enable = true;
  # };

  # services.buildkitd = {
  #   enable = true;
  # };

  xdg = {
    autostart.enable = true;
    portal = {
      enable = true;
    };
  };

  services.pulseaudio.enable = false;
  services.thermald.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    jack.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
    };
  };

  users = {
    mutableUsers = false;
    users = {
      root = {
        initialHashedPassword = "\$6\$iAk5.37C6RP0/eWn\$iaWSIognqRcFQ/CyoPGJmMC/jMujKwEAuKC55WYTA2WpnahREEgQpapKtltppoohZY1TaUeIs7Wob4bSNg8pg.";
      };
      hinshun = {
        isNormalUser = true;
        createHome = true;
        initialHashedPassword = "\$6\$RFQgR6OLNzEzzTMa\$gdYpa.d1hJhBK7awTnQA9.lb2nlVmzFyH8BxBlSd6o69IuAWBtzuF3irWJcfKuU/GGsJMjr0hBMDOVHOBwap7/";
      	extraGroups = [
          "buildkitd"
          "containerd"
    	    "docker"
          "input"
    	    "networkmanager"
          "plugdev"
          "tty"
    	    "wheel"
        ];
      	group = "users";
      	uid = 1000;
      	home = "/home/hinshun";
      	shell = pkgs.zsh;

      	subUidRanges = [
      	  { startUid = 100000; count = 65536; }
      	];
      	subGidRanges = [
      	  { startGid = 100000; count = 65536; }
      	];
      };
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.05"; # Did you read the comment?
}
