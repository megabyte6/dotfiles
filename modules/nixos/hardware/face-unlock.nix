{
  config,
  lib,
  ...
}: {
  options.my.hardware.faceUnlock.enable = lib.mkEnableOption "face unlock at login via Howdy (requires an IR camera)";

  config = lib.mkIf config.my.hardware.faceUnlock.enable {
    services = {
      howdy = {
        enable = true;
        control = "sufficient";
        # Camera tuning (settings.video) is per host, in its hardware.nix.
        settings.core.use_cnn = true;
      };

      linux-enable-ir-emitter.enable = true;
    };

    # Restrict Howdy to interactive login only
    security.pam.howdy.enable = false;
    security.pam.services.login = {
      howdy.enable = true;

      # Run Howdy after the password check instead of before it, so submitting a
      # password never spins up the camera; the face scan only happens on the
      # fall-through, i.e. when the password box was empty.
      rules.auth.howdy.order = config.security.pam.services.login.rules.auth.unix.order + 100;
    };

    # Same for the COSMIC greeter and lock screen (both use this PAM service).
    # cosmic-greeter ignores an empty submit, so the scan only runs after you
    # press Enter with any character typed (the password check fails, then
    # Howdy runs). Putting Howdy first would avoid that but blocks the password
    # prompt until the scan finishes, since PAM runs modules sequentially.
    security.pam.services.cosmic-greeter = lib.mkIf (config.my.desktop.environment == "cosmic") {
      howdy.enable = true;
      rules.auth.howdy.order = config.security.pam.services.cosmic-greeter.rules.auth.unix.order + 100;
    };
  };
}
