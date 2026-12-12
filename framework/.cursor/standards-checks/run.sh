#!/usr/bin/env bash
# 8figure standards-checks entry point.
#
# Usage:
#   bash .cursor/standards-checks/run.sh --changed              # default; check only files in `git diff --name-only HEAD`
#   bash .cursor/standards-checks/run.sh --all                  # check the whole repo
#   bash .cursor/standards-checks/run.sh --ruleset 8fa-sec      # restrict to a single shard family
#   bash .cursor/standards-checks/run.sh --ruleset 8fa-ux       # UI/UX governance rules (stubs only — not yet enforced)
#
# Registered Semgrep ruleset families:
#   8fa-arch  — cross-slice import rules, structural hygiene
#   8fa-obs   — observability / no-console-in-core
#   8fa-sec   — secrets, auth, injection
#   8fa-ux    — UI/UX governance (stubs; ESLint+Stylelint rules documented in standards-checks/rules/8fa-ux/)
#
# Exit codes:
#   0 — no ERROR-severity findings
#   1 — at least one ERROR-severity finding (build fails)
#   2 — runtime / configuration error (build fails)

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SEMGREP_DIR="${SCRIPT_DIR}/semgrep"
RULESETS_DIR="${SEMGREP_DIR}/rulesets"

mode="changed"
ruleset=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --changed) mode="changed"; shift ;;
    --all) mode="all"; shift ;;
    --ruleset) ruleset="${2:-}"; shift 2 ;;
    -h|--help)
      sed -n '2,12p' "$0"
      exit 0
      ;;
    *)
      echo "[standards-checks] unknown arg: $1" >&2
      exit 2
      ;;
  esac
done

if [[ ! -d "$RULESETS_DIR" ]]; then
  echo "[standards-checks] expected rulesets directory at $RULESETS_DIR" >&2
  exit 2
fi

# Detect whether the rulesets directory contains anything other than placeholders.
# Done BEFORE the semgrep install check so the skeleton ships non-blocking — the
# gate only becomes meaningful (and only requires semgrep) once real rules exist.
real_rule_count=$(find "${RULESETS_DIR}" -type f -name '*.yml' ! -name '_placeholder.yml' 2>/dev/null | wc -l | tr -d ' ')

if [[ "$real_rule_count" -eq 0 ]]; then
  cat >&2 <<EOF
[standards-checks] No rules wired up yet — only placeholder files exist under semgrep/rulesets/.
This is normal while the Standards Process Engineer is still authoring the first wave per
.cursor/standards-checks/README.md ("Author-a-rule workflow"). Returning success so this gate
does not block work; the gate becomes meaningful once rules are added.
EOF
  exit 0
fi

if ! command -v semgrep >/dev/null 2>&1; then
  cat >&2 <<EOF
[standards-checks] semgrep is not installed but real rules exist under semgrep/rulesets/.

Install it locally:
  brew install semgrep         # macOS (recommended)
  pipx install semgrep         # alternative (isolated)
  pip install semgrep          # fallback

In CI, bake semgrep into the build image.
EOF
  exit 2
fi

target_args=()
if [[ "$mode" == "changed" ]]; then
  changed_files=$(git diff --name-only HEAD 2>/dev/null | grep -E '\.(ts|tsx|js|jsx|mjs|cjs|sql|yml|yaml)$' | grep -v '^\.cursor/standards-checks/semgrep/fixtures/' || true)
  if [[ -z "$changed_files" ]]; then
    echo "[standards-checks] no changed source files; skipping."
    exit 0
  fi
  while IFS= read -r f; do
    [[ -f "$f" ]] && target_args+=("$f")
  done <<< "$changed_files"
fi

# Use the rulesets directory directly as the config source so all *.yml rule
# files under rulesets/ are loaded automatically. A per-file config approach
# (pointing at .semgrep.yml with rules: []) does not pick up subdirectory rules.
config_arg="$RULESETS_DIR"
if [[ -n "$ruleset" ]]; then
  if [[ ! -d "${RULESETS_DIR}/${ruleset}" ]]; then
    echo "[standards-checks] unknown ruleset: ${ruleset}" >&2
    echo "[standards-checks] available:" >&2
    ls "${RULESETS_DIR}/" >&2
    exit 2
  fi
  config_arg="${RULESETS_DIR}/${ruleset}"
fi

cmd=(semgrep --config "$config_arg" --error --quiet)
if [[ ${#target_args[@]} -gt 0 ]]; then
  cmd+=("${target_args[@]}")
fi

echo "[standards-checks] running: ${cmd[*]}"
# Capture exit code explicitly — do NOT use `if ! cmd` since `!` negates $?
# making it impossible to distinguish "found errors" from "semgrep failure".
"${cmd[@]}"
status=$?
if [[ $status -ne 0 ]]; then
  echo "[standards-checks] FAIL — exit $status" >&2
  exit $status
fi

echo "[standards-checks] OK — 0 ERROR-severity findings."
exit 0
