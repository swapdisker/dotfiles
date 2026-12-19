# Main NixOS configuration module
{ config, pkgs, ... }:

{
  imports =
    [ 
      ./hardware-configuration.nix
      #/home/cisco/musnix
      ./modules/virtualization.nix
      ./modules/power.nix
      ./modules/audio.nix
      ./modules/networking.nix
      ./modules/system.nix
      ./modules/programs.nix
      ./modules/users.nix
      ./modules/gui.nix
      ./modules/enviroment.nix
      ./modules/services.nix

    ];
 
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?

  # Allow unfree packages
  # Sometimes one cannot eat from ideology
  nixpkgs.config.allowUnfree = true;


}
