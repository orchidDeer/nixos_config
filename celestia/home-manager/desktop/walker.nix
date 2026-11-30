let
  cottage = import ./cottage-palette.nix;
in
{
  programs.walker = {
    enable = true;
    runAsService = true;

    config = {
      search.placeholder = "Launch Application...";
      theme = "cottage";
    };

    # Based on walker's default theme (resources/themes/default/style.css),
    # recolored with the cottage palette. Layouts fall back to the default.
    themes.cottage.style = ''
      @define-color window_bg_color ${cottage.cream};
      @define-color accent_bg_color ${cottage.sage};
      @define-color theme_fg_color ${cottage.bark};
      @define-color error_bg_color ${cottage.rust};
      @define-color error_fg_color ${cottage.cream};

      * {
        all: unset;
      }

      popover {
        background: ${cottage.creamLight};
        border: 1px solid ${cottage.tan};
        border-radius: 18px;
        padding: 10px;
      }

      .normal-icons {
        -gtk-icon-size: 16px;
      }

      .large-icons {
        -gtk-icon-size: 32px;
      }

      scrollbar {
        opacity: 0;
      }

      .box-wrapper {
        box-shadow:
          0 19px 38px rgba(79, 70, 54, 0.15),
          0 15px 12px rgba(79, 70, 54, 0.08);
        background: @window_bg_color;
        padding: 20px;
        border-radius: 24px;
        border: 2px solid @accent_bg_color;
      }

      .preview-box,
      .elephant-hint,
      .placeholder {
        color: @theme_fg_color;
      }

      .search-container {
        border-radius: 12px;
      }

      .input placeholder {
        opacity: 0.5;
      }

      .input selection {
        background: ${cottage.tan};
      }

      .input {
        caret-color: ${cottage.sageDark};
        background: ${cottage.card};
        border: 1px solid ${cottage.tan};
        border-radius: 12px;
        padding: 10px;
        color: @theme_fg_color;
        font-family: "Lora", Georgia, serif;
      }

      .list {
        color: @theme_fg_color;
      }

      .item-box {
        border-radius: 10px;
        padding: 10px;
      }

      .item-quick-activation {
        background: alpha(@accent_bg_color, 0.25);
        border-radius: 5px;
        padding: 10px;
      }

      child:selected .item-box,
      row:selected .item-box {
        background: alpha(@accent_bg_color, 0.3);
      }

      .item-subtext {
        font-size: 12px;
        color: ${cottage.olive};
        opacity: 0.75;
      }

      .providerlist .item-subtext {
        font-size: unset;
        opacity: 0.75;
      }

      .item-image-text {
        font-size: 28px;
      }

      .preview {
        border: 1px solid alpha(@accent_bg_color, 0.4);
        border-radius: 10px;
        color: @theme_fg_color;
      }

      .calc .item-text {
        font-size: 24px;
      }

      .symbols .item-image {
        font-size: 24px;
      }

      .todo.done .item-text-box {
        opacity: 0.25;
      }

      .todo.urgent {
        font-size: 24px;
      }

      .todo.active {
        font-weight: bold;
      }

      .bluetooth.disconnected {
        opacity: 0.5;
      }

      .preview .large-icons {
        -gtk-icon-size: 64px;
      }

      .keybinds {
        padding-top: 10px;
        border-top: 1px solid ${cottage.tan};
        font-size: 12px;
        color: ${cottage.olive};
      }

      .keybind-button {
        opacity: 0.5;
      }

      .keybind-button:hover {
        opacity: 0.75;
      }

      .keybind-bind {
        text-transform: lowercase;
        opacity: 0.35;
      }

      .keybind-label {
        padding: 2px 4px;
        border-radius: 4px;
        border: 1px solid @theme_fg_color;
      }

      .error {
        padding: 10px;
        background: @error_bg_color;
        color: @error_fg_color;
      }

      :not(.calc).current {
        font-style: italic;
      }

      .preview-content.archlinuxpkgs,
      .preview-content.dnfpackages,
      .preview-content.aptpackages {
        font-family: monospace;
      }
    '';
  };
}
