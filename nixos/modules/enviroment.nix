{ config, pkgs, lib, ... }:

{

  # Wayland hint for TWM enviroments
  #environment.sessionVariables.NIXOS_OZONE_WL = "1";

environment.systemPackages = [
  (pkgs.writeShellScriptBin "rebuild" ''
    set -euo pipefail
    repo="$HOME/dotfiles"
    cd "$repo"

    git add -A                     # flakes only see files git tracks
    sudo nixos-rebuild "''${2:-switch}" --flake "$repo/nixos#default"

    # commit only if the rebuild succeeded and a message was given
    if [ -n "''${1:-}" ]; then
      git commit -m "$1" && echo "committed: $1"
    fi
  '')

  # dwt: toggle the touchpad's disable-while-typing in sway (off = usable while gaming)
  #   dwt [toggle|on|off]
  (pkgs.writeShellApplication {
    name = "dwt";
    runtimeInputs = [ pkgs.jq pkgs.libnotify ];
    text = ''
      action="''${1:-toggle}"

      if [ "$action" = toggle ]; then
        current=$(swaymsg -t get_inputs -r \
          | jq -r 'first(.[] | select(.type == "touchpad") | .libinput.dwt)')
        if [ "$current" = enabled ]; then action=off; else action=on; fi
      fi

      case "$action" in
        on)  swaymsg input type:touchpad dwt enabled;  msg="Normal mode: touchpad blocked while typing" ;;
        off) swaymsg input type:touchpad dwt disabled; msg="Gaming mode: touchpad always active" ;;
        *)   echo "usage: dwt [on|off|toggle]" >&2; exit 1 ;;
      esac

      echo "$msg"
      notify-send -t 1500 "Touchpad" "$msg" || true
    '';
  })
];


  # Session Variables setup as im not using a greeter
  environment.sessionVariables = {
    # Cleanly tell apps to use Wayland
    XDG_SESSION_TYPE = "wayland";
    XDG_CURRENT_DESKTOP = "sway";
    #WLR_NO_HARDWARE_CURSORS = "1";
    #WLR_RENDERER = "vulkan"; # off: testing power without ICC profile 
 
    # Fix for Java apps 
    _JAVA_AWT_WM_NONREPARENTING = "1";
  
    # Fix for Electron/Chromium apps
    NIXOS_OZONE_WL = "1";
  };

  # You hope you never have to use this on NixOS
  #services.flatpak.enable = false;

  # Fix: No GSettings schemas are installed on the system
  # Required by GTK apps not to crash randomly
  environment.variables = rec {
     GSETTINGS_SCHEMA_DIR="${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}/glib-2.0/schemas";
     CPLUS_INCLUDE_PATH = builtins.concatStringsSep ":" [
  	"${pkgs.gcc-unwrapped}/include/c++/${pkgs.gcc-unwrapped.version}"
  	"${pkgs.gcc-unwrapped}/include/c++/${pkgs.gcc-unwrapped.version}/x86_64-unknown-linux-gnu"
        "${pkgs.glibc.dev}/include"
	];
     #GTK_THEME="Adwaita:dark";
  };

   #environment.systemPackages = with pkgs;[
   # adw-gtk3
  #];

  # required for some apps to follow dark mode (requires the adw-gtk3 package)
  #programs.dconf = {
  #  enable = true;
  #  profiles.user.databases = [{
  #    settings = with lib.gvariant; {
  #      "org/gnome/desktop/interface" = {
  #        color-scheme = "prefer-dark";
  #        gtk-theme = "adw-gtk3-dark";
  #      };
  #    };
  #  }];
  # };


   # Bash command aliases
   environment.shellAliases = {
     nixconfdir = "cd /etc/nixos/modules";
     nixrebuild = "sudo nixos-rebuild switch --flake /etc/nixos/#default";
     ll = "ls -l";
     #kali-2800 = "quickemu --vm ~/VMs/kali-current.conf --width 2880 --height 1800";
     #kali-1080 = "quickemu --vm ~/VMs/kali-current.conf --width 1920 --height 1080";
     kali-vm = "SDL_VIDEODRIVER=wayland quickemu --vm ~/VMs/kali-current.conf";
     kali-headless = "quickemu --vm ~/VMs/kali-current.conf --display none";
     kali-ssh = "ssh pisca@localhost -p 22220";
     fixaudio = "systemctl --user restart pipewire pipewire-pulse wireplumber";
     restartotd = "systemctl --user restart opentabletdriver";
     batlevel = "upower -i /org/freedesktop/UPower/devices/battery_BAT1 | grep -E 'percentage|energy-rate|time to'"; 
  };



 }
