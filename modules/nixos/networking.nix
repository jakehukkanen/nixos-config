{ config, ... }: {
  networking.networkmanager.enable = true;

  # Key-only OpenSSH tuned for reliable remote control over university/mobile networks
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowTcpForwarding = true;
      AllowAgentForwarding = true;
      ClientAliveInterval = 60;
      ClientAliveCountMax = 3;
    };
  };

  services.tailscale.enable = true;
  networking.firewall.trustedInterfaces = [ "tailscale0" ];
  networking.firewall.allowedUDPPorts = [ config.services.tailscale.port ];
  networking.firewall.checkReversePath = "loose";

  programs.localsend = {
    enable = true;
    openFirewall = true;
  };
}
