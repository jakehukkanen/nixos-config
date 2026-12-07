{ pkgs, ... }: {
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Provides `pw-jack` wrapper for JACK-aware DAWs/audio apps without global LD_LIBRARY_PATH impurity
  environment.systemPackages = [ pkgs.pipewire.jack ];

  environment.variables = {
    LV2_PATH = "/run/current-system/sw/lib/lv2";
    VST3_PATH = "/run/current-system/sw/lib/vst3";
  };

  security.pam.loginLimits = [
    {
      domain = "@audio";
      item = "memlock";
      type = "-";
      value = "unlimited";
    }
    {
      domain = "@audio";
      item = "rtprio";
      type = "-";
      value = "99";
    }
    {
      domain = "@audio";
      item = "nofile";
      type = "soft";
      value = "524288";
    }
    {
      domain = "@audio";
      item = "nofile";
      type = "hard";
      value = "1048576";
    }
  ];
}
