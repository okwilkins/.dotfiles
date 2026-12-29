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
  visualizeNodeModules = pkgs.importNpmLock.buildNodeModules {
    npmRoot = pins.visualize;
    nodejs = pkgs.nodejs_24;
    derivationArgs = {
      npmFlags = [
        "--omit=dev"
        "--ignore-scripts"
      ];
    };
  };
  visualize = pkgs.runCommandLocal "visualize-skill" { } ''
    mkdir -p "$out"
    cp -a "${pins.visualize}/." "$out/"
    chmod -R u+w "$out"
    ln -s "${visualizeNodeModules}/node_modules" "$out/node_modules"
  '';
in
{
  home.file =
    sharedSkill "isometric-technical-drawing" "${pins.smintfy-skills}/skills/isometric-technical-drawing"
    // sharedSkill "socratic-tutor" "${pins.janestreet-agent-skills}/socratic-tutor"
    // sharedSkill "visualize" visualize
    // lib.optionalAttrs isLinux (
      sharedSkill "karakeep" "${pkgs.karakeep.src}/skills"
      // sharedSkill "karakeep-page" ./skills/karakeep-page
    );

  home.packages = [
    pkgs.nodejs_24
  ]
  ++ lib.optionals isLinux [
    pkgs.chromium
    pkgs.karakeep
  ];

  home.sessionVariables = lib.optionalAttrs isLinux {
    CHROME_PATH = lib.getExe pkgs.chromium;
  };
}
