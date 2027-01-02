# How flatpaks are managed (nix-flatpak). The apps themselves are in apps.nix.
{
  config,
  lib,
  ...
}: {
  config = lib.mkIf config.my.desktop.enable {
    services.flatpak = {
      enable = true;
      uninstallUnmanaged = true;
      update.auto = {
        enable = true;
        onCalendar = "daily";
      };
    };
  };
}
