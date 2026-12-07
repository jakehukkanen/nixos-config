{
  pkgs,
  username,
  ...
}:
{
  # KDE Plasma 6 (Plasma 6.8 on nixos-unstable) + full Oxygen theme suite
  services.desktopManager.plasma6.enable = true;

  environment.systemPackages = with pkgs; [
    kdePackages.oxygen
    kdePackages.oxygen-icons
    kdePackages.oxygen-sounds
    oxygenfonts
  ];

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  services.displayManager.defaultSession = "plasma";

  # Autologin so booting before leaving for uni brings up Plasma + Sunshine automatically
  services.displayManager.autoLogin = {
    enable = true;
    user = username;
  };

  # Never suspend/hibernate on idle so remote SSH, Rex, and Sunshine stay reachable
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  services.flatpak.enable = true;
  services.printing.enable = true;
}
