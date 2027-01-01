{ config, dms, dms-greeter, options, pkgs, primaryUser, ... }:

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

  programs.dank-material-shell = {
    enable = true;
    package = options.programs.dank-material-shell.package.default.overrideAttrs (old: {
      postInstall = old.postInstall + ''
        # The spotlight IPC command can open either layout. Match Ctrl+J/K in both.
        for layout in LauncherContent SpotlightLauncherContent; do
          substituteInPlace "$out/share/quickshell/dms/Modals/DLauncherV2/$layout.qml" \
            --replace-fail 'controller.selectNextSection()' 'controller.selectNext()' \
            --replace-fail 'controller.selectPreviousSection()' 'controller.selectPrevious()'
        done

        # Reuse the overview's arrow navigation, including wraparound on this monitor.
        substituteInPlace "$out/share/quickshell/dms/Modules/WorkspaceOverlays/HyprlandOverview.qml" \
          --replace-fail 'if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {' \
            'const ctrl = event.modifiers === Qt.ControlModifier;
                                // Navigation already focused the workspace. Confirm by dismissing the overview.
                                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || (ctrl && event.key === Qt.Key_M)) {
                                    overviewScope.overviewOpen = false;
                                    event.accepted = true;
                                    return;
                                }
                                const previous = event.key === Qt.Key_Left || (ctrl && event.key === Qt.Key_P);
                                const next = event.key === Qt.Key_Right || (ctrl && event.key === Qt.Key_N);
                                if (previous || next) {' \
          --replace-fail 'if (event.key === Qt.Key_Left) {' 'if (previous) {'
      '';
    });
  };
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
