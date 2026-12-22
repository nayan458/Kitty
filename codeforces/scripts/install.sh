#!/usr/bin/env bash
# Install / deploy the Codeforces nvim + cf-tool setup.
# Safe to re-run: all appends are guarded so nothing gets duplicated.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVIM_PLUGINS_DIR="$HOME/.config/nvim/lua/plugins"
KITTY_CONF="$HOME/.config/kitty/kitty.conf"
ZSHRC="$HOME/.zshrc"
BIN_DIR="$HOME/.local/bin"
CF_TEMPLATE_DIR="$HOME/.cf/template"

CF_VERSION="v1.0.0"
CF_ASSET="cf_${CF_VERSION}_darwin_64.zip"
CF_URL="https://github.com/xalanq/cf-tool/releases/download/${CF_VERSION}/${CF_ASSET}"

echo "==> Installing cf-tool (${CF_VERSION})"
if command -v cf >/dev/null 2>&1; then
  echo "cf-tool already installed at $(command -v cf), skipping download"
else
  mkdir -p "$BIN_DIR"
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT
  curl -fsSL "$CF_URL" -o "$TMP_DIR/cf.zip"
  unzip -q "$TMP_DIR/cf.zip" -d "$TMP_DIR"
  # The release zip contains a single "cf" binary (built for amd64; runs fine under Rosetta 2).
  find "$TMP_DIR" -type f -name "cf" -exec cp {} "$BIN_DIR/cf" \;
  chmod +x "$BIN_DIR/cf"
  echo "Installed cf-tool to $BIN_DIR/cf"
fi

echo "==> Deploying Java template"
mkdir -p "$CF_TEMPLATE_DIR"
cp "$SRC_DIR/templates/Main.java" "$CF_TEMPLATE_DIR/Main.java"

echo "==> Deploying nvim plugin spec"
mkdir -p "$NVIM_PLUGINS_DIR"
cp "$SRC_DIR/nvim/codeforces.lua" "$NVIM_PLUGINS_DIR/codeforces.lua"

echo "==> Deploying kitty keybind"
if [ -f "$KITTY_CONF" ] && grep -q "Codeforces: open a new OS window" "$KITTY_CONF"; then
  echo "kitty keybind already present, skipping"
else
  {
    echo ""
    cat "$SRC_DIR/kitty/codeforces.conf"
  } >> "$KITTY_CONF"
  echo "Appended kitty keybind to $KITTY_CONF"
fi

echo "==> Deploying zsh aliases"
if [ -f "$ZSHRC" ] && grep -q "Codeforces shortcuts" "$ZSHRC"; then
  echo "zsh aliases already present, skipping"
else
  {
    echo ""
    echo "# Codeforces shortcuts"
    cat "$SRC_DIR/zsh/codeforces.zsh"
  } >> "$ZSHRC"
  echo "Appended zsh aliases to $ZSHRC"
fi

echo ""
echo "==> Done. Next steps:"
echo "  1. Restart your shell (or 'source ~/.zshrc') and 'kitty @ load-config' / restart kitty."
echo "  2. Run scripts/set-codeforces-session.sh to log in and register the Java template."
echo "  3. Open nvim and try :CFParse / :CFGen / :CFTest / :CFSubmit (or <leader>cf p/g/t/s)."
