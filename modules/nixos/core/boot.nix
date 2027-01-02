{...}: {
  boot = {
    loader = {
      # systemd-boot boots faster than GRUB on EFI systems
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    # Reduces kernel logging spam, but may hide warnings
    consoleLogLevel = 3;
  };
}
