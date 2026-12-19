{ config, pkgs, ...}:

{

 services.tailscale.enable = true;

   # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  networking.firewall.enable = true;

# Enable the OpenSSH daemon.
  #services.openssh.enable = true;


  # SEC: SSHD features disabled
  services.openssh.settings = {
    passwordAuthentication = false;
    allowSFTP = false; # Don't set this if you need SFTP
    kbdInteractiveAuthentication = false;
    extraConfig = ''
      AllowTcpForwarding yes
      X11Forwarding no
      AllowAgentForwarding no
      AllowStreamLocalForwarding no
      AuthenticationMethods publickey
    '';
  };

   networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;


   #Enable Bluetooth  
#  hardware.bluetooth.enable = true; # enables support for Bluetooth
hardware.bluetooth = {
  enable = true;
  input.General = {
    ClassicBondedOnly = false;
    UserspaceHID = true;
  };
};
boot.kernelModules = [ "uhid" ]; 


 hardware.bluetooth.powerOnBoot = true; # powers up the default Bluetooth controller on boot
  services.blueman.enable = true; # Blueman alternate GUI



}
