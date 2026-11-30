{ lib, ... }:
let
  # same cottage colors as the fish prompt (see fish.nix)
  cottage = import ./celestia/home-manager/desktop/cottage-palette.nix;

  # "#rrggbb" -> truecolor escape, wrapped in \[ \] so bash counts width right
  fg =
    name:
    let
      hex = lib.removePrefix "#" cottage.${name};
      ch = i: toString (lib.fromHexString (builtins.substring i 2 hex));
    in
    ''\[\e[38;2;${ch 0};${ch 2};${ch 4}m\]'';
  bold = ''\[\e[1m\]'';
  reset = ''\[\e[0m\]'';
in
{
  programs.bash = {
    enable = true;

    initExtra = ''
      export PS1='[🪷 ${fg "sageDark"}\t${reset} <${fg "forest"}\u${reset}@${fg "forest"}\h${reset}>${fg "goldDark"}$(__git_ps1 " (%s)")${reset} ${bold}${fg "brown"}\w${reset} 🪷] \n ${fg "terracotta"}🍂 ▶ \[\e]0;🪷\a\]${reset}'
    '';
  };
}
