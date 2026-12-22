# Codeforces + Neovim setup

Companion to `../leetcode/`, same idea: this repo is the source of truth for
config that gets deployed (by `scripts/install.sh`) into real config
locations — `~/.config/nvim/`, `~/.config/kitty/kitty.conf`, `~/.zshrc`.

Unlike LeetCode, there's no mature all-in-one Neovim plugin for Codeforces.
So this setup is two pieces instead of one:

1. **[cf-tool](https://github.com/xalanq/cf-tool)** — a CLI that does the
   actual work: login, fetching samples, local testing, submitting.
2. **`nvim/codeforces.lua`** — a thin wrapper that exposes cf-tool
   subcommands as `:CF*` Neovim commands + `<leader>cf` keymaps, running them
   in a terminal split. It has no plugin dependencies of its own.

Target language: **Java**, via `~/.cf/template/Main.java`.

## Prerequisites

- kitty
- Neovim ≥ 0.9 with LazyVim/lazy.nvim
- Java (`java`/`javac`) — already present on this machine via `openjdk@21`
- Rosetta 2 — cf-tool has no native arm64 macOS release, only an amd64 one;
  it runs fine under Rosetta (already enabled on this machine)

## Deployment mapping

| Source | Destination |
|---|---|
| `templates/Main.java` | `~/.cf/template/Main.java` |
| `nvim/codeforces.lua` | `~/.config/nvim/lua/plugins/codeforces.lua` |
| `kitty/codeforces.conf` | appended to `~/.config/kitty/kitty.conf` |
| `zsh/codeforces.zsh` | appended to `~/.zshrc` |
| cf-tool binary (GitHub release) | `~/.local/bin/cf` |

`scripts/install.sh` does all of the above and is safe to re-run — appends
are guarded by `grep -q` sentinel checks, same pattern as `../leetcode`.

## Setup

```sh
scripts/install.sh                   # deploy everything, install cf-tool
scripts/set-codeforces-session.sh    # login + register the java template
scripts/verify-login.sh              # sanity check
```

`scripts/set-codeforces-session.sh` walks you through cf-tool's own
interactive `cf config` menu. This can't be fully scripted: Codeforces'
submit form has a language dropdown whose option values (the id cf-tool must
send) can vary, so you pick "Java" from the live list cf-tool shows you
rather than this repo hardcoding a possibly-wrong id. This mirrors
`../leetcode`'s manual-cookie-paste step — one unavoidable manual step for
auth/setup, scripted everywhere else.

See `docs/QUICKSTART.md` for the full command reference.
