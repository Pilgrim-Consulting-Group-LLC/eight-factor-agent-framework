#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FRAMEWORK="$ROOT/framework/.cursor"
FAIL=0

log() { printf '%s\n' "$*"; }
fail() { log "FAIL: $*"; FAIL=1; }

log "Validating 8FA framework at $FRAMEWORK"

# Required top-level docs
for f in README.md HOW-THE-FRAMEWORK-WORKS.md ORCHESTRATION.md STACK.template.md; do
  [[ -f "$FRAMEWORK/$f" ]] || fail "missing $f"
done

[[ -f "$FRAMEWORK/contexts/delivery-workflows/skills/adoption-assessment/SKILL.md" ]] \
  || fail "missing adoption-assessment skill"

# Persona rules
for rule in senior-architect senior-pm senior-qa senior-security-manager senior-engineer \
  senior-dba initiative-manager vibe-coder; do
  [[ -f "$FRAMEWORK/rules/${rule}.mdc" ]] || fail "missing rules/${rule}.mdc"
done

# Context hygiene (README.md acceptable for workflow bundles)
while IFS= read -r ctx; do
  base="$(basename "$ctx")"
  if [[ -f "$ctx/CONTEXT.md" || -f "$ctx/README.md" ]]; then
    continue
  fi
  fail "missing CONTEXT.md or README.md in contexts/$base"
done < <(find "$FRAMEWORK/contexts" -mindepth 1 -maxdepth 1 -type d ! -name '.*')

# SKILL metadata: YAML name or legacy "# Skill:" heading
while IFS= read -r skill; do
  head -n 20 "$skill" | grep -qE '^(name:|---)|^# Skill:' || fail "SKILL.md missing metadata: $skill"
done < <(find "$FRAMEWORK" -name SKILL.md)

# Secret / infra leak patterns (portable tree only)
BAN=(
  '3jNv7CaAz1xYJsL'
  'kennpalm/source'
  'BEGIN RSA PRIVATE'
  'BEGIN OPENSSH PRIVATE'
)
for pat in "${BAN[@]}"; do
  if rg -q "$pat" "$FRAMEWORK" 2>/dev/null; then
    fail "banned pattern still present: $pat"
  fi
done

# Overlay must carry product-specific rules separately
[[ -d "$ROOT/overlays/studio-commander" ]] || fail "missing overlays/studio-commander"

if [[ "$FAIL" -eq 0 ]]; then
  SKILL_COUNT="$(find "$FRAMEWORK" -name SKILL.md | wc -l | tr -d ' ')"
  RULE_COUNT="$(find "$FRAMEWORK/rules" -name '*.mdc' 2>/dev/null | wc -l | tr -d ' ')"
  log "OK — ${SKILL_COUNT} skills, ${RULE_COUNT} cursor rules"
  exit 0
fi
exit 1