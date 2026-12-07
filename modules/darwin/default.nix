{ ... }:
{
  # Enable Fish in /etc/shells and shell completions
  programs.fish.enable = true;

  # Enable Touch ID for sudo
  security.pam.services.sudo_local.touchIdAuth = true;

  # Automatic Nix store optimisation on macOS
  nix.optimise.automatic = true;

  # Declarative macOS system preferences
  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      InitialKeyRepeat = 25;
      KeyRepeat = 2;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticInlinePredictionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = true;
      NSAutomaticSpellingCorrectionEnabled = false;
    };

    dock = {
      autohide = false;
      # ~16.6 min delay so toggling Cmd+Opt+D practically hides the Dock
      autohide-delay = 1000.0;
      tilesize = 52;
      magnification = true;
      largesize = 71;
      wvous-br-corner = 1;
      wvous-tl-corner = 1;
    };

    finder = {
      FXPreferredViewStyle = "Nlsv";
      FXDefaultSearchScope = "SCcf";
      ShowExternalHardDrivesOnDesktop = true;
      ShowHardDrivesOnDesktop = false;
      ShowRemovableMediaOnDesktop = true;
    };

    trackpad = {
      Clicking = false;
      TrackpadRightClick = true;
      TrackpadThreeFingerDrag = false;
    };

    menuExtraClock = {
      ShowAMPM = true;
      ShowDate = 0;
      ShowDayOfWeek = true;
    };

    WindowManager = {
      EnableTiledWindowMargins = false;
      EnableTilingByEdgeDrag = false;
      EnableTilingOptionAccelerator = false;
      EnableTopTilingByEdgeDrag = false;
      StandardHideDesktopIcons = true;
    };

    CustomUserPreferences = {
      NSGlobalDomain = {
        AppleMenuBarVisibleInFullscreen = 0;
        AppleMiniaturizeOnDoubleClick = false;
        WebAutomaticSpellingCorrectionEnabled = false;
      };
      "com.apple.WindowManager" = {
        HideDesktop = 1;
      };
    };
  };

  # Homebrew packages (requires Homebrew pre-installed at /opt/homebrew)
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      upgrade = false;
      cleanup = "none";
    };

    taps = [
      "nikitabobko/tap"
    ];

    brews = [
      "cmake"
      "container"
      "croc"
      "curl-impersonate"
      "deno"
      "gnuplot"
      "llvm"
      "mas"
      "maven"
      "nasm"
      "openjdk"
      "rustup"
      "wget"
      "yt-dlp"
    ];

    casks = [
      # Window management, input & audio
      "aerospace"
      "eqmac"
      "karabiner-elements"
      "linearmouse"

      # Terminals, editors & dev tools
      "antigravity"
      "antigravity-cli"
      "cyberduck"
      "docker-desktop"
      "ghostty"
      "github"
      "utm"
      "visual-studio-code"
      "wireshark-app"
      "zed"

      # Browsers & AI
      "brave-browser"
      "floorp"
      "google-chrome"
      "google-gemini"

      # Comms, notes & security
      "discord"
      "keepassxc"
      "obsidian"
      "tailscale-app"
      "telegram-desktop"
      "whatsapp"

      # Media, streaming & utilities
      "localsend"
      "moonlight"
      "obs"
      "pinta"
      "the-unarchiver"
      "vlc"

      # Gaming & emulation
      "pcsx2"
      "retroarch-metal"
      "steam"

      # Fonts (MesloLGL & JetBrainsMono come from Nix in modules/home/common.nix)
      "font-commit-mono-nerd-font"
    ];

    masApps = {
      Xcode = 497799835;
    };
  };
}
