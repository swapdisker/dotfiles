  { config, pkgs, ... }:
  
  {	
  
  # Enable virt-manager (VM)
  #programs.virt-manager.enable = true;

  #virtualisation.libvirtd = {
  #enable = true;
  #  qemu = {
  #    package = pkgs.qemu_kvm;
  #    runAsRoot = true;
  #    swtpm.enable = true;
  #    ovmf = {
  #      enable = true;
  #      packages = [(pkgs.OVMF.override {
  #        secureBoot = true;
  #        tpmSupport = true;
  #      }).fd];
  #    };
  #  };
  #};

   # Docker (rootless)
   #virtualisation.docker = {
   #enable = false;
   # Customize Docker daemon settings using the daemon.settings option
   #daemon.settings = {
   #  dns = [ "1.1.1.1" "8.8.8.8" ];
   #  log-driver = "journald";
   #  registry-mirrors = [ "https://mirror.gcr.io" ];
   #  storage-driver = "overlay2";
   #};
   # Use the rootless mode - run Docker daemon as non-root user
   #rootless = {
   #  enable = false;
   #  setSocketVariable = false;
   #  };
   #};

  # VMWare (really only useful for windows)
# services.xserver.videoDrivers = [ "vmware" ];
# virtualisation.vmware.host.extraPackages = with pkgs; [
#   open-vm-tools
#   vmfs-tools
#   ntfs3g
# ];
# virtualisation.vmware.guest.enable = true;
# virtualisation.vmware.host.enable = true;

  # Virtio (Windows guests)
 virtualisation.libvirtd.qemu.vhostUserPackages = [ pkgs.virtiofsd ];

   environment.systemPackages = with pkgs; [    
     quickemu
  ];

  }
