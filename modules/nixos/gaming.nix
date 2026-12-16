{ pkgs, ... }: {
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    gamescopeSession.enable = true;
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    lutris
    heroic
    osu-lazer-bin
  ];

  # Sunshine with direct Wayland DRM/KMS capture (capSysAdmin avoids desktop portal prompts)
  # and per-package CUDA/NVENC for RTX 3070.
  # Leave `settings` empty so the Sunshine Web UI (https://localhost:47990) stays editable.
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;
    package = pkgs.sunshine.override { cudaSupport = true; };
  };

  hardware.uinput.enable = true;
}
