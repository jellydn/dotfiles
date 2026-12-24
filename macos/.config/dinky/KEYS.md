# dinky keys

Workspaces are **native Spaces**, numbered 1-9. Switching is **Option + the first letter**,
assigning the front window is the same letter with **Ctrl+Opt+Cmd** — the same keys
FlashSpace used (see `../flashspace/KEYS.md`).

```
              opt + letter  →  switch workspace
      ctrl + opt + cmd + letter  →  move the front window there
```

## Workspaces

External 4K (`S24R35xFZ`) — focused work:

| Key     | Workspace    | Apps (new windows land here)                                                                                                                                                                                                                                                                                                                                                                        |
| ------- | ------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `opt+c` | **C**ode     | VS Code Insiders, Zed Preview, Xcode-beta, Waku, Codiff                                                                                                                                                                                                                                                                                                                                             |
| `opt+b` | **B**rowser  | Brave, Zen, Chrome, Safari, Ladybird                                                                                                                                                                                                                                                                                                                                                                |
| `opt+t` | **T**erminal | Ghostty, Alacritty, Rex, Terminal, Termius                                                                                                                                                                                                                                                                                                                                                          |
| `opt+e` | **E**mail    | Mailspring, Mail                                                                                                                                                                                                                                                                                                                                                                                    |
| `opt+g` | Tools        | Kiri, Notes, Navicat, ChatGPT Classic, Vial, Karabiner, Preview, Headlamp, PHP Monitor, FileZilla, Calendar, Reminders, LibreOffice, Excel, TextEdit, Dictionary, Font Book, Freeform, The Unarchiver, Activity Monitor, Disk Utility, Console, System Information, App Store, Passwords, AirPort Utility, Audio MIDI Setup, ColorSync, Digital Color Meter, Bluetooth File Exchange, Image Capture, Hex, Llama, Deskflow, ProtonVPN, Exodus, FolderLens, Retone, Xteink Desktop, Xteink Unlocker, Purge, ZapFast, Raspberry Pi Imager, SF Symbols, Pearcleaner, Karabiner-EventViewer |

Laptop (`Built-in Retina Display`) — comms and downtime. While the lid is closed these
fall back to the main display:

| Key     | Workspace | Apps                                               |
| ------- | --------- | -------------------------------------------------- |
| `opt+w` | **W**ork  | Slack, Teams                                       |
| `opt+m` | Chat      | Telegram, Messages, FaceTime, Phone, Contacts      |
| `opt+r` | **R**elax | Discord, Spotify, Music, TV, Podcasts, News, Books, RetroArch |

Coding agents, on the external display next to the work ones:

| Key     | Workspace  | Apps                                                                         |
| ------- | ---------- | ---------------------------------------------------------------------------- |
| `opt+a` | **A**gents | Amp, Delta, T3 Code, ChatGPT/Codex, Grok Bot, Claude Duet, Orca (by name, once installed) |

Floating: Finder, System Settings, dialogs, QEMU and anything that cannot go full screen.
Floating windows keep whatever frame they have; dinky does not reset it.

## Other

| Key                    | Action                                                   |
| ---------------------- | -------------------------------------------------------- |
| `ctrl+opt+cmd+h/j/k/l` | Focus left / down / up / right                           |
| `opt+ctrl+←/↓/↑/→`     | Focus the same way with arrows                           |
| `opt+h/j/k/l`          | Focus left / down / up / right (shorter)                 |
| `opt+shift+h/j/k/l`    | Move window in the layout tree                           |
| `ctrl+←` / `ctrl+→`    | Previous / next workspace on this display                |
| `opt+tab`              | Back to the previous workspace                           |
| `opt+shift+n`          | Send window to the next display                          |
| `opt+,` / `opt+/`      | Accordion / tiling layout                                |
| `opt+f`                | Fullscreen within the workspace                          |
| `opt+shift+f`          | Float / tile the window                                  |
| `opt+-` / `opt+=`      | Shrink / grow                                            |
| `opt+shift+;`          | Service mode: `h/j/k/l` joins, `r` flattens, `esc` exits |

`opt+letter` swallows the Option-letter characters, as FlashSpace did. Set
`[modifiers] alt = 'left'` in `dinky.toml` to keep right Option for typing.

## Mouse

| Action                        | What happens                             |
| ----------------------------- | ---------------------------------------- |
| Drag a tile's edge            | Resize it                                |
| Drag a tile onto another tile | Swap the two                             |
| Drop with `split-trigger`     | Split instead of swap (`off` by default) |

Dinky owns the frame of every tiled window, so free mouse positioning does not
work there: a move is reverted within about three seconds.

Floating windows are different. They sit outside the tiling tree, so dinky leaves
their frames alone and any app may move or resize them. That is the case for a
tool such as Moves; it is not installed, because dinky's own drag covers tiled
windows and the remaining floating windows do not need free positioning.

