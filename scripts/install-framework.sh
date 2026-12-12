#!/usr/bin/env bash
# Install portable 8FA Cursor assets into a target repository.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGET=""
OVERLAY=""
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: install-framework.sh --target /path/to/repo [--overlay studio-commander] [--dry-run]

Copies framework/.cursor into <repo>/.cursor (merge). Optional overlay adds
product-specific rules/skills under the same tree.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --overlay) OVERLAY="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 1 ;;
  esac
done

[[ -n "$TARGET" ]] || { usage; exit 1; }
[[ -d "$TARGET" ]] || { echo "Target not found: $TARGET" >&2; exit 1; }

SRC="$ROOT/framework/.cursor"
DEST="$TARGET/.cursor"
RSYNC_FLAGS=(-a)
[[ "$DRY_RUN" -eq 1 ]] && RSYNC_FLAGS+=(--dry-run -v)

mkdir -p "$DEST"
rsync "${RSYNC_FLAGS[@]}" "$SRC/" "$DEST/"

if [[ -n "$OVERLAY" ]]; then
  ODIR="$ROOT/overlays/$OVERLAY/.cursor"
  [[ -d "$ODIR" ]] || { echo "Overlay not found: $OVERLAY" >&2; exit 1; }
  rsync "${RSYNC_FLAGS[@]}" "$ODIR/" "$DEST/"
fi

# Stack profile
if [[ ! -f "$DEST/STACK.md" && -f "$DEST/STACK.template.md" && "$DRY_RUN" -eq 0 ]]; then
  cp "$DEST/STACK.template.md" "$DEST/STACK.md"
fi

# Bootstrap empty register if missing
if [[ ! -f "$DEST/registers/projects.json" && -f "$DEST/registers/projects.template.json" ]]; then
  if [[ "$DRY_RUN" -eq 0 ]]; then
    cp "$DEST/registers/projects.template.json" "$DEST/registers/projects.json"
  fi
fi

if [[ "$DRY_RUN" -eq 0 ]]; then
  GITIGNORE="$TARGET/.gitignore"
  suggest=(
    '.cursor/registers/projects.json'
    '.cursor/registers/PROJECT-REGISTER.md'
    'knowledge-base/'
    '.kb-tooling/'
  )
  for line in "${suggest[@]}"; do
    if [[ -f "$GITIGNORE" ]] && grep -qxF "$line" "$GITIGNORE" 2>/dev/null; then
      continue
    fi
    echo "Consider adding to .gitignore: $line"
  done
fi

echo "Installed framework into $DEST"
echo "Next: edit .cursor/STACK.md and REPO-COMMANDS.md; run qa-target-repo.sh --target $TARGET"