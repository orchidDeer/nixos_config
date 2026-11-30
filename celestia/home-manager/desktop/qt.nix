{
  qt = {
    enable = true;
    # Read colors from the GTK3 theme (adw-gtk3 + cottage colors, see gtk.nix).
    platformTheme.name = "gtk3";
    # Fusion draws with that palette; adwaita-qt would use its own colors.
    style.name = "fusion";
  };
}
