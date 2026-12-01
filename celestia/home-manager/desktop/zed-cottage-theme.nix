# "Cottage Light" theme for Zed (autumn forest), built from
# cottage-palette.nix so the editor matches the rest of the desktop.
# Syntax colors are saturated autumn tones that pass WCAG 4.5:1 even on the
# blurred background; line numbers are intentionally quieter.
let
  c = import ./cottage-palette.nix;

  # warm, slightly green surfaces (shared with GTK), so the teal sky of the
  # blurred wallpaper reads warm instead of cold
  base = c.cream; # window base
  panelTint = c.mossTint; # agent chat, project panel
  barTint = c.barTint; # title, status and tab bars

  # extra shades only the editor needs
  activeLine = "#f6edde";
  hover = "#efe3cc";
  borderSoft = "#ebdfc9";
  comment = "#6c6250";
  lineNumber = "#958a75";
  placeholder = "#8a7f6c";
  disabled = "#a89c86";

  # "#rrggbb" + alpha hex, e.g. (alpha c.sage "55")
  alpha = color: a: color + a;
in
{
  "$schema" = "https://zed.dev/schema/themes/v0.2.0.json";
  name = "Cottage";
  author = "juna";
  themes = [
    {
      name = "Cottage Light";
      appearance = "light";
      style = {
        # surfaces
        # Blurred and see-through like Everforest Blurred: Hyprland blurs the
        # wallpaper behind. Zed stacks layers (editor/panel on top of
        # `background`), so opacity is split between them: 50% background +
        # 40% editor/panel = ~70% combined. Hyprland's blur is brightened to keep
        # text readable; over the darkest wallpaper part syntax drops to ~3.5:1.
        "background.appearance" = "blurred";
        background = alpha base "80";
        "surface.background" = alpha c.card "E6";
        "elevated_surface.background" = c.creamLight;
        "panel.background" = alpha panelTint "66"; # agent chat, project panel
        "editor.background" = alpha c.creamLight "66";
        "editor.gutter.background" = alpha c.creamLight "66"; # same as the text area
        "editor.subheader.background" = c.card;
        "editor.active_line.background" = alpha activeLine "B3";
        "editor.highlighted_line.background" = alpha activeLine "B3";
        "title_bar.background" = alpha barTint "99";
        "toolbar.background" = "#00000000";
        "status_bar.background" = alpha barTint "99";
        "tab_bar.background" = alpha barTint "80";
        "tab.active_background" = alpha c.creamLight "99";
        "tab.inactive_background" = "#00000000";
        "terminal.background" = "#00000000"; # shows the blurred panel behind
        "drop_target.background" = alpha c.sage "40";

        # keys that would otherwise fall back to Zed's default (blue) colors
        accents = [
          c.sageDark
          c.goldDark
          c.brown
          c.forest
          c.terracotta
          c.maple
        ];
        "editor.indent_guide" = borderSoft;
        "editor.indent_guide_active" = c.tan;
        "panel.indent_guide" = borderSoft;
        "panel.indent_guide_active" = c.tan;
        "panel.indent_guide_hover" = c.tan;
        "pane_group.border" = c.tan;
        "search.active_match_background" = alpha c.gold "CC";
        "editor.document_highlight.bracket_background" = alpha c.sage "55";
        "scrollbar.thumb.active_background" = alpha c.bark "55";
        "version_control.added" = c.ansi.brightGreen;
        "version_control.modified" = c.goldDark;
        "version_control.deleted" = c.ansi.red;
        "version_control.renamed" = c.forest;
        "version_control.conflict" = c.burgundy;
        "version_control.ignored" = disabled;

        # borders
        border = c.tan;
        "border.variant" = borderSoft;
        "border.focused" = c.sage;
        "border.selected" = c.sage;
        "border.transparent" = "#00000000";
        "border.disabled" = borderSoft;
        "pane.focused_border" = c.sage;
        "panel.focused_border" = c.sage;

        # interactive elements
        "element.background" = c.card;
        "element.hover" = hover;
        "element.active" = alpha c.sage "66";
        "element.selected" = alpha c.sage "55";
        "element.disabled" = c.card;
        "ghost_element.background" = "#00000000";
        "ghost_element.hover" = hover;
        "ghost_element.active" = alpha c.sage "66";
        "ghost_element.selected" = alpha c.sage "55";
        "ghost_element.disabled" = "#00000000";

        # text and icons
        text = c.bark;
        "text.muted" = c.olive;
        "text.placeholder" = placeholder;
        "text.disabled" = disabled;
        "text.accent" = c.sageDark;
        "link_text.hover" = c.sageDark;
        # icons pop in forest colors: file-tree icons (muted) moss green,
        # other interface icons bark brown, active ones leaf green
        icon = c.brown;
        "icon.muted" = c.sageDark;
        "icon.disabled" = disabled;
        "icon.placeholder" = placeholder;
        "icon.accent" = c.forest;

        # editor details
        "editor.foreground" = c.bark;
        "editor.line_number" = lineNumber;
        "editor.active_line_number" = c.bark;
        "editor.invisible" = disabled;
        "editor.wrap_guide" = borderSoft;
        "editor.active_wrap_guide" = c.tan;
        "editor.document_highlight.read_background" = alpha c.mint "99";
        "editor.document_highlight.write_background" = alpha c.latte "CC";
        "search.match_background" = alpha c.gold "99";
        "scrollbar.thumb.background" = alpha c.bark "26";
        "scrollbar.thumb.hover_background" = alpha c.bark "40";
        "scrollbar.thumb.border" = "#00000000";
        "scrollbar.track.background" = "#00000000";
        "scrollbar.track.border" = "#00000000";

        # status colors (diagnostics, git)
        error = c.ansi.red;
        "error.background" = alpha c.rust "33";
        "error.border" = c.rust;
        warning = c.goldDark;
        "warning.background" = alpha c.gold "40";
        "warning.border" = c.gold;
        info = c.forest;
        "info.background" = alpha c.mint "66";
        "info.border" = c.sage;
        success = c.sageDark;
        "success.background" = alpha c.sage "33";
        "success.border" = c.sage;
        hint = c.olive;
        "hint.background" = alpha c.sage "26";
        "hint.border" = c.tan;
        created = c.ansi.brightGreen;
        "created.background" = alpha c.sage "33";
        "created.border" = c.sage;
        modified = c.goldDark;
        "modified.background" = alpha c.gold "33";
        "modified.border" = c.gold;
        deleted = c.ansi.red;
        "deleted.background" = alpha c.rust "33";
        "deleted.border" = c.rust;
        renamed = c.forest;
        "renamed.background" = alpha c.mint "66";
        "renamed.border" = c.sage;
        conflict = c.ansi.magenta;
        "conflict.background" = alpha c.latte "99";
        "conflict.border" = c.tan;
        ignored = disabled;
        "ignored.background" = "#00000000";
        "ignored.border" = borderSoft;
        hidden = disabled;
        "hidden.background" = "#00000000";
        "hidden.border" = borderSoft;
        predictive = placeholder;
        "predictive.background" = "#00000000";
        "predictive.border" = borderSoft;
        unreachable = disabled;
        "unreachable.background" = "#00000000";
        "unreachable.border" = borderSoft;

        # terminal (same colors as kitty)
        "terminal.foreground" = c.bark;
        "terminal.bright_foreground" = c.bark;
        "terminal.dim_foreground" = c.olive;
        "terminal.ansi.black" = c.ansi.black;
        "terminal.ansi.red" = c.ansi.red;
        "terminal.ansi.green" = c.ansi.green;
        "terminal.ansi.yellow" = c.ansi.yellow;
        "terminal.ansi.blue" = c.ansi.blue;
        "terminal.ansi.magenta" = c.ansi.magenta;
        "terminal.ansi.cyan" = c.ansi.cyan;
        "terminal.ansi.white" = c.ansi.white;
        "terminal.ansi.bright_black" = c.ansi.brightBlack;
        "terminal.ansi.bright_red" = c.ansi.brightRed;
        "terminal.ansi.bright_green" = c.ansi.brightGreen;
        "terminal.ansi.bright_yellow" = c.ansi.brightYellow;
        "terminal.ansi.bright_blue" = c.ansi.brightBlue;
        "terminal.ansi.bright_magenta" = c.ansi.brightMagenta;
        "terminal.ansi.bright_cyan" = c.ansi.brightCyan;
        "terminal.ansi.bright_white" = c.ansi.brightWhite;
        "terminal.ansi.dim_black" = c.ansi.brightBlack;
        "terminal.ansi.dim_red" = c.ansi.red;
        "terminal.ansi.dim_green" = c.ansi.green;
        "terminal.ansi.dim_yellow" = c.ansi.yellow;
        "terminal.ansi.dim_blue" = c.ansi.blue;
        "terminal.ansi.dim_magenta" = c.ansi.magenta;
        "terminal.ansi.dim_cyan" = c.ansi.cyan;
        "terminal.ansi.dim_white" = c.tan;

        # cursor + selection: sage cursor, light sage selection (like kitty)
        players = [
          {
            cursor = c.sageDark;
            background = c.sageDark;
            selection = alpha c.selection "CC";
          }
          {
            cursor = c.forest;
            background = c.forest;
            selection = alpha c.mint "AA";
          }
          {
            cursor = c.ansi.magenta;
            background = c.ansi.magenta;
            selection = alpha c.latte "CC";
          }
        ];

        syntax = {
          comment = {
            color = comment;
            font_style = "italic";
          };
          "comment.doc" = {
            color = comment;
            font_style = "italic";
          };
          # autumn forest: maple keywords (bold), moss strings, ochre functions,
          # leaf-green types (semibold), pumpkin numbers, bark-brown properties,
          # burgundy for tags and special things
          keyword = {
            color = c.maple;
            font_weight = 700;
          };
          string = {
            color = c.sageDark;
          };
          "string.escape" = {
            color = c.terracotta;
          };
          "string.special" = {
            color = c.burgundy;
          };
          "string.regex" = {
            color = c.burgundy;
          };
          function = {
            color = c.goldDark;
          };
          type = {
            color = c.forest;
            font_weight = 600;
          };
          constructor = {
            color = c.forest;
            font_weight = 600;
          };
          "constant.builtin" = {
            color = c.terracotta;
            font_weight = 600;
          };
          constant = {
            color = c.terracotta;
          };
          number = {
            color = c.terracotta;
          };
          boolean = {
            color = c.terracotta;
          };
          property = {
            color = c.brown;
          };
          attribute = {
            color = c.brown;
          };
          tag = {
            color = c.burgundy;
          };
          label = {
            color = c.forest;
          };
          operator = {
            color = c.olive;
          };
          punctuation = {
            color = c.ansi.brightBlack;
          };
          variable = {
            color = c.bark;
          };
          "variable.special" = {
            color = c.burgundy;
          };
          title = {
            color = c.bark;
            font_weight = 700;
          };
          emphasis = {
            font_style = "italic";
          };
          "emphasis.strong" = {
            font_weight = 700;
          };
          link_text = {
            color = c.forest;
          };
          link_uri = {
            color = c.forest;
          };
        };
      };
    }
  ];
}
