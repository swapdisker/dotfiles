{ config, pkgs, ...}:

{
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

  services.upower = {
    enable = true;
    criticalPowerAction = "Hibernate";  # default is HybridSleep, which keeps drawing power on s2idle
    percentageCritical = 6;
    percentageAction = 5;               # a bit more margin to write the ~3.5 GB image
  };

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
      CPU_MAX_PERF_ON_BAT = 70;

      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;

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
