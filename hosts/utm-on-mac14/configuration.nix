{ pkgs, ... }:

{
  imports = [
    ../../modules/common.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "utm-on-mac14";
  system.stateVersion = "26.05";

  services.spice-vdagentd.enable = true;
  programs.waybar.enable = true;
  environment.systemPackages = [ pkgs.mako ];
  environment.etc."xdg/waybar/config.jsonc".source = ../../config/waybar/config.jsonc;
  environment.etc."xdg/waybar/style.css".source = ../../config/waybar/style.css;

  environment.etc."hypr/host.lua".text = builtins.readFile ./hyprland.lua;
}
