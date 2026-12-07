{
  config,
  lib,
  pkgs,
  ...
}:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  dotfilesDir = "${config.home.homeDirectory}/nixos-config/dotfiles";
  link = relPath: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/${relPath}";
in
{
  # Live-editable symlinks managed outside the Nix store.
  # Note: Neovim (~/.config/nvim) is cloned directly from https://github.com/jakehukkanen/nvim
  # so its own Git/PR workflow stays independent of this repo.
  home.file = lib.mkIf isDarwin {
    ".aerospace.toml".source = link "aerospace/aerospace.toml";
  };

  xdg.configFile = {
    "ghostty/config".source = link "ghostty/config";
    "zed/settings.json".source = link "zed/settings.json";
    "zed/keymap.json".source = link "zed/keymap.json";
  }
  // lib.optionalAttrs isDarwin {
    "karabiner/karabiner.json".source = link "karabiner/karabiner.json";
    "linearmouse/linearmouse.json".source = link "linearmouse/linearmouse.json";
  };
}
