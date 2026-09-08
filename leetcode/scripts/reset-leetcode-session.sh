#!/usr/bin/env bash
# Clears the stored LeetCode session/cookie for both leetcode.nvim and
# leetcode-cli, then (optionally) walks you straight into re-entering a
# fresh one via set-leetcode-session.sh.
#
# Use this when:
#   - you see "cookie may have expired" / "session expired" errors
#   - you want to switch to a different LeetCode account
#   - you logged out of LeetCode in the browser and want local state to match

set -euo pipefail

NVIM_COOKIE_FILE="$HOME/.cache/nvim/leetcode/cookie"
CLI_USER_FILE="$HOME/.lc/leetcode/user.json"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

removed=0

if [ -f "$NVIM_COOKIE_FILE" ]; then
    rm -f "$NVIM_COOKIE_FILE"
    echo "==> Removed $NVIM_COOKIE_FILE"
    removed=1
fi

if [ -f "$CLI_USER_FILE" ]; then
    rm -f "$CLI_USER_FILE"
    echo "==> Removed $CLI_USER_FILE"
    removed=1
fi

if [ "$removed" -eq 0 ]; then
    echo "Nothing to reset - no stored session found for either tool."
fi

echo ""
read -r -p "Enter a new session now? [y/N] " ans
case "$ans" in
    [yY]*) exec "$SCRIPT_DIR/set-leetcode-session.sh" ;;
    *) echo "Skipped. Run ./scripts/set-leetcode-session.sh whenever you're ready." ;;
esac
