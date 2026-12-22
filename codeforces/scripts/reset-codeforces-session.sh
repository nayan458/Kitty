#!/usr/bin/env bash
# Delete cf-tool's cached login/template state and optionally re-run setup.
# Mirrors ../leetcode/scripts/reset-leetcode-session.sh.
set -euo pipefail

CF_CONFIG="$HOME/.cf/config"
CF_SESSION="$HOME/.cf/session"

removed=0
for f in "$CF_CONFIG" "$CF_SESSION"; do
  if [ -f "$f" ]; then
    rm -f "$f"
    echo "Removed $f"
    removed=1
  fi
done

if [ "$removed" -eq 0 ]; then
  echo "Nothing to remove (no cf-tool state found)."
fi

read -r -p "Run set-codeforces-session.sh now to log back in? [y/N] " reply
if [[ "$reply" =~ ^[Yy]$ ]]; then
  exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/set-codeforces-session.sh"
fi
