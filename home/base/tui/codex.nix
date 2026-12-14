{ ... }:
{
  imports = [
    ./codex/skills/pstack.nix
  ];

  programs.codex = {
    enable = true;
    mutableSettings = true;

    settings = {
      check_for_update_on_startup = false;
      file_opener = "none";
      feedback.enabled = false;

      tui = {
        alternate_screen = "always";
        notifications = true;
        notification_condition = "unfocused";
        show_tooltips = false;
        theme = "catppuccin-mocha";
        vim_mode_default = true;
        status_line = [
          "model-with-reasoning"
          "current-dir"
          "git-branch"
          "context-remaining"
          "five-hour-limit"
          "weekly-limit"
        ];
      };
    };
  };
}
