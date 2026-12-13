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

| Key | Opens       | Remember                          |
| --- | ----------- | --------------------------------- |
| `e` | Zen         | brows**e**r                       |
| `t` | Ghostty     | **t**erminal (app may be missing) |
| `f` | Finder      | **f**iles                         |
| `m` | Mailspring  | **m**ail                          |
| `n` | Notes       | **n**otes                         |
| `d` | ~/Downloads | **d**ownloads                     |
| `h` | ~           | **h**ome                          |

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
