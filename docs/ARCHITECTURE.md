# Architecture & Maintenance Playbooks

## Repository Layout

```text
~/nixos-config/
├── AGENTS.md                        # Guardrails and verification commands for agents
├── README.md                        # Human overview and post-install setup
├── docs/
│   └── ARCHITECTURE.md              # This file: ownership map & playbooks
├── flake.nix                        # Multi-OS flake (quasar NixOS + mei nix-darwin)
├── flake.lock                       # Pinned upstream inputs
├── hosts/
│   ├── quasar/
│   │   ├── default.nix              # Desktop entrypoint, user, extra mounts, Btrfs noatime
│   │   └── hardware-configuration.nix  # Unmodified nixos-generate-config output
│   └── mei/
│       └── default.nix              # Apple Silicon MacBook nix-darwin entrypoint
├── modules/
│   ├── shared/
│   │   └── nix.nix                  # Cross-platform Nix settings & unfree allowlist
│   ├── nixos/
│   │   ├── boot.nix                 # Limine + sbctl Secure Boot, kernel params, fstrim, zram, Nix GC
│   │   ├── nvidia.nix               # Nvidia open module, modesetting, 32-bit GL, container toolkit
│   │   ├── desktop.nix              # KDE Plasma, SDDM Wayland autologin, no-sleep, Flatpak
│   │   ├── gaming.nix               # Steam, Gamemode, Sunshine (KMS capSysAdmin + CUDA/NVENC)
│   │   ├── audio.nix                # PipeWire (ALSA 32-bit, Pulse, pw-jack), RTKit, @audio PAM, LV2/VST3
│   │   ├── input-locale.nix         # Helsinki TZ, CJK fonts, Fcitx5+Mozc-UT, us_fi XKB, Realforce keyd
│   │   ├── networking.nix           # NetworkManager, hardened OpenSSH, Tailscale, LocalSend
│   │   └── dev.nix                  # Fish, nix-ld (for agy/Mason), direnv/nix-direnv, Podman
│   ├── darwin/
│   │   └── default.nix              # macOS system defaults, Touch ID sudo, Homebrew
│   └── home/
│       ├── common.nix               # Cross-platform CLI/LSP stack (synced with jakehukkanen/nvim) + Fish + Git
│       ├── ssh.nix                  # Rex + standalone Linux ssh-agent / macOS Keychain + ~/.ssh/config
│       ├── dotfiles.nix             # mkOutOfStoreSymlink wiring for dotfiles/
│       └── linux-desktop.nix        # Linux-only GUI apps (Ghostty, Floorp, OBS Studio)
└── dotfiles/
    ├── aerospace/
    │   └── aerospace.toml           # Live-symlinked to ~/.aerospace.toml (macOS)
    ├── ghostty/
    │   └── config                   # Live-symlinked to ~/.config/ghostty/config
    ├── karabiner/
    │   └── karabiner.json           # Live-symlinked to ~/.config/karabiner/karabiner.json (macOS)
    ├── linearmouse/
    │   └── linearmouse.json         # Live-symlinked to ~/.config/linearmouse/linearmouse.json (macOS)
    └── zed/
        ├── keymap.json              # Live-symlinked to ~/.config/zed/keymap.json
        └── settings.json            # Live-symlinked to ~/.config/zed/settings.json
```

## Key Design Decisions

### Why `nixos-26.11` (quasar) / `nixos-unstable` (mei) + Default Kernel
- `quasar` and `nixos-eac` track `nixos-26.11` (the release eac-nix targets, still current KDE Plasma); `mei` tracks `nixos-unstable` for fresh LSP/tooling versions.
- Uses the default release kernel (not `linuxPackages_latest`) so `hardware.nvidia` stays tested and binary-cached by Hydra while still providing kernel `ntsync`.

### Why `modules/shared/nix.nix` Is Minimal
The NixOS/nix-darwin module system checks option *names* across all imported modules even inside `lib.mkIf`. Therefore:
- Options identical on both OSes (`nixpkgs.config.allowUnfree`, `nix.settings.*`, `nix.gc.automatic`, `nix.gc.options`) live in `modules/shared/nix.nix`.
- NixOS-only maintenance options (`nix.gc.dates`, `nix.settings.auto-optimise-store`) live in `modules/nixos/boot.nix`.
- Darwin-only maintenance options (`nix.optimise.automatic`) live in `modules/darwin/default.nix`.

### SSH, Rex & Autologin Reliability
- SDDM autologin does not run PAM password unlock, so desktop keyrings (KWallet / GNOME Keyring) cannot reliably unlock SSH keys.
- `modules/home/ssh.nix` enables Home Manager's standalone `services.ssh-agent` on Linux, and `modules/home/common.nix` ensures non-graphical SSH/Rex shells inherit `$XDG_RUNTIME_DIR/ssh-agent`.
- `users.users.jake.linger = true` keeps `rex` and `ssh-agent` user services alive across disconnects and logins.
- `modules/nixos/desktop.nix` masks `sleep.target`, `suspend.target`, `hibernate.target`, and `hybrid-sleep.target` so idle timers never drop SSH or game streaming.

### Sunshine Without Screen-Sharing Prompts
- `services.sunshine.capSysAdmin = true` installs a setcap wrapper (`cap_sys_admin+p`) allowing direct Wayland DRM/KMS capture, bypassing desktop screen-sharing permission prompts on reboot.
- `services.sunshine.package` overrides `cudaSupport = true` for Sunshine alone (giving RTX 3070 NVENC without triggering global CUDA rebuilds).

---

## Playbooks

