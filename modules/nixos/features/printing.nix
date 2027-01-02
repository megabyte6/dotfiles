{
  config,
  lib,
  ...
}: {
  options.my.features.printing.enable = lib.mkEnableOption "printing via CUPS and network printer discovery";

  config = lib.mkIf config.my.features.printing.enable {
    services = {
      # Printing via CUPS
      printing.enable = true;
      # Network printer/service discovery.
      # Opens UDP 5353 (mDNS) by default.
      avahi = {
        enable = true;
        nssmdns4 = true;
      };
    };
  };
}
