{ pkgs, primaryUser, ... }:

{
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 3000 ];

  # iwmenu talks to iwd; NetworkManager still manages IP addresses and DNS.
  networking.networkmanager = {
    wifi.backend = "iwd";
    settings.device."wifi.iwd.autoconnect" = true;
  };

  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--operator=${primaryUser.name}" "--ssh" ];
  };

  systemd.tmpfiles.rules = [
    # ChatGPT on iOS probes SSH hosts with PATH=/usr/bin:/bin and uname -s.
    "L /usr/bin/uname - - - - ${pkgs.coreutils}/bin/uname"
  ];

  environment.systemPackages = with pkgs; [
    iwmenu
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
}
