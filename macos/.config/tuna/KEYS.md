# Tuna keys

Tuna is the launcher. dinky is workspaces (`opt+letter`). Do not mix them.

```
Hyper  =  ctrl + opt + cmd + shift   (Right-Cmd is mapped to Hyper)
Combo  =  hold Right-Cmd   or   double-tap Left-Cmd
```

## Modes

| Key                                    | Mode  | Remember               |
| -------------------------------------- | ----- | ---------------------- |
| `cmd+space`                            | Fuzzy | Spotlight-style search |
| `opt+space`                            | Text  | type / calc / convert  |
| `hyper+space`                          | Talk  | dictate                |
| hold Right-Cmd, or double-tap Left-Cmd | Combo | Leader Key sequences   |

## Combo (after the Combo trigger)

First letter of the thing:

| Key | Opens            | Remember                          |
| --- | ---------------- | --------------------------------- |
| `e` | Zen              | brows**e**r                       |
| `t` | Ghostty          | **t**erminal (app may be missing) |
| `f` | Finder           | **f**iles                         |
| `m` | Mailspring       | **m**ail                          |
| `n` | Notes            | **n**otes                         |
| `d` | ~/Downloads      | **d**ownloads                     |
| `h` | ~                | **h**ome                          |
| `w` | Window group     | **w**indow moves (see below)      |
| `a` | Amp              | **a**mp                           |
| `b` | Brave            | **b**rave                         |
| `c` | Claude Duet      | **c**laude                        |
| `g` | ChatGPT          | **G**PT                           |
| `k` | Activity Monitor | tas**k**                          |
| `l` | Alacritty        | a**l**acritty                     |
| `o` | Oak              | **O**ak                           |
| `r` | Spotify          | **r**adio                         |
| `s` | Slack            | **s**lack                         |
| `u` | Teams            | no free letter left; near `t`     |
| `x` | Rex              | re**x**                           |
| `y` | Chrome Canary    | canar**y**                        |
| `z` | Delta            | **z**ed's agent                   |

Same apps as the `hyper+letter` hotkeys below, with the same tricks where the
letter was free (`g`, `k`, `r`, `z`). `t`/`d`/`w`/`m` were already taken in
Combo, so Teams, Rex and Chrome Canary use `u`, `x` and `y`.

## Combo: window (`w`)

Hold Right-Cmd, press `w`, then the keys below. Tuna's built-in window actions
move the front window — Rectangle is not needed (or installed) for these. The
`1`/`2`/`3` layout matches the old Leader Key window group.

| Key                         | Moves the window to                |
| --------------------------- | ---------------------------------- |
| `w 1`                       | Maximize                           |
| `w 2 1` / `w 2 2`           | Left half / Right half             |
| `w 2 7` / `w 2 8`           | Top-left / Top-right quarter       |
| `w 2 9` / `w 2 0`           | Bottom-left / Bottom-right quarter |
| `w 3 1` / `w 3 2` / `w 3 3` | First / Center / Last third        |
| `w 3 9` / `w 3 0`           | First / Last two-thirds            |
| `w c`                       | Center (keeps size)                |
| `w a`                       | Center at 75% width/height         |
| `w t` / `w b`               | Top half / Bottom half             |
| `w h`                       | Maximize height                    |
| `w r`                       | Restore previous frame             |
| `w n` / `w p`               | Next / Previous display            |

Not copied from Rectangle: larger/smaller (`ctrl+opt+=` / `ctrl+opt+-`) have no
Tuna native action, and the todo keys were off. On a dinky-tiled window dinky
pulls the frame back within seconds; these keys stick on floating windows.

## Hyper + key (jump to an app)

Mostly the first letter. Collisions use a nearby letter. No binding uses a letter dinky
holds with `opt`, so the two never meet.

| Key            | Opens            | Remember            |
| -------------- | ---------------- | ------------------- |
| `hyper+a`      | Amp              | **a**mp             |
| `hyper+b`      | Brave            | **b**rave           |
| `hyper+c`      | T3 Code (Beta)   | **c**ode            |
| `hyper+d`      | Kiri             | **d**ocker          |
| `hyper+e`      | Zen              | brows**e**          |
| `hyper+g`      | ChatGPT          | **G**PT             |
| `hyper+k`      | Activity Monitor | tas**k**            |
| `hyper+m`      | Mailspring       | **m**ail            |
| `hyper+o`      | Oak              | **O**ak             |
| `hyper+r`      | Spotify          | **r**adio / relax   |
| `hyper+s`      | Slack            | **s**lack           |
| `hyper+t`      | Microsoft Teams  | **t**eams           |
| `hyper+w`      | Rex              | **w**ork shell      |
| `hyper+z`      | Delta            | **z**ed's agent     |
| `hyper+return` | Alacritty        | enter a shell       |
| `hyper+tab`    | Ghostty          | **tab** for a shell |

## dinky (workspaces and tiling)

| Key       | Does                                                                     |
| --------- | ------------------------------------------------------------------------ |
| `hyper+p` | Opens `~/.config/dinky` in Finder — `dinky.toml` and `KEYS.md` sit there |
| `hyper+u` | `dinky reload-config`, headless                                          |

dinky already reloads the moment you save `dinky.toml`; `hyper+u` reapplies it without
touching the file. Both are shell commands through Tuna, so they also work when dinky is
stopped: the CLI reports the failure instead of forcing anything.

## vs dinky

| Want                       | Use                          |
| -------------------------- | ---------------------------- |
| Switch the **space**       | dinky `opt+c` / `opt+b` / …  |
| **Open** one app right now | Tuna Combo or `hyper+letter` |
| Search anything            | Tuna `cmd+space`             |

Config is `macos/.config/tuna/config.toml`, live through `~/.config/tuna`. After edits:
`tuna config reload`.
