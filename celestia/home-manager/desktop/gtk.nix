{ pkgs, lib, ... }:
let
  cottage = import ./cottage-palette.nix;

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
  ];

  dconf = {
    enable = true;

    settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-light";
        icon-theme = "Papirus-Light";
        cursor-theme = "Bibata-Modern-Classic";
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
      package = pkgs.papirus-icon-theme.override { color = "palebrown"; };
      name = "Papirus-Light";
    };

    font = {
      name = "Sans";
      size = 11;
    };

    # Cottage palette (see cottage-palette.nix). Only colors are overridden;
    # a full GTK theme's gtk-4.0 CSS breaks libadwaita apps like Nautilus.
    gtk3.extraCss = defineColors + "\n\n" + titleFont;
    gtk4.extraCss = ":root {\n" + cssVariables + "\n}\n\n" + defineColors + "\n\n" + titleFont;
  };
}
