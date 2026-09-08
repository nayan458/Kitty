# LeetCode Quick Start Guide

Assumes setup is already done (see [../README.md](../README.md)) and you're
logged in (`../scripts/verify-login.sh` shows both tools authenticated).

---

## Launching

| Action | Command |
|---|---|
| New kitty OS window straight into leetcode.nvim | press `kitty_mod+l` |
| Open leetcode.nvim from an existing terminal | `lcvim` |
| Open leetcode.nvim manually | `nvim -c "Leet"` |
| Use the CLI | `lc <command>` (alias for `leetcode <command>`) |

---

## leetcode.nvim — commands

| Command | Action |
|---|---|
| `:Leet` | Open the problem list |
| `:Leet list` | Reopen the problem list explorer |
| `:Leet lang` | Change language for the current problem |
| `:Leet run` | Run your solution against sample test cases |
| `:Leet submit` | Submit your solution |
| `:Leet console` | Toggle the console/output split |
| `:Leet tabs` | Switch between open problem/console tabs |
| `:Leet menu` | Open the leetcode.nvim command menu |

Typical flow:
```
kitty_mod+l                -> opens Neovim straight into the problem list
<CR> on a problem           -> opens description + empty solution file
(write your code)
:Leet run                   -> test against sample cases
:Leet submit                -> submit to LeetCode
```

Solutions are cached locally under `~/.local/share/nvim/leetcode`.

Default language is set in `nvim/leetcode.lua` → `opts.lang` (currently
`python3`). Change it there for a global default, or per-problem with
`:Leet lang`.

---

## leetcode-cli — commands

| Command | Action |
|---|---|
| `lc list` | List problems |
| `lc list -q eD` | Filter: easy (`e`) + done (`D`) |
| `lc show <id>` | Show a problem by id |
| `lc show <id> -g` | Generate a solution file for that problem |
| `lc show <id> -gx` | Generate + open in `$EDITOR` |
| `lc test <file>` | Run local tests against sample cases |
| `lc submit <file>` | Submit a solution file |
| `lc star <id>` | Star/favorite a problem |
| `lc user` | Show currently logged-in user |
| `lc config -a` | Show all current config |
| `lc config code:lang <lang>` | Set default language (e.g. `python3`, `golang`, `java`) |

Typical flow:
```bash
lc list -q eD              # browse easy problems, see which are done
lc show 1 -gx               # generate + open "Two Sum" in your editor
# edit and save
lc test solutions/1.two-sum.js
lc submit solutions/1.two-sum.js
```

---

## Session management

| Task | Command |
|---|---|
| Log in for the first time | `../scripts/set-leetcode-session.sh` |
| Check if you're still logged in | `../scripts/verify-login.sh` |
| Session expired / switch accounts | `../scripts/reset-leetcode-session.sh` |

You'll know a session expired when either tool errors with something like
"cookie may have expired" or "session expired, please login again" — just
run the reset script and paste a fresh cookie (see
[../README.md](../README.md#logging-in--where-the-cookie-comes-from) for how
to get it from DevTools).

---

## Config file locations (for future tweaks)

- Neovim plugin spec (live copy): `~/.config/nvim/lua/plugins/leetcode.lua`
- Kitty keybinding (live copy): `~/.config/kitty/kitty.conf` (search `LeetCode`)
- Shell aliases (live copy): `~/.zshrc` (search `LeetCode shortcuts`)
- leetcode.nvim session cookie: `~/.cache/nvim/leetcode/cookie`
- leetcode-cli session: `~/.lc/leetcode/user.json`
- leetcode-cli general config: `~/.lc/leetcode/` (`lc config -a` to view)

This `Kitty/leetcode/` directory holds the **source-of-truth copies** used
to reproduce the setup elsewhere — editing the live files above won't update
these copies automatically (and vice versa), so if you make a change you
want to keep, copy it back here too.
