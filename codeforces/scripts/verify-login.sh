#!/usr/bin/env bash
# Check that cf-tool has a cached, working login session.
# Mirrors ../leetcode/scripts/verify-login.sh.
set -euo pipefail

if ! command -v cf >/dev/null 2>&1; then
  echo "FAIL: cf-tool is not on PATH. Run scripts/install.sh first." >&2
  exit 1
fi

if [ ! -f "$HOME/.cf/session" ]; then
  echo "FAIL: no cached session at ~/.cf/session. Run scripts/set-codeforces-session.sh." >&2
  exit 1
fi

echo "==> Checking cf-tool login by listing a known contest's problems (4)"
if cf list 4 >/tmp/cf-verify-login.out 2>&1; then
  echo "PASS: cf-tool can reach Codeforces and parse problem data."
else
  echo "FAIL: 'cf list 4' failed. Output:" >&2
  cat /tmp/cf-verify-login.out >&2
  exit 1
fi

if [ -f "$HOME/.cf/config" ] && grep -q '"alias": *"java"' "$HOME/.cf/config"; then
  echo "PASS: 'java' template is registered in ~/.cf/config."
else
  echo "WARN: no 'java' template found in ~/.cf/config yet. Run scripts/set-codeforces-session.sh."
fi

rm -f /tmp/cf-verify-login.out
