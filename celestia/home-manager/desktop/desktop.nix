{ pkgs, ... }:
{
  imports = [
    ./hyprland.nix
    ./walker.nix
    ./waybar.nix
    ./gtk.nix
    ./qt.nix
    ./kitty.nix
    ./pwvucontrol.nix
    ./wallpaper.nix
    ./krita.nix
  ];


  home.packages = with pkgs; [
    hyprshot
    satty
    wl-clipboard
  ];
}
