{ config, lib, ... }:
{
  # Moonshine's firewallInterfaces also opens the web control panel.
  networking.firewall.interfaces = lib.mkIf config.services.moonshine.enable (
    lib.genAttrs [ "enp5s0" "wlo1" "tailscale0" ] (_: {
      allowedTCPPorts = [ 47984 47989 48010 ];
      allowedUDPPorts = [ 5353 47998 47999 48000 ];
    })
  );
}
