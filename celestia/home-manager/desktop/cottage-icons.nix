# "Cottage" icon theme: every Papirus app icon redrawn Android-"themed icon"
# style. Each app gets a rounded tile in one autumn tone, with its icon
# recolored dark tone -> cream on top (done on the SVGs by cottage-icons.py,
# so they stay sharp at every size). The tone comes from the icon's original
# color, or from `apps` below. Folders, file types etc. are inherited from
# Papirus-Light.
{
  runCommand,
  python3,
  papirus,
}:
let
  cottage = import ./cottage-palette.nix;

  # ink = icon color (dark), tile = tile background (light)
  tones = {
    moss = { ink = cottage.forest; tile = cottage.mint; };
    ochre = { ink = cottage.goldDark; tile = cottage.amber; };
    pumpkin = { ink = cottage.terracotta; tile = cottage.apricot; };
    maple = { ink = cottage.maple; tile = cottage.rust; };
    berry = { ink = cottage.burgundy; tile = "#e6b8c0"; };
    bark = { ink = cottage.brown; tile = cottage.latte; };
  };

  # Tone overrides for my apps (Icon= names from their .desktop files).
  # Every other app gets a tone picked from its icon's own color.
  apps = {
    "blueman" = "maple";
    "btop" = "berry";
    "chromium" = "ochre";
    "com.nextcloud.desktopclient.nextcloud" = "moss";
    "com.saivert.pwvucontrol" = "pumpkin";
    "darktable" = "bark";
    "godot" = "moss";
    "joplin" = "ochre";
    "kitty" = "bark";
    "krita" = "berry";
    "legcord" = "berry";
    "libresprite" = "maple";
    "librewolf" = "pumpkin";
    "moonlight" = "ochre";
    "nwg-look" = "moss";
    "obsidian" = "berry";
    "org.freecad.FreeCAD" = "maple";
    "org.gnome.Nautilus" = "bark";
    "org.inkscape.Inkscape" = "bark";
    "org.jellyfin.JellyfinDesktop" = "berry";
    "org.prismlauncher.PrismLauncher" = "moss";
    "org.wireshark.Wireshark" = "ochre";
    "PrusaSlicer" = "pumpkin";
    "rapidraw" = "maple";
    "signal-desktop" = "ochre";
    "steam" = "bark";
    "thunderbird" = "pumpkin";
    "zed" = "moss";
  };

  config = builtins.toFile "cottage-icons.json" (
    builtins.toJSON {
      inherit tones;
      overrides = apps;
      cream = cottage.creamLight;
    }
  );
in
runCommand "cottage-icon-theme" { nativeBuildInputs = [ python3 ]; } ''
  theme=$out/share/icons/Cottage
  python3 ${./cottage-icons.py} \
    ${papirus}/share/icons/Papirus/64x64/apps $theme/scalable/apps ${config}

  cat > $theme/index.theme <<EOF
  [Icon Theme]
  Name=Cottage
  Comment=Papirus with Android-style themed app icons in the cottage palette
  Inherits=Papirus-Light,breeze,hicolor
  Directories=scalable/apps

  [scalable/apps]
  Size=64
  MinSize=8
  MaxSize=512
  Context=Applications
  Type=Scalable
  EOF
''
