{
  config,
  lib,
  ...
}: {
  options.my.hardware.laptop.enable = lib.mkEnableOption "laptop power management and lid handling";

  config = lib.mkIf config.my.hardware.laptop.enable {
    # Power management
    services.upower = {
      enable = true;
      # Battery runs low while in use: hibernate
      criticalPowerAction = "Hibernate";
    };
    services.power-profiles-daemon.enable = true;

    # Suspend behaviour. Hibernating needs a swap partition large enough to hold
    # the memory in use (ideally at least as big as RAM).
    services.logind.settings.Login = {
      KillUserProcesses = false;
      # Lid close: sleep, and hibernate only when the battery runs low
      HandleLidSwitch = "suspend-then-hibernate";
      HandleLidSwitchDocked = "suspend";
    };
  };
}
