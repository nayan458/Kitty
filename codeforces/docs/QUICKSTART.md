# Codeforces Quickstart

## cf-tool commands (terminal)

| Command | What it does |
|---|---|
| `cf config` | Interactive menu: login, add/remove/default template, host, proxy, folder names |
| `cf race <contest>` | Countdown to contest start, then open + parse all problems |
| `cf parse [<specifier>]` | Fetch samples for a problem/contest into `~/cf/contest/<id>/<letter>` |
| `cf gen [alias]` | Generate a solution file from a template (default: `java`) |
| `cf test [file]` | Compile + run against all local samples |
| `cf submit [-f file] [<specifier>]` | Submit a solution |
| `cf list [<specifier>]` | List a contest's problems + your status |
| `cf watch [all]` | Watch submission verdicts update live |
| `cf stand` | Open the standings page |
| `cf open <specifier>` | Open a problem/contest page in the browser |
| `cf pull [ac] <specifier>` | Pull your previously submitted code back down |

## Neovim commands (from `nvim/codeforces.lua`)

| Command | Keymap | Equivalent |
|---|---|---|
| `:CFParse [spec]` | `<leader>cfp` | `cf parse [spec]` |
| `:CFGen [alias]` | `<leader>cfg` | `cf gen java` (default alias) |
| `:CFTest [file]` | `<leader>cft` | `cf test [file]` |
| `:CFSubmit [spec]` | `<leader>cfs` | `cf submit [spec]` |
| `:CFRace <contest>` | — | `cf race <contest>` |
| `:CFWatch` | — | `cf watch` |

Each opens a terminal split (`botright split`, 15 rows) running the underlying `cf` subcommand.

## Typical workflow

```
cf race 1136              # or :CFRace 1136 inside nvim
cd ./cf/contest/1136/a
nvim a.java               # or :CFGen inside nvim to scaffold from the Java template
:CFTest                   # compile + run against fetched samples
:CFSubmit                 # submit when samples pass
```

## Config file locations

| File | Purpose |
|---|---|
| `~/.cf/config` | Templates, default template index, host, proxy, folder names |
| `~/.cf/session` | Cached login cookies + handle |
| `~/.cf/template/Main.java` | The Java template (non-public `class Main`, compiled per-file via `javac $%full%$ -d $%path%$`) |
| `~/.config/nvim/lua/plugins/codeforces.lua` | The `:CF*` command/keymap wrapper |

## Notes

- cf-tool's Java template uses a **non-public** `class Main` on purpose: cf-tool names generated files after the problem id (e.g. `a.java`), and a non-public class doesn't need to match its filename, so `Main.class` is always what gets run.
- The CF "language id" sent on submit (`Lang` in the template config) is picked live from Codeforces' own submit-form dropdown during `cf config`'s "add a template" step — it's account/site-state dependent, so it's deliberately not hardcoded anywhere in this repo.
