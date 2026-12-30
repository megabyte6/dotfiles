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
  };

  # Use the highest console resolution for the boot menu on this display.
  boot.loader.systemd-boot.consoleMode = "max";

  # Disable wakeup from the PCIe root port the NVIDIA GPU sits behind (RP12 in
  # /proc/acpi/wakeup). The address and IDs are machine-specific. Verify with
  # `cat /sys/bus/pci/devices/0000:00:01.0/power/wakeup`.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="pci", KERNEL=="0000:00:01.0", ATTR{vendor}=="0x8086", ATTR{device}=="0x7ecc", ATTR{power/wakeup}="disabled"
  '';
}
