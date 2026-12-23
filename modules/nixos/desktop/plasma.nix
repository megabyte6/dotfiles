{
  config,
  lib,
  pkgs,
  ...
}: {
  config = lib.mkIf (config.my.desktop.environment == "plasma") {
    services.desktopManager.plasma6.enable = true;
    services.displayManager.sddm.enable = true;

    # Seahorse (apps.nix) and Plasma both set a default SSH password prompt,
    # which conflicts. Use Plasma's, since it can save passphrases in KWallet.
    programs.ssh.askPassword = "${lib.getBin pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";

    # KMail, Kontact and Merkuro. Thunderbird (flatpak.nix) is the mail client.
    programs.kde-pim.enable = false;

    # Make Ghostty the default terminal. Konsole stays installed because
    # Dolphin's built-in terminal panel needs it.
    environment.etc."xdg/kdeglobals".text = ''
      [General]
      TerminalApplication=ghostty
      TerminalService=com.mitchellh.ghostty.desktop
    '';

    environment.systemPackages = with pkgs; [
      # Plasma doesn't include its disk usage analyzer by default.
      kdePackages.filelight
    ];

    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      # Already covered by flatpaks (flatpak.nix), which stay the same across
      # every desktop. Ark is kept for Dolphin's compress/extract menus.
      elisa
      gwenview
      kate
      okular

      # Flatpaks are managed declaratively with uninstallUnmanaged, so anything
      # installed through Discover gets removed on the next rebuild.
      discover
    ];
  };
}
