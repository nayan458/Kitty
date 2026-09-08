#!/usr/bin/env bash
# Installs leetcode.nvim + leetcode-cli and wires them into an existing
# kitty + LazyVim(Neovim) setup. Safe to re-run (idempotent).
#
# Prerequisites (must already exist, this script does NOT install them):
#   - kitty terminal
#   - Neovim >= 0.9 configured with lazy.nvim (LazyVim layout assumed:
#     ~/.config/nvim/lua/plugins/*.lua auto-loaded as plugin specs)
#   - Node.js + npm on PATH (nvm/fnm/volta all fine)
#
# What this script does:
#   1. Copies the leetcode.nvim plugin spec into ~/.config/nvim/lua/plugins/
#   2. Installs leetcode-cli globally via npm
#   3. Appends the kitty keybinding (kitty_mod+l) to ~/.config/kitty/kitty.conf
#   4. Appends shell aliases (lc, lcvim) to ~/.zshrc
#   5. Runs a headless Lazy sync + TSInstall html so plugins are ready
#      before you ever open Neovim interactively.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVIM_PLUGINS_DIR="$HOME/.config/nvim/lua/plugins"
KITTY_CONF="$HOME/.config/kitty/kitty.conf"
ZSHRC="$HOME/.zshrc"

echo "==> Repo dir: $REPO_DIR"

# 1. Neovim plugin spec
mkdir -p "$NVIM_PLUGINS_DIR"
cp "$REPO_DIR/nvim/leetcode.lua" "$NVIM_PLUGINS_DIR/leetcode.lua"
echo "==> Copied nvim/leetcode.lua -> $NVIM_PLUGINS_DIR/leetcode.lua"

# 2. leetcode-cli (global npm package)
if ! command -v leetcode >/dev/null 2>&1; then
    echo "==> Installing leetcode-cli globally via npm..."
    npm install -g leetcode-cli
else
    echo "==> leetcode-cli already installed ($(command -v leetcode))"
fi

# 3. kitty keybinding (only append if not already present)
if [ -f "$KITTY_CONF" ] && ! grep -q "LeetCode: open a new OS window" "$KITTY_CONF"; then
    printf '\n' >> "$KITTY_CONF"
    cat "$REPO_DIR/kitty/leetcode.conf" >> "$KITTY_CONF"
    echo "==> Appended kitty keybinding to $KITTY_CONF"
else
    echo "==> kitty keybinding already present (or kitty.conf missing) - skipped"
fi

# 4. shell aliases (only append if not already present)
if [ -f "$ZSHRC" ] && ! grep -q "LeetCode shortcuts" "$ZSHRC"; then
    printf '\n' >> "$ZSHRC"
    cat "$REPO_DIR/zsh/leetcode.zsh" >> "$ZSHRC"
    echo "==> Appended aliases to $ZSHRC"
else
    echo "==> Aliases already present (or .zshrc missing) - skipped"
fi

# 5. Headless plugin sync (installs leetcode.nvim + deps + html parser)
echo "==> Syncing Neovim plugins headlessly (this can take ~30-60s the first time)..."
nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1 || true
nvim --headless -c "TSInstall! html" -c "sleep 3" +qa >/dev/null 2>&1 || true

echo ""
echo "Done. Next steps:"
echo "  1. Run: exec zsh                 (reload shell for aliases)"
echo "  2. Run: ./scripts/set-leetcode-session.sh   (log in with your cookie)"
echo "  3. Run: ./scripts/verify-login.sh           (confirm both tools are authenticated)"
