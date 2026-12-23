{
  config,
  pkgs,
  lib,
  ...
}: {
  config = lib.mkIf (config.my.desktop.environment == "niri") {
    programs.niri.enable = true;

    programs.noctalia = {
      enable = true;
      recommendedServices.enable = true;
      systemd = {
        enable = true;
        # The default (graphical-session.target) would start Noctalia in any
        # graphical session. Tie it to niri.
        target = "niri.service";
      };
    };

    services.displayManager.noctalia-greeter = {
      enable = true;
    };

    # Defaults for GTK apps. The other desktops handle these themselves.
    programs.dconf.profiles.user.databases = [
      {
        settings = {
          # Some GTK apps don't pick up Noctalia's dark mode.
          "org/gnome/desktop/interface".color-scheme = "prefer-dark";
          # GTK 3 only. GTK 4 already sorts folders first by default.
          "org/gtk/settings/file-chooser".sort-directories-first = true;
        };
      }
    ];

    # Trash and remote mounts for Nautilus
    services.gvfs.enable = true;

    # GNOME and COSMIC ship their own versions of the theming and apps below.
    environment.systemPackages = with pkgs; [
      xwayland-satellite
      brightnessctl
      hyprpicker
      nirimod

      # theming
      adwaita-icon-theme
      nordzy-cursor-theme

      # the flatpak versions of these apps do not work well
      nautilus
      baobab
    ];
  };
}
