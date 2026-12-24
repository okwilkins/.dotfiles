{ pkgs, ... }:
{
  imports = [
    ./neovim.nix
    ./k9s.nix
    ./rainfrog.nix
    ./fastfetch.nix
    ./bottom.nix
    ./yazi.nix
    ./antigravity.nix
    ./codex.nix
    ./opencode.nix
    ./skills.nix
    ./tuicr.nix
    ./gh-dash.nix
  ];

  home.packages = with pkgs; [
    lazydocker
  ];
}
