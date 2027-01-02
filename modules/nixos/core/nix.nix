{inputs, ...}: {
  nix = {
    settings = {
      auto-optimise-store = true;
      experimental-features = ["nix-command" "flakes"];
    };

    # Add `unstable` to the system flake registry, pinned to this flake's locked
    # nixpkgs-unstable, so `nix run unstable#foo` / `nix shell unstable#foo` get
    # newer packages (matching `pkgs.unstable`). `nixpkgs` stays pinned to the
    # system's stable nixpkgs, which NixOS sets up by default.
    registry.unstable.flake = inputs.nixpkgs-unstable;
  };

  nixpkgs = {
    config.allowUnfree = true;

    overlays = [
      # Expose the unstable channel as `pkgs.unstable`, so individual packages
      # can be pulled from unstable with `unstable.<name>` (inside `with pkgs;`)
      # or `pkgs.unstable.<name>` elsewhere.
      (final: prev: {
        unstable = import inputs.nixpkgs-unstable {
          inherit (prev.stdenv.hostPlatform) system;
          config.allowUnfree = true;
        };
      })
    ];
  };
}
