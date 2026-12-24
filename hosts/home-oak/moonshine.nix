{ config, lib, pkgs, ... }:
let
  steam = lib.getExe config.programs.steam.package;
  profile = "/etc/profiles/per-user/${config.system.username}";
  # Ferriscope 0.5.1 advertises wl_compositor v5. Aquamarine 0.16 requests
  # v6 unconditionally, disconnecting before it receives DMA-BUF feedback.
  streamAquamarine = pkgs.aquamarine.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/backend/Wayland.cpp \
        --replace-fail '&wl_compositor_interface, 6)' '&wl_compositor_interface, 5)'
    '';
  });
in
{
  services.moonshine = {
    enable = true;
    user = config.system.username;
    settings = {
      name = config.networking.hostName;
      ui.allowed_networks = [ "127.0.0.1/32" "::1/128" ];
      application = [
        {
          title = "Steam";
          command = [ steam "-steamos3" "steam://open/bigpicture" ];
          steam_integration = true;
        }
        {
          title = "Hyprland Desktop";
          command = [ (lib.getExe' config.programs.hyprland.package "start-hyprland") ];
          env = {
            HYPRLAND_NO_SD_VARS = "1";
            LD_LIBRARY_PATH = lib.makeLibraryPath [ streamAquamarine ];
            PATH = "${profile}/bin:/run/current-system/sw/bin:/run/wrappers/bin";
            XDG_DATA_DIRS = "${profile}/share:/run/current-system/sw/share";
          };
        }
      ];
      application_scanner = [
        {
          type = "steam";
          library = "$HOME/.local/share/Steam";
          command = [ steam "-steamos3" "-bigpicture" "steam://rungameid/{game_id}" ];
        }
      ];
    };
  };
}
