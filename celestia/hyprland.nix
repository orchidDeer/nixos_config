{ pkgs, ... }: {
  services.power-profiles-daemon.enable = true;

  programs.hyprland.enable = true;
  # only the plain "Hyprland" session; the uwsm-managed one didn't work here
  programs.hyprland.withUWSM = false;
  programs.hyprland.xwayland.enable = true;

  programs.dconf.enable = true;

  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];

    config = {
      Hyprland = {
        default = [
          "gnome"
          "gtk"
        ];
        Settings = "gnome";
        ScreenCast = "hyprland";
        Screenshot = "hyprland";
      };
    };
  };
}
