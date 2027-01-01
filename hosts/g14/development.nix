{ pkgs, primaryUser, ... }:

{
  # Update the CLI independently of the desktop and system pins.
  nixpkgs.overlays = [
    (final: _: { codex = final.callPackage ../../packages/codex-cli.nix { }; })
  ];

  virtualisation.docker.enable = true;
  users.users.${primaryUser.name}.extraGroups = [ "docker" ];

  environment.systemPackages = [ pkgs.gh ];
}
