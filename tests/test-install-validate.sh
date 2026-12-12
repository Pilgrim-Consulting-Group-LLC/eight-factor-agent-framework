#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

"$ROOT/scripts/install-framework.sh" --target "$TMP"
test -f "$TMP/.cursor/rules/senior-engineer.mdc"
test -f "$TMP/.cursor/STACK.md"
grep -q 'Verifier gates' "$TMP/.cursor/STACK.md"

REPORT="$("$ROOT/scripts/qa-target-repo.sh" --target "$TMP")"
echo "$REPORT" | grep -q '8FA target repo QA'

echo "test-install-validate: OK"