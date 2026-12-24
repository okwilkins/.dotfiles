{
  lib,
  osConfig,
  pins,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
  sharedSkill = name: source: {
    "${osConfig.system.xdg.configDir}/opencode/skills/${name}".source = source;
    ".gemini/config/skills/${name}".source = source;
    ".codex/skills/${name}".source = source;
  };
in
{
  home.file =
    sharedSkill "isometric-technical-drawing" "${pins.smintfy-skills}/skills/isometric-technical-drawing"
    // sharedSkill "socratic-tutor" "${pins.janestreet-agent-skills}/socratic-tutor"
    // lib.optionalAttrs isLinux (sharedSkill "karakeep" "${pkgs.karakeep.src}/skills");

  home.packages = lib.optional isLinux pkgs.karakeep;
}
