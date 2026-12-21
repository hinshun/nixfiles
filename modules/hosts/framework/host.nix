# The host side of bench/compare: a `bench-host` command the benchmark runs
# through sudo with no password, for the kernel state a run's timing
# depends on. It takes one of five verbs:
#
#   compact    write back dirty pages and compact free memory, so every run
#              starts with the same chance at transparent huge pages
#   cap-arc    hold the ZFS ARC at 4 GiB, so an evaluator that needs most of
#              memory does not wait on the ARC shrinking mid-run, while the
#              few hundred megabytes of files the runs read stay cached
#   uncap-arc  return the ARC ceiling to the module default
#   pin-clock  hold every core at 2 GHz, its floor and ceiling both, under
#              the clock at which this host's package throttles under load
#   unpin-clock
#              return every core to its hardware floor and ceiling
#
# The script lives in the store and the rule names each verb, so the grant
# is exactly these five commands. Import the module from the system
# configuration with the user who runs the benchmark:
#
#   imports = [ (import /path/to/enix/bench/compare/host.nix { user = "hinshun"; }) ];
{user}: {pkgs, ...}: let
  arcCap = 4 * 1024 * 1024 * 1024;
  pinnedKHz = 2000000;
  benchHost = pkgs.writeShellApplication {
    name = "bench-host";
    runtimeInputs = [pkgs.coreutils];
    text = ''
      arc=/sys/module/zfs/parameters/zfs_arc_max
      case "''${1:-}" in
        compact)
          sync
          echo 1 > /proc/sys/vm/compact_memory
          ;;
        cap-arc)
          if [ -e "$arc" ]; then echo ${toString arcCap} > "$arc"; fi
          ;;
        uncap-arc)
          if [ -e "$arc" ]; then echo 0 > "$arc"; fi
          ;;
        pin-clock)
          # The ceiling drops before the floor rises, so the floor never
          # stands above the ceiling.
          for d in /sys/devices/system/cpu/cpu[0-9]*/cpufreq; do
            echo ${toString pinnedKHz} > "$d/scaling_max_freq"
            echo ${toString pinnedKHz} > "$d/scaling_min_freq"
          done
          ;;
        unpin-clock)
          for d in /sys/devices/system/cpu/cpu[0-9]*/cpufreq; do
            cat "$d/cpuinfo_min_freq" > "$d/scaling_min_freq"
            cat "$d/cpuinfo_max_freq" > "$d/scaling_max_freq"
          done
          ;;
        *)
          echo "usage: bench-host compact|cap-arc|uncap-arc|pin-clock|unpin-clock" >&2
          exit 2
          ;;
      esac
    '';
  };
in {
  environment.systemPackages = [benchHost];
  security.sudo.extraRules = [
    {
      users = [user];
      commands =
        map (verb: {
          command = "/run/current-system/sw/bin/bench-host ${verb}";
          options = ["NOPASSWD"];
        }) ["compact" "cap-arc" "uncap-arc" "pin-clock" "unpin-clock"];
    }
  ];
}
