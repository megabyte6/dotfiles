{
  config,
  lib,
  ...
}: {
  config = lib.mkIf config.my.desktop.enable {
    # Hide console output with a nice logo on boot
    boot.plymouth.enable = true;
  };
}
