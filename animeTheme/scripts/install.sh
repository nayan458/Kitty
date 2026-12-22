#!/usr/bin/env bash
# Installs the kitty "anime splash" setup: a fastfetch + random anime image
# splash that is drawn every time a NEW kitty window/tab opens, plus a few
# cosmetic kitty.conf tweaks (opacity/blur/cursor/tab bar) and a dark theme.
#
# Prerequisites (must already exist, this script does NOT install them):
#   - kitty terminal
#   - zsh as the interactive shell (~/.zshrc)
#   - Homebrew (used to install fastfetch if missing)
#
# What this script does:
#   1. Installs fastfetch via Homebrew if not already present
#   2. Copies fastfetch/config.jsonc -> ~/.config/fastfetch/config.jsonc
#   3. Copies kitty/anime_fetch.sh   -> ~/.config/kitty/anime_fetch.sh
#   4. Copies kitty/dark-theme.auto.conf -> ~/.config/kitty/dark-theme.auto.conf
#   5. Appends the cosmetic settings in kitty/kitty.conf to ~/.config/kitty/kitty.conf
#   6. Appends the zsh/anime.zsh snippet to ~/.zshrc (sources anime_fetch.sh)
#   7. Creates ~/Pictures/TerminalAnime if missing (drop your own images there)

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KITTY_CONFIG_DIR="$HOME/.config/kitty"
FASTFETCH_CONFIG_DIR="$HOME/.config/fastfetch"
KITTY_CONF="$KITTY_CONFIG_DIR/kitty.conf"
ZSHRC="$HOME/.zshrc"
IMAGE_DIR="$HOME/Pictures/TerminalAnime"

echo "==> Repo dir: $REPO_DIR"

# 1. fastfetch
if ! command -v fastfetch >/dev/null 2>&1; then
    echo "==> Installing fastfetch via Homebrew..."
    brew install fastfetch
else
    echo "==> fastfetch already installed ($(command -v fastfetch))"
fi

# 2. fastfetch config
mkdir -p "$FASTFETCH_CONFIG_DIR"
cp "$REPO_DIR/fastfetch/config.jsonc" "$FASTFETCH_CONFIG_DIR/config.jsonc"
echo "==> Copied fastfetch/config.jsonc -> $FASTFETCH_CONFIG_DIR/config.jsonc"

# 3. splash script
mkdir -p "$KITTY_CONFIG_DIR"
cp "$REPO_DIR/kitty/anime_fetch.sh" "$KITTY_CONFIG_DIR/anime_fetch.sh"
chmod +x "$KITTY_CONFIG_DIR/anime_fetch.sh"
echo "==> Copied kitty/anime_fetch.sh -> $KITTY_CONFIG_DIR/anime_fetch.sh"

# 4. color theme
cp "$REPO_DIR/kitty/dark-theme.auto.conf" "$KITTY_CONFIG_DIR/dark-theme.auto.conf"
echo "==> Copied kitty/dark-theme.auto.conf -> $KITTY_CONFIG_DIR/dark-theme.auto.conf"

# 5. kitty.conf settings (only append if not already present)
if [ -f "$KITTY_CONF" ] && ! grep -q "background_blur" "$KITTY_CONF"; then
    printf '\n' >> "$KITTY_CONF"
    cat "$REPO_DIR/kitty/kitty.conf" >> "$KITTY_CONF"
    echo "==> Appended kitty.conf settings to $KITTY_CONF"
else
    echo "==> kitty.conf settings already present (or kitty.conf missing) - skipped"
fi

# 6. zsh snippet (only append if not already present)
if [ -f "$ZSHRC" ] && ! grep -q "anime_fetch.sh" "$ZSHRC"; then
    printf '\n' >> "$ZSHRC"
    cat "$REPO_DIR/zsh/anime.zsh" >> "$ZSHRC"
    echo "==> Appended zsh/anime.zsh to $ZSHRC"
else
    echo "==> zsh snippet already present (or .zshrc missing) - skipped"
fi

# 7. image folder
mkdir -p "$IMAGE_DIR"
echo "==> Ensured $IMAGE_DIR exists (drop your own .png/.jpg/.gif/.webp images here)"

echo ""
echo "Done. Next steps:"
echo "  1. Put some images in: $IMAGE_DIR"
echo "  2. Run: exec zsh                  (reload shell)"
echo "  3. Open a new kitty window/tab to see the splash"
