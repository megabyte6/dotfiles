{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.my.desktop;
in {
  imports = [
    ./apps.nix
    ./cosmic.nix
    ./gnome.nix
    ./niri.nix
    ./plasma.nix
  ];

  options.my.desktop = {
    environment = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum ["cosmic" "plasma" "gnome" "niri"]);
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

  # Shared by every desktop. The apps are in apps.nix.
  config = lib.mkIf cfg.enable {
    # Hide console output with a nice logo on boot
    boot.plymouth.enable = true;

    # Audio
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # How flatpaks are managed (nix-flatpak)
    services.flatpak = {
      enable = true;
      uninstallUnmanaged = true;
      update.auto = {
        enable = true;
        onCalendar = "daily";
      };
    };

    # Fonts
    fonts = {
      packages = with pkgs; [
        noto-fonts
        noto-fonts-color-emoji
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        liberation_ttf
        carlito
        nerd-fonts.jetbrains-mono
      ];
      fontconfig.defaultFonts = {
        # mkBefore: Plasma adds its own monospace font, which would otherwise win.
        monospace = lib.mkBefore ["JetBrainsMono Nerd Font" "Noto Sans Mono"];
        sansSerif = ["Noto Sans"];
        serif = ["Noto Serif"];
      };
    };
  };
}
