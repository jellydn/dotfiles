# Poof snippets

Poof expands a typed trigger into text, system-wide. Config lives here and is
symlinked as `~/.config/poof`. Poof watches the directory, so a save applies at
once — no reload command.

```
;;sig⏎   →  Best regards,
          Dung Huynh
```

**Delimiter mode is on**: a trigger expands when you press space, return or tab
after it. Poof deletes the trigger, inserts the replacement, and keeps your
delimiter. Use **Return** for block snippets and **Space** for one-liners, so no
stray space lands at the end of a block.

Triggers are case-sensitive (Poof's default), so `;;OK` never fires for `;;ng`.
Unknown `{{tokens}}` are left as typed, which is why `;;dk` can contain
`{{.Names}}` for docker.

## Files

| File | Holds |
| --- | --- |
| `snippets/email.toml` | greetings, sign-offs, Simplified Technical English email sentences |
| `snippets/chat.toml` | chat replies and one-liners |
| `snippets/text.toml` | dates, time, UUID, clipboard, symbols |
| `snippets/dev.toml` | code blocks, fences, links, tables |
| `snippets/shell.toml` | git, docker, rg, tmux |

Poof reads every `.toml` under this directory, including subdirectories, so
adding a file needs no registration. A duplicate trigger is reported in
Settings and the later file wins.

## Triggers

**Email** — `;;hi` `;;hlo` `;;br` `;;kr` `;;ch` `;;sig` `;;fy` `;;ap` `;;sch` `;;att`
`;;lm` `;;dec` `;;nw` `;;thx`

**Chat** — `;;ng` `;;ty` `;;np` `;;omw` `;;bbl` `;;afk` `;;gon` `;;awa`
`;;1m` `;;eta` `;;brb` `;;sry` `;;ping`

**Text** — `;;date` `;;time` `;;now` `;;uuid` `;;clip` `;;td` `;;emd` `;;ar` `;;ck` `;;xx`
`;;sh` `;;deg`

**Dev** — `;;log` `;;try` `;;asy` `;;fx` `;;cb` `;;cbts` `;;cbsh` `;;cmd` `;;lnk`
`;;tbl`

**Shell** — `;;curl` `;;gst` `;;gd` `;;gds` `;;gl` `;;gc` `;;rg` `;;tma` `;;dk` `;;dl`
`;;co` `;;pj`

## Why double semicolon

Two characters, so a trigger cannot collide with anything one `;` can mean.
In Vim's normal mode a single `;` is the built-in repeat-for-f/t motion, and a
trigger fires as soon as a delimiter follows the full trigger text — `;;` means
the accident needs both semicolons in a row, which no motion does.

Checked against the editor, not guessed: `~/.config/nvim` has no `;` or `,`
mapping in any mode, and its leader is space. In C and JS, `for (;;)` is the
closest thing to a false positive: the `)` breaks the suffix match.

## Reloading

The directory watcher usually applies a save at once. After a bulk change — a
rewrite of every file, or files moved out of the directory — it can miss events
and keep the previous triggers in memory. The symptom is an old trigger still
expanding, or a stray character left behind because the stale trigger was one
shorter than what you typed.

Fix: **Reload Snippets** from the menu bar item, or quit and reopen Poof.

## Permission

Poof needs **Accessibility** to watch keys and paste text. Without it a trigger
is typed literally and nothing happens. System Settings → Privacy & Security →
Accessibility.

## Adding one

```toml
[[snippets]]
trigger = ";;xx"
replace = "text, with {{cursor}} where the cursor goes"
description = "What it is for"
```

Optional keys: `description`, `case_sensitive` (default `true`), `disabled = true`.
