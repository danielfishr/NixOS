{ dms, immichPackage, immichRedisPackage, lib, pkgs, ... }:

{
  imports = [
    dms.nixosModules.default
    ../../modules/common.nix
    ../../modules/spelling.nix
    ./hardware-configuration.nix
    ./laptop.nix
  ];

  networking.hostName = "g14";
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 3000 ];

  # Update the CLI independently of the desktop and system pins.
  nixpkgs.overlays = [
    (final: _: { codex = final.callPackage ../../packages/codex-cli.nix { }; })
  ];

  virtualisation.docker.enable = true;
  users.users.dan.extraGroups = [ "docker" ];

  # iwmenu talks to iwd; NetworkManager still manages IP addresses and DNS.
  networking.networkmanager = {
    wifi.backend = "iwd";
    settings.device."wifi.iwd.autoconnect" = true;
  };

  programs = {
    dank-material-shell.enable = true;
    steam = {
      # Install Steam and its NixOS integration only on the gaming laptop.
      enable = true;
      # Provide TrueType font fallbacks inside Steam's runtime.
      fontPackages = with pkgs; [ liberation_ttf corefonts noto-fonts ];
      # Add a Gamescope session for games that benefit from a nested compositor.
      gamescopeSession.enable = true;
    };
    # Let games request temporary CPU scheduler and power-management tuning.
    gamemode.enable = true;
  };

  hardware = {
    # Add Steam controller and common gaming-device udev rules.
    steam-hardware.enable = true;
    # Improve Xbox One and Series controller support over Bluetooth.
    xpadneo.enable = true;
    # Support Xbox One and Series controllers via the Microsoft USB wireless adapter.
    xone.enable = true;
    # Enable Bluetooth for wireless controllers such as Xbox and 8BitDo pads.
    bluetooth.enable = true;
    # Power Bluetooth on at boot so controllers can reconnect without extra setup.
    bluetooth.powerOnBoot = true;
  };

  fonts.packages = [ pkgs.noto-fonts-color-emoji ];

  services = {
    # DMS reads the laptop battery percentage and charging state through UPower.
    upower.enable = true;

    tailscale = {
      enable = true;
      extraSetFlags = [ "--operator=dan" "--ssh" ];
    };

    # Provide a graphical Bluetooth pairing tool for controllers.
    blueman.enable = true;

    # The socket starts at boot and launches Cockpit when the page is opened.
    cockpit = {
      enable = true;
      openFirewall = false;
      allowed-origins = [ "http://localhost:9090" ];
    };

    immich = {
      enable = true;
      package = immichPackage;
      host = "0.0.0.0";
      openFirewall = true;
    };

    # Preserve compatibility with the Redis data written by the 26.11 generation.
    redis.package = immichRedisPackage;
  };

  # Restrict the administration page to the local machine.
  # The empty entry clears the package unit's inherited wildcard listener.
  systemd.sockets.cockpit.listenStreams = lib.mkForce [ "" "127.0.0.1:9090" "[::1]:9090" ];

  # Seed writable preferences once. Rebuilds preserve changes made in DMS.
  systemd.tmpfiles.rules = let
    initialSettings = pkgs.writeText "dms-settings.json" (builtins.toJSON {
      configVersion = 52;
      barConfigs = [{
        id = "default";
        name = "Main Bar";
        enabled = true;
        visible = true;
        position = 0;
        screenPreferences = [ "all" ];
        leftWidgets = [ "launcherButton" "focusedWindow" ];
        centerWidgets = [ ];
        rightWidgets = [ "systemTray" "battery" "controlCenterButton" "notificationButton" "clock" ];
      }];
      dockConfigs = [{
        id = "dock";
        name = "Dock";
        enabled = true;
        position = 1;
        mode = "compact";
        autoHide = true;
        magnification = true;
        groupByApp = true;
      }];
    });
    fragments = [ "colors" "outputs" "layout" "animations" "cursor" "input" "binds-user" "windowrules" ];
  in [
    "d /home/dan/.config/dms 0700 dan users -"
    "C /home/dan/.config/dms/settings.json 0600 dan users - ${initialSettings}"
    "d /home/dan/.config/hypr/dms 0755 dan users -"
    # DMS recognises binds.lua as the base for overrides in binds-user.lua.
    "L /home/dan/.config/hypr/dms/binds.lua - - - - /etc/hypr/dms-binds.lua"

    # ChatGPT on iOS probes SSH hosts with PATH=/usr/bin:/bin and uname -s.
    "L /usr/bin/uname - - - - ${pkgs.coreutils}/bin/uname"

    # Retire the previously generated home-directory controls; use Cockpit instead.
    "r /home/dan/immich-start.sh - - - -"
    "r /home/dan/immich-stop.sh - - - -"
  ] ++ map (name: "f /home/dan/.config/hypr/dms/${name}.lua 0644 dan users -") fragments;

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    gh
    iwmenu
    (callPackage ../../packages/hypremoji.nix { })
    jellyfin-desktop
    xdg-utils
    (makeDesktopItem {
      name = "iwmenu";
      desktopName = "Wi-Fi Networks";
      comment = "Manage Wi-Fi networks with iwmenu and Fuzzel";
      exec = "${iwmenu}/bin/iwmenu --launcher fuzzel";
      icon = "network-wireless";
      terminal = false;
      categories = [ "Network" "Settings" ];
    })
  ];

  # Caps Lock is Escape when tapped and Control when used with another key.
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        main.capslock = "overload(control, esc)";
        # Both physical Control and held Caps Lock activate this layer.
        control.m = "enter";
      };
    };
  };

  environment.etc."hypr/dms-binds.lua".source = ./dms-binds.lua;
  environment.etc."hypr/host.lua".text = builtins.readFile ./hyprland.lua;
}
