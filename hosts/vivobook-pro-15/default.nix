{pkgs, ...}: {
  imports = [
    # Machine-specific hardware scan. Copy your existing hardware configuration
    # (/etc/nixos/hardware-configuration.nix) to this directory.
    ./hardware-configuration.nix
    ./hardware.nix
  ];

  my.profiles.workstation.enable = true;
  my.desktop.environment = "cosmic";

  environment.systemPackages = [
    # Panel applet that toggles UPower's battery charge limit. Not in nixpkgs.
    # Built from unstable to match the rest of COSMIC.
    (pkgs.unstable.callPackage ../../packages/cosmic-ext-applet-charge-limit.nix {})
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
