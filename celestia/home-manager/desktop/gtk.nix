{ pkgs, lib, ... }:
let
  cottage = import ./cottage-palette.nix;

  # Papirus with pale-brown folders, plus "Cottage" on top: my app icons
  # recolored into the forest palette (see cottage-icons.nix)
  papirus = pkgs.papirus-icon-theme.override { color = "palebrown"; };
  cottageIcons = pkgs.callPackage ./cottage-icons.nix { inherit papirus; };

  defineColors = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: value: "@define-color ${name} ${value};") cottage.adwColors
  );

  # libadwaita (1.6+) reads its named colors as CSS variables
  cssVariables = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      name: value: "  --${lib.replaceStrings [ "_" ] [ "-" ] name}: ${value};"
    ) cottage.adwColors
  );

  # window titles in the login screen's serif
  titleFont = ''
    headerbar .title,
    windowtitle .title {
      font-family: "Lora", Georgia, serif;
      font-size: 1.1em;
      font-weight: 500;
    }

    /* a touch of color: selected sidebar rows (e.g. Nautilus places) in sage */
    .navigation-sidebar > row:selected,
    .navigation-sidebar > row:selected:hover {
      background-color: alpha(${cottage.sage}, 0.55);
      color: ${cottage.deepOlive};
    }
  '';
in
{
  home.packages = with pkgs; [
    gtk3
    gtk4

    # cottage fonts: Nunito (interface), Victor Mono Nerd Font (code, symbols)
    nunito
    nerd-fonts.victor-mono

    papirus # base icon theme that Cottage inherits from
  ];

  dconf = {
    enable = true;

    settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-light";
        icon-theme = "Cottage";
        cursor-theme = "Bibata-Modern-Classic";
        font-name = "Nunito 12";
        document-font-name = "Nunito 12";
        monospace-font-name = "VictorMono Nerd Font Medium 13";
        gtk-theme = "adw-gtk3";
      };
    };
  };

  home.pointerCursor = {
    gtk.enable = true;
    # x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 16;
  };

  gtk = {
    enable = true;

    # adw-gtk3 makes GTK3 apps look like libadwaita, so the cottage colors
    # below apply the same way to GTK3 and GTK4 apps.
    theme = {
      package = pkgs.adw-gtk3;
      name = "adw-gtk3";
    };

    iconTheme = {
      package = cottageIcons;
      name = "Cottage";
    };

    font = {
      package = pkgs.nunito;
      name = "Nunito";
      size = 12;
    };

    # Cottage palette (see cottage-palette.nix). Only colors are overridden;
    # a full GTK theme's gtk-4.0 CSS breaks libadwaita apps like Nautilus.
    gtk3.extraCss = defineColors + "\n\n" + titleFont;
    gtk4.extraCss = ":root {\n" + cssVariables + "\n}\n\n" + defineColors + "\n\n" + titleFont;
  };
}
