{ pkgs, lib, ... }:
let
  # Shared cottage palette, so the prompt matches kitty/Zed. Used on the
  # server too: its prompt is shown in the same cream terminal over SSH.
  cottage = import ./celestia/home-manager/desktop/cottage-palette.nix;
  # fish's set_color wants hex without the leading '#'
  c = name: lib.removePrefix "#" cottage.${name};
in
{
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting # Disable greeting

      # syntax highlighting in cottage colors (fish defaults are made for
      # dark terminals and are hard to read on cream)
      set -g fish_color_normal ${c "bark"}
      set -g fish_color_command ${c "forest"}
      set -g fish_color_keyword ${c "maple"}
      set -g fish_color_param ${c "bark"}
      set -g fish_color_option ${c "olive"}
      set -g fish_color_quote ${c "sageDark"}
      set -g fish_color_redirection ${c "brown"}
      set -g fish_color_end ${c "goldDark"}
      set -g fish_color_operator ${c "brown"}
      set -g fish_color_escape ${c "terracotta"}
      set -g fish_color_error ${c "maple"} --bold
      set -g fish_color_comment 6c6250 --italics
      set -g fish_color_autosuggestion 958a75
      set -g fish_color_valid_path --underline
      set -g fish_color_search_match --background=${c "selection"}
      set -g fish_color_selection --background=${c "selection"}
      set -g fish_pager_color_prefix ${c "forest"} --bold
      set -g fish_pager_color_completion ${c "bark"}
      set -g fish_pager_color_description ${c "olive"}
      set -g fish_pager_color_selected_background --background=${c "selection"}
    '';
    functions = {
      fish_prompt = ''
        set_color normal
        echo -n "[🪷 "
        set_color ${c "sageDark"}
        echo -n (date "+%H:%M:%S")
        set_color normal
        echo -n " <"
        set_color ${c "forest"}
        echo -n $USER
        set_color normal
        echo -n "@"
        set_color ${c "forest"}
        echo -n (string split -m1 "." -- (hostname))[1]
        set_color normal
        echo -n ">"
        set_color ${c "goldDark"}
        __fish_git_prompt " (%s)"
        set_color normal
        echo -n " "
        set_color --bold ${c "brown"}
        echo -n (prompt_pwd)
        set_color normal
        echo -n " 🪷]"
        echo
        echo -n " "
        set_color ${c "terracotta"}
        echo -n "🍂 ▶ "
        set_color normal
      '';
      fish_title = ''
        echo "🪷"
      '';
    };
  };
  programs.bash = {
    initExtra = ''
      if [[ $(${pkgs.procps}/bin/ps --no-header --pid=$PPID --format=comm) != "fish" && -z ''${BASH_EXECUTION_STRING} ]]
      then
        shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=""
        exec ${pkgs.fish}/bin/fish $LOGIN_OPTION
      fi
    '';
  };
}
