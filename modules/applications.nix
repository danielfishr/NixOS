{ browserPackages, pkgs, ... }:

let
  filesApp = pkgs.writeShellApplication {
    name = "files-app";
    runtimeInputs = [ pkgs.nautilus ];
    text = ''
      exec nautilus --new-window "$@"
    '';
  };
in
{
  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    _1password-cli
    _1password-gui
    bibata-cursors
    btop
    brightnessctl
    fzf
    fuzzel
    grim
    filesApp
    kdePackages.filelight
    kitty
    libreoffice-qt
    mpv
    nautilus
    playerctl
    procps
    pwvucontrol
    ripgrep
    slurp
    tree
    wdisplays
    wl-clipboard
    yazi
  ] ++ [
    browserPackages.chromium
    browserPackages.librewolf
  ];
}
