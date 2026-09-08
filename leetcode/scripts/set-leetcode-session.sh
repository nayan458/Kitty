#!/usr/bin/env bash
# Interactive: paste your LeetCode csrftoken + LEETCODE_SESSION cookie values
# once, and this script wires up BOTH leetcode.nvim and leetcode-cli so
# neither tool ever prompts you to log in.
#
# Where to get the values (LeetCode session cookies are httpOnly, so no
# script/browser-automation can read them for you - you must copy them
# from DevTools yourself):
#   1. Log into https://leetcode.com in your browser.
#   2. Open DevTools -> Application tab (Chrome) / Storage tab (Firefox).
#   3. Cookies -> https://leetcode.com
#   4. Copy the values of:
#        - csrftoken
#        - LEETCODE_SESSION
#
# Safe to re-run any time your session expires ("cookie expired" errors) -
# that's the "reset" workflow: just run this script again with fresh values.

set -euo pipefail

NVIM_COOKIE_FILE="$HOME/.cache/nvim/leetcode/cookie"
CLI_USER_FILE="$HOME/.lc/leetcode/user.json"

echo "== LeetCode session setup =="
echo "Paste the value of csrftoken:"
read -r CSRF
echo "Paste the value of LEETCODE_SESSION:"
read -r SESSION

if [ -z "$CSRF" ] || [ -z "$SESSION" ]; then
    echo "Both values are required. Aborting." >&2
    exit 1
fi

COOKIE_STR="csrftoken=${CSRF}; LEETCODE_SESSION=${SESSION}"

# --- 1. leetcode.nvim ---------------------------------------------------
mkdir -p "$(dirname "$NVIM_COOKIE_FILE")"
printf '%s' "$COOKIE_STR" > "$NVIM_COOKIE_FILE"
chmod 600 "$NVIM_COOKIE_FILE"
echo "==> Wrote leetcode.nvim cookie -> $NVIM_COOKIE_FILE"

# Verify against the real API and grab the username for the CLI side too.
echo "==> Verifying with leetcode.nvim API..."
VERIFY_OUT=$(nvim --headless \
    -c "lua local config=require('leetcode.config'); config.apply({lang='python3', storage={home=vim.fn.stdpath('data')..'/leetcode', cache=vim.fn.stdpath('cache')..'/leetcode'}, cn={enabled=false}, plugins={}}); config.setup()" \
    -c "lua local auth=require('leetcode.api.auth'); auth.user(function(res,err) if err then print('ERR:'..vim.inspect(err)) else print('OK:'..tostring(res and res.name)..':'..tostring(res and res.is_signed_in)) end end)" \
    -c "sleep 4" -c "qa" 2>&1 | tail -1)

echo "    $VERIFY_OUT"

USERNAME=$(echo "$VERIFY_OUT" | sed -n 's/^OK:\(.*\):.*/\1/p')
if [ -z "$USERNAME" ]; then
    echo "!! Could not verify login. Double-check the pasted values and try again." >&2
    exit 1
fi

# --- 2. leetcode-cli -----------------------------------------------------
mkdir -p "$(dirname "$CLI_USER_FILE")"
cat > "$CLI_USER_FILE" <<EOF
{
  "name": "${USERNAME}",
  "sessionId": "${SESSION}",
  "sessionCSRF": "${CSRF}",
  "loginCSRF": "${CSRF}",
  "paid": false
}
EOF
chmod 600 "$CLI_USER_FILE"
echo "==> Wrote leetcode-cli session -> $CLI_USER_FILE"

echo ""
echo "Logged in as: $USERNAME"
echo "Run ./scripts/verify-login.sh any time to re-check both tools."
