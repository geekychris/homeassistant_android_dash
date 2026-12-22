#!/usr/bin/env bash
# HADASH-3: the Jenkins Secret scan (gitleaks dir) must be clean for the docs.
# Prints rule/file:line only, never values.
set -u
out=$(gitleaks dir . --no-banner --redact --report-format json --report-path /dev/stdout 2>/dev/null \
  | python3 -c 'import json,sys
for f in json.load(sys.stdin): print("  %s %s:%s" % (f["RuleID"], f["File"], f["StartLine"]))')
if [ -n "$out" ]; then
  echo "FAIL: gitleaks findings:"; echo "$out"; exit 1
fi
echo "PASS"