## Differences from FlashSpace

- No workspace switcher overlay and no Space Control grid; `opt+tab` goes back one
  workspace instead of opening a list.
- Apps are not hidden per workspace. A window goes to its workspace when it opens
  (`[[rules]]` in `dinky.toml`); afterwards use the assign key.
- Mission Control's Space strip is the real state: one native Space per workspace.

Config: `macos/.config/dinky/dinky.toml`, linked as `~/.config/dinky`.

## Assignments after a restart

dinky runs a `[[rules]]` command once, when a window first appears. macOS restores
app windows at login before dinky has read the windows, so a restored window
never sees its rule and keeps whatever Space macOS gave it. That is why Slack or
Mailspring used to turn up on another workspace after a restart.

`[hooks] startup` runs `assign-workspaces.sh`, which reads the workspace rules
from `dinky.toml` and moves only the windows that are on the wrong workspace. It
makes five passes over the first minute, so apps that login items start late are
included. Every move lands in `~/Library/Logs/dinky-assign.log`:

```sh
tail -5 ~/Library/Logs/dinky-assign.log
dinky list-windows --all --format '%{workspace}%{tab}%{app-name}%{newline}' | sort -n
```

Because it enforces the declared workspace, a window moved by hand goes back to
its rule's workspace the next time dinky starts. Change the rule, not the window.

## When something looks broken

**A window is on the wrong workspace after a restart.** The startup report in
`~/Library/Logs/dinky-assign.log` names each window it moved and which pass did
it. No file at all means the hook did not run: check that
`~/.config/dinky/assign-workspaces.sh` is executable and that `dinky doctor`
still parses the `[hooks]` table.

**A workspace switch reports success but nothing moves.** The log
(`~/Library/Logs/dinky.log`) then shows `gave up on Space N; waiting for pending
Space N`: one switch never landed and the rest queue behind it. Quit and reopen
dinky; the pending state is in memory only. `dinky doctor` stays clean throughout.

**The workspace changes by itself.** That is `follow-app-activation` obeying an app
that activated in the background, not a stray keypress. The log names it, for
example `activate Mailspring: followed workspace 1 -> 4`. To stop one app doing
it, name its bundle ID:

```toml
[follow-app-activation]
enabled = true
exclude-apps = ['com.mailspring.mailspring']
```

An excluded app then keeps its windows where they are, and Cmd-Tab to it no
longer switches Space.

## Apps that do not pull the workspace

Excluded from `follow-app-activation`: Mailspring, Mail, Slack, Teams, Telegram
and Messages, because a background sync activating them moved the workspace with
no key pressed; and every menu bar app in the floating list (Neat, Oak,
BetterDisplay, CodexBar, Flux, Tailscale, GoTiengViet, lghub, keybinder, Poof,
dinky, Rectangle, Tuna), because clicking such an icon is not a request for a
workspace. Following Neat switched 6 -> 1 mid-click and hid its panel, which made
it flash and never appear. Their windows still tile on their own
workspace; Cmd-Tab to one now shows only its menu bar until you switch there
yourself with `opt+<letter>`.

## Floating windows

These never take part in a layout: menu bar and HUD apps, whose panels are made
to be glanced at and dismissed. A `layout floating` rule decides before the
window is placed, so it never tiles even for a moment.

Finder · System Settings · Neat · BetterDisplay · CodexBar · Flux · Oak ·
Tailscale · GoTiengViet · lghub · keybinder · Poof · dinky · Rectangle · Tuna ·
BetterCmdTab · CalmMouse · Plex Media Server

FlashSpace floated only Finder, System Settings, FlashSpace and Tuna; the rest
are menu bar agents (`LSUIElement`) found on this machine.

**Not floated on purpose:** Hex and Llama. They are `LSUIElement` too, but their
windows are real workspaces that benefit from tiling. Add the same rule to float
one:

```toml
[[rules]]
app-id = 'anomaly.hex'
run = 'layout floating'
```

## Neat, still open

Neat 0.0.65 is an early Electron build whose panel closes right after it opens,
so a click on its icon flashes and focus falls back to the previous app. Recorded
here so the same investigation is not repeated:

- **Neat holds no window when idle.** Both `dinky list-windows --app-bundle-id
com.electron.neat` and System Events report none, so there is nothing on another
  Space for dinky to have misplaced.
- **Dinky does not manage it.** The log shows `activate Neat: not followed,
excluded by config`, and no Neat window was ever listed, so dinky neither tiles
  nor moves it.
- **Cause not established.** Either the panel closes itself on blur, or another
  app takes focus in the same instant. The deciding test is `dinky enable off`
  for one click, then `dinky enable on`.
