{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  # The stable channel ships an old COSMIC. Take the NixOS modules and every
  # COSMIC package from nixpkgs-unstable instead, so they always match.
  cosmicModules = [
    "services/desktop-managers/cosmic.nix"
    "services/display-managers/cosmic-greeter.nix"
  ];
  isCosmicPackage = name:
    lib.hasPrefix "cosmic-" name || name == "xdg-desktop-portal-cosmic";
in {
  # Swap the stable modules for unstable's. These are loaded unconditionally
  # (imports can't depend on config) but do nothing unless enabled below.
  disabledModules = cosmicModules;
  imports = map (path: "${inputs.nixpkgs-unstable}/nixos/modules/${path}") cosmicModules;

  config = lib.mkIf (config.my.desktop.environment == "cosmic") {
    nixpkgs.overlays = [
      (_: prev:
        lib.filterAttrs (name: _: isCosmicPackage name)
        inputs.nixpkgs-unstable.legacyPackages.${prev.stdenv.hostPlatform.system})

      # Keep the X-Cosmic* desktop entry keys when exporting flatpaks, so COSMIC
      # recognizes flatpak applets. An overlay rather than
      # services.flatpak.package, because nix-flatpak calls pkgs.flatpak directly.
      # Drop this once the stable channel's flatpak includes the commit.
      (final: prev: {
        flatpak = prev.flatpak.overrideAttrs (old: {
          patches =
            (old.patches or [])
            ++ [
              (final.fetchpatch {
                name = "flatpak-cosmic-applet-keys.patch";
                url = "https://github.com/flatpak/flatpak/commit/b1e3083dc686c8234ed6d523f106133744cfe586.patch";
                hash = "sha256-F3w9han+xURH3v6eBiyTfAgTNrJ5Z9muxe5s1a04hSk=";
              })
            ];
        });
      })
    ];

    services.desktopManager.cosmic.enable = true;
    services.displayManager.cosmic-greeter.enable = true;

    environment.cosmic.excludePackages = with pkgs; [
      cosmic-term # Ghostty is the default terminal
    ];

    environment.systemPackages = with pkgs; [
      # COSMIC has no disk usage analyzer. Native for the same reason as on
      # niri (niri.nix): the flatpak version does not work well.
      baobab
    ];
  };
}
