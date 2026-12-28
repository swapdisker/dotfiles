{ config, pkgs, ...}:

{
  # Keyboard remapping 
  # Rebinds caps lock to escape 
#  services.xserver.xkb.options = "caps:escape";
 # console.useXkbConfig = true; # Applies this in TTY, too

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  zramSwap.enable = true;

  # Acer A14-52MT firmware bug: UCSI keeps reporting events for a USB-C
  # "connector 2" the driver rejects ("bogus connector number in CCI: 2"),
  # flooding the log ~2x/s and waking the chip. Charging is handled by the EC.
  # Remove this line if a USB-C port stops charging/working, or after a BIOS fix.
  boot.blacklistedKernelModules = [ "ucsi_acpi" ];

  boot.kernelParams = [
    "quiet"
    "splash"
    "resume_offset=12854528"   # swapfile offset for hibernation (btrfs /swap/swapfile)
  ];

  # Enables advanced kernel crash logging
  # This will trigger a separate mini-kernel whose only job is to retrieve the kernel dump
  # It should also drop us into a rescue shell
  boot.crashDump.enable = true;
  boot.crashDump.reservedMemory = "512M"; # Assign more memory than default (128M) to the crash kernel to ensure it fits and boots

  boot.crashDump.kernelParams = [
    "systemd.unit=rescue.target" # Directs systemd to the rescue shell
    "nr_cpus=1" # Assign a single core to the crash kernel for stability
    "irqpoll" # Simple polling method for interrupts 
    "reset_devices" # Try to reset devices, specially Audio and Video
    "nomodeset" # Stop video drivers from loading
    "console=tty0" # This should drop us into a tty
  ];

  # Simulates a webcam
  #boot.extraModulePackages = with config.boot.kernelPackages; [ v4l2loopback ];
  # Kernel package
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # NTSync: native Windows sync primitives for Wine (/dev/ntsync)
  boot.kernelModules = [ "ntsync" ];

  # Set your time zone.
  time.timeZone = "America/Lima";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # SEC: sudo security
  security.sudo.execWheelOnly = true;

  # SEC: nix only allowed for wheel group
  nix.settings.allowed-users = [ "@wheel" ];

  swapDevices = [ { device = "/swap/swapfile"; } ];
  boot.resumeDevice = "/dev/mapper/cryptroot";


  #Fix: System cant recover from sleep with a VM running
  #systemd.services.systemd-suspend.environment.SYSTEMD_SLEEP_FREEZE_USER_SESSIONS = "false";

}
