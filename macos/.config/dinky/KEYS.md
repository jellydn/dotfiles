# dinky keys

Workspaces are **native Spaces**, numbered 1-8. Switching is **Option + the first letter**,
assigning the front window is the same letter with **Ctrl+Opt+Cmd** — the same keys
FlashSpace used (see `../flashspace/KEYS.md`).

```
              opt + letter  →  switch workspace
      ctrl + opt + cmd + letter  →  move the front window there
```

## Workspaces

External 4K (`S24R35xFZ`) — focused work:

| Key | Workspace | Apps (new windows land here) |
| --- | --- | --- |
| `opt+c` | **C**ode | VS Code Insiders, Zed Preview, Xcode-beta, Waku, Codiff |
| `opt+b` | **B**rowser | Brave, Zen, Chrome, Safari, Ladybird |
| `opt+t` | **T**erminal | Ghostty, Alacritty, Rex, Terminal, Termius |
| `opt+e` | **E**mail | Canary Mail, Mail |
| `opt+g` | Tools | Kiri, Notes, Navicat, ChatGPT Classic, Vial, Karabiner, Preview, Headlamp, PHP Monitor, FileZilla, Calendar, Reminders, LibreOffice, Excel, TextEdit, Dictionary, Font Book, Freeform, The Unarchiver, Activity Monitor, Disk Utility, Console, System Information, App Store, Passwords, AirPort Utility, Audio MIDI Setup, ColorSync, Digital Color Meter, Bluetooth File Exchange, Image Capture |

Laptop (`Built-in Retina Display`) — comms and downtime. While the lid is closed these
fall back to the main display:

| Key | Workspace | Apps |
| --- | --- | --- |
| `opt+w` | **W**ork | Slack, Teams |
| `opt+m` | Chat | Telegram, Messages, FaceTime, Phone, Contacts |
| `opt+r` | **R**elax | Discord, Spotify, Music, TV, Podcasts, News, Books |

Coding agents, on the external display next to the work ones:

| Key | Workspace | Apps |
| --- | --- | --- |
| `opt+a` | **A**gents | Amp, Delta, T3 Code, ChatGPT/Codex, Grok Bot, Orca (by name, once installed) |

Floating: Finder, System Settings, dialogs, QEMU and anything that cannot go full screen.

## Other

| Key | Action |
| --- | --- |
| `ctrl+opt+cmd+h/j/k/l` | Focus left / down / up / right |
| `opt+h/j/k/l` | Focus left / down / up / right (shorter) |
| `opt+shift+h/j/k/l` | Move window in the layout tree |
| `ctrl+←` / `ctrl+→` | Previous / next workspace on this display |
| `opt+tab` | Back to the previous workspace |
| `opt+shift+n` | Send window to the next display |
| `opt+,` / `opt+/` | Accordion / tiling layout |
| `opt+f` | Fullscreen within the workspace |
| `opt+shift+f` | Float / tile the window |
| `opt+-` / `opt+=` | Shrink / grow |
| `opt+shift+;` | Service mode: `h/j/k/l` joins, `r` flattens, `esc` exits |

`opt+letter` swallows the Option-letter characters, as FlashSpace did. Set
`[modifiers] alt = 'left'` in `dinky.toml` to keep right Option for typing.

## Differences from FlashSpace

- No workspace switcher overlay and no Space Control grid; `opt+tab` goes back one
  workspace instead of opening a list.
- Apps are not hidden per workspace. A window goes to its workspace when it opens
  (`[[rules]]` in `dinky.toml`); afterwards use the assign key.
- Mission Control's Space strip is the real state: one native Space per workspace.

Config: `macos/.config/dinky/dinky.toml`, linked as `~/.config/dinky`.
