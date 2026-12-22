# Kitty anime splash + cosmetic setup

This directory is a self-contained record of the kitty terminal setup used
on this machine: a **fastfetch + random anime image splash** that draws
every time a new kitty window/tab opens, plus the cosmetic `kitty.conf`
tweaks (opacity, blur, cursor, tab bar) and a dark color theme. It exists so
the same setup can be reproduced on another machine.

What it looks like: `fastfetch` system info is printed on the left, and a
random image from a local folder is drawn on the right using kitty's
`icat` kitten (terminal graphics protocol) — kitty-icat style.

---

## Prerequisites (assumed already installed)

- **kitty** terminal
- **zsh** as the interactive shell, with `~/.zshrc` already in use
- **Homebrew** (used to install `fastfetch` if it's missing)
- Your own anime (or any) images to display — this repo does **not**
  include any images, since they're personal/large binary assets

This guide does not install kitty or zsh — only the splash/theme layer on
top of them.

---

## Folder structure of this repo

```
Kitty/animeTheme/
├── README.md                     <- this file
├── kitty/
│   ├── kitty.conf                <- cosmetic settings appended to ~/.config/kitty/kitty.conf
│   ├── dark-theme.auto.conf      <- color theme, copied to ~/.config/kitty/dark-theme.auto.conf
│   └── anime_fetch.sh            <- splash script, copied to ~/.config/kitty/anime_fetch.sh
├── fastfetch/
│   └── config.jsonc              <- copied to ~/.config/fastfetch/config.jsonc
├── zsh/
│   └── anime.zsh                 <- snippet appended to ~/.zshrc (sources anime_fetch.sh)
└── scripts/
    └── install.sh                <- reproduces the entire setup end-to-end
```

### Where each file ends up on a real machine

| Source (this repo) | Destination | Why |
|---|---|---|
| `kitty/kitty.conf` | appended into `~/.config/kitty/kitty.conf` | opacity/blur/cursor/tab-bar/window settings |
| `kitty/dark-theme.auto.conf` | `~/.config/kitty/dark-theme.auto.conf` | a Base2Tone dark color theme (not auto-included by default — see below) |
| `kitty/anime_fetch.sh` | `~/.config/kitty/anime_fetch.sh` | the splash script itself |
| `fastfetch/config.jsonc` | `~/.config/fastfetch/config.jsonc` | fastfetch module layout (no logo, red accents) |
| `zsh/anime.zsh` | appended into `~/.zshrc` | sources `anime_fetch.sh` on every new interactive shell |
| (none — user-supplied) | `~/Pictures/TerminalAnime/*.{png,jpg,jpeg,gif,webp}` | the image pool the splash picks from at random |

`scripts/install.sh` performs all of the copy/append steps above automatically.

---

## Full install (fresh machine)

```bash
cd /Users/nayanmonibaruah/Kitty/animeTheme
./scripts/install.sh
```

Then:

1. Drop some images into `~/Pictures/TerminalAnime/` (`.png`, `.jpg`,
   `.jpeg`, `.gif`, or `.webp`).
2. Reload your shell: `exec zsh`.
3. Open a **new** kitty window or tab — fastfetch + a random image should
   render automatically.

`install.sh` is idempotent — safe to re-run; it skips steps whose markers
(`background_blur` in `kitty.conf`, `anime_fetch.sh` in `.zshrc`) are
already present, so it won't duplicate settings.

---

## How the splash actually works

`kitty/anime_fetch.sh` is sourced from `~/.zshrc` on every interactive
shell start. It only does anything when both are true:

- `$TERM == xterm-kitty` (i.e. you're inside kitty, not some other terminal
  or a non-interactive script)
- the shell is interactive (`[[ -o interactive ]]`)

When both hold, it:

1. Sleeps 0.3s — lets kitty finish resizing to its remembered window size
   first; otherwise the resize repaint wipes out the splash.
2. Runs `fastfetch` (system info, left-aligned, using `fastfetch/config.jsonc`).
3. If `~/Pictures/TerminalAnime` contains any images, picks one at random
   and draws it in the right half of the window with:
   ```bash
   kitty +kitten icat --align right --place "${img_w}x${lines}@$((cols - img_w))x0" "$pick"
   ```
   using kitty's built-in terminal graphics kitten (`icat`), not an external
   image viewer.

Because this only runs on shell *start*, it appears once per new
window/tab — not on every prompt.

---

## Notes on the color theme

`dark-theme.auto.conf` is a Base2Tone "Field Dark" theme (teal/green
duotone). On this machine it currently sits in `~/.config/kitty/` but is
**not** wired up via an `include` line in `kitty.conf` — kitty's
`kitten themes` tool normally manages an `include current-theme.conf` line
automatically when you pick a theme interactively. If you want it active,
either run:

```bash
kitty +kitten themes
```

and select a theme (this rewrites the include for you), or manually add to
the bottom of `~/.config/kitty/kitty.conf`:

```
include dark-theme.auto.conf
```

---

## Other cosmetic settings included

From `kitty/kitty.conf`:

- `font_family` — JetBrainsMono Nerd Font Mono (Regular)
- `background_opacity 0.85` + `background_blur 40` — translucent, blurred background (macOS only)
- `hide_window_decorations yes` — no titlebar
- `cursor_shape beam`, `cursor_blink_interval -1` (no blink), `cursor_trail 3`
- `tab_bar_style slant`, `tab_bar_edge top`
- `macos_option_as_alt yes` — Option key behaves like Alt
- `allow_remote_control yes` — needed for scripting kitty (e.g. the LeetCode
  and Codeforces OS-window launchers elsewhere in this repo)
