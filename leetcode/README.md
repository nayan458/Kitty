# LeetCode + Kitty + Neovim setup

This directory is a self-contained record of everything that was installed
and configured to solve LeetCode problems from **kitty** and **Neovim**
(LazyVim). It exists so the same setup can be reproduced on another machine
(or by another person) without re-discovering the same gotchas.

Two tools were set up, both sharing one LeetCode login:

| Tool | Where it runs | What it's for |
|---|---|---|
| **leetcode.nvim** | inside Neovim | full in-editor workflow: browse, read description, write solution, run tests, submit |
| **leetcode-cli** | kitty shell | quick terminal browsing/testing/submitting without opening an editor |

See **[docs/QUICKSTART.md](docs/QUICKSTART.md)** for day-to-day usage
commands once everything is installed.

---

## Prerequisites (assumed already installed)

- **kitty** terminal
- **Neovim** (>= 0.9) set up with **LazyVim** / lazy.nvim, i.e. it auto-loads
  plugin specs from `~/.config/nvim/lua/plugins/*.lua`
- **Node.js + npm** on `PATH` (via nvm, fnm, volta, or system install)

This guide does **not** install kitty, Neovim, or Node — only the LeetCode
layer on top of them.

---

## Folder structure of this repo

```
Kitty/leetcode/
├── README.md                       <- this file
├── docs/
│   └── QUICKSTART.md               <- day-to-day usage guide + command tables
├── nvim/
│   └── leetcode.lua                <- goes to ~/.config/nvim/lua/plugins/leetcode.lua
├── kitty/
│   └── leetcode.conf                <- snippet appended to ~/.config/kitty/kitty.conf
├── zsh/
│   └── leetcode.zsh                 <- snippet appended to ~/.zshrc
└── scripts/
    ├── install.sh                   <- reproduces the entire setup end-to-end
    ├── set-leetcode-session.sh      <- interactive: paste cookie, log in to BOTH tools
    ├── reset-leetcode-session.sh    <- interactive: clear + optionally re-enter session
    └── verify-login.sh              <- checks both tools are actually authenticated
```

### Where each file ends up on a real machine

| Source (this repo) | Destination | Why |
|---|---|---|
| `nvim/leetcode.lua` | `~/.config/nvim/lua/plugins/leetcode.lua` | LazyVim auto-loads any `.lua` file here as a plugin spec |
| `kitty/leetcode.conf` | appended into `~/.config/kitty/kitty.conf` | adds the `kitty_mod+l` launcher keybinding |
| `zsh/leetcode.zsh` | appended into `~/.zshrc` | adds `lc` / `lcvim` shell aliases |
| (none — global npm install) | npm global packages dir | installs the `leetcode` CLI binary |
| (none — plugin manager) | `~/.local/share/nvim/lazy/leetcode.nvim/` | leetcode.nvim + its deps (telescope.nvim, plenary.nvim, nui.nvim), installed by lazy.nvim |
| (none — treesitter) | `~/.local/share/nvim/site/parser/html.so` | HTML treesitter parser leetcode.nvim needs to render problem descriptions |

`install.sh` performs all of the copy/append/install steps above automatically.

---

## What gets installed, and why

1. **`leetcode.nvim`** (GitHub: `kawre/leetcode.nvim`) — installed as a
   lazy.nvim plugin. Requires:
   - `nvim-telescope/telescope.nvim` — problem picker UI
   - `nvim-lua/plenary.nvim` — utility library telescope/leetcode.nvim depend on
   - `MunifTanjim/nui.nvim` — UI components (popups, layout)
   - the **HTML treesitter parser** (`:TSInstall html`) — problem descriptions
     are rendered from LeetCode's HTML, so this parser is required at
     first-run or the plugin fails silently on descriptions.
2. **`leetcode-cli`** (npm package `leetcode-cli`) — installed globally
   (`npm install -g leetcode-cli`). Pulls in ~215 transitive packages
   (older CLI, several deprecation warnings from npm are expected/harmless).

---

## Full install (fresh machine)

```bash
cd /Users/nayanmonibaruah/Kitty/leetcode
./scripts/install.sh
exec zsh                              # reload shell for the new aliases
./scripts/set-leetcode-session.sh     # log in (see below)
./scripts/verify-login.sh             # confirm both tools are authenticated
```

`install.sh` is idempotent — safe to re-run; it skips steps that are already
in place (won't duplicate keybindings/aliases, won't reinstall if already present).

---

## Logging in — where the cookie comes from

Both tools authenticate via **browser session cookies**, not a username/password
login flow (LeetCode's API doesn't support CLI password login well, especially
for accounts using Google/GitHub sign-in). You retrieve the cookie once from
your browser and both tools reuse it:

1. Log into `https://leetcode.com` in your browser.
2. Open **DevTools → Application tab** (Chrome) or **Storage tab** (Firefox).
3. **Cookies → `https://leetcode.com`**.
4. Copy the values of:
   - `csrftoken`
   - `LEETCODE_SESSION`
5. Run `./scripts/set-leetcode-session.sh` and paste both values when prompted.

This is unavoidably manual: `LEETCODE_SESSION` is an **httpOnly** cookie,
which by design cannot be read by any script or page JavaScript — only a
human copying it out of DevTools can get it.

The script verifies the login against the real LeetCode API immediately
(not just "a file was written") and writes the session to both:
- `~/.cache/nvim/leetcode/cookie` (leetcode.nvim)
- `~/.lc/leetcode/user.json` (leetcode-cli)

### Resetting / re-logging in later

Session cookies expire (LeetCode's `LEETCODE_SESSION` JWT typically lasts a
couple of weeks). When either tool starts failing with a "session expired" /
"cookie may have expired" error:

```bash
./scripts/reset-leetcode-session.sh
```

This clears the stored session for both tools and offers to walk you
straight into `set-leetcode-session.sh` again.

---

## Problems we hit while building this (so you don't have to)

- **`Lazy sync` output looks like a giant changelog dump** — that's normal;
  lazy.nvim prints commit logs for every plugin it updates. Look for the
  plugin directories actually existing under `~/.local/share/nvim/lazy/` to
  confirm success, rather than parsing the log text.
- **leetcode.nvim errors with `attempt to index field 'cache' (a nil value)`**
  if you `require()` its internal modules before calling
  `config.apply()` + `config.setup()` — the plugin only initializes storage
  paths inside `leetcode.start()`. The scripts here call `config.apply()` /
  `config.setup()` explicitly before touching the auth API, so this is
  already handled for you.
- **leetcode-cli has no built-in cookie-login flag** — its `user -l` only
  supports username/password, which doesn't work for OAuth-only accounts.
  Instead, the CLI's local session cache is a plain JSON file at
  `~/.lc/leetcode/user.json` with `sessionId` / `sessionCSRF` fields that map
  directly to `LEETCODE_SESSION` / `csrftoken` — `set-leetcode-session.sh`
  writes this file directly rather than fighting the CLI's login prompt.
- **`npm install -g leetcode-cli` prints several deprecation warnings**
  (`inflight`, `rimraf`, `uuid`, etc.) — these come from the package's own
  old dependencies, not from anything wrong with your machine; safe to ignore.
- **The CLI prints a harmless Node warning on every run**
  (`Accessing non-existent property 'padLevels' of module exports inside
  circular dependency`) — cosmetic, doesn't affect functionality.
