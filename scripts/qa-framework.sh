#!/usr/bin/env bash
# Full QA gate for the framework repository (run before release).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "==> validate-framework"
./scripts/validate-framework.sh

echo "==> shell script syntax"
while IFS= read -r s; do
  bash -n "$s"
done < <(find scripts -name '*.sh' -type f)

echo "==> install smoke test"
INSTALL_TMP="$(mktemp -d)"
./scripts/install-framework.sh --target "$INSTALL_TMP"
test -f "$INSTALL_TMP/.cursor/STACK.template.md"
test -f "$INSTALL_TMP/.cursor/STACK.md"

echo "==> qa-target-repo on smoke install"
./scripts/qa-target-repo.sh --target "$INSTALL_TMP" >/tmp/8fa-qa-smoke.md || true

echo "==> qa-target-repo on framework repo itself (sanity)"
./scripts/qa-target-repo.sh --target "$ROOT" >/tmp/8fa-qa-self.md || true

echo "==> secret patterns (framework only)"
BAN=( '3jNv7CaAz1xYJsL' 'kennpalm/source' 'gho_' 'BEGIN OPENSSH PRIVATE' )
for pat in "${BAN[@]}"; do
  if rg -q "$pat" framework/ 2>/dev/null; then
    echo "FAIL: banned pattern in framework/: $pat" >&2
    exit 1
  fi
done

if [[ -d tests ]]; then
  echo "==> tests/"
  for t in tests/*.sh; do
    [[ -f "$t" ]] && bash "$t"
  done
fi

echo "OK — framework QA passed"