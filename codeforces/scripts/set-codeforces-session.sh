#!/usr/bin/env bash
# Interactive login + template registration for cf-tool.
# Mirrors scripts/set-leetcode-session.sh in ../leetcode, but cf-tool handles
# auth itself (handle/password prompt, cached session cookie) instead of a
# manual browser-cookie copy/paste.
set -euo pipefail

if ! command -v cf >/dev/null 2>&1; then
  echo "cf-tool not found on PATH. Run scripts/install.sh first." >&2
  exit 1
fi

cat <<'EOF'
This will open cf-tool's interactive configuration menu.

  0) login            -> enter your Codeforces handle + password
  1) add a template   -> register the Java template:
       alias:  java
       path:   ~/.cf/template/Main.java
       suffix: .java
       lang:   pick "Java" from the list cf-tool shows you
                 (exact CF language id varies by account/region, so cf-tool
                 asks you to choose it live rather than us hardcoding one)
       before_script: javac $%full%$ -d $%path%$
       script:        java -cp $%path%$ Main
       after_script:  (leave empty)
  3) set default template -> choose "java" so `cf gen` needs no alias

Run this menu at least twice (once for 0, once for 1, once for 3).
EOF

cf config
