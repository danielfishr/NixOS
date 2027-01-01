{ config, dms, dms-greeter, pkgs, primaryUser, ... }:

{
  imports = [
    dms.nixosModules.default
    dms-greeter.nixosModules.default
  ];

  services.xserver.displayManager.lightdm.enable = false;
  programs.dms-greeter = {
    enable = true;
    compositor.name = "hyprland";
    configHome = config.users.users.${primaryUser.name}.home;
  };

  programs.dank-material-shell.enable = true;
  fonts.packages = [ pkgs.noto-fonts-color-emoji ];

  # DMS reads the laptop battery percentage and charging state through UPower.
  services.upower.enable = true;

  # Seed writable preferences once. Rebuilds preserve changes made in DMS.
  systemd.tmpfiles.rules = let
    home = config.users.users.${primaryUser.name}.home;
    initialSettings = ../../config/dms/settings.json;
    fragments = [ "colors" "outputs" "layout" "animations" "cursor" "input" "binds-user" "windowrules" ];
  in [
    "d ${home}/.config/dms 0700 ${primaryUser.name} users -"
    "C ${home}/.config/dms/settings.json 0600 ${primaryUser.name} users - ${initialSettings}"
    "d ${home}/.config/hypr/dms 0755 ${primaryUser.name} users -"
    # DMS recognises binds.lua as the base for overrides in binds-user.lua.
    "L ${home}/.config/hypr/dms/binds.lua - - - - /etc/hypr/dms-binds.lua"
  ] ++ map (name: "f ${home}/.config/hypr/dms/${name}.lua 0644 ${primaryUser.name} users -") fragments;

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    (callPackage ../../packages/hypremoji.nix { })
    jellyfin-desktop
    xdg-utils
  ];

  environment.etc."hypr/dms-binds.lua".source = ./dms-binds.lua;
  environment.etc."hypr/host.lua".text = builtins.readFile ./hyprland.lua;
}
