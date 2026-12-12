#!/usr/bin/env bash
# Extract portable 8FA agent framework from Studio Commander source (read-only copy).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="${FRAMEWORK_SOURCE:-/Users/diyaka/source/commander/new-day/.cursor}"
if [[ ! -d "$SRC" ]]; then
  echo "Source not found: $SRC" >&2
  exit 1
fi

CURSOR="$ROOT/framework/.cursor"
OVERLAY="$ROOT/overlays/studio-commander"
rm -rf "$CURSOR" "$OVERLAY"
mkdir -p "$CURSOR" "$OVERLAY/.cursor"

rsync -a \
  --exclude 'registers/projects.json' \
  --exclude 'registers/PROJECT-REGISTER.md' \
  --exclude 'senior-devops/' \
  --exclude 'sc-ux-designer/' \
  --exclude 'generator-engineer/' \
  --exclude 'sc-prototype-engineer/' \
  "$SRC/contexts/" "$CURSOR/contexts/"

rsync -a \
  "$SRC/state-machine/" "$CURSOR/state-machine/"

rsync -a \
  "$SRC/stack-packs/" "$CURSOR/stack-packs/"

rsync -a \
  "$SRC/standards-checks/" "$CURSOR/standards-checks/"

for f in README.md HOW-THE-FRAMEWORK-WORKS.md ORCHESTRATION.md CHANGELOG.md; do
  [[ -f "$SRC/$f" ]] && cp "$SRC/$f" "$CURSOR/$f"
done

# Portable persona rules only
mkdir -p "$CURSOR/rules"
for rule in \
  senior-architect senior-pm senior-qa senior-security-manager senior-engineer \
  senior-dba initiative-manager vibe-coder 8fa-senior-uiux \
  team-delivery-no-inline-imports-ts complex-project-gate \
  senior-standards-process-engineer; do
  [[ -f "$SRC/rules/${rule}.mdc" ]] && cp "$SRC/rules/${rule}.mdc" "$CURSOR/rules/"
done

# Optional knowledge-base template (sanitized at install time)
mkdir -p "$CURSOR/skills/knowledge-base/scripts"
cp "$SRC/skills/knowledge-base/SKILL.md" "$CURSOR/skills/knowledge-base/"
cp "$SRC/skills/knowledge-base/reference.md" "$CURSOR/skills/knowledge-base/" 2>/dev/null || true
cp "$SRC/skills/knowledge-base/scripts/sync-knowledge-base.sh" "$CURSOR/skills/knowledge-base/scripts/"

# Product overlay (reference; scrub before publishing)
rsync -a \
  "$SRC/rules/sc-"*.mdc "$OVERLAY/.cursor/rules/" 2>/dev/null || true
rsync -a \
  "$SRC/rules/generator"*.mdc "$SRC/rules/e2e-gatekeeper.mdc" \
  "$SRC/rules/senior-devops.mdc" "$SRC/rules/server-infrastructure.mdc" \
  "$SRC/rules/sc-prototype-engineer.mdc" "$SRC/rules/prototype-frontend-engineer.mdc" \
  "$OVERLAY/.cursor/rules/" 2>/dev/null || true
rsync -a "$SRC/skills/devops-"* "$OVERLAY/.cursor/skills/" 2>/dev/null || true
rsync -a "$SRC/skills/pre-deploy-api-uat" "$SRC/skills/huddle-transcripts" \
  "$OVERLAY/.cursor/skills/" 2>/dev/null || true
rsync -a "$SRC/contexts/senior-devops" "$SRC/contexts/sc-ux-designer" \
  "$SRC/contexts/generator-engineer" "$SRC/contexts/sc-prototype-engineer" \
  "$OVERLAY/.cursor/contexts/" 2>/dev/null || true

# Registers: templates only
mkdir -p "$CURSOR/registers"
cp "$SRC/../.cursor/contexts/senior-pm/templates/project-register.schema.json" "$CURSOR/registers/projects.schema.json" 2>/dev/null \
  || cp "$SRC/contexts/senior-pm/templates/project-register.schema.json" "$CURSOR/registers/projects.schema.json"
cp "$SRC/contexts/senior-pm/templates/project-register.template.md" "$CURSOR/registers/PROJECT-REGISTER.template.md"
echo '{"register_version":1,"projects":[]}' > "$CURSOR/registers/projects.template.json"

# Scrub known secrets / org literals in framework tree (not overlay)
find "$CURSOR" -type f \( -name '*.md' -o -name '*.sh' -o -name '*.mdc' -o -name '*.yml' \) -print0 | \
  xargs -0 perl -pi -e '
    s/123qwe/\$\{SMOKE_TEST_PASSWORD\}/g;
    s/8figure_dev_pass/\$\{DEV_DB_PASSWORD\}/g;
    s/user 8figure/user \$\{DEV_DB_USER\}/g;
    s/1Me3lflP5PD6NvuR8dy-czXv_wUb7nqzR/\$\{GOOGLE_DRIVE_FOLDER_ID\}/g;
  '

echo "Bootstrap complete: $CURSOR"