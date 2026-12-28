{ config, pkgs, ...}:

{


#  programs.adb.enable = true;
  #users.users.navi.extraGroups = [ "adbusers" ];
#  environment.systemPackages = with pkgs; [ scrcpy ];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  # Audio group provided by musnix in extraGroups
  # libvirtd allows virtualization
  # video allows usage of 'light' brightness change 
  users.users.navi = {
    isNormalUser = true;
    description = "navi";
    #shell = pkgs.zsh;
    extraGroups = [ "adbusers" "networkmanager" "wheel" "libvirtd" "audio" "dialout" "video" "gamemode" ];
    packages = with pkgs; [
      #kdePackages.kate
      osu-lazer-bin
      onlyoffice-desktopeditors
      #spotify
      #ungoogled-chromium
      obsidian
      #krita
      #prismlauncher
      obs-studio
      keepassxc
      tor-browser
      mpv
      vscodium
      papers
      yazi
    ];
  };

}
