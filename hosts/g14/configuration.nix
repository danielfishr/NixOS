{
  imports = [
    ../../modules/common.nix
    ../../modules/spelling.nix
    ./hardware-configuration.nix
    ./laptop.nix
    ./gaming.nix
    ./networking.nix
    ./services.nix
    ./development.nix
    ./desktop.nix
    ./keyboard.nix
  ];

  networking.hostName = "g14";
  system.stateVersion = "26.05";
}
