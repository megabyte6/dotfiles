{
  config,
  lib,
  pkgs,
  ...
}: {
  options.my.features.vpn.enable = lib.mkEnableOption "NetworkManager plugins for the StackSmash and SFU VPNs";

  config = lib.mkIf config.my.features.vpn.enable {
    networking.networkmanager.plugins = with pkgs; [
      # For StackSmash VPN network
      networkmanager-openvpn
      # For SFU VPN network
      networkmanager-openconnect
    ];
  };
}
