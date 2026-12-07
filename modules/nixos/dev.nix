{ pkgs, ... }: {
  programs.fish.enable = true;

  # Allow prebuilt dynamic binaries (e.g., ~/.local/bin/agy and optional Mason tools)
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      openssl
    ];
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };
}
