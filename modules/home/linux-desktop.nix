{ pkgs, ... }: {
  home.packages = with pkgs; [
    ghostty
    floorp-bin
    antigravity-hub
  ];

  # Standard cached OBS Studio (already includes nv-codec-headers-12 for NVENC)
  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-pipewire-audio-capture
      obs-gstreamer
      obs-vkcapture
    ];
  };
}
