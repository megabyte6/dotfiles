# Hand-written hardware configuration for this machine: which hardware it has,
# machine-specific values, and quirks. hardware-configuration.nix is generated
# by `nixos-generate-config` and should not be edited by hand.
{...}: {
  my.hardware = {
    nvidia = {
      enable = true;
      prime = {
        enable = true;
        # Verify with `lspci`.
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };
    laptop.enable = true;
    faceUnlock.enable = true;
  };

  # Use the highest console resolution for the boot menu on this display.
  boot.loader.systemd-boot.consoleMode = "max";

  # Howdy tuning for this machine's IR camera.
  services.howdy.settings.video = {
    certainty = 3.5;
    dark_threshold = 80;
  };

  # Disable wakeup from a specific PCI device. The device path is
  # machine-specific. Verify against `cat /proc/acpi/wakeup` and sysfs.
  systemd.services.disableWakeup = {
    description = "Disable unwanted PCI device wakeup";
    wantedBy = ["multi-user.target"];
    after = ["local-fs.target"]; # ensure /sys is available
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "/bin/sh -c 'echo disabled > /sys/bus/pci/devices/0000:00:01.0/power/wakeup'";
    };
  };
}
