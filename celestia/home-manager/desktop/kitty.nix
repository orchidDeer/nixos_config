let
  cottage = import ./cottage-palette.nix;
in
{
  # Light cottage terminal. ANSI colors are darkened so they stay readable
  # on cream; "white" (7/15) are light tones for text on colored backgrounds.
  programs.kitty = {
    enable = true;
    settings = {
      background = cottage.cream;
      foreground = cottage.bark;
      cursor = cottage.sageDark;
      cursor_text_color = cottage.cream;
      selection_background = cottage.selection;
      selection_foreground = cottage.bark;
      url_color = cottage.sageDark;

      active_border_color = cottage.sage;
      inactive_border_color = cottage.tan;
      active_tab_background = cottage.sage;
      active_tab_foreground = cottage.deepOlive;
      inactive_tab_background = cottage.card;
      inactive_tab_foreground = cottage.olive;
      tab_bar_background = cottage.card;

      # shared with Zed's terminal, see cottage-palette.nix
      color0 = cottage.ansi.black;
      color1 = cottage.ansi.red;
      color2 = cottage.ansi.green;
      color3 = cottage.ansi.yellow;
      color4 = cottage.ansi.blue;
      color5 = cottage.ansi.magenta;
      color6 = cottage.ansi.cyan;
      color7 = cottage.ansi.white;
      color8 = cottage.ansi.brightBlack;
      color9 = cottage.ansi.brightRed;
      color10 = cottage.ansi.brightGreen;
      color11 = cottage.ansi.brightYellow;
      color12 = cottage.ansi.brightBlue;
      color13 = cottage.ansi.brightMagenta;
      color14 = cottage.ansi.brightCyan;
      color15 = cottage.ansi.brightWhite;

      font_family = "VictorMono Nerd Font Medium";
      bold_font = "VictorMono Nerd Font Bold";
      italic_font = "VictorMono Nerd Font Medium Italic";
      bold_italic_font = "VictorMono Nerd Font Bold Italic";
      font_size = 13;

      window_padding_width = 8;

      # see-through; Hyprland blurs the wallpaper behind (see hyprland.nix)
      background_opacity = "0.7";
    };
  };
}
