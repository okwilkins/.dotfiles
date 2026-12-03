{ lib, osConfig, pkgs, ... }:
{
  imports = [ ../../home/base/home.nix ];
  home.packages = [
    (pkgs.writeShellScriptBin "aspen-clipboard" ''
      export PATH="${lib.makeBinPath [ pkgs.wl-clipboard ]}:$PATH"
      exec ${pkgs.python3}/bin/python3 ${pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/omacom/omarchy/b8e2f54601905757b6a27aa4fbd760af6417559a/bin/omarchy-vdagent";
        hash = "sha256-MqiqZgHdcs9zbOTaBsEii0N8kJddinCfDUQJIRzgcCQ=";
      }}
    '')
  ];
  programs.ghostty.package = pkgs.symlinkJoin {
    name = "ghostty-aspen";
    paths = [ pkgs.ghostty ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/ghostty" --set LIBGL_ALWAYS_SOFTWARE 1 --set GSK_RENDERER gl
    '';
  };
  home.file."${osConfig.system.xdg.configDir}/ghostty/config".text = lib.mkAfter ''
    gtk-single-instance = false
    background-blur = false
    custom-shader =
  '';
  home.file."${osConfig.system.xdg.configDir}/hypr/hypr-hardware.lua" = {
    source = ./hypr-hardware.lua;
  };
}
