{ config, pkgs, ...}:
{

  services.printing.drivers = [
    pkgs.gutenprint
    pkgs.hplip 
  ];	

    # Enable CUPS to print documents.
  services.printing.enable = true;


   # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };



}
