{
  lib,
  pkgs,
  username,
  ...
}:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  flakePath = "~/nixos-config";
in
{
  home.username = username;
  home.homeDirectory = if isDarwin then "/Users/${username}" else "/home/${username}";

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  fonts.fontconfig.enable = lib.mkIf (!isDarwin) true;

  # Cross-platform CLI, editor, and LSP stack aligned with https://github.com/jakehukkanen/nvim
  home.packages =
    (with pkgs; [
      # Core editor, search & CLI utilities
      neovim
      git
      gh
      ripgrep
      fd
      tree-sitter
      nodejs
      btop
      ffmpeg

      # Daily: Python, Rust, Shell
      python3
      uv
      basedpyright
      ruff
      rust-analyzer
      rustfmt
      bash-language-server
      shellcheck
      shfmt

      # C/C++ & TypeScript/JS
      clang-tools # clangd + clang-format
      vtsls
      prettierd

      # Neovim & Nix editing
      lua-language-server
      stylua
      nil
      nixfmt
      copilot-language-server

      # Nerd Fonts (used by Ghostty & Neovim)
      nerd-fonts.meslo-lg
      nerd-fonts.jetbrains-mono
    ])
    ++ lib.optionals (!isDarwin) [
      # Tree-sitter C compiler on Linux (macOS uses Apple CLT clang)
      pkgs.gcc
    ];

  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "Jake Hukkanen";
        email = "322252885+jakehukkanen@users.noreply.github.com";
      };
      credential = {
        "https://github.com".helper = [
          ""
          "!${pkgs.gh}/bin/gh auth git-credential"
        ];
        "https://gist.github.com".helper = [
          ""
          "!${pkgs.gh}/bin/gh auth git-credential"
        ];
      };
    };
  };

  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      fish_add_path "$HOME/.local/bin"
      fish_add_path "/etc/profiles/per-user/${username}/bin"
      fish_add_path "$HOME/.nix-profile/bin"
      set -g fish_greeting ""
      set -gx EDITOR nvim
    ''
    + lib.optionalString isDarwin ''
      fish_add_path "/opt/homebrew/bin" "/opt/homebrew/sbin"
      fish_add_path "$HOME/.docker/bin"
    ''
    + lib.optionalString (!isDarwin) ''
      # Ensure non-graphical SSH/Rex shells also see Home Manager's systemd ssh-agent
      if not set -q SSH_AUTH_SOCK; and test -S "$XDG_RUNTIME_DIR/ssh-agent"
        set -gx SSH_AUTH_SOCK "$XDG_RUNTIME_DIR/ssh-agent"
      end
    '';

    shellAliases = {
      vim = "nvim";
    }
    // (
      if isDarwin then
        {
          sysbuild = "sudo -H /run/current-system/sw/bin/darwin-rebuild switch --flake ${flakePath}#mei";
          sysupgrade = "nix flake update --flake ${flakePath} && sudo -H /run/current-system/sw/bin/darwin-rebuild switch --flake ${flakePath}#mei";
          cleanup = "nix-collect-garbage -d";
        }
      else
        {
          sysbuild = "sudo nixos-rebuild switch --flake ${flakePath}#quasar";
          sysupgrade = "nix flake update --flake ${flakePath} && sudo nixos-rebuild switch --flake ${flakePath}#quasar";
          cleanup = "sudo nix-collect-garbage -d";
        }
    );
  };
}
