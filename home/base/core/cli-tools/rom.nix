{ pkgs, ... }:
{
  home.packages = [ pkgs.rom ];

  xdg.configFile."rom/config.toml".text = ''
    summary = "table"
  '';
}
