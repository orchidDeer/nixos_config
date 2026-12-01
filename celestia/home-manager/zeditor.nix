{ pkgs, lib, ... }:
{
  programs.zed-editor = {
    enable = true;
    mutableUserSettings = false;
    extensions = [
      "nix"
      "toml"
      "rust"
      "html"
      "qml"
      "svelte"
      "js"
      "ts"
      "material-icon-theme"
      "everforest-blurred"
      "git-firefly"
    ];

    extraPackages = with pkgs; [
      rustc
      cargo
      rust-analyzer
      rustfmt
      clippy
      claude-code
      qt6.qtdeclarative
    ];

    # custom theme built from the desktop's cottage palette
    themes.cottage = import ./desktop/zed-cottage-theme.nix;

    userSettings = {
      theme = {
        mode = "light";
        dark = "Everforest Blurred";
        light = "Cottage Light";
      };
      # Zed's own icons are drawn in the theme's warm text color; Material's
      # colorful icons (light-blue Nix snowflakes etc.) broke the cottage look
      icon_theme = "Zed (Default)";
      ui_font_family = "Nunito";
      ui_font_size = 17;
      buffer_font_family = "VictorMono Nerd Font";
      buffer_font_size = 16;
      buffer_font_weight = 500; # Medium: Victor Mono's Regular is thin
      terminal = {
        font_family = "VictorMono Nerd Font";
        font_size = 15;
        font_weight = 500;
      };

      agent_servers = {
        "Claude Code" = {
          type = "custom";
          command = lib.getExe pkgs.claude-agent-acp;
          args = [ ];
          env = { };
        };
      };

      languages = {
        Nix = {
          language_servers = [
            "nil"
            "!nixd"
          ];
          formatter = {
            external = {
              command = "nixfmt";
            };
          };
        };
      };

      load_direnv = "shell_hook";
      lsp = {
        rust-analyzer = {
          binary = {
            path_lookup = true;
            ignore_system_version = false;
          };
        };
      };

      theme_overrides = {
        "Everforest Blurred" = {
          "syntax" = {
            "comment" = {
              "color" = "#C3DECAFF";
            };
            "variable" = {
              "color" = "#FFEBFBFF";
            };
            "label" = {
              "color" = "#7A515100";
            };
            "tag" = {
              "color" = "#C9E5FFFF";
            };
          };
        };
      };
    };
  };
}
