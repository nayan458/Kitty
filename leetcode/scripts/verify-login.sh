#!/usr/bin/env bash
# Checks whether leetcode.nvim and leetcode-cli are currently authenticated,
# by calling the real LeetCode API (not just checking that a file exists).

set -euo pipefail

echo "== leetcode.nvim =="
OUT=$(nvim --headless \
    -c "lua local config=require('leetcode.config'); config.apply({lang='python3', storage={home=vim.fn.stdpath('data')..'/leetcode', cache=vim.fn.stdpath('cache')..'/leetcode'}, cn={enabled=false}, plugins={}}); config.setup()" \
    -c "lua local auth=require('leetcode.api.auth'); auth.user(function(res,err) if err then print('ERR:'..vim.inspect(err)) else print('OK:'..tostring(res and res.name)..':'..tostring(res and res.is_signed_in)) end end)" \
    -c "sleep 4" -c "qa" 2>&1 | tail -1)

if [[ "$OUT" == OK:*:true ]]; then
    NAME=$(echo "$OUT" | cut -d: -f2)
    echo "  Signed in as: $NAME"
else
    echo "  NOT signed in ($OUT)"
    echo "  -> run ./scripts/set-leetcode-session.sh"
fi

echo ""
echo "== leetcode-cli =="
if command -v leetcode >/dev/null 2>&1; then
    leetcode user 2>&1 | grep -v "Warning\|trace-warnings" || true
else
    echo "  leetcode-cli is not installed (run ./scripts/install.sh)"
fi
