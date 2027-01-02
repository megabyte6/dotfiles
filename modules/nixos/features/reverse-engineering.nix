{
  config,
  lib,
  pkgs,
  ...
}: {
  options.my.features.reverseEngineering.enable = lib.mkEnableOption "reverse-engineering tools (Binary Ninja, Ghidra, Wireshark)";

  config = lib.mkIf config.my.features.reverseEngineering.enable {
    programs.binary-ninja = {
      enable = true;
      package = pkgs.binary-ninja.bundled-qt-fhs.personal-wayland;
    };

    # Keep the installer zip alive as long as this generation exists
    # (the FHS variant wraps the real package, exposed as `unwrapped`)
    system.extraDependencies = let
      pkg = config.programs.binary-ninja.package;
    in [(pkg.unwrapped or pkg).src];

    # Only installed when a desktop is selected (see desktop/default.nix).
    services.flatpak.packages = [
      "org.ghidra_sre.Ghidra" # Ghidra
    ];

    # Installs Wireshark and a capture-capable dumpcap wrapper usable by the
    # 'wireshark' group, so capturing doesn't need root.
    programs.wireshark = {
      enable = true;
      package = pkgs.wireshark; # default is wireshark-cli (no GUI)
    };
    users.users.${config.my.user.name}.extraGroups = ["wireshark"];
  };
}
