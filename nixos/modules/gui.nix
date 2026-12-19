{ config, pkgs, ...}:

{

  # Niri TWM
  # programs.niri.enable = false;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = false; # I'll remove this later to implement login with tty
  services.displayManager.sddm.wayland.enable = true;
  services.desktopManager.plasma6.enable = false;

  hardware.acpilight.enable = true;

  # Maybe needed by swaylock
  security.pam.services.swaylock = {};
  
  # Needed for Nautilus outside GNOME
  # Then verify 'GIO_EXTRA_MODULES' env variable is set correctly
  services.gvfs.enable = true;
  
  # Compatibility workaround for GNOME / GTK Apps outside GNOME
  # Required as a configuration backend
  programs.dconf.enable = true;

  programs.waybar.enable = true;

  # Sway TWM
  programs.sway = {
    enable = true;
    wrapperFeatures = {
	base = true;
	gtk = true;
    };
  };

  environment.systemPackages = with pkgs; [

    # Utilities
    swaybg
    #swww
    rofi
    grim
    slurp
    adwaita-icon-theme
    pavucontrol
    gnome-keyring # For programs requesting to store secrets

    # Required for portals in Niri
    #xdg-desktop-portal-gtk
    xdg-desktop-portal-gnome
    nautilus # The above portals use nautilus as a file-picker

    wl-clipboard # wl copy and paste from stdin / stdout
    swaylock
    swayidle
    dunst
    # Rootless Xwayland implementation
    # Allows Xwayland apps to look crisp even on HiDPI displays
    xwayland-satellite
   

  ];

 xdg.portal.wlr.settings.screencast = {
  chooser_type = "simple";
  chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -or";
 }; 
 # Fonts
 # For proper emoji rendering in firefox 
 fonts.fontconfig.useEmbeddedBitmaps = true;

  # Fonts
  fonts.packages = with pkgs; [
   noto-fonts
   noto-fonts-cjk-sans
   noto-fonts-color-emoji
   fira-code
   fira-code-symbols
   nerd-fonts.jetbrains-mono
   ipafont
   kochi-substitute
   carlito
   hubot-sans
   eurofurence
   comic-mono
   montserrat
   helvetica-neue-lt-std
   font-awesome
  ];

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  # services.xserver.enable = true;


  # Configure keymap in X11
  # services.xserver.xkb = {
  #     layout = "us";
  #     variant = "";


}
