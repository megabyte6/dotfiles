{
  config,
  lib,
  pkgs,
  ...
}: let
  isCosmic = config.my.desktop.environment == "cosmic";
in {
  options.my.hardware.fingerprint.enable = lib.mkEnableOption "fingerprint authentication via fprintd (requires a fingerprint reader)";

  config = lib.mkIf config.my.hardware.fingerprint.enable {
    services.fprintd.enable = true;

    # Log in with the password only. PAM runs modules sequentially, so the login
    # prompt would otherwise wait for a fingerprint before checking the password.
    # sudo and admin prompts still accept a fingerprint.
    security.pam.services = {
      login.fprintAuth = false;
      # Used by both the COSMIC greeter and lock screen.
      cosmic-greeter = lib.mkIf isCosmic {fprintAuth = false;};
    };

    # COSMIC Settings can't manage fingerprints, so add an app that can.
    environment.systemPackages = lib.optional isCosmic pkgs.enroll;
  };
}
