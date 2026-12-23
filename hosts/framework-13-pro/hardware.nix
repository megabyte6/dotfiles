# Hand-written hardware configuration for this machine: which hardware it has,
# machine-specific values, and quirks. hardware-configuration.nix is generated
# by `nixos-generate-config` and should not be edited by hand.
{
  inputs,
  pkgs,
  ...
}: {
  # Framework 13 Pro support: fingerprint reader (fprintd), firmware updates
  # (fwupd), and hardware quirks.
  imports = [inputs.nixos-hardware.nixosModules.framework-intel-core-ultra-series3];

  my.hardware.laptop.enable = true;

  # Framework lists 6.19 as the minimum kernel for this laptop, which is newer
  # than the NixOS default (6.18 LTS). nixos-hardware only requires 6.17, so it
  # doesn't raise the kernel itself.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Log in with the password only. Otherwise the login screen waits for a
  # fingerprint before checking the password, and a fingerprint login can't
  # unlock KWallet. sudo, admin prompts and the lock screen still accept one.
  security.pam.services.login.fprintAuth = false;
}
