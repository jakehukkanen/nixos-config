{ pkgs, ... }: {
  time.timeZone = "Europe/Helsinki";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Japanese & emoji fonts
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    dejavu_fonts
  ];

  fonts.fontconfig.defaultFonts = {
    serif = [
      "Noto Serif CJK JP"
      "Noto Serif"
    ];
    sansSerif = [
      "Noto Sans CJK JP"
      "Noto Sans"
    ];
    monospace = [
      "Noto Sans Mono CJK JP"
      "Noto Sans Mono"
    ];
  };

  # Native KDE Plasma 6 Wayland Japanese IME via Fcitx5 + Mozc-UT.
  # Enable "Fcitx 5" under KDE System Settings -> Keyboard -> Virtual Keyboard.
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      ignoreUserConfig = false;
      addons = with pkgs; [
        fcitx5-mozc-ut
        fcitx5-gtk
        kdePackages.fcitx5-configtool
      ];
      settings.inputMethod = {
        "Groups/0" = {
          Name = "Default";
          "Default Layout" = "us_fi";
          DefaultIM = "mozc";
        };
        "Groups/0/Items/0".Name = "keyboard-us_fi";
        "Groups/0/Items/1".Name = "mozc";
        GroupOrder."0" = "Default";
      };
    };
  };

  # Custom US + Finnish AltGr layout (AltGr+q/w/p -> ä/å/ö, AltGr+e -> €)
  services.xserver.xkb = {
    layout = "us_fi";
    extraLayouts.us_fi = {
      description = "English (US) IntFi by Jake";
      languages = [
        "eng"
        "fin"
      ];
      symbolsFile = pkgs.writeText "us_fi" ''
        xkb_symbols "intfi" {
            include "us(basic)"
            name[Group1]= "English (US, Finnish)";

            key <AD01> {[ q, Q, adiaeresis, Adiaeresis ]};
            key <AD02> {[ w, W, aring, Aring ]};
            key <AD10> {[ p, P, odiaeresis, Odiaeresis ]};

            include "eurosign(e)"
            include "level3(ralt_switch)"
        };
      '';
    };
  };

  # Key remaps scoped strictly to specific physical keyboards.
  # Never use ids = [ "*" ], which would also remap virtual Sunshine/Moonlight keyboards.
  services.keyd = {
    enable = true;
    keyboards = {
      realforce = {
        ids = [ "0853:0146" ];
        settings.main = {
          escape = "grave";
          grave = "escape";
          capslock = "leftcontrol";
          leftcontrol = "capslock";
        };
      };
      apex-pro = {
        ids = [ "1038:1610" ];
        settings.main = {
          escape = "grave";
          grave = "escape";
        };
      };
    };
  };
}
