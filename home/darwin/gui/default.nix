{ pkgs, ... }:
{
  imports = [
    ./aerospace
    ./karabiner-elements
  ];

  programs.ghostty.package = null;

  home.packages = with pkgs; [
    raycast
  ];
}
