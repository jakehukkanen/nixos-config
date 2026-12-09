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
      # Keep Japanese (Hiragana) enabled without built-in U.S. or Romaji;
      # custom /Library/Keyboard Layouts/US-Finnish.keylayout is tracked separately by macOS TIS.
      # Fall back to built-in U.S. for ASCII-only / SecureInput password fields.
      "com.apple.HIToolbox" = {
        AppleDefaultAsciiInputSource = {
          InputSourceKind = "Keyboard Layout";
          "KeyboardLayout ID" = 0;
          "KeyboardLayout Name" = "U.S.";
        };
        AppleEnabledInputSources = [
          {
            "Bundle ID" = "com.apple.inputmethod.Kotoeri.RomajiTyping";
            InputSourceKind = "Keyboard Input Method";
          }
          {
            "Bundle ID" = "com.apple.inputmethod.Kotoeri.RomajiTyping";
            "Input Mode" = "com.apple.inputmethod.Japanese";
            InputSourceKind = "Input Mode";
          }
          {
            "Bundle ID" = "com.apple.CharacterPaletteIM";
            InputSourceKind = "Non Keyboard Input Method";
          }
          {
            "Bundle ID" = "com.apple.PressAndHold";
            InputSourceKind = "Non Keyboard Input Method";
          }
          {
            "Bundle ID" = "com.apple.50onPaletteIM";
            InputSourceKind = "Non Keyboard Input Method";
          }
        ];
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

  # Install US (Finnish) keylayout as a real file (macOS HIToolbox ignores symlinks)
  # and keep the login/FileVault input source menu visible.
  system.activationScripts.postActivation.text = ''
    /usr/bin/install -d -m 0755 "/Library/Keyboard Layouts"
    /usr/bin/install -m 0644 ${../../dotfiles/keylayouts/US-Finnish.keylayout} "/Library/Keyboard Layouts/US-Finnish.keylayout"
    /usr/bin/defaults write /Library/Preferences/com.apple.loginwindow showInputMenu -bool true
  '';
}
