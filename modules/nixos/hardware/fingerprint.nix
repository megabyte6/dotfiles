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
    # The COSMIC login screen uses this too, through greetd.
    # sudo and admin prompts still accept a fingerprint.
    security.pam.services.login.fprintAuth = false;

    # COSMIC Settings can't manage fingerprints, so add an app that can.
    environment.systemPackages = lib.optional isCosmic pkgs.enroll;

    # WORKAROUND: remove this block once COSMIC can check both at once:
    # https://github.com/pop-os/cosmic-greeter/pull/480
    # Until then, the COSMIC lock screen asks for a fingerprint first, then the
    # password once the scan fails or times out (30 seconds by default).
    security.pam.services.cosmic-greeter = lib.mkIf isCosmic {fprintAuth = true;};
  };
}
