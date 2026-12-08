{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    inputs.rex.homeManagerModules.default
  ];

  # Rex client + terminfo + SSH guard (cross-platform)
  programs.rex.enable = true;

  # Rex personal server daemon (Linux only; macOS runs via the Rex app)
  services.rex = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    enable = true;
    tailscale = {
      enable = true;
      hostname = "quasar-rex";
    };
  };

  # Standalone systemd user ssh-agent (Linux) — avoids GNOME Keyring / KWallet jank
  services.ssh-agent.enable = lib.mkIf pkgs.stdenv.hostPlatform.isLinux true;

  # Home Manager manages ~/.ssh/config so Rex's SSH guard integrates cleanly
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        UseKeychain = "yes";
      };
      "github.com" = {
        User = "git";
        IdentityFile = "~/.ssh/id_ed25519";
        IdentitiesOnly = true;
      };
    };
  };
}
