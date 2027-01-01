{ immichPackage, immichRedisPackage, lib, ... }:

{
  services = {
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
}
