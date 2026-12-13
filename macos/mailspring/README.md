# Mailspring

Mailspring is the mail client. Install it manually from
<https://getmailspring.com/> — the Homebrew cask lags behind (1.26.2 vs the
direct 2.0.x install), so `config.macos.toml` declares only the theme link
below, not the cask. Tuna (`hyper+m`, Combo `m`) and dinky workspace 4
(Email) open it.

## Custom theme: Kanagawa Wave

`packages/theme-kanagawa-wave/` is a Mailspring theme package: `package.json`
with `"theme": "ui"` plus `styles/ui-variables.less` overriding the shared
base variables. The palette matches Ghostty/tmux/Alacritty in this repo
(`common/.config/ghostty/themes/kanagawa-wave`).

mise bootstrap links it to:

```text
~/Library/Application Support/Mailspring/packages/theme-kanagawa-wave
```

## Activate (one-time, per machine)

1. Run `./scripts/bootstrap-mac.sh` (or `mise bootstrap`) so the link exists.
2. In Mailspring: Preferences → Appearance → theme → **Kanagawa Wave**.

Activation only sets `core.theme` in the local
`~/Library/Application Support/Mailspring/config.json`. That file holds
account state and is never committed or linked. The mail account itself is
set up inside Mailspring on each machine; no credentials live in this repo.

## Default mail handler (optional, one-time)

```bash
duti -s com.mailspring.mailspring mailto
```

`duti` is already installed by mise bootstrap. This makes `mailto:` links
open Mailspring.
