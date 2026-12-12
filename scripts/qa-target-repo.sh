#!/usr/bin/env bash
# QA 8FA adoption fitness for any target repository.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGET="."
REPORT=""

usage() {
  echo "Usage: qa-target-repo.sh --target /path/to/repo [--report /path/to/report.md]"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --report) REPORT="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown: $1" >&2; usage; exit 1 ;;
  esac
done

[[ -d "$TARGET" ]] || { echo "Not a directory: $TARGET" >&2; exit 1; }
TARGET="$(cd "$TARGET" && pwd)"

WARN=0
FAIL=0
emit() { printf '%s\n' "$*"; }

run_report() {
  emit "# 8FA target repo QA"
  emit ""
  emit "Generated: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  emit "Target: \`$TARGET\`"
  emit ""

  if git -C "$TARGET" rev-parse --is-inside-work-tree &>/dev/null; then
    emit "✅ Git repository"
  else
    emit "⚠️  Not a git repository (adoption still possible)"
    WARN=$((WARN + 1))
  fi

  emit ""
  emit "## Stack"
  emit ""
  "$ROOT/scripts/detect-stack.sh" "$TARGET" | tail -n +2

  emit ""
  emit "## 8FA installation"
  emit ""

  if [[ -d "$TARGET/.cursor/rules" ]]; then
    nrules=$(find "$TARGET/.cursor/rules" -name '*.mdc' 2>/dev/null | wc -l | tr -d ' ')
    emit "✅ .cursor/rules ($nrules .mdc files)"
  else
    emit "⚠️  No .cursor/rules — run install-framework.sh or selective rsync"
    WARN=$((WARN + 1))
  fi

  if [[ -f "$TARGET/.cursor/STACK.md" ]]; then
    emit "✅ STACK.md present"
  else
    emit "⚠️  STACK.md missing — copy from STACK.template.md after install"
    WARN=$((WARN + 1))
  fi

  if [[ -f "$TARGET/.cursor/contexts/delivery-workflows/REPO-COMMANDS.md" ]]; then
    emit "✅ REPO-COMMANDS.md present"
  else
    emit "⚠️  REPO-COMMANDS.md missing — fill in repo CI/PR commands"
    WARN=$((WARN + 1))
  fi

  if [[ -f "$TARGET/.cursor/registers/projects.json" ]]; then
    if git -C "$TARGET" rev-parse --is-inside-work-tree &>/dev/null; then
      if git -C "$TARGET" check-ignore -q .cursor/registers/projects.json 2>/dev/null; then
        emit "✅ projects.json gitignored"
      else
        emit "❌ projects.json may be committed — add to .gitignore"
        FAIL=$((FAIL + 1))
      fi
    else
      emit "⚠️  projects.json present (not a git repo — add .gitignore when initialized)"
      WARN=$((WARN + 1))
    fi
  fi

  emit ""
  emit "## Conflicts"
  emit ""

  for legacy in AGENTS.md CLAUDE.md .cursorrules; do
    if [[ -f "$TARGET/$legacy" ]]; then
      emit "⚠️  Legacy AI file \`$legacy\` — merge via adoption-assessment skill"
      WARN=$((WARN + 1))
    fi
  done

  emit ""
  emit "## Secret hygiene (quick scan)"
  emit ""

  if command -v rg &>/dev/null; then
    if rg -q 'BEGIN (RSA |OPENSSH )?PRIVATE' "$TARGET" --glob '!.git' 2>/dev/null; then
      emit "❌ Possible private key material in tree"
      FAIL=$((FAIL + 1))
    else
      emit "✅ No PEM private key headers in quick scan"
    fi
  else
    emit "⚠️  ripgrep not installed — skip secret scan"
    WARN=$((WARN + 1))
  fi

  emit ""
  emit "## Recommended next actions"
  emit ""
  emit "1. Fill or verify \`.cursor/STACK.md\` verifier gates."
  emit "2. Update \`.cursor/contexts/delivery-workflows/REPO-COMMANDS.md\`."
  emit "3. In Cursor: **adoption-assessment** then **codebase-improvement-audit**."
  emit "4. Wire \`.cursor/standards-checks/run.sh\` in CI when Semgrep applies."
  emit ""
  emit "---"
  emit "Warnings: $WARN | Failures: $FAIL"
}

if [[ -n "$REPORT" ]]; then
  run_report | tee "$REPORT"
else
  run_report
fi

[[ "$FAIL" -eq 0 ]]