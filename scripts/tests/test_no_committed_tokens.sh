#!/usr/bin/env bash
# HADASH-1: no Home Assistant long-lived tokens (JWT-shaped) may be tracked,
# and local secret/IDE files must be untracked. Prints file names only, never values.
set -u
fail=0
JWT='eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'

if git ls-files --error-unmatch toks.txt >/dev/null 2>&1; then
  echo "FAIL: toks.txt is tracked"; fail=1
fi
if [ -n "$(git ls-files .idea)" ]; then
  echo "FAIL: .idea/ has tracked files"; fail=1
fi
if ! git check-ignore -q .idea/ChatHistory_schema_v3.xml; then
  echo "FAIL: .idea/ is not gitignored"; fail=1
fi
# -I skips binary files; -l lists names only (no values are printed)
files=$(git grep -I -l -E "$JWT" -- . ':!scripts/tests' || true)
if [ -n "$files" ]; then
  echo "FAIL: token-shaped strings found in:"; echo "$files" | sed 's/^/  /'; fail=1
fi
[ "$fail" -eq 0 ] && echo "PASS"
exit "$fail"