### Add a New Cross-Platform CLI Tool or LSP
1. Add the package to `home.packages` in `modules/home/common.nix`.
2. If it is Linux-only (or conflicts with macOS tooling like `gcc`), place it in the `lib.optionals (!isDarwin)` block or `modules/home/linux-desktop.nix`.
3. Run `nix flake check --no-build` and `nixos-rebuild build --flake .#quasar`.

### Add a New Symlinked Dotfile
1. Place the raw config file under `dotfiles/<app>/<file>`.
2. Add an entry in `modules/home/dotfiles.nix`:
   ```nix
   xdg.configFile."<app>/<file>".source = link "<app>/<file>";
   ```
3. Stage the new file with `git add` before rebuilding. Subsequent edits to the file take effect immediately without rebuilding.

### Enroll Limine Secure Boot Keys (Optional, One-Time)
`modules/nixos/boot.nix` enables `limine.secureBoot` with `autoGenerateKeys = true` and `autoEnrollKeys.enable = false`, so `/var/lib/sbctl` keys are created and Limine is signed automatically on your first switch.

When you want to enforce UEFI Secure Boot:
1. Reboot into UEFI/BIOS setup and reset Secure Boot to **Setup Mode** (clear/delete PK).
2. Boot into NixOS and verify Setup Mode:
   ```sh
   sbctl status
   ```
3. Enroll your keys alongside Microsoft + firmware built-in keys (preserves GPU Option ROMs and future Windows bootability):
   ```sh
   sudo sbctl enroll-keys --microsoft --firmware-builtin
   ```
4. Reboot into UEFI/BIOS and enable **Secure Boot**.

### Easy Anti-Cheat v2 via `eac-nix` (`nixos-eac` output)
`flake.nix` defines a second output, `nixosConfigurations.nixos-eac`, built from the same `quasarModules` as `quasar` plus `inputs.eac-nix.nixosModules.default` (fork: `github:jakehukkanen/eac-nix`, following `nixpkgs-quasar`). It boots the CachyOS-signed EAC kernel through CachyOS's signed systemd-boot, as a **second, separate UEFI entry** ("NixOS EAC Gaming") alongside Limine. Limine is force-disabled in that output only; `quasar` stays the default boot path.

Status: **manual deployment**. The `eac-nix.nixosModules.update` module is deliberately *not* enabled. Upstream docs: `eac-nix/DEPLOYMENT.md`.

Rules for agents:
- Never run `nixos-rebuild switch/boot` on `.#nixos-eac`; its bootloader installer is intentionally disabled.
- Do not use `boot.initrd.secrets` or `boot.extraModulePackages` in shared modules (eac-nix asserts against them).
- Do not touch firmware trust (Secure Boot keys/db) or the ESP without explicit user approval.
- Kernel-specific tweaks in `modules/nixos/boot.nix` (`ntsync`, `preempt=full`, ...) are tolerated to be absent/ignored in the EAC kernel; override with `lib.mkForce` in the `nixos-eac` block if evaluation breaks.
- `quasar` and `nixos-eac` use the `nixpkgs-quasar` (`nixos-26.11`) and `home-manager-quasar` (`release-26.11`) inputs, which eac-nix follows. `mei` keeps `nixpkgs`/`home-manager` on `nixos-unstable`. Keep the two NixOS outputs on the same inputs.

Manual deploy (after Secure Boot enrollment below), from this repo:
```sh
nix build --no-update-lock-file '.#nixosConfigurations.nixos-eac.config.system.build.toplevel' -o result-eac --max-jobs 1 --cores 2
sudo ./result-eac/eac-nix-esp install /boot ./result-eac
sudo efibootmgr --create-only --disk /dev/nvme0n1 --part 1 \
  --label "NixOS EAC Gaming" --loader '\EFI\eac-nix\systemd-bootx64.efi'   # once; check disk/part with `findmnt /boot`
```
Re-run the build + `eac-nix-esp install` after bumping `flake.lock`. To play: firmware one-time boot menu → **NixOS EAC Gaming**, hold Space in the loader → **EAC Gaming**. Remove with `sudo eac-nix-esp remove /boot`. Install Epic's EAC service with its official installer.

Secure Boot with both loaders: besides your sbctl keys, the firmware `db` must contain the **CachyOS EAC CA**. Verify its fingerprint first:
```sh
nix build --no-update-lock-file --inputs-from . 'eac-nix#ca' -o result-eac-ca
openssl x509 -in result-eac-ca/cachyos-eac-ca.crt -noout -fingerprint -sha256   # 2D:EC:B6:43:...:E8:36:AD
```
Enroll per <https://wiki.cachyos.org/configuration/easy_anti_cheat/#if-you-already-use-secure-boot> or by appending `cachyos-eac-ca.der` to `db` in firmware setup. Keep `--microsoft` keys enrolled (GPU option ROMs).

### Onboard MacBook (`mei`) with `nix-darwin`
1. Install **upstream Nix** on `mei` (not Determinate Nix, which conflicts with `nix-darwin`'s native Nix management).
2. Install Homebrew (`/opt/homebrew`) and sign in to the Mac App Store (for `masApps`).
3. Clone this repo to `~/nixos-config` on `mei`.
4. Bootstrap `nix-darwin`:
   ```sh
   sudo -H nix --extra-experimental-features "nix-command flakes" run nix-darwin -- switch --flake ~/nixos-config#mei
   ```
5. Clone your standalone Neovim config:
   ```sh
   git clone https://github.com/jakehukkanen/nvim.git ~/.config/nvim
   ```
