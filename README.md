# NixOS & nix-darwin Configuration

Multi-OS Nix flake managing:

- **`quasar`** (`x86_64-linux`): Desktop workstation & game-streaming host running NixOS Unstable (KDE Plasma 6.7+, Nvidia RTX 3070, Steam/Sunshine, PipeWire/JACK audio, Fcitx5 Mozc, Limine).
- **`mei`** (`aarch64-darwin`): Apple Silicon MacBook managed with `nix-darwin` (Touch ID sudo, macOS defaults, Homebrew casks/brews/MAS, AeroSpace/Karabiner/LinearMouse dotfiles).

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for architecture details and maintenance playbooks, and [`AGENTS.md`](AGENTS.md) for agentic editing guardrails.

## Initial Setup

### Fresh NixOS Install (`quasar`)

From a NixOS graphical or minimal live USB, after partitioning/formatting (Btrfs with `@`/`home`/`nix` subvolumes + FAT32 `/boot`) and mounting at `/mnt`:

```sh
# 1. Generate hardware config for the target machine
nixos-generate-config --root /mnt

# 2. Clone this repo onto the target root (requires git, or use `nix-shell -p git`)
git clone https://github.com/jakehukkanen/nixos-config.git /mnt/home/jake/nixos-config

# 3. Copy the freshly generated hardware-configuration.nix if installing on new disks
cp /mnt/etc/nixos/hardware-configuration.nix /mnt/home/jake/nixos-config/hosts/quasar/hardware-configuration.nix

# 4. Install from the flake
sudo nixos-install --flake /mnt/home/jake/nixos-config#quasar
```

On an already-installed NixOS system (switching over to this flake):

```sh
git clone https://github.com/jakehukkanen/nixos-config.git ~/nixos-config
sudo nixos-rebuild switch --flake ~/nixos-config#quasar
```

### Onboarding a MacBook (`mei`)

1. Install **upstream Nix** (recommended so `nix-darwin` can manage `/etc/nix/nix.conf` and `nix.*` options directly, without conflicting with Determinate Nix):

```sh
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)
```

2. Open a fresh terminal, then install [Homebrew](https://brew.sh/) **before** running `darwin-rebuild` (kept out of `flake.nix` to avoid extra flake inputs):

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

3. Sign in to the Mac App Store if you want `homebrew.masApps` (e.g., Xcode) to install automatically.
4. Clone this repository and bootstrap `nix-darwin`:

```sh
git clone https://github.com/jakehukkanen/nixos-config.git ~/nixos-config
sudo -H nix --extra-experimental-features "nix-command flakes" run nix-darwin -- switch --flake ~/nixos-config#mei
```

> **After macOS updates:** If a macOS update overwrites `/etc/zshrc`, `/etc/bashrc`, or `/etc/shells` and drops `nix` / `darwin-rebuild` from `PATH`, restore everything with:
>
> ```sh
> sudo -H /run/current-system/sw/bin/darwin-rebuild switch --flake ~/nixos-config#mei
> ```

### Post-Install: Neovim Config (Both Hosts)

`~/.config/nvim` is intentionally kept outside Home Manager so its Git workflow stays independent:

```sh
git clone https://github.com/jakehukkanen/nvim.git ~/.config/nvim
```

## Daily Commands

Configured as Fish shell aliases in `modules/home/common.nix`:

| Alias        | Command                                                                                             | Purpose                                    |
| :----------- | :-------------------------------------------------------------------------------------------------- | :----------------------------------------- |
| `sysbuild`   | `sudo nixos-rebuild switch --flake ~/nixos-config#quasar`                                            | Rebuild and activate current config        |
| `sysupgrade` | `nix flake update --flake ~/nixos-config && sudo nixos-rebuild switch --flake ~/nixos-config#quasar` | Update flake inputs and switch             |
| `cleanup`    | `sudo nix-collect-garbage -d`                                                                       | Delete old generations and collect garbage |

_(On `mei`, the aliases automatically target `darwin-rebuild switch --flake ~/nixos-config#mei`.)_
