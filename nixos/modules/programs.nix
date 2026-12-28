{ config, pkgs, inputs, ...}:

{


  services.flatpak.enable = true;

  hardware.opentabletdriver.enable = true;
  hardware.opentabletdriver.daemon.enable = true;
  

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -g fish_greeting ""

      function y
	set tmp (mktemp -t "yazi-cwd.XXXXXX")
	command yazi $argv --cwd-file="$tmp"
	if read -z cwd < "$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
		builtin cd -- "$cwd"
	end
	rm -f -- "$tmp"
       end
      '';
};

  # Steam
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = false; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = false; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = false; # Open ports in the firewall for Steam Local Network Game Transfers
  };  

  # GameMode: performance governor/priority while a game runs (launch with: gamemoderun %command%)
  programs.gamemode = {
    enable = true;
    enableRenice = true;
  };

  # Gamescope: nested micro-compositor for games (fullscreen, FPS cap, FSR upscaling)
  programs.gamescope = {
    enable = true;
    capSysNice = false; # true breaks launching from Steam (bwrap can't inherit caps)
  };

    # Install firefox
  programs.firefox = {
     enable = true;
     #package = pkgs.firefox-esr;
     preferences = {
       "media.ffmpeg.vaapi.enabled" = true;   # hardware video decoding via VA-API
       "gfx.webrender.compositor.force-enabled" = true;   # video as its own Wayland layer; remove if you see glitches
     };
   };
  
  programs.tmux = {
    enable = true;
    clock24 = true;
    extraConfig = ''
      set -g default-shell /run/current-system/sw/bin/fish
      set -sg escape-time 10
      set -g base-index 1
      setw -g pane-base-index 1
      set-option -g renumber-windows on
      set-window-option -g mode-keys vi
      '';
  };

    programs.foot = {
      enable = true;
      enableFishIntegration = true;
      theme = "gruvbox";

      settings = {
        main = {
          term = "foot";
	  dpi-aware = "yes";
          #font = "MonoLisa Nerd Font:size=14";
          shell = "fish";
          #pad = "30x30";
          #selection-target = "clipboard";
        };

        scrollback = {
          lines = 10000;
        };
      };
    };


  programs.nix-ld.enable = false;
  #programs.nix-ld.libraries = with pkgs; [
  #  stdenv.cc.cc.lib   # libstdc++ / libgcc
  #  libgbm
  #  nspr
  #  nss
  #  glib
  #  gtk3
  #  atk
  #  at-spi2-atk
  #  at-spi2-core
  #  cairo
  #  pango
  #  cups
  #  dbus
  #  expat
  #  libdrm
  #  libxkbcommon
  #  mesa
  #  alsa-lib
  #  xorg.libX11
  #  xorg.libXcomposite
  #  xorg.libXdamage
  #  xorg.libXext
  #  xorg.libXfixes
  #  xorg.libXrandr
  #  xorg.libXtst
  #  xorg.libxcb
  #];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [    
    android-tools
    krita
    claude-code
    cursor-cli
    code-cursor
    #tmux
    ungoogled-chromium
    lazygit
    scrcpy # uses v4l2loopback
    wget
    #glibc
    easyeffects
    kdePackages.breeze-icons
    #zoom
    openvpn
    #kdePackages.kdeconnect-kde
    clang-tools
    gnumake
    gcc
    p7zip
    unzip
    #inkscape
    unrar-free
    htop
    rustc
    #vlc
    cargo
    #wireshark
    git 
    pciutils # real lspci (busybox shadowed coreutils with stripped-down versions)
    usbutils # lsusb
    nodejs
    #opentabletdriver
    #libwacom
    xournalpp
    loupe
    gh
    #ntfs3g
    #helix
    inputs.nvim-sandboxed.packages.x86_64-linux.default
    #inputs.nvim-sandboxed.packages.x86_64-linux.online
    #inputs.nvim-sandboxed.packages.x86_64-linux.bare
    #(prismlauncher.override {
    #  additionalLibs = with pkgs; [
    #    nspr
    #    nss
    #    glib
    #    gtk3
    #    atk
    #    at-spi2-atk
    #    at-spi2-core
    #    cairo
    #    pango
    #    cups
    #    dbus
    #    expat
    #    libdrm
    #    libxkbcommon
    #    mesa
    #    alsa-lib
    #    xorg.libX11
    #    xorg.libXcomposite
    #    xorg.libXdamage
    #    xorg.libXext
    #    xorg.libXfixes
    #    xorg.libXrandr
    #    xorg.libXtst
    #    xorg.libxcb
    #  ];
    #})
  ];
}
