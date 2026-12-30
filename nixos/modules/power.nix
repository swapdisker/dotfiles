{ config, pkgs, lib, ...}:

let
  # powermode: caps the chip's power on battery and leaves three of the four performance cores idle,
  # with a one-command "game" override.
  #   powermode game    full power + TLP AC settings, even on battery (for gaming)
  #   powermode auto    back to normal: TLP auto-switching, power cap and efficiency cores on battery
  #   powermode status  show current mode and limits
  powermode = pkgs.writeShellScriptBin "powermode" ''
    export PATH=${lib.makeBinPath [ pkgs.coreutils pkgs.tlp pkgs.systemd ]}:/run/wrappers/bin:$PATH
    [ "$(id -u)" -eq 0 ] || exec sudo "$0" "$@"

    FLAG=/run/powermode-game
    BAT_LONG_W=8;  BAT_SHORT_W=12     # battery: sustained / burst package power (W)
    AC_LONG_W=30;  AC_SHORT_W=37      # firmware defaults on this Acer

    setlimits() {
      for z in /sys/class/powercap/intel-rapl-mmio:0 /sys/class/powercap/intel-rapl:0; do
        [ -d "$z" ] || continue
        for c in 0 1 2; do
          [ -f "$z/constraint_''${c}_name" ] || continue
          case "$(cat "$z/constraint_''${c}_name")" in
            long_term)  echo $(( $1 * 1000000 )) > "$z/constraint_''${c}_power_limit_uw" 2>/dev/null ;;
            short_term) echo $(( $2 * 1000000 )) > "$z/constraint_''${c}_power_limit_uw" 2>/dev/null ;;
          esac
        done
      done
    }
    # Which cores do the work. CPUs 0-3 are performance cores, 4-7 are efficiency cores.
    # Measured 27 Dec 2026 on video playback: 4-7 only = 7.63 W -> 6.90 W for the whole laptop.
    # 29 Dec 2026: apps also get one performance core (0), because 4-7 alone hit 100% and froze.
    # $1 = CPUs for apps, $2 = CPUs for services, $3 = the same as $2 as a hex mask (interrupts)
    setcores() {
      systemctl set-property --runtime user.slice AllowedCPUs="$1"
      for s in system.slice init.scope; do
        systemctl set-property --runtime "$s" AllowedCPUs="$2"
      done
      echo "$3" > /sys/devices/virtual/workqueue/cpumask
      echo "$3" > /proc/irq/default_smp_affinity
      for f in /proc/irq/[0-9]*/smp_affinity; do
        { echo "$3" > "$f"; } 2>/dev/null || true   # some interrupts can't be moved
      done
    }
    on_ac() { [ "$(cat /sys/class/power_supply/ACAD/online 2>/dev/null)" = 1 ]; }
    apply() {
      if [ -e "$FLAG" ] || on_ac; then
        setlimits $AC_LONG_W $AC_SHORT_W; setcores 0-7 0-7 ff
      else
        setlimits $BAT_LONG_W $BAT_SHORT_W; setcores 0,4-7 4-7 f0
      fi
    }

    case "''${1:-status}" in
      game)  touch "$FLAG"; tlp ac >/dev/null; apply
             echo "game mode: full power until you run 'powermode auto'" ;;
      auto)  rm -f "$FLAG"; tlp start >/dev/null; apply
             echo "auto mode: power cap and efficiency cores on battery, full power on AC" ;;
      apply) apply ;;   # used by udev/resume/boot
      status|*)
             if [ -e "$FLAG" ]; then echo "mode: game"; else echo "mode: auto"; fi
             if on_ac; then echo "power: AC"; else echo "power: battery"; fi
             echo "cores in use: $(cat /sys/fs/cgroup/user.slice/cpuset.cpus.effective 2>/dev/null)"
             z=/sys/class/powercap/intel-rapl-mmio:0
             for c in 0 1; do
               [ -f "$z/constraint_''${c}_name" ] && echo "$(cat "$z/constraint_''${c}_name"): $(( $(cat "$z/constraint_''${c}_power_limit_uw") / 1000000 )) W"
             done ;;
    esac
  '';
