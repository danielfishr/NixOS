{ pkgs, ... }:

{
  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  services = {
    displayManager.gdm.enable = false;
    desktopManager.gnome.enable = false;

    xserver = {
      enable = true;
      xkb = {
        layout = "gb";
        variant = "";
      };
    };

    printing.enable = true;
    # Nautilus support for trash, removable drives and network locations.
    gvfs.enable = true;
    pulseaudio.enable = false;
    udev.packages = [ pkgs.brightnessctl ];

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  security.rtkit.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.etc."xdg/kitty/kitty.conf".text = ''
    font_family JetBrainsMono Nerd Font
    font_size 11.0
  '';
}
