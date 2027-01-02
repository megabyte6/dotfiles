{
  config,
  lib,
  pkgs,
  ...
}: {
  options.my.features.gaming.enable = lib.mkEnableOption "Steam, Proton GE, GameMode and game launchers";

  config = lib.mkIf config.my.features.gaming.enable {
    programs = {
      steam = {
        enable = true;
        package = lib.mkIf (config.my.desktop.environment == "niri") (
          # niri only: disable CEF GPU compositing so Steam's webviews don't render
          # black or glitch under xwayland-satellite. It makes the UI laggy, so
          # other desktops keep the default package.
          pkgs.steam.override {
            extraArgs = "-cef-disable-gpu-compositing";
          }
        );
        gamescopeSession.enable = true;
        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
      };
      gamemode.enable = true;
    };

    # Only installed when a desktop is selected (see desktop/default.nix).
    services.flatpak.packages = [
      "net.veloren.airshipper" # Airshipper
      "com.usebottles.bottles" # Bottles
      "org.prismlauncher.PrismLauncher" # Prism Launcher
    ];
  };
}
