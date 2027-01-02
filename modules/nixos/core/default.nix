{...}: {
  imports = [
    ./nix.nix
    ./packages.nix
    ./programs.nix
    ./update.nix
    ./users.nix
  ];

  boot = {
    loader = {
      # systemd-boot boots faster than GRUB on EFI systems
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    # Reduces kernel logging spam, but may hide warnings
    consoleLogLevel = 3;
  };

  networking.networkmanager.enable = true;

  time.timeZone = "America/Vancouver";
  i18n.defaultLocale = "en_CA.UTF-8";
}
