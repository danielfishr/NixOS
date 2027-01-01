{ pkgs, primaryUser, ... }:

{
  users.users.${primaryUser.name} = {
    isNormalUser = true;
    description = primaryUser.name;
    extraGroups = [ "networkmanager" "video" "wheel" ];
    shell = pkgs.zsh;
  };
}
