# Krita for digital painting with the XP-Pen Artist Pro 16 (Gen2).
#
# Theme: a "Cottage" KDE color scheme generated from cottage-palette.nix,
# installed where Krita looks for user schemes.
#
# Settings: kritarc is rewritten by Krita on every exit, so it can't be a
# read-only home-manager symlink. Instead the keys below are written into it
# with kwriteconfig6 on activation; everything else in the file is untouched.
#   - `enforced` keys are reset on every rebuild (change them here, not in Krita)
#   - `seeded` keys are only written if missing, so tuning them in Krita sticks
{
  pkgs,
  lib,
  ...
}:
let
  cottage = import ./cottage-palette.nix;

  # "#rrggbb" -> "r,g,b" (KConfig color format)
  rgb =
    hex:
    let
      h = lib.removePrefix "#" hex;
      byte = i: toString (lib.fromHexString (builtins.substring i 2 h));
    in
    "${byte 0},${byte 2},${byte 4}";

  # foreground roles shared by every color group
  fg = {
    ForegroundNormal = cottage.bark;
    ForegroundInactive = cottage.olive;
    ForegroundActive = cottage.forest;
    ForegroundLink = cottage.forest;
    ForegroundVisited = cottage.brown;
    ForegroundNegative = cottage.maple;
    ForegroundNeutral = cottage.goldDark;
    ForegroundPositive = cottage.sageDark;
    DecorationFocus = cottage.sageDark;
    DecorationHover = cottage.sage;
  };

  group =
    bg: alt: extra:
    lib.mapAttrs (_: rgb) (
      fg
      // {
        BackgroundNormal = bg;
        BackgroundAlternate = alt;
      }
      // extra
    );

  scheme = {
    "ColorEffects:Disabled" = {
      Color = rgb cottage.tan;
      ColorAmount = 0.2;
      ColorEffect = 2;
      ContrastAmount = 0.5;
      ContrastEffect = 1;
      IntensityAmount = 0.1;
      IntensityEffect = 0;
    };
    "ColorEffects:Inactive" = {
      Enable = false;
      ChangeSelectionColor = false;
    };

    # dockers, toolbars, menus
    "Colors:Window" = group cottage.cream cottage.card { };
    # lists, layer stack, text inputs
    "Colors:View" = group cottage.creamLight cottage.cream { };
    "Colors:Button" = group cottage.card cottage.latte { };
    "Colors:Header" = group cottage.barTint cottage.mossTint { ForegroundNormal = cottage.olive; };
    "Colors:Tooltip" = group cottage.creamLight cottage.card { };
    # light sage selection with dark text, like the GTK theme
    "Colors:Selection" = group cottage.sage cottage.selection {
      ForegroundNormal = cottage.deepOlive;
      ForegroundActive = cottage.deepOlive;
      ForegroundInactive = cottage.olive;
      ForegroundLink = cottage.deepOlive;
      DecorationFocus = cottage.forest;
      DecorationHover = cottage.forest;
    };
    # dark surfaces (OSD / canvas popups)
    "Colors:Complementary" = group cottage.bark cottage.deepOlive {
      ForegroundNormal = cottage.cream;
      ForegroundInactive = cottage.tan;
      ForegroundActive = cottage.amber;
      ForegroundLink = cottage.leaf;
      DecorationFocus = cottage.sage;
      DecorationHover = cottage.sage;
    };

    General = {
      Name = "Cottage";
      ColorScheme = "Cottage";
      shadeSortColumn = true;
    };
    KDE.contrast = 2;
    WM = {
      activeBackground = rgb cottage.barTint;
      activeForeground = rgb cottage.olive;
      activeBlend = rgb cottage.olive;
      inactiveBackground = rgb cottage.mossTint;
      inactiveForeground = rgb cottage.olive;
      inactiveBlend = rgb cottage.olive;
    };
  };

  # [group] -> key -> value, "<default>" is the top-level (unnamed) group
  enforced = {
    theme.Theme = "Cottage";
    "<default>" = {
      widgetStyle = "Fusion";
      HideSplashAfterStartup = "true";

      # smooth canvas when zoomed out / rotated
      OpenGLFilterMode = "3"; # high quality scaling
      levelOfDetailEnabled = "true"; # instant preview: big brushes stay fluid

      # cursor: small dot + live brush outline, also while painting
      cursorStyleDef = "3"; # small circle
      newOutlineStyle = "2"; # preview outline
      ShowOutlineWhilePainting = "true";

      # eraser (pen end or E) keeps its own size instead of the brush's
      useEraserBrushSize = "true";

      undoStackLimit = "200";
      AutoSaveInterval = "300"; # seconds
    };
  };

  seeded = {
    "<default>" = {
      # slightly softer than linear: light strokes are easier to control on
      # the XP-Pen. Tune in Settings > Configure Krita > Tablet settings.
      tabletPressureCurve = "0,0;0.3,0.45;1,1;";
    };
  };

  kwrite = "${pkgs.kdePackages.kconfig}/bin/kwriteconfig6";
  kread = "${pkgs.kdePackages.kconfig}/bin/kreadconfig6";
  rc = "$HOME/.config/kritarc";

  writeKeys =
    onlyIfMissing: groups:
    lib.concatStrings (
      lib.mapAttrsToList (
        grp: keys:
        lib.concatStrings (
          lib.mapAttrsToList (
            key: value:
            let
              args = "--file ${rc} --group ${lib.escapeShellArg grp} --key ${lib.escapeShellArg key}";
              set = "run ${kwrite} ${args} ${lib.escapeShellArg value}\n";
            in
            if onlyIfMissing then ''[ -n "$(${kread} ${args})" ] || ${set}'' else set
          ) keys
        )
      ) groups
    );
in
{
  home.packages = [ pkgs.krita ];

  xdg.dataFile."krita/color-schemes/Cottage.colors".text = lib.generators.toINI { } scheme;

  home.activation.kritaSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] (
    "mkdir -p $HOME/.config\n" + writeKeys false enforced + writeKeys true seeded
  );
}