in
{
  environment.systemPackages = [ powermode ];

  # Re-apply the cap when the charger is plugged/unplugged (after TLP has switched profiles),
  # at boot and after resume (firmware can reset the limits)
  systemd.services.powermode-apply = {
    description = "Apply battery power cap";
    wantedBy = [ "multi-user.target" ];
    serviceConfig.Type = "oneshot";
    script = "sleep 2; ${powermode}/bin/powermode apply";
  };
  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", KERNEL=="ACAD", RUN+="${pkgs.systemd}/bin/systemctl start --no-block powermode-apply.service"
  '';
  powerManagement.resumeCommands = "${powermode}/bin/powermode apply";

  # Lid: suspend on battery, then hibernate after 30 min; just lock on AC
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "lock";
    #HandleLidSwitchDocked = "ignore";
  };
  # options: "ignore", "poweroff", "reboot", "halt", "kexec", "suspend",
  # "hibernate", "hybrid-sleep", "suspend-then-hibernate", "lock"

  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30min";
    HibernateMode = "shutdown";   # hibernate = real power-off, so the firmware can't wake it
  };

  # Workaround for systemd bug #38193. The wake-up alarm can ring up to a second before
  # systemd's own 30-minute timer ends; systemd then thinks a person woke the laptop and
  # never hibernates. This hook runs right after waking, before systemd checks its timer:
  # if the timer is about to end, it waits for it. Any other wake-up passes straight through.
  # Remove it once systemd has the fix (PR #44650).
  environment.etc."systemd/system-sleep/hibernate-early-wake" = {
    mode = "0755";
    text = ''
      #!${pkgs.runtimeShell}
      [ "$2" = suspend-then-hibernate ] && [ "$SYSTEMD_SLEEP_ACTION" = suspend ] || exit 0
      START=/run/hibernate-early-wake
      DELAY=180000   # HibernateDelaySec (30 min), in hundredths of a second
      read -r up _ < /proc/uptime   # keeps counting during sleep, e.g. 1234.56
      now=$(( 10#''${up/./} ))
      case "$1" in
        pre)  echo "$now" > "$START" ;;
        post) [ -r "$START" ] || exit 0
              left=$(( $(< "$START") + DELAY - now ))
              if [ "$left" -gt -100 ] && [ "$left" -lt 300 ]; then
                ${pkgs.coreutils}/bin/sleep "$(( left / 100 + 2 ))"
              fi ;;
      esac
      exit 0
    '';
  };

  services.upower = {
    enable = true;
    criticalPowerAction = "Hibernate";  # default is HybridSleep, which keeps drawing power on s2idle
    percentageCritical = 6;
    percentageAction = 5;               # a bit more margin to write the ~3.5 GB image
  };

  # Start UPower at boot, not when an app first asks for it, so battery history has no gaps
  systemd.services.upower.wantedBy = [ "multi-user.target" ];

  # TLP handles all power tuning; these would fight it
  powerManagement.powertop.enable = false;    # --auto-tune re-enables USB autosuspend on the ASIX adapter
  services.power-profiles-daemon.enable = false;

  networking.networkmanager.wifi.powersave = true;

  services.tlp = {
    enable = true;
    settings = {
      TLP_DEFAULT_MODE = "BAT";

      # Platform profile (Acer firmware)
      PLATFORM_PROFILE_ON_AC = "balanced";    # 'performance' also exists
      PLATFORM_PROFILE_ON_BAT = "low-power";

      # intel_pstate: governor + energy/performance preference (EPP)
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 100;   # was 40: no saving once the performance cores are idle (measured)

      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 1;   # was 0: felt slow on efficiency cores only; the 8 W cap still applies

      # PCIe runtime power management and ASPM
      RUNTIME_PM_ON_AC = "auto";
      RUNTIME_PM_ON_BAT = "auto";
      PCIE_ASPM_ON_AC = "default";
      PCIE_ASPM_ON_BAT = "powersupersave";

      # Wi-Fi power saving on battery; Bluetooth off on battery when nothing is connected
      WIFI_PWR_ON_BAT = "on";
      DEVICES_TO_DISABLE_ON_BAT_NOT_IN_USE = "bluetooth";

      # ASIX AX88179A USB ethernet: autosuspend drops its link
      USB_DENYLIST = "0b95:1790";
    };
  };
}
