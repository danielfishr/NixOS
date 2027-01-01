{ config, pkgs, primaryUser, ... }:

let
  home = config.users.users.${primaryUser.name}.home;
  hyprWindowSwitcher = pkgs.writeShellApplication {
    name = "hypr-window-switcher";
    runtimeInputs = [ pkgs.coreutils pkgs.fuzzel pkgs.gawk pkgs.hyprland pkgs.jq ];
    text = builtins.readFile ../config/hypr/window-switcher.sh;
  };
in
{
  programs.hyprland.enable = true;

  environment.systemPackages = [ hyprWindowSwitcher ];

  environment.etc."hypr/hyprland.lua".text = ''
    ${builtins.readFile ../config/hypr/hyprland.lua}
    ${config.environment.etc."hypr/host.lua".text}
  '';

  systemd.tmpfiles.rules = [
    "d ${home}/.config 0755 ${primaryUser.name} users -"
    "d ${home}/.config/hypr 0755 ${primaryUser.name} users -"
    "L ${home}/.config/hypr/hyprland.lua - - - - /etc/hypr/hyprland.lua"
  ];
}
