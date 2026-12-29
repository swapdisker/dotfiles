{ config, pkgs, inputs, ... }: 

{

  # Enable sound with pipewire.
  #services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;

    # Fix: Crackling audio with many audio clients open, issue was present on NixOS 24.11
    # Increasing quantum values:
    # "Quantum" is a way in which computers process audio data in chunks
    # so augmenting it would presumably increase latency
    #extraConfig.pipewire = {
    #  "context.properties" = {
    #    "default.clock.rate" = 48000;
    #    "default.clock.quantum" = 512;
    #    "default.clock.min-quantum" = 512;
    #    "default.clock.max-quantum" = 512;
    #  };
    #};

    # DDJ-FLX4: never pick it as the default output/input on its own. Otherwise system audio
    # (EasyEffects is always running) holds the card and Mixxx can't open it through ALSA.
    # It can still be selected by hand for other apps.
    wireplumber.extraConfig."51-ddj-flx4" = {
      "monitor.alsa.rules" = [
        {
          matches = [
            { "node.name" = "~alsa_output.*DDJ-FLX4.*"; }
            { "node.name" = "~alsa_input.*DDJ-FLX4.*"; }
          ];
          actions.update-props = {
            "priority.session" = 50;
            "priority.driver" = 50;
          };
        }
      ];
    };

  };

  # Musnix (https://github.com/musnix/musnix)
  # musnix provides a set of simple, high-level configuration options for doing real-time
  # audio work in NixOS, including optimizing the kernel, applying the CONFIG_PREEMPT_RT patch
  # to it, and adjusting various low-level system settings.
  #musnix.enable = false;
  #
  #musnix.kernel.realtime = true; # CONFIG_PREEMPT_RT patch, wil rebuild the kernel
  #
  # This service will ensure that a realtime process won't hang the machine.
  # Default value: true if musnix.kernel.realtime = true, otherwise false
  #musnix.das_watchdog.enable = true;

  environment.systemPackages = with pkgs; [
    #ardour
    bitwig-studio
    # DJing with the DDJ-FLX4 (mapping is built in). From unstable for Mixxx 2.6 (Key Shift
    # pads, stems); go back to plain `mixxx` once the stable channel has 2.6.
    inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.mixxx
    helm
    #vital
    #tap-plugins
    #x42-plugins
    #qjackctl
    #qpwgraph
    #bespokesynth-with-vst2

  ];

}
