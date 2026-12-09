{ ... }:
{
  imports = [
    ./antigravity/skills/pstack.nix
  ];

  programs.antigravity-cli = {
    enable = true;
    mutableSettings = true;

    settings = {
      agentMode = "accept-edits";
      toolPermission = "always-proceed";
      artifactReviewPolicy = "always-proceed";
      allowNonWorkspaceAccess = true;
      colorScheme = "terminal";
      notifications = true;
      editorMode = "vim";
      vimInsertFirst = true;
    };

    permissions = {
      allow = [
        "read_file(*)"
        "write_file(*)"
        "read_url(*)"
        "execute_url(*)"
        "command(*)"
        "mcp(*)"
      ];
    };
  };
}
