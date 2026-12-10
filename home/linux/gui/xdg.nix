# XDG stands for "Cross-Desktop Group", with X used to mean "cross".
# It's a bunch of specifications from freedesktop.org intended to standardize desktops and
# other GUI applications on various systems (primarily Unix-like) to be interoperable:
#   https://www.freedesktop.org/wiki/Specifications/
{
  osConfig,
  pkgs,
  ...
}:
let
  profileBin = "/etc/profiles/per-user/${osConfig.system.username}/bin";

  # INFO: xdg-open's generic handler on Hyprland ignores `Terminal=true` in
  # nvim.desktop and strips `#L...` fragments unless `%U` is used. Wrap nvim in
  # Ghostty so clicking file links in agy/opencode or Luciole opens a terminal.
  nvimGhostty = pkgs.writers.writePython3Bin "nvim-ghostty" { } ''
    import os
    import re
    import shutil
    import sys
    from urllib.parse import unquote, urlparse

    profile_bin = "${profileBin}"
    ghostty = shutil.which("ghostty") or os.path.join(profile_bin, "ghostty")
    nvim = shutil.which("nvim") or os.path.join(profile_bin, "nvim")

    paths = []
    line = None

    for arg in sys.argv[1:]:
        if arg.startswith("file://"):
            parsed = urlparse(arg)
            path = unquote(parsed.path)
            if line is None and parsed.fragment:
                match = re.match(r"^L?(\d+)", parsed.fragment)
                if match:
                    line = match.group(1)
            paths.append(path)
        else:
            match = re.match(r"^(.+):(\d+)(?::\d+)?$", arg)
            if (
                match
                and not os.path.exists(arg)
                and os.path.exists(match.group(1))
            ):
                if line is None:
                    line = match.group(2)
                paths.append(match.group(1))
            else:
                paths.append(arg)

    cmd = [ghostty, "-e", nvim]
    if line is not None and len(paths) == 1:
        cmd.append(f"+{line}")
    if paths:
        cmd.append("--")
        cmd.extend(paths)

    os.execvp(ghostty, cmd)
  '';
in
{
  home.packages = with pkgs; [
    xdg-utils # provides cli tools such as `xdg-mime` `xdg-open`
    xdg-user-dirs
    nvimGhostty
  ];

  xdg.configFile."mimeapps.list".force = true;
  xdg.configFile."xdg-terminals.list".text = "com.mitchellh.ghostty.desktop\n";

  xdg = {
    enable = true;
    cacheHome = osConfig.system.xdg.cacheHome;
    configHome = osConfig.system.xdg.configHome;
    dataHome = osConfig.system.xdg.dataHome;
    stateHome = osConfig.system.xdg.stateHome;

    desktopEntries.nvim-ghostty = {
      name = "Neovim (Ghostty)";
      genericName = "Text Editor";
      comment = "Edit text files in Ghostty";
      exec = "${nvimGhostty}/bin/nvim-ghostty %U";
      icon = "nvim";
      terminal = false;
      noDisplay = true;
      categories = [
        "Utility"
        "TextEditor"
        "Development"
      ];
    };

    # manage $XDG_CONFIG_HOME/mimeapps.list
    # xdg search all desktop entries from $XDG_DATA_DIRS, check it by command:
    #  echo $XDG_DATA_DIRS
    # the system-level desktop entries can be list by command:
    #   ls -l /run/current-system/sw/share/applications/
    # the user-level desktop entries can be list by command(user ryan):
    #  ls /etc/profiles/per-user/oli/share/applications/
    mimeApps = {
      enable = true;
      # let `xdg-open` to open the url with the correct application.
      defaultApplications =
        let
          browser = [
            "zen-beta.desktop"
            "firefox.desktop"
          ];
          editor = [
            "nvim-ghostty.desktop"
          ];
          imageViewer = [
            "imv.desktop"
          ];
          videoViewer = [
            "mpv.desktop"
          ];
          fileBrowser = [
            "dev.noctalia.luciole.desktop"
          ];
        in
        {
          "inode/directory" = fileBrowser;

          "application/json" = editor;
          "application/schema+json" = editor;
          "application/toml" = editor;
          "application/yaml" = editor;
          "application/x-yaml" = editor;
          "application/x-shellscript" = editor;
          "application/javascript" = editor;
          "application/x-javascript" = editor;
          "application/typescript" = editor;
          "application/x-typescript" = editor;
          "application/pdf" = browser;

          "text/*" = editor;
          "text/html" = browser;
          "text/xml" = browser;
          "application/xml" = browser;
          "application/xhtml+xml" = browser;
          "application/xhtml_xml" = browser;
          "application/rdf+xml" = browser;
          "application/rss+xml" = browser;
          "application/x-extension-htm" = browser;
          "application/x-extension-html" = browser;
          "application/x-extension-shtml" = browser;
          "application/x-extension-xht" = browser;
          "application/x-extension-xhtml" = browser;
          "application/x-wine-extension-ini" = editor;

          "x-scheme-handler/about" = browser;
          "x-scheme-handler/ftp" = browser;
          "x-scheme-handler/http" = browser;
          "x-scheme-handler/https" = browser;

          "image/*" = imageViewer;
          "video/*" = videoViewer;
        };

      associations.removed = {
      };
    };

    userDirs = {
      enable = true;
      createDirectories = true;
    };

    # INFO:
    # evaluation warning: The default value of `xdg.userDirs.setSessionVariables` has changed from `true` to `false`.
    #                     You are currently using the legacy default (`true`) because `home.stateVersion` is less than "26.05".
    #                     To silence this warning and keep legacy behavior, set:
    #                       xdg.userDirs.setSessionVariables = true;
    #                     To adopt the new default behavior, set:
    #                       xdg.userDirs.setSessionVariables = false;
    userDirs.setSessionVariables = false;
  };
}
