{ config, pkgs, ...}: 

{

 # Lid Switch behavior
 services.logind.settings.Login = {
  HandleLidSwitch = "suspend-then-hibernate";
  HandleLidSwitchExternalPower = "lock";
  #HandleLidSwitchDocked = "ignore";
 };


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


 # one of "ignore", "poweroff", "reboot", "halt", "kexec", "suspend", "hibernate", "hybrid-sleep", "suspend-then-hibernate", "lock"
  
 # powertop (power saving)
 # Disabled: its --auto-tune fights TLP and re-enables USB autosuspend on the ASIX adapter
 powerManagement.powertop.enable = false;


   #Enable auto-cpufreq (power saving)
  #services.auto-cpufreq.enable = true;

  # Explicitely disable power profiles daemon
  # this allows other services to overtake power management
  services.power-profiles-daemon.enable = false;

    # Power management
  networking.networkmanager.wifi.powersave = true;

   # TLP (power saving)
  # KDE Plasma with NixOS 24.05 seems to have gotten less efficient
  # so a more powerful profile is set from the original
 services.tlp = {
       enable = true;
       settings = {
          TLP_DEFAULT_MODE = "BAT";
 	
          # CPU Driver operation mode (amd-pstate-epp)
 	  # which requires to be enabled with a kernel parameter
	  #CPU_DRIVER_OPMODE_ON_AC="active"; 
	  #CPU_DRIVER_OPMODE_ON_BAT="active";

	  # Controls OS characteristics around set power settings
	  PLATFORM_PROFILE_ON_AC="balanced"; # 'performance' also exists for maximum perf.
 	  PLATFORM_PROFILE_ON_BAT="low-power";

	  # Scaling governors
 	  # schedutil is chosen based on the concept of 
	  # unpegging cpu clocks as it's done on 'powersave'
          CPU_SCALING_GOVERNOR_ON_AC = "performance"; 
          CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

          # The pstate driver acts based on these parameters
          CPU_ENERGY_PERF_POLICY_ON_BAT = "power"; # balance_power
          CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

          CPU_MIN_PERF_ON_AC = 0;
          CPU_MAX_PERF_ON_AC = 100;
          CPU_MIN_PERF_ON_BAT = 0;
          CPU_MAX_PERF_ON_BAT = 70;
	
	  # Boosting settings
	  CPU_BOOST_ON_AC=1;
	  CPU_BOOST_ON_BAT=0;

          # ASPM Power management set to a non-agressive default
	  # This also should respect kernel parameters such as 'pcie_aspm=off'
	  RUNTIME_PM_ON_BAT = "auto";
          RUNTIME_PM_ON_AC = "auto";

          # Further ASPM settings
	  PCIE_ASPM_ON_AC="default";
          PCIE_ASPM_ON_BAT="powersupersave";

          # Optional: helps save long term battery health
         # START_CHARGE_THRESH_BAT0 = 85; # 40 and below it starts to charge
         # STOP_CHARGE_THRESH_BAT0 = 90; # 80 and above it stops charging

          # iGPU Settings
	  #RADEON_DPM_STATE_ON_AC="performance";
	  #RADEON_DPM_STATE_ON_BAT="battery";
	
	  # Misc
	  #WIFI_PWR_ON_AC="off";
	  #WIFI_PWR_ON_BAT="on";

          USB_DENYLIST = "0b95:1790";

          # Wi-Fi power saving on battery; Bluetooth off on battery when nothing is connected
          WIFI_PWR_ON_BAT = "on";
          DEVICES_TO_DISABLE_ON_BAT_NOT_IN_USE = "bluetooth";
	
      };
   };

}
