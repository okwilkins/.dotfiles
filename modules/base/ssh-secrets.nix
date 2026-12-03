{ config, inputs, lib, ... }:
{
  sops.secrets = lib.genAttrs (map (name: "ssh_keys/${name}") [ "oli" "racoon" "raven" ]) (key: {
    sopsFile = "${inputs.dot-secrets}/secrets.yaml";
    owner = config.system.username;
    path = "${config.system.homeDir}/.ssh/${baseNameOf key}";
    mode = "0600";
  });
}
