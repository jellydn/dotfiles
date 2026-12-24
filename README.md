# dotfiles

A cross-platform dotfiles repository. macOS uses [mise bootstrap](https://mise.jdx.dev/bootstrap.html) (packages, home symlinks, login shell, tools) without installing the Homebrew CLI. Linux uses GNU Stow via `./install.sh`. Windows 11 uses native PowerShell and WinGet.

Machine setup is declared in `common/.config/mise/config.toml` plus `config.macos.toml` ([mise bootstrap](https://mise.jdx.dev/bootstrap.html) + [dotfiles](https://mise.jdx.dev/dotfiles.html)). mise pours Homebrew bottles and casks into `/opt/homebrew` itself.

## 🚀 Quick Start

### One-line installer

macOS or Linux:

```bash
(tmp="$(mktemp)" && curl --proto '=https' --tlsv1.2 -fL https://raw.githubusercontent.com/jellydn/dotfiles/master/bootstrap.sh -o "$tmp" && bash "$tmp"; rc=$?; rm -f "$tmp"; exit "$rc")
```

Windows 11 PowerShell:

```powershell
$tmp = Join-Path ([IO.Path]::GetTempPath()) "dotfiles-$([guid]::NewGuid()).ps1"; try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/jellydn/dotfiles/master/bootstrap.ps1 -OutFile $tmp; Unblock-File $tmp; Set-ExecutionPolicy -Scope Process RemoteSigned; & $tmp } finally { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
```

These commands download the platform bootstrap completely before running it and clone
the repository to `~/.dotfiles`. The Unix bootstrap runs `./install.sh all`; Windows
runs `windows/setup.ps1`. Set `DOTFILES_DIR` to use another checkout location. Unix
arguments select another installer command, for example `bash "$tmp" install --simulate`
when adapting the command above. Use `& $tmp -WhatIf` to preview Windows setup.

The bootstrap installs Git when it is missing. Linux uses the detected system package
manager and can ask for `sudo`; macOS starts the Xcode Command Line Tools installer;
Windows uses WinGet. Finish any interactive prerequisite installation, then rerun the
one-line command. Curl is required on Unix and WinGet is required on Windows.

For a repeat run, the bootstrap updates only a clean checkout with the expected origin
and uses a fast-forward merge. It stops instead of replacing an unrelated directory,
discarding local changes, or resolving divergent history. The underlying installer
backs up conflicting dotfiles and can be previewed with `install --simulate`.

**Security:** a one-line installer executes code from the network with your user
permissions and can invoke a system package manager. Review
[`bootstrap.sh`](bootstrap.sh), [`bootstrap.ps1`](bootstrap.ps1), and the platform setup
script before you run it. The commands require HTTPS with TLS 1.2 or newer and avoid
executing a partial download, but the `master` branch can change. For a reproducible
install, replace `master` in the URL with a reviewed commit SHA and run the downloaded
script with `DOTFILES_BRANCH` set to the same SHA.

### macOS (Apple Silicon)

```bash
git clone https://github.com/jellydn/dotfiles.git ~/.dotfiles
~/.dotfiles/scripts/bootstrap-mac.sh --dry-run
~/.dotfiles/scripts/bootstrap-mac.sh
export PATH="$HOME/.local/bin:$PATH"
mise bootstrap status
```

`./install.sh all` and `./install.sh tools` on a Mac call the same script. Do not run `mise bootstrap packages prune` on a machine that still has a real Homebrew install.

The script preview prints setup steps without installing, linking, or trusting anything.
After setup, `mise bootstrap --dry-run` gives a detailed resource plan. A real run
starts the Xcode Command Line Tools installer if needed; finish it and run the script again.
If mise is missing, the script installs v2026.9.7 after checking its pinned SHA-256 digest.
Existing mise must meet `min_version` in the configuration. Use `--yes` only to skip confirmation prompts.

An existing mise config directory must point to this repository. Otherwise setup stops
before changes. Back it up, merge personal settings into the gitignored
`common/.config/mise/config.local.toml`, and move the old directory aside before retrying.
`XDG_CONFIG_HOME` selects the mise config location; other dotfile destinations remain
the explicit paths declared in the TOML files (mostly `~/.config`).

Bootstrap shell/path regression tests run without installing host packages:
`python3 scripts/test-bootstrap-mac.py`. To also check real mise link resolution,
set `MISE_TEST_BIN` to an absolute mise executable path when running the tests.
Full package, cask, and login-shell setup still needs an Apple Silicon Mac.

### Linux

```bash
git clone https://github.com/jellydn/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh all
```

Already running a desktop (Omarchy, Hyprland, Arch)? `./install.sh all` replaces
the window-manager configs. See [Selective setup on
Omarchy](docs/linux-omarchy-setup.md) to adopt only the tool configs.

### Windows 11

Open Windows PowerShell in the cloned repository and preview the setup:

```powershell
Get-ChildItem .\windows -Recurse -Filter *.ps1 | Unblock-File
Set-ExecutionPolicy -Scope Process RemoteSigned
.\windows\setup.ps1 -WhatIf
.\windows\setup.ps1
```

Review the scripts before unblocking them. `Unblock-File` removes the Internet
download marker that Windows adds to files extracted from a downloaded archive.
The script installs an exact-ID WinGet package set, adds a managed PowerShell 7
profile loader, and installs an isolated Windows Terminal fragment. It does not
change the saved execution policy, Developer Mode, WSL, or Windows features.
See [Windows 11 setup](docs/WINDOWS.md) for prerequisites, selective setup,
validation, and removal.

### Optional install.sh commands (Linux, or Mac stow fallback)

```bash
./install.sh niri         # Fedora/Arch: install Niri desktop and its configs
./install.sh i3           # Fedora/Debian/Arch: install i3 desktop and its configs
./install.sh install       # Stow dotfiles only
./install.sh tools         # Mac: bootstrap-mac.sh; Linux: mise tools
./install.sh fish          # Install Fish and set as login shell
./install.sh submodules    # Update git submodules
./install.sh backup        # Backup existing dotfiles only
./install.sh uninstall     # Remove stow symlinks
./install.sh restow        # Reinstall stow symlinks

./install.sh install --with-tools
./install.sh install --update-subs
./install.sh install --no-backup
./install.sh install --interactive
./install.sh install --simulate
```

The Niri command keeps unrelated user systemd units in place. If another display
manager is enabled, it stops before changing greetd and tells you to disable the
current display manager first. Existing greetd configuration is backed up before
replacement.

## 📁 Repository Structure

```
dotfiles/
├── common/              # Cross-platform configurations
│   ├── .config/
│   │   ├── claude/     # Claude IDE
│   │   ├── fish/       # Fish shell
│   │   ├── alacritty/  # Shared Alacritty keybindings
│   │   ├── ghostty/    # Ghostty terminal
│   │   ├── helix/      # Helix editor
│   │   ├── k9s/        # Kubernetes CLI
│   │   ├── kitty/      # Kitty terminal
│   │   ├── lazygit/    # Lazygit TUI
│   │   ├── mise/       # Dev tools (replaces .tool-versions)
│   │   ├── nvim/       # Neovim config (submodule)
│   │   ├── herdr/      # Herdr agent multiplexer
│   │   ├── tmux/       # Tmux multiplexer
│   │   ├── Code/       # VS Code User settings
│   │   ├── zed/        # Zed editor
│   │   ├── zellij/     # Zellij multiplexer
│   │   └── Cursor/     # Cursor editor
│   ├── .gitconfig      # Git configuration
│   └── .ideavimrc      # IntelliJ IDEA Vim config
├── macos/              # macOS-specific configurations
│   ├── .aerospace.toml # AeroSpace window manager
│   ├── .alacritty.toml # Alacritty terminal
│   ├── .skhdrc         # SKHD hotkey daemon
│   ├── .wezterm.lua    # WezTerm terminal
│   ├── .yabairc        # Yabai window manager
│   ├── .zshrc          # Zsh configuration
│   ├── .config/
│   │   ├── fish/       # Fish local overrides
│   │   ├── bettercmdtab/ # BetterCmdTab Cmd+Tab switcher (config.json)
│   │   ├── dinky/      # Dinky tiling window manager (native Spaces)
│   │   ├── flashspace/ # FlashSpace workspace manager (deprecated, see dinky)
│   │   ├── karabiner/  # Keyboard customization
│   │   ├── leader-key/ # Leader Key app
│   │   ├── poof/       # Poof text snippet expander
│   │   ├── qmk/        # QMK keyboard firmware
│   │   ├── rectangle/  # Window snapping (deprecated, see dinky)
│   │   ├── sketchybar/ # Status bar
│   │   ├── tmux/       # Tmux local overrides
│   │   ├── tuna/       # Tuna launcher (config.toml, prompts)
│   │   └── zed/        # Zed local overrides
│   ├── mailspring/     # Mailspring Kanagawa theme package (mise-linked, not stowed)
│   └── yabai.sh        # Yabai helper script
├── windows/            # Windows 11 native setup
│   ├── setup.ps1       # Safe, repeatable PowerShell/WinGet bootstrap
│   ├── packages.json   # Exact WinGet package IDs
│   ├── Microsoft.PowerShell_profile.ps1
│   └── terminal/       # Windows Terminal JSON fragment
├── linux/              # Linux-specific configurations
│   ├── .alacritty.toml # Alacritty terminal
│   ├── .config/
│   │   ├── borders/    # Border decorations
│   │   ├── foot/       # Foot terminal
│   │   ├── fuzzel/     # App launcher
│   │   ├── vicinae/    # Keyboard-driven app launcher
│   │   ├── hypr/       # Hyprland compositor
│   │   ├── i3/         # i3 window manager
│   │   ├── i3status/   # i3 status bar
│   │   ├── input-remapper-2/ # Key remapping
│   │   ├── kanata/     # Keyboard firmware
│   │   ├── kmonad/     # Keyboard remapping
│   │   ├── niri/       # Niri compositor
│   │   ├── polybar/    # Polybar status bar
│   │   ├── rofi/       # App launcher
│   │   ├── swww/       # Wallpaper daemon
│   │   ├── systemd/    # Systemd services
│   │   ├── waybar/     # Wayland status bar
│   │   └── wlogout/    # Wlogout session manager
│   └── evremap.toml    # EVKey remapping
├── docs/
│   ├── terminal-keys.md            # Ghostty / Kitty / Foot / Alacritty chords
│   ├── WINDOWS.md                  # Windows 11 setup and removal
│   ├── STOW.md                     # GNU Stow notes
│   ├── linux-omarchy-setup.md      # Selective setup on Omarchy (Linux)
│   └── (wayland / compositor helpers)
├── scripts/            # Helper scripts
│   ├── bootstrap-mac.sh          # Mac setup: mise bootstrap, no Homebrew CLI
│   ├── install-tools.sh          # Install dev tools with mise
│   ├── install-uv-tools.sh       # Install Python uv tools
│   ├── install-global-npm.sh     # Install global npm packages
│   ├── update-submodules.sh      # Update git submodules
│   ├── merge-zed-settings.sh     # Merge Zed local settings
│   ├── setup-fish-plugins.sh     # Install fish plugins
│   ├── setup-mcp-servers.sh      # Setup MCP servers
│   ├── cleanup-mise.sh           # Clean mise tool cache
│   ├── cursor.sh                 # Cursor helper
│   ├── check-stow.sh             # Validate stow setup
│   └── (platform-specific: hyprland, niri, waybar helpers)
├── install.sh           # Main installation script
├── bootstrap.sh         # Safe clone/update entry point for the one-line installer
├── bootstrap.ps1        # Windows 11 clone/update entry point
├── common/.config/mise/config.toml  # Dev tools managed by mise
├── .stow-local-ignore   # Files to ignore during stowing
└── .gitignore           # Git ignore patterns
```

## 🛠️ Manual Installation

If you prefer manual installation or want to install specific packages:

```bash
# macOS: scripts/bootstrap-mac.sh links [dotfiles]; stow is optional
# Linux: sudo apt install stow  # or equivalent for your distro

# Stow common configs (works on both OS)
stow common

# Stow OS-specific configs
stow macos   # On macOS
stow linux   # On Linux

# Unstow (remove symlinks)
stow -D common macos  # or linux
```

> 📖 **New to GNU Stow?** Read our comprehensive [Stow Documentation](docs/STOW.md) to understand how it works, why we use it, and how to test and verify your setup.

## Machine-local overrides (secrets & paths)

Some configs stay in the repo as **examples**; copy to gitignored paths on your machine:

| Tool                      | Example in repo                                                           | On your machine                                                                          |
| ------------------------- | ------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| mise                      | `common/.config/mise/config.local.example.toml`                           | `~/.config/mise/config.local.toml`                                                       |
| Zed (private AI/terminal) | `common/.config/zed/settings.local.json.example` (+ optional `macos/...`) | `~/.config/zed/settings.local.json` then run `./scripts/merge-zed-settings.sh --install` |
| tmux (palette, etc.)      | `macos/.config/tmux/local.conf.example`                                   | `~/.config/tmux/local.conf`                                                              |
| fish (extra PATH)         | `macos/.config/fish/conf.d/99-local.example.fish`                         | `~/.config/fish/conf.d/99-local.fish`                                                    |

**Security:** never commit API keys. If an OpenRouter (or other) key was ever committed, rotate it and use `config.local.toml` only.

**Neovim:** `common/.config/nvim` is a submodule — commit changes inside that repo, then update the submodule pointer here.

## 📦 Adding New Configurations

When adding new dotfiles, organize them by platform:

### Cross-platform tools (common/)

```bash
# Add to common/.config/ for tools that work on both macOS and Linux
mkdir -p common/.config/new-tool
cp ~/.config/new-tool/* common/.config/new-tool/
```

### Platform-specific tools

```bash
# macOS-specific (macos/)
mkdir -p macos/.config/macos-app
cp ~/.config/macos-app/* macos/.config/macos-app/

# Linux-specific (linux/)
mkdir -p linux/.config/linux-tool
cp ~/.config/linux-tool/* linux/.config/linux-tool/
```

### Testing configurations

```bash
# Test stowing new config
stow --simulate common  # Dry run to see what would be linked
stow common            # Actually create symlinks

# Remove if something goes wrong
stow -D common
```

## Tools

- [mise-en-place](https://github.com/jdx/mise) - The front-end to your dev env.
- [Zed](https://zed.dev/) - High-performance, multiplayer code editor with AI features
- [Cursor](https://cursor.com/) - AI-first code editor
- [Llama](https://llama.app/) - Menu bar app that runs local open models with an OpenAI-compatible API
- [Neovim](https://neovim.io/) - Hyperextensible Vim-based text editor (configured as submodule)
- [Helix](https://helix-editor.com/) - Post-modern modal text editor
- [Ghostty](https://github.com/ghostty-org/ghostty) - 👻 Fast, feature-rich, cross-platform terminal emulator (shared keys: [`docs/terminal-keys.md`](docs/terminal-keys.md))
- [tmux](https://github.com/tmux/tmux) - Terminal multiplexer
- [zellij](https://zellij.dev/) - Terminal multiplexer workspace
- [herdr](https://herdr.dev/) - Terminal workspace manager for AI coding agents
- [herdr-file-viewer](https://github.com/smarzban/herdr-file-viewer) - Git-aware read-only file viewer in a herdr split/tab
- [lazygit](https://github.com/jesseduffield/lazygit) - Simple terminal UI for git
- [hunk](https://github.com/jaredallard/hunk) - Blazing-fast git pager in Go
- [dinky](https://github.com/mikker/dinky) - Tiling on native macOS Spaces, with an accordion and a scrolling layout
- [Poof](https://github.com/mikker/Poof) - Text snippet expander driven by TOML in this repo
- [BetterCmdTab](https://bettercmdtab.app/) - Cmd+Tab replacement with live window previews and a versioned JSON config
- [SketchyBar](https://felixkratz.github.io/SketchyBar/) - Highly customizable macOS status bar
- [karabiner-elements](https://karabiner-elements.pqrs.org) - Powerful keyboard customizer for macOS
- [leader-key](https://github.com/mikker/LeaderKey.app) - Faster than your launcher
- [qmk](https://qmk.fm/) - Quantum Mechanical Keyboard firmware
- [k9s](https://k9scli.io/) - Kubernetes CLI dashboard
- [direnv](https://github.com/direnv/direnv) - Directory-specific environment variables
- [Hurl](https://hurl.dev/) - Run and Test HTTP Requests
- [jq](https://jqlang.github.io/jq/) - Command-line JSON processor
- [difftastic](https://github.com/Wilfred/difftastic) - Structural diff tool
- [just](https://github.com/casey/just) - Command runner
- [fzf](https://github.com/junegunn/fzf) - Fuzzy finder
- [bat](https://github.com/sharkdp/bat) - Cat with syntax highlighting
- [fd](https://github.com/sharkdp/fd) - Fast find alternative
- [ripgrep (rg)](https://github.com/BurntSushi/ripgrep) - Line-oriented search tool
- [Tuna](https://tunaformac.com/) - New, modern launcher for macOS
- [Kiri](https://runkiri.com/) - Fast Docker-compatible container runtime for Mac, Windows, and Linux
- [ZapFast](https://github.com/crmne/zapfast) - Fast, native WhatsApp client for macOS, Linux, and Windows
- [Mailspring](https://getmailspring.com/) - Mail client (install manually from getmailspring.com; custom Kanagawa Wave theme in [`macos/mailspring/`](macos/mailspring/README.md), linked by mise bootstrap)
- [Vicinae](https://github.com/vicinae/vicinae) - Keyboard-driven launcher for Linux
- [Marta](https://marta.sh/) - File manager
- [BetterDisplay](https://github.com/waydabber/BetterDisplay) - Unlock your displays on Mac
- [OBS](https://obsproject.com/) - Open Broadcaster Software
- [Yeti X](https://support.logi.com/hc/en-us/articles/13171603624471-Download-Yeti-X) - Blue Yeti X microphone config
- [keycastr](https://github.com/keycastr/keycastr) - Open-source keystroke visualizer
- [caffeine](https://intelliscapesolutions.com/apps/caffeine) - Prevent Mac sleep
- [Purge](https://github.com/jithin-sabu/purge-app) - Safely clear Mac caches and junk by moving items to Trash
- [f.lux](https://justgetflux.com/) - Blue light adjustment
- [git-credential-manager](https://github.com/GitCredentialManager/git-credential-manager/) - Git Credential Manager
- [EVKey](https://evkeyvn.com/) - Vietnamese Keyboard
- [Navicat Premium Lite](https://www.navicat.com/en/download/navicat-premium-lite)
- [Try Omarchy](https://github.com/themartiano/try-omarchy) - Run Omarchy desktop on Apple Silicon (hardware-accelerated VM)

### Kiri and Docker Compose

Kiri is the Docker-compatible container runtime used by this configuration. On macOS, its Docker API socket is:

```text
$HOME/.kiri/run/docker.sock
```

The macOS Zsh configuration automatically removes the old OrbStack `DOCKER_HOST` value and uses the Kiri socket when Kiri is running. After installing or starting Kiri, reload the shell configuration:

```bash
source ~/.zshrc
docker info
docker compose up
```

If an existing shell still points at the old socket, clear it explicitly and reload:

```bash
unset DOCKER_HOST
source ~/.zshrc
```

For a one-off shell or CI environment, configure the Kiri endpoint directly:

```bash
export DOCKER_HOST="unix://$HOME/.kiri/run/docker.sock"
docker compose up
```

See the [Kiri documentation](https://docs.runkiri.com/) for installation and runtime details.

## Deprecated tools

Tools no longer the primary choice (configs preserved in repo for occasional use):

- [FlashSpace](https://github.com/wojciech-kulik/FlashSpace) - Virtual workspace manager (replaced by dinky)
- [Rectangle](https://github.com/rxhanson/Rectangle) - Window snapping (replaced by dinky, turned off)
- [borders](https://github.com/FelixKratz/borders) - Window borders (dinky draws its own)
- [Raycast](https://www.raycast.com/) - Launcher (replaced by Tuna)
- [fnm](https://github.com/Schniz/fnm) - Node.js version manager (replaced by mise)
- [sourcetreeapp](https://www.sourcetreeapp.com/) - Git GUI
- [starship](https://starship.rs/) - Prompt (replaced by Pure)
- [ohmyz](https://ohmyz.sh/) - Zsh framework (replaced by Pure)
- [powerlevel10k](https://github.com/romkatv/powerlevel10k#oh-my-zsh) - Zsh theme
- [poetry](https://github.com/python-poetry/poetry) - Python packaging
- [astral-sh/rye](https://github.com/astral-sh/rye) - Python experience
- [Fig](https://fig.sh/) - Terminal autocomplete
- [iterm2](https://iterm2.com/) - Terminal emulator
- [warp](https://app.warp.dev/referral/2ENQM7) - Terminal emulator
- [pock](https://pock.app/) - Touch Bar widgets
- [httpie](https://github.com/httpie/httpie) - HTTP client
- [spectacleapp](https://www.spectacleapp.com/) - Window management
- [AltTab](https://alt-tab-macos.netlify.app/) - Windows alt-tab on macOS
- [krisp AI](https://ref.krisp.ai/u/u458fbd216) - Noise cancellation
- [ianyh/Amethyst](https://github.com/ianyh/Amethyst) - Tiling window manager
- [colima](https://github.com/abiosoft/colima) - Container runtimes
- [medis](https://github.com/luin/medis) - Redis GUI

**Configs preserved (may still be used occasionally):**

- [AeroSpace](https://github.com/nikitabobko/AeroSpace) - macOS window manager (config at `macos/.aerospace.toml`)
- [Yabai](https://github.com/koekeishiya/yabai) + [SKHD](https://github.com/koekeishiya/skhd) - macOS tiling WM (configs at `macos/.yabairc`, `macos/.skhdrc`)
- [Kitty](https://github.com/kovidgoyal/kitty) - GPU terminal (`common/.config/kitty/`, same keys as Ghostty)
- [WezTerm](https://wezfurlong.org/wezterm/) - GPU terminal (config at `macos/.wezterm.lua`)
- [Alacritty](https://alacritty.org/) - OpenGL terminal (`macos/.alacritty.toml`, `linux/.alacritty.toml`, shared `common/.config/alacritty/keys.toml`)
- [Foot](https://codeberg.org/dnkl/foot) - Wayland terminal (`linux/.config/foot/foot.ini`, same keys as Ghostty)

## 🔧 Development Tools Management

### Automated Tool Installation

The repository includes automated tool installation using [mise](https://mise.jdx.dev/):

```bash
# macOS: packages + dotfiles + tools (no Homebrew CLI)
./scripts/bootstrap-mac.sh

# Linux, or Mac helper:
./install.sh tools
./scripts/install-tools.sh
```

### Managed Tools (mise config.toml)

Development tools automatically installed by [mise](https://mise.jdx.dev/):

- **Languages**: Node.js, Python, Go, Rust, Deno, Bun, Ruby, Lua
- **CLI Tools**: ripgrep (rg), fd, bat, fzf, jq, delta, lazygit, gh, zoxide, neovim, just, hurl
- **Tooling**: ruff, black, shellcheck, shfmt, yamllint, dprint, biome, prettier
- **Formatting**: stylua, difftastic, dprint
- **Utility**: ffmpeg, usage, yq/jq, uv, ctop, aube, prek, dotnet

### Git Submodules Management

Update editor configurations (Neovim, Zed, VSCode):

```bash
# Update all submodules
./install.sh submodules

# Or use the helper script directly
./scripts/update-submodules.sh

# Update specific submodule
./scripts/update-submodules.sh update-specific nvim

# List all submodules
./scripts/update-submodules.sh list
```

### Manual Prerequisites

```bash
# mise for Linux (Mac bootstrap uses a pinned, checksum-verified binary)
curl https://mise.run | sh

# GNU Stow (Linux only; Mac gets stow via mise bootstrap)
# sudo apt install stow   # Debian/Ubuntu
# sudo pacman -S stow     # Arch
```

mise's brew manager is Apple Silicon only. Intel Macs are not supported.

### Shell Setup

Fish is the primary shell. On Mac, `mise bootstrap` installs it to `/opt/homebrew/bin/fish` and sets the login shell.

```bash
# Linux
sudo apt install fish   # or pacman/dnf equivalent
chsh -s "$(command -v fish)"

# Fisher (plugin manager) — also run by scripts/setup-fish-plugins.sh
fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher"
```

Zsh remains available via `macos/.zshrc`. Pure is not declared in bootstrap; install it only if you still use that prompt.

## 📝 Install Script Usage

### Commands

```bash
Usage: ./install.sh [install|niri|i3|uninstall|restow|tools|submodules|all|backup|fish]

Commands:
  niri        - Install Niri, related services, greetd, and Linux configs
  i3          - Install i3 and related Linux configs
  install      - Install dotfiles only (default)
  uninstall    - Remove dotfiles symlinks
  restow       - Remove and reinstall dotfiles
  tools        - Install development tools with mise
  fish         - Install Fish shell and Fisher plugin manager
  submodules   - Update git submodules
  all          - Mac: bootstrap-mac.sh; Linux: stow + tools + submodules
  backup       - Backup existing dotfiles only

Options:
  --with-tools     - Install tools along with dotfiles
  --update-subs    - Update submodules along with dotfiles
  --no-backup      - Skip backing up existing dotfiles
  --interactive    - Interactive mode with prompts for choices
  --simulate       - Dry run - show what would be done without doing it
```

### Examples

```bash
# Basic installation
./install.sh                            # Install dotfiles only
./install.sh all                         # Complete setup

# Installation with options
./install.sh install --with-tools        # Dotfiles + development tools
./install.sh install --update-subs       # Dotfiles + git submodules
./install.sh install --no-backup         # Skip existing file backup
./install.sh install --simulate          # Preview changes (dry run)

# Interactive installation
./install.sh install --interactive       # Guided installation with prompts

# Component-specific installation
./install.sh tools                       # Only install development tools
./install.sh fish                        # Only install Fish shell
./install.sh submodules                  # Only update git submodules
./install.sh backup                      # Only backup existing dotfiles

# Maintenance commands
./install.sh uninstall                   # Remove all dotfile symlinks
./install.sh restow                      # Reinstall (remove then install)
```

## 🤖 Interactive Installation

For first-time users or those who want guided installation:

```bash
./install.sh install --interactive
```

**Interactive features:**

- **Conflict detection**: Shows existing dotfiles that would be overwritten
- **Backup choices**: Ask whether to backup existing files before installation
- **Package selection**: Choose which configuration groups to install
- **Component options**: Prompt for development tools and git submodules
- **Safety confirmations**: Multiple confirmation prompts for destructive actions

**Interactive prompts include:**

- `Do you want to backup these files before installation? [Y/n]`
- `Install common (cross-platform) configurations? [Y/n]`
- `Install macos-specific configurations? [Y/n]` (or linux-specific)
- `Install development tools with mise? [y/N]`
- `Update git submodules (editor configs)? [y/N]`

## 🛡️ Backup Protection

The install script automatically backs up your existing dotfiles before installation:

- **Automatic backup**: Creates timestamped backup directory (e.g., `~/dotfiles-backup-20241201-143022`)
- **Smart detection**: Only backs up real files, not existing stow symlinks
- **Hidden files**: Backed up files start with `.` (use `ls -la backup-dir` to see them)
- **Easy restoration**: Instructions provided to restore from backup
- **Optional**: Use `--no-backup` flag to skip backup process

### Backup Coverage

The backup process protects these configurations:

- Shell configs (`.zshrc`, `.bashrc`, `.config/fish`)
- Editor configs (`.config/nvim`, `.config/helix`, `.vimrc`)
- Terminal configs (`.config/ghostty`, `.config/kitty`, `.alacritty.toml`, `.config/foot`)
- Window manager configs (`.yabairc`, `.config/i3`, `.config/hypr`, `.config/waybar`, `.config/rofi`)
- Development configs (`.gitconfig`, `.tmux.conf`, `.config/mise`)
- Multiplexer configs (`.config/herdr`, `.config/zellij`, `.config/tmux`)

## 📋 Configuration Notes

### Window Management

- **macOS**: [dinky](macos/.config/dinky/KEYS.md) for workspaces and tiling on native Spaces; Yabai + SKHD still available for tiling
- **Linux**: Supports Hyprland, i3, Niri, and other window managers

### dinky (workspaces and tiling)

Nine native Spaces, Option + first letter. Full cheat sheet: [`macos/.config/dinky/KEYS.md`](macos/.config/dinky/KEYS.md)

| `opt+` | Workspace           | Display  |
| ------ | ------------------- | -------- |
| `c`    | **C**ode            | External |
| `b`    | **B**rowser         | External |
| `t`    | **T**erminal        | External |
| `e`    | **E**mail           | External |
| `g`    | Tools (**g**ear)    | External |
| `w`    | **W**ork            | Laptop   |
| `m`    | Chat (**m**essages) | Laptop   |
| `r`    | **R**elax           | Laptop   |
| `a`    | **A**gents          | External |

`ctrl+opt+cmd+letter` moves the front window to that workspace · `ctrl+opt+cmd+hjkl` or `opt+ctrl+arrows` focus · `opt+tab` back to the previous workspace · `ctrl+←/→` previous and next · `opt+,` accordion · `opt+/` tiles.

A new window lands on its workspace's Space by rule, from the 71 app rules in `macos/.config/dinky/dinky.toml`. A window macOS restores at login is re-assigned by `assign-workspaces.sh` from the `[hooks] startup` hook, so a restart no longer leaves Slack or Mailspring on another workspace. Menu bar and HUD apps — Neat, BetterDisplay, CodexBar, Flux, Oak, Tailscale and the rest — float instead, and mail and chat are excluded from following app activation so a background sync cannot move you.

### Tuna (launcher)

Hyper = `ctrl+opt+cmd+shift` (Right-Cmd). Full cheat sheet: [`macos/.config/tuna/KEYS.md`](macos/.config/tuna/KEYS.md)

| Key                                  | Mode           |
| ------------------------------------ | -------------- |
| `cmd+space`                          | Fuzzy search   |
| `opt+space`                          | Text           |
| `hyper+space`                        | Talk (dictate) |
| hold Right-Cmd / double-tap Left-Cmd | Combo          |

Combo first letters: `e` Zen · `t` terminal · `f` Finder · `m` Mail · `n` Notes · `d` Downloads · `h` Home

Hyper first letters: `a` Amp · `b` Brave · `c` T3 Code · `d` Kiri · `e` Zen · `g` ChatGPT · `k` Activity Monitor · `m` Mailspring · `o` Oak · `r` Spotify · `s` Slack · `t` Teams · `w` Rex · `z` Delta · `return` Alacritty · `tab` Ghostty · `p` the dinky config folder · `u` reload the dinky config

### Poof (snippets)

Type a trigger, get text, anywhere. Config: [`macos/.config/poof/`](macos/.config/poof/SNIPPETS.md), symlinked as `~/.config/poof`, which Poof watches — a save applies at once.

Two semicolons, so no trigger can be reached by accident in Vim's normal mode: `;;sig` · `;;date` · `;;gst` · `;;mail`. 65 triggers: 62 across five files (email, chat, text, dev, shell), one in Poof's own sample file, and three contact details in `snippets/local.toml`, which git ignores because this repository is public.

Poof needs Accessibility, and after editing many files at once use **Reload Snippets** in its menu: the watcher can keep the old triggers in memory.

### BetterCmdTab (app switcher)

Cmd+Tab replacement: every window gets its own entry, with fuzzy search, browser-tab drill-in and live previews. Config: [`macos/.config/bettercmdtab/config.json`](macos/.config/bettercmdtab/config.json), symlinked as `~/.config/bettercmdtab` — live two-way sync, so changes in the app are written back to this repo file (the generated `schema.json` beside it is gitignored).

BetterCmdTab needs Accessibility (System Settings → Privacy & Security → Accessibility), without which the switcher does not boot; browser tabs additionally need Automation consent per browser. It is a menu-bar app with no Dock icon: launch it from `/Applications` after bootstrap. Full key reference: [bettercmdtab.app/docs](https://bettercmdtab.app/docs/configuration).

### Terminal keys

Ghostty, Kitty, Foot, and Alacritty share one keymap. Full cheat sheet: [`docs/terminal-keys.md`](docs/terminal-keys.md)

Linux uses `Ctrl+Shift+letter`. macOS uses `Cmd+letter`. `Ctrl+-` is always Neovim.

| Letter  | Remember         | Action                                            |
| ------- | ---------------- | ------------------------------------------------- |
| `-`     | toggle           | Neovim terminal (`Ctrl+-` only — never font size) |
| `c` `v` | **c**opy / paste | Clipboard                                         |
| `n`     | **n**ew          | New window                                        |
| `f`     | **f**ind         | Search                                            |
| `l`     | **l**ist files   | `cmdk -s` (recursive file picker)                 |
| `,`     | config           | Reload (not Alacritty)                            |
| `=` `-` | size             | Font: `Cmd+=/-` or `Ctrl+Shift+=/-`               |

Kanagawa Wave theme. Fish with Pure prompt (Zsh available).

### Herdr

- Config: `common/.config/herdr/config.toml` (prefix `ctrl+a`, Kanagawa theme)
- **File viewer plugin**: `herdr plugin install smarzban/herdr-file-viewer`, then `herdr server reload-config`
- Keys: `prefix+f` — viewer in a split; `prefix+shift+f` — viewer in its own tab (toggle/focus)
- Optional renderers for styled markdown/diffs/code: `glow`, `git-delta`, `bat` (see plugin `scripts/install-renderers.sh`)
- **Annotate plugin (full)**: `herdr plugin install plannotator/herdr-annotate`, then `herdr server reload-config`
- Bundles [plannotator-tui](https://github.com/plannotator/plannotator-tui) for document and agent-reply review
- Keys: `prefix+a` annotate selection; `prefix+shift+a` copy context; `prefix+alt+a` copy and archive (`prefix+ctrl+a` is reserved because prefix is `ctrl+a`); `prefix+m` manage; `prefix+o` review folder; `prefix+shift+o` review agent's last reply
- Notifications move to `prefix+y` so `prefix+o` can open document review
- Agent skill: `npx skills add plannotator/herdr-annotate --skill plannotator-tui -g`

### Editor Configuration

- **Neovim**: Minimal, fast configuration with essential features
- **Helix**: Alternative editor setup

### Karabiner Complex Modification

Change `caps_lock` to `left_control` if pressed with other keys, change `caps_lock` to `escape` if pressed alone. More on https://ke-complex-modifications.pqrs.org/

```json
{
  "description": "Change caps_lock to left_control if pressed with other keys, change caps_lock to escape if pressed alone.",
  "manipulators": [
    {
      "from": {
        "key_code": "caps_lock",
        "modifiers": { "optional": ["any"] }
      },
      "to": [
        {
          "hold_down_milliseconds": 400,
          "key_code": "left_control"
        }
      ],
      "to_if_alone": [
        {
          "key_code": "escape",
          "lazy": true
        }
      ],
      "type": "basic"
    }
  ]
}
```

### Tip

- Hide desktop icon

```sh
defaults write com.apple.finder CreateDesktop false
killall Finder
```

- Hide Dock

```sh
defaults write com.apple.dock autohide -bool true && killall Dock
defaults write com.apple.dock autohide-delay -float 1000 && killall Dock
defaults write com.apple.dock no-bouncing -bool TRUE && killall Dock
```

- Restore Dock

```sh
defaults write com.apple.dock autohide -bool false && killall Dock
defaults delete com.apple.dock autohide-delay && killall Dock
defaults write com.apple.dock no-bouncing -bool FALSE && killall Dock
```

### Leader Key / Tuna

Tuna Combo Mode replaced Leader Key. Right-Cmd is Hyper (`ctrl+opt+cmd+shift`).

- Combo: hold Right-Cmd, or double-tap Left-Cmd, then a first-letter key
- Jump to an app: `hyper+letter` (see [Tuna keys](macos/.config/tuna/KEYS.md))
- Workspaces stay on FlashSpace `opt+letter` (see [FlashSpace keys](macos/.config/flashspace/KEYS.md))

[![Hyper key + Leaderkey](https://i.gyazo.com/27f7df849ca4625e7864efb08f896e72.gif)](https://gyazo.com/27f7df849ca4625e7864efb08f896e72)

### OBS setting for Blue Yeti Microphone

- Noise Suppression

[![Image from Gyazo](https://i.gyazo.com/d56efbfb5526573702527574f6fa00c7.png)](https://gyazo.com/d56efbfb5526573702527574f6fa00c7)

- Noise Gate

[![Image from Gyazo](https://i.gyazo.com/5c21fd448eea64903b62e1faf7b2309b.png)](https://gyazo.com/5c21fd448eea64903b62e1faf7b2309b)

- Compressor

[![Image from Gyazo](https://i.gyazo.com/f96c1d8d35126cc5f259629f61eea64e.png)](https://gyazo.com/f96c1d8d35126cc5f259629f61eea64e)

### Tmux

After installing the dotfiles, you need to install tmux plugins:

1. Install TPM (Tmux Plugin Manager):

   ```bash
   git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
   ```

2. Reload tmux configuration:

   ```bash
   tmux source-file ~/.config/tmux/tmux.conf
   ```

3. Install plugins by pressing `Ctrl+a` (prefix) + `I` inside tmux

**Key Bindings:**

- **Prefix key**: `Ctrl+a` (GNU Screen style)
- **Window navigation**:
  - `Prefix + Tab` - Next window
  - `Prefix + Shift+Tab` - Previous window
- **Pane navigation**: `Prefix + h/j/k/l` (Vim-style)
- **Smart pane switching**: `Ctrl+h/j/k/l` (works with Vim splits)
- **Split panes**:
  - `Prefix + -` - Horizontal split
  - `Prefix + _` - Vertical split
- **Reload config**: `Prefix + r`
- **Edit config**: `Prefix + e`

**URL Opening:**

- **Cmd+click** (macOS) - Click URLs while holding Cmd to open in browser (no plugins needed)
- `Prefix + u` - Extract URLs with fzf and open selected URL
- `Prefix + Ctrl+u` - Copy first URL to clipboard
- Built-in terminal URL handling via terminal overrides

### Helix

- Refer to [./helix/README.md](/helix/README.md) for how to setup like my Neovim.
