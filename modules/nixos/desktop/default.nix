{
  config,
  lib,
  ...
}: let
  cfg = config.my.desktop;
in {
  options.my.desktop = {
    environment = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum ["cosmic" "plasma" "niri" "gnome"]);
      default = null;
      example = "plasma";
      description = ''
        The desktop environment, along with its login greeter. Change this and
        rebuild to swap. `null` means no graphical desktop.

        - `cosmic`: COSMIC with its greeter
        - `plasma`: KDE Plasma with SDDM
        - `gnome`: GNOME with GDM
        - `niri`: niri with the Noctalia shell and greeter
      '';
    };

    enable = lib.mkOption {
      type = lib.types.bool;
      readOnly = true;
      default = cfg.environment != null;
      defaultText = lib.literalExpression "config.my.desktop.environment != null";
      description = "Whether any desktop is selected. Gates the shared base (fonts, audio, apps, flatpaks). Set `environment` instead.";
    };
  };

  imports = [
    ./apps.nix
    ./audio.nix
    ./cosmic.nix
    ./flatpak.nix
    ./fonts.nix
    ./gnome.nix
    ./niri.nix
    ./packages.nix
    ./plasma.nix
    ./plymouth.nix
  ];
}
