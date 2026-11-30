# Cottage palette: a forest in autumn. Sunlit cream, moss and leaf greens,
# bark browns, and autumn leaves (maple, pumpkin, ochre, burgundy) as accents.
# Shared by GTK3/GTK4, Qt (via GTK), kitty, Zed, Waybar, Walker and the shell
# prompt. Text colors pass WCAG 4.5:1 on cream.
# Usage: `cottage = import ./cottage-palette.nix;` then `cottage.sage` etc.
rec {
  # sunlit creams
  cream = "#f8efd9"; # window background
  creamLight = "#fdf7e9"; # content areas (file grid, editor, text views)
  card = "#f1e6cc"; # input fields, cards
  tan = "#d8c39c"; # borders

  # moss: surfaces lean green
  mossTint = "#eef0da"; # sidebars, side panels
  barTint = "#e7ebd0"; # header, title and tab bars
  sage = "#a7c17f"; # accent / selection
  sageDark = "#456b1f"; # moss green: accent text, strings
  forest = "#36611f"; # deep leaf green: types, links, commands
  mint = "#d3e6bd"; # soft green highlight
  selection = "#cfe0b4"; # light sage, selected text

  # bark and earth
  bark = "#3b3326"; # main text
  olive = "#4a5035"; # secondary text
  deepOlive = "#2f3524"; # text on light accent backgrounds
  brown = "#74471f"; # bark brown: properties, paths
  latte = "#e8d5b5"; # milky brown

  # autumn leaves (dark = text, light = backgrounds)
  maple = "#9b3a22"; # red leaf: keywords, errors
  burgundy = "#803346"; # dark red leaf: tags, special
  terracotta = "#944a14"; # pumpkin: numbers, constants
  goldDark = "#7a5a12"; # ochre: functions, warnings
  amber = "#e9c880"; # golden leaf, light
  apricot = "#eebe8c"; # pumpkin, light

  # states (light backgrounds + dark text versions)
  rust = "#e8a98a"; # errors, destructive
  rustDark = maple;
  gold = "#ecd29a"; # warnings
  leaf = "#c0d4a6"; # success

  # terminal colors (kitty + Zed's terminal), all >= 4.5:1 on cream.
  # Blue/cyan are a green and a brown on purpose (forest look).
  # "white" (tan/creamLight) is only for text on colored backgrounds.
  ansi = {
    black = bark;
    red = maple;
    green = sageDark;
    yellow = goldDark;
    blue = forest;
    magenta = burgundy;
    cyan = brown;
    white = tan;
    brightBlack = "#71675a";
    brightRed = "#a8462c";
    brightGreen = "#55763a";
    brightYellow = "#8a6a1a";
    brightBlue = "#4a7330";
    brightMagenta = "#8f3f52";
    brightCyan = "#8a6040";
    brightWhite = creamLight;
  };

  # bark at low opacity, for shadows/hover tints
  shade = "rgba(59, 51, 38, 0.07)";
  shadeStrong = "rgba(59, 51, 38, 0.12)";

  # libadwaita / adw-gtk3 named colors -> value. Used as CSS variables
  # (--window-bg-color) for libadwaita and @define-color for GTK3 + plain GTK4.
  adwColors = {
    window_bg_color = cream;
    window_fg_color = bark;
    view_bg_color = creamLight;
    view_fg_color = bark;

    headerbar_bg_color = barTint;
    headerbar_fg_color = olive;
    headerbar_backdrop_color = mossTint;
    headerbar_border_color = tan;
    headerbar_shade_color = shade;
    headerbar_darker_shade_color = shadeStrong;

    sidebar_bg_color = mossTint;
    sidebar_fg_color = olive;
    sidebar_backdrop_color = "#f2f2e1";
    sidebar_border_color = tan;
    sidebar_shade_color = shade;
    secondary_sidebar_bg_color = "#f2f2e1";
    secondary_sidebar_fg_color = olive;
    secondary_sidebar_backdrop_color = "#f5f3e4";
    secondary_sidebar_border_color = tan;
    secondary_sidebar_shade_color = shade;

    card_bg_color = creamLight;
    card_fg_color = bark;
    card_shade_color = shade;
    dialog_bg_color = cream;
    dialog_fg_color = bark;
    popover_bg_color = creamLight;
    popover_fg_color = bark;
    popover_shade_color = shadeStrong;
    thumbnail_bg_color = creamLight;
    thumbnail_fg_color = bark;
    shade_color = shade;
    scrollbar_outline_color = "rgba(253, 247, 233, 0.6)";

    # light accent backgrounds get dark text
    accent_bg_color = sage;
    accent_fg_color = deepOlive;
    accent_color = sageDark;
    destructive_bg_color = rust;
    destructive_fg_color = "#4a2418";
    destructive_color = maple;
    success_bg_color = leaf;
    success_fg_color = deepOlive;
    success_color = sageDark;
    warning_bg_color = gold;
    warning_fg_color = "#4a3a14";
    warning_color = goldDark;
    error_bg_color = rust;
    error_fg_color = "#4a2418";
    error_color = maple;
  };
}
