{
  config,
  pkgs,
  lib,
  ...
}: {
  options.my.autoUpgrade.enable =
    lib.mkEnableOption "daily upgrades from the remote flake"
    // {default = true;};

  config = lib.mkIf config.my.autoUpgrade.enable {
    # The timer does not wake the machine. A run missed while asleep or powered
    # off starts once the machine is back up.
    system.autoUpgrade = {
      enable = true;
      flake = "github:megabyte6/dotfiles#${config.networking.hostName}";
      flags = ["--print-build-logs"];
      runGarbageCollection = true;
    };

    # Wait for internet connectivity, since Wi-Fi may still be reconnecting
    # when a missed run starts right after resume
    # systemd.services.nixos-upgrade.preStart = ''
    #   ${pkgs.curl}/bin/curl --silent --fail --output /dev/null --connect-timeout 5 \
    #     --retry 20 --retry-delay 3 --retry-all-errors --retry-max-time 60 \
    #     https://github.com
    # '';
    systemd.services.nixos-upgrade.preStart = ''
      ${pkgs.networkmanager}/bin/nm-online --quiet --timeout 60
    '';
  };
}
