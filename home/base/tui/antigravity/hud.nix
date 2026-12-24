{
  pkgs,
  osConfig,
  ...
}:
let
  agyHud = pkgs.fetchzip {
    url = "https://github.com/franksde/agy-hud/releases/download/v0.1.22/agy-hud.tar.gz";
    hash = "sha256-iQ4/kljB4faStAGAAYbsvW2XtrtXWt6kFzOAsl9ON/0=";
  };

  agyHudStatusline = pkgs.writeShellScript "agy-hud-statusline" ''
    exec ${pkgs.bun}/bin/bun --config=${agyHud}/bunfig.toml ${agyHud}/dist/agy-hud.js statusline
  '';

  hudConfig = {
    show_model = true;
    show_progress_bar = false;
    multiline = true;
    color = true;
    debug = false;
    show_git_branch = true;
    show_cwd = true;
    show_agent_state = true;
    show_cost = true;
    show_title = false;
    show_mode = true;
    show_icons = true;
    show_tokens = false;
    show_token_speed = true;
    context_value = "both";
    usage_value = "remaining";
  };
in
{
  home.file = {
    ".gemini/config/plugins/agy-hud".source = agyHud;
    "${osConfig.system.xdg.configDir}/agy-hud/config.json".text = builtins.toJSON hudConfig;
  };

  programs.antigravity-cli.settings.statusLine = {
    type = "command";
    command = "${agyHudStatusline}";
    padding = 1;
    enabled = true;
  };
}
